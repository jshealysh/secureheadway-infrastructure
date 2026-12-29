#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Complete one AWX-005 Kubernetes prerequisite step per invocation.
.DESCRIPTION
  R04: exact AWX-003V R08 result IDs and coordinated A.8.1 evidence lineage; use archived guides for older revisions.
 R01 uses approved AWX-005 settings and completed AWX-004 evidence.
 Run on the Hyper-V host under the installation Windows account. Uses verified
 installation artifacts and VM-scoped SSH trust; no guessed disk or credentials.
 No disk creation, formatting, forced power off, firewall change or rollback.
 Guest script is supplied by the pinned runbook launcher.
#>
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$GuestScriptPath,[string]$ConfigurationPath)
$ErrorActionPreference = 'Stop'
$GuestDigest = 'ADA5852A2012C21C490E46B53BAF62D440B02BE06E7AACC3084265787D93B1B3'
$lock = $null
$step = 0
$stageName = 'initialization'
$status = 'FAIL'

function Guard([bool]$Condition,[string]$Message) {
    if (!$Condition) { throw $Message }
}
# Validate the complete, exact AWX-003V R08 evidence schema before any dependent work.
# Retain the existing fail-closed producer revision/identity guard separately.
function Test-Awx003VResults($Results) {
    $required = @((1..13 | ForEach-Object { 'VM-V{0:D2}' -f $_ }) + (1..19 | ForEach-Object { 'OS-V{0:D2}' -f $_ }))
    $records = @($Results)
    if ($records.Count -ne $required.Count) { return $false }
    $seen = @()
    foreach ($record in $records) {
        if ($null -eq $record -or $record.Id -isnot [string] -or $record.Status -isnot [string]) { return $false }
        if ($record.Status -cne 'PASS' -or $required -cnotcontains $record.Id -or $seen -ccontains $record.Id) { return $false }
        $seen += $record.Id
    }
    return $true
}
function LocalPath([string]$Path) {
    Guard ($Path -match '^[A-Za-z]:\\' -and !$Path.Substring(2).Contains(':')) 'A local drive path is required.'
    $full = [IO.Path]::GetFullPath($Path)
    $parent = $full
    while ($parent) {
        if (Test-Path -LiteralPath $parent) {
            Guard (!((Get-Item -LiteralPath $parent -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) "Reparse point not supported: $parent"
        }
        $next = Split-Path $parent -Parent
        if ($next -eq $parent) { break }
        $parent = $next
    }
    $full
}
function ReadJson([string]$Path) {
    Get-Content -LiteralPath (LocalPath $Path) -Raw | ConvertFrom-Json
}
function Digest([string]$Path) {
    (Get-FileHash -LiteralPath (LocalPath $Path) -Algorithm SHA256).Hash
}
function Approve([string]$Message) {
    if ((Read-Host "$Message (Y/N)") -ine 'Y') { throw 'Cancelled; no further operations performed.' }
}
function HostChecks {
    $null = LocalPath $osPath
    $null = LocalPath $dbPath
    $current = Get-VM -Name $name
    Guard ($current.Id.ToString() -eq $vmid -and $current.Generation -eq 2 -and !$current.AutomaticCheckpointsEnabled) 'VM identity, generation or checkpoint setting differs.'
    Guard (@(Get-VMSnapshot -VM $current).Count -eq 0) 'Unexpected checkpoints: stop and review.'
    Guard (@(Get-VMDvdDrive -VM $current | Where-Object Path).Count -eq 0) 'Installation media must be detached.'
    $disks = @(Get-VMHardDiskDrive -VM $current)
    $os = @($disks | Where-Object {$_.Path -ieq $osPath -and $_.ControllerType -eq 'SCSI' -and $_.ControllerNumber -eq 0 -and $_.ControllerLocation -eq 0})
    Guard ($os.Count -eq 1) 'Expected OS disk at SCSI 0:0 not found.'
    $osInfo = Get-VHD -Path $osPath
    Guard ($osInfo.Size -eq $osBytes -and $osInfo.VhdType -eq 'Dynamic' -and !$osInfo.ParentPath) 'OS disk capacity/type/chain mismatch.'
    Guard ($disks.Count -eq 2) 'Expected exactly two attached VM disks.'
    $db = @($disks | Where-Object {$_.Path -ieq $dbPath -and $_.ControllerType -eq 'SCSI' -and $_.ControllerNumber -eq 0 -and $_.ControllerLocation -eq $slot})
    Guard ($db.Count -eq 1) 'Recorded database disk not attached to the reserved SCSI slot.'
    $vhd = Get-VHD -Path $dbPath
    Guard ($vhd.Size -eq $dbBytes -and $vhd.VhdType -eq 'Dynamic' -and !$vhd.ParentPath -and $vhd.VhdFormat -eq 'VHDX') 'Database disk capacity/type/chain mismatch.'
    if ($attachedId) {
        Guard ([string]$vhd.DiskIdentifier -eq $attachedId) 'Database VHDX identifier changed.'
    }
    Guard ((Digest $cp) -eq $cfgHash -and (Digest $storageEvidencePath) -eq $storageHash) 'Installation configuration or AWX-004 evidence changed.'
    # Check registered VM references; also ensure the recorded DB path cannot be a
    # directory under another VM's configuration/checkpoint directory.
    foreach ($other in @(Get-VM)) {
        if ($other.Id -eq $current.Id) { continue }
        foreach ($ref in @($other.Path,$other.ConfigurationLocation,$other.CheckpointFileLocation,$other.SmartPagingFilePath)) {
            if ($ref) {
                $prefix = $ref.TrimEnd('\') + '\'
                Guard (!$dbPath.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase) -and $dbPath -ine $ref) "DB path overlaps another VM: $($other.Name)"
            }
        }
        foreach ($drive in @(Get-VMHardDiskDrive -VM $other)) {
            $p = $drive.Path
            while ($p) {
                Guard ($p -ine $dbPath) "DB disk referenced by another VM: $($other.Name)"
                $p = (Get-VHD -Path $p).ParentPath
            }
        }
        foreach ($dvd in @(Get-VMDvdDrive -VM $other)) {
            Guard ($dvd.Path -ine $dbPath) "DB path referenced as media by another VM: $($other.Name)"
        }
    }
    $nic = @(Get-VMNetworkAdapter -VM $current)
    Guard ($nic.Count -eq 1 -and $nic[0].SwitchName -eq $c.Network.VirtualSwitchName -and $nic[0].MacAddress -eq $c.Network.MacAddress -and !$nic[0].DynamicMacAddressEnabled) 'Recorded network adapter changed.'
    Guard ((Get-VMSwitch -Name $c.Network.VirtualSwitchName).SwitchType -eq 'External') 'Recorded switch is not external.'
    Write-Host 'Hyper-V identity and disk topology: PASS'
}
function ResolveTarget {
    $current = Get-VM -Name $name
    Guard ($current.State -eq 'Running') 'Start Ubuntu before running a guest operation.'
    $ip = [string]$c.Network.IPv4Address
    if ($c.Network.Mode -eq 'DHCP') {
        $ips = @((Get-VMNetworkAdapter -VM $current).IPAddresses | Where-Object {$_ -match '^\d+\.\d+\.\d+\.\d+$' -and $_ -notmatch '^(169\.254\.|127\.)'})
        Guard ($ips.Count -eq 1) 'Cannot identify unique DHCP address.'
        $ip = $ips[0]
    }
    $parsed = $null
    Guard ([Net.IPAddress]::TryParse($ip,[ref]$parsed) -and $parsed.AddressFamily -eq 'InterNetwork') 'Invalid guest address.'
    "$($c.Ubuntu.Username)@$ip"
}
# Quote arguments for CreateProcess without losing embedded OpenSSH option quotes.
function NativeArgument([string]$Value) {
    $quoted = [regex]::Replace($Value,'(\\*)"', '$1$1\"')
    $quoted = [regex]::Replace($quoted,'(\\+)$', '$1$1')
    '"' + $quoted + '"'
}
function Guest([string]$operation) {
    # Send the verified guest body inside an authenticated SSH command. The root
    # wrapper rechecks exact bytes before invoking it. Base64 avoids PS 5.1 native
    # quoting issues; it is transport encoding, not encryption.
    $target = ResolveTarget
    Guard ((Digest $cp) -eq $cfgHash -and (Digest $storageEvidencePath) -eq $storageHash) 'Configuration or storage evidence changed before guest execution.'
    Guard ((Digest $GuestScriptPath) -eq $GuestDigest) 'Guest script integrity changed.'
    # Compress only for command-line length; verify decoded original bytes on Ubuntu.
    $memory = [IO.MemoryStream]::new()
    $gzip = [IO.Compression.GZipStream]::new($memory,[IO.Compression.CompressionMode]::Compress,$true)
    try {
        $bytes = [IO.File]::ReadAllBytes($GuestScriptPath)
        $gzip.Write($bytes,0,$bytes.Length)
    } finally { $gzip.Dispose() }
    $payload = [Convert]::ToBase64String($memory.ToArray())
    $memory.Dispose()
    $rootWrapper = @'
set -euo pipefail
umask 077
f=$(mktemp)
trap 'rm -f -- "$f"' EXIT
printf '%s' "$1" | base64 -d | gzip -dc > "$f"
actual=$(sha256sum "$f")
test "${actual%% *}" = "$2"
shift 2
bash "$f" "$@"
'@
    $wrapper = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($rootWrapper.Replace([string][char]13,'') + "`n"))
    $attempt = [guid]::NewGuid().ToString('N')
    $remote = "echo $wrapper | base64 -d | sudo -- bash -s -- $payload $($GuestDigest.ToLowerInvariant()) $operation $vmid $cfgHash $token $attempt $($c.Ubuntu.Hostname) $osBytes $dbBytes $slot $storageToken $machineId $rootUuid $partUuid $fsUuid"
    Guard ($remote.Length -lt 27000) 'Guest command exceeds safe Windows command-line size.'
    Write-Host "Guest operation: $operation; endpoint: $target"
    Write-Host 'Enter SSH passphrase/password and sudo password only at native prompts.'
    # Inherit the console directly; PowerShell stdout capture can buffer sudo prompts.
    $launch = [Diagnostics.ProcessStartInfo]::new()
    $launch.FileName = $ssh
    $launch.Arguments = ((@($sshArgs) + @('-tt',$target,$remote) | ForEach-Object { NativeArgument $_ }) -join ' ')
    Guard ($launch.Arguments.Length -lt 30000) 'SSH command line exceeds safe Windows limit.'
    $launch.UseShellExecute = $false
    $launch.CreateNoWindow = $false
    $process = [Diagnostics.Process]::Start($launch)
    try { $process.WaitForExit(); $rc = $process.ExitCode } finally { $process.Dispose() }
    Guard ($rc -eq 0) "Guest operation failed (SSH exit $rc). Stop; inspect guest console/evidence before retry."
    # Retrieve only the root-owned, non-secret evidence, with a fresh strict SSH
    # session. Attempt ID prevents acceptance of an older successful report.
    $old = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $output = @(& $ssh @sshArgs '-T' $target "cat -- /var/lib/secureheadway-awx-005/$vmid/evidence.json")
        $readExit = $LASTEXITCODE
    } finally { $ErrorActionPreference = $old }
    Guard ($readExit -eq 0) 'Guest evidence retrieval failed; do not repeat a mutation.'
    $result = ($output -join "`n") | ConvertFrom-Json
    Guard ($result.status -eq 'PASS' -and $result.stage -eq $operation -and $result.attempt -eq $attempt -and $result.token -eq $token -and $result.vmid -eq $vmid -and $result.config -eq $cfgHash -and [long]$result.db_bytes -eq $dbBytes -and [long]$result.os_bytes -eq $osBytes -and $result.storage_token -ceq $storageToken -and $result.machine -ceq $machineId -and $result.root_uuid -ceq $rootUuid -and $result.partuuid -ceq $partUuid -and $result.fs_uuid -ceq $fsUuid) 'Guest evidence does not match this operation.'
    $result
}
function GracefulOff {
    $current = Get-VM -Name $name
    Guard ($current.Id.ToString() -eq $vmid -and $current.State -eq 'Running') 'Expected running target VM.'
    Stop-VM -VM $current
    Guard ((Get-VM -Name $name).State -eq 'Off') 'Guest did not shut down normally; do not force power off.'
}
function StartTarget {
    $current = Get-VM -Name $name
    Guard ($current.Id.ToString() -eq $vmid -and $current.State -eq 'Off') 'Expected stopped target VM.'
    Start-VM -VM $current
    Guard ((Get-VM -Name $name).State -eq 'Running') 'VM did not start.'
}
function SaveEvidence($guestResult) {
    $path = Join-Path $vd ('AWX-005-Step-{0:D2}.json' -f $step)
    $tmp = Join-Path $vd ('.awx005-' + [guid]::NewGuid().ToString('N') + '.tmp')
    $entry = [ordered]@{
        Revision='R04'; Status='PASS'; Step=$step; Activity=$stageName
        VMName=$name; VMId=$vmid; ConfigurationSHA256=$cfgHash; RunToken=$token
        OSDiskPath=$osPath; DatabaseDiskPath=$dbPath; DatabaseCapacityGiB=$dbBytes/1GB
        DatabaseVhdIdentifier=$attachedId; ControllerNumber=0; ControllerLocation=$slot
        StorageEvidenceSHA256=$storageHash; StorageRunToken=$storageToken
        Guest=$guestResult; TimestampUtc=[DateTime]::UtcNow.ToString('o')
    }
    try {
        $entry | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $tmp -Encoding UTF8
        # Never overwrite a completed step.
        [IO.File]::Move($tmp,$path)
        Write-Host "Evidence: $path"
    } finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force } }
}

Write-Host '=== BEGIN AWX-005 R04 ==='
try {
    Guard ($PSVersionTable.PSEdition -eq 'Desktop' -and $PSVersionTable.PSVersion.Major -eq 5 -and $PSVersionTable.PSVersion.Minor -eq 1 -and [Environment]::Is64BitProcess) 'Use Windows PowerShell 5.1 x64.'
    Import-Module Hyper-V
    Guard ((Digest $GuestScriptPath) -eq $GuestDigest) 'Guest script integrity mismatch.'
    $GuestScriptPath = LocalPath $GuestScriptPath
    if (!$ConfigurationPath) {
        $p = [Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','Process')
        $u = [Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','User')
        Guard (!$p -or !$u -or $p -ieq $u) 'Conflicting configuration pointers.'
        $ConfigurationPath = if ($p) {$p} else {$u}
    }
    if (!$ConfigurationPath) { $ConfigurationPath = Read-Host 'Full path to InstallationConfiguration.json' }
    $base = ReadJson $ConfigurationPath
    $name = [string]$base.VMName
    Guard ($base.SchemaVersion -eq '1.0' -and $name -cmatch '^[a-z0-9][a-z0-9-]{0,62}$') 'Invalid installation identity.'
    $root = Join-Path (LocalPath $base.InstallationRoot) "VirtualMachines\$name"
    Guard ((LocalPath $ConfigurationPath) -ieq (Join-Path $root 'Configuration\InstallationConfiguration.json')) 'Configuration pointer mismatch.'
    $cp = Join-Path $root 'Configuration\VMConfiguration.json'
    $vd = LocalPath (Join-Path $root 'Verification')
    $lock = [IO.File]::Open((LocalPath (Join-Path $vd '.awx005.lock')),'OpenOrCreate','ReadWrite','None')
    $c = ReadJson $cp
    $ready = ReadJson (Join-Path $vd 'InstallationReadinessVerification.json')
    $prep = ReadJson (Join-Path $vd 'VMPreparationVerification.json')
    $verified = ReadJson (Join-Path $vd 'VMInstallationVerification.json')
    $cfgHash = Digest $cp
    $vm = Get-VM -Name $name
    $vmid = $vm.Id.ToString()
    Guard ($c.VMName -ceq $name -and $ready.VMName -ceq $name -and $prep.VMName -ceq $name -and $verified.VMName -ceq $name -and $ready.Status -eq 'READY_FOR_INSTALLATION' -and $prep.Status -eq 'INSTALLATION_STARTED' -and $ready.Revision -ceq 'R11' -and $prep.Revision -ceq 'R09' -and $verified.Revision -ceq 'R08' -and $verified.Status -eq 'PASS' -and $ready.ConfigurationSHA256 -eq $cfgHash -and $prep.ConfigurationSHA256 -eq $cfgHash -and $prep.VMId -eq $vmid) 'AWX-002.6-12 R11 readiness, AWX-003 R09 preparation and AWX-003V R08 PASS with matching installation identity are required.'
    Guard (Test-Awx003VResults $verified.Results) 'Expected all 32 unique required AWX-003V R08 checks with PASS status.'
    Guard ($c.Ubuntu.Hostname -cmatch '^[a-z0-9][a-z0-9-]{0,62}$' -and $c.Ubuntu.Username -cmatch '^[a-z_][a-z0-9_-]*$') 'Invalid guest identity.'
    $osPath = LocalPath $c.Storage.OSDiskPath
    $dbPath = LocalPath $c.Storage.DatabaseDiskPath
    Guard ($osPath -ine $dbPath -and $dbPath -match '\.vhdx$' -and $c.Storage.Allocation -eq 'Dynamic') 'Invalid or overlapping storage configuration.'
    Guard ([string]$c.Storage.OSDiskCapacityGiB -match '^\d+$' -and [string]$c.Storage.DatabaseDiskCapacityGiB -match '^\d+$') 'Invalid configured disk capacities.'
    $osBytes = [long]$c.Storage.OSDiskCapacityGiB * 1GB
    $dbBytes = [long]$c.Storage.DatabaseDiskCapacityGiB * 1GB
    Guard ($osBytes -ge 25GB -and $dbBytes -ge 10GB -and $dbBytes -le (65536 * 1GB)) 'Capacity outside the approved installation range.'
    $slot = 3
    # Read completed storage evidence; do not rerun OS-only AWX-003V.
    $storageEvidencePath = Join-Path $vd 'AWX-004-Step-07.json'
    $storageHash = Digest $storageEvidencePath
    $storage = ReadJson $storageEvidencePath
    Guard ($storage.Status -eq 'PASS' -and $storage.Revision -ceq 'R05' -and $storage.Step -eq 7 -and $storage.VMId -eq $vmid -and $storage.ConfigurationSHA256 -eq $cfgHash -and $storage.OSDiskPath -ieq $osPath -and $storage.DatabaseDiskPath -ieq $dbPath -and [long]$storage.DatabaseCapacityGiB -eq $dbBytes/1GB -and $storage.ControllerNumber -eq 0 -and $storage.ControllerLocation -eq $slot) 'Matching AWX-004 R03 Step 7 PASS is required.'
    $attachedId = [string]$storage.DatabaseVhdIdentifier
    $storageToken = [string]$storage.RunToken
    $g = $storage.Guest
    $machineId = [string]$g.machine
    $rootUuid = [string]$g.root_uuid
    $partUuid = [string]$g.partuuid
    $fsUuid = [string]$g.fs_uuid
    $uuidPattern = '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
    Guard ($attachedId -and $storageToken -cmatch '^[0-9a-f]{32}$' -and $machineId -cmatch '^[0-9a-f]{32}$' -and $rootUuid -cmatch $uuidPattern -and $partUuid -cmatch $uuidPattern -and $fsUuid -cmatch $uuidPattern -and $g.status -eq 'PASS' -and $g.stage -eq 'verify' -and $g.vmid -eq $vmid -and $g.config -eq $cfgHash -and $g.token -ceq $storageToken -and $g.mount -eq '/var/lib/awx-postgresql' -and [long]$g.os_bytes -eq $osBytes -and [long]$g.db_bytes -eq $dbBytes) 'Incomplete or mismatched AWX-004 guest proof.'
    $token = [guid]::NewGuid().ToString('N')
    $done = 0
    $operations = @('','baseline','swap','modules','sysctl','verify')
    foreach ($i in 1..5) {
        $evidence = Join-Path $vd ('AWX-005-Step-{0:D2}.json' -f $i)
        if (!(Test-Path -LiteralPath $evidence)) { continue }
        Guard ($i -eq ($done + 1)) 'Non-contiguous prerequisite evidence; stop and review.'
        $prior = ReadJson $evidence
        Guard ($prior.Status -eq 'PASS' -and $prior.Revision -ceq 'R04' -and $prior.Step -eq $i -and $prior.VMId -eq $vmid -and $prior.ConfigurationSHA256 -eq $cfgHash -and $prior.StorageEvidenceSHA256 -eq $storageHash -and $prior.StorageRunToken -ceq $storageToken -and $prior.DatabaseVhdIdentifier -eq $attachedId) 'Prior prerequisite evidence does not match this installation.'
        if ($i -eq 1) { $token = [string]$prior.RunToken }
        Guard ($token -cmatch '^[0-9a-f]{32}$' -and $prior.RunToken -ceq $token -and $prior.Guest.status -eq 'PASS' -and $prior.Guest.stage -eq $operations[$i] -and $prior.Guest.token -ceq $token -and $prior.Guest.vmid -eq $vmid -and $prior.Guest.config -eq $cfgHash -and $prior.Guest.storage_token -ceq $storageToken -and $prior.Guest.machine -ceq $machineId -and $prior.Guest.fs_uuid -ceq $fsUuid) 'Prior guest evidence mismatch.'
        $done = $i
    }
    $step = $done + 1
    if ($done -eq 5) { Write-Host 'AWX-005 already completed; prior evidence, not fresh verification.'; $status='ALREADY_COMPLETE'; return }
    $stageName = @('','Verify prerequisites','Disable swap','Configure persistent kernel modules','Configure persistent kernel network parameters','Restart and verify')[$step]
    Write-Host "AWX-005.$step - $stageName"
    Write-Host "Target: $name | Database disk: $($dbBytes/1GB) GiB | $dbPath"
    HostChecks
    Guard ((Get-VM -Name $name).State -eq 'Running') 'The target VM must be running before this step.'
    $alias = "awx-$vmid"
    $trust = LocalPath (Join-Path $vd ($alias + '.known_hosts'))
    $record = (Get-Content -LiteralPath $trust -Raw).Trim()
    Guard ($record -cmatch ('^' + [regex]::Escape($alias) + ' ssh-ed25519 [A-Za-z0-9+/]+={0,2}$')) 'Missing or invalid installation-specific SSH trust. Never bypass it.'
    $ssh = (Get-Command ssh.exe -CommandType Application).Source
    $sshArgs = @('-F','NUL','-o',('UserKnownHostsFile="' + $trust.Replace('\','/') + '"'),'-o','GlobalKnownHostsFile=NUL','-o',"HostKeyAlias=$alias",'-o','HostKeyAlgorithms=ssh-ed25519','-o','UpdateHostKeys=no','-o','CheckHostIP=no','-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=15','-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
    if ($c.SSH.Mode -eq 'Key') {
        $key = LocalPath $c.SSH.PrivateKeyPath
        Guard (Test-Path -LiteralPath $key -PathType Leaf) 'Missing configured private key.'
        $sshArgs += @('-i',$key,'-o','IdentitiesOnly=yes','-o','PreferredAuthentications=publickey','-o','PasswordAuthentication=no','-o','KbdInteractiveAuthentication=no')
    } elseif ($c.SSH.Mode -eq 'Password') {
        $sshArgs += @('-o','PreferredAuthentications=password','-o','PubkeyAuthentication=no')
    } else { throw 'Unsupported SSH authentication mode.' }
    $guestResult = $null
    switch ($step) {
        1 {
            HostChecks
            $guestResult = Guest 'baseline'
        }
        2 {
            Approve 'Confirm no existing container workloads; back up fstab and disable verified OS-backed swap while preserving the swap file'
            HostChecks
            $guestResult = Guest 'swap'
        }
        3 {
            Approve 'Load overlay and br_netfilter and persist the module configuration'
            HostChecks
            $guestResult = Guest 'modules'
        }
        4 {
            Approve 'Enable IPv4 forwarding and bridge IPv4 netfilter and persist these two settings'
            HostChecks
            $guestResult = Guest 'sysctl'
        }
        5 {
            Approve "Gracefully shut down and restart $name to verify Kubernetes prerequisites and storage"
            HostChecks
            $before = Guest 'pre-restart'
            HostChecks
            GracefulOff
            HostChecks
            StartTarget
            Read-Host 'Wait until Ubuntu has booted, then press Enter (do not manually restore settings or mount storage)' | Out-Null
            HostChecks
            $guestResult = Guest 'verify'
            Guard ($guestResult.pre_restart_boot -eq $before.boot -and $guestResult.restart_boot -ne $before.boot) 'New boot not independently verified.'
        }
    }
    HostChecks
    SaveEvidence $guestResult
    $status = 'PASS'
    if ($step -eq 5) { Write-Host 'AWX-005 Ubuntu prerequisites verified. Ready for AWX-006.' }
    else { Write-Host "Run the same launcher again for AWX-005.$($step+1)." }
} catch {
    Write-Host "AWX-005 stopped: $($_.Exception.Message)"
    throw
} finally {
    if ($lock) { $lock.Dispose() }
    Write-Host "=== END AWX-005 R04 | Step $step | $status ==="
}
