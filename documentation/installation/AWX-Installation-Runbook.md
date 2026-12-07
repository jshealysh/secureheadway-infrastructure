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

## AWX-001.2 R03 — Windows operating system prerequisites

Status: published candidate, runtime validation and execution authorization pending. Target: intended physical Windows host, elevated Windows PowerShell 5.1. Supported Windows 11 Pro/Enterprise x86-64 within this guide's scope. No existing VM required. Retains R01 OS checks and R02 host guard; R03 removes mandatory binding prompts. No updates, restarts or Hyper-V enablement. Review hardware planning, HTTPS access to GitHub, temporary file permissions, current servicing lifecycle and Settings > Windows Update. Official references:
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/Install-Hyper-V
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements
- https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/overview
- https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information

### Parameter acquisition and approval

| Parameter | Type | Source | Required value |
|---|---|---|---|
| ExpectedComputerName | String | Observed on intended physical Windows host, independently confirmed and approved | Windows NetBIOS computer name |
| ExecutionApproved | Boolean | Administrator decision, not a discovered computer property | $false for preparation; $true only after separate explicit execution approval |

On the physical host, open Windows PowerShell (Start > Windows PowerShell; Run as administrator for subsequent caller). Obtain the observed name with this read-only command:

```powershell
$env:COMPUTERNAME
```

Illustrative output: `HYPERV-HOST01`. Compare with the intended machine's Windows Settings > System > About > Device name and your approved host inventory. Use the actual NetBIOS name, not an IP, FQDN, Ubuntu VM name or administration workstation name. Do not automatically set the expected value from the running computer: that defeats the independent target guard. If identity is uncertain, stop. Record the observed and separately approved value privately; enter the approved name in the caller. The comparison is case-insensitive.

ExecutionApproved is not obtained by a discovery command. Leave the literal Boolean `$false` for preparation. After reviewing preparation evidence and receiving separate explicit execution authorization for this target and revision, change to literal `$true` and rerun the caller. Never use quoted Boolean strings. The flag records the caller's assertion, not proof of authorization. No other customer inputs are needed. Source commits, paths and hashes below are publisher-controlled constants, not customer configuration. The local temporary directory is selected by Windows via $env:TEMP; the unique filename is generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.2 R03 executable](https://github.com/jshealysh/secureheadway-infrastructure/blob/0a9c258a69a5d60d989382c2f1eb6a8a63530703/documentation/installation/installation-runbook-scripts/AWX-001.2-R03.ps1) | `0a9c258a69a5d60d989382c2f1eb6a8a63530703` | `612376D707D3C5E90826E27C65FCDAC41B1ED7743D422EF11876148E713B6F2A` |
| [AWX-001.2.1 R02 parameterized invocation](https://github.com/jshealysh/secureheadway-infrastructure/blob/b6666b6c91b242d6421724e43904ae66f0228aaf/documentation/installation/installation-runbook-scripts/AWX-001.2.1-R02.ps1) | `b6666b6c91b242d6421724e43904ae66f0228aaf` | `49E432711186BF0CEA45B20B638090B26D7365702BD11A48103811DDD53D3F40` |

Both files are ASCII-compatible UTF-8 without BOM, LF, final newline. Verify exact downloaded bytes; do not re-save. Historical [R01](https://github.com/jshealysh/secureheadway-infrastructure/blob/12c79ea2cc4b980e05d824bfbd5b9b8429242712/documentation/installation/AWX-Installation-Runbook.md) acceptance remains below; [R02 executable](https://github.com/jshealysh/secureheadway-infrastructure/blob/df94d9b350b355cfbadcef1fac878afab32b16a6/documentation/installation/installation-runbook-scripts/AWX-001.2-R02.ps1) and [R01 invocation](https://github.com/jshealysh/secureheadway-infrastructure/blob/683e4a620389bd252ae866b785345de34a10210e/documentation/installation/AWX-Installation-Runbook.md) are superseded candidates, not current execution instructions.

### AWX-001.2.2 R01 — Customer caller

Review both immutable files and this complete caller. Change only the two customer configuration values. After separate preparation authorization, copy the complete block into elevated Windows PowerShell 5.1. No interactive parameter or approval prompts. Preparation calls the verified invocation in preparation-only mode, not the OS inventory executable.

```powershell
& {
    # AWX-001.2.2 R01 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.2.2 R01 | Windows host ==='
    try {
        # 1. CUSTOMER CONFIGURATION - edit only these two values.
        # Obtain the NetBIOS name with $env:COMPUTERNAME on the intended host.
        # Independently confirm the machine before approving that observed name.
        $ExpectedComputerName = 'REPLACE_WITH_APPROVED_WINDOWS_COMPUTER_NAME'
        # False permits preparation only. True requires separate external approval.
        # Use Boolean literals, never quoted strings.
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
        if ([string]::IsNullOrWhiteSpace($ExpectedComputerName) -or
            $ExpectedComputerName -eq 'REPLACE_WITH_APPROVED_WINDOWS_COMPUTER_NAME' -or
            $ExpectedComputerName -ne $env:COMPUTERNAME) {
            throw 'Supply the approved physical Windows NetBIOS name.'
        }
        if ($ExecutionApproved -isnot [bool]) { throw 'ExecutionApproved must be Boolean.' }

        # 3. RELEASE METADATA - fixed values; never substitute a moving branch.
        $SourceCommit = 'b6666b6c91b242d6421724e43904ae66f0228aaf'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.2.1-R02.ps1'
        $ExpectedSHA256 = '49E432711186BF0CEA45B20B638090B26D7365702BD11A48103811DDD53D3F40'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.2.1-R02-' + [guid]::NewGuid().ToString() + '.ps1'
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
        Write-Host "Approved NetBIOS name: $ExpectedComputerName"
        Write-Host "Execution approved: $ExecutionApproved"
        & $InvocationPath -ExpectedComputerName $ExpectedComputerName -ExecutionApproved $ExecutionApproved
        if ($ExecutionApproved) { $status = 'EXECUTION PASS' }
        else { $status = 'PREPARATION PASS' }
    } finally {
        Write-Host "=== END AWX-001.2.2 R01 | Windows host | $status ==="
    }
}
```

### Expected results, independent verification and acceptance

Preparation: caller and invocation BEGIN/END markers with PREPARATION PASS, both exact SHA-256 matches and syntax PASS, executable execution NOT PERFORMED, no AWX-001.2 R03 child BEGIN. Execution (separate approval): repeat both downloads and checks; child AWX-001.2 R03 BEGIN/END PASS, invocation and caller EXECUTION PASS. Review actual outputs rather than relying on outer markers alone. Validate OS-V01–11 against new evidence, including manual lifecycle, physical identity and Windows Update review. Disabled Hyper-V is a valid fresh-host condition. Missing/wrong name, invalid approval type, digest mismatch, syntax failure, pending restart or unexpected result blocks dependent steps. No policy bypass or automatic remediation. Retain private evidence of all three revisions, both source commits/paths/digests, approved parameters, mode and actual output. Fresh-host and negative paths remain untested; no runtime acceptance claimed. Do not enable Hyper-V until separately authorized AWX-001.5.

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

Status: R02 correction approved; runtime validation and formal acceptance pending. R01 preserved at 952d457d67945b17425323e2bf1e5eeb6c1ea623; tested predecessor at b727c2191bcc107d499cf23d9a18d52eb000c089. Failed intermediate document 16583fae0cb35ecc4e79b3afc03ee0f384f60c9a is superseded: text replacement expanded PowerShell dollar sequences and duplicated blocks; never execute it. Corrected publication rebuilt from intact R01 using literal replacement. No execution authorization implied.

### AWX-001.3.1 Objective and background

Assess reported hardware health and capacity before VM creation. No existing AWX VM required. Collection PASS is not stability certification. Reuse this inventory for AWX-001.1 planning and repeat after material maintenance.

### AWX-001.3.2 Prerequisites and configuration

Run on intended physical Windows host, elevated Windows PowerShell 5.1, after OS prerequisite review. Requires HTTPS access to GitHub, CIM, storage, network and event cmdlets, and Hyper-V management cmdlets if enabled. Confirm physical identity manually; use Get-NetIPAddress -AddressFamily IPv4 to select an assigned non-loopback address. Approve capacity against concurrent workloads. Seven-day event window and first 30 displayed events are unchanged R02 defaults. No configuration changes, stress tests or restarts.

Select immutable commit containing this section. Independently retrieve the inventory block from that commit (not the preparation script), normalize CRLF to LF, exclude fences and final newline, save UTF-8 without BOM. Verify template digest shown below; replace exactly one REPLACE_WITH_HOST_IPV4 token with approved address, save with same encoding and calculate Get-FileHash -Algorithm SHA256 on the independently prepared copy. Record and approve that configured digest before running preparation. Do not derive the expected digest from the preparation output itself. Keep configured values and evidence private. Review supporting scripts before use.

### AWX-001.3.3 R02 - Script retrieval and preparation

```powershell
& {
    # AWX-001.3.3 R02 — customer adaptation of tested procedure.
    # Run on the physical host in elevated Windows PowerShell 5.1.
    # R02 aligns identifiers, extraction heading, digest and filename.
    # Only download, extract, configure, parse and save; never execute inventory.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.3 R02 | Windows host ==='
    try {
        # 1. Enter independently approved inputs. Use the immutable commit
        # containing the inventory below, not main or a moving branch.
        $Commit = 'REPLACE_WITH_APPROVED_COMMIT'
        $ExpectedHostIP = 'REPLACE_WITH_CUSTOMER_IPV4'
        $ExpectedTemplateHash = 'D54ABBF893183D86DC344E5437F6A4AF7A898F192462DB41A617951A8B0BD6F1'
        $ExpectedConfiguredHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        if ($Commit -notmatch '^[0-9a-fA-F]{40}$' -or
            $ExpectedConfiguredHash -notmatch '^[0-9a-fA-F]{64}$') {
            throw 'Approve immutable commit and independently calculated configured hash first.'
        }
        # 2. Confirm shell, privileges and customer host identity.
        # IP membership is a guard, not proof of physical identity.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') { throw 'Use Windows PowerShell 5.1.' }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $ip = [System.Net.IPAddress]::Parse($ExpectedHostIP)
        if ($ip.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork -or
            $ip.ToString() -ne $ExpectedHostIP) { throw 'Use canonical IPv4.' }
        if (-not (Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object IPAddress -eq $ExpectedHostIP)) { throw 'Unexpected host IP.' }
        Write-Host 'Target and elevation: PASS'
        # 3. Retrieve raw bytes and normalize line endings. Explicit UTF-8
        # avoids locale-dependent decoding of Markdown headings.
        $url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$Commit/documentation/installation/AWX-Installation-Runbook.md"
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing
        $document = [Text.Encoding]::UTF8.GetString($response.RawContentStream.ToArray()).Replace("`r`n","`n")
        Write-Host "Source commit: $Commit"
        Write-Host 'GitHub document retrieval: PASS'
        # 4. Extract only the uniquely named inventory block. The heading
        # changed because the required inventory moved into this runbook.
        $heading = '### AWX-001.3.4 R02 - Hardware inventory'
        $pattern = '(?m)^' + [regex]::Escape($heading) + '$'
        $headings = [regex]::Matches($document,$pattern)
        if ($headings.Count -ne 1) { throw 'Inventory heading missing or ambiguous.' }
        $section = $document.Substring($headings[0].Index)
        $match = [regex]::Match($section,'(?s)\A[^\n]*\n\n```powershell\n(.*?)\n```')
        if (-not $match.Success) { throw 'Inventory block missing.' }
        $template = $match.Groups[1].Value
        Write-Host 'Published script extraction: PASS'
        # 5. Hash exact UTF-8 bytes without BOM or trailing newline.
        $encoding = New-Object System.Text.UTF8Encoding($false)
        function Get-TextSHA256([string]$Text) {
            $sha = [Security.Cryptography.SHA256]::Create()
            try { [BitConverter]::ToString($sha.ComputeHash($encoding.GetBytes($Text))).Replace('-','') }
            finally { $sha.Dispose() }
        }
        $actual = Get-TextSHA256 $template
        Write-Host "Template SHA256: $actual"
        if ($actual -ne $ExpectedTemplateHash) { throw 'Template checksum mismatch.' }
        Write-Host 'Template integrity verification: PASS'
        # 6. Replace exactly one approved configuration token; no logic edits.
        $placeholder = 'REPLACE_WITH_HOST_IPV4'
        if ([regex]::Matches($template,[regex]::Escape($placeholder)).Count -ne 1) {
            throw 'Unexpected placeholder count.'
        }
        $configured = $template.Replace($placeholder,$ExpectedHostIP)
        Write-Host 'Customer configuration: PASS'
        $actual = Get-TextSHA256 $configured
        Write-Host "Configured SHA256: $actual"
        if ($actual -ne $ExpectedConfiguredHash) { throw 'Configured checksum mismatch.' }
        Write-Host 'Configured script integrity verification: PASS'
        # 7. Parse without execution. Syntax PASS is not runtime validation.
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseInput($configured,[ref]$tokens,[ref]$errors)
        if (@($errors).Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        Write-Host 'PowerShell syntax validation: PASS'
        # 8. Save unique file, then independently hash actual disk bytes.
        $path = Join-Path $env:TEMP ('AWX-001.3.4-R02-' + [guid]::NewGuid() + '.ps1')
        [IO.File]::WriteAllText($path,$configured,$encoding)
        $saved = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        if ($saved -ne $ExpectedConfiguredHash) { throw 'Saved file checksum mismatch.' }
        Write-Host 'Saved file integrity verification: PASS'
        Write-Host "Script path: $path"
        Write-Host "Saved file SHA256: $saved"
        Write-Host 'Hardware inventory execution: NOT PERFORMED'
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3.3 R02 | Windows host | $status ===" }
}
```

### AWX-001.3.4 R02 - Hardware inventory

```powershell
& {
    # AWX-001.3.4 R02 — Read-only Windows host hardware inventory.
    # Run in elevated Windows PowerShell on the physical Hyper-V host.
    # R02 aligns identifiers with the installation section; collection logic unchanged.
    # Output may contain private infrastructure details; sanitize before publication.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    # Customer-specific identity and event review interval.
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $EventLookbackDays = 7
    Write-Host '=== BEGIN AWX-001.3.4 R02 | Windows host ==='
    try {
        # 1. Confirm administrative privileges and target identity.
        # Elevation is needed for feature inventory and some event providers.
        # An IP mismatch stops collection on an unintended machine.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4)
        if (-not ($addresses | Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Expected host IP not found.'
        }
        Write-Host 'Target and elevation: PASS'
        Write-Host ("UTC collection time: " + [DateTime]::UtcNow.ToString('o'))

        # 2. Inspect Windows, processor and virtualization capabilities.
        # CIM queries are read-only. When a hypervisor is running, firmware
        # capability fields may be masked; false values are not conclusive.
        Get-CimInstance Win32_OperatingSystem |
            Select-Object Caption, Version, BuildNumber, OSArchitecture,
                @{n='FreeRAMGiB';e={[math]::Round($_.FreePhysicalMemory / 1MB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_ComputerSystem |
            Select-Object HypervisorPresent, NumberOfLogicalProcessors,
                @{n='InstalledRAMGiB';e={[math]::Round($_.TotalPhysicalMemory / 1GB,2)}} |
            Format-List | Out-Host
        Get-CimInstance Win32_Processor |
            Select-Object Name, NumberOfCores, NumberOfLogicalProcessors,
                VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions,
                VMMonitorModeExtensions | Format-List | Out-Host

        # 3. Inspect physical disks and fixed volumes without writing to them.
        # HealthStatus is provider-reported, not a comprehensive hardware test.
        Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus,
            OperationalStatus, @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host
        Get-Volume | Where-Object DriveType -eq 'Fixed' |
            Select-Object DriveLetter, FileSystem, HealthStatus,
                @{n='FreeGiB';e={[math]::Round($_.SizeRemaining / 1GB,2)}},
                @{n='SizeGiB';e={[math]::Round($_.Size / 1GB,2)}} |
            Format-Table -AutoSize | Out-Host

        # 4. Inspect display adapters and recent System log events.
        # ConfigManagerErrorCode zero indicates no reported device-manager
        # problem; it does not establish GPU stability under load.
        Get-CimInstance Win32_VideoController |
            Select-Object Name, DriverVersion, Status, ConfigManagerErrorCode |
            Format-List | Out-Host
        # Query warnings, errors and critical events for the bounded interval.
        # Avoid event message text, which may contain sensitive information.
        # A no-match result is distinguished from a failed event-log query.
        $eventErrors = @()
        $events = @(Get-WinEvent -FilterHashtable @{
            LogName='System'; StartTime=(Get-Date).AddDays(-$EventLookbackDays)
            Level=1,2,3
        } -ErrorAction SilentlyContinue -ErrorVariable eventErrors)
        $unexpectedErrors = @($eventErrors | Where-Object {
            $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
        })
        if ($unexpectedErrors.Count -gt 0) {
            throw 'System event collection failed; investigate before continuing.'
        }
        # Include common GPU, hardware, disk and unexpected-shutdown providers.
        # Provider names vary; this filter is not exhaustive.
        $relevant = @($events | Where-Object {
            $_.ProviderName -match 'WHEA|Display|nvlddmkm|amdkmd|igfx|DxgKrnl|disk|stor|Ntfs|volmgr|Kernel-Power|BugCheck|WER-SystemErrorReporting'
        })
        Write-Host "Relevant event count: $($relevant.Count)"
        $relevant | Group-Object ProviderName, Id, LevelDisplayName |
            Select-Object Count, Name | Format-Table -AutoSize | Out-Host
        $relevant | Select-Object -First 30 TimeCreated, ProviderName, Id, LevelDisplayName |
            Format-Table -AutoSize | Out-Host

        # 5. Inspect Hyper-V feature and existing resources.
        # A disabled feature is an inventory finding, not permission to enable it.
        $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
        $feature | Select-Object FeatureName, State | Format-List | Out-Host
        if ($feature.State -eq 'Enabled') {
            # Inventory only: no VM starts, stops, checkpoints or changes.
            Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath,
                MacAddressMinimum, MacAddressMaximum | Format-List | Out-Host
            Get-VM | Select-Object Name, State, Generation, ProcessorCount,
                DynamicMemoryEnabled, @{n='StartupRAMGiB';e={[math]::Round($_.MemoryStartup / 1GB,2)}},
                @{n='AssignedRAMGiB';e={[math]::Round($_.MemoryAssigned / 1GB,2)}} |
                Format-Table -AutoSize | Out-Host
            Get-VMSwitch | Select-Object Name, SwitchType, AllowManagementOS,
                NetAdapterInterfaceDescription | Format-List | Out-Host
        } else {
            Write-Host 'Hyper-V inventory: NOT APPLICABLE (feature not enabled).'
        }
        # PASS denotes successful collection only, not hardware health,
        # capacity approval, virtualization readiness or VM creation approval.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.3.4 R02 | Windows host | $status ==="
    }
}
```

### AWX-001.3.5 R02 - Checksum-verified execution

```powershell
& {
    # AWX-001.3.5 R02 — customer adaptation.
    # R02 aligns identifiers; execution logic unchanged.
    # Run only after preparation PASS and explicit execution approval.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.5 R02 | Windows host ==='
    try {
        # 1. Enter the exact prepared file path and independently approved
        # configured digest; do not substitute a newly calculated digest.
        $ScriptPath = 'REPLACE_WITH_PREPARED_ABSOLUTE_PATH'
        $ExpectedHash = 'REPLACE_WITH_INDEPENDENT_CONFIGURED_SHA256'
        $SourceCommit = 'REPLACE_WITH_APPROVED_COMMIT'
        if ($ExpectedHash -notmatch '^[0-9a-fA-F]{64}$' -or
            $SourceCommit -notmatch '^[0-9a-fA-F]{40}$') { throw 'Approved inputs required.' }
        if (-not (Test-Path -LiteralPath $ScriptPath -PathType Leaf)) { throw 'Prepared file missing.' }
        Write-Host 'Script file existence: PASS'
        # 2. Rehash immediately before execution; block changed bytes.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Configured script SHA256: $actual"
        if ($actual -ne $ExpectedHash) { throw 'Script checksum mismatch.' }
        Write-Host 'Pre-execution integrity verification: PASS'
        # 3. Execute unchanged inventory. It checks host IP and elevation.
        # A terminating error prevents wrapper PASS. Review both END markers.
        & $ScriptPath
        $status = 'PASS'
    } finally { Write-Host "=== END AWX-001.3.5 R02 | Windows host | $status ===" }
}
```

### AWX-001.3.6 Expected results

AWX-001.3.3 R02 BEGIN/END PASS, source commit, target/elevation, retrieval, extraction, template and configured hashes, configuration, syntax and saved-file integrity PASS, execution NOT PERFORMED. After separate execution approval expect AWX-001.3.5 R02 BEGIN/END PASS, matching source and configured hash, pre-execution integrity PASS, AWX-001.3.4 R02 BEGIN/END PASS and hardware output. Disabled Hyper-V is valid for fresh host. Stop on any failure or unexpected output.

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

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Customer-adapted scripts remain pending exact configured runtime validation. This review procedure is proposed; no execution authorization implied.


### AWX-001.3.8 Troubleshooting

Review recent events in context; rolling counts alone do not prove absence of recurrence. Reported device health is not comprehensive testing. Active hypervisor may mask CIM capability fields; AWX-001.4 handles virtualization. Stop on unresolved blocking findings. Optional diagnostics: [hardware guide](AWX-Hardware-Verification.md). No automatic remediation. Preserve private outputs and obtain separate authorization for investigation.

### AWX-001.3.9 Formal acceptance

Require matching immutable source and both hashes, successful preparation and execution markers, independent HW-H01–08 review, documented restrictions for conditional acceptance and administrator approval. Record private evidence locally; publish only generic criteria and sanitized disposition. Fresh-host and negative paths pending. No clean rebuild acceptance implied.

### AWX-001.3 R02 template integrity register

UTF-8 without BOM, LF, no trailing newline. Independently approve configured digests; keep private. Record exact ID/revision, source commit and applicable digests in evidence and acceptance records.

| ID | Template SHA-256 | Filename |
|---|---|---|
| AWX-001.3.3 R02 | E77E7B983D1A922AA783C9283A6B132A4214E5903BAA0D2C9F2E0F8562DD7D90 | AWX-001.3.3-R02.ps1 |
| AWX-001.3.4 R02 | D54ABBF893183D86DC344E5437F6A4AF7A898F192462DB41A617951A8B0BD6F1 | AWX-001.3.4-R02-<unique-id>.ps1 |
| AWX-001.3.5 R02 | CD6641B5835546E1EE744463103782D22DB5AA970B7A1495A6661AFF086A2087 | AWX-001.3.5-R02.ps1 |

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
