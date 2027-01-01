# Secure Headway Infrastructure — AWX-CD-001
## Existing Implementation Inventory and Dependency Assessment

Revision R01 | 2026-12-27 | Published assessment baseline — source inspection only; client installation qualification pending

### 1. Authority and scope

User approved AWX-CD-001: read-only assessment of current AWX installation as input to REL-009 client distribution. Existing governing REL-001–009 and CLIENT-001–013 remain in force. Existing PKI workstream remains at its separate checkpoint; this assessment does not change the approved PKI/release implementation sequencing. No source edits, GitHub writes, live host commands, packages, deployments or resets performed.

Repository: jshealysh/secureheadway-infrastructure; main; public when inspected; commit `dcd64fe1feec075b757f3056fc3ee93d4a21c0db`. Complete recursive tree returned (145 entries including directories; not truncated). Reviewed current-state index, installation runbook and 12 associated installation guides/hardware index, governing release/client designs, verification records, and 69 files in the two installation script directories (including tests). Source inspection is static, not a live host test.

**Continuation clarification (2026-12-27):** This assessment records the original findings and proposed next activity. The user subsequently accepted the [remediation plan R02](AWX-Existing-Implementation-Remediation-Plan-R02.md) and approved its configuration governing principle. AWX-CD-001A remediation and AWX-CD-001B validation now precede AWX-CD-002. The plan governs the disposition of findings (including distinguishing configurable defaults from technically justified minima); the assessment baseline, evidence, and original limitations remain unchanged.

### 2. Findings and counts

| Check | Result |
|---|---|
| Repository/source baseline | PASS |
| Inventory | 69 script/test files: 35 currently referenced executable candidates (29 PowerShell, 6 guest shell), 32 unreferenced executable revisions, 2 Python development tests |
| Documented executable pins | 35/35 matched SHA-256 on base64-decoded exact pinned bytes; corresponding Git blob IDs also matched assessment snapshot |
| Internal development repository dependency | 22 inline download launchers across 9 current installation guides; 7 of the 35 current standalone scripts also fetch internal implementation scripts |
| Reference runtime | AWX-001–009 reference results PASS as recorded in 2026-12-26/27 checkpoint; some steps used earlier revisions before guarded correction |
| Standalone client qualification | NOT PERFORMED; latest source revisions are candidates, not an approved client release |

Current selection is based on the actual current guides and transitive caller pins, not maximum revision number or filename alone. For each candidate the immutable commit reference was fetched independently in base64, bytes decoded, SHA-256 recomputed (known-answer test for "abc" passed), and pinned-vs-snapshot Git blob IDs compared. Hash equality establishes bytes/integrity against current published pins, not publisher authenticity or operational qualification. No external dependency downloads or live tool/runtime validation were performed here.

### 3. Existing executable workflow and scope

| Step | Current executable candidates | Assessment |
|---|---|---|
| AWX-001 hardware/host readiness | Six pairs: AWX-001.1.1 R03 + .1.1.1 R02; AWX-001.2 R09 + .2.1 R08; .3.4 R06 + .3.3 R06; .4 R01 + .4.1 R01; .5 R01 + .5.1 R01; .6 R01 + .6.1 R01 | Existing-host qualification; fresh-host feature installation and network preparation path need testing. Host config planning hardcoded target/defaults need reconciliation. |
| AWX-002 artifacts | AWX-002.2.2 R01 and .2.2.1 R01; .2.3.2 R02; .3 R02; .4 R01; .5 R01; .6-12 R09 | Windows capabilities, Git suitability, artifact workspace, Ubuntu signing evidence & ISO, configuration & two-ISO NoCloud readiness. Conditional fresh Git acquisition/installation unfinished. |
| AWX-003 VM and OS | AWX-003 R07; AWX-003C R02; AWX-003V R06; conditional AWX-003-Reset R03 | VM creation, media detachment, boot, verification and installation-local SSH trust. Reset only for the failed disposable VM; not persistent AWX recovery. |
| AWX-004 database | Controller and guest R02 | Dedicated database disk/partition/filesystem and identity, locally verified. |
| AWX-005 Ubuntu prerequisites | Controller and guest R01 | Swap/kernel/sysctl and prerequisite verification. |
| AWX-006 K3s | Controller and guest R02 | Approved K3s, mount/startup guard, dedicated local PV, restart proof. R01 steps 1–4 and R02 5–7 in reference evidence. |
| AWX-007 operator | Controller and guest R02 | Approved immutable 20-file upstream manifests; local Kustomize, pinned image identities, operator restart. Reference R01 steps 1–4, R02 5–7. |
| AWX-008 AWX application | Controller and guest R03 | AWX, operator-managed PostgreSQL and Redis, NGINX and temporary HTTPS trust. Reference R01 Steps 1–4, R02 5–6, R03 7–8. |
| AWX-009 restart/persistence | Controller and guest R01 | Dedicated reference VM reboot, automatic service and storage recovery, selected PostgreSQL fingerprints and HTTPS/admin login PASS. Not backup/restore or full database equivalence. |
| AWX-010, AWX-011/012 | No current executable installation procedures | Deferred controller configuration/localhost test and final verification/acceptance. |
| Recovery runbook | Preparation pending | Not executable for persistent-service backup/restore. |

### 4. Dependency analysis

The 22 inline launchers in nine current guides are direct client dependencies on the internal repo. Six in host preparation, six in Ubuntu preparation, four in Ubuntu VM installation, and one each in AWX-004–009. An additional Ubuntu preparation HTTP reachability check to the internal repository is not an execution launcher. All should be replaced with local release invocation or reviewed local equivalents, while retaining exact hashes, native syntax verification, safe temporary staging, cleanup and stop-on-error.

Seven nested internal retrieval edges, all confirmed in the active script contents:

| Caller | Required implementation |
|---|---|
| AWX-001.1.1.1-R02.ps1 | AWX-001.1.1-R03.ps1 |
| AWX-001.2.1-R08.ps1 | AWX-001.2-R09.ps1 |
| AWX-001.3.3-R06.ps1 | AWX-001.3.4-R06.ps1 |
| AWX-001.4.1-R01.ps1 | AWX-001.4-R01.ps1 |
| AWX-001.5.1-R01.ps1 | AWX-001.5-R01.ps1 |
| AWX-001.6.1-R01.ps1 | AWX-001.6-R01.ps1 |
| AWX-002.2.2.1-R01.ps1 | AWX-002.2.2-R01.ps1 |

These embed internal repo URL, SourceCommit, RelativePath, ExpectedSHA256. Adapt or supersede their retrieval-only responsibility so development uses immutable commit/path and release uses authenticated release-local ID/path/hash. No silent fallback. Do not drop independent syntax and integrity checks. Preserve caller/implementation parameter and approval contracts.

AWX-004–009 controllers already require GuestScriptPath, independently check guest digest and transport via verified SSH/SCP or encoded byte transfer. Package matching guest/controller pairs; pass explicit local path; preserve in-script expected digest, stage evidence and guest integrity checks. AWX-007 uses SourceCommit for upstream ansible/awx-operator rather than internal retrieval; AWX-008/009 also compare that upstream identity. Do not globally replace commits or hashes. All subsequent stages validate private prior evidence (VM IDs, configuration and prior evidence SHA-256, run tokens, revision, guest storage and SSH identity); do not synthesize prior PASS or copy reference files.

Candidate reuse: 28 of 35 current executables do not directly retrieve the internal repository. This is not a promise they can all remain byte-identical: specifically AWX-001.6 and AWX-002.6-12 must be reviewed for configuration inconsistencies, and downstream revision/evidence consumers must remain compatible. Retain original reference revisions. Any modified executable gets a new approved revision, computed hash and qualification.

### 5. External dependencies (from repository, not newly tested)

| Dependency | Existing approved baseline / acquisition behavior | Client qualification |
|---|---|---|
| Windows host | Windows 11 Pro/Enterprise x64, local physical Hyper-V, elevated Windows PowerShell 5.1; Windows IMAPI, OpenSSH/SCP, native curl | Fresh-host install/restart path and external switch selection |
| Git for Windows | Administrator-trusted installed version >=2.56.1.2 with capability tests; bundled GnuPG/gpgv/gpgconf/cygpath/OpenSSL. Git is needed for bundled utilities, not necessarily cloning internal Git | Complete fresh installer selection, Authenticode/publisher and SHA-256 validation and installation/upgrade procedure |
| Ubuntu | 24.04.5 live server amd64, releases.ubuntu.com + archive.ubuntu.com signing keyring and signed checksums, exact expected ISO hash | Ensure current official source availability and approved signatures/hash; generate client CIDATA locally (original ISO unmodified) |
| K3s | v1.37.4+k3s1 Linux amd64, pinned upstream installer commit, release binary and checksum, K3s system workload images | Revalidate availability and all transitive image and artifact pulls |
| AWX Operator | 2.19.1, upstream ansible/awx-operator commit dd37ebd440edf953d822f2c134833a44a8e77532, 20 bounded source files with hashes; Quay digest-pinned operator/proxy images; embedded kubectl Kustomize | Preserve exact upstream IDs, hashes, platform and image identity |
| AWX / EE | 24.6.1; PostgreSQL 15, Redis 7 (captured 7.4.12); pinned image index/amd64/config digests via Quay and Docker registries | Check upstream availability, dated release compatibility and security review |
| NGINX | Ubuntu signed Noble repo; strict nginx/nginx-common 1.24.0-2ubuntu7.23; package plan checked | Prior pinned revision became unavailable; define controlled dependency revision/requalification |
| Runtime tools | Ubuntu Bash, Python 3 and PyYAML as needed, filesystem/mount/systemd tools, OpenSSL, Kubernetes and required networking/DNS | Review complete transitive dependencies; do not introduce a preexisting AWX, Ansible, PKI, WSL or internal-repo prerequisite |

The existing approach does not require a custom Ubuntu installer ISO. Generate only per-client NoCloud seed locally; do not distribute any reference seed, VM/VHDX, private config/logs, SSH/TLS keys or local evidence. Verify release signature/authenticated manifest independent of optional client PKI.

### 6. Findings requiring disposition before client test

| Finding ID (proposed) | Evidence and impact | Recommended disposition |
|---|---|---|
| CD-F01 | Seven nested internal fetches + 22 document launchers. Private development repository makes anonymous retrieval fail. | One manifest-driven local resolver and simple launcher interface; preserve hashes and source history. |
| CD-F02 | AWX-001.6-R01.ps1 lines 25–28 and 83: uses ubuntu-awx-02, 4 vCPU, 12 GiB RAM and 120 GiB total disk (80+40) for planning/name collision. | Discover or prompt for intended client values; reconcile guide and forward prerequisites. No hardcoded reference VM name. |
| CD-F03 | AWX-002.6-12-R09.ps1 line 556 defaults DB to 40 GiB (validates 10–65536); AWX-006-R02.ps1 line 426 requires >=100 GiB for fixed 80 GiB PV (guest similarly enforces). | For initial release, choose supported client default/minimum 100 GiB DB for 80 GiB PV; validate early, leave variable PV architecture for future review. |
| CD-F04 | AWX Ubuntu preparation guide AWX-002.2.3.6 explicitly states conditional acquisition/installation of Git remains to be completed. AWX-001.5 fresh host Hyper-V enable/restart is manual and untested; AWX-001.6 stops if no external switch. | Complete authenticated Git branch and clear Hyper-V/switch setup guidance; validate clean host. |
| CD-F05 | Prior NGINX revision disappeared; AWX-008 R02 Step 7 stopped, R03 recovered after approved version change. Other exact upstream pins may become unavailable. | Release dependency manifest, current availability checks, approved revision/qualification workflow; no latest fallback. |
| CD-F06 | AWX-010 and AWX-011/012 executable procedures unavailable; environment variable cleanup pending (ENV-014–020). Repository's current-state index records AWX-010 deferred. | Complete controller isolated smoke job and final verification/cleanup; coordinate PKI-004 overlap without changing sequencing unilaterally. |
| CD-F07 | AWX-003 reset is only failed disposable VM reset; AWX-009 proves reboot and selected data persistence; operations/AWX-Recovery-Runbook.md explicitly preparation pending, not executable. | Independent backup/restore, recovery of persistent identity and secrets, protected state, isolated test, safe distinction from reset. |
| CD-F08 | Current client guides also contain reference statuses, historical release details, internal analysis links; some statuses are superseded (e.g. AWX-008 guide opening R03 pending vs latest reference PASS). | Curate concise standalone runbook, update status wording, remove history-only references, preserve meaningful authorization & troubleshooting. No customer formal signoff paperwork. |
| CD-F09 | Prior reference stages used multiple revisions, latest revisions not demonstrated as one uninterrupted new install; original open rebuild register/negative paths remain. | Test current package from no prior evidence, separate client VM/configuration and no internal repo access. Preserve reference VMs. |
| CD-F10 | Release package/authenticated manifest/distribution, rights and upstream security/compatibility not yet implemented or qualified. | Establish approved manifest/signature, transitive dependency inventory, licensing/distribution scope and acceptance tests; no commercial readiness claim. |

### 7. Candidate source inventory (verified exact pins)

Repository paths are `documentation/installation/installation-runbook-scripts/` except AWX-001.1.1-R03.ps1 and AWX-001.1.1.1-R02.ps1, which are under `documentation/installation/hardware-verification-scripts/`. Git blob identity is the snapshot byte identity and not the SHA-256 of the executable.

| Filename | Documented immutable commit | Expected = computed SHA-256 | Git blob ID (pin = snapshot) | Check |
|---|---|---|---|---|
| AWX-001.1.1-R03.ps1 | 7095bee890491a9787806aa3aeb96a5463f66ccc | 3B9F109C68545072CD4B6FD771DA7559B206198594AF411AB21D744AF6871AAE | ddda5af64e32310af3531d93e4b4fd04431e0c8f | PASS |
| AWX-001.1.1.1-R02.ps1 | 15fae955beda50addfe3f7ec60ec5e4aac32e090 | 038C1256FE39ACC9EB05D97EAD851128992FD610CD3A48EA49A54AF32A394784 | b9d9782f808fef02d2d4c9c4bec1d1edc34a7443 | PASS |
| AWX-001.2-R09.ps1 | 0110402e084d7f4d007a3da61bf2f8ad9c789286 | 2D35AFEBAFD1FA411396493E2630D3076B569D85C90A9A23DF4671769AF3D38E | 1c2543fb527ac08515afcdf3e92edfd941133886 | PASS |
| AWX-001.2.1-R08.ps1 | 9886a0c2a6f478a2ee2077f4ac89534ab4225999 | 91E05EF47CC77E04263F80B0F7F0112792508CF6FF7CBDBC011757A3D2762DC9 | d16e94b0a3dee345234336fa79c12679a07c7af4 | PASS |
| AWX-001.3.3-R06.ps1 | 00b29db66bc50403111c6b147d718fc1ed3e9eb2 | AD5BD05DA1D919997F1B2FB9C38C3AE7DAC9568A10334E64E40A03384A899FA0 | dfea538faf3169dea73e9cce7ce93aad935962b8 | PASS |
| AWX-001.3.4-R06.ps1 | cd19d9debebd239a93d658ccdc38add9f9cf7c4b | 1612F8CE38F95A85369A9C159C35542E9B128D975AFDEF83CCF0341E9770B23A | f87cb752643259e7c79c23aa7bc66ae5c5309b5a | PASS |
| AWX-001.4-R01.ps1 | fc9cc381c2b5263a4bd5f81bae0d7b621f9c8903 | E633119B8C0520D09F61ED06183D6FA8C8FD39D708A5562605EB9E3DBD62197D | 7bd0dd5380c2638c4721d7c2d63a15ba2ef05851 | PASS |
| AWX-001.4.1-R01.ps1 | 4c9e7ad19838b758278efa5a1a27e9937cce2af2 | A01DB562B1C793A7483FD80DFC09B7DE8B706BFEBF14E742D7FCD4F590DC9A38 | 1c2f2b3f80a5895e724f0ca437a6774e35da2595 | PASS |
| AWX-001.5-R01.ps1 | fdcb7127b46191b16a5b5faeb1842dcab816c3f2 | EF3F4F704D8E6773A56AF21033F05EF2798804680815F8CD4AB388F013E344C3 | 65e097a128062acddbcf7bc0bd7667eadbdba6a9 | PASS |
| AWX-001.5.1-R01.ps1 | 83db302e687e1877ace092b5874f661787154f2b | 535B825458CA40B1537D0BC5E989D5709AC36EBB30E8061042967C1380B79D3D | 8046ed7cb4cdb9bfc24041fbb7b1e1753f8b5eb2 | PASS |
| AWX-001.6-R01.ps1 | 50e930ad1a7c42e362369d2322121c184bf81334 | 41AC5039E7C6902E72C8A116BC7132C6C6F288F2765ED69C417217DB7B325AF7 | 2f990256a1e2aab526f39bf8a89177b6065d8ca5 | PASS |
| AWX-001.6.1-R01.ps1 | 0c9b55f5f872e874631dfbaf26b057afc9c219cf | 9F8FA0DD926B3DDE6094823112EB8AC73303B1BDFF139E88D9D3D16C54EEF5D4 | 6329bca390cf20e27b66b4c33e2308aa412d5b57 | PASS |
| AWX-002.2.2-R01.ps1 | b0d2b2f9d61636d36bf270a25877b58b2454cd49 | F33B5E58B19383F856E895E7E1AA5417E11BD31BA30A381728834A1780A44D4B | bd1c5724fa6f4bb0ae7b1bd529219e62620f0260 | PASS |
| AWX-002.2.2.1-R01.ps1 | e67080244f55ce3ca4b0e4e56cf348af51c1eb00 | 9950647F797ECAF21779F2735EBC279A759F79C869F5E4471DE023180968A08A | 674e1bb7d718149b6c1c04aa409184460b61b585 | PASS |
| AWX-002.2.3.2-R02.ps1 | 9c376380d9b4927431416f4a68b2570819e9adfa | F35282BA34F6007486B24469B1C046AAD9855C2C1467107624C9A79CA8368C32 | b34d9442018717f586353429798067cd5000983e | PASS |
| AWX-002.3-R02.ps1 | 8c84c735218ff05fc6f408694326521c1a00d29b | E78C6AC8FA5F045767172AD707F5C1D4793BFBF2C59581309DA62AD1439976C6 | 351aa43f175e7da5221eab9da42071ee8d26eb9e | PASS |
| AWX-002.4-R01.ps1 | 35a073a82873439a436cddf1886bde230e8fb737 | 52A8093EFF372DC2E35F669DDA18B7C7EE0E230744C157DAAE6989196D29FD82 | 717277bc6fa3b4320195c428698b9f057738f075 | PASS |
| AWX-002.5-R01.ps1 | c7539dc963dff4d00c0847a33a65d484259ba541 | 1B5D4EB343840F65B25AB5224D753DE29CEBC0C2D20F1EB3D31797A39369208E | 1b383128a1f003ed011bf5f40e1f35fb92e35187 | PASS |
| AWX-002.6-12-R09.ps1 | 34d96792bbc775d4afbfa7cf41b668d5d43b82cd | EC07B3109F78FE0769113CF988A2F3B18B4C4B887D3567EB9FB1256B48A83DCC | 37e9b8355961d77a311b0b8d3829ec4ef8f69912 | PASS |
| AWX-003-R07.ps1 | 2f25636155d168d6667485c80b007e440249c5b4 | 0F6F2F3D5C4EF3D6A1862163FB4B77566BE3B30FEAC28DE5A46BC3CE13B56F61 | 6b395c8eacaf26de0a896d29820f33ea4e3b5fdf | PASS |
| AWX-003-Reset-R03.ps1 | 29dda396d557019b656c03181d6795444d29c73e | FE5ED806BB16A9FC44ADECE7733822050E7021E6FE8A7F101C6F200943B59620 | 51508643e327dc466ee9535a671cffe127f867e8 | PASS |
| AWX-003C-R02.ps1 | 4a48ff765be3690c5d32b6a3440b42e3210955bb | ECF6C90458370D19FD00968B604D81E1678CA933776C26AF89B2AB55B413A4C9 | b1da531b5a65ebd2fae690535313b646182b1f96 | PASS |
| AWX-003V-R06.ps1 | bcd72b9d87cc7e6f89230acc94ed8f2ba87f4b9d | 4CEA93F41A0444FF1BC23A553E2C4637E4F687614F17412759E8403ED5D9AC08 | 07a454c368514b4cc13ee3078799ebf5db3d2bf1 | PASS |
| AWX-004-Guest-R02.sh | 23e4a3245565dd4d8f32f2603b9bc54c6c9e34c3 | 9AA9BF0EDE2272F22A0DFE2C903C71015405D3AF3036432055029D5E2BE25223 | 96facf6f94081c18b234eab99271bf4228eaa8d2 | PASS |
| AWX-004-R02.ps1 | 0127d1c1bc90fc937bed902ee1b5960e3759ba05 | F1BA3252FB65A9F43C7E24F931B8FB9C3E60420141A2F988F725C757F99538A3 | 2316566887246898e889ef59acc3a173890abee9 | PASS |
| AWX-005-Guest-R01.sh | 0adf896119cc7e04d814437c8ce949047791f9b0 | ADA5852A2012C21C490E46B53BAF62D440B02BE06E7AACC3084265787D93B1B3 | b4f6f067ac259f606ebc8626348ba451215266dc | PASS |
| AWX-005-R01.ps1 | a471da0346e90c749a428fe78a0d1c0a9bc99afa | 09A00C306BC06E13792C2264562DF0F18F251D4086B3C055DB791D44D4A9BBBB | 643c4f2bd7e06adfcc279ec73a263390ca85dc13 | PASS |
| AWX-006-Guest-R02.sh | dc62ce6c3b397fb913fc12f06b692292081c1bce | 146DCF363473A20749EB945BD545D996D4803809912FA36706D8F644D6EC1ABB | bbc154e4ded82d95af0f7863c5539ae7a5c812d1 | PASS |
| AWX-006-R02.ps1 | b7278e150e864dc75c85c33c54d2c2ee79fea0c8 | 94949EEC224F084D4D6B7E6934954A35C8C50098EADEFBDF026C10A2D7C278FB | eb2d24de80e76b33bf961c879808f887127deb3f | PASS |
| AWX-007-Guest-R02.sh | 95343c0d2d58f099ace4ce953edf751ce620f19a | 5685C7B35E2AD9E79E26FA5344A740D2495476972D591840BC972331CB53C858 | dbf162e729ac4b861ead15cbaf74f45ae25eeea6 | PASS |
| AWX-007-R02.ps1 | 92922ce664f58f85f72729466dd5754fbee34f99 | BAC99C8302C4E8BE11310F3800FBFDFBB58E20B579B4D913ACEC71A45D54EACB | 26c44872135cd875b887171da1c8822e5627092f | PASS |
| AWX-008-Guest-R03.sh | ced21bf8018c8f35e8529d38dfef34bd73b13a13 | 089E54223208447E3C15D411BB90F510289762C4BE65DC0AB8F6F2997698BC0D | 906d3bc9febd9464e7c1ce2052dd081c79f70485 | PASS |
| AWX-008-R03.ps1 | ced21bf8018c8f35e8529d38dfef34bd73b13a13 | BF4BC61C6F1654005C2AACF3FF9D93342E7DBEC202D4018910D8AED167893DB3 | 379df4f01395b2306f84312fd28cdfde01886cc0 | PASS |
| AWX-009-Guest-R01.sh | 53408d28bea030c1fa22fce9bf3f90cb4ec056a3 | 7E2D99B73B0A619ECB9A40BDE80692F14015982EA185FB89CE8629ADA7C2AE0E | ecb0505b5061e32326a80c60a1f26b0990722100 | PASS |
| AWX-009-R01.ps1 | 53408d28bea030c1fa22fce9bf3f90cb4ec056a3 | 9CC09814AA0C04FE64B0364129C001DFB9F942726A9B4F8235F4CB29FA47EEC2 | 6bad257df8058609cc437a0e304b921ad090cdea | PASS |

### 8. Exclusion inventory

The 32 other executable revisions are not referenced by current installation guide filenames or the mapped current internal retrieval chain. Keep in development/history; exclude from initial release candidate set subject to dependency-closure review. Do not delete them from GitHub. No conclusion that all historical invocations are obsolete for every possible recovery or audit purpose.

- AWX-001.2-R04.ps1
- AWX-001.2-R05.ps1
- AWX-001.2-R06.ps1
- AWX-001.2-R07.ps1
- AWX-001.2-R08.ps1
- AWX-001.2.1-R03.ps1
- AWX-001.2.1-R04.ps1
- AWX-001.2.1-R05.ps1
- AWX-001.2.1-R06.ps1
- AWX-001.2.1-R07.ps1
- AWX-001.3.3-R04.ps1
- AWX-001.3.3-R05.ps1
- AWX-001.3.4-R04.ps1
- AWX-001.3.4-R05.ps1
- AWX-002.6-12-R08.ps1
- AWX-003-R06.ps1
- AWX-003C-R01.ps1
- AWX-003V-R01.ps1
- AWX-003V-R02.ps1
- AWX-003V-R03.ps1
- AWX-003V-R04.ps1
- AWX-003V-R05.ps1
- AWX-004-Guest-R01.sh
- AWX-004-R01.ps1
- AWX-006-Guest-R01.sh
- AWX-006-R01.ps1
- AWX-007-Guest-R01.sh
- AWX-007-R01.ps1
- AWX-008-Guest-R01.sh
- AWX-008-Guest-R02.sh
- AWX-008-R01.ps1
- AWX-008-R02.ps1

The two Python test files (AWX-004-Guest-R01.Tests.py; AWX-004-Guest-R02.Tests.py) are development validation candidates, not customer runtime prerequisites. R02 test is referenced in the storage guide's provenance/test discussion. Retain internally; consider selected tests for release validation, not required runtime payload.

### 9. Proposed acceptance and continuation

AWX-CD-001 assessment complete for review (not client-release acceptance). Recommended AWX-CD-002: formalize the internal dependency closure and release-local resolution contract based on verified pins; jointly disposition client-independent requirements and the findings in §6, before any script modifications. The existing approved release design places actual packaging after PKI reference work; assessment can inform it, but the sequencing of subsequent implementation requires approval. Do not rewrite accepted scripts unnecessarily, do not change protected/reference infrastructure, do not publish without authorization.

### 10. Source links (assessment commit)
- [documentation/current-state-index.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/current-state-index.md)
- [documentation/installation/AWX-Installation-Runbook.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Installation-Runbook.md)
- [documentation/architecture/Infrastructure-Release-and-Distribution-Design.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/architecture/Infrastructure-Release-and-Distribution-Design.md)
- [documentation/architecture/Client-Independent-Ansible-Implementation-Design.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/architecture/Client-Independent-Ansible-Implementation-Design.md)
- [documentation/operations/AWX-Recovery-Runbook.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/operations/AWX-Recovery-Runbook.md)
- [verification/AWX-Clean-Rebuild-Verification.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/verification/AWX-Clean-Rebuild-Verification.md)
- [verification/Clean-Rebuild-Validation-Register.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/verification/Clean-Rebuild-Validation-Register.md)
- [documentation/installation/AWX-Host-Preparation-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Host-Preparation-Guide.md)
- [documentation/installation/AWX-Database-Storage-Configuration-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Database-Storage-Configuration-Guide.md)
- [documentation/installation/AWX-Ubuntu-VM-Installation-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Ubuntu-VM-Installation-Guide.md)
- [documentation/installation/AWX-Application-Installation-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Application-Installation-Guide.md)
- [documentation/installation/AWX-SSH-Client-Configuration-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-SSH-Client-Configuration-Guide.md)
- [documentation/installation/AWX-Operator-Installation-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Operator-Installation-Guide.md)
- [documentation/installation/AWX-K3s-Installation-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-K3s-Installation-Guide.md)
- [documentation/installation/AWX-Kubernetes-Preparation-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Kubernetes-Preparation-Guide.md)
- [documentation/installation/AWX-Web-Access-Configuration-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Web-Access-Configuration-Guide.md)
- [documentation/installation/AWX-Hardware-Verification.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Hardware-Verification.md)
- [documentation/installation/AWX-Restart-Persistence-Verification-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Restart-Persistence-Verification-Guide.md)
- [documentation/installation/AWX-Ubuntu-Installation-Preparation-Guide.md](https://github.com/jshealysh/secureheadway-infrastructure/blob/dcd64fe1feec075b757f3056fc3ee93d4a21c0db/documentation/installation/AWX-Ubuntu-Installation-Preparation-Guide.md)
