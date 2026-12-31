"""Offline tests for actual build functions; no infrastructure or production signing."""
import copy
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
BUILD = HERE.parent / "Build-AWXClientBundle-R01.py"
PROFILE = HERE.parent / "AWX-Client-Qualification-Build-Profile-R01.json"
if not BUILD.exists():
    BUILD, PROFILE = HERE / "build.py", HERE / "AWX-Client-Qualification-Build-Profile-R01.json"
spec = importlib.util.spec_from_file_location("builder", BUILD)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
profile = m.parse(PROFILE.read_bytes())

def reject(name, call):
    try:
        call()
    except (ValueError, OSError, KeyError, subprocess.CalledProcessError, zipfile.BadZipFile):
        print("PASS rejection:", name)
    else:
        raise AssertionError("Unexpected acceptance: " + name)

def run(repository):
    source = m.git_reader(repository, profile["SourceCommit"])
    expected = m.payload(profile, source)
    assert len(expected) == 58 and "ReleaseManifest.p7m" not in expected
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        first, second = tmp/"One-UNSIGNED.zip", tmp/"Two-UNSIGNED.zip"
        a, n = m.build(profile, source, first)
        b, _ = m.build(profile, source, second)
        assert n == 58 and a == b and first.read_bytes() == second.read_bytes()
        with zipfile.ZipFile(first) as z:
            assert z.namelist() == sorted(expected)
            z.extractall(tmp/"isolated")
            assert not (tmp/"isolated"/".git").exists()
            assert not (tmp/"isolated"/"ReleaseManifest.p7m").exists()
            assert all((tmp/"isolated"/f).read_bytes() == raw for f,raw in expected.items())
        print("PASS deterministic build, exact 58 entries, repository-free extracted bytes")
        reject("existing archive", lambda:m.build(profile, source, first))
        reject("unlabelled output", lambda:m.build(profile, source, tmp/"bad.zip"))
        reject("modified manifest", lambda:m.payload(profile, lambda p:source(p)+b"x" if p=="ReleaseManifest.json" else source(p)))
        reject("modified component", lambda:m.payload(profile, lambda p:source(p)+b"x" if p=="Invoke-AWXComponent.ps1" else source(p)))
        reject("missing component", lambda:m.payload(profile, lambda p: (_ for _ in ()).throw(FileNotFoundError(p)) if p=="Invoke-AWXComponent.ps1" else source(p)))
        for path in ["../escape", "C:/outside", "documentation/AWX-Client-Distribution/internal.md", "documentation/installation/CON.md", "documentation/installation/foo.md.", "documentation/installation/secret.txt", ".git/config"]:
            reject("unsafe path "+path, lambda p=path:m.safe_path(p))
        # Re-pin a mutated manifest only to exercise independent path checks.
        modified = copy.deepcopy(m.parse(expected["ReleaseManifest.json"]))
        modified["Files"][1] = copy.deepcopy(modified["Files"][0])
        raw = json.dumps(modified).encode()
        bad = dict(profile, ManifestSHA256=m.digest(raw), ManifestGitBlob=m.git_blob(raw))
        reject("duplicate manifest path", lambda:m.payload(bad, lambda p:raw if p=="ReleaseManifest.json" else source(p)))
        incomplete = copy.deepcopy(profile);incomplete["GitBlobs"].pop("Invoke-AWXComponent.ps1")
        reject("incomplete allowlist", lambda:m.payload(incomplete, source))
        with zipfile.ZipFile(second,"a") as z:z.writestr("unapproved.txt",b"unexpected")
        reject("unexpected ZIP entry", lambda:m.verify_zip(second,expected))
    print("PASS all offline builder tests")

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--repository", type=Path)
    parser.add_argument("--fixture-snapshot", type=Path, help="Test exact payload in a disposable Git fixture; not authoritative source commit")
    a=parser.parse_args()
    if a.fixture_snapshot:
        # The actual builder reads raw Git blobs, not workspace files.
        with tempfile.TemporaryDirectory() as temp:
            import shutil
            repo=Path(temp)/"repo";shutil.copytree(a.fixture_snapshot, repo)
            def git(*args):
                return subprocess.check_output(["git","-C",str(repo),*args]).decode().strip()
            git("init","-q");git("config","user.name","Offline Fixture");git("config","user.email","fixture@example.invalid")
            git("config","core.autocrlf","false");git("add",".");git("commit","-qm","Exact payload fixture")
            profile["SourceCommit"]=git("rev-parse","HEAD")
            (repo/"Invoke-AWXComponent.ps1").write_bytes(b"DIRTY CHECKOUT")
            run(repo)
    else:
        run(a.repository or HERE.parents[3])
