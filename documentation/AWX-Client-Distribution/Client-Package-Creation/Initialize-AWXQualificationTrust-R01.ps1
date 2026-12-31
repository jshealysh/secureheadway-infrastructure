#requires -Version 5.1
#requires -RunAsAdministrator
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$PublicCertificatePath)
. (Join-Path $PSScriptRoot 'AWX-ReleaseAuthentication-R01.ps1')
Assert-AwxAdministrator
$path=Get-AwxSafeLocalPath $PublicCertificatePath
if([IO.Path]::GetExtension($path) -ine '.cer'){throw 'Public DER .cer required.'}
$raw=[IO.File]::ReadAllBytes($path)
if($raw.Length -gt 65536){throw 'Unexpected certificate size.'}
$cert=[Security.Cryptography.X509Certificates.X509Certificate2]::new($raw)
Assert-AwxCertificate $cert
if((Get-AwxHash $raw) -cne (Get-AwxHash $cert.RawData)){throw 'Exact public DER certificate required.'}
Write-Host "Subject: $($cert.Subject)"
Write-Host "Expires: $($cert.NotAfter)"
Write-Host "Certificate SHA256: $(Get-AwxHash $cert.RawData)"
if((Read-Host 'Have you independently compared this fingerprint with the signing workstation through a trusted channel (not the package) and authorized this qualification trust (Y/N)') -ine 'Y'){throw 'Trust not authorized.'}
$store=[Security.Cryptography.X509Certificates.X509Store]::new($script:AwxStoreName,'LocalMachine')
try{
    $store.Open([Security.Cryptography.X509Certificates.OpenFlags]::ReadWrite)
    if($store.Certificates.Count -gt 1 -or ($store.Certificates.Count -eq 1 -and ($store.Certificates[0].HasPrivateKey -or (Get-AwxHash $store.Certificates[0].RawData) -cne (Get-AwxHash $cert.RawData)))){throw 'Existing trust differs; no certificate replaced or removed.'}
    if(Test-Path -LiteralPath $script:AwxRoot){Assert-AwxProtectedDirectory $script:AwxRoot}
    else{$null=New-AwxProtectedDirectory $script:AwxRoot}
    foreach($name in @('AWX-ReleaseAuthentication-R01.ps1','Test-AWXClientPackage-R01.ps1')){
        $source=Get-AwxSafeLocalPath (Join-Path $PSScriptRoot $name)
        $dest=Get-AwxSafeLocalPath (Join-Path $script:AwxRoot $name)
        $bytes=[IO.File]::ReadAllBytes($source)
        if(Test-Path -LiteralPath $dest){
            if((Get-AwxHash ([IO.File]::ReadAllBytes($dest))) -cne (Get-AwxHash $bytes)){throw 'Existing verifier differs; no overwrite.'}
        }else{Write-AwxNewFile $dest $bytes}
        if((Get-AwxHash ([IO.File]::ReadAllBytes($dest))) -cne (Get-AwxHash $bytes)){throw 'Verifier copy differs.'}
    }
    if($store.Certificates.Count -eq 0){$store.Add($cert)}
}finally{$store.Close()}
$trusted=Get-AwxTrustedCertificate
if((Get-AwxHash $trusted.RawData) -cne (Get-AwxHash $cert.RawData)){throw 'Provisioned trust differs.'}
Write-Host "Trusted verifier: $(Join-Path $script:AwxRoot 'Test-AWXClientPackage-R01.ps1')"
Write-Host 'QUALIFICATION TRUST: PASS. Public certificate only; no general Windows root trust changed.'
