"""Offline fixtures: no network, VM, package manager or Kubernetes changes."""
import ctypes, hashlib, io, json, pathlib, re, subprocess, tarfile, tempfile, unittest
from unittest.mock import Mock
HERE=pathlib.Path(__file__).resolve().parent
ROOT=HERE if (HERE/"AWX-006-Guest-R03.sh").exists() else HERE.parent

def guest(name):
    src=(ROOT/name).read_text()
    body=src.split("<<'PY'\n",1)[1].rsplit("\nPY",1)[0]
    # Load definitions without executing the privileged entry point.
    body=body[:body.rindex("\ntry:\n    main()")]
    ns={"__name__":"fixture"}
    exec(compile(body,name,"exec"),ns)
    return ns

def zstd(data):
    lib=ctypes.CDLL("libzstd.so.1")
    lib.ZSTD_compressBound.argtypes=[ctypes.c_size_t];lib.ZSTD_compressBound.restype=ctypes.c_size_t
    lib.ZSTD_compress.argtypes=[ctypes.c_void_p,ctypes.c_size_t,ctypes.c_void_p,ctypes.c_size_t,ctypes.c_int];lib.ZSTD_compress.restype=ctypes.c_size_t
    lib.ZSTD_isError.argtypes=[ctypes.c_size_t];lib.ZSTD_isError.restype=ctypes.c_uint
    buf=ctypes.create_string_buffer(lib.ZSTD_compressBound(len(data)))
    n=lib.ZSTD_compress(buf,len(buf),data,len(data),3)
    assert not lib.ZSTD_isError(n)
    return buf.raw[:n]

def oci(names,arch="amd64",missing_layer=False,duplicate=False):
    files={}
    def raw(data):
        h=hashlib.sha256(data).hexdigest()
        files["blobs/sha256/"+h]=data
        return {"digest":"sha256:"+h,"size":len(data)}
    def obj(value):
        return raw(json.dumps(value,sort_keys=True).encode())
    root=[]
    for name in names:
        layer=raw((name+":layer").encode())
        if missing_layer:files.pop("blobs/sha256/"+layer["digest"][7:])
        config=obj({"architecture":arch,"os":"linux","fixture":name})
        manifest=obj({"schemaVersion":2,"config":config,"layers":[layer]})
        root.append(dict(manifest,annotations={"io.containerd.image.name":name}))
    if duplicate:root.append(root[0])
    files["index.json"]=json.dumps({"schemaVersion":2,"manifests":root}).encode()
    out=io.BytesIO()
    with tarfile.open(fileobj=out,mode="w") as tf:
        for name,data in files.items():
            member=tarfile.TarInfo(name);member.size=len(data)
            tf.addfile(member,io.BytesIO(data))
    return zstd(out.getvalue())

class Tests(unittest.TestCase):
    def setUp(self):
        self.k=guest("AWX-006-Guest-R03.sh")
        self.a=guest("AWX-008-Guest-R04.sh")
    def test_archive_metadata_positive(self):
        with tempfile.TemporaryDirectory() as d:
            p=pathlib.Path(d)/"fixture.zst";p.write_bytes(oci(self.k["SYSTEM_IMAGES"]))
            proof,total=self.k["archive_metadata"](p)
            self.assertEqual(set(proof),set(self.k["SYSTEM_IMAGES"]))
            self.assertGreater(total,0)
            for row in proof.values():
                self.assertEqual(set(row),{"target","manifest","config"})
                self.assertTrue(all(re.fullmatch(r"sha256:[a-f0-9]{64}",x) for x in row.values()))
    def test_archive_metadata_negative(self):
        names=self.k["SYSTEM_IMAGES"]
        fixtures=[oci(names[:-1]),oci(names,arch="arm64"),oci(names,duplicate=True),
                  oci(names,missing_layer=True),oci(names)[:-7],b"not zstd"]
        with tempfile.TemporaryDirectory() as d:
            p=pathlib.Path(d)/"bad.zst"
            for data in fixtures:
                p.write_bytes(data)
                with self.assertRaises((RuntimeError,tarfile.TarError,ValueError,EOFError)):self.k["archive_metadata"](p)
    def test_stream_large_frame(self):
        data=b"A"*(3*1024*1024)+b"END"
        with self.k["ZstdReader"](io.BytesIO(zstd(data))) as rd:
            self.assertEqual(io.BufferedReader(rd).read(),data)
    def test_release_checksum_record(self):
        n=self.k
        good=n["BINARY_HASH"]+"  k3s\n"+n["ARCHIVE_HASH"]+"  "+n["ARCHIVE_NAME"]+"\n"
        n["check_checksum_text"](good)
        for bad in [good.splitlines()[0],good+good,good.replace(n["ARCHIVE_HASH"],"0"*64),good+"malformed"]:
            with self.assertRaises(RuntimeError):n["check_checksum_text"](bad)
    def test_runtime_image_identity_fixture(self):
        n=self.k
        names=n["SYSTEM_IMAGES"]
        proof={name:{key:"sha256:"+hashlib.sha256((name+key).encode()).hexdigest() for key in ("target","manifest","config")} for name in names}
        pods=[]
        for name in (names[2],names[3],names[6]):
            pods.append({"spec":{"containers":[{"name":"c","image":name}]},"status":{"containerStatuses":[{"name":"c","imageID":name.split(":")[0]+"@"+proof[name]["manifest"]}]}})
        def run(*args):
            if args[-3:]==("images","ls"): raise AssertionError(args)
            if args[-2:]==("images","ls"):
                return "REF TYPE DIGEST\n"+"\n".join(name+" type "+row["target"] for name,row in proof.items())
            if args[-2]=="inspecti":
                name=args[-1];return json.dumps({"status":{"id":proof[name]["config"],"repoTags":[name]}})
            if "pods" in args:return json.dumps({"items":[{"state":"SANDBOX_READY","id":"a"*64,"metadata":{"namespace":"kube-system"}}]})
            if "containers" in args:return json.dumps({"Image":names[-1]})
            raise AssertionError(args)
        n["run"]=run
        n["verify_system_image_runtime"](proof,pods)
        pods[0]["status"]["containerStatuses"][0]["imageID"]="sha256:"+"0"*64
        with self.assertRaises(RuntimeError):n["verify_system_image_runtime"](proof,pods)
    def test_apt_preflight_no_install_and_negative(self):
        n=self.a;calls=[]
        plan="Inst nginx (1.24.0-2ubuntu7.23 Ubuntu [amd64])\nInst nginx-common (1.24.0-2ubuntu7.23 Ubuntu [all])\n"
        n["pristine_nginx"]=lambda:None
        n["publish"]=lambda p,b:p.write_bytes(b)
        n["safe_dir"]=lambda p,create=False:p.mkdir() if create else None
        def fake(args,**kwargs):
            calls.append(args)
            return subprocess.CompletedProcess(args,0,plan if "-s" in args else "","")
        original=n["subprocess"].run
        try:
            n["subprocess"].run=fake
            with tempfile.TemporaryDirectory() as d:
                result=n["nginx_preflight"](pathlib.Path(d))
                self.assertEqual(result["nginx_preflight_version"],"1.24.0-2ubuntu7.23")
                self.assertFalse(any("-y" in a for a in calls))
                self.assertTrue(any("-s" in a for a in calls))
                self.assertEqual(list(pathlib.Path(d).iterdir()),[])
                for bad in ["Remv libc6\n"+plan, "Inst libc6 [1] (2 Ubuntu)\n"+plan, "0 newly installed\n",plan.replace("7.23","7.24")]:
                    plan_before=plan;plan=bad
                    with self.assertRaises(RuntimeError):n["nginx_preflight"](pathlib.Path(d))
                    plan=plan_before
        finally:n["subprocess"].run=original
    def test_revision_and_source_contracts(self):
        for f in ("AWX-002.4-R02.ps1","AWX-002.5-R02.ps1"):
            s=(ROOT/f).read_text()
            self.assertLess(s.index("$expectedHash ="),s.index("Authenticated ISO checksum differs"))
            self.assertIn("97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8",s)
        for f,g in (("AWX-006-R05.ps1","AWX-006-Guest-R03.sh"),("AWX-008-R06.ps1","AWX-008-Guest-R04.sh")):
            s=(ROOT/f).read_text(); h=hashlib.sha256((ROOT/g).read_bytes()).hexdigest().upper()
            self.assertIn("$GuestDigest = '"+h+"'",s)
        for f in ("AWX-007-R05.ps1","AWX-008-R06.ps1","AWX-009-R04.ps1"):
            s=(ROOT/f).read_text()
            self.assertIn("$k3s.Revision -ceq 'R05'",s);self.assertIn("$k3s.Guest.system_images_verified -eq $true",s)
        for f in ("AWX-008-R06.ps1","AWX-009-R04.ps1"):self.assertIn("$op.Revision -ceq 'R05'",(ROOT/f).read_text())
        self.assertIn("$app.Revision -ceq 'R06'",(ROOT/"AWX-009-R04.ps1").read_text())

if __name__=="__main__":unittest.main(verbosity=2)
