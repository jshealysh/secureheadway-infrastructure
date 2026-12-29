#!/usr/bin/env python3
"""Offline recovery contract fixtures; no native K3s/PowerShell/GnuPG operations."""
import ast, base64, io, copy, hashlib, importlib.util, json, pathlib, re, tarfile, tempfile, unittest
from unittest.mock import Mock

HERE=pathlib.Path(__file__).resolve().parent
if not (HERE/"AWX-Recovery-R01.py").is_file():HERE=HERE.parent
spec=importlib.util.spec_from_file_location("recovery",HERE/"AWX-Recovery-R01.py");r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)

def guest_code(name):
    text=(HERE/name).read_text();lines=text.splitlines()
    start=next(i for i,s in enumerate(lines) if s.startswith("exec python3"))
    return "\n".join(lines[start+1:-1])

class RecoveryTests(unittest.TestCase):
    def archive(self, root, mutate=None, member=None):
        for name,content in {"tower.db":b"PGDMPsynthetic","awx_object":b"spec: {}","secrets.yml":b"secrets: {}"}.items():(root/name).write_bytes(content)
        m={"schema":"SH-AWX-RECOVERY-R01","awx":"24.6.1","operator":"2.19.1","postgres":r.PG,"files":{n:r.digest_record(root/n) for n in r.FILES}}
        if mutate:mutate(m)
        (root/"manifest.json").write_text(json.dumps(m))
        p=root/"archive.tar"
        with tarfile.open(p,"w") as t:
            for n in (*r.FILES,"manifest.json"):
                if member and member[0]==n:
                    raw=(root/n).read_bytes();info=tarfile.TarInfo(member[1]);info.size=len(raw);t.addfile(info,io.BytesIO(raw))
                else:t.add(root/n,arcname=n)
        return p
    def unpack(self, mutate=None, member=None, limit=100000):
        with tempfile.TemporaryDirectory() as d:
            root=pathlib.Path(d);p=self.archive(root,mutate,member);out=root/"out";out.mkdir()
            return r.validate_tar(p,out,limit)
    def test_valid_exact_archive(self):
        self.assertEqual(self.unpack()["schema"],"SH-AWX-RECOVERY-R01")
    def test_tamper(self):
        with self.assertRaises(RuntimeError):self.unpack(lambda m:m["files"]["tower.db"].update(sha256="0"*64))
    def test_wrong_version(self):
        with self.assertRaises(RuntimeError):self.unpack(lambda m:m.update(awx="latest"))
    def test_traversal_duplicate_and_missing(self):
        for n in ("../tower.db","/tower.db","secrets.yml","other"):
            with self.subTest(n=n),self.assertRaises(RuntimeError):self.unpack(member=("tower.db",n))
    def test_capacity(self):
        with self.assertRaises(RuntimeError):self.unpack(limit=2)
    def test_symlink(self):
        with tempfile.TemporaryDirectory() as d:
            root=pathlib.Path(d);p=root/"archive.tar"
            with tarfile.open(p,"w") as t:
                m=tarfile.TarInfo("tower.db");m.type=tarfile.SYMTYPE;m.linkname="/etc/passwd";t.addfile(m)
            out=root/"out";out.mkdir()
            with self.assertRaises(RuntimeError):r.validate_tar(p,out,10**5)
    def test_guest_compile_and_pins(self):
        for guest,host in [("AWX-008-Guest-R05.sh","AWX-008-R07.ps1"),("AWX-009-Guest-R02.sh","AWX-009-R05.ps1")]:
            compile(guest_code(guest),guest,"exec")
            self.assertIn(hashlib.sha256((HERE/guest).read_bytes()).hexdigest().upper(),(HERE/host).read_text())
    def test_restore_receipt_guards(self):
        # Evaluate only the real receipt function, with local file/API fixture.
        for guest in ("AWX-008-Guest-R05.sh","AWX-009-Guest-R02.sh"):
            tree=ast.parse(guest_code(guest));fn=next(n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=="recovery_proof")
            with tempfile.TemporaryDirectory() as d:
                vm="12345678-1234-1234-1234-123456789abc";source="98765432-1234-1234-1234-123456789abc";digest="a"*64
                path=pathlib.Path(d)/vm;path.mkdir()
                receipt={"status":"RESTORED_PENDING_VERIFICATION","vmid":vm,"archive_sha256":digest,"source_vmid":source,"awx_uid":"app","restore_uid":"restore","staging_claim_uid":"stage","management_image":next(iter(r.PG_IDS)),"key_match":True,"sampled_data_match":True,"key_name":"awx-secret-key","key_sha256":hashlib.sha256(b"test-key").hexdigest()}
                file=path/"restore.json";file.write_text(json.dumps(receipt));file.chmod(0o600)
                objects={"awxrestore":{"metadata":{"uid":"restore"},"status":{"restoreComplete":True},"spec":{"deployment_name":"awx","backup_pvc":"secureheadway-awx-recovery-stage","backup_dir":"/backups/recovery","force_drop_db":False,"postgres_image":r.PG.split(":latest")[0],"postgres_image_version":r.PG.split(":",1)[1]}},
                         "pvc":{"metadata":{"uid":"stage"},"status":{"phase":"Bound"},"spec":{"volumeName":"stage-pv","storageClassName":"local-path"}},
                         "awx":{"metadata":{"uid":"app"},"spec":{"secret_key_secret":"awx-secret-key"}},
                         "secret":{"data":{"secret_key":base64.b64encode(b"test-key").decode()}}}
                # Replace only pathlib.Path construction to redirect the fixed path into fixture.
                import types,stat
                env={"require":r.need,"re":re,"UUID_RE":r.UUID,"pathlib":types.SimpleNamespace(Path=lambda _:pathlib.Path(d)),"safe_dir":lambda _:None,"safe_file":lambda _:None,"json":json,"kubejson":lambda _,kind,*a:objects[kind],"NS":"awx","PV":"awx-postgresql-pv","APP_IMAGES":{"postgres":{"repository":r.PG.split(":latest")[0],"tag":"latest","amd64":r.PG.split("@")[1],"index":list(r.PG_IDS)[0],"config":list(r.PG_IDS)[1]}},"stat":stat,"hashlib":hashlib,"base64":base64}
                env["APP_IMAGES"]["postgres"]["index"]=receipt["management_image"]
                exec(compile(ast.Module(body=[fn],type_ignores=[]),guest,"exec"),env)
                proof=env["recovery_proof"]
                self.assertTrue(proof(vm,digest)["key_match"])
                with self.assertRaises(RuntimeError):proof(vm,"b"*64)
                for key,value in [("source_vmid",vm),("restore_uid","wrong"),("management_image","sha256:"+"0"*64)]:
                    bad=dict(receipt,**{key:value});file.write_text(json.dumps(bad))
                    with self.assertRaises(RuntimeError):proof(vm,digest)
                file.write_text(json.dumps(receipt))
                objects["awxrestore"]["spec"]["force_drop_db"]=True
                with self.assertRaises(RuntimeError):proof(vm,digest)
                objects["awxrestore"]["spec"]["force_drop_db"]=False
                objects["pvc"]["spec"]["volumeName"]="awx-postgresql-pv"
                with self.assertRaises(RuntimeError):proof(vm,digest)
                objects["pvc"]["spec"]["volumeName"]="stage-pv"
                objects["secret"]["data"]["secret_key"]=base64.b64encode(b"wrong-key").decode()
                with self.assertRaises(RuntimeError):proof(vm,digest)
    def test_mode_lineage(self):
        g=guest_code("AWX-008-Guest-R05.sh");p=(HERE/"AWX-008-R07.ps1").read_text();g9=guest_code("AWX-009-Guest-R02.sh")
        self.assertIn('identity["recovery_archive"]=recovery',g)
        self.assertIn('if restoring:',g)
        self.assertIn('kube("create","--validate=strict","-f",str(path))',g)
        self.assertIn("Recovery archive selection changed",p)
        self.assertIn('app.get("recovery")==recovery_proof',g9)
        self.assertIn('force_drop_db":False',(HERE/"AWX-Recovery-R01.py").read_text())
if __name__=="__main__":unittest.main(verbosity=2)
