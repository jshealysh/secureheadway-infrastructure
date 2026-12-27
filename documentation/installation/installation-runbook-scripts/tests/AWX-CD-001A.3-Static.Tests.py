#!/usr/bin/env python3
"""Offline source contracts: no Windows PowerShell parse or host/guest mutation."""
from pathlib import Path
import re, subprocess, unittest

SCRIPTS = Path(__file__).resolve().parent.parent
def read(name): return (SCRIPTS / (name + ".ps1")).read_text(encoding="utf-8-sig")
def line(source, fragment):
    lines = [s.strip() for s in source.splitlines() if fragment in s]
    assert len(lines) == 1, (fragment, len(lines))
    return lines[0]

class NewHostContracts(unittest.TestCase):
    def test_selection_algorithm_and_guard(self):
        r02, r11 = read("AWX-002.2.3.2-R02"), read("AWX-002.6-12-R11")
        a = "$roots = @($env:ProgramFiles, ${env:ProgramFiles(x86)})"
        b = "if ($GitExecutablePath) { $candidate = $GitExecutablePath }"
        self.assertEqual(r02.split(a,1)[1].split(b,1)[0],r11.split(a,1)[1].split(b,1)[0])
        for x in ("[string]$GitExecutablePath = ''", "Multiple candidates: supply the intended",
                  "Git not found. Complete AWX-002.2 first.", "$candidate=Assert-LocalPath $candidate",
                  "$file.Name -ne 'git.exe'", "$file.Directory.Name -ne 'cmd'",
                  "[IO.DriveType]::Fixed", "$root=Assert-LocalPath $file.Directory.Parent.FullName",
                  "Join-Path $root 'usr\\bin\\openssl.exe'", "$versions[0] -lt [version]'2.56.1.2'",
                  "$runtime -notmatch", "Git runtime version differs from static metadata.",
                  "$selectedGit=Resolve-PreparationGit $GitExecutablePath",
                  "$openssl=$selectedGit.OpenSSL", "$gitRoot=$selectedGit.Root",
                  "New-PasswordHash $openssl $gitRoot"):
            self.assertIn(x,r11)
        self.assertNotIn("Join-Path $env:ProgramFiles 'Git'",r11)
        self.assertLess(r11.index("$selectedGit=Resolve-PreparationGit"),r11.index("$processors=Ask-Int"))
        self.assertLess(r11.index("$versions[0] -lt [version]"),r11.index("$process=[Diagnostics.Process]::Start($psi)"))
        self.assertIn("Set-PreparationGitProcessEnvironment $psi $gitRoot",r11)
        self.assertIn("Set-PreparationGitProcessEnvironment $psi $GitRoot",r11)
        self.assertIn("PWD-V05: PASS",r11)
    def test_capacity_and_seed_unchanged(self):
        a,b=read("AWX-002.6-12-R10"),read("AWX-002.6-12-R11")
        for x in ("ProcessorCount 4) 4 $cpu", "StartupMemoryGiB 12) 8 ($freeGiB-1)",
                  "HostReserveGiB 8) 1 ($freeGiB-$memory)", "Database disk GiB", "OS disk GiB",
                  "Insufficient available RAM including reserve.", "$expectedIso =",
                  "AWXTestSalt$CASEUDDZAPUhW3PUsvm4Y0SEUxHzgfmv.", "$ai=[ordered]@{"):
            self.assertEqual(line(a,x),line(b,x))
    def test_fresh_evidence_revision_chain(self):
        revision = {"003":"R09","003V":"R08","004":"R04","005":"R03",
                    "006":"R04","007":"R04","008":"R05","009":"R03"}
        prior = {"003":"R08","003V":"R07","004":"R03","005":"R02",
                 "006":"R03","007":"R03","008":"R04","009":"R02"}
        s=read("AWX-003-R09")
        self.assertIn("$ready.Revision -cne 'R11'",s)
        self.assertIn("Revision='R09'",s)
        v=read("AWX-003V-R08")
        for x in ("$r.Revision -ceq 'R11'", "$p.Revision -ceq 'R09'", "Revision='R08'"):
            self.assertIn(x,v)
        for stage in ["004","005","006","007","008","009"]:
            with self.subTest(stage=stage):
                old,s=read(f"AWX-{stage}-{prior[stage]}"),read(f"AWX-{stage}-{revision[stage]}")
                for x in ("$ready.Revision -ceq 'R11'", "$prep.Revision -ceq 'R09'", "$verified.Revision -ceq 'R08'",
                          "Revision='"+revision[stage]+"'; Status='PASS'; Step=$step",
                          "ConfigurationSHA256 -eq $cfgHash"):
                    self.assertIn(x,s)
                for no,var,rev in [(5,"storage","R04"),(6,"pr","R03"),(7,"k3s","R04"),(8,"op","R04"),(9,"app","R05")]:
                    if int(stage) >= no:
                        self.assertIn(f"${var}.Revision -ceq '{rev}'",s)
                self.assertEqual(line(old,"$GuestDigest ="),line(s,"$GuestDigest ="))
                self.assertNotRegex(s,r"\$prior\.Revision\s+-in\s+@")
        self.assertIn("$prior.Revision -ceq 'R05'",read("AWX-009-R03"))
        self.assertIn("$m.Revision -eq 'R01'",read("AWX-006-R04"))
    def test_guest_probe_preserved(self):
        old,new=read("AWX-003V-R07"),read("AWX-003V-R08")
        def probe(s): return s.split("$probe=@'\n",1)[1].split("\n'@",1)[0]
        self.assertEqual(probe(old),probe(new))
        subprocess.run(["bash","-n"],input=probe(new),text=True,check=True)
        for x in ("Check-Minimum OS-V17", "Check-Minimum OS-V18","Check-Minimum OS-V19"):
            self.assertEqual(line(old,x),line(new,x))
    def test_no_historical_revision_replacement(self):
        for x in ("AWX-002.6-12-R10","AWX-003-R08","AWX-003V-R07","AWX-004-R03","AWX-005-R02","AWX-006-R03","AWX-007-R03","AWX-008-R04","AWX-009-R02"):
            self.assertTrue((SCRIPTS / (x+".ps1")).is_file())

if __name__ == "__main__": unittest.main(verbosity=2)
