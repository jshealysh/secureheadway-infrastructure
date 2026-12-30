#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Complete one approved AWX application installation activity per invocation.
.DESCRIPTION
  R09: local smoke project; exact AWX-003V R08 result IDs and coordinated A.8.1 evidence lineage; use archived guides for older revisions.
 R03 consumes completed AWX-004/005/006/007 evidence and approved application pins.
 Run on the Hyper-V host under the installation Windows account. Uses verified
 installation artifacts and VM-scoped SSH trust; no guessed disk or credentials.
 No disk creation, formatting, forced power off, firewall change or rollback.
 Interrupted mutations require review; no automatic replay.
 Guest script is supplied by the pinned runbook launcher.
#>
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$GuestScriptPath,[Parameter(Mandatory=$true)][string]$SmokePlaybookPath,[string]$ConfigurationPath,[ValidatePattern('^[a-f0-9]{64}$')][string]$RecoveryArchiveSHA256)
$ErrorActionPreference = 'Stop'
$GuestDigest = 'FC5700BA993CCB205614A1BA1625A04BB3F010BDAC864173DDB16B2A1266AEDF'
$Version = 'v1.37.4+k3s1'
$OperatorVersion = '2.19.1'
$SourceCommit = 'dd37ebd440edf953d822f2c134833a44a8e77532'
$previousAttempt = 'none'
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
    Guard ((Digest $cp) -eq $cfgHash -and (Digest $storageEvidencePath) -eq $storageHash -and (Digest $prereqPath) -eq $prereqHash -and (Digest $k3sPath) -eq $k3sHash -and (Digest $opPath) -eq $opHash) 'Installation configuration or AWX-004/005 evidence changed.'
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
# Invoke OpenSSH directly so native passphrase and password prompts retain the console.
function NativeConsole([string]$Executable,[string[]]$Arguments,[string]$WorkingDirectory) {
    $info = [Diagnostics.ProcessStartInfo]::new()
    $info.FileName = $Executable
    $info.Arguments = (($Arguments | ForEach-Object { NativeArgument $_ }) -join ' ')
    Guard ($info.Arguments.Length -lt 30000) 'Native command line exceeds safe Windows limit.'
    if ($WorkingDirectory) { $info.WorkingDirectory = $WorkingDirectory }
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $false
    $p = [Diagnostics.Process]::Start($info)
    try { $p.WaitForExit(); $rc = $p.ExitCode } finally { $p.Dispose() }
    Guard ($rc -eq 0) "Native operation failed (exit $rc); stop and inspect evidence."
}

function Guest([string]$operation) {
    # Upload the verified guest body over installation-scoped SCP. The short
    # root wrapper independently verifies the file before executing it.
    $target = ResolveTarget
    Guard ((Digest $cp) -eq $cfgHash -and (Digest $storageEvidencePath) -eq $storageHash -and (Digest $prereqPath) -eq $prereqHash -and (Digest $k3sPath) -eq $k3sHash -and (Digest $opPath) -eq $opHash) 'Configuration or storage evidence changed before guest execution.'
    Guard ((Digest $GuestScriptPath) -eq $GuestDigest) 'Guest script integrity changed.'
    $attempt = [guid]::NewGuid().ToString('N')
    $dest = "/tmp/secureheadway-awx008-$attempt.sh"
    $scp = (Get-Command scp.exe -CommandType Application).Source
    NativeConsole $scp (@($sshArgs) + @((Split-Path $GuestScriptPath -Leaf),($target + ':' + $dest))) (Split-Path $GuestScriptPath -Parent)
    Guard ((Digest $GuestScriptPath) -eq $GuestDigest) 'Guest script integrity changed after upload.'
    $rootWrapper = @'
set -euo pipefail
umask 077
f=$(mktemp)
input=$1
trap 'rm -f -- "$f" "$input"' EXIT
python3 -I - "$input" "$f" "$2" <<'PYCODE'
import os,sys,stat,hashlib,re
src,dest,expected=sys.argv[1:]
assert re.fullmatch(r"/tmp/secureheadway-awx008-[a-f0-9]{32}\.sh",src)
fd=os.open(src,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK)
with os.fdopen(fd,"rb") as fp:
    st=os.fstat(fp.fileno());assert stat.S_ISREG(st.st_mode) and 0<st.st_size<=128000
    raw=fp.read(128001)
assert len(raw)==st.st_size and hashlib.sha256(raw).hexdigest()==expected
with open(dest,"wb") as out:out.write(raw)
PYCODE
shift 2
bash "$f" "$@"
'@
    $wrapper = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($rootWrapper.Replace([string][char]13,'') + [char]10))
    $login = if ($operation -eq 'verify') { 'yes' } else { 'no' }
    $recovery = if ($RecoveryArchiveSHA256) { $RecoveryArchiveSHA256 } else { 'no' }
    $smokeBytes = [IO.File]::ReadAllBytes((LocalPath $SmokePlaybookPath))
    Guard ($smokeBytes.Length -eq 720 -and (Digest $SmokePlaybookPath) -eq '16618F2857B92D3CDBC0603BD4BDD2C6707D055892B0791EA42B3B32063669E5') 'Local smoke playbook differs.'
    $smokeHasher = [Security.Cryptography.SHA256]::Create()
    try { Guard ([BitConverter]::ToString($smokeHasher.ComputeHash($smokeBytes)).Replace('-','') -eq '16618F2857B92D3CDBC0603BD4BDD2C6707D055892B0791EA42B3B32063669E5') 'Local smoke bytes differ.' } finally { $smokeHasher.Dispose() }
    $smokeB64 = [Convert]::ToBase64String($smokeBytes)
    $remote = "echo $wrapper | base64 -d | sudo -- bash -s -- $dest $($GuestDigest.ToLowerInvariant()) $operation $vmid $cfgHash $token $attempt $($c.Ubuntu.Hostname) $osBytes $dbBytes $slot $storageToken $machineId $rootUuid $partUuid $fsUuid $prereqToken $($target.Split('@')[1]) auto $($k3s.RunToken) $($k3s.Guest.attempt) $($op.RunToken) $($op.Guest.attempt) $previousAttempt $login $recovery $smokeB64"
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
        $output = @(& $ssh @sshArgs '-T' $target "cat -- /var/lib/secureheadway-awx-008/$vmid/evidence.json")
        $readExit = $LASTEXITCODE
    } finally { $ErrorActionPreference = $old }
    Guard ($readExit -eq 0) 'Guest evidence retrieval failed; do not repeat a mutation.'
    $result = ($output -join "`n") | ConvertFrom-Json
    Guard ($result.status -eq 'PASS' -and $result.stage -eq $operation -and $result.attempt -eq $attempt -and $result.token -eq $token -and $result.vmid -eq $vmid -and $result.config -eq $cfgHash -and [long]$result.db_bytes -eq $dbBytes -and [long]$result.os_bytes -eq $osBytes -and $result.storage_token -ceq $storageToken -and $result.machine -ceq $machineId -and $result.root_uuid -ceq $rootUuid -and $result.partuuid -ceq $partUuid -and $result.fs_uuid -ceq $fsUuid -and $result.prereq_token -ceq $prereqToken -and $result.version -ceq $Version -and [int]$result.pv_gib -eq 80) 'Guest evidence does not match this operation.'
    Guard ($result.ip -ceq $target.Split('@')[1] -and $result.k3s_token -ceq $k3s.RunToken -and $result.k3s_attempt -ceq $k3s.Guest.attempt -and $result.node_uid -ceq $k3s.Guest.node_uid -and $result.pv_uid -ceq $k3s.Guest.pv_uid -and $result.operator_version -ceq $OperatorVersion -and $result.source_commit -ceq $SourceCommit -and $result.operator_token -ceq $op.RunToken -and $result.operator_attempt -ceq $op.Guest.attempt) 'Guest evidence does not match approved operator/K3s evidence.'
    Guard ($result.recovery_archive -ceq $recovery) 'Recovery selection does not match guest evidence.'
    Guard ($result.nginx_preflight_version -ceq '1.24.0-2ubuntu7.23' -and $result.nginx_preflight_plan_sha256 -cmatch '^[a-f0-9]{64}$') 'Missing exact NGINX preflight evidence.'
    Guard ($result.smoke_sha256 -ceq '16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5') 'Guest local smoke source digest differs.'
    $result
}
function MarkMutation {
    $pending = Join-Path $vd 'AWX-008-Pending.json'
    Guard (!(Test-Path -LiteralPath $pending)) 'A previous mutation needs review.'
    $record = [ordered]@{Revision='R09'; Status='IN_PROGRESS'; Step=$step; RunToken=$token; VMId=$vmid; TimestampUtc=[DateTime]::UtcNow.ToString('o')}
    $record | ConvertTo-Json | Set-Content -LiteralPath $pending -Encoding UTF8
}
function SaveEvidence($guestResult) {
    $path = Join-Path $vd ('AWX-008-Step-{0:D2}.json' -f $step)
    $tmp = Join-Path $vd ('.awx008-' + [guid]::NewGuid().ToString('N') + '.tmp')
    $entry = [ordered]@{
        Revision='R09'; Status='PASS'; Step=$step; Activity=$stageName
        VMName=$name; VMId=$vmid; ConfigurationSHA256=$cfgHash; RunToken=$token
        OSDiskPath=$osPath; DatabaseDiskPath=$dbPath; DatabaseCapacityGiB=$dbBytes/1GB
        DatabaseVhdIdentifier=$attachedId; ControllerNumber=0; ControllerLocation=$slot
        StorageEvidenceSHA256=$storageHash; StorageRunToken=$storageToken
        PrerequisiteEvidenceSHA256=$prereqHash; PrerequisiteRunToken=$prereqToken
        K3sEvidenceSHA256=$k3sHash; K3sRunToken=$k3s.RunToken; Version=$Version; PVCapacityGiB=80
        OperatorVersion=$OperatorVersion; SourceCommit=$SourceCommit
        OperatorEvidenceSHA256=$opHash; OperatorRunToken=$op.RunToken
        Guest=$guestResult; TimestampUtc=[DateTime]::UtcNow.ToString('o')
    }
    try {
        $entry | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $tmp -Encoding UTF8
        # Never overwrite a completed step.
        [IO.File]::Move($tmp,$path)
        Write-Host "Evidence: $path"
    } finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force } }
}

Write-Host '=== BEGIN AWX-008 R09 ==='
try {
    Guard ($PSVersionTable.PSEdition -eq 'Desktop' -and $PSVersionTable.PSVersion.Major -eq 5 -and $PSVersionTable.PSVersion.Minor -eq 1 -and [Environment]::Is64BitProcess) 'Use Windows PowerShell 5.1 x64.'
    Import-Module Hyper-V
    Guard ((Digest $GuestScriptPath) -eq $GuestDigest) 'Guest script integrity mismatch.'
    $GuestScriptPath = LocalPath $GuestScriptPath
    Guard ((Digest $SmokePlaybookPath) -eq '16618F2857B92D3CDBC0603BD4BDD2C6707D055892B0791EA42B3B32063669E5') 'Smoke playbook integrity mismatch.'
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
    $lock = [IO.File]::Open((LocalPath (Join-Path $vd '.awx008.lock')),'OpenOrCreate','ReadWrite','None')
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
    Guard ($storage.Status -eq 'PASS' -and $storage.Revision -ceq 'R05' -and $storage.Step -eq 7 -and $storage.VMId -eq $vmid -and $storage.ConfigurationSHA256 -eq $cfgHash -and $storage.OSDiskPath -ieq $osPath -and $storage.DatabaseDiskPath -ieq $dbPath -and [long]$storage.DatabaseCapacityGiB -eq $dbBytes/1GB -and $storage.ControllerNumber -eq 0 -and $storage.ControllerLocation -eq $slot) 'Matching AWX-004 R04 Step 7 PASS is required.'
    $attachedId = [string]$storage.DatabaseVhdIdentifier
    $storageToken = [string]$storage.RunToken
    $g = $storage.Guest
    $machineId = [string]$g.machine
    $rootUuid = [string]$g.root_uuid
    $partUuid = [string]$g.partuuid
    $fsUuid = [string]$g.fs_uuid
    $uuidPattern = '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
    Guard ($attachedId -and $storageToken -cmatch '^[0-9a-f]{32}$' -and $machineId -cmatch '^[0-9a-f]{32}$' -and $rootUuid -cmatch $uuidPattern -and $partUuid -cmatch $uuidPattern -and $fsUuid -cmatch $uuidPattern -and $g.status -eq 'PASS' -and $g.stage -eq 'verify' -and $g.vmid -eq $vmid -and $g.config -eq $cfgHash -and $g.token -ceq $storageToken -and $g.mount -eq '/var/lib/awx-postgresql' -and [long]$g.os_bytes -eq $osBytes -and [long]$g.db_bytes -eq $dbBytes) 'Incomplete or mismatched AWX-004 guest proof.'
    $prereqPath = Join-Path $vd 'AWX-005-Step-05.json'
    $prereqHash = Digest $prereqPath
    $pr = ReadJson $prereqPath
    $prereqToken = [string]$pr.RunToken
    Guard ($pr.Status -eq 'PASS' -and $pr.Revision -ceq 'R04' -and $pr.Step -eq 5 -and $pr.VMId -eq $vmid -and $pr.ConfigurationSHA256 -eq $cfgHash -and $pr.StorageEvidenceSHA256 -eq $storageHash -and $pr.StorageRunToken -ceq $storageToken -and $pr.DatabaseVhdIdentifier -eq $attachedId -and $prereqToken -cmatch '^[0-9a-f]{32}$' -and $pr.Guest.stage -eq 'verify' -and $pr.Guest.status -eq 'PASS' -and $pr.Guest.token -ceq $prereqToken -and $pr.Guest.machine -ceq $machineId -and $pr.Guest.fs_uuid -ceq $fsUuid -and $pr.Guest.restart_boot -ne $pr.Guest.pre_restart_boot) 'Matching AWX-005 R03 Step 5 PASS is required.'
    Guard ($dbBytes -ge 100GB) 'Approved 80 GiB PV requires at least the 100 GiB recorded database disk; review smaller configurations.'

    $k3sPath = Join-Path $vd 'AWX-006-Step-07.json'
    $k3sHash = Digest $k3sPath
    $k3s = ReadJson $k3sPath
    Guard ($k3s.Status -eq 'PASS' -and $k3s.Revision -ceq 'R06' -and $k3s.Step -eq 7 -and $k3s.VMId -eq $vmid -and $k3s.ConfigurationSHA256 -eq $cfgHash -and $k3s.StorageEvidenceSHA256 -eq $storageHash -and $k3s.PrerequisiteEvidenceSHA256 -eq $prereqHash -and $k3s.DatabaseVhdIdentifier -eq $attachedId -and $k3s.Version -ceq $Version -and $k3s.PVCapacityGiB -eq 80 -and $k3s.RunToken -cmatch '^[a-f0-9]{32}$' -and $k3s.Guest.attempt -cmatch '^[a-f0-9]{32}$' -and $k3s.Guest.token -ceq $k3s.RunToken -and $k3s.Guest.status -eq 'PASS' -and $k3s.Guest.stage -eq 'verify' -and $k3s.Guest.restart_boot -ne $k3s.Guest.pre_restart_boot -and $k3s.Guest.runtime_sha256 -cmatch '^[a-f0-9]{64}$' -and $k3s.Guest.runtime_asset_sha256 -cmatch '^[a-f0-9]{64}$' -and $k3s.Guest.archive_sha256 -ceq '9bd1081c012605c23abab108706f6b6e6a21901018c7525ae189893dbfe7dc08' -and $k3s.Guest.system_images_verified -eq $true -and $k3s.Guest.image_identity_sha256 -cmatch '^[a-f0-9]{64}$' -and $k3s.Guest.node_uid -cmatch $uuidPattern -and $k3s.Guest.pv_uid -cmatch $uuidPattern) 'Matching completed AWX-006 R05 Step 7 evidence is required.'

    $opPath = Join-Path $vd 'AWX-007-Step-07.json'
    $opHash = Digest $opPath
    $op = ReadJson $opPath
    Guard ($op.Status -eq 'PASS' -and $op.Revision -ceq 'R06' -and $op.Step -eq 7 -and $op.VMId -eq $vmid -and $op.ConfigurationSHA256 -eq $cfgHash -and $op.StorageEvidenceSHA256 -eq $storageHash -and $op.PrerequisiteEvidenceSHA256 -eq $prereqHash -and $op.K3sEvidenceSHA256 -eq $k3sHash -and $op.DatabaseVhdIdentifier -eq $attachedId -and $op.OperatorVersion -eq $OperatorVersion -and $op.SourceCommit -eq $SourceCommit -and $op.RunToken -cmatch '^[a-f0-9]{32}$' -and $op.Guest.attempt -cmatch '^[a-f0-9]{32}$' -and $op.Guest.stage -eq 'verify' -and $op.Guest.status -eq 'PASS' -and $op.Guest.token -ceq $op.RunToken -and $op.Guest.restart_boot -ne $op.Guest.pre_restart_boot) 'Matching completed AWX-007 R05 Step 7 evidence required.'
    Guard ($c.Network.Mode -eq 'Static') 'AWX-008 R09 HTTPS requires a stable static guest IPv4 address.'
    $token = [guid]::NewGuid().ToString('N')
    $done = 0
    $recoverySelection = if ($RecoveryArchiveSHA256) { $RecoveryArchiveSHA256 } else { 'no' }
    $operations = @('','baseline','registry','prepare','deploy','database','application','https','verify')
    foreach ($i in 1..8) {
        $evidence = Join-Path $vd ('AWX-008-Step-{0:D2}.json' -f $i)
        if (!(Test-Path -LiteralPath $evidence)) { continue }
        Guard ($i -eq ($done + 1)) 'Non-contiguous AWX-008 evidence; stop and review.'
        $prior = ReadJson $evidence
        Guard ($prior.Status -eq 'PASS' -and $prior.Revision -ceq 'R09' -and $prior.Step -eq $i -and $prior.VMId -eq $vmid -and $prior.ConfigurationSHA256 -eq $cfgHash -and $prior.StorageEvidenceSHA256 -eq $storageHash -and $prior.PrerequisiteEvidenceSHA256 -eq $prereqHash -and $prior.K3sEvidenceSHA256 -eq $k3sHash -and $prior.OperatorEvidenceSHA256 -eq $opHash -and $prior.DatabaseVhdIdentifier -eq $attachedId -and $prior.RunToken -cmatch '^[a-f0-9]{32}$') 'Prior AWX-008 evidence mismatch.'
        Guard ($prior.Guest.recovery_archive -ceq $recoverySelection) 'Recovery archive selection changed; use the same explicit SHA for every step.'
        if ($i -eq 1) { $token = $prior.RunToken }
        Guard ($prior.RunToken -ceq $token -and $prior.Guest.status -eq 'PASS' -and $prior.Guest.stage -eq $operations[$i] -and $prior.Guest.attempt -cmatch '^[a-f0-9]{32}$' -and $prior.Guest.token -ceq $token -and $prior.Guest.vmid -eq $vmid -and $prior.Guest.config -eq $cfgHash -and $prior.Guest.operator_token -ceq $op.RunToken -and $prior.Guest.operator_attempt -ceq $op.Guest.attempt) 'Prior guest evidence mismatch.'
        Guard ($prior.Guest.nginx_preflight_version -ceq '1.24.0-2ubuntu7.23' -and $prior.Guest.nginx_preflight_plan_sha256 -cmatch '^[a-f0-9]{64}$') 'Missing exact NGINX preflight evidence.'
        $previousAttempt = $prior.Guest.attempt
        $done = $i
    }
    $step = $done + 1
    $pending = LocalPath (Join-Path $vd 'AWX-008-Pending.json')
    # The R02-specific HTTPS recovery remains in the historical R03 controller.
    # Never replay an interrupted mutation on this new evidence lineage.
    Guard (!(Test-Path -LiteralPath $pending)) 'Pending AWX-008 mutation found; stop and review. No automatic replay for this revision.'
    if ($done -eq 8) { Write-Host 'AWX-008 already completed; prior evidence, not fresh verification.'; $status='ALREADY_COMPLETE'; return }
    $stageName = @('','Verify prerequisites','Verify approved software releases','Prepare deployment configuration','Deploy AWX and PostgreSQL','Verify PostgreSQL and persistent storage','Verify AWX application readiness','Configure NGINX and HTTPS access','Verify browser access and administrator login')[$step]
    Write-Host "AWX-008.$step - $stageName"
    Write-Host "Target: $name | AWX: 24.6.1 | K3s: $Version | PV: 80 GiB | Recovery: $recoverySelection"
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
        1 { HostChecks; $guestResult = Guest 'baseline' }
        2 {
            Approve 'Approve five reviewed pinned container references and registry TLS/digest trust (no publisher signature or security attestation)'
            HostChecks; $guestResult = Guest 'registry'
        }
        3 {
            Approve 'Prepare and server-side dry-run the reviewed AWX resource and immutable local smoke ConfigMap; no Kubernetes deployment'
            HostChecks; MarkMutation; $guestResult = Guest 'prepare'
        }
        4 {
            if ($RecoveryArchiveSHA256) {
                Approve 'Confirm native isolated restore completed using the approved recovery utility and exact backup; verify the restored application (do not create an empty AWX)'
            } else {
                Approve 'Create the immutable local smoke ConfigMap and reviewed AWX instance; allow normal pinned image pulls and managed database initialization'
            }
            HostChecks; MarkMutation; $guestResult = Guest 'deploy'
        }
        5 { HostChecks; $guestResult = Guest 'database' }
        6 { HostChecks; $guestResult = Guest 'application' }
        7 {
            $certificate = LocalPath (Join-Path $vd 'AWX-008-ServerCertificate.cer')
            Guard (!(Test-Path -LiteralPath $certificate)) 'Certificate export already exists; review.'
            Approve 'Install reviewed Ubuntu NGINX 1.24.0-2ubuntu7.23 packages, create a non-CA server certificate and configure HTTPS for the verified LAN only'
            HostChecks; MarkMutation
            $guestResult = Guest 'https'
            $der = [Convert]::FromBase64String($guestResult.certificate_der_b64)
            [IO.File]::WriteAllBytes($certificate,$der)
            Guard ((Digest $certificate) -ieq $guestResult.certificate_sha256) 'Public certificate export mismatch.'
            Write-Host "Public certificate: $certificate"
            Write-Host "SHA256: $($guestResult.certificate_sha256)"
            Write-Host "URL: $($guestResult.https_url)"
            Write-Host 'Follow the Web Access Configuration Guide to verify and explicitly trust the certificate and retrieve the initial password privately.'
        }
        8 {
            $https = ReadJson (Join-Path $vd 'AWX-008-Step-07.json')
            $ip = (ResolveTarget).Split('@')[1]
            $url = "https://$ip"
            Guard ($https.Guest.https_url -eq $url -and $https.Guest.certificate_sha256 -cmatch '^[a-f0-9]{64}$') 'HTTPS evidence mismatch.'
            $tcp = [Net.Sockets.TcpClient]::new()
            try {
                $tcp.Connect($ip,443)
                $tls = [Net.Security.SslStream]::new($tcp.GetStream(),$false)
                try {
                    $tls.AuthenticateAsClient($ip)
                    $cert = [Security.Cryptography.X509Certificates.X509Certificate2]::new($tls.RemoteCertificate)
                    try {
                        $hash = [Security.Cryptography.SHA256]::Create()
                        try { $observed = ([BitConverter]::ToString($hash.ComputeHash($cert.RawData))).Replace('-','') } finally { $hash.Dispose() }
                        Guard ($observed -ieq $https.Guest.certificate_sha256) 'TLS peer certificate differs.'
                    } finally { $cert.Dispose() }
                } finally { $tls.Dispose() }
            } finally { $tcp.Dispose() }
            $req = [Net.HttpWebRequest]::Create("$url/api/v2/ping/")
            $req.Proxy = $null; $req.AllowAutoRedirect = $false; $req.Timeout = 15000
            $response = $req.GetResponse()
            try {
                Guard ($response.StatusCode -eq 200) 'AWX HTTPS response differs.'
                $reader = [IO.StreamReader]::new($response.GetResponseStream())
                try { $ping = $reader.ReadToEnd() | ConvertFrom-Json } finally { $reader.Dispose() }
                Guard ($ping.version -eq '24.6.1' -and $ping.ha -eq $false) 'AWX API version/HA mismatch.'
            } finally { $response.Dispose() }
            Write-Host "Verified Windows HTTPS/API: PASS | $url"
            Approve 'Confirm you successfully logged in as AWX admin in the browser with no TLS warning (do not enter password here)'
            HostChecks; $guestResult = Guest 'verify'
        }
    }
    HostChecks
    SaveEvidence $guestResult
    if ($step -in @(3,4,7)) {
        $pendingRecord = ReadJson $pending
        Guard ($pendingRecord.Step -eq $step -and $pendingRecord.RunToken -ceq $token -and $pendingRecord.VMId -eq $vmid) 'Mutation marker differs; review.'
        Remove-Item -LiteralPath $pending -Force
    }
    $status = 'PASS'
    if ($step -eq 8) { Write-Host 'AWX-008 application, PostgreSQL and HTTPS verified. Ready for AWX-009.' }
    else { Write-Host "Run the same launcher again for AWX-008.$($step+1)." }
} catch {
    Write-Host "AWX-008 stopped: $($_.Exception.Message)"
    throw
} finally {
    if ($lock) { $lock.Dispose() }
    Write-Host "=== END AWX-008 R09 | Step $step | $status ==="
}
