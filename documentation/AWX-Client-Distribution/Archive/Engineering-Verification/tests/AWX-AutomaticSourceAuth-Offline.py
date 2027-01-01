"""Independent offline source/closure model, real Git and CMS crypto fixtures.
No PowerShell execution, real publisher keys, VM or infrastructure changes.
Usage: python AWX-AutomaticSourceAuth-Offline.py <R06-root> <R05-root>
"""
from pathlib import Path
import hashlib,json,re,shutil,subprocess,sys,tempfile,os
r,old=(Path(x).resolve() for x in sys.argv[1:3])
eng='documentation/AWX-Client-Distribution/'
sha=lambda b:hashlib.sha256(b).hexdigest().upper()
blob=lambda b:hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
manifest='ReleaseManifest.json';launcher='Invoke-AWXComponent.ps1'
guide='documentation/installation/AWX-Host-Preparation-Guide.md';runbook='documentation/installation/AWX-Installation-Runbook.md'
m=json.loads((r/manifest).read_bytes());prior=json.loads((old/manifest).read_bytes())
e={x['Path']:x for x in m['Files']};prev={x['Path']:x for x in prior['Files']}
assert len(e)==len(m['Files'])==len(prev)==56 and set(e)==set(prev)
assert {p for p in e if e[p]!=prev[p]}=={launcher,guide,runbook}
for p,x in e.items():
    raw=(r/p).read_bytes()
    assert len(raw)==x['Bytes'] and sha(raw)==x['SHA256'] and b'\r' not in raw,p
    if p not in (launcher,guide,runbook):assert raw==(old/p).read_bytes(),p
i0=json.loads((old/(eng+'AWX-Local-Component-Inventory-R04.json')).read_bytes())
i=json.loads((r/(eng+'AWX-Local-Component-Inventory-R05.json')).read_bytes())
assert len(i['Files'])==40 and i['Activities']==i0['Activities'] and len(i['Activities'])==26
assert i['Files'][1:]==i0['Files'][1:]
ps=(r/launcher).read_text();ps0=(old/launcher).read_text()
assert 'ManifestSHA256' not in ps and 'SECUREHEADWAY_AWX_MANIFEST_SHA256' not in ps and 'Read-Host' not in ps
assert 'Get-Command git.exe -CommandType Application' in ps and 'git pull --rebase' in ps
assert 'refs/remotes/origin/main^{commit}' in ps and '$head -cne $commit' in ps and 'remote\',\'get-url\',\'--all' in ps
assert 'StandardOutput.BaseStream' in ps and '--no-replace-objects cat-file blob ' in ps
assert 'Get-ApprovedBlobSHA256 \'ReleaseManifest.json\'' in ps and 'Get-ApprovedBlobSHA256 \'Invoke-AWXComponent.ps1\'' in ps
assert 'Resolve-LocalFile \'ReleaseManifest.p7m\'' in ps and 'OpenExistingOnly' in ps and 'SecureHeadwayAWXRelease' in ps
assert 'SignerInfos.Count -ne 1' in ps and 'CheckSignature($true)' in ps and '2.16.840.1.101.3.4.2.1' in ps
assert ps.index('$cms.CheckSignature($true)')<ps.index('$expectedManifest = Get-BytesHash $cms.ContentInfo.Content')
assert ps.index('$manifestHash = $expectedManifest')<ps.index('ConvertFrom-Json')<ps.index('INSTALLATION SOURCE AUTHENTICATION: PASS')<ps.index('$verified = @{}')
assert ps.index('Required component absent:')<ps.index('$stream.Write($repair.Bytes')<ps.index("$status = 'RECONCILIATION PASS - NO INSTALLATION EXECUTION'")<ps.index('& $verified[$selected[0]] @arguments')
assert 'Not an exact line-ending-only difference:' in ps and 'Git index does not contain the exact approved blob' in ps
assert 'Invoke-WebRequest' not in ps and 'Unblock-File' not in ps
assert ps.index('INSTALLATION SOURCE AUTHENTICATION: PASS')<ps.index('VALIDATION PASS - NO EXECUTION')
assert ps.count("Assert-Hash (Resolve-LocalFile 'ReleaseManifest.json') $manifestHash")==2
# Pin tables and actual dispatch logic remain unchanged apart from the added source rechecks.
start='    # Approved release identities';end='    # The repository and distributed package use'
expected_tables=ps0[ps0.index(start):ps0.index(end)]
assert expected_tables==ps[ps.index(start):ps.index('    # Reconciliation is explicit')]
same_dispatch=ps0[ps0.index('    $selected = @($activities[$Activity])'):].replace('AWX-LOCAL R04','AWX-LOCAL R05')
same_dispatch=same_dispatch.replace('    & $verified[$selected[0]] @arguments',"    Assert-Hash (Resolve-LocalFile 'ReleaseManifest.json') $manifestHash\n    Assert-Hash (Resolve-LocalFile 'Invoke-AWXComponent.ps1') $declared['Invoke-AWXComponent.ps1']\n    & $verified[$selected[0]] @arguments")
assert same_dispatch==ps[ps.index('    $selected = @($activities[$Activity])'):]
for item in i['Files']:
    p=item['Path'];raw=(r/p).read_bytes()
    assert len(raw)==item['Bytes'] and sha(raw)==item['SHA256']==e[p]['SHA256'] and blob(raw)==item['GitBlob']
    if p!=launcher:assert f"'{p}' = '{item['SHA256']}'" in ps
for act,paths in i['Activities'].items():assert f"'{act}' = @("+','.join(f"'{p}'" for p in paths)+')' in ps
assert 'INSTALLATION SESSION INITIALIZATION: PASS' not in (r/runbook).read_text()
assert 'SECUREHEADWAY_AWX_MANIFEST_SHA256' not in (r/runbook).read_text()
assert 'INSTALLATION SESSION INITIALIZATION: PASS' not in (r/guide).read_text()

origin='https://github.com/jshealysh/secureheadway-infrastructure.git'
def run(cwd,*args,ok=True):return subprocess.run(args,cwd=cwd,check=ok,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
def git(cwd,*args):return run(cwd,'git','--no-replace-objects',*args).stdout
def cp(source,dest,paths):
    for p in paths:
        q=dest/p;q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source/p,q)
def reject(action,reason):
    try:action()
    except ValueError as err:assert str(err)==reason,(str(err),reason)
    else:raise AssertionError('expected failure: '+reason)
def assert_closure(root,raw):
    data=json.loads(raw);entries={x['Path']:x for x in data['Files']}
    assert len(entries)==56
    for p,x in entries.items():
        if not (root/p).is_file() or sha((root/p).read_bytes())!=x['SHA256'] or (root/p).stat().st_size!=x['Bytes']:raise ValueError('component')
    return data['ReleaseId']
def repo_auth(repo):
    # Independent per-call model: no manifest value from session or invocation.
    if git(repo,'remote','get-url','--all','origin').decode().strip()!=origin:raise ValueError('origin')
    commit=git(repo,'rev-parse','--verify','refs/remotes/origin/main^{commit}').decode().strip()
    if git(repo,'rev-parse','--verify','HEAD^{commit}').decode().strip()!=commit:raise ValueError('revision')
    for name in (manifest,launcher):
        if sha(git(repo,'cat-file','blob',commit+':'+name))!=sha((repo/name).read_bytes()):raise ValueError(name)
    return assert_closure(repo,(repo/manifest).read_bytes())
with tempfile.TemporaryDirectory() as td:
    t=Path(td);up=t/'upstream';up.mkdir()
    git(up,'init','-qb','main');git(up,'config','user.name','Fixture');git(up,'config','user.email','fixture@example.invalid')
    cp(old,up,[*prev,manifest,'.gitattributes'])
    git(up,'add','.');git(up,'commit','-qm','prior R05 source')
    repo=t/'work checkout';git(t,'clone','-q','-c','core.autocrlf=true',str(up),str(repo))
    # Simulate an old cached digest, then actually pull the new revision using the local fixture origin.
    cached=sha((repo/manifest).read_bytes())
    cp(r,up,[*e,manifest,'.gitattributes']);git(up,'add','.');git(up,'commit','-qm','R06 source')
    git(repo,'pull','--rebase')
    git(repo,'remote','set-url','origin',origin)  # fixture only, no network
    assert cached!=sha((repo/manifest).read_bytes())
    env='SECUREHEADWAY_AWX_MANIFEST_SHA256';original=os.environ.get(env)
    try:
        os.environ[env]=cached
        assert repo_auth(repo)==m['ReleaseId']
        del os.environ[env]
        assert repo_auth(repo)==m['ReleaseId']
        os.environ[env]='0'*64
        assert repo_auth(repo)==m['ReleaseId']
    finally:
        if original is None:os.environ.pop(env,None)
        else:os.environ[env]=original
    for p in (launcher,manifest,'ansible/playbooks/awx-smoke-test.yml'):
        f=repo/p;good=f.read_bytes();f.write_bytes(good+b'\n')
        reject(lambda:repo_auth(repo),p if p in (launcher,manifest) else 'component');f.write_bytes(good)
    git(repo,'remote','set-url','origin','https://example.invalid/wrong.git')
    reject(lambda:repo_auth(repo),'origin');git(repo,'remote','set-url','origin',origin)
    git(repo,'-c','user.name=Fixture','-c','user.email=fixture@example.invalid','commit','--allow-empty','-qm','unapproved revision')
    reject(lambda:repo_auth(repo),'revision')
    for setting in ('true','false'):
        fresh=t/setting;git(t,'clone','-q','-c','core.autocrlf='+setting,str(up),str(fresh))
        git(fresh,'remote','set-url','origin',origin);assert repo_auth(fresh)==m['ReleaseId']
    # Package projection and real CMS crypto. Disposable fixture-only keys.
    package=t/'package';package.mkdir();cp(r,package,[*e,manifest])
    assert not (package/'.git').exists()
    for name in ('approved','wrong'):
        run(t,'openssl','req','-x509','-newkey','rsa:2048','-nodes','-keyout',name+'.key','-out',name+'.pem','-days','1','-subj','/CN=AWX disposable '+name)
        run(t,'openssl','cms','-sign','-binary','-nodetach','-md','sha256','-in',str(package/manifest),'-signer',name+'.pem','-inkey',name+'.key','-outform','DER','-out',name+'.p7m')
    def package_auth(sig):
        if not (t/sig).exists():raise ValueError('signature')
        # Verify using only the out-of-band test cert, not a cert embedded in the envelope.
        result=run(t,'openssl','cms','-verify','-binary','-inform','DER','-in',sig,'-nointern','-certfile','approved.pem','-noverify','-out','verified.json',ok=False)
        if result.returncode:raise ValueError('signature')
        details=run(t,'openssl','cms','-cmsout','-print','-inform','DER','-in',sig).stdout.decode()
        signer=details.split('signerInfos:',1)[1]
        algorithms=re.findall(r'digestAlgorithm:\s*\n\s*algorithm: (\S+)',signer)
        if algorithms!=['sha256']:raise ValueError('digest')
        raw=(t/'verified.json').read_bytes()
        if sha(raw)!=sha((package/manifest).read_bytes()):raise ValueError(manifest)
        return assert_closure(package,raw)
    assert package_auth('approved.p7m')==m['ReleaseId']
    reject(lambda:package_auth('missing.p7m'),'signature')
    reject(lambda:package_auth('wrong.p7m'),'signature')
    for p in (manifest,launcher,'ansible/playbooks/awx-smoke-test.yml'):
        f=package/p;good=f.read_bytes();f.write_bytes(good+b'\n');reject(lambda:package_auth('approved.p7m'),manifest if p==manifest else 'component');f.write_bytes(good)
    changed=bytearray((t/'approved.p7m').read_bytes());changed[-1]^=1;(t/'altered.p7m').write_bytes(changed)
    reject(lambda:package_auth('altered.p7m'),'signature')
    run(t,'openssl','cms','-sign','-binary','-md','sha256','-in',str(package/manifest),'-signer','approved.pem','-inkey','approved.key','-outform','DER','-out','detached.p7m')
    reject(lambda:package_auth('detached.p7m'),'signature')
    run(t,'openssl','cms','-sign','-binary','-nodetach','-md','sha384','-in',str(package/manifest),'-signer','approved.pem','-inkey','approved.key','-outform','DER','-out','sha384.p7m')
    reject(lambda:package_auth('sha384.p7m'),'digest')
print('PASS: 56 manifest files; 39 associated components and all 26 mappings unchanged; no session dependency or manual manifest argument.')
print('PASS: real Git R05-to-R06 pull and both checkout modes; offline per-call model ignores stale, missing and bogus session digest; altered source, component, wrong origin and unapproved HEAD rejected.')
print('PASS: real encapsulated CMS fixture; missing/foreign/tampered/detached signature, wrong digest, altered manifest/launcher/component rejected.')
print('Native Windows PowerShell and .NET CMS not executed; Python model and OpenSSL fixtures only.')
