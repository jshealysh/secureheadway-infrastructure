# AWX K3s Installation Guide

[Return to the AWX Installation Runbook](AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006)

**Status: Approved installation design; release candidate awaiting approval. No executable launcher has been released.**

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

**Candidate: v1.37.4+k3s1, Linux amd64. NOT YET APPROVED FOR INSTALLATION.** The earlier research VM ran v1.37.2+k3s1 and AWX Operator 2.19.1 / AWX 24.6.1. The candidate is a newer non-prerelease patch of the same Kubernetes minor series, published 2026-12-16. It includes updated Kubernetes and containerd, among other component fixes. The [SUSE support matrix](https://www.suse.com/suse-k3s/support-matrix/all-supported-versions/k3s-v1-37/) lists Ubuntu 24.04 and x86_64 for this release. The [operator release](https://github.com/ansible/awx-operator/releases/tag/2.19.1) and [installation documentation](https://docs.ansible.com/projects/awx-operator/en/latest/installation/basic-install.html) do not establish specific certification of the proposed K3s patch with the selected AWX versions. Validate the integrated workload in AWX-007/008. No production compatibility or vulnerability-free claim.

### Proposed immutable references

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

Research verification: source file retrieved independently by full commit and release tag using GitHub connector; the bytes and blob SHA matched. Locally computed SHA256 and Git blob hash matched the stated values. The official release page links the release commit and release workflow run confirms the short commit and tag. Binary digest is observed release metadata, not a computed hash of acquired binary bytes. The checksum asset could not be read through the research web tool; its exact record and the downloaded binary hash must match the pre-approved digest at acquisition. No binary acquisition or execution took place. Reviewed upstream release workflow checksum generation and repository advisory list; no binary signature/attestation verified. The candidate relies on GitHub/upstream release-account and HTTPS trust if no independently verifiable signature is established; this limitation requires explicit approval. See [F.5 P01–P08](../history/AWX-Implementation-History.md#f5-awx-012c364--pinned-version-installer-and-binary-provenance-policy-review-draft).

### Installer behavior

Pinned installer source and [official installation environment variable documentation](https://docs.k3s.io/reference/env-variables) support skip-download, skip-enable and skip-start controls. Inspect exact root-controlled execution, clean environment and path assumptions during development; stage verified binary and installer, rehash before use. Use skip-download, skip-enable and skip-start together so service activation is deferred until the storage check. Do not use a mutable curl-to-shell installer. This is an online Kubernetes installation; normal runtime image pulls are separate from the pinned installer and binary acquisition.

## 4. Installation activities (approved design, execution pending)

<a id="awx-006-step-1"></a>

### AWX-006.1 — Verify installation prerequisites

Verify AWX-003V, AWX-004 and AWX-005 evidence, current Hyper-V VM identity and disk topology, installed Ubuntu release and architecture, configured networking, SSH/sudo access, swap/modules/sysctls, existing database filesystem UUID and actual free capacity, and absence of an existing K3s installation or conflicting workload.

<a id="awx-006-step-2"></a>

### AWX-006.2 — Acquire and verify approved K3s installation software

After approval, acquire exact pinned installer, binary and checksum asset on the Hyper-V host, using bounded downloads and approved HTTPS redirects. Check architecture and expected SHA256, reject missing or duplicate checksum entries, and record a local manifest. Independently verify the manifest and acquired bytes. Do not execute when any integrity or provenance check fails.

<a id="awx-006-step-3"></a>

### AWX-006.3 — Install K3s without starting the service

Stage verified bytes on the target guest using verified SSH, enforce root ownership, recheck hashes and execute the pinned installer with no download, enable or start. Verify service exists but is not active/enabled.

<a id="awx-006-step-4"></a>

### AWX-006.4 — Configure the K3s storage startup dependency

Create /etc/systemd/system/k3s.service.d/10-require-awx-postgresql-mount.conf with the following approved configuration:

```ini
[Unit]
RequiresMountsFor=/var/lib/awx-postgresql
```

Review effective systemd dependencies, verify the expected filesystem identity, and refuse startup with missing/wrong storage. Do not overwrite unrelated configuration. A mount dependency alone is not continuous filesystem health monitoring or a UUID verification.

<a id="awx-006-step-5"></a>

### AWX-006.5 — Start K3s and verify Kubernetes readiness

Enable and start only after the dependency and mount identity checks. Verify the exact installed version, local API readiness, matching node identity and Ready status, expected system workload readiness and networking. Use an explicit local kubeconfig; do not print credentials, tokens or unfiltered K3s configuration. Bounded readiness waits; no arbitrary remediation.

<a id="awx-006-step-6"></a>

### AWX-006.6 — Configure dedicated PostgreSQL persistent storage

Verify the mounted filesystem and capacity, create the dedicated data directory, then configure and validate StorageClass and local PV with the approved settings. Preserve the default local-path StorageClass and do not claim PV Bound before a consumer is deployed. The expected PV state is Available. Do not create PostgreSQL workloads or assume future container UID/GID.

<a id="awx-006-step-7"></a>

### AWX-006.7 — Restart the VM and verify the Kubernetes environment

Authorize graceful restart; verify a new boot, automatic mount, prerequisites, K3s enabled/active, node and API readiness, system workloads, unchanged PV/StorageClass and storage identity. Record verification evidence. Missing/wrong-storage negative checks use safe fixtures, not detachment of the permanent VM's database disk.

## 5. Execution status

No AWX-006 R01 launcher or guest script is released yet. Exact version and the upstream trust limitation need approval. The seven activities and storage design are accepted; artifact acquisition and installation remain pending. Follow the existing AWX-005 verification checkpoint until the executable procedure is published.
