# SH-VIDEO-MCP-001 — Verification Results

**R09 · 2026-12-24**  
Evidence was received from user-provided PowerShell output, screenshots and local Codex inventory. This document records observations; repository review did not re-run the host tests.

| ID | Observation | Result |
|---|---|---|
| RES-V01–04 | Studio opens through existing RDP; product/file version 21.2.2.9 | PASS |
| RES-V05–08 | Auto CUDA; NVIDIA RTX 5070 Ti selected; 15.9 GB VRAM; neural engine optimization enabled | PASS (configuration only) |
| RES-V09 | Short native NVIDIA H.264 render | PASS (queue/encoder metadata and output; active utilization trace and sustained performance UNVERIFIED) |
| MCP-V01–05 | ResolveMCP.exe found, 770488 bytes, valid Authenticode Blackmagic publisher; no embedded version reported | PASS / version not supplied |
| AI-V01–07 | Official Store app installed 26.1218.6710.0; local Codex and authenticated project list visible | PASS |
| MCP-V06–13 | Setup discovered Codex and registered signed local executable; original backup user-confirmed; updated file inspected | PASS (backup comparison output not supplied) |
| MCP-V14–19 | Native script returned Untitled Project; prior version response matches executable; no changes reported | REPORTED PASS; visible project match and physical host identity not independently confirmed |
| MCP .8 E01–E12 | 19 tools advertised, six successful read-only tools; version, empty project and status reported | COMPLETE (reported); see inventory |
| .9 | Native MCP status and project getters successful while on separate virtual desktops (user confirmed); Resolve Cut workspace visually observed | PASS (bounded scope; see evidence below) |
| .10 | Disposable project creation and save | PASS — native create/save/list/identity results and user screenshot |
| .10 follow-up | Research library and project working folders | PASS within configuration scope — 13 PASS, 0 FAIL, 1 automated UNVERIFIED |
| .11.1–.11.4 | Directory readiness and approved media | PASS — 11 directories, 9 write/read/cleanup; 3.754 TB free; 4 graphics and 4 narration files transferred, user listening acceptance |
| .11.5–.11.6 | Media preparation and import | PASS — 8/8 hashes, sizes, properties and source paths; 2 bins, save and separate post-save getters |
| .12 | Timeline and combined playback | PASS — 24/24 structural checks, save and post-save getters; user screenshot and playback confirmation |
| .13.1 | Render preflight and native capability discovery | PASS WITH LIMITATIONS — same timeline/source identities, output absent and queue empty; codec discovery passed; bitrate controls and independent metadata inspector limited |
| .13.2 | Config attempt, post-failure preservation, GUI review | SetRenderSettings FALSE; format accepted; project/timeline preservation PASS; visual settings reviewed; revised native job submission authorized |
| .13.2 retry | Native job submission and render | PASS — prior timeout preserved; same destination reselected; minimal guarded 120s submission; one job, explicit-ID start, Complete 100%, 1.735s reported |
| .13.3 | Rendered output and playback | PASS — independent metadata/hash, post-render structure, user confirmed all four scenes synchronized via RDP |
| Overall | SH-VIDEO-MCP-001 | CLOSED — PASS; user accepted 2026-12-24 |

Reported memory configuration: system 127.3 GB; Resolve limit 95.5 GB; Fusion cache limit 71.6 GB, included within Resolve allowance. These are limits not reservations or observed usage. Proposed lower test limits (64/32 GB) were not applied. Actual resource contention and hardware stability remain unverified.

No project modifications, render submissions, unrestricted Python execution, new firewall rules or network MCP bridge were reported during discovery. Authorized project modifications occurred later in .10–.12. The full original capability inventory and user captures are private evidence retained outside the public repository. The reconciled [inventory](MCP-Tool-Inventory.md) includes the reported data and limitations.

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

Overall .10 COMPLETE — PASS within bounded scope. The user approved documentation publication and incremental .11 media preparation/import. At the .10 checkpoint media directory and files were not yet established. The subsequent configuration evidence below supersedes storage proposals; .11.1 filesystem preflight remains. No timeline construction or render authorized.

## .10 follow-up — Research library and storage (2026-12-24)

The user created the directory structure and dedicated local library in the GUI. Screenshot shows both Local Database and SecureHeadway-Research and the empty new library. User confirmed physical location, copied and opened the disposable project, and saved working folder changes. Original project preservation is user-reported; both library registrations verified by native MCP. The initial screenshot of working folders showed the previous proxy/cache/gallery paths; the final ProxyMedia location was subsequently configured as reported by user, with no independent final screenshot. No deletion, unsafe scripting, import, timeline construction or rendering reported.

The reference research root is `E:\VideoProduction\Research\SH-VIDEO-MCP-001` (user-selected, not a customer requirement). The dedicated local library `SecureHeadway-Research` resides in `ProjectLibrary` under that root (user-confirmed physical location). The original `Local Database` remains registered; the original project was preserved by copying rather than moving. All further research operates on the copy in `SecureHeadway-Research` only. The project-relative folders are under `SH-VIDEO-MCP-001-POC`.

Initial native inspection: **14 PASS, 0 FAIL, 1 UNVERIFIED**. Library and project list entry, recursive empty media pool and exact media path verified; cache/gallery returned prior configured values. The inspected ProjectSettings declaration and live snapshot returned proxy mode and resolution keys only, not the proxy directory. After GUI changes, final read-only native inspection: **13 PASS, 0 FAIL, 1 UNVERIFIED** (proxy excluded from automated scope).

| Final criterion | Observed result |
|---|---|
| Status | Running (21.2.2) — PASS |
| Application build | 21.2.2.9 — PASS |
| Current library and type | SecureHeadway-Research, Local — 2 PASS |
| Active project | SH-VIDEO-MCP-001-POC — PASS |
| Timeline, recursive clip and bin counts | 0, 0, 0 — 3 PASS |
| Both libraries registered | SecureHeadway-Research and Local Database — 2 PASS |
| projectMediaLocation | E:\VideoProduction\Research\SH-VIDEO-MCP-001\SH-VIDEO-MCP-001-POC\ResolveMedia — exact match PASS |
| perfCacheClipsLocation | E:\VideoProduction\Research\SH-VIDEO-MCP-001\SH-VIDEO-MCP-001-POC\CacheClip — exact match PASS |
| colorGalleryStillsLocation | E:\VideoProduction\Research\SH-VIDEO-MCP-001\SH-VIDEO-MCP-001-POC\Gallery — exact match PASS |
| Proxy generation location | GUI-configured ProxyMedia — UNVERIFIED via MCP; final path not independently observed |

Final tools: native `get_resolve_status` and `run_script` only. Reported response (project storage path fields use the reference environment; no user identifiers or raw screenshots):

```json
{
  "result": {
    "version": "21.2.2.9",
    "library": {
      "ProjectLibraryType": "Local",
      "ProjectLibraryName": "SecureHeadway-Research"
    },
    "registered_matches": [
      "SecureHeadway-Research",
      "Local Database"
    ],
    "active": "SH-VIDEO-MCP-001-POC",
    "timelines": 0,
    "clips": 0,
    "bins": 0,
    "settings": {
      "projectMediaLocation": "E:\\VideoProduction\\Research\\SH-VIDEO-MCP-001\\SH-VIDEO-MCP-001-POC\\ResolveMedia",
      "perfCacheClipsLocation": "E:\\VideoProduction\\Research\\SH-VIDEO-MCP-001\\SH-VIDEO-MCP-001-POC\\CacheClip",
      "colorGalleryStillsLocation": "E:\\VideoProduction\\Research\\SH-VIDEO-MCP-001\\SH-VIDEO-MCP-001-POC\\Gallery"
    },
    "exact_matches": {
      "projectMediaLocation": true,
      "perfCacheClipsLocation": true,
      "colorGalleryStillsLocation": true
    }
  }
}
```

Configuration verification only: the local client did not test physical directory existence, available capacity, write access, project backup/restore, actual proxy/cache generation or rendering. No claim of full application-level isolation. User approved reconciliation/publication and proceeding to .11 on 2026-12-24. At this checkpoint .11 preflight and media import had not begun; subsequent .11 evidence follows.

## .11.1 — Directory readiness (2026-12-24)

Authorized local PowerShell verified 11/11 required directories, 9/9 media/output write/read tests and 9/9 cleanup checks, zero remaining temporary files, exit code 0. Unique GUID names with CreateNew, one byte written/flushed/read back, DeleteOnClose and absence verification. ProjectLibrary excluded from writes, Evidence existence only. 3,754,220,040,192 of 4,000,768,323,584 bytes available (93.84%, decimal 3.754 TB). Tests establish executing user's filesystem access, not Resolve background-process writes. No unrelated directory or asset modifications.

## .11.2–.11.4 — Storyboard and generated assets (2026-12-24)

Approved research storyboard: **Secure Headway — AI-Assisted Video Production**. Four static original 1080p graphics, provisional navy/cyan/Inter styling (not approved brand identity), one AI-generated English narrator, no background music or real infrastructure data. User approved storyboard and subsequently accepted narration by listening. The original narration manifest's pending listening-review flag is historical; preserve it and record user acceptance separately. 

| Scene | Visual | Narration (approved script) | Duration | Offset (frames at 30 fps) |
|---|---|---|---:|---:|
| S01 | Introduction | Welcome to Secure Headway's AI-assisted video production research. | 5 s | 0 |
| S02 | Architecture | Using ChatGPT and Codex, we connect to DaVinci Resolve Studio through its native Model Context Protocol integration. | 10 s | 150 |
| S03 | Workflow | Our process combines media preparation, timeline assembly, rendering and output verification. | 10 s | 450 |
| S04 | Conclusion | Secure Headway. Technical education and training. | 5 s | 750 |

Asset packages R01 contained PNG RGB/sRGB 1920×1080 and 48 kHz/16-bit/stereo PCM WAV. Narration generated as one 30-second take, +6 dB gain and split at quiet scene boundaries; no independent auditory review by the generating assistant. User accepted voice and delivery. On host, all eight source file sizes, SHA-256 values, technical properties and native Resolve source paths matched, as reported below. Files retained outside Git.

Screenshots show four PNG files and manifest in Visuals, four WAV files and manifest in Narration. Original R01 manifests archived locally; the audio manifest says listening review pending at creation, but user separately listened and replied that it was fine. This supersedes pending review for user acceptance, not a comprehensive independent speech transcription test. No approved corporate logo or final brand style. No music, no actual infrastructure details. 

## .11.5–.11.6 — Native media import and verification (2026-12-24)

Source report supplied by the user as Markdown. Host read-only PowerShell compared the two R01 manifests with actual files: 8/8 SHA-256, exact size and file property checks; 4 PNG RGB/sRGB 1920×1080; 4 PCM WAV 48 kHz, 16-bit, two channels, 5/10/10/5 seconds, 30 seconds total. Expected SHA-256 below from the generated manifests; supplied host report confirms matches (did not return raw computed hash values). Combined size 6,178,012 bytes.

| File | Bytes | Expected SHA-256 (manifest) | Host match |
|---|---:|---|---|
| SH-VIDEO-MCP-001-S01-Introduction.png | 107127 | `0dc6ee73263a983f4308b01093cc0569bfb8d0d8442f484a5b36b4ce81d5d6d3` | PASS |
| SH-VIDEO-MCP-001-S02-Architecture.png | 111468 | `d83dc04ae680b23ae46b51aaf055fe7f6d8015e5d743b5533a4e9a59d76450f1` | PASS |
| SH-VIDEO-MCP-001-S03-Workflow.png | 110374 | `9cd50041f4c2fe7d17d9228dd710cf8a8e7f6ca2ba912286cd5b84102f5b9a3b` | PASS |
| SH-VIDEO-MCP-001-S04-Conclusion.png | 88867 | `d1567f8234cf680ba75feebf8018f570f5ea43286992f5531466c16425530ea5` | PASS |
| SH-VIDEO-MCP-001-S01-Introduction-Narration.wav | 960044 | `4edbed0cf2615d4106b494dd39c244b29fdd97bffc5794f4c8fcafc44d55de4f` | PASS |
| SH-VIDEO-MCP-001-S02-Architecture-Narration.wav | 1920044 | `f0a0fc369c42cd6d27aaa30fc94e059e4da746476272a72a0c9c0955b74944bb` | PASS |
| SH-VIDEO-MCP-001-S03-Workflow-Narration.wav | 1920044 | `3b449a45b3abfb735d15bbf30d01509239518233d9af83b982d4a2a7c68e18a0` | PASS |
| SH-VIDEO-MCP-001-S04-Conclusion-Narration.wav | 960044 | `9079aed9d46fe218d77fe4b736636b29a5f48692c5da06daf9fbd40b3515ac8d` | PASS |

Native preflight returned running/21.2.2 and build 21.2.2.9, Local/SecureHeadway-Research, SH-VIDEO-MCP-001-POC, 0 timelines/clips/bins. Created Visuals and Narration only, selected each by identity, imported explicit four-file path lists from E:\VideoProduction\Research\SH-VIDEO-MCP-001\SH-VIDEO-MCP-001-POC\Assets. Source path comparisons used GetClipProperty("File Path"); no wildcard, JSON, ZIP or other source imports.

Actual reported import response:
```json
{"result":{"Visuals":{"created":true,"selected":true,"returned":4,"matched":true},"Narration":{"created":true,"selected":true,"returned":4,"matched":true}}}
```

Actual reported verification/save and separate post-save read-only response (identical fields except save/verified flag):
```json
{"result":{"version":"21.2.2.9","library":{"ProjectLibraryType":"Local","ProjectLibraryName":"SecureHeadway-Research"},"project":"SH-VIDEO-MCP-001-POC","timelines":0,"root_clips":0,"bins":2,"nested":0,"counts":{"Visuals":4,"Narration":4},"exact_paths":{"Visuals":true,"Narration":true},"saved":true}}
```

```json
{"result":{"version":"21.2.2.9","library":{"ProjectLibraryType":"Local","ProjectLibraryName":"SecureHeadway-Research"},"project":"SH-VIDEO-MCP-001-POC","timelines":0,"root_clips":0,"bins":2,"nested":0,"counts":{"Visuals":4,"Narration":4},"exact_paths":{"Visuals":true,"Narration":true},"verified":true}}
```

Tools: native get_resolve_status, search_scripting_api, get_scripting_api, get_docs, run_script. Four script invocations: read-only preflight, authorized bin/import, separate getter verification and conditional save, separate post-save getter. Source check via read-only PowerShell only; no unsafe script, library switch, timeline setting change, render or unrelated modification reported. 8/8 source integrity and 8/8 exact Resolve paths, 2/2 bins, save and post-save PASS, 0 unexpected errors. Resolve-decoded appearance, actual timeline playback, independently computed checksum inside Resolve, restart/reopen persistence and rendering remain not tested. User approved cumulative publication and .12 timeline assembly on 2026-12-24. No actual .12 timeline created yet in the supplied evidence.


## .12 — Native timeline assembly and playback (2026-12-24)

User-supplied local Codex Markdown report: 13/13 preflight conditions and 24/24 independent structural acceptance checks passed, zero failed. Five native MCP tools: get_resolve_status, get_docs, get_scripting_api, search_scripting_api and run_script. Seven sandboxed script invocations: preflight, project settings read, creation/configuration, eight sequential placements with checks, separate getter inspection, guarded save and separate post-save getter inspection. No unsafe scripting, source modifications, extra media, project library switch, deletion, extra effects, transitions or music, render or GitHub publication reported. Raw report and screenshots remain private.

Native CreateEmptyTimeline created exactly one timeline. Timeline.SetSettings applied {"useCustomSettings":"1","timelineFrameRate":"30"} while empty; returned true. Resolution 1920×1080 unchanged; project default 24 fps preserved. Start timecode remained 01:00:00:00; absolute start frame changed from 86400 to 108000 at 30 fps. Native AppendToTimeline used explicit source ranges (exclusive source end), recordFrame, trackIndex, and mediaType 1 (video) / 2 (audio). A documented guarded SetEnd fallback for still duration was included; individual invocation not logged. No default still duration assumed.

| Scene | V1 and A1 start-relative frame | Absolute start | Exclusive end | Duration frames | Source identities |
|---|---:|---:|---:|---:|---|
| S01 | 0 | 108000 | 108150 | 150 | 2/2 matched |
| S02 | 150 | 108150 | 108450 | 300 | 2/2 matched |
| S03 | 450 | 108450 | 108750 | 300 | 2/2 matched |
| S04 | 750 | 108750 | 108900 | 150 | 2/2 matched |

Separate getter verification and post-save inspection returned the following (same fields both times):

```json
{"result":{"pass_all":true,"configuration":["SH-VIDEO-MCP-001-POC-T01",108000,"01:00:00:00","1920","1080",30.0,1,1,0],"tracks":[[4,900.0],[4,900.0]],"end":108900,"project_fps":24.0,"library":{"ProjectLibraryType":"Local","ProjectLibraryName":"SecureHeadway-Research"},"project":"SH-VIDEO-MCP-001-POC","timelines":1}}
```

Guarded ProjectManager.SaveProject returned {"result":{"saved":true}}. The screenshot independently corroborated active project/timeline, two named media bins, four video items, four aligned audio items with waveforms, closing scene and end timecode 01:00:30:00. The screenshot does not establish actual audio routing or project reopen persistence.

### .12 playback and remote audio observation

| Check | Result |
|---|---|
| Edge audio on host redirected to development workstation | PASS — user reported |
| Resolve I/O Engine / output device | Screenshot: System Audio / Remote Audio |
| Automatic speaker configuration | Screenshot: enabled |
| Playback processing buffer | Screenshot: Auto, 10.0 ms |
| Resolve narration playback after saving preferences and Fairlight test | PASS — user reported |
| Combined video/narration in Cinema Viewer | PASS — user confirmed everything working after playback instructions |
| Exact initial error and cause | UNVERIFIED — no error text supplied; saving preferences may have applied settings |
| Objective loudness, pronunciation transcription and frame-level perceptual sync | NOT TESTED quantitatively; qualitative user acceptance only |
| Persistence following project reopen / restart | NOT TESTED |

No change to RDP settings or Windows audio configuration reported. No claim of independent listening by the repository reviewer. .12 COMPLETE — PASS within structural and user-playback scope. User authorized reconciliation/publication and .13 render and verification on 2026-12-24. No actual render job or MP4 evidence yet. The output remains pending.


## .13.1 — Render preflight, discovery and Option B decision (2026-12-24)

Source: user-supplied local Codex Markdown report; no host test repeated by the repository reviewer. R06 runbook retrieved with blob SHA eebf12c17ec73362cd6eeb4a3f2c1cd2f98ff517. Preflight returned build 21.2.2.9, Local/SecureHeadway-Research, SH-VIDEO-MCP-001-POC, one matching timeline SH-VIDEO-MCP-001-POC-T01, same identity, project default 24 fps, timeline 1920×1080/30 fps, start 108000/end exclusive 108900, two bins/four clips each, eight exact paths and source identities, four contiguous clips each on V1/A1, no gaps/overlaps, stereo source audio track, empty render queue and no active rendering. Output directory exists, filename absent, no collisions, 3,754,207,526,912 bytes free. No project or render writes performed.

```json
{"result":{"pass_all":true,"configuration":["SH-VIDEO-MCP-001-POC-T01",108000,"01:00:00:00","1920","1080",30.0,1,1,0],"tracks":[[4,900.0],[4,900.0]],"end":108900,"project_fps":24.0,"library":{"ProjectLibraryType":"Local","ProjectLibraryName":"SecureHeadway-Research"},"project":"SH-VIDEO-MCP-001-POC","timelines":1,"ready":true,"jobs":0,"running":false,"bins":{"Visuals":4,"Narration":4},"version":"21.2.2.9"}}
```

GPU baseline: NVIDIA GeForce RTX 5070 Ti, 0% GPU utilization, 0% encoder utilization, 1893/16303 MiB GPU memory, 24 logical processors. CPU/memory utilization unavailable via attempted CIM access. No render-time measurement; not encoder execution evidence.

| Capability | Observed result | Classification |
|---|---|---|
| MP4 and H.264 | mp4 / H264 / H264_NVIDIA among returned options | DISCOVERED LIVE |
| AAC | aac (FLAC also enumerated) | DISCOVERED LIVE |
| Resolution | GetRenderResolutions returned 1920×1080 | PASS availability |
| Single clip/full timeline | Mode 1, SelectAllFrames documented | DOCUMENTED; mode getter 1 |
| Current format/codec | unknown / empty | OBSERVED before writes |
| VideoQuality | 0 automatic, positive integer bitrate, named quality levels; numeric bitrate units unspecified | DOCUMENTED automatic; numeric units UNVERIFIED |
| Audio bitrate | No equivalent AAC rate field in inspected RenderSettings/RenderJobInfo | NOT SUPPORTED IN INSPECTED SCOPE |
| Explicit stereo output selection | No documented setting identified; source track stereo | UNVERIFIED output |
| Job submission and explicit-ID start | AddRenderJob, StartRendering(jobIds), GetRenderJobStatus | DOCUMENTED only |
| Independent inspection | ffprobe/MediaInfo absent in searched locations, ffmpeg absent on PATH | UNVERIFIED availability elsewhere |

Native tools: get_resolve_status, get_docs, get_scripting_api, search_scripting_api, run_script (getter only); ordinary read-only PowerShell and NVIDIA baseline inspection. No render settings changed, no job created, no MP4, no installation or GitHub writes from host. Pause enforced R06 control against undocumented bitrate units; not a rendering failure.

User approved Option B: research-only automatic video quality (documented VideoQuality=0) and native default AAC bitrate, replacing the earlier 15 Mbps/320 kbps targets. Retain MP4/H264_NVIDIA, 1920×1080, 30 fps/900 frames, AAC stereo at 48 kHz, one guarded native job and independent file review. Existing read-only local metadata alternatives authorized; no software download/install or upload. Actual rate/channel data must be measured if possible; unknown fields remain UNVERIFIED. Final production targets deferred. .13.1 COMPLETE WITH LIMITATIONS; .13.2 authorized and pending; no render or MP4 generated yet.


## .13.2 — Option B configuration attempt, visual review and revised approach (2026-12-24)

Source: user-supplied local Codex Markdown report and subsequent Deliver/Fairlight screenshots. R07 blob SHA 59def30845cfef21d649cde7463312fe0cd5b3fc retrieved. Repeated preflight PASS: same original timeline identity, 1920×1080/30 fps/900 frames, project 24 fps, four visual and four narration clips, stereo source, empty queue/no active render, output directory exists/filename absent, 3,754,207,526,912 bytes free. Baseline NVIDIA RTX 5070 Ti 0% GPU/encoder utilization, 1829/16303 MiB used, PowerShell 7.7.0; ffprobe not on PATH. No render-time GPU evidence.

Native selected format and codec: SetCurrentRenderFormatAndCodec("mp4","H264_NVIDIA") returned true; readback matched. Submitted combined 12 settings: SelectAllFrames=true, TargetDir=approved Rendered folder, CustomName=SH-VIDEO-MCP-001-POC-R01, ReplaceExistingFilesInPlace=false, ExportVideo=true, ExportAudio=true, FormatWidth=1920, FormatHeight=1080, FrameRate=30.0, VideoQuality=0, AudioCodec=aac, AudioSampleRate=48000. Native response:

```json
{"result":{"ready":true,"format":true,"settings":false,"readback":{"format":"mp4","codec":"H264_NVIDIA"},"mode":1}}
```

SetRenderSettings returned false; no specific rejected key or error supplied. No individual retry, rollback, job creation or start. Subsequent separate native getters and filesystem inspection verified original timeline/project structure, exact clip coverage, empty queue, rendering false, no output collision, selected format/codec retained. Individual partial effects and exact root cause UNVERIFIED. No other project, timeline or source edits reported. Tools: get_resolve_status and run_script plus read-only PowerShell/NVIDIA queries. No unrestricted script or host GitHub publication.

| Visual inspection (user screenshots) | Observed value |
|---|---|
| Deliver preset / basename | Custom Export / SH-VIDEO-MCP-001-POC-R01 |
| Location | Truncated; complete configured directory UNVERIFIED |
| Render mode / range | Single clip / Entire Timeline; IN 01:00:00:00, inclusive OUT 01:00:29:29, duration 00:00:30:00 |
| Export Video / format / codec / encoder | Checked / MP4 / H.264 / NVIDIA |
| Video size / frame rate | 1920×1080 HD / 30 |
| Rate control / quality | Variable Bitrate (Quality) / Best |
| Estimated size | 95.0 MB (estimate only) |
| Export Audio / codec | Checked / AAC |
| Audio strategy / track data rate | Constant Bit Rate displayed / 320 kb/s |
| Sample Rate / output track | Same as project / Bus 1 (Stereo) |
| Fairlight project audio sample rate | 48000 Hz displayed |
| Render queue | Empty |

GUI observations corroborate usable-looking settings, but do not establish which keys the failed call applied or whether the job can be submitted. Exact destination remains to be verified in full; observed audio rate and quality are not measured stream properties. User authorized retaining existing settings and using native AddRenderJob and explicit-ID StartRendering after guarded verification of full output path and queue. No retry of failed SetRenderSettings, no changes to existing settings, no job or MP4 yet. Full native settings automation remains unresolved; .13.2 revised approach authorized. Actual render and independent metadata/playback review pending.


## .13.2–.13.3 — Successful native render, file verification and acceptance (2026-12-24)

Sources: user-provided local Codex timeout and successful execution Markdown reports and direct user confirmations. The repository reviewer did not re-execute the host operations or inspect the actual MP4 bytes. Raw reports/screenshots retained privately. R08 full destination was confirmed exactly, unchanged reviewed video/audio configuration, native and filesystem preflight PASS. First guarded submission script returned `Script timed out after 15s`; actual arrival at AddRenderJob unknown. Two separate getter inspections confirmed queue empty/no active rendering, original timeline structure intact and no file created. User reported path inaccessible error and closed the dialog (exact text not captured). User subsequently selected the same Rendered directory via Resolve Browse and said it was accepted. No permission or directory modifications reported. Successful retry used a smaller guarded submission script, comprehensive separate preflight and 120s documented timeout instead of 15s (max 600s reported). This sequence establishes recovery, not which change caused success; earlier combined SetRenderSettings failure remains unresolved.

### Native render evidence

| Check | Actual reported result |
|---|---|
| Preflight | PASS: same original project/library/timeline identity, 1920×1080/30fps/900 frames, project default 24fps, eight exact source identities/paths, stereo source, full continuity, no active render, empty queue, absent output |
| AddRenderJob | Valid ID returned, one retry after timeout; no extra job or settings setter |
| Separate GetRenderJobList | 0→1; matching ID, destination, output basename, timeline and mode Single clip; MarkIn 108000, MarkOut inclusive 108899; 900 frames; 1920×1080/30; both exports true, MP4/H.264 NVIDIA, aac/48000 Hz, square pixels; no remote workstation |
| StartRendering | Explicit returned ID only; true |
| GetRenderJobStatus | Complete, 100%, 1735 ms |
| Post-render readback | Same job complete, queue count 1, rendering false, original library/project/timeline/8 sources and frame coverage preserved |

Reported status response (job identifiers retained privately):
```json
{"result":{"JobStatus":"Complete","CompletionPercentage":100,"TimeTakenToRenderInMs":1735}}
```

Native elapsed 1.735 s, approximately 17.29× programme real time, 518.7 frames/s for this static-graphic sample; excludes MCP overhead and is not a sustained performance benchmark. GPU baseline 0% utilization and encoder, memory 1829/16303 MiB; completion 0%/0%, 1880/16303 MiB. Encoder selected and queued and identifier in MP4 reported NVIDIA, but no active NVENC/peak GPU/CPU utilization or continuous VM workload health trace; UNVERIFIED. Available E: storage 3.754 TB reported. No install/download, unsafe scripting, output overwrite, source edits, project/library switch, unrelated jobs or host GitHub publication reported.

### Independent output metadata evidence

Output: `E:\VideoProduction\Research\SH-VIDEO-MCP-001\SH-VIDEO-MCP-001-POC\Rendered\SH-VIDEO-MCP-001-POC-R01.mp4` (reference local path; media not in Git). Size 5,735,353 bytes (5.735 MB / 5.47 MiB); last modified 2026-12-24T19:04:16.9616872Z. SHA-256 `CDBE3DD7305774639DC4BEA504B0C378E7104B3F53886C7FA2E1752AB4A8C972` (host Get-FileHash; not rehashed by repository reviewer).

ffprobe unavailable on PATH; authorized existing PowerShell/.NET bounded read-only ISO BMFF parsing examined ftyp, mvhd, trak, mdhd, hdlr, stsd, stts, stsz, elst, avcC, esds, btrt. Separate from native queue; not a full decoder-based inspection. Selected raw field evidence from report is sufficient to document reported metadata, not independently reproduce parser execution.

| Field | Reported value |
|---|---|
| Container | ISO BMFF/MP4, major brand isom, movie timescale 15360 duration 460800 = 30.000s |
| Streams | 1 vide/avc1, 1 soun/mp4a, 1 auxiliary tmcd metadata; no extra AV stream |
| Video | AVC/H.264 High level 4.0, NVIDIA identifier, 1920×1080, 16:9, 900 timed samples of 512 ticks at timescale 15360 = 30fps, 30.000s |
| Video payload/average rate | 4,515,481 bytes, 1,204,128.27 bits/s (~1.204 Mbps) |
| Audio | AAC-LC, 2 channels stereo, 48000 Hz; 1407 × 1024 samples = 1,440,768; encoded duration 30.016s, consistent with 16ms AAC padding; movie duration 30.000s |
| Audio payload/average rate | 1,200,640 bytes; 320,000 bits/s, declared 320 kbps |
| File average bitrate | ~1.529 Mbps including container; 95.0 MB GUI estimate not actual |

Option B allowed actual video bitrate to differ from original 15 Mbps; user accepted quality of this POC. AAC measured 320 kbps despite omitted native bitrate setter, not proof of API support. Lower video rate plausible for static slides, not production rate prescription. File metadata independent of Resolve, no full per-frame decode. Hash is integrity baseline, not independent provenance.

### Manual acceptance and closure

User stated rendered MP4 played and confirmed “all 4 played insync with presentation and was on RDP when I played it”. Playback outside Resolve via existing RDP session accepted; all four scenes with synchronized audible narration. Direct local playback on development workstation not tested; no separately measured loudness, detailed frame decode, formal legibility/gap checklist or player name reported. User approved successful proof of concept closure 2026-12-24. **SH-VIDEO-MCP-001 CLOSED — PASS within bounded functional scope.** Preserve the completed job, sources and output locally. No media upload/publication, further render, project changes or additional software installation authorized. SH-VIDEO-REC-001 planning follows. Open limitations: fully native settings configuration, earlier error/timeout causes, live encoder utilization/sustained stability, continuous workloads, project reopen/restore, physical host identity authentication, proxy directory API and RDP-disconnect behavior; these are not represented as passed.
