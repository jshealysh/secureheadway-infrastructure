# AWX-CD-001A.9 — Local Component Resolution Review

Revision R01 | 2026-12-30 | **Proposal for detailed implementation review; not executable implementation or runtime qualification.**

## 1. Authority and boundary

[CLIENT-017 and CLIENT-017.1–017.9](../../../SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-30--approved-local-installation-component-resolution-client-017) and the revised roadmap are approved. Resolve CD-F01 within the single authoritative implementation before AWX-CD-002 packaging, then resume AWX-CD-001B with the generated AWX-only package. The reviewed source snapshot is [`016486a597fcc9354429e7a4a9fae1e5b24fbf50`](https://github.com/jshealysh/secureheadway-infrastructure/commit/016486a597fcc9354429e7a4a9fae1e5b24fbf50); the [A.8.1 cumulative pin inventory](AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) contains 39 unique active files (38 executable scripts and one unchanged smoke-test playbook). Prior source and runtime evidence remain unchanged. No production/PKI changes, new dependency versions, altered defaults or package delivery authorization follow from this review.

## 2. Exact source impact

Seven active standalone PowerShell invocation scripts retrieve internal project components directly from raw.githubusercontent.com. Proposed new revision names preserve old executable files and keep the unchanged procedure targets.

| Current invocation | Proposed local revision | Unchanged executable | Activity |
|---|---|---|---|
| `AWX-001.1.1.1-R02.ps1` | `AWX-001.1.1.1-R03.ps1` | `AWX-001.1.1-R03.ps1` | Optional hardware event diagnostic |
| `AWX-001.2.1-R08.ps1` | `AWX-001.2.1-R09.ps1` | `AWX-001.2-R09.ps1` | Windows OS prerequisites |
| `AWX-001.3.3-R06.ps1` | `AWX-001.3.3-R07.ps1` | `AWX-001.3.4-R06.ps1` | Hardware health |
| `AWX-001.4.1-R01.ps1` | `AWX-001.4.1-R02.ps1` | `AWX-001.4-R01.ps1` | Virtualization |
| `AWX-001.5.1-R01.ps1` | `AWX-001.5.1-R02.ps1` | `AWX-001.5-R01.ps1` | Hyper-V verification |
| `AWX-001.6.1-R02.ps1` | `AWX-001.6.1-R03.ps1` | `AWX-001.6-R02.ps1` | Hyper-V host discovery |
| `AWX-002.2.2.1-R01.ps1` | `AWX-002.2.2.1-R02.ps1` | `AWX-002.2.2-R01.ps1` | Windows installation capabilities |

The other 31 active scripts (including six Bash guest scripts, two Python components and the final verification controller) have no direct internal source download. Keep their exact approved bytes, including guest script hashes, local-path parameter interfaces and evidence revision guards. Existing upstream K3s and AWX Operator URLs and upstream commits are not internal source references; preserve approved external acquisition and checks.

24 embedded PowerShell blocks in ten active guides require local source resolution (including the optional source inspection block in the Ubuntu preparation guide):

| Guide | Blocks |
|---|---:|
| AWX-Host-Preparation-Guide.md | 6 |
| AWX-Ubuntu-Installation-Preparation-Guide.md | 7 |
| AWX-Ubuntu-VM-Installation-Guide.md | 4 |
| AWX-Database-Storage-Configuration-Guide.md | 1 |
| AWX-Kubernetes-Preparation-Guide.md | 1 |
| AWX-K3s-Installation-Guide.md | 1 |
| AWX-Operator-Installation-Guide.md | 1 |
| AWX-Application-Installation-Guide.md | 1 |
| AWX-Restart-Persistence-Verification-Guide.md | 1 |
| AWX-Final-Verification-and-Closure-Guide.md | 1 |
| Total | 24 |

Additionally reconcile the AWX smoke-job guide (AWX-010 has no separate installer script), recovery runbook (local utility acquisition), runbook/host guide and dependency guidance with the local workflow. Remove runtime dependence on internal engineering links and GitHub access; retain useful third-party reference links and customer instructions. Preserve every existing necessary procedure, optional path, validation and actual administrator authorization; keep historical source, exact pins and previous revisions separately.

## 3. Proposed local resolution contract

- One common Windows PowerShell 5.1 local launcher, proposed name `Invoke-AWXComponent.ps1`, with explicit known activity/component identifiers, not arbitrary script filenames or unvalidated passthrough execution. The installation root is anchored to the launcher's own location and its approved layout, not the current working directory, a hard-coded drive, or a user-profile path. Accept paths with spaces; no source download, Git checkout, internal network fallback, or execution-policy bypass.
- Use the same directory structure and executable contents for a staged internal installation and customer package. Existing child script interfaces continue to receive verified paths (e.g. `-GuestScriptPath`, final `-GuestProbePath` and `-GuestLibraryPath`). Preserve remote-transfer hash checks, VM-scoped SSH trust, exact evidence lineage and all approvals for configuration updates, destructive operations and restarts. Retain optional read-only preparation behavior; no forced additional prompts for ordinary read-only checks.
- A.9 introduces a controlled component inventory and verified local invocation path. Identify the approved source revision, relative path, exact SHA-256 and dependency set; path containment and regular-file checks reject missing, duplicate, ambiguous, traversal, reparse/symlink escapes and wrong components. Hash exact bytes and parse PowerShell before execution, recheck hashes immediately before invocation and do not silently retry or bypass execution policy. Keep installation-root and staging access restricted to trusted administrators. Protect trust metadata and validate actual component identity; do not accept checksums supplied by an untrusted package as independent proof of authenticity.
- AWX-CD-002 creates/authenticates `ReleaseManifest.json` and packages the same files without rewriting them. The package/manifest and launcher must be authenticated independently before running the launcher; an adjacent untrusted checksum is insufficient. A separately authenticated expected manifest/package digest can support internal qualification without requiring existing PKI; production signing/delivery choices need separate approval under REL-008. The runtime must not retrieve these from the internal repo. Keep raw provenance for engineering, not a customer requirement to use internal commit IDs.
- Preserve the seven existing nested wrappers as revisioned local components, using common verification/resolution logic rather than maintaining duplicate internal/customer logic. They retain target, shell, elevation, real Boolean approval, lookback validation, preparation-only semantics, checksum, syntax, execution result and failure propagation. Old wrapper revisions and archived guides are never packaged as current components. Existing child scripts must remain byte-identical. Reconcile exact pin and test metadata in affected guides, but do not change evidence records or guards merely to obtain PASS.
- Preserve supported public upstream acquisition (Microsoft lifecycle, Ubuntu release/trust artifacts, approved Git installer, K3s, Operator manifests, registries and Ubuntu packages). No assumption that installation is completely offline. No internal source network dependency; approved external dependencies may still need internet access.
- Include the original smoke playbook unchanged and verify its bytes before delivery into an AWX-supported project source. A Windows directory alone is not an AWX project. Establish the supported delivery and content identity in AWX-CD-002; do not assume existing AWX/PKI or require internal GitHub access.
- Recovery uses locally supplied authenticated `AWX-Recovery-R01.py`; preserve protected backup/restore authorization and receipt-bound restoration. Do not copy reference secrets, backup data, keys, generated state or evidence into the bundle.

Illustrative customer invocation, subject to detailed design verification: from the extracted package root, run `.\Invoke-AWXComponent.ps1 -Activity 'AWX-001.2'` in elevated Windows PowerShell 5.1. A.9 defines the exact entry and parameter mapping for every current procedure before publication. No manual commit identifiers, URLs or temp-directory preparation required. Existing per-procedure prompts and stop conditions remain authoritative.

## 4. Proposed acceptance criteria

| ID | Verification |
|---|---|
| CD-A9-V01 | Exactly seven new local wrapper revisions; byte-for-byte unchanged child logic and all 31 other existing scripts/playbook verified against the A.8.1 baseline; prior revisions retained. |
| CD-A9-V02 | Verified local entry for all 24 current source acquisition/inspection blocks; local smoke and recovery delivery instructions reconciled; no internal runtime retrieval or fallback anywhere in the active authoritative path. |
| CD-A9-V03 | Component identity, expected SHA-256, PowerShell parser, path confinement and dependency closure checked before invocation; missing/tampered/duplicate/mixed/malformed/wrong-path and escape cases fail closed. |
| CD-A9-V04 | Preserve target shell/elevation, Boolean and interval constraints, preparation-only behavior, PASS/FAIL/BEGIN/END and real failure propagation; mocked safe fixtures demonstrate no infrastructure mutation. |
| CD-A9-V05 | Keep exact approved upstream dependency pins, capacity/default decisions, original guest bytes, trust and evidence lineage; no execution-policy bypass, network fallback, silent remediation or reference infrastructure change. |
| CD-A9-V06 | Validate Markdown relative paths/anchors and current source/entry mappings; no required customer navigation to engineering history/internal repository. |
| CD-A9-V07 | Source checks, native Windows PowerShell 5.1 parser/fixture tests (or explicitly pending if unavailable), immutable publication/readback, exact source inventory and new revision digests. No claim of native runtime qualification based on static checks. |
| CD-A9-V08 | AWX-CD-002 authenticates the package and manifest, validates exact selected bytes, transitive closure, excludes internal records and validates actual extracted documentation/smoke source; demonstrate with internal repo access blocked. |
| CD-A9-V09 | Resume AWX-CD-001B on the exact locally delivered bundle, retain valid current host observations, resolve AWX-001.2 readiness evidence, run relevant changed retrieval checks and isolate new target. Demonstrate actual installation, test job, final closure and recovery; no prior PASS substituted for an unobserved result. |

## 5. Next decision

Recommend approve the detailed A.9 source implementation (new local launcher and revisioned invocations, coordinated document and fixture changes, CD-A9-V01–V07); retain package authentication/build and independent release-delivery tests for AWX-CD-002 and actual install/recovery for AWX-CD-001B. No scripts changed or executed by the review. This is an internal engineering record; it will not be distributed as customer installation documentation.
