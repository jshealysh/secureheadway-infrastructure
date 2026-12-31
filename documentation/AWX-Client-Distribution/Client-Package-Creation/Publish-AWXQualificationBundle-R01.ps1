#requires -Version 5.1
# Developer-only. Builds exact approved bytes then signs locally. Never deploys.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$OutputDirectory)
. (Join-Path $PSScriptRoot 'AWX-ReleaseAuthentication-R01.ps1')
Assert-AwxWindows
$output=Get-AwxSafeLocalPath $OutputDirectory
if(-not (Test-Path -LiteralPath $output -PathType Container)){throw 'Use an existing private output directory.'}
$signer=Get-AwxQualificationSigner
$pub=[Security.Cryptography.X509Certificates.X509Certificate2]::new($signer.RawData)
$profile=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'AWX-Client-Qualification-Build-Profile-R01.json') -Raw | ConvertFrom-Json
if($profile.SourceCommit -cne '735d1710bc6ac2077b05cba681fedd381776aa4b' -or
    $profile.ReleaseId -cne 'AWX-LOCAL-QUALIFICATION-20261231-R20' -or
    $profile.ManifestSHA256 -cne '48C9E360B5CEACC0A607836EBD844319EEAAD83293BAEB61904789DC41AAC86D' -or $profile.FileCount -ne 57){throw 'Unexpected approved R20 profile.'}
$final=Join-Path $output 'SecureHeadway-AWX-R20-SIGNED-QUALIFICATION.zip'
if(Test-Path -LiteralPath $final){throw 'Signed output exists; no overwrite.'}
Write-Host "Signer certificate SHA256: $(Get-AwxHash $pub.RawData)"
if((Read-Host 'Build and sign this exact R20 internal qualification payload (Y/N)') -ine 'Y'){throw 'Signing canceled.'}
$python=(Get-Command python.exe -CommandType Application -ErrorAction Stop).Source
$scratch=Join-Path $output ('.awx-sign-'+[guid]::NewGuid().ToString('N'))
$null=[IO.Directory]::CreateDirectory($scratch)
try{
    $unsigned=Join-Path $scratch 'R20-UNSIGNED.zip'
    & $python (Join-Path $PSScriptRoot 'Build-AWXClientBundle-R01.py') --output $unsigned
    if($LASTEXITCODE -ne 0){throw 'Approved payload build failed.'}
    $data=Read-AwxArchive $unsigned
    $manifest=Assert-AwxPayload $data
    if($manifest.ReleaseId -cne $profile.ReleaseId -or $manifest.Files.Count -ne $profile.FileCount -or
        (Get-AwxHash $data['ReleaseManifest.json']) -cne $profile.ManifestSHA256){throw 'Not the approved R20 manifest; refusing to sign.'}
    [byte[]]$signature=New-AwxCms $data['ReleaseManifest.json'] $signer
    $data.Add('ReleaseManifest.p7m',$signature)
    $null=Assert-AwxPayload $data -Signed -Trusted $pub
    $tmp=Join-Path $scratch 'signed.zip'
    $stream=[IO.File]::Open($tmp,'CreateNew','Write','None')
    try{
        $zip=[IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Create,$true)
        try{
            foreach($name in @($data.Keys | Sort-Object)){
                $entry=$zip.CreateEntry($name,[IO.Compression.CompressionLevel]::Optimal)
                $out=$entry.Open()
                try{$out.Write($data[$name],0,$data[$name].Length)}finally{$out.Dispose()}
            }
        }finally{$zip.Dispose()}
    }finally{$stream.Dispose()}
    $readback=Read-AwxArchive $tmp
    $null=Assert-AwxPayload $readback -Signed -Trusted $pub
    if($readback.Count -ne $data.Count){throw 'Signed archive closure differs.'}
    foreach($name in $data.Keys){
        if((Get-AwxHash $readback[$name]) -cne (Get-AwxHash $data[$name])){throw 'Signed readback differs.'}
    }
    [IO.File]::Move($tmp,$final)
    Write-Host "Signed qualification archive: $final"
    Write-Host "SHA256: $((Get-FileHash -LiteralPath $final -Algorithm SHA256).Hash)"
    Write-Host 'QUALIFICATION SIGNING: PASS. 59 entries; internal qualification only.'
    # Remove only the two known temporary objects after successful publication.
    try{
        Remove-Item -LiteralPath $unsigned
        [IO.Directory]::Delete($scratch,$false)
    }catch{Write-Warning "Signed archive verified; temporary cleanup needs review: $scratch"}
}catch{Write-Host "SIGNING FAILED; review private staging $scratch. Do not distribute incomplete output.";throw}
