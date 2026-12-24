# SH-VIDEO-MCP-001 — Implementation Runbook

**R05 · 2026-12-24**

This runbook captures completed steps and the proposed next research workflow. The bounded .10 creation/save activity and subsequent research library/storage configuration are complete within verification scope. The authorized .11 media preparation/import and post-save inspection are complete within scope. The user approved .12 timeline construction on 2026-12-24; no rendering, destructive or unrelated host changes are authorized. Use live verification and report PASS/FAIL/NOT SUPPORTED/NOT TESTED.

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
| .10 follow-up | Dedicated research library and working folders | COMPLETE (configuration scope); proxy GUI-configured, MCP retrieval unavailable in inspected scope |
| .11 | Prepare and import approved sample media and narration | COMPLETE; 8/8 assets imported into two bins and saved |
| .12 | Construct and inspect sample timeline | NEXT — authorized |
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

## .10 follow-up — Research library and working folders (completed)

The reference research root is `E:\VideoProduction\Research\SH-VIDEO-MCP-001` (user-selected, not a customer requirement). The dedicated local library `SecureHeadway-Research` resides in `ProjectLibrary` under that root (user-confirmed physical location). The original `Local Database` remains registered; the original project was preserved by copying rather than moving. All further research operates on the copy in `SecureHeadway-Research` only. The project-relative folders are under `SH-VIDEO-MCP-001-POC`.

1. Create missing research directory structure under the selected root, without deleting existing files. In Resolve Project Manager > Local > Add Project Library > Create, name the library SecureHeadway-Research and choose the ProjectLibrary directory. Confirm both libraries remain registered and physical location is as intended.
2. In Local Database select the existing disposable project, Ctrl+C, select SecureHeadway-Research and Ctrl+V in the project pane. Open the copy. Preserve the original; if asked to save existing work, inspect and protect it before switching. Do not manually relocate database files. User confirmed copying and physical directory location.
3. In the copied project's Project Settings > Master Settings > Working Folders, choose ResolveMedia, ProxyMedia, CacheClip and Gallery under the project directory for media, proxy generation, cache and gallery stills respectively. Save project settings and project, reopen settings to check persistence. No global preferences changed.
4. Local Codex: use native read-only status and script getters for build, current library/type, both registrations, project name, recursive clip/bin counts and timeline count. Use the documented Project.GetSettings() keys to compare the full expected paths exactly. Proxy directory not exposed in inspected native API; manually configure and confirm visually; final GUI value user-reported, not independently retrieved. Do not guess settings or use unsafe scripts. See [results](Verification-Results.md).

Acceptance: 13 PASS, 0 FAIL, one automated UNVERIFIED (proxy). Configuration scope accepted; physical directory accessibility, write permissions, free space and render behavior remain untested. No production storage design approved. No .11 media import occurred during this step.

## .11 — Prepare and import research media (completed)

Target project: `SH-VIDEO-MCP-001-POC` in `SecureHeadway-Research` (not the preserved original in Local Database). Keep original source assets intact. Native MCP only for Resolve operations; ordinary approved local file operations may be used by the host client for media directory preparation, not as a substitute for MCP. No unrestricted scripting, network bridge, third-party install or access to unrelated files.

| Step | Activity | Acceptance |
|---|---|---|
| .11.1 | Establish local research media directory | User-selected root; free space and write access checked; non-destructive subfolders verified |
| .11.2 | Develop and approve 30-second storyboard | Objective, chapter timing, visual and narration plan agreed |
| .11.3 | Prepare visual assets | Original or authorized, legible and sanitized; file inventory verified |
| .11.4 | Generate approved narration | Approved script, voice/usage rights, playable audio, duration checked; no background music required |
| .11.5 | Import media through native MCP | Verify active project name and library, confirm intended files only, use documented import; no duplicate or unrelated files |
| .11.6 | Verify media pool | Actual returned items, type and counts agree with asset manifest; user screenshots of transferred files; native Media Pool state verified; Resolve visual/playback inspection remains .12; no timeline or render jobs |

### .11.1 — Local directory preparation

Reference root: `E:\VideoProduction\Research\SH-VIDEO-MCP-001`. User reports the research directory structure created; Resolve configuration verified separately. Before asset creation, check the actual directory structure (ProjectLibrary, Evidence and project-relative Assets/Visuals, Assets/Narration, Assets/ScreenRecordings, ResolveMedia, ProxyMedia, CacheClip, Gallery, ProjectBackups, Rendered), available volume space and write access to intended media/output directories using bounded local filesystem operations. Do not write probes inside the database/library, overwrite files or delete existing data. If a probe is needed, use a unique temporary file and remove only that file. Return actual path results privately; no source media or raw evidence in Git. No Resolve changes in this preflight. If any path or access check fails, stop and resolve before asset work. Storyboard review can be prepared in parallel; no generation/import until approved and preflight passed.

### .11.2–.11.6 — Approved storyboard and completed media import

Approved research storyboard: **Secure Headway — AI-Assisted Video Production**. Four static original 1080p graphics, provisional navy/cyan/Inter styling (not approved brand identity), one AI-generated English narrator, no background music or real infrastructure data. User approved storyboard and subsequently accepted narration by listening. The original narration manifest's pending listening-review flag is historical; preserve it and record user acceptance separately. 

| Scene | Visual | Narration (approved script) | Duration | Offset (frames at 30 fps) |
|---|---|---|---:|---:|
| S01 | Introduction | Welcome to Secure Headway's AI-assisted video production research. | 5 s | 0 |
| S02 | Architecture | Using ChatGPT and Codex, we connect to DaVinci Resolve Studio through its native Model Context Protocol integration. | 10 s | 150 |
| S03 | Workflow | Our process combines media preparation, timeline assembly, rendering and output verification. | 10 s | 450 |
| S04 | Conclusion | Secure Headway. Technical education and training. | 5 s | 750 |

Asset packages R01 contained PNG RGB/sRGB 1920×1080 and 48 kHz/16-bit/stereo PCM WAV. Narration generated as one 30-second take, +6 dB gain and split at quiet scene boundaries; no independent auditory review by the generating assistant. User accepted voice and delivery. On host, all eight source file sizes, SHA-256 values, technical properties and native Resolve source paths matched, as reported in [Verification-Results.md](Verification-Results.md). Files retained outside Git.

Both local manifests inspected by read-only PowerShell; all 8 exact file hashes and properties checked. Native status/getters confirmed correct build/library/project, zero timelines, bins and clips. After documented method discovery, `AddSubFolder`, `SetCurrentFolder`, `GetCurrentFolder`, `GetUniqueId`, `ImportMedia` and `GetClipProperty("File Path")` used to create exactly Visuals and Narration bins and import explicit lists of four files each. Separate getter inspection verified 2 bins/8 clips/0 timelines/0 additional media, then `SaveProject` returned true. Further getter-only inspection matched. Stop on mismatch; never retry bulk actions blindly. Evidence in [Verification-Results.md](Verification-Results.md).

## .12 — Construct and inspect sample timeline (authorized)

Only native local Resolve MCP for application operations, no unsafe script, alternate mechanism, library switching, reimport, deleting/overwriting projects, unrelated settings, rendering or GitHub publication from the host. Before each write check build 21.2.2.9, Local library SecureHeadway-Research, project SH-VIDEO-MCP-001-POC, expected timeline count and exact two-bin/eight-asset baseline. Keep source files untouched.

1. Read-only preflight: ensure no existing timelines, no loose or nested media, exact named bins, four PNG and four WAV source paths and verified identities. Inspect installed API docs for empty timeline creation, setting retrieval and changes, track counts, explicit clipInfo placement with source/record ranges and media type/track index, still-image duration handling, timeline item source identity/start/end/duration getters and SaveProject. No assumption about frame-number semantics; stop if exact frame placement is not supported.
2. Target `SH-VIDEO-MCP-001-POC-T01`, 1920×1080, 30 fps, one video track V1 and one audio track A1. Before creating a timeline, inspect project/timeline settings and whether frame rate can only be set at project level before timeline creation. Apply only the necessary documented resolution/frame-rate settings scoped to this disposable project/timeline; verify getters, record before/after. If desired properties cannot be established without an unsupported method or unrelated changes, stop. Do not change global settings or default still duration. Create exactly one named timeline and verify identity, start frame/timecode, resolution, frame rate and track counts. If tracks differ, use only documented supported non-destructive additions; stop for any removal or unexpected track/content.
3. Place verified PNG on V1 and WAV on A1 in scene order, at actual timeline start frame + offsets 0, 150, 450, 750, with durations 150, 300, 300, 150 frames. Inspect native docs for still-image source length, supported range/index semantics (inclusive/exclusive endpoints) and audio-only/video-only media types. Use documented placement/trim only; do not assume default still duration or invent API names. Verify each result before proceeding; if unsupported or mismatched stop and report partial state without deleting/recreating the timeline. No titles, transitions, effects, music, additional tracks or clips.
4. Separate getter-only verification: the timeline identity and settings match, one video and one audio track contain exactly four items each, exact media pool identities/source paths, actual start-relative offsets and durations per item, contiguous non-overlapping end-exclusive coverage of 900 frames on both tracks. Resolve timeline frame-rate and resolution read back; no missing/additional assets or render submission. Save only if all checks pass, then separate post-save inspection. Report actual tools, actual response fields, all frame positions (including starting timecode), PASS/FAIL/UNVERIFIED, no claim of GUI playback or persistence through reopen.
5. User visual inspection and playback from beginning to end; confirm correct four scenes, audible narration, timing, legibility and no inadvertent gaps or truncation. If defects appear, pause for review instead of rendering. Rendering .13 requires separate authorization.

## .13 (later, separately authorized)

Verify target and state before each modification. After accepted timeline assembly and playback, render an approved format to a new path. Cross-check actual playback and file properties, GPU utilization and Hyper-V workload health. Test disconnect/background behavior separately if needed. Do not delete the research project without explicit authorization.
