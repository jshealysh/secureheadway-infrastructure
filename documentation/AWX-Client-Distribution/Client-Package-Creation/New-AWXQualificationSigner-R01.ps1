#requires -Version 5.1
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$PublicCertificatePath)
. (Join-Path $PSScriptRoot 'AWX-ReleaseAuthentication-R01.ps1')
Assert-AwxWindows
$path=Get-AwxSafeLocalPath $PublicCertificatePath
if([IO.Path]::GetExtension($path) -ine '.cer' -or (Test-Path -LiteralPath $path)){throw 'Specify a NEW .cer file in an existing private local directory.'}
if(-not (Test-Path -LiteralPath ([IO.Path]::GetDirectoryName($path)) -PathType Container)){throw 'Certificate output directory must exist.'}
$matches=@(Get-ChildItem Cert:\CurrentUser\My | Where-Object {$_.Subject -ceq $script:AwxSubject})
if($matches.Count -gt 1){throw 'Multiple qualification certificates; review manually.'}
if($matches.Count -eq 0){
    if((Read-Host 'Create a non-exportable, 90-day qualification signing key in this Windows account (Y/N)') -ine 'Y'){throw 'Canceled.'}
    $cert=New-SelfSignedCertificate -Type CodeSigningCert -Subject $script:AwxSubject -FriendlyName 'Secure Headway AWX Qualification ONLY' `
        -CertStoreLocation 'Cert:\CurrentUser\My' -KeyAlgorithm RSA -KeyLength 3072 -HashAlgorithm SHA256 `
        -Provider 'Microsoft Software Key Storage Provider' -KeyExportPolicy NonExportable -NotAfter (Get-Date).AddDays(90)
}else{$cert=$matches[0]}
Assert-AwxCertificate $cert -Private
Write-AwxNewFile $path ($cert.Export([Security.Cryptography.X509Certificates.X509ContentType]::Cert))
Write-Host "Qualification public certificate: $path"
Write-Host "Certificate SHA256: $(Get-AwxHash $cert.RawData)"
Write-Host "Expires: $($cert.NotAfter)"
Write-Host 'QUALIFICATION SIGNER: PASS. Private key remains in CurrentUser\My on this workstation. Do not export a PFX.'
