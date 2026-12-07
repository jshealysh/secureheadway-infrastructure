[CmdletBinding()]
param ([string]$ComputerName = '')

& {
    # AWX-001.6 R01 - Discover Hyper-V host configuration without changing it.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.6 R01 | Windows host ==='
    try {
        # 1. Confirm shell, elevation and observed local name.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        if ([string]::IsNullOrWhiteSpace($ComputerName) -or $ComputerName -ne $env:COMPUTERNAME) {
            throw 'Missing or inconsistent observed local computer name.'
        }
        Write-Host 'Target, shell and elevation: PASS'

        # 2. Proposed planning inputs only; these do not authorize provisioning.
        $target = 'ubuntu-awx-02'
        $ramGiB = 12
        $diskGiB = 120
        $vcpu = 4
        Import-Module Hyper-V -ErrorAction Stop
        $hostInfo = Get-VMHost
        $system = Get-CimInstance Win32_ComputerSystem
        $os = Get-CimInstance Win32_OperatingSystem
        $vms = @(Get-VM)
        $switches = @(Get-VMSwitch)
        if ($null -eq $hostInfo -or $system.HypervisorPresent -ne $true) {
            throw 'Active local Hyper-V host not established.'
        }

        # 3. Discover defaults and allocation range; do not assume these are final paths.
        $hostInfo | Select-Object VirtualMachinePath, VirtualHardDiskPath,
            MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
        foreach ($path in @($hostInfo.VirtualMachinePath,$hostInfo.VirtualHardDiskPath)) {
            if ([string]::IsNullOrWhiteSpace($path)) { throw 'Missing default storage path.' }
            Write-Host "Default path exists: $(Test-Path -LiteralPath $path -PathType Container) | $path"
        }
        $min = [string]$hostInfo.MacAddressMinimum
        $max = [string]$hostInfo.MacAddressMaximum
        if ($min -notmatch '^[0-9A-Fa-f]{12}$' -or $max -notmatch '^[0-9A-Fa-f]{12}$' -or
            [Convert]::ToInt64($min,16) -gt [Convert]::ToInt64($max,16)) {
            throw 'Invalid Hyper-V MAC allocation range.'
        }
        Write-Host 'MAC allocation range: PASS'

        # 4. Report disk, partition and volume mapping for administrator placement review.
        # Free space on different volumes is not pooled; no write-access test is performed.
        Get-Disk | Select-Object Number,FriendlyName,HealthStatus,OperationalStatus,
            @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} | Format-Table -AutoSize | Out-Host
        Get-Partition | Select-Object DiskNumber,PartitionNumber,DriveLetter,AccessPaths |
            Format-List | Out-Host
        $volumes = @(Get-Volume)
        $volumes | Select-Object DriveLetter,FileSystem,HealthStatus,
            @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
            @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} | Format-Table -AutoSize | Out-Host
        Write-Host "Proposed disk capacity GiB: $diskGiB (80 OS + 40 database; excludes overhead)"

        # 5. Discover switches and physical adapters. Compare interface descriptions manually.
        # SET/teamed adapters may require additional association review.
        $switches | Select-Object Name,SwitchType,AllowManagementOS,
            NetAdapterInterfaceDescription,NetAdapterInterfaceDescriptions | Format-List | Out-Host
        Get-NetAdapter -Physical | Select-Object Name,InterfaceDescription,Status,LinkSpeed |
            Format-Table -AutoSize | Out-Host
        $external = @($switches | Where-Object SwitchType -eq 'External')
        Write-Host "External switch count: $($external.Count)"

        # 6. Report existing VM resource allocations and assigned adapter MAC addresses.
        # These MACs do not establish uniqueness across the physical LAN.
        $vms | Select-Object Name,State,Generation,ProcessorCount,DynamicMemoryEnabled,
            @{n='StartupRAMGiB';e={$_.MemoryStartup / 1GB}},
            @{n='AssignedRAMGiB';e={$_.MemoryAssigned / 1GB}} | Format-Table -AutoSize | Out-Host
        foreach ($vm in $vms) {
            Get-VMNetworkAdapter -VM $vm | Select-Object VMName,Name,SwitchName,MacAddress,
                DynamicMacAddressEnabled | Format-Table -AutoSize | Out-Host
        }
        if (@($vms | Where-Object Name -eq $target).Count -gt 0) {
            throw 'Proposed VM name already exists; do not overwrite or reuse.'
        }
        Write-Host 'Proposed VM name available in local inventory: PASS'

        # 7. Assess a point-in-time resource snapshot, not a reservation.
        # Startup totals are illustrative, not maximum dynamic memory requirements.
        $free = [double]$os.FreePhysicalMemory / 1MB
        $installed = [double]$system.TotalPhysicalMemory / 1GB
        $startup = [double](($vms | Measure-Object MemoryStartup -Sum).Sum) / 1GB
        Write-Host "Installed RAM GiB: $([math]::Round($installed,2))"
        Write-Host "Available RAM GiB: $([math]::Round($free,2))"
        Write-Host "Existing VM startup RAM GiB: $startup"
        Write-Host "Combined proposed startup RAM GiB: $($startup + $ramGiB)"
        Write-Host "Remaining available RAM after proposed VM GiB: $([math]::Round($free - $ramGiB,2))"
        Write-Host "Logical processors: $($system.NumberOfLogicalProcessors); proposed vCPU: $vcpu"
        if ($free -le $ramGiB -or $system.NumberOfLogicalProcessors -lt $vcpu) {
            throw 'Insufficient current memory or processor capacity for proposed VM.'
        }
        if ($startup + $ramGiB -gt $installed) {
            Write-Host 'Concurrent workload restriction: REQUIRED'
        }
        # 8. Final placement, external switch, headroom, IP and MAC approval are manual gates.
        # Missing external switch is a readiness blocker, not permission to create one.
        if ($external.Count -eq 0) { throw 'No external virtual switch; separate configuration approval required.' }
        Write-Host 'Host configuration collection: PASS'
        Write-Host 'Final storage, network identity and resource placement review: REQUIRED'
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.6 R01 | Windows host | $status ==="
    }
}
