# CLIENT-017.13 — Independent publication verification R01

Date: 2026-12-30. Candidate qualification R11, launcher R08, AWX-002.3 R03.

## Source and publication

- Baseline: 3002b7fec95385f9d07049f1f4256f7e69cce390
- Published implementation commit: 6c02ef7c571b9344a64a9add86b739f352bf1a27
- Published tree: 5db7521b76db782aae8eaab2be528a9dfa11bdda
- Independently retrieved main ref, commit parent and full recursive tree: PASS. All 265 blob identities match the expected baseline plus 12 changed/new files. Exact byte readback of 11 changed files: PASS; large current-state index confirmed by independently retrieved Git blob identity.
- Independently recomputed all 57 manifest entries, 41 active component identities and 28 activity closures: PASS. 39 active non-replaced files byte-identical; earlier AWX-002.3 R02 still present and unchanged.
- Independent source-level checks: saved pointer alone cannot authorize any of 16 dependent activities; selection gate follows authenticated source/component validation and precedes dependent dispatch; immediate pre-dispatch recheck and explicit path binding; cancellation invalidates session; New cannot overwrite existing configuration or registered VM; Resume validates only existing configuration and directories; closure clears session selection when scopes change. PASS (static).
- Independent PowerShell grammar comparison: R03 no diagnostics; R08 retains the same five pre-existing third-party grammar diagnostics as R07, no additional diagnostics. Not native Windows parsing.
- Actual Git pull --rebase fixture R10 to R11 with core.autocrlf=true: PASS, all 57 declared file byte identities preserved, legacy selector remains.
- Checked 304 local customer-document references against prior snapshot: no newly broken links.

## Native qualification boundary

No native Windows PowerShell/Hyper-V execution, runtime identity fixture, actual installation, recovery or signed customer bundle qualification performed here. Existing administrative confirmation and downstream evidence requirements remain applicable. Do not execute on reference or PKI VMs. On the intended host, follow the ordinary runbook at AWX-002.3; select New or Resume explicitly and verify exact target and actual R03 PASS before AWX-002.4. If selection fails, stop and review; no deletion or policy bypass.
