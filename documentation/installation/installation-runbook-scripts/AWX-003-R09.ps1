#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Create a new Ubuntu Hyper-V VM from verified AWX-002.12 artifacts.
.DESCRIPTION
 Never overwrite a VM or disk. Attach only the OS disk and two ISO images.
 Explicit customer confirmation precedes creation and a second confirmation
 precedes boot. On failure retain partial resources for inspection.
#>
[CmdletBinding()]
param([string]$ConfigurationPath)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$lock=$null
$status='FAIL'
function LocalPath([string]$p){
 if($p -notmatch '^[A-Za-z]:\\' -or $p.Substring(2).Contains(':')){throw 'Local drive path required.'}
 $p=[IO.Path]::GetFullPath($p);$q=$p
 while($q){if(Test-Path -LiteralPath $q){if((Get-Item -LiteralPath $q -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Reparse point not supported.'}};$parent=Split-Path $q -Parent;if($parent -eq $q){break};$q=$parent}
 return $p
}
# Validate storage without creating or deleting any filesystem object.
function Assert-StorageTarget([string]$Path,[string]$Kind,[string[]]$Other=@()) {
    $path=LocalPath $Path
    $rootPath=[IO.Path]::GetPathRoot($path)
    if($path.TrimEnd('\') -ieq $rootPath.TrimEnd('\')){throw 'A drive root cannot be a destination.'}
    $drive=New-Object IO.DriveInfo($rootPath)
    if(-not $drive.IsReady -or $drive.DriveType -ne [IO.DriveType]::Fixed){throw 'Use a ready fixed local drive.'}
    # Reject ambiguous Windows path components, including trailing dots/spaces.
    foreach($part in $path.Substring(3).TrimEnd('\').Split('\')){
        if($part -match '[ .]$|^(CON|PRN|AUX|NUL|COM[1-9\u00B9\u00B2\u00B3]|LPT[1-9\u00B9\u00B2\u00B3])(?:\.|$)' -or $part.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0){throw 'Invalid destination path component.'}
    }
    $path=$path.TrimEnd('\')
    if($Kind -ne 'Disk' -and $path -match '(?i)\.(vhdx|vhd)$'){throw 'Enter a directory path only. Do not include a VHD or VHDX filename.'}
    if($Kind -eq 'Disk' -and $path -notmatch '\.vhdx$'){throw 'VHDX filename required.'}
    if(Test-Path -LiteralPath $path){
        if($Kind -eq 'Disk'){throw "Disk destination already exists: $path"}
        if(-not(Test-Path -LiteralPath $path -PathType Container)){throw "Not a directory: $path"}
        if($Kind -eq 'VM' -and @(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop).Count){throw "VM directory is not empty: $path"}
    }
    $cursor=Split-Path $path -Parent
    while($cursor){
        if((Test-Path -LiteralPath $cursor) -and -not(Test-Path -LiteralPath $cursor -PathType Container)){throw "Parent is not a directory: $cursor"}
        $next=Split-Path $cursor -Parent; if($next -eq $cursor){break}; $cursor=$next
    }
    # Shared disk parents are valid; destination ancestry is not.
    foreach($target in $Other){
        $t=$target.TrimEnd('\')
        if($path -ieq $t -or $path.StartsWith($t+'\',[StringComparison]::OrdinalIgnoreCase) -or ($Kind -ne 'Parent' -and $t.StartsWith($path+'\',[StringComparison]::OrdinalIgnoreCase))){throw "Storage destination overlaps: $target"}
    }
    return $path
}
function Assert-StorageSet([string]$VMDirectory,[string]$OSDisk,[string]$DBDisk){
    $null=Assert-StorageTarget $VMDirectory VM @($OSDisk,$DBDisk)
    $null=Assert-StorageTarget $OSDisk Disk @($VMDirectory,$DBDisk)
    $null=Assert-StorageTarget $DBDisk Disk @($VMDirectory,$OSDisk)
    # Reject overlap with registered VM configuration locations and attached disks.
    foreach($registered in @(Get-VM -ErrorAction Stop)){
        foreach($used in @($registered.Path)+@(Get-VMHardDiskDrive -VM $registered | ForEach-Object {$_.Path})){
            if(-not $used){continue}
            $u=$used.TrimEnd('\')
            foreach($candidate in @($VMDirectory,$OSDisk,$DBDisk)){
                $c=$candidate.TrimEnd('\')
                if($c -ieq $u -or $c.StartsWith($u+'\',[StringComparison]::OrdinalIgnoreCase) -or $u.StartsWith($c+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Destination overlaps registered VM storage: $used"}
            }
        }
    }
}

function ReadJson([string]$p){Get-Content -LiteralPath (LocalPath $p) -Raw | ConvertFrom-Json}
function Digest([string]$p){(Get-FileHash -LiteralPath (LocalPath $p) -Algorithm SHA256).Hash}
function Confirm([string]$prompt){if((Read-Host "$prompt (Y/N)") -ine 'Y'){throw 'Cancelled by customer.'}}
Write-Host '=== BEGIN AWX-003 R09 ==='
try{
 Import-Module Hyper-V
 if(!$ConfigurationPath){
  $p=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','Process')
  $u=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','User')
  if($p -and $u -and $p -ine $u){throw 'Conflicting configuration pointers.'}
  $ConfigurationPath=if($p){$p}else{$u}
 }
 if(!$ConfigurationPath){$ConfigurationPath=Read-Host 'Full path to InstallationConfiguration.json'}
 $base=ReadJson $ConfigurationPath
 $vm=[string]$base.VMName
 if($base.SchemaVersion -cne '1.0' -or $base.UbuntuVersion -cne '24.04.5' -or $vm -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$'){throw 'Invalid installation identity.'}
 $root=LocalPath $base.InstallationRoot
 $vroot=Join-Path $root "VirtualMachines\$vm"
 $cfgdir=Join-Path $vroot 'Configuration'
 if((LocalPath $ConfigurationPath) -ine (Join-Path $cfgdir 'InstallationConfiguration.json')){throw 'Configuration identity mismatch.'}
 $lock=[IO.File]::Open((LocalPath (Join-Path $cfgdir '.prepare.lock')),'OpenOrCreate','ReadWrite','None')
 $cfgpath=Join-Path $cfgdir 'VMConfiguration.json'
 $verify=Join-Path $vroot 'Verification'
 $ready=ReadJson (Join-Path $verify 'InstallationReadinessVerification.json')
 $cfg=ReadJson $cfgpath
 if($ready.Revision -cne 'R11'){throw 'Fresh remediation path requires AWX-002.6-12 R11 readiness; use the historical revision set for earlier evidence.'}
 if($ready.Status -cne 'READY_FOR_INSTALLATION'){throw 'Readiness status must be READY_FOR_INSTALLATION.'}
 if($ready.VMName -cne $vm){throw 'Readiness VM identity mismatch.'}
 if($cfg.VMName -cne $vm){throw 'Configuration VM identity mismatch.'}
 if($cfg.UbuntuVersion -cne '24.04.5'){throw 'Configuration Ubuntu version mismatch.'}
 $iso=Join-Path $root 'Ubuntu\24.04.5\Original\ubuntu-24.04.5-live-server-amd64.iso'
 $seedDir=Join-Path $vroot 'Seed'
 $seed=Join-Path $seedDir "seed-$vm.iso"
 $expected='97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8'
 if($ready.OriginalIsoSHA256 -cne $expected -or (Digest $iso) -cne $expected){throw 'Original ISO integrity failure.'}
 foreach($pair in @(@($cfgpath,$ready.ConfigurationSHA256),@($seed,$ready.SeedIsoSHA256),@((Join-Path $seedDir 'user-data'),$ready.UserDataSHA256),@((Join-Path $seedDir 'meta-data'),$ready.MetaDataSHA256))){if((Digest $pair[0]) -cne $pair[1]){throw 'Prepared artifact changed; rerun preparation.'}}
 $v=$cfg.VirtualMachine;$st=$cfg.Storage;$net=$cfg.Network
 $os=LocalPath $st.OSDiskPath;$db=LocalPath $st.DatabaseDiskPath;$dir=LocalPath $v.ConfigurationDirectory
 Assert-StorageSet $dir $os $db
 if(@(Get-VM | Where-Object Name -eq $vm).Count){throw 'VM already exists.'}
 if($v.Generation -ne 2 -or $v.DynamicMemoryEnabled -ne $false -or $v.AutomaticCheckpointsEnabled -ne $false -or $v.SecureBootEnabled -ne $true -or $v.SecureBootTemplate -cne 'MicrosoftUEFICertificateAuthority' -or $st.Allocation -cne 'Dynamic'){throw 'Unsupported VM configuration.'}
 $cpu=[int]$v.ProcessorCount;$ram=[long]$v.StartupMemoryGiB;$reserve=[long]$v.HostReserveGiB;$size=[long]$st.OSDiskCapacityGiB
 # Recheck necessary configuration floors before any VM or disk mutation.
 $hostCpu=(Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
 if($cpu -lt 4 -or $cpu -gt $hostCpu){throw "Invalid virtual processor count: $cpu; required range 4 to $hostCpu."}
 if($ram -lt 8 -or $reserve -lt 1){throw "Invalid allocation: startup RAM $ram GiB and reserve $reserve GiB; require at least 8 and 1 respectively. Actual guest memory is checked after installation."}
 if((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory*1KB -lt ($ram+$reserve)*1GB){throw 'Insufficient available host memory.'}
 foreach($p in @($os,$db,$dir)){if(!(Test-Path -LiteralPath (Split-Path $p -Parent) -PathType Container)){throw 'Destination parent directory missing.'}}
 # Match preparation's full configured capacity budget and per-drive reserve.
 $dbSize=[long]$st.DatabaseDiskCapacityGiB
 if($size -lt 25 -or $size -gt 65536 -or $dbSize -lt 10 -or $dbSize -gt 65536){throw 'Invalid configured disk capacity.'}
 function Assert-Capacity {
  $budget=@{}
  foreach($entry in @(@($os,$size),@($db,$dbSize),@($dir,10))){$drive=[IO.Path]::GetPathRoot($entry[0]);if(-not $budget.ContainsKey($drive)){$budget[$drive]=0};$budget[$drive]+=$entry[1]}
  foreach($drive in $budget.Keys){$di=New-Object IO.DriveInfo($drive);if(-not $di.IsReady -or $di.AvailableFreeSpace -lt (($budget[$drive]+10)*1GB)){throw "Insufficient storage capacity: $drive"}}
 }
 Assert-Capacity
 $sw=Get-VMSwitch -Name $net.VirtualSwitchName
 if($sw.SwitchType -ne 'External'){throw 'External switch required.'}
 $mac=[string]$net.MacAddress
 if($mac -cnotmatch '^02[0-9A-Fa-f]{10}$' -or @((Get-VM | Get-VMNetworkAdapter) | Where-Object MacAddress -eq $mac).Count){throw 'Invalid or duplicate static MAC.'}
 if($net.Mode -eq 'Static'){
  if($net.IPv4Address -in @(Get-NetIPAddress -AddressFamily IPv4 | ForEach-Object IPAddress)){throw 'Guest IP matches host.'}
  if(Test-Connection -ComputerName $net.IPv4Address -Count 1 -Quiet -ErrorAction SilentlyContinue){throw 'Guest IP responds to ping.'}
  if(@(Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {$_.IPAddress -eq $net.IPv4Address -and $_.State -in @('Reachable','Stale','Delay','Probe','Permanent')}).Count){throw 'Guest IP appears in neighbor inventory.'}
 }
 Write-Host "Preflight PASS: $vm; CPU $cpu; RAM $ram GiB; OS $size GiB; switch $($sw.Name)"
 Confirm 'Confirm LAN MAC/IP uniqueness, DHCP exclusions, resources and creation of this new VM'
 # Create a new VM only. A partial failure is intentionally not auto-deleted.
 Assert-StorageSet $dir $os $db
 Assert-Capacity
 if(Get-VM -Name $vm -ErrorAction SilentlyContinue){throw 'VM appeared after confirmation.'}
 foreach($p in @($os,$db,$dir)){if(!(Test-Path -LiteralPath (Split-Path $p -Parent) -PathType Container)){throw 'Destination parent directory missing.'}}
 $new=New-VM -Name $vm -Generation 2 -MemoryStartupBytes ($ram*1GB) -NewVHDPath $os -NewVHDSizeBytes ($size*1GB) -Path $dir -SwitchName $sw.Name
 Set-VMProcessor -VMName $vm -Count $cpu
 Set-VMMemory -VMName $vm -DynamicMemoryEnabled $false
 Set-VM -Name $vm -AutomaticCheckpointsEnabled $false
 Set-VMNetworkAdapter -VMName $vm -StaticMacAddress $mac
 Set-VMFirmware -VMName $vm -EnableSecureBoot On -SecureBootTemplate MicrosoftUEFICertificateAuthority
 $dvd=Add-VMDvdDrive -VMName $vm -Path $iso -Passthru
 $sd=Add-VMDvdDrive -VMName $vm -Path $seed -Passthru
 $disk=Get-VMHardDiskDrive -VMName $vm
 Set-VMFirmware -VMName $vm -BootOrder @($dvd,$disk,$sd)
 $actual=Get-VM -Name $vm;$fw=Get-VMFirmware -VMName $vm;$nic=Get-VMNetworkAdapter -VMName $vm
 if($actual.Generation -ne 2 -or $actual.ProcessorCount -ne $cpu -or $actual.MemoryStartup -ne $ram*1GB -or $actual.DynamicMemoryEnabled -or $actual.AutomaticCheckpointsEnabled -or $fw.SecureBoot -ne 'On' -or $nic.MacAddress -ine $mac -or @(Get-VMHardDiskDrive -VMName $vm).Count -ne 1 -or @(Get-VMDvdDrive -VMName $vm).Count -ne 2){throw 'VM configuration verification failed.'}
 $report=[ordered]@{Revision='R09';VMName=$vm;VMId=$new.Id.ToString();ConfigurationSHA256=$ready.ConfigurationSHA256;OriginalIsoSHA256=$expected;SeedIsoSHA256=$ready.SeedIsoSHA256;TimestampUtc=[DateTime]::UtcNow.ToString('o');Status='VM_PREPARED';Installation='Not yet verified'}
 $reportPath=Join-Path $verify 'VMPreparationVerification.json'
 $report|ConvertTo-Json|Set-Content -LiteralPath $reportPath -Encoding UTF8
 $status='VM_PREPARED'
 Write-Host 'VM preparation: PASS. Open VMConnect before boot if desired.'
 Confirm 'Start VM and initiate Ubuntu installation'
 Start-VM -Name $vm
 $status='INSTALLATION_STARTED'
 $report.Status=$status;$report|ConvertTo-Json|Set-Content -LiteralPath $reportPath -Encoding UTF8
 Write-Host 'Installation started; observe VMConnect. Do not certify installation until post-install checks pass.'
}finally{if($lock){$lock.Dispose()};Write-Host "=== END AWX-003 R09 | $status ==="}
