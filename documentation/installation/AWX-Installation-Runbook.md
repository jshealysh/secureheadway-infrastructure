# Secure Headway — AWX Installation Runbook

**Step:** AWX-012C.3  
**Baseline:** 2026-12-02  
**Status:** Review draft; not an executable or validated rebuild procedure.

## 1. Purpose and prerequisites

This document records the installation sequence for the dedicated persistent AWX management VM. The architecture and configuration baseline have been accepted by the user. The existing AWX installation and reference Kubernetes cluster must be preserved. No rebuild or infrastructure modification is authorized by this document.

Companion documents:

- [AWX Architecture](../architecture/AWX-Architecture.md)
- [AWX Configuration Baseline](../configuration/AWX-Configuration-Baseline.md)
- [Current State Index](../current-state-index.md)
- [Network recovery runbook](../operations/2026-11-30-hyper-v-external-switch-migration-and-awx-recovery.md)

For each future implementation step, record target, timestamp, approved script revision, BEGIN/END markers, actual sanitized output, exit status and independent PASS/FAIL verification. Stop dependent work on failure. Preserve evidence and investigate before retrying. Never publish credentials, private keys, password hashes or Kubernetes tokens.

## 2. AWX-001 — Planning

Target: Hyper-V host 172.16.0.11.

| Configuration | Approved baseline |
|---|---|
| VM | ubuntu-awx-01 |
| Generation | 2 |
| CPU | 4 vCPU |
| Memory | 12 GiB static |
| OS disk | 80 GiB |
| PostgreSQL disk | 40 GiB, separate |
| Network | Public Virtual Switch, external |
| Guest address | 172.16.0.17/24 |
| Gateway | 172.16.0.1 |
| Operating system | Ubuntu Server 24.04.5 LTS |

AWX is outside the disposable target cluster. OPNsense is not involved. Verify host capacity, address reservations, VM identity, MAC uniqueness, disk paths and switch configuration before any provisioning. Existing resources are not authorized for deletion.

## 3. AWX-002 — Installation media

Target: Windows host and Ubuntu WSL.

Use the approved Ubuntu autoinstall ISO and AWX-specific NoCloud seed. The historical seed source was adapted from the PKI template. The original full sanitized user-data has not been recovered for this draft.

Required checks: hostname ubuntu-awx-01, deploy identity, authorized public key, static network settings, installer-compatible schema, cidata volume label, exact root filenames /meta-data and /user-data.

Historical correction: the original seed had incorrect uppercase/truncated filenames. AWX-002K verified corrected root filenames and cidata label; ISO size 374784 bytes was observed, not a required constant.

**Critical:** the original storage template selects the smallest disk. Only the 80 GiB OS disk may be attached during installation.

Gate: approved source and media verification, followed by explicit first-boot authorization. Exact source and schema validation remain outstanding.

## 4. AWX-003 — Hyper-V and Ubuntu installation

Target: Hyper-V host, then ubuntu-awx-01.

Provision according to the approved configuration baseline. Verify Gen2, Secure Boot off, static memory, processor count, network attachment, OS disk identity and installer/seed DVD paths. Inspect actual firmware boot-device objects rather than assuming a DVD boot-type string.

After installation verify OS identity, hostname, CPU, memory, root filesystem, static IPv4, default route, DNS and SSH connectivity. Confirm boot from OS disk before attaching the database disk.

Historical result: Ubuntu 24.04.5 LTS, kernel 6.8.0-151, root ext4 on sda2. Existing checkpoint chain was preserved; automatic checkpoints disabled. Device names and patch versions are historical observations.

## 5. AWX-004 — PostgreSQL filesystem

Target: Hyper-V host, then ubuntu-awx-01.

Attach the approved separate 40 GiB database disk after OS installation. Independently verify disk identity, root ancestry, existing signatures and mount status. Partitioning and formatting require a separately reviewed device-specific procedure and explicit authorization. This draft intentionally does not supply a destructive script.

Expected filesystem: ext4, mounted at /var/lib/awx-postgresql using its actual filesystem UUID in fstab. Local volume directory: /var/lib/awx-postgresql/data. Preserve original fstab and existing checkpoints.

Gate: verify correct filesystem identity and persistent mount after approved reboot. Never reuse the historical UUID as a fresh-install constant.

Historical result: dedicated sdb1 ext4 mount verified; December 2 observation 40G total, 79M used, 37G available. Capacity display is informational.

## 6. AWX-005 — K3s prerequisites

Target: ubuntu-awx-01.

Approved settings: persistent swap disablement, overlay and br_netfilter modules, IPv4 forwarding and bridge IPv4 netfilter enabled. Preserve the original swap file and configuration backups. No UFW changes requested.

Gate: independent verification after reboot of swap status, modules, sysctls and database mount. Historical AWX-005D.2 passed.

## 7. AWX-006 — K3s and storage

Target: ubuntu-awx-01.

Recorded K3s version v1.37.2+k3s1; containerd 2.3.7-k3s1. Traefik and ServiceLB disabled; node IP 172.16.0.17; kubeconfig mode 0600. Review release availability and provenance before future installation. Historical stable-channel discovery returned HTML rather than a valid release tag. Initial node registration was transiently incomplete.

K3s service must be active/enabled, node Ready and API ready. Require systemd mount dependency on /var/lib/awx-postgresql. Verify filesystem identity before creating local storage.

| Storage field | Baseline |
|---|---|
| StorageClass | awx-postgresql |
| Provisioner | kubernetes.io/no-provisioner |
| Binding | WaitForFirstConsumer |
| PV | awx-postgresql-pv |
| Capacity | 30Gi declared |
| Access | ReadWriteOnce |
| Reclaim | Retain |
| Node affinity | ubuntu-awx-01 |
| Local path | /var/lib/awx-postgresql/data |

Default local-path storage remains unchanged. See configuration baseline for reconstructed manifest. Validate exact original configuration before reuse. Retain is not backup; declared capacity is not a quota.

## 8. AWX-007 — AWX Operator

Target: ubuntu-awx-01, namespace awx.

Recorded operator release 2.19.1. Historical proxy image returned HTTP 404; corrected Quay proxy and operator image digests are documented in the configuration baseline. Do not revert to the unavailable image. Exact original Kustomize substitution key requires comparison with guest files.

Gate: render and review all resources, verify image references, namespace and CRDs, validate server-side, then verify operator rollout and readiness. Historical AWX-007M/N passed. This draft does not establish fresh render or vendor compatibility validation.

## 9. AWX-008 — AWX application and administrative access

Target: ubuntu-awx-01 and workstation 172.16.0.14.

AWX 24.6.1, one web/task replica, PostgreSQL 15, ClusterIP service, dedicated PostgreSQL StorageClass, 30Gi request, data-volume initialization and PVC retention enabled. Use the approved baseline as configuration reference.

Gate: operator/web/task deployments ready, PostgreSQL StatefulSet ready, migration complete, PV and PVC Bound, AWX Successful=True and Failure=False, internal API responds with approved version. Confirm authenticated administrator access separately.

Administrative access uses SSH forwarding from local port 18080 to the discovered AWX ClusterIP on port 80. Rediscover service IP after rebuild. Use authorized key and trusted host-key verification; handle initial password privately. Prefer loopback binding. Historical MobaXterm wildcard listener isolation was deferred by the user; remote accessibility was not tested.

Historical service IP 10.43.152.163 is not a desired-state constant. SSH socket activation explains active socket with disabled service unit.

## 10. AWX-009 — Persistence and controlled restart

Target: ubuntu-awx-01 and workstation.

Before approved reboot, verify database mount, volume mapping, SQL readiness and capture private database fingerprint. Include database name, PostgreSQL version, cluster identifier and aggregate record counts. Validate that all expected fields are present. Historical fingerprint capture initially failed because stdin was not forwarded to the SQL process; corrected AWX-009D.1 captured results.

After approved reboot, confirm changed boot time, K3s readiness, workloads, same filesystem UUID, Bound storage, AWX conditions, API and matching database fingerprint. Restore workstation tunnel as necessary.

Historical AWX-009F: exact fingerprint match; PostgreSQL 15.19, 170 tables, one user, organization, inventory and project, zero jobs, 294 migrations. These are historical counts, not fresh-install requirements. Count parity is not row-level integrity. Backup, restore and disaster recovery were not tested.

## 11. AWX-010 — Controller configuration

Target: authenticated AWX UI. Preserve default/demo objects.

| Object | Approved recorded setting |
|---|---|
| Organization | Secure Headway |
| Inventory | Secure Headway Infrastructure |
| Group | ubuntu_servers |
| Project | Secure Headway Infrastructure Automation |
| SCM | Public secureheadway-infrastructure Git repository, main |
| Project options | Clean; update revision on launch; cache timeout 0 |
| Execution environment | AWX EE (24.6.1) |
| Job template | Secure Headway - AWX Smoke Test |
| Playbook | ansible/playbooks/awx-smoke-test.yml |
| Limit | localhost |
| Timeout | 120 seconds |

Verify saved objects against the configuration baseline. Inventory/group remain empty; no remote host authorization. Sync project and verify reviewed revision. Launch localhost smoke test only after approval. Capture actual revision, job status and downloaded stdout.

Historical job 3 Successful: Ansible 2.15.12, Python 3.9.19, localhost ok=5 changed=0 unreachable=0 failed=0. Inline UI output was missing; downloaded stdout independently confirmed success. No fresh job executed for this draft.

## 12. Acceptance and continuation

| Phase | Historical evidence reference | Draft status |
|---|---|---|
| Seed media | AWX-002K | Source/schema validation pending |
| VM and OS | AWX-003 | Rebuild procedure validation pending |
| Database disk | AWX-004 | Device-specific script pending |
| Prerequisites | AWX-005D.2 | Rebuild validation pending |
| K3s/storage | AWX-006 | Rebuild validation pending |
| Operator | AWX-007M/N | Exact overlay/render validation pending |
| Application | AWX-008 | Rebuild validation pending |
| Persistence | AWX-009F | Historical PASS; no fresh test |
| Controller | AWX-010P.1/Q | Historical PASS; no fresh test |

Outstanding: exact sanitized installation sources, complete reviewed implementation and verification scripts, original manifest comparison, immutable dependency policy, full actual output evidence and independent rebuild testing. Historical acceptance does not establish reproducibility of this draft.

This document is a procedural review draft, not the complete executable runbook originally envisioned. No scripts were executed, no infrastructure changed and no GitHub publication was performed during its creation. Historical references derive from the previously retrieved current-state index and configuration baseline; full cross-document validation remains AWX-012D.

Next: user review and publication, independent content verification, resolution of documentation gaps, then AWX-012C.4 operations runbook when authorized.
