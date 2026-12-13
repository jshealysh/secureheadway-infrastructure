#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Verify the installed Ubuntu VM before AWX-004.
.DESCRIPTION
 Read-only probes. Native SSH prompts for credentials; existing trusted host
 key established in an installation-scoped trust file. Writes local verification evidence. No automatic restart.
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
function ReadJson($p){Get-Content -LiteralPath $p -Raw | ConvertFrom-Json}
Write-Host '=== BEGIN AWX-003V R04 ==='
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
 $report=Join-Path $vd 'VMInstallationVerification.json'
 $c=ReadJson $cp
 $r=ReadJson (Join-Path $vd 'InstallationReadinessVerification.json')
 $p=ReadJson (Join-Path $vd 'VMPreparationVerification.json')
 $vm=Get-VM -Name $name
 $hash=(Get-FileHash -LiteralPath $cp -Algorithm SHA256).Hash
 $ok=$c.VMName -ceq $name -and $r.VMName -ceq $name -and $p.VMName -ceq $name -and $r.Revision -eq 'R08' -and $r.Status -eq 'READY_FOR_INSTALLATION' -and $p.Revision -eq 'R06' -and $p.Status -eq 'INSTALLATION_STARTED' -and $r.ConfigurationSHA256 -eq $hash -and $p.ConfigurationSHA256 -eq $hash -and $p.VMId -eq $vm.Id.ToString()
 Check VM-V01 'Installation identity and configuration integrity' True {$ok}
 if(!$ok){throw 'Installation identity mismatch.'}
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
 # Do not solicit credentials or trust a server when host-side checks failed.
 if(@($rows | Where-Object Status -ne 'PASS').Count){throw 'Resolve Hyper-V verification findings before establishing SSH trust.'}
 # Each verified Hyper-V VM ID has its own trust record. A new VM ID after
 # guarded recreation is a new trust context, not permission to overwrite
 # an existing identity. Never modify the customer's general known_hosts.
 $alias='awx-'+$vm.Id.ToString()
 $trustFile=Join-Path $vd ($alias+'.known_hosts')
 $scan=(Get-Command ssh-keyscan.exe -CommandType Application).Source
 $savedPreference=$ErrorActionPreference
 try{
  $ErrorActionPreference='Continue'
  $scanLines=@(& $scan -T 10 -t ed25519 $ip 2>$null)
  $scanExit=$LASTEXITCODE
 }finally{$ErrorActionPreference=$savedPreference}
 $keys=@($scanLines | ForEach-Object {if([string]$_ -match '^\S+\s+ssh-ed25519\s+([A-Za-z0-9+/]+={0,2})
 $a=@('-F','NUL','-o',('UserKnownHostsFile="'+($trustFile.Replace('\','/'))+'"'),'-o','GlobalKnownHostsFile=NUL','-o',"HostKeyAlias=$alias",'-o','HostKeyAlgorithms=ssh-ed25519','-o','UpdateHostKeys=no','-o','CheckHostIP=no','-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=15','-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
 if($c.SSH.Mode -eq 'Password'){$a+=@('-o','PreferredAuthentications=password','-o','PubkeyAuthentication=no')}
 elseif($c.SSH.Mode -eq 'Key'){$key=Read-Host 'Path to matching SSH private key';if(!(Test-Path -LiteralPath $key -PathType Leaf)){throw 'Private key not found.'};$a+=@('-i',$key,'-o','IdentitiesOnly=yes','-o','PreferredAuthentications=publickey')}
 else{throw 'Unsupported SSH mode.'}
 $target="$($c.Ubuntu.Username)@$ip"
 Write-Host 'Enter credentials only at native SSH prompts. Server identity is pinned to the installation trust record.'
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
'@
 # Encode the fixed probe to avoid Windows native argument quoting problems.
 $encoded=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($probe.Replace([string][char]13,'')))
 # Capture native SSH diagnostics separately from guest data. Keep password prompts
 # on the console: OpenSSH reads credentials from the terminal, not this file.
 $errFile=[IO.Path]::GetTempFileName()
 try{
  $savedPreference=$ErrorActionPreference
  try{
   $ErrorActionPreference="Continue"
   $lines=@(& $ssh @a $target "echo $encoded | base64 -d | bash" 2> $errFile)
   $sshExit=$LASTEXITCODE
  }finally{$ErrorActionPreference=$savedPreference}
  $diagnostic=Get-Content -LiteralPath $errFile -Raw
 }finally{Remove-Item -LiteralPath $errFile -Force}
 if($sshExit -ne 0){
  $reason='SSH connection or remote command failed.'
  $action='Check VM console, network connectivity and SSH service.'
  if($diagnostic -match 'REMOTE HOST IDENTIFICATION HAS CHANGED|Offending .* key'){
   $reason='SSH server identity changed.'
   $action='Rerun verification; independently verify any unexpected identity change. Do not modify general known_hosts.'
  }elseif($diagnostic -match 'No .* host key is known|Host key verification failed'){
   $reason='SSH server identity is not trusted.'
   $action='Inspect the installation-specific trust record and rerun. Never disable strict checking.'
  }elseif($diagnostic -match 'Permission denied|Authentication failed'){
   $reason='SSH authentication failed.'
   $action='Verify the configured username and password or matching private key.'
  }elseif($diagnostic -match 'timed out|Connection refused|No route to host|Network is unreachable'){
   $reason='SSH network connection failed.'
   $action='Check guest address, network connectivity and SSH service.'
  }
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
}catch{$executionError=$_.Exception.Message;Write-Host "Verification interrupted: $executionError"}
finally{
 foreach($id in @((1..13 | ForEach-Object {'VM-V{0:D2}' -f $_}))+@((1..16 | ForEach-Object {'OS-V{0:D2}' -f $_}))){
 if($id -notin @($rows | ForEach-Object Id)){Result $id 'Dependent verification' Completed Blocked 'NOT TESTED' '' 'Resolve the blocking prerequisite and rerun.' -Quiet}
 }
 $bad=@($rows | Where-Object Status -eq 'FAIL').Count
 $pending=@($rows | Where-Object {$_.Status -notin @('PASS','FAIL','NOT APPLICABLE')}).Count
 $status=if($bad){'FAIL'}elseif($pending -or $executionError){'REVIEW REQUIRED'}else{'PASS'}
 $blocked=@($rows | Where-Object { $_.Status -eq 'NOT TESTED' -and [string]$_.Observed -ceq 'Blocked' }).Count
 if($blocked){Write-Host "Dependent checks not tested: $blocked"}
 try{
 if(!$report){throw 'Evidence path unavailable.'}
 [ordered]@{Revision='R04';VMName=$name;SSHTrustOutcome=$trustOutcome;ExecutionError=$executionError;TimestampUtc=[DateTime]::UtcNow.ToString('o');Status=$status;Results=@($rows.ToArray())} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $report -Encoding UTF8
 }catch{$status='FAIL';Write-Host 'Evidence write failed; do not proceed.'}
 Write-Host "Passed: $(@($rows | Where-Object Status -eq 'PASS').Count); Failed: $bad; Unresolved: $pending"
 if($status -eq 'PASS'){Write-Host 'Installation verified. Proceed to AWX-004.'}else{Write-Host 'Do not proceed to AWX-004. Resolve outstanding checks.'}
 Write-Host "=== END AWX-003V R04 | $status ==="
}
# Ordinary verification outcomes are reported without a PowerShell exception.
# The caller must inspect the final status and JSON before proceeding.
){$Matches[1]}} | Sort-Object -Unique)
 if($scanExit -ne 0 -or $keys.Count -ne 1){$trustOutcome='SCAN FAILED';throw 'Cannot obtain a unique SSH server identity. Check Ubuntu SSH service and network.'}
 $blob=[Convert]::FromBase64String($keys[0])
 $sha=[Security.Cryptography.SHA256]::Create()
 try{$fingerprint='SHA256:'+([Convert]::ToBase64String($sha.ComputeHash($blob))).TrimEnd('=')}finally{$sha.Dispose()}
 $candidate="$alias ssh-ed25519 $($keys[0])"
 $exists=Test-Path -LiteralPath $trustFile
 if($exists){
  $item=Get-Item -LiteralPath $trustFile -Force
  if($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Unsafe SSH trust record.'}
  $old=(Get-Content -LiteralPath $trustFile -Raw).Trim()
  if($old -ceq $candidate){$trustOutcome='EXISTING TRUST';Write-Host 'SSH server identity: previously trusted.'}
  else{
   $trustOutcome='UNEXPECTED CHANGE'
   Write-Host 'WARNING: SSH identity changed for the same Hyper-V VM. Do not enter SSH credentials.'
   Write-Host "Presented fingerprint: $fingerprint"
   Write-Host 'Independently verify using the VM console: sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub'
   if((Read-Host 'Enter independently verified fingerprint (or press Enter to stop)') -cne $fingerprint){throw 'Independent fingerprint verification not completed.'}
   if((Read-Host 'Replace this installation-specific trusted identity (Y/N)') -ine 'Y'){throw 'SSH trust replacement declined.'}
   # Preserve previous identity for audit; replace only the scoped record.
   Copy-Item -LiteralPath $trustFile -Destination ($trustFile+'.'+[guid]::NewGuid().ToString()+'.old')
   $temp=$trustFile+'.'+[guid]::NewGuid().ToString()+'.tmp'
   try{[IO.File]::WriteAllText($temp,$candidate+"`n",[Text.Encoding]::ASCII);[IO.File]::Replace($temp,$trustFile,$null)}finally{if(Test-Path -LiteralPath $temp){Remove-Item -LiteralPath $temp -Force}}
   $trustOutcome='INDEPENDENTLY VERIFIED REPLACEMENT'
  }
 }else{
  $trustOutcome='NEW IDENTITY PENDING'
  Write-Host 'New installation-specific SSH server identity (first use or recreated VM).'
  Write-Host 'Server identity is separate from your password or personal SSH key.'
  Write-Host "VM: $name; address: $ip; fingerprint: $fingerprint"
  Write-Host 'Hyper-V installation context verified. This does not independently authenticate the network server.'
  Write-Host 'Accept only on a trusted local network when you expect this installation. Otherwise decline.'
  if((Read-Host 'Trust this server identity (Y/N)') -ine 'Y'){$trustOutcome='DECLINED';throw 'SSH trust declined; no credentials sent.'}
  # CreateNew prevents overwriting a trust record created by another process.
  $stream=[IO.File]::Open($trustFile,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
  try{$bytes=[Text.Encoding]::ASCII.GetBytes($candidate+[Environment]::NewLine);$stream.Write($bytes,0,$bytes.Length)}finally{$stream.Dispose()}
  $trustOutcome='AUTHORIZED FIRST USE'
 }
 Write-Host "SSH trust: $trustOutcome"
 $ssh=(Get-Command ssh.exe -CommandType Application).Source
 $a=@('-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=15','-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
 if($c.SSH.Mode -eq 'Password'){$a+=@('-o','PreferredAuthentications=password','-o','PubkeyAuthentication=no')}
 elseif($c.SSH.Mode -eq 'Key'){$key=Read-Host 'Path to matching SSH private key';if(!(Test-Path -LiteralPath $key -PathType Leaf)){throw 'Private key not found.'};$a+=@('-i',$key,'-o','IdentitiesOnly=yes','-o','PreferredAuthentications=publickey')}
 else{throw 'Unsupported SSH mode.'}
 $target="$($c.Ubuntu.Username)@$ip"
 Write-Host 'Enter credentials only at native SSH prompts. Host key must already be trusted.'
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
'@
 # Encode the fixed probe to avoid Windows native argument quoting problems.
 $encoded=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($probe.Replace([string][char]13,'')))
 # Capture native SSH diagnostics separately from guest data. Keep password prompts
 # on the console: OpenSSH reads credentials from the terminal, not this file.
 $errFile=[IO.Path]::GetTempFileName()
 try{
  $savedPreference=$ErrorActionPreference
  try{
   $ErrorActionPreference="Continue"
   $lines=@(& $ssh @a $target "echo $encoded | base64 -d | bash" 2> $errFile)
   $sshExit=$LASTEXITCODE
  }finally{$ErrorActionPreference=$savedPreference}
  $diagnostic=Get-Content -LiteralPath $errFile -Raw
 }finally{Remove-Item -LiteralPath $errFile -Force}
 if($sshExit -ne 0){
  $reason='SSH connection or remote command failed.'
  $action='Check VM console, network connectivity and SSH service.'
  if($diagnostic -match 'REMOTE HOST IDENTIFICATION HAS CHANGED|Offending .* key'){
   $reason='SSH server identity changed.'
   $action='Compare the ED25519 fingerprint using the VM console. Only after a match, remove the obsolete host entry and establish trust again using the runbook.'
  }elseif($diagnostic -match 'No .* host key is known|Host key verification failed'){
   $reason='SSH server identity is not trusted.'
   $action='Use the runbook console fingerprint procedure to establish trust. Never disable strict checking.'
  }elseif($diagnostic -match 'Permission denied|Authentication failed'){
   $reason='SSH authentication failed.'
   $action='Verify the configured username and password or matching private key.'
  }elseif($diagnostic -match 'timed out|Connection refused|No route to host|Network is unreachable'){
   $reason='SSH network connection failed.'
   $action='Check guest address, network connectivity and SSH service.'
  }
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
}catch{$executionError=$_.Exception.Message;Write-Host "Verification interrupted: $executionError"}
finally{
 foreach($id in @((1..13 | ForEach-Object {'VM-V{0:D2}' -f $_}))+@((1..16 | ForEach-Object {'OS-V{0:D2}' -f $_}))){
 if($id -notin @($rows | ForEach-Object Id)){Result $id 'Dependent verification' Completed Blocked 'NOT TESTED' '' 'Resolve the blocking prerequisite and rerun.' -Quiet}
 }
 $bad=@($rows | Where-Object Status -eq 'FAIL').Count
 $pending=@($rows | Where-Object {$_.Status -notin @('PASS','FAIL','NOT APPLICABLE')}).Count
 $status=if($bad){'FAIL'}elseif($pending -or $executionError){'REVIEW REQUIRED'}else{'PASS'}
 $blocked=@($rows | Where-Object { $_.Status -eq 'NOT TESTED' -and [string]$_.Observed -ceq 'Blocked' }).Count
 if($blocked){Write-Host "Dependent checks not tested: $blocked"}
 try{
 if(!$report){throw 'Evidence path unavailable.'}
 [ordered]@{Revision='R04';VMName=$name;ExecutionError=$executionError;TimestampUtc=[DateTime]::UtcNow.ToString('o');Status=$status;Results=@($rows.ToArray())} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $report -Encoding UTF8
 }catch{$status='FAIL';Write-Host 'Evidence write failed; do not proceed.'}
 Write-Host "Passed: $(@($rows | Where-Object Status -eq 'PASS').Count); Failed: $bad; Unresolved: $pending"
 if($status -eq 'PASS'){Write-Host 'Installation verified. Proceed to AWX-004.'}else{Write-Host 'Do not proceed to AWX-004. Resolve outstanding checks.'}
 Write-Host "=== END AWX-003V R04 | $status ==="
}
# Ordinary verification outcomes are reported without a PowerShell exception.
# The caller must inspect the final status and JSON before proceeding.
