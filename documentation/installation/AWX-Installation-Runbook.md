# Secure Headway — AWX Installation Runbook

## 1. Overview

This runbook provides step-by-step instructions for installing, configuring and verifying AWX on a Windows Hyper-V host.

AWX provides a centralized platform for managing and executing Ansible automation. It enables administrators to manage infrastructure, execute playbooks, schedule automation tasks and monitor execution results through a web-based interface.

Upon completion, the administrator will have a fully operational AWX environment ready to support future infrastructure automation.

### 1.1 Target architecture

AWX will operate within a dedicated Ubuntu virtual machine hosted on Windows Hyper-V. The virtual machine will contain a single-node Kubernetes environment using K3s, the AWX Operator, AWX and a dedicated PostgreSQL database.

```mermaid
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

This runbook focuses on establishing a local AWX environment for development and testing.

The development and implementation of Ansible automation, management of additional infrastructure and cloud deployment are outside the scope of this runbook.

### 1.4 Supporting documentation

The following documents provide additional information about the architecture, configuration and implementation approach.

| Document | Description |
|---|---|
| [Secure Headway Infrastructure Architecture](../architecture/SecureHeadway-Infrastructure-Architecture.md) | Overall infrastructure architecture and component relationships. |
| [AWX Architecture](../architecture/AWX-Architecture.md) | Detailed AWX architecture, networking and storage. |
| [AWX Configuration Baseline](../configuration/AWX-Configuration-Baseline.md) | Reference environment configuration. |
| [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md) | Implementation strategy and governing requirements. |
| [Ansible Target Infrastructure Architecture](../architecture/Ansible-Target-Infrastructure-Architecture.md) | Infrastructure intended for future Ansible automation. |

The configuration baseline provides a reference for planning. Installation parameters will be determined by the administrator's environment.

## 2. Installation Roadmap

The installation of AWX is divided into a series of activities, beginning with preparation of the Hyper-V host and concluding with verification of the operational AWX environment.

Each activity provides instructions for completing and verifying its associated tasks. Complete the applicable activities in the order presented.

### 2.1 Installation activities

| Step | Activity | Objective |
|---|---|---|
| AWX-001 | [Prepare the Hyper-V host](#awx-0011--hardware-and-infrastructure-planning) | Verify hardware, operating system and Hyper-V readiness. |
| AWX-002 | [Prepare Ubuntu installation artifacts](#awx-002--original-ubuntu-iso-and-nocloud-seed-preparation) | Collect installation parameters and prepare the Ubuntu installation media. |
| AWX-003 | [Create and install the Ubuntu virtual machine](#awx-003--create-and-install-ubuntu-vm-r07) | Create the virtual machine and install Ubuntu. |
| AWX-003V | [Verify the Ubuntu installation](#awx-003v-r06--verify-ubuntu-vm-installation-reference-test) | Verify the virtual machine, operating system, networking and SSH connectivity. |
| SSH-KEY | [Configure additional SSH key access — optional](#ssh-key-workflow--reference-testing) | Authorize and configure SSH key access from separate development workstations. |
| AWX-004 | Configure dedicated database storage | Create, attach and configure persistent database storage. |
| AWX-005 | Prepare Ubuntu for Kubernetes | Configure the operating system prerequisites for Kubernetes. |
| AWX-006 | Install and configure K3s | Establish a single-node Kubernetes environment and configure persistent storage for PostgreSQL. |
| AWX-007 | Install the AWX Operator | Establish the operator responsible for deploying and managing AWX. |
| AWX-008 | Deploy AWX | Deploy AWX and PostgreSQL, and establish administrative access. |
| AWX-009 | Verify restart and recovery | Verify that AWX and its database remain operational following a restart. |
| AWX-010 | Configure and test AWX | Perform initial AWX configuration and execute a test job. |
| AWX-011/012 | Perform final verification | Verify the completed AWX environment. |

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

| Result | Action |
|---|---|
| PASS | Proceed to the next applicable activity. |
| FAIL | Resolve the identified issue before proceeding. |
| REVIEW REQUIRED | Review and resolve the reported findings before proceeding. |

<a id="awx-0011--hardware-and-infrastructure-planning"></a>

## 3. Prepare the Hyper-V Host (AWX-001)

Before installing AWX, ensure that the Windows host has sufficient resources and is configured to support Hyper-V virtual machines.

Choose the applicable scenario:

| Scenario | Instructions |
|---|---|
| Existing, verified Hyper-V host | Review the prerequisites and proceed to virtual machine configuration planning. |
| Existing Hyper-V host with uncertain readiness | Follow the applicable verification procedures in the [Host Preparation Guide](AWX-Host-Preparation-Guide.md). |
| New or unconfigured Windows host | Follow the [Host Preparation Guide](AWX-Host-Preparation-Guide.md) to prepare and verify the host. |

Existing, applicable verification results may be reused. Required prerequisites and unresolved hardware findings must still be addressed, and the installation scripts retain their existing safety and integrity checks.

### 3.1 Prerequisites

- A Windows 11 Pro or Enterprise 64-bit workstation.
- Windows administrative access.
- Internet connectivity.
- Sufficient processor, memory and storage resources to support the AWX virtual machine alongside existing workloads.

Hyper-V does not need to be installed before beginning this activity.

### 3.2 Host preparation activities

Follow the applicable activities on the Windows host that will contain the AWX virtual machine.

| Step | Activity | Objective |
|---|---|---|
| AWX-001.1 | [Hardware and infrastructure planning](AWX-Host-Preparation-Guide.md#awx-0011--hardware-and-infrastructure-planning) | Determine the resources required to host AWX. |
| <a id="awx-0012-r07--windows-operating-system-prerequisites"></a><a id="awx-00122-r06--customer-caller"></a>AWX-001.2 | [Windows operating system verification](AWX-Host-Preparation-Guide.md#awx-0012-r07--windows-operating-system-prerequisites) | Verify Windows compatibility, updates and operating system readiness. |
| <a id="awx-0013--host-hardware-health-verification"></a><a id="awx-00135-r07--customer-caller"></a><a id="awx-00137-independent-verification"></a><a id="awx-00138-troubleshooting"></a><a id="awx-00139-verify-readiness-and-continue"></a>AWX-001.3 | [Host hardware health verification](AWX-Host-Preparation-Guide.md#awx-0013--host-hardware-health-verification) | Verify hardware resources and identify potential hardware issues. |
| <a id="awx-0014-r01--hardware-virtualization-verification"></a><a id="awx-00142-r01--customer-caller"></a>AWX-001.4 | [Hardware virtualization verification](AWX-Host-Preparation-Guide.md#awx-0014-r01--hardware-virtualization-verification) | Verify hardware support for virtualization. |
| <a id="awx-0015-r01--hyper-v-installation-or-verification"></a><a id="awx-00152-r01--customer-caller"></a>AWX-001.5 | [Hyper-V installation or verification](AWX-Host-Preparation-Guide.md#awx-0015-r01--hyper-v-installation-or-verification) | Install Hyper-V if required, or verify the existing installation. |
| <a id="awx-0016-r01--hyper-v-host-configuration-verification"></a><a id="awx-00162-r01--customer-caller"></a>AWX-001.6 | [Hyper-V host configuration verification](AWX-Host-Preparation-Guide.md#awx-0016-r01--hyper-v-host-configuration-verification) | Verify available storage, virtual networking and host configuration. |
| <a id="awx-0017--cumulative-independent-verification"></a>AWX-001.7 | Review host verification results | Confirm that required prerequisite checks have been completed successfully. |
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

| Configuration | Purpose |
|---|---|
| Virtual machine name | Uniquely identifies the virtual machine. |
| Virtual processors | Determines the processing resources allocated to the VM. |
| Memory | Determines the memory allocated to the VM. |
| Operating system disk | Provides storage for Ubuntu and installed software. |
| Database disk | Provides dedicated persistent storage for PostgreSQL. |
| Storage locations | Determines where the virtual machine files and virtual disks will reside. |
| Virtual network switch | Connects the virtual machine to the local network. |
| Network configuration | Establishes network connectivity and addressing. |

These values will be used during the subsequent installation activities. No virtual machine is created during this planning activity.

### 3.4 Expected results

Upon completion of AWX-001:

- The Windows host satisfies the required prerequisites.
- Hyper-V is installed and operational.
- Required hardware findings have been resolved.
- Sufficient computing and storage resources are available.
- An appropriate external virtual switch has been identified.
- The AWX virtual machine configuration requirements have been determined.

Proceed to **AWX-002 — Prepare Ubuntu Installation Artifacts** after the required verification checks have been satisfied.

### 3.5 Supporting documentation

| Document | Description |
|---|---|
| [AWX Host Preparation Guide](AWX-Host-Preparation-Guide.md) | Detailed execution instructions and verification procedures for AWX-001. |
| [Optional Hardware Troubleshooting](AWX-Host-Preparation-Guide.md#optional-hardware-troubleshooting) | Additional hardware verification and troubleshooting information. |
| [AWX Architecture](../architecture/AWX-Architecture.md) | Detailed AWX architecture and infrastructure requirements. |
| [AWX Configuration Baseline](../configuration/AWX-Configuration-Baseline.md) | Reference virtual machine configuration. |

<a id="awx-002--original-ubuntu-iso-and-nocloud-seed-preparation"></a>

## 4. Prepare Ubuntu Installation Artifacts (AWX-002)

The objective of this activity is to prepare the installation media and configuration required to create the Ubuntu virtual machine that will host AWX.

The installation uses Ubuntu Autoinstall to automate the operating system installation using the configuration supplied by the administrator.

### 4.1 Installation architecture

Ubuntu is installed using the original, unmodified Ubuntu Server ISO. The installation preparation procedure automatically generates a machine-specific Seed ISO containing the configuration required for Ubuntu Autoinstall. No customized Ubuntu installation media or manual ISO creation is required.

| Installation media | Purpose |
|---|---|
| Ubuntu Installation ISO | Provides the Ubuntu operating system and installation software. |
| Seed ISO | Provides the configuration instructions used to automate the Ubuntu installation. |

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

| Step | Activity | Objective |
|---|---|---|
| <a id="awx-0021--explain-the-two-iso-installation-architecture"></a>AWX-002.1 | Understand the installation architecture | Understand the purpose of the two installation ISO images. |
| <a id="awx-0022--establish-installation-prerequisites-and-tools"></a><a id="awx-00221--explain-required-software-and-its-purpose"></a><a id="awx-00222--verify-existing-windows-capabilities"></a><a id="awx-002231--explain-git-for-windows-selection-and-reuse-requirements"></a><a id="awx-002232--determine-existing-git-for-windows-suitability"></a><a id="awx-002236--determine-installation-readiness-and-continuation"></a><a id="awx-00225--verify-bundled-software-capabilities"></a><a id="awx-00226--verify-prerequisite-readiness-and-continue"></a>AWX-002.2 | [Verify installation prerequisites and tools](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0022--establish-installation-prerequisites-and-tools) | Verify the software required to prepare the installation media. |
| <a id="awx-0023--establish-the-installation-directory-structure"></a>AWX-002.3 | [Establish the installation directory structure](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0023--establish-the-installation-directory-structure) | Create the directories used to store installation artifacts and configuration. |
| <a id="awx-0024--acquire-and-authenticate-ubuntu-release-trust-artifacts"></a>AWX-002.4 | [Acquire and authenticate Ubuntu release information](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0024--acquire-and-authenticate-ubuntu-release-trust-artifacts) | Obtain and authenticate the information required to verify the Ubuntu Installation ISO. |
| <a id="awx-0025--download-and-verify-the-original-ubuntu-iso"></a>AWX-002.5 | [Download and verify the Ubuntu Installation ISO](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0025--download-and-verify-the-original-ubuntu-iso) | Obtain or reuse a verified Ubuntu installation image. |
| <a id="awx-002612-r09--prepare-installation-artifacts"></a><a id="awx-002612-r08--prepare-installation-artifacts"></a>AWX-002.6–12 | [Prepare installation artifacts](AWX-Ubuntu-Installation-Preparation-Guide.md#awx-002612-r09--prepare-installation-artifacts) | Collect configuration parameters, generate the Seed ISO and verify installation readiness. |

AWX-002.6–12 is performed as a single consolidated procedure.

If Git for Windows is missing or requires an upgrade, stop before dependent activities. The conditional acquisition and installation procedures are not yet complete in the supporting guide.

### 4.4 Installation configuration

During installation preparation, the administrator will provide the following configuration information.

| Configuration category | Information required |
|---|---|
| Installation environment | Installation directory and virtual machine name. |
| Virtual machine resources | Processor count and memory allocation. |
| Storage | Operating system and database disk capacities and locations. |
| Networking | Virtual switch, IP addressing, gateway, DNS and MAC address. |
| Ubuntu configuration | Hostname, installation account, password, locale, keyboard and time zone. |
| SSH authentication | Password or SSH key authentication. |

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

Proceed to **AWX-003 — Create and Install the Ubuntu Virtual Machine**.

No virtual machine or virtual hard disks are created during this activity. Keep generated configuration, installation credentials and seed media private.

### 4.6 Supporting documentation

| Document | Description |
|---|---|
| [AWX Ubuntu Installation Preparation Guide](AWX-Ubuntu-Installation-Preparation-Guide.md) | Detailed execution instructions, configuration parameters, software requirements and troubleshooting. |
| [AWX Host Preparation Guide](AWX-Host-Preparation-Guide.md) | Hardware preparation and virtual machine configuration planning. |
| [AWX Architecture](../architecture/AWX-Architecture.md) | Detailed architecture and component relationships. |

<a id="awx-003--create-and-install-ubuntu-vm-r07"></a>
<a id="awx-003--create-and-install-ubuntu-vm-r06"></a>

## 5. Create and Install the Ubuntu Virtual Machine (AWX-003)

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

| Step | Activity | Objective |
|---|---|---|
| AWX-003 | [Create and install the Ubuntu virtual machine](AWX-Ubuntu-VM-Installation-Guide.md#awx-003--create-and-install-ubuntu-vm-r07) | Create the virtual machine and operating system disk, attach both ISO images and start the Ubuntu installation. |
| <a id="awx-003c-r01--complete-ubuntu-vm-installation"></a><a id="manual-completion-and-troubleshooting-fallback-only"></a>AWX-003C | [Complete the Ubuntu installation](AWX-Ubuntu-VM-Installation-Guide.md#awx-003c-r01--complete-ubuntu-vm-installation) | Shut down the VM following successful Ubuntu installation, detach both ISO images and restart from the operating system disk. |
| <a id="awx-003v-r06--verify-ubuntu-vm-installation-reference-test"></a><a id="ssh-trust-during-installation-verification"></a>AWX-003V | [Verify the Ubuntu installation](AWX-Ubuntu-VM-Installation-Guide.md#awx-003v-r06--verify-ubuntu-vm-installation-reference-test) | Verify virtual machine configuration, operating system, networking and SSH connectivity. |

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
- All required installation verification checks have passed.

The following results must be reported by the respective procedures:

| Procedure | Expected result |
|---|---|
| AWX-003 | `INSTALLATION_STARTED` |
| AWX-003C | `READY_FOR_VERIFICATION` |
| AWX-003V | `PASS` |

Do not proceed with dependent installation activities until AWX-003V reports PASS.

<a id="awx-003-reset-r03--failed-installation-recovery"></a>

### 5.5 Installation failure and recovery

If the Ubuntu installation or verification fails, investigate the reported issue before continuing.

If a failed installation requires the virtual machine to be recreated, follow the [AWX-003 Reset procedure](AWX-Ubuntu-VM-Installation-Guide.md#awx-003-reset-r03--failed-installation-recovery).

**The reset procedure is not required for a successful installation.** It permanently removes the selected failed virtual machine and its operating system disk and must only be performed after confirming the intended target.

### 5.6 Supporting documentation

| Document | Description |
|---|---|
| [AWX Ubuntu Virtual Machine Installation Guide](AWX-Ubuntu-VM-Installation-Guide.md) | Detailed installation, completion, verification and recovery instructions. |
| [AWX Ubuntu Installation Preparation Guide](AWX-Ubuntu-Installation-Preparation-Guide.md) | Installation media and configuration preparation. |
| [AWX Architecture](../architecture/AWX-Architecture.md) | Virtual machine architecture and configuration design. |

**Target:** A new, client-configured local Hyper-V AWX VM. Choose a unique hostname and configuration for your environment.  
**Availability:** This guide currently provides procedures through Ubuntu VM installation; later AWX installation procedures are not yet complete. Read-only procedures execute after automated checks; configuration-changing procedures require separate authorization.

## Current Ubuntu installation procedures

- [AWX-002.6–12 R09 — Prepare installation artifacts](#awx-002612-r08--prepare-installation-artifacts)
- [AWX-003 R07 — Create and install Ubuntu VM](#awx-003--create-and-install-ubuntu-vm-r06)
- [AWX-003 Reset R03 — Failed installation recovery (only if needed)](#awx-003-reset-r03--failed-installation-recovery)
- [SSH client configuration and access — Scenario A / B](#ssh-key-workflow--reference-testing)

Complete applicable prerequisites first. For a fresh installation, skip reset. Historical procedures are in [implementation history](../history/AWX-Implementation-History.md), not executable instructions here.

<a id="1-installation-controls"></a>

## Installation controls

Protect all existing VMs, clusters and workloads on the client host. AWX remains local, outside the target cluster; no OPNsense involvement. No cloning, Ansible provisioning or AWS-hosted AWX. Confirm intended target, selected configuration and impact before infrastructure creation, configuration changes, destructive actions and restarts. Customer milestone acceptance and internal publication verification are not required. Read-only verification and diagnostics may execute directly after prerequisite and integrity checks. Each procedure must contain a stable ID/revision, target/account, prerequisites, purpose, expected outcome, complete commented script or manual instructions, BEGIN/END markers, independent PASS/FAIL gates, stop conditions and acceptance criteria. Stop dependent work on failure. Record actual sanitized evidence separately; never publish secrets. Only one approved current revision per step. Pending validation is not verified. Corrected scripts must explain relevant correction rationale in comments and reference history; never edit historical executed bytes.

<a id="2-required-installation-inputs"></a>

## Required installation inputs

| Input | Status |
|---|---|
| Hostname | Choose a unique client VM hostname |
| Hyper-V host and external switch | Verify and approve |
| Gen2, 4 vCPU, 12 GiB static memory, 80 GiB OS and 40 GiB database disk | Proposed reference configuration; approve before provisioning |
| IPv4, gateway, DNS, MAC, disk paths, SSH public key | Approve unique target-specific values |
| Ubuntu release and verified media | Pending approval |
| K3s release, immutable installer and binary hashes | Pending provenance acceptance |
| AWX Operator, AWX, PostgreSQL and image references | Pending compatibility and manifest review |

Never reuse another VM's addresses, UUIDs, device names or credentials as new VM constants.

<a id="3-installation-sequence"></a>

## Installation sequence

Complete each applicable procedure on your own host and resolve its required verification checks before proceeding. Later milestones without complete procedures are not ready for execution.

| ID | Required procedure | Independent gate |
|---|---|---|
| AWX-001.1 | Hardware and infrastructure planning | Determine client hardware and configuration requirements |
| AWX-001.2 | Windows OS prerequisites | HOST READINESS: PASS |
| AWX-001.3 | Host hardware health verification | Resolve required hardware checks and review restrictions |
| AWX-001.4 | [Hardware virtualization verification](#awx-0014-r01--hardware-virtualization-verification) | Complete the procedure and verify required checks |
| AWX-001.5 | [Hyper-V installation or verification](#awx-0015-r01--hyper-v-installation-or-verification) | Complete the procedure and verify required checks |
| AWX-001.6 | [Hyper-V host configuration verification](#awx-0016-r01--hyper-v-host-configuration-verification) | Verify host configuration and selected placement |
| AWX-001.7 | [Cumulative independent verification](#awx-0017--cumulative-independent-verification) | Resolve applicable prerequisite checks |
| AWX-001.8 | [Final host preparation and configuration planning](#awx-0018--final-host-preparation-and-configuration-planning) | Follow instructions; verify readiness |
| AWX-002 | [Original Ubuntu ISO and NoCloud seed](#awx-002--original-ubuntu-iso-and-nocloud-seed-preparation) | Source provenance, IMAPI seed, exact root filenames and CIDATA label; actual installer acceptance in AWX-003 |
| AWX-003 | [Provision VM and install Ubuntu with OS disk only](#awx-003--create-and-install-ubuntu-vm-r06) | Preboot identity; OS boot, network, SSH |
| SSH-KEY-000–005 (optional) | [Configure local or separate-workstation SSH access](#ssh-key-workflow--reference-testing) | Selected clients authenticate independently |
| AWX-004 | Attach dedicated database disk after OS boot; identify, partition, format, mount | Host/guest correlation, root exclusion, approved swap guards, actual UUID and persistence |
| AWX-005 | Disable swap, configure persistent modules and sysctls | Independent checks after approved reboot |
| AWX-006 | Acquire verified K3s, guarded installation without initial startup, configure mount dependency, then start | Provenance, mount identity, API/node readiness, persistence and safe negative tests |
| AWX-006 storage | Create dedicated PostgreSQL local storage | Correct node affinity, path and storage configuration before AWX application |
| AWX-007 | Install AWX Operator | Approved rendered manifests, images, CRDs and rollout |
| AWX-008 | Deploy AWX and PostgreSQL; configure administrative access | Workloads ready, PV/PVC Bound, application conditions, authenticated access |
| AWX-009 | Controlled restart and recovery | Mount and database persistence; approved recovery tests |
| AWX-010 | Configure controller and isolated localhost smoke test | Reviewed SCM revision, successful job and sanitized output |
| AWX-011/012 | Final independent verification and acceptance | All applicable required checks resolved |

<a id="4-installation-safety-requirements"></a>

## Installation safety requirements

- Attach only the OS disk during Ubuntu installation: smallest-disk selection can otherwise target the database disk.
- Independently identify the database disk before partitioning or formatting. Preserve root exclusion and narrow approved OS-backed swap allowlist; reject ambiguous or target-backed swap. No automatic remediation.
- Use actual filesystem UUID in persistent mount configuration. Verify dedicated mount before K3s startup; configure the service dependency before initial startup.
- Verify immutable K3s installer and binary provenance, architecture, checksum and trust limitations; no mutable curl-to-shell installation. Preserve all approved F.5 P01–P08 gates.
- Dedicated PostgreSQL storage must precede AWX application deployment. Retain is not backup.
- Use discovered service address and loopback administrative forwarding; protect credentials and verify host identity.
- No procedure may require access to a reference or previously installed AWX VM.

<a id="5-procedure-readiness"></a>

## Procedure readiness

Current customer procedures appear below; remaining procedures will be added incrementally after research and review. Do not use historical scripts as installation instructions. Record actual rebuild results in [clean-rebuild verification](../../verification/AWX-Clean-Rebuild-Verification.md). Track requirements in [validation register](../../verification/Clean-Rebuild-Validation-Register.md). Operational recovery procedures belong in [recovery runbook](../operations/AWX-Recovery-Runbook.md).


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

### SSH-KEY-000 — Identify the installed VM and the host's existing SSH identity

**Execute on the Hyper-V host** in Windows PowerShell 5.1, elevated as the same Windows account that owns the installation key. The VM must be running, and AWX-003V R06 must have passed. This uses the recorded installation configuration rather than a hard-coded IP address, username or key path.

Keep this PowerShell window open for SSH-KEY-003 if you will authorize a second workstation.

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

For Scenario A only, go to the client configuration instructions below. Scenario B continues with SSH-KEY-001.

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

On the Hyper-V host, open the existing SSH-KEY-000 PowerShell session (or establish that context once the VM is running). Verify the received public key against the fingerprint recorded directly on the development workstation:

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
