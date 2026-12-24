# SH-VIDEO-MCP-001 — Implementation Runbook

**R02 · 2026-12-23**

This runbook captures completed steps and the proposed next research workflow. Only the bounded .10 creation/save activity has been authorized by the user; no other project or host changes are authorized. Use live verification and report PASS/FAIL/NOT SUPPORTED/NOT TESTED.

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
| .10 | Create disposable research project | NEXT; authorized, execution pending |
| .11 | Import approved sample media and narration | Deferred |
| .12 | Construct and inspect sample timeline | Deferred |
| .13 | Render and verify playback | Deferred |

## .9 completed read-only verification procedure

With Resolve open on the Hyper-V host, record the visible project name and active page; independently confirm the intended physical machine using a trusted local observation (do not publish hostname/IP). In local Codex use native `get_resolve_status` and getter-only `run_script` for project name, timeline count and current page; record actual tool responses. Switch to another Windows virtual desktop while leaving Resolve running; repeat the same calls and compare. Return to Resolve's desktop and verify no project/timeline changes. Do not invoke unrestricted scripting, insert media, create a project or alter configuration. Report unexpected disconnects, foreground limitations or changes. If multiple virtual desktops are not yet set up, ask before altering desktop organization. Do not conflate virtual desktops with separate displays. Keep raw results private.

## .10 — Create disposable research project (authorized)

Target: `SH-VIDEO-MCP-001-POC`, existing local project library, current approved folder. Proposed later timeline baseline: 1920×1080, 30 fps; do not create a timeline or alter settings in this step. In the host's local Codex session, inspect the installed API signatures before execution. Use only native MCP, including getter-only queries and narrowly scoped `run_script` calls. Do not use `run_script_unsafe`, shell fallback, public endpoints, destructive operations, configuration edits or media imports.

1. Confirm Resolve connection, current project and local project library/folder. Verify there is no unsaved existing work that would be lost or require saving; if uncertain, stop for the user to check. Do not switch libraries, overwrite or close an existing project if unsaved work is present. Check for a name collision in the target folder; if found, stop without modifying it.
2. Create exactly the named disposable project using the documented `ProjectManager.CreateProject` method. If unsuccessful, stop; do not retry blindly or delete anything.
3. Confirm the returned project and active project have the intended name and matching identity when available. Verify no timelines or media were created. Only then use `ProjectManager.SaveProject` to save the active research project; check the returned result.
4. Query current folder project list and active name to confirm persistence in the library. Return actual tool names, responses and per-check status, distinguishing any uncertain result. User independently inspects the project manager and confirms the project name. Do not close, switch, or reopen other projects for verification without separate authorization.

Acceptance: intended local library confirmed, no collision/unsaved-work conflict, creation and save succeeded, project list and active-project inspection agree, no other modifications, user visual confirmation. Failure blocks .11. The next activity is not authorized until reviewed.

## .11–.13 (later, separately authorized)

Select approved local media directory; verify target and state before each modification. Import sanitized media, create timeline and inspect clips/audio, then render an approved format to a new path. Cross-check actual playback and file properties, GPU utilization and Hyper-V workload health. If needed, test disconnect/background behavior separately. Keep original assets intact; do not delete the research project without explicit authorization.
