# AWX External Dependencies

Secure Headway installation components resolve from the authenticated local installation root (an existing repository or extracted installation package). Both use the same launcher and manifest. Official external software sources listed here remain applicable; no internal repository account, network access, or checkout is required for an extracted package.

This list identifies the required software, versions and installation activities. Reuse suitable existing prerequisites. Do not install a component manually when an AWX installation procedure manages it.

[Return to Installation Roadmap](../installation/AWX-Installation-Runbook.md#21-installation-activities)

## Windows host prerequisites

| Dependency | Requirement | Check or install if missing |
|---|---|---|
| Windows | Windows 11 Pro or Enterprise, x64 | [AWX-001.2 — Windows readiness](../installation/AWX-Host-Preparation-Guide.md#awx-0012-r09--windows-operating-system-prerequisites). Resolve reported OS issues before continuing. |
| Windows PowerShell | 5.1 Desktop x64, including SHA-256 hashing and Authenticode | Built into Windows. [AWX-002.2.2 — Verify Windows capabilities](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-00222--verify-existing-windows-capabilities). Restore required Windows capabilities if missing. |
| Hyper-V | Hyper-V platform and PowerShell management tools | [AWX-001.4 — Verify virtualization](../installation/AWX-Host-Preparation-Guide.md#awx-0014-r01--hardware-virtualization-verification), then [AWX-001.5 — Verify or install Hyper-V](../installation/AWX-Host-Preparation-Guide.md#awx-0015-r01--hyper-v-installation-or-verification). |
| Windows-native curl | `curl.exe` with HTTPS and large-file support | Normally supplied by Windows; [AWX-002.2.2](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-00222--verify-existing-windows-capabilities) verifies it. Resolve missing capability through Windows servicing. |
| Windows OpenSSH client | Native SSH, SCP and key utilities | AWX-002.2.2 automatically locates the client suite, checks `ssh.exe -V`, and verifies availability of `scp.exe` and `ssh-keygen.exe`. If absent, add **OpenSSH Client** using [Windows Optional Features](https://learn.microsoft.com/en-gb/windows/client-management/client-tools/add-remove-hide-features), with administrator authorization. Windows OpenSSH Server is not required. Verify access in AWX-003V. |
| Windows IMAPI | IMAPI 2.0 file-system image COM capability | Built into Windows; [AWX-002.2.2](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-00222--verify-existing-windows-capabilities) verifies it. Resolve any COM capability failure; no separate ISO tool. |
| Git for Windows | Minimum **2.56.1.2**, required utilities functional | [AWX-002.2.3.2 — Check suitability](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-002232--determine-existing-git-for-windows-suitability). If absent or unsuitable, [select, acquire and authenticate the installer](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-002233--select-the-approved-git-installer-conditional), using the launcher-managed authenticated download; then [AWX-002.2.4 — Install or upgrade](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-00224--install-or-upgrade-git-conditional-separate-authorization). Rerun readiness; the launcher automatically remembers and revalidates the selected trusted READY installation. No executable path input or separate tool installers for bundled utilities. Do not downgrade a suitable installation. |
| GnuPG, GPGV, GPGCONF, OpenSSL and cygpath | Working Git for Windows utilities | Supplied with Git; [AWX-002.2.5 — Verify bundled capabilities](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-00225--verify-bundled-software-capabilities). No separate installers. |

Use the native Windows components on the physical Hyper-V host. Internet access to required official sources and registries, administrative access, working host-to-guest SSH and an HTTPS-capable browser are also needed. No WSL, standalone MSYS2, standalone GnuPG or separate ISO creation program is required.

## Ubuntu guest prerequisites

| Dependency | Requirement | Check or install if missing |
|---|---|---|
| Ubuntu Server ISO | **24.04.5 LTS**, amd64, original `ubuntu-24.04.5-live-server-amd64.iso` | [AWX-002.4 — Authenticate release information](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0024--acquire-and-authenticate-ubuntu-release-trust-artifacts) and [AWX-002.5 — Acquire or verify ISO](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0025--download-and-verify-the-original-ubuntu-iso). Reuse only the authenticated exact ISO. |
| Ubuntu Server | Dedicated **24.04.5 LTS** VM | [AWX-002.6–12 — Prepare artifacts](../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-002612-r11--prepare-installation-artifacts), [AWX-003 — Install Ubuntu](../installation/AWX-Ubuntu-VM-Installation-Guide.md#awx-003--create-and-install-ubuntu-vm-r09), then [AWX-003V — Verify](../installation/AWX-Ubuntu-VM-Installation-Guide.md#awx-003v-r08--verify-ubuntu-vm-installation). The machine-specific seed is generated automatically. |
| OpenSSH server and sudo | Working guest SSH and administrative capability | Provided by the Ubuntu installation. Verify in AWX-003V; use the intended VM console to resolve SSH/OS configuration failures. |
| Base Ubuntu utilities | Python 3, gzip, curl (where used), coreutils, OpenSSL, iproute2, systemd | Required working capabilities from Ubuntu. [AWX-004 — Storage](../installation/AWX-Installation-Runbook.md#7-configure-dedicated-database-storage-awx-004) and [AWX-005 — Ubuntu preparation](../installation/AWX-Installation-Runbook.md#8-prepare-ubuntu-for-kubernetes-awx-005) verify applicable prerequisites. |
| Storage utilities | util-linux and e2fsprogs | [AWX-004.1 — Verify storage prerequisites](../installation/AWX-Database-Storage-Configuration-Guide.md#awx-0041--verify-prerequisites-and-existing-storage). |
| gdisk | Working `sgdisk` | If missing in AWX-004.1, follow [Conditional Ubuntu utilities](#conditional-ubuntu-utilities) for gdisk only. |
| libzstd | Working `libzstd.so.1` | Required for [AWX-006 — K3s](../installation/AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006) runtime verification. |
| PyYAML | Working Python 3 `yaml` module | If missing in [AWX-007.1](../installation/AWX-Operator-Installation-Guide.md#awx-0071--verify-kubernetes-prerequisites), follow [Conditional Ubuntu utilities](#conditional-ubuntu-utilities) for python3-yaml only. |

If a base Ubuntu capability fails, resolve it on the intended guest using trusted Ubuntu Noble sources or Ubuntu installation repair procedures, then repeat the failed check. The only documented conditional utility installs are gdisk and PyYAML below. Do not upgrade or replace unrelated packages. Base Ubuntu security maintenance remains enabled; signed transitive APT dependencies are not individually version-pinned. See [Ubuntu package management](https://documentation.ubuntu.com/server/how-to/software/package-management/) if needed.

## Software installed by the AWX installation procedures

The following components are acquired, verified and installed by their associated activities. No separate manual installation is required.

| Dependency | Version or requirement | Installation activity |
|---|---|---|
| K3s | **v1.37.4+k3s1**, Linux amd64 | [AWX-006 — Install K3s](../installation/AWX-K3s-Installation-Guide.md#4-run-awx-006-r06). Acquires the exact installer, binary, checksums and system-image archive. |
| Kubernetes runtime and tooling | K3s-managed containerd, kubectl/Kustomize and release-matched system images | AWX-006; includes CoreDNS, pause, metrics-server, local-path provisioner, klipper-helm and BusyBox. Bundled Traefik and ServiceLB remain disabled. |
| AWX Operator | **2.19.1** | [AWX-007 — Install AWX Operator](../installation/AWX-Operator-Installation-Guide.md#run-awx-007-r06). |
| Operator metrics proxy | kube-rbac-proxy **v0.15.0**, pinned image | AWX-007. |
| AWX application | **24.6.1** | [AWX-008 — Deploy AWX](../installation/AWX-Application-Installation-Guide.md#3-run-awx-008-r09). |
| AWX execution environment | **24.6.1**, including Ansible and Python | AWX-008; [AWX-010 — Test job](../installation/AWX-Smoke-Job-Verification-Guide.md#verification-activities) verifies actual execution. |
| PostgreSQL | **15**, operator-managed | AWX-008, using dedicated persistent storage. |
| Redis | **7**, operator-managed, pinned image | AWX-008. |
| Project initialization image | CentOS Stream 9, pinned image | AWX-008 verifies its identity; executes only when needed by project storage configuration. |
| NGINX and nginx-common | **1.24.0-2ubuntu7.23** | [AWX-008.1 — Verify prerequisites and signed package availability](../installation/AWX-Application-Installation-Guide.md#awx-0081--verify-prerequisites), then [AWX-008.7 — Configure NGINX and HTTPS](../installation/AWX-Application-Installation-Guide.md#awx-0087--configure-nginx-and-https-access). |
| Temporary HTTPS certificate | Local, IP-specific server certificate | AWX-008; follow [Web access configuration](../installation/AWX-Web-Access-Configuration-Guide.md) to verify and trust it. No separate PKI service is required. |

Use only the verified versions, image digests and trusted software sources specified by the installation procedures. Stop if a required artifact is missing, different or untrusted. Do not substitute other versions or bypass signature, checksum, certificate or package-plan checks.

## Conditional Ubuntu utilities

Use this conditional branch only on the verified intended Ubuntu guest, when AWX-004.1 reports missing sgdisk (gdisk) or AWX-007.1 reports missing PyYAML (python3-yaml). Existing working utility is retained. Verify guest identity and supported Ubuntu release; review configured sources and signing/trust (official Ubuntu Noble repositories, no untrusted third-party source or insecure options). Separate approval is needed to install software. Refresh signed metadata; this updates package lists, not installed packages. Stop on signature/source/metadata errors.

Select only the missing utility:
```bash
# Set one according to the missing capability; do not install both unnecessarily.
package=gdisk
# Or: package=python3-yaml
sudo apt-get -o APT::Update::Error-Mode=any update
apt-cache policy "$package"
```
Review the candidate and origin. If no trusted supported candidate, stop. Discover and review the exact simulated plan:
```bash
version=$(apt-cache policy "$package" | awk '$1 == "Candidate:" { print $2 }')
test -n "$version" && test "$version" != '(none)' || exit 1
sudo apt-get -s --no-install-recommends --no-upgrade --no-remove install "$package=$version"
```
Review all changes: expected package/dependencies only, zero removals/upgrades, correct signed sources. If anything differs or a conflict requires modifying installed software, stop. Only after explicit administrator authorization, repeat the simulation, verify the same plan and run:
```bash
sudo apt-get --no-install-recommends --no-upgrade --no-remove install "$package=$version"
dpkg-query -W "$package"
```
Review native approval prompt before accepting. Record actual version locally and rerun sgdisk --version or python3 -c 'import yaml; print(yaml.__version__)' as applicable, then the exact failed read-only AWX prerequisite step. This is not a substitute for explicitly pinned NGINX checks.

[Return to Installation Roadmap](../installation/AWX-Installation-Runbook.md#21-installation-activities)
