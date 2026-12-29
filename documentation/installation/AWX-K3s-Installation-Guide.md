# AWX K3s Installation Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-006 activity list](AWX-Installation-Runbook.md#92-installation-activities) · [Previous: AWX-005](AWX-Installation-Runbook.md#8-prepare-ubuntu-for-kubernetes-awx-005)

> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-K3s-Installation-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-K3s-Installation-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-K3s-Installation-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

[Return to the AWX Installation Runbook](AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006)

**Status: AWX-006 permanent reference runtime PASS (7/7); R01 Steps 1–4 and R02 Steps 5–7 verified.** See [verification evidence](../../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-006-permanent-reference-k3s-and-persistent-storage-verification).

## 1. Overview

Install single-node K3s on the verified Ubuntu VM. Configure dedicated local PostgreSQL storage before AWX installation. Preserve the research VM and all existing Kubernetes environments. Do not install the AWX Operator, AWX or PostgreSQL in AWX-006.

## 2. Approved configuration

| Setting | Value |
|---|---|
| Deployment | Single-node K3s server |
| Runtime | K3s-managed containerd |
| Traefik and ServiceLB | Disabled |
| Node IP and hostname | From verified target configuration |
| Kubeconfig | Mode 0600 |
| Default local-path provisioner | Retained |
| Startup | Enable only after storage dependency and identity checks |
| Database disk | 100 GiB permanent reference; actual recorded capacity verified |
| PostgreSQL PV | 80 GiB permanent reference; other customer capacities require suitable capacity selection |
| Local PV path | /var/lib/awx-postgresql/data |
| StorageClass | awx-postgresql |
| PV name | awx-postgresql-pv |
| Provisioner | kubernetes.io/no-provisioner |
| Binding | WaitForFirstConsumer |
| Reclaim policy | Retain |
| Access and volume mode | ReadWriteOnce, Filesystem |
| Node affinity | Verified Kubernetes node hostname |

The nominal 20 GiB capacity margin is before filesystem overhead; PV capacity is declarative and is not a filesystem quota or backup. Verify actual capacity and the filesystem UUID before creating the data directory. Do not mount, format or recreate the database disk in this milestone.

## 3. Software release review — 2026-12-25

**Approved: v1.37.4+k3s1, Linux amd64.** User approved the exact pinned sources/digests, residual upstream HTTPS trust and compatibility limitations on 2026-12-25. The earlier research VM ran v1.37.2+k3s1 and AWX Operator 2.19.1 / AWX 24.6.1. The candidate is a newer non-prerelease patch of the same Kubernetes minor series, published 2026-12-16. It includes updated Kubernetes and containerd, among other component fixes. The [SUSE support matrix](https://www.suse.com/suse-k3s/support-matrix/all-supported-versions/k3s-v1-37/) lists Ubuntu 24.04 and x86_64 for this release. The [operator release](https://github.com/ansible/awx-operator/releases/tag/2.19.1) and [installation documentation](https://docs.ansible.com/projects/awx-operator/en/latest/installation/basic-install.html) do not establish specific certification of the proposed K3s patch with the selected AWX versions. Validate the integrated workload in AWX-007/008. No production compatibility or vulnerability-free claim.

### Approved immutable references

| Artifact | Reference |
|---|---|
| [Official release](https://github.com/k3s-io/k3s/releases/tag/v1.37.4%2Bk3s1) | v1.37.4+k3s1 |
| [Release commit](https://github.com/k3s-io/k3s/commit/7543011913203918f19d4049d8cc58ab42d67605) | 7543011913203918f19d4049d8cc58ab42d67605 |
| [Official release workflow run](https://github.com/k3s-io/k3s/actions/runs/49865668309) | #219, amd64 build, reported success |
| [Pinned installer source](https://raw.githubusercontent.com/k3s-io/k3s/7543011913203918f19d4049d8cc58ab42d67605/install.sh) | install.sh |
| Installer SHA256 | ED01F89FD977BF20AC1516BBEBF8370BF3DDBAA55DAC8ABA610956A4C78CC00B |
| Installer Git blob / bytes | 5483d39dbce49744c07b883d86e4a8c133376c16 / 38620 |
| [Linux amd64 binary](https://github.com/k3s-io/k3s/releases/download/v1.37.4%2Bk3s1/k3s) | k3s |
| Binary SHA256 reported by [official GitHub release asset metadata](https://github.com/k3s-io/k3s/releases) | AD6B0A993104A25431E33689048DAA021C446E0DBE084DA22AB3EFE4CEA65107 |
| [Architecture checksum asset](https://github.com/k3s-io/k3s/releases/download/v1.37.4%2Bk3s1/sha256sum-amd64.txt) | sha256sum-amd64.txt |

Research verification: source file retrieved independently by full commit and release tag using GitHub connector; the bytes and blob SHA matched. Locally computed SHA256 and Git blob hash matched the stated values. The official release page links the release commit and release workflow run confirms the short commit and tag. Binary digest is observed release metadata, not a computed hash of acquired binary bytes. The checksum asset could not be read through the research web tool; its exact record and the downloaded binary hash must match the pre-approved digest at acquisition. No binary acquisition or execution took place. Reviewed upstream release workflow checksum generation and repository advisory list; no binary signature/attestation verified. The candidate relies on GitHub/upstream release-account and HTTPS trust if no independently verifiable signature is established; the user has explicitly accepted this limitation for the manual development/test installation. See [F.5 P01–P08](../history/AWX-Implementation-History.md#f5-awx-012c364--pinned-version-installer-and-binary-provenance-policy-review-draft).

### AWX-CD-001A.4 approved system-image artifact

| Artifact | Approved size and SHA-256 |
|---|---|
| Linux amd64 k3s | 81,477,794 bytes; existing approved digest above |
| sha256sum-amd64.txt | 359 bytes; 774716F5E703A8DBD7EE777A3D5E1E18771CF9A9AE1380B7903B3A6820254E8F |
| [k3s-airgap-images-amd64.tar.zst](https://github.com/k3s-io/k3s/releases/download/v1.37.4%2Bk3s1/k3s-airgap-images-amd64.tar.zst) | 194,569,495 bytes; 9BD1081C012605C23ABAB108706F6B6E6A21901018C7525AE189893DBFE7DC08 |

These approved ancillary asset identities came from official release metadata; the actual archive/checksum bytes and native import remain unqualified. The exact upstream [source list](https://github.com/k3s-io/k3s/blob/7543011913203918f19d4049d8cc58ab42d67605/scripts/airgap/image-list.txt) is independently byte-verified. See [external dependency inventory](../architecture/AWX-External-Dependencies.md). No version/flag change, no new registry, no mutable fallback implemented in the Secure Headway acquisition script.

### Installer behavior

Pinned installer source and [official installation environment variable documentation](https://docs.k3s.io/reference/env-variables) support skip-download, skip-enable and skip-start controls. Inspect exact root-controlled execution, clean environment and path assumptions during development; stage verified binary and installer, rehash before use. Use skip-download, skip-enable and skip-start together so service activation is deferred until the storage check. Do not use a mutable curl-to-shell installer. R06 stages the approved vendor system-image archive for native K3s import before startup; subsequent AWX image pulls still require registry availability. This is not an offline AWX installation.

<a id="4-run-awx-006-r01"></a>

<a id="4-run-awx-006-r02"></a>

## 4. Run AWX-006 R06

**Execution location:** Physical Hyper-V host, elevated Windows PowerShell 5.1 x64, under the Windows installation account. The Ubuntu VM must be running. Use the approved dedicated 100 GiB or larger database disk with at least 80 GiB available space. The target IPv4 must remain unchanged through this milestone; stop for review if the address changes.

Execute the same launcher once per activity. It identifies the next incomplete step automatically from local evidence, checks both script hashes and parses the PowerShell source before execution. Enter credentials only at native SSH, SCP and sudo prompts. Step 2 acquires the official binary, checksum and installer on the Hyper-V host; step 3 transfers them using OpenSSH SCP over installation-specific verified SSH. The guest copies and rehashes the files in a root-owned staging directory before execution. No mutable curl-to-shell install or execution-policy bypass.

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
        @{ Name = 'AWX-006-R06.ps1'; Commit = 'b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f'; SHA256 = 'C5E4628E2536312A1A945AE12DA215D6DD96E097FD5AE9AA220E5DC62A032D8B' }
        @{ Name = 'AWX-006-Guest-R03.sh'; Commit = '9a98ecd5cc529a0f52e7e3ae6798a39f9b816728'; SHA256 = '62DB7FABAE55A393D133DBF4EA6A3F6FEFF587170A484EC895EA31AE51E29057' }
    )
    $dir = Join-Path $env:TEMP ('AWX-006-' + [guid]::NewGuid().ToString('N'))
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
        $controller = Join-Path $dir 'AWX-006-R06.ps1'
        $guest = Join-Path $dir 'AWX-006-Guest-R03.sh'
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
        Write-Host 'AWX-006 R06 script integrity and PowerShell syntax: PASS'
        & $controller -GuestScriptPath $guest
    } finally {
        Remove-Item -LiteralPath $dir -Recurse -Force
    }
}
```

For a new installation, complete **AWX-006.1** first and review the output. R06 accepts only the corrected chain and matching R06 evidence, including its existing guarded verification-only Step 5 recovery. For historical R01/R02 evidence use the archived procedure; do not repeat installation or remove pending markers. Repeat the same launcher for steps 2–7. Authorize each acquisition or state-changing activity when prompted. The completion marker is `=== END AWX-006 R06 | Step n | PASS ===`. Do not treat failure or cancellation as completion.

At steps 5–7, verify containerd target digests and CRI configuration IDs against the verified OCI archive, running kube-system pod image IDs and available sandbox container references, and require Traefik/ServiceLB remain disabled. Local-path helper image is verified in imported inventory; actual helper execution may not occur. Registry-independent import and sandbox identity/live metadata must be demonstrated on an isolated host with registry access blocked for K3s boot; the script itself does not change network/firewall policy. Do not claim no upstream fallback occurred merely from a final identity match.

## 5. Installation activities

<a id="awx-006-step-1"></a>

### AWX-006.1 — Verify installation prerequisites

Verify AWX-003V, AWX-004 and AWX-005 evidence, current Hyper-V VM identity and disk topology, installed Ubuntu release and architecture, configured networking, SSH/sudo access, swap/modules/sysctls, existing database filesystem UUID and actual free capacity, and absence of an existing K3s installation or conflicting workload.

<a id="awx-006-step-2"></a>

### AWX-006.2 — Acquire and verify approved K3s installation software

After operator authorization at step 2, acquire exact pinned installer, binary, checksum asset and system-image archive on the Hyper-V host, using bounded downloads and approved HTTPS redirects. Check actual artifact byte counts, approved SHA-256 of all four files, amd64 ELF header, and exact binary/archive records in the pinned checksum file; reject missing, duplicate, changed or malformed entries. The archive download is byte-bounded and allowed up to 45 minutes (existing 10-minute limit for other artifacts). Check actual host free download space; record local R02 manifest. Independently verify the manifest and acquired bytes. Do not execute when any integrity or provenance check fails.

<a id="awx-006-step-3"></a>

### AWX-006.3 — Install K3s without starting the service

Check upload and private root-copy capacity; stage verified bytes using verified SSH, enforce root ownership, exact lengths and hashes, derive OCI index/manifest/config identities for the eight approved Linux amd64 images without extracting the archive, and stage the verified archive at /var/lib/rancher/k3s/agent/images/ using native K3s import. Preserve the existing free-root guard and check measured tar content size; actual unpacked snapshot capacity remains a runtime qualification item. Execute the pinned installer with no download, enable or start. Verify service exists but is not active/enabled.

<a id="awx-006-step-4"></a>

The service remains inactive until the verified database storage dependency is installed. Root-owned image identity evidence and native archive are rechecked before service activation and on subsequent verification. If OCI layout or sandbox metadata differs from the expected format, stop for review instead of silently accepting tags or modifying the approved pin.

### AWX-006.4 — Configure the K3s storage startup dependency

Create /etc/systemd/system/k3s.service.d/10-require-awx-postgresql-mount.conf with the following approved configuration:

```ini
[Unit]
RequiresMountsFor=/var/lib/awx-postgresql
```

The controller also creates a root-owned executable /usr/local/sbin/secureheadway-awx-storage-guard and an ExecStartPre directive. This checks the recorded UUID, ext4 read/write mount, verified SCSI partition path and UUID uniqueness at each startup. Review effective systemd dependencies, verify the expected filesystem identity, and refuse startup with missing/wrong storage. Do not overwrite unrelated configuration. A mount dependency alone is not continuous filesystem health monitoring or a UUID verification.

<a id="awx-006-step-5"></a>

### AWX-006.5 — Start K3s and verify Kubernetes readiness

Enable and start only after the dependency and mount identity checks. Verify the exact installed version, local API readiness, matching node identity and Ready status, expected system workload readiness and networking. Use an explicit local kubeconfig; do not print credentials, tokens or unfiltered K3s configuration. Bounded readiness waits; no arbitrary remediation.

R02 checks the actual running executable against the Zstandard archive embedded in the SHA256-verified launcher. The archive's SHA256 must match the runtime data directory name; the single regular `bin/k3s` member is hashed without extracting files. The running process must use the corresponding root-owned, canonical runtime executable and matching bytes. This uses Ubuntu's `libzstd.so.1` and the upstream [packaging](https://github.com/k3s-io/k3s/blob/7543011913203918f19d4049d8cc58ab42d67605/scripts/package-cli) and [runtime extraction](https://github.com/k3s-io/k3s/blob/7543011913203918f19d4049d8cc58ab42d67605/cmd/k3s/main.go) implementation; no additional upstream trust assumption or binary change. An unsupported archive layout, missing library or mismatch blocks verification.

<a id="awx-006-step-6"></a>

### AWX-006.6 — Configure dedicated PostgreSQL persistent storage

Verify the mounted filesystem and capacity, create the dedicated data directory, then configure and validate StorageClass and local PV with the approved settings. Preserve the default local-path StorageClass and do not claim PV Bound before a consumer is deployed. The expected PV state is Available. Do not create PostgreSQL workloads or assume future container UID/GID.

<a id="awx-006-step-7"></a>

### AWX-006.7 — Restart the VM and verify the Kubernetes environment

Authorize graceful restart; verify a new boot, automatic mount, prerequisites, K3s enabled/active, node and API readiness, system workloads, unchanged PV/StorageClass and storage identity. Record verification evidence. Missing/wrong-storage negative checks use safe fixtures, not detachment of the permanent VM's database disk.

## 6. Verification and recovery

The controller retains AWX-006-Step-01.json through AWX-006-Step-07.json in the existing installation Verification directory. Step 2 stores verified artifacts and Manifest.json in the installation-specific K3s-R02-<run token> directory; retain these until subsequent verification. Guest evidence and root-owned artifacts are under /var/lib/secureheadway-awx-006/<VM-ID>/. A failed or interrupted configuration change leaves a host and/or guest pending marker; do not delete these, overwrite existing files, bypass SSH trust or repeat the mutation to make a test pass. An interrupted acquisition retains its partial artifact directory for review. No automatic rollback, forced power off, destructive disk operation or AWX deployment is performed. After all steps pass, rerunning reports previous completion, not fresh verification.

**Historical R02 Step 5 recovery (archived revision set):** R01 Step 5 started K3s but incorrectly required the active executable to be the launcher. A read-only diagnostic confirmed the expected extracted runtime and healthy API, node, system pods and mount. R02 preserves completed R01 records and rechecks the manifest, VM, storage, guest identity and matching pending start markers. Only an already-enabled, active service on the same boot as the dependency evidence may resume. The operator authorizes verification; no restart, reinstall or service enablement is repeated. The original guest and host pending bytes are archived before the respective pending markers are removed after successful evidence publication. Other interrupted steps remain blocked for review. The artifact directory and manifest retain their R01 format for continuity.

Development validation: Bash syntax and embedded Python compilation PASS. Isolated fixtures passed for checksum syntax and digest rejection (HTML, duplicate, malformed, wrong filename, mismatch); ELF64 amd64 identity; generated storage guard with mocked valid, wrong UUID/type/mode/source, duplicate UUID and absent partition inputs; approved StorageClass/PV specifications; compressed transport and correct/incorrect hash wrapper; host/guest pin, stage and evidence consistency. These are not live host, block-device, Kubernetes readiness, download or SCP tests. Windows PowerShell syntax is checked by the launcher. R01 Steps 1–4 passed in the reference environment. R02 adds passing synthetic fixtures for embedded Zstandard archive/runtime derivation, wrong/duplicate/truncated archive rejection, missing/duplicate member rejection, and pending-start identity validation (wrong stage/status/attempt/boot/VM/version rejected). No live R02 PowerShell, real release archive, Hyper-V or Kubernetes recovery execution was available during development; the operator must validate R02 Step 5 and remaining steps in the reference environment.

**A.4 R05 / guest R03:** offline fixture validation only; actual vendor archive OCI layout, native containerd/CRI output, sandbox identity, first start and restart/import, and clean capacity/runtime qualification pending. Historical R01/R02 runtime evidence unchanged.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-006 activity list](AWX-Installation-Runbook.md#92-installation-activities) · [Previous: AWX-005](AWX-Installation-Runbook.md#8-prepare-ubuntu-for-kubernetes-awx-005) · [Next after PASS: AWX-007](AWX-Installation-Runbook.md#10-install-the-awx-operator-awx-007)
