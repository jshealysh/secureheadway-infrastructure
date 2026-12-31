# Secure Headway AWX local component launcher R13.
# Obtain the launcher from an independently trusted source BEFORE running.
# Authenticate the current source and manifest on every invocation, before dispatch.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Activity,
    [switch]$ValidateOnly,
    [switch]$ReconcileCheckoutLineEndings,
    [switch]$PrepareOnly,
    [switch]$InspectSource,
    $LookbackDays = 7,
    $EventLookbackDays = 7,
    [string]$GitExecutablePath = '',
    [switch]$SelectGit,
    [string]$ConfigurationPath,
    [string]$ObservationPath,
    [string]$VerificationRecord,
    [string]$RecoveryArchiveSHA256
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$status = 'FAIL'
Write-Host "=== BEGIN AWX-LOCAL R13 | $Activity ==="
try {
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or -not [Environment]::Is64BitProcess) {
        throw 'Use 64-bit Windows PowerShell 5.1.'
    }
    $principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Elevated PowerShell required.'
    }
    if ([string]::IsNullOrWhiteSpace($env:COMPUTERNAME)) { throw 'Missing observed local computer name.' }
    $root = [IO.Path]::GetFullPath($PSScriptRoot)
    if ($root -notmatch '^[A-Za-z]:\\' -or $root.Substring(2).Contains(':')) { throw 'Local drive root required.' }
    $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($root))
    if ($drive.DriveType -notin @([IO.DriveType]::Fixed,[IO.DriveType]::Removable)) { throw 'Local fixed or removable drive required.' }
    $prefix = $root.TrimEnd('\') + '\'
    # Check all ancestors, not merely the final path.
    function Resolve-LocalFile([string]$Relative) {
        if ($Relative -notmatch '\A[A-Za-z0-9_-][A-Za-z0-9_.-]*(/[A-Za-z0-9_-][A-Za-z0-9_.-]*)*\z') {
            throw "Noncanonical relative path: $Relative"
        }
        foreach ($part in $Relative.Split('/')) {
            if ($part.EndsWith('.') -or $part -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\.|$)') {
                throw "Unsafe path segment: $part"
            }
        }
        $full = [IO.Path]::GetFullPath([IO.Path]::Combine($root,$Relative.Replace('/','\')))
        if (-not $full.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)) { throw 'Path escape rejected.' }
        $cursor = $full
        while ($cursor) {
            $item = Get-Item -LiteralPath $cursor -Force -ErrorAction Stop
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Reparse point rejected: $cursor" }
            if ($cursor -eq $full -and $item.PSIsContainer) { throw "Expected regular file: $Relative" }
            if ($cursor -ne $full -and -not $item.PSIsContainer) { throw "Expected directory: $cursor" }
            $parent = [IO.Path]::GetDirectoryName($cursor)
            if (-not $parent -or $parent -eq $cursor) { break }
            $cursor = $parent
        }
        return $full
    }
    function Assert-Hash([string]$Path,[string]$Expected) {
        if ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Expected) {
            throw "SHA-256 mismatch: $Path"
        }
    }
    function Assert-Syntax([string]$Path) {
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($Path,[ref]$tokens,[ref]$errors)
        if (@($errors).Count -gt 0) { $errors | Out-Host; throw "PowerShell syntax rejected: $Path" }
    }
    # Approved release identities, generated from exact authoritative source bytes.
    $expected = @{
        'ansible/playbooks/awx-smoke-test.yml' = '16618F2857B92D3CDBC0603BD4BDD2C6707D055892B0791EA42B3B32063669E5'
        'documentation/installation/hardware-verification-scripts/AWX-001.1.1-R04.ps1' = '697962365D0EFA02AC096704C76633B33250063D76FA68E96A3528A46C2AF18A'
        'documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R04.ps1' = '39C2796562EF69425131142EAACE6943E05423757450B9BA539923AF4863212F'
        'documentation/installation/installation-runbook-scripts/AWX-001.2-R09.ps1' = '2D35AFEBAFD1FA411396493E2630D3076B569D85C90A9A23DF4671769AF3D38E'
        'documentation/installation/installation-runbook-scripts/AWX-001.2.1-R09.ps1' = '0801695B374E482DBDD43BEFD8113E4E976025052350D7BC438A85148E09C247'
        'documentation/installation/installation-runbook-scripts/AWX-001.3.3-R07.ps1' = '9FC92858BBDC6845973C26B464823612200A835D35372558975B097C786243FE'
        'documentation/installation/installation-runbook-scripts/AWX-001.3.4-R06.ps1' = '1612F8CE38F95A85369A9C159C35542E9B128D975AFDEF83CCF0341E9770B23A'
        'documentation/installation/installation-runbook-scripts/AWX-001.4-R01.ps1' = 'E633119B8C0520D09F61ED06183D6FA8C8FD39D708A5562605EB9E3DBD62197D'
        'documentation/installation/installation-runbook-scripts/AWX-001.4.1-R02.ps1' = '9CE7DE30570022E4FD88E5F9DE1CA1761843272E6438E6E6BA5E278B23BA9938'
        'documentation/installation/installation-runbook-scripts/AWX-001.5-R01.ps1' = 'EF3F4F704D8E6773A56AF21033F05EF2798804680815F8CD4AB388F013E344C3'
        'documentation/installation/installation-runbook-scripts/AWX-001.5.1-R02.ps1' = '65639C1C5A90488CF284EE6550918C916875516FCF70EC0C3E279314062441B2'
        'documentation/installation/installation-runbook-scripts/AWX-001.6-R02.ps1' = '67C504392C3295461B36BF0BBA1A779D8D9F31409FC5BBE6C77EAFA748A97CE5'
        'documentation/installation/installation-runbook-scripts/AWX-001.6.1-R03.ps1' = '96F3233C9A7E8F35661927C16BB6682B89E2D46E2D7D10712F75A1211A3FE591'
        'documentation/installation/installation-runbook-scripts/AWX-002.2.2-R01.ps1' = 'F33B5E58B19383F856E895E7E1AA5417E11BD31BA30A381728834A1780A44D4B'
        'documentation/installation/installation-runbook-scripts/AWX-002.2.2.1-R02.ps1' = '994FB7DCC8F682AF03411DB96E093B511A42E052C190C8FC2658FB4A9466960E'
        'documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R03.ps1' = '01DC19E0EA1B80A0213D67CEBA6098D987DA88827611C1FC5CE1FD0A5F250F36'
        'documentation/installation/installation-runbook-scripts/AWX-002.2-GitInstaller-R01.ps1' = 'A1CC71A24F42F6AD847B862E637CC003C1CBED687CC3C30F0C91A5CAB0445781'
        'documentation/installation/installation-runbook-scripts/AWX-002.3-R04.ps1' = '67DED1815CC641F29831148EE10B504B5DD2CD0A19F48D9D02C61985572FEDD9'
        'documentation/installation/installation-runbook-scripts/AWX-002.4-R02.ps1' = 'FD374F368DDAE531E6D4F282F6130D51A70E0C1270D48E47E3489479571B368C'
        'documentation/installation/installation-runbook-scripts/AWX-002.5-R02.ps1' = '83D73C937EE46F1F1EEAE228FAD29A7AA24313417BC6B882FCF67DA7F8BDE850'
        'documentation/installation/installation-runbook-scripts/AWX-002.6-12-R11.ps1' = 'B5AA7D001DB3A5C39EC66CED67607077ABC0FA451CA17431251DB94B71C475BB'
        'documentation/installation/installation-runbook-scripts/AWX-003-R09.ps1' = 'B0FC791ED0FD24B5A1425CA11DCDFBEABE79A5F493265D6EF3F8C6970F12C337'
        'documentation/installation/installation-runbook-scripts/AWX-003-Reset-R03.ps1' = 'FE5ED806BB16A9FC44ADECE7733822050E7021E6FE8A7F101C6F200943B59620'
        'documentation/installation/installation-runbook-scripts/AWX-003C-R02.ps1' = 'ECF6C90458370D19FD00968B604D81E1678CA933776C26AF89B2AB55B413A4C9'
        'documentation/installation/installation-runbook-scripts/AWX-003V-R08.ps1' = '9793624B69E2E7686EF93814C73A3A99FB8014AACEF98E2FC5C65CF7B5A107AE'
        'documentation/installation/installation-runbook-scripts/AWX-004-Guest-R02.sh' = '9AA9BF0EDE2272F22A0DFE2C903C71015405D3AF3036432055029D5E2BE25223'
        'documentation/installation/installation-runbook-scripts/AWX-004-R05.ps1' = '4A8FB6111C772F6276E82434AB4B01EFCE58AB7B7529E37C2240F9DAB3B4EE4C'
        'documentation/installation/installation-runbook-scripts/AWX-005-Guest-R01.sh' = 'ADA5852A2012C21C490E46B53BAF62D440B02BE06E7AACC3084265787D93B1B3'
        'documentation/installation/installation-runbook-scripts/AWX-005-R04.ps1' = 'A692DE5A9C7D9DD71C17D6249835B7983F08E4805D9375DD7DA1839051FF387E'
        'documentation/installation/installation-runbook-scripts/AWX-006-Guest-R03.sh' = '62DB7FABAE55A393D133DBF4EA6A3F6FEFF587170A484EC895EA31AE51E29057'
        'documentation/installation/installation-runbook-scripts/AWX-006-R06.ps1' = 'C5E4628E2536312A1A945AE12DA215D6DD96E097FD5AE9AA220E5DC62A032D8B'
        'documentation/installation/installation-runbook-scripts/AWX-007-Guest-R02.sh' = '5685C7B35E2AD9E79E26FA5344A740D2495476972D591840BC972331CB53C858'
        'documentation/installation/installation-runbook-scripts/AWX-007-R06.ps1' = '7BDF085E1919731CD3B7874BCC521D2DAE8629747F9D7219680BF532DB77D039'
        'documentation/installation/installation-runbook-scripts/AWX-008-Guest-R06.sh' = 'FC5700BA993CCB205614A1BA1625A04BB3F010BDAC864173DDB16B2A1266AEDF'
        'documentation/installation/installation-runbook-scripts/AWX-008-R09.ps1' = 'F9D8BBF29865A8990693187E0ACE0F00DEBE55C33B1D9ADC4A3EE173E3FA1504'
        'documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh' = '00A83C692F68D639000F23D39BEA1476D7F2E730A0618D039FC2281D4DFD5AE1'
        'documentation/installation/installation-runbook-scripts/AWX-009-R07.ps1' = '44388ECCF0EB27F67F661A929C6569518EA963C2E79610E3C79E09F3842F5F12'
        'documentation/installation/installation-runbook-scripts/AWX-011-012-R07.ps1' = '34B81046628F6ECBD3CDDB3729F26EC75BF162A24F51CF1966E964BBDB94B232'
        'documentation/installation/installation-runbook-scripts/AWX-011-Guest-R05.py' = 'BCD683075487F049FB7EE0A671CBBDF47D6E29EDA99F766526C832BE19BDAB98'
        'documentation/installation/installation-runbook-scripts/AWX-Recovery-R02.py' = 'B92E5AFEBAB382E91AD8A8AF674D6BE9DC5D44F524A8ED05383677BF05FF3186'
    }
    $activities = @{
        'AWX-001.1.1' = @('documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R04.ps1','documentation/installation/hardware-verification-scripts/AWX-001.1.1-R04.ps1')
        'AWX-001.2' = @('documentation/installation/installation-runbook-scripts/AWX-001.2.1-R09.ps1','documentation/installation/installation-runbook-scripts/AWX-001.2-R09.ps1')
        'AWX-001.3' = @('documentation/installation/installation-runbook-scripts/AWX-001.3.3-R07.ps1','documentation/installation/installation-runbook-scripts/AWX-001.3.4-R06.ps1')
        'AWX-001.4' = @('documentation/installation/installation-runbook-scripts/AWX-001.4.1-R02.ps1','documentation/installation/installation-runbook-scripts/AWX-001.4-R01.ps1')
        'AWX-001.5' = @('documentation/installation/installation-runbook-scripts/AWX-001.5.1-R02.ps1','documentation/installation/installation-runbook-scripts/AWX-001.5-R01.ps1')
        'AWX-001.6' = @('documentation/installation/installation-runbook-scripts/AWX-001.6.1-R03.ps1','documentation/installation/installation-runbook-scripts/AWX-001.6-R02.ps1')
        'AWX-002.2.2' = @('documentation/installation/installation-runbook-scripts/AWX-002.2.2.1-R02.ps1','documentation/installation/installation-runbook-scripts/AWX-002.2.2-R01.ps1')
        'AWX-002.2.3.2' = @('documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R03.ps1')
        'AWX-002.2.3.4-5' = @('documentation/installation/installation-runbook-scripts/AWX-002.2-GitInstaller-R01.ps1','documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R03.ps1')
        'AWX-002.2.4' = @('documentation/installation/installation-runbook-scripts/AWX-002.2-GitInstaller-R01.ps1','documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R03.ps1')
        'AWX-002.3' = @('documentation/installation/installation-runbook-scripts/AWX-002.3-R04.ps1')
        'AWX-002.4' = @('documentation/installation/installation-runbook-scripts/AWX-002.4-R02.ps1','documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R03.ps1')
        'AWX-002.5' = @('documentation/installation/installation-runbook-scripts/AWX-002.5-R02.ps1','documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R03.ps1')
        'AWX-002.6-12' = @('documentation/installation/installation-runbook-scripts/AWX-002.6-12-R11.ps1','documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R03.ps1')
        'AWX-003' = @('documentation/installation/installation-runbook-scripts/AWX-003-R09.ps1')
        'AWX-003C' = @('documentation/installation/installation-runbook-scripts/AWX-003C-R02.ps1')
        'AWX-003-Reset' = @('documentation/installation/installation-runbook-scripts/AWX-003-Reset-R03.ps1')
        'AWX-003V' = @('documentation/installation/installation-runbook-scripts/AWX-003V-R08.ps1')
        'AWX-004' = @('documentation/installation/installation-runbook-scripts/AWX-004-R05.ps1','documentation/installation/installation-runbook-scripts/AWX-004-Guest-R02.sh')
        'AWX-005' = @('documentation/installation/installation-runbook-scripts/AWX-005-R04.ps1','documentation/installation/installation-runbook-scripts/AWX-005-Guest-R01.sh')
        'AWX-006' = @('documentation/installation/installation-runbook-scripts/AWX-006-R06.ps1','documentation/installation/installation-runbook-scripts/AWX-006-Guest-R03.sh')
        'AWX-007' = @('documentation/installation/installation-runbook-scripts/AWX-007-R06.ps1','documentation/installation/installation-runbook-scripts/AWX-007-Guest-R02.sh')
        'AWX-008' = @('documentation/installation/installation-runbook-scripts/AWX-008-R09.ps1','documentation/installation/installation-runbook-scripts/AWX-008-Guest-R06.sh','ansible/playbooks/awx-smoke-test.yml')
        'AWX-009' = @('documentation/installation/installation-runbook-scripts/AWX-009-R07.ps1','documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh')
        'AWX-010' = @('documentation/installation/installation-runbook-scripts/AWX-011-012-R07.ps1','documentation/installation/installation-runbook-scripts/AWX-011-Guest-R05.py','documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh','ansible/playbooks/awx-smoke-test.yml')
        'AWX-010-Engineering' = @('documentation/installation/installation-runbook-scripts/AWX-011-012-R07.ps1','documentation/installation/installation-runbook-scripts/AWX-011-Guest-R05.py','documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh','ansible/playbooks/awx-smoke-test.yml')
        'AWX-011' = @('documentation/installation/installation-runbook-scripts/AWX-011-012-R07.ps1','documentation/installation/installation-runbook-scripts/AWX-011-Guest-R05.py','documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh')
        'AWX-012' = @('documentation/installation/installation-runbook-scripts/AWX-011-012-R07.ps1','documentation/installation/installation-runbook-scripts/AWX-011-Guest-R05.py','documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh')
        'AWX-Recovery' = @('documentation/installation/installation-runbook-scripts/AWX-Recovery-R02.py')
    }
    $wrappers = @('AWX-001.1.1','AWX-001.2','AWX-001.3','AWX-001.4','AWX-001.5','AWX-001.6','AWX-002.2.2')
    $gitActivities = @('AWX-002.2.3.2','AWX-002.4','AWX-002.5','AWX-002.6-12')
    $configActivities = @('AWX-002.6-12','AWX-003','AWX-003C','AWX-003-Reset','AWX-003V','AWX-004','AWX-005','AWX-006','AWX-007','AWX-008','AWX-009','AWX-010','AWX-010-Engineering','AWX-011','AWX-012')
    if (-not $activities.ContainsKey($Activity) -or $Activity -cnotin @($activities.Keys)) { throw "Unknown activity: $Activity" }
    if ($PrepareOnly -and $Activity -notin $wrappers) { throw 'Preparation-only is supported only for prerequisite wrappers.' }
    if ($InspectSource -and $Activity -ne 'AWX-002.2.2') { throw 'Source inspection is supported only for AWX-002.2.2.' }
    if (@($PSBoundParameters.Keys | Where-Object { $_ -eq 'LookbackDays' }).Count -and $Activity -ne 'AWX-001.1.1') { throw 'LookbackDays not applicable.' }
    if ($PSBoundParameters.ContainsKey('EventLookbackDays') -and $Activity -ne 'AWX-001.3') { throw 'EventLookbackDays not applicable.' }
    if (($PSBoundParameters.ContainsKey('GitExecutablePath') -or $SelectGit) -and $Activity -ne 'AWX-002.2.3.2') { throw 'Explicit tool selection is applicable only to Git readiness.' }
    if ($GitExecutablePath -and $SelectGit) { throw 'Specify only one engineering selection option.' }
    if ($PSBoundParameters.ContainsKey('ConfigurationPath') -and $Activity -notin $configActivities) { throw 'ConfigurationPath not applicable.' }
    if ($PSBoundParameters.ContainsKey('ObservationPath') -and $Activity -ne 'AWX-011') { throw 'ObservationPath not applicable.' }
    if ($PSBoundParameters.ContainsKey('VerificationRecord') -and $Activity -ne 'AWX-012') { throw 'VerificationRecord not applicable.' }
    if ($PSBoundParameters.ContainsKey('RecoveryArchiveSHA256') -and $Activity -ne 'AWX-008') { throw 'RecoveryArchiveSHA256 not applicable.' }
    # Reconciliation is explicit, read-only validation/normal dispatch never repairs files.
    if ($ReconcileCheckoutLineEndings -and ($ValidateOnly -or $PrepareOnly -or $InspectSource)) {
        throw 'Checkout reconciliation is a separate, non-installing operation.'
    }
    # Authenticate every invocation from the trusted Git source or signed release.
    # The entrypoint itself must have been obtained through an independently trusted channel.
    function Get-BytesHash([byte[]]$Bytes) {
        $sha = [Security.Cryptography.SHA256]::Create()
        try { return [BitConverter]::ToString($sha.ComputeHash($Bytes)).Replace('-','') }
        finally { $sha.Dispose() }
    }
    # CLIENT-017.12: central Windows executable resolution. Discovery is not provenance.
    # The current administrator must trust installed software; never acquire or execute an unknown installer.
    function Assert-AwxExternalFile([string]$Path) {
        if ($Path -notmatch '^[A-Za-z]:\\' -or $Path.Substring(2).Contains(':')) { throw 'Absolute local executable path required.' }
        $full = [IO.Path]::GetFullPath($Path)
        $file = Get-Item -LiteralPath $full -Force -ErrorAction Stop
        if ($file -isnot [IO.FileInfo] -or (New-Object IO.DriveInfo($file.PSDrive.Root)).DriveType -ne [IO.DriveType]::Fixed) {
            throw 'Regular executable on a fixed local drive required.'
        }
        $cursor = $file
        while ($null -ne $cursor) {
            if ($cursor.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Redirected executable path: $full" }
            if ($cursor -is [IO.FileInfo]) { $cursor = $cursor.Directory } else { $cursor = $cursor.Parent }
        }
        return $file.FullName
    }
    function Convert-AwxGitPath([string]$Path) {
        if (-not $Path -or $Path -notmatch '^[A-Za-z]:\\') { return }
        $dir = Split-Path $Path -Parent
        if ((Split-Path $dir -Leaf) -eq 'bin') {
            $parent = Split-Path $dir -Parent
            if ((Split-Path $parent -Leaf) -in @('mingw64','mingw32','usr')) { $parent = Split-Path $parent -Parent }
            $alternate = Join-Path $parent 'cmd\git.exe'
            if (Test-Path -LiteralPath $alternate -PathType Leaf) { $Path = $alternate }
        }
        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return }
        $file = Get-Item -LiteralPath $Path -Force
        if ($file.Name -ine 'git.exe' -or $file.Directory.Name -ine 'cmd') {
            Write-Host "Ignoring unrecognized Git distribution layout: $Path"
            return
        }
        try { Assert-AwxExternalFile $file.FullName }
        catch { Write-Host "Ignoring unsafe Git candidate: $($_.Exception.Message)" }
    }
    function Find-AwxGitCandidates {
        $paths = @()
        foreach ($folder in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
            if ($folder) { $paths += Join-Path $folder 'Git\cmd\git.exe' }
        }
        if ($env:LOCALAPPDATA) { $paths += Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe' }
        foreach ($key in @('HKLM:\SOFTWARE\GitForWindows','HKLM:\SOFTWARE\WOW6432Node\GitForWindows','HKCU:\SOFTWARE\GitForWindows','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1')) {
            if (Test-Path -LiteralPath $key) {
                $record = Get-ItemProperty -LiteralPath $key
                foreach ($name in @('InstallPath','InstallLocation')) {
                    $property = $record.PSObject.Properties[$name]
                    if ($null -ne $property -and $property.Value) {
                        $folder = [Environment]::ExpandEnvironmentVariables(([string]$property.Value).Trim().Trim('"'))
                        if ($folder -match '^[A-Za-z]:\\') { $paths += Join-Path $folder 'cmd\git.exe' }
                    }
                }
            }
        }
        foreach ($entry in ($env:PATH -split ';')) {
            $folder = [Environment]::ExpandEnvironmentVariables($entry.Trim().Trim('"'))
            if ($folder -match '^[A-Za-z]:\\') { $paths += Join-Path $folder 'git.exe' }
        }
        # Bounded additional discovery on fixed volumes, not a recursive scan of private files.
        foreach ($volume in [IO.DriveInfo]::GetDrives()) {
            if ($volume.DriveType -eq [IO.DriveType]::Fixed -and $volume.IsReady) {
                foreach ($name in @('Git','Tools\Git','PortableGit','Tools\PortableGit','Apps\Git','Program Files\Git','Program Files (x86)\Git')) {
                    $paths += Join-Path $volume.RootDirectory.FullName ($name + '\cmd\git.exe')
                }
            }
        }
        $present = @($paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf })
        $found = @(foreach ($path in $present) { Convert-AwxGitPath $path })
        if ($present.Count -gt 0 -and $found.Count -eq 0) { throw 'Git executables were found, but none have a safe supported layout. Investigate; do not install automatically.' }
        return @($found | Sort-Object -Unique)
    }
    function Select-AwxCandidate([string[]]$Candidates,[string]$Description) {
        if ($Candidates.Count -eq 0) { return }
        if ($Candidates.Count -eq 1) { return $Candidates[0] }
        Write-Host "Multiple $Description candidates. Choose an administrator-trusted installation; Q cancels."
        for ($i = 0; $i -lt $Candidates.Count; $i++) { Write-Host ('{0}. {1}' -f ($i+1),$Candidates[$i]) }
        $answer = (Read-Host 'Selection number (or Q)').Trim()
        if ($answer -ieq 'Q') { throw 'Software selection cancelled; no dependent activity executed.' }
        $number = 0
        if (-not [int]::TryParse($answer,[ref]$number) -or $number -lt 1 -or $number -gt $Candidates.Count) { throw 'Invalid selection number; rerun the activity.' }
        return $Candidates[$number-1]
    }
    function Resolve-AwxBootstrapGit {
        # For checkout authentication prefer the same trusted Git on PATH used for git pull.
        # If it is not present, use the exact same bounded discovery without any persisted preference.
        $command = Get-Command git.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($null -ne $command) {
            $candidate = Convert-AwxGitPath $command.Source
            if ($candidate) { return $candidate }
            Write-Host 'PATH-selected Git is not a supported ordinary Git for Windows installation; trying trusted discovery instead.'
        }
        try { $savedBootstrap = Read-AwxGitPreference } catch { $savedBootstrap = $null }
        if ($savedBootstrap) {
            try {
                $savedPath = Convert-AwxGitPath $savedBootstrap.Path
                if ($savedPath -and (Get-AwxGitIdentity $savedPath) -ceq $savedBootstrap.Identity) { return $savedPath }
            } catch { Write-Host 'Saved Git selection cannot be reused for checkout authentication.' }
        }
        $candidate = Select-AwxCandidate @(Find-AwxGitCandidates) 'Git for Windows'
        if (-not $candidate) { throw 'Git for Windows is required to authenticate a local Git checkout. Use the approved Git installation or an authenticated distributed package.' }
        return $candidate
    }
    # Keep only a per-user tool preference, not credentials or installation authorization.
    # It is a continuity record, not a trusted reference digest for third-party binaries.
    $gitPreferenceKey = 'HKCU:\Software\SecureHeadway\AWX'
    $gitPreferenceName = 'VerifiedGitSelectionR01'
    function Read-AwxGitPreference {
        if (-not (Test-Path -LiteralPath $gitPreferenceKey)) { return }
        $item = Get-ItemProperty -LiteralPath $gitPreferenceKey
        $property = $item.PSObject.Properties[$gitPreferenceName]
        if ($null -eq $property) { return }
        $value = ConvertFrom-Json -InputObject ([string]$property.Value) -ErrorAction Stop
        if ($value.Schema -cne 'SecureHeadway-AWX-GitSelection-R01' -or $value.ComputerName -ine $env:COMPUTERNAME -or
            $value.Path -isnot [string] -or $value.Identity -cnotmatch '\A[0-9A-F]{64}\z') { throw 'Invalid saved Git selection. Rerun AWX-002.2.3.2 to establish a new verified selection.' }
        return $value
    }
    function Get-AwxGitIdentity([string]$Path) {
        $file = Assert-AwxExternalFile $Path
        $folder = Split-Path (Split-Path $file -Parent) -Parent
        $hashes = @(foreach ($relative in @('cmd\git.exe','usr\bin\gpg.exe','usr\bin\gpgv.exe','usr\bin\openssl.exe','usr\bin\cygpath.exe','usr\bin\gpgconf.exe')) {
            $candidate = Assert-AwxExternalFile (Join-Path $folder $relative)
            (Get-FileHash -LiteralPath $candidate -Algorithm SHA256).Hash
        })
        $bytes = [Text.Encoding]::UTF8.GetBytes(($hashes -join ':'))
        $sha = [Security.Cryptography.SHA256]::Create()
        try { return [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-','') } finally { $sha.Dispose() }
    }
    function Save-AwxGitPreference([string]$Path,[string]$Identity) {
        $record = @{Schema='SecureHeadway-AWX-GitSelection-R01';ComputerName=$env:COMPUTERNAME;Path=$Path;Identity=$Identity} | ConvertTo-Json -Compress
        $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Software\SecureHeadway\AWX')
        try { $key.SetValue($gitPreferenceName,$record,[Microsoft.Win32.RegistryValueKind]::String) } finally { $key.Dispose() }
        $saved = Read-AwxGitPreference
        if ($saved.Path -cne $Path -or $saved.Identity -cne $Identity) { throw 'Verified Git preference readback mismatch.' }
        Write-Host "Verified Git selection remembered for this Windows account: $Path"
    }
    function Resolve-AwxOpenSSH {
        # Prefer Windows OpenSSH. All three executables must come from one ordinary, local directory.
        # Other administrator-trusted OpenSSH installations already on PATH remain supported.
        $native = Join-Path $env:SystemRoot 'System32\OpenSSH'
        $folders = @($native)
        if ($env:ProgramFiles) { $folders += Join-Path $env:ProgramFiles 'OpenSSH' }
        foreach ($entry in ($env:PATH -split ';')) {
            $folder = [Environment]::ExpandEnvironmentVariables($entry.Trim().Trim('"'))
            if ($folder -match '^[A-Za-z]:\\') { $folders += $folder }
        }
        $complete = @(foreach ($folder in @($folders | Sort-Object -Unique)) {
            $paths = @(@('ssh.exe','scp.exe','ssh-keygen.exe') | ForEach-Object { Join-Path $folder $_ })
            if (@($paths | Where-Object { -not (Test-Path -LiteralPath $_ -PathType Leaf) }).Count -eq 0) {
                try { foreach ($path in $paths) { $null = Assert-AwxExternalFile $path }; [IO.Path]::GetFullPath($folder) }
                catch { Write-Host "Ignoring unsafe SSH candidate: $folder" }
            }
        })
        $sshPreferenceName = 'VerifiedOpenSSHSelectionR01'
        $sshSaved = $null
        if (Test-Path -LiteralPath $gitPreferenceKey) {
            $entry = (Get-ItemProperty -LiteralPath $gitPreferenceKey).PSObject.Properties[$sshPreferenceName]
            if ($null -ne $entry) {
                try {
                    $sshSaved = ConvertFrom-Json -InputObject ([string]$entry.Value) -ErrorAction Stop
                    if ($sshSaved.Schema -cne 'SecureHeadway-AWX-OpenSSHSelection-R01' -or $sshSaved.ComputerName -ine $env:COMPUTERNAME -or
                        $sshSaved.Folder -isnot [string] -or $sshSaved.Identity -cnotmatch '\A[0-9A-F]{64}\z') { throw 'Malformed OpenSSH selection.' }
                } catch {
                    if ($Activity -ne 'AWX-002.2.2') { throw 'Invalid saved OpenSSH selection; rerun AWX-002.2.2.' }
                    $sshSaved = $null
                    Write-Host 'Invalid previous OpenSSH selection; establishing a new selection.'
                }
            }
        }
        # Reuse a previously verified custom folder even if a new shell has a different PATH.
        if ($sshSaved -and $sshSaved.Folder -notin $complete) {
            try {
                foreach ($name in @('ssh.exe','scp.exe','ssh-keygen.exe')) { $null = Assert-AwxExternalFile (Join-Path $sshSaved.Folder $name) }
                $complete += $sshSaved.Folder
            } catch { Write-Host 'The saved OpenSSH folder is no longer usable.' }
        }
        if ($sshSaved -and $sshSaved.Folder -in $complete) { $selectedFolder = $sshSaved.Folder }
        elseif ($sshSaved -and $Activity -ne 'AWX-002.2.2') { throw 'Previously selected OpenSSH suite is no longer available. Rerun AWX-002.2.2.' }
        elseif ($native -in $complete) { $selectedFolder = $native }
        else {
            # Use the administrator's existing PATH selection only when it resolves all three to one directory.
            $preferred = @(foreach ($name in @('ssh.exe','scp.exe','ssh-keygen.exe')) {
                $command = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($command) { Split-Path $command.Source -Parent }
            })
            if ($preferred.Count -eq 3 -and @($preferred | Sort-Object -Unique).Count -eq 1 -and $preferred[0] -in $complete) { $selectedFolder = $preferred[0] }
            else { $selectedFolder = Select-AwxCandidate $complete 'OpenSSH' }
        }
        if (-not $selectedFolder) { throw 'OpenSSH client tools not found. Install OpenSSH Client in Windows Settings > System > Optional features, then rerun. Do not disable SSH host verification.' }
        function Get-AwxSshIdentity([string]$Folder) {
            $hashes = @(foreach ($name in @('ssh.exe','scp.exe','ssh-keygen.exe')) {
                $file = Assert-AwxExternalFile (Join-Path $Folder $name)
                (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
            })
            $bytes = [Text.Encoding]::UTF8.GetBytes(($hashes -join ':'))
            $sha = [Security.Cryptography.SHA256]::Create()
            try { return [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-','') } finally { $sha.Dispose() }
        }
        $identityBefore = Get-AwxSshIdentity $selectedFolder
        if ($sshSaved -and $Activity -ne 'AWX-002.2.2' -and $identityBefore -cne $sshSaved.Identity) {
            throw 'Previously verified OpenSSH tool identity changed. Rerun AWX-002.2.2.'
        }
        # Native version probe: bounded execution, no remote connection, no credential prompt.
        $sshPath = Assert-AwxExternalFile (Join-Path $selectedFolder 'ssh.exe')
        $info = New-Object Diagnostics.ProcessStartInfo
        $info.FileName = $sshPath; $info.Arguments = '-V'; $info.WorkingDirectory = $selectedFolder
        $info.UseShellExecute = $false; $info.CreateNoWindow = $true
        $info.RedirectStandardOutput = $true; $info.RedirectStandardError = $true; $info.RedirectStandardInput = $true
        $info.EnvironmentVariables['PATH'] = ($selectedFolder,(Join-Path $env:SystemRoot 'System32'),$env:SystemRoot) -join ';'
        $process = [Diagnostics.Process]::Start($info)
        try {
            $process.StandardInput.Close()
            $stdout = $process.StandardOutput.ReadToEndAsync(); $stderr = $process.StandardError.ReadToEndAsync()
            if (-not $process.WaitForExit(15000)) { $process.Kill(); throw 'OpenSSH version check timed out.' }
            if (-not $stdout.Wait(5000) -or -not $stderr.Wait(5000)) { throw 'OpenSSH version output timed out.' }
            $version = ($stdout.Result + $stderr.Result).Trim()
            if ($process.ExitCode -ne 0 -or $version -notmatch '^OpenSSH[_ ]') { throw 'OpenSSH version check failed; verify the installed client.' }
        } finally { $process.Dispose() }
        $identityAfter = Get-AwxSshIdentity $selectedFolder
        if ($identityBefore -cne $identityAfter) { throw 'OpenSSH tools changed during verification.' }
        if (-not $sshSaved -or $sshSaved.Folder -cne $selectedFolder -or $sshSaved.Identity -cne $identityAfter) {
            $record = @{Schema='SecureHeadway-AWX-OpenSSHSelection-R01';ComputerName=$env:COMPUTERNAME;Folder=$selectedFolder;Identity=$identityAfter} | ConvertTo-Json -Compress
            $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Software\SecureHeadway\AWX')
            try {
                $key.SetValue($sshPreferenceName,$record,[Microsoft.Win32.RegistryValueKind]::String)
                if ([string]$key.GetValue($sshPreferenceName) -cne $record) { throw 'Verified OpenSSH selection readback mismatch.' }
            } finally { $key.Dispose() }
        }
        Write-Host "OpenSSH client discovery: PASS - $selectedFolder (ssh, scp, ssh-keygen present)"
        Write-Host "OpenSSH version: $version; administrator-trusted installation assumed."
        return $selectedFolder
    }
    $manifestPath = Resolve-LocalFile 'ReleaseManifest.json'
    $launcherPath = Resolve-LocalFile 'Invoke-AWXComponent.ps1'
    if ($launcherPath -ine $PSCommandPath) { throw 'Launcher identity mismatch.' }
    $manifestBytes = [IO.File]::ReadAllBytes($manifestPath)
    $checkout = Test-Path -LiteralPath (Join-Path $root '.git')
    if ($ReconcileCheckoutLineEndings -and -not $checkout) {
        throw 'Checkout reconciliation requires an ordinary local Git working tree; never reconcile an extracted package.'
    }
    if ($checkout) {
        # A trusted, already updated local checkout; no network access or moving-branch script download.
        $marker = Get-Item -LiteralPath (Join-Path $root '.git') -Force
        if (-not $marker.PSIsContainer -or ($marker.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Use an ordinary local Git checkout.'
        }
        $gitHead = Get-Item -LiteralPath (Join-Path $marker.FullName 'HEAD') -Force -ErrorAction Stop
        if ($gitHead.PSIsContainer -or ($gitHead.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Invalid local Git checkout marker.'
        }
        if (@(Get-ChildItem Env: | Where-Object { $_.Name -match '^GIT_(DIR|WORK_TREE|COMMON_DIR|INDEX_FILE|OBJECT_DIRECTORY|ALTERNATE_OBJECT_DIRECTORIES|NAMESPACE|REPLACE_REF_BASE|CONFIG.*|EXEC_PATH)$' }).Count -gt 0) {
            throw 'Use a normal PowerShell session without Git-specific environment overrides.'
        }
        $git = Resolve-AwxBootstrapGit
        function Get-GitValue([string[]]$Arguments) {
            $value = @(& $git --no-replace-objects -C $root @Arguments)
            if ($LASTEXITCODE -ne 0 -or $value.Count -ne 1) { throw 'Git source identity query failed.' }
            return ([string]$value[0]).Trim()
        }
        $gitRoot = Get-GitValue @('rev-parse','--show-toplevel')
        if ([IO.Path]::GetFullPath($gitRoot.Replace('/','\')).TrimEnd('\') -ine $root.TrimEnd('\')) {
            throw 'The installation directory must be the repository root.'
        }
        $origin = Get-GitValue @('remote','get-url','--all','origin')
        if ($origin -cnotin @(
            'https://github.com/jshealysh/secureheadway-infrastructure.git',
            'https://github.com/jshealysh/secureheadway-infrastructure',
            'git@github.com:jshealysh/secureheadway-infrastructure.git',
            'ssh://git@github.com/jshealysh/secureheadway-infrastructure.git',
            'git@github.com:jshealysh/secureheadway-infrastructure',
            'ssh://git@github.com/jshealysh/secureheadway-infrastructure'
        )) { throw 'The checkout origin is not the approved Secure Headway repository.' }
        $commit = Get-GitValue @('rev-parse','--verify','refs/remotes/origin/main^{commit}')
        $head = Get-GitValue @('rev-parse','--verify','HEAD^{commit}')
        if ($commit -cnotmatch '\A[0-9a-f]{40}\z' -or $head -cne $commit) {
            throw 'Update the trusted main checkout using git pull --rebase; resolve local commits or conflicts before continuing.'
        }
        function Get-ApprovedBlobSHA256([string]$Name) {
            # Stream exact Git blob bytes, not PowerShell's decoded native text output.
            $pi = New-Object Diagnostics.ProcessStartInfo
            $pi.FileName = $git
            $pi.WorkingDirectory = $root
            $pi.Arguments = '--no-replace-objects cat-file blob ' + $commit + ':' + $Name
            $pi.UseShellExecute = $false
            $pi.RedirectStandardOutput = $true
            $pi.CreateNoWindow = $true
            $proc = [Diagnostics.Process]::Start($pi)
            $sha = [Security.Cryptography.SHA256]::Create()
            try {
                $hash = [BitConverter]::ToString($sha.ComputeHash($proc.StandardOutput.BaseStream)).Replace('-','')
                $proc.WaitForExit()
                if ($proc.ExitCode -ne 0) { throw "Approved Git blob unavailable: $Name" }
                return $hash
            } finally { $sha.Dispose(); $proc.Dispose() }
        }
        $expectedManifest = Get-ApprovedBlobSHA256 'ReleaseManifest.json'
        $expectedLauncher = Get-ApprovedBlobSHA256 'Invoke-AWXComponent.ps1'
        if ((Get-BytesHash $manifestBytes) -cne $expectedManifest) { throw 'Manifest differs from approved Git bytes.' }
        if ((Get-FileHash -LiteralPath $launcherPath -Algorithm SHA256).Hash -cne $expectedLauncher) {
            throw 'Launcher differs from approved Git bytes.'
        }
        Write-Host "Trusted repository revision: $commit"
    } else {
        # Distributed package: the signing certificate must have been independently provisioned.
        $signaturePath = Resolve-LocalFile 'ReleaseManifest.p7m'
        Add-Type -AssemblyName System.Security
        $store = [Security.Cryptography.X509Certificates.X509Store]::new('SecureHeadwayAWXRelease','LocalMachine')
        try {
            $store.Open([Security.Cryptography.X509Certificates.OpenFlags]::ReadOnly -bor
                [Security.Cryptography.X509Certificates.OpenFlags]::OpenExistingOnly)
            if ($store.Certificates.Count -ne 1) { throw 'Exactly one independently trusted AWX release certificate is required.' }
            $trusted = $store.Certificates[0]
            if ($trusted.HasPrivateKey -or (Get-Date) -lt $trusted.NotBefore -or (Get-Date) -gt $trusted.NotAfter) {
                throw 'Invalid independently provisioned AWX release certificate.'
            }
            $cms = [Security.Cryptography.Pkcs.SignedCms]::new()
            $cms.Decode([IO.File]::ReadAllBytes($signaturePath))
            if ($cms.Detached -or $cms.SignerInfos.Count -ne 1) {
                throw 'Expected one signer and encapsulated release manifest.'
            }
            $signer = $cms.SignerInfos[0]
            if ($null -eq $signer.Certificate -or
                (Get-BytesHash $signer.Certificate.RawData) -cne (Get-BytesHash $trusted.RawData) -or
                $signer.DigestAlgorithm.Value -cne '2.16.840.1.101.3.4.2.1') {
                throw 'Release signer or signature digest is not approved.'
            }
            # Direct trust in the exact independently provisioned certificate, not certificates supplied by the package.
            $cms.CheckSignature($true)
            $expectedManifest = Get-BytesHash $cms.ContentInfo.Content
            if ((Get-BytesHash $manifestBytes) -cne $expectedManifest) {
                throw 'Manifest differs from signed release content.'
            }
        } finally { $store.Close() }
        Write-Host 'Signed release manifest: PASS'
    }

    # Parse only bytes authenticated against the selected source, never a self-derived expected checksum.
    $manifestHash = $expectedManifest
    Assert-Hash $manifestPath $manifestHash
    $utf8 = [Text.UTF8Encoding]::new($false,$true)
    $manifest = $utf8.GetString($manifestBytes) | ConvertFrom-Json -ErrorAction Stop
    if ($manifest.Schema -cne 'SecureHeadway-AWX-ReleaseManifest-R01' -or
        $manifest.ReleaseId -isnot [string] -or $manifest.ReleaseId -notmatch '\A[A-Za-z0-9][A-Za-z0-9._-]{0,127}\z' -or
        $manifest.Files -isnot [array] -or $manifest.Files.Count -lt ($expected.Count + 1)) {
        throw 'Malformed or incomplete release manifest.'
    }
    $launcherEntry = @($manifest.Files | Where-Object { $_.Path -ceq 'Invoke-AWXComponent.ps1' })
    if ($launcherEntry.Count -ne 1 -or $launcherEntry[0].SHA256 -cnotmatch '\A[0-9A-F]{64}\z') {
        throw 'Invalid launcher manifest entry.'
    }
    if ($checkout -and $launcherEntry[0].SHA256 -cne $expectedLauncher) {
        throw 'Git and manifest launcher identities differ.'
    }
    Assert-Hash $launcherPath $launcherEntry[0].SHA256
    if ((Get-Item -LiteralPath $launcherPath).Length -ne $launcherEntry[0].Bytes) {
        throw 'Launcher file length mismatch.'
    }
    Write-Host 'INSTALLATION SOURCE AUTHENTICATION: PASS'
    function Convert-CheckoutLf([byte[]]$Bytes) {
        # Remove only CR immediately preceding LF; never decode/re-encode text,
        # alter a BOM, remove any other byte or accept an approximate checksum.
        $out = New-Object IO.MemoryStream
        try {
            for ($i = 0; $i -lt $Bytes.Length; $i++) {
                if ($Bytes[$i] -eq 13 -and $i + 1 -lt $Bytes.Length -and $Bytes[$i+1] -eq 10) { continue }
                $out.WriteByte($Bytes[$i])
            }
            return ,($out.ToArray())
        } finally { $out.Dispose() }
    }
    $verified = @{}
    $declared = @{}
    $repairs = @{}
    foreach ($entry in $manifest.Files) {
        if ($entry.Path -isnot [string] -or $entry.SHA256 -isnot [string] -or
            $entry.SHA256 -notmatch '\A[0-9A-Fa-f]{64}\z' -or
            ($entry.Bytes -isnot [int] -and $entry.Bytes -isnot [long]) -or $entry.Bytes -lt 0) {
            throw 'Malformed manifest file entry.'
        }
        $relative = $entry.Path
        if ($declared.ContainsKey($relative)) { throw "Duplicate path: $relative" }
        # Only exact approved executable paths, the launcher, or documentation.
        if ($relative -cin @($expected.Keys)) {
            if ($entry.SHA256 -ne $expected[$relative]) { throw "Wrong approved revision: $relative" }
        } elseif ($relative -cne 'Invoke-AWXComponent.ps1' -and
                  $relative -cnotmatch '\Adocumentation/(installation|architecture|operations)/[A-Za-z0-9_.-]+\.md\z' -and
                  $relative -cne 'README.md') {
            throw "Unexpected release component: $relative"
        }
        $path = Resolve-LocalFile $relative
        $length = (Get-Item -LiteralPath $path -Force).Length
        $actualHash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        if ($length -ne $entry.Bytes -or $actualHash -ne $entry.SHA256) {
            if (-not $ReconcileCheckoutLineEndings) {
                if ($length -ne $entry.Bytes) { throw "File length mismatch: $relative. For an older Git checkout see the runbook line-ending reconciliation instructions." }
                throw "SHA-256 mismatch: $relative"
            }
            # Only supported manifest-listed text, and never the running launcher.
            # Bound reads to the maximum possible LF-to-CRLF expansion.
            if ($relative -ceq 'Invoke-AWXComponent.ps1' -or
                $relative -cnotmatch '\.(ps1|sh|py|yml|md)\z' -or
                $length -le $entry.Bytes -or $length -gt (2 * [long]$entry.Bytes)) {
                throw "Not an eligible checkout line-ending difference: $relative"
            }
            $original = [IO.File]::ReadAllBytes($path)
            if ($original.Length -ne $length -or (Get-BytesHash $original) -ne $actualHash) {
                throw "File changed during checkout preflight: $relative"
            }
            [byte[]]$canonical = Convert-CheckoutLf $original
            if ($canonical.Length -ne $entry.Bytes -or (Get-BytesHash $canonical) -ne $entry.SHA256) {
                throw "Not an exact line-ending-only difference: $relative"
            }
            $repairs[$relative] = @{OriginalHash=$actualHash; OriginalLength=$length; Bytes=$canonical}
        } else {
            if ($relative.EndsWith('.ps1',[StringComparison]::OrdinalIgnoreCase)) { Assert-Syntax $path }
        }
        $declared[$relative] = $entry.SHA256
        $verified[$relative] = $path
    }
    foreach ($relative in @($expected.Keys) + 'Invoke-AWXComponent.ps1') {
        if (-not $verified.ContainsKey($relative)) { throw "Required component absent: $relative" }
    }
    if ($verified['Invoke-AWXComponent.ps1'] -ne $PSCommandPath) { throw 'Launcher identity mismatch.' }
    if ($ReconcileCheckoutLineEndings) {
        # Verify the Git index before any write, using the authenticated ordinary Git checkout.
        # Reconciliation remains explicit and cannot dispatch an activity.
        Assert-Hash $manifestPath $manifestHash
        Assert-Hash $launcherPath $declared['Invoke-AWXComponent.ps1']
        function Get-GitBlobHash([byte[]]$Bytes) {
            $data = New-Object IO.MemoryStream
            $sha = [Security.Cryptography.SHA1]::Create()
            try {
                $header = [Text.Encoding]::ASCII.GetBytes(('blob '+$Bytes.Length+[char]0))
                $data.Write($header,0,$header.Length)
                $data.Write($Bytes,0,$Bytes.Length)
                $data.Position = 0
                return [BitConverter]::ToString($sha.ComputeHash($data)).Replace('-','').ToLowerInvariant()
            } finally { $sha.Dispose(); $data.Dispose() }
        }
        function Assert-IndexBlob([string]$Relative,[byte[]]$Bytes) {
            $expectedBlob = Get-GitBlobHash $Bytes
            $index = @(& $git --no-replace-objects -C $root ls-files --stage -- $Relative)
            if ($LASTEXITCODE -ne 0 -or $index.Count -ne 1 -or
                $index[0] -cnotmatch ('^100(?:644|755) '+$expectedBlob+' 0\t'+[regex]::Escape($Relative)+'$')) {
                throw "Git index does not contain the exact approved blob: $Relative"
            }
        }
        foreach ($relative in @($repairs.Keys | Sort-Object)) {
            Assert-IndexBlob $relative $repairs[$relative].Bytes
        }
        # No writes until the entire authenticated manifest has passed preflight.
        # Re-open only the exact eligible existing file without truncating first;
        # lock it, recheck original bytes, then write its authenticated LF bytes.
        foreach ($relative in @($repairs.Keys | Sort-Object)) {
            $path = Resolve-LocalFile $relative
            $repair = $repairs[$relative]
            $stream = [IO.File]::Open($path,[IO.FileMode]::Open,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
            try {
                if ($stream.Length -ne $repair.OriginalLength) { throw "File changed before reconciliation: $relative" }
                $buffer = New-Object IO.MemoryStream
                try {
                    $stream.CopyTo($buffer)
                    if ((Get-BytesHash ($buffer.ToArray())) -ne $repair.OriginalHash) {
                        throw "File changed before reconciliation: $relative"
                    }
                } finally { $buffer.Dispose() }
                $stream.Position = 0
                $stream.Write($repair.Bytes,0,$repair.Bytes.Length)
                $stream.SetLength($repair.Bytes.Length)
                $stream.Flush($true)
            } finally { $stream.Dispose() }
            Assert-Hash $path $declared[$relative]
            # Git can retain the old CRLF stat metadata even when the working
            # bytes now match the index. Restore only this already verified
            # path from the independently matched index; do not stage changes.
            Assert-IndexBlob $relative $repair.Bytes
            & $git --no-replace-objects -C $root restore --worktree -- $relative
            if ($LASTEXITCODE -ne 0) { throw "Git checkout refresh failed: $relative" }
            Assert-Hash (Resolve-LocalFile $relative) $declared[$relative]
            Write-Host "Reconciled exact checkout line endings: $relative"
        }
        # Repeat complete exact-byte and parser validation, including any file
        # repaired above. Never dispatch a child in reconciliation mode.
        foreach ($entry in $manifest.Files) {
            $path = Resolve-LocalFile $entry.Path
            if ((Get-Item -LiteralPath $path -Force).Length -ne $entry.Bytes) {
                throw "File length mismatch after reconciliation: $($entry.Path)"
            }
            Assert-Hash $path $entry.SHA256
            if ($entry.Path.EndsWith('.ps1',[StringComparison]::OrdinalIgnoreCase)) { Assert-Syntax $path }
        }
        Assert-Hash $manifestPath $manifestHash
        Write-Host "Checkout files reconciled: $($repairs.Count); component closure and syntax: PASS"
        $status = 'RECONCILIATION PASS - NO INSTALLATION EXECUTION'
        return
    }
    Assert-Hash (Resolve-LocalFile 'ReleaseManifest.json') $manifestHash
    Assert-Hash (Resolve-LocalFile 'Invoke-AWXComponent.ps1') $declared['Invoke-AWXComponent.ps1']
    $selected = @($activities[$Activity])
    foreach ($relative in $selected) {
        $path = Resolve-LocalFile $relative
        Assert-Hash $path $expected[$relative]
        Write-Host "Verified component: $relative | SHA256: $($expected[$relative]) | Local path: $path"
    }
    Write-Host "Release: $($manifest.ReleaseId) | component closure and syntax: PASS"
    if ($InspectSource) {
        Get-Content -LiteralPath $verified[$selected[1]]
        $status = 'INSPECTION PASS - NO EXECUTION'
        return
    }
    if ($ValidateOnly -or $Activity -eq 'AWX-Recovery') {
        $status = 'VALIDATION PASS - NO EXECUTION'
        return
    }
    # A stored pointer alone is never permission to work on an installation.
    $selectionName = 'SECUREHEADWAY_AWX_INSTALLATION_SELECTION'
    $pointerName = 'SECUREHEADWAY_INSTALLATION_CONFIG'
    $identityActivities = @('AWX-002.4','AWX-002.5') + $configActivities
    function Get-SelectedAwxConfiguration {
        try {
            $record = [Environment]::GetEnvironmentVariable($selectionName,'Process') | ConvertFrom-Json
            $process = [Diagnostics.Process]::GetCurrentProcess()
            try { $started = [string]$process.StartTime.ToUniversalTime().Ticks } finally { $process.Dispose() }
            if ($null -eq $record -or $record.Schema -cne 'SecureHeadway-AWX-InstallationSelection-R01' -or
                $record.ProcessId -ne $PID -or $record.ProcessStartedUtc -cne $started -or
                $record.ComputerName -ine $env:COMPUTERNAME -or $record.SHA256 -cnotmatch '\A[0-9A-F]{64}\z' -or
                $record.Path -isnot [string]) { throw 'No current-session installation selection.' }
            $path = $record.Path
            if ($path -notmatch '^[A-Za-z]:\\[^\\]' -or $path.Substring(2) -match '[:*?"<>|]' -or
                $path -ine [IO.Path]::GetFullPath($path)) { throw 'Invalid selected configuration path.' }
            foreach ($scope in @('Process','User')) {
                if ([Environment]::GetEnvironmentVariable($pointerName,$scope) -cne $path) { throw "Installation pointer changed or missing: $scope." }
            }
            $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($path))
            if (-not $drive.IsReady -or $drive.DriveType -ne [IO.DriveType]::Fixed -or $drive.DriveFormat -ne 'NTFS') { throw 'Selected configuration must be on local fixed NTFS.' }
            $item = Get-Item -LiteralPath $path -Force
            if ($item -isnot [IO.FileInfo] -or $item.Length -gt 16384) { throw 'Invalid configuration file.' }
            $cursor = $item
            while ($null -ne $cursor) {
                if ($cursor.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Redirected configuration path.' }
                if ($cursor -is [IO.FileInfo]) { $cursor = $cursor.Directory } else { $cursor = $cursor.Parent }
            }
            Assert-Hash $path $record.SHA256
            $cfg = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
            if ($cfg.SchemaVersion -cne '1.0' -or $cfg.UbuntuVersion -cne '24.04.5' -or
                $cfg.VMName -cne $record.VMName -or $cfg.VMName -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$' -or
                $cfg.InstallationRoot -isnot [string] -or
                $path -ine (Join-Path $cfg.InstallationRoot "VirtualMachines\$($cfg.VMName)\Configuration\InstallationConfiguration.json")) { throw 'Selected configuration identity mismatch.' }
            if ($ConfigurationPath -and [IO.Path]::GetFullPath($ConfigurationPath) -ine $path) { throw 'Explicit configuration path does not match selected installation.' }
            return $path
        } catch {
            [Environment]::SetEnvironmentVariable($selectionName,$null,'Process')
            throw ('Installation identity not selected or no longer valid. Run AWX-002.3 and select New or Resume before continuing. ' + $_.Exception.Message)
        }
    }
    $selectedConfiguration = $null
    if ($Activity -in $identityActivities) {
        $selectedConfiguration = Get-SelectedAwxConfiguration
        Write-Host "Installation identity selection: PASS - $selectedConfiguration"
    }
    $arguments = @{}
    if ($Activity -in $wrappers) {
        $arguments = @{ComputerName=$env:COMPUTERNAME; ExecutionApproved=(-not $PrepareOnly); ExecutablePath=$verified[$selected[1]]}
        if ($Activity -eq 'AWX-001.1.1') { $arguments.LookbackDays = $LookbackDays }
        if ($Activity -eq 'AWX-001.3') { $arguments.EventLookbackDays = $EventLookbackDays }
    } elseif ($Activity -in @('AWX-010','AWX-010-Engineering','AWX-011','AWX-012')) {
        $arguments.Action = if ($Activity -eq 'AWX-010') { 'CollectSmoke' } elseif ($Activity -eq 'AWX-010-Engineering') { 'CollectEngineeringSmoke' } elseif ($Activity -eq 'AWX-011') { 'Verify' } else { 'Close' }
        $arguments.GuestProbePath = $verified[$selected[1]]
        $arguments.GuestLibraryPath = $verified[$selected[2]]
        if ($Activity -eq 'AWX-011') {
            if ($ObservationPath) { $arguments.ObservationPath = $ObservationPath }
        } elseif ($Activity -eq 'AWX-012') {
            if ($VerificationRecord) { $arguments.VerificationRecord = $VerificationRecord }
        }
    } elseif ($Activity -in @('AWX-004','AWX-005','AWX-006','AWX-007','AWX-008','AWX-009')) {
        $arguments.GuestScriptPath = $verified[$selected[1]]
        if ($Activity -eq 'AWX-008') { $arguments.SmokePlaybookPath = $verified[$selected[2]] }
        if ($Activity -eq 'AWX-008' -and $RecoveryArchiveSHA256) {
            if ($RecoveryArchiveSHA256 -notmatch '\A[0-9a-fA-F]{64}\z') { throw 'Invalid recovery archive SHA-256.' }
            $arguments.RecoveryArchiveSHA256 = $RecoveryArchiveSHA256
        }
    }
    # Select and verify Git only after the trusted manifest/component closure passed.
    # The exact readiness executable is included in the authenticated manifest and embedded hash table.
    function Invoke-AwxGitReadiness([string]$Path) {
        $readinessRelative = 'documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R03.ps1'
        $readiness = Resolve-LocalFile $readinessRelative
        Assert-Hash $readiness $expected[$readinessRelative]
        Assert-Syntax $readiness
        $identityBefore = $null
        if ($Path) {
            try { $identityBefore = Get-AwxGitIdentity $Path }
            catch { Write-Host 'Full tool identity could not be collected yet; readiness will report prerequisite deficiencies.' }
        }
        $result = @(& $readiness -ComputerName $env:COMPUTERNAME -GitExecutablePath $Path)
        if ($result.Count -ne 1 -or -not (@('READY','UPGRADE REQUIRED','INSTALLATION REQUIRED') -ccontains $result[0].Disposition) -or $result[0].GitPath -cne $Path) {
            throw 'Git readiness result was not valid.'
        }
        if ($result[0].Disposition -ceq 'READY') {
            $identityAfter = Get-AwxGitIdentity $Path
            if (-not $identityBefore -or $identityBefore -cne $identityAfter) { throw 'Git tools changed during readiness verification; do not continue.' }
            Save-AwxGitPreference $Path $identityAfter
        }
        return $result[0].Disposition
    }
    function Resolve-AwxInstallationGit([bool]$ReadinessActivity) {
        $saved = $null
        try { $saved = Read-AwxGitPreference }
        catch {
            if (-not $ReadinessActivity) { throw }
            Write-Host 'Prior saved selection was invalid; a new readiness result is required.'
        }
        if ($GitExecutablePath) {
            # Engineering override is only allowed during the explicit readiness activity.
            $candidate = Convert-AwxGitPath $GitExecutablePath
            if (-not $candidate) { throw 'Engineering Git override is not a safe Git for Windows candidate.' }
        } elseif ($saved -and -not $SelectGit) {
            $candidate = Convert-AwxGitPath $saved.Path
            if (-not $candidate -and -not $ReadinessActivity) { throw 'Previously verified Git installation is no longer available. Rerun AWX-002.2.3.2.' }
        } else { $candidate = $null }
        if (-not $candidate) { $candidate = Select-AwxCandidate @(Find-AwxGitCandidates) 'Git for Windows' }
        if ($ReadinessActivity) {
            $disposition = Invoke-AwxGitReadiness ([string]$candidate)
            Write-Host "Automatic Git readiness: $disposition"
            return [pscustomobject]@{Disposition=$disposition;GitPath=[string]$candidate}
        }
        if (-not $candidate) { throw 'Git for Windows was not discovered. Complete AWX-002.2.3.2 and conditional acquisition if needed.' }
        if ($saved) {
            try { $identity = Get-AwxGitIdentity $candidate }
            catch { throw ('Verified Git tools are no longer usable. Rerun AWX-002.2.3.2. ' + $_.Exception.Message) }
            if ($candidate -ine $saved.Path -or $identity -cne $saved.Identity) {
                throw 'Verified Git tool identity changed. Rerun AWX-002.2.3.2 before continuing.'
            }
        } else {
            # Existing installations without the new receipt need no manual setup.
            if ((Invoke-AwxGitReadiness $candidate) -cne 'READY') { throw 'Git not ready; complete AWX-002.2 before continuing.' }
        }
        Write-Host "Automatic Git resolution: PASS - $candidate"
        return $candidate
    }
    if ($Activity -eq 'AWX-002.2.3.2') {
        $null = Resolve-AwxInstallationGit $true
        $status = 'DISPATCH COMPLETE - REVIEW CHILD RESULT'
        return
    }
    if ($Activity -in @('AWX-002.2.3.4-5','AWX-002.2.4')) {
        # The signed package path needs no existing Git. Gate both new activities with actual verified readiness.
        $installerReadiness = Resolve-AwxInstallationGit $true
        if ($installerReadiness.Disposition -ceq 'READY') {
            Write-Host 'Git is READY. Conditional acquisition/installation skipped.'
            $status = 'SKIPPED - GIT READY'
            return
        }
        if ($installerReadiness.Disposition -cnotmatch '^(INSTALLATION REQUIRED|UPGRADE REQUIRED)$') { throw 'Git readiness does not authorize conditional acquisition or setup.' }
        $arguments.Action = if ($Activity -eq 'AWX-002.2.3.4-5') { 'Acquire' } else { 'Install' }
        $arguments.ReadinessDisposition = $installerReadiness.Disposition
        $arguments.GitCandidate = $installerReadiness.GitPath
        # The child invokes this guard under the operation lock, after separate authorization.
        # Do not re-prompt for the same candidate; revalidate it, or confirm absence again.
        $arguments.ReadinessGuard = {
            param([string]$guardPath,[string]$guardDisposition)
            if ($guardPath) {
                $checkedPath = Convert-AwxGitPath $guardPath
                if (-not $checkedPath -or $checkedPath -ine $guardPath) { throw 'Selected Git installation changed; rerun readiness.' }
            } else {
                if (@(Find-AwxGitCandidates).Count -ne 0) { throw 'Git discovery changed; rerun readiness.' }
                $checkedPath = ''
            }
            if ((Invoke-AwxGitReadiness ([string]$checkedPath)) -cne $guardDisposition) { throw 'Git readiness changed; rerun readiness before acquiring or installing.' }
        }
    }
    if ($Activity -in $gitActivities) { $arguments.GitExecutablePath = Resolve-AwxInstallationGit $false }
    $sshFolder = $null
    if (($Activity -eq 'AWX-002.2.2' -and -not $PrepareOnly) -or $Activity -in @('AWX-002.6-12','AWX-003V','AWX-004','AWX-005','AWX-006','AWX-007','AWX-008','AWX-009','AWX-010-Engineering','AWX-011','AWX-012')) {
        $sshFolder = Resolve-AwxOpenSSH
    }
    if ($Activity -in $configActivities) { $arguments.ConfigurationPath = $selectedConfiguration }
    # Reresolve and rehash selected files immediately before dispatch.
    foreach ($relative in $selected) { Assert-Hash (Resolve-LocalFile $relative) $expected[$relative] }
    Assert-Hash (Resolve-LocalFile 'ReleaseManifest.json') $manifestHash
    Assert-Hash (Resolve-LocalFile 'Invoke-AWXComponent.ps1') $declared['Invoke-AWXComponent.ps1']
    if ($Activity -in $gitActivities) {
        $boundGit = Read-AwxGitPreference
        if (-not $boundGit -or $boundGit.Path -ine $arguments.GitExecutablePath -or (Get-AwxGitIdentity $arguments.GitExecutablePath) -cne $boundGit.Identity) { throw 'Git tool selection changed before dispatch. Rerun AWX-002.2.3.2.' }
    }
    $originalPath = $env:PATH
    try {
        if ($sshFolder) {
            $env:PATH = $sshFolder + ';' + $originalPath
            foreach ($name in @('ssh.exe','scp.exe','ssh-keygen.exe')) {
                $resolved = (Get-Command $name -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
                if ((Assert-AwxExternalFile $resolved) -ine (Join-Path $sshFolder $name)) { throw 'OpenSSH resolution changed before dispatch.' }
            }
        }
        if ($Activity -in $identityActivities -and (Get-SelectedAwxConfiguration) -cne $selectedConfiguration) { throw 'Installation selection changed before dispatch.' }
        & $verified[$selected[0]] @arguments
    } finally {
        $env:PATH = $originalPath
        if ($Activity -in $identityActivities) {
            foreach ($scope in @('Process','User')) {
                if ([Environment]::GetEnvironmentVariable($pointerName,$scope) -cne $selectedConfiguration) {
                    [Environment]::SetEnvironmentVariable($selectionName,$null,'Process')
                }
            }
        }
    }
    # Child readiness and result markers remain authoritative; never infer readiness.
    $status = 'DISPATCH COMPLETE - REVIEW CHILD RESULT'
} finally {
    Write-Host "=== END AWX-LOCAL R13 | $Activity | $status ==="
}
