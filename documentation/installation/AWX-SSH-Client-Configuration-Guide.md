# Secure Headway — AWX SSH Client Configuration Guide

This optional supporting guide contains the SSH key authorization and client configuration procedures for [Section 6 of the AWX Installation Runbook](AWX-Installation-Runbook.md#6-configure-ssh-key-access--optional). If password authentication was selected and no SSH key access is required, skip this guide.

For Scenario B, the key pair may be generated and the public key transferred while the VM is off. Follow the SSH-KEY-001 and SSH-KEY-002 transfer instructions, including local public-key validation on the Hyper-V host, then start the VM and establish the SSH-KEY-000 verified host context before authorization in SSH-KEY-003. Use only the appropriate local private key. No specialized client installer is required.

## SSH key workflow — reference testing

### Purpose and supported scenarios

After AWX-003V returns PASS, choose either or both scenarios. This section is optional for customers who do not need additional SSH client access. It does not replace AWX-003V or require a VM rebuild.

| Scenario | Where development takes place | Key generation | VM running requirement |
|---|---|---|---|
| A — Hyper-V host | On the Windows Hyper-V host itself | Existing AWX-002.6–12 R09 Key / Generate or Existing workflow | Required for SSH login |
| B — Separate development workstation | Another Windows computer with network access to the guest | Generate on that workstation; transfer only its public key to the Hyper-V host for authorization | Not required for key generation or transfer; required for authorization and login |

Both scenarios can coexist for the same Ubuntu installation and account. Each workstation uses its own private key. Never copy the host's private key to another workstation, embed it in an installer, publish it to GitHub, or transfer a private key from a development workstation. Use a passphrase for each key. Keep the Ubuntu account password for sudo. A private-key passphrase is not the Ubuntu account password.

The Ubuntu server host key fingerprint identifies the VM; a user public key fingerprint identifies a client credential. They are different and must not be compared to one another. Keep both fingerprints and machine-specific information in local records, not public documentation.

No specialized SSH client installer is required. Use the installed SSH client of your choice.

### Scenario A — Use the key already generated on the Hyper-V host

During AWX-002.6–12 R09, select Key, then Generate or Existing. Generate defaults to the current Windows profile's .ssh directory and VM name. Authorize creation and enter a passphrase at the native prompts. Existing opens a public-key picker and finds the corresponding private key, with manual path fallback. Invalid selections can be retried. R06 verification uses the saved private key path. No private key contents or passphrase enter seed data. Existing keys are not overwritten or permission-modified. Generated keys remain after cancellation.

If the VM has already passed AWX-003V in key mode, do not generate another installation key or repeat installation. Configure your chosen SSH client using the existing private key, the guest IP and the Ubuntu installation username. If the completed installation used password mode instead, do not assume that a host key pair exists; use the verified password login or arrange separate authorization of a locally generated key before using key authentication.

Start at R09 only for a fresh installation or after a completed reset when no VM or disks remain. Do not reset solely because a key path was invalid.

For Scenario A, run [SSH-KEY-000](#ssh-key-000--verify-existing-ssh-access-from-the-hyper-v-host) to verify the existing host access, then follow the [SSH client configuration instructions](#configure-the-ssh-client--applies-to-both-scenarios). Skip SSH-KEY-001, SSH-KEY-002, SSH-KEY-003 and SSH-KEY-004.

### Scenario B — Authorize a separate development workstation

#### SSH-KEY-001 — Generate the development workstation SSH key pair

**Execute on the development workstation, not the Hyper-V host.** Use a normal Windows PowerShell session under the account that will use SSH. The VM can be off for this step.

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

Enter a passphrase at the native prompt. The file without an extension is the private key and stays on this client. The .pub file is the public key. Record the fingerprint shown by ssh-keygen. Reuse the existing pair if it has already been generated; do not overwrite or regenerate it.

#### SSH-KEY-002 — Transfer only the public key

**Execute between the development workstation and the Hyper-V host.** The VM can be off. Using an authorized file-transfer method, copy only the .pub file to a chosen local folder on the Hyper-V host. Do not transfer the file without the .pub extension.

On the Hyper-V host, open an elevated Windows PowerShell 5.1 session under the Windows account used for the AWX installation. Verify the received public key against the fingerprint recorded directly on the development workstation. The VM can remain off because this validation is local. Keep this same PowerShell window open for SSH-KEY-000 and SSH-KEY-003:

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

Do not paste or upload private keys or passphrases.

Continue with SSH-KEY-000 once the VM is running.

<a id="ssh-key-000--identify-the-installed-vm-and-the-hosts-existing-ssh-identity"></a>

#### SSH-KEY-000 — Verify existing SSH access from the Hyper-V host

**Objective:** Verify that the Hyper-V host can access the installed Ubuntu VM using the existing installation SSH authentication (key or password). The script uses the recorded installation configuration.

**Prerequisites:**

- The Ubuntu VM is running.
- AWX-003V R06 has passed.

**Execution location:** Hyper-V host — Windows PowerShell 5.1, Run as administrator, using the Windows account that performed the AWX installation.

**Execution instructions:**

- **Scenario A:** Open a new PowerShell window.
- **Scenario B:** Continue using the PowerShell window from SSH-KEY-002. Keep this window open for SSH-KEY-003.

```powershell
$ErrorActionPreference = 'Stop'
Import-Module Hyper-V
$processConfig = [Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','Process')
$userConfig = [Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','User')
if ($processConfig -and $userConfig -and $processConfig -ine $userConfig) {
    throw 'Conflicting installation configuration pointers.'
}
$ConfigurationPath = if ($processConfig) { $processConfig } else { $userConfig }
if (!$ConfigurationPath) {
    $ConfigurationPath = Read-Host 'Full path to InstallationConfiguration.json'
}
$b = Get-Content -LiteralPath $ConfigurationPath -Raw | ConvertFrom-Json
$VMName = [string]$b.VMName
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

Record the guest IP, hostname, Ubuntu username and server ED25519 fingerprint locally. This reuses the VM-ID-scoped trust established by AWX-003V and does not change the general known_hosts file. That record may have been established through trust on first use, not independently authenticated. If the identity is uncertain or unexpectedly changes, obtain the actual fingerprint from the VM console with `sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` and compare it before trusting the server. Stop on mismatch.

For Scenario A only, go to the [client configuration instructions](#configure-the-ssh-client--applies-to-both-scenarios). Scenario B continues with SSH-KEY-003.

#### SSH-KEY-003 — Authorize the workstation public key on Ubuntu

**Execute on the Hyper-V host** in the same PowerShell session as SSH-KEY-000 and SSH-KEY-002. The VM must be running and reachable. The existing authenticated installation account is used; no SSH daemon changes, password policy changes, reboot or sudo are required.

Confirm that the destination, account and fingerprint are the intended ones. The command appends the verified public-key line only if that exact line is absent; it does not replace authorized_keys or remove the host's existing access.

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

The expected fingerprint must appear in the remote output. A repeated run with the same public-key line does not append it again. If the installation used password mode, this authorizes a client key only where the existing Ubuntu SSH configuration supports public-key authentication; do not weaken authentication settings to make it work.

#### SSH-KEY-004 — Verify SSH from the development workstation

**Execute on the development workstation** as the key owner. The VM must be running. This verifies the actual private-key login before configuring a graphical SSH client.

Use the guest address and account obtained in SSH-KEY-000. In the same PowerShell window as SSH-KEY-001, or after selecting the existing local private key, run:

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

If needed for troubleshooting, repeat the SSH command using `ssh.exe -v @ClientSshArgs "$UbuntuUser@$TargetIP" 'whoami; hostname'`. A message saying that the server accepts the key does not by itself establish a successful login. Look for `Authenticated ... using "publickey"`, the correct username and hostname, and exit status 0. A missing SSH agent is not a failure when the explicit key is used successfully.

### Configure the SSH client — applies to both scenarios

Use the appropriate **local private key**: the existing installation private key on the Hyper-V host (Scenario A), or the newly authorized development workstation private key (Scenario B). Use the verified VM address, port 22 and Ubuntu username. Do not select the .pub file as a private key.

#### MobaXterm — manually configure an SSH session

1. Open MobaXterm on the computer that owns the private key.
2. Create an SSH session, or right-click the existing matching saved SSH session and choose Edit session. Check the hostname/IP, port 22 and username; do not modify unrelated sessions.
3. In **Advanced SSH settings**, select **Use private key**, then browse to the local private key (the file without the .pub extension). Use the Scenario A or Scenario B key as appropriate.
4. Save the session and open it. Verify the VM host fingerprint before accepting a new server identity; stop if there is an unexpected changed-key warning. MobaXterm may maintain its own trust store, independently of Windows OpenSSH.
5. Enter the private-key passphrase if requested. In the Ubuntu terminal run:

```bash
whoami
hostname
```

Both must match the verified installation account and hostname. A successful shell confirms the session is usable. Do not connect to disposable research bookmarks or use dummy key files.

Reference verification: separate development workstation, MobaXterm Professional Edition 26.6, real workstation ED25519 private key, successful interactive login reported by the operator. The installer-based MobaXterm integration is not required.

#### Windows OpenSSH — no additional GUI required

The built-in Windows OpenSSH client can be used in PowerShell or Windows Terminal. Scenario A can reuse the strict installation-specific SSH command from SSH-KEY-000; Scenario B can reuse the exact verified SSH options from SSH-KEY-004. To open a normal terminal, omit the trailing remote command:

```powershell
# Scenario A: in the established Hyper-V host PowerShell context
ssh.exe @HostSshArgs $Target

# Scenario B: in the verified development workstation PowerShell context
ssh.exe @ClientSshArgs "$UbuntuUser@$TargetIP"
```

Run only the line for your scenario. For subsequent Scenario B logins retain the dedicated trust record and use strict verification as in SSH-KEY-004. A user's chosen local SSH configuration can also define an alias with HostName, User, Port, IdentityFile, IdentitiesOnly and separate UserKnownHostsFile; preserve the relevant HostKeyAlias for the installation-scoped host record. Do not overwrite an existing SSH configuration.

#### Other SSH clients — optional alternatives

These are manual setup options, not AWX prerequisites. They were not independently tested against this reference installation.

| Client | Configuration |
|---|---|
| PuTTY | In PuTTYgen, import the existing local OpenSSH private key and save a passphrase-protected .ppk file locally. In PuTTY set the guest address, SSH port 22 and username, then select that .ppk under Connection > SSH > Auth > Credentials. Save and connect; verify the server fingerprint. |
| Bitvise SSH Client | Use Client key manager to import the local private key. On the Login tab set host, port, username and public-key authentication; select the imported client key and verify the server identity. Save the profile if desired. |
| WinSCP | For SFTP file transfer, use the guest address, port and account; select the private key in Advanced Site Settings > SSH > Authentication. Convert to a compatible key format locally if prompted. Verify server identity. |
| Visual Studio Code Remote - SSH | Use the Remote - SSH extension with a locally verified OpenSSH configuration and correct IdentityFile and scoped host trust. Connect to the configured SSH host alias. VS Code may install a remote server component; this is optional development tooling, not part of AWX. |

Official client documentation: [Windows OpenSSH key management](https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh_keymanagement), [Ubuntu OpenSSH](https://ubuntu.com/server/docs/service-openssh/), [MobaXterm](https://mobaxterm.mobatek.net/documentation.html), [PuTTY](https://putty.software/), [Bitvise public-key authentication](https://bitvise.com/getting-started-public-key-bitvise), [WinSCP public-key authentication](https://winscp.net/eng/docs/public_key), [VS Code Remote - SSH](https://code.visualstudio.com/docs/remote/ssh).

### SSH-KEY-005 — Confirm access and proceed

| Check | Expected result |
|---|---|
| Scenario A, if selected | Existing Hyper-V host key continues to authenticate to the intended VM. |
| Scenario B, if selected | Client generated its own key; only the public key was transferred; authorization fingerprint verified. |
| Workstation SSH identity | Public-key authentication, expected username and hostname, exit code 0. |
| Chosen graphical client, if used | Correct session and local key; successful verified login. |
| Preservation | Existing authorized keys remain; no general known_hosts deletion, VM reset or SSH configuration weakening. |

If both scenarios are selected, confirm each separately. Return to the Hyper-V host and repeat SSH-KEY-000 after adding the new workstation key to verify continued access. Retain sanitized PASS/FAIL results locally without publishing private keys, key fingerprints, raw logs or user-specific paths. A failure blocks acceptance of that SSH access scenario; investigate rather than regenerate the VM.

To withdraw a workstation's access later, use a still-authorized administrative login, identify the exact public key by its fingerprint in authorized_keys, back up that file locally, remove only that key, and confirm remaining administrative access. Removing a client-side private key alone does not revoke authorization on Ubuntu. Do not remove the last administrative access method.

Reference result: AWX-003V R06 returned 29 PASS, 0 failed and 0 unresolved for the static-IP, key-mode reference installation. The existing host key authenticated during workstation public-key authorization; the new development key subsequently authenticated with Windows OpenSSH, returned the correct user and hostname, and exited 0. MobaXterm access was then reported successful. The generalized runbook commands still require customer-side execution; DHCP and alternative clients are not separately validated. No automated graphical client setup or credential distribution is necessary.

Proceed to AWX-004 after the required AWX-003V PASS and any selected SSH access scenario has been verified.
