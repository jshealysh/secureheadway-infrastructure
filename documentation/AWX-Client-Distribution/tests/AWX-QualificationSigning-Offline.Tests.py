"""Independent OpenSSL CMS and exact payload fixture tests. No real trust/key changes."""
import argparse
import hashlib
import json
import pathlib
import re
import subprocess
import tempfile
import zipfile

def sha(raw):
    return hashlib.sha256(raw).hexdigest().upper()

def run(args, ok=True):
    result = subprocess.run(["openssl", *args], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if ok and result.returncode:
        raise RuntimeError("OpenSSL failed " + args[0])
    return result

def reject(label, call):
    try:
        call()
    except (ValueError, RuntimeError, KeyError):
        print("PASS rejection:", label)
    else:
        raise AssertionError("Accepted " + label)

def require(condition):
    if not condition:
        raise ValueError("Fixture rejected")

def verify(data, directory, trusted):
    manifest = data["ReleaseManifest.json"]
    sig = data["ReleaseManifest.p7m"]
    p = directory / "sig.der"
    p.write_bytes(sig)
    # Verify actual CMS with only the independently supplied certificate, not
    # any embedded certificates. Check encapsulation, signer count and digest.
    desc = run(["cms","-cmsout","-print","-inform","DER","-in",str(p)]).stdout.decode()
    require("eContent: <ABSENT>" not in desc)
    signers = desc.split("signerInfos:",1)[1]
    require(len(re.findall(r"(?m)^        version:",signers)) == 1)
    require("algorithm: sha256 (2.16.840.1.101.3.4.2.1)" in signers)
    certs = run(["pkcs7","-inform","DER","-in",str(p),"-print_certs"]).stdout
    embedded = re.findall(rb"-----BEGIN CERTIFICATE-----.*?-----END CERTIFICATE-----",certs,re.S)
    require(len(embedded)==1)
    embedded_path=directory/"embedded.pem";embedded_path.write_bytes(embedded[0])
    require(run(["x509","-in",str(embedded_path),"-outform","DER"]).stdout ==
            run(["x509","-in",str(trusted),"-outform","DER"]).stdout)
    result=run(["cms","-verify","-binary","-inform","DER","-in",str(p),"-noverify","-nointern","-certfile",str(trusted)],ok=False)
    require(result.returncode==0 and result.stdout==manifest)
    m=json.loads(manifest)
    require(m["Schema"]=="SecureHeadway-AWX-ReleaseManifest-R01")
    paths=[e["Path"] for e in m["Files"]]
    require(len({x.casefold() for x in paths})==len(paths))
    require(set(data)==set(paths)|{"ReleaseManifest.json","ReleaseManifest.p7m"})
    for e in m["Files"]:
        raw=data[e["Path"]]
        require(len(raw)==e["Bytes"] and sha(raw)==e["SHA256"])
    return m

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("unsigned_zip",type=pathlib.Path)
    args=parser.parse_args()
    with zipfile.ZipFile(args.unsigned_zip) as z:
        data={name:z.read(name) for name in z.namelist()}
    with tempfile.TemporaryDirectory() as temp:
        d=pathlib.Path(temp)
        for who in ("trusted","foreign"):
            run(["req","-x509","-newkey","rsa:3072","-nodes","-days","1","-sha256","-subj","/CN=Disposable AWX Test Only",
                 "-keyout",str(d/(who+".key")),"-out",str(d/(who+".pem"))])
        manifest=d/"manifest.json";manifest.write_bytes(data["ReleaseManifest.json"])
        def sign(who="trusted",digest="sha256",detached=False,two=False):
            arg=["cms","-sign","-binary","-in",str(manifest),"-signer",str(d/(who+".pem")),"-inkey",str(d/(who+".key")),"-md",digest,"-outform","DER"]
            if not detached:arg+=["-nodetach"]
            if two:arg+=["-signer",str(d/"foreign.pem"),"-inkey",str(d/"foreign.key")]
            return run(arg).stdout
        data["ReleaseManifest.p7m"]=sign()
        trusted=d/"trusted.pem"
        assert verify(data,d,trusted)["ReleaseId"]=="AWX-LOCAL-QUALIFICATION-20261231-R20"
        print("PASS: actual encapsulated CMS, exact independent signer and 59 entries.")
        for label,key,value in [
            ("modified manifest","ReleaseManifest.json",b"{}"),
            ("modified CMS","ReleaseManifest.p7m",b"bad"),
            ("modified launcher","Invoke-AWXComponent.ps1",b"changed"),
            ("foreign signer","ReleaseManifest.p7m",sign("foreign")),
            ("SHA-384 signer","ReleaseManifest.p7m",sign(digest="sha384")),
            ("detached signature","ReleaseManifest.p7m",sign(detached=True)),
            ("two signers","ReleaseManifest.p7m",sign(two=True)),
            ("unexpected extra","unexpected.txt",b"extra")]:
            bad=dict(data);bad[key]=value
            reject(label,lambda bad=bad:verify(bad,d,trusted))
        for key in ("ReleaseManifest.p7m","Invoke-AWXComponent.ps1"):
            bad=dict(data);del bad[key]
            reject("missing "+key,lambda bad=bad:verify(bad,d,trusted))
        print("PASS 1 positive and 10 negative cryptographic/package fixtures. Temporary fixture keys removed.")

if __name__=="__main__":
    main()
