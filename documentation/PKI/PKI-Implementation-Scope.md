# PKI implementation scope and organization

Revision R01 | PKI-001.2 and PKI-001.3 | Approved 2026-12-26; consolidated 2026-12-27. Implementation pending. See [requirements](PKI-Requirements.md), [roadmap](PKI-Implementation-Approach.md) and [release design](../architecture/Infrastructure-Release-and-Distribution-Design.md).

## Approved implementation responsibilities

| ID | Decision |
|---|---|
| PKI-SCOPE-001 | PowerShell shall remain the native Hyper-V infrastructure provisioning technology. Its implementation shall be designed for independent administrator execution and future orchestration through AWX-managed Ansible, without duplicating the underlying provisioning logic. |
| PKI-SCOPE-002 | Use AWX as the primary orchestration candidate for PKI guest configuration and verification. |
| PKI-SCOPE-003 | Develop client-independent, reusable Ansible implementation logic. |
| PKI-SCOPE-004 | Establish a limited AWX execution readiness milestone before relying on Ansible jobs. |
| PKI-SCOPE-005 | Retain manual offline CA operations and native certificate lifecycle management. |
| PKI-SCOPE-006 | Preserve independent PKI operation and recovery when AWX is unavailable. |
| PKI-SCOPE-007 | Require automated documentation generation and validation as part of implementation. |
| PKI-SCOPE-008 | Introduce automation incrementally and defer unrelated infrastructure automation. |

| Component | Responsibilities |
|---|---|
| PowerShell | Host preflight, validated client parameters, provisioning VM/disks/media, NoCloud seed, start and host/guest identity verification; structured observed evidence |
| Ubuntu Autoinstall / NoCloud | Install approved OS using generated target-specific media/input; verify actual OS and access |
| AWX | Orchestrate approved scoped Ansible jobs, project/inventory/credentials, execution environment and tracking |
| Ansible | Guest discovery/preflight, approved prerequisites, storage, service accounts, software, DNS, CA service configuration, client/trust/renewal configuration, monitoring, backup verification, independent tests and generated documentation |
| Native PKI tools | Authorized root/issuer key operations and signing, routine issuance/renewal/revocation; protected native recovery |
| Administrator | Approve target/changes, offline root operations, sensitive initialization/recovery and architecture decisions |

Reuse reviewed AWX provisioning capabilities via parameterized PowerShell, preserving published AWX scripts and historical verification. Do not rerun AWX-specific scripts against PKI without validated adaptation. Initially execute PowerShell independently, then AWX-managed guest activities; future AWX-to-Windows orchestration invokes the same validated provisioning logic rather than duplicating it. Provider portability: isolate Hyper-V-specific code; AWS deployment is deferred. Do not impose cloud production controls on the development profile; protect keys and trust regardless.

### AWX readiness (PKI-004)

AWX-001–009 reference operation and persistence verified; AWX-010 deferred. Before depending on AWX, review the existing [localhost smoke test](../../ansible/playbooks/awx-smoke-test.yml) and approved SCM revision, execution environment and dependencies; configure a scoped project and isolated localhost inventory; run smoke test and verify version/Python and job result; configure dedicated target inventory/credentials; verify strict SSH trust, target identity and read-only connectivity; execute reviewed read-only discovery. No broad controller transition. If readiness fails, preserve evidence and review an independent/manual alternative before proceeding. AWX-010 overlap does not establish AWX-010 completion. No changes to legacy PKI, existing cluster/database or unrelated AWX resources.

Evaluate a read-only Codex-to-AWX REST API proof of concept within PKI-004 only after separate authorization. Proposed: execution environment with authorized Main LAN access, independently verified TLS, restricted read-scoped OAuth token via protected credentials, retrieve version/projects/inventories/job templates/history, retain sanitized result. No current verified connectivity; no API credential creation, configuration or job launch authorized by this proposal. A custom MCP server is not a prerequisite. See [AWX 24.6.1 API authentication](https://docs.ansible.com/projects/awx/en/24.6.1/rest_api/authentication.html) and [API reference](https://docs.ansible.com/projects/awx/en/24.6.1/rest_api/api_ref.html).

Candidate AWX templates: Discover and Validate (read-only), Install and Configure (explicitly authorized changes), Verify (read-only), Generate Documentation (artifact generation), Verify Recovery (read-only). Introduce only when needed. Limit target/inventory and credentials; review code/versions, prevent secrets in logs/diffs/artifacts, distinguish read-only jobs from check-mode simulation. Installation/configuration must generate and validate their documentation automatically; a separate regeneration job is not a substitute. Root private keys must not enter AWX/GitHub/Kubernetes. Issuing keys remain in the protected approved PKI custody, not in job artifacts. Restrict management privilege; AWX is not the CA. Issuance and native renewal are independent of AWX availability.

## Approved documentation and repository requirements

| ID | Requirement |
|---|---|
| PKI-DOC-001 | Separate reusable implementation code from client-specific configuration and generated artifacts. |
| PKI-DOC-002 | Maintain independent PowerShell provisioning components capable of future Ansible orchestration. |
| PKI-DOC-003 | Establish one authoritative client configuration source without duplicate manual configuration. |
| PKI-DOC-004 | Organize authored documentation by infrastructure component. |
| PKI-DOC-005 | Generate documentation from verified, structured infrastructure observations. |
| PKI-DOC-006 | Validate generated documentation against actual infrastructure state. |
| PKI-DOC-007 | Store client documentation and verification evidence in an approved persistent client workspace. |
| PKI-DOC-008 | Prevent unauthorized disclosure of client information and secrets. |
| PKI-DOC-009 | Maintain implementation, configuration, software and artifact traceability. |
| PKI-DOC-010 | Independently verify authorized GitHub publication. |
| PKI-DOC-011 | Preserve existing approved documentation and historical verification evidence. |
| PKI-DOC-012 | Introduce repository structure and documentation capabilities incrementally. |
| PKI-DOC-013 | Provide a self-contained client implementation package that does not depend on Secure Headway-specific infrastructure or internal development documentation. |
| PKI-DOC-014 | Maintain a clearly defined configuration and execution interface suitable for future orchestration by the Secure Headway Infrastructure Manager. |

The requirements supplement the [documentation framework](../framework/Documentation-Framework-Design.md), DOC-RUNBOOK-001, applicable CLIENT-001–013 and INFRA-001–015. PKI-DOC-013 concerns the subsequent release phase; PKI-DOC-014 concerns interface design now, not development of a graphical product. No full documentation framework acceptance or broader transition implied.

### Shared development repository — prospective layout

```text
provisioning/hyperv/
  scripts/
  templates/
ansible/
  README.md
  playbooks/                 # existing awx-smoke-test.yml retained; add pki/ as needed
  roles/
  inventories/examples/
  templates/documentation/
  schemas/
  verification/
documentation/
  architecture/
  framework/
  PKI/                       # approved requirements, approach, scope, future architecture/runbook/guides/verification
  current-state-index.md
  [existing AWX and other documentation unchanged]
verification/                # existing AWX verification unchanged
```

Create directories and artifacts only when needed. No empty placeholders; no relocation of existing AWX paths or duplication of implementation logic. The Git repository contains shared code and templates, approved design and sanitized reference evidence; a future release-only distribution is separate.

### Client-private configuration and artifacts

One authoritative, versioned, validated client configuration source; derive PowerShell inputs and Ansible inventory rather than maintain conflicting duplicate manual inputs. Actual client configuration, generated inventories, credential references, private results and recovery material stay outside the shared Git checkout. Exact format/path and validation mechanism determined in PKI-002, not a centralized configuration platform.

Illustrative client workspace: Configuration/; Documentation/PKI/; Verification/PKI/; ExecutionHistory/; protected Recovery/PKI/. Keep secrets in appropriate protected stores; restrict recovery material separately. Generate/validate documentation and persist it outside temporary AWX execution containers and the managed PKI VM. Prefer existing authorized management storage over a new storage service. Select and validate output destination, transfer and access control during implementation; prove integrity/readback and persistence before acceptance. AWX job history or workflow artifact references may aid correlation but do not replace durable client files. See [AWX job isolation](https://docs.ansible.com/projects/awx/en/24.6.1/administration/isolation_variables.html) and [workflow artifacts](https://docs.ansible.com/projects/awx/en/24.6.1/userguide/workflows.html).

### Evidence and documentation pipeline

```mermaid
flowchart TD
  A[Authorized inputs and revision] --> B[PowerShell or Ansible activity]
  B --> C[Allowlisted observed evidence]
  C --> D[Independent infrastructure tests]
  D --> E[Generate client Markdown and diagrams]
  E --> F[Validate against observations and screen disclosures]
  F --> G[Persist private artifacts and inspect manifest]
  G --> H[Authorized sanitized reference publication and readback]
  D -. failure .-> X[Stop dependent work; retain protected evidence]
  F -. failure .-> X
  G -. failure .-> X
```

Include implementation ID, client/environment/target scope privately, exact Git revision/provenance, configuration revision, software versions, execution time, job ID when applicable, observed/expected assertions, PASS/FAIL/REVIEW REQUIRED, limitations, next action, artifact manifest and SHA-256. Never overwrite historical results when regenerating current reports. Validate documentation semantic accuracy, completeness, links, scope, source and status; failure of required verification, generation, storage or publication blocks acceptance. Preserve necessary failed evidence privately. Screen additions for secrets and unauthorized private data; Git ignore rules are only a safeguard. Do not give managed nodes Git write credentials. Publish only approved sanitized artifacts, independently read back exact published content. Customers see standalone instructions, concise progress/status and actionable failures; detailed client-local diagnostics remain available without exposing internal development history.

All configuration, release resolution, storage and verification interfaces are prospective until reviewed and tested. No infrastructure, credentials or executable changes by this document.
