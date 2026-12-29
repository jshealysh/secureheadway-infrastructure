#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Complete one approved K3s installation step per invocation.
.DESCRIPTION
  R06: exact AWX-003V R08 result IDs and coordinated A.8.1 evidence lineage; use archived guides for older revisions.
 R02 consumes completed AWX-004 and AWX-005 evidence and approved upstream pins.
 Run on the Hyper-V host under the installation Windows account. Uses verified
 installation artifacts and VM-scoped SSH trust; no guessed disk or credentials.
 No disk creation, formatting, forced power off, firewall change or rollback.
 R02 supports guarded recovery of a pending Step 5 on an already-running service.
 Guest script is supplied by the pinned runbook launcher.
#>
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$GuestScriptPath,[string]$ConfigurationPath)
$ErrorActionPreference = 'Stop'
$GuestDigest = '62DB7FABAE55A393D133DBF4EA6A3F6FEFF587170A484EC895EA31AE51E29057'
$Version = 'v1.37.4+k3s1'
$InstallCommit = '7543011913203918f19d4049d8cc58ab42d67605'
$InstallHash = 'ED01F89FD977BF20AC1516BBEBF8370BF3DDBAA55DAC8ABA610956A4C78CC00B'
$BinaryHash = 'AD6B0A993104A25431E33689048DAA021C446E0DBE084DA22AB3EFE4CEA65107'
$InstallUrl = "https://raw.githubusercontent.com/k3s-io/k3s/$InstallCommit/install.sh"
$ReleaseBase = 'https://github.com/k3s-io/k3s/releases/download/v1.37.4%2Bk3s1/'
$BinaryUrl = $ReleaseBase + 'k3s'
$ChecksumUrl = $ReleaseBase + 'sha256sum-amd64.txt'
$ApprovedChecksumHash = '774716F5E703A8DBD7EE777A3D5E1E18771CF9A9AE1380B7903B3A6820254E8F'
$ArchiveName = 'k3s-airgap-images-amd64.tar.zst'
$ArchiveUrl = $ReleaseBase + $ArchiveName
$ArchiveHash = '9BD1081C012605C23ABAB108706F6B6E6A21901018C7525AE189893DBFE7DC08'
$ArchiveBytes = [long]194569495
$BinaryBytes = [long]81477794
$TransferBytes = $ArchiveBytes + $BinaryBytes + 38620 + 359
$manifestHash = ''
$checksumHash = 'none'
$upload = 'none'
$lock = $null
$step = 0
$stageName = 'initialization'
$status = 'FAIL'
$recoverStart = $false
$pendingHash = ''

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
    Guard ((Digest $cp) -eq $cfgHash -and (Digest $storageEvidencePath) -eq $storageHash -and (Digest $prereqPath) -eq $prereqHash) 'Installation configuration or AWX-004/005 evidence changed.'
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
function DownloadBounded([string]$Url,[string]$Destination,[long]$Limit,[string[]]$Hosts,[int]$Minutes=10) {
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
            $request.UserAgent = 'SecureHeadway-AWX-006-R02'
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
                    Guard ($total -le $Limit -and $timer.Elapsed.TotalMinutes -le $Minutes) 'Download size/time limit exceeded.'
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

function CheckChecksum([string]$Path) {
    Guard ((Get-Item -LiteralPath $Path).Length -eq 359 -and (Digest $Path) -ceq $ApprovedChecksumHash) 'Checksum artifact size/digest differs from approved release.'
    $records = @(Get-Content -LiteralPath $Path | Where-Object { $_.Trim() })
    Guard ($records.Count -gt 0 -and @($records | Where-Object { $_ -cnotmatch '^[0-9a-fA-F]{64}[ \t]+\*?[A-Za-z0-9_.-]+$' }).Count -eq 0) 'Malformed checksum asset.'
    $lines = @($records | Where-Object { $_ -cmatch '(?:^|[ \t])\*?k3s$' })
    Guard ($lines.Count -eq 1 -and $lines[0] -cmatch '^[0-9a-fA-F]{64}[ 	]+\*?k3s$') 'Missing, duplicate or malformed amd64 binary checksum.'
    Guard (($lines[0] -split '\s+')[0] -ieq $BinaryHash) 'Checksum record differs from the approved release asset digest.'
    $imageLines = @($records | Where-Object { $_ -cmatch ('(?:^|[ \t])\*?' + [regex]::Escape($ArchiveName) + '$') })
    Guard ($imageLines.Count -eq 1 -and ($imageLines[0] -split '\s+')[0] -ieq $ArchiveHash) 'Missing, duplicate or mismatched system-image archive record.'
}
function CheckElf([string]$Path) {
    $f = [IO.File]::OpenRead($Path)
    try {
        $head = New-Object byte[] 64
        Guard ($f.Read($head,0,64) -eq 64 -and $head[0] -eq 127 -and $head[1] -eq 69 -and $head[2] -eq 76 -and $head[3] -eq 70 -and $head[4] -eq 2 -and $head[5] -eq 1 -and $head[18] -eq 62 -and $head[19] -eq 0) 'Expected Linux amd64 ELF binary.'
    } finally { $f.Dispose() }
}
function VerifyArtifactBytes {
    Guard ((Digest (Join-Path $artifactDir 'install.sh')) -ceq $InstallHash -and (Digest (Join-Path $artifactDir 'k3s')) -ceq $BinaryHash) 'Approved artifact hash mismatch.'
    CheckChecksum (Join-Path $artifactDir 'sha256sum-amd64.txt')
    Guard ((Get-Item -LiteralPath (Join-Path $artifactDir 'k3s')).Length -eq $BinaryBytes) 'Binary size differs.'
    Guard ((Get-Item -LiteralPath (Join-Path $artifactDir $ArchiveName)).Length -eq $ArchiveBytes -and (Digest (Join-Path $artifactDir $ArchiveName)) -ceq $ArchiveHash) 'System image archive size/digest differs.'
    CheckElf (Join-Path $artifactDir 'k3s')
    Guard ((Get-Item -LiteralPath (Join-Path $artifactDir 'install.sh')).Length -eq 38620) 'Installer byte count mismatch.'
}
function VerifyArtifacts([string]$ExpectedManifest) {
    $manifestFile = Join-Path $artifactDir 'Manifest.json'
    $observed = Digest $manifestFile
    Guard ($ExpectedManifest -and $observed -ceq $ExpectedManifest) 'Artifact manifest hash mismatch.'
    $m = ReadJson $manifestFile
    Guard ($m.Status -eq 'PASS' -and $m.Revision -eq 'R02' -and $m.Version -ceq $Version -and $m.Architecture -ceq 'amd64' -and $m.InstallCommit -ceq $InstallCommit -and $m.RunToken -ceq $token -and $m.VMId -eq $vmid -and $m.ConfigurationSHA256 -eq $cfgHash -and $m.PrerequisiteEvidenceSHA256 -eq $prereqHash -and $m.InstallUrl -ceq $InstallUrl -and $m.BinaryUrl -ceq $BinaryUrl -and $m.ChecksumUrl -ceq $ChecksumUrl -and $m.InstallerSHA256 -ceq $InstallHash -and $m.BinarySHA256 -ceq $BinaryHash -and $m.TrustApproved -eq $true) 'Artifact manifest does not match approved installation.'
    Guard ($m.ArchiveName -ceq $ArchiveName -and $m.ArchiveUrl -ceq $ArchiveUrl -and $m.ArchiveSHA256 -ceq $ArchiveHash -and [long]$m.ArchiveBytes -eq $ArchiveBytes -and $m.ChecksumSHA256 -ceq $ApprovedChecksumHash) 'System image artifact manifest differs.'
    VerifyArtifactBytes
    Guard ($m.ChecksumSHA256 -ceq (Digest (Join-Path $artifactDir 'sha256sum-amd64.txt')) -and [long]$m.BinaryBytes -eq (Get-Item -LiteralPath (Join-Path $artifactDir 'k3s')).Length -and [long]$m.InstallerBytes -eq 38620 -and [long]$m.ChecksumBytes -eq (Get-Item -LiteralPath (Join-Path $artifactDir 'sha256sum-amd64.txt')).Length) 'Artifact manifest size/checksum mismatch.'
    $m.ChecksumSHA256.ToLowerInvariant()
}
function AcquireArtifacts {
    Guard (!(Test-Path -LiteralPath $artifactDir)) 'Artifact directory already exists; review partial acquisition instead of overwriting.'
    $null = LocalPath $artifactDir
    # Space for the exact acquisition only; existing VM sizing and reserve rules remain unchanged.
    $driveRoot = [IO.Path]::GetPathRoot($artifactDir)
    $driveInfo = [IO.DriveInfo]::new($driveRoot)
    Guard ($driveInfo.AvailableFreeSpace -ge $TransferBytes) 'Insufficient host free space for pinned K3s artifacts.'
    New-Item -ItemType Directory -Path $artifactDir | Out-Null
    $releaseHosts = @('github.com','release-assets.githubusercontent.com','objects.githubusercontent.com','github-releases.githubusercontent.com')
    $oldTls = [Net.ServicePointManager]::SecurityProtocol
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Write-Host "Acquiring approved $Version installer, binary, checksum and system-image archive..."
        DownloadBounded $InstallUrl (Join-Path $artifactDir 'install.sh') 1MB @('raw.githubusercontent.com')
        DownloadBounded $ChecksumUrl (Join-Path $artifactDir 'sha256sum-amd64.txt') 1MB $releaseHosts
        CheckChecksum (Join-Path $artifactDir 'sha256sum-amd64.txt')
        DownloadBounded $BinaryUrl (Join-Path $artifactDir 'k3s') $BinaryBytes $releaseHosts
        DownloadBounded $ArchiveUrl (Join-Path $artifactDir $ArchiveName) $ArchiveBytes $releaseHosts 45
    } finally { [Net.ServicePointManager]::SecurityProtocol = $oldTls }
    VerifyArtifactBytes
    $m = [ordered]@{
        Revision='R02'; Status='PASS'; Version=$Version; Architecture='amd64'; InstallCommit=$InstallCommit
        VMId=$vmid; ConfigurationSHA256=$cfgHash; RunToken=$token; PrerequisiteEvidenceSHA256=$prereqHash
        InstallUrl=$InstallUrl; BinaryUrl=$BinaryUrl; ChecksumUrl=$ChecksumUrl
        ArchiveName=$ArchiveName; ArchiveUrl=$ArchiveUrl; ArchiveSHA256=$ArchiveHash; ArchiveBytes=$ArchiveBytes
        InstallerSHA256=$InstallHash; BinarySHA256=$BinaryHash; ChecksumSHA256=(Digest (Join-Path $artifactDir 'sha256sum-amd64.txt'))
        InstallerBytes=(Get-Item -LiteralPath (Join-Path $artifactDir 'install.sh')).Length
        BinaryBytes=(Get-Item -LiteralPath (Join-Path $artifactDir 'k3s')).Length
        ChecksumBytes=(Get-Item -LiteralPath (Join-Path $artifactDir 'sha256sum-amd64.txt')).Length
        TrustApproved=$true; TrustBasis='Official upstream HTTPS/release metadata; signature/attestation not verified; exact operator compatibility pending'
        PowerShellVersion=$PSVersionTable.PSVersion.ToString(); TimestampUtc=[DateTime]::UtcNow.ToString('o')
    }
    $file = Join-Path $artifactDir 'Manifest.json'
    Guard (!(Test-Path -LiteralPath $file)) 'Artifact manifest already exists.'
    $m | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $file -Encoding UTF8
    $hash = Digest $file
    $null = VerifyArtifacts $hash
    Write-Host "Artifact manifest and independent byte verification: PASS | $file"
    $hash
}
function StageArtifacts {
    $null = VerifyArtifacts $manifestHash
    $id = [guid]::NewGuid().ToString('N')
    $target = ResolveTarget
    $dest = "/tmp/secureheadway-awx006-$id"
    # Check the actual upload filesystem before transferring the larger archive.
    $spaceCheck = 'import shutil,sys; sys.exit(0 if shutil.disk_usage("/tmp").free >= ' + $TransferBytes + ' else 1)'
    NativeConsole $ssh (@($sshArgs) + @('-T',$target,("python3 -c '" + $spaceCheck + "' && umask 077 && mkdir -- $dest"))) ''
    $scp = (Get-Command scp.exe -CommandType Application).Source
    NativeConsole $scp (@($sshArgs) + @('k3s','install.sh','sha256sum-amd64.txt',$ArchiveName,"${target}:$dest/")) $artifactDir
    $null = VerifyArtifacts $manifestHash
    Write-Host 'Verified SSH artifact upload: PASS (guest root will independently rehash staged bytes)'
    $id
}

function Guest([string]$operation) {
    # Send the verified guest body inside an authenticated SSH command. The root
    # wrapper rechecks exact bytes before invoking it. Base64 avoids PS 5.1 native
    # quoting issues; it is transport encoding, not encryption.
    $target = ResolveTarget
    Guard ((Digest $cp) -eq $cfgHash -and (Digest $storageEvidencePath) -eq $storageHash -and (Digest $prereqPath) -eq $prereqHash) 'Configuration or storage evidence changed before guest execution.'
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
    $resume = if ($recoverStart -and $operation -eq 'start') { 'recover-start' } else { 'normal' }
    $remote = "echo $wrapper | base64 -d | sudo -- bash -s -- $payload $($GuestDigest.ToLowerInvariant()) $operation $vmid $cfgHash $token $attempt $($c.Ubuntu.Hostname) $osBytes $dbBytes $slot $storageToken $machineId $rootUuid $partUuid $fsUuid $prereqToken $($target.Split('@')[1]) $upload $checksumHash $resume"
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
        $output = @(& $ssh @sshArgs '-T' $target "cat -- /var/lib/secureheadway-awx-006/$vmid/evidence.json")
        $readExit = $LASTEXITCODE
    } finally { $ErrorActionPreference = $old }
    Guard ($readExit -eq 0) 'Guest evidence retrieval failed; do not repeat a mutation.'
    $result = ($output -join "`n") | ConvertFrom-Json
    Guard ($result.status -eq 'PASS' -and $result.stage -eq $operation -and $result.attempt -eq $attempt -and $result.token -eq $token -and $result.vmid -eq $vmid -and $result.config -eq $cfgHash -and [long]$result.db_bytes -eq $dbBytes -and [long]$result.os_bytes -eq $osBytes -and $result.storage_token -ceq $storageToken -and $result.machine -ceq $machineId -and $result.root_uuid -ceq $rootUuid -and $result.partuuid -ceq $partUuid -and $result.fs_uuid -ceq $fsUuid -and $result.prereq_token -ceq $prereqToken -and $result.version -ceq $Version -and [int]$result.pv_gib -eq 80) 'Guest evidence does not match this operation.'
    Guard ($result.ip -ceq $target.Split('@')[1] -and ($operation -eq 'baseline' -or $result.checksum_sha256 -ceq $checksumHash)) 'Guest IP or artifact checksum evidence mismatch.'
    if ($operation -ne 'baseline') {
        Guard ($result.archive_sha256 -ceq $ArchiveHash.ToLowerInvariant() -and $result.image_identity_sha256 -cmatch '^[a-f0-9]{64}$') 'Missing verified system-image archive identity.'
    }
    if ($operation -in @('start','storage','pre-restart','verify')) {
        Guard ($result.system_images_verified -eq $true) 'Missing pinned system-image runtime verification.'
        Guard ($result.runtime_asset_sha256 -cmatch '^[a-f0-9]{64}$' -and $result.runtime_sha256 -cmatch '^[a-f0-9]{64}$') 'Missing embedded runtime proof.'
    }
    if ($resume -eq 'recover-start') { Guard ($result.recovered_start_attempt -cmatch '^[a-f0-9]{32}$') 'Missing recovery attempt evidence.' }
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
    $pending = Join-Path $vd 'AWX-006-Pending.json'
    Guard (!(Test-Path -LiteralPath $pending)) 'A previous mutation needs review.'
    $record = [ordered]@{Revision='R06'; Status='IN_PROGRESS'; Step=$step; RunToken=$token; VMId=$vmid; TimestampUtc=[DateTime]::UtcNow.ToString('o')}
    $record | ConvertTo-Json | Set-Content -LiteralPath $pending -Encoding UTF8
}
function SaveEvidence($guestResult) {
    $path = Join-Path $vd ('AWX-006-Step-{0:D2}.json' -f $step)
    $tmp = Join-Path $vd ('.awx006-' + [guid]::NewGuid().ToString('N') + '.tmp')
    $entry = [ordered]@{
        Revision='R06'; Status='PASS'; Step=$step; Activity=$stageName
        VMName=$name; VMId=$vmid; ConfigurationSHA256=$cfgHash; RunToken=$token
        OSDiskPath=$osPath; DatabaseDiskPath=$dbPath; DatabaseCapacityGiB=$dbBytes/1GB
        DatabaseVhdIdentifier=$attachedId; ControllerNumber=0; ControllerLocation=$slot
        StorageEvidenceSHA256=$storageHash; StorageRunToken=$storageToken
        PrerequisiteEvidenceSHA256=$prereqHash; PrerequisiteRunToken=$prereqToken
        ArtifactManifestSHA256=$manifestHash; Version=$Version; PVCapacityGiB=80
        RecoveredPendingStart=$recoverStart; PriorPendingSHA256=$pendingHash
        Guest=$guestResult; TimestampUtc=[DateTime]::UtcNow.ToString('o')
    }
    try {
        $entry | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $tmp -Encoding UTF8
        # Never overwrite a completed step.
        [IO.File]::Move($tmp,$path)
        Write-Host "Evidence: $path"
    } finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force } }
}

Write-Host '=== BEGIN AWX-006 R06 ==='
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
    $lock = [IO.File]::Open((LocalPath (Join-Path $vd '.awx006.lock')),'OpenOrCreate','ReadWrite','None')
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
    $token = [guid]::NewGuid().ToString('N')
    $done = 0
    $imageIdentity = ''
    $operations = @('','baseline','','install','dependency','start','storage','verify')
    foreach ($i in 1..7) {
        $evidence = Join-Path $vd ('AWX-006-Step-{0:D2}.json' -f $i)
        if (!(Test-Path -LiteralPath $evidence)) { continue }
        Guard ($i -eq ($done + 1)) 'Non-contiguous K3s evidence; stop and review.'
        $prior = ReadJson $evidence
        Guard ($prior.Status -eq 'PASS' -and $prior.Revision -ceq 'R06' -and $prior.Step -eq $i -and $prior.VMId -eq $vmid -and $prior.ConfigurationSHA256 -eq $cfgHash -and $prior.StorageEvidenceSHA256 -eq $storageHash -and $prior.PrerequisiteEvidenceSHA256 -eq $prereqHash -and $prior.PrerequisiteRunToken -ceq $prereqToken -and $prior.DatabaseVhdIdentifier -eq $attachedId -and $prior.Version -ceq $Version -and $prior.PVCapacityGiB -eq 80) 'Prior K3s evidence does not match this installation.'
        if ($i -eq 1) { $token = [string]$prior.RunToken }
        Guard ($token -cmatch '^[0-9a-f]{32}$' -and $prior.RunToken -ceq $token) 'Prior run identity mismatch.'
        if ($i -eq 2) { $manifestHash = [string]$prior.ArtifactManifestSHA256; Guard ($manifestHash -cmatch '^[0-9A-F]{64}$') 'Missing artifact manifest hash.' }
        if ($i -gt 2) { Guard ($prior.ArtifactManifestSHA256 -ceq $manifestHash) 'Prior artifact manifest differs.' }
        if ($i -ne 2) {
            Guard ($prior.Guest.status -eq 'PASS' -and $prior.Guest.stage -eq $operations[$i] -and $prior.Guest.token -ceq $token -and $prior.Guest.vmid -eq $vmid -and $prior.Guest.config -eq $cfgHash -and $prior.Guest.storage_token -ceq $storageToken -and $prior.Guest.prereq_token -ceq $prereqToken -and $prior.Guest.machine -ceq $machineId -and $prior.Guest.fs_uuid -ceq $fsUuid) 'Prior guest evidence mismatch.'
        }
   	  if ($i -ge 3) {
            Guard ($prior.Guest.archive_sha256 -ceq $ArchiveHash.ToLowerInvariant() -and $prior.Guest.checksum_sha256 -ceq $ApprovedChecksumHash.ToLowerInvariant() -and $prior.Guest.image_identity_sha256 -cmatch '^[a-f0-9]{64}$') 'Prior system image evidence missing.'
            if ($i -eq 3) { $imageIdentity = $prior.Guest.image_identity_sha256 }
            Guard ($prior.Guest.image_identity_sha256 -ceq $imageIdentity) 'Prior system image identities changed.'
            if ($i -ge 5) { Guard ($prior.Guest.system_images_verified -eq $true) 'Prior system image runtime evidence missing.' }
        }
        $done = $i
    }
    $step = $done + 1
    $pending = LocalPath (Join-Path $vd 'AWX-006-Pending.json')
    if (Test-Path -LiteralPath $pending) {
        $pendingHash = Digest $pending
        $pendingRecord = ReadJson $pending
        Guard ($done -eq 4 -and $step -eq 5 -and $pendingRecord.Revision -ceq 'R06' -and $pendingRecord.Status -eq 'IN_PROGRESS' -and $pendingRecord.Step -eq 5 -and $pendingRecord.RunToken -ceq $token -and $pendingRecord.VMId -eq $vmid) 'Prior mutation is not a matching pending Step 5; stop and review.'
        $recoverStart = $true
        Write-Host 'Matching pending Step 5 found; only already-running service verification is permitted.'
    }
    if ($done -eq 7) { Write-Host 'AWX-006 already completed; prior evidence, not fresh verification.'; $status='ALREADY_COMPLETE'; return }
    $artifactDir = LocalPath (Join-Path $root ("K3s-R02-" + $token))
    if ($done -ge 2) { $checksumHash = VerifyArtifacts $manifestHash }
    $stageName = @('','Verify prerequisites','Acquire and verify K3s software','Install K3s without starting','Configure storage startup dependency','Start K3s and verify readiness','Configure PostgreSQL local storage','Restart and verify')[$step]
    Write-Host "AWX-006.$step - $stageName"
    Write-Host "Target: $name | K3s: $Version | Database disk: $($dbBytes/1GB) GiB | PV: 80 GiB"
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
            Approve "Acquire exact $Version Linux amd64 software; trust official upstream HTTPS/release metadata (no binary signature verified)"
            HostChecks
            $manifestHash = AcquireArtifacts
            $checksumHash = VerifyArtifacts $manifestHash
        }
        3 {
            Approve 'Upload verified artifacts and install K3s without enabling or starting the service'
            HostChecks
            MarkMutation
            $upload = StageArtifacts
            HostChecks
            $guestResult = Guest 'install'
        }
        4 {
            Approve 'Configure and verify K3s mount dependency and filesystem identity startup guard'
            HostChecks
            MarkMutation
            $guestResult = Guest 'dependency'
        }
        5 {
            if ($recoverStart) {
                Approve 'Resume pending Step 5: verify the existing running service without restarting or reinstalling K3s, and archive the pending markers'
                HostChecks
                Guard ((Digest $pending) -ceq $pendingHash) 'Pending marker changed.'
            } else {
                Approve 'Enable and start K3s and allow normal Kubernetes image pulls'
                HostChecks
                MarkMutation
            }
            $guestResult = Guest 'start'
        }
        6 {
            Approve 'Create the dedicated PostgreSQL data directory, StorageClass and 80 GiB local PersistentVolume'
            HostChecks
            MarkMutation
            $guestResult = Guest 'storage'
        }
        7 {
            Approve "Gracefully shut down and restart $name to verify K3s and persistent storage"
            HostChecks
            MarkMutation
            $before = Guest 'pre-restart'
            HostChecks
            GracefulOff
            HostChecks
            StartTarget
            Read-Host 'Wait until Ubuntu has booted, then press Enter (do not manually start K3s or mount storage)' | Out-Null
            HostChecks
            $guestResult = Guest 'verify'
            Guard ($guestResult.pre_restart_boot -eq $before.boot -and $guestResult.restart_boot -ne $before.boot) 'New boot not independently verified.'
        }
    }
    HostChecks
    SaveEvidence $guestResult
    if ($step -ge 3) {
        $pending = LocalPath (Join-Path $vd 'AWX-006-Pending.json')
        $pendingRecord = ReadJson $pending
        Guard ($pendingRecord.Step -eq $step -and $pendingRecord.RunToken -ceq $token -and $pendingRecord.VMId -eq $vmid) 'Mutation marker differs; review.'
        if ($recoverStart) {
            Guard ((Digest $pending) -ceq $pendingHash) 'Pending marker changed during recovery.'
            $archive = LocalPath (Join-Path $vd 'AWX-006-Step-05-PriorPending.json')
            if (!(Test-Path -LiteralPath $archive)) { [IO.File]::Copy($pending,$archive,$false) }
            Guard ((Digest $archive) -ceq $pendingHash) 'Archived pending marker mismatch.'
        }
        Remove-Item -LiteralPath $pending -Force
    }
    $status = 'PASS'
    if ($step -eq 7) { Write-Host 'AWX-006 K3s and dedicated PostgreSQL storage verified. Ready for AWX-007.' }
    else { Write-Host "Run the same launcher again for AWX-006.$($step+1)." }
} catch {
    Write-Host "AWX-006 stopped: $($_.Exception.Message)"
    throw
} finally {
    if ($lock) { $lock.Dispose() }
    Write-Host "=== END AWX-006 R06 | Step $step | $status ==="
}
