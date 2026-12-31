# Secure Headway — AWX SSH Client Configuration Guide


This optional supporting guide contains the SSH key authorization and client configuration procedures for [Section 6 of the AWX Installation Runbook](AWX-Installation-Runbook.md#6-configure-ssh-key-access--optional). If password authentication was selected and no SSH key access is required, skip this guide.

<a id="ssh-key-workflow--reference-testing"></a>
<a id="purpose-and-supported-scenarios"></a>
## 1. Overview

After AWX-003V returns PASS, choose one or both scenarios. Neither requires reinstalling the VM or a specialized SSH client installer.

| Scenario | Where development takes place | Key requirement |
|---|---|---|
| [A — Hyper-V host](#2-scenario-a--configure-ssh-access-from-the-hyper-v-host) | On the Hyper-V host | Use the existing installation authentication; no additional key generation or transfer. |
| [B — Separate development workstation](#3-scenario-b--configure-ssh-access-from-a-separate-development-workstation) | Another Windows computer with network access to the guest | Generate a separate key pair on that workstation and transfer only its public key to the Hyper-V host. |

Each workstation retains its own private key. Never transfer private keys, embed them in installers or publish them. Use a passphrase for each key. Keep the Ubuntu account password for sudo; it is separate from the key passphrase.

The server host fingerprint identifies the VM. A client public-key fingerprint identifies a workstation credential. They are different. Keep both in local records, not public documentation.

<a id="scenario-a--use-the-key-already-generated-on-the-hyper-v-host"></a>
## 2. Scenario A — Configure SSH access from the Hyper-V host

Use this section when development takes place on the Hyper-V host. All steps are performed on that host.

**Prerequisites:**

- AWX-003V R06 has passed and the VM is running.
- Use the Windows account that performed the AWX installation.
- If Key authentication was selected during installation, use the existing private key. Do not generate another key or repeat installation. If Password was selected, use the verified password login; do not assume a key exists.

<a id="scenario-a-step-1"></a>
### A.1 — Verify existing SSH access (SSH-KEY-000)

**Execution location:** Hyper-V host — open a new elevated Windows PowerShell 5.1 window as the installation account. Keep it open through A.4. From the trusted installation root run AWX-002.3 and choose Resume for the intended detected installation or locate it manually before A.1.

The script reads the recorded installation configuration, verifies the server identity and tests the existing key or password authentication.

```powershell
$ErrorActionPreference = 'Stop'
Import-Module Hyper-V
# An AWX-002.3 selection is required in this PowerShell session.
$selection = [Environment]::GetEnvironmentVariable('SECUREHEADWAY_AWX_INSTALLATION_SELECTION','Process') | ConvertFrom-Json
$process = [Diagnostics.Process]::GetCurrentProcess()
try { $started = [string]$process.StartTime.ToUniversalTime().Ticks } finally { $process.Dispose() }
if ($null -eq $selection -or $selection.Schema -cne 'SecureHeadway-AWX-InstallationSelection-R01' -or
    $selection.ProcessId -ne $PID -or $selection.ProcessStartedUtc -cne $started -or
    $selection.ComputerName -ine $env:COMPUTERNAME) { throw 'Run AWX-002.3 and select the intended installation first.' }
$ConfigurationPath = $selection.Path
foreach ($scope in @('Process','User')) {
    if ([Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG',$scope) -cne $ConfigurationPath) {
        throw 'Installation pointer changed; rerun AWX-002.3.'
    }
}
if ((Get-FileHash -LiteralPath $ConfigurationPath -Algorithm SHA256).Hash -cne $selection.SHA256) {
    throw 'Configuration changed; rerun AWX-002.3.'
}
$b = Get-Content -LiteralPath $ConfigurationPath -Raw | ConvertFrom-Json
$VMName = [string]$b.VMName
if ($VMName -cne $selection.VMName) { throw 'Installation identity mismatch.' }
if ($b.SchemaVersion -ne '1.0' -or $VMName -cnotmatch '^[a-z0-9][a-z0-9-]{0,62}$' -or
    $b.InstallationRoot -notmatch '^[A-Za-z]:\\') { throw 'Invalid installation identity.' }
$Root = Join-Path $b.InstallationRoot "VirtualMachines\$VMName"
if ([IO.Path]::GetFullPath($ConfigurationPath) -ine
    (Join-Path $Root 'Configuration\InstallationConfiguration.json')) {
    throw 'Configuration pointer mismatch.'
}
$ConfigPath = Join-Path $Root 'Configuration\VMConfiguration.json'
$Verification = Join-Path $Root 'Verification'
$c = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
$ready = Get-Content -LiteralPath (Join-Path $Verification 'InstallationReadinessVerification.json') -Raw | ConvertFrom-Json
$prep = Get-Content -LiteralPath (Join-Path $Verification 'VMPreparationVerification.json') -Raw | ConvertFrom-Json
$verified = Get-Content -LiteralPath (Join-Path $Verification 'VMInstallationVerification.json') -Raw | ConvertFrom-Json
$vm = Get-VM -Name $VMName
$hash = (Get-FileHash -LiteralPath $ConfigPath -Algorithm SHA256).Hash
if ($vm.State -ne 'Running' -or $c.VMName -cne $VMName -or
    $ready.VMName -cne $VMName -or $prep.VMName -cne $VMName -or $verified.VMName -cne $VMName -or
    $ready.Status -ne 'READY_FOR_INSTALLATION' -or $prep.Status -ne 'INSTALLATION_STARTED' -or
    $verified.Revision -ne 'R06' -or $verified.Status -ne 'PASS' -or
    $ready.ConfigurationSHA256 -ne $hash -or $prep.ConfigurationSHA256 -ne $hash -or
    $prep.VMId -ne $vm.Id.ToString()) {
    throw 'VM identity, running state or verification evidence does not match.'
}
$TargetIP = [string]$c.Network.IPv4Address
if ($c.Network.Mode -eq 'DHCP') {
    $ips = @((Get-VMNetworkAdapter -VMName $VMName).IPAddresses | Where-Object {
        $_ -match '^\d+\.\d+\.\d+\.\d+$' -and $_ -notmatch '^(169\.254\.|127\.)'
    })
    if ($ips.Count -ne 1) { throw 'Cannot resolve a unique DHCP address.' }
    $TargetIP = $ips[0]
}
$UbuntuUser = [string]$c.Ubuntu.Username
$ExpectedHostname = [string]$c.Ubuntu.Hostname
$parsed = $null
if (![Net.IPAddress]::TryParse($TargetIP,[ref]$parsed) -or
    $parsed.AddressFamily -ne 'InterNetwork' -or $UbuntuUser -cnotmatch '^[a-z_][a-z0-9_-]*$') {
    throw 'Invalid SSH destination.'
}
$Alias = 'awx-' + $vm.Id.ToString()
$HostTrustFile = Join-Path $Verification ($Alias + '.known_hosts')
$record = (Get-Content -LiteralPath $HostTrustFile -Raw).Trim()
if ($record -cnotmatch ('^' + [regex]::Escape($Alias) + ' ssh-ed25519 [A-Za-z0-9+/]+={0,2}$')) {
    throw 'Installation-specific SSH trust record missing or invalid. Do not bypass trust.'
}
$HostSshArgs = @('-F','NUL','-o',('UserKnownHostsFile="' + $HostTrustFile.Replace('\','/') + '"'),
    '-o','GlobalKnownHostsFile=NUL','-o',"HostKeyAlias=$Alias",
    '-o','HostKeyAlgorithms=ssh-ed25519','-o','UpdateHostKeys=no','-o','CheckHostIP=no',
    '-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=15','-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
if ($c.SSH.Mode -eq 'Key') {
    $HostKeyPath = [string]$c.SSH.PrivateKeyPath
    if (!(Test-Path -LiteralPath $HostKeyPath -PathType Leaf)) { throw 'Installation private key missing.' }
    $HostSshArgs += @('-i',$HostKeyPath,'-o','IdentitiesOnly=yes','-o','PreferredAuthentications=publickey',
        '-o','PasswordAuthentication=no','-o','KbdInteractiveAuthentication=no')
} elseif ($c.SSH.Mode -eq 'Password') {
    $HostSshArgs += @('-o','PreferredAuthentications=password','-o','PubkeyAuthentication=no')
} else { throw 'Unsupported installation SSH mode.' }
$Target = "$UbuntuUser@$TargetIP"
$identity = @(& ssh.exe @HostSshArgs $Target 'whoami; hostname')
if ($LASTEXITCODE -ne 0 -or $identity.Count -ne 2 -or
    $identity[0] -cne $UbuntuUser -or $identity[1] -cne $ExpectedHostname) {
    throw 'Trusted host SSH identity check failed.'
}
Write-Host 'Installation-specific SSH trust and login: PASS'
Write-Host "Guest: $ExpectedHostname; endpoint: $Target; port: 22"
if ($c.SSH.Mode -eq 'Key') { Write-Host "Local private key path: $HostKeyPath" }
Write-Host 'Server ED25519 fingerprint from the verified installation record:'
ssh-keygen -lf $HostTrustFile
if ($LASTEXITCODE -ne 0) { throw 'Cannot read trusted server fingerprint.' }
```

**Expected result:** `Installation-specific SSH trust and login: PASS`.

<a id="scenario-a-step-2"></a>
### A.2 — Identify the connection information

Use the output from A.1 to record the guest IPv4 address, Ubuntu hostname, username, port 22 and server ED25519 fingerprint. If key authentication was selected, also record the local private key path. The private key is the file without the .pub extension.

Record the guest IP, hostname, Ubuntu username and server ED25519 fingerprint locally. This reuses the VM-ID-scoped trust established by AWX-003V and does not change the general known_hosts file. That record may have been established through trust on first use, not independently authenticated. If the identity is uncertain or unexpectedly changes, obtain the actual fingerprint from the VM console with `sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` and compare it before trusting the server. Stop on mismatch.

<a id="scenario-a-step-3"></a>
### A.3 — Configure the preferred SSH client

**Execution location:** Hyper-V host. The VM must be running.

Use the verified VM address, port 22 and Ubuntu username. For key authentication, use the existing installation private key reported in A.1 (the file without .pub). For password authentication, use the Ubuntu account password instead; a private key is not required.

#### A — MobaXterm

1. Open MobaXterm on the Hyper-V host.
2. Create an SSH session, or right-click the existing matching saved SSH session and choose **Edit session**. Check the hostname/IP, port 22 and username; do not modify unrelated sessions.
3. For key authentication, in **Advanced SSH settings**, select **Use private key** and browse to the local installation private key. For password authentication, leave the private-key option unselected.
4. Save the session and open it. Verify the VM host fingerprint before accepting a new server identity; stop on an unexpected changed-key warning. MobaXterm may maintain its own trust store independently of Windows OpenSSH.
5. Enter the private-key passphrase or Ubuntu account password at the native prompt, as appropriate.

#### A — Windows OpenSSH

In the same PowerShell window used for A.1, open a normal SSH terminal using the verified options:

```powershell
# Scenario A: in the established Hyper-V host PowerShell context
ssh.exe @HostSshArgs $Target
```

The command uses the existing installation authentication and installation-specific server trust. A user's chosen local SSH configuration can also define an alias with HostName, User, Port, IdentityFile, IdentitiesOnly and separate UserKnownHostsFile; preserve the relevant HostKeyAlias for the installation-scoped host record. Do not overwrite an existing SSH configuration.

#### A — Other SSH clients

The following are key-authentication setup options. If the installation uses password authentication, use the client's password option instead of configuring a private key. A VS Code configuration for password mode does not need IdentityFile.

These are manual setup options, not AWX prerequisites. They were not independently tested against this reference installation.

| Client | Configuration |
|---|---|
| PuTTY | In PuTTYgen, import the existing local OpenSSH private key and save a passphrase-protected .ppk file locally. In PuTTY set the guest address, SSH port 22 and username, then select that .ppk under Connection > SSH > Auth > Credentials. Save and connect; verify the server fingerprint. |
| Bitvise SSH Client | Use Client key manager to import the local private key. On the Login tab set host, port, username and public-key authentication; select the imported client key and verify the server identity. Save the profile if desired. |
| WinSCP | For SFTP file transfer, use the guest address, port and account; select the private key in Advanced Site Settings > SSH > Authentication. Convert to a compatible key format locally if prompted. Verify server identity. |
| Visual Studio Code Remote - SSH | Use the Remote - SSH extension with a locally verified OpenSSH configuration and correct IdentityFile and scoped host trust. Connect to the configured SSH host alias. VS Code may install a remote server component; this is optional development tooling, not part of AWX. |

See [official client documentation](#official-client-documentation) if more detail is needed.

<a id="scenario-a-step-4"></a>
### A.4 — Verify successful SSH access (SSH-KEY-005)

Open the configured session and run the following in the Ubuntu terminal:

```bash
whoami
hostname
```

Both must match the verified installation account and hostname. A successful shell confirms the session is usable; do not connect to disposable research bookmarks or use dummy key files.

Confirm that the intended VM is reached, the correct authentication method works, and existing authorized access and general known_hosts records remain unchanged. Record the PASS/FAIL result locally without publishing fingerprints or key material.

If any check fails, investigate before accepting this scenario. Do not regenerate the VM.

Scenario A is complete. Proceed to AWX-004 after verifying any additional access scenario you choose to configure.



<a id="scenario-b--authorize-a-separate-development-workstation"></a>
## 3. Scenario B — Configure SSH access from a separate development workstation

Use this section when development takes place on a separate Windows computer. You do not need to complete Scenario A first.

**Prerequisites:**

- AWX-003V R06 has passed.
- The development workstation has network access to the guest when it is running.
- The existing installation account can connect from the Hyper-V host.
- For B.1–B.3 the VM can be off; start it before B.4 and keep it running through verification.
- If the installation used password mode, public-key authorization requires the existing Ubuntu SSH configuration to support public-key authentication. Do not weaken authentication settings.

<a id="ssh-key-001--generate-the-development-workstation-ssh-key-pair"></a>
<a id="scenario-b-step-1"></a>
### B.1 — Generate a new SSH key pair (SSH-KEY-001)

**Execution location:** Development workstation, not the Hyper-V host. Open a normal Windows PowerShell session under the account that will use SSH. Keep it open for B.6.

```powershell
$KeyName = Read-Host 'Unique key name (for example VM-name-development)'
if ($KeyName -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]{0,100}$') { throw 'Invalid key name.' }
$SSHDirectory = Join-Path $env:USERPROFILE '.ssh'
$KeyPath = Join-Path $SSHDirectory $KeyName
New-Item -ItemType Directory -Path $SSHDirectory -Force | Out-Null
if ((Test-Path -LiteralPath $KeyPath) -or (Test-Path -LiteralPath "$KeyPath.pub")) {
    throw 'Existing key found. Do not overwrite it.'
}
ssh-keygen -t ed25519 -f $KeyPath -C $KeyName
if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $KeyPath -PathType Leaf) -or
    !(Test-Path -LiteralPath "$KeyPath.pub" -PathType Leaf)) { throw 'Key generation failed.' }
Get-Item -LiteralPath $KeyPath, "$KeyPath.pub" | Select-Object Name, Length
ssh-keygen -lf "$KeyPath.pub"
if ($LASTEXITCODE -ne 0) { throw 'Public key verification failed.' }
Write-Host 'SSH-KEY-001: PASS'
```

Enter a passphrase at the native prompt. The file without an extension is the private key and stays on the development workstation. The .pub file is the public key. Record its SHA256 fingerprint from ssh-keygen.

If the intended key pair already exists, do not overwrite or regenerate it. Set `$KeyPath` to its existing local private key path and run `ssh-keygen -lf "$KeyPath.pub"` to record its public fingerprint.

**Expected result:** `SSH-KEY-001: PASS` for a newly generated key pair, or successful fingerprint inspection of an existing pair.

<a id="ssh-key-002--transfer-only-the-public-key"></a>
<a id="scenario-b-step-2"></a>
### B.2 — Transfer the public key (SSH-KEY-002, transfer)

**Execution location:** Development workstation to Hyper-V host.

Using an authorized file-transfer method, copy only the .pub file to a chosen local folder on the Hyper-V host. Do not transfer the file without the .pub extension. Note the full destination path.

**Expected result:** The public key file is available on the Hyper-V host.

<a id="scenario-b-step-3"></a>
### B.3 — Verify the received public key (SSH-KEY-002, verification)

**Execution location:** Hyper-V host — open an elevated Windows PowerShell 5.1 session under the Windows account used for the AWX installation. Keep this same window open for B.4 and B.5. From the trusted installation root run AWX-002.3 and choose Resume for the intended detected installation or locate it manually before B.4.

When prompted:

- **Full path to the received development workstation .pub file:** Enter the destination path from B.2, without surrounding quotation marks.
- **Client public-key SHA256 fingerprint:** Enter only the complete value beginning with SHA256: recorded on the development workstation in B.1. Do not include the key size, filename or (ED25519).

```powershell
$PublicKeyPath = Read-Host 'Full path to the received development workstation .pub file'
$ExpectedClientFingerprint = (Read-Host 'Client public-key SHA256 fingerprint from SSH-KEY-001').Trim()
if ($PublicKeyPath -notmatch '\.pub$' -or !(Test-Path -LiteralPath $PublicKeyPath -PathType Leaf) -or
    $ExpectedClientFingerprint -cnotmatch '^SHA256:[A-Za-z0-9+/]{43}$') {
    throw 'Invalid public key file or fingerprint.'
}
$PublicKey = (Get-Content -LiteralPath $PublicKeyPath -Raw).Trim()
if ($PublicKey -cnotmatch '^ssh-ed25519 [A-Za-z0-9+/]+={0,2} [A-Za-z0-9][A-Za-z0-9._-]{0,100}$') {
    throw 'Expected one ED25519 public key generated by SSH-KEY-001.'
}
$ObservedFingerprint = & ssh-keygen -lf $PublicKeyPath
if ($LASTEXITCODE -ne 0 -or ($ObservedFingerprint -split '\s+')[1] -cne $ExpectedClientFingerprint) {
    throw 'Client public key fingerprint mismatch.'
}
$ObservedFingerprint
Write-Host 'SSH-KEY-002: PASS'
```

**Expected result:** `SSH-KEY-002: PASS`. If the fingerprint does not match, stop and verify the source public key rather than accepting a different fingerprint. Do not paste or upload private keys or passphrases.

<a id="ssh-key-000--identify-the-installed-vm-and-the-hosts-existing-ssh-identity"></a>
<a id="ssh-key-000--verify-existing-ssh-access-from-the-hyper-v-host"></a>
<a id="scenario-b-step-4"></a>
### B.4 — Verify existing SSH access from the Hyper-V host (SSH-KEY-000)

**Execution location:** Hyper-V host — continue in the same elevated PowerShell window from B.3. The VM must now be running.

The script uses the recorded installation configuration to verify the existing host connection, using the already authorized host key or installation password. This is not a test of the new development workstation key.

```powershell
$ErrorActionPreference = 'Stop'
Import-Module Hyper-V
# An AWX-002.3 selection is required in this PowerShell session.
$selection = [Environment]::GetEnvironmentVariable('SECUREHEADWAY_AWX_INSTALLATION_SELECTION','Process') | ConvertFrom-Json
$process = [Diagnostics.Process]::GetCurrentProcess()
try { $started = [string]$process.StartTime.ToUniversalTime().Ticks } finally { $process.Dispose() }
if ($null -eq $selection -or $selection.Schema -cne 'SecureHeadway-AWX-InstallationSelection-R01' -or
    $selection.ProcessId -ne $PID -or $selection.ProcessStartedUtc -cne $started -or
    $selection.ComputerName -ine $env:COMPUTERNAME) { throw 'Run AWX-002.3 and select the intended installation first.' }
$ConfigurationPath = $selection.Path
foreach ($scope in @('Process','User')) {
    if ([Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG',$scope) -cne $ConfigurationPath) {
        throw 'Installation pointer changed; rerun AWX-002.3.'
    }
}
if ((Get-FileHash -LiteralPath $ConfigurationPath -Algorithm SHA256).Hash -cne $selection.SHA256) {
    throw 'Configuration changed; rerun AWX-002.3.'
}
$b = Get-Content -LiteralPath $ConfigurationPath -Raw | ConvertFrom-Json
$VMName = [string]$b.VMName
if ($VMName -cne $selection.VMName) { throw 'Installation identity mismatch.' }
if ($b.SchemaVersion -ne '1.0' -or $VMName -cnotmatch '^[a-z0-9][a-z0-9-]{0,62}$' -or
    $b.InstallationRoot -notmatch '^[A-Za-z]:\\') { throw 'Invalid installation identity.' }
$Root = Join-Path $b.InstallationRoot "VirtualMachines\$VMName"
if ([IO.Path]::GetFullPath($ConfigurationPath) -ine
    (Join-Path $Root 'Configuration\InstallationConfiguration.json')) {
    throw 'Configuration pointer mismatch.'
}
$ConfigPath = Join-Path $Root 'Configuration\VMConfiguration.json'
$Verification = Join-Path $Root 'Verification'
$c = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
$ready = Get-Content -LiteralPath (Join-Path $Verification 'InstallationReadinessVerification.json') -Raw | ConvertFrom-Json
$prep = Get-Content -LiteralPath (Join-Path $Verification 'VMPreparationVerification.json') -Raw | ConvertFrom-Json
$verified = Get-Content -LiteralPath (Join-Path $Verification 'VMInstallationVerification.json') -Raw | ConvertFrom-Json
$vm = Get-VM -Name $VMName
$hash = (Get-FileHash -LiteralPath $ConfigPath -Algorithm SHA256).Hash
if ($vm.State -ne 'Running' -or $c.VMName -cne $VMName -or
    $ready.VMName -cne $VMName -or $prep.VMName -cne $VMName -or $verified.VMName -cne $VMName -or
    $ready.Status -ne 'READY_FOR_INSTALLATION' -or $prep.Status -ne 'INSTALLATION_STARTED' -or
    $verified.Revision -ne 'R06' -or $verified.Status -ne 'PASS' -or
    $ready.ConfigurationSHA256 -ne $hash -or $prep.ConfigurationSHA256 -ne $hash -or
    $prep.VMId -ne $vm.Id.ToString()) {
    throw 'VM identity, running state or verification evidence does not match.'
}
$TargetIP = [string]$c.Network.IPv4Address
if ($c.Network.Mode -eq 'DHCP') {
    $ips = @((Get-VMNetworkAdapter -VMName $VMName).IPAddresses | Where-Object {
        $_ -match '^\d+\.\d+\.\d+\.\d+$' -and $_ -notmatch '^(169\.254\.|127\.)'
    })
    if ($ips.Count -ne 1) { throw 'Cannot resolve a unique DHCP address.' }
    $TargetIP = $ips[0]
}
$UbuntuUser = [string]$c.Ubuntu.Username
$ExpectedHostname = [string]$c.Ubuntu.Hostname
$parsed = $null
if (![Net.IPAddress]::TryParse($TargetIP,[ref]$parsed) -or
    $parsed.AddressFamily -ne 'InterNetwork' -or $UbuntuUser -cnotmatch '^[a-z_][a-z0-9_-]*$') {
    throw 'Invalid SSH destination.'
}
$Alias = 'awx-' + $vm.Id.ToString()
$HostTrustFile = Join-Path $Verification ($Alias + '.known_hosts')
$record = (Get-Content -LiteralPath $HostTrustFile -Raw).Trim()
if ($record -cnotmatch ('^' + [regex]::Escape($Alias) + ' ssh-ed25519 [A-Za-z0-9+/]+={0,2}$')) {
    throw 'Installation-specific SSH trust record missing or invalid. Do not bypass trust.'
}
$HostSshArgs = @('-F','NUL','-o',('UserKnownHostsFile="' + $HostTrustFile.Replace('\','/') + '"'),
    '-o','GlobalKnownHostsFile=NUL','-o',"HostKeyAlias=$Alias",
    '-o','HostKeyAlgorithms=ssh-ed25519','-o','UpdateHostKeys=no','-o','CheckHostIP=no',
    '-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=15','-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
if ($c.SSH.Mode -eq 'Key') {
    $HostKeyPath = [string]$c.SSH.PrivateKeyPath
    if (!(Test-Path -LiteralPath $HostKeyPath -PathType Leaf)) { throw 'Installation private key missing.' }
    $HostSshArgs += @('-i',$HostKeyPath,'-o','IdentitiesOnly=yes','-o','PreferredAuthentications=publickey',
        '-o','PasswordAuthentication=no','-o','KbdInteractiveAuthentication=no')
} elseif ($c.SSH.Mode -eq 'Password') {
    $HostSshArgs += @('-o','PreferredAuthentications=password','-o','PubkeyAuthentication=no')
} else { throw 'Unsupported installation SSH mode.' }
$Target = "$UbuntuUser@$TargetIP"
$identity = @(& ssh.exe @HostSshArgs $Target 'whoami; hostname')
if ($LASTEXITCODE -ne 0 -or $identity.Count -ne 2 -or
    $identity[0] -cne $UbuntuUser -or $identity[1] -cne $ExpectedHostname) {
    throw 'Trusted host SSH identity check failed.'
}
Write-Host 'Installation-specific SSH trust and login: PASS'
Write-Host "Guest: $ExpectedHostname; endpoint: $Target; port: 22"
if ($c.SSH.Mode -eq 'Key') { Write-Host "Local private key path: $HostKeyPath" }
Write-Host 'Server ED25519 fingerprint from the verified installation record:'
ssh-keygen -lf $HostTrustFile
if ($LASTEXITCODE -ne 0) { throw 'Cannot read trusted server fingerprint.' }
```

**Expected result:** `Installation-specific SSH trust and login: PASS`.

Record the guest IP, hostname, Ubuntu username and server ED25519 fingerprint locally. This reuses the VM-ID-scoped trust established by AWX-003V and does not change the general known_hosts file. That record may have been established through trust on first use, not independently authenticated. If the identity is uncertain or unexpectedly changes, obtain the actual fingerprint from the VM console with `sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` and compare it before trusting the server. Stop on mismatch.

Keep these details for B.6. Keep this PowerShell window open for B.5.

<a id="ssh-key-003--authorize-the-workstation-public-key-on-ubuntu"></a>
<a id="scenario-b-step-5"></a>
### B.5 — Authorize the development workstation's public key (SSH-KEY-003)

**Execution location:** Hyper-V host — same PowerShell session as B.3 and B.4. The VM must be running and reachable.

The existing authenticated installation account is used; no SSH daemon changes, password policy changes, reboot or sudo are required.

Confirm that the destination, account and fingerprint are the intended ones. The command appends the verified public-key line only if that exact line is absent; it does not replace authorized_keys or remove existing access.

```powershell
if (!$Target -or !$HostSshArgs -or
    $PublicKey -cnotmatch '^ssh-ed25519 [A-Za-z0-9+/]+={0,2} [A-Za-z0-9][A-Za-z0-9._-]{0,100}$' -or
    $ExpectedClientFingerprint -cnotmatch '^SHA256:[A-Za-z0-9+/]{43}$') {
    throw 'Complete SSH-KEY-000 and SSH-KEY-002 first.'
}
Write-Host "Authorize $ExpectedClientFingerprint on $Target"
if ((Read-Host 'Authorize this workstation public key (Y/N)') -ne 'Y') {
    throw 'Authorization cancelled.'
}
$RemoteCommand = "set -e; umask 077; mkdir -p ~/.ssh; chmod 700 ~/.ssh; touch ~/.ssh/authorized_keys; chmod 600 ~/.ssh/authorized_keys; if ! grep -Fqx -- '$PublicKey' ~/.ssh/authorized_keys; then printf '\n%s\n' '$PublicKey' >> ~/.ssh/authorized_keys; fi; ssh-keygen -lf ~/.ssh/authorized_keys | grep -F -- '$ExpectedClientFingerprint'"
& ssh.exe @HostSshArgs $Target $RemoteCommand
if ($LASTEXITCODE -ne 0) { throw 'Public key authorization or verification failed.' }
Write-Host 'SSH-KEY-003: PASS'
```

**Expected result:** `SSH-KEY-003: PASS` and the expected client fingerprint in the remote output. A repeated run with the same public-key line does not append it again.

<a id="ssh-key-004--verify-ssh-from-the-development-workstation"></a>
<a id="scenario-b-step-6"></a>
### B.6 — Verify SSH authentication (SSH-KEY-004)

**Execution location:** Development workstation — return to the PowerShell window from B.1. If using a new window, enter the existing local private key path when prompted. The VM must be running.

Use the guest address, account, hostname and **server** ED25519 fingerprint recorded in B.4. Enter only the SHA256: fingerprint itself, without the key size, alias or (ED25519). Do not enter the client public-key fingerprint from B.1 here.

```powershell
if (!$KeyPath) { $KeyPath = Read-Host 'Full path to the local private key (not .pub)' }
if (!(Test-Path -LiteralPath $KeyPath -PathType Leaf) -or $KeyPath -match '\.pub$') {
    throw 'Private key not found or a public key was selected.'
}
$TargetIP = Read-Host 'Verified guest IPv4 address'
$UbuntuUser = Read-Host 'Ubuntu installation username'
$ExpectedHostname = Read-Host 'Expected Ubuntu hostname'
$ExpectedServerFingerprint = (Read-Host 'Verified VM ED25519 host fingerprint (not client fingerprint)').Trim()
$parsed = $null
if (![Net.IPAddress]::TryParse($TargetIP,[ref]$parsed) -or
    $parsed.AddressFamily -ne 'InterNetwork' -or $UbuntuUser -cnotmatch '^[a-z_][a-z0-9_-]*$' -or
    $ExpectedServerFingerprint -cnotmatch '^SHA256:[A-Za-z0-9+/]{43}$') {
    throw 'Invalid SSH destination or server fingerprint.'
}
$TrustFile = "$KeyPath.known_hosts"
$Strict = 'ask'
if (Test-Path -LiteralPath $TrustFile) {
    $record = (Get-Content -LiteralPath $TrustFile -Raw).Trim()
    if ($record -cnotmatch ('^' + [regex]::Escape($TargetIP) + ' ssh-ed25519 [A-Za-z0-9+/]+={0,2}$')) {
        throw 'Unexpected dedicated SSH trust record. Stop and investigate.'
    }
    $fingerprint = & ssh-keygen -lf $TrustFile
    if ($LASTEXITCODE -ne 0 -or ($fingerprint -split '\s+')[1] -cne $ExpectedServerFingerprint) {
        throw 'Server fingerprint mismatch. Stop and investigate.'
    }
    $Strict = 'yes'
}
$ClientSshArgs = @('-F','NUL','-i',$KeyPath,'-o','IdentitiesOnly=yes',
    '-o','PreferredAuthentications=publickey','-o','PasswordAuthentication=no',
    '-o','KbdInteractiveAuthentication=no','-o',('UserKnownHostsFile="' + $TrustFile.Replace('\','/') + '"'),
    '-o','GlobalKnownHostsFile=NUL','-o','HostKeyAlgorithms=ssh-ed25519','-o','UpdateHostKeys=no',
    '-o','HashKnownHosts=no','-o',"StrictHostKeyChecking=$Strict",'-o','ConnectTimeout=15',
    '-o','ClearAllForwardings=yes','-o','ForwardAgent=no')
Write-Host "Compare native server fingerprint with: $ExpectedServerFingerprint"
$identity = @(& ssh.exe @ClientSshArgs "$UbuntuUser@$TargetIP" 'whoami; hostname')
if ($LASTEXITCODE -ne 0 -or $identity.Count -ne 2 -or
    $identity[0] -cne $UbuntuUser -or $identity[1] -cne $ExpectedHostname) {
    throw 'Workstation SSH login or identity verification failed.'
}
$identity
Write-Host 'SSH-KEY-004: PASS'
```

At first connection, compare the native ED25519 host fingerprint against the verified installation fingerprint before accepting it. Answer no if it differs or is uncertain. Enter the client private-key passphrase at the native prompt. On later connections the dedicated known_hosts record is checked with strict verification. Do not disable host-key verification or indiscriminately delete known_hosts entries.

**Expected result:** the correct Ubuntu username and hostname, followed by `SSH-KEY-004: PASS`.

<a id="scenario-b-step-7"></a>
### B.7 — Configure the preferred SSH client

**Execution location:** development workstation. The VM must be running.

Use the verified VM address, port 22 and Ubuntu username. Use the local private key from B.1 (the file without .pub), not the public key transferred in B.2.

#### B — MobaXterm

1. Open MobaXterm on the development workstation.
2. Create an SSH session, or right-click the existing matching saved SSH session and choose **Edit session**. Check the hostname/IP, port 22 and username; do not modify unrelated sessions.
3. In **Advanced SSH settings**, select **Use private key**, then browse to the local development workstation private key.
4. Save the session and open it. Verify the VM host fingerprint before accepting a new server identity; stop on an unexpected changed-key warning. MobaXterm may maintain its own trust store independently of Windows OpenSSH.
5. Enter the private-key passphrase at the native prompt if requested.

#### B — Windows OpenSSH

In the same PowerShell window used for B.6, open a normal SSH terminal using the verified options:

```powershell
# Scenario B: in the verified development workstation PowerShell context
ssh.exe @ClientSshArgs "$UbuntuUser@$TargetIP"
```

For subsequent logins retain the dedicated trust record and use strict verification as in B.6. A user's chosen local SSH configuration can also define an alias with HostName, User, Port, IdentityFile, IdentitiesOnly and separate UserKnownHostsFile; preserve the relevant HostKeyAlias for the installation-scoped host record. Do not overwrite an existing SSH configuration.

#### B — Other SSH clients

These are manual setup options, not AWX prerequisites. They were not independently tested against this reference installation.

| Client | Configuration |
|---|---|
| PuTTY | In PuTTYgen, import the existing local OpenSSH private key and save a passphrase-protected .ppk file locally. In PuTTY set the guest address, SSH port 22 and username, then select that .ppk under Connection > SSH > Auth > Credentials. Save and connect; verify the server fingerprint. |
| Bitvise SSH Client | Use Client key manager to import the local private key. On the Login tab set host, port, username and public-key authentication; select the imported client key and verify the server identity. Save the profile if desired. |
| WinSCP | For SFTP file transfer, use the guest address, port and account; select the private key in Advanced Site Settings > SSH > Authentication. Convert to a compatible key format locally if prompted. Verify server identity. |
| Visual Studio Code Remote - SSH | Use the Remote - SSH extension with a locally verified OpenSSH configuration and correct IdentityFile and scoped host trust. Connect to the configured SSH host alias. VS Code may install a remote server component; this is optional development tooling, not part of AWX. |

See [official client documentation](#official-client-documentation) if more detail is needed.

<a id="ssh-key-005--confirm-access-and-proceed"></a>
<a id="scenario-b-step-8"></a>
### B.8 — Confirm successful access (SSH-KEY-005)

Open the configured session on the development workstation and run the following in the Ubuntu terminal:

```bash
whoami
hostname
```

Both must match the verified installation account and hostname. A successful shell confirms the session is usable; do not connect to disposable research bookmarks or use dummy key files.

Confirm that:

- The development workstation uses its own private key and only its public key was transferred.
- Public-key authorization and SSH authentication have passed.
- The chosen SSH client connects to the intended VM.
- Existing authorized access is preserved: return to the Hyper-V host and repeat B.4 after authorization to verify continued access.
- The general known_hosts file and SSH security settings are preserved.

Retain sanitized PASS/FAIL results locally without publishing private keys, key fingerprints, raw logs or user-specific paths. If any check fails, investigate before accepting this scenario. Do not regenerate the VM.

Scenario B is complete. Repeat this section for each additional development workstation requiring independent access. Proceed to AWX-004 once all selected scenarios are verified.



## 4. Troubleshooting and references

| Issue | Action |
|---|---|
| Private key not found or wrong file | Select the local file without .pub. The .pub file is for authorization, not client authentication. Do not overwrite or redistribute keys. |
| Client fingerprint mismatch | Verify the original public key on the development workstation and the transferred .pub file on the Hyper-V host. Enter only the SHA256: value. |
| Unexpected server identity or changed-key warning | Stop. Obtain the actual fingerprint from the VM console with `sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` and compare before trusting the server. Do not disable verification or delete general known_hosts entries. |
| Passphrase or password rejected | A private-key passphrase unlocks the local key; the Ubuntu account password authenticates password-mode access and sudo. Use the corresponding native prompt. |
| Connection refused or closed | Confirm the VM is running, the intended IP and port are reachable and AWX-003V has passed. Check the SSH service and authentication results rather than changing trust or regenerating the VM. |
| Public-key authentication fails | Confirm the intended public key was authorized and the matching private key is selected. For Scenario B, repeat the B.6 command using `ssh.exe -v @ClientSshArgs "$UbuntuUser@$TargetIP" 'whoami; hostname'`. A message saying the server accepts the key is not proof of a successful login. Look for `Authenticated ... using "publickey"`, the correct username and hostname, and exit status 0. A missing SSH agent is not a failure when the explicit key works. |

To withdraw a workstation's access later, use a still-authorized administrative login, identify the exact public key by its fingerprint in authorized_keys, back up that file locally, remove only that key, and confirm remaining administrative access. Removing a client-side private key alone does not revoke authorization on Ubuntu. Do not remove the last administrative access method.

<a id="configure-the-ssh-client--applies-to-both-scenarios"></a>
<a id="windows-openssh--no-additional-gui-required"></a>
<a id="mobaxterm--manually-configure-an-ssh-session"></a>
<a id="other-ssh-clients--optional-alternatives"></a>
### Client configuration by scenario

- [A.3 — Configure the preferred SSH client on the Hyper-V host](#a3--configure-the-preferred-ssh-client)
- [B.7 — Configure the preferred SSH client on the development workstation](#b7--configure-the-preferred-ssh-client)

### Official client documentation

[Windows OpenSSH key management](https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh_keymanagement), [Ubuntu OpenSSH](https://ubuntu.com/server/docs/service-openssh/), [MobaXterm](https://mobaxterm.mobatek.net/documentation.html), [PuTTY](https://putty.software/), [Bitvise public-key authentication](https://bitvise.com/getting-started-public-key-bitvise), [WinSCP public-key authentication](https://winscp.net/eng/docs/public_key), [VS Code Remote - SSH](https://code.visualstudio.com/docs/remote/ssh).

### Installation key history and reference verification

During AWX-002.6–12 R11, select Key, then Generate or Existing. Generate defaults to the current Windows profile's .ssh directory and VM name. Authorize creation and enter a passphrase at the native prompts. Existing opens a public-key picker and finds the corresponding private key, with manual path fallback. Invalid selections can be retried. R06 verification uses the saved private key path. No private key contents or passphrase enter seed data. Existing keys are not overwritten or permission-modified. Generated keys remain after cancellation.

Start at R11 only for a fresh installation or after a completed reset when no VM or disks remain. Do not reset solely because a key path was invalid.

Reference result: AWX-003V R06 returned 29 PASS, 0 failed and 0 unresolved for the static-IP, key-mode reference installation. The existing host key authenticated during workstation public-key authorization; the new development key subsequently authenticated with Windows OpenSSH, returned the correct user and hostname, and exited 0. MobaXterm access was then reported successful. The generalized runbook commands still require customer-side execution; DHCP and alternative clients are not separately validated. No automated graphical client setup or credential distribution is necessary.

Reference verification: separate development workstation, MobaXterm Professional Edition 26.6, real workstation ED25519 private key, successful interactive login reported by the operator. The installer-based MobaXterm integration is not required.

