# AWX local installation qualification — R02

## Direct execution on the Hyper-V host

The authoritative repository already includes the installation closure and root manifest. No separate staging directory, copy, or customer ZIP is required. The earlier staged-directory R01 procedure and immutable source remain historical; do not mix manifests or launcher revisions.

Update the trusted repository using your normal Git workflow, for example `git pull --rebase`. Resolve conflicts before continuing. Use a new isolated AWX installation target; never target an existing reference AWX or PKI VM. Open [AWX Installation Runbook, Section 2.1](../../../installation/AWX-Installation-Runbook.md#21-installation-activities) directly in VS Code. In elevated 64-bit Windows PowerShell 5.1, remain in the repository root.

Independently authenticate the hashes below against the publication record or another trusted delivery channel; these values in the same repository are not independent authentication.

```powershell
$env:SECUREHEADWAY_AWX_MANIFEST_SHA256 = '5C9DDB7CDAF9631B58092C466B96245AAA64D472185A9C035026A3B5E58BDB57'
$ExpectedLauncher = 'F79626BD986F9D0591A0AEA3A6933F59DE2EBB6FE176FD1183B34CFEDFB6147F'
if ((Get-FileHash -LiteralPath .\ReleaseManifest.json -Algorithm SHA256).Hash -ne $env:SECUREHEADWAY_AWX_MANIFEST_SHA256) { throw 'Manifest mismatch' }
if ((Get-FileHash -LiteralPath .\Invoke-AWXComponent.ps1 -Algorithm SHA256).Hash -ne $ExpectedLauncher) { throw 'Launcher mismatch' }
```

For an existing checkout that was previously configured to use CRLF, execute the runbook's explicit one-time reconciliation check. Exact-byte checkouts or extracted packages may use `-ValidateOnly`. Reconciliation does not dispatch an installer and only converts manifest-listed files whose conversion produces their exact authenticated bytes and whose Git index matches the approved blob. Git refreshes only the reconciled paths without staging content changes. No other modification is accepted.

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-001.2' -ReconcileCheckoutLineEndings
```

Retain the same elevated shell. Review PASS and continue the applicable runbook activities, retaining actual results. Do not reuse obsolete VM-specific evidence. External software acquisition remains required where specified.

## Distribution

The same root manifest declares the 56 selected files (40 components including launcher, 16 installation/supporting documents); a future package includes those exact files plus the manifest, without internal repository metadata, historical scripts, engineering records, credentials, or installation evidence. No customer archive has been generated.

## Qualification

AWX-008 R09 / guest R06, AWX-009 R07 / guest R03, AWX-010 R02, AWX-011/012 R03 / guest R02 and recovery R03 / utility R02 are unchanged. Native Windows testing, fresh isolated installation, actual smoke job and independent recovery remain pending. Source verification is not runtime acceptance.
