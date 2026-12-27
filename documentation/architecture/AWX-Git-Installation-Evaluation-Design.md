# AWX existing Git for Windows evaluation design

Status: Superseded five-part approach retained below for historical traceability. The simplified design in the final section governs current implementation. Internal design, not customer execution instructions.

## Scope and objectives

AWX-002.2.3.2 evaluates an existing installation without installing, upgrading, repairing or uninstalling Git. Establish identity, paths, version, origin, authenticity, integrity, security suitability and required executable availability. Eligibility is provisional until AWX-002.2.5 functional verification. Preserve capability-based reuse and version-pinned acquisition, Windows PowerShell 5.1 Desktop x64, manual AWX scope and deferred Ansible/version lifecycle work.

## Evaluation sequence

| Activity | Objective |
|---|---|
| AWX-002.2.3.2.1 | Identify and inventory the existing installation |
| AWX-002.2.3.2.2 | Establish trusted software reference evidence |
| AWX-002.2.3.2.3 | Verify installed software authenticity and integrity |
| AWX-002.2.3.2.4 | Evaluate software security suitability |
| AWX-002.2.3.2.5 | Establish eligibility for reuse and continuation |

## Trust methodology

An authenticated installer is not proof of the current installed files. Some legitimate bundled executables lack individual Authenticode signatures. A locally calculated hash without a trusted comparison value is inventory, not authenticity evidence.

Support three evidence routes: (1) previously authenticated installation records linked to a trusted installed-file manifest and current comparison; (2) an authenticated official matching reference distribution, extracted with trusted tools, with equivalence of packaging and relevant files established; (3) trusted organizational software distribution/integrity records satisfying equivalent requirements. No route is automatically sufficient. Missing or inconsistent evidence blocks reuse until resolved.

Verify required executables and relevant runtime dependencies, resolution paths and execution-affecting configuration. Use absolute executable paths; absolute paths alone do not secure DLL or subprocess resolution. Entire-installation auditing is not a required objective; user repositories and unrelated configuration are excluded. Exact dependency scope and safe execution environment remain to be designed.

## Initial inventory design

No candidate Git utility may execute during initial inventory. Use trusted Windows PowerShell and native inspection facilities. Collect metadata, hashes and signature information without treating observations as proof of trust.

| Parameter | Purpose and acquisition |
|---|---|
| ComputerName | Automatically observed local NetBIOS name; customer confirms physical host |
| GitExecutablePath | Intended candidate from AWX-002.2.2; customer selects if ambiguous |
| ExecutionApproved | Boolean true for read-only execution; false optional preparation |

| ID | Verification activity |
|---|---|
| GIT-I01 | Windows platform and intended host |
| GIT-I02 | PowerShell version, edition and architecture |
| GIT-I03 | Administrative privileges |
| GIT-I04 | Validate supplied Git executable path |
| GIT-I05 | Establish installation root |
| GIT-I06 | Inspect relevant installation registry records |
| GIT-I07 | Inspect executable version metadata without executing |
| GIT-I08 | Identify required bundled executable paths |
| GIT-I09 | Collect file sizes and SHA-256 checksums |
| GIT-I10 | Inspect Authenticode signature information |
| GIT-I11 | Identify relevant runtime files and path-related risks |
| GIT-I12 | Report inventory and outstanding trust requirements |

Use established pinned caller/invocation/implementation architecture. Elevated Windows PowerShell 5.1 x64 on intended physical host, any working directory, anonymous HTTPS script retrieval from raw.githubusercontent.com, temporary scripts under $env:TEMP, local read and temporary write permissions. Retain private evidence locally. No persistent configuration changes.

## Requirements traceability

| Requirement | Activity |
|---|---|
| GIT-R01, R02 | .2.1 |
| GIT-R03 | .2.1 metadata, confirm after trust verification |
| GIT-R04 | .2.2–3 |
| GIT-R05 | .2.3 |
| GIT-R06 | .2.4 |
| GIT-R07 | .2.1 |
| GIT-R08 | AWX-002.2.5 |
| GIT-R09 | .2.5 and AWX-002.2.5 |

## Open design and research questions

Reference distribution format, trusted extraction method, packaging equivalence, runtime dependency scope, trusted comparison method, security advisory criteria, handling unavailable reference artifacts, and safe execution controls remain pending. No minimum supported Git version established. Do not assume extraction with approved Windows-native tools is feasible without verification. No new research execution, scripts, software acquisition or infrastructure changes authorized by this design publication.

## Documentation lifecycle

Publish approved customer procedures and scripts incrementally; keep technical investigations and alternatives separate from customer instructions. Record sanitized observed results in verification/AWX-Clean-Rebuild-Verification.md and continuation status in documentation/current-state-index.md. Independently verify each publication. Customer does not perform internal acceptance or documentation administration.


## 2026-12-09 — Approved simplified readiness design

Replace the five customer evaluation activities with one AWX-002.2.3.2 readiness check. Retire proposed GIT-I01–12 as a separate customer procedure and GIT-IR01–08 as a separate improvement package. No persistent JSON, additional evidence directory, manual hash transfer or reordering AWX-002.3. Use console evidence and existing pinned caller/invocation/implementation architecture.

The implementation automatically discovers conventional candidates and permits explicit selection if ambiguous. Inspect version metadata without executing untrusted utilities. Evaluate release suitability, sufficient trusted origin and installed integrity evidence, required utilities and functional capabilities after trust is established. Do not treat metadata, registry entries, file existence or unsigned-file hashes alone as trust. No comprehensive software auditing requirement; retain meaningful trust gates GIT-R01–09. GIT-A01–12 remain unchanged.

| Result | Meaning |
|---|---|
| READY | Required trust, security and capability checks passed; skip acquisition and installation; continue AWX-002.2.5 final verification |
| UPGRADE REQUIRED | Identified release demonstrably unsuitable; acquire approved release |
| INSTALLATION REQUIRED | No installation found after applicable discovery and confirmation |
| VERIFICATION FAILED | Ambiguous candidate, insufficient trust evidence, unsupported layout, inspection failure or unresolved suitability; stop or follow authenticated acquisition route |

Unknown is not equivalent to obsolete. No arbitrary minimum version or automatic latest-version requirement. No execution of untrusted utilities, automatic installation, upgrade or repair. AWX-002.2.5 remains final capability gate for both reuse and newly installed distributions. AWX-002.2.3.6 readiness disposition applies to both branches; conditional acquisition activities .3–.5 only when needed.

Detailed release/security policy and practical trust evidence mechanism remain unresolved. Develop and review those before releasing an executable readiness check. A reference release tested in research is not automatically a security baseline. No scripts or runtime results published by this design change.

## 2026-12-09 — Accepted minimum release policy

The administrator accepts Git for Windows 2.56.1.2 as the minimum project-supported version for manual AWX. This supersedes the earlier no-minimum policy. Earlier versions require upgrade under project policy, not necessarily because they are vulnerable. Equal or later versions proceed to remaining trust, security and capability checks; never automatically downgrade. Unknown versions fail verification. Approved acquisition reference: v2.56.1.windows.2, Git-2.56.1.2-64-bit.exe, subject to authentication and security suitability before use. No automated lifecycle management. Existing installed-file trust mechanism remains unresolved; minimum version alone cannot authorize READY.

## 2026-12-27 — AWX-CD-001A.3 conditional preparation implementation

R02 remains the existing trusted-installation functional prerequisite gate. READY skips acquisition and setup; below minimum or confirmed absent triggers conditional official acquisition; failed or suspect/ambiguous evaluation stops for review. The Ubuntu preparation guide now completes AWX-002.2.3.3–.6 and AWX-002.2.4 with the approved exact release asset, official SHA-256, Windows Authenticode signature and proposed expected publisher/timestamp verification, separate execution authority, native setup and exit status, and post-install R02 READY. No silent downgrade, trust bypass, automatic repair or automatic latest release. Existing Git origin still requires administrator trust. Actual signature and installation are unqualified until native Windows testing; review current upstream pin security/availability in AWX-CD-001A.4.

GitExecutablePath is now carried by the customer-selected session value across readiness, Ubuntu trust/ISO and R11 seed preparation; use the exact path reported by GIT-V02. Same conventional discovery rules and explicit choice apply, with standard installation location a recommendation, not a mandatory requirement. R11 derives OpenSSL from the chosen distribution; rejects absent, ambiguous, redirected, wrong-layout or version-invalid candidates; inherits the existing known-answer and password transport protections. No additional configuration file, no change to accepted minimum or guest payloads. Historical evidence is not rewritten.
