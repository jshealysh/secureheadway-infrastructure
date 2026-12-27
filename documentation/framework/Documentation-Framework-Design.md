# DOC-FRAMEWORK-001 — Documentation Framework Design and Validation

Established 2026-12-03 by user authorization to create the milestone.
Status: PLANNED / OPEN. Creation is not acceptance of detailed design or authorization to execute infrastructure changes.

## Purpose and transition boundary

No verified infrastructure without verified documentation. Documentation is a first-class deliverable and mandatory acceptance gate. Complete AWX manual deployment documentation and readiness review first; then open a separate chat within the existing project for Documentation Framework Design. Complete this milestone before AWX-TRANSITION-001 and before starting the Ansible Automation Implementation chat. Each transition requires explicit user approval. AWX remains independently manually deployed and recoverable without Ansible.

## Scope and deliverables

| Step | Design or implementation deliverable | Status |
|---|---|---|
| DOC-001 | Requirements and governing principles | Pending |
| DOC-002 | Repository structure, document taxonomy and ownership | Pending |
| DOC-003 | Naming, versioning, immutable timestamped checkpoints | Pending |
| DOC-004 | Machine-readable desired configuration and observed evidence schemas | Pending |
| DOC-005 | Requirement/task/test/evidence/document traceability | Pending |
| DOC-006 | Reusable Markdown templates | Pending |
| DOC-007 | Mermaid templates and diagram validation | Pending |
| DOC-008 | Generation mechanism and reproducibility | Pending |
| DOC-009 | Independent semantic and structural documentation validation | Pending |
| DOC-010 | Cumulative reporting, failure evidence and checkpoint management | Pending |
| DOC-011 | GitHub publication, sanitization, secret scanning and least privilege | Pending |
| DOC-012 | Non-destructive framework proof of concept | Pending |
| DOC-013 | Positive and negative validation tests | Pending |
| DOC-014 | Final framework documentation, verification and explicit acceptance | Pending |

Proposed deliverables under documentation/framework/: Documentation-Standards.md, Evidence-Schema.md, Traceability-Standards.md, Validation-Standards.md, Publication-Standards.md. This document is the milestone charter and evolving design index, not a completed framework. Review existing repository before approving extensions: documentation/templates/{markdown,mermaid,reports}, documentation/generated, documentation/transition, schemas/{verification,configuration,documentation}, tools/{documentation,validation,sanitization}, tests/documentation, reports/{documentation-validation,traceability}. Avoid duplicate template authorities; preserve existing ansible/templates and historical records.

## Governing requirements

- Approved architecture, requirements and decisions are manually governed; generated outputs never silently overwrite them.
- Collect actual state independently of configuration tasks; distinguish desired, observed, historical, unknown and failed states. Record target identity, step/run IDs, exact commands/tasks, timestamps, exit status, assertions, evidence references and source commit. Do not fabricate missing evidence.
- Use versioned schemas and reusable templates (Jinja2 proposed, subject to design approval). Generate Markdown and Mermaid from structured evidence; validate semantics against independently observed state, not merely template input.
- Preserve immutable timestamped checkpoints (YYYY-MM-DD_HH-mm-ss, explicit timezone and collision handling), cumulative rebuild history and partial failure evidence. No overwrite of historical evidence.
- Trace requirements through tasks, independent tests, actual results, generated documentation and acceptance. Record portability and AWS EKS/GKE deltas.
- Every step requires prerequisite gates, BEGIN/END markers, clear target, comments, PASS/FAIL/BLOCKED outcomes and explicit acceptance before dependent work. Failure must block acceptance and dependent steps; preserve sanitized failure reports without implying success.
- Public GitHub receives sanitized evidence only. Keep raw sensitive evidence in approved restricted storage; scan before publication, use least privilege, verify committed content, avoid self-triggering loops. No credentials, tokens, private keys or unfiltered sensitive outputs.
- No destructive proof of concept. Use synthetic fixtures or separately authorized read-only observations. Protect AWX, reference cluster, persistent PKI and external TimescaleDB. Target destructive rebuilds require separate explicit approval.

## Proposed workflow

```mermaid
flowchart TD
    R[Approved requirements and desired configuration] --> I[Authorized implementation]
    I --> V[Independent observed-state verification]
    V --> E[Structured evidence]
    E --> G[Markdown and Mermaid generation]
    G --> D[Semantic and structural validation]
    V --> D
    D -->|Pass| S[Sanitization and publication gate]
    S -->|Pass| P[GitHub publication and exact retrieval verification]
    P --> A[Explicit milestone acceptance]
    V -->|Fail| F[Preserve restricted evidence and sanitized failure report]
    D -->|Fail| F
    S -->|Fail| F
    P -->|Fail| F
    F --> B[Block dependent work]
```

## Acceptance criteria

All DOC-001–014 deliverables reviewed; schemas/templates/versioning approved; proof of concept demonstrates actual evidence collection or clearly labeled fixtures, generation, independent validation and safe publication; positive and negative tests demonstrate missing evidence, incorrect state, invalid schema, broken traceability, invalid diagram, secret detection and publication failure block acceptance. Verify immutable checkpoints, reproducibility, failure preservation and GitHub retrieval. Define actual test matrix and expected outcomes before execution. All mandatory tests must pass; unresolved issues recorded and explicitly reviewed, never silently waived. User explicitly accepts framework before AWX-TRANSITION-001. No target automation implementation before both AWX readiness and framework acceptance.

## Continuation

Current work remains AWX architecture review and Appendix F planning; next AWX-012C.3.6.1 only after explicit acceptance. DOC-001 begins after AWX workstream completion and user-approved chat transition. Final handover proposed at documentation/transition/AWX-to-Ansible-Implementation-Handover.md with exact repository baseline, accepted documents, open requirements and first approved implementation step. No infrastructure changes or runtime tests authorized by this charter.

References: [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md), [Current State Index](../current-state-index.md), [Overall Architecture](../architecture/SecureHeadway-Infrastructure-Architecture.md), [Target Architecture](../architecture/Ansible-Target-Infrastructure-Architecture.md), [AWX Architecture](../architecture/AWX-Architecture.md).

## ARCH-ENV-001 — Development-aware documentation and validation

Apply [development configuration policy](../architecture/SecureHeadway-Infrastructure-Architecture.md#arch-env-001--development-environment-and-configuration-flexibility-2026-12-03). DOC-001–014 remain pending. Schemas, templates and reports must identify environment/profile, requirement applicability (REQUIRED, OPTIONAL, PRODUCTION-SPECIFIC, NOT APPLICABLE), rationale, approval, desired/observed state and test outcome separately. Optional disabled controls are not failures when consistent with approved configuration; unapproved exclusions, missing required evidence and mismatches must block acceptance. Preserve historical results; distinguish skipped/not applicable from PASS. Include positive and negative applicability tests in DOC-013. Keep tooling simple and development-oriented; no production compliance or enterprise hardening framework required. Sanitization, credential protection, independent validation and immutable evidence remain mandatory.

## DOC-RUNBOOK-001 — Approved procedure identity and validation requirements

Approved 2026-12-03. Incorporate into DOC-001/002/003/004/005/006/009/010/013/014 without closing any milestone. Stable step ID, revision, designated-current flag, status, target/account, classification, prerequisites/dependency IDs, complete procedure reference, expected results, independent assertions, evidence and acceptance references, next step, supersedes/superseded-by links. Separate authoritative rebuild index, diagnostic/recovery procedures and immutable historical evidence. CURRENT — PENDING VALIDATION cannot execute as a rebuild step; CURRENT — VERIFIED requires applicable independent verification and explicit acceptance. Failed/superseded DO NOT EXECUTE; diagnostic only excluded. Missing current designation is permitted during drafting only and blocks final acceptance. Validate uniqueness, reference resolution, dependency order/cycles, complete script presence, revision/evidence consistency, required acceptance and validation scope, no diagnostic/failed/superseded executable entries, no ambiguous or missing required steps. Negative tests must cover duplicate current revisions, missing scripts, broken links, invalid order, superseded/diagnostic entries and unverified replacements; positive tests cover accepted replacement and preserved history. Correct full procedure, syntax validate embedded languages, independently verify, accept, supersede, update index and verify publication. Framework implementation/testing remains pending; no production compliance expansion. See [runbook](../installation/AWX-Installation-Runbook.md#0-master-rebuild-execution-index--doc-runbook-001).

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](../architecture/Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. DOC-001–014 to incorporate version registry schemas, immutable references, desired/observed evidence, compatibility and promotion traceability, positive/negative fixtures; no milestone closed.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](../architecture/Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING; R01 historical at 7c0714d658f613964f4e0b40bb556306c1967b55. DOC-001–014 incorporate validation request/ownership/lease manifests, stable test IDs and revisions, baseline/candidate comparison, cleanup evidence, negative fixtures, sanitized publication and semantic validation.

## SV-D01 — formal R02 acceptance (2026-12-03)

SW-VERSION-001–014 formally accepted by user; governing design acceptance commit 87fc6964500ea4d18b8fcd8820e0807bc13df018. APPROVED DESIGN — IMPLEMENTATION PENDING. SV-D01 approval recorded; reconciliation completion tracked in cumulative checkpoint. SV-D02–14 pending; 14 lifecycle requirements unimplemented; 28 existing rebuild requirements OPEN; seven remaining Appendix F findings and two scoped closures unchanged. All prior safety gates and limitations retained. AWX-012C.3.6.4.1 research NOT AUTHORIZED; stop for review. No implementation, infrastructure changes, downloads, release promotion or transition authorized.

## Manual AWX scope realignment — approved 2026-12-04

Current priority: independent manual AWX creation, operational verification, recovery and complete accepted manual runbook under ARCH-AWX-001 and DOC-RUNBOOK-001. SV-D01 remains COMPLETE; R02 and SW-VERSION-001–014 remain approved design, 14 requirements unimplemented. SV-D02–14 DEFERRED UNTIL ANSIBLE PHASE; no lifecycle framework implementation prerequisite for manual AWX completion. Reproducible infrastructure framework and proposed INFRA-CONFIG-001–010 deferred, not accepted design. Automated disposable provisioning, centralized registry, portable schemas, automated regression library and lifecycle orchestration deferred. Ordinary manual exact release selection, upstream provenance, checksum/trust checks, guarded installation, independent verification, recovery and documentation retained; no safety waiver. Manual evidence may later inform Ansible but does not complete lifecycle milestones. Existing 28 OPEN rebuild requirements, seven remaining Appendix F findings and two scoped closures unchanged. Separate Documentation Framework Design phase and final handover gates retained; no Ansible transition authorized. This decision supersedes earlier sequencing statements requiring lifecycle implementation before manual AWX. AWX-012C.3.6.4.1 manual source/compatibility research NOT AUTHORIZED until separate approval. No infrastructure changes, downloads or research authorized by this reconciliation.


## AWX documentation separation — approved 2026-12-05

DOC-SEP-001–010 extend DOC-RUNBOOK-001: separate installation, research, history and verification; only approved current complete executable procedures in installation; preserve failed/superseded exact scripts separately; corrected scripts explain correction rationale in comments; distinguish observations from approved inputs; installation independent of reference VM; actual evidence separate; preserve all requirements/findings/evidence/acceptance; distinguish pending and verified; independently sufficient rebuild runbook. Operational recovery has a separate runbook.

The original mixed AWX-Installation-Runbook.md is preserved byte-for-byte in documentation/history/AWX-Implementation-History.md (blob dcf6e1685c42380cbd1ebf1bd8dd46f6b585b1b0). All former section/appendix references, including A–F, refer to that historical document unless explicitly designated otherwise. Migration mapping: original lines 1–4272 (entire file, exact blob authoritative) retained in history; A–F discovery and diagnostics indexed in documentation/research/AWX-Implementation-Research.md; original execution and acceptance evidence remains in history, future ubuntu-awx-02 evidence in verification/AWX-Clean-Rebuild-Verification.md; operational recovery preparation in documentation/operations/AWX-Recovery-Runbook.md. Installation-only draft replaces mixed runbook; complete procedure-by-procedure classification, correction comments, promotion and cross-reference audit remain pending. No historical script is authorized for rebuild by migration. All 28 open rebuild requirements, seven remaining Appendix F findings, two scoped closures, approved lifecycle design and phase deferrals unchanged. No infrastructure changes or research authorized. Next: complete and accept documentation migration before separately authorizing AWX-012C.3.6.4.1 research.

## Approved incremental from-scratch AWX implementation — 2026-12-06

User approved the customer-facing manual build of ubuntu-awx-02 from the beginning, with ubuntu-awx-01 protected as a research reference only. This supersedes the earlier sequencing gate requiring full migration before K3s research: research, prepare, approve, publish, independently retrieve, execute and verify each logical step in order. K3s research remains deferred until its step and separate authorization. No infrastructure execution is authorized by this documentation update. Existing requirements and findings remain open; Ansible and reproducible infrastructure automation remain deferred.

### Approved DOC-SEP extensions

| ID | Requirement |
|---|---|
| DOC-SEP-011 | Published installation runbook is authoritative for installation scripts. |
| DOC-SEP-012 | Retrieve scripts from approved immutable GitHub revision before execution. |
| DOC-SEP-013 | Record commit, script revision and SHA-256 of exact extracted bytes. |
| DOC-SEP-014 | Publish and independently verify corrections before execution. |
| DOC-SEP-015 | No modification outside controlled approval process. |
| DOC-SEP-016 | Clean rebuild demonstrates use of published runbook. |
| DOC-SEP-017 | Write for customer comprehension and maintainability. |
| DOC-SEP-018 | Prefer over-documentation. |
| DOC-SEP-019 | Explain purpose and rationale of every logical code section. |
| DOC-SEP-020 | Explain significant commands, parameters, variables and conditions. |
| DOC-SEP-021 | Document safety guards and failure handling. |
| DOC-SEP-022 | Identify customer-specific configuration. |
| DOC-SEP-023 | Explain relevant correction rationale in current comments. |
| DOC-SEP-024 | Documentation completeness is an acceptance gate. |
| DOC-SEP-025 | No dependency on chat history. |
| DOC-SEP-026 | Distinguish environment-specific and general guidance. |
| DOC-SEP-027 | Start from a suitable unconfigured Windows host. |
| DOC-SEP-028 | Document installation or verification of every prerequisite. |
| DOC-SEP-029 | No dependency on reference AWX VM. |
| DOC-SEP-030 | Explain selection of environment-specific values. |
| DOC-SEP-031 | Verify existing infrastructure before changes. |
| DOC-SEP-032 | No undocumented manual configuration. |
| DOC-SEP-033 | Explain how and why each activity is performed. |

### Execution order

1. AWX-001: infrastructure planning, Windows prerequisites, host health, Hyper-V installation or verification.
2. Hyper-V networking and storage configuration; approve unique VM identity and resource allocation.
3. Ubuntu media verification and NoCloud preparation; create VM with OS disk only; install and verify Ubuntu before attaching database disk.
4. Dedicated PostgreSQL disk, Ubuntu prerequisites, K3s provenance and installation, persistent storage, operator, AWX, administrative access, operational and recovery verification, final acceptance.

Each step requires explicit target, prerequisites, detailed comments, complete script, expected results, independent verification, approval before execution and sanitized evidence. Fresh-host installation branches not exercised on the existing host remain explicitly untested. First activity: AWX-001 planning and read-only host health research; no script execution yet. New IP, MAC, paths and capacity remain unapproved. Historical migration and cross-reference audit continue incrementally; no findings closed.

## Approved customer/internal separation — DOC-SEP-034–040 (2026-12-06)

- DOC-SEP-034: Internal research may inspect an existing reference VM.
- DOC-SEP-035: Customer installation must never depend on an existing AWX VM.
- DOC-SEP-036: Distinguish internal research from customer installation and verification scripts.
- DOC-SEP-037: Translate research into complete independently executable customer procedures.
- DOC-SEP-038: Customer verification operates on the customer's environment at the appropriate installation stage.
- DOC-SEP-039: Do not publish private implementation issues or diagnostic evidence in customer-facing documentation.
- DOC-SEP-040: Final acceptance requires a complete installation using only published customer procedures and documented prerequisites.

Customer hardware guide: documentation/installation/AWX-Hardware-Verification.md (commit 3b9dfeeb17d1f9456442ca78d354f89ff6848625). Public research navigation stub: documentation/research/AWX-Implementation-Research.md (commit 7be74f7098e7d79262c1a4fd66daaa22d9b95eba). Internal reference research and private evidence must remain outside the public repository. Existing historical documents and Git history require separate private archival and disclosure review; no history rewrite authorized or performed. No infrastructure changes, acceptance closure or execution authorization implied. Customer hardware scripts are adapted candidates, not exact executed bytes.

## DOC-SEP-041 — Script identifier consistency (approved 2026-12-06)

Every future installation script must use the exact runbook section ID and revision consistently in heading, header comments, BEGIN/END markers, generated filenames, evidence and acceptance records. Include target in markers. Any byte change requires a new revision, immutable historical reference, recalculated template/configured hashes as applicable, independent publication verification and runtime validation before acceptance. Do not silently rename accepted historical evidence. AWX-001.3.3/.4/.5 R02 apply this standard; existing earlier scripts retain historical IDs until controlled revision.

## Approved manual installation script architecture — DOC-SEP-042–058 (2026-12-06)

| ID | Requirement |
|---|---|
| DOC-SEP-042 | Applies exclusively to customer-facing installation documents for manual creation of ubuntu-awx-02. |
| DOC-SEP-043 | Customer-facing installation documents requiring executable scripts have associated script subdirectories. |
| DOC-SEP-044 | Maintain complete executable scripts as individual source files. |
| DOC-SEP-045 | Markdown contains complete, extensively commented invocation scripts. |
| DOC-SEP-046 | Clearly identify environment-specific parameters in invocation scripts. |
| DOC-SEP-047 | Executable scripts receive and validate parameters without source modification. |
| DOC-SEP-048 | Retrieve executable files from approved immutable GitHub revisions and verify published SHA-256 digests. |
| DOC-SEP-049 | Apply DOC-SEP-041 identifier, revision, filename, marker and evidence consistency. |
| DOC-SEP-050 | Retain explicit execution approval and independent verification. |
| DOC-SEP-051 | Extensively document executable and invocation scripts. |
| DOC-SEP-052 | Preserve historical and superseded revisions. |
| DOC-SEP-053 | Keep customer-specific parameters and execution evidence private where appropriate. |
| DOC-SEP-054 | Design Ansible architecture, configuration and execution standards separately in the Ansible phase. |
| DOC-SEP-055 | Exclude internal discovery, research, diagnostic and environment-specific investigation scripts from this architecture. |
| DOC-SEP-056 | Translate applicable internal findings into independent reusable customer installation procedures. |
| DOC-SEP-057 | Customer installation must not depend on internal discovery scripts, research documents or existing reference infrastructure. |
| DOC-SEP-058 | Internal discovery retains existing safety, documentation, approval and verification requirements. |

For this restricted scope, DOC-SEP-042–058 supersede the embedded executable requirement in DOC-SEP-002/011–013 and subsequent relocation decisions: Markdown is authoritative for procedure and invocation; the linked standalone file is authoritative for executable bytes. Record immutable script commit/path, revision, SHA-256 of unchanged downloaded bytes, approved parameter values separately in private evidence, invocation revision and actual results. Validate parameters, syntax and checksum before explicit execution approval; recheck checksum immediately before invocation. No source substitution or customer-specific executable hash required. Preserve historical accepted evidence without attributing it to new revisions. No centralized configuration or common execution framework required. Directories: documentation/installation/installation-runbook-scripts and documentation/installation/hardware-verification-scripts. Internal research remains private and unchanged; customer-facing optional hardware diagnostics are in scope, internal environment-specific diagnostics are not. No Ansible implementation, infrastructure execution or requirement closure authorized. Incremental migration: AWX-001.2, AWX-001.3, optional customer hardware diagnostic; review and validate each migrated procedure separately. Until migrated and validated, existing embedded procedures are historical or pending as previously designated, not authorized by this change.

## Approved non-interactive installation architecture — DOC-SEP-059–068 (2026-12-07)

| ID | Requirement |
|---|---|
| DOC-SEP-059 | Customer-facing installation scripts support non-interactive execution. |
| DOC-SEP-060 | Customer invocation supplies all required environment-specific values. |
| DOC-SEP-061 | Parameterized invocation scripts are individual files in the associated script directory. |
| DOC-SEP-062 | Installation documents explain how to obtain every required parameter. |
| DOC-SEP-063 | Identify target, execution environment, exact commands, expected output and interpretation. |
| DOC-SEP-064 | Missing or invalid required values terminate without interactive prompting. |
| DOC-SEP-065 | Explicit execution authorization parameter defaults to no execution. |
| DOC-SEP-066 | Verify immutable source and SHA-256 of both invocation and executable files. |
| DOC-SEP-067 | Distinguish observed, customer-selected and approved values. |
| DOC-SEP-068 | Apply exclusively to customer-facing manual ubuntu-awx-02 installation documents. |

This extends DOC-SEP-042–058: Markdown contains the complete customer caller, which verifies the standalone parameterized invocation before calling it; that invocation verifies the standalone executable before calling it. Both files remain unchanged. No Read-Host or mandatory parameter prompts. Preparation and execution are distinct; preparation may download and parse files and run the verified preparation-only invocation but must not run the installation executable. Explicit external authorization is required before setting the Boolean execution flag true; a flag is not authentication or independent approval evidence. Record both immutable commits/paths, digests, revisions, approved inputs, mode and actual results privately. Revalidate on each run. No common framework, internal discovery migration or Ansible implementation. Existing procedures pending migration remain blocked as previously designated.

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


## 2026-12-07 — Approved customer-facing instructional approach

Customer-facing installation documentation shall be instructional, self-contained and task-oriented. Provide purpose, target, prerequisites, configuration acquisition and validation, complete execution instructions, expected results, verification, troubleshooting and next step. Customers do not participate in internal formal milestone acceptance, signatures, approval registers, publication verification or documentation administration. Retain technical safety gates, explicit confirmation of intended targets and configuration values before changes, and stop/reverify on failure. Internal implementation governance, administrator acceptance of project milestones, evidence and independent publication verification remain in internal project records. AWX-001.8 customer title becomes Final host preparation and configuration planning; internal AWX-001.8 documentation and formal acceptance remains pending until the revised customer procedure is developed and verified. No infrastructure changes or AWX-002 authorization.

## 2026-12-26 — Documentation-first PKI reference increment

User reaffirmed that Ansible documentation is an executable, first-class deliverable for independently configured and repeatable client environments. [ANSIBLE-CLIENT-001 / INFRA-009–010](../architecture/Client-Independent-Ansible-Implementation-Design.md#5-documentation-as-an-executable-deliverable) establishes the required workflow: collect allowlisted actual state, independently verify, generate client-specific Markdown/diagrams and structured evidence, validate against observed state and disclosure policy, retain private client artifacts, and independently verify approved sanitized publication. Missing or inconsistent documentation, verification failure or required publication failure blocks internal milestone acceptance. Customer-facing instructions remain standalone, actionable and free of internal acceptance paperwork.

[PKI](../PKI/PKI-Implementation-Approach.md) is the first limited reference for incremental templates, observations, verification and documentation validation. This is a planned, scoped application of DOC-FRAMEWORK-001 and DOC-RUNBOOK-001; no DOC-001–014 requirement is closed, no full framework proof of concept or AWX-TRANSITION-001 acceptance is claimed, and no existing AWX history or procedures are relocated. Full documentation and software lifecycle implementation remains deferred outside this increment. Explicit approval required before implementation.

## 2026-12-27 — Approved PKI documentation and client artifact contract

[PKI-DOC-001–014](../PKI/PKI-Implementation-Scope.md#approved-documentation-and-repository-requirements) records the first scoped implementation requirements: one authoritative client configuration, component-organized authored documentation, structured independently verified observations, automatic generation and semantic validation, persistent client-private artifact storage outside ephemeral AWX jobs and managed target, immutable history, integrity and sanitized publication readback. [REL-001–009](../architecture/Infrastructure-Release-and-Distribution-Design.md) separates shared development from curated package and private client execution. No dependency on internal development documentation for clients. Implement the minimum increment required during PKI, then separate release packaging/testing. No DOC-001–014 or general documentation framework/transition acceptance claimed.
