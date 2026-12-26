# Secure Headway Ansible

This directory is the shared, client-independent Ansible implementation area. Secure Headway is the reference validation environment, not a client's configuration baseline. The governing design is [Client-independent Ansible implementation design](../documentation/architecture/Client-Independent-Ansible-Implementation-Design.md); the first scoped reference workstream is [PKI](../documentation/PKI/PKI-Implementation-Approach.md).

## Intended organization

| Location | Purpose |
|---|---|
| `playbooks/` | Reviewed entry points for deployment, configuration, verification and recovery |
| `roles/` | Reusable infrastructure and documentation-generation logic |
| `inventories/` | Sanitized schema/examples only; real client inventory managed in its authorized private environment |
| `templates/` | Shared generated-documentation templates where appropriate |
| `verification/` | Reusable independent assertions, fixtures and document validation as approved |
| `schemas/` | Approved configuration/evidence/document contracts introduced as required |

Only `playbooks/` and this README currently exist as active source structure; further directories are created incrementally, not empty placeholders or claims of implementation. The existing AWX smoke test is retained unchanged. Do not run it or introduce PKI jobs until the relevant review/approval and target prerequisites are satisfied.

## Implementation contract

Use reviewed Git revisions; explicitly scope client/environment and target; validate inputs and protected assets before any changes; preserve persistent identities and state; verify actual infrastructure; generate and validate client-specific documentation as a required output; retain private evidence and publish only approved sanitized reference artifacts. All client-specific configuration and generated client deliverables stay in an authorized client location. Never commit secrets or CA private keys.

Authored architecture/runbooks are maintained under [documentation/](../documentation/current-state-index.md); detailed PKI artifacts are under [documentation/PKI/](../documentation/PKI/PKI-Implementation-Approach.md). The existing AWX documentation and scripts retain their authoritative paths. No executable PKI implementation or general AWX/Ansible transition is authorized by this README.
