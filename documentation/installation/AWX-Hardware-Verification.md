# AWX Hardware Verification

Customer-facing prerequisite guide. No existing AWX VM is required. Run on the intended physical Windows host, not inside a guest. These procedures are read-only. Use the current checksum-verified caller; host name is automatically discovered. Initial inventory is required; event investigation is optional. Do not publish private outputs.

## Customer hardware verification guidance

These procedures are read-only and intended for customer use. Confirm the intended physical host and use the current caller; no manual IP or name entry. Run the initial inventory first. Use the optional event investigation only when needed. Review Windows edition, virtualization, available memory, disk capacity and reported device health against planned workloads. A running hypervisor can mask firmware capability fields. A collection PASS is not a hardware health certification. Historical events require context; unresolved instability should block dependent installation. Keep actual customer outputs and troubleshooting history private. Do not publish unique device identifiers, event counts or customer-specific incident details. The scripts below are customer-adapted revisions of the research procedures, not claims of exact executed bytes.

## Required inventory — authoritative location

The required inventory and its preparation/execution wrappers are now in [AWX-Installation-Runbook.md, AWX-001.3](AWX-Installation-Runbook.md#awx-0013--host-hardware-health-verification), relocation commit 952d457d67945b17425323e2bf1e5eeb6c1ea623. Reuse for AWX-001.1 planning. Prior guide revisions are historical, not competing executable authorities. Current standalone inventory and invocation pending runtime validation.

## AWX-001.1.1 R02 — Hardware event investigation

Status: published candidate; separate preparation and execution authorization required. Optional read-only diagnostic after inventory, included in planned validation. Requires System event access and PnpDevice cmdlets. Review event time bounds, PCI identifiers and recurrence; root port identity does not prove downstream cause. No hardware stability certification, changes or restart.

### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Explicitly approved | Literal Boolean $false for preparation; $true only after separate execution approval. Not a machine property. |
| LookbackDays | Customer-configured | Integer 1 through 30 days; default 7. Select based on required event review interval, not a discovered property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. The interval determines how far back the System event log is queried; use an unquoted integer. Log retention may limit available records. Only edit the customer configuration values. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.1.1 R02](https://github.com/jshealysh/secureheadway-infrastructure/blob/10d4129580bc1164bbdde8aa3fcced705b0fda2c/documentation/installation/hardware-verification-scripts/AWX-001.1.1-R02.ps1) | `10d4129580bc1164bbdde8aa3fcced705b0fda2c` | `336708EBAE9E0F47B1C0AFEC1444D7A40B94F662DA8AE3DF3FB645358AD9B5CB` |
| [AWX-001.1.1.1 R01](https://github.com/jshealysh/secureheadway-infrastructure/blob/fe731a7cfc0b7cb17b057d8251b9c994d11c38a8/documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R01.ps1) | `fe731a7cfc0b7cb17b057d8251b9c994d11c38a8` | `8A73F3BFC80BDF4B8FB3B0EDB50BB279A0C2334680F7BED5E4BADA017D49DBB3` |

Historical source: [R01 procedure](https://github.com/jshealysh/secureheadway-infrastructure/blob/e8629ac05f937e518fd4b275cabed01474e0436f/documentation/installation/AWX-Hardware-Verification.md). Do not execute historical revisions. Exact downloaded bytes are verified; do not re-save.

### AWX-001.1.1.2 R02 — Customer caller

Review both associated files. Run this complete block only after preparation authorization, with false. After review and separate execution approval, change only the Boolean to true and rerun. No interactive prompts.

```powershell
& {
    # AWX-001.1.1.2 R02 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.1.1.2 R02 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Customer configuration: Boolean false prepares only; true requires approval.
        $ExecutionApproved = $false
        # Customer-selected integer event interval, 1 through 30 days.
        $LookbackDays = 7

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

        if ($LookbackDays -isnot [int] -or $LookbackDays -lt 1 -or $LookbackDays -gt 30) {
            throw 'Lookback must be an integer from 1 through 30 days.'
        }
        Write-Host "Event lookback days: $LookbackDays"

        # 3. RELEASE METADATA - fixed values; never substitute a moving branch.
        $SourceCommit = 'fe731a7cfc0b7cb17b057d8251b9c994d11c38a8'
        $RelativePath = 'documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R01.ps1'
        $ExpectedSHA256 = '8A73F3BFC80BDF4B8FB3B0EDB50BB279A0C2334680F7BED5E4BADA017D49DBB3'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.1.1.1-R01-' + [guid]::NewGuid().ToString() + '.ps1'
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
        & $InvocationPath -ComputerName $ComputerName -ExecutionApproved $ExecutionApproved -LookbackDays $LookbackDays
        if ($ExecutionApproved) { $status = 'EXECUTION PASS' }
        else { $status = 'PREPARATION PASS' }
    } finally {
        Write-Host "=== END AWX-001.1.1.2 R02 | Windows host | $status ==="
    }
}
```

### Expected results and verification

Preparation: caller and invocation BEGIN/END PREPARATION PASS, both digests and syntax checks PASS, executable execution NOT PERFORMED, no AWX-001.1.1 R02 child BEGIN. Execution: repeat checks; child BEGIN/END PASS, caller and invocation EXECUTION PASS. Review actual child outputs; outer markers alone do not establish acceptance. Stop on any failure, unexpected result or unresolved readiness concern. Keep actual outputs, discovered name, approved inputs, mode, all three revisions and both immutable sources/digests private. No automatic remediation or execution policy bypass. Runtime, fresh-host and negative paths remain pending.

## AWX-001.3 — Host hardware health verification (proposed review procedure)

Reuse AWX-001.1 inventory when sufficiently recent and repeat it after material host maintenance or configuration changes. No existing VM required. Optional AWX-001.1.1 is only for investigation when warranted. Run elevated Windows PowerShell on the intended physical host; use the current standalone checksum-verified caller in the installation runbook. No hardware stress tests, driver changes, restarts or VM changes authorized.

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

A collection PASS is not a health certification. Historical events alone do not establish current failure; no matching events do not prove stability. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources pending review. Keep all actual outputs private. Inventory existing-host configured execution passed; fresh-host and negative paths and relocated supporting wrappers remain pending runtime validation. This review procedure is proposed; no execution authorization implied.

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

## 2026-12-07 — AWX-001.3 existing-host execution acceptance

Administrator formally accepted HW-H01–08: HW-H01–06 PASS, HW-H07 conditional readiness accepted for local development/testing with concurrent workload management and review of hardware event recurrence, HW-H08 administrator acceptance complete. AWX-001.3.5 R04 caller and AWX-001.3.3 R03 invocation EXECUTION PASS; AWX-001.3.4 R03 executable PASS. Both immutable source references and reported digests matched published baselines; syntax and pre-execution integrity passed; automatic name, Boolean true and seven-day interval propagated. Collection success is not hardware stability certification. Actual host identity, inventory, event counts, incident details and paths remain private. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources. Final VM storage placement, direct virtualization verification, fresh-host and negative-path testing remain pending. No original rebuild requirement closure. Administrator authorized AWX-001.1.1 preparation only. Source review identified caller AWX-001.1.1.2 R01 section 6 comment incorrectly describing two rather than three parameters; preparation held pending approved revision correction. Standalone invocation R01 and executable R02 unchanged. No diagnostic execution or infrastructure changes authorized.

## 2026-12-07 — AWX-001.1.1.2 R02 caller correction

Administrator approved SRC-V01–18 and the comment correction. Caller heading, header and BEGIN/END identifiers advance to R02; section 6 now accurately describes all three parameters. No executable logic changes. Historical R01 guide preserved at commit 0e4e254a56b65129fc35e7420cacf2a37081c39e. Standalone invocation AWX-001.1.1.1 R01 (fe731a7cfc0b7cb17b057d8251b9c994d11c38a8) and executable AWX-001.1.1 R02 (10d4129580bc1164bbdde8aa3fcced705b0fda2c) remain unchanged. Preparation-only validation authorized with Boolean false and integer seven-day lookback; runtime evidence and formal acceptance pending. No diagnostic execution or infrastructure changes authorized. SRC-V01–17 passed prior static review; SRC-V18 caller comment correction subject to publication verification. Historical status descriptions remain subject to cumulative reconciliation. Private evidence excluded.

## 2026-12-07 — AWX-001.1.1.2 R02 preparation acceptance

Administrator formally accepted SRC-V01–18, PREP-V01–17 and resolution of the caller comment discrepancy. Both outer scripts reported PREPARATION PASS; diagnostic executable NOT PERFORMED. Prior physical host confirmation retained. Automatic name discovery, Boolean false and seven-day integer lookback propagation verified. Invocation commit fe731a7cfc0b7cb17b057d8251b9c994d11c38a8 SHA-256 8A73F3BFC80BDF4B8FB3B0EDB50BB279A0C2334680F7BED5E4BADA017D49DBB3 and executable commit 10d4129580bc1164bbdde8aa3fcced705b0fda2c SHA-256 336708EBAE9E0F47B1C0AFEC1444D7A40B94F662DA8AE3DF3FB645358AD9B5CB matched reported values; both syntax checks passed. No unexpected errors or prompts reported. Administrator authorized read-only diagnostic execution with R02 caller, Boolean true and seven-day lookback. Published safe default remains false. Standalone files unchanged. Private host information and incident evidence excluded. Diagnostic runtime, fresh-host and negative-path validation and cumulative documentation reconciliation remain pending. No original rebuild requirement closure or infrastructure changes authorized.

## 2026-12-07 — AWX-001.1.1 execution acceptance

Administrator formally accepted EXEC-V01–14 and qualified HW-V01–09 dispositions. Caller R02 and invocation R01 EXECUTION PASS; executable R02 PASS. Both reported immutable source references and SHA-256 digests matched approved baselines; syntax, pre-execution integrity, Boolean true and seven-day interval propagation passed. Event collection, timing, grouping, device inventory and recurrence review completed. Reporting-device correlation does not establish root cause or permanent stability. Existing conditional local development/testing readiness and concurrent workload restrictions retained. Private host and incident evidence excluded. All six current standalone scripts have passed existing-host preparation/execution paths; fresh-host and negative-path coverage remains outstanding. Cumulative read-only documentation and script review authorized; corrections require approval. AWX-001.4 and infrastructure changes not authorized. No original rebuild requirement closure.
