# AWX local installation qualification — R03

## Direct execution on the Hyper-V host

R03 clarifies the required first session initialization before all activities. The launcher and installation executables are unchanged. The updated runbook changes the authenticated root manifest hash; do not reuse the R02 digest.

The authoritative repository already includes the installation closure and root manifest. No separate staging directory, copy, or customer ZIP is required. The earlier staged-directory R01 procedure and immutable source remain historical; do not mix manifests or launcher revisions.

Update the trusted repository using your normal Git workflow, for example `git pull --rebase`. Resolve conflicts before continuing. Use a new isolated AWX installation target; never target an existing reference AWX or PKI VM. Open [AWX Installation Runbook, Section 2.1](../../../installation/AWX-Installation-Runbook.md#21-installation-activities) directly in VS Code. In elevated 64-bit Windows PowerShell 5.1, remain in the repository root.

Independently authenticate the hashes below against the publication record or another trusted delivery channel; these values in the same repository are not independent authentication.

| File | SHA-256 |
|---|---|
| ReleaseManifest.json | `EBD73AB656779297DB3273EC9DF7A7BB59B6A41B6A2E19DA78CC88F89B2A2159` |
| Invoke-AWXComponent.ps1 | `F79626BD986F9D0591A0AEA3A6933F59DE2EBB6FE176FD1183B34CFEDFB6147F` |

Follow the required first initialization presented before the activity table in [Section 2.1](../../../installation/AWX-Installation-Runbook.md#prepare-the-local-installation-source). Do not run any activities until source authentication and component validation pass. Keep the same elevated shell and repeat session authentication after a new session or revision change. No separate staging or packaging step is needed.

## Distribution

The same root manifest declares the 56 selected files (40 components including launcher, 16 installation/supporting documents); a future package includes those exact files plus the manifest, without internal repository metadata, historical scripts, engineering records, credentials, or installation evidence. No customer archive has been generated.

## Qualification

AWX-008 R09 / guest R06, AWX-009 R07 / guest R03, AWX-010 R02, AWX-011/012 R03 / guest R02 and recovery R03 / utility R02 are unchanged. Native Windows testing, fresh isolated installation, actual smoke job and independent recovery remain pending. Source verification is not runtime acceptance.
