# Direct repository installation — publication verification R01

Published source implementation: `f07cf1bc8a6ce57697bb439f4352a86710038851` (main); tree `5a9fae7e847d0a80d99fc57d7b9a5d662d436468`. Independent readback PASS: fetched main, commit and complete tree and checked all 223 repository blob paths against expected baseline plus 22 changed/new paths. All 56 declared manifest files match the published Git blob identities; nine critical files were independently retrieved by immutable commit and compared byte for byte (root manifest, Git attributes, launcher, smoke playbook, installation runbook, local qualification procedure, component inventory and two fixtures). The 39 non-launcher executable/guest/playbook components remain identical. Offline Git fixture PASS: actual upgrade pull from older CRLF checkout, fresh clones with autocrlf true/false, exact-only modeled reconciliation of 33 files, content diff and clean index state, second pull --rebase, and equivalent package projection. Native PowerShell reconciliation and infrastructure qualification remain pending. No customer archive created.

| File | SHA-256 |
|---|---|
| ReleaseManifest.json | `5C9DDB7CDAF9631B58092C466B96245AAA64D472185A9C035026A3B5E58BDB57` |
| Invoke-AWXComponent.ps1 | `F79626BD986F9D0591A0AEA3A6933F59DE2EBB6FE176FD1183B34CFEDFB6147F` |

Authenticate both values with an independently trusted delivery channel. Use [direct local qualification R02](../Previous-Qualification-Revisions/AWX-Local-Qualification-R02.md). Do not stage a separate directory if the repository already exists on the intended Hyper-V host. Begin at [Installation Runbook Section 2.1](../../../installation/AWX-Installation-Runbook.md#21-installation-activities). Do not run against existing reference or PKI VMs.
