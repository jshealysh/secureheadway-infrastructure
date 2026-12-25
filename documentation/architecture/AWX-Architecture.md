# Secure Headway — AWX Architecture

Baseline: 2026-12-02 | AWX-012C.1 | Draft for milestone review

## 1. Purpose and boundaries

**ARCH-AWX-001 (2026-12-03):** AWX is independently manually deployed using administrator-executed PowerShell/Bash, autoinstall and Kubernetes manifests; no Ansible or existing AWX dependency. Recovery is independent. AWX is not a managed target. See [overall architecture](SecureHeadway-Infrastructure-Architecture.md) and [target architecture](Ansible-Target-Infrastructure-Architecture.md) for the four managed VMs and Kubernetes workload hierarchy.

AWX is a persistent management platform, separate from the disposable Ansible-managed Kubernetes target. All local workloads are development/test or production simulations, not live production. The reference cluster must be preserved. No destructive rebuild is authorized by this document. Each destructive target rebuild requires explicit approval.

## 2. Physical and network architecture

| Component               | Recorded configuration                                                  | State                                                                        |
| ----------------------- | ----------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| Development workstation | Windows 11, 172.16.0.14                                                 | Existing                                                                     |
| Hyper-V host            | 172.16.0.11/24                                                          | Verified after restart                                                       |
| LAN gateway             | 172.16.0.1                                                              | Verified                                                                     |
| Public Virtual Switch   | External, Marvell AQtion 10Gbit Network Adapter, AllowManagementOS=True | Verified                                                                     |
| AWX VM                  | ubuntu-awx-01, 172.16.0.17/24, Gen2, 4 vCPU, 12 GB RAM                  | Installed                                                                    |
| Reference cluster       | 172.16.0.40–42, selected VIP 172.16.0.200                               | Existing; VIP live state not rechecked                                       |
| Ansible target          | 172.16.0.50–52, selected VIP 172.16.0.201                               | Planned                                                                      |
| PKI VM                  | ubuntu-pki-01, 172.16.0.16                                              | Persistent Ansible-managed target; excluded from routine destructive rebuild |

AWX uses the main LAN directly; OPNsense is not in its communication path. Existing APP, DB and MGMT switches remain separate. The external switch was rebound from Intel to Marvell without changing its identity or the 15 VM adapter assignments. Post-restart host DNS was 8.8.8.8; the route metric was 256, accepted as informational under revised single-uplink criteria.

```mermaid
flowchart TD
    WS["Development workstation .14"] --> LAN["Main LAN 172.16.0.0/24"]
    LAN --> NIC["Marvell physical uplink"]
    subgraph HV["Hyper-V host"]
        NIC --> SW["Public Virtual Switch"]
        SW --> HOST["Management OS .11"]
        SW --> AWX["Persistent AWX VM .17"]
        SW --> REF["Reference cluster .40-.42"]
        SW -.-> TARGET["Planned target .50-.52"]
        SW --> PKI["Persistent managed PKI VM .16"]
    end
    AWX -. "Future authorized automation" .-> TARGET
    AWX -. "Non-destructive management" .-> PKI
```

Selected MetalLB VIPs must be excluded from DHCP allocations; L2 announcements use the announcing node's MAC, not a dedicated VIP MAC. Target addressing is a design decision, not proof of deployment.

## 3. AWX internal architecture

| Component             | Recorded baseline                                                                       |
| --------------------- | --------------------------------------------------------------------------------------- |
| Ubuntu                | 24.04.5 LTS; installation kernel 6.8.0-151-generic                                      |
| K3s                   | v1.37.2+k3s1; containerd 2.3.7-k3s1                                                     |
| K3s options           | --disable traefik --disable servicelb --node-ip 172.16.0.17 --write-kubeconfig-mode 600 |
| Namespace             | awx                                                                                     |
| AWX Operator          | 2.19.1                                                                                  |
| AWX                   | 24.6.1; one replica                                                                     |
| PostgreSQL            | 15; 15.19 observed during earlier verification                                          |
| Service               | awx-service, ClusterIP 10.43.152.163:80 observed                                        |
| Execution environment | AWX EE (24.6.1); Ansible Core 2.15.12, Python 3.9.19 observed in smoke test             |

```mermaid
%%{init: {"flowchart": {"rankSpacing": 120, "subGraphTitleMargin": {"top": 10, "bottom": -10}}}}%%
flowchart TD
    subgraph VM["ubuntu-awx-01"]
        direction TB
        subgraph K["Single-node K3s"]
            subgraph NS["Namespace awx"]
                OP["AWX Operator"] --> CR["AWX custom resource reconciliation"]
                CR --> WEB["AWX Web"]
                CR --> TASK["AWX Task"]
                CR --> PG["PostgreSQL StatefulSet"]
                SVC["ClusterIP service"] --> WEB
                WEB --> PG
                TASK --> PG
                TASK --> EE["Job execution environment"]
            end
        end
        OS["80 GB OS disk"] --- K
        PG --> DATA["40 GB dedicated database disk"]
    end
```

The operator reconciles application resources; the HTTP service routes to the web workload, not directly to the task workload. K3s default local-path storage remains available, while AWX PostgreSQL uses dedicated static local storage. Installed versions describe historical observations, not vendor-certified compatibility or current security recommendations.

## 4. Storage and startup dependencies

| Property           | Recorded baseline                                                  |
| ------------------ | ------------------------------------------------------------------ |
| OS disk            | 80 GB; Ubuntu, K3s, images and logs                                |
| PostgreSQL disk    | 40 GB dynamic VHDX, SCSI 0:3                                       |
| Guest device       | /dev/sdb1 observed; do not assume on rebuild                       |
| Mount              | /var/lib/awx-postgresql, ext4, UUID-based fstab                    |
| Local PV path      | /var/lib/awx-postgresql/data                                       |
| StorageClass       | awx-postgresql, kubernetes.io/no-provisioner, WaitForFirstConsumer |
| PV                 | awx-postgresql-pv, 30Gi, RWO, Filesystem, Retain                   |
| Node affinity      | kubernetes.io/hostname=ubuntu-awx-01                               |
| PVC                | awx/postgres-15-awx-postgres-15-0                                  |
| Startup dependency | K3s RequiresMountsFor=/var/lib/awx-postgresql                      |

```mermaid
flowchart TD
    PG["PostgreSQL pod"] --> PVC["PVC"]
    PVC --> PV["Static local PV 30Gi"]
    PV --> DIR["/var/lib/awx-postgresql/data"]
    DIR --> M["Persistent ext4 mount"]
    M --> DISK["Dedicated 40 GB VHDX"]
    K["K3s systemd unit"] -->|RequiresMountsFor| M
```

The mount dependency orders K3s startup after required storage. The 30Gi PV capacity is declarative, not a filesystem quota. Retain is not backup. The single node and local disk are failure domains. Database storage is exclusively for AWX, not the application TimescaleDB. The autoinstall disk selection hazard requires installing Ubuntu before attaching the smaller database disk. Never format a device solely on the basis of its name. Preserve the historical OS checkpoint pending explicit authorization; current checkpoint chain has not been re-inspected.

**Permanent installation storage selection (2026-12-25):** the 40 GiB database disk and 30 GiB PV above describe the research VM. The approved permanent reference installation selects a 100 GiB dynamic database VHDX; customer capacity and path are read from the installation configuration. Disk separation, SCSI correlation, UUID mounting and the later K3s mount dependency remain unchanged. The user approved an 80 GiB static local PostgreSQL PV on the permanent 100 GiB database disk in Section 9 (2026-12-25). This is an approved design, not an observed deployed PV. The nominal 20 GiB margin is before filesystem overhead; PV capacity is declarative, not a quota. Verify actual filesystem capacity before deployment. See [AWX-006](../installation/AWX-K3s-Installation-Guide.md). See [AWX-004](../installation/AWX-Database-Storage-Configuration-Guide.md) for the current installation procedure. AWX-004 R02 passed on the permanent reference installation (2026-12-25); see [sanitized verification evidence](../../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-004-r02-permanent-reference-storage-verification).

## 5. Administrative access

```mermaid
flowchart LR
    B["Browser 127.0.0.1:18080"] --> L["Local tunnel listener"]
    L -->|SSH TCP 22| H["ubuntu-awx-01"]
    H --> S["ClusterIP 10.43.152.163:80"]
    S --> W["AWX Web UI and API"]
```

SSH socket activation was intentionally retained. The intended OpenSSH forwarding binds to loopback; MobaXterm was observed listening on both 0.0.0.0 and ::. Listener isolation is user-deferred; actual remote accessibility was not tested. Do not publish credentials, private keys, tokens or administrator passwords. ClusterIP is not a directly exposed external service. The observed service IP may change on rebuild and must be rediscovered.

## 6. GitHub and execution architecture

Public repository: [secureheadway-infrastructure](https://github.com/jshealysh/secureheadway-infrastructure), main branch. Public source and sanitized evidence only. AWX organization: Secure Headway; inventory: Secure Headway Infrastructure; group: ubuntu_servers; project: Secure Headway Infrastructure Automation. The historical job template Secure Headway - AWX Smoke Test used the version-tagged AWX EE (24.6.1), localhost limit, and ansible/playbooks/awx-smoke-test.yml. Job 3 succeeded on November 23 with five tasks and zero changes/failures. No managed hosts were authorized by that test.

```mermaid
flowchart TD
    G["GitHub main"] --> P["AWX project sync"]
    P --> J["Job template"]
    J --> E["Execution environment"]
    E --> L["Verified historical localhost smoke test"]
    E -.-> T["Future authorized managed targets"]
    T -.-> V["Verification and evidence"]
    V -.-> D["Markdown and Mermaid generation"]
    D -.-> A["Documentation validation"]
    A -.-> PUB["Sanitized publication and acceptance"]
```

Dashed workflow stages are planned, not implemented. Future gates must stop dependent work on failure, preserve failure evidence, validate documentation against observed state, and use least-privilege publication credentials. AWX job history alone does not implement these requirements. Avoid self-triggering publication loops. Persistent AWX is excluded from disposable target rebuilds.

## 7. Architectural decision register

Identifiers introduced for this document; not historical IDs.

| ID           | Decision and rationale                                                    | Status                                      |
| ------------ | ------------------------------------------------------------------------- | ------------------------------------------- |
| ADR-AWX-001  | Dedicated persistent VM preserves management plane during target rebuilds | Implemented                                 |
| ADR-AWX-002  | Main LAN avoids OPNsense dependency                                       | Implemented                                 |
| ADR-AWX-003  | Single-node K3s simplifies local management                               | Implemented; not HA                         |
| ADR-AWX-004  | Operator reconciles AWX application resources                             | Implemented                                 |
| ADR-AWX-005  | Separate PostgreSQL disk isolates database storage                        | Implemented                                 |
| ADR-AWX-006  | Static local PV explicitly maps storage to the dedicated disk             | Implemented                                 |
| ADR-AWX-007  | ClusterIP and SSH forwarding avoid direct external service exposure       | Implemented; listener isolation deferred    |
| ADR-AWX-008  | Public GitHub stores automation and sanitized documentation               | Implemented for source/manual documentation |
| ADR-AWX-009  | Preserve reference cluster; separate disposable target                    | Approved design                             |
| ADR-AWX-010  | Automated evidence, documentation and acceptance gates                    | Approved; pending                           |
| ADR-AWX-011  | Explicit authorization for destructive rebuilds                           | Approved constraint                         |
| ARCH-AWX-001 | Independent manual deployment and recovery; no Ansible bootstrap          | Approved 2026-12-03                         |
| ADR-AWX-012  | Document portability and cloud migration deltas                           | Approved constraint                         |

## 8. Portability

| Component              | Kubernetes-portable aspects   | EKS/GKE migration considerations                                           |
| ---------------------- | ----------------------------- | -------------------------------------------------------------------------- |
| AWX Operator and CR    | Declarative resources         | Validate supported Kubernetes versions and operator dependencies           |
| Execution environments | OCI images and playbooks      | Registry access, architecture, image lifecycle and credentials             |
| K3s                    | Kubernetes API usage          | Replace distribution-specific installation and runtime settings            |
| Local PV               | PVC interface                 | Choose supported CSI storage or external PostgreSQL; migrate and test data |
| Hyper-V provisioning   | None directly                 | Replace with cloud provisioning and IAM                                    |
| Main LAN and switches  | Service/network intent        | VPC networking, routing, security groups/firewall and private access       |
| SSH tunnel             | Administrative access pattern | Evaluate private endpoints, bastion or approved access mechanisms          |
| GitHub                 | Versioned source              | Least-privilege authentication and publication controls                    |

These are design considerations, not tested cloud deployments. Local simulation is not live production.

## 9. Verification and limitations

December 2 post-restart recovery accepted under revised criteria: host networking, 15/15 VM adapter assignments, workstation API HTTP 200, and 18/18 backend checks. Ten long-running containers ready; migration job Completed; PostgreSQL SELECT 1 succeeded; PV/PVC Bound; dedicated mount present. Earlier controlled database fingerprint comparison passed. No fresh post-incident job or fingerprint comparison performed. Route metric change and additional container restart causes unknown. Other VM connectivity not established. Backup/restore, disaster recovery, HA, automated documentation gates and managed-host execution remain unverified or unimplemented. Historical smoke test inline output discrepancy remains open; downloaded stdout verified. No vendor compatibility certification inferred.

## 10. Source provenance and review

Sources retrieved from repository during AWX-012C.1:

- [Current State Index](../current-state-index.md), blob a981bd352a2aa6da1a06fdb9bd5504f0f9137c3f: AWX-001–010 and subsequent recovery records.
- [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md), blob 235eaa43f3cbd2ad191ac32826049b1602355b9e: architectural boundaries and future automation requirements.
- [Recovery runbook](../operations/2026-11-30-hyper-v-external-switch-migration-and-awx-recovery.md), blob e8cd226a919a038f51c1452ae50dde775e65ed6d: final post-restart acceptance.
- [Smoke test](../../ansible/playbooks/awx-smoke-test.yml): executable historical artifact.

This document consolidates recorded evidence; it does not claim a new live infrastructure inspection. Mermaid diagrams are newly authored logical views. Full milestone validation and user review remain pending.

## Development configuration policy — ARCH-ENV-001

AWX is a persistent development management platform, not production. Apply [ARCH-ENV-001](SecureHeadway-Infrastructure-Architecture.md#arch-env-001--development-environment-and-configuration-flexibility-2026-12-03). Favor convenient administration and diagnostics; no additional host firewall, restrictive SSH, production HA or compliance controls by default. Protect credentials, persistent database and independent manual recovery. Existing controls and evidence remain unchanged; review open hardening and recovery requirements for development necessity before changing acceptance criteria.

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. Manual AWX bootstrap, upgrades and recovery consume immutable approved pins independently of AWX/Ansible; existing observed baseline not rebuild approved.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING; R01 historical at 7c0714d658f613964f4e0b40bb556306c1967b55. AWX orchestrates disposable validation workflows; temporary AWX has independent credentials and database; persistent AWX upgrade/recovery remains independent of controller availability.

## SV-D01 — formal R02 acceptance (2026-12-03)

SW-VERSION-001–014 formally accepted by user; governing design acceptance commit 87fc6964500ea4d18b8fcd8820e0807bc13df018. APPROVED DESIGN — IMPLEMENTATION PENDING. SV-D01 approval recorded; reconciliation completion tracked in cumulative checkpoint. SV-D02–14 pending; 14 lifecycle requirements unimplemented; 28 existing rebuild requirements OPEN; seven remaining Appendix F findings and two scoped closures unchanged. All prior safety gates and limitations retained. AWX-012C.3.6.4.1 research NOT AUTHORIZED; stop for review. No implementation, infrastructure changes, downloads, release promotion or transition authorized.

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
