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

Before host preparation, follow [AWX-Hardware-Verification.md](AWX-Hardware-Verification.md). The optional diagnostic procedure is not a mandatory installation step. No reference VM or internal research is required.

## AWX-001.2 R01 — Windows operating system prerequisites

Status: proposed customer procedure, pending approval and runtime validation. No existing VM required. Run locally on the intended physical Windows host in elevated Windows PowerShell 5.1. First review the hardware guide. Proposed initial scope: supported Windows 11 Pro or Enterprise on x86-64; other editions/platforms are outside this guide, not necessarily unsupported by Microsoft.

Official references (reviewed 2026-12-06):
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/Install-Hyper-V
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/overview

Before running, confirm the physical host identity, verify the installed Windows release is within Microsoft's servicing lifecycle (https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information), review Settings > Windows Update for outstanding updates or restart requests, and confirm organizational authorization. Do not install updates or restart as part of this step. Copy the complete script from an approved immutable commit, save UTF-8 without BOM with LF line endings and no trailing newline, and record Get-FileHash -Algorithm SHA256 before executing the unchanged file. Keep actual host output private.

```powershell
& {
    # AWX-001.2 R01 — Read-only Windows OS prerequisite inventory.
    # Execute on the intended physical host, not in an Ubuntu guest.
    # No existing Hyper-V installation or VM is required.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.2 R01 | Windows host ==='
    try {
        # 1. Verify elevation and the expected shell.
        # DISM feature queries require administrative access.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Run Windows PowerShell as Administrator.'
        }
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
        }
        Write-Host 'Elevation and shell: PASS'

        # 2. Identify the OS and servicing release.
        # EditionID is language-independent; caption is for human review.
        # Build alone does not establish lifecycle or patch compliance.
        $os = Get-CimInstance Win32_OperatingSystem
        $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
        $os | Select-Object Caption,Version,BuildNumber,OSArchitecture,ProductType |
            Format-List | Out-Host
        $cv | Select-Object EditionID,DisplayVersion,UBR | Format-List | Out-Host
        if ($os.ProductType -ne 1 -or [int]$os.BuildNumber -lt 22000 -or
            $cv.EditionID -notin @('Professional','Enterprise')) {
            throw 'Outside the initial Windows 11 Pro/Enterprise guide scope.'
        }
        # 3. Verify x86-64 architecture for the planned amd64 Ubuntu guest.
        # Win32_Processor Architecture 9 means x64; 64-bit alone could be ARM64.
        $cpu = @(Get-CimInstance Win32_Processor)
        if ($cpu.Count -eq 0 -or @($cpu | Where-Object Architecture -ne 9).Count -gt 0 -or
            -not [Environment]::Is64BitOperatingSystem) {
            throw 'An x86-64 Windows host is required by this guide.'
        }
        Write-Host 'OS family, edition and architecture: PASS'

        # 4. Inspect Hyper-V feature state without enabling it.
        # Disabled is a valid fresh-host starting condition.
        # Pending or unusual states require review before proceeding.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName,State | Format-List | Out-Host
        switch ([string]$feature.State) {
            'Enabled' { Write-Host 'Path: existing Hyper-V installation' }
            'Disabled' { Write-Host 'Path: fresh Hyper-V installation' }
            default { throw 'Unexpected or pending Hyper-V feature state.' }
        }

        # 5. Check common servicing restart indicators.
        # These registry keys are indicators, not an exhaustive restart test.
        # Do not clear keys or restart automatically.
        $cbs = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
        $wu = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
        Write-Host "CBS restart indicator: $cbs"
        Write-Host "Windows Update restart indicator: $wu"
        if ($cbs -or $wu) { throw 'Servicing restart indicated; review before proceeding.' }

        # 6. PASS is limited to automated checks. Manual lifecycle,
        # update status, physical identity and authorization review remain.
        Write-Host 'Manual servicing and host identity review: REQUIRED'
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.2 R01 | Windows host | $status ==="
    }
}
```

Expected: PASS for automated checks on eligible fresh or existing hosts; FAIL blocks dependent steps. Manually verify lifecycle, update status, physical identity and authorization. Windows 11 Education, other SKU variants, Windows 10, Windows Server and ARM64 are outside initial validation scope. A disabled Hyper-V feature is not a failure. Hardware virtualization and DEP verification are handled in AWX-001.4. Do not enable Hyper-V until AWX-001.5 authorization. Static review only; no PowerShell runtime test yet. No private hardware incident evidence included.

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
