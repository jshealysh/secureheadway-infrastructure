# AWX implementation research — ubuntu-awx-01

Status: approved documentation separation; research execution not authorized. Existing VM protected. Observations are not approved rebuild inputs. Use read-only, separately approved discovery; sanitize outputs. Each activity requires objective, target, complete commented script, BEGIN/END, actual output, independent review and acceptance before promoting a procedure.

## Research queue and existing evidence

| Area | Historical source (in [history](../history/AWX-Implementation-History.md)) | Required disposition |
|---|---|---|
| Host and network | A, C.5–C.12 | New VM identity, capacity, unique addressing |
| Ubuntu media | B.2–B.14 | Source/schema and seed verification |
| Storage | D.1–D.19, E.7 | Disk identity, swap sequencing, mount safety |
| Prerequisites | E.1–E.12 | Approved settings and independent gates |
| K3s | F.1–F.4.17 | Existing evidence only; seven findings remain |
| K3s provenance | F.5 and F.5.1 | Next research AWX-012C.3.6.4.1, NOT AUTHORIZED |
| Operator/application | Sections 8–9 | Exact manifests, compatibility and access |
| Recovery/controller | Sections 10–12 | Persistence, backup/restore and smoke test |

## Next research procedure

AWX-012C.3.6.4.1: official release, Linux amd64, Ubuntu/kernel and AWX compatibility, immutable installer source and trust evidence. Research only; no artifact downloads, VM changes or installation. Preserve F.5 P01–P08 and F.5.1 sequence in history as governing review inputs. Historical version/hash are not approved future inputs. F-F04 remains open. Separate approval required before research. Subsequent acquisition, independent checks and acceptance remain separately gated.

## Approved continuation — 2026-12-06

The user approved incremental customer-facing manual installation from a suitable unconfigured Windows host, targeting ubuntu-awx-02. ubuntu-awx-01 is protected research only, never an installation prerequisite. The governing DOC-SEP-001–033 requirements and execution order are in the Implementation Approach and Documentation Framework Design (2026-12-06 sections). Earlier full-migration-before-research sequencing is superseded. Start AWX-001 infrastructure planning and read-only Windows/Hyper-V host health research; publish approved installation scripts in the runbook and retrieve exact immutable revisions before execution. Record commit, revision, extracted script SHA-256, actual evidence and independent verification. Fresh-host branches not exercised remain untested. No execution authorized yet; no requirements closed. Ansible and reproducible infrastructure automation remain deferred.

## AWX-001.1 R01 — Windows host research (2026-12-06)

AWX-001 breakdown and initial architecture approved by user. Target physical Hyper-V host 172.16.0.11; elevated Windows PowerShell. Read-only inventory; no changes or restart. Prerequisites: administrative access, supported Windows host, CIM/storage/network/event cmdlets; Hyper-V cmdlets when enabled. Seven-day event window and first 30 matching events are proposed research defaults. Review output privately; redact infrastructure identifiers and sensitive information before public evidence publication. Script is a review candidate, not execution-authorized. Static review only; PowerShell runtime syntax and behavior not independently tested here.

```powershell
& {
    # AWX-001.1 R01 — Read-only Windows host research.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # This is research, not installation. No configuration is changed.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = '172.16.0.11'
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

Expected: BEGIN/END markers and collection PASS, or terminating error and FAIL. Independently review host identity, OS edition, virtualization capability (masked fields possible), RAM and disk headroom, hardware event patterns and Hyper-V inventory. PASS does not certify hardware health. No events is not proof of stability. Do not proceed on unresolved hardware issues or collection failure. No new VM configuration approved. Obtain explicit execution approval after script review.
