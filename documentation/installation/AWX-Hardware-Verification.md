# AWX Hardware Verification

Customer-facing prerequisite guide. No existing AWX VM is required. Run on the intended physical Windows host, not inside a guest. These procedures are read-only. Configure the host IPv4 placeholder, review and hash the resulting script before execution. Initial inventory is required; event investigation is optional. Do not publish private outputs.

## Customer hardware verification guidance

These procedures are read-only and intended for customer use. Replace the host IPv4 placeholder with an address assigned to the intended physical host before approving and hashing the customer-specific script. Run the initial inventory first. Use the optional event investigation only when needed. Review Windows edition, virtualization, available memory, disk capacity and reported device health against planned workloads. A running hypervisor can mask firmware capability fields. A collection PASS is not a hardware health certification. Historical events require context; unresolved instability should block dependent installation. Keep actual customer outputs and troubleshooting history private. Do not publish unique device identifiers, event counts or customer-specific incident details. The scripts below are customer-adapted revisions of the research procedures, not claims of exact executed bytes.

## AWX-001.1 R01 — Windows host research (2026-12-06)

Customer hardware inventory procedure. Target the customer's physical Hyper-V host; elevated Windows PowerShell. Read-only inventory; no changes or restart. Prerequisites: administrative access, supported Windows host, CIM/storage/network/event cmdlets; Hyper-V cmdlets when enabled. Seven-day event window and first 30 matching events are proposed research defaults. Review output privately; redact infrastructure identifiers and sensitive information before public evidence publication. Script is a review candidate, not execution-authorized. Static review only; PowerShell runtime syntax and behavior not independently tested here.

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

Expected: BEGIN/END markers and collection PASS, or terminating error and FAIL. Independently review host identity, OS edition, virtualization capability (masked fields possible), RAM and disk headroom, hardware event patterns and Hyper-V inventory. PASS does not certify hardware health. No events is not proof of stability. Do not proceed on unresolved hardware issues or collection failure. No new VM configuration approved. Obtain explicit execution approval after script review.

## AWX-001.1.1 R01 — Hardware event investigation

Optional customer diagnostic procedure for investigating historical corrected hardware errors and unexpected restarts. Run only when initial inventory indicates further investigation is useful. Target the customer's physical Hyper-V host using elevated Windows PowerShell. No changes or restart. Requires event log access and PnpDevice cmdlets. Static review only; runtime validation and execution approval are separate. Capture the extracted script checksum before execution. Keep actual event records and unique device identifiers private.

```powershell
& {
    # AWX-001.1.1 R01 — Historical hardware event investigation.
    # Run on the physical Windows Hyper-V host in elevated PowerShell.
    # Purpose: identify event timing and reported PCIe identifiers.
    # No drivers, devices, logs, services or VM settings are modified.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $LookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1.1 R01 | Hyper-V host ==='
    try {
        # SECTION 1 — Confirm identity and privileges before collecting data.
        # An inventory error or unexpected target must stop the procedure.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        if (-not (Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Unexpected host identity.'
        }
        Write-Host 'Target and elevation: PASS'
        # Use one fixed collection interval for both event providers.
        $end = Get-Date
        $start = $end.AddDays(-$LookbackDays)
        Write-Host ("Window UTC: {0:o} through {1:o}" -f $start.ToUniversalTime(), $end.ToUniversalTime())

        # SECTION 2 — Collect specific event types from the System log.
        # NoMatchingEventsFound means an empty result, not a query failure.
        # All other errors terminate the investigation.
        function Read-HardwareEvents {
            param([string]$Provider, [int]$EventId)
            $queryErrors = @()
            $records = @(Get-WinEvent -FilterHashtable @{
                LogName='System'; ProviderName=$Provider; Id=$EventId
                StartTime=$start; EndTime=$end
            } -ErrorAction SilentlyContinue -ErrorVariable queryErrors)
            if (@($queryErrors | Where-Object {
                $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
            }).Count -gt 0) {
                throw "Event query failed: $Provider / $EventId"
            }
            $records
        }
        $whea = @(Read-HardwareEvents 'Microsoft-Windows-WHEA-Logger' 17)
        $power = @(Read-HardwareEvents 'Microsoft-Windows-Kernel-Power' 41)
        # SECTION 3 — Report counts, date distribution and exact time bounds.
        # UTC avoids ambiguity caused by local time zones or daylight saving.
        foreach ($group in @(@{Name='WHEA 17'; Records=$whea}, @{Name='Kernel-Power 41'; Records=$power})) {
            Write-Host ("{0}: {1} records" -f $group.Name,$group.Records.Count)
            if ($group.Records.Count -gt 0) {
                $ordered = @($group.Records | Sort-Object TimeCreated)
                Write-Host ("First UTC: {0:o}" -f $ordered[0].TimeCreated.ToUniversalTime())
                Write-Host ("Last UTC: {0:o}" -f $ordered[-1].TimeCreated.ToUniversalTime())
                $ordered | Group-Object {$_.TimeCreated.ToUniversalTime().ToString('yyyy-MM-dd')} |
                    Select-Object Name,Count | Format-Table -AutoSize | Out-Host
            }
        }
        # SECTION 4 — Extract only named PCIe fields from event XML.
        # Field availability varies by provider schema. Missing fields remain
        # blank rather than being guessed. Do not emit raw event payloads.
        $fields = @('ErrorSource','PortType','Segment','Bus','Device','Function',
            'SecondaryBus','SecondaryDevice','SecondaryFunction','VendorID','DeviceID',
            'ClassCode','PrimaryDeviceName','SecondaryDeviceName')
        $rows = @(foreach ($event in $whea) {
            [xml]$xml = $event.ToXml()
            $data = @{}
            foreach ($node in $xml.Event.EventData.Data) {
                $data[[string]$node.Name] = [string]$node.'#text'
            }
            $row = [ordered]@{UTC=$event.TimeCreated.ToUniversalTime().ToString('o')}
            foreach ($field in $fields) { $row[$field] = $data[$field] }
            [pscustomobject]$row
        })
        # Group identical reported hardware identifiers, not timestamps.
        # A root port identifier does not prove which downstream device failed.
        $rows | Group-Object -Property $fields | ForEach-Object {
            $first = $_.Group[0]
            $summary = [ordered]@{Count=$_.Count}
            foreach ($field in $fields) { $summary[$field] = $first.$field }
            [pscustomobject]$summary
        } | Format-List | Out-Host
        # SECTION 5 — Inventory present PCI devices for manual correlation.
        # Instance IDs and location paths may identify private hardware.
        # Review locally and redact unique identifiers before publication.
        Get-PnpDevice -PresentOnly | Where-Object InstanceId -like 'PCI\*' |
            Select-Object Class,FriendlyName,Status,InstanceId |
            Format-List | Out-Host
        # SECTION 6 — List unexpected restart records for timing correlation.
        # Event 41 records detection at restart, not necessarily crash time.
        $power | Sort-Object TimeCreated | Select-Object @{
            n='UTC';e={$_.TimeCreated.ToUniversalTime().ToString('o')}
        },Id | Format-Table -AutoSize | Out-Host
        # PASS means collection completed, not that hardware is healthy.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1.1 R01 | Hyper-V host | $status ==="
    }
}
```

Expected: collection PASS or terminating FAIL. Independently assess event time bounds, reported PCI identifiers, possible device correlation and recurrence after any customer-confirmed corrective action. No event or device status proves hardware stability; no root cause inferred from root-port identity alone. Stop dependent work on unresolved readiness concerns.

## AWX-001.3 — Host hardware health verification (proposed review procedure)

Reuse AWX-001.1 inventory when sufficiently recent and repeat it after material host maintenance or configuration changes. No existing VM required. Optional AWX-001.1.1 is only for investigation when warranted. Run elevated Windows PowerShell on the intended physical host; configure and approve customer-specific IP, extract and hash exact configured script before execution. No hardware stress tests, driver changes, restarts or VM changes authorized.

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
