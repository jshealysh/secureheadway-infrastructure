# AWX Restart and Persistence Verification Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-009 activity list](AWX-Installation-Runbook.md#122-verification-activities) · [Previous: AWX-008](AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008)

> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Prior A.4 partial-installation evidence requires its matching archived guides; never mix revision sets. Do not run candidate procedures on existing reference or PKI VMs. [Archived A.4 persistence guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/03096c3686e37d97d9f6465f76b5f7048a11aeda/documentation/installation/AWX-Restart-Persistence-Verification-Guide.md).

[Return to Section 12](AWX-Installation-Runbook.md#12-verify-restart-and-persistence-awx-009)

## 1. Purpose

Verify that the installed AWX environment comes back automatically after a normal virtual machine shutdown and startup, with its existing PostgreSQL database and HTTPS configuration intact. No software installation, redeployment, password change, test database writes or service configuration changes are required.

## 2. Prerequisites

- AWX-008 R08 Step 8 PASS; retain all installation configuration and verification records.
- The target Ubuntu VM and AWX are running. Use the same Windows account and verified SSH trust as installation.
- The Hyper-V host account trusts the AWX certificate. Browser access works without a TLS warning.
- Before the restart, ensure no other users, running or queued jobs, or schedules will use AWX during the test. Do not restart other VMs or the Hyper-V host.

A previous successful manual restart is useful functional evidence, but does not replace the pre/post database comparison.

## 3. Run AWX-009 R06

On the physical Hyper-V host, open elevated Windows PowerShell 5.1 x64. Run the **same launcher once per activity**, three times in total. Review each PASS before proceeding. Enter SSH passphrases/passwords and sudo passwords only at native prompts.

<a id="run-awx-009-r01"></a>
<a id="run-awx-009-r06"></a>

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $commit = 'b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f'
    $base = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$commit/documentation/installation/installation-runbook-scripts"
    $dir = Join-Path $env:TEMP ('AWX-009-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $pins = @{
        'AWX-009-R06.ps1' = 'A099AF0FB5145DD89E5FC4E46FC0B2D70FC27EBDAE085F9686E86744BC0B1FB6'
        'AWX-009-Guest-R02.sh' = '83F6139A85751D1AE4704ECE73E00CCEA4253F21C652A7A52ECFEA7788E02F3B'
    }
    try {
        foreach ($name in $pins.Keys) {
            $file = Join-Path $dir $name
            Invoke-WebRequest -UseBasicParsing -Uri "$base/$name" -OutFile $file
            if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $pins[$name]) {
                throw "Checksum mismatch: $name"
            }
        }
        $controller = Join-Path $dir 'AWX-009-R06.ps1'
        $guest = Join-Path $dir 'AWX-009-Guest-R02.sh'
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($controller,[ref]$tokens,[ref]$errors)
        if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        foreach ($name in $pins.Keys) {
            if ((Get-FileHash -LiteralPath (Join-Path $dir $name) -Algorithm SHA256).Hash -cne $pins[$name]) {
                throw "Pre-execution checksum mismatch: $name"
            }
        }
        Write-Host 'AWX-009 R06 script integrity and PowerShell syntax: PASS'
        & $controller -GuestScriptPath $guest
    } finally { Remove-Item -LiteralPath $dir -Recurse -Force }
}
```

The immutable commit includes both scripts. The controller checks the guest script again and independently verifies the transferred bytes inside Ubuntu before execution. No SSH trust or execution policy bypass.

## 4. Verification activities

<a id="awx-009-step-1"></a>

### AWX-009.1 — Verify prerequisites and record existing state

Run the launcher. It discovers the target from the existing installation configuration and evidence, checks VM/disk identity, OS and filesystem mount, K3s and operator readiness, AWX, PostgreSQL storage and images, NGINX, and guest/Windows HTTPS. It uses read-only PostgreSQL checks to record the database cluster system identifier, AWX database OID, fingerprint of the existing active administrator's record identity and fingerprint/count of migration history. No passwords, password hashes or application data are exported; the checks use only the credential environment already supplied to the PostgreSQL container. Active or queued jobs block preparation.

Expected: `=== END AWX-009 R06 | Step 1 | PASS ===`

<a id="awx-009-step-2"></a>

### AWX-009.2 — Restart the virtual machine

Run the launcher again. Review the target and authorize the normal shutdown and startup only when the system is idle. The script repeats the checks, compares the baseline, records a pending restart marker, and gracefully shuts down and starts only the target VM. It does not force power off or start/repair individual services.

Expected: `=== END AWX-009 R06 | Step 2 | PASS ===`

Step 2 PASS confirms the authorized Hyper-V shutdown/start and saved pre-restart guest proof; it is not yet the final recovery result.

<a id="awx-009-step-3"></a>

### AWX-009.3 — Verify automatic recovery and database persistence

Run the launcher again. Wait until Ubuntu has booted, then press Enter without manually starting services or mounting disks. Allow normal recovery (bounded K3s, operator and AWX readiness waits; progress messages may appear). The script verifies a new guest boot, matching pre/post database fingerprints, original disk/filesystem and PV/PVC identity, original operator/application identity, readiness of PostgreSQL, AWX and NGINX, and the exact HTTPS certificate and API response.

When prompted, open the normal browser at the displayed HTTPS URL and sign in as the AWX administrator. Confirm only if the login succeeded without a TLS warning; never enter the password into the script or ChatGPT.

Expected: `=== END AWX-009 R06 | Step 3 | PASS ===`

## 5. Evidence and stop conditions

The script stores AWX-009-Step-01.json through AWX-009-Step-03.json in the installation Verification directory and archives the matching restart marker on success. Earlier AWX records remain unchanged. The guest has separate AWX-009 evidence files. If anything fails, stop, retain the transcript and evidence, and review the failure. Do not delete/edit pending markers, force power off, reinstall, manually mount storage or start services to make verification pass. A pending restart without a completed Step 2 blocks replay. Step 3 can be retried after transient readiness trouble with its matching completed Step 2 and restart marker; no second restart is performed.

The fingerprint comparison verifies storage and selected existing database records, not every table, a backup/restore test, fault injection, or production high availability. The installation remains single-node. See [PostgreSQL 15 psql](https://www.postgresql.org/docs/15/app-psql.html) and [pg_controldata](https://www.postgresql.org/docs/15/app-pgcontroldata.html) for the read-only client and cluster identity utility. The local HTTPS certificate remains temporary until the separate PKI workstream.

## 6. Validation status

R01 reuses the validated AWX-008 R03 guest readiness checks without the software installation and mutation routines. Local Bash and embedded Python syntax, fixture-based read-only database fingerprint comparison, active job rejection, changed database/administrator/migration rejection, guest orchestration with new boot and stale attempt rejection, controller argument and pending/approval/TLS static checks PASS. These fixtures do not execute actual PostgreSQL, Hyper-V, AWX, SSH/SCP, or Windows PowerShell. The native syntax gate executes on the host before launching. All three R01 activities subsequently passed on the reference installation. Native execution, SSH/SCP, read-only PostgreSQL comparison, authorized graceful shutdown/start, new guest boot and automatic service recovery, exact HTTPS certificate/API and administrator login without a TLS warning passed. The controller confirmed matching pre/post PostgreSQL identity and selected existing records. Results are based on operator-supplied transcripts, not direct access or independent inspection of the local JSON evidence. The stated fingerprint and single-node limitations remain. No script revision changes were required for that historical reference execution. R02 compatibility-only controller changes are pending fresh-install qualification.

After Step 3 PASS, proceed to AWX-010 controller configuration and isolated test job.

R06 consumes matching R06 K3s/Operator and R08 application evidence, including the unchanged K3s and NGINX pins. R02 guest preserves all normal persistence checks and revalidates the exact native restore receipt, bound staging claim, restored AWX identity and private encryption-key identity for recovery mode. The recovered target gets its own pre-restart baseline; old VM/database infrastructure IDs need not match the source. Native qualification is pending.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-009 activity list](AWX-Installation-Runbook.md#122-verification-activities) · [Previous: AWX-008](AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008) · [Next after PASS: AWX-010](AWX-Installation-Runbook.md#13-configure-and-test-awx-awx-010)
