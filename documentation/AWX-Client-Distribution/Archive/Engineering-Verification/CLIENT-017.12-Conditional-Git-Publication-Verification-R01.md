# CLIENT-017.12 — Conditional Git acquisition/setup independent publication verification R01

Date: 2026-12-30. Published implementation commit: `3158f702253b8e21d6704bc85f3179a00c127226`; predecessor: `1a29a8d85e52726ffce70856d44185b81f4d368e`. Qualification R10.

| Verification | Result |
|---|---|
| Fresh main/ref, commit parent, recursive tree | PASS — all 260 published blob identities matched expected tree; exactly 11 intended changes |
| Independent immutable-commit exact bytes | PASS — ten changed files retrieved and matched byte-for-byte, including launcher, shared installer, manifest, inventory, Git attributes and guides/engineering notes; current-state index matched by Git blob identity |
| Manifest closure | PASS — all 57 declared file sizes and SHA-256 values verified |
| Active component closure | PASS — 41 active files, 39 prior active non-launcher files byte-identical; launcher R07 and new installer R01 |
| Activity mapping | PASS — all 26 existing mappings unchanged; two new activities mapped to shared installer R01 and readiness R03; 28 total |
| Security control preservation | PASS — approved URI, filename/version, SHA-256, valid Authenticode, signer, timestamp, fixed-drive/ordinary-path checks, interactive setup and exit gate retained; source auth and previous component checks unchanged |
| Conditional source-flow audit | PASS — READY skip before installer dispatch; absent/upgrade-only gate, repeated authenticated readiness, separate acquisition/setup authorization, protected ACL creation and checks, unique attempt and lock, receipt only after authentication, no execution in acquisition branch, exact-file reauthentication before setup, readiness after setup required; static source order/controls only |
| Independent third-party PowerShell grammar | PASS — new installer no diagnostics; launcher no new grammar diagnostics (five pre-existing R06 grammar diagnostics unchanged). Native Windows parser not executed. |
| Documentation | PASS — ordinary acquisition and installation launcher commands replace two inline blocks; remaining embedded operational commands identical; preparation guide 285 to 209 lines; 304 local links checked, no newly broken targets |
| Real Git update fixture | PASS — isolated Git R09-to-R10 pull --rebase with core.autocrlf=true; all 57 files matched manifest and launcher, manifest and installer matched exact HEAD blobs |
| Native Windows execution and actual upstream installer | PENDING — native ACL/readiness/authorization/locking/download/signature/setup behavior not executed; new-host signed-package and full isolated AWX installation, smoke/recovery remain pending |

The dedicated cache under Windows Program Files uses an administrator/SYSTEM-only protected ACL and per-account receipts; it retains artifacts for review and does not persist installation authorization. No actual installer was downloaded or executed, no host or VM changes were performed, and no customer release archive was generated. No claim of native runtime qualification or current upstream installer availability/signature.

Continue using the trusted repository, `git pull --rebase`, normal AWX-002.2.2 and AWX-002.2.3.2. Skip the new conditional activities if READY. Otherwise use the new AWX-002.2.3.4-5 and AWX-002.2.4 launcher commands, followed by fresh-console Git readiness.
