# Secure Headway — Video Production Architecture

**R05 · 2026-12-24**

## Baseline design

The separate Windows development workstation uses existing Windows Remote Desktop over the trusted LAN to operate the physical Windows 11 Pro Hyper-V host. Each computer has one physical monitor; Windows virtual desktop separation was confirmed by the user and tested with native getter calls. Resolve Studio and the ChatGPT desktop/Codex client run in the host's Windows user session. Codex launches Blackmagic's installed native `ResolveMCP.exe` through local process registration. No network MCP bridge, new inbound endpoint or port forwarding is required by the demonstrated design. AI processing may use cloud services; local tool transport does not imply local model inference.

```mermaid
flowchart TD
  W[Development workstation: planning and RDP] --> H[Hyper-V host Windows session]
  H --> C[ChatGPT desktop / Codex]
  C -->|local MCP| M[Blackmagic ResolveMCP.exe]
  M --> R[Resolve Studio]
  W --> O[User screen capture with OBS - proposed]
  O -->|approved local file transfer| S
  R --> S[Local project and media storage]
  W --> G[GitHub documentation]
  C --> G
```

## Verified baseline

Studio 21.2.2 build 9 and Codex 26.1218.6710.0 installed. Remote launch and GPU detection verified by supplied screenshots. Native registration and getter calls reported successful by host Codex. Virtual desktop operation passed within the tested read-only scope. The .12 native timeline assembly and post-save verification passed 24/24 structural checks. The user confirmed combined full-screen video and narration playback over existing RDP after saving audio preferences (System Audio, Remote Audio, automatic speaker configuration enabled; screenshot observed). The original audio error was not captured and cause is unproven. No RDP configuration change was required or reported. The .13 successful guarded native job submission and explicit-ID start produced one independently inspected 30-second 1080p30 H.264 MP4 with AAC-LC stereo 48 kHz/320 kbps. User confirmed all four scenes played in sync via RDP outside Resolve; direct local workstation playback not tested. GUI-assisted delivery configuration was retained; native full settings call failed, first submission timed out with reported path error, and retry succeeded after GUI Browse reselection plus minimal script/longer timeout. Specific root causes not established. Actual NVIDIA encoder selection verified through queue and MP4 identifier; live utilization and sustained performance, physical host identity authentication and RDP-disconnect/background behavior remain open. See [verification results](Research/SH-VIDEO-MCP-001/Verification-Results.md).

## Data placement

GitHub is the authoritative approved documentation and script repository; do not assume unpublished workstation files are accessible. Use local clones or a separately authorized restricted SMB share for approved assets. Keep raw recordings, generated narration audio, caches, Resolve databases, renders and private evidence outside Git. A proposed local production root is an adaptable, user-selected directory (not a required drive or hardcoded path). No additional purchases are required by the observed baseline; sustained GPU stability and VM resource contention must be evaluated before prolonged rendering.

## Research storage boundary (verified configuration, 2026-12-24)

The reference research root is `E:\VideoProduction\Research\SH-VIDEO-MCP-001` (user-selected, not a customer requirement). The dedicated local library `SecureHeadway-Research` resides in `ProjectLibrary` under that root (user-confirmed physical location). The original `Local Database` remains registered; the original project was preserved by copying rather than moving. All SH-VIDEO-MCP-001 work operated on the copy in `SecureHeadway-Research` only; preserve it after closure. A new research project for recording requires separate approval. The project-relative folders are under `SH-VIDEO-MCP-001-POC`.

```text
E:\VideoProduction\Research\SH-VIDEO-MCP-001\
├── ProjectLibrary\
├── Evidence\
└── SH-VIDEO-MCP-001-POC\
    ├── Assets\
    │   ├── Visuals\
    │   ├── Narration\
    │   └── ScreenRecordings\
    ├── ResolveMedia\
    ├── ProxyMedia\
    ├── CacheClip\
    ├── Gallery\
    ├── ProjectBackups\
    └── Rendered\
```

Resolve manages project metadata in the library, independently of media locations. Imported sources stay in Assets; project-generated media uses ResolveMedia, proxies use ProxyMedia, processed cache uses CacheClip, and stills use Gallery. ProjectBackups is reserved for explicit exports (not yet tested); Rendered is for final output. The three supported setting values matched exactly via MCP; ProxyMedia was configured and saved by the user in the GUI but not independently retrieved or visually reconfirmed at the new path. Subsequent .11.1 local PowerShell verified all 11 directories and 9 media/output directories using unique temporary write/read/cleanup probes; 3.754 TB available. Library/Evidence write probes excluded; .13 successfully wrote the one approved MP4 in Rendered, 5,735,353 bytes, with native reported 1.735 s render time. Sustained performance and other Resolve-generated writes remain untested. This isolates configured research paths, not all application-level caches or host state. No permanent production library design is approved yet. Keep database, media, backups, raw evidence and renders out of Git.

## Proposed screen recording and collaborative narration workflow

The user records actual technical procedures personally; AI assists with storyboard, narration script, graphics, editing, alignment and review. Record short segments based on authoritative documentation step IDs (e.g. SSH-KEY-001/002/000/003/004/005), without requiring live narration. Propose recording on the development workstation using OBS (including approved RDP windows if appropriate), then transfer sanitized footage through existing authorized local file sharing to the editing host. Record only authorized windows; avoid private keys, credentials, confidential infrastructure and notifications. Review recordings against pinned documentation and build narration from the observed actions. Preserve raw authorized media locally; trim waits, synchronize narration, add captions and verify technical accuracy. Resolve Studio 21.2.2 has documented voiceover/audio recording but no verified Windows desktop recording feature; do not assume it can replace OBS. OBS setup, display/window/RDP capture behavior, codecs, transfer, synchronization and privacy review remain proposed for SH-VIDEO-REC-001 now that the proof of concept has closed. No OBS install or production recording authorized by this milestone.

## Controls

Prefer native MCP read-only tools for discovery. The sandboxed scripting tool can modify Resolve data; unrestricted scripting has full host access. Establish least-privilege tool availability and explicit approval before write operations; neither policy enforcement nor rollback has been verified. Only use disposable research projects until accepted. See [MCP configuration](DaVinci-Resolve-MCP-Configuration.md).
