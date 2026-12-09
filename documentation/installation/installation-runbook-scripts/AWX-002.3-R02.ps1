<#
.SYNOPSIS
Create and verify the manual AWX installation artifact directories.
.DESCRIPTION
Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64.
Missing parameters are prompted interactively. No VM or disk is created.
Existing files are preserved. Configuration contains no credentials.
#>
[CmdletBinding()]
param([string]$InstallationRoot, [string]$VMName)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$UbuntuVersion = '24.04.5'
$status = 'FAILED'
# Reject filesystem redirection and file collisions along the entire path.
function Assert-SafeDirectoryPath([string]$Path) {
    $cursor = $Path
    while ($cursor) {
        if (Test-Path -LiteralPath $cursor) {
            $item = Get-Item -LiteralPath $cursor -Force
            if (-not $item.PSIsContainer -or
                ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                throw "Not a safe ordinary directory: $cursor"
            }
        }
        $cursor = [IO.Path]::GetDirectoryName($cursor)
    }
}
# Validate a local fixed NTFS volume and a non-root absolute directory.
function Resolve-InstallationRoot([string]$Value) {
    if ($Value -notmatch '^[A-Za-z]:\\[^\\]' -or
        $Value.Substring(2) -match '[:*?"<>|]' -or
        $Value -match '(^|\\)\.{1,2}(\\|$)' -or
        $Value -match '[. ](\\|$)') {
        throw 'Enter an absolute local directory, e.g. E:\Infrastructure.'
    }
    $full = [IO.Path]::GetFullPath($Value).TrimEnd('\')
    foreach ($part in $full.Substring(3).Split('\')) {
        if ($part -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\.|$)') {
            throw 'Reserved Windows directory name.'
        }
    }
    $drive = New-Object IO.DriveInfo($full.Substring(0,3))
    if (-not $drive.IsReady -or $drive.DriveType -ne [IO.DriveType]::Fixed -or
        $drive.DriveFormat -ne 'NTFS') { throw 'Select a ready local fixed NTFS volume.' }
    # Artifact workspace reserve only; VHDX capacity is assessed separately.
    if ($drive.AvailableFreeSpace -lt 20GB) { throw 'At least 20 GiB free is required.' }
    Assert-SafeDirectoryPath $full
    return $full
}
# Use a single DNS label compatible with Ubuntu and Windows directory names.
function Assert-VMName([string]$Value) {
    if ($Value -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$' -or
        $Value -match '^(con|prn|aux|nul|com[1-9]|lpt[1-9])$') {
        throw 'Use 1-63 lowercase ASCII letters, digits or hyphens; no edge hyphens or reserved names.'
    }
    if (@(Get-VM -ErrorAction Stop | Where-Object { $_.Name -eq $Value }).Count -gt 0) {
        throw 'A Hyper-V VM with this name already exists.'
    }
}
Write-Host '=== BEGIN AWX-002.3 R02 ==='
try {
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevation required.'
        }
    } finally { $identity.Dispose() }
    Write-Host "Ubuntu release: $UbuntuVersion"
    # Inspect only the installation pointer, never enumerate unrelated secrets.
    $envName = 'SECUREHEADWAY_INSTALLATION_CONFIG'
    $oldProcess = [Environment]::GetEnvironmentVariable($envName,'Process')
    $oldUser = [Environment]::GetEnvironmentVariable($envName,'User')
    Write-Host "Existing Process pointer: $oldProcess"
    Write-Host "Existing User pointer: $oldUser"
    # Explicit parameters fail on invalid values; interactive values can be retried.
    if ($PSBoundParameters.ContainsKey('InstallationRoot')) {
        $InstallationRoot = Resolve-InstallationRoot $InstallationRoot
    } else {
        while ($true) {
            $value = Read-Host 'Installation artifact root (example E:\Infrastructure; Q to cancel)'
            if ($value -eq 'Q') { $status = 'CANCELLED'; return }
            try { $InstallationRoot = Resolve-InstallationRoot $value; break }
            catch { Write-Warning $_.Exception.Message }
        }
    }
    if ($PSBoundParameters.ContainsKey('VMName')) { Assert-VMName $VMName }
    else {
        while ($true) {
            $value = Read-Host 'New Ubuntu VM name (example ubuntu-awx-02; Q to cancel)'
            if ($value -ceq 'Q') { $status = 'CANCELLED'; return }
            try { Assert-VMName $value; $VMName = $value; break }
            catch { Write-Warning $_.Exception.Message }
        }
    }
    # Construct all intended paths before making any changes.
    $relative = @(
        "Ubuntu\$UbuntuVersion\Original",
        "Ubuntu\$UbuntuVersion\Trust",
        "Ubuntu\$UbuntuVersion\Verification",
        'Tools\Installers', 'Tools\Verification',
        "VirtualMachines\$VMName\Configuration",
        "VirtualMachines\$VMName\Seed",
        "VirtualMachines\$VMName\Verification",
        "VirtualMachines\$VMName\Logs"
    )
    $paths = @($relative | ForEach-Object { Join-Path $InstallationRoot $_ })
    $config = Join-Path $InstallationRoot "VirtualMachines\$VMName\Configuration\InstallationConfiguration.json"
    $expected = [ordered]@{ SchemaVersion = '1.0'; InstallationRoot = $InstallationRoot; VMName = $VMName; UbuntuVersion = $UbuntuVersion }
    # Never overwrite existing configuration, even if its contents differ.
    function Assert-Configuration {
        $item = Get-Item -LiteralPath $config -Force
        if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Unsafe configuration file.'
        }
        $actual = Get-Content -LiteralPath $config -Raw | ConvertFrom-Json
        foreach ($key in $expected.Keys) {
            if ($null -eq $actual.PSObject.Properties[$key] -or
                [string]$actual.$key -cne [string]$expected[$key]) {
                throw "Existing configuration differs: $key. No overwrite permitted."
            }
        }
    }
    foreach ($path in $paths) { Assert-SafeDirectoryPath $path }
    if (Test-Path -LiteralPath $config) { Assert-Configuration }
    Write-Host "Installation root: $InstallationRoot"
    Write-Host "VM name: $VMName"
    $paths | ForEach-Object { Write-Host "  $_" }
    Write-Host "Configuration: $config"
    if ((Read-Host 'Create missing directories and configuration? [Y/N]') -ne 'Y') {
        $status = 'CANCELLED'; return
    }
    # A stale or conflicting pointer is not silently replaced.
    if (($oldProcess -and $oldProcess -ine $config) -or
        ($oldUser -and $oldUser -ine $config)) {
        Write-Warning 'The selected installation differs from an existing pointer.'
        if ((Read-Host 'Switch active installation to the displayed configuration? [Y/N]') -ne 'Y') {
            $status = 'CANCELLED'; return
        }
    }
    # Revalidate after confirmation; no destructive recovery or rollback.
    $null = Resolve-InstallationRoot $InstallationRoot
    Assert-VMName $VMName
    foreach ($path in $paths) {
        Assert-SafeDirectoryPath $path
        $null = [IO.Directory]::CreateDirectory($path)
        Assert-SafeDirectoryPath $path
        Write-Host "Directory PASS: $path"
    }
    if (-not (Test-Path -LiteralPath $config)) {
        # CreateNew prevents replacing an existing file. UTF-8 without BOM.
        $bytes = [Text.Encoding]::UTF8.GetBytes(($expected | ConvertTo-Json) + [Environment]::NewLine)
        $stream = [IO.File]::Open($config,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $stream.Write($bytes,0,$bytes.Length); $stream.Flush() }
        finally { $stream.Dispose() }
    }
    Assert-Configuration
    Write-Host 'Configuration verification: PASS'
    Write-Host 'Directory verification: 9/9 PASS'
    # Persist only after the actual configuration and directories pass.
    # User scope survives shell closure; Process scope updates this shell now.
    # Do not overwrite a pointer changed by another session since review.
    if ([Environment]::GetEnvironmentVariable($envName,'User') -cne $oldUser -or
        [Environment]::GetEnvironmentVariable($envName,'Process') -cne $oldProcess) {
        throw 'Installation pointer changed during execution. Review and rerun.'
    }
    [Environment]::SetEnvironmentVariable($envName,$config,'User')
    [Environment]::SetEnvironmentVariable($envName,$config,'Process')
    $actualUser = [Environment]::GetEnvironmentVariable($envName,'User')
    $actualProcess = [Environment]::GetEnvironmentVariable($envName,'Process')
    if ($actualUser -cne $config -or $actualProcess -cne $config) {
        throw 'Environment pointer verification failed. Review and rerun.'
    }
    Write-Host '=== SECURE HEADWAY ENVIRONMENT VARIABLES ==='
    Write-Host "Variable: $envName"
    Write-Host 'Purpose: Locate the active installation configuration.'
    Write-Host "Process scope: $actualProcess"
    Write-Host "User scope: $actualUser"
    Write-Host 'Machine scope: NOT REQUIRED (not modified)'
    Write-Host 'Process scope verification: PASS'
    Write-Host 'User scope verification: PASS'
    Write-Host 'Closing PowerShell releases its process environment.'
    Write-Host 'User scope persists across sessions and Windows restarts.'
    Write-Host 'Resume under the same Windows account; later scripts validate the configuration.'
    Write-Host 'If pointers are missing, later scripts will request the configuration path.'
    Write-Host '=== END ENVIRONMENT VARIABLE REPORT ==='
    $status = 'PASS'
} catch {
    Write-Host "ERROR: $($_.Exception.Message)"
    throw
} finally {
    Write-Host "=== END AWX-002.3 R02 | $status ==="
}
