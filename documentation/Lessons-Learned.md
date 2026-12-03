# Lessons Learned

Initialized 2026-12-03. Cumulative project register, initial scope AWX installation Appendices A–D. Source: [installation runbook](installation/AWX-Installation-Runbook.md). Future implementation requirements are proposed controls, not claims of implemented Ansible automation. Track implementation and verification separately; retain source failures and uncertainty.

| ID | Source | Problem or observation | Cause / corrective evidence | Future implementation requirement | Validation references | Implementation | Verification |
|---|---|---|---|---|---|---|---|
| A-L01 | A | Preflight before provisioning | Existing resources and address conflicts must not be treated as authorization | Inventory and explicit approval gates | A-R01 | OPEN | Pending |
| A-L02 | A.6 | Documentation publication failure | Earlier publication blocked; exact trigger unknown | Preserve failure, verify actual publication; do not claim success | A-R02 | OPEN | Pending |
| B-L01 | B.7/B.12 | Incorrect ISO filenames and extensions | Initial media lacked required naming/extensions; corrected generation | Verify exact root names, volume ID and extensions | B-R03 | OPEN | Pending |
| B-L02 | B.12–B.13 | Rock Ridge assertion false failure | Expected text omitted signatures; corrected assertion passed | Test tool output variants and retain failed evidence | B-R05 | OPEN | Pending |
| B-L03 | B.8–B.14 | Source and provenance are distinct | Embedded byte comparison passed; schema/provenance not established | Separate source equality, schema, provenance and boot gates; sanitize secrets | B-R01/B-R02/B-R03 | OPEN | Pending |
| C-L01 | C.2/C.11 | BootType expectation mismatch | Hyper-V reports Drive for DVD; device identity is required | Verify actual device identity rather than assumed enum | C-R02 | OPEN | Pending |
| C-L02 | C.3/C.12 | Current state differs from fresh preboot | Operational VM has different boot order and disk attachments | Separate fresh provisioning and operational verification | C-R01/C-R02 | OPEN | Pending |
| D-L01 | D.6–D.8 | Bash variable collision | Global label overwritten; local variable correction passed 15/15 | Use local variables and test assertion helpers | D-R09 | OPEN | Pending |
| D-L02 | D.6–D.8 | Failed assertion not necessarily infrastructure fault | Independent diagnosis identified script defect | Stop, diagnose, rerun full corrected gate; preserve failure | D-R10 | OPEN | Pending |
| D-L03 | D.14.1–D.14.3 | Review-only script unexpectedly invoked | Non-root context likely caused early stop; original context not independently captured | Separate EXECUTE and REVIEW ONLY; explicit authorization | D-R09 | OPEN | Pending |
| D-L04 | D.14.1/D.15 | Silent early failure | Initial gate gave no specific reason | Named PASS/FAIL diagnostics and negative tests | D-R09 | OPEN | Pending |
| D-L05 | D.10–D.14 | Device enumeration and identifiers | Observed device names and historical UUID are not universal | Discover persistent paths, PARTUUID and filesystem UUID; independently correlate | D-R02/D-R03/D-R04 | OPEN | Pending |
| D-L06 | D.12–D.14 | Destructive operation safety | Current populated disk is not a test target | Explicit approval, repeated guards, disposable negative tests | D-R03/D-R04 | OPEN | Pending |
| D-L07 | D.17 | Evidence must reflect reality | Operational PASS differs from reconstructed procedure acceptance | Record actual output, scope and failure history | D-R08/D-R10 | OPEN | Pending |
| D-L08 | D.15 | Partial provisioning failure | Backup retained; no automatic rollback | Stop and investigate; preserve evidence and backup | D-R06 | OPEN | Pending |
| D-L09 | D.14/D.17 | Dependency ordering | All-swap guard conflicts with historical order | Validate prerequisites and approved sequencing | D-R05 | OPEN | Pending |
| D-L10 | D.15–D.16 | Mount success is not persistence proof | Reboot and no manual intervention must be evidenced | Compare external evidence across reboot; enforce service dependency | D-R07/D-R08/D-R11 | OPEN | Pending |

## Maintenance policy
Update at every milestone. Link implementation commits, test evidence and validation IDs; close only after verified implementation. Preserve original incident and corrective evidence. Distinguish observed causes from hypotheses.

### D-L09 update — 2026-12-03

E.7.2 approved design preserves historical sequence; runtime validation D-R05 remains open.

## Appendix E cumulative update — AWX-012C.3.5.8 — 2026-12-03

Seven new lessons; 24 cumulative. All implementation and verification gates remain open. These are proposed automation controls, not implemented automation.

| ID | Source | Problem or observation | Cause / corrective evidence | Future implementation requirement | Validation references | Implementation | Verification |
|---|---|---|---|---|---|---|---|
| E-L01 | E.3–E.5 | Operational state is not clean-rebuild evidence | 21/21 current assertions passed; no controlled rebuild | Separate operational and rebuild gates; capture process exit status | E-R01 | OPEN | Pending |
| E-L02 | E.6 | Swap changes can fail or partially apply | Reconstructed procedure; memory adequacy and workload absence require independent checks | Narrow allowlist, verified backup, external gates and no automatic rollback | E-R02 | OPEN | Pending |
| E-L03 | E.6.1 | Missing explanatory code comments | User identified omission; comment-only correction recorded | Require explanatory comments and review executable equivalence | E-R03 | OPEN | Pending |
| E-L04 | E.7 | Storage and swap sequencing conflict | Approved narrow OS-backed swap exception; D.13 consistency pending | Correlate ancestry, repeat guards, reject unresolved mappings | D-R05 | OPEN | Pending |
| E-L05 | E.8 | Named module file is not effective boot proof | Overrides and boot service evidence outstanding | Validate runtime, metadata, effective configuration and reboot | E-R05/E-R04 | OPEN | Pending |
| E-L06 | E.9 | Sysctl changes may partially apply or affect networking | Reconstructed procedure untested | Verify effective values, overrides and connectivity; preserve failure evidence | E-R06 | OPEN | Pending |
| E-L07 | E.10 | Collector PASS alone is not reboot acceptance | Cross-boot comparison and external evidence pending | Automate comparison; require changed boot ID, unchanged identities and no intervention | E-R04/D-R08 | OPEN | Pending |

## Architecture reconciliation — 2026-12-03

ARCH-L01: Avoid conflating AWX management-platform deployment with Ansible-managed infrastructure. AWX must be independently manually deployable and recoverable; script-based verification is still mandatory. Ansible manages four target VMs, but only the three Kubernetes nodes are routine disposable rebuild targets; PKI persists. Kubernetes controllers own pod lifecycle. Corrected architecture documents establish this boundary. Prior 24 lessons retained; 25 cumulative including this architectural lesson. Independent manual rebuild/recovery validation remains open.

## Appendix F correction lifecycle lessons — 2026-12-03

| ID | Lesson | Corrective evidence | Remaining scope |
|---|---|---|---|
| F-L01 | Running argv is not necessarily the original startup argument list; distinguish configured settings from observed runtime | F-F08 closed, operational R02 V08 12/12 PASS | Historical launch proof and exhaustive precedence not established |
| F-L02 | K3s distribution launcher and extracted runtime need not share inode or digest; verify each identity and relationship independently | F-F09 closed, diagnostic and operational R02 PASS | Trusted release provenance remains open |
| F-L03 | Preserve failed revisions, publish complete replacements, validate both languages, independently rerun full acceptance suite and explicitly supersede | DOC-RUNBOOK-001, F.4.14–17 | Master rebuild index migration and automated framework validation pending |

Prior 25 lessons retained; 28 cumulative including these three. [Runbook evidence](installation/AWX-Installation-Runbook.md). No clean rebuild acceptance implied.
