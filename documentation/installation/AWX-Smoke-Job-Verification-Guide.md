# Secure Headway — AWX Smoke Job Verification Guide

Verify that AWX can run the supplied Ansible playbook on localhost in the approved execution environment. No managed infrastructure is changed. All technical evidence is collected by the installation verification script.

## AWX-010.1 — Verify controller readiness and authorized target

AWX-009 must have passed. Sign in to the intended AWX controller using its verified HTTPS URL and administrator account. Stop if a browser certificate warning appears. Use the elevated Windows PowerShell 5.1 session on the Hyper-V host and the selected installation.

Use a dedicated smoke project, inventory and template in an authorized organization. Reuse an existing object only if its settings match; do not modify shared resources or delete default/demo objects. The names below are recommended defaults.

## AWX-010.2 — Configure or verify smoke project and execution environment

In the AWX web interface:

1. Open **Resources → Projects → Add**.
2. Configure the following fields and save.

| Field | Value |
|---|---|
| Name | AWX Installation Smoke Project |
| Organization | Your selected organization |
| Source Control Type | Manual |
| Playbook Directory | secureheadway-awx-smoke |

Verify the project shows **OK**. AWX-008 installed the local read-only project; do not enter a Git URL, SCM credential or revision. If the directory is missing, stop.

3. Open **Administration → Execution Environments**. Locate **AWX EE 24.6.1**. Confirm its Image is exactly:

```text
quay.io/ansible/awx-ee:24.6.1@sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b
```

Reuse the approved entry if available. Otherwise create a dedicated execution environment with that exact image, no registry credential, and Pull only if not present. Do not edit an existing shared or Operator-managed entry or substitute a different image.

## AWX-010.3 — Configure isolated inventory and job template

### Inventory

1. Open **Resources → Inventories → Add → Add inventory**.
2. Name it **AWX Installation Smoke Inventory**, select your organization and save. Leave inventory variables empty.
3. Open its **Hosts** tab, select **Add**, name the enabled host **localhost**, and enter these two host variables:

```yaml
ansible_connection: local
ansible_python_interpreter: "{{ ansible_playbook_python }}"
```

Save. This inventory must have exactly one enabled host, no groups, no sources and no additional variables.

### Job template

Open **Resources → Templates → Add → Add job template**. Enter the following and save.

| Field | Value |
|---|---|
| Name | AWX Installation Smoke Test |
| Job Type | Run |
| Inventory | AWX Installation Smoke Inventory |
| Project | AWX Installation Smoke Project |
| Playbook | ansible/playbooks/awx-smoke-test.yml |
| Execution Environment | The approved AWX EE selected above |
| Limit | localhost |
| Credentials | None |
| Privilege Escalation | Off |
| Extra Variables, Tags and Skip Tags | Empty |
| Survey and all Prompt on Launch options | Off |
| Job Slices | 1 |
| Timeout | 120 seconds (recommended) |
| Concurrent jobs, schedules and webhooks | Disabled |

Leave other defaults unchanged. Use the installed controller's normal Kubernetes container-group execution; do not alter shared instance groups or job isolation settings to force a result. The script verifies the actual group and pod used by the job. If the installed controller uses a different execution context, stop for review.

## AWX-010.4 — Execute one controlled job

### Prepare temporary read-only access

The verification script reads the AWX API to collect technical evidence without using your administrator password.

1. In AWX open your user profile or **Access → Users → your user → Tokens**, then **Add**.
2. Give the token a recognizable description, leave Application empty (personal token), and select **Read** scope.
3. Save and copy the displayed token privately. Do not paste it into chat, a file, the terminal command line or the job.

### Verify and launch

On the Hyper-V host, run this command **before clicking Launch**:

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-010'
```

Follow the prompts: confirm completed host prerequisites, enter the temporary read-scope token at the hidden prompt, accept the default template name or enter your actual name, and authorize the observation. Use SSH and sudo passwords/passphrases only at their native prompts.

1. Wait for **RUNTIME OBSERVER READY** in PowerShell.
2. In AWX, open **Resources → Templates**, find the dedicated template and click its Launch rocket **once**. If an unexpected credential or override prompt appears, cancel and stop.
3. Open **Views → Jobs**, select the new job and wait for **Successful**.
4. After PowerShell captures the job container and asks you to continue, press Enter. The script retrieves the actual completed job and complete stdout, checks the runtime identity and collects post-job verification.

If the job or observer fails, stop and review. Do not manually launch additional jobs or replace evidence to get PASS. The observer has a bounded 180-second capture window; job startup and container observation must occur within that window.

## AWX-010.5 — Verify and retain evidence

The script automatically retains the actual project, job, source, approved execution-container identity, output and final smoke observation in the selected installation's Verification directory. No JSON creation, SHA-256 entry, downloads from the browser or manual API commands are required.

Expected: **AWX-010 PASS** and an evidence filename. The job Output should show all five tasks, Ansible and Python versions, and the following final result:

```text
=== END AWX Smoke Test: PASS ===
localhost : ok=5 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
```

Revoke the temporary token in your AWX user's Tokens tab after the script ends, whether it passes or fails. Keep private evidence locally; never publish tokens, passwords or private infrastructure data.

After PASS, follow the initial independent backup recommendation and then Section 14 of the [AWX Installation Runbook](AWX-Installation-Runbook.md#14-final-installation-verification-and-closure-awx-011012).

## Verification criteria

| Check | Required result |
|---|---|
| CD-A5-V01 | Selected installation, applicable host prerequisites, AWX-009 and authenticated HTTPS verified |
| CD-A5-V02 | Exact immutable local source before and after execution, matching manual project |
| CD-A5-V03 | Dedicated enabled localhost with exact host variables |
| CD-A5-V04 | Approved EE and actual job-correlated container manifest/config mapping |
| CD-A5-V05 | Isolated Run template, matching object IDs, no launch overrides or credentials |
| CD-A5-V06 | Exactly one newly launched successful job with matching source, template and EE |
| CD-A5-V07 | Five expected tasks, version markers and clean localhost-only recap |
| CD-A5-V08 | Actual non-secret evidence retained and linked to the selected installation |

Stop on FAIL or REVIEW REQUIRED. A configured image name alone is not runtime evidence; an unobserved container cannot pass. The script does not launch the job on your behalf.

Independent customer release qualification (CD-A5-V09) is separate from this installation check. A successful smoke job does not authorize PKI, managed infrastructure jobs or establish recovery capability.
