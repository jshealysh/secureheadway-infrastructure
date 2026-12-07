[CmdletBinding()]
param ([string]$ComputerName = '')

& {
    # AWX-001.4 R01 - Read-only hardware virtualization verification.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.4 R01 | Windows host ==='
    try {
        # 1. Validate execution environment and observed local identity.
        # Administrator must independently confirm the physical host.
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

        # 2. Collect processor capabilities, active hypervisor and feature state.
        # All processor instances must be evaluated on a fresh host.
        $system = Get-CimInstance -ClassName Win32_ComputerSystem
        $cpu = @(Get-CimInstance -ClassName Win32_Processor)
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        if ($cpu.Count -eq 0 -or $null -eq $system.HypervisorPresent) {
            throw 'Missing processor or hypervisor evidence.'
        }
        $system | Select-Object Manufacturer, Model, HypervisorPresent | Format-List | Out-Host
        $cpu | Select-Object Name, Architecture, AddressWidth, VirtualizationFirmwareEnabled,
            SecondLevelAddressTranslationExtensions, VMMonitorModeExtensions | Format-List | Out-Host
        $os = Get-CimInstance -ClassName Win32_OperatingSystem
        Write-Host "DEP available: $($os.DataExecutionPrevention_Available)"
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        foreach ($p in $cpu) {
            if ($p.Architecture -ne 9 -or $p.AddressWidth -ne 64) {
                throw 'Expected x64 processor and 64-bit address width.'
            }
        }
        if ($os.DataExecutionPrevention_Available -ne $true) {
            throw 'Hardware DEP availability not established.'
        }

        # 3. Existing active Hyper-V: processor flags can be masked.
        # Require local Hyper-V management and running VM management service.
        # Do not start a VM or claim guest execution was tested.
        if ($system.HypervisorPresent -eq $true) {
            if ($feature.State -ne 'Enabled') {
                throw 'Active hypervisor without enabled full Hyper-V; review manually.'
            }
            $service = Get-Service -Name vmms
            $service | Select-Object Name, Status | Format-List | Out-Host
            if ($service.Status -ne 'Running') { throw 'Hyper-V management service not running.' }
            $hostInfo = Get-VMHost
            if ($null -eq $hostInfo) { throw 'Local Hyper-V host query returned no evidence.' }
            Write-Host 'Path: existing active Hyper-V'
            Write-Host 'Local Hyper-V management query: PASS'
            Write-Host 'Processor virtualization flags: not independently assessed under active hypervisor'
        }
        # 4. Fresh host: require affirmative firmware, SLAT and monitor evidence.
        # Enabled but inactive Hyper-V is not treated as a fresh installation.
        elseif ($system.HypervisorPresent -eq $false -and $feature.State -eq 'Disabled') {
            foreach ($p in $cpu) {
                if ($p.VirtualizationFirmwareEnabled -ne $true -or
                    $p.SecondLevelAddressTranslationExtensions -ne $true -or
                    $p.VMMonitorModeExtensions -ne $true) {
                    throw 'Hardware or firmware virtualization prerequisite not established.'
                }
            }
            Write-Host 'Path: fresh host without active hypervisor'
            Write-Host 'Processor virtualization prerequisites: PASS'
        } else {
            throw 'Unexpected or inactive Hyper-V state; review before proceeding.'
        }
        # 5. PASS is scoped to the selected path, not overall host readiness.
        Write-Host 'Hardware virtualization verification: PASS'
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.4 R01 | Windows host | $status ==="
    }
}
