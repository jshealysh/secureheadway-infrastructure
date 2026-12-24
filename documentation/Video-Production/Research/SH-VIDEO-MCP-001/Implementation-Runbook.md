# SH-VIDEO-MCP-001 — Implementation Runbook

**R01 · 2026-12-23**

This runbook captures completed steps and the proposed next research workflow. It is not authorization to change projects or host configuration. Use live verification and report PASS/FAIL/NOT SUPPORTED/NOT TESTED.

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
| .9 | Verify Windows virtual desktop switching | NEXT, read-only |
| .10 | Create disposable research project | Deferred pending authorization |
| .11 | Import approved sample media and narration | Deferred |
| .12 | Construct and inspect sample timeline | Deferred |
| .13 | Render and verify playback | Deferred |

## .9 proposed read-only verification

With Resolve open on the Hyper-V host, record the visible project name and active page; independently confirm the intended physical machine using a trusted local observation (do not publish hostname/IP). In local Codex use native `get_resolve_status` and getter-only `run_script` for project name, timeline count and current page; record actual tool responses. Switch to another Windows virtual desktop while leaving Resolve running; repeat the same calls and compare. Return to Resolve's desktop and verify no project/timeline changes. Do not invoke unrestricted scripting, insert media, create a project or alter configuration. Report unexpected disconnects, foreground limitations or changes. If multiple virtual desktops are not yet set up, ask before altering desktop organization. Do not conflate virtual desktops with separate displays. Keep raw results private.

## .10–.13 (later, separately authorized)

Select disposable project name and approved local media directory; avoid collisions, existing project edits or deletion. Verify target and state before each modification. Import sanitized media, create timeline and inspect clips/audio, then render an approved format to a new path. Cross-check actual playback and file properties, GPU utilization and Hyper-V workload health. If needed, test disconnect/background behavior separately. Keep original assets intact; do not delete the research project without explicit authorization.
