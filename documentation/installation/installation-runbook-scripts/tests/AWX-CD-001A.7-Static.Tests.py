"""Offline tests; not a substitute for Windows PowerShell/Hyper-V/AWX execution.
Run from installation-runbook-scripts/tests, or pass directory via AWX_A7_SOURCE.
"""
import hashlib
import importlib.util
import os
import pathlib
import unittest

ROOT = pathlib.Path(os.environ.get("AWX_A7_SOURCE", pathlib.Path(__file__).resolve().parent.parent))
HOST = ROOT / "AWX-011-012-R01.ps1"
PROBE = ROOT / "AWX-011-Guest-R01.py"
LIB = ROOT / "AWX-009-Guest-R02.sh"
SPEC = importlib.util.spec_from_file_location("awx011_probe", PROBE)
probe = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(probe)

class StaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.raw = LIB.read_bytes()
        cls.host = HOST.read_text()
        cls.source = PROBE.read_text()
        cls.checks = probe.load_checks(cls.raw)

    def test_exact_library_excludes_stage_entrypoint(self):
        self.assertNotIn("main009", self.checks)
        for fn in ("check_cluster", "app_check", "verify_operator", "database_fingerprint", "verify_https", "recovery_proof"):
            self.assertTrue(callable(self.checks[fn]))

    def test_modified_library_rejected_before_execution(self):
        with self.assertRaisesRegex(RuntimeError, "hash differs"):
            probe.load_checks(self.raw + b"\n")
        with self.assertRaisesRegex(RuntimeError, "hash differs"):
            probe.load_checks(b"print('not approved')")

    def test_host_pins_exact_guest_bytes(self):
        for f in (PROBE, LIB):
            self.assertIn(hashlib.sha256(f.read_bytes()).hexdigest().upper(), self.host)

    def test_database_identity_readonly_fixture_allows_active_jobs(self):
        # The actual approved read-only fingerprint helper accepts activity
        # after smoke; the restart-only idle rule is not replayed.
        raw='{"read_only":"on","major":15,"database_oid":"16390","administrator":[1,"2026-12-01"],"migrations":[[1,"main","initial","2026-12-01"]],"active_jobs":2}'
        value=self.checks["fingerprint"]("Database system identifier: 42",raw,False)
        self.assertEqual(value["system_identifier"], "42")
        with self.assertRaisesRegex(RuntimeError,"running jobs"):
            self.checks["fingerprint"]("Database system identifier: 42",raw,True)
        with self.assertRaisesRegex(RuntimeError,"read-only"):
            self.checks["fingerprint"]("Database system identifier: 42",raw.replace('"on"','"off"'),False)

    def test_historical_restart_not_replayed(self):
        self.assertNotIn("Stop-VM", self.host)
        self.assertNotIn("Start-VM", self.host)
        self.assertNotIn("main009()", self.source.split("def observe",1)[1])
        self.assertIn('v["database_fingerprint"](False)',self.source)
        self.assertIn('("system_identifier", "database_oid")',self.source)
        self.assertIn("CompareDatabase $previous.Guest.database $e.Guest.database",self.host)

    def test_mutation_scoped_and_confirmed_source_contract(self):
        lines=[l.strip() for l in self.host.splitlines() if "SetEnvironmentVariable(" in l]
        self.assertEqual(lines,[
            "if($beforeUser){[Environment]::SetEnvironmentVariable($pointer,$null,'User')}",
            "if($beforeProcess){[Environment]::SetEnvironmentVariable($pointer,$null,'Process')}"
        ])
        action=self.host.index("if($decision -eq 'CONFIRMED')")
        self.assertLess(self.host.index("Remove only these installation pointers (Y/N)"),action)
        self.assertLess(action,self.host.index("SetEnvironmentVariable("))
        self.assertIn("Pointers changed during confirmation.",self.host)
        self.assertIn("REVIEW_REQUIRED",self.host)

    def test_evidence_contract_and_host_only_exceptions(self):
        self.assertIn("Stages=@('baseline','','discover','partition','format','mount','verify')",self.host)
        self.assertIn("Stages=@('baseline','','install','dependency','start','storage','verify')",self.host)
        for phrase in ("Prior final evidence bytes differ","Unresolved pending marker","Prior verification is incomplete","Downloaded job stdout hash differs","Smoke recap is not a clean localhost-only success"):
            self.assertIn(phrase,self.host)

    def test_recovery_branch_uses_existing_native_receipt(self):
        self.assertIn('v["recovery_proof"](vm, app["recovery_archive"])',self.source)
        self.assertIn("RETAINED_FOR_VERIFICATION",self.source)
        self.assertIn("Applicable native recovery observations missing or wrong archive.",self.host)

    def test_existing_ssh_security_retained(self):
        self.assertIn("StrictHostKeyChecking=yes",self.host)
        self.assertIn("UpdateHostKeys=no",self.host)
        self.assertNotIn("StrictHostKeyChecking=no", self.host)
        self.assertIn("os.O_NOFOLLOW",self.host)
        self.assertIn("os.O_EXCL",self.source)

if __name__ == "__main__":
    unittest.main(verbosity=2)
