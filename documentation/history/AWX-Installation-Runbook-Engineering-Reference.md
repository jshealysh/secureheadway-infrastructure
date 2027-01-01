# AWX Installation Runbook — Engineering Reference

**Historical engineering record — not installation instructions.** This record preserves the internal development context and superseded wording removed from the customer-facing [AWX Installation Runbook](../installation/AWX-Installation-Runbook.md) on 2026-12-29 under CLIENT-016. It does not establish native runtime qualification, release readiness, or permission to use superseded procedures.

## Source and lineage

- [Exact complete pre-cleanup runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/fc138f4cad3229d7d40d8aef90d39f4e9c48eabe/documentation/installation/AWX-Installation-Runbook.md) — commit `fc138f4cad3229d7d40d8aef90d39f4e9c48eabe`, blob `817783d2753bc36b042a98b66f1ab9686b6c7650`.
- [Existing implementation history](AWX-Implementation-History.md) and [documentation migration register](AWX-Documentation-Migration-Register.md).
- [Evidence lineage correction](../AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) — corrected current revision baseline, exact 32 AWX-003V PASS IDs; native qualification pending.
- [External dependency engineering reference](../architecture/AWX-External-Dependency-Engineering-Reference.md) — internal dependency analysis and decisions.
- [Clean rebuild verification](../../verification/AWX-Clean-Rebuild-Verification.md) and [validation register](../../verification/Clean-Rebuild-Validation-Register.md) — retained verification and qualification records.
- [Retired hardware verification](AWX-Hardware-Verification.md) — relocated from installation; active procedures are in the Host Preparation Guide.

## Documentation reconciliation

The active runbook retains the operational instructions, step identifiers, matching revisions, evidence lineage requirements, prerequisite and verification gates, independent recovery requirements, target protection, and required administrator confirmation. Superseded reference VM results, A-series approval history, packaging status, historical links, and authoring requirements belong here or in the existing engineering records. Git acquisition instructions are reconciled with the existing conditional procedures; AWX-007 R06, AWX-008 R08 and AWX-011/012 R02 are the current referenced procedures. No new capacity, dependency or runtime qualification requirement is introduced; the existing AWX-006 database capacity gate is made explicit. No script, playbook, security control, or evidence revision is changed.

## Removed or replaced source excerpts

These verbatim excerpts are preserved with original line numbers for traceability. They include obsolete instructions and previously recorded PASS claims that must not be relied on for a new installation. The pinned complete original above preserves all surrounding context.

### Original lines 3–12

````markdown
> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Prior A.4 partial-installation evidence requires its matching archived guides; never mix revision sets. Do not run candidate procedures on existing reference or PKI VMs. [Archived A.4/A.5 installation runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/03096c3686e37d97d9f6465f76b5f7048a11aeda/documentation/installation/AWX-Installation-Runbook.md).

> **AWX-CD-001A.5:** [AWX-010 R01 manual smoke job verification](../installation/AWX-Smoke-Job-Verification-Guide.md) is approved for the authoritative installation; actual controller execution and clean qualification remain pending. No installer or playbook revision changed.

> **AWX-CD-001A.6:** [Recovery R02 candidate](../operations/AWX-Recovery-Runbook.md#candidate-execution-procedure) integrates native backup/export/import with an explicit receipt-bound application restore path. Static verification PASS; no actual backup, restore, native Windows parsing or isolated qualification performed. Ordinary restart verification is not disaster recovery.

> **AWX-CD-001A.7:** [Final verification and closure R02](../installation/AWX-Final-Verification-and-Closure-Guide.md) supersedes the A.7 R01 controller with corrected A.8.1 evidence lineage. Native PowerShell and isolated runtime qualification pending.

````

### Original line 21

````markdown
Upon completion, the administrator will have a fully operational AWX environment ready to support future infrastructure automation.
````

### Original line 68

````markdown
This runbook focuses on establishing a local AWX environment for development and testing.
````

### Original lines 74–84

````markdown
The following documents provide additional information about the architecture, configuration and implementation approach.

| Document                                                                                                    | Description                                                      |
| ----------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| [Secure Headway Infrastructure Architecture](../architecture/SecureHeadway-Infrastructure-Architecture.md)  | Overall infrastructure architecture and component relationships. |
| [AWX Architecture](../architecture/AWX-Architecture.md)                                                     | Detailed AWX architecture, networking and storage.               |
| [AWX Configuration Baseline](../configuration/AWX-Configuration-Baseline.md)                                | Reference environment configuration.                             |
| [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md)                          | Implementation strategy and governing requirements.              |
| [Ansible Target Infrastructure Architecture](../architecture/Ansible-Target-Infrastructure-Architecture.md) | Infrastructure intended for future Ansible automation.           |

The configuration baseline provides a reference for planning. Installation parameters will be determined by the administrator's environment.
````

### Original line 92

````markdown
| Database VHDX | Existing default and range unchanged | Existing database selection, storage verification and AWX-006 100 GiB minimum/80 GiB PV gate unchanged; a smaller configured disk may stop at AWX-006 |
````

### Original line 94

````markdown
Host name, network/switch, storage paths, login settings and other site-specific inputs are customer-selected or discovered rather than inferred from the reference installation. Recommended RAM and OS disk values are not mandatory minimums.
````

### Original line 104

````markdown
Start with AWX-001 and follow the applicable activities in order. Each activity and its supporting guide provides links back to this roadmap and to the next applicable activity. Follow the required verification gates before continuing. AWX-003V opens the current VM verification procedure; independent backup/restore is separate from AWX-009 restart verification.
````

### Original line 106

````markdown
Documentation navigation uses relative Markdown links and heading destinations; preserve the folder structure when using a local copy. In Visual Studio Code, open this runbook in Markdown preview and follow the links. Historical archived documents and immutable development-source references are retained for Secure Headway development provenance; they are not the customer documentation navigation path. Release-only component retrieval and local packaged documentation qualification remain AWX-CD-002 tasks.
````

### Original line 222

````markdown
These values will be used during the subsequent installation activities. No virtual machine is created during this planning activity.
````

### Original line 243

````markdown
| [AWX Architecture](../architecture/AWX-Architecture.md)                                              | Detailed AWX architecture and infrastructure requirements.               |
````

### Original line 244

````markdown
| [AWX Configuration Baseline](../configuration/AWX-Configuration-Baseline.md)                         | Reference virtual machine configuration.                                 |
````

### Original line 305

````markdown
AWX-002.6–12 is performed as a single consolidated procedure. Carry the same administrator-trusted Git path reported READY by AWX-002.2.3.2 through AWX-002.4, AWX-002.5 and AWX-002.6–12. The host preparation guide includes the conditional Hyper-V and external-switch paths; the Ubuntu preparation guide includes the conditional authenticated Git installation/upgrade path. These new-host paths are not yet Windows-qualified.
````

### Original line 307

````markdown
If Git for Windows is missing or requires an upgrade, stop before dependent activities. The conditional acquisition and installation procedures are not yet complete in the supporting guide.
````

### Original line 352

````markdown
| [AWX Architecture](../architecture/AWX-Architecture.md)                                   | Detailed architecture and component relationships.                                                    |
````

### Original line 445

````markdown
| [AWX Architecture](../architecture/AWX-Architecture.md)                                   | Virtual machine architecture and configuration design.                     |
````

### Original line 565

````markdown
- AWX-003V R08 has passed for the corrected fresh-install chain.
````

### Original line 570

````markdown
The permanent reference installation selects **100 GiB** of dynamic VHDX capacity. The stored installation configuration determines the actual capacity and location for each customer.
````

### Original line 604

````markdown
| [AWX Architecture](../architecture/AWX-Architecture.md#4-storage-and-startup-dependencies) | Storage design and historical reference implementation. |
````

### Original line 666

````markdown
- Dedicated PostgreSQL storage is mounted at `/var/lib/awx-postgresql`.
````

### Original line 667

````markdown
- K3s has not been installed.
````

### Original line 683

````markdown
**Execution status:** PASS — R01 Steps 1–4 and R02 Steps 5–7 verified on the permanent reference installation. See [verification evidence](../../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-006-permanent-reference-k3s-and-persistent-storage-verification).
````

### Original line 702

````markdown
| [AWX Architecture](../architecture/AWX-Architecture.md) | Architecture and storage design. |
````

### Original line 734

````markdown
**Execution status:** Reference installation PASS — all seven activities completed, R01 Steps 1–4 and R02 Steps 5–7. R02 verified the existing operator without redeployment and passed automatic restart verification. Use R04 for new AWX-007 installations; do not remove pending markers.
````

### Original line 751

````markdown
| [AWX Architecture](../architecture/AWX-Architecture.md) | Architecture and component relationships. |
````

### Original line 765

````markdown
- The 80 GiB PostgreSQL PersistentVolume is Available on the dedicated 100 GiB database disk.
````

### Original line 783

````markdown
**Execution status:** Reference installation PASS — all eight activities completed, R01 Steps 1–4, R02 Steps 5–6 and R03 Steps 7–8. PostgreSQL, HTTPS and administrator browser login verified. Use R07 candidate for new isolated corrected-baseline qualification; use the archived matching revision for partial installations. Do not remove pending markers.
````

### Original line 790

````markdown
- Temporary server certificate verified and trusted on the applicable workstation. PKI remains a separately governed workstream; applicable AWX-010 results may support the scoped PKI-004 readiness checks.
````

### Original line 800

````markdown
| [AWX Architecture](../architecture/AWX-Architecture.md) | Architecture and component relationships. |
````

### Original line 827

````markdown
**Execution status:** Reference installation PASS — all three AWX-009 R01 activities completed. Automatic restart recovery, original PostgreSQL identity and selected existing data, HTTPS and administrator login verified.
````

### Original line 868

````markdown
**Execute [AWX-010 R01](../installation/AWX-Smoke-Job-Verification-Guide.md)** through the verified native AWX web interface, supplemented only by the documented read-only verification where necessary. Reuse the unchanged approved playbook; do not launch a job against a managed infrastructure inventory. No new PowerShell installer or separate customer implementation.
````

### Original line 870

````markdown
**Execution status:** Approved procedure published; runtime PENDING. Historical research smoke success is not proof of this reference controller or the corrected fresh-install revision set.
````

### Original line 877

````markdown
- Actual Ansible and Python versions and sanitized job evidence retained. CD-A5-V01–V08 PASS before further final verification. CD-A5-V09 independent release gate remains separate.
````

### Original line 879

````markdown
Stop on FAIL or REVIEW REQUIRED. AWX-011/012 and [independent recovery](../operations/AWX-Recovery-Runbook.md) remain separate gates, not implemented by this smoke test. Recovery R02 candidate uses the existing Operator AWXBackup/AWXRestore and requires an independently protected backup and a verified isolated restore, but candidate executable integration is published; native qualification remains pending.
````

### Original line 883

````markdown
[AWX Smoke Job Verification Guide](../installation/AWX-Smoke-Job-Verification-Guide.md) — Native UI steps, immutable source, expected output, independent criteria and failure actions. Independent customer source delivery is resolved and qualified in AWX-CD-002, not by requiring the internal development repository.
````

### Original lines 885–886

````markdown
**Target:** A new, client-configured local Hyper-V AWX VM. Choose a unique hostname and configuration for your environment.  
**Availability:** This guide provides procedures through AWX-011/012 R02 final verification and closure; AWX-010 and AWX-011/012 native/runtime and clean-baseline qualification are pending. [Recovery R02](../operations/AWX-Recovery-Runbook.md) has candidate source published and offline verification; isolated native qualification and release-only resolution remain pending. Read-only procedures execute after automated checks; configuration-changing procedures require separate authorization.
````

### Original line 898

````markdown
Use the [immutable R01 launcher and complete local observation instructions](../installation/AWX-Final-Verification-and-Closure-Guide.md). Distinguish fresh installation from receipt-bound recovery and record actual protected-backup status. No internal customer signatures or claim of release qualification. Stop on unresolved required verification checks; explicit cleanup decline is DEFERRED. Candidate code published, native Windows and isolated qualification pending.
````

### Original line 918

````markdown
Complete applicable prerequisites first. For a fresh installation, skip reset. Historical procedures are in [implementation history](../history/AWX-Implementation-History.md), not executable instructions here.
````

### Original line 924

````markdown
Protect all existing VMs, clusters and workloads on the client host. AWX remains local, outside the target cluster; no OPNsense involvement. No cloning, Ansible provisioning or AWS-hosted AWX. Confirm intended target, selected configuration and impact before infrastructure creation, configuration changes, destructive actions and restarts. Customer milestone acceptance and internal publication verification are not required. Read-only verification and diagnostics may execute directly after prerequisite and integrity checks. Each procedure must contain a stable ID/revision, target/account, prerequisites, purpose, expected outcome, complete commented script or manual instructions, BEGIN/END markers, independent PASS/FAIL gates, stop conditions and acceptance criteria. Stop dependent work on failure. Record actual sanitized evidence separately; never publish secrets. Only one approved current revision per step. Pending validation is not verified. Corrected scripts must explain relevant correction rationale in comments and reference history; never edit historical executed bytes.
````

### Original lines 930–938

````markdown
| Input                                                                  | Status                                                        |
| ---------------------------------------------------------------------- | ------------------------------------------------------------- |
| Hostname                                                               | Choose a unique client VM hostname                            |
| Hyper-V host and external switch                                       | Verify and approve                                            |
| Gen2, 4 vCPU, 12 GiB static memory, 80 GiB OS and 100 GiB database disk | Permanent reference configuration; customer selects capacity during AWX-002 |
| IPv4, gateway, DNS, MAC, disk paths, SSH public key                    | Approve unique target-specific values                         |
| Ubuntu release and verified media                                      | Pending approval                                              |
| K3s release, immutable installer and binary hashes                     | Pending provenance acceptance                                 |
| AWX Operator, AWX, PostgreSQL and image references                     | Pending compatibility and manifest review                     |
````

### Original line 946

````markdown
Complete each applicable procedure on your own host and resolve its required verification checks before proceeding. Later milestones without complete procedures are not ready for execution.
````

### Original line 948

````markdown
| ID                         | Required procedure                                                                                                | Independent gate                                                                                             |
````

### Original line 978

````markdown
- Verify immutable K3s installer and binary provenance, architecture, checksum and trust limitations; no mutable curl-to-shell installation. Preserve all approved F.5 P01–P08 gates.
````

### Original line 987

````markdown
Current customer procedures appear below; remaining procedures will be added incrementally after research and review. Do not use historical scripts as installation instructions. Record actual rebuild results in [clean-rebuild verification](../../verification/AWX-Clean-Rebuild-Verification.md). Track requirements in [validation register](../../verification/Clean-Rebuild-Validation-Register.md). Operational recovery procedures belong in [recovery runbook](../operations/AWX-Recovery-Runbook.md).
````
