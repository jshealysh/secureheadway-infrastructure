# Secure Headway Infrastructure — AWX-CD-001A.2
## Configuration and Capacity Remediation Implementation Record

Revision R01 | 2026-12-27 | Corrected development baseline; native syntax and runtime qualification pending.

### 1. Authority and scope

The operator rejected CD-F02.2 (change database planning/default capacity to 100 GiB) and CD-F03.3 (enforce 100 GiB at configuration/provisioning/storage creation), then approved the remaining proposed corrections. Implemented only those corrections and compatible evidence revision/pin updates. The historical approved planning baseline remains available. No host/guest installation, VM reset, restart, resize, network mutation, credentials or live AWX/PKI operations were performed. Prior reference evidence remains unchanged. No client-release packaging or PKI sequencing change.

Reviewed baseline: [main before this change](https://github.com/jshealysh/secureheadway-infrastructure/tree/62ef54b0ef8d6b52b84046eea18192e274182fbe). The scripts are intended for the **corrected fresh-install path**, not to migrate or overwrite accepted historical evidence. Use the [archived runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Installation-Runbook.md) and original mutually compatible source pins for historical/partial installations. Do not mix chains.

### 2. Implemented changes

| Finding | Change | Source status |
|---|---|---|
| CD-F02.1 | AWX-001.6 R02 inventories existing names without failing on the hardcoded reference VM name. Actual selected name checks in AWX-002.3, AWX-002.6–12 and AWX-003 remain. | Implemented; runtime pending |
| CD-F02.3 | Separate necessary host floors (4 logical processors and 8+1 GiB current available memory) from recommended planning values, preserve external-switch and resource checks. Warn rather than block solely for unavailable recommended allocations. | Implemented; runtime pending |
| CD-F03.1 | 4 vCPU minimum in configuration and pre-provisioning; actual guest online CPU check in AWX-003V. | Implemented; runtime pending |
| CD-F03.2 | 8 GiB configured necessary input floor, 12 GiB recommended, minimum 1 GiB additional reserve (8 recommended), actual guest MemTotal >= 8,388,608 KiB. 8 configured is not guaranteed to meet that observation. | Implemented; runtime pending |
| CD-F03.4 | Retain configured OS capacity range 25–65536 GiB (80 recommended); verify available root space >= 16,106,127,360 bytes at AWX-003V (15 GiB); later runtime gates retained. | Implemented; runtime pending |
| CD-F03.5 | Invalid or infeasible saved/recommended numeric suggestions no longer become offered defaults; explain and request valid input, or allow cancellation. No silent clamping. | Implemented; runtime pending |
| CD-F02.2 | Existing DB default 40 GiB and 120 GiB aggregate planning example remain unchanged. | Rejected/excluded |
| CD-F03.3 | Existing DB configured range 10–65536 GiB, AWX-004 storage checks, AWX-006 100 GiB gate and fixed 80 GiB PV preserved. A smaller configured database disk can stop at AWX-006. | Rejected/excluded; known limitation |

The approved remaining references are CD-F02.1, CD-F02.3, CD-F03.1, CD-F03.2, CD-F03.4 and CD-F03.5 as listed in the prior response (six labels; the earlier approval summary miscounted these as five). CD-F02.2 and CD-F03.3 are excluded; no database-capacity policy changes. Capacity values remain customer-selected within applicable constraints. No auto-resize or changes to installed reference systems.

### 3. Coordinated revision set and integrity

AWX-002.6–12 R10 → AWX-003 R08 → AWX-003V R07 → AWX-004 R03 → AWX-005 R02 → AWX-006 R03 → AWX-007 R03 → AWX-008 R04 → AWX-009 R02. AWX-001.6.1 R02 pins discovery R02; customer caller AWX-001.6.2 R02 pins the wrapper. AWX-003C R02, AWX-003-Reset R03, and all six existing guest scripts are unchanged. Downstream controller revisions are evidence compatibility only. All prior identity/hash/token checks remain. AWX-003V R07 refuses old lineage before writing its verification report. AWX-006/007 same-revision pending Step 5 verification-only paths retain their original predicates apart from the explicit new revision; historical partial recovery remains in historical scripts. R04 AWX-008 refuses pending mutations (prior R02-specific HTTPS recovery stays in R03). No automatic migration or broadened recovery. K3s artifact-manifest R01 remains unchanged.

| File | Immutable commit | SHA-256 |
|---|---|---|
| `AWX-001.6-R02.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `67C504392C3295461B36BF0BBA1A779D8D9F31409FC5BBE6C77EAFA748A97CE5` |
| `AWX-002.6-12-R10.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `9842797D4CAD7C67F7ED4875A8A44EAE2E2A08F5A81817F07474A10BEF5A2744` |
| `AWX-003-R08.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `FF72A208ECEFB8EF4D12107A5083FAB5B2751BD79F98243AE99FFC708C6C6441` |
| `AWX-003V-R07.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `6095EF170ED45FD469AA2BA95C4B722CC1259A7DE756CD5BA43791454427F8FE` |
| `AWX-004-R03.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `D3D14ADCAA92B89F4FC08673A50E60B221E505FF607674EDCE49AC5142344A83` |
| `AWX-005-R02.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `FDD14B4E9952597564ED7104AC9AAF098335445A1CEF506FB45EA8008AE4D008` |
| `AWX-006-R03.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `8A5B9C01F92A217A24AEB8ED8534431F833486707725DEE6F1E277868333496C` |
| `AWX-007-R03.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `8C4CF06FFEDDADB8945DB59EABABCD0CD79B4A1C4BD5FDA09D08FBC4095B5C8F` |
| `AWX-008-R04.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `9754EC9AD6F91C3F3885128ECAC09E3DD9F5CAC3310A34450489675F6F5D244B` |
| `AWX-009-R02.ps1` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `2A561ABFBCC7805161D5575EC72E649258D638F34BA5658AF1978BF906269F97` |
| `AWX-CD-001A.2-Static.Tests.py` | `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1` | `21E95FDC5F77E86EA3F51E6BF53B2FE5DB25815F9538956769E631048CF30A0E` |
| `AWX-001.6.1-R02.ps1` | `fa00cad1b36379960307da782c86a34438e5adab` | `EC3F1E8B7F505C69F92B8E40ECC0AB0A87D4E4E2EC50C37CF9CAA653517DD437` |

The new script and test bytes were retrieved independently by immutable commit and compared exactly with the locally created content, including Git blob SHA. The wrapper is pinned to the script commit, and the host caller is pinned to the wrapper commit. Revised launchers retain Windows PowerShell syntax parsing and SHA-256 verification gates before execution. Existing guest SHA-256 pins remain unchanged.

### 4. Verification and limitations

| Check | Result |
|---|---|
| Source-contract fixtures (5 tests) | PASS: discovery, configuration, pre-provisioning, guest capacity contract, explicit stage lineage and unchanged DB gates/guest digest literals |
| Bash parsing of embedded new guest probe | PASS via `bash -n` |
| Immutable script/test/wrapper readback and exact Git blob identities | PASS |
| Native Windows PowerShell 5.1 parser validation | PENDING — unavailable in development environment; launcher performs parser checks locally before running |
| Actual prompt, resource boundaries, installed guest observations and end-to-end clean installation | PENDING — AWX-CD-001B or separately approved isolated tests |
| Historical reference installations | Existing accepted evidence preserved; no new reference execution |
| Independent client install/release qualification | PENDING, outside this activity |

Offline fixture source: [AWX-CD-001A.2-Static.Tests.py](../../../installation/installation-runbook-scripts/tests/AWX-CD-001A.2-Static.Tests.py). Run in a repository checkout with Python 3 and Bash. These are source-contract tests, **not** runtime PowerShell tests. No script is claimed runtime-qualified by these tests.

### 5. Continuation

The active development runbook and guide launchers are reconciled to the new compatible revision set. Prior executable versions and accepted evidence remain available. Only proceed with a fresh isolated installation when separately authorized; do not operate on reference AWX/PKI VMs. The next remediation activity is **AWX-CD-001A.3 — New Host Preparation Remediation**, covering the existing Hyper-V/external-switch and Git installation/upgrade paths. Keep CD-F02.2/CD-F03.3 excluded unless explicitly revisited. AWX-CD-001B is the later clean-install validation; AWX-CD-002 independent distribution resolver and release qualification remain deferred.
