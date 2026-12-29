# AWX-011/012 — Final Verification and Installation Closure Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-011/012 activity list](AWX-Installation-Runbook.md#14-final-installation-verification-and-closure-awx-011012) · [Previous: AWX-010](AWX-Installation-Runbook.md#13-configure-and-test-awx-awx-010)

R02 | Development candidate | 2026-12-29

> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.

[Return to AWX Installation Runbook](AWX-Installation-Runbook.md#14-final-installation-verification-and-closure-awx-011012)

## 1. When to run

Only after the coherent corrected AWX-001–010 sequence has passed for the **same** intended installation. AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08 and AWX-009 R06 are the evidence producer revisions. AWX-010 R01 manual smoke job remains unchanged. The historical reference result or prior revision does not qualify this chain. Do not run on existing reference or PKI VMs for candidate testing.

Use elevated Windows PowerShell 5.1 x64 on the physical Hyper-V host, under the installation account. Choose your real configuration and evidence paths, not reference examples. Verify requires matching configuration, original evidence, active healthy VM, native SSH/sudo prompts and actual customer-observed host and smoke-test records. It reads existing data and writes new private non-secret verification records only; it does not install, restart, repair, launch jobs or change trust. Close requires an exact AWX-011 PASS record and repeats bounded read-only health observation before requesting consent to remove pointers. No VM or installation artifact is removed.

For fresh installation the initial protected backup is the approved recommendation after AWX-010; follow [Recovery R02](../operations/AWX-Recovery-Runbook.md#candidate-execution-procedure) or explicitly record deferred/not verified status. A fresh installation does not require restoration of its own backup. If a backup was made, complete its approved independent export and transient backup staging finalization before final verification; unresolved staging or failed recovery is not silently bypassed. A restored installation requires actual independently protected archive and recovery evidence, matching native restore receipt, key and selected data observations, and applicable new target AWX-009/010. Retain restore staging for receipt verification; controlled retirement remains a separate qualification blocker before distribution. No default RPO/RTO guarantee.

## 2. Retain actual existing observations

AWX-010 already requires a local evidence record. Do not repeat the smoke job to fill out an invented form. Keep distinct local private, non-secret files within this installation's Verification directory:

- Actual host prerequisite and health evidence (required issues resolved).
- Actual sanitized job/project/template/inventory/EE details, observed through the authenticated UI/API, including saved objects and exact approved source and status.
- The native downloaded job stdout (complete, not screenshots or manually typed expected output).
- Actual job-correlated execution-container identity evidence and digest chain, from AWX-010.4. If a config digest is observed, establish its corresponding reviewed manifest through the actual correlated image metadata; do not simply copy the approved manifest value. If not demonstrable, record REVIEW REQUIRED.
- When applicable, privately sanitized evidence of protected backup export/hash/key availability or restoration/identity/current stable state. Do not put archive bytes, key values, secret names/values requiring protection, credentials, cookies, API tokens or raw sensitive exports into these files.

The following JSON shape is a local record for machine-readable observed fields from AWX-010, not an internal customer approval form. Create a new `AWX-010-Observed.json` in Verification by filling in actual observations, never mark an unobserved check OBSERVED_PASS. Values shown as empty strings or zero are deliberately incomplete placeholders that fail verification. Record the actual start/finish UTC timestamps, matching VMId, VMConfiguration.json SHA-256, AWX-009-Step-03.json SHA-256, controller URL and explicit job details exactly as discovered. For CD-A5-V01–V08 use OBSERVED_PASS only after the corresponding [approved smoke guide](AWX-Smoke-Job-Verification-Guide.md#verification-criteria) criterion has passed. Set HostPrerequisites and CurrentAuthenticatedAccess to OBSERVED_PASS only for actual resolved host evidence and currently verified AWX UI login. Record backup actual result (VERIFIED_PROTECTED_COPY, DEFERRED, or NOT_VERIFIED); for verified backup include its actual independently checked ciphertext SHA and evidence file. For restored target set RecoveryObserved to OBSERVED_PASS only after applicable native restore/selected data/key observations and applicable new target checks; include exact archive SHA and actual evidence file. Fresh mode leave the recovery-only fields empty. Do not store protected archive or credentials in the observation file.

```json
{
  "Schema": "AWX-010-R01-observed",
  "VMId": "",
  "ConfigurationSHA256": "",
  "RestartEvidenceSHA256": "",
  "Controller": "",
  "AWXVersion": "",
  "HostPrerequisites": "",
  "CurrentAuthenticatedAccess": "",
  "HostEvidencePath": "",
  "JobDetailsPath": "",
  "StdoutPath": "",
  "StdoutSHA256": "",
  "RuntimeEvidencePath": "",
  "Checks": {
    "CD-A5-V01": "",
    "CD-A5-V02": "",
    "CD-A5-V03": "",
    "CD-A5-V04": "",
    "CD-A5-V05": "",
    "CD-A5-V06": "",
    "CD-A5-V07": "",
    "CD-A5-V08": ""
  },
  "ProjectId": 0,
  "ProjectUpdateId": 0,
  "ProjectUpdateStatus": "",
  "ProjectRevision": "",
  "InventoryId": 0,
  "TemplateId": 0,
  "EEId": 0,
  "JobId": 0,
  "JobStatus": "",
  "JobRevision": "",
  "JobStartedUtc": "",
  "JobFinishedUtc": "",
  "Playbook": "",
  "Limit": "",
  "InventoryHost": "",
  "JobType": "",
  "EEImage": "",
  "RuntimeManifestDigest": "",
  "RuntimeJobId": 0,
  "RuntimeContainer": "",
  "BackupDisposition": "",
  "BackupArchiveSHA256": "",
  "BackupEvidencePath": "",
  "RecoveryArchiveSHA256": "",
  "RecoveryObserved": "",
  "RecoveryEvidencePath": ""
}
```

Use absolute local Windows paths (JSON uses escaped backslashes). For actual hashes use `Get-FileHash -Algorithm SHA256 -LiteralPath $actualPath`. The job status fields use native API values `successful`, job type `run`, exact playbook path and actual exact project revision/EE image defined in the smoke guide. The script checks record consistency, exact digest, task names, markers, version reports and localhost recap; operator-observed facts remain operator-observed and are not represented as an independent authenticated AWX API observation. The user need not publish private results.

## 3. Obtain immutable verified components (development)

The new source revision set is `b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f`. The original unchanged AWX-009 guest R02 is reused as a **hash-pinned read-only verification library**: AWX-011 guest probe loads only its reviewed definitions, excludes its stage entrypoint and checks actual runtime using the approved functions, preventing duplicate installation logic. Both guest files independently rehashed before root execution and only per-attempt non-secret proof written. No new external dependencies (existing Ubuntu Python 3, Windows/Ubuntu SSH, Hyper-V, K3s and AWX). Syntax and native execution must be qualified on Windows separately; do not use an execution-policy bypass.

```powershell
$ErrorActionPreference = 'Stop'
$source = 'b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f'
$base = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$source/documentation/installation/installation-runbook-scripts"
$work = Join-Path ([IO.Path]::GetTempPath()) ('AWX-011-012-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
$pins = @{
    'AWX-011-012-R02.ps1' = '1580704F949AFDC8C2068D240855A1A08641AD95098D8C8357378C2A498E6251'
    'AWX-011-Guest-R01.py' = '5DDD3B8BD5338D79D3A53DEE1C45181DF7C73D5AB880B0F80B4471759079F842'
    'AWX-009-Guest-R02.sh' = '83F6139A85751D1AE4704ECE73E00CCEA4253F21C652A7A52ECFEA7788E02F3B'
}
foreach ($file in $pins.Keys) {
    $destination = Join-Path $work $file
    Invoke-WebRequest -UseBasicParsing -Uri "$base/$file" -OutFile $destination
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $destination).Hash -cne $pins[$file]) {
        throw "Integrity mismatch: $file"
    }
}
$script = Join-Path $work 'AWX-011-012-R02.ps1'
$probe = Join-Path $work 'AWX-011-Guest-R01.py'
$library = Join-Path $work 'AWX-009-Guest-R02.sh'
$tokens = $null; $errors = $null
$null = [System.Management.Automation.Language.Parser]::ParseFile($script,[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw 'PowerShell syntax verification failed. Stop.' }
```

No network retrieval from internal dev repository is a customer requirement: AWX-CD-002 must use the authenticated local release component resolver. Do not run this development launcher as a release qualification.

## 4. AWX-011 — Verify

```powershell
$config = Read-Host 'Full path to retained InstallationConfiguration.json'
$observed = Read-Host 'Full path to actual AWX-010-Observed.json'
& $script -Action Verify -ConfigurationPath $config -ObservationPath $observed -GuestProbePath $probe -GuestLibraryPath $library
```

It checks both existing pointer scopes (never silently switches), current producer records (including host-only steps), actual linked hashes and tokens, absence of pending mutations, matching VM and disk topology, native strict SSH trust, guest/storage/K3s/Operator/AWX live health, database stable identity, HTTPS exact certificate, and correlated historical smoke observations. Historical restart proof is separately checked, not repeated after job activity. Exact pinned AWX-009 validation functions are reused; an incomplete backup or conflicting object may block. Stop on FAIL/REVIEW REQUIRED, retain prior records, correct through the applicable original guide; never edit records to obtain PASS. The final outcome includes actual initial backup disposition (not a recovery guarantee).

Expected: `AWX-011-Verification-<unique-id>.json` within Verification, with R02 PASS only if all required applicable checks pass; retain printed actual path. Verification refers to the selected environment, not independent release acceptance.

## 5. AWX-012 — Close

```powershell
$verified = Read-Host 'Full path to the exact AWX-011-Verification JSON just produced'
& $script -Action Close -ConfigurationPath $config -VerificationRecord $verified -GuestProbePath $probe -GuestLibraryPath $library
```

Use the same verified components and account. Close validates the prior successful record and exact evidence hash set, repeats live read-only health checks, prints the exact Process and User values of `SECUREHEADWAY_INSTALLATION_CONFIG`, rechecks them after explicit Y/N confirmation, and verifies actual removal. A decline gives DEFERRED and performs no removal; both already absent is idempotent for a validated installation. Conflicting/other-install pointers block without clearing either. Machine scope and all unrelated environment variables, VM, disks, configuration, SSH trust, backup material, ISO, logs and verification evidence remain unchanged. If one scope failed, report partial state with REVIEW_REQUIRED, inspect the actual closure record, resolve conflicts and repeat only after safety checks; never assume successful removal.

Other open shells can retain inherited values; close/reopen the affected shell before another installation. Retain `InstallationConfiguration.json`. For subsequent maintenance, explicit validated `-ConfigurationPath` works after pointers are absent. To reestablish both pointers follow [AWX-002.3 configuration recovery and ENV-001–013](AWX-Ubuntu-Installation-Preparation-Guide.md), using retained exact path and validation/authorization, not guessing or overwriting another active installation. Do not recreate VM/ISO artifacts merely to restore a pointer.

For a maintenance activity that needs the pointers, first run the explicit-path AWX-011 Verify action against the retained configuration/evidence (or the relevant original procedure's equivalent validated recovery). After PASS, in the same approved Windows account, check that neither current pointer names another installation, display the exact retained path, and authorize establishing the Process and User pointers. Execute the following only with `$config` set to that validated exact full path:

```powershell
$variable = 'SECUREHEADWAY_INSTALLATION_CONFIG'
foreach ($scope in @('Process','User')) {
    $old = [Environment]::GetEnvironmentVariable($variable,$scope)
    if ($old -and [IO.Path]::GetFullPath($old) -ine [IO.Path]::GetFullPath($config)) { throw 'Another installation is active; resolve before continuing.' }
}
if ((Read-Host "Restore Process and User pointers to $config (Y/N)") -ieq 'Y') {
    foreach ($scope in @('Process','User')) {
        $old = [Environment]::GetEnvironmentVariable($variable,$scope)
        if ($old -and [IO.Path]::GetFullPath($old) -ine [IO.Path]::GetFullPath($config)) { throw 'Pointer changed; stop.' }
        [Environment]::SetEnvironmentVariable($variable,$config,$scope)
        if ([Environment]::GetEnvironmentVariable($variable,$scope) -ine $config) { throw "Pointer verification failed: $scope" }
    }
}
```

This does not prove readiness by itself; follow the applicable maintenance or recovery prerequisites.

Expected: `AWX-012-Closure-<unique-id>.json`, actual ProcessAbsent/UserAbsent checks, and PASS or DEFERRED/REVIEW_REQUIRED. No customer formal signature or public upload required.

## 6. Verification and qualification

| Gate | Outcome |
|---|---|
| CD-A7-V01/V02 | Correct target, complete producer-specific evidence and no unresolved mutation |
| CD-A7-V03 | Current host and guest health, identity, storage, application and trusted HTTPS |
| CD-A7-V04 | Actual host and AWX-010 observation record, stdout hash/task/recap and mode-specific recovery proof |
| CD-A7-V05 | New private non-overwriting final evidence record |
| CD-A7-V06/V07 | Exact prior record, explicit scope-specific confirmation, cleanup status and retained config |
| CD-A7-V08 | Immutable development pins, coherent guides, explicit separate runtime and release gates |

Offline: Python compilation and nine static/source/fixture tests PASS. Native Windows PowerShell parsing/execution, native SSH and sudo, Hyper-V live checks, AWX output formatting / evidence collection and actual Process/User cleanup/reestablishment not executed. Test these on the isolated corrected-baseline target in AWX-CD-001B (including decline, wrong target, missing/mixed records, tampered hashes, pending marker, partial cleanup and restore); customer release qualification in AWX-CD-002. No changes to reference/PKI VMs, prior script revisions or smoke playbook. No new hardware/software minimum, no new dependency version, no automatic staging retirement or backup deletion.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-011/012 activity list](AWX-Installation-Runbook.md#14-final-installation-verification-and-closure-awx-011012) · [Previous: AWX-010](AWX-Installation-Runbook.md#13-configure-and-test-awx-awx-010)
