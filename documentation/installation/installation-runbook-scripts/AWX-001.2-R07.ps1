[CmdletBinding()]
param ([string]$ComputerName = '', $HostConfirmed = $false)

# AWX-001.2 R07 - Read-only prerequisite assessment.
# Online queries may refresh Windows Update scan metadata; no installation,
# download of update payloads, policy changes or restart is requested.
$ErrorActionPreference = 'Stop'
$status = 'FAIL'
$checks = [ordered]@{}
function Record-Check($id,$state,$detail) {
    $checks[$id] = [pscustomobject]@{ State=$state; Detail=$detail }
}
Write-Host '=== BEGIN AWX-001.2 R07 | Windows host ==='
try {
    # Guard execution before querying the host.
    if ($HostConfirmed -isnot [bool]) { throw 'HostConfirmed must be Boolean.' }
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
    if ($HostConfirmed) { Record-Check OS-V01 PASS 'Customer confirmed intended physical host.' }
    else { Record-Check OS-V01 'REVIEW REQUIRED' 'Confirm physical host in Settings > System > About; rerun with HostConfirmed = true.' }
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

    # Search configured update service online. Do not change service selection.
    # A successful scan is not proof of Microsoft-wide patch currency.
    try {
        $session = New-Object -ComObject Microsoft.Update.Session
        $searcher = $session.CreateUpdateSearcher()
        $searcher.Online = $true
        $result = $searcher.Search("IsInstalled=0 and Type='Software' and IsHidden=0")
        if ([int]$result.ResultCode -ne 2) { throw "Update search result code: $($result.ResultCode)." }
        # Only narrowly identified Defender intelligence updates are advisory.
        # Optional classification requires explicit WUA BrowseOnly metadata.
        # Security classifications take precedence over optional metadata.
        $blocking = 0
        $advisory = 0
        foreach ($update in $result.Updates) {
            $kb = @($update.KBArticleIDs)
            $categories = @($update.Categories | ForEach-Object { $_.CategoryID })
            $security = $categories -contains '0fa1201d-4330-4fa8-8ae9-b877473b6441' -or $categories -contains 'e6cf1350-c01b-414d-a61f-263d14d133b4'
            if ($kb -contains '2267602' -and $update.Title -match '^Security Intelligence Update for Microsoft Defender Antivirus') {
                $classification = 'ADVISORY - Defender intelligence'
                $advisory++
            } elseif ($security -or $update.Title -match 'Security Update|Security platform|Malicious Software Removal Tool') {
                $classification = 'REQUIRED REVIEW - Security or servicing'
                $blocking++
            } elseif ($update.BrowseOnly -eq $true) {
                $classification = 'ADVISORY - Optional update'
                $advisory++
            } else {
                $classification = 'REQUIRED REVIEW - Unclassified update'
                $blocking++
            }
            Write-Host "$classification : $($update.Title)"
        }
        Write-Host "Updates requiring review: $blocking; advisory updates: $advisory"
        if ($blocking -gt 0) {
            Record-Check OS-V10 'REVIEW REQUIRED' "Updates requiring review: $blocking. Open Settings > Windows Update; resolve required updates and restart if needed."
        } else {
            # Match published build family in the release information page.
            # Do not infer currency from an empty scan or arbitrary build strings.
            $page = Invoke-WebRequest -Uri $releaseUrl -UseBasicParsing -TimeoutSec 45
            $family = [regex]::Escape([string]$os.BuildNumber)
            $matches = @([regex]::Matches($page.Content,"(?i)\b$family\.(\d+)\b") | ForEach-Object { [int]$_.Groups[1].Value })
            if ($matches.Count -eq 0) { throw 'Installed build family not found in Microsoft release information.' }
            $latestBuild = ($matches | Measure-Object -Maximum).Maximum
            if ([int]$cv.UBR -lt $latestBuild) {
                Record-Check OS-V10 'REVIEW REQUIRED' "No visible software updates in configured service; Microsoft lists build $($os.BuildNumber).$latestBuild. Review applicable required versus preview updates."
            } else {
                Record-Check OS-V10 PASS "Online configured-service scan found no blocking visible software updates; installed revision meets highest matching published build ($latestBuild). Hidden updates and policy restrictions are not assessed."
            }
        }
    } catch { Record-Check OS-V10 'REVIEW REQUIRED' "Update verification incomplete: $($_.Exception.Message). Review Windows Update and $releaseUrl." }

    $states = @($checks.Values | ForEach-Object State)
    $ready = if ($states -contains 'FAIL') { 'FAIL' } elseif ($states -contains 'REVIEW REQUIRED') { 'REVIEW REQUIRED' } else { 'PASS' }
    Record-Check OS-V11 $ready 'Overall host prerequisite assessment.'
    Write-Host '=== WINDOWS HOST PREREQUISITE VERIFICATION ==='
    foreach ($id in $checks.Keys) { Write-Host "${id}: $($checks[$id].State) - $($checks[$id].Detail)" }
    # Count only the ten prerequisite checks, not the aggregate OS-V11.
    $passed = @($states | Where-Object { $_ -eq 'PASS' }).Count
    $failed = @($states | Where-Object { $_ -eq 'FAIL' }).Count
    $review = @($states | Where-Object { $_ -eq 'REVIEW REQUIRED' }).Count
    Write-Host "Prerequisite checks: $($states.Count)"
    Write-Host "Passed: $passed; Failed: $failed; Review required: $review"
    if ($ready -ne 'PASS') {
        Write-Host '=== HOST READINESS - REQUIRED CUSTOMER ACTIONS ==='
        foreach ($id in $checks.Keys) {
            if ($id -ne 'OS-V11' -and $checks[$id].State -ne 'PASS') {
                Write-Host "${id}: $($checks[$id].Detail)"
            }
        }
        Write-Host 'After resolving outstanding requirements, rerun AWX-001.2.2 R06.'
    }
    Write-Host "HOST READINESS: $ready"
    if ($ready -eq 'PASS') { Write-Host 'Proceed to AWX-001.3.' }
    else { Write-Host 'Do not proceed until failed or unresolved required checks are resolved. See runbook.' }
    Write-Host 'SCRIPT EXECUTION: PASS'
    $status = 'PASS'
} finally {
    Write-Host "=== END AWX-001.2 R07 | Windows host | $status ==="
}
