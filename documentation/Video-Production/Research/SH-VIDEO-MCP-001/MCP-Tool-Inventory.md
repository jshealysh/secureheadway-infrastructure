# Native DaVinci Resolve MCP capability inventory

**Secure Headway · SH-VIDEO-MCP-001.8**  
**Target** Locally registered `davinci_resolve` server · DaVinci Resolve Studio 21.2.2 (build 9; executable version 21.2.2.9)  
**Scope** Initial read-only discovery and subsequent bounded project creation/save, storage, media import, timeline assembly and guarded native render in the local Codex conversation

**Revision:** R08 · 2026-12-24 · Updated with .10 method results, library/storage getters, .11 bin/import, .12 timeline verification, .13 render discovery, configuration attempt and successful submission/render; initially reconciled from the locally generated inventory. Original source SHA-256: `9c9e4d9c3beca3e52d1a44938ea48e656c51feb5eb616ceb1aae16c6370f7b41`. The original remains in local/user storage; this public edition summarizes vendor descriptions and retains tool names, parameter types, method identifiers and reported observations. Evidence was supplied by the local Codex session; the repository reviewer did not independently repeat the MCP calls.

## Findings

The conversation exposed **19 native MCP tools**. Six returned successful read-only results during this activity. The server provides searchable developer documentation and a Python interface to Resolve, Fusion and UI APIs. Six of 19 tools were exercised; the remaining 13 were discovered, not tested. The scripting interface reaches project deletion, media replacement, timeline editing and rendering even inside the Python sandbox.

At discovery, the active project contained no timelines or media. During .10, a new disposable project was created and saved, with no timelines or media. Subsequent .11–.12 verified media import and timeline assembly; .13 verified guarded native job submission and explicit-ID render using retained GUI-reviewed configuration. Full automated delivery settings, backup and recovery remain untested or unresolved. The connection establishes access to the registered instance. Host identity on Hyper-V was not independently authenticated.

- [Evidence and environment](#evidence-and-environment)
- [Native tool register](#native-tool-register)
- [Scripting capabilities](#scripting-capabilities)
- [Limits and outstanding verification](#limits-and-outstanding-verification)
- [Operational controls](#operational-controls)
- [Native parameter reference](#native-parameter-reference)
- [Resolve method index](#resolve-method-index)

## Evidence and environment

| Classification | Interpretation |
|---|---|
| VERIFIED | An authorized call returned supporting evidence. Applies only to the tested operation; .8 was read-only and .10 included bounded creation/save. |
| DOCUMENTED | The native documentation or API stub describes the capability. |
| DISCOVERED | The server advertised the tool. Its execution was not tested. |
| NOT AVAILABLE IN INSPECTED SCOPE | Explicitly unsupported or absent within the stated inspection scope. Absence does not exclude other workflows. |

| Evidence | Native source | Observation |
|---|---|---|
| E01 | Registered tool descriptions and schemas | 19 names, purposes, parameters and declared behaviour |
| E02 | `get_resolve_status` | Running, version 21.2.2 |
| E03 | `get_whats_new` since 21.2.1 | Release entry for 21.2.2 |
| E04 | `get_docs` with default SKILLS.md | Eleven workflow sections |
| E05 | `get_docs` with README.md | Settings, deprecations and unsupported export formats |
| E06 | `get_scripting_api` Resolve outline | 89 types and functions, 174 KiB |
| E07 | Resolve class declarations | Method index reproduced below |
| E08 | Fusion outline and Fairlight declaration | Outline reported 73 types/functions and 80 KiB; a separate filtered response reported 77 top-level definitions. These counts are retained as observations of different responses, not treated as a consistent total. Recount using the same scope if needed. |
| E09 | UI outline | 23 types and functions, 61 KiB |
| E10 | `search_scripting_api` | ArchiveProject, Backup, Subtitle, Caption, Fairlight and AddTool searches |
| E11 | `run_script` getter inspection | Build, project name, timeline count, current timeline presence, media pool presence and job count |
| E12 | `run_script` getter inspection | Page, root media contents, rendering state, Studio licence, presets and format count |

### Verified live results

E02 returned `{"running": true, "version": "21.2.2"}`.

E11 returned the following values in the order listed in the evidence table.

```json
{"result": ["21.2.2.9", "Untitled Project", 0, false, true, 0]}
```

E12 returned the following application and project state.

```json
{"result": {"page": "cut", "root_clips": 0, "bins": 0, "rendering": false, "studio": true, "fairlight_presets": 0, "formats": 23}}
```

Zero Fairlight presets describes this session. It does not establish lack of Fairlight support. The 23 reported render formats were enumerated without testing encoding.

### Documentation coverage

E04 listed project creation or replacement, media import, timeline assembly, transcription, transcript editing, silence removal, timeline settings, highlight assembly, multi-master rendering, timeline summaries and camera-based bin organisation. Only the recipe index was checked. E01 also advertised DCTLReadme.txt, FusionTools.md and FusionToolReference.md.

### Subsequent verification — SH-VIDEO-MCP-001.10 (E13)

Native `get_resolve_status`, documentation and search tools, and sandboxed `run_script` were used. Creation/save operated only on the authorized disposable project. Unique identity matched; save returned true; folder listing included the new project; media and timeline counts were zero. User screenshot corroborated title and empty workspace. Full reported evidence: [Verification-Results.md](Verification-Results.md). The number of directly exercised MCP tools remains six of 19; no additional direct tool was exercised.

| Method | Classification and observed result |
|---|---|
| ProjectManager.GetCurrentProjectLibrary | VERIFIED — local library |
| ProjectManager.GetProjectLibraryList | VERIFIED — target registered |
| ProjectManager.GetProjectListInCurrentFolder | VERIFIED — no collision, then new project listed |
| ProjectManager.CreateProject | VERIFIED — authorized project object returned |
| ProjectManager.GetCurrentProject | VERIFIED — active project returned |
| Project.GetUniqueId | VERIFIED — matching identities |
| ProjectManager.SaveProject | VERIFIED — true |
| Project.GetTimelineCount | VERIFIED — zero |
| Folder.GetClipList | VERIFIED — empty |
| Folder.GetSubFolderList | VERIFIED — empty |
| Project.GetPhotoAlbumCount | VERIFIED — zero |

**Limitation:** No unsaved-state detection method was found in the searched native scripting declarations. Empty media and timelines do not establish unsaved status. Stop for user confirmation before changing projects if existing work cannot be protected; this control was successfully exercised in .10. Persistence evidence is save plus listing, not reopen or restore verification.

### Subsequent verification — research library and storage (E14–E15)

The user created a separate local project library and copied the disposable project using Resolve's GUI. Read-only native tools (already exercised in earlier phases) confirmed continued connectivity and the active copy. `ProjectManager.GetCurrentProjectLibrary`, `GetProjectLibraryList`, `GetCurrentProject` and `GetProjectListInCurrentFolder` returned the expected library and project; recursive media pool inspection yielded zero clips and bins. `Project.GetSettings()` produced `projectMediaLocation`, `perfCacheClipsLocation` and `colorGalleryStillsLocation`; final exact-path comparisons all returned true. The proxy directory was not exposed in the inspected ProjectSettings declaration or live snapshot (only `perfProxyMediaMode`, `perfProxyResolutionRatio`); it was set by the user in the GUI, not independently retrieved at the final location. No inference, configuration write via MCP or alternative mechanism. 14 PASS/0 FAIL/1 UNVERIFIED in initial verification; 13 PASS/0 FAIL/1 UNVERIFIED in final verification. These are configuration observations, not filesystem tests. See [Verification-Results.md](Verification-Results.md). Direct tool count remains six exercised of 19.

### Subsequent verification — media preparation/import (E16)

Five already exercised native tools (status, search/API/docs, sandboxed run_script) supported .11.5–.11.6. Verified methods: MediaPool.GetRootFolder, Folder.GetSubFolderList, MediaPool.AddSubFolder, SetCurrentFolder, GetCurrentFolder, Folder.GetUniqueId, MediaPool.ImportMedia (explicit file list), Folder.GetClipList, MediaPoolItem.GetClipProperty("File Path"), ProjectManager.SaveProject. Created/selected two bins, four returned items per bin, exact source paths; separate pre-save and post-save getter inspections matched. No timelines created, decoded image/audio playback or reopen tested. Read-only PowerShell was separately authorized for source file properties/checksums; not an MCP substitute. Direct tool count remains six of 19. See [Verification-Results.md](Verification-Results.md).

### Subsequent verification — timeline assembly (E17)

Five previously exercised native tools (status, docs, API, search and sandboxed run_script) supported .12. Seven script invocations: read-only preflight, project settings inspection, create/configure timeline, eight guarded placements, independent getter inspection, guarded save, separate post-save getters. Verified `MediaPool.CreateEmptyTimeline`, `Timeline.SetSettings` (custom settings, timelineFrameRate), `GetSettings`, `GetStartFrame`, `GetEndFrame`, `GetStartTimecode`, `GetTrackCount`, `GetItemListInTrack`, `GetUniqueId`, `MediaPool.AppendToTimeline` with explicit source ranges, record frame, track index and media type, `TimelineItem.GetStart`, `GetEnd`, `GetDuration`, `GetMediaPoolItem`, `MediaPoolItem.GetUniqueId`, and `ProjectManager.SaveProject`. The guarded still-duration `TimelineItem.SetEnd` fallback was included but individual execution was not logged; `Timeline.AddTrack` documented but unnecessary. 24/24 structural checks, exact 900-frame coverage on V1/A1, save true and separate post-save getters passed. Project default 24 fps unchanged; timeline 30 fps. User subsequently confirmed visual/audio playback, not a separate MCP playback call. The direct tool count remains six exercised of 19. Rendering is documented, not exercised; inspect installed render settings and codec/mode declarations in .13. See [Verification-Results.md](Verification-Results.md).

### Subsequent verification — render preflight (E18)

Five previously exercised native tools (status, docs, API, search and sandboxed run_script) were used with getter-only Resolve operations. Verified getters: GetRenderFormats, GetRenderCodecs("mp4"), GetAudioRenderFormats, GetAudioRenderCodecs("mp4"), GetRenderResolutions("mp4", "H264_NVIDIA"), GetCurrentRenderFormatAndCodec (unknown/empty), GetCurrentRenderMode (1), GetRenderJobList (empty), IsRenderingInProgress (false), GetTrackSubType("audio", 1) (stereo). Live identifiers mp4, H264_NVIDIA, aac and 1920×1080 were discovered. `VideoQuality=0` is documented automatic; numeric bitrate units unverified. No AAC bitrate or explicit output channel setting found in inspected native declarations; no conclusion about GUI support. SetRenderSettings, AddRenderJob and StartRendering remain documented, not exercised. User approved research-only automatic video quality and native AAC bitrate defaults (Option B); direct tool count remains six of 19. No render job or output yet. See [Verification-Results.md](Verification-Results.md).

### Subsequent verification — render configuration attempt (E19)

Native get_resolve_status and run_script used. SetCurrentRenderFormatAndCodec("mp4", "H264_NVIDIA") returned true; subsequent GetCurrentRenderFormatAndCodec confirmed selection. SetRenderSettings with combined 12 documented keys returned false. No field-level error; individual partial effects, exact cause and reliable full configuration automation remain UNVERIFIED. No retries, AddRenderJob, StartRendering or output. Subsequent read-only getters confirmed original timeline/project and empty queue, format selection retained. User supplied Deliver/Fairlight screenshots: MP4/H.264/NVIDIA, quality-based VBR Best, AAC 320 kbps, 48 kHz inherited from verified project, Bus 1 stereo. Full configured output location was truncated. GUI observations are not proof of individual API setting success. User authorized retaining settings and native job submission/start after exact path and queue verification; no repeated setter call. Direct exercised MCP tool count remains six of 19. See [Verification-Results.md](Verification-Results.md).

### Subsequent verification — native submission and render (E20)

Previously exercised get_resolve_status/run_script supported actual successful AddRenderJob (valid ID, one queued job), independent GetRenderJobList metadata (900 frames, correct destination, MP4/H.264 NVIDIA and AAC/48000), StartRendering([jobId]) true, GetRenderJobStatus Complete/100%/1735ms; IsRenderingInProgress false after completion and project timeline structure preserved. Prior guarded submission timed out at 15s, queue remained empty; user-reported path warning then Browse reselection; minimal guarded retry timeout 120s (max 600s reported). No new setters, cause of previous timeout or SetRenderSettings false unresolved. PowerShell/.NET independently inspected resulting MP4 metadata; user confirmed synchronized RDP playback. No separate direct MCP tool newly exercised (six of 19); full decoder inspection, live encoder utilization and sustained performance unverified. See [Verification-Results.md](Verification-Results.md).

## Native tool register

All names below use the prefix `mcp__davinci_resolve__`. For example, the project inspection used `mcp__davinci_resolve__run_script`. The register covers every tool visible in the inspected conversation. Risk judgements are Secure Headway research assessments based on E01.

| Tool | Classification | Purpose | Impact |
|---|---|---|---|
| `delete_lut_file` | DISCOVERED | Remove a LUT or DCTL | High. Deletes a transform file. |
| `describe_grade` | DISCOVERED | Inspect grade nodes and colour management | Read. Exposes grading decisions. |
| `describe_timeline` | DISCOVERED | Inspect track items, ranges and transcripts | Read. Can expose edits and existing transcripts. |
| `generate_lut` | DISCOVERED | Generate a 3D cube transform | High. Writes a LUT and may affect existing grades. |
| `get_docs` | VERIFIED E04–E05 | Read developer guides and workflow recipes | Read inline. File mode writes to disk. |
| `get_image` | DISCOVERED | Inspect a rendered frame or region | Read. Returns project imagery. Cache effects untested. |
| `get_resolve_status` | VERIFIED E02 | Check Resolve availability | Read. Reports application state. |
| `get_scripting_api` | VERIFIED E06–E09 | Retrieve Python API stubs | Read inline. File mode writes to disk. |
| `get_thumbnails` | DISCOVERED | Sample a grid of frames | Read. Returns multiple frames. Cache effects untested. |
| `get_whats_new` | VERIFIED E03 | Inspect release changes | Read. Returns release information. |
| `install_extras_package` | DISCOVERED | Queue optional components | High. Downloads and installs packages. |
| `launch_resolve` | DISCOVERED | Start Resolve | Changes application state. |
| `list_extras_packages` | DISCOVERED | Discover optional packages and status | Read. Reveals optional components. |
| `list_luts` | DISCOVERED | Find LUTs and DCTLs | Read. Reveals transform inventory. |
| `read_dctl` | DISCOVERED | Inspect DCTL source | Read. May disclose proprietary source. |
| `run_script` | VERIFIED E11–E13 | Run sandboxed Python with Resolve access | Critical. Resolve methods can change or delete project data. |
| `run_script_unsafe` | DISCOVERED | Run unrestricted Python | Critical. Also exposes host filesystem, network and processes. |
| `search_scripting_api` | VERIFIED E10 | Find types and methods by pattern | Read. Searches API declarations. |
| `write_dctl` | DISCOVERED | Compile and save DCTL source | High. Writes or overwrites a transform and may affect existing grades. |

## Scripting capabilities

The following methods are **DOCUMENTED** through E07 unless otherwise indicated. They are accessed through script execution. They are not separate MCP tools. The live results above identify the smaller VERIFIED subset. The final index lists the inspected methods by owning object.

| Area | Inspection or discovery | Changes and potential consequences |
|---|---|---|
| Application | GetVersionString, IsStudio, GetCurrentPage, GetEffectsList | OpenPage and Quit affect the session. Preset and package methods can change the installation or user environment. |
| Projects | GetName, GetProjectListInCurrentFolder, GetProjectLibraryList | CreateProject, SaveProject, SetSettings and DeleteProject change persistent data. Switching libraries or loading cloud projects changes context. |
| Media | GetMediaPool, GetRootFolder, GetClipList, GetMetadata | ImportMedia, RelinkClips, ReplaceClip, DeleteClips and DeleteFolders affect source references and bins. Physical source deletion was not established. |
| Timelines | GetTimelineCount, GetCurrentTimeline, GetTrackCount, GetItemListInTrack | CreateEmptyTimeline, DuplicateTimeline, DeleteTrack and DeleteTimelines alter project structure. |
| Editing | GetStart, GetEnd, GetSpeed, GetEffects | AppendToTimeline, MoveItems, SetStart, SetEnd, AddTransition, DeleteGaps and RippleDeleteSilence alter edits and timing. |
| Titles and graphics | GetFusionCompNameList, GetProperties | InsertTitleIntoTimeline, InsertFusionTitleIntoTimeline and generator insertion add items. Installed templates remain unverified. |
| Fusion | GetFusionCompByIndex and fusion_api.pyi (E08) | AddFusionComp, AddTool (E10), ImportFusionComp and DeleteFusionCompByName create, change or remove compositions and tools. |
| Fairlight and audio | GetFairlightPresets, GetAudioMapping, GetVoiceIsolationState | ApplyFairlightPresetToCurrentTimeline, NormalizeAudioLevel, SetAudioMapping and SetVoiceIsolationState change audio. |
| Transcription | GetTranscription, GetTranscribeAudioStatus | TranscribeAudio initiates analysis. SetTranscription and ClearTranscription change or remove text. The direct describe_timeline tool can include existing transcripts without starting analysis. |
| Captions | GetCreateSubtitlesFromAudioStatus, subtitle tracks through describe_timeline | CreateSubtitlesFromAudio accepts AutoCaptionSettings and adds subtitles (E10). |
| Colour grading | GetNodeGraph, GetNumNodes, GetCDL, GetLUT and direct describe_grade | SetCDL, SetLUT, ApplyGradeFromDRX, CopyGrades and ResetAllGrades can replace or clear grading decisions. |
| Rendering | GetRenderJobList, GetRenderFormats, IsRenderingInProgress | SetRenderSettings and AddRenderJob change delivery state. StartRendering writes output. DeleteAllRenderJobs clears the queue. |
| Markers | GetMarkers, GetMarkerByCustomData, GetMarkerCustomData | AddMarker, UpdateMarkerCustomData and DeleteMarkersByColor affect media, timeline or item annotations. |
| Backup and recovery | ProjectManager signatures below (E07, E10) | ExportProject and ArchiveProject write files. RestoreProject and ImportProject create or change project-library contents. |
| Image capture | GetCurrentClipThumbnailImage and direct get_image or get_thumbnails | GrabStill and GrabAllStills add gallery data. ExportFrame and ExportThumbnails write files. DeleteStills removes gallery data. |

### Project transfer signatures

These are declarations from the native API. No archive, export or restore was performed.

```python
ExportProject(projectName: str, filePath: str, withStillsAndLUTs=True) -> bool
ArchiveProject(projectName: str, filePath: str, isArchiveSrcMedia=True,
               isArchiveRenderCache=True, isArchiveProxyMedia=False) -> bool
RestoreProject(filePath: str, projectName: str | None = None) -> bool
```

## Limits and outstanding verification

| Capability | Classification | Evidence and scope |
|---|---|---|
| FCPXML export versions 1.3 through 1.7 | NOT AVAILABLE IN INSPECTED SCOPE | README.md explicitly states these export types have been unsupported since Resolve 18.1 (E05). |
| Automatic backup settings, history and revision recovery | NOT AVAILABLE IN INSPECTED SCOPE | The Backup search returned no matches across the supplied stubs (E10). Project archive and restore are documented separately. |
| Detailed Fairlight console control | NOT AVAILABLE IN INSPECTED SCOPE | Fusion.GetFairlight exists but the returned Fairlight class contained only an ellipsis (E08). Mixer routing, EQ and automation remain unverified. |
| Dedicated read-only script endpoint, permission tool or transactional rollback tool | NOT AVAILABLE IN INSPECTED SCOPE | None appeared in E01. No conclusion about protections outside this interface. |
| Dedicated blade, subtitle text setter or colour graph node creation method | NOT AVAILABLE IN INSPECTED SCOPE | No matching dedicated method in the inspected main classes (E07). Other workflows remain unverified. |
| Timeline, grade, frame and thumbnail retrieval | DISCOVERED | No populated source was available for testing (E11–E12). |
| AI models, titles, effects, encoding and recovery | DOCUMENTED | Entry points exist. Installed assets, output quality, codec compatibility, archive completeness and restore integrity remain untested. |
| Proxy generation directory retrieval | NOT AVAILABLE IN INSPECTED SCOPE | E14: documented declaration/live snapshot did not expose directory; use GUI verification. |
| Unrestricted Python | DISCOVERED | Deliberately excluded from execution. Host access was not tested. |

## Operational controls

1. Prefer inline documentation and status queries for discovery. Leave file output disabled.
2. Restrict access to footage, transcripts, grades and DCTL source when content is confidential.
3. Review scripts for application-level writes even in the sandbox. Getter-only use in this activity was a procedural constraint.
4. Reserve destructive changes, package installation and transform replacement for separately authorized work. Disable `run_script_unsafe` by default where client configuration supports it; do not treat the sandboxed `run_script` as a read-only boundary. Tool restrictions and approval enforcement still require verification. Test recovery on disposable material before relying on it.

The initial .8 live inspection used only the registered native MCP server with no project edits, configuration changes, render submissions or third-party servers. The subsequent authorized .10 created and saved only the disposable project; .11 imported approved media and .12 assembled and saved a timeline in the dedicated research copy. No unrestricted Python or render was reported through .12. The public reconciled report is maintained separately from the original local evidence.

## Native parameter reference

Source E01. Optional fields have `?`. This is a compact schema index, not a substitute for querying the installed server's live tool definitions. Types and identifiers are factual interface details; field descriptions are summarized in the register. No example was executed.

### `delete_lut_file`

```typescript
{
  path: string;
}
```

### `describe_grade`

```typescript
{
  layer?: number;
  source?: "timeline_item" | "timeline" | "photo";
  timecode?: string;
  track?: number;
}
```

### `describe_timeline`

```typescript
{
  end?: number | string;
  include_transcript?: boolean;
  start?: number | string;
  timeline?: string;
  tracks?: Array<string>;
}
```

### `generate_lut`

```typescript
{
  path: string;
  size: number;
  transform: string;
}
```

### `get_docs`

```typescript
{
  as_file?: boolean;
  document?: "SKILLS.md" | "README.md" | "DCTLReadme.txt" | "FusionTools.md" | "FusionToolReference.md";
  section?: string;
}
```

### `get_image`

```typescript
{
  clip_name?: string;
  frame_offset?: number;
  max_dimension?: number;
  roi_height?: number;
  roi_width?: number;
  roi_x?: number;
  roi_y?: number;
  source?: "timeline" | "timeline_item" | "media_pool_clip" | "photo";
  timecode?: string;
}
```

### `get_resolve_status`

No named parameters declared.

### `get_scripting_api`

```typescript
{
  api?: "DaVinciResolveScript.pyi" | "fusion_api.pyi" | "ui_api.pyi";
  as_file?: boolean;
  outline?: boolean;
  types?: Array<string>;
}
```

### `get_thumbnails`

```typescript
{
  clip_name?: string;
  count?: number;
  end?: number | string;
  max_dimension?: number;
  source?: "timeline" | "timeline_item" | "media_pool_clip" | "photo";
  start?: number | string;
}
```

### `get_whats_new`

```typescript
{
  since: string;
}
```

### `install_extras_package`

```typescript
{
  names: Array<string>;
}
```

### `launch_resolve`

No named parameters declared.

### `list_extras_packages`

No named parameters declared.

### `list_luts`

```typescript
{
  kind?: "all" | "dctl" | "lut";
}
```

### `read_dctl`

```typescript
{
  path: string;
}
```

### `run_script`

```typescript
{
  script: string;
  timeout?: number;
}
```

### `run_script_unsafe`

```typescript
{
  script: string;
  timeout?: number;
}
```

### `search_scripting_api`

```typescript
{
  api?: "DaVinciResolveScript.pyi" | "fusion_api.pyi" | "ui_api.pyi";
  pattern: string;
}
```

### `write_dctl`

```typescript
{
  content: string;
  path: string;
}
```

## Resolve method index

Source E07. Names are grouped by the eleven inspected Resolve classes. Overloads are counted once. This index does not enumerate every Fusion or UI declaration.

### Resolve

`GetProjectManager`, `GetMediaStorage`, `Fusion`, `GetCurrentProject`, `GetCurrentTimeline`, `GetMediaPool`, `GetGallery`, `OpenPage`, `GetCurrentPage`, `SetHighPriority`, `GetVersion`, `GetVersionString`, `GetProductName`, `IsStudio`, `GetExtrasPackages`, `InstallExtrasPackage`, `UninstallExtrasPackage`, `GetLayoutPresetList`, `GetEffectsList`, `LoadLayoutPreset`, `UpdateLayoutPreset`, `ExportLayoutPreset`, `DeleteLayoutPreset`, `SaveLayoutPreset`, `ImportLayoutPreset`, `Quit`, `ImportRenderPreset`, `ExportRenderPreset`, `GetBurnInPresetList`, `DeleteBurnInPreset`, `ImportBurnInPreset`, `ExportBurnInPreset`, `GetKeyboardPresetList`, `LoadKeyboardPreset`, `DeleteKeyboardPreset`, `GetCurrentKeyboardPreset`, `ImportKeyboardPreset`, `ExportKeyboardPreset`, `GetKeyframeMode`, `SetKeyframeMode`, `GetFairlightPresets`, `DisableBackgroundTasksForCurrentResolveSession`, `ValidateDCTL`, `EncryptDCTL`, `GetUserPreferencesPresetList`, `LoadUserPreferencesPreset`, `SaveUserPreferencesPreset`, `DeleteUserPreferencesPreset`, `ImportUserPreferencesPreset`, `ExportUserPreferencesPreset`

### ProjectManager

`LoadProject`, `CreateProject`, `DeleteProject`, `SaveProject`, `GetCurrentProject`, `CreateFolder`, `GetProjectListInCurrentFolder`, `GetFolderListInCurrentFolder`, `GotoRootFolder`, `GotoParentFolder`, `OpenFolder`, `ImportProject`, `ExportProject`, `ArchiveProject`, `RestoreProject`, `GetProjectLastModifiedTime`, `GetProjectAttributesInCurrentFolder`, `CloseProject`, `GetCurrentFolder`, `DeleteFolder`, `GetCurrentProjectLibrary`, `GetProjectLibraryList`, `SetCurrentProjectLibrary`, `LoadCloudProject`, `CreateCloudProject`, `ImportCloudProject`, `RestoreCloudProject`

### Project

`GetMediaPool`, `GetCurrentTimeline`, `SetCurrentTimeline`, `GetTimelineCount`, `GetTimelineByIndex`, `GetPhotoAlbumCount`, `GetPhotoAlbumByIndex`, `GetCurrentPhotoAlbum`, `SetCurrentPhotoAlbum`, `GetGallery`, `GetName`, `SetName`, `GetProjectSettingsPresetList`, `SetProjectSettingsPreset`, `DeleteProjectSettingsPreset`, `SaveCurrentProjectSettingsAsNewPreset`, `UpdateProjectSettingsPreset`, `ExportProjectSettingsPreset`, `ImportProjectSettingsPreset`, `GetRenderJobList`, `GetRenderPresetList`, `LoadRenderPreset`, `SaveAsNewRenderPreset`, `DeleteRenderPreset`, `UpdateRenderPreset`, `SetQuickExportEnabledForRenderPreset`, `StartRendering`, `StopRendering`, `IsRenderingInProgress`, `AddRenderJob`, `DeleteRenderJob`, `SetRenderJobRemoteWorkstation`, `GetRenderJobRemoteWorkstation`, `GetRemoteRenderingWorkstations`, `DeleteAllRenderJobs`, `SetRenderSettings`, `GetRenderResolutions`, `GetSettings`, `SetSettings`, `GetRenderJobStatus`, `GetQuickExportRenderPresets`, `RenderWithQuickExport`, `GetRenderWithQuickExportStatus`, `GetPhotoQuickExportRenderPresets`, `SetPhotoRenderSettings`, `RenderPhotosWithQuickExport`, `GetRenderFormats`, `GetAudioRenderFormats`, `GetRenderCodecs`, `GetAudioRenderCodecs`, `GetCurrentRenderFormatAndCodec`, `SetCurrentRenderFormatAndCodec`, `GetTimelineFromUniqueId`, `GetCurrentRenderMode`, `SetCurrentRenderMode`, `RefreshLUTList`, `GetUniqueId`, `InsertAudioToCurrentTrackAtPlayhead`, `LoadBurnInPreset`, `ExportCurrentFrameAsStill`, `GetColorGroupsList`, `AddColorGroup`, `DeleteColorGroup`, `ApplyFairlightPresetToCurrentTimeline`, `ResetIntellisearchAnalysis`, `GenerateSpeech`, `GetTranscribeAudioStatus`, `GetAnalyzeForSlateStatus`, `GetSmartReframeStatus`, `GetDetectSceneCutsStatus`, `GetCreateSubtitlesFromAudioStatus`

### MediaPool

`AddSubFolder`, `GetCurrentFolder`, `RefreshFolders`, `SetCurrentFolder`, `GetRootFolder`, `CreateTimelineFromClips`, `AppendToTimeline`, `CreateEmptyTimeline`, `ImportTimelineFromFile`, `DeleteTimelines`, `CreateEmptyPhotoAlbum`, `CreatePhotoAlbumFromPhotos`, `DeletePhotoAlbums`, `AddToPhotoAlbum`, `ExportMetadata`, `DeleteClips`, `ImportFolderFromFile`, `DeleteFolders`, `MoveClips`, `MoveFolders`, `GetClipMatteList`, `GetTimelineMatteList`, `DeleteClipMattes`, `RelinkClips`, `UnlinkClips`, `ImportMedia`, `GetUniqueId`, `CreateStereoClip`, `CreateMulticamClip`, `AutoSyncAudio`, `GetSelectedClips`, `SetSelectedClip`

### MediaPoolItem

`GetName`, `SetName`, `GetTimeline`, `GetCompoundClip`, `GetPhotoAlbum`, `GetParentFolder`, `GetMetadata`, `SetMetadata`, `GetThirdPartyMetadata`, `SetThirdPartyMetadata`, `GetMediaId`, `AddMarker`, `DeleteMarkersByColor`, `ExportFrame`, `ExportThumbnails`, `DeleteMarkerAtFrame`, `DeleteMarkerByCustomData`, `GetMarkers`, `GetMarkerByCustomData`, `UpdateMarkerCustomData`, `GetMarkerCustomData`, `AddFlag`, `GetFlagList`, `ClearFlags`, `GetClipColor`, `SetClipColor`, `ClearClipColor`, `LinkFullResolutionMedia`, `LinkProxyMedia`, `UnlinkProxyMedia`, `ReplaceClip`, `ReplaceClipPreserveSubClip`, `GetClipProperty`, `SetClipProperty`, `GetUniqueId`, `TranscribeAudio`, `ClearTranscription`, `PerformAudioClassification`, `ClearAudioClassification`, `GetAudioMapping`, `SetAudioMapping`, `GetMarkInOut`, `SetMarkInOut`, `ClearMarkInOut`, `MonitorGrowingFile`, `RemoveMotionBlur`, `AnalyzeForIntellisearch`, `AnalyzeForSlate`, `GetTranscription`, `SetTranscription`

### Folder

`GetName`, `SetName`, `GetParentFolder`, `GetSubFolderList`, `GetClipList`, `GetIsFolderStale`, `GetUniqueId`, `Export`, `TranscribeAudio`, `ClearTranscription`, `PerformAudioClassification`, `ClearAudioClassification`, `RemoveMotionBlur`, `AnalyzeForIntellisearch`, `AnalyzeForSlate`

### Timeline

`GetName`, `SetName`, `GetIsEnabled`, `SetIsEnabled`, `GetStartFrame`, `GetEndFrame`, `GetTrackCount`, `GetItemListInTrack`, `GetItemsByUniqueIds`, `GetSelectedClips`, `GetCurrentTimecode`, `SetCurrentTimecode`, `GetCurrentVideoItem`, `AddMarker`, `DeleteMarkersByColor`, `DeleteMarkerAtFrame`, `DeleteMarkerByCustomData`, `GetMarkers`, `GetMarkerByCustomData`, `UpdateMarkerCustomData`, `GetMarkerCustomData`, `GetCurrentClipThumbnailImage`, `ExportFrame`, `ExportThumbnails`, `AddTrack`, `DeleteTrack`, `GetTrackSubType`, `SetTrackEnable`, `GetIsTrackEnabled`, `SetTrackLock`, `GetIsTrackLocked`, `DeleteClips`, `DeleteGaps`, `SetClipsLinked`, `MoveItems`, `NormalizeAudioLevel`, `AutoAlignClips`, `GetNormalizeAudioModes`, `GetTrackName`, `SetTrackName`, `DuplicateTimeline`, `GrabStill`, `GrabAllStills`, `CreateCompoundClip`, `CreateFusionClip`, `Export`, `GetSettings`, `SetSettings`, `GetStartTimecode`, `SetStartTimecode`, `ImportIntoTimeline`, `InsertGeneratorIntoTimeline`, `InsertFusionGeneratorIntoTimeline`, `InsertFusionCompositionIntoTimeline`, `InsertOFXGeneratorIntoTimeline`, `InsertTitleIntoTimeline`, `InsertFusionTitleIntoTimeline`, `CreateSubtitlesFromAudio`, `GetUniqueId`, `DetectSceneCuts`, `ConvertTimelineToStereo`, `GetNodeGraph`, `AnalyzeDolbyVision`, `GetMediaPoolItem`, `GetMarkInOut`, `SetMarkInOut`, `ClearMarkInOut`, `GetVoiceIsolationState`, `SetVoiceIsolationState`, `SetOutputBlanking`, `GetOutputBlanking`

### TimelineItem

`GetType`, `AddTransition`, `GetName`, `SetName`, `GetStart`, `GetEnd`, `SetStart`, `SetEnd`, `GetSourceStartFrame`, `GetSourceEndFrame`, `GetSourceStartTime`, `GetSourceEndTime`, `GetDuration`, `GetLeftOffset`, `GetRightOffset`, `SetLeftOffset`, `SetRightOffset`, `GetFusionCompCount`, `GetFusionCompNameList`, `GetFusionCompByIndex`, `GetFusionCompByName`, `AddFusionComp`, `AddEffect`, `GetEffects`, `DeleteEffects`, `GetMediaPoolItem`, `GetCompoundClip`, `AddMarker`, `DeleteMarkersByColor`, `DeleteMarkerAtFrame`, `DeleteMarkerByCustomData`, `ExportFrame`, `ExportThumbnails`, `GetMarkers`, `GetMarkerByCustomData`, `UpdateMarkerCustomData`, `GetMarkerCustomData`, `SetProperties`, `GetProperties`, `SetSpeed`, `GetSpeed`, `AddFlag`, `GetFlagList`, `ClearFlags`, `GetStereoConvergenceValues`, `GetStereoLeftFloatingWindowParams`, `GetStereoRightFloatingWindowParams`, `GetClipColor`, `SetClipColor`, `ClearClipColor`, `ImportFusionComp`, `ExportFusionComp`, `DeleteFusionCompByName`, `LoadFusionCompByName`, `RenameFusionCompByName`, `RenameVersionByName`, `DeleteVersionByName`, `LoadVersionByName`, `AddVersion`, `GetVersionNameList`, `SetCDL`, `GetCDL`, `AddTake`, `GetSelectedTakeIndex`, `GetTakesCount`, `AnalyzeAudioLevels`, `GetTakeByIndex`, `DeleteTakeByIndex`, `SelectTakeByIndex`, `FinalizeTake`, `DecomposeInPlace`, `CopyGrades`, `ApplyAutoColor`, `SetAutoColorEnabled`, `GetAutoColorEnabled`, `ClearAutoColor`, `CopyAttributes`, `GetClipEnabled`, `SetClipEnabled`, `GetCurrentVersion`, `UpdateSidecar`, `GetUniqueId`, `LoadBurnInPreset`, `CreateMagicMask`, `RegenerateMagicMask`, `Stabilize`, `SmartReframe`, `GetNodeGraph`, `GetColorGroup`, `AssignToColorGroup`, `RemoveFromColorGroup`, `ExportLUT`, `GetLinkedItems`, `GetTrackTypeAndIndex`, `GetPosition`, `SetPosition`, `GetSourceAudioChannelMapping`, `SetSourceAudioChannelMapping`, `GetIsColorOutputCacheEnabled`, `GetIsFusionOutputCacheEnabled`, `SetColorOutputCache`, `SetFusionOutputCache`, `GetVoiceIsolationState`, `SetVoiceIsolationState`, `ResetAllNodeColors`, `SetOutputBlanking`, `GetOutputBlanking`, `SetUseTimelineForOutputBlanking`, `GetUseTimelineForOutputBlanking`, `PerformMulticamSmartSwitch`, `FlattenMulticam`, `GetFades`, `SetFades`, `RippleDeleteSilence`

### Effect

`GetInfo`, `GetIsEnabled`, `SetIsEnabled`, `GetFusionComp`, `GetIndex`, `SetIndex`

### Graph

`GetNumNodes`, `SetLUT`, `GetLUT`, `SetNodeCacheMode`, `GetNodeCacheMode`, `GetNodeLabel`, `SetNodeLabel`, `GetNodeColor`, `SetNodeColor`, `GetToolsInNode`, `SetNodeEnabled`, `GetNodeEnabled`, `ApplyArriCdlLut`, `ApplyGradeFromDRX`, `ResetAllGrades`

### GalleryStillAlbum

`GetStills`, `GetLabel`, `SetLabel`, `ImportStills`, `ExportStills`, `DeleteStills`
