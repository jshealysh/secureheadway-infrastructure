# AWX documentation migration register

Status: initial section-level classification, pending detailed script review and user acceptance. Source: [immutable historical copy](https://github.com/jshealysh/secureheadway-infrastructure/blob/ef4d2008490c8365cd75f50df3abefa9e02502fd/documentation/history/AWX-Implementation-History.md), blob dcf6e1685c42380cbd1ebf1bd8dd46f6b585b1b0. All original text remains in history. Classification is a heading-based triage, not approval or semantic verification. Code fence counts include examples and outputs, not just executable scripts. No candidate is authorized for execution. Review each block and dependencies before promotion; existing VM checks require adaptation to ubuntu-awx-02. Preserve exact original bytes, add correction rationale to new revisions, and independently verify before acceptance.

| Original lines | Section | Fenced blocks | Initial destination |
|---|---|---:|---|
| 1–6 | Secure Headway — AWX Installation Runbook | 0 | Context / review |
| 7–28 | 0. Master rebuild execution index — DOC-RUNBOOK-001 | 0 | Procedure review candidate |
| 29–36 | 0.1 Procedure status and revision rules | 0 | History / decision evidence |
| 37–49 | 0.2 Active correction register — not a rebuild sequence | 0 | History / decision evidence |
| 50–54 | 0.3 Mandatory correction lifecycle | 0 | Context / review |
| 55–67 | 1. Purpose and prerequisites | 0 | Context / review |
| 68–86 | 2. AWX-001 — Planning | 0 | Context / review |
| 87–100 | 3. AWX-002 — Installation media | 0 | Context / review |
| 101–110 | 4. AWX-003 — Hyper-V and Ubuntu installation | 0 | Context / review |
| 111–122 | 5. AWX-004 — PostgreSQL filesystem | 0 | Context / review |
| 123–130 | 6. AWX-005 — K3s prerequisites | 0 | Context / review |
| 131–152 | 7. AWX-006 — K3s and storage | 0 | Context / review |
| 153–160 | 8. AWX-007 — AWX Operator | 0 | Context / review |
| 161–172 | 9. AWX-008 — AWX application and administrative access | 0 | Context / review |
| 173–182 | 10. AWX-009 — Persistence and controlled restart | 0 | Context / review |
| 183–204 | 11. AWX-010 — Controller configuration | 0 | Procedure review candidate |
| 205–224 | 12. Acceptance and continuation | 0 | History / decision evidence |
| 225–226 | Appendix A — AWX-001 infrastructure planning and preflight (AWX-012C.3.1) | 0 | Context / review |
| 227–245 | A.1 Scope and prerequisites | 0 | Context / review |
| 246–259 | A.2 Historical evidence | 0 | History / decision evidence |
| 260–312 | A.3 Reconstructed read-only preflight | 1 | Context / review |
| 313–321 | A.4 Independent acceptance gates | 0 | History / decision evidence |
| 322–327 | A.5 Documentation status | 0 | History / decision evidence |
| 328–332 | A.6 Publication issue register | 0 | History / decision evidence |
| 333–334 | Appendix B — Ubuntu autoinstall and NoCloud (AWX-012C.3.2) | 0 | Context / review |
| 335–349 | B.1 Scope and media inventory | 0 | Research candidate |
| 350–362 | B.2 Historical configuration and source limitations | 1 | History / decision evidence |
| 363–381 | B.3 Historical evidence and corrections | 0 | History / decision evidence |
| 382–424 | B.4 Reconstructed read-only media verification | 1 | Procedure review candidate |
| 425–436 | B.5 Rebuild procedure and independent gates | 0 | Procedure review candidate |
| 437–441 | B.6 Status and continuation | 0 | History / decision evidence |
| 442–445 | B.7 Detailed seed ISO creation explanation | 0 | Context / review |
| 446–462 | B.7.1 Directory structure | 1 | Context / review |
| 463–481 | B.7.2 Source file responsibilities | 0 | Context / review |
| 482–508 | B.7.3 Media generation workflow | 2 | Procedure review candidate |
| 509–522 | B.7.4 Initial failure and successful correction | 0 | History / decision evidence |
| 523–532 | B.7.5 Hyper-V installation media attachment | 0 | Context / review |
| 533–537 | B.7.6 Remaining source recovery before acceptance | 0 | History / decision evidence |
| 538–541 | B.8 Original NoCloud source recovery — 2026-12-02 | 0 | Context / review |
| 542–548 | B.8.1 meta-data | 1 | Context / review |
| 549–601 | B.8.2 user-data (sanitized) | 1 | Context / review |
| 602–607 | B.8.3 Source review and security | 0 | Context / review |
| 608–612 | B.8.4 Updated gap status | 0 | History / decision evidence |
| 613–618 | B.9 Seed ISO generation and independent comparison (AWX-012C.3.2.1) | 0 | Procedure review candidate |
| 619–663 | B.9.1 Generation | 1 | Procedure review candidate |
| 664–705 | B.9.2 Independent verification | 1 | Procedure review candidate |
| 706–712 | B.9.3 Acceptance and limitations | 0 | History / decision evidence |
| 713–736 | B.10 Generation execution evidence — AWX-012C.3.2.1 | 1 | History / decision evidence |
| 737–749 | B.11 Independent verification failure and diagnostic — 2026-12-02 | 1 | History / decision evidence |
| 750–802 | B.11.1 Read-only diagnostic (AWX-012C.3.2.1A) | 1 | Research candidate |
| 803–808 | B.12 Diagnostic outcome and corrected verification — 2026-12-02 | 0 | History / decision evidence |
| 809–862 | B.12.1 Corrected independent verification (AWX-012C.3.2.1B) | 1 | Procedure review candidate |
| 863–892 | B.13 Corrected independent verification execution evidence — 2026-12-02 | 1 | History / decision evidence |
| 893–897 | B.14 User acceptance — 2026-12-02 | 0 | History / decision evidence |
| 898–899 | Appendix C — Hyper-V provisioning and Ubuntu installation (AWX-012C.3.3) | 0 | Context / review |
| 900–903 | C.1 Scope and historical baseline | 0 | History / decision evidence |
| 904–916 | C.2 Historical evidence | 0 | History / decision evidence |
| 917–976 | C.3 Reconstructed provisioning procedure — future clean rebuild only | 1 | Procedure review candidate |
| 977–980 | C.4 Independent preboot acceptance — future rebuild | 0 | History / decision evidence |
| 981–1017 | C.5 Current-state read-only inventory — AWX-012C.3.3.1 | 1 | Research candidate |
| 1018–1041 | C.6 Current Hyper-V inventory evidence — 2026-12-02 | 0 | History / decision evidence |
| 1042–1106 | C.7 Current operational hardware verification — AWX-012C.3.3.2 | 1 | Procedure review candidate |
| 1107–1137 | C.8 Operational hardware verification evidence — 2026-12-02 | 1 | History / decision evidence |
| 1138–1191 | C.9 Current Ubuntu guest verification — AWX-012C.3.3.3 | 1 | Procedure review candidate |
| 1192–1235 | C.10 Ubuntu guest verification evidence — 2026-12-02 | 2 | History / decision evidence |
| 1236–1299 | C.11 Independent preboot verification — future authorized clean rebuild | 1 | Procedure review candidate |
| 1300–1303 | C.12 User acceptance — 2026-12-02 | 0 | History / decision evidence |
| 1304–1305 | Appendix D — PostgreSQL disk configuration (AWX-012C.3.4) | 0 | Procedure review candidate |
| 1306–1322 | D.1 Scope and historical evidence | 0 | History / decision evidence |
| 1323–1328 | D.2 Historical commands and rebuild constraints | 0 | History / decision evidence |
| 1329–1360 | D.3 Current storage inventory — AWX-012C.3.4.1 | 1 | Research candidate |
| 1361–1402 | D.4 Current storage inventory evidence — 2026-12-02 | 1 | History / decision evidence |
| 1403–1468 | D.5 Independent operational storage verification — AWX-012C.3.4.2 | 1 | Procedure review candidate |
| 1469–1495 | D.6 Failed operational storage verification — 2026-12-02 | 1 | Procedure review candidate |
| 1496–1529 | D.6.1 Read-only label and variable-scope diagnostic — AWX-012C.3.4.2A | 1 | Research candidate |
| 1530–1546 | D.7 Diagnostic evidence and corrected verification — 2026-12-02 | 1 | History / decision evidence |
| 1547–1612 | D.7.1 Corrected operational verification — AWX-012C.3.4.2B | 1 | Procedure review candidate |
| 1613–1639 | D.8 Corrected verification evidence — 2026-12-02 | 1 | History / decision evidence |
| 1640–1681 | D.9 Future rebuild — host-side data disk creation and attachment | 1 | Procedure review candidate |
| 1682–1685 | D.9.1 User acceptance — 2026-12-02 | 0 | History / decision evidence |
| 1686–1715 | D.10 Future rebuild — independent disk identification | 1 | Procedure review candidate |
| 1716–1754 | D.11 Topology inventory evidence — 2026-12-02 | 1 | History / decision evidence |
| 1755–1768 | D.12 Future rebuild partitioning procedure — review only | 0 | Procedure review candidate |
| 1769–1772 | D.12.1 User approval — 2026-12-02 | 0 | History / decision evidence |
| 1773–1856 | D.13 Guarded GPT partitioning — AWX-012C.3.4.4B | 1 | Procedure review candidate |
| 1857–1860 | D.13.1 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 1861–1945 | D.14 Guarded ext4 creation — AWX-012C.3.4.5 | 1 | Procedure review candidate |
| 1946–1956 | D.14.1 Unexpected execution — 2026-12-03 | 1 | Context / review |
| 1957–1980 | D.14.2 Read-only diagnostic — AWX-012C.3.4.5A | 1 | Research candidate |
| 1981–1999 | D.14.3 Read-only diagnostic evidence — 2026-12-03 | 1 | History / decision evidence |
| 2000–2003 | D.14.4 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2004–2094 | D.15 Persistent mount configuration — AWX-012C.3.4.6 | 1 | Procedure review candidate |
| 2095–2098 | D.15.1 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2099–2154 | D.16 Reboot persistence verification — AWX-012C.3.4.7 | 1 | Procedure review candidate |
| 2155–2158 | D.16.1 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2159–2180 | D.17 Consolidated storage review — AWX-012C.3.4.8 | 0 | Context / review |
| 2181–2184 | D.18 Central cumulative registers — 2026-12-03 | 0 | History / decision evidence |
| 2185–2188 | D.19 Final Appendix D acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2189–2190 | Appendix E — Ubuntu and K3s prerequisites | 0 | Context / review |
| 2191–2194 | E.1 Approved plan and historical evidence — 2026-12-03 | 0 | History / decision evidence |
| 2195–2262 | E.2 Current prerequisite inventory — AWX-012C.3.5.1 | 1 | Research candidate |
| 2263–2322 | E.3 Current prerequisite inventory evidence — 2026-12-03 | 1 | History / decision evidence |
| 2323–2381 | E.4 Independent operational prerequisite verification — AWX-012C.3.5.2 | 1 | Procedure review candidate |
| 2382–2414 | E.5 Independent prerequisite verification evidence — 2026-12-03 | 1 | History / decision evidence |
| 2415–2502 | E.6 Guarded swap configuration — AWX-012C.3.5.3 | 1 | Procedure review candidate |
| 2503–2506 | E.6.1 Code documentation correction — 2026-12-03 | 0 | Context / review |
| 2507–2510 | E.6.2 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2511–2527 | E.7 Swap sequencing decision proposal — AWX-012C.3.5.4 | 0 | Context / review |
| 2528–2531 | E.7.1 Approved sequencing decision — 2026-12-03 | 0 | Context / review |
| 2532–2682 | E.7.2 Superseding guarded ext4 procedure — AWX-012C.3.5.4 | 1 | Procedure review candidate |
| 2683–2686 | E.7.3 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2687–2761 | E.8 Persistent kernel module configuration — AWX-012C.3.5.5 | 1 | Procedure review candidate |
| 2762–2765 | E.8.1 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2766–2842 | E.9 Persistent sysctl configuration — AWX-012C.3.5.6 | 1 | Procedure review candidate |
| 2843–2846 | E.9.1 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2847–2918 | E.10 Reboot persistence verification — AWX-012C.3.5.7 | 1 | Procedure review candidate |
| 2919–2922 | E.10.1 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2923–2926 | E.11 Cumulative register updates — AWX-012C.3.5.8 | 0 | History / decision evidence |
| 2927–2930 | E.11.1 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2931–2934 | E.12 Final Appendix E review — AWX-012C.3.5.9 — 2026-12-03 | 0 | Context / review |
| 2935–2938 | E.12.1 Final user acceptance — 2026-12-03 | 0 | History / decision evidence |
| 2939–2940 | Appendix F — K3s installation and configuration | 0 | Procedure review candidate |
| 2941–2959 | F.1 Proposed plan — AWX-012C.3.6 — 2026-12-03 | 0 | Research candidate |
| 2960–2963 | F.1.1 Architecture scope correction — 2026-12-03 | 0 | Context / review |
| 2964–2967 | F.1.2 Development applicability policy — 2026-12-03 | 0 | Context / review |
| 2968–2971 | F.1.3 User acceptance of corrected Appendix F plan — 2026-12-03 | 0 | History / decision evidence |
| 2972–3005 | F.2 Historical evidence and configuration reconciliation — AWX-012C.3.6.1 — 2026-12-03 | 3 | History / decision evidence |
| 3006–3016 | F.2.1 Findings and evidence gaps | 0 | History / decision evidence |
| 3017–3033 | F.2.2 ARCH-ENV-001 applicability proposals | 0 | Context / review |
| 3034–3046 | F.2.3 Outcome and continuation | 1 | History / decision evidence |
| 3047–3050 | F.2.4 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 3051–3181 | F.3 Proposed read-only current K3s inventory — AWX-012C.3.6.2 | 1 | Research candidate |
| 3182–3185 | F.3.1 User execution approval — 2026-12-03 | 0 | History / decision evidence |
| 3186–3244 | F.3.2 Actual inventory and review — AWX-012C.3.6.2 — 2026-12-03 | 1 | History / decision evidence |
| 3245–3248 | F.3.3 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 3249–3403 | F.4 Proposed independent operational verification — AWX-012C.3.6.3 | 1 | Procedure review candidate |
| 3404–3407 | F.4.1 User execution approval — 2026-12-03 | 0 | History / decision evidence |
| 3408–3450 | F.4.2 Actual independent verification — 2026-12-03 | 1 | History / decision evidence |
| 3451–3454 | F.4.3 User acceptance of failure review — 2026-12-03 | 0 | History / decision evidence |
| 3455–3580 | F.4.4 Proposed C.3.6.3.1 read-only diagnostics | 1 | Research candidate |
| 3581–3584 | F.4.5 User diagnostic execution approval — 2026-12-03 | 0 | History / decision evidence |
| 3585–3613 | F.4.6 Actual C.3.6.3.1 diagnostics — 2026-12-03 | 1 | History / decision evidence |
| 3614–3617 | F.4.7 User acceptance — 2026-12-03 | 0 | History / decision evidence |
| 3618–3723 | F.4.8 Proposed C.3.6.3.2 executable identity diagnostics | 1 | Research candidate |
| 3724–3727 | F.4.9 User executable diagnostic execution approval — 2026-12-03 | 0 | History / decision evidence |
| 3728–3735 | F.4.10 Actual C.3.6.3.2 executable diagnostics — 2026-12-03 | 0 | History / decision evidence |
| 3736–3929 | F.4.11 AWX-012C.3.6.3.1 R02 — complete replacement diagnostic (preparation C.3.6.3.3) | 1 | Research candidate |
| 3930–3933 | F.4.12 R02 execution authorization — 2026-12-03 | 0 | History / decision evidence |
| 3934–3939 | F.4.13 Actual AWX-012C.3.6.3.1 R02 execution and proposed disposition — 2026-12-03 | 0 | History / decision evidence |
| 3940–3943 | F.4.14 Diagnostic revision acceptance — 2026-12-03 | 0 | History / decision evidence |
| 3944–4215 | F.4.15 AWX-012C.3.6.3 R02 — complete operational replacement draft | 1 | Context / review |
| 4216–4221 | F.4.16 Operational R02 authorization and actual execution — 2026-12-03 | 0 | History / decision evidence |
| 4222–4225 | F.4.17 Final operational acceptance — 2026-12-03 | 0 | History / decision evidence |
| 4226–4242 | F.5 AWX-012C.3.6.4 — pinned version, installer and binary provenance policy (review draft) | 0 | Research candidate |
| 4243–4246 | SW-VERSION-001–008 — governing design integration (2026-12-03) | 0 | History / decision evidence |
| 4247–4250 | SW-VERSION-009–014 — automated validation design integration (2026-12-03) | 0 | Context / review |
| 4251–4254 | SV-D01 — formal R02 acceptance (2026-12-03) | 0 | History / decision evidence |
| 4255–4258 | Manual AWX scope realignment — approved 2026-12-04 | 0 | History / decision evidence |
| 4259–4263 | F.5.1 Current manual execution plan (scope realignment) | 0 | History / decision evidence |
| 4264–4273 | Local-only AWX and AWS automation direction — 2026-12-04 | 0 | History / decision evidence |

## Mandatory correction relationships

- B.11/B.12.1: failed seed verification replaced by corrected independent check; preserve failure and review new target inputs.
- D.6/D.7.1: label and variable-scope diagnostic and corrected operational storage verification; existing VM only.
- D.14/E.7.2: superseding ext4 procedure retains guards with narrow OS-backed swap allowance; D-R05 remains open; never execute historical target-specific script.
- E.6/E.6.1: preserve code documentation correction.
- F.4/F.4.15 and F.4.4/F.4.11: R02 operational and diagnostic replacements; existing VM only, F-F08/F-F09 scoped closures only. R02 comment defect requires review.

Next: detailed block-level classification and candidate adaptation, reference audit, independent completeness review and acceptance. No K3s research or infrastructure execution authorized.

## Individual fenced-block disposition

Manual classification by source section and revision relationship; not a line-by-line safety or syntax audit. All blocks remain archived. Research candidates may be referenced for separately approved read-only investigation; installation candidates require full adaptation and review. Historical configuration examples are not approved inputs.

| Original lines | Language | Disposition |
|---|---|---|
| 264–311 | powershell | Installation candidate — blocked |
| 354–357 | yaml | Historical configuration / example |
| 386–421 | bash | Historical obsolete / failed — do not execute |
| 448–459 | text | Historical evidence / illustration |
| 484–494 | mermaid | Historical configuration / example |
| 498–500 | bash | Historical configuration / example |
| 544–547 | yaml | Historical configuration / example |
| 551–600 | yaml | Historical configuration / example |
| 623–660 | bash | Installation candidate — blocked |
| 668–704 | bash | Historical obsolete / failed — do not execute |
| 717–732 | text | Historical evidence / illustration |
| 741–746 | text | Historical evidence / illustration |
| 754–799 | bash | Historical diagnostic |
| 813–858 | bash | Installation candidate — blocked |
| 867–887 | text | Historical evidence / illustration |
| 921–973 | powershell | Installation candidate — blocked |
| 985–1013 | powershell | Research / reference verification |
| 1046–1102 | powershell | Research / reference verification |
| 1111–1134 | text | Historical evidence / illustration |
| 1142–1187 | bash | Research / reference verification |
| 1196–1210 | text | Historical evidence / illustration |
| 1229–1232 | text | Historical evidence / illustration |
| 1240–1295 | powershell | Installation candidate — blocked |
| 1333–1356 | bash | Research / reference verification |
| 1365–1399 | text | Historical evidence / illustration |
| 1407–1464 | bash | Historical obsolete / failed — do not execute |
| 1473–1492 | text | Historical evidence / illustration |
| 1498–1525 | bash | Historical diagnostic |
| 1534–1543 | text | Historical evidence / illustration |
| 1551–1608 | bash | Research / reference verification |
| 1617–1636 | text | Historical evidence / illustration |
| 1644–1677 | powershell | Installation candidate — blocked |
| 1692–1711 | bash | Installation candidate — blocked |
| 1720–1751 | text | Historical evidence / illustration |
| 1777–1852 | bash | Installation candidate — blocked |
| 1865–1941 | bash | Historical obsolete / failed — do not execute |
| 1950–1953 | text | Historical evidence / illustration |
| 1961–1976 | bash | Historical diagnostic |
| 1985–1995 | text | Historical evidence / illustration |
| 2008–2090 | bash | Installation candidate — blocked |
| 2105–2150 | bash | Installation candidate — blocked |
| 2199–2261 | bash | Research / reference verification |
| 2267–2319 | text | Historical evidence / illustration |
| 2327–2380 | bash | Research / reference verification |
| 2386–2411 | text | Historical evidence / illustration |
| 2419–2499 | bash | Installation candidate — blocked |
| 2536–2666 | bash | Installation candidate — blocked |
| 2691–2758 | bash | Installation candidate — blocked |
| 2770–2839 | bash | Installation candidate — blocked |
| 2851–2915 | bash | Installation candidate — blocked |
| 2974–2978 | text | Historical evidence / illustration |
| 2993–2998 | text | Historical evidence / illustration |
| 3000–3003 | ini | Historical configuration / example |
| 3038–3045 | text | Historical evidence / illustration |
| 3055–3178 | bash | Research / reference verification |
| 3190–3237 | text | Historical evidence / illustration |
| 3257–3400 | bash | Historical obsolete / failed — do not execute |
| 3411–3445 | text | Historical evidence / illustration |
| 3463–3579 | bash | Historical obsolete / failed — do not execute |
| 3589–3610 | text | Historical evidence / illustration |
| 3624–3722 | bash | Research / reference verification |
| 3742–3928 | bash | Research / reference verification |
| 3950–4214 | bash | Research / reference verification |

Total: 63 blocks. No execution or promotion authorized.


## 2026-12-29 — Customer-facing AWX runbook cleanup

Under CLIENT-016, the active [AWX Installation Runbook](../installation/AWX-Installation-Runbook.md) retains procedural and safety requirements; removed engineering context and the exact immutable original are indexed in the [runbook engineering reference](AWX-Installation-Runbook-Engineering-Reference.md). The retired hardware verification redirect was moved to [history](AWX-Hardware-Verification.md); the active Host Preparation Guide remains unchanged. The existing installation and hardware script directories, executable paths, revision pins, security checks and historical evidence remain unchanged. Documentation-only reconciliation; native qualification is not implied.


## 2026-12-29 — Customer-facing AWX host preparation guide cleanup

Under CLIENT-016, the [AWX Host Preparation Guide](../installation/AWX-Host-Preparation-Guide.md) now leads with actionable host paths and directly stated resource guidance. Internal development and approval history, superseded status references and exact original wording are retained in the [host preparation engineering reference](AWX-Host-Preparation-Engineering-Reference.md). AWX-001.7 is an operational readiness review before AWX-001.8; previous internal cumulative verification remains archived. All executable blocks, associated script pins, hashes, anchors, security checks, original defaults and existing constraints remain unchanged. Hardware-specific documentation references and diagnostic links remain where useful. This documentation-only change does not establish native qualification.
