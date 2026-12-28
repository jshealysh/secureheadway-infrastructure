#!/usr/bin/env bash
# AWX-006 guest operations. Invoked by the verified Windows controller via sudo.
# Bash launches Python 3 (Ubuntu standard) for structured device and evidence checks.
set -euo pipefail
export LC_ALL=C
exec python3 - "$@" <<'PY'
import ctypes, fcntl, glob, hashlib, io, ipaddress, json, os, pathlib, re, shlex, shutil, stat, subprocess, sys, tarfile, tempfile, time

LABEL = "AWX-PostgreSQL"
MOUNT = pathlib.Path("/var/lib/awx-postgresql")
BASE = pathlib.Path("/var/lib/secureheadway-awx-006")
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

def action(*args):
    print("Executing:", *args, flush=True)
    subprocess.run(args, check=True, timeout=420)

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
STAGES = ("baseline", "install", "dependency", "start", "storage", "pre-restart", "verify")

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


VERSION = "v1.37.4+k3s1"
INSTALL_HASH = "ed01f89fd977bf20ac1516bbebf8370bf3ddbaa55dac8aba610956a4c78cc00b"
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

def check_fresh():
    no_workloads()
    for path in (BIN,UNIT,DEP,GUARD,UNIT.parent/"k3s.service.env",pathlib.Path("/etc/default/k3s"),pathlib.Path("/etc/sysconfig/k3s"),pathlib.Path("/etc/rancher/k3s"),DATA):
        absent(path)
    require(property_value("LoadState")=="not-found","Existing K3s unit; review manually")
    free_storage()

# Parse metadata from the checksum-verified OCI export without extracting files.
# Use the same Ubuntu libzstd dependency as the existing embedded-runtime check.
ARCHIVE_NAME = "k3s-airgap-images-amd64.tar.zst"
ARCHIVE_HASH = "9bd1081c012605c23abab108706f6b6e6a21901018c7525ae189893dbfe7dc08"
CHECKSUM_HASH = "774716f5e703a8dbd7ee777a3d5e1e18771cf9a9ae1380b7903b3a6820254e8f"
ARCHIVE_BYTES = 194569495
BINARY_BYTES = 81477794
ARCHIVE_PATH = pathlib.Path("/var/lib/rancher/k3s/agent/images") / ARCHIVE_NAME
SYSTEM_IMAGES = tuple("docker.io/rancher/" + name for name in (
    "klipper-helm:v0.14.2-build20261207", "klipper-lb:v0.4.18",
    "local-path-provisioner:v0.0.38", "mirrored-coredns-coredns:1.15.0",
    "mirrored-library-busybox:1.38.0", "mirrored-library-traefik:3.8.1",
    "mirrored-metrics-server:v0.9.1", "mirrored-pause:3.10.2"))
PAUSE_IMAGE = SYSTEM_IMAGES[-1]

class ZstdReader(io.RawIOBase):
    # Stream with bounded memory; never write decompressed tar to the filesystem.
    class Buffer(ctypes.Structure):
        _fields_ = [("ptr", ctypes.c_void_p), ("size", ctypes.c_size_t),
                    ("pos", ctypes.c_size_t)]

    def __init__(self, source):
        super().__init__()
        self.source=source; self.total=0; self.remaining=1; self.ended=False; self.eof=False
        self.lib=ctypes.CDLL("libzstd.so.1")
        p=ctypes.c_void_p; n=ctypes.c_size_t; b=ctypes.POINTER(self.Buffer)
        for name,args,result in (
            ("ZSTD_createDStream",[],p),("ZSTD_freeDStream",[p],n),
            ("ZSTD_initDStream",[p],n),("ZSTD_decompressStream",[p,b,b],n),
            ("ZSTD_isError",[n],ctypes.c_uint)):
            fn=getattr(self.lib,name);fn.argtypes=args;fn.restype=result
        self.ctx=self.lib.ZSTD_createDStream()
        require(self.ctx,"Unable to initialize archive decompressor")
        self.input=self.Buffer(None,0,0)
        try:
            require(not self.lib.ZSTD_isError(self.lib.ZSTD_initDStream(self.ctx)),"Zstandard init failed")
        except Exception:
            self.close(); raise

    def readable(self): return True

    def readinto(self, dst):
        if self.ended or not len(dst): return 0
        view=(ctypes.c_char*len(dst)).from_buffer(dst)
        out=self.Buffer(ctypes.addressof(view),len(dst),0)
        while not out.pos:
            if self.input.pos==self.input.size:
                data=self.source.read(128*1024) if not self.eof else b""
                if not data:
                    self.eof=True
                    if self.remaining==0:
                        self.ended=True; return 0
                self.chunk=ctypes.create_string_buffer(data)
                self.input=self.Buffer(ctypes.addressof(self.chunk),len(data),0)
            before=self.input.pos
            self.remaining=self.lib.ZSTD_decompressStream(self.ctx,ctypes.byref(out),ctypes.byref(self.input))
            require(not self.lib.ZSTD_isError(self.remaining),"Invalid Zstandard image archive")
            require(out.pos or self.input.pos>before or self.remaining==0,"Truncated or stalled Zstandard archive")
        self.total+=out.pos
        require(self.total<=2*2**30,"Image tar exceeds bounded inspection size; review approved artifact")
        return out.pos

    def close(self):
        if getattr(self,"ctx",None):
            self.lib.ZSTD_freeDStream(self.ctx);self.ctx=None
        super().close()

def digest_ref(value):
    require(isinstance(value,str) and re.fullmatch(r"sha256:[a-f0-9]{64}",value),"Invalid OCI digest")
    return value

def archive_metadata(path):
    # The vendor produces an OCI ctr export. Read the metadata and verify
    # descriptor digests/sizes from the already verified archive; no tar extraction.
    sizes={}; objects={}
    with path.open("rb") as source, ZstdReader(source) as raw, io.BufferedReader(raw) as stream:
        with tarfile.open(fileobj=stream,mode="r|") as tar:
            for m in tar:
                name=m.name.removeprefix("./")
                require(name not in sizes and not name.startswith("/") and ".." not in pathlib.PurePosixPath(name).parts,"Unsafe or duplicate archive member")
                if m.isdir(): continue
                require(m.isfile() and len(sizes)<10000 and m.size<=2*2**30,"Unexpected archive member")
                sizes[name]=m.size
                # Only metadata blobs are needed; larger layers remain in the
                # verified vendor archive. Reject excessive metadata.
                if name=="index.json" or (re.fullmatch(r"blobs/sha256/[a-f0-9]{64}",name) and m.size<=2*2**20):
                    require(m.size<=2*2**20,"Oversized OCI index")
                    data=tar.extractfile(m).read()
                    require(len(data)==m.size,"Truncated OCI member")
                    if name!="index.json":
                        require(hashlib.sha256(data).hexdigest()==name.rsplit("/",1)[1],"OCI blob digest differs")
                    try: obj=json.loads(data)
                    except (ValueError,UnicodeError): continue
                    if isinstance(obj,dict):
                        require(len(objects)<256,"Too many OCI metadata objects")
                        objects[name]=obj
        # Finish the compressed frame; detect truncation rather than accepting
        # only the tar prefix. Bound total uncompressed bytes in ZstdReader.
        while stream.read(128*1024): pass
        total=raw.total
    def blob(desc):
        key="blobs/sha256/"+digest_ref(desc["digest"]).split(":")[1]
        require(sizes.get(key)==desc["size"] and key in objects,"Missing OCI metadata blob")
        return objects[key]
    index=objects.get("index.json",{})
    require(index.get("schemaVersion")==2,"Expected OCI image index")
    descriptors=index.get("manifests",[])
    named={}
    for desc in descriptors:
        annotations=desc.get("annotations",{})
        name=annotations.get("io.containerd.image.name") or annotations.get("org.opencontainers.image.ref.name")
        # Ignore unnamed descriptors (e.g. aliases by digest), but never
        # accept another named tag in place of a required vendor image.
        if name in SYSTEM_IMAGES:
            require(name not in named,"Duplicate vendor image reference")
            named[name]=desc
    require(set(named)==set(SYSTEM_IMAGES),"Vendor archive lacks one or more approved system image names")
    result={}
    for name,root in named.items():
        target=digest_ref(root["digest"]); manifest=blob(root); leaf=root
        if "manifests" in manifest:
            matches=[d for d in manifest["manifests"] if d.get("platform",{}).get("os")=="linux" and d.get("platform",{}).get("architecture")=="amd64"]
            require(len(matches)==1,"Expected unique Linux amd64 image child")
            leaf=matches[0];manifest=blob(leaf)
        require(manifest.get("schemaVersion")==2 and "config" in manifest and isinstance(manifest.get("layers"),list),"Invalid OCI image manifest")
        cfg=blob(manifest["config"])
        require(cfg.get("os")=="linux" and cfg.get("architecture")=="amd64","Image platform differs")
        for layer in manifest["layers"]:
            key="blobs/sha256/"+digest_ref(layer["digest"]).split(":")[1]
            require(sizes.get(key)==layer["size"],"Missing or truncated OCI layer")
        result[name]={"target":target,"manifest":digest_ref(leaf["digest"]),"config":digest_ref(manifest["config"]["digest"])}
    return result,total

def install_image_archive(files,directory):
    source=files[ARCHIVE_NAME]
    require(sha(source)==ARCHIVE_HASH and source.stat().st_size==ARCHIVE_BYTES,"Root system image archive changed")
    images,total=archive_metadata(source)
    # Retain existing 5 GiB available-root guard, and check the measured
    # tar size for the content store. Actual unpacked snapshot usage is
    # qualified on the isolated host; no new configured VHDX minimum.
    require(shutil.disk_usage("/").free>=max(5*2**30,2*total+BINARY_BYTES),"Insufficient free OS disk for image import")
    for parent in reversed(ARCHIVE_PATH.parents):
        safe_dir(parent,create=True)
    require(not any(ARCHIVE_PATH.parent.iterdir()),"Unexpected pre-existing image import files")
    require(source.stat().st_dev==ARCHIVE_PATH.parent.stat().st_dev,"Image evidence and native archive must reside on the same filesystem")
    os.link(source,ARCHIVE_PATH)
    safe_file(ARCHIVE_PATH);require(sha(ARCHIVE_PATH)==ARCHIVE_HASH,"Native image archive changed")
    path=directory/"image-identities.json"
    write_json(path,{"archive_sha256":ARCHIVE_HASH,"tar_bytes":total,"images":images})
    print("Approved vendor image archive staged for native K3s import: PASS",flush=True)
    return sha(path)

def verify_image_archive(directory,expected):
    path=directory/"image-identities.json"
    require(sha(path)==expected,"System image identity evidence changed")
    proof=json.loads(path.read_text())
    require(proof.get("archive_sha256")==ARCHIVE_HASH and set(proof.get("images",{}))==set(SYSTEM_IMAGES),"Image archive evidence differs")
    safe_dir(ARCHIVE_PATH.parent)
    require(set(ARCHIVE_PATH.parent.iterdir())=={ARCHIVE_PATH},"Unexpected native image import files")
    require(sha(ARCHIVE_PATH)==ARCHIVE_HASH and ARCHIVE_PATH.stat().st_size==ARCHIVE_BYTES,"Native system image archive changed")
    for image in proof["images"].values():
        require(set(image)=={"target","manifest","config"},"Invalid image identity proof")
        for value in image.values(): digest_ref(value)
    return proof["images"]

def verify_system_image_runtime(images,pods):
    # Native import must make every vendor tag resolve to its approved OCI
    # target and CRI config. Verify running workload IDs separately.
    listing=run(str(BIN),"ctr","-n","k8s.io","images","ls")
    entries={}
    for line in listing.splitlines()[1:]:
        fields=line.split()
        if len(fields)>=3 and fields[0] in images:
            require(fields[0] not in entries,"Duplicate containerd image reference")
            entries[fields[0]]=fields[2]
    for name,expected in images.items():
        require(entries.get(name)==expected["target"],"Containerd image target differs: "+name)
        status=json.loads(run(str(BIN),"crictl","inspecti",name))["status"]
        require(status.get("id")==expected["config"] and name in status.get("repoTags",[]),"CRI image config differs: "+name)
    required=set((SYSTEM_IMAGES[2],SYSTEM_IMAGES[3],SYSTEM_IMAGES[6]))
    observed=set()
    for pod in pods:
        spec=pod["spec"];status=pod["status"]
        for containers,states in (("containers","containerStatuses"),("initContainers","initContainerStatuses")):
            by_name={c["name"]:c for c in status.get(states,[])}
            for item in spec.get(containers,[]):
                name=item["image"]
                if name.startswith("rancher/"): name="docker.io/"+name
                require(name in images and item["name"] in by_name,"Unexpected system pod image or missing status: "+name)
                value=by_name[item["name"]].get("imageID","").split("@")[-1].removeprefix("containerd://")
                require(value in images[name].values(),"Running system pod image identity differs: "+name)
                observed.add(name)
    require(required<=observed,"Required system workload images not observed")
    # Sandbox images are not exposed in Kubernetes pod containerStatuses.
    # Containerd's sandbox container metadata must independently reference
    # the approved pause image; if native runtime exposes a different schema,
    # fail for review rather than infer sandbox identity.
    sandboxes=json.loads(run(str(BIN),"crictl","pods","-o","json")).get("items",[])
    ready=[p for p in sandboxes if p.get("metadata",{}).get("namespace")=="kube-system" and p.get("state")=="SANDBOX_READY"]
    require(ready,"System pod sandboxes unavailable")
    for sandbox in ready:
        sid=sandbox["id"];require(re.fullmatch(r"[a-f0-9]{64}",sid),"Invalid sandbox identity")
        ref=json.loads(run(str(BIN),"ctr","-n","k8s.io","containers","info",sid)).get("Image")
        require(ref==PAUSE_IMAGE or ref in {PAUSE_IMAGE.split(":")[0]+"@"+v for v in images[PAUSE_IMAGE].values()} or ref in images[PAUSE_IMAGE].values(),"Sandbox image identity differs or unavailable")
    print("Vendor image targets, CRI configs, system workloads and sandbox references: PASS",flush=True)

def check_elf(path):
    with path.open("rb") as f:
        head=f.read(64)
    require(len(head)==64 and head[:6]==b"\x7fELF\x02\x01" and int.from_bytes(head[18:20],"little")==62,"Expected little-endian ELF64 x86-64 binary")

def check_checksum_text(data):
    # Exactly one record for the expected binary, including rejection of a malformed duplicate.
    records=[line for line in data.splitlines() if line.strip()]
    require(records and all(re.fullmatch(r"[0-9a-fA-F]{64}[ \t]+\*?[A-Za-z0-9_.-]+",line) for line in records),"Malformed checksum asset")
    image_lines=[line for line in records if re.search(r"(?:^|[ 	])\*?"+re.escape(ARCHIVE_NAME)+r"$",line)]
    require(len(image_lines)==1 and image_lines[0].split()[0].lower()==ARCHIVE_HASH,"Missing, duplicate or mismatched archive record")
    lines=[line for line in records if re.search(r"(?:^|[ \t])\*?k3s[ \t]*$",line)]
    require(len(lines)==1 and re.fullmatch(r"[0-9a-fA-F]{64}[ \t]+\*?k3s",lines[0]) and lines[0].split()[0].lower()==BINARY_HASH,
            "Missing, duplicate or mismatched amd64 checksum record")

def stage_upload(directory,upload,checksum_hash):
    # SFTP files are user-controlled. Read via directory descriptor, no symlinks,
    # then verify private root copies. No executable is taken directly from /tmp.
    uid=int(os.environ.get("SUDO_UID","-1"))
    require(uid>0 and re.fullmatch(r"[a-f0-9]{32}",upload),"Invalid upload identity")
    path=pathlib.Path("/tmp")/("secureheadway-awx006-"+upload)
    flags=os.O_RDONLY|os.O_DIRECTORY|os.O_NOFOLLOW
    dfd=os.open(path,flags)
    copied={}
    try:
        meta=os.fstat(dfd)
        require(meta.st_uid==uid and stat.S_IMODE(meta.st_mode)==0o700,"Unsafe upload directory")
        require(set(os.listdir(dfd))=={"k3s","install.sh","sha256sum-amd64.txt",ARCHIVE_NAME},"Unexpected upload contents")
        stage=directory/"artifacts"
        absent(stage)
        require(shutil.disk_usage(directory).free>=ARCHIVE_BYTES+BINARY_BYTES+38620+359,"Insufficient space for private root artifact copies")
        require(checksum_hash==CHECKSUM_HASH,"Checksum asset pin differs")
        stage.mkdir(mode=0o700)
        for name,digest,limit in (("k3s",BINARY_HASH,BINARY_BYTES),("install.sh",INSTALL_HASH,38620),("sha256sum-amd64.txt",CHECKSUM_HASH,359),(ARCHIVE_NAME,ARCHIVE_HASH,ARCHIVE_BYTES)):
            fd=os.open(name,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK,dir_fd=dfd)
            target=stage/name
            with os.fdopen(fd,"rb") as inp, target.open("xb") as out:
                st=os.fstat(inp.fileno())
                require(stat.S_ISREG(st.st_mode) and st.st_uid==uid and st.st_nlink==1 and st.st_size==limit,"Unsafe upload file: "+name)
                total=0
                while True:
                    chunk=inp.read(1024*1024)
                    if not chunk: break
                    total+=len(chunk)
                    require(total<=limit,"Upload grew beyond limit")
                    out.write(chunk)
                out.flush();os.fsync(out.fileno())
            require(target.stat().st_size==limit and sha(target)==digest,"Staged size/digest mismatch: "+name)
            copied[name]=target
        check_elf(copied["k3s"])
        check_checksum_text(copied["sha256sum-amd64.txt"].read_text("ascii"))
        # Retain root-owned sources for review; remove only the four input files
        # after verifying their copies, never recursively delete an upload directory.
        for name in copied:
            os.unlink(name,dir_fd=dfd)
        require(os.stat(path,follow_symlinks=False).st_ino==meta.st_ino,"Upload directory replaced")
        path.rmdir()
    finally:
        os.close(dfd)
    print("Root-owned installer, binary, checksum and system-image archive verification: PASS",flush=True)
    return copied

def install(directory,upload,checksum_hash,hostname,ip):
    check_fresh()
    files=stage_upload(directory,upload,checksum_hash)
    images_hash=install_image_archive(files,directory)
    safe_dir(BIN.parent)
    # Publish the exact binary without overwriting another installation.
    fd,tmp=tempfile.mkstemp(prefix=".awx006-k3s-",dir=BIN.parent)
    try:
        with os.fdopen(fd,"wb") as out, files["k3s"].open("rb") as inp:
            shutil.copyfileobj(inp,out)
            out.flush();os.fsync(out.fileno())
        os.chmod(tmp,0o755);os.chown(tmp,0,0)
        require(sha(pathlib.Path(tmp))==BINARY_HASH,"Binary changed before publication")
        os.link(tmp,BIN)
    finally:
        os.unlink(tmp)
    require(sha(BIN)==BINARY_HASH and sha(files["install.sh"])==INSTALL_HASH,"Installer/binary recheck failed")
    env={"PATH":"/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","HOME":"/root","LC_ALL":"C",
         "INSTALL_K3S_SKIP_DOWNLOAD":"true","INSTALL_K3S_SKIP_ENABLE":"true","INSTALL_K3S_SKIP_START":"true",
         "INSTALL_K3S_SKIP_SELINUX_RPM":"true","INSTALL_K3S_BIN_DIR":"/usr/local/bin",
         "INSTALL_K3S_SYSTEMD_DIR":"/etc/systemd/system"}
    # Do not print vendor output: it may include unexpected local details.
    result=subprocess.run(["/bin/sh",str(files["install.sh"]),*server_args(hostname,ip)],env=env,capture_output=True,text=True,timeout=180)
    require(result.returncode==0,"Pinned installer did not complete; inspect staged artifacts and service locally")
    action("systemctl","daemon-reload")
    verify_installed(hostname,ip,False)
    print("Pinned K3s installed; service remains disabled and inactive: PASS",flush=True)
    return images_hash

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

def dependency(storage):
    # Publish only new root-controlled files; a partial operation blocks retry.
    safe_dir(GUARD.parent)
    absent(GUARD);absent(DEP)
    if not DEP.parent.exists():
        safe_dir(DEP.parent,create=True)
    safe_dir(DEP.parent)
    publish(GUARD,guard_text(storage["fs_uuid"],storage["disk_path"]))
    os.chmod(GUARD,0o755)
    run(str(GUARD))
    publish(DEP,DEP_TEXT)
    action("systemctl","daemon-reload")
    verify_dependency(storage)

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

def check_cluster(hostname,ip,images):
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
    verify_system_image_runtime(images,pods)
    return node["metadata"]["uid"],runtime_proof

def wait_ready(hostname,ip,images):
    deadline=time.monotonic()+420
    while True:
        try:
            uid,proof=check_cluster(hostname,ip,images)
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

def create_storage_objects(hostname,directory):
    free_storage()
    absent(DATA)
    for obj in kubejson("get","storageclasses")["items"]:
        require(obj["metadata"]["name"]!=SC,"StorageClass already exists")
    for obj in kubejson("get","pv")["items"]:
        require(obj["metadata"]["name"]!=PV,"PV already exists")
        path=obj["spec"].get("local",{}).get("path") or obj["spec"].get("hostPath",{}).get("path")
        if path:
            require(not (real(path)==str(MOUNT) or real(path).startswith(str(MOUNT)+"/") or str(MOUNT).startswith(real(path).rstrip("/")+"/")),"Existing volume overlaps dedicated database mount")
    DATA.mkdir(mode=0o755);os.chmod(DATA,0o755)
    safe_dir(DATA)
    require(DATA.stat().st_dev==MOUNT.stat().st_dev,"Data directory not on database filesystem")
    paths=[]
    for obj in manifests(hostname):
        path=directory/(obj["metadata"]["name"]+".json")
        absent(path);write_json(path,obj)
        paths.append(path)
    for path in paths:
        kube("create","--dry-run=server","-f",str(path))
    for path in paths:
        kube("create","-f",str(path))
    deadline=time.monotonic()+90
    while True:
        try:
            return verify_storage_objects(hostname)
        except RuntimeError:
            if time.monotonic()>=deadline: raise
            time.sleep(3)

def validate_pending_start(saved,pending,identity,boot):
    require(saved.get("stage")=="dependency" and saved.get("boot")==boot
            and pending.get("stage")=="start" and pending.get("status")=="IN_PROGRESS"
            and re.fullmatch(r"[a-f0-9]{32}",pending.get("attempt",""))
            and all(pending.get(k)==v for k,v in identity.items()),
            "Recovery requires matching pending start and prior dependency on the same boot")

def main():
    require(len(sys.argv)==20,"Invalid AWX-006 invocation")
    stage,vmid,cfg,token,attempt,hostname,os_bytes,db_bytes,slot,storage_token,machine_id,root_id,part_id,fs_id,prereq_token,ip,upload,checksum_hash,resume=sys.argv[1:]
    require(resume in ("normal","recover-start") and (resume=="normal" or stage=="start") and stage in STAGES and re.fullmatch(UUID_RE,vmid) and re.fullmatch(r"[A-Fa-f0-9]{64}",cfg)
            and all(re.fullmatch(r"[a-f0-9]{32}",x) for x in (token,attempt,storage_token,machine_id,prereq_token))
            and all(re.fullmatch(UUID_RE,x) for x in (root_id,part_id,fs_id))
            and re.fullmatch(r"[a-z0-9][a-z0-9-]{0,62}",hostname)
            and str(ipaddress.IPv4Address(ip))==ip and (upload=="none" or re.fullmatch(r"[a-f0-9]{32}",upload))
            and (checksum_hash=="none" or re.fullmatch(r"[a-f0-9]{64}",checksum_hash)),"Invalid identity inputs")
    os_bytes,db_bytes,slot=int(os_bytes),int(db_bytes),int(slot)
    require(slot==3 and db_bytes>=100*2**30 and os.geteuid()==0 and run("hostname","-s")==hostname and run("systemd-detect-virt")=="microsoft" and run("uname","-m")=="x86_64","Wrong execution context or unsupported database capacity")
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
    def verify_os_storage():
        disks=disk_inventory();root,uuid,source=root_identity(disks,os_bytes)
        require(uuid==root_id,"OS UUID changed")
        disk,_,_=candidate(disks,root,storage,db_bytes,slot)
        part,uuid=partition(disk,storage)
        require(uuid==fs_id,"DB UUID changed")
        mounted_check(part,uuid)
        verify_swap(source,prereq);verify_modules();verify_sysctl()
        print("AWX-004/005 storage and operating system prerequisites: PASS",flush=True)
    safe_dir(BASE,create=True)
    directory=BASE/vmid;safe_dir(directory,create=True)
    with os.fdopen(os.open(directory/"lock",os.O_RDWR|os.O_CREAT|os.O_NOFOLLOW,0o600),"r+") as lease:
        fcntl.flock(lease,fcntl.LOCK_EX|fcntl.LOCK_NB)
        report=directory/"evidence.json";pending=directory/"pending.json"
        recovering=resume=="recover-start"
        if not recovering: absent(pending)
        saved={}
        if report.exists() or report.is_symlink():
            safe_file(report);saved=json.loads(report.read_text())
        expected=STAGES[STAGES.index(stage)-1] if stage!="baseline" else None
        require(saved.get("stage")==expected,"Guest stage out of order; inspect evidence before retry")
        identity.update(token=token,prereq_token=prereq_token,ip=ip,version=VERSION,pv_gib=PV_GIB)
        if saved:
            require(saved.get("status")=="PASS" and all(saved.get(k)==v for k,v in identity.items()),"Prior AWX-006 evidence mismatch")
        prior_pending=None
        if recovering:
            safe_file(pending)
            prior_pending=json.loads(pending.read_text())
            validate_pending_start(saved,prior_pending,identity,boot)
        verify_os_storage()
        if stage=="baseline":
            check_fresh()
            require(shutil.disk_usage("/").free>=5*2**30,"Insufficient available OS disk capacity")
            require(pathlib.Path("/sys/fs/cgroup/cgroup.controllers").is_file() and "memory" in pathlib.Path("/sys/fs/cgroup/cgroup.controllers").read_text().split(),"Memory cgroup unavailable")
            saved=dict(identity)
        else:
            if stage in ("install","dependency","start","storage") and not recovering:
                write_json(pending,dict(identity,stage=stage,attempt=attempt,status="IN_PROGRESS"))
            if stage=="install":
                require(upload!="none" and checksum_hash!="none","Missing approved artifact evidence")
                saved["image_identity_sha256"]=install(directory,upload,checksum_hash,hostname,ip)
                saved["archive_sha256"]=ARCHIVE_HASH
                saved["checksum_sha256"]=checksum_hash
            else:
                verify_installed(hostname,ip,recovering or stage in ("storage","pre-restart","verify"))
                require(saved.get("checksum_sha256")==checksum_hash==CHECKSUM_HASH and saved.get("archive_sha256")==ARCHIVE_HASH,"Artifact evidence changed")
                images=verify_image_archive(directory,saved["image_identity_sha256"])
                if stage=="dependency":
                    dependency(storage);verify_installed(hostname,ip,False)
                else:
                    verify_dependency(storage)
                    if stage=="start":
                        if recovering:
                            require(property_value("ActiveState")=="active","Pending start not active; stop and review")
                            print("Recover existing enabled and running K3s; no service changes",flush=True)
                        else:
                            action("systemctl","enable","k3s.service")
                            action("systemctl","start","k3s.service")
                        verify_installed(hostname,ip,True)
                        saved["node_uid"],proof=wait_ready(hostname,ip,images)
                        saved.update(proof,system_images_verified=True)
                        if recovering: saved["recovered_start_attempt"]=prior_pending["attempt"]
                    else:
                        uid,proof=wait_ready(hostname,ip,images)
                        require(uid==saved["node_uid"],"Kubernetes node identity changed")
                        # Prior R01 successful starts did not report runtime proof.
                        require(all(k not in saved or saved[k]==v for k,v in proof.items()),"K3s runtime changed")
                        saved.update(proof,system_images_verified=True)
                        if stage=="storage":
                            saved["pv_uid"]=create_storage_objects(hostname,directory)
                        else:
                            require(verify_storage_objects(hostname)==saved["pv_uid"],"PV identity changed")
                            if stage=="pre-restart": saved["pre_restart_boot"]=boot
                            if stage=="verify":
                                require(boot!=saved["pre_restart_boot"],"New boot not verified")
                                saved["restart_boot"]=boot
        verify_os_storage()
        saved.update(stage=stage,attempt=attempt,boot=boot,status="PASS")
        if recovering:
            archive=directory/("start-pending-"+prior_pending["attempt"]+".json")
            contents=pending.read_bytes()
            require(json.loads(contents)==prior_pending,"Pending start marker changed")
            if archive.exists() or archive.is_symlink():
                safe_file(archive);require(archive.read_bytes()==contents,"Prior pending archive differs")
            else:
                publish(archive,contents)
        write_json(report,saved)
        if pending.exists(): pending.unlink()
        print("AWX-006 guest "+stage+": PASS",flush=True)

try:
    main()
except Exception as exc:
    print("AWX-006 guest FAIL: "+str(exc),file=sys.stderr,flush=True)
    sys.exit(1)
PY
