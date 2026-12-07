[CmdletBinding()]
param ([string]$ComputerName = '')

& {
    # AWX-001.5 R01 - Verify installed Hyper-V components without changing them.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.5 R01 | Windows host ==='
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

        # 2. Query servicing state. Pending restarts block this installation gate.
        $cbs = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
        $wu = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
        Write-Host "CBS restart indicator: $cbs"
        Write-Host "Windows Update restart indicator: $wu"
        if ($cbs -or $wu) { throw 'Servicing restart pending; review before proceeding.' }

        # 3. Require the platform and PowerShell management components.
        # The graphical management client is reported but not required for automation.
        $required = @('Microsoft-Hyper-V-All','Microsoft-Hyper-V-Hypervisor',
            'Microsoft-Hyper-V-Services','Microsoft-Hyper-V-Management-PowerShell')
        $features = @(Get-WindowsOptionalFeature -Online)
        foreach ($name in $required) {
            $match = @($features | Where-Object FeatureName -eq $name)
            if ($match.Count -ne 1) { throw "Missing or ambiguous feature: $name" }
            Write-Host "$name : $($match[0].State)"
            if ($match[0].State -ne 'Enabled') {
                throw "Required feature not enabled: $name. Review installation instructions; no changes performed."
            }
        }
        $features | Where-Object FeatureName -eq 'Microsoft-Hyper-V-Management-Clients' |
            Select-Object FeatureName, State | Format-List | Out-Host
        Write-Host 'Required Hyper-V components: PASS'

        # 4. Confirm the active hypervisor and management service.
        if ((Get-CimInstance Win32_ComputerSystem).HypervisorPresent -ne $true) {
            throw 'Active hypervisor not established.'
        }
        $service = Get-Service -Name vmms
        if ($service.Status -ne 'Running') { throw 'VM management service not running.' }
        Write-Host 'Hypervisor and VM management service: PASS'

        # 5. Import the installed module and test read-only local management queries.
        # An empty VM or switch inventory is valid on a new host.
        Import-Module Hyper-V -ErrorAction Stop
        foreach ($name in @('Get-VMHost','Get-VM','Get-VMSwitch','New-VM','New-VHD','Add-VMHardDiskDrive')) {
            $null = Get-Command -Name $name -Module Hyper-V -ErrorAction Stop
        }
        if ($null -eq (Get-VMHost)) { throw 'Local host query returned no evidence.' }
        $vms = @(Get-VM)
        $switches = @(Get-VMSwitch)
        Write-Host "VM inventory count: $($vms.Count)"
        Write-Host "Virtual switch inventory count: $($switches.Count)"
        Write-Host 'Hyper-V PowerShell management: PASS'
        # No VM creation, feature enablement, service restart or host restart.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.5 R01 | Windows host | $status ==="
    }
}
