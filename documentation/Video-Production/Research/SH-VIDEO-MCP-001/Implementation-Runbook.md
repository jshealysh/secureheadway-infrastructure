# SH-VIDEO-MCP-001 — Implementation Runbook

**R03 · 2026-12-23**

This runbook captures completed steps and the proposed next research workflow. The bounded .10 creation/save activity is complete. User authorized .11 media preparation/import; execute incrementally, with approved location, storyboard and assets. No timeline construction, rendering, destructive or unrelated host changes are authorized. Use live verification and report PASS/FAIL/NOT SUPPORTED/NOT TESTED.

| Step | Activity | Evidence/state |
|---|---|---|
| .1 | Verify signed ResolveMCP executable | Complete: valid Blackmagic signature |
| .2 | Verify native Setup AI Assistants | Complete: initial discovery found no clients |
| .3 | Install OpenAI desktop client | Complete: official Store package, version recorded |
| .4 | Confirm sign-in, Codex and native local option | Complete: screenshot supplied |
| .5 | Backup config, auto-register and inspect | Complete: user-confirmed backup and observed TOML registration |
| .6 | Establish live connection | Reported successful status/getter calls |
| .7 | Verify conversation continuity | Reported active-project getter via MCP |
| .8 | Discover tool inventory | Complete: 19 tools, six exercised; [inventory](MCP-Tool-Inventory.md) |
| .9 | Verify Windows virtual desktop switching | COMPLETE; user confirmed separation, native read-only calls passed |
| .10 | Create disposable research project | COMPLETE; created and saved, active identity/list entry verified, user screenshot confirms title |
| .11 | Prepare and import approved sample media and narration | NEXT; authorized, .11.1 first |
| .12 | Construct and inspect sample timeline | Deferred |
| .13 | Render and verify playback | Deferred |

## .9 completed read-only verification procedure

With Resolve open on the Hyper-V host, record the visible project name and active page; independently confirm the intended physical machine using a trusted local observation (do not publish hostname/IP). In local Codex use native `get_resolve_status` and getter-only `run_script` for project name, timeline count and current page; record actual tool responses. Switch to another Windows virtual desktop while leaving Resolve running; repeat the same calls and compare. Return to Resolve's desktop and verify no project/timeline changes. Do not invoke unrestricted scripting, insert media, create a project or alter configuration. Report unexpected disconnects, foreground limitations or changes. If multiple virtual desktops are not yet set up, ask before altering desktop organization. Do not conflate virtual desktops with separate displays. Keep raw results private.

## .10 — Create disposable research project (completed)

Target: `SH-VIDEO-MCP-001-POC`, existing local project library, current approved folder. Proposed later timeline baseline: 1920×1080, 30 fps; do not create a timeline or alter settings in this step. In the host's local Codex session, inspect the installed API signatures before execution. Use only native MCP, including getter-only queries and narrowly scoped `run_script` calls. Do not use `run_script_unsafe`, shell fallback, public endpoints, destructive operations, configuration edits or media imports.

1. Confirm Resolve connection, current project and local project library/folder. Verify there is no unsaved existing work that would be lost or require saving; if uncertain, stop for the user to check. Do not switch libraries, overwrite or close an existing project if unsaved work is present. Check for a name collision in the target folder; if found, stop without modifying it.
2. Create exactly the named disposable project using the documented `ProjectManager.CreateProject` method. If unsuccessful, stop; do not retry blindly or delete anything.
3. Confirm the returned project and active project have the intended name and matching identity when available. Verify no timelines or media were created. Only then use `ProjectManager.SaveProject` to save the active research project; check the returned result.
4. Query current folder project list and active name to confirm persistence in the library. Return actual tool names, responses and per-check status, distinguishing any uncertain result. User independently inspects the project manager and confirms the project name. Do not close, switch, or reopen other projects for verification without separate authorization.

Acceptance: intended local library confirmed, no collision/unsaved-work conflict, creation and save succeeded, project list and active-project inspection agree, no other modifications, user visual confirmation. Failure blocks .11. User reviewed and accepted the evidence; .11 subsequently authorized.

## .11 — Prepare and import research media (authorized)

Target project: `SH-VIDEO-MCP-001-POC` in Local Database. Keep original source assets intact. Native MCP only for Resolve operations; ordinary approved local file operations may be used by the host client for media directory preparation, not as a substitute for MCP. No unrestricted scripting, network bridge, third-party install or access to unrelated files.

| Step | Activity | Acceptance |
|---|---|---|
| .11.1 | Establish local research media directory | User-selected root; free space and write access checked; non-destructive subfolders verified |
| .11.2 | Develop and approve 30-second storyboard | Objective, chapter timing, visual and narration plan agreed |
| .11.3 | Prepare visual assets | Original or authorized, legible and sanitized; file inventory verified |
| .11.4 | Generate approved narration | Approved script, voice/usage rights, playable audio, duration checked; no background music required |
| .11.5 | Import media through native MCP | Verify active project name and library, confirm intended files only, use documented import; no duplicate or unrelated files |
| .11.6 | Verify media pool | Actual returned items, type and counts agree with asset manifest; user visual confirmation; no timeline or render jobs |

### .11.1 — Local directory preparation

Proposed reference root: `E:\SecureHeadway\VideoProduction\Research\SH-VIDEO-MCP-001` on host. This is a proposal, not a hardcoded requirement. Confirm where the user wants assets before creating anything. Create only missing folders under that root: `Assets/Visuals`, `Assets/Narration`, `Assets/ScreenRecordings`, `Rendered`, `Evidence`. Check free space, access and whether any existing paths conflict; stop rather than overwrite or delete. Use ordinary Windows file operations for this filesystem-only activity. Return sanitized PASS/FAIL and actual local path privately to user; keep large media and raw evidence outside Git. No Resolve modification during .11.1. Wait for review before storyboard/asset work.

## .12–.13 (later, separately authorized)

Verify target and state before each modification. Create timeline, inspect clips/audio, then render an approved format to a new path. Cross-check actual playback and file properties, GPU utilization and Hyper-V workload health. Test disconnect/background behavior separately if needed. Do not delete the research project without explicit authorization.
