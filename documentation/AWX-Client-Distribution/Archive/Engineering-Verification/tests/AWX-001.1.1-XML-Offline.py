"""Independent XML model, exact source-diff and Git closure fixtures.
No PowerShell, event/device queries, or installation execution.
Usage: python AWX-001.1.1-XML-Offline.py <R05-root> <R04-root>
"""
import hashlib, json, re, shutil, subprocess, sys, tempfile
from pathlib import Path
from xml.etree import ElementTree as ET
r, old = (Path(x).resolve() for x in sys.argv[1:3])
eng='documentation/AWX-Client-Distribution/'
hw='documentation/installation/hardware-verification-scripts/'
c0=hw+'AWX-001.1.1-R03.ps1'; c1=hw+'AWX-001.1.1-R04.ps1'
w0=hw+'AWX-001.1.1.1-R03.ps1'; w1=hw+'AWX-001.1.1.1-R04.ps1'
sha=lambda b:hashlib.sha256(b).hexdigest().upper()
blob=lambda b:hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
a=json.loads((r/'ReleaseManifest.json').read_bytes()); b=json.loads((old/'ReleaseManifest.json').read_bytes())
e={x['Path']:x for x in a['Files']}; prev={x['Path']:x for x in b['Files']}
assert len(e)==len(a['Files'])==len(prev)==56
assert set(e)-set(prev)=={c1,w1} and set(prev)-set(e)=={c0,w0}
guide='documentation/installation/AWX-Host-Preparation-Guide.md'
assert {p for p in e.keys()&prev.keys() if e[p]!=prev[p]}=={guide,'Invoke-AWXComponent.ps1'}
for path,value in e.items():
    raw=(r/path).read_bytes()
    assert len(raw)==value['Bytes'] and sha(raw)==value['SHA256'] and b'\r' not in raw,path
    if path in prev and path not in (guide,'Invoke-AWXComponent.ps1'):
        assert raw==(old/path).read_bytes(),path
for path in (c0,w0): assert (r/path).read_bytes()==(old/path).read_bytes()
inv0=json.loads((old/(eng+'AWX-Local-Component-Inventory-R03.json')).read_bytes())
inv=json.loads((r/(eng+'AWX-Local-Component-Inventory-R04.json')).read_bytes())
assert len(inv['Files'])==40 and len(inv['Activities'])==26
assert set(inv['Activities'])==set(inv0['Activities'])
assert inv['Activities']['AWX-001.1.1']==[w1,c1]
for activity,paths in inv['Activities'].items():
    if activity!='AWX-001.1.1':assert paths==inv0['Activities'][activity],activity
pins=set()
launch=(r/'Invoke-AWXComponent.ps1').read_text()
for item in inv['Files']:
    p=item['Path'];raw=(r/p).read_bytes()
    assert sha(raw)==item['SHA256'] and len(raw)==item['Bytes'] and blob(raw)==item['GitBlob']
    assert e[p]['SHA256']==item['SHA256']
    if p!='Invoke-AWXComponent.ps1':
        assert f"'{p}' = '{item['SHA256']}'" in launch
        pins.add(p)
assert len(pins)==39 and pins=={p for paths in inv['Activities'].values() for p in paths}
assert all(f"'{act}' = @("+','.join(f"'{p}'" for p in paths)+')' in launch for act,paths in inv['Activities'].items())
# Make sure the launcher changed ONLY the revision marker and two exact path/hash pins.
expected=(old/'Invoke-AWXComponent.ps1').read_text().replace('local component launcher R03','local component launcher R04').replace('AWX-LOCAL R03','AWX-LOCAL R04')
for u,v in ((c0,c1),(w0,w1)):expected=expected.replace(u,v).replace(prev[u]['SHA256'],e[v]['SHA256'])
assert expected==launch
# Invocation retains every guard; only revisions, child path and child hash changed.
expected=(old/w0).read_text().replace('AWX-001.1.1.1 R03','AWX-001.1.1.1 R04').replace('AWX-001.1.1 R03','AWX-001.1.1 R04').replace(Path(c0).name,Path(c1).name).replace(prev[c0]['SHA256'],e[c1]['SHA256'])
assert expected==(r/w1).read_text()
# Require unchanged diagnostics outside XML extraction (event querying, grouping, device inventory, timestamps, PASS semantics).
before=(old/c0).read_text().replace('AWX-001.1.1 R03','AWX-001.1.1 R04')
after=(r/c1).read_text()
prefix=before.index('        $rows = @(foreach ($event in $whea)')
suffix=before.index('            $row = [ordered]@{UTC=')
assert after.startswith(before[:prefix])
assert after[after.index('            $row = [ordered]@{UTC='):]==before[suffix:]
assert "$node.'#text'" not in after
assert "$node.GetAttribute('Name')" in after and '$node.InnerText' in after
assert "if ($name -in $Fields)" in after
assert "/*[local-name()='Event']/*[local-name()='EventData']/*[local-name()='Data']" in after
assert '$data = Get-WheaEventData -EventXml $xml -Fields $fields' in after
fields=re.findall(r"'([^']+)'",re.search(r"\$fields = @\((.*?)\)",after,re.S)[1])
assert len(fields)==14
# Independent exact-shape model of selected XML DOM nodes, not PowerShell execution.
def extract(xml):
    def local(tag):return tag.rsplit('}',1)[-1]
    node=ET.fromstring(xml);out={}
    if local(node.tag)!='Event':return out
    names={name.lower():name for name in fields}
    for parent in node:
        if local(parent.tag)!='EventData':continue
        for d in parent:
            if local(d.tag)!='Data':continue
            key=names.get(d.get('Name','').lower())
            if key:out[key]=''.join(d.itertext())
    return out
cases=[
    ('namespace and populated','<Event xmlns="http://schemas.microsoft.com/win/2004/08/events/event"><EventData><Data Name="VendorID">0x1234</Data><Data Name="PrimaryDeviceName">PCI&amp;EXAMPLE</Data><Data Name="Bus">0x0</Data></EventData></Event>',{'VendorID':'0x1234','PrimaryDeviceName':'PCI&EXAMPLE','Bus':'0x0'}),
    ('empty self-closing and explicit empty','<Event><EventData><Data Name="SecondaryDeviceName"/><Data Name="DeviceID"></Data></EventData></Event>',{'SecondaryDeviceName':'','DeviceID':''}),
    ('mixed empty and populated','<Event><EventData><Data Name="ClassCode"/><Data Name="VendorID">0x4321</Data></EventData></Event>',{'ClassCode':'','VendorID':'0x4321'}),
    ('missing, unnamed, unapproved','<Event><EventData><Data Name="ErrorSource">4</Data><Data Name="RawData">not selected</Data><Data>unnamed</Data><Data Name="">blank</Data></EventData></Event>',{'ErrorSource':'4'}),
    ('missing EventData','<Event xmlns="http://schemas.microsoft.com/win/2004/08/events/event"><System/></Event>',{}),
    ('empty EventData','<Event><EventData/></Event>',{}),
    ('CDATA','<Event><EventData><Data Name="PrimaryDeviceName"><![CDATA[PCI&EXAMPLE]]></Data></EventData></Event>',{'PrimaryDeviceName':'PCI&EXAMPLE'}),
    ('duplicate field','<Event><EventData><Data Name="VendorID">first</Data><Data Name="vendorid">last</Data></EventData></Event>',{'VendorID':'last'}),
]
for label,xml,wanted in cases:
    got=extract(xml);assert got==wanted,(label,got)
    row={f:got.get(f) for f in fields}
    assert all(row[f] is None for f in fields if f not in wanted)
    print('PASS XML model:',label)
assert (r/'documentation/installation/AWX-Installation-Runbook.md').read_bytes()==(old/'documentation/installation/AWX-Installation-Runbook.md').read_bytes()
# Actual Git upgrade and checkout bytes. No remote access, only temporary fixtures.
def git(cwd,*args):
    return subprocess.check_output(['git','-C',str(cwd),*args],stderr=subprocess.STDOUT).decode().strip()
def copy(root,dest,paths):
    for p in paths:
        to=dest/p;to.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(root/p,to)
def verify(root):
    assert (root/'ReleaseManifest.json').read_bytes()==(r/'ReleaseManifest.json').read_bytes()
    for p,item in e.items():assert sha((root/p).read_bytes())==item['SHA256'],p
with tempfile.TemporaryDirectory() as td:
    t=Path(td);remote=t/'repo';remote.mkdir()
    git(remote,'init','-qb','main');git(remote,'config','user.name','Fixture');git(remote,'config','user.email','fixture@example.invalid')
    copy(old,remote,[*prev,'ReleaseManifest.json','.gitattributes'])
    git(remote,'add','.');git(remote,'commit','-qm','prior source')
    existing=t/'existing';git(t,'clone','-q','-c','core.autocrlf=true',str(remote),str(existing))
    copy(r,remote,[*e,'ReleaseManifest.json','.gitattributes'])
    git(remote,'add','.');git(remote,'commit','-qm','corrected source')
    git(existing,'pull','--rebase');verify(existing)
    assert (existing/c0).exists() and (existing/w0).exists()
    for setting in ('true','false'):
        checkout=t/setting;git(t,'clone','-q','-c','core.autocrlf='+setting,str(remote),str(checkout))
        verify(checkout)
    package=t/'package';package.mkdir();copy(r,package,[*e,'ReleaseManifest.json'])
    verify(package);assert not (package/c0).exists() and not (package/w0).exists()
print('PASS: 56 manifest files, 40 active components (37 unchanged), 26 activities (25 mappings unchanged); actual Git pull --rebase, autocrlf checkout and exact unsigned package projection.')
print('Native Windows PowerShell parser/extractor and host diagnostic remain pending; only offline independent XML model executed.')
