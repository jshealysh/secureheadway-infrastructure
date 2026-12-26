# AWX Application Installation Guide

[Return to Section 11](AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008)

**Status: R01 Steps 1–4 PASS; Step 5 requires R02 verification correction. R02 is the current launcher for fresh installations and continuation. Live R02 verification pending.**

## 1. Overview

Deploy AWX and its operator-managed PostgreSQL database. Use the existing dedicated 80 GiB local PersistentVolume on the approved 100 GiB database disk. Redis containers are part of the operator-managed AWX web/task workloads, not an additional infrastructure server. NGINX exposes HTTPS on the verified local LAN; the AWX and PostgreSQL Kubernetes services remain internal.

## 2. Configuration and software review

| Component | Selection |
|---|---|
| AWX Operator | Existing verified 2.19.1 |
| AWX / execution environment | 24.6.1 |
| PostgreSQL | Operator-supported PostgreSQL 15, dedicated 80 GiB PVC |
| Redis | Operator-managed Redis 7 (captured 7.4.12 image) |
| K3s | Existing verified v1.37.4+k3s1 |
| Namespace / AWX resource | awx / awx |
| Web access | Internal ClusterIP via Ubuntu NGINX, HTTPS only |
| TLS | Temporary self-signed IP-specific server certificate, 365 days; no PKI server required |
| NGINX | Ubuntu Noble candidate 1.24.0-2ubuntu7.19; signed APT metadata, exact nginx/nginx-common versions; review dependency plan |
| Network | Stable static IPv4; access restricted to the subnet of the verified guest interface; no public exposure, external ingress, NodePort or SSH tunnel |

The selected AWX Operator version is associated with AWX 24.6.1 in the [official release](https://github.com/ansible/awx-operator/releases/tag/2.19.1). Review [AWX Operator documentation](https://ansible.readthedocs.io/projects/awx-operator/en/latest/), [database configuration](https://ansible.readthedocs.io/projects/awx-operator/en/latest/user-guide/database-configuration.html), and [Ubuntu package management](https://documentation.ubuntu.com/server/how-to/software/package-management/) if additional detail is needed. Source reviewed at operator commit `dd37ebd440edf953d822f2c134833a44a8e77532`.

The following public image references were retrieved on 2026-12-26; the captured index, Linux amd64 child manifest and configuration bytes matched the recorded digests. R02 freshly verifies the same immutable references before deployment. The actual pod image specifications use the approved amd64 digest, even when a human-readable tag such as latest is included. The CentOS projects-init reference is pinned for completeness; it need not run when project persistence is disabled.

| Component | Repository and tag | Index digest | Linux amd64 manifest digest | Config digest |
|---|---|---|---|---|
| postgres | `quay.io/sclorg/postgresql-15-c9s:latest` | `sha256:60d26c871acef3980287384c0d0dbd8cdddcbbac367ff40f88c15553cc387599` | `sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4` | `sha256:3d129c5da5d9b17489beb2bbfd069916404c143370a3509f8fa2f0586a78a0b0` |
| ee | `quay.io/ansible/awx-ee:24.6.1` | `sha256:89593d2a0268acacdbd1c075d8810ab50d961cf7769e36de19219bb6cb4efcc1` | `sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b` | `sha256:f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217` |
| projects-init | `quay.io/centos/centos:stream9` | `sha256:b33c02027732769fe042ef2c4b9ae7ba3f60bd9c04cc4bc0bae4ab99b25c9da9` | `sha256:4749356721783432b676d1af390d3c67df1a59e6de5831d6d5ca8b619ef005ec` | `sha256:8b6829ce37560d2ac362828428c9895b24a3930c3e59fe830d648da2660b3a4a` |
| awx | `quay.io/ansible/awx:24.6.1` | `sha256:5d47e132014ae4c6a026a2e8f19ce7b3cf3c8f313d59e44fdfa95cd9f3669209` | `sha256:07f20882f1f163c0071945e03544a165c2a4e275164c1bf5f0111cd0821fa736` | `sha256:87ab0ba4bf6828b060bd4d035e412eb633c58028be24ac4e22b0756b128cb7a1` |
| redis | `registry-1.docker.io/library/redis:7` | `sha256:19f8c410eb398a34e767a57c9fd37cb9fb6e8c7b34439db8e8b856d861c10669` | `sha256:f8dada23a30c9fb17a076b41caffd5e0fa2f9cb8e8d4fbd6a433fff301b7a102` | `sha256:a2b507fe6b2e82fcb18886555c8366638942bc435c61b4d93d76296dd34ae500` |

Trust limits: official registry HTTPS and content digests are used, not publisher signature or vulnerability attestations. AWX 24.6.1 and Operator 2.19.1 are aged releases. Compatibility with the target Kubernetes release must be established by the actual reference test; no production-support or security-certification claim. NGINX package trust is through the existing trusted Ubuntu archive keyring and signed package checksums; dependencies are reviewed from the current signed APT plan, not individually frozen here. If the pinned release is unavailable or packages would be removed/upgraded, stop for review rather than substitute software.

## 3. Run AWX-008 R02

On the physical Hyper-V host, open elevated Windows PowerShell 5.1 x64 using the same Windows account as the installation. The VM must be running. AWX-007 must have passed. Keep the verified installation configuration and evidence; R02 uses those artifacts instead of asking for the VM name, address, SSH key or disk path again.

For a reference installation with successful R01 Steps 1–4, leave the VM and application running and use R02 to resume at Step 5. The unchanged PASS evidence and guest attempt identity are required; no redeployment, restart, unmount or pending-marker removal. Run the **same launcher once per activity**. Continue only after the current step reports PASS. Read the displayed approvals and enter credentials only at native SSH/sudo prompts. Do not remove pending markers or repeat a failed mutation. Stop and preserve the transcript for review.

<a id="run-awx-008-r01"></a>
<a id="run-awx-008-r02"></a>

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $commit = '8d49d1107a1cdded2480d0cf59ad0194939b830e'
    $base = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$commit/documentation/installation/installation-runbook-scripts"
    $dir = Join-Path $env:TEMP ('AWX-008-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $pins = @{
        'AWX-008-R02.ps1' = '82BCA6209EEE956F6E5F5BE655F50CBCBCFB69A0A3AF7D175C4CB6834F0D8FBB'
        'AWX-008-Guest-R02.sh' = '04B5C20FD9A5BC8F655BB2A32B7B1BE6199DFF90A1D5B928508DD2DE01BBA52D'
    }
    try {
        foreach ($name in $pins.Keys) {
            $file = Join-Path $dir $name
            Invoke-WebRequest -UseBasicParsing -Uri "$base/$name" -OutFile $file
            if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $pins[$name]) {
                throw "Checksum mismatch: $name"
            }
        }
        $controller = Join-Path $dir 'AWX-008-R02.ps1'
        $guest = Join-Path $dir 'AWX-008-Guest-R02.sh'
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($controller,[ref]$tokens,[ref]$errors)
        if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        foreach ($name in $pins.Keys) {
            if ((Get-FileHash -LiteralPath (Join-Path $dir $name) -Algorithm SHA256).Hash -cne $pins[$name]) {
                throw "Pre-execution checksum mismatch: $name"
            }
        }
        Write-Host 'AWX-008 R02 script integrity and PowerShell syntax: PASS'
        & $controller -GuestScriptPath $guest
    } finally { Remove-Item -LiteralPath $dir -Recurse -Force }
}
```

The guest payload travels over verified SSH/SCP and is independently rehashed before root execution. No SSH host-key bypass or execution-policy bypass. Evidence is stored in the installation Verification directory as AWX-008-Step-01.json through AWX-008-Step-08.json. These records contain no passwords, private keys, Kubernetes Secrets or session tokens.

## 4. Installation activities

<a id="awx-008-step-1"></a>

### AWX-008.1 — Verify prerequisites

Check prior AWX-004–007 evidence, VM identity, storage UUID/mount, K3s and operator readiness and the unclaimed dedicated PV. Check at least 4 processors, 8 GiB RAM and 15 GiB free OS storage. No deployment.

<a id="awx-008-step-2"></a>

### AWX-008.2 — Verify approved software releases

Review the immutable image references and trust limitations in Section 2. Approve the references at the prompt; the script independently verifies the registry digest chain and Linux amd64 platform. No application installed.

<a id="awx-008-step-3"></a>

### AWX-008.3 — Prepare deployment configuration

Create the local reviewed AWX resource definition with internal service, managed PostgreSQL requesting 80 GiB from the dedicated StorageClass, and pinned images. Strict Kubernetes server-side dry-run only; no AWX resource created in the cluster. Preserve the manifest and its checksum.

<a id="awx-008-step-4"></a>

### AWX-008.4 — Deploy AWX and PostgreSQL

Recheck approved image references, the stored manifest and prior availability. Authorize creation of the AWX resource; the operator reconciles the application and database. The next steps separately verify readiness. Do not manually create or change database credentials, PVCs or application pods.

<a id="awx-008-step-5"></a>

### AWX-008.5 — Verify PostgreSQL and persistent storage

Verify the specific 80 GiB PVC is Bound to the verified PV, the PostgreSQL StatefulSet uses that claim, and its data is on the dedicated ext4 filesystem. Check the PostgreSQL container image and readiness. R02 also compares every mount of the verified database device against the live PostgreSQL pod UID, Bound PV/PVC, StatefulSet owner, container volume references and kernel filesystem roots. The primary mount must have root `/`, the local-volume bind root `/data`, and the verified init/postgres subpaths root `/data/data`. Reject any unrelated, duplicate, wrong-device/root or read-only mount; require all expected mounts at database readiness. Retain is not backup. A PV size is a Kubernetes capacity declaration, not a filesystem quota.

<a id="awx-008-step-6"></a>

### AWX-008.6 — Verify AWX application readiness

Check AWX resource reconciliation, web/task workloads, migration job, expected images and internal service; confirm the API reports AWX 24.6.1. Bounded waits show progress. This does not yet establish successful administrator login.

<a id="awx-008-step-7"></a>

### AWX-008.7 — Configure NGINX and HTTPS access

Review the discovered LAN subnet and signed Ubuntu package plan. Install the reviewed NGINX package versions only if no conflicting listener or configuration exists. Create a non-CA server certificate with guest IP SAN, keep the private key root-only on Ubuntu, and configure NGINX on the guest IPv4 address at port 443. No HTTP listener, firewall changes, public ingress or tunnel. Verify certificate identity and HTTPS API locally. Export only the public certificate to the host's installation Verification directory.

Follow the [AWX Web Access Configuration Guide](AWX-Web-Access-Configuration-Guide.md) before proceeding to Step 8. Another CA-issued or customer-provided certificate is a separate reviewed change, not an R02 option.

<a id="awx-008-step-8"></a>

### AWX-008.8 — Verify browser access and administrator login

Trust the exact verified public certificate on the intended Windows account, obtain the initial password privately, and log in at the displayed HTTPS URL with no browser certificate warning. Run the launcher on the Hyper-V host after successful login. It verifies Windows TLS and the API, requires operator confirmation of administrator login and rechecks guest readiness. The host must also trust the public certificate even if the browser login occurred on a separate development workstation. Do not provide the password to the script or ChatGPT.

## 5. Expected outcome

AWX is operational with managed PostgreSQL on the dedicated disk. Browser administration uses local HTTPS. After all eight activities PASS, proceed to AWX-009 restart and persistence verification; then AWX-010 controller configuration and test job. PKI implementation is deferred until AWX is operational. Do not treat the temporary certificate as the final production trust architecture.

## 6. Validation status

R01 Steps 1–4 passed on the reference host, including native PowerShell execution, SCP, live registry digest verification and Kubernetes dry-run and resource creation. Step 5 stopped because R01 rejected the expected kubelet bind mounts. D01 confirmed Bound PV/PVC, running application pods and completed migration; D02 confirmed the exact four mount targets, roots and PostgreSQL pod UID. R02 local Bash/Python syntax, D02 mount fixture and negative mount/identity fixtures passed. R02 native PowerShell execution and live database verification remain pending, as do HTTPS and browser tests. No infrastructure changes were made during R02 preparation. Original R01 executable bytes and evidence remain preserved.
