# SH-VIDEO-MCP-001 — Verification Results

**R01 · 2026-12-23**  
Evidence was received from user-provided PowerShell output, screenshots and local Codex inventory. This document records observations; repository review did not re-run the host tests.

| ID | Observation | Result |
|---|---|---|
| RES-V01–04 | Studio opens through existing RDP; product/file version 21.2.2.9 | PASS |
| RES-V05–08 | Auto CUDA; NVIDIA RTX 5070 Ti selected; 15.9 GB VRAM; neural engine optimization enabled | PASS (configuration only) |
| RES-V09 | Actual GPU rendering | NOT TESTED |
| MCP-V01–05 | ResolveMCP.exe found, 770488 bytes, valid Authenticode Blackmagic publisher; no embedded version reported | PASS / version not supplied |
| AI-V01–07 | Official Store app installed 26.1218.6710.0; local Codex and authenticated project list visible | PASS |
| MCP-V06–13 | Setup discovered Codex and registered signed local executable; original backup user-confirmed; updated file inspected | PASS (backup comparison output not supplied) |
| MCP-V14–19 | Native script returned Untitled Project; prior version response matches executable; no changes reported | REPORTED PASS; visible project match and physical host identity not independently confirmed |
| MCP .8 E01–E12 | 19 tools advertised, six successful read-only tools; version, empty project and status reported | COMPLETE (reported); see inventory |
| .9 | Virtual desktop switching | NOT TESTED |
| .10–.13 | Project modification, import, timeline, rendered output | NOT TESTED |

Reported memory configuration: system 127.3 GB; Resolve limit 95.5 GB; Fusion cache limit 71.6 GB, included within Resolve allowance. These are limits not reservations or observed usage. Proposed lower test limits (64/32 GB) were not applied. Actual resource contention and hardware stability remain unverified.

No project modifications, render submissions, unrestricted Python execution, new firewall rules or network MCP bridge were reported during discovery. The full original capability inventory and user captures are private evidence retained outside the public repository. The reconciled [inventory](MCP-Tool-Inventory.md) includes the reported data and limitations.
