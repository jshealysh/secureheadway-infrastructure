# AWX Application Installation Guide

> **AWX-CD-001A.4 fresh-install development revision set:** R02 ISO trust/acquisition, R11 readiness, R09 VM preparation, R08 verification, AWX-006 R05 / AWX-007 R05 / AWX-008 R06 / AWX-009 R04; compatible earlier controllers unchanged. Native Windows syntax and clean runtime qualification remain pending. Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Application-Installation-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Application-Installation-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Application-Installation-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

[Return to Section 11](AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008)

**Historical reference status: R01 Steps 1–4, R02 Steps 5–6, R03 Steps 7–8 passed (see validation history below). R06 is the corrected fresh-install launcher; revised runtime verification pending.**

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
| NGINX | Ubuntu Noble candidate 1.24.0-2ubuntu7.23; signed APT metadata, exact nginx/nginx-common versions; review dependency plan |
| Network | Stable static IPv4; access restricted to the subnet of the verified guest interface; no public exposure, external ingress, NodePort or SSH tunnel |

The selected AWX Operator version is associated with AWX 24.6.1 in the [official release](https://github.com/ansible/awx-operator/releases/tag/2.19.1). Review [AWX Operator documentation](https://ansible.readthedocs.io/projects/awx-operator/en/latest/), [database configuration](https://ansible.readthedocs.io/projects/awx-operator/en/latest/user-guide/database-configuration.html), and [Ubuntu package management](https://documentation.ubuntu.com/server/how-to/software/package-management/) if additional detail is needed. Source reviewed at operator commit `dd37ebd440edf953d822f2c134833a44a8e77532`.

The following public image references were retrieved on 2026-12-26; the captured index, Linux amd64 child manifest and configuration bytes matched the recorded digests. R03 freshly verifies the same immutable references before deployment. The actual pod image specifications use the approved amd64 digest, even when a human-readable tag such as latest is included. The CentOS projects-init reference is pinned for completeness; it need not run when project persistence is disabled.

| Component | Repository and tag | Index digest | Linux amd64 manifest digest | Config digest |
|---|---|---|---|---|
| postgres | `quay.io/sclorg/postgresql-15-c9s:latest` | `sha256:60d26c871acef3980287384c0d0dbd8cdddcbbac367ff40f88c15553cc387599` | `sha256:394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4` | `sha256:3d129c5da5d9b17489beb2bbfd069916404c143370a3509f8fa2f0586a78a0b0` |
| ee | `quay.io/ansible/awx-ee:24.6.1` | `sha256:89593d2a0268acacdbd1c075d8810ab50d961cf7769e36de19219bb6cb4efcc1` | `sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b` | `sha256:f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217` |
| projects-init | `quay.io/centos/centos:stream9` | `sha256:b33c02027732769fe042ef2c4b9ae7ba3f60bd9c04cc4bc0bae4ab99b25c9da9` | `sha256:4749356721783432b676d1af390d3c67df1a59e6de5831d6d5ca8b619ef005ec` | `sha256:8b6829ce37560d2ac362828428c9895b24a3930c3e59fe830d648da2660b3a4a` |
| awx | `quay.io/ansible/awx:24.6.1` | `sha256:5d47e132014ae4c6a026a2e8f19ce7b3cf3c8f313d59e44fdfa95cd9f3669209` | `sha256:07f20882f1f163c0071945e03544a165c2a4e275164c1bf5f0111cd0821fa736` | `sha256:87ab0ba4bf6828b060bd4d035e412eb633c58028be24ac4e22b0756b128cb7a1` |
| redis | `registry-1.docker.io/library/redis:7` | `sha256:19f8c410eb398a34e767a57c9fd37cb9fb6e8c7b34439db8e8b856d861c10669` | `sha256:f8dada23a30c9fb17a076b41caffd5e0fa2f9cb8e8d4fbd6a433fff301b7a102` | `sha256:a2b507fe6b2e82fcb18886555c8366638942bc435c61b4d93d76296dd34ae500` |

Trust limits: official registry HTTPS and content digests are used, not publisher signature or vulnerability attestations. AWX 24.6.1 and Operator 2.19.1 are aged releases. Compatibility with the target Kubernetes release must be established by the actual reference test; no production-support or security-certification claim. NGINX package trust is through the existing trusted Ubuntu archive keyring and signed package checksums; dependencies are reviewed from the current signed APT plan, not individually frozen here. If the pinned release is unavailable or packages would be removed/upgraded, stop for review rather than substitute software.

## 3. Run AWX-008 R06

On the physical Hyper-V host, open elevated Windows PowerShell 5.1 x64 using the same Windows account as the installation. The VM must be running. AWX-007 must have passed. Keep the verified installation configuration and evidence; R06 uses those artifacts instead of asking for the VM name, address, SSH key or disk path again.

For a fresh R06 installation, begin at Step 1. R06 accepts only the corrected new evidence lineage. If a pending mutation exists, stop and preserve the records; R02-specific HTTPS recovery remains available only in the archived R03 procedure. Do not redeploy, restart, unmount, remove pending markers or repeat a failed mutation. Run the **same launcher once per activity**. Continue only after the current step reports PASS. Read displayed approvals and enter credentials only at native SSH/sudo prompts.

<a id="run-awx-008-r01"></a>
<a id="run-awx-008-r02"></a>
<a id="run-awx-008-r03"></a>
<a id="run-awx-008-r06"></a>

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $commit = '9a98ecd5cc529a0f52e7e3ae6798a39f9b816728'
    $base = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$commit/documentation/installation/installation-runbook-scripts"
    $dir = Join-Path $env:TEMP ('AWX-008-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $pins = @{
        'AWX-008-R06.ps1' = '09519CA99D3370432EAED10F8FC767B8DFA8AFCE5B3CA8B43464FD39FEF33DC2'
        'AWX-008-Guest-R04.sh' = '6CF8786F29748DF9B3522B0BA9133D41794FF15C7A9B6867BE0C3188AEB2397C'
    }
    try {
        foreach ($name in $pins.Keys) {
            $file = Join-Path $dir $name
            Invoke-WebRequest -UseBasicParsing -Uri "$base/$name" -OutFile $file
            if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $pins[$name]) {
                throw "Checksum mismatch: $name"
            }
        }
        $controller = Join-Path $dir 'AWX-008-R06.ps1'
        $guest = Join-Path $dir 'AWX-008-Guest-R04.sh'
        $tokens = $null; $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($controller,[ref]$tokens,[ref]$errors)
        if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        foreach ($name in $pins.Keys) {
            if ((Get-FileHash -LiteralPath (Join-Path $dir $name) -Algorithm SHA256).Hash -cne $pins[$name]) {
                throw "Pre-execution checksum mismatch: $name"
            }
        }
        Write-Host 'AWX-008 R06 script integrity and PowerShell syntax: PASS'
        & $controller -GuestScriptPath $guest
    } finally { Remove-Item -LiteralPath $dir -Recurse -Force }
}
```

The guest payload travels over verified SSH/SCP and is independently rehashed before root execution. No SSH host-key bypass or execution-policy bypass. Evidence is stored in the installation Verification directory as AWX-008-Step-01.json through AWX-008-Step-08.json. These records contain no passwords, private keys, Kubernetes Secrets or session tokens.

## 4. Installation activities

<a id="awx-008-step-1"></a>

### AWX-008.1 — Verify prerequisites

Check prior AWX-004–007 evidence, VM identity, storage UUID/mount, K3s and operator readiness and the unclaimed dedicated PV. Check at least 4 processors, 8 GiB RAM and 15 GiB free OS storage. Before any AWX deployment, R04 guest refreshes trusted signed Noble APT metadata in a private temporary directory and simulates exact nginx/nginx-common 1.24.0-2ubuntu7.23, requiring both exact installs and no upgrades/removals. It records the version and plan hash; no packages installed, no persistent APT source edits or service changes. If unavailable, stop before deployment and review approved dependencies. No deployment.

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

Verify the specific 80 GiB PVC is Bound to the verified PV, the PostgreSQL StatefulSet uses that claim, and its data is on the dedicated ext4 filesystem. Check the PostgreSQL container image and readiness. The R04 guest retains R03 checks and compares every mount of the verified database device against the live PostgreSQL pod UID, Bound PV/PVC, StatefulSet owner, container volume references and kernel filesystem roots. The primary mount must have root `/`, the local-volume bind root `/data`, and the verified init/postgres subpaths root `/data/data`. Reject any unrelated, duplicate, wrong-device/root or read-only mount; require all expected mounts at database readiness. Retain is not backup. A PV size is a Kubernetes capacity declaration, not a filesystem quota.

<a id="awx-008-step-6"></a>

### AWX-008.6 — Verify AWX application readiness

Check AWX resource reconciliation, web/task workloads, migration job, expected images and internal service; confirm the API reports AWX 24.6.1. Bounded waits show progress. This does not yet establish successful administrator login.

<a id="awx-008-step-7"></a>

### AWX-008.7 — Configure NGINX and HTTPS access

Review the discovered LAN subnet and signed Ubuntu package plan. Install the approved NGINX and nginx-common version 1.24.0-2ubuntu7.23 only if no conflicting listener, package or configuration exists. This is an Ubuntu 24.04 Noble package revision, not an OS upgrade. The R04 guest repeats a fresh signed exact-version simulation immediately before HTTPS package installation, displays bounded APT errors and rejects missing exact installs, removals or upgrades before asking for package-plan approval. It checks the plan again immediately before installation. An earlier preflight PASS does not guarantee later availability. Create a non-CA server certificate with guest IP SAN, keep the private key root-only on Ubuntu, and configure NGINX on the guest IPv4 address at port 443. No HTTP listener, firewall changes, public ingress or tunnel. Verify certificate identity and HTTPS API locally. Export only the public certificate to the host's installation Verification directory.

Follow the [AWX Web Access Configuration Guide](AWX-Web-Access-Configuration-Guide.md) before proceeding to Step 8. Another CA-issued or customer-provided certificate is a separate reviewed change, not an R06 option.

<a id="awx-008-step-8"></a>

### AWX-008.8 — Verify browser access and administrator login

Trust the exact verified public certificate on the intended Windows account, obtain the initial password privately, and log in at the displayed HTTPS URL with no browser certificate warning. Run the launcher on the Hyper-V host after successful login. It verifies Windows TLS and the API, requires operator confirmation of administrator login and rechecks guest readiness. The host must also trust the public certificate even if the browser login occurred on a separate development workstation. Do not provide the password to the script or ChatGPT.

## 5. Expected outcome

AWX is operational with managed PostgreSQL on the dedicated disk. Browser administration uses local HTTPS. After all eight activities PASS, proceed to AWX-009 restart and persistence verification; then AWX-010 controller configuration and test job. PKI implementation is deferred until AWX is operational. Do not treat the temporary certificate as the final production trust architecture.

## 6. Validation status

R01 Steps 1–4 and R02 Steps 5–6 passed on the reference host. R02 corrected the legitimate PostgreSQL mount verification, and application readiness passed. R02 Step 7 stopped at APT; supplied D01 showed no NGINX installed, inactive service, available Noble revision 1.24.0-2ubuntu7.23 and unavailable original revision 1.24.0-2ubuntu7.19. Operator approved .23. R03 local Bash/Python syntax, pending identity, NGINX absence/partial state, service/port guards, package simulation, removal/upgrade rejection, bounded error output and controller continuation checks passed. R03 Steps 7–8 subsequently passed on the reference installation. Guarded recovery archived the prior pending records, installed exactly the approved two signed Ubuntu packages (zero upgrades/removals), and verified HTTPS with the exact certificate and IP. Windows HTTPS/API and operator-confirmed administrator browser login without a TLS warning passed, followed by guest and host revalidation. The browser certificate warning in the existing Edge session was resolved by restarting Edge after certificate trust was established; see the web access guide. Original R01/R02 executable bytes and PASS evidence remain preserved. Reference results are based on operator-supplied transcripts; local JSON files were not independently inspected. Full application restart/persistence remains AWX-009; controller/job verification remains AWX-010. No production readiness or exhaustive compatibility claim.
