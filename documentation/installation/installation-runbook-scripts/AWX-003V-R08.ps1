#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Verify the installed Ubuntu VM before AWX-004.
.DESCRIPTION
 Read-only probes. Native SSH prompts for credentials; installation-scoped host
 trust established before authentication. Writes local verification evidence. No automatic restart.
#>
param([string]$ConfigurationPath)
$ErrorActionPreference='Stop'
$rows=New-Object 'System.Collections.Generic.List[object]'
$report=$null
$status='FAIL'
$executionError=$null
$trustOutcome='NOT TESTED'
function Result($id,$description,$expected,$actual,$state,$diagnostic='',$action='Resolve this check before continuing.',[switch]$Quiet){
 $rows.Add([pscustomobject]@{Id=$id;Name=$description;Expected=$expected;Observed=$actual;Status=$state;Diagnostic=$diagnostic;Action=$action})
 if($Quiet){return}
 Write-Host "$id $state - $description"
 if($state -ne 'PASS'){Write-Host "  Expected: $expected; observed: $actual.  $action"}
}
function Check($id,$description,$expected,[scriptblock]$probe){
 try{$actual=& $probe;$state=if([string]$actual -ceq [string]$expected){'PASS'}else{'FAIL'};Result $id $description $expected $actual $state}
 catch{Result $id $description $expected 'Probe unavailable' 'NOT TESTED' $_.Exception.Message 'Inspect the diagnostic in the local JSON report and verify Hyper-V access.'}
}
# Missing or malformed measurements cannot satisfy a capacity gate.
function Check-Minimum($id,$description,[long]$minimum,$observed,$unit,$action){
 $n=[long]0
 if([string]$observed -notmatch '^\d+$' -or ![long]::TryParse([string]$observed,[ref]$n)){
  Result $id $description ">= $minimum $unit" 'Measurement unavailable or malformed' 'NOT TESTED' '' $action
  return
 }
 $state=if($n -ge $minimum){'PASS'}else{'FAIL'}
 Result $id $description ">= $minimum $unit" "$n $unit" $state '' $action
}
function ReadJson($p){Get-Content -LiteralPath $p -Raw | ConvertFrom-Json}
Write-Host '=== BEGIN AWX-003V R08 ==='
try{
 Import-Module Hyper-V
 if(!$ConfigurationPath){
 $p=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','Process')
 $u=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','User')
 if($p -and $u -and $p -ine $u){throw 'Conflicting configuration pointers.'}
 $ConfigurationPath=if($p){$p}else{$u}
 }
 if(!$ConfigurationPath){$ConfigurationPath=Read-Host 'Full path to InstallationConfiguration.json'}
 $b=ReadJson $ConfigurationPath
 $name=[string]$b.VMName
 if($b.SchemaVersion -ne '1.0' -or $name -cnotmatch '^[a-z0-9][a-z0-9-]{0,62}$' -or $b.InstallationRoot -notmatch '^[A-Za-z]:\\'){throw 'Invalid installation identity.'}
 $root=Join-Path $b.InstallationRoot "VirtualMachines\$name"
 if([IO.Path]::GetFullPath($ConfigurationPath) -ine (Join-Path $root 'Configuration\InstallationConfiguration.json')){throw 'Configuration pointer mismatch.'}
 $cp=Join-Path $root 'Configuration\VMConfiguration.json'
 $vd=Join-Path $root 'Verification'
 $c=ReadJson $cp
 $r=ReadJson (Join-Path $vd 'InstallationReadinessVerification.json')
 $p=ReadJson (Join-Path $vd 'VMPreparationVerification.json')
 $vm=Get-VM -Name $name
 $hash=(Get-FileHash -LiteralPath $cp -Algorithm SHA256).Hash
 $ok=$c.VMName -ceq $name -and $r.VMName -ceq $name -and $p.VMName -ceq $name -and $r.Revision -ceq 'R11' -and $r.Status -eq 'READY_FOR_INSTALLATION' -and $p.Revision -ceq 'R09' -and $p.Status -eq 'INSTALLATION_STARTED' -and $r.ConfigurationSHA256 -eq $hash -and $p.ConfigurationSHA256 -eq $hash -and $p.VMId -eq $vm.Id.ToString()
 Check VM-V01 'Installation identity and configuration integrity' True {$ok}
 if(!$ok){throw 'Fresh-install R11 readiness/R09 preparation or installation identity mismatch. Prior verification evidence is not overwritten.'}
 # Do not replace historical verification evidence when the new lineage is not established.
 $report=Join-Path $vd 'VMInstallationVerification.json'
 $v=$c.VirtualMachine;$s=$c.Storage;$n=$c.Network
 if($vm.State -eq 'Running'){Result VM-V02 'VM running' Running Running PASS}
 else{Result VM-V02 'VM running' Running ([string]$vm.State) 'REVIEW REQUIRED' '' 'Start the VM, wait for Ubuntu to finish booting, and rerun verification.'}
 Check VM-V03 'VM generation' $v.Generation {$vm.Generation}
 Check VM-V04 'Processor count' $v.ProcessorCount {$vm.ProcessorCount}
 Check VM-V05 'Startup memory GiB' $v.StartupMemoryGiB {$vm.MemoryStartup/1GB}
 Check VM-V06 'Dynamic memory' $v.DynamicMemoryEnabled {$vm.DynamicMemoryEnabled}
 Check VM-V07 'Automatic checkpoints' $v.AutomaticCheckpointsEnabled {$vm.AutomaticCheckpointsEnabled}
 Check VM-V08 'Secure Boot and template' True {$f=Get-VMFirmware -VMName $name;$f.SecureBoot -eq 'On' -and $f.SecureBootTemplate -eq $v.SecureBootTemplate}
 Check VM-V09 'OS disk path, size and allocation' True {$d=@(Get-VMHardDiskDrive -VMName $name);if($d.Count -ne 1 -or $d[0].Path -ine $s.OSDiskPath){return $false};$h=Get-VHD -Path $d[0].Path;$h.Size -eq ($s.OSDiskCapacityGiB*1GB) -and $h.VhdType -eq 'Dynamic' -and !$h.ParentPath}
 Check VM-V10 'Database disk absent' False {Test-Path -LiteralPath $s.DatabaseDiskPath}
 Check VM-V11 'External switch' True {$a=@(Get-VMNetworkAdapter -VMName $name);$a.Count -eq 1 -and $a[0].SwitchName -eq $n.VirtualSwitchName -and (Get-VMSwitch -Name $n.VirtualSwitchName).SwitchType -eq 'External'}
 Check VM-V12 'Static MAC address' True {$a=@(Get-VMNetworkAdapter -VMName $name);$a.Count -eq 1 -and $a[0].MacAddress -eq $n.MacAddress -and !$a[0].DynamicMacAddressEnabled}
 Check VM-V13 'Installation media detached' 0 {@(Get-VMDvdDrive -VMName $name | Where-Object Path).Count}
 if($vm.State -ne 'Running'){Write-Host 'Ubuntu verification skipped: the VM is not running. No installation failure has been established.';return}
 # Resolve the SSH destination without guessing a DHCP address.
 $ip=[string]$n.IPv4Address
 if($n.Mode -eq 'DHCP'){
 $ips=@((Get-VMNetworkAdapter -VMName $name).IPAddresses | Where-Object {$_ -match '^\d+\.\d+\.\d+\.\d+$' -and $_ -notmatch '^(169\.254\.|127\.)'})
 if($ips.Count -ne 1){throw 'Cannot determine unique DHCP address.'};$ip=$ips[0]
 }
 $parsed=$null
 if(![Net.IPAddress]::TryParse($ip,[ref]$parsed) -or $parsed.AddressFamily -ne 'InterNetwork' -or $c.Ubuntu.Username -cnotmatch '^[a-z_][a-z0-9_-]*$'){throw 'Invalid SSH destination.'}
 # Verify host context before permitting native trust authorization.
 if(@($rows | Where-Object Status -ne 'PASS').Count){throw 'Resolve Hyper-V verification findings before SSH trust.'}
 $alias='awx-'+$vm.Id.ToString()
 $trustFile=Join-Path $vd ($alias+'.known_hosts')
 $newTrust=!(Test-Path -LiteralPath $trustFile)
 if(!$newTrust){
  $item=Get-Item -LiteralPath $trustFile -Force
  if($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Unsafe SSH trust record.'}
  $record=(Get-Content -LiteralPath $trustFile -Raw).Trim()
  if($record -cnotmatch ('^'+[regex]::Escape($alias)+' ssh-ed25519 [A-Za-z0-9+/]+={0,2}$')){throw 'Invalid scoped trust record. Do not delete it to bypass verification.'}
  $trustOutcome='EXISTING TRUST'
 }else{
  $trustOutcome='NEW IDENTITY PENDING'
  Write-Host 'New installation-specific SSH identity. Server identity is separate from your password or personal key.'
  Write-Host 'Verified Hyper-V context does not independently authenticate the network server.'
  Write-Host 'Accept the native SSH prompt only on a trusted local network when this installation is expected; otherwise answer no.'
 }
 $strict=if($newTrust){'ask'}else{'yes'}
 $ssh=(Get-Command ssh.exe -CommandType Application).Source
 $a=@('-F','NUL','-o',('UserKnownHostsFile="'+($trustFile.Replace('\','/'))+'"'),'-o','GlobalKnownHostsFile=NUL','-o',"HostKeyAlias=$alias",'-o','HostKeyAlgorithms=ssh-ed25519','-o','UpdateHostKeys=no','-o','CheckHostIP=no','-o','HashKnownHosts=no','-o',"StrictHostKeyChecking=$strict",'-o','ConnectTimeout=15','-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
 if($c.SSH.Mode -eq 'Password'){$a+=@('-o','PreferredAuthentications=password','-o','PubkeyAuthentication=no')}
 elseif($c.SSH.Mode -eq 'Key'){
  $key=[string]$c.SSH.PrivateKeyPath
  if(!$key){$key=Read-Host 'Path to matching SSH private key (legacy configuration)'}
  if($key -notmatch '^[A-Za-z]:\\' -or !(Test-Path -LiteralPath $key -PathType Leaf)){throw 'Configured private key missing. Restore the matching key at its configured path.'}
  $item=Get-Item -LiteralPath $key -Force
  if($item.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Private key reparse point not supported.'}
  $acl=Get-Acl -LiteralPath $key
  $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
  if($acl.GetOwner([Security.Principal.SecurityIdentifier]).Value -ne $sid){throw 'Private key owner mismatch.'}
  foreach($rule in $acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])){
   if($rule.AccessControlType -eq 'Allow' -and $rule.IdentityReference.Value -notin @($sid,'S-1-5-18','S-1-5-32-544')){throw 'Private key permissions are too broad.'}
  }
  Write-Host 'Using configured private key; enter its passphrase at native prompts if requested.'
  $a+=@('-i',$key,'-o','IdentitiesOnly=yes','-o','PreferredAuthentications=publickey','-o','PasswordAuthentication=no','-o','KbdInteractiveAuthentication=no')
 }
 else{throw 'Unsupported SSH mode.'}
 $target="$($c.Ubuntu.Username)@$ip"
 Write-Host 'Enter credentials only at native SSH prompts. Review native SSH trust prompts before entering credentials.'
 # Fixed shell source; no customer values are interpolated into guest commands.
 $probe=@'
export LC_ALL=C
printf 'user=%s\n' "$(id -un)"
printf 'host=%s\n' "$(hostname)"
. /etc/os-release
printf 'release=%s\n' "$VERSION"
printf 'virt=%s\n' "$(systemd-detect-virt)"
printf 'arch=%s\n' "$(uname -m)"
printf 'ipv4=%s\n' "$(ip -o -4 addr show scope global | awk '{print $4}' | paste -sd,)"
printf 'gateway=%s\n' "$(ip -4 route show default | awk '{print $3}' | paste -sd,)"
printf 'dns=%s\n' "$(resolvectl dns | sed -n 's/^Link .*: //p' | paste -sd,)"
if resolvectl query ubuntu.com >/dev/null 2>&1; then echo dnsok=yes; else echo dnsok=no; fi
printf 'root=%s\n' "$(findmnt -n -o FSTYPE /)"
printf 'rootopts=%s\n' "$(findmnt -n -o OPTIONS /)"
printf 'rootsource=%s\n' "$(findmnt -n -o SOURCE /)"
printf 'disks=%s\n' "$(lsblk -dnbo TYPE,SIZE | awk '$1=="disk"{print $2}' | paste -sd,)"
printf 'ssh=%s\n' "$(systemctl is-active ssh.service)"
printf 'socket=%s\n' "$(systemctl is-active ssh.socket)"
printf 'secure=%s\n' "$(mokutil --sb-state 2>/dev/null | head -1)"
printf 'cloud=%s\n' "$(cloud-init status 2>/dev/null | head -1)"
if test -f /etc/cloud/cloud-init.disabled; then echo marker=yes; else echo marker=no; fi
printf 'efi=%s\n' "$(findmnt -n -o FSTYPE /boot/efi)"
printf 'cpucount=%s\n' "$(getconf _NPROCESSORS_ONLN)"
printf 'memtotal=%s\n' "$(awk '$1 == "MemTotal:" {print $2}' /proc/meminfo)"
printf 'rootfree=%s\n' "$(df -B1 --output=avail / | awk 'NR == 2 {print $1}')"
'@
 # Encode the fixed probe to avoid Windows native argument quoting problems.
 $encoded=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($probe.Replace([string][char]13,'')))
 # Keep native stderr attached to the console so trust and password prompts
 # remain visible. Capture stdout only; SSH diagnostics are displayed directly.
 $savedPreference=$ErrorActionPreference
 try{
  $ErrorActionPreference='Continue'
  $lines=@(& $ssh @a $target "echo $encoded | base64 -d | bash")
  $sshExit=$LASTEXITCODE
 }finally{$ErrorActionPreference=$savedPreference}
 $diagnostic="Native SSH exit code: $sshExit. See console diagnostics."
 if($sshExit -eq 0){
  if(!(Test-Path -LiteralPath $trustFile -PathType Leaf)){throw 'SSH trust record missing after successful connection.'}
  $record=(Get-Content -LiteralPath $trustFile -Raw).Trim()
  if($record -cnotmatch ('^'+[regex]::Escape($alias)+' ssh-ed25519 [A-Za-z0-9+/]+={0,2}$')){throw 'Unexpected scoped trust record format.'}
  $trustOutcome=if($newTrust){'AUTHORIZED FIRST USE'}else{'EXISTING TRUST'}
  Write-Host "SSH trust: $trustOutcome"
  # All subsequent connections must use strict checking, even on first use.
  $a=@($a | ForEach-Object {if($_ -eq 'StrictHostKeyChecking=ask'){'StrictHostKeyChecking=yes'}else{$_}})
 }
 if($sshExit -ne 0){
  $reason='SSH connection or authorization unsuccessful.'
  $action='Review native SSH console diagnostics. If identity changed unexpectedly, stop and independently verify the fingerprint using the runbook. Never delete trust to bypass verification.'
  $trustOutcome='CONNECTION NOT VERIFIED'
  Result OS-V01 'SSH login' Successful $reason FAIL $diagnostic $action
  throw $reason
 }
 Result OS-V01 'SSH login' Successful Successful PASS
 $g=@{}
 foreach($line in $lines){if($line -match '^([a-z0-9]+)=(.*)$'){$g[$Matches[1]]=$Matches[2]}}
 Check OS-V02 'Ubuntu release' "$($c.UbuntuVersion) LTS (Noble Numbat)" {$g.release}
 Check OS-V03 'Hostname' $c.Ubuntu.Hostname {$g.host}
 Check OS-V04 'Installation account' $c.Ubuntu.Username {$g.user}
 Write-Host 'Administrative access check: enter password if requested.'
 & $ssh @a '-t' $target 'sudo -v'
 $exitCode=$LASTEXITCODE
 Check OS-V05 'Administrative access' 0 {$exitCode}
 Check OS-V06 'Hyper-V x86-64 guest' 'microsoft/x86_64' {"$($g.virt)/$($g.arch)"}
 if($n.Mode -eq 'Static'){
 Check OS-V07 'Static IPv4 and prefix' "$ip/$($n.PrefixLength)" {$g.ipv4}
 Check OS-V08 'Gateway' $n.Gateway {$g.gateway}
 Check OS-V09 'DNS servers' (($n.DnsServers | Sort-Object) -join ',') {((($g.dns -split '[ ,]+') | Where-Object {$_} | Sort-Object) -join ',')}
 }else{
 Check OS-V07 'DHCP address present' True {@(($g.ipv4 -split ',') -match "^$([regex]::Escape($ip))/").Count -gt 0}
 Check OS-V08 'DHCP gateway present' True {![string]::IsNullOrWhiteSpace($g.gateway)}
 Check OS-V09 'DHCP DNS present' True {![string]::IsNullOrWhiteSpace($g.dns)}
 }
 Check OS-V10 'DNS resolution' yes {$g.dnsok}
 Check OS-V11 'OS disk and EFI partition' True {$g.disks -eq [string]($s.OSDiskCapacityGiB*1GB) -and $g.efi -eq 'vfat'}
 Check OS-V12 'Root filesystem ext4 read/write' True {$g.root -eq 'ext4' -and ($g.rootopts -split ',') -contains 'rw'}
 Check OS-V13 'SSH service or socket active' True {$g.ssh -eq 'active' -or $g.socket -eq 'active'}
 Check OS-V14 'Guest Secure Boot' 'SecureBoot enabled' {$g.secure}
 if($g.cloud -eq 'status: disabled' -and $g.marker -eq 'yes'){Result OS-V15 'Cloud-init installed state' 'Disabled by marker or done' 'Disabled by marker' PASS}
 elseif($g.cloud -eq 'status: done'){Result OS-V15 'Cloud-init installed state' 'Disabled by marker or done' Done PASS}
 else{Result OS-V15 'Cloud-init installed state' 'Disabled by marker or done' $g.cloud 'REVIEW REQUIRED'}
 # Historical restart cannot be inferred from a current boot alone.
 $bootOk=$g.rootsource -match '^/dev/' -and @(Get-VMDvdDrive -VMName $name | Where-Object Path).Count -eq 0
 if($bootOk -and (Read-Host 'Restarted after detaching both ISOs and successfully reconnected (Y/N)') -ieq 'Y'){Result OS-V16 'Installed disk boot and restart' 'Disk boot and confirmed restart' 'Observed disk boot; customer confirmed restart' PASS}
 else{Result OS-V16 'Installed disk boot and restart' 'Disk boot and confirmed restart' 'Insufficient evidence' 'REVIEW REQUIRED'}
 # Initial capacity check; downstream stage checks remain authoritative for capacity then available.
 Check-Minimum OS-V17 'Guest online logical processors' 4 $g.cpucount 'CPU' 'Review selected virtual processor allocation and rerun verification.'
 Check-Minimum OS-V18 'Guest-visible total memory' 8388608 $g.memtotal 'KiB' 'Review startup memory allocation; 12 GiB is recommended, not mandatory.'
 Check-Minimum OS-V19 'Root filesystem available space' 16106127360 $g.rootfree 'bytes' 'Review OS filesystem and selected disk capacity; no automatic resizing is performed.'
}catch{$executionError=$_.Exception.Message;Write-Host "Verification interrupted: $executionError"}
finally{
 foreach($id in @((1..13 | ForEach-Object {'VM-V{0:D2}' -f $_}))+@((1..19 | ForEach-Object {'OS-V{0:D2}' -f $_}))){
 if($id -notin @($rows | ForEach-Object Id)){Result $id 'Dependent verification' Completed Blocked 'NOT TESTED' '' 'Resolve the blocking prerequisite and rerun.' -Quiet}
 }
 $bad=@($rows | Where-Object Status -eq 'FAIL').Count
 $pending=@($rows | Where-Object {$_.Status -notin @('PASS','FAIL','NOT APPLICABLE')}).Count
 $status=if($bad){'FAIL'}elseif($pending -or $executionError){'REVIEW REQUIRED'}else{'PASS'}
 $blocked=@($rows | Where-Object { $_.Status -eq 'NOT TESTED' -and [string]$_.Observed -ceq 'Blocked' }).Count
 if($blocked){Write-Host "Dependent checks not tested: $blocked"}
 try{
 if(!$report){throw 'Evidence path unavailable.'}
 [ordered]@{Revision='R08';VMName=$name;SSHTrustOutcome=$trustOutcome;ExecutionError=$executionError;TimestampUtc=[DateTime]::UtcNow.ToString('o');Status=$status;Results=@($rows.ToArray())} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $report -Encoding UTF8
 }catch{$status='FAIL';Write-Host 'Evidence write failed; do not proceed.'}
 Write-Host "Passed: $(@($rows | Where-Object Status -eq 'PASS').Count); Failed: $bad; Unresolved: $pending"
 if($status -eq 'PASS'){Write-Host 'Installation verified. Proceed to AWX-004.'}else{Write-Host 'Do not proceed to AWX-004. Resolve outstanding checks.'}
 Write-Host "=== END AWX-003V R08 | $status ==="
}
# Ordinary verification outcomes are reported without a PowerShell exception.
# The caller must inspect the final status and JSON before proceeding.
