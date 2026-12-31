#requires -Version 5.1
# Read-only native tests; use the actual signed qualification ZIP and independently
# obtained public certificate. No certificate store changes or installation.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$SignedPackagePath,[Parameter(Mandatory=$true)][string]$PublicCertificatePath)
. (Join-Path (Split-Path $PSScriptRoot -Parent) 'AWX-ReleaseAuthentication-R01.ps1')
Assert-AwxWindows
$cert=[Security.Cryptography.X509Certificates.X509Certificate2]::new([IO.File]::ReadAllBytes((Get-AwxSafeLocalPath $PublicCertificatePath)))
Assert-AwxCertificate $cert
$data=Read-AwxArchive $SignedPackagePath
$manifest=Assert-AwxPayload $data -Signed -Trusted $cert
if($manifest.ReleaseId -cne 'AWX-LOCAL-QUALIFICATION-20261231-R20' -or $data.Count -ne 59){throw 'Unexpected qualified package.'}
Write-Host 'PASS: native CMS and all 59 archive entries.'
function Reject-Awx([string]$Label,[scriptblock]$Test){
    $rejected=$false
    try{& $Test | Out-Null}catch{$rejected=$true;Write-Host "PASS rejection: $Label"}
    if(-not $rejected){throw "Unexpected acceptance: $Label"}
}
function Copy-AwxData {
    $copy=[Collections.Generic.Dictionary[string,byte[]]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach($name in $data.Keys){$copy.Add($name,[byte[]]$data[$name].Clone())}
    return ,$copy
}
$bad=Copy-AwxData;$null=$bad.Remove('ReleaseManifest.p7m')
Reject-Awx 'unsigned archive' {Assert-AwxPayload $bad -Signed -Trusted $cert}
$bad=Copy-AwxData;$bad['ReleaseManifest.json'][0]=0
Reject-Awx 'changed manifest' {Assert-AwxPayload $bad -Signed -Trusted $cert}
$bad=Copy-AwxData;$bad['ReleaseManifest.p7m'][0]=0
Reject-Awx 'changed CMS' {Assert-AwxPayload $bad -Signed -Trusted $cert}
$bad=Copy-AwxData;$bad['Invoke-AWXComponent.ps1'][0]=0
Reject-Awx 'changed launcher' {Assert-AwxPayload $bad -Signed -Trusted $cert}
$bad=Copy-AwxData;$null=$bad.Remove('Invoke-AWXComponent.ps1')
Reject-Awx 'missing component' {Assert-AwxPayload $bad -Signed -Trusted $cert}
$bad=Copy-AwxData;$bad.Add('README-secret.txt',[byte[]](1,2))
Reject-Awx 'unexpected entry' {Assert-AwxPayload $bad -Signed -Trusted $cert}
foreach($name in @('../escape','C:/bad','documentation/installation/CON.md','documentation/installation/foo.md.','.git/config')){
    Reject-Awx "unsafe path $name" {Assert-AwxPackagePath $name}
}
Write-Host 'NATIVE SIGNING NEGATIVE TESTS: PASS. No installer or trust store modified.'
