<#
.SYNOPSIS
    Verifies native Windows installation capabilities.

.DESCRIPTION
    Secure Headway AWX Installation Procedure

    Procedure: AWX-002.2.2
    Revision:  R01

    Verifies the native Windows software capabilities required
    to prepare Ubuntu installation media and provision a
    Hyper-V virtual machine.

    Discovers existing Git for Windows installation candidates
    without executing, installing or upgrading Git.

    This procedure does not:
        - Install software.
        - Modify persistent Windows configuration.
        - Create ISO images.
        - Create or modify virtual machines.
        - Modify Git or GnuPG configuration.

.PARAMETER ComputerName
    Expected NetBIOS name of the Windows Hyper-V host.

    Obtain this value using:

        $env:COMPUTERNAME

    The customer caller automatically discovers this value.

.NOTES
    Supported execution environment:
        Windows PowerShell 5.1 Desktop
        64-bit process
        Elevated administrative privileges

    PowerShell 7 compatibility testing is deferred until
    completion of the AWX implementation.

    Git discovery does not establish software authenticity
    or compatibility. Those checks are performed separately.

.EXAMPLE
    .\AWX-002.2.2-R01.ps1 -ComputerName $env:COMPUTERNAME

    Normal customer execution uses the verified invocation
    script and customer caller published in the runbook.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$ComputerName
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# SECTION 1 - Initialize execution state.
# Each check starts as NOT EXECUTED and passes only after verification.
$StartTime = Get-Date
$Status = 'FAIL'
$Results = [ordered]@{
    'WIN-V01' = 'NOT EXECUTED'
    'WIN-V02' = 'NOT EXECUTED'
    'WIN-V03' = 'NOT EXECUTED'
    'WIN-V04' = 'NOT EXECUTED'
    'WIN-V05' = 'NOT EXECUTED'
    'WIN-V06' = 'NOT EXECUTED'
    'WIN-V07' = 'NOT EXECUTED'
    'WIN-V08' = 'NOT EXECUTED'
    'WIN-V09' = 'NOT EXECUTED'
    'WIN-V10' = 'NOT EXECUTED'
}
$CurrentCheck = $null
$ExecutionError = $null
# Initialize COM references before protected execution.
$FileSystemImage = $null
$ImageRoot = $null
$CleanupErrors = @()
$CleanupStatus = 'NOT REQUIRED'
$GitDiscoveryStatus = 'NOT EVALUATED'

# SECTION 2 - Supporting functions.
function Write-VerificationPass {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Identifier,
        [Parameter(Mandatory = $true)]
        [string]$Description
    )
    $Results[$Identifier] = 'PASS'
    Write-Host "[PASS] $Identifier - $Description"
}

function Get-GitRegistryCandidates {
    <#
    .SYNOPSIS
        Discovers registered Git installation locations.
    .DESCRIPTION
        Examines machine-wide and current-user registry
        locations without modifying registry contents.
        Registry values are discovery information, not proof
        of authenticity. No discovered executable is executed.
    #>
    $RegistryPaths = @(
        'HKLM:\SOFTWARE\GitForWindows'
        'HKLM:\SOFTWARE\WOW6432Node\GitForWindows'
        'HKCU:\SOFTWARE\GitForWindows'
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1'
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1'
    )
    foreach ($RegistryPath in $RegistryPaths) {
        # Missing registry keys are expected.
        if (-not (Test-Path -LiteralPath $RegistryPath)) { continue }
        $RegistryEntry = Get-ItemProperty -LiteralPath $RegistryPath -ErrorAction Stop
        # Inspect property existence explicitly for strict mode.
        foreach ($PropertyName in @('InstallPath', 'InstallLocation')) {
            $Property = $RegistryEntry.PSObject.Properties[$PropertyName]
            if ($null -eq $Property) { continue }
            $InstallPath = [string]$Property.Value
            if ([string]::IsNullOrWhiteSpace($InstallPath)) { continue }
            # Expand environment variables and reject relative paths.
            $InstallPath = [Environment]::ExpandEnvironmentVariables(
                $InstallPath.Trim().Trim('"')
            )
            if (-not [IO.Path]::IsPathRooted($InstallPath)) { continue }
            Join-Path $InstallPath 'cmd\git.exe'
        }
    }
}

# SECTION 3 - Begin verification.
Write-Host ''
Write-Host '=== BEGIN AWX-002.2.2 R01 | Windows host ==='
Write-Host "Start time: $StartTime"

try {
    # WIN-V01 - Verify platform and expected host.
    # The comparison does not independently prove physical identity.
    $CurrentCheck = 'WIN-V01'
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
        throw 'A Windows operating system is required.'
    }
    if (
        [string]::IsNullOrWhiteSpace($env:COMPUTERNAME) -or
        $env:COMPUTERNAME -ne $ComputerName
    ) {
        throw 'Execution host does not match expected name.'
    }
    Write-Host "Computer name: $env:COMPUTERNAME"
    Write-Host "Operating system: $([Environment]::OSVersion)"
    Write-VerificationPass $CurrentCheck 'Windows platform and expected host verified.'

    # WIN-V02 - Restrict execution to the validated shell.
    $CurrentCheck = 'WIN-V02'
    if (
        $PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess
    ) {
        throw 'Use 64-bit Windows PowerShell 5.1.'
    }
    Write-Host "PowerShell: $($PSVersionTable.PSVersion)"
    Write-Host "Edition: $($PSVersionTable.PSEdition)"
    Write-Host "64-bit process: $([Environment]::Is64BitProcess)"
    Write-VerificationPass $CurrentCheck 'Supported PowerShell environment verified.'

    # WIN-V03 - Verify elevation, not just group membership.
    $CurrentCheck = 'WIN-V03'
    $Identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $Principal = New-Object Security.Principal.WindowsPrincipal($Identity)
        if (-not $Principal.IsInRole(
            [Security.Principal.WindowsBuiltInRole]::Administrator
        )) {
            throw 'Elevated PowerShell is required.'
        }
    }
    finally { $Identity.Dispose() }
    Write-VerificationPass $CurrentCheck 'Administrative privileges verified.'

    # WIN-V04 - Discover required Hyper-V cmdlets.
    # No VM creation or modification commands are executed.
    $CurrentCheck = 'WIN-V04'
    Import-Module Hyper-V -ErrorAction Stop
    $RequiredHyperVCommands = @(
        'Get-VMHost'
        'Get-VM'
        'Get-VMSwitch'
        'New-VM'
        'Set-VM'
        'Set-VMProcessor'
        'Set-VMMemory'
        'New-VHD'
        'Add-VMHardDiskDrive'
        'Get-VMHardDiskDrive'
        'Add-VMDvdDrive'
        'Get-VMDvdDrive'
        'Set-VMDvdDrive'
        'Set-VMFirmware'
        'Get-VMFirmware'
        'Get-VMNetworkAdapter'
        'Set-VMNetworkAdapter'
        'Connect-VMNetworkAdapter'
        'Start-VM'
    )
    foreach ($CommandName in $RequiredHyperVCommands) {
        $null = Get-Command -Name $CommandName -Module Hyper-V -ErrorAction Stop
        Write-Host "Available: $CommandName"
    }
    # Confirm the local management service responds.
    $null = Hyper-V\Get-VMHost -ErrorAction Stop
    Write-VerificationPass $CurrentCheck 'Required Hyper-V management capabilities available.'

    # WIN-V05 - Verify Windows-native curl, HTTPS and Largefile.
    # Explicit path avoids aliases and arbitrary PATH entries.
    # Version query does not perform a network request.
    $CurrentCheck = 'WIN-V05'
    $CurlPath = Join-Path $env:SystemRoot 'System32\curl.exe'
    if (-not (Test-Path -LiteralPath $CurlPath -PathType Leaf)) {
        throw 'Windows-native curl.exe was not found.'
    }
    $CurlOutput = @(& $CurlPath --version)
    $CurlExitCode = $LASTEXITCODE
    if ($CurlExitCode -ne 0) {
        throw "curl version query failed: $CurlExitCode"
    }
    $ProtocolLine = @($CurlOutput | Where-Object { $_ -match '^Protocols:' })
    $FeatureLine = @($CurlOutput | Where-Object { $_ -match '^Features:' })
    if ($ProtocolLine.Count -ne 1 -or $ProtocolLine[0] -notmatch '\bhttps\b') {
        throw 'curl HTTPS capability was not established.'
    }
    if ($FeatureLine.Count -ne 1 -or $FeatureLine[0] -notmatch '\bLargefile\b') {
        throw 'curl Largefile capability was not established.'
    }
    Write-Host "curl path: $CurlPath"
    $CurlOutput | Out-Host
    Write-VerificationPass $CurrentCheck 'Windows-native curl, HTTPS and Largefile verified.'

    # WIN-V06 - SHA-256 known-value test for UTF-8 "abc".
    # Use an in-memory stream; no test file is created.
    $CurrentCheck = 'WIN-V06'
    $null = Get-Command -Name Get-FileHash -Module Microsoft.PowerShell.Utility -ErrorAction Stop
    $ExpectedHash = 'BA7816BF8F01CFEA414140DE5DAE2223' +
        'B00361A396177A9CB410FF61F20015AD'
    $TestBytes = [Text.Encoding]::UTF8.GetBytes('abc')
    $TestStream = [IO.MemoryStream]::new($TestBytes)
    try {
        $ActualHash = (Microsoft.PowerShell.Utility\Get-FileHash -InputStream $TestStream -Algorithm SHA256).Hash
    }
    finally { $TestStream.Dispose() }
    if ($ActualHash -ne $ExpectedHash) {
        throw 'SHA-256 known-value calculation mismatch.'
    }
    Write-Host "Expected SHA256: $ExpectedHash"
    Write-Host "Actual SHA256:   $ActualHash"
    Write-VerificationPass $CurrentCheck 'SHA-256 known-value calculation verified.'

    # WIN-V07 - Authenticode cmdlet availability only.
    # Actual installer signature and publisher checks occur later.
    $CurrentCheck = 'WIN-V07'
    $null = Get-Command -Name Get-AuthenticodeSignature -Module Microsoft.PowerShell.Security -ErrorAction Stop
    Write-VerificationPass $CurrentCheck 'Authenticode verification cmdlet available.'

    # WIN-V08 - Activate an in-memory IMAPI COM object.
    # No ISO is generated or written to disk.
    $CurrentCheck = 'WIN-V08'
    $FileSystemImage = New-Object -ComObject IMAPI2FS.MsftFileSystemImage
    if (
        $null -eq $FileSystemImage -or
        -not [Runtime.InteropServices.Marshal]::IsComObject($FileSystemImage)
    ) {
        throw 'IMAPI COM activation failed.'
    }
    Write-VerificationPass $CurrentCheck 'IMAPI 2.0 file-system image interface available.'

    # WIN-V09 - Verify ISO9660 (1) and Joliet (2), combined 3.
    # Configure only the temporary in-memory object.
    $CurrentCheck = 'WIN-V09'
    $RequiredFileSystems = 3
    $SupportedFileSystems = [int]$FileSystemImage.FileSystemsSupported
    if (($SupportedFileSystems -band $RequiredFileSystems) -ne $RequiredFileSystems) {
        throw 'Required IMAPI filesystems are unavailable.'
    }
    $FileSystemImage.FileSystemsToCreate = $RequiredFileSystems
    $FileSystemImage.VolumeName = 'CIDATA'
    $FileSystemImage.SessionStartBlock = 0
    $ImageRoot = $FileSystemImage.Root
    if (
        [int]$FileSystemImage.FileSystemsToCreate -ne 3 -or
        $FileSystemImage.VolumeName -ne 'CIDATA' -or
        [int]$FileSystemImage.SessionStartBlock -ne 0 -or
        $null -eq $ImageRoot
    ) {
        throw 'IMAPI configuration verification failed.'
    }
    Write-Host "Supported filesystems: $SupportedFileSystems"
    Write-Host 'Configured filesystems: 3'
    Write-Host 'Configured volume label: CIDATA'
    Write-Host 'Session start block: 0'
    Write-VerificationPass $CurrentCheck 'ISO9660, Joliet and CIDATA configuration verified.'

    # WIN-V10 - Discover Git candidates without executing them.
    # Search standard directories, PATH and registry.
    $CurrentCheck = 'WIN-V10'
    $GitCandidates = @()
    if ($env:ProgramFiles) {
        $GitCandidates += Join-Path $env:ProgramFiles 'Git\cmd\git.exe'
    }
    if (${env:ProgramFiles(x86)}) {
        $GitCandidates += Join-Path ${env:ProgramFiles(x86)} 'Git\cmd\git.exe'
    }
    if ($env:LOCALAPPDATA) {
        $GitCandidates += Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe'
    }
    $GitCommands = @(Get-Command -Name git.exe -CommandType Application -All -ErrorAction SilentlyContinue)
    foreach ($GitCommand in $GitCommands) {
        $GitCandidates += $GitCommand.Source
    }
    $GitCandidates += @(Get-GitRegistryCandidates)
    # Remove empty, duplicate and nonexistent candidate paths.
    $ExistingGitCandidates = @(
        $GitCandidates |
            Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
            Sort-Object -Unique |
            Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }
    )
    Write-Host "Git candidate count: $($ExistingGitCandidates.Count)"
    if ($ExistingGitCandidates.Count -eq 0) {
        $GitDiscoveryStatus = 'NOT DETECTED'
        Write-Host 'Git for Windows candidate not detected.'
        Write-Host 'Follow conditional acquisition instructions.'
    }
    else {
        $GitDiscoveryStatus = 'CANDIDATE DETECTED - COMPATIBILITY PENDING'
        foreach ($GitCandidate in $ExistingGitCandidates) {
            Write-Host "Git candidate: $GitCandidate"
        }
        if ($ExistingGitCandidates.Count -gt 1) {
            Write-Host 'Multiple candidate paths detected.'
            Write-Host 'Identify the intended installation.'
        }
        Write-Host 'Authenticity and compatibility remain pending.'
    }
    Write-VerificationPass $CurrentCheck 'Git discovery completed.'
    $CurrentCheck = $null
}
catch {
    # Preserve the original error for reporting and propagation.
    $ExecutionError = $_
    if ($null -ne $CurrentCheck) {
        $Results[$CurrentCheck] = 'FAIL'
        Write-Host "[FAIL] $CurrentCheck - $($_.Exception.Message)"
    }
    else { Write-Host "[FAIL] $($_.Exception.Message)" }
}
finally {
    # SECTION 4 - Release COM references in reverse acquisition order.
    # Each cleanup is independently guarded.
    if ($null -ne $ImageRoot -or $null -ne $FileSystemImage) {
        $CleanupStatus = 'PASS'
    }
    if ($null -ne $ImageRoot) {
        try {
            if ([Runtime.InteropServices.Marshal]::IsComObject($ImageRoot)) {
                $null = [Runtime.InteropServices.Marshal]::FinalReleaseComObject($ImageRoot)
            }
        }
        catch { $CleanupErrors += "IMAPI root cleanup: $($_.Exception.Message)" }
        finally { $ImageRoot = $null }
    }
    if ($null -ne $FileSystemImage) {
        try {
            if ([Runtime.InteropServices.Marshal]::IsComObject($FileSystemImage)) {
                $null = [Runtime.InteropServices.Marshal]::FinalReleaseComObject($FileSystemImage)
            }
        }
        catch { $CleanupErrors += "IMAPI image cleanup: $($_.Exception.Message)" }
        finally { $FileSystemImage = $null }
    }
    if ($CleanupErrors.Count -gt 0) {
        $CleanupStatus = 'FAIL'
        foreach ($CleanupError in $CleanupErrors) {
            Write-Host "[FAIL] $CleanupError"
        }
    }
}

# SECTION 5 - Calculate final results only after cleanup.
$ExpectedChecks = $Results.Count
$PassedChecks = @($Results.Values | Where-Object { $_ -eq 'PASS' }).Count
$FailedChecks = @($Results.Values | Where-Object { $_ -eq 'FAIL' }).Count
$NotExecutedChecks = @($Results.Values | Where-Object { $_ -eq 'NOT EXECUTED' }).Count
if (
    $null -eq $ExecutionError -and
    $PassedChecks -eq $ExpectedChecks -and
    $FailedChecks -eq 0 -and
    $NotExecutedChecks -eq 0 -and
    $CleanupStatus -eq 'PASS'
) {
    $Status = 'PASS'
}

# SECTION 6 - Final report and failure propagation.
$EndTime = Get-Date
Write-Host ''
Write-Host '--- Individual verification results ---'
foreach ($Identifier in $Results.Keys) {
    Write-Host "$Identifier : $($Results[$Identifier])"
}
Write-Host ''
Write-Host '--- Verification summary ---'
Write-Host "Expected checks:     $ExpectedChecks"
Write-Host "Passed checks:       $PassedChecks"
Write-Host "Failed checks:       $FailedChecks"
Write-Host "Not executed checks: $NotExecutedChecks"
Write-Host "COM cleanup:         $CleanupStatus"
Write-Host "Git discovery:       $GitDiscoveryStatus"
Write-Host "Overall result:      $Status"
Write-Host "End time:            $EndTime"
Write-Host "Duration:            $($EndTime - $StartTime)"
Write-Host "=== END AWX-002.2.2 R01 | Windows host | $Status ==="
if ($Status -ne 'PASS') {
    if ($null -ne $ExecutionError) { throw $ExecutionError }
    throw 'AWX-002.2.2 capability verification failed.'
}
