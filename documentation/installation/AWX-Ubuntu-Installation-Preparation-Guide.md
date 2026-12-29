# Secure Headway — AWX Ubuntu Installation Preparation Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-002 activity list](AWX-Installation-Runbook.md#43-installation-preparation-activities) · [Previous: AWX-001](AWX-Installation-Runbook.md#3-prepare-the-hyper-v-host-awx-001)

> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Ubuntu-Installation-Preparation-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Ubuntu-Installation-Preparation-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Ubuntu-Installation-Preparation-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

This guide contains the executable preparation procedures for [Section 4 of the AWX Installation Runbook](AWX-Installation-Runbook.md#4-prepare-ubuntu-installation-artifacts-awx-002). Complete the applicable preparation and verification activities before creating the virtual machine. The Ubuntu Installation ISO remains unmodified; the Seed ISO is generated automatically. Supporting technical explanations may be read as needed. The existing Git for Windows reuse path and conditional authenticated Git installation or upgrade procedures are documented; the new-host/upgrade branches require native Windows qualification.

## AWX-002 — Original Ubuntu ISO and NoCloud seed preparation

Prepare both required media from scratch using PowerShell-driven procedures. A verified original ISO may be reused; generate a fresh machine-specific seed. The sequence below is a plan, not authorization to acquire software or provision a VM.

| Step | Objective |
|---|---|
| AWX-002.1 | [Explain the two-ISO installation architecture](#awx-0021--explain-the-two-iso-installation-architecture) |
| AWX-002.2 | [Establish installation prerequisites and tools](#awx-0022--establish-installation-prerequisites-and-tools) |
| AWX-002.3 | [Establish installation directory structure](#awx-0023--establish-the-installation-directory-structure) |
| AWX-002.4 | [Acquire and authenticate Ubuntu release trust artifacts](#awx-0024--acquire-and-authenticate-ubuntu-release-trust-artifacts) |
| AWX-002.5 | [Download and verify original Ubuntu ISO](#awx-0025--download-and-verify-the-original-ubuntu-iso) |
| AWX-002.6–12 | [Prepare and verify machine-specific installation configuration and NoCloud seed (one customer execution; internal phases below)](#awx-002612-r11--prepare-installation-artifacts) |
| AWX-002.6 | Internal phase: collect and validate machine-specific parameters |
| AWX-002.7 | Internal phase: Generate Linux installation account password hash |
| AWX-002.8 | Internal phase: Generate and validate user-data |
| AWX-002.9 | Internal phase: Generate and validate meta-data |
| AWX-002.10 | Internal phase: Generate NoCloud seed ISO using Windows IMAPI |
| AWX-002.11 | Internal phase: Verify NoCloud seed ISO |
| AWX-002.12 | Internal phase: Verify installation readiness |

Exact tool/release pins, executable procedures and formal runtime validation are established in subsequent steps.

### AWX-002.1 — Explain the two-ISO installation architecture

**Purpose:** Understand the original boot media and per-VM configuration media. **Target:** Administrator preparing installation media. **Prerequisite:** Complete AWX-001 host preparation. No command or download is required for this reading step.

Read [AWX-001.8.0 — Installation objective, architecture and parameter overview](AWX-Host-Preparation-Guide.md#awx-00180--installation-objective-architecture-and-parameter-overview), including the diagram, NoCloud files and parameter tables. Keep the verified original Ubuntu ISO unchanged; generate a new CIDATA seed for the intended VM. Attach both in AWX-003, with only the OS disk present. Keep the database disk disconnected until AWX-004.

**Expected outcome:** Understand the purpose, creation and attachment of each ISO, the distinction between Hyper-V virtual hardware and Ubuntu installation settings, and the need to protect machine-specific configuration. Continue to AWX-002.2 when its instructions are available. No formal customer acceptance or script is required.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-002 activity list](AWX-Installation-Runbook.md#43-installation-preparation-activities) · [Next after applicable checks: AWX-002.2](#awx-0022--establish-installation-prerequisites-and-tools)



### AWX-002.2 — Establish installation prerequisites and tools

**Purpose:** Establish the Windows software capabilities required to acquire, authenticate and prepare Ubuntu installation media and provision a new Hyper-V virtual machine.

**Execution target:** The physical Windows Hyper-V host prepared during AWX-001.

**Prerequisites:** Complete the applicable AWX-001 host preparation and verification procedures.

The installation uses Windows PowerShell to coordinate native Windows capabilities and selected utilities supplied by Git for Windows. A separate Linux environment is not required.

| Activity | Objective |
|---|---|
| AWX-002.2.1 | Explain required software and its purpose |
| AWX-002.2.2 | Verify existing Windows capabilities |
| AWX-002.2.3 | Acquire and authenticate Git for Windows, if required |
| AWX-002.2.4 | Install Git for Windows, if required |
| AWX-002.2.5 | Verify bundled software capabilities |
| AWX-002.2.6 | Verify prerequisite readiness and continue |

#### AWX-002.2.1 — Explain required software and its purpose

Before installing or configuring additional software, understand the purpose of each required component and how it participates in the installation process.

```mermaid
flowchart TD
    A[Windows PowerShell 5.1] --> B[Windows native capabilities]
    A --> C[Git for Windows utilities]
    B --> D[curl.exe]
    B --> E[SHA-256 hashing]
    B --> F[Windows IMAPI 2.0]
    B --> G[Hyper-V PowerShell]
    C --> H[GnuPG and gpgv]
    C --> I[OpenSSL]
    C --> J[cygpath and gpgconf]
    D --> K[Acquire Ubuntu media]
    E --> L[Verify file integrity]
    H --> L
    J --> H
    I --> M[Generate Linux password hash]
    M --> N[NoCloud configuration]
    N --> F
    F --> O[NoCloud seed ISO]
    K --> P[Hyper-V Ubuntu installation]
    L --> P
    O --> P
    G --> P
```

##### A. Windows PowerShell 5.1

Windows PowerShell is the primary execution environment for the installation automation.

The installation procedures use 64-bit Windows PowerShell 5.1, which provides access to Windows management capabilities, COM interfaces, cryptographic hashing and Hyper-V management cmdlets.

PowerShell coordinates software acquisition, file verification, configuration generation, ISO creation and virtual machine provisioning.

PowerShell 7 is not the validated execution environment for these procedures.

##### B. Hyper-V PowerShell management module

The Hyper-V PowerShell module provides commands for creating, configuring, starting and inspecting virtual machines.

The installation uses this module to configure:

- Virtual machine generation.
- Processor and memory allocation.
- Virtual hard disks.
- Virtual network adapters.
- External virtual switch connectivity.
- Virtual DVD drives.
- UEFI firmware and Secure Boot.
- Automatic checkpoint behavior.
- Virtual machine startup.

Hyper-V installation and host verification are covered in AWX-001. Do not reinstall Hyper-V if the required capabilities are already available.

##### C. Windows-native curl.exe

The Windows-native curl executable provides HTTPS software acquisition capabilities.

It is used to download:

- Git for Windows installation media, when required.
- Ubuntu release checksum manifests.
- Ubuntu checksum manifest signatures.
- Ubuntu archive signing key material.
- Original Ubuntu installation ISO images.

The acquisition procedures use the explicitly identified Windows executable rather than the Windows PowerShell curl alias.

The download procedures validate acquisition results and support controlled recovery from incomplete transfers.

A successful HTTPS download alone does not establish software authenticity.

##### D. PowerShell cryptographic hashing

The PowerShell Get-FileHash cmdlet calculates SHA-256 cryptographic digests.

The installation procedures use SHA-256 to verify:

- Published installation scripts.
- Downloaded software installers.
- Ubuntu installation ISO images.
- Generated NoCloud configuration files.
- Generated NoCloud seed ISO images.

A calculated checksum must be compared against an appropriate trusted reference.

For Ubuntu installation media, the expected SHA-256 checksum is obtained from an authenticated Canonical checksum manifest.

##### E. Windows Authenticode verification

Windows Authenticode provides digital signature verification for supported Windows executables.

The installation uses Get-AuthenticodeSignature to verify the Git for Windows installer and examine its publisher information.

A valid signature must be associated with the expected publisher. Signature status alone is not sufficient to establish that an installer is the intended software release.

##### F. Windows Image Mastering API 2.0

Windows IMAPI 2.0 provides native Windows optical media image creation capabilities.

The installation uses the IMAPI file-system image COM interface to generate a NoCloud seed ISO containing:

- The CIDATA volume label.
- ISO9660 and Joliet filesystem representations.
- The exact root filename user-data.
- The exact root filename meta-data.

The generated ISO supplies machine-specific Ubuntu installation configuration.

IMAPI does not modify or rebuild the original Ubuntu installation ISO.

The required IMAPI capability is verified before seed generation. No separate ISO creation application is required.

##### G. Git for Windows

Git for Windows is a required software prerequisite for this installation approach.

Although Git provides source control functionality, the Ubuntu installation procedure primarily requires several utilities distributed with Git for Windows.

These utilities provide OpenPGP verification, Linux-compatible password hash generation and supporting runtime functionality.

An existing compatible and verified Git for Windows installation may be reused.

If the required software is missing or unsuitable, follow the acquisition, authentication and installation procedures in AWX-002.2.3 and AWX-002.2.4.

Do not automatically upgrade an existing installation merely because a newer release is available.

##### H. GnuPG — gpg.exe

GnuPG provides OpenPGP cryptographic functionality.

The installation uses GnuPG to inspect signing key material, identify authorized signing keys and prepare the trusted verification keyring used to authenticate Ubuntu release metadata.

The verification procedures use the complete authorized signing key fingerprint rather than relying only on a short key identifier or displayed key name.

##### I. GnuPG verification utility — gpgv.exe

The GnuPG verification utility verifies OpenPGP signatures using explicitly supplied trusted key material.

Canonical distributes a checksum manifest and a corresponding detached OpenPGP signature.

The installation verifies the signature before trusting the expected Ubuntu ISO checksum.

The verification keyring must contain only appropriately authorized signing keys.

A successful signature verification does not eliminate the need to verify the downloaded ISO against the authenticated checksum.

##### J. OpenSSL — openssl.exe

OpenSSL provides cryptographic functionality used to generate the Linux installation account password hash.

The Ubuntu Autoinstall identity configuration requires a compatible password hash rather than a plaintext password.

The installation generates a salted SHA-512 crypt password hash using the validated OpenSSL capability.

The customer enters the password locally during the designated configuration procedure.

Plaintext passwords and generated password hashes must not be published to GitHub or included in public verification evidence.

##### K. Git path conversion utility — cygpath.exe

Some utilities supplied by Git for Windows use a Unix-compatible runtime environment.

The cygpath utility converts Windows filesystem paths into the path representation expected by those utilities.

The installation uses explicit path conversion where required to ensure that GnuPG accesses the intended files and directories.

Customers do not need to install a separate MSYS2 environment.

##### L. GnuPG configuration utility — gpgconf.exe

The GnuPG configuration utility provides supporting management capabilities for GnuPG runtime components.

The installation uses isolated GnuPG working directories and controlled runtime cleanup where required.

This avoids relying on or unnecessarily modifying a customer's existing personal GnuPG configuration.

##### M. Software that is not required

The installation does not require:

- Windows Subsystem for Linux.
- A separate Linux virtual machine for media preparation.
- A standalone MSYS2 installation.
- Cygwin.
- xorriso.
- genisoimage.
- Windows Assessment and Deployment Kit.
- oscdimg.
- A customized Ubuntu installation ISO.

##### N. Expected outcome

Understand which software components are required, why they are required and how they participate in Ubuntu installation.

Do not download or install additional software during this instructional step.

Continue to AWX-002.2.2 — Verify existing Windows capabilities.

##### Software dependency and prerequisite identifiers

| Identifier | Required capability | Distribution | Separate installation required? |
|---|---|---|---|
| PRE-001 | Windows PowerShell 5.1 x64 | Windows | No |
| PRE-002 | Hyper-V PowerShell module | Windows optional feature | Covered by AWX-001 |
| PRE-003 | Windows-native curl.exe | Windows | Normally no |
| PRE-004 | SHA-256 hashing (Get-FileHash) | Windows PowerShell | No |
| PRE-005 | Windows IMAPI 2.0 | Windows | Normally no |
| PRE-006 | Git for Windows | Third-party installer | If absent or unsuitable |
| PRE-007 | GnuPG | Git for Windows | No additional installer |
| PRE-008 | GnuPG verification utility | Git for Windows | No additional installer |
| PRE-009 | OpenSSL | Git for Windows | No additional installer |
| PRE-010 | cygpath | Git for Windows | No additional installer |
| PRE-011 | gpgconf | Git for Windows | No additional installer |
| PRE-012 | Windows Authenticode verification | Windows PowerShell | No |

Git for Windows is the only additional software package expected on an already prepared Windows Hyper-V host. Exact compatible software versions and acquisition pins are established in subsequent procedures.

##### How Ubuntu software authenticity is established

1. Establish the trusted signing key using the complete authorized fingerprint.
2. Acquire SHA256SUMS and SHA256SUMS.gpg.
3. Authenticate the checksum manifest against the authorized signing key.
4. Extract the expected SHA-256 for the exact selected ISO filename.
5. Acquire the original, unmodified Ubuntu ISO.
6. Calculate the downloaded ISO SHA-256 and compare with the authenticated expected value.
7. Make the verified ISO available to subsequent installation procedures.

Executable acquisition and verification procedures are provided in AWX-002.4 and AWX-002.5. Customers do not repeat exploratory OpenPGP or IMAPI experiments.


#### AWX-002.2.2 — Verify existing Windows capabilities

##### A. Purpose and execution target

Verify the native Windows software capabilities required to acquire, authenticate and prepare Ubuntu installation media and discover existing Git for Windows candidates. Execute on the intended physical Windows Hyper-V host, not inside a VM or on an unrelated workstation. This is read-only capability verification: no software installation, persistent Windows configuration changes, ISO generation or VM provisioning. The caller and invocation download temporary script files for local execution and evidence.

##### B. Prerequisites and execution environment

Complete applicable AWX-001 host preparation and AWX-002.2.1. Have an administrative Windows account and HTTPS access to the published GitHub scripts. Git itself is not required to retrieve the scripts. Use 64-bit Windows PowerShell 5.1 Desktop. Later PowerShell compatibility testing is deferred until AWX implementation is complete; this is not a finding of incompatibility.

Open Start, search for Windows PowerShell (not Windows PowerShell (x86) or PowerShell 7), right-click, select Run as administrator and approve UAC if displayed. Keep the window open.

```powershell
$PSVersionTable
[Environment]::Is64BitProcess
$env:COMPUTERNAME
```

Expect PSVersion 5.1.x, PSEdition Desktop and True for the 64-bit process check. If incorrect, reopen the correct shell.


###### B.1 Execution environment, working directory and file destinations

| Requirement | Required value or behavior |
|---|---|
| Execution host | Intended physical Windows Hyper-V host |
| Execution shell | Windows PowerShell 5.1 Desktop, 64-bit |
| Execution privileges | Run as administrator |
| Working directory | Any directory; no change of directory required |
| Local Git repository | Not required |
| Git for Windows | Not required to execute this verification procedure |
| Download destination | Current execution account's Windows temporary directory, $env:TEMP |
| Local permissions | Read and write temporary script files and execute them subject to Windows execution policy |
| Downloaded script retention | Retained locally for verification and troubleshooting |

The default elevated PowerShell prompt, for example `PS C:\WINDOWS\system32>`, is suitable. Do not navigate to a repository or installation directory solely to execute the customer caller. The caller and invocation construct absolute paths to uniquely named temporary script files and execute those paths.

To display the current working directory and actual temporary directory:

```powershell
Get-Location
$env:TEMP
```

An example temporary directory is `C:\Users\Administrator\AppData\Local\Temp`. The actual location depends on the execution account and environment. The directory must exist and be accessible to that account. Both downloaded paths are printed during execution. Retain downloaded files and execution evidence locally; do not publish machine-specific paths or other private evidence.

###### B.2 GitHub access and authentication requirements

The Secure Headway infrastructure repository is public. The customer caller retrieves scripts directly over HTTPS from GitHub using anonymous public read access. It does not use Git commands, a local clone, or GitHub credentials.

| Access requirement | Required? |
|---|---|
| GitHub account or sign-in | No |
| GitHub password, personal access token or SSH key | No |
| Repository membership or write permissions | No |
| Internet connectivity to GitHub | Yes, for the published caller |
| DNS resolution of required endpoints | Yes |
| Outbound HTTPS (TCP 443), directly or through an authorized proxy | Yes |
| Valid TLS certificate trust | Yes |

| Endpoint | Purpose |
|---|---|
| github.com | Read the published installation runbook and repository documentation online |
| raw.githubusercontent.com | Retrieve the pinned invocation and implementation script bytes |

Organizations with restrictive firewalls or proxies may need to authorize access to these endpoints. Follow organizational network and proxy policies; do not disable TLS certificate verification or bypass security controls. An authenticated organizational proxy may require its own credentials, even though GitHub itself does not. If the repository becomes private, this anonymous retrieval design must be revised.

###### B.3 Verify network and anonymous download access

From the same elevated Windows PowerShell window, optionally diagnose direct TCP connectivity:

```powershell
Test-NetConnection -ComputerName raw.githubusercontent.com -Port 443
```

Expected result for direct connectivity: `TcpTestSucceeded : True`. This does not prove HTTPS retrieval or file authenticity. A proxy-only environment may permit HTTPS retrieval even if the direct TCP test fails.

Verify actual HTTPS access to the published implementation script without saving or executing it:

```powershell
$Url = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/b0d2b2f9d61636d36bf270a25877b58b2454cd49/documentation/installation/installation-runbook-scripts/AWX-002.2.2-R01.ps1'

$Response = Invoke-WebRequest -Uri $Url -UseBasicParsing -ErrorAction Stop
$Response.StatusCode
```

Expected HTTP status: 200. The response is retrieved into memory; this command does not execute the script or save a script file. A successful response establishes access to that resource, not its integrity or authenticity. The published caller and invocation independently enforce their pinned SHA-256 and syntax checks. If retrieval fails, resolve DNS, firewall, proxy, TLS trust or repository access issues before proceeding. No GitHub credentials are required for the public repository.

##### C. Obtain and validate parameters

| Parameter | Type | Acquisition | Purpose | Where supplied | Sensitivity |
|---|---|---|---|---|---|
| ComputerName | String | Automatically discovered | Compare expected and observed Windows host name | Customer caller, passed through invocation to implementation | Environment-specific; retain locally |
| ExecutionApproved | Boolean | Runbook default true | Execute verification or prepare only | Customer caller, passed to invocation | Not sensitive |

**ComputerName:** Run the following command to obtain the Windows NetBIOS computer name.

```powershell
$env:COMPUTERNAME
```

Example: HYPERV-HOST-01. Alternatively open Settings > System > About and locate Device name. Confirm that the displayed name identifies the intended physical host. Automatic discovery is not independent proof of physical identity. The caller assigns the value automatically; no customer edit is required.

**ExecutionApproved:** The caller sets this to the Boolean value shown below.

```powershell
$ExecutionApproved = $true
```

True prepares, validates and executes the read-only verification. False optionally prepares and validates the implementation without executing capability checks. Do not use quoted strings. No modification is required for normal execution. Preparation PASS is not capability verification PASS.

##### D. Verification activities

| ID | Activity | Prerequisite |
|---|---|---|
| WIN-V01 | Windows platform and expected host | Execution safety |
| WIN-V02 | PowerShell 5.1 Desktop x64 | PRE-001 |
| WIN-V03 | Administrative privileges | Execution safety |
| WIN-V04 | Hyper-V cmdlet discovery and read-only host query | PRE-002 |
| WIN-V05 | Explicit Windows-native curl, HTTPS and Largefile | PRE-003 |
| WIN-V06 | SHA-256 known-value test in memory | PRE-004 |
| WIN-V07 | Authenticode cmdlet availability | PRE-012 |
| WIN-V08 | IMAPI 2.0 COM activation | PRE-005 |
| WIN-V09 | ISO9660/Joliet bitmask, CIDATA label, session start block and root | PRE-005 |
| WIN-V10 | Git candidates from standard directories, PATH and known registry locations | PRE-006 discovery only |

Mandatory failures stop subsequent checks. COM cleanup is independently guarded and must pass for overall PASS. Missing Git candidates alone do not fail native Windows verification. PRE-007–011 are verified later in AWX-002.2.5.

##### E. Script architecture and immutable release references

The customer executes only the caller below. It retrieves the invocation script, verifies SHA-256 and syntax, and rechecks integrity immediately before execution. The invocation repeats these checks for the implementation and passes ComputerName. ExecutionApproved controls execution at the invocation layer. No separate Git clone or manual script download is required.

```mermaid
flowchart TD
    A[Identify host and open elevated PowerShell] --> B[Customer caller AWX-002.2.2.2]
    B --> C[Retrieve and verify invocation]
    C --> D[Invocation AWX-002.2.2.1]
    D --> E[Retrieve and verify implementation]
    E --> F{Execution enabled?}
    F -->|No| G[Preparation only]
    F -->|Yes| H[Implementation AWX-002.2.2]
    H --> I[Review capability results and Git discovery]
```

| Script | Immutable commit | SHA-256 of published bytes |
|---|---|---|
| [AWX-002.2.2-R01.ps1](https://github.com/jshealysh/secureheadway-infrastructure/blob/b0d2b2f9d61636d36bf270a25877b58b2454cd49/documentation/installation/installation-runbook-scripts/AWX-002.2.2-R01.ps1) | b0d2b2f9d61636d36bf270a25877b58b2454cd49 | F33B5E58B19383F856E895E7E1AA5417E11BD31BA30A381728834A1780A44D4B |
| [AWX-002.2.2.1-R01.ps1](https://github.com/jshealysh/secureheadway-infrastructure/blob/e67080244f55ce3ca4b0e4e56cf348af51c1eb00/documentation/installation/installation-runbook-scripts/AWX-002.2.2.1-R01.ps1) | e67080244f55ce3ca4b0e4e56cf348af51c1eb00 | 9950647F797ECAF21779F2735EBC279A759F79C869F5E4471DE023180968A08A |

##### F. AWX-002.2.2.2 R01 — Customer caller

Copy the entire block into the elevated Windows PowerShell window. Keep release metadata unchanged. No separate preparation run is required.

```powershell
& {
    # AWX-002.2.2.2 R01 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-002.2.2.2 R01 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Read-only procedure: true executes after all checks; false optionally prepares only.
        $ExecutionApproved = $true

        # 2. Reject wrong target, shell, privilege or invalid approval before download.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion.Major -ne 5 -or
            $PSVersionTable.PSVersion.Minor -ne 1 -or
            -not [Environment]::Is64BitProcess) {
            throw 'Use 64-bit Windows PowerShell 5.1.'
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        if ([string]::IsNullOrWhiteSpace($ComputerName) -or
            $ComputerName -ne $env:COMPUTERNAME) {
            throw 'Missing or inconsistent observed NetBIOS name.'
        }
        if ($ExecutionApproved -isnot [bool]) { throw 'ExecutionApproved must be Boolean.' }

        # 3. RELEASE METADATA - fixed values; never substitute a moving branch.
        $SourceCommit = 'e67080244f55ce3ca4b0e4e56cf348af51c1eb00'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-002.2.2.1-R01.ps1'
        $ExpectedSHA256 = '9950647F797ECAF21779F2735EBC279A759F79C869F5E4471DE023180968A08A'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-002.2.2.1-R01-' + [guid]::NewGuid().ToString() + '.ps1'
        )
        Invoke-WebRequest -Uri $Url -OutFile $InvocationPath -UseBasicParsing
        Write-Host "Invocation commit: $SourceCommit"
        Write-Host "Invocation source: $RelativePath"
        Write-Host "Invocation local path: $InvocationPath"
        $actual = (Get-FileHash -LiteralPath $InvocationPath -Algorithm SHA256).Hash
        Write-Host "Invocation SHA256: $actual"
        if ($actual -ne $ExpectedSHA256) { throw 'Invocation checksum mismatch.' }

        # 5. Parse without executing; reject any syntax errors.
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile(
            $InvocationPath, [ref]$tokens, [ref]$errors
        )
        if ($null -ne $errors -and $errors.Count -gt 0) {
            $errors | Out-Host
            throw 'Invocation syntax validation failed.'
        }
        Write-Host 'Invocation integrity and syntax: PASS'

        # 6. Recheck immediately before invocation and pass both values explicitly.
        # The child performs its own executable integrity and approval checks.
        # Do not bypass execution policy; retain files for private evidence.
        if ((Get-FileHash -LiteralPath $InvocationPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) {
            throw 'Pre-invocation checksum mismatch.'
        }
        Write-Host "Observed NetBIOS name: $ComputerName"
        Write-Host "Execution approved: $ExecutionApproved"
        & $InvocationPath -ComputerName $ComputerName -ExecutionApproved $ExecutionApproved
        if ($ExecutionApproved) { $status = 'EXECUTION PASS' }
        else { $status = 'PREPARATION PASS' }
    } finally {
        Write-Host "=== END AWX-002.2.2.2 R01 | Windows host | $status ==="
    }
}
```

##### G. Expected results and evidence

Illustrative successful implementation output (not observed runtime evidence):

```text
Expected checks:     10
Passed checks:       10
Failed checks:       0
Not executed checks: 0
COM cleanup:         PASS
Git discovery:       CANDIDATE DETECTED - COMPATIBILITY PENDING
Overall result:      PASS
=== END AWX-002.2.2 R01 | Windows host | PASS ===
=== END AWX-002.2.2.1 R01 | Windows host | EXECUTION PASS ===
=== END AWX-002.2.2.2 R01 | Windows host | EXECUTION PASS ===
```

Review all ten individual checks, cleanup and all three completion markers. Retain complete output from the caller BEGIN through its END, including both script hashes, syntax results and any errors, privately. No formal customer acceptance document is required.

##### H. Troubleshooting and limitations

| Failure | Action |
|---|---|
| WIN-V01 | Confirm the intended physical Windows host |
| WIN-V02 | Open 64-bit Windows PowerShell 5.1 |
| WIN-V03 | Run as administrator |
| WIN-V04 | Review AWX-001 Hyper-V preparation |
| WIN-V05 | Investigate native curl, HTTPS and Largefile capabilities |
| WIN-V06 | Investigate SHA-256 known-value mismatch |
| WIN-V07 | Investigate Authenticode cmdlet availability |
| WIN-V08 | Investigate IMAPI COM activation |
| WIN-V09 | Investigate IMAPI filesystem configuration |
| WIN-V10 | Investigate discovery errors |
| COM cleanup | Investigate reported resource release errors |
| Download, hash or parser failure | Stop; verify access and published source; never replace the expected digest with the observed digest |
| Execution policy failure | Follow authorized Windows policy procedures; do not bypass policy or automatically unblock scripts |

FAIL and NOT EXECUTED are distinct; later checks may not run after a failure. Do not continue with dependent procedures until mandatory failures are resolved. Git discovery is not exhaustive, and multiple paths can identify the same installation. curl version output does not establish external connectivity. Authenticode availability does not authenticate an installer. IMAPI configuration does not prove successful ISO generation.

##### I. Continue

If Git is NOT DETECTED, check whether a nonstandard or portable installation exists before deciding acquisition is required. If absent, follow AWX-002.2.3 and AWX-002.2.4. If a candidate is detected, identify the intended installation and evaluate authenticity and compatibility before reuse in AWX-002.2.5; if unsuitable, follow the conditional acquisition and installation procedures. Do not upgrade solely because a newer release exists. Continue only after mandatory Windows checks pass. Full prerequisite readiness is established in AWX-002.2.6.


#### AWX-002.2.3.1 — Explain Git for Windows selection and reuse requirements

##### A. Purpose

Git for Windows provides several software utilities required to prepare, authenticate and configure Ubuntu Server installation media. Although primarily a source control application, this procedure uses its bundled utilities for cryptographic verification, Linux password hash generation and Windows-to-Unix path conversion. The customer is not required to use Git for source control, clone the Secure Headway repository or establish a GitHub account. An existing installation may be reused when authenticity, integrity, security suitability and required capabilities can be satisfactorily established.

##### B. Relationship to the Ubuntu installation architecture

```mermaid
flowchart TD
    G[Git for Windows] --> A[gpg, gpgv, cygpath, gpgconf]
    G --> B[OpenSSL SHA-512 crypt password hash]
    A --> C[Authenticated original Ubuntu Server ISO]
    W[Windows curl and SHA-256] --> C
    B --> D[NoCloud user-data and meta-data]
    D --> E[NoCloud seed ISO]
    I[Windows IMAPI 2.0] --> E
    C --> F[Hyper-V Ubuntu Server installation]
    E --> F
```

Git for Windows supplies supporting utilities; it does not create the seed ISO directly. Windows IMAPI 2.0 performs that operation through PowerShell. The original Ubuntu Server ISO remains unmodified.

##### C. Required software components

| Identifier | Executable | Required purpose |
|---|---|---|
| PRE-006 | git.exe | Identify the installed Git distribution and version |
| PRE-007 | gpg.exe | Inspect OpenPGP public keys and validate fingerprints |
| PRE-008 | gpgv.exe | Verify the digital signature of Ubuntu's published checksum file |
| PRE-009 | openssl.exe | Generate Linux-compatible SHA-512 crypt password hashes |
| PRE-010 | cygpath.exe | Convert Windows filesystem paths into paths understood by bundled utilities |
| PRE-011 | gpgconf.exe | Manage isolated GnuPG configuration and terminate associated background processes when required |

###### C.1 Typical installation directory structure

```text
C:\Program Files\Git
  cmd\git.exe
  usr\bin\gpg.exe
  usr\bin\gpgv.exe
  usr\bin\openssl.exe
  usr\bin\cygpath.exe
  usr\bin\gpgconf.exe
```

This is illustrative. Discover and validate actual paths on the customer's host. Installation in this particular directory is not required.

##### D. Software version selection policy

| Policy | Application |
|---|---|
| Capability-based selection | Existing Git for Windows installations |
| Version-pinned selection | Newly acquired Git for Windows installers |

###### D.1 Existing installations

An existing installation is not automatically rejected because its version differs from the development reference version. Reuse is permitted for administrator-trusted installations meeting the minimum version 2.56.1.2 and R02 prerequisite checks. Independent installed-file auditing and vulnerability evaluation are deferred.

###### D.2 New installations

When acquisition is necessary, the procedure identifies a specific approved release. Authenticate and verify the selected installer before execution. Do not substitute an arbitrary newer or older installer without establishing suitability.

###### D.3 Research reference versions

| Software | Reference version |
|---|---|
| Git for Windows | 2.56.1.2 |
| GnuPG | 2.4.9 |
| OpenSSL | 4.1.0 |

These are tested research reference versions. Git for Windows 2.56.1.2 is also the minimum supported version; the other reference versions are not mandatory minimums. Formal compatibility is established through required capability verification.

##### E. Existing installation reuse requirements

| Identifier | Requirement |
|---|---|
| GIT-R01 | The intended Git installation can be uniquely identified. |
| GIT-R02 | The installation directory and executable paths can be established. |
| GIT-R03 | The installed software version can be determined. |
| GIT-R04 | Administrator confirms existing software is from a trusted source. |
| GIT-R05 | Independent installed-file integrity auditing deferred for manual prerequisite checks. |
| GIT-R06 | Minimum supported version enforced; independent vulnerability evaluation deferred. |
| GIT-R07 | All required bundled executables are available. |
| GIT-R08 | The required software capabilities pass functional verification. |
| GIT-R09 | The installed versions, verification results and reuse decision are recorded. |

###### E.1 What does not establish suitability?

| Observation | Limitation |
|---|---|
| Git appears in Windows installed applications | Does not establish installed file integrity. |
| git.exe exists | Does not establish authenticity. |
| Git is available through PATH | Does not establish which installation should be trusted. |
| Git reports a version number | Does not establish security or compatibility. |
| An executable has a SHA-256 checksum | Requires a trusted reference checksum for comparison. |
| An installer has a valid digital signature | Does not independently establish integrity of previously installed files. |
| All required utilities exist | Does not establish their functional capabilities. |

R02 establishes practical prerequisite readiness, not independent security certification.

##### F. New installation acquisition requirements

If a trusted installation is confirmed below the approved minimum or Git is confirmed absent, acquire an approved distribution. Verification failure or unknown origin requires investigation rather than automatic acquisition or setup.

| Identifier | Requirement |
|---|---|
| GIT-A01 | Select an approved Git for Windows release. |
| GIT-A02 | Establish the official distribution source. |
| GIT-A03 | Identify the appropriate installer architecture. |
| GIT-A04 | Establish the expected installer filename and version. |
| GIT-A05 | Establish a trusted expected SHA-256 checksum. |
| GIT-A06 | Download the installer through HTTPS. |
| GIT-A07 | Verify the downloaded installer's SHA-256 checksum. |
| GIT-A08 | Verify the installer's Authenticode signature. |
| GIT-A09 | Verify the expected publisher identity. |
| GIT-A10 | Evaluate certificate and timestamp information. |
| GIT-A11 | Record the acquisition and authentication results. |
| GIT-A12 | Prevent installer execution when mandatory verification fails. |

Acquisition and authentication do not authorize execution. Installation is a separate conditional activity under AWX-002.2.4.

##### G. Official distribution sources

| Resource | Purpose |
|---|---|
| [Git for Windows](https://gitforwindows.org/) | Official project website |
| [Git for Windows GitHub repository](https://github.com/git-for-windows/git) | Official project source repository |
| [Git for Windows releases](https://github.com/git-for-windows/git/releases) | Published release information and installer assets |

Do not obtain the installer from unrelated third-party download websites. The exact approved release, asset, checksum and publisher verification requirements are specified in AWX-002.2.3.3–.5 below.

##### H. Customer selection and continuation process

```mermaid
flowchart TD
    A[Review Git discovery results] --> B{Candidate available?}
    B -->|No| C[Confirm absence or discover manually]
    B -->|Yes| D[AWX-002.2.3.2 Evaluate existing Git]
    C -->|Candidate found| D
    C -->|Absent| F[AWX-002.2.3.3-5 Acquire and authenticate]
    D --> E{Readiness disposition}
    E -->|Upgrade required| F
    E -->|Verification failed| S[Stop and investigate]
    E -->|READY| R[AWX-002.2.3.6 Readiness disposition]
    F --> R
    R -->|Reuse| G[AWX-002.2.5 Reuse READY evidence or rerun after installation]
    R -->|Install required and authenticated| H[AWX-002.2.4 Install Git]
    H --> G
```

| Customer environment | Required action |
|---|---|
| One existing candidate discovered | Evaluate the existing installation. |
| Multiple candidates discovered | Identify the intended installation before evaluation. |
| No candidate discovered | Check for nonstandard installations before concluding Git is absent. |
| Existing installation eligible for reuse | Skip acquisition and installation; verify bundled capabilities. |
| Existing trusted installation below baseline | Follow conditional authenticated acquisition and upgrade. |
| Existing installation of unknown origin or verification failed | Stop and investigate before any separately authorized corrective action. |
| No existing installation | Acquire and authenticate an approved installer. |
| Installer authentication fails | Stop; investigate before installation. |
| Bundled capability verification fails | Stop dependent activities and resolve the failure. |

R02 READY satisfies bundled prerequisite verification; do not repeat successful checks.

##### I. Execution environment and access requirements

This is an instructional activity; no PowerShell execution is required. Subsequent executable procedures use:

| Requirement | Value |
|---|---|
| Execution host | Intended physical Windows Hyper-V host |
| Execution shell | Windows PowerShell 5.1 Desktop x64 |
| Execution privileges | Administrator |
| Working directory | Any directory unless explicitly stated otherwise |
| GitHub account | Not required for public script retrieval |
| Repository permissions | Anonymous public read |
| Network access | HTTPS to applicable official distribution endpoints |
| Script download location | $env:TEMP |
| Installer download location | Established during acquisition |
| Evidence retention | Retain verification results locally |

Each executable procedure identifies its specific network endpoints, input parameters, file destinations, required permissions, expected results and troubleshooting instructions.

##### J. Completion and continuation

Complete this activity by understanding the software selection and reuse requirements. No formal customer acceptance document, additional discovery script, software download or installation is required at this stage. Continue according to the Git discovery results obtained during AWX-002.2.2.


#### AWX-002.2.3.2 — Determine existing Git for Windows suitability

##### A. Purpose

Determine whether Git for Windows is ready for use or requires installation, upgrade or further investigation. One read-only PowerShell procedure performs the evaluation. No separate inventory report or additional directory is required.

##### B. Evaluation

The procedure assumes an administrator-trusted existing installation, discovers it, checks the minimum version and probes required utilities. Do not run against suspect software. READY is functional prerequisite readiness, not independent security certification. The procedure does not install, upgrade, repair or uninstall software.

##### C. Results and continuation

| Result | Customer action |
|---|---|
| READY | Skip acquisition and installation; use the READY result for AWX-002.2.3.6 and AWX-002.2.5 without rerunning. |
| UPGRADE REQUIRED | Follow conditional approved release acquisition and authentication. |
| INSTALLATION REQUIRED | Follow conditional approved release acquisition and authentication. |
| VERIFICATION FAILED | Stop and resolve the reported issue; do not automatically repair or install. |

```mermaid
flowchart TD
    A[Run readiness check] --> B{Result}
    B -->|READY| C[AWX-002.2.3.6 Readiness disposition]
    B -->|Upgrade or installation required| D[AWX-002.2.3.3-5 Acquire and authenticate]
    B -->|Verification failed| E[Stop and resolve issue]
    D --> C
    C -->|Reuse| F[AWX-002.2.5 Reuse READY evidence or rerun after installation]
    C -->|Authenticated installer required| G[AWX-002.2.4 Install or upgrade]
    G --> F
```

##### D. Execution environment

Use elevated Windows PowerShell 5.1 Desktop x64 on the intended physical Hyper-V host. Public script retrieval uses HTTPS and unique temporary files under $env:TEMP. Retain console results locally. No GitHub account, persistent JSON report or new installation directory is required.

##### E. Continue

Execute the single block in section G. No formal customer acceptance is required.

##### F. Minimum supported Git for Windows version

The minimum project-supported version is 2.56.1.2. Earlier versions require upgrade. Equal or later versions continue readiness verification; a newer version is not automatically downgraded. Unknown versions fail verification. This project baseline supersedes earlier version-selection language that did not specify a minimum. Meeting the minimum alone does not establish required capabilities. The customer does not configure the minimum version.


##### G. Single-script readiness procedure — R02

Use elevated Windows PowerShell 5.1 x64 on the intended physical Hyper-V host. Any working directory is acceptable. HTTPS access to raw.githubusercontent.com and read/write access to $env:TEMP are required. No manual download, GitHub account, separate invocation or preparation exercise. Run only if existing software was installed from a trusted source; otherwise stop and investigate before any separately authorized acquisition. This replaces independent installed-file auditing and vulnerability assessment for this manual prerequisite. Installer authentication remains required for new installation or upgrade.

Copy the entire block below into the console. For normal unique discovery, no selection is needed for the initial readiness check. If multiple candidates exist, or the trusted custom installation is not discovered, set the session variable to its administrator-confirmed local `cmd\git.exe` path before retrying (replace the example with your actual path):

```powershell
$AWXGitExecutablePath = 'D:\YourGitLocation\cmd\git.exe'
```

After READY, set the same variable using the exact path printed by GIT-V02 before AWX-002.4, AWX-002.5 and AWX-002.6–12 (replace the example path above with that output). Record it locally and restore the variable if you open a new console. No new persistent configuration file or repeated entry is needed. If a later path differs, stop and re-establish trusted READY before continuing. This prevents an already verified distribution being silently replaced by a different discovery candidate.

```powershell
& {
    # Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64.
    $ErrorActionPreference = 'Stop'
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
    } finally { $identity.Dispose() }
    # Fixed release references; do not change the expected checksum.
    $Commit = '9c376380d9b4927431416f4a68b2570819e9adfa'
    $ExpectedSHA256 = 'F35282BA34F6007486B24469B1C046AAD9855C2C1467107624C9A79CA8368C32'
    $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R02.ps1'
    $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/$RelativePath"
    # Download exact bytes to a unique temporary file.
    $ScriptPath = Join-Path $env:TEMP ('AWX-002.2.3.2-R02-' + [guid]::NewGuid().ToString() + '.ps1')
    Invoke-WebRequest -Uri $Url -OutFile $ScriptPath -UseBasicParsing
    if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) { throw 'Checksum mismatch.' }
    # Parse before execution; never bypass execution policy.
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($ScriptPath,[ref]$tokens,[ref]$errors)
    if ($null -ne $errors -and $errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
    if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) { throw 'Pre-execution checksum mismatch.' }
    Write-Host 'Script integrity and syntax: PASS'
    # No separate invocation script or preparation mode.
    $GitSelection = Get-Variable -Name AWXGitExecutablePath -ValueOnly -ErrorAction SilentlyContinue
    & $ScriptPath -GitExecutablePath ([string]$GitSelection)
}
```

Retain BEGIN/END output locally. READY means minimum version and utility startup probes, SHA512 crypt output format and path conversion passed. Full Ubuntu signature verification occurs later. INSTALLATION REQUIRED means no conventional candidate found; confirm no custom installation before installing. UPGRADE REQUIRED means below minimum. VERIFICATION FAILED means stop and investigate. If retrieval, checksum, syntax or execution policy fails, stop; do not bypass controls. No installation or upgrade is performed by this script. R01 preparation evidence is historical only.


#### AWX-002.2.3.3 — Select the approved Git installer (conditional)

Only if R02 reports INSTALLATION REQUIRED (and no suitable custom installation is present) or UPGRADE REQUIRED. READY skips sections .3–.5 and .4. VERIFICATION FAILED stops for investigation; it is not automatic authority to install or repair.

| Approved acquisition reference | Value |
|---|---|
| Upstream project | git-for-windows/git |
| Release | v2.56.1.windows.2 |
| Asset | Git-2.56.1.2-64-bit.exe |
| SHA-256 | `4666C08263A3D9E2B2631CC27A4B4B4FAC67CE9815470B8FE10219DC09BD8B1F` |
| Proposed Authenticode publisher to verify | Johannes Schindelin |
| Official release | https://github.com/git-for-windows/git/releases/tag/v2.56.1.windows.2 |

The [release API](https://api.github.com/repos/git-for-windows/git/releases/tags/v2.56.1.windows.2) and official release page publish the same exact asset checksum. A [public hash-specific certificate report](https://gridinsoft.com/online-virus-scanner/id/4666c08263a3d9e2b2631cc27a4b4b4fac67ce9815470b8fe10219dc09bd8b1f) corroborates the proposed publisher, not a local signature-validation result. Use Windows [Get-AuthenticodeSignature](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.security/get-authenticodesignature) and the native trust policy. This published procedure requires actual Windows Authenticode validation; a signed tag is not proof of the EXE signature. Before acquisition review the approved version's current upstream availability and relevant security advisories. Stop if it is unavailable, unsuitable or its publisher cannot be verified; do not substitute a newer asset or relax the pin. An approved change must follow the dependency review process. The minimum version and acquisition pin do not require downgrading an existing READY version.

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

An invalid/untrusted signature, publisher or hash mismatch, missing timestamp or nonmatching version stops the task; preserve the file privately for review, never execute it or add trust roots to force validation. Windows trust policy evaluates timestamped signatures; do not override its result. If the PowerShell session is lost, rerun the acquisition/authentication procedure before execution. Installer bytes and this conditional path have not yet been checked on Windows (AWX-CD-001B qualification pending).

#### AWX-002.2.3.6 — Determine installation readiness and continuation

Use the R02 final determination. READY: reuse existing Git; skip conditional acquisition and installation. UPGRADE REQUIRED or confirmed INSTALLATION REQUIRED: proceed only with the authenticated approved installer. VERIFICATION FAILED: stop and resolve; no automatic repair or downgrade. No separate persistent acceptance file is necessary.

#### AWX-002.2.4 — Install or upgrade Git (conditional, separate authorization)

Skip when existing Git is READY. Review the exact installer evidence, version and impact of upgrade before authorizing execution. Use the same elevated Windows PowerShell session and verified file from .3.4–.5. Keep its directory private; do not run any other installer. Opening the following block is the administrator's separately authorized installation action. The native interactive setup wizard controls setup and confirmation.

```powershell
$ErrorActionPreference = 'Stop'
if (-not $VerifiedGitInstaller -or -not (Get-Command Test-ApprovedGitInstaller -CommandType Function -ErrorAction SilentlyContinue)) {
    throw 'Repeat acquisition and authentication first.'
}
Test-ApprovedGitInstaller $VerifiedGitInstaller
$setup = Start-Process -FilePath $VerifiedGitInstaller -Wait -PassThru -WorkingDirectory (Split-Path $VerifiedGitInstaller -Parent) -ErrorAction Stop
try {
    if ($setup.ExitCode -ne 0) { throw "Git Setup exit code $($setup.ExitCode); stop and review." }
    Write-Host 'Git Setup completed; R02 readiness verification still required.'
} finally { $setup.Dispose() }
```

Use standard machine-wide Program Files\Git as the recommended new installation location, not a required location. Custom supported administrator-trusted locations can be reused; preserve the customer's existing repositories, credentials, settings and existing installation location where upgrading. Do not uninstall Git, alter PATH separately, force options or silently downgrade. Stop on cancellation, nonzero/unknown exit, or a requested restart; review restart separately. Setup exit zero does not establish readiness. Open a fresh elevated Windows PowerShell 5.1 x64 console, select the intended trusted Git executable if needed, and rerun the R02 readiness procedure before AWX-002.2.5. Continue only on READY; use the same GIT-V02 path for the later scripts as documented above.

#### AWX-002.2.5 — Verify bundled software capabilities

An existing R02 READY result satisfies this prerequisite activity; do not repeat checks. After a conditional installation or upgrade, run the same R02 procedure and continue only on READY. PRE-006–011 are covered at prerequisite level: Git runtime version, GPG/GPGV/GPGCONF startup, OpenSSL startup and SHA512 crypt output format, and cygpath conversion. Actual key inspection, signature verification and GnuPG configuration operations occur during AWX-002.4; actual password generation occurs during AWX-002.7. Startup does not prove signature verification.

#### AWX-002.2.6 — Verify prerequisite readiness and continue

Reuse the successful Windows capability results from AWX-002.2.2 (PRE-001–005 and PRE-012) and Git readiness results from AWX-002.2.3.2 (PRE-006–011). If both procedures passed and Git reports READY, proceed directly to AWX-002.3 — Establish the installation directory structure. Otherwise resolve the reported issue before proceeding. No additional script, repeated tests or formal customer acceptance required. Actual ISO authentication and seed creation remain later tasks.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-002 activity list](AWX-Installation-Runbook.md#43-installation-preparation-activities) · [Next after applicable checks: AWX-002.3](#awx-0023--establish-the-installation-directory-structure)



### AWX-002.3 — Establish the installation directory structure

Use elevated Windows PowerShell 5.1 x64 on the physical Hyper-V host. The inline invocation downloads the pinned implementation to a unique temporary file, verifies SHA256 and syntax, then executes it. No script edits required.

#### Installation environment and continuation

R02 preserves R01 directory and JSON behavior and establishes SECUREHEADWAY_INSTALLATION_CONFIG in Process and User scopes after verification. Process scope ends with the PowerShell process; User scope persists across shell closure and Windows restarts under the same account. Machine scope is not required or modified. Existing pointers are displayed; switching to a different path requires explicit confirmation. Deleting the artifact directory does not remove a persistent pointer. R02 can recreate the same selected path without clearing the pointer.

| ID | Governing requirement for remaining manual installation scripts |
|---|---|
| ENV-001 | Consistent Secure Headway variable naming. |
| ENV-002 | Configuration pointer in Process and User scopes. |
| ENV-003 | Automatically recover across sessions. |
| ENV-004 | Prompt for missing configuration only when necessary. |
| ENV-005 | Validate recovered configuration before use. |
| ENV-006 | Restore missing pointers after validation and authorization. |
| ENV-007 | Report installation-specific variables and scopes only. |
| ENV-008 | Document lifetime and recovery. |
| ENV-009 | Verify actual preceding activity prerequisites. |
| ENV-010 | Never store credentials or password hashes in environment variables. |
| ENV-011 | Confirm active installation switching; resolve conflicting pointers explicitly. |
| ENV-012 | Stop safely if configuration cannot be recovered. |
| ENV-013 | Retain installation pointers until installation completion. |
| ENV-014 | Provide documented cleanup at final installation closure. |
| ENV-015 | Display exact installation variables, values and scopes before removal. |
| ENV-016 | Require customer confirmation before removal. |
| ENV-017 | Remove only explicitly identified installation variables. |
| ENV-018 | Verify removal from current Process and persistent User scopes. |
| ENV-019 | Preserve configuration, artifacts, logs and evidence. |
| ENV-020 | Support validated reestablishment for subsequent activities. |

Final installation closure must integrate cleanup after successful AWX verification and explicit confirmation. Do not remove pointers during installation. Other open processes may retain inherited copies until closed; cleanup does not modify Machine scope. Retain InstallationConfiguration.json for future recovery. [AWX-011/012 R02 development candidate](AWX-Final-Verification-and-Closure-Guide.md) implements these cleanup requirements and documents validated reestablishment. Native Windows qualification pending.

Subsequent scripts must inspect both scopes, resolve conflicts before use, validate the JSON and its actual location, and restore missing pointers. If neither pointer is usable, request the full configuration path; if no valid configuration exists, direct the customer to AWX-002.3. A moved file is usable only if its location and contents satisfy the configuration layout; otherwise correct the configuration through the documented procedure. A pointer is not evidence of prior activity completion. These recovery requirements govern subsequent scripts; see the final verification and closure guide for the current candidate and explicit retained-path reuse.

#### Required customer inputs

| Input | Purpose | How to obtain | Example |
|---|---|---|---|
| InstallationRoot | Shared installation artifact root | Select a local fixed NTFS volume with at least 20 GiB free using File Explorer or Get-Volume; choose an absolute non-root directory | E:\Infrastructure |
| VMName | Machine-specific artifact directory and intended Ubuntu hostname | Select a new name; use Get-VM to check existing names; 1–63 lowercase ASCII letters, digits or hyphens, no edge hyphens or reserved Windows names | ubuntu-awx-02 |

UbuntuVersion is fixed at 24.04.5; no input required. The 20 GiB workspace minimum excludes VHDX capacity; select VM storage separately per AWX-001.8.3. Use a private administrator-controlled directory, not a shared writable location. Optional discovery commands:

```powershell
Get-Volume | Where-Object { $_.DriveLetter } | Select-Object DriveLetter,FileSystem,HealthStatus,@{Name='FreeGiB';Expression={[math]::Round($_.SizeRemaining / 1GB,2)}}
Get-VM | Select-Object Name,State
```

#### Execution

Copy the entire block below. Enter the requested values; invalid interactive values are retried. Enter Q to cancel (uppercase Q for VM name). Review paths and enter Y to authorize directory/configuration creation. Any other confirmation cancels. Explicit parameters are supported by the implementation but confirmation remains interactive.

```powershell
& {
    # Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64.
    $ErrorActionPreference = 'Stop'
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
    } finally { $identity.Dispose() }
    # Fixed release references; do not change the expected checksum.
    $Commit = '8c84c735218ff05fc6f408694326521c1a00d29b'
    $ExpectedSHA256 = 'E78C6AC8FA5F045767172AD707F5C1D4793BFBF2C59581309DA62AD1439976C6'
    $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-002.3-R02.ps1'
    $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/$RelativePath"
    # Download exact bytes to a unique temporary file.
    $ScriptPath = Join-Path $env:TEMP ('AWX-002.3-R02-' + [guid]::NewGuid().ToString() + '.ps1')
    Invoke-WebRequest -Uri $Url -OutFile $ScriptPath -UseBasicParsing
    if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) { throw 'Checksum mismatch.' }
    # Parse before execution; never bypass execution policy.
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($ScriptPath,[ref]$tokens,[ref]$errors)
    if ($null -ne $errors -and $errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
    if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) { throw 'Pre-execution checksum mismatch.' }
    Write-Host 'Script integrity and syntax: PASS'
    # No separate invocation script or preparation mode.
    & $ScriptPath
}
```

#### Expected results

Nine leaf directories: Ubuntu\24.04.5\Original, Trust, Verification; Tools\Installers, Verification; VirtualMachines\<VMName>\Configuration, Seed, Verification, Logs. The Configuration directory contains InstallationConfiguration.json with SchemaVersion, InstallationRoot, VMName and UbuntuVersion only. Retain the file locally and reuse validated values in subsequent activities. Never store passwords in this general configuration. Existing matching configuration is reused; conflicting configuration stops execution. Existing files are not overwritten. No VM or VHDX is created. Actual write access is established during creation, not guaranteed by preflight. On failure retain output; partial directories or a partial newly created configuration may remain; inspect before retrying, no automatic deletion. Expected END marker: `=== END AWX-002.3 R02 | PASS ===`. Retain output locally. Continue to AWX-002.4 only after PASS.



#### Verify environment persistence

After R02 reports PASS, close the elevated PowerShell window and reopen elevated Windows PowerShell 5.1 x64 under the same account. Run the read-only commands:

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

Process scope may already be populated by the new shell's parent or may be absent; neither alone is a failure. User scope must contain the expected path. This read-only test checks persistence and file existence, not full configuration authentication. Subsequent activities perform full validation. If environment persistence fails after directory creation, inspect the reported pointers and rerun R02; no automatic deletion or rollback. R01 remains historical accepted evidence; R02 runtime and fresh-shell persistence accepted on the demonstrated host; subsequent recovery validation pending.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-002 activity list](AWX-Installation-Runbook.md#43-installation-preparation-activities) · [Next after applicable checks: AWX-002.4](#awx-0024--acquire-and-authenticate-ubuntu-release-trust-artifacts)



### AWX-002.4 — Acquire and authenticate Ubuntu release trust artifacts

Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64 under the same account. Complete AWX-002.2 and AWX-002.3 first. Use an administrator-controlled workspace and trusted Git installation. No repeated configuration input normally required. If pointers conflict or are missing or reference a missing file, enter the full InstallationConfiguration.json path; Q cancels. Invalid JSON or layout stops execution; correct through AWX-002.3. Multiple Git candidates require the intended cmd/git.exe path via the optional GitExecutablePath parameter; see AWX-002.2.3.2 discovery instructions. Do not run against suspect software.

Review the active configuration, official HTTPS sources and destinations. Confirm any pointer switch and enter Y to authorize acquisition. The script stages the Ubuntu archive keyring, SHA256SUMS and SHA256SUMS.gpg, checks the approved primary fingerprint 843938DF228D22F7B3742BC0D94AA3F0EFE21092, verifies the detached signature and actual signing fingerprint, and extracts exactly one ubuntu-24.04.5-live-server-amd64.iso checksum. No ISO is downloaded. Existing artifacts are replaced only after authentication; promotion is not atomic across files. Old evidence is removed before promotion. On failure stop and rerun after correcting the issue; do not rely on old or partial evidence. Do not run simultaneous installation activities in the same workspace.

#### Execution

```powershell
& {
    # Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64.
    $ErrorActionPreference = 'Stop'
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
    } finally { $identity.Dispose() }
    # Fixed release references; do not change the expected checksum.
    $Commit = '9a98ecd5cc529a0f52e7e3ae6798a39f9b816728'
    $ExpectedSHA256 = 'FD374F368DDAE531E6D4F282F6130D51A70E0C1270D48E47E3489479571B368C'
    $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-002.4-R02.ps1'
    $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/$RelativePath"
    # Download exact bytes to a unique temporary file.
    $ScriptPath = Join-Path $env:TEMP ('AWX-002.4-R02-' + [guid]::NewGuid().ToString() + '.ps1')
    Invoke-WebRequest -Uri $Url -OutFile $ScriptPath -UseBasicParsing
    if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) { throw 'Checksum mismatch.' }
    # Parse before execution; never bypass execution policy.
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($ScriptPath,[ref]$tokens,[ref]$errors)
    if ($null -ne $errors -and $errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
    if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) { throw 'Pre-execution checksum mismatch.' }
    Write-Host 'Script integrity and syntax: PASS'
    # No separate invocation script or preparation mode.
    $GitSelection = Get-Variable -Name AWXGitExecutablePath -ValueOnly -ErrorAction SilentlyContinue
    if (-not $GitSelection) { throw 'Set AWXGitExecutablePath to the prior R02 READY path first.' }
    & $ScriptPath -GitExecutablePath ([string]$GitSelection)
}
```

#### Expected results

TRUST-V01 configuration, V02 directories, V03 tools, V04 keyring, V05 manifest, V06 signature, V07 approved key, V08 authentication, V09 signing identity, V10 exact ISO checksum, V11 evidence, V12 temporary cleanup: all PASS. Three trust files in Ubuntu/24.04.5/Trust and UbuntuTrustVerification.json in Ubuntu/24.04.5/Verification. Environment pointers reported and retained. Final marker: `=== END AWX-002.4 R02 | PASS ===`. Retain console output locally. AWX-002.5 must revalidate actual trust artifacts, not merely trust JSON. No VM or ISO creation. Historical R01 normal-path acceptance remains; R02 Windows syntax/runtime and negative-path qualification pending.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-002 activity list](AWX-Installation-Runbook.md#43-installation-preparation-activities) · [Next after applicable checks: AWX-002.5](#awx-0025--download-and-verify-the-original-ubuntu-iso)



### AWX-002.5 — Download and verify the original Ubuntu ISO

Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64 under the same account. Complete AWX-002.2–4 first. Use a private administrator-controlled NTFS workspace. No normal configuration inputs; missing/conflicting pointers or missing configuration file prompt for full path (Q cancels); invalid contents stop, see AWX-002.3. Multiple Git candidates require intended GitExecutablePath; see AWX-002.2.3.2. Review source, destination and authorization for replacement of invalid ISO/partial files. Do not run simultaneous installation activities. The ISO-specific exclusive lock protects cooperating ISO acquisitions, not other activities.

The R02 scripts require both authenticated signed metadata and the already approved Ubuntu ISO SHA-256 (97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8). A different authenticated hash stops before trust promotion or ISO acquisition; no automatic newer ISO. The acquisition script independently authenticates snapshots of the existing trust artifacts, compares the evidence, and verifies permanent trust hashes again before completion. It reuses a valid final ISO, promotes a valid partial, or attempts resume then fresh acquisition. At least 20 GiB free for download; valid existing images/partials can be reused without that reserve. A corrupt final is preserved until a verified replacement is available. Failed fresh downloads or checksum mismatches retain the partial for later recovery. A fresh download can take several minutes or longer; native curl output is captured, not streamed. Timeout two hours per attempt, 10 GiB download ceiling. No ISO modification, VM creation or trust artifact replacement. Old ISO evidence removed before acquisition/reverification; do not proceed on failure even if older evidence exists.

#### Execution

```powershell
& {
    # Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64.
    $ErrorActionPreference = 'Stop'
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
    } finally { $identity.Dispose() }
    # Fixed release references; do not change the expected checksum.
    $Commit = '9a98ecd5cc529a0f52e7e3ae6798a39f9b816728'
    $ExpectedSHA256 = '83D73C937EE46F1F1EEAE228FAD29A7AA24313417BC6B882FCF67DA7F8BDE850'
    $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-002.5-R02.ps1'
    $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/$RelativePath"
    # Download exact bytes to a unique temporary file.
    $ScriptPath = Join-Path $env:TEMP ('AWX-002.5-R02-' + [guid]::NewGuid().ToString() + '.ps1')
    Invoke-WebRequest -Uri $Url -OutFile $ScriptPath -UseBasicParsing
    if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) { throw 'Checksum mismatch.' }
    # Parse before execution; never bypass execution policy.
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($ScriptPath,[ref]$tokens,[ref]$errors)
    if ($null -ne $errors -and $errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
    if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) { throw 'Pre-execution checksum mismatch.' }
    Write-Host 'Script integrity and syntax: PASS'
    # No separate invocation script or preparation mode.
    $GitSelection = Get-Variable -Name AWXGitExecutablePath -ValueOnly -ErrorAction SilentlyContinue
    if (-not $GitSelection) { throw 'Set AWXGitExecutablePath to the prior R02 READY path first.' }
    & $ScriptPath -GitExecutablePath ([string]$GitSelection)
}
```

#### Expected results

ISO-V01 configuration, V02 directories/tools, V03 trust artifacts, V04 approved key, V05 signature, V06 signing identity, V07 checksum extraction, V08 trust evidence, V09 storage, V10 existing state, V11 acquisition/reuse, V12 prepromotion hash, V13 permanent hash, V14 evidence, V15 cleanup: all PASS. Permanent ubuntu-24.04.5-live-server-amd64.iso in Ubuntu/24.04.5/Original; UbuntuISOVerification.json in Ubuntu/24.04.5/Verification. No partial or temporary trust snapshot on success. Final marker: `=== END AWX-002.5 R02 | PASS ===`. Retain console output locally. Historical R01 fresh-download acceptance remains; R02 native Windows, resume, reuse, replacement and negative-path qualification pending. Continue to the consolidated AWX-002.6–12 procedure when its instructions are available. Do not create or start the VM yet.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-002 activity list](AWX-Installation-Runbook.md#43-installation-preparation-activities) · [Next after applicable checks: AWX-002.6–12](#awx-002612-r11--prepare-installation-artifacts)



<a id="awx-002612-r09--prepare-installation-artifacts"></a>

<a id="awx-002612-r10--prepare-installation-artifacts"></a>
<a id="awx-002612-r11--prepare-installation-artifacts"></a>

### AWX-002.6–12 R11 — Prepare installation artifacts

Run in elevated Windows PowerShell 5.1 x64 after AWX-002.1–5. One procedure collects configuration, generates the password hash and NoCloud files, creates and verifies the CIDATA ISO, and records readiness. No VM or VHDX creation. Use the same trusted Git path selected in AWX-002.2; R11 checks candidate layout, fixed local path, static/runtime version and bundled OpenSSL before collecting configuration and retains the exact public password-transport known-answer test. Review saved defaults, available resources, unused paths, external switch, unique IP/MAC and DHCP exclusions. Supply Linux identity, regional settings and SSH method. Key mode requires Ed25519 public key; password must be nonempty, matching, printable ASCII, at most 256 characters. The script lists required storage parents and automatically creates missing directories only after overall configuration confirmation. Use the clickable Select Folder option in a compatible classic Windows PowerShell console, or edit the directory text and press Enter. The native picker can create a folder immediately; cancelling later does not undo that creation. Enter directories separately from VHDX filenames. Existing empty VM directories are accepted; nonempty VM directories and existing disk destinations are rejected. OS and database disks may share a directory but must have distinct filenames. Missing storage parents are created after overall confirmation; empty parents may remain after failure. Do not create VHDX files manually. Confirm replacement when prompted. R11 retains corrected LF transport and requires the public known-answer test. Keep seed and credentials private. Some cross-field, path, MAC and SSH key errors still terminate; stop on failure.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/e44a2fc6994f1d0a042bdbe683e11c9a52a008ef/documentation/installation/installation-runbook-scripts/AWX-002.6-12-R11.ps1'
$expected = 'B5AA7D001DB3A5C39EC66CED67607077ABC0FA451CA17431251DB94B71C475BB'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'install.ps1'
try {
 Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
 $tokens=$null; $errors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
 if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
 Write-Host 'Script integrity and syntax: PASS'
 $GitSelection = Get-Variable -Name AWXGitExecutablePath -ValueOnly -ErrorAction SilentlyContinue
 if (-not $GitSelection) { throw 'Set AWXGitExecutablePath to the prior R02 READY path first.' }
 & $file -GitExecutablePath ([string]$GitSelection)
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```

**Capacity selection:** Enter at least four vCPUs (up to host logical processors). Static startup RAM must be at least 8 GiB; 12 GiB is recommended because assigned memory is not necessarily guest-visible memory. At least 1 GiB additional host RAM reserve is required (8 GiB recommended); the sum must fit actual available RAM. OS VHDX remains 25–65536 GiB with 80 GiB recommended. The database default, configured range and downstream database gates are unchanged. Invalid saved numeric suggestions are explained and removed from the prompt, not silently clamped; enter a valid value or cancel. AWX-003 and AWX-003V verify allocation and actual guest capacity.

Require `PWD-V05: PASS` and `READY_FOR_INSTALLATION` (readiness R11) before continuing. Actual installer acceptance is verified in AWX-003.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-002 activity list](AWX-Installation-Runbook.md#43-installation-preparation-activities) · [Previous: AWX-001](AWX-Installation-Runbook.md#3-prepare-the-hyper-v-host-awx-001) · [Next after PASS: AWX-003](AWX-Installation-Runbook.md#5-create-and-install-the-ubuntu-virtual-machine-awx-003)
