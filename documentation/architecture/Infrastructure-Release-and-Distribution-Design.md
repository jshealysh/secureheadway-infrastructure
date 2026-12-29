# Infrastructure release and distribution design

Revision R01 | REL-001–009 | Approved direction 2026-12-26; consolidated 2026-12-27. Release system implementation pending.

## Objective and sequencing

Deliver a versioned, client-independent infrastructure solution rather than require the client to access the complete Secure Headway development repository, modify implementation source, or copy the reference infrastructure. The client receives curated approved components and instructions, configures their own environment, executes provisioning/configuration/verification and receives automatically generated client documentation. The reference environment remains separate. This extends [ANSIBLE-CLIENT-001](Client-Independent-Ansible-Implementation-Design.md), CLIENT-001–013 and the approved [software lifecycle design](Software-Version-Lifecycle-Design.md); does not mark deferred requirements implemented.

1. **Current: PKI reference implementation** — implement PKI-001–010, parameterized PowerShell/Ansible, defined dependencies, release-compatible execution interfaces, verification and documentation. Use existing operational AWX after scoped readiness; retain independent bootstrap/recovery.
2. **After PKI: release packaging and distribution** — adapt the existing AWX bootstrap retrieval mechanism as needed, complete remaining AWX controller readiness work, package approved AWX and PKI components, manifests/integrity, release-only source and client instructions; review third-party rights/dependencies and delivery design.
3. **Independent client testing** — operator acts as a new client in separately authorized development/test infrastructure, obtains the distributed release, establishes different client configuration/trust, installs AWX independently, deploys PKI, verifies generated documentation, recreation and recovery. Protect existing Secure Headway reference infrastructure. No internal development repository access or source edits needed for the test.

No future graphical Infrastructure Manager, licensing/entitlement platform, AWS deployment or commercial readiness claim is authorized by this design. Detailed packaging, signing, transport, distribution and isolated client test execution require separate implementation approvals.

## Requirements

| ID | Requirement |
|---|---|
| REL-001 | Maintain separation between development and client distribution. |
| REL-002 | Generate releases from approved, version-controlled implementation revisions. |
| REL-003 | Maintain a release manifest identifying all required components and dependencies. |
| REL-004 | Support component retrieval from development sources or approved release packages. |
| REL-005 | Independently verify executable integrity before execution. |
| REL-006 | Preserve source provenance and distributed release identity. |
| REL-007 | Validate client installation without access to the internal development repository. |
| REL-008 | Authenticate release packages and manifests. |
| REL-009 | The Secure Headway Infrastructure solution shall provide an independently executable AWX installation and recovery capability that does not require an existing AWX instance, Ansible environment, PKI service or access to the internal Secure Headway development repository. The bootstrap implementation shall use approved release components and validated external software dependencies. |

## Development, distribution and execution

| Boundary | Responsibility |
|---|---|
| Development | Shared source, reviewed architecture, internal development/research and test history; approved reference evidence only as appropriate |
| Distribution | Curated versioned package or release-only authorized source, client-facing guides, validated component files and dependency/identity manifest; no private reference artifacts, unrelated history, secrets or internal repository credentials |
| Client execution | Private validated inputs, provisioning, AWX or independent supported execution, tests, generated client artifacts and protected recovery state |

Illustrative package: Start-Here.md, installation entry point, ReleaseManifest.json, configuration templates, Components/ (AWX bootstrap, provisioning, PKI; approved Ansible code/templates), client Documentation/ and Verification/. Do not create the package now. Awx playbooks can be synchronized from an authorized release-only source or a client-owned repository populated with verified release code; delivery selection pending. Delivered readable source is accessible to clients; separate licensing/IP and third-party redistribution design required. Do not promise concealment of delivered code.

Client selects supported component(s) and environment, provides approved inputs not safely discovered, validates prerequisites, installs or verifies compatible AWX, provisions VM and installs/configures PKI, authorizes offline root operations, verifies results and receives generated private documents. Client need not follow internal acceptance/diagnostic history; concise task/status and corrective instructions with local logs available. Actual OS media/NoCloud, VM/disks, CA keys, runtime evidence and client documentation are acquired/generated in the client's environment; never ship the reference VM, seed with reference secrets, CA identity, or other private state.

## Single authoritative AWX implementation (CLIENT-014, 2026-12-27)

[CLIENT-014](../SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-27--approved-single-installation-implementation-client-014) requires one authoritative AWX installation implementation for internal use and client distribution. Correct and verify deficiencies in the existing installation before release packaging; reuse the approved installation and verification components. Distinct logic is limited to packaging, distribution or independent execution where explicitly required. The historical direction not to change validated AWX scripts during release planning does not prohibit separately approved remediation of the authoritative development implementation. AWX-CD-001A correction scope and AWX-CD-001B qualification remain separately controlled; AWX-CD-002 is release dependency resolution/packaging, not a duplicate installer. This decision does not change PKI sequencing, release acceptance or authorization requirements.

## Dependency resolution and integrity

The existing AWX process downloads selected immutable Git commit/path references and verifies SHA-256; preserve these controls. In new reusable components separate dependency identification from retrieval. Developer mode resolves reviewed commit/path and verified bytes; release mode resolves approved packaged component identity/relative path and verified bytes or approved release source. Common execution and prerequisite logic unchanged where applicable. Do not embed a permanent internal source URL in new reusable executable logic or silently fall back to development/latest in release mode. Validate component identity and path confinement, dependency completeness and external-source approval; stop on absent/mismatched bytes. Do not blindly replace source commit identifiers used for provenance or prior-evidence validation.

Future manifest records release identity, each component logical ID/revision, approved source commit/path, distributed identity or path, exact SHA-256, prerequisites/dependencies and validated upstream references. Preserve both source provenance and actual distributed identity if release SCM commit differs. Include all transitive executable, template and role dependencies. Sign or independently authenticate manifest/package; checksum alone is insufficient if both checksum and file can be substituted. Preserve expected executable bytes (including line endings; verify packaged and transferred bytes before invocation). A release cannot depend on unmanifested internal Git retrieval. Approved upstream software may be acquired separately with exact release/provenance/integrity validation; package qualification tests availability. No assumption of air-gapped installation.

Example existing precedent: [AWX-009 guide](../installation/AWX-Restart-Persistence-Verification-Guide.md) retrieves pinned controller/guest scripts, verifies checksums and passes a local guest-script path into controller. Reuse compatible patterns or controlled adaptations; do not change validated AWX scripts now. Release packaging: select approved revision, inventory all dependencies, exclude unauthorized artifacts, create/verify manifest and bytes, authenticate package, test with internal repository inaccessible and approved upstream only, publish and independently verify authorized delivery.

## Independent AWX bootstrap (REL-009)

The existing [AWX runbook](../installation/AWX-Installation-Runbook.md) and AWX-001–009 reference verification form the starting point; AWX-010 remains deferred until its review/completion, with limited overlap during PKI-004. Package independent PowerShell/Hyper-V/Ubuntu/K3s/operator/AWX/PostgreSQL installation and recovery capability. New clients may install a new controller; clients with an existing compatible controller must validate connectivity, authentication, execution environment, authorized SCM and isolated job readiness. Confirm exact loaded versions/identity and state.

Avoid circular dependencies: bootstrap AWX independently without preexisting AWX, Ansible or PKI; establish verified temporary HTTPS trust until PKI available. When operational, AWX may orchestrate approved subsequent infrastructure activities (future Windows provisioning invokes native PowerShell, not duplicated provisioning logic). Preserve independent recovery and protected persistent data. AWX packaging does not automatically qualify external software availability, fresh-host installation, controller setup, recovery or client deployment. Verify separately.

## Client release acceptance

Use an explicitly authorized isolated client-like environment and clean configuration distinct from reference hostnames/network/trust. Test only the authenticated client release, approved external dependencies and client-facing guides; block access to internal development repository. Demonstrate new AWX bootstrap and verified project readiness, PKI provisioning/configuration, certificate lifecycle/trust, actual documentation generation and semantic validation, authorized repeat run, recreation/recovery of persistent identities, failure/negative cases and artifact integrity. Record limitations; do not claim commercial readiness based only on reference results or fixtures. Preserve protected reference infrastructure and obtain separate authorization for destructive tests. Each phase requires review and independent publication verification. See [PKI implementation approach](../PKI/PKI-Implementation-Approach.md).

## Independent customer documentation navigation (CLIENT-015, 2026-12-29)

[CLIENT-015](../SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-29--approved-independent-documentation-navigation-client-015) requires relative, bidirectional links from the installation roadmap to activities and their supporting guides. Package the required Markdown documents and assets with the intended relative paths (or validate the approved release layout); ensure no required navigation link points to the internal development repository or an excluded historical/internal file. Historical and immutable development-provenance references may remain in internal documentation, not in the required customer navigation path; separate or clearly identify them when curating the release. Preserve source and release integrity checks and approved external references. Test the actual unpacked bundle locally in Visual Studio Code with internal repository access unavailable: all roadmap activities, current procedure targets, return/previous/next links and optional/conditional branches, including direct deep-link entry. Check normal and failure/stop routes without executing installation logic merely to verify navigation. Record actual verification outcomes; source-level link checks alone do not satisfy the packaged-documentation gate.

## Customer-focused installation documentation (CLIENT-016, 2026-12-29)

[CLIENT-016](../SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-29--approved-customer-focused-installation-documentation-client-016) requires the client-facing instructions to be actionable, with required versions, checks, conditional missing-prerequisite resolution and automatically managed components clearly distinguished. Separate engineering provenance, internal approval/history, development repository URLs, publication procedures and release qualification evidence into internal records; the customer dependency list is [AWX External Dependencies](../architecture/AWX-External-Dependencies.md), and the retained [internal engineering reference](AWX-External-Dependency-Engineering-Reference.md) is not a required release document. Preserve required trust/integrity checks, effective dependency identities, operational stop conditions, and administrator authorization for actual configuration changes. Release curation must include all customer-required instructions and exclude internal-only material, while retaining required authenticated release manifests and executable dependency pins. Verify the actual customer bundle has no dependency on internal engineering documents or repository access, as required by CLIENT-014/015 and REL-009. This documentation-only correction does not authorize changed script logic, new dependency versions, live infrastructure actions or package creation.
