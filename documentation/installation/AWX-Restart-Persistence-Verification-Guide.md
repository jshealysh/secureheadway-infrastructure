# AWX Restart and Persistence Verification Guide

> **AWX-CD-001A.4 fresh-install development revision set:** R02 ISO trust/acquisition, R11 readiness, R09 VM preparation, R08 verification, AWX-006 R05 / AWX-007 R05 / AWX-008 R06 / AWX-009 R04; compatible earlier controllers unchanged. Native Windows syntax and clean runtime qualification remain pending. Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Restart-Persistence-Verification-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Restart-Persistence-Verification-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Restart-Persistence-Verification-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

[Return to Section 12](AWX-Installation-Runbook.md#12-verify-restart-and-persistence-awx-009)

## 1. Purpose

Verify that the installed AWX environment comes back automatically after a normal virtual machine shutdown and startup, with its existing PostgreSQL database and HTTPS configuration intact. No software installation, redeployment, password change, test database writes or service configuration changes are required.

## 2. Prerequisites

- AWX-008 R06 Step 8 PASS; retain all installation configuration and verification records.
- The target Ubuntu VM and AWX are running. Use the same Windows account and verified SSH trust as installation.
- The Hyper-V host account trusts the AWX certificate. Browser access works without a TLS warning.
- Before the restart, ensure no other users, running or queued jobs, or schedules will use AWX during the test. Do not restart other VMs or the Hyper-V host.

A previous successful manual restart is useful functional evidence, but does not replace the pre/post database comparison.

## 3. Run AWX-009 R04

On the physical Hyper-V host, open elevated Windows PowerShell 5.1 x64. Run the **same launcher once per activity**, three times in total. Review each PASS before proceeding. Enter SSH passphrases/passwords and sudo passwords only at native prompts.

<a id="run-awx-009-r01"></a>
<a id="run-awx-009-r04"></a>

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $commit = '9a98ecd5cc529a0f52e7e3ae6798a39f9b816728'
    $base = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$commit/documentation/installation/installation-runbook-scripts"
    $dir = Join-Path $env:TEMP ('AWX-009-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $pins = @{
        'AWX-009-R04.ps1' = '32D91E48D40D6AAA040BCB302392F29115429C91E54692ED8357759824F653D0'
        'AWX-009-Guest-R01.sh' = '7E2D99B73B0A619ECB9A40BDE80692F14015982EA185FB89CE8629ADA7C2AE0E'
    }
    try {
        foreach ($name in $pins.Keys) {
            $file = Join-Path $dir $name
            Invoke-WebRequest -UseBasicParsing -Uri "$base/$name" -OutFile $file
            if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $pins[$name]) {
                throw "Checksum mismatch: $name"
            }
        }
        $controller = Join-Path $dir 'AWX-009-R04.ps1'
        $guest = Join-Path $dir 'AWX-009-Guest-R01.sh'
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($controller,[ref]$tokens,[ref]$errors)
        if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        foreach ($name in $pins.Keys) {
            if ((Get-FileHash -LiteralPath (Join-Path $dir $name) -Algorithm SHA256).Hash -cne $pins[$name]) {
                throw "Pre-execution checksum mismatch: $name"
            }
        }
        Write-Host 'AWX-009 R04 script integrity and PowerShell syntax: PASS'
        & $controller -GuestScriptPath $guest
    } finally { Remove-Item -LiteralPath $dir -Recurse -Force }
}
```

The immutable commit includes both scripts. The controller checks the guest script again and independently verifies the transferred bytes inside Ubuntu before execution. No SSH trust or execution policy bypass.

## 4. Verification activities

<a id="awx-009-step-1"></a>

### AWX-009.1 — Verify prerequisites and record existing state

Run the launcher. It discovers the target from the existing installation configuration and evidence, checks VM/disk identity, OS and filesystem mount, K3s and operator readiness, AWX, PostgreSQL storage and images, NGINX, and guest/Windows HTTPS. It uses read-only PostgreSQL checks to record the database cluster system identifier, AWX database OID, fingerprint of the existing active administrator's record identity and fingerprint/count of migration history. No passwords, password hashes or application data are exported; the checks use only the credential environment already supplied to the PostgreSQL container. Active or queued jobs block preparation.

Expected: `=== END AWX-009 R04 | Step 1 | PASS ===`

<a id="awx-009-step-2"></a>

### AWX-009.2 — Restart the virtual machine

Run the launcher again. Review the target and authorize the normal shutdown and startup only when the system is idle. The script repeats the checks, compares the baseline, records a pending restart marker, and gracefully shuts down and starts only the target VM. It does not force power off or start/repair individual services.

Expected: `=== END AWX-009 R04 | Step 2 | PASS ===`

Step 2 PASS confirms the authorized Hyper-V shutdown/start and saved pre-restart guest proof; it is not yet the final recovery result.

<a id="awx-009-step-3"></a>

### AWX-009.3 — Verify automatic recovery and database persistence

Run the launcher again. Wait until Ubuntu has booted, then press Enter without manually starting services or mounting disks. Allow normal recovery (bounded K3s, operator and AWX readiness waits; progress messages may appear). The script verifies a new guest boot, matching pre/post database fingerprints, original disk/filesystem and PV/PVC identity, original operator/application identity, readiness of PostgreSQL, AWX and NGINX, and the exact HTTPS certificate and API response.

When prompted, open the normal browser at the displayed HTTPS URL and sign in as the AWX administrator. Confirm only if the login succeeded without a TLS warning; never enter the password into the script or ChatGPT.

Expected: `=== END AWX-009 R04 | Step 3 | PASS ===`

## 5. Evidence and stop conditions

The script stores AWX-009-Step-01.json through AWX-009-Step-03.json in the installation Verification directory and archives the matching restart marker on success. Earlier AWX records remain unchanged. The guest has separate AWX-009 evidence files. If anything fails, stop, retain the transcript and evidence, and review the failure. Do not delete/edit pending markers, force power off, reinstall, manually mount storage or start services to make verification pass. A pending restart without a completed Step 2 blocks replay. Step 3 can be retried after transient readiness trouble with its matching completed Step 2 and restart marker; no second restart is performed.

The fingerprint comparison verifies storage and selected existing database records, not every table, a backup/restore test, fault injection, or production high availability. The installation remains single-node. See [PostgreSQL 15 psql](https://www.postgresql.org/docs/15/app-psql.html) and [pg_controldata](https://www.postgresql.org/docs/15/app-pgcontroldata.html) for the read-only client and cluster identity utility. The local HTTPS certificate remains temporary until the separate PKI workstream.

## 6. Validation status

R01 reuses the validated AWX-008 R03 guest readiness checks without the software installation and mutation routines. Local Bash and embedded Python syntax, fixture-based read-only database fingerprint comparison, active job rejection, changed database/administrator/migration rejection, guest orchestration with new boot and stale attempt rejection, controller argument and pending/approval/TLS static checks PASS. These fixtures do not execute actual PostgreSQL, Hyper-V, AWX, SSH/SCP, or Windows PowerShell. The native syntax gate executes on the host before launching. All three R01 activities subsequently passed on the reference installation. Native execution, SSH/SCP, read-only PostgreSQL comparison, authorized graceful shutdown/start, new guest boot and automatic service recovery, exact HTTPS certificate/API and administrator login without a TLS warning passed. The controller confirmed matching pre/post PostgreSQL identity and selected existing records. Results are based on operator-supplied transcripts, not direct access or independent inspection of the local JSON evidence. The stated fingerprint and single-node limitations remain. No script revision changes were required for that historical reference execution. R02 compatibility-only controller changes are pending fresh-install qualification.

After Step 3 PASS, proceed to AWX-010 controller configuration and isolated test job.

R04 controller consumes matching R05 K3s/Operator and R06 application evidence, including the K3s pinned archive and NGINX preflight. Verification-only R01 guest bytes remain unchanged. Native runtime qualification of the revised chain is pending.
