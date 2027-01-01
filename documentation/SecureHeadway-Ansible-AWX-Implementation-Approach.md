# Secure Headway Infrastructure Automation

## Ansible, AWX, Cumulative Rebuild, Verification, and Documentation — Implementation Approach

| Field | Value |
|---|---|
| Document ID | SH-INFRA-AUTO-001 |
| Status | **Planning / future implementation** — begin only after current infrastructure and PKI integration are complete |
| Document location | `secureheadway-infrastructure/documentation/SecureHeadway-Ansible-AWX-Implementation-Approach.md` |
| Project | Secure Headway — Staging and Production Setup and CI/CD Automation |
| Last updated | 2026-11-21 — documentation-first delivery requirements incorporated |
| Primary objective | Recreate the isolated Hyper-V Kubernetes development/test environment reproducibly from a clean baseline |
| Automation controller | Persistent local AWX, outside the disposable Kubernetes cluster |
| Source and review location | One public GitHub repository, with a controlled publishing path |

> **Scope note:** This is an implementation approach and acceptance plan, not a claim that the future Ansible automation or AWX platform is already deployed. Inventory examples and step boundaries are proposed and must be reconciled with the final, verified infrastructure documentation before implementation.

---

## 1. Executive overview

The project will convert the manually established Secure Headway development infrastructure into a repeatable, version-controlled automation system. A local AWX management environment will orchestrate Ansible jobs; Hyper-V/Windows provisioning and Ubuntu configuration will be automated; Ansible will verify the resulting infrastructure; and Jinja2 templates will generate Markdown documentation and Mermaid diagrams from both declared configuration and observed evidence.

The defining operating model is **cumulative clean rebuilds**:

- Iteration 1: build, verify, and document Step 01.
- Iteration 2: destroy the disposable test targets, then rebuild, verify, and document Steps 01–02.
- Iteration 3: destroy the disposable test targets, then rebuild, verify, and document Steps 01–03.
- Continue through Step N, always rebuilding **Steps 01 through N**, not merely installing the newest component.

Each iteration must prove functional correctness, reproducibility, documentation accuracy, and repeat execution without unintended configuration drift. Failed steps block advancement and retain diagnostic evidence.

### 1.1 Guiding principles

1. **Automate the rebuild, not just the first installation.** Avoid dependencies on undocumented manual state.
2. **Verify with Ansible.** Use native modules and assertions where possible; invoke specialized scripts from Ansible when necessary.
3. **Use observed evidence.** Documentation must distinguish *desired*, *observed*, and *verified* values.
4. **Preserve a working environment.** Destructive tests use only separately named disposable Hyper-V target VMs; the manually configured reference Kubernetes cluster remains available **in parallel** for inspection and comparison.
5. **Keep the controller persistent.** AWX, its execution dependencies, and evidence storage must survive cluster deletion.
6. **Stop on failures.** A failed prerequisite, deployment task, functional check, or documentation validation prevents progression.
7. **Publish reviewed evidence.** GitHub stores automation, Markdown/Mermaid documentation, and sanitized verification results with traceable revisions.
8. **Design for portability.** Explicitly distinguish portable Kubernetes configuration from Hyper-V-specific provisioning and EKS/GKE migration work.
9. **Treat documentation as a deliverable, not an afterthought.** Each step must capture observed state and produce validated documentation and reports as part of execution.
10. **Document failures too.** A failed deployment must still emit a partial checkpoint, diagnostics, and an index update; failure reports never imply acceptance.

### 1.2 Out of scope until separately approved

- Replacing or destroying the current manually configured environment.
- Deploying live production workloads on the local Kubernetes cluster.
- Implementing a full production backup/recovery program for the development-only environment.
- Starting Ansible/AWX implementation before the current PKI, DNS, certificate, and HTTPS integration phase is completed and documented.

---

## 2. Target infrastructure and responsibilities

### 2.1 Existing reference environment (to be revalidated at project kickoff)

| Component | Reference identity / address | Automation responsibility |
|---|---|---|
| Windows 11 development/build workstation | `172.16.0.14` | Git synchronization and controlled publication of reports |
| Hyper-V host | `172.16.0.11` | VM provisioning, virtual switches, virtual disks, lifecycle operations |
| Main LAN | `172.16.0.0/24` | Management connectivity and reference network |
| Kubernetes control plane | `k8s-control-01`, `172.16.0.40` | Ubuntu baseline, Kubernetes control plane, cluster add-ons |
| Kubernetes worker 1 | `k8s-worker-01`, `172.16.0.41` | Ubuntu baseline, Kubernetes worker |
| Kubernetes worker 2 | `k8s-worker-02`, `172.16.0.42` | Ubuntu baseline, Kubernetes worker |
| Standalone database VM | `timescaledbhost`, `172.16.0.12` | External PostgreSQL/TimescaleDB integration; rebuild scope to be confirmed |
| Dedicated PKI/DNS VM | `ubuntu-pki-01`, `172.16.0.16` | Smallstep CA, CoreDNS, CA trust, certificate integration |
| Kubernetes workload namespace | `secureheadway-production` | **Production simulation only**, not live production |
| Kubernetes service DNS | `10.96.0.10` (reference) | CoreDNS integration and functional DNS checks |
| Envoy Gateway VIP | `172.16.0.200` (reference) | Local ingress/load-balancer and TLS validation |
| AWX management environment | `ubuntu-awx-01`, `172.16.0.17` (reserved) | Job control, inventories, credentials, workflow history |

The earlier staging VM environment includes OPNsense and separate APP/DB/MGMT networks. Its inclusion in the **first** automation scope must be explicitly decided at kickoff; it is not silently assumed to be part of the disposable Kubernetes cluster. The earlier OPNsense staging VM environment is a separate workstream. **The existing manually built Kubernetes reference cluster and the new disposable Ansible-built Kubernetes target cluster WILL operate concurrently during comparison and rebuild testing.** This supersedes any general non-concurrency assumption for these two Kubernetes clusters.

### 2.2 Parallel reference and Ansible-target topology

```mermaid
flowchart TB
    GH["Public GitHub repository<br/>Automation / Docs / Sanitized evidence"]
    WS["Windows workstation<br/>172.16.0.14<br/>Controlled Git synchronization"]
    HV["Hyper-V host<br/>172.16.0.11"]
    AWX["Persistent AWX controller<br/>ubuntu-awx-01 · 172.16.0.17<br/>Dedicated K3s; outside both clusters"]
    PKI["Persistent Ansible-managed PKI / DNS<br/>ubuntu-pki-01 · 172.16.0.16"]
    DB["External reference TimescaleDB<br/>172.16.0.12"]

    subgraph REF["EXISTING MANUALLY BUILT KUBERNETES REFERENCE — PRESERVE / DO NOT DESTROY"]
      RCP["k8s-control-01<br/>172.16.0.40"]
      RW1["k8s-worker-01<br/>172.16.0.41"]
      RW2["k8s-worker-02<br/>172.16.0.42"]
      RGW["MetalLB + Envoy Gateway<br/>Reference VIP 172.16.0.200"]
      RNS["secureheadway-production<br/>Reference simulation namespace"]
      RCP --- RW1
      RCP --- RW2
      RGW --> RNS
    end

    subgraph TARGET["NEW DISPOSABLE ANSIBLE KUBERNETES TARGET — REBUILD ONLY THIS CLUSTER"]
      TCP["ubuntu-k8s-control-01<br/>172.16.0.50"]
      TW1["ubuntu-k8s-worker-01<br/>172.16.0.51"]
      TW2["ubuntu-k8s-worker-02<br/>172.16.0.52"]
      TGW["MetalLB + Envoy Gateway<br/>Target VIP 172.16.0.201"]
      TNS["secureheadway-production<br/>Target simulation namespace"]
      TCP --- TW1
      TCP --- TW2
      TGW --> TNS
    end

    GH <-->|"Approved synchronization"| WS
    WS <-->|"Controlled transfer"| AWX
    AWX -->|"Orchestrate approved VM lifecycle"| HV
    AWX -->|"Read-only baseline comparison"| RCP
    AWX -->|"Ansible provisioning and verification"| TCP
    AWX -->|"Ansible provisioning and verification"| TW1
    AWX -->|"Ansible provisioning and verification"| TW2
    RCP -.->|"Reference DNS and PKI integration"| PKI
    RNS -.->|"Existing application DB access"| DB
    HV -.->|"Protect reference VMs"| REF
    HV -->|"Create / destroy target VMs only"| TARGET
```

**Topology rule:** Both Kubernetes clusters operate concurrently for comparison during Ansible implementation. Only the new target Kubernetes cluster is disposable; the manually built reference cluster must never be destroyed by the rebuild workflow. All three target VM IP/MAC reservations are confirmed. The target MetalLB VIP is **approved as `172.16.0.201`** (user-selected; DHCP exclusion and live configuration still require verification). Target connections to shared PKI/DB are subject to explicit non-destructive test design and verification, not implied by the diagram.

**Connectivity assumptions:** This is a logical topology, not a verified firewall/routing specification. GitHub synchronization uses an approved controlled path; do not assume direct GitHub access from AWX or managed VMs.

### 2.3 Controller bootstrap and management boundary

ARCH-AWX-001: Deploy and recover AWX independently through a version-controlled administrator-executed manual runbook (PowerShell, Bash, autoinstall and Kubernetes manifests); no Ansible or existing AWX dependency. Once AWX is accepted, configure Projects, Inventories, Credentials, Job Templates and Workflow Templates for target automation.

AWX must not run on the Kubernetes cluster that the workflow destroys. Do not delete the management VM, Git working copy, artifact store, or controller credentials during disposable-target cleanup.

---

## 3. Repository layout and conventions

The user-created top-level layout is retained. The following files/subdirectories are **proposed additions** within it.

```text
secureheadway-infrastructure/
├── ansible/
│   ├── inventories/
│   │   └── development/
│   │       ├── hosts.yml
│   │       ├── group_vars/
│   │       └── host_vars/
│   ├── playbooks/
│   │   ├── README.md  # AWX manual runbook is outside Ansible
│   │   ├── rebuild-through-step.yml
│   │   ├── deploy-environment.yml
│   │   ├── verify-environment.yml
│   │   ├── generate-documentation.yml
│   │   └── publish-reports.yml
│   ├── roles/
│   │   ├── ubuntu_baseline/
│   │   ├── networking/
│   │   ├── kubernetes_control_plane/
│   │   ├── kubernetes_worker/
│   │   ├── cluster_networking/
│   │   ├── cluster_storage/
│   │   ├── ingress_gateway/
│   │   ├── observability/
│   │   ├── pki_dns/
│   │   ├── certificate_management/
│   │   └── application_integration/
│   └── templates/
│       ├── markdown/
│       └── mermaid/
├── documentation/
│   ├── SecureHeadway-Ansible-AWX-Implementation-Approach.md
│   ├── current-state-index.md
│   ├── checkpoints/
│   ├── installation/
│   ├── architecture/
│   ├── configuration/
│   └── operations/
├── verification/
│   ├── step-01/
│   ├── step-02/
│   ├── step-03/
│   └── cumulative/
├── reports/
│   └── rebuild-history/
└── .github/
    └── workflows/
```

As additional steps are accepted, create corresponding `verification/step-NN/` directories. Role names above are logical groupings, not a commitment to one role per numbered step. A step may invoke several roles; a role may be reused by multiple steps.

### 3.1 Repository practices

- Store executable automation and documentation templates in Git; generate outputs deterministically.
- Pin Ansible collections, Python dependencies, Helm charts, container images, and critical package versions where feasible; record the resolved versions in reports.
- Use separate inventories for **reference**, **disposable rebuild**, and future **cloud simulation** targets as needed.
- Avoid hardcoding workstation-specific paths in roles. Supply environment-specific values through inventories and variables.
- Use meaningful commits and annotated milestone tags such as `rebuild-001`, `rebuild-002` only after accepted gates pass.
- Keep raw logs and potentially dangerous operational credentials in controlled local storage; publish selected reports. Internal development IP addresses and topology may be public by project choice, but **never publish live passwords, API tokens, private keys, or cloud credentials**.

---

## 4. Numbered implementation roadmap

**Sequencing rule:** Every numbered step contains four deliverables: (a) deployment automation, (b) Ansible-based verification, (c) generated/validated documentation, and (d) a successful cumulative clean rebuild through that step.

| Step | Step name | Primary tasks | Minimum acceptance evidence |
|---|---|---|---|
| **00** | **Baseline, scope, and automation control plane** | Freeze/reference the current working design; inventory assets and dependencies; establish public repository, Git workflow, persistent AWX management VM, bootstrap process, execution environment, and artifact export path. | AWX survives test-cluster deletion; inventory/repository sync works through the approved path; baseline and bootstrap runbook validated. |
| **01** | **Hyper-V disposable VM provisioning** | Define virtual switches/disks/VM sizing; automate disposable Ubuntu VM creation using PowerShell and Ubuntu autoinstall/cloud-init where applicable; ensure clean teardown. | New VMs created from a clean image with expected CPU, RAM, disk, NIC, and identity; teardown does not touch reference VMs. |
| **02** | **Ubuntu operating-system baseline** | Configure accounts, SSH keys, packages, time sync, hostname, OS settings, filesystem mounts, and systemd prerequisites. | Ansible verifies users, permissions, versions, services, mounts, and SSH access on all in-scope VMs. |
| **03** | **Network and name-resolution foundations** | Configure static addresses/routes and appropriate DNS clients; establish verified connectivity between management, nodes, PKI, and database. | Ansible tests addresses, routes, resolver behavior, required ports, and network isolation; no unintended internet routing. |
| **04** | **Kubernetes control-plane bootstrap** | Install pinned container runtime and Kubernetes components; initialize control plane; configure kubeconfig and API access. | Node Ready/control-plane health, API connectivity, versions, and certificates verified. |
| **05** | **Kubernetes worker enrollment** | Install runtime/Kubernetes components on workers; join workers; validate node inventory and scheduling. | All expected nodes Ready; scheduling and inter-node connectivity pass. |
| **06** | **Cluster networking and policies** | Install/configure Calico and namespace/network policies; validate pod-to-pod, pod-to-service, and restricted traffic. | Positive and negative network tests pass; policies match documented intent. |
| **07** | **Storage and persistence** | Deploy Longhorn (or approved equivalent), configure storage classes, test PVC lifecycle and restart behavior. | Dynamic provisioning, attach/mount, persistence, and recovery checks pass. |
| **08** | **Load balancing and gateway** | Configure MetalLB address pool and Envoy Gateway; provision HTTP listener/routing and local VIP. | Expected VIP, Gateway/Route conditions, HTTP routing, and allowed/denied paths pass. |
| **09** | **PKI and authoritative DNS** | Automate dedicated PKI VM services, CA hierarchy, Smallstep configuration, authoritative internal DNS, and CA trust distribution. | CA chain, CA service, DNS records, trust anchors, permissions, and service restart checks pass; root-key handling follows the final approved design. |
| **10** | **Cluster DNS and certificate lifecycle** | Add CoreDNS conditional forwarding; deploy/configure cert-manager; ACME issuer and HTTP-01 integration; certificate issuance/renewal tests. | Internal DNS and `cluster.local` both resolve; ACME issuance succeeds; issued chain and renewal behavior verified. |
| **11** | **HTTPS ingress and application connectivity** | Configure Envoy TLS listeners, certificates, HTTPS routes, application-to-database access, and namespace integration. | End-to-end HTTPS, trust, routing, application health, and DB connectivity pass. |
| **12** | **Observability and operational checks** | Ansible-install Prometheus, Alertmanager, node-exporter, kube-state-metrics, Grafana, Loki, and Alloy on the disposable target; provision metrics scraping, datasources, dashboards, Longhorn-backed persistent storage, and alert routing. | Prometheus targets and Kubernetes/application metrics, Grafana Prometheus/Loki datasources, Loki log ingestion, dashboards, alert routing, persistence, restart checks, and cumulative rebuild all PASS. |
| **13** | **Application deployment and CI/CD integration** | Implement GitHub Actions build/test/publish for ASP.NET Core Web API and Next.js; deploy versioned artifacts to disposable target via approved credentials and deployment mechanism; test controlled promotion, rollout and rollback. | Both pipelines, target-only credential boundaries, deployment provenance, health checks, rollout/rollback, and application workflows pass. |
| **14** | **Full environment rebuild and portability review** | Run full clean-room rebuild; repeat idempotency/drift tests; finalize disaster-rebuild procedure for the test environment; document EKS/GKE migration deltas. | All cumulative gates PASS, complete report bundle, versioned milestone, and reviewed consolidated runbook. |

**Important:** Steps 09–11 must reflect the *actual* final PKI/HTTPS architecture established during the current manual phase. The order can be adjusted for prerequisites (for example, PKI trust may need to be provisioned earlier), but all previous steps remain in the cumulative verification scope. OPNsense/staging automation and standalone TimescaleDB rebuilding are optional additional workstreams until their boundaries are explicitly agreed.

---

## 5. Cumulative rebuild lifecycle

### 5.1 Iteration matrix

| Iteration | Disposable rebuild scope | Verification scope | Documentation scope |
|---|---|---|---|
| 01 | Step 01 | Step 01 | Step 01 + baseline |
| 02 | Steps 01–02 | Steps 01–02 | Consolidated Steps 01–02 |
| 03 | Steps 01–03 | Steps 01–03 | Consolidated Steps 01–03 |
| 04 | Steps 01–04 | Steps 01–04 | Consolidated Steps 01–04 |
| N | Steps 01–N | Steps 01–N | Consolidated Steps 01–N |

Step 00 is the persistent management/bootstrap prerequisite and is verified before each iteration; its management infrastructure is **not** destroyed as part of disposable cluster rebuilds.

### 5.2 Cumulative workflow

```mermaid
flowchart TD
    A["Select iteration N and approved Git revision"] --> B["Protect reference environment and validate targets"]
    B --> C["Delete only disposable rebuild targets"]
    C --> D["Provision clean targets"]
    D --> E["Execute Ansible Steps 01..N"]
    E --> F{"Deployment passed?"}
    F -- No --> X["Capture partial evidence, generate failure documentation, update index; block acceptance"]
    F -- Yes --> G["Run read-only Ansible verification for Steps 01..N"]
    G --> H{"All functional checks passed?"}
    H -- No --> X
    H -- Yes --> I["Generate Markdown / Mermaid from vars and observed facts"]
    I --> J["Validate documented facts, links, diagrams, and schema"]
    J --> K{"Documentation gate passed?"}
    K -- No --> X
    K -- Yes --> L["Repeat Ansible apply and test idempotency"]
    L --> M{"No unintended changes?"}
    M -- No --> X
    M -- Yes --> P["Approve, publish reports, tag milestone"]
    P --> Q["Advance to iteration N+1"]
    X --> R["Review recorded failure, correct source, tests, or templates"]
    R --> B
```

### 5.3 Required failure behavior

- Fail immediately when a critical prerequisite is missing; do not suppress failures to make a report appear green.
- Preserve logs and verification evidence **even if deployment fails** (use AWX workflow failure branches or Ansible `block`/`rescue`/`always` appropriately).
- A local manual repair is diagnostic only; it does **not** count as a successful rebuild. Commit the correction and rerun the complete cumulative sequence from clean targets.
- Separate **expected/allowed changes** (e.g., fresh machine IDs, certificate serials, timestamps) from unintended configuration drift.
- Publish a milestone tag only after all gates pass.

---

## 6. Ansible implementation strategy

### 6.1 Three automation layers

1. **Provisioning layer:** PowerShell/Hyper-V automation and Ubuntu unattended installation. Ansible may orchestrate PowerShell over an authorized Windows management endpoint, but the host must already be reachable and credentialed.
2. **Configuration layer:** Idempotent Ansible roles for OS, networking, Kubernetes, PKI, storage, ingress, observability, and application integration.
3. **Verification/documentation layer:** Independent read-only checks, evidence normalization, Jinja2 rendering, validation, and publication.

### 6.2 Role contract

Every infrastructure role should provide:

```text
roles/<role_name>/
├── defaults/main.yml       # Defaults; override through inventory
├── tasks/main.yml          # Declarative configuration
├── handlers/main.yml       # Controlled restarts/reloads
├── templates/              # Managed service configuration
├── files/                  # Non-secret static assets, if needed
├── meta/main.yml           # Dependencies and role metadata
└── verify/main.yml         # Read-only checks and assertions (proposed convention)
```

The `verify/main.yml` location is a **project convention**, not a built-in Ansible role entry point. The verification playbook must explicitly import/include it. Each verification should report the expected value, observed value, PASS/FAIL, host, step ID, and supporting evidence.

### 6.3 Verification module preferences

Use `ansible.builtin.assert`, `stat`, `service_facts`, `package_facts`, `setup`, `uri`, `wait_for`, `command` with `changed_when: false`, and Kubernetes-aware modules where appropriate. Run specialized scripts via `ansible.builtin.script` or `command` only where native modules are insufficient. Register results and assert their status; do not merely print output.

Example conceptual check:

```yaml
- name: Verify Smallstep CA service
  hosts: pki
  gather_facts: true
  tasks:
    - name: Collect service facts
      ansible.builtin.service_facts:

    - name: Assert CA is running
      ansible.builtin.assert:
        that:
          - ansible_facts.services['step-ca.service'].state == 'running'
        fail_msg: 'PKI verification failed: step-ca.service is not running'
        success_msg: 'PKI verification passed: step-ca.service is running'
```

For tests that modify state (e.g., creating a test PVC or issuing a test certificate), use isolated fixtures and explicit cleanup. Do not describe these as strictly read-only checks; distinguish non-destructive observation from controlled functional probes.

### 6.4 Idempotency and clean rebuild are separate gates

- **Clean rebuild:** From blank disposable targets, Steps 01..N produce the intended environment.
- **Idempotency:** Reapplying configuration to that environment produces no unintended changes.
- **Drift detection:** Independent verification detects changes outside the approved desired state.
- **Functional correctness:** The services actually perform their intended operations, not merely appear installed.

These are related but different tests. All are required.

---

## 7. Documentation-as-code strategy

### 7.0 Documentation-driven infrastructure delivery — mandatory contract

**Documentation is a first-class output of infrastructure delivery, not a retrospective task.** The manual implementation demonstrated that reconstructing commands, decisions, configuration, and failures from limited conversation history is unreliable. The Ansible implementation must capture these artifacts *during* each execution.

A numbered step is **not complete** until Ansible has deployed it, observed the resulting state, verified its behavior, generated the required Markdown/Mermaid and machine-readable reports, and validated documented claims against recorded evidence. This contract applies to the **entire cumulative Steps 01..N rebuild**, not only the newest step.

**Mandatory per-iteration outputs** (including failed iterations where feasible):

1. **Execution manifest:** iteration and step range, Git revision, AWX workflow/job identifiers, start/end timestamps and time zone, approved inventory, target identities, and artifact checksums.
2. **Exact execution record:** playbook/role/task identifiers, Ansible invocation and relevant parameters, delegated PowerShell/Bash commands, changed files/resources, return codes, and retained output references. Generated runbooks must not claim to reproduce literal commands if only task metadata was captured; provide the actual command or point to the source playbook and execution record.
3. **Observed configuration snapshot:** installed versions, IPs, services, ports, files, Kubernetes resources, and relevant actual configuration values, with explicit distinction between desired and observed values.
4. **Verification evidence:** expected and observed results, PASS/FAIL/NOT_RUN/NOT_APPLICABLE, timestamps, dependencies, and actionable failure details.
5. **Generated documentation:** installation, configuration, architecture, operations, Mermaid diagrams, and a cumulative current-state checkpoint appropriate to the iteration.
6. **Documentation validation report:** schema checks, fact-to-document comparisons, links, Markdown/Mermaid validation, completeness, and the exact Git revision of the templates and source.
7. **Index update:** a ready-to-commit `documentation/current-state-index.md` entry and refreshed Current Execution State, even when a run fails (marked FAIL or PARTIAL, never VERIFIED).

**Failure-path rule:** reporting is independent of deployment success. Use AWX success/failure workflow branches and/or Ansible `block`/`rescue`/`always` with a durable evidence store so an unsuccessful run still produces a partial diagnostic checkpoint. If a host is unreachable or facts cannot be collected, label them **UNAVAILABLE** or **NOT_RUN**; never invent observed values. Report-generation failure is itself a failed acceptance gate and must remain visible in AWX even if publication cannot complete.

**Acceptance invariant:** *No verified infrastructure without verified documentation; no accepted milestone without reproducible automation and retained execution evidence.*


### 7.1 Sources of documentation truth

| Source | Examples | Documentation role |
|---|---|---|
| Declared desired state | Inventory, `group_vars`, `host_vars`, role defaults, pinned versions | What Ansible intends to configure |
| Observed environment | Gathered facts, service state, version commands, API responses, DNS results | What was actually deployed |
| Verified evidence | Assertions, HTTP/DNS tests, Kubernetes conditions, connectivity checks | What was functionally proven |
| Curated explanation | Jinja2 prose templates and architecture decisions | Why it was designed this way and how to operate it |

**Never infer an installed version solely from a desired variable.** Documentation should explicitly distinguish intended and observed values and indicate when verification was not completed.

### 7.2 Generated artifacts

- **Installation runbook:** prerequisites, exact execution sequence, commands, dependencies, recovery steps.
- **Configuration reference:** host/role/service inventory, versions, ports, paths, settings, and observed state.
- **Architecture reference:** topology, trust boundaries, dependencies, Mermaid diagrams, Kubernetes portability notes.
- **Operations guide:** health checks, controlled restart, certificate renewal, logs, rollback, and troubleshooting.
- **Verification report:** per-step PASS/FAIL, expected/observed values, evidence references, revision, run ID, and timestamp.
- **Cumulative current-state checkpoint:** a timestamped, immutable snapshot of the accepted Steps 01..N, including deviations and corrective actions.

### 7.3 Generation pipeline

```mermaid
flowchart LR
    INV["Inventory + group/host vars"] --> RENDER["Jinja2 Markdown / Mermaid templates"]
    ROLE["Role metadata + curated explanations"] --> RENDER
    FACTS["Ansible facts + service/API probes"] --> NORM["Normalized evidence JSON"]
    TESTS["Verification assertions"] --> NORM
    NORM --> RENDER
    RENDER --> MD["Generated Markdown + Mermaid"]
    MD --> CHECK["Schema + fact comparison + Markdown/Mermaid validation"]
    NORM --> CHECK
    CHECK -->|PASS| PUB["Reviewed GitHub publication + milestone tag"]
    CHECK -->|FAIL| STOP["Block acceptance and retain diagnostics"]
```

### 7.4 Documentation validation rules

1. Required sections and step IDs exist; references and relative links resolve.
2. Documented hostnames, IPs, services, ports, package versions, and paths match normalized observed facts, except for explicitly labeled planned values.
3. Mermaid syntax is checked with a compatible rendering/validation tool in CI or a local pipeline.
4. JSON evidence conforms to a versioned schema; missing checks are **NOT RUN**, not PASS.
5. Every factual PASS has an evidence record with command/module, target, observed value, and timestamp.
6. Generated files do not contain private keys, passwords, authentication tokens, or other credential material.
7. Markdown is regenerated after each accepted iteration; published changes are reviewable in Git.
8. Historical milestone artifacts are immutable; current consolidated documents may be updated.

### 7.5 Evidence record (illustrative schema)

```json
{
  "run_id": "rebuild-003-example",
  "git_revision": "<commit-sha>",
  "step_id": "03",
  "target": "k8s-control-01",
  "check_id": "dns.internal.resolution",
  "expected": "acme-test.secureheadway.internal resolves to 172.16.0.200",
  "observed": "172.16.0.200",
  "status": "PASS",
  "checked_at_utc": "<ISO-8601-timestamp>",
  "evidence_file": "verification/step-03/dns-check.json"
}
```

This is an example contract, not a real verification result. Avoid placing raw passwords or credentials in `observed` or evidence files.

### 7.6 Checkpoint index, naming, and daily continuity

Maintain `documentation/current-state-index.md` as the authoritative chronological index and daily resume pointer. It includes an **Overview**, **Current Execution State** (workstream, last accepted step, latest verified checkpoint, next action, open issues, approach revision, updated timestamp), **Status Definitions**, and **Index of Checkpoint Documents**.

Use the established checkpoint filename convention for new files:

`SecureHeadway_K8S_<Milestone>_YYYY-MM-DD_HHMM.md`

Example: `SecureHeadway_K8S_Observability_Verified_2026-11-14_1135.md`. The `SecureHeadway_K8S` prefix is retained consistently across Hyper-V, PKI, Kubernetes, and AWX workstreams. Preserve historical filenames even if they used different patterns; do not break existing links. If two new checkpoints fall within the same minute, add a collision-safe suffix rather than overwrite a file. Record the time zone explicitly in checkpoint metadata and prefer UTC for machine-readable timestamps.

Each checkpoint records target VM identity/OS/IP, exact commands or Ansible task and invocation references, observed output, changes, verification statuses, failures/corrections, diagrams when applicable, cloud portability notes, source revision, and documentation validation outcome.

For **every** milestone, generate **both** the timestamped checkpoint and its corresponding Markdown index entry, including a concise milestone description and one status: `VERIFIED` (all acceptance evidence complete), `PASS` (specified test passed), `PARTIAL` (incomplete), `PENDING` (not yet run), or `FAIL` (failed). Distinguish overall milestone status from individual test statuses. Update the Current Execution State after the run; never advance the *last accepted step* for a failed iteration. Validate that every index link resolves and that no historical checkpoint is overwritten.

**Daily session baseline:** review this Implementation Approach, `current-state-index.md`, and the latest relevant checkpoint before resuming. At session end, reconcile the index and create a new timestamped checkpoint where work or verified state changed. Record the Implementation Approach Git commit in each checkpoint to link execution to the governing requirements.


---

## 8. AWX orchestration and GitHub integration

### 8.1 AWX objects

| AWX object | Proposed use |
|---|---|
| Organization / Team | Secure Headway automation access boundaries |
| Project | Git-tracked automation source, synchronized through approved local Git transfer or direct access if available |
| Inventory | Disposable rebuild targets, persistent management targets, reference-only hosts |
| Credentials | SSH/WinRM, privilege escalation, API authentication; stored in AWX, not committed |
| Execution Environment | Pinned Ansible and collections for reproducible execution |
| Job Templates | Provision, deploy, verify, document, export evidence |
| Workflow Template | Ordered cumulative rebuild with success/failure branches |
| Schedules | Optional recurring non-destructive verification after the environment is established |
| API / Job history | Machine-readable execution status and audit trail |

### 8.2 AWX workflow

```mermaid
flowchart TD
    S["AWX: Start rebuild-through-N"] --> P["Preflight: approved targets + pinned revision"]
    P --> H["Hyper-V clean provisioning"]
    H --> D["Ansible deployment: Steps 01..N"]
    D --> V["Ansible verification: Steps 01..N"]
    V --> DOC["Generate and validate docs"]
    DOC --> IDEM["Idempotency check"]
    IDEM --> OK{"All gates PASS?"}
    OK -- Yes --> EXP["Export reviewed evidence to workstation"]
    EXP --> GIT["GitHub commit / milestone tag"]
    OK -- No --> FAIL["Preserve logs and failed-run report"]
    P -. failure .-> FAIL
    H -. failure .-> FAIL
    D -. failure .-> FAIL
    V -. failure .-> FAIL
    DOC -. failure .-> FAIL
    IDEM -. failure .-> FAIL
```

**Implementation detail:** AWX job success alone is insufficient. The workflow must consume explicit verification and documentation gate results. Failed deployment jobs should still trigger evidence collection.

### 8.3 GitHub publication without exposing local AWX

The Windows 11 workstation has outbound GitHub access. It can serve as a controlled synchronization bridge:

1. Fetch approved source changes from GitHub to a local working copy.
2. Make those sources available to AWX through an approved local Git mirror, mounted checkout, or other tested mechanism.
3. AWX executes against isolated targets and writes a local evidence bundle.
4. Workstation retrieves the evidence bundle, validates/redacts credentials, and commits selected Markdown, Mermaid, JSON, and summaries to GitHub.
5. A public repository URL allows remote review of published evidence **on demand**, but does not permit direct access to AWX or the private network.

Do not assume that GitHub Actions runners can reach local VMs. GitHub Actions should handle repository-level checks (YAML lint, Ansible syntax/lint with dependencies, Markdown, Mermaid, schemas, secret scanning); local AWX handles real infrastructure verification.

---

## 9. Quality gates and definition of done

A numbered step is **DONE** only if all gates below pass in a fresh cumulative rebuild. Documentation/reporting is part of delivery, not deferred cleanup; failed runs must still produce best-effort diagnostic documentation and an index entry.

| Gate | Required outcome |
|---|---|
| G0 — Safety / preflight | Approved target inventory, immutable source revision, and clean-target isolation verified |
| G1 — Provisioning | Disposable targets created from approved clean images |
| G2 — Deployment | All Steps 01..N complete with no unhandled failures |
| G3 — Configuration verification | Desired settings match observed service, OS, and cluster state |
| G4 — Functional verification | Positive/negative behavior and dependency tests pass |
| G5 — Documentation verification | Required Markdown/Mermaid, checkpoint, index entry, and structured reports were generated; documented claims agree with observed evidence |
| G6 — Idempotency | Reapplication causes no unintended changes |
| G7 — Publication | Reports archived, milestone tagged, and consolidated documentation updated |

A report must distinguish `PASS`, `FAIL`, `NOT_RUN`, and `NOT_APPLICABLE`. Missing evidence must never be silently treated as success. Require explicit approval before any destructive operation on targets outside the disposable rebuild inventory.

### 9.1 Milestone acceptance record

Each accepted milestone should include:

- Iteration number and cumulative step range.
- Git commit SHA, dependency lock versions, AWX job/workflow IDs.
- Target inventory, OS/container/Kubernetes/component versions, and timestamps.
- Per-check expected vs observed results, evidence references, and status.
- Documentation validation results and checksum/commit linkage.
- Idempotency summary, known limitations, approved deviations, and reviewer sign-off.

---

## 10. Cloud portability and future production considerations

The local cluster is a **development/testing simulation**, even when its namespace is named `secureheadway-production`. For each component, document:

| Area | Kubernetes-portable | Hyper-V/local-specific | Future AWS EKS / Google GKE consideration |
|---|---|---|---|
| Workloads | Deployments, Services, ConfigMaps, probes, many policies | Local VM addressing and host mounts | Managed identities, image registry, cloud networking, rollout strategy |
| Networking | Service discovery, policy intent, Gateway API resources where supported | Calico installation details, MetalLB LAN VIP, local routes | Managed CNI, cloud load balancer, Gateway controller and policy compatibility |
| Storage | PVC concepts, StorageClasses as interfaces | Longhorn disks and node layout | EBS/EFS or Persistent Disk/Filestore CSI classes, backup strategy |
| Certificates | cert-manager resources, trust principles | Internal Smallstep CA, CoreDNS zone, local ACME reachability | Managed DNS, public/private CA choice, DNS-01/HTTP-01 feasibility, trust distribution |
| Observability | OpenTelemetry/logging concepts, Grafana/Loki components | Local retention/storage/endpoint configuration | Managed logging, IAM, scalable storage, alerting |
| Provisioning | Ansible validation patterns and app configuration | PowerShell, Hyper-V, Ubuntu autoinstall | Terraform/cloud provisioning, managed Kubernetes node lifecycle |

Cloud production will require separate security, resilience, scaling, backup, availability, and cost design; passing local simulation tests is not equivalent to production readiness.

---

## 11. Risks, dependencies, and decisions to resolve

| Topic | Decision / mitigation |
|---|---|
| Current-phase completion | Do not begin the Ansible rebuild project until PKI/DNS/cert-manager/HTTPS manual integration is verified and documented. |
| Final source of truth | Reconcile all current-state runbooks with live facts at kickoff; do not encode stale addresses, versions, or service paths. |
| AWX bootstrap | Define persistent management host, installation method, local Git sync, and restoration procedure before Step 01. |
| Hyper-V control | Decide PowerShell remoting method, permissions, and safe target allowlists. |
| Disposable resources | Define non-overlapping VM names, MACs, disks, IPs, and teardown safeguards. |
| PKI root key | Confirm approved root key lifecycle, trust bootstrapping, and whether root operations remain manual/offline. |
| External TimescaleDB | Decide whether to automate DB VM creation or only validate connectivity and schema in initial scope. |
| Earlier staging/OPNsense environment | Decide whether it is a separate later automation workstream. |
| Rebuild time | Measure iteration duration; optimize only after preserving clean-rebuild rigor. |
| Public repository | Review every export for credentials; public infrastructure topology is acceptable by project decision. |
| Historical evidence | Store large/raw logs locally if needed; publish concise, traceable reports and durable artifact references. |
| Documentation verification | Establish a versioned evidence schema and automated cross-checks before the first accepted milestone. |

---

## 12. Project initiation checklist — after current phase closes

- [ ] Current infrastructure/PKI/HTTPS integration completed and verified.
- [ ] Final reference runbooks, diagrams, versions, and network inventory available.
- [ ] Confirm exact first-wave rebuild scope (Kubernetes VMs, PKI VM, external DB, staging/OPNsense).
- [ ] Choose and provision persistent AWX management host and bootstrap process.
- [ ] Verify Windows-to-GitHub and Windows-to-AWX controlled synchronization.
- [ ] Establish safe disposable Hyper-V VM inventory and teardown protection.
- [ ] Establish Ansible execution environment and pinned dependency versions.
- [ ] Approve evidence schema, Markdown templates, Mermaid validation, and failure gates.
- [ ] Implement Step 01, perform clean rebuild, verify, document, and tag `rebuild-001`.
- [ ] Proceed to Step 02 only after Step 01 acceptance; then rebuild Steps 01–02 from clean targets.

---

## 13. Final success criteria

The automation initiative succeeds when a new operator, starting with documented prerequisites and an approved clean baseline, can:

1. Bootstrap the persistent management tooling without relying on undocumented configuration.
2. Execute a complete clean rebuild of the Secure Headway development environment using the versioned automation.
3. Obtain Ansible-generated evidence proving that all required infrastructure and application functions work.
4. Generate complete Markdown/Mermaid runbooks whose machine-checkable claims agree with observed infrastructure facts.
5. Repeat the configuration without unintended changes and diagnose any failures from retained AWX/report evidence.
6. Reproduce a previous accepted milestone from its Git revision and dependency locks.
7. Explain what is reusable in Kubernetes and what must change for AWS EKS or Google GKE.

**Operating rule:** *Build cumulatively. Verify cumulatively. Document from evidence. Rebuild cleanly. Advance only on PASS.*

---

## AWX management platform decisions — 2026-11-22

**Status: Architecture approved / implementation pending.** These decisions supersede earlier TBD fields for AWX hosting, but do not constitute deployment evidence.

### Dedicated management VM

| Property | Approved design |
|---|---|
| VM | `ubuntu-awx-01` |
| Hyper-V host | `172.16.0.11` |
| Hyper-V network | `Public Virtual Switch` (External), Main LAN `172.16.0.0/24` |
| Static IP | `172.16.0.17/24` (user confirmed available/reserved) |
| Static MAC | `00-15-5D-28-40-14` (user confirmed reserved) |
| Gateway | `172.16.0.1` |
| OPNsense | Not part of AWX hosting or its management network design |
| OS | Ubuntu Server 24.04 LTS |
| Kubernetes | Dedicated persistent single-node K3s, separate from disposable kubeadm cluster |
| AWX | AWX Operator-managed deployment |
| PostgreSQL | AWX-only database, Operator-managed inside K3s |
| Sizing | 4 vCPU and 12 GiB RAM proposed; **approved disks: 80 GB OS/K3s/AWX and 40 GB AWX-only PostgreSQL (120 GB total)** |
| Status | **Two-disk allocation approved 2026-11-22**; CPU/RAM and implementation details to validate before provisioning |

The separate PostgreSQL disk is **not automatically persistent across a K3s rebuild**. Define and test local-path/PVC placement, database backup, AWX secret-key preservation, and restore procedures. AWX bootstrap/recovery must work without AWX itself. No application market-data workloads will share AWX PostgreSQL.

### GitHub documentation, verification evidence, and cost policy

The public `secureheadway-infrastructure` Git repository is the **version-controlled permanent record** for approved automation, Markdown documentation, Mermaid diagrams, and compact sanitized PASS/FAIL verification evidence. Publish cumulative rebuild summaries and a traceable index update for every iteration, including failed/partial iterations.

- Commit text-based Ansible YAML, documentation, compact JSON verification results, and sanitized summaries.
- Retain detailed AWX job output locally in AWX for a bounded period; **30–90 days is a proposed starting range**, to be confirmed and implemented as a retention policy.
- Do not commit raw verbose logs, VM/VHD images, PostgreSQL backups, binary archives, or large diagnostics to Git.
- Avoid Git LFS and unnecessary GitHub Actions artifact/package storage; verify plan-specific billing and quotas before enabling metered services. Set cost alerts/budgets for metered services where available.
- Never publish passwords, API tokens, SSH/private keys, AWX encryption secrets, sensitive certificate material, or unsanitized outputs. Apply automated secret scanning and publication approval before GitHub push.
- Use a controlled publishing route from AWX/local evidence storage through the authorized GitHub sync mechanism; do not assume direct GitHub connectivity from every managed host.
- Record report checksums, source Git revision, job identifiers, verification status, and observed-versus-desired state. Fail documentation/publication acceptance gates if required evidence is missing.
- Repository growth must be monitored because Git history retains previous versions; do not assume text storage is literally unlimited or free for every GitHub feature.

### Completed planning verification

**AWX-001 — Hyper-V VM network-adapter inventory: PASS (user-supplied output).** Inventory covered 11 VMs and 14 network adapters. Existing static MACs `00-15-5D-28-40-10` through `00-15-5D-28-40-13` were observed; proposed AWX MAC `00-15-5D-28-40-14` was absent from the provided inventory and subsequently confirmed reserved by the user. This is planning evidence only, not evidence that the AWX VM exists.

**Next step:** AWX-002, implement the approved two-disk layout, verify dedicated PostgreSQL PVC placement on Disk 2, and create `ubuntu-awx-01`; capture actual Hyper-V configuration and verification before marking complete.

---

## Parallel Kubernetes reference and Ansible-target architecture — 2026-11-22

**Approved requirement:** Keep the manually built Kubernetes cluster (`k8s-control-01`, `k8s-worker-01`, `k8s-worker-02` at `172.16.0.40–42`) operational and unchanged as a **reference** while a second, independently identified Kubernetes cluster is provisioned and repeatedly rebuilt by Ansible. Both are development/test-only; the `secureheadway-production` namespace is a production **simulation** in each cluster, not real production. The reference cluster is **never** a deletion target. The persistent AWX controller `ubuntu-awx-01` (`172.16.0.17`) remains outside both clusters.

### Target addressing — USER-CONFIRMED RESERVED

| Role | Reference VM / IP | Proposed new target VM / IP |
|---|---|---|
| Control plane | `k8s-control-01` / `172.16.0.40` | `ubuntu-k8s-control-01` / `172.16.0.50` |
| Worker 1 | `k8s-worker-01` / `172.16.0.41` | `ubuntu-k8s-worker-01` / `172.16.0.51` |
| Worker 2 | `k8s-worker-02` / `172.16.0.42` | `ubuntu-k8s-worker-02` / `172.16.0.52` |

**Reservation confirmed by user, 2026-11-22.** The three target IP/MAC pairs below are reserved. The Hyper-V host's configured dynamic MAC pool was verified as `00-15-5D-00-0B-00` through `00-15-5D-00-0B-FF`, which does not overlap these static MACs. Physical VM deployment, assigned adapter identities, and connectivity remain unverified.

| Target VM hostname | Reserved IP | Reserved static MAC |
|---|---|---|
| `ubuntu-k8s-control-01` | `172.16.0.50` | `00-15-5D-28-40-15` |
| `ubuntu-k8s-worker-01` | `172.16.0.51` | `00-15-5D-28-40-16` |
| `ubuntu-k8s-worker-02` | `172.16.0.52` | `00-15-5D-28-40-17` |

### Isolation and acceptance requirements

- Separate VM names, IP/MAC identities, VM disks, Kubernetes API endpoints, kubeconfig contexts, and Ansible inventories for `reference` and `disposable-target`.
- Namespace `secureheadway-production` may exist independently in both clusters. Verify context and target inventory explicitly before any destructive action; use an allowlist of disposable VM IDs and a hard denylist of reference VM IDs.
- Allocate a **distinct** MetalLB external IP pool/VIP for the target cluster: **`172.16.0.201`** (user-selected), separate from reference VIP **`172.16.0.200`**. In MetalLB Layer 2 mode these VIPs are advertised using the current announcing node's MAC; do **not** assign dedicated static MACs to VIPs. Exclude both VIPs from DHCP allocations and verify no existing address conflicts. Plan DNS records, certificate names/SANs, ingress endpoints, and any shared dependencies independently.
- Cluster pod/service CIDRs may be reused only if routing remains isolated and no overlapping networks are interconnected; prefer an explicit CIDR design after confirming Calico and service-network settings. Do not assume that using the same namespace makes the clusters equivalent.
- Both clusters may need simultaneous Hyper-V RAM, CPU, storage, network, and shared service capacity. Validate concurrent capacity before beginning cumulative rebuilds; previous non-concurrency capacity assumptions do not apply to this comparison phase.
- Use the manually built reference cluster as a read-only configuration/functional baseline; document deviations and compare verified results. Rebuild and destroy only the new Ansible target cluster.
- Preserve PostgreSQL/PKI and other shared services unless separate disposable test equivalents are explicitly designed; avoid destructive tests against shared databases or CA state.
- IP/MAC reservations are user-confirmed; actual target VM deployment is **not** claimed by this planning update.

### DHCP VIP exclusion confirmation — 2026-11-22

User confirmed Netgear RAX50v2 DHCP server at `172.16.0.1` was changed and saved with DHCP ending address `172.16.0.199`. Accordingly, reference MetalLB VIP `172.16.0.200` and Ansible target VIP `172.16.0.201` are outside the DHCP allocation range. **Router setting: user-confirmed PASS.** Starting address not captured; independent address-conflict and reference MetalLB health verification remain pending. MetalLB Layer 2 VIPs do not require separate MAC-based DHCP reservations.

## CI/CD and Grafana target scope approval — 2026-11-22

**APPROVED SCOPE / PLANNING ONLY:** The user requires CI/CD **and Grafana observability** within the Ansible-built disposable Kubernetes target, not merely an infrastructure-only rebuild. The existing roadmap Steps 12 (observability) and 13 (applications and CI/CD) are mandatory acceptance gates; both must participate in cumulative clean rebuilds through their respective steps.

- **CI/CD:** GitHub Actions builds, tests and publishes the ASP.NET Core Web API and Next.js application; a controlled, versioned deployment path delivers artifacts to the **target cluster only**, using isolated Kubernetes credentials, target-specific configuration, rollout health checks and tested rollback. Choose/approve the exact image registry and deployment/GitOps mechanism before implementation; do not assume direct runner connectivity to the private LAN.
- **Grafana stack:** Ansible provisions Grafana, Loki and Grafana Alloy on the disposable target, including persistent storage where required, datasource and dashboard provisioning, log ingestion and functional tests. Include metrics, dashboards and alerting in the design; select the metrics backend and specific alert rules during implementation, rather than treating them as already deployed.
- **Verification:** A rebuild must demonstrate GitHub pipeline success, artifact identity, actual target application deployment, API/website health, rollout and rollback, Alloy-to-Loki log delivery, Grafana datasource queries, dashboards and persistence/restart behavior. Record sanitized PASS/FAIL evidence and generated documentation.
- **Isolation:** Reference cluster is read-only for baseline comparison; do not deploy to or delete it. Keep target kubeconfig, credentials, registry tags, storage, endpoints and VIP `172.16.0.201` distinct. Shared PKI and TimescaleDB remain protected from destructive tests.

**Status:** Scope approved and documented; no CI/CD or Grafana target deployment has yet been verified. AWX-002 remains next provisioning step after pending network checks.

### Prometheus and Alertmanager mandatory observability decision — 2026-11-22

**USER-APPROVED REQUIREMENT / NOT YET INSTALLED:** Step 12 must install and verify **Prometheus, Alertmanager, node-exporter, kube-state-metrics**, plus previously approved **Grafana, Loki, and Grafana Alloy**, on the disposable Ansible target Kubernetes cluster. Use a pinned `kube-prometheus-stack` Helm chart (subject to implementation validation), with only one Grafana instance in the target. Ansible must provision Grafana's Prometheus and Loki datasources, version-controlled dashboards and alert rules, and appropriate Longhorn-backed persistent volumes. Keep the reference cluster unchanged.

**Proposed initial sizing, subject to measurement:** Prometheus 2 GiB RAM / 20 GiB PVC; Grafana 512 MiB / 5 GiB; Loki 1 GiB / 10 GiB; Alertmanager 256 MiB / 2 GiB; approximately 1 GiB combined for Alloy, exporters and operator. Initial Prometheus retention 15 days and scrape interval 30 seconds, to be validated against actual cardinality and disk growth. These are planning estimates, **not approved VM sizing or measured resource consumption**.

**Required PASS/FAIL evidence:** Prometheus healthy and scraping all expected target nodes; node-exporter and kube-state-metrics data available; instrumented ASP.NET Core Web API metrics endpoint scraped securely (instrumentation to be implemented); Grafana Prometheus and Loki queries succeed; Alloy delivers representative logs; dashboards provisioned; Alertmanager test route validated; metrics/logs survive representative pod restart; Step 12 succeeds as part of a full cumulative clean rebuild. Next.js instrumentation requirements to be defined during application integration. Keep credentials, URLs, data and storage isolated from the reference cluster. **Status: design only; no deployment verification.**

## Failure investigation and rebuild authorization policy — 2026-11-22

**Required operating rule:** A failed Ansible step or verification gate **pauses cumulative rebuild progression**; it must **not** trigger automatic teardown of the failed disposable target. Preserve VMs, pods, logs, events, manifests, observed configuration and diagnostic evidence until root-cause investigation is complete. Investigation may span multiple sessions without a deadline. Read-only diagnostics and documented temporary manual experiments are permitted on the disposable target, but manual repairs are **not** milestone acceptance evidence.

**Controlled sequence:** (1) record failure and freeze target state; (2) investigate hypotheses and determine root cause; (3) test corrective changes in place as needed; (4) implement correction in version-controlled Ansible, verification tests, and documentation; (5) rerun targeted verification and obtain **explicit user authorization** for destructive target rebuild; (6) clean-rebuild Steps 01..N on **target VMs only**; (7) validate functional checks, idempotency, observed-state documentation and evidence; (8) accept milestone only when all gates PASS. If root cause remains uncertain, keep the milestone blocked and record unresolved hypotheses.

**Safety gates:** Never automatically delete the target after failure, never destroy or mutate the manual reference cluster, never erase local evidence needed for investigation, and never infer rebuild authorization from a prior general approval. Each destructive clean rebuild requires an explicit user go-ahead and a target identity check. Failed runs still produce timestamped partial checkpoints and sanitized status reports without falsely marking PASS.

### AWX-002 CPU and RAM approval — 2026-11-22

**USER-APPROVED DESIGN / NOT PROVISIONED:** Persistent `ubuntu-awx-01` uses **4 vCPUs and 12 GiB static RAM**, in addition to the previously approved 80 GB OS/K3s/AWX disk and separate 40 GB PostgreSQL disk. Planned Generation 2 Ubuntu Server 24.04 LTS VM, `Public Virtual Switch`, `172.16.0.17/24`, static MAC `00-15-5D-28-40-14`. Before creation, run read-only Hyper-V resource, identity, MAC, switch and disk-path checks. Actual provisioning, storage placement, guest IP configuration and functional verification remain pending.

## Architecture reconciliation — 2026-12-03

User approved independent manual AWX deployment and four managed VMs: ubuntu-k8s-control-01, ubuntu-k8s-worker-01, ubuntu-k8s-worker-02, ubuntu-pki-01. PKI is persistent, managed non-destructively; offline root and shared trust protected. Existing references to shared PKI describe dependency relationships, not exclusion from managed inventory. Only the three Kubernetes target VMs may be routinely rebuilt with explicit authorization. Kubernetes manages pods; Ansible installs/configures/verifies. Step 00 is manual AWX deployment and acceptance, not an Ansible playbook. Existing numbered target roadmap retained; PKI provisioning/configuration sequencing requires detailed review before execution. [Overall architecture](architecture/SecureHeadway-Infrastructure-Architecture.md) and [target architecture](architecture/Ansible-Target-Infrastructure-Architecture.md) govern topology. Historical target names superseded; recorded IP/MAC assignments retained pending verification. VIP .200/.201 records retained pending explicit reconciliation. No infrastructure changes.

## DOC-FRAMEWORK-001 milestone established — 2026-12-03

User authorized creation of [Documentation Framework Design and Validation](framework/Documentation-Framework-Design.md), charter commit 47e72358450723c1c568201d414782124875a1c6. Status PLANNED / OPEN; DOC-001–014 pending. Complete AWX manual deployment/readiness and obtain explicit transition approval before starting the separate Documentation Framework Design chat. Framework design, non-destructive proof of concept, positive/negative tests and explicit acceptance are mandatory prerequisites to AWX-TRANSITION-001 and the separate Ansible Automation Implementation chat. No verified infrastructure without verified documentation. Detailed schemas, templates, tools, repository extensions and tests require review; no implementation or infrastructure changes authorized. Existing numbered target roadmap retained, with framework acceptance as a prerequisite. Current work remains architecture user review and corrected Appendix F plan acceptance; next AWX-012C.3.6.1 only after authorization. No existing validation requirements closed.

## ARCH-ENV-001 implementation policy — 2026-12-03

Apply the approved [development configuration policy](architecture/SecureHeadway-Infrastructure-Architecture.md#arch-env-001--development-environment-and-configuration-flexibility-2026-12-03). Design shared roles for development flexibility, diagnostic access and configurable controls; production profile is future scope. No additional host firewall or restrictive SSH by default; production-specific hardening, HA and compliance are not mandatory absent approved test objectives. Retain safety, secret protection, independent verification, documentation and cumulative rebuild gates. Review existing requirements individually for development applicability before execution; record rationale and user acceptance for any reclassification. Do not automatically close or waive requirements. DOC-FRAMEWORK-001 must encode environment classification and applicability. Future handover must carry this policy. Existing roadmap and transition gates retained.

## AWX-TRANSITION-001 handover draft created — 2026-12-03

[AWX-to-Ansible Implementation Handover](transition/AWX-to-Ansible-Implementation-Handover.md) created at user request, commit d32a557b7c3a0d5d616418597abd0221209e8f01. Status DRAFT / NOT ACCEPTED / TRANSITION BLOCKED. Eleven proposed acceptance gates T01–T11 pending final review. Complete AWX manual readiness, then explicitly authorize the separate Documentation Framework Design chat; complete and accept DOC-FRAMEWORK-001 before final handover and explicit authorization of the separate Ansible Automation Implementation chat. ARCH-ENV-001 development-first policy and ARCH-AWX-001 manual AWX boundary retained. Final baseline, evidence, outstanding requirement dispositions and first implementation step pending. Appendix F plan accepted; next AWX-012C.3.6.1 documentation-only after authorization. Architecture review acceptance not inferred. No live changes, new chats or requirement closures.

## Handover document approval — 2026-12-03

User approved the documents following creation of the AWX-TRANSITION-001 handover and associated governing-document updates. Handover planning structure approved; final transition and implementation remain unauthorized. All readiness and framework gates retained. Separate architecture acceptance not inferred.

## DOC-RUNBOOK-001 — Authoritative rebuild procedure management (approved 2026-12-03)

Mandatory for manual AWX and future Ansible implementation. Maintain a dependency-ordered master execution index with stable step IDs, one designated current revision per step, direct links to complete authoritative procedures, target/account, prerequisites, status and next step. No executable current revision until independently verified and explicitly accepted for its intended scope; current pending validation is not rebuild-ready. Separate Part A authoritative procedures, Part B diagnostics/recovery and Part C immutable historical evidence. Failed and superseded revisions marked DO NOT EXECUTE; diagnostics excluded from normal sequence. Correct complete original procedure, validate syntax including embedded languages, independently execute/verify under authorization, obtain acceptance, supersede old revision, update index/registers and verify publication and semantic consistency. No manual script fragment assembly. Final acceptance blocked by missing, ambiguous, incomplete or unverified required procedures. Existing operational evidence does not substitute for clean-rebuild tests. Apply to cumulative rebuild iterations and DOC-FRAMEWORK-001; no infrastructure authorization or transition implied. See [runbook master index](installation/AWX-Installation-Runbook.md#0-master-rebuild-execution-index--doc-runbook-001).

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](architecture/Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. Integrate immutable baseline inputs, drift blocking, separate upgrade workflow, independent verification and CI/CD promotion; no implementation authorized.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](architecture/Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING; R01 historical at 7c0714d658f613964f4e0b40bb556306c1967b55. Implement SW-VERSION-009–014 via approved profiles, Hyper-V adapter, autoinstall, private generated inventories, AWX workflow gates, independent tests, scoped cleanup and comparison reports; safety fixtures before real provisioning.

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


## 2026-12-07 — AWX-001.7 current governing disposition

Current read-only customer procedures execute directly after automated checks; preparation-only mode optional. This supersedes earlier mandatory separate preparation/execution approvals for read-only work only. Configuration changes and restarts retain explicit authorization. Six current callers passed existing-host runtime review; all twelve standalone files independently retrieved at immutable pins and main, exact content/blob matches and independently recalculated SHA-256 matches. Runbook reconciliation commit `0e47892901eabe54bba394b2cd4921696574552e`; hardware guide reconciliation commit `190dbf3b7a5b0360a06eab225f151e6d16cfedd8`; both independently verified, caller code unchanged. CIV-01–08 scoped review supports formal conditional host acceptance review. Hardware readiness and concurrency restrictions retained. Final storage, network identity, LAN uniqueness and resource approval, fresh-host and negative-path testing, historical disclosure/private archive review remain outstanding. No original clean-rebuild requirement closure or infrastructure changes. AWX-001.8 administrator acceptance pending.


## 2026-12-07 — Approved customer-facing instructional approach

Customer-facing installation documentation shall be instructional, self-contained and task-oriented. Provide purpose, target, prerequisites, configuration acquisition and validation, complete execution instructions, expected results, verification, troubleshooting and next step. Customers do not participate in internal formal milestone acceptance, signatures, approval registers, publication verification or documentation administration. Retain technical safety gates, explicit confirmation of intended targets and configuration values before changes, and stop/reverify on failure. Internal implementation governance, administrator acceptance of project milestones, evidence and independent publication verification remain in internal project records. AWX-001.8 customer title becomes Final host preparation and configuration planning; internal AWX-001.8 documentation and formal acceptance remains pending until the revised customer procedure is developed and verified. No infrastructure changes or AWX-002 authorization.


## 2026-12-08 — Approved PowerShell two-ISO architecture

Administrator approved replacement of the active three-ISO design with the original authenticated Ubuntu Server ISO and a per-VM CIDATA seed generated by Windows IMAPI through PowerShell. Research demonstrated VM creation, Ubuntu installation, installed OS boot, administrative console login, DHCP connectivity and SSH access after a manual password-authentication correction. Fully unattended operation and installer log evidence were not independently established; static networking, initial usable SSH authentication, checkpoint control and media removal require formal implementation verification. No research VM constitutes clean-rebuild acceptance. Git for Windows supplies GnuPG and OpenSSL; no standalone MSYS2, WSL or customized ISO required. Revised AWX-002.1–12 sequence is in [the reconciled runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/ac77851dff2d4000d0fc60dc5278867a23e67897/documentation/installation/AWX-Installation-Runbook.md). Historical identifiers retain their original meaning. Prior host acceptance conditions, open requirements, manual AWX scope and deferred Ansible design remain unchanged. Next AWX-002.2 — Establish installation prerequisites and tools. No infrastructure changes authorized by this documentation step.


## 2026-12-09 — Approved AWX-002.6–12 consolidation

Administrator approved one PowerShell implementation and one customer-facing execution procedure for AWX-002.6 through AWX-002.12. Retain all seven identifiers as internal phases with individual verification and traceability. Preserve accepted AWX-002.1–5 and executable scripts. The consolidated procedure prepares machine configuration, password hash, user-data, meta-data, Windows IMAPI CIDATA seed ISO and installation readiness evidence; original authenticated ISO remains unchanged. No VM creation, VHDX creation, host networking changes, Ubuntu installation or Ansible implementation. Detailed design begins with CON-D01 (scope and architecture); parameter register, schema, security, artifact generation, verification and recovery design remain pending. No consolidated script released or executed; explicit execution authorization required. Existing acceptance qualifications and open rebuild requirements remain unchanged.


## 2026-12-09 — CON-D01 R01 accepted: consolidated scope and architecture

Administrator formally accepted CON-ARCH-001–020, subject to outstanding detailed design decisions.

| ID | Requirement |
|---|---|
| CON-ARCH-001 | One customer-facing executable PowerShell script |
| CON-ARCH-002 | One inline runbook execution block |
| CON-ARCH-003 | Windows PowerShell 5.1 x64 compatibility |
| CON-ARCH-004 | Modular, extensively documented internal functions |
| CON-ARCH-005 | Retain all seven AWX phase identifiers |
| CON-ARCH-006 | Reuse previously established installation configuration |
| CON-ARCH-007 | Automatically discover reliable machine-specific information |
| CON-ARCH-008 | Support customer-selected values and parameter overrides |
| CON-ARCH-009 | Require confirmation before configuration-changing operations |
| CON-ARCH-010 | Stop dependent phases when verification fails |
| CON-ARCH-011 | Support safe repeated execution |
| CON-ARCH-012 | Protect sensitive configuration and authentication artifacts |
| CON-ARCH-013 | Preserve the authenticated original Ubuntu ISO |
| CON-ARCH-014 | Generate the seed ISO using Windows-native IMAPI |
| CON-ARCH-015 | Produce structured verification evidence |
| CON-ARCH-016 | Independently verify generated artifacts |
| CON-ARCH-017 | Prevent concurrent operations in the same workspace |
| CON-ARCH-018 | No virtual machine or VHDX creation |
| CON-ARCH-019 | No modification of physical host networking |
| CON-ARCH-020 | No dependency on Ansible, WSL, standalone MSYS2 or custom Ubuntu ISO creation |

Inputs: accepted installation configuration, tools, authenticated Ubuntu trust artifacts and original ISO. Internal phases AWX-002.6 parameter collection/validation, .7 secure salted SHA-512 crypt password hash, .8 validated autoinstall user-data, .9 validated instance metadata, .10 IMAPI CIDATA ISO generation, .11 independent mount/content/hash verification and dismount, .12 cross-artifact readiness verification. Five logical layers: execution control, configuration management, artifact generation, independent verification, evidence/reporting. Fail closed; dependent phases not run on failure; protected staging, verify before promotion, invalidate stale readiness, cleanup locks and mounts. Multi-file promotion recovery remains to be designed. Plaintext passwords never written to disk, console or visible command line; hashes, seed and user-data protected. Shared release artifacts unchanged; machine-specific artifacts private. Customer runbook explains objective, architecture, prerequisites, inputs, discovery, security, one pinned execution block, expected results, troubleshooting and next activity; no internal acceptance requirements. Document function purpose, types, dependencies, logic, side effects, security, outputs, failures and traceability. Filename, schema, exact paths, hash reuse, YAML validation, IMAPI details, verification IDs and recovery remain pending CON-D02–09. No VM/VHDX creation, host network changes, Ubuntu/K3s/AWX installation, Ansible or generalized lifecycle framework. Readiness is not installation acceptance. No implementation development or execution authorized.


## 2026-12-09 — Simplified consolidated AWX-002.6–12 development

Administrator approved simplifying the remaining work to three activities: design (required inputs, configuration format, processing and expected results), development (one extensively commented PowerShell script and one customer-facing procedure), and verification (review, publication, independent verification and separately authorized execution). This supersedes the CON-D02–11 development sequence; the unaccepted 122-parameter proposal is discarded. Preserve accepted CON-D01 architecture where applicable, AWX-002.1–5 scripts, existing Seed directory and all seven internal AWX-002.6–12 identifiers. Discover reliable values, request only necessary customer inputs, use documented defaults, retain essential security, validation and safe failure handling. Defer advanced automation and lifecycle management to Ansible. Next: review one practical consolidated design. No script development or execution, VM/VHDX creation or infrastructure changes authorized by this checkpoint. Prior runtime qualifications and open rebuild requirements remain unchanged.

## 2026-12-10 — Approved client-facing installation and agreement maintenance (CLIENT-001–013)

These requirements supplement DOC-SEP-001–074 and the approved manual AWX scope. They supersede conflicting customer-facing acceptance and reference-host assumptions, not internal safety or verification gates.

| ID | Governing requirement |
|---|---|
| CLIENT-001 | Design the manual AWX installation for independent clients on supported infrastructure. |
| CLIENT-002 | Secure Headway is a reference test environment, not the client configuration baseline. |
| CLIENT-003 | Discover reliable safe values automatically; parameterize client-specific values and document acquisition. |
| CLIENT-004 | Do not hardcode Secure Headway hostnames, addresses, paths or credentials in client procedures; clearly label configurable examples. |
| CLIENT-005 | Provide standalone client instructions: objective, prerequisites, inputs, execution, expected results, corrective actions and next step. |
| CLIENT-006 | Keep research, internal acceptance, development history and sanitized test evidence outside the customer runbook. |
| CLIENT-007 | No formal customer milestone acceptance; retain explicit authorization for configuration changes, restarts and destructive operations. |
| CLIENT-008 | Report clear PASS, FAIL or REVIEW REQUIRED readiness; distinguish execution success from readiness. |
| CLIENT-009 | Identify outstanding checks and actionable corrective instructions; do not silently pass uncertainty. |
| CLIENT-010 | Identify the next installation step when required verification passes. |
| CLIENT-011 | Record test scope and untested paths internally; one successful host does not prove universal compatibility. |
| CLIENT-012 | After replacement validation and dependency review, remove superseded active installation scripts while preserving immutable Git history. |
| CLIENT-013 | Record approved agreements promptly, identify affected artifacts, reconcile, publish, independently verify and update the continuation checkpoint. GitHub is authoritative. |

Retain manual local AWX scope, pinned scripts and SHA-256 checks, non-interactive caller parameters, documentation-first delivery, and existing safety requirements. Ansible/AWS provisioning and generalized lifecycle automation remain deferred. Carry these principles into future Ansible design without authorizing its implementation. Client-facing cleanup is incremental; incomplete procedures must not be represented as supported or validated. No infrastructure changes authorized by this record.


## 2026-12-13 — Approved conditional reference workstation continuation (HW-CONT-001–006)

Administrator approved the limited reference-environment exception on 2026-12-13.

| ID | Governing requirement |
|---|---|
| HW-CONT-001 | Permit conditional continuation of manual AWX implementation on the Secure Headway reference workstation only. |
| HW-CONT-002 | Retain unresolved hardware findings in the separate hardware investigation workstream. |
| HW-CONT-003 | Do not represent conditional continuation as hardware readiness PASS or hardware certification. |
| HW-CONT-004 | Suspend infrastructure execution if significant hardware errors, unexpected shutdowns, cooling abnormalities or instability recur. |
| HW-CONT-005 | Preserve existing customer-facing hardware readiness requirements and installation scripts without weakening them. |
| HW-CONT-006 | Record the reference-environment exception in the Implementation Approach and Current State Index. |

This limited exception supersedes the requirement to obtain hardware readiness PASS before dependent work on the reference workstation only; customer gates remain unchanged. HW-H06–08 remain REVIEW REQUIRED; do not assert EventsResolved merely to bypass them. Conditional continuation does not authorize destructive operations, configuration changes or restarts without their required authorization. Manual local AWX scope remains in force; Ansible and AWS work remain deferred. No private host details or raw hardware evidence published.


## 2026-12-13 — Approved revised SSH-TRUST-001–012

001: Support first installation, existing trust and guarded recreation. 002: Explain host identity separately from password/key authentication. 003: Verify Hyper-V installation context before trust; use a VM-ID-scoped trust file, not general known_hosts. 004: Normal first use or recreated VM requires explicit authorization of presented identity, not console fingerprint copying; this is trust on first use, not independent authentication. 005: Existing scoped identity must match; unexpected changes for the same VM ID require independently verified fingerprint. 006: Replace only the scoped record after independent match and explicit authorization, preserving backup. 007: Strict checking remains enabled and pins the presented key before credentials. 008: Preserve unrelated and previous VM trust records. 009: Continue verification in the same invocation without separate customer SSH sessions. 010: Record trust outcome in local JSON. 011: Support password and personal key modes; runtime key mode pending. 012: Stop on declined trust, mismatch or failed prerequisites. Fully automated cryptographic provisioning deferred to Ansible. Missing scoped records are first-use contexts, not proof of a fresh install; preserve these files. No claim of protection against first-use impersonation.


## Approved SSH key management — 2026-12-14
SSH-KEY-R01–R12 approved: generate Ed25519 keys or select existing pairs; native file picker with keyboard fallback; default current profile .ssh; no overwrite; verify pair and private ACL; retry invalid input; retain local private path; never persist private bytes or passphrase; reuse existing pairs; native Windows OpenSSH only. Native passphrase prompts are used rather than a separate passphrase setting. Key creation requires explicit confirmation and is retained if later preparation fails. Existing ACLs are not silently modified. Password path preserved. Runtime acceptance pending.

## 2026-12-26 — Client-independent infrastructure and limited PKI automation direction

User directed that a client be able to select, deploy and recreate their own environment using common implementation code and client-specific inputs. Documentation is a required Ansible output, validated against observed state. See [ANSIBLE-CLIENT-001 / INFRA-001–015](architecture/Client-Independent-Ansible-Implementation-Design.md) and [PKI implementation approach](PKI/PKI-Implementation-Approach.md). The new PKI is independently implemented; no dependency on legacy PKI or authorization to modify it. Preserve AWX-001–009 results; AWX-010 is deferred. A separately reviewed, limited AWX readiness exercise may overlap AWX-010 before PKI configuration work; it is not AWX-010 completion or AWX-TRANSITION-001 acceptance.

Begin PKI planning with the smallest client-independent/documentation-first slice. No general Ansible/Kubernetes/AWS implementation, full reproducible-infrastructure framework, centralized lifecycle implementation (SV-D02–14), or production deployment is authorized. Retain all existing approved controls, open requirements and findings. Specific architecture/configuration, scripts, jobs, execution and new trust establishment require review and approval. See latest [Current State Index](current-state-index.md#2026-12-26--pki-workstream-and-client-independent-ansible-direction).

## 2026-12-27 — PKI planning completion and later client release direction

[PKI-001 roadmap](PKI/PKI-Implementation-Approach.md), [requirements](PKI/PKI-Requirements.md) and [approved scope and organization](PKI/PKI-Implementation-Scope.md) consolidate PKI-REQ-001–015, PKI-SCOPE-001–008 and PKI-DOC-001–014. [REL-001–009](architecture/Infrastructure-Release-and-Distribution-Design.md) requires independently executable AWX bootstrap/recovery and client release separation. PKI first; release packaging/distribution and independent client installation testing follow. PowerShell retains native Hyper-V provisioning and future AWX orchestration without duplicating logic; client inputs and generated artifacts remain private. AWX-010 deferred, scoped PKI-004 readiness only; proposed Codex read-only API evaluation requires separate approval. Existing governing controls, lifecycle deferrals and AWX-TRANSITION-001 remain. Next [PKI-002](PKI/PKI-Implementation-Approach.md#5-pki-001-planning-completion-and-continuation) detailed design/research; no infrastructure or executable modifications authorized.

## 2026-12-27 — Approved single installation implementation (CLIENT-014)

**CLIENT-014 — Single installation implementation**

> Secure Headway shall maintain a single authoritative AWX installation implementation for both internal use and customer distribution. Identified installation deficiencies shall be corrected and verified within the authoritative implementation before release packaging. Customer distribution shall reuse approved installation components without introducing separate installation logic, except where explicitly required for packaging, distribution or independent execution.

This supplements CLIENT-001–013 and REL-001–009. Apply approved AWX-CD-001A corrections to the existing authoritative installation scripts and documentation; verify the corrected development baseline in AWX-CD-001B before packaging. AWX-CD-002 may adapt dependency resolution and delivery for independent execution without duplicating installation or verification logic. Preserve the configuration governing principle, historical reference evidence, implementation approval boundaries, and separate infrastructure execution authorization. CLIENT-014 approval does not approve the individual CD-F05.1–05.5 proposals, new dependency pins, or packaging execution. See [remediation plan](AWX-Client-Distribution/Archive/Implementation-Assessment/AWX-Existing-Implementation-Remediation-Plan-R02.md), [release design](architecture/Infrastructure-Release-and-Distribution-Design.md) and [current checkpoint](current-state-index.md#2026-12-27--client-014-single-installation-implementation).

## 2026-12-29 — Approved independent documentation navigation (CLIENT-015)

**CLIENT-015 — Independent documentation navigation**

> Secure Headway installation documentation shall provide consistent, bidirectional navigation between installation roadmaps, installation activities and supporting documentation.
>
> Internal documentation links shall use relative file paths and section anchors that function independently of the Secure Headway development repository.
>
> Documentation navigation shall be verified using the locally packaged customer documentation in Visual Studio Code before customer distribution.

This supplements CLIENT-001–014 and REL-001–009. Use current Markdown heading links and preserve old explicit anchors solely for backward compatibility. Retain immutable development-source and historical references for internal provenance; do not substitute mutable paths for approved component pins. These references are not required customer navigation. Package all required documentation with its relative link structure and independently verify the actual local customer bundle without access to the internal repository in AWX-CD-002; development-source navigation checks do not constitute release qualification. See the [installation roadmap](installation/AWX-Installation-Runbook.md#21-installation-activities) and [release/distribution design](architecture/Infrastructure-Release-and-Distribution-Design.md).

## 2026-12-29 — Approved customer-focused installation documentation (CLIENT-016)

**CLIENT-016 — Customer-focused installation documentation**

> Customer-facing installation documentation shall contain only the information necessary to understand, prepare, install, configure, verify, operate and recover the distributed infrastructure.
>
> Internal engineering decisions, approval history, development milestones, repository publication procedures and release qualification records shall be maintained separately from customer-facing documentation.
>
> Customer instructions shall distinguish between prerequisites requiring administrator action and dependencies automatically managed by the installation implementation.

Apply this across all AWX customer-facing documentation incrementally as installation qualification identifies issues. CLIENT-014 and CLIENT-015 remain in effect: a single authoritative installation implementation and repository-independent documentation navigation. Retain required integrity checks, exact component identities in their authoritative source, supported requirements, safe conditional installation paths, failure handling and actual administrator authorizations; do not reproduce internal approval workflows or require the customer to obtain Secure Headway engineering approval for ordinary documented actions. Internal engineering records remain separately accessible to authorized maintainers. See [customer dependency list](architecture/AWX-External-Dependencies.md) and [internal engineering reference](architecture/AWX-External-Dependency-Engineering-Reference.md); the actual client package remains subject to the separate release qualification.


## 2026-12-30 — Approved local installation component resolution (CLIENT-017)

**CLIENT-017 — Local installation component resolution**

> The authoritative Secure Headway AWX installation shall execute its installation components from a local installation directory.
>
> Internal and customer installations shall use the same installation scripts, directory structure, documentation and verification procedures.
>
> The packaging process shall select, validate and distribute approved components without altering executable file contents or installation logic.
>
> Installation and recovery shall not require access to the internal Secure Headway development repository.

| ID | Requirement |
|---|---|
| CLIENT-017.1 | Resolve Secure Headway installation components locally. |
| CLIENT-017.2 | Support installation from a customer-selected directory and drive. |
| CLIENT-017.3 | Eliminate runtime retrieval from the internal GitHub repository, with no automatic fallback. |
| CLIENT-017.4 | Preserve SHA-256 integrity checks, syntax validation and existing security controls. |
| CLIENT-017.5 | Preserve original source provenance in engineering and release records. |
| CLIENT-017.6 | Package approved components without modifying their contents. |
| CLIENT-017.7 | Use the generated installation bundle for internal qualification and customer installation. |
| CLIENT-017.8 | Retain validated acquisition of approved external software dependencies. |
| CLIENT-017.9 | Stop installation when a required local component is missing, invalid or fails integrity verification. |

### Approved revised implementation roadmap

| Activity | Approved objective |
|---|---|
| CLIENT-017 | Establish one local installation implementation and approved revised sequencing. |
| AWX-CD-001A.9 | Correct and verify authoritative local component resolution; retain approved installation behavior. |
| AWX-CD-002 | Develop the reusable packaging script and authenticate the AWX-only qualification bundle; validate component closure and local documentation. |
| AWX-CD-001B | Resume isolated installation and recovery qualification using the generated AWX-only bundle and actual observed evidence. |
| Customer release qualification | Independently qualify installation/recovery and authorized delivery with internal development repository unavailable. Combined AWX/PKI commercial release remains subject to PKI-010 and all existing release gates. |

The user expressly approved CLIENT-017, CLIENT-017.1–017.9, revised roadmap and early creation of the AWX-only qualification bundle on 2026-12-30. This supersedes only the earlier direction to keep internal GitHub runtime retrieval through AWX-CD-001B and to defer all packaging until after PKI. CLIENT-014 (single authoritative implementation), CLIENT-015 (independent navigation), CLIENT-016 (customer-focused documents), REL-001–009 and the configuration/defaults principle remain in force. REL-004 development source retrieval is a build-time concern; the authoritative AWX runtime uses the same local component structure in every environment. No change to approved external pins, actual capacity constraints, underlying AWX installation behavior, previous reference results, PKI scope or combined-release acceptance is authorized. Retain applicable current host verification; qualify changes to retrieval and actual execution separately. Do not treat earlier outer execution markers as renewed readiness or omit unobserved prerequisites. Protect existing reference AWX/PKI VMs. See [release design](architecture/Infrastructure-Release-and-Distribution-Design.md), [A.9 review](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.9-Local-Component-Resolution-Review-R01.md) and [current checkpoint](current-state-index.md#2026-12-30--client-017-local-installation-component-resolution).


## 2026-12-30 — Approved automated installation integrity verification (CLIENT-017.10)

**CLIENT-017.10 — Automated installation integrity verification**

> The AWX installation implementation shall automatically authenticate and verify installation components using trusted source or release metadata. Routine installation shall not require customers to manually enter cryptographic checksums. Verification failures shall prevent execution.

Approved for implementation, publication and independent verification. The direct repository qualification uses the explicitly trusted and updated authoritative origin/main checkout, exact Git object bytes and existing SHA-256 component validation. The extracted bundle must instead authenticate its manifest against an independently provisioned publisher certificate, with no fallback to repository access or hashes supplied by the bundle itself. Neither approach changes the single authoritative component implementation. Real release signing, certificate provisioning and native isolated package qualification remain release gates. See [implementation record](AWX-Client-Distribution/Archive/Remediation/AWX-Automated-Integrity-Implementation-R01.md) and [release design](architecture/Infrastructure-Release-and-Distribution-Design.md).


## 2026-12-30 — Approved automatic installation source authentication (CLIENT-017.11)

**CLIENT-017.11 — Automatic installation source authentication**

> The authoritative AWX installation launcher shall automatically discover its installation root, authenticate the current installation manifest against trusted source or signed release metadata, and verify the required components before each activity execution. Routine installation shall not depend on previously initialized PowerShell sessions or manually maintained cryptographic values.

Approved for implementation, publication and independent verification. CLIENT-017.10 remains in effect; this supersedes its session-scoped initialization mechanism, not its integrity or independent trust requirement. A trusted repository update or independently authenticated distribution entrypoint establishes initial source trust. The launcher performs fresh local source and exact-byte component verification at every invocation, without user-provided manifest digests, saved session variables or runtime repository access. Native qualification and real signed release delivery/entrypoint authentication remain separate gates. See [implementation record](AWX-Client-Distribution/Archive/Remediation/AWX-Automatic-Source-Authentication-Implementation-R01.md).

## 2026-12-31 — Approved active documentation and engineering records separation (CLIENT-021)

**CLIENT-021 (approved):** Secure Headway shall maintain a clear separation between active operational procedures, approved requirements, current qualification evidence and historical engineering records. Superseded documents, implementation records, inventories and verification reports shall be archived when no longer required for active execution. Historical records shall remain traceable without complicating installation, packaging or distribution procedures.

Approved implementation: organize AWX distribution into [Client Package Creation](AWX-Client-Distribution/Client-Package-Creation/AWX-Client-Package-Creation-Runbook.md), [Requirements and Design](AWX-Client-Distribution/Requirements-and-Design/README.md), [Qualification](AWX-Client-Distribution/Qualification/README.md) and [Archive](AWX-Client-Distribution/Archive/README.md). Preserve original approval and qualification evidence, unchanged installation components, exact R20 payload, security controls and separate infrastructure execution authorization. Relocate historical tests without retroactively changing their revision-specific logic. Archived procedures are not current execution instructions; use the matching historical source revision when reproducing them. No new release, infrastructure execution, native signing or recovery qualification authorized by this documentation change.
