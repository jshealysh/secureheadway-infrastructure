# AWX-to-Ansible Implementation Handover

## AWX-TRANSITION-001 — Controlled transition record

Created 2026-12-03 at user request. Status: DRAFT / NOT ACCEPTED / TRANSITION BLOCKED. This is a living preparation document, not authorization to start Ansible implementation. Finalize and explicitly accept only after AWX readiness and DOC-FRAMEWORK-001 acceptance.

## 1. Environment and governing decisions

ARCH-ENV-001: all local infrastructure is development/testing and production simulation only; no live production workloads. Favor simplicity, diagnostic access, experimentation and configurable controls. Production hardening, HA and compliance are not mandatory unless required for an approved development objective. Preserve credential protection, safe destructive-operation gates, independent verification and documentation. No verified infrastructure without verified documentation.

ARCH-AWX-001: AWX is independently manually deployed and recoverable without Ansible or an existing AWX instance. Administrator-initiated PowerShell/Bash scripts may assist deployment and verification. AWX is not an Ansible provisioning or destructive rebuild target.

## 2. Current preparation state

| Item | Status at creation |
|---|---|
| Appendix E | Accepted documentation; outstanding tests retained |
| Corrected Appendix F plan | Accepted, F.1.3 |
| Next AWX step | AWX-012C.3.6.1 historical evidence reconciliation; documentation only |
| Architecture document review | Pending explicit acceptance |
| ARCH-ENV-001 | Approved and recorded |
| AWX final readiness and recovery acceptance | Pending |
| DOC-FRAMEWORK-001 | Planned/open; 0/14 steps completed |
| Clean rebuild validation | 28 open requirements; individual development applicability review pending |
| AWX-TRANSITION-001 | Draft; not accepted |
| Target Ansible implementation | Not started |

These are recorded statuses, not new live observations. Consult Current State Index for subsequent changes.

## 3. Infrastructure baseline to reconcile at transition

| Component | Recorded identity | Boundary |
|---|---|---|
| Hyper-V host | 172.16.0.11 | Protected host |
| Development workstation | 172.16.0.14 | Administration |
| AWX | ubuntu-awx-01, 172.16.0.17 | Persistent, manual deployment |
| Target control plane | ubuntu-k8s-control-01, 172.16.0.50 | Ansible managed; authorized disposable target |
| Target worker 1 | ubuntu-k8s-worker-01, 172.16.0.51 | Same |
| Target worker 2 | ubuntu-k8s-worker-02, 172.16.0.52 | Same |
| PKI | ubuntu-pki-01, 172.16.0.16 | Persistent Ansible-managed; offline root separate |
| Reference cluster | 172.16.0.40–42 | Protected reference |
| External TimescaleDB | 172.16.0.12 | Protected external database |

Main LAN 172.16.0.0/24; no OPNsense involvement in AWX/target. Reconcile actual inventory, MACs, VIP assignments (.200/.201 documented, earlier .199 change unresolved), storage, versions, network and PKI details before affected work. Kubernetes owns pod lifecycle; Ansible provisions/configures/verifies target infrastructure. Planned components include Calico, Longhorn, MetalLB, Envoy Gateway, Grafana, Prometheus, Loki, Alloy, CI/CD and application workloads. Database remains external.

Recorded AWX baseline: Ubuntu 24.04.5 LTS, single-node K3s v1.37.2+k3s1, AWX Operator 2.19.1, AWX 24.6.1, PostgreSQL 15, 4 vCPU/12 GB RAM, 80 GB OS disk and 40 GB dedicated PostgreSQL disk, mount /var/lib/awx-postgresql, static retained PV. Historical values only; verify final configuration and compatibility before transition. No credentials or private keys in this document.

## 4. Transition acceptance gates

All gates pending final review unless explicitly recorded otherwise. No automatic transition.

| Gate | Required evidence | Status |
|---|---|---|
| T01 | Overall, AWX and target architecture explicitly accepted | Pending |
| T02 | Implementation Approach reconciled and accepted | Pending |
| T03 | Independent manual AWX installation runbook completed and accepted | Pending |
| T04 | AWX operational readiness verified against development requirements | Pending |
| T05 | AWX recovery procedures reviewed; applicable recovery tests accepted | Pending |
| T06 | All outstanding requirements individually classified, resolved or explicitly deferred with rationale; mandatory gates pass | Pending |
| T07 | DOC-FRAMEWORK-001 DOC-001–014 completed, non-destructive proof of concept and positive/negative tests accepted | Pending |
| T08 | GitHub documentation/evidence synchronized, sanitized and independently verified | Pending |
| T09 | Current State Index reconciled; final immutable timestamped checkpoint and exact repository baseline recorded | Pending |
| T10 | Final handover reviewed; first target implementation step identified | Pending |
| T11 | Explicit user authorization of AWX-TRANSITION-001 and new chat | Pending |

## 5. Controlled chat sequence

1. Current AWX manual deployment and documentation chat: complete AWX workstream and obtain explicit approval to transition.
2. Secure Headway — Documentation Framework Design: complete DOC-FRAMEWORK-001, including schemas, templates, traceability, independent semantic validation, sanitized publication and failure-blocking proof of concept.
3. Secure Headway — Ansible Automation Implementation: start only after T01–T11 accepted. Keep all chats in existing Staging and Production Setup and CI/CD automation project. Return to AWX workstream for management-platform issues; synchronize decisions through GitHub.

## 6. Implementation standards carried forward

One controlled step at a time; present plan and obtain approval before execution. Exact target, commands, comprehensive comments, BEGIN/END markers, PASS/FAIL/BLOCKED assertions, actual outputs and failure evidence. Stop dependent work on failed prerequisites. Incremental clean rebuilds (step 1, then 1+2, etc.) only on explicitly authorized targets. Preserve timestamped immutable cumulative checkpoints and verified Markdown/Mermaid documentation. Distinguish desired from independently observed state; classify requirements REQUIRED, OPTIONAL, PRODUCTION-SPECIFIC or NOT APPLICABLE with rationale and approval. Do not treat skipped tests as PASS. Public GitHub receives sanitized evidence only. Document Hyper-V-specific versus portable configuration and EKS/GKE deltas. Do not impose production controls merely for completeness.

## 7. Authoritative documents

- [Current State Index](../current-state-index.md)
- [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md)
- [Overall Infrastructure Architecture](../architecture/SecureHeadway-Infrastructure-Architecture.md)
- [AWX Architecture](../architecture/AWX-Architecture.md)
- [Ansible Target Infrastructure Architecture](../architecture/Ansible-Target-Infrastructure-Architecture.md)
- [AWX Installation Runbook](../installation/AWX-Installation-Runbook.md)
- [AWX Configuration Baseline](../configuration/AWX-Configuration-Baseline.md)
- [Documentation Framework Design](../framework/Documentation-Framework-Design.md)
- [Clean Rebuild Validation Register](../../verification/Clean-Rebuild-Validation-Register.md)
- [Lessons Learned](../Lessons-Learned.md)

Creation-time state index commit: 683a4c9ccde39ab7034a33b9820ab2f8b50363b7. This is not the final transition baseline. At finalization record exact accepted source commit(s), document versions, evidence references, unresolved issues, timestamp/timezone and immutable checkpoint. Record final handover publication commit separately to avoid self-referential commit identity.

## 8. Finalization fields

- AWX final verified configuration and evidence: PENDING
- Approved architecture and framework versions: PENDING
- Outstanding requirements/dispositions and restrictions: PENDING
- Final repository baseline and checkpoint: PENDING
- First target implementation step: PENDING (not yet approved)
- Transition authorization/date: PENDING
- New chat initialization prompt: DRAFT below

## 9. Draft new-chat initialization prompt

Do not use this prompt to initiate implementation until AWX-TRANSITION-001 is explicitly accepted.

> Begin Secure Headway Ansible Automation Implementation only after verifying accepted AWX-TRANSITION-001 in https://github.com/jshealysh/secureheadway-infrastructure. Retrieve this handover and all authoritative documents listed in section 7. Verify exact accepted baseline, current state, outstanding requirements, approved development profile and documentation framework. AWX is independently manually deployed; protect AWX, persistent PKI, reference cluster and external database. Only authorized target Kubernetes VMs may be routinely rebuilt. Present the first approved implementation step and prerequisites for review; do not execute or modify infrastructure without explicit authorization. Stop if acceptance, evidence or baseline is missing or inconsistent.

## 10. Creation limitations

No live infrastructure inspection, tests, configuration changes, new chats or transition acceptance performed. This draft carries recorded historical configuration and unresolved issues; final readiness and framework acceptance remain outstanding. Appendix F acceptance does not imply architecture acceptance. No existing validation requirement closed or waived.

## 11. User document approval — 2026-12-03

User stated “I approve the documents” following creation of this handover and updates to the Implementation Approach and Current State Index. Draft handover and proposed transition structure approved for continued planning. This is document approval, not final transition acceptance or evidence that T01–T11 have passed. Final readiness, framework implementation, baseline and explicit transition authorization remain pending. Separate architecture acceptance is not inferred from the general statement.

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](../architecture/Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. Final handover must identify accepted design, exact baseline revisions, pending gates and artifact availability; transition blocked.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](../architecture/Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING. Handover must carry R02 and outstanding validation environment dependencies; transition remains blocked.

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

## Approved restricted installation architecture — 2026-12-06

DOC-SEP-042–058 approved; full requirements in [Implementation Approach](https://github.com/jshealysh/secureheadway-infrastructure/blob/a5efe862e293d47fd4d4b6e10a8ed42f565a7858/documentation/SecureHeadway-Ansible-AWX-Implementation-Approach.md). Applies only to customer-facing manual ubuntu-awx-02 installation documents. Supersedes embedded executable/extracted-body requirements for migrated procedures: Markdown invocation supplies validated environment parameters to unchanged standalone executable retrieved from immutable approved commit/path and verified against published SHA-256. Record invocation revision, executable revision, commit/path, digest, private approved parameters and actual verification evidence separately. Existing acceptance evidence remains historical for its exact revision. Internal discovery/research/environment-specific diagnostics excluded and remain private under existing controls; Ansible separately designed later. No execution, requirement closure or transition authorized. Migration and runtime validation pending.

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

## 2026-12-10 — Client-facing requirements carried forward

[CLIENT-001–013](../SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-10--approved-client-facing-installation-and-agreement-maintenance-client-001013) govern the manual AWX phase and must inform future Ansible design. The recorded Secure Headway inventory in this handover is reference evidence, never a client default. Preserve client-specific discovery/configuration, standalone instructions, separation of internal evidence, actionable readiness gates, explicit safety authorization and prompt publication of approved agreements. Internal transition acceptance remains required; no formal customer milestone acceptance is required. No Ansible implementation or AWS provisioning authorized; transition remains blocked.

## 2026-12-26 — Limited PKI reference workstream; general transition remains pending

AWX-001–009 reference execution passed; AWX-010 is deferred and AWX-TRANSITION-001 is not accepted. The operator directed a separate [PKI implementation approach](../PKI/PKI-Implementation-Approach.md) and [client-independent, documentation-first Ansible design](../architecture/Client-Independent-Ansible-Implementation-Design.md). Planning this limited PKI increment is authorized; any overlapping controller test/job, PKI installation or configuration requires separate review and approval. The limited reference increment is not a waiver or completion of general Ansible transition gates, DOC-FRAMEWORK-001, lifecycle framework, protected target controls or future AWS design. Preserve earlier records and defer broader implementation. Follow the latest [Current State Index](../current-state-index.md#2026-12-26--pki-workstream-and-client-independent-ansible-direction).
