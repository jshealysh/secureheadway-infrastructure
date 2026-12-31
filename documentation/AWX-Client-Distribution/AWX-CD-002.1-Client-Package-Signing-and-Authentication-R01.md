# AWX-CD-002.1 — Client package signing and authentication R01

## 1. Approved scope

CLIENT-020 and CLIENT-020.1–020.6, and AWX-CD-002.1.1–002.1.6, approved for qualification. Packages must be authenticated before executing installation code, with independent trust, protected private keys, automated integrity verification, fail-closed rejection, separate qualification/commercial identities and reusable release authentication.

R20 native-qualified installation payload remains byte-identical. The qualification signer and verifier are developer/administrator tooling outside the customer package. This is a two-machine internal qualification process, not commercial signing. No real qualification key, trust certificate or signed client package has been generated remotely. The private key is created on the developer workstation by the approved administrator only.

## 2. Development workstation — one-time signing identity (AWX-CD-002.1.1)

In Windows PowerShell 5.1 x64 on the development workstation, pull the trusted repository. Use the Windows account authorized to sign. Git and Python 3.8+ are developer build dependencies. Use an existing administrator-controlled local output directory outside the repository (example `E:\Release`; adapt to your actual directory).

From repository root:

```powershell
git pull --rebase
.\documentation\AWX-Client-Distribution\New-AWXQualificationSigner-R01.ps1 -PublicCertificatePath 'E:\Release\SecureHeadway-AWX-Qualification.cer'
```

Confirm creation. The script creates a dedicated self-signed RSA 3072, SHA-256, code-signing EKU certificate (90-day validity) using Microsoft Software Key Storage Provider and a non-exportable private key in CurrentUser\My. It will reuse exactly one matching valid non-exportable signer; duplicates, expiry or key-policy mismatch require review, not automatic replacement. It exports only the public DER .cer and displays its SHA-256 fingerprint and expiry. No PFX, root CA installation, key export or secret input. Non-exportable software keys are not equivalent to hardware-backed keys; use a controlled signing account/workstation, never a general customer machine. Protect the signing identity and avoid signing unreviewed releases.

Record the public fingerprint privately via an independent trusted channel. The certificate file itself can be transferred separately to the Hyper-V host. Do not obtain trust material from the deployment package. The certificate is intentionally qualification-only; do not use it to sign commercial releases. Expiry or suspected compromise requires explicit controlled replacement and removal of the old trusted leaf by an authorized administrator, not automatic rollover.

## 3. Hyper-V host — one-time independent trust (AWX-CD-002.1.2, 002.1.4)

Before testing package-only installation, from the independently trusted repository on the Hyper-V host, pull the approved revision. Use elevated Windows PowerShell 5.1 x64. Copy **only** the public .cer separately through an authenticated administrative transfer. Use its actual path (example below).

```powershell
git pull --rebase
.\documentation\AWX-Client-Distribution\Initialize-AWXQualificationTrust-R01.ps1 -PublicCertificatePath 'E:\Release\SecureHeadway-AWX-Qualification.cer'
```

Compare the displayed certificate SHA-256 with the value independently obtained from the signing workstation. Confirm only if they match and you trust that workstation and the verifier source. This is a one-time trust enrollment, not manual hash entry on each installation. This step deliberately relies on the administrator's independent trust in the original verifier source (the approved repository workflow), not an untrusted downloaded script.

The script provisions the public certificate only in LocalMachine\SecureHeadwayAWXRelease, not Trusted Root or Trusted Publishers. It refuses existing foreign or multiple certificates and does not remove or replace trust. It places the independent verifier and its library under `C:\Program Files\SecureHeadway-AWXQualification` (actual Windows Program Files path discovered), protected with explicit Administrators/SYSTEM-only full-control directory ACL, protected inheritance and trusted owner. Existing identical files may be reused; conflicting files/ACLs require review. An interrupted enrollment may leave a partial protected directory or empty custom store; inspect and retry only from the same approved source and certificate.

These bootstrap tools are **not** inside the client ZIP. After enrollment, no Git repository access is required by the verifier or the package-mode installation. Administrator pre-provisioning is part of qualification, not the chosen commercial trust delivery model.

## 4. Development workstation — build and sign (AWX-CD-002.1.3, 002.1.5)

From the same trusted repository and signing account:

```powershell
.\documentation\AWX-Client-Distribution\Publish-AWXQualificationBundle-R01.ps1 -OutputDirectory 'E:\Release'
```

Confirm the exact R20 signing operation. The script calls the authoritative developer ZIP builder using its fixed source commit and exact manifest profile, checks every manifest byte and file, signs the exact bytes using encapsulated CMS (one signer, SHA-256 digest, public leaf included), adds ReleaseManifest.p7m and reopens the signed archive to verify its signature and all entries. It never signs a user-supplied arbitrary ZIP, replaces an existing signed archive, or changes an installation component.

Expected: **QUALIFICATION SIGNING: PASS**, 59 entries and `SecureHeadway-AWX-R20-SIGNED-QUALIFICATION.zip`. Copy this ZIP to the Hyper-V host. The private key stays on the development workstation.

## 5. Hyper-V host — authenticate before installation (AWX-CD-002.1.4, 002.1.6)

In elevated Windows PowerShell 5.1 x64, run the **independently installed** verifier (not code supplied by the ZIP):

```powershell
& "$env:ProgramFiles\SecureHeadway-AWXQualification\Test-AWXClientPackage-R01.ps1" -PackagePath 'E:\Release\SecureHeadway-AWX-R20-SIGNED-QUALIFICATION.zip'
```

It reads the ZIP without extracting unverified content, rejects duplicate/case-conflicting, unsafe, unapproved and excessive entries, requires the exact independently provisioned public certificate, checks certificate validity, the encapsulated CMS signer and SHA-256 digest, signature and exact manifest content, then checks signed manifest file lengths/hashes including the launcher and rejects extras. Only after all checks pass does it write the already verified bytes to a new administrator/SYSTEM-protected directory under the trusted verifier location, and read them back. It does not directly expand untrusted archive names or execute an installer. A partial staging failure is not an approved root.

Expected: **SIGNED PACKAGE AUTHENTICATION: PASS**, 59 files and the verified installation root. Open the displayed installation runbook from that location and set PowerShell to the displayed root. Follow the ordinary installation runbook from there; the existing launcher reauthenticates the signed manifest and component closure on every invocation. Use a new isolated installation identity, preserve existing AWX reference and PKI VMs, and do not rerun fresh-install procedures against them. This step provides repository-free package authentication, not native installation qualification by itself.

## 6. Verification and remaining qualification

| Criteria | Verification |
|---|---|
| CLIENT-020 / .4 | Offline actual encapsulated CMS and exact payload PASS; ten negative fixtures reject changed manifest, signature, launcher, foreign signer, SHA-384, detached/two signers and missing/extra entries. Native .NET CMS and ZIP execution pending. |
| CLIENT-020.1 / .5 | Source enforces CurrentUser software KSP non-exportable qualification key, separate identity and public-only export. Actual creation on development workstation pending. |
| CLIENT-020.2 | Source enforces independent certificate comparison, exact public-leaf store and independent protected verifier; no package-derived trust. Native trust provision/ACL qualification pending. |
| CLIENT-020.3 | No per-package manual digest input; automatically validate component bytes before staging. Native signed archive verification pending. |
| CLIENT-020.6 | CMS manifest helpers separated from AWX installation logic. Generalization to other products and commercial signing remain follow-up design, not certified. |

The independent OpenSSL tests use disposable fixture keys only (temporary files removed); no real signing identity or actual signed release created. PowerShell syntax was checked with a non-native parser; native Windows PowerShell 5.1 actual key creation, store, ACL, CMS, signing and pre-execution staging remain required. The native read-only negative test script `tests/AWX-QualificationSigning-Native.Tests.ps1` may be run against the real signed ZIP and independently supplied .cer from the trusted repository; it does not modify stores or execute installation. Keep outputs private except sanitized PASS/FAIL. No actual commercial trust, revocation checking or release freshness guarantee follows from the exact pinned certificate; qualification is limited to the approved signer and package. Commercial key protection, customer verifier distribution, renewal/revocation, rollback policy, standalone installation and independent recovery/engineering qualification remain release gates.
