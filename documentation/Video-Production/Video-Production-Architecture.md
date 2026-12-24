# Secure Headway — Video Production Architecture

**R01 · 2026-12-23**

## Baseline design

The separate Windows development workstation uses existing Windows Remote Desktop over the trusted LAN to operate the physical Windows 11 Pro Hyper-V host. Each computer has one physical monitor; Windows virtual desktop organization is proposed, not yet verified. Resolve Studio and the ChatGPT desktop/Codex client run in the host's Windows user session. Codex launches Blackmagic's installed native `ResolveMCP.exe` through local process registration. No network MCP bridge, new inbound endpoint or port forwarding is required by the demonstrated design. AI processing may use cloud services; local tool transport does not imply local model inference.

```mermaid
flowchart TD
  W[Development workstation: planning and RDP] --> H[Hyper-V host Windows session]
  H --> C[ChatGPT desktop / Codex]
  C -->|local MCP| M[Blackmagic ResolveMCP.exe]
  M --> R[Resolve Studio]
  H --> O[OBS and media workflow - proposed]
  R --> S[Local project and media storage]
  W --> G[GitHub documentation]
  C --> G
```

## Verified baseline

Studio 21.2.2 build 9 and Codex 26.1218.6710.0 installed. Remote launch and GPU detection verified by supplied screenshots. Native registration and getter calls reported successful by host Codex. GPU rendering, switching virtual desktops, host identity verification and background behavior remain open. See [verification results](Research/SH-VIDEO-MCP-001/Verification-Results.md).

## Data placement

GitHub is the authoritative approved documentation and script repository; do not assume unpublished workstation files are accessible. Use local clones or a separately authorized restricted SMB share for approved assets. Keep raw recordings, generated narration audio, caches, Resolve databases, renders and private evidence outside Git. A proposed local production root is an adaptable, user-selected directory (not a required drive or hardcoded path). No additional purchases are required by the observed baseline; sustained GPU stability and VM resource contention must be evaluated before prolonged rendering.

## Controls

Prefer native MCP read-only tools for discovery. The sandboxed scripting tool can modify Resolve data; unrestricted scripting has full host access. Establish least-privilege tool availability and explicit approval before write operations; neither policy enforcement nor rollback has been verified. Only use disposable research projects until accepted. See [MCP configuration](DaVinci-Resolve-MCP-Configuration.md).
