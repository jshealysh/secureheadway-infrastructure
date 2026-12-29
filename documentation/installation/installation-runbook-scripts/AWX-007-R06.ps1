#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Complete one approved AWX Operator installation step per invocation.
.DESCRIPTION
  R06: exact AWX-003V R08 result IDs and coordinated A.8.1 evidence lineage; use archived guides for older revisions.
 R02 consumes completed AWX-004/005/006 evidence and approved upstream pins.
 Run on the Hyper-V host under the installation Windows account. Uses verified
 installation artifacts and VM-scoped SSH trust; no guessed disk or credentials.
 No disk creation, formatting, forced power off, firewall change or rollback.
 R02 verifies an existing pending Step 5 deployment without replay; other interrupted mutations require review.
 Guest script is supplied by the pinned runbook launcher.
#>
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$GuestScriptPath,[string]$ConfigurationPath)
$ErrorActionPreference = 'Stop'
$GuestDigest = '5685C7B35E2AD9E79E26FA5344A740D2495476972D591840BC972331CB53C858'
$Version = 'v1.37.4+k3s1'
$OperatorVersion = '2.19.1'
$SourceCommit = 'dd37ebd440edf953d822f2c134833a44a8e77532'
$SourceManifest = @'
[{"path":"config/default/kustomization.yaml","bytes":872,"sha256":"28c1bf3f11b52afaf8df331012c2b3de1608abe333cf252b3b5bfecf6c5f0558"},{"path":"config/default/manager_auth_proxy_patch.yaml","bytes":1143,"sha256":"4883cd2752f2223cf80d7ba91014f3f976b0ca63c67887462b5567a02c63eb43"},{"path":"config/manager/kustomization.yaml","bytes":316,"sha256":"e66b62d386ece6d66b69ed0f5c4b129ba6413ebfe80c19877eec7f45949f7e94"},{"path":"config/manager/manager.yaml","bytes":2397,"sha256":"498a86eb3de2f63a2aa9c2712ab5967ec8f92efe129b769449edf455314f1096"},{"path":"config/manager/controller_manager_config.yaml","bytes":897,"sha256":"c7d1e4c9a1b9bc2428d9d33bba9764c7d1c51563d02c708dcf7c43658d7b624b"},{"path":"config/crd/kustomization.yaml","bytes":405,"sha256":"faf370a0439962712754068389aca154750fc8508658bf5c6ff95c0831cc4301"},{"path":"config/crd/bases/awx.ansible.com_awxs.yaml","bytes":90998,"sha256":"ae553cb0cec8f07d920a541654f59486c66a08ccda53e6f41ccdf14368379ee8"},{"path":"config/crd/bases/awx.ansible.com_awxbackups.yaml","bytes":5794,"sha256":"55a54cb986d2c98ecbfb59cabe5098b2664904ceda0c8cfd96e37064365fba71"},{"path":"config/crd/bases/awx.ansible.com_awxrestores.yaml","bytes":5913,"sha256":"7c383a5ec8dc4aa839336120424a928063c04df27cab2e456bb8ccbcace4c70b"},{"path":"config/crd/bases/awx.ansible.com_awxmeshingresses.yaml","bytes":21053,"sha256":"b8fbb352b13298b5e5c2cd80b68541e85bd0984162f495ec1266287907d1f4e6"},{"path":"config/rbac/kustomization.yaml","bytes":693,"sha256":"f2c96481bb1050c3c524222aab0808fefe34117497db20b14fb7f562a851cd0c"},{"path":"config/rbac/service_account.yaml","bytes":93,"sha256":"825ecfe0af80cf0429628f1a210be3fe039b290d399caaa632c014651cc54c52"},{"path":"config/rbac/role.yaml","bytes":2490,"sha256":"12bdc53a44ae0c00d3fb144b26d83e715aede80dfa2c30bd50c628c26cf17f04"},{"path":"config/rbac/role_binding.yaml","bytes":254,"sha256":"221d35eebf2f757d265a3f065f8ad3fc277fbb34aeab649fdf0d118637ff31f7"},{"path":"config/rbac/leader_election_role.yaml","bytes":476,"sha256":"48f377170a622e1c59e5553168144c606e84967ed31f31431b7e3a1f84392f3a"},{"path":"config/rbac/leader_election_role_binding.yaml","bytes":274,"sha256":"ae75534f40d53d1c287607edd33b4cd54bd613f1ff5d2ff078caeb53f0b685ed"},{"path":"config/rbac/auth_proxy_service.yaml","bytes":286,"sha256":"4e09fd89ec2a92193cd4bcfa6ca4f135c02d8703106d9bef5c268da1d8695032"},{"path":"config/rbac/auth_proxy_role.yaml","bytes":280,"sha256":"711c647635220035fa64424ea9f0398be7d02de1480c2122f108a53254d33dfe"},{"path":"config/rbac/auth_proxy_role_binding.yaml","bytes":268,"sha256":"900e0937fbcfdd4a5d7c44461675babbdd65224f4ef8544f138e5e5060f7d923"},{"path":"config/rbac/auth_proxy_client_clusterrole.yaml","bytes":150,"sha256":"265c1a9eb994019c6f8cf3f919a83452bb3615893d15bedfe65399bc369d7f6f"}]
'@ | ConvertFrom-Json
$upload = 'none'
$previousAttempt = 'none'
$recoverDeploy = $false
$pendingHash = ''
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
    Guard ((Digest $cp) -eq $cfgHash -and (Digest $storageEvidencePath) -eq $storageHash -and (Digest $prereqPath) -eq $prereqHash -and (Digest $k3sPath) -eq $k3sHash) 'Installation configuration or AWX-004/005 evidence changed.'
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

# HTTPS-only manual redirects; cap time and bytes, never execute fetched content here.
function DownloadBounded([string]$Url,[string]$Destination,[long]$Limit,[string[]]$Hosts) {
    $uri = [Uri]$Url
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $response = $null
    try {
        for ($hop=0; $hop -le 5; $hop++) {
            Guard ($uri.Scheme -ceq 'https' -and $uri.Port -eq 443 -and !$uri.UserInfo -and !$uri.Fragment -and $Hosts -ccontains $uri.DnsSafeHost.ToLowerInvariant()) 'Unapproved download redirect.'
            $request = [Net.HttpWebRequest]::Create($uri)
            $request.AllowAutoRedirect = $false
            $request.Method = 'GET'
            $request.Timeout = 60000
            $request.ReadWriteTimeout = 60000
            $request.UserAgent = 'SecureHeadway-AWX-007-R01'
            $request.AutomaticDecompression = [Net.DecompressionMethods]::None
            $response = [Net.HttpWebResponse]$request.GetResponse()
            $code = [int]$response.StatusCode
            if ($code -in @(301,302,303,307,308)) {
                $location = $response.Headers['Location']
                Guard ($hop -lt 5 -and $location) 'Missing or excessive redirects.'
                $next = [Uri]::new($uri,$location)
                $response.Dispose(); $response = $null
                $uri = $next
                continue
            }
            Guard ($code -eq 200 -and $response.ContentType -notmatch 'text/html|application/xhtml') 'Unexpected HTTP response.'
            Guard ($response.ContentLength -eq -1 -or ($response.ContentLength -gt 0 -and $response.ContentLength -le $Limit)) 'Invalid HTTP content length.'
            $null = LocalPath $Destination
            $inputStream = $response.GetResponseStream()
            $outStream = [IO.File]::Open($Destination,'CreateNew','Write','None')
            try {
                $buffer = New-Object byte[] 65536
                $total = [long]0
                while (($count = $inputStream.Read($buffer,0,$buffer.Length)) -gt 0) {
                    $total += $count
                    Guard ($total -le $Limit -and $timer.Elapsed.TotalMinutes -le 10) 'Download size/time limit exceeded.'
                    $outStream.Write($buffer,0,$count)
                }
                Guard ($total -gt 0 -and ($response.ContentLength -eq -1 -or $response.ContentLength -eq $total)) 'Empty or truncated download.'
                $outStream.Flush($true)
            } finally { $outStream.Dispose(); $inputStream.Dispose() }
            return
        }
        throw 'Redirect limit exceeded.'
    } finally { if ($response) { $response.Dispose() } }
}


function VerifySource {
    foreach ($entry in $SourceManifest) {
        $p = LocalPath (Join-Path $sourceDir ($entry.path.Replace('/','\')))
        Guard ((Get-Item -LiteralPath $p).Length -eq $entry.bytes -and (Digest $p) -ieq $entry.sha256) "Source file mismatch: $($entry.path)"
    }
    Guard (@(Get-ChildItem -LiteralPath $sourceDir -Recurse -Force -File).Count -eq @($SourceManifest).Count) 'Unexpected source files.'
}
function AcquireAndStage {
    Guard (!(Test-Path -LiteralPath $artifactDir)) 'Artifact directory already exists; review.'
    New-Item -ItemType Directory -Path $sourceDir -Force | Out-Null
    foreach ($entry in $SourceManifest) {
        $p = LocalPath (Join-Path $sourceDir ($entry.path.Replace('/','\')))
        New-Item -ItemType Directory -Path (Split-Path $p -Parent) -Force | Out-Null
        DownloadBounded "https://raw.githubusercontent.com/ansible/awx-operator/$SourceCommit/$($entry.path)" $p ([long]$entry.bytes) @('raw.githubusercontent.com')
    }
    VerifySource
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $bundle = Join-Path $artifactDir 'bundle.zip'
    [IO.Compression.ZipFile]::CreateFromDirectory($sourceDir,$bundle)
    $id = [guid]::NewGuid().ToString('N')
    $target = ResolveTarget
    $dest = "/tmp/secureheadway-awx007-$id"
    NativeConsole $ssh (@($sshArgs) + @('-T',$target,"umask 077; mkdir -- $dest")) ''
    $scp = (Get-Command scp.exe -CommandType Application).Source
    NativeConsole $scp (@($sshArgs) + @('bundle.zip',"${target}:$dest/")) $artifactDir
    VerifySource
    Write-Host 'Verified 20 source files and SSH upload: PASS'
    $id
}
function Guest([string]$operation) {
    # Send the verified guest body inside an authenticated SSH command. The root
    # wrapper rechecks exact bytes before invoking it. Base64 avoids PS 5.1 native
    # quoting issues; it is transport encoding, not encryption.
    $target = ResolveTarget
    Guard ((Digest $cp) -eq $cfgHash -and (Digest $storageEvidencePath) -eq $storageHash -and (Digest $prereqPath) -eq $prereqHash -and (Digest $k3sPath) -eq $k3sHash) 'Configuration or storage evidence changed before guest execution.'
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
    $resume = if ($recoverDeploy -and $operation -eq 'deploy') { 'recover-deploy' } else { 'normal' }
    $remote = "echo $wrapper | base64 -d | sudo -- bash -s -- $payload $($GuestDigest.ToLowerInvariant()) $operation $vmid $cfgHash $token $attempt $($c.Ubuntu.Hostname) $osBytes $dbBytes $slot $storageToken $machineId $rootUuid $partUuid $fsUuid $prereqToken $($target.Split('@')[1]) $upload $($k3s.RunToken) $($k3s.Guest.attempt) $previousAttempt $resume"
    Guard ($remote.Length -lt 28500) 'Guest command exceeds safe Windows command-line size.'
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
        $output = @(& $ssh @sshArgs '-T' $target "cat -- /var/lib/secureheadway-awx-007/$vmid/evidence.json")
        $readExit = $LASTEXITCODE
    } finally { $ErrorActionPreference = $old }
    Guard ($readExit -eq 0) 'Guest evidence retrieval failed; do not repeat a mutation.'
    $result = ($output -join "`n") | ConvertFrom-Json
    Guard ($result.status -eq 'PASS' -and $result.stage -eq $operation -and $result.attempt -eq $attempt -and $result.token -eq $token -and $result.vmid -eq $vmid -and $result.config -eq $cfgHash -and [long]$result.db_bytes -eq $dbBytes -and [long]$result.os_bytes -eq $osBytes -and $result.storage_token -ceq $storageToken -and $result.machine -ceq $machineId -and $result.root_uuid -ceq $rootUuid -and $result.partuuid -ceq $partUuid -and $result.fs_uuid -ceq $fsUuid -and $result.prereq_token -ceq $prereqToken -and $result.version -ceq $Version -and [int]$result.pv_gib -eq 80) 'Guest evidence does not match this operation.'
    Guard ($result.ip -ceq $target.Split('@')[1] -and $result.k3s_token -ceq $k3s.RunToken -and $result.k3s_attempt -ceq $k3s.Guest.attempt -and $result.node_uid -ceq $k3s.Guest.node_uid -and $result.pv_uid -ceq $k3s.Guest.pv_uid -and $result.operator_version -ceq $OperatorVersion -and $result.source_commit -ceq $SourceCommit) 'Guest evidence does not match approved operator/K3s evidence.'
    if ($resume -eq 'recover-deploy') { Guard ($result.recovered_deploy_attempt -cmatch '^[a-f0-9]{32}$' -and $result.prior_pending_sha256 -cmatch '^[a-f0-9]{64}$') 'Missing recovery evidence.' }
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
function MarkMutation {
    $pending = Join-Path $vd 'AWX-007-Pending.json'
    Guard (!(Test-Path -LiteralPath $pending)) 'A previous mutation needs review.'
    $record = [ordered]@{Revision='R06'; Status='IN_PROGRESS'; Step=$step; RunToken=$token; VMId=$vmid; TimestampUtc=[DateTime]::UtcNow.ToString('o')}
    $record | ConvertTo-Json | Set-Content -LiteralPath $pending -Encoding UTF8
}
function SaveEvidence($guestResult) {
    $path = Join-Path $vd ('AWX-007-Step-{0:D2}.json' -f $step)
    $tmp = Join-Path $vd ('.awx007-' + [guid]::NewGuid().ToString('N') + '.tmp')
    $entry = [ordered]@{
        Revision='R06'; Status='PASS'; Step=$step; Activity=$stageName
        VMName=$name; VMId=$vmid; ConfigurationSHA256=$cfgHash; RunToken=$token
        OSDiskPath=$osPath; DatabaseDiskPath=$dbPath; DatabaseCapacityGiB=$dbBytes/1GB
        DatabaseVhdIdentifier=$attachedId; ControllerNumber=0; ControllerLocation=$slot
        StorageEvidenceSHA256=$storageHash; StorageRunToken=$storageToken
        PrerequisiteEvidenceSHA256=$prereqHash; PrerequisiteRunToken=$prereqToken
        K3sEvidenceSHA256=$k3sHash; K3sRunToken=$k3s.RunToken; Version=$Version; PVCapacityGiB=80
        OperatorVersion=$OperatorVersion; SourceCommit=$SourceCommit
        RecoveredPendingDeploy=$recoverDeploy; PriorPendingSHA256=$pendingHash
        Guest=$guestResult; TimestampUtc=[DateTime]::UtcNow.ToString('o')
    }
    try {
        $entry | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $tmp -Encoding UTF8
        # Never overwrite a completed step.
        [IO.File]::Move($tmp,$path)
        Write-Host "Evidence: $path"
    } finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force } }
}

Write-Host '=== BEGIN AWX-007 R06 ==='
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
    $lock = [IO.File]::Open((LocalPath (Join-Path $vd '.awx007.lock')),'OpenOrCreate','ReadWrite','None')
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
    $token = [guid]::NewGuid().ToString('N')
    $done = 0
    $operations = @('','baseline','registry','artifacts','namespace','deploy','ready','verify')
    foreach ($i in 1..7) {
        $evidence = Join-Path $vd ('AWX-007-Step-{0:D2}.json' -f $i)
        if (!(Test-Path -LiteralPath $evidence)) { continue }
        Guard ($i -eq ($done + 1)) 'Non-contiguous AWX-007 evidence; stop and review.'
        $prior = ReadJson $evidence
        Guard ($prior.Status -eq 'PASS' -and $prior.Revision -ceq 'R06' -and $prior.Step -eq $i -and $prior.VMId -eq $vmid -and $prior.ConfigurationSHA256 -eq $cfgHash -and $prior.StorageEvidenceSHA256 -eq $storageHash -and $prior.PrerequisiteEvidenceSHA256 -eq $prereqHash -and $prior.K3sEvidenceSHA256 -eq $k3sHash -and $prior.DatabaseVhdIdentifier -eq $attachedId -and $prior.OperatorVersion -ceq $OperatorVersion -and $prior.SourceCommit -ceq $SourceCommit -and $prior.RunToken -cmatch '^[a-f0-9]{32}$') 'Prior AWX-007 evidence mismatch.'
        if ($i -eq 1) { $token = $prior.RunToken }
        Guard ($prior.RunToken -ceq $token -and $prior.Guest.status -eq 'PASS' -and $prior.Guest.stage -eq $operations[$i] -and $prior.Guest.attempt -cmatch '^[a-f0-9]{32}$' -and $prior.Guest.token -ceq $token -and $prior.Guest.vmid -eq $vmid -and $prior.Guest.config -eq $cfgHash -and $prior.Guest.k3s_token -ceq $k3s.RunToken -and $prior.Guest.k3s_attempt -ceq $k3s.Guest.attempt -and $prior.Guest.node_uid -ceq $k3s.Guest.node_uid -and $prior.Guest.pv_uid -ceq $k3s.Guest.pv_uid) 'Prior guest evidence mismatch.'
        $previousAttempt = $prior.Guest.attempt
        $done = $i
    }
    $step = $done + 1
    $pending = LocalPath (Join-Path $vd 'AWX-007-Pending.json')
    if (Test-Path -LiteralPath $pending) {
        $pendingHash = Digest $pending
        $pendingRecord = ReadJson $pending
        Guard ($done -eq 4 -and $step -eq 5 -and $pendingRecord.Revision -ceq 'R06' -and $pendingRecord.Status -eq 'IN_PROGRESS' -and $pendingRecord.Step -eq 5 -and $pendingRecord.RunToken -ceq $token -and $pendingRecord.VMId -eq $vmid) 'Prior mutation is not a matching pending Step 5; stop and review.'
        $recoverDeploy = $true
        Write-Host 'Matching pending Step 5 found; only verification of existing deployment is permitted.'
    }
    if ($done -eq 7) { Write-Host 'AWX-007 already completed; prior evidence, not fresh verification.'; $status='ALREADY_COMPLETE'; return }
    $artifactDir = LocalPath (Join-Path $root ("AWX-Operator-R01-" + $token))
    $sourceDir = Join-Path $artifactDir 'source'
    if ($done -ge 3) { VerifySource }
    $stageName = @('','Verify Kubernetes prerequisites','Verify approved operator release','Acquire and verify installation artifacts','Create AWX namespace','Deploy AWX Operator','Verify operator readiness','Restart and verify')[$step]
    Write-Host "AWX-007.$step - $stageName"
    Write-Host "Target: $name | AWX Operator: $OperatorVersion | K3s: $Version | PV: 80 GiB"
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
            Approve 'Verify pinned public Quay image manifests and platform; approved upstream TLS and digest trust, no image signature attestation'
            HostChecks
            $guestResult = Guest 'registry'
        }
        3 {
            Approve 'Acquire the 20 exact source files, upload verified bundle, and render locally without changing Kubernetes resources'
            HostChecks; MarkMutation
            $upload = AcquireAndStage
            HostChecks
            $guestResult = Guest 'artifacts'
        }
        4 {
            Approve 'Create only the reviewed AWX namespace'
            HostChecks; MarkMutation
            $guestResult = Guest 'namespace'
        }
        5 {
            if ($recoverDeploy) {
                Approve 'Resume pending Step 5: verify existing operator without redeploying or restarting, and archive pending markers'
                HostChecks
                Guard ((Digest $pending) -ceq $pendingHash) 'Pending marker changed.'
            } else {
                Approve 'Create the 15 reviewed operator resources with normal pinned image pulls; no AWX instance or PostgreSQL deployment'
                HostChecks; MarkMutation
            }
            $guestResult = Guest 'deploy'
        }
        6 { HostChecks; $guestResult = Guest 'ready' }
        7 {
            Approve "Gracefully shut down and restart $name to verify AWX Operator, K3s and persistent storage"
            HostChecks; MarkMutation
            $before = Guest 'pre-restart'
            $previousAttempt = $before.attempt
            HostChecks; GracefulOff; HostChecks; StartTarget
            Read-Host 'Wait until Ubuntu has booted, then press Enter (do not manually start K3s or mount storage)' | Out-Null
            HostChecks
            $guestResult = Guest 'verify'
            Guard ($guestResult.pre_restart_boot -eq $before.boot -and $guestResult.restart_boot -ne $before.boot) 'New boot not independently verified.'
        }
    }
    HostChecks
    SaveEvidence $guestResult
    if ($step -in @(3,4,5,7)) {
        $pendingRecord = ReadJson $pending
        Guard ($pendingRecord.Step -eq $step -and $pendingRecord.RunToken -ceq $token -and $pendingRecord.VMId -eq $vmid) 'Mutation marker differs; review.'
        if ($recoverDeploy) {
            Guard ((Digest $pending) -ceq $pendingHash) 'Pending marker changed during recovery.'
            $archive = LocalPath (Join-Path $vd 'AWX-007-Step-05-PriorPending.json')
            if (!(Test-Path -LiteralPath $archive)) { [IO.File]::Copy($pending,$archive,$false) }
            Guard ((Digest $archive) -ceq $pendingHash) 'Archived pending marker mismatch.'
        }
        Remove-Item -LiteralPath $pending -Force
    }
    $status = 'PASS'
    if ($step -eq 7) { Write-Host 'AWX-007 operator verified. Ready for AWX-008 design review.' }
    else { Write-Host "Run the same launcher again for AWX-007.$($step+1)." }
} catch {
    Write-Host "AWX-007 stopped: $($_.Exception.Message)"
    throw
} finally {
    if ($lock) { $lock.Dispose() }
    Write-Host "=== END AWX-007 R06 | Step $step | $status ==="
}
