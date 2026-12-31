#!/usr/bin/env python3
"""Developer-only AWX client qualification ZIP builder; no install or signing."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import tempfile
import zipfile

PROFILE = "AWX-Client-Qualification-Build-Profile-R01.json"
SCHEMA = "SecureHeadway-AWX-ReleaseManifest-R01"
SAFE = re.compile(r"[A-Za-z0-9_-][A-Za-z0-9_.-]*(?:/[A-Za-z0-9_-][A-Za-z0-9_.-]*)*\Z")
RESERVED = {"CON", "PRN", "AUX", "NUL", *(f"COM{i}" for i in range(1,10)), *(f"LPT{i}" for i in range(1,10))}

def digest(raw):
    return hashlib.sha256(raw).hexdigest().upper()

def git_blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()

def require(condition, message):
    if not condition:
        raise ValueError(message)

def parse(raw):
    def pairs(items):
        out = {}
        for key, value in items:
            require(key not in out, "Duplicate JSON key: " + key)
            out[key] = value
        return out
    return json.loads(raw.decode("utf-8"), object_pairs_hook=pairs)

def safe_path(path):
    require(isinstance(path, str) and SAFE.fullmatch(path), "Unsafe package path")
    for component in PurePosixPath(path).parts:
        require(not component.endswith(".") and component.split(".")[0].upper() not in RESERVED,
                "Unsafe Windows path: " + path)
    require(path in ("Invoke-AWXComponent.ps1", "ansible/playbooks/awx-smoke-test.yml") or
            re.fullmatch(r"documentation/(?:installation|architecture|operations)/[A-Za-z0-9_.-]+\.md", path) or
            re.fullmatch(r"documentation/installation/(?:installation-runbook-scripts|hardware-verification-scripts)/AWX-[A-Za-z0-9_.-]+\.(?:ps1|py|sh)", path),
            "Not a customer AWX component: " + path)

def git_reader(repository, commit):
    require(re.fullmatch(r"[0-9a-f]{40}", commit), "A full approved commit is required")
    # Do not allow caller-supplied Git environment to redirect object/config lookup.
    require(not any(k.upper().startswith("GIT_") for k in os.environ), "Remove Git environment overrides before building")
    env = dict(os.environ)
    env.update(GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull, GIT_NO_REPLACE_OBJECTS="1", GIT_TERMINAL_PROMPT="0")
    def git(*args):
        return subprocess.run(["git", "--no-replace-objects", "-C", str(repository), *args],
                              env=env, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE).stdout
    require(git("cat-file", "-t", commit).strip() == b"commit", "Approved source commit not found")
    def read(path):
        if path != "ReleaseManifest.json":
            safe_path(path)
        row = git("ls-tree", "-z", commit, "--", path)
        parts = row.split(b"\0")
        require(len(parts) == 2 and parts[1] == b"", "Expected one tracked source file: " + path)
        meta, name = parts[0].split(b"\t", 1)
        mode, kind, oid = meta.split()
        require(mode in (b"100644", b"100755") and kind == b"blob" and name.decode() == path,
                "Non-regular or mismatched source file: " + path)
        raw = git("cat-file", "blob", oid.decode())
        require(git_blob(raw) == oid.decode(), "Git blob mismatch: " + path)
        return raw
    return read

def payload(profile, read):
    require(profile["Schema"] == "SecureHeadway-AWX-ClientBuildProfile-R01", "Wrong build profile")
    require(re.fullmatch(r"[0-9a-f]{40}", profile["SourceCommit"]), "Invalid source commit")
    manifest_raw = read("ReleaseManifest.json")
    require(digest(manifest_raw) == profile["ManifestSHA256"], "Approved manifest digest differs")
    require(git_blob(manifest_raw) == profile["ManifestGitBlob"], "Approved manifest Git identity differs")
    manifest = parse(manifest_raw)
    require(manifest["Schema"] == SCHEMA and manifest["ReleaseId"] == profile["ReleaseId"], "Wrong release manifest")
    entries = manifest["Files"]
    require(isinstance(entries, list) and len(entries) == profile["FileCount"], "Wrong payload count")
    approved = profile["GitBlobs"]
    result = {}
    seen = set()
    for item in entries:
        path = item["Path"]
        safe_path(path)
        require(path.casefold() not in seen, "Duplicate Windows path: " + path)
        seen.add(path.casefold())
        require(type(item["Bytes"]) is int and item["Bytes"] >= 0 and re.fullmatch(r"[A-F0-9]{64}", item["SHA256"]), "Malformed manifest entry")
        require(path in approved, "Path absent from approved source inventory")
        raw = read(path)
        require(len(raw) == item["Bytes"] and digest(raw) == item["SHA256"] and git_blob(raw) == approved[path], "Component identity mismatch: " + path)
        result[path] = raw
    require(set(result) == set(approved), "Incomplete source inventory")
    require({"Invoke-AWXComponent.ps1", "ansible/playbooks/awx-smoke-test.yml", "documentation/installation/AWX-Installation-Runbook.md", "documentation/operations/AWX-Recovery-Runbook.md"} <= set(result), "Missing required entrypoint")
    result["ReleaseManifest.json"] = manifest_raw
    return result

def verify_zip(path, expected):
    with zipfile.ZipFile(path, "r") as z:
        require(z.namelist() == sorted(expected), "Archive contains unexpected/missing/duplicate paths")
        require(z.testzip() is None, "Archive CRC failed")
        for name, raw in expected.items():
            require(z.read(name) == raw, "Archive bytes differ: " + name)
    return digest(path.read_bytes())

def build(profile, read, output):
    output = Path(output).absolute()
    require(output.name.endswith("-UNSIGNED.zip"), "Output must end with -UNSIGNED.zip")
    require(not output.exists() and not output.is_symlink(), "Output already exists; choose a new name")
    require(output.parent.is_dir(), "Output parent must already exist")
    # Validate the complete payload before writing any archive.
    expected = payload(profile, read)
    fd, name = tempfile.mkstemp(prefix=".awx-build-", suffix=".zip", dir=output.parent)
    os.close(fd)
    temp = Path(name)
    try:
        with zipfile.ZipFile(temp, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            for path in sorted(expected):
                info = zipfile.ZipInfo(path, (2026, 12, 31, 0, 0, 0))
                info.create_system = 3
                info.external_attr = 0o100644 << 16
                info.compress_type = zipfile.ZIP_DEFLATED
                z.writestr(info, expected[path], compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
        sha = verify_zip(temp, expected)
        # Publish the fully verified temporary archive atomically, without
        # overwriting an existing name. Refuse filesystems without hard links.
        os.link(temp, output)
        require(verify_zip(output, expected) == sha, "Written archive differs")
        return sha, len(expected)
    finally:
        temp.unlink(missing_ok=True)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repository", type=Path, default=Path(__file__).resolve().parents[3])
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    profile = parse(Path(__file__).with_name(PROFILE).read_bytes())
    sha, count = build(profile, git_reader(args.repository, profile["SourceCommit"]), args.output)
    print(f"UNSIGNED QUALIFICATION ARCHIVE: PASS | {count} entries | SHA256 {sha}")
    print("NOT INSTALLABLE: independently trusted CMS release signing and native package qualification are pending.")

if __name__ == "__main__":
    main()
