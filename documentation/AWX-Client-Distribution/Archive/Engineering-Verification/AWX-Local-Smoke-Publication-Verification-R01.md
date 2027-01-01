# AWX local smoke remediation — publication verification R01

Published implementation commit: `74e70eb355d92fc0fb196ded3cd422a296e1f3e1` (main), tree `c95bf0cbadfa65416b5a944c191219b26f876a37`.

Independent readback PASS: fetched main and immutable commit/tree; 216 repository blob paths matched the expected complete tree, including all retained historical files and 25 changed/new paths. The 56 selected installation files match the manifest and exact published Git blobs. Eight critical files independently fetched by commit and compared byte-for-byte (manifest, launcher, smoke playbook, staging script, AWX-008/009 guests, final controller, recovery utility). Local staged directory built and reread: exactly 56 files plus manifest. No customer ZIP. Offline fixture passed (see implementation record). Native Windows, AWX project discovery, live smoke job and native recovery qualification pending.

Use this exact commit for staging, not a moving branch. Independently check these SHA-256 values:

| Artifact | SHA-256 |
|---|---|
| Stage-AWXLocalQualification-R01.ps1 | `A6E4A7901C25CF22704F175459B16707F5FE2393A9007AF894E91F11477749E4` |
| ReleaseManifest.json | `72E3E13CACE7056E1C47D600AA7F2167E658427C02ED61E180CB86889E550F34` |
| Invoke-AWXComponent.ps1 | `800AC584C880C9F81C6A038CEA3FCE10DD12679A1DF98C9B77A1A5161A29D669` |

The user's development workstation must run the native staging script and copy its complete directory to the physical Hyper-V host; no access to either machine was available here. Follow [AWX-Local-Qualification-R01](../Previous-Qualification-Revisions/AWX-Local-Qualification-R01.md). Do not run against an existing reference or PKI VM. Actual qualification, not offline proof, gates the customer ZIP.
