# Secure Headway — AWX Installation Runbook

**Target:** ubuntu-awx-02 (new Hyper-V VM)  
**Status:** Incremental implementation — partially validated. Current prerequisite procedures below; complete installation pending. Read-only procedures execute after automated checks; configuration-changing procedures require separate authorization.

## 1. Installation controls

Protect ubuntu-awx-01 and the existing Kubernetes cluster. AWX remains local, outside the target cluster; no OPNsense involvement. No cloning, Ansible provisioning or AWS-hosted AWX. Confirm intended target, selected configuration and impact before infrastructure creation, configuration changes, destructive actions and restarts. Customer milestone acceptance and internal publication verification are not required. Read-only verification and diagnostics may execute directly after prerequisite and integrity checks. Each procedure must contain a stable ID/revision, target/account, prerequisites, purpose, expected outcome, complete commented script or manual instructions, BEGIN/END markers, independent PASS/FAIL gates, stop conditions and acceptance criteria. Stop dependent work on failure. Record actual sanitized evidence separately; never publish secrets. Only one approved current revision per step. Pending validation is not verified. Corrected scripts must explain relevant correction rationale in comments and reference history; never edit historical executed bytes.

## 2. Required installation inputs

| Input | Status |
|---|---|
| Hostname | ubuntu-awx-02 |
| Hyper-V host and external switch | Verify and approve |
| Gen2, 4 vCPU, 12 GiB static memory, 80 GiB OS and 40 GiB database disk | Proposed reference configuration; approve before provisioning |
| IPv4, gateway, DNS, MAC, disk paths, SSH public key | Approve unique target-specific values |
| Ubuntu release and verified media | Pending approval |
| K3s release, immutable installer and binary hashes | Pending provenance acceptance |
| AWX Operator, AWX, PostgreSQL and image references | Pending compatibility and manifest review |

Never reuse ubuntu-awx-01 addresses, UUIDs, device names or credentials as new VM constants.

## 3. Installation sequence

AWX-001.2 and AWX-001.3 current callers validated on existing host; AWX-001.4 existing-host runtime verified; AWX-001.5 existing-host runtime verified; AWX-001.6 existing-host runtime verified; AWX-001.7 cumulative review complete subject to stated limitations. Remaining milestones pending.

| ID | Required procedure | Independent gate |
|---|---|---|
| AWX-001.1 | Hardware and infrastructure planning | Existing-host planning accepted conditionally; final values pending |
| AWX-001.2 | Windows OS prerequisites | Existing-host accepted |
| AWX-001.3 | Host hardware health verification | Existing-host runtime verified; conditional readiness retained |
| AWX-001.4 | [Hardware virtualization verification](#awx-0014-r01--hardware-virtualization-verification) | Existing-host runtime verified |
| AWX-001.5 | [Hyper-V installation or verification](#awx-0015-r01--hyper-v-installation-or-verification) | Existing-host runtime verified |
| AWX-001.6 | [Hyper-V host configuration verification](#awx-0016-r01--hyper-v-host-configuration-verification) | Existing-host runtime verified; final placement pending |
| AWX-001.7 | [Cumulative independent verification](#awx-0017--cumulative-independent-verification) | Qualified PASS |
| AWX-001.8 | [Final host preparation and configuration planning](#awx-0018--final-host-preparation-and-configuration-planning) | Follow instructions; verify readiness |
| AWX-002 | Original Ubuntu ISO, customized Autoinstall ISO and NoCloud seed | Source provenance, derived boot media, schema, exact root filenames and cidata label |
| AWX-003 | Provision VM and install Ubuntu with OS disk only | Preboot identity; OS boot, network, SSH |
| AWX-004 | Attach dedicated database disk after OS boot; identify, partition, format, mount | Host/guest correlation, root exclusion, approved swap guards, actual UUID and persistence |
| AWX-005 | Disable swap, configure persistent modules and sysctls | Independent checks after approved reboot |
| AWX-006 | Acquire verified K3s, guarded installation without initial startup, configure mount dependency, then start | Provenance, mount identity, API/node readiness, persistence and safe negative tests |
| AWX-006 storage | Create dedicated PostgreSQL local storage | Correct node affinity, path and storage configuration before AWX application |
| AWX-007 | Install AWX Operator | Approved rendered manifests, images, CRDs and rollout |
| AWX-008 | Deploy AWX and PostgreSQL; configure administrative access | Workloads ready, PV/PVC Bound, application conditions, authenticated access |
| AWX-009 | Controlled restart and recovery | Mount and database persistence; approved recovery tests |
| AWX-010 | Configure controller and isolated localhost smoke test | Reviewed SCM revision, successful job and sanitized output |
| AWX-011/012 | Final independent verification and acceptance | All applicable requirements dispositioned and explicit acceptance |

## 4. Installation safety requirements

- Attach only the OS disk during Ubuntu installation: smallest-disk selection can otherwise target the database disk.
- Independently identify the database disk before partitioning or formatting. Preserve root exclusion and narrow approved OS-backed swap allowlist; reject ambiguous or target-backed swap. No automatic remediation.
- Use actual filesystem UUID in persistent mount configuration. Verify dedicated mount before K3s startup; configure the service dependency before initial startup.
- Verify immutable K3s installer and binary provenance, architecture, checksum and trust limitations; no mutable curl-to-shell installation. Preserve all approved F.5 P01–P08 gates.
- Dedicated PostgreSQL storage must precede AWX application deployment. Retain is not backup.
- Use discovered service address and loopback administrative forwarding; protect credentials and verify host identity.
- No procedure may require access to ubuntu-awx-01 at installation time.

## 5. Procedure readiness and acceptance

Current customer procedures appear below; remaining procedures will be added incrementally after research and review. Do not use historical scripts as installation instructions. Record actual rebuild results in [clean-rebuild verification](../../verification/AWX-Clean-Rebuild-Verification.md). Track requirements in [validation register](../../verification/Clean-Rebuild-Validation-Register.md). Operational recovery procedures belong in [recovery runbook](../operations/AWX-Recovery-Runbook.md).


## AWX-001.1 — Hardware and infrastructure planning

Review the proposed resource allocation above against actual concurrent workloads using AWX-001.3. Verify sufficient CPU, memory, disk capacity and network availability; approve unique identity and storage placement before provisioning. Existing-host planning accepted conditionally; final configuration values remain pending. Optional investigation is in the hardware guide.

## AWX-001.2 R04 — Windows operating system prerequisites

Status: existing-host accepted for prior caller R02, invocation R03 and executable R04; current read-only caller defaults to execution; runtime revalidation pending. Read-only OS checks for Windows 11 Pro/Enterprise x64. Review hardware planning and current Microsoft servicing lifecycle and Windows Update manually. Disabled Hyper-V is a valid fresh-host path; pending restart blocks progression. No update, restart or feature enablement. Verify OS-V01–11 below. Official references: https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information and https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements.

### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Read-only execution mode | Literal Boolean $true by default; $false optionally performs preparation only. Not a machine property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. Only edit the customer configuration values. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.2 R04](https://github.com/jshealysh/secureheadway-infrastructure/blob/9a370e36aa160045bba3eb9fc23959a22aa34540/documentation/installation/installation-runbook-scripts/AWX-001.2-R04.ps1) | `9a370e36aa160045bba3eb9fc23959a22aa34540` | `1BBBB58F7010CAFE3C12FBC5AAB6DB2B6CC5DF1025F0BE015C13B839C163949B` |
| [AWX-001.2.1 R03](https://github.com/jshealysh/secureheadway-infrastructure/blob/65e42b0362e280492b8a08fa03e216cb11a4b96b/documentation/installation/installation-runbook-scripts/AWX-001.2.1-R03.ps1) | `65e42b0362e280492b8a08fa03e216cb11a4b96b` | `7108EE058A0C0813E1D52A4273A35300361F395784671D5F76DFD0BDF231F7FA` |

Historical source: [R03 procedure](https://github.com/jshealysh/secureheadway-infrastructure/blob/14b5da4b2e4bf604f574d4cb44fde9eaeea64ecc/documentation/installation/AWX-Installation-Runbook.md); R01 acceptance preserved below. Do not execute historical revisions. Exact downloaded bytes are verified; do not re-save.

### AWX-001.2.2 R03 — Customer caller

Review both associated files. Copy and run this complete block as published; no edits or separate preparation run are required. All prerequisite, checksum and syntax checks remain mandatory. Optionally set the Boolean to false for preparation-only troubleshooting. No interactive prompts.

```powershell
& {
    # AWX-001.2.2 R03 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.2.2 R03 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Read-only procedure: true executes after all checks; false optionally prepares only.
        $ExecutionApproved = $true

        # 2. Reject wrong target, shell, privilege or invalid approval before download.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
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
        $SourceCommit = '65e42b0362e280492b8a08fa03e216cb11a4b96b'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.2.1-R03.ps1'
        $ExpectedSHA256 = '7108EE058A0C0813E1D52A4273A35300361F395784671D5F76DFD0BDF231F7FA'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.2.1-R03-' + [guid]::NewGuid().ToString() + '.ps1'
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
        if (@($errors).Count -gt 0) {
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
        Write-Host "=== END AWX-001.2.2 R03 | Windows host | $status ==="
    }
}
```

### Expected results and verification

Optional preparation: caller and invocation BEGIN/END PREPARATION PASS, both digests and syntax checks PASS, executable execution NOT PERFORMED, no AWX-001.2 R04 child BEGIN. Default execution: perform all checks; child BEGIN/END PASS, caller and invocation EXECUTION PASS. Review actual child outputs; outer markers alone do not establish acceptance. Stop on any failure, unexpected result or unresolved readiness concern. Keep actual outputs, discovered name, approved inputs and execution evidence private. Published revisions, source commits and digests are public metadata. No automatic remediation or execution policy bypass. Prior existing-host runtime accepted; revised caller runtime, fresh-host and negative paths remain pending.

### Customer acceptance criteria

| ID | Required verification | Existing-host disposition |
|---|---|---|
| OS-V01 | Confirm intended physical host | PASS (administrator confirmation) |
| OS-V02 | Administrative privileges | PASS |
| OS-V03 | Windows PowerShell compatibility | PASS |
| OS-V04 | Windows OS family | PASS |
| OS-V05 | Edition within guide scope | PASS |
| OS-V06 | Supported servicing lifecycle | Accepted (prior lifecycle review; customer must independently check current Microsoft information) |
| OS-V07 | x86-64 architecture | PASS |
| OS-V08 | Hyper-V feature state | PASS |
| OS-V09 | Common servicing restart indicators | PASS |
| OS-V10 | Windows Update status | PASS (administrator confirmation) |
| OS-V11 | Overall existing-host prerequisite acceptance | Accepted |

Customers must explicitly check Settings > Windows Update, review applicable updates, compare their installed build with Microsoft's current release information, and resolve outstanding required updates/restarts before acceptance. A false restart indicator does not establish patch currency. Review driver applicability separately; maintenance and restarts require separate authorization. After maintenance repeat the approved prerequisite checks. A restore point is not a VM/data backup. Use https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information and https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro for current lifecycle information. Do not hardcode lifecycle dates. Record private evidence locally. Existing 28 rebuild requirements remain unchanged.

## AWX-001.3 — Host hardware health verification

Status: corrected revisions pending runtime validation; prior revisions accepted with conditional hardware readiness; current read-only caller defaults to execution; runtime revalidation pending. Read-only processor, memory, disk, display, event and Hyper-V inventory. Reuse for AWX-001.1 planning; repeat after material maintenance. Collection PASS is not health certification. Disabled Hyper-V is valid; unexpected or pending feature states stop the procedure. No stress test, driver changes, restart or VM changes.

### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Read-only execution mode | Literal Boolean $true by default; $false optionally performs preparation only. Not a machine property. |
| EventLookbackDays | Customer-configured | Integer 1 through 30 days; default 7. Select based on required event review interval, not a discovered property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. The interval determines how far back the System event log is queried; use an unquoted integer. Log retention may limit available records. Only edit the customer configuration values. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.3.4 R04](https://github.com/jshealysh/secureheadway-infrastructure/blob/642f75eb5d0309a4f9c358d30c45aa9243ba345c/documentation/installation/installation-runbook-scripts/AWX-001.3.4-R04.ps1) | `642f75eb5d0309a4f9c358d30c45aa9243ba345c` | `6C51E14F13B627C45ACFBE2DFB7540BE7E12CFAB1A47E08A8477504C511E84DF` |
| [AWX-001.3.3 R04](https://github.com/jshealysh/secureheadway-infrastructure/blob/c41cb93f534d70374bd3964bf54e77c2a8cf4e26/documentation/installation/installation-runbook-scripts/AWX-001.3.3-R04.ps1) | `c41cb93f534d70374bd3964bf54e77c2a8cf4e26` | `3367A57C4E50B42406EAA6889689C190726C233DEBE5E3A95A862F224D391C82` |

Historical source: [R02 procedures](https://github.com/jshealysh/secureheadway-infrastructure/blob/14b5da4b2e4bf604f574d4cb44fde9eaeea64ecc/documentation/installation/AWX-Installation-Runbook.md). Do not execute historical revisions. Exact downloaded bytes are verified; do not re-save.

### AWX-001.3.5 R06 — Customer caller

Review both associated files. Copy and run this complete block as published; no edits or separate preparation run are required. All prerequisite, checksum and syntax checks remain mandatory. Optionally set the Boolean to false for preparation-only troubleshooting. No interactive prompts.

```powershell
& {
    # AWX-001.3.5 R06 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.5 R06 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Read-only procedure: true executes after all checks; false optionally prepares only.
        $ExecutionApproved = $true
        # Customer-selected integer event interval, 1 through 30 days.
        $EventLookbackDays = 7

        # 2. Reject wrong target, shell, privilege or invalid approval before download.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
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

        if ($EventLookbackDays -isnot [int] -or $EventLookbackDays -lt 1 -or $EventLookbackDays -gt 30) {
            throw 'Lookback must be an integer from 1 through 30 days.'
        }
        Write-Host "Event lookback days: $EventLookbackDays"

        # 3. RELEASE METADATA - fixed values; never substitute a moving branch.
        $SourceCommit = 'c41cb93f534d70374bd3964bf54e77c2a8cf4e26'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.3.3-R04.ps1'
        $ExpectedSHA256 = '3367A57C4E50B42406EAA6889689C190726C233DEBE5E3A95A862F224D391C82'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.3.3-R04-' + [guid]::NewGuid().ToString() + '.ps1'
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
        if (@($errors).Count -gt 0) {
            $errors | Out-Host
            throw 'Invocation syntax validation failed.'
        }
        Write-Host 'Invocation integrity and syntax: PASS'

        # 6. Recheck immediately before invocation and pass all three values explicitly.
        # The child performs its own executable integrity and approval checks.
        # Do not bypass execution policy; retain files for private evidence.
        if ((Get-FileHash -LiteralPath $InvocationPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) {
            throw 'Pre-invocation checksum mismatch.'
        }
        Write-Host "Observed NetBIOS name: $ComputerName"
        Write-Host "Execution approved: $ExecutionApproved"
        & $InvocationPath -ComputerName $ComputerName -ExecutionApproved $ExecutionApproved -EventLookbackDays $EventLookbackDays
        if ($ExecutionApproved) { $status = 'EXECUTION PASS' }
        else { $status = 'PREPARATION PASS' }
    } finally {
        Write-Host "=== END AWX-001.3.5 R06 | Windows host | $status ==="
    }
}
```

### Expected results and verification

Optional preparation: caller and invocation BEGIN/END PREPARATION PASS, both digests and syntax checks PASS, executable execution NOT PERFORMED, no AWX-001.3.4 R04 child BEGIN. Default execution: perform all checks; child BEGIN/END PASS, caller and invocation EXECUTION PASS. Review actual child outputs; outer markers alone do not establish acceptance. Stop on any failure, unexpected result or unresolved readiness concern. Keep actual outputs, discovered name, approved inputs and execution evidence private. Published revisions, source commits and digests are public metadata. No automatic remediation or execution policy bypass. Runtime, fresh-host and negative paths remain pending.

### AWX-001.3.7 Independent verification

| ID | Acceptance criterion |
|---|---|
| HW-H01 | Intended physical host and elevation confirmed |
| HW-H02 | Inventory collection completes successfully |
| HW-H03 | Physical disk and volume reported health reviewed |
| HW-H04 | Display device status reviewed |
| HW-H05 | Available memory and storage headroom appropriate to planned workloads |
| HW-H06 | Recent relevant System events reviewed in context, including recurrence after maintenance when applicable |
| HW-H07 | No unresolved readiness-blocking issue, or explicitly documented conditional administrator acceptance with restrictions |
| HW-H08 | Overall host readiness accepted by administrator |

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Current standalone scripts remain pending runtime validation. No separate execution authorization is required for this read-only procedure.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and review findings before any configuration-changing remediation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful integrity and syntax checks and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.

## Governing requirements and historical traceability

Use the complete current read-only caller as published, with Boolean true. Preparation-only mode (false) is optional; no separate preparation run or execution authorization is required. Configuration-changing procedures retain explicit authorization. Standalone invocation and executable files are pinned and verified; do not edit downloaded bytes. Automatically discovered values are consistency checks, not independent target proof. No common execution framework or Ansible dependency. See [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md), [Documentation Framework](../framework/Documentation-Framework-Design.md), [verification](../../verification/AWX-Clean-Rebuild-Verification.md) and [validation register](../../verification/Clean-Rebuild-Validation-Register.md). DOC-SEP-001–074 remain traceable; standalone architecture supersedes embedded executable extraction. [Historical document at accepted baseline](https://github.com/jshealysh/secureheadway-infrastructure/blob/38d071e922dd8a7edafca481faa732640535e962/documentation/installation/AWX-Installation-Runbook.md) preserves prior decisions and acceptance records; do not execute historical procedures. Fresh-host and negative-path coverage remain outstanding. No private host details belong in public evidence.


## AWX-001.4 R01 — Hardware virtualization verification

Purpose: verify x64 processor, hardware DEP and virtualization prerequisites on the intended physical Windows host. Read-only; no BIOS changes, feature enablement, VM startup or restart. Complete AWX-001.2 and AWX-001.3 first and resolve blocking findings. Independently confirm physical host identity. Elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory required. Microsoft reference: https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements.

Existing active Hyper-V: require enabled full feature, active hypervisor, running vmms and successful local Get-VMHost query. Processor virtualization flags may be masked; report them without claiming independent firmware/SLAT verification. Fresh host: disabled full feature and no active hypervisor; require affirmative firmware virtualization, SLAT and VM monitor extensions on every processor. Both paths require x64 and DEP. Other states stop for manual review (including active hypervisor from VBS without full Hyper-V). No automatic remediation. This is not a guest boot test or overall host readiness acceptance.

ComputerName is automatically discovered from the local environment; name consistency is not independent physical identity proof. ExecutionApproved is Boolean true by default for this read-only procedure; false optionally prepares only. No customer edits required. Keep immutable source metadata unchanged.

| Associated file | Immutable commit | SHA-256 |
|---|---|---|
| AWX-001.4-R01.ps1 | `fc9cc381c2b5263a4bd5f81bae0d7b621f9c8903` | `E633119B8C0520D09F61ED06183D6FA8C8FD39D708A5562605EB9E3DBD62197D` |
| AWX-001.4.1-R01.ps1 | `4c9e7ad19838b758278efa5a1a27e9937cce2af2` | `A01DB562B1C793A7483FD80DFC09B7DE8B706BFEBF14E742D7FCD4F590DC9A38` |

### AWX-001.4.2 R01 — Customer caller

Copy and execute the complete block as published. No separate preparation run required.

```powershell
& {
    # AWX-001.4.2 R01 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.4.2 R01 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Read-only procedure: true executes after all checks; false optionally prepares only.
        $ExecutionApproved = $true

        # 2. Reject wrong target, shell, privilege or invalid approval before download.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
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
        $SourceCommit = '4c9e7ad19838b758278efa5a1a27e9937cce2af2'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.4.1-R01.ps1'
        $ExpectedSHA256 = 'A01DB562B1C793A7483FD80DFC09B7DE8B706BFEBF14E742D7FCD4F590DC9A38'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.4.1-R01-' + [guid]::NewGuid().ToString() + '.ps1'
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
        if (@($errors).Count -gt 0) {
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
        Write-Host "=== END AWX-001.4.2 R01 | Windows host | $status ==="
    }
}
```

### Expected results

Both integrity and syntax checks PASS, pre-execution integrity PASS, executable AWX-001.4 R01 PASS and both outer EXECUTION PASS markers. Review actual selected path and evidence. Optional preparation reports NOT PERFORMED and PREPARATION PASS. Stop on failure; do not change firmware, features or services automatically. Keep actual host details private.

| ID | Verification |
|---|---|
| VT-V01 | Physical identity confirmed, shell and elevation valid |
| VT-V02 | Immutable source, digests, syntax and execution markers match |
| VT-V03 | x64 processor and DEP availability established |
| VT-V04 | Hypervisor and feature state determine appropriate path |
| VT-V05 | Existing host: vmms running and local Get-VMHost succeeds; fresh host: all three processor capability flags true |
| VT-V06 | Review path limitations and readiness before dependent work |

Status: existing-host runtime verified; fresh-host and negative-path verification pending. No infrastructure changes authorized.


## AWX-001.5 R01 — Hyper-V installation or verification

Target: intended physical Windows host, elevated Windows PowerShell 5.1. Complete AWX-001.2–4 and resolve blocking findings. Confirm physical identity, HTTPS access to GitHub and writable temporary directory. Purpose: establish installed Hyper-V platform and PowerShell management readiness. Official reference: https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/install-hyper-v.

### Installation path selection

Existing installed host: run the read-only caller below directly. Fresh host with Hyper-V disabled: after successful fresh-host AWX-001.4 checks, review Windows Update, restart requirements and workload impact. Obtain explicit authorization for feature installation and separately for restart. Do not use the following command on an existing enabled or pending installation. On the independently confirmed physical host in elevated Windows PowerShell 5.1, only after authorization, run:

```powershell
# Install full Hyper-V and management components without automatic restart.
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All -NoRestart -ErrorAction Stop
```

Review the returned state and RestartNeeded value. Stop on failure or ambiguous state; do not automatically retry. If restart required, save work, shut down affected workloads safely and obtain explicit restart authorization before restarting through Windows. After restart, rerun the OS and virtualization checks and then the caller below. This manual installation path is not runtime validated; do not execute it on the existing reference host. Pending or partially installed features require manual review, not automatic remediation.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| AWX-001.5-R01.ps1 | `fdcb7127b46191b16a5b5faeb1842dcab816c3f2` | `EF3F4F704D8E6773A56AF21033F05EF2798804680815F8CD4AB388F013E344C3` |
| AWX-001.5.1-R01.ps1 | `83db302e687e1877ace092b5874f661787154f2b` | `535B825458CA40B1537D0BC5E989D5709AC36EBB30E8061042967C1380B79D3D` |

### AWX-001.5.2 R01 — Customer caller

Copy and execute as published. ComputerName is automatically discovered; independently confirm physical identity. ExecutionApproved defaults to true for read-only verification; false optionally prepares only. No edits required. Keep release metadata unchanged.

```powershell
& {
    # AWX-001.5.2 R01 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.5.2 R01 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Read-only procedure: true executes after all checks; false optionally prepares only.
        $ExecutionApproved = $true

        # 2. Reject wrong target, shell, privilege or invalid approval before download.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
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
        $SourceCommit = '83db302e687e1877ace092b5874f661787154f2b'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.5.1-R01.ps1'
        $ExpectedSHA256 = '535B825458CA40B1537D0BC5E989D5709AC36EBB30E8061042967C1380B79D3D'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.5.1-R01-' + [guid]::NewGuid().ToString() + '.ps1'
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
        if (@($errors).Count -gt 0) {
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
        Write-Host "=== END AWX-001.5.2 R01 | Windows host | $status ==="
    }
}
```

### Expected results and verification

| ID | Verification |
|---|---|
| HV-V01 | Target, shell, elevation, source integrity and syntax |
| HV-V02 | CBS and Windows Update restart indicators absent |
| HV-V03 | Required platform, services and PowerShell features enabled |
| HV-V04 | Active hypervisor and running VM management service |
| HV-V05 | Required Hyper-V cmdlets available; local host, VM and switch queries succeed |
| HV-V06 | Executable PASS and both outer EXECUTION PASS markers; review limitations |

GUI management client reported but not separately required. Empty VM/switch inventories are valid. Cmdlet discovery does not test creation operations. Restart indicators are not exhaustive. No configuration changes or VM startup by caller. Stop on failure and review. Status: existing-host runtime verified; fresh-host installation and negative-path testing pending.


## AWX-001.6 R01 — Hyper-V host configuration verification

Target: independently confirmed physical Windows Hyper-V host, elevated Windows PowerShell 5.1. Complete AWX-001.2–5 and resolve blocking findings. HTTPS access to GitHub and writable temporary directory required. Read-only discovery; no creation, changes or restarts. ComputerName is automatically discovered; ExecutionApproved defaults true, false optionally prepares only. Proposed planning values in executable: ubuntu-awx-02, 4 vCPU, 12 GiB RAM, 80 GiB OS and 40 GiB database disk. These are reference planning values, not approved provisioning inputs.

Review default VM/VHD paths and existence, disk/partition/volume mapping, free capacity on each selected volume with overhead, external switch and physical adapter association, MAC allocation range and existing VM adapter MACs, name availability and memory/CPU snapshot. Default paths need not be selected; missing defaults require review. Do not pool free space across volumes. A separate virtual disk does not imply separate physical media. Confirm selected storage paths and permissions before provisioning. External switch must exist for this gate; if absent, stop and obtain separate authorization for network configuration. Adapter status, teaming and actual LAN connectivity require manual review. Local VM MAC inventory does not establish LAN-wide uniqueness; check router reservations and approved inventory before selecting IP/MAC. Startup memory sum is not maximum dynamic memory usage; preserve host overhead and concurrent workload restrictions. No final placement or network identity approval implied by collection PASS.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| AWX-001.6-R01.ps1 | `50e930ad1a7c42e362369d2322121c184bf81334` | `41AC5039E7C6902E72C8A116BC7132C6C6F288F2765ED69C417217DB7B325AF7` |
| AWX-001.6.1-R01.ps1 | `0c9b55f5f872e874631dfbaf26b057afc9c219cf` | `9F8FA0DD926B3DDE6094823112EB8AC73303B1BDFF139E88D9D3D16C54EEF5D4` |

### AWX-001.6.2 R01 — Customer caller

Copy and execute the complete block as published; no edits or separate preparation run required. Keep release metadata unchanged.

```powershell
& {
    # AWX-001.6.2 R01 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.6.2 R01 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Read-only procedure: true executes after all checks; false optionally prepares only.
        $ExecutionApproved = $true

        # 2. Reject wrong target, shell, privilege or invalid approval before download.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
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
        $SourceCommit = '0c9b55f5f872e874631dfbaf26b057afc9c219cf'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.6.1-R01.ps1'
        $ExpectedSHA256 = '9F8FA0DD926B3DDE6094823112EB8AC73303B1BDFF139E88D9D3D16C54EEF5D4'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.6.1-R01-' + [guid]::NewGuid().ToString() + '.ps1'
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
        if (@($errors).Count -gt 0) {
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
        Write-Host "=== END AWX-001.6.2 R01 | Windows host | $status ==="
    }
}
```

### Expected results and verification

| ID | Verification |
|---|---|
| HC-V01 | Target, shell, elevation, immutable source, syntax and completion markers |
| HC-V02 | Default paths and MAC range discovered; review path existence |
| HC-V03 | Disk/partition/volume mapping and capacity reviewed; final placement pending approval |
| HC-V04 | External switch present; physical adapter association reviewed |
| HC-V05 | Proposed VM name absent; existing VM adapter MAC inventory reviewed |
| HC-V06 | Current CPU/RAM snapshot and concurrent workload restrictions reviewed |
| HC-V07 | Final placement, network identity and resource approval explicitly tracked before provisioning |

Expected executable PASS and both outer EXECUTION PASS markers; review all actual observations. Collection PASS is not final provisioning readiness. Stop on failure. Keep actual inventory private. Status: existing-host runtime verified; final placement approval and negative-path validation pending.


## AWX-001.7 — Cumulative independent verification

2026-12-07: six current customer callers and twelve associated standalone scripts reviewed. All twelve current standalone files matched their immutable pinned versions in content and Git blob; SHA-256 recalculated from ASCII content and matched all twelve pins. Six caller defaults true and BEGIN identifiers reviewed. Existing-host runtime evidence previously reviewed and recorded in Current State Index. No repeat execution required for this scoped review. CIV-01–03 PASS; CIV-04 current status reconciliation; CIV-05 qualified PASS subject to conditional hardware readiness and concurrent workload restrictions; CIV-06 outstanding requirements tracked; CIV-07 qualified (new records sanitized, historical disclosure/private archive review outstanding); CIV-08 ready for formal conditional host acceptance review, not provisioning approval. Fresh-host and negative-path testing, final storage/network/resource decisions, physical identity and LAN uniqueness confirmation before provisioning remain required as applicable. No clean rebuild requirement closed. Internal project AWX-001 accepted on 2026-12-07 for the existing host and customer documentation, subject to conditional readiness and workload restrictions; customers follow AWX-001.8 without formal milestone acceptance. No infrastructure changes.


## AWX-001.8 — Final host preparation and configuration planning

**Target:** Intended physical Windows Hyper-V host. **Purpose:** Prepare the values needed for the Ubuntu installation media and new AWX VM. No VM, directory, virtual disk, switch or network reservation is created by this procedure. Use your own environment; examples are illustrative, not values to copy. No formal customer acceptance record is required.


### AWX-001.8.0 — Installation objective, architecture and parameter overview

The objective is to create a new Generation 2 Hyper-V VM and install Ubuntu Server using Ubuntu Autoinstall, without manually entering every installation setting. This is the foundation for the local AWX controller; K3s, dedicated PostgreSQL storage and AWX are installed in later procedures.

#### How the three ISO images work together

The reference installation uses three ISO artifacts, but only two are attached to the new VM. The original Ubuntu ISO is the unchanged upstream source; a reusable customized derivative supplies automated boot settings; a separate per-VM NoCloud seed supplies machine-specific configuration.

| Artifact | Example filename | Creation and use |
|---|---|---|
| Original Ubuntu Server ISO | ubuntu-24.04.5-live-server-amd64.iso | Download from Canonical; verify trusted release checksum; retain unchanged as source. |
| Customized Ubuntu Autoinstall ISO | secureheadway-ubuntu-24.04.5-autoinstall.iso | Derive from verified original by modifying GRUB boot configuration and preserving boot structures; reusable after verification. |
| NoCloud seed ISO | seed-ubuntu-awx-02.iso | Generate from unique VM-specific user-data and meta-data; attach as configuration DVD, not boot media. |

Names and release are illustrative historical/reference values, not approved release pins. A duplicate-download suffix such as (1) does not establish file identity; verify bytes.

```mermaid
flowchart TD
    A[Verified original Ubuntu ISO] --> B[Extract and modify GRUB configuration]
    B --> C[Rebuild and verify reusable Autoinstall ISO]
    D[Customer VM parameters] --> E[Hyper-V virtual hardware]
    D --> F[Generate and validate user-data and meta-data]
    F --> G[Per-VM seed ISO: cidata]
    C --> H[Boot new VM from customized DVD]
    G --> H
    E --> H
    H --> I[cloud-init discovers NoCloud]
    I --> J[Subiquity installs Ubuntu on OS VHDX]
    J --> K[First boot and OS verification]
```

Hyper-V creates the virtual hardware. The customized Ubuntu ISO contains the OS and installer, with boot arguments intended to initiate Autoinstall. NoCloud supplies configuration, not the OS or virtual hardware. Subiquity consumes the Autoinstall configuration and installs Ubuntu. Attach only the OS VHDX during installation; attach the database disk in AWX-004. After successful installation, remove installation media and boot from the OS disk as directed in AWX-003.

#### How the reusable customized ISO is created

AWX-002 will provide a complete from-scratch procedure, including tool installation, working directories, source integrity, extraction, modification, rebuild and verification. The historical approach uses xorriso on Linux or WSL to extract /boot/grub/grub.cfg, modify the intended boot entry, then map the modified file into a new ISO while replaying the source boot configuration. The original ISO remains unchanged.

Illustrative historical command pattern (not an executable customer procedure yet):

```bash
xorriso -osirrox on -indev original/ubuntu.iso \
  -extract /boot/grub/grub.cfg custom/grub.cfg
# Edit and inspect the intended GRUB entry before rebuilding.
xorriso -indev original/ubuntu.iso -outdev custom/autoinstall.iso \
  -map custom/grub.cfg /boot/grub/grub.cfg -boot_image any replay -commit
```

The intended kernel entry historically used `linux /casper/vmlinuz autoinstall ds=nocloud ---`. The autoinstall argument requests unattended installation; ds=nocloud selects the datasource; the remaining boot syntax must be checked against the chosen release. Do not assume every GRUB entry (including HWE) is modified. Verify the default entry, timeout, actual embedded configuration, boot structures, source and output SHA-256, and boot compatibility before use. A derived ISO has its own checksum; it is not expected to match the upstream checksum. Reuse only a verified compatible derivative; do not rely on a filename or historical checksum alone.

#### How the per-VM seed ISO is created

Generate exact root files user-data and meta-data from the selected VM configuration. The historical approach used a Linux ISO creation utility with Rock Ridge and Joliet extensions; AWX-002 will select and validate the exact tool and command. An illustrative genisoimage command pattern is:

```bash
genisoimage -R -J -V cidata -input-charset utf-8 \
  -o seed-ubuntu-awx-02.iso -graft-points \
  "user-data=./user-data" "meta-data=./meta-data"
```

This is not yet an approved executable procedure. ISO9660-only filename representations can truncate or transform names; verify the effective filenames through the filesystem extensions used by the guest, exact root placement, volume label and actual file bytes against validated source files. A successful creation command or existing ISO is insufficient. Protect seed files and ISO as sensitive configuration. Generate a fresh seed for each VM; never reuse the reference VM's identity, address or credentials.

#### ISO lifecycle and Hyper-V attachment

| Activity | Original | Customized | Seed |
|---|---|---|---|
| Upstream download | Yes | No | No |
| Contains Ubuntu installer | Yes | Yes | No |
| Machine-specific configuration | No | No | Yes |
| Reusable across compatible VMs | Yes | Yes | No |
| Attached for reference installation | No | Boot DVD | Configuration DVD |
| Needed for normal installed OS operation | No | No | No |

Configure two virtual DVD drives in the Generation 2 VM: boot from the customized Ubuntu ISO, and attach the seed ISO as the second DVD. The original ISO stays in source storage. The OS VHDX is the only installation target. Exact firmware, boot order and post-install media removal are covered in AWX-003.

#### What NoCloud contains

NoCloud is a cloud-init datasource that works without a cloud provider or remote metadata service. Our local seed ISO uses the volume label `cidata` and exact root filenames:

| File | Purpose |
|---|---|
| `user-data` | Cloud-config containing the Autoinstall mapping: identity, networking, storage, SSH and other installation settings. |
| `meta-data` | Instance ID and local hostname; use a unique instance ID for each new instance. |
| `network-config` | Optional separate NoCloud network definition; not planned here because installation networking is defined in Autoinstall user-data. |

Do not append .yaml or .txt to the required filenames. Protect the seed ISO and source files because they can contain password hashes and private network details. Never include SSH private keys or plaintext passwords. The seed is not a backup and is not a general-purpose VM image.

#### Parameter overview and usage matrix

The following tables explain what each value does, where it is consumed and when to obtain it. Customer-selected values depend on the environment; reference defaults are supplied by the runbook; generated values are produced by the later procedure. Examples are illustrative, not approved values or executable configuration. Hyper-V VM name and Linux hostname are distinct fields even when deliberately set to the same value.

| Hyper-V parameter | Purpose and destination | Acquisition / timing |
|---|---|---|
| VM name | Hyper-V inventory identity | Choose unused name; reference ubuntu-awx-02; 8.1/8.6 |
| Generation | UEFI virtual firmware | Reference Gen2; 8.6 |
| vCPU count | Guest processing capacity | Reference 4; calculate in 8.2 |
| Startup RAM | Guest memory capacity | Reference 12 GiB; calculate in 8.2 |
| Dynamic memory | Controls changing guest allocation | Reference disabled; 8.2 |
| VM configuration directory | Stores VM configuration | Select in 8.3 |
| OS VHDX path and capacity | Ubuntu system disk | Select path; reference 80 GiB; 8.3 |
| Database VHDX path and capacity | Dedicated PostgreSQL disk, not attached during OS installation | Select path; reference 40 GiB; 8.3; attach AWX-004 |
| External switch | Connects guest to intended LAN | Exact switch name; 8.4 |
| Static MAC | Stable NIC identity; also used in user-data network match | Select and validate in 8.5 |
| Automatic checkpoints | Controls automatic checkpoint creation | Reference disabled; 8.6 |
| Secure Boot settings | UEFI boot security and media compatibility | Determine in AWX-002/003; do not assume disabled |

| Ubuntu identity parameter | Purpose and destination | Acquisition / timing |
|---|---|---|
| Linux hostname | OS identity; user-data identity.hostname and meta-data local-hostname | Choose valid unique name; 8.6 |
| Instance ID | cloud-init instance identity; meta-data instance-id | Generate unique value in AWX-002 |
| Installation username | Initial administrative account; user-data identity.username | Choose in AWX-002 |
| Password hash | Initial account password verifier; user-data identity.password | Generate securely in AWX-002 |
| SSH public key | Authorized remote login; user-data ssh.authorized-keys | Obtain public key and verify matching private key access in AWX-002 |
| Locale | Language/regional settings; user-data locale | Reference en_US.UTF-8; select in AWX-002 |
| Keyboard layout | Console input layout; user-data keyboard | Reference us; select in AWX-002 |
| Time zone | Local OS time; user-data timezone | Example America/New_York; select in AWX-002 |

| Network parameter | Purpose and destination | Acquisition / timing |
|---|---|---|
| MAC address | Match correct guest NIC; Hyper-V and user-data network | 8.5; same address in both |
| IPv4 address | Stable guest address; user-data network addresses | Select unique address in 8.5 |
| Subnet prefix | Defines local subnet; user-data CIDR address | Confirm in 8.5 |
| Default gateway | Default route; user-data network routes | Confirm in 8.5 |
| DNS servers | Name resolution; user-data nameservers | Confirm in 8.5 |
| DNS search domain | Optional local name suffix; user-data nameservers search | Obtain if needed in 8.5 |
| DHCPv4 setting | Static versus automatic IPv4; user-data dhcp4 | Reference false; validate in AWX-002 |

| Installation setting | Purpose and destination | Acquisition / timing |
|---|---|---|
| Autoinstall schema version | user-data autoinstall.version | Reference 1; validate against selected installer in AWX-002 |
| Storage layout and target selection | user-data storage; partition OS VHDX only | Runbook-controlled safe design; AWX-002/003 |
| SSH server installation | user-data ssh.install-server | Reference true; AWX-002 |
| SSH password authentication | user-data ssh.allow-pw | Proposed false; ensure working key access; AWX-002 |
| Packages, updates and installation source | Installer profile and package/update behavior | Runbook-controlled settings established in AWX-002 |

| Media parameter | Purpose and destination | Acquisition / timing |
|---|---|---|
| Ubuntu release | OS version and compatibility | Select and verify in AWX-002 |
| Original Ubuntu ISO filename and absolute path | Unchanged source for customized media | Obtain in AWX-002 |
| Customized ISO filename and absolute path | Hyper-V boot DVD media | Generate or verify compatible derivative in AWX-002 |
| Customized ISO SHA-256 and GRUB settings | Derived media identity and automated boot behavior | Generate and verify in AWX-002 |
| Ubuntu ISO SHA-256 | Integrity check against trusted release metadata | Obtain and verify in AWX-002 |
| Seed ISO filename and absolute path | Hyper-V configuration DVD media | Generate in AWX-002 |
| Seed ISO volume label | NoCloud discovery | Reference cidata; verify in AWX-002 |
| Seed ISO contents | Exact root files and validated configuration | Generate and independently inspect in AWX-002 |

#### Illustrative seed data — not executable installation instructions

This excerpt shows how selected parameters map into YAML. It deliberately omits the storage layout and other final settings; do not use it to boot an installer. AWX-002 will provide complete validated files and generation instructions.

```yaml
#cloud-config
autoinstall:
  version: 1
  identity:
    hostname: ubuntu-awx-02
    username: awxadmin
    password: "<generated-password-hash>"
  locale: en_US.UTF-8
  keyboard:
    layout: us
  timezone: America/New_York
  ssh:
    install-server: true
    allow-pw: false
    authorized-keys:
      - "<customer-ssh-public-key>"
  network:
    version: 2
    ethernets:
      awx-network:
        match:
          macaddress: "02:00:00:00:50:25"
        dhcp4: false
        addresses:
          - 192.168.50.25/24
        routes:
          - to: default
            via: 192.168.50.1
        nameservers:
          addresses:
            - 192.168.50.1
```

Illustrative meta-data:

```yaml
instance-id: ubuntu-awx-02-001
local-hostname: ubuntu-awx-02
```

#### What happens next

AWX-001.8 collects host and network planning values using the following instructions. AWX-002 covers the complete three-ISO lifecycle using the planned sequence below. AWX-003 creates the VM, configures virtual hardware, attaches only the OS disk, customized boot ISO and per-VM seed ISO, initiates Autoinstall and verifies the installed OS. AWX-004 attaches and prepares the dedicated database disk. No media acquisition, seed generation or VM creation occurs in AWX-001.8.

### AWX-001.8.1 — Review prerequisite verification results

Complete AWX-001.1–001.6 using the applicable host paths. Review the actual outputs, not just the outer PASS markers. Confirm the intended physical host, supported Windows edition, active Hyper-V and management tools, absence of reported pending restart indicators, healthy reported storage, adequate resources, available external switch and unused proposed VM name. Review hardware event findings if applicable. AWX-001.7 is internal publication/evidence review; customers need not reproduce it. If a required check fails, return to that procedure and resolve the cause before continuing. A successful inventory query is not proof of hardware stability. Unresolved instability or unexplained recurring critical errors that could affect installation require investigation; do not proceed with a known blocking issue. Refresh AWX-001.6 if hardware, VM inventory or workload state changes.

### AWX-001.8.2 — Determine CPU and memory allocation

Use Logical processors, Installed RAM GiB, Available RAM GiB and the existing VM inventory from AWX-001.6. The reference starting configuration for a small local AWX controller is 4 vCPU and 12 GiB static memory, not a universal minimum or production sizing guarantee. Select resources based on expected concurrent jobs, execution environments, database activity and other host workloads. Do not allocate more vCPUs to the new VM than available logical processors; assess concurrent CPU demand separately because logical processor count alone does not guarantee performance.

Calculate estimated remaining available memory = currently available RAM minus proposed AWX startup RAM. Example: 48 GiB available minus 12 GiB = 36 GiB before additional VM overhead and future workload growth. Choose a reserve for Windows, Hyper-V overhead and expected workload growth; for illustration, a further 8 GiB reserve leaves 28 GiB for additional demand. This reserve is an example, not a prescribed minimum. For a separate concurrent-startup budget, add the startup memory of all VMs you intend to run together (including AWX) and allow for host memory and overhead; account for dynamic-memory maximums or realistic peak demand. Do not subtract already running VM allocations twice from current available memory. If the combined budget exceeds installed memory or the current available memory cannot accommodate AWX plus reserve, reduce concurrency, free resources or increase capacity before provisioning. Record practical workload restrictions in your local notes. Recheck capacity immediately before starting the new VM.

### AWX-001.8.3 — Determine storage capacity and placement

Use Get-Disk, Get-Partition and Get-Volume results already collected by AWX-001.6. Match DiskNumber to the partition DriveLetter and then the volume FreeGiB. Two drive letters do not necessarily represent separate physical disks. Select healthy online storage accessible to Hyper-V. Use 80 GiB OS and 40 GiB database VHDX as reference capacities. Allow for VM configuration, runtime files, installation media, checkpoints if any, growth and other workloads. Budget full configured disk capacity even for dynamically expanding VHDX. If both disks use one volume, budget at least 120 GiB plus overhead and reserve on that volume; if separate, budget 80 and 40 GiB plus respective overhead and reserve. Separate physical drives are optional and do not provide redundancy or backup.

In File Explorer inspect the selected parent directories, existing VM folders and free space. In Hyper-V Manager inspect Hyper-V Settings > Virtual Hard Disks and Virtual Machines for defaults; you may choose other suitable locations. Example paths only: C:\Hyper-V\VMs\ubuntu-awx-02, C:\Hyper-V\Disks\ubuntu-awx-02-os.vhdx and E:\Hyper-V\Disks\ubuntu-awx-02-db.vhdx. Select distinct absolute paths, ensure intended parent storage is accessible to the host and Hyper-V service, and ensure no existing VM or VHDX will be overwritten. Do not create directories or change permissions here; actual access and collision checks belong to provisioning. If capacity or access is uncertain, choose another location or resolve the issue before provisioning. Attach only the OS disk during Ubuntu installation; the database disk is attached later in AWX-004.

### AWX-001.8.4 — Select the external virtual switch

Review the switch and physical adapter inventory from AWX-001.6. In Hyper-V Manager select the host > Virtual Switch Manager, inspect the existing external switch and its bound physical adapter. Select an external switch connected to the intended local network, with an active physical link and appropriate network access. Do not select Default Switch, private or internal switches for this reference direct-LAN design. Verify the intended LAN/VLAN with the network administrator or router configuration; adapter link status alone does not establish LAN reachability. If no suitable external switch exists, stop and arrange its configuration before continuing; changing a switch may interrupt host and guest connectivity. Do not modify an existing switch merely to install AWX. The AWX controller is local and does not require OPNsense or membership in the target Kubernetes cluster.

### AWX-001.8.5 — Determine network configuration values

On a Windows machine connected to the intended LAN, open Settings > Network & internet > the active Ethernet connection, or run the read-only command `ipconfig /all`. Identify the adapter serving that LAN (on a Hyper-V host this may be the management vEthernet adapter). Record the IPv4 subnet, subnet mask/prefix, gateway and DNS servers; confirm these with the router or network administrator rather than blindly copying another machine's configuration. Example only: subnet 192.168.50.0/24, gateway 192.168.50.1, DNS 192.168.50.1, candidate guest 192.168.50.25. A /24 mask is 255.255.255.0; other networks may differ.

Inspect the router's LAN, DHCP pool, leases and reservations and the network's static address inventory. Select a usable address within the intended subnet, excluding network/broadcast addresses, gateway, existing assignments and DHCP pool unless explicitly excluded/reserved for this guest. Confirm no other device or offline VM owns the address. Ping and ARP/neighbor checks can reveal conflicts but silence is not proof of availability. If inventory is incomplete, obtain confirmation from the network administrator before using the address. Do not reuse the reference VM's address.

For a static MAC, review the Hyper-V dynamic allocation range and all existing VM adapter MACs from AWX-001.6. Select a unique locally administered unicast MAC outside managed dynamic pools, following local network policy. Example format 02:00:00:00:50:25 (12 hexadecimal digits without separators in Hyper-V); this is illustrative only. Check other hypervisors, offline VMs, router reservations and managed network inventory; local Hyper-V inventory alone is insufficient. If network policy requires a specific allocation, obtain one from the administrator. Record the selected MAC and static IP together. Do not configure the router or VM in this step. Arrange any necessary DHCP exclusion/reservation before using the address. Verify again before provisioning.

### AWX-001.8.6 — Prepare VM configuration values

Keep the following values in local working notes for use in AWX-002 and AWX-003. No signature, acceptance form or public evidence upload is needed. The reference values are recommendations for this local design; use the selection instructions above and retain the separate database disk.

| Value | Reference or acquisition |
|---|---|
| VM hostname | ubuntu-awx-02; choose unused valid hostname, use consistently |
| Generation | 2 (UEFI) |
| vCPU / startup RAM | 4 / 12 GiB static; section 8.2 |
| OS / database disk | 80 / 40 GiB VHDX; section 8.3 |
| VM directory / OS VHDX / database VHDX | Distinct absolute paths; section 8.3 |
| Automatic checkpoints | Disabled for reference design; not a backup substitute |
| External switch | Exact selected switch name; section 8.4 |
| IPv4 / prefix / gateway / DNS | Section 8.5 |
| Static MAC | Section 8.5 |
| Ubuntu media / installation account / SSH public key | Determine in AWX-002; never publish passwords or private keys |

### AWX-001.8.7 — Verify readiness and continue

Continue to AWX-002 when required host checks pass, no unresolved blocking hardware issue exists, CPU/memory/storage planning is feasible, a suitable external switch is identified, and network configuration values can be established safely. Complete and verify IP, prefix, gateway, DNS and any other seed inputs before generating the NoCloud seed; confirm MAC, final paths, capacity, target identity and collision checks before VM provisioning. If a required value is unknown, resolve it before the dependent task. If host configuration changes, repeat the relevant read-only verification. No formal customer milestone acceptance is required. Next: AWX-002 — Ubuntu ISO and NoCloud seed. Do not create or start the VM yet.


## AWX-002 — Ubuntu ISO, customized Autoinstall ISO and NoCloud seed preparation (planned)

The customer must be able to build all required media from scratch. A verified compatible customized ISO may be reused; the machine-specific seed must be newly generated. The following is the planned sequence, not executable instructions or authorization to acquire software.

| Step | Objective |
|---|---|
| AWX-002.1 | [Explain the three ISO artifacts and their relationship](#awx-0021--explain-the-three-iso-artifacts-and-their-relationship) — instructional procedure complete |
| AWX-002.2 | Download and verify original Ubuntu ISO |
| AWX-002.3 | Prepare ISO creation tools and working directories |
| AWX-002.4 | Extract and modify GRUB configuration |
| AWX-002.5 | Generate customized Ubuntu Autoinstall ISO |
| AWX-002.6 | Verify customized ISO, checksum and boot configuration |
| AWX-002.7 | Prepare machine-specific parameters |
| AWX-002.8 | Generate and validate user-data |
| AWX-002.9 | Generate and validate meta-data |
| AWX-002.10 | Generate NoCloud seed ISO |
| AWX-002.11 | Verify seed label, filenames and contents |
| AWX-002.12 | Prepare customized boot ISO and seed ISO for Hyper-V provisioning |

Release selection, exact tools, schema, boot compatibility and complete commands remain pending research and validation. Historical command patterns in AWX-001.8.0 are illustrative, not verified against current local ISO bytes.


### AWX-002.1 — Explain the three ISO artifacts and their relationship

**Purpose:** Understand the source, reusable boot media and per-VM configuration media before acquiring or creating files. **Target:** Administrator preparing installation media; no execution environment or command required for this reading step. **Prerequisite:** Complete AWX-001 host preparation.

Read [AWX-001.8.0 — Installation objective, architecture and parameter overview](#awx-00180--installation-objective-architecture-and-parameter-overview), including its three-ISO diagram, creation overview, lifecycle, NoCloud files and parameter tables. That section is the authoritative explanation; do not execute its illustrative commands.

For subsequent steps, keep the original verified Ubuntu ISO unchanged, create or verify the compatible reusable customized boot ISO, and generate a new seed ISO for the intended VM. The original is not attached during the reference installation. The customized ISO boots the installer; the seed provides machine-specific settings. Hyper-V creates the VM; Subiquity installs Ubuntu on the OS VHDX. Keep the database disk disconnected until AWX-004. Protect seed files and do not reuse another VM's seed.

**Expected outcome:** You can distinguish which media is downloaded, which is derived, which is generated per VM, and which two are attached during installation. If any distinction is unclear, revisit the linked overview. No customer acceptance form, script, download or ISO creation is required here. Continue to AWX-002.2 for source media acquisition and verification when its instructions are available.
