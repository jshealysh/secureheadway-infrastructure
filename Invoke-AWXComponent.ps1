# Secure Headway AWX local component launcher R03.
# Authenticate the installation source, launcher and manifest independently BEFORE running.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Activity,
    [string]$ManifestSHA256 = $env:SECUREHEADWAY_AWX_MANIFEST_SHA256,
    [switch]$ValidateOnly,
    [switch]$ReconcileCheckoutLineEndings,
    [switch]$PrepareOnly,
    [switch]$InspectSource,
    $LookbackDays = 7,
    $EventLookbackDays = 7,
    [string]$GitExecutablePath = '',
    [string]$ConfigurationPath,
    [string]$ObservationPath,
    [string]$VerificationRecord,
    [string]$RecoveryArchiveSHA256
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$status = 'FAIL'
Write-Host "=== BEGIN AWX-LOCAL R03 | $Activity ==="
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
    # A manifest digest obtained from inside an untrusted bundle is NOT authenticity.
    if ($ManifestSHA256 -notmatch '\A[0-9a-fA-F]{64}\z') {
        throw 'Supply the independently authenticated manifest SHA-256.'
    }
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
        'documentation/installation/hardware-verification-scripts/AWX-001.1.1-R03.ps1' = '3B9F109C68545072CD4B6FD771DA7559B206198594AF411AB21D744AF6871AAE'
        'documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R03.ps1' = '0007FA84ABA80F8868C949474CFE2DFF2A0D319BAF57C7696E62278683479771'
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
        'documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R02.ps1' = 'F35282BA34F6007486B24469B1C046AAD9855C2C1467107624C9A79CA8368C32'
        'documentation/installation/installation-runbook-scripts/AWX-002.3-R02.ps1' = 'E78C6AC8FA5F045767172AD707F5C1D4793BFBF2C59581309DA62AD1439976C6'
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
        'documentation/installation/installation-runbook-scripts/AWX-011-012-R03.ps1' = '87923D6357E8C04B2D94DFC610B5576888484075C57187B07BB3DE1B88BEAE9A'
        'documentation/installation/installation-runbook-scripts/AWX-011-Guest-R02.py' = 'D6B114C923A12A12F715A9BA7BF1AB86B58CBF1EE2C11E1133683B5403090670'
        'documentation/installation/installation-runbook-scripts/AWX-Recovery-R02.py' = 'B92E5AFEBAB382E91AD8A8AF674D6BE9DC5D44F524A8ED05383677BF05FF3186'
    }
    $activities = @{
        'AWX-001.1.1' = @('documentation/installation/hardware-verification-scripts/AWX-001.1.1.1-R03.ps1','documentation/installation/hardware-verification-scripts/AWX-001.1.1-R03.ps1')
        'AWX-001.2' = @('documentation/installation/installation-runbook-scripts/AWX-001.2.1-R09.ps1','documentation/installation/installation-runbook-scripts/AWX-001.2-R09.ps1')
        'AWX-001.3' = @('documentation/installation/installation-runbook-scripts/AWX-001.3.3-R07.ps1','documentation/installation/installation-runbook-scripts/AWX-001.3.4-R06.ps1')
        'AWX-001.4' = @('documentation/installation/installation-runbook-scripts/AWX-001.4.1-R02.ps1','documentation/installation/installation-runbook-scripts/AWX-001.4-R01.ps1')
        'AWX-001.5' = @('documentation/installation/installation-runbook-scripts/AWX-001.5.1-R02.ps1','documentation/installation/installation-runbook-scripts/AWX-001.5-R01.ps1')
        'AWX-001.6' = @('documentation/installation/installation-runbook-scripts/AWX-001.6.1-R03.ps1','documentation/installation/installation-runbook-scripts/AWX-001.6-R02.ps1')
        'AWX-002.2.2' = @('documentation/installation/installation-runbook-scripts/AWX-002.2.2.1-R02.ps1','documentation/installation/installation-runbook-scripts/AWX-002.2.2-R01.ps1')
        'AWX-002.2.3.2' = @('documentation/installation/installation-runbook-scripts/AWX-002.2.3.2-R02.ps1')
        'AWX-002.3' = @('documentation/installation/installation-runbook-scripts/AWX-002.3-R02.ps1')
        'AWX-002.4' = @('documentation/installation/installation-runbook-scripts/AWX-002.4-R02.ps1')
        'AWX-002.5' = @('documentation/installation/installation-runbook-scripts/AWX-002.5-R02.ps1')
        'AWX-002.6-12' = @('documentation/installation/installation-runbook-scripts/AWX-002.6-12-R11.ps1')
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
        'AWX-010' = @('documentation/installation/installation-runbook-scripts/AWX-011-012-R03.ps1','documentation/installation/installation-runbook-scripts/AWX-011-Guest-R02.py','documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh','ansible/playbooks/awx-smoke-test.yml')
        'AWX-011' = @('documentation/installation/installation-runbook-scripts/AWX-011-012-R03.ps1','documentation/installation/installation-runbook-scripts/AWX-011-Guest-R02.py','documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh')
        'AWX-012' = @('documentation/installation/installation-runbook-scripts/AWX-011-012-R03.ps1','documentation/installation/installation-runbook-scripts/AWX-011-Guest-R02.py','documentation/installation/installation-runbook-scripts/AWX-009-Guest-R03.sh')
        'AWX-Recovery' = @('documentation/installation/installation-runbook-scripts/AWX-Recovery-R02.py')
    }
    $wrappers = @('AWX-001.1.1','AWX-001.2','AWX-001.3','AWX-001.4','AWX-001.5','AWX-001.6','AWX-002.2.2')
    $gitActivities = @('AWX-002.2.3.2','AWX-002.4','AWX-002.5','AWX-002.6-12')
    $configActivities = @('AWX-002.6-12','AWX-003','AWX-003C','AWX-003-Reset','AWX-003V','AWX-004','AWX-005','AWX-006','AWX-007','AWX-008','AWX-009','AWX-010','AWX-011','AWX-012')
    if (-not $activities.ContainsKey($Activity) -or $Activity -cnotin @($activities.Keys)) { throw "Unknown activity: $Activity" }
    if ($PrepareOnly -and $Activity -notin $wrappers) { throw 'Preparation-only is supported only for prerequisite wrappers.' }
    if ($InspectSource -and $Activity -ne 'AWX-002.2.2') { throw 'Source inspection is supported only for AWX-002.2.2.' }
    if (@($PSBoundParameters.Keys | Where-Object { $_ -eq 'LookbackDays' }).Count -and $Activity -ne 'AWX-001.1.1') { throw 'LookbackDays not applicable.' }
    if ($PSBoundParameters.ContainsKey('EventLookbackDays') -and $Activity -ne 'AWX-001.3') { throw 'EventLookbackDays not applicable.' }
    if ($PSBoundParameters.ContainsKey('GitExecutablePath') -and $Activity -notin $gitActivities) { throw 'GitExecutablePath not applicable.' }
    if ($PSBoundParameters.ContainsKey('ConfigurationPath') -and $Activity -notin $configActivities) { throw 'ConfigurationPath not applicable.' }
    if ($PSBoundParameters.ContainsKey('ObservationPath') -and $Activity -ne 'AWX-011') { throw 'ObservationPath not applicable.' }
    if ($PSBoundParameters.ContainsKey('VerificationRecord') -and $Activity -ne 'AWX-012') { throw 'VerificationRecord not applicable.' }
    if ($PSBoundParameters.ContainsKey('RecoveryArchiveSHA256') -and $Activity -ne 'AWX-008') { throw 'RecoveryArchiveSHA256 not applicable.' }
    # The repository and distributed package use the identical root manifest and
    # dispatch path. Never fall back to a different manifest or derive trust from
    # Git metadata. The explicit reconciliation mode is not an installation.
    if ($ReconcileCheckoutLineEndings) {
        if ($ValidateOnly -or $PrepareOnly -or $InspectSource) {
            throw 'Checkout reconciliation is a separate, non-installing operation.'
        }
        $gitMarker = Get-Item -LiteralPath (Join-Path $root '.git') -Force -ErrorAction Stop
        if (-not $gitMarker.PSIsContainer -or ($gitMarker.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Checkout reconciliation requires an ordinary local Git working tree.'
        }
        $gitHead = Get-Item -LiteralPath (Join-Path $gitMarker.FullName 'HEAD') -Force -ErrorAction Stop
        if ($gitHead.PSIsContainer -or ($gitHead.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Invalid local Git checkout marker.'
        }
    }
    # Verify manifest bytes exactly before parsing. Reject ambiguous or unsupported entries.
    $manifestPath = Resolve-LocalFile 'ReleaseManifest.json'
    $manifestBytes = [IO.File]::ReadAllBytes($manifestPath)
    $hasher = [Security.Cryptography.SHA256]::Create()
    try { $manifestActual = [BitConverter]::ToString($hasher.ComputeHash($manifestBytes)).Replace('-','') } finally { $hasher.Dispose() }
    if ($manifestActual -ne $ManifestSHA256) { throw 'Manifest authentication digest mismatch.' }
    $utf8 = [Text.UTF8Encoding]::new($false,$true)
    $manifest = $utf8.GetString($manifestBytes) | ConvertFrom-Json -ErrorAction Stop
    if ($manifest.Schema -cne 'SecureHeadway-AWX-ReleaseManifest-R01' -or
        $manifest.ReleaseId -isnot [string] -or $manifest.ReleaseId -notmatch '\A[A-Za-z0-9][A-Za-z0-9._-]{0,127}\z' -or
        $manifest.Files -isnot [array] -or $manifest.Files.Count -lt ($expected.Count + 1)) {
        throw 'Malformed or incomplete release manifest.'
    }
    function Get-BytesHash([byte[]]$Bytes) {
        $sha = [Security.Cryptography.SHA256]::Create()
        try { return [BitConverter]::ToString($sha.ComputeHash($Bytes)).Replace('-','') }
        finally { $sha.Dispose() }
    }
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
        # Verify the Git index before any write. Git is only used for this
        # explicitly authorized checkout maintenance, never normal dispatch.
        $git = (Get-Command git.exe -CommandType Application -ErrorAction Stop).Source
        $gitRoot = @(& $git -C $root rev-parse --show-toplevel)
        if ($LASTEXITCODE -ne 0 -or $gitRoot.Count -ne 1 -or
            [IO.Path]::GetFullPath(([string]$gitRoot[0]).Replace('/','\')) -ine $root) {
            throw 'Git working tree root does not match the installation root.'
        }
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
            $index = @(& $git -C $root ls-files --stage -- $Relative)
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
            & $git -C $root restore --worktree -- $relative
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
        Assert-Hash $manifestPath $ManifestSHA256
        Write-Host "Checkout files reconciled: $($repairs.Count); component closure and syntax: PASS"
        $status = 'RECONCILIATION PASS - NO INSTALLATION EXECUTION'
        return
    }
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
    $arguments = @{}
    if ($Activity -in $wrappers) {
        $arguments = @{ComputerName=$env:COMPUTERNAME; ExecutionApproved=(-not $PrepareOnly); ExecutablePath=$verified[$selected[1]]}
        if ($Activity -eq 'AWX-001.1.1') { $arguments.LookbackDays = $LookbackDays }
        if ($Activity -eq 'AWX-001.3') { $arguments.EventLookbackDays = $EventLookbackDays }
    } elseif ($Activity -in @('AWX-010','AWX-011','AWX-012')) {
        $arguments.Action = if ($Activity -eq 'AWX-010') { 'ObserveSource' } elseif ($Activity -eq 'AWX-011') { 'Verify' } else { 'Close' }
        $arguments.GuestProbePath = $verified[$selected[1]]
        $arguments.GuestLibraryPath = $verified[$selected[2]]
        if ($Activity -eq 'AWX-011') {
            if ([string]::IsNullOrWhiteSpace($ObservationPath)) { throw 'Actual observation record path required.' }
            $arguments.ObservationPath = $ObservationPath
        } elseif ($Activity -eq 'AWX-012') {
            if ([string]::IsNullOrWhiteSpace($VerificationRecord)) { throw 'Exact verification record path required.' }
            $arguments.VerificationRecord = $VerificationRecord
        }
    } elseif ($selected.Count -eq 2 -or $Activity -eq 'AWX-008') {
        $arguments.GuestScriptPath = $verified[$selected[1]]
        if ($Activity -eq 'AWX-008') { $arguments.SmokePlaybookPath = $verified[$selected[2]] }
        if ($Activity -eq 'AWX-008' -and $RecoveryArchiveSHA256) {
            if ($RecoveryArchiveSHA256 -notmatch '\A[0-9a-fA-F]{64}\z') { throw 'Invalid recovery archive SHA-256.' }
            $arguments.RecoveryArchiveSHA256 = $RecoveryArchiveSHA256
        }
    }
    if ($Activity -in $gitActivities) { $arguments.GitExecutablePath = $GitExecutablePath }
    if ($ConfigurationPath) { $arguments.ConfigurationPath = $ConfigurationPath }
    # Reresolve and rehash selected files immediately before dispatch.
    foreach ($relative in $selected) { Assert-Hash (Resolve-LocalFile $relative) $expected[$relative] }
    & $verified[$selected[0]] @arguments
    # Child readiness and result markers remain authoritative; never infer readiness.
    $status = 'DISPATCH COMPLETE - REVIEW CHILD RESULT'
} finally {
    Write-Host "=== END AWX-LOCAL R03 | $Activity | $status ==="
}
