# Secure Headway Infrastructure — AWX-CD-001A.5
## AWX Smoke Job Remediation — Implementation Record

Revision R01 | 2026-12-28 | Approved development documentation correction; actual controller and release qualification pending.

### 1. Authority and scope

On 2026-12-28 the administrator approved CD-F06.1 through CD-F06.5, explicitly retaining the existing smoke-test playbook unchanged. Reviewed development baseline [f85c5a61e9fa6880b70f26a43e0fba8afb48a800](https://github.com/jshealysh/secureheadway-infrastructure/commit/f85c5a61e9fa6880b70f26a43e0fba8afb48a800). CLIENT-014 and REL-009 govern a single authoritative AWX installation and independently executable customer release. Previous A.2 rejected changes, approved versions, historical AWX-001–009 verification, PKI sequencing, SW-VERSION-001–014 and SV-D02–14 deferral remain unchanged.

### 2. Correction dispositions

| ID | Published implementation | Remaining validation |
|---|---|---|
| CD-F06.1 | [AWX-010 R01 native smoke job verification guide](../../../installation/AWX-Smoke-Job-Verification-Guide.md), runbook Section 13 and roadmap/sequence links. | Actual configuration and execution on intended controller. |
| CD-F06.2 | Exact reviewed development commit and playbook SHA-256, explicit sync and full revision readback, no mutable fallback or launch override. | Actual project synchronization and job metadata. |
| CD-F06.3 | Isolated localhost inventory, Run template, credential-free local job, exact digest-bound preexisting EE reused when compatible. | Actual saved objects and job-correlated runtime image metadata. |
| CD-F06.4 | Five-task output, job status, identity, versions and recap, independent V01–V08 verification and failure actions. | Actual sanitized evidence; no inferred PASS. |
| CD-F06.5 | Same playbook and verification rules for release and scoped PKI-004 overlap. Release-only source resolution responsibility and separate V09 gate documented. | AWX-CD-002 source delivery, independent release smoke test and PKI-specific readiness. |

### 3. Source and existing evidence

- Existing playbook: [immutable source](https://github.com/jshealysh/secureheadway-infrastructure/blob/f85c5a61e9fa6880b70f26a43e0fba8afb48a800/ansible/playbooks/awx-smoke-test.yml), 720 bytes, Git blob SHA-1 `d2cb19fc17ebb6d959fcf9f3a501c74b4356ac11`, SHA-256 `16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5`.
- Prior review decoded and hashed the exact bytes and parsed YAML; structure and five-task checks passed. No native Ansible syntax check or AWX runtime test performed in the review.
- Existing AWX-008 guest R04 and approved dependency inventory retain AWX EE 24.6.1, Linux amd64 manifest digest `sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b`. No image changes.
- Historical Job 3 Successful at revision `d0aee1a0c59c56459a324e903874e2025fec0ffe`; Ansible Core 2.15.12, Python 3.9.19, localhost ok=5 changed=0 unreachable=0 failed=0. Preserved as historical evidence, not current AWX-010 or A.4 corrected-baseline PASS.
- Documentation-only correction: no scripts, playbook bytes, pins, reference infrastructure, controller records, credentials or job execution changed. No new client-side installation logic.

### 4. Continuation and qualification

Use the [current runbook](../../../installation/AWX-Installation-Runbook.md#13-configure-and-test-awx-awx-010). Do not assume the existing LAN controller has been accessed. Actual target authorization and execution remain separate. The guide defines V01–V08, all of which must pass for an AWX-010 operational result; V09 belongs to independent release qualification. AWX-CD-001B must repeat the smoke test from the clean corrected authoritative revision set. Existing reference runtime and PKI sequencing are unchanged.

Next: **AWX-CD-001A.6 — Independent Recovery Remediation**; then A.7 final verification, A.8 cumulative readback, AWX-CD-001B isolated qualification and AWX-CD-002 packaging under the approved release design. No actual client bundle or release readiness claim.
