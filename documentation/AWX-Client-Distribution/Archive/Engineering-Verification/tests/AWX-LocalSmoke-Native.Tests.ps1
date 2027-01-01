# Native non-infrastructure qualification fixture. Run on isolated Windows PowerShell 5.1 x64 elevated.
# The source tree must be trusted and supplied explicitly. Never use a live installation folder as fixture.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$SourceRoot,
      [Parameter(Mandatory=$true)][string]$PrivateFixtureParent)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$src = [IO.Path]::GetFullPath($SourceRoot)
$parent = Get-Item -LiteralPath $PrivateFixtureParent -Force
if (-not $parent.PSIsContainer -or ($parent.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Trusted private local fixture parent required.' }
$root = Join-Path $parent.FullName ('AWX Local Smoke Fixture '+[guid]::NewGuid().ToString('N'))
$inventory = Get-Content -LiteralPath (Join-Path $src 'documentation/AWX-Client-Distribution/AWX-Local-Component-Inventory-R02.json') -Raw | ConvertFrom-Json
$manifestPath = Join-Path $root 'ReleaseManifest.json'
$launcher = Join-Path $root 'Invoke-AWXComponent.ps1'
$utf8 = [Text.UTF8Encoding]::new($false)
function Save-Manifest($entries) {
    $data = [ordered]@{Schema='SecureHeadway-AWX-ReleaseManifest-R01';ReleaseId='local-smoke-fixture';Files=@($entries)}
    [IO.File]::WriteAllText($manifestPath,($data | ConvertTo-Json -Depth 8),$utf8)
    return (Get-FileHash -LiteralPath $manifestPath -Algorithm SHA256).Hash
}
function Expect-Fail([string]$Name,[scriptblock]$Operation,[string]$ExpectedMessage) {
    $caught=$null
    try { & $Operation } catch { $caught=$_ }
    if ($null -eq $caught -or $caught.Exception.Message -notlike "*$ExpectedMessage*") {
        throw "Expected fail-closed fixture '$Name' with '$ExpectedMessage'; got $caught"
    }
    Write-Host "PASS: $Name"
}
New-Item -ItemType Directory -Path $root | Out-Null
try {
    $entries = @()
    foreach ($f in $inventory.Files) {
        $from = Join-Path $src $f.Path
        $to = Join-Path $root $f.Path
        if ((Get-FileHash -LiteralPath $from -Algorithm SHA256).Hash -ne $f.SHA256) { throw "Source mismatch: $($f.Path)" }
        New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($to)) -Force | Out-Null
        Copy-Item -LiteralPath $from -Destination $to
        $entries += [pscustomobject]@{Path=$f.Path;SHA256=$f.SHA256;Bytes=$f.Bytes}
    }
    $digest = Save-Manifest $entries
    Push-Location -LiteralPath $parent.FullName
    try {
        foreach ($a in $inventory.Activities.PSObject.Properties.Name) {
            & $launcher -Activity $a -ManifestSHA256 $digest -ValidateOnly
            Write-Host "PASS: $a validated from distinct working directory"
        }
        foreach ($a in @('AWX-001.1.1','AWX-001.2','AWX-001.3','AWX-001.4','AWX-001.5','AWX-001.6','AWX-002.2.2')) {
            $result = (& $launcher -Activity $a -ManifestSHA256 $digest -PrepareOnly 6>&1 | Out-String)
            $childName = [IO.Path]::GetFileNameWithoutExtension($inventory.Activities.$a[1]).Replace('-R',' R')
            if ($result -notmatch 'PREPARATION PASS' -or $result -notmatch 'Executable execution: NOT PERFORMED' -or
                $result.Contains("=== BEGIN $childName")) { throw "Preparation marker mismatch: $a" }
            Write-Host "PASS: $a preparation-only; child not dispatched"
        }
        Expect-Fail 'unknown activity' { & $launcher -Activity 'arbitrary.ps1' -ManifestSHA256 $digest -ValidateOnly } 'Unknown activity'
        Expect-Fail 'wrong expected digest' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 ('0'*64) -ValidateOnly } 'Manifest authentication digest mismatch'
        Expect-Fail 'invalid interval' { & $launcher -Activity 'AWX-001.3' -ManifestSHA256 $digest -PrepareOnly -EventLookbackDays '7' } 'Lookback must be an integer'
        $target = Join-Path $root $entries[0].Path
        $original = [IO.File]::ReadAllBytes($target)
        [IO.File]::AppendAllText($target,'tamper')
        Expect-Fail 'tamper' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $digest -ValidateOnly } 'File length mismatch'
        [IO.File]::WriteAllBytes($target,$original)
        Remove-Item -LiteralPath $target
        Expect-Fail 'missing file' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $digest -ValidateOnly } ($entries[0].Path.Replace('/','\'))
        [IO.File]::WriteAllBytes($target,$original)
        $d = Save-Manifest (@($entries | Select-Object -Skip 1))
        Expect-Fail 'missing manifest member' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $d -ValidateOnly } 'Malformed or incomplete release manifest'
        $d = Save-Manifest ($entries + $entries[0])
        Expect-Fail 'duplicate path' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $d -ValidateOnly } 'Duplicate path'
        $wrong = @($entries | ForEach-Object { $_ | Select-Object Path,SHA256,Bytes })
        $wrong[0].SHA256='0'*64
        $d = Save-Manifest $wrong
        Expect-Fail 'mixed revision' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $d -ValidateOnly } 'Wrong approved revision'
        $d = Save-Manifest ($entries + [pscustomobject]@{Path='../escape.ps1';SHA256=('0'*64);Bytes=0})
        Expect-Fail 'path escape' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $d -ValidateOnly } 'Unexpected release component'
        $d = Save-Manifest ($entries + [pscustomobject]@{Path=$entries[0].Path.ToUpperInvariant();SHA256=$entries[0].SHA256;Bytes=$entries[0].Bytes})
        Expect-Fail 'case duplicate' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $d -ValidateOnly } 'Duplicate path'
        # Direct wrapper checks use preparation-only, never dispatch an installer.
        $wrapper = Join-Path $root $inventory.Activities.'AWX-001.2'[0]
        $child = Join-Path $root $inventory.Activities.'AWX-001.2'[1]
        Expect-Fail 'non-Boolean approval' { & $wrapper -ComputerName $env:COMPUTERNAME -ExecutionApproved 'false' -ExecutablePath $child } 'ExecutionApproved must be Boolean'
        Expect-Fail 'wrong host name' { & $wrapper -ComputerName 'WRONG-FIXTURE-HOST' -ExecutionApproved $false -ExecutablePath $child } 'Missing or inconsistent'
        Expect-Fail 'wrong child path' { & $wrapper -ComputerName $env:COMPUTERNAME -ExecutionApproved $false -ExecutablePath $launcher } 'Expected verified local sibling'
        $d = Save-Manifest ($entries + [pscustomobject]@{Path='documentation/installation/Bad.md';SHA256='bad';Bytes=0})
        Expect-Fail 'malformed hash' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $d -ValidateOnly } 'Malformed manifest file entry'
        $d = Save-Manifest $entries
        $originalDir = Join-Path $root 'ansible'
        $movedDir = Join-Path $root 'ansible-fixture-original'
        Move-Item -LiteralPath $originalDir -Destination $movedDir
        try {
            New-Item -ItemType Junction -Path $originalDir -Target $movedDir | Out-Null
            Expect-Fail 'reparse ancestor' { & $launcher -Activity 'AWX-001.2' -ManifestSHA256 $d -ValidateOnly } 'Reparse point rejected'
        } finally {
            if (Test-Path -LiteralPath $originalDir) { [IO.Directory]::Delete($originalDir) }
            Move-Item -LiteralPath $movedDir -Destination $originalDir
        }
    } finally { Pop-Location }
    Write-Host 'NATIVE FIXTURE: PASS (no installation, VM or guest operation executed)'
} finally {
    # Delete only this unique fixture directory created above.
    Remove-Item -LiteralPath $root -Recurse -Force
}
