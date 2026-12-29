# Secure Headway — AWX-010 Smoke Job Verification Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-010 activity list](AWX-Installation-Runbook.md#132-installation-activities) · [Previous: AWX-009](AWX-Installation-Runbook.md#12-verify-restart-and-persistence-awx-009)

**Revision:** R01 | **Date:** 2026-12-28 | **Status:** Approved manual procedure; native controller execution and clean-release qualification pending.

**Purpose:** Verify that the newly installed AWX controller can retrieve the approved project, execute Ansible and Python in the approved execution environment, and report a successful isolated job. This is a readiness test, not provisioning of managed infrastructure.

**Operator and target:** Use the authorized administrator workstation, the actual verified HTTPS URL of the installed AWX controller, and its authorized AWX administrator account. Only the intended controller may be changed. AWX-009 must have passed for that installation and compatible revision set. Do not rerun fresh-install steps on an existing reference or PKI VM. Confirm the scope before creating or synchronizing AWX objects or launching a job; no separate internal customer acceptance form is required.

**Source resolution:** The following development reference is for the approved authoritative implementation and AWX-CD-001B qualification. A customer release must use the independently verified source supplied by its release instructions; the Windows bundle does not automatically become an AWX project. If the approved source has not been supplied, stop. Do not require customers to obtain access to the internal development repository. The AWX-CD-002 release delivery method is not yet implemented or qualified.

## Approved smoke-test identity

| Item | Approved value |
|---|---|
| Development SCM URL | https://github.com/jshealysh/secureheadway-infrastructure.git |
| Development revision | `f85c5a61e9fa6880b70f26a43e0fba8afb48a800` |
| Playbook | [ansible/playbooks/awx-smoke-test.yml](https://github.com/jshealysh/secureheadway-infrastructure/blob/f85c5a61e9fa6880b70f26a43e0fba8afb48a800/ansible/playbooks/awx-smoke-test.yml) |
| File size | 720 bytes |
| SHA-256 | `16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5` |
| Git blob SHA-1 | `d2cb19fc17ebb6d959fcf9f3a501c74b4356ac11` |

The authoritative source was reviewed and its exact bytes verified. No new playbook or installer is introduced. The local job runs five tasks without fact gathering, privilege escalation, remote SSH or managed-host changes. Localhost means the AWX execution environment, not the Windows client, Ubuntu AWX host OS, or another managed host.

## Verification activities

Record the beginning of your private evidence record as `=== BEGIN AWX-010 R01 ===`. This is an operator evidence marker, not an additional playbook task. Apply the steps in order.

All named objects below are recommended scope/naming defaults, not required Secure Headway-specific values. Discover current objects through the verified authenticated AWX UI before creating anything. Select a designated existing organization or create an isolated verification organization only if needed and authorized. If a matching object exists, independently read back its fields and reuse only when compatible; conflicting or shared objects remain unchanged. An exact-name match is not proof of compatible contents. Do not delete/rename demo or default objects. Do not modify the Operator-managed global EE or existing default organization settings.

### AWX-010.1 — Verify controller readiness and authorized target

From the authorized administrator workstation, select the actual installation's verified HTTPS URL (customer-specific). Complete applicable AWX-009 Step 3 and retain its verification evidence. For the current reference, historical AWX-009 R01 PASS is distinct from current AWX-009 R06 qualification. Confirm target identity, expected AWX 24.6.1, trusted temporary certificate or applicable approved CA trust, a normal browser login without a warning, and correct administrator authority. No ignored HTTPS warnings, insecure flags, or password capture. If the certificate changed unexpectedly, independently verify the identity before continuing. Review current organizations, projects, inventory, EE, templates and execution capacity; select the narrow scope. No restart or service repair.

### AWX-010.2 — Configure or verify smoke project and execution environment

Suggested project name: AWX Installation Smoke Project. In AWX 24.6.1, open Resources → Projects. Select the matching dedicated project, or select Add and supply the following settings in a designated organization. Source control type Git; approved development SCM URL and exact branch/tag/commit field set to f85c5a61e9fa6880b70f26a43e0fba8afb48a800, not main or HEAD. Git main is the source of the reviewed commit but not the runtime selection. Source-control credential none for public read; if private, only a separately approved scoped read-only source credential, never a PAT in the URL or a job credential. No arbitrary refspec; if commit cannot be checked out, stop and review a controlled source reference. Clean enabled on this dedicated project only. Delete/reclone and track submodules disabled. Recommend Update Revision on Launch disabled after explicit successful exact-revision sync (historical moving-main setting not required); Allow Branch Override disabled. Cache timeout is not relevant with launch updates off. No unapproved changes to shared/global options. Saving a new project can initiate SCM synchronization; authorization to configure and retrieve the approved project is necessary before saving. Wait for successful update; inspect actual SCM revision and update output; verify the expected playbook appears. Record project ID, update job ID, status and full revision. Verify no unexpected dependency imports. Do not use a mutable fallback.

Approved EE identity (unchanged from A.4):

  quay.io/ansible/awx-ee:24.6.1@sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b

- Linux amd64 manifest digest d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b
- Index digest 89593d2a0268acacdbd1c075d8810ab50d961cf7769e36de19219bb6cb4efcc1
- Config digest f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217

Open Administration → Execution Environments. Inspect the existing AWX EE 24.6.1 registered by AWX-008 (name is not identity) and reuse it if its exact image field contains the approved child digest, access/organization and execution settings are suitable. If only a version-tagged or different-image EE exists, do not edit a shared/operator-managed image; propose a dedicated organization-scoped EE with the same approved digest. Pull only if not present is a recommended default; when a pull occurs it must use the approved digest, not a new tag. Public registry credential unnecessary. Failure/unavailability blocks launch; do not substitute another image. Confirm the actual execution context and how its image identity can be captured before launch; no change of instance groups or job isolation settings to force success. Review the [approved dependency inventory](../architecture/AWX-External-Dependencies.md) and current qualification limitations.

### AWX-010.3 — Configure isolated inventory and job template

Open Resources → Inventories. Create or reuse a dedicated static inventory, suggested name AWX Installation Smoke Inventory. On its Hosts tab add exactly one enabled host named localhost. No inventory sources, remote hosts, imported groups, or unrelated inherited variables. Set localhost host variables as follows and verify applicable inherited variables do not override them:

```yaml
ansible_connection: local
ansible_python_interpreter: "{{ ansible_playbook_python }}"
```

Do not use the shared infrastructure inventory or the historical empty ubuntu_servers group. Explicit local host plus exact limit ensures unambiguous host targeting. The playbook contains hosts: localhost and connection: local; the explicit inventory removes dependence on implicit-host behavior.

Open Resources → Templates; select Add → Add job template if a matching dedicated job template does not exist. Suggested template name: AWX Installation Smoke Test. Verify these saved fields before launch:

| Field | Recommended/required setting |
|---|---|
| Job type | Run; not Check (command could be skipped) |
| Inventory | Dedicated localhost-only inventory |
| Project | Exact immutable smoke project |
| Playbook | ansible/playbooks/awx-smoke-test.yml |
| Execution environment | Explicitly selected, exact approved amd64 image digest |
| Limit | localhost |
| Credentials | None (no machine, vault, cloud, container, or other job credentials) |
| Privilege escalation | Off |
| Extra variables / survey / tags / skip tags | Empty; survey disabled |
| Prompts on launch | Disabled for inventory, project revision, EE, credentials, limit, variables, job type and other overrideable fields |
| Forks / verbosity / slices | Existing defaults 0 / 0 / 1; no concurrent runs |
| Timeout | 120 seconds, historical recommended starting value; failure review if genuinely insufficient |
| Options | No schedule, webhook, relaunch automation, concurrent jobs, remote provisioning or new instance group |

Validate exact saved object IDs and settings. UI field labels may vary; confirm against native 24.6.1 UI or applicable version-specific API readback rather than guessing. No new API token is required. Any optional launch fields not present in the UI need no invented equivalent; verify the effective saved configuration and that no override can change the intended execution. If unexpected prompts/options or credentials are presented at launch, cancel and review.

### AWX-010.4 — Execute one controlled job

After confirming authorization for the intended controller and exact template, select Launch once from Resources → Templates. Open Views → Jobs and select the actual new job to examine its Details and Output. Record new job ID and start/finish/status; confirm the job uses the selected project, exact full SCM revision, selected inventory, template, playbook, limit and EE. Where the UI does not expose the full revision and IDs, use the supported authenticated read-only job detail endpoint `/api/v2/jobs/<actual-job-id>/` (substitute the actual numeric ID) in the same trusted browser session as appropriate; no credentials embedded in URLs or stored in evidence. Inspect runtime identity: determine the execution node/group and link the job to the actual container/pod used. For a resident verified execution container, correlate job context to the exact container runtime evidence; for a separately launched job pod, capture the exact job-correlated image spec and imageID while it exists. If needed, arrange a narrowly scoped read-only runtime observation before the short job starts, using the verified authorized guest. For a job positively correlated to a Kubernetes pod/container, use `sudo k3s kubectl -n <actual-namespace> get pod <actual-pod> -o jsonpath='{range .status.containerStatuses[*]}{.name}{"\t"}{.image}{"\t"}{.imageID}{"\n"}{end}'` from the authorized Ubuntu administration session, replacing the namespace and pod placeholders with their discovered names. Retain only the job-correlated container identity and digest. Runtime `imageID` can represent a manifest or config identity depending on runtime; resolve the identity through the approved digest chain and actual matching container metadata rather than assuming a config hash proves a manifest match. If execution occurs outside a separately identifiable pod, capture an equivalent job-correlated runtime observation; do not treat the controller task pod or a registry tag alone as proof. Do not inspect unrelated workloads, expose secrets, create new runtime agents, or infer actual image identity from only a mutable label. If exact runtime image identity cannot be correlated, record REVIEW REQUIRED and review evidence capture rather than fabricating a match. The controller's saved digest-bound EE configuration and recorded job EE ID are necessary, not independently sufficient proof of actual container bytes.

On success, inspect Output or download stdout (historical inline UI discrepancy). Require all five named tasks and expected markers, nonempty Ansible and Python version reports, and localhost only with ok=5, changed=0, unreachable=0, failed=0, skipped=0, rescued=0, ignored=0 (where recap exposes these fields). No unexpected delegated hosts or tasks. Job status Successful, not just green text; no unauthorized changes. AWX naturally writes job and administrative records to its own DB and syncs its project cache; these are expected, distinct from modifying managed hosts.

### AWX-010.5 — Verify and retain evidence

Display clear PASS / FAIL / REVIEW REQUIRED for each required check. Retain a sanitized local evidence record with target identity and timestamp, AWX version, matching AWX-009 record/revision, project and source update ID/status/revision, inventory/template/EE IDs and selected exact fields, actual EE runtime image/digest evidence and linkage, job ID/status/SCM revision, five task results, version reports and host recap, and downloaded stdout hash/file identity. No raw credential values, session cookies, API tokens, all-controller exports or private host inventory in public repository. Preserve full private output locally; sanitize only the copy suitable for publication. Do not manually edit verification records to obtain PASS. The customer follows the procedure and checks outcomes; no internal formal customer acceptance signature.

## Expected job evidence

The actual Output must show the existing tasks:

```text
TASK [Begin verification]
=== BEGIN AWX Smoke Test ===

TASK [Verify Ansible version]
Ansible version: <actual version>

TASK [Verify Python availability]
ok: [localhost]

TASK [Display Python version]
Python <actual version>

TASK [Complete verification]
=== END AWX Smoke Test: PASS ===

PLAY RECAP
localhost : ok=5 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
```

Illustrative fragments only, not actual output; version strings are observed, not new minimum requirements. Verify the complete stdout rather than formatting/spacing of the example. If inline output is unavailable, retrieve stdout through the native job Output download. Record its identity and SHA-256 (for example, Windows PowerShell `Get-FileHash -Algorithm SHA256 -LiteralPath 'path-to-downloaded-stdout.txt'` after substituting the actual path).

## Verification criteria

| Check | PASS condition | Failure behavior |
|---|---|---|
| CD-A5-V01 Target and HTTPS | Authorized intended controller, verified trust, AWX version, applicable completed AWX-009 | Stop on wrong target, unexpected cert, no validation or prerequisites. |
| CD-A5-V02 Source integrity | Exact reviewed commit, 720-byte playbook and known SHA-256 approved, actual project sync Successful with exact commit and expected playbook | Stop wrong revision, failed checkout or unexpected SCM dependencies. |
| CD-A5-V03 Inventory | Exactly one enabled localhost, connection local, expected interpreter; no remote sources or overrides | Stop before launch if inventory ambiguous or remote targets present. |
| CD-A5-V04 EE | Exact approved child digest in effective EE configuration; actual job-correlated runtime image evidence matches approved identity | Stop before launch if selection wrong or unavailable; REVIEW REQUIRED if runtime proof cannot be established. |
| CD-A5-V05 Template | Reviewed specific saved template, exact project/inventory/EE/limit, Run, no credentials/become/overrides/schedule | Stop unexpected prompts or shared-object conflicts. |
| CD-A5-V06 Job | New authorized job Successful; job ID, exact source, template and EE selection match; actual five expected tasks, localhost only | Failed/canceled/error/timeout/mismatch -> FAIL, retain evidence. Pending/never launched is not PASS. |
| CD-A5-V07 Output | Both markers; actual Ansible/Python versions; recap expected, no changes/errors/skips; any missing inline output verified by downloaded stdout | Stop if output missing or marker alone cannot substantiate success. |
| CD-A5-V08 Evidence | Required sanitized evidence available and validated against actual observed result; no secret publication | Missing required evidence -> REVIEW REQUIRED. |
| CD-A5-V09 Independent release | Later AWX-CD-002 release-local source resolution and approved dependencies; repeat clean test without access to internal dev repository | Remains deferred, do not mark A.5 release acceptance. |

A pass on the historical reference or its newly authorized smoke test does not qualify all A.4 changes. AWX-CD-001B must repeat the smoke procedure after clean corrected-baseline installation. A.5 may produce approved source documentation before runtime completion but AWX-010 runtime PASS is not asserted until actual evidence is reviewed.

**Result:** Record `=== END AWX-010 R01: PASS ===` in the evidence record only if CD-A5-V01–V08 pass; otherwise record FAIL or REVIEW REQUIRED and stop dependent installation verification. CD-A5-V09 is the distinct release-qualification gate. Do not mark AWX-011/012, release readiness or recovery passed based on this job alone. A prospective customer need only perform the verified steps and retain their private results.

After successful V01–V08, retain the actual private observations and stdout in the local structured record described in [AWX-011/012 R02 final verification and closure](AWX-Final-Verification-and-Closure-Guide.md#2-retain-actual-existing-observations). This does not rerun the job or replace the existing smoke checks. Manual current UI/runtime observations are not inferred from a green status alone. Native qualification pending.

## Distribution and PKI relationship

During A.5/AWX-CD-001B the existing development repository may supply the pinned smoke-test source. This is NOT the client's required source. In AWX-CD-002, resolve the identical approved smoke playbook using a supported release-only source/project delivery method with verified release provenance and byte identity. Do not require access to the development repo, its internal commit IDs as retrieval keys, an existing AWX/Ansible/PKI system, or a separate client-side implementation. Packaging/distribution must include the playbook and its verified identity and document project source preparation; actual approach (e.g., approved versioned release-only Git source or supported manual project staged to the AWX project store) is a separate review and test. A local folder on a client Windows workstation is not automatically available inside AWX. No promise that copying a ZIP alone makes AWX project files available. Retain the same playbook and verification rules.

PKI-004 may reuse applicable valid smoke-test evidence for controller/project/job baseline, without authorizing PKI target credentials, discovery, role execution or CA operations. Confirm target and evidence still applicable at that later step. General AWX-to-Ansible transition remains deferred. No change to independent PKI sequencing or REL-009 recovery requirement.

## Reference documentation

- [AWX Installation Runbook](AWX-Installation-Runbook.md)
- [AWX External Dependencies](../architecture/AWX-External-Dependencies.md)
- [Remediation implementation record](../AWX-Client-Distribution/AWX-CD-001A.5-AWX-Smoke-Job-Remediation-Implementation-R01.md)
- AWX 24.6.1 native [Projects](https://docs.ansible.com/projects/awx/en/24.6.1/userguide/projects.html), [Job Templates](https://docs.ansible.com/projects/awx/en/24.6.1/userguide/job_templates.html), [Execution Environments](https://docs.ansible.com/projects/awx/en/24.6.1/userguide/execution_environments.html), [Jobs](https://docs.ansible.com/projects/awx/en/24.6.1/userguide/jobs.html), [API Reference](https://docs.ansible.com/projects/awx/en/24.6.1/rest_api/api_ref.html).

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-010 activity list](AWX-Installation-Runbook.md#132-installation-activities) · [Previous: AWX-009](AWX-Installation-Runbook.md#12-verify-restart-and-persistence-awx-009) · [Next after PASS: AWX-011/012 (review backup recommendation)](AWX-Installation-Runbook.md#14-final-installation-verification-and-closure-awx-011012) · [Independent backup/recovery guidance](../operations/AWX-Recovery-Runbook.md#candidate-execution-procedure)
