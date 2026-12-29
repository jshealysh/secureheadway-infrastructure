# AWX Kubernetes Preparation Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-005 activity list](AWX-Installation-Runbook.md#82-installation-activities) · [Previous: AWX-004](AWX-Installation-Runbook.md#7-configure-dedicated-database-storage-awx-004)

> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Kubernetes-Preparation-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Kubernetes-Preparation-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Kubernetes-Preparation-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

[Return to the AWX Installation Runbook](AWX-Installation-Runbook.md#8-prepare-ubuntu-for-kubernetes-awx-005)

## 1. Overview

AWX-005 prepares the dedicated Ubuntu VM for single-node K3s. It disables swap and configures the kernel modules and IPv4 network parameters previously approved during the AWX research installation. It does not install K3s, PostgreSQL or AWX, modify the firewall, or change the virtual disks.

## 2. Prerequisites

- AWX-003V R08 and AWX-004 R05 Step 7 have passed for the same installation.
- Ubuntu is running; the dedicated PostgreSQL filesystem is mounted at `/var/lib/awx-postgresql`.
- Use elevated Windows PowerShell 5.1 x64 on the physical Hyper-V host, under the installation Windows account.
- Retain the installation configuration, verification records and installation-specific SSH trust. Use the existing key or password authentication.
- Use a maintenance window with no existing container workloads or concurrent changes. Close guest work before restarting.
- Python 3, gzip and the standard Ubuntu storage, kernel and systemd utilities must be available.

Do not rerun the original OS-only AWX-003V checks after adding the database disk. The launcher checks the saved AWX-003V and AWX-004 evidence, the current Hyper-V VM and disks, and guest storage UUIDs.

<a id="3-run-awx-005-r01"></a>

## 3. Run AWX-005 R04

**Execution location:** Hyper-V host, elevated Windows PowerShell 5.1 x64.

Run the same launcher once per activity. It automatically selects the next incomplete step. Enter credentials only at native SSH and sudo prompts. A second SSH connection retrieves the non-secret evidence.

The launcher retrieves immutable copies of both scripts, checks SHA-256, parses the PowerShell source and rechecks the hashes before execution. The controller sends the guest script through verified SSH; the root wrapper verifies the decompressed bytes before execution. No execution policy bypass is used.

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
        @{ Name = 'AWX-005-R04.ps1'; Commit = 'b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f'; SHA256 = 'A692DE5A9C7D9DD71C17D6249835B7983F08E4805D9375DD7DA1839051FF387E' }
        @{ Name = 'AWX-005-Guest-R01.sh'; Commit = '0adf896119cc7e04d814437c8ce949047791f9b0'; SHA256 = 'ADA5852A2012C21C490E46B53BAF62D440B02BE06E7AACC3084265787D93B1B3' }
    )
    $dir = Join-Path $env:TEMP ('AWX-005-' + [guid]::NewGuid().ToString('N'))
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
        $controller = Join-Path $dir 'AWX-005-R04.ps1'
        $guest = Join-Path $dir 'AWX-005-Guest-R01.sh'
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
        Write-Host 'AWX-005 R04 script integrity and PowerShell syntax: PASS'
        & $controller -GuestScriptPath $guest
    } finally {
        Remove-Item -LiteralPath $dir -Recurse -Force
    }
}
```

Complete **AWX-005.1** first and review the output. Repeat the same launcher for steps 2–5. Each configuration-changing step requests authorization. A completed step ends with `=== END AWX-005 R04 | Step n | PASS ===`. A cancelled or failed step is not completion.

## 4. Installation activities

<a id="awx-005-step-1"></a>

### AWX-005.1 — Verify operating system prerequisites

Verify the matching AWX-003V and AWX-004 records, VM identity, existing disk topology, root and database filesystem identity, Ubuntu release, SSH and sudo access, existing swap configuration, module availability, and absence of known Kubernetes/container installations. Review conflicting existing sysctl settings rather than overwriting them.

**Expected result:** Step 1 PASS. Only verification evidence is written; no operating system configuration is changed.

<a id="awx-005-step-2"></a>

### AWX-005.2 — Disable swap

Verify the system has no swap or only the regular OS-root-backed `/swap.img` and the supported installation fstab entry. Confirm no other workloads are running. Back up `/etc/fstab`, validate the proposed fstab, disable only the verified swap file, comment out the corresponding entry, and reload systemd configuration. The original swap file is retained. Unexpected sources, duplicate entries or inadequate memory stop the operation.

**Expected result:** Step 2 PASS; no active swap or active fstab swap entry, and the original file and fstab backup are preserved.

<a id="awx-005-step-3"></a>

### AWX-005.3 — Configure persistent kernel modules

Load these modules and create `/etc/modules-load.d/99-awx-k3s.conf`:

```text
overlay
br_netfilter
```

| Module | Purpose |
|---|---|
| overlay | Supports layered container filesystems. |
| br_netfilter | Supports packet filtering across Linux bridges. |

The script refuses to overwrite an existing destination. The new file is root-owned, mode 0644.

**Expected result:** Step 3 PASS; verify both runtime modules and persistent file.

<a id="awx-005-step-4"></a>

### AWX-005.4 — Configure persistent kernel network parameters

Create `/etc/sysctl.d/99-awx-k3s.conf`:

```ini
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-iptables = 1
```

The controller applies only these settings after checking for explicit conflicting assignments. It refuses to overwrite an existing destination. The new file is root-owned, mode 0644. IPv4 forwarding changes kernel network behavior; perform this only on the dedicated AWX VM.

**Expected result:** Step 4 PASS; verify both runtime values and persistent file, followed by a successful evidence retrieval over verified SSH.

<a id="awx-005-step-5"></a>

### AWX-005.5 — Restart the VM and verify the configuration

Authorize a normal shutdown and restart. Wait for Ubuntu to boot, then press Enter when instructed. Do not manually load modules, change sysctl settings or mount storage before verification.

The launcher verifies the boot ID changed and independently checks:

- VM and guest identity, SSH and sudo access.
- No active swap or active fstab swap entry; original swap file and verified fstab backup retained.
- Both kernel modules active and configured persistently.
- Both kernel network parameters equal 1 and configured persistently.
- The original OS filesystem and dedicated ext4 PostgreSQL filesystem remain mounted at the recorded locations, with the same UUIDs.

**Expected result:** Step 5 PASS and `AWX-005 Ubuntu prerequisites verified. Ready for AWX-006.`

## 5. Verification and recovery

The controller records `AWX-005-Step-01.json` through `AWX-005-Step-05.json` in the existing installation Verification directory. The guest also records root-owned evidence at `/var/lib/secureheadway-awx-005/<VM-ID>/evidence.json`. A pending mutation marker blocks automatic retry if a configuration change is interrupted. If the guest operation completes but evidence retrieval fails, stop for review rather than repeating it. Do not delete evidence, edit scripts, bypass SSH trust or manually restore settings to make a test pass. The fstab backup remains available for reviewed recovery. No automatic rollback or forced power-off is performed.

Running the launcher again after all five steps pass reports prior completion, not a fresh verification.

## 6. Release validation

R01: Bash syntax and embedded Python compilation passed. Isolated fixtures verified the supported swap state, rejection of unexpected and duplicate swap entries and symlinks, byte-preservation of unrelated fstab entries, backup and original file retention, no-overwrite config publication, tamper detection, and compressed transport round-trip. No live Ubuntu configuration or Hyper-V changes were performed during development. Windows PowerShell syntax is checked by the launcher on the host; full Windows/Ubuntu runtime verification remains pending.

Historical reference: [Ubuntu and K3s prerequisites](../history/AWX-Implementation-History.md#appendix-e--ubuntu-and-k3s-prerequisites).

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-005 activity list](AWX-Installation-Runbook.md#82-installation-activities) · [Previous: AWX-004](AWX-Installation-Runbook.md#7-configure-dedicated-database-storage-awx-004) · [Next after PASS: AWX-006](AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006)
