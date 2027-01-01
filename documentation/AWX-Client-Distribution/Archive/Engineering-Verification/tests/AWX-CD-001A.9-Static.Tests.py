"""Independent byte inventory and documentation checks; not PowerShell runtime tests."""
import hashlib
import json
import pathlib
import re
import sys
import urllib.parse

root = pathlib.Path(sys.argv[1]).resolve()
baseline = pathlib.Path(sys.argv[2]).resolve()
inventory = json.loads((root / 'documentation/AWX-Client-Distribution/AWX-Local-Component-Inventory-R01.json').read_text())
rows = inventory['Files']
active = {row['Path']: row for row in rows}
assert len(rows) == len(active) == 40
assert len({p.casefold() for p in active}) == len(active)
closure = {p for paths in inventory['Activities'].values() for p in paths}
assert closure == set(active) - {'Invoke-AWXComponent.ps1'}
assert len(inventory['Activities']) == 26
unchanged, new = [], []
for p, row in active.items():
    data = (root / p).read_bytes()
    assert len(data) == row['Bytes']
    assert hashlib.sha256(data).hexdigest().upper() == row['SHA256']
    assert hashlib.sha1(b'blob ' + str(len(data)).encode() + b'\0' + data).hexdigest() == row['GitBlob']
    assert b'raw.githubusercontent.com/jshealysh/' not in data
    assert b'github.com/jshealysh/secureheadway-infrastructure' not in data
    if (baseline / p).exists():
        assert (baseline / p).read_bytes() == data, p
        unchanged.append(p)
    else:
        new.append(p)
assert len(unchanged) == 32 and len(new) == 8
launcher = (root / 'Invoke-AWXComponent.ps1').read_text()
for p in closure:
    assert f"'{p}' = '{active[p]['SHA256']}'" in launcher
for a, paths in inventory['Activities'].items():
    line = f"'{a}' = @(" + ','.join(f"'{p}'" for p in paths) + ')'
    assert line in launcher, a
for marker in ['Resolve-LocalFile','GetFullPath','ReparsePoint','DriveType','Get-FileHash','ParseFile','Manifest authentication digest mismatch','Duplicate path','Required component absent','Wrong approved revision','Pre','REVIEW CHILD RESULT']:
    assert marker.lower() in launcher.lower(), marker
for p in new:
    if p == 'Invoke-AWXComponent.ps1':
        continue
    content = (root / p).read_text()
    assert 'ExecutionApproved -isnot [bool]' in content
    for marker in ['Target, shell and elevation: PASS','PREPARATION PASS','EXECUTION PASS','Pre-execution integrity: PASS','Parser]::ParseFile','Executable execution: NOT PERFORMED','ReparsePoint']:
        assert marker in content, (p,marker)
    child = next(paths[1] for paths in inventory['Activities'].values() if paths[0] == p)
    assert active[child]['SHA256'] in content and pathlib.Path(child).name in content
    assert 'Invoke-WebRequest' not in content and '$env:TEMP' not in content

docs = list((root / 'documentation/installation').glob('*.md')) + [
    root / 'documentation/architecture/AWX-External-Dependencies.md',
    root / 'documentation/operations/AWX-Recovery-Runbook.md',
]
allowed = {p.resolve() for p in docs} | {(root / p).resolve() for p in active}
def anchors(path):
    t = path.read_text()
    result = set(re.findall(r'<a\s+id="([^"]+)"', t))
    seen = {}
    for h in re.findall(r'(?m)^#{1,6}\s+(.+?)\s*$', t):
        h = re.sub(r'[^\w\- ]', '', h.strip().lower()).replace(' ', '-')
        seen[h] = seen.get(h, -1) + 1
        result.add(h + ('-' + str(seen[h]) if seen[h] else ''))
    return result
for p in docs:
    t = p.read_text()
    assert 'github.com/jshealysh/secureheadway-infrastructure' not in t
    assert 'raw.githubusercontent.com/jshealysh/' not in t
    assert 'HTTPS access to GitHub' not in t
    for a in re.findall(r"Invoke-AWXComponent\.ps1 -Activity '([^']+)'", t):
        assert a in inventory['Activities'], (p,a)
    for match in re.finditer(r'\[[^\]\n]+\]\(([^)\n]+)\)', t):
        url = match[1]
        if url.startswith(('http','mailto:')):
            continue
        f, _, section = url.partition('#')
        dest = (p.parent / f).resolve() if f else p.resolve()
        assert dest in allowed, (p,url)
        if section and dest.suffix == '.md':
            assert urllib.parse.unquote(section) in anchors(dest), (p,url)
print('PASS: 40 component identities; 32 unchanged including smoke playbook, 7 new wrappers, 1 launcher')
print('PASS: 26 activity mappings; dependency closure, wrapper identity and guard source checks')
print(f'PASS: {len(docs)} selected Markdown documents; relative target/anchor and local activity checks')
print('LIMITATION: static inspection only; native parser, fixture execution and actual infrastructure remain pending')
