# AWX local qualification R17 — AWX-010 runtime pod identity remediation

## Approved scope

Correct the authoritative runtime pod observer and final evidence validator. Keep the existing smoke playbook, security requirements, prior completed installation activities and operator workflow unchanged.

Baseline: qualification R16, commit `6901214144b412670f029ce766a47ab788dbcde2`. Operator reported the smoke job succeeded in the AWX interface, but the native observer stopped with `Unexpected AWX job pod identity`. The failed observation is not an AWX-010 PASS. The actual rejected pod name was not recorded in the prior output.

## Source reconciliation

The exact versioned upstream code establishes the expected naming behavior:

- [AWX 24.6.1 receptor task definitions](https://github.com/ansible/awx/blob/24.6.1/awx/main/tasks/receptor.py), Git blob `121b5502d9b2784e9fbdcd647665612d940b6337`: supplies base name automation-job-{job ID} and label ansible-awx-job-id.
- [Receptor v1.4.4 Kubernetes worker](https://github.com/ansible/receptor/blob/v1.4.4/pkg/workceptor/kubernetes.go#L341-L348), Git blob `44bcee49798a663b3506148c64544ae1b0d59818`: transfers the supplied pod name plus a hyphen to generateName, clearing the explicit name.
- [Kubernetes v1.37.4 name generator](https://github.com/kubernetes/kubernetes/blob/v1.37.4/staging/src/k8s.io/apiserver/pkg/storage/names/generate.go), Git blob `0b8afff0e9cfda9c58c39b8594a74ce9f2bb5230`: generates a five-alphanumeric suffix.

The old exact-name-only check rejected this expected generated form. The new guest probe R04 accepts the exact explicit name only with absent/empty generateName, or the exact job prefix plus five lowercase alphanumerics with the corresponding generateName. The positive decimal job label, stable UID and full pod identity remain required. Only bounded name-shaped metadata is printed for name mismatch diagnostics; no full pod dump, secrets or tokens. The generated-name field is retained in the runtime proof. Final controller R05 revalidates the same naming contract against the actual AWX API job ID. Evidence schemas advance to AWX-010 R04 and AWX-011/012 R05; incompatible previous smoke/final observations cannot qualify via this version. Prior evidence is not deleted or altered.

Single-job isolation, exact container identity, approved immutable execution image and actual CRI manifest/config mapping, container-group and work-unit checks, timestamps, same boot, native successful job and stdout, local source hashes, existing HTTPS/TLS, SSH and token controls remain enforced. No changes to deployment, recovery policy, infrastructure or the 720-byte smoke-test playbook (SHA-256 `16618F2857B92D3CDBC0603BD4BDD2C6707D055892B0791EA42B3B32063669E5`). Earlier AWX-001–009 producers and evidence retain their identities.

## Verification

- Guest Python compilation and [offline fixtures](../Engineering-Verification/tests/AWX-010-PodIdentity-Offline.py): PASS, 3 successful cases and 21 expected negative cases, including changed pod identity, wrong digest, unrelated job and invalid generated names.
- Independent source review: PASS, exact retained controller API/TLS/token, source, image/CRI and timestamp checks; syntax structure compared against the previous PowerShell tree-sitter diagnostics, with no new diagnostics. This is not native PowerShell parsing/execution.
- Manifest, active components and activity closure: PASS (57 files, 41 active component entries, 28 activity mappings); prior revisions retained; Git pull --rebase fixture with core.autocrlf=true validates all exact release bytes.
- [Native-only controller fixture](../Engineering-Verification/tests/AWX-010-PodIdentity-Native.Tests.ps1) supplied for subsequent Windows PowerShell execution; not run here. Live AWX capture and final verification, closure, independent protected backup/recovery and signed customer distribution are pending.

## Continue

Pull the release into the existing local repository and follow AWX-010 in the [Smoke Job Verification Guide](../../../installation/AWX-Smoke-Job-Verification-Guide.md). Do not repeat the earlier passed installation activities or edit scripts/evidence. Create a new temporary Read token, run the same launcher and launch the dedicated template only after the observer is ready. Revoke the token after completion or failure. Native successful runtime observation is required before proceeding.
