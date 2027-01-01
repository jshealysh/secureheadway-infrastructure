# Secure Headway Infrastructure — AWX-CD-001A.3
## New Host Preparation Remediation — Implementation Record

Revision R01 | 2026-12-27 | Development source remediation; clean Windows qualification pending

### 1. Authorization and baseline

Administrator accepted the proposed work for today: implement AWX-CD-001A.3, publish and independently verify, then stop at AWX-CD-001A.4. Review R01 identified CD-F04.1–04.4. Baseline `a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094` (AWX-CD-001A.2); preserve rejected CD-F02.2 / CD-F03.3, the existing reference installation and its historical evidence. No host or VM changes, no installer execution, no database change, no packaging or Ansible work in this activity.

### 2. Implemented scope

| ID | Implemented correction | Existing compliant path |
|---|---|---|
| CD-F04.1 | Host guide clarifies conditional native Hyper-V enablement, separate restart authorization and post-restart verification; VBS-only/full-Hyper-V-disabled state explicitly stops for review. | AWX-001.4 R01 and AWX-001.5 R01 unchanged; no unnecessary restart. |
| CD-F04.2 | Host guide provides conditional native external switch creation before AWX-001.6 continuation, using customer NIC/name and explicit management sharing, recovery access and connectivity verification. | AWX-001.6 R02 unchanged; reuse existing suitable switch. No RDP-only adapter binding change, no automated network mutation. |
| CD-F04.3 | Ubuntu guide completes conditional approved Git installer selection, download, SHA-256, Windows Authenticode, expected publisher, timestamp, separate native interactive installation/upgrade, exit code and R02 READY recheck. | Existing trusted READY installation reused; no auto install/downgrade/repair. |
| CD-F04.4 | R11 seed preparation uses equivalent candidate discovery and explicit GitExecutablePath as preceding Git readiness/ISO steps, local/fixed/reparse/layout and static/runtime version checks, same distribution's OpenSSL and restricted child PATH. The customer's GIT-V02 path is set once as a session variable and reused in each documented invocation; no new persistent configuration schema. | Standard path is a recommended default, not a constraint; supported trusted custom path can be selected, ambiguous/absent/invalid path fails. |

Git for Windows release API retrieved official tag `v2.56.1.windows.2`, asset `Git-2.56.1.2-64-bit.exe`, size 75,244,576 bytes, digest `4666C08263A3D9E2B2631CC27A4B4B4FAC67CE9815470B8FE10219DC09BD8B1F`. URL https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/Git-2.56.1.2-64-bit.exe. The expected publisher Johannes Schindelin is the proposed identity corroborated by public hash-specific certificate evidence; actual Windows signature and timestamp verification, installer authenticity and current security suitability remain pending. The existing approved version minimum is unchanged. The actual binary was not downloaded or executed. Failure to substantiate any requirement stops installation. AWX-CD-001A.4 will review upstream dependency availability and authenticity/security suitability without changing pins automatically.

### 3. Exact revision set and provenance

Source commit [`e44a2fc6994f1d0a042bdbe683e11c9a52a008ef`](https://github.com/jshealysh/secureheadway-infrastructure/commit/e44a2fc6994f1d0a042bdbe683e11c9a52a008ef). All nine new PowerShell scripts are additions; earlier sources are unchanged. The eight dependent revisions are required by the existing exact evidence-version gates, not changes to guest configuration or capacity logic. AWX-003C R02 and reset R03 do not enforce the changed revision number and are retained; reset compatibility remains unqualified. Guest payloads are unchanged. All relevant runbook launchers use this immutable commit and SHA-256, with native parsing and pre-execution hash check retained.

| Script | SHA-256 |
|---|---|
| [AWX-002.6-12-R11.ps1](../../../installation/installation-runbook-scripts/AWX-002.6-12-R11.ps1) | `B5AA7D001DB3A5C39EC66CED67607077ABC0FA451CA17431251DB94B71C475BB` |
| [AWX-003-R09.ps1](../../../installation/installation-runbook-scripts/AWX-003-R09.ps1) | `B0FC791ED0FD24B5A1425CA11DCDFBEABE79A5F493265D6EF3F8C6970F12C337` |
| [AWX-003V-R08.ps1](../../../installation/installation-runbook-scripts/AWX-003V-R08.ps1) | `9793624B69E2E7686EF93814C73A3A99FB8014AACEF98E2FC5C65CF7B5A107AE` |
| [AWX-004-R04.ps1](../../../installation/installation-runbook-scripts/AWX-004-R04.ps1) | `74E6852AC0D4815378087456BC98ED222D9BDCBFA2D7172F8748B1AC34F01023` |
| [AWX-005-R03.ps1](../../../installation/installation-runbook-scripts/AWX-005-R03.ps1) | `B8BC1236E1D903D819F922E83B4B6E41CD83D66CBB62351A895CCC8A6156B648` |
| [AWX-006-R04.ps1](../../../installation/installation-runbook-scripts/AWX-006-R04.ps1) | `F4414FCCDB18A36529FC467342FACCEEF4940052ABBE872D09EBB10B04E2C6B7` |
| [AWX-007-R04.ps1](../../../installation/installation-runbook-scripts/AWX-007-R04.ps1) | `A076480110CB066FAD498821844605BDA75B45CF243B89392F82A5E99E1A84BE` |
| [AWX-008-R05.ps1](../../../installation/installation-runbook-scripts/AWX-008-R05.ps1) | `D4EA2AFBA6117652CDE2DF39CECD6936A9052CEC04CD82F8081C8785158E3FFF` |
| [AWX-009-R03.ps1](../../../installation/installation-runbook-scripts/AWX-009-R03.ps1) | `90A4802015A722A02BA8CF12EF13D9B8541DD322D866AFF6839E566D8F0701EB` |

[Historical A.2 runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Installation-Runbook.md) for A.2 partial installations; use earlier compatible archived runbook for reference evidence. Never mix lineages. Implementation uses the established development GitHub retrieval model; AWX-CD-002 replaces it with the independent release resolver.

### 4. Verification performed before publication

- Five offline source-contract tests PASS: identical readiness discovery prefix, selected path/layout/version/companion OpenSSL guards, unchanged accepted sizing/seed logic, compatible exact evidence lineage and unchanged guest payload digest pins, retained historical scripts and guest probe parsing. [Test](../../../installation/installation-runbook-scripts/tests/AWX-CD-001A.3-Static.Tests.py).
- Embedded guest Bash probe extracted and `bash -n` PASS.
- Nine new launchers' immutable source commit, filename and SHA-256 matched the staged script bytes.
- Source-level checks passed for conditional new host instructions, external switch recovery constraints, four Git path pass-throughs and verification-before-installer-launch ordering.
- Source blob Git identities independently calculated and matched creation receipts. Prior revision files retained. Full native PowerShell 5.1 parser and Windows/Hyper-V/installer/seed and downstream end-to-end runtime were **not executed** in this environment; Windows parser remains required on each invocation.
- No host changes or reference VM execution. No runtime PASS claimed. CD-A3-V02/V03/V05/V06/V08/V09/V10 and all clean regression/runtime cases remain qualification work. A VBS-only hypervisor state is a documented stop/manual review, not universal fresh-host compatibility; qualify safely and remediate only if justified, without disabling security.

### 5. Continuation

**AWX-CD-001A.4 — Pinned External Dependency Remediation** is next. Review upstream availability, provenance, integrity and appropriate compatibility/security checks for the approved Ubuntu, Git, K3s, AWX Operator, AWX images/database/Redis and NGINX dependencies; explicit approval for pin changes, no automatic newest fallback. Preserve reference infrastructure. Then remaining A.5–A.8, AWX-CD-001B qualification, and AWX-CD-002 independent client packaging. No client-release readiness claimed. A release bundle will be tested without access to Secure Headway's development repository or pre-existing AWX/Ansible/PKI.
