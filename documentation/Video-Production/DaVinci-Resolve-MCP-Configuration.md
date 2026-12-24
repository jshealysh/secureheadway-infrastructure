# DaVinci Resolve — Native MCP Configuration

**R03 · 2026-12-24**

## Verified installation

| Component | Observed |
|---|---|
| Resolve Studio | 21.2.2 build 9 (file version 21.2.2.9) |
| OpenAI desktop app (Microsoft Store) | 26.1218.6710.0; package ID 9PLM9XGG6VKS |
| Native server | ResolveMCP.exe; 770,488 bytes; Authenticode Valid; signer Blackmagic Design Pty Ltd. |
| Transport | Local executable registration; no network URL |

## Configuration procedure observed

1. Install Studio and launch in the host's Windows session; verify executable version and GPU selection.
2. Install OpenAI desktop client from its official distribution, sign in and select Codex/native Windows execution. Confirm correct account and local environment.
3. Locate the user configuration under `CODEX_HOME` if defined, otherwise the user's `.codex/config.toml`. Record file metadata and hash without exposing contents. Close client and make a timestamped backup; compare SHA-256 before proceeding. User confirmed backup completed; original hash output was not supplied.
4. In Resolve, select **File → Setup AI Assistants**. The initial discovery found none; after client installation it reported **Codex in ChatGPT** configured.
5. Inspect only the registered MCP section and confirm signed executable path. The general Windows configuration observed was:

```toml
[mcp_servers.davinci_resolve]
command = "C:\\Program Files\\Blackmagic Design\\DaVinci Resolve\\ResolveMCP.exe"
```

The path is installer-dependent; confirm it rather than assume it. File length changed from 3,081 to 3,272 bytes. Updated configuration SHA-256 was reported but is retained in private evidence; hashes of user-specific configuration are not necessary for public reuse.

6. Restart the client as instructed by Resolve, use the local Codex execution environment, and test read-only status and active-project queries. See [inventory](Research/SH-VIDEO-MCP-001/MCP-Tool-Inventory.md).

## Project library and settings verification (2026-12-24)

No MCP registration changes were needed after creating the dedicated local research library and copying the disposable project via Resolve's GUI. Native `get_resolve_status` and getter-only `run_script` returned the expected build, active library `SecureHeadway-Research`, library type Local, both registered libraries, active `SH-VIDEO-MCP-001-POC`, and zero timelines/clips/bins. `Project.GetSettings()` retrieved these documented setting keys:

| Setting | Expected project-relative directory | Verification |
|---|---|---|
| projectMediaLocation | ResolveMedia | Exact match |
| perfCacheClipsLocation | CacheClip | Exact match |
| colorGalleryStillsLocation | Gallery | Exact match |
| Proxy generation location | ProxyMedia | GUI configured; MCP retrieval unverified |

The inspected ProjectSettings declaration and live snapshot exposed only `perfProxyMediaMode` and `perfProxyResolutionRatio` for proxy settings; neither provides the directory. No guessed getter or unsafe fallback. This is a limitation of the inspected build/API, not a claim about all versions. See [evidence](Research/SH-VIDEO-MCP-001/Verification-Results.md) and [architecture](Video-Production-Architecture.md). Verify library plus project before any write.

## Remote audio monitoring — observed .12 recovery (2026-12-24)

In the active RDP session, Edge audio was audible on the development workstation while Resolve initially failed to play audio. In Resolve > Preferences > System > Video and Audio I/O the screenshot showed I/O Engine = System Audio, Output device = Remote Audio, automatic speaker configuration enabled, playback processing buffer = Auto (10.0 ms reported), input = Use system settings. The user saved the preferences, tested playback on Fairlight, then confirmed video and narration playback in Cinema Viewer. Saving may have applied the configuration; the prior error text and precise cause are unknown. For recurrence, inspect the same settings and Fairlight track/bus meters before changing Windows/RDP settings. Do not change a working configuration. No new remote audio endpoint, Windows/RDP changes or restart reported. This is an observed interactive monitoring result, not evidence of rendered-file audio or disconnected-session support.

## Proposed safety hardening (not applied)

Restrict or disable `run_script_unsafe` using supported client tool controls where available; test that restrictions actually take effect. Use read-only tools and approved getters; `run_script` can mutate projects, so review scripts and require approval for writes. Do not allow arbitrary shell substitution, project deletion, LUT overwrites or package installation during initial testing. Preserve backups and review the configuration before any change. No remote MCP endpoint is required.

Official vendor references: [Blackmagic support](https://www.blackmagicdesign.com/support), [OpenAI Windows app documentation](https://learn.chatgpt.com/docs/app/windows), [OpenAI MCP configuration](https://learn.chatgpt.com/docs/extend/mcp).
