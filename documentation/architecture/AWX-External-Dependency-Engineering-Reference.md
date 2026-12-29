# AWX External Dependency Engineering Reference

**Internal Secure Headway engineering record — not customer installation instructions.**

[CLIENT-016 — Customer-focused installation documentation](../SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-29--approved-customer-focused-installation-documentation-client-016) separates the customer dependency list from engineering provenance, immutable asset/image identities, qualification obligations and controlled change history. The current customer dependency list and active conditional utility procedure are in [AWX External Dependencies](AWX-External-Dependencies.md). Only that document and the current installation guides are the instruction path. Do not execute the archival instructions below as an additional installer.

The following R01 engineering inventory is retained verbatim from the pre-separation authoritative document at commit `390e94614e59c37f63cbda3b4e4d4863e568258c` (`documentation/architecture/AWX-External-Dependencies.md`). Its original acceptance, evidence and pending-qualification statements retain their historical meaning. The code blocks and pins are preserved for traceability, not reapproved by this documentation change. The separation does not alter any executable, dependency version, digest, software trust or release acceptance requirement.

---

# AWX external dependency inventory and controlled acquisition

Revision R01 | 2026-12-27 | Approved AWX-CD-001A.4 development source baseline. Native qualification pending.

## Purpose

One authoritative installation under CLIENT-014, reused internally and for customer distribution; see [release design](Infrastructure-Release-and-Distribution-Design.md) and [software lifecycle design](Software-Version-Lifecycle-Design.md). Scripts and their reviewed upstream pins are the authoritative execution inputs. This inventory is not a separate installer, runtime resolver or release manifest. Preserve SW-VERSION-001–014; SV-D02–14 deferred. External availability is not guaranteed by a version label. No approved product version changed.

## Direct dependency inventory

| Dependency | Approved identity | Acquisition and validation |
|---|---|---|
| Ubuntu Server ISO | ubuntu-24.04.5-live-server-amd64.iso; SHA-256 97f3d7ffb032c3eb3b23d2c8be9cc76e60c2c1f2c0146ba5ba9fe01cafae0fd8 | [Canonical 24.04.5](https://releases.ubuntu.com/24.04.5/), signed SHA256SUMS, approved fingerprint 843938DF228D22F7B3742BC0D94AA3F0EFE21092. Two independent trust/ISO steps require the fixed approved hash; reject a signed different hash before promotion/acquisition. |
| Git for Windows | Minimum 2.56.1.2; approved installer Git-2.56.1.2-64-bit.exe, 75,244,576 bytes; SHA-256 4666c08263a3d9e2b2631cc27a4b4b4fac67ce9815470b8fe10219dc09bd8b1f | [Approved v2.56.1.windows.2 release](https://github.com/git-for-windows/git/releases/tag/v2.56.1.windows.2); reuse administrator-trusted READY installation at/above minimum; conditional exact installer with Windows Authenticode, expected publisher and timestamp, then R02 READY. |
| K3s | v1.37.4+k3s1, Linux amd64 | [Release](https://github.com/k3s-io/k3s/releases/tag/v1.37.4%2Bk3s1), pinned upstream install script and release binary/checksum/archive below, root byte verification and exact runtime checks; no mutable latest fallback in acquisition. |
| AWX Operator | 2.19.1, commit dd37ebd440edf953d822f2c134833a44a8e77532 | [Official release](https://github.com/ansible/awx-operator/releases/tag/2.19.1), exact 20 files in [Operator guide](../installation/AWX-Operator-Installation-Guide.md); individual length, SHA-256, upstream Git blob byte checks and expected images. |
| AWX | 24.6.1 | [Official release](https://github.com/ansible/awx/releases/tag/24.6.1), five exact approved image digest sets (below), actual registry metadata/layer and workload identity verification. |
| NGINX | nginx and nginx-common 1.24.0-2ubuntu7.23 | Signed Ubuntu Noble, noble-updates and noble-security main repositories; private fresh APT metadata and exact package simulation before AWX deployment; repeat and confirm immediately before actual install. No automatic replacement version. [USN-9796-1](https://ubuntu.com/security/notices/USN-9796-1). |

## K3s external assets

| Item | Bytes | SHA-256 |
|---|---:|---|
| [install.sh](https://raw.githubusercontent.com/k3s-io/k3s/7543011913203918f19d4049d8cc58ab42d67605/install.sh) | 38,620 | ed01f89fd977bf20ac1516bbebf8370bf3ddbaa55dac8aba610956a4c78cc00b |
| k3s | 81,477,794 | ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107 |
| sha256sum-amd64.txt | 359 | 774716f5e703a8dbd7ee777a3d5e1e18771cf9a9ae1380b7903b3a6820254e8f |
| k3s-airgap-images-amd64.tar.zst | 194,569,495 | 9bd1081c012605c23abab108706f6b6e6a21901018c7525ae189893dbfe7dc08 |

Official release asset base: https://github.com/k3s-io/k3s/releases/download/v1.37.4%2Bk3s1/ . Installer and image-list source were independently byte-verified; binary, checksum and archive sizes/digests are release metadata until actual download. The independently matched [image list](https://github.com/k3s-io/k3s/blob/7543011913203918f19d4049d8cc58ab42d67605/scripts/airgap/image-list.txt) is 377 bytes, SHA-256 0c9fa02811cb017a5db02e25310dbd0b35786cd8da3d68b63f24a4e0f79582fd:

```text
docker.io/rancher/klipper-helm:v0.14.2-build20261207
docker.io/rancher/klipper-lb:v0.4.18
docker.io/rancher/local-path-provisioner:v0.0.38
docker.io/rancher/mirrored-coredns-coredns:1.15.0
docker.io/rancher/mirrored-library-busybox:1.38.0
docker.io/rancher/mirrored-library-traefik:3.8.1
docker.io/rancher/mirrored-metrics-server:v0.9.1
docker.io/rancher/mirrored-pause:3.10.2
```

Native import from /var/lib/rancher/k3s/agent/images/ with exact verified archive. K3s flags unchanged; Traefik/ServiceLB disabled. Verify OCI identities, CRI configs, pod image IDs and sandbox references; native archive layout, sandbox/CRI behavior, first-start/restart and no registry fallback must be tested on an isolated guest with registry access blocked for K3s boot. No full offline AWX or signature/vulnerability-free claim. Source: [official K3s air-gap documentation](https://docs.k3s.io/installation/airgap), [image import](https://docs.k3s.io/add-ons/import-images).

## AWX workload and Operator pins

Full immutable digests (without sha256: prefix); actual execution references are in the existing scripts. Operator/proxy configuration digest is derived from the verified child manifest. All 20 upstream Operator files matched the approved actual bytes, SHA-256 and Git blob identity in A.4 assessment. Previous registry evidence is historical; fresh manifests and actual layers must be verified.

| Repository | Index SHA-256 | linux/amd64 child SHA-256 | Config SHA-256 |
|---|---|---|---|
| quay.io/ansible/awx-operator | 7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901 | 53ac69ccc5d8f492f92daa9bfee894797a3aa091bc9291c80b333ebc04779a33 | Derived from verified child manifest |
| quay.io/brancz/kube-rbac-proxy | 2c7b120590cbe9f634f5099f2cbb91d0b668569023a81505ca124a5c437e7663 | a02db6144ae2a082e799f0c3a4ecd82f28a91dbd9885040221ff904e957ab95a | Derived from verified child manifest |
| quay.io/ansible/awx | 5d47e132014ae4c6a026a2e8f19ce7b3cf3c8f313d59e44fdfa95cd9f3669209 | 07f20882f1f163c0071945e03544a165c2a4e275164c1bf5f0111cd0821fa736 | 87ab0ba4bf6828b060bd4d035e412eb633c58028be24ac4e22b0756b128cb7a1 |
| quay.io/ansible/awx-ee | 89593d2a0268acacdbd1c075d8810ab50d961cf7769e36de19219bb6cb4efcc1 | d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b | f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217 |
| quay.io/sclorg/postgresql-15-c9s | 60d26c871acef3980287384c0d0dbd8cdddcbbac367ff40f88c15553cc387599 | 394cafe20183a52936d4f596150ccdc8b405eb7bc9bce90f3af3c24cfe3b32a4 | 3d129c5da5d9b17489beb2bbfd069916404c143370a3509f8fa2f0586a78a0b0 |
| registry-1.docker.io/library/redis | 19f8c410eb398a34e767a57c9fd37cb9fb6e8c7b34439db8e8b856d861c10669 | f8dada23a30c9fb17a076b41caffd5e0fa2f9cb8e8d4fbd6a433fff301b7a102 | a2b507fe6b2e82fcb18886555c8366638942bc435c61b4d93d76296dd34ae500 |
| quay.io/centos/centos | b33c02027732769fe042ef2c4b9ae7ba3f60bd9c04cc4bc0bae4ab99b25c9da9 | 4749356721783432b676d1af390d3c67df1a59e6de5831d6d5ca8b619ef005ec | 8b6829ce37560d2ac362828428c9895b24a3930c3e59fe830d648da2660b3a4a |

The existing verified index/child/config and deployment checks remain unchanged. Retain proxy authentication/authorization. No mutable tag-only substitutions. Before client release qualify fresh registry availability, actual layer pulls and running container IDs (including projects-init if used), exact digest-specific component/vulnerability review and appropriate disposition of significant findings. Review compatibility of PostgreSQL, Redis, EE and the complete AWX stack via actual smoke job and isolated installation. No new scanner or lifecycle platform authorized; use existing approved tooling or separately review a scanner. Source matches or historical runtime PASS alone do not establish security/support suitability. Preserve reference results and document limitations.

## Conditional Ubuntu utilities

Base Ubuntu security updates remain enabled; signed APT transitive packages are not a frozen product version list. Required capabilities include OpenSSH/sudo, Python 3 and PyYAML, gzip, curl where used, coreutils, OpenSSL, iproute2, systemd, util-linux/e2fsprogs, gdisk/sgdisk and existing libzstd.so.1. Host requires supported Windows PowerShell 5.1, Hyper-V, Windows OpenSSH/curl, IMAPI, and the approved Git distribution's GPG/GPGV/GPGCONF/OpenSSL/cygpath. Observe actual installed versions during qualification. No new minimum or blanket OS update/upgrade.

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

## Controlled change and release gate

1. Keep approved direct versions/digests while sufficient. Obtain only verified official sources or explicitly approved retained artifacts; verify byte identity, platform, signed metadata or applicable trust. Never infer authenticity from a web listing.
2. Missing/mismatched/untrusted artifact, unsupported identity or unqualified package plan: stop the dependent activity, identify the component and failure; no silent latest upgrade, mirror, downgrade or verification bypass.
3. If change is necessary, review exact candidate, provenance, availability, security, affected scripts and evidence, compatibility plus clean install/recovery tests before approval. Make genuine corrections in the authoritative installation (CLIENT-014), publish new immutable revisions and independently verify.
4. AWX-CD-001B qualifies corrected baseline on an authorized isolated host. AWX-CD-002 separately creates authenticated release-local dependency resolution/manifest and installation/recovery package under REL-009. Review third-party distribution rights before bundling artifacts. Qualify without internal repository access; no claim of client or production readiness until evidence satisfies the applicable gates.

A.4 source remediation does not qualify actual ISO signatures, Authenticode, K3s archive/CRIs, registry pulls/security, signed native APT plans or Windows/Hyper-V runtime.
