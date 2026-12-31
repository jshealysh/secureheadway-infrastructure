# Secure Headway — AWX Smoke Job Verification Guide

Verify that AWX can run the supplied Ansible playbook on localhost in the approved execution environment. No managed infrastructure is changed. All technical evidence is collected by the installation verification script.

## AWX-010.1 — Verify controller readiness and authorized target

AWX-009 must have passed. Sign in to the intended AWX controller using its verified HTTPS URL and administrator account. Stop if a browser certificate warning appears. Use the elevated Windows PowerShell 5.1 session on the Hyper-V host and the selected installation.

Use a dedicated smoke project, inventory and template in an authorized organization. Reuse an existing object only if its settings match; do not modify shared resources or delete default/demo objects. The tables below follow the AWX 24.6.1 screens. Use the existing **Default** organization for a fresh installation, or an existing authorized organization of your choice. Use the same organization for the smoke project and inventory, and for a dedicated execution environment if one is needed. The object names below are recommended defaults; if you choose different names, select your actual objects in later steps.

## AWX-010.2 — Configure or verify smoke project and execution environment

### Project

Open **Resources → Projects**. If the dedicated smoke project already exists, open it and compare its settings with the following table. Otherwise click **Add**.

Complete the main form (above **Type Details**) in this order.

| Field | Value |
|---|---|
| Name | AWX Installation Smoke Project |
| Description | Optional; leave blank or enter a brief description |
| Organization | Default (or your existing authorized organization) |
| Execution Environment | Leave blank/default for a new project; select the approved EE explicitly in the job template |
| Source Control Type | Manual |
| Content Signature Validation Credential | Leave blank for this verified local project |

Selecting **Manual** displays the **Type Details** section.

| Field | Value |
|---|---|
| Project Base Path | Read-only; expected `/var/lib/awx/projects`. Do not change it. |
| Playbook Directory | Open the drop-down and select `secureheadway-awx-smoke`. |

Click **Save**. Check **Resources → Projects**: the project should show Type **Manual** and Status **OK**.

AWX-008 installed the local read-only project. Do not create another directory, upload a playbook, configure a Git URL, or select an SCM credential or revision. If the Playbook Directory is not offered, check whether the existing dedicated smoke project already uses it. Reuse that project only if its settings match; otherwise stop for review.

### Execution environment

Open **Administration → Execution Environments**. Open **AWX EE 24.6.1** if present and check its **Details**, particularly the **Image** and registry credential. The approved image is exactly:

```text
quay.io/ansible/awx-ee:24.6.1@sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b
```

If the approved image is already registered without a registry credential and available to your project, reuse that entry. Do not edit a shared or Operator-managed execution environment.

Only if an approved entry is unavailable, click **Add** and complete the form:

| Field | Value |
|---|---|
| Name | AWX Installation Smoke EE (recommended) |
| Image | Copy the full approved image value above, including its digest |
| Pull | Only pull the image if not present before running. |
| Description | Optional |
| Organization | Default (or the same authorized organization as the smoke project) |
| Registry credential | Leave blank |

Click **Save** and verify the exact **Image** on **Details**. Do not substitute a different image or add a registry credential. Use the actual approved entry's name when selecting the execution environment below.

## AWX-010.3 — Configure isolated inventory and job template

### Inventory

Open **Resources → Inventories → Add → Add inventory**. Do not choose Add smart inventory or Add constructed inventory. Reuse only a matching dedicated inventory.

| Field or section | Value |
|---|---|
| Name | AWX Installation Smoke Inventory |
| Description | Optional |
| Organization | Default (or the same authorized organization as the project) |
| Instance Groups | Leave empty; use the controller's normal execution group |
| Labels | Leave empty |
| Options → Prevent Instance Group Fallback | Leave unchecked (default) |
| Variables | Leave empty; the default YAML document marker `---` is acceptable |

Click **Save**.

### Host

From the saved inventory, open its **Hosts** tab and click **Add**. This opens the host form for the currently selected inventory; you do not need to select an inventory again.

| Field | Value |
|---|---|
| Name | localhost |
| Description | Optional |
| Variables | Select **YAML** and enter the two variables shown below |

In the **Variables** editor, enter exactly:

```yaml
ansible_connection: local
ansible_python_interpreter: "{{ ansible_playbook_python }}"
```

Click **Save**. On the saved host's **Details** page, check the host availability switch is **On**. If the dedicated localhost host is Off, switch it On. The Add host form does not have a separate Enabled field.

Return to the inventory. Confirm **Hosts** contains exactly one enabled host named localhost, **Groups** is empty and **Sources** is empty. Do not add an IP address, remote host, credentials, other variables or inventory sources.

### Job template

Open **Resources → Templates → Add → Add job template**. Do not choose Add workflow template. If a matching dedicated job template already exists, verify its settings instead of creating a duplicate.

Complete the job template form. For every displayed **Prompt on launch** checkbox, leave it unchecked. The table follows the screen's field order; the Execution Environment and Playbook selectors become available after selecting the Project.

| Field | Value |
|---|---|
| Name | AWX Installation Smoke Test |
| Description | Optional |
| Job Type | Run |
| Inventory | AWX Installation Smoke Inventory |
| Project | AWX Installation Smoke Project |
| Execution Environment | Select the approved execution environment verified in AWX-010.2 |
| Playbook | Select `ansible/playbooks/awx-smoke-test.yml` from the drop-down |
| Credentials | Leave empty |
| Labels | Leave empty |
| Variables | Leave empty; the default YAML document marker `---` is acceptable |
| Forks | 0 (default) |
| Limit | localhost |
| Verbosity | 0 (Normal) |
| Job Slicing | 1 |
| Timeout | 120 seconds (recommended) |
| Show Changes | Off (default) |
| Instance Groups | Leave empty; use normal controller execution |
| Job Tags | Leave empty |
| Skip Tags | Leave empty |

**Source Control Branch** is not displayed for the manual smoke project. If it appears, stop and review the project selection rather than entering a branch.

In the **Options** section, leave all six checkboxes unchecked:

| Options checkbox | Setting |
|---|---|
| Privilege Escalation | Unchecked |
| Provisioning Callbacks | Unchecked |
| Enable Webhook | Unchecked |
| Concurrent Jobs | Unchecked |
| Enable Fact Storage | Unchecked |
| Prevent Instance Group Fallback | Unchecked |

Click **Save**. Do not click Launch yet.

On the saved template, use these tabs to confirm the remaining settings:

| Tab | Check |
|---|---|
| Details | Verify the saved project, inventory, EE, Playbook, Limit and Job Type |
| Schedules | No schedules |
| Survey | No survey questions; if the Survey toggle is displayed, it must show **Survey Disabled** |

Use the installed controller's normal Kubernetes container-group execution; do not alter shared instance groups or job isolation settings to force a result. The script verifies the actual group and pod used by the job. If the installed controller uses a different execution context, stop for review.

## AWX-010.4 — Execute one controlled job

### Prepare temporary read-only access

The verification script reads the AWX API to collect technical evidence without using your administrator password.

Open **Access → Users**, select the user account you are currently signed in as (normally admin for a fresh installation), then open the **Tokens** tab and click **Add**.

| Field | Value |
|---|---|
| Application | Leave blank (personal access token) |
| Description | AWX Installation Smoke Verification (recommended) |
| Scope | Select Read, not Write |

Click **Save**. The **Token information** dialog displays the **Token** value and expiry. Copy only the Token privately while it is displayed; it is shown only once. Close the dialog. Do not paste it into chat, a file, the terminal command line or the job. Enter it only at the hidden verification prompt below.

### Verify and launch

On the Hyper-V host, run this command **before clicking Launch**:

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-010'
```

Follow the prompts: confirm completed host prerequisites, enter the temporary read-scope token at the hidden prompt, accept the default template name or enter your actual name, and authorize the observation. Use SSH and sudo passwords/passphrases only at their native prompts.

1. Wait for **RUNTIME OBSERVER READY** in PowerShell.
2. In AWX, open **Resources → Templates**, select the dedicated template and click **Launch** on its Details page (or the Launch rocket in the list) **once**. If an unexpected credential or override prompt appears, cancel and stop.
3. AWX opens the new job's **Output** page. Wait for **Successful**. If you leave the page, open **Views → Jobs** and select that same job. The task count and output can take a short time to populate.
4. After PowerShell captures the job container and asks you to continue, press Enter. The script verifies completion and waits for AWX event processing automatically (up to 120 seconds plus a bounded API read), retrieves complete stdout, checks the runtime identity and collects post-job verification. Do not launch another job while it waits.

If the job or observer fails, stop and review. Do not manually launch additional jobs or replace evidence to get PASS. The observer has a bounded 180-second capture window; job startup and container observation must occur within that window.

## AWX-010.5 — Verify and retain evidence

The script automatically retains the actual project, job, source, approved execution-container identity, output and final smoke observation in the selected installation's Verification directory. No JSON creation, SHA-256 entry, downloads from the browser or manual API commands are required.

Expected: **AWX-010 PASS** and an evidence filename. The job Output should show all five tasks, Ansible and Python versions, and the following final result:

```text
=== END AWX Smoke Test: PASS ===
localhost : ok=5 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
```

After the script ends, whether it passes or fails, open **Access → Users → your user → Tokens**, select the temporary token by its description, click **Delete**, and confirm deletion of that token only. Clear its copied value from your clipboard. Keep private evidence locally; never publish tokens, passwords or private infrastructure data.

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
