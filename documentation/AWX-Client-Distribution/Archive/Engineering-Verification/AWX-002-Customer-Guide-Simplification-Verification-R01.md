# AWX-002 customer guide simplification — independent publication verification R01

Date: 2026-12-30. Published implementation commit: `9092445c54d932b10308fe7bb73486b08c48a91b`; predecessor: `78e0f52d26398460c23dea7c484b529eee5c837a`.

| Check | Result |
|---|---|
| Fresh main/ref, commit parent and recursive tree readback | PASS — all 250 published blob identities matched expected tree; exactly six intended documentation/metadata changes |
| Independent immutable-commit file retrieval | PASS — exact base64 byte comparison for manifest, revised guide, previous guide archive, qualification note, engineering record and unchanged launcher |
| Release manifest closure | PASS — all 56 declared sizes and SHA-256 values verified; only the guide entry changed; R08 |
| Executable inventory and activity mapping | PASS — all 40 active files and 26 mappings unchanged; SHA-256, Git blob identity and byte size checked |
| Embedded executable commands | PASS — all 11 operational PowerShell blocks byte-for-byte unchanged; three illustrative blocks retained in exact previous guide archive |
| Customer documentation links | PASS — 27 outgoing local and incoming manifest-document links resolved |
| Existing checkout update | PASS — isolated real Git R07-to-R08 pull --rebase with core.autocrlf=true; all 56 files matched manifest; launcher and manifest matched HEAD blobs |
| Engineering isolation | PASS — prior complete guide archived verbatim outside customer manifest; qualification and simplification records excluded |
| Security controls | PASS — no executable changes; operational checks, pins, authorization, stop conditions and evidence retained |

Guide reduced from 949 to 294 lines. This is source, document and publication verification, not a native Windows execution or infrastructure acceptance result. Native AWX-002.2.2 capability execution, conditional Git setup, clean isolated installation, smoke/recovery, native negative paths and signed-package qualification remain pending. No reference/PKI VM changes or release archive.

Continue using the trusted repository with `git pull --rebase` and the normal AWX-002.2.2 launcher command.
