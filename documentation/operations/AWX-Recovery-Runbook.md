# AWX Recovery Runbook

**Navigation:** [Installation roadmap](../installation/AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-010](../installation/AWX-Installation-Runbook.md#13-configure-and-test-awx-awx-010) · [Final verification and closure](../installation/AWX-Final-Verification-and-Closure-Guide.md)

**Revision R02 | 2026-12-28 | Approved design with executable development candidate published; native qualification pending.** Use the candidate execution procedure below only after explicit authorization of an isolated target. Do not use for recovery of a working reference system or as a qualified customer release.

## 1. Purpose and applicability

Provide an independently executable means of preserving and restoring the installed AWX application following loss of its VM, operating system, Kubernetes cluster or PostgreSQL database. The recovered controller must be bootstrapped by the same authoritative installation implementation, using an authorized backup held outside the failed environment. It must not depend on the original AWX instance, a separately installed Ansible environment, an operational PKI service or access to the internal development repository in the eventual customer release.

CD-F07.1–07.5, native Operator backup/restore and the defaults below were approved on 2026-12-28. Apply CLIENT-014 and REL-009; reuse the authoritative installation rather than constructing a separate customer implementation. Existing AWX-009 restart PASS is not disaster recovery. Protect the original AWX/PKI VMs, and distinguish a controlled application restore from a failed-installation reset, network repair or reboot. No public logs containing secrets or raw sensitive backup data.

Historical [implementation history](../history/AWX-Implementation-History.md), section 10, contains restart fingerprint evidence only. The [network recovery procedure](2026-11-30-hyper-v-external-switch-migration-and-awx-recovery.md) remains historical/conditional. Refer to the [A.6 approval and implementation gate record](../AWX-Client-Distribution/AWX-CD-001A.6-Independent-Recovery-Remediation-Approval-R01.md).

## Candidate execution procedure

**Qualification status:** Source and offline fixtures only. This candidate reuses the normal authoritative AWX-001–007, AWX-008 registry, manifest, storage, HTTPS and readiness checks and AWX-009 restart controls. No actual backup/restore evidence, actual transfer/decryption test, Windows PowerShell parser or K3s execution exists. Do not claim CD-A6-V01–V09 PASS. Scope: isolated development/test source and distinct isolated recovery target. Never delete or shut down the reference.

Use the exact A.8.1 corrected source commit [b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f](https://github.com/jshealysh/secureheadway-infrastructure/commit/b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f) and [evidence lineage correction](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md). Normal mode and recovery share AWX-008 R08 / guest R05 and AWX-009 R06 / guest R02, after AWX-004 R05, AWX-005 R04, AWX-006 R06 and AWX-007 R06. No changes to guest scripts, recovery utility or external dependency pins. The [A.6 implementation record](../AWX-Client-Distribution/AWX-CD-001A.6-Executable-Recovery-Integration-R01.md) remains historical; do not mix evidence revisions.

### C1. Obtain verified recovery utility

Development: download the [immutable recovery utility](https://github.com/jshealysh/secureheadway-infrastructure/blob/5527c7d283c6f7ed943b56f768f56884d7ede4c6/documentation/installation/installation-runbook-scripts/AWX-Recovery-R01.py) using the approved existing workstation retrieval mechanism (release qualification instead uses the authenticated release-local file). Verify SHA-256 `40BFF390505AA53ADFDD107432F509A57F15D114D6F2508F98EFB2EA0B4833DB` with Get-FileHash. Transfer only that verified file to the authorized Ubuntu account with the installation-specific verified SSH/SCP trust from the installation runbook; do not bypass host or TLS verification. Use a unique temporary path; as root install into a dedicated root-owned private directory and independently rehash before running. Do not run from a user-writable location. The recovery utility is a native operational component, not a separate installation implementation.

Prerequisites: existing approved Ubuntu GnuPG package `gpg` (/usr/bin/gpg), trusted signed Ubuntu package provenance and native Python/PyYAML from the existing Operator installation. No acquisition or version upgrade is automated. If absent or provenance cannot be established, stop and use the existing dependency approval process. The executable candidate chooses standard GnuPG symmetric AES-256 encryption and native interactive prompts; no passphrase in args, logs or environment. Distinct encrypted destination and key retrieval are customer-controlled.

Example (substitute the actual verified private utility path; hash must exactly match):
```bash
sudo sha256sum /root/AWX-Recovery-R01.py
```

### C2. Capture on authorized disposable source

Complete the coherent AWX-008/009 and AWX-010 verification. Review actual source VM ID from Get-VM, actual configuration and no pending mutation; keep source quiescent, pause schedules/integrations, and retain selected source evidence. Use synthetic nonproduction credentials/data only during initial qualification. Confirm current signed package provenance and adequate actual storage. The native backup management pod is pinned; the utility insists on the current default local-path staging location on the measured root filesystem and a conservative database-size-based estimate plus 15 GiB remaining. This is not a filesystem quota or new disk minimum; unexpected configuration or insufficient space stops. Watch native capacity; do not retry blindly. A failed backup or restore can leave native resources and private evidence requiring review.

```bash
sudo python3 -I /root/AWX-Recovery-R01.py backup --vmid '<actual-source-vm-guid>'
```

The utility verifies completed AWX-008 and AWX-009 evidence, local K3s binary and node/PV identity, source AWX and DB claim, no queued/running jobs, samples private source application record IDs/admin/migrations before and after capture, creates a separate native backup staging claim, captures actual management image identity and three-file payload, compares original encryption-key identity privately, and creates a private encrypted archive under /var/lib/secureheadway-awx-recovery/<source-vmid>/<actual-backup-id>/backup.tar.gpg. It round-trips decryption and compares plaintext archive hash locally. Only transient verified plaintext local copies are then removed; native staging remains until independent export confirmation. Source remains protected. No physical secure-erase claim.

### C3. Independently protect and finalize

Copy only backup.tar.gpg from its root-private directory to an authorized transfer path with owner-only read permissions (unique filename, no overwrite). Use the same host-specific SSH/SCP trust; copy to client-controlled encrypted storage outside the failed VM and preferably outside the Hyper-V host failure domain. Check the downloaded ciphertext SHA-256 against the separately retained expected source value. Retrieve the copy on an independent authorized system and test that the independently held recovery key/passphrase can decrypt it (redirect plaintext to a secure sink such as /dev/null, inspect exit status; do not upload content or log secrets). Standard GnuPG interactive operation only. Source-side same-session round trip alone is not independent retrieval. Keep at least two verified independent points per the approved defaults.

After independent copy and key are proven, optionally release only the exact temporary backup resources with the verified root-owned adjacent export-receipt.json and the independently verified ciphertext digest. This is a separately approved mutation; the utility rechecks exact resource/claim/pod UIDs and requests explicit confirmation.

```bash
sudo python3 -I /root/AWX-Recovery-R01.py finalize-backup \
  --vmid '<actual-source-vm-guid>' \
  --archive '<absolute-root-private-export-receipt.json>' \
  --sha256 '<independently-verified-lowercase-ciphertext-sha256>'
```

Do not delete the retained encrypted archive or last known independent backup. Remove only authorized temporary transfer copies after verification. If cleanup fails or resources change, review manually, no automatic replay. Backup of a recovered source retains its recorded restore resources; temporary backup resources have distinct names.

### C4. Bootstrap distinct recovery target and native restore

1. Prepare a distinct Hyper-V VM, static guest IP, filesystem/VM/Kubernetes identities and storage. Establish and independently verify network isolation from all original managed systems, source controller and external integrations before restoring the app; only explicitly required approved dependency/source endpoints may be reachable. Initial test with synthetic data, no active schedules, no cutover. Complete AWX-001 through AWX-007 using the approved coherent chain.
2. Retrieve exact encrypted backup and trusted expected SHA-256 from independent storage using verified access/key custody. Transfer only ciphertext to the recovery VM; place in a root-owned private canonical path using guarded, non-overwriting copy, confirm SHA-256 matches independently held expected digest. The original backup stays outside the VM.
3. Run [AWX-008 R08](../installation/AWX-Application-Installation-Guide.md#run-awx-008-r08) steps 1–3 with the same explicit lower-case RecoveryArchiveSHA256 on every invocation. This binds the mode and archive to legitimate target evidence. No AWX application exists after step 3. Obtain and verify the same native utility as C1.
4. After separate isolated restore authorization, run:

```bash
sudo python3 -I /root/AWX-Recovery-R01.py restore \
  --vmid '<actual-recovery-vm-guid>' \
  --archive '<absolute-root-private-encrypted-backup-path>' \
  --sha256 '<independently-verified-lowercase-ciphertext-sha256>'
```

The utility verifies exact selected digest and prepared native target evidence, empty application/database PV, distinct source and target identity, safe exact archive member list and hashes, compatible version/pinned managed PostgreSQL, and API-defaulted reviewed source spec with generated secret references. Unexpected source/defaulted settings or secret collisions stop. The utility imports only the three guarded files into a distinct staging claim using the same pinned PostgreSQL image, checks actual staged hashes and dump readability, invokes the native Operator AWXRestore with reviewed target spec overrides and force_drop_db false, monitors actual management pod identity and restoreComplete, compares private AWX key identity and selected sampled database records, and writes a private root-owned restore receipt. It does not produce an AWX-008 PASS or create a fresh AWX CR separately. The verified source ciphertext stays unchanged. If actual management image or completion evidence is unobservable, the utility stops for review; no substitute or native replay.

5. Resume the *same* AWX-008 R08 in recovery mode at Step 4. It verifies actual restore CR, claim, management image, archive receipt, source/target identity, actual AWX encryption key identity and reviewed application manifest without creating an empty app; normal app/database/HTTPS checks remain. Complete through Step 8, using the newly issued and verified certificate and authorized admin login.
6. Execute [AWX-009 R06](../installation/AWX-Restart-Persistence-Verification-Guide.md#run-awx-009-r06) and the same AWX-010 smoke verification, using the recovered target's own exact evidence. Confirm restoration of expected selected user/project/inventory/templates/credential metadata and test decryptability of a synthetic credential without revealing its value or using an external managed target. Record genuine RPO/RTO, private sanitized results and negative-path evidence. Nothing is marked release-qualified from a mere restore receipt. Restore CR and staging PVC are retained for downstream receipt checks during qualification; controlled retirement/removal of the plaintext staging copy after verification remains a follow-up safety qualification requirement before distribution (do not delete it or bypass the verifier now).

### C5. Final verification and closure

After the applicable AWX-009 and AWX-010 checks and actual recovery observation, use [AWX-011/012 R02](../installation/AWX-Final-Verification-and-Closure-Guide.md). Fresh installation does not require a destructive restore exercise; explicitly record the actual initial backup disposition (approved default after AWX-010). For a completed backup, finish approved independent export and backup staging finalization before the final live check. The recovery-mode final check revalidates actual restore lineage and retained staging; never delete the restored staging claim to obtain PASS. Separately qualify safe retirement before distribution. Closure only changes the exact confirmed installation pointer; no backup or recovery material is removed. Candidate native qualification pending.

## 2. Approved recovery mechanism — native AWX Operator

Reviewed upstream AWX Operator 2.19.1 at approved immutable source commit dd37ebd440edf953d822f2c134833a44a8e77532, not devel/latest. The exact upstream roles and CRD schemas support AWXBackup and AWXRestore. The Operator already performs native application backup/restore. No need to create custom SQL dump/restore logic, separate client installation scripts, a custom Ansible orchestration environment, full VM imaging service, or a new backup server just to satisfy this local development/test requirement.

The native backup role uses PostgreSQL custom-format pg_dump without table exclusions by default, captures the deployment spec and associated secrets, and records its output claim and directory. At the pinned source, the backup directory contains:

| File | Purpose |
|---|---|
| tower.db | Custom-format logical PostgreSQL application database dump. |
| awx_object | AWX deployment spec and previous deployment name. |
| secrets.yml | Required generated AWX secrets and relevant referenced secrets handled by the role. |

The role gathers the AWX secret key, admin password secret, websocket and PostgreSQL configuration secrets, and specified TLS/pull/receptor secrets according to its code. Treat all three files, plus associated metadata, as sensitive. The original AWX encryption key is essential for decrypting previously stored automation credentials; a new key with an old database is not equivalent recovery. Local login must be verified; the upstream restore README warns that the admin password secret may replace the admin user's password. Verify effective login without exposing either password.

The logical dump is a database snapshot, not point-in-time recovery, continuous log replication, a complete PostgreSQL server/roles/tablespaces dump or a VM backup. The Operator creates future event-table partitions by default before the dump; backup is an authorized operation with expected database/cluster writes, not read-only verification. Ensure the controller is idle and configuration/credential changes are paused for a consistent backup window spanning dump and spec/secret capture.

The upstream restore role can restore a new deployment directly from a staged PVC and backup directory without the original AWXBackup resource. It creates the AWX resource itself; for the managed DB it rewrites the database service identity and then performs pg_restore --clean --if-exists. This is destructive to a target database if misdirected. The first supported recovery scope must be a new, empty, explicitly isolated recovery target, not in-place repair of the original controller. Do not use upstream delete-old-CR/PVC instructions against the reference or customer source. Do not authorize force_drop_db.

Native application backup is the approved approach over copying a running PostgreSQL VHDX or making a Hyper-V checkpoint. A separately approved consistent full-VM backup can supplement it later, but is not required for this independently executable application recovery. It would not replace the release bootstrap or a verified independent restore test.

**Important actual source finding:** Both backup and restore management pods choose their PostgreSQL image through their own image fields or Operator RELATED_IMAGE/default. They do not inherently inherit the AWX CR's approved PostgreSQL child digest. The exact CRD accepts postgres_image and postgres_image_version. Explicitly specify and verify the current already-approved PostgreSQL image for both operations (and any export/import helper); no new pin:

- Repository: quay.io/sclorg/postgresql-15-c9s
- Version field: latest@sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4 (the existing reviewed tag combined with the immutable Linux amd64 manifest digest; never use latest alone).
- Approved index: 60d26c871acef3980287384c0d0dbd8cdddcbbac367ff40f88c15553cc387599
- Approved config: 3d129c5da5d9b17489beb2bbfd069916404c143370a3509f8fa2f0586a78a0b0

Verify the actual rendered management pod image and job-correlated runtime identity while observable, using the installed approved image contract. An allowed tag alone, success condition alone, or config hash without matching manifest context is insufficient. Retain no_log true. Image availability and native backup/restore behavior remain untested. No dependency versions changed.

## 3. Approved recovery objectives and customer choices

RPO (Recovery Point Objective): maximum acceptable loss of data measured in time relative to a recoverable backup. RTO (Recovery Time Objective): targeted time from declared loss to verified usable recovered AWX. Neither is a guarantee from a restart test. The administrator approved the following starting values on 2026-12-28 for the current local development/test implementation:

| Classification | Recommended policy |
|---|---|
| Default backup frequency | After initial AWX-010 success, after meaningful configuration/credential/project changes, before upgrades or maintenance, and at least daily on active-use days. Manual for this phase; scheduler automation deferred. |
| Default RPO | 24 hours of activity, conditional on successful protected backup export at the required frequency and availability of the restore key. A missed, unverified or unreachable backup cannot satisfy it. |
| Default RTO | 8 working hours (one working day), an approved planning target to measure during an isolated full restore, not an established capability or SLA. Includes access to release and backup, substrate bootstrap, restore, HTTPS, smoke execution and verification. |
| Default retention | Keep at least two successfully exported, independently verified recovery points as a starting recommendation; review frequency, retention and available storage with the customer. Do not automatically prune or overwrite the last good backup. |
| Minimum requirements | Complete authorized backup payload plus required secrets and metadata, independently accessible protected copy, reviewed compatible versions, actual capacity, integrity and provenance verification, isolated recovery target, restored data/identity/function verification. |
| Customer-specific values | Backup destination outside VM, access controls, encryption and independently available key custody, acceptable data loss/time targets, backup window, retention, target VM identity and network, TLS trust and actual paths. |
| Discovered values | Source deployment identity, versions, actual backup directory/claim/PV, observed dump and archive sizes, free storage, actual backup time, backup age and measured recovery elapsed time. |

These are recommended starting values, not new enforced VM sizes or universal customer requirements. Do not change prior approved CPU, RAM, database VHDX defaults/ranges or fixed PV gates. These defaults are approved; customer-specific alternatives remain allowed. This workstream does not introduce automated backup management, commercial SLAs or high availability.

## 4. Original approved recovery procedure design (retained for governing requirements)

### 4.1 Prepare and capture a recoverable backup

1. On the authorized controller, verify applicable AWX-009/010 readiness, identity, installed approved versions, dedicated DB mount and current authoritative configuration. Select a changed-but-idle controller and designated backup window. A historical PASS for a different environment/revision is not sufficient. For initial qualification choose disposable test source with synthetic test data, not the reference AWX or PKI VM.
2. Confirm no active or queued user jobs; pause scheduled jobs, notifications and configuration/credential changes by approved native administration methods as needed. Record private selected application-object baseline and source backup snapshot time. Native backup updates its own CR, management pod and can precreate partitions.
3. Use an explicit dedicated backup staging PVC, not the PostgreSQL PVC. The existing K3s local-path StorageClass may provide temporary staging if its actual location, PV, permissions and filesystem headroom are verified; do not assume the requested PVC size is a quota or reserve. Calculate space from observed database and retained/exported archive sizes, concurrency and measured overhead; preserve required installation/runtime free-space guards. If insufficient, stop and propose a separate suitable backup storage location with customer approval; no new universal VM disk. The temporary staging copy is not an independent backup. Avoid silently using a default StorageClass.
4. Apply a unique, reviewed AWXBackup CR referencing the actual intended deployment and dedicated claim (or explicit reviewed staging class and measured capacity if creating a claim). Explicitly set the approved postgres_image and postgres_image_version values, no_log true, empty pg_dump_suffix (complete backup), no automatic cleanup on deletion, expected pull settings. Do not set backup_pvc_namespace to a different namespace for this first scoped solution. Validate supported CRD schema and server dry-run first; capture actual management pod image identity, selected claim and results; allow bounded progress, not unlimited retries. Status backupDirectory and backupClaim are set after successful role completion; verify and record actual values, operator health and absence of failure conditions. Do not invent a backupComplete field in this version.
5. Validate the complete directory and expected three regular nonempty files, safe paths and permissions, expected managed DB configuration and known image pins without outputting secret data. Where appropriate, use the same approved PostgreSQL utility image to inspect pg_restore --list privately as a readability check (not proof of functional restore). Ensure actual required secret names/key material are present; verify privately, do not print secret value or include secrets.yml in logs. No automated deletion of prior recoverable points. Resume source schedules/changes only after approved backup window closes and safe source state confirmed.

### 4.2 Export and protect the backup

The Operator's own transient PostgreSQL management pod is removed after successful capture. Access the verified staging volume separately using an approved native method, for example a tightly scoped transient read-only helper pod using the same already-approved PostgreSQL image; verify access mode, image and observation, not an arbitrary new image. Stream/copy only the identified backup directory without a TTY or credentials in commands, check transfer exit statuses and complete integrity. Use existing trusted tools wherever possible. Do not expose the cluster admin API or attach the PostgreSQL PV for this export.

Create a private authenticated/trusted recovery record, including source installation/revision identity, approved versions/digests, observed backup timestamp and directory, file sizes/hashes, private selected object baseline, site-specific configuration necessary to rebuild, and exact approved dependency/release identity. Verify filenames, relative paths, regular files only, no symlinks/special files, no unsafe archive traversal or extraneous files. Protect the record with the same confidentiality/access control as the backup. Integrity hashes detect corruption; obtain expected identity through a trusted independently held record, not an untrusted self-declared hash or forwarded archive.

Store the complete backup and its metadata encrypted at rest outside the AWX VM, ideally outside the Hyper-V host's failure domain with an independent copy. Use a customer-approved independently accessible encrypted archive or storage mechanism (e.g. an existing managed encrypted backup destination; a standard GnuPG encrypted archive is a candidate if required and approved/available on both ends). Validate native tool provenance, encryption/decryption behavior and a recovery key/passphrase custody and retrieval method independent of AWX or future PKI. Do not roll new crypto or impose an unreviewed tool install. No password in arguments, logs, persistent environment variables or repository. Use verified SSH and strictly scoped temporary staging only, root/admin permissions and protected originals; avoid claiming secure physical erasure from SSDs. Kubernetes Secret base64 and logical database credential encryption are not substitute for encrypting the backup payload; the backup also contains the encryption key.

Verify byte integrity after export, protected destination access, actual decryptability/readability by the authorized recovery operator and independently available key; a matching ciphertext hash alone is not proof of recoverability. Retain at least the approved number of protected points, do not automatically delete or remove the original/last verified copy. File-level export and approved recovery utility choices require implementation and native qualification during implementation. No actual protected artifact exists from this review.

Required private companion material: client installation configuration excluding plaintext credentials from public distribution, release/version manifest, backup identity/hashes, approved project source resolution and any manually managed project content/custom files not captured in AWX DB. Do not assume a project checkout/cache is durable (projects_persistence false), or that arbitrary external credentials, external services, host NGINX files or external CA private keys are included in Operator backup. Use same playbook and approved project source from release; recreate host-specific NGINX and temporary certificate through the authoritative configuration path, not by copying the old guest OS, trust store or certificate blindly. Where later PKI is present, restore trust/certificate through its separate approved workflow; independently verified temporary HTTPS remains available for bootstrap.

### 4.3 Independently rebuild and restore

1. Select a unique isolated recovery VM, VHDX paths, hostname/IP and verified administration identity. Never boot another controller at the same active address or route it to the same targets. Enforce Hyper-V/network isolation before the restored AWX resource starts (restored schedules, notifications, queued automation and credentials may otherwise trigger external effects). Deny access to managed systems and external services except explicitly necessary read-only approved dependencies/verification source in the qualification phase. Record the isolation and absence of source-controller dependencies. Prestage approved dependencies if necessary. No ref-controller shutdown/deletion, reformat or reset for the test.
2. Retrieve the authenticated approved release components, protected backup and independent key. During development AWX-CD-001B may use reviewed exact development source; eventual AWX-CD-002 release test must block internal repository access. Reuse AWX-001 through AWX-007 on the new target with chosen unique values, existing approved image/disk/persistence guards and new target identity. New physical VM, machine ID, root/DB filesystem UUIDs, Kubernetes node/PV/PVC UIDs and PostgreSQL system identifier are expected for a logical restore; do not copy old identifiers or pretend they are unchanged.
3. Establish the new empty dedicated database PV and AWX namespace/Operator. Confirm no AWX CR, active database PVC or deployment on the recovery target (and no other colliding objects). Stage the independently verified backup into a separate PVC in the new namespace, with controlled extraction and exact file/manifest checks; keep encrypted original outside target unchanged. A temporary writable helper is limited to import; after validation remove only its authorized transient objects when appropriate, never delete the only backup. Keep explicit backup claim separate from the dedicated database PV.
4. AWX-008 recovery-specific branch must reuse compatible preflight, registry/image/manifest generation and HTTPS/config verification; differ only at the application restore action and necessary evidence/adaptation. Use the new target's approved application spec including fixed internal names required by the existing scripts (namespace/deployment awx, dedicated PV, standard managed PostgreSQL 15 and 80 GiB claim), with the new customer IP in trusted CSRF origin. Review backed-up spec in private; merge approved target-specific overrides including extra_settings list as a whole (upstream spec_overrides is shallow), image and storage config, no external database targets. Preserve critical restored secrets and verify managed DB identity; do not blindly reuse old connection values. Never restore an untrusted/tampered dump, as restore executes its database objects. Use explicit immutable pins and no external/latest fallback.
5. Apply a unique reviewed AWXRestore CR to that new isolated target, with backup_pvc and actual backup_dir as source, deployment_name awx, explicit approved PostgreSQL image, reviewed spec_overrides, no_log true and force_drop_db false. This path does not require original AWXBackup object or live controller. The role creates the restored AWX CR and performs pg_restore. Do not also run the current normal AWX-008 deploy step, create empty app first, or delete anything from the reference. Validate CR schema and target scope, then await status.restoreComplete true, operator health, actual management image, restored deployment and PostgreSQL binding. Stop on error: preserve evidence and the recovery copy; no automatic reapply/drop/deletion.
6. Adapt necessary readback guards/evidence intentionally. Current AWX-008 guest accepts recovery=="no", expects strict stage lineage and compares saved manifest and live AWX CR; restored spec contains restored secret references. AWX-009 verifies an AWX-008 PASS evidence chain and original live identities. Extra backup/restore resources may affect current namespace inventory allowlists. Do not loosen all allowlists, hand-edit PASS records or reuse baseline evidence. Implement exact recovery branch and evidence lineage plus narrowly enumerated backup/restore PVC/CR resources, reusing actual validation logic. Assess guest/host wrapper and consumer revisions together; no forced change to other unrelated steps. Normal fresh-install behavior remains unchanged. Decide precise source impact during detailed recovery-mode implementation.
7. Recreate HTTPS through existing guarded AWX-008 components, validate new target TLS identity independently and use the appropriate approved local trust method; no bypass. Validate login, exact AWX/PostgreSQL/operator versions, exact approved images and new persistent storage. Compare privately selected restored application objects/state (organizations, inventories, users/teams, projects, templates, credential metadata, known records) against backup snapshot. Privately compare original/recovered AWX encryption-key identity and demonstrate decryptability of a synthetic nonproduction credential by a supported controlled verification that yields only pass/fail, without displaying secret data or calling real systems. Key presence, metadata count, login or a credential-free smoke job alone does not prove credentials decrypt.
8. Preserve and inspect restored schedules/integrations without enabling unintended actions. Use the unchanged A.5 AWX-010 localhost smoke playbook and verified source, no job credentials or managed hosts. Record new job/SCM revision/actual EE image/recap, check expected saved objects survived rather than create an apparently working empty controller. Perform applicable AWX-009 restart/persistence verification using the *new* target's pre-restart evidence after restore. Verify automatic recovery, stable recovered filesystem/database identities and selected data across its reboot, not equality to lost device IDs.
9. Measure actual recoverable backup age and elapsed restoration time, document observed deviations from selected RPO/RTO, and preserve protected test evidence. Keep target isolated until explicit authorized decision about cutover. In-place restore, reuse of original VM/disk/IP, or reconnecting real credentials/schedules/managed targets requires separate review and explicit approval. No automatic failover, destructive reset or cutover in initial qualification.

## 5. Native resource contract (reviewed templates; not executable recovery instructions)

The following illustrative manifests use the already-installed `awx.ansible.com/v1beta1` resource schemas from the pinned Operator. They must be rendered with verified target, unique resource names, discovered source values and a reviewed recovery specification. They are intentionally not standalone scripts. Do not apply them to any live controller based on publication of this design. The approved authoritatively integrated procedure, actual storage capacity, encryption/export implementation, evidence contract and isolated target authorization must be available before application. Native server dry-run with strict validation is required on the authorized target, but a dry-run is not proof of execution.

### 5.1 Native backup resource

```yaml
apiVersion: awx.ansible.com/v1beta1
kind: AWXBackup
metadata:
  name: <unique-backup-resource-name>
  namespace: awx
spec:
  deployment_name: awx
  backup_pvc: <dedicated-backup-staging-claim>
  postgres_image: quay.io/sclorg/postgresql-15-c9s
  postgres_image_version: "latest@sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4"
  image_pull_policy: IfNotPresent
  clean_backup_on_delete: false
  pg_dump_suffix: ""
  no_log: true
```

The pre-created dedicated backup claim must be independently verified and distinct from PostgreSQL data storage. A storage request does not establish free space. The existing installation's namespace and deployment names are fixed internal values, not customer hostnames. Source identity, existing AWX readiness and a quiet backup window are required. Before application, review the target and check the rendered manifest with `sudo k3s kubectl create --dry-run=server --validate=strict -f <reviewed-backup-manifest>`. Rendered manifests must not contain literal placeholders. Do not use update/reapply to retry a failed backup automatically.

On an authorized native run, completion evidence includes the actual `status.backupClaim`, `status.backupDirectory`, successful reconciliation, actual management pod image and exact directory/file verification. Read only the selected resource's status; do not dump secrets or broad cluster records. Capture the image while the management pod exists; this Operator removes the pod at completion. Use the exact three files and private recovery metadata from the approved design; export and encrypt to the chosen independent destination before classifying the backup as recoverable.

### 5.2 Native restore resource

```yaml
apiVersion: awx.ansible.com/v1beta1
kind: AWXRestore
metadata:
  name: <unique-restore-resource-name>
  namespace: awx
spec:
  deployment_name: awx
  backup_source: PVC
  backup_pvc: <verified-staged-recovery-claim>
  backup_dir: <verified-native-backup-directory-under-/backups>
  postgres_image: quay.io/sclorg/postgresql-15-c9s
  postgres_image_version: "latest@sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4"
  image_pull_policy: IfNotPresent
  force_drop_db: false
  no_log: true
  spec_overrides:
    # Render from the shared, reviewed target application specification.
    # Includes the exact compatible image/storage settings and complete
    # target-specific extra_settings (CSRF origin). No secrets in this file.
    # Not an empty or arbitrary operator-provided override.
```

Do not apply this example: the complete reviewed spec_overrides object has not been rendered and the target must be empty, isolated and authorized. Bind the actual staged backup directory to the same claim in the new environment. The original AWXBackup custom resource is not required; use its verified exported payload. The backup claim is not the target PostgreSQL claim. Validate the exact effective spec (shallow merge), managed database secret/service identity and image chain before launch. The approved recovery-mode orchestrator must prevent conflicting AWX-008 fresh deployment and maintain new target evidence. Strict server dry-run only after target verification; no force drop, existing controller/PVC deletion or reference cutover. Actual `status.restoreComplete: true`, operator reconciliation, data/credential validation and V01–V08 are required. Do not mark restoration verified just because this status is true.


## 6. Approved independent verification gates

| ID | Required evidence |
|---|---|
| CD-A6-V01 | Authorized source identity, compatible versions, readiness, idle backup window, selected recovery objectives and capacity. |
| CD-A6-V02 | Native Operator backup completes, actual claim/directory, approved management image and complete expected payload. |
| CD-A6-V03 | Independently accessible encrypted exported backup + trusted integrity/provenance record; verified after export and successful key retrieval/decryption/readability. |
| CD-A6-V04 | Isolated new target, clean bootstrap verified through AWX-007, separate staged backup claim, expected backup payload, dedicated empty target storage; source inaccessible for recovery. |
| CD-A6-V05 | Native restoreComplete true and actual image/managed database/storage/target identity/restore lineage verified. No force drop or external database. |
| CD-A6-V06 | Correct new HTTPS trust and admin login; restored selected application data, preserved actual key identity and synthetic credential decryptability verified privately. |
| CD-A6-V07 | AWX-010 smoke job PASS with exact reviewed project and image plus applicable AWX-009 recovered-target restart/persistence PASS and selected data retained (normal installation evidence not fabricated). |
| CD-A6-V08 | RPO/RTO measured against approved targets, sanitized evidence retained; expected negatives (tampered/wrong identity, unavailable key, insufficient capacity, wrong target, wrong image, missing source files) block before destructive or dependent actions. |
| CD-A6-V09 | Repeat with authenticated customer release and independently protected backup, no access to internal repo, old AWX/controller Ansible or PKI service. Separate release qualification; not accepted at A.6 source review. |

Stop dependent work on FAIL or REVIEW REQUIRED; unexecuted, unobserved or not independently correlated checks must not be marked PASS. Restore test requires explicit target and scope authorization. Do not destroy the reference to test recovery.

## 7. Implementation and qualification gates (original approved design)

Original approved implementation requirements, retained as traceability; the R02 candidate implementation is described above. Runtime and release gates remain open:

- Design and publish the narrow, compatible recovery branch within the existing AWX-008 host and guest implementation (or shared authoritative orchestration) rather than duplicating its registry, storage, manifest, HTTPS and validation mechanisms. Precisely review each affected downstream consumer, including AWX-009 and its required AWX-008 evidence. Keep fresh installation unchanged.
- Implement reviewed protected export/import, including actual backup staging access, independently available encryption/key custody contract, archive integrity and safe extraction. Select and validate an approved customer-specific encryption method without introducing unreviewed tools or hard-coded destination requirements.
- Review manifest/evidence lineage, actual source changes and SHA-256/pins together. Verify static positive/negative fixtures and native PowerShell/Linux parsing where applicable. No invented PASS status or bypass of prior guards.
- Approve and execute an isolated recovery qualification with synthetic data, source controller unreachable during recovery, distinct target and controlled network. Verify V01–V08 against actual evidence, including measurement against the approved RPO/RTO. AWX-CD-001B must demonstrate clean corrected-baseline install and recovery; AWX-CD-002 separately qualifies V09 with release-only resolution. Protect originals.
- Do not advance to client release readiness until the implementation and qualification gates are complete. Keep PKI workstream separate and preserve all already approved dependencies and existing historical evidence.

## 8. Reviewed sources

Secure Headway immutable development baseline:

- [Current State Index](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/current-state-index.md)
- [Remediation Plan R02 (CD-F07)](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/AWX-Client-Distribution/AWX-Existing-Implementation-Remediation-Plan-R02.md)
- [Existing recovery runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/operations/AWX-Recovery-Runbook.md)
- [REL-009 release design](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/architecture/Infrastructure-Release-and-Distribution-Design.md)
- [Existing approved dependencies](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/architecture/AWX-External-Dependencies.md)
- [AWX-006 guest R03](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/installation/installation-runbook-scripts/AWX-006-Guest-R03.sh), [AWX-007 guest R02](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/installation/installation-runbook-scripts/AWX-007-Guest-R02.sh), [AWX-008 guest R04](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/installation/installation-runbook-scripts/AWX-008-Guest-R04.sh), [AWX-009 guest R01](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/installation/installation-runbook-scripts/AWX-009-Guest-R01.sh)
- [AWX-010 verification guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/203744d8bb25c48ebe0e8ce2a17db3de133d7cc5/documentation/installation/AWX-Smoke-Job-Verification-Guide.md)

Upstream pinned Operator 2.19.1, immutable commit dd37ebd440edf953d822f2c134833a44a8e77532, fetched through repository connector:

- [Backup README](https://github.com/ansible/awx-operator/blob/dd37ebd440edf953d822f2c134833a44a8e77532/roles/backup/README.md), [Restore README](https://github.com/ansible/awx-operator/blob/dd37ebd440edf953d822f2c134833a44a8e77532/roles/restore/README.md)
- [Backup CRD schema](https://github.com/ansible/awx-operator/blob/dd37ebd440edf953d822f2c134833a44a8e77532/config/crd/bases/awx.ansible.com_awxbackups.yaml), [Restore CRD schema](https://github.com/ansible/awx-operator/blob/dd37ebd440edf953d822f2c134833a44a8e77532/config/crd/bases/awx.ansible.com_awxrestores.yaml)
- [Backup role tasks](https://github.com/ansible/awx-operator/tree/dd37ebd440edf953d822f2c134833a44a8e77532/roles/backup/tasks), [Restore role tasks](https://github.com/ansible/awx-operator/tree/dd37ebd440edf953d822f2c134833a44a8e77532/roles/restore/tasks) — fetched init, postgres, secrets, awx-cro/import_vars, deploy_awx, cleanup and update_status tasks as applicable; reviewed management pod templates, image selection, status fields and restore spec overrides.
- [AWX 24.6.1 secret handling](https://docs.ansible.com/projects/awx/en/24.6.1/administration/secret_handling.html) and [credentials](https://docs.ansible.com/projects/awx/en/24.6.1/userguide/credentials.html)
- [PostgreSQL 15 logical dump documentation](https://www.postgresql.org/docs/15/backup-dump.html)

**Status:** Approved design preserved; R02 executable candidate integrated with AWX-008 R08 and AWX-009 R06. Offline fixture verification only. Native Windows parsing, actual GnuPG/package provenance, staging/dump/export/import, management image evidence, restored data/credential and isolated restart/smoke qualification remain pending. Retire restore staging safely before release. Release-only qualification remains separate.

**Navigation:** [Installation roadmap](../installation/AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-010](../installation/AWX-Installation-Runbook.md#13-configure-and-test-awx-awx-010) · [Final verification and closure](../installation/AWX-Final-Verification-and-Closure-Guide.md)
