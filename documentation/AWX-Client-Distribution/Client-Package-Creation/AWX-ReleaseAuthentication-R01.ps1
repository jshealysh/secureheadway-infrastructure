# Independently trusted engineering/host bootstrap library. Not a package component.
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Security
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$script:AwxSubject='CN=Secure Headway AWX Qualification Release Signing'
$script:AwxStoreName='SecureHeadwayAWXRelease'
$script:AwxRoot=Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'SecureHeadway-AWXQualification'

function Assert-AwxWindows {
    if($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or -not [Environment]::Is64BitProcess){throw 'Use Windows PowerShell 5.1 x64.'}
}
function Assert-AwxAdministrator {
    Assert-AwxWindows
    $id=[Security.Principal.WindowsIdentity]::GetCurrent()
    try {if(-not ([Security.Principal.WindowsPrincipal]::new($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Elevated PowerShell required.'}}
    finally{$id.Dispose()}
}
function Get-AwxHash([byte[]]$Bytes){
    $h=[Security.Cryptography.SHA256]::Create()
    try{return [BitConverter]::ToString($h.ComputeHash($Bytes)).Replace('-','')}finally{$h.Dispose()}
}
function Get-AwxSafeLocalPath([string]$Path){
    if($Path -notmatch '^[A-Za-z]:\\' -or $Path.Substring(2).Contains(':')){throw 'Absolute fixed local drive path required.'}
    $full=[IO.Path]::GetFullPath($Path)
    if(([IO.DriveInfo]::new([IO.Path]::GetPathRoot($full))).DriveType -ne [IO.DriveType]::Fixed){throw 'Fixed local drive required.'}
    $cursor=$full
    while($cursor){
        if(Test-Path -LiteralPath $cursor){
            if((Get-Item -LiteralPath $cursor -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Redirected path rejected: $cursor"}
        }
        $next=[IO.Path]::GetDirectoryName($cursor)
        if(!$next -or $next -eq $cursor){break}
        $cursor=$next
    }
    return $full
}
function Write-AwxNewFile([string]$Path,[byte[]]$Bytes){
    $full=Get-AwxSafeLocalPath $Path
    $stream=[IO.File]::Open($full,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try{$stream.Write($Bytes,0,$Bytes.Length)}finally{$stream.Dispose()}
}
function Assert-AwxCertificate($Certificate,[switch]$Private){
    if($Certificate.Subject -cne $script:AwxSubject -or $Certificate.Issuer -cne $script:AwxSubject -or
        (Get-Date) -lt $Certificate.NotBefore -or (Get-Date) -ge $Certificate.NotAfter -or
        $Certificate.HasPrivateKey -ne [bool]$Private){throw 'Not a current qualification certificate of the expected role.'}
    $eku=@($Certificate.Extensions | Where-Object {$_.Oid.Value -eq '2.5.29.37'})
    if($eku.Count -ne 1 -or @($eku[0].EnhancedKeyUsages | Where-Object {$_.Value -eq '1.3.6.1.5.5.7.3.3'}).Count -ne 1){throw 'Code signing EKU required.'}
    $rsa=[Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPublicKey($Certificate)
    try{if($null -eq $rsa -or $rsa.KeySize -lt 3072){throw 'Qualification RSA key must be at least 3072 bits.'}}
    finally{if($rsa){$rsa.Dispose()}}
    if($Private){
        $key=[Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($Certificate)
        try{
            if($key -isnot [Security.Cryptography.RSACng] -or
                $key.Key.Provider.Provider -cne 'Microsoft Software Key Storage Provider' -or
                $key.Key.ExportPolicy -ne [Security.Cryptography.CngExportPolicies]::None){throw 'Expected non-exportable qualification software KSP key.'}
        }finally{if($key){$key.Dispose()}}
    }
}
function Get-AwxQualificationSigner {
    $matches=@(Get-ChildItem Cert:\CurrentUser\My | Where-Object {$_.Subject -ceq $script:AwxSubject})
    if($matches.Count -ne 1){throw 'Exactly one qualification signer is required in CurrentUser\My; run the signing identity procedure or review duplicates.'}
    Assert-AwxCertificate $matches[0] -Private
    return $matches[0]
}
function Get-AwxTrustedCertificate {
    $store=[Security.Cryptography.X509Certificates.X509Store]::new($script:AwxStoreName,'LocalMachine')
    try{
        $store.Open(([Security.Cryptography.X509Certificates.OpenFlags]::ReadOnly -bor [Security.Cryptography.X509Certificates.OpenFlags]::OpenExistingOnly))
        if($store.Certificates.Count -ne 1 -or $store.Certificates[0].HasPrivateKey){throw 'Exactly one independently provisioned public qualification certificate required.'}
        $cert=[Security.Cryptography.X509Certificates.X509Certificate2]::new($store.Certificates[0].RawData)
        Assert-AwxCertificate $cert
        return $cert
    }finally{$store.Close()}
}
function New-AwxCms([byte[]]$Manifest,$Signer){
    Assert-AwxCertificate $Signer -Private
    $cms=[Security.Cryptography.Pkcs.SignedCms]::new([Security.Cryptography.Pkcs.ContentInfo]::new($Manifest),$false)
    $signerInfo=[Security.Cryptography.Pkcs.CmsSigner]::new($Signer)
    $signerInfo.DigestAlgorithm=[Security.Cryptography.Oid]::new('2.16.840.1.101.3.4.2.1')
    $signerInfo.IncludeOption=[Security.Cryptography.X509Certificates.X509IncludeOption]::EndCertOnly
    $cms.ComputeSignature($signerInfo,$true)
    return ,$cms.Encode()
}
function Assert-AwxCms([byte[]]$Manifest,[byte[]]$Signature,$Trusted){
    Assert-AwxCertificate $Trusted
    $cms=[Security.Cryptography.Pkcs.SignedCms]::new()
    $cms.Decode($Signature)
    if($cms.Detached -or $cms.SignerInfos.Count -ne 1){throw 'Expected one encapsulated CMS signer.'}
    $si=$cms.SignerInfos[0]
    if($null -eq $si.Certificate -or (Get-AwxHash $si.Certificate.RawData) -cne (Get-AwxHash $Trusted.RawData) -or
        $si.DigestAlgorithm.Value -cne '2.16.840.1.101.3.4.2.1'){throw 'Untrusted signer or non-SHA256 CMS signature.'}
    $cms.CheckSignature($true)
    if((Get-AwxHash $cms.ContentInfo.Content) -cne (Get-AwxHash $Manifest)){throw 'CMS content differs from exact manifest bytes.'}
}
function Assert-AwxPackagePath([string]$Path){
    if($Path -cnotmatch '\A[A-Za-z0-9_-][A-Za-z0-9_.-]*(/[A-Za-z0-9_-][A-Za-z0-9_.-]*)*\z'){throw 'Unsafe archive path.'}
    foreach($part in $Path.Split('/')){
        if($part.EndsWith('.') -or $part.Split('.')[0] -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])$'){throw 'Unsafe Windows archive path.'}
    }
    if(@('Invoke-AWXComponent.ps1','ansible/playbooks/awx-smoke-test.yml','ReleaseManifest.json','ReleaseManifest.p7m') -cnotcontains $Path -and
       $Path -cnotmatch '\Adocumentation/(installation|architecture|operations)/[A-Za-z0-9_.-]+\.md\z' -and
       $Path -cnotmatch '\Adocumentation/installation/(installation-runbook-scripts|hardware-verification-scripts)/AWX-[A-Za-z0-9_.-]+\.(ps1|py|sh)\z'){throw "Unexpected package path: $Path"}
}
function Read-AwxArchive([string]$Path){
    $full=Get-AwxSafeLocalPath $Path
    if((Get-Item -LiteralPath $full).Length -gt 134217728){throw 'Archive too large for this qualification format.'}
    $stream=[IO.File]::Open($full,'Open','Read','Read')
    try{
        $zip=[IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Read,$true)
        try{
            if($zip.Entries.Count -lt 3 -or $zip.Entries.Count -gt 128){throw 'Unexpected ZIP entry count.'}
            $data=[Collections.Generic.Dictionary[string,byte[]]]::new([StringComparer]::OrdinalIgnoreCase)
            [long]$total=0
            foreach($entry in $zip.Entries){
                $name=$entry.FullName
                Assert-AwxPackagePath $name
                if($data.ContainsKey($name) -or $entry.Length -lt 1 -or $entry.Length -gt 16777216){throw 'Duplicate or excessive entry.'}
                $total+=$entry.Length
                if($total -gt 134217728){throw 'ZIP uncompressed size limit exceeded.'}
                $inputStream=$entry.Open()
                $out=[IO.MemoryStream]::new()
                try{
                    $buf=New-Object byte[] 65536
                    while(($n=$inputStream.Read($buf,0,$buf.Length)) -gt 0){
                        if($out.Length+$n -gt $entry.Length){throw 'ZIP entry expanded beyond declared length.'}
                        $out.Write($buf,0,$n)
                    }
                    if($out.Length -ne $entry.Length){throw 'ZIP entry length differs.'}
                    $data.Add($name,$out.ToArray())
                }finally{$out.Dispose();$inputStream.Dispose()}
            }
            return ,$data
        }finally{$zip.Dispose()}
    }finally{$stream.Dispose()}
}
function Assert-AwxPayload($Data,[switch]$Signed,$Trusted){
    if(-not $Data.ContainsKey('ReleaseManifest.json')){throw 'Release manifest absent.'}
    if($Signed){
        if(-not $Data.ContainsKey('ReleaseManifest.p7m')){throw 'Unsigned package.'}
        Assert-AwxCms $Data['ReleaseManifest.json'] $Data['ReleaseManifest.p7m'] $Trusted
    }elseif($Data.ContainsKey('ReleaseManifest.p7m')){throw 'Expected unsigned developer input.'}
    $manifest=([Text.UTF8Encoding]::new($false,$true)).GetString($Data['ReleaseManifest.json']) | ConvertFrom-Json
    if($manifest.Schema -cne 'SecureHeadway-AWX-ReleaseManifest-R01' -or
        $manifest.ReleaseId -cnotmatch '\A[A-Za-z0-9][A-Za-z0-9._-]{0,127}\z' -or $manifest.Files -isnot [array]){throw 'Invalid manifest.'}
    $names=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach($item in $manifest.Files){
        Assert-AwxPackagePath $item.Path
        if(@('ReleaseManifest.json','ReleaseManifest.p7m') -ccontains $item.Path -or -not $names.Add($item.Path) -or
            -not $Data.ContainsKey($item.Path) -or $item.SHA256 -cnotmatch '\A[A-F0-9]{64}\z' -or
            ($item.Bytes -isnot [int] -and $item.Bytes -isnot [long]) -or $Data[$item.Path].Length -ne $item.Bytes -or
            (Get-AwxHash $Data[$item.Path]) -cne $item.SHA256){throw "Manifest component differs: $($item.Path)"}
        if(@($Data.Keys | Where-Object {$_ -ceq $item.Path}).Count -ne 1){throw 'Archive path case differs from manifest.'}
    }
    $metadata=@('ReleaseManifest.json');if($Signed){$metadata+='ReleaseManifest.p7m'}
    foreach($name in $metadata){
        if(@($Data.Keys | Where-Object {$_ -ceq $name}).Count -ne 1){throw 'Metadata case differs.'}
    }
    if($Data.Count -ne ($names.Count+$metadata.Count)){throw 'Unexpected ZIP entries.'}
    foreach($required in @('Invoke-AWXComponent.ps1','ansible/playbooks/awx-smoke-test.yml','documentation/installation/AWX-Installation-Runbook.md','documentation/operations/AWX-Recovery-Runbook.md')){
        if(-not $names.Contains($required)){throw "Required package entry absent: $required"}
    }
    return $manifest
}
function Assert-AwxProtectedDirectory([string]$Path){
    $full=Get-AwxSafeLocalPath $Path
    $acl=Get-Acl -LiteralPath $full
    $owner=$acl.GetOwner([Security.Principal.SecurityIdentifier]).Value
    $rules=@($acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier]))
    if(-not $acl.AreAccessRulesProtected -or $owner -notin @('S-1-5-32-544','S-1-5-18') -or $rules.Count -ne 2){throw 'Qualification directory ACL/owner is not approved.'}
    foreach($sid in @('S-1-5-32-544','S-1-5-18')){
        $r=@($rules | Where-Object {$_.IdentityReference.Value -eq $sid -and $_.AccessControlType -eq 'Allow' -and
            $_.FileSystemRights -eq [Security.AccessControl.FileSystemRights]::FullControl -and
            $_.InheritanceFlags -eq ([Security.AccessControl.InheritanceFlags]::ContainerInherit -bor [Security.AccessControl.InheritanceFlags]::ObjectInherit) -and
            $_.PropagationFlags -eq [Security.AccessControl.PropagationFlags]::None -and -not $_.IsInherited})
        if($r.Count -ne 1){throw 'Qualification directory ACL differs.'}
    }
}
function New-AwxProtectedDirectory([string]$Path){
    $full=Get-AwxSafeLocalPath $Path
    if(Test-Path -LiteralPath $full){throw 'Protected destination already exists.'}
    $acl=[Security.AccessControl.DirectorySecurity]::new()
    $acl.SetSecurityDescriptorSddlForm('O:BAG:BAD:P(A;OICI;FA;;;BA)(A;OICI;FA;;;SY)')
    $null=[IO.Directory]::CreateDirectory($full,$acl)
    Assert-AwxProtectedDirectory $full
    return $full
}
