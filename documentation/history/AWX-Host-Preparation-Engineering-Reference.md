# AWX Host Preparation — Engineering Reference

Historical engineering record, not installation instructions. Preserved on 2026-12-29 under CLIENT-016 to keep the customer-facing [AWX Host Preparation Guide](../installation/AWX-Host-Preparation-Guide.md) focused on actual host readiness and configuration planning.

## Source and lineage

- [Complete original guide before documentation cleanup](https://github.com/jshealysh/secureheadway-infrastructure/blob/ae3a18a89f1b04ab7e933dc73b58db0bcac6667f/documentation/installation/AWX-Host-Preparation-Guide.md) — commit `ae3a18a89f1b04ab7e933dc73b58db0bcac6667f`, blob `10e6fcdddc7935dd8173ee4a131312377faa8ed6`.
- [Runbook engineering reference](AWX-Installation-Runbook-Engineering-Reference.md).
- [Implementation history](AWX-Implementation-History.md).
- [Evidence lineage correction](../AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md).

All prior engineering decisions, pinned archives, prior approval records and observed verification results remain in their original immutable source. AWX-CD-001B native qualification and AWX-CD-002 distribution qualification remain separate; no claim of native qualification or new approval is made by this documentation change.

The customer guide now includes the existing readiness checks in AWX-001.7 before AWX-001.8, instead of internal cumulative publication verification. The existing 40 GiB database planning default is unchanged; the full-installation capacity requirement already enforced in AWX-006 is made explicit in the planning instructions. No script, caller block, hash, associated file pin, actual configured floor, or configuration-changing authorization is modified. Historical section anchors are retained for compatibility.

## Removed or replaced original wording

Verbatim excerpts of the original guide, including superseded guidance and engineering records. Do not use these excerpts as current instructions. The pinned source above preserves the complete prior context.

### Original lines 3–11

````markdown
> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Host-Preparation-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Host-Preparation-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Host-Preparation-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

This supporting guide is optional for administrators with an existing, verified Hyper-V host. Follow the applicable procedures if preparing a new host or if host readiness is uncertain.

Existing, applicable verification results may be reused. References below to completing host checks can be satisfied by current, applicable results; repeat checks when relevant host conditions change or results are uncertain. Required prerequisites, unresolved blocking hardware findings and installation safety checks must still be addressed. Configuration-changing actions require separate authorization.

All administrators must determine the virtual machine configuration values needed for AWX-002 and AWX-003. See [Section 3 of the AWX Installation Runbook](../installation/AWX-Installation-Runbook.md#3-prepare-the-hyper-v-host-awx-001) and [AWX-001.8](../installation/AWX-Host-Preparation-Guide.md#awx-0018--final-host-preparation-and-configuration-planning) for planning assistance.
````

### Original line 17

````markdown
Review the [proposed resource allocation](../installation/AWX-Installation-Runbook.md#required-installation-inputs) against actual concurrent workloads using AWX-001.3. Verify sufficient CPU, memory, disk capacity and network availability; approve unique identity and storage placement before provisioning. Existing-host planning accepted conditionally; final configuration values remain pending. Optional investigation is in [Optional Hardware Troubleshooting](#optional-hardware-troubleshooting).
````

### Original line 25

````markdown
Objective: perform read-only OS checks for Windows 11 Pro/Enterprise x64. Review hardware planning. Windows lifecycle verification remains required; Windows Update results are advisory only. The customer decides whether and when to install updates. Disabled Hyper-V is a valid fresh-host path; pending restart blocks progression. No update, restart or feature enablement. Verify OS-V01–11 below. Official references: https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information and https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements.
````

### Original line 147

````markdown
A terminating error or missing summary is not readiness PASS. No formal customer acceptance declaration is required. Maintenance and restarts require separate authorization; rerun after maintenance. Keep actual output private. The final required customer actions section lists only blocking findings and the rerun instruction. See [implementation history](../history/AWX-Implementation-History.md#2026-12-22--awx-0012-r09-physical-host-review) for the revision rationale.
````

### Original line 400

````markdown
Status: existing-host runtime verified; fresh-host and negative-path verification pending. No infrastructure changes authorized.
````

### Original line 417

````markdown
Review the returned state and RestartNeeded value. Stop on failure or ambiguous state; do not automatically retry. If restart required, save work, shut down affected workloads safely and obtain explicit restart authorization before restarting through Windows. Ensure a planned way to recover host access before restarting. After restart, rerun AWX-001.2 and AWX-001.4, then the AWX-001.5 verification caller below. Continue only after verification PASS. This manual installation path is not runtime validated; do not execute it on the existing reference host. Pending or partially installed features require manual review, not automatic remediation. AWX-001.4 R01 stops when a hypervisor is active but full Hyper-V is disabled. VBS/memory integrity may use the Windows hypervisor independently; document observed feature, physical-host and VBS state for manual review, do not disable VBS, bypass the verifier or infer platform readiness. A qualified supported VBS-enabled fresh-host path is still open. Microsoft: https://learn.microsoft.com/en-us/windows-hardware/design/device-experiences/oem-vbs.
````

### Original line 518

````markdown
GUI management client reported but not separately required. Empty VM/switch inventories are valid. Cmdlet discovery does not test creation operations. Restart indicators are not exhaustive. No configuration changes or VM startup by caller. Stop on failure and review. Status: existing-host runtime verified; fresh-host installation and negative-path testing pending.
````

### Original line 528

````markdown
Target: independently confirmed physical Windows Hyper-V host, elevated Windows PowerShell 5.1. Complete AWX-001.2–5 and resolve blocking findings. HTTPS access to GitHub and writable temporary directory required. Read-only discovery; no creation, changes or restarts. ComputerName is automatically discovered; ExecutionApproved defaults true, false optionally prepares only. Proposed planning values in executable: 4 vCPU, 12 GiB startup RAM, 8 GiB additional host reserve, 80 GiB OS and unchanged 40 GiB database disk planning value. No fixed VM name is required. These are planning values, not approved provisioning inputs or evidence of end-to-end capacity; AWX-002 and AWX-003 verify the selected VM name and actual allocated resources.
````

### Original line 550

````markdown
After creation, rerun the read-only inventory and verify the named switch is External, bound to the intended adapter, with the selected management sharing. Verify restored host management connectivity, intended gateway/LAN reachability and DNS resolution; arrange administrator-controlled recovery if the network is not restored. Do not automate IP/DNS/VLAN/firewall or OPNsense changes, switch removal, adapter rebinding or rollback. Rerun AWX-001.6 below after verification; do not proceed on failure. This new-host creation branch is documented but not yet runtime qualified (AWX-CD-001B). Microsoft reference: https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/create-a-virtual-switch-for-hyper-v-virtual-machines.
````

### Original line 648

````markdown
| HC-V03 | Disk/partition/volume mapping and capacity reviewed; final placement pending approval |
````

### Original line 652

````markdown
| HC-V07 | Final placement, network identity and resource approval explicitly tracked before provisioning |
````

### Original line 654

````markdown
Expected executable PASS and both outer EXECUTION PASS markers; review all actual observations. Collection PASS is not final provisioning readiness. Stop on failure. Keep actual inventory private. Historical R01 existing-host runtime verified; R02 clean-host execution, final placement and negative-path validation pending.
````

### Original line 658

````markdown
## AWX-001.8 — Final host preparation and configuration planning
````

### Original line 745

````markdown
| Database VHDX path and capacity | Dedicated PostgreSQL disk, not attached during OS installation | Select path; reference 40 GiB; 8.3; attach AWX-004 |
````

### Original line 840

````markdown
Complete AWX-001.1–001.6 using the applicable host paths. Review the actual outputs, not just the outer PASS markers. Confirm the intended physical host, supported Windows edition, active Hyper-V and management tools, absence of reported pending restart indicators, healthy reported storage, adequate resources, available external switch and existing VM inventory. Select and verify an unused customer VM name during configuration and provisioning. Review hardware event findings if applicable. AWX-001.7 is internal publication/evidence review; customers need not reproduce it. If a required check fails, return to that procedure and resolve the cause before continuing. A successful inventory query is not proof of hardware stability. Unresolved instability or unexplained recurring critical errors that could affect installation require investigation; do not proceed with a known blocking issue. Refresh AWX-001.6 if hardware, VM inventory or workload state changes.
````

### Original line 850

````markdown
Use Get-Disk, Get-Partition and Get-Volume results already collected by AWX-001.6. Match DiskNumber to the partition DriveLetter and then the volume FreeGiB. Two drive letters do not necessarily represent separate physical disks. Select healthy online storage accessible to Hyper-V. Use 80 GiB OS and 40 GiB database VHDX as reference capacities. Allow for VM configuration, runtime files, installation media, checkpoints if any, growth and other workloads. Budget full configured disk capacity even for dynamically expanding VHDX. If both disks use one volume, budget at least 120 GiB plus overhead and reserve on that volume; if separate, budget 80 and 40 GiB plus respective overhead and reserve. Separate physical drives are optional and do not provide redundancy or backup.
````

### Original line 852

````markdown
In File Explorer inspect the selected parent directories, existing VM folders and free space. In Hyper-V Manager inspect Hyper-V Settings > Virtual Hard Disks and Virtual Machines for defaults; you may choose other suitable locations. Example paths only: C:\Hyper-V\VMs\ubuntu-awx-02, C:\Hyper-V\Disks\ubuntu-awx-02-os.vhdx and E:\Hyper-V\Disks\ubuntu-awx-02-db.vhdx. Select distinct absolute paths, ensure intended parent storage is accessible to the host and Hyper-V service, and ensure no existing VM or VHDX will be overwritten. Do not create directories or change permissions here; R10 creates missing storage parents after confirmation, and actual access and collision checks belong to provisioning. If capacity or access is uncertain, choose another location or resolve the issue before provisioning. Attach only the OS disk during Ubuntu installation; the database disk is attached later in AWX-004.
````

### Original line 875

````markdown
| OS / database disk | 80 / 40 GiB VHDX; section 8.3 |
````

### Original line 894

````markdown
These procedures are read-only and intended for customer use. Confirm the intended physical host and use the current caller; no manual IP or name entry. Review the current applicable inventory results first, or complete [AWX-001.3](#awx-0013--host-hardware-health-verification) if they are unavailable. Use the optional event investigation only when needed. Review Windows edition, virtualization, available memory, disk capacity and reported device health against planned workloads. A running hypervisor can mask firmware capability fields. A collection PASS is not a hardware health certification. Historical events require context; unresolved instability should block dependent installation. Keep actual customer outputs and troubleshooting history private. Do not publish unique device identifiers, event counts or customer-specific incident details. The current corrected revisions passed existing-host runtime validation; fresh-host and negative-path coverage remain outstanding.
````

### Original line 898

````markdown
Status: existing-host runtime verified; current read-only caller defaults to execution. Optional read-only diagnostic after inventory, included in planned validation. Requires System event access and PnpDevice cmdlets. Review event time bounds, PCI identifiers and recurrence; root port identity does not prove downstream cause. No hardware stability certification, changes or restart.
````

### Original line 919

````markdown
Historical source: [R01 procedure](https://github.com/jshealysh/secureheadway-infrastructure/blob/e8629ac05f937e518fd4b275cabed01474e0436f/documentation/installation/AWX-Hardware-Verification.md). Do not execute historical revisions. Exact downloaded bytes are verified; do not re-save.
````

### Original line 1011

````markdown
Optional preparation: caller and invocation BEGIN/END PREPARATION PASS, both digests and syntax checks PASS, executable execution NOT PERFORMED, no AWX-001.1.1 R03 child BEGIN. Default execution: perform all checks; child BEGIN/END PASS, caller and invocation EXECUTION PASS. Review actual child outputs; outer markers alone do not establish acceptance. Stop on any failure, unexpected result or unresolved readiness concern. Keep actual outputs, discovered name, approved inputs and execution evidence private. Published revisions, source commits and digests are public metadata. No automatic remediation or execution policy bypass. Existing-host runtime verified; fresh-host and negative paths remain pending.
````

### Original line 1015

````markdown
Review the required inventory criteria in [AWX-001.3](#awx-0013--host-hardware-health-verification). Diagnostic criteria: HW-V01 intended target; HW-V02 successful event retrieval; HW-V03 first/last WHEA timestamps; HW-V04 WHEA distribution by date; HW-V05 reported PCIe identifiers; HW-V06 correlation with installed hardware (qualified); HW-V07 unexpected restart timestamps; HW-V08 recurrence after correction (qualified if correction boundary unknown); HW-V09 overall administrator readiness disposition. These reconcile the historical descriptions; exact original repository wording remains unconfirmed. Empty event results are valid if query succeeds; record not applicable timing/grouping where appropriate. Root port correlation is not root cause. Stop on unresolved blocking issues. Conditional acceptance requires documented restrictions. Review both outer markers and child results; terminating error propagation is relied upon, negative-path testing remains pending.
````

### Original lines 1018–1037

````markdown
## Internal verification and historical records

These records preserve the implementation and publication history. They are not additional customer execution or approval requirements.

## Governing requirements and historical traceability

Use the complete current read-only caller as published, with Boolean true. Preparation-only mode (false) is optional; no separate preparation run or execution authorization is required. Configuration-changing procedures retain explicit authorization. Standalone invocation and executable files are pinned and verified; do not edit downloaded bytes. Automatically discovered values are consistency checks, not independent target proof. No common execution framework or Ansible dependency. See [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md), [Documentation Framework](../framework/Documentation-Framework-Design.md), [verification](../../verification/AWX-Clean-Rebuild-Verification.md) and [validation register](../../verification/Clean-Rebuild-Validation-Register.md). DOC-SEP-001–074 remain traceable; standalone architecture supersedes embedded executable extraction. [Historical document at accepted baseline](https://github.com/jshealysh/secureheadway-infrastructure/blob/38d071e922dd8a7edafca481faa732640535e962/documentation/installation/AWX-Installation-Runbook.md) preserves prior decisions and acceptance records; do not execute historical procedures. Fresh-host and negative-path coverage remain outstanding. No private host details belong in public evidence.


## AWX-001.7 — Cumulative independent verification

2026-12-07: six current customer callers and twelve associated standalone scripts reviewed. All twelve current standalone files matched their immutable pinned versions in content and Git blob; SHA-256 recalculated from ASCII content and matched all twelve pins. Six caller defaults true and BEGIN identifiers reviewed. Existing-host runtime evidence previously reviewed and recorded in Current State Index. No repeat execution required for this scoped review. CIV-01–03 PASS; CIV-04 current status reconciliation; CIV-05 qualified PASS subject to conditional hardware readiness and concurrent workload restrictions; CIV-06 outstanding requirements tracked; CIV-07 qualified (new records sanitized, historical disclosure/private archive review outstanding); CIV-08 ready for formal conditional host acceptance review, not provisioning approval. Fresh-host and negative-path testing, final storage/network/resource decisions, physical identity and LAN uniqueness confirmation before provisioning remain required as applicable. No clean rebuild requirement closed. Internal project AWX-001 accepted on 2026-12-07 for the existing host and customer documentation, subject to conditional readiness and workload restrictions; customers follow AWX-001.8 without formal milestone acceptance. No infrastructure changes.



### Hardware investigation — governing requirements and historical traceability

Use the complete current read-only caller as published, with Boolean true. Preparation-only mode (false) is optional; no separate preparation run or execution authorization is required. Configuration-changing procedures retain explicit authorization. Standalone invocation and executable files are pinned and verified; do not edit downloaded bytes. Automatically discovered values are consistency checks, not independent target proof. No common execution framework or Ansible dependency. See [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md), [Documentation Framework](../framework/Documentation-Framework-Design.md), [verification](../../verification/AWX-Clean-Rebuild-Verification.md) and [validation register](../../verification/Clean-Rebuild-Validation-Register.md). DOC-SEP-001–074 remain traceable; standalone architecture supersedes embedded executable extraction. [Historical document at accepted baseline](https://github.com/jshealysh/secureheadway-infrastructure/blob/38d071e922dd8a7edafca481faa732640535e962/documentation/installation/AWX-Hardware-Verification.md) preserves prior decisions and acceptance records; do not execute historical procedures. Fresh-host and negative-path coverage remain outstanding. No private host details belong in public evidence.


````
