# AWX-CD-001A.7 — Final Verification Remediation Implementation
R01 | 2026-12-28 | Approved development candidate; native runtime qualification pending

**Approval:** User approved CD-F06.6–06.8, CD-F08.1–08.2 and consolidated AWX-011/012. Baseline `cf4532de7ff37c2e67c98040c5b21753bb10fb24`. CLIENT-014, REL-009, ENV-014–020, prior approved defaults and all prior rejection dispositions retained. No live infrastructure actions or earlier revision changes.

## Source revision and verification
Immutable source [0677968b5457591d0cad742a8431114578645663](https://github.com/jshealysh/secureheadway-infrastructure/commit/0677968b5457591d0cad742a8431114578645663).

| File | SHA-256 |
|---|---|
| [AWX-011-012-R01.ps1](../../../installation/installation-runbook-scripts/AWX-011-012-R01.ps1) | `7EA1DF3D920909B6039BAB777A997DFEA270AB659A53DEBD01189C12930B8204` |
| [AWX-011-Guest-R01.py](../../../installation/installation-runbook-scripts/AWX-011-Guest-R01.py) | `5DDD3B8BD5338D79D3A53DEE1C45181DF7C73D5AB880B0F80B4471759079F842` |
| [AWX-CD-001A.7-Static.Tests.py](../../../installation/installation-runbook-scripts/tests/AWX-CD-001A.7-Static.Tests.py) | `FB0511656F58E8BBCFA82E349E7C26296DC835D39478BC05FA12ACCF4A0CD17A` |
| Existing AWX-009-Guest-R02.sh (unchanged; reused read-only library) | `83F6139A85751D1AE4704ECE73E00CCEA4253F21C652A7A52ECFEA7788E02F3B` |

- CD-F06.6: cumulative producer-specific evidence chain, actual required host/smoke observations and stdout validation, unique private evidence record. Host-only stages recognized. Hashes validate consistency, not authenticity; manual observations remain explicitly operator-observed.
- CD-F06.7: bounded read-only checks leveraging exact AWX-009 guest R02 definitions, without execution of the main009 entrypoint. Existing script bytes retained; native guest probe independently hashes the original, excludes the original stage entrypoint, uses proven verification functions and emits attempt-specific evidence. Checks original restart persistence proof from historical records, stable live database identity rather than replaying snapshot equality after smoke/other legitimate activity. No reboot, new job or remediation.
- CD-F06.8: exact Process/User pointer values displayed; only these validated scopes may be removed after matching AWX-011 evidence and explicit confirmation, verified separately, partial state recorded. Decline and already-absent supported. No Machine scope/VM/credential/config/artifact changes or unrelated variables.
- CD-F08.1/08.2: guide linked in runbook, smoke, Ubuntu preparation, recovery and current-state. AWX-004 R04 and AWX-005 R03 stale diagnostics clarified in runbook (actual R11/R09/R08 gates unchanged). AWX-008 opening status already corrected. No customer internal signoff. Preserve historical and candidate distinctions.

**Validation completed:** Python compile; nine offline tests (exact guest library definitions and entrypoint exclusion; wrong library rejection; pin byte integrity; actual read-only fingerprint fixture permitting active jobs and rejecting write/idle violations; no restart source contract; scoped confirmed cleanup source contract; host-only evidence exceptions and guards; recovery source contract; strict SSH trust source contract). Exact source bytes independently read back at immutable commit. Tests touching host source are static assertions, not Windows execution. Native Windows PowerShell 5.1 parser/behavior, Hyper-V, strict native SSH/sudo, actual AWX API/UI/stdout and job runtime identity, backup and restored staging behavior and pointer cleanup/reestablishment must be observed on isolated authorized target in AWX-CD-001B. No actual recovery or customer bundle qualified. No live install/reboot/cleanup has run.

**Design decisions:** one PowerShell component with Verify/Close, one read-only guest probe reusing immutable AWX-009 verification definitions, no extra software version or customer-specific installer. Operator observed evidence has an explicit local JSON shape rather than simulated/API-derived PASS. Close repeats read-only guest/host checks to avoid acting on stale health. Customer can defer default initial backup but cannot claim verified protected copy/RPO from deferment; recovery mode requires exact receipt and actual private evidence. Restore staging retained for receipt checks; safe retirement remains mandatory before distribution.

[Final verification and closure guide R01](../../../installation/AWX-Final-Verification-and-Closure-Guide.md). Proceed to AWX-CD-001A.8 cumulative reconciliation, then separately authorize AWX-CD-001B clean installation and native recovery qualification, then AWX-CD-002 independent distribution/release-only resolution. PKI sequencing unchanged.
