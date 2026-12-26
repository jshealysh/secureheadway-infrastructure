# Secure Headway — Ansible Target Infrastructure Architecture

2026-12-03 | Approved scope reconciliation; detailed implementation design and runtime verification pending.

## 1. Scope and inventory

AWX is independently manually deployed; it manages the following four VMs. Only the three Kubernetes VMs are routine disposable rebuild targets. PKI is persistent and protected. Reference cluster, AWX, application TimescaleDB and offline root CA are outside destructive scope.

| Hostname | Planned IP | Recorded MAC | Role |
|---|---|---|---|
| ubuntu-k8s-control-01 | 172.16.0.50 | 00-15-5D-28-40-15 | Control plane |
| ubuntu-k8s-worker-01 | 172.16.0.51 | 00-15-5D-28-40-16 | Worker |
| ubuntu-k8s-worker-02 | 172.16.0.52 | 00-15-5D-28-40-17 | Worker |
| ubuntu-pki-01 | 172.16.0.16 | Pending inventory | Persistent issuing CA / DNS scope subject to validation |

Names supersede planned ansible-k8s-* names; addresses and MACs carried forward, not reverified. VM CPU, memory, disks, OS media and resource thresholds require approved sizing. Main LAN /24, gateway .1, Public Virtual Switch; no OPNsense. Verify reservations and conflicts before provisioning. Recorded VIP reference .200 / target .201 pending reconciliation; do not change or assume availability. MetalLB L2 uses node MAC, not dedicated VIP MAC. Pod/service CIDRs, DNS names and certificate SANs require design approval.

## 2. Kubernetes architecture

```mermaid
flowchart TD
    HV[Hyper-V] --> C[ubuntu-k8s-control-01]
    HV --> W1[ubuntu-k8s-worker-01]
    HV --> W2[ubuntu-k8s-worker-02]
    HV --> PKI[ubuntu-pki-01 outside Kubernetes]
    C --> K[Kubernetes API and scheduling]
    W1 --> K
    W2 --> K
    K --> NET[Calico / MetalLB / Envoy Gateway]
    K --> ST[Longhorn]
    K --> OBS[Prometheus / Grafana / Loki / Alloy]
    K --> APP[WebAPI / Website]
    PKI -->|Certificates and trust| NET
    APP --> DB[External TimescaleDB .12]
```

Logical relationships, not actual pod placement. Control plane includes API server, scheduler, controller manager and etcd; kubelet and container runtime are node services. Kubernetes controllers reconcile pods. Ansible installs/configures/verifies resources; Kubernetes schedules, restarts and replaces pods. Exact charts, versions, namespaces, replicas and scheduling constraints require review.

| Component | Typical resource | Design and acceptance |
|---|---|---|
| Calico | DaemonSet / Deployment | CNI and network policies; positive/negative traffic tests |
| Longhorn | DaemonSet / Deployment | CSI storage, replica health, PVC and persistence tests |
| MetalLB | DaemonSet / Deployment | L2 VIP assignment/advertisement; conflict and reachability checks |
| Envoy Gateway | Deployment and Gateway API resources | Listener, TLS, routing and allowed/denied requests |
| Prometheus / Alertmanager | StatefulSet or Deployment via operator | Scrape targets, alert delivery, retention and persistence |
| Grafana | Deployment | One instance; provision dashboards and Prometheus/Loki datasources |
| Loki | StatefulSet / Deployment | Log ingestion, queries and retention |
| Grafana Alloy | DaemonSet | Node/application log collection and delivery |
| node-exporter | DaemonSet | Node metrics |
| kube-state-metrics / Prometheus Operator | Deployment | Object metrics and monitoring reconciliation |
| WebAPI / Website | Deployment | Health, rollout, rollback and application connectivity |

Resource types illustrative, not pinned manifests. Use production simulation namespace secureheadway-production for application workloads, never live production. System namespaces and policies to be approved. Observability uses pinned kube-prometheus-stack subject to validation; Longhorn-backed persistence where required. Sizing and retention remain proposals in Implementation Approach, not approved capacities.

## 3. PKI and external database

PKI remains outside Kubernetes, persistent and Ansible-managed. Offline root CA separate; issuing intermediate and CRL on PKI VM. Smallstep CA/DNS integration, trust distribution, renewal, backup and restore need approved design. Never regenerate or erase CA keys during cluster rebuild. Shared reference trust must not be disrupted. TimescaleDB .12 is external; verify authorized application connectivity and least privilege, no destructive database tests or schema changes without approval.

## 4. CI/CD and execution

GitHub version-controlled playbooks, manifests and application pipelines. AWX manages infrastructure provisioning and verification; CI/CD builds, identifies and deploys application artifacts to explicit target context; Kubernetes reconciles rollout. Verify pipeline, artifact identity, health and rollback. No reference cluster deployment. Credentials and kubeconfigs isolated, no secrets in public repository.

## 5. Incremental rebuild and acceptance

Use existing Implementation Approach numbered roadmap, not a new execution sequence. Each iteration rebuilds only explicitly authorized disposable Kubernetes targets and verifies cumulative steps; persistent AWX and PKI are prerequisite checks, not deletion targets. Stop dependent tasks on failure; preserve actual output, timestamped checkpoints, Markdown/Mermaid documentation and sanitized publication evidence. Documentation must match observed state. PKI changes require separate non-destructive authorization and recovery planning.

## 6. Portability and risks

| Area | Portable | EKS/GKE delta |
|---|---|---|
| Kubernetes workloads | API resources, probes, policies intent | Managed control plane and supported CNI |
| Storage | PVC interface | Cloud CSI and migration; Longhorn suitability review |
| Gateway | Gateway API intent | Cloud load balancers, controller and DNS integration |
| Observability | Metrics/logs/dashboard concepts | IAM, storage, managed service options |
| PKI | Trust and certificate intent | Managed/private CA integration and key custody |
| Hyper-V/LAN | No direct portability | Cloud VM/VPC/IAM provisioning |

Open: VM sizing, exact pinned versions, CIDRs, VIP reconciliation, PKI inventory/key lifecycle, DNS/SANs, backup/restore, application instrumentation, CI/CD credentials and implementation verification. Single control plane is not HA. No deployment or live tests claimed.

## 7. Decision register

- TARGET-001: Four named managed VMs; three Kubernetes nodes plus persistent PKI.
- TARGET-002: Only Kubernetes target cluster routinely disposable, with explicit authorization.
- TARGET-003: Kubernetes owns pod lifecycle; Ansible owns infrastructure desired configuration and verification.
- TARGET-004: Preserve reference cluster and external database.
- TARGET-005: Local environments development/test only; document cloud deltas.

See [overall architecture](SecureHeadway-Infrastructure-Architecture.md), [AWX architecture](AWX-Architecture.md) and [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md).

## Development configuration policy — ARCH-ENV-001

Apply [ARCH-ENV-001](SecureHeadway-Infrastructure-Architecture.md#arch-env-001--development-environment-and-configuration-flexibility-2026-12-03). TARGET-005 is reinforced: development-only, production simulation. Prefer simple shared roles with configurable development security and operational settings; restrictive RBAC/NetworkPolicies, HA and production hardening only for approved test objectives. No production profile implementation required now. Preserve four-VM scope, protected persistent PKI, reference cluster and database, explicit destructive rebuild authorization and independent verification. Document portability without imposing cloud production controls locally.

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. Target baseline independent of AWX; parameterized roles, explicit change authorization, dependency-aware validation and cloud portability.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING; R01 historical at 7c0714d658f613964f4e0b40bb556306c1967b55. Recreate immutable target baselines in run-owned temporary VMs; clean/upgrade/recovery modes, isolated test dependencies, reusable regression suites and protected existing target.

## SV-D01 — formal R02 acceptance (2026-12-03)

SW-VERSION-001–014 formally accepted by user; governing design acceptance commit 87fc6964500ea4d18b8fcd8820e0807bc13df018. APPROVED DESIGN — IMPLEMENTATION PENDING. SV-D01 approval recorded; reconciliation completion tracked in cumulative checkpoint. SV-D02–14 pending; 14 lifecycle requirements unimplemented; 28 existing rebuild requirements OPEN; seven remaining Appendix F findings and two scoped closures unchanged. All prior safety gates and limitations retained. AWX-012C.3.6.4.1 research NOT AUTHORIZED; stop for review. No implementation, infrastructure changes, downloads, release promotion or transition authorized.

## Manual AWX scope realignment — approved 2026-12-04

Current priority: independent manual AWX creation, operational verification, recovery and complete accepted manual runbook under ARCH-AWX-001 and DOC-RUNBOOK-001. SV-D01 remains COMPLETE; R02 and SW-VERSION-001–014 remain approved design, 14 requirements unimplemented. SV-D02–14 DEFERRED UNTIL ANSIBLE PHASE; no lifecycle framework implementation prerequisite for manual AWX completion. Reproducible infrastructure framework and proposed INFRA-CONFIG-001–010 deferred, not accepted design. Automated disposable provisioning, centralized registry, portable schemas, automated regression library and lifecycle orchestration deferred. Ordinary manual exact release selection, upstream provenance, checksum/trust checks, guarded installation, independent verification, recovery and documentation retained; no safety waiver. Manual evidence may later inform Ansible but does not complete lifecycle milestones. Existing 28 OPEN rebuild requirements, seven remaining Appendix F findings and two scoped closures unchanged. Separate Documentation Framework Design phase and final handover gates retained; no Ansible transition authorized. This decision supersedes earlier sequencing statements requiring lifecycle implementation before manual AWX. AWX-012C.3.6.4.1 manual source/compatibility research NOT AUTHORIZED until separate approval. No infrastructure changes, downloads or research authorized by this reconciliation.

## 2026-12-26 — Client-independent target and PKI reference direction

The [client-independent Ansible design](Client-Independent-Ansible-Implementation-Design.md) governs future target configuration, safe discovery, independent verification and automated documentation. The existing inventory is historically recorded Secure Headway reference data and is not a default for clients. The [PKI workstream](../PKI/PKI-Implementation-Approach.md) targets independent `ubuntu-pki-02` planning, without an installation dependency on `ubuntu-pki-01`; legacy PKI and trust remain protected if present, runtime availability unverified. Only separately authorized targets may be modified or recreated; persistent CA identity/state restoration is distinct from deploying a new trust hierarchy. No changes to approved Kubernetes scope, reference cluster, database, network assignments or prior results. Limited PKI AWX/Ansible evaluation only after reviewed readiness; general transition and provider automation remain deferred.
