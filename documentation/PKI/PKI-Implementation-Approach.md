# Secure Headway PKI implementation approach

2026-12-27 | Revision R02 | PKI-001 planning direction approved; PKI-002 design/research next. Infrastructure implementation not authorized.

## 1. Purpose and current state

Implement `ubuntu-pki-02` as an independently reproducible development PKI and the first practical reference for [client-independent Ansible infrastructure and automated documentation](../architecture/Client-Independent-Ansible-Implementation-Design.md). A client must be able to select their own supported environment and recreate authorized targets without changing shared implementation code. Every implementation activity must verify observed state and produce validated, client-specific documentation.

- AWX-001 through AWX-009 reference execution is complete; AWX 24.6.1 is operational with temporary self-signed NGINX HTTPS according to the [AWX-009 checkpoint](../current-state-index.md#2026-12-26--awx-009-r01-reference-restart-and-persistence-pass). AWX-010 is deferred in favor of PKI, not completed or abandoned.
- PKI was previously built before the present repository documentation. A standalone prior PKI implementation record is not available for this work. The operator reported it is no longer available; whether that refers to the previous documentation or the VM itself has not been confirmed. Do not assume existing CA state, current trust, recovery material or runtime availability. Preserve `ubuntu-pki-01` and any existing keys/trust if present; it is not an installation prerequisite, nor an authorized mutation/rebuild target.
- Reference names and addresses historically recorded are examples only, not client defaults. New VM identity, network, CPU/RAM/disk, CA/DNS names, trust and release inputs require their own review.

## 2. Scope and governing architecture

Approved detailed planning records: [PKI-REQ-001–015 and PKI-V01–16](PKI-Requirements.md), [PKI-SCOPE-001–008 and PKI-DOC-001–014](PKI-Implementation-Scope.md), [REL-001–009](../architecture/Infrastructure-Release-and-Distribution-Design.md). The exact approved revised PKI-SCOPE-001 retains PowerShell as native Hyper-V provisioning technology, independently executable and suitable for future AWX orchestration without duplicating logic. The exact approved REL-009 requires independent AWX bootstrap/recovery without preexisting AWX/Ansible/PKI or access to the internal development repository.

Retain the approved development-only and protected-infrastructure boundaries of [ARCH-ENV-001](../architecture/SecureHeadway-Infrastructure-Architecture.md), the [existing target architecture](../architecture/Ansible-Target-Infrastructure-Architecture.md) and the [documentation framework](../framework/Documentation-Framework-Design.md). The earlier direction is persistent PKI outside Kubernetes, separate manual/offline root and online issuing intermediate, Smallstep CA and CoreDNS candidates, internal trust, renewal, revocation, backup/recovery and later Kubernetes/cert-manager integration. Software, hierarchy identity, validity, revocation enforcement, DNS zone, network placement details, security policy and exact versions are pending detailed approval. Do not reuse or replace an existing root without evidence and approval; if legacy state cannot be established, propose an independently named, isolated development trust hierarchy.

Preferred implementation evaluation: independently provision the Ubuntu VM using reviewed Hyper-V/NoCloud techniques, then evaluate limited AWX-managed Ansible configuration and verification of PKI/DNS. No AWX dependency for CA root operations, native certificate renewal or independent recovery. Before depending on AWX, separately review the minimal prerequisites (SCM revision, execution environment, scoped inventory/credentials, isolated test job, strict SSH/target identity, read-only connectivity). This overlaps AWX-010 but does not complete it or authorize general Ansible transition. Maintain a manual fallback. Do not copy CA private keys into AWX, Kubernetes or GitHub.

Use separate development and future AWS production trust models; compare cloud CA, DNS, key custody, networking and certificate management without provisioning AWS. Future production architecture is a separate decision. The first intended consumer is AWX HTTPS: preserve the current working certificate and NGINX configuration, approve stable DNS/IP SANs and trust distribution, test certificate issuance/renewal, validate and roll back if needed, and remove the obsolete temporary trust only after successful replacement. Later target-only Kubernetes integration requires separate authorization; protect the reference cluster, database, OPNsense and existing network-wide resolver configuration.

Out of scope during PKI: changes to legacy PKI, AWX reinstall, routine destructive PKI rebuild, general Kubernetes automation or AWS deployment, full software lifecycle framework, centralized inventory platform, production HA, graphical Infrastructure Manager and full release packaging/distribution. PKI shall be release-compatible; release packaging/distribution and independent client testing explicitly follow PKI-010 as separately approved workstreams.

## 3. Documentation and implementation pattern

Apply INFRA-001–015, applicable CLIENT-001–013 and DOC-RUNBOOK-001 principles prospectively. Use [ansible/](../../ansible/README.md) for common code and automation-specific documentation, and prospective `provisioning/hyperv/` for reusable independent PowerShell; place PKI-specific authored architecture, installation guide(s), and sanitized verification/recovery records in this directory as needed. Generate actual client configuration and documentation in authorized private workspaces. See [approved organization and artifact contract](PKI-Implementation-Scope.md). Keep existing AWX installation/history/verification paths unchanged.

Each approved activity: validate inputs/identity and dependencies; execute reviewed procedure; verify actual state and service behavior; generate client-specific documentation from structured allowlisted observations; validate documents, tests, reference revisions and privacy; retain local private evidence; independently verify any authorized sanitized publication. No milestone completion without valid documentation and verification. Shared GitHub code/templates and sanitized reference evidence are distinct from client configuration, secrets and generated client deliverables. Preserve root/issuer identities and state during configuration/recovery; never silently create new identities when restoring a CA.

## 4. Incremental roadmap

| ID | Scope | Required outcome |
|---|---|---|
| PKI-001 | Requirements and implementation planning | Approved PKI-001.1–001.4 design and PKI-001.5 reconciled publication; target independence and implementation plan |
| PKI-002 | Detailed PKI architecture and software research | Approve CA/trust/lifecycle, internal DNS, key custody, protected state/recovery policy, exact software selection and minimal configuration/documentation and component dependency contracts |
| PKI-003 | Ubuntu VM provisioning | Approved new target; reusable reviewed independent PowerShell/NoCloud; verified host/guest identity and baseline evidence |
| PKI-004 | AWX and Ansible readiness | Reviewed scoped execution environment, SCM, localhost smoke test and target identity/connectivity; prove private artifact delivery; proposed separate read-only Codex-to-AWX API evaluation only after approval; no general transition |
| PKI-005 | Internal DNS implementation | Approved DNS configuration, isolated name-resolution tests and automatically generated verified documentation; no unapproved network-wide resolver changes |
| PKI-006 | Certificate authority implementation | Authorized offline root ceremony and online issuing CA, verified trust chain/key protection, issuing service and generated verified documentation |
| PKI-007 | Certificate lifecycle and recovery | Verify issuance, renewal, actual revocation behavior, restart, backup/restore and key/state preservation using appropriate approved test scope |
| PKI-008 | AWX HTTPS integration | Replace temporary certificate by approved rollback-capable procedure; verify client trust, API/login and renewal |
| PKI-009 | Kubernetes integration readiness | Reviewed private certificate integration design and separately authorized target-only testing. No general Kubernetes automation or reference changes; record untested paths and separately review any deferred runtime validation before PKI-010. |
| PKI-010 | Final PKI verification | Verified functional implementation, runbook, client-independent input/negative/convergence tests, generated documentation and recovery evidence; disclose untested paths; review readiness to package |

The roadmap is incremental and may be resequenced only after prerequisite review. No empty guides or executable stubs are published as validated implementation. Each change requires operator approval; runtime PASS requires actual verification, not design approval.

## 5. PKI-001 planning completion and continuation

| Subactivity | Outcome |
|---|---|
| PKI-001.1 | Approved client-independent requirements: PKI-REQ-001–015, PKI-V01–16, including read-only Verify mode |
| PKI-001.2 | Approved AWX/Ansible scope: PKI-SCOPE-001–008, including exact revised PKI-SCOPE-001 |
| PKI-001.3 | Approved repository/documentation organization: PKI-DOC-001–014, REL-001–009 and independent release/client testing direction |
| PKI-001.4 | Milestone sequence finalized for publication at operator direction, 2026-12-27 |
| PKI-001.5 | Reconcile and publish planning documentation; independent exact-content readback required |

After PKI-010: [release packaging and distribution](../architecture/Infrastructure-Release-and-Distribution-Design.md), then independent client installation testing with AWX bootstrap and PKI from the authenticated client release, different client-like inputs, no internal source repository access, no source edits and verified lifecycle/recovery/documentation. No broad Kubernetes automation prerequisite for packaging; do not imply untested integration passed. These phases are planned and require separate approval before implementation.

**Next activity: PKI-002 — Detailed PKI architecture and software research.** Establish the detailed CA hierarchy/trust identity, DNS design, certificate policies, key custody/recovery, client input and evidence/documentation contracts, component resolution and exact software version/provenance; present decisions for review before provisioning. No VM, services, AWX job, certificate, key or implementation scripts changed by this planning publication. AWX-010 remains deferred; general Ansible transition, full lifecycle framework and AWS/production implementation remain outside scope. Follow [Current State Index](../current-state-index.md#2026-12-27--pki-001-planning-completion-and-continuation).
