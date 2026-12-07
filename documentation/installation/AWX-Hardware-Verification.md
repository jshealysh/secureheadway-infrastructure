# AWX Hardware Verification

Customer-facing prerequisite guide. No existing AWX VM is required. Run on the intended physical Windows host, not inside a guest. These procedures are read-only. Use the current checksum-verified caller; host name is automatically discovered. Initial inventory is required; event investigation is optional. Do not publish private outputs.

## Customer hardware verification guidance

These procedures are read-only and intended for customer use. Confirm the intended physical host and use the current caller; no manual IP or name entry. Run the initial inventory first. Use the optional event investigation only when needed. Review Windows edition, virtualization, available memory, disk capacity and reported device health against planned workloads. A running hypervisor can mask firmware capability fields. A collection PASS is not a hardware health certification. Historical events require context; unresolved instability should block dependent installation. Keep actual customer outputs and troubleshooting history private. Do not publish unique device identifiers, event counts or customer-specific incident details. The current corrected revisions passed existing-host runtime validation; fresh-host and negative-path coverage remain outstanding.

## Required inventory — authoritative location

The required inventory and its preparation/execution wrappers are now in [AWX-Installation-Runbook.md, AWX-001.3](AWX-Installation-Runbook.md#awx-0013--host-hardware-health-verification), relocation commit 952d457d67945b17425323e2bf1e5eeb6c1ea623. Reuse for AWX-001.1 planning. Prior guide revisions are historical, not competing executable authorities. Use the current inventory revisions and review their validation status in the runbook.

## AWX-001.1.1 R03 — Hardware event investigation

Status: existing-host runtime verified; current read-only caller defaults to execution. Optional read-only diagnostic after inventory, included in planned validation. Requires System event access and PnpDevice cmdlets. Review event time bounds, PCI identifiers and recurrence; root port identity does not prove downstream cause. No hardware stability certification, changes or restart.

### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Read-only execution mode | Literal Boolean $true by default; $false optionally performs preparation only. Not a machine property. |
| LookbackDays | Customer-configured | Integer 1 through 30 days; default 7. Select based on required event review interval, not a discovered property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. The interval is measured in elapsed 24-hour days in UTC and determines how far back the System event log is queried; use an unquoted integer. Log retention may limit available records. Only edit the customer configuration values. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.1.1 R03](https://github.com/jshealysh/secureheadway-infrastructure/blob/7095bee890491a9787806aa3aeb96a5463f66ccc/documentation/installation/hardware-verification-scripts/AWX-001.1.1-R03.ps1) | `7095bee890491a9787806aa3aeb96a5463f66ccc` | `3B9F109C68545072CD4B6FD771DA7559B206198594AF411AB21D744AF6871AAE` |
| [AWX-001.1.1.1 R02](https://github.com/jshealysh/secureheadway-infrastructure/blob/15fae955beda50addfe3f7ec60ec5e4aac32e090/documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R02.ps1) | `15fae955beda50addfe3f7ec60ec5e4aac32e090` | `038C1256FE39ACC9EB05D97EAD851128992FD610CD3A48EA49A54AF32A394784` |

Historical source: [R01 procedure](https://github.com/jshealysh/secureheadway-infrastructure/blob/e8629ac05f937e518fd4b275cabed01474e0436f/documentation/installation/AWX-Hardware-Verification.md). Do not execute historical revisions. Exact downloaded bytes are verified; do not re-save.

### AWX-001.1.1.2 R04 — Customer caller

Review both associated files. Copy and run this complete block as published; no edits or separate preparation run are required. All prerequisite, checksum and syntax checks remain mandatory. Optionally set the Boolean to false for preparation-only troubleshooting. No interactive prompts.

```powershell
& {
    # AWX-001.1.1.2 R04 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.1.1.2 R04 | Windows host ==='
    try {
        # 1. Automatically discover the local NetBIOS name; do not edit it.
        # This is an observation, not independent target proof.
        $ComputerName = $env:COMPUTERNAME
        # Read-only procedure: true executes after all checks; false optionally prepares only.
        $ExecutionApproved = $true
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
        $SourceCommit = '15fae955beda50addfe3f7ec60ec5e4aac32e090'
        $RelativePath = 'documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R02.ps1'
        $ExpectedSHA256 = '038C1256FE39ACC9EB05D97EAD851128992FD610CD3A48EA49A54AF32A394784'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.1.1.1-R02-' + [guid]::NewGuid().ToString() + '.ps1'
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
        Write-Host "=== END AWX-001.1.1.2 R04 | Windows host | $status ==="
    }
}
```

### Expected results and verification

Optional preparation: caller and invocation BEGIN/END PREPARATION PASS, both digests and syntax checks PASS, executable execution NOT PERFORMED, no AWX-001.1.1 R03 child BEGIN. Default execution: perform all checks; child BEGIN/END PASS, caller and invocation EXECUTION PASS. Review actual child outputs; outer markers alone do not establish acceptance. Stop on any failure, unexpected result or unresolved readiness concern. Keep actual outputs, discovered name, approved inputs and execution evidence private. Published revisions, source commits and digests are public metadata. No automatic remediation or execution policy bypass. Existing-host runtime verified; fresh-host and negative paths remain pending.

## Diagnostic acceptance

Review the required inventory criteria in the installation runbook. Diagnostic criteria: HW-V01 intended target; HW-V02 successful event retrieval; HW-V03 first/last WHEA timestamps; HW-V04 WHEA distribution by date; HW-V05 reported PCIe identifiers; HW-V06 correlation with installed hardware (qualified); HW-V07 unexpected restart timestamps; HW-V08 recurrence after correction (qualified if correction boundary unknown); HW-V09 overall administrator readiness disposition. These reconcile the historical descriptions; exact original repository wording remains unconfirmed. Empty event results are valid if query succeeds; record not applicable timing/grouping where appropriate. Root port correlation is not root cause. Stop on unresolved blocking issues. Conditional acceptance requires documented restrictions. Review both outer markers and child results; terminating error propagation is relied upon, negative-path testing remains pending.


## Governing requirements and historical traceability

Use the complete current read-only caller as published, with Boolean true. Preparation-only mode (false) is optional; no separate preparation run or execution authorization is required. Configuration-changing procedures retain explicit authorization. Standalone invocation and executable files are pinned and verified; do not edit downloaded bytes. Automatically discovered values are consistency checks, not independent target proof. No common execution framework or Ansible dependency. See [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md), [Documentation Framework](../framework/Documentation-Framework-Design.md), [verification](../../verification/AWX-Clean-Rebuild-Verification.md) and [validation register](../../verification/Clean-Rebuild-Validation-Register.md). DOC-SEP-001–074 remain traceable; standalone architecture supersedes embedded executable extraction. [Historical document at accepted baseline](https://github.com/jshealysh/secureheadway-infrastructure/blob/38d071e922dd8a7edafca481faa732640535e962/documentation/installation/AWX-Hardware-Verification.md) preserves prior decisions and acceptance records; do not execute historical procedures. Fresh-host and negative-path coverage remain outstanding. No private host details belong in public evidence.
