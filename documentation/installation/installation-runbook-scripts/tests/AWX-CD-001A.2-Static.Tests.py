#!/usr/bin/env python3
"""Offline source-contract checks, not PowerShell parsing or host/guest execution."""
from pathlib import Path
import re
import subprocess
import unittest

SCRIPTS = Path(__file__).resolve().parent.parent

def read(name):
    return (SCRIPTS / (name + ".ps1")).read_text(encoding="utf-8-sig")

def line(source, fragment):
    lines = [s.strip() for s in source.splitlines() if fragment in s]
    if len(lines) != 1:
        raise AssertionError((fragment, len(lines)))
    return lines[0]

class RemediationContracts(unittest.TestCase):
    def test_host_discovery(self):
        old, new = read("AWX-001.6-R01"), read("AWX-001.6-R02")
        self.assertNotIn("ubuntu-awx-02", new)
        self.assertNotIn("Proposed VM name already exists", new)
        for token in ("$minRamGiB = 8", "$minReserveGiB = 1",
                      "$free -lt ($minRamGiB + $minReserveGiB)",
                      "$free -lt ($ramGiB + $reserveGiB)", "$external.Count -eq 0"):
            self.assertIn(token, new)
        for token in ("$diskGiB = 120", "80 OS + 40 database"):
            self.assertEqual(line(old, token), line(new, token))
        self.assertNotRegex(new, r"(?im)^\s*(?:New|Set|Remove|Start|Stop|Add)-VM\w*\b")

    def test_configuration(self):
        old, new = read("AWX-002.6-12-R09"), read("AWX-002.6-12-R10")
        for token in ("$cpu -lt 4 -or $freeGiB -lt 9",
                      "ProcessorCount 4) 4 $cpu", "StartupMemoryGiB 12) 8 ($freeGiB-1)",
                      "HostReserveGiB 8) 1 ($freeGiB-$memory)", "$Min -gt $Max",
                      "$suggestion=''", "Ask $Prompt $suggestion",
                      "Revision='R10'", "VM already exists"):
            self.assertIn(token, new)
        for token in ("Database disk GiB", "OS disk GiB", "Insufficient available RAM including reserve."):
            self.assertEqual(line(old, token), line(new, token))
        self.assertNotIn("StartupMemoryGiB 12) 12", new)
        self.assertNotIn("OSDiskCapacityGiB 80) 80", new)

    def test_provisioning(self):
        old, new = read("AWX-003-R07"), read("AWX-003-R08")
        for token in ("$ready.Revision -cne 'R10'", "$cpu -lt 4",
                      "$ram -lt 8 -or $reserve -lt 1", "Revision='R08'",
                      "Insufficient available host memory", "VM already exists"):
            self.assertIn(token, new)
        self.assertEqual(line(old, "$dbSize -lt 10"), line(new, "$dbSize -lt 10"))

    def test_guest_capacity_and_protected_evidence(self):
        source = read("AWX-003V-R07")
        for token in ("$r.Revision -ceq 'R10'", "$p.Revision -ceq 'R08'",
                      "Check-Minimum OS-V17 'Guest online logical processors' 4",
                      "Check-Minimum OS-V18 'Guest-visible total memory' 8388608",
                      "Check-Minimum OS-V19 'Root filesystem available space' 16106127360",
                      "(1..19 | ForEach-Object", "Measurement unavailable or malformed",
                      "Revision='R07'", "if(!$ok)"):
            self.assertIn(token, source)
        self.assertLess(source.index("if(!$ok)"), source.index("$report=Join-Path $vd"))
        probe = source.split("$probe=@'\n", 1)[1].split("\n'@", 1)[0]
        subprocess.run(["bash", "-n"], input=probe, text=True, check=True)
        for key in ("cpucount", "memtotal", "rootfree"):
            self.assertIn("printf '" + key + "=%s", probe)

    def test_explicit_fresh_lineage_and_unchanged_guests(self):
        revisions = (("004", "R02", "R03"), ("005", "R01", "R02"),
                     ("006", "R02", "R03"), ("007", "R02", "R03"),
                     ("008", "R03", "R04"), ("009", "R01", "R02"))
        for stage, before, after in revisions:
            with self.subTest(stage=stage):
                old, new = read(f"AWX-{stage}-{before}"), read(f"AWX-{stage}-{after}")
                for token in ("$ready.Revision -ceq 'R10'", "$prep.Revision -ceq 'R08'",
                              "$verified.Revision -ceq 'R07'", f"Revision='{after}'; Status='PASS'; Step=$step",
                              "ConfigurationSHA256 -eq $cfgHash"):
                    self.assertIn(token, new)
                self.assertEqual(line(old, "$GuestDigest ="), line(new, "$GuestDigest ="))
                for no, req in ((5, "$storage.Revision -ceq 'R03'"),
                                (6, "$pr.Revision -ceq 'R02'"),
                                (7, "$k3s.Revision -ceq 'R03'"),
                                (8, "$op.Revision -ceq 'R03'"),
                                (9, "$app.Revision -ceq 'R04'")):
                    if int(stage) >= no:
                        self.assertIn(req, new)
                self.assertNotRegex(new, r"\$prior\.Revision\s+-in\s+@")
        self.assertEqual(line(read("AWX-004-R02"), "$dbBytes -ge 10GB"),
                         line(read("AWX-004-R03"), "$dbBytes -ge 10GB"))
        self.assertEqual(line(read("AWX-006-R02"), "$dbBytes -ge 100GB"),
                         line(read("AWX-006-R03"), "$dbBytes -ge 100GB"))
        self.assertEqual(line(read("AWX-006-R02"), "$m.Revision -eq 'R01'"),
                         line(read("AWX-006-R03"), "$m.Revision -eq 'R01'"))
        self.assertIn("$pendingRecord.Revision -ceq 'R03'", read("AWX-006-R03"))
        self.assertIn("$pendingRecord.Revision -ceq 'R03'", read("AWX-007-R03"))
        self.assertIn("No automatic recovery for this fresh-install revision", read("AWX-008-R04"))
        self.assertNotIn("$recoverHttps", read("AWX-008-R04"))
        self.assertIn("$p.Revision -ceq 'R02'", read("AWX-009-R02"))

if __name__ == "__main__":
    unittest.main(verbosity=2)
