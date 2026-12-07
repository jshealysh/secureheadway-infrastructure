# Secure Headway — AWX Installation Runbook

**Target:** ubuntu-awx-02 (new Hyper-V VM)  
**Status:** RESTRUCTURED DRAFT — EXECUTION BLOCKED. No complete authoritative script sequence has yet been accepted. Do not execute this document until the relevant procedure is approved.

## 1. Installation controls

Protect ubuntu-awx-01 and the existing Kubernetes cluster. AWX remains local, outside the target cluster; no OPNsense involvement. No cloning, Ansible provisioning or AWS-hosted AWX. Obtain explicit approval for each execution, destructive action and restart. Each procedure must contain a stable ID/revision, target/account, prerequisites, purpose, expected outcome, complete commented script or manual instructions, BEGIN/END markers, independent PASS/FAIL gates, stop conditions and acceptance criteria. Stop dependent work on failure. Record actual sanitized evidence separately; never publish secrets. Only one approved current revision per step. Pending validation is not verified. Corrected scripts must explain relevant correction rationale in comments and reference history; never edit historical executed bytes.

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

All rows BLOCKED pending complete current procedures and approval. This is a preparation index, not an executable sequence.

| ID | Required procedure | Independent gate |
|---|---|---|
| AWX-001 | Host planning and preflight | Capacity, unique identity, switch, disk paths |
| AWX-002 | Ubuntu ISO and NoCloud seed | Provenance, schema, exact root filenames and cidata label |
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

Complete corrected executable procedures must be promoted here after research and review; none is designated by this restructuring alone. Do not use historical scripts as installation instructions. Record actual rebuild results in [clean-rebuild verification](../../verification/AWX-Clean-Rebuild-Verification.md). Track requirements in [validation register](../../verification/Clean-Rebuild-Validation-Register.md). Operational recovery procedures belong in [recovery runbook](../operations/AWX-Recovery-Runbook.md).


## Approved incremental from-scratch AWX implementation — 2026-12-06

User approved the customer-facing manual build of ubuntu-awx-02 from the beginning, with ubuntu-awx-01 protected as a research reference only. This supersedes the earlier sequencing gate requiring full migration before K3s research: research, prepare, approve, publish, independently retrieve, execute and verify each logical step in order. K3s research remains deferred until its step and separate authorization. No infrastructure execution is authorized by this documentation update. Existing requirements and findings remain open; Ansible and reproducible infrastructure automation remain deferred.

### Approved DOC-SEP extensions

| ID | Requirement |
|---|---|
| DOC-SEP-011 | Published installation runbook is authoritative for installation scripts. |
| DOC-SEP-012 | Retrieve scripts from approved immutable GitHub revision before execution. |
| DOC-SEP-013 | Record commit, script revision and SHA-256 of exact extracted bytes. |
| DOC-SEP-014 | Publish and independently verify corrections before execution. |
| DOC-SEP-015 | No modification outside controlled approval process. |
| DOC-SEP-016 | Clean rebuild demonstrates use of published runbook. |
| DOC-SEP-017 | Write for customer comprehension and maintainability. |
| DOC-SEP-018 | Prefer over-documentation. |
| DOC-SEP-019 | Explain purpose and rationale of every logical code section. |
| DOC-SEP-020 | Explain significant commands, parameters, variables and conditions. |
| DOC-SEP-021 | Document safety guards and failure handling. |
| DOC-SEP-022 | Identify customer-specific configuration. |
| DOC-SEP-023 | Explain relevant correction rationale in current comments. |
| DOC-SEP-024 | Documentation completeness is an acceptance gate. |
| DOC-SEP-025 | No dependency on chat history. |
| DOC-SEP-026 | Distinguish environment-specific and general guidance. |
| DOC-SEP-027 | Start from a suitable unconfigured Windows host. |
| DOC-SEP-028 | Document installation or verification of every prerequisite. |
| DOC-SEP-029 | No dependency on reference AWX VM. |
| DOC-SEP-030 | Explain selection of environment-specific values. |
| DOC-SEP-031 | Verify existing infrastructure before changes. |
| DOC-SEP-032 | No undocumented manual configuration. |
| DOC-SEP-033 | Explain how and why each activity is performed. |

### Execution order

1. AWX-001: infrastructure planning, Windows prerequisites, host health, Hyper-V installation or verification.
2. Hyper-V networking and storage configuration; approve unique VM identity and resource allocation.
3. Ubuntu media verification and NoCloud preparation; create VM with OS disk only; install and verify Ubuntu before attaching database disk.
4. Dedicated PostgreSQL disk, Ubuntu prerequisites, K3s provenance and installation, persistent storage, operator, AWX, administrative access, operational and recovery verification, final acceptance.

Each step requires explicit target, prerequisites, detailed comments, complete script, expected results, independent verification, approval before execution and sanitized evidence. Fresh-host installation branches not exercised on the existing host remain explicitly untested. First activity: AWX-001 planning and read-only host health research; no script execution yet. New IP, MAC, paths and capacity remain unapproved. Historical migration and cross-reference audit continue incrementally; no findings closed.

## Approved customer/internal separation — DOC-SEP-034–040 (2026-12-06)

- DOC-SEP-034: Internal research may inspect an existing reference VM.
- DOC-SEP-035: Customer installation must never depend on an existing AWX VM.
- DOC-SEP-036: Distinguish internal research from customer installation and verification scripts.
- DOC-SEP-037: Translate research into complete independently executable customer procedures.
- DOC-SEP-038: Customer verification operates on the customer's environment at the appropriate installation stage.
- DOC-SEP-039: Do not publish private implementation issues or diagnostic evidence in customer-facing documentation.
- DOC-SEP-040: Final acceptance requires a complete installation using only published customer procedures and documented prerequisites.

Customer hardware guide: documentation/installation/AWX-Hardware-Verification.md (commit 3b9dfeeb17d1f9456442ca78d354f89ff6848625). Public research navigation stub: documentation/research/AWX-Implementation-Research.md (commit 7be74f7098e7d79262c1a4fd66daaa22d9b95eba). Internal reference research and private evidence must remain outside the public repository. Existing historical documents and Git history require separate private archival and disclosure review; no history rewrite authorized or performed. No infrastructure changes, acceptance closure or execution authorization implied. Customer hardware scripts are adapted candidates, not exact executed bytes.

For required hardware inventory follow AWX-001.3 below; reuse for AWX-001.1 planning. See [AWX-Hardware-Verification.md](AWX-Hardware-Verification.md) for supplementary guidance only. The optional diagnostic procedure is not a mandatory installation step. No reference VM or internal research is required.

## AWX-001.2 R04 — Windows operating system prerequisites

Status: published candidate; separate preparation and execution authorization required. Read-only OS checks for Windows 11 Pro/Enterprise x64. Review hardware planning and current Microsoft servicing lifecycle and Windows Update manually. Disabled Hyper-V is a valid fresh-host path; pending restart blocks progression. No update, restart or feature enablement. Verify OS-V01–11 below. Official references: https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information and https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements.

### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Explicitly approved | Literal Boolean $false for preparation; $true only after separate execution approval. Not a machine property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. Only edit the customer configuration values. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.2 R04](https://github.com/jshealysh/secureheadway-infrastructure/blob/9a370e36aa160045bba3eb9fc23959a22aa34540/documentation/installation/installation-runbook-scripts/AWX-001.2-R04.ps1) | `9a370e36aa160045bba3eb9fc23959a22aa34540` | `1BBBB58F7010CAFE3C12FBC5AAB6DB2B6CC5DF1025F0BE015C13B839C163949B` |
| [AWX-001.2.1 R03](https://github.com/jshealysh/secureheadway-infrastructure/blob/65e42b0362e280492b8a08fa03e216cb11a4b96b/documentation/installation/installation-runbook-scripts/AWX-001.2.1-R03.ps1) | `65e42b0362e280492b8a08fa03e216cb11a4b96b` | `7108EE058A0C0813E1D52A4273A35300361F395784671D5F76DFD0BDF231F7FA` |

Historical source: [R03 procedure](https://github.com/jshealysh/secureheadway-infrastructure/blob/14b5da4b2e4bf604f574d4cb44fde9eaeea64ecc/documentation/installation/AWX-Installation-Runbook.md); R01 acceptance preserved below. Do not execute historical revisions. Exact downloaded bytes are verified; do not re-save.

### AWX-001.2.2 R02 — Customer caller

Review both associated files. Run this complete block only after preparation authorization, with false. After review and separate execution approval, change only the Boolean to true and rerun. No interactive prompts.

```powershell
& {
    # AWX-001.2.2 R02 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.2.2 R02 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Customer configuration: Boolean false prepares only; true requires approval.
        $ExecutionApproved = $false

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
        Write-Host "=== END AWX-001.2.2 R02 | Windows host | $status ==="
    }
}
```

### Expected results and verification

Preparation: caller and invocation BEGIN/END PREPARATION PASS, both digests and syntax checks PASS, executable execution NOT PERFORMED, no AWX-001.2 R04 child BEGIN. Execution: repeat checks; child BEGIN/END PASS, caller and invocation EXECUTION PASS. Review actual child outputs; outer markers alone do not establish acceptance. Stop on any failure, unexpected result or unresolved readiness concern. Keep actual outputs, discovered name, approved inputs, mode, all three revisions and both immutable sources/digests private. No automatic remediation or execution policy bypass. Runtime, fresh-host and negative paths remain pending.

## AWX-001.2 R01 — Acceptance disposition (2026-12-06)

Existing-host path formally accepted by administrator. Approved script source commit: 12c79ea2cc4b980e05d824bfbd5b9b8429242712. Extracted fenced body SHA-256 (UTF-8 without BOM, LF, no final newline): 5AF58946EBA9433DC3D9BBCF47C7CD3B101D5ADFF209D951C24D9D2AFFDE35ED. Independent source extraction and checksum comparison passed; administrator confirmed pre-execution verification. Existing-host automated checks passed. Fresh-host and negative paths remain untested. No claim of full clean-rebuild acceptance or operational Hyper-V validation. Private host outputs and maintenance details excluded.

Customer acceptance criteria:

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

Status: published candidate; separate preparation and execution authorization required. Read-only processor, memory, disk, display, event and Hyper-V inventory. Reuse for AWX-001.1 planning; repeat after material maintenance. Collection PASS is not health certification. Disabled Hyper-V is valid. No stress test, driver changes, restart or VM changes.

### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Explicitly approved | Literal Boolean $false for preparation; $true only after separate execution approval. Not a machine property. |
| EventLookbackDays | Customer-configured | Integer 1 through 30 days; default 7. Select based on required event review interval, not a discovered property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. The interval determines how far back the System event log is queried; use an unquoted integer. Log retention may limit available records. Only edit the customer configuration values. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.3.4 R03](https://github.com/jshealysh/secureheadway-infrastructure/blob/a1d4b4ca258893484b322f3960cee02b15fc15f9/documentation/installation/installation-runbook-scripts/AWX-001.3.4-R03.ps1) | `a1d4b4ca258893484b322f3960cee02b15fc15f9` | `54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3` |
| [AWX-001.3.3 R03](https://github.com/jshealysh/secureheadway-infrastructure/blob/9a5609273b6c8ef86608dde30134a88645129e50/documentation/installation/installation-runbook-scripts/AWX-001.3.3-R03.ps1) | `9a5609273b6c8ef86608dde30134a88645129e50` | `4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D` |

Historical source: [R02 procedures](https://github.com/jshealysh/secureheadway-infrastructure/blob/14b5da4b2e4bf604f574d4cb44fde9eaeea64ecc/documentation/installation/AWX-Installation-Runbook.md). Do not execute historical revisions. Exact downloaded bytes are verified; do not re-save.

### AWX-001.3.5 R04 — Customer caller

Review both associated files. Run this complete block only after preparation authorization, with false. After review and separate execution approval, change only the Boolean to true and rerun. No interactive prompts.

```powershell
& {
    # AWX-001.3.5 R04 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.5 R04 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Customer configuration: Boolean false prepares only; true requires approval.
        $ExecutionApproved = $false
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
        $SourceCommit = '9a5609273b6c8ef86608dde30134a88645129e50'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.3.3-R03.ps1'
        $ExpectedSHA256 = '4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.3.3-R03-' + [guid]::NewGuid().ToString() + '.ps1'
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
        Write-Host "=== END AWX-001.3.5 R04 | Windows host | $status ==="
    }
}
```

### Expected results and verification

Preparation: caller and invocation BEGIN/END PREPARATION PASS, both digests and syntax checks PASS, executable execution NOT PERFORMED, no AWX-001.3.4 R03 child BEGIN. Execution: repeat checks; child BEGIN/END PASS, caller and invocation EXECUTION PASS. Review actual child outputs; outer markers alone do not establish acceptance. Stop on any failure, unexpected result or unresolved readiness concern. Keep actual outputs, discovered name, approved inputs, mode, all three revisions and both immutable sources/digests private. No automatic remediation or execution policy bypass. Runtime, fresh-host and negative paths remain pending.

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

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Current standalone scripts remain pending runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.

## Approved manual installation script architecture — DOC-SEP-042–058 (2026-12-06)

| ID | Requirement |
|---|---|
| DOC-SEP-042 | Applies exclusively to customer-facing installation documents for manual creation of ubuntu-awx-02. |
| DOC-SEP-043 | Customer-facing installation documents requiring executable scripts have associated script subdirectories. |
| DOC-SEP-044 | Maintain complete executable scripts as individual source files. |
| DOC-SEP-045 | Markdown contains complete, extensively commented invocation scripts. |
| DOC-SEP-046 | Clearly identify environment-specific parameters in invocation scripts. |
| DOC-SEP-047 | Executable scripts receive and validate parameters without source modification. |
| DOC-SEP-048 | Retrieve executable files from approved immutable GitHub revisions and verify published SHA-256 digests. |
| DOC-SEP-049 | Apply DOC-SEP-041 identifier, revision, filename, marker and evidence consistency. |
| DOC-SEP-050 | Retain explicit execution approval and independent verification. |
| DOC-SEP-051 | Extensively document executable and invocation scripts. |
| DOC-SEP-052 | Preserve historical and superseded revisions. |
| DOC-SEP-053 | Keep customer-specific parameters and execution evidence private where appropriate. |
| DOC-SEP-054 | Design Ansible architecture, configuration and execution standards separately in the Ansible phase. |
| DOC-SEP-055 | Exclude internal discovery, research, diagnostic and environment-specific investigation scripts from this architecture. |
| DOC-SEP-056 | Translate applicable internal findings into independent reusable customer installation procedures. |
| DOC-SEP-057 | Customer installation must not depend on internal discovery scripts, research documents or existing reference infrastructure. |
| DOC-SEP-058 | Internal discovery retains existing safety, documentation, approval and verification requirements. |

For this restricted scope, DOC-SEP-042–058 supersede the embedded executable requirement in DOC-SEP-002/011–013 and subsequent relocation decisions: Markdown is authoritative for procedure and invocation; the linked standalone file is authoritative for executable bytes. Record immutable script commit/path, revision, SHA-256 of unchanged downloaded bytes, approved parameter values separately in private evidence, invocation revision and actual results. Validate parameters, syntax and checksum before explicit execution approval; recheck checksum immediately before invocation. No source substitution or customer-specific executable hash required. Preserve historical accepted evidence without attributing it to new revisions. No centralized configuration or common execution framework required. Directories: documentation/installation/installation-runbook-scripts and documentation/installation/hardware-verification-scripts. Internal research remains private and unchanged; customer-facing optional hardware diagnostics are in scope, internal environment-specific diagnostics are not. No Ansible implementation, infrastructure execution or requirement closure authorized. Incremental migration: AWX-001.2, AWX-001.3, optional customer hardware diagnostic; review and validate each migrated procedure separately. Until migrated and validated, existing embedded procedures are historical or pending as previously designated, not authorized by this change.

## Approved non-interactive installation architecture — DOC-SEP-059–068 (2026-12-07)

| ID | Requirement |
|---|---|
| DOC-SEP-059 | Customer-facing installation scripts support non-interactive execution. |
| DOC-SEP-060 | Customer invocation supplies all required environment-specific values. |
| DOC-SEP-061 | Parameterized invocation scripts are individual files in the associated script directory. |
| DOC-SEP-062 | Installation documents explain how to obtain every required parameter. |
| DOC-SEP-063 | Identify target, execution environment, exact commands, expected output and interpretation. |
| DOC-SEP-064 | Missing or invalid required values terminate without interactive prompting. |
| DOC-SEP-065 | Explicit execution authorization parameter defaults to no execution. |
| DOC-SEP-066 | Verify immutable source and SHA-256 of both invocation and executable files. |
| DOC-SEP-067 | Distinguish observed, customer-selected and approved values. |
| DOC-SEP-068 | Apply exclusively to customer-facing manual ubuntu-awx-02 installation documents. |

This extends DOC-SEP-042–058: Markdown contains the complete customer caller, which verifies the standalone parameterized invocation before calling it; that invocation verifies the standalone executable before calling it. Both files remain unchanged. No Read-Host or mandatory parameter prompts. Preparation and execution are distinct; preparation may download and parse files and run the verified preparation-only invocation but must not run the installation executable. Explicit external authorization is required before setting the Boolean execution flag true; a flag is not authentication or independent approval evidence. Record both immutable commits/paths, digests, revisions, approved inputs, mode and actual results privately. Revalidate on each run. No common framework, internal discovery migration or Ansible implementation. Existing procedures pending migration remain blocked as previously designated.

## Approved automatic parameter discovery — DOC-SEP-069–074 (2026-12-07)

| ID | Requirement |
|---|---|
| DOC-SEP-069 | Automatically discover values whenever technically feasible, reliable and safe. |
| DOC-SEP-070 | Avoid manual entry of safely discoverable values. |
| DOC-SEP-071 | Document acquisition, interpretation and validation of discovered values. |
| DOC-SEP-072 | Distinguish automatically discovered, customer-configured and explicitly approved values. |
| DOC-SEP-073 | Retain independent target verification for destructive and configuration-changing operations. |
| DOC-SEP-074 | Limit to customer-facing manual AWX installation procedures. |

For read-only local inventory, observed NetBIOS name is a consistency check, not independent target proof; administrator confirms physical host before preparation and execution. No manually entered host IP or name. Customer-selected lookback defaults to seven days; explicit Boolean approval defaults false. DOC-SEP-059–068 integrity and approval gates remain. No internal discovery or Ansible changes. Historical revisions are not executable instructions. Run only the current caller blocks in the coordinated sequence AWX-001.2, AWX-001.3, AWX-001.1.1 (optional in ordinary installations, included in validation), with separate preparation and execution approvals and review between steps. No blanket execution authorization.

## 2026-12-07 — AWX-001.2 preparation-mode acceptance

Administrator formally accepted PREP-V01–15 (15 PASS, 0 FAIL), including independent physical host confirmation. Existing Windows host preparation evidence: AWX-001.2.2 R02 caller and AWX-001.2.1 R03 invocation both PREPARATION PASS; automatic NetBIOS discovery and propagation verified; Boolean approval false; immutable invocation commit 65e42b0362e280492b8a08fa03e216cb11a4b96b SHA-256 7108EE058A0C0813E1D52A4273A35300361F395784671D5F76DFD0BDF231F7FA and executable commit 9a370e36aa160045bba3eb9fc23959a22aa34540 SHA-256 1BBBB58F7010CAFE3C12FBC5AAB6DB2B6CC5DF1025F0BE015C13B839C163949B matched actual reported hashes. Both PowerShell syntax checks passed. Executable execution NOT PERFORMED; no executable BEGIN marker or unexpected error reported. PREP-V01–15 respectively cover physical identity, shell/elevation, discovery, false approval, invocation source/hash/syntax, propagation, executable source/hash/syntax, non-execution, invocation and caller preparation status, and absence of unexpected errors/prompts in reported evidence. Private host details and local paths excluded. Administrator separately authorized AWX-001.2 execution mode only; rerun current caller with Boolean true after reviewing publication. Runtime inventory, fresh-host and negative-path validation remain pending; no original rebuild requirement closure. No infrastructure changes or subsequent step authorization.

## 2026-12-07 — AWX-001.2 R04 existing-host execution acceptance

Administrator formally accepted OS-V01–11 for the existing-host path, retaining prior servicing acceptance for OS-V06 and OS-V10; current patch currency and lifecycle were not independently re-established by this execution. PREP-V01–15 previously accepted. Actual reported execution: AWX-001.2.2 R02 and AWX-001.2.1 R03 EXECUTION PASS; AWX-001.2 R04 PASS. Both immutable source references and reported SHA-256 values matched the published baselines; both syntax checks and pre-execution integrity passed. Automatic local name discovery, parameter propagation and Boolean true execution path verified. OS family, edition, architecture, elevation, shell, feature state and common restart indicators passed. Manual servicing and identity review remains required for customers. No unexpected errors reported. Private host identity, build, paths, maintenance and hardware details excluded. Fresh-host and negative-path tests remain pending; no operational Hyper-V readiness or original clean-rebuild requirement closure implied. Administrator authorized AWX-001.3 preparation only, using caller AWX-001.3.5 R03, invocation AWX-001.3.3 R03 and executable AWX-001.3.4 R03, Boolean false and default seven-day lookback. Inventory execution not authorized.

## 2026-12-07 — AWX-001.3 R03 preparation acceptance and R04 caller correction

Administrator formally accepted PREP-V01–17 (17 PASS, 0 FAIL) for caller AWX-001.3.5 R03, invocation AWX-001.3.3 R03 and executable AWX-001.3.4 R03. Prior independent physical host confirmation retained; automatic name discovery, Boolean false and seven-day integer lookback propagated successfully. Immutable invocation commit 9a5609273b6c8ef86608dde30134a88645129e50 SHA-256 4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D and executable commit a1d4b4ca258893484b322f3960cee02b15fc15f9 SHA-256 54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3 matched reported values. Both syntax checks passed; both outer markers PREPARATION PASS; inventory NOT PERFORMED. PREP-V16 verifies bounded default seven-day interval; PREP-V17 verifies propagation to invocation. PREP-V01–15 retain prior definitions, with hardware inventory as the protected executable. No unexpected errors or prompts reported. Private evidence excluded.

Approved R04 caller corrects section 6 comment from both values to all three values and updates caller heading, header and BEGIN/END identifiers only. R03 evidence remains accepted for that revision; historical runbook commit 7e44ab24e16f83d7e6248a2a8b509ab2587948db preserves R03. Both standalone R03 files remain unchanged. R04 preparation authorized with Boolean false and default seven-day lookback; repeat PREP-V01–17 before separate inventory execution authorization. HW-H01–08, fresh-host and negative-path validation remain pending for current procedure. No original rebuild requirement closure or infrastructure changes.

## 2026-12-07 — AWX-001.3.5 R04 preparation acceptance

Administrator formally accepted PREP-V01–17 (17 PASS, 0 FAIL) and closure of the caller comment discrepancy. R04 caller and unchanged AWX-001.3.3 R03 invocation reported PREPARATION PASS; AWX-001.3.4 R03 inventory NOT PERFORMED. Prior physical host confirmation retained. Automatic name discovery, Boolean false and seven-day lookback propagation verified. Reported invocation commit 9a5609273b6c8ef86608dde30134a88645129e50 SHA-256 4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D and executable commit a1d4b4ca258893484b322f3960cee02b15fc15f9 SHA-256 54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3 matched published baselines; both syntax checks passed. No unexpected errors or prompts reported. R03 historical acceptance preserved. Private evidence excluded. Administrator separately authorized read-only inventory execution using R04 caller with Boolean true and seven-day lookback. Published safe default remains false. HW-H01–08 runtime acceptance, fresh-host and negative-path validation remain pending. No original rebuild requirement closure or infrastructure changes authorized.

## 2026-12-07 — AWX-001.3 existing-host execution acceptance

Administrator formally accepted HW-H01–08: HW-H01–06 PASS, HW-H07 conditional readiness accepted for local development/testing with concurrent workload management and review of hardware event recurrence, HW-H08 administrator acceptance complete. AWX-001.3.5 R04 caller and AWX-001.3.3 R03 invocation EXECUTION PASS; AWX-001.3.4 R03 executable PASS. Both immutable source references and reported digests matched published baselines; syntax and pre-execution integrity passed; automatic name, Boolean true and seven-day interval propagated. Collection success is not hardware stability certification. Actual host identity, inventory, event counts, incident details and paths remain private. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources. Final VM storage placement, direct virtualization verification, fresh-host and negative-path testing remain pending. No original rebuild requirement closure. Administrator authorized AWX-001.1.1 preparation only. Source review identified caller AWX-001.1.1.2 R01 section 6 comment incorrectly describing two rather than three parameters; preparation held pending approved revision correction. Standalone invocation R01 and executable R02 unchanged. No diagnostic execution or infrastructure changes authorized.
