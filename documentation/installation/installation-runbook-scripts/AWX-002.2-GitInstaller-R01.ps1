# Secure Headway AWX conditional Git installer R01. Invoke only through the authenticated local launcher.
# Acquisition and setup are separately authorized. No credentials, installer paths or approval flags are stored.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Acquire','Install')][string]$Action,
    [Parameter(Mandatory=$true)][ValidateSet('INSTALLATION REQUIRED','UPGRADE REQUIRED')][string]$ReadinessDisposition,
    [Parameter(Mandatory=$true)][AllowEmptyString()][string]$GitCandidate,
    [Parameter(Mandatory=$true)][scriptblock]$ReadinessGuard
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$installerStatus = 'FAIL'
$operationLock = $null
$installerLock = $null
Write-Host "=== BEGIN AWX-002.2-GitInstaller R01 | $Action ==="
try {
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or -not [Environment]::Is64BitProcess) { throw 'Use Windows PowerShell 5.1 x64.' }
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($id)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Elevation required.' }
        $accountSid = $id.User.Value
    } finally { $id.Dispose() }
    if ($accountSid -cnotmatch '\A(S-1-[0-9]+(?:-[0-9]+)+)\z' -or -not $env:COMPUTERNAME) { throw 'Local administrator identity not established.' }
    if (($ReadinessDisposition -eq 'INSTALLATION REQUIRED' -and $GitCandidate) -or
        ($ReadinessDisposition -eq 'UPGRADE REQUIRED' -and -not $GitCandidate)) { throw 'Invalid readiness disposition and candidate combination.' }

    $gitInstallerURI = 'https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/Git-2.56.1.2-64-bit.exe'
    $gitInstallerName = 'Git-2.56.1.2-64-bit.exe'
    $gitInstallerVersion = '2.56.1.2'
    $expectedInstallerHash = '4666C08263A3D9E2B2631CC27A4B4B4FAC67CE9815470B8FE10219DC09BD8B1F'
    $expectedPublisher = 'Johannes Schindelin'
    $adminSid = [Security.Principal.SecurityIdentifier]::new('S-1-5-32-544')
    $systemSid = [Security.Principal.SecurityIdentifier]::new('S-1-5-18')
    $privatePrincipals = @($adminSid.Value,$systemSid.Value)
    $anchorPrincipals = $privatePrincipals + 'S-1-5-80-956008885-3418522649-1831038044-1853292631-2271478464' # TrustedInstaller
    $fullControl = [Security.AccessControl.FileSystemRights]::FullControl
    $allow = [Security.AccessControl.AccessControlType]::Allow
    $inheritNone = [Security.AccessControl.InheritanceFlags]::None
    $propagateNone = [Security.AccessControl.PropagationFlags]::None

    function Assert-OrdinaryLocalItem([string]$ItemPath,[bool]$IsDirectory) {
        if ($ItemPath -notmatch '^[A-Za-z]:\\' -or $ItemPath.Substring(2).Contains(':')) { throw 'Absolute fixed local path required.' }
        $item = Get-Item -LiteralPath $ItemPath -Force -ErrorAction Stop
        if (($IsDirectory -and $item -isnot [IO.DirectoryInfo]) -or (-not $IsDirectory -and $item -isnot [IO.FileInfo])) { throw 'Unexpected cache item type.' }
        $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($item.FullName))
        if ($drive.DriveType -ne [IO.DriveType]::Fixed -or $drive.DriveFormat -ne 'NTFS') { throw 'Protected cache requires a fixed NTFS volume.' }
        $cursor = $item
        while ($null -ne $cursor) {
            if ($cursor.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Redirected path rejected: $($cursor.FullName)" }
            if ($cursor -is [IO.FileInfo]) { $cursor = $cursor.Directory } else { $cursor = $cursor.Parent }
        }
        return $item
    }
    function Assert-CacheAnchor([string]$Folder) {
        # The Windows known Program Files directory is the protected parent. Reject custom unsafe ACLs;
        # do not change security on any pre-existing shared folder or volume.
        $item = Assert-OrdinaryLocalItem $Folder $true
        $first = $true
        while ($null -ne $item) {
            $acl = Get-Acl -LiteralPath $item.FullName
            if ($acl.GetOwner([Security.Principal.SecurityIdentifier]).Value -notin $anchorPrincipals) { throw "Untrusted cache ancestor owner: $($item.FullName)" }
            $dangerous = [Security.AccessControl.FileSystemRights]::DeleteSubdirectoriesAndFiles -bor
                [Security.AccessControl.FileSystemRights]::Delete -bor [Security.AccessControl.FileSystemRights]::ChangePermissions -bor
                [Security.AccessControl.FileSystemRights]::TakeOwnership -bor [Security.AccessControl.FileSystemRights]::WriteAttributes -bor
                [Security.AccessControl.FileSystemRights]::WriteExtendedAttributes
            if ($first) { $dangerous = $dangerous -bor [Security.AccessControl.FileSystemRights]::CreateFiles -bor [Security.AccessControl.FileSystemRights]::CreateDirectories }
            foreach ($rule in $acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])) {
                if ($rule.AccessControlType -eq $allow -and $rule.IdentityReference.Value -notin $anchorPrincipals -and
                    -not ($rule.PropagationFlags -band [Security.AccessControl.PropagationFlags]::InheritOnly) -and
                    ($rule.FileSystemRights -band $dangerous)) { throw "Unsafe access to cache ancestor: $($item.FullName)" }
            }
            $first = $false
            $item = $item.Parent
        }
    }
    function New-PrivateSecurity([bool]$IsDirectory) {
        if ($IsDirectory) { $security = [Security.AccessControl.DirectorySecurity]::new() }
        else { $security = [Security.AccessControl.FileSecurity]::new() }
        $security.SetOwner($adminSid)
        $security.SetAccessRuleProtection($true,$false)
        $inherit = $inheritNone
        if ($IsDirectory) { $inherit = [Security.AccessControl.InheritanceFlags]::ContainerInherit -bor [Security.AccessControl.InheritanceFlags]::ObjectInherit }
        foreach ($sid in @($adminSid,$systemSid)) {
            $security.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($sid,$fullControl,$inherit,$propagateNone,$allow))
        }
        return $security
    }
    function Assert-PrivateCacheItem([string]$ItemPath,[bool]$IsDirectory) {
        $item = Assert-OrdinaryLocalItem $ItemPath $IsDirectory
        $acl = Get-Acl -LiteralPath $item.FullName
        if (-not $acl.AreAccessRulesProtected -or $acl.GetOwner([Security.Principal.SecurityIdentifier]).Value -notin $privatePrincipals) { throw "Unprotected installer cache item: $($item.FullName)" }
        $rights = @{}
        foreach ($rule in $acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])) {
            $sid = $rule.IdentityReference.Value
            if ($sid -notin $privatePrincipals -or $rule.AccessControlType -ne $allow -or $rule.IsInherited -or
                ($rule.PropagationFlags -band [Security.AccessControl.PropagationFlags]::InheritOnly)) { throw "Unexpected cache access rule: $($item.FullName)" }
            if (-not $rights.ContainsKey($sid)) { $rights[$sid] = 0 }
            $rights[$sid] = $rights[$sid] -bor [int]$rule.FileSystemRights
        }
        foreach ($sid in $privatePrincipals) {
            if (-not $rights.ContainsKey($sid) -or ($rights[$sid] -band [int]$fullControl) -ne [int]$fullControl) { throw 'Required cache access control is missing.' }
        }
        return $item
    }
    function New-PrivateCacheDirectory([string]$Folder) {
        if (-not (Test-Path -LiteralPath $Folder)) { $null = [IO.Directory]::CreateDirectory($Folder,(New-PrivateSecurity $true)) }
        $null = Assert-PrivateCacheItem $Folder $true
    }
    function New-PrivateCacheFile([string]$FilePath) {
        # CreateNew prevents overwriting an existing path. Apply owner and DACL at creation.
        return [IO.FileStream]::new($FilePath,[IO.FileMode]::CreateNew,$fullControl,[IO.FileShare]::None,4096,[IO.FileOptions]::None,(New-PrivateSecurity $false))
    }
    function Test-ApprovedGitInstaller([string]$InstallerPath) {
        $item = Assert-PrivateCacheItem $InstallerPath $false
        if ($item.Name -cne $gitInstallerName) { throw 'Unexpected installer identity.' }
        $actualHash = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
        if ($actualHash -cne $expectedInstallerHash) { throw 'Git installer SHA-256 mismatch.' }
        $signature = Get-AuthenticodeSignature -LiteralPath $item.FullName
        if ($signature.Status -ne 'Valid' -or $null -eq $signature.SignerCertificate -or
            $null -eq $signature.TimeStamperCertificate) { throw 'Valid Windows signature and timestamp required.' }
        $publisher = $signature.SignerCertificate.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName, $false)
        if ($publisher -cne $expectedPublisher) { throw 'Unexpected publisher; stop for review.' }
        $version = [Diagnostics.FileVersionInfo]::GetVersionInfo($item.FullName).FileVersion
        if (-not $version -or $version.Trim() -cne $gitInstallerVersion) { throw 'Unexpected installer file version.' }
        Write-Host "Installer: $($item.FullName)"
        Write-Host "SHA-256: $actualHash"
        Write-Host "Authenticode: $($signature.Status)"
        Write-Host "Signer: $($signature.SignerCertificate.Subject)"
        Write-Host "Issuer: $($signature.SignerCertificate.Issuer)"
        Write-Host "Timestamp certificate: $($signature.TimeStamperCertificate.Subject)"
        Write-Host "Version: $version"
        Write-Host 'Git installer authentication: PASS'
    }
    $programFilesAnchor = [Environment]::GetFolderPath('ProgramFiles')
    if (-not $programFilesAnchor) { throw 'Windows Program Files location unavailable.' }
    Assert-CacheAnchor $programFilesAnchor
    $cacheRoot = Join-Path $programFilesAnchor 'SecureHeadway-AWX-InstallerCache'
    $accountCache = Join-Path $cacheRoot $accountSid
    $activeReceipt = Join-Path $accountCache 'VerifiedGitInstaller-R01.json'
    Write-Host "Git readiness: $ReadinessDisposition"
    if ($GitCandidate) { Write-Host "Intended upgrade: $GitCandidate" }
    Write-Host "Approved installer: $gitInstallerName"
    Write-Host "Source: $gitInstallerURI"
    Write-Host "Protected local cache: $accountCache"
    Write-Host 'Review current upstream security advisories and suitability before proceeding; do not change trust policy or substitute another installer.'

    if ($Action -eq 'Acquire') {
        if ((Read-Host 'Confirm Git is absent or requires this approved upgrade; download and authenticate only? (Y/N; Enter=No)') -ine 'Y') { throw 'Acquisition not authorized.' }
        New-PrivateCacheDirectory $cacheRoot
        New-PrivateCacheDirectory $accountCache
    } else {
        if (-not (Test-Path -LiteralPath $cacheRoot -PathType Container) -or -not (Test-Path -LiteralPath $accountCache -PathType Container)) { throw 'No authenticated installer cache. Run AWX-002.2.3.4-5 first.' }
        $null = Assert-PrivateCacheItem $cacheRoot $true
        $null = Assert-PrivateCacheItem $accountCache $true
    }
    # Host-level lock serializes cooperating acquisition/installation activities even across accounts.
    $lockPath = Join-Path $cacheRoot 'InstallerOperation-R01.lock'
    if (-not (Test-Path -LiteralPath $lockPath)) {
        $operationLock = New-PrivateCacheFile $lockPath
        $operationLock.Dispose(); $operationLock = $null
    }
    $null = Assert-PrivateCacheItem $lockPath $false
    $operationLock = [IO.File]::Open($lockPath,[IO.FileMode]::Open,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    $null = Assert-PrivateCacheItem $cacheRoot $true
    $null = Assert-PrivateCacheItem $accountCache $true

    if ($Action -eq 'Acquire') {
        # Recheck readiness under the lock. Never acquire for an already READY or changed selection.
        & $ReadinessGuard $GitCandidate $ReadinessDisposition
        if (Test-Path -LiteralPath $activeReceipt) {
            $null = Assert-PrivateCacheItem $activeReceipt $false
            [IO.File]::Move($activeReceipt,(Join-Path $accountCache ('PreviousReceipt-' + [guid]::NewGuid().ToString('N') + '.json')))
        }
        $attemptId = [guid]::NewGuid().ToString('N')
        $attemptDir = Join-Path $accountCache ('Git-' + $attemptId)
        if (Test-Path -LiteralPath $attemptDir) { throw 'Unexpected existing acquisition directory.' }
        New-PrivateCacheDirectory $attemptDir
        $installer = Join-Path $attemptDir $gitInstallerName
        $createdFile = New-PrivateCacheFile $installer; $createdFile.Dispose()
        # Existing owner/DACL is established before network bytes are written. Retain failed bytes privately.
        $null = Assert-PrivateCacheItem $installer $false
        Invoke-WebRequest -Uri $gitInstallerURI -OutFile $installer -UseBasicParsing -ErrorAction Stop
        $null = Assert-PrivateCacheItem $attemptDir $true
        $null = Assert-PrivateCacheItem $installer $false
        $installerLock = [IO.File]::Open($installer,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
        Test-ApprovedGitInstaller $installer
        $receipt = [ordered]@{Schema='SecureHeadway-AWX-GitInstallerReceipt-R01';ComputerName=$env:COMPUTERNAME;AccountSid=$accountSid;AttemptId=$attemptId;Source=$gitInstallerURI;FileName=$gitInstallerName;Version=$gitInstallerVersion;SHA256=$expectedInstallerHash;Readiness=$ReadinessDisposition;GitCandidate=$GitCandidate;VerifiedUtc=[DateTime]::UtcNow.ToString('o')}
        $tempReceipt = Join-Path $accountCache ('Receipt-' + [guid]::NewGuid().ToString('N') + '.json')
        $bytes = [Text.UTF8Encoding]::new($false).GetBytes(($receipt | ConvertTo-Json -Compress))
        $stream = New-PrivateCacheFile $tempReceipt
        try { $stream.Write($bytes,0,$bytes.Length); $stream.Flush($true) } finally { $stream.Dispose() }
        $null = Assert-PrivateCacheItem $tempReceipt $false
        [IO.File]::Move($tempReceipt,$activeReceipt)
        $null = Assert-PrivateCacheItem $activeReceipt $false
        Write-Host 'Git installer acquired and authenticated. No installation performed.'
        Write-Host "Verification record: $activeReceipt"
        $installerStatus = 'ACQUISITION PASS - NO INSTALLATION'
    } else {
        if (-not (Test-Path -LiteralPath $activeReceipt -PathType Leaf)) { throw 'No authenticated acquisition record. Run AWX-002.2.3.4-5 first.' }
        $receiptFile = Assert-PrivateCacheItem $activeReceipt $false
        if ($receiptFile.Length -gt 16384) { throw 'Unexpected acquisition record size.' }
        $receipt = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($activeReceipt)) -ErrorAction Stop
        if ($receipt.Schema -cne 'SecureHeadway-AWX-GitInstallerReceipt-R01' -or $receipt.ComputerName -ine $env:COMPUTERNAME -or
            $receipt.AccountSid -cne $accountSid -or $receipt.AttemptId -cnotmatch '\A[0-9a-f]{32}\z' -or
            $receipt.Source -cne $gitInstallerURI -or $receipt.FileName -cne $gitInstallerName -or $receipt.Version -cne $gitInstallerVersion -or
            $receipt.SHA256 -cne $expectedInstallerHash -or $receipt.Readiness -cne $ReadinessDisposition -or $receipt.GitCandidate -ine $GitCandidate) { throw 'Acquisition record does not match the approved installer or current readiness selection; run AWX-002.2.3.4-5 again.' }
        $attemptDir = Join-Path $accountCache ('Git-' + $receipt.AttemptId)
        $null = Assert-PrivateCacheItem $attemptDir $true
        $installer = Join-Path $attemptDir $gitInstallerName
        $null = Assert-PrivateCacheItem $installer $false
        $installerLock = [IO.File]::Open($installer,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
        Test-ApprovedGitInstaller $installer
        Write-Host 'Use the normal interactive installer. Preserve any existing Git location, repositories, credentials and settings. Cancel if setup targets a different installation, requests an unexpected restart or would downgrade a suitable installation.'
        if ((Read-Host 'Separately authorize execution of this authenticated installer? (Y/N; Enter=No)') -ine 'Y') { throw 'Installation not authorized; installer retained.' }
        # The receipt is only a locator/evidence record, never authorization or a substitute for revalidation.
        & $ReadinessGuard $GitCandidate $ReadinessDisposition
        Assert-CacheAnchor $programFilesAnchor
        $null = Assert-PrivateCacheItem $cacheRoot $true
        $null = Assert-PrivateCacheItem $accountCache $true
        $null = Assert-PrivateCacheItem $attemptDir $true
        Test-ApprovedGitInstaller $installer
        $setup = Start-Process -FilePath $installer -Wait -PassThru -WorkingDirectory $attemptDir -ErrorAction Stop
        try {
            if ($setup.ExitCode -ne 0) { throw "Git Setup exit code $($setup.ExitCode); stop and review." }
            Write-Host 'Git Setup completed; Git readiness verification still required.'
        } finally { $setup.Dispose() }
        [IO.File]::Move($activeReceipt,(Join-Path $accountCache ('CompletedReceipt-' + [guid]::NewGuid().ToString('N') + '.json')))
        $installerStatus = 'SETUP PASS - READINESS VERIFICATION REQUIRED'
    }
} finally {
    if ($null -ne $installerLock) { $installerLock.Dispose() }
    if ($null -ne $operationLock) { $operationLock.Dispose() }
    Write-Host "=== END AWX-002.2-GitInstaller R01 | $Action | $installerStatus ==="
}
