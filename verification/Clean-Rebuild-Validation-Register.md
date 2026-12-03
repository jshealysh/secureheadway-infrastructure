# Clean-Rebuild Validation Register

Initialized 2026-12-03. Scope: AWX installation Appendices A–D; cumulative project register. Source: [installation runbook](../documentation/installation/AWX-Installation-Runbook.md). IDs are stable. OPEN means not yet satisfied; historical operational PASS is not rebuild PASS. Close only with dated actual evidence, acceptance result and reviewer approval; retain failed attempts. Historical recovery items may be explicitly dispositioned rather than invented. Dependencies are proposed execution gates, not evidence of completion.

| ID | Source | Requirement | Acceptance criteria | Dependencies | Status | Evidence |
|---|---|---|---|---|---|---|
| A-R01 | A | Preflight runtime validation | Execute reconstructed preflight on authorized clean host; verify capacity, reservations, MAC uniqueness and switch; negative collision tests | Host baseline | OPEN | Pending |
| A-R02 | A | Cross-document consistency | Reconcile architecture, configuration and installation baseline; record discrepancies | C.3.11 | OPEN | Pending |
| B-R01 | B.14 | Autoinstall schema | Validate sanitized-equivalent actual local source against applicable installer schema without publishing secrets | Installer version | OPEN | Pending |
| B-R02 | B.14 | Installer provenance | Establish trusted checksum/provenance for custom installer and verify local media | Trusted reference | OPEN | Pending |
| B-R03 | B.14 | Fresh seed boot | Boot authorized disposable VM with validated seed; verify unattended installation | B-R01/B-R02, C-R01/C-R02 | OPEN | Pending |
| B-R04 | B.13–B.14 | Historical generation invocation | Recover exact invocation if available or explicitly accept tested replacement as disposition | Historical records | OPEN | Pending |
| B-R05 | B.12–B.14 | Superseded ISO assertions | Mark B.4/B.9.2/B.11.1 superseded by B.12.1; preserve failures | C.3.11 | OPEN | Pending |
| C-R01 | C.3/C.12 | VM provisioning | Execute reconstructed provisioning on authorized clean host; verify VM settings and attachments | A-R01 | OPEN | Pending |
| C-R02 | C.11–C.12 | Preboot gate | 12/12 checks plus host guard; verify DVD device identity; negative cases | C-R01 | OPEN | Pending |
| C-R03 | C.12 | Fresh unattended installation | Verify guest identity, network, SSH, OS and storage after authorized boot | B-R03 | OPEN | Pending |
| C-R04 | C.12 | Historical provisioning commands | Recover exact commands if available or explicitly disposition reconstructed replacement | Historical records | OPEN | Pending |
| D-R01 | D.9 | Hyper-V disk provisioning | Create and independently verify authorized 40 GiB data VHDX attachment | C-R03 | OPEN | Pending |
| D-R02 | D.10–D.13 | Host/guest correlation | Match new attachment, HCTL, persistent path and empty disk; exclude root | D-R01 | OPEN | Pending |
| D-R03 | D.13 | GPT positive/negative tests | Correct partition created only on authorized empty disk; unsafe cases rejected; capture PARTUUID | D-R02 | OPEN | Pending |
| D-R04 | D.14 | ext4 positive/negative tests | Verify accepted PARTUUID, label and discovered UUID; reject populated/wrong disks; validate utilities | D-R03/D-R05 | OPEN | Pending |
| D-R05 | D.14/D.17 | Swap sequencing | Resolve all-active-swap rejection versus later historical swap disable; approve and test ordering | C.3.5 | OPEN | Pending |
| D-R06 | D.15 | Persistent mount and backup | Verify candidate, backup, metadata, aliases, UUID uniqueness, mount and failure handling | D-R04 | OPEN | Pending |
| D-R07 | D.16 | Unattended reboot mount | Both collectors PASS, changed boot ID, identical identifiers/fstab, no manual intervention | D-R06 | OPEN | Pending |
| D-R08 | D.16 | Automated evidence comparison | Persist external pre/post evidence and automatically compare required fields | D-R07 | OPEN | Pending |
| D-R09 | D.14.1/D.17 | Explicit safety diagnostics | Named failures and nonzero exit for early gates; test negative paths | D-R03/D-R04/D-R06 | OPEN | Pending |
| D-R10 | D.17 | Superseded storage scripts | Mark D.5 superseded by D.7.1; reconcile historical pending statements | C.3.11 | OPEN | Pending |
| D-R11 | D.15/D.17 | K3s mount dependency | Verify RequiresMountsFor and missing-storage startup block on disposable system | C.3.6 | OPEN | Pending |

## Maintenance policy
At every milestone, add new requirements, update existing IDs without deleting history, link evidence and verify publication. Block dependent rebuild tasks on failed gates. Documentation acceptance does not close runtime items. Reconcile at C.3.11 and final milestone acceptance.

### D-R05 update — 2026-12-03

Approved design E.7.2; D-R05-T01–T10 pending; review D.13 consistency before rebuild.
