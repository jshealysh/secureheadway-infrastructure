# Secure Headway — Infrastructure Architecture

Decision baseline: 2026-12-03. User authorized architecture reconciliation. Design, not live deployment evidence.

## Management boundaries

ARCH-AWX-001: Deploy ubuntu-awx-01 independently using an administrator-executed, version-controlled manual runbook. PowerShell, Bash, autoinstall and Kubernetes manifests are permitted; neither Ansible nor an existing AWX instance is required. Recovery must also work independently. AWX orchestrates Ansible only after management platform acceptance.

| Domain | Identity | Lifecycle |
|---|---|---|
| Hyper-V host | 172.16.0.11 | Protected; authorized provisioning operations only |
| Development workstation | 172.16.0.14 | Administrator access |
| AWX | ubuntu-awx-01, 172.16.0.17 | Persistent, manually deployed |
| Target control | ubuntu-k8s-control-01, 172.16.0.50 | Ansible-managed, disposable with explicit approval |
| Target worker 1 | ubuntu-k8s-worker-01, 172.16.0.51 | Same |
| Target worker 2 | ubuntu-k8s-worker-02, 172.16.0.52 | Same |
| PKI | ubuntu-pki-01, 172.16.0.16 | Persistent, Ansible-managed; protected from routine destructive rebuild |
| Reference cluster | k8s-control-01, k8s-worker-01, k8s-worker-02; .40–.42 | Protected, read-only comparison |
| Application TimescaleDB | 172.16.0.12 | External, protected |

All addresses are recorded design/baseline values, not newly verified. Main LAN 172.16.0.0/24, gateway .1, Public Virtual Switch. No OPNsense dependency for AWX or target. Existing OPNsense staging networks are separate. Both Kubernetes clusters are development/test only, including production simulation namespace secureheadway-production.

```mermaid
flowchart TD
    ADMIN[Administrator] -->|Manual runbook| AWX[Persistent AWX]
    G[GitHub source] --> AWX
    AWX -->|Ansible| HV[Hyper-V provisioning]
    HV --> K[Three target Kubernetes VMs]
    HV --> P[Persistent PKI VM]
    AWX -->|Configure and verify| K
    AWX -->|Non-destructive management| P
    K --> W[Kubernetes-managed workloads]
    W --> DB[Protected external TimescaleDB]
    P -->|Trust and certificates| K
    REF[Protected reference cluster] -. Read-only comparison .-> AWX
```

## Authority and verification

- [AWX Architecture](AWX-Architecture.md): management platform internals.
- [Ansible Target Infrastructure Architecture](Ansible-Target-Infrastructure-Architecture.md): target inventory, components and design.
- [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md): sequencing, execution and cumulative acceptance.
- [AWX Installation Runbook](../installation/AWX-Installation-Runbook.md): independent manual deployment.
- [Current State Index](../current-state-index.md): execution status.

Each destructive Kubernetes rebuild requires separate authorization and verified identity. PKI key lifecycle, backup and restoration must be approved before changes; offline root operations remain manual. Do not expose secrets in public GitHub. Verification and documentation are required at every step. No infrastructure changes or new runtime tests in this reconciliation.

VIP records currently reference .200 and target .201; earlier address-change context requires explicit reconciliation before deployment. No VIP changed here. Cloud portability: Kubernetes resource intent generally portable; Hyper-V, LAN addressing, MetalLB L2, local storage and PKI integration require EKS/GKE-specific design. No cloud deployment verified.

## ARCH-ENV-001 — Development environment and configuration flexibility (2026-12-03)

User approved application of these principles. All local Secure Headway infrastructure is exclusively development, testing, integration and production simulation, including AWX, both Kubernetes clusters, PKI, TimescaleDB and CI/CD. Namespace names do not imply live production. No live production workloads. Prioritize simplicity, diagnostic accessibility, experimentation, convenient administration and repeatable deployment. Production-specific hardening, compliance, HA and operational restrictions are not mandatory unless needed for an approved development objective. Prefer configurable controls where practical; do not build a production profile now merely for completeness. Future production requires independent design and acceptance.

Development defaults: no additional host firewall or restrictive SSH changes unless required and approved; configurable Kubernetes RBAC and NetworkPolicies appropriate to testing; uncomplicated certificate and secret management; diagnostic logging and monitoring; protect important persistent state. These are design defaults, not authorization to disable existing controls, expose services or weaken credentials. Keep development and future production credentials separate. Preserve verified target identity, destructive-operation authorization, protected AWX/PKI/reference cluster/database boundaries, credential protection and sanitized public GitHub publication. Repeatable deployment, independent infrastructure verification, documentation validation and cumulative evidence remain mandatory. Assess controls against approved development requirements, not an assumed production baseline. Classify requirements REQUIRED, OPTIONAL, PRODUCTION-SPECIFIC or NOT APPLICABLE with rationale and approval; intentionally disabled optional controls must not fail development acceptance. No silent waivers of existing gates.

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. Cross-project lifecycle design applies to local and future cloud baselines; ARCH-ENV-001 applicability and protected infrastructure remain unchanged.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING; R01 historical at 7c0714d658f613964f4e0b40bb556306c1967b55. Disposable validation environments are a separate protected-boundary profile; Hyper-V provider adapter, isolated networking, capacity gates and explicit cleanup; no existing environment mutation.

## SV-D01 — formal R02 acceptance (2026-12-03)

SW-VERSION-001–014 formally accepted by user; governing design acceptance commit 87fc6964500ea4d18b8fcd8820e0807bc13df018. APPROVED DESIGN — IMPLEMENTATION PENDING. SV-D01 approval recorded; reconciliation completion tracked in cumulative checkpoint. SV-D02–14 pending; 14 lifecycle requirements unimplemented; 28 existing rebuild requirements OPEN; seven remaining Appendix F findings and two scoped closures unchanged. All prior safety gates and limitations retained. AWX-012C.3.6.4.1 research NOT AUTHORIZED; stop for review. No implementation, infrastructure changes, downloads, release promotion or transition authorized.

## Manual AWX scope realignment — approved 2026-12-04

Current priority: independent manual AWX creation, operational verification, recovery and complete accepted manual runbook under ARCH-AWX-001 and DOC-RUNBOOK-001. SV-D01 remains COMPLETE; R02 and SW-VERSION-001–014 remain approved design, 14 requirements unimplemented. SV-D02–14 DEFERRED UNTIL ANSIBLE PHASE; no lifecycle framework implementation prerequisite for manual AWX completion. Reproducible infrastructure framework and proposed INFRA-CONFIG-001–010 deferred, not accepted design. Automated disposable provisioning, centralized registry, portable schemas, automated regression library and lifecycle orchestration deferred. Ordinary manual exact release selection, upstream provenance, checksum/trust checks, guarded installation, independent verification, recovery and documentation retained; no safety waiver. Manual evidence may later inform Ansible but does not complete lifecycle milestones. Existing 28 OPEN rebuild requirements, seven remaining Appendix F findings and two scoped closures unchanged. Separate Documentation Framework Design phase and final handover gates retained; no Ansible transition authorized. This decision supersedes earlier sequencing statements requiring lifecycle implementation before manual AWX. AWX-012C.3.6.4.1 manual source/compatibility research NOT AUTHORIZED until separate approval. No infrastructure changes, downloads or research authorized by this reconciliation.

Current phase precedence: the approved December 4 scope decision governs execution; prior lifecycle integration entries are historical design records.


## Local-only AWX and AWS automation direction — 2026-12-04

User direction: complete the manual AWX Installation Runbook, then independently recreate AWX as ubuntu-awx-02 from a new VM, preserving ubuntu-awx-01 as the reference. Manual rebuild, independent verification, recovery and formal acceptance remain required; no cloning or dependency on Ansible. New hostname-specific network, MAC, disk and filesystem inputs require separate approval; do not reuse historical identifiers blindly.

AWX shall be hosted exclusively on local Hyper-V, not AWS. Intended future role of ubuntu-awx-02 after manual acceptance and authorized transition: local Ansible development and orchestration controller for local testing, disposable AWS validation and eventual real AWS production. GitHub remains the authoritative source of playbooks, roles and sanitized documentation/evidence; local AWX synchronizes executable project copies. Proposed execution environments contain approved amazon.aws/community.aws collections and compatible Python AWS SDK dependencies. Credentials remain protected, never in the public repository; prefer short-lived scoped AWS authentication where feasible. AWS API provisioning can be initiated locally; private target access may require separately approved connectivity. No AWS-hosted AWX is required. Production workloads and essential monitoring/recovery must not depend on local AWX uptime.

Future design direction, not implementation approval: provision AWS validation resources on demand, verify, preserve evidence and tear down with independent cleanup checks; distinguish persistent artifacts/backups from disposable resources. Separate validation and production accounts/permissions, explicit target identity checks, production approval gates and teardown protection are proposed safeguards requiring design approval. Real production is persistent, not a disposable validation target. AWS resource charges can persist after compute stops; actual cost and resource inventory require later review. Repository layout, exact collections/versions, AWS services, authentication, connectivity, account design and controller retention decisions remain pending. No AWS artifact storage is required for Ansible source.

Phase boundary: no Ansible/AWS implementation, lifecycle framework, infrastructure changes, downloads or K3s research authorized. Existing 28 open rebuild requirements, seven remaining Appendix F findings, two scoped closures and approved SW-VERSION-001–014 design remain unchanged. SV-D02–14 and reproducible infrastructure framework remain deferred. Next step AWX-012C.3.6.4.1 remains NOT AUTHORIZED pending separate approval.

## 2026-12-26 — Client-independent Ansible and PKI scope

[ANSIBLE-CLIENT-001 / INFRA-001–015](Client-Independent-Ansible-Implementation-Design.md) records the approved direction: one reusable implementation for authorized client environments, independently verified and automatically documented. Secure Headway is a reference, not client defaults. [PKI](../PKI/PKI-Implementation-Approach.md) is the first limited reference workstream; independently provision the new target `ubuntu-pki-02` after review, evaluate scoped AWX management, and preserve `ubuntu-pki-01` and any legacy trust/state. The historical management/inventory table is not evidence of current PKI availability or approval to change it. AWX-001–009 are reference-complete, AWX-010 deferred; older next-step/defer-PKI language is superseded only for current workstream sequencing. ARCH-ENV-001, ARCH-AWX-001, protected environments, existing offline root separation and future independent production trust design remain in force. No general Ansible transition or infrastructure changes approved.

## 2026-12-27 — Release-compatible PKI implementation and independent AWX bootstrap

The [PKI-001 planning records](../PKI/PKI-Implementation-Approach.md) and [REL-001–009 governing direction](Infrastructure-Release-and-Distribution-Design.md) retain manual independent AWX bootstrap/recovery (no existing AWX/Ansible/PKI or internal development repository dependency), native PowerShell for Hyper-V, later AWX orchestration of the same provisioning code, and client-specific automated documentation. Distinguish development, release and private client execution. Implement PKI, then package and distribute AWX/PKI and test under an independent authorized client-like environment. No new infrastructure authorization, no change to existing trust, protected targets, approved lifecycle design or general Ansible transition gates.
