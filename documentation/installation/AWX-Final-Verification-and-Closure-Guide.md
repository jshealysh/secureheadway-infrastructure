# AWX-011/012 — Final Verification and Installation Closure Guide

## 1. When to run

Complete AWX-001 through AWX-010 for the same intended installation. Run these commands from the authenticated local installation directory in elevated Windows PowerShell 5.1 on the physical Hyper-V host. Use AWX-002.3 to resume your intended installation in a new session.

Do not execute fresh-install qualification on existing reference or PKI VMs. Stop on FAIL or REVIEW REQUIRED. Use only the original evidence from this installation.

## 2. Initial backup and recovery

Creating an independently protected initial backup after AWX-010 is recommended. Follow the [AWX Recovery Runbook](../operations/AWX-Recovery-Runbook.md#candidate-execution-procedure) if you choose to create one. Complete independent export, decryption/key availability verification and transient backup staging finalization before final verification. A fresh installation does not need to restore its own backup.

AWX-011 asks you to select the actual backup disposition: verified protected copy, deferred or not verified. For a protected copy, use the retained non-secret independent backup verification evidence and the actual independently verified ciphertext digest from the recovery procedure. Do not claim verified backup without completing those checks.

For a restored installation only, retain the actual sanitized recovery observations, including expected selected data and synthetic credential decryptability. The script verifies the matching native restore lineage and prompts for those operator observations. Retain restore staging for receipt verification; do not delete it or skip applicable checks. A restart is not disaster recovery and final verification does not establish RPO/RTO.

<a id="2-retain-actual-existing-observations"></a>

## 3. Verification evidence

AWX-010 automatically saves its observation, actual job output, project and settings records in the selected installation's Verification directory. AWX-011 discovers matching functional smoke observations automatically. It does not require live job-container evidence. If there is more than one matching attempt, select the intended record from the displayed list.

Keep all original records. Do not create or edit verification JSON, substitute example digests, or repeat a job just to fill in a form. Only independent backup/recovery facts that cannot be inferred by the installer require separate actual evidence or operator confirmation.

<a id="3-obtain-immutable-verified-components-development"></a>

## 4. AWX-011 — Verify

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-011'
```

Select the actual backup disposition when prompted. Respond to native SSH and sudo prompts. The verifier checks the original installation evidence, actual smoke job, Hyper-V identity, disks, storage, Kubernetes, Operator, AWX, stable database identity, installed smoke source and exact HTTPS certificate. No installer, restart, repair or smoke job is executed.

Expected: **PASS** and a new AWX-011-Verification record in the selected installation's Verification directory. If verification fails, retain the evidence and correct the underlying problem; do not edit the records.

## 5. AWX-012 — Close

Only after AWX-011 PASS:

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-012'
```

The script discovers the final verification record (select the intended record if several exist), rechecks its evidence and current health, then displays the exact local installation pointers.

Confirm removal only if the displayed Process and User pointers belong to the completed installation. This removes only those pointers, not the VM, disks, SSH keys, configuration, backup or verification files. Declining records DEFERRED; any conflict or incomplete cleanup requires review.

Expected: **PASS** (pointers removed or already absent) or **DEFERRED** (cleanup declined), with a new closure record. The retained installation can be selected again using AWX-002.3.

## 6. Verification and qualification

Final verification and closure apply only to the selected installation. Independent recovery and customer release qualification are separate. Do not interpret final verification PASS as customer distribution approval.
