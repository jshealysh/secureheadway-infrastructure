# AWX Hardware Verification

Customer-facing prerequisite guide. No existing AWX VM is required. Run on the intended physical Windows host, not inside a guest. These procedures are read-only. Configure the host IPv4 placeholder, review and hash the resulting script before execution. Initial inventory is required; event investigation is optional. Do not publish private outputs.

## Customer hardware verification guidance

These procedures are read-only and intended for customer use. Replace the host IPv4 placeholder with an address assigned to the intended physical host before approving and hashing the customer-specific script. Run the initial inventory first. Use the optional event investigation only when needed. Review Windows edition, virtualization, available memory, disk capacity and reported device health against planned workloads. A running hypervisor can mask firmware capability fields. A collection PASS is not a hardware health certification. Historical events require context; unresolved instability should block dependent installation. Keep actual customer outputs and troubleshooting history private. Do not publish unique device identifiers, event counts or customer-specific incident details. The scripts below are customer-adapted revisions of the research procedures, not claims of exact executed bytes.

## Required inventory — authoritative location

The required inventory and its preparation/execution wrappers are now in [AWX-Installation-Runbook.md, AWX-001.3](AWX-Installation-Runbook.md#awx-0013--host-hardware-health-verification), relocation commit 952d457d67945b17425323e2bf1e5eeb6c1ea623. Reuse for AWX-001.1 planning. Prior guide revisions are historical, not competing executable authorities. Inventory body preserved exactly; supporting generic wrappers pending runtime validation.

## AWX-001.1.1 R01 — Hardware event investigation

Optional customer diagnostic procedure for investigating historical corrected hardware errors and unexpected restarts. Run only when initial inventory indicates further investigation is useful. Target the customer's physical Hyper-V host using elevated Windows PowerShell. No changes or restart. Requires event log access and PnpDevice cmdlets. Static review only; runtime validation and execution approval are separate. Capture the extracted script checksum before execution. Keep actual event records and unique device identifiers private.

```powershell
& {
    # AWX-001.1.1 R01 — Historical hardware event investigation.
    # Run on the physical Windows Hyper-V host in elevated PowerShell.
    # Purpose: identify event timing and reported PCIe identifiers.
    # No drivers, devices, logs, services or VM settings are modified.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    $ExpectedHostIP = 'REPLACE_WITH_HOST_IPV4'
    $LookbackDays = 7
    Write-Host '=== BEGIN AWX-001.1.1 R01 | Hyper-V host ==='
    try {
        # SECTION 1 — Confirm identity and privileges before collecting data.
        # An inventory error or unexpected target must stop the procedure.
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        if (-not (Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object IPAddress -eq $ExpectedHostIP)) {
            throw 'Unexpected host identity.'
        }
        Write-Host 'Target and elevation: PASS'
        # Use one fixed collection interval for both event providers.
        $end = Get-Date
        $start = $end.AddDays(-$LookbackDays)
        Write-Host ("Window UTC: {0:o} through {1:o}" -f $start.ToUniversalTime(), $end.ToUniversalTime())

        # SECTION 2 — Collect specific event types from the System log.
        # NoMatchingEventsFound means an empty result, not a query failure.
        # All other errors terminate the investigation.
        function Read-HardwareEvents {
            param([string]$Provider, [int]$EventId)
            $queryErrors = @()
            $records = @(Get-WinEvent -FilterHashtable @{
                LogName='System'; ProviderName=$Provider; Id=$EventId
                StartTime=$start; EndTime=$end
            } -ErrorAction SilentlyContinue -ErrorVariable queryErrors)
            if (@($queryErrors | Where-Object {
                $_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*'
            }).Count -gt 0) {
                throw "Event query failed: $Provider / $EventId"
            }
            $records
        }
        $whea = @(Read-HardwareEvents 'Microsoft-Windows-WHEA-Logger' 17)
        $power = @(Read-HardwareEvents 'Microsoft-Windows-Kernel-Power' 41)
        # SECTION 3 — Report counts, date distribution and exact time bounds.
        # UTC avoids ambiguity caused by local time zones or daylight saving.
        foreach ($group in @(@{Name='WHEA 17'; Records=$whea}, @{Name='Kernel-Power 41'; Records=$power})) {
            Write-Host ("{0}: {1} records" -f $group.Name,$group.Records.Count)
            if ($group.Records.Count -gt 0) {
                $ordered = @($group.Records | Sort-Object TimeCreated)
                Write-Host ("First UTC: {0:o}" -f $ordered[0].TimeCreated.ToUniversalTime())
                Write-Host ("Last UTC: {0:o}" -f $ordered[-1].TimeCreated.ToUniversalTime())
                $ordered | Group-Object {$_.TimeCreated.ToUniversalTime().ToString('yyyy-MM-dd')} |
                    Select-Object Name,Count | Format-Table -AutoSize | Out-Host
            }
        }
        # SECTION 4 — Extract only named PCIe fields from event XML.
        # Field availability varies by provider schema. Missing fields remain
        # blank rather than being guessed. Do not emit raw event payloads.
        $fields = @('ErrorSource','PortType','Segment','Bus','Device','Function',
            'SecondaryBus','SecondaryDevice','SecondaryFunction','VendorID','DeviceID',
            'ClassCode','PrimaryDeviceName','SecondaryDeviceName')
        $rows = @(foreach ($event in $whea) {
            [xml]$xml = $event.ToXml()
            $data = @{}
            foreach ($node in $xml.Event.EventData.Data) {
                $data[[string]$node.Name] = [string]$node.'#text'
            }
            $row = [ordered]@{UTC=$event.TimeCreated.ToUniversalTime().ToString('o')}
            foreach ($field in $fields) { $row[$field] = $data[$field] }
            [pscustomobject]$row
        })
        # Group identical reported hardware identifiers, not timestamps.
        # A root port identifier does not prove which downstream device failed.
        $rows | Group-Object -Property $fields | ForEach-Object {
            $first = $_.Group[0]
            $summary = [ordered]@{Count=$_.Count}
            foreach ($field in $fields) { $summary[$field] = $first.$field }
            [pscustomobject]$summary
        } | Format-List | Out-Host
        # SECTION 5 — Inventory present PCI devices for manual correlation.
        # Instance IDs and location paths may identify private hardware.
        # Review locally and redact unique identifiers before publication.
        Get-PnpDevice -PresentOnly | Where-Object InstanceId -like 'PCI\*' |
            Select-Object Class,FriendlyName,Status,InstanceId |
            Format-List | Out-Host
        # SECTION 6 — List unexpected restart records for timing correlation.
        # Event 41 records detection at restart, not necessarily crash time.
        $power | Sort-Object TimeCreated | Select-Object @{
            n='UTC';e={$_.TimeCreated.ToUniversalTime().ToString('o')}
        },Id | Format-Table -AutoSize | Out-Host
        # PASS means collection completed, not that hardware is healthy.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1.1 R01 | Hyper-V host | $status ==="
    }
}
```

Expected: collection PASS or terminating FAIL. Independently assess event time bounds, reported PCI identifiers, possible device correlation and recurrence after any customer-confirmed corrective action. No event or device status proves hardware stability; no root cause inferred from root-port identity alone. Stop dependent work on unresolved readiness concerns.

## AWX-001.3 — Host hardware health verification (proposed review procedure)

Reuse AWX-001.1 inventory when sufficiently recent and repeat it after material host maintenance or configuration changes. No existing VM required. Optional AWX-001.1.1 is only for investigation when warranted. Run elevated Windows PowerShell on the intended physical host; configure and approve customer-specific IP, extract and hash exact configured script before execution. No hardware stress tests, driver changes, restarts or VM changes authorized.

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
