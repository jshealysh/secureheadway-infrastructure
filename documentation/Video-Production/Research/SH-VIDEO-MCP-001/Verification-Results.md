# SH-VIDEO-MCP-001 — Verification Results

**R03 · 2026-12-23**  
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
| .9 | Native MCP status and project getters successful while on separate virtual desktops (user confirmed); Resolve Cut workspace visually observed | PASS (bounded scope; see evidence below) |
| .10 | Disposable project creation and save | PASS — native create/save/list/identity results and user screenshot |
| .11 | Media preparation and import | AUTHORIZED — NOT TESTED |
| .12–.13 | Timeline and rendered output | NOT TESTED |

Reported memory configuration: system 127.3 GB; Resolve limit 95.5 GB; Fusion cache limit 71.6 GB, included within Resolve allowance. These are limits not reservations or observed usage. Proposed lower test limits (64/32 GB) were not applied. Actual resource contention and hardware stability remain unverified.

No project modifications, render submissions, unrestricted Python execution, new firewall rules or network MCP bridge were reported during discovery. The full original capability inventory and user captures are private evidence retained outside the public repository. The reconciled [inventory](MCP-Tool-Inventory.md) includes the reported data and limitations.

## .9 — Virtual desktop switching evidence (2026-12-23)

User supplied actual outputs from local Codex, then visually confirmed Resolve remained open in its empty Cut workspace and confirmed both applications were on separate virtual desktops. The model did not switch desktops; the user performed the placement and returned to Resolve. No alternative execution mechanisms, project changes or configuration changes were reported.

`mcp__davinci_resolve__get_resolve_status`:

```json
{"running":true,"version":"21.2.2"}
```

`mcp__davinci_resolve__run_script`:

```json
{"result":{"version":"21.2.2.9","project":"Untitled Project","page":"cut","timeline_count":0}}
```

| ID | Criterion | Result and evidence |
|---|---|---|
| VD-V01 | Separate virtual desktops | PASS — user-confirmed placement, not independently inspected by MCP |
| VD-V02 | Native MCP connectivity maintained | PASS — status and getter responses |
| VD-V03 | Project information retrieved | PASS — API project name, version, page and zero timelines |
| VD-V04 | Resolve interface available | PASS — user screenshot of Cut workspace and returned MCP response |
| VD-V05 | Project unchanged | PASS — no changes reported, empty visible workspace and zero timelines; not a full project-state diff |

UI title was `New Project`, whereas API returned `Untitled Project`; both describe the observed empty workspace but exact title equivalence was not independently established. The supplied screenshot confirms remote session and visible workspace, not physical host identity by itself. No assertion is made about sustained rendering, UI automation across desktops, OBS capture or RDP disconnect behavior. Raw screenshot remains private (contains infrastructure information). Overall .9: COMPLETE — PASS within the stated scope.

## .10 — Authorization checkpoint

User approved documentation publication and controlled creation/save of `SH-VIDEO-MCP-001-POC` in the existing local project library. The local client paused because no documented unsaved-state getter was found; user confirmed no outstanding work needed preservation. The following results were supplied, and the user screenshot corroborated the project title and empty workspace.


### .10 — Reported native execution evidence

```json
{"result":{"before":{"active":"Untitled Project","library":{"ProjectLibraryType":"Local","ProjectLibraryName":"Local Database"},"registered":true,"folder":"","collision":false,"timelines":0,"root_clips":0,"bins":0},"created":true,"active":"SH-VIDEO-MCP-001-POC","same_id":true,"saved":true,"after":{"active":"SH-VIDEO-MCP-001-POC","same_id":true,"same_library":true,"folder":"","listed":true,"timelines":0,"clips":0,"bins":0,"photo_albums":0}}}
```

Tools: `get_resolve_status`, `get_scripting_api`, `search_scripting_api`, `run_script` via native server only. Save result and library listing support persistence; no project reload/restore test was performed. User screenshot shows the named active project on Cut and empty Media Pool; it does not show a separate Project Manager list. No unrelated project edits, unsafe scripting, configuration changes, imports or rendering were reported. Raw screenshot retained privately.

| ID | Criterion | Result |
|---|---|---|
| PROJ-V01 | Connection | PASS |
| PROJ-V02 | Local Database and registered library | PASS |
| PROJ-V03 | No target name collision | PASS |
| PROJ-V04 | CreateProject returned project | PASS |
| PROJ-V05 | Active name and matching unique ID | PASS |
| PROJ-V06 | SaveProject returned true | PASS |
| PROJ-V07 | Target present in folder listing | PASS |
| PROJ-V08 | Other projects preserved | REPORTED PASS; not a comprehensive before/after library audit |
| PROJ-V09 | Visual project title and empty workspace | PASS |

Overall .10 COMPLETE — PASS within bounded scope. The user approved documentation publication and incremental .11 media preparation/import. Media directory and files are not yet established; .11.1 next. No timeline construction or render authorized.
