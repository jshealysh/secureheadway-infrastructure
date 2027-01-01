# AWX local qualification R19 — CLIENT-019 objective-based verification

## Decision and evidence

**CLIENT-019 (approved)** — Each installation verification activity shall be limited to the checks necessary to demonstrate its stated objective. Additional engineering, security qualification and diagnostic procedures remain separate unless necessary to establish installation safety or operational readiness.

Baseline R18, commit `c3be5f5860754c5c6a0757ee0f36160693fe5c5a`. The operator demonstrated AWX job 2 Successful, five tasks, localhost-only clean recap, Ansible 2.15.12 and Python 3.9.19. R18 later observed job 3 with exact CRI manifest/config mapping PASS and read-only guest observation PASS. The same attempt advanced through successful-job/event waiting, then failed because the completed job API object lacks `become_enabled`. These are native observations, not a complete automated smoke or engineering qualification PASS. Retain the original evidence without modification.

AWX 24.6.1's JobTemplateSerializer exposes `become_enabled`; JobDetailSerializer/JobSerializer/JobOptionsSerializer do not. UnifiedJobSerializer exposes `job_args`, and the runner callback serializes its command to that field. AWX's RunJob builds the privilege-escalation option from the model's become setting. R07 keeps the strict template privilege guard and separately checks the actual runner arguments for engineering qualification; it does not fabricate a missing job property or persist raw runner arguments. Reviewed upstream version: https://github.com/ansible/awx/tree/24.6.1 (awx/api/serializers.py, awx/main/tasks/jobs.py, awx/main/tasks/callback.py).

## Scope and implementation

- AWX-010 functional: reuse the latest manual job for the exact verified template on the selected controller if it completed after AWX-009. No launch by the script, no live observer, no synchronization window, no SSH or sudo. If no job exists, follow the guide to launch once. A failed/latest wrong job is not replaced by older success. Wait for complete events; verify real successful status, exact matching project, inventory, configured pinned EE, isolated Run settings, no job credentials, five expected stdout tasks and clean localhost recap. Current template options and dedicated localhost settings are read before and after verification.
- Functional schema `AWX-010-R06-functional`, six SMOKE-V01–V06 results, five distinct hashed supporting records (host, project, job, stdout, settings). Exact selected VM/configuration/AWX-009 lineage and verified HTTPS, read-only token workflow, pending markers, source hashes recorded by AWX-008/009 and no secrets retained. Do not assert a historical job container digest from a configured EE. Functional observation does not consume the old partial capture records.
- AWX-011/012 R07 require functional schema and matching artifacts, retain live guest checks including current exact local smoke source, host topology, storage, Kubernetes, AWX operator, database, TLS, recovery receipt and backup disposition, and exact pointer-only closure. Old records remain; incompatible schema/revision excluded from automatic record selection.
- Engineering qualification is a separate explicit operation below. All positive runtime identity, CRI, source-bracketing, same-boot and time window checks from R18 remain, with revised job/template privilege verification. It is not a customer smoke/closure dependency. Release qualification must still capture actual runtime and exercise independent recovery, rather than equate functional success to release qualification.
- The exact 720-byte smoke playbook (SHA-256 `16618F2857B92D3CDBC0603BD4BDD2C6707D055892B0791EA42B3B32063669E5`), R05 guest probe and all AWX-001–009 producers remain unchanged. Launcher R13 authenticates source and component closure; R19 manifest supersedes R18.

## Separate engineering verification (not a customer installation step)

Use a qualification target only, existing verified dedicated job template, no concurrent test jobs, and an authorized new temporary Read-scope token. On the authenticated Hyper-V host with the intended selected installation:

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-010-Engineering'
```

Confirm prerequisites, enter the temporary token at the hidden prompt, select the dedicated template, authorize observation, and respond to native SSH/sudo prompts. Wait for RUNTIME OBSERVER READY before launching one new dedicated smoke job. Wait for Successful and the capture prompt, then press Enter. The engineering path retains the original pre/post immutable source checks, exact positive generated pod identity, job-correlated container ID, fixed CRI endpoint and immutable digest mapping, same boot and timing, completed API job and exact native stdout. It verifies the actual runner command without retaining raw job arguments. A successful run emits an independent `AWX-010-EngineeringObserved-*.json` with `AWX-010-R06-engineering` schema and linked hash-checked artifacts. It cannot be used in place of the functional smoke observation for final verification. Revoke the temporary token after either success or failure. Do not rerun the job simply to complete the routine installation.

## Native continuation

Pull the approved release using the existing repository workflow. Reuse job 3 if it remains the latest eligible successful job with complete output; use a fresh temporary Read token. No new job or template is required in that case. Run AWX-010, then AWX-011 and AWX-012 after the respective PASS and applicable backup/recovery decisions. Do not claim native R19 verification or recovery qualification until actual results are supplied.
