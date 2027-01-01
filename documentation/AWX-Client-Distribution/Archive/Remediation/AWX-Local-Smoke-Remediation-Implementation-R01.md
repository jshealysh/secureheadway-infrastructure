# AWX local smoke-project remediation — implementation R01

**Status:** Authoritative source remediation and offline checks PASS; native Windows, fresh isolated installation, actual job and recovery qualification pending. No customer release archive. No Hyper-V, AWX or PKI VM altered by this implementation work.

## Approved architecture

The unchanged 720-byte smoke playbook (SHA-256 16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5) is verified on the host and guest, created as immutable ConfigMap secureheadway-awx-smoke-16618f2857b9 and mounted as one read-only regular file with subPath in the existing web and task containers. The pinned Operator CR extra volume and both mounts use block YAML. No new service, port, PVC, image, Git repository or customer-only installer. Manual project local_path secureheadway-awx-smoke; no SCM URL/revision/credentials. Normal job attribution and actual runtime image evidence remain required. Mount and project evidence are not byte attestation of a running job.

## Changed producer revisions

- AWX-008 R09 / guest R06: verify exact local bytes, server dry run, create-only ConfigMap, identity and mount/readback.
- AWX-009 R07 / guest R03: same checking definitions and original UID across restart.
- AWX-010 R02: manual local project, explicit live evidence before and after actual job; actual project/job API readbacks.
- AWX-011/012 R03 / probe R02: pinned AWX-009 definitions and coherent lineage; retain all prior final host/job/output/TLS/recovery gates.
- Recovery runbook R03 / utility R02: digest-bound archive, regenerate local ConfigMap before native restore, receipt includes new ConfigMap UID. Old archive schema is not silently accepted. Corrected existing inconsistent clean recovery guest pending-marker precondition: both modes stop on unexpected pending mutation.
- Local launcher R02 / inventory R02: exact 40 components, 26 mappings. Historical script revisions retained.
- Local qualification staging procedure extracts exact Git blobs into a private directory; 56 files plus authenticated manifest. No customer packaging or release creation.

## Offline verification performed

The independent offline fixture verifies all 40 component digests/bytes/blob hashes, all 26 activity maps, all 56 manifest file entries, selected Bash and Python syntax, equality of shared smoke/manifest/receipt-check definitions, exact playbook, valid immutable ConfigMap and block-YAML volume/mount geometry, rejection of wrong source/UID, writable or unexpected files, and native recovery manifest/UID binding. The exact mounted-file inspection code was executed on a temporary ordinary directory; no Kubernetes or AWX runtime was exercised. The unchanged components and old script bytes remain preserved. Source-level evidence only; native PowerShell parser/execution, K3s mount, project discovery, Ansible job, job-correlated EE, backup/export/import/restore/restart and closure must pass on the isolated environment. The native test fixture is included; not run in this environment.

Follow [local qualification](../Previous-Qualification-Revisions/AWX-Local-Qualification-R01.md); do not mix evidence sets or execute against an existing reference/PKI VM.
