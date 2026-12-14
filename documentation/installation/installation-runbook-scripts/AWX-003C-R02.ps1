#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Complete a previously installed disposable Ubuntu VM without manual Hyper-V media operations.
.DESCRIPTION
 Requires explicit confirmation of successful installer completion. Never forces power off.
 Validates recorded VM identity, disk and installation media before changes.
#>
[CmdletBinding()]
param([string]$ConfigurationPath,[ValidateRange(30,900)][int]$ShutdownTimeoutSeconds=180)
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
function ReadJson([string]$p){Get-Content -LiteralPath (LocalPath $p) -Raw | ConvertFrom-Json}
function Digest([string]$p){(Get-FileHash -LiteralPath (LocalPath $p) -Algorithm SHA256).Hash}
function Confirm([string]$prompt){if((Read-Host "$prompt (Y/N)") -ine 'Y'){throw 'Cancelled by customer.'}}
Write-Host '=== BEGIN AWX-003C R02 ==='
try {
 Import-Module Hyper-V
 if(!$ConfigurationPath){
  $p=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','Process')
  $u=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','User')
  if($p -and $u -and $p -ine $u){throw 'Conflicting configuration pointers.'}
  $ConfigurationPath=if($p){$p}else{$u}
 }
 if(!$ConfigurationPath){throw 'Installation configuration pointer missing.'}
 $base=ReadJson $ConfigurationPath
 $name=[string]$base.VMName
 if($name -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$'){throw 'Invalid VM name.'}
 $root=LocalPath $base.InstallationRoot
 $vr=Join-Path $root "VirtualMachines\$name"
 $cd=Join-Path $vr 'Configuration'
 if((LocalPath $ConfigurationPath) -ine (Join-Path $cd 'InstallationConfiguration.json')){throw 'Configuration pointer mismatch.'}
 $lock=[IO.File]::Open((LocalPath (Join-Path $cd '.prepare.lock')),'OpenOrCreate','ReadWrite','None')
 $cp=Join-Path $cd 'VMConfiguration.json'
 $cfg=ReadJson $cp
 $record=ReadJson (Join-Path $vr 'Verification\VMPreparationVerification.json')
 $ready=ReadJson (Join-Path $vr 'Verification\InstallationReadinessVerification.json')
 $vm=Get-VM -Name $name
 if($cfg.VMName -cne $name -or $record.VMName -cne $name -or $ready.VMName -cne $name -or $record.VMId -ne $vm.Id.ToString() -or $record.ConfigurationSHA256 -cne (Digest $cp) -or $ready.ConfigurationSHA256 -cne $record.ConfigurationSHA256 -or $record.Status -ne 'INSTALLATION_STARTED'){throw 'Installation identity mismatch.'}
 $iso=Join-Path $root 'Ubuntu\24.04.5\Original\ubuntu-24.04.5-live-server-amd64.iso'
 $seed=Join-Path $vr "Seed\seed-$name.iso"
 if((Digest $iso) -cne $record.OriginalIsoSHA256 -or (Digest $seed) -cne $record.SeedIsoSHA256){throw 'Installation ISO integrity mismatch.'}
 function Assert-VM {
  $current=Get-VM -Name $name
  if($current.Id -ne $vm.Id -or $current.Generation -ne 2 -or @(Get-VMSnapshot -VM $current).Count){throw 'VM identity, generation or checkpoint mismatch.'}
  $disks=@(Get-VMHardDiskDrive -VM $current)
  if($disks.Count -ne 1 -or $disks[0].Path -ine $cfg.Storage.OSDiskPath){throw 'Unexpected disk configuration.'}
  $media=@(Get-VMDvdDrive -VM $current)
  if($media.Count -ne 2 -or @($media | Where-Object {$_.Path -and $_.Path -notin @($iso,$seed)}).Count){throw 'Unexpected DVD configuration.'}
  if((Get-VMFirmware -VM $current).SecureBoot -ne 'On'){throw 'Secure Boot must remain enabled.'}
 }
 Assert-VM
 if($vm.State -notin @('Running','Off')){throw 'VM must be Running or Off.'}
 Write-Host "Target: $name; recorded VM identity and media: PASS"
 Confirm 'Ubuntu installer completed successfully and no installation writes remain; authorize graceful shutdown, ISO detachment, disk boot and restart'
 $before=(Get-VM -Name $name).State
 if($before -eq 'Running'){
  # Hyper-V guest shutdown integration; never use TurnOff or Force.
  Stop-VM -VM $vm -Confirm:$false
  $deadline=[DateTime]::UtcNow.AddSeconds($ShutdownTimeoutSeconds)
  while((Get-VM -Name $name).State -ne 'Off'){
   if([DateTime]::UtcNow -ge $deadline){throw 'Graceful shutdown timeout; media unchanged.'}
   Start-Sleep -Seconds 2
  }
 }
 Assert-VM
 if((Get-VM -Name $name).State -ne 'Off'){throw 'VM is not Off.'}
 foreach($drive in @(Get-VMDvdDrive -VMName $name | Where-Object {$_.Path})){
  Set-VMDvdDrive -VMDvdDrive $drive -Path $null
 }
 # Hyper-V may expose stale media state immediately after Set-VMDvdDrive.
 $deadline=[DateTime]::UtcNow.AddSeconds(60)
 do {
  $media=@(Get-VMDvdDrive -VMName $name)
  $pending=@($media | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_.Path) -or [string]$_.DvdMediaType -ne 'None' })
  if($media.Count -eq 2 -and $pending.Count -eq 0){break}
  if([DateTime]::UtcNow -ge $deadline){throw 'Media detachment verification timed out; VM remains Off.'}
  Start-Sleep -Seconds 2
 } while($true)
 foreach($drive in $media){Write-Host "DVD controller $($drive.ControllerNumber), location $($drive.ControllerLocation): PASS - media detached"}
 $disk=Get-VMHardDiskDrive -VMName $name
 Set-VMFirmware -VMName $name -FirstBootDevice $disk
 Assert-VM
 Start-VM -Name $name
 if((Get-VM -Name $name).State -ne 'Running'){throw 'VM did not start.'}
 $status='READY_FOR_VERIFICATION'
 Write-Host 'Media detached; OS disk first; VM started. Guest boot and SSH still require AWX-003V verification.'
} finally {
 if($lock){$lock.Dispose()}
 Write-Host "=== END AWX-003C R02 | $status ==="
}
