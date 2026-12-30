#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 AWX-011 live final verification and AWX-012 installation pointer closure.
.DESCRIPTION
 R03 validates local smoke source and exact AWX-003V R08 IDs and coordinated A.8.1 evidence lineage.
 Run on the physical Hyper-V host. Does not install, restart, repair or
 remove infrastructure. Verify requires actual observed AWX-001/010 evidence.
 Close rechecks prior evidence and current health; only the exact installation
 pointer in Process and User scope may be removed, after explicit confirmation.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Verify','Close','ObserveSource')][string]$Action,
    [Parameter(Mandatory=$true)][string]$GuestProbePath,
    [Parameter(Mandatory=$true)][string]$GuestLibraryPath,
    [string]$ConfigurationPath,
    [string]$ObservationPath,
    [string]$VerificationRecord
)
$ErrorActionPreference='Stop'
$probeDigest='D6B114C923A12A12F715A9BA7BF1AB86B58CBF1EE2C11E1133683B5403090670'
$libraryDigest='00A83C692F68D639000F23D39BEA1476D7F2E730A0618D039FC2281D4DFD5AE1'
$Version='v1.37.4+k3s1'
$OperatorVersion='2.19.1'
$SourceCommit='dd37ebd440edf953d822f2c134833a44a8e77532'
$pointer='SECUREHEADWAY_INSTALLATION_CONFIG'
$uuidPattern='^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
$rows=New-Object 'System.Collections.Generic.List[object]'
$hashes=@{}
$locks=New-Object 'System.Collections.Generic.List[System.IDisposable]'
$status='FAIL'
$exitCode=1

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
    foreach ($key in $appHashes.Keys) {
        Guard ((Digest $key) -eq $appHashes[$key]) 'Completed AWX-008 evidence changed.'
    }
    Guard ((Digest $trust) -eq $trustHash) 'Installation-specific SSH trust changed.'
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

function VerifyWindowsHttps {
            $https = $app
            $ip = (ResolveTarget).Split('@')[1]
            $url = "https://$ip"
            Guard ($https.Guest.https_url -eq $url -and $https.Guest.certificate_sha256 -cmatch '^[a-f0-9]{64}$') 'HTTPS evidence mismatch.'
            $tcp = [Net.Sockets.TcpClient]::new()
            try {
                $connection = $tcp.BeginConnect($ip,443,$null,$null)
                Guard ($connection.AsyncWaitHandle.WaitOne(15000)) 'HTTPS connection timed out.'
                $tcp.EndConnect($connection)
                $tcp.ReceiveTimeout = 15000; $tcp.SendTimeout = 15000
                $tls = [Net.Security.SslStream]::new($tcp.GetStream(),$false)
                try {
                    $tls.ReadTimeout = 15000; $tls.WriteTimeout = 15000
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
}
# All fingerprints are non-secret. Compare only persistent identifiers, not
# ephemeral pod UIDs, logins, job timestamps or WAL/checkpoint counters.
function CompareDatabase($before,$after) {
    foreach ($field in @('system_identifier','database_oid','administrator_sha256','migration_sha256','migration_count')) {
        Guard ($null -ne $before.$field -and $before.$field -ceq $after.$field) "PostgreSQL persistence comparison failed: $field"
    }
}
function Result([string]$Check,[string]$Outcome,[string]$Detail) {
    $rows.Add([pscustomobject]@{Check=$Check;Status=$Outcome;Detail=$Detail})
    Write-Host "${Check}: ${Outcome} - $Detail"
}
function TrackedJson([string]$Path) {
    $p=LocalPath $Path
    Guard (Test-Path -LiteralPath $p -PathType Leaf) "Required evidence missing: $p"
    $h=Digest $p
    $record=ReadJson $p
    Guard ((Digest $p) -eq $h) 'Evidence changed during read.'
    $hashes[$p]=$h
    return $record
}
function TrackPrivateFile([string]$Path) {
    $p=LocalPath $Path
    Guard ($p.StartsWith($vd.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)) 'Keep sanitized observations within this installation Verification directory.'
    Guard (Test-Path -LiteralPath $p -PathType Leaf) "Required observed evidence missing: $p"
    Guard ((Get-Item -LiteralPath $p).Length -gt 0) 'Observed evidence is empty.'
    $hashes[$p]=Digest $p
    return $p
}
function AssertHashes {
    foreach($p in $hashes.Keys){Guard ((Digest $p) -eq $hashes[$p]) "Evidence changed: $p"}
}
function AssertPending {
    foreach($n in 4..9){
        $path=Join-Path $vd ('AWX-{0:D3}-Pending.json' -f $n)
        Guard (!(Test-Path -LiteralPath $path)) "Unresolved pending marker: $path"
    }
}
function CheckPointers([string]$Selected) {
    foreach($scope in @('Process','User')){
        $value=[Environment]::GetEnvironmentVariable($pointer,$scope)
        if($value){Guard ((LocalPath $value) -ieq $Selected) "The $scope installation pointer conflicts with the selected installation. No changes."}
    }
}
function Record([string]$Prefix,$Value) {
    $id=[guid]::NewGuid().ToString('N')
    $path=LocalPath (Join-Path $vd "$Prefix-$id.json")
    $temp=LocalPath (Join-Path $vd ".awx011-$id.tmp")
    try{
        $Value | ConvertTo-Json -Depth 15 | Set-Content -LiteralPath $temp -Encoding UTF8
        [IO.File]::Move($temp,$path)
    }finally{if(Test-Path -LiteralPath $temp){Remove-Item -LiteralPath $temp -Force}}
    Write-Host "Evidence: $path"
}
function CheckSmokeSource($source) {
    Guard ($source.sha256 -ceq '16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5' -and $source.bytes -eq 720 -and $source.local_path -ceq 'secureheadway-awx-smoke' -and $source.playbook -ceq 'ansible/playbooks/awx-smoke-test.yml' -and $source.configmap_uid -cmatch $uuidPattern -and $source.configmap_uid -ceq $app.Guest.smoke_source.configmap_uid -and $source.configmap_uid -ceq $nine.Guest.smoke_source.configmap_uid -and $source.'awx-web_sha256' -ceq $source.sha256 -and $source.'awx-task_sha256' -ceq $source.sha256) 'Local smoke source identity differs.'
}
function CheckObserved($o) {
    # Manually observed AWX UI evidence is not an API attestation; the operator
    # records only actual values from the authorized interface and local output.
    Guard ($o.Schema -ceq 'AWX-010-R02-observed' -and $o.VMId -eq $vmid -and
        $o.ConfigurationSHA256 -eq $cfgHash -and $o.RestartEvidenceSHA256 -eq $restartHash -and
        $o.Controller -ceq $app.Guest.https_url -and $o.AWXVersion -ceq '24.6.1') 'Observed evidence is not bound to this installation.'
    $projectFile=TrackPrivateFile $o.ProjectDetailsPath
    $beforeFile=TrackPrivateFile $o.BeforeSourcePath
    $afterFile=TrackPrivateFile $o.AfterSourcePath
    $hostFile=TrackPrivateFile $o.HostEvidencePath
    $details=TrackPrivateFile $o.JobDetailsPath
    $stdout=TrackPrivateFile $o.StdoutPath
    $runtime=TrackPrivateFile $o.RuntimeEvidencePath
    Guard (@(@($projectFile,$beforeFile,$afterFile,$hostFile,$details,$stdout,$runtime,$ObservationPath) | Select-Object -Unique).Count -eq 8) 'Use distinct project, pre/post source, host, job, stdout, runtime and observation records.'
    Guard ($o.HostPrerequisites -ceq 'OBSERVED_PASS' -and $o.CurrentAuthenticatedAccess -ceq 'OBSERVED_PASS') 'Host prerequisites or authenticated AWX access unresolved.'
    foreach($i in 1..8){
        $field='CD-A5-V{0:D2}' -f $i
        Guard ($o.Checks.$field -ceq 'OBSERVED_PASS') "Manual evidence required: $field."
    }
    foreach($id in @('ProjectId','InventoryId','TemplateId','EEId','JobId')){
        Guard ([string]$o.$id -cmatch '^[1-9][0-9]*$') "Invalid observed ID: $id."
    }
    $ee='d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
    Guard ($o.ProjectSCMType -ceq '' -and $o.ProjectLocalPath -ceq 'secureheadway-awx-smoke' -and $o.ProjectSCMURL -ceq '' -and $o.ProjectSCMRevision -ceq '' -and $o.JobRevision -ceq '' -and $o.ProjectStatus -ceq 'ok' -and
        $o.JobStatus -ceq 'successful' -and $o.Playbook -ceq 'ansible/playbooks/awx-smoke-test.yml' -and
        $o.Limit -ceq 'localhost' -and $o.InventoryHost -ceq 'localhost' -and $o.JobType -ceq 'run' -and
        $o.EEImage -ceq "quay.io/ansible/awx-ee:24.6.1@sha256:$ee" -and
        $o.RuntimeManifestDigest -ceq "sha256:$ee" -and $o.RuntimeJobId -eq $o.JobId -and
        -not [string]::IsNullOrWhiteSpace([string]$o.RuntimeContainer)) 'Smoke project, job, target or correlated runtime identity differs.'
    $p=TrackedJson $projectFile
    $j=TrackedJson $details
    Guard ($p.id -eq $o.ProjectId -and $p.scm_type -ceq '' -and $p.local_path -ceq 'secureheadway-awx-smoke' -and $p.scm_url -ceq '' -and $p.scm_revision -ceq '' -and $p.status -ceq 'ok' -and $null -eq $p.credential) 'Actual project API readback differs.'
    Guard ($j.id -eq $o.JobId -and $j.project -eq $o.ProjectId -and $j.inventory -eq $o.InventoryId -and $j.job_template -eq $o.TemplateId -and $j.execution_environment -eq $o.EEId -and $j.status -ceq 'successful' -and $j.scm_revision -ceq '' -and $j.playbook -ceq $o.Playbook -and $j.limit -ceq 'localhost' -and $j.job_type -ceq 'run' -and [DateTimeOffset]::Parse([string]$j.started) -eq [DateTimeOffset]::Parse([string]$o.JobStartedUtc) -and [DateTimeOffset]::Parse([string]$j.finished) -eq [DateTimeOffset]::Parse([string]$o.JobFinishedUtc)) 'Actual job API readback differs.'
    $started=[DateTimeOffset]::Parse([string]$o.JobStartedUtc)
    $finished=[DateTimeOffset]::Parse([string]$o.JobFinishedUtc)
    Guard ($started -ge [DateTimeOffset]::Parse([string]$nine.TimestampUtc) -and $finished -ge $started -and $finished -le [DateTimeOffset]::UtcNow.AddMinutes(5)) 'Smoke job is not a completed post-restart observation.'
    $before=TrackedJson $beforeFile
    $after=TrackedJson $afterFile
    foreach($sample in @($before,$after)){
        Guard ($sample.Revision -ceq 'R02' -and $sample.Status -ceq 'PASS' -and $sample.VMId -eq $vmid -and $sample.ConfigurationSHA256 -eq $cfgHash -and $sample.RestartEvidenceSHA256 -eq $restartHash -and $sample.Guest.vmid -eq $vmid -and $sample.Guest.awx_uid -ceq $app.Guest.awx_uid) 'Local source observation evidence differs.'
        CheckSmokeSource $sample.Guest.smoke_source
    }
    Guard ([DateTimeOffset]::Parse([string]$before.TimestampUtc) -ge [DateTimeOffset]::Parse([string]$nine.TimestampUtc) -and [DateTimeOffset]::Parse([string]$before.TimestampUtc) -le $started -and [DateTimeOffset]::Parse([string]$after.TimestampUtc) -ge $finished -and [DateTimeOffset]::Parse([string]$after.TimestampUtc) -le [DateTimeOffset]::UtcNow.AddMinutes(5)) 'Pre/post local source observations must bracket the actual job.'
    Guard ($before.Guest.attempt -cne $after.Guest.attempt) 'Use distinct local source observations.'
    Guard ($o.StdoutSHA256 -eq $hashes[$stdout]) 'Downloaded job stdout hash differs.'
    $s=Get-Content -LiteralPath $stdout -Raw
    $s=[regex]::Replace($s,'\x1b\[[0-9;]*[A-Za-z]','')
    $tasks=@([regex]::Matches($s,'(?m)^\s*TASK \[([^\]\r\n]+)\]') | ForEach-Object {$_.Groups[1].Value})
    $expected=@('Begin verification','Verify Ansible version','Verify Python availability','Display Python version','Complete verification')
    Guard (($tasks -join '|') -ceq ($expected -join '|')) 'Smoke stdout task inventory differs.'
    Guard ($s.Contains('=== BEGIN AWX Smoke Test ===') -and $s.Contains('=== END AWX Smoke Test: PASS ===') -and
        $s -match 'Ansible version:\s*\S+' -and $s -match 'Python\s+[0-9]+\.[0-9]+' -and
        $s -notmatch '(?im)^\s*(fatal|failed|unreachable):') 'Smoke markers/version output missing or errors present.'
    $recaps=@([regex]::Matches($s,'(?m)^\s*([^\s:]+)\s*:\s*ok=(\d+)\s+changed=(\d+)\s+unreachable=(\d+)\s+failed=(\d+)([^\r\n]*)$'))
    Guard ($recaps.Count -eq 1) 'Expected one localhost recap.'
    $r=$recaps[0].Groups
    Guard ($r[1].Value -ceq 'localhost' -and $r[2].Value -eq '5' -and $r[3].Value -eq '0' -and $r[4].Value -eq '0' -and $r[5].Value -eq '0' -and
        $r[6].Value -notmatch '(?:skipped|rescued|ignored)=[1-9][0-9]*') 'Smoke recap is not a clean localhost-only success.'
    Guard ($o.BackupDisposition -cin @('VERIFIED_PROTECTED_COPY','DEFERRED','NOT_VERIFIED')) 'State actual initial backup disposition.'
    if($o.BackupDisposition -ceq 'VERIFIED_PROTECTED_COPY'){
        $null=TrackPrivateFile $o.BackupEvidencePath
        Guard ($o.BackupArchiveSHA256 -cmatch '^[a-fA-F0-9]{64}$') 'Verified independent backup digest missing.'
    }
    if($appRecovery -cne 'no'){
        $null=TrackPrivateFile $o.RecoveryEvidencePath
        Guard ($o.RecoveryArchiveSHA256 -ceq $appRecovery -and $o.RecoveryObserved -ceq 'OBSERVED_PASS') 'Applicable native recovery observations missing or wrong archive.'
    }
    # Do not expose raw output, job JSON or secrets in new evidence.
}
function ObserveGuest {
    AssertHashes; AssertPending; HostChecks
    Guard ((Digest $GuestProbePath) -eq $probeDigest -and (Digest $GuestLibraryPath) -eq $libraryDigest) 'Guest component hash differs.'
    $attempt=[guid]::NewGuid().ToString('N')
    $request=[ordered]@{
        vmid=$vmid;attempt=$attempt;config=$cfgHash;hostname=$c.Ubuntu.Hostname;ip=$ip
        machine=$g.machine;root_uuid=$g.root_uuid;partuuid=$g.partuuid;fs_uuid=$g.fs_uuid
        os_bytes=$osBytes;db_bytes=$dbBytes;storage_token=$storage.RunToken;prereq_token=$pr.RunToken
        k3s_token=$k3s.RunToken;k3s_attempt=$k3s.Guest.attempt;node_uid=$k3s.Guest.node_uid;pv_uid=$k3s.Guest.pv_uid
        operator_token=$op.RunToken;operator_attempt=$op.Guest.attempt
        app_token=$app.RunToken;app_attempt=$app.Guest.attempt;awx_uid=$app.Guest.awx_uid;claim_uid=$app.Guest.claim_uid
        postgres_statefulset_uid=$app.Guest.postgres_statefulset_uid;certificate_sha256=$app.Guest.certificate_sha256
        recovery_archive=$appRecovery;restart_token=$nine.RunToken;restart_attempt=$nine.Guest.attempt
        system_identifier=$nine.Guest.database.system_identifier;database_oid=$nine.Guest.database.database_oid
    }
    $b64=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($request | ConvertTo-Json -Compress)))
    $probeRemote="/tmp/secureheadway-awx011-$attempt.py"
    $libRemote="/tmp/secureheadway-awx011-$attempt.sh"
    $target=ResolveTarget
    $scp=(Get-Command scp.exe -CommandType Application).Source
    foreach($item in @(@{Path=$GuestProbePath;Remote=$probeRemote},@{Path=$GuestLibraryPath;Remote=$libRemote})){
        NativeConsole $scp (@($sshArgs)+@((Split-Path $item.Path -Leaf),($target+':'+$item.Remote))) (Split-Path $item.Path -Parent)
    }
    Guard ((Digest $GuestProbePath) -eq $probeDigest -and (Digest $GuestLibraryPath) -eq $libraryDigest) 'Guest components changed during transfer.'
    # Private temp copy with no symlink following; independently hash exact
    # bytes before root execution. Native SSH/SUDO prompts inherit console.
    $wrapper=@'
set -euo pipefail
umask 077
d=$(mktemp -d)
trap 'rm -rf -- "$d"' EXIT
python3 -I - "$d" "$1" "$2" "$3" "$4" <<'PYCODE'
import os, sys, stat, pathlib, hashlib, re
d, a, ah, b, bh = sys.argv[1:]
for src, expected, name in [(a,ah,"probe.py"),(b,bh,"library.sh")]:
    assert re.fullmatch(r"/tmp/secureheadway-awx011-[a-f0-9]{32}\.(py|sh)",src)
    with os.fdopen(os.open(src,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK),"rb") as f:
        st=os.fstat(f.fileno()); assert stat.S_ISREG(st.st_mode) and 0<st.st_size<=128000
        data=f.read(128001)
    assert len(data)==st.st_size and hashlib.sha256(data).hexdigest()==expected
    pathlib.Path(d,name).write_bytes(data)
PYCODE
rm -- "$1" "$3"
exec_status=0
python3 -I "$d/probe.py" "$d/library.sh" "$5" || exec_status=$?
exit "$exec_status"
'@
    $encoded=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($wrapper.Replace([string][char]13,'')+[char]10))
    $remote="echo $encoded | base64 -d | sudo -- bash -s -- $probeRemote $($probeDigest.ToLowerInvariant()) $libRemote $($libraryDigest.ToLowerInvariant()) $b64"
    Write-Host "Final read-only guest check: $target. Use native SSH and sudo prompts only."
    NativeConsole $ssh (@($sshArgs)+@('-tt',$target,$remote)) ''
    $old=$ErrorActionPreference
    try{
        $ErrorActionPreference='Continue'
        $raw=@(& $ssh @sshArgs '-T' $target "cat -- /var/lib/secureheadway-awx-011/$vmid/$attempt.json")
        $rc=$LASTEXITCODE
    }finally{$ErrorActionPreference=$old}
    Guard ($rc -eq 0) 'Final guest observation retrieval failed.'
    $live=($raw -join "`n") | ConvertFrom-Json
    Guard ($live.status -ceq 'PASS' -and $live.awx_version -ceq '24.6.1' -and $live.k3s_version -ceq $Version -and $live.boot -cmatch $uuidPattern) 'Guest final health proof invalid.'
    foreach($key in @('vmid','attempt','config','machine','ip','node_uid','pv_uid','awx_uid','claim_uid','postgres_statefulset_uid','certificate_sha256','recovery_archive','system_identifier','database_oid')){
        Guard ($null -ne $live.$key -and [string]$live.$key -ceq [string]$request[$key]) "Current guest identity differs: $key"
    }
    return $live
}
Write-Host "=== BEGIN AWX-011/012 R03 | $Action ==="
try{
    Guard ($PSVersionTable.PSEdition -eq 'Desktop' -and $PSVersionTable.PSVersion.Major -eq 5 -and $PSVersionTable.PSVersion.Minor -eq 1 -and [Environment]::Is64BitProcess) 'Use elevated Windows PowerShell 5.1 x64.'
    Import-Module Hyper-V
    $GuestProbePath=LocalPath $GuestProbePath
    $GuestLibraryPath=LocalPath $GuestLibraryPath
    Guard ((Digest $GuestProbePath) -eq $probeDigest -and (Digest $GuestLibraryPath) -eq $libraryDigest) 'Guest source integrity failure.'
    $p=[Environment]::GetEnvironmentVariable($pointer,'Process')
    $u=[Environment]::GetEnvironmentVariable($pointer,'User')
    Guard (!$p -or !$u -or (LocalPath $p) -ieq (LocalPath $u)) 'Conflicting Process and User configuration pointers.'
    if(!$ConfigurationPath){$ConfigurationPath=if($p){$p}else{$u}}
    if(!$ConfigurationPath){$ConfigurationPath=Read-Host 'Full path to retained InstallationConfiguration.json'}
    $ConfigurationPath=LocalPath $ConfigurationPath
    CheckPointers $ConfigurationPath
    $base=TrackedJson $ConfigurationPath
    $name=[string]$base.VMName
    Guard ($base.SchemaVersion -eq '1.0' -and $name -cmatch '^[a-z0-9][a-z0-9-]{0,62}$') 'Invalid installation identity.'
    $root=Join-Path (LocalPath $base.InstallationRoot) "VirtualMachines\$name"
    Guard ($ConfigurationPath -ieq (Join-Path $root 'Configuration\InstallationConfiguration.json')) 'Configuration pointer mismatch.'
    $vd=LocalPath (Join-Path $root 'Verification')
    Guard (Test-Path -LiteralPath $vd -PathType Container) 'Verification directory missing.'
    # Respect existing stage locks; never invoke an installer to check history.
    foreach($n in 4..9){
        $lockPath=LocalPath (Join-Path $vd ('.awx{0:D3}.lock' -f $n))
        $locks.Add([IO.File]::Open($lockPath,'OpenOrCreate','ReadWrite','None'))
    }
    $locks.Add([IO.File]::Open((LocalPath (Join-Path $vd '.awx011.lock')),'OpenOrCreate','ReadWrite','None'))
    AssertPending
    $cp=LocalPath (Join-Path $root 'Configuration\VMConfiguration.json')
    $c=TrackedJson $cp
    $cfgHash=$hashes[$cp]
    $vm=Get-VM -Name $name
    $vmid=$vm.Id.ToString()
    Guard ($vmid -cmatch $uuidPattern -and $c.VMName -ceq $name -and $vm.State -eq 'Running') 'Wrong or non-running VM.'
    $ready=TrackedJson (Join-Path $vd 'InstallationReadinessVerification.json')
    $prep=TrackedJson (Join-Path $vd 'VMPreparationVerification.json')
    $verified=TrackedJson (Join-Path $vd 'VMInstallationVerification.json')
    Guard ($ready.VMName -ceq $name -and $prep.VMName -ceq $name -and $verified.VMName -ceq $name -and
        $ready.Revision -ceq 'R11' -and $ready.Status -ceq 'READY_FOR_INSTALLATION' -and $ready.ConfigurationSHA256 -eq $cfgHash -and
        $prep.Revision -ceq 'R09' -and $prep.Status -ceq 'INSTALLATION_STARTED' -and $prep.ConfigurationSHA256 -eq $cfgHash -and $prep.VMId -eq $vmid -and
        $verified.Revision -ceq 'R08' -and $verified.Status -ceq 'PASS' -and
        (Test-Awx003VResults $verified.Results)) 'AWX-002/003/003V current lineage unresolved.'
    Guard ($c.Ubuntu.Hostname -cmatch '^[a-z0-9][a-z0-9-]{0,62}$' -and $c.Ubuntu.Username -cmatch '^[a-z_][a-z0-9_-]*$' -and $c.Network.Mode -eq 'Static') 'Invalid configured guest identity/network.'
    $ip=[string]$c.Network.IPv4Address
    $parsed=$null
    Guard ([Net.IPAddress]::TryParse($ip,[ref]$parsed) -and $parsed.AddressFamily -eq 'InterNetwork' -and $parsed.ToString() -eq $ip) 'Invalid static IPv4 address.'
    $osPath=LocalPath $c.Storage.OSDiskPath
    $dbPath=LocalPath $c.Storage.DatabaseDiskPath
    Guard ($osPath -ine $dbPath -and $c.Storage.Allocation -eq 'Dynamic' -and [string]$c.Storage.OSDiskCapacityGiB -match '^\d+$' -and [string]$c.Storage.DatabaseDiskCapacityGiB -match '^\d+$') 'Storage configuration invalid.'
    $osBytes=[long]$c.Storage.OSDiskCapacityGiB*1GB
    $dbBytes=[long]$c.Storage.DatabaseDiskCapacityGiB*1GB
    $slot=3
    # Follow actual producer schemas: AWX-004.2 and AWX-006.2 are host-only.
    $sets=@(
        @{N=4;R='R05';Stages=@('baseline','','discover','partition','format','mount','verify')},
        @{N=5;R='R04';Stages=@('baseline','swap','modules','sysctl','verify')},
        @{N=6;R='R06';Stages=@('baseline','','install','dependency','start','storage','verify')},
        @{N=7;R='R06';Stages=@('baseline','registry','artifacts','namespace','deploy','ready','verify')},
        @{N=8;R='R09';Stages=@('baseline','registry','prepare','deploy','database','application','https','verify')},
        @{N=9;R='R07';Stages=@('baseline','pre-restart','verify')}
    )
    $last=@{};$lastHash=@{};$appHashes=@{}
    $attachedId=$null
    $alias="awx-$vmid"
    $trust=LocalPath (Join-Path $vd ($alias+'.known_hosts'))
    $trustRecord=(Get-Content -LiteralPath $trust -Raw).Trim()
    Guard ($trustRecord -cmatch ('^'+[regex]::Escape($alias)+' ssh-ed25519 [A-Za-z0-9+/]+={0,2}$')) 'Missing or invalid installation SSH trust.'
    $trustHash=Digest $trust
    $hashes[$trust]=$trustHash
    foreach($set in $sets){
        $n=$set.N;$token=$null;$previous=$null;$previousHash='none'
        for($i=1;$i -le $set.Stages.Count;$i++){
            $path=LocalPath (Join-Path $vd ('AWX-{0:D3}-Step-{1:D2}.json' -f $n,$i))
            $e=TrackedJson $path
            $h=$hashes[$path]
            Guard ($e.Status -ceq 'PASS' -and $e.Revision -ceq $set.R -and $e.Step -eq $i -and $e.VMName -ceq $name -and $e.VMId -eq $vmid -and $e.ConfigurationSHA256 -eq $cfgHash -and $e.RunToken -cmatch '^[a-f0-9]{32}$') "Unexpected evidence identity/status: AWX-$n.$i"
            if($i -eq 1){$token=$e.RunToken}
            Guard ($e.RunToken -ceq $token) 'Stage run token differs.'
            if($n -le 8){
                Guard ($e.OSDiskPath -ieq $osPath -and $e.DatabaseDiskPath -ieq $dbPath -and [long]$e.DatabaseCapacityGiB -eq $dbBytes/1GB -and $e.ControllerLocation -eq $slot -and $e.ControllerNumber -eq 0) 'Recorded disk topology differs.'
                if($n -eq 4 -and $i -eq 2){$attachedId=[string]$e.DatabaseVhdIdentifier;Guard (![string]::IsNullOrEmpty($attachedId)) 'VHD identifier missing.'}
                if($n -gt 4 -or $i -gt 2){Guard ($e.DatabaseVhdIdentifier -eq $attachedId) 'Database VHD identifier changed.'}
            }
            if($n -ge 5 -and $n -le 8){Guard ($e.StorageEvidenceSHA256 -eq $lastHash[4] -and $e.StorageRunToken -ceq $last[4].RunToken) 'Storage evidence linkage differs.'}
            if($n -ge 6 -and $n -le 8){Guard ($e.PrerequisiteEvidenceSHA256 -eq $lastHash[5] -and $e.PrerequisiteRunToken -ceq $last[5].RunToken -and $e.Version -ceq $Version -and $e.PVCapacityGiB -eq 80) 'Prerequisite evidence linkage differs.'}
            if($n -ge 7 -and $n -le 8){Guard ($e.K3sEvidenceSHA256 -eq $lastHash[6] -and $e.K3sRunToken -ceq $last[6].RunToken -and $e.OperatorVersion -ceq $OperatorVersion -and $e.SourceCommit -ceq $SourceCommit) 'Operator evidence linkage differs.'}
            if($n -eq 6 -and $i -ge 2){
                if($i -eq 2){$manifestHash=[string]$e.ArtifactManifestSHA256;Guard ($manifestHash -cmatch '^[a-fA-F0-9]{64}$') 'Missing K3s artifact manifest identity.'}
                Guard ($e.ArtifactManifestSHA256 -ceq $manifestHash) 'K3s artifact manifest lineage changed.'
            }
            if($n -eq 8){
                Guard ($e.OperatorEvidenceSHA256 -eq $lastHash[7] -and $e.OperatorRunToken -ceq $last[7].RunToken) 'Application operator linkage differs.'
                if($i -eq 1){$appRecovery=$e.Guest.recovery_archive}
                Guard ($e.Guest.recovery_archive -ceq $appRecovery -and ($appRecovery -ceq 'no' -or $appRecovery -cmatch '^[a-f0-9]{64}$') -and $e.Guest.nginx_preflight_version -ceq '1.24.0-2ubuntu7.23' -and $e.Guest.nginx_preflight_plan_sha256 -cmatch '^[a-f0-9]{64}$') 'Application mode or NGINX pin proof invalid.'
                $appHashes[$path]=$h
            }
            if($n -eq 9){
                Guard ($e.ApplicationEvidenceSHA256 -eq $lastHash[8] -and $e.ApplicationRunToken -ceq $last[8].RunToken -and $e.SSHTrustSHA256 -eq $trustHash -and $e.PriorEvidenceSHA256 -ceq $previousHash -and $e.Guest.app_token -ceq $last[8].RunToken -and $e.Guest.app_attempt -ceq $last[8].Guest.attempt -and $e.Guest.recovery_archive -ceq $appRecovery -and $e.Guest.boot -cmatch $uuidPattern) 'Restart evidence lineage differs.'
                if($i -eq 2){Guard ($e.RestartRequested -eq $true -and $e.HyperVStarted -eq $true -and $e.Guest.boot -ceq $previous.Guest.boot -and $e.Guest.pre_restart_boot -ceq $previous.Guest.boot) 'Restart request proof differs.';CompareDatabase $previous.Guest.database $e.Guest.database}
                if($i -eq 3){Guard ($e.Guest.boot -cne $previous.Guest.boot -and $e.Guest.pre_restart_boot -ceq $previous.Guest.boot -and $e.AdministratorLogin -ceq 'OPERATOR_CONFIRMED') 'Post-restart proof differs.';CompareDatabase $previous.Guest.database $e.Guest.database}
            }
            $stage=$set.Stages[$i-1]
            if($stage){
                Guard ($e.Guest.status -ceq 'PASS' -and $e.Guest.stage -ceq $stage -and $e.Guest.vmid -eq $vmid -and $e.Guest.config -eq $cfgHash -and $e.Guest.token -ceq $token) 'Guest step evidence differs.'
                if($n -ge 7){Guard ($e.Guest.attempt -cmatch '^[a-f0-9]{32}$') 'Guest attempt absent.'}
                if($n -ge 5 -and $n -le 8){Guard ($e.Guest.storage_token -ceq $last[4].RunToken -and $e.Guest.machine -ceq $last[4].Guest.machine -and $e.Guest.fs_uuid -ceq $last[4].Guest.fs_uuid) 'Guest storage identity differs.'}
            }
            $previous=$e;$previousHash=$h
        }
        $last[$n]=$previous;$lastHash[$n]=$previousHash
    }
    $storage=$last[4];$storageHash=$lastHash[4];$storageEvidencePath=Join-Path $vd 'AWX-004-Step-07.json'
    $pr=$last[5];$prereqHash=$lastHash[5];$prereqPath=Join-Path $vd 'AWX-005-Step-05.json'
    $k3s=$last[6];$k3sHash=$lastHash[6];$k3sPath=Join-Path $vd 'AWX-006-Step-07.json'
    $op=$last[7];$opHash=$lastHash[7];$opPath=Join-Path $vd 'AWX-007-Step-07.json'
    $app=$last[8];$nine=$last[9];$restartHash=$lastHash[9];$g=$storage.Guest
    $manifestPath=LocalPath (Join-Path $root ("K3s-R02-"+$k3s.RunToken+"\Manifest.json"))
    $manifest=TrackedJson $manifestPath
    Guard ($hashes[$manifestPath] -eq $k3s.ArtifactManifestSHA256 -and $manifest.Revision -ceq 'R02' -and $manifest.Status -ceq 'PASS' -and $manifest.Version -ceq $Version -and $manifest.VMId -eq $vmid -and $manifest.ConfigurationSHA256 -eq $cfgHash -and $manifest.RunToken -ceq $k3s.RunToken -and $manifest.ArchiveSHA256 -eq '9bd1081c012605c23abab108706f6b6e6a21901018c7525ae189893dbfe7dc08') 'K3s artifact manifest differs.'

    Guard ($g.machine -cmatch '^[a-f0-9]{32}$' -and $g.root_uuid -cmatch $uuidPattern -and $g.partuuid -cmatch $uuidPattern -and $g.fs_uuid -cmatch $uuidPattern -and $g.mount -eq '/var/lib/awx-postgresql') 'Storage proof invalid.'
    Guard ($k3s.Guest.system_images_verified -eq $true -and $k3s.Guest.archive_sha256 -ceq '9bd1081c012605c23abab108706f6b6e6a21901018c7525ae189893dbfe7dc08' -and $k3s.Guest.node_uid -cmatch $uuidPattern -and $k3s.Guest.pv_uid -cmatch $uuidPattern) 'K3s proof invalid.'
    Guard ($pr.Guest.restart_boot -ne $pr.Guest.pre_restart_boot -and $k3s.Guest.restart_boot -ne $k3s.Guest.pre_restart_boot -and $op.Guest.restart_boot -ne $op.Guest.pre_restart_boot -and $app.Guest.administrator_login -ceq 'OPERATOR_CONFIRMED' -and $app.Guest.https_url -ceq "https://$ip" -and $app.Guest.certificate_sha256 -cmatch '^[a-f0-9]{64}$') 'Required restart/application proof invalid.'
    Result 'CD-A7-V01/V02' 'PASS' 'Matching selected installation, current evidence chain and no pending markers.'
    # Exact strict SSH trust options; do not modify trust or key material.
    $ssh=(Get-Command ssh.exe -CommandType Application).Source
    $sshArgs=@('-F','NUL','-o',('UserKnownHostsFile="'+$trust.Replace('\','/')+'"'),'-o','GlobalKnownHostsFile=NUL','-o',"HostKeyAlias=$alias",'-o','HostKeyAlgorithms=ssh-ed25519','-o','UpdateHostKeys=no','-o','CheckHostIP=no','-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=15','-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
    if($c.SSH.Mode -eq 'Key'){
        $key=LocalPath $c.SSH.PrivateKeyPath
        Guard (Test-Path -LiteralPath $key -PathType Leaf) 'Missing configured private key.'
        $sshArgs+=@('-i',$key,'-o','IdentitiesOnly=yes','-o','PreferredAuthentications=publickey','-o','PasswordAuthentication=no','-o','KbdInteractiveAuthentication=no')
    }elseif($c.SSH.Mode -eq 'Password'){$sshArgs+=@('-o','PreferredAuthentications=password','-o','PubkeyAuthentication=no')}
    else{throw 'Unsupported SSH mode.'}
    $closeProof=$null
    CheckSmokeSource $app.Guest.smoke_source
    CheckSmokeSource $nine.Guest.smoke_source
    if($Action -ceq 'ObserveSource'){
        Guard (!$ObservationPath -and !$VerificationRecord) 'ObserveSource does not consume manual evidence.'
        $live=ObserveGuest
        CheckSmokeSource $live.smoke_source
        VerifyWindowsHttps
        AssertHashes;AssertPending
        Record 'AWX-010-LocalSource' ([ordered]@{Revision='R02';Status='PASS';VMId=$vmid;ConfigurationSHA256=$cfgHash;RestartEvidenceSHA256=$restartHash;Guest=$live;TimestampUtc=[DateTime]::UtcNow.ToString('o')})
        $status='PASS';$exitCode=0
        return
    }
    if($Action -ceq 'Close'){
        Guard ($VerificationRecord -and !$ObservationPath) 'Close requires the exact prior AWX-011 verification record, not fresh manual input.'
        $recordPath=LocalPath $VerificationRecord
        Guard ($recordPath.StartsWith($vd.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase) -and (Split-Path $recordPath -Leaf) -cmatch '^AWX-011-Verification-[a-f0-9]{32}\.json$') 'Select a prior AWX-011 record from this installation.'
        $recordHash=Digest $recordPath
        $closeProof=ReadJson $recordPath
        Guard ($closeProof.Revision -ceq 'R03' -and $closeProof.Status -ceq 'PASS' -and $closeProof.VMId -eq $vmid -and $closeProof.ConfigurationSHA256 -eq $cfgHash -and $closeProof.ConfigurationPath -ieq $ConfigurationPath -and $closeProof.RecoveryArchive -ceq $appRecovery) 'Matching prior final verification PASS is required.'
        Guard ($closeProof.Guest.status -ceq 'PASS' -and $closeProof.Guest.vmid -eq $vmid -and $closeProof.Guest.config -eq $cfgHash -and $closeProof.Guest.awx_uid -ceq $app.Guest.awx_uid -and $closeProof.Guest.claim_uid -ceq $app.Guest.claim_uid -and $closeProof.Guest.recovery_archive -ceq $appRecovery) 'Prior verification has no matching live observation.'
        foreach($check in @('CD-A7-V01/V02','CD-A7-V03','CD-A7-V04','CD-A7-V05')){
            Guard (@($closeProof.Checks | Where-Object {$_.Check -ceq $check -and $_.Status -ceq 'PASS'}).Count -eq 1) "Prior verification is incomplete: $check"
        }
        $ObservationPath=$closeProof.ObservationPath
    }else{Guard (!$VerificationRecord) 'Verify does not consume a previous final record.'}
    Guard (![string]::IsNullOrWhiteSpace($ObservationPath)) 'Supply actual AWX-010 observed evidence JSON as documented.'
    $ObservationPath=TrackPrivateFile $ObservationPath
    $o=TrackedJson $ObservationPath
    CheckObserved $o
    Result 'CD-A7-V04' 'PASS' 'Observed host and AWX-010 evidence, stdout and applicable recovery record checked; manual observations remain operator-observed.'
    if($appRecovery -ceq 'no'){Result 'Native restore' 'NOT APPLICABLE' 'Fresh installation; release recovery qualification is separate.'}
    Write-Host "Initial backup disposition: $($o.BackupDisposition); does not establish RPO/RTO."
    if($closeProof){
        $props=@($closeProof.EvidenceHashes.PSObject.Properties)
        Guard ($props.Count -eq $hashes.Count) 'Prior final evidence set differs.'
        foreach($prop in $props){Guard ($hashes.ContainsKey($prop.Name) -and $hashes[$prop.Name] -eq $prop.Value) 'Prior final evidence bytes differ; repeat Verify.'}
        Guard ((Digest $recordPath) -eq $recordHash) 'Prior final record changed.'
    }
    HostChecks
    $live=ObserveGuest
    CheckSmokeSource $live.smoke_source
    VerifyWindowsHttps
    AssertHashes;AssertPending
    Result 'CD-A7-V03' 'PASS' 'Current read-only host/guest/storage/K3s/Operator/AWX/database and TLS verified.'
    if($Action -ceq 'Verify'){
        Result 'CD-A7-V05' 'PASS' 'Final evidence record prepared; backup and qualification statuses stated separately.'
        Record 'AWX-011-Verification' ([ordered]@{Revision='R03';Status='PASS';VMId=$vmid;VMName=$name;ConfigurationPath=$ConfigurationPath;ConfigurationSHA256=$cfgHash;RecoveryArchive=$appRecovery;ObservationPath=$ObservationPath;EvidenceHashes=$hashes;Guest=$live;Checks=@($rows.ToArray());BackupDisposition=$o.BackupDisposition;TimestampUtc=[DateTime]::UtcNow.ToString('o')})
        $status='PASS';$exitCode=0
    }else{
        # No artifact deletion. Re-read exact pointer values before changing
        # either scope, confirm both match, and record partial results on error.
        CheckPointers $ConfigurationPath
        $beforeProcess=[Environment]::GetEnvironmentVariable($pointer,'Process')
        $beforeUser=[Environment]::GetEnvironmentVariable($pointer,'User')
        Write-Host "$pointer Process: $beforeProcess"
        Write-Host "$pointer User:    $beforeUser"
        $decision=if(!$beforeProcess -and !$beforeUser){'ALREADY_ABSENT'}elseif((Read-Host "Remove only these installation pointers (Y/N)") -ieq 'Y'){'CONFIRMED'}else{'DEFERRED'}
        $cleanupError=$null
        if($decision -eq 'CONFIRMED'){
            try{
                Guard ((Digest $recordPath) -eq $recordHash) 'Prior verification record changed.'
                AssertHashes;AssertPending;CheckPointers $ConfigurationPath
                Guard ([Environment]::GetEnvironmentVariable($pointer,'Process') -ceq $beforeProcess -and [Environment]::GetEnvironmentVariable($pointer,'User') -ceq $beforeUser) 'Pointers changed during confirmation.'
                if($beforeUser){[Environment]::SetEnvironmentVariable($pointer,$null,'User')}
                if($beforeProcess){[Environment]::SetEnvironmentVariable($pointer,$null,'Process')}
            }catch{$cleanupError=$_.Exception.Message}
        }
        $afterProcess=[Environment]::GetEnvironmentVariable($pointer,'Process')
        $afterUser=[Environment]::GetEnvironmentVariable($pointer,'User')
        $disposition=if($decision -eq 'DEFERRED'){'DEFERRED'}elseif($cleanupError -or $afterProcess -or $afterUser){'REVIEW_REQUIRED'}else{'PASS'}
        Result 'CD-A7-V06/V07' $disposition 'Only Process/User pointer scopes handled. All installation artifacts retained; other processes may retain inherited values.'
        Record 'AWX-012-Closure' ([ordered]@{Revision='R03';Status=$disposition;VMId=$vmid;ConfigurationSHA256=$cfgHash;ConfigurationPath=$ConfigurationPath;VerificationSHA256=$recordHash;Decision=$decision;ProcessAbsent=(!$afterProcess);UserAbsent=(!$afterUser);Error=$cleanupError;TimestampUtc=[DateTime]::UtcNow.ToString('o')})
        $status=$disposition
        if($disposition -ne 'REVIEW_REQUIRED'){$exitCode=0}
    }
}catch{
    Write-Host "FAIL / REVIEW REQUIRED: $($_.Exception.Message)"
    $status='REVIEW REQUIRED'
}finally{
    foreach($lease in $locks){$lease.Dispose()}
    Write-Host "=== END AWX-011/012 R03 | $Action | $status ==="
}
exit $exitCode
