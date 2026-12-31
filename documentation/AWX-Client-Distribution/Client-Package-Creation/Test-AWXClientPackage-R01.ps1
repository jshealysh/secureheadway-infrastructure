#requires -Version 5.1
#requires -RunAsAdministrator
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$PackagePath)
. (Join-Path $PSScriptRoot 'AWX-ReleaseAuthentication-R01.ps1')
Assert-AwxAdministrator
Assert-AwxProtectedDirectory $script:AwxRoot
if((Get-AwxSafeLocalPath $PSScriptRoot) -ine $script:AwxRoot){throw 'Run the independently provisioned verifier from its protected location, not from the package.'}
$trusted=Get-AwxTrustedCertificate
$data=Read-AwxArchive $PackagePath
$manifest=Assert-AwxPayload $data -Signed -Trusted $trusted
# Only after complete authentication, stage the exact verified bytes to a new
# admin/SYSTEM-only local directory. Never extract path names unchecked.
$target=New-AwxProtectedDirectory (Join-Path $script:AwxRoot ($manifest.ReleaseId+'-'+[guid]::NewGuid().ToString('N')))
try{
    foreach($name in $data.Keys){
        $dest=Get-AwxSafeLocalPath (Join-Path $target ($name.Replace('/','\')))
        $null=[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
        Write-AwxNewFile $dest $data[$name]
        if((Get-AwxHash ([IO.File]::ReadAllBytes($dest))) -cne (Get-AwxHash $data[$name])){throw 'Staged file differs.'}
    }
    $files=@(Get-ChildItem -LiteralPath $target -Recurse -File -Force)
    if($files.Count -ne $data.Count){throw 'Staged closure differs.'}
    Assert-AwxProtectedDirectory $target
    Write-Host "SIGNED PACKAGE AUTHENTICATION: PASS | $($manifest.ReleaseId) | $($files.Count) files"
    Write-Host "Verified installation root: $target"
    Write-Host "Open: $(Join-Path $target 'documentation\installation\AWX-Installation-Runbook.md')"
    Write-Host "In elevated PowerShell: Set-Location -LiteralPath '$target'"
    Write-Host 'No installer was executed. Follow the runbook only from this verified root.'
}catch{Write-Host "STAGING FAILED; do not execute files in $target";throw}
