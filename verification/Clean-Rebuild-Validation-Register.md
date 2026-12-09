# Clean-Rebuild Validation Register

Initialized 2026-12-03. Scope: AWX installation Appendices A–D; cumulative project register. Source: [installation runbook](../documentation/installation/AWX-Installation-Runbook.md). IDs are stable. OPEN means not yet satisfied; historical operational PASS is not rebuild PASS. Close only with dated actual evidence, acceptance result and reviewer approval; retain failed attempts. Historical recovery items may be explicitly dispositioned rather than invented. Dependencies are proposed execution gates, not evidence of completion.

| ID | Source | Requirement | Acceptance criteria | Dependencies | Status | Evidence |
|---|---|---|---|---|---|---|
| A-R01 | A | Preflight runtime validation | Execute reconstructed preflight on authorized clean host; verify capacity, reservations, MAC uniqueness and switch; negative collision tests | Host baseline | OPEN | Pending |
| A-R02 | A | Cross-document consistency | Reconcile architecture, configuration and installation baseline; record discrepancies | C.3.11 | OPEN | Pending |
| B-R01 | B.14 | Autoinstall schema | Validate sanitized-equivalent actual local source against applicable installer schema without publishing secrets | Installer version | OPEN | Pending |
| B-R02 | B.14 | Installer provenance | Establish trusted checksum/provenance for custom installer and verify local media | Trusted reference | OPEN | Pending |
| B-R03 | B.14 | Fresh seed boot | Boot authorized disposable VM with validated seed; verify unattended installation | B-R01/B-R02, C-R01/C-R02 | OPEN | Pending |
| B-R04 | B.13–B.14 | Historical generation invocation | Recover exact invocation if available or explicitly accept tested replacement as disposition | Historical records | OPEN | Pending |
| B-R05 | B.12–B.14 | Superseded ISO assertions | Mark B.4/B.9.2/B.11.1 superseded by B.12.1; preserve failures | C.3.11 | OPEN | Pending |
| C-R01 | C.3/C.12 | VM provisioning | Execute reconstructed provisioning on authorized clean host; verify VM settings and attachments | A-R01 | OPEN | Pending |
| C-R02 | C.11–C.12 | Preboot gate | 12/12 checks plus host guard; verify DVD device identity; negative cases | C-R01 | OPEN | Pending |
| C-R03 | C.12 | Fresh unattended installation | Verify guest identity, network, SSH, OS and storage after authorized boot | B-R03 | OPEN | Pending |
| C-R04 | C.12 | Historical provisioning commands | Recover exact commands if available or explicitly disposition reconstructed replacement | Historical records | OPEN | Pending |
| D-R01 | D.9 | Hyper-V disk provisioning | Create and independently verify authorized 40 GiB data VHDX attachment | C-R03 | OPEN | Pending |
| D-R02 | D.10–D.13 | Host/guest correlation | Match new attachment, HCTL, persistent path and empty disk; exclude root | D-R01 | OPEN | Pending |
| D-R03 | D.13 | GPT positive/negative tests | Correct partition created only on authorized empty disk; unsafe cases rejected; capture PARTUUID | D-R02 | OPEN | Pending |
| D-R04 | D.14 | ext4 positive/negative tests | Verify accepted PARTUUID, label and discovered UUID; reject populated/wrong disks; validate utilities | D-R03/D-R05 | OPEN | Pending |
| D-R05 | D.14/D.17 | Swap sequencing | Resolve all-active-swap rejection versus later historical swap disable; approve and test ordering | C.3.5 | OPEN | Pending |
| D-R06 | D.15 | Persistent mount and backup | Verify candidate, backup, metadata, aliases, UUID uniqueness, mount and failure handling | D-R04 | OPEN | Pending |
| D-R07 | D.16 | Unattended reboot mount | Both collectors PASS, changed boot ID, identical identifiers/fstab, no manual intervention | D-R06 | OPEN | Pending |
| D-R08 | D.16 | Automated evidence comparison | Persist external pre/post evidence and automatically compare required fields | D-R07 | OPEN | Pending |
| D-R09 | D.14.1/D.17 | Explicit safety diagnostics | Named failures and nonzero exit for early gates; test negative paths | D-R03/D-R04/D-R06 | OPEN | Pending |
| D-R10 | D.17 | Superseded storage scripts | Mark D.5 superseded by D.7.1; reconcile historical pending statements | C.3.11 | OPEN | Pending |
| D-R11 | D.15/D.17 | K3s mount dependency | Verify RequiresMountsFor and missing-storage startup block on disposable system | C.3.6 | OPEN | Pending |

## Maintenance policy
At every milestone, add new requirements, update existing IDs without deleting history, link evidence and verify publication. Block dependent rebuild tasks on failed gates. Documentation acceptance does not close runtime items. Reconcile at C.3.11 and final milestone acceptance.

### D-R05 update — 2026-12-03

Approved design E.7.2; D-R05-T01–T10 pending; review D.13 consistency before rebuild.

## Appendix E cumulative update — AWX-012C.3.5.8 — 2026-12-03

Documentation review scope only. E.10 user accepted; E.11/register acceptance pending. Existing 22 requirements retained; six added (28 OPEN). E.5 operational 21/21 PASS is not rebuild validation. All 48 proposed tests below remain PENDING. Syntax/runtime tests, automated evidence comparison, effective override and privileged boot journal review remain outstanding. E-R05/E-R06 configuration gates precede E-R04; their final persistence closure depends on E-R04 evidence, not a circular execution prerequisite.

| ID | Source | Requirement | Acceptance criteria | Dependencies | Status | Evidence |
|---|---|---|---|---|---|---|
| E-R01 | E.2–E.5 | Automated prerequisite inventory and independent verification | Positive and negative tests; capture exit status and actual evidence | C-R03/D-R06 | OPEN | Pending |
| E-R02 | E.6 | Guarded swap configuration | Approved swap only; memory/workload authorization; backup, metadata, failure and persistence checks | D-R05/E-R01 | OPEN | Pending |
| E-R03 | E.6.1 | Code documentation completeness | Review purpose, target, prerequisites, authorization, changes, verification and failure handling; comment-only equivalence | All scripts | OPEN | Pending |
| E-R04 | E.10 | Reboot persistence | Both collectors, changed boot ID, unchanged hashes and storage identity, connectivity, effective overrides, boot journal and no intervention; automated comparison | D-R07/D-R08/E-R02/E-R05/E-R06 | OPEN | Pending |
| E-R05 | E.8 | Persistent kernel modules | Guarded load and publication; effective configuration and reboot verification | E-R02 | OPEN | Pending |
| E-R06 | E.9 | Persistent sysctl | Guarded application, metadata, effective overrides, network and reboot verification | E-R05 | OPEN | Pending |

D-R05 remains OPEN: E.7.2 accepted design, D-R05-T01–T10 pending; D.13 consistency review required. D-R04 future procedure superseded by E.7.2; preserve D.14 history. E-R02 external memory/workload gates are not automated yet. No changes authorized to operational AWX.

| Test ID | Scenario | Expected | Actual |
|---|---|---|---|
| E-R01-T01 | Correct target and execution identity | PASS | PENDING |
| E-R01-T02 | Incorrect target or execution identity | FAIL | PENDING |
| E-R01-T03 | Missing runtime prerequisite | FAIL | PENDING |
| E-R01-T04 | Missing persistent configuration | FAIL | PENDING |
| E-R01-T05 | Incorrect network or storage identity | FAIL | PENDING |
| E-R01-T06 | Inventory command failure | FAIL | PENDING |
| E-R02-T01 | Approved single OS swap file | PASS | PENDING |
| E-R02-T02 | Unexpected or multiple swap sources | FAIL | PENDING |
| E-R02-T03 | Invalid swap file type or permissions | FAIL | PENDING |
| E-R02-T04 | Insufficient available memory | BLOCK | PENDING |
| E-R02-T05 | Missing authorization or unsafe workload state | BLOCK | PENDING |
| E-R02-T06 | Backup or candidate validation failure | FAIL | PENDING |
| E-R02-T07 | Intervening fstab modification | FAIL | PENDING |
| E-R02-T08 | Swapoff or configuration publication failure | FAIL | PENDING |
| E-R02-T09 | Unexpected persistent swap activation | FAIL | PENDING |
| E-R02-T10 | Preserved swap file, backup and correct metadata | PASS | PENDING |
| E-R03-T01 | Purpose and target documented | PASS | PENDING |
| E-R03-T02 | Prerequisites and authorization documented | PASS | PENDING |
| E-R03-T03 | Safety gates and configuration changes explained | PASS | PENDING |
| E-R03-T04 | Verification and failure handling explained | PASS | PENDING |
| E-R03-T05 | Comment-only correction preserves executable lines | PASS | PENDING |
| E-R04-T01 | Both collectors pass before and after reboot | PASS | PENDING |
| E-R04-T02 | Boot ID unchanged | FAIL | PENDING |
| E-R04-T03 | Collector boot IDs disagree within phase | FAIL | PENDING |
| E-R04-T04 | Persistent configuration hashes change | FAIL | PENDING |
| E-R04-T05 | Storage identity changes or mount missing | FAIL | PENDING |
| E-R04-T06 | Swap becomes active | FAIL | PENDING |
| E-R04-T07 | Required module missing | FAIL | PENDING |
| E-R04-T08 | Incorrect effective sysctl values | FAIL | PENDING |
| E-R04-T09 | Connectivity or startup service failure | FAIL | PENDING |
| E-R04-T10 | Manual intervention or incomplete reboot evidence | FAIL | PENDING |
| E-R05-T01 | Clean configuration and runtime verification | PASS | PENDING |
| E-R05-T02 | Existing destination file or symlink | FAIL | PENDING |
| E-R05-T03 | Incorrect target or active swap | FAIL | PENDING |
| E-R05-T04 | Required module unavailable | FAIL | PENDING |
| E-R05-T05 | Module loading or publication failure | FAIL | PENDING |
| E-R05-T06 | Incorrect persistent content or metadata | FAIL | PENDING |
| E-R05-T07 | Effective override or reboot persistence failure | FAIL | PENDING |
| E-R06-T01 | Clean configuration and runtime verification | PASS | PENDING |
| E-R06-T02 | Incorrect target or active swap | FAIL | PENDING |
| E-R06-T03 | Required module or configuration missing | FAIL | PENDING |
| E-R06-T04 | Existing destination file or symlink | FAIL | PENDING |
| E-R06-T05 | Configuration publication failure | FAIL | PENDING |
| E-R06-T06 | Sysctl application or partial application failure | FAIL | PENDING |
| E-R06-T07 | Incorrect runtime values or file metadata | FAIL | PENDING |
| E-R06-T08 | Conflicting effective configuration override | FAIL | PENDING |
| E-R06-T09 | Network connectivity regression | FAIL | PENDING |
| E-R06-T10 | Reboot persistence failure | FAIL | PENDING |

## Architecture scope reconciliation — 2026-12-03

ARCH-AWX-001: All AWX installation/recovery requirements and test matrices apply to administrator-initiated manual deployment with script-based verification, not Ansible orchestration. Existing references to automated AWX verification mean automated assertions/comparisons within manually initiated procedures. Separate target Ansible rebuild validation applies only to the three authorized Kubernetes target VMs; persistent PKI is managed but excluded from routine destructive rebuild. AWX, reference cluster and external TimescaleDB protected. No requirement closed or test executed; 28 OPEN, 48 Appendix E pending tests and ten D-R05 pending tests retained. See [overall architecture](../documentation/architecture/SecureHeadway-Infrastructure-Architecture.md).

## ARCH-ENV-001 applicability review requirement — 2026-12-03

Apply [development configuration policy](../documentation/architecture/SecureHeadway-Infrastructure-Architecture.md#arch-env-001--development-environment-and-configuration-flexibility-2026-12-03). Review all 28 OPEN requirements individually for REQUIRED, OPTIONAL, PRODUCTION-SPECIFIC or NOT APPLICABLE classification, with rationale, dependencies, revised acceptance criteria if needed and explicit user approval. Preserve historical evidence and pending tests until review; no automatic closure or PASS for skipped tests. Functional correctness, protected infrastructure, destructive-operation safety, secret protection, independent verification and documentation remain mandatory. Review before affected execution/acceptance; no test executed or requirement reclassified in this policy update.

## ARCH-ENV-001 applicability review requirement — 2026-12-03

Apply [development configuration policy](../documentation/architecture/SecureHeadway-Infrastructure-Architecture.md#arch-env-001--development-environment-and-configuration-flexibility-2026-12-03). Review all 28 OPEN requirements individually for REQUIRED, OPTIONAL, PRODUCTION-SPECIFIC or NOT APPLICABLE classification, with rationale, dependencies, revised acceptance criteria if needed and explicit user approval. Preserve historical evidence and pending tests until review; no automatic closure or PASS for skipped tests. Functional correctness, protected infrastructure, destructive-operation safety, secret protection, independent verification and documentation remain mandatory. Review before affected execution/acceptance; no test executed or requirement reclassified in this policy update.

## Appendix F scoped finding reconciliation — 2026-12-03

| Finding | Disposition | Evidence | Remaining gate |
|---|---|---|---|
| F-F08 | CLOSED — verification-design defect only | Runbook F.4.2, F.4.13, F.4.16–17; 17/17 and V08 12/12 PASS, user accepted | Clean rebuild, effective precedence and CNI verification remain open |
| F-F09 | CLOSED — verification-design defect only | Runbook F.4.6, F.4.10, F.4.13–17; corrected diagnostic and operational guard PASS, user accepted | Trusted provenance and clean rebuild remain open |

[Authoritative runbook](../documentation/installation/AWX-Installation-Runbook.md). Nine cumulative F findings, two closed within scope, seven remaining for disposition. Existing 28 OPEN rebuild requirements unchanged; no test waived or newly passed. D-R11 and all pending negative/reboot tests retained. F-F04 provenance policy draft F.5 requires approval and evidence; not a closure.

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](../documentation/architecture/Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. Version-specific evidence and baseline identity required in future tests; existing 28 OPEN requirements unchanged, no new test pass or waiver.

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](../documentation/architecture/Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. Version-specific evidence and baseline identity required in future tests; 28 OPEN unchanged.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](../documentation/architecture/Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING; R01 historical at 7c0714d658f613964f4e0b40bb556306c1967b55. 14 lifecycle requirements separately pending; existing 28 OPEN unchanged. Future validation tests include protected resource denial, isolation, capacity, baseline/candidate, recovery and cleanup; no test passed by design publication.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](../documentation/architecture/Software-Version-Lifecycle-Design.md) — historical R02 preparation entry; formal acceptance recorded below. 14 lifecycle requirements separately pending; existing 28 OPEN unchanged. Future tests include protected resource denial, isolation, capacity, baseline/candidate, recovery and cleanup; no test passed by publication.

## SV-D01 — formal R02 acceptance (2026-12-03)

SW-VERSION-001–014 formally accepted by user; governing design acceptance commit 87fc6964500ea4d18b8fcd8820e0807bc13df018. APPROVED DESIGN — IMPLEMENTATION PENDING. SV-D01 approval recorded; reconciliation completion tracked in cumulative checkpoint. SV-D02–14 pending; 14 lifecycle requirements unimplemented; 28 existing rebuild requirements OPEN; seven remaining Appendix F findings and two scoped closures unchanged. All prior safety gates and limitations retained. AWX-012C.3.6.4.1 research NOT AUTHORIZED; stop for review. No implementation, infrastructure changes, downloads, release promotion or transition authorized. Earlier planning and draft status statements are historical, not current authorization.

## Manual AWX scope realignment — approved 2026-12-04

Current priority: independent manual AWX creation, operational verification, recovery and complete accepted manual runbook under ARCH-AWX-001 and DOC-RUNBOOK-001. SV-D01 remains COMPLETE; R02 and SW-VERSION-001–014 remain approved design, 14 requirements unimplemented. SV-D02–14 DEFERRED UNTIL ANSIBLE PHASE; no lifecycle framework implementation prerequisite for manual AWX completion. Reproducible infrastructure framework and proposed INFRA-CONFIG-001–010 deferred, not accepted design. Automated disposable provisioning, centralized registry, portable schemas, automated regression library and lifecycle orchestration deferred. Ordinary manual exact release selection, upstream provenance, checksum/trust checks, guarded installation, independent verification, recovery and documentation retained; no safety waiver. Manual evidence may later inform Ansible but does not complete lifecycle milestones. Existing 28 OPEN rebuild requirements, seven remaining Appendix F findings and two scoped closures unchanged. Separate Documentation Framework Design phase and final handover gates retained; no Ansible transition authorized. This decision supersedes earlier sequencing statements requiring lifecycle implementation before manual AWX. AWX-012C.3.6.4.1 manual source/compatibility research NOT AUTHORIZED until separate approval. No infrastructure changes, downloads or research authorized by this reconciliation.


## Local-only AWX and AWS automation direction — 2026-12-04

User direction: complete the manual AWX Installation Runbook, then independently recreate AWX as ubuntu-awx-02 from a new VM, preserving ubuntu-awx-01 as the reference. Manual rebuild, independent verification, recovery and formal acceptance remain required; no cloning or dependency on Ansible. New hostname-specific network, MAC, disk and filesystem inputs require separate approval; do not reuse historical identifiers blindly.

AWX shall be hosted exclusively on local Hyper-V, not AWS. Intended future role of ubuntu-awx-02 after manual acceptance and authorized transition: local Ansible development and orchestration controller for local testing, disposable AWS validation and eventual real AWS production. GitHub remains the authoritative source of playbooks, roles and sanitized documentation/evidence; local AWX synchronizes executable project copies. Proposed execution environments contain approved amazon.aws/community.aws collections and compatible Python AWS SDK dependencies. Credentials remain protected, never in the public repository; prefer short-lived scoped AWS authentication where feasible. AWS API provisioning can be initiated locally; private target access may require separately approved connectivity. No AWS-hosted AWX is required. Production workloads and essential monitoring/recovery must not depend on local AWX uptime.

Future design direction, not implementation approval: provision AWS validation resources on demand, verify, preserve evidence and tear down with independent cleanup checks; distinguish persistent artifacts/backups from disposable resources. Separate validation and production accounts/permissions, explicit target identity checks, production approval gates and teardown protection are proposed safeguards requiring design approval. Real production is persistent, not a disposable validation target. AWS resource charges can persist after compute stops; actual cost and resource inventory require later review. Repository layout, exact collections/versions, AWS services, authentication, connectivity, account design and controller retention decisions remain pending. No AWS artifact storage is required for Ansible source.

Phase boundary: no Ansible/AWS implementation, lifecycle framework, infrastructure changes, downloads or K3s research authorized. Existing 28 open rebuild requirements, seven remaining Appendix F findings, two scoped closures and approved SW-VERSION-001–014 design remain unchanged. SV-D02–14 and reproducible infrastructure framework remain deferred. Next step AWX-012C.3.6.4.1 remains NOT AUTHORIZED pending separate approval.


## AWX documentation separation — approved 2026-12-05

DOC-SEP-001–010 extend DOC-RUNBOOK-001: separate installation, research, history and verification; only approved current complete executable procedures in installation; preserve failed/superseded exact scripts separately; corrected scripts explain correction rationale in comments; distinguish observations from approved inputs; installation independent of reference VM; actual evidence separate; preserve all requirements/findings/evidence/acceptance; distinguish pending and verified; independently sufficient rebuild runbook. Operational recovery has a separate runbook.

The original mixed AWX-Installation-Runbook.md is preserved byte-for-byte in documentation/history/AWX-Implementation-History.md (blob dcf6e1685c42380cbd1ebf1bd8dd46f6b585b1b0). All former section/appendix references, including A–F, refer to that historical document unless explicitly designated otherwise. Migration mapping: original lines 1–4272 (entire file, exact blob authoritative) retained in history; A–F discovery and diagnostics indexed in documentation/research/AWX-Implementation-Research.md; original execution and acceptance evidence remains in history, future ubuntu-awx-02 evidence in verification/AWX-Clean-Rebuild-Verification.md; operational recovery preparation in documentation/operations/AWX-Recovery-Runbook.md. Installation-only draft replaces mixed runbook; complete procedure-by-procedure classification, correction comments, promotion and cross-reference audit remain pending. No historical script is authorized for rebuild by migration. All 28 open rebuild requirements, seven remaining Appendix F findings, two scoped closures, approved lifecycle design and phase deferrals unchanged. No infrastructure changes or research authorized. Next: complete and accept documentation migration before separately authorizing AWX-012C.3.6.4.1 research.

## Approved continuation — 2026-12-06

The user approved incremental customer-facing manual installation from a suitable unconfigured Windows host, targeting ubuntu-awx-02. ubuntu-awx-01 is protected research only, never an installation prerequisite. The governing DOC-SEP-001–033 requirements and execution order are in the Implementation Approach and Documentation Framework Design (2026-12-06 sections). Earlier full-migration-before-research sequencing is superseded. Start AWX-001 infrastructure planning and read-only Windows/Hyper-V host health research; publish approved installation scripts in the runbook and retrieve exact immutable revisions before execution. Record commit, revision, extracted script SHA-256, actual evidence and independent verification. Fresh-host branches not exercised remain untested. No execution authorized yet; no requirements closed. Ansible and reproducible infrastructure automation remain deferred.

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


## 2026-12-09 — AWX-002.5 R01 accepted

Administrator formally accepted corrected runtime: script integrity and syntax PASS; ISO-V01–15 all PASS; acquisition explicitly authorized; mode Downloaded; final size 4080486400 bytes. Implementation `c7539dc963dff4d00c0847a33a65d484259ba541`, SHA256 `1B5D4EB343840F65B25AB5224D753DE29CEBC0C2D20F1EB3D31797A39369208E`. Initial lock overload failure retained in prior checkpoint. Approved signing fingerprint 843938DF228D22F7B3742BC0D94AA3F0EFE21092; authenticated and permanent ISO SHA256 both 97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8. Process/User pointers agreed; machine scope unchanged. Final END marker PASS. Local paths, host identity and capacity omitted. Raw JSON not independently inspected; reuse, resume, replacement, negative paths and independent customer-host testing remain open. No VM creation or clean rebuild closure. Next AWX-002.6 — Collect and validate machine-specific parameters; design review only, execution not authorized.


### AWX-002.6–12 R02 — observed execution, 2026-12-09

Customer-provided console evidence: AWX-002.6 through AWX-002.11 PASS; AWX-002.12 REVIEW_REQUIRED (installer schema pending). Invalid processor input rejected and reprompted successfully; selected interface and gateway/DNS defaults displayed; lowercase confirmation accepted; password hashing and recomputation succeeded; user-data structural round-trip, meta-data, IMAPI seed creation and mounted label/root names/bytes checks passed. R01 failures retained: empty IPv4 terminated; later password phase failed with exact cause unconfirmed. No credentials, network identifiers or raw configuration published. Local artifacts not independently inspected. Full retry coverage, negative tests, reuse/replacement, independent host and actual installer validation remain open. User accepted proceeding to AWX-002.12 schema validation. No VM creation authorized; AWX-003 blocked pending readiness.
