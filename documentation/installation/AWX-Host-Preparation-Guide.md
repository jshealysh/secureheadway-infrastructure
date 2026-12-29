# Secure Headway — AWX Host Preparation Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities)

> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Host-Preparation-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Host-Preparation-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Host-Preparation-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

This supporting guide is optional for administrators with an existing, verified Hyper-V host. Follow the applicable procedures if preparing a new host or if host readiness is uncertain.

Existing, applicable verification results may be reused. References below to completing host checks can be satisfied by current, applicable results; repeat checks when relevant host conditions change or results are uncertain. Required prerequisites, unresolved blocking hardware findings and installation safety checks must still be addressed. Configuration-changing actions require separate authorization.

All administrators must determine the virtual machine configuration values needed for AWX-002 and AWX-003. See [Section 3 of the AWX Installation Runbook](AWX-Installation-Runbook.md#3-prepare-the-hyper-v-host-awx-001) and [AWX-001.8](AWX-Host-Preparation-Guide.md#awx-0018--final-host-preparation-and-configuration-planning) for planning assistance.

## Host preparation procedures

## AWX-001.1 — Hardware and infrastructure planning

Review the [proposed resource allocation](AWX-Installation-Runbook.md#required-installation-inputs) against actual concurrent workloads using AWX-001.3. Verify sufficient CPU, memory, disk capacity and network availability; approve unique identity and storage placement before provisioning. Existing-host planning accepted conditionally; final configuration values remain pending. Optional investigation is in [Optional Hardware Troubleshooting](#optional-hardware-troubleshooting).

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities) · [Next applicable: AWX-001.2](#awx-0012-r09--windows-operating-system-prerequisites)


<a id="awx-0012-r07--windows-operating-system-prerequisites"></a>
<a id="awx-0012-r08--windows-operating-system-prerequisites"></a>

## AWX-001.2 R09 — Windows operating system prerequisites

Objective: perform read-only OS checks for Windows 11 Pro/Enterprise x64. Review hardware planning. Windows lifecycle verification remains required; Windows Update results are advisory only. The customer decides whether and when to install updates. Disabled Hyper-V is a valid fresh-host path; pending restart blocks progression. No update, restart or feature enablement. Verify OS-V01–11 below. Official references: https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information and https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements.

### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Read-only execution mode | Literal Boolean $true by default; $false optionally performs preparation only. Not a machine property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. No edits are required for normal execution. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.2 R09](https://github.com/jshealysh/secureheadway-infrastructure/blob/0110402e084d7f4d007a3da61bf2f8ad9c789286/documentation/installation/installation-runbook-scripts/AWX-001.2-R09.ps1) | `0110402e084d7f4d007a3da61bf2f8ad9c789286` | `2D35AFEBAFD1FA411396493E2630D3076B569D85C90A9A23DF4671769AF3D38E` |
| [AWX-001.2.1 R08](https://github.com/jshealysh/secureheadway-infrastructure/blob/9886a0c2a6f478a2ee2077f4ac89534ab4225999/documentation/installation/installation-runbook-scripts/AWX-001.2.1-R08.ps1) | `9886a0c2a6f478a2ee2077f4ac89534ab4225999` | `91E05EF47CC77E04263F80B0F7F0112792508CF6FF7CBDBC011757A3D2762DC9` |

Exact downloaded bytes are verified; do not re-save.

<a id="awx-00122-r06--customer-caller"></a>
<a id="awx-00122-r07--customer-caller"></a>

### AWX-001.2.2 R08 — Customer caller

Review both associated files. Copy and run this complete block as published; no edits or separate preparation run are required. Required prerequisite, checksum and syntax checks remain mandatory. Windows Update reporting is non-blocking. Optionally set the Boolean to false for preparation-only troubleshooting. No interactive prompts. The output displays the observed NetBIOS name and where to verify the intended physical host. No confirmation flag or rerun is required. Online update scanning can refresh local scan metadata; no update payload download, installation or restart is requested.

```powershell
& {
    # AWX-001.2.2 R08 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.2.2 R08 | Windows host ==='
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
        $SourceCommit = '9886a0c2a6f478a2ee2077f4ac89534ab4225999'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.2.1-R08.ps1'
        $ExpectedSHA256 = '91E05EF47CC77E04263F80B0F7F0112792508CF6FF7CBDBC011757A3D2762DC9'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.2.1-R08-' + [guid]::NewGuid().ToString() + '.ps1'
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

        # 6. Recheck immediately before invocation and pass the local name and execution mode explicitly.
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
        Write-Host "=== END AWX-001.2.2 R08 | Windows host | $status ==="
    }
}
```

### Customer verification instructions

The executable displays OS-V01 through OS-V11 in a consolidated summary. Read HOST READINESS, not merely the outer EXECUTION PASS markers.

| Readiness | Customer action |
|---|---|
| PASS | Proceed to AWX-001.3. |
| FAIL | Correct the reported failed prerequisite and rerun. |
| REVIEW REQUIRED | Resolve the reported uncertainty before continuing. |

OS-V01 verifies local NetBIOS name consistency, not independent physical host identity. The informational message directs the customer to Settings > System > About > Device name to check the intended computer. If it is not the intended host, stop before continuing. No script edit or acknowledgment is required. OS-V02–09 verify required operating system prerequisites. Disabled Hyper-V is a valid fresh-host starting state. A pending servicing restart remains a blocking condition.

**Windows Update (OS-V10):** Advisory only. The script reports visible software updates from the configured update service and attempts to compare the installed build with the highest matching published build. Neither available updates, a newer published build nor an incomplete update query prevents readiness PASS. The scan excludes hidden updates and drivers; it does not establish patch currency or applicability. The customer decides whether and when to install updates using Settings > Windows Update and [Windows 11 release information](https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information). Review security and critical updates promptly under the customer's maintenance policy. No updates are downloaded or installed by this procedure.

For OS-V06 REVIEW REQUIRED, review the applicable [Home and Pro lifecycle](https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro) or [Enterprise and Education lifecycle](https://learn.microsoft.com/en-us/lifecycle/products/windows-11-enterprise-and-education). Resolve required findings before continuing. Lifecycle and build HTML parsing are best-effort. Counts distinguish nine required checks and one advisory; OS-V11 is the aggregate of required checks only.

A terminating error or missing summary is not readiness PASS. No formal customer acceptance declaration is required. Maintenance and restarts require separate authorization; rerun after maintenance. Keep actual output private. The final required customer actions section lists only blocking findings and the rerun instruction. See [implementation history](../history/AWX-Implementation-History.md#2026-12-22--awx-0012-r09-physical-host-review) for the revision rationale.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities) · [Next applicable: AWX-001.3](#awx-0013--host-hardware-health-verification)


## AWX-001.3 — Host hardware health verification

Objective: assess reported host hardware health and identify outstanding findings. Read-only processor, memory, disk, display, event and Hyper-V inventory. Reuse for AWX-001.1 planning; repeat after material maintenance. Collection PASS is not health certification. Disabled Hyper-V is valid; unexpected or pending feature states stop the procedure. No stress test, driver changes, restart or VM changes.

### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Read-only execution mode | Literal Boolean $true by default; $false optionally performs preparation only. Not a machine property. |
| EventLookbackDays | Customer-configured | Integer 1 through 30 days; default 7. Select based on required event review interval, not a discovered property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. The interval determines how far back the System event log is queried; use an unquoted integer. Log retention may limit available records. No edits are required for normal execution. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.3.4 R06](https://github.com/jshealysh/secureheadway-infrastructure/blob/cd19d9debebd239a93d658ccdc38add9f9cf7c4b/documentation/installation/installation-runbook-scripts/AWX-001.3.4-R06.ps1) | `cd19d9debebd239a93d658ccdc38add9f9cf7c4b` | `1612F8CE38F95A85369A9C159C35542E9B128D975AFDEF83CCF0341E9770B23A` |
| [AWX-001.3.3 R06](https://github.com/jshealysh/secureheadway-infrastructure/blob/00b29db66bc50403111c6b147d718fc1ed3e9eb2/documentation/installation/installation-runbook-scripts/AWX-001.3.3-R06.ps1) | `00b29db66bc50403111c6b147d718fc1ed3e9eb2` | `AD5BD05DA1D919997F1B2FB9C38C3AE7DAC9568A10334E64E40A03384A899FA0` |

Exact downloaded bytes are verified; do not re-save.

<a id="awx-00135-r07--customer-caller"></a>

### AWX-001.3.5 R08 — Customer caller

Review both associated files. Copy and run this complete block as published. No edits or separate preparation run are required. The observed NetBIOS name is displayed with instructions to verify the intended host. Required prerequisite, checksum and syntax checks remain mandatory. Only if relevant hardware events are found, the script asks whether all matching events have been investigated and resolved; reply Y only if true, otherwise N or Enter.

```powershell
& {
    # AWX-001.3.5 R08 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.5 R08 | Windows host ==='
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
        $SourceCommit = '00b29db66bc50403111c6b147d718fc1ed3e9eb2'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.3.3-R06.ps1'
        $ExpectedSHA256 = 'AD5BD05DA1D919997F1B2FB9C38C3AE7DAC9568A10334E64E40A03384A899FA0'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.3.3-R06-' + [guid]::NewGuid().ToString() + '.ps1'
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
        Write-Host "=== END AWX-001.3.5 R08 | Windows host | $status ==="
    }
}
```

### Expected results and verification

Default execution displays inventory, HW-H01–08, six primary check counts, HOST READINESS, SCRIPT EXECUTION and outer execution markers. Optional preparation performs integrity and syntax checks without collecting inventory. Missing summary or terminating error is not readiness PASS. Keep actual output private.

### AWX-001.3.7 Independent verification

| ID | Verification criterion |
|---|---|
| HW-H01 | Local NetBIOS name consistency and elevation verified; customer independently reviews intended host |
| HW-H02 | Inventory queries complete |
| HW-H03 | Reported disk and fixed volume health |
| HW-H04 | Reported display device status |
| HW-H05 | Memory and usable storage inventory available; actual workload sizing and placement verified at AWX-001.8 |
| HW-H06 | Relevant System events absent or investigated and resolved in context |
| HW-H07 | No unresolved required findings |
| HW-H08 | Overall hardware prerequisite readiness |

PASS means the stated limited check passed, not comprehensive hardware certification. HW-H07 and HW-H08 are derived gates and excluded from the six primary check counts. Hypervisor-masked virtualization fields are handled at AWX-001.4. Capacity inventory is not proof of adequate workload headroom.

### AWX-001.3.8 Troubleshooting

Follow REQUIRED CUSTOMER ACTIONS. For relevant events, open Event Viewer > Windows Logs > System, filter by the reported providers and IDs for the selected interval, and inspect all matching records, not only the latest 30 displayed. Investigate component identity, recurrence, unexpected shutdowns and any maintenance context. Corrected errors do not identify root cause by themselves. Answer N or press Enter while any unexplained or recurring concern remains. After investigating and resolving all findings, rerun the unchanged caller and answer Y only if all matching events in the reported interval are accounted for; inspect the new output for any new findings before continuing. This is a factual customer confirmation, not formal acceptance or automated diagnosis. Do not clear logs or shorten the interval merely to obtain PASS. No automatic remediation. Optional diagnostics: [Optional Hardware Troubleshooting](#optional-hardware-troubleshooting). Authorize maintenance separately.

### AWX-001.3.9 Verify readiness and continue

Require HOST READINESS: PASS and successful execution markers; otherwise resolve required findings and rerun AWX-001.3.5 R08. Proceed to AWX-001.4 only when ready. No formal customer acceptance declaration required.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities) · [Next applicable: AWX-001.4](AWX-Host-Preparation-Guide.md#awx-0014-r01--hardware-virtualization-verification)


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

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities) · [Next applicable: AWX-001.5](AWX-Host-Preparation-Guide.md#awx-0015-r01--hyper-v-installation-or-verification)



## AWX-001.5 R01 — Hyper-V installation or verification

Target: intended physical Windows host, elevated Windows PowerShell 5.1. Complete AWX-001.2–4 and resolve blocking findings. Confirm physical identity, HTTPS access to GitHub and writable temporary directory. Purpose: establish installed Hyper-V platform and PowerShell management readiness. Official reference: https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/install-hyper-v.

### Installation path selection

Existing installed host: run the read-only caller below directly. Fresh host with Hyper-V disabled: after successful fresh-host AWX-001.4 checks, review Windows Update, restart requirements and workload impact. Obtain explicit authorization for feature installation and separately for restart. Do not use the following command on an existing enabled or pending installation. On the independently confirmed physical host in elevated Windows PowerShell 5.1, only after authorization, run:

```powershell
# Install full Hyper-V and management components without automatic restart.
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All -NoRestart -ErrorAction Stop
```

Review the returned state and RestartNeeded value. Stop on failure or ambiguous state; do not automatically retry. If restart required, save work, shut down affected workloads safely and obtain explicit restart authorization before restarting through Windows. Ensure a planned way to recover host access before restarting. After restart, rerun AWX-001.2 and AWX-001.4, then the AWX-001.5 verification caller below. Continue only after verification PASS. This manual installation path is not runtime validated; do not execute it on the existing reference host. Pending or partially installed features require manual review, not automatic remediation. AWX-001.4 R01 stops when a hypervisor is active but full Hyper-V is disabled. VBS/memory integrity may use the Windows hypervisor independently; document observed feature, physical-host and VBS state for manual review, do not disable VBS, bypass the verifier or infer platform readiness. A qualified supported VBS-enabled fresh-host path is still open. Microsoft: https://learn.microsoft.com/en-us/windows-hardware/design/device-experiences/oem-vbs.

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

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities) · [Next applicable: AWX-001.6](#awx-0016-r02--hyper-v-host-configuration-verification)



<a id="awx-0016-r01--hyper-v-host-configuration-verification"></a>

<a id="awx-0016-r02--hyper-v-host-configuration-verification"></a>

## AWX-001.6 R02 — Hyper-V host configuration verification

Target: independently confirmed physical Windows Hyper-V host, elevated Windows PowerShell 5.1. Complete AWX-001.2–5 and resolve blocking findings. HTTPS access to GitHub and writable temporary directory required. Read-only discovery; no creation, changes or restarts. ComputerName is automatically discovered; ExecutionApproved defaults true, false optionally prepares only. Proposed planning values in executable: 4 vCPU, 12 GiB startup RAM, 8 GiB additional host reserve, 80 GiB OS and unchanged 40 GiB database disk planning value. No fixed VM name is required. These are planning values, not approved provisioning inputs or evidence of end-to-end capacity; AWX-002 and AWX-003 verify the selected VM name and actual allocated resources.

Review default VM/VHD paths and existence, disk/partition/volume mapping, free capacity on each selected volume with overhead, external switch and physical adapter association, MAC allocation range and existing VM adapter MACs, existing VM names and memory/CPU snapshot. Default paths need not be selected; missing defaults require review. Do not pool free space across volumes. A separate virtual disk does not imply separate physical media. Confirm selected storage paths and permissions before provisioning. External switch must exist for this gate; if absent, follow the conditional native creation procedure below before running or rerunning discovery. Adapter status, teaming and actual LAN connectivity require manual review. Local VM MAC inventory does not establish LAN-wide uniqueness; check router reservations and approved inventory before selecting IP/MAC. Startup memory sum is not maximum dynamic memory usage; preserve host overhead and concurrent workload restrictions. No final placement or network identity approval implied by collection PASS.

### Conditional external virtual switch preparation (before AWX-001.6)

Use an existing suitable external switch without changing it. In Hyper-V Manager > Virtual Switch Manager, examine its bound physical NIC, intended LAN/VLAN, management OS sharing and connectivity. The switch name and adapter are customer-specific; do not create or rename a switch merely to match an example.

If no suitable external switch exists, first inspect the host in elevated Windows PowerShell 5.1 (read-only):

```powershell
Get-VMSwitch
Get-NetAdapter -Physical
Get-NetIPConfiguration
Get-NetAdapterBinding -ComponentID vms_pp
Get-VMNetworkAdapter -ManagementOS
```

Confirm a unique switch name, suitable unbound physical adapter with an active link, intended LAN/VLAN, no conflicts with existing switch bindings or NIC teaming, and whether the management OS depends on that adapter. Record the current host management route, IP/gateway, DNS and reachability before the change. If the adapter is bound, the network is managed/teamed or the correct LAN or management route is unclear, stop and obtain network-administrator review. Do not remove, rebind or reconfigure existing switches.

**Separate authorization required:** creating an external switch may temporarily disconnect the host or guests. Have local console or independently verified out-of-band recovery access and an authorized maintenance window; do not perform the adapter binding change from an RDP-only session. With these conditions met, use Hyper-V Manager > Virtual Switch Manager > New virtual network switch > External > Create Virtual Switch. Enter the customer-selected name and choose the confirmed physical adapter. If the host needs that NIC for its management connection, retain **Allow management operating system to share this network adapter**. A dedicated unshared NIC is appropriate only when independent management connectivity has been verified. Review the selection and accept the native network-disruption warning only with authorization.

After creation, rerun the read-only inventory and verify the named switch is External, bound to the intended adapter, with the selected management sharing. Verify restored host management connectivity, intended gateway/LAN reachability and DNS resolution; arrange administrator-controlled recovery if the network is not restored. Do not automate IP/DNS/VLAN/firewall or OPNsense changes, switch removal, adapter rebinding or rollback. Rerun AWX-001.6 below after verification; do not proceed on failure. This new-host creation branch is documented but not yet runtime qualified (AWX-CD-001B). Microsoft reference: https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/create-a-virtual-switch-for-hyper-v-virtual-machines.

### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| AWX-001.6-R02.ps1 | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `67C504392C3295461B36BF0BBA1A779D8D9F31409FC5BBE6C77EAFA748A97CE5` |
| AWX-001.6.1-R02.ps1 | `fa00cad1b36379960307da782c86a34438e5adab` | `EC3F1E8B7F505C69F92B8E40ECC0AB0A87D4E4E2EC50C37CF9CAA653517DD437` |

<a id="awx-00162-r01--customer-caller"></a>

### AWX-001.6.2 R02 — Customer caller

Copy and execute the complete block as published; no edits or separate preparation run required. Keep release metadata unchanged.

```powershell
& {
    # AWX-001.6.2 R02 - Customer caller for the verified invocation.
    # Run locally in elevated Windows PowerShell 5.1 on the physical host.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.6.2 R02 | Windows host ==='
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
        $SourceCommit = 'fa00cad1b36379960307da782c86a34438e5adab'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.6.1-R02.ps1'
        $ExpectedSHA256 = 'EC3F1E8B7F505C69F92B8E40ECC0AB0A87D4E4E2EC50C37CF9CAA653517DD437'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 4. Download exact bytes to a unique temporary file, without editing.
        $InvocationPath = Join-Path $env:TEMP (
            'AWX-001.6.1-R02-' + [guid]::NewGuid().ToString() + '.ps1'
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
        Write-Host "=== END AWX-001.6.2 R02 | Windows host | $status ==="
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
| HC-V05 | Existing VM name and adapter MAC inventory reviewed; actual selected name validated in AWX-002 and AWX-003 |
| HC-V06 | Current CPU/RAM snapshot, necessary host floors (4 logical processors, 9 GiB available including minimum reserve), recommendation warning and concurrent workload restrictions reviewed |
| HC-V07 | Final placement, network identity and resource approval explicitly tracked before provisioning |

Expected executable PASS and both outer EXECUTION PASS markers; review all actual observations. Collection PASS is not final provisioning readiness. Stop on failure. Keep actual inventory private. Historical R01 existing-host runtime verified; R02 clean-host execution, final placement and negative-path validation pending.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities) · [Next: review AWX-001.7 results and plan in AWX-001.8](AWX-Host-Preparation-Guide.md#awx-0018--final-host-preparation-and-configuration-planning)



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

Complete AWX-001.1–001.6 using the applicable host paths. Review the actual outputs, not just the outer PASS markers. Confirm the intended physical host, supported Windows edition, active Hyper-V and management tools, absence of reported pending restart indicators, healthy reported storage, adequate resources, available external switch and existing VM inventory. Select and verify an unused customer VM name during configuration and provisioning. Review hardware event findings if applicable. AWX-001.7 is internal publication/evidence review; customers need not reproduce it. If a required check fails, return to that procedure and resolve the cause before continuing. A successful inventory query is not proof of hardware stability. Unresolved instability or unexplained recurring critical errors that could affect installation require investigation; do not proceed with a known blocking issue. Refresh AWX-001.6 if hardware, VM inventory or workload state changes.

### AWX-001.8.2 — Determine CPU and memory allocation

Use Logical processors, Installed RAM GiB, Available RAM GiB and the existing VM inventory from AWX-001.6. The recommended starting configuration for a small local AWX controller is 4 vCPU and 12 GiB static memory, not a production sizing guarantee. The existing full AWX application requires at least four processors and 8 GiB guest-visible memory. An allocation below 8 GiB cannot meet that memory threshold; 8 GiB configured is not guaranteed to be usable guest memory. AWX-003V verifies actual guest CPU, MemTotal and available root space. 12 GiB is a recommendation, not a minimum. Select resources based on expected concurrent jobs, execution environments, database activity and other host workloads. Do not allocate more vCPUs to the new VM than available logical processors; assess concurrent CPU demand separately because logical processor count alone does not guarantee performance.

Calculate estimated remaining available memory = currently available RAM minus proposed AWX startup RAM. Example: 48 GiB available minus 12 GiB = 36 GiB before additional VM overhead and future workload growth. Choose a reserve for Windows, Hyper-V overhead and expected workload growth; for illustration, a further 8 GiB reserve leaves 28 GiB for additional demand. The 8 GiB additional reserve is a recommendation, not a prescribed minimum; the existing configurable lower bound is 1 GiB. For a separate concurrent-startup budget, add the startup memory of all VMs you intend to run together (including AWX) and allow for host memory and overhead; account for dynamic-memory maximums or realistic peak demand. Do not subtract already running VM allocations twice from current available memory. If the combined budget exceeds installed memory or the current available memory cannot accommodate AWX plus reserve, reduce concurrency, free resources or increase capacity before provisioning. Record practical workload restrictions in your local notes. Recheck capacity immediately before starting the new VM.

### AWX-001.8.3 — Determine storage capacity and placement

Use Get-Disk, Get-Partition and Get-Volume results already collected by AWX-001.6. Match DiskNumber to the partition DriveLetter and then the volume FreeGiB. Two drive letters do not necessarily represent separate physical disks. Select healthy online storage accessible to Hyper-V. Use 80 GiB OS and 40 GiB database VHDX as reference capacities. Allow for VM configuration, runtime files, installation media, checkpoints if any, growth and other workloads. Budget full configured disk capacity even for dynamically expanding VHDX. If both disks use one volume, budget at least 120 GiB plus overhead and reserve on that volume; if separate, budget 80 and 40 GiB plus respective overhead and reserve. Separate physical drives are optional and do not provide redundancy or backup.

In File Explorer inspect the selected parent directories, existing VM folders and free space. In Hyper-V Manager inspect Hyper-V Settings > Virtual Hard Disks and Virtual Machines for defaults; you may choose other suitable locations. Example paths only: C:\Hyper-V\VMs\ubuntu-awx-02, C:\Hyper-V\Disks\ubuntu-awx-02-os.vhdx and E:\Hyper-V\Disks\ubuntu-awx-02-db.vhdx. Select distinct absolute paths, ensure intended parent storage is accessible to the host and Hyper-V service, and ensure no existing VM or VHDX will be overwritten. Do not create directories or change permissions here; R10 creates missing storage parents after confirmation, and actual access and collision checks belong to provisioning. If capacity or access is uncertain, choose another location or resolve the issue before provisioning. Attach only the OS disk during Ubuntu installation; the database disk is attached later in AWX-004.

### AWX-001.8.4 — Select the external virtual switch

Review the switch and physical adapter inventory from AWX-001.6. In Hyper-V Manager select the host > Virtual Switch Manager, inspect the existing external switch and its bound physical adapter. Select an external switch connected to the intended local network, with an active physical link and appropriate network access. Do not select Default Switch, private or internal switches for this reference direct-LAN design. Verify the intended LAN/VLAN with the network administrator or router configuration; adapter link status alone does not establish LAN reachability. If no suitable external switch exists, return to the conditional AWX-001.6 preparation procedure, obtain separate authorization and verify network connectivity before continuing. Do not modify an existing switch merely to install AWX. The AWX controller is local and does not require OPNsense or membership in the target Kubernetes cluster.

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
| vCPU / startup RAM | 4 / 12 GiB static recommended; 4 CPU minimum and actual guest-visible memory gate; section 8.2 |
| OS / database disk | 80 / 40 GiB VHDX; section 8.3 |
| VM directory / OS VHDX / database VHDX | Distinct absolute paths; section 8.3 |
| Automatic checkpoints | Disabled for reference design; not a backup substitute |
| External switch | Exact selected switch name; section 8.4 |
| IPv4 / prefix / gateway / DNS | Section 8.5 |
| Static MAC | Section 8.5 |
| Ubuntu media / installation account / SSH public key | Determine in AWX-002; never publish passwords or private keys |

### AWX-001.8.7 — Verify readiness and continue

Continue to AWX-002 when required host checks pass, no unresolved blocking hardware issue exists, CPU/memory/storage planning is feasible, a suitable external switch is identified, and network configuration values can be established safely. Complete and verify IP, prefix, gateway, DNS and any other seed inputs before generating the NoCloud seed; confirm MAC, final paths, capacity, target identity and collision checks before VM provisioning. If a required value is unknown, resolve it before the dependent task. If host configuration changes, repeat the relevant read-only verification. No formal customer milestone acceptance is required. Next: AWX-002 — Ubuntu ISO and NoCloud seed. Do not create or start the VM yet.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities) · [Next after PASS: AWX-002](AWX-Installation-Runbook.md#4-prepare-ubuntu-installation-artifacts-awx-002)




## Optional Hardware Troubleshooting

### Customer hardware verification guidance

These procedures are read-only and intended for customer use. Confirm the intended physical host and use the current caller; no manual IP or name entry. Review the current applicable inventory results first, or complete [AWX-001.3](#awx-0013--host-hardware-health-verification) if they are unavailable. Use the optional event investigation only when needed. Review Windows edition, virtualization, available memory, disk capacity and reported device health against planned workloads. A running hypervisor can mask firmware capability fields. A collection PASS is not a hardware health certification. Historical events require context; unresolved instability should block dependent installation. Keep actual customer outputs and troubleshooting history private. Do not publish unique device identifiers, event counts or customer-specific incident details. The current corrected revisions passed existing-host runtime validation; fresh-host and negative-path coverage remain outstanding.

### AWX-001.1.1 R03 — Hardware event investigation

Status: existing-host runtime verified; current read-only caller defaults to execution. Optional read-only diagnostic after inventory, included in planned validation. Requires System event access and PnpDevice cmdlets. Review event time bounds, PCI identifiers and recurrence; root port identity does not prove downstream cause. No hardware stability certification, changes or restart.

#### Parameter acquisition and approval

Target: intended physical Windows host, elevated Windows PowerShell 5.1, HTTPS access to GitHub and writable temporary directory. Independently confirm the physical machine using approved inventory and Windows Settings > System > About before running the caller. No existing AWX VM required.

| Parameter | Classification | Acquisition and validation |
|---|---|---|
| ComputerName | Automatically discovered | Caller reads $env:COMPUTERNAME; nonblank and matches local name in both associated scripts. |
| ExecutionApproved | Read-only execution mode | Literal Boolean $true by default; $false optionally performs preparation only. Not a machine property. |
| LookbackDays | Customer-configured | Integer 1 through 30 days; default 7. Select based on required event review interval, not a discovered property. |

To inspect the automatically discovered value manually, use `$env:COMPUTERNAME` on the physical host. Example output: HYPERV-HOST01. No need to copy this value into the caller. Name consistency is not independent target proof. Do not use an IP, FQDN or VM name. No host IP parameter is required. The interval is measured in elapsed 24-hour days in UTC and determines how far back the System event log is queried; use an unquoted integer. Log retention may limit available records. Only edit the customer configuration values. Publisher-controlled commits, paths and digests must remain unchanged. Temporary filenames are generated automatically.

#### Immutable associated files

| File | Commit | SHA-256 |
|---|---|---|
| [AWX-001.1.1 R03](https://github.com/jshealysh/secureheadway-infrastructure/blob/7095bee890491a9787806aa3aeb96a5463f66ccc/documentation/installation/hardware-verification-scripts/AWX-001.1.1-R03.ps1) | `7095bee890491a9787806aa3aeb96a5463f66ccc` | `3B9F109C68545072CD4B6FD771DA7559B206198594AF411AB21D744AF6871AAE` |
| [AWX-001.1.1.1 R02](https://github.com/jshealysh/secureheadway-infrastructure/blob/15fae955beda50addfe3f7ec60ec5e4aac32e090/documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R02.ps1) | `15fae955beda50addfe3f7ec60ec5e4aac32e090` | `038C1256FE39ACC9EB05D97EAD851128992FD610CD3A48EA49A54AF32A394784` |

Historical source: [R01 procedure](https://github.com/jshealysh/secureheadway-infrastructure/blob/e8629ac05f937e518fd4b275cabed01474e0436f/documentation/installation/AWX-Hardware-Verification.md). Do not execute historical revisions. Exact downloaded bytes are verified; do not re-save.

#### AWX-001.1.1.2 R04 — Customer caller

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

#### Expected results and verification

Optional preparation: caller and invocation BEGIN/END PREPARATION PASS, both digests and syntax checks PASS, executable execution NOT PERFORMED, no AWX-001.1.1 R03 child BEGIN. Default execution: perform all checks; child BEGIN/END PASS, caller and invocation EXECUTION PASS. Review actual child outputs; outer markers alone do not establish acceptance. Stop on any failure, unexpected result or unresolved readiness concern. Keep actual outputs, discovered name, approved inputs and execution evidence private. Published revisions, source commits and digests are public metadata. No automatic remediation or execution policy bypass. Existing-host runtime verified; fresh-host and negative paths remain pending.

### Diagnostic acceptance

Review the required inventory criteria in [AWX-001.3](#awx-0013--host-hardware-health-verification). Diagnostic criteria: HW-V01 intended target; HW-V02 successful event retrieval; HW-V03 first/last WHEA timestamps; HW-V04 WHEA distribution by date; HW-V05 reported PCIe identifiers; HW-V06 correlation with installed hardware (qualified); HW-V07 unexpected restart timestamps; HW-V08 recurrence after correction (qualified if correction boundary unknown); HW-V09 overall administrator readiness disposition. These reconcile the historical descriptions; exact original repository wording remains unconfirmed. Empty event results are valid if query succeeds; record not applicable timing/grouping where appropriate. Root port correlation is not root cause. Stop on unresolved blocking issues. Conditional acceptance requires documented restrictions. Review both outer markers and child results; terminating error propagation is relied upon, negative-path testing remains pending.


## Internal verification and historical records

These records preserve the implementation and publication history. They are not additional customer execution or approval requirements.

## Governing requirements and historical traceability

Use the complete current read-only caller as published, with Boolean true. Preparation-only mode (false) is optional; no separate preparation run or execution authorization is required. Configuration-changing procedures retain explicit authorization. Standalone invocation and executable files are pinned and verified; do not edit downloaded bytes. Automatically discovered values are consistency checks, not independent target proof. No common execution framework or Ansible dependency. See [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md), [Documentation Framework](../framework/Documentation-Framework-Design.md), [verification](../../verification/AWX-Clean-Rebuild-Verification.md) and [validation register](../../verification/Clean-Rebuild-Validation-Register.md). DOC-SEP-001–074 remain traceable; standalone architecture supersedes embedded executable extraction. [Historical document at accepted baseline](https://github.com/jshealysh/secureheadway-infrastructure/blob/38d071e922dd8a7edafca481faa732640535e962/documentation/installation/AWX-Installation-Runbook.md) preserves prior decisions and acceptance records; do not execute historical procedures. Fresh-host and negative-path coverage remain outstanding. No private host details belong in public evidence.


## AWX-001.7 — Cumulative independent verification

2026-12-07: six current customer callers and twelve associated standalone scripts reviewed. All twelve current standalone files matched their immutable pinned versions in content and Git blob; SHA-256 recalculated from ASCII content and matched all twelve pins. Six caller defaults true and BEGIN identifiers reviewed. Existing-host runtime evidence previously reviewed and recorded in Current State Index. No repeat execution required for this scoped review. CIV-01–03 PASS; CIV-04 current status reconciliation; CIV-05 qualified PASS subject to conditional hardware readiness and concurrent workload restrictions; CIV-06 outstanding requirements tracked; CIV-07 qualified (new records sanitized, historical disclosure/private archive review outstanding); CIV-08 ready for formal conditional host acceptance review, not provisioning approval. Fresh-host and negative-path testing, final storage/network/resource decisions, physical identity and LAN uniqueness confirmation before provisioning remain required as applicable. No clean rebuild requirement closed. Internal project AWX-001 accepted on 2026-12-07 for the existing host and customer documentation, subject to conditional readiness and workload restrictions; customers follow AWX-001.8 without formal milestone acceptance. No infrastructure changes.



### Hardware investigation — governing requirements and historical traceability

Use the complete current read-only caller as published, with Boolean true. Preparation-only mode (false) is optional; no separate preparation run or execution authorization is required. Configuration-changing procedures retain explicit authorization. Standalone invocation and executable files are pinned and verified; do not edit downloaded bytes. Automatically discovered values are consistency checks, not independent target proof. No common execution framework or Ansible dependency. See [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md), [Documentation Framework](../framework/Documentation-Framework-Design.md), [verification](../../verification/AWX-Clean-Rebuild-Verification.md) and [validation register](../../verification/Clean-Rebuild-Validation-Register.md). DOC-SEP-001–074 remain traceable; standalone architecture supersedes embedded executable extraction. [Historical document at accepted baseline](https://github.com/jshealysh/secureheadway-infrastructure/blob/38d071e922dd8a7edafca481faa732640535e962/documentation/installation/AWX-Hardware-Verification.md) preserves prior decisions and acceptance records; do not execute historical procedures. Fresh-host and negative-path coverage remain outstanding. No private host details belong in public evidence.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-001 activity list](AWX-Installation-Runbook.md#32-host-preparation-activities) · [Next after PASS: AWX-002](AWX-Installation-Runbook.md#4-prepare-ubuntu-installation-artifacts-awx-002)
