<#
.SYNOPSIS
    Acquire and verify the original Ubuntu installation ISO.
.DESCRIPTION
    Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64.
    Recover the installation pointer, validate actual prerequisites, acquire
    the ISO only after independently authenticating the manifest.
    Existing Git must be administrator-trusted. No VM is created.
#>
[CmdletBinding()]
param([string]$GitExecutablePath = '')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$status = 'FAILED'
$Minimum = [version]'2.56.1.2'
$release = '24.04.5'
$fingerprint = '843938DF228D22F7B3742BC0D94AA3F0EFE21092'
$iso = "ubuntu-$release-live-server-amd64.iso"
$name = 'SECUREHEADWAY_INSTALLATION_CONFIG'
$work = $null
$workCreated = $false
$lock = $null
# Reject redirected paths and nonordinary files/directories.
function Assert-Path([string]$Path,[bool]$Directory) {
    if ($Path -notmatch '^[A-Za-z]:\\' -or $Path.Substring(2) -match '[:*?"<>|]' -or
        $Path -match '(^|\\)\.{1,2}(\\|$)|[. ](\\|$)') { throw "Unsafe path: $Path" }
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.PSIsContainer -ne $Directory) { throw "Wrong path type: $Path" }
    if ((New-Object IO.DriveInfo($Path.Substring(0,3))).DriveType -ne [IO.DriveType]::Fixed) { throw 'Fixed local drive required.' }
    while ($null -ne $item) {
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Redirected path: $($item.FullName)" }
        if ($item -is [IO.FileInfo]) { $item = $item.Directory } else { $item = $item.Parent }
    }
}
# Native process wrapper: absolute executable, no shell, bounded waits,
# asynchronous output capture and explicit handle acquisition for exit status.
function Invoke-Native([string]$Exe,[string]$Arguments,[int]$Seconds = 30) {
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $Exe
    $psi.Arguments = $Arguments
    $psi.WorkingDirectory = Split-Path $Exe -Parent
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.EnvironmentVariables['PATH'] = ((Join-Path $root 'usr\bin'),(Join-Path $root 'mingw64\bin'),(Join-Path $env:SystemRoot 'System32'),$env:SystemRoot) -join ';'
    $p = New-Object Diagnostics.Process
    $p.StartInfo = $psi
    try {
        if (-not $p.Start()) { throw "Cannot start $Exe" }
        $null = $p.Handle
        $p.StandardInput.Close()
        $out = $p.StandardOutput.ReadToEndAsync()
        $err = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit($Seconds * 1000)) { $p.Kill(); $null = $p.WaitForExit(5000); throw "Timeout: $Exe" }
        if (-not $out.Wait(5000) -or -not $err.Wait(5000)) { throw "Output timeout: $Exe" }
        if ($p.ExitCode -ne 0) { throw "$Exe failed: $($err.Result)" }
        return $out.Result.Trim()
    } finally { $p.Dispose() }
}
# Convert Windows paths for Git's MSYS-based GnuPG utilities.
function Convert-UnixPath([string]$Path) {
    $converted = Invoke-Native $cygpath ('-u "' + $Path + '"')
    if ($converted -notmatch '^/[A-Za-z]/' -or $converted -match '[\r\n"]') { throw 'Unexpected cygpath output.' }
    return $converted
}
Write-Host '=== BEGIN AWX-002.5 R02 ==='
try {
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
    } finally { $identity.Dispose() }
    # Read persistent scope directly; do not assume a new shell inherited it.
    $oldProcess = [Environment]::GetEnvironmentVariable($name,'Process')
    $oldUser = [Environment]::GetEnvironmentVariable($name,'User')
    Write-Host "Process pointer: $oldProcess"
    Write-Host "User pointer: $oldUser"
    $config = $oldUser
    if (-not $config) { $config = $oldProcess }
    if (($oldProcess -and $oldUser -and $oldProcess -ine $oldUser) -or
        -not $config -or -not (Test-Path -LiteralPath $config -PathType Leaf)) {
        $config = Read-Host 'Enter full InstallationConfiguration.json path (Q to cancel; see AWX-002.3)'
        if ($config -eq 'Q') { $status = 'CANCELLED'; return }
    }
    Assert-Path $config $false
    $cfg = Get-Content -LiteralPath $config -Raw | ConvertFrom-Json
    foreach ($key in @('SchemaVersion','InstallationRoot','VMName','UbuntuVersion')) {
        if ($null -eq $cfg.PSObject.Properties[$key] -or $cfg.$key -isnot [string]) { throw "Invalid configuration field: $key" }
    }
    if ($cfg.SchemaVersion -cne '1.0' -or $cfg.UbuntuVersion -cne $release -or
        $cfg.VMName -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$' -or
        $cfg.VMName -match '^(con|prn|aux|nul|com[1-9]|lpt[1-9])$') { throw 'Invalid configuration schema, release or VM name. See AWX-002.3.' }
    $installation = $cfg.InstallationRoot
    Assert-Path $installation $true
    if ($installation.Length -le 3 -or $installation -ne [IO.Path]::GetFullPath($installation).TrimEnd('\')) { throw 'Invalid installation root.' }
    $expected = Join-Path $installation "VirtualMachines\$($cfg.VMName)\Configuration\InstallationConfiguration.json"
    if ($config -ine $expected) { throw 'Configuration location does not match its contents. See AWX-002.3.' }
    Write-Host 'ISO-V01: PASS'
    foreach ($relative in @("Ubuntu\$release\Original","Ubuntu\$release\Trust","Ubuntu\$release\Verification",'Tools\Installers','Tools\Verification',"VirtualMachines\$($cfg.VMName)\Configuration","VirtualMachines\$($cfg.VMName)\Seed","VirtualMachines\$($cfg.VMName)\Verification","VirtualMachines\$($cfg.VMName)\Logs")) {
        Assert-Path (Join-Path $installation $relative) $true
    }
    $trust = Join-Path $installation "Ubuntu\$release\Trust"
    $verification = Join-Path $installation "Ubuntu\$release\Verification"
    Write-Host 'Required directories: PASS'
    # GIT-V02: Collect conventional candidates without invoking Git.
    # Normalize standard cmd and bin entry points to the same installation.
    $roots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ }
    $paths = @($roots | ForEach-Object { Join-Path $_ 'Git\cmd\git.exe' })
    if ($env:LOCALAPPDATA) { $paths += Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe' }
    foreach ($key in @('HKLM:\SOFTWARE\GitForWindows','HKLM:\SOFTWARE\WOW6432Node\GitForWindows','HKCU:\SOFTWARE\GitForWindows','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1')) {
        if (Test-Path -LiteralPath $key) {
            $record = Get-ItemProperty -LiteralPath $key
            foreach ($registryPropertyName in @('InstallPath','InstallLocation')) {
                $property = $record.PSObject.Properties[$registryPropertyName]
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
        throw 'Git not found. Complete AWX-002.2 first.'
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
        throw 'Git upgrade required. Complete AWX-002.2 first.'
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

    $gpg = Join-Path $root 'usr\bin\gpg.exe'
    $gpgv = Join-Path $root 'usr\bin\gpgv.exe'
    $cygpath = Join-Path $root 'usr\bin\cygpath.exe'
    $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
    Assert-Path $curl $false
    foreach ($exe in @($gpg,$gpgv,$cygpath,$curl)) { $null = Invoke-Native $exe '--version' }
    Write-Host 'ISO-V02: PASS'
    # Validate the permanent trust set and evidence before any ISO operation.
    $files = @('ubuntu-archive-keyring.gpg','SHA256SUMS','SHA256SUMS.gpg')
    $trustEvidence = Join-Path $verification 'UbuntuTrustVerification.json'
    Assert-Path $trustEvidence $false
    foreach ($file in $files) { Assert-Path (Join-Path $trust $file) $false }
    Write-Host 'ISO-V03: PASS'
    $original = Join-Path $installation "Ubuntu\$release\Original"
    $final = Join-Path $original $iso
    $partial = $final + '.partial'
    $evidencePath = Join-Path $verification 'UbuntuISOVerification.json'
    $lockPath = Join-Path $original '.ubuntu-iso-acquisition.lock'
    foreach ($path in @($final,$partial,$evidencePath,$lockPath)) {
        if (Test-Path -LiteralPath $path) { Assert-Path $path $false }
    }
    Write-Host "Active configuration: $config"
    Write-Host "ISO: $final"
    Write-Host "Partial: $partial"
    Write-Host "Evidence: $evidencePath"
    $url = "https://releases.ubuntu.com/$release/$iso"
    Write-Host "Source: $url"
    if (($oldProcess -and $oldProcess -ine $config) -or ($oldUser -and $oldUser -ine $config)) {
        if ((Read-Host 'Switch active installation to displayed configuration? [Y/N]') -ne 'Y') { $status = 'CANCELLED'; return }
    }
    if ((Read-Host 'Authenticate trust and acquire or reuse ISO (including replacement of invalid ISO/partial files)? [Y/N]') -ne 'Y') { $status = 'CANCELLED'; return }
    if ([Environment]::GetEnvironmentVariable($name,'User') -cne $oldUser -or
        [Environment]::GetEnvironmentVariable($name,'Process') -cne $oldProcess) { throw 'Pointer changed during review. Rerun.' }
    [Environment]::SetEnvironmentVariable($name,$config,'User')
    [Environment]::SetEnvironmentVariable($name,$config,'Process')
    foreach ($scope in @('User','Process')) {
        if ([Environment]::GetEnvironmentVariable($name,$scope) -cne $config) { throw 'Pointer restoration failed.' }
    }
    # Hold an exclusive file handle during acquisition. DeleteOnClose
    # removes the lock when the handle is released.
    $lock = [IO.FileStream]::new($lockPath,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None,4096,[IO.FileOptions]::DeleteOnClose)
    # Authenticate private snapshots, not files that could be replaced mid-read.
    $work = Join-Path $verification ('.iso-trust-' + [guid]::NewGuid().ToString('N'))
    if (Test-Path -LiteralPath $work) { throw 'Unexpected staging collision.' }
    $null = [IO.Directory]::CreateDirectory($work)
    $workCreated = $true
    $gnupg = Join-Path $work 'gnupg'
    $null = [IO.Directory]::CreateDirectory($gnupg)
    foreach ($file in $files) {
        Copy-Item -LiteralPath (Join-Path $trust $file) -Destination (Join-Path $work $file)
    }
    $unixHome = Convert-UnixPath $gnupg
    $keyring = Convert-UnixPath (Join-Path $work 'ubuntu-archive-keyring.gpg')
    $manifest = Convert-UnixPath (Join-Path $work 'SHA256SUMS')
    $signature = Convert-UnixPath (Join-Path $work 'SHA256SUMS.gpg')
    # Inspect public keys without importing into the user's normal keyring.
    $listing = Invoke-Native $gpg ('--no-options --batch --no-tty --homedir "'+$unixHome+'" --with-colons --show-keys "'+$keyring+'"')
    $primary = $false
    $found = 0
    foreach ($line in ($listing -split '\r?\n')) {
        $fields = $line.Split(':')
        if ($fields[0] -eq 'pub') { $primary = $true }
        elseif ($fields[0] -eq 'sub') { $primary = $false }
        elseif ($fields[0] -eq 'fpr' -and $primary) {
            if ($fields.Count -gt 9 -and $fields[9] -ceq $fingerprint) { $found++ }
            $primary = $false
        }
    }
    if ($found -ne 1) { throw 'Approved primary signing key not uniquely present.' }
    Write-Host 'ISO-V04: PASS'
    # gpgv verifies the detached signature; require the actual VALIDSIG
    # fingerprint and an approved SHA-2 digest, not just a successful exit.
    $result = Invoke-Native $gpgv ('--homedir "'+$unixHome+'" --keyring "'+$keyring+'" --status-fd 1 "'+$signature+'" "'+$manifest+'"')
    Write-Host 'ISO-V05: PASS'
    $valid = @($result -split '\r?\n' | Where-Object { $_ -match '^\[GNUPG:\] VALIDSIG ' })
    if ($valid.Count -ne 1) { throw 'Expected exactly one valid signature.' }
    $parts = $valid[0] -split '\s+'
    if ($parts.Count -lt 11 -or $parts[2] -cne $fingerprint -or $parts[9] -notin @('8','9','10') -or
        $result -match '(?m)^\[GNUPG:\] (BADSIG|ERRSIG|REVKEYSIG|EXPKEYSIG|EXPSIG|KEYEXPIRED|SIGEXPIRED)\b') { throw 'Unauthorized or unacceptable signature.' }
    Write-Host "ISO-V06: PASS - $fingerprint"
    $matchesISO = @(Get-Content -LiteralPath (Join-Path $work 'SHA256SUMS') | Where-Object { $_ -cmatch ('^[0-9a-fA-F]{64} [ *]'+[regex]::Escape($iso)+'$') })
    if ($matchesISO.Count -ne 1) { throw 'Expected exactly one ISO checksum.' }
    $expectedHash = $matchesISO[0].Substring(0,64).ToUpperInvariant()
    # Signed identity and the approved release pin must both match; do not acquire or promote a different ISO.
    if ($expectedHash -cne '97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8') { throw 'Authenticated ISO checksum differs from approved Ubuntu 24.04.5 pin; stop for review.' }
    Write-Host "ISO-V07: PASS - $expectedHash"

    # JSON is corroborating evidence, not the source of cryptographic trust.
    $prior = Get-Content -LiteralPath $trustEvidence -Raw | ConvertFrom-Json
    $requiredEvidence = [ordered]@{
        SchemaVersion='1.0'; UbuntuVersion=$release; ApprovedSigningKeyFingerprint=$fingerprint
        ActualSigningKeyFingerprint=$parts[2]; ISOFileName=$iso; ExpectedISOSHA256=$expectedHash; VerificationStatus='PASS'
        KeyringSHA256=(Get-FileHash -LiteralPath (Join-Path $work $files[0]) -Algorithm SHA256).Hash
        ManifestSHA256=(Get-FileHash -LiteralPath (Join-Path $work $files[1]) -Algorithm SHA256).Hash
        SignatureSHA256=(Get-FileHash -LiteralPath (Join-Path $work $files[2]) -Algorithm SHA256).Hash
    }
    foreach ($key in $requiredEvidence.Keys) {
        if ($null -eq $prior.PSObject.Properties[$key] -or [string]$prior.$key -cne [string]$requiredEvidence[$key]) { throw "Trust evidence mismatch: $key. Repeat AWX-002.4." }
    }
    Write-Host 'ISO-V08: PASS'
    # Use the established 20 GiB workspace reserve when a download is needed.
    # A verified existing image may be reused without that download reserve.
    $drive = New-Object IO.DriveInfo($original.Substring(0,3))
    if ($drive.DriveFormat -ne 'NTFS') { throw 'NTFS workspace required.' }
    Write-Host "Available GiB: $([math]::Round($drive.AvailableFreeSpace / 1GB,2))"
    $finalValid = $false
    if (Test-Path -LiteralPath $final) {
        Assert-Path $final $false
        Write-Host 'Checking existing ISO SHA256...'
        $finalValid = (Get-FileHash -LiteralPath $final -Algorithm SHA256).Hash -ceq $expectedHash
    }
    $partialValid = $false
    if (-not $finalValid -and (Test-Path -LiteralPath $partial)) {
        Assert-Path $partial $false
        Write-Host 'Checking existing partial SHA256...'
        $partialValid = (Get-FileHash -LiteralPath $partial -Algorithm SHA256).Hash -ceq $expectedHash
    }
    if (-not $finalValid -and -not $partialValid -and $drive.AvailableFreeSpace -lt 20GB) { throw 'At least 20 GiB free required for acquisition.' }
    Write-Host 'ISO-V09: PASS'
    Write-Host "ISO-V10: PASS - final valid: $finalValid; partial valid: $partialValid"
    # Invalidate old ISO evidence before changing or re-verifying the image.
    if (Test-Path -LiteralPath $evidencePath) { Assert-Path $evidencePath $false; Remove-Item -LiteralPath $evidencePath -Force }
    $mode = 'Reused'
    if (-not $finalValid) {
        if (-not $partialValid) {
            # Curl resumes a nonempty partial. A rejected range or bad resumed
            # checksum triggers one fresh attempt. Network failure on the fresh
            # attempt preserves the partial for a later invocation.
            $common = '-q --fail --silent --show-error --location --proto "=https" --proto-redir "=https" --connect-timeout 30 --max-time 7200 --max-filesize 10737418240 --output "'+$partial+'" '
            $resumed = $false
            if (Test-Path -LiteralPath $partial) {
                Assert-Path $partial $false
                $length = (Get-Item -LiteralPath $partial).Length
                if ($length -gt 0 -and $length -lt 10GB) {
                    try {
                        Write-Host 'Attempting resumed ISO download...'
                        $null = Invoke-Native $curl ($common+'--continue-at - "'+$url+'"') 7230
                        $resumed = (Get-FileHash -LiteralPath $partial -Algorithm SHA256).Hash -ceq $expectedHash
                    } catch { Write-Warning 'Resume unsuccessful; attempting fresh acquisition.' }
                }
                if (-not $resumed) { Assert-Path $partial $false; Remove-Item -LiteralPath $partial -Force }
            }
            if ($resumed) { $mode = 'Resumed' }
            else {
                Write-Host 'Downloading original Ubuntu ISO. This may take several minutes.'
                $null = Invoke-Native $curl ($common+'"'+$url+'"') 7230
                $mode = 'Downloaded'
            }
        } else { $mode = 'PromotedExistingPartial' }
        Assert-Path $partial $false
        Write-Host "ISO-V11: PASS - $mode"
        if ((Get-FileHash -LiteralPath $partial -Algorithm SHA256).Hash -cne $expectedHash) { throw 'Downloaded ISO checksum mismatch. Partial retained; rerun.' }
        Write-Host 'ISO-V12: PASS'
        # Preserve a corrupt final until a valid replacement is ready.
        if (Test-Path -LiteralPath $final) { Assert-Path $final $false; Remove-Item -LiteralPath $final -Force }
        Move-Item -LiteralPath $partial -Destination $final
    } else {
        Write-Host 'ISO-V11: PASS - Reused'
        Write-Host 'ISO-V12: PASS - existing image verified'
    }
    Assert-Path $final $false
    $actualHash = (Get-FileHash -LiteralPath $final -Algorithm SHA256).Hash
    if ($actualHash -cne $expectedHash) { throw 'Permanent ISO checksum mismatch.' }
    if (Test-Path -LiteralPath $partial) { Assert-Path $partial $false; Remove-Item -LiteralPath $partial -Force }
    Write-Host "ISO-V13: PASS - $actualHash"
    # Recheck permanent trust files against the authenticated snapshots.
    foreach ($pair in @(@{File=$files[0];Key='KeyringSHA256'},@{File=$files[1];Key='ManifestSHA256'},@{File=$files[2];Key='SignatureSHA256'})) {
        if ((Get-FileHash -LiteralPath (Join-Path $trust $pair.File) -Algorithm SHA256).Hash -cne $requiredEvidence[$pair.Key]) { throw 'Trust artifacts changed during acquisition.' }
    }
    Assert-Path $work $true
    Remove-Item -LiteralPath $work -Recurse -Force
    if (Test-Path -LiteralPath $work) { throw 'Temporary cleanup failed.' }
    $workCreated = $false
    $record = [ordered]@{
        SchemaVersion='1.0'; UbuntuVersion=$release; VerificationTimestampUtc=[DateTime]::UtcNow.ToString('o')
        ISOFileName=$iso; ISOSizeBytes=(Get-Item -LiteralPath $final).Length.ToString()
        ExpectedISOSHA256=$expectedHash; ActualISOSHA256=$actualHash
        SigningKeyFingerprint=$fingerprint; ManifestSHA256=$requiredEvidence.ManifestSHA256
        AcquisitionMode=$mode; VerificationStatus='PASS'
    }
    $bytes = [Text.Encoding]::UTF8.GetBytes(($record | ConvertTo-Json)+[Environment]::NewLine)
    $stream = [IO.File]::Open($evidencePath,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try { $stream.Write($bytes,0,$bytes.Length); $stream.Flush() } finally { $stream.Dispose() }
    $actual = Get-Content -LiteralPath $evidencePath -Raw | ConvertFrom-Json
    foreach ($key in $record.Keys) { if ([string]$actual.$key -cne [string]$record[$key]) { throw "Evidence mismatch: $key" } }
    Write-Host 'ISO-V14: PASS'
    $lock.Dispose()
    $lock = $null
    if (Test-Path -LiteralPath $lockPath) { throw 'Lock cleanup failed.' }
    Write-Host 'ISO-V15: PASS'
    Write-Host "ISO size bytes: $($record.ISOSizeBytes)"
    Write-Host "Acquisition mode: $mode"
    Write-Host '=== SECURE HEADWAY ENVIRONMENT VARIABLES ==='
    Write-Host "Variable: $name"
    foreach ($scope in @('Process','User')) { Write-Host "$scope scope: $([Environment]::GetEnvironmentVariable($name,$scope))" }
    Write-Host 'Machine scope: NOT REQUIRED (not modified)'
    Write-Host 'Process scope ends with PowerShell; User scope persists across sessions and restarts.'
    Write-Host '=== END ENVIRONMENT VARIABLE REPORT ==='
    $status = 'PASS'
} catch {
    Write-Host "ERROR: $($_.Exception.Message)"
    throw
} finally {
    try {
        if ($workCreated -and (Test-Path -LiteralPath $work)) {
            Assert-Path $work $true
            Remove-Item -LiteralPath $work -Recurse -Force
        }
    } catch { $status = 'FAILED'; Write-Warning "Temporary cleanup failed: $work" }
    if ($null -ne $lock) { $lock.Dispose() }
    Write-Host "=== END AWX-002.5 R02 | $status ==="
}
