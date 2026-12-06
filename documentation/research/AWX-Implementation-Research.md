# AWX implementation research — ubuntu-awx-01

Status: approved documentation separation; research execution not authorized. Existing VM protected. Observations are not approved rebuild inputs. Use read-only, separately approved discovery; sanitize outputs. Each activity requires objective, target, complete commented script, BEGIN/END, actual output, independent review and acceptance before promoting a procedure.

## Research queue and existing evidence

| Area | Historical source (in [history](../history/AWX-Implementation-History.md)) | Required disposition |
|---|---|---|
| Host and network | A, C.5–C.12 | New VM identity, capacity, unique addressing |
| Ubuntu media | B.2–B.14 | Source/schema and seed verification |
| Storage | D.1–D.19, E.7 | Disk identity, swap sequencing, mount safety |
| Prerequisites | E.1–E.12 | Approved settings and independent gates |
| K3s | F.1–F.4.17 | Existing evidence only; seven findings remain |
| K3s provenance | F.5 and F.5.1 | Next research AWX-012C.3.6.4.1, NOT AUTHORIZED |
| Operator/application | Sections 8–9 | Exact manifests, compatibility and access |
| Recovery/controller | Sections 10–12 | Persistence, backup/restore and smoke test |

## Next research procedure

AWX-012C.3.6.4.1: official release, Linux amd64, Ubuntu/kernel and AWX compatibility, immutable installer source and trust evidence. Research only; no artifact downloads, VM changes or installation. Preserve F.5 P01–P08 and F.5.1 sequence in history as governing review inputs. Historical version/hash are not approved future inputs. F-F04 remains open. Separate approval required before research. Subsequent acquisition, independent checks and acceptance remain separately gated.

## Approved continuation — 2026-12-06

The user approved incremental customer-facing manual installation from a suitable unconfigured Windows host, targeting ubuntu-awx-02. ubuntu-awx-01 is protected research only, never an installation prerequisite. The governing DOC-SEP-001–033 requirements and execution order are in the Implementation Approach and Documentation Framework Design (2026-12-06 sections). Earlier full-migration-before-research sequencing is superseded. Start AWX-001 infrastructure planning and read-only Windows/Hyper-V host health research; publish approved installation scripts in the runbook and retrieve exact immutable revisions before execution. Record commit, revision, extracted script SHA-256, actual evidence and independent verification. Fresh-host branches not exercised remain untested. No execution authorized yet; no requirements closed. Ansible and reproducible infrastructure automation remain deferred.
