# SH-VIDEO-001 — Configure SSH access from a separate development workstation

**R01 · Planning only**

Authoritative source is the Secure Headway [AWX installation runbook](../../../installation/AWX-Installation-Runbook.md) and [SSH client configuration guide](../../../installation/AWX-SSH-Client-Configuration-Guide.md). Pin the current approved commit before storyboard approval; recheck both for synchronization and changes. No technical procedure is superseded by this outline.

Cover Scenario B in the documented order: SSH-KEY-001 (create workstation key pair), SSH-KEY-002 (transfer and validate public key only), SSH-KEY-000 (verify installed VM and existing host identity), SSH-KEY-003 (authorize public key), SSH-KEY-004 (verify strict workstation authentication), optional graphical client configuration, SSH-KEY-005 (confirm access and retained host access). Explain prerequisite running-state and same-session requirements, preserve separate identities and host key verification, and tell viewers which computer each action belongs to.

Use sanitized independent demo data; never show private keys, passwords, sensitive paths, fingerprints, real infrastructure identifiers or raw logs. Provide captions and explicit verification results. Storyboard, narration, assets, runbook, render and release need review and authorization; no recording or publication yet.
