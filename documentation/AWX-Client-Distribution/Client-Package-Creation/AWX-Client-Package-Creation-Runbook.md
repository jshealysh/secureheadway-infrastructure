# Secure Headway — AWX Client Package Creation Runbook

## 1. Purpose

Create, sign and authenticate the approved AWX R20 qualification package. This runbook is for the Secure Headway developer and the qualification host administrator, not the customer. It reuses the qualified installation implementation without modifying it.

The result is an internal signed qualification ZIP, not an approved commercial release. Native package-only installation and engineering/recovery qualification must still pass before release approval.

## 2. Preparation and activity roadmap

On the **development workstation**:

- Use the authorized signing account and Windows PowerShell 5.1 x64.
- Have Git and Python 3.8 or newer installed and available to PowerShell (`git` and `python.exe`).
- Have an existing private, administrator-controlled local output directory outside the repository, on NTFS. Use your own location; `E:\Release` is an example, not a required drive or folder.
- Open PowerShell in the trusted local repository root and update it:

```powershell
git pull --rebase
```

On the **Hyper-V qualification host**, use elevated Windows PowerShell 5.1 x64 and its independently trusted repository for the one-time trust setup. Use a private local directory for receipt of the public certificate and signed ZIP. Do not use a live reference or PKI VM as the installation target.

| Section | Activity | Where | When |
|---|---|---|---|
| 3 | Create signing identity | Development workstation | Once per approved signing identity |
| 4 | Enroll independent trust | Hyper-V host | Once per approved signing identity / host |
| 5 | Build and sign | Development workstation | Each approved package |
| 6 | Verify signed archive | Development workstation | Each qualification package |
| 7 | Authenticate and stage | Hyper-V host | Each package installation |
| 8 | Installation qualification | Hyper-V host | Each qualification release |

Follow the sections in order. On subsequent packages, reuse the existing valid signer and independently provisioned trust only when they remain applicable. Do not replace an expired or compromised signing identity automatically. Stop on FAIL, unexpected prompts or mismatched evidence.

Run the commands exactly as shown. PowerShell prompts for required paths; enter the full path when prompted. Do not edit the scripts, change execution policy, or enter private keys in any prompt.

## 3. Create the qualification signing identity

**Development workstation — AWX-CD-002.1.1**

From the repository root:

```powershell
.\documentation\AWX-Client-Distribution\Client-Package-Creation\New-AWXQualificationSigner-R01.ps1
```

At the `PublicCertificatePath` prompt, enter a new full .cer filename in your existing private release directory (for example `E:\Release\SecureHeadway-AWX-Qualification.cer`). Confirm creation when prompted.

Expected: `QUALIFICATION SIGNER: PASS`.

Record the public certificate location, SHA-256 and expiry. The non-exportable private key remains in the signing account's CurrentUser\My certificate store. No PFX or private key export. If creation has already succeeded, keep the certificate and reuse the identity; do not rerun unnecessarily. A new public export requires a new unused filename. Multiple certificates, expiry or policy mismatch require review.

Transfer only the public .cer to the qualification host separately from the package, and communicate its SHA-256 by an independently trusted channel.

## 4. Enroll independent trust on the Hyper-V host

**Hyper-V host — AWX-CD-002.1.2**

In elevated Windows PowerShell 5.1 x64, from the independently trusted repository root:

```powershell
git pull --rebase
.\documentation\AWX-Client-Distribution\Client-Package-Creation\Initialize-AWXQualificationTrust-R01.ps1
```

At `PublicCertificatePath`, enter the full path to the separately received .cer file. Compare the displayed SHA-256 with the signing workstation's independently obtained SHA-256. Authorize trust only if they match and the source is trusted.

Expected: `QUALIFICATION TRUST: PASS` (see the script's actual trust-enrollment result and trusted verifier path). Trust is provisioned in the dedicated LocalMachine\SecureHeadwayAWXRelease store, not Trusted Root. The independent package verifier is installed under Windows Program Files in the protected SecureHeadway-AWXQualification directory.

Do not install or trust any certificate taken from the client ZIP. Existing conflicting trust or verifier files require review. Do not delete or replace them to force a PASS.

## 5. Build and sign the client package

**Development workstation — AWX-CD-002.1.3 and 002.1.5**

Return to the repository root in Windows PowerShell 5.1 x64 under the same signing account.

```powershell
.\documentation\AWX-Client-Distribution\Client-Package-Creation\Publish-AWXQualificationBundle-R01.ps1
```

At `OutputDirectory`, enter your existing private release directory (for example `E:\Release`). Confirm the R20 signing operation.

The script automatically builds the exact approved R20 payload using the fixed build profile, creates the CMS signature and verifies the resulting archive. No separate unsigned build is required. Existing signed files are not overwritten.

Expected:

- `QUALIFICATION SIGNING: PASS`
- `SecureHeadway-AWX-R20-SIGNED-QUALIFICATION.zip`
- 59 entries (57 approved files, the manifest and the CMS signature).

Record the displayed output path and archive SHA-256 for the release record. Do not sign or distribute other archive contents.

## 6. Verify the signed archive

**Development workstation — AWX-CD-002.1.6**

Run the native read-only qualification check from the same trusted repository root:

```powershell
.\documentation\AWX-Client-Distribution\Client-Package-Creation\tests\AWX-QualificationSigning-Native.Tests.ps1
```

At `SignedPackagePath`, enter the full signed ZIP path. At `PublicCertificatePath`, enter the full path to the public .cer recorded in section 3. The script checks the signature and all entries and tests rejection of invalid packages without installing or modifying trust.

Expected: `NATIVE SIGNING NEGATIVE TESTS: PASS`.

Transfer the signed ZIP to the qualification host. Only this signed ZIP is the installation payload; never transfer the private key or the development repository as part of the package.

## 7. Authenticate and stage the package on the Hyper-V host

**Hyper-V host — AWX-CD-002.1.4 and 002.1.6**

In elevated Windows PowerShell 5.1 x64, run the independently installed verifier, not a script taken from the ZIP:

```powershell
& "$env:ProgramFiles\SecureHeadway-AWXQualification\Test-AWXClientPackage-R01.ps1"
```

At `PackagePath`, enter the full path to the received signed ZIP. The verifier automatically authenticates the approved signer, CMS, exact manifest and each component before staging verified bytes to a new protected directory. No manual extraction, per-package hash input, Git access or installer execution is required.

Expected: `SIGNED PACKAGE AUTHENTICATION: PASS`, 59 files, the verified installation root and the installation runbook path. Use the displayed root; do not use a partial staging location or an unsigned archive.

## 8. Installation qualification and handoff

Open the displayed `documentation/installation/AWX-Installation-Runbook.md` within the verified root. Use the displayed Set-Location command to start PowerShell from that root, then follow the installation roadmap. The launcher authenticates the package on every invocation.

Use a separate new installation identity; preserve existing AWX and PKI VMs. Verify installation without relying on the internal Git repository. Git for Windows, where required by the installation, is an external dependency, not internal repository access.

Retain sanitized signing, trust, native test and package-authentication results, the release identity, and the subsequent installation evidence. The qualification ZIP is not a commercial release. Independent recovery/engineering qualification and commercial signing, trust and distribution approval remain separate gates.

## 9. Engineering references

The following records explain design decisions and previous results; they are not additional execution steps:

- [Native installation qualification results](../Qualification/AWX-CD-001B-Native-Installation-Qualification-Results-R01.md)
- [Qualification bundle construction record](../Qualification/AWX-CD-002-Client-Qualification-Bundle-R01.md)
- [Signing and authentication design](../Requirements-and-Design/AWX-CD-002.1-Client-Package-Signing-and-Authentication-R01.md)
- [Approved build profile](AWX-Client-Qualification-Build-Profile-R01.json)

Do not edit the build profile to select a different release. A new release requires its own reviewed identity and payload.
