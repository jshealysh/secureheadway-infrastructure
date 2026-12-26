# Secure Headway PKI implementation approach

2026-12-26 | Revision R01 | Active planning workstream; implementation not authorized.

## 1. Purpose and current state

Implement `ubuntu-pki-02` as an independently reproducible development PKI and the first practical reference for [client-independent Ansible infrastructure and automated documentation](../architecture/Client-Independent-Ansible-Implementation-Design.md). A client must be able to select their own supported environment and recreate authorized targets without changing shared implementation code. Every implementation activity must verify observed state and produce validated, client-specific documentation.

- AWX-001 through AWX-009 reference execution is complete; AWX 24.6.1 is operational with temporary self-signed NGINX HTTPS according to the [AWX-009 checkpoint](../current-state-index.md#2026-12-26--awx-009-r01-reference-restart-and-persistence-pass). AWX-010 is deferred in favor of PKI, not completed or abandoned.
- PKI was previously built before the present repository documentation. A standalone prior PKI implementation record is not available for this work. The operator reported it is no longer available; whether that refers to the previous documentation or the VM itself has not been confirmed. Do not assume existing CA state, current trust, recovery material or runtime availability. Preserve `ubuntu-pki-01` and any existing keys/trust if present; it is not an installation prerequisite, nor an authorized mutation/rebuild target.
- Reference names and addresses historically recorded are examples only, not client defaults. New VM identity, network, CPU/RAM/disk, CA/DNS names, trust and release inputs require their own review.

## 2. Scope and governing architecture

Retain the approved development-only and protected-infrastructure boundaries of [ARCH-ENV-001](../architecture/SecureHeadway-Infrastructure-Architecture.md), the [existing target architecture](../architecture/Ansible-Target-Infrastructure-Architecture.md) and the [documentation framework](../framework/Documentation-Framework-Design.md). The earlier direction is persistent PKI outside Kubernetes, separate manual/offline root and online issuing intermediate, Smallstep CA and CoreDNS candidates, internal trust, renewal, revocation, backup/recovery and later Kubernetes/cert-manager integration. Software, hierarchy identity, validity, revocation enforcement, DNS zone, network placement details, security policy and exact versions are pending detailed approval. Do not reuse or replace an existing root without evidence and approval; if legacy state cannot be established, propose an independently named, isolated development trust hierarchy.

Preferred implementation evaluation: independently provision the Ubuntu VM using reviewed Hyper-V/NoCloud techniques, then evaluate limited AWX-managed Ansible configuration and verification of PKI/DNS. No AWX dependency for CA root operations, native certificate renewal or independent recovery. Before depending on AWX, separately review the minimal prerequisites (SCM revision, execution environment, scoped inventory/credentials, isolated test job, strict SSH/target identity, read-only connectivity). This overlaps AWX-010 but does not complete it or authorize general Ansible transition. Maintain a manual fallback. Do not copy CA private keys into AWX, Kubernetes or GitHub.

Use separate development and future AWS production trust models; compare cloud CA, DNS, key custody, networking and certificate management without provisioning AWS. Future production architecture is a separate decision. The first intended consumer is AWX HTTPS: preserve the current working certificate and NGINX configuration, approve stable DNS/IP SANs and trust distribution, test certificate issuance/renewal, validate and roll back if needed, and remove the obsolete temporary trust only after successful replacement. Later target-only Kubernetes integration requires separate authorization; protect the reference cluster, database, OPNsense and existing network-wide resolver configuration.

Out of scope: changes to legacy PKI, AWX reinstall, routine destructive PKI rebuild, general Kubernetes automation or AWS deployment, full software lifecycle framework, centralized inventory platform, production HA or premature commercialization packaging.

## 3. Documentation and implementation pattern

Apply INFRA-001–015, applicable CLIENT-001–013 and DOC-RUNBOOK-001 principles prospectively. Use [ansible/](../../ansible/README.md) for common code and automation-specific documentation; place PKI-specific authored architecture, configuration baseline, installation guide(s), verification and recovery documents in this directory as needed. Keep existing AWX installation/history/verification paths unchanged.

Each approved activity: validate inputs/identity and dependencies; execute reviewed procedure; verify actual state and service behavior; generate client-specific documentation from structured allowlisted observations; validate documents, tests, reference revisions and privacy; retain local private evidence; independently verify any authorized sanitized publication. No milestone completion without valid documentation and verification. Shared GitHub code/templates and sanitized reference evidence are distinct from client configuration, secrets and generated client deliverables. Preserve root/issuer identities and state during configuration/recovery; never silently create new identities when restoring a CA.

## 4. Incremental roadmap

| ID | Scope | Required outcome |
|---|---|---|
| PKI-001 | Requirements, scope and existing documentation assessment | Approved governing direction, target independence and implementation plan; establish constraints without relying on prior PKI |
| PKI-002 | Detailed PKI design and research | Reviewed CA/trust/lifecycle, DNS, protected state/recovery policy, software/version and minimal configuration/documentation contract |
| PKI-003 | Ubuntu VM preparation and installation | Approved new target and independently verified host/guest baseline |
| PKI-004 | Limited AWX/Ansible readiness evaluation | Reviewed scoped test job and read-only target verification or approved manual alternative; no general transition |
| PKI-005 | Internal DNS implementation | Isolated name-resolution tests and generated verified documentation; no unapproved network-wide resolver changes |
| PKI-006 | Root and online issuing CA | Authorized root ceremony, verified chain, issuing service, protection and generated verified documentation |
| PKI-007 | Certificate lifecycle and recovery | Verify issuance, renewal, actual revocation behavior, restart, backup/restore and key/state preservation using appropriate approved test scope |
| PKI-008 | AWX HTTPS integration | Replace temporary certificate by approved rollback-capable procedure; verify client trust, API/login and renewal |
| PKI-009 | Target-only Kubernetes integration design/test | Approve and validate private certificate client integration without changing reference infrastructure |
| PKI-010 | Reference verification and handover | Verified runbook, client-independent input/negative/convergence tests, documentation and recovery evidence; disclose untested paths |

The roadmap is incremental and may be resequenced only after prerequisite review. No empty guides or executable stubs are published as validated implementation. Each change requires operator approval; runtime PASS requires actual verification, not design approval.

## 5. Current continuation

PKI-001 planning: governing direction recorded; detailed requirements, target inputs, CA/software selections and all implementation tests pending. Next: PKI-001.1 establish client-independent PKI requirements, including what clients configure, what is safely discovered, what state must be preserved, and required verification/documentation. Confirm whether legacy VM is available only if relevant; no legacy-system change or dependency. Then review PKI-001.2 AWX/Ansible scope, PKI-001.3 documentation/repository contract and PKI-001.4 milestone sequence before PKI-001.5 documentation reconciliation. Proceed one activity at a time. No infrastructure changes, script execution or general Ansible transition authorized by this document.
