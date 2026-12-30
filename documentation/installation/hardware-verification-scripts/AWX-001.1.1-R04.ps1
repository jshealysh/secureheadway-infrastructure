[CmdletBinding()]
param (
    # Observed local NetBIOS name; not independent target proof.
    [string]$ComputerName = '',
    # Customer-selected bounded event review period, in days.
    $LookbackDays = 7
)

& {
    # AWX-001.1.1 R04 - Historical hardware event investigation.
    # Run on the physical Windows Hyper-V host in elevated PowerShell.
    # Purpose: identify event timing and reported PCIe identifiers.
    # No drivers, devices, logs, services or VM settings are modified.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.1.1 R04 | Hyper-V host ==='
    try {
        # SECTION 1 - Confirm identity and privileges before collecting data.
        # An inventory error or unexpected target must stop the procedure.
        # Require Windows PowerShell Desktop 5.1 or later before collecting data.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Windows PowerShell 5.1 or later (Desktop edition) required.'
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        # Validate observed name and bounded integer interval without prompting.
        if ([string]::IsNullOrWhiteSpace($ComputerName) -or $ComputerName -ne $env:COMPUTERNAME) {
            throw 'Missing or inconsistent local computer name.'
        }
        if ($LookbackDays -isnot [int] -or $LookbackDays -lt 1 -or $LookbackDays -gt 30) {
            throw 'Lookback must be an integer from 1 through 30 days.'
        }
        Write-Host "Observed computer name: $ComputerName"
        Write-Host "Event lookback days: $LookbackDays"
        Write-Host 'Target and elevation: PASS'
        # Use one fixed UTC interval of elapsed 24-hour days for both providers.
        $end = [DateTime]::UtcNow
        $start = $end.AddDays(-$LookbackDays)
        Write-Host ("Window UTC: {0:o} through {1:o}" -f $start.ToUniversalTime(), $end.ToUniversalTime())

        # SECTION 2 - Collect specific event types from the System log.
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
        # SECTION 3 - Report counts, date distribution and exact time bounds.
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
        # SECTION 4 - Extract only named PCIe fields from event XML.
        # Field availability varies by provider schema. Missing fields remain
        # blank rather than being guessed. Do not emit raw event payloads.
        $fields = @('ErrorSource','PortType','Segment','Bus','Device','Function',
            'SecondaryBus','SecondaryDevice','SecondaryFunction','VendorID','DeviceID',
            'ClassCode','PrimaryDeviceName','SecondaryDeviceName')
        # Use XML DOM methods rather than PowerShell's XML-adapted properties:
        # an empty Data element has no #text member under StrictMode.
        # SelectNodes returns an empty list if EventData or Data is absent.
        # Read only the approved named fields; missing fields remain blank.
        function Get-WheaEventData {
            param([xml]$EventXml, [string[]]$Fields)
            $data = @{}
            foreach ($node in $EventXml.SelectNodes("/*[local-name()='Event']/*[local-name()='EventData']/*[local-name()='Data']")) {
                $name = $node.GetAttribute('Name')
                if ($name -in $Fields) {
                    $data[$name] = [string]$node.InnerText
                }
            }
            return $data
        }
        $rows = @(foreach ($event in $whea) {
            [xml]$xml = $event.ToXml()
            $data = Get-WheaEventData -EventXml $xml -Fields $fields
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
        # SECTION 5 - Inventory present PCI devices for manual correlation.
        # Device instance IDs may identify private hardware.
        # Review locally and redact unique identifiers before publication.
        Get-PnpDevice -PresentOnly | Where-Object InstanceId -like 'PCI\*' |
            Select-Object Class,FriendlyName,Status,InstanceId |
            Format-List | Out-Host
        # SECTION 6 - List unexpected restart records for timing correlation.
        # Event 41 records detection at restart, not necessarily crash time.
        $power | Sort-Object TimeCreated | Select-Object @{
            n='UTC';e={$_.TimeCreated.ToUniversalTime().ToString('o')}
        },Id | Format-Table -AutoSize | Out-Host
        # PASS means collection completed, not that hardware is healthy.
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-001.1.1 R04 | Hyper-V host | $status ==="
    }
}
