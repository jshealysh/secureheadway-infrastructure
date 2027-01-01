"""Independent offline model and real Git/CMS fixtures. No PowerShell or installation execution.
Usage: python AWX-AutomatedIntegrity-Offline.py <candidate-root> <previous-root>
"""
from pathlib import Path
import hashlib, json, re, shutil, subprocess, sys, tempfile
r, old = (Path(x).resolve() for x in sys.argv[1:3])
sha = lambda b: hashlib.sha256(b).hexdigest().upper()
m = json.loads((r/'ReleaseManifest.json').read_bytes())
prev = json.loads((old/'ReleaseManifest.json').read_bytes())
entries = {e['Path']: e for e in m['Files']}
assert len(entries) == len(m['Files']) == 56
changed = [e['Path'] for e in m['Files'] if e != next(x for x in prev['Files'] if x['Path'] == e['Path'])]
assert set(changed) == {'documentation/installation/AWX-Installation-Runbook.md','documentation/installation/AWX-Host-Preparation-Guide.md'}
for name,e in entries.items():
    b=(r/name).read_bytes()
    assert len(b)==e['Bytes'] and sha(b)==e['SHA256']
    if name not in changed: assert b==(old/name).read_bytes()
doc=(r/'documentation/installation/AWX-Installation-Runbook.md').read_text()
block=doc.split('**2. Initialize the installation session (required)**',1)[1].split('```powershell\n',1)[1].split('\n```',1)[0]
assert block.count('Read-Host')==1
assert block.index('Remove-Item Env:SECUREHEADWAY_AWX_MANIFEST_SHA256') < block.index('Read-Host')
assert block.index('Get-ApprovedBlobSHA256') < block.index('INSTALLATION SOURCE AUTHENTICATION: PASS')
assert block.index('$cms.CheckSignature($true)') < block.index('$expectedManifest = Get-BytesSHA256 $cms.ContentInfo.Content')
assert block.index('INSTALLATION SOURCE AUTHENTICATION: PASS') < block.index('& $launcherPath -Activity')
assert block.index('-ReconcileCheckoutLineEndings') < block.index('$env:SECUREHEADWAY_AWX_MANIFEST_SHA256 = $expectedManifest')
assert block.index('-ValidateOnly') < block.index('$env:SECUREHEADWAY_AWX_MANIFEST_SHA256 = $expectedManifest')
assert 'refs/remotes/origin/main^{commit}' in block and '$head -cne $commit' in block
assert 'cat-file blob ' in block and 'StandardOutput.BaseStream' in block
assert 'SecureHeadwayAWXRelease' in block and 'OpenExistingOnly' in block and 'SignerInfos.Count -ne 1' in block
assert 'Invoke-WebRequest' not in block and 'Unblock-File' not in block
origin='https://github.com/jshealysh/secureheadway-infrastructure.git'
assert origin in block
def run(cwd,*args,check=True):
    return subprocess.run(args,cwd=cwd,check=check,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
def git(cwd,*args): return run(cwd,'git','--no-replace-objects',*args).stdout
def model_auth(repo):
    if git(repo,'remote','get-url','--all','origin').decode().strip()!=origin: raise ValueError('origin')
    commit=git(repo,'rev-parse','--verify','refs/remotes/origin/main^{commit}').decode().strip()
    if git(repo,'rev-parse','--verify','HEAD^{commit}').decode().strip()!=commit: raise ValueError('revision')
    for p in ('ReleaseManifest.json','Invoke-AWXComponent.ps1'):
        expected=sha(git(repo,'cat-file','blob',commit+':'+p))
        if sha((repo/p).read_bytes())!=expected: raise ValueError(p)
    return sha((repo/'ReleaseManifest.json').read_bytes())
def reject(f,reason):
    try: f()
    except ValueError as e: assert str(e)==reason
    else: raise AssertionError('Did not reject '+reason)
with tempfile.TemporaryDirectory() as td:
    t=Path(td); upstream=t/'source'; upstream.mkdir()
    git(upstream,'init','-qb','main');git(upstream,'config','user.name','Fixture');git(upstream,'config','user.email','fixture@example.invalid')
    for p in (*entries,'ReleaseManifest.json','.gitattributes'):
        out=upstream/p;out.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(r/p,out)
    git(upstream,'add','.');git(upstream,'commit','-qm','source fixture')
    for setting in ('true','false'):
        clone=t/setting;git(t,'clone','-q','-c','core.autocrlf='+setting,str(upstream),str(clone))
        git(clone,'remote','set-url','origin',origin) # fixture only; no network calls
        assert model_auth(clone)==sha((r/'ReleaseManifest.json').read_bytes())
        for name in ('ReleaseManifest.json','Invoke-AWXComponent.ps1'):
            p=clone/name;good=p.read_bytes();p.write_bytes(good+b'\n')
            reject(lambda:model_auth(clone),name);p.write_bytes(good)
        git(clone,'remote','set-url','origin','https://example.invalid/wrong.git')
        reject(lambda:model_auth(clone),'origin');git(clone,'remote','set-url','origin',origin)
        git(clone,'-c','user.name=Fixture','-c','user.email=fixture@example.invalid','commit','--allow-empty','-qm','unapproved commit')
        reject(lambda:model_auth(clone),'revision')
    # Real encapsulated CMS known-answer fixture. Ephemeral test certs only, not customer signing credentials.
    shutil.copyfile(r/'ReleaseManifest.json',t/'manifest.json')
    for name in ('approved','wrong'):
        run(t,'openssl','req','-x509','-newkey','rsa:2048','-nodes','-keyout',name+'.key','-out',name+'.pem','-days','1','-subj','/CN=AWX disposable '+name)
        run(t,'openssl','cms','-sign','-binary','-nodetach','-md','sha256','-in','manifest.json','-signer',name+'.pem','-inkey',name+'.key','-outform','DER','-out',name+'.p7m')
    def verify_signed(sig):
        # -nointern selects independently trusted certificate (not embedded cert); direct pin, no PKI chain.
        result=run(t,'openssl','cms','-verify','-binary','-inform','DER','-in',sig,'-nointern','-certfile','approved.pem','-noverify','-out','verified.json',check=False)
        if result.returncode: raise ValueError('signature')
        if sha((t/'verified.json').read_bytes())!=sha((t/'manifest.json').read_bytes()): raise ValueError('manifest')
    verify_signed('approved.p7m');reject(lambda:verify_signed('wrong.p7m'),'signature')
    original=(t/'manifest.json').read_bytes();(t/'manifest.json').write_bytes(original+b'\n')
    reject(lambda:verify_signed('approved.p7m'),'manifest');(t/'manifest.json').write_bytes(original)
    damaged=bytearray((t/'approved.p7m').read_bytes());damaged[-1]^=1;(t/'damaged.p7m').write_bytes(damaged)
    reject(lambda:verify_signed('damaged.p7m'),'signature')
    run(t,'openssl','cms','-sign','-binary','-md','sha256','-in','manifest.json','-signer','approved.pem','-inkey','approved.key','-outform','DER','-out','detached.p7m')
    reject(lambda:verify_signed('detached.p7m'),'signature')
print('PASS: all 56 exact files, 40 unchanged components; real Git object authentication on both checkout modes; tampered manifest/launcher, wrong origin, unapproved HEAD rejected; real CMS approved signer accepted and wrong signer, altered manifest, invalid signature and detached content rejected.')
print('Offline model and OpenSSL only; Windows PowerShell and .NET CMS native path not executed.')
