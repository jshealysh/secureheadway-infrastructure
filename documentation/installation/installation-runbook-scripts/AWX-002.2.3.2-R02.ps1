<#
.SYNOPSIS
    Read-only Git for Windows prerequisite assessment.
.DESCRIPTION
    AWX-002.2.3.2 R02 consolidated read-only assessment. Assumes administrator-trusted existing installation; functional prerequisite check, not a security audit.
    Minimum project version: 2.56.1.2. Do not run against software of unknown or suspect origin.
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
        $Disposition = 'INSTALLATION REQUIRED'
        Write-Host 'No Git installation found in standard locations, registry or PATH. Confirm no custom installation before installing.'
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
    Write-Host "GIT-V04: Minimum version PASS - $Minimum; administrator-trusted installation assumed."
    # GIT-V05: Verify all required files before launching any utility.
    # Existing installation provenance is the administrator's responsibility.
    $required = @('cmd\git.exe','usr\bin\gpg.exe','usr\bin\gpgv.exe','usr\bin\openssl.exe','usr\bin\cygpath.exe','usr\bin\gpgconf.exe')
    foreach ($relative in $required) {
        $path = Join-Path $root $relative
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Required executable missing: $relative" }
        Assert-OrdinaryFile $path
    }
    Write-Host 'GIT-V05: PASS - required files present'
    # GIT-V06: Run bounded, noninteractive capability probes. Use absolute
    # paths and a restricted child PATH; do not change the parent environment.
    function Invoke-Probe([string]$Relative, [string]$Arguments) {
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName = Join-Path $root $Relative
        $psi.Arguments = $Arguments
        $psi.WorkingDirectory = Split-Path $psi.FileName -Parent
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.RedirectStandardInput = $true
        $psi.EnvironmentVariables['PATH'] = ((Join-Path $root 'usr\bin'),(Join-Path $root 'mingw64\bin'),(Join-Path $env:SystemRoot 'System32'),$env:SystemRoot) -join ';'
        $process = New-Object Diagnostics.Process
        $process.StartInfo = $psi
        try {
            if (-not $process.Start()) { throw "Cannot start $Relative" }
            $null = $process.Handle
            $process.StandardInput.Close()
            $stdout = $process.StandardOutput.ReadToEndAsync()
            $stderr = $process.StandardError.ReadToEndAsync()
            if (-not $process.WaitForExit(15000)) {
                $process.Kill()
                throw "Timed out: $Relative"
            }
            if (-not $stdout.Wait(5000) -or -not $stderr.Wait(5000)) { throw "Output timeout: $Relative" }
            if ($process.ExitCode -ne 0) { throw "$Relative failed: $($stderr.Result)" }
            return $stdout.Result.Trim()
        } finally { $process.Dispose() }
    }
    $gitVersion = Invoke-Probe 'cmd\git.exe' '--version'
    if ($gitVersion -notmatch '^git version ([0-9]+\.[0-9]+\.[0-9]+)\.windows\.([0-9]+)
} catch {
    Write-Host "Verification issue: $($_.Exception.Message)"
} finally {
    Write-Host "Final determination: $Disposition"
    Write-Host "GIT-V07: $Disposition"
    Write-Host "=== END AWX-002.2.3.2 R02 | $Disposition ==="
    if ($Disposition -eq 'VERIFICATION FAILED') { throw 'Git readiness not established.' }
}
) { throw 'Unexpected Git version output.' }
    if ([version]($Matches[1]+'.'+$Matches[2]) -ne $installed) { throw 'Runtime version differs from metadata.' }
    foreach ($probe in @(
        @{File='usr\bin\gpg.exe'; Args='--version'; Pattern='(?m)^gpg \(GnuPG\)'},
        @{File='usr\bin\gpgv.exe'; Args='--version'; Pattern='(?m)^gpgv \(GnuPG\)'},
        @{File='usr\bin\openssl.exe'; Args='version'; Pattern='^OpenSSL '},
        @{File='usr\bin\gpgconf.exe'; Args='--version'; Pattern='(?m)^gpgconf \(GnuPG\)'}
    )) {
        $output = Invoke-Probe $probe.File $probe.Args
        if ($output -notmatch $probe.Pattern) { throw "Unexpected output: $($probe.File)" }
        Write-Host "$($probe.File): PASS"
    }
    # Use public test input only; never handle a real password here.
    $hash = Invoke-Probe 'usr\bin\openssl.exe' 'passwd -6 -salt AWXtest prerequisite-test'
    if ($hash -cnotmatch '^\$6\$AWXtest\$[./0-9A-Za-z]{86}
} catch {
    Write-Host "Verification issue: $($_.Exception.Message)"
} finally {
    Write-Host "Final determination: $Disposition"
    Write-Host "GIT-V07: $Disposition"
    Write-Host "=== END AWX-002.2.3.2 R02 | $Disposition ==="
    if ($Disposition -eq 'VERIFICATION FAILED') { throw 'Git readiness not established.' }
}
) { throw 'SHA512 crypt capability failed.' }
    $unixPath = Invoke-Probe 'usr\bin\cygpath.exe' '-u "C:\Windows"'
    if ($unixPath -ne '/c/Windows') { throw 'Path conversion failed.' }
    Write-Host 'GIT-V06: PASS - utility startup, SHA512 crypt and path conversion'
    # Actual Ubuntu signature verification is performed in its later task.
    $Disposition = 'READY'
} catch {
    Write-Host "Verification issue: $($_.Exception.Message)"
} finally {
    Write-Host "Final determination: $Disposition"
    Write-Host "GIT-V07: $Disposition"
    Write-Host "=== END AWX-002.2.3.2 R02 | $Disposition ==="
    if ($Disposition -eq 'VERIFICATION FAILED') { throw 'Git readiness not established.' }
}
