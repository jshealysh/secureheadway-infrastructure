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

## Approved automatic parameter discovery — DOC-SEP-069–074 (2026-12-07)

| ID | Requirement |
|---|---|
| DOC-SEP-069 | Automatically discover values whenever technically feasible, reliable and safe. |
| DOC-SEP-070 | Avoid manual entry of safely discoverable values. |
| DOC-SEP-071 | Document acquisition, interpretation and validation of discovered values. |
| DOC-SEP-072 | Distinguish automatically discovered, customer-configured and explicitly approved values. |
| DOC-SEP-073 | Retain independent target verification for destructive and configuration-changing operations. |
| DOC-SEP-074 | Limit to customer-facing manual AWX installation procedures. |

Read-only local inventory uses observed NetBIOS name, not independent target proof; administrator confirms physical identity. No manually entered host IP/name. Lookback defaults 7 days, bounded integer 1–30; approval defaults Boolean false. DOC-SEP-059–068 remain. No internal discovery or Ansible changes. Current runbook 994b13af35c035af91f1d1629f08ba0422294fa5 (two caller blocks); hardware guide e9206fb51a7bff4cab2d754e008f1d70b2df739a (one caller block). Six standalone files independently retrieved with exact content matches:

| Revision | Commit | SHA-256 |
|---|---|---|
| AWX-001.2 R04 | 9a370e36aa160045bba3eb9fc23959a22aa34540 | 1BBBB58F7010CAFE3C12FBC5AAB6DB2B6CC5DF1025F0BE015C13B839C163949B |
| AWX-001.2.1 R03 | 65e42b0362e280492b8a08fa03e216cb11a4b96b | 7108EE058A0C0813E1D52A4273A35300361F395784671D5F76DFD0BDF231F7FA |
| AWX-001.3.4 R03 | a1d4b4ca258893484b322f3960cee02b15fc15f9 | 54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3 |
| AWX-001.3.3 R03 | 9a5609273b6c8ef86608dde30134a88645129e50 | 4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D |
| AWX-001.1.1 R02 | 10d4129580bc1164bbdde8aa3fcced705b0fda2c | 336708EBAE9E0F47B1C0AFEC1444D7A40B94F662DA8AE3DF3FB645358AD9B5CB |
| AWX-001.1.1.1 R01 | fe731a7cfc0b7cb17b057d8251b9c994d11c38a8 | 8A73F3BFC80BDF4B8FB3B0EDB50BB279A0C2334680F7BED5E4BADA017D49DBB3 |

Caller revisions AWX-001.2.2 R02, AWX-001.3.5 R03, AWX-001.1.1.2 R01. Prior sources preserved in Git history. Validation sequence OS, inventory, optional diagnostic (included in planned validation), cumulative review, formal acceptance. Separate authorization for preparation and execution of each; no blanket approval. No scripts executed or Windows parser validation performed. No requirement closure. Historical cross-reference audit/private archive remain pending.

## 2026-12-07 — AWX-001.2 preparation-mode acceptance

Administrator formally accepted PREP-V01–15 (15 PASS, 0 FAIL), including independent physical host confirmation. Existing Windows host preparation evidence: AWX-001.2.2 R02 caller and AWX-001.2.1 R03 invocation both PREPARATION PASS; automatic NetBIOS discovery and propagation verified; Boolean approval false; immutable invocation commit 65e42b0362e280492b8a08fa03e216cb11a4b96b SHA-256 7108EE058A0C0813E1D52A4273A35300361F395784671D5F76DFD0BDF231F7FA and executable commit 9a370e36aa160045bba3eb9fc23959a22aa34540 SHA-256 1BBBB58F7010CAFE3C12FBC5AAB6DB2B6CC5DF1025F0BE015C13B839C163949B matched actual reported hashes. Both PowerShell syntax checks passed. Executable execution NOT PERFORMED; no executable BEGIN marker or unexpected error reported. PREP-V01–15 respectively cover physical identity, shell/elevation, discovery, false approval, invocation source/hash/syntax, propagation, executable source/hash/syntax, non-execution, invocation and caller preparation status, and absence of unexpected errors/prompts in reported evidence. Private host details and local paths excluded. Administrator separately authorized AWX-001.2 execution mode only; rerun current caller with Boolean true after reviewing publication. Runtime inventory, fresh-host and negative-path validation remain pending; no original rebuild requirement closure. No infrastructure changes or subsequent step authorization.

## 2026-12-07 — AWX-001.2 R04 existing-host execution acceptance

Administrator formally accepted OS-V01–11 for the existing-host path, retaining prior servicing acceptance for OS-V06 and OS-V10; current patch currency and lifecycle were not independently re-established by this execution. PREP-V01–15 previously accepted. Actual reported execution: AWX-001.2.2 R02 and AWX-001.2.1 R03 EXECUTION PASS; AWX-001.2 R04 PASS. Both immutable source references and reported SHA-256 values matched the published baselines; both syntax checks and pre-execution integrity passed. Automatic local name discovery, parameter propagation and Boolean true execution path verified. OS family, edition, architecture, elevation, shell, feature state and common restart indicators passed. Manual servicing and identity review remains required for customers. No unexpected errors reported. Private host identity, build, paths, maintenance and hardware details excluded. Fresh-host and negative-path tests remain pending; no operational Hyper-V readiness or original clean-rebuild requirement closure implied. Administrator authorized AWX-001.3 preparation only, using caller AWX-001.3.5 R03, invocation AWX-001.3.3 R03 and executable AWX-001.3.4 R03, Boolean false and default seven-day lookback. Inventory execution not authorized.

## 2026-12-07 — AWX-001.3 R03 preparation acceptance and R04 caller correction

Administrator formally accepted PREP-V01–17 (17 PASS, 0 FAIL) for caller AWX-001.3.5 R03, invocation AWX-001.3.3 R03 and executable AWX-001.3.4 R03. Prior independent physical host confirmation retained; automatic name discovery, Boolean false and seven-day integer lookback propagated successfully. Immutable invocation commit 9a5609273b6c8ef86608dde30134a88645129e50 SHA-256 4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D and executable commit a1d4b4ca258893484b322f3960cee02b15fc15f9 SHA-256 54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3 matched reported values. Both syntax checks passed; both outer markers PREPARATION PASS; inventory NOT PERFORMED. PREP-V16 verifies bounded default seven-day interval; PREP-V17 verifies propagation to invocation. PREP-V01–15 retain prior definitions, with hardware inventory as the protected executable. No unexpected errors or prompts reported. Private evidence excluded.

Approved R04 caller corrects section 6 comment from both values to all three values and updates caller heading, header and BEGIN/END identifiers only. R03 evidence remains accepted for that revision; historical runbook commit 7e44ab24e16f83d7e6248a2a8b509ab2587948db preserves R03. Both standalone R03 files remain unchanged. R04 preparation authorized with Boolean false and default seven-day lookback; repeat PREP-V01–17 before separate inventory execution authorization. HW-H01–08, fresh-host and negative-path validation remain pending for current procedure. No original rebuild requirement closure or infrastructure changes.

Corrected runbook publication: 439a0b54b46f7edf8ef821b71842ab78d20d083a.

## 2026-12-07 — AWX-001.3.5 R04 preparation acceptance

Administrator formally accepted PREP-V01–17 (17 PASS, 0 FAIL) and closure of the caller comment discrepancy. R04 caller and unchanged AWX-001.3.3 R03 invocation reported PREPARATION PASS; AWX-001.3.4 R03 inventory NOT PERFORMED. Prior physical host confirmation retained. Automatic name discovery, Boolean false and seven-day lookback propagation verified. Reported invocation commit 9a5609273b6c8ef86608dde30134a88645129e50 SHA-256 4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D and executable commit a1d4b4ca258893484b322f3960cee02b15fc15f9 SHA-256 54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3 matched published baselines; both syntax checks passed. No unexpected errors or prompts reported. R03 historical acceptance preserved. Private evidence excluded. Administrator separately authorized read-only inventory execution using R04 caller with Boolean true and seven-day lookback. Published safe default remains false. HW-H01–08 runtime acceptance, fresh-host and negative-path validation remain pending. No original rebuild requirement closure or infrastructure changes authorized.

## 2026-12-07 — AWX-001.3 existing-host execution acceptance

Administrator formally accepted HW-H01–08: HW-H01–06 PASS, HW-H07 conditional readiness accepted for local development/testing with concurrent workload management and review of hardware event recurrence, HW-H08 administrator acceptance complete. AWX-001.3.5 R04 caller and AWX-001.3.3 R03 invocation EXECUTION PASS; AWX-001.3.4 R03 executable PASS. Both immutable source references and reported digests matched published baselines; syntax and pre-execution integrity passed; automatic name, Boolean true and seven-day interval propagated. Collection success is not hardware stability certification. Actual host identity, inventory, event counts, incident details and paths remain private. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources. Final VM storage placement, direct virtualization verification, fresh-host and negative-path testing remain pending. No original rebuild requirement closure. Administrator authorized AWX-001.1.1 preparation only. Source review identified caller AWX-001.1.1.2 R01 section 6 comment incorrectly describing two rather than three parameters; preparation held pending approved revision correction. Standalone invocation R01 and executable R02 unchanged. No diagnostic execution or infrastructure changes authorized.

## 2026-12-07 — AWX-001.1.1.2 R02 caller correction

Administrator approved SRC-V01–18 and the comment correction. Caller heading, header and BEGIN/END identifiers advance to R02; section 6 now accurately describes all three parameters. No executable logic changes. Historical R01 guide preserved at commit 0e4e254a56b65129fc35e7420cacf2a37081c39e. Standalone invocation AWX-001.1.1.1 R01 (fe731a7cfc0b7cb17b057d8251b9c994d11c38a8) and executable AWX-001.1.1 R02 (10d4129580bc1164bbdde8aa3fcced705b0fda2c) remain unchanged. Preparation-only validation authorized with Boolean false and integer seven-day lookback; runtime evidence and formal acceptance pending. No diagnostic execution or infrastructure changes authorized. SRC-V01–17 passed prior static review; SRC-V18 caller comment correction subject to publication verification. Historical status descriptions remain subject to cumulative reconciliation. Private evidence excluded.

Corrected guide publication: 10268911536cbb5b6d2010da7a38d22304ee2a6a; independently retrieved content and blob matched. SRC-V18 identified caller comment discrepancy corrected; static review 18/18 for scoped checks, not runtime acceptance.

## 2026-12-07 — AWX-001.1.1.2 R02 preparation acceptance

Administrator formally accepted SRC-V01–18, PREP-V01–17 and resolution of the caller comment discrepancy. Both outer scripts reported PREPARATION PASS; diagnostic executable NOT PERFORMED. Prior physical host confirmation retained. Automatic name discovery, Boolean false and seven-day integer lookback propagation verified. Invocation commit fe731a7cfc0b7cb17b057d8251b9c994d11c38a8 SHA-256 8A73F3BFC80BDF4B8FB3B0EDB50BB279A0C2334680F7BED5E4BADA017D49DBB3 and executable commit 10d4129580bc1164bbdde8aa3fcced705b0fda2c SHA-256 336708EBAE9E0F47B1C0AFEC1444D7A40B94F662DA8AE3DF3FB645358AD9B5CB matched reported values; both syntax checks passed. No unexpected errors or prompts reported. Administrator authorized read-only diagnostic execution with R02 caller, Boolean true and seven-day lookback. Published safe default remains false. Standalone files unchanged. Private host information and incident evidence excluded. Diagnostic runtime, fresh-host and negative-path validation and cumulative documentation reconciliation remain pending. No original rebuild requirement closure or infrastructure changes authorized.

## 2026-12-07 — AWX-001.1.1 execution acceptance

Administrator formally accepted EXEC-V01–14 and qualified HW-V01–09 dispositions. Caller R02 and invocation R01 EXECUTION PASS; executable R02 PASS. Both reported immutable source references and SHA-256 digests matched approved baselines; syntax, pre-execution integrity, Boolean true and seven-day interval propagation passed. Event collection, timing, grouping, device inventory and recurrence review completed. Reporting-device correlation does not establish root cause or permanent stability. Existing conditional local development/testing readiness and concurrent workload restrictions retained. Private host and incident evidence excluded. All six current standalone scripts have passed existing-host preparation/execution paths; fresh-host and negative-path coverage remains outstanding. Cumulative read-only documentation and script review authorized; corrections require approval. AWX-001.4 and infrastructure changes not authorized. No original rebuild requirement closure.

## 2026-12-07 — Approved customer procedure corrections and revalidation

CV-F01–08 customer documentation reconciled in runbook commit c51856d8175cbaf66788018d0e47e2f935b8c4f9 and hardware guide commit aebb6c27e1caa7cca2a27ad5a942d137d4a4eee7. Historical baseline 38d071e922dd8a7edafca481faa732640535e962 retained. CV-F09–12 corrected in inventory executable R04 and diagnostic executable R03; associated invocations R04/R02 and callers R05/R03 respectively. OS chain unchanged. New files and documents independently retrieved with exact content match. Prior acceptance remains revision-specific; new revisions require preparation and execution validation directly from published documents. CV-F13 error propagation limitation and negative-path tests retained. HW-V historical wording reconciliation remains qualified. Full historical traceability, fresh-host and negative-path coverage and original rebuild requirements remain open. Simplified workflow approved: review, publish, independently verify, customer retrieves caller from document, preparation, separate execution authorization, review and acceptance. No private evidence published, no infrastructure changes or AWX-001.4 authorization. Next: OS preparation mode, then inventory and diagnostic in sequence.


## 2026-12-07 — AWX-001.7 current governing disposition

Current read-only customer procedures execute directly after automated checks; preparation-only mode optional. This supersedes earlier mandatory separate preparation/execution approvals for read-only work only. Configuration changes and restarts retain explicit authorization. Six current callers passed existing-host runtime review; all twelve standalone files independently retrieved at immutable pins and main, exact content/blob matches and independently recalculated SHA-256 matches. Runbook reconciliation commit `0e47892901eabe54bba394b2cd4921696574552e`; hardware guide reconciliation commit `190dbf3b7a5b0360a06eab225f151e6d16cfedd8`; both independently verified, caller code unchanged. CIV-01–08 scoped review supports formal conditional host acceptance review. Hardware readiness and concurrency restrictions retained. Final storage, network identity, LAN uniqueness and resource approval, fresh-host and negative-path testing, historical disclosure/private archive review remain outstanding. No original clean-rebuild requirement closure or infrastructure changes. AWX-001.8 administrator acceptance pending.


## 2026-12-07 — AWX-001 internal milestone acceptance

Administrator accepted the expanded customer-facing host preparation and three-ISO architecture documentation. AWX-001 existing-host verification and planning accepted conditionally, retaining hardware readiness and concurrent workload restrictions. Customer follows task instructions without formal acceptance. Final VM resources, paths, unique IP/MAC and network configuration must be confirmed before dependent tasks; no proposed placement or version is approved by this acceptance. Fresh-host and negative-path tests, historical privacy review/private evidence archive and all outstanding clean-rebuild requirements remain open. No infrastructure changes or AWX-002 execution authorized. Runbook acceptance publication `c591c34025ba760640aeb094ef60fcf785a0a63e` independently verified.


## 2026-12-08 — Approved PowerShell two-ISO architecture

Administrator approved replacement of the active three-ISO design with the original authenticated Ubuntu Server ISO and a per-VM CIDATA seed generated by Windows IMAPI through PowerShell. Research demonstrated VM creation, Ubuntu installation, installed OS boot, administrative console login, DHCP connectivity and SSH access after a manual password-authentication correction. Fully unattended operation and installer log evidence were not independently established; static networking, initial usable SSH authentication, checkpoint control and media removal require formal implementation verification. No research VM constitutes clean-rebuild acceptance. Git for Windows supplies GnuPG and OpenSSL; no standalone MSYS2, WSL or customized ISO required. Revised AWX-002.1–12 sequence is in [the reconciled runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/ac77851dff2d4000d0fc60dc5278867a23e67897/documentation/installation/AWX-Installation-Runbook.md). Historical identifiers retain their original meaning. Prior host acceptance conditions, open requirements, manual AWX scope and deferred Ansible design remain unchanged. Next AWX-002.2 — Establish installation prerequisites and tools. No infrastructure changes authorized by this documentation step.


## 2026-12-09 — AWX-002.2.2 R01 existing-host verification accepted

Execution evidence dated 2026-12-08 reviewed; administrator accepted the scoped result. Caller AWX-002.2.2.2 and invocation AWX-002.2.2.1 both reported EXECUTION PASS; implementation AWX-002.2.2 reported PASS. Reported invocation commit e67080244f55ce3ca4b0e4e56cf348af51c1eb00 and SHA-256 9950647F797ECAF21779F2735EBC279A759F79C869F5E4471DE023180968A08A matched published references. Implementation commit b0d2b2f9d61636d36bf270a25877b58b2454cd49 and SHA-256 F33B5E58B19383F856E895E7E1AA5417E11BD31BA30A381728834A1780A44D4B matched published references. Syntax and pre-execution integrity checks passed.

| Check | Sanitized observed evidence | Result |
|---|---|---|
| WIN-V01 | Windows platform and expected host comparison | PASS |
| WIN-V02 | Windows PowerShell 5.1 Desktop x64 | PASS |
| WIN-V03 | Elevation | PASS |
| WIN-V04 | 19 required Hyper-V cmdlets and host query | PASS |
| WIN-V05 | Native curl 8.22.0, HTTPS and Largefile | PASS |
| WIN-V06 | SHA-256 known vector matched | PASS |
| WIN-V07 | Authenticode cmdlet available | PASS |
| WIN-V08 | IMAPI COM activation | PASS |
| WIN-V09 | Supported mask 7, configured mask 3, CIDATA, session block 0 | PASS |
| WIN-V10 | One Git candidate discovered | PASS |

Expected 10, passed 10, failed 0, not executed 0; COM cleanup PASS. Git status CANDIDATE DETECTED - COMPATIBILITY PENDING. Existing-host runtime acceptance only; Git authenticity and bundled utility compatibility, actual ISO generation, fresh-host and negative-path tests remain open. No clean-rebuild requirement closure or infrastructure changes. Private host identity and local paths omitted. Later PowerShell compatibility work deferred. Next: conditional Git acquisition decision; evaluate existing candidate before acquiring or installing replacement.


## 2026-12-09 — AWX-002.2.3.2 R01 preparation validation accepted

Administrator accepted preparation validation based on observed Windows console output. Review identifiers PV-01–PV-15 are evidence-review labels, not script-generated tests. All 15 passed: invocation commit and SHA256 match, invocation integrity and syntax, pre-invocation integrity, target/shell/elevation, implementation commit and SHA256 match, implementation integrity and syntax, expected host name, execution authorization disabled, implementation not executed, invocation and caller completion markers. Both END markers reported PREPARATION PASS; no implementation BEGIN marker appeared.

| Artifact | Immutable commit | Observed SHA256 (matched expected) |
|---|---|---|
| Invocation R01 | 54733e9777a50d9c631202a7e34e1b77f28254ca | F047E600F84398897D8E4969813FAB2824BA29D2C71B8649617E1D2185F7064E |
| Implementation R01 | f018a214907ab500aa3f4247ed95b2ede615b8eb | E3CAA9398095E1A27141061D3E343EFC261A0A64373FF4B48EA1830D7F685B38 |

ExecutionApproved False; executable execution NOT PERFORMED. Private host identity and temporary paths omitted. Acceptance covers preparation only, not implementation runtime, installed software trust, functional capabilities, negative paths or clean rebuild closure. No software installation or infrastructure changes evidenced.


## 2026-12-09 — AWX-002.2.3.2 R02 existing Git readiness — ACCEPTED

User accepted the demonstrated existing-installation scenario. Corrected implementation commit `9c376380d9b4927431416f4a68b2570819e9adfa`; expected SHA256 `F35282BA34F6007486B24469B1C046AAD9855C2C1467107624C9A79CA8368C32`. Runbook pin commit `b1d7bab495636d14a3656b9a85d64bb4beacd737`.

Sanitized observed implementation output (installation path omitted):

```text
=== BEGIN AWX-002.2.3.2 R02 ===
GIT-V01: PASS
GIT-V02: PASS - [installation path omitted]
GIT-V03: PASS - 2.56.1.2
GIT-V04: Minimum version PASS - 2.56.1.2; administrator-trusted installation assumed.
GIT-V05: PASS - required files present
usr\bin\gpg.exe: PASS
usr\bin\gpgv.exe: PASS
usr\bin\openssl.exe: PASS
usr\bin\gpgconf.exe: PASS
GIT-V06: PASS - utility startup, SHA512 crypt and path conversion
Final determination: READY
GIT-V07: READY
=== END AWX-002.2.3.2 R02 | READY ===
```

First R02 attempt failed syntax validation before implementation execution; corrected revision subsequently executed successfully. Successful implementation output supplied; corrected caller output not separately supplied. Six verification groups passed and final determination READY. Existing administrator-trusted installation reused; no independent installed-file security audit claimed. Alternative outcome branches and independent customer-host validation remain open; actual Ubuntu signature verification remains later work. No clean rebuild closure. Skip AWX-002.2.3.3–.5 and conditional AWX-002.2.4 for this host. Next AWX-002.2.3.6.


## 2026-12-09 — AWX-002.2 prerequisite consolidation

Demonstrated host: AWX-002.2.2 WIN-V01–10 PASS (record commit 2b100d794dacd919ecb89130cb37e1cc6914c5a8); AWX-002.2.3.2 R02 READY (record commit 518b9cdea0813b3d1c48cafbaed073973d59d6d0). PRE-001–012 satisfied at prerequisite level. AWX-002.2.3.6, .2.5 and .2.6 satisfied by existing evidence; .2.3.3–.5 and .2.4 not required on demonstrated host. No new tests executed. Conditional acquisition/install documentation and alternative branch/customer-host validation remain open; actual signature verification, password generation and ISO creation later. Runbook consolidation de59e48cf8d696b57c698708b59ebb80ec15e08e. No clean rebuild closure.


## 2026-12-09 — AWX-002.3 R01 accepted

User accepted successful interactive directory creation on the demonstrated host. Ubuntu release 24.04.5; installation root and VM name supplied interactively; confirmation accepted; nine required leaf directories reported PASS; configuration verification PASS; final END marker PASS. Implementation cd873813fa7455ee33ac16af383b41522a754156; runbook 65e89007d715654c1d143788a5998ed149815a28. Local paths omitted. Separate caller integrity/parser message and raw JSON not supplied; cancellation, invalid inputs and repeat execution not independently tested. No VM or VHDX created by this activity.


## 2026-12-09 — AWX-002.3 R02 accepted

User approved demonstrated execution and fresh PowerShell session persistence. R01 historical acceptance retained. R02 implementation 8c84c735218ff05fc6f408694326521c1a00d29b; expected SHA256 E78C6AC8FA5F045767172AD707F5C1D4793BFBF2C59581309DA62AD1439976C6.

| Observed evidence | Result |
|---|---|
| Initial Process and User pointers blank | Observed |
| Interactive inputs and creation confirmation | PASS |
| Required directories | 9/9 PASS |
| Configuration verification | PASS |
| Process and User pointer verification | PASS |
| Environment report and final END marker | PASS |
| Fresh-session persistence verification END marker | PASS |
| Independent Process enumeration and User retrieval | Matching expected configuration path |

Local paths and host identity omitted. Separate caller integrity/parser output and raw JSON not supplied. Directory removal before retest was planned by user, not independently observed. Full reboot, conflict, missing-pointer recovery and cleanup not tested. No VM or VHDX created by this activity; no clean rebuild closure. ENV-013–020 approved; cleanup deferred to final installation closure. Next AWX-002.4.


## 2026-12-09 — AWX-002.4 R01 accepted

User authorized publication after successful corrected execution. Initial attempt passed TRUST-V01–03 but failed the pointer consistency guard before acquisition; registry loop variable collision corrected. Accepted implementation 35a073a82873439a436cddf1886bde230e8fb737; expected SHA256 52A8093EFF372DC2E35F669DDA18B7C7EE0E230744C157DAAE6989196D29FD82. Observed script integrity and syntax PASS.

| Check | Observed result |
|---|---|
| TRUST-V01 configuration recovery | PASS |
| TRUST-V02 directories | PASS |
| TRUST-V03 utilities (Git 2.56.1.2) | PASS |
| TRUST-V04 keyring acquisition | PASS |
| TRUST-V05 manifest acquisition | PASS |
| TRUST-V06 signature acquisition | PASS |
| TRUST-V07 approved key | PASS |
| TRUST-V08 signature authentication | PASS |
| TRUST-V09 actual signing identity | PASS — 843938DF228D22F7B3742BC0D94AA3F0EFE21092 |
| TRUST-V10 exact ISO checksum | PASS — 97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8 |
| TRUST-V11 evidence | PASS |
| TRUST-V12 temporary cleanup | PASS |

Final END marker PASS; 12/12 checks passed. Both environment scopes agreed and were retained; no repeated configuration input, acquisition explicitly authorized. Local paths and host identity omitted. Raw JSON not independently inspected. Missing/conflicting pointer recovery, corrupted configuration, failed signatures, existing-set replacement and independent customer-host tests remain open. No ISO acquisition or VM creation by this activity. Next AWX-002.5 must independently authenticate underlying trust artifacts. No clean rebuild closure.


## 2026-12-09 — AWX-002.5 R01 accepted

Administrator formally accepted corrected runtime: script integrity and syntax PASS; ISO-V01–15 all PASS; acquisition explicitly authorized; mode Downloaded; final size 4080486400 bytes. Implementation `c7539dc963dff4d00c0847a33a65d484259ba541`, SHA256 `1B5D4EB343840F65B25AB5224D753DE29CEBC0C2D20F1EB3D31797A39369208E`. Initial lock overload failure retained in prior checkpoint. Approved signing fingerprint 843938DF228D22F7B3742BC0D94AA3F0EFE21092; authenticated and permanent ISO SHA256 both 97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8. Process/User pointers agreed; machine scope unchanged. Final END marker PASS. Local paths, host identity and capacity omitted. Raw JSON not independently inspected; reuse, resume, replacement, negative paths and independent customer-host testing remain open. No VM creation or clean rebuild closure. Next AWX-002.6 — Collect and validate machine-specific parameters; design review only, execution not authorized.

| Check | Observed result |
|---|---|
| ISO-V01 | PASS |
| ISO-V02 | PASS |
| ISO-V03 | PASS |
| ISO-V04 | PASS |
| ISO-V05 | PASS |
| ISO-V06 | PASS |
| ISO-V07 | PASS |
| ISO-V08 | PASS |
| ISO-V09 | PASS |
| ISO-V10 | PASS |
| ISO-V11 | PASS |
| ISO-V12 | PASS |
| ISO-V13 | PASS |
| ISO-V14 | PASS |
| ISO-V15 | PASS |


### AWX-002.6–12 R02 — observed execution, 2026-12-09

Customer-provided console evidence: AWX-002.6 through AWX-002.11 PASS; AWX-002.12 REVIEW_REQUIRED (installer schema pending). Invalid processor input rejected and reprompted successfully; selected interface and gateway/DNS defaults displayed; lowercase confirmation accepted; password hashing and recomputation succeeded; user-data structural round-trip, meta-data, IMAPI seed creation and mounted label/root names/bytes checks passed. R01 failures retained: empty IPv4 terminated; later password phase failed with exact cause unconfirmed. No credentials, network identifiers or raw configuration published. Local artifacts not independently inspected. Full retry coverage, negative tests, reuse/replacement, independent host and actual installer validation remain open. User accepted proceeding to AWX-002.12 schema validation. No VM creation authorized; AWX-003 blocked pending readiness.


### 2026-12-09 — Password transport defect and restart

R03 observed all preparation phases PASS; AWX-003 R01 reached Ubuntu 24.04.5 console with expected hostname after manual autoinstall authorization, but console authentication failed. Public fixed-salt diagnostic demonstrated CRLF/LF divergence; Linux OpenSSL independently reproduced both exact hashes. R04 explicitly sets LF in both password operations and adds known-answer gate. Corrected authentication not yet demonstrated. User authorized failed test VM recreation; reset candidate archives OS disk rather than deleting it, verifies identity/configuration/off state and single disk, requires explicit confirmation. No VM changes executed by assistant. Published reset a548d158ddc2959b571aaa67c144f62265c6894b, R04 4538c0a374ba3151fe39aeb5fd1cda76c355adf1, AWX-003 R02 fc11011efd1f7df33ef9c352bad221074553aa98, runbook 1e6775854605bac47f31e5d7eef9aef9bd286bb9; immutable/main verified. Next shut down failed VM, execute reset, R04, then AWX-003 R02. Runtime tests pending; no clean rebuild acceptance. Prior R03/R01 superseded. No private identifiers or credentials included in this update.


### Reset R03 runtime verification — PASS

Observed customer execution: script integrity and syntax PASS, explicit DELETE confirmation, RESET PASS. Following R02 partial removal, R03 completed residual empty-directory cleanup and readiness invalidation according to its success path. Saved configuration retained. This validates the observed resume path, not every reset branch; raw local files not independently inspected. Next execute AWX-002.6–12 R04 from the runbook, require known-answer test and READY_FOR_INSTALLATION before AWX-003 R02. No private paths or credentials published.


### R04 runtime verification — READY_FOR_INSTALLATION

Observed customer execution after successful Reset R03: saved configuration defaults reused, network inventory confirmed, replacement authorized, AWX-002.6 PASS, PWD-V05 LF known-answer test PASS on Windows, AWX-002.7 password hash PASS, AWX-002.8 structural round-trip PASS, AWX-002.9 metadata PASS, AWX-002.10 seed creation PASS, AWX-002.11 mounted label/root names/bytes PASS, AWX-002.12 pre-installation readiness PASS; final READY_FOR_INSTALLATION. Instance ID retained. No credentials, hashes of credential-bearing artifacts, or private configuration identifiers published. Raw local artifacts not independently inspected. Actual installer acceptance and console/SSH authentication pending AWX-003 R02; no clean rebuild closure. Next execute current AWX-003 R02 from consolidated runbook.


## 2026-12-09 — AWX-003 R02 runtime completion

Status: PASS for the observed local manual installation; full clean rebuild remains open. Preparation R04 (4538c0a374ba3151fe39aeb5fd1cda76c355adf1) passed its LF known-answer gate and readiness checks. Installation R02 (fc11011efd1f7df33ef9c352bad221074553aa98) was executed from the runbook as reported by the operator. The previous console authentication failure did not recur; console login and sudo succeeded. Manual autoinstall authorization is retained; unattended installation is not certified.

| Verification | Evidence / result |
|---|---|
| OS identity | Ubuntu 24.04.5 LTS, x86-64, Microsoft virtualization, expected hostname; PASS |
| Console and sudo | Successful; PASS |
| Installation media and firmware | Operator screenshots: both DVD media None, Ubuntu shimx64.efi first, Secure Boot enabled; PASS |
| Network configuration | Configured static IPv4/prefix, gateway and DNS matched; PASS |
| Network connectivity | Gateway and external IPv4 each 4/4 replies, zero loss; DNS resolution successful; PASS |
| Storage | Sole 80 GiB OS disk, 1 GiB EFI, 78.9 GiB root, ext4 read/write; database disk absent; PASS |
| Cloud-init | Privileged status disabled-by-marker-file, no reported errors or recoverable errors; PASS for current state |
| SSH | Remote login reported; service active, socket enabled/active, reciprocal trigger relationship, TCP 22 listening IPv4/IPv6; PASS |
| Restart persistence | Operator confirmed successful SSH reconnection after VM restart; subsequent storage, SSH and DNS output supplied; PASS by operator confirmation |

The runbook now recognizes socket activation and includes detailed media removal, UEFI, network, host-key and restart checks: commit 8f0377ff9e63c65c0a1dea8a897e1714a109daec. No executable script changes. The observed authentication defect is closed for this installation; the exact failed account hash was not independently examined. Host-side R02 transcript, explicit boot-ID comparison, host-key comparison, exact remote authentication method, automatic checkpoint setting and raw installer logs were not supplied; do not claim independent verification of these items. HTTPS/package access, independent customer-host tests, full retry/negative/reset branch coverage and cumulative clean rebuild remain open. No credentials, private network identifiers, host fingerprints, machine/boot IDs or raw logs included in this entry. No infrastructure changes by assistant.

Next: AWX-004 dedicated database disk configuration, pending design/development/verification; no disk creation or attachment authorized by this closure. Manual AWX scope remains in force; Ansible and reproducibility work deferred. Pause at this checkpoint.


## 2026-12-09 — Alternative storage location regression and R05 correction

Operator retest of R04 with alternative local storage locations and increased database capacity failed after parameter collection: "Select a path with an existing parent directory." Read-only diagnostic confirmed one required parent absent and another present. Root cause: R04 required all destination parents to exist and terminated instead of supporting new storage locations. User directed automatic parent creation, without separate per-directory prompts.

R05 validates local fixed drives, unused targets, existing ancestor types, reparse points, parent/target overlap and capacity; lists distinct parents and creates missing ones only after overall confirmation. Rechecks parents and target absence; no VM/VHDX creation or existing data deletion by the new path logic. Empty parents may remain on later failure. Existing password transport retained. Other interactive validation limitations remain. AWX-003 R03 changes readiness revision gate to R05 and report revision to R03; reset unchanged. Current runbook replaces old executable pins.

- Preparation R05: 72bb38d0ae6b014d9e7a239f13fe42d2cee23a69; SHA256 942A4248BD57BC979DB1A87811491D3540863B92CD98E406070E54C993893CB2.
- VM creation R03: 2e0b45e0e5c0b804afa62f440503b89a16051c1d; SHA256 FB1490F6B08B733D432988445AF3CC77FE34E7A0D3603350CD9FA643ABF9EC73.
- Runbook: b61491b57a533dfccfac7fd4bbf03a0442bf9440.

Immutable/main content verified; Windows PowerShell runtime and syntax validation pending operator retest. Previous local installation PASS retained as historical evidence, not proof of R05. Next run R05 with missing parent intact, require PATH PASS and READY_FOR_INSTALLATION; then AWX-003 R03 and post-install verification. AWX-004 deferred. No private paths or credentials included in this entry.

## 2026-12-10 — R08 preparation and R06 VM creation publication

User approved publication before final clean customer-workflow installation, followed by reset to the end of AWX-002.5 and execution from the published runbook. R08 supports native folder selection, separate directory and filename input, existing empty VM directories, shared disk parents, collision retry and combined capacity checks. Targeted storage regression V01–V12 functional PASS, V13–V15 source PASS; R04 exercised 18 simulated capacity boundaries and three parent tests. Integrated R08 preparation READY_FOR_INSTALLATION; operator confirmed native picker use; invalid OS and DB directory retry and password mismatch retry observed. Duplicate filename retry verified in controlled regression only. Independent ART-V01–V12 PASS, actual configured disk paths absent, eight artifacts unchanged, seed mounted and dismounted, ACL allowlist inspected. Effective access audit and installer acceptance not established.

- Preparation R08: 8a4b86e0b8dcbe3f75d05c601e958e6722c67359; SHA256 461FEC4BEF339E5918B85C3E5C2C206B064D2FC2A4D80DAD2A73CFAF9F23B1DF.
- VM creation R06: d6984c040ded7d89f247c7659cf31095becb5eee; SHA256 05B82C99BF1D383870451EE5B4BABA464E63F7EF8872BBE722D5ADBDCA0BAD5D.
- Runbook: 0e39fc1ae55ed286dc499bff8cf5b726784e35c0.

Uploaded source digests verified locally; published text retrieved from immutable commits and main matched submitted text. Current runbook replaces R05/R03 installation instructions; reset R03 unchanged and revised-layout compatibility pending. Next: guarded local preparation reset preserving AWX-002.1–5 prerequisites and historical evidence, then execute published R08 and R06, verify console login, SSH and reboot. No infrastructure changes by assistant. Full clean rebuild and independent customer host validation remain open; AWX-004 deferred. Private paths, credentials and raw seed evidence excluded.


## 2026-12-13 — AWX-003V R03 reference evidence

Published script ce5d82d929cf8b29b326c1d7a175a50c8061d83f; runbook 27651b24173b66f8fe3c1a2d85c140cb60c01206. Operator console evidence: all VM-V01–13 and OS-V01–16 PASS; 29 passed, 0 failed, 0 unresolved; final marker AWX-003V R03 PASS. Static IPv4/password path; customer confirmed restart after media removal. Incorrect dependent-count output absent. R02 powered-off and changed-host-key behavior previously observed; R03 negative branches, DHCP and key authentication not retested. JSON content not independently inspected. Sanitized summary only; no private values or credentials. Reference running verification PASS, not universal customer compatibility.


## 2026-12-14 — SSH key reference installation
Customer-supplied runtime evidence: AWX-002.6-12 R09 generated an Ed25519 pair, validated permissions and correspondence, and returned READY_FOR_INSTALLATION. AWX-003V R06 initially blocked at VM-V13 because one ISO remained attached. AWX-003C R01 first execution reported media detachment failure; read-only D01 subsequently showed VM Off and both DVD paths empty, media type None. R01 recovery returned READY_FOR_VERIFICATION. R06 then reported VM-V01–13 and OS-V01–16 PASS, 29 passed, 0 failed, 0 unresolved. Native installation-scoped first-use SSH trust was authorized; configured private key used with native passphrase prompts, sudo password accepted, restart customer-confirmed. No private paths, keys, fingerprints or network identifiers reproduced here.

Qualification: reference installed state accepted based on supplied transcript, not independent host access. R01 initial detachment verification defect remains; R02 candidate published at 76ef514d79d48f72f4c4e2eaeb0e128bb5d4dbe7 but pinned invocation and runtime test pending. Existing-key selection, negative paths, repeat trust and general trust-store preservation not independently tested. Automatic installer completion detection deferred. AWX-004 not executed.

## 2026-12-25 — AWX-004 R02 permanent reference storage verification

**Reference runtime status: PASS.** Operator supplied successful R02 console output for steps 1, 2, 3, 4, 6 and 7. Step 5 completion is inferred from the controller's contiguous revision-specific evidence checks and the successful subsequent mount and reboot verification; its individual console transcript was not supplied. Local JSON evidence has not been independently inspected.

- Step 1: verified script integrity and Windows PowerShell syntax, initial OS-only topology, recorded 100 GiB capacity, native SSH/sudo access, and permitted OS-backed /swap.img. R01 column-selection failure corrected by R02.
- Steps 2–4: authorized graceful shutdown, dynamic 100 GiB VHDX creation/attachment, restart, host/guest disk correlation, blank-disk verification and GPT Linux partition creation passed. OS disk preserved by identity/ancestry checks.
- Steps 5–6: ext4 formatting completion inferred as above. Authorized persistent mount configuration passed; candidate fstab validation reported zero parse errors, zero errors and one warning for the existing swap file. The verified UUID-based filesystem was mounted read/write at /var/lib/awx-postgresql.
- Step 7: authorized normal shutdown and restart, new boot identity and automatic persistent mount verification passed. Final controller marker: AWX-004 R02 | Step 7 | PASS. OS identity, VHDX topology, partition/filesystem UUID and mount were rechecked. No manual mount reported.

Scope: permanent reference installation only; no claim of universal storage topology, destructive negative-path runtime coverage, DHCP compatibility or independent host access. Sanitized summary; private paths, identifiers, UUIDs, fingerprints and raw evidence are retained locally. PostgreSQL, K3s and AWX are not installed by AWX-004. Next milestone: AWX-005 Ubuntu prerequisites; swap changes deferred to that milestone; local PV capacity deferred to the Kubernetes storage milestone.

## 2026-12-25 — AWX-005 R01 permanent reference Kubernetes prerequisite verification

**Reference runtime status: PASS.** Operator supplied complete successful console transcripts for all five R01 activities. The issued launcher reported Windows PowerShell syntax and SHA-256 integrity PASS. Each invocation reported the matching installation identity, current disk topology, verified SSH/sudo access and successful local evidence recording. No individual local JSON file was independently retrieved.

| Step | Runtime result |
|---|---|
| AWX-005.1 — Verify prerequisites | PASS: existing OS and dedicated 100 GiB database filesystem verified; baseline checks passed. |
| AWX-005.2 — Disable swap | PASS: authorized backup and guarded swapoff /swap.img; candidate fstab validation succeeded with no errors or warnings, systemd daemon-reload completed, swap disabled, original swap file preserved. |
| AWX-005.3 — Persistent modules | PASS: overlay and br_netfilter loaded; persistent module configuration verified. |
| AWX-005.4 — Persistent sysctl | PASS: authorized application of net.ipv4.ip_forward=1 and net.bridge.bridge-nf-call-iptables=1; persistent settings verified. |
| AWX-005.5 — Restart and verify | PASS: pre-restart checks, authorized graceful shutdown/restart, new boot identity gate, post-restart swap, modules, sysctls, OS/database mount and verified SSH access passed. |

Final controller marker: AWX-005 R01 | Step 5 | PASS. The original swap file and fstab backup were verified by the controller's guest checks; the dedicated database filesystem remained automatically mounted at /var/lib/awx-postgresql with the recorded identity. No manual configuration restoration reported.

Scope: permanent reference installation, not universal compatibility or full negative-path testing. No independent host access or direct JSON inspection. Raw evidence, identifiers and credentials remain local. AWX-005 does not install K3s, PostgreSQL or AWX or create Kubernetes storage resources. Next: AWX-006 planning, version/provenance review and installation procedure approval.

## 2026-12-25 — AWX-006 permanent reference K3s and persistent storage verification

**Reference runtime status: PASS (7/7).** Operator supplied successful console transcripts for R01 activities 1–4 and R02 activities 5–7. Launcher integrity and syntax were reported for R01; R02 executed successfully. The controller reported successful host evidence recording and the matching installation/guest identity checks. No independent direct access to the host or local JSON files.

| Step | Revision | Runtime result |
|---|---|---|
| AWX-006.1 | R01 | PASS — AWX-004/005 storage and Ubuntu prerequisites verified. |
| AWX-006.2 | R01 | PASS — approved K3s v1.37.4+k3s1 Linux amd64 installer, binary and checksum acquired, manifest and independent byte verification passed. |
| AWX-006.3 | R01 | PASS — approved artifacts transferred via verified SSH; root-owned copies rehashed, installation remained disabled and inactive. |
| AWX-006.4 | R01 | PASS — mount dependency and filesystem identity startup guard configured and verified. |
| AWX-006.5 | R02 | PASS — guarded recovery of already enabled/active service, running executable verified against embedded approved bytes, local API, single Ready node and expected system workloads verified; no repeat start or reinstall. |
| AWX-006.6 | R02 | PASS — dedicated PostgreSQL StorageClass and 80 GiB local PV in Available state on the existing 100 GiB database disk, default local-path class retained. |
| AWX-006.7 | R02 | PASS — authorized graceful restart, new boot, automatic storage mounting and K3s startup; storage identity and startup guard, running executable integrity, API/node/system workloads and persistent storage configuration/identity verified. |

R01 Step 5 initially failed the running executable path assertion after service startup. Read-only D01 confirmed healthy service, the approved launcher hash and extracted runtime path. R02 corrected the assertion by verifying the runtime against the embedded archive and safely resumed the pending start after revalidating identity and prior evidence. The controller reported successful recovery and preserved the prior records; no manual deletion, K3s restart or reinstall was needed for Step 5. R02 subsequently passed the normal restart verification.

Final controller marker: AWX-006 R02 | Step 7 | PASS. Scope: permanent reference installation only. Local raw evidence and private identifiers remain on the host/guest, not in the repository. No independent host access, exhaustive negative-path coverage, universal customer compatibility, production readiness, or AWX Operator/AWX compatibility certification claimed. No AWX Operator, AWX or PostgreSQL workload deployed by this milestone. Next: AWX-007 design/release review and approval.

## 2026-12-25 — AWX-007 permanent reference AWX Operator verification

**Reference runtime status: PASS (7/7).** Operator supplied console transcripts for R01 Steps 1–4 and R02 Steps 5–7. Controller reported successful recording of all step evidence and matching host/guest installation identity.

| Step | Revision | Runtime result |
|---|---|---|
| AWX-007.1 | R01 | PASS — verified Kubernetes, storage and baseline prerequisites. |
| AWX-007.2 | R01 | PASS — fresh public registry index, Linux amd64 child and config digests verified for operator 2.19.1 and approved proxy replacement. |
| AWX-007.3 | R01 | PASS — 20 pinned source files independently verified on host/guest, SCP, local Kustomize render and approved changes verified. |
| AWX-007.4 | R01 | PASS — dedicated namespace created, verified Active. |
| AWX-007.5 | R02 | PASS — verification-only guarded recovery of existing deployment, all approved resources, image identities, workload, leader lease and metrics verified. No redeployment or restart during recovery. |
| AWX-007.6 | R02 | PASS — independent readiness and resource identity verification, PV remains Available. |
| AWX-007.7 | R02 | PASS — authorized graceful restart, new boot, automated filesystem mount and K3s startup, operator recovery, unchanged resource identities and persistent storage verified. |

R01 Step 5 created the approved operator resources but failed a generated metadata comparison. D01 showed both containers Ready with zero restarts, four CRDs, leader election and internal metrics. D02 showed only the manager Role's null creationTimestamp differed from the API-assigned value; all four Role/ClusterRole rule lists identical. R02 corrected the comparison while retaining exact RBAC checks, successfully recovered the pending deployment by verification only, and subsequently verified readiness and persistence after restart. Prior completed steps preserved. Approved image and source pins unchanged.

Final controller marker: AWX-007 R02 | Step 7 | PASS. The dedicated PostgreSQL PV remains 80 GiB Available on the 100 GiB database disk. No AWX application, PostgreSQL workload or PVC deployed by AWX-007. Scope: operator-supplied reference runtime transcripts, not direct independent host access or local JSON inspection, exhaustive negative-path tests, production readiness, or compatibility certification. Raw evidence, identities and credentials remain local. Next: AWX-008 design, release/configuration review and approval.

## 2026-12-26 — AWX-008 reference application installation PASS

| Activity | Revision | Observed result |
|---|---|---|
| AWX-008.1–4 | R01 | PASS — prerequisites, five approved image digest chains, server-side configuration dry-run, and AWX/managed PostgreSQL deployment. |
| AWX-008.5 | R02 | PASS — dedicated filesystem identity, Bound 80 GiB PV/PVC on 100 GiB disk, PostgreSQL volume and approved kubelet bind mounts verified. |
| AWX-008.6 | R02 | PASS — application readiness and operator/storage prerequisites verified. |
| AWX-008.7 | R03 | PASS — guarded pending-step recovery; approved signed Ubuntu NGINX 1.24.0-2ubuntu7.23 installed (two packages, zero upgrades/removals); LAN-only HTTPS, exact public certificate and IP verification. |
| AWX-008.8 | R03 | PASS — Windows HTTPS/API, operator-confirmed administrator login without TLS warning, and repeated guest/host checks. |

R01 Step 5 rejected legitimate kubelet mounts. Diagnostics established the exact database partition, local PV, live PostgreSQL pod and expected bind mount roots. R02 corrected the verification scope without redeploying or modifying storage. R02 Step 7 stopped because the original pinned NGINX package revision was no longer available; diagnostics confirmed NGINX absent and the newer Noble package revision available. R03 preserved completed steps and recovered the pending Step 7 under the approved package revision. The public non-CA certificate was verified and trusted in the applicable Windows user stores. Windows HTTPS API returned HTTP 200 without TLS bypass; restarting Edge resolved the normal browser session warning after trust had been established. The operator subsequently confirmed administrator login without a warning.

Final controller marker: AWX-008 R03 | Step 8 | PASS. Local evidence: AWX-008-Step-01.json through AWX-008-Step-08.json in the installation Verification directory. Scope: operator-supplied reference transcripts and browser confirmation, not direct host access, independent local JSON inspection, fresh-host R03 end-to-end testing, exhaustive failure-path testing or production certification. No credentials, private paths, network identifiers or fingerprints reproduced. No infrastructure changes by assistant. Next: AWX-009 design review, authorized restart and persistence verification, followed by AWX-010 controller configuration and test job. PKI deferred until AWX-010 is complete.

## 2026-12-26 — AWX-009 reference restart and persistence PASS

| Activity | Revision | Observed result |
|---|---|---|
| AWX-009.1 | R01 | PASS — verified host/guest identity, disk topology, prerequisites, K3s/operator/application readiness, dedicated 80 GiB PV/PVC, PostgreSQL read-only cluster/database and selected existing records, HTTPS and Windows API. Baseline saved. |
| AWX-009.2 | R01 | PASS — operator authorized idle target-only graceful shutdown/start; pre-restart evidence and database comparison passed; Hyper-V restart completed. |
| AWX-009.3 | R01 | PASS — new boot, original PostgreSQL identity and selected existing administrator/migration data, filesystem and kubelet mounts, K3s/operator/application/NGINX recovery, exact HTTPS certificate and Windows API; operator confirmed administrator login without TLS warning. |

Final controller marker: AWX-009 R01 | Step 3 | PASS. All three steps passed using the published R01 scripts without a revision correction. The operator reported the earlier manual restart and then executed the separate controlled verification with pre/post evidence. No manual service startup or mount intervention was reported. Local evidence: AWX-009-Step-01.json through AWX-009-Step-03.json. Scope: operator-supplied transcripts and browser confirmation, not independent access to the host or JSON evidence; selected database fingerprint verification is not an exhaustive data comparison, backup/restore test or HA qualification. No secrets or private values reproduced. Next: AWX-010 controller configuration and isolated test job design review. PKI remains deferred until AWX-010 completes.
