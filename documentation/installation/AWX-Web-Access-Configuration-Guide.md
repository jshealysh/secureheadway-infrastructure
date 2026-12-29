# AWX Web Access Configuration Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-008 activities](AWX-Installation-Runbook.md#112-installation-activities)

[Return to AWX application installation](AWX-Application-Installation-Guide.md#awx-0087--configure-nginx-and-https-access) · [Return to Section 11](AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008)

## Overview

After AWX-008.7 passes, use the HTTPS URL and public certificate printed by the script. For the reference configuration the URL is `https://172.16.0.19`; use the actual URL for your installation. No SSH tunnel is required.

The current AWX-008 procedure uses a temporary self-signed server certificate (introduced in the earlier reference implementation). It is not a CA, and it does not require a PKI server. Its private key remains on Ubuntu. Only trust the verified public certificate on Windows accounts that require access; never disable certificate validation.

## 1. Verify the certificate

On the Hyper-V host, locate `AWX-008-ServerCertificate.cer` in the installation's Verification directory (printed during Step 7). Compare its SHA-256 with the Step 7 output and the verified guest evidence. If using a separate development workstation, securely transfer **only** the public .cer file and confirm its expected SHA-256 through a trusted separate channel from the Hyper-V host. Do not transfer the private key or Kubernetes Secrets.

For each Windows account requiring access, open PowerShell under that account and enter the full public certificate path and the verified SHA-256 (64 hexadecimal characters):

```powershell
$CertificatePath = Read-Host 'Full path to the AWX public .cer file'
$ExpectedSHA256 = (Read-Host 'Verified certificate SHA256 from AWX-008.7').Trim()
if ($ExpectedSHA256 -notmatch '^[A-Fa-f0-9]{64}$' -or
    !(Test-Path -LiteralPath $CertificatePath -PathType Leaf)) {
    throw 'Invalid certificate file or expected checksum.'
}
if ((Get-FileHash -LiteralPath $CertificatePath -Algorithm SHA256).Hash -ine $ExpectedSHA256) {
    throw 'Certificate integrity mismatch. Do not trust this certificate.'
}
$Certificate = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($CertificatePath)
$Certificate | Select-Object Subject, Issuer, NotBefore, NotAfter, Thumbprint
$Certificate.Extensions | ForEach-Object {
    [pscustomobject]@{ Name = $_.Oid.FriendlyName; Value = $_.Format($true) }
}
```

Verify the subject/IP SAN matches your AWX URL, the certificate is currently valid and the basic constraints indicate it is not a CA. Stop if anything differs. Do not trust certificates copied from an unverified browser prompt.

## 2. Explicitly trust the certificate

If the verified certificate is correct and you choose to trust it, run the following in the **same PowerShell window**:

```powershell
if ((Get-FileHash -LiteralPath $CertificatePath -Algorithm SHA256).Hash -ine $ExpectedSHA256) {
    throw 'Certificate changed.'
}
if ((Read-Host 'Trust this verified AWX certificate for the current Windows user? (Y/N)') -ne 'Y') {
    throw 'Certificate trust not authorized.'
}
Import-Certificate -FilePath $CertificatePath -CertStoreLocation Cert:\CurrentUser\Root
```

This installs the public certificate in the current user's trust store, not the computer-wide store. Windows browsers that use Windows certificate trust should then accept the exact certificate for its IP. If a browser uses a separate trust store or reports an error, stop and review; do not bypass the warning. Keep the certificate thumbprint for removal when the certificate is replaced, expires, or the server is retired. Do not import a CA private key or a server private key.

Step 8 also verifies HTTPS from the Hyper-V host's installation account, even if you choose to log in from another workstation. Trust the certificate in that account as well.

## 3. Retrieve the initial administrator password privately

Use the verified Ubuntu VM console or the existing, trusted SSH session. Do not run the next command in a recorded terminal, screenshot, transcript or chat. The command returns the generated AWX administrator password only on your screen.

```bash
sudo k3s kubectl -n awx get secret awx-admin-password -o jsonpath='{.data.password}' | base64 -d
printf '\n'
```

Use the password directly in the browser. Do not copy it into documentation or chat. Store it securely and plan credential management during controller configuration.

## 4. Sign in

1. Open the HTTPS URL printed in AWX-008.7.
2. Check that the browser reports no TLS certificate warning.
3. Sign in as `admin` with the generated password.
4. Verify that the AWX dashboard opens.
5. Return to the Hyper-V host and run the [AWX-008 R08 fresh-install launcher](AWX-Application-Installation-Guide.md#3-run-awx-008-r08) (use the archived R03 guide for historical evidence) for Step 8. Confirm successful browser login only if you actually completed it.

If Microsoft Edge still shows a certificate warning after the correct certificate has been imported into the browser user's Windows trust store, first verify the certificate and confirm the HTTPS API responds successfully without bypassing certificate checks. If InPrivate works without a warning but the normal browser session does not, save any open work, enter `edge://restart` in the Edge address bar, and reopen the AWX URL. This resolved the reference installation's stale browser trust state without deleting browsing history or changing security settings. If the warning persists, stop and review; do not sign in until it is resolved.

If the browser cannot connect, reports a certificate warning, or rejects the credentials, stop and collect only sanitized error details. Do not disable TLS, reveal the initial password, or change the AWX Secret to pass verification.

## 5. Future PKI

The temporary certificate is scoped to the verified static IP and expires after 365 days. Replacing it with a customer/PKI-issued certificate and a stable DNS name is deferred to a separate reviewed change after AWX-010. No PKI installation is required for this reference test. Do not expose this local development system publicly.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-008 activities](AWX-Installation-Runbook.md#112-installation-activities) · [Next after successful browser login: AWX-008.8](AWX-Application-Installation-Guide.md#awx-0088--verify-browser-access-and-administrator-login)
