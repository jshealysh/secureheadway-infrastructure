# Secure Headway — AWX Installation Runbook

**Target:** ubuntu-awx-02 (new Hyper-V VM)  
**Status:** RESTRUCTURED DRAFT — EXECUTION BLOCKED. No complete authoritative script sequence has yet been accepted. Do not execute this document until the relevant procedure is approved.

## 1. Installation controls

Protect ubuntu-awx-01 and the existing Kubernetes cluster. AWX remains local, outside the target cluster; no OPNsense involvement. No cloning, Ansible provisioning or AWS-hosted AWX. Obtain explicit approval for each execution, destructive action and restart. Each procedure must contain a stable ID/revision, target/account, prerequisites, purpose, expected outcome, complete commented script or manual instructions, BEGIN/END markers, independent PASS/FAIL gates, stop conditions and acceptance criteria. Stop dependent work on failure. Record actual sanitized evidence separately; never publish secrets. Only one approved current revision per step. Pending validation is not verified. Corrected scripts must explain relevant correction rationale in comments and reference history; never edit historical executed bytes.

## 2. Required installation inputs

| Input | Status |
|---|---|
| Hostname | ubuntu-awx-02 |
| Hyper-V host and external switch | Verify and approve |
| Gen2, 4 vCPU, 12 GiB static memory, 80 GiB OS and 40 GiB database disk | Proposed reference configuration; approve before provisioning |
| IPv4, gateway, DNS, MAC, disk paths, SSH public key | Approve unique target-specific values |
| Ubuntu release and verified media | Pending approval |
| K3s release, immutable installer and binary hashes | Pending provenance acceptance |
| AWX Operator, AWX, PostgreSQL and image references | Pending compatibility and manifest review |

Never reuse ubuntu-awx-01 addresses, UUIDs, device names or credentials as new VM constants.

## 3. Installation sequence

All rows BLOCKED pending complete current procedures and approval. This is a preparation index, not an executable sequence.

| ID | Required procedure | Independent gate |
|---|---|---|
| AWX-001 | Host planning and preflight | Capacity, unique identity, switch, disk paths |
| AWX-002 | Ubuntu ISO and NoCloud seed | Provenance, schema, exact root filenames and cidata label |
| AWX-003 | Provision VM and install Ubuntu with OS disk only | Preboot identity; OS boot, network, SSH |
| AWX-004 | Attach dedicated database disk after OS boot; identify, partition, format, mount | Host/guest correlation, root exclusion, approved swap guards, actual UUID and persistence |
| AWX-005 | Disable swap, configure persistent modules and sysctls | Independent checks after approved reboot |
| AWX-006 | Acquire verified K3s, guarded installation without initial startup, configure mount dependency, then start | Provenance, mount identity, API/node readiness, persistence and safe negative tests |
| AWX-006 storage | Create dedicated PostgreSQL local storage | Correct node affinity, path and storage configuration before AWX application |
| AWX-007 | Install AWX Operator | Approved rendered manifests, images, CRDs and rollout |
| AWX-008 | Deploy AWX and PostgreSQL; configure administrative access | Workloads ready, PV/PVC Bound, application conditions, authenticated access |
| AWX-009 | Controlled restart and recovery | Mount and database persistence; approved recovery tests |
| AWX-010 | Configure controller and isolated localhost smoke test | Reviewed SCM revision, successful job and sanitized output |
| AWX-011/012 | Final independent verification and acceptance | All applicable requirements dispositioned and explicit acceptance |

## 4. Installation safety requirements

- Attach only the OS disk during Ubuntu installation: smallest-disk selection can otherwise target the database disk.
- Independently identify the database disk before partitioning or formatting. Preserve root exclusion and narrow approved OS-backed swap allowlist; reject ambiguous or target-backed swap. No automatic remediation.
- Use actual filesystem UUID in persistent mount configuration. Verify dedicated mount before K3s startup; configure the service dependency before initial startup.
- Verify immutable K3s installer and binary provenance, architecture, checksum and trust limitations; no mutable curl-to-shell installation. Preserve all approved F.5 P01–P08 gates.
- Dedicated PostgreSQL storage must precede AWX application deployment. Retain is not backup.
- Use discovered service address and loopback administrative forwarding; protect credentials and verify host identity.
- No procedure may require access to ubuntu-awx-01 at installation time.

## 5. Procedure readiness and acceptance

Complete corrected executable procedures must be promoted here after research and review; none is designated by this restructuring alone. Do not use historical scripts as installation instructions. Record actual rebuild results in [clean-rebuild verification](../../verification/AWX-Clean-Rebuild-Verification.md). Track requirements in [validation register](../../verification/Clean-Rebuild-Validation-Register.md). Operational recovery procedures belong in [recovery runbook](../operations/AWX-Recovery-Runbook.md).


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

For required hardware inventory follow AWX-001.3 below; reuse for AWX-001.1 planning. See [AWX-Hardware-Verification.md](AWX-Hardware-Verification.md) for supplementary guidance only. The optional diagnostic procedure is not a mandatory installation step. No reference VM or internal research is required.

## AWX-001.2 R01 — Windows operating system prerequisites

Status: proposed customer procedure, pending approval and runtime validation. No existing VM required. Run locally on the intended physical Windows host in elevated Windows PowerShell 5.1. Review hardware planning and supplementary guidance first. Proposed initial scope: supported Windows 11 Pro or Enterprise on x86-64; other editions/platforms are outside this guide, not necessarily unsupported by Microsoft.

Official references (reviewed 2026-12-06):
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/Install-Hyper-V
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/overview

Before running, confirm the physical host identity, verify the installed Windows release is within Microsoft's servicing lifecycle (https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information), review Settings > Windows Update for outstanding updates or restart requests, and confirm organizational authorization. Do not install updates or restart as part of this step. Copy the complete script from an approved immutable commit, save UTF-8 without BOM with LF line endings and no trailing newline, and record Get-FileHash -Algorithm SHA256 before executing the unchanged file. Keep actual host output private.

```powershell
& {
    # AWX-001.2 R01 — Read-only Windows OS prerequisite inventory.
    # Execute on the intended physical host, not in an Ubuntu guest.
    # No existing Hyper-V installation or VM is required.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.2 R01 | Windows host ==='
    try {
        # 1. Verify elevation and the expected shell.
        # DISM feature queries require administrative access.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Run Windows PowerShell as Administrator.'
        }
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
        }
        Write-Host 'Elevation and shell: PASS'

        # 2. Identify the OS and servicing release.
        # EditionID is language-independent; caption is for human review.
        # Build alone does not establish lifecycle or patch compliance.
        $os = Get-CimInstance Win32_OperatingSystem
        $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
        $os | Select-Object Caption,Version,BuildNumber,OSArchitecture,ProductType |
            Format-List | Out-Host
        $cv | Select-Object EditionID,DisplayVersion,UBR | Format-List | Out-Host
        if ($os.ProductType -ne 1 -or [int]$os.BuildNumber -lt 22000 -or
            $cv.EditionID -notin @('Professional','Enterprise')) {
            throw 'Outside the initial Windows 11 Pro/Enterprise guide scope.'
        }
        # 3. Verify x86-64 architecture for the planned amd64 Ubuntu guest.
        # Win32_Processor Architecture 9 means x64; 64-bit alone could be ARM64.
        $cpu = @(Get-CimInstance Win32_Processor)
        if ($cpu.Count -eq 0 -or @($cpu | Where-Object Architecture -ne 9).Count -gt 0 -or
            -not [Environment]::Is64BitOperatingSystem) {
            throw 'An x86-64 Windows host is required by this guide.'
        }
        Write-Host 'OS family, edition and architecture: PASS'

        # 4. Inspect Hyper-V feature state without enabling it.
        # Disabled is a valid fresh-host starting condition.
        # Pending or unusual states require review before proceeding.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName,State | Format-List | Out-Host
        switch ([string]$feature.State) {
            'Enabled' { Write-Host 'Path: existing Hyper-V installation' }
            'Disabled' { Write-Host 'Path: fresh Hyper-V installation' }
            default { throw 'Unexpected or pending Hyper-V feature state.' }
        }

        # 5. Check common servicing restart indicators.
        # These registry keys are indicators, not an exhaustive restart test.
        # Do not clear keys or restart automatically.
        $cbs = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
        $wu = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
        Write-Host "CBS restart indicator: $cbs"
        Write-Host "Windows Update restart indicator: $wu"
        if ($cbs -or $wu) { throw 'Servicing restart indicated; review before proceeding.' }

        # 6. PASS is limited to automated checks. Manual lifecycle,
        # update status, physical identity and authorization review remain.
        Write-Host 'Manual servicing and host identity review: REQUIRED'
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.2 R01 | Windows host | $status ==="
    }
}
```

Expected: PASS for automated checks on eligible fresh or existing hosts; FAIL blocks dependent steps. Manually verify lifecycle, update status, physical identity and authorization. Windows 11 Education, other SKU variants, Windows 10, Windows Server and ARM64 are outside initial validation scope. A disabled Hyper-V feature is not a failure. Hardware virtualization and DEP verification are handled in AWX-001.4. Do not enable Hyper-V until AWX-001.5 authorization. Static review only; no PowerShell runtime test yet. No private hardware incident evidence included.

## AWX-001.2 R01 — Acceptance disposition (2026-12-06)

Existing-host path formally accepted by administrator. Approved script source commit: 12c79ea2cc4b980e05d824bfbd5b9b8429242712. Extracted fenced body SHA-256 (UTF-8 without BOM, LF, no final newline): 5AF58946EBA9433DC3D9BBCF47C7CD3B101D5ADFF209D951C24D9D2AFFDE35ED. Independent source extraction and checksum comparison passed; administrator confirmed pre-execution verification. Existing-host automated checks passed. Fresh-host and negative paths remain untested. No claim of full clean-rebuild acceptance or operational Hyper-V validation. Private host outputs and maintenance details excluded.

Customer acceptance criteria:

| ID | Required verification | Existing-host disposition |
|---|---|---|
| OS-V01 | Confirm intended physical host | PASS (administrator confirmation) |
| OS-V02 | Administrative privileges | PASS |
| OS-V03 | Windows PowerShell compatibility | PASS |
| OS-V04 | Windows OS family | PASS |
| OS-V05 | Edition within guide scope | PASS |
| OS-V06 | Supported servicing lifecycle | Accepted (prior lifecycle review; customer must independently check current Microsoft information) |
| OS-V07 | x86-64 architecture | PASS |
| OS-V08 | Hyper-V feature state | PASS |
| OS-V09 | Common servicing restart indicators | PASS |
| OS-V10 | Windows Update status | PASS (administrator confirmation) |
| OS-V11 | Overall existing-host prerequisite acceptance | Accepted |

Customers must explicitly check Settings > Windows Update, review applicable updates, compare their installed build with Microsoft's current release information, and resolve outstanding required updates/restarts before acceptance. A false restart indicator does not establish patch currency. Review driver applicability separately; maintenance and restarts require separate authorization. After maintenance repeat the approved prerequisite checks. A restore point is not a VM/data backup. Use https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information and https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro for current lifecycle information. Do not hardcode lifecycle dates. Record private evidence locally. Existing 28 rebuild requirements remain unchanged.

## AWX-001.3 — Host hardware health verification

Status: R02 identifier correction approved; runtime validation and formal acceptance pending. Historical R01 runbook preserved at 952d457d67945b17425323e2bf1e5eeb6c1ea623; tested inventory predecessor at b727c2191bcc107d499cf23d9a18d52eb000c089. No execution authorization implied.

### AWX-001.3.1 Objective and background

Assess reported hardware health and capacity before VM creation. No existing AWX VM required. Collection PASS is not stability certification. Reuse this inventory for AWX-001.1 planning and repeat after material maintenance.

### AWX-001.3.2 Prerequisites and configuration

Run on intended physical Windows host, elevated Windows PowerShell 5.1, after OS prerequisite review. Requires HTTPS access to GitHub, CIM, storage, network and event cmdlets, and Hyper-V management cmdlets if enabled. Confirm physical identity manually; use Get-NetIPAddress -AddressFamily IPv4 to select an assigned non-loopback address. Approve capacity against concurrent workloads. Seven-day event window and first 30 displayed events are unchanged R02 defaults. No configuration changes, stress tests or restarts.

Select immutable commit containing this section. Independently retrieve the inventory block from that commit (not the preparation script), normalize CRLF to LF, exclude fences and final newline, save UTF-8 without BOM. Verify template digest shown below; replace exactly one REPLACE_WITH_HOST_IPV4 token with approved address, save with same encoding and calculate Get-FileHash -Algorithm SHA256 on the independently prepared copy. Record and approve that configured digest before running preparation. Do not derive the expected digest from the preparation output itself. Keep configured values and evidence private. Review supporting scripts before use.

### AWX-001.3.3 R02 - Script retrieval and preparation

```powershell
& {
    # AWX-001.3.3 R02 — customer adaptation of tested procedure.
    # Run on the physical host in elevated Windows PowerShell 5.1.
    # R02 aligns identifiers, extraction heading, digest and generated filename.
    # Only download, extract, configure, parse and save; never execute inventory.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.3 R02 | Windows host ==='
    try {
        # 1. Enter independently approved inputs. Use the immutable commit
        # containing the inventory below, not main or a moving branch.
        $Commit = 'REPLACE_WITH_APPROVED_COMMIT'
        $ExpectedHostIP = 'REPLACE_WITH_CUSTOMER_IPV4'
        $ExpectedTemplateHash = '894EA7A8EF2BCC3C60186B823748CCCA9CEEB02F4F77A4D495C1094737D93710'
        $ExpectedConfiguredHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        if ($Commit -notmatch '^[0-9a-fA-F]{40}
```

### AWX-001.3.4 R02 - Hardware inventory

```powershell
& {
    # AWX-001.3.4 R02 — Read-only Windows host hardware inventory.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # R02 aligns identifiers with the installation section; collection logic unchanged.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.3.4 R02 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is an inventory finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.3.4 R02 | Windows host | $status ==="
    }
}
```

### AWX-001.3.5 R02 - Checksum-verified execution

```powershell
& {
    # AWX-001.3.5 R02 — customer adaptation.
    # R02 aligns identifiers with the runbook; execution logic unchanged.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.5 R02 | Windows host ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}
```

### AWX-001.3.6 Expected results

AWX-001.3.3 R02 BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect AWX-001.3.5 R02 BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, AWX-001.3.4 R02 BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.
 -or
            $ExpectedConfiguredHash -notmatch '^[0-9a-fA-F]{64}
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.
) {
            throw 'Approve immutable commit and independently calculated configured hash first.'
        }
        # 2. Confirm shell, privileges and customer host identity.
        # IP membership is a guard, not proof of physical identity.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') { throw 'Use Windows PowerShell 5.1.' }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $ip = [System.Net.IPAddress]::Parse($ExpectedHostIP)
        if ($ip.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork -or
            $ip.ToString() -ne $ExpectedHostIP) { throw 'Use canonical IPv4.' }
        if (-not (Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object IPAddress -eq $ExpectedHostIP)) { throw 'Unexpected host IP.' }
        Write-Host 'Target and elevation: PASS'
        # 3. Retrieve raw bytes and normalize line endings. Explicit UTF-8
        # avoids locale-dependent decoding of Markdown headings.
        $url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/documentation/installation/AWX-Installation-Runbook.md"
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing
        $document = [Text.Encoding]::UTF8.GetString($response.RawContentStream.ToArray()).Replace("`r`n","`n")
        Write-Host "Source commit: $Commit"
        Write-Host 'GitHub document retrieval: PASS'
        # 4. Extract only the uniquely named inventory block. The heading
        # changed because the required inventory moved into this runbook.
        $heading = '### AWX-001.3.4 R02 - Hardware inventory'
        $pattern = '(?m)^' + [regex]::Escape($heading) + '
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.

        $headings = [regex]::Matches($document,$pattern)
        if ($headings.Count -ne 1) { throw 'Inventory heading missing or ambiguous.' }
        $section = $document.Substring($headings[0].Index)
        $match = [regex]::Match($section,'(?s)\A[^\n]*\n\n```powershell\n(.*?)\n```')
        if (-not $match.Success) { throw 'Inventory block missing.' }
        $template = $match.Groups[1].Value
        Write-Host 'Published script extraction: PASS'
        # 5. Hash exact UTF-8 bytes without BOM or trailing newline.
        $encoding = New-Object System.Text.UTF8Encoding($false)
        function Get-TextSHA256([string]$Text) {
            $sha = [Security.Cryptography.SHA256]::Create()
            try { [BitConverter]::ToString($sha.ComputeHash($encoding.GetBytes($Text))).Replace('-','') }
            finally { $sha.Dispose() }
        }
        $actual = Get-TextSHA256 $template
        Write-Host "Template SHA256: $actual"
        if ($actual -ne $ExpectedTemplateHash) { throw 'Template checksum mismatch.' }
        Write-Host 'Template integrity verification: PASS'
        # 6. Replace exactly one approved configuration token; no logic edits.
        $placeholder = 'REPLACE_WITH_HOST_IPV4'
        if ([regex]::Matches($template,[regex]::Escape($placeholder)).Count -ne 1) {
            throw 'Unexpected placeholder count.'
        }
        $configured = $template.Replace($placeholder,$ExpectedHostIP)
        Write-Host 'Customer configuration: PASS'
        $actual = Get-TextSHA256 $configured
        Write-Host "Configured SHA256: $actual"
        if ($actual -ne $ExpectedConfiguredHash) { throw 'Configured checksum mismatch.' }
        Write-Host 'Configured script integrity verification: PASS'
        # 7. Parse without execution. Syntax PASS is not runtime validation.
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseInput($configured,[ref]$tokens,[ref]$errors)
        if (@($errors).Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        Write-Host 'PowerShell syntax validation: PASS'
        # 8. Save unique file, then independently hash actual disk bytes.
        $path = Join-Path $env:TEMP ('AWX-001.3.4-R02-' + [guid]::NewGuid() + '.ps1')
        [IO.File]::WriteAllText($path,$configured,$encoding)
        $saved = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        if ($saved -ne $ExpectedConfiguredHash) { throw 'Saved file checksum mismatch.' }
        Write-Host 'Saved file integrity verification: PASS'
        Write-Host "Script path: $path"
        Write-Host "Saved file SHA256: $saved"
        Write-Host 'Hardware inventory execution: NOT PERFORMED'
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3.3 R02 | Windows host | $status ===" }
}
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.
 -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.
 -or
            $ExpectedConfiguredHash -notmatch '^[0-9a-fA-F]{64}
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.
) {
            throw 'Approve immutable commit and independently calculated configured hash first.'
        }
        # 2. Confirm shell, privileges and customer host identity.
        # IP membership is a guard, not proof of physical identity.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') { throw 'Use Windows PowerShell 5.1.' }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $ip = [System.Net.IPAddress]::Parse($ExpectedHostIP)
        if ($ip.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork -or
            $ip.ToString() -ne $ExpectedHostIP) { throw 'Use canonical IPv4.' }
        if (-not (Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object IPAddress -eq $ExpectedHostIP)) { throw 'Unexpected host IP.' }
        Write-Host 'Target and elevation: PASS'
        # 3. Retrieve raw bytes and normalize line endings. Explicit UTF-8
        # avoids locale-dependent decoding of Markdown headings.
        $url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/documentation/installation/AWX-Installation-Runbook.md"
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing
        $document = [Text.Encoding]::UTF8.GetString($response.RawContentStream.ToArray()).Replace("`r`n","`n")
        Write-Host "Source commit: $Commit"
        Write-Host 'GitHub document retrieval: PASS'
        # 4. Extract only the uniquely named inventory block. The heading
        # changed because the required inventory moved into this runbook.
        $heading = '### AWX-001.3.4 R02 - Hardware inventory'
        $pattern = '(?m)^' + [regex]::Escape($heading) + '
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.

        $headings = [regex]::Matches($document,$pattern)
        if ($headings.Count -ne 1) { throw 'Inventory heading missing or ambiguous.' }
        $section = $document.Substring($headings[0].Index)
        $match = [regex]::Match($section,'(?s)\A[^\n]*\n\n```powershell\n(.*?)\n```')
        if (-not $match.Success) { throw 'Inventory block missing.' }
        $template = $match.Groups[1].Value
        Write-Host 'Published script extraction: PASS'
        # 5. Hash exact UTF-8 bytes without BOM or trailing newline.
        $encoding = New-Object System.Text.UTF8Encoding($false)
        function Get-TextSHA256([string]$Text) {
            $sha = [Security.Cryptography.SHA256]::Create()
            try { [BitConverter]::ToString($sha.ComputeHash($encoding.GetBytes($Text))).Replace('-','') }
            finally { $sha.Dispose() }
        }
        $actual = Get-TextSHA256 $template
        Write-Host "Template SHA256: $actual"
        if ($actual -ne $ExpectedTemplateHash) { throw 'Template checksum mismatch.' }
        Write-Host 'Template integrity verification: PASS'
        # 6. Replace exactly one approved configuration token; no logic edits.
        $placeholder = 'REPLACE_WITH_HOST_IPV4'
        if ([regex]::Matches($template,[regex]::Escape($placeholder)).Count -ne 1) {
            throw 'Unexpected placeholder count.'
        }
        $configured = $template.Replace($placeholder,$ExpectedHostIP)
        Write-Host 'Customer configuration: PASS'
        $actual = Get-TextSHA256 $configured
        Write-Host "Configured SHA256: $actual"
        if ($actual -ne $ExpectedConfiguredHash) { throw 'Configured checksum mismatch.' }
        Write-Host 'Configured script integrity verification: PASS'
        # 7. Parse without execution. Syntax PASS is not runtime validation.
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseInput($configured,[ref]$tokens,[ref]$errors)
        if (@($errors).Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        Write-Host 'PowerShell syntax validation: PASS'
        # 8. Save unique file, then independently hash actual disk bytes.
        $path = Join-Path $env:TEMP ('AWX-001.3.4-R02-' + [guid]::NewGuid() + '.ps1')
        [IO.File]::WriteAllText($path,$configured,$encoding)
        $saved = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        if ($saved -ne $ExpectedConfiguredHash) { throw 'Saved file checksum mismatch.' }
        Write-Host 'Saved file integrity verification: PASS'
        Write-Host "Script path: $path"
        Write-Host "Saved file SHA256: $saved"
        Write-Host 'Hardware inventory execution: NOT PERFORMED'
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3.3 R02 | Windows host | $status ===" }
}
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.
) { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3.5 R02 | Windows host | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.
 -or
            $ExpectedConfiguredHash -notmatch '^[0-9a-fA-F]{64}
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.
) {
            throw 'Approve immutable commit and independently calculated configured hash first.'
        }
        # 2. Confirm shell, privileges and customer host identity.
        # IP membership is a guard, not proof of physical identity.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') { throw 'Use Windows PowerShell 5.1.' }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $ip = [System.Net.IPAddress]::Parse($ExpectedHostIP)
        if ($ip.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork -or
            $ip.ToString() -ne $ExpectedHostIP) { throw 'Use canonical IPv4.' }
        if (-not (Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object IPAddress -eq $ExpectedHostIP)) { throw 'Unexpected host IP.' }
        Write-Host 'Target and elevation: PASS'
        # 3. Retrieve raw bytes and normalize line endings. Explicit UTF-8
        # avoids locale-dependent decoding of Markdown headings.
        $url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/documentation/installation/AWX-Installation-Runbook.md"
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing
        $document = [Text.Encoding]::UTF8.GetString($response.RawContentStream.ToArray()).Replace("`r`n","`n")
        Write-Host "Source commit: $Commit"
        Write-Host 'GitHub document retrieval: PASS'
        # 4. Extract only the uniquely named inventory block. The heading
        # changed because the required inventory moved into this runbook.
        $heading = '### AWX-001.3.4 R02 - Hardware inventory'
        $pattern = '(?m)^' + [regex]::Escape($heading) + '
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.

        $headings = [regex]::Matches($document,$pattern)
        if ($headings.Count -ne 1) { throw 'Inventory heading missing or ambiguous.' }
        $section = $document.Substring($headings[0].Index)
        $match = [regex]::Match($section,'(?s)\A[^\n]*\n\n```powershell\n(.*?)\n```')
        if (-not $match.Success) { throw 'Inventory block missing.' }
        $template = $match.Groups[1].Value
        Write-Host 'Published script extraction: PASS'
        # 5. Hash exact UTF-8 bytes without BOM or trailing newline.
        $encoding = New-Object System.Text.UTF8Encoding($false)
        function Get-TextSHA256([string]$Text) {
            $sha = [Security.Cryptography.SHA256]::Create()
            try { [BitConverter]::ToString($sha.ComputeHash($encoding.GetBytes($Text))).Replace('-','') }
            finally { $sha.Dispose() }
        }
        $actual = Get-TextSHA256 $template
        Write-Host "Template SHA256: $actual"
        if ($actual -ne $ExpectedTemplateHash) { throw 'Template checksum mismatch.' }
        Write-Host 'Template integrity verification: PASS'
        # 6. Replace exactly one approved configuration token; no logic edits.
        $placeholder = 'REPLACE_WITH_HOST_IPV4'
        if ([regex]::Matches($template,[regex]::Escape($placeholder)).Count -ne 1) {
            throw 'Unexpected placeholder count.'
        }
        $configured = $template.Replace($placeholder,$ExpectedHostIP)
        Write-Host 'Customer configuration: PASS'
        $actual = Get-TextSHA256 $configured
        Write-Host "Configured SHA256: $actual"
        if ($actual -ne $ExpectedConfiguredHash) { throw 'Configured checksum mismatch.' }
        Write-Host 'Configured script integrity verification: PASS'
        # 7. Parse without execution. Syntax PASS is not runtime validation.
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseInput($configured,[ref]$tokens,[ref]$errors)
        if (@($errors).Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        Write-Host 'PowerShell syntax validation: PASS'
        # 8. Save unique file, then independently hash actual disk bytes.
        $path = Join-Path $env:TEMP ('AWX-001.3.4-R02-' + [guid]::NewGuid() + '.ps1')
        [IO.File]::WriteAllText($path,$configured,$encoding)
        $saved = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        if ($saved -ne $ExpectedConfiguredHash) { throw 'Saved file checksum mismatch.' }
        Write-Host 'Saved file integrity verification: PASS'
        Write-Host "Script path: $path"
        Write-Host "Saved file SHA256: $saved"
        Write-Host 'Hardware inventory execution: NOT PERFORMED'
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3.3 R02 | Windows host | $status ===" }
}
```

### AWX-001.3.4 Inventory R01 (AWX-001.1 R01)

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1 R01 | Hyper-V host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is a research finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1 R01 | Hyper-V host | $status ==="
    }
}
```

### AWX-001.3.5 Checksum-verified execution R01

```powershell
& {
    # AWX-001.3 verified execution R01 — customer adaptation.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3 Verified Execution ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3 Verified Execution | $status ===" }
}
```

### AWX-001.3.6 Expected results

Preparation BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect wrapper BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, inventory BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.

### AWX-001.3 R02 template integrity register

UTF-8 without BOM, LF, no trailing newline. These are template digests, not customer-configured digests. Independently approve configured hashes before execution; keep them private.

| Script ID | Template SHA-256 | Suggested filename |
|---|---|---|
| AWX-001.3.3 R02 | AE5BBC9AD6168387660DAD28AB6972B1A4A6455670E0E5030F7AAA2FE900D645 | AWX-001.3.3-R02.ps1 |
| AWX-001.3.4 R02 | 894EA7A8EF2BCC3C60186B823748CCCA9CEEB02F4F77A4D495C1094737D93710 | AWX-001.3.4-R02-<unique-id>.ps1 |
| AWX-001.3.5 R02 | BA2E284AA2AC49423AC87CF1218426706E9DD1A084FE019A643E2B352011BD84 | AWX-001.3.5-R02.ps1 |

Evidence and acceptance records must identify each script by exact ID/revision, source commit, template and configured digest as applicable. R01 evidence is historical and does not constitute R02 runtime validation.
