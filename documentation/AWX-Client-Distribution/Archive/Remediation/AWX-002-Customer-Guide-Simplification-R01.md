# AWX-002 customer guide simplification — R01

## Scope and governing decisions

CLIENT-016 and user authorization: simplify the customer procedure throughout the Ubuntu installation preparation guide. No executable changes. The previous complete guide (including PRE, WIN, GIT, ENV traceability, detailed architecture, immutable references, prior qualifications and illustrative checks) is preserved verbatim in [R07 engineering archive](AWX-Ubuntu-Installation-Preparation-Guide-Engineering-Archive-R07.md), outside the customer manifest. All 11 operational PowerShell blocks are retained verbatim; the three illustrative shell, host-name and Boolean examples are archived, not routine installation actions. The normal launcher auto-discovers identity and authenticates sources; physical-host confirmation remains necessary. Engineering inspection and preparation-only modes remain available unchanged, but are not ordinary installation steps.

AWX-002.1 and .2 explain only the required media/tools, normal read-only verification, and conditional authenticated Git acquisition/installation; reuse READY without duplication. AWX-002.3 retains scope persistence verification and path/confirmation rules. AWX-002.4 and .5 retain trust/signature/checksum, capacity, authorization, evidence, locking, failure and reuse controls. AWX-002.6–12 retains capacity floors versus recommended values, input/security constraints, explicit confirmation and readiness. All installed-file provenance assumptions, actual installer qualification limitations and legacy decision/verification records remain preserved in the engineering archive. No dependency pins, scripts, control behavior or activity mappings have changed.

## Qualification boundary

Native AWX-002.2.2 execution has not been demonstrated on the current local source. Earlier R06 inspection was no-execution evidence. New-host/upgrade Windows installer path, full isolated AWX installation, smoke, recovery, negative-path and signed-package qualification remain pending. No reference/PKI VM changes or customer release archive authorized or performed.
