# Native Windows regression fixture. No host installation or activity dispatch.
# Run from a trusted source, in elevated Windows PowerShell 5.1, with a private fixture parent.
# All Git commits, remote-tracking refs and URL changes are isolated to the disposable fixture.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$SourceRoot,
      [Parameter(Mandatory=$true)][string]$PrivateFixtureParent)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$src = (Get-Item -LiteralPath $SourceRoot -Force).FullName
$parent = Get-Item -LiteralPath $PrivateFixtureParent -Force
if (-not $parent.PSIsContainer -or ($parent.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Trusted fixture parent required.' }
$root = Join-Path $parent.FullName ('AWX Source Auth Fixture ' + [guid]::NewGuid().ToString('N'))
$launcher = Join-Path $root 'Invoke-AWXComponent.ps1'
$manifestPath = Join-Path $root 'ReleaseManifest.json'
$origin = 'https://github.com/jshealysh/secureheadway-infrastructure.git'
$git = (Get-Command git.exe -CommandType Application -ErrorAction Stop).Source
$envName = 'SECUREHEADWAY_AWX_MANIFEST_SHA256'
$saved = [Environment]::GetEnvironmentVariable($envName,'Process')
function Git([string[]]$Arguments) {
    $output = @(& $git --no-replace-objects -C $root @Arguments)
    if ($LASTEXITCODE -ne 0) { throw "Fixture Git failure: $Arguments" }
    return $output
}
function Expect-Fail([string]$Name,[scriptblock]$Operation,[string]$Message) {
    $caught = $null
    try { & $Operation } catch { $caught = $_ }
    if ($null -eq $caught -or $caught.Exception.Message -notlike "*$Message*") { throw "Expected rejection: $Name; got $caught" }
    Write-Host "PASS rejected: $Name"
}
New-Item -ItemType Directory -Path $root | Out-Null
try {
    $manifest = Get-Content -LiteralPath (Join-Path $src 'ReleaseManifest.json') -Raw | ConvertFrom-Json
    foreach ($entry in $manifest.Files) {
        $from = Join-Path $src $entry.Path
        $to = Join-Path $root $entry.Path
        if ((Get-FileHash -LiteralPath $from -Algorithm SHA256).Hash -cne $entry.SHA256) { throw "Fixture source mismatch: $($entry.Path)" }
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to)) | Out-Null
        Copy-Item -LiteralPath $from -Destination $to
    }
    Copy-Item -LiteralPath (Join-Path $src 'ReleaseManifest.json') -Destination $manifestPath
    Copy-Item -LiteralPath (Join-Path $src '.gitattributes') -Destination (Join-Path $root '.gitattributes')
    # Without a .git marker the unsigned projection must fail before any certificate-store access.
    Expect-Fail 'unsigned package' { & $launcher -Activity 'AWX-001.1.1' -ValidateOnly } 'ReleaseManifest.p7m'
    Expect-Fail 'package reconciliation' { & $launcher -Activity 'AWX-001.1.1' -ReconcileCheckoutLineEndings } 'never reconcile an extracted package'
    $null = Git @('init','-q','-b','main')
    $null = Git @('config','user.name','AWX disposable fixture')
    $null = Git @('config','user.email','fixture@example.invalid')
    $null = Git @('config','core.autocrlf','false')
    $null = Git @('remote','add','origin',$origin)
    $null = Git @('add','--','.')
    $null = Git @('commit','-qm','fixture initial approved source')
    # Fixture-only simulated fetched revision. No actual origin network request.
    $null = Git @('update-ref','refs/remotes/origin/main','HEAD')
    $firstHash = (Get-FileHash -LiteralPath $manifestPath -Algorithm SHA256).Hash
    [Environment]::SetEnvironmentVariable($envName,$null,'Process')
    & $launcher -Activity 'AWX-001.1.1' -ValidateOnly
    [Environment]::SetEnvironmentVariable($envName,('0'*64),'Process')
    & $launcher -Activity 'AWX-001.1.1' -ValidateOnly
    # A trusted source revision changes only manifest metadata harmlessly for this fixture.
    # Its SHA must change; no current-session digest may limit the subsequent invocation.
    $manifest.ReleaseId = 'AWX-DISPOSABLE-FIXTURE-NEW-REVISION'
    $fixtureJson = (($manifest | ConvertTo-Json -Depth 8) -replace "`r`n","`n") + "`n"
    [IO.File]::WriteAllText($manifestPath,$fixtureJson,[Text.UTF8Encoding]::new($false))
    $null = Git @('add','--','ReleaseManifest.json')
    $null = Git @('commit','-qm','fixture next approved revision')
    Expect-Fail 'local commit not fetched' { & $launcher -Activity 'AWX-001.1.1' -ValidateOnly } 'Update the trusted main checkout'
    $null = Git @('update-ref','refs/remotes/origin/main','HEAD')
    if ((Get-FileHash -LiteralPath $manifestPath -Algorithm SHA256).Hash -eq $firstHash) { throw 'Fixture manifest did not change.' }
    [Environment]::SetEnvironmentVariable($envName,$firstHash,'Process')
    & $launcher -Activity 'AWX-001.1.1' -ValidateOnly
    # No environment value or caller digest may authorize an altered file.
    foreach ($path in @($manifestPath,$launcher,(Join-Path $root 'ansible/playbooks/awx-smoke-test.yml'))) {
        $before = [IO.File]::ReadAllBytes($path)
        [IO.File]::AppendAllText($path,"`n",[Text.UTF8Encoding]::new($false))
        try {
            $message = if ($path -eq $manifestPath) {'Manifest differs from approved Git bytes'}
                elseif ($path -eq $launcher) {'Launcher differs from approved Git bytes'} else {'File length mismatch'}
            Expect-Fail "altered $([IO.Path]::GetFileName($path))" { & $launcher -Activity 'AWX-001.1.1' -ValidateOnly } $message
        } finally { [IO.File]::WriteAllBytes($path,$before) }
    }
    $null = Git @('remote','set-url','origin','https://example.invalid/wrong.git')
    Expect-Fail 'unexpected origin' { & $launcher -Activity 'AWX-001.1.1' -ValidateOnly } 'not the approved Secure Headway repository'
    $null = Git @('remote','set-url','origin',$origin)
    & $launcher -Activity 'AWX-001.1.1' -ValidateOnly
    Write-Host 'NATIVE SOURCE AUTHENTICATION FIXTURE: PASS; no activity execution, no signer provisioned.'
} finally {
    [Environment]::SetEnvironmentVariable($envName,$saved,'Process')
    Remove-Item -LiteralPath $root -Recurse -Force
}
