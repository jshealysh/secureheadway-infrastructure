#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 AWX-011 live final verification and AWX-012 installation pointer closure.
.DESCRIPTION
 R07 verifies a completed functional smoke job from the authenticated AWX API.
 CollectEngineeringSmoke separately retains job-correlated runtime qualification.
 Neither routine smoke verification nor final closure requires live job capture.
 Run on the physical Hyper-V host. Does not install, restart, repair or
 remove infrastructure. Verify requires actual observed AWX-001/010 evidence.
 Close rechecks prior evidence and current health; only the exact installation
 pointer in Process and User scope may be removed, after explicit confirmation.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Verify','Close','CollectSmoke','CollectEngineeringSmoke')][string]$Action,
    [Parameter(Mandatory=$true)][string]$GuestProbePath,
    [Parameter(Mandatory=$true)][string]$GuestLibraryPath,
    [string]$ConfigurationPath,
    [string]$ObservationPath,
    [string]$VerificationRecord
)
$ErrorActionPreference='Stop'
$probeDigest='BCD683075487F049FB7EE0A671CBBDF47D6E29EDA99F766526C832BE19BDAB98'
$libraryDigest='00A83C692F68D639000F23D39BEA1476D7F2E730A0618D039FC2281D4DFD5AE1'
$Version='v1.37.4+k3s1'
$approvedEE='quay.io/ansible/awx-ee:24.6.1@sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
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
    return $path
}
function CheckSmokeSource($source) {
    Guard ($source.sha256 -ceq '16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5' -and $source.bytes -eq 720 -and $source.local_path -ceq 'secureheadway-awx-smoke' -and $source.playbook -ceq 'ansible/playbooks/awx-smoke-test.yml' -and $source.configmap_uid -cmatch $uuidPattern -and $source.configmap_uid -ceq $app.Guest.smoke_source.configmap_uid -and $source.configmap_uid -ceq $nine.Guest.smoke_source.configmap_uid -and $source.'awx-web_sha256' -ceq $source.sha256 -and $source.'awx-task_sha256' -ceq $source.sha256) 'Local smoke source identity differs.'
}
function CheckObserved($o,[switch]$SmokeOnly,[switch]$Collecting,[switch]$Engineering) {
    # The two schemas are deliberately incompatible: functional verification does
    # not assert a historical live capture. Engineering does not replace it.
    $schema=if($Engineering){'AWX-010-R06-engineering'}else{'AWX-010-R06-functional'}
    Guard (!$Engineering -or $SmokeOnly) 'Engineering evidence is not a closure input.' 
    # Host resolution and independent backup/recovery are operator observations;
    # job, source and immutable runtime details come from authenticated readbacks.
    Guard ($o.Schema -ceq $schema -and $o.VMId -eq $vmid -and
        $o.ConfigurationSHA256 -eq $cfgHash -and $o.RestartEvidenceSHA256 -eq $restartHash -and
        $o.Controller -ceq $app.Guest.https_url -and $o.AWXVersion -ceq '24.6.1') 'Observed evidence is not bound to this installation.'
    $projectFile=TrackPrivateFile $o.ProjectDetailsPath
    $hostFile=TrackPrivateFile $o.HostEvidencePath
    $details=TrackPrivateFile $o.JobDetailsPath
    $stdout=TrackPrivateFile $o.StdoutPath
    $settingsFile=TrackPrivateFile $o.SettingsEvidencePath
    $evidenceFiles=@($projectFile,$hostFile,$details,$stdout,$settingsFile)
    if($Engineering){
        $beforeFile=TrackPrivateFile $o.BeforeSourcePath
        $afterFile=TrackPrivateFile $o.AfterSourcePath
        $runtime=TrackPrivateFile $o.RuntimeEvidencePath
        $evidenceFiles+=@($beforeFile,$afterFile,$runtime)
    }
    Guard (@((@($evidenceFiles)+@($ObservationPath)) | Select-Object -Unique).Count -eq ($evidenceFiles.Count+1)) 'Use distinct observation and supporting records.'
    Guard ($o.HostPrerequisites -ceq 'OBSERVED_PASS' -and $o.CurrentAuthenticatedAccess -ceq 'OBSERVED_PASS') 'Host prerequisites or authenticated AWX access unresolved.'
    $requiredChecks=if($Engineering){@(1..8 | ForEach-Object {'CD-A5-V{0:D2}' -f $_})}else{@(1..6 | ForEach-Object {'SMOKE-V{0:D2}' -f $_})}
    Guard (@($o.Checks.PSObject.Properties).Count -eq @($requiredChecks).Count) 'Unexpected smoke check inventory.'
    foreach($field in $requiredChecks){
        Guard ($o.Checks.$field -ceq 'OBSERVED_PASS') "Actual smoke evidence required: $field."
    }
    foreach($id in @('ProjectId','InventoryId','TemplateId','EEId','JobId')){
        Guard ([string]$o.$id -cmatch '^[1-9][0-9]*$') "Invalid observed ID: $id."
    }
    $ee='d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
    Guard ($o.ProjectSCMType -ceq '' -and $o.ProjectLocalPath -ceq 'secureheadway-awx-smoke' -and $o.ProjectSCMURL -ceq '' -and $o.ProjectSCMRevision -ceq '' -and $o.JobRevision -ceq '' -and $o.ProjectStatus -ceq 'ok' -and
        $o.JobStatus -ceq 'successful' -and $o.Playbook -ceq 'ansible/playbooks/awx-smoke-test.yml' -and
        $o.Limit -ceq 'localhost' -and $o.InventoryHost -ceq 'localhost' -and $o.JobType -ceq 'run' -and
        $o.EEImage -ceq "quay.io/ansible/awx-ee:24.6.1@sha256:$ee") 'Smoke project, job, target or configured execution environment differs.'
    if($Engineering){
        Guard ($o.RuntimeManifestDigest -ceq "sha256:$ee" -and $o.RuntimeJobId -eq $o.JobId -and
            -not [string]::IsNullOrWhiteSpace([string]$o.RuntimeContainer)) 'Correlated runtime identity differs.'
    }
    $p=TrackedJson $projectFile
    $j=TrackedJson $details
    Guard ($p.id -eq $o.ProjectId -and $p.scm_type -ceq '' -and $p.local_path -ceq 'secureheadway-awx-smoke' -and $p.scm_url -ceq '' -and $p.scm_revision -ceq '' -and $p.status -ceq 'ok' -and $null -eq $p.credential) 'Actual project API readback differs.'
    Guard ($j.id -eq $o.JobId -and $j.project -eq $o.ProjectId -and $j.inventory -eq $o.InventoryId -and $j.job_template -eq $o.TemplateId -and $j.execution_environment -eq $o.EEId -and $j.status -ceq 'successful' -and $j.scm_revision -ceq '' -and $j.playbook -ceq $o.Playbook -and $j.limit -ceq 'localhost' -and $j.job_type -ceq 'run' -and [DateTimeOffset]::Parse([string]$j.started) -eq [DateTimeOffset]::Parse([string]$o.JobStartedUtc) -and [DateTimeOffset]::Parse([string]$j.finished) -eq [DateTimeOffset]::Parse([string]$o.JobFinishedUtc)) 'Actual job API readback differs.'
    $started=[DateTimeOffset]::Parse([string]$o.JobStartedUtc)
    $finished=[DateTimeOffset]::Parse([string]$o.JobFinishedUtc)
    Guard ($started -ge [DateTimeOffset]::Parse([string]$nine.TimestampUtc) -and $finished -ge $started -and $finished -le [DateTimeOffset]::UtcNow.AddMinutes(5)) 'Smoke job is not a completed post-restart observation.'
    if($Engineering){
        $before=TrackedJson $beforeFile
        $after=TrackedJson $afterFile
        foreach($sample in @($before,$after)){
            Guard ($sample.Revision -ceq 'R05' -and $sample.Status -ceq 'PASS' -and $sample.VMId -eq $vmid -and $sample.ConfigurationSHA256 -eq $cfgHash -and $sample.RestartEvidenceSHA256 -eq $restartHash -and $sample.Guest.vmid -eq $vmid -and $sample.Guest.awx_uid -ceq $app.Guest.awx_uid) 'Local source observation evidence differs.'
            CheckSmokeSource $sample.Guest.smoke_source
        }
        Guard ([DateTimeOffset]::Parse([string]$before.TimestampUtc) -ge [DateTimeOffset]::Parse([string]$nine.TimestampUtc) -and [DateTimeOffset]::Parse([string]$before.TimestampUtc) -le $started -and [DateTimeOffset]::Parse([string]$after.TimestampUtc) -ge $finished -and [DateTimeOffset]::Parse([string]$after.TimestampUtc) -le [DateTimeOffset]::UtcNow.AddMinutes(5)) 'Pre/post local source observations must bracket the actual job.'
        Guard ($before.Guest.attempt -cne $after.Guest.attempt) 'Use distinct local source observations.'
    }
    Guard ($o.StdoutSHA256 -eq $hashes[$stdout]) 'Downloaded job stdout hash differs.'
    $s=Get-Content -LiteralPath $stdout -Raw
    $s=[regex]::Replace($s,'\x1b\[[0-9;]*[A-Za-z]','')
    $tasks=@([regex]::Matches($s,'(?m)^\s*TASK \[([^\]\r\n]+)\]') | ForEach-Object {$_.Groups[1].Value})
    $expected=@('Begin verification','Verify Ansible version','Verify Python availability','Display Python version','Complete verification')
    Guard (($tasks -join '|') -ceq ($expected -join '|')) 'Smoke stdout task inventory differs.'
    Guard ($s.Contains('=== BEGIN AWX Smoke Test ===') -and $s.Contains('=== END AWX Smoke Test: PASS ===') -and
        $s -match 'Ansible version:\s*\S+' -and $s -match 'Python\s+[0-9]+\.[0-9]+' -and
        $s -notmatch '(?im)^\s*(fatal|failed|unreachable):' -and $s -notmatch '\[localhost\s*->') 'Smoke markers/version output missing or errors present.'
    $recaps=@([regex]::Matches($s,'(?m)^\s*([^\s:]+)\s*:\s*ok=(\d+)\s+changed=(\d+)\s+unreachable=(\d+)\s+failed=(\d+)([^\r\n]*)$'))
    Guard ($recaps.Count -eq 1) 'Expected one localhost recap.'
    $r=$recaps[0].Groups
    Guard ($r[1].Value -ceq 'localhost' -and $r[2].Value -eq '5' -and $r[3].Value -eq '0' -and $r[4].Value -eq '0' -and $r[5].Value -eq '0' -and
        $r[6].Value -notmatch '(?:skipped|rescued|ignored)=[1-9][0-9]*') 'Smoke recap is not a clean localhost-only success.'
    $recordedHost=TrackedJson $hostFile
    Guard ($recordedHost.vmid -eq $vmid -and $recordedHost.computer -ceq $env:COMPUTERNAME -and
        $recordedHost.hypervisor -eq $true -and $recordedHost.ApplicableAWX001 -ceq 'OPERATOR_CONFIRMED' -and
        $recordedHost.VMTopology -ceq 'PASS') 'Host prerequisite observation differs.'
    $savedSettings=TrackedJson $settingsFile
    CheckJobSettings $savedSettings.template -Template
    CheckJobSettings $j
    Guard ($savedSettings.project.id -eq $o.ProjectId -and $savedSettings.template.id -eq $o.TemplateId -and
        $savedSettings.template.project -eq $o.ProjectId -and $savedSettings.template.inventory -eq $o.InventoryId -and
        $savedSettings.template.execution_environment -eq $o.EEId -and $savedSettings.inventory.id -eq $o.InventoryId -and
        $savedSettings.host.name -ceq 'localhost' -and $savedSettings.host.enabled -eq $true -and
        $savedSettings.execution_environment.id -eq $o.EEId -and $savedSettings.execution_environment.image -ceq $approvedEE) 'Saved isolated settings linkage differs.'
    Guard ($j.event_processing_finished -eq $true -and $j.launch_type -ceq 'manual' -and
        $j.scm_branch -ceq '' -and $j.CredentialCount -eq 0) 'Completed manual credential-free job required.'
    if($Engineering){
        $actualRuntime=TrackedJson $runtime
        Guard (($actualRuntime | ConvertTo-Json -Depth 10 -Compress) -ceq ($before.Guest.job_capture | ConvertTo-Json -Depth 10 -Compress) -and
            $actualRuntime.proof.container -ceq $o.RuntimeContainer) 'Captured job runtime differs.'
        Guard ($j.NoPrivilegeEscalation -eq $true -and $j.JobArgumentsSHA256 -cmatch '^[A-F0-9]{64}$') 'Engineering job argument verification missing.'
        CheckRuntime $actualRuntime $j $before $after
    }
    if(!$Collecting){
        Guard (@($o.FileHashes.PSObject.Properties).Count -eq $evidenceFiles.Count) 'Smoke artifact hash inventory incomplete.'
        foreach($f in $evidenceFiles){
            Guard ($o.FileHashes.PSObject.Properties[$f].Value -ceq $hashes[$f]) 'Smoke artifact changed since collection.'
        }
    }
    if($SmokeOnly){return}
    $smokeFile=TrackPrivateFile $o.SmokeObservationPath
    Guard ($hashes[$smokeFile] -eq $o.SmokeObservationSHA256 -and $smokeFile -ine $ObservationPath -and (Split-Path $smokeFile -Leaf) -cmatch '^AWX-010-Observed-[a-f0-9]{32}\.json$') 'Original smoke observation changed.'
    $original=TrackedJson $smokeFile
    foreach($property in $original.PSObject.Properties){
        Guard (($property.Value | ConvertTo-Json -Compress -Depth 15) -ceq ($o.($property.Name) | ConvertTo-Json -Compress -Depth 15)) 'Combined final observation differs from original smoke evidence.'
    }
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
function ObserveGuest([switch]$CaptureJob) {
    AssertHashes; AssertPending; HostChecks
    Guard ((Digest $GuestProbePath) -eq $probeDigest -and (Digest $GuestLibraryPath) -eq $libraryDigest) 'Guest component hash differs.'
    $attempt=[guid]::NewGuid().ToString('N')
    $request=[ordered]@{
        vmid=$vmid;attempt=$attempt;config=$cfgHash;hostname=$c.Ubuntu.Hostname;ip=$ip;capture_job=[bool]$CaptureJob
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
# Only the exact verified controller certificate, normal Windows trust and IP
# validation are accepted on every authenticated request. No global TLS override.
function Initialize-AwxApi {
    if (-not ('SecureHeadway.AwxPinnedTlsR01' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Net.Security;
using System.Security.Cryptography;
namespace SecureHeadway {
 public sealed class AwxPinnedTlsR01 {
  private readonly string expected;
  public AwxPinnedTlsR01(string hash) { expected = hash; }
  public RemoteCertificateValidationCallback Callback {
   get { return Validate; }
  }
  private bool Validate(object sender, System.Security.Cryptography.X509Certificates.X509Certificate certificate,
      System.Security.Cryptography.X509Certificates.X509Chain chain, SslPolicyErrors errors) {
   if (errors != SslPolicyErrors.None || certificate == null) return false;
   using (var sha = SHA256.Create()) {
    return String.Equals(BitConverter.ToString(sha.ComputeHash(certificate.GetRawCertData())).Replace("-", ""), expected,
     StringComparison.OrdinalIgnoreCase);
   }
  }
 }
}
'@
    }
}
function AwxGet([string]$Relative,[switch]$Bytes) {
    Guard ($Relative -cmatch '^/api/v2/[A-Za-z0-9_/?=&.%+-]+$' -and !$Relative.Contains('..')) 'Invalid AWX API route.'
    $req=[Net.HttpWebRequest]::Create($app.Guest.https_url+$Relative)
    $req.Proxy=$null;$req.AllowAutoRedirect=$false;$req.Method='GET'
    $req.Timeout=30000;$req.ReadWriteTimeout=30000;$req.KeepAlive=$false
    $pin=[SecureHeadway.AwxPinnedTlsR01]::new([string]$app.Guest.certificate_sha256)
    $req.ServerCertificateValidationCallback=$pin.Callback
    $ptr=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($token)
    try {
        $req.Headers['Authorization']='Bearer '+[Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
        $response=$req.GetResponse()
        try {
            Guard ($response.StatusCode -eq 200) 'Unexpected AWX API response.'
            $stream=$response.GetResponseStream();$memory=[IO.MemoryStream]::new()
            try {
                $buffer=New-Object byte[] 8192
                while (($n=$stream.Read($buffer,0,$buffer.Length)) -gt 0) {
                    Guard ($memory.Length+$n -le 2097152) 'AWX smoke API response exceeds safe bound.'
                    $memory.Write($buffer,0,$n)
                }
                $data=$memory.ToArray()
                if($Bytes){return ,$data}
                return ([Text.Encoding]::UTF8.GetString($data) | ConvertFrom-Json)
            } finally {$memory.Dispose();$stream.Dispose()}
        } finally {$response.Dispose()}
    } finally {
        $req=$null
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    }
}
function EmptyVars($v) {
    if ($null -eq $v){return $false}
    return (([string]$v).Trim() -cmatch '^(?:---\s*)?(?:\{\s*\})?$')
}
function CheckJobSettings($j,[switch]$Template) {
    if($Template){
        Guard ($j.become_enabled -is [bool] -and $j.become_enabled -eq $false) 'Disable template Privilege Escalation.'
    }
    Guard ($j.job_type -ceq 'run' -and $j.playbook -ceq 'ansible/playbooks/awx-smoke-test.yml' -and
        $j.limit -ceq 'localhost' -and
        (EmptyVars $j.extra_vars) -and $j.job_tags -ceq '' -and $j.skip_tags -ceq '' -and
        $j.job_slice_count -eq 1) 'Job/template settings are not the isolated smoke configuration.'
}
function CheckEngineeringJobArguments($job) {
    # AWX 24.6.1 JobDetailSerializer omits become_enabled. UnifiedJob exposes
    # job_args (JSON-encoded runner command). Do not retain or print raw args.
    Guard ($job.job_args -is [string] -and -not [string]::IsNullOrWhiteSpace($job.job_args)) 'Engineering job arguments unavailable.'
    try{$argv=($job.job_args | ConvertFrom-Json)}catch{throw 'Engineering job arguments malformed.'}
    Guard ($argv -is [array] -and $argv.Count -gt 1 -and @($argv | Where-Object {$_ -isnot [string]}).Count -eq 0) 'Engineering runner arguments malformed.'
    Guard (@($argv | Where-Object {$_ -cmatch '(?:^|/)ansible-playbook$'}).Count -eq 1) 'Engineering runner playbook command not identified.'
    Guard (@($argv | Where-Object {$_ -cmatch '^(?:-b|-K|--become(?:[=-].*)?|--ask-become-pass(?:=.*)?|--sudo(?:[=-].*)?|--ask-sudo-pass(?:=.*)?)$'}).Count -eq 0) 'Unexpected privilege escalation in actual runner arguments.'
    $digestObject=[Security.Cryptography.SHA256]::Create()
    try{return ([BitConverter]::ToString($digestObject.ComputeHash([Text.Encoding]::UTF8.GetBytes($job.job_args)))).Replace('-','')}
    finally{$digestObject.Dispose()}
}
function CheckHostVars($value) {
    $lines=@(([string]$value -split '\r?\n') | ForEach-Object {$_.Trim()} | Where-Object {$_ -and $_ -ne '---'})
    if($lines.Count -eq 2 -and $lines -ccontains 'ansible_connection: local' -and $lines -ccontains 'ansible_python_interpreter: "{{ ansible_playbook_python }}"'){return}
    try{$vars=([string]$value | ConvertFrom-Json)}catch{throw 'Localhost variables do not match the documented two values.'}
    Guard (@($vars.PSObject.Properties).Count -eq 2 -and $vars.ansible_connection -ceq 'local' -and
        $vars.ansible_python_interpreter -ceq '{{ ansible_playbook_python }}') 'Localhost variables differ.'
}
function RequireEmptyList([string]$Path) {
    $list=AwxGet ($Path+'?page_size=1')
    Guard ($list.count -eq 0) "Unexpected related objects: $Path"
}
function ReadSmokeSettings([int]$TemplateId) {
    $t=AwxGet "/api/v2/job_templates/$TemplateId/"
    CheckJobSettings $t -Template
    Guard ($t.id -eq $TemplateId -and $t.survey_enabled -eq $false -and
        $t.allow_simultaneous -eq $false -and $t.webhook_service -ceq '' -and
        $t.scm_branch -ceq '') 'Unexpected template options.'
    $ask=@($t.PSObject.Properties | Where-Object {$_.Name -like 'ask_*_on_launch'})
    Guard ($ask.Count -gt 0 -and @($ask | Where-Object {$_.Value -ne $false}).Count -eq 0) 'Disable all launch overrides.'
    foreach($field in @('project','inventory','execution_environment')){
        Guard ([string]$t.$field -cmatch '^[1-9][0-9]*$') "Template $field is not explicitly selected."
    }
    RequireEmptyList "/api/v2/job_templates/$TemplateId/credentials/"
    RequireEmptyList "/api/v2/job_templates/$TemplateId/schedules/"
    $p=AwxGet "/api/v2/projects/$($t.project)/"
    Guard ($p.id -eq $t.project -and $p.scm_type -ceq '' -and $p.local_path -ceq 'secureheadway-awx-smoke' -and
        $p.scm_url -ceq '' -and $p.scm_revision -ceq '' -and $p.status -ceq 'ok' -and $null -eq $p.credential) 'Exact manual project required.'
    $inv=AwxGet "/api/v2/inventories/$($t.inventory)/"
    Guard ($inv.id -eq $t.inventory -and $inv.kind -ceq '' -and (EmptyVars $inv.variables)) 'Dedicated static inventory without inventory variables required.'
    RequireEmptyList "/api/v2/inventories/$($inv.id)/groups/"
    RequireEmptyList "/api/v2/inventories/$($inv.id)/inventory_sources/"
    $hosts=AwxGet "/api/v2/inventories/$($inv.id)/hosts/?page_size=2"
    Guard ($hosts.count -eq 1 -and @($hosts.results).Count -eq 1 -and $hosts.results[0].name -ceq 'localhost' -and
        $hosts.results[0].enabled -eq $true) 'Exactly one enabled localhost required.'
    CheckHostVars $hosts.results[0].variables
    $ee=AwxGet "/api/v2/execution_environments/$($t.execution_environment)/"
    Guard ($ee.id -eq $t.execution_environment -and $ee.image -ceq $approvedEE -and $null -eq $ee.credential) 'Select the exact approved public execution environment (no registry credential).'
    # Retain only explicitly allowlisted, non-secret fields.
    [ordered]@{
        project=($p | Select-Object -Property @('id','scm_type','local_path','scm_url','scm_revision','status','credential'))
        template=($t | Select-Object -Property @('id','name','project','inventory','execution_environment','job_type','playbook','limit','become_enabled','job_slice_count','survey_enabled','allow_simultaneous','webhook_service','scm_branch','extra_vars','job_tags','skip_tags'))
        launch_overrides=@($ask | ForEach-Object {$_.Name} | Sort-Object)
        inventory=($inv | Select-Object -Property @('id','kind'))
        host=($hosts.results[0] | Select-Object -Property @('id','name','enabled'))
        execution_environment=($ee | Select-Object -Property @('id','image','credential'))
    }
}
function NewEvidence([string]$Prefix,$Value) {
    $file=Record $Prefix $Value
    Guard (Test-Path -LiteralPath $file -PathType Leaf) 'Evidence record was not written.'
    return $file
}
function SourceEvidence($live) {
    NewEvidence 'AWX-010-LocalSource' ([ordered]@{
        Revision='R05';Status='PASS';VMId=$vmid;ConfigurationSHA256=$cfgHash;RestartEvidenceSHA256=$restartHash;
        Guest=$live;TimestampUtc=$live.observed_utc
    })
}
function Test-AwxJobPodIdentity([string]$JobId,$PodName,$GenerateName) {
    if ($JobId -cnotmatch '\A[1-9][0-9]*\z' -or $PodName -isnot [string] -or $GenerateName -isnot [string]) {
        return $false
    }
    $baseName='automation-job-'+$JobId
    if ($PodName -ceq $baseName -and $GenerateName -ceq '') { return $true }
    $prefix=$baseName+'-'
    return ($GenerateName -ceq $prefix -and $PodName -cmatch ('\A'+[regex]::Escape($prefix)+'[a-z0-9]{5}\z'))
}
function CheckRuntime($runtime,$j,$before,$after) {
    $r=$runtime.proof
    $manifest='sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
    $config='sha256:f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217'
    Guard ($r.job_id -eq $j.id -and (Test-AwxJobPodIdentity ([string]$j.id) $r.pod $r.pod_generate_name)) 'Actual job ID and pod name/generateName correlation failed.'
    Guard ($j.is_container_group -eq $true -and $j.work_unit_id -cmatch '^[A-Za-z0-9_-]+$' -and
        $r.pod_uid -cmatch $uuidPattern -and
        $r.namespace -ceq 'awx' -and $r.container -cmatch '^containerd://[a-f0-9]{64}$' -and
        $r.image -ceq $approvedEE -and $r.manifest -ceq $manifest -and $r.config -ceq $config -and
        $r.repo_digest -ceq ('quay.io/ansible/awx-ee@'+$manifest) -and
        @($manifest,$config,'sha256:89593d2a0268acacdbd1c075d8810ab50d961cf7769e36de19219bb6cb4efcc1') -ccontains $r.image_id) 'Actual job-to-container CRI manifest correlation failed.'
    Guard ($r.cri_endpoint -ceq 'unix:///run/k3s/containerd/containerd.sock') 'Runtime CRI endpoint differs.'
    $expectedRef='quay.io/ansible/awx-ee@'+$r.image_id
    if($r.image_id -ceq $config){
        Guard ($r.cri_lookup_mode -ceq 'observed-config' -and $r.cri_lookup -ceq $config) 'Observed config-ID lookup differs.'
    }else{
        Guard (($r.cri_lookup_mode -ceq 'observed-repo-digest' -and $r.cri_lookup -ceq $expectedRef) -or
            ($r.cri_lookup_mode -ceq 'verified-config-fallback' -and $r.cri_lookup -ceq $config)) 'Immutable repository/config lookup differs.'
    }
    $captured=[DateTimeOffset]::Parse([string]$r.captured_utc)
    $jobStart=[DateTimeOffset]::Parse([string]$j.started)
    $jobFinish=[DateTimeOffset]::Parse([string]$j.finished)
    $containerStart=[DateTimeOffset]::Parse([string]$r.container_started_utc)
    $observerStart=[DateTimeOffset]::Parse([string]$runtime.started_utc)
    $observerFinish=[DateTimeOffset]::Parse([string]$runtime.finished_utc)
    # Kubernetes timestamps have second precision. Require the actual
    # container start inside the job interval (one second rounding only).
    Guard ($before.Guest.boot -ceq $after.Guest.boot -and
        $observerStart -le $jobStart -and $jobStart -le $jobFinish -and
        $containerStart -ge $jobStart.AddSeconds(-1) -and $containerStart -le $jobFinish -and
        $containerStart -le $captured -and $captured -ge $jobStart -and
        $captured -le $observerStart.AddSeconds(180) -and $captured -le $observerFinish) 'Runtime capture does not bracket the same actual job and guest boot.'
    if($r.capture_state -ceq 'running'){
        Guard ($r.container_finished_utc -ceq '' -and $captured -le $jobFinish) 'Running container capture outside actual job interval.'
    }elseif($r.capture_state -ceq 'terminated'){
        $containerFinish=[DateTimeOffset]::Parse([string]$r.container_finished_utc)
        Guard ($containerFinish -ge $containerStart -and $containerFinish -ge $jobStart -and
            $containerFinish -le $captured) 'Terminated container interval differs from actual job.'
    }else{throw 'Unverified runtime container state.'}
}
function Wait-AwxJobEvents([int]$JobId) {
    $job=AwxGet "/api/v2/jobs/$JobId/"
    Guard ($job.id -eq $JobId) 'Unexpected job ID while waiting for event processing.'
    $wait=[Diagnostics.Stopwatch]::StartNew()
    $waitingForEvents=$false
    for($poll=0;$poll -lt 60 -and $wait.Elapsed.TotalSeconds -lt 120 -and
        (@('new','pending','waiting','running') -ccontains $job.status -or
         ($job.status -ceq 'successful' -and $job.event_processing_finished -ne $true));$poll++){
        if(!$waitingForEvents){Write-Host 'Waiting for completion and AWX job-event processing (up to 120 seconds plus the final bounded API read).';$waitingForEvents=$true}
        Start-Sleep -Seconds 2
        $job=AwxGet "/api/v2/jobs/$JobId/"
        Guard ($job.id -eq $JobId) 'Unexpected job ID while waiting for event processing.'
    }
    Guard ($job.status -ceq 'successful' -and $job.event_processing_finished -eq $true) 'Actual job or complete event processing not verified; review the same job, do not relaunch.'
    return $job
}
function GetLatestSmokeJobId($latest) {
    Guard ($latest.count -gt 0 -and @($latest.results).Count -eq 1) 'No job found for this template. Launch the smoke job once in AWX, then run AWX-010 again.'
    Guard ([string]$latest.results[0].id -cmatch '^[1-9][0-9]*$') 'Invalid latest smoke job identity.'
    return [int]$latest.results[0].id
}
function CollectSmoke([switch]$Engineering) {
    VerifyWindowsHttps
    HostChecks
    Guard ((Read-Host 'Confirm applicable AWX-001 host prerequisites passed and all blocking hardware findings are resolved (Y/N)') -ieq 'Y') 'Host prerequisites require actual confirmation.'
    $hostOS=Get-CimInstance Win32_OperatingSystem
    $hostRecord=NewEvidence 'AWX-010-Host' ([ordered]@{
        computer=$env:COMPUTERNAME;os=$hostOS.Caption;architecture=$hostOS.OSArchitecture;version=$hostOS.Version
        hypervisor=(Get-CimInstance Win32_ComputerSystem).HypervisorPresent;vmid=$vmid;timestamp=[DateTime]::UtcNow.ToString('o')
        ApplicableAWX001='OPERATOR_CONFIRMED';VMTopology='PASS'
    })
    Initialize-AwxApi
    $token=Read-Host 'Temporary read-scope AWX personal access token (hidden)' -AsSecureString
    try {
        Guard ($token.Length -gt 0) 'Read-only AWX token required.'
        $me=AwxGet '/api/v2/me/'
        Guard ($me.count -eq 1 -and @($me.results).Count -eq 1 -and [string]$me.results[0].id -match '^[1-9][0-9]*$') 'Use a temporary read token from the authorized AWX user.'
        $templateName=Read-Host 'Smoke job template name [AWX Installation Smoke Test]'
        if(!$templateName){$templateName='AWX Installation Smoke Test'}
        $found=AwxGet ('/api/v2/job_templates/?name='+[Uri]::EscapeDataString($templateName)+'&page_size=2')
        Guard ($found.count -eq 1 -and @($found.results).Count -eq 1 -and $found.results[0].name -ceq $templateName) 'Cannot resolve a unique exact smoke job template.'
        $tid=[int]$found.results[0].id
        $settings=ReadSmokeSettings $tid
        $settingsPath=NewEvidence 'AWX-010-Settings' $settings
        $projectPath=NewEvidence 'AWX-010-Project' $settings.project
        $latest=AwxGet "/api/v2/jobs/?job_template=$tid&order_by=-id&page_size=1"
        Write-Host "Verified template: $templateName (ID $tid)."
        if($Engineering){
            $baseline=if($latest.count -gt 0){[int]$latest.results[0].id}else{0}
            Write-Host "Verified template: $templateName (ID $tid). WAIT for the RUNTIME OBSERVER READY message before launching."
            Guard ((Read-Host 'Authorize read-only runtime observation and one manual smoke job (Y/N)') -ieq 'Y') 'Smoke job canceled.'
            $before=ObserveGuest -CaptureJob
            CheckSmokeSource $before.smoke_source
            $beforePath=SourceEvidence $before
            Guard ($before.job_capture.proof.job_id -gt $baseline) 'No new job was captured.'
            $jid=[int]$before.job_capture.proof.job_id
            Write-Host "Captured job $jid. Wait for Successful in AWX, then press Enter."
            $null=Read-Host
            $new=AwxGet "/api/v2/jobs/?job_template=$tid&id__gt=$baseline&page_size=2"
            Guard ($new.count -eq 1 -and @($new.results).Count -eq 1 -and $new.results[0].id -eq $jid) 'Expected exactly one newly launched job from the selected template.'
        }else{
            $jid=GetLatestSmokeJobId $latest
            Write-Host "Verifying existing job $jid for $templateName; no new launch needed."
        }
        $job=Wait-AwxJobEvents $jid
        CheckJobSettings $job
        Guard ($job.id -eq $jid -and $job.status -ceq 'successful' -and $job.event_processing_finished -eq $true -and
            $job.launch_type -ceq 'manual' -and $job.job_template -eq $tid -and
            $job.project -eq $settings.project.id -and $job.inventory -eq $settings.inventory.id -and
            $job.execution_environment -eq $settings.execution_environment.id -and $job.scm_revision -ceq '' -and
            $job.scm_branch -ceq '') 'Actual job did not successfully complete with the verified settings.'
        RequireEmptyList "/api/v2/jobs/$jid/credentials/"
        $jobRecord=$job | Select-Object -Property @('id','project','inventory','job_template','execution_environment','status','scm_revision','playbook','limit','job_type','started','finished','event_processing_finished','launch_type','extra_vars','job_tags','skip_tags','job_slice_count','scm_branch')
        $jobRecord | Add-Member -NotePropertyName CredentialCount -NotePropertyValue 0
        if($Engineering){
            $ig=$job.summary_fields.instance_group
            Guard ($ig.is_container_group -eq $true) 'Job is not a positively identified Kubernetes container-group run.'
            $jobRecord | Add-Member -NotePropertyName is_container_group -NotePropertyValue $ig.is_container_group
            foreach($field in @('execution_node','controller_node','work_unit_id')){
                $jobRecord | Add-Member -NotePropertyName $field -NotePropertyValue $job.$field
            }
            $jobRecord | Add-Member -NotePropertyName JobArgumentsSHA256 -NotePropertyValue (CheckEngineeringJobArguments $job)
            $jobRecord | Add-Member -NotePropertyName NoPrivilegeEscalation -NotePropertyValue $true
        }
        $jobPath=NewEvidence 'AWX-010-Job' $jobRecord
        $stdoutPath=LocalPath (Join-Path $vd ("AWX-010-Stdout-"+[guid]::NewGuid().ToString('N')+'.txt'))
        [byte[]]$stdout=AwxGet "/api/v2/jobs/$jid/stdout/?format=txt_download" -Bytes
        Guard ($stdout.Length -gt 0) 'Native job stdout missing.'
        $stream=[IO.File]::Open($stdoutPath,'CreateNew','Write','None')
        try{$stream.Write($stdout,0,$stdout.Length)}finally{$stream.Dispose()}
        $settingsAfter=ReadSmokeSettings $tid
        Guard (($settings | ConvertTo-Json -Depth 10 -Compress) -ceq ($settingsAfter | ConvertTo-Json -Depth 10 -Compress)) 'Smoke configuration changed during the job.'
        if(!$Engineering){
            $latestAfter=AwxGet "/api/v2/jobs/?job_template=$tid&order_by=-id&page_size=1"
            Guard ((GetLatestSmokeJobId $latestAfter) -eq $jid) 'A newer job appeared during verification. Review that job and rerun AWX-010 without launching again.'
        }
        if($Engineering){
            $after=ObserveGuest
            CheckSmokeSource $after.smoke_source
            $afterPath=SourceEvidence $after
            $runtimePath=NewEvidence 'AWX-010-Runtime' $before.job_capture
        }
        $checks=[ordered]@{}
        $requiredChecks=if($Engineering){@(1..8 | ForEach-Object {'CD-A5-V{0:D2}' -f $_})}else{@(1..6 | ForEach-Object {'SMOKE-V{0:D2}' -f $_})}
        foreach($field in $requiredChecks){$checks[$field]='OBSERVED_PASS'}
        $schema=if($Engineering){'AWX-010-R06-engineering'}else{'AWX-010-R06-functional'}
        $prefix=if($Engineering){'AWX-010-EngineeringObserved'}else{'AWX-010-Observed'}
        $o=[ordered]@{
            Schema=$schema;VMId=$vmid;ConfigurationSHA256=$cfgHash;RestartEvidenceSHA256=$restartHash;
            Controller=$app.Guest.https_url;AWXVersion='24.6.1';HostPrerequisites='OBSERVED_PASS';CurrentAuthenticatedAccess='OBSERVED_PASS';
            HostEvidencePath=$hostRecord;ProjectDetailsPath=$projectPath;
            JobDetailsPath=$jobPath;StdoutPath=$stdoutPath;StdoutSHA256=Digest $stdoutPath;
            SettingsEvidencePath=$settingsPath;Checks=$checks;ProjectId=$settings.project.id;ProjectSCMType='';ProjectLocalPath=$settings.project.local_path;
            ProjectSCMURL='';ProjectSCMRevision='';ProjectStatus=$settings.project.status;InventoryId=$settings.inventory.id;TemplateId=$tid;
            EEId=$settings.execution_environment.id;JobId=$jid;JobStatus=$job.status;JobRevision=$job.scm_revision;JobStartedUtc=$job.started;
            JobFinishedUtc=$job.finished;Playbook=$job.playbook;Limit=$job.limit;InventoryHost=$settings.host.name;JobType=$job.job_type;
            EEImage=$settings.execution_environment.image;
            TimestampUtc=[DateTime]::UtcNow.ToString('o')
        }
        $evidenceFiles=@($projectPath,$hostRecord,$jobPath,$stdoutPath,$settingsPath)
        if($Engineering){
            $o['BeforeSourcePath']=$beforePath;$o['AfterSourcePath']=$afterPath;$o['RuntimeEvidencePath']=$runtimePath
            $o['RuntimeManifestDigest']=$before.job_capture.proof.manifest
            $o['RuntimeJobId']=$before.job_capture.proof.job_id;$o['RuntimeContainer']=$before.job_capture.proof.container
            $evidenceFiles+=@($beforePath,$afterPath,$runtimePath)
        }
        # Validate before writing a PASS record; use the same functional checks as AWX-011.
        $ObservationPath=Join-Path $vd ($prefix+'-'+[guid]::NewGuid().ToString('N')+'.json')
        CheckObserved ($o | ConvertTo-Json -Depth 15 | ConvertFrom-Json) -SmokeOnly -Collecting -Engineering:$Engineering
        $fileHashes=[ordered]@{}
        foreach($file in $evidenceFiles){
            $fileHashes[$file]=$hashes[$file]
        }
        $o['FileHashes']=$fileHashes
        AssertHashes;AssertPending;HostChecks;VerifyWindowsHttps
        $saved=Record $prefix $o
        Guard (Test-Path -LiteralPath $saved -PathType Leaf) 'Smoke evidence missing after write.'
        if($Engineering){Write-Host "AWX-010 ENGINEERING PASS - job $jid, live runtime, exact stdout and source verified."}
        else{Write-Host "AWX-010 PASS - job $jid completed successfully; five expected tasks and clean localhost recap verified. Ready for AWX-011."}
    }finally{
        if($token){$token.Dispose()}
        Write-Host 'Revoke the temporary read-only token in AWX now (success or failure).'
    }
}
function SelectRecord([string]$Filter,[string]$Description) {
    $files=@(Get-ChildItem -LiteralPath $vd -Filter $Filter -File | Sort-Object LastWriteTimeUtc -Descending)
    $matches=@()
    foreach($f in $files){
        $record=ReadJson $f.FullName
        if($Filter -ceq 'AWX-010-Observed-*.json' -and ($null -eq $record.PSObject.Properties['Schema'] -or $record.Schema -cne 'AWX-010-R06-functional')){continue}
        if($Filter -ceq 'AWX-011-Verification-*.json' -and ($null -eq $record.PSObject.Properties['Revision'] -or $record.Revision -cne 'R07')){continue}
        if($record.VMId -eq $vmid -and $record.ConfigurationSHA256 -eq $cfgHash){$matches+=@($f)}
    }
    Guard ($matches.Count -gt 0) "No matching $Description record. Complete the previous activity."
    if($matches.Count -eq 1){return $matches[0].FullName}
    Write-Host "Select the intended $Description record:"
    for($i=0;$i -lt $matches.Count;$i++){Write-Host ("{0}. {1} ({2:u})" -f ($i+1),$matches[$i].Name,$matches[$i].LastWriteTimeUtc)}
    $choice=Read-Host 'Number (Q cancels)'
    Guard ($choice -match '^[1-9][0-9]{0,5}$' -and [int]$choice -le $matches.Count) 'No evidence record selected.'
    return $matches[[int]$choice-1].FullName
}
function CollectDisposition($smoke) {
    $data=[ordered]@{}
    foreach($property in $smoke.PSObject.Properties){$data[$property.Name]=$property.Value}
    $data['SmokeObservationPath']=$ObservationPath
    $data['SmokeObservationSHA256']=$hashes[$ObservationPath]
    Write-Host 'Initial independent backup: 1. Verified protected copy  2. Deferred  3. Not verified'
    $decision=Read-Host 'Select actual backup disposition'
    switch($decision){
        '1' {
            Guard ((Read-Host 'Confirm independent copy, independent decryption/key custody and native staging finalization were actually verified (Y/N)') -ieq 'Y') 'Protected backup not confirmed.'
            $path=Read-Host 'Path to retained non-secret independent backup verification evidence in this installation Verification directory'
            $data['BackupEvidencePath']=TrackPrivateFile $path
            $data['BackupArchiveSHA256']=(Read-Host 'Independently verified ciphertext SHA-256 from recovery procedure').ToLowerInvariant()
            Guard ($data.BackupArchiveSHA256 -cmatch '^[a-f0-9]{64}$') 'Actual protected archive digest required.'
            $data['BackupDisposition']='VERIFIED_PROTECTED_COPY'
        }
        '2' {$data['BackupDisposition']='DEFERRED'}
        '3' {$data['BackupDisposition']='NOT_VERIFIED'}
        default {throw 'Choose the actual disposition; no default is assumed.'}
    }
    if($appRecovery -cne 'no'){
        Guard ((Read-Host 'Confirm independent restore evidence, expected selected data and synthetic credential decryptability were actually verified (Y/N)') -ieq 'Y') 'Required recovery observations unresolved.'
        $data['RecoveryEvidencePath']=TrackPrivateFile (Read-Host 'Path to retained sanitized recovery observation in this installation Verification directory')
        $data['RecoveryArchiveSHA256']=$appRecovery;$data['RecoveryObserved']='OBSERVED_PASS'
    }
    NewEvidence 'AWX-011-Observed' $data
}

Write-Host "=== BEGIN AWX-010/011/012 R07 | $Action ==="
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
    if($Action -cne 'CollectSmoke'){
        # Exact strict SSH trust options; do not modify trust or key material.
        $ssh=(Get-Command ssh.exe -CommandType Application).Source
        $sshArgs=@('-F','NUL','-o',('UserKnownHostsFile="'+$trust.Replace('\','/')+'"'),'-o','GlobalKnownHostsFile=NUL','-o',"HostKeyAlias=$alias",'-o','HostKeyAlgorithms=ssh-ed25519','-o','UpdateHostKeys=no','-o','CheckHostIP=no','-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=15','-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
        if($c.SSH.Mode -eq 'Key'){
            $key=LocalPath $c.SSH.PrivateKeyPath
            Guard (Test-Path -LiteralPath $key -PathType Leaf) 'Missing configured private key.'
            $sshArgs+=@('-i',$key,'-o','IdentitiesOnly=yes','-o','PreferredAuthentications=publickey','-o','PasswordAuthentication=no','-o','KbdInteractiveAuthentication=no')
        }elseif($c.SSH.Mode -eq 'Password'){$sshArgs+=@('-o','PreferredAuthentications=password','-o','PubkeyAuthentication=no')}
        else{throw 'Unsupported SSH mode.'}
    }
    $closeProof=$null
    CheckSmokeSource $app.Guest.smoke_source
    CheckSmokeSource $nine.Guest.smoke_source
    if(@('CollectSmoke','CollectEngineeringSmoke') -ccontains $Action){
        Guard (!$ObservationPath -and !$VerificationRecord) 'Smoke collection does not consume manual evidence.'
        CollectSmoke -Engineering:($Action -ceq 'CollectEngineeringSmoke')
        $status='PASS';$exitCode=0
        return
    }
    if($Action -ceq 'Close'){
        Guard (!$ObservationPath) 'Close requires the exact prior AWX-011 verification record, not fresh input.'
        if(!$VerificationRecord){$VerificationRecord=SelectRecord 'AWX-011-Verification-*.json' 'final verification'}
        $recordPath=LocalPath $VerificationRecord
        Guard ($recordPath.StartsWith($vd.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase) -and (Split-Path $recordPath -Leaf) -cmatch '^AWX-011-Verification-[a-f0-9]{32}\.json$') 'Select a prior AWX-011 record from this installation.'
        $recordHash=Digest $recordPath
        $closeProof=ReadJson $recordPath
        Guard ($closeProof.Revision -ceq 'R07' -and $closeProof.Status -ceq 'PASS' -and $closeProof.VMId -eq $vmid -and $closeProof.ConfigurationSHA256 -eq $cfgHash -and $closeProof.ConfigurationPath -ieq $ConfigurationPath -and $closeProof.RecoveryArchive -ceq $appRecovery) 'Matching prior final verification PASS is required.'
        Guard ($closeProof.Guest.status -ceq 'PASS' -and $closeProof.Guest.vmid -eq $vmid -and $closeProof.Guest.config -eq $cfgHash -and $closeProof.Guest.awx_uid -ceq $app.Guest.awx_uid -and $closeProof.Guest.claim_uid -ceq $app.Guest.claim_uid -and $closeProof.Guest.recovery_archive -ceq $appRecovery) 'Prior verification has no matching live observation.'
        foreach($check in @('CD-A7-V01/V02','CD-A7-V03','CD-A7-V04','CD-A7-V05')){
            Guard (@($closeProof.Checks | Where-Object {$_.Check -ceq $check -and $_.Status -ceq 'PASS'}).Count -eq 1) "Prior verification is incomplete: $check"
        }
        $ObservationPath=$closeProof.ObservationPath
    }else{
        Guard (!$VerificationRecord) 'Verify does not consume a previous final record.'
        if(!$ObservationPath){$ObservationPath=SelectRecord 'AWX-010-Observed-*.json' 'smoke verification'}
        $ObservationPath=TrackPrivateFile $ObservationPath
        $smoke=TrackedJson $ObservationPath
        CheckObserved $smoke -SmokeOnly
        $ObservationPath=CollectDisposition $smoke
    }
    $ObservationPath=TrackPrivateFile $ObservationPath
    $o=TrackedJson $ObservationPath
    CheckObserved $o
    Result 'CD-A7-V04' 'PASS' 'Authenticated functional smoke evidence, successful job, clean stdout and applicable operator host/recovery observations checked; engineering qualification is separate.'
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
        Record 'AWX-011-Verification' ([ordered]@{Revision='R07';Status='PASS';VMId=$vmid;VMName=$name;ConfigurationPath=$ConfigurationPath;ConfigurationSHA256=$cfgHash;RecoveryArchive=$appRecovery;ObservationPath=$ObservationPath;EvidenceHashes=$hashes;Guest=$live;Checks=@($rows.ToArray());BackupDisposition=$o.BackupDisposition;TimestampUtc=[DateTime]::UtcNow.ToString('o')})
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
        Record 'AWX-012-Closure' ([ordered]@{Revision='R07';Status=$disposition;VMId=$vmid;ConfigurationSHA256=$cfgHash;ConfigurationPath=$ConfigurationPath;VerificationSHA256=$recordHash;Decision=$decision;ProcessAbsent=(!$afterProcess);UserAbsent=(!$afterUser);Error=$cleanupError;TimestampUtc=[DateTime]::UtcNow.ToString('o')})
        $status=$disposition
        if($disposition -ne 'REVIEW_REQUIRED'){$exitCode=0}
    }
}catch{
    Write-Host "FAIL / REVIEW REQUIRED: $($_.Exception.Message)"
    $status='REVIEW REQUIRED'
}finally{
    foreach($lease in $locks){$lease.Dispose()}
    Write-Host "=== END AWX-010/011/012 R07 | $Action | $status ==="
}
exit $exitCode
