# SH-VIDEO-MCP-001 — Implementation Runbook

**R08 · 2026-12-24**

This runbook captures completed steps and the proposed next research workflow. The bounded .10 creation/save activity and subsequent research library/storage configuration are complete within verification scope. The authorized .11 media preparation/import and post-save inspection are complete within scope. The .12 timeline and user playback verification are complete. The user authorized .13 rendering and verification on 2026-12-24; only the specified research render is authorized. No destructive or unrelated host changes are authorized. Use live verification and report PASS/FAIL/NOT SUPPORTED/NOT TESTED.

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
| .12 | Construct and inspect sample timeline | COMPLETE — 24/24 structural checks, save/post-save getters, user playback confirmed |
| .13.1 | Render preflight and discovery | COMPLETE — PASS WITH LIMITATIONS; Option B approved |
| .13.2 | Render configuration attempt | FAILED — selected format accepted; combined settings false; structural preservation PASS |
| .13.2 revised | Submit and execute existing visually reviewed configuration | NEXT — authorized; verify complete destination and queued job |
| .13.3 | Rendered output and user acceptance | PENDING |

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

## .12 — Construct and inspect sample timeline (completed)

Only native local Resolve MCP for application operations, no unsafe script, alternate mechanism, library switching, reimport, deleting/overwriting projects, unrelated settings, rendering or GitHub publication from the host. Before each write check build 21.2.2.9, Local library SecureHeadway-Research, project SH-VIDEO-MCP-001-POC, expected timeline count and exact two-bin/eight-asset baseline. Keep source files untouched.

1. Read-only preflight: ensure no existing timelines, no loose or nested media, exact named bins, four PNG and four WAV source paths and verified identities. Inspect installed API docs for empty timeline creation, setting retrieval and changes, track counts, explicit clipInfo placement with source/record ranges and media type/track index, still-image duration handling, timeline item source identity/start/end/duration getters and SaveProject. No assumption about frame-number semantics; stop if exact frame placement is not supported.
2. Target `SH-VIDEO-MCP-001-POC-T01`, 1920×1080, 30 fps, one video track V1 and one audio track A1. Before creating a timeline, inspect project/timeline settings and whether frame rate can only be set at project level before timeline creation. Apply only the necessary documented resolution/frame-rate settings scoped to this disposable project/timeline; verify getters, record before/after. If desired properties cannot be established without an unsupported method or unrelated changes, stop. Do not change global settings or default still duration. Create exactly one named timeline and verify identity, start frame/timecode, resolution, frame rate and track counts. If tracks differ, use only documented supported non-destructive additions; stop for any removal or unexpected track/content.
3. Place verified PNG on V1 and WAV on A1 in scene order, at actual timeline start frame + offsets 0, 150, 450, 750, with durations 150, 300, 300, 150 frames. Inspect native docs for still-image source length, supported range/index semantics (inclusive/exclusive endpoints) and audio-only/video-only media types. Use documented placement/trim only; do not assume default still duration or invent API names. Verify each result before proceeding; if unsupported or mismatched stop and report partial state without deleting/recreating the timeline. No titles, transitions, effects, music, additional tracks or clips.
4. Separate getter-only verification: the timeline identity and settings match, one video and one audio track contain exactly four items each, exact media pool identities/source paths, actual start-relative offsets and durations per item, contiguous non-overlapping end-exclusive coverage of 900 frames on both tracks. Resolve timeline frame-rate and resolution read back; no missing/additional assets or render submission. Save only if all checks pass, then separate post-save inspection. Report actual tools, actual response fields, all frame positions (including starting timecode), PASS/FAIL/UNVERIFIED, no claim of GUI playback or persistence through reopen.
5. User visual inspection and playback from beginning to end; confirm correct four scenes, audible narration, timing, legibility and no inadvertent gaps or truncation. If defects appear, pause for review instead of rendering. Rendering .13 requires separate authorization.

### .12 completed result

The local Codex report confirmed 24/24 structural checks and separate post-save inspection. The project default remains 24 fps; the timeline-specific setting is 30 fps, start frame 108000, exclusive end 108900. User screenshot agrees with timeline structure. User confirmed combined video and narration playback after saving observed System Audio / Remote Audio / automatic speaker configuration preferences. Earlier audio error remains unexplained. See [evidence](Verification-Results.md#12--native-timeline-assembly-and-playback-2026-12-24). No need to recreate, reimport or modify timeline.

## .13 — Render and verify sample video (authorized)

Use only local native Resolve MCP for application operations. Ordinary local read-only filesystem/metadata/health inspection is allowed as output evidence; do not use shell or other mechanisms to render or control Resolve. No unrestricted script, package installation, unrelated host/VM settings, global audio settings, project/timeline changes, overwrites, queue clearing, remote rendering, network endpoint or GitHub publication from host. Keep RDP connected; disconnect/background behavior is separate research.

| Parameter | Approved research target |
|---|---|
| Library/project/timeline | SecureHeadway-Research (Local) / SH-VIDEO-MCP-001-POC / SH-VIDEO-MCP-001-POC-T01 |
| Full timeline | Single clip, 900 frames, 30 seconds, 01:00:00:00 to exclusive 01:00:30:00 |
| Container/video | MP4, H.264, 1920×1080, 30 fps |
| Encoder | Discovered `H264_NVIDIA` for `mp4`; verify selection/readback and report observed result |
| Video quality | Existing visually observed Variable Bitrate (Quality), Best; retain; exact bitrate target waived |
| Audio | Export Audio enabled, AAC, 320 kbps displayed, Bus 1 (Stereo), Same as project (project 48000 Hz verified); retain settings; verify actual output independently |
| Output | Rendered/SH-VIDEO-MCP-001-POC-R01.mp4 (new file only) |

Reference full output path: `E:\VideoProduction\Research\SH-VIDEO-MCP-001\SH-VIDEO-MCP-001-POC\Rendered\SH-VIDEO-MCP-001-POC-R01.mp4`.

### .13.1 — Read-only preflight and capability discovery

1. Native status and separate getter preflight: expected build/library/project/timeline, exactly one timeline, two asset bins/eight sources, four matching contiguous clips on each V1/A1, timeline 1920×1080/30 fps/900 frames, project default 24 fps. Confirm no active rendering and no unrelated queued jobs (stop if queue is nonempty; do not delete or start existing jobs).
2. Read-only local filesystem: target output folder exists, free space sufficient for brief render, exact output filename does not exist; check for other name collisions and stop if found. No new path or overwrite. Record baseline host resource/workload observations with ordinary read-only operations if available without exposing unrelated VM names or other private data.
3. Consult installed native docs and declarations (get_docs, get_scripting_api, search_scripting_api) for GetRenderFormats, GetRenderCodecs, GetAudioRenderFormats/GetAudioRenderCodecs, GetCurrentRenderFormatAndCodec, SetCurrentRenderFormatAndCodec, Get/SetCurrentRenderMode, SetRenderSettings, AddRenderJob, GetRenderJobList, StartRendering, IsRenderingInProgress, GetRenderJobStatus and any supported output-setting verification. Retrieve live compatible options and distinguish format IDs, codec IDs, encoder and rate controls, render mode, field types/units and inclusive/exclusive range semantics. Never guess keys, values, default values or GPU usage. Use documented entire-timeline single-clip settings, explicitly enable both video and audio, exact output path/basename, and the approved targets. Stop before writes if essential settings cannot be established; if only encoder selection is unavailable, report available documented encoder/default without claiming hardware acceleration. For unsupported bitrate controls, request review rather than silently substitute. That review occurred and the user approved Option B below. If any other mismatch occurs, return evidence and stop.

### .13.1 completed result and Option B decision (2026-12-24)

Reported preflight PASS: verified same timeline identity, two bins and eight sources, four clips on each V1/A1, 900 frames, 1920×1080/30 fps; project default 24 fps unchanged. Stereo source track, empty queue, no active render, target filename absent, 3.754 TB free. Native discovery identified `mp4`, `H264_NVIDIA`, `aac`, single clip mode 1, 1920×1080 support, documented `SelectAllFrames`, `ExportVideo`, `ExportAudio`, `FrameRate`, `AudioSampleRate`, `TargetDir`, `CustomName`, `ReplaceExistingFilesInPlace`. Numeric `VideoQuality` bitrate units not documented; declaration established 0 = automatic. AAC bitrate and explicit stereo output selection not found in inspected settings. ffprobe/MediaInfo not found in checked paths; ffmpeg not found on PATH. No changes, jobs or output. See [verification results](Verification-Results.md).

User approved Option B as research-only exception: relax original 15 Mbps video / 320 kbps AAC targets, use documented `VideoQuality=0` and omit undocumented audio bitrate setting (native default), otherwise preserve all approved targets. No guessed numeric units or audio bit depth substitution. Use discovered H264_NVIDIA and AAC, 48 kHz, source stereo, validate output stereo independently because direct selection was not documented. User authorized existing read-only local MP4 metadata inspection alternatives. Actual rates must be reported where verified; not acceptance thresholds for this POC. No new software installation, downloads or file upload authorized. If no suitable inspector, report unavailable fields UNVERIFIED after render and seek review for any further tool acquisition. Production bitrate standards deferred. Repeat live guards before .13.2; no render was performed in .13.1. The subsequent R07 configuration attempt failed; revised authorization below supersedes configuration method only.

### .13.2 — Configuration attempt and revised authorization (2026-12-24)

R07 Option B attempt: repeated preflight PASS. SetCurrentRenderFormatAndCodec("mp4","H264_NVIDIA") returned true and readback matched. The combined 12-key SetRenderSettings returned false, no rejected field or detailed error; no retries. Separate post-failure getter and filesystem inspection confirmed original project/timeline structure, 900 frames, empty queue, no render in progress, no output; selected format/codec retained. Individual partial setting effects and root cause unknown. No rollback. See [verification results](Verification-Results.md).

User reviewed existing Deliver settings in supplied screenshots, without intentionally changing settings: Custom Export, filename SH-VIDEO-MCP-001-POC-R01; location truncated (not yet verified in full); single clip, entire timeline, inclusive OUT 01:00:29:29, duration 00:00:30:00; Export Video checked, MP4/H.264/NVIDIA, 1920×1080 HD/30 fps, Variable Bitrate (Quality)/Best, estimated 95.0 MB; Export Audio checked, AAC, displayed Constant Bit Rate and Track Data Rate 320 kbps, Same as project, Bus 1 (Stereo). Project Settings > Fairlight displayed audio sample rate 48000. No project settings need change. GUI observation is not output stream evidence; no proof which individual settings were applied by the failed call. Do not assert full native configuration automation succeeded.

User approved retaining this existing visually reviewed configuration and submitting/executing through native MCP with no further SetRenderSettings call. This supersedes the R07 stop for the specific configuration failure only; all new job or validation failures remain stop conditions. Do not repeat SetCurrentRenderFormatAndCodec, SetRenderSettings or SetCurrentRenderMode, alter GUI settings, create presets, change project/timeline, clear queues or overwrite files. Exact bitrate requirements remain deferred under Option B; the GUI values are observed settings, not measured output rates.

### .13.2 revised — Submit and execute one guarded native render

1. Return from Project Settings using Cancel without edits, leave the Deliver page/settings intact. Repeat live documented native getters to verify expected build, correct Local research library/project/timeline identity, 1920×1080/30 fps/900 frames with eight matching clips on two tracks, project 24 fps unchanged, single-clip mode 1, mp4/H264_NVIDIA, empty render queue, no active rendering. Separately confirm output directory exists and target filename absent (no collisions), sufficient storage; capture available read-only host baseline. Stop on any mismatch.
2. Verify the existing complete Deliver destination directory and exact basename (no extension in CustomName) against the approved output. Use a documented read-only native getter if available; otherwise ask the user to read/copy the full existing Location field in the GUI without editing (previous screenshot truncated it). Do not infer from the failed settings call or from presence of the directory alone. Confirm existing visible settings remain as reviewed; request user confirmation if needed, stop on mismatch. Do not call a setter even to test the path. Before any job submission, the complete configured destination must be confirmed; if unavailable, stop for review.
3. Consult documented AddRenderJob, GetRenderJobList, GetRenderJobStatus and StartRendering signatures. Use AddRenderJob exactly once against the existing retained Deliver configuration, check returned ID and independently inspect the job list. Confirm queue delta exactly one, correct ID, output directory/name and applicable available settings. If job information omits required details, use user visual queue inspection to establish destination/settings against previously verified evidence; if any essential mismatch or uncertainty remains, stop with job intact, do not start. Never delete/clear unrelated jobs, submit another job or overwrite output. Recheck file absence and no active render immediately before start.
4. StartRendering only with the explicit new job ID. Check return, poll boundedly using native status until terminal outcome. Report actual status response, progress, elapsed time, error details if present. If return false, timeout or failure, stop and preserve evidence/queue; do not blindly retry. Capture available GPU/encoder and host observations read-only; unavailable metrics UNVERIFIED. Proceed to .13.3 only on successful job completion. No shell rendering or alternate Resolve control; no install/download, upload or host GitHub publication authorized.

### .13.3 — Independent file verification and manual playback

After render reports completed, separately query native job status and confirm original project/timeline structurally unchanged. Ordinary read-only PowerShell verifies expected exact file path, positive size, timestamp and SHA-256. Use a trusted media metadata inspector already installed (e.g. ffprobe if available) to verify stream count, MP4/H.264, 1920×1080, 30 fps/900 frames or equivalent exact video duration, AAC stereo 48 kHz, audio/video durations, and reported bitrates; distinguish target from measured average and allow ordinary AAC/container padding without accepting missing/truncated narration. Use an existing trusted read-only local MP4 metadata alternative when available (including an installed inspector or bounded read-only inspection of container/stream metadata using existing local facilities). Document method, actual fields and limits; Windows file properties alone may not prove every required property. If no suitable inspector or field is available, report UNVERIFIED and request further review; this does not prevent the authorized render, but does prevent claiming complete independent stream verification. No installation, download or upload of file without authorization. Do not use extension/size alone as proof of codec or validity. Record measured values, deviations and tool used. User opens rendered MP4 outside Resolve in an existing player, validates all four scenes, narration, synchronization, legibility and no gaps/truncation; verify access and playback on development workstation (existing RDP playback or separately approved local transfer for direct playback; distinguish the two). Report workload health and GPU evidence only within observed scope. Evidence in Markdown, actual tool responses sanitized, PASS/FAIL/UNVERIFIED, no raw media or execution logs in Git. User acceptance and authorized documentation reconciliation conclude .13; no project deletion, reopen/restore claim, OBS install or production workflow yet.
