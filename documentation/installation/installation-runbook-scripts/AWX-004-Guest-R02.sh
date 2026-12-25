#!/usr/bin/env bash
# AWX-004 guest operations. Invoked by the verified Windows controller via sudo.
# Bash launches Python 3 (Ubuntu standard) for structured device and evidence checks.
set -euo pipefail
export LC_ALL=C
exec python3 - "$@" <<'PY'
import fcntl, glob, json, os, pathlib, re, shutil, stat, subprocess, sys, tempfile, time

LABEL = "AWX-PostgreSQL"
MOUNT = pathlib.Path("/var/lib/awx-postgresql")
BASE = pathlib.Path("/var/lib/secureheadway-awx-004")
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

def unused(node):
    require(not any(node.get("mountpoints") or []), "Unexpected active mount on " + node["path"])
    require(not node.get("children"), "Unexpected child device: " + node["path"])
    require(not node["ro"], "Read-only target")
    require(not list(pathlib.Path("/sys/class/block", os.path.basename(node["kname"]) ,"holders").iterdir()),
            "Device has active holders: " + node["path"])
    block_identity(node)

def signatures(path):
    obj = json.loads(run("wipefs", "--no-act", "--json", "--output", "TYPE,OFFSET", path))
    require(isinstance(obj.get("signatures"), list), "Unexpected wipefs output")
    return obj["signatures"]

def swap_guard(root_source):
    # Approved narrow allowlist: no active swap, or the regular OS-backed /swap.img.
    # R02: util-linux swapon selects columns with --show=NAME,TYPE.
    # R01's --output abbreviation selected all columns on Ubuntu 24.04.
    lines = run("swapon", "--show=NAME,TYPE", "--noheadings", "--raw").splitlines()
    if not lines:
        print("Swap safety: PASS - no active swap", flush=True)
        return
    require(len(lines) == 1 and lines[0].split() == ["/swap.img", "file"],
            "Unsupported active swap source; do not disable automatically")
    s = pathlib.Path("/swap.img").lstat()
    require(stat.S_ISREG(s.st_mode) and real(run("findmnt", "-n", "-o", "SOURCE", "--target", "/swap.img")) == real(root_source),
            "Swap file is not verified on the OS root filesystem")
    print("Swap safety: PASS - /swap.img is on the verified OS root filesystem", flush=True)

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

def empty_disk(disk):
    unused(disk)
    require(not disk.get("pttype") and not signatures(disk["path"]), "Disk is not blank")

def partition(disk, saved, formatted=False, mounted=False):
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
    if not mounted:
        unused(p)
    else:
        require([m for m in (p.get("mountpoints") or []) if m] == [str(MOUNT)], "Unexpected database partition mounts")
    if formatted:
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
    require(not p.get("fstype") and not signatures(p["path"]), "Partition already contains a signature")
    return p, None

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

def configure_mount(p, uuid):
    safe_dir(MOUNT.parent)
    if MOUNT.exists() or MOUNT.is_symlink():
        safe_dir(MOUNT)
        require(not any(MOUNT.iterdir()), "Mount directory is not empty")
    require(str(MOUNT) not in run("findmnt", "-rn", "-o", "TARGET").splitlines(), "Mountpoint already in use")
    fstab = pathlib.Path("/etc/fstab")
    safe_file(fstab)
    original = fstab.read_bytes()
    meta = fstab.stat()
    entries = fstab_entries(original.decode("utf-8"))
    for row in entries:
        require(len(row) >= 2, "Invalid existing fstab line")
        src, target = row[:2]
        aliases = {"UUID=" + uuid, "PARTUUID=" + p["partuuid"], "LABEL=" + LABEL, "PARTLABEL=" + LABEL}
        require(real(target) != str(MOUNT) and src not in aliases
                and not (src.startswith("/dev/") and real(src) == real(p["path"])),
                "Existing database source or mountpoint in fstab")
    backup = fstab.with_name("fstab.awx-" + time.strftime("%Y%m%d-%H%M%S") + "-" + attempt + ".bak")
    require(not backup.exists(), "Backup already exists")
    shutil.copy2(fstab, backup)
    os.chown(backup, meta.st_uid, meta.st_gid)
    require(backup.read_bytes() == original, "fstab backup mismatch")
    fd, tmp = tempfile.mkstemp(prefix=".fstab.awx-", dir="/etc")
    try:
        with os.fdopen(fd, "wb") as out:
            out.write(original.rstrip(b"\n") + b"\n" + (" ".join(mount_entry(uuid)) + "\n").encode())
            out.flush()
            os.fsync(out.fileno())
        os.chmod(tmp, stat.S_IMODE(meta.st_mode))
        os.chown(tmp, meta.st_uid, meta.st_gid)
        # Validate candidate before replacing the original.
        if not MOUNT.exists():
            MOUNT.mkdir(mode=0o755)
        require(not any(MOUNT.iterdir()), "Mount directory is not empty")
        action("findmnt", "--verify", "--tab-file", tmp)
        safe_file(fstab)
        require(fstab.read_bytes() == original and fstab.stat().st_ino == meta.st_ino, "Concurrent fstab change")
        os.replace(tmp, fstab)
        action("systemctl", "daemon-reload")
        action("mount", str(MOUNT))
        mounted_check(p, uuid)
        return str(backup)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)
        # No implicit recovery after a partial mount; preserve backup and evidence.

def main():
    global attempt
    require(len(sys.argv) == 10, "Invalid guest invocation")
    stage, vmid, cfg, token, attempt, hostname, os_bytes, db_bytes, slot = sys.argv[1:]
    require(stage in ("baseline", "discover", "partition", "format", "mount", "verify"), "Unknown stage")
    require(re.fullmatch(UUID_RE, vmid) and re.fullmatch(r"[A-Fa-f0-9]{64}", cfg)
            and re.fullmatch(r"[a-f0-9]{32}", token) and re.fullmatch(r"[a-f0-9]{32}", attempt)
            and re.fullmatch(r"[a-z0-9][a-z0-9-]{0,62}", hostname), "Invalid identity arguments")
    os_bytes, db_bytes, slot = int(os_bytes), int(db_bytes), int(slot)
    require(os_bytes >= 25 * 2**30 and db_bytes >= 10 * 2**30 and slot == 3, "Invalid recorded disk parameters")
    require(os.geteuid() == 0 and run("hostname", "-s") == hostname
            and run("systemd-detect-virt") == "microsoft", "Wrong guest or not root")
    os_release = pathlib.Path("/etc/os-release").read_text()
    require(re.search(r'^VERSION_ID="24\.04"$', os_release, re.M), "Ubuntu 24.04 is required")
    for tool in ("lsblk", "findmnt", "wipefs", "swapon", "sgdisk", "mkfs.ext4", "blkid", "udevadm", "mount", "systemctl"):
        require(shutil.which(tool), "Missing required utility: " + tool + " (install gdisk if sgdisk is missing)")
    safe_dir(BASE, create=True)
    directory = BASE / vmid
    safe_dir(directory, create=True)
    lock = directory / "lock"
    # O_NOFOLLOW protects the lock file from symlink substitution.
    with os.fdopen(os.open(lock, os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW, 0o600), "r+") as lease:
        fcntl.flock(lease, fcntl.LOCK_EX | fcntl.LOCK_NB)
        report = directory / "evidence.json"
        saved = {}
        if report.exists() or report.is_symlink():
            safe_file(report)
            saved = json.loads(report.read_text())
        previous = {"baseline":None,"discover":"baseline","partition":"discover","format":"partition","mount":"format","verify":"mount"}[stage]
        require(saved.get("stage") == previous, "Guest stage out of order; stop and review local evidence")
        if saved:
            require(saved.get("vmid") == vmid and saved.get("config") == cfg and saved.get("token") == token
                    and saved.get("os_bytes") == os_bytes and saved.get("db_bytes") == db_bytes,
                    "Guest evidence belongs to another installation")
        machine = pathlib.Path("/etc/machine-id").read_text().strip()
        boot = pathlib.Path("/proc/sys/kernel/random/boot_id").read_text().strip()
        require(re.fullmatch(r"[a-f0-9]{32}", machine) and re.fullmatch(UUID_RE, boot), "Guest identity unavailable")
        disks = disk_inventory()
        root, root_uuid, root_source = root_identity(disks, os_bytes)
        root_path, _ = topology(root, 0)
        swap_guard(root_source)
        if stage == "baseline":
            require(len(disks) == 1 and str(MOUNT) not in run("findmnt", "-rn", "-o", "TARGET").splitlines(),
                    "Initial storage is not the approved OS-only baseline")
            saved = dict(vmid=vmid, config=cfg, token=token, os_bytes=os_bytes, db_bytes=db_bytes,
                         machine=machine, root_uuid=root_uuid, root_path=root_path, baseline_boot=boot)
        else:
            require(machine == saved["machine"] and root_uuid == saved["root_uuid"] and root_path == saved["root_path"],
                    "OS identity changed")
            disk, path, hctl = candidate(disks, root, saved, db_bytes, slot)
            if stage == "discover":
                require(boot != saved["baseline_boot"], "New boot after attachment not verified")
                empty_disk(disk)
                saved.update(disk_path=path, disk_hctl=hctl, disk_device=disk["path"])
            elif stage == "partition":
                empty_disk(disk)  # repeat the complete current topology/blank check before mutation
                action("sgdisk", "--clear", "--new=1:0:0", "--typecode=1:8300", "--change-name=1:" + LABEL, disk["path"])
                action("udevadm", "settle", "--timeout=30")
                ds = disk_inventory()
                rt, ru, _ = root_identity(ds, os_bytes)
                require(ru == root_uuid, "Root identity changed")
                d, _, _ = candidate(ds, rt, saved, db_bytes, slot)
                p, _ = partition(d, saved)
                saved["partuuid"] = p["partuuid"]
            elif stage == "format":
                p, _ = partition(disk, saved)
                action("mkfs.ext4", "-L", LABEL, p["path"])
                action("udevadm", "settle", "--timeout=30")
                ds = disk_inventory()
                rt, ru, _ = root_identity(ds, os_bytes)
                require(ru == root_uuid, "Root identity changed")
                d, _, _ = candidate(ds, rt, saved, db_bytes, slot)
                _, uuid = partition(d, saved, formatted=True)
                saved["fs_uuid"] = uuid
            elif stage == "mount":
                p, uuid = partition(disk, saved, formatted=True)
                saved["fstab_backup"] = configure_mount(p, uuid)
                saved["mount_boot"] = boot
            elif stage == "verify":
                require(boot != saved["mount_boot"], "No new guest boot since mount configuration")
                p, uuid = partition(disk, saved, formatted=True, mounted=True)
                mounted_check(p, uuid)
                saved["restart_boot"] = boot
                saved["mount"] = str(MOUNT)
        saved.update(stage=stage, attempt=attempt, boot=boot, status="PASS")
        write_json(report, saved)
        print("AWX-004 guest " + stage + ": PASS", flush=True)

try:
    main()
except Exception as exc:
    print("AWX-004 guest FAIL: " + str(exc), file=sys.stderr, flush=True)
    sys.exit(1)
PY
