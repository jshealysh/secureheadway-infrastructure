# Native fixture: no installer execution, no infrastructure changes. Use an isolated fixture parent.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$SourceRoot,
      [Parameter(Mandatory=$true)][string]$PrivateFixtureParent,
      [Parameter(Mandatory=$true)][ValidatePattern('^[0-9A-Fa-f]{64}$')][string]$ManifestSHA256)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$src = (Get-Item -LiteralPath $SourceRoot -Force).FullName
$parent = Get-Item -LiteralPath $PrivateFixtureParent -Force
if (-not $parent.PSIsContainer -or ($parent.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Trusted local fixture parent required.' }
$manifestSource = Join-Path $src 'ReleaseManifest.json'
if ((Get-FileHash -LiteralPath $manifestSource -Algorithm SHA256).Hash -ne $ManifestSHA256) { throw 'Source manifest authentication failed.' }
$manifest = Get-Content -LiteralPath $manifestSource -Raw | ConvertFrom-Json
$inventory = Get-Content -LiteralPath (Join-Path $src 'documentation/AWX-Client-Distribution/AWX-Local-Component-Inventory-R03.json') -Raw | ConvertFrom-Json
$root = Join-Path $parent.FullName ('AWX Direct Repository Fixture '+[guid]::NewGuid().ToString('N'))
$launcher = Join-Path $root 'Invoke-AWXComponent.ps1'
function Expect-Fail([string]$Name,[scriptblock]$Operation,[string]$Message) {
    $caught = $null
    try { & $Operation } catch { $caught = $_ }
    if ($null -eq $caught -or $caught.Exception.Message -notlike "*$Message*") { throw "Expected rejection of '$Name'; got $caught" }
    Write-Host "PASS rejected: $Name"
}
function Add-Crlf([byte[]]$Canonical) {
    $out = New-Object IO.MemoryStream
    try {
        foreach ($b in $Canonical) {
            if ($b -eq 10) { $out.WriteByte(13) }
            $out.WriteByte($b)
        }
        return ,($out.ToArray())
    } finally { $out.Dispose() }
}
New-Item -ItemType Directory -Path $root | Out-Null
try {
    foreach ($entry in $manifest.Files) {
        $from = Join-Path $src $entry.Path
        $to = Join-Path $root $entry.Path
        if ((Get-FileHash -LiteralPath $from -Algorithm SHA256).Hash -ne $entry.SHA256) { throw "Source mismatch: $($entry.Path)" }
        New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($to)) -Force | Out-Null
        Copy-Item -LiteralPath $from -Destination $to
    }
    Copy-Item -LiteralPath $manifestSource -Destination (Join-Path $root 'ReleaseManifest.json')
    Push-Location -LiteralPath $parent.FullName
    try {
        # Extracted package mode: no .git marker, all activities validation only.
        foreach ($a in $inventory.Activities.PSObject.Properties.Name) {
            & $launcher -Activity $a -ManifestSHA256 $ManifestSHA256 -ValidateOnly
        }
        Expect-Fail 'package reconciliation' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $ManifestSHA256 -ReconcileCheckoutLineEndings } '.git'
        # Actual Git checkout fixture: index contains only the authenticated files.
        $git = (Get-Command git.exe -CommandType Application -ErrorAction Stop).Source
        & $git -C $root init -q
        if ($LASTEXITCODE -ne 0) { throw 'Git fixture init failed.' }
        Copy-Item -LiteralPath (Join-Path $src '.gitattributes') -Destination (Join-Path $root '.gitattributes')
        $paths = @($manifest.Files | ForEach-Object { $_.Path })
        & $git -C $root -c core.autocrlf=false add -- .gitattributes ReleaseManifest.json @paths
        if ($LASTEXITCODE -ne 0) { throw 'Git fixture index failed.' }
        & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $ManifestSHA256 -ValidateOnly
        $first = Join-Path $root 'ansible/playbooks/awx-smoke-test.yml'
        $second = Join-Path $root 'documentation/installation/installation-runbook-scripts/AWX-001.2-R09.ps1'
        $firstBytes = [IO.File]::ReadAllBytes($first)
        $secondBytes = [IO.File]::ReadAllBytes($second)
        $firstHash = (Get-FileHash -LiteralPath $first -Algorithm SHA256).Hash
        $secondHash = (Get-FileHash -LiteralPath $second -Algorithm SHA256).Hash
        [IO.File]::WriteAllBytes($first,(Add-Crlf $firstBytes))
        $crlfHash = (Get-FileHash -LiteralPath $first -Algorithm SHA256).Hash
        if ($crlfHash -eq $firstHash) { throw 'Fixture did not expand LF.' }
        Expect-Fail 'read-only validation rejects CRLF' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $ManifestSHA256 -ValidateOnly } 'File length mismatch'
        if ((Get-FileHash -LiteralPath $first -Algorithm SHA256).Hash -ne $crlfHash) { throw 'Validation modified a file.' }
        # A substantive mismatch elsewhere must block every planned repair.
        $bad = [byte[]]($secondBytes.Clone())
        $bad[0] = $bad[0] -bxor 1
        [IO.File]::WriteAllBytes($second,(Add-Crlf $bad))
        Expect-Fail 'substantive edit' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $ManifestSHA256 -ReconcileCheckoutLineEndings } 'Not an exact line-ending-only difference'
        if ((Get-FileHash -LiteralPath $first -Algorithm SHA256).Hash -ne $crlfHash) { throw 'Preflight failed to prevent writes.' }
        [IO.File]::WriteAllBytes($second,(Add-Crlf $secondBytes))
        Expect-Fail 'wrong independent manifest' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 ('0'*64) -ReconcileCheckoutLineEndings } 'Manifest authentication digest mismatch'
        if ((Get-FileHash -LiteralPath $first -Algorithm SHA256).Hash -ne $crlfHash) { throw 'Wrong manifest allowed writes.' }
        Expect-Fail 'conflicting validation/reconciliation flags' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $ManifestSHA256 -ValidateOnly -ReconcileCheckoutLineEndings } 'separate, non-installing'
        # A mismatched index must also block all planned reconciliation.
        $secondRelative = 'documentation/installation/installation-runbook-scripts/AWX-001.2-R09.ps1'
        [IO.File]::WriteAllBytes($second,$bad)
        & $git -C $root add -- $secondRelative
        if ($LASTEXITCODE -ne 0) { throw 'Git fixture index edit failed.' }
        [IO.File]::WriteAllBytes($second,(Add-Crlf $secondBytes))
        Expect-Fail 'mismatched Git index' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $ManifestSHA256 -ReconcileCheckoutLineEndings } 'Git index does not contain the exact approved blob'
        if ((Get-FileHash -LiteralPath $first -Algorithm SHA256).Hash -ne $crlfHash) { throw 'Wrong index allowed writes.' }
        [IO.File]::WriteAllBytes($second,$secondBytes)
        & $git -C $root add -- $secondRelative
        if ($LASTEXITCODE -ne 0) { throw 'Git fixture index restore failed.' }
        [IO.File]::WriteAllBytes($second,(Add-Crlf $secondBytes))
        & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $ManifestSHA256 -ReconcileCheckoutLineEndings
        if ((Get-FileHash -LiteralPath $first -Algorithm SHA256).Hash -ne $firstHash -or (Get-FileHash -LiteralPath $second -Algorithm SHA256).Hash -ne $secondHash) { throw 'Reconciliation did not restore exact bytes.' }
        & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $ManifestSHA256 -ReconcileCheckoutLineEndings
        foreach ($a in $inventory.Activities.PSObject.Properties.Name) {
            & $launcher -Activity $a -ManifestSHA256 $ManifestSHA256 -ValidateOnly
        }
        Write-Host 'NATIVE DIRECT REPOSITORY FIXTURE: PASS; no installation executed.'
    } finally { Pop-Location }
} finally {
    # Remove only the new uniquely named fixture; never remove source material.
    Remove-Item -LiteralPath $root -Recurse -Force
}
