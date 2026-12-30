# Secure Headway — AWX Ubuntu Installation Preparation Guide

Complete AWX-001 first. Run the commands on the intended physical Hyper-V host, from the authenticated local installation root, in elevated 64-bit Windows PowerShell 5.1. See [local execution instructions](AWX-Installation-Runbook.md#local-installation-components). The launcher authenticates the source and verifies component integrity and syntax automatically. Do not bypass execution policy or TLS checks. Stop on FAIL or REVIEW REQUIRED. Do not run fresh-install procedures on existing reference or PKI VMs. Keep configuration, credentials and verification output private.

## AWX-002 — Original Ubuntu ISO and NoCloud seed preparation

Follow the steps in order, then continue to AWX-003 in [Section 5 of the installation runbook](AWX-Installation-Runbook.md#5-create-and-install-the-ubuntu-virtual-machine-awx-003).

| Step | Activity |
|---|---|
| AWX-002.1 | Understand the two installation ISO files |
| AWX-002.2 | Verify required tools; install Git for Windows only if necessary |
| AWX-002.3 | Create installation directories and configuration |
| AWX-002.4 | Authenticate Ubuntu release checksums |
| AWX-002.5 | Download or reuse the verified original Ubuntu ISO |
| AWX-002.6–12 | Create and verify the VM-specific NoCloud seed and installation configuration |

### AWX-002.1 — Explain the two-ISO installation architecture

- **Ubuntu installation ISO:** Original, unmodified Ubuntu Server boot media. Download and authenticate it in AWX-002.4–5; reuse it if already verified.
- **NoCloud seed ISO (CIDATA):** Generated separately for each VM in AWX-002.6–12. Contains machine-specific user-data and meta-data for unattended installation. Protect its contents.

Attach both ISO files during AWX-003, with only the OS disk present. Attach the database disk later in AWX-004. See [installation inputs and architecture](AWX-Host-Preparation-Guide.md#awx-00180--installation-objective-architecture-and-parameter-overview) if needed. No script is required for AWX-002.1.

### AWX-002.2 — Establish installation prerequisites and tools

<a id="awx-00221--explain-required-software-and-its-purpose"></a>

#### AWX-002.2.1 — Required software

| Required capability | Used for | Where to obtain it if missing |
|---|---|---|
| Windows PowerShell 5.1 x64 | Run installation scripts | Built into supported Windows host; use Windows PowerShell, not PowerShell 7 or x86. |
| Hyper-V PowerShell module | Manage VMs and verify host | Enable required Hyper-V components using AWX-001 host preparation. |
| Windows-native curl.exe | HTTPS downloads | Windows built-in tool; investigate or repair missing Windows components. |
| Get-FileHash and Get-AuthenticodeSignature | SHA-256 and installer signature verification | Built into Windows PowerShell; repair missing capabilities before continuing. |
| Windows OpenSSH Client (ssh, scp, ssh-keygen) | Verify and connect to the Ubuntu VM; transfer installation components | Windows Settings > System > Optional features: install [OpenSSH Client](https://learn.microsoft.com/en-us/windows/client-management/client-tools/add-remove-hide-features) if absent. |
| Windows IMAPI 2.0 | Generate the NoCloud ISO | Windows built-in component; investigate missing COM capability. |
| Git for Windows (minimum 2.56.1.2) | Supply approved prerequisite tools | [Official Git for Windows](https://gitforwindows.org/); use the authenticated conditional installer below if needed. |
| gpg.exe, gpgv.exe, gpgconf.exe | Verify Ubuntu release signatures and configure GnuPG | Included with Git for Windows. |
| openssl.exe | Generate Linux password hashes | Included with Git for Windows. |
| cygpath.exe | Convert Windows paths for bundled tools | Included with Git for Windows. |

No separate Linux VM, WSL, MSYS2, Cygwin, xorriso, genisoimage, Windows ADK, oscdimg or customized Ubuntu ISO is required. On a prepared Windows host, Git for Windows is the only additional software package expected for this step. External software acquisition requires access to the approved official HTTPS sources, not the internal Secure Headway repository.

#### AWX-002.2.2 — Verify existing Windows capabilities

Confirm the device name in Settings > System > About matches your intended physical host. The script discovers the computer name automatically; no edit is required. This read-only check verifies Windows, shell, elevation, Hyper-V, native curl, hashing, Authenticode, IMAPI, Git discovery and COM cleanup. It does not install software or create a VM. The launcher also discovers the local OpenSSH client tools and checks the SSH version automatically. It remembers the verified selection for this Windows account (a local registry preference, not an infrastructure configuration); if missing or changed, resolve the reported issue and rerun AWX-002.2.2. No software installation occurs during verification. The tool preference stores only location and executable identity; it is shared across AWX installations under the same Windows account, not removed with a VM.

<a id="f-awx-00222-r01--customer-caller"></a>
<a id="f-awx-002222--local-launcher"></a>

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-002.2.2'
```

**Expected result:** `INSTALLATION SOURCE AUTHENTICATION: PASS`, WIN-V01–10 PASS, 10 passed, 0 failed, 0 not executed, COM cleanup PASS and overall PASS. Require all three completion markers (and `OpenSSH client discovery: PASS` from the launcher):

```text
=== END AWX-002.2.2 R01 | Windows host | PASS ===
=== END AWX-002.2.2.1 R02 | Windows host | EXECUTION PASS ===
=== END AWX-LOCAL R06 | AWX-002.2.2 | DISPATCH COMPLETE - REVIEW CHILD RESULT ===
```

Retain complete output privately. Missing Git alone does not fail Windows verification. If a Windows check fails, resolve the reported issue before proceeding: reopen the correct elevated shell, complete AWX-001 for Hyper-V, or investigate the relevant Windows feature. An integrity, syntax, policy or COM cleanup failure is a stop condition; never replace an expected digest with an observed digest or bypass policy. Discovery is not proof of Git suitability, and native curl/IMAPI availability does not prove external connectivity or ISO creation.

<a id="awx-002231--explain-git-for-windows-selection-and-reuse-requirements"></a>

#### AWX-002.2.3.2 — Determine existing Git for Windows suitability

Verify only administrator-trusted software. This check does not install or upgrade Git. It checks the minimum version (2.56.1.2), required bundled utilities, SHA512 crypt output format and path conversion. READY is functional readiness, not independent installed-file security or vulnerability certification.

Run the readiness check. The launcher searches Windows installation records, standard folders, PATH and common Git locations on fixed drives. A unique candidate is selected automatically. If several are found, choose the administrator-trusted installation from the numbered list; Q cancels. No executable path is needed.

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-002.2.3.2'
```

| Result | Next action |
|---|---|
| READY | Skip conditional Git acquisition and installation. Continue to AWX-002.2.6. |
| UPGRADE REQUIRED | Follow AWX-002.2.3.3–.5 and AWX-002.2.4. |
| INSTALLATION REQUIRED | If no installation is expected, follow the conditional install steps. If Git is known to be installed but not detected, stop and investigate rather than install a duplicate. |
| VERIFICATION FAILED | Stop and resolve the issue. Do not automatically repair or install. |

After READY, the launcher remembers the verified Git installation as a local per-user registry preference and revalidates the selected executable identities before dependent steps, including after reopening PowerShell. It does not store passwords, change PATH permanently or establish third-party software authenticity. If Git changes or disappears, rerun this readiness activity; if you need to choose a different discovered installation, use the same command with `-SelectGit`. Keep complete output privately. Do not downgrade a suitable newer version.

#### AWX-002.2.3.3 — Select the approved Git installer (conditional)

Only if readiness reports INSTALLATION REQUIRED (and no suitable custom installation is present) or UPGRADE REQUIRED. READY skips all conditional acquisition and installation steps. VERIFICATION FAILED stops for investigation; it is not automatic authority to install or repair.

| Approved acquisition reference | Value |
|---|---|
| Upstream project | git-for-windows/git |
| Release | v2.56.1.windows.2 |
| Asset | Git-2.56.1.2-64-bit.exe |
| SHA-256 | `4666C08263A3D9E2B2631CC27A4B4B4FAC67CE9815470B8FE10219DC09BD8B1F` |
| Proposed Authenticode publisher to verify | Johannes Schindelin |
| Official release | https://github.com/git-for-windows/git/releases/tag/v2.56.1.windows.2 |

Use Windows [Get-AuthenticodeSignature](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.security/get-authenticodesignature) and the native trust policy. This published procedure requires actual Windows Authenticode validation; a signed tag is not proof of the EXE signature. Before acquisition review the approved version's current upstream availability and relevant security advisories. Stop if it is unavailable, unsuitable or its publisher cannot be verified; do not substitute a newer asset or relax the pin. The minimum version and acquisition pin do not require downgrading an existing READY version.

#### AWX-002.2.3.4–.5 — Acquire and authenticate the installer (conditional)

Use elevated Windows PowerShell 5.1 x64. Choose an **existing private, administrator-controlled local folder** on a fixed drive, with permissions reviewed so untrusted users cannot modify the folder or its contents. This need not be within the eventual AWX installation root; AWX-002.3 follows the prerequisite check. Use the explicit approved official asset; no remote execution. Retain the displayed source, hash, signer subject/issuer, Windows signature status and timestamp certificate locally. Do not use a signature report or checksum alone as the authentication result. The following block downloads into a unique subfolder and verifies the package without launching it. No installation occurs here.

```powershell
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop' -or
    $PSVersionTable.PSVersion.Major -ne 5 -or
    $PSVersionTable.PSVersion.Minor -ne 1 -or
    -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
$id = [Security.Principal.WindowsIdentity]::GetCurrent()
try {
    $principal = New-Object Security.Principal.WindowsPrincipal($id)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
} finally { $id.Dispose() }
$VerifiedGitInstaller = $null
$GitInstallerURI = 'https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/Git-2.56.1.2-64-bit.exe'
function Test-ApprovedGitInstaller([string]$Path) {
    $expectedHash = '4666C08263A3D9E2B2631CC27A4B4B4FAC67CE9815470B8FE10219DC09BD8B1F'
    $expectedPublisher = 'Johannes Schindelin'
    $item = Get-Item -LiteralPath $Path -Force
    if ($item -isnot [IO.FileInfo] -or $item.Name -cne 'Git-2.56.1.2-64-bit.exe') { throw 'Unexpected installer identity.' }
    if ((New-Object IO.DriveInfo($item.PSDrive.Root)).DriveType -ne [IO.DriveType]::Fixed) { throw 'Fixed local drive required.' }
    $cursor = $item
    while ($null -ne $cursor) {
        if ($cursor.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Redirected installer path.' }
        if ($cursor -is [IO.FileInfo]) { $cursor = $cursor.Directory } else { $cursor = $cursor.Parent }
    }
    $actualHash = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
    if ($actualHash -cne $expectedHash) { throw 'Git installer SHA-256 mismatch.' }
    $signature = Get-AuthenticodeSignature -LiteralPath $item.FullName
    if ($signature.Status -ne 'Valid' -or $null -eq $signature.SignerCertificate -or
        $null -eq $signature.TimeStamperCertificate) { throw 'Valid Windows signature and timestamp required.' }
    $publisher = $signature.SignerCertificate.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName, $false)
    if ($publisher -cne $expectedPublisher) { throw 'Unexpected publisher; stop for review.' }
    $version = [Diagnostics.FileVersionInfo]::GetVersionInfo($item.FullName).FileVersion
    if (-not $version -or $version.Trim() -cne '2.56.1.2') { throw 'Unexpected installer file version.' }
    Write-Host "Installer: $($item.FullName)"
    Write-Host "SHA-256: $actualHash"
    Write-Host "Authenticode: $($signature.Status)"
    Write-Host "Signer: $($signature.SignerCertificate.Subject)"
    Write-Host "Issuer: $($signature.SignerCertificate.Issuer)"
    Write-Host "Timestamp certificate: $($signature.TimeStamperCertificate.Subject)"
    Write-Host "Version: $version"
    Write-Host 'Git installer authentication: PASS'
}
$folder = (Read-Host 'Existing private administrator-controlled local installer folder').Trim()
if ($folder -notmatch '^[A-Za-z]:\\' -or $folder.Substring(2).Contains(':')) { throw 'Local absolute folder required.' }
$parent = Get-Item -LiteralPath $folder -Force
if ($parent -isnot [IO.DirectoryInfo] -or (New-Object IO.DriveInfo($parent.PSDrive.Root)).DriveType -ne [IO.DriveType]::Fixed) { throw 'Fixed local folder required.' }
$cursor = $parent
while ($null -ne $cursor) {
    if ($cursor.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Redirected folder not supported.' }
    $cursor = $cursor.Parent
}
$downloadDir = Join-Path $parent.FullName ('Git-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $downloadDir -ErrorAction Stop
$installer = Join-Path $downloadDir 'Git-2.56.1.2-64-bit.exe'
Write-Host "Source: $GitInstallerURI"
Invoke-WebRequest -Uri $GitInstallerURI -OutFile $installer -UseBasicParsing -ErrorAction Stop
Test-ApprovedGitInstaller $installer
$VerifiedGitInstaller = $installer
```

An invalid/untrusted signature, publisher or hash mismatch, missing timestamp or nonmatching version stops the task; preserve the file privately for review, never execute it or add trust roots to force validation. Windows trust policy evaluates timestamped signatures; do not override its result. If the PowerShell session is lost, rerun the acquisition/authentication procedure before execution. 

<a id="awx-002236--determine-installation-readiness-and-continuation"></a>

#### AWX-002.2.4 — Install or upgrade Git (conditional, separate authorization)

Skip when existing Git is READY. Review the exact installer evidence, version and impact of upgrade before authorizing execution. Use the same elevated Windows PowerShell session and verified file from .3.4–.5. Keep its directory private; do not run any other installer. Running the following block is the administrator's separately authorized installation action. The native interactive setup wizard controls setup and confirmation.

```powershell
$ErrorActionPreference = 'Stop'
if (-not $VerifiedGitInstaller -or -not (Get-Command Test-ApprovedGitInstaller -CommandType Function -ErrorAction SilentlyContinue)) {
    throw 'Repeat acquisition and authentication first.'
}
Test-ApprovedGitInstaller $VerifiedGitInstaller
$setup = Start-Process -FilePath $VerifiedGitInstaller -Wait -PassThru -WorkingDirectory (Split-Path $VerifiedGitInstaller -Parent) -ErrorAction Stop
try {
    if ($setup.ExitCode -ne 0) { throw "Git Setup exit code $($setup.ExitCode); stop and review." }
    Write-Host 'Git Setup completed; Git readiness verification still required.'
} finally { $setup.Dispose() }
```

Use standard machine-wide Program Files\Git as the recommended new installation location, not a required location. Custom supported administrator-trusted locations can be reused; preserve the customer's existing repositories, credentials, settings and existing installation location where upgrading. Do not uninstall Git, alter PATH separately, force options or silently downgrade. Stop on cancellation, nonzero/unknown exit, or a requested restart; review restart separately. Setup exit zero does not establish readiness. Open a fresh elevated Windows PowerShell 5.1 x64 console, rerun the Git readiness procedure (AWX-002.2.3.2), then continue to AWX-002.2.6. Continue only on READY; the launcher automatically reuses the verified selection for later activities.

<a id="awx-00225--verify-bundled-software-capabilities"></a>

#### AWX-002.2.6 — Verify prerequisite readiness and continue

When the Windows capability check passes and Git reports READY, continue to AWX-002.3. If Git was installed or upgraded, rerun the same readiness check in a fresh elevated console as instructed above; don't repeat an already successful check. No additional acceptance form or script is needed. Actual Ubuntu signature verification and seed creation occur later.

### AWX-002.3 — Establish the installation directory structure

Select a private, administrator-controlled workspace on a fixed NTFS volume with at least 20 GiB free (separate from VHDX capacity). Select a new VM name. Example installation root: `E:\Infrastructure`. Use an absolute non-root directory. VM name: 1–63 lowercase ASCII letters, digits or hyphens, no leading/trailing hyphen or reserved Windows names. Ubuntu version is fixed at 24.04.5.

Optional read-only discovery:

```powershell
Get-Volume | Where-Object { $_.DriveLetter } | Select-Object DriveLetter,FileSystem,HealthStatus,@{Name='FreeGiB';Expression={[math]::Round($_.SizeRemaining / 1GB,2)}}
Get-VM | Select-Object Name,State
```

Run the directory preparation script:

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-002.3'
```

Enter the requested root and VM name; enter Q to cancel (uppercase Q for VM name). Review the paths and enter Y to authorize creation; any other response cancels. Confirm switching an existing active installation pointer if requested. Do not delete other installations or overwrite conflicting configuration.

**Expected result:** `=== END AWX-002.3 R02 | PASS ===`. Nine leaf directories are created or reused under Ubuntu/24.04.5 (Original, Trust, Verification), Tools (Installers, Verification), and VirtualMachines/`<VMName>` (Configuration, Seed, Verification, Logs). Retain InstallationConfiguration.json in the machine-specific Configuration directory; it contains SchemaVersion, InstallationRoot, VMName and UbuntuVersion only. Do not store passwords in it or in environment variables. No VM or VHDX is created. If a failure leaves partial directories or a partial new configuration, inspect before retrying; do not automatically delete existing files.

#### Verify environment persistence

The script records `SECUREHEADWAY_INSTALLATION_CONFIG` in Process and User scope; User scope survives shell closure and restart under the same account. Machine scope is not changed. After PASS, close the elevated console, reopen elevated 64-bit Windows PowerShell 5.1 under the same account, return to the authenticated installation root and run:

```powershell
$name = 'SECUREHEADWAY_INSTALLATION_CONFIG'
$process = [Environment]::GetEnvironmentVariable($name,'Process')
$user = [Environment]::GetEnvironmentVariable($name,'User')
Write-Host "Process pointer: $process"
Write-Host "User pointer: $user"
if ([string]::IsNullOrWhiteSpace($user)) { throw 'Persistent pointer missing.' }
if (-not (Test-Path -LiteralPath $user -PathType Leaf)) { throw 'Configuration file missing.' }
if ($process -and $process -cne $user) { throw 'Pointer conflict; resolve before continuing.' }
Write-Host 'User pointer and configuration existence: PASS'
```

User scope must point to the expected existing file. Process scope may be absent or match; a conflict is a stop condition. If persistence fails, inspect the pointers and rerun AWX-002.3. Subsequent activities validate the configuration and can restore a missing pointer, or request the full file path; Q cancels. Correct invalid JSON or layout through AWX-002.3. A pointer is not proof of previous activity completion. Retain the pointers until [final verification and closure](AWX-Final-Verification-and-Closure-Guide.md), which removes them only after confirmation; retain configuration, artifacts and evidence. Other processes may retain inherited copies until closed. Do not store credentials or hashes in environment variables.

### AWX-002.4 — Acquire and authenticate Ubuntu release trust artifacts

**Before running:** Complete AWX-002.2–3. Use the automatically resolved and verified Git installation and the same Windows account. If configuration pointers are missing or conflicting, supply the full InstallationConfiguration.json path; Q cancels. Invalid JSON or layout stops execution. Correct it using AWX-002.3. Do not run against suspect software or run simultaneous activities in this workspace.

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-002.4'
```

Review the active configuration, official HTTPS sources and destinations. Confirm any pointer switch and enter Y to authorize acquisition. The script downloads the Ubuntu archive keyring, SHA256SUMS and SHA256SUMS.gpg, verifies the approved primary fingerprint `843938DF228D22F7B3742BC0D94AA3F0EFE21092`, detached signature and actual signing fingerprint, and extracts exactly one checksum for ubuntu-24.04.5-live-server-amd64.iso. No ISO is downloaded. Existing trust artifacts are replaced only after authentication; replacement across files is not atomic and old evidence is removed before promotion. On failure correct the issue and rerun; never rely on old or partial evidence.

**Expected result:** TRUST-V01–12 all PASS, including cleanup; `=== END AWX-002.4 R02 | PASS ===`. Three trust files in Ubuntu/24.04.5/Trust and UbuntuTrustVerification.json in Ubuntu/24.04.5/Verification. Keep output and pointers. AWX-002.5 revalidates actual trust artifacts rather than relying on the JSON alone.

### AWX-002.5 — Download and verify the original Ubuntu ISO

**Before running:** Complete AWX-002.2–4. Use the automatically resolved and verified Git installation, account and private local NTFS workspace. Do not run concurrent activities; the ISO lock protects only cooperating ISO acquisitions. Resolve missing/conflicting pointers as in AWX-002.4. Review the source, destination and any requested authorization to replace an invalid ISO or partial file.

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-002.5'
```

The script independently authenticates trust snapshots and evidence, then verifies permanent trust hashes. It requires both the signed checksum metadata and the pinned SHA-256 `97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8`. A different authenticated checksum stops trust promotion or ISO acquisition; no automatic change to the Ubuntu release. It reuses a valid ISO, promotes a valid partial, or resumes/downloads the approved ISO. Downloads require 20 GiB free; valid existing images or partials can be reused without that reserve. Limit: two hours per attempt, 10 GiB download ceiling; curl output is captured, not streamed. Invalid final media are preserved until verified replacement; failed fresh downloads or checksum mismatches retain the partial. Old ISO evidence is removed before acquisition or reverification; stop on failure even if older evidence exists. No ISO modification, VM creation or trust-artifact replacement.

**Expected result:** ISO-V01–15 all PASS, including cleanup; `=== END AWX-002.5 R02 | PASS ===`. Original ubuntu-24.04.5-live-server-amd64.iso in Ubuntu/24.04.5/Original, UbuntuISOVerification.json in Ubuntu/24.04.5/Verification. No partial or temporary trust snapshot remains on success. Retain output; do not create or start the VM yet.

<a id="awx-002612-r09--prepare-installation-artifacts"></a>
<a id="awx-002612-r10--prepare-installation-artifacts"></a>
<a id="awx-002612-r11--prepare-installation-artifacts"></a>

### AWX-002.6–12 R11 — Prepare installation artifacts

**Before running:** Complete AWX-002.1–5. Use the automatically resolved and verified Git installation. Review [host resource and configuration planning](AWX-Host-Preparation-Guide.md#awx-0018--final-host-preparation-and-configuration-planning). One script collects and validates VM parameters, creates the Linux password hash, generates user-data/meta-data, creates and verifies the CIDATA ISO, and records readiness. It checks the Git layout, fixed path, static/runtime version and OpenSSL first; no VM or VHDX is created.

| Input | Requirement |
|---|---|
| Virtual processors | At least 4, at most host logical processors |
| Static startup memory | At least 8 GiB; 12 GiB recommended (guest-visible memory can be lower) |
| Additional host RAM reserve | At least 1 GiB; 8 GiB recommended; sum with startup memory must fit available RAM |
| OS VHDX | 25–65536 GiB; 80 GiB recommended |
| Database VHDX | Review the existing database default and supported range in host planning; downstream database gates still apply |
| Paths | Unique VM directory and OS/database disk filenames; existing empty VM directories accepted, nonempty VM directories or existing disk destinations rejected |
| Network | Intended external switch, unique IP/MAC, DHCP exclusions |
| Linux settings | Identity, regional settings and SSH method; key mode requires an Ed25519 public key |
| Linux password | Nonempty, matching, printable ASCII, at most 256 characters |

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-002.6-12'
```

Review the saved suggestions and actual available capacity. Enter valid values or cancel; invalid numeric suggestions are explained and removed rather than silently clamped. Enter storage directories separately from VHDX filenames. OS and database disks may share a directory but must have distinct filenames. Select Folder is available in a compatible classic Windows PowerShell console; otherwise edit the directory text. The native picker may create a folder immediately, even if you cancel later. Missing storage parents are created only after overall configuration confirmation; empty parents may remain after failure. Do not manually create VHDX files. Review and confirm configuration and replacement when prompted. Stop on cross-field, path, MAC, SSH-key or other errors. Keep seed and credentials private.

**Expected result:** `PWD-V05: PASS` (public password-transport known-answer test with corrected LF transport) and `READY_FOR_INSTALLATION` (readiness R11). Keep the resulting configuration, seed and evidence private. Continue to AWX-003 in the installation runbook; AWX-003 and AWX-003V verify allocation, installer acceptance and actual guest capacity.
