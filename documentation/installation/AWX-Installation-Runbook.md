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
| AWX-002 | Original Ubuntu ISO and NoCloud seed | Source provenance, IMAPI seed, schema, exact root filenames and CIDATA label |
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

#### How the two ISO images work together

Use Windows PowerShell-driven automation with two ISO images. Download and authenticate the original Ubuntu Server ISO from Canonical and retain it unchanged. Generate a new machine-specific NoCloud seed ISO on Windows using IMAPI 2.0. The original ISO is reusable; the seed is not. No customized Ubuntu ISO is required.

| Artifact | Example filename | Creation and use |
|---|---|---|
| Original Ubuntu Server ISO | ubuntu-24.04.5-live-server-amd64.iso | Authenticate upstream release manifest and verify ISO bytes; attach as boot DVD. |
| NoCloud seed ISO | seed-ubuntu-awx-02.iso | Generate exact root user-data and meta-data files; attach as configuration DVD. |

Release and filenames are illustrative until selected in the acquisition procedure. Duplicate-download suffixes do not establish identity.

```mermaid
flowchart TD
    A[Windows PowerShell] --> B[Acquire original Ubuntu ISO]
    A --> C[Collect VM configuration]
    B --> D[Authenticate and verify ISO]
    C --> E[Generate user-data]
    C --> F[Generate meta-data]
    E --> G[Windows IMAPI]
    F --> G
    G --> H[Generate CIDATA seed ISO]
    H --> I[Verify seed ISO]
    C --> J[Create Hyper-V VM]
    D --> K[Attach original Ubuntu ISO]
    I --> L[Attach NoCloud seed ISO]
    J --> K
    K --> L
    L --> M[Start virtual machine]
    M --> N[cloud-init discovers NoCloud]
    N --> O[Subiquity installs Ubuntu]
    O --> P[Boot installed Ubuntu]
    P --> Q[Verify installed OS]
    Q --> R[Ubuntu VM ready for AWX]
```

#### Required Windows capabilities

Use 64-bit Windows PowerShell 5.1, Hyper-V management cmdlets, Windows-native curl.exe, Windows IMAPI 2.0 and Git for Windows (bundled GnuPG for signature verification and OpenSSL for Linux password hash generation). No WSL, standalone MSYS2, xorriso or genisoimage is required. AWX-002.2 establishes the exact prerequisites.

#### Seed creation and media lifecycle

Generate UTF-8 configuration files with exact root filenames user-data and meta-data. Use IMAPI to create an ISO9660/Joliet image labeled CIDATA. Verify the label, effective filenames, root placement and file bytes before attachment. Protect seed files and ISO as sensitive configuration; never reuse another VM's identity or credentials.

| Activity | Original ISO | Seed ISO |
|---|---|---|
| Upstream download | Yes | No |
| Contains Ubuntu installer | Yes | No |
| Machine-specific | No | Yes |
| Attached during installation | Boot DVD | Configuration DVD |
| Required for normal installed OS | No | No |

Hyper-V creates the virtual hardware; cloud-init discovers NoCloud and Subiquity installs Ubuntu. Attach only the OS VHDX during installation. Monitor the installer and handle any confirmation required by the selected release as directed in AWX-003. Fully unattended behavior is not guaranteed. Verify installed OS boot and remove installation media as directed in AWX-003. Attach the dedicated database disk in AWX-004.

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
| SSH public key | Authorized remote login; user-data ssh.authorized-keys | Required for key-only access; verify matching private key access in AWX-002 |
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
| DHCPv4 setting | Static versus automatic IPv4; user-data dhcp4 | Configurable DHCP or static; reference static; validate in AWX-002 |

| Installation setting | Purpose and destination | Acquisition / timing |
|---|---|---|
| Autoinstall schema version | user-data autoinstall.version | Reference 1; validate against selected installer in AWX-002 |
| Storage layout and target selection | user-data storage; partition OS VHDX only | Runbook-controlled safe design; AWX-002/003 |
| SSH server installation | user-data ssh.install-server | Reference true; AWX-002 |
| SSH password authentication | user-data ssh.allow-pw | Configurable; require usable authentication method; AWX-002 |
| Packages, updates and installation source | Installer profile and package/update behavior | Runbook-controlled settings established in AWX-002 |

| Media parameter | Purpose and destination | Acquisition / timing |
|---|---|---|
| Ubuntu release | OS version and compatibility | Select and verify in AWX-002 |
| Original Ubuntu ISO filename and absolute path | Verified unmodified boot DVD | Obtain in AWX-002 |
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

AWX-001.8 collects host and network planning values using the following instructions. AWX-002 covers the two-ISO lifecycle using the planned sequence below. AWX-003 creates the VM, configures virtual hardware, attaches only the OS disk, original Ubuntu ISO and per-VM seed ISO, initiates Autoinstall and verifies the installed OS. AWX-004 attaches and prepares the dedicated database disk. No media acquisition, seed generation or VM creation occurs in AWX-001.8.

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


## AWX-002 — Original Ubuntu ISO and NoCloud seed preparation (planned)

Prepare both required media from scratch using PowerShell-driven procedures. A verified original ISO may be reused; generate a fresh machine-specific seed. The sequence below is a plan, not authorization to acquire software or provision a VM.

| Step | Objective |
|---|---|
| AWX-002.1 | [Explain the two-ISO installation architecture](#awx-0021--explain-the-two-iso-installation-architecture) |
| AWX-002.2 | Establish installation prerequisites and tools |
| AWX-002.3 | Establish installation directory structure |
| AWX-002.4 | Acquire and authenticate Ubuntu release trust artifacts |
| AWX-002.5 | Download and verify original Ubuntu ISO |
| AWX-002.6–12 | Prepare and verify machine-specific installation configuration and NoCloud seed (one customer execution; internal phases below) |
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

Read [AWX-001.8.0 — Installation objective, architecture and parameter overview](#awx-00180--installation-objective-architecture-and-parameter-overview), including the diagram, NoCloud files and parameter tables. Keep the verified original Ubuntu ISO unchanged; generate a new CIDATA seed for the intended VM. Attach both in AWX-003, with only the OS disk present. Keep the database disk disconnected until AWX-004.

**Expected outcome:** Understand the purpose, creation and attachment of each ISO, the distinction between Hyper-V virtual hardware and Ubuntu installation settings, and the need to protect machine-specific configuration. Continue to AWX-002.2 when its instructions are available. No formal customer acceptance or script is required.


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

If Git is NOT DETECTED, check whether a nonstandard or portable installation exists before deciding acquisition is required. If absent, follow AWX-002.2.3 and AWX-002.2.4 when available. If a candidate is detected, identify the intended installation and evaluate authenticity and compatibility before reuse in AWX-002.2.5; if unsuitable, follow the conditional acquisition and installation procedures. Do not upgrade solely because a newer release exists. Continue only after mandatory Windows checks pass. Full prerequisite readiness is established in AWX-002.2.6.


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

If an existing installation cannot be approved for reuse, or Git for Windows is not installed, acquire an approved distribution.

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

Do not obtain the installer from unrelated third-party download websites. The exact release, URL, expected checksum and publisher verification requirements will be established during acquisition.

##### H. Customer selection and continuation process

```mermaid
flowchart TD
    A[Review Git discovery results] --> B{Candidate available?}
    B -->|No| C[Confirm absence or discover manually]
    B -->|Yes| D[AWX-002.2.3.2 Evaluate existing Git]
    C -->|Candidate found| D
    C -->|Absent| F[AWX-002.2.3.3-5 Acquire and authenticate]
    D --> E{Eligible for reuse?}
    E -->|No| F
    E -->|Yes| R[AWX-002.2.3.6 Readiness disposition]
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
| Existing installation unsuitable | Resolve deficiencies or acquire an approved installer. |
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
| VERIFICATION FAILED | Stop and resolve the reported issue or follow authenticated acquisition instructions. |

```mermaid
flowchart TD
    A[Run readiness check] --> B{Result}
    B -->|READY| C[AWX-002.2.3.6 Readiness disposition]
    B -->|Upgrade or installation required| D[AWX-002.2.3.3-5 Acquire and authenticate]
    B -->|Verification failed| E[Resolve issue or conditional acquisition]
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

Use elevated Windows PowerShell 5.1 x64 on the intended physical Hyper-V host. Any working directory is acceptable. HTTPS access to raw.githubusercontent.com and read/write access to $env:TEMP are required. No manual download, GitHub account, separate invocation or preparation exercise. Run only if existing software was installed from a trusted source; otherwise stop and use authenticated acquisition instructions. This replaces independent installed-file auditing and vulnerability assessment for this manual prerequisite. Installer authentication remains required for new installation or upgrade.

Copy the entire block below into the console.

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
    & $ScriptPath
}
```

Retain BEGIN/END output locally. READY means minimum version and utility startup probes, SHA512 crypt output format and path conversion passed. Full Ubuntu signature verification occurs later. INSTALLATION REQUIRED means no conventional candidate found; confirm no custom installation before installing. UPGRADE REQUIRED means below minimum. VERIFICATION FAILED means stop and investigate. If retrieval, checksum, syntax or execution policy fails, stop; do not bypass controls. No installation or upgrade is performed by this script. R01 preparation evidence is historical only.


#### AWX-002.2.3.6 — Determine installation readiness and continuation

Use the R02 final determination. READY: reuse existing Git; skip AWX-002.2.3.3–.5 and conditional AWX-002.2.4. UPGRADE REQUIRED: acquire and authenticate the approved installer before upgrading. INSTALLATION REQUIRED: confirm absence of custom installations, then acquire and authenticate before installing. VERIFICATION FAILED: stop and resolve the issue. No separate execution or acceptance is required for this decision. Conditional acquisition and installation procedures remain to be completed in this runbook before customers needing those paths can proceed.

#### AWX-002.2.5 — Verify bundled software capabilities

An existing R02 READY result satisfies this prerequisite activity; do not repeat checks. After a conditional installation or upgrade, run the same R02 procedure and continue only on READY. PRE-006–011 are covered at prerequisite level: Git runtime version, GPG/GPGV/GPGCONF startup, OpenSSL startup and SHA512 crypt output format, and cygpath conversion. Actual key inspection, signature verification and GnuPG configuration operations occur during AWX-002.4; actual password generation occurs during AWX-002.7. Startup does not prove signature verification.

#### AWX-002.2.6 — Verify prerequisite readiness and continue

Reuse the successful Windows capability results from AWX-002.2.2 (PRE-001–005 and PRE-012) and Git readiness results from AWX-002.2.3.2 (PRE-006–011). If both procedures passed and Git reports READY, proceed directly to AWX-002.3 — Establish the installation directory structure. Otherwise resolve the reported issue before proceeding. No additional script, repeated tests or formal customer acceptance required. Actual ISO authentication and seed creation remain later tasks.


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

Final installation closure must integrate cleanup after successful AWX verification and explicit confirmation. Do not remove pointers during installation. Other open processes may retain inherited copies until closed; cleanup does not modify Machine scope. Retain InstallationConfiguration.json for future recovery. Final cleanup implementation remains pending.

Subsequent scripts must inspect both scopes, resolve conflicts before use, validate the JSON and its actual location, and restore missing pointers. If neither pointer is usable, request the full configuration path; if no valid configuration exists, direct the customer to AWX-002.3. A moved file is usable only if its location and contents satisfy the configuration layout; otherwise correct the configuration through the documented procedure. A pointer is not evidence of prior activity completion. These recovery requirements govern subsequent scripts, not yet delivered.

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
    $Commit = '35a073a82873439a436cddf1886bde230e8fb737'
    $ExpectedSHA256 = '52A8093EFF372DC2E35F669DDA18B7C7EE0E230744C157DAAE6989196D29FD82'
    $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-002.4-R01.ps1'
    $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/$RelativePath"
    # Download exact bytes to a unique temporary file.
    $ScriptPath = Join-Path $env:TEMP ('AWX-002.4-R01-' + [guid]::NewGuid().ToString() + '.ps1')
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

TRUST-V01 configuration, V02 directories, V03 tools, V04 keyring, V05 manifest, V06 signature, V07 approved key, V08 authentication, V09 signing identity, V10 exact ISO checksum, V11 evidence, V12 temporary cleanup: all PASS. Three trust files in Ubuntu/24.04.5/Trust and UbuntuTrustVerification.json in Ubuntu/24.04.5/Verification. Environment pointers reported and retained. Final marker: `=== END AWX-002.4 R01 | PASS ===`. Retain console output locally. AWX-002.5 must revalidate actual trust artifacts, not merely trust JSON. No VM or ISO creation. Windows runtime accepted for the demonstrated normal path; recovery and negative-path tests remain pending.


### AWX-002.5 — Download and verify the original Ubuntu ISO

Run on the physical Hyper-V host in elevated Windows PowerShell 5.1 x64 under the same account. Complete AWX-002.2–4 first. Use a private administrator-controlled NTFS workspace. No normal configuration inputs; missing/conflicting pointers or missing configuration file prompt for full path (Q cancels); invalid contents stop, see AWX-002.3. Multiple Git candidates require intended GitExecutablePath; see AWX-002.2.3.2. Review source, destination and authorization for replacement of invalid ISO/partial files. Do not run simultaneous installation activities. The ISO-specific exclusive lock protects cooperating ISO acquisitions, not other activities.

The script independently authenticates snapshots of the existing trust artifacts, compares the evidence, and verifies permanent trust hashes again before completion. It reuses a valid final ISO, promotes a valid partial, or attempts resume then fresh acquisition. At least 20 GiB free for download; valid existing images/partials can be reused without that reserve. A corrupt final is preserved until a verified replacement is available. Failed fresh downloads or checksum mismatches retain the partial for later recovery. A fresh download can take several minutes or longer; native curl output is captured, not streamed. Timeout two hours per attempt, 10 GiB download ceiling. No ISO modification, VM creation or trust artifact replacement. Old ISO evidence removed before acquisition/reverification; do not proceed on failure even if older evidence exists.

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
    $Commit = 'c7539dc963dff4d00c0847a33a65d484259ba541'
    $ExpectedSHA256 = '1B5D4EB343840F65B25AB5224D753DE29CEBC0C2D20F1EB3D31797A39369208E'
    $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-002.5-R01.ps1'
    $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/$RelativePath"
    # Download exact bytes to a unique temporary file.
    $ScriptPath = Join-Path $env:TEMP ('AWX-002.5-R01-' + [guid]::NewGuid().ToString() + '.ps1')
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

ISO-V01 configuration, V02 directories/tools, V03 trust artifacts, V04 approved key, V05 signature, V06 signing identity, V07 checksum extraction, V08 trust evidence, V09 storage, V10 existing state, V11 acquisition/reuse, V12 prepromotion hash, V13 permanent hash, V14 evidence, V15 cleanup: all PASS. Permanent ubuntu-24.04.5-live-server-amd64.iso in Ubuntu/24.04.5/Original; UbuntuISOVerification.json in Ubuntu/24.04.5/Verification. No partial or temporary trust snapshot on success. Final marker: `=== END AWX-002.5 R01 | PASS ===`. Retain console output locally. Windows syntax/runtime validated on the demonstrated fresh-download path. Resume, reuse, replacement and negative-path tests remain pending. Continue to the consolidated AWX-002.6–12 procedure when its instructions are available. Do not create or start the VM yet.


### AWX-002.6–12 — Prepare and verify machine-specific installation configuration and NoCloud seed

One PowerShell procedure will collect and validate machine-specific settings, securely generate the Linux account password hash, generate and validate user-data and meta-data, create and verify the CIDATA seed ISO using Windows IMAPI, and verify installation readiness. The original authenticated Ubuntu ISO remains unchanged. The seven internal phases are not separate customer execution steps. Execution instructions are not yet available. Do not create or start a VM at this stage.


The consolidated procedure will reuse the existing installation configuration and Seed directory, discover host information, request remaining required installation inputs, securely generate the password hash and NoCloud files, create and verify the seed ISO, and report readiness. Use documented defaults for virtual hardware policies. One execution block will be supplied after development and verification; no VM creation occurs here.


## AWX-002.6–12 R01 — Development test procedure

Run in elevated Windows PowerShell 5.1 x64 on the Hyper-V host. Requires accepted AWX-002.1–5, Git for Windows 2.56.1.2 or later in Program Files, and the existing configuration pointer. Confirm VM resources, disk paths, external switch, MAC/IP availability, Linux identity, regional settings and SSH method. Key mode currently requires an Ed25519 .pub file; password requires 12–128 printable ASCII characters. Confirm local file replacement when prompted. The script generates protected seed files and VMConfiguration.json, verifies mounted ISO contents and writes REVIEW_REQUIRED evidence. No VM or VHDX creation. Do not proceed to AWX-003 until installer compatibility and test results are reviewed. Share only sanitized BEGIN/END and phase results, never user-data or credentials. On failure stop and report the failing phase; rerun only after correction.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/22de98f4708e4b26c6a32ddf705619ab8dfc9618/documentation/installation/installation-runbook-scripts/AWX-002.6-12-R01.ps1'
$expected = '427C98DC62E8B9060F4C3AB14EAF52C6D2EDA75E87EE7CFBDB8EF06676BE0661'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'AWX-002.6-12-R01.ps1'
try {
    Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
    $tokens = $null; $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
    if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
    Write-Host 'Script integrity and syntax: PASS'
    & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```


### AWX-002.6–12 R02 — Current development retest

Supersedes R01 execution pin. R01 reached AWX-002.6 PASS, then AWX-002.7 FAIL; exact cause not established. R02 removes minimum password length and retries empty, mismatched and unsupported password input, numeric/choice input, IPv4 syntax, DNS syntax, switch, identity and regional syntax. Cross-field, path, MAC and SSH key errors may still terminate; full retry coverage remains open. Password transport remains printable ASCII, maximum 256 characters. Network defaults are discovered where available. No VM creation. Runtime and installer schema verification pending; expected final status REVIEW_REQUIRED.

Script commit: `edb91a314145fba61c7f74d53369dfc9db230b5b`; SHA256: `22DCAD387A686F40371B4518E0585CEAAC8133DA47635FAA485C876343F1163C`.

Use elevated Windows PowerShell 5.1 x64. Execute only this block:

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/edb91a314145fba61c7f74d53369dfc9db230b5b/documentation/installation/installation-runbook-scripts/AWX-002.6-12-R02.ps1'
$expected = '22DCAD387A686F40371B4518E0585CEAAC8133DA47635FAA485C876343F1163C'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'AWX-002.6-12-R02.ps1'
try {
    Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
    $tokens = $null; $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
    if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
    Write-Host 'Script integrity and syntax: PASS'
    & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```
Return sanitized phase results only; never share password, hash or seed contents.


### AWX-002.6–12 R02 — observed execution, 2026-12-09

Customer-provided console evidence: AWX-002.6 through AWX-002.11 PASS; AWX-002.12 REVIEW_REQUIRED (installer schema pending). Invalid processor input rejected and reprompted successfully; selected interface and gateway/DNS defaults displayed; lowercase confirmation accepted; password hashing and recomputation succeeded; user-data structural round-trip, meta-data, IMAPI seed creation and mounted label/root names/bytes checks passed. R01 failures retained: empty IPv4 terminated; later password phase failed with exact cause unconfirmed. No credentials, network identifiers or raw configuration published. Local artifacts not independently inspected. Full retry coverage, negative tests, reuse/replacement, independent host and actual installer validation remain open. User accepted proceeding to AWX-002.12 schema validation. No VM creation authorized; AWX-003 blocked pending readiness.


### AWX-002.12 — R02 observed result and schema research

R02 observed AWX-002.6–11 PASS, AWX-002.12 REVIEW_REQUIRED. Canonical documents a JSON schema and a Linux pre-validator (https://canonical-subiquity.readthedocs-hosted.com/en/latest/howto/autoinstall-validation.html). Identify the Subiquity revision embedded in the authenticated original ISO before selecting a matching schema. Do not use latest main as release-specific evidence. Use existing Windows tools for read-only media discovery; no new dependencies or VM creation authorized. Validate actual local user-data without publishing credential-bearing content; schema success is not runtime installation success. Full input retry and reuse tests remain open. AWX-003 remains blocked.


## Current execution procedure — R03 preparation and AWX-003 R01 (2026-12-09)

Supersedes prior R02 execution and schema gate. Run on elevated Windows PowerShell 5.1 on Hyper-V host. Complete AWX-002.1–5 first. Review existing configuration defaults, verify unused IP/MAC and DHCP exclusions, supply Linux password interactively. No formal customer acceptance document required. R03 checks pre-installation readiness only; actual installer acceptance is tested in AWX-003. Existing R02 partial retry coverage remains; R03 not runtime tested.

### Step 1 — Prepare configuration and seed

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/31e38b1a12924eb0ff7d5f0a33c305ccb8f11b1e/documentation/installation/installation-runbook-scripts/AWX-002.6-12-R03.ps1'
$expected = '206152A846E979C961AA9AF110726623020BA993406B420D5B9119482B01CD1E'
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
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```

Require END READY_FOR_INSTALLATION. Do not proceed on error. Do not share seed contents or passwords.

### Step 2 — Create and start Ubuntu VM

Confirm destination paths are unused, parent directories exist, LAN identity and resources are available. Only OS disk is created; database disk deferred. First confirmation authorizes creation, second authorizes boot. If partial failure occurs, stop and inspect; no automatic deletion or overwrite.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/27bc971f8fb3e61ff9b1d0a2677db2aab0e5fe5d/documentation/installation/installation-runbook-scripts/AWX-003-R01.ps1'
$expected = 'C6911B2137ACE747AA4261D2607FE1A2EA1BB964047EDD87FB2AFCDBEF16683A'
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
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```

### Step 3 — Observe and verify installation

Open Hyper-V Manager / VMConnect for the new VM. Observe installer, respond to any destructive-install confirmation only after verifying target is the new empty OS disk. Record whether interaction was required; do not claim unattended installation if it was. At successful completion use installer reboot/poweroff prompt. With VM off, remove both DVD media in Hyper-V settings and put OS disk/Ubuntu boot entry first; verify no database disk and automatic checkpoints disabled. Boot and log in using configured account. Run `hostnamectl`, `cat /etc/os-release`, `ip -4 addr`, `ip route`, `resolvectl status`, `lsblk`, `systemctl is-active ssh`, `cloud-init status --long`. Verify configured hostname, Ubuntu release, IP/prefix, default route, DNS, single OS disk and SSH service. From Windows test `ssh username@guest-ip` using selected authentication; verify host key through console. Do not share credentials or raw installer logs. Report sanitized results and whether installation required interaction. AWX-003 remains unaccepted until actual runtime verification. Post-install automation not yet delivered.


## CURRENT procedure — corrected password transport and failed installation restart

Supersedes R03 and AWX-003 R01; do not execute those revisions. R03 preparation passed and installed Ubuntu reached expected console hostname, but login failed. Windows CRLF and LF hashes differed with public DiagnosticTest123! and AWXTestSalt; independently reproduced with Linux OpenSSL. Both R04 customer password operations explicitly use LF and a public known-answer test gates hashing. Actual authentication remains pending. No actual password or private host identifiers published.

### Restart only after a failed disposable VM installation

Skip reset for a fresh installation. For failed test VM, use Hyper-V Manager Shut Down (not Save); if unavailable, use Turn Off only after confirming installer has finished and no writes are in progress. Reset verifies recorded VM ID, configuration digest, sole OS disk, off state, no checkpoints and no other VM sharing disk. Type RESET followed by configured VM name only after reviewing paths. VM registration is removed; OS disk and remaining configuration directory archived beside originals, readiness record archived. Retain archive privately; it contains credentials and installed data. Stop on partial failure; do not rerun blindly. No database disk deletion. No automatic archive deletion.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/a548d158ddc2959b571aaa67c144f62265c6894b/documentation/installation/installation-runbook-scripts/AWX-003-Reset-R01.ps1'
$expected = '970B55C9AD5E984F0BE0C768A850FB8B6CDC41CF53297E0C0DAE08CA72CDA413'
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
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```

Require RESET PASS before continuing.

### Prepare corrected installation artifacts (AWX-002.6–12 R04)

Use existing configuration defaults and confirm network uniqueness. Reenter password. Require PWD-V05 PASS and END READY_FOR_INSTALLATION.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/4538c0a374ba3151fe39aeb5fd1cda76c355adf1/documentation/installation/installation-runbook-scripts/AWX-002.6-12-R04.ps1'
$expected = 'E08E6D194AC296539FD09B42ED2CDB65D4C8927166FF913A053492052023F534'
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
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```

### Create VM (AWX-003 R02)

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/fc11011efd1f7df33ef9c352bad221074553aa98/documentation/installation/installation-runbook-scripts/AWX-003-R02.ps1'
$expected = '371BEBC919F587173EEFE69BADAB2AB7D781CB2F5F43B8BD8F83A835134B628D'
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
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```

Require INSTALLATION_STARTED. In VMConnect expect `Continue with autoinstall? (yes|no)` because kernel autoinstall authorization is not supplied. Verify new empty OS disk only, enter yes. Installation is automated with manual authorization, not unattended. Follow preceding post-install checks, including removing both ISO media, booting installed OS and verifying console and SSH login. Stop if authentication fails. Candidates require runtime testing; full interactive retry coverage remains incomplete.


### Superseding reset procedure — permanent removal

User elected permanent removal of failed disposable VM and OS disk, not archiving. Reset R02 bbb85349fe19b483a2e1a0d4a9eb46f3a6022d62, SHA256 13F71EFF546A2C723A7ED4323B9C4AEC09607CD0AF0AFC5872AA4EBD509E311E, supersedes Reset R01 only. Shut down VM first; verify displayed disk path; type DELETE followed by configured VM name. Preserves installation configuration and verification records; removes VM registration, verified OS disk and empty VM directory only. Stop on partial failure or nonempty directory; do not rerun blindly. R04 preparation and AWX-003 R02 unchanged. Runtime testing pending.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/bbb85349fe19b483a2e1a0d4a9eb46f3a6022d62/documentation/installation/installation-runbook-scripts/AWX-003-Reset-R02.ps1'
$expected = '13F71EFF546A2C723A7ED4323B9C4AEC09607CD0AF0AFC5872AA4EBD509E311E'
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
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```


### Reset R03 — resume after empty directory failure

Reset R02 removed VM registration and OS disk; read-only diagnostic confirmed database disk absent and only two nested empty directories remained. R03 supports resuming when both VM and OS disk are absent; refuses an orphan OS disk, files and reparse points. Removes empty directories bottom-up, preserves configuration and invalidates readiness. Requires DELETE followed by VM name. Supersedes Reset R02. Runtime verification pending. Commit 29dda396d557019b656c03181d6795444d29c73e; SHA256 FE5ED806BB16A9FC44ADECE7733822050E7021E6FE8A7F101C6F200943B59620.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/29dda396d557019b656c03181d6795444d29c73e/documentation/installation/installation-runbook-scripts/AWX-003-Reset-R03.ps1'
$expected = 'FE5ED806BB16A9FC44ADECE7733822050E7021E6FE8A7F101C6F200943B59620'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'AWX-003-Reset-R03.ps1'
try {
 Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
 $tokens=$null; $errors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
 if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
 Write-Host 'Script integrity and syntax: PASS'
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```
Require RESET PASS before R04 preparation.
