[CmdletBinding()]
param (
    # Caller discovers the local Windows NetBIOS name; this is not independent target proof.
    # Optional binding prevents automatic mandatory-parameter prompts.
    # Missing or invalid values terminate inside the guarded body.
    [string]$ComputerName = ''
)

& {
    # R05: map output to customer verification IDs; retain R04 checks.
    # Manual readiness is not established by automated execution.
    # R01 OS checks retained; no installation or servicing changes.
    # AWX-001.2 R05 - Read-only Windows OS prerequisite inventory.
    # Execute on the intended physical host, not in an Ubuntu guest.
    # No existing Hyper-V installation or VM is required.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.2 R05 | Windows host ==='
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
        Write-Host 'OS-V02: PASS - Administrative privileges.'
        Write-Host 'OS-V03: PASS - Windows PowerShell compatibility.'

        # Compare the observed Windows computer name with the local machine.
        # Consistency check only; administrator must confirm physical identity.
        if ([string]::IsNullOrWhiteSpace($ComputerName) -or
            $ComputerName -ne $env:COMPUTERNAME) {
            throw 'Unexpected Windows host computer name.'
        }
        Write-Host "OS-V01: MANUAL - Confirm intended physical host: $ComputerName (Settings > System > About)."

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
        Write-Host 'OS-V04: PASS - Windows 11 workstation family.'
        Write-Host "OS-V05: PASS - Edition: $($cv.EditionID)."
        Write-Host 'OS-V06: MANUAL - Verify current Microsoft servicing lifecycle for the reported edition and release.'
        # 3. Verify x86-64 architecture for the planned amd64 Ubuntu guest.
        # Win32_Processor Architecture 9 means x64; 64-bit alone could be ARM64.
        $cpu = @(Get-CimInstance Win32_Processor)
        if ($cpu.Count -eq 0 -or @($cpu | Where-Object Architecture -ne 9).Count -gt 0 -or
            -not [Environment]::Is64BitOperatingSystem) {
            throw 'An x86-64 Windows host is required by this guide.'
        }
        Write-Host 'OS-V07: PASS - x86-64 architecture.'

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

        Write-Host "OS-V08: PASS - Hyper-V state: $($feature.State)."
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
        Write-Host 'OS-V09: PASS - Neither checked servicing restart indicator is present.'
        Write-Host 'OS-V10: MANUAL - Check Settings > Windows Update and compare installed build with Microsoft release information.'
        Write-Host 'OS-V11: PENDING - Complete OS-V01, OS-V06 and OS-V10 before continuing.'
        Write-Host 'SCRIPT EXECUTION: PASS'
        Write-Host 'HOST READINESS: MANUAL VERIFICATION REQUIRED'
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.2 R05 | Windows host | $status ==="
    }
}
