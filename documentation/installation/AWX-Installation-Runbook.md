# Secure Headway — AWX Installation Runbook

## 1. Overview

Review the [AWX external dependencies](../architecture/AWX-External-Dependencies.md) for the required software, versions, prerequisite checks and installation activities. Reuse suitable existing host software; follow the applicable installation procedures for managed components and resolve missing or untrusted dependencies before continuing.

This runbook provides step-by-step instructions for installing, configuring and verifying AWX on a Windows Hyper-V host.

AWX provides a centralized platform for managing and executing Ansible automation. It enables administrators to manage infrastructure, execute playbooks, schedule automation tasks and monitor execution results through a web-based interface.

After all required installation and verification activities pass, the administrator will have an operational AWX environment ready to support future infrastructure automation.

### 1.1 Target architecture

AWX will operate within a dedicated Ubuntu virtual machine hosted on Windows Hyper-V. The virtual machine will contain a single-node Kubernetes environment using K3s, the AWX Operator, AWX and a dedicated PostgreSQL database.

```mermaid
%%{init: {"flowchart": {"rankSpacing": 120, "subGraphTitleMargin": {"top": 10, "bottom": -10}}}}%%
flowchart TD
A[Administrator / Development Workstation] --> H
    subgraph H[Windows Hyper-V Host]
        subgraph U[Ubuntu Virtual Machine]
            subgraph K[Single-node K3s Kubernetes]
                O[AWX Operator] --> W[AWX Web]
                O --> T[AWX Task]
                W --> P[PostgreSQL]
                T --> P
            end
            D1[Operating System Disk]
            D2[Dedicated Database Disk]
            K --- D1
            P --- D2
        end
    end

    T -. Future Ansible Automation .-> M[Managed Infrastructure]
```

AWX is installed independently of the infrastructure it will eventually manage.

### 1.2 Implementation objectives

The installation process will establish:

- A verified Windows Hyper-V host.
- A dedicated Ubuntu virtual machine.
- Remote access using SSH with password or SSH key authentication.
- Dedicated persistent database storage.
- A single-node K3s Kubernetes environment.
- An operational AWX Operator.
- An operational AWX application and PostgreSQL database.
- Administrative access to the AWX web interface.
- Verified application and database persistence following a restart.
- Successful execution of an initial AWX test job.

### 1.3 Implementation scope

Use this runbook for a new, dedicated local AWX VM for development and testing. Do not execute these procedures against an existing AWX, PKI or other unrelated VM. Use matching procedure and evidence revisions throughout; if resuming an installation from another revision, stop and obtain its matching instructions before continuing. These instructions are for isolated installation and verification, not a production-qualified release.

The development and implementation of Ansible automation, management of additional infrastructure and cloud deployment are outside the scope of this runbook.

### 1.4 Supporting documentation

Review the [AWX external dependencies](../architecture/AWX-External-Dependencies.md) and follow the activity-specific guides linked in Section 2. Determine installation parameters for your own environment.


| Configuration | Recommended starting value | Actual constraints |
|---|---:|---|
| Virtual processors | 4 | At least 4, no more than available host logical processors |
| Static startup RAM | 12 GiB | Necessary configured floor 8 GiB; actual guest MemTotal at least 8 GiB, measured after installation |
| Additional host RAM reserve | 8 GiB | Existing minimum 1 GiB; total selected RAM plus reserve within actual available host RAM |
| OS VHDX | 80 GiB | Existing configured range 25–65536 GiB; actual root available space at least 15 GiB before AWX application, checked initially in AWX-003V |
| Database VHDX | 100 GiB or larger for full AWX installation | AWX-006 requires a dedicated disk of at least 100 GiB with at least 80 GiB available for the 80 GiB PostgreSQL PersistentVolume. The existing 40 GiB planning default does not satisfy this later gate. |

Select or discover the hostname, network/switch, storage paths, login settings and other site-specific inputs for your environment. Recommended RAM and OS disk values are not mandatory minimums.

## 2. Installation Roadmap

The installation of AWX is divided into a series of activities, beginning with preparation of the Hyper-V host and concluding with verification of the operational AWX environment.

Each activity provides instructions for completing and verifying its associated tasks. Complete the applicable activities in the order presented.

### 2.1 Installation activities

**Complete the required installation session initialization below before selecting AWX-001 or running any installation script.** This applies to every installation, including one performed on an already verified Hyper-V host.

<a id="local-installation-components"></a>

#### Required first — Initialize the installation session

**1. Prepare the local installation source**

On the intended Hyper-V host, open elevated 64-bit Windows PowerShell 5.1. Keep the installation directory accessible only to trusted administrators.

- **Existing trusted repository:** update the authoritative main checkout using your normal Git workflow (for example, `git pull --rebase`). Resolve any conflicts or local commits before continuing. Use the trusted Git installation and the repository root. No staging or copying is required.
- **Distributed installation package:** extract the package from the trusted delivery channel, preserving the directory structure. Your administrator must already have provisioned the independently trusted Secure Headway AWX release-signing public certificate in the dedicated Windows local-machine certificate store `SecureHeadwayAWXRelease`. The release must provide `ReleaseManifest.p7m`. Do not import a certificate supplied by the installation package itself. No development repository or existing AWX or PKI service is required.

Use these initialization instructions from your trusted repository or independently authenticated release delivery instructions. Do not run instructions obtained from an untrusted package. Both sources contain `ReleaseManifest.json` and `Invoke-AWXComponent.ps1`.

**2. Initialize the installation session (required)**

Copy and run the complete block below. Enter **only the full installation directory** when prompted. The procedure automatically authenticates the manifest and launcher, verifies every installation component, and reconciles only exact legacy Git CRLF line endings when necessary. It will not execute an installation activity. No SHA-256 values need to be entered.

For a repository installation, trust is based on the approved origin and the main revision obtained through your trusted Git update. The initializer compares the actual manifest and launcher SHA-256 values with the exact bytes in that revision's local Git objects. It does not contact GitHub, accept locally committed changes ahead of the fetched revision, or provide cryptographic proof of the authorship of an unsigned Git commit. For a package, the initializer verifies the signed manifest against the independently provisioned publisher certificate. Do not proceed with an unknown source, publisher, or signing certificate.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    Remove-Item Env:SECUREHEADWAY_AWX_MANIFEST_SHA256 -ErrorAction SilentlyContinue
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) { throw 'Use 64-bit Windows PowerShell 5.1.' }
    $principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Elevated PowerShell required.'
    }

    Set-Location -LiteralPath (Read-Host 'Full path to the local installation root')
    $root = (Get-Location).ProviderPath
    if ($root -notmatch '^[A-Za-z]:\\' -or $root.Substring(2).Contains(':')) { throw 'Use a local drive path.' }
    $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($root))
    if ($drive.DriveType -notin @([IO.DriveType]::Fixed,[IO.DriveType]::Removable)) {
        throw 'Use a local fixed or removable drive.'
    }
    $cursor = $root
    while ($cursor) {
        $item = Get-Item -LiteralPath $cursor -Force
        if (-not $item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unsafe installation directory: $cursor"
        }
        $parent = [IO.Path]::GetDirectoryName($cursor)
        if (-not $parent -or $parent -eq $cursor) { break }
        $cursor = $parent
    }
    function Get-RegularFile([string]$Name) {
        $item = Get-Item -LiteralPath (Join-Path $root $Name) -Force
        if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unsafe installation file: $Name"
        }
        return $item.FullName
    }
    function Get-BytesSHA256([byte[]]$Bytes) {
        $sha = [Security.Cryptography.SHA256]::Create()
        try { return [BitConverter]::ToString($sha.ComputeHash($Bytes)).Replace('-','') }
        finally { $sha.Dispose() }
    }

    $manifestPath = Get-RegularFile 'ReleaseManifest.json'
    $launcherPath = Get-RegularFile 'Invoke-AWXComponent.ps1'
    $manifestBytes = [IO.File]::ReadAllBytes($manifestPath)
    $checkout = Test-Path -LiteralPath (Join-Path $root '.git')
    if ($checkout) {
        # A trusted, already updated local checkout; no network access or moving-branch script download.
        $marker = Get-Item -LiteralPath (Join-Path $root '.git') -Force
        if (-not $marker.PSIsContainer -or ($marker.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Use an ordinary local Git checkout.'
        }
        if (@(Get-ChildItem Env: | Where-Object { $_.Name -match '^GIT_(DIR|WORK_TREE|COMMON_DIR|INDEX_FILE|OBJECT_DIRECTORY|ALTERNATE_OBJECT_DIRECTORIES|NAMESPACE|REPLACE_REF_BASE|CONFIG.*|EXEC_PATH)$' }).Count -gt 0) {
            throw 'Use a normal PowerShell session without Git-specific environment overrides.'
        }
        $git = (Get-Command git.exe -CommandType Application -ErrorAction Stop).Source
        function Get-GitValue([string[]]$Arguments) {
            $value = @(& $git --no-replace-objects -C $root @Arguments)
            if ($LASTEXITCODE -ne 0 -or $value.Count -ne 1) { throw 'Git source identity query failed.' }
            return ([string]$value[0]).Trim()
        }
        $gitRoot = Get-GitValue @('rev-parse','--show-toplevel')
        if ([IO.Path]::GetFullPath($gitRoot.Replace('/','\')).TrimEnd('\') -ine $root.TrimEnd('\')) {
            throw 'The installation directory must be the repository root.'
        }
        $origin = Get-GitValue @('remote','get-url','--all','origin')
        if ($origin -cnotin @(
            'https://github.com/jshealysh/secureheadway-infrastructure.git',
            'https://github.com/jshealysh/secureheadway-infrastructure',
            'git@github.com:jshealysh/secureheadway-infrastructure.git',
            'ssh://git@github.com/jshealysh/secureheadway-infrastructure.git',
            'git@github.com:jshealysh/secureheadway-infrastructure',
            'ssh://git@github.com/jshealysh/secureheadway-infrastructure'
        )) { throw 'The checkout origin is not the approved Secure Headway repository.' }
        $commit = Get-GitValue @('rev-parse','--verify','refs/remotes/origin/main^{commit}')
        $head = Get-GitValue @('rev-parse','--verify','HEAD^{commit}')
        if ($commit -cnotmatch '\A[0-9a-f]{40}\z' -or $head -cne $commit) {
            throw 'Update the trusted main checkout using git pull --rebase; resolve local commits or conflicts before continuing.'
        }
        function Get-ApprovedBlobSHA256([string]$Name) {
            # Stream exact Git blob bytes, not PowerShell's decoded native text output.
            $pi = New-Object Diagnostics.ProcessStartInfo
            $pi.FileName = $git
            $pi.WorkingDirectory = $root
            $pi.Arguments = '--no-replace-objects cat-file blob ' + $commit + ':' + $Name
            $pi.UseShellExecute = $false
            $pi.RedirectStandardOutput = $true
            $pi.CreateNoWindow = $true
            $proc = [Diagnostics.Process]::Start($pi)
            $sha = [Security.Cryptography.SHA256]::Create()
            try {
                $hash = [BitConverter]::ToString($sha.ComputeHash($proc.StandardOutput.BaseStream)).Replace('-','')
                $proc.WaitForExit()
                if ($proc.ExitCode -ne 0) { throw "Approved Git blob unavailable: $Name" }
                return $hash
            } finally { $sha.Dispose(); $proc.Dispose() }
        }
        $expectedManifest = Get-ApprovedBlobSHA256 'ReleaseManifest.json'
        $expectedLauncher = Get-ApprovedBlobSHA256 'Invoke-AWXComponent.ps1'
        if ((Get-BytesSHA256 $manifestBytes) -cne $expectedManifest) { throw 'Manifest differs from approved Git bytes.' }
        if ((Get-FileHash -LiteralPath $launcherPath -Algorithm SHA256).Hash -cne $expectedLauncher) {
            throw 'Launcher differs from approved Git bytes.'
        }
        Write-Host "Trusted repository revision: $commit"
    } else {
        # Distributed package: the signing certificate must have been independently provisioned.
        Add-Type -AssemblyName System.Security
        $store = [Security.Cryptography.X509Certificates.X509Store]::new('SecureHeadwayAWXRelease','LocalMachine')
        try {
            $store.Open([Security.Cryptography.X509Certificates.OpenFlags]::ReadOnly -bor
                [Security.Cryptography.X509Certificates.OpenFlags]::OpenExistingOnly)
            if ($store.Certificates.Count -ne 1) { throw 'Exactly one independently trusted AWX release certificate is required.' }
            $trusted = $store.Certificates[0]
            if ($trusted.HasPrivateKey -or (Get-Date) -lt $trusted.NotBefore -or (Get-Date) -gt $trusted.NotAfter) {
                throw 'Invalid independently provisioned AWX release certificate.'
            }
            $cms = [Security.Cryptography.Pkcs.SignedCms]::new()
            $cms.Decode([IO.File]::ReadAllBytes((Get-RegularFile 'ReleaseManifest.p7m')))
            if ($cms.Detached -or $cms.SignerInfos.Count -ne 1) {
                throw 'Expected one signer and encapsulated release manifest.'
            }
            $signer = $cms.SignerInfos[0]
            if ($null -eq $signer.Certificate -or
                (Get-BytesSHA256 $signer.Certificate.RawData) -cne (Get-BytesSHA256 $trusted.RawData) -or
                $signer.DigestAlgorithm.Value -cne '2.16.840.1.101.3.4.2.1') {
                throw 'Release signer or signature digest is not approved.'
            }
            # Direct trust in the exact independently provisioned certificate, not certificates supplied by the package.
            $cms.CheckSignature($true)
            $expectedManifest = Get-BytesSHA256 $cms.ContentInfo.Content
            if ((Get-BytesSHA256 $manifestBytes) -cne $expectedManifest) {
                throw 'Manifest differs from signed release content.'
            }
        } finally { $store.Close() }
        Write-Host 'Signed release manifest: PASS'
    }

    # The authenticated manifest must identify exactly one launcher before any script can execute.
    $manifest = [Text.UTF8Encoding]::new($false,$true).GetString($manifestBytes) | ConvertFrom-Json
    if ($manifest.Schema -cne 'SecureHeadway-AWX-ReleaseManifest-R01') { throw 'Unsupported release manifest.' }
    $entry = @($manifest.Files | Where-Object { $_.Path -ceq 'Invoke-AWXComponent.ps1' })
    if ($entry.Count -ne 1 -or $entry[0].SHA256 -cnotmatch '\A[0-9A-F]{64}\z') { throw 'Invalid launcher manifest entry.' }
    if ($checkout -and $entry[0].SHA256 -cne $expectedLauncher) { throw 'Git and manifest launcher identities differ.' }
    if ((Get-FileHash -LiteralPath $manifestPath -Algorithm SHA256).Hash -cne $expectedManifest -or
        (Get-FileHash -LiteralPath $launcherPath -Algorithm SHA256).Hash -cne $entry[0].SHA256 -or
        (Get-Item -LiteralPath $launcherPath).Length -ne $entry[0].Bytes) {
        throw 'Manifest or launcher integrity verification failed.'
    }
    Write-Host 'INSTALLATION SOURCE AUTHENTICATION: PASS'

    # Reconcile only exact legacy Git line endings; never modify an extracted package.
    # The launcher must finish full validation successfully before enabling the session.
    if ($checkout) {
        & $launcherPath -Activity 'AWX-001.2' -ManifestSHA256 $expectedManifest -ReconcileCheckoutLineEndings
    } else {
        & $launcherPath -Activity 'AWX-001.2' -ManifestSHA256 $expectedManifest -ValidateOnly
    }
    $env:SECUREHEADWAY_AWX_MANIFEST_SHA256 = $expectedManifest
    Write-Host 'INSTALLATION SESSION INITIALIZATION: PASS'
}
```

**Expected results:**

- `INSTALLATION SOURCE AUTHENTICATION: PASS`
- Repository: `RECONCILIATION PASS - NO INSTALLATION EXECUTION` (zero changes if files already match).
- Package: `VALIDATION PASS - NO EXECUTION`
- `INSTALLATION SESSION INITIALIZATION: PASS`

The session is enabled only after authentication and full component validation complete. Legacy checkout reconciliation writes only authenticated manifest-listed text whose CRLF-to-LF conversion exactly matches the approved SHA-256 and byte count, and whose Git index contains the exact approved blob. It never changes the manifest, launcher, staged content, VM configuration or customer installation artifacts. Extracted packages are validated without any writes.

Stop if any check fails; do not overwrite substantive changes, supply alternate expected hashes, bypass execution policy or run a different script. For a missing or expired release certificate, contact your trusted delivery administrator. For a repository identity mismatch, review the trusted checkout and update it before rerunning initialization.

**3. Proceed to the installation activities**

Continue through the table only after `INSTALLATION SESSION INITIALIZATION: PASS`. Keep the same elevated PowerShell session and installation root; repeat initialization after opening a new session, changing the source or updating the installation revision.

Each normal launcher invocation verifies the authenticated manifest, approved component hashes and PowerShell syntax before dispatching an activity. Review the actual child results; launcher completion is not installation readiness. Use `-PrepareOnly` for prerequisite wrappers to validate the child without running its capability checks.

No internal repository access or script download is needed during customer installation. Official external software acquisitions remain necessary. Direct repository execution is for isolated qualification of the approved source, not a production-qualified release. Never mix evidence revisions or target existing reference or PKI VMs.

When using a local copy, preserve the documentation folder structure. In Visual Studio Code, open this runbook in Markdown preview and follow the relative links. AWX-003V verifies the installed VM. Independent backup and restoration are separate from AWX-009 restart verification.

| Section | Step        | Activity                                                                                            | Objective                                                                                       |
| ------- | ----------- | --------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| 2.1 | **Required first** | [Initialize the installation session](#local-installation-components) | Authenticate the manifest and launcher, then verify the local components before running any installation activity. |
| 3.2     | AWX-001     | [Prepare the Hyper-V host](#3-prepare-the-hyper-v-host-awx-001)                         | Verify hardware, operating system and Hyper-V readiness.                                        |
| 4.3     | AWX-002     | [Prepare Ubuntu installation artifacts](#4-prepare-ubuntu-installation-artifacts-awx-002) | Collect installation parameters and prepare the Ubuntu installation media.                      |
| 5.2     | AWX-003     | [Create and install the Ubuntu virtual machine](#5-create-and-install-the-ubuntu-virtual-machine-awx-003)         | Create the virtual machine and install Ubuntu.                                                  |
| 5.2     | AWX-003V    | [Verify the Ubuntu installation](AWX-Ubuntu-VM-Installation-Guide.md#awx-003v-r08--verify-ubuntu-vm-installation)       | Verify the virtual machine, operating system, networking and SSH connectivity.                  |
| 6.2–6.3 | SSH-KEY     | [Configure additional SSH key access — optional](#6-configure-ssh-key-access--optional)              | Authorize and configure SSH key access from separate development workstations.                  |
| 7.2     | AWX-004     | [Configure dedicated database storage](#7-configure-dedicated-database-storage-awx-004)                                                                | Create, attach and configure persistent database storage.                                       |
| 8.2     | AWX-005     | [Prepare Ubuntu for Kubernetes](#8-prepare-ubuntu-for-kubernetes-awx-005)                                                                       | Configure the operating system prerequisites for Kubernetes.                                    |
| 9.2     | AWX-006     | [Install and configure K3s](#9-install-and-configure-k3s-awx-006)                                                                           | Establish a single-node Kubernetes environment and configure persistent storage for PostgreSQL. |
| 10.2    | AWX-007     | [Install the AWX Operator](#10-install-the-awx-operator-awx-007) | Establish the operator responsible for deploying and managing AWX.                              |
| 11.2    | AWX-008     | [Deploy AWX](#11-deploy-awx-and-postgresql-awx-008)                                                                                          | Deploy AWX and PostgreSQL, and establish administrative access.                                 |
| 12.2    | AWX-009     | [Verify restart and persistence](#12-verify-restart-and-persistence-awx-009)                                                                         | Verify that AWX and its database remain operational following a restart.                        |
| 13.2    | AWX-010     | [Configure and test AWX](#13-configure-and-test-awx-awx-010)                                                                              | Perform initial AWX configuration and execute a test job.                                       |
| 14      | AWX-011/012 | [Perform final verification and closure](#14-final-installation-verification-and-closure-awx-011012)                                                                          | Verify the completed AWX environment.                                                           |

### 2.2 Installation workflow

```mermaid
flowchart TD
    A[Prepare Hyper-V Host] --> B[Prepare Ubuntu Installation Artifacts]
    B --> C[Create and Install Ubuntu VM]
    C --> D[Verify Ubuntu Installation]
    D --> E{Additional SSH Key Access Required?}
    E -->|Yes| F[Configure Workstation SSH Keys]
    E -->|No| G[Configure Database Storage]
    F --> G
    G --> H[Prepare Ubuntu for Kubernetes]
    H --> I[Install and Configure K3s]
    I --> J[Install AWX Operator]
    J --> K[Deploy AWX and PostgreSQL]
    K --> L[Verify Restart and Recovery]
    L --> M[Configure and Test AWX]
    M --> N[Final Verification]
    N --> O[Operational AWX Environment]
    class O green
```

### 2.3 Installation verification

Each installation activity includes verification procedures to confirm successful completion before proceeding to the next activity.

| Result          | Action                                                      |
| --------------- | ----------------------------------------------------------- |
| PASS            | Proceed to the next applicable activity.                    |
| FAIL            | Resolve the identified issue before proceeding.             |
| REVIEW REQUIRED | Review and resolve the reported findings before proceeding. |

<a id="awx-0011--hardware-and-infrastructure-planning"></a>

## 3. Prepare the Hyper-V Host (AWX-001)

**Navigation:** [Installation roadmap](#21-installation-activities)

Before installing AWX, ensure that the Windows host has sufficient resources and is configured to support Hyper-V virtual machines.

Choose the applicable scenario:

| Scenario                                       | Instructions                                                                                                  |
| ---------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| Existing, verified Hyper-V host                | Review the prerequisites and proceed to virtual machine configuration planning.                               |
| Existing Hyper-V host with uncertain readiness | Follow the applicable verification procedures in the [Host Preparation Guide](AWX-Host-Preparation-Guide.md). |
| New or unconfigured Windows host               | Follow the [Host Preparation Guide](AWX-Host-Preparation-Guide.md) to prepare and verify the host.            |

Existing, applicable verification results may be reused. Required prerequisites and unresolved hardware findings must still be addressed, and the installation scripts retain their existing safety and integrity checks.

### 3.1 Prerequisites

- [Installation session initialization](#local-installation-components) completed successfully before executing any script, including read-only checks.
- A Windows 11 Pro or Enterprise 64-bit workstation.
- Windows administrative access.
- Internet connectivity.
- Sufficient processor, memory and storage resources to support the AWX virtual machine alongside existing workloads.

Hyper-V does not need to be installed before beginning this activity.

### 3.2 Host preparation activities

Before running AWX-001.1 or AWX-001.2, confirm that the required [installation session initialization](#local-installation-components) passed in the current PowerShell session. Then follow the applicable activities on the Windows host that will contain the AWX virtual machine.

| Step                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               | Activity                                                                                                                               | Objective                                                                      |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| AWX-001.1                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          | [Hardware and infrastructure planning](AWX-Host-Preparation-Guide.md#awx-0011--hardware-and-infrastructure-planning)                   | Determine the resources required to host AWX.                                  |
| <a id="awx-0012-r07--windows-operating-system-prerequisites"></a><a id="awx-00122-r06--customer-caller"></a>AWX-001.2                                                                                                                                                                                                                                                                                                                                                                                                                                                                              | [Windows operating system verification](AWX-Host-Preparation-Guide.md#awx-0012-r09--windows-operating-system-prerequisites)            | Verify Windows compatibility, updates and operating system readiness.          |
| <a id="awx-0013--host-hardware-health-verification"></a><a id="awx-00135-r07--customer-caller"></a><a id="awx-00137-independent-verification"></a><a id="awx-00138-troubleshooting"></a><a id="awx-00139-verify-readiness-and-continue"></a>AWX-001.3                                                                                                                                                                                                                                                                                                                                              | [Host hardware health verification](AWX-Host-Preparation-Guide.md#awx-0013--host-hardware-health-verification)                         | Verify hardware resources and identify potential hardware issues.              |
| <a id="awx-0014-r01--hardware-virtualization-verification"></a><a id="awx-00142-r01--customer-caller"></a>AWX-001.4                                                                                                                                                                                                                                                                                                                                                                                                                                                                                | [Hardware virtualization verification](AWX-Host-Preparation-Guide.md#awx-0014-r01--hardware-virtualization-verification)               | Verify hardware support for virtualization.                                    |
| <a id="awx-0015-r01--hyper-v-installation-or-verification"></a><a id="awx-00152-r01--customer-caller"></a>AWX-001.5                                                                                                                                                                                                                                                                                                                                                                                                                                                                                | [Hyper-V installation or verification](AWX-Host-Preparation-Guide.md#awx-0015-r01--hyper-v-installation-or-verification)               | Install Hyper-V if required, or verify the existing installation.              |
| <a id="awx-0016-r01--hyper-v-host-configuration-verification"></a><a id="awx-00162-r01--customer-caller"></a>AWX-001.6                                                                                                                                                                                                                                                                                                                                                                                                                                                                             | [Hyper-V host configuration verification](AWX-Host-Preparation-Guide.md#awx-0016-r02--hyper-v-host-configuration-verification)         | Verify available storage, virtual networking and host configuration.           |
| <a id="awx-0017--cumulative-independent-verification"></a>AWX-001.7                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                | Review host verification results                                                                                                       | Confirm that required prerequisite checks have been completed successfully.    |
| <a id="awx-0018--final-host-preparation-and-configuration-planning"></a><a id="awx-00180--installation-objective-architecture-and-parameter-overview"></a><a id="awx-00181--review-prerequisite-verification-results"></a><a id="awx-00182--determine-cpu-and-memory-allocation"></a><a id="awx-00183--determine-storage-capacity-and-placement"></a><a id="awx-00184--select-the-external-virtual-switch"></a><a id="awx-00185--determine-network-configuration-values"></a><a id="awx-00186--prepare-vm-configuration-values"></a><a id="awx-00187--verify-readiness-and-continue"></a>AWX-001.8 | [Prepare the virtual machine configuration](AWX-Host-Preparation-Guide.md#awx-0018--final-host-preparation-and-configuration-planning) | Determine the configuration values required to create the AWX virtual machine. |

```mermaid
flowchart TD
    A[Prepare Hyper-V Host] --> B{Host already configured and verified?}
    B -->|Yes| D[Plan Virtual Machine Configuration]
    B -->|No or uncertain| C[Follow Applicable Host Preparation Procedures]
    C --> D
    D --> E[AWX-002: Prepare Ubuntu Installation Artifacts]
```

### 3.3 Virtual machine configuration planning

Following host verification, determine the configuration requirements for the AWX virtual machine.

| Configuration          | Purpose                                                                   |
| ---------------------- | ------------------------------------------------------------------------- |
| Virtual machine name   | Uniquely identifies the virtual machine.                                  |
| Virtual processors     | Determines the processing resources allocated to the VM.                  |
| Memory                 | Determines the memory allocated to the VM.                                |
| Operating system disk  | Provides storage for Ubuntu and installed software.                       |
| Database disk          | Provides dedicated persistent storage for PostgreSQL.                     |
| Storage locations      | Determines where the virtual machine files and virtual disks will reside. |
| Virtual network switch | Connects the virtual machine to the local network.                        |
| Network configuration  | Establishes network connectivity and addressing.                          |

These values will be used during subsequent installation activities. No virtual machine is created during this planning activity. For the complete AWX installation, plan for the dedicated database capacity in Section 1.4, even if the initial planning default is smaller. Budget host storage for the selected disk capacities.

### 3.4 Expected results

Upon completion of AWX-001:

- The Windows host satisfies the required prerequisites.
- Hyper-V is installed and operational.
- Required hardware findings have been resolved.
- Sufficient computing and storage resources are available.
- An appropriate external virtual switch has been identified.
- The AWX virtual machine configuration requirements have been determined.

Proceed to [**AWX-002 — Prepare Ubuntu Installation Artifacts**](#4-prepare-ubuntu-installation-artifacts-awx-002) after the required verification checks have been satisfied.

### 3.5 Supporting documentation

| Document                                                                                             | Description                                                              |
| ---------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| [AWX Host Preparation Guide](AWX-Host-Preparation-Guide.md)                                          | Detailed execution instructions and verification procedures for AWX-001. |
| [Optional Hardware Troubleshooting](AWX-Host-Preparation-Guide.md#optional-hardware-troubleshooting) | Additional hardware verification and troubleshooting information.        |


**Navigation:** [Installation roadmap](#21-installation-activities) · [Next after PASS: AWX-002](#4-prepare-ubuntu-installation-artifacts-awx-002)


<a id="awx-002--original-ubuntu-iso-and-nocloud-seed-preparation"></a>

## 4. Prepare Ubuntu Installation Artifacts (AWX-002)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-001](#3-prepare-the-hyper-v-host-awx-001)

The objective of this activity is to prepare the installation media and configuration required to create the Ubuntu virtual machine that will host AWX.

The installation uses Ubuntu Autoinstall to automate the operating system installation using the configuration supplied by the administrator.

### 4.1 Installation architecture

Ubuntu is installed using the original, unmodified Ubuntu Server ISO. The installation preparation procedure automatically generates a machine-specific Seed ISO containing the configuration required for Ubuntu Autoinstall. No customized Ubuntu installation media or manual ISO creation is required.

| Installation media      | Purpose                                                                           |
| ----------------------- | --------------------------------------------------------------------------------- |
| Ubuntu Installation ISO | Provides the Ubuntu operating system and installation software.                   |
| Seed ISO                | Provides the configuration instructions used to automate the Ubuntu installation. |

An existing, verified Ubuntu Installation ISO may be reused. A new Seed ISO is generated for each virtual machine installation.

```mermaid
flowchart TD
    A[Ubuntu Installation ISO] --> B[Verify Authenticity and Integrity]
    C[Administrator Configuration] --> D[Generate Seed ISO]
    B --> E[Verified Ubuntu Installation ISO]
    D --> F[Verified Seed ISO]
    E --> G[Ubuntu Autoinstall]
    F --> G
    G --> H[Installed Ubuntu Operating System]
```

Both ISO images will be attached to the virtual machine during AWX-003.

### 4.2 Prerequisites

- A prepared Hyper-V host meeting the requirements in Section 3.
- Administrative access to Windows PowerShell 5.1, 64-bit.
- Internet connectivity.
- Sufficient storage for the installation artifacts and planned virtual machine.

The installation procedures verify the required Windows capabilities and Git for Windows utilities. Existing compatible software may be reused.

### 4.3 Installation preparation activities

Perform the following activities on the Hyper-V host.

| Step                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        | Activity                                                                                                                                                              | Objective                                                                                  |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| <a id="awx-0021--explain-the-two-iso-installation-architecture"></a>AWX-002.1                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               | [Understand the installation architecture](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0021--explain-the-two-iso-installation-architecture) | Understand the purpose of the two installation ISO images.                                 |
| <a id="awx-0022--establish-installation-prerequisites-and-tools"></a><a id="awx-00221--explain-required-software-and-its-purpose"></a><a id="awx-00222--verify-existing-windows-capabilities"></a><a id="awx-002231--explain-git-for-windows-selection-and-reuse-requirements"></a><a id="awx-002232--determine-existing-git-for-windows-suitability"></a><a id="awx-002236--determine-installation-readiness-and-continuation"></a><a id="awx-00225--verify-bundled-software-capabilities"></a><a id="awx-00226--verify-prerequisite-readiness-and-continue"></a>AWX-002.2 | [Verify installation prerequisites and tools](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0022--establish-installation-prerequisites-and-tools)                  | Verify the software required to prepare the installation media.                            |
| <a id="awx-0023--establish-the-installation-directory-structure"></a>AWX-002.3                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              | [Establish the installation directory structure](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0023--establish-the-installation-directory-structure)               | Create the directories used to store installation artifacts and configuration.             |
| <a id="awx-0024--acquire-and-authenticate-ubuntu-release-trust-artifacts"></a>AWX-002.4                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     | [Acquire and authenticate Ubuntu release information](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0024--acquire-and-authenticate-ubuntu-release-trust-artifacts) | Obtain and authenticate the information required to verify the Ubuntu Installation ISO.    |
| <a id="awx-0025--download-and-verify-the-original-ubuntu-iso"></a>AWX-002.5                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 | [Download and verify the Ubuntu Installation ISO](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0025--download-and-verify-the-original-ubuntu-iso)                 | Obtain or reuse a verified Ubuntu installation image.                                      |
| <a id="awx-002612-r09--prepare-installation-artifacts"></a><a id="awx-002612-r08--prepare-installation-artifacts"></a>AWX-002.6–12                                                                                                                                                                                                                                                                                                                                                                                                                                          | [Prepare installation artifacts](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-002612-r11--prepare-installation-artifacts)                                         | Collect configuration parameters, generate the Seed ISO and verify installation readiness. |

AWX-002.6–12 is performed as a single consolidated procedure. Carry the same administrator-trusted Git path reported READY by AWX-002.2.3.2 through AWX-002.4, AWX-002.5 and AWX-002.6–12. Follow the conditional Hyper-V and external-switch procedures in the host preparation guide when applicable.

If Git for Windows is missing or requires an upgrade, follow [AWX-002.2.3.3 — Select the approved installer](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-002233--select-the-approved-git-installer-conditional), including acquisition and authentication, and [AWX-002.2.4 — Install or upgrade Git](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-00224--install-or-upgrade-git-conditional-separate-authorization). Recheck readiness and stop before dependent activities if it is not READY.

### 4.4 Installation configuration

During installation preparation, the administrator will provide the following configuration information.

| Configuration category    | Information required                                                      |
| ------------------------- | ------------------------------------------------------------------------- |
| Installation environment  | Installation directory and virtual machine name.                          |
| Virtual machine resources | Processor count and memory allocation.                                    |
| Storage                   | Operating system and database disk capacities and locations.              |
| Networking                | Virtual switch, IP addressing, gateway, DNS and MAC address.              |
| Ubuntu configuration      | Hostname, installation account, password, locale, keyboard and time zone. |
| SSH authentication        | Password or SSH key authentication.                                       |

The installation procedure guides the administrator through the required configuration and performs applicable validation before generating the installation artifacts.

### 4.5 Expected results

Upon completion of AWX-002:

- The required installation software has been verified.
- The installation directory structure has been established.
- The Ubuntu Installation ISO has been authenticated and verified.
- The virtual machine configuration has been collected and validated.
- The Seed ISO has been generated and verified.
- Installation readiness has been confirmed.

The final preparation procedure must report:

```text
PWD-V05: PASS
READY_FOR_INSTALLATION
```

Proceed to [**AWX-003 — Create and Install the Ubuntu Virtual Machine**](#5-create-and-install-the-ubuntu-virtual-machine-awx-003).

No virtual machine or virtual hard disks are created during this activity. Keep generated configuration, installation credentials and seed media private.

### 4.6 Supporting documentation

| Document                                                                                  | Description                                                                                           |
| ----------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| [AWX Ubuntu Installation Preparation Guide](AWX-Ubuntu-Installation-Preparation-Guide.md) | Detailed execution instructions, configuration parameters, software requirements and troubleshooting. |
| [AWX Host Preparation Guide](AWX-Host-Preparation-Guide.md)                               | Hardware preparation and virtual machine configuration planning.                                      |


**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-001](#3-prepare-the-hyper-v-host-awx-001) · [Next after PASS: AWX-003](#5-create-and-install-the-ubuntu-virtual-machine-awx-003)


<a id="awx-003--create-and-install-ubuntu-vm-r07"></a>
<a id="awx-003--create-and-install-ubuntu-vm-r06"></a>

## 5. Create and Install the Ubuntu Virtual Machine (AWX-003)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-002](#4-prepare-ubuntu-installation-artifacts-awx-002)

The objective of this activity is to create a dedicated Hyper-V virtual machine, install Ubuntu and verify that the operating system is ready for the subsequent AWX installation activities.

### 5.1 Prerequisites

- A prepared Hyper-V host.
- Successful completion of AWX-002.
- Verified Ubuntu Installation ISO.
- Verified Seed ISO.
- Validated virtual machine configuration.

The dedicated database disk will be created and attached during AWX-004, after Ubuntu has been successfully installed.

### 5.2 Installation activities

Perform the following activities on the Hyper-V host using elevated Windows PowerShell 5.1.

| Step                                                                                                                                   | Activity                                                                                                                         | Objective                                                                                                                     |
| -------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| AWX-003                                                                                                                                | [Create and install the Ubuntu virtual machine](AWX-Ubuntu-VM-Installation-Guide.md#awx-003--create-and-install-ubuntu-vm-r09)   | Create the virtual machine and operating system disk, attach both ISO images and start the Ubuntu installation.               |
| <a id="awx-003c-r01--complete-ubuntu-vm-installation"></a><a id="manual-completion-and-troubleshooting-fallback-only"></a>AWX-003C     | [Complete the Ubuntu installation](AWX-Ubuntu-VM-Installation-Guide.md#awx-003c-r02--complete-ubuntu-vm-installation)            | Shut down the VM following successful Ubuntu installation, detach both ISO images and restart from the operating system disk. |
| <a id="awx-003v-r06--verify-ubuntu-vm-installation-reference-test"></a><a id="ssh-trust-during-installation-verification"></a>AWX-003V | [Verify the Ubuntu installation](AWX-Ubuntu-VM-Installation-Guide.md#awx-003v-r08--verify-ubuntu-vm-installation) | Verify virtual machine configuration, operating system, networking and SSH connectivity.                                      |

### 5.3 Installation workflow

```mermaid
flowchart TD
    A[Verified Installation Artifacts] --> B[Create Hyper-V VM]
    B --> C[Create and Attach OS Disk]
    C --> D[Attach Ubuntu Installation ISO and Seed ISO]
    D --> E[Start Virtual Machine]
    E --> F[Authorize and Monitor Ubuntu Installation]
    F --> G{Installation Successful?}
    G -->|Yes| H[Complete Installation]
    G -->|No| I[Investigate Installation Failure]
    H --> J[Detach Both ISO Images]
    J --> K[Restart from OS Disk]
    K --> L[Verify Ubuntu Installation]
    L --> M{Verification Successful?}
    M -->|Yes| N[Ubuntu VM Ready]
    M -->|No| I
```

### 5.4 Expected results

Upon completion of the installation activities:

- The virtual machine has been created using the specified configuration.
- Ubuntu is installed and operational.
- Both installation ISO images have been detached.
- The virtual machine successfully boots from its operating system disk.
- Network connectivity has been established.
- SSH access has been verified using the selected authentication method.
- Administrative access to Ubuntu has been verified.
- All required installation verification checks have passed, including actual guest CPU, MemTotal and available root space (OS-V17–19).

The following results must be reported by the respective procedures:

| Procedure | Expected result          |
| --------- | ------------------------ |
| AWX-003   | `INSTALLATION_STARTED`   |
| AWX-003C  | `READY_FOR_VERIFICATION` |
| AWX-003V  | `PASS`                   |

Do not proceed with dependent installation activities until AWX-003V reports PASS.

<a id="awx-003-reset-r03--failed-installation-recovery"></a>

### 5.5 Installation failure and recovery

If the Ubuntu installation or verification fails, investigate the reported issue before continuing.

If a failed installation requires the virtual machine to be recreated, follow the [AWX-003 Reset procedure](AWX-Ubuntu-VM-Installation-Guide.md#awx-003-reset-r03--failed-installation-recovery).

**The reset procedure is not required for a successful installation.** It permanently removes the selected failed virtual machine and its operating system disk and must only be performed after confirming the intended target.

### 5.6 Supporting documentation

| Document                                                                                  | Description                                                                |
| ----------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| [AWX Ubuntu Virtual Machine Installation Guide](AWX-Ubuntu-VM-Installation-Guide.md)      | Detailed installation, completion, verification and recovery instructions. |
| [AWX Ubuntu Installation Preparation Guide](AWX-Ubuntu-Installation-Preparation-Guide.md) | Installation media and configuration preparation.                          |


**Navigation:** [Installation roadmap](#21-installation-activities) · [AWX-003V verification](AWX-Ubuntu-VM-Installation-Guide.md#awx-003v-r08--verify-ubuntu-vm-installation) · [Optional SSH access (after AWX-003V PASS)](#6-configure-ssh-key-access--optional) · [AWX-004 (after AWX-003V PASS; skip optional SSH)](#7-configure-dedicated-database-storage-awx-004)


<a id="ssh-key-workflow--reference-testing"></a>

## 6. Configure SSH Key Access — Optional

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-003V](AWX-Ubuntu-VM-Installation-Guide.md#awx-003v-r08--verify-ubuntu-vm-installation)

This activity provides instructions for configuring SSH key access to the Ubuntu virtual machine from the Hyper-V host or a separate development workstation.

If password authentication was selected and SSH key access is not required, skip this activity and proceed to [AWX-004](#7-configure-dedicated-database-storage-awx-004).

<a id="purpose-and-supported-scenarios"></a>

### 6.1 Access scenarios

Select one or both scenarios according to your development environment.

**Scenario A — Development on the Hyper-V host**

```mermaid
flowchart LR
    A[Hyper-V host: existing private key] --> B[Ubuntu VM: authorized public key]
```

Configure the SSH client using the key already generated or selected during installation.

**Scenario B — Separate development workstation**

```mermaid
flowchart LR
    A[Development workstation: its own private key] --> B[Ubuntu VM: additional authorized public key]
```

Generate a separate key pair and transfer only the public key to the Hyper-V host for authorization.

Each workstation retains its own private key. Private keys are not distributed between workstations.

<a id="scenario-a--use-the-key-already-generated-on-the-hyper-v-host"></a>

### 6.2 Scenario A — Configure access from the Hyper-V host

No additional key generation is required for an existing key-based installation. Follow the steps in order.

| Step | Activity | Execution location | VM must be running |
|---|---|---|---|
| A.1 | [Verify existing SSH access](AWX-SSH-Client-Configuration-Guide.md#a1--verify-existing-ssh-access-ssh-key-000) | Hyper-V host | Yes |
| A.2 | [Identify the connection information](AWX-SSH-Client-Configuration-Guide.md#a2--identify-the-connection-information) | Hyper-V host | Yes |
| A.3 | [Configure the preferred SSH client](AWX-SSH-Client-Configuration-Guide.md#a3--configure-the-preferred-ssh-client) | Hyper-V host | Yes |
| A.4 | [Verify successful SSH access](AWX-SSH-Client-Configuration-Guide.md#a4--verify-successful-ssh-access-ssh-key-005) | Hyper-V host | Yes |

[Detailed Scenario A instructions](AWX-SSH-Client-Configuration-Guide.md#2-scenario-a--configure-ssh-access-from-the-hyper-v-host)

<a id="scenario-b--authorize-a-separate-development-workstation"></a>

### 6.3 Scenario B — Configure access from a separate development workstation

Follow the steps in order. Scenario A does not need to be completed first.

| Step | Activity | Execution location | VM must be running |
|---|---|---|---|
| <a id="ssh-key-001--generate-the-development-workstation-ssh-key-pair"></a>B.1 | [Generate a new SSH key pair](AWX-SSH-Client-Configuration-Guide.md#b1--generate-a-new-ssh-key-pair-ssh-key-001) | Development workstation | No |
| <a id="ssh-key-002--transfer-only-the-public-key"></a>B.2 | [Transfer the public key](AWX-SSH-Client-Configuration-Guide.md#b2--transfer-the-public-key-ssh-key-002-transfer) | Development workstation to Hyper-V host | No |
| B.3 | [Verify the received public key](AWX-SSH-Client-Configuration-Guide.md#b3--verify-the-received-public-key-ssh-key-002-verification) | Hyper-V host | No |
| <a id="ssh-key-000--identify-the-installed-vm-and-the-hosts-existing-ssh-identity"></a>B.4 | [Verify existing SSH access from the Hyper-V host](AWX-SSH-Client-Configuration-Guide.md#b4--verify-existing-ssh-access-from-the-hyper-v-host-ssh-key-000) | Hyper-V host | Yes |
| <a id="ssh-key-003--authorize-the-workstation-public-key-on-ubuntu"></a>B.5 | [Authorize the development workstation's public key](AWX-SSH-Client-Configuration-Guide.md#b5--authorize-the-development-workstations-public-key-ssh-key-003) | Hyper-V host | Yes |
| <a id="ssh-key-004--verify-ssh-from-the-development-workstation"></a>B.6 | [Verify SSH authentication](AWX-SSH-Client-Configuration-Guide.md#b6--verify-ssh-authentication-ssh-key-004) | Development workstation | Yes |
| B.7 | [Configure the preferred SSH client](AWX-SSH-Client-Configuration-Guide.md#b7--configure-the-preferred-ssh-client) | Development workstation | Yes |
| <a id="ssh-key-005--confirm-access-and-proceed"></a>B.8 | [Confirm successful access](AWX-SSH-Client-Configuration-Guide.md#b8--confirm-successful-access-ssh-key-005) | Both workstations | Yes |

[Detailed Scenario B instructions](AWX-SSH-Client-Configuration-Guide.md#3-scenario-b--configure-ssh-access-from-a-separate-development-workstation)

Repeat this process for each additional workstation requiring independent SSH key access.

<a id="configure-the-ssh-client--applies-to-both-scenarios"></a>
<a id="windows-openssh--no-additional-gui-required"></a>
<a id="mobaxterm--manually-configure-an-ssh-session"></a>
<a id="other-ssh-clients--optional-alternatives"></a>

### 6.4 SSH client configuration

Client configuration is included within the selected scenario:

- [A.3 — Configure the preferred SSH client on the Hyper-V host](AWX-SSH-Client-Configuration-Guide.md#a3--configure-the-preferred-ssh-client)
- [B.7 — Configure the preferred SSH client on the development workstation](AWX-SSH-Client-Configuration-Guide.md#b7--configure-the-preferred-ssh-client)

For help, see the [SSH troubleshooting instructions](AWX-SSH-Client-Configuration-Guide.md#4-troubleshooting-and-references).

### 6.5 Expected results

For each selected scenario:

- Successful SSH authentication to the intended Ubuntu virtual machine.
- Verified Ubuntu username and hostname.
- Existing authorized SSH access preserved.
- Private keys retained on their respective workstations.

Proceed to [**AWX-004 — Configure Dedicated Database Storage**](#7-configure-dedicated-database-storage-awx-004).

### 6.6 Supporting documentation

| Document                                                                             | Description                                                                                     |
| ------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------- |
| [AWX SSH Client Configuration Guide](AWX-SSH-Client-Configuration-Guide.md)          | Detailed SSH key generation, authorization, client configuration and verification instructions. |
| [AWX Ubuntu Virtual Machine Installation Guide](AWX-Ubuntu-VM-Installation-Guide.md) | Ubuntu installation and initial SSH verification.                                               |

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-003V](AWX-Ubuntu-VM-Installation-Guide.md#awx-003v-r08--verify-ubuntu-vm-installation) · [Next after selected SSH checks pass, or skip: AWX-004](#7-configure-dedicated-database-storage-awx-004)


## 7. Configure Dedicated Database Storage (AWX-004)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: SSH-KEY](#6-configure-ssh-key-access--optional)

Create and configure a separate virtual disk for the AWX PostgreSQL database. Keep the Ubuntu OS disk unchanged.

### 7.1 Prerequisites

- AWX-003V R08 has passed for the intended installation.
- The Ubuntu VM is running.
- The database disk capacity and location were recorded during AWX-002.
- The original database disk is not yet created or attached.

Select the dedicated database disk capacity and location from your recorded installation configuration. For the complete AWX installation, the downstream AWX-006 gate requires at least 100 GiB disk capacity and 80 GiB available space.

### 7.2 Installation activities

| Step | Activity | Execution location |
|---|---|---|
| AWX-004.1 | [Verify prerequisites and existing storage](AWX-Database-Storage-Configuration-Guide.md#awx-0041--verify-prerequisites-and-existing-storage) | Hyper-V host and Ubuntu |
| AWX-004.2 | [Create and attach the database VHDX](AWX-Database-Storage-Configuration-Guide.md#awx-0042--create-and-attach-the-database-vhdx) | Hyper-V host |
| AWX-004.3 | [Identify and verify the new database disk](AWX-Database-Storage-Configuration-Guide.md#awx-0043--identify-and-verify-the-new-database-disk) | Ubuntu |
| AWX-004.4 | [Create the GPT partition](AWX-Database-Storage-Configuration-Guide.md#awx-0044--create-the-gpt-partition) | Ubuntu |
| AWX-004.5 | [Format the partition as ext4](AWX-Database-Storage-Configuration-Guide.md#awx-0045--format-the-partition-as-ext4) | Ubuntu |
| AWX-004.6 | [Configure the persistent filesystem mount](AWX-Database-Storage-Configuration-Guide.md#awx-0046--configure-the-persistent-filesystem-mount) | Ubuntu |
| AWX-004.7 | [Restart the VM and verify persistent storage](AWX-Database-Storage-Configuration-Guide.md#awx-0047--restart-the-vm-and-verify-persistent-storage) | Hyper-V host and Ubuntu |

Use the [AWX-004 R05 launcher](AWX-Database-Storage-Configuration-Guide.md#3-run-awx-004-r05) on the Hyper-V host for each activity. It selects the next step automatically and executes guest operations over verified SSH. Review the result before continuing. The R05 guard requires AWX-002.6–12 R11, AWX-003 R09 and all 32 uniquely identified AWX-003V R08 PASS results. Do not revert to older evidence.

Never partition or format a disk solely on the basis of its device name or capacity.

### 7.3 Expected results

- Dedicated database VHDX attached and verified.
- GPT partition and ext4 filesystem verified.
- Database storage mounted at `/var/lib/awx-postgresql` using the actual filesystem UUID.
- Mount persists after restarting the VM.
- Existing operating system disk and SSH access preserved.
- Local verification evidence recorded.

Proceed to [**AWX-005 — Prepare Ubuntu for Kubernetes**](#8-prepare-ubuntu-for-kubernetes-awx-005) once AWX-004 passes.

### 7.4 Supporting documentation

| Document | Description |
|---|---|
| [AWX Database Storage Configuration Guide](AWX-Database-Storage-Configuration-Guide.md) | Execution instructions, verified script references and storage verification. |


**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: SSH-KEY](#6-configure-ssh-key-access--optional) · [Next after PASS: AWX-005](#8-prepare-ubuntu-for-kubernetes-awx-005)


## 8. Prepare Ubuntu for Kubernetes (AWX-005)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-004](#7-configure-dedicated-database-storage-awx-004)

Configure the Ubuntu operating system prerequisites required to support the single-node Kubernetes environment used by AWX.

### 8.1 Prerequisites

- AWX-003V has passed.
- AWX-004 has passed.
- The Ubuntu VM is running.
- SSH and administrative access are available.
- K3s has not been installed.

### 8.2 Installation activities

| Step | Activity | Execution location |
|---|---|---|
| AWX-005.1 | [Verify operating system prerequisites](AWX-Kubernetes-Preparation-Guide.md#awx-0051--verify-operating-system-prerequisites) | Hyper-V host and Ubuntu |
| AWX-005.2 | [Disable swap](AWX-Kubernetes-Preparation-Guide.md#awx-0052--disable-swap) | Ubuntu |
| AWX-005.3 | [Configure persistent kernel modules](AWX-Kubernetes-Preparation-Guide.md#awx-0053--configure-persistent-kernel-modules) | Ubuntu |
| AWX-005.4 | [Configure persistent kernel network parameters](AWX-Kubernetes-Preparation-Guide.md#awx-0054--configure-persistent-kernel-network-parameters) | Ubuntu |
| AWX-005.5 | [Restart the VM and verify the configuration](AWX-Kubernetes-Preparation-Guide.md#awx-0055--restart-the-vm-and-verify-the-configuration) | Hyper-V host and Ubuntu |

Use the [AWX-005 R04 launcher](AWX-Kubernetes-Preparation-Guide.md#3-run-awx-005-r04) on the Hyper-V host for each activity. The script automatically selects the next step and executes Ubuntu operations through verified SSH. The R04 guard requires AWX-002.6–12 R11, AWX-003 R09 and all 32 uniquely identified AWX-003V R08 PASS results.

### 8.3 Expected results

- Swap is disabled and remains disabled after restart.
- Required kernel modules are loaded automatically.
- Required kernel network parameters are configured.
- Dedicated PostgreSQL storage remains mounted.
- SSH access remains operational.
- Local verification evidence is recorded.

Proceed to [**AWX-006 — Install and Configure K3s**](#9-install-and-configure-k3s-awx-006) once AWX-005 passes.

### 8.4 Supporting documentation

| Document | Description |
|---|---|
| [AWX Kubernetes Preparation Guide](AWX-Kubernetes-Preparation-Guide.md) | Detailed execution instructions, configuration settings and verification. |

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-004](#7-configure-dedicated-database-storage-awx-004) · [Next after PASS: AWX-006](#9-install-and-configure-k3s-awx-006)


## 9. Install and Configure K3s (AWX-006)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-005](#8-prepare-ubuntu-for-kubernetes-awx-005)

Install a single-node K3s Kubernetes environment and configure persistent storage for the AWX PostgreSQL database.

### 9.1 Prerequisites

- AWX-005 has passed.
- The Ubuntu VM is running.
- SSH and administrative access are available.
- Dedicated PostgreSQL storage is mounted at `/var/lib/awx-postgresql`.
- The dedicated database disk is at least 100 GiB and has at least 80 GiB available space.
- K3s has not been installed.

### 9.2 Installation activities

| Step | Activity | Execution location |
|---|---|---|
| AWX-006.1 | [Verify installation prerequisites](AWX-K3s-Installation-Guide.md#awx-0061--verify-installation-prerequisites) | Hyper-V host and Ubuntu |
| AWX-006.2 | [Acquire and verify approved K3s installation software](AWX-K3s-Installation-Guide.md#awx-0062--acquire-and-verify-approved-k3s-installation-software) | Hyper-V host |
| AWX-006.3 | [Install K3s without starting the service](AWX-K3s-Installation-Guide.md#awx-0063--install-k3s-without-starting-the-service) | Ubuntu |
| AWX-006.4 | [Configure the K3s storage startup dependency](AWX-K3s-Installation-Guide.md#awx-0064--configure-the-k3s-storage-startup-dependency) | Ubuntu |
| AWX-006.5 | [Start K3s and verify Kubernetes readiness](AWX-K3s-Installation-Guide.md#awx-0065--start-k3s-and-verify-kubernetes-readiness) | Ubuntu |
| AWX-006.6 | [Configure dedicated PostgreSQL persistent storage](AWX-K3s-Installation-Guide.md#awx-0066--configure-dedicated-postgresql-persistent-storage) | Ubuntu |
| AWX-006.7 | [Restart the VM and verify the Kubernetes environment](AWX-K3s-Installation-Guide.md#awx-0067--restart-the-vm-and-verify-the-kubernetes-environment) | Hyper-V host and Ubuntu |

Use the [AWX-006 R06 launcher](AWX-K3s-Installation-Guide.md#4-run-awx-006-r06) on the Hyper-V host for each activity. The script automatically selects the next step and executes Ubuntu operations through verified SSH.


### 9.3 Expected results

- Single-node Kubernetes environment installed and operational.
- Kubernetes node reports `Ready`.
- K3s starts automatically when Ubuntu starts.
- Dedicated database storage is mounted before K3s starts.
- PostgreSQL StorageClass and PersistentVolume are configured.
- Kubernetes configuration persists after restarting the VM.
- Local verification evidence is recorded.

Proceed to [**AWX-007 — Install the AWX Operator**](#10-install-the-awx-operator-awx-007) once AWX-006 passes.

### 9.4 Supporting documentation

| Document | Description |
|---|---|
| [AWX K3s Installation Guide](AWX-K3s-Installation-Guide.md) | Execution instructions, software verification and Kubernetes configuration. |


**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-005](#8-prepare-ubuntu-for-kubernetes-awx-005) · [Next after PASS: AWX-007](#10-install-the-awx-operator-awx-007)


## 10. Install the AWX Operator (AWX-007)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-006](#9-install-and-configure-k3s-awx-006)

Install the AWX Operator in the dedicated Kubernetes environment. The operator manages the deployment and lifecycle of AWX. The AWX application and PostgreSQL database are deployed separately in AWX-008.

### 10.1 Prerequisites

- AWX-006 has passed.
- K3s is running and the Kubernetes node reports `Ready`.
- The dedicated PostgreSQL PersistentVolume is `Available`.
- SSH and administrative access are available.

### 10.2 Installation activities

| Step | Activity | Execution location |
|---|---|---|
| AWX-007.1 | [Verify Kubernetes prerequisites](AWX-Operator-Installation-Guide.md#awx-0071--verify-kubernetes-prerequisites) | Hyper-V host and Ubuntu |
| AWX-007.2 | [Verify approved operator release](AWX-Operator-Installation-Guide.md#awx-0072--verify-approved-operator-release) | Hyper-V host and Ubuntu |
| AWX-007.3 | [Acquire and verify installation artifacts](AWX-Operator-Installation-Guide.md#awx-0073--acquire-and-verify-installation-artifacts) | Hyper-V host and Ubuntu |
| AWX-007.4 | [Create the AWX namespace](AWX-Operator-Installation-Guide.md#awx-0074--create-awx-namespace) | Hyper-V host (guest operation) |
| AWX-007.5 | [Deploy the AWX Operator](AWX-Operator-Installation-Guide.md#awx-0075--deploy-awx-operator) | Hyper-V host (guest operation) |
| AWX-007.6 | [Verify operator readiness](AWX-Operator-Installation-Guide.md#awx-0076--verify-operator-readiness) | Hyper-V host (guest operation) |
| AWX-007.7 | [Restart and verify persistence](AWX-Operator-Installation-Guide.md#awx-0077--restart-and-verify) | Hyper-V host and Ubuntu |

**Execute [AWX-007 R06](AWX-Operator-Installation-Guide.md#run-awx-007-r06)** on the physical Hyper-V host using elevated Windows PowerShell 5.1 x64. Run the same launcher once per activity; it selects the next incomplete step automatically. Review each PASS result before continuing. Stop on failure. The approved release and pins are documented in the guide; fresh registry verification is mandatory before deployment.

Do not remove pending markers or substitute a different procedure revision. Resolve interrupted activities before continuing.

### 10.3 Expected results

- AWX namespace created and operator running.
- Operator CRDs, approved permissions and internal metrics service configured.
- Operator remains operational after restarting the VM.
- K3s and dedicated PostgreSQL storage remain verified.
- No AWX application or PostgreSQL workload deployed.

Proceed to [**AWX-008 — Deploy AWX**](#11-deploy-awx-and-postgresql-awx-008) once AWX-007 passes.

### 10.4 Supporting documentation

| Document | Description |
|---|---|
| [AWX Operator Installation Guide](AWX-Operator-Installation-Guide.md) | Release review, installation activities and verification requirements. |


**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-006](#9-install-and-configure-k3s-awx-006) · [Next after PASS: AWX-008](#11-deploy-awx-and-postgresql-awx-008)


## 11. Deploy AWX and PostgreSQL (AWX-008)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-007](#10-install-the-awx-operator-awx-007)

Deploy the AWX application and its dedicated PostgreSQL database, and provide secure browser access from the Hyper-V host or a separate development workstation.

### 11.1 Prerequisites

- AWX-007 has passed and the VM is running.
- The 80 GiB PostgreSQL PersistentVolume is Available on the dedicated database disk of at least 100 GiB.
- A stable static guest IPv4 address, verified SSH access and administrative privileges are available.

### 11.2 Installation activities

| Step | Activity |
|---|---|
| AWX-008.1 | [Verify prerequisites](AWX-Application-Installation-Guide.md#awx-0081--verify-prerequisites) |
| AWX-008.2 | [Verify approved software releases](AWX-Application-Installation-Guide.md#awx-0082--verify-approved-software-releases) |
| AWX-008.3 | [Prepare deployment configuration](AWX-Application-Installation-Guide.md#awx-0083--prepare-deployment-configuration) |
| AWX-008.4 | [Deploy AWX and PostgreSQL](AWX-Application-Installation-Guide.md#awx-0084--deploy-awx-and-postgresql) |
| AWX-008.5 | [Verify PostgreSQL and persistent storage](AWX-Application-Installation-Guide.md#awx-0085--verify-postgresql-and-persistent-storage) |
| AWX-008.6 | [Verify AWX application readiness](AWX-Application-Installation-Guide.md#awx-0086--verify-awx-application-readiness) |
| AWX-008.7 | [Configure NGINX and HTTPS access](AWX-Application-Installation-Guide.md#awx-0087--configure-nginx-and-https-access) |
| AWX-008.8 | [Verify browser access and administrator login](AWX-Application-Installation-Guide.md#awx-0088--verify-browser-access-and-administrator-login) |

**Execute [AWX-008 R09](AWX-Application-Installation-Guide.md#3-run-awx-008-r09)** on the physical Hyper-V host using elevated Windows PowerShell 5.1 x64. Run the same launcher once per activity. Review each PASS result before continuing. Stop on failure. Review the release and trust choices before installing software.

Do not remove pending markers or substitute a different procedure revision. Resolve interrupted activities before continuing.

### 11.3 Expected results

- AWX and PostgreSQL operational using the existing dedicated persistent storage.
- AWX accessible from the local LAN using NGINX and HTTPS, without an SSH tunnel.
- Successful administrator login.
- Temporary server certificate verified and trusted on the applicable workstation.

Proceed to [**AWX-009 — Verify restart and persistence**](#12-verify-restart-and-persistence-awx-009) only after all eight activities pass.

### 11.4 Supporting documentation

| Document | Description |
|---|---|
| [AWX Application Installation Guide](AWX-Application-Installation-Guide.md) | Release references, launcher and detailed installation activities. |
| [AWX Web Access Configuration Guide](AWX-Web-Access-Configuration-Guide.md) | Certificate trust and administrator login. |


**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-007](#10-install-the-awx-operator-awx-007) · [Next after PASS: AWX-009](#12-verify-restart-and-persistence-awx-009)


## 12. Verify Restart and Persistence (AWX-009)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-008](#11-deploy-awx-and-postgresql-awx-008)

Verify that AWX and PostgreSQL remain operational after restarting the virtual machine, with the existing database and HTTPS access preserved.

### 12.1 Prerequisites

- AWX-008 has passed and the VM is running.
- No users, jobs or schedules will use AWX during the restart test.
- Verified SSH and HTTPS access are available.

### 12.2 Verification activities

| Step | Activity |
|---|---|
| AWX-009.1 | [Verify prerequisites and record the existing application and database state](AWX-Restart-Persistence-Verification-Guide.md#awx-0091--verify-prerequisites-and-record-existing-state) |
| AWX-009.2 | [Restart the virtual machine](AWX-Restart-Persistence-Verification-Guide.md#awx-0092--restart-the-virtual-machine) |
| AWX-009.3 | [Verify automatic service recovery and database persistence](AWX-Restart-Persistence-Verification-Guide.md#awx-0093--verify-automatic-recovery-and-database-persistence) |

**Execute [AWX-009 R07](AWX-Restart-Persistence-Verification-Guide.md#3-run-awx-009-r07)** on the physical Hyper-V host using elevated Windows PowerShell 5.1 x64. Run the same launcher once per activity. Continue only after PASS. Authorize the restart in Step 2. Do not manually start services or mount disks.


### 12.3 Expected results

- The dedicated database filesystem mounts automatically.
- K3s, AWX Operator, PostgreSQL, AWX and NGINX recover automatically.
- The original database and persistent storage identities and selected database records remain unchanged.
- HTTPS access and administrator login succeed.

Proceed to [**AWX-010 — Configure AWX and execute a test job**](#13-configure-and-test-awx-awx-010) after all three activities pass.

### 12.4 Supporting documentation

[AWX Restart and Persistence Verification Guide](AWX-Restart-Persistence-Verification-Guide.md) — Launcher, verification activities and stop conditions.

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-008](#11-deploy-awx-and-postgresql-awx-008) · [Next after PASS: AWX-010](#13-configure-and-test-awx-awx-010)


## 13. Configure and Test AWX (AWX-010)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-009](#12-verify-restart-and-persistence-awx-009)

Verify that the operational controller can execute a real Ansible job in the approved execution environment without changing managed infrastructure.

### 13.1 Prerequisites

- Applicable AWX-009 has passed for the intended installation.
- Verified HTTPS access and an authorized controller administrator account.
- Approved immutable project source, exact existing playbook and approved execution environment available.
- Confirm authorization before saving configuration, synchronizing the project or launching a job.

### 13.2 Installation activities

| Step | Activity |
|---|---|
| AWX-010.1 | [Verify controller readiness and authorized target](AWX-Smoke-Job-Verification-Guide.md#awx-0101--verify-controller-readiness-and-authorized-target) |
| AWX-010.2 | [Configure or verify smoke project and execution environment](AWX-Smoke-Job-Verification-Guide.md#awx-0102--configure-or-verify-smoke-project-and-execution-environment) |
| AWX-010.3 | [Configure isolated inventory and job template](AWX-Smoke-Job-Verification-Guide.md#awx-0103--configure-isolated-inventory-and-job-template) |
| AWX-010.4 | [Execute one controlled job](AWX-Smoke-Job-Verification-Guide.md#awx-0104--execute-one-controlled-job) |
| AWX-010.5 | [Verify and retain evidence](AWX-Smoke-Job-Verification-Guide.md#awx-0105--verify-and-retain-evidence) |

**Execute [AWX-010 R02](AWX-Smoke-Job-Verification-Guide.md)** through the verified native AWX web interface, supplemented only by the documented read-only verification where necessary. Reuse the unchanged approved playbook; do not launch a job against a managed infrastructure inventory.


### 13.3 Expected results

- Exact approved project revision, verified successful sync and approved execution image identity.
- Explicit localhost-only inventory, credential-free Run job template and verified job-correlated runtime identity.
- New job Successful, all five expected tasks and exact localhost recap: ok=5 changed=0 unreachable=0 failed=0, with zero skips/rescues/ignored where exposed.
- Actual Ansible and Python versions and sanitized job evidence retained. All eight required smoke checks (CD-A5-V01–V08 in the observation record) must PASS before final verification.

Stop on FAIL or REVIEW REQUIRED. AWX-011/012 and [independent recovery](../operations/AWX-Recovery-Runbook.md) are separate from the smoke job and restart verification. After AWX-010, creating an independently protected initial backup is recommended; follow the [backup procedure](../operations/AWX-Recovery-Runbook.md#candidate-execution-procedure) or record the actual deferred/not verified status in AWX-011/012. A fresh installation does not require restoration of its own backup. If a backup is made, complete independent export and transient staging finalization before final verification. Do not bypass failed recovery or unresolved staging. Establish recovery capability through a verified isolated restore; a restart alone is not disaster recovery.

### 13.4 Supporting documentation

[AWX Smoke Job Verification Guide](AWX-Smoke-Job-Verification-Guide.md) — Native UI steps, immutable source, expected output, verification criteria and failure actions.


**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-009](#12-verify-restart-and-persistence-awx-009) · [Next after PASS: AWX-011/012](#14-final-installation-verification-and-closure-awx-011012)


## 14. Final Installation Verification and Closure (AWX-011/012)

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-010](#13-configure-and-test-awx-awx-010)

- [AWX-011 Verify](AWX-Final-Verification-and-Closure-Guide.md#4-awx-011--verify): review the exact current evidence, actual AWX-010 results and current read-only health. No repeat reboot or smoke job.
- [AWX-012 Close](AWX-Final-Verification-and-Closure-Guide.md#5-awx-012--close): after verified PASS, recheck actual evidence and health, display and confirm exact installation pointer removal from Process/User only. Retain all installation artifacts and support validated reestablishment.

Use the [AWX-011/012 R03 launcher and local observation instructions](AWX-Final-Verification-and-Closure-Guide.md). Distinguish fresh installation from receipt-bound recovery and record the actual protected-backup status. Stop on unresolved required verification checks; explicit cleanup decline is DEFERRED.

**Navigation:** [Installation roadmap](#21-installation-activities) · [Previous: AWX-010](#13-configure-and-test-awx-awx-010)


## Current Ubuntu installation procedures

- [AWX-002.6–12 R11 — Prepare installation artifacts](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-002612-r11--prepare-installation-artifacts)
- [AWX-003 R09 — Create and install Ubuntu VM](#5-create-and-install-the-ubuntu-virtual-machine-awx-003)
- [AWX-003 Reset R03 — Failed installation recovery (only if needed)](AWX-Ubuntu-VM-Installation-Guide.md#awx-003-reset-r03--failed-installation-recovery)
- [SSH client configuration and access — Scenario A / B](#6-configure-ssh-key-access--optional)
- [AWX-004 R05 — Configure dedicated database storage](#7-configure-dedicated-database-storage-awx-004)
- [AWX-005 R04 — Prepare Ubuntu for Kubernetes](#8-prepare-ubuntu-for-kubernetes-awx-005)
- [AWX-006 R06 — Install and configure K3s](#9-install-and-configure-k3s-awx-006)
- [AWX-007 R06 — Install AWX Operator](#10-install-the-awx-operator-awx-007)
- [AWX-008 R09 — Deploy AWX and PostgreSQL](#11-deploy-awx-and-postgresql-awx-008)
- [AWX-009 R07 — Verify restart and persistence](#12-verify-restart-and-persistence-awx-009)
- [AWX-010 R02 — Configure and test AWX](#13-configure-and-test-awx-awx-010)
- [AWX-011/012 R03 — Verify and close installation](#14-final-installation-verification-and-closure-awx-011012)

Complete applicable prerequisites first. For a fresh installation, skip reset. Use only matching procedure and evidence revisions.

<a id="1-installation-controls"></a>

## Installation controls

Protect all existing VMs, clusters and workloads on the host. AWX remains local, outside the target cluster; no OPNsense involvement. No cloning, Ansible provisioning or AWS-hosted AWX is performed here. Confirm the intended target, account, selected configuration and impact before infrastructure creation, configuration changes, destructive actions and restarts. Read-only verification and diagnostics may execute after prerequisite and integrity checks. Follow the procedure's revision, prerequisites, execution instructions, expected results and verification criteria. Check actual BEGIN/END markers and PASS/FAIL results where provided. Stop dependent work on failure or unresolved review. Retain actual sanitized local evidence; never disclose secrets. Do not edit a script, its integrity hash, pending marker or evidence record to bypass a required check. Pending validation is not verified.

<a id="2-required-installation-inputs"></a>

## Required installation inputs

| Input | Requirement |
|---|---|
| Hostname | Choose a unique VM hostname. |
| Hyper-V host and external switch | Verify the host and select the appropriate switch; confirm changes before applying them. |
| VM generation and resources | Gen2; recommended 4 vCPU, 12 GiB static memory, 80 GiB OS disk; dedicated database disk at least 100 GiB for complete AWX installation. Apply the actual constraints in Section 1.4. |
| IPv4, gateway, DNS, MAC, disk paths, SSH public key | Select or discover unique target-specific values and verify them before proceeding. |
| Ubuntu release and verified media | Ubuntu Server 24.04.5 LTS amd64; authenticate the release and original ISO in AWX-002.4/.5. |
| K3s release, immutable installer and binary hashes | v1.37.4+k3s1; verify the exact pinned software in AWX-006. |
| AWX Operator, AWX, PostgreSQL and image references | Operator 2.19.1, AWX 24.6.1, PostgreSQL 15; verify the pinned manifests and images in AWX-007/008. See [external dependencies](../architecture/AWX-External-Dependencies.md). |


Never reuse another VM's addresses, UUIDs, device names or credentials as new VM constants.

<a id="3-installation-sequence"></a>

## Installation sequence

Complete each applicable procedure on your own host and resolve its required verification checks before proceeding. Do not begin a dependent activity until its prerequisites pass.

| ID                         | Required procedure                                                                                                | Required verification result                                                                                             |
| -------------------------- | ----------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| AWX-001.1                  | Hardware and infrastructure planning                                                                              | Determine client hardware and configuration requirements                                                     |
| AWX-001.2                  | Windows OS prerequisites                                                                                          | HOST READINESS: PASS                                                                                         |
| AWX-001.3                  | Host hardware health verification                                                                                 | Resolve required hardware checks and review restrictions                                                     |
| AWX-001.4                  | [Hardware virtualization verification](AWX-Host-Preparation-Guide.md#awx-0014-r01--hardware-virtualization-verification)                       | Complete the procedure and verify required checks                                                            |
| AWX-001.5                  | [Hyper-V installation or verification](AWX-Host-Preparation-Guide.md#awx-0015-r01--hyper-v-installation-or-verification)                       | Complete the procedure and verify required checks                                                            |
| AWX-001.6                  | [Hyper-V host configuration verification](AWX-Host-Preparation-Guide.md#awx-0016-r02--hyper-v-host-configuration-verification)                 | Verify host configuration and selected placement                                                             |
| AWX-001.7                  | [Cumulative independent verification](#32-host-preparation-activities)                             | Resolve applicable prerequisite checks                                                                       |
| AWX-001.8                  | [Final host preparation and configuration planning](AWX-Host-Preparation-Guide.md#awx-0018--final-host-preparation-and-configuration-planning) | Follow instructions; verify readiness                                                                        |
| AWX-002                    | [Original Ubuntu ISO and NoCloud seed](#4-prepare-ubuntu-installation-artifacts-awx-002)                | Source provenance, IMAPI seed, exact root filenames and CIDATA label; actual installer acceptance in AWX-003 |
| AWX-003                    | [Provision VM and install Ubuntu with OS disk only](#5-create-and-install-the-ubuntu-virtual-machine-awx-003)                   | Preboot identity; OS boot, network, SSH                                                                      |
| SSH-KEY-000–005 (optional) | [Configure local or separate-workstation SSH access](#6-configure-ssh-key-access--optional)                        | Selected clients authenticate independently                                                                  |
| AWX-004                    | Attach dedicated database disk after OS boot; identify, partition, format, mount                                  | Host/guest correlation, root exclusion, approved swap guards, actual UUID and persistence                    |
| AWX-005                    | Disable swap, configure persistent modules and sysctls                                                            | Independent checks after approved reboot                                                                     |
| AWX-006                    | Acquire verified K3s, guarded installation without initial startup, configure mount dependency, then start        | Provenance, mount identity, API/node readiness, persistence and safe negative tests                          |
| AWX-006 storage            | Create dedicated PostgreSQL local storage                                                                         | Correct node affinity, path and storage configuration before AWX application                                 |
| AWX-007                    | Install AWX Operator                                                                                              | Approved rendered manifests, images, CRDs and rollout                                                        |
| AWX-008                    | [Deploy AWX and PostgreSQL; configure administrative access](#11-deploy-awx-and-postgresql-awx-008)                                                        | Workloads ready, PV/PVC Bound, application conditions, authenticated access                                  |
| AWX-009                    | [Controlled restart and recovery](#12-verify-restart-and-persistence-awx-009)                                                                                | Mount and database persistence; automatic recovery and HTTPS login                                             |
| AWX-010                    | [Configure controller and isolated localhost smoke test](#13-configure-and-test-awx-awx-010) | Exact source, EE runtime identity, localhost-only successful job and sanitized output |
| AWX-011/012                | [Final verification and closure](AWX-Final-Verification-and-Closure-Guide.md)                                                                     | All applicable required checks resolved                                                                      |

<a id="4-installation-safety-requirements"></a>

## Installation safety requirements

- Attach only the OS disk during Ubuntu installation: smallest-disk selection can otherwise target the database disk.
- Independently identify the database disk before partitioning or formatting. Preserve root exclusion and narrow approved OS-backed swap allowlist; reject ambiguous or target-backed swap. No automatic remediation.
- Use actual filesystem UUID in persistent mount configuration. Verify dedicated mount before K3s startup; configure the service dependency before initial startup.
- Verify immutable K3s installer and binary provenance, architecture, checksum and trust limitations; no mutable curl-to-shell installation. Complete all required provenance and runtime checks in the [K3s installation guide](AWX-K3s-Installation-Guide.md).
- Dedicated PostgreSQL storage must precede AWX application deployment. Retain is not backup.
- Use the verified local HTTPS endpoint and validate the server certificate; protect credentials and verify host identity.
- No procedure may require access to a reference or previously installed AWX VM.

<a id="5-procedure-readiness"></a>

## Procedure readiness

Installation is complete only after applicable verification activities pass and AWX-012 records the actual closure status. Retain local installation and verification evidence. For independent backup and restoration, follow the [AWX Recovery Runbook](../operations/AWX-Recovery-Runbook.md).
