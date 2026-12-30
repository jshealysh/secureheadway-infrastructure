# CLIENT-017.12 — Independent publication verification R01

Date: 2026-12-30. Implementation commit: `4a475b8966c9762fc361a924815d5bf914537fc2`; predecessor: `9b163c4a6f7c946df81d73eee170fd4bf4d06564`. Qualification R09.

| Verification | Result |
|---|---|
| Fresh main/ref, commit parent, recursive tree | PASS — all 255 published blob identities match expected tree, exactly 12 intended changes |
| Exact immutable-commit retrieved bytes | PASS — 11 changed files (launcher, readiness, manifest, inventory, Git attributes, customer documentation and engineering notes) byte-for-byte matched; current-state index matched by Git blob identity |
| Manifest closure | PASS — all 56 declared SHA-256 values and lengths checked |
| Active component closure | PASS — 40 active components, 38 unchanged byte-for-byte; launcher R06, Git readiness R03 updated. Prior readiness R02 bytes preserved in repository, removed only from active manifest. |
| Activity mappings | PASS — 26 activities retained; readiness R03 included in three dependent activity closures, launcher routing checked |
| Existing security gates | PASS — unchanged R02 static/runtime version, bundled file, fixed-drive/reparse, bounded capability and SHA512 crypt/path conversion controls compared with R03; installer authentication/install blocks preserved except updated status-message revision wording; Ubuntu trust/ISO pins, VM evidence and other components unchanged |
| Automatic discovery / continuity source review | PASS — bounded candidate discovery, numbered choice, cancellation, source authentication before installation resolution, READY-only Git record, OpenSSH bounded version and stable executable identity record, missing/changed selection stop, source rehash, process PATH restoration; source review only, not native fixture execution |
| Independent PowerShell grammar comparison | PASS — R03 no grammar errors; R06 no new grammar diagnostics relative to R05 (five pre-existing third-party grammar diagnostics unchanged). Not native Windows PowerShell parsing. |
| Customer instructions | PASS — four Git-dependent ordinary commands no manual executable path/session variable; 339 local link references checked, no newly broken targets |
| Real Git checkout update | PASS — isolated R08 to R09 git pull --rebase with core.autocrlf=true; all 56 declared file bytes matched; launcher, readiness and manifest matched HEAD blobs |
| Native execution / clean qualification | PENDING — Windows PowerShell 5.1, native discovery and selection fixtures, missing tools, changed binaries, full installation, smoke/recovery and signed customer package |

Preferences are local per-account and store only tool paths and identity digests, not provenance proof or credentials. No permanent PATH changes; no automatic third-party acquisition nor protected VM changes. No independent installed-binary security audit is claimed. Discovery is bounded; arbitrary unregistered software can still require administrator investigation.

Continue from the trusted repository with `git pull --rebase`, AWX-002.2.2 and AWX-002.2.3.2, and retain actual output privately.
