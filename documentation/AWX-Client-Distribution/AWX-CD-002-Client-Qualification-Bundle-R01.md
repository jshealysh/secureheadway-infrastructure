# AWX-CD-002 — AWX Client Qualification Bundle R01

## Status

**Unsigned qualification payload built and offline verified. Not installable or approved for customer distribution.** The exact native-qualified R20 source commit and its manifest are frozen in [build profile R01](AWX-Client-Qualification-Build-Profile-R01.json). See [native qualification results](AWX-CD-001B-Native-Installation-Qualification-Results-R01.md).

The package consumes the authoritative 57-file ReleaseManifest.json allowlist plus the exact manifest (58 ZIP entries). No copied repository, branch history, engineering records, obsolete scripts, credentials, customer configuration or dependency binaries. The installation runbook in the archive is documentation/installation/AWX-Installation-Runbook.md. Git is a developer build dependency only for source extraction (Git for Windows remains a separately documented installation dependency where required). The build uses Python 3.8+ standard library on the developer machine only, not a new customer prerequisite. Use an administrator-controlled output directory on a filesystem supporting same-directory hard links (NTFS on Windows); never overwrite an existing archive.

## Developer build

Pull the trusted repository update on the development workstation. With Python 3.8+ and Git installed, from repository root, run one command, specifying a new output path whose parent exists:

```powershell
python .\documentation\AWX-Client-Distribution\Build-AWXClientBundle-R01.py --output 'E:\Release\SecureHeadway-AWX-R20-Qualification-UNSIGNED.zip'
```

The developer-only builder resolves the exact approved source commit, not the moving branch or potentially CRLF-transformed worktree, pins the manifest and every raw Git blob, verifies SHA-256 and byte lengths, rejects unsafe Windows paths, duplicate case-insensitive paths, non-regular Git entries and unapproved components, and atomically creates an independently read-verified ZIP with no overwrite. No deployment, installer, signing or infrastructure change. The fixed profile captures approved release identities; a future release must use a reviewed profile rather than manually updating the script. The example output directory is illustrative; it must already exist.

## Artifact evidence

| Field | Value |
|---|---|
| Source | AWX-LOCAL-QUALIFICATION-20261231-R20 |
| File | SecureHeadway-AWX-R20-Qualification-UNSIGNED.zip |
| Archive entries | 58 |
| Bytes | 450128 |
| SHA-256 | `F97BD0F0E4D0ABAC061AB500BEE57559E14C42440787434FA81D5AA6343AF8A3` |
| Signing | NOT SIGNED |
| Native package-only installation | NOT PERFORMED |

Actual archive generated using the same builder's payload and ZIP functions from a local exact snapshot whose 58 Git blob identities were independently matched against the published R20 tree. The raw Git extraction path was exercised with a disposable Git commit containing that same payload and a deliberately modified checkout, not a native Windows developer checkout. Deterministic repeat build, exact extraction, full manifest readback and all relative Markdown file targets passed; 15 negative cases rejected existing/unlabelled output, changed/missing files, unsafe paths, duplicate manifest entries, incomplete allowlist and unexpected ZIP entry. Tests do not execute an installer. The package contains no signing certificate or signature. ZIP compression bytes can vary across Python/zlib implementations; payload hashes and content are the release identity, with an archive digest recorded for an actual build.

## Remaining gates

1. Establish the independently trusted release signing identity and approved pre-execution launcher authentication procedure. No signing key is generated or provisioned by this activity. Use encapsulated CMS `ReleaseManifest.p7m` with one SHA-256 signer, matching the independently provisioned Windows LocalMachine `SecureHeadwayAWXRelease` public leaf certificate; never substitute package-supplied trust, self-derived checksums or bypass authentication. The earlier proposed .p7s is not the authoritative launcher format.
2. Create and independently verify the signed qualification package with exact R20 manifest bytes and signature. The unsigned archive is not a runnable package, and the launcher is expected to reject it outside the trusted Git checkout; native rejection and acceptance tests remain pending.
3. Native clean installation from the extracted signed package without .git or internal repository access; native engineering verification and independent backup/restore including recovery objectives. Verify third-party dependency availability, trust controls and customer documentation.
4. Release review and distribution approval only when the outstanding gates pass. Do not modify validated installation scripts solely to package them or allow unsigned execution.

The developer package builder and profile are engineering artifacts and are excluded from the customer payload.
