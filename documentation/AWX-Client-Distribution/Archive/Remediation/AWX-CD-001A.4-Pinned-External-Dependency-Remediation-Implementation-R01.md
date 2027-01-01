# Secure Headway Infrastructure — AWX-CD-001A.4
## Pinned External Dependency Remediation — Implementation Record

Revision R01 | 2026-12-27 | Approved development-source correction. Native/runtime/release qualification pending.

### 1. Authority and scope

Administrator approved CLIENT-014 and AWX-CD-001A.4 CD-F05.1–05.5 on 2026-12-27. Existing authoritative installation baseline [3a02314eb5d18762c95ff6a12d9100ade8f1381f](https://github.com/jshealysh/secureheadway-infrastructure/commit/3a02314eb5d18762c95ff6a12d9100ade8f1381f). Correct that implementation, not a separate client installer. Existing product versions, configuration/sizing defaults, previously rejected CD-F02.2/CD-F03.3, SW-VERSION-001–014 and SV-D02–14 deferral unchanged. No reference AWX/PKI VM, host/guest, database, actual downloads, execution or existing evidence altered. Package/release resolver remains AWX-CD-002, qualification AWX-CD-001B.

### 2. Corrections and dispositions

| ID | Implemented source/documentation change | Pending qualification |
|---|---|---|
| CD-F05.1 | [External dependency engineering reference (preserved R01 inventory)](../../../architecture/AWX-External-Dependency-Engineering-Reference.md), direct pins vs signed utilities/transitives, controlled acquisition/change, release gate. | Actual current upstream availability and security suitability. |
| CD-F05.2 | AWX-002.4/.5 R02 enforce approved ISO SHA-256 after signed record authentication and before trust promotion/download. No evidence schema or seed revision change. | Real Windows parsing, GPG/signature, reuse/download and signed-different-hash negative case. |
| CD-F05.3 | AWX-006 R05 / guest R03 adds exact release-matched vendor image archive and checksum asset pins; exact size/hash/records, host and guest space checks, verified root copies, OCI metadata-derived identities, native archive staging, runtime target/config/pod/sandbox reference gates and original startup/storage flags. Host manifest R02, evidence lineage R05. | Actual checksum/large archive and real OCI layout, native CRI/sandbox metadata, usable capacity/unpacked snapshot usage, native transfer/start/import/restart and isolated blocked-registry test. |
| CD-F05.4 | AWX-008 R06 / guest R04 reuses signed APT plan helper at Step 1 and Step 7 (no install in preflight), explicit exact package records and removal/upgrade rejection, preflight proof chained; missing gdisk/PyYAML conditional signed instructions. | Actual signed Noble resolution, native APT plan, missing utility and no-availability tests. |
| CD-F05.5 | 20 existing Operator source pins and all seven existing container image digest chains retained; documented fresh registry/layer/digest-specific security qualification gate. | Actual registry availability, pulled layer content, all workloads, relevant security and compatibility decisions. |

Approved K3s release unchanged; archive 194,569,495 bytes and ancillary checksum 359 bytes approved from upstream metadata. No actual archive/manifest/checksum/signature or binary download here. R03 streams Zstandard archive metadata using existing libzstd, bounds archive inspection and validates OCI reference, child architecture/config and member size/digests without untarring to disk; native containerd performs import. Actual sandbox identity/schema and native registry-independent import must be qualified; final image identities alone cannot prove no upstream network fallback occurred. No firewall/network isolation is performed by the installer. Existing 5 GiB available root guard plus measured archive/tar space checks are not a new configured OS-disk minimum or a full prediction of container snapshot usage. Fail for review if unexpected native metadata is seen. No automated fallback replacement.

### 3. Source revisions and provenance

All new sources are additions; earlier scripts retained. Immutable revision-set commit [9a98ecd5cc529a0f52e7e3ae6798a39f9b816728](https://github.com/jshealysh/secureheadway-infrastructure/commit/9a98ecd5cc529a0f52e7e3ae6798a39f9b816728); all named files below retrieved at their creation commits and independently compared with staged bytes/Git blob identities. The runbook uses this coherent source commit and exact checksums. Existing AWX-007 guest R02 and AWX-009 guest R01 unchanged; old guest pins retained.

| New source | SHA-256 |
|---|---|
| [AWX-002.4-R02.ps1](../../../installation/installation-runbook-scripts/AWX-002.4-R02.ps1) | FD374F368DDAE531E6D4F282F6130D51A70E0C1270D48E47E3489479571B368C |
| [AWX-002.5-R02.ps1](../../../installation/installation-runbook-scripts/AWX-002.5-R02.ps1) | 83D73C937EE46F1F1EEAE228FAD29A7AA24313417BC6B882FCF67DA7F8BDE850 |
| [AWX-006-Guest-R03.sh](../../../installation/installation-runbook-scripts/AWX-006-Guest-R03.sh) | 62DB7FABAE55A393D133DBF4EA6A3F6FEFF587170A484EC895EA31AE51E29057 |
| [AWX-006-R05.ps1](../../../installation/installation-runbook-scripts/AWX-006-R05.ps1) | E8A97F908DB22056B2E2C890B82C521C89EA9F6FF1BE03EE6DE8A0A76287B0F4 |
| [AWX-007-R05.ps1](../../../installation/installation-runbook-scripts/AWX-007-R05.ps1) | 1F47204BA9D2B1EC659FA6BFBC8A028A1514E7BACC450B935CA4A611FF72554A |
| [AWX-008-Guest-R04.sh](../../../installation/installation-runbook-scripts/AWX-008-Guest-R04.sh) | 6CF8786F29748DF9B3522B0BA9133D41794FF15C7A9B6867BE0C3188AEB2397C |
| [AWX-008-R06.ps1](../../../installation/installation-runbook-scripts/AWX-008-R06.ps1) | 09519CA99D3370432EAED10F8FC767B8DFA8AFCE5B3CA8B43464FD39FEF33DC2 |
| [AWX-009-R04.ps1](../../../installation/installation-runbook-scripts/AWX-009-R04.ps1) | 32D91E48D40D6AAA040BCB302392F29115429C91E54692ED8357759824F653D0 |
| [AWX-CD-001A.4-Static.Tests.py](../../../installation/installation-runbook-scripts/tests/AWX-CD-001A.4-Static.Tests.py) | 7C580C8DF276DF51EE3855EA0B1E48830E1B008DD69EEAC0391100A96BDC750B |

Active lineage: R02 ISO steps, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R04, AWX-005 R03, AWX-006 R05/R03 guest, AWX-007 R05/R02 guest, AWX-008 R06/R04 guest, AWX-009 R04/R01 guest. Consumer changes needed for exact K3s/Operator/application producer evidence; no change to their unrelated logic. Historical reference/partial installations use archived matching runbooks, never mixed revisions.

### 4. Verification and limitations

- Seven offline fixture tests PASS: signed-plan simulation (mocked APT, zero install, rejects upgrade/removal/missing/wrong pin), synthetic OCI archive positive/negative (missing image/layer, duplicate, wrong architecture, malformed/truncated zstd), bounded streaming, exact checksum-record matching, mocked CRI/target/pod/sandbox-reference check and altered image rejection, and revision/guest SHA contract checks.
- Bash syntax and embedded Python compilation PASS for both new guests. AWX-006 compressed payload fits the existing command-length limit in local calculation. New executable bytes and SHA-256/Git blob identity verified on GitHub branch. Old versions and reference evidence not replaced.
- Native PowerShell 5.1 parser, actual vendor artifacts, release signing, native SCP/Hyper-V/Ubuntu, OCI import, K3s/CRI/sandbox runtime, fresh signed APT, actual registry manifests/layers, digest-specific security review and full clean runtime **not performed**. The existing native launcher parser gates remain. Fixtures are not an installation or universal support claim. No complete release or finding closure based only on source checks.
- Review/approve isolated test scope for AWX-CD-001B, including real archive bytes and checksum syntax, no-registry first-start/restart, expected identities, native negative cases, recovery, package plans and image-security disposition. Do not run on protected reference systems.

### 5. Continuation

Next prepare AWX-CD-001A.5 / AWX-010 smoke job remediation review (coordinate PKI-004, separate approvals); remaining A.6–A.8, AWX-CD-001B qualification and AWX-CD-002 independent client package follow. Existing PKI sequencing unchanged. No separate client installer, no actual client release created.
