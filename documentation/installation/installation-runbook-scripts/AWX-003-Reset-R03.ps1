#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Remove a failed disposable VM and its verified OS disk.
.DESCRIPTION
 Verify recorded VM identity and single OS disk. Require explicit confirmation.
 Remove only the registered VM and verified OS disk. Remove the VM directory
 only if empty. Preserve installation configuration and verification evidence.
 Run only for a failed disposable installation, not a working VM.
#>
[CmdletBinding()]
param([string]$ConfigurationPath)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
function LocalPath([string]$p){
 if($p -notmatch '^[A-Za-z]:\\' -or $p.Substring(2).Contains(':')){throw 'Local absolute path required.'}
 $p=[IO.Path]::GetFullPath($p);$q=$p
 while($q){if(Test-Path -LiteralPath $q){if((Get-Item -LiteralPath $q -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Reparse point not supported.'}};$parent=Split-Path $q -Parent;if($parent -eq $q){break};$q=$parent}
 return $p
}
function ReadJson([string]$p){Get-Content -LiteralPath (LocalPath $p) -Raw|ConvertFrom-Json}
$lock=$null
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
 $name=[string]$base.VMName
 if($base.SchemaVersion -cne '1.0' -or $name -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$'){throw 'Invalid installation identity.'}
 $root=LocalPath $base.InstallationRoot
 $vr=Join-Path $root "VirtualMachines\$name"
 $cd=Join-Path $vr 'Configuration'
 if((LocalPath $ConfigurationPath) -ine (Join-Path $cd 'InstallationConfiguration.json')){throw 'Configuration identity mismatch.'}
 $lock=[IO.File]::Open((LocalPath (Join-Path $cd '.prepare.lock')),'OpenOrCreate','ReadWrite','None')
 $cp=Join-Path $cd 'VMConfiguration.json'
 $cfg=ReadJson $cp
 $vp=Join-Path $vr 'Verification\VMPreparationVerification.json'
 $record=ReadJson $vp
 if($cfg.VMName -cne $name -or $record.VMName -cne $name -or $record.ConfigurationSHA256 -cne (Get-FileHash -LiteralPath $cp -Algorithm SHA256).Hash){throw 'Recorded configuration mismatch.'}
 $vm=Get-VM -Name $name -ErrorAction SilentlyContinue
 if($vm){
 if($vm.Id.ToString() -ne $record.VMId){throw 'VM identity mismatch.'}
 if($vm.State -ne 'Off'){throw 'Shut down the failed VM first; do not use Save.'}
 if(@(Get-VMSnapshot -VMName $name).Count){throw 'Checkpoints exist; stop for review.'}
 }
 $os=LocalPath $cfg.Storage.OSDiskPath
 $db=LocalPath $cfg.Storage.DatabaseDiskPath
 $dir=LocalPath $cfg.VirtualMachine.ConfigurationDirectory
 if($os -ieq $db -or (Test-Path -LiteralPath $db)){throw 'Unexpected database disk.'}
 if(!$vm -and (Test-Path -LiteralPath $os)){throw 'Unregistered OS disk remains; manual identity review required.'}
 if($vm){
 $disks=@(Get-VMHardDiskDrive -VMName $name)
 if($disks.Count -ne 1 -or (LocalPath $disks[0].Path) -ine $os -or $os -ieq $db -or (Test-Path -LiteralPath $db)){throw 'Unexpected disk configuration.'}
 $vhd=Get-VHD -Path $os
 if($vhd.ParentPath){throw 'Differencing disk not supported.'}
 }
 foreach($other in @(Get-VM | Where-Object {$_.Name -ne $name})){
  foreach($disk in @(Get-VMHardDiskDrive -VM $other)){if($disk.Path -ieq $os){throw 'OS disk attached to another VM.'}}
  if($other.Path -and ($other.Path -ieq $dir -or $other.Path.StartsWith($dir+'\',[StringComparison]::OrdinalIgnoreCase))){throw 'Another VM uses configuration directory.'}
 }
 # Do not move a shared or ancestor directory. Only the named VM directory.
 if((Split-Path $dir -Leaf) -ine $name -or $os.StartsWith($dir+'\',[StringComparison]::OrdinalIgnoreCase) -or $vr.StartsWith($dir+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Unsafe configuration directory.'}
 $tag='.failed-'+[DateTime]::UtcNow.ToString('yyyyMMddHHmmss')+'-'+[guid]::NewGuid().ToString('N')
 Write-Host "VM: $name; OS disk to permanently delete: $os"
 if((Read-Host "Type DELETE $name to permanently remove failed VM and OS disk") -cne "DELETE $name"){throw 'Cancelled.'}
 # Preserve local verification record before unregistering. No recursive deletion.
 Copy-Item -LiteralPath $vp -Destination ($vp+$tag) -ErrorAction Stop
 if($vm){Remove-VM -VM $vm -Force; Remove-Item -LiteralPath $os -Force}
 if(Test-Path -LiteralPath $dir){
  # Walk only ordinary directories; reject files and reparse points.
  function Remove-EmptyTree([string]$p){
   $null=LocalPath $p
   foreach($entry in @(Get-ChildItem -LiteralPath $p -Force)){
    if(!$entry.PSIsContainer -or ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Unexpected file or reparse point; stop for review.'}
    Remove-EmptyTree $entry.FullName
   }
   if(@(Get-ChildItem -LiteralPath $p -Force).Count){throw 'Directory not empty.'}
   Remove-Item -LiteralPath $p
  }
  Remove-EmptyTree $dir
 }
 if((Test-Path -LiteralPath $os) -or (Test-Path -LiteralPath $dir) -or @(Get-VM | Where-Object Name -eq $name).Count){throw 'Removal verification failed.'}
 $ready=Join-Path $vr 'Verification\InstallationReadinessVerification.json'
 if(Test-Path -LiteralPath $ready){Move-Item -LiteralPath $ready -Destination ($ready+$tag)}
 Write-Host 'RESET PASS - failed VM and OS disk removed; installation configuration retained.'
}finally{if($lock){$lock.Dispose()}}
