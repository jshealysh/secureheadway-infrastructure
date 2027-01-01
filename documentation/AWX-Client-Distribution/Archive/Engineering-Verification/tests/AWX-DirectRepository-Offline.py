"""Offline closure, exact Git checkout and fail-closed reconciliation-model tests.
Does not execute PowerShell, installation scripts, or infrastructure operations.
Run: python AWX-DirectRepository-Offline.py <candidate-root> <previous-source-root>
"""
from pathlib import Path
import hashlib, json, re, shutil, subprocess, sys, tempfile

r, old = (Path(x).resolve() for x in sys.argv[1:3])
engineering = 'documentation/AWX-Client-Distribution'
manifest = json.loads((r/'ReleaseManifest.json').read_bytes())
inventory = json.loads((r/engineering/'AWX-Local-Component-Inventory-R03.json').read_bytes())
prior = json.loads((old/engineering/'AWX-Local-Component-Inventory-R02.json').read_bytes())
sha = lambda b: hashlib.sha256(b).hexdigest().upper()
blob = lambda b: hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
entries = {e['Path']:e for e in manifest['Files']}
assert len(entries)==len(manifest['Files'])==56
assert len(inventory['Files'])==40
assert inventory['Activities']==prior['Activities'] and len(inventory['Activities'])==26
assert inventory['Files'][1:]==prior['Files'][1:]
assert entries.keys() >= {e['Path'] for e in inventory['Files']}
for p, e in entries.items():
    raw=(r/p).read_bytes()
    assert len(raw)==e['Bytes'] and sha(raw)==e['SHA256'] and b'\r' not in raw, p
for e in inventory['Files']:
    p=e['Path'];raw=(r/p).read_bytes()
    assert sha(raw)==e['SHA256'] and len(raw)==e['Bytes'] and blob(raw)==e['GitBlob']
    if p!='Invoke-AWXComponent.ps1': assert raw==(old/p).read_bytes(),p
launcher=(r/'Invoke-AWXComponent.ps1').read_text()
pins=dict(re.findall(r"^\s*'([^']+)' = '([0-9A-F]{64})'$", launcher,re.M))
assert len(pins)==39
for e in inventory['Files']:
    if e['Path']!='Invoke-AWXComponent.ps1': assert pins[e['Path']]==e['SHA256']
for a,paths in inventory['Activities'].items():
    m=re.search(r"^\s*'"+re.escape(a)+r"' = @\((.+)\)$",launcher,re.M)
    assert m and re.findall(r"'([^']+)'",m[1])==paths
assert launcher.count("Resolve-LocalFile 'ReleaseManifest.json'")==1
assert 'Manifest authentication digest mismatch' in launcher
write=launcher.index('$stream.Write($repair.Bytes')
assert launcher.index('Required component absent:')<write
assert launcher.index('Not an exact line-ending-only difference:')<write
assert launcher.index("if ($verified['Invoke-AWXComponent.ps1'] -ne $PSCommandPath)")<write
assert launcher.index("$status = 'RECONCILIATION PASS - NO INSTALLATION EXECUTION'")<launcher.index('& $verified[$selected[0]] @arguments')
assert 'return\n    }\n    $selected' in launcher
assert 'Assert-Hash $manifestPath $ManifestSHA256' in launcher
assert 'FileShare]::None' in launcher
# Verify real Git checkout behavior with both autocrlf forms, plus pre-existing checkout.
def git(cwd,*args):
    return subprocess.check_output(['git','-C',str(cwd),*args],stderr=subprocess.STDOUT,text=True).strip()
def populate(dest, source, paths):
    for p in paths:
        t=dest/p;t.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source/p,t)
def verify(root):
    assert sha((root/'ReleaseManifest.json').read_bytes())==sha((r/'ReleaseManifest.json').read_bytes())
    for p,e in entries.items():
        b=(root/p).read_bytes();assert sha(b)==e['SHA256'] and len(b)==e['Bytes'], p
def model_plan(root):
    # A separate Python model of the narrowed R03 rule; not native PS execution.
    plan={}
    for p,e in entries.items():
        b=(root/p).read_bytes()
        if len(b)==e['Bytes'] and sha(b)==e['SHA256']:continue
        converted=b.replace(b'\r\n',b'\n')
        if p=='Invoke-AWXComponent.ps1' or not(e['Bytes']<len(b)<=2*e['Bytes']) or len(converted)!=e['Bytes'] or sha(converted)!=e['SHA256']:
            raise ValueError(p)
        plan[p]=converted
    return plan
with tempfile.TemporaryDirectory() as temp:
    temp=Path(temp); source=temp/'remote';source.mkdir()
    git(source,'init','-q');git(source,'config','user.email','fixture@example.invalid');git(source,'config','user.name','AWX Fixture');git(source,'config','core.autocrlf','false')
    populate(source,old,[*entries,'.gitattributes'])
    git(source,'add','.');git(source,'commit','-qm','old source and Windows attributes')
    existing=temp/'existing'
    git(temp,'clone','-q','-c','core.autocrlf=true',str(source),str(existing))
    assert any(b'\r\n' in (existing/p).read_bytes() for p in entries if p.endswith('.ps1'))
    populate(source,r,[*entries,'.gitattributes','ReleaseManifest.json'])
    git(source,'add','.');git(source,'commit','-qm','direct repository closure')
    for p,e in entries.items(): assert git(source,'rev-parse','HEAD:'+p)==blob((r/p).read_bytes()),p
    for setting in ['true','false']:
        checkout=temp/('fresh-'+setting)
        git(temp,'clone','-q','-c','core.autocrlf='+setting,str(source),str(checkout))
        verify(checkout)
        assert not model_plan(checkout)
    git(existing,'pull','--rebase')
    assert (existing/'Invoke-AWXComponent.ps1').read_bytes()==(r/'Invoke-AWXComponent.ps1').read_bytes()
    assert (existing/'ReleaseManifest.json').read_bytes()==(r/'ReleaseManifest.json').read_bytes()
    plan=model_plan(existing); assert len(plan)>0
    smoke=next(p for p in reversed(list(entries)) if p.endswith('.ps1') and p!='Invoke-AWXComponent.ps1'); correct=(existing/smoke).read_bytes()
    valid=next(p for p in plan if list(entries).index(p)<list(entries).index(smoke)); before=(existing/valid).read_bytes()
    bad=bytearray((r/smoke).read_bytes());bad[0]^=1
    (existing/smoke).write_bytes(bytes(bad).replace(b'\n',b'\r\n'))
    try:model_plan(existing)
    except ValueError:pass
    else:raise AssertionError('substantive edit must fail')
    assert (existing/valid).read_bytes()==before
    (existing/smoke).write_bytes(correct)
    plan=model_plan(existing)
    # Validate index objects before any simulated write, as R03 does.
    for p,b in plan.items():
        assert git(existing,'rev-parse',':'+p)==blob(b),p
    # Model the exact byte write and per-file Git index stat refresh.
    for p,b in plan.items():
        (existing/p).write_bytes(b)
        assert sha((existing/p).read_bytes())==entries[p]['SHA256']
        git(existing,'restore','--worktree','--',p)
        assert sha((existing/p).read_bytes())==entries[p]['SHA256']
    verify(existing)
    assert not git(existing,'diff','--')
    assert not git(existing,'diff','--cached')
    assert not git(existing,'status','--porcelain')
    git(existing,'pull','--rebase')
    # Package projection: exact same file set, identical manifest, no .git or staging logic.
    package=temp/'package'; package.mkdir(); populate(package,r,[*entries,'ReleaseManifest.json'])
    verify(package);assert not (package/'.git').exists()
    assert len([p for p in package.rglob('*') if p.is_file()])==57
    print(f'PASS: 40 components, 26 unchanged mappings, 56 manifest files; fresh Git checkouts autocrlf=true/false, actual pull --rebase from prior CRLF checkout, {len(plan)} exact-only simulated repairs with substantive-change rejection, clean Git state after repair, identical package projection.')
print('Native Windows PowerShell execution not performed.')
