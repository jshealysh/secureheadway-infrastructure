[CmdletBinding()]
param (
    # Observed local NetBIOS name; not independent target proof.
    [string]$ComputerName = '',
    # Customer-selected bounded event review period, in days.
    $EventLookbackDays = 7
)

& {
    # AWX-001.3.4 R04 - Read-only Windows host hardware inventory.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # R04 adds independent shell and feature-state guards.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    Write-Host '=== BEGIN AWX-001.3.4 R04 | Windows host ==='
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
        } elseif ($feature.State -eq 'Disabled') {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        } else {
            throw "Unexpected Hyper-V feature state: $($feature.State). Review before continuing."
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.3.4 R04 | Windows host | $status ==="
    }
}
