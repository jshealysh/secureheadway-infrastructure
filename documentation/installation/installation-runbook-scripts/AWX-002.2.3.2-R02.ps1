<#
.SYNOPSIS
    Read-only Git for Windows prerequisite assessment.
.DESCRIPTION
    AWX-002.2.3.2 R02 consolidated read-only assessment. Never launches untrusted software.
    Minimum project version: 2.56.1.2. Missing trust evidence blocks reuse.
    No persistent reports, installation, upgrade or environment changes.
#>
[CmdletBinding()]
param([string]$ComputerName = $env:COMPUTERNAME, [string]$GitExecutablePath = '')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Disposition = 'VERIFICATION FAILED'
$Minimum = [version]'2.56.1.2'
Write-Host '=== BEGIN AWX-002.2.3.2 R02 ==='
try {
    # GIT-V01: Validate the local execution environment before inspection.
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or
        $PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess -or
        -not $ComputerName -or $ComputerName -ne $env:COMPUTERNAME) {
        throw 'Use Windows PowerShell 5.1 x64 on the intended host.'
    }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
    } finally { $identity.Dispose() }
    Write-Host 'GIT-V01: PASS'
    # GIT-V02: Collect conventional candidates without invoking Git.
    # Normalize standard cmd and bin entry points to the same installation.
    $roots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ }
    $paths = @($roots | ForEach-Object { Join-Path $_ 'Git\cmd\git.exe' })
    if ($env:LOCALAPPDATA) { $paths += Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe' }
    foreach ($key in @('HKLM:\SOFTWARE\GitForWindows','HKLM:\SOFTWARE\WOW6432Node\GitForWindows','HKCU:\SOFTWARE\GitForWindows','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1')) {
        if (Test-Path -LiteralPath $key) {
            $record = Get-ItemProperty -LiteralPath $key
            foreach ($name in @('InstallPath','InstallLocation')) {
                $property = $record.PSObject.Properties[$name]
                if ($null -ne $property -and $property.Value) {
                    $root = [Environment]::ExpandEnvironmentVariables(([string]$property.Value).Trim().Trim('"'))
                    if ($root -match '^[A-Za-z]:\\') { $paths += Join-Path $root 'cmd\git.exe' }
                }
            }
        }
    }
    foreach ($entry in ($env:PATH -split ';')) {
        $dir = [Environment]::ExpandEnvironmentVariables($entry.Trim().Trim('"'))
        if ($dir -match '^[A-Za-z]:\\') {
            $p = Join-Path $dir 'git.exe'
            if (Test-Path -LiteralPath $p -PathType Leaf) {
                if ((Split-Path $dir -Leaf) -eq 'bin') {
                    $alternate = Join-Path (Split-Path $dir -Parent) 'cmd\git.exe'
                    if (Test-Path -LiteralPath $alternate -PathType Leaf) { $p = $alternate }
                }
                $paths += $p
            }
        }
    }
    $candidates = @($paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | ForEach-Object { [IO.Path]::GetFullPath($_) } | Sort-Object -Unique)
    if ($GitExecutablePath) { $candidate = $GitExecutablePath }
    elseif ($candidates.Count -eq 0) {
        $Disposition = 'VERIFICATION FAILED'
        Write-Host 'No conventional candidate found. Confirm absence before determining INSTALLATION REQUIRED.'
        return
    } elseif ($candidates.Count -gt 1) {
        $candidates | Out-Host
        throw 'Multiple candidates: supply the intended cmd\git.exe path.'
    } else { $candidate = $candidates[0] }
    if ($candidate -notmatch '^[A-Za-z]:\\') { throw 'Local absolute path required.' }
    $file = Get-Item -LiteralPath $candidate -Force
    if ($file -isnot [IO.FileInfo] -or $file.Name -ne 'git.exe' -or $file.Directory.Name -ne 'cmd') { throw 'Unsupported candidate layout.' }
    $root = $file.Directory.Parent.FullName
    # Reject redirected paths and non-fixed drives before inspecting binaries.
    if ((New-Object IO.DriveInfo($file.PSDrive.Root)).DriveType -ne [IO.DriveType]::Fixed) { throw 'Fixed local drive required.' }
    function Assert-OrdinaryFile([string]$Path) {
        $item = Get-Item -LiteralPath $Path -Force
        while ($null -ne $item) {
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Redirected path: $($item.FullName)" }
            if ($item -is [IO.FileInfo]) { $item = $item.Directory } else { $item = $item.Parent }
        }
    }
    Assert-OrdinaryFile $file.FullName
    Write-Host "GIT-V02: PASS - $($file.FullName)"
    # GIT-V03: Read static metadata, not git --version. Accept only explicit
    # four-component Windows versions or the Git for Windows tag format.
    $metadata = [Diagnostics.FileVersionInfo]::GetVersionInfo($file.FullName)
    $versions = @()
    foreach ($raw in @($metadata.ProductVersion,$metadata.FileVersion)) {
        if ($raw -and $raw.Trim() -match '^([0-9]+\.[0-9]+\.[0-9]+)(?:\.windows)?\.([0-9]+)$') {
            $versions += [version]($Matches[1] + '.' + $Matches[2])
        }
    }
    $versions = @($versions | Sort-Object -Unique)
    if ($versions.Count -ne 1) { throw 'Version metadata missing or inconsistent.' }
    $installed = $versions[0]
    Write-Host "GIT-V03: PASS - $installed"
    # GIT-V04: Minimum project baseline, not a vulnerability assessment.
    if ($installed -lt $Minimum) {
        $Disposition = 'UPGRADE REQUIRED'
        Write-Host "GIT-V04: FAIL - minimum $Minimum"
        return
    }
    Write-Host "GIT-V04: Minimum version PASS - $Minimum; security suitability pending."
    # Collect required-file availability and signature observations. A valid
    # signature on one file cannot authenticate unsigned runtime dependencies.
    foreach ($relative in @('cmd\git.exe','usr\bin\gpg.exe','usr\bin\gpgv.exe','usr\bin\openssl.exe','usr\bin\cygpath.exe','usr\bin\gpgconf.exe')) {
        $path = Join-Path $root $relative
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Required executable missing: $relative" }
        Assert-OrdinaryFile $path
        $signature = Get-AuthenticodeSignature -LiteralPath $path
        Write-Host "$relative : $($signature.Status)"
    }
    # GIT-V05: Fail closed. Required installed-file reference and release
    # security evidence are not yet available. Do not execute candidates.
    Write-Host 'GIT-V05: NOT ESTABLISHED - installed trust and security suitability'
    Write-Host 'GIT-V06: Required files present; functional tests NOT EXECUTED'
    Write-Host 'Resolve trust or follow authenticated acquisition procedure.'
} catch {
    Write-Host "Verification issue: $($_.Exception.Message)"
} finally {
    Write-Host "Final determination: $Disposition"
    Write-Host "GIT-V07: $Disposition"
    Write-Host "=== END AWX-002.2.3.2 R02 | $Disposition ==="
    if ($Disposition -eq 'VERIFICATION FAILED') { throw 'Git readiness not established.' }
}
