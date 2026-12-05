# Secure Headway — AWX Configuration Baseline

Baseline: 2026-12-02 | AWX-012C.2 | Draft for user review

## 1. Scope and evidence rules

Companion to [AWX Architecture](../architecture/AWX-Architecture.md), approved by the user in conversation before AWX-012C.2. This is a recorded baseline, not a fresh live inventory or authorization to apply changes. Historical settings are identified by step; reconstructed YAML expresses recorded fields but is not a byte-for-byte copy of guest files. Dynamic values are observations, not mandatory desired state. Full validation remains AWX-012D.

## 2. Hyper-V and networking

| Setting | Recorded value | Evidence |
|---|---|---|
| VM | ubuntu-awx-01 | AWX-003A |
| Generation / Secure Boot | 2 / Off | AWX-003B |
| Processor count | 4 | AWX-003A |
| Static memory | 12 GiB (12884901888 bytes) | AWX-003A |
| VM network | Public Virtual Switch; static MAC 00155D284014 | AWX-003A |
| OS disk | 80 GiB; SCSI 0:0 | AWX-004B |
| OS base VHDX | E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-OS.vhdx | AWX-003A |
| Database VHDX | E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-PostgreSQL.vhdx; dynamic 40 GiB; SCSI 0:3 | AWX-004A.2 |
| Automatic checkpoints | Disabled; existing checkpoint preserved | AWX-004C |
| Installer DVD / seed DVD | SCSI 0:1 / 0:2 at installation | AWX-003B.1 |
| Host management IPv4 | 172.16.0.11/24 manual | AWX-011B.13B.1 |
| External switch | External; Marvell AQtion 10Gbit Network Adapter; AllowManagementOS=True | AWX-011B.13B.2 |
| Host gateway / DNS | 172.16.0.1 / 8.8.8.8; DHCP disabled | AWX-011B.13B.1 |
| Guest IPv4 / interface | 172.16.0.17/24 / eth0 | AWX-003D, B.13B.4 |
| Guest gateway / DNS | 172.16.0.1 / 1.1.1.1, 8.8.8.8 | AWX-003D; historical |
| Workstation | 172.16.0.14 | AWX-011B.13B.3 |

The host route metric 256 and interface metric 25 are observed values, not exact-match gates. Require correct gateway in both stores, sole active default route for current single-uplink design, correct selected source/route and functional connectivity. No OPNsense dependency for AWX. OS differencing chain existed at AWX-004B; current chain and DVD attachment state require inspection. Install Ubuntu with only OS disk attached; smallest-disk autoinstall selection is a known hazard. Do not delete checkpoints or format disks from this baseline.

## 3. Ubuntu and K3s prerequisites

Ubuntu 24.04.5 LTS, x86-64, installation kernel 6.8.0-151-generic. Historical root filesystem /dev/sda2 ext4; EFI /dev/sda1 VFAT. Swap disabled persistently; original swap file retained. UFW inactive at AWX-006A; no firewall changes requested.

Recorded /etc/modules-load.d/99-awx-k3s.conf:
```text
overlay
br_netfilter
```

Recorded /etc/sysctl.d/99-awx-k3s.conf:
```ini
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-iptables = 1
```

AWX-005D.2 verified these prerequisites after reboot. Exact current kernel, full netplan, cloud-init user-data and effective firewall configuration have not been re-inspected.

## 4. Dedicated PostgreSQL filesystem

| Setting | Recorded value |
|---|---|
| Device at installation | /dev/sdb1 |
| Partition label | AWX-PostgreSQL |
| Filesystem | ext4; label AWX-PostgreSQL |
| Mountpoint | /var/lib/awx-postgresql |
| Local volume directory | /var/lib/awx-postgresql/data |
| Database data directory | /var/lib/awx-postgresql/data/data/userdata |
| Container data directory | /var/lib/pgsql/data/userdata |
| Data directory ownership/mode | Numeric owner 26; mode 0700 (historical AWX-009B) |

Recorded fstab pattern (filesystem UUID intentionally parameterized for rebuild):
```fstab
UUID=<verified-database-filesystem-uuid> /var/lib/awx-postgresql ext4 defaults 0 2
```

Original UUID is recorded in AWX-006G. Discover actual UUID and independently verify disk identity; never reuse an old UUID or assume /dev/sdb1 on a new VM. December 2 mount observed /dev/sdb1, 40G total, 79M used, 37G available, 1% reported usage. Capacity display is informational.

## 5. K3s configuration

| Setting | Recorded value |
|---|---|
| Version | v1.37.2+k3s1 |
| Runtime | containerd 2.3.7-k3s1 |
| Node | ubuntu-awx-01; single control plane |
| Service | k3s active and enabled |
| Unit | /etc/systemd/system/k3s.service |
| Kustomize | v5.8.1 at AWX-007A |
| Default storage | local-path; rancher.io/local-path; Delete; WaitForFirstConsumer; expansion false |
| Default storage path | /var/lib/rancher/k3s/storage |
| Local-path image | rancher/local-path-provisioner:v0.0.37 at AWX-006F |

Recorded server options:
```text
--disable traefik
--disable servicelb
--node-ip 172.16.0.17
--write-kubeconfig-mode 600
```

Recorded drop-in /etc/systemd/system/k3s.service.d/10-require-awx-postgresql-mount.conf (AWX-006R):
```ini
[Unit]
RequiresMountsFor=/var/lib/awx-postgresql
```

Mount dependency verified after restart. It is not continuous mount/UUID monitoring. Do not publish kubeconfig or tokens.

## 6. Kubernetes storage configuration

Reconstructed manifest from AWX-006P/T/U and AWX-008B, corresponding to guest ~/awx-postgresql-storage.yaml. Not retrieved from guest; do not apply to current bound volume.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: awx-postgresql
provisioner: kubernetes.io/no-provisioner
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: false
---
apiVersion: v1
kind: PersistentVolume
metadata:
  name: awx-postgresql-pv
spec:
  capacity:
    storage: 30Gi
  accessModes:
    - ReadWriteOnce
  volumeMode: Filesystem
  persistentVolumeReclaimPolicy: Retain
  storageClassName: awx-postgresql
  local:
    path: /var/lib/awx-postgresql/data
  nodeAffinity:
    required:
      nodeSelectorTerms:
        - matchExpressions:
            - key: kubernetes.io/hostname
              operator: In
              values:
                - ubuntu-awx-01
```

Non-default StorageClass. Operator-generated PVC postgres-15-awx-postgres-15-0 in awx namespace binds to this PV; both Bound on December 2. Do not manually create a duplicate claim. 30Gi is declared capacity, not enforced quota. Retain is not backup.

## 7. AWX Operator

Namespace awx; release 2.19.1; source tag commit dd37ebd440edf953d822f2c134833a44a8e77532. Deployment awx-operator-controller-manager. Recorded local directory /home/deploy/awx-operator-install. Original operator-rendered.yaml failed proxy pull; corrected operator-corrected.yaml passed strict server dry-run and rollout (AWX-007M).

Reconstructed Kustomize overlay expressing recorded image overrides (AWX-007F/L/M); exact original image substitution key and file bytes require guest comparison and render validation before reuse.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: awx
resources:
  - github.com/ansible/awx-operator/config/default?ref=2.19.1
images:
  - name: controller
    newName: quay.io/ansible/awx-operator
    digest: sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901
  - name: gcr.io/kubebuilder/kube-rbac-proxy
    newName: quay.io/brancz/kube-rbac-proxy
    digest: sha256:2c7b120590cbe9f634f5099f2cbb91d0b668569023a81505ca124a5c437e7663
```

Both image index digests verified historically; linux/amd64 children verified. Original proxy gcr.io/kubebuilder/kube-rbac-proxy:v0.15.0 returned 404. Do not revert to it. Four CRDs installed: awxs, awxbackups, awxrestores, awxmeshingresses. Namespace must exist for namespace-scoped server dry-run. Runtime success does not establish vendor-certified compatibility.

## 8. AWX application

Recorded fields from AWX-008D/E, reconstructed YAML for /home/deploy/awx-application/awx.yaml:
```yaml
apiVersion: awx.ansible.com/v1beta1
kind: AWX
metadata:
  name: awx
  namespace: awx
spec:
  service_type: ClusterIP
  replicas: 1
  postgres_storage_class: awx-postgresql
  postgres_storage_requirements:
    requests:
      storage: 30Gi
  postgres_data_volume_init: true
  postgres_keep_pvc_after_upgrade: true
```

| Component | Recorded configuration |
|---|---|
| AWX web/task | quay.io/ansible/awx:24.6.1 |
| Execution environment | quay.io/ansible/awx-ee:24.6.1 |
| PostgreSQL | quay.io/sclorg/postgresql-15-c9s:latest; 15.19 observed historically |
| Redis | redis:7 |
| Web / task | awx-web / awx-task deployments, 1 replica each |
| Database | awx-postgres-15 StatefulSet, 1 replica |
| Migration | awx-migration-24.6.1 Job, Completed |
| Service | awx-service, ClusterIP 10.43.152.163:80 observed |
| Database service | Headless, TCP 5432 |
| Admin account | admin; password handled locally only |

Application and EE tags are not immutable digests. PostgreSQL latest and Redis major tags can change. Exact image IDs, pull policies and current package versions need inspection before claiming immutable reproducibility. December 2: operator 2/2, web 3/3, task 4/4, postgres 1/1 ready; Successful=True, Failure=False; internal API 24.6.1; SELECT 1 successful.

## 9. Administrative access

SSH socket active/enabled, ssh.service active but disabled by design (AWX-008H.1). Effective settings historically verified:
```text
pubkeyauthentication yes
gatewayports no
allowtcpforwarding yes
disableforwarding no
permitopen any
```

Workstation forwarding: local port 18080, destination AWX service IP TCP 80, SSH host 172.16.0.17 TCP 22, user deploy. Correct passphrase-protected key selected locally; no key contents or personal filesystem paths reproduced. OpenSSH example (parameterized; verify host key through trusted channel first):
```powershell
ssh.exe -i "<local-authorized-key-path>" -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o ExitOnForwardFailure=yes -L 127.0.0.1:18080:10.43.152.163:80 -N deploy@172.16.0.17
```

MobaXterm uses same forwarding destination; observed listeners :: and 0.0.0.0, not loopback-only. Isolation deferred; remote accessibility untested. Rediscover ClusterIP after rebuild. Browser http://127.0.0.1:18080; API /api/v2/ping/ HTTP 200, version 24.6.1 verified December 2.

## 10. AWX controller configuration

Historical UI records AWX-010B–Q; no fresh authenticated inventory after incident.

| Object / field | Recorded setting |
|---|---|
| Organization | Secure Headway |
| Description | Secure Headway Infrastructure Automation |
| Organization default EE | AWX EE (24.6.1) |
| Inventory | Secure Headway Infrastructure |
| Inventory description | Managed infrastructure for Secure Headway automated provisioning and verification |
| Inventory type | Inventory; zero hosts, empty variables |
| Group | ubuntu_servers; zero hosts/child groups; empty variables |
| Group description | Intended: Ubuntu servers explicitly authorized for Secure Headway infrastructure automation; saved text unverified |
| Project | Secure Headway Infrastructure Automation |
| SCM | Git; https://github.com/jshealysh/secureheadway-infrastructure.git; main |
| SCM credential | None required for public read |
| Project options | Clean and update revision on launch enabled; cache timeout 0 |
| Project base path | /var/lib/awx/projects |
| Project directory | _8__secure_headway_infrastructure_automation (generated, historical) |
| EE | AWX EE (24.6.1), quay.io/ansible/awx-ee:24.6.1 |
| Job template | Secure Headway - AWX Smoke Test |
| Template inventory/project/EE | Dedicated objects above |
| Playbook | ansible/playbooks/awx-smoke-test.yml |
| Job type / limit | Run / localhost |
| Forks / verbosity | 0 (default) / 0 |
| Timeout / slicing | 120 seconds / 1 |
| Show changes / variables | Off / empty |
| Credentials | None displayed in historical template |
| Default/demo objects | Preserved |

Historical job 3 Successful, revision d0aee1a0c59c56459a324e903874e2025fec0ffe, Ansible Core 2.15.12, Python 3.9.19, localhost ok=5 changed=0 unreachable=0 failed=0. Downloaded stdout verified; inline display discrepancy unresolved. No remote hosts authorized. Custom EE and automated GitHub publication pending.

## 11. Proposed verification mapping

These are proposed gates for future automation, not newly executed tests.

| Domain | Required invariant | Observations only |
|---|---|---|
| Hyper-V | Expected VM resources, external switch binding, authorized assignments | Runtime IDs and adapter status for stopped VMs |
| Network | Static IP/prefix, gateway, expected route selection, functional access | Route/interface metrics |
| OS | Required modules, sysctls, swap disabled | Kernel patch level unless explicitly pinned |
| Storage | Verified filesystem identity, mount, dependency, PV/PVC binding | Device enumeration, free capacity pending threshold |
| K3s | Expected approved version, active/enabled, node Ready | Pod IPs, ages, generated IDs |
| AWX | Approved version, ready workloads, CR conditions, SQL/API success | Restart counts, service IP rediscovered |
| Controller | Approved organization/inventory/project/template settings | Generated object IDs and SCM revision at each run |

Do not treat informational drift as automatic remediation. Preserve original failures and stop dependent changes on required gate failure. Exact versions describe this baseline, not a recommendation to deploy obsolete versions without review.

## 12. Outstanding validation and provenance

- Recover exact sanitized cloud-init and netplan, Kustomize overlay and original guest manifests; compare reconstructed YAML against live configuration before rebuild.
- Inspect current VM checkpoint chain, DVD state, OS patch level and effective network settings if required.
- Verify current controller objects, exact group description, image digests and fresh job execution if authorized.
- Backup/restore, disaster recovery, HA, listener isolation and managed-host execution are not established by this baseline.
- No secrets included; public topology follows existing repository convention.

Sources: [Current State Index](../current-state-index.md) (blob a981bd352a2aa6da1a06fdb9bd5504f0f9137c3f; AWX-003–010 and recovery entries); [Architecture](../architecture/AWX-Architecture.md) (blob 16b4dd423c4f5d625fe7550e5acaedf63b9ca930); [Recovery runbook](../operations/2026-11-30-hyper-v-external-switch-migration-and-awx-recovery.md); [Smoke test](../../ansible/playbooks/awx-smoke-test.yml).

No infrastructure changes or live inspection performed in AWX-012C.2. User review and AWX-012D cross-document validation pending.


## AWX documentation separation — approved 2026-12-05

DOC-SEP-001–010 extend DOC-RUNBOOK-001: separate installation, research, history and verification; only approved current complete executable procedures in installation; preserve failed/superseded exact scripts separately; corrected scripts explain correction rationale in comments; distinguish observations from approved inputs; installation independent of reference VM; actual evidence separate; preserve all requirements/findings/evidence/acceptance; distinguish pending and verified; independently sufficient rebuild runbook. Operational recovery has a separate runbook.

The original mixed AWX-Installation-Runbook.md is preserved byte-for-byte in documentation/history/AWX-Implementation-History.md (blob dcf6e1685c42380cbd1ebf1bd8dd46f6b585b1b0). All former section/appendix references, including A–F, refer to that historical document unless explicitly designated otherwise. Migration mapping: original lines 1–4272 (entire file, exact blob authoritative) retained in history; A–F discovery and diagnostics indexed in documentation/research/AWX-Implementation-Research.md; original execution and acceptance evidence remains in history, future ubuntu-awx-02 evidence in verification/AWX-Clean-Rebuild-Verification.md; operational recovery preparation in documentation/operations/AWX-Recovery-Runbook.md. Installation-only draft replaces mixed runbook; complete procedure-by-procedure classification, correction comments, promotion and cross-reference audit remain pending. No historical script is authorized for rebuild by migration. All 28 open rebuild requirements, seven remaining Appendix F findings, two scoped closures, approved lifecycle design and phase deferrals unchanged. No infrastructure changes or research authorized. Next: complete and accept documentation migration before separately authorizing AWX-012C.3.6.4.1 research.
