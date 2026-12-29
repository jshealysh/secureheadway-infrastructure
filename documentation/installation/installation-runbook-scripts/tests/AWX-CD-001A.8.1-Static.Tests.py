#!/usr/bin/env python3
"""Offline source-contract tests. The model fixtures do not execute PowerShell.
Run the separate native fixture on Windows PowerShell 5.1 before installation.
"""
import hashlib
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
REVISIONS = {4: ('R04', 'R05'), 5: ('R03', 'R04'), 6: ('R05', 'R06'),
             7: ('R05', 'R06'), 8: ('R07', 'R08'), 9: ('R05', 'R06')}
NAMES = [(f'AWX-{n:03}-{old}.ps1', f'AWX-{n:03}-{new}.ps1')
         for n, (old, new) in REVISIONS.items()]
NAMES.append(('AWX-011-012-R01.ps1', 'AWX-011-012-R02.ps1'))
DEPS = {4: 'storage', 5: 'pr', 6: 'k3s', 7: 'op', 8: 'app'}
GUESTS = {4: 'R02', 5: 'R01', 6: 'R03', 7: 'R02', 8: 'R05', 9: 'R02'}

def read(name):
    return (ROOT / name).read_text(encoding='utf-8-sig')

def producer_ids():
    source = read('AWX-003V-R08.ps1')
    finalizer = source.split('finally{', 1)[-1]
    ranges = re.findall(r"(\d+)\.\.(\d+) \| ForEach-Object \{'(VM|OS)-V\{0:D2\}' -f \$_\}", finalizer)
    assert ranges == [('1', '13', 'VM'), ('1', '19', 'OS')], ranges
    return [f'{prefix}-V{i:02}' for lo, hi, prefix in ranges
            for i in range(int(lo), int(hi) + 1)]

def validator_source(source):
    return re.search(r'(?ms)^function Test-Awx003VResults\(\$Results\) \{\n.*?^\}', source).group()

def modeled_result(rows, required):
    # Independent model of the published exact-ID predicate; not PowerShell execution.
    if not isinstance(rows, list) or len(rows) != len(required):
        return False
    seen = set()
    for row in rows:
        if not isinstance(row, dict):
            return False
        ident, status = row.get('Id'), row.get('Status')
        if not isinstance(ident, str) or not isinstance(status, str):
            return False
        if status != 'PASS' or ident not in required or ident in seen:
            return False
        seen.add(ident)
    return seen == set(required)

class EvidenceLineage(unittest.TestCase):
    def test_producer_checks_and_capacity_unchanged(self):
        ids = producer_ids()
        self.assertEqual(len(ids), 32)
        self.assertEqual(len(set(ids)), 32)
        p = read('AWX-003V-R08.ps1')
        for token in ('Check-Minimum OS-V17', 'Check-Minimum OS-V18', 'Check-Minimum OS-V19',
                      "Revision='R08'", 'Results=@($rows.ToArray())'):
            self.assertIn(token, p)

    def test_every_active_consumer_matches_producer_and_uses_guard(self):
        validators = []
        for _, name in NAMES:
            with self.subTest(name=name):
                s = read(name)
                v = validator_source(s)
                validators.append(v)
                ranges = re.findall(r"(\d+)\.\.(\d+) \| ForEach-Object \{ '(VM|OS)-V\{0:D2\}' -f \$_ \}", v)
                actual = [f'{prefix}-V{i:02}' for lo, hi, prefix in ranges
                          for i in range(int(lo), int(hi) + 1)]
                self.assertEqual(actual, producer_ids())
                self.assertEqual(s.count('Test-Awx003VResults $verified.Results'), 1)
                self.assertIn("$verified.Revision -ceq 'R08'", s)
                self.assertNotRegex(s, r'\$verified\.Results\)\.Count\s*-eq\s*29')
                for expr in ('$records.Count -ne $required.Count', '$null -eq $record',
                             '$record.Id -isnot [string]', '$record.Status -isnot [string]',
                             "$record.Status -cne 'PASS'", '$required -cnotcontains $record.Id',
                             '$seen -ccontains $record.Id', '$seen += $record.Id', 'return $true'):
                    self.assertIn(expr, v)
                self.assertLess(s.index("$verified=") if "$verified=" in s else s.index("$verified ="), s.index('Test-Awx003VResults $verified.Results'))
        self.assertEqual(len(set(validators)), 1)

    def test_consumer_and_pending_producer_revisions(self):
        for n, (old, new) in REVISIONS.items():
            s = read(f'AWX-{n:03}-{new}.ps1')
            with self.subTest(stage=n):
                self.assertIn(f"Revision='{new}'; Status='PASS'; Step=$step", s)
                self.assertIn(f"AWX-{n:03} {new} | Step", s)
                for dep, var in DEPS.items():
                    if n > dep:
                        before, after = REVISIONS[dep]
                        self.assertIn(f"${var}.Revision -ceq '{after}'", s)
                        self.assertNotIn(f"${var}.Revision -ceq '{before}'", s)
                if n < 9:
                    self.assertIn(f"$prior.Revision -ceq '{new}'", s)
                    self.assertNotIn(f"$prior.Revision -ceq '{old}'", s)
                if n in (6, 7):
                    self.assertIn(f"$pendingRecord.Revision -ceq '{new}'", s)
                if n in (6, 7, 8):
                    self.assertIn(f"Revision='{new}'; Status='IN_PROGRESS'", s)
        last = read('AWX-009-R06.ps1')
        self.assertIn("$prior.Revision -ceq 'R08'", last)
        self.assertIn("$p.Revision -ceq 'R06'", last)
        self.assertIn("$e.Revision -ceq 'R06'", last)
        self.assertIn("Revision='R06';Status='IN_PROGRESS'", last)
        final = read('AWX-011-012-R02.ps1')
        for n, (old, new) in REVISIONS.items():
            self.assertIn(f"@{{N={n};R='{new}';", final)
            self.assertNotIn(f"@{{N={n};R='{old}';", final)
        self.assertIn("$closeProof.Revision -ceq 'R02'", final)
        self.assertIn("Record 'AWX-011-Verification' ([ordered]@{Revision='R02';", final)
        self.assertIn("Record 'AWX-012-Closure' ([ordered]@{Revision='R02';", final)
        self.assertIn("$manifest.Revision -ceq 'R02'", final)
        self.assertIn("$o.Schema -ceq 'AWX-010-R01-observed'", final)

    def test_guest_digest_and_non_lineage_contracts_preserved(self):
        for n, (old, new) in REVISIONS.items():
            a, b = read(f'AWX-{n:03}-{old}.ps1'), read(f'AWX-{n:03}-{new}.ps1')
            digest = hashlib.sha256((ROOT / f'AWX-{n:03}-Guest-{GUESTS[n]}.sh').read_bytes()).hexdigest().upper()
            self.assertIn(f"$GuestDigest = '{digest}'", a)
            self.assertIn(f"$GuestDigest = '{digest}'", b)
            # Unchanged capacity gates, version and external acquisition parameters.
            for line in a.splitlines():
                if any(t in line for t in ('$dbBytes -ge', '$Version =', '$OperatorVersion =',
                                            '$SourceCommit =', '$ArchiveDigest =')):
                    self.assertIn(line, b)
        for name, var in [('AWX-011-Guest-R01.py', 'probeDigest'), ('AWX-009-Guest-R02.sh', 'libraryDigest')]:
            digest = hashlib.sha256((ROOT/name).read_bytes()).hexdigest().upper()
            for rev in ('R01','R02'):
                self.assertIn(f"${var}='{digest}'", read(f'AWX-011-012-{rev}.ps1'))

    def test_positive_and_negative_record_models(self):
        ids = producer_ids()
        valid = [{'Id': i, 'Status': 'PASS'} for i in ids]
        self.assertTrue(modeled_result(valid, ids))
        self.assertTrue(modeled_result(list(reversed(valid)), ids))
        cases = {'29 historical rows': valid[:29], 'missing': valid[:-1], 'extra': valid+[valid[0]],
                 'duplicate': valid[:-1]+[valid[0]], 'unknown': valid[:-1]+[{'Id':'OS-V20','Status':'PASS'}],
                 'wrong case': valid[:-1]+[{'Id':'os-v19','Status':'PASS'}],
                 'missing property': valid[:-1]+[{'Id':'OS-V19'}],
                 'null row': valid[:-1]+[None], 'malformed id': valid[:-1]+[{'Id':['OS-V19'],'Status':'PASS'}],
                 'malformed status': valid[:-1]+[{'Id':'OS-V19','Status':['PASS']}],
                 'no results': [], 'null results': None}
        for status in ('FAIL','REVIEW REQUIRED','NOT TESTED','NOT APPLICABLE','pass'):
            cases[status] = valid[:-1]+[{'Id':'OS-V19','Status':status}]
        for name, rows in cases.items():
            with self.subTest(case=name):
                self.assertFalse(modeled_result(rows, ids))

if __name__ == '__main__':
    unittest.main(verbosity=2)
