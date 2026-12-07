# AWX clean-rebuild verification — ubuntu-awx-02

Status: NOT STARTED. No clean-rebuild PASS or requirement closure claimed. [Validation register](Clean-Rebuild-Validation-Register.md) remains authoritative for requirement dispositions. Historical results are preserved in [implementation history](../documentation/history/AWX-Implementation-History.md); they are not new VM evidence.

For each authorized step record stable ID/revision, target, UTC timestamp, approved inputs, actual sanitized BEGIN/END output, exit status, independent PASS/FAIL, finding disposition, acceptance and commit. Stop dependents on failure. Preserve exact executed revisions separately. Required gates include media, VM/OS, storage, prerequisites, K3s provenance/readiness, operator, AWX application/access, persistence, recovery, controller smoke test and final acceptance. All 28 open rebuild requirements and seven Appendix F findings remain unchanged.

## Approved continuation — 2026-12-06

The user approved incremental customer-facing manual installation from a suitable unconfigured Windows host, targeting ubuntu-awx-02. ubuntu-awx-01 is protected research only, never an installation prerequisite. The governing DOC-SEP-001–033 requirements and execution order are in the Implementation Approach and Documentation Framework Design (2026-12-06 sections). Earlier full-migration-before-research sequencing is superseded. Start AWX-001 infrastructure planning and read-only Windows/Hyper-V host health research; publish approved installation scripts in the runbook and retrieve exact immutable revisions before execution. Record commit, revision, extracted script SHA-256, actual evidence and independent verification. Fresh-host branches not exercised remain untested. No execution authorized yet; no requirements closed. Ansible and reproducible infrastructure automation remain deferred.

## Approved customer/internal separation — DOC-SEP-034–040 (2026-12-06)

- DOC-SEP-034: Internal research may inspect an existing reference VM.
- DOC-SEP-035: Customer installation must never depend on an existing AWX VM.
- DOC-SEP-036: Distinguish internal research from customer installation and verification scripts.
- DOC-SEP-037: Translate research into complete independently executable customer procedures.
- DOC-SEP-038: Customer verification operates on the customer's environment at the appropriate installation stage.
- DOC-SEP-039: Do not publish private implementation issues or diagnostic evidence in customer-facing documentation.
- DOC-SEP-040: Final acceptance requires a complete installation using only published customer procedures and documented prerequisites.

Customer hardware guide: documentation/installation/AWX-Hardware-Verification.md (commit 3b9dfeeb17d1f9456442ca78d354f89ff6848625). Public research navigation stub: documentation/research/AWX-Implementation-Research.md (commit 7be74f7098e7d79262c1a4fd66daaa22d9b95eba). Internal reference research and private evidence must remain outside the public repository. Existing historical documents and Git history require separate private archival and disclosure review; no history rewrite authorized or performed. No infrastructure changes, acceptance closure or execution authorization implied. Customer hardware scripts are adapted candidates, not exact executed bytes.

## AWX-001.2 R01 — Acceptance disposition (2026-12-06)

Existing-host path formally accepted by administrator. Approved script source commit: 12c79ea2cc4b980e05d824bfbd5b9b8429242712. Extracted fenced body SHA-256 (UTF-8 without BOM, LF, no final newline): 5AF58946EBA9433DC3D9BBCF47C7CD3B101D5ADFF209D951C24D9D2AFFDE35ED. Independent source extraction and checksum comparison passed; administrator confirmed pre-execution verification. Existing-host automated checks passed. Fresh-host and negative paths remain untested. No claim of full clean-rebuild acceptance or operational Hyper-V validation. Private host outputs and maintenance details excluded.

Customer acceptance criteria:

| ID | Required verification | Existing-host disposition |
|---|---|---|
| OS-V01 | Confirm intended physical host | PASS (administrator confirmation) |
| OS-V02 | Administrative privileges | PASS |
| OS-V03 | Windows PowerShell compatibility | PASS |
| OS-V04 | Windows OS family | PASS |
| OS-V05 | Edition within guide scope | PASS |
| OS-V06 | Supported servicing lifecycle | Accepted (prior lifecycle review; customer must independently check current Microsoft information) |
| OS-V07 | x86-64 architecture | PASS |
| OS-V08 | Hyper-V feature state | PASS |
| OS-V09 | Common servicing restart indicators | PASS |
| OS-V10 | Windows Update status | PASS (administrator confirmation) |
| OS-V11 | Overall existing-host prerequisite acceptance | Accepted |

Customers must explicitly check Settings > Windows Update, review applicable updates, compare their installed build with Microsoft's current release information, and resolve outstanding required updates/restarts before acceptance. A false restart indicator does not establish patch currency. Review driver applicability separately; maintenance and restarts require separate authorization. After maintenance repeat the approved prerequisite checks. A restore point is not a VM/data backup. Use https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information and https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro for current lifecycle information. Do not hardcode lifecycle dates. Record private evidence locally. Existing 28 rebuild requirements remain unchanged.

## Approved restricted installation architecture — 2026-12-06

DOC-SEP-042–058 approved; full requirements in [Implementation Approach](https://github.com/jshealysh/secureheadway-infrastructure/blob/a5efe862e293d47fd4d4b6e10a8ed42f565a7858/documentation/SecureHeadway-Ansible-AWX-Implementation-Approach.md). Applies only to customer-facing manual ubuntu-awx-02 installation documents. Supersedes embedded executable/extracted-body requirements for migrated procedures: Markdown invocation supplies validated environment parameters to unchanged standalone executable retrieved from immutable approved commit/path and verified against published SHA-256. Record invocation revision, executable revision, commit/path, digest, private approved parameters and actual verification evidence separately. Existing acceptance evidence remains historical for its exact revision. Internal discovery/research/environment-specific diagnostics excluded and remain private under existing controls; Ansible separately designed later. No execution, requirement closure or transition authorized. Migration and runtime validation pending.

## AWX-001.2 standalone migration checkpoint — 2026-12-06

DOC-SEP-042–058 first migration: executable AWX-001.2 R02 at documentation/installation/installation-runbook-scripts/AWX-001.2-R02.ps1, immutable commit df94d9b350b355cfbadcef1fac878afab32b16a6, SHA-256 66D142C16D2D4E3696A64409DF0C48D084B1D0CFD2B1CEE1FFC127A1C3D49146. Runbook invocation AWX-001.2.1 R01 at commit 683e4a620389bd252ae866b785345de34a10210e. Exact retrieved executable and runbook content verified; historical R01 acceptance text unchanged. R02 adds mandatory ExpectedComputerName guard; all original OS checks retained. Invocation verifies target/elevation/shell, immutable download, checksum, syntax, explicit approval and immediate pre-execution rehash. Runtime and Windows PowerShell syntax validation not performed in this publication session. R01 existing-host acceptance preserved for exact tested revision only. R02 candidate pending review and separate runtime authorization; no requirement closure, infrastructure execution or Ansible work. First associated directory established by real script file. Next: review migrated procedure, authorize validation separately; AWX-001.3 and optional customer diagnostic migrations pending.

## 2026-12-07 — Approved non-interactive manual installation checkpoint

DOC-SEP-059–068 approved, exclusively customer-facing manual ubuntu-awx-02 installation; internal discovery and Ansible excluded. Full requirements in Implementation Approach e954ebd2c60c63f55d3568def85640ee74781d02 and Framework 45ce96c34a57948f6c1945273a66e715484d6a9c; hardware guide e8629ac05f937e518fd4b275cabed01474e0436f. Runbook 14b5da4b2e4bf604f574d4cb44fde9eaeea64ecc contains AWX-001.2.2 R01 customer caller and parameter acquisition instructions. Associated files in documentation/installation/installation-runbook-scripts:

| Revision | Immutable commit | SHA-256 |
|---|---|---|
| AWX-001.2 R03 | 0a9c258a69a5d60d989382c2f1eb6a8a63530703 | 612376D707D3C5E90826E27C65FCDAC41B1ED7743D422EF11876148E713B6F2A |
| AWX-001.2.1 R02 | b6666b6c91b242d6421724e43904ae66f0228aaf | 49E432711186BF0CEA45B20B638090B26D7365702BD11A48103811DDD53D3F40 |

All six publication contents independently retrieved and matched; script hashes computed from retrieved exact ASCII-compatible UTF-8 text. R01 acceptance unchanged; R02 executable and R01 invocation superseded candidates retained. Required name supplied explicitly, missing name fails without mandatory binding prompt. Approval defaults false; reject non-Boolean values rather than coercion. Preparation calls verified invocation but not OS inventory; execution requires separate external approval and repeats integrity/syntax checks. Record both immutable sources/digests, three revisions, mode, approved private inputs and actual outputs. No scripts executed, no Windows parser or runtime validation performed, no infrastructure changes, no requirement closure. Next: review and separately authorize preparation validation, then execution validation and acceptance. AWX-001.3 and optional customer diagnostic migrations pending. Historical cross-reference audit/private archive pending.
