# AWX-CD-001A.9 — Local Component Resolution Implementation

R01 | 2026-12-30 | **Source implementation; native and package qualification pending.**

## 1. Scope and immutable lineage

John approved the [detailed A.9 review](AWX-CD-001A.9-Local-Component-Resolution-Review-R01.md), including CD-A9-V01–V07. CLIENT-014 and CLIENT-017 apply. The [pre-change immutable baseline](https://github.com/jshealysh/secureheadway-infrastructure/tree/8c29f859fc1932be62eb12dc21f233ca254e9ffa) retains the complete former documentation, invocation files, engineering references and approval history. [A.8.1 evidence correction](AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) remains authoritative for the unchanged executable/evidence lineage. Archived invocation revisions are preserved, not current release inputs. No software version, capacity/default, safety requirement, reference evidence, guest script or smoke playbook changed.

## 2. Local contract

Use the root-level `Invoke-AWXComponent.ps1` and the [source inventory](../Component-Inventories/AWX-Local-Component-Inventory-R01.json). The inventory specifies 40 file identities (39 selected original/revised components plus launcher), exact bytes/SHA-256/Git blob identity, original immutable source commits for unchanged components, and 26 explicit activity-to-dependency mappings. The seven new invocation revisions replace only internal acquisition with a verified exact local sibling path; they retain target, elevation, genuine Boolean approval, interval, preparation-only, hash/syntax guards and child execution markers. All 31 other scripts and the original smoke-test playbook are byte-identical. No old invocation file is deleted.

The launcher resolves paths from its own script root, not the current directory, and invokes only the listed activities. For wrappers the default is read-only execution, `-PrepareOnly` is safe preparation, and `-ValidateOnly` verifies the complete selected component set without execution. AWX-002.2.2 supports verified source inspection. AWX-010 and AWX-Recovery identify local verified artifacts, not controller/guest execution. The final controller receives the unchanged probe/library paths, configuration and actual observation/verification record; the existing final evidence checks are not replaced. Child-level PASS/FAIL/REVIEW remains authoritative; dispatcher completion is not installation readiness.

The launcher requires 64-bit elevated Windows PowerShell 5.1 and a separately authenticated expected manifest SHA-256 via `-ManifestSHA256` or process-only `SECUREHEADWAY_AWX_MANIFEST_SHA256`. The build must authenticate the package and launcher independently **before** invocation. It verifies manifest bytes before parsing and exact selected identities, lengths, hashes and PowerShell syntax, rejects unknown, ambiguous, missing or mismatching entries, verifies path containment, local drive type and ancestor reparse points, and rechecks selected files immediately before dispatch. Access to the extracted folder must be restricted to trusted administrators; hashing is not a guarantee against concurrent writes by trusted or compromised administrators. No policy bypass, retrieval fallback, new persistent pointer, or internal network access.

### Manifest interface for AWX-CD-002

UTF-8 JSON without BOM; root members `Schema: "SecureHeadway-AWX-ReleaseManifest-R01"`, `ReleaseId` (nonempty ASCII identifier), `Files` array. Every file entry has canonical slash-separated `Path`, exact `SHA256` (64 hex digits), nonnegative integer `Bytes`. Include every file listed by the source inventory and the selected customer documentation (14 installation guides/runbook, external dependencies and recovery). Optional root README may be included. No old revisions, internal records, tests, engineering/Git object history, secrets, evidence, VM state or customer-generated configuration. Use the repository-relative layout; do not rewrite any packaged executable, playbook or documentation. Source inventory is internal build input, not the runtime manifest. Build must validate the entire package inventory, exclude unexpected files, authenticate distribution and manifest using an independently trusted channel, and verify extracted identical bytes and access restrictions. Root path may contain spaces. No release manifest or actual ZIP is created in this phase.

## 3. Documentation

All 24 retrieval/inspection blocks in the ten identified guides are now local commands. The roadmap includes one-time local setup. Smoke and recovery instructions use the same resolver. Existing optional paths, prompts, external software acquisition, matching evidence revisions and verification procedures remain applicable. The pre-change source links and historical material remain available at the immutable baseline above. The relative-link/anchor check covers 16 customer-facing Markdown documents and selected local components; source package content still requires CD-A9-V08 validation.

### Important smoke-project delivery constraint

The original AWX-011/012 R02 controller requires both ProjectRevision and JobRevision to equal `f85c5a61e9fa6880b70f26a43e0fba8afb48a800`, along with the exact playbook, execution image and correlated observation. A fresh release-only Git repository containing only the same playbook will ordinarily have a different commit ID. The original playbook is unchanged and its SHA-256 is verified locally, but a Windows file is not an AWX project. Do not distribute development history merely to satisfy this check, invent a source revision, or weaken the verification. AWX-CD-002 must demonstrate an approved release-only source that satisfies the exact revision guard, or request separate approval for a narrowly scoped authoritative evidence-identity reconciliation before packaging. Do not advance to smoke execution/closure without resolving this constraint.

## 4. Independent verification status

| ID | Source result | Remaining native/package evidence |
|---|---|---|
| CD-A9-V01 | PASS — 7 new local wrapper revisions, 32 byte-identical retained components including playbook; prior revisions retained | Native wrapper execution pending |
| CD-A9-V02 | PASS — 24 caller/inspection blocks replaced, 26 activity mappings, smoke/recovery local acquisition documented, no project-internal retrieval in selected components | Actual AWX project delivery and independent transfer/restore pending |
| CD-A9-V03 | STATIC PASS — exact component identity and closure, path/drive/reparse checks, manifest trust and SHA/parser gates reviewed | Native positive and negative fixtures pending |
| CD-A9-V04 | STATIC PASS — original Boolean, shell/target, interval, preparation, digest, syntax and child execution guards preserved in new wrappers | Native marker/negative fixtures pending |
| CD-A9-V05 | PASS — unchanged 31 scripts and smoke, external acquisition and safety/evidence guards unchanged | No infrastructure exercised |
| CD-A9-V06 | PASS — relative paths and anchors of 16 selected Markdown documents, local activity mappings and removal of internal retrieval references | Actual extracted bundle navigation pending |
| CD-A9-V07 | Source inventory and independent static tests PASS; immutable publication/readback to be verified against exact Git objects | Native Windows PowerShell 5.1 unavailable in source verification environment; no claim of parser or runtime PASS |

[Static test](../Engineering-Verification/tests/AWX-CD-001A.9-Static.Tests.py) compares the source candidate with the immutable pre-change source directory; ran successfully in Python 3.12. [Native fixture](../Engineering-Verification/tests/AWX-CD-001A.9-Native.Tests.ps1) validates each activity using a disposable private fixture root, separate working directory, preparation-only wrappers, wrong host/Boolean/path, missing/malformed/mixed/tampered/duplicate entries and reparse ancestor. It does not invoke install/guest activities. Run in elevated native Windows PowerShell 5.1 on an isolated trusted machine before package qualification. No native PowerShell test was executed here. Actual host, VM, AWX and PKI infrastructure were not modified.

## 5. Continuation

AWX-CD-002 builds/authenticates the AWX-only qualification bundle (CD-A9-V08); resolve the smoke SCM identity constraint above before finalizing it. Resume AWX-CD-001B (CD-A9-V09) only with the identical independently authenticated bundle, isolated target, matching evidence and actual runtime/recovery observations. Retain applicable user host results and confirm the missing AWX-001.2 execution evidence. Combined AWX/PKI release remains subject to PKI-010 and later approval. No customer distribution or production qualification is asserted.

## 6. Independent publication readback

- Immutable A.9 source snapshot: [`0a9a8c8eb7c08fbf69e560e8d4a0d8a63b9afcae`](https://github.com/jshealysh/secureheadway-infrastructure/commit/0a9a8c8eb7c08fbf69e560e8d4a0d8a63b9afcae). Use this source snapshot as the packaging input, subject to later approved reconciliation.
- Main ref was read independently and matched the source commit; recursive tree `9cf992ffed7e2c9b57df620c2e75f1948849650d` was not truncated. All 29 changed paths matched the locally recomputed blob identities, and all 173 other baseline blobs matched their previous identities (no deletions).
- Read back the launcher, seven local wrappers and source inventory by the immutable commit; exact byte-for-byte equality with the verified local candidate was confirmed for all nine files.
- CD-A9-V07 publication/readback: PASS. Native Windows parser/fixture and actual package/installation qualification remain explicitly pending. No runtime evidence was created or changed.
