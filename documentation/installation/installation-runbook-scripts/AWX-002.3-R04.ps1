<#
.SYNOPSIS
Explicitly select a new or existing AWX installation for this PowerShell session.
.DESCRIPTION
Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64.
Choose New or Resume interactively before any configuration change. No VM or disk is created.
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
function Resolve-InstallationRoot([string]$Value,[bool]$RequireCapacity = $true) {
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
    if ($RequireCapacity -and $drive.AvailableFreeSpace -lt 21474836480) { throw 'At least 20 GiB free is required.' }
    Assert-SafeDirectoryPath $full
    return $full
}
# Use a single DNS label compatible with Ubuntu and Windows directory names.
function Assert-VMName([string]$Value) {
    if ($Value -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$' -or
        $Value -match '^(con|prn|aux|nul|com[1-9]|lpt[1-9])$') {
        throw 'Use 1-63 lowercase ASCII letters, digits or hyphens; no edge hyphens or reserved names.'
    }
}
function Assert-NewVM([string]$Value) {
    Assert-VMName $Value
    if (@(Get-VM -ErrorAction Stop | Where-Object { $_.Name -eq $Value }).Count -gt 0) {
        throw 'A Hyper-V VM with this name already exists.'
    }
}
# Configuration identity is deliberately separate from a saved location pointer.
$envName = 'SECUREHEADWAY_INSTALLATION_CONFIG'
$selectionName = 'SECUREHEADWAY_AWX_INSTALLATION_SELECTION'
function Get-InstallationConfiguration([string]$Path) {
    if ($Path -notmatch '^[A-Za-z]:\\[^\\]' -or $Path.Substring(2) -match '[:*?"<>|]' -or
        $Path -ine [IO.Path]::GetFullPath($Path)) { throw 'Invalid configuration path.' }
    Assert-SafeDirectoryPath ([IO.Path]::GetDirectoryName($Path))
    $item = Get-Item -LiteralPath $Path -Force
    if ($item -isnot [IO.FileInfo] -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
        $item.Length -gt 16384) { throw 'Unsafe configuration file.' }
    $actual = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
    foreach ($key in @('SchemaVersion','InstallationRoot','VMName','UbuntuVersion')) {
        if ($null -eq $actual -or $null -eq $actual.PSObject.Properties[$key] -or
            $actual.$key -isnot [string]) { throw "Invalid configuration field: $key" }
    }
    if ($actual.SchemaVersion -cne '1.0' -or $actual.UbuntuVersion -cne $UbuntuVersion) { throw 'Invalid configuration schema or Ubuntu version.' }
    Assert-VMName $actual.VMName
    $root = Resolve-InstallationRoot $actual.InstallationRoot $false
    if ($root -cne $actual.InstallationRoot -or
        $Path -ine (Join-Path $root "VirtualMachines\$($actual.VMName)\Configuration\InstallationConfiguration.json")) {
        throw 'Configuration location does not match its contents.'
    }
    return $actual
}
function Assert-NewWorkspace([string]$Root,[string]$Name) {
    Assert-NewVM $Name
    $vmRoot = Join-Path $Root "VirtualMachines\$Name"
    Assert-SafeDirectoryPath $vmRoot
    if (Test-Path -LiteralPath $vmRoot) {
        foreach ($item in Get-ChildItem -LiteralPath $vmRoot -Force) {
            if ($item.Name -notin @('Configuration','Seed','Verification','Logs') -or
                -not $item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                throw 'Existing machine-specific artifacts found. Choose Resume or an unused name/root; nothing is overwritten.'
            }
            if (@(Get-ChildItem -LiteralPath $item.FullName -Force).Count -ne 0) {
                throw 'Existing machine-specific artifacts found. Choose Resume or an unused name/root; nothing is overwritten.'
            }
        }
    }
}
function Assert-OriginalPointers {
    if ([Environment]::GetEnvironmentVariable($envName,'User') -cne $oldUser -or
        [Environment]::GetEnvironmentVariable($envName,'Process') -cne $oldProcess) {
        throw 'Installation pointer changed during execution. Review and rerun AWX-002.3.'
    }
}
Write-Host '=== BEGIN AWX-002.3 R04 ==='
try {
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
    } finally { $identity.Dispose() }
    # A cancelled or failed selection never leaves prior authorization usable.
    [Environment]::SetEnvironmentVariable($selectionName,$null,'Process')
    $oldProcess = [Environment]::GetEnvironmentVariable($envName,'Process')
    $oldUser = [Environment]::GetEnvironmentVariable($envName,'User')
    $candidates = @()
    $candidateNames = @{}
    foreach ($scope in @('Process','User')) {
        $path = [Environment]::GetEnvironmentVariable($envName,$scope)
        if (-not $path) { Write-Host "$scope pointer: not set"; continue }
        Write-Host "$scope pointer: $path"
        try {
            $saved = Get-InstallationConfiguration $path
            Write-Host "  Saved installation: $($saved.VMName) (not selected)"
            if ($path -notin $candidates) {
                $candidates += $path
                $candidateNames[$path] = $saved.VMName
            }
        } catch { Write-Warning "Saved configuration unavailable or invalid: $($_.Exception.Message)" }
    }
    # Display only applicable actions; resolve numeric choices by the displayed menu.
    if ($candidates.Count -eq 0) {
        Write-Host 'No saved installation configuration found.'
        Write-Host '1. Start a new installation'
        Write-Host '2. Locate an existing installation manually'
        Write-Host '3. Cancel'
        $menu = @{ '1' = 'New'; '2' = 'Locate'; '3' = 'Cancel' }
    } else {
        if ($candidates.Count -eq 1) {
            Write-Host "Existing installation detected: $($candidateNames[$candidates[0]])"
            Write-Host "1. Resume $($candidateNames[$candidates[0]])"
        } else {
            Write-Host 'Multiple saved installation configurations detected.'
            Write-Host '1. Resume a detected installation'
        }
        Write-Host '2. Start a new installation'
        Write-Host '3. Locate another existing installation'
        Write-Host '4. Cancel'
        $menu = @{ '1' = 'ResumeSaved'; '2' = 'New'; '3' = 'Locate'; '4' = 'Cancel' }
    }
    $choice = (Read-Host 'Select installation mode').Trim()
    if (-not $choice) { $status = 'CANCELLED'; return }
    if (-not $menu.ContainsKey($choice)) { throw 'Invalid selection; rerun AWX-002.3.' }
    $selectionMode = $menu[$choice]
    if ($selectionMode -eq 'Cancel') { $status = 'CANCELLED'; return }
    $isNew = $selectionMode -eq 'New'
    if ($selectionMode -eq 'ResumeSaved') {
        if ($candidates.Count -eq 1) { $config = $candidates[0] }
        else {
            for ($i=0; $i -lt $candidates.Count; $i++) { Write-Host ('{0}. {1}' -f ($i+1),$candidates[$i]) }
            $selection = Read-Host 'Select the displayed configuration number (Q cancels)'
            if ($selection -eq 'Q') { $status = 'CANCELLED'; return }
            $number = 0
            if (-not [int]::TryParse($selection,[ref]$number) -or $number -lt 1 -or $number -gt $candidates.Count) { throw 'Invalid configuration selection.' }
            $config = $candidates[$number-1]
        }
        $saved = Get-InstallationConfiguration $config
        $InstallationRoot = $saved.InstallationRoot
        $VMName = $saved.VMName
    } else {
        if (-not $PSBoundParameters.ContainsKey('InstallationRoot')) {
            $InstallationRoot = Read-Host 'Installation artifact root (example E:\Infrastructure; Q cancels)'
            if ($InstallationRoot -eq 'Q') { $status = 'CANCELLED'; return }
        }
        $InstallationRoot = Resolve-InstallationRoot $InstallationRoot $isNew
        if (-not $PSBoundParameters.ContainsKey('VMName')) {
            $VMName = Read-Host 'Ubuntu VM name (example ubuntu-awx-01; Q cancels)'
            if ($VMName -ceq 'Q') { $status = 'CANCELLED'; return }
        }
        Assert-VMName $VMName
        $config = Join-Path $InstallationRoot "VirtualMachines\$VMName\Configuration\InstallationConfiguration.json"
    }
    $relative = @(
        "Ubuntu\$UbuntuVersion\Original","Ubuntu\$UbuntuVersion\Trust","Ubuntu\$UbuntuVersion\Verification",
        'Tools\Installers','Tools\Verification',
        "VirtualMachines\$VMName\Configuration","VirtualMachines\$VMName\Seed",
        "VirtualMachines\$VMName\Verification","VirtualMachines\$VMName\Logs"
    )
    $paths = @($relative | ForEach-Object { Join-Path $InstallationRoot $_ })
    if ($isNew) { Assert-NewWorkspace $InstallationRoot $VMName }
    else { $null = Get-InstallationConfiguration $config }
    foreach ($path in $paths) {
        Assert-SafeDirectoryPath $path
        if (-not $isNew -and -not (Test-Path -LiteralPath $path -PathType Container)) { throw "Existing installation directory missing: $path. Review before resuming." }
    }
    $mode = if ($isNew) { 'NEW' } else { 'RESUME' }
    $beforeHash = if (-not $isNew) { (Get-FileHash -LiteralPath $config -Algorithm SHA256).Hash } else { '' }
    Write-Host "Installation mode: $mode"
    Write-Host "Installation root: $InstallationRoot"
    Write-Host "VM name: $VMName"
    Write-Host "Configuration: $config"
    if ($isNew) { $paths | ForEach-Object { Write-Host "  $_" } }
    Write-Host 'Other installation files and VMs will not be changed.'
    if ((Read-Host 'Confirm this installation identity and continue? [Y/N]') -ne 'Y') { $status = 'CANCELLED'; return }
    Assert-OriginalPointers
    $null = Resolve-InstallationRoot $InstallationRoot $isNew
    if ($isNew) {
        Assert-NewWorkspace $InstallationRoot $VMName
        foreach ($path in $paths) {
            Assert-SafeDirectoryPath $path
            $null = [IO.Directory]::CreateDirectory($path)
            Assert-SafeDirectoryPath $path
        }
        $expected = [ordered]@{SchemaVersion='1.0';InstallationRoot=$InstallationRoot;VMName=$VMName;UbuntuVersion=$UbuntuVersion}
        $bytes = [Text.Encoding]::UTF8.GetBytes(($expected | ConvertTo-Json) + [Environment]::NewLine)
        $stream = [IO.File]::Open($config,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $stream.Write($bytes,0,$bytes.Length); $stream.Flush() } finally { $stream.Dispose() }
    }
    $actual = Get-InstallationConfiguration $config
    $hash = (Get-FileHash -LiteralPath $config -Algorithm SHA256).Hash
    if ($actual.VMName -cne $VMName -or $actual.InstallationRoot -cne $InstallationRoot -or
        (-not $isNew -and $hash -cne $beforeHash)) { throw 'Configuration changed during selection.' }
    foreach ($path in $paths) {
        Assert-SafeDirectoryPath $path
        if (-not (Test-Path -LiteralPath $path -PathType Container)) { throw "Directory missing: $path" }
        Write-Host "Directory PASS: $path"
    }
    Write-Host 'Configuration verification: PASS'
    Write-Host 'Directory verification: 9/9 PASS'
    Assert-OriginalPointers
    [Environment]::SetEnvironmentVariable($envName,$config,'User')
    [Environment]::SetEnvironmentVariable($envName,$config,'Process')
    foreach ($scope in @('User','Process')) {
        if ([Environment]::GetEnvironmentVariable($envName,$scope) -cne $config) { throw 'Environment pointer verification failed. Review and rerun.' }
        Write-Host "$scope pointer: $config"
    }
    # Process-only identity, bound to the current process instance (not inheritable authorization).
    $process = [Diagnostics.Process]::GetCurrentProcess()
    try { $started = [string]$process.StartTime.ToUniversalTime().Ticks } finally { $process.Dispose() }
    $record = @{Schema='SecureHeadway-AWX-InstallationSelection-R01';Path=$config;VMName=$VMName;SHA256=$hash;ComputerName=$env:COMPUTERNAME;ProcessId=$PID;ProcessStartedUtc=$started} | ConvertTo-Json -Compress
    [Environment]::SetEnvironmentVariable($selectionName,$record,'Process')
    if ([Environment]::GetEnvironmentVariable($selectionName,'Process') -cne $record) { throw 'Selection record readback failed.' }
    Write-Host "Selected installation: $VMName"
    Write-Host "Selected configuration: $config"
    Write-Host 'Installation identity selection: PASS'
    Write-Host 'Continue in this elevated PowerShell session. In a new session, run AWX-002.3 and choose Resume.'
    $status = 'PASS'
} catch {
    Write-Host "ERROR: $($_.Exception.Message)"
    throw
} finally {
    if ($status -ne 'PASS') { [Environment]::SetEnvironmentVariable($selectionName,$null,'Process') }
    Write-Host "=== END AWX-002.3 R04 | $status ==="
}
