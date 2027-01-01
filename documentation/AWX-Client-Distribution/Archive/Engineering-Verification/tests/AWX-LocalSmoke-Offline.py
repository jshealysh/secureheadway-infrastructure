from pathlib import Path
import ast,base64,copy,hashlib,importlib.util,json,re,subprocess,tempfile,yaml
import sys
r=Path(sys.argv[1]).resolve(); d=r/'documentation/AWX-Client-Distribution';s=r/'documentation/installation/installation-runbook-scripts'
dig=lambda p:hashlib.sha256(p.read_bytes()).hexdigest().upper()
manifest=json.loads((d/'AWX-Local-Qualification-Manifest-R01.json').read_text())
inv=json.loads((d/'AWX-Local-Component-Inventory-R02.json').read_text())
launcher=(r/'Invoke-AWXComponent.ps1').read_text()
expected=dict(re.findall(r"^\s*'([^']+)' = '([A-F0-9]{64})'$",launcher,re.M))
assert len(expected)==39 and len(inv['Files'])==40 and len(manifest['Files'])==56
for e in inv['Files']:
 p=r/e['Path'];b=p.read_bytes()
 assert dig(p)==e['SHA256'] and len(b)==e['Bytes'] and hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()==e['GitBlob']
 if e['Path']!='Invoke-AWXComponent.ps1':assert expected[e['Path']]==e['SHA256']
for a,fs in inv['Activities'].items():
 m=re.search(r"^\s*'"+re.escape(a)+r"' = @\((.+)\)$",launcher,re.M)
 assert m and re.findall(r"'([^']+)'",m[1])==fs
for e in manifest['Files']:
 p=r/e['Path'];assert dig(p)==e['SHA256'] and p.stat().st_size==e['Bytes']
for f in [p for p in s.glob('*.sh') if p.name in {Path(e['Path']).name for e in inv['Files']}]:
 subprocess.run(['bash','-n',str(f)],check=True)
for n in ['AWX-008-Guest-R06.sh','AWX-009-Guest-R03.sh']:
 raw=(s/n).read_text(); body=re.search(r"<<'(PY(?:CODE)?)'\n(.*)\n\1\n",raw,re.S)[2];compile(body,n,'exec')
 for node in ast.parse(body).body:
  if isinstance(node,ast.FunctionDef) and node.name in ('smoke_manifest','check_smoke_config','check_smoke_mount','check_smoke_bytes','app_manifest','verify_smoke_manifest','check_cr','recovery_proof'):
   key=node.name
   if n.startswith('AWX-008'):globals().setdefault('functions',{})[key]=ast.dump(node)
   else:assert functions[key]==ast.dump(node),key
for n in ['AWX-011-Guest-R02.py','AWX-Recovery-R02.py']:compile((s/n).read_text(),n,'exec')
def load(p):
 spec=importlib.util.spec_from_file_location('fixture',p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
probe=load(s/'AWX-011-Guest-R02.py');v=probe.load_checks((s/'AWX-009-Guest-R03.sh').read_bytes())
raw=(r/'ansible/playbooks/awx-smoke-test.yml').read_bytes(); assert len(raw)==720 and dig(r/'ansible/playbooks/awx-smoke-test.yml')=='16618F2857B92D3CDBC0603BD4BDD2C6707D055892B0791EA42B3B32063669E5'
m=v['smoke_manifest'](base64.b64encode(raw).decode())
assert m['immutable'] is True and len(m['binaryData'])==1
spec=v['app_manifest']('192.0.2.2')['spec'];vol=yaml.safe_load(spec['extra_volumes']);mount=yaml.safe_load(spec['task_extra_volume_mounts']);assert mount==yaml.safe_load(spec['web_extra_volume_mounts'])
podspec={'volumes':vol,'containers':[{'name':'awx-web','volumeMounts':mount},{'name':'awx-task','volumeMounts':mount}]}
for name in ['awx-web','awx-task']:v['check_smoke_mount'](podspec,name)
def fail(fn):
 try:fn()
 except (RuntimeError,ValueError,KeyError):return
 raise AssertionError('Unexpected pass')
bad=copy.deepcopy(podspec);bad['containers'][0]['volumeMounts'][0]['readOnly']=False;fail(lambda:v['check_smoke_mount'](bad,'awx-web'))
bad=copy.deepcopy(podspec);bad['volumes'][0]['configMap']['name']='wrong';fail(lambda:v['check_smoke_mount'](bad,'awx-task'))
fail(lambda:v['smoke_manifest'](base64.b64encode(raw+b'x').decode()))
uid='12345678-1234-1234-1234-123456789012';live=copy.deepcopy(m);live['metadata']['uid']=uid
v['kubejson']=lambda *a:live
assert v['check_smoke_config'](uid)==uid
fail(lambda:v['check_smoke_config']('00000000-0000-0000-0000-000000000000'))
live['immutable']=False;fail(lambda:v['check_smoke_config'](uid));live['immutable']=True
# Execute the exact embedded file-inspection code against a temporary local fixture only.
with tempfile.TemporaryDirectory() as td:
 rr=Path(td)/'project';f=rr/'ansible/playbooks/awx-smoke-test.yml';f.parent.mkdir(parents=True);f.write_bytes(raw);f.chmod(0o444)
 def execfixture(*args):
  return subprocess.check_output(['python','-I','-c',args[-2],str(rr)],text=True,stderr=subprocess.DEVNULL)
 v['kube']=execfixture
 assert v['check_smoke_bytes']('fixture','awx-task')==v['SMOKE_SHA']
 f.chmod(0o644)
 try:v['check_smoke_bytes']('fixture','awx-task')
 except subprocess.CalledProcessError:pass
 else:raise AssertionError('writable passed')
 f.chmod(0o444);(rr/'unexpected').write_text('extra')
 try:v['check_smoke_bytes']('fixture','awx-task')
 except subprocess.CalledProcessError:pass
 else:raise AssertionError('extra passed')
# Restore utility uses same manifest bytes and UID check using private-root stand-ins.
rec=load(s/'AWX-Recovery-R02.py')
with tempfile.TemporaryDirectory() as td:
 rec.APPBASE=Path(td); p=rec.APPBASE/'vm';p.mkdir();mf=p/'smoke.json';mf.write_text(json.dumps(m))
 rec.trusted_file=lambda p,*a:p;rec.obj=lambda *a:live
 e={'smoke_sha256':v['SMOKE_SHA'],'smoke_manifest_sha256':rec.sha(mf)}
 assert rec.smoke_manifest('vm',e)==m and rec.smoke_live('vm',e,uid)==uid
 fail(lambda:rec.smoke_live('vm',e,'00000000-0000-0000-0000-000000000000'))
print('PASS: 40 exact components; 26 activity mappings; 56 manifest files; selected shell/Python syntax; identical live-check definitions; local manifest, mount, byte, tamper, UID, and recovery-source fixtures.')
