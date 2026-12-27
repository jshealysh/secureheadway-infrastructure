# Client-independent Ansible implementation design

Decision ID: ANSIBLE-CLIENT-001 | Revision R01 | 2026-12-26 | Governing direction approved; detailed design and implementation pending.

## 1. Objective and authority

Develop a reusable infrastructure implementation, not automation that is tied to Secure Headway's own lab. An authorized client must be able to select and validate their own environment, deploy supported targets from approved versions and configuration, repeat the deployment, recreate authorized disposable targets, recover persistent services, verify the resulting state and obtain documentation of their own environment. Secure Headway is the reference and validation environment, never the client's default configuration.

Use the same Ansible playbooks, roles and verification logic across supported environments. Separate client-specific inputs, managed credentials, provider-specific operations and observed state. Prefer safe discovery over redundant entry; never infer authorization from discovery. Documentation is a required output of every implementation activity, not an after-the-fact report.

This record extends [ARCH-ENV-001 and ARCH-AWX-001](SecureHeadway-Infrastructure-Architecture.md), [CLIENT-001–013](../SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-10--approved-client-facing-installation-and-agreement-maintenance-client-001013), [DOC-RUNBOOK-001 and DOC-FRAMEWORK-001](../framework/Documentation-Framework-Design.md), and [SW-VERSION-001–014](Software-Version-Lifecycle-Design.md). It does not replace them or close deferred milestones. Earlier proposed INFRA-CONFIG-001–010 and SV-D02–14 remain deferred as standalone frameworks. Apply only the increment of this design needed for the approved [PKI reference workstream](../PKI/PKI-Implementation-Approach.md). The broader Ansible transition, AWS provisioning and production deployment are not authorized.

## 2. Requirements

The INFRA-001–015 identifiers below record the implementation direction authorized for documentation. Detailed contracts, applicability, tests and execution authorization are established incrementally; none is marked implemented by this design record.

| ID | Governing requirement | Expected validation |
|---|---|---|
| INFRA-001 | Client-independent implementation code; reusable roles and playbooks | Same reviewed code works with different approved configuration inputs without source edits |
| INFRA-002 | Separate environment configuration from implementation and secrets | Inventory, parameters and credentials are scoped to the selected client/environment; no reference values embedded as client defaults |
| INFRA-003 | Discover safe reliable values automatically and identify configured/approved values | Discovered values are identified and validated; ambiguity, unavailable evidence or conflicts stop for review |
| INFRA-004 | Validate target identity, configuration, dependencies and prerequisites before changes | Positive and negative tests reject wrong targets, missing inputs, unauthorized operations and conflicts |
| INFRA-005 | Repeatable deployment from approved configuration, release identities and procedure revision | Clean deployment on a supported authorized target matches expected state |
| INFRA-006 | Idempotent configuration management | Repeat an approved configuration job; verify convergence and no unintended service, key or data changes |
| INFRA-007 | Dependency-aware execution | Verify prerequisites and milestone results; stop dependent activities on failure |
| INFRA-008 | Independent infrastructure verification | Read back observed state and test actual behavior, not merely installer exit status |
| INFRA-009 | Automated documentation generation as a first-class output | Generate client-specific Markdown, structured evidence and relevant diagrams from verified observations |
| INFRA-010 | Documentation validation against observed infrastructure | Validate actual versus documented values, identity, scope, links, status and source revision; missing/inconsistent documentation blocks acceptance |
| INFRA-011 | Secure credential and secret management | Use scoped protected credentials; prevent disclosure in repository, generated files or logs |
| INFRA-012 | Authorized recreation and recovery | Distinguish deployment, configure, recreation and recovery; verify restored or recreated state |
| INFRA-013 | Software/configuration traceability | Capture approved versions, immutable source references, checksums where applicable, observed versions and verification scope |
| INFRA-014 | Infrastructure provider portability | Separate role intent from Hyper-V/local dependencies and document future AWS-specific differences |
| INFRA-015 | Protect persistent infrastructure state | Prove identity, backup/recovery prerequisites, protected-asset exclusions and explicit authorization before any destructive operation |

## 3. Configuration and isolation contract

- Select a client, environment, intended target(s) and supported provider explicitly. Use a verified inventory and environment-specific configuration, with required inputs and validation documented. No fallback to a different client or Secure Headway reference inventory.
- Parameterize addresses, names, DNS zones, VM resources, storage locations, accounts, CA identities, and software release selections as applicable. Document safe read-only discovery, user-provided values, authorized values and actual observed values separately. Use separate credentials, inventory/job limits and state/evidence destinations for each environment.
- Keep secrets in a protected credential store or operational environment; never put passwords, CA private keys, enrollment tokens, private inventory/evidence or credentials into GitHub. Do not create a shared default credential. Validate target identity independently before mutation or destructive actions.
- AWX orchestrates reviewed Git-backed roles and playbooks in an approved execution environment; its job output alone is not acceptance evidence. Use a scoped controller configuration/test job before relying on AWX. Essential services and recovery must not depend on AWX availability.
- Separate local Hyper-V provisioning adapters from guest/service configuration. Assess AWS provider, IAM, network, DNS, CA and storage deltas later; do not assert portability or support that has not been tested.

## 4. Execution modes and persistent state

| Mode | Purpose | Boundary |
|---|---|---|
| Deploy | Create an independently configured target | Validate absence/collisions and approved inputs; CA initialization requires explicit authorization |
| Configure | Converge an existing authorized target | Preserve identity, data and keys; reject unexpected changes |
| Recreate | Rebuild a specifically authorized disposable target or service host | Verify exact target and protected exclusions, preserve failure evidence, require explicit destructive authorization |
| Recover | Restore persistent identity, data and approved service state | Verify backups, recovery prerequisites and restored state; do not silently regenerate keys or databases |

PKI, AWX, external databases, the Hyper-V host and the reference Kubernetes environment are protected. Recreating a PKI VM is **not** permission to create a new CA identity or erase existing CA state. Recovery requires an independently executable procedure and appropriate protected key/certificate, CA configuration, issuance/revocation state and backup material. An offline root remains manual and separate. Intentional new trust hierarchies, rotation, revocation, deletion and migrations are reviewed changes. Only specifically authorized disposable targets can be routinely recreated; existing approved cumulative Kubernetes rebuild and confirmation gates remain in force.

## 5. Documentation as an executable deliverable

Architecture/requirements, approved configuration and acceptance criteria are reviewed inputs. The same implementation workflow runs verification and generates documentation as required outputs; it must not infer architecture approval or rewrite historical records.

```mermaid
flowchart TD
  A[Approved design and client configuration] --> P[Preflight and identity validation]
  P --> X[Authorized implementation]
  X --> O[Collect observed state]
  O --> V[Independent verification]
  V --> D[Generate client-specific documentation]
  D --> C[Validate against observed state and disclosure rules]
  C --> E[Sanitized release evidence and verified publication]
  P -. failure .-> F[Stop, retain protected evidence, review]
  V -. failure .-> F
  C -. failure .-> F
```

- Collect structured, allowlisted observations at the actual target: versions, service state, configured resource identities, public certificate metadata, dependencies, tests and relevant topology. Record procedure/job IDs, target scope (private where appropriate), timestamps, approved source revision and effective version references. Do not equate successful execution with functional or configuration verification.
- Generate client-specific Markdown and relevant diagrams from the verified observations; use shared templates and per-environment output destinations. Record expected/observed values, differences, checks, PASS/FAIL/REVIEW REQUIRED, next action and limitations. Preserve actual evidence, including failed attempts, in protected storage with controlled retention; do not invent PASS evidence.
- Validate data completeness, semantic agreement of documentation with observations, required check results, links and source/procedure revisions. Failure of infrastructure verification, documentation generation, validation, secret screening or required publication blocks completion. Check mode and fixture output are not deployment proof.
- Keep private client documentation and raw evidence in the client's authorized location; GitHub holds shared code/templates, reviewed procedures and sanitized reference evidence only. Generate an allowlisted publication bundle, inspect for unintended disclosures, and publish only to the approved destination using a separate scoped publication mechanism. Verify exact published content independently. Do not give managed nodes Git write credentials or publish CA secrets, private client configuration, sensitive identifiers or raw logs automatically.
- Customers follow self-contained tasks with clear prerequisites, actions, verification and corrective guidance; no internal formal acceptance paperwork is imposed on them (CLIENT-005–010). Retain technical authorization and stop gates. Internal reference milestone acceptance, immutable evidence and independent publication verification remain mandatory.

## 6. Incremental validation and repository organization

The first reference is PKI. Introduce only the needed input contract, playbook/role, observations, documentation template, validation and evidence mechanism in each approved milestone. Verify repeat execution for non-destructive configuration, negative target/input cases, fixture-based documentation failure and sensitive-output rejection, recovery in an approved isolated scope, and a deliberately different client configuration. A fixture or alternate inventory simulation tests parameterization; actual alternate-target deployment is separately authorized and required before claiming portability to that environment. A single successful reference installation does not prove universal client compatibility. Full lifecycle registry, automated disposable validation framework, general provider orchestration, commercialization distribution and broader Ansible transition remain separate future work.

| Location | Purpose |
|---|---|
| [ansible/](../../ansible/README.md) | Reusable executable roles, playbooks, automation-specific instructions, future templates/verification/schema artifacts |
| [documentation/architecture/](.) | Shared infrastructure and governing design |
| [documentation/framework/](../framework/Documentation-Framework-Design.md) | Cross-component documentation design |
| [documentation/PKI/](../PKI/PKI-Implementation-Approach.md) | PKI-specific architecture, runbook, guides and sanitized reference evidence, created incrementally |
| Existing AWX installation and verification paths | Retained without relocation or reinterpretation |

Generated client-specific documentation/evidence is stored in the client's approved output location, not committed to the shared public repository. This organization applies prospectively; no AWX relocation or broad repository restructuring is authorized.

Next: establish the PKI requirements and the smallest client-independent/documentation-first implementation slice before approving executable work. No infrastructure, scripts, controller jobs or runtime validation were performed by recording this decision.

## 2026-12-27 — Approved PKI increment and release compatibility

The [PKI planning records](../PKI/PKI-Implementation-Approach.md) consolidate approved PKI-REQ-001–015, PKI-SCOPE-001–008 and PKI-DOC-001–014. Apply the independent read-only **Verify** execution mode in addition to Deploy, Configure, Recreate and Recover; generation/regeneration of client documentation is not a managed service mutation. One authoritative private client configuration yields PowerShell parameters and Ansible inventory; approved `provisioning/hyperv/` contains reusable native PowerShell code for independent execution and future AWX orchestration without duplicate logic. Durable client artifacts reside in authorized persistent client storage, not temporary AWX workspace. Applicable interfaces are release-compatible, with [REL-001–009 and independent AWX bootstrap](Infrastructure-Release-and-Distribution-Design.md); distinguish shared development, curated client distribution and client execution. Implement PKI reference first, then release packaging/distribution and independent client installation testing, each separately authorized. No prior AWX artifacts relocated, no full lifecycle/documentation framework acceptance, no general transition or infrastructure modification.
