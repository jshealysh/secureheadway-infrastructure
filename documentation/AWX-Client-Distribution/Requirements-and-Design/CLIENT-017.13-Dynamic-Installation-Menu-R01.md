# CLIENT-017.13 — Dynamic installation identity menu R01

Approved follow-up to explicit installation identity selection. During native qualification on 2026-12-30, launcher R08 authenticated repository revision 72039468c1fe44555eeaf66558ed62c81f46320a and AWX-002.3 R03; component integrity and native syntax passed. Both saved pointers referred to an unavailable configuration after the operator prepared an empty artifact root. The generic Resume option was misleading because no valid saved configuration was detected. The operator stopped at the selection prompt.

## Remediation

AWX-002.3 R04 displays two menus:

| Number | No valid saved candidate | One or more valid saved candidates |
|---|---|---|
| 1 | Start a new installation | Resume named installation or choose from valid detected configurations |
| 2 | Locate an existing installation manually | Start a new installation |
| 3 | Cancel | Locate another existing installation |
| 4 | Not offered; invalid selection | Cancel |

A manually located configuration must already exist. Empty input cancels in either menu; invalid selection fails without dispatch or pointer switching. Candidate names come from validated saved configurations. Process and User candidates with the same path are deduplicated. Distinct valid paths require a numbered selection, even when the VM name is the same. Selection mode comes from the displayed menu rather than fixed numeric assumptions. The final identity confirmation and all fixed NTFS, path, VM identity, directory, no-overwrite, pointer and process-bound selection controls are retained.

Launcher R09 changes only revision text and the selector path/hash; release R12 and inventory R09 regenerate integrity metadata. All other 39 active component files are byte-identical, and historical R03 remains in source. The customer guide describes both menus and their outcomes; the runbook, final closure and optional SSH guides explain how to locate an existing installation when no saved candidate is available.

Native R04 execution remains pending. No installation or infrastructure changes were executed by the publication environment. Resume from AWX-002.3 after cancelling the older prompt and pulling the trusted checkout.
