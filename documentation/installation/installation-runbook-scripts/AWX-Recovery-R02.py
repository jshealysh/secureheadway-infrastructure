#!/usr/bin/env python3
"""Native Operator backup/restore for the single AWX installation.
Candidate R02: native qualification required. No secret values appear in output.
Run only as root on an explicitly authorized, verified local Ubuntu guest.
"""
import argparse, base64, datetime, hashlib, json, os, pathlib, re, resource, shutil, stat, subprocess, sys, tarfile, tempfile, time

BASE = pathlib.Path("/var/lib/secureheadway-awx-recovery")
APPBASE = pathlib.Path("/var/lib/secureheadway-awx-008")
PG = "quay.io/sclorg/postgresql-15-c9s:latest@sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4"
PG_IDS = {"sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4","sha256:3d129c5da5d9b17489beb2bbfd069916404c143370a3509f8fa2f0586a78a0b0","sha256:60d26c871acef3980287384c0d0dbd8cdddcbbac367ff40f88c15553cc387599"}
FILES = ("tower.db","awx_object","secrets.yml")
K = ["/usr/local/bin/k3s","kubectl","--kubeconfig","/etc/rancher/k3s/k3s.yaml","--server=https://127.0.0.1:6443","--request-timeout=30s","-n","awx"]
UUID = r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}"
HEX = r"[0-9a-f]{64}"
CLAIM = "secureheadway-awx-recovery-stage"
RESTORE = "secureheadway-awx-restore"
HELPER = "secureheadway-awx-recovery-transfer"
FLOOR = 15 * 2**30
SMOKE_SHA = "16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5"
SMOKE_NAME = "secureheadway-awx-smoke-16618f2857b9"

def need(ok, msg):
    if not ok: raise RuntimeError(msg)

def sha(p):
    with open(p,"rb") as f:
        return hashlib.file_digest(f,"sha256").hexdigest()

def private_dir(p, create=False):
    for x in reversed([p,*p.parents]):
        if create and x == p and not x.exists(): x.mkdir(mode=0o700)
        s=x.lstat()
        need(stat.S_ISDIR(s.st_mode) and s.st_uid==0 and not s.st_mode & 0o022,"Unsafe directory")
    need(not p.stat().st_mode & 0o077,"Recovery directory must be private")

def trusted_file(p,private=False):
    need(p.is_absolute() and p.resolve()==p,"File path must be absolute and canonical")
    for x in p.parents:
        st=x.lstat();need(stat.S_ISDIR(st.st_mode) and st.st_uid==0 and not st.st_mode & 0o022,"Unsafe file ancestor")
    s=p.lstat()
    need(stat.S_ISREG(s.st_mode) and s.st_uid==0 and not s.st_mode & (0o077 if private else 0o022),"Unsafe file")
    return p

def command(args, data=None, timeout=60, output=None):
    p=subprocess.run(args,input=data,stdout=output if output is not None else subprocess.PIPE,
                     stderr=subprocess.DEVNULL,timeout=timeout,check=False)
    need(p.returncode==0,"Native operation failed; preserve evidence and inspect privately")
    return p.stdout

def k(*args, data=None, timeout=60, output=None):
    return command([*K,*args], data, timeout, output)

def obj(*args):
    return json.loads(k(*args,"-o","json"))

def create(manifest):
    raw=json.dumps(manifest).encode()
    k("create","--dry-run=server","--validate=strict","-f","-",data=raw)
    k("create","--validate=strict","-f","-",data=raw)

def poll(fn, seconds=1200):
    deadline=time.monotonic()+seconds
    while time.monotonic()<deadline:
        result=fn()
        if result is not None:return result
        time.sleep(2)
    raise RuntimeError("Timed out; do not retry mutation")

def unique_names(kind, expected):
    need({o["metadata"]["name"] for o in obj("get",kind)["items"]}==set(expected),"Unexpected "+kind+" inventory")

def identity(vmid, phase):
    need(os.geteuid()==0 and re.fullmatch(UUID,vmid),"Invalid root/VM identity")
    need(command(["systemd-detect-virt"]).strip()==b"microsoft","Expected Hyper-V")
    need(command(["uname","-m"]).strip()==b"x86_64","Expected amd64")
    need('VERSION_ID="24.04"' in pathlib.Path("/etc/os-release").read_text(),"Expected Ubuntu 24.04")
    need(sha(trusted_file(pathlib.Path(K[0])))=="ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107","K3s binary identity differs")
    trusted_file(pathlib.Path(K[3]),True)
    path=APPBASE/vmid/"evidence.json"
    e=json.loads(trusted_file(path).read_text())
    need(e["vmid"]==vmid and e["stage"]==phase and e["status"]=="PASS" and e["machine"]==pathlib.Path("/etc/machine-id").read_text().strip(),"Installation evidence mismatch")
    need(not (path.parent/"pending.json").exists(),"Pending application mutation")
    nodes=obj("get","nodes")["items"]
    need(len(nodes)==1 and nodes[0]["metadata"]["uid"]==e["node_uid"],"Node differs")
    need(obj("get","pv","awx-postgresql-pv")["metadata"]["uid"]==e["pv_uid"],"Dedicated PV differs")
    op=obj("get","deployment","awx-operator-controller-manager")
    need(op["status"].get("readyReplicas")==1 and e["operator_version"]=="2.19.1","Operator not ready")
    return e

def smoke_manifest(vmid,e):
    p=trusted_file(APPBASE/vmid/"smoke.json")
    need(e["smoke_sha256"]==SMOKE_SHA and sha(p)==e["smoke_manifest_sha256"],"Reviewed smoke manifest differs")
    m=json.loads(p.read_text());encoded=m["binaryData"]["awx-smoke-test.yml"];raw=base64.b64decode(encoded,validate=True)
    need(len(raw)==720 and hashlib.sha256(raw).hexdigest()==SMOKE_SHA and base64.b64encode(raw).decode()==encoded,"Local smoke bytes differ")
    need(m=={"apiVersion":"v1","kind":"ConfigMap","metadata":{"name":SMOKE_NAME,"namespace":"awx"},"immutable":True,"binaryData":{"awx-smoke-test.yml":encoded}},"Unexpected smoke manifest")
    return m

def smoke_live(vmid,e,uid=None):
    m=smoke_manifest(vmid,e);live=obj("get","configmap",SMOKE_NAME)
    need(all(live.get(k)==v for k,v in m.items() if k!="metadata") and all(live["metadata"].get(k)==v for k,v in m["metadata"].items()) and not live.get("data"),"Live smoke source differs")
    actual=live["metadata"]["uid"]
    need(re.fullmatch(UUID,actual) and (uid is None or uid==actual),"Smoke ConfigMap UID differs")
    return actual

def confirm(prompt, expected):
    with open("/dev/tty","r+") as tty:
        tty.write(prompt+"\nType "+expected+": ");tty.flush()
        need(tty.readline().strip()==expected,"Authorization not provided")

def capacity(n):
    need(n>0 and shutil.disk_usage("/").free >= FLOOR+n,"Insufficient measured root storage headroom")
    need(obj("get","storageclass","local-path")["provisioner"]=="rancher.io/local-path","Unexpected staging provisioner")
    config=json.loads(obj("get","configmap","local-path-config","-n","kube-system")["data"]["config.json"])
    paths=config["nodePathMap"]
    need(len(paths)==1 and paths[0]["node"]=="DEFAULT_PATH_FOR_NON_LISTED_NODES" and paths[0]["paths"]==["/var/lib/rancher/k3s/storage"],"Unexpected local-path storage configuration; review")
    root=pathlib.Path("/var/lib/rancher/k3s/storage")
    # K3s may create this on first use; verify its existing ancestor now.
    anchor=root if root.exists() else root.parent
    need(anchor.resolve()==anchor and anchor.stat().st_dev==pathlib.Path("/").stat().st_dev,"Staging location not on measured root filesystem")

def claim(n):
    capacity(n)
    create({"apiVersion":"v1","kind":"PersistentVolumeClaim","metadata":{"name":CLAIM,"namespace":"awx"},
            "spec":{"storageClassName":"local-path","accessModes":["ReadWriteOnce"],"resources":{"requests":{"storage":str((n+2**30-1)//2**30)+"Gi"}}}})

def helper(readonly):
    create({"apiVersion":"v1","kind":"Pod","metadata":{"name":HELPER,"namespace":"awx"},
            "spec":{"restartPolicy":"Never","automountServiceAccountToken":False,
                    "containers":[{"name":"transfer","image":PG,"imagePullPolicy":"IfNotPresent","command":["sleep","infinity"],
                    "securityContext":{"allowPrivilegeEscalation":False,"capabilities":{"drop":["ALL"]}},
                    "volumeMounts":[{"name":"payload","mountPath":"/backups","readOnly":readonly}]}],
                    "volumes":[{"name":"payload","persistentVolumeClaim":{"claimName":CLAIM,"readOnly":readonly}}]}})
    def ready():
        p=obj("get","pod",HELPER)
        if p["status"]["phase"]=="Failed":raise RuntimeError("Transfer pod failed")
        if all(c.get("ready") for c in p["status"].get("containerStatuses",[])) and p["status"].get("containerStatuses"):
            image_proof(p);return p
    poll(ready)
    staging_claim()
    
def staging_claim():
    c=obj("get","pvc",CLAIM)
    need(c["status"]["phase"]=="Bound" and c["spec"]["volumeName"]!="awx-postgresql-pv" and c["spec"]["storageClassName"]=="local-path","Staging claim not independently bound")
    pv=obj("get","pv",c["spec"]["volumeName"])
    need(pv["spec"]["claimRef"]["uid"]==c["metadata"]["uid"],"Staging claim/PV mismatch")
    path=pathlib.Path((pv["spec"].get("hostPath") or pv["spec"].get("local") or {})["path"])
    need(path.resolve()==path and path.is_relative_to("/var/lib/rancher/k3s/storage") and path.stat().st_dev==pathlib.Path("/").stat().st_dev,"Unexpected staging volume path")
    return c

def image_proof(p):
    spec=p["spec"];need(len(spec["containers"])==1 and spec["containers"][0]["image"]==PG and not any(spec.get(n) for n in ["hostNetwork","hostPID","hostIPC"]),"Unexpected recovery image or host access")
    st=p["status"].get("containerStatuses",[])
    need(len(st)==1 and st[0].get("ready"),"Management image not ready")
    digest=st[0]["imageID"].split("://")[-1].rsplit("@",1)[-1]
    need(digest in PG_IDS,"Unapproved management runtime digest")
    return digest

def execpod(*args,data=None,output=None,timeout=1200):
    return k("exec","-i",HELPER,"-c","transfer","--",*args,data=data,output=output,timeout=timeout)

def watch_resource(kind,name,field):
    observed=set()
    def probe():
        r=obj("get",kind,name)
        for p in obj("get","pods")["items"]:
            if p["metadata"]["name"]==name+"-db-management" and p.get("status",{}).get("containerStatuses") and p["status"]["containerStatuses"][0].get("ready"):
                staging_claim();observed.add(image_proof(p))
        s=r.get("status",{})
        need(not any(c.get("type")=="Failure" and c.get("status")=="True" for c in s.get("conditions",[])),"Operator recovery failure")
        if s.get(field):
            need(len(observed)==1,"Actual management image not observed; review required")
            return r,next(iter(observed))
    return poll(probe,3600)

def gpg(mode, src, dst, maximum):
    gpg_bin=trusted_file(pathlib.Path("/usr/bin/gpg"))
    need(command(["/usr/bin/dpkg-query","-W","-f=${db:Status-Abbrev}","gpg"]).strip()==b"ii","Approved Ubuntu GnuPG package unavailable; stop")
    # Customer separately validates approved signed package provenance; no install or upgrade.
    need(not dst.exists(),"Refuse overwrite")
    env=dict(os.environ)
    with open("/dev/tty","rb") as t:env["GPG_TTY"]=os.ttyname(t.fileno())
    args=[str(gpg_bin),"--no-options","--no-auto-key-retrieve","--output",str(dst)]
    args += ["--symmetric","--cipher-algo","AES256"] if mode=="encrypt" else ["--decrypt"]
    def limit():resource.setrlimit(resource.RLIMIT_FSIZE,(maximum,maximum))
    with open("/dev/tty","rb") as tty:
        p=subprocess.run([*args,str(src)],stdin=tty,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,env=env,preexec_fn=limit,timeout=1800)
    need(p.returncode==0 and dst.is_file() and dst.stat().st_size>0,"GnuPG failed")
    os.chmod(dst,0o600)

def digest_record(path):
    return {"bytes":path.stat().st_size,"sha256":sha(path)}

def validate_tar(archive, out, maximal):
    # Never extract arbitrary paths, symlinks, devices, links or duplicates.
    allowed=set(FILES)|{"manifest.json"}
    with tarfile.open(archive,"r:") as t:
        seen=set();total=0
        for m in t:
            need(m.name in allowed and m.name not in seen and m.type in (tarfile.REGTYPE,tarfile.AREGTYPE) and not m.sparse and m.size>0,"Unexpected backup archive member")
            seen.add(m.name);total+=m.size;need(total<=maximal,"Archive exceeds authorized capacity")
            with t.extractfile(m) as src, (out/m.name).open("xb") as dst:shutil.copyfileobj(src,dst)
        need(seen==allowed,"Incomplete backup archive")
    need((out/"manifest.json").stat().st_size<=2**20,"Oversized manifest")
    manifest=json.loads((out/"manifest.json").read_text())
    need(manifest.get("schema")=="SH-AWX-RECOVERY-R02" and manifest.get("smoke_sha256")==SMOKE_SHA and manifest.get("awx")=="24.6.1" and manifest.get("operator")=="2.19.1" and manifest.get("postgres") == PG,"Incompatible backup")
    need(set(manifest["files"])==set(FILES) and all(digest_record(out/name)==manifest["files"][name] for name in FILES),"Backup integrity differs")
    with (out/"tower.db").open("rb") as f:need(f.read(5)==b"PGDMP","Not a PostgreSQL custom dump")
    return manifest

def payload_spec(folder):
    import yaml  # already used by the authoritative operator installer
    need(all((folder/n).stat().st_size<=16*2**20 for n in ("awx_object","secrets.yml")),"Oversized configuration payload")
    s=yaml.safe_load((folder/"awx_object").read_text())
    need(s["previous_deployment_name"]=="awx" and isinstance(s["spec"],dict),"Unexpected backed-up AWX spec")
    secrets=yaml.safe_load((folder/"secrets.yml").read_text())["secrets"]
    pg=secrets["postgresConfigurationSecret"]["data"]
    need(base64.b64decode(pg["type"],validate=True)==b"managed" and base64.b64decode(pg["host"],validate=True)==b"awx-postgres-15","External or wrong database")
    key=secrets["secretKeySecret"]
    need(key["name"]==s["spec"]["secret_key_secret"] and len(base64.b64decode(key["data"]["secret_key"],validate=True))>=32,"Missing AWX encryption secret")
    return s["spec"],key

def private_json(path, value):
    with path.open("x") as f:json.dump(value,f,sort_keys=True);f.write("\n")
    os.chmod(path,0o600)

def public_json(path,value):
    private_json(path,value);os.chmod(path,0o644)

def scope(vmid):
    private_dir(BASE,True)
    p=BASE/vmid;private_dir(p,True)
    return p

def database_snapshot():
    # Read-only sampled application records, no secret fields or password hashes published.
    sql="""SELECT json_build_object(
      'size',pg_database_size(current_database()),
      'active',(SELECT count(*) FROM main_unifiedjob WHERE status IN ('new','pending','waiting','running')),
      'admins',(SELECT json_agg(json_build_array(id,date_joined::text) ORDER BY id) FROM auth_user WHERE is_superuser AND is_active),
      'migrations',(SELECT json_agg(json_build_array(id,app,name,applied::text) ORDER BY id) FROM django_migrations),
      'users',(SELECT json_agg(id ORDER BY id) FROM auth_user),
      'organizations',(SELECT json_agg(id ORDER BY id) FROM main_organization),
      'inventories',(SELECT json_agg(id ORDER BY id) FROM main_inventory),
      'credentials',(SELECT json_agg(id ORDER BY id) FROM main_credential),
      'templates',(SELECT json_agg(id ORDER BY id) FROM main_unifiedjobtemplate))"""
    raw=k("exec","awx-postgres-15-0","-c","postgres","--","sh","-c",
        'export PGCONNECT_TIMEOUT=5 PGOPTIONS="-c default_transaction_read_only=on -c statement_timeout=15000 -c timezone=UTC"; export PGPASSWORD="$POSTGRESQL_PASSWORD"; exec psql -X -w -h 127.0.0.1 -U "$POSTGRESQL_USER" -d "$POSTGRESQL_DATABASE" -qAt -v ON_ERROR_STOP=1 -c "$1"',"check",sql)
    data=json.loads(raw)
    need(data["active"]==0 and data["admins"] and data["migrations"],"Active jobs or sampled source data unavailable")
    size=int(data.pop("size"));data.pop("active")
    return size,hashlib.sha256(json.dumps(data,sort_keys=True,separators=(",",":")).encode()).hexdigest()

def select_backup_stage():
    global CLAIM,HELPER
    CLAIM="secureheadway-awx-backup-stage";HELPER="secureheadway-awx-backup-transfer"

def backup(vmid):
    select_backup_stage()
    e=identity(vmid,"verify")
    restart=json.loads(trusted_file(pathlib.Path("/var/lib/secureheadway-awx-009")/vmid/"verify.json").read_text())
    need(restart["status"]=="PASS" and restart["stage"]=="verify" and restart["vmid"]==vmid and restart["app_token"]==e["token"] and restart["app_attempt"]==e["attempt"] and restart["awx_uid"]==e["awx_uid"],"Matching AWX-009 verification required")
    need(restart["smoke_source"]==e["smoke_source"] and e["smoke_source"]["sha256"]==SMOKE_SHA and smoke_live(vmid,e,e["smoke_config_uid"])==e["smoke_source"]["configmap_uid"],"Source smoke evidence differs")
    app=obj("get","awx","awx");need(app["metadata"]["uid"]==e["awx_uid"] and app["status"]["version"]=="24.6.1","Source AWX differs")
    need(obj("get","pvc","postgres-15-awx-postgres-15-0")["metadata"]["uid"]==e["claim_uid"],"Source database claim differs")
    expected_claims=["postgres-15-awx-postgres-15-0"]
    if e.get("recovery"):
        rr=obj("get","awxrestore",RESTORE)
        rc=obj("get","pvc","secureheadway-awx-recovery-stage")
        need(rr["metadata"]["uid"]==e["recovery"]["restore_uid"] and rr["status"]["restoreComplete"] is True and rc["metadata"]["uid"]==e["recovery"]["staging_claim_uid"],"Recovered source staging evidence differs")
        expected_claims.append("secureheadway-awx-recovery-stage")
    unique_names("pvc",expected_claims);unique_names("awxbackups",[]);unique_names("awxrestores",[RESTORE] if e.get("recovery") else [])
    need(HELPER not in {x["metadata"]["name"] for x in obj("get","pods")["items"]},"Unexpected existing backup transfer pod")
    size,snapshot=database_snapshot()
    # conservative estimate only; actual local-path volume has no enforced quota
    budget=4*size+2**30;capacity(budget)
    confirm("Confirm AWX-009/010 passed, schedules/integrations paused, source idle and backup destination/key ready.","BACKUP "+vmid)
    p=scope(vmid);name="sh-awx-backup-"+datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d%H%M%S");work=p/name;work.mkdir(mode=0o700)
    started=datetime.datetime.now(datetime.timezone.utc).isoformat()
    claim(budget)
    create({"apiVersion":"awx.ansible.com/v1beta1","kind":"AWXBackup","metadata":{"name":name,"namespace":"awx"},
      "spec":{"deployment_name":"awx","backup_pvc":CLAIM,"postgres_image":PG.split(":latest")[0],"postgres_image_version":PG.split(":",1)[1],"image_pull_policy":"IfNotPresent","no_log":True,"clean_backup_on_delete":False,"pg_dump_suffix":""}})
    r,image=watch_resource("awxbackup",name,"backupDirectory")
    d=r["status"]["backupDirectory"];need(r["status"]["backupClaim"]==CLAIM and re.fullmatch(r"/backups/tower-openshift-backup-\d{4}-\d{2}-\d{2}-\d{6}",d),"Unexpected native backup directory")
    helper(True)
    for n in FILES:
        f=d+"/"+n;execpod("test","-f",f);execpod("test","!","-L",f)
        size=int(execpod("stat","-c","%s",f));capacity(size)
        with (work/n).open("xb") as out:execpod("cat",f,output=out)
        need((work/n).stat().st_size==size,"Incomplete file transfer")
    execpod("pg_restore","--list",d+"/tower.db")
    spec,key=payload_spec(work)
    # compare actual key without printing it
    live=obj("get","secret",key["name"]);need(live["data"]["secret_key"]==key["data"]["secret_key"],"Backup key differs")
    need(database_snapshot()[1]==snapshot,"Sampled source records changed during backup")
    confirm("Confirm source remained quiesced throughout backup capture.","SOURCE IDLE")
    manifest={"schema":"SH-AWX-RECOVERY-R02","smoke_sha256":SMOKE_SHA,"awx":"24.6.1","operator":"2.19.1","postgres":PG,
              "source":{k:e[k] for k in ("vmid","machine","root_uuid","fs_uuid","node_uid","pv_uid","awx_uid","claim_uid","ip")},"sampled_database_sha256":snapshot,"snapshot_window_start":started,"created":datetime.datetime.now(datetime.timezone.utc).isoformat(),"files":{n:digest_record(work/n) for n in FILES}}
    private_json(work/"manifest.json",manifest)
    archive=work/"payload.tar";size=sum((work/n).stat().st_size for n in (*FILES,"manifest.json"));capacity(3*size+2**20)
    with tarfile.open(archive,"x:") as t:
        for n in (*FILES,"manifest.json"):t.add(work/n,arcname=n,recursive=False)
    enc=work/"backup.tar.gpg";gpg("encrypt",archive,enc,archive.stat().st_size+2**20)
    verify=work/"verify.tar";gpg("decrypt",enc,verify,archive.stat().st_size)
    need(sha(verify)==sha(archive),"Encrypted round-trip differs")
    private_json(work/"export-receipt.json",{"archive_sha256":sha(enc),"backup_uid":r["metadata"]["uid"],"backup_name":name,"claim_uid":staging_claim()["metadata"]["uid"],"helper_uid":obj("get","pod",HELPER)["metadata"]["uid"],"snapshot_window_start":started})
    # Remove transient plaintext local copies only after verified encrypted round-trip:
    # native PVC remains, and the encrypted original stays private. Not physical secure erasure.
    for n in (*FILES,"manifest.json","payload.tar","verify.tar"):(work/n).unlink()
    print("Encrypted archive created:",enc,"SHA256:",sha(enc),flush=True)
    print("Transfer to independently encrypted/protected customer storage, verify ciphertext SHA256 and key retrieval. Do not delete staging, plaintext files or backup until verified external copy and separate cleanup authorization. Not yet recovery PASS.",flush=True)

def restore(vmid, archive, expected):
    e=identity(vmid,"prepare")
    need(e.get("recovery_archive")==expected and re.fullmatch(HEX,expected) and sha(trusted_file(archive,True))==expected,"Backup digest/evidence mismatch")
    smoke=smoke_manifest(vmid,e)
    need(not k("get","configmap",SMOKE_NAME,"--ignore-not-found","-o","name").strip(),"Existing smoke ConfigMap; stop")
    unique_names("awxs",[]);unique_names("awxbackups",[]);unique_names("awxrestores",[]);unique_names("pvc",[])
    unique_names("deployments",["awx-operator-controller-manager"])
    for kind in ("statefulsets","daemonsets","jobs","cronjobs","ingresses"):unique_names(kind,[])
    need(not obj("get","pvc","-A")["items"],"Unexpected cluster PVC before restore")
    need(obj("get","pv","awx-postgresql-pv")["status"]["phase"]=="Available","Database PV not empty/available")
    need(not any(pathlib.Path("/var/lib/awx-postgresql/data").iterdir()),"Database directory not empty")
    p=scope(vmid);record=p/"restore.json";need(not record.exists(),"Existing restore record; review")
    confirm("Confirm distinct recovery VM and independent network isolation (no source or managed systems), and authorized backup/key provenance.","RESTORE "+vmid)
    work=p/"import";work.mkdir(mode=0o700)
    maxplain=shutil.disk_usage("/").free-FLOOR;need(maxplain>0,"Insufficient space")
    plain=work/"payload.tar";gpg("decrypt",archive,plain,maxplain)
    capacity(2*plain.stat().st_size+2**20)
    manifest=validate_tar(plain,work,shutil.disk_usage("/").free-FLOOR)
    src=manifest["source"];need(all(src[k]!=e[k] for k in ("vmid","machine","root_uuid","fs_uuid","node_uid","pv_uid","ip")),"Source and recovery target must be distinct")
    spec,key=payload_spec(work)
    import yaml
    backup_secrets=yaml.safe_load((work/"secrets.yml").read_text())["secrets"]
    live_names=set(k("get","secret","-o","name").decode().splitlines())
    need(all("secret/"+item["name"] not in live_names for item in backup_secrets.values()),"Restore secret name collision")
    desired=json.loads(trusted_file(APPBASE/vmid/"awx.json").read_text());need(sha(APPBASE/vmid/"awx.json")==e["manifest_sha256"],"Reviewed target manifest differs")
    # Exact API-defaulted spec for this source, plus only the four generated secret refs.
    source=json.loads(json.dumps(desired));source["spec"]["extra_settings"]=[dict(x,value=repr(["https://"+src["ip"]])) if x["setting"]=="CSRF_TRUSTED_ORIGINS" else x for x in source["spec"]["extra_settings"]]
    defaulted=json.loads(k("create","--dry-run=server","--validate=strict","-f","-","-o","json",data=json.dumps(source).encode()))["spec"]
    for field in ("secret_key_secret","admin_password_secret","broadcast_websocket_secret","postgres_configuration_secret"):
        name=spec.get(field);need(isinstance(name,str) and re.fullmatch(r"awx-[a-z0-9-]+",name),"Unexpected backed-up secret reference")
        defaulted[field]=name
    need(spec==defaulted,"Backed-up spec differs from approved installation/defaulted configuration; review privately")
    size=sum((work/n).stat().st_size for n in FILES);claim(size+2**20);helper(False)
    d="/backups/recovery";execpod("mkdir",d)
    for n in FILES:
        with (work/n).open("rb") as f:
            proc=subprocess.run([*K,"exec","-i",HELPER,"-c","transfer","--","sh","-c",'umask 077; cat > "$1"',"transfer",d+"/"+n],stdin=f,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=1200)
        need(proc.returncode==0,"Import failed")
        need(execpod("sha256sum",d+"/"+n).decode().split()[0]==manifest["files"][n]["sha256"],"Staged file hash differs")
    execpod("pg_restore","--list",d+"/tower.db")
    # Only the named transient transfer pod; leave staging PVC/restore CR intact.
    k("delete","pod",HELPER,"--wait=true","--timeout=120s")
    # Restore the authenticated local file before native restore creates AWX.
    create(smoke)
    smoke_uid=smoke_live(vmid,e)
    create({"apiVersion":"awx.ansible.com/v1beta1","kind":"AWXRestore","metadata":{"name":RESTORE,"namespace":"awx"},
      "spec":{"deployment_name":"awx","backup_source":"PVC","backup_pvc":CLAIM,"backup_dir":d,"postgres_image":PG.split(":latest")[0],"postgres_image_version":PG.split(":",1)[1],"image_pull_policy":"IfNotPresent","force_drop_db":False,"no_log":True,"spec_overrides":desired["spec"]}})
    r,image=watch_resource("awxrestore",RESTORE,"restoreComplete");need(r["status"]["restoreComplete"] is True,"Restore incomplete")
    app=obj("get","awx","awx");live=obj("get","secret",key["name"])
    need(live["data"]["secret_key"]==key["data"]["secret_key"],"Restored encryption key differs")
    need(re.fullmatch(HEX,manifest["sampled_database_sha256"]) and database_snapshot()[1]==manifest["sampled_database_sha256"],"Restored sampled application data differs")
    c=staging_claim()
    # Root-owned result contains no keys, raw database or secret values.
    private_json(record,{"smoke_sha256":SMOKE_SHA,"smoke_config_uid":smoke_live(vmid,e,smoke_uid),"status":"RESTORED_PENDING_VERIFICATION","vmid":vmid,"archive_sha256":expected,"source_vmid":src["vmid"],"awx_uid":app["metadata"]["uid"],"restore_uid":r["metadata"]["uid"],"staging_claim_uid":c["metadata"]["uid"],"management_image":image,"key_match":True,"sampled_data_match":True,"key_name":key["name"],"key_sha256":hashlib.sha256(base64.b64decode(key["data"]["secret_key"],validate=True)).hexdigest()})
    # The staged PVC and external encrypted source remain; discard only verified imported private local copies.
    for n in (*FILES,"manifest.json","payload.tar"):(work/n).unlink()
    print("Native restore completed; run AWX-008 step 4 recovery verification. No final recovery PASS.")

def finalize_backup(vmid, receipt, expected):
    select_backup_stage()
    identity(vmid,"verify")
    need(re.fullmatch(HEX,expected),"Expected independently verified ciphertext SHA required")
    rec=json.loads(trusted_file(receipt,True).read_text())
    need(receipt.is_relative_to(BASE/vmid) and receipt.name=="export-receipt.json" and rec["archive_sha256"]==expected
         and sha(trusted_file(receipt.parent/"backup.tar.gpg",True))==expected,"Export receipt or retained ciphertext differs")
    name=rec["backup_name"];need(re.fullmatch(r"sh-awx-backup-[0-9]{14}",name),"Unexpected backup resource")
    def verify():
        r=obj("get","awxbackup",name)
        need(r["metadata"]["uid"]==rec["backup_uid"] and r["status"]["backupClaim"]==CLAIM and r["spec"].get("clean_backup_on_delete",False) is False,"Backup resource differs")
        need(staging_claim()["metadata"]["uid"]==rec["claim_uid"] and obj("get","pod",HELPER)["metadata"]["uid"]==rec["helper_uid"],"Staging identities differ")
    verify()
    confirm("Confirm an independent protected copy of this exact ciphertext has been retrieved, hash checked and decrypted with independently available key. Only transient staging objects will be removed; retained encrypted archive stays.","FINALIZE "+vmid)
    verify()
    k("delete","pod",HELPER,"--wait=true","--timeout=120s")
    need(obj("get","awxbackup",name)["metadata"]["uid"]==rec["backup_uid"],"Backup resource changed")
    k("delete","awxbackup",name,"--wait=true","--timeout=120s")
    need(staging_claim()["metadata"]["uid"]==rec["claim_uid"],"Staging claim changed")
    k("delete","pvc",CLAIM,"--wait=true","--timeout=120s")
    print("Staging cleanup completed; encrypted archive retained. No physical secure-erasure claim.")

def main():
    os.umask(0o077)
    p=argparse.ArgumentParser();p.add_argument("operation",choices=["backup","restore","finalize-backup"]);p.add_argument("--vmid",required=True);p.add_argument("--archive",type=pathlib.Path);p.add_argument("--sha256")
    a=p.parse_args()
    if a.operation=="backup":need(a.archive is None and a.sha256 is None,"Wrong arguments");backup(a.vmid)
    elif a.operation=="restore":need(a.archive is not None and a.sha256 is not None,"Archive and expected hash required");restore(a.vmid,a.archive,a.sha256)
    else:need(a.archive is not None and a.sha256 is not None,"Receipt and expected independent ciphertext hash required");finalize_backup(a.vmid,a.archive,a.sha256)
if __name__=="__main__":
    try:main()
    except Exception as exc:
        print("Recovery stopped; preserve source and inspect private evidence. "+(str(exc) if isinstance(exc,RuntimeError) else type(exc).__name__),file=sys.stderr);sys.exit(1)
