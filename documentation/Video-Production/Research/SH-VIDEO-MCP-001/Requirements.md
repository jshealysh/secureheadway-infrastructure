# SH-VIDEO-MCP-001 — Requirements

**R01 · 2026-12-23**

Objective: demonstrate local native Resolve Studio MCP integration and a playable sample video using the existing Hyper-V host from the separate development workstation.

| Requirement | Acceptance evidence |
|---|---|
| F01–F03 Studio and AI client installed, native registration | Verified versions, publisher, configuration and client detection |
| F04–F06 Live connection, inventory, read-only project inspection | Actual tool responses matched to visible project; host identity corroborated |
| F07 Desktop switching | Repeated getter result and visible app state across virtual desktops |
| F08 Disposable research project | Created and independently inspected only after authorization |
| F09–F10 Import media and build timeline | Correct source files, track identities, duration and timeline inspection |
| F11–F12 Render, verify | Successful job, file inspection and playback, including audio and access from separate workstation |

Security: local native MCP, no public listener or third-party bridge, no broad access to infrastructure files, no credentials or real SSH keys in media or logs. Initial read-only work; restrict unrestricted execution and require explicit authorization for write/destructive operations. Verify existing host workloads remain operational and no inappropriate changes occur. Use sanitized disposable assets and preserve evidence. Acceptance is incremental; the full proof of concept remains incomplete. See [runbook](Implementation-Runbook.md) and [results](Verification-Results.md).
