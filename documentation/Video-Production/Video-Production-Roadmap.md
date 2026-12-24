# Secure Headway — Video Production Roadmap

**R07 · 2026-12-24**

| ID | Phase | State |
|---|---|---|
| SH-VIDEO-ENV-001 / SH-VIDEO-RES-001 | Workstation readiness and pre-purchase/remote feasibility | Partially verified; Studio installed, remote launch and GPU selection observed; sustained rendering not verified |
| SH-VIDEO-MCP-001 | Native integration proof of concept | CLOSED — PASS, 2026-12-24; native timeline assembly, GUI-assisted render configuration, guarded native rendering and independent MP4 metadata, user synchronized RDP playback accepted. Full native configuration automation and sustained performance remain unverified |
| SH-VIDEO-REC-001 | User screen recording, AI narration and synchronization | NEXT — planning and evaluation only; validate screen capture on development workstation, privacy, local transfer, import, timing and playback; no install authorized |
| SH-VIDEO-STD-001 | Production standards and reusable templates | Proposed |
| SH-VIDEO-001 | Separate-workstation SSH instruction | Planning |
| SH-VIDEO-PUB-001 | Publication and revision management | Proposed |
| SH-VIDEO-AUTO-001 | Production automation | Deferred until manual workflow verified |

## MCP sequence

The chronological checkpoint numbering in the [research runbook](Research/SH-VIDEO-MCP-001/Implementation-Runbook.md) governs over the earlier proposed plan: .1 executable verification; .2 client discovery; .3–.4 client install and launch; .5 registration; .6 connectivity; .7 conversation continuity; .8 inventory; .9 desktop switching; .10 disposable project and follow-up research library/storage configuration; .11 media preparation and import; .12 timeline; .13 render and review. Keep every step independently evidenced. No production or destructive action is implied by this roadmap.

## SH-VIDEO-REC-001 — Proposed planning sequence

| Step | Proposed activity | Acceptance gate |
|---|---|---|
| .1 | Inventory development-workstation capture tools and evaluate official OBS version, licensing, Windows prerequisites, display/window capture and RDP behavior | Existing capability assessed; choose capture location/tool; approval before install/configuration |
| .2 | Agree short sanitized demonstration and storyboard (not real infrastructure changes) | No credentials, keys, notifications, sensitive logs, private infrastructure data or real customer data; user approves planned actions |
| .3 | User records short screen segment under approved settings | Inspect visual clarity, frame rate, duration and privacy; retain original locally |
| .4 | Use existing approved local transfer method | Verify intended filename, size and SHA-256 before/after; no public share or Git media |
| .5 | Collaborate on narration script from observed recording and approved technical source | User approves script, narration voice and timing; generate or record approved speech |
| .6 | In a separately authorized disposable Resolve research project, import footage and audio and assemble synchronized timeline | Native MCP preflight, correct identities, tracks, clip timing and playback |
| .7 | Render one reviewed job using proven guarded workflow and independently verify MP4 | File properties/hash, full playback/audio/sync/privacy review; user acceptance and authorized publication of sanitized documentation |

Research planning only: no OBS installation, screen recording, transfer, Resolve project changes or SSH/AWX implementation implied. Production encoding and branding remain proposed until explicitly approved.
