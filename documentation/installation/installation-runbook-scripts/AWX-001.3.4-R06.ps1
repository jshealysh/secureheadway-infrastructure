[CmdletBinding()]
param (
    # Observed local NetBIOS name; not independent target proof.
    [string]$ComputerName = '',
    # Customer-selected bounded event review period, in days.
    $EventLookbackDays = 7
)

& {
    # AWX-001.3.4 R06 - Read-only Windows host hardware inventory.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # R06 removes caller edits for host identity and event review; history records rationale.
    # Preserve required hardware health gates; event review is confirmed interactively only if needed.
    # R05 evidence-based scope remains unchanged; no comprehensive hardware certification.
    # Capacity is evaluated at AWX-001.8 against actual selected resources, not arbitrary defaults.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    Write-Host '=== BEGIN AWX-001.3.4 R06 | Windows host ==='
    $checks = [ordered]@{}
    function Record-Check($id,$state,$detail) {
        $checks[$id] = [pscustomobject]@{ State=$state; Detail=$detail }
    }
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # Local name consistency is not independent target verification.
        # Require Windows PowerShell Desktop 5.1 or later before collecting data.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Windows PowerShell 5.1 or later (Desktop edition) required.'
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        # Validate observed name and bounded integer interval without prompting.
        if ([string]::IsNullOrWhiteSpace($ComputerName) -or $ComputerName -ne $env:COMPUTERNAME) {
            throw 'Missing or inconsistent local computer name.'
        }
        if ($EventLookbackDays -isnot [int] -or $EventLookbackDays -lt 1 -or $EventLookbackDays -gt 30) {
            throw 'Lookback must be an integer from 1 through 30 days.'
        }
        Write-Host "Observed computer name: $ComputerName"
        Write-Host "Event lookback days: $EventLookbackDays"
        Write-Host 'Target and elevation: PASS'
        Record-Check HW-H01 PASS "Local NetBIOS name consistency: $ComputerName; elevation verified."
        Write-Host "INFORMATION - Verify the intended physical host in Settings > System > About > Device name. Compare it with the observed NetBIOS name ($ComputerName) and your inventory. If this is not the intended computer, stop before continuing. No script edit or acknowledgment required."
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
        $disks = @(Get-PhysicalDisk)
        $disks | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        $volumes = @(Get-Volume | Where-Object DriveType -eq 'Fixed')
        $volumes |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        $display = @(Get-CimInstance Win32_VideoController)
        $display |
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
        } elseif ($feature.State -eq 'Disabled') {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        } else {
            throw "Unexpected Hyper-V feature state: $($feature.State). Review before continuing."
        }
        # 6. Evaluate provider-reported status; missing evidence is not a pass.
        Record-Check HW-H02 PASS 'Inventory queries completed.'
        $badDisks = @($disks | Where-Object { $_.HealthStatus -ne 'Healthy' -or @($_.OperationalStatus).Count -eq 0 -or @($_.OperationalStatus | Where-Object { $_ -ne 'OK' }).Count -gt 0 })
        $badVolumes = @($volumes | Where-Object { $_.HealthStatus -ne 'Healthy' })
        if ($disks.Count -eq 0 -or $volumes.Count -eq 0 -or $badDisks.Count -gt 0 -or $badVolumes.Count -gt 0) {
            Record-Check HW-H03 'REVIEW REQUIRED' 'Missing or nonhealthy disk/volume status. Review Get-PhysicalDisk and Get-Volume; resolve storage concerns before continuing.'
        } else { Record-Check HW-H03 PASS 'Reported physical disks and fixed volumes healthy; not a comprehensive disk test.' }
        $badDisplay = @($display | Where-Object { $_.Status -ne 'OK' -or $null -eq $_.ConfigManagerErrorCode -or $_.ConfigManagerErrorCode -ne 0 })
        if ($display.Count -eq 0 -or $badDisplay.Count -gt 0) {
            Record-Check HW-H04 'REVIEW REQUIRED' 'Missing or non-OK display status. Review Device Manager > Display adapters; resolve reported issues.'
        } else { Record-Check HW-H04 PASS 'Display adapters report OK and zero device-manager errors.' }

        # Capacity planning is intentionally deferred to the existing AWX-001.8
        # gate. At this step verify inventory is usable, not workload suitability.
        $os = Get-CimInstance Win32_OperatingSystem
        $cs = Get-CimInstance Win32_ComputerSystem
        if ($os.FreePhysicalMemory -gt 0 -and $cs.TotalPhysicalMemory -gt 0 -and @($volumes | Where-Object { $_.SizeRemaining -gt 0 -and $_.Size -gt 0 -and $_.DriveLetter }).Count -gt 0) {
            Record-Check HW-H05 PASS 'Memory and usable volume capacity observed. Workload sizing and placement must pass AWX-001.8.'
        } else { Record-Check HW-H05 'REVIEW REQUIRED' 'Capacity inventory incomplete or no usable drive-letter volume with free space. Review memory and storage availability.' }

        # Do not infer root cause from provider and event ID. All matched
        # warning/error/critical events require contextual review. Ask only
        # when events exist; no pre-set confirmation flag or script edits.
        if ($relevant.Count -gt 0) {
            Write-Host "REVIEW - Relevant System events: $($relevant.Count)."
            Write-Host 'Review all matching events in Event Viewer > Windows Logs > System, including those outside the displayed sample.'
            Write-Host 'Investigate recent or recurring hardware errors and unexpected shutdowns. Do not confirm while any concern remains unresolved.'
            $eventReviewConfirmed = $false
            try {
                $answer = Read-Host 'Have all matching events for the reported interval been investigated and explained or resolved, with no unresolved or recurring concern? (Y/N; Enter = No)'
                $eventReviewConfirmed = ($answer -eq 'Y')
            } catch {
                Write-Host 'No interactive event review confirmation obtained.'
            }
            if ($eventReviewConfirmed) {
                Record-Check HW-H06 PASS 'Customer confirms all matching events investigated, explained or resolved; no unresolved or recurring concern. This is customer evidence, not automated diagnosis.'
            } else {
                Record-Check HW-H06 'REVIEW REQUIRED' "Relevant System events: $($relevant.Count). Review grouped providers/IDs in Event Viewer > Windows Logs > System. Resolve outstanding concerns and rerun the unchanged caller."
            }
        } else { Record-Check HW-H06 PASS 'No matching events in available log during selected interval; not proof of stability.' }
        $baseStates = @($checks.Values | ForEach-Object State)
        $gate = if ($baseStates -contains 'FAIL') { 'FAIL' } elseif ($baseStates -contains 'REVIEW REQUIRED') { 'REVIEW REQUIRED' } else { 'PASS' }
        Record-Check HW-H07 $gate 'Required hardware findings must be resolved before proceeding.'
        Record-Check HW-H08 $gate 'Overall hardware prerequisite assessment; workload capacity gate remains AWX-001.8.'
        Write-Host '=== WINDOWS HOST HARDWARE VERIFICATION ==='
        foreach ($id in $checks.Keys) { Write-Host "${id}: $($checks[$id].State) - $($checks[$id].Detail)" }
        # Count six primary checks; HW-H07 and HW-H08 are derived gates.
        Write-Host "Primary checks: $($baseStates.Count)"
        Write-Host "Passed: $(@($baseStates | Where-Object { $_ -eq 'PASS' }).Count); Failed: $(@($baseStates | Where-Object { $_ -eq 'FAIL' }).Count); Review required: $(@($baseStates | Where-Object { $_ -eq 'REVIEW REQUIRED' }).Count)"
        if ($gate -ne 'PASS') {
            Write-Host '=== REQUIRED CUSTOMER ACTIONS ==='
            foreach ($id in $checks.Keys) {
                if ($id -notin @('HW-H07','HW-H08') -and $checks[$id].State -ne 'PASS') { Write-Host "${id}: $($checks[$id].Detail)" }
            }
            Write-Host 'After resolving required findings, rerun AWX-001.3.5 R08. Do not clear event logs to obtain PASS.'
        }
        Write-Host "HOST READINESS: $gate"
        if ($gate -eq 'PASS') { Write-Host 'Proceed to AWX-001.4.' }
        else { Write-Host 'Do not proceed until required findings are resolved.' }
        Write-Host 'SCRIPT EXECUTION: PASS'
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.3.4 R06 | Windows host | $status ==="
    }
}
