# Secure Headway Infrastructure — AWX-CD-001A.1
## Existing AWX Installation Remediation Plan

Revision R02 | 2026-12-27 | Approved remediation planning baseline — implementation and runtime validation pending. Supersedes the proposed conservative RAM/OS minimums in R01.

> **Subsequent scope decision (2026-12-27):** The operator explicitly rejected CD-F02.2 (database default/planning correction) and CD-F03.3 (new early database minimum), and approved the other five proposed corrections. The original R02 text below remains the historical planning baseline; its database change proposals are superseded by the [AWX-CD-001A.2 implementation record](AWX-CD-001A.2-Configuration-and-Capacity-Remediation-Implementation-R01.md). Existing database defaults, configured range, storage checks, downstream AWX-006 gate and fixed PV design are unchanged. Neither excluded finding is closed.

### 1. Objective and authority

User approved continuing AWX-CD-001A (existing implementation remediation). This first subactivity establishes the remediation plan and acceptance criteria based on AWX-CD-001 R01. Correct the authoritative AWX installation before extraction/distribution; preserve previously approved REL-001–009, CLIENT-001–013, software lifecycle governance and historical acceptance. Keep development GitHub commit/path/checksum retrieval temporarily; AWX-CD-002 is the separate release resolver work. No modifications to reference infrastructure, source code, production state, credentials, trust, or repository during planning. No change to separately approved PKI sequencing assumed; coordinate AWX-010 overlap with PKI-004 before execution.

Baseline verified: jshealysh/secureheadway-infrastructure, main, commit dcd64fe1feec075b757f3056fc3ee93d4a21c0db, unchanged from inventory. Prior review established 35 current script candidates and immutable SHA-256 matches, not client runtime readiness. Re-read current installation sources and relevant governance. The 2026-12-26/27 current-state index records AWX-001–009 reference PASS and AWX-010 deferred, not complete.

### 1.1 Approved configuration governing principle (2026-12-27)

- **Default values** — recommended starting configuration that the customer can change.
- **Minimum requirements** — technically justified constraints enforced by installation and verification scripts.
- **Customer-specific values** — hostname, IP address, storage paths, network switch and other environment-specific settings.
- **Discovered values** — information automatically collected from the customer's host.

**We should only modify scripts where a genuine deficiency or inconsistency exists.** Preserve working configuration selection, valid defaults, accepted reference evidence and existing protections. Reference planning examples/defaults are not mandatory provisioning values. An existing default is not itself a defect. Distinguish resource reservations from actual guest memory and free filesystem capacity; don't convert tested reference sizing into unsupported mandatory floors. The operator subsequently accepted this revised plan and authorized publication of the planning documentation on 2026-12-27. This is not blanket approval of future source edits, release pins, or infrastructure actions.

### 2. Remediation activities

| Activity | Findings | Scope / output |
|---|---|---|
| AWX-CD-001A.1 | All | Plan, dependency impact and acceptance (this document). |
| AWX-CD-001A.2 | CD-F02, CD-F03 | Correct host discovery and capacity selection, downstream verification compatibility, and guides. |
| AWX-CD-001A.3 | CD-F04 | Complete new host paths including Hyper-V and external switch, and new/upgrade Git installation. |
| AWX-CD-001A.4 | CD-F05 | Validate existing exact dependencies and document controlled acquisition/change; no full software lifecycle framework or automatic upgrades. |
| AWX-CD-001A.5 | CD-F06 | Complete AWX-010 controller setup and isolated test job, coordinating PKI-004 overlap. |
| AWX-CD-001A.6 | CD-F07 | Approve and implement independent recovery and backup/restore; persistent data and identity protected. |
| AWX-CD-001A.7 | CD-F06, CD-F08 | AWX-011/012 final checks, client-facing runbook and installation closure. |
| AWX-CD-001A.8 | All | Cumulative independent GitHub publication/readback verification and continuation checkpoint. |
| AWX-CD-001B (later) | CD-F09 | Clean installation of coherent corrected revision set with new isolated target and fresh artifacts, using existing dev retrieval. Internal repository access is permitted for the corrected development baseline test; block access for eventual independent client-release qualification. |

Incremental publication and independent readback after each separately approved correction; don't publish incompatible stage revisions as the current executable procedure. AWX-CD-001A does not itself qualify a client package. Preserve historical files and evidence; visibility changes and release authentication/distribution (CD-F01/F10) belong to later authorized work.

### 3. AWX-CD-001A.2 — first implementation package

#### 3.1 CD-F02: Host readiness must not assume target name or user choices

AWX-001.6-R01.ps1 lines 25–28 and 83–103 set target ubuntu-awx-02, 12 GiB RAM, 4 vCPU and 120 GiB aggregate disk (80+40), then fail on its presence. On the reference host that VM already exists and is protected, yet unrelated new client VM may be entirely valid. The planning values do not themselves provision the VM. The genuine target-name defect is the collision check against the fixed reference name; final name collision checks already belong to AWX-002.3/002.6–12 and AWX-003. The guide also has 40 GiB database planning and associated 120 GiB combined figures in sections AWX-001.6 and AWX-001.8.3/.6, inconsistent with the actual downstream 100 GiB DB requirement. Current design already discovers the host; retain that. Proposed: revise AWX-001.6 into read-only host capability/placement inventory, no hardcoded target name and no duplicate mandatory data entry. Display recommended planning defaults, technically justified constraints and discovered host resources separately from client-selected values; actual name, paths, CPU, memory, reserve, capacity, MAC and IP validated in AWX-002 configuration and rechecked immediately before AWX-003 provisioning. AWX-002.3 already accepts InstallationRoot and VMName and establishes the per-installation pointer. Do not introduce a second configuration file or move the configuration process to AWX-001. Review client examples (not executable constants). Preserve no-switch/no-capacity stop and explicit host confirmation; do not modify Hyper-V during discovery.

Candidate files: AWX-001.6-R01.ps1 -> R02; AWX-001.6.1-R01.ps1 -> R02 to pin the new executable commit and SHA-256; host preparation guide inline AWX-001.6.2 caller -> reviewed new pin. Update AWX-001.8 guidance, master runbook, relevant storage/VM/K3s/application guides. Proposed revisions must be confirmed against main at implementation. Preserve prior revision and its evidence.

#### 3.2 CD-F03: Align configuration constraint with downstream consumers

| Quantity | Existing AWX-002.6-12 R09 accepted range / default | Existing downstream gate | Proposed default | Narrow correction / minimum requirement |
|---|---|---|---|---|
| vCPU | 1..host CPU / 4 | AWX-007 guest >=2; AWX-008 guest >=4 | 4 (unchanged) | Reject fewer than four for this supported full installation; retain host capacity validation and allow more |
| Static startup RAM | >=4 GiB / 12 GiB | AWX-007 guest MemTotal >=4 GiB; AWX-008 >=8 GiB guest-visible RAM | 12 GiB (unchanged) | Reject configured startup RAM that cannot satisfy guest-visible minimum. A configured 8 GiB is not necessarily 8 GiB usable; determine a justified input bound/headroom from actual evidence and retain guest MemTotal verification. Do not impose 12 GiB as an unqualified minimum. |
| OS VHDX | 25..65536 GiB / 80 GiB | AWX-006/007 guest free OS >=5 GiB; AWX-008 >=15 GiB free OS | 80 GiB (unchanged) | Preserve existing configured disk range unless a different floor is technically justified. Explain filesystem space requirement, verify actual free space at the earliest applicable point and immediately before dependent stages; do not set 80 GiB mandatory solely because tested. |
| DB VHDX | 10..65536 GiB / 40 GiB | AWX-006 host + guest >=100 GiB; PV fixed 80 GiB | 100 GiB (proposed correction) | Align new-installation minimum with existing 100 GiB guard, allow larger values, do not resize existing disks |
| PostgreSQL PV | Later fixed 80 GiB | Existing K3s/guest/runtime evidence | 80 GiB fixed baseline | Retain approved fixed PV design; it is not a default customer input today |
| Additional host RAM reserve | 1+ GiB / 8 GiB | Actual available host capacity minus startup allocation and reserve | 8 GiB (unchanged) | Keep existing configurable range and host capacity validation; no double-count of running VMs |

The 12 GiB startup RAM and 80 GiB OS disk values remain changeable recommended defaults, not established technical minimums. A configured VHDX size does not guarantee free filesystem space; installed memory differs from Linux MemTotal. Keep existing runtime gates. Do not invent a precise configured RAM/VHDX floor without evidence. Show reasons for constraints, reprompt genuinely invalid saved defaults instead of looping on them, use no silent clamping or migration, preserve previous accepted config and target protection. Keep existing full dynamic-disk budget per drive including VM overhead and per-volume reserve. 180 GiB is only the recommended default disk-capacity subtotal before overhead/reserve/artifact space (80+100), not a required total. Validate known constraints before saving READY or creating VM/VHDX; recheck at AWX-003 and before underlying mutating storage activity; guest-dependent requirements are verified when observable. No resize or change to existing installed AWX. Keep existing configuration schema when possible and trust/identity checks. The narrowed proposal still requires review of exact changes before implementation.

Evidence: AWX-002.6-12-R09.ps1 L537–556; AWX-003-R07.ps1 L96, L113–121; AWX-006-R02.ps1 L426; AWX-006-Guest-R02.sh L636/684; AWX-007-Guest-R02.sh L867; AWX-008-Guest-R03.sh L1070. Observed previous script accepts 1 CPU and 4 GiB RAM, although app requires 4 and 8 GiB guest-visible; DB mismatch is not the only risk.

#### 3.3 Revision impact (important)

Do not revise a downstream script solely to increase its revision number. A genuine change to AWX-002 preparation evidence may nevertheless require coordinated compatibility changes: AWX-003 R07 accepts only R08/R09 preparation readiness, AWX-003V R06 accepts R08/R09 readiness and R06/R07 VM preparation. AWX-004 through AWX-009 all require VM verification Revision R06 and specific prior-stage revisions. The following is the potential impact set, not a mandatory list of edits; include only confirmed changes required to prevent rejection of legitimate new evidence or enforce justified constraints. Preserve existing supported historical paths and checks.

| Current | Candidate | Nature |
|---|---|---|
| AWX-002.6-12 R09 | R10 | Correct sizing + stale default handling + existing evidence checks |
| AWX-003 R07 | R08 | Accept the approved new readiness revision; reject unsupported current fresh-install capacity again |
| AWX-003V R06 | R07 | Accept approved R10/R08 producer chain; continue VM/OS verification |
| AWX-004 R02 | R03 | If needed, accept only approved compatible VM evidence; ensure actual DB requirement before mutation; update own revision only if changed |
| AWX-005 R01 | R02 | Approved producer compatibility/own evidence revision |
| AWX-006 R02 | R03 | Approved producer compatibility/own evidence revision; preserve 100/80 guard |
| AWX-007 R02 | R03 | Approved producer compatibility/own evidence revision |
| AWX-008 R03 | R04 | Approved producer compatibility/own evidence revision, keep app logic unless justified |
| AWX-009 R01 | R02 | Approved producer compatibility/own evidence revision; preserve persistence semantics |

Review AWX-003C R02 and AWX-003-Reset R03; no explicit producer version checks found, retain byte-identical if verified compatible. Review all six guest scripts/pins; don't change guest versions merely to align filenames; controller/guest pair can use different revisions if exact digest/interface verified. Use explicit allowed producer/stage and evidence format compatibility for revised products; do not accept arbitrary revisions or falsify Revision field, and do not broaden compatibility of in-progress or partially recovered attempts without tests. All new source revisions need honest identifiers, new pins in associated guide entrypoints, and exact downstream identity/hash/token checks. Existing approved revision set remains available for reference-specific read-only maintenance without migration. Avoid general shared evidence framework in this phase; choose simple narrowly scoped compatible guards. Preserve distinct recovery prerequisites. Test complete coherent new chain and reject mixed/unknown or tampered evidence. Publish linked revision set and updated guide pointers together after verifying exact archived executable bytes. Review source before implementation for naming/path collision and any additional transitive edges.

#### 3.4 First package checks

- New name on host where protected reference exists: no false collision. Actual duplicate target blocked during configuration and provisioning. No host/switch/disk/VM mutations in AWX-001.6.
- User-selected CPU, memory, OS/DB sizes validated at collection and before mutation. Boundary checks 3/4 vCPU and 99/100 GiB DB: reject/accept subject to actual capacity. Test valid non-default RAM and OS sizes, technically justified invalid values, guest-visible memory and free filesystem thresholds; do not reject merely because below 12/80. Validate saved defaults against actual constraints; explain and reprompt only if genuinely invalid, not silent migration. More capacity allowed if suitable. Invalid paths, conflicting pointers, insufficient same/separate-volume budgets, CPU/memory reserve, no external switch, collision, cancellation block as appropriate.
- Existing security and two-ISO controls, artifact hashes, VM identity, strict SSH trust, prior evidence chain all preserved. New revision acceptance demonstrated; unrecognized/tampered or mismatched evidence fails. No spoofed PASS.
- Static/Pester or scoped fixture tests where applicable, native Windows PowerShell 5.1 parsing, script integrity verified from published immutable commits; live guest and host qualification remains in AWX-CD-001B or separately approved isolated tests.
- Updated runbook explains intended configuration, recommended defaults, technically justified minima and customer/discovered values, alternate valid values, reasons for constraints and where client acts. Historical notes distinguished from executable instructions.

### 4. Remaining remediation scope and completion gates

**AWX-CD-001A.3 — CD-F04:** AWX-001.5 has manual untested Hyper-V feature/restart path; AWX-001.6 requires external switch. Existing suitable host path stays read-only; new host feature/reboot after authorization; provide clear native external switch creation/selection authorization with physical NIC/LAN validation and remote-network disruption warning. Don't modify a functioning external switch. Complete AWX-002.2.3.3–.5 conditional Git acquisition/authentication/install/upgrade; retain AWX-002.2.3.2 R02 capability gate (>=2.56.1.2 existing approved baseline). Identify exact official installer, hash, signature/publisher and trust evidence, user-approved version; verified installer only, exit code and post-install capability checks. All native paths and administrators' actions documented; existing compliant install reused; failed/missing dependency stop. New Windows test or clean separately approved environment, not on existing host merely to demonstrate feature installation. Fresh host branches require actual qualification.

**AWX-CD-001A.4 — CD-F05:** Maintain manual pinned dependency checks from existing SW-VERSION design. Prior NGINX R02 stopped when pinned package was unavailable, R03 approved a different signed package. Document upstream component inventory/checks (Ubuntu ISO, Git, K3s assets/images, AWX Operator 20-file source list/images, AWX/EE PostgreSQL Redis images, NGINX packages plus needed transitives). Preflight availability/provenance/hash/signature as appropriate; fail dependency not available/mismatch; explicit change review and affected script/evidence/compatibility test, preserve prior pins. No automatic latest fallback, central registry or full deferred SV-D02–14 lifecycle implementation. Actual live upstream availability/security not established by source review; research in this phase before pin approvals.

**AWX-CD-001A.5 — CD-F06:** AWX-010 pending. Existing ansible/playbooks/awx-smoke-test.yml defines localhost connection, no facts, version and python debug/command ending PASS; no need invent playbook. Approve pinned project source and execution environment, controller access via current verified TLS, local-only inventory and job template without production credentials, run via supported AWX interface; verify SCM sync exact revision, inventory, job success exact template/source/EE, output and no unexpected remote changes. Coordinate PKI-004 readiness overlap; cannot mark general Ansible transition or later gates complete. No jobs/config executed now.

**AWX-CD-001A.6 — CD-F07:** AWX-009 is restart+persistence, not loss/recovery. AWX-003-Reset only failed disposable VM. Current operations/AWX-Recovery-Runbook.md says preparation pending, not executable. Establish approved backup/restore objective (RPO/RTO selected by user), consistent application DB/config/encryption-key/credential/metadata preservation incl appropriate AWX secret key, independent installer/bootstrap and encrypted protected backup material held privately. Validate actual supported backup/restore mechanism for approved AWX/operator and persistent storage; choose during design (no presupposed raw database-only or VHDX-copy method). Establish independent recovery from missing controller, verify restored identities, login, application data and sample job plus persistence. Isolated restore, never intentionally destroy the reference controller or rely on a functioning existing AWX/Ansible/PKI, no unapproved credential exposure; distinguish temporary HTTPS trust from later PKI dependency. No restore/destructive tests without authorization.

**AWX-CD-001A.7 — CD-F06/F08:** Complete AWX-011/012 final cumulative verification from actual evidence (host/VM/OS, SSH trust, storage, prerequisites, K3s/operator/app, validated restart/HTTPS, smoke job, applicable recovery evidence). Implement documented ENV-014–020 cleanup for exact session/user installation pointers only, after explicit confirmation; preserve local evidence/artifacts, verify scopes, explain validated reestablishment; don't remove unrelated environment variables. Reconcile all active guides against actual accepted evidence/pins. Correct stale AWX-008 opening R03 pending status against reference PASS; historical mixed-revision evidence stays historical. Customers follow instructions with clear outcomes and failure actions, no internal approval forms. Maintain all current security gates.

**AWX-CD-001A.8:** Incremental publication with reviewed revisions, release file commit and recomputed byte SHA-256, exact readback, updated Current State Index and runbook links with all dependent pins consistent; no deletion of prior revisions. Closure only for actual verified items; unresolved requirements remain pending. AWX-CD-001B separately approves isolated test target (not reference AWX or PKI VMs), clean artifacts and complete fresh corrected revision sequence from host prep to verified operational controller; record limitations, negative paths and recovery. Internal repo permitted for this baseline test; no source repo access in eventual release qualification. Existing PKI workstream remains unchanged pending explicit sequencing agreement; actual packaging after PKI-010 under approved design or separately approved revision.

### 5. Acceptance and continuation

AWX-CD-001A.1 governing principle and revised narrowly scoped remediation plan accepted on 2026-12-27; publication authorized. Planning complete; no remediation finding closed by this acceptance. The proposed recommended configuration is 4 vCPU, 12 GiB startup RAM, 80 GiB OS disk, 100 GiB database VHDX, existing 80 GiB fixed PV and configurable additional host reserve default 8 GiB. These recommendations are not all mandatory minima; the 100 GiB DB default/minimum correction and four-vCPU minimum align with observed downstream gates, while guest-visible RAM/free OS space remain actual requirements. Next AWX-CD-001A.2: confirm the specific deficiencies and smallest required source changes, then implement and publish/verify a coherent correction set after approval. No infrastructure actions without separate authorization. No executable scripts modified or infrastructure actions performed during planning. Publication changes only the planning documents and continuation index.

### 6. Source evidence (baseline links)

- [AWX-CD-001 inventory and dependency assessment R01](AWX-Existing-Implementation-Inventory-and-Dependency-Assessment-R01.md)
- [Current state](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/current-state-index.md)
- [AWX runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Installation-Runbook.md)
- [Host preparation guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Host-Preparation-Guide.md)
- [Ubuntu preparation guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Ubuntu-Installation-Preparation-Guide.md)
- [K3s guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-K3s-Installation-Guide.md)
- [AWX application guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Application-Installation-Guide.md)
- [Recovery runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/operations/AWX-Recovery-Runbook.md)
- [Existing smoke test](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/ansible/playbooks/awx-smoke-test.yml)
- [Release design](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/architecture/Infrastructure-Release-and-Distribution-Design.md)
- [Software version lifecycle design](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/architecture/Software-Version-Lifecycle-Design.md)
- [PKI implementation approach](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/PKI/PKI-Implementation-Approach.md)
- Active script paths under documentation/installation/installation-runbook-scripts as specified above; immutable pins in prior inventory.
