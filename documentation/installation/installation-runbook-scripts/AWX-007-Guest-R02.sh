#!/usr/bin/env bash
# AWX-007 R02 guest operations. Invoked by the verified Windows controller via sudo.
# Bash launches Python 3 (Ubuntu standard) for structured device and evidence checks.
set -euo pipefail
export LC_ALL=C
exec python3 - "$@" <<'PY'
import datetime, copy, urllib.request, urllib.error, urllib.parse, zipfile, ctypes, fcntl, glob, hashlib, io, ipaddress, json, os, pathlib, re, shlex, shutil, stat, subprocess, sys, tarfile, tempfile, time

LABEL = "AWX-PostgreSQL"
MOUNT = pathlib.Path("/var/lib/awx-postgresql")
BASE = pathlib.Path("/var/lib/secureheadway-awx-007")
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

def partition(disk, saved):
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
    require([m for m in (p.get("mountpoints") or []) if m] == [str(MOUNT)], "Unexpected database partition mounts")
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

def verify_storage_objects(hostname):
    safe_dir(DATA)
    require(DATA.stat().st_dev==MOUNT.stat().st_dev and not any(DATA.iterdir()),"Unexpected data directory state before AWX deployment")
    free_storage()
    sc,pv=manifests(hostname)
    observed=kubejson("get","storageclass",SC)
    require(all(observed.get(k)==sc[k] for k in ("provisioner","volumeBindingMode","reclaimPolicy")) and observed["metadata"].get("annotations",{}).get("storageclass.kubernetes.io/is-default-class")!="true","StorageClass settings differ")
    observed=kubejson("get","pv",PV)
    require(all(observed["spec"].get(k)==v for k,v in pv["spec"].items()) and not observed["spec"].get("claimRef") and observed.get("status",{}).get("phase")=="Available","PV settings or Available state differ")
    print("Dedicated PostgreSQL StorageClass and 80 GiB Available PV: PASS",flush=True)
    return observed["metadata"]["uid"]


SOURCE = [{'path': 'config/default/kustomization.yaml', 'bytes': 872, 'sha256': '28c1bf3f11b52afaf8df331012c2b3de1608abe333cf252b3b5bfecf6c5f0558'}, {'path': 'config/default/manager_auth_proxy_patch.yaml', 'bytes': 1143, 'sha256': '4883cd2752f2223cf80d7ba91014f3f976b0ca63c67887462b5567a02c63eb43'}, {'path': 'config/manager/kustomization.yaml', 'bytes': 316, 'sha256': 'e66b62d386ece6d66b69ed0f5c4b129ba6413ebfe80c19877eec7f45949f7e94'}, {'path': 'config/manager/manager.yaml', 'bytes': 2397, 'sha256': '498a86eb3de2f63a2aa9c2712ab5967ec8f92efe129b769449edf455314f1096'}, {'path': 'config/manager/controller_manager_config.yaml', 'bytes': 897, 'sha256': 'c7d1e4c9a1b9bc2428d9d33bba9764c7d1c51563d02c708dcf7c43658d7b624b'}, {'path': 'config/crd/kustomization.yaml', 'bytes': 405, 'sha256': 'faf370a0439962712754068389aca154750fc8508658bf5c6ff95c0831cc4301'}, {'path': 'config/crd/bases/awx.ansible.com_awxs.yaml', 'bytes': 90998, 'sha256': 'ae553cb0cec8f07d920a541654f59486c66a08ccda53e6f41ccdf14368379ee8'}, {'path': 'config/crd/bases/awx.ansible.com_awxbackups.yaml', 'bytes': 5794, 'sha256': '55a54cb986d2c98ecbfb59cabe5098b2664904ceda0c8cfd96e37064365fba71'}, {'path': 'config/crd/bases/awx.ansible.com_awxrestores.yaml', 'bytes': 5913, 'sha256': '7c383a5ec8dc4aa839336120424a928063c04df27cab2e456bb8ccbcace4c70b'}, {'path': 'config/crd/bases/awx.ansible.com_awxmeshingresses.yaml', 'bytes': 21053, 'sha256': 'b8fbb352b13298b5e5c2cd80b68541e85bd0984162f495ec1266287907d1f4e6'}, {'path': 'config/rbac/kustomization.yaml', 'bytes': 693, 'sha256': 'f2c96481bb1050c3c524222aab0808fefe34117497db20b14fb7f562a851cd0c'}, {'path': 'config/rbac/service_account.yaml', 'bytes': 93, 'sha256': '825ecfe0af80cf0429628f1a210be3fe039b290d399caaa632c014651cc54c52'}, {'path': 'config/rbac/role.yaml', 'bytes': 2490, 'sha256': '12bdc53a44ae0c00d3fb144b26d83e715aede80dfa2c30bd50c628c26cf17f04'}, {'path': 'config/rbac/role_binding.yaml', 'bytes': 254, 'sha256': '221d35eebf2f757d265a3f065f8ad3fc277fbb34aeab649fdf0d118637ff31f7'}, {'path': 'config/rbac/leader_election_role.yaml', 'bytes': 476, 'sha256': '48f377170a622e1c59e5553168144c606e84967ed31f31431b7e3a1f84392f3a'}, {'path': 'config/rbac/leader_election_role_binding.yaml', 'bytes': 274, 'sha256': 'ae75534f40d53d1c287607edd33b4cd54bd613f1ff5d2ff078caeb53f0b685ed'}, {'path': 'config/rbac/auth_proxy_service.yaml', 'bytes': 286, 'sha256': '4e09fd89ec2a92193cd4bcfa6ca4f135c02d8703106d9bef5c268da1d8695032'}, {'path': 'config/rbac/auth_proxy_role.yaml', 'bytes': 280, 'sha256': '711c647635220035fa64424ea9f0398be7d02de1480c2122f108a53254d33dfe'}, {'path': 'config/rbac/auth_proxy_role_binding.yaml', 'bytes': 268, 'sha256': '900e0937fbcfdd4a5d7c44461675babbdd65224f4ef8544f138e5e5060f7d923'}, {'path': 'config/rbac/auth_proxy_client_clusterrole.yaml', 'bytes': 150, 'sha256': '265c1a9eb994019c6f8cf3f919a83452bb3615893d15bedfe65399bc369d7f6f'}]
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

def registry_get(repo,kind,digest):
    require(re.fullmatch(r"sha256:[a-f0-9]{64}",digest),"Invalid registry digest")
    url="https://quay.io/v2/"+repo+"/"+kind+"/"+digest
    headers={"Accept":ACCEPT if kind=="manifests" else "application/octet-stream","Accept-Encoding":"identity"}
    try:
        return get_http(url,headers,kind=="blobs")
    except urllib.error.HTTPError as exc:
        require(exc.code==401 and re.match(r"^Bearer\s",exc.headers.get("WWW-Authenticate",""),re.I),"Registry authentication challenge invalid")
    # Request anonymous repository-scoped token only from the fixed Quay realm.
    auth="https://quay.io/v2/auth?"+urllib.parse.urlencode({"service":"quay.io","scope":"repository:"+repo+":pull"})
    obj=json.loads(get_http(auth,{"Accept":"application/json"}))
    token=obj.get("token") or obj.get("access_token")
    require(isinstance(token,str) and len(token)<16384 and re.fullmatch(r"[A-Za-z0-9._~+/=-]+",token),"Invalid anonymous registry token")
    headers["Authorization"]="Bearer "+token
    return get_http(url,headers,kind=="blobs")

def registry_verify(directory=None):
    proof={}
    for name,(repo,index,child) in IMAGES.items():
        raw=registry_get(repo,"manifests",index);check_digest(raw,index);obj=json.loads(raw)
        require(obj.get("schemaVersion")==2 and obj.get("mediaType") in ("application/vnd.oci.image.index.v1+json","application/vnd.docker.distribution.manifest.list.v2+json"),"Unexpected image index schema")
        platform=[d for d in obj["manifests"] if d.get("platform",{}).get("os")=="linux" and d.get("platform",{}).get("architecture")=="amd64"]
        require(len(platform)==1 and platform[0]["digest"]==child,"Approved linux/amd64 descriptor differs")
        rawchild=registry_get(repo,"manifests",child);check_digest(rawchild,child)
        require(len(rawchild)==platform[0]["size"],"Child descriptor size mismatch")
        m=json.loads(rawchild)
        require(m.get("schemaVersion")==2 and m.get("mediaType") in ("application/vnd.oci.image.manifest.v1+json","application/vnd.docker.distribution.manifest.v2+json") and m.get("layers"),"Unexpected child image manifest")
        config=m["config"]["digest"]
        rawconfig=registry_get(repo,"blobs",config);check_digest(rawconfig,config)
        require(len(rawconfig)==m["config"]["size"],"Config descriptor size mismatch")
        c=json.loads(rawconfig)
        require(c.get("architecture")=="amd64" and c.get("os")=="linux","Image config platform mismatch")
        proof[name]={"repository":"quay.io/"+repo,"index":index,"child":child,"config":config}
        if directory:
            for suffix,blob in (("index",raw),("manifest",rawchild),("config",rawconfig)):
                publish(directory/(name+"-"+suffix+".json"),blob)
    print("Approved registry index, linux/amd64 child and config digests: PASS",flush=True)
    return proof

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

def approved_render(original):
    # Kustomize renders only the verified local source tree. Apply exactly the
    # approved three differences; no rewriting of security, RBAC or CRD fields.
    inv=inventory(original)
    dep=inv[("Deployment",DEPLOY)]
    spec=dep["spec"]["template"]["spec"]
    cs={c["name"]:c for c in spec["containers"]}
    require(dep["spec"]["replicas"]==1 and len(cs)==2 and set(cs)==set(IMAGES) and spec["serviceAccountName"]==SA and spec["securityContext"]["runAsNonRoot"] is True and spec.get("imagePullSecrets")==[{"name":"redhat-operators-pull-secret"}],"Unexpected upstream deployment")
    require(cs["awx-manager"]["image"]=="quay.io/ansible/awx-operator:latest" and cs["kube-rbac-proxy"]["image"]=="gcr.io/kubebuilder/kube-rbac-proxy:v0.15.0","Unexpected upstream image references")
    require(cs["kube-rbac-proxy"]["args"]==["--secure-listen-address=0.0.0.0:8443","--upstream=http://127.0.0.1:8080/","--logtostderr=true","--v=0"],"Unexpected proxy args")
    require(set(cs["awx-manager"]["args"])=={"--health-probe-bind-address=:6789","--metrics-bind-address=127.0.0.1:8080","--leader-elect","--leader-election-id=awx-operator"},"Unexpected manager args")
    for c in cs.values():
        require(c["securityContext"]["allowPrivilegeEscalation"] is False and c["securityContext"]["capabilities"]["drop"]==["ALL"] and c["resources"]["requests"] and c["resources"]["limits"],"Container security or resources differ")
    svc=inv[("Service",SERVICE)]["spec"]
    require(svc.get("type","ClusterIP")=="ClusterIP" and not svc.get("externalIPs") and svc["ports"]==[{"name":"https","port":8443,"protocol":"TCP","targetPort":"https"}],"Unexpected metrics service")
    final=copy.deepcopy(original)
    pod=next(o for o in final if key(o)==("Deployment",DEPLOY))["spec"]["template"]["spec"]
    for c in pod["containers"]:
        repo,index,_=IMAGES[c["name"]]
        c["image"]="quay.io/"+repo+"@"+index
    del pod["imagePullSecrets"]
    inventory(final)
    return final

def jsonbytes(o): return (json.dumps(o,sort_keys=True,indent=2)+"\n").encode()
def stage_source(directory,upload):
    # Read only the one bounded ZIP file uploaded by the installation user.
    # Open directory and file without following symlinks; use exact manifest
    # allowlist; no extraction of arbitrary ZIP paths or permissions.
    require(re.fullmatch(r"[a-f0-9]{32}",upload),"Invalid upload identity")
    src="/tmp/secureheadway-awx007-"+upload
    fd=os.open(src,os.O_DIRECTORY|os.O_NOFOLLOW)
    try:
        f=os.open("bundle.zip",os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK,dir_fd=fd)
        with os.fdopen(f,"rb") as inp:
            st=os.fstat(inp.fileno())
            require(stat.S_ISREG(st.st_mode) and 0<st.st_size<=2*1024*1024,"Invalid uploaded bundle")
            blob=inp.read(2*1024*1024+1)
    finally: os.close(fd)
    require(len(blob)==st.st_size,"Bundle changed during read")
    tree=directory/"source";safe_dir(tree,create=True)
    with zipfile.ZipFile(io.BytesIO(blob)) as z:
        expected={x["path"]:x for x in SOURCE}
        files=[i for i in z.infolist() if not i.is_dir()]
        require(len(files)==len(expected) and {i.filename.replace("\\","/") for i in files}==set(expected),"Bundle differs from source manifest")
        for i in files:
            name=i.filename.replace("\\","/");e=expected[name]
            require(i.file_size==e["bytes"],"Source byte length differs")
            raw=z.read(i);require(digest_bytes(raw)==e["sha256"],"Source SHA256 mismatch")
            p=tree/name
            for d in reversed(p.parents):
                if d==tree or tree in d.parents: safe_dir(d,create=True)
            publish(p,raw)
    verify_source(tree)
    print("All 20 immutable source files independently verified: PASS",flush=True)

def verify_source(tree):
    safe_dir(tree)
    require({str(p.relative_to(tree)) for p in tree.rglob("*") if not p.is_dir()}=={e["path"] for e in SOURCE},"Source tree changed")
    for e in SOURCE:
        p=tree/e["path"];safe_dir(p.parent)
        require(sha(p)==e["sha256"] and p.stat().st_size==e["bytes"],"Source integrity changed")

def render(directory):
    import yaml
    tree=directory/"source";verify_source(tree)
    raw=run(str(BIN),"kubectl","kustomize",str(tree/"config/default"))
    # Reject duplicate keys in source rendering rather than silently overwriting.
    class UniqueLoader(yaml.SafeLoader): pass
    def mapping(loader,node):
        result={}
        for k,v in node.value:
            name=loader.construct_object(k);require(name not in result,"Duplicate YAML key")
            result[name]=loader.construct_object(v)
        return result
    UniqueLoader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG,mapping)
    original=list(yaml.load_all(raw,Loader=UniqueLoader))
    final=approved_render(original)
    publish(directory/"upstream-render.yaml",(raw+"\n").encode())
    publish(directory/"namespace.json",jsonbytes(next(o for o in final if o["kind"]=="Namespace")))
    publish(directory/"operator.json",jsonbytes({"apiVersion":"v1","kind":"List","items":[o for o in final if o["kind"]!="Namespace"]}))
    return {name:sha(directory/name) for name in ("upstream-render.yaml","namespace.json","operator.json")}

def verify_render(directory,saved):
    verify_source(directory/"source")
    for name,proof in saved["registry"].items():
        for suffix,field in (("index","index"),("manifest","child"),("config","config")):
            require("sha256:"+sha(directory/(name+"-"+suffix+".json"))==proof[field],"Registry artifact changed")
    require(all(sha(directory/name)==h for name,h in saved["render_hashes"].items()) and set(saved["render_hashes"])=={"upstream-render.yaml","namespace.json","operator.json"},"Rendered artifact hash changed")
    import yaml
    original=list(yaml.safe_load_all((directory/"upstream-render.yaml").read_text()))
    final=approved_render(original)
    observed=[json.loads((directory/"namespace.json").read_text())]+json.loads((directory/"operator.json").read_text())["items"]
    require(inventory(observed)==inventory(final),"Rendered approval diff changed")
    return observed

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

def verify_operator(directory,saved):
    objects=verify_render(directory,saved)
    nsuid=check_namespace(True)
    require(nsuid==saved["namespace_uid"],"Namespace identity changed")
    ids={}
    for obj in objects:
        kind,name=key(obj);live=resource_get(kind,name)
        require(matches_resource(live,obj),"Live resource differs: "+kind+"/"+name)
        ids[kind+"/"+name]=live["metadata"]["uid"]
        if kind=="CustomResourceDefinition":
            require(any(c["type"]=="Established" and c["status"]=="True" for c in live["status"]["conditions"]),"CRD not Established")
            require(not kubejson("get",name,"-A")["items"],"Unexpected AWX custom resources")
    dep=resource_get("Deployment",DEPLOY)
    st=dep["status"]
    require(st.get("observedGeneration",0)>=dep["metadata"]["generation"] and all(st.get(x,0)==1 for x in ("replicas","readyReplicas","availableReplicas","updatedReplicas")),"Operator Deployment not Ready")
    podspec=dep["spec"]["template"]["spec"]
    require(not podspec.get("imagePullSecrets") and not podspec.get("hostNetwork") and not podspec.get("hostPID") and not podspec.get("hostIPC"),"Unexpected operator pod settings")
    pods=kubejson("get","pods","-n",NS)["items"]
    require(len(pods)==1,"Expected exactly one operator pod")
    pod=pods[0];pname=pod["metadata"]["name"];pu=pod["metadata"]["uid"]
    require(not pod["spec"].get("imagePullSecrets") and not any(pod["spec"].get(k) for k in ("hostNetwork","hostPID","hostIPC")) and not pod["spec"].get("initContainers") and not pod["spec"].get("ephemeralContainers"),"Unexpected live pod settings")
    require(matches_expected(pod["spec"],podspec),"Live pod spec differs from reviewed Deployment")
    require(pod["status"]["phase"]=="Running" and any(c["type"]=="Ready" and c["status"]=="True" for c in pod["status"]["conditions"]) and pod["spec"]["serviceAccountName"]==SA,"Operator pod not Ready")
    rs=kubejson("get","replicasets","-n",NS)["items"]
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
    require(not kubejson("get","pvc","-A")["items"],"Unexpected PVC")
    require(not saved.get("resource_uids") or ids==saved["resource_uids"],"Operator resource identities changed")
    print("Operator CRDs, workload, images, leader lease, internal metrics and resource inventory: PASS",flush=True)
    return ids,identities

def wait_operator(directory,saved):
    deadline=time.monotonic()+600
    print("Verifying operator resources and readiness (wait up to 10 minutes)",flush=True)
    next_message=0
    while True:
        try: return verify_operator(directory,saved)
        except (RuntimeError,KeyError,ValueError,subprocess.TimeoutExpired) as exc:
            if time.monotonic()>=deadline: raise RuntimeError("Operator verification timed out: "+str(exc))
            if time.monotonic()>=next_message:
                print("Waiting for operator verification: "+(str(exc) if isinstance(exc,RuntimeError) else type(exc).__name__),flush=True)
                next_message=time.monotonic()+30
            time.sleep(10)

def validate_pending_deploy(saved,pending,identity,boot):
    require(saved.get("stage")=="namespace" and saved.get("boot")==boot
            and pending.get("stage")=="deploy" and pending.get("status")=="IN_PROGRESS"
            and re.fullmatch(r"[a-f0-9]{32}",pending.get("attempt",""))
            and pending["attempt"]!=saved["attempt"]
            and all(pending.get(k)==v for k,v in identity.items()),
            "Recovery requires matching pending deployment and prior namespace on the same boot")

def main():
    require(len(sys.argv)==22,"Invalid AWX-007 invocation")
    stage,vmid,cfg,token,attempt,hostname,os_bytes,db_bytes,slot,storage_token,machine_id,root_id,part_id,fs_id,prereq_token,ip,upload,k3s_token,k3s_attempt,previous_attempt,resume=sys.argv[1:]
    recovering=resume=="recover-deploy"
    require(resume=="normal" or (recovering and stage=="deploy"),"Invalid recovery mode")
    require(stage in STAGES and re.fullmatch(UUID_RE,vmid) and re.fullmatch(r"[A-Fa-f0-9]{64}",cfg)
            and all(re.fullmatch(r"[a-f0-9]{32}",x) for x in (token,attempt,storage_token,machine_id,prereq_token,k3s_token,k3s_attempt))
            and all(re.fullmatch(UUID_RE,x) for x in (root_id,part_id,fs_id))
            and re.fullmatch(r"[a-z0-9][a-z0-9-]{0,62}",hostname)
            and str(ipaddress.IPv4Address(ip))==ip and (upload=="none" or re.fullmatch(r"[a-f0-9]{32}",upload))
            and (previous_attempt=="none" or re.fullmatch(r"[a-f0-9]{32}",previous_attempt)),"Invalid identity inputs")
    os_bytes,db_bytes,slot=int(os_bytes),int(db_bytes),int(slot)
    require(slot==3 and db_bytes>=100*2**30 and os.geteuid()==0 and run("hostname","-s")==hostname and run("systemd-detect-virt")=="microsoft" and run("uname","-m")=="x86_64","Wrong execution context or database capacity")
    require(re.search(r'^VERSION_ID="24\.04"$',pathlib.Path("/etc/os-release").read_text(),re.M),"Ubuntu 24.04 required")
    require(pathlib.Path("/etc/machine-id").read_text().strip()==machine_id,"Guest machine changed")
    boot=pathlib.Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    require(re.fullmatch(UUID_RE,boot),"Boot identity unavailable")
    check_ip(ip)
    def previous_report(milestone,expected):
        path=pathlib.Path("/var/lib/secureheadway-awx-"+milestone)/vmid/"evidence.json"
        safe_dir(path.parent);safe_file(path)
        proof=json.loads(path.read_text())
        require(all(proof.get(k)==v for k,v in expected.items()),"AWX-"+milestone+" evidence mismatch")
        return proof
    identity=dict(vmid=vmid,config=cfg,storage_token=storage_token,machine=machine_id,root_uuid=root_id,partuuid=part_id,fs_uuid=fs_id,os_bytes=os_bytes,db_bytes=db_bytes)
    common={k:v for k,v in identity.items() if k!="storage_token"}
    storage=previous_report("004",dict(common,status="PASS",stage="verify",token=storage_token,mount=str(MOUNT)))
    prereq=previous_report("005",dict(identity,status="PASS",stage="verify",token=prereq_token))
    k3s=previous_report("006",dict(identity,status="PASS",stage="verify",token=k3s_token,attempt=k3s_attempt,prereq_token=prereq_token,ip=ip,version=VERSION,pv_gib=PV_GIB))
    require(k3s["restart_boot"]!=k3s["pre_restart_boot"] and k3s["boot"]==k3s["restart_boot"],"Prior restart proof invalid")
    def verify_os_storage():
        disks=disk_inventory();root,uuid,source=root_identity(disks,os_bytes)
        require(uuid==root_id,"OS UUID changed")
        disk,_,_=candidate(disks,root,storage,db_bytes,slot)
        part,uuid=partition(disk,storage)
        require(uuid==fs_id,"DB UUID changed")
        mounted_check(part,uuid)
        verify_swap(source,prereq);verify_modules();verify_sysctl()
        verify_installed(hostname,ip,True);verify_dependency(storage)
        uid,proof=wait_ready(hostname,ip)
        require(uid==k3s["node_uid"] and all(k3s.get(k)==v for k,v in proof.items()),"K3s node or runtime identity changed")
        require(verify_storage_objects(hostname)==k3s["pv_uid"],"PV identity changed")
        print("AWX-006 verified Kubernetes and storage prerequisites: PASS",flush=True)
    safe_dir(BASE,create=True)
    directory=BASE/vmid;safe_dir(directory,create=True)
    with os.fdopen(os.open(directory/"lock",os.O_RDWR|os.O_CREAT|os.O_NOFOLLOW,0o600),"r+") as lease:
        fcntl.flock(lease,fcntl.LOCK_EX|fcntl.LOCK_NB)
        report=directory/"evidence.json";pending=directory/"pending.json"
        if not recovering: absent(pending)
        saved={}
        if report.exists() or report.is_symlink():
            safe_file(report);saved=json.loads(report.read_text())
        expected=STAGES[STAGES.index(stage)-1] if stage!="baseline" else None
        require(saved.get("stage")==expected,"Guest stage out of order; inspect evidence before retry")
        identity.update(token=token,prereq_token=prereq_token,ip=ip,version=VERSION,pv_gib=PV_GIB,k3s_token=k3s_token,k3s_attempt=k3s_attempt,node_uid=k3s["node_uid"],pv_uid=k3s["pv_uid"],operator_version=RELEASE,source_commit=COMMIT)
        if saved:
            require(saved.get("status")=="PASS" and saved["attempt"]==previous_attempt and all(saved.get(k)==v for k,v in identity.items()),"Prior AWX-007 evidence mismatch")
            require((boot!=saved["boot"]) if stage=="verify" else (boot==saved["boot"]),"Unexpected boot identity; review")
        else:
            require(previous_attempt=="none","Unexpected prior attempt")
            saved=dict(identity)
        prior_pending=None
        if recovering:
            safe_file(pending);prior_bytes=pending.read_bytes()
            prior_pending=json.loads(prior_bytes)
            validate_pending_deploy(saved,prior_pending,identity,boot)
        verify_os_storage()
        if stage in ("baseline","registry","artifacts"):
            check_absence()
        if stage=="baseline":
            import yaml
            require(os.cpu_count()>=2 and int(re.search(r"^MemTotal:\s+(\d+) kB",pathlib.Path("/proc/meminfo").read_text(),re.M)[1])>=4*1024*1024 and shutil.disk_usage("/").free>=5*2**30,"Insufficient CPU, RAM or free OS disk")
            run(str(BIN),"kubectl","kustomize","--help")
            groups=set(kube("api-versions").split())
            require({"v1","apps/v1","apiextensions.k8s.io/v1","rbac.authorization.k8s.io/v1","coordination.k8s.io/v1","discovery.k8s.io/v1","batch/v1","networking.k8s.io/v1","autoscaling/v2"}<=groups,"Required Kubernetes APIs absent")
        elif stage=="registry":
            saved["registry"]=registry_verify()
        elif stage=="artifacts":
            write_json(pending,dict(identity,stage=stage,attempt=attempt,status="IN_PROGRESS"))
            require(registry_verify(directory)==saved["registry"],"Registry proof differs from Step 2")
            stage_source(directory,upload)
            saved["render_hashes"]=render(directory)
            verify_render(directory,saved)
        elif stage=="namespace":
            verify_render(directory,saved);check_absence()
            write_json(pending,dict(identity,stage=stage,attempt=attempt,status="IN_PROGRESS"))
            kube("create","--dry-run=server","--validate=strict","-f",str(directory/"namespace.json"))
            kube("create","--validate=strict","-f",str(directory/"namespace.json"))
            saved["namespace_uid"]=check_namespace(False)
        elif stage=="deploy":
            verify_render(directory,saved)
            if recovering:
                print("Recover pending Step 5: verify existing resources; no deployment changes",flush=True)
                require(check_namespace(True)==saved["namespace_uid"],"Namespace identity changed")
                saved["recovered_deploy_attempt"]=prior_pending["attempt"]
                saved["prior_pending_sha256"]=digest_bytes(prior_bytes)
            else:
                check_absence(True)
                require(check_namespace(False)==saved["namespace_uid"],"Namespace identity changed")
                write_json(pending,dict(identity,stage=stage,attempt=attempt,status="IN_PROGRESS"))
                print("Server-side dry-run of reviewed operator resources",flush=True)
                kube("create","--dry-run=server","--validate=strict","-n",NS,"-f",str(directory/"operator.json"))
                print("Create reviewed operator resources; Kubernetes will pull pinned images",flush=True)
                kube("create","--validate=strict","-n",NS,"-f",str(directory/"operator.json"))
            saved["resource_uids"],saved["running_images"]=wait_operator(directory,saved)
        else:
            require(check_namespace(True)==saved["namespace_uid"],"Namespace identity changed")
            ids,images=wait_operator(directory,saved)
            saved["resource_uids"]=ids;saved["running_images"]=images
            if stage=="pre-restart": saved["pre_restart_boot"]=boot
            if stage=="verify":
                require(boot!=saved["pre_restart_boot"],"New boot not verified")
                saved["restart_boot"]=boot
        verify_os_storage()
        saved.update(stage=stage,attempt=attempt,boot=boot,status="PASS")
        if recovering:
            require(pending.read_bytes()==prior_bytes,"Pending deployment marker changed")
            archive=directory/("deploy-pending-"+prior_pending["attempt"]+".json")
            if archive.exists():
                safe_file(archive);require(archive.read_bytes()==prior_bytes,"Prior pending archive differs")
            else: publish(archive,prior_bytes)
        write_json(report,saved)
        if pending.exists(): pending.unlink()
        print("AWX-007 guest "+stage+": PASS",flush=True)

try:
    main()
except Exception as exc:
    print("AWX-007 guest FAIL: "+(str(exc) if isinstance(exc,RuntimeError) else type(exc).__name__) ,file=sys.stderr,flush=True)
    sys.exit(1)
PY
