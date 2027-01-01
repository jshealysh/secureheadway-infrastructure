# Secure Headway Infrastructure — AWX-CD-001A.6 Executable Recovery Integration

Revision R01 | 2026-12-28 | Approved development source candidate; offline static verification PASS; native qualification pending.

## Authority and scope

Administrator approved executable recovery integration before moving to A.7. [Approved recovery design](AWX-CD-001A.6-Independent-Recovery-Remediation-Approval-R01.md), CLIENT-014 and REL-009 unchanged. Baseline [03096c3686e37d97d9f6465f76b5f7048a11aeda](https://github.com/jshealysh/secureheadway-infrastructure/commit/03096c3686e37d97d9f6465f76b5f7048a11aeda). No dependency version or normal fresh application installation logic intentionally changed. Existing historical reference evidence and prior revisions preserved.

## Coherent source set

Immutable [source revision set 5527c7d283c6f7ed943b56f768f56884d7ede4c6](https://github.com/jshealysh/secureheadway-infrastructure/commit/5527c7d283c6f7ed943b56f768f56884d7ede4c6):

| Source | SHA-256 |
|---|---|
| [AWX-008-Guest-R05.sh](../../../installation/installation-runbook-scripts/AWX-008-Guest-R05.sh) | `4A06AD927A0FD66E07E6F10A291DF54DBD01F54327325D66D8FCB6EE134AE9FC` |
| [AWX-008-R07.ps1](../../../installation/installation-runbook-scripts/AWX-008-R07.ps1) | `5190716A0D57C0F9C8C716E1C1E50E36DA51D311AF4045642600FFF7691A704F` |
| [AWX-009-Guest-R02.sh](../../../installation/installation-runbook-scripts/AWX-009-Guest-R02.sh) | `83F6139A85751D1AE4704ECE73E00CCEA4253F21C652A7A52ECFEA7788E02F3B` |
| [AWX-009-R05.ps1](../../../installation/installation-runbook-scripts/AWX-009-R05.ps1) | `BD9F9E79A6E947BC359E0844A0C2469A8E6DDF090E714C0EC531388E9EDBB547` |
| [AWX-Recovery-R01.py](../../../installation/installation-runbook-scripts/AWX-Recovery-R01.py) | `40BFF390505AA53ADFDD107432F509A57F15D114D6F2508F98EFB2EA0B4833DB` |
| [AWX-CD-001A.6-Static.Tests.py](../../../installation/installation-runbook-scripts/tests/AWX-CD-001A.6-Static.Tests.py) | `E817AF660FE617C67AC548195580D2D9301E682423B9A77DAA0BC021BB9193C7` |

## Implemented candidate changes

- AWX-008 R07 and guest R05: explicit 64-hex recovery archive argument bound to evidence on every step. Ordinary fresh path retains native Create; recovery Step 4 uses actual completed native restore receipt and live CR/PVC/image/privacy-preserved key checks. Existing prereqs, image registry, mount, application and HTTPS checks reused. No handcrafted PASS or second fresh app creation.
- AWX-009 R05 and guest R02: coherent R07-only evidence chain, explicit receipt-bound staging and restore resource exceptions, exact recovery archive, actual key revalidation, original restart checks on the recovered target.
- Operational utility R01: explicit native backup, encrypted protected export and local GnuPG round trip, external retrieval/verification by administrator, separately authorized backup-stage cleanup, verified protected import and native restore. Existing approved PostgreSQL image used for native management and transfer; sampled source/restored record hashes and key identity checked, actual job/synthetic credential test separate. No custom SQL dump/restore, new client installer, new hardware or automatic version acquisition.
- [Recovery runbook R02](../../../operations/AWX-Recovery-Runbook.md#candidate-execution-procedure) includes exact qualification sequence, guardrails, approved objectives and failure/limitations. Installation/restart guides use this coherent revision set; archive previous A.4/A.5 guides for partial installations.

## Verification

Nine offline unittest fixtures PASS (exact archive, altered hashes, wrong versions, path traversal/duplicate/missing/absolute paths, capacity, symlink, compiled embedded Python/host guest pins, exact native restore receipt/negative identities/key/force-drop/claim guards, mode lineage). Bash syntax and Python compile PASS. Repository readback exact source text prior to main publication. No native Windows PowerShell parser available here. No actual native GnuPG prompt/key handling, signed package provenance, PostgreSQL schema/dump/import, K3s capacity/provisioner behavior, Operator backup/restore/status image observation, credential decryptability or actual restart/smoke executed. Fixture checks do not establish runtime or production readiness.

## Outstanding acceptance and decisions

- The user-approved manual recovery objectives, default frequency and two independent points are unchanged. GnuPG existing Ubuntu signed package chosen as candidate standard encrypted archive method; no unapproved package acquisition. Require independent destination/key retrieval and signed package review.
- Runtime restore retains the exact staging PVC/CR so downstream native identity verification can continue; plaintext stage retirement must be safely designed/qualified before distributing. Backup staging finalization is explicit after independently protected retrieval. Local-path capacity estimates are not quotas; measured usage and native failure paths require qualification.
- Initial test uses source/target with distinct identities, network isolation and synthetic credentials. Verify source baseline, actual native restore, sampled and selected application state, synthetic credential decryption, new target AWX-009 and unchanged AWX-010. No destruction of reference. Actual RPO/RTO and source/target resource cleanup not demonstrated.
- Proceed to A.7 final verification remediation in development while preserving runtime gates; A.8 cumulative readback then AWX-CD-001B isolated clean install and recovery qualification, AWX-CD-002 independent packaging/release qualification. Never mark operational recovery or customer bundle ready from this source checkpoint.
