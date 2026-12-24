# SH-VIDEO-MCP-001 — Requirements

**R02 · 2026-12-24**

Objective: demonstrate local native Resolve Studio MCP integration and a playable sample video using the existing Hyper-V host from the separate development workstation.

| Requirement | Acceptance evidence |
|---|---|
| F01–F03 Studio and AI client installed, native registration | Verified versions, publisher, configuration and client detection |
| F04–F06 Live connection, inventory, read-only project inspection | Actual tool responses matched to visible project; separate physical-host authentication not independently tested |
| F07 Desktop switching | Repeated getter result and visible app state across virtual desktops |
| F08 Disposable research project | Created and independently inspected only after authorization |
| F09–F10 Import media and build timeline | Correct source files, track identities, duration and timeline inspection |
| F11–F12 Render, verify | Successful job, file inspection and playback, including audio and access from separate workstation |

Security: local native MCP, no public listener or third-party bridge, no broad access to infrastructure files, no credentials or real SSH keys in media or logs. Initial read-only work; restrict unrestricted execution and require explicit authorization for write/destructive operations. Verify existing host workloads remain operational and no inappropriate changes occur. Use sanitized disposable assets and preserve evidence. Acceptance was incremental. User approved closure 2026-12-24: functional proof of concept PASS within observed scope; see evidence and limits below. See [runbook](Implementation-Runbook.md) and [results](Verification-Results.md).

## Closure assessment (2026-12-24)

| Requirement | Result |
|---|---|
| F01–F03 | PASS — installation, signature, native registration and supported client observed |
| F04–F06 | PASS within scope — local native getter/tool inventory and active project observed; physical host identity not separately authenticated |
| F07 | PASS — user confirmed separate desktops and native getter results |
| F08 | PASS — authorized research project created/saved, then copied to dedicated local library |
| F09–F10 | PASS — eight assets matched; 24/24 frame-accurate timeline checks and save/readback |
| F11–F12 | PASS — one native render job completed, independent MP4 metadata inspection, all four scenes and synchronized audio played outside Resolve over RDP; direct local playback not tested |

Boundary: full native settings automation not proven; initial settings rejection and path/timeout cause unresolved; GPU utilization/continuous workload health, recovery/reopen and disconnect behavior unverified. No new public endpoint, unrestricted scripting or source/host modifications reported, no new software installed for render/verification. User accepted the bounded successful proof of concept, not a production qualification. No additional writes to the completed research project authorized.
