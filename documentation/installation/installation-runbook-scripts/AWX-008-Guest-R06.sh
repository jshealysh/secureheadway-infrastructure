#!/usr/bin/env bash
# AWX-008 R06 guest operations: explicit receipt-bound recovery branch. Invoked by the verified Windows controller via sudo.
# Bash launches Python 3 (Ubuntu standard) for structured device and evidence checks.
set -euo pipefail
export LC_ALL=C
exec python3 - "$@" <<'PY'
import base64, datetime, ssl, socket, copy, urllib.request, urllib.error, urllib.parse, zipfile, ctypes, fcntl, glob, hashlib, io, ipaddress, json, os, pathlib, re, shlex, shutil, stat, subprocess, sys, tarfile, tempfile, time

LABEL = "AWX-PostgreSQL"
MOUNT = pathlib.Path("/var/lib/awx-postgresql")
BASE = pathlib.Path("/var/lib/secureheadway-awx-008")
LINUX_TYPE = "0fc63daf-8483-4772-8e79-3d69d8477de4"
UUID_RE = r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}"

def require(condition, message):
    if not condition:
        raise RuntimeError(message)

def run(*args):
    # Never treat a failed read-only probe as proof of an empty disk.
    p = subprocess.run(args, capture_output=True, text=True, check=False, timeout=60)
    require(p.returncode == 0, f"{args[0]} failed ({p.returncode}); inspect locally if needed")
    return p.stdout.strip()

def real(p):
    return os.path.realpath(p)

def safe_dir(p, create=False):
    # Check every existing ancestor; root-owned, not a symlink or writable by others.
    for x in reversed([p, *p.parents]):
        if not x.exists() and create and x == p and not x.is_symlink():
            x.mkdir(mode=0o755)
            os.chmod(x, 0o755)  # Root wrapper has umask 077; allow non-secret evidence reads.
        s = x.lstat()
        require(stat.S_ISDIR(s.st_mode) and s.st_uid == 0 and not s.st_mode & 0o022,
                f"Unsafe directory: {x}")

def safe_file(p):
    s = p.lstat()
    require(stat.S_ISREG(s.st_mode) and s.st_uid == 0 and not s.st_mode & 0o022,
            f"Unsafe file: {p}")

def write_json(path, data):
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=".awx-")
    try:
        with os.fdopen(fd, "w") as out:
            json.dump(data, out, sort_keys=True, indent=2)
            out.write("\n")
            out.flush()
            os.fsync(out.fileno())
        os.chmod(tmp, 0o644)  # Non-secret evidence, readable by installation account.
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)

def disk_inventory():
    obj = json.loads(run("lsblk", "-Jbp", "--tree", "-o",
        "PATH,KNAME,TYPE,SIZE,HCTL,RO,MOUNTPOINTS,UUID,PARTUUID,PARTLABEL,PARTTYPE,PTTYPE,MAJ:MIN,FSTYPE"))
    return [x for x in obj["blockdevices"] if x["type"] == "disk"]

def root_identity(disks, expected_bytes):
    root_source = run("findmnt", "-n", "-o", "SOURCE", "--mountpoint", "/")
    root_uuid = run("findmnt", "-n", "-o", "UUID", "--mountpoint", "/")
    require(run("findmnt", "-n", "-o", "FSTYPE", "--mountpoint", "/") == "ext4"
            and "rw" in run("findmnt", "-n", "-o", "OPTIONS", "--mountpoint", "/").split(","),
            "Root is not the expected ext4 read/write filesystem")
    require(re.fullmatch(UUID_RE, root_uuid), "Root UUID missing")
    pairs = [(d, p) for d in disks for p in d.get("children", [])
             if p["type"] == "part" and real(p["path"]) == real(root_source)]
    require(len(pairs) == 1, "Root must be a direct partition of exactly one disk")
    root, part = pairs[0]
    require(root["size"] == expected_bytes and part["uuid"] == root_uuid,
            "OS disk capacity/UUID mismatch")
    require(not part.get("children"), "Unexpected root device stack")
    block_identity(root)
    block_identity(part)
    return root, root_uuid, root_source

def topology(disk, lun):
    hctl = disk.get("hctl") or ""
    require(re.fullmatch(r"\d+:\d+:\d+:\d+", hctl) and int(hctl.split(":")[-1]) == lun,
            "SCSI HCTL does not match the recorded LUN")
    paths = [p for p in glob.glob("/dev/disk/by-path/*")
             if "-scsi-" in p and not re.search(r"-part\d+$", p) and real(p) == real(disk["path"])]
    require(len(paths) == 1 and paths[0].endswith(":" + str(lun)),
            "Cannot resolve a unique matching SCSI by-path link")
    return paths[0], hctl

def block_identity(node):
    s = os.stat(node["path"])
    require(stat.S_ISBLK(s.st_mode) and f"{os.major(s.st_rdev)}:{os.minor(s.st_rdev)}" == node["maj:min"],
            "Block device identity changed: " + node["path"])

def candidate(disks, root, saved, size, slot):
    require(len(disks) == 2, "Expected exactly two physical disks in Ubuntu")
    other = [d for d in disks if d["path"] != root["path"]]
    require(len(other) == 1 and other[0]["size"] == size, "Database disk size/identity mismatch")
    disk = other[0]
    root_path, root_hctl = topology(root, 0)
    path, hctl = topology(disk, slot)
    require(root_path == saved["root_path"] and path.rsplit(":", 1)[0] == root_path.rsplit(":", 1)[0]
            and hctl.rsplit(":", 1)[0] == root_hctl.rsplit(":", 1)[0],
            "New disk is not on the verified OS SCSI controller")
    if "disk_path" in saved:
        require(path == saved["disk_path"], "Recorded database topology changed")
    require(not any(disk.get("mountpoints") or []) and not disk["ro"] and not list(pathlib.Path("/sys/class/block", os.path.basename(disk["kname"]), "holders").iterdir()),
            "Database disk is read-only or held")
    block_identity(disk)
    return disk, path, hctl

def partition(disk, saved, allow_claim=False):
    children = disk.get("children") or []
    require(disk.get("pttype") == "gpt" and len(children) == 1, "Expected one GPT partition")
    p = children[0]
    require(p["type"] == "part" and p.get("partlabel") == LABEL
            and (p.get("parttype") or "").lower() == LINUX_TYPE
            and re.fullmatch(UUID_RE, p.get("partuuid") or "")
            and 0 < disk["size"] - p["size"] <= 16 * 1024 * 1024,
            "Partition type, label, capacity or UUID invalid")
    if "partuuid" in saved:
        require(p["partuuid"].lower() == saved["partuuid"].lower(), "Partition identity changed")
    require(not p.get("children") and not p["ro"] and not list(pathlib.Path("/sys/class/block", os.path.basename(p["kname"]), "holders").iterdir()), "Partition held, stacked or read-only")
    block_identity(p)
    if not allow_claim:
        require([m for m in (p.get("mountpoints") or []) if m] == [str(MOUNT)], "Unexpected database partition mounts")
    # Post-deployment mounts are independently checked against live Kubernetes
    # pod/claim identity and the kernel mount table in verify_database_mounts.
    fs = run("blkid", "-p", "-o", "export", p["path"])
    props = dict(line.split("=", 1) for line in fs.splitlines() if "=" in line)
    require(props.get("TYPE") == "ext4" and props.get("LABEL") == LABEL
            and re.fullmatch(UUID_RE, props.get("UUID", "")), "Expected labelled ext4 filesystem")
    uuid = props["UUID"]
    if "fs_uuid" in saved:
        require(uuid == saved["fs_uuid"], "Filesystem UUID changed")
    # Refuse duplicate UUIDs, including past clones visible in the guest.
    ids = run("blkid", "-c", "/dev/null", "-t", "UUID=" + uuid, "-o", "device").splitlines()
    require(len(ids) == 1 and real(ids[0]) == real(p["path"]), "Filesystem UUID not unique")
    return p, uuid
def fstab_entries(text):
    return [line.split() for line in text.splitlines() if line.strip() and not line.lstrip().startswith("#")]

def mount_entry(uuid):
    return ["UUID=" + uuid, str(MOUNT), "ext4", "defaults", "0", "2"]

def mounted_check(p, uuid):
    require(real(run("findmnt", "-n", "-o", "SOURCE", "--mountpoint", str(MOUNT))) == real(p["path"])
            and run("findmnt", "-n", "-o", "UUID", "--mountpoint", str(MOUNT)) == uuid
            and run("findmnt", "-n", "-o", "FSTYPE", "--mountpoint", str(MOUNT)) == "ext4"
            and "rw" in run("findmnt", "-n", "-o", "OPTIONS", "--mountpoint", str(MOUNT)).split(","),
            "Mount source, UUID, filesystem or mode mismatch")
    fstab = pathlib.Path("/etc/fstab")
    safe_file(fstab)
    entries = [x for x in fstab_entries(fstab.read_text()) if len(x) >= 2 and
               (real(x[1]) == str(MOUNT) or x[0] == "UUID=" + uuid)]
    require(entries == [mount_entry(uuid)], "Persistent mount entry is missing, duplicate or changed")
    safe_dir(MOUNT)

FSTAB = pathlib.Path("/etc/fstab")
SWAP = pathlib.Path("/swap.img")
MODULES = pathlib.Path("/etc/modules-load.d/99-awx-k3s.conf")
SYSCTL = pathlib.Path("/etc/sysctl.d/99-awx-k3s.conf")
MODULE_TEXT = b"overlay\nbr_netfilter\n"
SYS_VALUES = {"net.ipv4.ip_forward": "1", "net.bridge.bridge-nf-call-iptables": "1"}
SYS_TEXT = "".join(f"{k} = {v}\n" for k,v in SYS_VALUES.items()).encode()

def absent(path):
    require(not path.exists() and not path.is_symlink(), f"Unexpected existing file: {path}")

def exact_file(path, content):
    safe_file(path)
    require(path.read_bytes() == content and path.stat().st_gid == 0
            and stat.S_IMODE(path.stat().st_mode) == 0o644, f"Unexpected configuration: {path}")

def publish(path, content):
    # Atomic no-overwrite publication; existing operator settings are never replaced.
    safe_dir(path.parent)
    absent(path)
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=".awx006-")
    try:
        with os.fdopen(fd, "wb") as out:
            out.write(content)
            out.flush()
            os.fsync(out.fileno())
        os.chown(tmp, 0, 0)
        os.chmod(tmp, 0o644)
        os.link(tmp, path)
    finally:
        os.unlink(tmp)
    exact_file(path, content)

def swap_state(root_source):
    safe_file(FSTAB)
    rows = []
    for i,line in enumerate(FSTAB.read_text().splitlines()):
        fields = line.split("#",1)[0].split()
        if not fields:
            continue
        require(len(fields) >= 3, "Malformed fstab entry")
        if fields[2] == "swap":
            require(fields == ["/swap.img","none","swap","sw","0","0"],
                    "Unexpected persistent swap entry; review manually")
            rows.append(i)
    require(len(rows) <= 1, "Duplicate swap entries")
    lines = run("swapon","--show=NAME,TYPE","--noheadings","--raw").splitlines()
    require(not lines or (len(lines) == 1 and lines[0].split() == ["/swap.img","file"]),
            "Unexpected active swap source; do not disable it")
    identity = None
    if SWAP.exists() or SWAP.is_symlink() or rows or lines:
        safe_file(SWAP)
        s = SWAP.stat()
        require(s.st_nlink == 1 and real(run("findmnt","-n","-o","SOURCE","--target",str(SWAP))) == real(root_source),
                "Swap file is not on verified OS filesystem")
        identity = {"inode":s.st_ino, "size":s.st_size}
    return rows, bool(lines), identity

def verify_swap(root_source,saved):
    rows,active,identity = swap_state(root_source)
    require(not rows and not active and identity == saved["swap_file"], "Swap disablement or original file verification failed")
    backup = pathlib.Path(saved["fstab_backup"])
    safe_file(backup)
    require(backup.parent == FSTAB.parent and backup.name.startswith("fstab.awx005-"), "Invalid fstab backup reference")
    require(hashlib.sha256(backup.read_bytes()).hexdigest() == saved["fstab_backup_sha256"]
            and hashlib.sha256(FSTAB.read_bytes()).hexdigest() == saved["fstab_sha256"],
            "fstab or backup changed after swap configuration")
    print("Swap disabled; original swap file preserved (if present): PASS",flush=True)

def check_sysctl_conflicts():
    # Conservative: do not silently override conflicting explicit settings,
    # even in a lower-priority file. Review conflicts outside this script.
    paths = {pathlib.Path("/etc/sysctl.conf")}
    for directory in ("/etc/sysctl.d","/run/sysctl.d","/usr/local/lib/sysctl.d","/usr/lib/sysctl.d","/lib/sysctl.d"):
        paths.update(pathlib.Path(directory).glob("*.conf"))
    for path in sorted(paths):
        if not path.exists():
            require(not path.is_symlink(), "Broken sysctl configuration link: " + str(path))
            continue
        if real(path) == "/dev/null":
            continue
        for line in path.read_text().splitlines():
            line = re.split(r"[#;]",line,1)[0].strip()
            if "=" not in line:
                continue
            key,value = (x.strip() for x in line.split("=",1))
            key = key.lstrip("-").replace("/",".")
            if key in SYS_VALUES:
                require(value == SYS_VALUES[key], "Conflicting sysctl setting: " + str(path) + " (" + key + ")")

def verify_modules():
    exact_file(MODULES,MODULE_TEXT)
    require(all(pathlib.Path("/sys/module",m).is_dir() for m in ("overlay","br_netfilter")), "Kernel modules not loaded")
    print("Persistent kernel modules: PASS",flush=True)

def verify_sysctl():
    exact_file(SYSCTL,SYS_TEXT)
    check_sysctl_conflicts()
    require(all(run("sysctl","-n",k) == v for k,v in SYS_VALUES.items()), "Runtime sysctl values differ")
    print("Persistent kernel network parameters: PASS",flush=True)


VERSION = "v1.37.4+k3s1"
BINARY_HASH = "ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107"
BIN = pathlib.Path("/usr/local/bin/k3s")
UNIT = pathlib.Path("/etc/systemd/system/k3s.service")
DEP = UNIT.parent / "k3s.service.d/10-require-awx-postgresql-mount.conf"
GUARD = pathlib.Path("/usr/local/sbin/secureheadway-awx-storage-guard")
KUBECONFIG = pathlib.Path("/etc/rancher/k3s/k3s.yaml")
DATA = MOUNT / "data"
SC = "awx-postgresql"
PV = "awx-postgresql-pv"
PV_GIB = 80
def sha(path):
    safe_file(path)
    h=hashlib.sha256()
    with path.open("rb") as inp:
        for chunk in iter(lambda:inp.read(1024*1024),b""):
            h.update(chunk)
    return h.hexdigest()

def property_value(key):
    return run("systemctl","show","k3s.service","--property="+key,"--value")

def check_ip(ip):
    interfaces=json.loads(run("ip","-j","-4","addr","show","up"))
    matches=[a for i in interfaces for a in i.get("addr_info",[]) if a.get("local")==ip and a.get("scope")=="global"]
    require(len(matches)==1,"Recorded IPv4 address not uniquely assigned to guest")

def free_storage():
    safe_dir(MOUNT)
    fs=os.statvfs(MOUNT)
    require(fs.f_bavail*fs.f_frsize >= PV_GIB*2**30,"Database filesystem available capacity below approved 80 GiB PV")
    require(not DATA.is_symlink(),"Unexpected data-directory symlink")

def server_args(hostname,ip):
    return ["server","--disable=traefik","--disable=servicelb","--node-name",hostname,"--node-ip",ip,"--write-kubeconfig-mode","0600"]

def verify_installed(hostname,ip,enabled):
    safe_file(UNIT)
    require(sha(BIN)==BINARY_HASH and run(str(BIN),"--version").splitlines()[0].split()[2]==VERSION,"Installed binary version/hash mismatch")
    require(property_value("FragmentPath")==str(UNIT),"Unexpected K3s service unit")
    # Validate effective arguments and forbid alternate K3s config files.
    args=re.search(r"argv\[\]=(.*?)\s+;\s",property_value("ExecStart"))
    require(args and shlex.split(args[1])==[str(BIN),*server_args(hostname,ip)],"Unexpected effective K3s arguments")
    for path in (pathlib.Path("/etc/rancher/k3s/config.yaml"),pathlib.Path("/etc/rancher/k3s/config.yaml.d"),pathlib.Path("/etc/default/k3s"),pathlib.Path("/etc/sysconfig/k3s")):
        absent(path)
    envfile=UNIT.parent/"k3s.service.env"
    safe_file(envfile)
    require(not envfile.read_text().strip(),"Unexpected K3s environment variables")
    require(property_value("UnitFileState")==("enabled" if enabled else "disabled"),"Unexpected K3s enablement")
    if not enabled:
        require(property_value("ActiveState")=="inactive" and property_value("MainPID")=="0","Service started before storage gate")

def guard_text(fs_uuid,disk_path):
    # Fixed UUID and SCSI partition by-path derived from verified AWX-004 evidence.
    require(re.fullmatch(UUID_RE,fs_uuid) and re.fullmatch(r"/dev/disk/by-path/[A-Za-z0-9_.:+-]+",disk_path),"Unsafe storage guard inputs")
    return (f"""#!/bin/sh
set -eu
mount=/var/lib/awx-postgresql
test "$(/usr/bin/findmnt -n -o UUID --mountpoint "$mount")" = '{fs_uuid}'
test "$(/usr/bin/findmnt -n -o FSTYPE --mountpoint "$mount")" = ext4
case ",$(/usr/bin/findmnt -n -o OPTIONS --mountpoint "$mount")," in *,rw,*) ;; *) exit 1;; esac
src=$(/usr/bin/findmnt -n -o SOURCE --mountpoint "$mount")
test -b '{disk_path}-part1'
test "$(/usr/bin/readlink -f "$src")" = "$(/usr/bin/readlink -f '{disk_path}-part1')"
test "$(/usr/sbin/blkid -c /dev/null -t 'UUID={fs_uuid}' -o device)" = "$(/usr/bin/readlink -f "$src")"
""").encode()

DEP_TEXT=b"[Unit]\nRequiresMountsFor=/var/lib/awx-postgresql\n\n[Service]\nExecStartPre=/usr/local/sbin/secureheadway-awx-storage-guard\n"

def verify_dependency(storage):
    exact_file(DEP,DEP_TEXT)
    safe_file(GUARD)
    require(GUARD.read_bytes()==guard_text(storage["fs_uuid"],storage["disk_path"]) and GUARD.stat().st_gid==0 and stat.S_IMODE(GUARD.stat().st_mode)==0o755,"Storage identity guard changed")
    require(str(DEP) in property_value("DropInPaths").split() and str(MOUNT) in property_value("RequiresMountsFor").split() and str(GUARD) in property_value("ExecStartPre"),"Effective service dependency missing")
    run(str(GUARD))
    print("K3s mount dependency and filesystem startup guard: PASS",flush=True)

def kube(*args):
    safe_file(KUBECONFIG)
    require(stat.S_IMODE(KUBECONFIG.stat().st_mode)==0o600,"Unexpected kubeconfig permissions")
    return run(str(BIN),"kubectl","--kubeconfig",str(KUBECONFIG),"--server=https://127.0.0.1:6443","--request-timeout=10s",*args)

def kubejson(*args):
    return json.loads(kube(*args,"-o","json"))

# Upstream package-cli embeds a Zstandard tar archive named by its SHA-256.
# Derive the runtime digest from the pinned launcher itself, never a local
# mutable checksum list or an observed (but untrusted) running-process hash.
RUNTIME_ROOT = pathlib.Path("/var/lib/rancher/k3s/data")
RUNTIME_PROOF = {}

def embedded_runtime_hash(raw, asset):
    require(len(raw)<=150*2**20 and re.fullmatch(r"[a-f0-9]{64}",asset),"Invalid embedded asset input")
    zstd=ctypes.CDLL("libzstd.so.1")
    p=ctypes.c_void_p; n=ctypes.c_size_t
    for name,args,result in (
        ("ZSTD_findFrameCompressedSize",[p,n],n),
        ("ZSTD_decompressBound",[p,n],ctypes.c_ulonglong),
        ("ZSTD_decompress",[p,n,p,n],n),
        ("ZSTD_isError",[n],ctypes.c_uint)):
        fn=getattr(zstd,name);fn.argtypes=args;fn.restype=result
    buf=ctypes.create_string_buffer(raw)
    offset=0;matches=[]
    while True:
        offset=raw.find(b"\x28\xb5\x2f\xfd",offset)
        if offset<0: break
        ptr=ctypes.byref(buf,offset)
        size=zstd.ZSTD_findFrameCompressedSize(ptr,len(raw)-offset)
        if not zstd.ZSTD_isError(size) and size<=len(raw)-offset and hashlib.sha256(raw[offset:offset+size]).hexdigest()==asset:
            matches.append((offset,size))
        offset+=4
    require(len(matches)==1,"Runtime asset is not uniquely embedded in approved launcher")
    offset,size=matches[0];ptr=ctypes.byref(buf,offset)
    bound=zstd.ZSTD_decompressBound(ptr,size)
    require(0<bound<=1024*2**20,"Embedded archive exceeds safe decompression limit")
    out=ctypes.create_string_buffer(bound)
    actual=zstd.ZSTD_decompress(out,bound,ptr,size)
    require(not zstd.ZSTD_isError(actual) and 0<actual<=bound,"Embedded asset decompression failed")
    # No filesystem extraction; read only the one regular archive member.
    with tarfile.open(fileobj=io.BytesIO(out.raw[:actual]),mode="r:") as archive:
        members=[m for m in archive if m.name in ("./bin/k3s","bin/k3s")]
        require(len(members)==1 and members[0].isfile() and 0<members[0].size<=512*2**20,"Unexpected embedded runtime member")
        h=hashlib.sha256()
        with archive.extractfile(members[0]) as runtime:
            for chunk in iter(lambda:runtime.read(1024*1024),b""): h.update(chunk)
        return h.hexdigest()

def verify_runtime(pid):
    proc=pathlib.Path("/proc",pid,"exe")
    link=os.readlink(proc)
    match=re.fullmatch(re.escape(str(RUNTIME_ROOT))+r"/([a-f0-9]{64})/bin/k3s",link)
    require(match,"Unexpected K3s runtime path")
    asset=match[1];path=pathlib.Path(link)
    safe_dir(path.parent);safe_file(path)
    require(real(path)==link,"Runtime path is not canonical")
    if asset not in RUNTIME_PROOF:
        safe_file(BIN);require(BIN.stat().st_size<=150*2**20,"Launcher exceeds size limit")
        raw=BIN.read_bytes()
        require(hashlib.sha256(raw).hexdigest()==BINARY_HASH,"Approved launcher hash mismatch")
        RUNTIME_PROOF[asset]=embedded_runtime_hash(raw,asset)
    expected=RUNTIME_PROOF[asset]
    require(sha(path)==expected,"Extracted runtime differs from approved embedded bytes")
    with proc.open("rb") as f:
        st=os.fstat(f.fileno()); disk=path.stat()
        require(stat.S_ISREG(st.st_mode) and st.st_uid==0 and not st.st_mode&0o022 and (st.st_dev,st.st_ino)==(disk.st_dev,disk.st_ino),"Running runtime inode differs")
        digest=hashlib.sha256()
        for chunk in iter(lambda:f.read(1024*1024),b""): digest.update(chunk)
        require(digest.hexdigest()==expected,"Running executable bytes differ")
    require(property_value("MainPID")==pid and os.readlink(proc)==link,"K3s process changed during verification")
    return {"runtime_asset_sha256":asset,"runtime_sha256":expected}

def check_cluster(hostname,ip):
    pid=property_value("MainPID")
    require(property_value("ActiveState")=="active" and pid.isdigit() and int(pid)>0,"K3s service not active")
    runtime_proof=verify_runtime(pid)
    require(kube("get","--raw=/readyz").strip()=="ok","Local Kubernetes API not ready")
    obj=kubejson("get","nodes")
    require(len(obj["items"])==1,"Expected one node")
    node=obj["items"][0]; labels=node["metadata"]["labels"]
    require(node["metadata"]["name"]==hostname and labels.get("kubernetes.io/hostname")==hostname and node["status"]["nodeInfo"]["kubeletVersion"]==VERSION and any(a["type"]=="InternalIP" and a["address"]==ip for a in node["status"]["addresses"]) and any(c["type"]=="Ready" and c["status"]=="True" for c in node["status"]["conditions"]),"Node identity/version/IP/readiness not verified")
    deployments=kubejson("get","deployments","-n","kube-system")["items"]
    by_name={d["metadata"]["name"]:d for d in deployments}
    for name in ("coredns","local-path-provisioner","metrics-server"):
        require(name in by_name,"System deployment absent: "+name)
        d=by_name[name];want=d["spec"].get("replicas",1);s=d.get("status",{})
        require(want>=1 and s.get("observedGeneration",0)>=d["metadata"]["generation"] and s.get("readyReplicas",0)==want and s.get("availableReplicas",0)==want,"System deployment not ready: "+name)
    require(not any(n.startswith("traefik") for n in by_name),"Unexpected Traefik deployment")
    pods=kubejson("get","pods","-n","kube-system")["items"]
    require(not any(p["metadata"]["name"].startswith(("svclb-","traefik-")) for p in pods),"Unexpected disabled component pods")
    require(all(p.get("status",{}).get("phase")=="Succeeded" or (p.get("status",{}).get("phase")=="Running" and any(c.get("type")=="Ready" and c.get("status")=="True" for c in p["status"].get("conditions",[]))) for p in pods),"System pod not ready")
    require(kubejson("get","storageclass","local-path")["provisioner"]=="rancher.io/local-path","Default local-path provisioner missing")
    return node["metadata"]["uid"],runtime_proof

def wait_ready(hostname,ip):
    deadline=time.monotonic()+420
    while True:
        try:
            uid,proof=check_cluster(hostname,ip)
            print("Running K3s executable matches embedded approved bytes: PASS",flush=True)
            print("Local API, single Ready node and system workloads: PASS",flush=True)
            return uid,proof
        except (RuntimeError,OSError,ValueError,KeyError,subprocess.TimeoutExpired) as exc:
            if time.monotonic()>=deadline:
                raise RuntimeError("K3s readiness timed out: "+str(exc))
            time.sleep(10)

def manifests(hostname):
    sc={"apiVersion":"storage.k8s.io/v1","kind":"StorageClass","metadata":{"name":SC},
        "provisioner":"kubernetes.io/no-provisioner","volumeBindingMode":"WaitForFirstConsumer","reclaimPolicy":"Retain"}
    pv={"apiVersion":"v1","kind":"PersistentVolume","metadata":{"name":PV},
        "spec":{"capacity":{"storage":str(PV_GIB)+"Gi"},"accessModes":["ReadWriteOnce"],"volumeMode":"Filesystem",
                "persistentVolumeReclaimPolicy":"Retain","storageClassName":SC,"local":{"path":str(DATA)},
                "nodeAffinity":{"required":{"nodeSelectorTerms":[{"matchExpressions":[{"key":"kubernetes.io/hostname","operator":"In","values":[hostname]}]}]}}}}
    return sc,pv

def verify_storage_objects(hostname, allow_claim=False):
    safe_dir(DATA)
    require(DATA.stat().st_dev==MOUNT.stat().st_dev,"Data directory is on wrong filesystem")
    if not allow_claim:
        require(not any(DATA.iterdir()),"Unexpected data directory state before AWX deployment")
        free_storage()
    sc,pv=manifests(hostname)
    observed=kubejson("get","storageclass",SC)
    require(all(observed.get(k)==sc[k] for k in ("provisioner","volumeBindingMode","reclaimPolicy")) and observed["metadata"].get("annotations",{}).get("storageclass.kubernetes.io/is-default-class")!="true","StorageClass settings differ")
    observed=kubejson("get","pv",PV)
    require(all(observed["spec"].get(k)==v for k,v in pv["spec"].items()) and (allow_claim or (not observed["spec"].get("claimRef") and observed.get("status",{}).get("phase")=="Available")),"PV settings or Available state differ")
    if allow_claim:
        claim=observed["spec"].get("claimRef")
        require(not claim or (claim.get("namespace")=="awx" and claim.get("name")=="postgres-15-awx-postgres-15-0"),"PV claim identity differs")
    print("Dedicated PostgreSQL StorageClass and 80 GiB PV identity: PASS",flush=True)
    return observed["metadata"]["uid"]


# AWX-007 release pins: content integrity, not publisher identity attestation.
COMMIT = "dd37ebd440edf953d822f2c134833a44a8e77532"
RELEASE = "2.19.1"
NS = "awx"
DEPLOY = "awx-operator-controller-manager"
SA = DEPLOY
SERVICE = DEPLOY+"-metrics-service"
IMAGES = {
    "awx-manager": ("ansible/awx-operator", "sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901", "sha256:53ac69ccc5d8f492f92daa9bfee894797a3aa091bc9291c80b333ebc04779a33"),
    "kube-rbac-proxy": ("brancz/kube-rbac-proxy", "sha256:2c7b120590cbe9f634f5099f2cbb91d0b668569023a81505ca124a5c437e7663", "sha256:a02db6144ae2a082e799f0c3a4ecd82f28a91dbd9885040221ff904e957ab95a"),
}
CRDS = {"awxs.awx.ansible.com":"v1beta1","awxbackups.awx.ansible.com":"v1beta1","awxrestores.awx.ansible.com":"v1beta1","awxmeshingresses.awx.ansible.com":"v1alpha1"}
KINDS = {
    "Namespace": ("v1","namespaces",False,["awx"]),
    "CustomResourceDefinition": ("apiextensions.k8s.io/v1","customresourcedefinitions.apiextensions.k8s.io",False,list(CRDS)),
    "ServiceAccount": ("v1","serviceaccounts",True,[SA]),
    "Role": ("rbac.authorization.k8s.io/v1","roles.rbac.authorization.k8s.io",True,["awx-operator-awx-manager-role","awx-operator-leader-election-role"]),
    "ClusterRole": ("rbac.authorization.k8s.io/v1","clusterroles.rbac.authorization.k8s.io",False,["awx-operator-metrics-reader","awx-operator-proxy-role"]),
    "RoleBinding": ("rbac.authorization.k8s.io/v1","rolebindings.rbac.authorization.k8s.io",True,["awx-operator-awx-manager-rolebinding","awx-operator-leader-election-rolebinding"]),
    "ClusterRoleBinding": ("rbac.authorization.k8s.io/v1","clusterrolebindings.rbac.authorization.k8s.io",False,["awx-operator-proxy-rolebinding"]),
    "ConfigMap": ("v1","configmaps",True,["awx-operator-awx-manager-config"]),
    "Service": ("v1","services",True,[SERVICE]),
    "Deployment": ("apps/v1","deployments.apps",True,[DEPLOY]),
}
STAGES = ("baseline","registry","artifacts","namespace","deploy","ready","pre-restart","verify")
def digest_bytes(data): return hashlib.sha256(data).hexdigest()
def check_digest(data,digest):
    require(re.fullmatch(r"sha256:[a-f0-9]{64}",digest) and "sha256:"+digest_bytes(data)==digest,"Registry content digest mismatch")

# Only exact HTTPS Quay manifest calls; config blobs may be redirected to HTTPS
# object storage. Never forward registry credentials across redirects.
class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self,*args,**kwargs): return None
HTTP = urllib.request.build_opener(NoRedirect())
ACCEPT = ", ".join(("application/vnd.oci.image.index.v1+json","application/vnd.docker.distribution.manifest.list.v2+json","application/vnd.oci.image.manifest.v1+json","application/vnd.docker.distribution.manifest.v2+json"))
def get_http(url,headers,allow_blob_redirect=False):
    for _ in range(5):
        u=urllib.parse.urlsplit(url)
        require(u.scheme=="https" and u.hostname and not u.username and not u.password and u.port in (None,443),"Unsafe registry URL")
        try:
            with HTTP.open(urllib.request.Request(url,headers=headers),timeout=30) as resp:
                require(resp.status==200,"Registry HTTP status unexpected")
                data=resp.read(4*1024*1024+1)
                require(0<len(data)<=4*1024*1024,"Registry response size invalid")
                return data
        except urllib.error.HTTPError as exc:
            if exc.code==401:
                raise
            require(allow_blob_redirect and exc.code in (301,302,303,307,308) and exc.headers.get("Location"),"Registry HTTP request failed")
            url=urllib.parse.urljoin(url,exc.headers["Location"])
            headers={k:v for k,v in headers.items() if k.lower()!="authorization"}
    raise RuntimeError("Registry redirect limit exceeded")

def key(o):
    return (o["kind"],o["metadata"]["name"])
def expected_keys():
    return {(k,n) for k,(_,_,_,names) in KINDS.items() for n in names}
def inventory(objects):
    require(len(objects)==16 and {key(o) for o in objects}==expected_keys(),"Unexpected rendered resource inventory")
    for o in objects:
        api,_,namespaced,_=KINDS[o["kind"]]
        require(o["apiVersion"]==api and o["metadata"].get("namespace","")==("awx" if namespaced else ""),"Unexpected rendered API or namespace")
        require(not o["metadata"].get("ownerReferences") and not o["metadata"].get("finalizers"),"Unexpected render metadata")
        if o["kind"]=="CustomResourceDefinition":
            require(o["spec"]["group"]=="awx.ansible.com" and o["spec"]["scope"]=="Namespaced" and any(v["name"]==CRDS[o["metadata"]["name"]] and v["served"] and v["storage"] for v in o["spec"]["versions"]),"Unexpected CRD settings")
        if o["kind"] in ("RoleBinding","ClusterRoleBinding"):
            require(o["roleRef"]["name"]!="cluster-admin" and (o["subjects"]==[{"kind":"ServiceAccount","name":SA,"namespace":NS}] or (o["kind"]=="RoleBinding" and o["subjects"]==[{"kind":"ServiceAccount","name":SA}])),"Unexpected RBAC subjects")
    return {key(o):o for o in objects}

def jsonbytes(o): return (json.dumps(o,sort_keys=True,indent=2)+"\n").encode()
def verify_render(directory,saved):
    require(set(saved["render_hashes"])=={"upstream-render.yaml","namespace.json","operator.json"},"Prior operator artifact list changed")
    require(all(sha(directory/name)==h for name,h in saved["render_hashes"].items()),"Prior operator artifact changed")
    for name,proof in saved["registry"].items():
        for suffix,field in (("index","index"),("manifest","child"),("config","config")):
            require("sha256:"+sha(directory/(name+"-"+suffix+".json"))==proof[field],"Prior operator registry artifact changed")
    objects=[json.loads((directory/"namespace.json").read_text())]+json.loads((directory/"operator.json").read_text())["items"]
    inventory(objects)
    return objects
def resource_get(kind,name):
    _,rtype,namespaced,_=KINDS[kind]
    text=kube("get",rtype,name,*(["-n",NS] if namespaced else []),"--ignore-not-found","-o","json")
    return json.loads(text) if text else None
def check_absence(namespace_exists=False):
    for kind,(_,_,namespaced,names) in KINDS.items():
        if kind=="Namespace" and namespace_exists: continue
        if namespaced and not namespace_exists: continue
        for name in names:
            require(resource_get(kind,name) is None,"Unexpected existing resource: "+kind+"/"+name)
    if namespace_exists: check_namespace(False)
    require(not kubejson("get","pvc","-A")["items"],"Unexpected existing PVC")

def check_namespace(deployed):
    ns=resource_get("Namespace",NS)
    require(ns is not None and ns["status"]["phase"]=="Active","AWX namespace not Active")
    # Never read Secret contents. New namespace may have Kubernetes-generated
    # default service account and CA ConfigMap. Other workload types forbidden.
    allowed={"serviceaccounts":{"default",SA} if deployed else {"default"},
             "configmaps":{"kube-root-ca.crt","awx-operator-awx-manager-config"} if deployed else {"kube-root-ca.crt"},
             "deployments":{DEPLOY} if deployed else set(),"services":{SERVICE} if deployed else set(),
             "roles":set(KINDS["Role"][3]) if deployed else set(),"rolebindings":set(KINDS["RoleBinding"][3]) if deployed else set()}
    for r,names in allowed.items():
        require({x["metadata"]["name"] for x in kubejson("get",r,"-n",NS)["items"]}<=names,"Unexpected AWX namespace objects: "+r)
    for r in ("statefulsets","daemonsets","jobs","cronjobs","persistentvolumeclaims","ingresses","networkpolicies","horizontalpodautoscalers"):
        require(not kubejson("get",r,"-n",NS)["items"],"Unexpected AWX namespace objects: "+r)
    if not deployed:
        for r in ("pods","replicasets","leases"):
            require(not kubejson("get",r,"-n",NS)["items"],"Unexpected pre-install namespace objects: "+r)
    return ns["metadata"]["uid"]

def matches_expected(observed,desired):
    # API defaults may add fields, but all desired values and list ordering must remain.
    if isinstance(desired,dict):
        return isinstance(observed,dict) and all(k in observed and matches_expected(observed[k],v) for k,v in desired.items())
    if isinstance(desired,list):
        return isinstance(observed,list) and len(observed)==len(desired) and all(matches_expected(a,b) for a,b in zip(observed,desired))
    return observed==desired

def matches_resource(live,obj):
    # R01 compared the upstream Role's null creationTimestamp to the API's
    # generated UTC timestamp. Only normalize this top-level metadata field.
    if live is None: return False
    desired=copy.deepcopy(obj)
    if desired["metadata"].get("creationTimestamp","absent") is None:
        created=live.get("metadata",{}).get("creationTimestamp","")
        if not isinstance(created,str) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z",created): return False
        desired["metadata"].pop("creationTimestamp")
    if obj["kind"] in ("Role","ClusterRole") and live.get("rules")!=obj.get("rules"): return False
    if obj["kind"] in ("RoleBinding","ClusterRoleBinding") and live.get("roleRef")!=obj.get("roleRef"): return False
    # Retain original strict desired field comparison, including subject lists,
    # CRD schema, image/security/resource settings and all other metadata.
    return matches_expected(live,desired)

def verify_operator(directory,saved, application=False, recovery=False):
    objects=verify_render(directory,saved)
    nsuid=resource_get("Namespace",NS)["metadata"]["uid"] if application else check_namespace(True)
    require(nsuid==saved["namespace_uid"],"Namespace identity changed")
    ids={}
    for obj in objects:
        kind,name=key(obj);live=resource_get(kind,name)
        require(matches_resource(live,obj),"Live resource differs: "+kind+"/"+name)
        ids[kind+"/"+name]=live["metadata"]["uid"]
        if kind=="CustomResourceDefinition":
            require(any(c["type"]=="Established" and c["status"]=="True" for c in live["status"]["conditions"]),"CRD not Established")
            if application and name=="awxs.awx.ansible.com":
                require([(o["metadata"]["namespace"],o["metadata"]["name"]) for o in kubejson("get",name,"-A")["items"]]==[("awx","awx")],"Unexpected AWX instances")
            elif recovery and name=="awxrestores.awx.ansible.com":
                require([(o["metadata"]["namespace"],o["metadata"]["name"]) for o in kubejson("get",name,"-A")["items"]]==[("awx","secureheadway-awx-restore")],"Unexpected restore resources")
            else: require(not kubejson("get",name,"-A")["items"],"Unexpected AWX custom resources")
    dep=resource_get("Deployment",DEPLOY)
    st=dep["status"]
    require(st.get("observedGeneration",0)>=dep["metadata"]["generation"] and all(st.get(x,0)==1 for x in ("replicas","readyReplicas","availableReplicas","updatedReplicas")),"Operator Deployment not Ready")
    podspec=dep["spec"]["template"]["spec"]
    require(not podspec.get("imagePullSecrets") and not podspec.get("hostNetwork") and not podspec.get("hostPID") and not podspec.get("hostIPC"),"Unexpected operator pod settings")
    pods=kubejson("get","pods","-n",NS)["items"]
    if application: pods=[p for p in pods if p["metadata"]["name"].startswith(DEPLOY+"-")]
    require(len(pods)==1,"Expected exactly one operator pod")
    pod=pods[0];pname=pod["metadata"]["name"];pu=pod["metadata"]["uid"]
    require(not pod["spec"].get("imagePullSecrets") and not any(pod["spec"].get(k) for k in ("hostNetwork","hostPID","hostIPC")) and not pod["spec"].get("initContainers") and not pod["spec"].get("ephemeralContainers"),"Unexpected live pod settings")
    require(matches_expected(pod["spec"],podspec),"Live pod spec differs from reviewed Deployment")
    require(pod["status"]["phase"]=="Running" and any(c["type"]=="Ready" and c["status"]=="True" for c in pod["status"]["conditions"]) and pod["spec"]["serviceAccountName"]==SA,"Operator pod not Ready")
    rs=kubejson("get","replicasets","-n",NS)["items"]
    if application: rs=[r for r in rs if r["metadata"]["name"].startswith(DEPLOY+"-")]
    require(len(rs)==1 and any(o["uid"]==ids["Deployment/"+DEPLOY] for o in rs[0]["metadata"].get("ownerReferences",[])) and any(o["uid"]==rs[0]["metadata"]["uid"] for o in pod["metadata"].get("ownerReferences",[])),"Operator ownership chain differs")
    statuses={c["name"]:c for c in pod["status"]["containerStatuses"]}
    require(set(statuses)==set(IMAGES) and len(pod["spec"]["containers"])==2,"Unexpected containers")
    identities={}
    for c in pod["spec"]["containers"]:
        n=c["name"];p=saved["registry"][n];status=statuses[n]
        require(c["securityContext"]["allowPrivilegeEscalation"] is False and c["securityContext"]["capabilities"]["drop"]==["ALL"] and not c["securityContext"].get("privileged"),"Unexpected live container security")
        require(c["image"]==p["repository"]+"@"+p["index"] and status["ready"] and "running" in status["state"],"Container not Ready or image spec differs")
        image_id=status["imageID"].split("://")[-1]
        actual=image_id.rsplit("@",1)[-1]
        require(actual in (p["index"],p["child"],p["config"]) and ("@" not in image_id or image_id.rsplit("@",1)[0]==p["repository"]),"Running container image identity differs")
        identities[n]=actual
    leases=kubejson("get","leases","-n",NS)["items"]
    require(len(leases)==1 and leases[0]["metadata"]["name"] in ("awx-operator","811c9dc5.ansible.com") and leases[0]["spec"].get("holderIdentity","").startswith(pname+"_") and leases[0]["spec"].get("renewTime"),"Operator leader lease not verified")
    renewal=datetime.datetime.fromisoformat(leases[0]["spec"]["renewTime"].replace("Z","+00:00"))
    age=(datetime.datetime.now(datetime.timezone.utc)-renewal).total_seconds()
    require(-5<=age<=int(leases[0]["spec"]["leaseDurationSeconds"])+5,"Leader lease renewal not current")
    slices=kubejson("get","endpointslices","-n",NS,"-l","kubernetes.io/service-name="+SERVICE)["items"]
    require(any(e.get("conditions",{}).get("ready") is True and e.get("targetRef",{}).get("uid")==pu for s in slices for e in s["endpoints"]),"Metrics endpoint not Ready")
    svc=resource_get("Service",SERVICE)["spec"]
    require(svc["type"]=="ClusterIP" and not svc.get("externalIPs") and not svc.get("externalName"),"Metrics service unexpectedly exposed")
    if not application: require(not kubejson("get","pvc","-A")["items"],"Unexpected PVC")
    require(not saved.get("resource_uids") or ids==saved["resource_uids"],"Operator resource identities changed")
    print("Operator CRDs, workload, images, leader lease, internal metrics and resource inventory: PASS",flush=True)
    return ids,identities


APP_IMAGES = {'postgres': {'repository': 'quay.io/sclorg/postgresql-15-c9s', 'tag': 'latest', 'index': 'sha256:60d26c871acef3980287384c0d0dbd8cdddcbbac367ff40f88c15553cc387599', 'amd64': 'sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4', 'config': 'sha256:3d129c5da5d9b17489beb2bbfd069916404c143370a3509f8fa2f0586a78a0b0', 'version': {'VERSION': '9', 'POSTGRESQL_VERSION': '15'}, 'created': '2026-12-02T22:23:21.645079263Z'}, 'ee': {'repository': 'quay.io/ansible/awx-ee', 'tag': '24.6.1', 'index': 'sha256:89593d2a0268acacdbd1c075d8810ab50d961cf7769e36de19219bb6cb4efcc1', 'amd64': 'sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b', 'config': 'sha256:f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217', 'version': {}, 'created': '2024-07-02T12:13:13.790634381Z'}, 'projects-init': {'repository': 'quay.io/centos/centos', 'tag': 'stream9', 'index': 'sha256:b33c02027732769fe042ef2c4b9ae7ba3f60bd9c04cc4bc0bae4ab99b25c9da9', 'amd64': 'sha256:4749356721783432b676d1af390d3c67df1a59e6de5831d6d5ca8b619ef005ec', 'config': 'sha256:8b6829ce37560d2ac362828428c9895b24a3930c3e59fe830d648da2660b3a4a', 'version': {}, 'created': '2026-12-16T01:51:25.572491588Z'}, 'awx': {'repository': 'quay.io/ansible/awx', 'tag': '24.6.1', 'index': 'sha256:5d47e132014ae4c6a026a2e8f19ce7b3cf3c8f313d59e44fdfa95cd9f3669209', 'amd64': 'sha256:07f20882f1f163c0071945e03544a165c2a4e275164c1bf5f0111cd0821fa736', 'config': 'sha256:87ab0ba4bf6828b060bd4d035e412eb633c58028be24ac4e22b0756b128cb7a1', 'version': {}, 'created': '2024-07-02T20:18:16.575863138Z'}, 'redis': {'repository': 'registry-1.docker.io/library/redis', 'tag': '7', 'index': 'sha256:19f8c410eb398a34e767a57c9fd37cb9fb6e8c7b34439db8e8b856d861c10669', 'amd64': 'sha256:f8dada23a30c9fb17a076b41caffd5e0fa2f9cb8e8d4fbd6a433fff301b7a102', 'config': 'sha256:a2b507fe6b2e82fcb18886555c8366638942bc435c61b4d93d76296dd34ae500', 'version': {'REDIS_VERSION': '7.4.12'}, 'created': '2026-12-19T02:33:27.710884526Z'}}
STAGES=("baseline","registry","prepare","deploy","database","application","https","verify")
AWX_VERSION="24.6.1"
NGINX_VERSION="1.24.0-2ubuntu7.23"
CLAIM="postgres-15-awx-postgres-15-0"
CERT_DIR=pathlib.Path("/etc/nginx/secureheadway-awx")
CERT=CERT_DIR/"server.crt"
KEY=CERT_DIR/"server.key"
SITE=pathlib.Path("/etc/nginx/sites-enabled/secureheadway-awx.conf")
def repo_name(p):
    return "docker.io/library/redis" if p["repository"]=="registry-1.docker.io/library/redis" else p["repository"]
def pinned(name):
    p=APP_IMAGES[name];return repo_name(p)+":"+p["tag"]+"@"+p["amd64"]

def app_get(p,kind,digest):
    host,repo=p["repository"].split("/",1)
    require(host in ("quay.io","registry-1.docker.io") and re.fullmatch(r"sha256:[a-f0-9]{64}",digest),"Invalid registry request")
    url=f"https://{host}/v2/{repo}/{kind}/{digest}"
    headers={"Accept":ACCEPT if kind=="manifests" else "application/octet-stream","Accept-Encoding":"identity"}
    try: return get_http(url,headers,kind=="blobs")
    except urllib.error.HTTPError as exc:
        require(exc.code==401 and re.match(r"^Bearer\s",exc.headers.get("WWW-Authenticate",""),re.I),"Invalid registry authentication")
    auth,service=("https://quay.io/v2/auth","quay.io") if host=="quay.io" else ("https://auth.docker.io/token","registry.docker.io")
    obj=json.loads(get_http(auth+"?"+urllib.parse.urlencode({"service":service,"scope":"repository:"+repo+":pull"}),{"Accept":"application/json"}))
    token=obj.get("token") or obj.get("access_token")
    require(isinstance(token,str) and len(token)<16384 and re.fullmatch(r"[A-Za-z0-9._~+/=-]+",token),"Invalid anonymous token")
    headers["Authorization"]="Bearer "+token
    return get_http(url,headers,kind=="blobs")
def verify_app_registry():
    for name,p in APP_IMAGES.items():
        raw=app_get(p,"manifests",p["index"]);check_digest(raw,p["index"]);idx=json.loads(raw)
        require(idx["schemaVersion"]==2,"Invalid registry index")
        desc=[d for d in idx["manifests"] if d.get("platform",{}).get("os")=="linux" and d.get("platform",{}).get("architecture")=="amd64"]
        require(len(desc)==1 and desc[0]["digest"]==p["amd64"],"Approved platform digest differs")
        raw=app_get(p,"manifests",p["amd64"]);check_digest(raw,p["amd64"]);m=json.loads(raw)
        require(len(raw)==desc[0]["size"] and m["schemaVersion"]==2 and m["config"]["digest"]==p["config"] and m["layers"],"Approved image manifest differs")
        raw=app_get(p,"blobs",p["config"]);check_digest(raw,p["config"]);c=json.loads(raw)
        require(len(raw)==m["config"]["size"] and c["os"]=="linux" and c["architecture"]=="amd64","Approved config differs")
        print("Verified image: "+name+" "+p["amd64"],flush=True)
    return APP_IMAGES

SMOKE_SHA = "16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5"
SMOKE_NAME = "secureheadway-awx-smoke-16618f2857b9"
SMOKE_VOLUME = "secureheadway-awx-smoke"
SMOKE_ROOT = "/var/lib/awx/projects/secureheadway-awx-smoke"
SMOKE_FILE = SMOKE_ROOT + "/ansible/playbooks/awx-smoke-test.yml"
SMOKE_KEY = "awx-smoke-test.yml"
SMOKE_VOLUMES = "- name: secureheadway-awx-smoke\n  configMap:\n    name: secureheadway-awx-smoke-16618f2857b9\n    defaultMode: 292\n    items:\n      - key: awx-smoke-test.yml\n        path: awx-smoke-test.yml"
SMOKE_MOUNTS = "- name: secureheadway-awx-smoke\n  mountPath: /var/lib/awx/projects/secureheadway-awx-smoke/ansible/playbooks/awx-smoke-test.yml\n  subPath: awx-smoke-test.yml\n  readOnly: true"

def smoke_manifest(encoded):
    raw=base64.b64decode(encoded,validate=True)
    require(len(raw)==720 and digest_bytes(raw)==SMOKE_SHA and base64.b64encode(raw).decode()==encoded,"Local smoke playbook digest differs")
    return {"apiVersion":"v1","kind":"ConfigMap","metadata":{"name":SMOKE_NAME,"namespace":NS},"immutable":True,"binaryData":{SMOKE_KEY:encoded}}

def verify_smoke_manifest(directory,saved):
    path=directory/"smoke.json";safe_file(path)
    m=json.loads(path.read_text())
    require(sha(path)==saved["smoke_manifest_sha256"] and m==smoke_manifest(m["binaryData"][SMOKE_KEY]),"Reviewed smoke manifest differs")
    return path

def check_smoke_config(expected_uid=None):
    m=kubejson("get","configmap",SMOKE_NAME,"-n",NS)
    expected=smoke_manifest(m["binaryData"][SMOKE_KEY])
    require(all(m.get(k)==v for k,v in expected.items() if k!="metadata") and all(m["metadata"].get(k)==v for k,v in expected["metadata"].items())
            and not m.get("data"),"Local smoke ConfigMap differs")
    uid=m["metadata"]["uid"]
    require(re.fullmatch(UUID_RE,uid) and (expected_uid is None or uid==expected_uid),"Local smoke ConfigMap identity changed")
    return uid

def check_smoke_mount(spec,container):
    volumes=[v for v in spec["volumes"] if v["name"]==SMOKE_VOLUME]
    require(len(volumes)==1,"Missing or duplicate smoke volume")
    cv=volumes[0]["configMap"]
    require(cv["name"]==SMOKE_NAME and cv["defaultMode"]==292 and cv["items"]==[{"key":SMOKE_KEY,"path":SMOKE_KEY}] and not cv.get("optional"),"Smoke volume source differs")
    cs=[c for c in spec["containers"] if c["name"]==container]
    require(len(cs)==1,"Smoke container missing")
    ms=[m for m in cs[0].get("volumeMounts",[]) if m["mountPath"]==SMOKE_FILE or m["name"]==SMOKE_VOLUME]
    require(len(ms)==1 and all(ms[0].get(k)==v for k,v in {"name":SMOKE_VOLUME,"mountPath":SMOKE_FILE,"subPath":SMOKE_KEY,"readOnly":True}.items()) and not ms[0].get("subPathExpr"),"Smoke file mount differs")
    require(not any(m["mountPath"].startswith(SMOKE_ROOT+"/") and m["mountPath"]!=SMOKE_FILE for m in cs[0].get("volumeMounts",[])),"Unexpected nested smoke project mount")

def check_smoke_bytes(pod,container):
    # Inspect the regular single-file mount, not a ConfigMap directory symlink.
    code="""import os,stat,hashlib,json,sys
r=sys.argv[1]; p=r+'/ansible/playbooks/awx-smoke-test.yml'
entries=[]
if not stat.S_ISDIR(os.lstat(r).st_mode): raise RuntimeError('project root')
for d,ds,fs in os.walk(r,followlinks=False):
    for n in ds+fs:
        f=os.path.join(d,n); st=os.lstat(f)
        if stat.S_ISLNK(st.st_mode): raise RuntimeError('symlink')
        entries.append(os.path.relpath(f,r))
st=os.lstat(p)
if sorted(entries)!=['ansible','ansible/playbooks','ansible/playbooks/awx-smoke-test.yml'] or not stat.S_ISREG(st.st_mode) or st.st_mode&0o222: raise RuntimeError('project layout')
with open(p,'rb') as f: raw=f.read(721)
print(json.dumps({'sha256':hashlib.sha256(raw).hexdigest(),'bytes':len(raw)}))
"""
    actual=json.loads(kube("exec",pod,"-n",NS,"-c",container,"--","python3","-I","-c",code,SMOKE_ROOT))
    require(actual=={"sha256":SMOKE_SHA,"bytes":720},"Mounted smoke playbook differs")
    return actual["sha256"]

def app_manifest(ip):
    spec={"service_type":"ClusterIP","ingress_type":"none","replicas":1,"admin_user":"admin",
          "postgres_storage_class":SC,"postgres_storage_requirements":{"requests":{"storage":"80Gi"}},
          "postgres_data_volume_init":True,"postgres_keep_pvc_after_upgrade":True,"projects_persistence":False,
          "image_pull_policy":"IfNotPresent","image_pull_secrets":[],
          "control_plane_ee_image":pinned("ee"),"ee_images":[{"name":"AWX EE 24.6.1","image":pinned("ee")}],
          "init_projects_container_image":pinned("projects-init"),
          "csrf_cookie_secure":"True","session_cookie_secure":"True",
          "extra_settings":[{"setting":"SECURE_PROXY_SSL_HEADER","value":"('HTTP_X_FORWARDED_PROTO', 'https')"},
                            {"setting":"CSRF_TRUSTED_ORIGINS","value":repr(["https://"+ip])}]}
    spec.update(extra_volumes=SMOKE_VOLUMES,task_extra_volume_mounts=SMOKE_MOUNTS,web_extra_volume_mounts=SMOKE_MOUNTS)
    for field,name in (("image","awx"),("postgres_image","postgres"),("redis_image","redis"),("init_container_image","ee")):
        p=APP_IMAGES[name];spec[field]=repo_name(p);spec[field+"_version"]=p["tag"]+"@"+p["amd64"]
    return {"apiVersion":"awx.ansible.com/v1beta1","kind":"AWX","metadata":{"name":"awx","namespace":NS},"spec":spec}
def recovery_proof(vmid, digest):
    # Only an actual completed native restore and exact root-owned receipt is eligible.
    require(re.fullmatch(r"[a-f0-9]{64}",digest),"Invalid recovery archive hash")
    path=pathlib.Path("/var/lib/secureheadway-awx-recovery")/vmid/"restore.json"
    safe_dir(path.parent);safe_file(path)
    require(stat.S_IMODE(path.stat().st_mode)==0o600,"Restore receipt must be private")
    proof=json.loads(path.read_text())
    require(proof["status"]=="RESTORED_PENDING_VERIFICATION" and proof["vmid"]==vmid
            and proof["archive_sha256"]==digest and re.fullmatch(UUID_RE,proof["source_vmid"])
            and proof["source_vmid"]!=vmid and proof["key_match"] is True and proof["sampled_data_match"] is True,"Native restore receipt differs")
    r=kubejson("get","awxrestore","secureheadway-awx-restore","-n",NS)
    spec=r["spec"]
    require(r["metadata"]["uid"]==proof["restore_uid"] and r["status"]["restoreComplete"] is True
            and spec["deployment_name"]=="awx" and spec["backup_pvc"]=="secureheadway-awx-recovery-stage"
            and spec["backup_dir"]=="/backups/recovery" and spec.get("force_drop_db",False) is False
            and spec["postgres_image"]==APP_IMAGES["postgres"]["repository"]
            and spec["postgres_image_version"]==APP_IMAGES["postgres"]["tag"]+"@"+APP_IMAGES["postgres"]["amd64"]
            and proof["management_image"] in (APP_IMAGES["postgres"]["index"],APP_IMAGES["postgres"]["amd64"],APP_IMAGES["postgres"]["config"]),"Native restore object or image differs")
    c=kubejson("get","pvc","secureheadway-awx-recovery-stage","-n",NS)
    require(c["metadata"]["uid"]==proof["staging_claim_uid"] and c["status"]["phase"]=="Bound"
            and c["spec"]["volumeName"]!=PV and c["spec"]["storageClassName"]=="local-path","Recovery staging claim differs")
    cr=kubejson("get","awx","awx","-n",NS)
    require(cr["metadata"]["uid"]==proof["awx_uid"],"Recovered AWX identity differs")
    require(cr["spec"]["secret_key_secret"]==proof["key_name"],"Restored key reference differs")
    private_key=kubejson("get","secret",proof["key_name"],"-n",NS)["data"]["secret_key"]
    require(hashlib.sha256(base64.b64decode(private_key,validate=True)).hexdigest()==proof["key_sha256"],"Restored encryption key differs")
    require(proof["smoke_sha256"]==SMOKE_SHA and check_smoke_config(proof["smoke_config_uid"])==proof["smoke_config_uid"],"Restored smoke source differs")
    return {k:proof[k] for k in ("smoke_sha256","smoke_config_uid","archive_sha256","source_vmid","awx_uid","restore_uid","staging_claim_uid","management_image","key_match","sampled_data_match")}

def verify_manifest(directory,ip,saved):
    path=directory/"awx.json";safe_file(path)
    require(sha(path)==saved["manifest_sha256"] and json.loads(path.read_text())==app_manifest(ip),"Reviewed AWX manifest changed")
    verify_smoke_manifest(directory,saved)
    return path
def check_cr(ip,saved):
    cr=kubejson("get","awxs.awx.ansible.com","awx","-n",NS)
    require(matches_expected(cr["spec"],app_manifest(ip)["spec"]),"Live AWX configuration differs")
    require(cr["metadata"]["uid"]==saved["awx_uid"],"AWX identity changed")
    require(saved["smoke_sha256"]==SMOKE_SHA and check_smoke_config(saved["smoke_config_uid"])==saved["smoke_config_uid"],"Smoke source identity differs")
    return cr
def wait_check(fn,message,timeout=900):
    end=time.monotonic()+timeout;next_log=0
    while True:
        try:return fn()
        except (RuntimeError,KeyError,ValueError,subprocess.TimeoutExpired) as exc:
            if time.monotonic()>=end:raise RuntimeError(message+": "+str(exc))
            if time.monotonic()>=next_log:
                print(message+": "+(str(exc) if isinstance(exc,RuntimeError) else type(exc).__name__),flush=True);next_log=time.monotonic()+30
            time.sleep(10)
def pod_images(pod,finished=False):
    spec=pod["spec"];status=pod["status"];require(not spec.get("hostNetwork") and not spec.get("hostPID") and not spec.get("hostIPC") and not spec.get("ephemeralContainers"),"Unexpected application pod host access")
    proof={}
    for f,sf,completed in (("containers","containerStatuses",finished),("initContainers","initContainerStatuses",True)):
        cs=spec.get(f,[]);ss={c["name"]:c for c in status.get(sf,[])}
        require(set(ss)=={c["name"] for c in cs},"Container status inventory incomplete")
        for c in cs:
            names=[n for n in APP_IMAGES if c["image"]==pinned(n)]
            require(len(names)==1,"Unapproved image in application pod")
            p=APP_IMAGES[names[0]];st=ss[c["name"]];actual=st["imageID"].split("://")[-1].rsplit("@",1)[-1]
            require(actual in (p["amd64"],p["config"],p["index"]),"Unapproved running image digest")
            require((st["state"].get("terminated",{}).get("exitCode")==0) if completed else (st.get("ready") and "running" in st["state"]),"Application container not ready/completed")
            proof[c["name"]]=actual
    return proof

def mountinfo_unescape(value):
    return re.sub(r"\\([0-7]{3})",lambda m:chr(int(m[1],8)),value)

def database_mount_rows(raw,device):
    # /proc/self/mountinfo includes FSROOT, major:minor, VFS and superblock options.
    rows=[]
    for line in raw.splitlines():
        fields=line.split()
        require(len(fields)>=10 and "-" in fields[6:],"Malformed kernel mount table")
        if fields[2]!=device:continue
        sep=fields.index("-",6)
        require(len(fields)==sep+4,"Malformed database mount table entry")
        rows.append({"target":mountinfo_unescape(fields[4]),"root":mountinfo_unescape(fields[3]),
                     "source":mountinfo_unescape(fields[sep+2]),"fstype":fields[sep+1],
                     "options":fields[5].split(","),"superoptions":fields[sep+3].split(",")})
    return rows

def postgres_mount_targets(hostname,pv,claim,st,pod):
    # Derive the kubelet pod UID from the live API, never from a printed example.
    require(pv["metadata"]["name"]==PV and pv["spec"]["local"]["path"]==str(DATA)
            and pv["spec"]["claimRef"]["namespace"]==NS and pv["spec"]["claimRef"]["name"]==CLAIM
            and pv["spec"]["claimRef"]["uid"]==claim["metadata"]["uid"]
            and claim["metadata"]["name"]==CLAIM and claim["metadata"]["namespace"]==NS
            and claim["spec"]["volumeName"]==PV and claim["spec"]["storageClassName"]==SC
            and pv["status"]["phase"]=="Bound" and claim["status"]["phase"]=="Bound",
            "Database mount PV/PVC identity differs")
    m=pod["metadata"];spec=pod["spec"];uid=m["uid"]
    require(m["name"]=="awx-postgres-15-0" and m["namespace"]==NS and re.fullmatch(UUID_RE,uid)
            and st["metadata"]["name"]=="awx-postgres-15" and st["metadata"]["namespace"]==NS
            and spec["nodeName"]==hostname and not m.get("deletionTimestamp")
            and any(o.get("uid")==st["metadata"]["uid"] and o.get("kind")=="StatefulSet"
                    and o.get("name")=="awx-postgres-15" and o.get("controller") is True
                    for o in m.get("ownerReferences",[])),"Database mount pod identity differs")
    volumes=[v["name"] for v in spec["volumes"] if v.get("persistentVolumeClaim",{}).get("claimName")==CLAIM]
    require(len(volumes)==1 and volumes[0]=="postgres-15","Database mount claim reference differs")
    prefix="/var/lib/kubelet/pods/"+uid
    allowed={str(MOUNT):"/",prefix+"/volumes/kubernetes.io~local-volume/"+PV:"/data"}
    for field,name in (("initContainers","init"),("containers","postgres")):
        containers=[c for c in spec.get(field,[]) if c["name"]==name]
        require(len(containers)==1,"Database mount container identity differs")
        mounts=[(i,m) for i,m in enumerate(containers[0].get("volumeMounts",[])) if m["name"]==volumes[0]]
        require(len(mounts)==1,"Database container volume mount differs")
        i,mount=mounts[0]
        require(mount.get("subPath")=="data" and not mount.get("subPathExpr")
                and mount.get("mountPath")=="/var/lib/pgsql/data" and not mount.get("readOnly"),
                "Database container subpath differs")
        allowed[prefix+"/volume-subpaths/"+PV+"/"+name+"/"+str(i)]="/data/data"
    # Reject additional container references to this same PVC, including sidecars.
    references=[(f,c["name"]) for f in ("initContainers","containers","ephemeralContainers")
                for c in spec.get(f,[]) for m in c.get("volumeMounts",[]) if m["name"]==volumes[0]]
    require(sorted(references)==sorted([("initContainers","init"),("containers","postgres")]),
            "Unexpected database claim consumer")
    return allowed

def check_database_mount_rows(rows,allowed,source,complete):
    observed={}
    for row in rows:
        target=row["target"]
        require(target in allowed and target not in observed and row["root"]==allowed[target]
                and real(row["source"])==real(source) and row["fstype"]=="ext4"
                and "rw" in row["options"] and "rw" in row["superoptions"],
                "Unexpected database filesystem mount target, root, source or mode")
        observed[target]=row["root"]
    require(str(MOUNT) in observed,"Primary database mount absent")
    require(not complete or observed==allowed,"PostgreSQL bind mounts not all present")
    return observed

def verify_database_mounts(hostname,fs_id,complete=False):
    source=run("findmnt","-n","-o","SOURCE","--mountpoint",str(MOUNT))
    require(run("findmnt","-n","-o","UUID","--mountpoint",str(MOUNT))==fs_id,
            "Database filesystem UUID changed")
    dev=os.stat(source)
    require(stat.S_ISBLK(dev.st_mode) and MOUNT.stat().st_dev==dev.st_rdev,"Database mount device differs")
    device=f"{os.major(dev.st_rdev)}:{os.minor(dev.st_rdev)}"
    rows=database_mount_rows(pathlib.Path("/proc/self/mountinfo").read_text(),device)
    allowed={str(MOUNT):"/"}
    if complete or any(row["target"]!=str(MOUNT) for row in rows):
        pv=kubejson("get","pv",PV)
        claim=kubejson("get","pvc",CLAIM,"-n",NS)
        st=kubejson("get","statefulset","awx-postgres-15","-n",NS)
        pod=kubejson("get","pod","awx-postgres-15-0","-n",NS)
        allowed=postgres_mount_targets(hostname,pv,claim,st,pod)
        # A second read avoids accepting a stale mount table if the pod changed.
        rows=database_mount_rows(pathlib.Path("/proc/self/mountinfo").read_text(),device)
    observed=check_database_mount_rows(rows,allowed,source,complete)
    print("Dedicated filesystem and approved PostgreSQL kubelet mount paths: PASS",flush=True)
    return observed

def db_check(hostname,fs_id,saved):
    require(verify_storage_objects(hostname,True)==saved["pv_uid"],"PV identity changed")
    p=kubejson("get","pv",PV);claims=kubejson("get","pvc","-A")["items"]
    if saved.get("recovery"):
        allowed={(NS,CLAIM),(NS,"secureheadway-awx-recovery-stage")}
        require({(x["metadata"]["namespace"],x["metadata"]["name"]) for x in claims}==allowed and len(claims)==2,"Unexpected recovery PVC inventory")
        stage=next(x for x in claims if x["metadata"]["name"]=="secureheadway-awx-recovery-stage")
        require(stage["metadata"]["uid"]==saved["recovery"]["staging_claim_uid"] and stage["spec"]["volumeName"]!=PV,"Staging claim changed")
        c=next(x for x in claims if x["metadata"]["name"]==CLAIM)
    else:
        require(len(claims)==1,"Unexpected number of PVCs")
        c=claims[0]
    m=c["metadata"];spec=c["spec"]
    require(m["name"]==CLAIM and m["namespace"]==NS and c["status"]["phase"]=="Bound" and p["status"]["phase"]=="Bound" and spec["volumeName"]==PV and spec["storageClassName"]==SC and spec["resources"]["requests"]["storage"]=="80Gi" and spec["accessModes"]==["ReadWriteOnce"] and p["spec"]["claimRef"]["uid"]==m["uid"],"Dedicated PV/PVC not correctly bound")
    st=kubejson("get","statefulset","awx-postgres-15","-n",NS)
    require(st["spec"]["replicas"]==1 and st["status"].get("readyReplicas")==1,"PostgreSQL StatefulSet not ready")
    pod=kubejson("get","pod","awx-postgres-15-0","-n",NS)
    require(pod["spec"]["nodeName"]==hostname and any(o["uid"]==st["metadata"]["uid"] for o in pod["metadata"]["ownerReferences"]),"PostgreSQL pod ownership/node differs")
    v=[v["name"] for v in pod["spec"]["volumes"] if v.get("persistentVolumeClaim",{}).get("claimName")==CLAIM]
    require(len(v)==1 and any(c["name"]=="postgres" and any(x["name"]==v[0] and x["mountPath"]=="/var/lib/pgsql/data" for x in c["volumeMounts"]) for c in pod["spec"]["containers"]),"PostgreSQL container mount not verified")
    require(any(DATA.iterdir()) and DATA.stat().st_dev==MOUNT.stat().st_dev,"Database not initialized on dedicated filesystem")
    mounts=verify_database_mounts(hostname,fs_id,True)
    imgs=pod_images(pod)
    require("accepting connections" in kube("exec","-n",NS,"awx-postgres-15-0","-c","postgres","--","pg_isready"),"PostgreSQL not accepting connections")
    if saved.get("claim_uid"):require(saved["claim_uid"]==m["uid"],"PVC identity changed")
    return {"claim_uid":m["uid"],"postgres_statefulset_uid":st["metadata"]["uid"],"postgres_images":imgs,"postgres_mounts":mounts}

def service_ip():
    services=kubejson("get","services","-n",NS)["items"]
    expected={"awx-service","awx-postgres-15",SERVICE}
    require({o["metadata"]["name"] for o in services}==expected,"Unexpected AWX service inventory")
    for o in services:
        sp=o["spec"];require(sp["type"]=="ClusterIP" and not sp.get("externalIPs") and not sp.get("externalName") and not any(x.get("nodePort") for x in sp["ports"]),"Unexpected external service")
    require(not kubejson("get","ingresses","-n",NS)["items"],"AWX ingress unexpectedly present")
    svc=next(o for o in services if o["metadata"]["name"]=="awx-service")["spec"]
    require(any(x["port"]==80 for x in svc["ports"]),"AWX HTTP service missing")
    return str(ipaddress.IPv4Address(svc["clusterIP"]))
def http_ping(url,context=None):
    opener=urllib.request.build_opener(urllib.request.ProxyHandler({}),NoRedirect(),urllib.request.HTTPSHandler(context=context))
    with opener.open(url+"/api/v2/ping/",timeout=15) as r:
        require(r.status==200,"AWX ping HTTP error")
        o=json.loads(r.read(65536))
    require(o.get("version")==AWX_VERSION and o.get("ha") is False,"AWX API version or HA state differs")
    return o
def app_check(ip,hostname,fs_id,saved):
    cr=check_cr(ip,saved);conditions={c["type"]:c["status"] for c in cr["status"]["conditions"]}
    require(cr["status"].get("version")==AWX_VERSION and conditions.get("Running")=="True" and conditions.get("Successful")=="True" and conditions.get("Failure")=="False","AWX reconciliation not successful")
    result=db_check(hostname,fs_id,saved);pods=kubejson("get","pods","-n",NS)["items"];proof={}
    smoke=dict(configmap_uid=saved["smoke_config_uid"],sha256=SMOKE_SHA,bytes=720,local_path="secureheadway-awx-smoke",playbook="ansible/playbooks/awx-smoke-test.yml")
    for name,count in (("awx-web",3),("awx-task",4)):
        d=kubejson("get","deployment",name,"-n",NS);st=d["status"]
        require(d["spec"]["replicas"]==1 and all(st.get(k)==1 for k in ("readyReplicas","availableReplicas","updatedReplicas")) and st["observedGeneration"]>=d["metadata"]["generation"],"AWX deployment not ready: "+name)
        ps=[p for p in pods if p["metadata"]["labels"].get("app.kubernetes.io/name")==name]
        require(len(ps)==1 and ps[0]["spec"]["nodeName"]==hostname and len(ps[0]["spec"]["containers"])==count,"Unexpected AWX pod inventory")
        proof[name]=pod_images(ps[0])
        check_smoke_mount(d["spec"]["template"]["spec"],name)
        check_smoke_mount(ps[0]["spec"],name)
        smoke[name+"_sha256"]=check_smoke_bytes(ps[0]["metadata"]["name"],name)
    job=kubejson("get","job","awx-migration-24.6.1","-n",NS)
    require(job["status"].get("succeeded")==1 and any(x["type"]=="Complete" and x["status"]=="True" for x in job["status"].get("conditions",[])),"Migration job not complete")
    jp=[p for p in pods if p["metadata"]["labels"].get("batch.kubernetes.io/job-name")=="awx-migration-24.6.1"]
    require(len(jp)==1 and jp[0]["status"]["phase"]=="Succeeded","Migration pod incomplete")
    proof["migration"]=pod_images(jp[0],True)
    sip=service_ip();http_ping("http://"+sip)
    require(not saved.get("service_ip") or saved["service_ip"]==sip,"AWX ClusterIP changed; review nginx backend")
    result.update(service_ip=sip,app_images=proof,awx_version=AWX_VERSION,smoke_source=smoke)
    return result
def cert_fingerprint():
    safe_file(CERT);safe_file(KEY);require(stat.S_IMODE(KEY.stat().st_mode)==0o600,"TLS private key permissions differ")
    return hashlib.sha256(ssl.PEM_cert_to_DER_cert(CERT.read_text())).hexdigest()
def tty_approve(prompt):
    with open("/dev/tty","w") as tty: tty.write(prompt+" (Y/N): ");tty.flush()
    with open("/dev/tty","r") as tty: require(tty.readline().strip().upper()=="Y","Operator did not approve")
def nginx_version():
    versions=run("dpkg-query","-W","-f=${db:Status-Abbrev}\t${Version}\n","nginx","nginx-common").splitlines()
    require(versions==["ii \t"+NGINX_VERSION]*2,"NGINX package versions or installation status differ")
    return NGINX_VERSION
APT_SOURCES=b"deb [signed-by=/usr/share/keyrings/ubuntu-archive-keyring.gpg] https://archive.ubuntu.com/ubuntu noble main\ndeb [signed-by=/usr/share/keyrings/ubuntu-archive-keyring.gpg] https://archive.ubuntu.com/ubuntu noble-updates main\ndeb [signed-by=/usr/share/keyrings/ubuntu-archive-keyring.gpg] https://security.ubuntu.com/ubuntu noble-security main\n"

def pending_https_matches(old,identity,previous_attempt,attempt):
    old_attempt=old.get("attempt","")
    return (isinstance(old_attempt,str) and bool(re.fullmatch(r"[a-f0-9]{32}",old_attempt))
            and old_attempt not in (attempt,previous_attempt)
            and old==dict(identity,stage="https",attempt=old_attempt,status="IN_PROGRESS"))

def pristine_nginx():
    # Fail closed on installed, half-installed or residual configuration packages.
    # dpkg-query may return 1 for unmatched patterns, but any matched entry is checked.
    q=subprocess.run(["dpkg-query","-W","-f=${db:Status-Abbrev}\t${binary:Package}\n","nginx*","libnginx-mod-*"],
                     capture_output=True,text=True,timeout=30,env={**os.environ,"LC_ALL":"C"})
    require(q.returncode in (0,1) and all(line.startswith("dpkg-query: no packages found matching ")
            for line in q.stderr.splitlines()),"Unable to verify NGINX package state")
    require(all(re.fullmatch(r"un \t(?:nginx[\w.+:-]*|libnginx-mod-[\w.+:-]+)",line)
            for line in q.stdout.splitlines()),"NGINX installed, partially installed or residual package configuration; review")
    require(not shutil.which("nginx"),"NGINX executable already exists")
    for path in ("/etc/nginx","/usr/sbin/nginx","/usr/sbin/policy-rc.d",
                 "/etc/systemd/system/nginx.service","/etc/systemd/system/nginx.service.d",
                 "/etc/systemd/system/multi-user.target.wants/nginx.service"):
        absent(pathlib.Path(path))
    state=subprocess.run(["systemctl","show","nginx.service","--property=LoadState","--property=ActiveState"],capture_output=True,text=True,timeout=30)
    require(state.returncode in (0,1) and not state.stderr.strip() and set(state.stdout.splitlines())=={"LoadState=not-found","ActiveState=inactive"},"NGINX service already present or state unavailable")
    require(not any(re.search(r":(?:80|443)\s",line) for line in run("ss","-H","-ltn").splitlines()),"HTTP/HTTPS listener already present")

def apt_failure_message(label,output):
    # Report useful bounded diagnostics without echoing URL userinfo or control characters.
    value=re.sub(r"(?i)(https?://)[^/\s@]+@","\\1[REDACTED]@",output)
    value="".join(c for c in value if c in "\n\t" or 32<=ord(c)<127)
    return "Signed Ubuntu APT "+label+" failed:\n"+"\n".join(value.splitlines()[-30:])[-6000:]

def signed_nginx_plan(directory):
    # Separate fresh signed metadata; no persistent APT sources are changed.
    pristine_nginx()
    source=directory/"ubuntu-nginx-R04.list"
    publish(source,APT_SOURCES)
    lists=directory/"apt-lists-R04";absent(lists);safe_dir(lists,create=True)
    apt=["apt-get","-o","Dir::Etc::sourcelist="+str(source),"-o","Dir::Etc::sourceparts=-","-o","Dir::State::lists="+str(lists),"-o","Dir::Cache::pkgcache=","-o","Dir::Cache::srcpkgcache=","-o","APT::Update::Error-Mode=any","-o","APT::Get::AllowUnauthenticated=false","-o","Acquire::AllowInsecureRepositories=false","-o","Acquire::AllowDowngradeToInsecureRepositories=false"]
    def apt_run(*a):
        p=subprocess.run(apt+list(a),capture_output=True,text=True,timeout=300,env={**os.environ,"DEBIAN_FRONTEND":"noninteractive"})
        require(p.returncode==0,apt_failure_message(" ".join(a),p.stderr+"\n"+p.stdout))
        return p.stdout
    apt_run("update")
    pkgs=["nginx="+NGINX_VERSION,"nginx-common="+NGINX_VERSION]
    args=["--no-install-recommends","--no-upgrade","--no-remove","install"]+pkgs
    plan=apt_run("-s",*args)
    require(not re.search(r"^Remv |^Inst \S+ \[",plan,re.M),"APT plan would remove or upgrade existing software")
    print("Approved NGINX package version: "+NGINX_VERSION,flush=True)
    print(plan,flush=True)
    for package in ("nginx","nginx-common"):
        require(len(re.findall(r"^Inst "+re.escape(package)+r"(?::[A-Za-z0-9_-]+)? \("+re.escape(NGINX_VERSION)+r"(?:\s|\))",plan,re.M))==1,"Exact NGINX package missing from simulated installation: "+package)
    return apt_run,args,plan

def nginx_preflight(directory):
    # The fresh-install baseline has no NGINX or AWX deployment. A failed
    # preflight leaves no successful evidence and can be retried safely.
    with tempfile.TemporaryDirectory(prefix="nginx-preflight-",dir=directory) as tmp:
        path=pathlib.Path(tmp);os.chmod(path,0o755)
        _,_,plan=signed_nginx_plan(path)
        print("Exact signed NGINX dependency plan available; no packages installed: PASS",flush=True)
        return {"nginx_preflight_version":NGINX_VERSION,
                "nginx_preflight_plan_sha256":hashlib.sha256(plan.encode()).hexdigest()}

def configure_https(directory,ip,network,sip):
    require(str(ipaddress.ip_address(ip))==ip and ipaddress.ip_address(ip) in ipaddress.ip_network(network),"Invalid HTTPS interface/network")
    apt_run,args,plan=signed_nginx_plan(directory)
    tty_approve("Install only the displayed signed Ubuntu packages")
    require(apt_run("-s",*args)==plan,"APT plan changed")
    policy=pathlib.Path("/usr/sbin/policy-rc.d");absent(policy)
    publish(policy,b"#!/bin/sh\nexit 101\n");os.chmod(policy,0o755)
    try: apt_run("-y",*args)
    finally:
        require(policy.read_bytes()==b"#!/bin/sh\nexit 101\n","Service start policy changed; review")
        policy.unlink()
    require(nginx_version()==NGINX_VERSION,"NGINX package version differs")
    run("systemctl","disable","nginx.service")
    state=subprocess.run(["systemctl","is-active","nginx.service"],capture_output=True,text=True,timeout=15)
    require(state.stdout.strip()=="inactive","Unexpected nginx service state")
    safe_dir(CERT_DIR,create=True)
    run("openssl","req","-x509","-newkey","rsa:3072","-sha256","-nodes","-days","365","-subj","/CN="+ip,"-addext","subjectAltName=IP:"+ip,"-addext","basicConstraints=critical,CA:FALSE","-addext","keyUsage=critical,digitalSignature,keyEncipherment","-addext","extendedKeyUsage=serverAuth","-keyout",str(KEY),"-out",str(CERT))
    os.chmod(KEY,0o600);os.chmod(CERT,0o644)
    default=SITE.parent/"default";require(default.is_symlink() and real(default)=="/etc/nginx/sites-available/default" and set(SITE.parent.iterdir())=={default} and not any(pathlib.Path("/etc/nginx/conf.d").iterdir()),"Unexpected NGINX configuration")
    default.unlink()
    conf=f"""map $http_upgrade $secureheadway_connection_upgrade {{
    default upgrade;
    '' close;
}}
server {{
    listen {ip}:443 ssl;
    server_name {ip};
    ssl_certificate {CERT};
    ssl_certificate_key {KEY};
    ssl_protocols TLSv1.2 TLSv1.3;
    allow {network};
    deny all;
    location / {{
        proxy_pass http://{sip}:80;
        proxy_http_version 1.1;
        proxy_set_header Host {ip};
        proxy_set_header X-Forwarded-Proto https;
        proxy_set_header X-Forwarded-Port 443;
        proxy_set_header X-Forwarded-Host {ip};
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $secureheadway_connection_upgrade;
        proxy_read_timeout 300s;
    }}
}}
"""
    publish(SITE,conf.encode());run("nginx","-t");run("systemctl","enable","--now","nginx.service")
    proof={"nginx_version":NGINX_VERSION,"nginx_config_sha256":sha(SITE),"certificate_sha256":cert_fingerprint(),"certificate_der_b64":__import__("base64").b64encode(ssl.PEM_cert_to_DER_cert(CERT.read_text())).decode("ascii"),"https_url":"https://"+ip,"allowed_network":network}
    verify_https(ip,proof)
    return proof
def verify_https(ip,saved):
    require(run("systemctl","is-active","nginx.service")=="active" and run("systemctl","is-enabled","nginx.service")=="enabled","NGINX not enabled and active")
    require(nginx_version()==saved["nginx_version"] and sha(SITE)==saved["nginx_config_sha256"] and cert_fingerprint()==saved["certificate_sha256"],"NGINX or certificate identity changed")
    ctx=ssl.create_default_context(cafile=str(CERT))
    with socket.create_connection((ip,443),timeout=10) as raw:
        with ctx.wrap_socket(raw,server_hostname=ip) as tls:
            require(hashlib.sha256(tls.getpeercert(binary_form=True)).hexdigest()==saved["certificate_sha256"],"HTTPS peer identity differs")
    http_ping("https://"+ip,ctx)
    print("Verified HTTPS with exact certificate and IP validation: PASS",flush=True)

def main():
    require(len(sys.argv)==26,"Invalid AWX-008 invocation")
    stage,vmid,cfg,token,attempt,hostname,os_bytes,db_bytes,slot,storage_token,machine_id,root_id,part_id,fs_id,prereq_token,ip,network,k3s_token,k3s_attempt,op_token,op_attempt,previous_attempt,login_confirmed,recovery,smoke_b64=sys.argv[1:]
    local_smoke=smoke_manifest(smoke_b64)
    require(stage in STAGES and re.fullmatch(UUID_RE,vmid) and re.fullmatch(r"[A-Fa-f0-9]{64}",cfg)
            and all(re.fullmatch(r"[a-f0-9]{32}",x) for x in (token,attempt,storage_token,machine_id,prereq_token,k3s_token,k3s_attempt,op_token,op_attempt))
            and all(re.fullmatch(UUID_RE,x) for x in (root_id,part_id,fs_id))
            and re.fullmatch(r"[a-z0-9][a-z0-9-]{0,62}",hostname) and str(ipaddress.IPv4Address(ip))==ip
            and network=="auto"
            and (previous_attempt=="none" or re.fullmatch(r"[a-f0-9]{32}",previous_attempt))
            and (recovery=="no" or re.fullmatch(r"[a-f0-9]{64}",recovery))
            and login_confirmed==("yes" if stage=="verify" else "no"),"Invalid identity inputs")
    os_bytes,db_bytes,slot=int(os_bytes),int(db_bytes),int(slot)
    require(slot==3 and db_bytes>=100*2**30 and os.geteuid()==0 and run("hostname","-s")==hostname and run("systemd-detect-virt")=="microsoft" and run("uname","-m")=="x86_64","Wrong execution context or database capacity")
    require(re.search(r'^VERSION_ID="24\.04"$',pathlib.Path("/etc/os-release").read_text(),re.M),"Ubuntu 24.04 required")
    require(pathlib.Path("/etc/machine-id").read_text().strip()==machine_id,"Guest machine changed")
    boot=pathlib.Path("/proc/sys/kernel/random/boot_id").read_text().strip();require(re.fullmatch(UUID_RE,boot),"Boot identity unavailable")
    check_ip(ip)
    matches=[a for i in json.loads(run("ip","-j","-4","addr","show","up")) for a in i.get("addr_info",[]) if a.get("local")==ip and a.get("scope")=="global"]
    require(len(matches)==1 and 8<=int(matches[0]["prefixlen"])<=30,"Unexpected LAN prefix")
    network=str(ipaddress.IPv4Interface(ip+"/"+str(matches[0]["prefixlen"])).network)
    def previous_report(milestone,expected):
        path=pathlib.Path("/var/lib/secureheadway-awx-"+milestone)/vmid/"evidence.json"
        safe_dir(path.parent);safe_file(path);proof=json.loads(path.read_text())
        require(all(proof.get(k)==v for k,v in expected.items()),"AWX-"+milestone+" evidence mismatch")
        return proof
    identity=dict(vmid=vmid,config=cfg,storage_token=storage_token,machine=machine_id,root_uuid=root_id,partuuid=part_id,fs_uuid=fs_id,os_bytes=os_bytes,db_bytes=db_bytes)
    common={k:v for k,v in identity.items() if k!="storage_token"}
    storage=previous_report("004",dict(common,status="PASS",stage="verify",token=storage_token,mount=str(MOUNT)))
    prereq=previous_report("005",dict(identity,status="PASS",stage="verify",token=prereq_token))
    k3s=previous_report("006",dict(identity,status="PASS",stage="verify",token=k3s_token,attempt=k3s_attempt,prereq_token=prereq_token,ip=ip,version=VERSION,pv_gib=PV_GIB))
    require(k3s["restart_boot"]!=k3s["pre_restart_boot"] and k3s["boot"]==k3s["restart_boot"],"Prior restart proof invalid")
    op=previous_report("007",dict(identity,status="PASS",stage="verify",token=op_token,attempt=op_attempt,prereq_token=prereq_token,ip=ip,version=VERSION,pv_gib=PV_GIB,k3s_token=k3s_token,k3s_attempt=k3s_attempt,node_uid=k3s["node_uid"],pv_uid=k3s["pv_uid"],operator_version=RELEASE,source_commit=COMMIT))
    require(op["restart_boot"]!=op["pre_restart_boot"] and op["boot"]==op["restart_boot"],"Prior operator restart proof invalid")
    restoring=recovery!="no" and STAGES.index(stage)>=STAGES.index("deploy")
    allow_claim=STAGES.index(stage)>=STAGES.index("database") or restoring
    def verify_os_storage(allow):
        disks=disk_inventory();root,uuid,source=root_identity(disks,os_bytes);require(uuid==root_id,"OS UUID changed")
        disk,_,_=candidate(disks,root,storage,db_bytes,slot);part,uuid=partition(disk,storage,allow);require(uuid==fs_id,"DB UUID changed")
        mounted_check(part,uuid);verify_swap(source,prereq);verify_modules();verify_sysctl()
        verify_installed(hostname,ip,True);verify_dependency(storage)
        uid,proof=wait_ready(hostname,ip)
        require(uid==k3s["node_uid"] and all(k3s.get(k)==v for k,v in proof.items()),"K3s node/runtime identity changed")
        require(verify_storage_objects(hostname,allow)==k3s["pv_uid"],"PV identity changed")
        if allow:verify_database_mounts(hostname,fs_id,False)
    opdir=pathlib.Path("/var/lib/secureheadway-awx-007")/vmid;safe_dir(opdir)
    safe_dir(BASE,create=True);directory=BASE/vmid;safe_dir(directory,create=True)
    with os.fdopen(os.open(directory/"lock",os.O_RDWR|os.O_CREAT|os.O_NOFOLLOW,0o600),"r+") as lease:
        fcntl.flock(lease,fcntl.LOCK_EX|fcntl.LOCK_NB)
        report=directory/"evidence.json";pending=directory/"pending.json"
        absent(pending)
        saved={}
        if report.exists() or report.is_symlink():safe_file(report);saved=json.loads(report.read_text())
        expected=STAGES[STAGES.index(stage)-1] if stage!="baseline" else None
        require(saved.get("stage")==expected,"Guest stage out of order; review")
        identity.update(token=token,prereq_token=prereq_token,ip=ip,version=VERSION,pv_gib=PV_GIB,k3s_token=k3s_token,k3s_attempt=k3s_attempt,node_uid=k3s["node_uid"],pv_uid=k3s["pv_uid"],operator_version=RELEASE,source_commit=COMMIT,operator_token=op_token,operator_attempt=op_attempt,allowed_network=network)
        identity["recovery_archive"]=recovery
        identity["smoke_sha256"]=SMOKE_SHA
        if saved: require(saved.get("status")=="PASS" and saved["attempt"]==previous_attempt and all(saved.get(k)==v for k,v in identity.items()) and saved["boot"]==boot,"Prior AWX-008 evidence or boot changed")
        else: require(previous_attempt=="none","Unexpected prior attempt");saved=dict(identity)
        if stage!="baseline":
            require(saved.get("nginx_preflight_version")==NGINX_VERSION and re.fullmatch(r"[a-f0-9]{64}",saved.get("nginx_preflight_plan_sha256","")),"Missing exact NGINX preflight evidence")
        verify_os_storage(allow_claim)
        if restoring:
            proof=recovery_proof(vmid,recovery)
            if saved.get("recovery"):require(saved["recovery"]==proof,"Restore receipt changed")
            saved["recovery"]=proof
        verify_operator(opdir,op,allow_claim,restoring)
        print("AWX-007 operator and AWX-006 storage prerequisites verified",flush=True)
        if stage in ("baseline","registry","prepare"):
            require(not kube("get","configmap",SMOKE_NAME,"-n",NS,"--ignore-not-found","-o","name"),"Unexpected existing smoke ConfigMap")
        if stage=="baseline":
            require(os.cpu_count()>=4 and int(re.search(r"^MemTotal:\s+(\d+) kB",pathlib.Path("/proc/meminfo").read_text(),re.M)[1])>=8*1024*1024 and shutil.disk_usage("/").free>=15*2**30,"Insufficient CPU/RAM/free OS disk")
            saved.update(nginx_preflight(directory))
        elif stage=="registry":saved["app_registry"]=verify_app_registry()
        elif stage=="prepare":
            require(saved["app_registry"]==APP_IMAGES,"Approved image evidence differs")
            sm=directory/"smoke.json";absent(sm);publish(sm,jsonbytes(local_smoke))
            kube("create","--dry-run=server","--validate=strict","-f",str(sm));saved["smoke_manifest_sha256"]=sha(sm)
            path=directory/"awx.json";absent(path);publish(path,jsonbytes(app_manifest(ip)))
            kube("create","--dry-run=server","--validate=strict","-f",str(path));saved["manifest_sha256"]=sha(path)
        elif stage=="deploy":
            path=verify_manifest(directory,ip,saved);require(saved["app_registry"]==verify_app_registry(),"Registry proof differs")
            if restoring:
                # Native AWXRestore created the application; never create an empty AWX CR.
                saved["awx_uid"]=saved["recovery"]["awx_uid"]
                saved["smoke_config_uid"]=saved["recovery"]["smoke_config_uid"]
                check_cr(ip,saved)
            else:
                sm=verify_smoke_manifest(directory,saved)
                kube("create","--dry-run=server","--validate=strict","-f",str(sm))
                kube("create","--dry-run=server","--validate=strict","-f",str(path))
                write_json(pending,dict(identity,stage=stage,attempt=attempt,status="IN_PROGRESS"))
                kube("create","--validate=strict","-f",str(sm))
                saved["smoke_config_uid"]=check_smoke_config()
                kube("create","--validate=strict","-f",str(path))
                cr=kubejson("get","awxs.awx.ansible.com","awx","-n",NS);saved["awx_uid"]=cr["metadata"]["uid"];check_cr(ip,saved)
        elif stage=="database":
            check_cr(ip,saved);saved.update(wait_check(lambda:db_check(hostname,fs_id,saved),"Waiting for PostgreSQL"))
        elif stage=="application":
            saved.update(wait_check(lambda:app_check(ip,hostname,fs_id,saved),"Waiting for AWX application",1200))
        elif stage=="https":
            saved.update(app_check(ip,hostname,fs_id,saved))
            pristine_nginx()
            write_json(pending,dict(identity,stage=stage,attempt=attempt,status="IN_PROGRESS",revision="R06"))
            print("HTTPS LAN access restricted to "+network,flush=True)
            tty_approve("Authorize HTTPS on this LAN only")
            saved.update(configure_https(directory,ip,network,saved["service_ip"]))
        else:
            saved.update(app_check(ip,hostname,fs_id,saved));verify_https(ip,saved);saved["administrator_login"]="OPERATOR_CONFIRMED"
        verify_os_storage(allow_claim or stage=="deploy")
        saved.update(stage=stage,attempt=attempt,boot=boot,status="PASS")
        write_json(report,saved)
        if pending.exists():pending.unlink()
        print("AWX-008 guest "+stage+": PASS",flush=True)
try:
    main()
except Exception as exc:
    print("AWX-008 guest FAIL: "+(str(exc) if isinstance(exc,RuntimeError) else type(exc).__name__),file=sys.stderr,flush=True)
    sys.exit(1)

PY
