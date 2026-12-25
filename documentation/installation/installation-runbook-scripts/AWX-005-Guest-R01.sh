#!/usr/bin/env bash
# AWX-005 guest operations. Invoked by the verified Windows controller via sudo.
# Bash launches Python 3 (Ubuntu standard) for structured device and evidence checks.
set -euo pipefail
export LC_ALL=C
exec python3 - "$@" <<'PY'
import fcntl, glob, hashlib, json, os, pathlib, re, shutil, stat, subprocess, sys, tempfile

LABEL = "AWX-PostgreSQL"
MOUNT = pathlib.Path("/var/lib/awx-postgresql")
BASE = pathlib.Path("/var/lib/secureheadway-awx-005")
LINUX_TYPE = "0fc63daf-8483-4772-8e79-3d69d8477de4"
UUID_RE = r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}"

def require(condition, message):
    if not condition:
        raise RuntimeError(message)

def run(*args):
    # Never treat a failed read-only probe as proof of an empty disk.
    p = subprocess.run(args, capture_output=True, text=True, check=False)
    require(p.returncode == 0, f"{args[0]} failed ({p.returncode}): {p.stderr.strip()}")
    return p.stdout.strip()

def action(*args):
    print("Executing:", *args, flush=True)
    subprocess.run(args, check=True)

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
STAGES = ("baseline", "swap", "modules", "sysctl", "pre-restart", "verify")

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
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=".awx005-")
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

def swap_off(root_source, saved, attempt):
    rows, active, identity = swap_state(root_source)
    require(identity == saved["swap_file"], "Swap file identity changed")
    original = FSTAB.read_bytes()
    meta = FSTAB.stat()
    backup = FSTAB.with_name("fstab.awx005-" + attempt + ".bak")
    absent(backup)
    # Keep a private byte-identical copy even if swap needs no change.
    with backup.open("xb") as out:
        out.write(original)
        out.flush()
        os.fsync(out.fileno())
    require(backup.read_bytes() == original, "fstab backup mismatch")
    saved["fstab_backup"] = str(backup)
    saved["fstab_backup_sha256"] = hashlib.sha256(original).hexdigest()
    lines = original.splitlines(keepends=True)
    for i in rows:
        lines[i] = b"# AWX-005 disabled: " + lines[i]
    candidate = b"".join(lines)
    saved["fstab_sha256"] = hashlib.sha256(candidate).hexdigest()
    fd,tmp = tempfile.mkstemp(dir=FSTAB.parent,prefix=".fstab.awx005-")
    try:
        with os.fdopen(fd,"wb") as out:
            out.write(candidate)
            out.flush()
            os.fsync(out.fileno())
        os.chown(tmp, meta.st_uid, meta.st_gid)
        os.chmod(tmp,stat.S_IMODE(meta.st_mode))
        action("findmnt","--verify","--tab-file",tmp)
        require(FSTAB.read_bytes() == original and FSTAB.stat().st_ino == meta.st_ino,
                "Concurrent fstab change")
        require(swap_state(root_source) == (rows,active,identity), "Swap state changed")
        if active:
            used = int(run("swapon","--show=USED","--bytes","--noheadings","--raw"))
            available = int(re.search(r"^MemAvailable:\s+(\d+) kB$",pathlib.Path("/proc/meminfo").read_text(),re.M)[1])*1024
            require(available > used + 512*2**20, "Insufficient available memory for safe swap disablement")
            action("swapoff",str(SWAP))
        require(FSTAB.read_bytes() == original and FSTAB.stat().st_ino == meta.st_ino,
                "Concurrent fstab change after swapoff")
        if candidate != original:
            os.replace(tmp,FSTAB)
        action("systemctl","daemon-reload")
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)
    verify_swap(root_source,saved)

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

def no_workloads():
    # Do not apply kernel settings to an installed container/Kubernetes host.
    names = ("k3s","k3s-agent","kubelet","containerd","docker","crio","microk8s")
    for name in names:
        require(not shutil.which(name), "Existing container/Kubernetes utility: " + name)
    for path in ("/usr/local/bin/k3s","/etc/rancher/k3s","/var/lib/rancher/k3s","/var/lib/kubelet"):
        require(not pathlib.Path(path).exists() and not pathlib.Path(path).is_symlink(), "Existing workload configuration: " + path)
    services = run("systemctl","list-unit-files","--type=service","--no-legend","--no-pager")
    active = run("systemctl","list-units","--type=service","--all","--no-legend","--no-pager")
    require(not re.search(r"(?:^|\s)(?:k3s(?:-agent)?|kubelet|containerd|docker|crio|snap\.microk8s[^\s]*)\.service\b",services+"\n"+active,re.M),
            "Existing container/Kubernetes service; review manually")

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

def main():
    require(len(sys.argv)==15,"Invalid guest invocation")
    stage,vmid,cfg,token,attempt,hostname,os_bytes,db_bytes,slot,storage_token,machine_id,root_id,part_id,fs_id=sys.argv[1:]
    require(stage in STAGES and re.fullmatch(UUID_RE,vmid) and re.fullmatch(r"[A-Fa-f0-9]{64}",cfg)
            and all(re.fullmatch(r"[a-f0-9]{32}",x) for x in (token,attempt,storage_token,machine_id))
            and all(re.fullmatch(UUID_RE,x) for x in (root_id,part_id,fs_id))
            and re.fullmatch(r"[a-z0-9][a-z0-9-]{0,62}",hostname),"Invalid invocation identity")
    os_bytes,db_bytes,slot=int(os_bytes),int(db_bytes),int(slot)
    require(slot==3 and os.geteuid()==0 and run("hostname","-s")==hostname
            and run("systemd-detect-virt")=="microsoft" and run("uname","-m")=="x86_64","Wrong guest or execution context")
    require(re.search(r'^VERSION_ID="24\.04"$',pathlib.Path("/etc/os-release").read_text(),re.M),"Ubuntu 24.04 required")
    require(pathlib.Path("/etc/machine-id").read_text().strip()==machine_id,"Guest machine identity changed")
    boot=pathlib.Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    require(re.fullmatch(UUID_RE,boot),"Boot identity unavailable")
    for cmd in ("lsblk","findmnt","blkid","swapon","swapoff","modprobe","sysctl","systemctl"):
        require(shutil.which(cmd),"Missing required utility: "+cmd)
    no_workloads()
    # Bind to the verified AWX-004 guest report AND the corresponding host evidence.
    old=pathlib.Path("/var/lib/secureheadway-awx-004")/vmid/"evidence.json"
    safe_dir(old.parent)
    safe_file(old)
    storage=json.loads(old.read_text())
    for key,value in dict(status="PASS",stage="verify",vmid=vmid,config=cfg,token=storage_token,
                          machine=machine_id,root_uuid=root_id,partuuid=part_id,fs_uuid=fs_id,
                          os_bytes=os_bytes,db_bytes=db_bytes,mount=str(MOUNT)).items():
        require(storage.get(key)==value,"AWX-004 guest evidence mismatch: "+key)
    def verify_storage():
        disks=disk_inventory()
        root,uuid,source=root_identity(disks,os_bytes)
        require(uuid==root_id,"OS UUID changed")
        disk,_,_=candidate(disks,root,storage,db_bytes,slot)
        part,uuid=partition(disk,storage)
        require(uuid==fs_id,"DB UUID changed")
        mounted_check(part,uuid)
        print("Verified OS and dedicated database mount: PASS",flush=True)
        return source
    safe_dir(BASE,create=True)
    directory=BASE/vmid
    safe_dir(directory,create=True)
    with os.fdopen(os.open(directory/"lock",os.O_RDWR|os.O_CREAT|os.O_NOFOLLOW,0o600),"r+") as lease:
        fcntl.flock(lease,fcntl.LOCK_EX|fcntl.LOCK_NB)
        report=directory/"evidence.json"
        pending=directory/"pending.json"
        absent(pending)
        saved={}
        if report.exists() or report.is_symlink():
            safe_file(report)
            saved=json.loads(report.read_text())
        expected=STAGES[STAGES.index(stage)-1] if stage!="baseline" else None
        require(saved.get("stage")==expected,"Guest stage out of order; inspect evidence before retry")
        identity=dict(vmid=vmid,config=cfg,token=token,storage_token=storage_token,machine=machine_id,
                      root_uuid=root_id,partuuid=part_id,fs_uuid=fs_id,os_bytes=os_bytes,db_bytes=db_bytes)
        if saved:
            require(all(saved.get(k)==v for k,v in identity.items()) and saved.get("status")=="PASS","Prior guest evidence mismatch")
        source=verify_storage()
        if stage=="baseline":
            absent(MODULES); absent(SYSCTL)
            rows,active,swapfile=swap_state(source)
            check_sysctl_conflicts()
            for mod in ("overlay","br_netfilter"):
                run("modprobe","--dry-run",mod)
            saved=dict(identity,swap_file=swapfile,initial_swap_active=active,initial_swap_entry=bool(rows))
        else:
            if stage!="swap":
                verify_swap(source,saved)
            if stage in ("sysctl","pre-restart","verify"):
                verify_modules()
            if stage in ("pre-restart","verify"):
                verify_sysctl()
            if stage=="verify":
                require(boot!=saved["pre_restart_boot"],"No new boot since pre-restart verification")
            if stage in ("swap","modules","sysctl"):
                # Leave a marker if a mutation or its evidence write fails.
                write_json(pending,dict(identity,stage=stage,attempt=attempt,status="IN_PROGRESS"))
            if stage=="swap":
                swap_off(source,saved,attempt)
            elif stage=="modules":
                absent(MODULES)
                for mod in ("overlay","br_netfilter"):
                    action("modprobe",mod)
                publish(MODULES,MODULE_TEXT)
                verify_modules()
            elif stage=="sysctl":
                absent(SYSCTL)
                check_sysctl_conflicts()
                publish(SYSCTL,SYS_TEXT)
                action("sysctl","-p",str(SYSCTL))
                verify_sysctl()
            elif stage=="pre-restart":
                saved["pre_restart_boot"]=boot
            elif stage=="verify":
                saved["restart_boot"]=boot
        verify_storage()
        if stage != "baseline":
            verify_swap(source,saved)
        saved.update(stage=stage,attempt=attempt,boot=boot,status="PASS")
        write_json(report,saved)
        if pending.exists():
            pending.unlink()
        print("AWX-005 guest "+stage+": PASS",flush=True)

try:
    main()
except Exception as exc:
    print("AWX-005 guest FAIL: "+str(exc),file=sys.stderr,flush=True)
    sys.exit(1)
PY
