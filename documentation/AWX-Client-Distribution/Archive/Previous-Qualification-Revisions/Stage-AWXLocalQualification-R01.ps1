#requires -Version 5.1
# Build an uncompressed private local qualification directory; never install infrastructure.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$RepositoryRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('\A[0-9a-f]{40}\z')][string]$SourceCommit,
    [Parameter(Mandatory=$true)][string]$Destination
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$expected='72E3E13CACE7056E1C47D600AA7F2167E658427C02ED61E180CB86889E550F34'
$repo=(Get-Item -LiteralPath $RepositoryRoot -Force).FullName
$dest=[IO.Path]::GetFullPath($Destination)
function Check-LocalDirectory([string]$Path){
    $cursor=$Path
    while($cursor){
        $item=Get-Item -LiteralPath $cursor -Force
        if(!$item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw "Unsafe directory: $cursor"}
        $parent=[IO.Path]::GetDirectoryName($cursor)
        if(!$parent -or $parent -eq $cursor){break}
        $cursor=$parent
    }
}
if($dest -notmatch '^[A-Za-z]:\\' -or $repo -notmatch '^[A-Za-z]:\\'){throw 'Use local drive paths.'}
Check-LocalDirectory $repo
Check-LocalDirectory ([IO.Path]::GetDirectoryName($dest))
if(Test-Path -LiteralPath $dest){throw 'Destination already exists. Select a new directory.'}
$git=(Get-Command git.exe -CommandType Application -ErrorAction Stop).Source
$manifestPath=Join-Path $PSScriptRoot 'AWX-Local-Qualification-Manifest-R01.json'
$bytes=[IO.File]::ReadAllBytes($manifestPath)
$hasher=[Security.Cryptography.SHA256]::Create()
try{ $actual=[BitConverter]::ToString($hasher.ComputeHash($bytes)).Replace('-','') }finally{ $hasher.Dispose() }
if($actual -cne $expected){throw 'Qualification manifest digest differs.'}
$manifest=[Text.UTF8Encoding]::new($false,$true).GetString($bytes) | ConvertFrom-Json
if($manifest.Schema -cne 'SecureHeadway-AWX-ReleaseManifest-R01' -or $manifest.ReleaseId -cne 'AWX-LOCAL-QUALIFICATION-20261230-R01' -or $manifest.Files.Count -ne 56){throw 'Unexpected manifest.'}
# Resolve only from the approved commit's Git blobs, never checkout text or a moving branch.
$seen=@{}
foreach($entry in $manifest.Files){
    if($entry.Path -cnotmatch '\A[A-Za-z0-9_-][A-Za-z0-9_.-]*(/[A-Za-z0-9_-][A-Za-z0-9_.-]*)*\z' -or $entry.SHA256 -cnotmatch '\A[0-9A-F]{64}\z' -or $entry.Bytes -lt 0 -or $seen.ContainsKey($entry.Path)){throw 'Invalid or duplicate manifest entry.'}
    $seen[$entry.Path]=$true
}
New-Item -ItemType Directory -Path $dest -ErrorAction Stop | Out-Null
try {
    foreach($entry in $manifest.Files){
        $to=Join-Path $dest ($entry.Path.Replace('/','\'))
        $parent=[IO.Path]::GetDirectoryName($to)
        [IO.Directory]::CreateDirectory($parent) | Out-Null
        Check-LocalDirectory $parent
        $pi=New-Object Diagnostics.ProcessStartInfo
        $pi.FileName=$git
        $pi.WorkingDirectory=$repo
        $pi.Arguments='cat-file blob '+$SourceCommit+':'+$entry.Path
        $pi.UseShellExecute=$false
        $pi.RedirectStandardOutput=$true
        $pi.CreateNoWindow=$true
        $proc=[Diagnostics.Process]::Start($pi)
        try{
            $file=[IO.File]::Open($to,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
            try{$proc.StandardOutput.BaseStream.CopyTo($file)}finally{$file.Dispose()}
            $proc.WaitForExit()
            if($proc.ExitCode -ne 0){throw "Git blob extraction failed: $($entry.Path)"}
        }finally{$proc.Dispose()}
        if((Get-Item -LiteralPath $to).Length -ne $entry.Bytes -or (Get-FileHash -LiteralPath $to -Algorithm SHA256).Hash -cne $entry.SHA256){throw "Blob integrity differs: $($entry.Path)"}
    }
    $final=Join-Path $dest 'ReleaseManifest.json'
    [IO.File]::WriteAllBytes($final,$bytes)
    if((Get-FileHash -LiteralPath $final -Algorithm SHA256).Hash -cne $expected){throw 'Written manifest differs.'}
    Write-Host "LOCAL QUALIFICATION STAGING: PASS | $dest | 56 files plus manifest"
    Write-Host "Manifest SHA256: $expected"
    Write-Host 'No installation, customer ZIP or VM changes performed.'
}catch{
    Write-Host "STAGING FAIL: preserve the incomplete directory; do not use it: $dest"
    throw
}
