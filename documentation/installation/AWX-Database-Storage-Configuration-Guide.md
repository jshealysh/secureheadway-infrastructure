# Secure Headway — AWX Database Storage Configuration Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-004 activity list](AWX-Installation-Runbook.md#72-installation-activities) · [Previous: SSH-KEY](AWX-Installation-Runbook.md#6-configure-ssh-key-access--optional)

> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Database-Storage-Configuration-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Database-Storage-Configuration-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Database-Storage-Configuration-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

Supporting procedure for [Section 7 of the AWX Installation Runbook](AWX-Installation-Runbook.md#7-configure-dedicated-database-storage-awx-004).

## 1. Overview

AWX-004 creates and configures a dedicated disk for the future AWX PostgreSQL database. Ubuntu remains on its existing OS disk. Do not install PostgreSQL, K3s or AWX during this activity.

| Property | Configuration |
|---|---|
| Capacity and VHDX path | Read from the verified installation configuration created in AWX-002 |
| Permanent reference installation | 100 GiB database VHDX |
| Virtual disk type | Dynamic VHDX |
| Hyper-V attachment | SCSI controller 0, location 3 (OS disk at 0:0) |
| Partition | One GPT Linux filesystem partition |
| Filesystem | ext4, label AWX-PostgreSQL |
| Mount point | /var/lib/awx-postgresql |
| Persistence | Actual filesystem UUID in /etc/fstab |

The 40 GiB disk and 30 GiB PV described in the [research architecture](../architecture/AWX-Architecture.md#4-storage-and-startup-dependencies) are historical observations. The permanent reference installation selects 100 GiB. Customers can select another capacity during AWX-002; no capacity or path is hard-coded in the executable. PV capacity, the data subdirectory and K3s startup dependency are addressed in a later milestone.

## 2. Prerequisites

- AWX-003V R08 has passed for the intended VM. Start Ubuntu if it is off.
- Access the physical Hyper-V host in elevated Windows PowerShell 5.1 x64, using the Windows account that performed the installation.
- Keep the recorded installation configuration and installation-specific SSH trust file available. The controller supports the existing key or password login; no new SSH keys are required.
- Use an exclusive maintenance window. Close active guest work and do not attach, remove, resize or otherwise change disks, checkpoints, network settings or fstab concurrently.
- No database VHDX or database filesystem may already exist at the recorded destination when starting AWX-004.
- The target drive must have physical free space for the configured maximum database capacity. The VHDX remains dynamically allocated.

Ubuntu must have Python 3 and the standard storage utilities. If AWX-004.1 reports that sgdisk is missing, use the verified Ubuntu login and follow the [conditional signed Ubuntu utility procedure](../architecture/AWX-External-Dependencies.md#conditional-ubuntu-utilities) for gdisk only; record its actual version and repeat the read-only prerequisite step. Do not change unrelated packages or storage configuration.

<a id="3-run-awx-004-r01"></a>

<a id="3-run-awx-004-r02"></a>

## 3. Run AWX-004 R05

**Execution location:** Hyper-V host, elevated Windows PowerShell 5.1 x64.

Execute the same launcher for each step. It automatically selects the next incomplete step from local verification evidence. The Windows controller runs guest operations over the existing verified SSH connection. Enter the SSH passphrase/password and Ubuntu sudo password only at native prompts; a second SSH connection retrieves the non-secret evidence.

The launcher downloads both exact published sources, checks SHA-256, parses the PowerShell source and rechecks both hashes before execution. It never bypasses execution policy. The guest script is checked again before root execution. The downloaded temporary scripts are removed after the invocation; durable evidence is retained.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) {
        throw 'Use Windows PowerShell 5.1 x64.'
    }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevation required.'
        }
    } finally { $identity.Dispose() }

    $baseUri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/'
    $relativePath = 'documentation/installation/installation-runbook-scripts/'
    $files = @(
        @{ Name = 'AWX-004-R05.ps1'; Commit = 'b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f'; SHA256 = '4A8FB6111C772F6276E82434AB4B01EFCE58AB7B7529E37C2240F9DAB3B4EE4C' }
        @{ Name = 'AWX-004-Guest-R02.sh'; Commit = '23e4a3245565dd4d8f32f2603b9bc54c6c9e34c3'; SHA256 = '9AA9BF0EDE2272F22A0DFE2C903C71015405D3AF3036432055029D5E2BE25223' }
    )
    $dir = Join-Path $env:TEMP ('AWX-004-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    try {
        foreach ($source in $files) {
            $url = $baseUri + $source.Commit + '/' + $relativePath + $source.Name
            $path = Join-Path $dir $source.Name
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $path
            if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -cne $source.SHA256) {
                throw "Checksum mismatch: $($source.Name)"
            }
        }
        $controller = Join-Path $dir 'AWX-004-R05.ps1'
        $guest = Join-Path $dir 'AWX-004-Guest-R02.sh'
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile(
            $controller, [ref]$tokens, [ref]$errors
        )
        if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        foreach ($source in $files) {
            if ((Get-FileHash -LiteralPath (Join-Path $dir $source.Name) -Algorithm SHA256).Hash -cne $source.SHA256) {
                throw "Pre-execution checksum mismatch: $($source.Name)"
            }
        }
        Write-Host 'AWX-004 R05 script integrity and PowerShell syntax: PASS'
        & $controller -GuestScriptPath $guest
    } finally {
        Remove-Item -LiteralPath $dir -Recurse -Force
    }
}
```

**R02 correction:** R01 stopped at step 1 because the swapon command returned unexpected columns. R02 selects the intended columns explicitly and retains the same OS-backed swap safety gate. If R01 stopped before completing step 1, use R02 directly; no reset or swap change is needed. If any R01 step already completed, stop for review rather than mix revision-specific evidence.

**First execution:** complete AWX-004.1 only and review the output. For the permanent reference installation, the displayed database capacity must be 100 GiB. If the recorded capacity is different, stop and review the recorded configuration; do not edit its JSON or checksum manually. For R02's initial customer-side validation, review each result before starting the next step, especially the blank-disk correlation before partitioning and the partition identity before formatting.

Each successfully completed invocation ends with `=== END AWX-004 R05 | Step n | PASS ===`. A failed or cancelled invocation must not be treated as completion. Reusing the launcher after seven completed steps reports previous completion, not a fresh storage verification.

## 4. Installation steps

<a id="awx-004-step-1"></a>
### AWX-004.1 — Verify prerequisites and existing storage

**Execution location:** Hyper-V host; read-only guest probes through SSH.

Run the launcher. It validates the saved configuration, AWX-003V verification, VM identity, OS VHDX and SCSI location, no checkpoints, no attached media, no database VHDX and the network identity. In Ubuntu, it verifies the OS-only disk topology, root filesystem and root-backed swap. It records the before-attachment guest identity and root SCSI path.

**Expected result:** Step 1 PASS. No disk is created; only local and guest verification evidence is written.

<a id="awx-004-step-2"></a>
### AWX-004.2 — Create and attach the database VHDX

**Execution location:** Hyper-V host.

Run the launcher again after Step 1 passes. Review the recorded VHDX path and capacity. Save any guest work and authorize graceful shutdown, creation, attachment at SCSI 0:3 and restart. The script will not overwrite an existing VHDX or forcibly shut down the VM. It verifies exact capacity, format, allocation, VHDX identifier and attachment.

**Expected result:** Step 2 PASS; the VM is running, with two disks attached. Ubuntu boot and disk identity are verified in Step 3. Wait until Ubuntu finishes booting before continuing.

<a id="awx-004-step-3"></a>
### AWX-004.3 — Identify and verify the new database disk

**Execution location:** Ubuntu, invoked from the host launcher.

Run the launcher after Ubuntu has booted. The recorded host attachment is checked again. The guest must have exactly two disks, retain the original root UUID and OS topology, and expose a new disk with the configured capacity and matching SCSI controller/LUN by-path correlation. The script checks for partitions, signatures, mounts, read-only state, holders and disallowed swap.

**Expected result:** Step 3 PASS; the new blank database disk identity is recorded. Do not continue on ambiguity. Never select by size alone or assume /dev/sdb.

<a id="awx-004-step-4"></a>
### AWX-004.4 — Create the GPT partition

**Execution location:** Ubuntu, invoked from the host launcher.

Run the launcher only after reviewing the successful Step 3 output. Authorize creation of one GPT Linux filesystem partition on the previously verified blank database disk. Both host and guest identity and blank-disk checks are repeated before mutation.

**Expected result:** Step 4 PASS; one GPT Linux filesystem partition with label AWX-PostgreSQL and a recorded partition UUID. No filesystem is created at this step.

<a id="awx-004-step-5"></a>
### AWX-004.5 — Format the partition as ext4

**Execution location:** Ubuntu, invoked from the host launcher.

Run the launcher after Step 4 passes. Authorize formatting the verified partition. The guest verifies partition ancestry, type, recorded PARTUUID, capacity, absence of signatures and mounts, and permitted OS-backed swap before formatting.

**Expected result:** Step 5 PASS; ext4 labelled AWX-PostgreSQL with its actual, unique filesystem UUID recorded. No mounting occurs in this step.

<a id="awx-004-step-6"></a>
### AWX-004.6 — Configure the persistent filesystem mount

**Execution location:** Ubuntu, invoked from the host launcher.

Run the launcher after Step 5 passes. Authorize backing up /etc/fstab, creating the mountpoint if necessary, adding the UUID-based entry and mounting the filesystem. The script rejects an occupied directory, conflicting sources or duplicate mount entries; validates the candidate fstab before replacement; and verifies the live ext4 mount is read/write.

**Expected result:** Step 6 PASS; the verified database partition is mounted at /var/lib/awx-postgresql with a matching persistent UUID entry and retained fstab backup.

<a id="awx-004-step-7"></a>
### AWX-004.7 — Restart the VM and verify persistent storage

**Execution location:** Hyper-V host and Ubuntu, through the same launcher.

Run the launcher after Step 6 passes. Save any guest work and authorize a normal shutdown and restart. Wait for Ubuntu to boot before pressing Enter. Do not mount the database disk manually. Verify the new boot ID, unchanged OS identity and VHDX topology, matching partition/filesystem UUID, persistent fstab entry and automatically mounted read/write ext4 filesystem.

**Expected result:** Step 7 PASS and AWX-004 storage configuration verified. Proceed to AWX-005.

## 5. Verification and recovery

The Windows controller records one completed-step JSON file per invocation under the installation's existing Verification directory (`AWX-004-Step-01.json` through `AWX-004-Step-07.json`). The root-owned Ubuntu evidence is under `/var/lib/secureheadway-awx-004/<VM-ID>/evidence.json`. It contains storage identifiers and no credentials; retain these records locally. The controller verifies the guest stage, configuration digest, run and attempt identifiers before accepting it.

On failure, stop; do not delete evidence, recreate the VM, remove trust files, manually edit the configuration, wipe signatures, reformat, or force a power off to get a PASS. In particular, if a configuration-changing step reports failure after a disk, partition, filesystem or fstab change, preserve all partial resources and the backup and review the actual state before retrying. A failure retrieving a guest report after success is not permission to repeat a mutation. There is no automatic rollback. Missing storage must not be silently ignored at boot; no nofail option is used.

## 6. Release and validation status

| Source | Immutable revision | SHA-256 |
|---|---|---|
| [AWX-004-R05.ps1](installation-runbook-scripts/AWX-004-R05.ps1) | b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f | 4A8FB6111C772F6276E82434AB4B01EFCE58AB7B7529E37C2240F9DAB3B4EE4C |
| [AWX-004-Guest-R02.sh](installation-runbook-scripts/AWX-004-Guest-R02.sh) | 23e4a3245565dd4d8f32f2603b9bc54c6c9e34c3 | 9AA9BF0EDE2272F22A0DFE2C903C71015405D3AF3036432055029D5E2BE25223 |

R02 development checks: Bash syntax PASS; embedded Python syntax PASS; 19 non-destructive synthetic guard fixtures PASS (including exact swapon column selection, verified root-backed swap, wrong backing device, symlink, multiple sources, malformed output and failed probe); root delivery wrapper syntax and correct/incorrect SHA-256 fixtures PASS. [Fixture source](installation-runbook-scripts/tests/AWX-004-Guest-R02.Tests.py) is for development testing, not customer installation. The Linux development environment does not expose a usable Hyper-V host or test block devices and does not provide Windows PowerShell 5.1. PowerShell syntax is checked on the customer host by the launcher. R01 passed Windows PowerShell syntax, Hyper-V identity and native SSH/sudo login on the permanent installation, then stopped at the swap probe. R02 permanent reference runtime verification passed, including Hyper-V attachment, guest disk identification, partitioning, ext4 formatting (inferred from subsequent sequential PASS), fstab configuration and reboot persistence. The historical reference procedures are documented in [Appendix D](../history/AWX-Implementation-History.md#appendix-d--postgresql-disk-configuration-awx-012c34); they are not current executable instructions.

Reference runtime status: PASS (2026-12-25). See the [sanitized verification evidence](../../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-004-r02-permanent-reference-storage-verification). Customer installations must independently pass all seven steps; negative-path live coverage and broad environment compatibility remain unverified.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-004 activity list](AWX-Installation-Runbook.md#72-installation-activities) · [Previous: SSH-KEY](AWX-Installation-Runbook.md#6-configure-ssh-key-access--optional) · [Next after PASS: AWX-005](AWX-Installation-Runbook.md#8-prepare-ubuntu-for-kubernetes-awx-005)
