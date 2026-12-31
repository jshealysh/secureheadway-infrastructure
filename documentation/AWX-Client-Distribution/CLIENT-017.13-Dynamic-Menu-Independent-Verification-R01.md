# CLIENT-017.13 — Dynamic selection menu independent verification R01

Date: 2026-12-30. Qualification R12, launcher R09, AWX-002.3 R04.

- Baseline commit: 72039468c1fe44555eeaf66558ed62c81f46320a
- Implementation commit: 0f7c903315fd51ded8d918b5256c1c708b28b282
- Independently retrieved published tree: b6269dc59254a17cc1f0e6cd7bafbb7a179c3a67
- Published main, parent and recursive tree: PASS. All 270 blob identities match the expected baseline plus 12 changed/new files; 11 changed files independently read back byte-for-byte, large index confirmed by its Git blob SHA.
- All 57 manifest entries, 41 active component identities and 28 activity mappings verified; 39 non-replaced components byte-identical. Prior R03 preserved. R09 executable logic matches R08 exactly except selector path/hash and revision markers.
- Source-derived menu matrix: no valid saved candidate maps 1 New, 2 Locate, 3 Cancel, 4 Invalid; one or multiple valid saved candidates map 1 ResumeSaved, 2 New, 3 Locate, 4 Cancel. The one-candidate label uses the validated name; multiple valid paths retain explicit numbered choice. Empty input cancels, invalid input fails, and all original safety logic before discovery and after routing is unchanged. PASS (static/source-derived, not runtime).
- Independent PowerShell grammar: R04 zero diagnostics; launcher R09 same five pre-existing third-party grammar diagnostics as R08. Native Windows syntax and execution of R04 remain pending.
- Actual Git pull --rebase fixture R11 to R12, core.autocrlf=true: all 57 exact manifest file identities preserved; prior selector retained. PASS.
- Customer documentation: both menu variants agree with actual maps, all operational PowerShell blocks unchanged, 304 local link references checked with no newly broken target. PASS.

No Windows installation activity or infrastructure modification performed by the publication environment. Native R03 component syntax was previously supplied by the operator; R04 menu, installation, recovery, smoke and signed distribution qualification still require actual execution. Cancel any existing R03 prompt before updating; do not assume old option numbers are unchanged. Select the intended displayed action, review exact configuration and VM name, and proceed only after actual R04 identity selection PASS.
