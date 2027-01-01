# AWX mandatory session initialization — publication verification

Published source commit: `f097be1f1bb36cb3258d7f8a5ac501c43581b068`; tree: `dc12afa56527d8c53d0572c27b4a62b8433d2259`. The customer runbook now places required source authentication and local component validation before the first activity link, includes initialization as the first roadmap row, and repeats the prerequisite in Section 3.1/3.2 and immediately before the AWX-001.2 launcher command in the host guide. The manifest variable is set only after independently supplied manifest and launcher hashes both pass; new sessions and source/revision changes require authentication again. Existing repository checkout reconciliation and extracted-package read-only validation remain distinct.

Independent readback PASS: all 225 Git blob paths checked against the expected baseline and five updated/new paths; all 56 manifest files matched; manifest, launcher, runbook, host guide and R03 qualification procedure compared byte-for-byte with the published commit. The prior offline Git fixture passed again (same 40 components, 26 activity mappings, both checkout types and identical package projection). Only the two consumer-facing documents in the manifest changed. All 40 executable component bytes are unchanged. No native Windows or infrastructure execution performed; actual qualification remains pending. No customer ZIP created.

| File | SHA-256 |
|---|---|
| ReleaseManifest.json | `EBD73AB656779297DB3273EC9DF7A7BB59B6A41B6A2E19DA78CC88F89B2A2159` |
| Invoke-AWXComponent.ps1 | `F79626BD986F9D0591A0AEA3A6933F59DE2EBB6FE176FD1183B34CFEDFB6147F` |

The manifest digest changed from qualification R02 because the two approved documents changed. Authenticate both values against independently trusted delivery information. Use [the current qualification procedure](../Previous-Qualification-Revisions/AWX-Local-Qualification-R03.md) and [Section 2.1 required first initialization](../../../installation/AWX-Installation-Runbook.md#prepare-the-local-installation-source). Do not substitute observed checksums for independently trusted expected values.
