#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Prepare Ubuntu Autoinstall configuration and a verified NoCloud seed ISO.
.DESCRIPTION
 AWX-002.6 through AWX-002.12. Run on the physical Windows Hyper-V host.
 Reads the accepted installation configuration without modifying it. Does not
 create a VM, VHDX, switch, or install software. Creates missing storage parent
 directories only after configuration confirmation. All generated files are local.
 Password input is interactive; never pass credentials as script arguments.
 A failed or interrupted run must not be treated as installation readiness.
.NOTES
 R05: automatically create missing storage parents after confirmation; runtime pending.
#>
[CmdletBinding()]
param([string]$ConfigurationPath)
# Pre-installation readiness only; actual installer acceptance is AWX-003.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$release = '24.04.5'
$isoName = "ubuntu-$release-live-server-amd64.iso"
# Digest from accepted AWX-002.5 authenticated release evidence. This revision
# deliberately supports only that release; changing releases requires review.
$expectedIso = '97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8'
$phase = 'AWX-002.6'; $status = 'FAIL'; $lock = $null; $stage = $null
$ready = $null; $committing = $false

# Reject reparse points in existing path components; do not follow redirected
# installation directories. Only local, drive-qualified paths are supported.
function Assert-LocalPath([string]$Path) {
    if ($Path -notmatch '^[A-Za-z]:\\' -or $Path.Substring(2).Contains(':')) { throw 'Use a local absolute drive path.' }
    $full = [IO.Path]::GetFullPath($Path)
    $cursor = $full
    while ($cursor) {
        if (Test-Path -LiteralPath $cursor) {
            $item = Get-Item -LiteralPath $cursor -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Reparse points are not supported.' }
        }
        $parent = Split-Path -Path $cursor -Parent
        if ($parent -eq $cursor) { break }; $cursor = $parent
    }
    return $full
}
# Read a value with an optional suggested default. Validation is performed by
# the caller before persistence. Q cancels without writing installation data.
function Ask([string]$Prompt,[string]$Default='') {
    $suffix = if ($Default) { " [$Default]" } else { '' }
    $v = Read-Host "$Prompt$suffix (Q to cancel)"
    if ($v -ceq 'Q') { throw 'Cancelled by customer.' }
    if ([string]::IsNullOrWhiteSpace($v)) { $v = $Default }
    while ([string]::IsNullOrWhiteSpace($v)) { Write-Warning 'A value is required.'; $v=Read-Host "$Prompt (Q to cancel)"; if($v -ceq 'Q'){throw 'Cancelled by customer.'} }
    return $v.Trim()
}
function Ask-Int([string]$Prompt,[int]$Default,[int]$Min,[int]$Max) {
    while($true){$n=0; $v=Ask $Prompt ([string]$Default)
        if([int]::TryParse($v,[ref]$n) -and $n -ge $Min -and $n -le $Max){return $n}
        Write-Warning "Enter a whole number from $Min to $Max."
    }
}
function Ask-Choice([string]$Prompt,[string]$Default,[string[]]$Choices) {
    while($true){$v=Ask $Prompt $Default; if($v -in $Choices){return $v}; Write-Warning ("Choose: "+($Choices -join ', '))}
}
function Read-Json([string]$Path) {
    $null=Assert-LocalPath $Path
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw 'Required JSON file missing.' }
    return (Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json)
}
function Write-Utf8([string]$Path,[string]$Value) {
    [IO.File]::WriteAllText($Path,$Value,(New-Object Text.UTF8Encoding($false)))
}
function Hash([string]$Path) { return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }
function Pass([string]$Message) { Write-Host "${phase}: PASS - $Message" }
# Restrict new sensitive files through inheritance from a private directory.
# Administrators and SYSTEM retain access; this is not encryption.
function Protect-Directory([string]$Path) {
    $acl=New-Object Security.AccessControl.DirectorySecurity
    $acl.SetAccessRuleProtection($true,$false)
    foreach ($sid in @([Security.Principal.WindowsIdentity]::GetCurrent().User.Value,'S-1-5-18','S-1-5-32-544') | Select-Object -Unique) {
        $identity=New-Object Security.Principal.SecurityIdentifier($sid)
        $rule=New-Object Security.AccessControl.FileSystemAccessRule($identity,'FullControl','ContainerInherit,ObjectInherit','None','Allow')
        $acl.AddAccessRule($rule)
    }
    Set-Acl -LiteralPath $Path -AclObject $acl
}
# Strict dotted-decimal IPv4 parser; reject abbreviated and noncanonical forms.
function IPv4([string]$Value) {
    if ($Value -notmatch '^(0|[1-9][0-9]{0,2})(\.(0|[1-9][0-9]{0,2})){3}$') { throw 'Invalid IPv4 address.' }
    $ip=[Net.IPAddress]::Parse($Value)
    if ($ip.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork) { throw 'IPv4 required.' }
    return $ip
}
function IPNumber([string]$Value) {
    $b=(IPv4 $Value).GetAddressBytes(); [array]::Reverse($b); return [uint64][BitConverter]::ToUInt32($b,0)
}
# Generate SHA-512 crypt using the trusted Git-bundled OpenSSL. Redirect stdin
# rather than exposing the password in the command line. Managed strings cannot
# be guaranteed erased; keep their lifetime short and clear unmanaged buffers.
function New-PasswordHash([string]$OpenSSL) {
    # Retry input errors without exposing the password or restarting preparation.
    while($true){
    $a=Read-Host 'Linux account password (Ctrl+C to cancel)' -AsSecureString
    $b=Read-Host 'Confirm Linux account password' -AsSecureString
    $pa=[IntPtr]::Zero; $pb=[IntPtr]::Zero; $plain=$null; $confirm=$null; $proc=$null
    try {
        $pa=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($a)
        $pb=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($b)
        $plain=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($pa)
        $confirm=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($pb)
        if ([string]::IsNullOrEmpty($plain)) { Write-Warning 'Password cannot be empty.'; continue }
        if ($plain -cne $confirm) { Write-Warning 'Passwords do not match. Try again.'; continue }
        # ASCII is retained for this Windows OpenSSL stdin transport; no arbitrary minimum.
        if ($plain -match '[^\x20-\x7E]') { Write-Warning 'Use printable ASCII characters for this hashing transport.'; continue }
        if ($plain.Length -gt 256) { Write-Warning 'Use at most 256 characters to avoid OpenSSL input truncation.'; continue }
        $psi=New-Object Diagnostics.ProcessStartInfo
        $psi.FileName=$OpenSSL; $psi.Arguments='passwd -6 -stdin'; $psi.UseShellExecute=$false
        $psi.RedirectStandardInput=$true; $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true; $psi.CreateNoWindow=$true
        $proc=[Diagnostics.Process]::Start($psi)
        $proc.StandardInput.NewLine = "`n"; $proc.StandardInput.WriteLine($plain); $proc.StandardInput.Close()
        $out=$proc.StandardOutput.ReadToEnd().Trim(); $null=$proc.StandardError.ReadToEnd(); $proc.WaitForExit()
        if ($proc.ExitCode -ne 0 -or $out -cnotmatch '^\$6\$[./0-9A-Za-z]{1,16}\$[./0-9A-Za-z]{86}$') { throw 'OpenSSL password hashing failed.' }
        # Recompute the hash with its original salt, using protected stdin.
        $salt=$out.Split('$')[2]
        $proc.Dispose(); $psi.Arguments="passwd -6 -salt $salt -stdin"
        $proc=[Diagnostics.Process]::Start($psi)
        $proc.StandardInput.NewLine = "`n"; $proc.StandardInput.WriteLine($plain); $proc.StandardInput.Close()
        $check=$proc.StandardOutput.ReadToEnd().Trim(); $null=$proc.StandardError.ReadToEnd(); $proc.WaitForExit()
        if($proc.ExitCode -ne 0 -or $check -cne $out){throw 'Password hash recomputation failed.'}
        return $out
    } finally {
        if ($pa -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pa) }
        if ($pb -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pb) }
        $plain=$null; $confirm=$null; $a.Dispose(); $b.Dispose(); if ($proc) { $proc.Dispose() }
    }
    }
}
# IMAPI returns a COM IStream, not a PowerShell byte array. Copy the stream
# using a small .NET helper; no external ISO authoring program is needed.
function New-SeedIso([string]$Source,[string]$Destination) {
    if (-not ('SecureHeadway.IsoWriter' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
namespace SecureHeadway {
 public static class IsoWriter {
  public static void Save(object source, string path) {
   IStream stream=(IStream)source;
   IntPtr count=Marshal.AllocHGlobal(4);
   try { using(FileStream file=new FileStream(path,FileMode.CreateNew,FileAccess.Write,FileShare.None)) {
    byte[] buffer=new byte[65536];
    while(true) { Marshal.WriteInt32(count,0); stream.Read(buffer,buffer.Length,count);
     int n=Marshal.ReadInt32(count); if(n==0) break;
     if(n<0 || n>buffer.Length) throw new IOException("Invalid stream length");
     file.Write(buffer,0,n);
    } file.Flush(true);
   }} finally { Marshal.FreeHGlobal(count); }
  }
 }
}
'@
    }
    $image=$null; $root=$null; $result=$null; $stream=$null
    try {
        $image=New-Object -ComObject IMAPI2FS.MsftFileSystemImage
        $image.FileSystemsToCreate=3 # ISO9660 (1) + Joliet (2)
        $image.VolumeName='CIDATA'; $root=$image.Root
        $root.AddTree($Source,$false); $result=$image.CreateResultImage(); $stream=$result.ImageStream
        [SecureHeadway.IsoWriter]::Save($stream,$Destination)
    } finally {
        foreach ($obj in @($stream,$result,$root,$image)) { if ($null -ne $obj -and [Runtime.InteropServices.Marshal]::IsComObject($obj)) { $null=[Runtime.InteropServices.Marshal]::ReleaseComObject($obj) } }
    }
}
# Independently mount and compare actual root file names and SHA-256 digests.
function Test-SeedIso([string]$Path,[string]$Source) {
    $disk=Mount-DiskImage -ImagePath $Path -Access ReadOnly -PassThru
    try {
        $vol=@($disk | Get-Volume); if ($vol.Count -ne 1 -or $vol[0].FileSystemLabel -ine 'CIDATA' -or -not $vol[0].DriveLetter) { throw 'Seed volume label or mount invalid.' }
        $rootPath="$($vol[0].DriveLetter):\"
        $items=@(Get-ChildItem -LiteralPath $rootPath -Force)
        if ($items.Count -ne 2 -or @($items | Where-Object {$_.PSIsContainer}).Count -ne 0) { throw 'Unexpected seed root contents.' }
        foreach ($name in @('user-data','meta-data')) {
            if ($name -cnotin @($items.Name) -or (Hash (Join-Path $rootPath $name)) -cne (Hash (Join-Path $Source $name))) { throw 'Seed file name or digest mismatch.' }
        }
    } finally { Dismount-DiskImage -ImagePath $Path | Out-Null }
}

Write-Host '=== BEGIN AWX-002.6-12 R05 ==='
try {
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -ne 1 -or -not [Environment]::Is64BitProcess) { throw 'Use elevated Windows PowerShell 5.1 x64.' }
    Import-Module Hyper-V
    $p=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','Process')
    $u=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','User')
    if (-not $ConfigurationPath) { if ($p -and $u -and $p -ine $u) { throw 'Conflicting configuration pointers; supply -ConfigurationPath explicitly.' }; $ConfigurationPath=if($p){$p}else{$u} }
    if (-not $ConfigurationPath) { $ConfigurationPath=Ask 'Full path to InstallationConfiguration.json' }
    $ConfigurationPath=Assert-LocalPath $ConfigurationPath; $base=Read-Json $ConfigurationPath
    if ($base.SchemaVersion -cne '1.0' -or $base.UbuntuVersion -cne $release -or $base.VMName -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$' -or $base.VMName -match '^(con|prn|aux|nul|com[1-9]|lpt[1-9])$') { throw 'Invalid existing installation configuration.' }
    $root=Assert-LocalPath $base.InstallationRoot; $vm=$base.VMName
    $vmRoot=Join-Path $root "VirtualMachines\$vm"
    if ($ConfigurationPath -ine (Join-Path $vmRoot 'Configuration\InstallationConfiguration.json')) { throw 'Configuration path does not match installation identity.' }
    $configDir=Join-Path $vmRoot 'Configuration'; $seedDir=Join-Path $vmRoot 'Seed'; $verifyDir=Join-Path $vmRoot 'Verification'
    foreach ($dir in @($configDir,$seedDir,$verifyDir,(Join-Path $vmRoot 'Logs'))) { $null=Assert-LocalPath $dir; if (-not (Test-Path -LiteralPath $dir -PathType Container)) { throw 'Run AWX-002.3 first.' } }
    $lockPath=Join-Path $configDir '.prepare.lock'; $null=Assert-LocalPath $lockPath
    $lock=[IO.File]::Open($lockPath,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    $original=Join-Path $root "Ubuntu\$release\Original\$isoName"; $null=Assert-LocalPath $original
    $evidence=Read-Json (Join-Path $root "Ubuntu\$release\Verification\UbuntuISOVerification.json")
    if ($evidence.ExpectedISOSHA256 -cne $expectedIso -or $evidence.ActualISOSHA256 -cne $expectedIso -or (Hash $original) -cne $expectedIso) { throw 'Original ISO verification failed; return to AWX-002.5.' }
    if (Get-VM -Name $vm -ErrorAction SilentlyContinue) { throw 'VM already exists; this procedure prepares a new VM only.' }
    $hostInfo=Get-VMHost; $os=Get-CimInstance Win32_OperatingSystem; $cpu=(Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
    $freeGiB=[math]::Floor($os.FreePhysicalMemory/1MB)
    Write-Host "Host logical processors: $cpu; available RAM: $freeGiB GiB"
    $configPath=Join-Path $configDir 'VMConfiguration.json'; $ready=Join-Path $verifyDir 'InstallationReadinessVerification.json'
    $seedName="seed-$vm.iso"; $finalIso=Join-Path $seedDir $seedName
    foreach($f in @($configPath,$ready,$finalIso,(Join-Path $seedDir 'user-data'),(Join-Path $seedDir 'meta-data'))) { $null=Assert-LocalPath $f }
    # Repeated runs display existing configuration as suggested defaults.
    $old=$null; if(Test-Path -LiteralPath $configPath){$old=Read-Json $configPath; if($old.VMName -cne $vm){throw 'Existing VM configuration identity mismatch.'}}
    function Default($Section,$Key,$Fallback) { if($old -and $old.PSObject.Properties[$Section] -and $old.$Section.PSObject.Properties[$Key]) { return $old.$Section.$Key }; return $Fallback }
    $processors=Ask-Int 'Virtual processors' (Default VirtualMachine ProcessorCount 4) 1 $cpu
    $memory=Ask-Int 'Startup RAM GiB' (Default VirtualMachine StartupMemoryGiB 12) 4 ([math]::Max(4,$freeGiB))
    $reserve=Ask-Int 'Additional host RAM reserve GiB' (Default VirtualMachine HostReserveGiB 8) 1 ([math]::Max(1,$freeGiB))
    if($memory+$reserve -gt $freeGiB){throw 'Insufficient available RAM including reserve.'}
    $vmDir=Assert-LocalPath (Ask 'VM configuration directory' (Default VirtualMachine ConfigurationDirectory (Join-Path $hostInfo.VirtualMachinePath $vm)))
    $osDisk=Assert-LocalPath (Ask 'OS VHDX path' (Default Storage OSDiskPath (Join-Path $hostInfo.VirtualHardDiskPath "$vm-os.vhdx")))
    $dbDisk=Assert-LocalPath (Ask 'Database VHDX path' (Default Storage DatabaseDiskPath (Join-Path $hostInfo.VirtualHardDiskPath "$vm-db.vhdx")))
    $osSize=Ask-Int 'OS disk GiB' (Default Storage OSDiskCapacityGiB 80) 25 65536
    $dbSize=Ask-Int 'Database disk GiB' (Default Storage DatabaseDiskCapacityGiB 40) 10 65536
    if($osDisk -ieq $dbDisk -or $osDisk -notmatch '\.vhdx$' -or $dbDisk -notmatch '\.vhdx$'){throw 'Distinct VHDX paths required.'}
    # Validate all destinations without creating anything during input collection.
    # A missing parent is permitted; an existing file or redirected ancestor is not.
    $destinations=@($vmDir,$osDisk,$dbDisk)
    $parents=@()
    foreach($f in $destinations){
        $null=Assert-LocalPath $f
        $driveRoot=[IO.Path]::GetPathRoot($f)
        $di=New-Object IO.DriveInfo($driveRoot)
        if(-not $di.IsReady -or $di.DriveType -ne [IO.DriveType]::Fixed){throw "Destination must be on a ready fixed local drive: $f"}
        if(Test-Path -LiteralPath $f){throw "Proposed VM or disk path already exists: $f"}
        $parent=Split-Path -Path $f -Parent
        if(-not $parent){throw "Destination parent is invalid: $f"}
        $cursor=$parent
        while($cursor){
            if((Test-Path -LiteralPath $cursor) -and -not (Test-Path -LiteralPath $cursor -PathType Container)){throw "Parent component is not a directory: $cursor"}
            $next=Split-Path -Path $cursor -Parent
            if($next -eq $cursor){break}; $cursor=$next
        }
        # Never create a directory at or beneath any proposed VM/disk target.
        foreach($target in $destinations){
            if($parent -ieq $target -or $parent.StartsWith($target.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Storage parent overlaps a proposed destination: $parent"}
        }
        if($parent -notin $parents){$parents+= $parent}
    }
    # Budget full disk capacities, even though VHDX files will expand dynamically.
    $budget=@{}; foreach($entry in @(@($osDisk,$osSize),@($dbDisk,$dbSize),@($vmDir,10))){$drive=[IO.Path]::GetPathRoot($entry[0]); if(-not $budget.ContainsKey($drive)){$budget[$drive]=0}; $budget[$drive]+=$entry[1]}
    foreach($drive in $budget.Keys){$di=New-Object IO.DriveInfo($drive); if($di.AvailableFreeSpace -lt (($budget[$drive]+10)*1GB)){throw 'Insufficient disk capacity including reserve.'}}
    $switches=@(Get-VMSwitch -SwitchType External); if(-not $switches.Count){throw 'No external switch available.'}; $switches | Select-Object Name,NetAdapterInterfaceDescription | Format-Table | Out-Host
    $switch=Ask 'External switch name' (Default Network VirtualSwitchName $(if($switches.Count -eq 1){$switches[0].Name}else{''}))
    while($switch -notin @($switches.Name)){Write-Warning 'Select an existing external switch.'; $switch=Ask 'External switch name'}
    # Candidate locally administered unicast MAC; network-wide uniqueness must
    # be confirmed by the customer, including offline devices and reservations.
    $bytes=New-Object byte[] 6; $rng=[Security.Cryptography.RandomNumberGenerator]::Create(); try{$rng.GetBytes($bytes)}finally{$rng.Dispose()}; $bytes[0]=2
    $candidate=([BitConverter]::ToString($bytes)).Replace('-','')
    $mac=(Ask 'Static MAC (12 hex digits)' (Default Network MacAddress $candidate)).Replace(':','').Replace('-','').ToUpperInvariant()
    if($mac -notmatch '^[0-9A-F]{12}$' -or ([Convert]::ToInt32($mac.Substring(0,2),16) -band 3) -ne 2){throw 'Use a locally administered unicast MAC.'}
    if($mac -in @(Get-VM | Get-VMNetworkAdapter | ForEach-Object {$_.MacAddress})){throw 'MAC already assigned locally.'}
    $macNum=[Convert]::ToUInt64($mac,16); if($macNum -ge [Convert]::ToUInt64($hostInfo.MacAddressMinimum,16) -and $macNum -le [Convert]::ToUInt64($hostInfo.MacAddressMaximum,16)){throw 'MAC overlaps Hyper-V dynamic pool.'}
    $net=Get-NetIPConfiguration -InterfaceAlias "vEthernet ($switch)" -ErrorAction SilentlyContinue
    $hostIP=@($net | ForEach-Object {$_.IPv4Address} | Where-Object {$_})
    $hostGW=@($net | ForEach-Object {$_.IPv4DefaultGateway} | Where-Object {$_})
    $hostDNS=@($net | ForEach-Object {Get-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -AddressFamily IPv4} | ForEach-Object {$_.ServerAddresses} | Where-Object {$_})
    $prefixDefault=if($hostIP.Count -eq 1){$hostIP[0].PrefixLength}else{24}
    $gatewayDefault=if($hostGW.Count -eq 1){$hostGW[0].NextHop}else{''}
    Write-Host "Selected switch: $switch; host IPv4: $(@($hostIP | ForEach-Object {$_.IPAddress}) -join ', '); gateway: $gatewayDefault; DNS: $($hostDNS -join ', ')"
    $mode=Ask-Choice 'IPv4 mode (Static/DHCP)' (Default Network Mode 'Static') @('Static','DHCP')
    $ip=$null;$prefix=$null;$gateway=$null;$dns=@()
    if($mode -eq 'Static'){
        Write-Host 'Enter an unused guest IPv4 address on the intended LAN.'
        while($true){$ip=Ask 'Guest IPv4 address' (Default Network IPv4Address ''); try{$n=IPNumber $ip; break}catch{Write-Warning 'Invalid IPv4 address. Try again.'}}
        $prefix=Ask-Int 'Subnet prefix length' (Default Network PrefixLength $prefixDefault) 1 30
        while($true){$gateway=Ask 'IPv4 gateway' (Default Network Gateway $gatewayDefault); try{$g=IPNumber $gateway; break}catch{Write-Warning 'Invalid IPv4 gateway. Try again.'}}
        $block=[uint64][math]::Pow(2,32-$prefix); $network=$n-($n%$block)
        if($n -eq $network -or $n -eq ($network+$block-1) -or $g -le $network -or $g -ge ($network+$block-1) -or $n -eq $g){throw 'Invalid guest address or gateway for subnet.'}
        if($ip -in @(Get-NetIPAddress -AddressFamily IPv4 | ForEach-Object {$_.IPAddress})){throw 'Guest IP matches a host IP.'}
        while($true){$dns=@((Ask 'DNS IPv4 addresses, comma separated' ((Default Network DnsServers $hostDNS) -join ',')) -split ',' | ForEach-Object {$_.Trim()}); try{foreach($d in $dns){$null=IPv4 $d}; break}catch{Write-Warning 'Enter valid comma-separated IPv4 DNS addresses.'}}
        if(Test-Connection -ComputerName $ip -Count 1 -Quiet -ErrorAction SilentlyContinue){throw 'Candidate IP responds to ping.'}
        if(@(Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {$_.IPAddress -eq $ip -and $_.State -in @('Reachable','Stale','Delay','Probe','Permanent')}).Count){throw 'Candidate IP appears in neighbor inventory.'}
    }
    if((Ask-Choice 'Confirm intended LAN, untagged switch access, MAC/IP inventory and DHCP reservations/exclusions (Y/N)' 'N' @('Y','N')) -ine 'Y'){throw 'Network confirmation required.'}
    while($true){
    $hostname=Ask 'Ubuntu hostname' (Default Ubuntu Hostname $vm); $username=Ask 'Linux installation username' (Default Ubuntu Username '')
    if($hostname -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$' -or $username -cnotmatch '^[a-z_][a-z0-9_-]{0,30}$' -or $username -in @('root','ubuntu','daemon','nobody','bin','sys','adm','sync','shutdown','halt','mail','www-data','postgres')){Write-Warning 'Invalid or reserved Linux identity. Try again.'; continue}; break
    }
    while($true){
    $locale=Ask 'Ubuntu locale' (Default Ubuntu Locale 'en_US.UTF-8'); $keyboard=Ask 'Keyboard layout' (Default Ubuntu KeyboardLayout 'us'); $tz=Ask 'IANA time zone' (Default Ubuntu TimeZone 'Etc/UTC')
    # Syntax checks only; supported locale, keyboard and time zone catalogs
    # must be verified against the target installer before release.
    if($locale -cnotmatch '^[a-z]{2,3}_[A-Z]{2}\.UTF-8$' -or $keyboard -cnotmatch '^[a-z]{2,3}$' -or $tz -cnotmatch '^[A-Za-z0-9_+/-]+$'){Write-Warning 'Invalid regional setting syntax. Try again.'; continue}; break
    }
    Write-Host 'SSH Key uses an Ed25519 public key; Password uses the Linux account password.'
    $ssh=Ask-Choice 'SSH authentication (Key/Password)' (Default SSH Mode 'Key') @('Key','Password'); $keys=@()
    if($ssh -eq 'Key'){
        $keyPath=Assert-LocalPath (Ask 'Path to SSH public key (.pub)' ''); if($keyPath -notmatch '\.pub$'){throw 'Public key file required.'}
        $key=(Get-Content -LiteralPath $keyPath -Raw).Trim(); if($key -cnotmatch '^ssh-ed25519 [A-Za-z0-9+/]+={0,2}( [^\r\n]*)?$'){throw 'This revision supports Ed25519 public keys only.'}
        $blob=[Convert]::FromBase64String(($key -split ' ')[1]); if($blob.Length -ne 51 -or [BitConverter]::ToString($blob[0..3]) -ne '00-00-00-0B' -or [Text.Encoding]::ASCII.GetString($blob,4,11) -cne 'ssh-ed25519' -or [BitConverter]::ToString($blob[15..18]) -ne '00-00-00-20'){throw 'Invalid Ed25519 public key blob.'}
        if((Ask-Choice 'Confirm access to matching SSH private key (Y/N)' 'N' @('Y','N')) -ine 'Y'){throw 'SSH key confirmation required.'}; $keys=@($key)
    }
    $instance=if($old){$old.NoCloud.InstanceId}else{"$vm-$([guid]::NewGuid().ToString('N'))"}
    if($instance -cnotmatch ('^'+[regex]::Escape($vm)+'-[a-f0-9]{32}$')){throw 'Invalid existing instance ID.'}
    $cfg=[ordered]@{VMName=$vm;UbuntuVersion=$release;VirtualMachine=[ordered]@{Generation=2;ProcessorCount=$processors;StartupMemoryGiB=$memory;HostReserveGiB=$reserve;ConfigurationDirectory=$vmDir;DynamicMemoryEnabled=$false;AutomaticCheckpointsEnabled=$false;SecureBootEnabled=$true;SecureBootTemplate='MicrosoftUEFICertificateAuthority'};Storage=[ordered]@{OSDiskPath=$osDisk;OSDiskCapacityGiB=$osSize;DatabaseDiskPath=$dbDisk;DatabaseDiskCapacityGiB=$dbSize;Allocation='Dynamic'};Network=[ordered]@{VirtualSwitchName=$switch;MacAddress=$mac;Mode=$mode;UseDhcp=($mode -eq 'DHCP');IPv4Address=$ip;PrefixLength=$prefix;Gateway=$gateway;DnsServers=$dns};Ubuntu=[ordered]@{Hostname=$hostname;Username=$username;Locale=$locale;KeyboardLayout=$keyboard;TimeZone=$tz};SSH=[ordered]@{Mode=$ssh;AllowPasswordAuthentication=($ssh -eq 'Password');AuthorizedPublicKeys=$keys};NoCloud=[ordered]@{InstanceId=$instance}}
    # Display configuration locally only; do not share private values.
    $cfg | ConvertTo-Json -Depth 10 | Write-Host
    Write-Host 'Required storage parent directories (missing directories will be created after confirmation):'
    foreach($parent in $parents){Write-Host "  $parent"}
    if((Ask-Choice 'Authorize storage parent creation and generation/replacement of local configuration/seed files (Y/N)' 'N' @('Y','N')) -ine 'Y'){throw 'Cancelled by customer.'}
    # Revalidate immediately before creation. Directory.CreateDirectory supports
    # spaces and nested missing parents without creating any VM or VHDX.
    # Empty parents are intentionally retained if a later phase fails.
    foreach($f in $destinations){$null=Assert-LocalPath $f; if(Test-Path -LiteralPath $f){throw "Destination appeared after validation: $f"}}
    foreach($drive in $budget.Keys){$di=New-Object IO.DriveInfo($drive); if(-not $di.IsReady -or $di.AvailableFreeSpace -lt (($budget[$drive]+10)*1GB)){throw "Insufficient available storage: $drive"}}
    foreach($parent in $parents){
        $null=Assert-LocalPath $parent
        if(-not(Test-Path -LiteralPath $parent -PathType Container)){
            Write-Host "Creating required parent directory: $parent"
            $null=[IO.Directory]::CreateDirectory($parent)
        }
        $null=Assert-LocalPath $parent
        if(-not(Test-Path -LiteralPath $parent -PathType Container)){throw "Parent directory verification failed: $parent"}
        Write-Host "PATH: PASS - $parent"
    }
    foreach($f in $destinations){$null=Assert-LocalPath $f; if(Test-Path -LiteralPath $f){throw "Destination already exists: $f"}}
    Pass 'Installation inputs validated and confirmed.'
    # Stage all files under a private directory before writing credentials.
    $stage=Join-Path $seedDir ('.prepare-'+[guid]::NewGuid().ToString('N')); $null=New-Item -ItemType Directory -Path $stage; Protect-Directory $stage
    $source=Join-Path $stage 'source'; $null=New-Item -ItemType Directory -Path $source
    $phase='AWX-002.7'
    # Use the previously established administrator-installed Git distribution.
    $gitRoot=Assert-LocalPath (Join-Path $env:ProgramFiles 'Git')
    $git=Assert-LocalPath (Join-Path $gitRoot 'cmd\git.exe')
    $openssl=Assert-LocalPath (Join-Path $gitRoot 'usr\bin\openssl.exe')
    $gitVersion=(& $git --version)
    if($LASTEXITCODE -ne 0 -or $gitVersion -notmatch '^git version (\d+\.\d+\.\d+)\.windows\.(\d+)$'){throw 'Unexpected Git version.'}
    if([version]("$($Matches[1]).$($Matches[2])") -lt [version]'2.56.1.2'){throw 'Git prerequisite version not met.'}
    if(-not(Test-Path -LiteralPath $openssl -PathType Leaf)){throw 'Git-bundled OpenSSL not found; review AWX-002.2.'}
    # Public known-answer vector: independently reproducible SHA512 crypt.
    $psi=New-Object Diagnostics.ProcessStartInfo
    $psi.FileName=$openssl; $psi.Arguments='passwd -6 -salt AWXTestSalt -stdin'
    $psi.UseShellExecute=$false; $psi.RedirectStandardInput=$true
    $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true
    $psi.CreateNoWindow=$true
    $testProc=[Diagnostics.Process]::Start($psi)
    try {
        $testProc.StandardInput.NewLine=[string][char]10
        $testProc.StandardInput.WriteLine('DiagnosticTest123!')
        $testProc.StandardInput.Close()
        $testHash=$testProc.StandardOutput.ReadToEnd().Trim()
        $null=$testProc.StandardError.ReadToEnd(); $testProc.WaitForExit()
        if($testProc.ExitCode -ne 0 -or $testHash -cne '$6$AWXTestSalt$CASEUDDZAPUhW3PUsvm4Y0SEUxHzgfmv.XUpnyw0f35h8uoP/6cAgdoUn22AnUndxzL65EzfzFWvE9kt854jd/'){throw 'Password transport known-answer test failed.'}
        Write-Host 'PWD-V05: PASS - LF password transport known-answer test.'
    } finally {$testProc.Dispose()}
    $passwordHash=New-PasswordHash $openssl; Pass 'Linux password hash generated.'
    $phase='AWX-002.8'
    $nic=[ordered]@{match=@{macaddress=($mac -replace '(..)(?!$)','$1:').ToLowerInvariant()};dhcp4=($mode -eq 'DHCP')}
    if($mode -eq 'Static'){$nic.addresses=@("$ip/$prefix");$nic.routes=@(@{to='default';via=$gateway});$nic.nameservers=@{addresses=$dns}}
    $ai=[ordered]@{version=1;identity=@{hostname=$hostname;username=$username;password=$passwordHash};locale=$locale;keyboard=@{layout=$keyboard};timezone=$tz;ssh=@{'install-server'=$true;'allow-pw'=($ssh -eq 'Password');'authorized-keys'=$keys};network=@{version=2;ethernets=@{'awx-network'=$nic}};storage=@{layout=@{name='direct'}};'refresh-installer'=@{update=$false};updates='security'}
    # JSON flow mappings are valid YAML 1.2. Serialize rather than interpolate
    # customer text into YAML. Parse back to verify structure and values. This
    # does NOT replace validation against the actual Subiquity schema.
    $body=@{autoinstall=$ai}|ConvertTo-Json -Depth 20
    $userPath=Join-Path $source 'user-data'; Write-Utf8 $userPath ("#cloud-config`n$body`n")
    $parsed=(Get-Content -LiteralPath $userPath -Raw) -replace '^#cloud-config\r?\n','' | ConvertFrom-Json
    if($parsed.autoinstall.identity.password -cne $passwordHash -or $parsed.autoinstall.identity.hostname -cne $hostname -or $parsed.autoinstall.version -ne 1){throw 'Generated user-data round-trip failed.'}
    $passwordHash=$null; $ai=$null; $body=$null; $parsed=$null; Pass 'user-data generated; structural round-trip passed.'
    $phase='AWX-002.9'; $metaPath=Join-Path $source 'meta-data'
    Write-Utf8 $metaPath ((@{'instance-id'=$instance;'local-hostname'=$hostname}|ConvertTo-Json)+"`n")
    $meta=Read-Json $metaPath; if($meta.'instance-id' -cne $instance -or $meta.'local-hostname' -cne $hostname){throw 'Metadata mismatch.'}; Pass 'meta-data verified.'
    $phase='AWX-002.10'; $stagedIso=Join-Path $stage $seedName; New-SeedIso $source $stagedIso; Pass 'Seed ISO created.'
    $phase='AWX-002.11'; Test-SeedIso $stagedIso $source; $seedHash=Hash $stagedIso; Pass 'Mounted ISO label, root names and bytes verified.'
    $phase='AWX-002.12'
    $stagedConfig=Join-Path $stage 'VMConfiguration.json'; Write-Utf8 $stagedConfig ($cfg|ConvertTo-Json -Depth 10); $null=Read-Json $stagedConfig
    if((Hash $original) -cne $expectedIso){throw 'Original ISO changed.'}
    # Invalidate old readiness BEFORE promoting any files. An interruption may
    # leave mixed files, but never a current PASS record. Rerun to regenerate.
    $committing=$true; if(Test-Path -LiteralPath $ready){Remove-Item -LiteralPath $ready -Force}
    Protect-Directory $seedDir
    foreach($pair in @(@($stagedConfig,$configPath),@($userPath,(Join-Path $seedDir 'user-data')),@($metaPath,(Join-Path $seedDir 'meta-data')),@($stagedIso,$finalIso))){
        $digest=Hash $pair[0]
        # Remove old seed files to prevent retention of their explicit ACLs.
        if((Split-Path $pair[1] -Parent) -ieq $seedDir -and (Test-Path -LiteralPath $pair[1])){Remove-Item -LiteralPath $pair[1] -Force}
        Copy-Item -LiteralPath $pair[0] -Destination $pair[1] -Force
        if((Split-Path $pair[1] -Parent) -ieq $seedDir){
            $allowed=@([Security.Principal.WindowsIdentity]::GetCurrent().User.Value,'S-1-5-18','S-1-5-32-544')
            $acl=Get-Acl -LiteralPath $pair[1]
            foreach($rule in $acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])){
                if($rule.AccessControlType -eq 'Allow' -and $rule.IdentityReference.Value -notin $allowed){throw 'Unexpected seed file access permission.'}
            }
        }
        if((Hash $pair[1]) -cne $digest){throw 'Promoted artifact digest mismatch.'}
    }
    Test-SeedIso $finalIso $seedDir
    $record=[ordered]@{Revision='R05';VMName=$vm;TimestampUtc=[DateTime]::UtcNow.ToString('o');OriginalIsoSHA256=$expectedIso;ConfigurationSHA256=(Hash $configPath);UserDataSHA256=(Hash (Join-Path $seedDir 'user-data'));MetaDataSHA256=(Hash (Join-Path $seedDir 'meta-data'));SeedIsoSHA256=$seedHash;Status='READY_FOR_INSTALLATION';Qualification='Pre-installation checks only; actual installer acceptance pending AWX-003.'}
    # Readiness permits an installation attempt, not certification of installer compatibility.
    Write-Utf8 $ready ($record|ConvertTo-Json -Depth 5)
    $status='READY_FOR_INSTALLATION'; Write-Host 'AWX-002.12: PASS - pre-installation readiness; installer acceptance pending AWX-003.'
} catch {
    # Do not print exception details from credential-bearing operations.
    if($phase -in @('AWX-002.7','AWX-002.8')){Write-Warning "$phase failed; credential-bearing diagnostic suppressed."}else{Write-Warning $_.Exception.Message}
    if($committing -and $ready -and (Test-Path -LiteralPath $ready)){Remove-Item -LiteralPath $ready -Force -ErrorAction SilentlyContinue}
    throw 'Installation preparation did not complete successfully.'
} finally {
    if($stage -and (Test-Path -LiteralPath $stage)){Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue}
    if($lock){$lock.Dispose()}
    Write-Host "=== END AWX-002.6-12 R05 | $status ==="
}
