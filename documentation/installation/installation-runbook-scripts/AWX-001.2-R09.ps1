[CmdletBinding()]
param ([string]$ComputerName = '')

# AWX-001.2 R09 - Read-only prerequisite assessment.
# R09 correction: remove manual HostConfirmed input; report physical-host review separately.
# R08 correction retained: Windows Update availability and scan uncertainty are advisory.
# The customer decides when to apply updates; retain mandatory restart and lifecycle checks.
# See documentation/history/AWX-Implementation-History.md (AWX-001.2 R09).
# Online queries may refresh Windows Update scan metadata; no installation,
# download of update payloads, policy changes or restart is requested.
$ErrorActionPreference = 'Stop'
$status = 'FAIL'
$checks = [ordered]@{}
function Record-Check($id,$state,$detail) {
    $checks[$id] = [pscustomobject]@{ State=$state; Detail=$detail }
}
Write-Host '=== BEGIN AWX-001.2 R09 | Windows host ==='
try {
    # Guard execution before querying the host.
    if ([string]::IsNullOrWhiteSpace($ComputerName) -or $ComputerName -ne $env:COMPUTERNAME) {
        throw 'Unexpected Windows host computer name.'
    }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Run Windows PowerShell as Administrator.'
    }
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion -lt [version]'5.1') {
        throw 'Use Windows PowerShell 5.1.'
    }
    # Local name consistency is mandatory; independent physical identity is not inferred.
    Record-Check OS-V01 PASS "Local NetBIOS name consistency: $ComputerName."
    Write-Host "INFORMATION - Verify the intended physical host in Settings > System > About > Device name. Compare it with the observed NetBIOS name ($ComputerName) and your inventory. If this is not the intended computer, stop before continuing. No script changes or acknowledgment required."
    Record-Check OS-V02 PASS 'Administrative privileges.'
    Record-Check OS-V03 PASS 'Windows PowerShell compatibility.'

    $os = Get-CimInstance Win32_OperatingSystem
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $build = "$($os.BuildNumber).$($cv.UBR)"
    Write-Host "Computer name: $ComputerName"
    Write-Host "Operating system: $($os.Caption)"
    Write-Host "Edition: $($cv.EditionID)"
    Write-Host "Release: $($cv.DisplayVersion)"
    Write-Host "Installed build: $build"
    if ($os.ProductType -eq 1 -and [int]$os.BuildNumber -ge 22000) { Record-Check OS-V04 PASS 'Windows 11 workstation family.' }
    else { Record-Check OS-V04 FAIL 'Use an in-scope Windows 11 workstation.' }
    if ($cv.EditionID -in @('Professional','Enterprise')) { Record-Check OS-V05 PASS 'Supported guide edition.' }
    else { Record-Check OS-V05 FAIL 'Use Windows 11 Pro or Enterprise.' }

    # Microsoft lifecycle pages expose version and retirement date in HTML tables.
    # Treat any missing, ambiguous or unparseable row as REVIEW REQUIRED.
    $lifecycle = if ($cv.EditionID -eq 'Enterprise') {
        'https://learn.microsoft.com/en-us/lifecycle/products/windows-11-enterprise-and-education'
    } else { 'https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro' }
    $releaseUrl = 'https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information'
    $latestBuild = $null
    if ($checks['OS-V04'].State -eq 'PASS' -and $checks['OS-V05'].State -eq 'PASS') {
        try {
            $page = Invoke-WebRequest -Uri $lifecycle -UseBasicParsing -TimeoutSec 45
            $version = [regex]::Escape([string]$cv.DisplayVersion)
            if ([string]::IsNullOrWhiteSpace($cv.DisplayVersion)) { throw 'Missing release.' }
            $rows = @([regex]::Matches($page.Content,'(?is)<tr\b[^>]*>.*?</tr>') | Where-Object {
                $_.Value -match "(?is)<td\b[^>]*>\s*(?:Version\s+)?$version\s*</td>"
            })
            if ($rows.Count -ne 1) { throw 'Lifecycle row missing or ambiguous.' }
            $cells = @([regex]::Matches($rows[0].Value,'(?is)<td\b[^>]*>(.*?)</td>') | ForEach-Object {
                [Net.WebUtility]::HtmlDecode(($_.Groups[1].Value -replace '<[^>]+>','')).Trim()
            })
            if ($cells.Count -ne 3) { throw 'Unexpected lifecycle table structure.' }
            $end = [DateTimeOffset]::Parse($cells[2],[Globalization.CultureInfo]::InvariantCulture)
            if ($end.UtcDateTime -gt [DateTime]::UtcNow) { Record-Check OS-V06 PASS "Microsoft lifecycle end: $end" }
            else { Record-Check OS-V06 FAIL "Microsoft lifecycle ended: $end. Upgrade to a supported release." }
        } catch { Record-Check OS-V06 'REVIEW REQUIRED' "Lifecycle could not be verified: $($_.Exception.Message). Review $lifecycle." }
    } else { Record-Check OS-V06 'REVIEW REQUIRED' 'Resolve OS family and edition first.' }

    $cpu = @(Get-CimInstance Win32_Processor)
    if ($cpu.Count -gt 0 -and @($cpu | Where-Object Architecture -ne 9).Count -eq 0 -and [Environment]::Is64BitOperatingSystem) {
        Record-Check OS-V07 PASS 'x86-64 architecture.'
    } else { Record-Check OS-V07 FAIL 'An x86-64 Windows host is required.' }
    $feature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
    if ([string]$feature.State -in @('Enabled','Disabled')) { Record-Check OS-V08 PASS "Hyper-V state: $($feature.State)." }
    else { Record-Check OS-V08 FAIL "Unexpected Hyper-V state: $($feature.State). Resolve before proceeding." }
    $cbs = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
    $wu = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
    if ($cbs -or $wu) { Record-Check OS-V09 FAIL "Restart indicated (CBS=$cbs; WU=$wu). Review and restart separately." }
    else { Record-Check OS-V09 PASS 'Neither checked servicing restart indicator is present.' }

    # Windows Update reporting is advisory only. Search the configured service
    # without changing its selection. Never install updates or infer applicability
    # solely from the highest published build. Independent queries may fail.
    $updateSummary = 'Configured-service update scan not completed.'
    $buildSummary = 'Published build comparison not completed.'
    try {
        $session = New-Object -ComObject Microsoft.Update.Session
        $searcher = $session.CreateUpdateSearcher()
        $searcher.Online = $true
        $result = $searcher.Search("IsInstalled=0 and Type='Software' and IsHidden=0")
        if ([int]$result.ResultCode -ne 2) { throw "Update search result code: $($result.ResultCode)." }
        $count = 0
        foreach ($update in $result.Updates) {
            $count++
            $categories = @($update.Categories | ForEach-Object { $_.CategoryID })
            $security = $categories -contains '0fa1201d-4330-4fa8-8ae9-b877473b6441'
            $critical = $categories -contains 'e6cf1350-c01b-414d-a61f-263d14d133b4'
            $labels = @()
            if ($security) { $labels += 'Security classification' }
            if ($critical) { $labels += 'Critical classification' }
            if ($update.BrowseOnly -eq $true) { $labels += 'Optional metadata' }
            if ($labels.Count -eq 0) { $labels += 'Other or unclassified' }
            Write-Host "ADVISORY - $($labels -join ', '): $($update.Title)"
        }
        $updateSummary = "Visible software updates in configured service: $count."
    } catch {
        $updateSummary = "Configured-service update scan incomplete: $($_.Exception.Message)."
    }
    try {
        $page = Invoke-WebRequest -Uri $releaseUrl -UseBasicParsing -TimeoutSec 45
        $family = [regex]::Escape([string]$os.BuildNumber)
        $matches = @([regex]::Matches($page.Content,"(?i)\b$family\.(\d+)\b") | ForEach-Object { [int]$_.Groups[1].Value })
        if ($matches.Count -eq 0) { throw 'Installed build family not found in Microsoft release information.' }
        $latestBuild = ($matches | Measure-Object -Maximum).Maximum
        $publishedBuild = "$($os.BuildNumber).$latestBuild"
        if ([int]$cv.UBR -lt $latestBuild) {
            $buildSummary = "Installed build $build; Microsoft lists newer build $publishedBuild for this build family. Applicability is not established."
        } else {
            $buildSummary = "Installed build $build meets or exceeds highest matching published build $publishedBuild. Patch currency is not established."
        }
    } catch {
        $buildSummary = "Published build comparison incomplete: $($_.Exception.Message)."
    }
    Record-Check OS-V10 ADVISORY "$updateSummary $buildSummary Windows Update decisions remain with the customer. Review Settings > Windows Update separately."

    # Only required checks determine readiness. OS-V10 is advisory even if a query fails.
    $states = @($checks.Values | ForEach-Object State)
    $requiredStates = @($checks.Keys | Where-Object { $_ -ne 'OS-V10' } | ForEach-Object { $checks[$_].State })
    $ready = if ($requiredStates -contains 'FAIL') { 'FAIL' } elseif ($requiredStates -contains 'REVIEW REQUIRED') { 'REVIEW REQUIRED' } else { 'PASS' }
    Record-Check OS-V11 $ready 'Overall host prerequisite assessment.'
    Write-Host '=== WINDOWS HOST PREREQUISITE VERIFICATION ==='
    foreach ($id in $checks.Keys) { Write-Host "${id}: $($checks[$id].State) - $($checks[$id].Detail)" }
    # Count nine mandatory checks plus the advisory, excluding aggregate OS-V11.
    $passed = @($states | Where-Object { $_ -eq 'PASS' }).Count
    $failed = @($states | Where-Object { $_ -eq 'FAIL' }).Count
    $review = @($states | Where-Object { $_ -eq 'REVIEW REQUIRED' }).Count
    $advisories = @($states | Where-Object { $_ -eq 'ADVISORY' }).Count
    Write-Host "Required prerequisite checks: $($requiredStates.Count); Advisory checks: $advisories"
    Write-Host "Passed: $passed; Failed: $failed; Review required: $review; Advisory: $advisories"
    if ($ready -ne 'PASS') {
        Write-Host '=== HOST READINESS - REQUIRED CUSTOMER ACTIONS ==='
        foreach ($id in $checks.Keys) {
            if ($id -ne 'OS-V11' -and $checks[$id].State -in @('FAIL','REVIEW REQUIRED')) {
                Write-Host "${id}: $($checks[$id].Detail)"
            }
        }
        Write-Host 'After resolving outstanding requirements, rerun AWX-001.2.2 R08.'
    }
    Write-Host "HOST READINESS: $ready"
    if ($ready -eq 'PASS') { Write-Host 'Proceed to AWX-001.3.' }
    else { Write-Host 'Do not proceed until failed or unresolved required checks are resolved. See runbook.' }
    Write-Host 'SCRIPT EXECUTION: PASS'
    $status = 'PASS'
} finally {
    Write-Host "=== END AWX-001.2 R09 | Windows host | $status ==="
}
