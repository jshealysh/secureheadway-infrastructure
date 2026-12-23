# Secure Headway — AWX Installation Runbook

**Step:** AWX-012C.3  
**Baseline:** 2026-12-02  
**Status:** Review draft; not an executable or validated rebuild procedure.

## 0. Master rebuild execution index — DOC-RUNBOOK-001

**USER APPROVED STANDARD — 2026-12-03. REBUILD EXECUTION BLOCKED.**

Start here, not in historical appendices. This is the initial navigation index, not an accepted executable rebuild sequence. All rows remain blocked until their complete authoritative revisions, dependency order, independent clean-rebuild tests and user acceptance are established. Existing operational PASS evidence is not clean-rebuild validation. No existing VM deletion or rebuild is authorized.

| Order (provisional) | Stable installation ID | Activity | Target | Authoritative revision | Rebuild status | Review source only |
|---|---|---|---|---|---|---|
| 01 | AWX-001 | Planning and preflight | Hyper-V host | Pending designation | BLOCKED | [Appendix A](#appendix-a--awx-001-infrastructure-planning-and-preflight-awx-012c31) |
| 02 | AWX-002 | Installation media | Windows / WSL | Pending designation | BLOCKED | [Appendix B](#appendix-b--ubuntu-autoinstall-and-nocloud-awx-012c32) |
| 03 | AWX-003 | VM, Ubuntu and network | Hyper-V / guest | Pending designation | BLOCKED | [Appendix C](#appendix-c--hyper-v-provisioning-and-ubuntu-installation-awx-012c33) |
| 04 | AWX-004 | PostgreSQL disk and mount | Hyper-V / guest | Pending designation | BLOCKED | [Appendix D](#appendix-d--postgresql-disk-configuration-awx-012c34) |
| 05 | AWX-005 | Ubuntu prerequisites | Guest | Pending designation | BLOCKED | [Appendix E](#appendix-e--ubuntu-and-k3s-prerequisites) |
| 06 | AWX-006 | Guarded K3s installation, mount dependency, readiness and storage | Guest | Pending designation | BLOCKED | [Section 7](#7-awx-006--k3s-and-storage) |
| 07 | AWX-007 | AWX Operator | Guest | Pending designation | BLOCKED | [Section 8](#8-awx-007--awx-operator) |
| 08 | AWX-008 | AWX application and access | Guest / workstation | Pending designation | BLOCKED | [Section 9](#9-awx-008--awx-application-and-administrative-access) |
| 09 | AWX-009 | Persistence and controlled restart | Guest | Pending designation | BLOCKED | [Section 10](#10-awx-009--persistence-and-controlled-restart) |
| 10 | AWX-010 | Controller configuration | AWX | Pending designation | BLOCKED | [Section 11](#11-awx-010--controller-configuration) |
| 11 | AWX-011 / AWX-012 | Final verification, recovery and acceptance | Relevant targets | Pending designation | BLOCKED | [Section 12](#12-acceptance-and-continuation) |

The final index must expand each composite activity into individually executable dependency-ordered steps. In particular, dedicated filesystem and mount dependency must precede K3s startup, and static PostgreSQL storage must precede AWX application deployment. Do not treat the provisional order as a command sequence.

### 0.1 Procedure status and revision rules

Stable step ID plus R01, R02, etc.; one designated current revision per step, with no executable current revision until one is prepared and accepted. CURRENT — PENDING VALIDATION is not rebuild-ready; CURRENT — VERIFIED requires independent applicable verification and explicit acceptance, including clean-rebuild validation for rebuild use. SUPERSEDED — DO NOT EXECUTE and FAILED — DO NOT EXECUTE are excluded. DIAGNOSTIC ONLY requires separate authorization and is excluded. BLOCKED prevents dependent execution. Historical revisions and outputs are immutable evidence; status annotations may be added without altering original code or results.

Final structure: Part A authoritative rebuild procedures; Part B troubleshooting/recovery; Part C historical evidence. Existing sections and appendices below are legacy review sources, not Part A executable procedures. Migration and direct links to complete authoritative scripts remain mandatory before final acceptance.

Every authoritative procedure includes stable ID, revision, status, target/account, classification, prerequisites, complete script or manual instructions, expected output, independent PASS/FAIL gates, failure handling, acceptance criteria, next step and historical evidence links. No manual merging of script fragments.

### 0.2 Active correction register — not a rebuild sequence

| Step / revision | Status | Reference |
|---|---|---|
| AWX-012C.3.6.3 R01 | SUPERSEDED — DO NOT EXECUTE | F.4 original V08 failure; replacement F.4.15 |
| AWX-012C.3.6.3 R02 | CURRENT — VERIFIED, EXISTING VM ONLY | F.4.15 exact script; F.4.16 PASS; F.4.17 acceptance; rebuild BLOCKED |
| AWX-012C.3.6.3.1 R01 | SUPERSEDED — DO NOT EXECUTE | Replaced by [R02](#f411-awx-012c3631-r02--complete-replacement-diagnostic-preparation-c3633) |
| AWX-012C.3.6.3.1 R02 | CURRENT — VERIFIED, DIAGNOSTIC ONLY | F.4.11; F.4.13 actual PASS; F.4.14 acceptance |
| AWX-012C.3.6.3.2 R01 | DIAGNOSTIC ONLY — observed PASS | F.4.8–F.4.10 |
| AWX-012C.3.6.3.3 | COMPLETED PREPARATION — NOT EXECUTABLE | F.4.11–F.4.14 |

F-F08/F-F09 CLOSED within verification-design scope by F.4.17; operational R02 accepted on existing VM only. Preserve original failures. Mark R01 superseded only when replacement is designated and accepted; until then failed revisions are prohibited. Correct and independently validate complete replacement diagnostic and original operational verification (all 17 assertions), update index and registers, verify published documents, obtain user acceptance before final finding closure or C.3.6.4. Trusted provenance remains separate.

### 0.3 Mandatory correction lifecycle

Record failure; block affected procedure and dependents; diagnose root cause; prepare complete replacement revision; validate Bash and embedded languages as applicable; execute only with authorization; independently verify; obtain explicit acceptance; mark previous revision superseded with replacement link; update index and evidence/registers; verify publication and semantic consistency. Final acceptance requires no ambiguous, incomplete, unverified or missing required procedure.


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

## Appendix A — AWX-001 infrastructure planning and preflight (AWX-012C.3.1)

### A.1 Scope and prerequisites

Persistent AWX management VM, separate from both development/test Kubernetes clusters. No OPNsense involvement. This is documentation only; no rebuild or execution is authorized. Architecture and configuration baseline were accepted by the user. Preserve the existing AWX and reference cluster.

| Requirement | Approved value |
|---|---|
| VM | ubuntu-awx-01 |
| Hypervisor | Hyper-V |
| Generation | 2 |
| CPU / memory | 4 vCPU / 12 GiB static |
| OS disk | 80 GiB |
| PostgreSQL disk | 40 GiB, attached after OS installation |
| Switch | Public Virtual Switch, External |
| Guest address | 172.16.0.17/24 |
| Gateway | 172.16.0.1 |
| Static MAC | 00-15-5D-28-40-14 |
| Platform | Ubuntu Server 24.04.5 LTS, single-node K3s, AWX Operator |
| Database | Dedicated AWX PostgreSQL |

### A.2 Historical evidence

Source: [Current State Index](../current-state-index.md), blob a981bd352a2aa6da1a06fdb9bd5504f0f9137c3f, entries AWX planning decision, AWX-002 CPU and memory approval and AWX-002B, dated 2026-11-22.

| Step | Recorded observation | Historical result |
|---|---|---|
| AWX-001 | 11 VMs, 14 NICs inventoried | PASS |
| AWX-002A | VM name available; no static MAC collision | PASS |
| AWX-002B | Free RAM 87.61 GiB; external switch confirmed | PASS |
| AWX-002B | C: free 1650.26 GiB; E: free 3547.31 GiB | PASS for resource availability |
| AWX-002B | Default VM and VHDX paths observed | Inventory only |

These are recorded summaries, not verbatim console output. Exact original scripts and full stdout have not been recovered. Historical resource availability does not establish present capacity or concurrent-cluster sizing.

### A.3 Reconstructed read-only preflight

Target: Hyper-V host 172.16.0.11, elevated PowerShell. Intended for a future approved fresh installation. This script is newly authored, not historically executed or runtime tested. Existing AWX intentionally fails the fresh-install identity gate. No configuration changes are made.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001 preflight | Hyper-V host 172.16.0.11 ==='
    try {
        # Confirm the intended host and capture inventory.
        if (-not (Get-NetIPAddress -AddressFamily IPv4 -IPAddress '172.16.0.11' -ErrorAction SilentlyContinue)) {
            throw 'Expected host address not found'
        }
        $vms = @(Get-VM)
        $nics = @(Get-VMNetworkAdapter -All)
        $vms | Select-Object Name, State, Generation | Format-Table -AutoSize
        $nics | Select-Object VMName, SwitchName, MacAddress | Format-Table -AutoSize
        Write-Host "VM count: $($vms.Count); NIC count: $($nics.Count)"

        # Validate switch and fresh-install identity.
        $switch = Get-VMSwitch -Name 'Public Virtual Switch'
        $switch | Select-Object Name, SwitchType, AllowManagementOS, NetAdapterInterfaceDescription
        if ($switch.SwitchType -ne 'External' -or -not $switch.AllowManagementOS) {
            throw 'External switch configuration mismatch'
        }
        if ($vms | Where-Object Name -eq 'ubuntu-awx-01') {
            throw 'AWX VM already exists; fresh-install gate failed'
        }
        if ($nics | Where-Object MacAddress -eq '00155D284014') {
            throw 'Static MAC already assigned'
        }

        # Report resources; minimums are not a full sizing assessment.
        $os = Get-CimInstance Win32_OperatingSystem
        $freeRam = $os.FreePhysicalMemory * 1KB
        $disk = Get-PSDrive -Name E
        Write-Host ("Free RAM GiB: {0:N2}" -f ($freeRam / 1GB))
        Write-Host ("Free E: GiB: {0:N2}" -f ($disk.Free / 1GB))
        Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath, MacAddressMinimum, MacAddressMaximum
        if ($freeRam -lt 12GB) { throw 'Insufficient minimum RAM' }
        if ($disk.Free -lt 120GB) { throw 'Insufficient minimum disk space' }
        if (Test-Path 'E:\VM Disks\Ubuntu-AWX-01') {
            throw 'Existing AWX disk directory; inspect before proceeding'
        }
        $status = 'PASS'
    }
    finally {
        Write-Host "=== END AWX-001 preflight | Hyper-V host 172.16.0.11 | $status ==="
    }
}
```

### A.4 Independent acceptance gates

- Confirm expected host and external switch, available VM name and MAC, and no existing disk path.
- Confirm static IP allocation independently using DHCP/reservation records and network administrator review. Lack of ping response is not proof of availability.
- Confirm MAC does not overlap the dynamic pool or other physical/virtual systems.
- Confirm adequate concurrent-cluster capacity and storage headroom beyond minimum allocations.
- Record actual timestamp, target, script revision, complete sanitized output and result. A script PASS alone does not satisfy the manual gates.
- Stop on any failure; preserve evidence. No automatic teardown or remediation.

### A.5 Documentation status

Historical planning/preflight PASS as recorded above. Reconstructed script not executed. User review and cross-document validation pending. No infrastructure changes. Next section: AWX-012C.3.2, Ubuntu autoinstall and NoCloud.

References: [Architecture](../architecture/AWX-Architecture.md), [Configuration baseline](../configuration/AWX-Configuration-Baseline.md), [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md).

### A.6 Publication issue register

DOC-PUB-001 — 2026-12-02 — Original AWX-012C.3 full-document GitHub creation blocked by OpenAI tool safety check; exact triggering text unknown. Subsequent fetch returned HTTP 404. No infrastructure impact. The earlier local procedural draft is not accepted as a complete rebuild runbook. This independently scoped planning section is new documentation, not a replay of the blocked request.


## Appendix B — Ubuntu autoinstall and NoCloud (AWX-012C.3.2)

### B.1 Scope and media inventory

Target: Windows Hyper-V host and Ubuntu WSL2. Documentation only. Appendix A accepted by user on 2026-12-02. Preserve all existing media and the running AWX environment.

Media root: `E:\SecureHeadway Tools and ISO Images\Linux\Kubernetes`.

| Asset | Relative path |
|---|---|
| Installer | secureheadway-ubuntu-24.04.5-autoinstall.iso |
| AWX seed | Seed/seed-ubuntu-awx-01.iso |
| AWX source | Seed/Source/ubuntu-awx-01 |
| Source files | meta-data, user-data |
| Historical template | Seed/Source/ubuntu-pki-01 |
| Preserved initial seed | Seed/seed-ubuntu-awx-01.iso.bak |

### B.2 Historical configuration and source limitations

The index records the following observed metadata:

```yaml
instance-id: secureheadway-ubuntu-awx-01
local-hostname: ubuntu-awx-01
```

The filtered user-data review confirmed hostname ubuntu-awx-01, SSH server enabled, MAC 00:15:5d:28:40:14, address 172.16.0.17/24 and smallest-disk selection. The approved gateway is 172.16.0.1; subsequent guest verification observed DNS 1.1.1.1 and 8.8.8.8. These guest observations are not proof of exact original YAML syntax. The template used deploy identity, an authorized public key, packages, security updates and reboot. Full original sanitized user-data, exact copy/replacement script, installer checksum and schema-validation output are unavailable in the reviewed index. Do not publish password hashes or private keys.

**Mandatory disk gate:** only the 80 GiB OS disk may be attached during installation because the template selects the smallest disk. Attach the 40 GiB database disk only after OS installation and verification.

### B.3 Historical evidence and corrections

Source: [Current State Index](../current-state-index.md), AWX-002C through AWX-002K and AWX-003D, dated 2026-11-22.

| Step | Recorded evidence | Result |
|---|---|---|
| 002C | Four existing seed ISOs and corresponding source pairs; no AWX seed | PASS inventory |
| 002D/E | Smallest-disk hazard; installer exists; ISO tools not in Windows PATH | Review completed; hazard identified |
| 002F | Ubuntu WSL2 present; no build scripts in inspected media tree | Discovery |
| 002G | AWX source created from PKI template; filtered fields checked | PASS limited scope |
| 002H | Nested-shell output inconclusive | Not accepted |
| 002H.1/H.2 | WSL_COMMAND_SUCCESS, exit 0; four ISO tools found | PASS |
| 002I | 360448 bytes; cidata; /META_DAT.;1 and /USER_DAT.;1 | PARTIAL PASS |
| 002J | No Joliet or Rock Ridge; both filename listings incorrect | Diagnostic PASS; media rejected |
| 002K | Original AWX ISO preserved as .bak; corrected 374784 bytes; cidata; exact root filenames; Joliet UCS level 3; Rock Ridge version 1 | PASS structure |
| 003D | Ubuntu 24.04.5 LTS, correct hostname, network and OS disk | PASS guest verification |

Historical sizes are observations, not required constants. The index records the correction command options as `genisoimage -R -J -V cidata`; complete original invocation is not available. Rock Ridge listing is the relevant exact-name check. Structural acceptance is not equivalent to source schema validation.

### B.4 Reconstructed read-only media verification

Target: existing Ubuntu WSL2 shell. This newly authored script has not been executed or runtime validated. It reads the existing media without displaying user-data or changing files.

```bash
(
set -eu
status=FAIL
trap 'printf "=== END AWX-002 media verification | Ubuntu WSL2 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-002 media verification | Ubuntu WSL2 ===\n'

# Verify required paths and tooling.
root='/mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes'
seed="$root/Seed/seed-ubuntu-awx-01.iso"
source="$root/Seed/Source/ubuntu-awx-01"
for file in "$root/secureheadway-ubuntu-24.04.5-autoinstall.iso" "$seed" "$source/meta-data" "$source/user-data"; do
    test -s "$file"
    printf 'Present: %s\n' "$file"
done
for tool in genisoimage xorriso mkisofs cloud-localds isoinfo; do
    command -v "$tool"
done

# Inspect ISO metadata and exact Rock Ridge filenames.
info=$(isoinfo -d -i "$seed")
printf '%s\n' "$info"
printf '%s\n' "$info" | grep -Eq '^Volume id: cidata[[:space:]]*$'
printf '%s\n' "$info" | grep -q 'Rock Ridge version'
printf '%s\n' "$info" | grep -q 'Joliet with UCS level'
names=$(isoinfo -R -f -i "$seed")
printf '%s\n' "$names"
printf '%s\n' "$names" | grep -Fxq '/meta-data'
printf '%s\n' "$names" | grep -Fxq '/user-data'

# Record media size and checksums for future provenance comparison.
stat -c '%n %s bytes' "$seed"
sha256sum "$root/secureheadway-ubuntu-24.04.5-autoinstall.iso" "$seed"
status=PASS
)
```

Checksums are newly collected observations, not verification against a trusted reference unless compared separately. This script does not establish equality of embedded and source contents, schema validity or successful installation. Its PASS is limited to the listed checks.

### B.5 Rebuild procedure and independent gates

1. Recover and review the exact sanitized original template locally; retain private identity material outside GitHub.
2. Confirm the installer provenance and checksum against a trusted baseline.
3. Validate the reviewed source against the applicable Ubuntu autoinstall schema and approved configuration.
4. Prepare a unique AWX seed from reviewed source using the recorded Rock Ridge/Joliet options and cidata label. Preserve original media; do not overwrite existing reference assets.
5. Independently verify ISO structure and compare embedded files against approved source locally without exposing sensitive content.
6. Verify only the OS disk is attached, then obtain explicit first-boot approval.
7. Record actual commands, sanitized output, exit status and PASS/FAIL; stop on failure.

Exact source recovery and a reviewed generation procedure remain outstanding. No claim of executable rebuild completeness is made.

### B.6 Status and continuation

Historical corrected media structure PASS. Subsequent guest installation PASS recorded in AWX-003D. New read-only verification script untested; original full source and exact execution output missing. No infrastructure changes. User review pending. Next: AWX-012C.3.3 — Hyper-V provisioning and Ubuntu installation.


### B.7 Detailed seed ISO creation explanation

The AWX seed ISO was created separately from the Ubuntu installation ISO using genisoimage in Ubuntu WSL2 on the Windows Hyper-V host. The existing PKI cloud-init source served as the template for the AWX-specific source.

#### B.7.1 Directory structure

```text
Kubernetes/
├── secureheadway-ubuntu-24.04.5-autoinstall.iso
└── Seed/
    ├── seed-ubuntu-awx-01.iso
    ├── seed-ubuntu-awx-01.iso.bak
    └── Source/
        ├── ubuntu-pki-01/
        └── ubuntu-awx-01/
            ├── meta-data
            └── user-data
```

This is a selected historical directory view, not an exhaustive current inventory.

#### B.7.2 Source file responsibilities

The meta-data file supplies the NoCloud instance identity and hostname (exact recorded values in B.2). The user-data file supplies the unattended Ubuntu installation settings.

| Setting | Recorded value or provenance |
|---|---|
| Hostname | ubuntu-awx-01 |
| Username | deploy (template and subsequent guest login) |
| Static IPv4 | 172.16.0.17/24 |
| Gateway | 172.16.0.1 (approved and subsequently observed) |
| DNS | 1.1.1.1, 8.8.8.8 (subsequent guest observation) |
| MAC | 00:15:5d:28:40:14 |
| SSH server | Enabled |
| Authorized public key | Copied from existing PKI template |
| Storage selection | Smallest disk |
| Packages and security updates | Defined in template; exact list/settings not recovered |

The complete original user-data is not available in the reviewed index. The table is not a substitute for the original YAML.

#### B.7.3 Media generation workflow

```mermaid
flowchart TD
    M["meta-data: instance identity"] --> G["Ubuntu WSL2: genisoimage"]
    U["user-data: autoinstall settings"] --> G
    G --> S["seed-ubuntu-awx-01.iso: cidata"]
    S --> D["Hyper-V secondary DVD"]
    I["Ubuntu installer ISO"] --> P["Hyper-V primary DVD"]
    D --> A["Ubuntu autoinstall"]
    P --> A
    A --> O["80 GiB OS disk"]
```

Historical successful command options (not a complete invocation):

```bash
genisoimage -R -J -V cidata
```

| Option | Purpose |
|---|---|
| -R | Rock Ridge extensions, preserving Linux filenames |
| -J | Joliet filename extensions |
| -V cidata | NoCloud volume label |
| -o | Output ISO path in a complete invocation; exact historical argument not recovered |

#### B.7.4 Initial failure and successful correction

| Check | Initial ISO | Corrected ISO |
|---|---|---|
| Size (bytes) | 360448 | 374784 |
| Volume label | cidata | cidata |
| Metadata filename | /META_DAT.;1 | /meta-data |
| User-data filename | /USER_DAT.;1 | /user-data |
| Rock Ridge | Absent | Version 1 |
| Joliet | Absent | UCS level 3 |
| Media acceptance | FAIL | PASS |

The initial generation was recorded as PARTIAL PASS in AWX-002I; AWX-002J rejected the media after diagnosing the missing extensions. The original AWX seed was preserved as seed-ubuntu-awx-01.iso.bak. AWX-002K verified the corrected media. See B.3 for the historical evidence and B.4 for reconstructed verification.

#### B.7.5 Hyper-V installation media attachment

| Device | Historical attachment |
|---|---|
| SCSI 0:0 | 80 GiB OS VHDX |
| SCSI 0:1 | Ubuntu installation ISO, first boot device |
| SCSI 0:2 | AWX NoCloud seed ISO |

The installer boots from the primary DVD and uses the seed for unattended configuration. AWX-003B.1 verified the DVD device and boot order; AWX-003D subsequently verified the installed guest. The 40 GiB PostgreSQL disk was not attached during installation.

#### B.7.6 Remaining source recovery before acceptance

Recover the original meta-data and sanitized user-data from the local Seed/Source/ubuntu-awx-01 directory, and recover or independently review the complete ISO generation procedure. Do not expose password hashes or private keys. Record source validation and media verification separately. The exact historical command arguments, trusted installer checksum and complete original source remain outstanding. The user requested this expanded explanation on 2026-12-02; Appendix B acceptance remains pending.


### B.8 Original NoCloud source recovery — 2026-12-02

User supplied both original source file contents. Metadata matches B.2 exactly. The following is a sanitized transcription of user-data, preserving configuration structure and values except for the password hash and authorized public key, which are replaced with placeholders. It is a documentation template, not ready-to-use installation media. Supply approved identity values privately before any authorized rebuild.

#### B.8.1 meta-data

```yaml
instance-id: secureheadway-ubuntu-awx-01
local-hostname: ubuntu-awx-01
```

#### B.8.2 user-data (sanitized)

```yaml
#cloud-config
autoinstall:
  version: 1

  identity:
    hostname: ubuntu-awx-01
    username: deploy
    password: "REDACTED_PASSWORD_HASH"

  ssh:
    install-server: true
    allow-pw: false
    authorized-keys:
      - "REPLACE_WITH_APPROVED_ED25519_PUBLIC_KEY"

  network:
    version: 2
    ethernets:
      awx-nic:
        match:
          macaddress: "00:15:5d:28:40:14"
        set-name: eth0
        dhcp4: false
        dhcp6: false
        addresses:
          - 172.16.0.17/24
        routes:
          - to: default
            via: 172.16.0.1
        nameservers:
          addresses:
            - 1.1.1.1
            - 8.8.8.8
  storage:
    layout:
      name: direct
      match:
        size: smallest

  packages:
    - openssh-server
    - curl
    - ca-certificates
    - python3

  updates: security

  shutdown: reboot
```

#### B.8.3 Source review and security

Source content confirms the documented hostname, network, MAC, SSH configuration and smallest-disk selection. Newly confirmed details include direct storage layout, interface rename to eth0, both DHCP protocols disabled, SSH password authentication disabled, exact four-package list, security updates and reboot. Only the 80 GiB OS disk may be attached during autoinstall.

The original source contained a password hash; it is not reproduced in GitHub. Recommend rotating the associated password wherever reused. Public key material is also parameterized for portability. No password or SSH configuration changes were executed.

#### B.8.4 Updated gap status

This recovery supersedes earlier statements that the original source contents were unavailable. Both source contents have now been supplied by the user and reviewed; sanitized transcription is documented above. No independent file-byte comparison, embedded ISO comparison or formal schema validation has been performed. Exact historical ISO generation invocation, trusted installer checksum and runtime verification remain outstanding. Appendix B acceptance remains pending.


### B.9 Seed ISO generation and independent comparison (AWX-012C.3.2.1)

Target: Ubuntu WSL2 on Windows Hyper-V host. User confirmed development-only scope; password rotation is not a milestone gate. Public documentation remains sanitized.

The following is a newly reconstructed procedure, not the recovered exact historical invocation. It creates a separate validation artifact, never replaces the existing ISO, and does not boot or modify any VM. Keep the validation artifact local because it contains the same configuration as the original seed.

#### B.9.1 Generation

Prerequisites: existing Ubuntu WSL2 distribution, genisoimage and isoinfo, readable original source pair, writable local seed directory. Run in Ubuntu WSL2, not PowerShell.

```bash
(
set -eu
umask 077
status=FAIL
trap 'printf "=== END AWX-012C.3.2.1 generation | Ubuntu WSL2 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.2.1 generation | Ubuntu WSL2 ===\n'

root='/mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed'
source="$root/Source/ubuntu-awx-01"
original="$root/seed-ubuntu-awx-01.iso"

# Require the existing source and original media.
command -v genisoimage
command -v isoinfo
test -s "$source/meta-data"
test -s "$source/user-data"
test -s "$original"

# Record original checksum without displaying source contents.
before=$(sha256sum "$original")

# Create a unique directory; never overwrite existing media.
work=$(mktemp -d "$root/awx-seed-validation.XXXXXXXX")
output="$work/seed-ubuntu-awx-01.iso"
printf 'Validation directory: %s\n' "$work"

# Include exactly the two NoCloud files at the ISO root.
genisoimage -R -J -V cidata -o "$output" \
    "$source/meta-data" "$source/user-data"

test -s "$output"
test "$(sha256sum "$original")" = "$before"
stat -c '%n %s bytes' "$output"
printf 'Original ISO unchanged\n'
status=PASS
)
```

Generation PASS requires successful command execution, a nonempty validation ISO and unchanged original ISO checksum. Structural and content acceptance are separate.

#### B.9.2 Independent verification

Run the following in Ubuntu WSL2. Replace the validation directory placeholder with the exact path printed by B.9.1. This compares the original and newly generated ISO against the current local source files without printing their contents. It does not require mounting either ISO.

```bash
(
set -eu
status=FAIL
trap 'printf "=== END AWX-012C.3.2.1 verification | Ubuntu WSL2 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.2.1 verification | Ubuntu WSL2 ===\n'

root='/mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed'
source="$root/Source/ubuntu-awx-01"
validation_dir='REPLACE_WITH_VALIDATION_DIRECTORY'
command -v isoinfo
test -d "$validation_dir"
test -s "$source/meta-data"
test -s "$source/user-data"

for iso in "$root/seed-ubuntu-awx-01.iso" "$validation_dir/seed-ubuntu-awx-01.iso"; do
    test -s "$iso"
    printf 'Checking: %s\n' "$iso"
    info=$(isoinfo -d -i "$iso")
    printf '%s\n' "$info" | grep -Eq '^Volume id: cidata[[:space:]]*$'
    printf '%s\n' "$info" | grep -q 'Rock Ridge version'
    printf '%s\n' "$info" | grep -q 'Joliet with UCS level'
    names=$(isoinfo -R -f -i "$iso" | LC_ALL=C sort)
    test "$names" = "$(printf '/meta-data\n/user-data')"
    printf 'Volume and root filenames: PASS\n'

    # Compare extracted bytes via hashes; never display file contents.
    for name in meta-data user-data; do
        expected=$(sha256sum < "$source/$name")
        actual=$(set -o pipefail; isoinfo -R -i "$iso" -x "/$name" | sha256sum)
        test "$actual" = "$expected"
        printf '%s source comparison: PASS\n' "$name"
    done
done
status=PASS
)
```

#### B.9.3 Acceptance and limitations

Both scripts must report PASS with actual user execution evidence. ISO binary equality is not required because creation metadata can differ. Source comparison establishes equality with current local files, not historical provenance or formal autoinstall schema validity. Installer provenance/checksum baseline and schema validation remain separate gaps. Preserve the validation ISO locally pending review; do not commit it. No VM boot, disk attachment, password change or media replacement is authorized by this step.

Scripts newly authored and not yet runtime tested. Actual output pending. Stop on failure and investigate before proceeding.


### B.10 Generation execution evidence — AWX-012C.3.2.1

2026-12-02 — User-executed B.9.1 on Ubuntu WSL2, Hyper-V host. Actual supplied output:

```text
=== BEGIN AWX-012C.3.2.1 generation | Ubuntu WSL2 ===
/usr/bin/genisoimage
/usr/bin/isoinfo
Validation directory: /mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed/awx-seed-validation.VI3O2eRG
I: -input-charset not specified, using utf-8 (detected in locale settings)
Total translation table size: 0
Total rockridge attributes bytes: 331
Total directory bytes: 0
Path table size(bytes): 10
Max brk space used 0
183 extents written (0 MB)
/mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed/awx-seed-validation.VI3O2eRG/seed-ubuntu-awx-01.iso 374784 bytes
Original ISO unchanged
=== END AWX-012C.3.2.1 generation | Ubuntu WSL2 | PASS ===
```

Generation PASS. New ISO size matches historical AWX-002K observation; this does not establish binary or embedded-content equality. Original checksum comparison passed according to script output; actual checksum values and process exit code were not separately supplied. No VM changes reported. Next: execute B.9.2 with validation_dir set to '/mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed/awx-seed-validation.VI3O2eRG'. Independent verification and acceptance remain pending.


### B.11 Independent verification failure and diagnostic — 2026-12-02

Actual user output from B.9.2:

```text
=== BEGIN AWX-012C.3.2.1 verification | Ubuntu WSL2 ===
/usr/bin/isoinfo
Checking: /mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed/seed-ubuntu-awx-01.iso
=== END AWX-012C.3.2.1 verification | Ubuntu WSL2 | FAIL ===
```

Verification FAIL; generation PASS remains valid. Exact failing assertion unknown. Fail-fast script omitted individual diagnostic output before the filename gate. No evidence yet of damaged media. Do not regenerate or replace either ISO.

#### B.11.1 Read-only diagnostic (AWX-012C.3.2.1A)

Target: Ubuntu WSL2 on Hyper-V host. Newly authored diagnostic, not yet executed. Print metadata and filenames, and test each original assertion independently without displaying embedded source contents.

```bash
(
set -u
failed=0
printf '=== BEGIN AWX-012C.3.2.1A diagnostic | Ubuntu WSL2 ===\n'
root='/mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed'

check() {
    label=$1
    shift
    if "$@"; then
        printf '%s: PASS\n' "$label"
    else
        printf '%s: FAIL\n' "$label"
        failed=$((failed + 1))
    fi
}

for iso in "$root/seed-ubuntu-awx-01.iso" "$root/awx-seed-validation.VI3O2eRG/seed-ubuntu-awx-01.iso"; do
    printf '\nChecking: %s\n' "$iso"
    if ! info=$(isoinfo -d -i "$iso"); then
        printf 'Metadata read: FAIL\n'
        failed=$((failed + 1))
        continue
    fi
    printf '%s\n' "$info"
    check 'Volume label assertion' grep -Eq '^Volume id: cidata[[:space:]]*$' <<< "$info"
    check 'Rock Ridge assertion' grep -q 'Rock Ridge version' <<< "$info"
    check 'Joliet assertion' grep -q 'Joliet with UCS level' <<< "$info"
    if names=$(isoinfo -R -f -i "$iso" | LC_ALL=C sort); then
        printf 'Root filenames:\n%s\n' "$names"
        check 'Exact filename assertion' test "$names" = "$(printf '/meta-data\n/user-data')"
    else
        printf 'Filename read: FAIL\n'
        failed=$((failed + 1))
    fi
done
printf '\nFailed assertions: %s\n' "$failed"
if [ "$failed" -eq 0 ]; then
    printf '=== END AWX-012C.3.2.1A diagnostic | Ubuntu WSL2 | PASS ===\n'
else
    printf '=== END AWX-012C.3.2.1A diagnostic | Ubuntu WSL2 | FAIL ===\n'
    exit 1
fi
)
```

Diagnostic output pending. A diagnostic PASS does not establish embedded source equality. No infrastructure or media changes authorized.

### B.12 Diagnostic outcome and corrected verification — 2026-12-02

User-executed B.11.1 returned FAIL with two failed assertions. Both ISO reports showed ISO 9660, System id LINUX, Volume id cidata, volume set size/sequence 1, logical block size 2048, volume size 183, `Joliet with UCS level 3 found`, `Rock Ridge signatures version 1 found`, and exact `/meta-data` and `/user-data` filenames. For each ISO the volume label, Joliet and exact filename assertions passed; Rock Ridge assertion failed. Final output: `Failed assertions: 2` and `=== END AWX-012C.3.2.1A diagnostic | Ubuntu WSL2 | FAIL ===`. This is selected actual evidence, not a full stdout transcript.

Root cause: B.9.2 and B.11.1 searched for `Rock Ridge version`, but actual output includes `signatures`. B.4 contains the same defect. Historical failures preserved; structural evidence supports both media, embedded comparison still pending. No media repair needed. B.12.1 supersedes the defective Rock Ridge checks in B.4, B.9.2 and B.11.1 for these ISO files. Corrected script uses an anchored positive assertion, individual check output and pipefail. No infrastructure changes authorized.

#### B.12.1 Corrected independent verification (AWX-012C.3.2.1B)

Target: Ubuntu WSL2 on Hyper-V host. Read-only. Newly corrected script pending runtime execution.

```bash
(
set -eu
set -o pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.2.1B verification | Ubuntu WSL2 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.2.1B verification | Ubuntu WSL2 ===\n'
root='/mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed'
source="$root/Source/ubuntu-awx-01"
validation_dir="$root/awx-seed-validation.VI3O2eRG"

command -v isoinfo
test -s "$source/meta-data"
test -s "$source/user-data"

check() {
    label=$1
    shift
    if "$@"; then
        printf '%s: PASS\n' "$label"
    else
        printf '%s: FAIL\n' "$label"
        return 1
    fi
}

for iso in "$root/seed-ubuntu-awx-01.iso" "$validation_dir/seed-ubuntu-awx-01.iso"; do
    printf '\nChecking: %s\n' "$iso"
    test -s "$iso"
    info=$(LC_ALL=C isoinfo -d -i "$iso")
    check 'Volume label' grep -Eq '^Volume id: cidata[[:space:]]*$' <<< "$info"
    check 'Rock Ridge' grep -Eq '^Rock Ridge (signatures )?version [0-9]+ found[[:space:]]*$' <<< "$info"
    check 'Joliet' grep -Eq '^Joliet with UCS level [0-9]+ found[[:space:]]*$' <<< "$info"
    names=$(isoinfo -R -f -i "$iso" | LC_ALL=C sort)
    check 'Exact root filenames' test "$names" = "$(printf '/meta-data\n/user-data')"

    # Compare extracted bytes without displaying source contents.
    for name in meta-data user-data; do
        expected=$(sha256sum < "$source/$name")
        actual=$(isoinfo -R -i "$iso" -x "/$name" | sha256sum)
        check "$name source comparison" test "$actual" = "$expected"
    done
done
status=PASS
)
```

Acceptance requires both ISO structures and both embedded files per ISO to match current local source bytes. Formal schema validation and trusted installer provenance remain separate gaps.


### B.13 Corrected independent verification execution evidence — 2026-12-02

Target: Ubuntu WSL2 on Hyper-V host. User-executed B.12.1, actual supplied output:

```text
=== BEGIN AWX-012C.3.2.1B verification | Ubuntu WSL2 ===
/usr/bin/isoinfo

Checking: /mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed/seed-ubuntu-awx-01.iso
Volume label: PASS
Rock Ridge: PASS
Joliet: PASS
Exact root filenames: PASS
meta-data source comparison: PASS
user-data source comparison: PASS

Checking: /mnt/e/SecureHeadway Tools and ISO Images/Linux/Kubernetes/Seed/awx-seed-validation.VI3O2eRG/seed-ubuntu-awx-01.iso
Volume label: PASS
Rock Ridge: PASS
Joliet: PASS
Exact root filenames: PASS
meta-data source comparison: PASS
user-data source comparison: PASS
=== END AWX-012C.3.2.1B verification | Ubuntu WSL2 | PASS ===
```

**PASS — 12/12 explicit verification checks.** Both ISO structures accepted; SHA-256 comparisons of both embedded files against current local source passed. Generation procedure B.9.1 and corrected verification B.12.1 are runtime validated by user-supplied output. Original failures B.11/B.12 remain historical evidence. No ISO replacement or VM changes reported.

Limitations: process exit code and hash values not separately supplied; binary equality of whole ISO images not tested or required. Newly generated ISO has not been boot-tested. Formal autoinstall schema validation and trusted installer provenance remain outstanding, as does recovery of the exact historical generation invocation. The reconstructed generation procedure is now demonstrated for current local source. Earlier defective Rock Ridge checks must be reconciled at consolidation. User acceptance of Appendix B remains pending; next planned section AWX-012C.3.3 after acceptance and explicit disposition of remaining gaps.

### B.14 User acceptance — 2026-12-02

AWX-012C.3.2 accepted by user: “I accept looks good”. PASS within documentation and media verification scope. Original source recovered, sanitized configuration documented, reconstructed generation runtime validated, corrected independent verification 12/12 PASS, and evidence published. Formal autoinstall schema validation, trusted installer provenance and new seed boot testing deferred to automated clean-rebuild validation. Exact historical generation invocation remains unavailable; tested replacement documented. Reconcile superseded scripts at AWX-012C.3.11. No infrastructure changes. Next: AWX-012C.3.3 — Hyper-V provisioning and Ubuntu installation.


## Appendix C — Hyper-V provisioning and Ubuntu installation (AWX-012C.3.3)

### C.1 Scope and historical baseline

Appendix B accepted 2026-12-02. Source: [Current State Index](../current-state-index.md), AWX-003A through AWX-003D, AWX-004B/C. Target Hyper-V host 172.16.0.11. Persistent management VM ubuntu-awx-01, Gen2, 4 vCPU, 12 GiB static RAM, Public Virtual Switch, MAC 00155D284014, 80 GiB OS VHDX, Secure Boot off. Ubuntu 24.04.5 LTS, deploy, eth0 172.16.0.17/24, gateway 172.16.0.1, DNS 1.1.1.1 and 8.8.8.8. No OPNsense. Only OS disk during installation; PostgreSQL disk added later.

### C.2 Historical evidence

| Step | Actual recorded evidence | Result |
|---|---|---|
| AWX-003A | VM Off, Gen2, 4 CPU, 12884901888 bytes static RAM, expected MAC/switch, single OS VHDX and two DVDs | PASS |
| AWX-003B | Hardware/media checks passed; incorrect BootType DVD expectation | FAIL final assertion |
| AWX-003B.1 | BootType Drive, DvdDrive SCSI 0:1 installer; seed at 0:2; VM Off | PASS |
| AWX-003C | User reported successful installation and remote login from 172.16.0.14 | User-reported success |
| AWX-003D | Ubuntu 24.04.5 LTS, kernel 6.8.0-151-generic, Hyper-V Gen2 UEFI, eth0 UP, expected IP/routes/DNS, SSH active, deploy | PASS |
| AWX-003D storage | sda 80G, sda1 1G VFAT /boot/efi, sda2 78.9G ext4 /; root 78G, 6.8G used, 67G available, 10%; sr0 installer and sr1 366K seed | PASS |

These are historical index summaries, not complete original stdout. Exact original scripts unavailable. Subsequent AWX-004B/C identified an automatic checkpoint and disabled future automatic checkpoints while preserving the existing chain. Do not delete AVHDX files manually.

### C.3 Reconstructed provisioning procedure — future clean rebuild only

Do not execute against the existing AWX environment. Require explicit rebuild authorization, successful Appendix A preflight, approved media from Appendix B, independently confirmed address/MAC availability and an empty destination. No automatic deletion, rollback or start. The proposed dynamic OS VHDX and disabling automatic checkpoints before first boot are reconstruction choices; the latter incorporates the later AWX-004C decision. VM configuration files use the host default VM path. Script is not runtime tested.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-003A provisioning | Hyper-V host 172.16.0.11 ==='
    try {
        $name = 'ubuntu-awx-01'
        $switch = 'Public Virtual Switch'
        $mac = '00155D284014'
        $dir = 'E:\VM Disks\Ubuntu-AWX-01'
        $os = Join-Path $dir 'Ubuntu-AWX-01-OS.vhdx'
        $media = 'E:\SecureHeadway Tools and ISO Images\Linux\Kubernetes'
        $installer = Join-Path $media 'secureheadway-ubuntu-24.04.5-autoinstall.iso'
        $seed = Join-Path $media 'Seed\seed-ubuntu-awx-01.iso'

        # Reject unexpected host, existing VM, disk directory or MAC.
        if (-not (Get-NetIPAddress -AddressFamily IPv4 -IPAddress '172.16.0.11' -ErrorAction SilentlyContinue)) {
            throw 'Wrong host'
        }
        if (Get-VM -Name $name -ErrorAction SilentlyContinue) { throw 'VM already exists' }
        if (Test-Path -LiteralPath $dir) { throw 'Disk directory already exists' }
        if (Get-VMNetworkAdapter -All | Where-Object MacAddress -eq $mac) { throw 'MAC already assigned' }
        if ((Get-VMSwitch -Name $switch).SwitchType -ne 'External') { throw 'Unexpected switch type' }
        foreach ($file in @($installer,$seed)) {
            if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing media: $file" }
        }
        if ((Read-Host 'Confirm approved clean rebuild by typing CREATE ubuntu-awx-01') -cne 'CREATE ubuntu-awx-01') {
            throw 'Creation not authorized'
        }

        # Create only the OS disk and powered-off VM.
        New-Item -ItemType Directory -Path $dir | Out-Null
        New-VHD -Path $os -SizeBytes 80GB -Dynamic | Out-Null
        New-VM -Name $name -Generation 2 -MemoryStartupBytes 12GB -VHDPath $os -SwitchName $switch | Out-Null
        Set-VMProcessor -VMName $name -Count 4
        Set-VMMemory -VMName $name -DynamicMemoryEnabled $false -StartupBytes 12GB
        Set-VMNetworkAdapter -VMName $name -StaticMacAddress $mac
        Set-VM -Name $name -AutomaticCheckpointsEnabled $false

        # Attach installer and NoCloud seed; configure firmware.
        Add-VMDvdDrive -VMName $name -ControllerNumber 0 -ControllerLocation 1 -Path $installer
        Add-VMDvdDrive -VMName $name -ControllerNumber 0 -ControllerLocation 2 -Path $seed
        $dvd = Get-VMDvdDrive -VMName $name | Where-Object ControllerLocation -eq 1
        Set-VMFirmware -VMName $name -EnableSecureBoot Off -FirstBootDevice $dvd
        Get-VM -Name $name | Select-Object Name,State,Generation
        Get-VMHardDiskDrive -VMName $name
        Get-VMDvdDrive -VMName $name
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-003A provisioning | Hyper-V host 172.16.0.11 | $status ==="
    }
}
```

Provisioning PASS means commands completed; independent preboot gate still mandatory. On failure preserve partial state for review; do not rerun blindly.

### C.4 Independent preboot acceptance — future rebuild

Verify VM Off, generation 2, processor count 4, static startup memory 12 GiB, one NIC with approved switch/MAC, exactly one VHDX of 80 GiB at SCSI 0:0, installer and seed at 0:1 and 0:2, Secure Boot Off, first boot device installer DVD (BootType Drive and actual device identity), automatic checkpoints disabled. Use Get-VM, Get-VMProcessor, Get-VMMemory, Get-VMNetworkAdapter, Get-VMHardDiskDrive, Get-VHD, Get-VMDvdDrive and Get-VMFirmware. Stop on mismatch. Full executable preboot verification script to be developed after current-state inspection. Obtain explicit first-boot approval separately. Start-VM only after acceptance; observe console installation and reboot. Do not attach PostgreSQL disk until guest acceptance. No first boot authorized now.

### C.5 Current-state read-only inventory — AWX-012C.3.3.1

Target: elevated PowerShell on Hyper-V host. This is inventory, not a fresh-install preboot check: existing AWX may be running and has two disks. Do not change VM state. Newly authored script pending execution.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-012C.3.3.1 inventory | Hyper-V host 172.16.0.11 ==='
    try {
        $name = 'ubuntu-awx-01'
        if (-not (Get-NetIPAddress -AddressFamily IPv4 -IPAddress '172.16.0.11' -ErrorAction SilentlyContinue)) {
            throw 'Wrong host'
        }
        Get-VM -Name $name | Format-List Name,State,Generation,AutomaticCheckpointsEnabled,CheckpointType
        Get-VMProcessor -VMName $name | Format-List Count
        Get-VMMemory -VMName $name | Format-List DynamicMemoryEnabled,Startup
        Get-VMNetworkAdapter -VMName $name | Format-List Name,SwitchName,MacAddress,DynamicMacAddressEnabled
        foreach ($disk in Get-VMHardDiskDrive -VMName $name) {
            $disk | Format-List ControllerType,ControllerNumber,ControllerLocation,Path
            Get-VHD -Path $disk.Path | Format-List VhdType,Size,ParentPath
        }
        Get-VMDvdDrive -VMName $name | Format-List ControllerNumber,ControllerLocation,Path
        $fw = Get-VMFirmware -VMName $name
        $fw | Format-List SecureBoot
        $fw.BootOrder | Format-List BootType,Device,Description
        Get-VMSnapshot -VMName $name | Format-List Name,SnapshotType,CreationTime
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-012C.3.3.1 inventory | Hyper-V host 172.16.0.11 | $status ==="
    }
}
```

Inventory PASS means queries completed, not that every setting matches baseline. Review actual output before writing independent acceptance assertions. Guest verification script and evidence to follow. No live VM changes authorized. Exact historical commands, fresh provisioning runtime test and full preboot script remain outstanding.


### C.6 Current Hyper-V inventory evidence — 2026-12-02

User-executed C.5: BEGIN and END PASS markers supplied. Selected actual output below; verbose device identifiers omitted. Inventory query success is distinct from automated baseline assertions.

| Field | Actual |
|---|---|
| Name / State / Generation | ubuntu-awx-01 / Running / 2 |
| AutomaticCheckpointsEnabled / CheckpointType | False / Standard |
| Processor Count | 4 |
| DynamicMemoryEnabled / Startup | False / 12884901888 |
| NIC / Switch / MAC / DynamicMacAddressEnabled | Network Adapter / Public Virtual Switch / 00155D284014 / False |
| OS disk | SCSI 0:0, E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-OS.vhdx |
| OS VhdType / Size / ParentPath | Dynamic / 85899345920 / empty |
| PostgreSQL disk | SCSI 0:3, E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-PostgreSQL.vhdx |
| PostgreSQL VhdType / Size / ParentPath | Dynamic / 42949672960 / empty |
| DVD 0:1 | Empty path |
| DVD 0:2 | E:\SecureHeadway Tools and ISO Images\Linux\Kubernetes\Seed\seed-ubuntu-awx-01.iso |
| SecureBoot | Off |
| Snapshots | No objects displayed |

Actual boot order: File (Ubuntu); Drive (DVD 0:1); Network (Network Adapter); Drive (OS disk 0:0); Drive (DVD 0:2); Drive (PostgreSQL disk 0:3). END marker: `=== END AWX-012C.3.3.1 inventory | Hyper-V host 172.16.0.11 | PASS ===`.

Reviewed hardware matches baseline. Current OS disk is dynamic, confirming the proposed disk type in C.3. Historical AVHDX no longer attached; no parent or checkpoint displayed. Consistent with checkpoint consolidation, but timing and mechanism unverified. Installer DVD empty and Ubuntu EFI entry first are operational-state differences, not preboot failures. Seed remains attached; no change requested. No infrastructure changes.

### C.7 Current operational hardware verification — AWX-012C.3.3.2

Target: elevated PowerShell, Hyper-V host 172.16.0.11. Read-only. Newly authored, runtime test pending. Current operational state only; not the future preboot gate.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-012C.3.3.2 verification | Hyper-V host 172.16.0.11 ==='
    try {
        $name = 'ubuntu-awx-01'
        $failed = 0
        function Test-Check($label, [bool]$ok) {
            if ($ok) { Write-Host "${label}: PASS" }
            else { Write-Host "${label}: FAIL" }
            return $ok
        }
        $vm = Get-VM -Name $name
        $cpu = Get-VMProcessor -VMName $name
        $mem = Get-VMMemory -VMName $name
        $nic = @(Get-VMNetworkAdapter -VMName $name)
        $disks = @(Get-VMHardDiskDrive -VMName $name)
        $dvds = @(Get-VMDvdDrive -VMName $name)
        $fw = Get-VMFirmware -VMName $name
        $os = @($disks | Where-Object { $_.ControllerType -eq 'SCSI' -and $_.ControllerNumber -eq 0 -and $_.ControllerLocation -eq 0 })
        $db = @($disks | Where-Object { $_.ControllerType -eq 'SCSI' -and $_.ControllerNumber -eq 0 -and $_.ControllerLocation -eq 3 })
        $checks = [ordered]@{
            'Host identity' = [bool](Get-NetIPAddress -AddressFamily IPv4 -IPAddress '172.16.0.11' -ErrorAction SilentlyContinue)
            'VM generation' = ($vm.Generation -eq 2)
            'VM running' = ($vm.State -eq 'Running')
            'Processor count' = ($cpu.Count -eq 4)
            'Static memory' = (-not $mem.DynamicMemoryEnabled -and $mem.Startup -eq 12GB)
            'Network adapter' = ($nic.Count -eq 1 -and $nic[0].SwitchName -eq 'Public Virtual Switch' -and $nic[0].MacAddress -eq '00155D284014' -and -not $nic[0].DynamicMacAddressEnabled)
            'Automatic checkpoints disabled' = (-not $vm.AutomaticCheckpointsEnabled)
            'Secure Boot disabled' = ($fw.SecureBoot -eq 'Off')
            'Disk count and slots' = ($disks.Count -eq 2 -and $os.Count -eq 1 -and $db.Count -eq 1)
        }
        if ($os.Count -eq 1 -and $db.Count -eq 1) {
            $ov = Get-VHD -Path $os[0].Path
            $dv = Get-VHD -Path $db[0].Path
            $checks['OS disk'] = ($ov.Size -eq 80GB -and $ov.VhdType -eq 'Dynamic' -and -not $ov.ParentPath -and $os[0].Path -eq 'E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-OS.vhdx')
            $checks['PostgreSQL disk'] = ($dv.Size -eq 40GB -and $dv.VhdType -eq 'Dynamic' -and -not $dv.ParentPath -and $db[0].Path -eq 'E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-PostgreSQL.vhdx')
        } else {
            $checks['OS disk'] = $false
            $checks['PostgreSQL disk'] = $false
        }
        $checks['Ubuntu first boot entry'] = ($fw.BootOrder[0].BootType -eq 'File' -and $fw.BootOrder[0].Description -eq 'Ubuntu')
        foreach ($entry in $checks.GetEnumerator()) {
            if (-not (Test-Check $entry.Key $entry.Value)) { $failed++ }
        }
        # DVD and snapshot state are informational, not operational gates.
        $dvds | Format-Table ControllerNumber,ControllerLocation,Path -AutoSize
        Get-VMSnapshot -VMName $name | Format-Table Name,SnapshotType,CreationTime
        Write-Host "Checks: $($checks.Count); Failed: $failed"
        if ($failed -ne 0) { throw 'Operational hardware verification failed' }
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-012C.3.3.2 verification | Hyper-V host 172.16.0.11 | $status ==="
    }
}
```

Twelve operational checks expected. Current direct disk paths and Ubuntu EFI entry are scoped to this baseline; legitimate future checkpoint or firmware changes require review rather than automatic repair. DVD/snapshot inventory informational. Full preboot and guest verification still pending.


### C.8 Operational hardware verification evidence — 2026-12-02

Actual user-supplied output from AWX-012C.3.3.2:

```text
=== BEGIN AWX-012C.3.3.2 verification | Hyper-V host 172.16.0.11 ===
Host identity: PASS
VM generation: PASS
VM running: PASS
Processor count: PASS
Static memory: PASS
Network adapter: PASS
Automatic checkpoints disabled: PASS
Secure Boot disabled: PASS
Disk count and slots: PASS
OS disk: PASS
PostgreSQL disk: PASS
Ubuntu first boot entry: PASS

ControllerNumber ControllerLocation Path
---------------- ------------------ ----
               0                  1
               0                  2 E:\SecureHeadway Tools and ISO Images\Linux\Kubernetes\Seed\seed-ubuntu-awx-01.iso


Checks: 12; Failed: 0
=== END AWX-012C.3.3.2 verification | Hyper-V host 172.16.0.11 | PASS ===
```

PASS: all twelve operational assertions passed. DVD and snapshot state informational. C.7 runtime validated by supplied output; process exit code not separately captured. No infrastructure changes reported. This does not validate fresh provisioning or preboot acceptance.

### C.9 Current Ubuntu guest verification — AWX-012C.3.3.3

Target: existing ubuntu-awx-01, SSH session as deploy. Read-only Bash script; newly authored, runtime test pending. Current guest verification, not a fresh-install test. Kernel and disk usage informational because they can change during operation.

```bash
(
set -u
set -o pipefail
failed=0
checks=0
printf '=== BEGIN AWX-012C.3.3.3 guest verification | ubuntu-awx-01 ===\n'
check() {
    label=$1
    shift
    checks=$((checks + 1))
    if "$@"; then
        printf '%s: PASS\n' "$label"
    else
        printf '%s: FAIL\n' "$label"
        failed=$((failed + 1))
    fi
}
. /etc/os-release
check 'Hostname' test "$(hostname -s)" = ubuntu-awx-01
check 'Ubuntu release' test "$ID:$VERSION_ID" = ubuntu:24.04
check 'Hyper-V virtualization' test "$(systemd-detect-virt)" = microsoft
check 'UEFI boot' test -d /sys/firmware/efi
check 'Logical CPU count' test "$(nproc --all)" = 4
check 'Login account' test "$(id -un)" = deploy
check 'IPv4 address' grep -Eq 'inet 172\.16\.0\.17/24([[:space:]]|$)' <<< "$(ip -4 -o addr show dev eth0)"
check 'MAC address' test "$(cat /sys/class/net/eth0/address)" = 00:15:5d:28:40:14
check 'Default gateway' grep -Eq '^default via 172\.16\.0\.1 dev eth0([[:space:]]|$)' <<< "$(ip -4 route show default)"
check 'Root filesystem' test "$(findmnt -n -o FSTYPE /)" = ext4
check 'EFI filesystem' test "$(findmnt -n -o FSTYPE /boot/efi)" = vfat
check 'SSH service' systemctl is-active --quiet ssh.service
printf '\nInformational guest inventory:\n'
uname -r
free -h
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
df -h /
resolvectl dns eth0
printf 'Checks: %s; Failed: %s\n' "$checks" "$failed"
if [ "$failed" -eq 0 ]; then
    printf '=== END AWX-012C.3.3.3 guest verification | ubuntu-awx-01 | PASS ===\n'
else
    printf '=== END AWX-012C.3.3.3 guest verification | ubuntu-awx-01 | FAIL ===\n'
    exit 1
fi
)
```

Twelve explicit checks expected. Ubuntu point release, RAM, DNS, kernel and storage inventory are informational or reviewed separately; the script asserts Ubuntu 24.04 series rather than a fixed point release. PostgreSQL mount acceptance belongs to Appendix D. No changes authorized. Full independent preboot script remains pending.


### C.10 Ubuntu guest verification evidence — 2026-12-02

User-executed AWX-012C.3.3.3 on ubuntu-awx-01 as deploy. Actual supplied assertion output:

```text
=== BEGIN AWX-012C.3.3.3 guest verification | ubuntu-awx-01 ===
Hostname: PASS
Ubuntu release: PASS
Hyper-V virtualization: PASS
UEFI boot: PASS
Logical CPU count: PASS
Login account: PASS
IPv4 address: PASS
MAC address: PASS
Default gateway: PASS
Root filesystem: PASS
EFI filesystem: PASS
SSH service: PASS
```

Selected actual informational output (transient Kubernetes pod identifiers and bind-mount paths omitted):

| Observation | Actual |
|---|---|
| Kernel | 6.8.0-151-generic |
| Memory total / used / free / shared / buff-cache / available | 11Gi / 3.1Gi / 7.4Gi / 21Mi / 1.5Gi / 8.6Gi |
| Swap total / used / free | 0B / 0B / 0B |
| sda | 80G disk |
| sda1 | 1G vfat /boot/efi |
| sda2 | 78.9G ext4 / and Kubernetes bind mounts |
| sdb | 40G disk |
| sdb1 | 40G ext4 /var/lib/awx-postgresql and Kubernetes local-volume/bind mounts |
| sr0 | 1024M rom |
| sr1 | 366K rom iso9660 |
| Root df | /dev/sda2 78G 14G used 60G available 19% / |
| DNS | Link 2 (eth0): 1.1.1.1 8.8.8.8 |

```text
Checks: 12; Failed: 0
=== END AWX-012C.3.3.3 guest verification | ubuntu-awx-01 | PASS ===
```

PASS: 12/12 guest assertions; combined C.8 and C.10 24/24. C.9 runtime validated by user output. Informational inventory is not an additional automated acceptance gate. Process exit code not separately captured. PostgreSQL mount observed, dedicated acceptance deferred to Appendix D. No changes reported. Fresh provisioning and preboot validation remain outstanding.

### C.11 Independent preboot verification — future authorized clean rebuild

Target: elevated PowerShell on Hyper-V host 172.16.0.11. Run only after C.3 on a newly provisioned powered-off VM, before first boot. Read-only; do not execute against the existing operational VM as an acceptance test. This reconstructed script has not been runtime tested. It incorporates the historical BootType correction by comparing actual DVD device identity.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-003B preboot verification | Hyper-V host 172.16.0.11 ==='
    try {
        $name = 'ubuntu-awx-01'
        $media = 'E:\SecureHeadway Tools and ISO Images\Linux\Kubernetes'
        $installer = Join-Path $media 'secureheadway-ubuntu-24.04.5-autoinstall.iso'
        $seed = Join-Path $media 'Seed\seed-ubuntu-awx-01.iso'
        $osPath = 'E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-OS.vhdx'
        # Confirm host before querying the target.
        if (-not (Get-NetIPAddress -AddressFamily IPv4 -IPAddress '172.16.0.11' -ErrorAction SilentlyContinue)) {
            throw 'Wrong host'
        }
        $vm = Get-VM -Name $name
        $cpu = Get-VMProcessor -VMName $name
        $mem = Get-VMMemory -VMName $name
        $nic = @(Get-VMNetworkAdapter -VMName $name)
        $disk = @(Get-VMHardDiskDrive -VMName $name)
        $dvd = @(Get-VMDvdDrive -VMName $name)
        $fw = Get-VMFirmware -VMName $name
        $primary = @($dvd | Where-Object { $_.ControllerNumber -eq 0 -and $_.ControllerLocation -eq 1 })
        $secondary = @($dvd | Where-Object { $_.ControllerNumber -eq 0 -and $_.ControllerLocation -eq 2 })
        $checks = [ordered]@{
            'VM off' = ($vm.State -eq 'Off')
            'Generation' = ($vm.Generation -eq 2)
            'CPU' = ($cpu.Count -eq 4)
            'Static memory' = (-not $mem.DynamicMemoryEnabled -and $mem.Startup -eq 12GB)
            'NIC' = ($nic.Count -eq 1 -and $nic[0].SwitchName -eq 'Public Virtual Switch' -and $nic[0].MacAddress -eq '00155D284014' -and -not $nic[0].DynamicMacAddressEnabled)
            'Automatic checkpoints disabled' = (-not $vm.AutomaticCheckpointsEnabled)
            'Secure Boot off' = ($fw.SecureBoot -eq 'Off')
            'Only OS disk attached' = ($disk.Count -eq 1 -and $disk[0].ControllerType -eq 'SCSI' -and $disk[0].ControllerNumber -eq 0 -and $disk[0].ControllerLocation -eq 0 -and $disk[0].Path -eq $osPath)
            'Installer DVD' = ($dvd.Count -eq 2 -and $primary.Count -eq 1 -and $primary[0].Path -eq $installer -and (Test-Path -LiteralPath $installer -PathType Leaf))
            'Seed DVD' = ($secondary.Count -eq 1 -and $secondary[0].Path -eq $seed -and (Test-Path -LiteralPath $seed -PathType Leaf))
        }
        $checks['OS VHDX properties'] = $false
        if ($checks['Only OS disk attached']) {
            $vhd = Get-VHD -Path $disk[0].Path
            $checks['OS VHDX properties'] = ($vhd.Size -eq 80GB -and $vhd.VhdType -eq 'Dynamic' -and -not $vhd.ParentPath)
        }
        $first = @($fw.BootOrder)[0]
        $checks['Installer first boot device'] = ($primary.Count -eq 1 -and $first.BootType -eq 'Drive' -and $null -ne $first.Device -and $null -ne $first.Device.Id -and $first.Device.Id -eq $primary[0].Id)
        $failed = 0
        foreach ($entry in $checks.GetEnumerator()) {
            if ($entry.Value) { Write-Host "$($entry.Key): PASS" }
            else { Write-Host "$($entry.Key): FAIL"; $failed++ }
        }
        Write-Host "Checks: $($checks.Count); Failed: $failed"
        if ($failed -ne 0) { throw 'Preboot acceptance failed' }
        $status = 'PASS'
    } finally {
        Write-Host "=== END AWX-003B preboot verification | Hyper-V host 172.16.0.11 | $status ==="
    }
}
```

Expected 12/12 PASS, plus host guard. Device Id comparison is a proposed assertion requiring fresh-rebuild runtime validation. Media content verification is a separate Appendix B prerequisite. No first boot authorized by this script; obtain explicit approval after preboot PASS. Appendix C user acceptance pending. Fresh provisioning, preboot script and fresh guest installation validation remain deferred candidates for the automated clean-rebuild milestone.


### C.12 User acceptance — 2026-12-02

User accepted Appendix C and authorized proceeding: "accept please proceed". PASS within documentation and current operational verification scope (24/24 assertions). Fresh provisioning, preboot script runtime validation and unattended installation deferred to authorized clean rebuild; exact historical scripts unavailable. No infrastructure changes.

## Appendix D — PostgreSQL disk configuration (AWX-012C.3.4)

### D.1 Scope and historical evidence

Source: [Current State Index](../current-state-index.md), AWX-004A.2 through AWX-004E.4B. Historical summaries, not full original stdout.

| Step | Recorded evidence | Result |
|---|---|---|
| AWX-004A.2 | Dynamic 40 GiB VHDX at E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-PostgreSQL.vhdx, SCSI 0:3, VM Off | PASS |
| AWX-004B/C | OS differencing chain identified; automatic checkpoints disabled, existing checkpoint preserved | PASS |
| AWX-004D.1 | Host start output unavailable; subsequent guest SSH confirms running | Evidence gap |
| AWX-004D.2 | sda 80 GiB OS, sdb 42949672960 bytes empty, no partition table/signatures/mounts | PASS |
| AWX-004E.1 | GPT partition sdb1 created using sgdisk | PASS |
| AWX-004E.2 | ext4 label AWX-PostgreSQL, UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253; blkid confirmed despite incomplete lsblk display | PASS |
| AWX-004E.3 | fstab backup /etc/fstab.awx-20261123-012924.bak; UUID mount; findmnt verify 0 parse errors, 0 errors, 2 warnings (swap source and pending systemd reload); daemon-reload and mount succeeded | PASS |
| AWX-004E.4B | Post-reboot sdb1 ext4 automatically mounted at /var/lib/awx-postgresql, same UUID, rw,relatime; 40G total, 24K used, 38G available | PASS |

Current host verification C.8 confirms direct dynamic 40 GiB VHDX at SCSI 0:3. Current guest C.10 confirms mounted sdb1. No new disk creation, partitioning, formatting, mount changes or reboot authorized.

### D.2 Historical commands and rebuild constraints

Historical partition command: `sudo sgdisk --clear --new=1:0:0 --typecode=1:8300 --change-name=1:AWX-PostgreSQL /dev/sdb`.
Historical format command: `sudo mkfs.ext4 -L AWX-PostgreSQL /dev/sdb1`.
These are evidence, NOT commands to execute on the current VM. Future clean rebuild must independently identify the newly attached empty disk by host attachment, guest device identity, capacity, root ancestry exclusion, absence of partitions/signatures/mounts/holders, and explicit approval. Recheck before each destructive operation. Never reuse historical UUID for a new filesystem. Reconstructed gated creation, partition, format, mount and persistence scripts pending current inventory review.

### D.3 Current storage inventory — AWX-012C.3.4.1

Target ubuntu-awx-01, SSH as deploy, sudo for read-only filesystem identification. Newly authored script pending execution. Inventory PASS means queries completed, not full storage acceptance.

```bash
(
set -eu
set -o pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.4.1 storage inventory | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.1 storage inventory | ubuntu-awx-01 ===\n'
test "$(hostname -s)" = ubuntu-awx-01
printf '\nBlock device inventory:\n'
lsblk -b -o NAME,TYPE,SIZE,PKNAME,PTTYPE,PARTTYPE,FSTYPE,LABEL,UUID
printf '\nRoot and PostgreSQL mounts:\n'
findmnt --mountpoint / -o TARGET,SOURCE,FSTYPE,OPTIONS,UUID
findmnt --mountpoint /var/lib/awx-postgresql -o TARGET,SOURCE,FSTYPE,OPTIONS,UUID
printf '\nPostgreSQL filesystem signature:\n'
sudo blkid /dev/sdb1
printf '\nPersistent mount entry:\n'
awk '$1 !~ /^#/ && $2 == "/var/lib/awx-postgresql" {print}' /etc/fstab
printf '\nFilesystem capacity:\n'
df -hT / /var/lib/awx-postgresql
printf '\nCurrent boot:\n'
uptime -s
status=PASS
)
```

No write operations. Current mount and fstab must be independently asserted in next step; historical reboot evidence is not a new reboot test. Do not run destructive historical commands.


### D.4 Current storage inventory evidence — 2026-12-02

Actual user-supplied inventory (sudo prompt omitted):

```text
=== BEGIN AWX-012C.3.4.1 storage inventory | ubuntu-awx-01 ===

Block device inventory:
NAME   TYPE        SIZE PKNAME PTTYPE PARTTYPE                             FSTYPE  LABEL          UUID
sda    disk 85899345920        gpt
├─sda1 part  1127219200 sda    gpt    c12a7328-f81f-11d2-ba4b-00a0c93ec93b vfat                   43C5-0123
└─sda2 part 84770029568 sda    gpt    0fc63daf-8483-4772-8e79-3d69d8477de4 ext4                   56fd2f7b-4bbb-4df2-8f2a-dea532078e3c
sdb    disk 42949672960        gpt
└─sdb1 part 42948607488 sdb    gpt    0fc63daf-8483-4772-8e79-3d69d8477de4 ext4    AWX-PostgreSQL 532571bf-d66d-4b59-8d99-2bdaca4e3253
sr0    rom   1073741312
sr1    rom       374784                                                    iso9660 cidata         2026-11-22-20-13-48-00

Root and PostgreSQL mounts:
TARGET
  SOURCE    FSTYPE OPTIONS     UUID
/ /dev/sda2 ext4   rw,relatime 56fd2f7b-4bbb-4df2-8f2a-dea532078e3c
TARGET                  SOURCE    FSTYPE OPTIONS     UUID
/var/lib/awx-postgresql /dev/sdb1 ext4   rw,relatime 532571bf-d66d-4b59-8d99-2bdaca4e3253

PostgreSQL filesystem signature:
/dev/sdb1: LABEL="AWX-PostgreSQL" UUID="532571bf-d66d-4b59-8d99-2bdaca4e3253" BLOCK_SIZE="4096" TYPE="ext4" PARTLABEL="AWX-PostgreSQL" PARTUUID="e7faff63-b0e1-447f-8ae0-fe86eee93ebb"

Persistent mount entry:
UUID=532571bf-d66d-4b59-8d99-2bdaca4e3253 /var/lib/awx-postgresql ext4 defaults 0 2

Filesystem capacity:
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sda2      ext4   78G   14G   60G  19% /
/dev/sdb1      ext4   40G   79M   37G   1% /var/lib/awx-postgresql

Current boot:
2026-12-02 15:34:57
=== END AWX-012C.3.4.1 storage inventory | ubuntu-awx-01 | PASS ===
```

Inventory PASS, reviewed values match historical baseline. Current boot time and active mount support continued operation; not a new controlled reboot test. Process exit code not separately supplied. No changes reported.

### D.5 Independent operational storage verification — AWX-012C.3.4.2

Target ubuntu-awx-01, SSH as deploy. Read-only. Newly authored, pending runtime validation. Current baseline only; future rebuild must discover UUID and device identity rather than hardcode historical values.

```bash
(
set -eu
set -o pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.4.2 storage verification | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.2 storage verification | ubuntu-awx-01 ===\n'
checks=0
failed=0
check() {
    label=$1
    shift
    checks=$((checks + 1))
    if "$@"; then
        printf '%s: PASS\n' "$label"
    else
        printf '%s: FAIL\n' "$label"
        failed=$((failed + 1))
    fi
}
# Collect independent device, filesystem and mount evidence.
test "$(hostname -s)" = ubuntu-awx-01
disk_size=$(lsblk -bdn -o SIZE /dev/sdb)
disk_type=$(lsblk -dn -o TYPE /dev/sdb)
table=$(lsblk -dn -o PTTYPE /dev/sdb)
parent=$(lsblk -dn -o PKNAME /dev/sdb1)
part_type=$(lsblk -dn -o PARTTYPE /dev/sdb1)
uuid=$(sudo blkid -s UUID -o value /dev/sdb1)
fs=$(sudo blkid -s TYPE -o value /dev/sdb1)
label=$(sudo blkid -s LABEL -o value /dev/sdb1)
partlabel=$(sudo blkid -s PARTLABEL -o value /dev/sdb1)
root=$(findmnt -n -o SOURCE --mountpoint /)
source=$(findmnt -n -o SOURCE --mountpoint /var/lib/awx-postgresql)
mountfs=$(findmnt -n -o FSTYPE --mountpoint /var/lib/awx-postgresql)
mountuuid=$(findmnt -n -o UUID --mountpoint /var/lib/awx-postgresql)
options=$(findmnt -n -o OPTIONS --mountpoint /var/lib/awx-postgresql)
entry=$(awk '$1 !~ /^#/ && $2 == "/var/lib/awx-postgresql" {print $1,$2,$3,$4,$5,$6}' /etc/fstab)
# Assert the approved operational baseline.
check 'Disk type' test "$disk_type" = disk
check 'Disk capacity' test "$disk_size" = 42949672960
check 'GPT partition table' test "$table" = gpt
check 'Partition parent' test "$parent" = sdb
check 'Linux partition type' test "$part_type" = 0fc63daf-8483-4772-8e79-3d69d8477de4
check 'Partition label' test "$partlabel" = AWX-PostgreSQL
check 'Filesystem type' test "$fs" = ext4
check 'Filesystem label' test "$label" = AWX-PostgreSQL
check 'Historical UUID' test "$uuid" = 532571bf-d66d-4b59-8d99-2bdaca4e3253
check 'Root disk separation' test "$root" = /dev/sda2
check 'Active mount source' test "$source" = /dev/sdb1
check 'Active mount filesystem' test "$mountfs" = ext4
check 'Active mount UUID' test "$mountuuid" = "$uuid"
check 'Read-write mount' grep -Eq '(^|,)rw(,|$)' <<< "$options"
check 'Unique matching fstab entry' test "$entry" = "UUID=$uuid /var/lib/awx-postgresql ext4 defaults 0 2"
printf 'Checks: %s; Failed: %s\n' "$checks" "$failed"
test "$failed" -eq 0
status=PASS
)
```

Expected 15/15 PASS plus hostname guard. Exact fstab comparison rejects duplicate active entries for this target. No write, mount, unmount or reboot operations. Does not test database integrity or future clean-rebuild destructive operations. Guarded rebuild scripts remain pending.


### D.6 Failed operational storage verification — 2026-12-02

Actual user-supplied output:

```text
=== BEGIN AWX-012C.3.4.2 storage verification | ubuntu-awx-01 ===
Disk type: PASS
Disk capacity: PASS
GPT partition table: PASS
Partition parent: PASS
Linux partition type: PASS
Partition label: PASS
Filesystem type: PASS
Filesystem label: FAIL
Historical UUID: PASS
Root disk separation: PASS
Active mount source: PASS
Active mount filesystem: PASS
Active mount UUID: PASS
Read-write mount: PASS
Unique matching fstab entry: PASS
Checks: 15; Failed: 1
=== END AWX-012C.3.4.2 storage verification | ubuntu-awx-01 | FAIL ===
```

Gate remains FAIL. Static review identifies a script defect: check() assigns label=$1 without local scope, overwriting the filesystem label variable. Immediately before the filesystem label assertion the preceding check sets label to 'Filesystem type'. Bash expands the assertion arguments before entering check(), so the wrong value is compared. D.4 reported the correct actual filesystem label. Confirm with read-only diagnostic before accepting corrected full verification. No storage changes authorized.

### D.6.1 Read-only label and variable-scope diagnostic — AWX-012C.3.4.2A

```bash
(
set -eu
status=FAIL
trap 'printf "=== END AWX-012C.3.4.2A diagnostic | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.2A diagnostic | ubuntu-awx-01 ===\n'
test "$(hostname -s)" = ubuntu-awx-01
actual_label=$(sudo blkid -s LABEL -o value /dev/sdb1)
printf 'Actual filesystem label: <%s>\n' "$actual_label"
printf 'Independent lsblk label: <%s>\n' "$(lsblk -dn -o LABEL /dev/sdb1)"
# Reproduce the variable collision without touching storage.
label=$actual_label
check_original() {
    label=$1
    shift
    "$@"
}
printf 'Before original function: <%s>\n' "$label"
check_original 'Filesystem type' test ext4 = ext4
printf 'After original function: <%s>\n' "$label"
test "$label" = 'Filesystem type'
printf 'Variable collision reproduced: PASS\n'
test "$actual_label" = AWX-PostgreSQL
test "$(lsblk -dn -o LABEL /dev/sdb1)" = AWX-PostgreSQL
printf 'Independent filesystem label checks: PASS\n'
status=PASS
)
```

Diagnostic pending runtime evidence. PASS does not supersede the failed 15-check gate; rerun the complete corrected verification afterward. Preserve D.5 and D.6 for audit and reconcile superseded script at C.3.11.


### D.7 Diagnostic evidence and corrected verification — 2026-12-02

Actual user-supplied output:

```text
=== BEGIN AWX-012C.3.4.2A diagnostic | ubuntu-awx-01 ===
Actual filesystem label: <AWX-PostgreSQL>
Independent lsblk label: <AWX-PostgreSQL>
Before original function: <AWX-PostgreSQL>
After original function: <Filesystem type>
Variable collision reproduced: PASS
Independent filesystem label checks: PASS
=== END AWX-012C.3.4.2A diagnostic | ubuntu-awx-01 | PASS ===
```

Root cause confirmed: Bash global variable collision in D.5. No storage defect indicated. Preserve failed gate and diagnostic. Corrected function uses local check_label and filesystem variable fs_label; all 15 criteria unchanged. No infrastructure changes.

### D.7.1 Corrected operational verification — AWX-012C.3.4.2B

Target ubuntu-awx-01, SSH as deploy. Read-only. Pending runtime validation; supersedes D.5 for execution.

```bash
(
set -eu
set -o pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.4.2B storage verification | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.2B storage verification | ubuntu-awx-01 ===\n'
checks=0
failed=0
check() {
    local check_label="$1"
    shift
    checks=$((checks + 1))
    if "$@"; then
        printf '%s: PASS\n' "$check_label"
    else
        printf '%s: FAIL\n' "$check_label"
        failed=$((failed + 1))
    fi
}
# Collect independent device, filesystem and mount evidence.
test "$(hostname -s)" = ubuntu-awx-01
disk_size=$(lsblk -bdn -o SIZE /dev/sdb)
disk_type=$(lsblk -dn -o TYPE /dev/sdb)
table=$(lsblk -dn -o PTTYPE /dev/sdb)
parent=$(lsblk -dn -o PKNAME /dev/sdb1)
part_type=$(lsblk -dn -o PARTTYPE /dev/sdb1)
uuid=$(sudo blkid -s UUID -o value /dev/sdb1)
fs=$(sudo blkid -s TYPE -o value /dev/sdb1)
fs_label=$(sudo blkid -s LABEL -o value /dev/sdb1)
partlabel=$(sudo blkid -s PARTLABEL -o value /dev/sdb1)
root=$(findmnt -n -o SOURCE --mountpoint /)
source=$(findmnt -n -o SOURCE --mountpoint /var/lib/awx-postgresql)
mountfs=$(findmnt -n -o FSTYPE --mountpoint /var/lib/awx-postgresql)
mountuuid=$(findmnt -n -o UUID --mountpoint /var/lib/awx-postgresql)
options=$(findmnt -n -o OPTIONS --mountpoint /var/lib/awx-postgresql)
entry=$(awk '$1 !~ /^#/ && $2 == "/var/lib/awx-postgresql" {print $1,$2,$3,$4,$5,$6}' /etc/fstab)
# Assert the approved operational baseline.
check 'Disk type' test "$disk_type" = disk
check 'Disk capacity' test "$disk_size" = 42949672960
check 'GPT partition table' test "$table" = gpt
check 'Partition parent' test "$parent" = sdb
check 'Linux partition type' test "$part_type" = 0fc63daf-8483-4772-8e79-3d69d8477de4
check 'Partition label' test "$partlabel" = AWX-PostgreSQL
check 'Filesystem type' test "$fs" = ext4
check 'Filesystem label' test "$fs_label" = AWX-PostgreSQL
check 'Historical UUID' test "$uuid" = 532571bf-d66d-4b59-8d99-2bdaca4e3253
check 'Root disk separation' test "$root" = /dev/sda2
check 'Active mount source' test "$source" = /dev/sdb1
check 'Active mount filesystem' test "$mountfs" = ext4
check 'Active mount UUID' test "$mountuuid" = "$uuid"
check 'Read-write mount' grep -Eq '(^|,)rw(,|$)' <<< "$options"
check 'Unique matching fstab entry' test "$entry" = "UUID=$uuid /var/lib/awx-postgresql ext4 defaults 0 2"
printf 'Checks: %s; Failed: %s\n' "$checks" "$failed"
test "$failed" -eq 0
status=PASS
)
```

Expected 15/15 PASS. Gate remains blocked until complete corrected output received. Reconcile superseded script at C.3.11.


### D.8 Corrected verification evidence — 2026-12-02

Actual user-supplied output:

```text
=== BEGIN AWX-012C.3.4.2B storage verification | ubuntu-awx-01 ===
Disk type: PASS
Disk capacity: PASS
GPT partition table: PASS
Partition parent: PASS
Linux partition type: PASS
Partition label: PASS
Filesystem type: PASS
Filesystem label: PASS
Historical UUID: PASS
Root disk separation: PASS
Active mount source: PASS
Active mount filesystem: PASS
Active mount UUID: PASS
Read-write mount: PASS
Unique matching fstab entry: PASS
Checks: 15; Failed: 0
=== END AWX-012C.3.4.2B storage verification | ubuntu-awx-01 | PASS ===
```

Operational storage gate PASS (15/15). Original failure D.6 and diagnostic D.7 retained. No acceptance criteria relaxed; no infrastructure remediation. Process exit code not separately supplied. Lesson: test verification code, isolate function variables, and investigate failed assertions before remediation. Never infer authorization for destructive storage operations from a failed assertion.

### D.9 Future rebuild — host-side data disk creation and attachment

Reconstructed procedure, not original script. Future clean rebuild only, after Ubuntu installation acceptance and explicit authorization. Do not execute against the current AWX VM. Target Hyper-V host 172.16.0.11, elevated PowerShell. The following script refuses an existing data disk, unexpected OS disk, occupied slot, running VM, or enabled automatic checkpoints. No VM start or guest formatting. A failure after VHDX creation requires inspection; no automatic deletion or rollback.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-012C.3.4.3 future disk creation | Hyper-V host 172.16.0.11 ==='
    try {
        $name = 'ubuntu-awx-01'
        $os = 'E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-OS.vhdx'
        $data = 'E:\VM Disks\Ubuntu-AWX-01\Ubuntu-AWX-01-PostgreSQL.vhdx'
        if (-not (Get-NetIPAddress -AddressFamily IPv4 -IPAddress '172.16.0.11' -ErrorAction SilentlyContinue)) { throw 'Wrong host' }
        $vm = Get-VM -Name $name
        if ($vm.State -ne 'Off' -or $vm.Generation -ne 2 -or $vm.AutomaticCheckpointsEnabled) { throw 'Unexpected VM state or configuration' }
        $disks = @(Get-VMHardDiskDrive -VMName $name)
        if ($disks.Count -ne 1 -or $disks[0].Path -ne $os -or $disks[0].ControllerType -ne 'SCSI' -or $disks[0].ControllerNumber -ne 0 -or $disks[0].ControllerLocation -ne 0) { throw 'Unexpected OS attachment' }
        $osVhd = Get-VHD -Path $os
        if ($osVhd.Size -ne 80GB -or $osVhd.VhdType -ne 'Dynamic' -or $osVhd.ParentPath) { throw 'Unexpected OS VHDX' }
        if (Test-Path -LiteralPath $data) { throw 'Data VHDX already exists' }
        if (@(Get-VMDvdDrive -VMName $name | Where-Object { $_.ControllerNumber -eq 0 -and $_.ControllerLocation -eq 3 }).Count -ne 0) { throw 'SCSI slot occupied' }
        if (@(Get-VMSnapshot -VMName $name).Count -ne 0) { throw 'Unexpected checkpoint' }
        if ((Read-Host 'Type CREATE-AWX-DATA to authorize new VHDX creation') -cne 'CREATE-AWX-DATA') { throw 'Not authorized' }
        New-VHD -Path $data -Dynamic -SizeBytes 40GB | Out-Null
        Add-VMHardDiskDrive -VMName $name -ControllerType SCSI -ControllerNumber 0 -ControllerLocation 3 -Path $data
        $vhd = Get-VHD -Path $data
        $attached = @(Get-VMHardDiskDrive -VMName $name)
        $match = @($attached | Where-Object { $_.Path -eq $data -and $_.ControllerType -eq 'SCSI' -and $_.ControllerNumber -eq 0 -and $_.ControllerLocation -eq 3 })
        if ($vhd.Size -ne 40GB -or $vhd.VhdType -ne 'Dynamic' -or $vhd.ParentPath -or $attached.Count -ne 2 -or $match.Count -ne 1 -or (Get-VM -Name $name).State -ne 'Off') { throw 'Postcondition failed' }
        $attached | Format-Table ControllerType,ControllerNumber,ControllerLocation,Path -AutoSize
        $status = 'PASS'
    }
    finally {
        Write-Host "=== END AWX-012C.3.4.3 future disk creation | Hyper-V host 172.16.0.11 | $status ==="
    }
}
```

Runtime untested; assumes direct dynamic OS VHDX from Appendix C, no concurrent VM changes, adequate free host storage verified by preflight. Independent host postcheck and guest empty-disk identification required before partitioning. Guest partition/format/mount procedures remain pending. Current operational VM must remain unchanged.


### D.9.1 User acceptance — 2026-12-02

User accepted the documented Hyper-V data disk provisioning procedure: "I accept looks good." Documentation acceptance only; runtime testing deferred to authorized clean rebuild.

### D.10 Future rebuild — independent disk identification

Before partitioning, independently verify the host attachment at SCSI 0:3, start the newly built VM under separate authorization, and correlate the guest device with the newly attached VHDX using before/after inventory and guest SCSI topology. Do not infer identity solely from capacity or /dev/sdb. Record a stable /dev/disk/by-path link where available. If correlation is ambiguous, stop.

AWX-012C.3.4.4A current read-only topology inventory, target ubuntu-awx-01. This collects evidence to inform future guarded partitioning; it does not authorize any destructive operation.

```bash
(
set -eu
status=FAIL
trap 'printf "=== END AWX-012C.3.4.4A topology inventory | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.4A topology inventory | ubuntu-awx-01 ===\n'
test "$(hostname -s)" = ubuntu-awx-01
printf '\nDisk topology:\n'
lsblk -bd -o NAME,TYPE,SIZE,HCTL,TRAN
printf '\nPersistent device paths:\n'
ls -l /dev/disk/by-path/
printf '\nRoot device ancestry:\n'
root_source=$(findmnt -n -o SOURCE --mountpoint /)
lsblk -s -o NAME,TYPE,SIZE "$root_source"
printf '\nPostgreSQL device ancestry:\n'
pg_source=$(findmnt -n -o SOURCE --mountpoint /var/lib/awx-postgresql)
lsblk -s -o NAME,TYPE,SIZE "$pg_source"
status=PASS
)
```

New script pending runtime validation. PASS indicates successful inventory collection only. Current disks are populated and must never be partitioned or formatted as part of this review. Future partitioning script remains pending topology evidence and explicit rebuild authorization.


### D.11 Topology inventory evidence — 2026-12-02

Actual user-supplied output:

```text
=== BEGIN AWX-012C.3.4.4A topology inventory | ubuntu-awx-01 ===

Disk topology:
NAME
    TYPE        SIZE HCTL       TRAN
sda disk 85899345920 0:0:0:0
sdb disk 42949672960 0:0:0:3
sr0 rom   1073741312 0:0:0:1
sr1 rom       374784 0:0:0:2

Persistent device paths:
total 0
lrwxrwxrwx 1 root root  9 Dec  2 15:34 acpi-MSFT1000:00-scsi-0:0:0:0 -> ../../sda
lrwxrwxrwx 1 root root 10 Dec  2 15:34 acpi-MSFT1000:00-scsi-0:0:0:0-part1 -> ../../sda1
lrwxrwxrwx 1 root root 10 Dec  2 15:34 acpi-MSFT1000:00-scsi-0:0:0:0-part2 -> ../../sda2
lrwxrwxrwx 1 root root  9 Dec  2 15:34 acpi-MSFT1000:00-scsi-0:0:0:1 -> ../../sr0
lrwxrwxrwx 1 root root  9 Dec  2 15:34 acpi-MSFT1000:00-scsi-0:0:0:2 -> ../../sr1
lrwxrwxrwx 1 root root  9 Dec  2 15:34 acpi-MSFT1000:00-scsi-0:0:0:3 -> ../../sdb
lrwxrwxrwx 1 root root 10 Dec  2 15:34 acpi-MSFT1000:00-scsi-0:0:0:3-part1 -> ../../sdb1

Root device ancestry:
NAME  TYPE  SIZE
sda2  part 78.9G
└─sda disk   80G

PostgreSQL device ancestry:
NAME  TYPE SIZE
sdb1  part  40G
└─sdb disk  40G
=== END AWX-012C.3.4.4A topology inventory | ubuntu-awx-01 | PASS ===
```

Observed HCTL and by-path mappings correlate with host SCSI slots 0:0 through 0:3. These are current observations, not a guarantee across rebuilds. TRAN blank; no transport claim inferred. Process exit code not separately supplied.

### D.12 Future rebuild partitioning procedure — review only

Do not execute against current AWX. Require authorized clean rebuild, independently verified new host VHDX attachment, before/after guest inventory, exclusive maintenance window and no concurrent disk changes. Rediscover topology path; example below is the observed path, not a universal identifier. Fail closed if any ambiguity. Install required gdisk tooling separately if absent. Use the following staged procedure:

1. Resolve the independently approved by-path link to a block device; verify whole disk, expected HCTL for the newly correlated attachment, exact 42949672960-byte capacity, and distinct identity from every root ancestor.
2. Inspect lsblk tree, wipefs --no-act, sysfs holders, active mounts and swap; require no children, signatures, holders or active use. Require read-write disk. Reject unexpected results or failed inspection commands. Do not treat a failed probe as proof of emptiness.
3. Record approved device identity and explicit partitioning authorization. Re-run all checks immediately before mutation; require unchanged device identity. Never use capacity alone or a guessed /dev/sdb.
4. Historical operation, expressed using the verified device variable: sudo sgdisk --clear --new=1:0:0 --typecode=1:8300 --change-name=1:AWX-PostgreSQL "$verified_disk". This is an illustrative command, not a runnable guarded script. Never execute it on current storage.
5. Wait for udev settlement; independently verify exactly one partition, GPT, Linux filesystem type GUID 0fc63daf-8483-4772-8e79-3d69d8477de4, partition label AWX-PostgreSQL, correct parent, no filesystem signature or mount. Stop on failure; no automatic wipe or retry.
6. Separate formatting authorization and verification required. No formatting in this step.

Executable guarded partitioning script pending; runtime validation deferred to clean rebuild. Current read-only inventory does not establish that a future disk is empty or safe to modify.


### D.12.1 User approval — 2026-12-02

User approved the sixteen proposed partitioning safety gates: "I approve". Approval is for design/documentation, not execution on existing storage.

### D.13 Guarded GPT partitioning — AWX-012C.3.4.4B

Future clean rebuild only. Root Bash on ubuntu-awx-01. Independent host attachment verification and before/after guest correlation are mandatory external gates; operator supplies verified path and HCTL. Exclusive maintenance window required. No automatic rollback. The script is reconstructed and untested; current populated disk must not be used for destructive testing. 

```bash
(
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.4.4B future partitioning | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.4B future partitioning | ubuntu-awx-01 ===\n'
# Future clean rebuild ONLY. Run as root in an exclusive maintenance window.
test "$(id -u)" = 0
test "$(hostname -s)" = ubuntu-awx-01
for cmd in lsblk findmnt wipefs sgdisk udevadm readlink swapon blockdev stat; do
    command -v "$cmd" >/dev/null
done
# Operator must independently correlate host attachment and guest inventory.
read -r -p 'Enter independently verified data disk by-path link: ' approved_path
read -r -p 'Enter independently verified HCTL: ' approved_hctl
[[ "$approved_path" == /dev/disk/by-path/* ]]
[[ "$approved_hctl" =~ ^[0-9]+:[0-9]+:[0-9]+:[0-9]+$ ]]
test -L "$approved_path"
disk=$(readlink -e -- "$approved_path")
test -b "$disk"
identity=$(stat -Lc '%t:%T' "$disk")
guard() {
    local tree root_source ancestors signatures mounts swaps holders node
    test "$(readlink -e -- "$approved_path")" = "$disk" || return 1
    test "$(stat -Lc '%t:%T' "$disk")" = "$identity" || return 1
    test "$(lsblk -dn -o TYPE "$disk")" = disk || return 1
    test "$(lsblk -dn -o HCTL "$disk")" = "$approved_hctl" || return 1
    test "$(blockdev --getsize64 "$disk")" = 42949672960 || return 1
    test "$(blockdev --getro "$disk")" = 0 || return 1
    root_source=$(findmnt -n -o SOURCE --mountpoint /) || return 1
    test -b "$root_source" || return 1
    ancestors=$(lsblk -snrpo NAME "$root_source") || return 1
    if grep -Fxq "$disk" <<< "$ancestors"; then return 1; fi
    tree=$(lsblk -nrpo NAME "$disk") || return 1
    test "$tree" = "$disk" || return 1
    signatures=$(wipefs --no-act --noheadings --output TYPE "$disk") || return 1
    test -z "$signatures" || return 1
    mounts=$(lsblk -nr -o MOUNTPOINTS "$disk") || return 1
    test -z "$mounts" || return 1
    node=$(basename "$disk")
    test -d "/sys/class/block/$node/holders" || return 1
    holders=$(ls -A "/sys/class/block/$node/holders") || return 1
    test -z "$holders" || return 1
    swaps=$(swapon --noheadings --raw --output NAME) || return 1
    while IFS= read -r swap; do
        test -z "$swap" && continue
        if test -b "$swap"; then
            test "$(readlink -e "$swap")" != "$disk" || return 1
        fi
    done <<< "$swaps"
    return 0
}
guard || { echo 'Initial safety checks: FAIL'; exit 1; }
echo 'Initial safety checks: PASS'
printf 'Approved target: %s -> %s (%s)\n' "$approved_path" "$disk" "$approved_hctl"
read -r -p 'Type PARTITION-NEW-AWX-DATA to authorize: ' approval
test "$approval" = PARTITION-NEW-AWX-DATA
guard || { echo 'Repeated safety checks: FAIL'; exit 1; }
echo 'Repeated safety checks: PASS'
sgdisk --clear --new=1:0:0 --typecode=1:8300 --change-name=1:AWX-PostgreSQL "$disk"
udevadm settle
part=$(readlink -e -- "$approved_path-part1")
test -b "$part"
test "$(lsblk -nrpo NAME "$disk")" = "$(printf '%s\n%s' "$disk" "$part")"
test "$(lsblk -dn -o PTTYPE "$disk")" = gpt
test "$(lsblk -dn -o PKNAME "$part")" = "$(basename "$disk")"
test "$(lsblk -dn -o PARTN "$part")" = 1
test "$(lsblk -dn -o PARTTYPE "$part")" = 0fc63daf-8483-4772-8e79-3d69d8477de4
test "$(lsblk -dn -o PARTLABEL "$part")" = AWX-PostgreSQL
signatures=$(wipefs --no-act --noheadings --output TYPE "$part")
test -z "$signatures"
test -z "$(lsblk -nr -o MOUNTPOINTS "$part")"
lsblk -o NAME,TYPE,SIZE,PTTYPE,PARTTYPE,PARTLABEL,FSTYPE,MOUNTPOINTS "$disk"
status=PASS
)
```

Postconditions verify one GPT partition, correct parent/type/label and absence of filesystem signatures or mounts. Formatting is a separate step. Limitations: host correlation is an external manual gate, not automatically proved by this script; topology and device identity checks do not eliminate concurrent mutation races. Requires compatible util-linux/gdisk and udev tools. Validate tool columns, negative cases and successful execution on disposable storage before acceptance as executable automation. No current infrastructure changes.


### D.13.1 User acceptance — 2026-12-03

User accepted guarded GPT partitioning for documentation. Runtime validation remains deferred.

### D.14 Guarded ext4 creation — AWX-012C.3.4.5

Future authorized clean rebuild only. Root Bash, exclusive maintenance window, required utilities available. Independently record partition PARTUUID from accepted GPT inventory (lsblk -o NAME,PARTUUID), along with approved disk path and HCTL. Never execute against current AWX. Conservative additional gate: no active swap of any kind; if swap is active stop and review sequencing rather than silently disable it. This is stricter than the historical order (swap disabled later). No forced formatting, mount, fstab edit or automatic rollback.

```bash
(
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.4.5 future ext4 creation | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.5 future ext4 creation | ubuntu-awx-01 ===\n'
# Future clean rebuild only; require independent partition acceptance.
test "$(id -u)" = 0
test "$(hostname -s)" = ubuntu-awx-01
read -r -p 'Approved data disk by-path link: ' approved_path
read -r -p 'Approved disk HCTL: ' approved_hctl
read -r -p 'Accepted partition PARTUUID: ' approved_partuuid
[[ "$approved_path" == /dev/disk/by-path/* ]]
test -L "$approved_path"
disk=$(readlink -e "$approved_path")
part=$(readlink -e "$approved_path-part1")
test -b "$disk"
test -b "$part"
disk_id=$(stat -Lc '%t:%T' "$disk")
part_id=$(stat -Lc '%t:%T' "$part")
guard() {
    local root_source ancestors tree signatures mounts swaps holders node
    test "$(readlink -e "$approved_path")" = "$disk" || return 1
    test "$(readlink -e "$approved_path-part1")" = "$part" || return 1
    test "$(stat -Lc '%t:%T' "$disk")" = "$disk_id" || return 1
    test "$(stat -Lc '%t:%T' "$part")" = "$part_id" || return 1
    test "$(lsblk -dn -o TYPE "$disk")" = disk || return 1
    test "$(lsblk -dn -o HCTL "$disk")" = "$approved_hctl" || return 1
    test "$(blockdev --getsize64 "$disk")" = 42949672960 || return 1
    test "$(lsblk -dn -o PTTYPE "$disk")" = gpt || return 1
    tree=$(lsblk -nrpo NAME "$disk") || return 1
    test "$tree" = "$(printf '%s\n%s' "$disk" "$part")" || return 1
    test "$(lsblk -dn -o TYPE "$part")" = part || return 1
    test "$(lsblk -dn -o PKNAME "$part")" = "$(basename "$disk")" || return 1
    test "$(lsblk -dn -o PARTN "$part")" = 1 || return 1
    test "$(lsblk -dn -o PARTTYPE "$part")" = 0fc63daf-8483-4772-8e79-3d69d8477de4 || return 1
    test "$(lsblk -dn -o PARTLABEL "$part")" = AWX-PostgreSQL || return 1
    test -n "$approved_partuuid" || return 1
    test "$(lsblk -dn -o PARTUUID "$part")" = "$approved_partuuid" || return 1
    root_source=$(findmnt -n -o SOURCE --mountpoint /) || return 1
    test -b "$root_source" || return 1
    ancestors=$(lsblk -snrpo NAME "$root_source") || return 1
    if grep -Fxq "$disk" <<< "$ancestors"; then return 1; fi
    signatures=$(wipefs --no-act --noheadings --output TYPE "$part") || return 1
    test -z "$signatures" || return 1
    mounts=$(lsblk -nr -o MOUNTPOINTS "$disk") || return 1
    test -z "$mounts" || return 1
    for node in "$disk" "$part"; do
        test "$(blockdev --getro "$node")" = 0 || return 1
        holders=$(ls -A "/sys/class/block/$(basename "$node")/holders") || return 1
        test -z "$holders" || return 1
    done
    swaps=$(swapon --noheadings --raw --output NAME) || return 1
    # Conservative: require no active swap of any kind during formatting.
    test -z "$swaps" || return 1
    return 0
}
guard || { echo 'Initial safety checks: FAIL'; exit 1; }
echo 'Initial safety checks: PASS'
printf 'Approved partition: %s (%s)\n' "$part" "$approved_partuuid"
read -r -p 'Type FORMAT-NEW-AWX-DATA to authorize: ' approval
test "$approval" = FORMAT-NEW-AWX-DATA
guard || { echo 'Repeated safety checks: FAIL'; exit 1; }
echo 'Repeated safety checks: PASS'
mkfs.ext4 -L AWX-PostgreSQL "$part"
udevadm settle
test "$(blkid -p -s TYPE -o value "$part")" = ext4
test "$(blkid -p -s LABEL -o value "$part")" = AWX-PostgreSQL
uuid=$(blkid -p -s UUID -o value "$part")
test -n "$uuid"
test "$(lsblk -dn -o PARTUUID "$part")" = "$approved_partuuid"
mounts=$(lsblk -nr -o MOUNTPOINTS "$disk")
test -z "$mounts"
printf 'Discovered filesystem UUID: %s\n' "$uuid"
status=PASS
)
```

Reconstructed, runtime untested. Host correlation and prior partition acceptance are external gates. Repeated checks cannot eliminate concurrent changes. Validate positive and negative cases on disposable storage, including tool compatibility and swap sequencing. UUID is discovered from actual filesystem, not historical UUID. Separate persistent mount procedure pending.


### D.14.1 Unexpected execution — 2026-12-03

User supplied actual output from the future-only script:

```text
=== BEGIN AWX-012C.3.4.5 future ext4 creation | ubuntu-awx-01 ===
=== END AWX-012C.3.4.5 future ext4 creation | ubuntu-awx-01 | FAIL ===
```

Early termination observed. Root privilege check is the leading hypothesis, not confirmed. No successful formatting reported; actual storage state requires independent read-only confirmation. Do not rerun with elevated privileges. Documentation acceptance pending. Future scripts must distinguish review-only code from commands requested for immediate execution and report individual early gate failures explicitly.

### D.14.2 Read-only diagnostic — AWX-012C.3.4.5A

Run as normal deploy user on ubuntu-awx-01. No sudo, formatting, mount changes or reboot.

```bash
(
set -eu
status=FAIL
trap 'printf "=== END AWX-012C.3.4.5A read-only diagnostic | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.5A read-only diagnostic | ubuntu-awx-01 ===\n'
id
hostname -s
test "$(hostname -s)" = ubuntu-awx-01
lsblk -o NAME,SIZE,FSTYPE,LABEL,UUID,MOUNTPOINTS /dev/sdb
findmnt --mountpoint /var/lib/awx-postgresql -o TARGET,SOURCE,FSTYPE,OPTIONS,UUID
test "$(findmnt -n -o UUID --mountpoint /var/lib/awx-postgresql)" = 532571bf-d66d-4b59-8d99-2bdaca4e3253
test "$(findmnt -n -o FSTYPE --mountpoint /var/lib/awx-postgresql)" = ext4
status=PASS
)
```

PASS confirms scoped mount identity and filesystem type, not full database integrity or historical execution identity. Await actual output.


### D.14.3 Read-only diagnostic evidence — 2026-12-03

Actual user-supplied output (transient Kubernetes pod-specific mount paths omitted; their presence is recorded):

```text
=== BEGIN AWX-012C.3.4.5A read-only diagnostic | ubuntu-awx-01 ===
uid=1000(deploy) gid=1000(deploy) groups=1000(deploy),4(adm),24(cdrom),27(sudo),30(dip),46(plugdev),101(lxd)
ubuntu-awx-01
NAME   SIZE FSTYPE LABEL          UUID                                 MOUNTPOINTS
sdb     40G
└─sdb1  40G ext4   AWX-PostgreSQL 532571bf-d66d-4b59-8d99-2bdaca4e3253
TARGET                  SOURCE    FSTYPE OPTIONS     UUID
/var/lib/awx-postgresql /dev/sdb1 ext4   rw,relatime 532571bf-d66d-4b59-8d99-2bdaca4e3253
=== END AWX-012C.3.4.5A read-only diagnostic | ubuntu-awx-01 | PASS ===
```

The original lsblk output also showed the PostgreSQL local-volume mount and two volume-subpath mounts (postgres and init), plus the host mount. Scoped diagnostic PASS: original filesystem UUID, ext4 type, label and active read-write mount observed. Current uid 1000 supports the earlier root-gate failure hypothesis assuming same execution context; prior execution identity was not independently captured. No remediation indicated; no full database integrity or fresh application health test performed. Original FAIL retained; no successful formatting claimed. Do not rerun future-only script. Documentation acceptance of D.14 remains pending. Future review-only destructive scripts should be referenced in the runbook rather than presented as immediate copy/paste commands, and early gate diagnostics should be explicit. Reconcile during C.3.11.


### D.14.4 User acceptance — 2026-12-03

User accepted D.14 guarded ext4 procedure, deferred runtime validation and swap sequencing requirement. Prior unexpected execution FAIL and diagnostic PASS remain preserved.

### D.15 Persistent mount configuration — AWX-012C.3.4.6

REVIEW ONLY. Future authorized clean rebuild; never execute against current AWX. Root Bash in exclusive maintenance window, after independently accepted filesystem creation. Require verified by-path partition, PARTUUID and filesystem UUID from prior acceptance. No formatting, reboot or automatic rollback.

```bash
(
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.4.6 future persistent mount | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.6 future persistent mount | ubuntu-awx-01 ===\n'
require() {
    local description="$1"
    shift
    if "$@"; then printf '%s: PASS\n' "$description"
    else printf '%s: FAIL\n' "$description"; exit 1; fi
}
require 'Root privilege' test "$(id -u)" = 0
require 'Target hostname' test "$(hostname -s)" = ubuntu-awx-01
read -r -p 'Approved partition by-path link: ' approved_path
read -r -p 'Accepted PARTUUID: ' approved_partuuid
read -r -p 'Accepted filesystem UUID: ' approved_uuid
[[ "$approved_path" == /dev/disk/by-path/*-part1 ]]
[[ "$approved_uuid" =~ ^[0-9a-fA-F-]{36}$ ]]
part=$(readlink -e "$approved_path")
require 'Block device' test -b "$part"
identity=$(stat -Lc '%t:%T' "$part")
target=/var/lib/awx-postgresql
guard() {
    local parent disk root_source ancestors mounts matches entries
    require 'Stable device path' test "$(readlink -e "$approved_path")" = "$part"
    require 'Stable device identity' test "$(stat -Lc '%t:%T' "$part")" = "$identity"
    require 'Partition type' test "$(lsblk -dn -o TYPE "$part")" = part
    parent=$(lsblk -dn -o PKNAME "$part")
    disk="/dev/$parent"
    require 'Parent capacity' test "$(blockdev --getsize64 "$disk")" = 42949672960
    root_source=$(findmnt -n -o SOURCE --mountpoint /)
    require 'Root block device' test -b "$root_source"
    ancestors=$(lsblk -snrpo NAME "$root_source")
    if grep -Fxq "$disk" <<< "$ancestors"; then echo 'Root exclusion: FAIL'; exit 1; fi
    require 'Partition UUID' test "$(blkid -p -s PARTUUID -o value "$part" 2>/dev/null || lsblk -dn -o PARTUUID "$part")" = "$approved_partuuid"
    require 'Filesystem type' test "$(blkid -p -s TYPE -o value "$part")" = ext4
    require 'Filesystem label' test "$(blkid -p -s LABEL -o value "$part")" = AWX-PostgreSQL
    require 'Filesystem UUID' test "$(blkid -p -s UUID -o value "$part")" = "$approved_uuid"
    matches=$(blkid -c /dev/null -t "UUID=$approved_uuid" -o device)
    require 'Unique UUID device' test "$matches" = "$part"
    mounts=$(lsblk -nr -o MOUNTPOINTS "$disk")
    require 'Disk unmounted' test -z "$mounts"
    require 'Mount path not symlink' test ! -L "$target"
    if test -e "$target"; then
        require 'Mount path directory' test -d "$target"
        require 'Empty mount directory' test -z "$(ls -A "$target")"
    fi
    entries=$(findmnt --fstab --evaluate -rn -o SOURCE,TARGET)
    if awk -v p="$part" -v t="$target" '$1==p || $2==t {found=1} END {exit !found}' <<< "$entries"; then
        echo 'Conflicting fstab entry: FAIL'; exit 1
    fi
    require 'Regular fstab' test -f /etc/fstab
    require 'No fstab symlink' test ! -L /etc/fstab
}
guard
read -r -p 'Type MOUNT-NEW-AWX-DATA to authorize: ' approval
require 'Explicit authorization' test "$approval" = MOUNT-NEW-AWX-DATA
guard
backup=$(mktemp /etc/fstab.awx.XXXXXXXX.bak)
cp -a /etc/fstab "$backup"
require 'Backup equality' cmp -s /etc/fstab "$backup"
printf 'Backup: %s\n' "$backup"
candidate=$(mktemp /etc/fstab.awx.XXXXXXXX)
cp -a /etc/fstab "$candidate"
printf '\nUUID=%s %s ext4 defaults 0 2\n' "$approved_uuid" "$target" >> "$candidate"
findmnt --verify --verbose --tab-file "$candidate"
mkdir -p "$target"
mv -T "$candidate" /etc/fstab
systemctl daemon-reload
mount "$target"
require 'Mount source' test "$(findmnt -n -o SOURCE --mountpoint "$target")" = "$part"
require 'Mount UUID' test "$(findmnt -n -o UUID --mountpoint "$target")" = "$approved_uuid"
require 'Mount type' test "$(findmnt -n -o FSTYPE --mountpoint "$target")" = ext4
options=$(findmnt -n -o OPTIONS --mountpoint "$target")
require 'Read-write mount' grep -Eq '(^|,)rw(,|$)' <<< "$options"
entry=$(awk -v t="$target" '$1 !~ /^#/ && $2==t {print $1,$2,$3,$4,$5,$6}' /etc/fstab)
require 'Unique expected fstab entry' test "$entry" = "UUID=$approved_uuid $target ext4 defaults 0 2"
findmnt --mountpoint "$target"
df -hT "$target"
status=PASS
)
```

Reconstructed, runtime untested. External host correlation and prior filesystem acceptance required. Candidate validation may fail on unrelated pre-existing fstab issues; stop and investigate. No automatic rollback after partial changes; backup and candidate retained as applicable. Requires compatible tools and exclusive maintenance, including no concurrent fstab edits. Validate failure handling, path aliases, UUID uniqueness, candidate metadata and mount behavior on disposable VM. No nofail option: missing required storage must not be silently ignored. K3s mount dependency is a separate later step. Reboot persistence is not established by immediate mount success. Current AWX unchanged.


### D.15.1 User acceptance — 2026-12-03

User accepted persistent mount configuration for documentation; runtime validation deferred.

### D.16 Reboot persistence verification — AWX-012C.3.4.7

REVIEW ONLY. Future authorized clean rebuild, after D.15 acceptance and before K3s installation. No reboot of current AWX. Capture pre-reboot evidence externally, obtain separate reboot authorization, reconnect, and capture post-reboot evidence before any manual mount or remediation. If SSH fails, inspect console; do not mark PASS.

Use the following same read-only collector before and after the separately authorized reboot. Supply the independently accepted partition by-path link, PARTUUID and filesystem UUID on both runs. Save both complete outputs externally.

```bash
(
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.4.7 persistence collector | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.4.7 persistence collector | ubuntu-awx-01 ===\n'
require() {
    local description="$1"
    shift
    if "$@"; then printf '%s: PASS\n' "$description"
    else printf '%s: FAIL\n' "$description"; exit 1; fi
}
require 'Hostname' test "$(hostname -s)" = ubuntu-awx-01
read -r -p 'Phase (before or after): ' phase
[[ "$phase" == before || "$phase" == after ]]
read -r -p 'Accepted partition by-path link: ' path
read -r -p 'Accepted PARTUUID: ' partuuid
read -r -p 'Accepted filesystem UUID: ' uuid
[[ "$path" == /dev/disk/by-path/*-part1 ]]
part=$(readlink -e "$path")
require 'Partition block device' test -b "$part"
parent=$(lsblk -dn -o PKNAME "$part")
require 'Parent capacity' test "$(lsblk -bdn -o SIZE "/dev/$parent")" = 42949672960
require 'Partition UUID' test "$(lsblk -dn -o PARTUUID "$part")" = "$partuuid"
require 'Filesystem label' test "$(lsblk -dn -o LABEL "$part")" = AWX-PostgreSQL
target=/var/lib/awx-postgresql
require 'Mount source' test "$(findmnt -n -o SOURCE --mountpoint "$target")" = "$part"
require 'Mount UUID' test "$(findmnt -n -o UUID --mountpoint "$target")" = "$uuid"
require 'Filesystem type' test "$(findmnt -n -o FSTYPE --mountpoint "$target")" = ext4
options=$(findmnt -n -o OPTIONS --mountpoint "$target")
require 'Read-write mount' grep -Eq '(^|,)rw(,|$)' <<< "$options"
entry=$(awk -v t="$target" '$1 !~ /^#/ && $2==t {print $1,$2,$3,$4,$5,$6}' /etc/fstab)
require 'Unique expected fstab entry' test "$entry" = "UUID=$uuid $target ext4 defaults 0 2"
unit=$(systemd-escape --path --suffix=mount "$target")
require 'Mount unit active' systemctl is-active --quiet "$unit"
printf 'Phase: %s\n' "$phase"
printf 'Boot ID: '; cat /proc/sys/kernel/random/boot_id
printf 'PARTUUID: %s\nFilesystem UUID: %s\n' "$partuuid" "$uuid"
printf 'fstab entry: %s\n' "$entry"
sha256sum /etc/fstab
systemctl show "$unit" -p ActiveState -p SubState -p FragmentPath -p ActiveEnterTimestamp
findmnt --mountpoint "$target"
df -hT "$target"
status=PASS
)
```

Acceptance requires both collector runs PASS, different boot IDs, identical accepted identifiers and fstab entry/hash, and operator evidence of no manual mount intervention between reboot and postcheck. Review boot journal for mount unit if needed. Collector PASS alone does not prove reboot or automatic mounting. Separate reboot command requires explicit approval at execution time; not included in collector. Historical AWX-004E.4B reboot verification and later operational mount observations support existing installation, not runtime validation of this reconstructed procedure. No current infrastructure changes. Runtime testing, utility compatibility and automated cross-run comparison deferred to clean rebuild.


### D.16.1 User acceptance — 2026-12-03

User accepted reboot persistence verification for documentation; no reboot authorized or performed.

### D.17 Consolidated storage review — AWX-012C.3.4.8

| Area | Evidence / procedure | Status |
|---|---|---|
| Historical storage installation | D.1–D.2 | Documented |
| Current inventory | D.3–D.4 | PASS |
| Original independent assertions | D.5–D.6 | FAIL 14/15; retained |
| Variable collision diagnosis | D.6.1–D.7 | PASS |
| Corrected independent assertions | D.7.1–D.8 | PASS 15/15; supersedes D.5 |
| Host VHDX creation | D.9–D.9.1 | Documentation accepted |
| Guest topology | D.10–D.11 | Inventory PASS |
| Partition safety requirements and script | D.12–D.13.1 | Documentation accepted |
| ext4 creation | D.14–D.14.4 | Documentation accepted; unexpected invocation FAIL retained; diagnostic PASS |
| Persistent mount | D.15–D.15.1 | Documentation accepted |
| Reboot persistence | D.16–D.16.1 | Documentation accepted |

Current storage baseline: dedicated dynamic 40 GiB VHDX at SCSI 0:3; guest observed /dev/sdb1, GPT Linux filesystem partition, label AWX-PostgreSQL, ext4, historical filesystem UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253, mounted read-write at /var/lib/awx-postgresql with matching UUID fstab entry. OS disk separate. Historical reboot evidence and current observations are not a new controlled reboot test.

Deferred clean-rebuild gates: independent host attachment postcheck and guest correlation; positive and negative destructive-operation tests on disposable storage; utility compatibility; explicit failure diagnostics; swap sequencing (D.14 rejects all active swap although historical swap disable occurred later); fstab candidate validation, metadata, aliases and failure handling; external evidence and pre/post reboot comparison with no manual mount intervention. D.13 partition acceptance must capture PARTUUID for D.14. K3s RequiresMountsFor dependency belongs to later milestone. No automatic remediation or rollback. Reconcile superseded scripts and historical pending statements at C.3.11. No claim of complete database integrity or fresh application health from storage-only evidence.

Lessons: isolate Bash function variables; independently diagnose failed assertions; separate EXECUTE from REVIEW ONLY; preserve failure evidence; report named gates; dynamically discover identifiers; validate negative cases and document actual results. Current operational storage gate PASS, reconstructed rebuild procedures not runtime validated. Final Appendix D user acceptance pending; next after acceptance AWX-012C.3.5 Ubuntu and K3s prerequisites. No infrastructure changes or new reboot performed in this documentation phase.

### D.18 Central cumulative registers — 2026-12-03

User authorized creation of [Clean-Rebuild Validation Register](../../verification/Clean-Rebuild-Validation-Register.md) and [Lessons Learned](../Lessons-Learned.md). Initial scope Appendices A–D. Maintain stable IDs, actual evidence, status and cross-references at each milestone; verify publication before acceptance. D-R01–D-R10 preserved from review; D-R11 explicitly tracks later K3s mount dependency. Documentation approval does not close runtime validation. Final Appendix D acceptance remains pending.

### D.19 Final Appendix D acceptance — 2026-12-03

User accepted Appendix D and both cumulative registers. Operational storage verification PASS 15/15; documentation accepted, not clean-rebuild runtime validation. Registers contain 22 open requirements and 17 lessons at acceptance. Preserve all deferred gates and historical failures. AWX-012C.3.4 closed within documentation scope. Next AWX-012C.3.5 Ubuntu and K3s prerequisites. No infrastructure changes authorized.

## Appendix E — Ubuntu and K3s prerequisites

### E.1 Approved plan and historical evidence — 2026-12-03

User accepted nine-step C.3.5 plan: inventory, independent verification, guarded swap procedure, D-R05 sequencing resolution, modules, sysctl, reboot verification, register updates, final acceptance. D-R05 proposed resolution not yet approved as a script change. Source: [current-state-index](../current-state-index.md), AWX-005A/B/C/D.2. Historical audit found active 4 GiB swap, missing loaded modules and forwarding disabled. AWX-005B disabled swap, commented fstab entry, preserved swap file and backup. AWX-005C loaded overlay and br_netfilter, created persistent module and sysctl files; both forwarding values 1. AWX-005D.2 verified persistence after reboot and PostgreSQL mount. These are historical summaries, not original stdout. No UFW changes authorized.

### E.2 Current prerequisite inventory — AWX-012C.3.5.1

EXECUTE on existing ubuntu-awx-01 as deploy; read-only, no sudo or reboot. PASS means collection completed, not independent prerequisite acceptance. Missing expected configuration files or sysctl query failures stop collection. Newly authored, runtime evidence pending.

```bash
(
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.5.1 prerequisite inventory | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.5.1 prerequisite inventory | ubuntu-awx-01 ===\n'

# Confirm target before collecting evidence.
if [[ "$(hostname -s)" != ubuntu-awx-01 ]]; then
    echo 'Target hostname: FAIL'
    exit 1
fi
echo 'Target hostname: PASS'
id -un
hostname -s
grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release
uname -r
systemd-detect-virt
nproc --all
free -h

# Inspect active and persistent swap configuration.
printf '\nActive swap:\n'
swapon --show
printf '\nSwap-related fstab lines:\n'
awk '/swap/ {print NR ": " $0}' /etc/fstab
printf '\nOriginal swap file:\n'
if [[ -e /swap.img ]]; then
    ls -lh /swap.img
else
    echo '/swap.img not present'
fi

# Inspect runtime kernel modules and persistence.
printf '\nKernel module state:\n'
for module in overlay br_netfilter; do
    if [[ -d "/sys/module/$module" ]]; then
        printf '%s: present\n' "$module"
    else
        printf '%s: absent\n' "$module"
    fi
done
printf '\nPersistent module configuration:\n'
cat /etc/modules-load.d/99-awx-k3s.conf

# Inspect runtime and persistent forwarding configuration.
printf '\nRuntime sysctl values:\n'
sysctl net.ipv4.ip_forward net.bridge.bridge-nf-call-iptables
printf '\nPersistent sysctl configuration:\n'
cat /etc/sysctl.d/99-awx-k3s.conf

# Inspect network, storage and boot context.
printf '\nNetwork configuration:\n'
ip -brief address show dev eth0
ip route show default
printf '\nPostgreSQL mount:\n'
findmnt --mountpoint /var/lib/awx-postgresql -o TARGET,SOURCE,FSTYPE,OPTIONS,UUID
df -hT / /var/lib/awx-postgresql
printf '\nBoot time:\n'
uptime -s
status=PASS
)
```

### E.3 Current prerequisite inventory evidence — 2026-12-03

User-supplied output:

```text
=== BEGIN AWX-012C.3.5.1 prerequisite inventory | ubuntu-awx-01 ===
Target hostname: PASS
deploy
ubuntu-awx-01
PRETTY_NAME="Ubuntu 24.04.5 LTS"
VERSION_ID="24.04"
6.8.0-151-generic
microsoft
4
               total        used        free      shared  buff/cache   available
Mem:            11Gi       3.0Gi       7.7Gi        19Mi       1.2Gi       8.6Gi
Swap:             0B          0B          0B

Active swap:

Swap-related fstab lines:
12: # AWX-005B disabled for K3s: /swap.img      none    swap    sw      0       0

Original swap file:
-rw------- 1 root root 4.0G Nov 23 01:18 /swap.img

Kernel module state:
overlay: present
br_netfilter: present

Persistent module configuration:
overlay
br_netfilter

Runtime sysctl values:
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-iptables = 1

Persistent sysctl configuration:
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-iptables = 1

Network configuration:
eth0             UP             172.16.0.17/24 fe80::215:5dff:fe28:4014/64
default via 172.16.0.1 dev eth0 proto static

PostgreSQL mount:
TARGET                  SOURCE    FSTYPE OPTIONS     UUID
/var/lib/awx-postgresql /dev/sdb1 ext4   rw,relatime 532571bf-d66d-4b59-8d99-2bdaca4e3253
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sda2      ext4   78G   14G   60G  19% /
/dev/sdb1      ext4   40G   79M   37G   1% /var/lib/awx-postgresql

Boot time:
2026-12-03 13:21:57
=== END AWX-012C.3.5.1 prerequisite inventory | ubuntu-awx-01 | PASS ===
```

Inventory PASS; observed values consistent with baseline. Boot timezone and separate process exit code not supplied. No new controlled reboot or changes. Independent assertions follow.

### E.4 Independent operational prerequisite verification — AWX-012C.3.5.2

EXECUTE on ubuntu-awx-01 as deploy. Read-only; no sudo or reboot. Expected 21/21 PASS. Newly authored, runtime untested. Persistent assertions check named files, not every possible override or systemd swap unit. Current runtime values separately asserted. Historical UUID scoped to existing VM. No changes to registers yet; D-R05 remains open.

```bash
(
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.5.2 prerequisite verification | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.5.2 prerequisite verification | ubuntu-awx-01 ===\n'
checks=0
failed=0
check() {
    local description="$1"
    shift
    checks=$((checks+1))
    if "$@"; then printf '%s: PASS\n' "$description"
    else printf '%s: FAIL\n' "$description"; failed=$((failed+1)); fi
}
if [[ "$(hostname -s)" != ubuntu-awx-01 ]]; then
    echo 'Target hostname: FAIL'
    exit 1
fi
check 'Target hostname' test "$(hostname -s)" = ubuntu-awx-01
check 'Execution user' test "$(id -un)" = deploy
check 'Ubuntu version' grep -Fxq 'VERSION_ID="24.04"' /etc/os-release
check 'Hyper-V virtualization' test "$(systemd-detect-virt)" = microsoft
check 'Processor count' test "$(nproc --all)" = 4
# Inspect swap independently of free output.
active_swap=$(swapon --noheadings --show=NAME)
check 'No active swap' test -z "$active_swap"
swap_entries=$(awk '$1 !~ /^#/ && $3=="swap" {print}' /etc/fstab)
check 'No active fstab swap entries' test -z "$swap_entries"
check 'Original swap file preserved' test -f /swap.img
# Check loaded modules and persistent configuration separately.
check 'Overlay module' test -d /sys/module/overlay
check 'Bridge netfilter module' test -d /sys/module/br_netfilter
check 'Persistent overlay' grep -Eq '^[[:space:]]*overlay[[:space:]]*$' /etc/modules-load.d/99-awx-k3s.conf
check 'Persistent bridge netfilter' grep -Eq '^[[:space:]]*br_netfilter[[:space:]]*$' /etc/modules-load.d/99-awx-k3s.conf
check 'IPv4 forwarding' test "$(sysctl -n net.ipv4.ip_forward)" = 1
check 'Bridge netfilter forwarding' test "$(sysctl -n net.bridge.bridge-nf-call-iptables)" = 1
check 'Persistent IPv4 forwarding' grep -Eq '^[[:space:]]*net\.ipv4\.ip_forward[[:space:]]*=[[:space:]]*1[[:space:]]*$' /etc/sysctl.d/99-awx-k3s.conf
check 'Persistent bridge netfilter' grep -Eq '^[[:space:]]*net\.bridge\.bridge-nf-call-iptables[[:space:]]*=[[:space:]]*1[[:space:]]*$' /etc/sysctl.d/99-awx-k3s.conf
# Verify network and dedicated storage.
addresses=$(ip -4 -o addr show dev eth0)
check 'IPv4 address' grep -Eq ' inet 172\.16\.0\.17/24 ' <<< "$addresses"
routes=$(ip -4 route show default)
check 'Default gateway' grep -Eq '^default via 172\.16\.0\.1 dev eth0( |$)' <<< "$routes"
target=/var/lib/awx-postgresql
check 'PostgreSQL mount UUID' test "$(findmnt -n -o UUID --mountpoint "$target")" = 532571bf-d66d-4b59-8d99-2bdaca4e3253
check 'PostgreSQL filesystem' test "$(findmnt -n -o FSTYPE --mountpoint "$target")" = ext4
options=$(findmnt -n -o OPTIONS --mountpoint "$target")
check 'PostgreSQL read-write' grep -Eq '(^|,)rw(,|$)' <<< "$options"
printf 'Checks: %s; Failed: %s\n' "$checks" "$failed"
test "$failed" = 0
status=PASS
)
```

### E.5 Independent prerequisite verification evidence — 2026-12-03

Actual user output:

```text
=== BEGIN AWX-012C.3.5.2 prerequisite verification | ubuntu-awx-01 ===
Target hostname: PASS
Execution user: PASS
Ubuntu version: PASS
Hyper-V virtualization: PASS
Processor count: PASS
No active swap: PASS
No active fstab swap entries: PASS
Original swap file preserved: PASS
Overlay module: PASS
Bridge netfilter module: PASS
Persistent overlay: PASS
Persistent bridge netfilter: PASS
IPv4 forwarding: PASS
Bridge netfilter forwarding: PASS
Persistent IPv4 forwarding: PASS
Persistent bridge netfilter: PASS
IPv4 address: PASS
Default gateway: PASS
PostgreSQL mount UUID: PASS
PostgreSQL filesystem: PASS
PostgreSQL read-write: PASS
Checks: 21; Failed: 0
=== END AWX-012C.3.5.2 prerequisite verification | ubuntu-awx-01 | PASS ===
```

Operational prerequisite gate PASS within E.4 scope. No separate process exit code, new controlled reboot or exhaustive override audit. D-L01 local-variable pattern used successfully; future automation validation remains open.

### E.6 Guarded swap configuration — AWX-012C.3.5.3

REVIEW ONLY — future authorized clean rebuild, not current AWX. Historical AWX-005B disabled /swap.img, preserved file, backed up fstab and reloaded systemd. Proposed reconstructed procedure below deliberately rejects unexpected swap sources rather than disabling all swap indiscriminately. Execute only in exclusive maintenance before K3s installation; independently verify adequate available memory and approved swap inventory. No automatic rollback.

```bash
(
# Stop on command failure, undefined variables or failed pipeline components.
set -euo pipefail
# Default to failure until all postconditions have passed.
status=FAIL
# Always emit the final step marker, including on early termination.
trap 'printf "=== END AWX-012C.3.5.3 future swap configuration | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.5.3 future swap configuration | ubuntu-awx-01 ===\n'
# Named assertion helper: stop immediately when a safety condition fails.
require() {
    local description="$1"
    shift
    if "$@"; then printf '%s: PASS\n' "$description"
    else printf '%s: FAIL\n' "$description"; exit 1; fi
}
# Verify the approved clean-rebuild target and expected swap configuration.
guard() {
    # Require administrative privileges and the correct target VM.
    require 'Root privilege' test "$(id -u)" = 0
    require 'Hostname' test "$(hostname -s)" = ubuntu-awx-01
    require 'K3s not installed' test ! -e /usr/local/bin/k3s
    # Reject unexpected fstab file types before any configuration changes.
    require 'Regular fstab' test -f /etc/fstab
    require 'No fstab symlink' test ! -L /etc/fstab
    # Confirm the expected swap file is a regular, root-owned protected file.
    require 'Swap file exists' test -f /swap.img
    require 'No swap file symlink' test ! -L /swap.img
    require 'Swap file owner and mode' test "$(stat -c '%u:%a' /swap.img)" = 0:600
    # Reject unexpected active or persistent swap sources; do not disable them.
    local active entries
    active=$(swapon --noheadings --raw --show=NAME)
    require 'Only expected active swap' test "$active" = /swap.img
    entries=$(awk '$1 !~ /^#/ && $3=="swap" {print $1}' /etc/fstab)
    require 'Only expected persistent swap' test "$entries" = /swap.img
    # Display swap usage and memory for independent operator review.
    swapon --show
    free -h
}
# Run initial safety checks before requesting authorization.
guard
# Require explicit approval after memory adequacy and maintenance review.
read -r -p 'After memory and maintenance review, type DISABLE-AWX-SWAP: ' approval
require 'Explicit authorization' test "$approval" = DISABLE-AWX-SWAP
# Repeat safety checks immediately after authorization.
guard
# Preserve the original fstab in a unique backup and verify its contents.
backup=$(mktemp /etc/fstab.awx-swap.XXXXXXXX.bak)
cp -a /etc/fstab "$backup"
require 'Backup equality' cmp -s /etc/fstab "$backup"
printf 'Backup: %s\n' "$backup"
# Build a candidate using the original file metadata; leave the live file intact.
candidate=$(mktemp /etc/fstab.awx-swap.XXXXXXXX)
cp -a /etc/fstab "$candidate"
# Comment only the approved swap entry; preserve all other lines.
awk '$1=="/swap.img" && $3=="swap" {print "# AWX-005B disabled for K3s: " $0; next} {print}' "$backup" > "$candidate"
# Independently inspect active swap entries.
entries=$(awk '$1 !~ /^#/ && $3=="swap" {print}' "$candidate")
require 'Candidate has no active swap entry' test -z "$entries"
# Validate the candidate before modifying runtime or persistent configuration.
findmnt --verify --verbose --tab-file "$candidate"
# Detect intervening changes to fstab before proceeding.
require 'Original fstab unchanged' cmp -s /etc/fstab "$backup"
# Disable only the approved swap file; never delete the file.
swapoff /swap.img
# Replace fstab with the validated candidate after swapoff succeeds.
mv -T "$candidate" /etc/fstab
# Reload systemd so generated units reflect the updated fstab.
systemctl daemon-reload
# Independently verify runtime swap state.
active=$(swapon --noheadings --raw --show=NAME)
require 'No active swap' test -z "$active"
# Independently inspect active swap entries.
entries=$(awk '$1 !~ /^#/ && $3=="swap" {print}' /etc/fstab)
require 'No persistent fstab swap' test -z "$entries"
# Confirm the original file remains available for reviewed recovery.
require 'Swap file preserved' test -f /swap.img
# Mark success only after all required postconditions pass.
status=PASS
)
```

Reconstructed and runtime untested. Assumes historical single active /swap.img and matching fstab entry; already-disabled or alternative swap configurations require separate reviewed branch. Memory adequacy is external operator gate, not automatically established by free output. K3s binary check is not exhaustive proof of absent installation; independently verify no active workloads and no alternate installation. Audit systemd swap units and other activation sources before acceptance. Candidate validation may fail on unrelated fstab issues. Test metadata preservation, negative cases, partial failures and reboot persistence on disposable VM. No automatic remediation; preserve backup and stop. D-R05 remains open; no change to D.14 yet. Register updates planned at C.3.5.8; this procedure requires new validation entry. No current VM changes.

### E.6.1 Code documentation correction — 2026-12-03

User identified missing explanatory comments in E.6. Added comments without changing executable lines; comparison excluding comment lines matched exactly. Original revision retained in Git history. Future scripts require explanatory comments for purpose, prerequisites, safety gates, changes, verification and failure handling. Review only; runtime validation and user acceptance remain pending. On failure stop, retain backup/candidate as applicable and investigate; no automatic rollback.

### E.6.2 User acceptance — 2026-12-03

User accepted E.6 guarded swap configuration and E.6.1 comment correction. Runtime validation deferred; no current VM changes.

### E.7 Swap sequencing decision proposal — AWX-012C.3.5.4

REVIEW ONLY. D-R05 remains OPEN. D.14 currently rejects every active swap source, whereas historical AWX-004 filesystem creation preceded AWX-005B swap disable. Proposed resolution: retain historical order, allow only independently identified OS-backed swap, and fail closed for target-backed or unresolved swap. Do not alter D.14 until user approves the design.

Proposed acceptance cases:

| Case | Expected gate |
|---|---|
| No active swap | PASS swap-specific gate |
| Only /swap.img, regular file on independently verified OS root filesystem, backing ancestry excludes target | PASS swap-specific gate |
| Swap partition on target disk | FAIL |
| Swap file on target-backed filesystem | FAIL |
| Unexpected swap source, deleted file, ambiguous ancestry, unsupported mapping or failed inventory | FAIL |
| Device identity changes between checks | FAIL |

Use a narrow allowlist for this baseline: no swap or exactly /swap.img with verified root mount and block ancestry; reject all other active swap sources rather than attempting generic storage-stack inference. Verify source and mount identity, reject symlinks, check command success, repeat immediately before formatting, and retain every other D.14 guard. Host correlation and exclusive maintenance remain mandatory. A swap-specific PASS is not authorization to format. No automatic swapoff or remediation in formatting step. Proposed implementation must include explanatory comments, named diagnostics and disposable positive/negative tests. After approval, publish a superseding guarded script, retain historical version, update D-R05 and related validation references; keep runtime requirement open until actual tests pass. No infrastructure changes.

### E.7.1 Approved sequencing decision — 2026-12-03

User authorized proceeding with the narrow OS swap allowlist. D-R05 remains OPEN until runtime tests pass.

### E.7.2 Superseding guarded ext4 procedure — AWX-012C.3.5.4

REVIEW ONLY; future authorized disposable clean rebuild. Supersedes D.14 for future use; historical script retained. Independently verify host attachment, accepted partition identity and exclusive maintenance before execution. No automatic rollback; stop and preserve evidence on failure. All original guards retained except all-swap rejection, replaced by narrow root-backed swap checks. Unsupported storage layouts fail closed. Named swap diagnostics added; other original guards retain aggregate diagnostics. No runtime or syntax test claimed.

```bash
(
# Fail on errors, undefined variables and failed pipelines.
set -euo pipefail
# Default to failure until postconditions pass.
status=FAIL
# Emit END marker even on early termination.
trap 'printf "=== END AWX-012C.3.5.4 future ext4 creation | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.5.4 future ext4 creation | ubuntu-awx-01 ===\n'
# Future clean rebuild only; require independent partition acceptance.
test "$(id -u)" = 0
test "$(hostname -s)" = ubuntu-awx-01
# Collect independently accepted identifiers; never infer approval.
read -r -p 'Approved data disk by-path link: ' approved_path
read -r -p 'Approved disk HCTL: ' approved_hctl
read -r -p 'Accepted partition PARTUUID: ' approved_partuuid
[[ "$approved_path" == /dev/disk/by-path/* ]]
test -L "$approved_path"
# Resolve persistent links and capture device identity.
disk=$(readlink -e "$approved_path")
part=$(readlink -e "$approved_path-part1")
test -b "$disk"
test -b "$part"
disk_id=$(stat -Lc '%t:%T' "$disk")
part_id=$(stat -Lc '%t:%T' "$part")
# Named swap-specific assertions fail closed on unexpected storage.
swap_check() {
    local description="$1"
    shift
    if "$@"; then printf '%s: PASS\n' "$description"
    else printf '%s: FAIL\n' "$description"; return 1; fi
}
# Allow only no swap or the expected regular file on the root mount.
swap_guard() {
    local root_source="$1" active swap_mount swap_source root_id swap_id ancestry parent
    active=$(swapon --noheadings --raw --output NAME) || {
        echo 'Swap inventory: FAIL'; return 1;
    }
    if [[ -z "$active" ]]; then
        echo 'No active swap: PASS'
        return 0
    fi
    swap_check 'Only expected swap source' test "$active" = /swap.img || return 1
    swap_check 'Regular swap file' test -f /swap.img || return 1
    swap_check 'No swap symlink' test ! -L /swap.img || return 1
    # Require the same mount and device identity as the root filesystem.
    swap_mount=$(findmnt -n -o TARGET --target /swap.img) || return 1
    swap_check 'Swap on root mount' test "$swap_mount" = / || return 1
    swap_source=$(findmnt -n -o SOURCE --target /swap.img) || return 1
    swap_check 'Swap backing block device' test -b "$swap_source" || return 1
    root_id=$(stat -Lc '%t:%T' "$root_source") || return 1
    swap_id=$(stat -Lc '%t:%T' "$swap_source") || return 1
    swap_check 'Root and swap device identity' test "$root_id" = "$swap_id" || return 1
    # Support only the known direct partition-on-disk root topology.
    swap_check 'Root is direct partition' test "$(lsblk -dn -o TYPE "$root_source")" = part || return 1
    parent=$(lsblk -dn -o PKNAME "$root_source") || return 1
    swap_check 'Root parent exists' test -b "/dev/$parent" || return 1
    swap_check 'Root parent is disk' test "$(lsblk -dn -o TYPE "/dev/$parent")" = disk || return 1
    ancestry=$(lsblk -snrpo NAME "$root_source") || return 1
    swap_check 'Unambiguous root ancestry' test "$ancestry" = "$(printf '%s\n%s' "$(readlink -e "$root_source")" "/dev/$parent")" || return 1
    swap_check 'Swap parent excludes target' test "$(stat -Lc '%t:%T' "/dev/$parent")" != "$disk_id" || return 1
    echo 'OS-backed swap: PASS'
}
# Repeat all original device, partition and usage guards before formatting.
guard() {
    local root_source ancestors tree signatures mounts swaps holders node
# Recheck device links and identity.
    test "$(readlink -e "$approved_path")" = "$disk" || return 1
# Recheck device links and identity.
    test "$(readlink -e "$approved_path-part1")" = "$part" || return 1
    test "$(stat -Lc '%t:%T' "$disk")" = "$disk_id" || return 1
    test "$(stat -Lc '%t:%T' "$part")" = "$part_id" || return 1
# Verify disk topology, size and partition metadata.
    test "$(lsblk -dn -o TYPE "$disk")" = disk || return 1
    test "$(lsblk -dn -o HCTL "$disk")" = "$approved_hctl" || return 1
    test "$(blockdev --getsize64 "$disk")" = 42949672960 || return 1
    test "$(lsblk -dn -o PTTYPE "$disk")" = gpt || return 1
    tree=$(lsblk -nrpo NAME "$disk") || return 1
    test "$tree" = "$(printf '%s\n%s' "$disk" "$part")" || return 1
    test "$(lsblk -dn -o TYPE "$part")" = part || return 1
    test "$(lsblk -dn -o PKNAME "$part")" = "$(basename "$disk")" || return 1
    test "$(lsblk -dn -o PARTN "$part")" = 1 || return 1
    test "$(lsblk -dn -o PARTTYPE "$part")" = 0fc63daf-8483-4772-8e79-3d69d8477de4 || return 1
    test "$(lsblk -dn -o PARTLABEL "$part")" = AWX-PostgreSQL || return 1
    test -n "$approved_partuuid" || return 1
    test "$(lsblk -dn -o PARTUUID "$part")" = "$approved_partuuid" || return 1
# Exclude the root filesystem ancestry.
    root_source=$(findmnt -n -o SOURCE --mountpoint /) || return 1
    test -b "$root_source" || return 1
    ancestors=$(lsblk -snrpo NAME "$root_source") || return 1
    if grep -Fxq "$disk" <<< "$ancestors"; then return 1; fi
# Reject existing signatures, mounts, read-only devices and holders.
    signatures=$(wipefs --no-act --noheadings --output TYPE "$part") || return 1
    test -z "$signatures" || return 1
    mounts=$(lsblk -nr -o MOUNTPOINTS "$disk") || return 1
    test -z "$mounts" || return 1
    for node in "$disk" "$part"; do
        test "$(blockdev --getro "$node")" = 0 || return 1
        holders=$(ls -A "/sys/class/block/$(basename "$node")/holders") || return 1
        test -z "$holders" || return 1
    done
    # Verify swap independently; never disable swap during formatting.
    swap_guard "$root_source" || return 1
    return 0
}
# Run initial safety checks before authorization.
guard || { echo 'Initial safety checks: FAIL'; exit 1; }
echo 'Initial safety checks: PASS'
printf 'Approved partition: %s (%s)\n' "$part" "$approved_partuuid"
# Require explicit formatting authorization.
read -r -p 'Type FORMAT-NEW-AWX-DATA to authorize: ' approval
test "$approval" = FORMAT-NEW-AWX-DATA
# Repeat guards immediately before the write.
guard || { echo 'Repeated safety checks: FAIL'; exit 1; }
echo 'Repeated safety checks: PASS'
# Create the filesystem only on the approved blank partition.
mkfs.ext4 -L AWX-PostgreSQL "$part"
# Wait for device metadata and independently verify the result.
udevadm settle
test "$(blkid -p -s TYPE -o value "$part")" = ext4
test "$(blkid -p -s LABEL -o value "$part")" = AWX-PostgreSQL
uuid=$(blkid -p -s UUID -o value "$part")
test -n "$uuid"
test "$(lsblk -dn -o PARTUUID "$part")" = "$approved_partuuid"
mounts=$(lsblk -nr -o MOUNTPOINTS "$disk")
test -z "$mounts"
printf 'Discovered filesystem UUID: %s\n' "$uuid"
# Mark success only after all postconditions pass.
status=PASS
)
```

| Test | Scenario | Expected swap gate |
|---|---|---|
| D-R05-T01 | No active swap | PASS |
| D-R05-T02 | Verified OS-backed /swap.img | PASS |
| D-R05-T03 | Target swap partition | FAIL |
| D-R05-T04 | Target swap file | FAIL |
| D-R05-T05 | Multiple sources | FAIL |
| D-R05-T06 | Unexpected filename | FAIL |
| D-R05-T07 | Symlink or missing file | FAIL |
| D-R05-T08 | Unresolved ancestry | FAIL |
| D-R05-T09 | Inventory failure | FAIL |
| D-R05-T10 | Device identity changes | FAIL |

All tests pending. Test 10 applies to repeated overall device guards. Swap gate PASS alone never authorizes formatting. No current VM changes. Race between final check and write remains; exclusive maintenance required. D.13 partition guard also requires review for consistent swap policy before clean rebuild.

### E.7.3 User acceptance — 2026-12-03

User accepted E.7.2 and associated register updates. D-R05 remains OPEN; D.13 consistency review and runtime tests pending.

### E.8 Persistent kernel module configuration — AWX-012C.3.5.5

REVIEW ONLY — future authorized clean rebuild, not current AWX. E.3 and E.5 establish current runtime and named persistent file evidence. Historical AWX-005C loaded overlay and br_netfilter and configured /etc/modules-load.d/99-awx-k3s.conf. The following reconstructed procedure is not historical stdout. Require exclusive maintenance, independently confirmed pre-K3s state and accepted swap disable. Refuse existing destination rather than overwrite it; an existing file requires separate review. No firewall changes, sysctl changes, reboot or module unloading.

```bash
(
# Stop on errors and always emit a final step marker.
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.5.5 future kernel modules | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.5.5 future kernel modules | ubuntu-awx-01 ===\n'

# Named assertions stop on the first failed prerequisite or postcondition.
require() {
    local description="$1"
    shift
    if "$@"; then printf '%s: PASS\n' "$description"
    else printf '%s: FAIL\n' "$description"; exit 1; fi
}

# Scope changes to the expected new Ubuntu VM and one configuration file.
target=/etc/modules-load.d/99-awx-k3s.conf
guard() {
    local active_swap
    require 'Root privilege' test "$(id -u)" = 0
    require 'Target hostname' test "$(hostname -s)" = ubuntu-awx-01
    require 'Ubuntu release' grep -Fxq 'VERSION_ID="24.04"' /etc/os-release
    require 'K3s binary absent' test ! -e /usr/local/bin/k3s
    active_swap=$(swapon --noheadings --raw --output NAME)
    require 'No active swap' test -z "$active_swap"
    require 'Configuration directory exists' test -d /etc/modules-load.d
    require 'Configuration directory not symlink' test ! -L /etc/modules-load.d
    require 'Destination absent' test ! -e "$target"
    require 'Destination not symlink' test ! -L "$target"
    # Dry-run module resolution; actual loading is verified separately.
    require 'Overlay module resolvable' modprobe --dry-run overlay
    require 'Bridge module resolvable' modprobe --dry-run br_netfilter
}

# Require explicit approval and repeat prerequisites before changing state.
guard
read -r -p 'Type CONFIGURE-AWX-MODULES to authorize: ' approval
require 'Explicit authorization' test "$approval" = CONFIGURE-AWX-MODULES
guard

# Load modules now; do not unload on failure because dependencies may exist.
require 'Load overlay' modprobe overlay
require 'Load br_netfilter' modprobe br_netfilter
require 'Overlay runtime present' test -d /sys/module/overlay
require 'Bridge runtime present' test -d /sys/module/br_netfilter

# Stage the exact persistent configuration with root ownership and mode 0644.
# No original file exists to back up. Preserve the candidate on failure.
candidate=$(mktemp /etc/modules-load.d/.awx-k3s.XXXXXXXX)
printf '%s\n' overlay br_netfilter > "$candidate"
chown root:root "$candidate"
chmod 0644 "$candidate"
require 'Candidate content' cmp -s "$candidate" <(printf '%s\n' overlay br_netfilter)
# Publish without overwriting an existing destination, even if it appeared late.
require 'Publish new configuration' ln -T "$candidate" "$target"
rm -- "$candidate"

# Independently verify persistent content, ownership and runtime state.
require 'Persistent regular file' test -f "$target"
require 'Persistent file not symlink' test ! -L "$target"
require 'Persistent content' cmp -s "$target" <(printf '%s\n' overlay br_netfilter)
require 'Persistent ownership and mode' test "$(stat -c '%u:%g:%a' "$target")" = 0:0:644
require 'Overlay still present' test -d /sys/module/overlay
require 'Bridge still present' test -d /sys/module/br_netfilter
status=PASS
)
```

Expected: all assertions PASS; actual runtime untested. No syntax test claimed. Binary absence alone does not establish no workloads; external pre-K3s check mandatory. Audit effective modules-load configuration, modprobe overrides/blacklists and boot service results during rebuild; named file verification alone does not prove reboot persistence. On failure stop dependent steps, preserve evidence and any candidate, inspect partially loaded modules or published file; no automatic rollback. Proposed E-R05: positive clean configuration, reject existing file/symlink, wrong host, active swap, missing module, publication failure; verify reboot in E.10 (planned). Register at C.3.5.8. No current VM changes.

### E.8.1 User acceptance — 2026-12-03

User accepted E.8 and explanation of staged configuration creation. Runtime tests pending.

### E.9 Persistent sysctl configuration — AWX-012C.3.5.6

REVIEW ONLY — future authorized clean rebuild. Historical AWX-005C configured the two parameters below; E.3/E.5 independently verify current runtime and persistent values. Reconstructed procedure, not historical command transcript. Require exclusive maintenance, accepted module configuration and independently confirmed pre-K3s state. Refuse existing destination; review effective sysctl configuration for conflicting assignments before authorization. No firewall changes or reboot.

```bash
(
# Stop on failure and always report the step outcome.
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.5.6 future sysctl configuration | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.5.6 future sysctl configuration | ubuntu-awx-01 ===\n'

# Named assertions terminate the procedure on a failed condition.
require() {
    local description="$1"
    shift
    if "$@"; then printf '%s: PASS\n' "$description"
    else printf '%s: FAIL\n' "$description"; exit 1; fi
}
# Define exact desired content and destination.
target=/etc/sysctl.d/99-awx-k3s.conf
desired() {
    printf '%s\n' 'net.ipv4.ip_forward = 1' 'net.bridge.bridge-nf-call-iptables = 1'
}
# Verify the target and dependencies before changing kernel settings.
guard() {
    local active_swap
    require 'Root privilege' test "$(id -u)" = 0
    require 'Target hostname' test "$(hostname -s)" = ubuntu-awx-01
    require 'Ubuntu release' grep -Fxq 'VERSION_ID="24.04"' /etc/os-release
    require 'K3s binary absent' test ! -e /usr/local/bin/k3s
    active_swap=$(swapon --noheadings --raw --output NAME)
    require 'No active swap' test -z "$active_swap"
    require 'Overlay loaded' test -d /sys/module/overlay
    require 'Bridge netfilter loaded' test -d /sys/module/br_netfilter
    require 'Accepted persistent modules' cmp -s /etc/modules-load.d/99-awx-k3s.conf <(printf '%s\n' overlay br_netfilter)
    require 'Configuration directory exists' test -d /etc/sysctl.d
    require 'Configuration directory not symlink' test ! -L /etc/sysctl.d
    require 'Destination absent' test ! -e "$target"
    require 'Destination not symlink' test ! -L "$target"
    # Record current values for evidence and reviewed recovery.
    sysctl net.ipv4.ip_forward net.bridge.bridge-nf-call-iptables
}
guard
# Operator must review conflicting assignments and workload absence first.
read -r -p 'After prerequisite and override review, type CONFIGURE-AWX-SYSCTL: ' approval
require 'Explicit authorization' test "$approval" = CONFIGURE-AWX-SYSCTL
guard

# Stage and validate exact content with approved ownership and permissions.
candidate=$(mktemp /etc/sysctl.d/.awx-k3s.XXXXXXXX)
desired > "$candidate"
chown root:root "$candidate"
chmod 0644 "$candidate"
require 'Candidate content' cmp -s "$candidate" <(desired)
# Publish without overwriting any existing destination.
require 'Publish new configuration' ln -T "$candidate" "$target"
rm -- "$candidate"

# Apply only this configuration, not all system sysctl files.
require 'Apply AWX parameters' sysctl -p "$target"
# Verify runtime values independently of the persistent file.
forward=$(sysctl -n net.ipv4.ip_forward)
bridge=$(sysctl -n net.bridge.bridge-nf-call-iptables)
require 'IPv4 forwarding enabled' test "$forward" = 1
require 'Bridge iptables enabled' test "$bridge" = 1
require 'Persistent regular file' test -f "$target"
require 'Persistent file not symlink' test ! -L "$target"
require 'Persistent content' cmp -s "$target" <(desired)
require 'Persistent ownership and mode' test "$(stat -c '%u:%g:%a' "$target")" = 0:0:644
# Mark success only after runtime and persistent checks pass.
status=PASS
)
```

Expected PASS; syntax and runtime untested. Changing IPv4 forwarding can reset other IPv4 configuration defaults; review network baseline and verify network connectivity after application. Effective boot precedence and conflicting assignments require independent review, including systemd-sysctl and any other startup mechanisms. Binary absence is not exhaustive workload detection. If publication or application fails, stop dependent steps, preserve evidence and inspect persistent file and both runtime values; partial application is possible. No automatic rollback or reboot. Proposed E-R06 tests: clean positive, wrong host, active swap, missing module or persistent module configuration, existing file/symlink, publication failure, sysctl application failure, incorrect runtime or file metadata, conflicting override and reboot persistence. Register at C.3.5.8. No current VM changes.

### E.9.1 User acceptance — 2026-12-03

User accepted E.9. Runtime validation remains pending.

### E.10 Reboot persistence verification — AWX-012C.3.5.7

REVIEW ONLY. Future authorized clean rebuild, after E.6/E.8/E.9 and before K3s. Reuse accepted D.16 storage collector before and after the same separately authorized reboot. Historical AWX-005D.2 verified reboot prerequisites; E.3/E.5 provide current operational evidence, not a new controlled reboot. Capture complete outputs externally. No reboot command in either collector. Run as deploy with authorized SSH access; confirm exclusive maintenance and pre-K3s state externally.

```bash
(
# Read-only collector: stop on error and report final outcome.
set -euo pipefail
status=FAIL
trap 'printf "=== END AWX-012C.3.5.7 prerequisite persistence collector | ubuntu-awx-01 | %s ===\n" "$status"' EXIT
printf '=== BEGIN AWX-012C.3.5.7 prerequisite persistence collector | ubuntu-awx-01 ===\n'
# Named assertions fail closed; no remediation is performed.
require() {
    local description="$1"
    shift
    if "$@"; then printf '%s: PASS\n' "$description"
    else printf '%s: FAIL\n' "$description"; exit 1; fi
}
require 'Target hostname' test "$(hostname -s)" = ubuntu-awx-01
require 'Execution user' test "$(id -un)" = deploy
require 'Ubuntu release' grep -Fxq 'VERSION_ID="24.04"' /etc/os-release
require 'K3s binary absent' test ! -e /usr/local/bin/k3s
# Identify evidence phase and actual boot instance.
read -r -p 'Phase (before or after): ' phase
require 'Valid phase' bash -c '[[ "$1" == before || "$1" == after ]]' _ "$phase"
printf 'Phase: %s\n' "$phase"
printf 'Boot ID: '; cat /proc/sys/kernel/random/boot_id
date -Is
# Verify runtime and persistent swap independently.
active=$(swapon --noheadings --raw --output NAME)
entries=$(awk '$1 !~ /^#/ && $3=="swap" {print}' /etc/fstab)
require 'No active swap' test -z "$active"
require 'No active fstab swap entries' test -z "$entries"
require 'Swap file preserved' test -f /swap.img
require 'Swap file not symlink' test ! -L /swap.img
require 'Swap file owner and mode' test "$(stat -c '%u:%a' /swap.img)" = 0:600
# Check loaded modules and exact accepted persistent file.
modules=/etc/modules-load.d/99-awx-k3s.conf
settings=/etc/sysctl.d/99-awx-k3s.conf
require 'Overlay loaded' test -d /sys/module/overlay
require 'Bridge netfilter loaded' test -d /sys/module/br_netfilter
require 'Module configuration content' cmp -s "$modules" <(printf '%s\n' overlay br_netfilter)
require 'Sysctl configuration content' cmp -s "$settings" <(printf '%s\n' 'net.ipv4.ip_forward = 1' 'net.bridge.bridge-nf-call-iptables = 1')
for file in "$modules" "$settings"; do
    require "Regular file $file" test -f "$file"
    require "Not symlink $file" test ! -L "$file"
    require "Ownership and mode $file" test "$(stat -c '%u:%g:%a' "$file")" = 0:0:644
done
# Read actual effective kernel parameters rather than assuming file application.
forward=$(sysctl -n net.ipv4.ip_forward)
bridge=$(sysctl -n net.bridge.bridge-nf-call-iptables)
require 'IPv4 forwarding' test "$forward" = 1
require 'Bridge iptables' test "$bridge" = 1
# Check network baseline; external SSH and connectivity checks remain required.
addresses=$(ip -4 -o addr show dev eth0)
routes=$(ip -4 route show default)
require 'IPv4 address' grep -Eq ' inet 172\.16\.0\.17/24 ' <<< "$addresses"
require 'Default route' grep -Eq '^default via 172\.16\.0\.1 dev eth0( |$)' <<< "$routes"
printf '%s\n' "$addresses" "$routes"
# Capture configuration fingerprints and startup service evidence.
sha256sum /etc/fstab "$modules" "$settings"
for unit in systemd-modules-load.service systemd-sysctl.service; do
    require "Startup service successful $unit" test "$(systemctl show "$unit" -p Result --value)" = success
    systemctl show "$unit" -p ActiveState -p SubState -p Result -p ExecMainStatus -p ExecMainStartTimestamp
done
# PASS applies only to this individual collector, not the cross-boot gate.
status=PASS
)
```

Acceptance: both E.10 and D.16 collectors PASS before and after; changed boot ID across phases and matching boot IDs between collectors in each phase; identical configuration hashes and accepted storage identifiers; external evidence of separately authorized reboot, successful SSH reconnect, expected network connectivity and no manual remediation or mount/module/sysctl intervention. Review privileged boot journal, effective module/sysctl overrides and swap units separately; service Result alone does not prove execution in current boot. If reconnect fails inspect console and record FAIL, do not remediate before evidence capture. No automatic rollback. Proposed E-R04 covers cross-boot comparison, no intervention and negative tests (unchanged boot ID, changed hashes, missing mount/module, active swap, incorrect sysctl, failed connectivity/service); E-R05/E-R06 depend on this evidence. Automated comparison and syntax/runtime validation deferred. No current VM changes.

### E.10.1 User acceptance — 2026-12-03

User accepted E.10 as a documented procedure only, retaining all outstanding validation requirements, and authorized proceeding with C.3.5.8. No reboot or current VM changes authorized.

### E.11 Cumulative register updates — AWX-012C.3.5.8

Updated [Clean-Rebuild Validation Register](../../verification/Clean-Rebuild-Validation-Register.md) with E-R01–E-R06 (28 cumulative OPEN requirements), 48 proposed pending Appendix E tests, and D-R05 sequencing disposition (still OPEN; ten existing tests pending, D.13 consistency review required). Updated [Lessons Learned](../Lessons-Learned.md) with E-L01–E-L07 (24 cumulative lessons). Register commits: dd0c14a0c3df19e29384daaf2038124738daea86 and a25515aca2386188658514f672801c2f6d56a81d. Operational E.5 PASS 21/21 retained; no reconstructed script syntax or runtime validation claimed. External memory/workload gates, effective override audit, privileged boot journal review and automated cross-boot comparison remain pending. Documentation acceptance and final Appendix E review pending. No infrastructure changes.

### E.11.1 User acceptance — 2026-12-03

User accepted C.3.5.8 cumulative registers, test matrix, lessons and outstanding requirements; authorized final review.

### E.12 Final Appendix E review — AWX-012C.3.5.9 — 2026-12-03

Documentation review only. Eight preceding steps documented; E.5 historical operational PASS 21/21 retained. Seven Bash blocks inspected for comments and BEGIN/END markers (7/7); comment completeness not established, especially E.2/E.4; E-R03 remains OPEN. Central registers verified by retrieval: 28 requirements, 24 lessons, 48 pending Appendix E tests; D-R05 ten tests also pending. No syntax/runtime tests performed. D.13 guard only checks direct block swap identity and does not reject unexpected file-backed or unresolved swap; reconcile with E.7.2 narrow allowlist before any destructive rebuild, under D-R03/D-R05. E-R01 current operational collector assumes already-disabled swap and configured modules/sysctl; split fresh preflight from postconfiguration verification before automation to avoid dependency inversion with E-R02. D-R07/D-R08 and E-R04 coordinate shared reboot evidence; no circular execution gate intended. Current State Index introductory state remains stale; reconcile at C.3.11 or earlier approved update. Register initial scope wording is historical; cumulative additions extend through E. All open items retained. Documentation review complete with findings; recommend documentation-only acceptance, not executable rebuild acceptance. Next proposed C.3.6 K3s installation documentation, subject to user acceptance. No infrastructure changes.

### E.12.1 Final user acceptance — 2026-12-03

User accepted AWX-012C.3.5.9 and Appendix E within documentation-only scope, including both review findings and all outstanding requirements. 28 open requirements, 24 lessons, 48 Appendix E tests and ten D-R05 tests retained. Authorized Appendix F planning only. No infrastructure changes.

## Appendix F — K3s installation and configuration

### F.1 Proposed plan — AWX-012C.3.6 — 2026-12-03

Awaiting user acceptance of plan. Sources: [Current State Index](../current-state-index.md) AWX-006A–D, E/F, R and AWX-011B.13B.4; [Configuration Baseline](../configuration/AWX-Configuration-Baseline.md) section 5. Historical baseline: single-node ubuntu-awx-01, 172.16.0.17, K3s v1.37.2+k3s1, containerd 2.3.7-k3s1, server flags --disable traefik --disable servicelb --node-ip 172.16.0.17 --write-kubeconfig-mode 600. Historical installer reported checksum verification; exact installer bytes and independent provenance not established. AWX-006B version retrieval falsely passed; corrected B.1 validated redirect tag. AWX-006C service active but node absent; D subsequently Ready without remediation. Preserve both failures/partial results. Historical drop-in /etc/systemd/system/k3s.service.d/10-require-awx-postgresql-mount.conf contains [Unit] and RequiresMountsFor=/var/lib/awx-postgresql. This does not independently verify filesystem identity or continuous mount health.

| Step | Proposed scope | Classification |
|---|---|---|
| C.3.6.1 | Historical evidence and configuration reconciliation | Documentation |
| C.3.6.2 | Current K3s inventory, sanitized local-only collection | Read-only, separate approval |
| C.3.6.3 | Independent operational verification, explicit local API target | Read-only, separate approval |
| C.3.6.4 | Pinned version, installer and binary provenance policy | Review only |
| C.3.6.5 | Fresh preflight and guarded installation, no automatic start before storage gate | Review only |
| C.3.6.6 | Systemd mount dependency, verified filesystem identity and startup procedure | Review only |
| C.3.6.7 | Bounded API/node/system workload readiness and network verification | Review only |
| C.3.6.8 | Restart persistence and missing/wrong storage negative tests on disposable VM | Review only |
| C.3.6.9 | Cumulative registers, including D-R11 and prior failures | Documentation |
| C.3.6.10 | Final review and acceptance | Documentation |

No current K3s reinstall, restart, upgrade, firewall change, storage detach or mutation authorized. Protect existing AWX and reference/target clusters. Do not publish tokens, kubeconfig, private keys, unfiltered service environment or logs. Use explicit local kubeconfig/API and verified target identity. Historical version is not a recommendation to deploy without compatibility and security review. Separate service-active from node/API readiness. Preserve default local-path; detailed PV/SC and AWX deployment are outside this proposed section. Carry E-F01/E-F02 and all open gates forward; reconcile Current State Index at C.3.11 or earlier approved update. All future scripts require comments, BEGIN/END markers, named gates and failure evidence. No new live verification or runtime tests performed. Next C.3.6.1 only after plan acceptance.

### F.1.1 Architecture scope correction — 2026-12-03

ARCH-AWX-001: This entire AWX installation runbook is a repeatable manual administrator-executed deployment and recovery procedure, independent of Ansible and AWX. Bash/PowerShell scripts may automate individual operations and verification, not AWX-managed orchestration. Earlier references to future automation of AWX installation mean script-based checks only; proposed AWX installation Ansible roles withdrawn. All Appendix F ten steps retained with this corrected scope; clean rebuild tests manually initiated on authorized disposable test VM, not current AWX. All accepted evidence and open requirements retained. See [overall architecture](../architecture/SecureHeadway-Infrastructure-Architecture.md) and [target architecture](../architecture/Ansible-Target-Infrastructure-Architecture.md). Appendix F planning acceptance remains pending; no execution authorized.

### F.1.2 Development applicability policy — 2026-12-03

Apply approved [ARCH-ENV-001](../architecture/SecureHeadway-Infrastructure-Architecture.md#arch-env-001--development-environment-and-configuration-flexibility-2026-12-03) across this manual runbook. Favor simple, repeatable deployment and diagnostic access; no additional host firewall, restrictive SSH, production HA or compliance by default. Review existing and future requirements for development necessity, distinguishing functional prerequisites, safety and data protection from optional production hardening. Retain existing scripts and evidence; any change to a gate or procedure requires explicit review and acceptance before execution. No current controls removed, no requirement waived. Appendix F remains pending acceptance; next C.3.6.1 only after authorization.

### F.1.3 User acceptance of corrected Appendix F plan — 2026-12-03

User stated: “Appendix F is acceptable”. Corrected F.1 plan, F.1.1 manual AWX scope and F.1.2 development applicability policy accepted for planning purposes. Next step AWX-012C.3.6.1 historical evidence and configuration reconciliation (documentation only). No live execution, reinstall, restart, configuration change or destructive test authorized. Separate architecture review acceptance is not inferred. Existing open requirements and applicability review retained; separate approval required for subsequent read-only or modifying procedures.

### F.2 Historical evidence and configuration reconciliation — AWX-012C.3.6.1 — 2026-12-03

```text
=== BEGIN AWX-012C.3.6.1: Historical Evidence and Configuration Reconciliation ===
Target: ubuntu-awx-01 (172.16.0.17)
Scope: repository documentation only; no guest commands executed
```

User authorized this step applying ARCH-ENV-001. Sources retrieved from main: Current State Index blob ceb8dce0eb88219c75202303d145aae93adeb19e (AWX-006A–U, AWX-007A, AWX-011B.13B.4); Configuration Baseline blob 254fbe02a26d5fd4cf124debbcdf9be31952e57f sections 5–6; runbook pre-update blob a35808ed868a0605dfe2a66beffc3e5f8ff47656; Implementation Approach and validation register (register blob 518f15fe812e9072a25c964b9d0f196da351d21c). Historical evidence, not new observations.

| Evidence | Recorded result and reconciliation |
|---|---|
| AWX-006A | PASS read-only: eth0 .17/24, checked ports free, no listed runtime executables, UFW inactive, DNS resolution only |
| AWX-006B/B.1 | Partial PASS then corrected PASS: HTTPS 200, stable channel redirected to HTML; validated effective release URL tag v1.37.2+k3s1 |
| AWX-006C/D | Partial PASS then PASS: installer reported checksum verified, installed binary/symlinks, enabled/started service; initially no nodes; later /readyz ok, one Ready node without remediation |
| AWX-006E/F | PASS default local-path inventory, dedicated ext4 mount; initial separate dynamic provisioner proposal superseded by static PV decision I/P/T/U |
| AWX-006Q/R | Inspection PASS then drop-in creation/syntax PASS; dependency initially absent, created but not activated until S |
| AWX-006S/S.1 | Partial PASS then corrected PASS: daemon-reload activated dependency; escaped unit assertion failed; corrected inspection confirmed dependency, mount UUID and node readiness; no restart |
| AWX-011B.13B.4 | Dec 2 historical 18/18 backend PASS: active/enabled, Ready, mount/dependency, bound PV/PVC, SQL/API and AWX readiness; not fresh job or fingerprint proof |

Recorded configuration: Ubuntu 24.04.5 LTS, single control plane ubuntu-awx-01 .17/24, K3s v1.37.2+k3s1 (f6973cb8), Go 1.26.10, containerd 2.3.7-k3s1, binary /usr/local/bin/k3s, kubectl/crictl/ctr symlinks, unit /etc/systemd/system/k3s.service, active/enabled. Historical server flags (006D/Q):
```text
--disable traefik
--disable servicelb
--node-ip 172.16.0.17
--write-kubeconfig-mode 600
```
CoreDNS, local-path-provisioner, metrics-server 1/1 Running; helm-install-gateway-api-crd Completed at 006D. Transient startup warnings recorded. Default local-path rancher.io/local-path, Delete, WaitForFirstConsumer, expansion false, /var/lib/rancher/k3s/storage; image rancher/local-path-provisioner:v0.0.37 at 006F. Preserve default addon. Dedicated ext4 /dev/sdb1 historically mounted rw at /var/lib/awx-postgresql, UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253 (historical only, discover new UUID on rebuild). Static nondefault awx-postgresql SC and 30Gi Retain local PV selected later; detailed storage procedure outside F. Drop-in /etc/systemd/system/k3s.service.d/10-require-awx-postgresql-mount.conf mode 0644:
```ini
[Unit]
RequiresMountsFor=/var/lib/awx-postgresql
```
RequiresMountsFor is startup dependency, not independent UUID verification or continuous mount monitoring. Retain is not backup. Historical installer auto-start preceded dependency creation; future clean installation must prevent automatic start until storage gate and dependency established (F.5/F.6 planned, not executed).

#### F.2.1 Findings and evidence gaps

- F-F01: 006B false PASS on HTML version response; corrected B.1. Require validated version and fail on malformed/empty response.
- F-F02: 006C active service but no nodes; corrected D without remediation. Require bounded local API/node/system workload readiness, not service state alone.
- F-F03: 006S escaped mount unit assertion failure; corrected S.1. Require reliable structured/normalized dependency checks and preserve partial results.
- F-F04: exact original installer invocation, script bytes, checksum value and independent provenance not recovered in reviewed records. Installer-reported checksum is historical evidence only. Reconstruct and label replacement at C.3.6.4–5; verify trusted release and compatibility proportionate to development use. No version upgrade implied.
- F-F05: original install auto-start before mount dependency; future guarded sequencing required. D-R11 remains OPEN; missing/wrong mount negative tests on authorized disposable VM only.
- F-F06: current effective unit/options, binary identity, kubeconfig metadata, CNI/network configuration and current system workload state not established by this review. Do not assume Flannel or actual kubeconfig mode from defaults/flags. Collect sanitized allowlisted fields at C.3.6.2 and independently verify at C.3.6.3, explicit local API and target identity; no token, kubeconfig contents, private keys, raw service environment or unfiltered logs.

Historical commands explicitly recorded include ss -tulnp, getent ahostsv4, systemctl is-active k3s, k3s --version, sudo k3s kubectl get nodes -o wide, sudo systemd-analyze verify k3s.service, systemctl daemon-reload, systemctl show k3s and systemctl list-dependencies k3s.service --all --plain. These are evidence references, not a runnable sequence; no command executed in this step.

#### F.2.2 ARCH-ENV-001 applicability proposals

| Area | Proposed classification | Rationale |
|---|---|---|
| Target identity, explicit local API, required ports and functional network | REQUIRED | Protect other clusters and establish functionality |
| Approved version, basic trusted download/checksum and compatibility review | REQUIRED | Repeatable reliable installation; no enterprise supply-chain program required |
| Active/enabled, API/node/system readiness | REQUIRED | AWX functional prerequisite |
| Correct dedicated filesystem, startup dependency, guarded install and bounded restart/missing/wrong-storage tests | REQUIRED | Prevent persistent data loss; D-R11 remains open |
| Kubeconfig credential protection and sanitized evidence | REQUIRED | Basic access and public repository safety |
| Default local-path preservation and approved disabled components | REQUIRED | Preserve approved simple architecture; changes require review |
| Additional host firewall, restrictive SSH or network policy | OPTIONAL | Only for approved development need; no changes by default |
| Continuous mount monitoring, extra alerting, detailed performance tuning | OPTIONAL | Diagnostic enhancements; not required for basic startup safety |
| HA control plane, enterprise compliance/audit and production hardening | PRODUCTION-SPECIFIC | Outside current scope unless explicit test objective |
| OPNsense integration | NOT APPLICABLE | Main LAN design excludes it |

These are proposed Appendix F applicability decisions for user review, not individual closure/reclassification of the 28 existing register requirements. E-F01/E-F02, D-R11 and all existing tests retained. C.3.6.9 will reconcile new findings into cumulative registers; no new requirement IDs assigned here. No production profile implementation or extra hardening authorized.

#### F.2.3 Outcome and continuation

Historical configuration reconciliation complete with findings; recorded settings agree across reviewed K3s sources. Exact original installer provenance and current runtime state unresolved. No live checks, script syntax/runtime tests, or clean rebuild executed. Documentation-only acceptance requested. Next C.3.6.2: present sanitized read-only inventory procedure for separate approval, no execution until approved. Preserve current AWX, PKI, reference/target clusters and database. Architecture review acceptance not inferred.

```text
Historical source reconciliation: PASS WITH FINDINGS
Current operational verification: NOT EXECUTED
Clean rebuild verification: NOT EXECUTED
Infrastructure changes: NONE
Existing validation requirements closed: NONE
=== END AWX-012C.3.6.1 ===
```

### F.2.4 User acceptance — 2026-12-03

User accepted C.3.6.1, F-F01–06, Appendix F applicability classifications and outstanding requirements; authorized preparation of C.3.6.2 only.

### F.3 Proposed read-only current K3s inventory — AWX-012C.3.6.2

Target ubuntu-awx-01, 172.16.0.17. Run as deploy with sudo access only after explicit approval. Collection PASS means commands completed, not configuration acceptance. Local API guard deliberately rejects non-loopback kubeconfig or unexpected node identity; stop and review rather than override. Output allowlisted; raw errors withheld. No files written by script, no service changes; sudo/API access may generate normal audit logs. Option indicators and default configuration source existence are not proof of effective configuration; CNI interface names are indicators only. UFW service state is not proof of firewall rules. Mount dependency string matching is preliminary, not independent verification. Review current output before publishing; no credentials or raw config. Script statically reviewed but not syntax/runtime tested. No execution authorized yet.

```bash
#!/usr/bin/env bash
# AWX-012C.3.6.2: read-only inventory; run as deploy with sudo access.
# No files written, no service changes, no raw configuration or credentials printed.
set -u
set -o pipefail
export LC_ALL=C
failures=0
finish() {
    rc=$?
    printf '\nCollection failures: %s\n' "$failures"
    if (( rc == 0 && failures == 0 )); then
        echo 'INVENTORY COLLECTION: PASS (not operational acceptance)'
    else
        echo 'INVENTORY COLLECTION: FAIL / INCOMPLETE'
    fi
    echo '=== END AWX-012C.3.6.2 ==='
}
trap finish EXIT
echo '=== BEGIN AWX-012C.3.6.2 ==='
echo 'Target: ubuntu-awx-01 (172.16.0.17)'
date -u +%FT%TZ
# Stop before privileged or Kubernetes queries if identity is wrong.
if [[ "$(hostname -s)" != ubuntu-awx-01 ]] ||
   ! ip -4 -o addr show dev eth0 | awk '{print $4}' | grep -Fxq '172.16.0.17/24'; then
    echo 'FAIL: target identity'; exit 1
fi
# Require tools; sudo authentication is interactive, not a configuration change.
for cmd in sudo timeout python3 ip findmnt systemctl stat sha256sum df; do
    command -v "$cmd" >/dev/null || { echo "FAIL: missing tool $cmd"; exit 1; }
done
sudo -v || exit 1
# Suppress raw stderr to avoid accidental credential disclosure. Report exit code.
collect() {
    local label="$1" rc
    shift
    printf '\n--- %s ---\n' "$label"
    if timeout 25s "$@" 2>/dev/null; then
        echo 'Collection: PASS'
    else
        rc=$?
        echo "Collection: FAIL (exit $rc; raw diagnostics withheld)"
        failures=$((failures+1))
    fi
}
collect 'OS' bash -c '. /etc/os-release; printf "%s\n" "$PRETTY_NAME"; uname -r'
collect 'LAN address' ip -4 -o addr show dev eth0
collect 'Default route' ip -4 route show default
collect 'K3s version' /usr/local/bin/k3s --version
collect 'Binary fingerprint' sudo -n sha256sum /usr/local/bin/k3s
collect 'Service metadata' systemctl show k3s.service -p ActiveState -p SubState -p UnitFileState -p FragmentPath -p DropInPaths -p RequiresMountsFor
# Only emit presence of known flags, not arbitrary ExecStart or environment values.
collect 'Approved option indicators' python3 -c '
import subprocess,re
s=subprocess.check_output(["systemctl","show","k3s.service","-p","ExecStart","--value"],text=True)
for flag,value in [("--disable","traefik"),("--disable","servicelb"),("--node-ip","172.16.0.17"),("--write-kubeconfig-mode","600")]:
    found=bool(re.search(r"(?:^|\s)"+re.escape(flag)+r"(?:=|\s+)"+re.escape(value)+r"(?=\s|;|$)",s))
    print(flag,value,"present" if found else "not detected")
print("ExecStart indicators only; not effective configuration proof")
'
# Inspect only existence of configuration sources, not contents.
collect 'Configuration source indicators' sudo -n python3 -c '
import os,glob
for p in ["/etc/rancher/k3s/config.yaml","/etc/systemd/system/k3s.service.env"]:
    print(p,"exists" if os.path.lexists(p) else "absent")
print("Default config drop-in count:",len(glob.glob("/etc/rancher/k3s/config.yaml.d/*.yaml")))
'
collect 'Dedicated mount' findmnt --mountpoint /var/lib/awx-postgresql -n -o TARGET,SOURCE,FSTYPE,UUID,OPTIONS
collect 'Disk capacity' df -h /var/lib/awx-postgresql
collect 'Mount dependency indicators' python3 -c '
import subprocess
unit=subprocess.check_output(["systemd-escape","--path","--suffix=mount","/var/lib/awx-postgresql"],text=True).strip()
for prop in ["Requires","After"]:
    v=subprocess.check_output(["systemctl","show","k3s.service","-p",prop,"--value"],text=True)
    print(prop, "contains mount unit" if unit in v or unit.replace(chr(92),chr(92)*2) in v else "not detected")
'
collect 'Kubeconfig metadata' sudo -n stat -Lc '%U:%G %a %F' /etc/rancher/k3s/k3s.yaml
# Validate the kubeconfig target locally before any API request. No raw config output.
# Reject nonlocal server, proxy, external auth helpers and TLS bypass.
if ! timeout 15s sudo -n /usr/local/bin/k3s kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml config view --minify -o json 2>/dev/null | python3 -c '
import json,sys
try:
    d=json.load(sys.stdin); c=d["clusters"]; u=d["users"]
    assert len(c)==1 and len(u)==1
    x=c[0]["cluster"]; y=u[0]["user"]
    assert x["server"]=="https://127.0.0.1:6443"
    assert not x.get("proxy-url") and not x.get("insecure-skip-tls-verify")
    assert not y.get("exec") and not y.get("auth-provider")
except Exception:
    sys.exit(1)
print("Local API configuration guard: PASS")
'; then
    echo 'FAIL: local API configuration guard'; exit 1
fi
# Explicit server and kubeconfig; clear proxy environment for local requests.
k=(sudo -n env -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u http_proxy -u https_proxy -u all_proxy /usr/local/bin/k3s kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml --server=https://127.0.0.1:6443 --request-timeout=15s)
# Require the local API to identify the expected sole node before other queries.
if ! timeout 25s "${k[@]}" get nodes -o json 2>/dev/null | python3 -c '
import json,sys
try:
    n=json.load(sys.stdin)["items"]
    assert len(n)==1 and n[0]["metadata"]["name"]=="ubuntu-awx-01"
    assert any(a["type"]=="InternalIP" and a["address"]=="172.16.0.17" for a in n[0]["status"]["addresses"])
except Exception:
    sys.exit(1)
print("Local node identity: PASS")
'; then
    echo 'FAIL: local node identity'; exit 1
fi
collect 'API readiness response' "${k[@]}" get --raw=/readyz
collect 'Node inventory' "${k[@]}" get nodes -o wide
collect 'Pod CIDR' "${k[@]}" get node ubuntu-awx-01 -o 'jsonpath={.spec.podCIDRs}{"\n"}'
collect 'System pods' "${k[@]}" -n kube-system get pods
collect 'Storage classes' "${k[@]}" get storageclass
# Interface names only: indicators, not definitive CNI identification.
collect 'Network interface indicators' ip -brief link show
# Firewall state is informational; absence is not failure.
if command -v ufw >/dev/null; then
    collect 'UFW service state (informational)' systemctl show ufw.service -p ActiveState -p UnitFileState
else
    echo 'UFW executable absent (informational)'
fi
(( failures == 0 ))
```

Expected: BEGIN/END, target guard, collection status per group, zero failures for complete collection. Nonzero exit on failed identity/API guard or incomplete collection; no automatic remediation. C.3.6.3 independent verification follows acceptance of actual inventory. All 28 existing requirements retained.

### F.3.1 User execution approval — 2026-12-03

User accepted proposed C.3.6.2 read-only inventory and limitations and requested complete execution script with syntax check. Execution copy retains F.3 collector logic, with expanded formatting/comments and an in-memory subshell wrapper: SCRIPT=$(cat <<'AWX_INVENTORY_SCRIPT' ...), bash -n <<< "$SCRIPT" before bash -c "$SCRIPT", capture exit status, wrapper BEGIN/END and nonzero failure return. No temporary file required; interactive sudo retains terminal stdin. Syntax check on guest pending; Bash syntax check does not validate embedded Python or runtime behavior. No actual execution evidence yet. Review output for sensitive information before sharing. No modifications authorized.

### F.3.2 Actual inventory and review — AWX-012C.3.6.2 — 2026-12-03

User-executed evidence at 2026-12-03T22:30:59Z, target ubuntu-awx-01 (172.16.0.17), deploy. Normalized evidence below (sudo prompt omitted; ephemeral veth MACs omitted, no credentials). Bash syntax PASS, local API configuration guard PASS, local node identity PASS, all 18 collection groups PASS, failures 0, inventory exit 0, wrapper PASS. Collection success only, independent operational acceptance pending.

```text
=== BEGIN AWX-012C.3.6.2 EXECUTION WRAPPER ===
PASS: Bash syntax validation
=== BEGIN AWX-012C.3.6.2 ===
Target: ubuntu-awx-01 (172.16.0.17)
2026-12-03T22:30:59Z
OS: Ubuntu 24.04.5 LTS; 6.8.0-151-generic
LAN: eth0 172.16.0.17/24; default via 172.16.0.1 dev eth0 proto static
K3s: v1.37.2+k3s1 (f6973cb8); go1.26.10
SHA256: 265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda  /usr/local/bin/k3s
RequiresMountsFor=/var/lib/awx-postgresql
ActiveState=active
SubState=running
FragmentPath=/etc/systemd/system/k3s.service
DropInPaths=/etc/systemd/system/k3s.service.d/10-require-awx-postgresql-mount.conf
UnitFileState=enabled
--disable traefik present
--disable servicelb present
--node-ip 172.16.0.17 present
--write-kubeconfig-mode 600 present
/etc/rancher/k3s/config.yaml absent
/etc/systemd/system/k3s.service.env exists
Default config drop-in count: 0
/var/lib/awx-postgresql /dev/sdb1 ext4 532571bf-d66d-4b59-8d99-2bdaca4e3253 rw,relatime
/dev/sdb1 40G 79M 37G 1% /var/lib/awx-postgresql
Requires contains mount unit
After contains mount unit
Kubeconfig: root:root 600 regular file
Local API configuration guard: PASS
Local node identity: PASS
API readiness: ok
Node: ubuntu-awx-01 Ready control-plane 10d v1.37.2+k3s1 172.16.0.17 <none> Ubuntu 24.04.5 LTS 6.8.0-151-generic (amd64) containerd://2.3.7-k3s1
Pod CIDR: ["10.42.0.0/24"]
coredns-577d995dff-mkhkc 1/1 Running 6 (9h ago) 10d
helm-install-gateway-api-crd-prrvv 0/1 Completed 0 10d
local-path-provisioner-56c6584955-bcx2s 1/1 Running 6 (9h ago) 10d
metrics-server-778c4649b4-5n5bm 1/1 Running 6 (9h ago) 10d
awx-postgresql kubernetes.io/no-provisioner Retain WaitForFirstConsumer false 10d
local-path (default) rancher.io/local-path Delete WaitForFirstConsumer false 10d
Interfaces: lo UNKNOWN; eth0 UP MAC 00:15:5d:28:40:14; flannel.1 UNKNOWN; cni0 UP; seven veth interfaces UP
UFW service: ActiveState=active; UnitFileState=enabled
Collection failures: 0
INVENTORY COLLECTION: PASS (not operational acceptance)
=== END AWX-012C.3.6.2 ===
Inventory script exit code: 0
EXECUTION WRAPPER: PASS
=== END AWX-012C.3.6.2 EXECUTION WRAPPER ===
```

Review: historical version/build/runtime, network identity, service, approved flag indicators, mount UUID, dependency indicators and StorageClasses agree. Kubeconfig actual mode 600 root:root. Binary fingerprint observed, not trusted release comparison. flannel.1/cni0 suggest Flannel; exact CNI/backend not proven. Environment file exists; contents not collected; effective options not fully proven. Three system workloads ready, completed job expected; restart causes unknown. Capacity informational, no quota/threshold proof. PV/PVC, AWX app and SQL not queried in this inventory. No fresh reboot or clean rebuild.

F-F07 (new observation): UFW systemd service active/enabled differs from historical inactive UFW record (006A); service state alone does not establish actual firewall enforcement or when/why changed. Under accepted ARCH-ENV-001 informational, not failure, no automatic disable/enable. Propose read-only effective UFW status review in C.3.6.3 with sanitized output and separate approval; no rule changes. Preserve historical evidence and reconcile cumulative register at C.3.6.9. Existing six findings and 28 OPEN requirements retained.

Inventory review PASS with observation; user acceptance pending. Next C.3.6.3 prepare independent verification for review only after acceptance. No configuration changes or remediation reported. Bash syntax and one operational inventory execution now demonstrated; embedded Python exercised on this path, negative paths and clean rebuild not tested.

### F.3.3 User acceptance — 2026-12-03

User accepted C.3.6.2 actual results, documentation, F-F07 informational classification and all outstanding requirements; authorized C.3.6.3 preparation only.

### F.4 Proposed independent operational verification — AWX-012C.3.6.3

**SUPERSEDED — DO NOT EXECUTE R01.** Use F.4.15 R02 only within its accepted existing-VM scope and with separate execution authorization.

**FAILED — DO NOT EXECUTE (R01).** V08 failed; full replacement R02 pending. See section 0.2 and F.4.2.

Read-only on ubuntu-awx-01 as deploy. 17 named required checks on complete path; target, kubeconfig and local node guards stop dependent queries. Existing version/runtime/hash comparisons are current baseline checks, not trusted provenance or future pin approval. Running argv indicators are stronger than unit text but do not resolve environment/config precedence; process argv may be rewritten, causing false negative. Exact dependency token normalization proposed; runtime not tested. Deployment availability checks do not independently prove DNS/metrics functionality. UFW status only (rules withheld), informational. No PV/PVC or AWX application checks, no fresh restart or negative storage tests. No changes authorized. Script requires Bash syntax check before execution; embedded Python and runtime not tested. Any failed required check blocks acceptance, review before remediation. No full effective configuration or CNI verification claimed.

```bash
#!/usr/bin/env bash
# Independent read-only verification of existing AWX K3s, not clean rebuild.
# Run as deploy; sudo reads privileged metadata and local API only.
set -u
set -o pipefail
export LC_ALL=C
pass=0; fail=0
finish() {
    rc=$?
    printf 'Required PASS: %s; FAIL: %s; exit: %s\n' "$pass" "$fail" "$rc"
    if (( rc == 0 && fail == 0 )); then echo 'OPERATIONAL CHECKS: PASS (limited scope)'; else echo 'OPERATIONAL CHECKS: FAIL / BLOCKED'; fi
    echo '=== END AWX-012C.3.6.3 ==='
}
trap finish EXIT
echo '=== BEGIN AWX-012C.3.6.3 ==='
echo 'Target: ubuntu-awx-01 (172.16.0.17)'
date -u +%FT%TZ
# Named checks suppress raw output; guard failures stop dependent queries.
check() {
    local name="$1"; shift
    if timeout 30s "$@" >/dev/null 2>&1; then
        echo "PASS: $name"; pass=$((pass+1)); return 0
    else
        echo "FAIL: $name"; fail=$((fail+1)); return 1
    fi
}
check 'Target hostname and LAN address' bash -o pipefail -c '
[[ "$(hostname -s)" == ubuntu-awx-01 ]] &&
ip -4 -o addr show dev eth0 | awk "{print \$4}" | grep -Fxq 172.16.0.17/24
' || exit 1
sudo -v || { echo 'BLOCKED: sudo authentication'; exit 1; }
# Compare current state to accepted existing-VM baseline, not future release choice.
check 'Ubuntu release' bash -c '. /etc/os-release; [[ "$ID" == ubuntu && "$VERSION_ID" == 24.04 ]]'
check 'LAN default route' bash -o pipefail -c 'ip -4 route show default | grep -Eq "^default via 172\.16\.0\.1 dev eth0( |$)"'
check 'K3s version' bash -o pipefail -c '/usr/local/bin/k3s --version | grep -Eq "^k3s version v1\.37\.2\+k3s1 "'
check 'Binary matches accepted observed fingerprint' bash -o pipefail -c 'sudo -n sha256sum /usr/local/bin/k3s | grep -Eq "^265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda "'
check 'Service active' systemctl is-active --quiet k3s.service
check 'Service enabled' bash -c '[[ "$(systemctl is-enabled k3s.service)" == enabled ]]'
# Inspect running process argv without emitting it. Flags must be present and unambiguous.
check 'Running server approved flag indicators' sudo -n python3 -c '
import subprocess, pathlib
pid=int(subprocess.check_output(["systemctl","show","k3s.service","-p","MainPID","--value"]))
assert pid>0
a=pathlib.Path("/proc/%d/cmdline"%pid).read_bytes().decode().rstrip("\0").split("\0")
def values(flag):
    return [x.split("=",1)[1] if x.startswith(flag+"=") else a[i+1] for i,x in enumerate(a) if x==flag or x.startswith(flag+"=")]
assert set(values("--disable")) >= {"traefik","servicelb"}
assert values("--node-ip")==["172.16.0.17"]
assert values("--write-kubeconfig-mode")==["600"]
'
# Verify mount identity independently of the dependency declaration.
check 'Dedicated ext4 UUID and read-write mount' python3 -c '
import subprocess,json
d=json.loads(subprocess.check_output(["findmnt","--json","--mountpoint","/var/lib/awx-postgresql","-o","TARGET,SOURCE,FSTYPE,UUID,OPTIONS"]))
m=d["filesystems"]; assert len(m)==1
x=m[0]; assert x["target"]=="/var/lib/awx-postgresql" and x["fstype"]=="ext4"
assert x["uuid"]=="532571bf-d66d-4b59-8d99-2bdaca4e3253" and "rw" in x["options"].split(",")
root=subprocess.check_output(["findmnt","-n","-o","UUID","--mountpoint","/"],text=True).strip()
assert root and root!=x["uuid"]
'
check 'Effective RequiresMountsFor and exact dependency tokens' python3 -c '
import subprocess
def prop(p): return subprocess.check_output(["systemctl","show","k3s.service","-p",p,"--value"],text=True).strip()
u=subprocess.check_output(["systemd-escape","--path","--suffix=mount","/var/lib/awx-postgresql"],text=True).strip()
assert "/var/lib/awx-postgresql" in prop("RequiresMountsFor").split()
for p in ["Requires","After"]:
    tokens=[t.strip(chr(34)).replace(chr(92)*2,chr(92)) for t in prop(p).split()]
    assert u in tokens
assert subprocess.check_output(["systemctl","is-active",u],text=True).strip()=="active"
'
check 'Kubeconfig regular root-owned mode 600' sudo -n python3 -c '
import os,stat
s=os.lstat("/etc/rancher/k3s/k3s.yaml")
assert stat.S_ISREG(s.st_mode) and s.st_uid==0 and s.st_gid==0 and stat.S_IMODE(s.st_mode)==0o600
' || exit 1
# Local API guard: never emit kubeconfig, never use ambient context or proxy.
check 'Local kubeconfig endpoint and auth guard' sudo -n python3 -c '
import subprocess,json
d=json.loads(subprocess.check_output(["/usr/local/bin/k3s","kubectl","--kubeconfig=/etc/rancher/k3s/k3s.yaml","config","view","--minify","-o","json"]))
assert len(d["clusters"])==len(d["users"])==1
c=d["clusters"][0]["cluster"]; u=d["users"][0]["user"]
assert c["server"]=="https://127.0.0.1:6443" and not c.get("proxy-url") and not c.get("insecure-skip-tls-verify")
assert not u.get("exec") and not u.get("auth-provider")
' || exit 1
k=(sudo -n env -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u http_proxy -u https_proxy -u all_proxy /usr/local/bin/k3s kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml --server=https://127.0.0.1:6443 --request-timeout=15s)
# JSON assertions run in Python; only named results are emitted.
api_check() {
    local label="$1" code="$2"; shift 2
    if timeout 25s "${k[@]}" "$@" 2>/dev/null | python3 -c "$code" >/dev/null 2>&1; then
        echo "PASS: $label"; pass=$((pass+1)); return 0
    else
        echo "FAIL: $label"; fail=$((fail+1)); return 1
    fi
}
api_check 'Expected sole local node identity' '
import json,sys
n=json.load(sys.stdin)["items"]; assert len(n)==1
x=n[0]; assert x["metadata"]["name"]=="ubuntu-awx-01"
assert any(a["type"]=="InternalIP" and a["address"]=="172.16.0.17" for a in x["status"]["addresses"])
' get nodes -o json || exit 1
api_check 'API readyz returns ok' 'import sys; assert sys.stdin.read().strip()=="ok"' get --raw=/readyz
api_check 'Node Ready, control-plane, version and runtime' '
import json,sys
n=json.load(sys.stdin); s=n["status"]
assert "node-role.kubernetes.io/control-plane" in n["metadata"]["labels"]
assert any(c["type"]=="Ready" and c["status"]=="True" for c in s["conditions"])
assert s["nodeInfo"]["kubeletVersion"]=="v1.37.2+k3s1"
assert s["nodeInfo"]["containerRuntimeVersion"]=="containerd://2.3.7-k3s1"
' get node ubuntu-awx-01 -o json
api_check 'Required system deployments available' '
import json,sys
d={x["metadata"]["name"]:x for x in json.load(sys.stdin)["items"]}
for name in ["coredns","local-path-provisioner","metrics-server"]:
    x=d[name]; s=x["status"]; r=x["spec"].get("replicas",1)
    assert r>=1 and s.get("observedGeneration",0)>=x["metadata"]["generation"]
    assert s.get("readyReplicas",0)==r and s.get("availableReplicas",0)==r
' -n kube-system get deployments -o json
api_check 'Approved storage classes and sole default' '
import json,sys
d={x["metadata"]["name"]:x for x in json.load(sys.stdin)["items"]}
def default(x):
    a=x["metadata"].get("annotations",{})
    return any(a.get(k)=="true" for k in ["storageclass.kubernetes.io/is-default-class","storageclass.beta.kubernetes.io/is-default-class"])
assert [n for n,x in d.items() if default(x)]==["local-path"]
for n,p,r in [("local-path","rancher.io/local-path","Delete"),("awx-postgresql","kubernetes.io/no-provisioner","Retain")]:
    x=d[n]; assert x["provisioner"]==p and x["reclaimPolicy"]==r
    assert x["volumeBindingMode"]=="WaitForFirstConsumer" and not x.get("allowVolumeExpansion",False)
' get storageclass -o json
# Optional observations: no raw firewall rules or environment contents.
echo '--- Informational observations ---'
if command -v ufw >/dev/null; then
    if status=$(timeout 15s sudo -n ufw status verbose 2>/dev/null); then
        printf '%s\n' "$status" | awk '/^Status: (active|inactive)$/ {print; found=1} END {if(!found) print "UFW status: unrecognized"}'
    else echo 'UFW status: unavailable (informational)'; fi
else echo 'UFW absent (informational)'; fi
sudo -n python3 -c '
import os
print("K3s service environment file present:",os.path.exists("/etc/systemd/system/k3s.service.env"))
print("Default config file present:",os.path.exists("/etc/rancher/k3s/config.yaml"))
' 2>/dev/null || echo 'Configuration source indicators unavailable'
echo 'Effective environment/config precedence and CNI backend not established by these checks.'
(( fail == 0 ))
```

Await user review and explicit execution approval. Existing 28 open requirements retained.

### F.4.1 User execution approval — 2026-12-03

User accepted C.3.6.3 procedure, 17 required assertions and documented limitations; requested complete execution script with Bash syntax validation. Execution copy uses F.4 assertion logic with expanded comments/formatting and in-memory subshell wrapper: SCRIPT=$(cat <<'AWX_VERIFICATION_SCRIPT' ...), bash -n <<< "$SCRIPT" before bash -c "$SCRIPT", capture exit status, wrapper BEGIN/END. No temporary script file. Actual guest syntax/runtime results pending; Bash syntax does not validate embedded Python. Required failures block acceptance; identity/kubeconfig guards stop dependent queries, other failures accumulate. No remediation or changes authorized. Review sanitized output before publication.

### F.4.2 Actual independent verification — 2026-12-03

User-executed AWX-012C.3.6.3 at 2026-12-03T22:36:26Z on ubuntu-awx-01 (172.16.0.17). Actual evidence:
```text
=== BEGIN AWX-012C.3.6.3 EXECUTION WRAPPER ===
PASS: Bash syntax validation
=== BEGIN AWX-012C.3.6.3 ===
Target: ubuntu-awx-01 (172.16.0.17)
2026-12-03T22:36:26Z
PASS: Target hostname and LAN address
PASS: Ubuntu release
PASS: LAN default route
PASS: K3s version
PASS: Binary matches accepted observed fingerprint
PASS: Service active
PASS: Service enabled
FAIL: Running server approved flag indicators
PASS: Dedicated ext4 UUID and read-write mount
PASS: Effective RequiresMountsFor and exact dependency tokens
PASS: Kubeconfig regular root-owned mode 600
PASS: Local kubeconfig endpoint and auth guard
PASS: Expected sole local node identity
PASS: API readyz returns ok
PASS: Node Ready, control-plane, version and runtime
PASS: Required system deployments available
PASS: Approved storage classes and sole default
--- Informational observations ---
Status: inactive
K3s service environment file present: True
Default config file present: False
Effective environment/config precedence and CNI backend not established by these checks.
Required PASS: 16; FAIL: 1; exit: 1
OPERATIONAL CHECKS: FAIL / BLOCKED
=== END AWX-012C.3.6.3 ===
Verification script exit code: 1
EXECUTION WRAPPER: FAIL
=== END AWX-012C.3.6.3 EXECUTION WRAPPER ===
```

F-F07: actual UFW status inactive, despite active/enabled systemd service; consistent with historical inactive firewall. Informational discrepancy explained at observation level; no rule inspection or change, final disposition subject to user acceptance and C.3.6.9 reconciliation.

F-F08 (new, OPEN): V08 failed. Raw stderr suppressed by approved verifier, so exact failing assertion/error unknown. Possible process-title rewriting, argument representation/parser issue, or actual configuration difference; none established. C.3.6.2 unit indicators all present; V09–17 passed. Do not infer configuration failure or waive V08. Proposed C.3.6.3.1 read-only diagnostic preparation after user approval: verify target identity, MainPID and process identity, report only allowlisted flag presence/count/match and process-title indicators (no raw argv), inspect unit option indicators and configuration-source presence, investigate safe allowlisted overrides and corroborate observable outcomes. No restart, edits, raw environment or credentials. Review evidence before proposing corrected assertion and full rerun; preserve failed execution. C.3.6.4 blocked until required verification accepted. No live changes reported; 28 existing requirements remain open. Eight Appendix F findings including F-F08; cumulative register update planned C.3.6.9.

### F.4.3 User acceptance of failure review — 2026-12-03

User accepted failure review, documentation, F-F07 explanation and F-F08 finding; authorized diagnostic preparation only. F-F07 explained, cumulative disposition pending. F-F08 remains blocking.

### F.4.4 Proposed C.3.6.3.1 read-only diagnostics

**SUPERSEDED — DO NOT EXECUTE R01.** Accepted replacement F.4.11 R02; see F.4.14.

**FAILED — DO NOT EXECUTE (R01).** Incorrect D03 equality guard; see section 0.2 and F.4.6/F.4.10.

D01 target guard; D02 MainPID; D03 running executable inode and fingerprint; D04 argv shape/title indicator; D05 individual allowlisted flags and original assertion reproduction; D06 serialized unit indicators; D07 allowlisted running environment and configuration source indicators; D08 local API guard, node IP and named resource corroboration, kubeconfig metadata. No raw argv/environment or configuration values beyond approved comparisons. No service changes. Diagnostic completion is not V08 PASS. Unit serialization regex and title heuristic limited; absence of named resources does not prove disabled flags; override inspection not exhaustive. No Bash syntax or runtime testing yet; syntax wrapper required before execution. Review evidence before corrected assertion/full rerun. No execution authorized.

```bash
#!/usr/bin/env bash
# Read-only F-F08 diagnostics. Run as deploy; no raw argv/env/config output.
set -u
set -o pipefail
export LC_ALL=C
trap 'rc=$?; echo "Diagnostic exit: $rc"; echo "=== END AWX-012C.3.6.3.1 ==="' EXIT
echo '=== BEGIN AWX-012C.3.6.3.1 ==='
echo 'Target: ubuntu-awx-01 (172.16.0.17)'
date -u +%FT%TZ
# Guard before privileged reads.
if [[ "$(hostname -s)" != ubuntu-awx-01 ]] ||
   ! ip -4 -o addr show dev eth0 | awk '{print $4}' | grep -Fxq 172.16.0.17/24; then
    echo 'D01 FAIL: target identity'; exit 1
fi
echo 'D01 PASS: target identity'
sudo -v || exit 1
# Read local process and unit metadata only; report fixed labels and counts.
# Exceptions are reduced to class names, never raw exception messages.
timeout 40s sudo -n python3 - <<'PY'
import os, pathlib, subprocess, re, hashlib, sys
def prop(p):
    return subprocess.check_output(["systemctl","show","k3s.service","-p",p,"--value"],text=True,stderr=subprocess.DEVNULL).strip()
def digest(p):
    h=hashlib.sha256()
    with open(p,"rb") as f:
        for b in iter(lambda:f.read(1024*1024),b""): h.update(b)
    return h.hexdigest()
def values(a,flag):
    out=[]
    for i,x in enumerate(a):
        if x==flag: out.append(a[i+1] if i+1<len(a) else None)
        elif x.startswith(flag+"="): out.append(x.split("=",1)[1])
    return out
def report(label,a):
    print(label)
    ds=values(a,"--disable")
    flat=[v for x in ds if x is not None for v in x.split(",")]
    for expected in ("traefik","servicelb"):
        print(" disable "+expected+":", "MATCH" if expected in flat else "NOT DETECTED")
    for flag,expected in [("--node-ip","172.16.0.17"),("--write-kubeconfig-mode","600")]:
        v=values(a,flag)
        print(" "+flag+":", "MATCH" if v==[expected] else "ABSENT" if not v else "OTHER OR MULTIPLE", "count="+str(len(v)))
try:
    pid=int(prop("MainPID"))
    if pid<=0: raise RuntimeError()
    base=pathlib.Path("/proc")/str(pid)
    print("D02 MainPID:",pid)
    same=os.path.samefile(base/"exe","/usr/local/bin/k3s")
    print("D03 executable same inode:",same)
    print("D03 running executable fingerprint matches accepted:",digest(base/"exe")=="265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda")
    if not same: raise RuntimeError()
    raw=(base/"cmdline").read_bytes()
    argv=[x.decode(errors="replace") for x in raw.rstrip(b"\0").split(b"\0")] if raw else []
    print("D04 argv count:",len(argv))
    print("D04 single server-title indicator:",len(argv)==1 and argv[0].strip()=="k3s server")
    print("D04 argv0 expected executable:",bool(argv) and argv[0]=="/usr/local/bin/k3s")
    report("D05 running argv indicators",argv)
    # Reproduce original V08 logic without exposing values.
    d=values(argv,"--disable")
    print("D05 original disable assertion:",set(d)>={"traefik","servicelb"})
    print("D05 original node-ip assertion:",values(argv,"--node-ip")==["172.16.0.17"])
    print("D05 original kubeconfig-mode assertion:",values(argv,"--write-kubeconfig-mode")==["600"])
    # systemctl ExecStart is serialized metadata, not a shell command.
    # Match only known flag/value pairs; do not execute or print it.
    unit=prop("ExecStart")
    print("D06 unit indicators")
    for flag,value in [("--disable","traefik"),("--disable","servicelb"),("--node-ip","172.16.0.17"),("--write-kubeconfig-mode","600")]:
        found=bool(re.search(r"(?:^|\s)"+re.escape(flag)+r"(?:=|\s+)"+re.escape(value)+r"(?=\s|;|$)",unit))
        print(" "+flag+" "+value+":", "MATCH" if found else "NOT DETECTED")
    # Running environment: only fixed allowlisted keys and match/presence.
    # Never emit unknown keys or values, including credentials.
    env={}
    for entry in (base/"environ").read_bytes().split(b"\0"):
        key,sep,value=entry.partition(b"=")
        if sep: env[key]=value
    for key,expected in [(b"K3S_NODE_IP",b"172.16.0.17"),(b"K3S_KUBECONFIG_MODE",b"600")]:
        print("D07 "+key.decode()+":","ABSENT" if key not in env else "MATCH" if env[key]==expected else "OTHER")
    for key in (b"K3S_CONFIG_FILE",b"K3S_DISABLE",b"K3S_DATA_DIR"):
        print("D07 "+key.decode()+" present:",key in env)
    print("D07 default config exists:",os.path.lexists("/etc/rancher/k3s/config.yaml"))
    print("D07 default config drop-in count:",len(list(pathlib.Path("/etc/rancher/k3s/config.yaml.d").glob("*.yaml"))))
    print("D07 service env file exists:",os.path.lexists("/etc/systemd/system/k3s.service.env"))
    print("D07 explicit config flag present:",bool(values(argv,"--config") or values(argv,"-c") or re.search(r"(?:^|\s)(?:--config|-c)(?:=|\s)",unit)))
    if int(prop("MainPID"))!=pid: raise RuntimeError()
except Exception as e:
    print("Diagnostic collection failed:",type(e).__name__)
    sys.exit(1)
PY
rc=$?
if (( rc != 0 )); then echo 'D02-D07 collection incomplete'; exit 1; fi
# Reuse accepted local API safeguards; no raw kubeconfig output.
if ! timeout 15s sudo -n /usr/local/bin/k3s kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml config view --minify -o json 2>/dev/null | python3 -c '
import json,sys
d=json.load(sys.stdin); assert len(d["clusters"])==len(d["users"])==1
c=d["clusters"][0]["cluster"]; u=d["users"][0]["user"]
assert c["server"]=="https://127.0.0.1:6443" and not c.get("proxy-url") and not c.get("insecure-skip-tls-verify")
assert not u.get("exec") and not u.get("auth-provider")
' 2>/dev/null; then echo 'D08 BLOCKED: local API guard'; exit 1; fi
k=(sudo -n env -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u http_proxy -u https_proxy -u all_proxy /usr/local/bin/k3s kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml --server=https://127.0.0.1:6443 --request-timeout=15s)
if ! timeout 25s "${k[@]}" get nodes -o json 2>/dev/null | python3 -c '
import json,sys
n=json.load(sys.stdin)["items"]; assert len(n)==1 and n[0]["metadata"]["name"]=="ubuntu-awx-01"
assert any(a["type"]=="InternalIP" and a["address"]=="172.16.0.17" for a in n[0]["status"]["addresses"])
print("D08 expected local node and IP: MATCH")
' 2>/dev/null; then echo 'D08 BLOCKED: node identity'; exit 1; fi
# Observable outcomes are corroboration, not proof of disable flags.
if ! timeout 25s "${k[@]}" -n kube-system get deployments,daemonsets,services -o json 2>/dev/null | python3 -c '
import json,sys
n=[x["metadata"]["name"] for x in json.load(sys.stdin)["items"]]
print("D08 Traefik named resources detected:",any(x=="traefik" or x.startswith("traefik-") for x in n))
print("D08 svclb named resources detected:",any(x.startswith("svclb-") for x in n))
' 2>/dev/null; then echo 'D08 collection incomplete'; exit 1; fi
if ! timeout 10s sudo -n stat -Lc '%u:%g %a' /etc/rancher/k3s/k3s.yaml; then exit 1; fi
echo 'D08 preceding metadata: kubeconfig numeric owner:group mode'
echo 'DIAGNOSTIC COLLECTION COMPLETE (not V08 acceptance)'
```

### F.4.5 User diagnostic execution approval — 2026-12-03

User accepted C.3.6.3.1 eight diagnostic groups and limitations; requested complete execution script with Bash syntax validation. Execution copy retains F.4.4 diagnostic logic with expanded formatting/comments and section labels, in-memory subshell wrapper SCRIPT=$(cat <<'AWX_DIAGNOSTIC_SCRIPT' ...), bash -n <<< "$SCRIPT" before bash -c "$SCRIPT", exit capture and wrapper BEGIN/END. Actual guest syntax/runtime pending; Bash syntax does not validate embedded Python. Diagnostic completion not V08 acceptance. No changes authorized. F-F08 remains blocking.

### F.4.6 Actual C.3.6.3.1 diagnostics — 2026-12-03

User execution 2026-12-03T22:41:04Z, ubuntu-awx-01 (172.16.0.17).

```text
=== BEGIN AWX-012C.3.6.3.1 EXECUTION WRAPPER ===
--- Bash syntax validation ---
PASS: Bash syntax validation
--- Executing validated diagnostic script ---
=== BEGIN AWX-012C.3.6.3.1 ===
Target: ubuntu-awx-01 (172.16.0.17)
2026-12-03T22:41:04Z
D01 PASS: target identity

D02 MainPID: 945
D03 executable same inode: False
D03 running executable fingerprint matches accepted: False
Diagnostic collection failed: RuntimeError
D02-D07 collection incomplete
Diagnostic exit: 1
=== END AWX-012C.3.6.3.1 ===

Diagnostic script exit code: 1
EXECUTION WRAPPER: FAIL
=== END AWX-012C.3.6.3.1 EXECUTION WRAPPER ===
```

D04–D08 not executed. F-F09 new OPEN diagnostic identity assumption: installed launcher and running executable differ in inode and digest. K3s embedded runtime extraction is a plausible explanation, not established on this VM; replacement/deleted executable or unexpected process also possible. D03 guard correctly stopped, but equality requirement may be inappropriate. F-F08 remains unresolved; no waiver. Proposed C.3.6.3.2 preparation after user approval: guarded read-only executable path classification, deleted marker, file metadata and digest comparison against extracted runtime candidate, data-directory/current-link relationship, service start identity and stable PID; no raw argv/env, no execution of unknown binary, no restart or changes. Runtime path alone does not prove provenance. Review before resuming D04–D08 or revising V08. Nine Appendix F findings, 28 existing open requirements, C.3.6.4 blocked. No infrastructure changes reported.

### F.4.7 User acceptance — 2026-12-03

User accepted C.3.6.3.1 failure review, documentation and F-F09; authorized C.3.6.3.2 preparation only.

### F.4.8 Proposed C.3.6.3.2 executable identity diagnostics

**DIAGNOSTIC ONLY — R01.** Not part of rebuild sequence; actual evidence F.4.10.

E01–E08 read-only target, PID/start identity, executable path classification, deleted marker, launcher/runtime metadata and fingerprints, extracted candidate comparison, current symlink relationship, service metadata and consistency checks. Expected default layout is a hypothesis: 64 lowercase hex directory under /var/lib/rancher/k3s/data; unexpected paths withheld and not executed. Candidate comparison skipped when path unexpected/deleted/redirected. No API queries or raw argv/env. Hashes establish local consistency, not trusted provenance or extraction lineage. Collection completion not acceptance. Bash and Python syntax and runtime pending; wrapper required before execution. File reads may update access times and sudo may log. No configuration changes authorized. F-F08/F-F09 remain blocking.

```bash
#!/usr/bin/env bash
# Read-only executable identity investigation; never execute candidate binaries.
set -u
set -o pipefail
export LC_ALL=C
trap 'rc=$?; echo "Diagnostic exit: $rc"; echo "=== END AWX-012C.3.6.3.2 ==="' EXIT
echo '=== BEGIN AWX-012C.3.6.3.2 ==='
echo 'Target: ubuntu-awx-01 (172.16.0.17)'
date -u +%FT%TZ
if [[ "$(hostname -s)" != ubuntu-awx-01 ]] ||
   ! ip -4 -o addr show dev eth0 | awk '{print $4}' | grep -Fxq 172.16.0.17/24; then
    echo 'E01 FAIL: target identity'; exit 1
fi
echo 'E01 PASS: target identity'
sudo -v || exit 1
timeout 90s sudo -n python3 -I - <<'PY'
import os, re, stat, hashlib, subprocess, sys
from pathlib import Path
launcher="/usr/local/bin/k3s"
root="/var/lib/rancher/k3s/data"
expected="265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda"
stage="E02"
def prop(name):
    return subprocess.check_output(["systemctl","show","k3s.service","-p",name,"--value"],text=True,stderr=subprocess.DEVNULL,timeout=10).strip()
def snapshot(pid):
    # /proc stat field 22 is process start time; split after final comm delimiter.
    return Path("/proc/%d/stat"%pid).read_text().rsplit(")",1)[1].split()[19]
def identity(s):
    return (s.st_dev,s.st_ino,s.st_size,s.st_mtime_ns,s.st_ctime_ns)
def inspect(label,path):
    # Open read-only, reject nonregular files; compare metadata before/after hash.
    fd=os.open(path,os.O_RDONLY|os.O_NONBLOCK)
    with os.fdopen(fd,"rb") as f:
        s=os.fstat(f.fileno())
        if not stat.S_ISREG(s.st_mode): raise RuntimeError()
        h=hashlib.sha256()
        for b in iter(lambda:f.read(1024*1024),b""): h.update(b)
        if identity(s)!=identity(os.fstat(f.fileno())): raise RuntimeError()
    print(label,"device",s.st_dev,"inode",s.st_ino,"size",s.st_size,"uid",s.st_uid,"gid",s.st_gid,"mode",oct(stat.S_IMODE(s.st_mode)),"mtime_ns",s.st_mtime_ns)
    print(label,"SHA256",h.hexdigest())
    return s,h.hexdigest()
try:
    pid=int(prop("MainPID"))
    if pid<=0 or prop("ActiveState")!="active": raise RuntimeError()
    start=snapshot(pid)
    exe="/proc/%d/exe"%pid
    print("E02 MainPID:",pid)
    stage="E03"
    path=os.readlink(exe)
    deleted=path.endswith(" (deleted)")
    clean=path[:-10] if deleted else path
    pattern=re.escape(root)+r"/([0-9a-f]{64})/bin/k3s"
    match=re.fullmatch(pattern,clean)
    # Only known paths are published; unknown paths are withheld.
    print("E03 path:",clean if clean==launcher or match else "UNEXPECTED PATH (withheld)")
    print("E04 deleted marker:",deleted)
    stage="E05"
    ls,lh=inspect("E05 launcher",launcher)
    rs,rh=inspect("E05 running",exe)
    print("E05 launcher accepted hash match:",lh==expected)
    print("E05 launcher/running inode match:",(ls.st_dev,ls.st_ino)==(rs.st_dev,rs.st_ino))
    print("E05 launcher/running hash match:",lh==rh)
    stage="E06"
    if match and not deleted:
        # Only inspect the exact allowlisted candidate; reject redirected paths.
        if os.path.realpath(clean)!=clean:
            print("E06 candidate redirected; comparison withheld")
        elif not os.path.isfile(clean):
            print("E06 candidate missing")
        else:
            cs,ch=inspect("E06 candidate",clean)
            print("E06 candidate/running inode match:",(cs.st_dev,cs.st_ino)==(rs.st_dev,rs.st_ino))
            print("E06 candidate/running hash match:",ch==rh)
    else:
        print("E06 candidate comparison not applicable to observed path")
    stage="E07"
    current=root+"/current"
    print("E07 current is symlink:",os.path.islink(current))
    resolved=os.path.realpath(current)
    safe=bool(re.fullmatch(re.escape(root)+r"/[0-9a-f]{64}",resolved))
    print("E07 current resolved path:",resolved if safe else "UNEXPECTED OR ABSENT (withheld)")
    print("E07 current target directory exists:",safe and os.path.isdir(resolved))
    print("E07 current points to running runtime directory:",bool(match and safe and resolved==os.path.dirname(os.path.dirname(clean))))
    stage="E08"
    unit=prop("ExecStart")
    print("E08 unit launcher path indicator:",bool(re.search(r"(?:^|[ {;])path=/usr/local/bin/k3s(?:\s|;|$)",unit)))
    print("E08 active service:",prop("ActiveState")=="active")
    if int(prop("MainPID"))!=pid or snapshot(pid)!=start or os.readlink(exe)!=path or identity(os.stat(exe))!=identity(rs) or identity(os.stat(launcher))!=identity(ls):
        raise RuntimeError()
    print("E08 PID/start time and executable metadata stable: True")
except Exception as e:
    print(stage,"collection incomplete:",type(e).__name__)
    sys.exit(1)
PY
rc=$?
if (( rc != 0 )); then echo 'DIAGNOSTIC COLLECTION INCOMPLETE'; exit 1; fi
echo 'DIAGNOSTIC COLLECTION COMPLETE (not F-F09 or V08 acceptance)'
```

### F.4.9 User executable diagnostic execution approval — 2026-12-03

User accepted C.3.6.3.2 eight diagnostic groups and limitations; requested full script with Bash and embedded Python syntax validation. Execution copy retains F.4.8 logic with expanded comments/formatting and in-memory subshell wrapper. Wrapper uses bash -n, then python3 -I -c to extract exactly one heredoc beginning with timeout 90s sudo -n python3 -I - <<'PY' and ending at PY, reject empty/ambiguous source, compile(source, filename, 'exec') without execution or bytecode output, and only then bash -c "$SCRIPT". EXIT trap prints wrapper END; exit status propagated. Guest syntax/runtime pending; compilation not semantic/runtime proof. No guest commands by assistant or configuration changes authorized. F-F08/F-F09 remain blocking.

### F.4.10 Actual C.3.6.3.2 executable diagnostics — 2026-12-03

User execution 2026-12-03T22:44:35Z on ubuntu-awx-01 (172.16.0.17). Bash syntax PASS; embedded Python extraction and compilation PASS (384 lines); pre-execution Python validation PASS. E01 target PASS; E02 MainPID 945. E03 running executable /var/lib/rancher/k3s/data/342d21a06834327c49d125902586b5c58038e4decca01ba829aa819ce4d1b586/bin/k3s; E04 deleted False.

E05 launcher device 2050 inode 4063252 size 81678498 uid 0 gid 0 mode 0755 mtime_ns 1795397750541233743 SHA256 265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda. Running device 2050 inode 1049837 size 242520984 uid 0 gid 0 mode 0755 mtime_ns 0 SHA256 83aaf1cd78a0dd78ed398dc7007c73a7e6eabb5184af90224a8cf8c34dbc9a81. Launcher accepted hash match True; launcher/running inode and hash match False. E06 candidate metadata and digest identical to running executable; candidate/running inode and hash match True. E07 current symlink True, resolves to /var/lib/rancher/k3s/data/342d21a06834327c49d125902586b5c58038e4decca01ba829aa819ce4d1b586; target exists True; points to running runtime directory True. E08 unit launcher path indicator True, active service True, PID/start time and executable metadata stable True. Diagnostic collection complete, exit 0, wrapper PASS, all BEGIN/END markers received.

F-F09 proposed resolution: original D03 launcher/runtime equality guard inappropriate for observed distinct files. Local runtime identity and current link corroborated; extraction lineage and trusted release provenance not established. Proposed acceptance of explanation only, not closure of provenance or rebuild requirements. F-F08 remains OPEN/BLOCKING; D04–D08 still unexecuted. Proposed C.3.6.3.3 preparation after user approval: replace D03 guard with fresh launcher baseline and runtime candidate/current-link identity checks, stable process identity, then resume D04–D08 sanitized diagnostics; Python isolated mode and dual syntax validation. No automatic waiver, restart, changes or execution authorized. Nine findings, 28 existing open requirements. C.3.6.4 blocked pending corrected full operational verification and acceptance.

### F.4.11 AWX-012C.3.6.3.1 R02 — complete replacement diagnostic (preparation C.3.6.3.3)

**CURRENT — VERIFIED, DIAGNOSTIC ONLY (existing VM); accepted 2026-12-03.** Historical preparation warning below retained as evidence. Separate authorization for future runs.

**DIAGNOSTIC ONLY — PENDING VALIDATION — DO NOT EXECUTE WITHOUT APPROVAL.** User accepted DOC-RUNBOOK-001 implementation and F-F09 explanation; corrective implementation pending. Target ubuntu-awx-01 .17, deploy. Prerequisite existing active K3s and approved observed launcher fingerprint. Complete replacement below, no fragments required. D01–D08 retained; corrected D03 checks local launcher, runtime candidate, current link, root ownership/mode and stable process; D08 guards kubeconfig before local API reads; isolated Python and dual syntax validation. Expected collection exit 0, individual flag indicators may be false; not V08 acceptance. Failure blocks dependent work; return full sanitized output. No restart or changes authorized. Runtime layout specific to existing installation, unit regex heuristic, override coverage incomplete, resource absence not proof, local hash not provenance; concurrent change risk remains. Syntax/runtime not tested. Next review actual output and prepare complete C.3.6.3 R02; R01 remains prohibited until accepted supersession. 

```bash
(
set -o pipefail
echo '=== BEGIN AWX-012C.3.6.3.1 R02 EXECUTION WRAPPER ==='
trap 'echo "=== END AWX-012C.3.6.3.1 R02 EXECUTION WRAPPER ==="' EXIT
SCRIPT=$(cat <<'AWX_R02'
#!/usr/bin/env bash
# Read-only F-F08 diagnostics. Run as deploy; no raw argv/env/config output.
set -u
set -o pipefail
export LC_ALL=C
trap 'rc=$?; echo "Diagnostic exit: $rc"; echo "=== END AWX-012C.3.6.3.1 R02 ==="' EXIT
echo '=== BEGIN AWX-012C.3.6.3.1 R02 ==='
echo 'Target: ubuntu-awx-01 (172.16.0.17)'
date -u +%FT%TZ
# Guard before privileged reads.
if [[ "$(hostname -s)" != ubuntu-awx-01 ]] ||
   ! ip -4 -o addr show dev eth0 | awk '{print $4}' | grep -Fxq 172.16.0.17/24; then
    echo 'D01 FAIL: target identity'; exit 1
fi
echo 'D01 PASS: target identity'
sudo -v || exit 1
# Read local process and unit metadata only; report fixed labels and counts.
# Exceptions are reduced to class names, never raw exception messages.
timeout 150s sudo -n python3 -I - <<'PY'
import os, pathlib, subprocess, re, hashlib, sys, stat, json
stage='D02'
launcher='/usr/local/bin/k3s'
root='/var/lib/rancher/k3s/data'
expected='265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda'
def prop(p):
    return subprocess.check_output(["systemctl","show","k3s.service","-p",p,"--value"],text=True,stderr=subprocess.DEVNULL,timeout=10).strip()
# Read regular root-owned executable; reject writable group/other.
def meta(s):
    return (s.st_dev,s.st_ino,s.st_size,s.st_mtime_ns,s.st_ctime_ns,s.st_uid,s.st_gid,s.st_mode)
def inspect(p):
    with os.fdopen(os.open(p,os.O_RDONLY|os.O_NONBLOCK),"rb") as f:
        s=os.fstat(f.fileno())
        if not stat.S_ISREG(s.st_mode) or s.st_uid!=0 or s.st_gid!=0 or s.st_mode&0o022:
            raise RuntimeError()
        h=hashlib.sha256()
        for b in iter(lambda:f.read(1024*1024),b""): h.update(b)
        if meta(s)!=meta(os.fstat(f.fileno())): raise RuntimeError()
        return meta(s),h.hexdigest()
def starttime(base):
    return (base/"stat").read_text().rsplit(")",1)[1].split()[19]
def guard():
    if int(prop("MainPID"))!=pid or prop("ActiveState")!="active" or starttime(base)!=start:
        raise RuntimeError()
    if os.readlink(base/"exe")!=runtime or os.path.realpath(root+"/current")!=str(pathlib.Path(runtime).parent.parent):
        raise RuntimeError()
    if meta(os.stat(base/"exe"))!=rm or meta(os.stat(runtime))!=cm or meta(os.stat(launcher))!=lm:
        raise RuntimeError()
def values(a,flag):
    out=[]
    for i,x in enumerate(a):
        if x==flag: out.append(a[i+1] if i+1<len(a) else None)
        elif x.startswith(flag+"="): out.append(x.split("=",1)[1])
    return out
def report(label,a):
    print(label)
    ds=values(a,"--disable")
    flat=[v for x in ds if x is not None for v in x.split(",")]
    for expected in ("traefik","servicelb"):
        print(" disable "+expected+":", "MATCH" if expected in flat else "NOT DETECTED")
    for flag,expected in [("--node-ip","172.16.0.17"),("--write-kubeconfig-mode","600")]:
        v=values(a,flag)
        print(" "+flag+":", "MATCH" if v==[expected] else "ABSENT" if not v else "OTHER OR MULTIPLE", "count="+str(len(v)))
try:
    pid=int(prop("MainPID"))
    if pid<=0: raise RuntimeError()
    base=pathlib.Path("/proc")/str(pid)
    print("D02 MainPID:",pid)
    stage="D03"
    start=starttime(base)
    runtime=os.readlink(base/"exe")
    if not re.fullmatch(re.escape(root)+r"/[0-9a-f]{64}/bin/k3s",runtime):
        raise RuntimeError()
    if os.path.realpath(runtime)!=runtime or os.path.realpath(launcher)!=launcher:
        raise RuntimeError()
    if not os.path.islink(root+"/current"): raise RuntimeError()
    lm,lh=inspect(launcher)
    rm,rh=inspect(base/"exe")
    cm,ch=inspect(runtime)
    if lh!=expected or rm!=cm or rh!=ch: raise RuntimeError()
    if not re.search(r"(?:^|[ {;])path=/usr/local/bin/k3s(?:\s|;|$)",prop("ExecStart")):
        raise RuntimeError()
    guard()
    print("D03 PASS: launcher baseline, runtime candidate, current link and stable service identity")
    stage="D04"
    raw=(base/"cmdline").read_bytes()
    argv=[x.decode(errors="replace") for x in raw.rstrip(b"\0").split(b"\0")] if raw else []
    print("D04 argv count:",len(argv))
    print("D04 single server-title indicator:",len(argv)==1 and argv[0].strip()=="k3s server")
    print("D04 argv0 expected executable:",bool(argv) and argv[0]=="/usr/local/bin/k3s")
    stage="D05"
    report("D05 running argv indicators",argv)
    # Reproduce original V08 logic without exposing values.
    d=values(argv,"--disable")
    print("D05 original disable assertion:",set(d)>={"traefik","servicelb"})
    print("D05 original node-ip assertion:",values(argv,"--node-ip")==["172.16.0.17"])
    print("D05 original kubeconfig-mode assertion:",values(argv,"--write-kubeconfig-mode")==["600"])
    # systemctl ExecStart is serialized metadata, not a shell command.
    # Match only known flag/value pairs; do not execute or print it.
    stage="D06"
    unit=prop("ExecStart")
    print("D06 unit indicators")
    for flag,value in [("--disable","traefik"),("--disable","servicelb"),("--node-ip","172.16.0.17"),("--write-kubeconfig-mode","600")]:
        found=bool(re.search(r"(?:^|\s)"+re.escape(flag)+r"(?:=|\s+)"+re.escape(value)+r"(?=\s|;|$)",unit))
        print(" "+flag+" "+value+":", "MATCH" if found else "NOT DETECTED")
    # Running environment: only fixed allowlisted keys and match/presence.
    # Never emit unknown keys or values, including credentials.
    stage="D07"
    env={}
    for entry in (base/"environ").read_bytes().split(b"\0"):
        key,sep,value=entry.partition(b"=")
        if sep: env[key]=value
    for key,expected in [(b"K3S_NODE_IP",b"172.16.0.17"),(b"K3S_KUBECONFIG_MODE",b"600")]:
        print("D07 "+key.decode()+":","ABSENT" if key not in env else "MATCH" if env[key]==expected else "OTHER")
    for key in (b"K3S_CONFIG_FILE",b"K3S_DISABLE",b"K3S_DATA_DIR"):
        print("D07 "+key.decode()+" present:",key in env)
    print("D07 default config exists:",os.path.lexists("/etc/rancher/k3s/config.yaml"))
    print("D07 default config drop-in count:",len(list(pathlib.Path("/etc/rancher/k3s/config.yaml.d").glob("*.yaml"))))
    print("D07 service env file exists:",os.path.lexists("/etc/systemd/system/k3s.service.env"))
    print("D07 explicit config flag present:",bool(values(argv,"--config") or values(argv,"-c") or re.search(r"(?:^|\s)(?:--config|-c)(?:=|\s)",unit)))
    guard()
    stage="D08"
    # Guard kubeconfig metadata before invoking any kubectl command.
    cfg="/etc/rancher/k3s/k3s.yaml"
    ks=os.lstat(cfg)
    if not stat.S_ISREG(ks.st_mode) or ks.st_uid!=0 or ks.st_gid!=0 or stat.S_IMODE(ks.st_mode)!=0o600:
        raise RuntimeError()
    if os.path.realpath(cfg)!=cfg: raise RuntimeError()
    print("D08 kubeconfig root:root 0600 regular file: MATCH")
    # Minimal environment avoids proxy and ambient Kubernetes overrides.
    cleanenv={"PATH":"/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","HOME":"/root","LC_ALL":"C"}
    cmd=[launcher,"kubectl","--kubeconfig="+cfg]
    def query(args,api=False):
        guard()
        if meta(os.lstat(cfg))!=meta(ks): raise RuntimeError()
        flags=["--server=https://127.0.0.1:6443","--request-timeout=15s"] if api else []
        return json.loads(subprocess.check_output(cmd+flags+args,env=cleanenv,stderr=subprocess.DEVNULL,timeout=25))
    d=query(["config","view","--minify","-o","json"])
    if len(d["clusters"])!=1 or len(d["users"])!=1: raise RuntimeError()
    c=d["clusters"][0]["cluster"]; u=d["users"][0]["user"]
    if c["server"]!="https://127.0.0.1:6443" or c.get("proxy-url") or c.get("insecure-skip-tls-verify") or u.get("exec") or u.get("auth-provider"):
        raise RuntimeError()
    print("D08 local API configuration guard: PASS")
    n=query(["get","nodes","-o","json"],True)["items"]
    if len(n)!=1 or n[0]["metadata"]["name"]!="ubuntu-awx-01" or not any(a["type"]=="InternalIP" and a["address"]=="172.16.0.17" for a in n[0]["status"]["addresses"]):
        raise RuntimeError()
    print("D08 expected local node and IP: MATCH")
    names=[x["metadata"]["name"] for x in query(["-n","kube-system","get","deployments,daemonsets,services","-o","json"],True)["items"]]
    print("D08 Traefik named resources detected:",any(x=="traefik" or x.startswith("traefik-") for x in names))
    print("D08 svclb named resources detected:",any(x.startswith("svclb-") for x in names))
    guard()
    if meta(os.lstat(cfg))!=meta(ks): raise RuntimeError()
    print("D08 collection complete")
except Exception as e:
    print(stage,"collection incomplete:",type(e).__name__)
    sys.exit(1)
PY
rc=$?
if (( rc != 0 )); then echo 'DIAGNOSTIC COLLECTION INCOMPLETE'; exit 1; fi
echo 'DIAGNOSTIC COLLECTION COMPLETE (not V08 acceptance)'
AWX_R02
)
# Validate the exact in-memory Bash and single Python heredoc before execution.
if ! bash -n <<< "$SCRIPT"; then echo 'Bash syntax FAIL'; exit 1; fi
echo 'Bash syntax PASS'
if ! python3 -I -c '
import sys
lines=sys.stdin.read().splitlines()
marker="timeout 150s sudo -n python3 -I - <<\x27PY\x27"
a=[i for i,x in enumerate(lines) if x==marker]
b=[i for i,x in enumerate(lines) if x=="PY"]
if len(a)!=1 or len(b)!=1 or b[0]<=a[0]+1: sys.exit(1)
compile("\n".join(lines[a[0]+1:b[0]])+"\n","<AWX R02>","exec")
' <<< "$SCRIPT"; then echo 'Python syntax FAIL'; exit 1; fi
echo 'Python syntax PASS'
bash -c "$SCRIPT"
rc=$?
echo "Diagnostic script exit code: $rc"
if (( rc == 0 )); then echo 'EXECUTION WRAPPER: PASS'; else echo 'EXECUTION WRAPPER: FAIL'; fi
exit "$rc"
)
```

### F.4.12 R02 execution authorization — 2026-12-03

User accepted complete C.3.6.3.1 R02 diagnostic prepared under C.3.6.3.3, corrected D03, D04–D08, DOC-RUNBOOK-001 and limitations; requested published script for execution. Retrieved F.4.11 185-line script and supplied unchanged with dual syntax validation. Authorized read-only diagnostic on ubuntu-awx-01 as deploy only. Actual syntax/runtime and output pending; R01 prohibited, R02 diagnostic only pending validation, no final supersession or finding closure. F-F08 blocking; F-F09 explanation accepted, correction pending. No guest commands executed by assistant.

### F.4.13 Actual AWX-012C.3.6.3.1 R02 execution and proposed disposition — 2026-12-03

User output 2026-12-03T22:59:01Z, ubuntu-awx-01 (172.16.0.17). Bash and Python syntax PASS; D01 target PASS; D02 MainPID 945; D03 launcher baseline, runtime candidate, current link and stable service identity PASS. D04 argv count 1; single server-title indicator False; argv0 expected executable False. D05 disable traefik and servicelb NOT DETECTED; node-ip and write-kubeconfig-mode ABSENT count=0; original disable, node-ip and kubeconfig-mode assertions all False. D06 unit indicators --disable traefik, --disable servicelb, --node-ip 172.16.0.17, --write-kubeconfig-mode 600 all MATCH. D07 K3S_NODE_IP and K3S_KUBECONFIG_MODE ABSENT; K3S_CONFIG_FILE, K3S_DISABLE, K3S_DATA_DIR presence False; default config exists False; default drop-in count 0; service env file exists True; explicit config flag present False. D08 kubeconfig root:root 0600 regular file MATCH; local API configuration guard PASS; expected local node and IP MATCH; Traefik named resources detected False; svclb named resources detected False; collection complete. Diagnostic collection complete (not V08 acceptance), diagnostic exit 0, wrapper exit 0 PASS, all markers received.

R02 diagnostic execution PASS, awaiting explicit replacement acceptance and R01 supersession. F-F09 corrected guard verified on existing installation, final closure pending. F-F08 proposed explanation: original V08 relies on individually visible process argv flags, absent in observed single-argument representation. Exact process title/rewrite mechanism not established; no need for further title-only diagnostic. Systemd indicators and observed state corroborate approved configuration, not exhaustive effective precedence or historical launch proof. Service environment file exists; limited override inspection. Named resource absence not proof of disable flags. Proposed full C.3.6.3 R02 replacement retains all 17 required assertions, replaces V08 with explicit configured flag and operational corroboration checks plus bounded override review and corrected identity guard; fail closed on ambiguous/conflicting required evidence. Review exact script and criteria before execution; no silent waiver. No remediation or guest changes authorized. Existing operational evidence not clean rebuild validation; trusted provenance pending. F-F08/F-F09 final closure and C.3.6.4 blocked until replacement acceptance and full rerun. Nine findings, 28 existing open requirements.

### F.4.14 Diagnostic revision acceptance — 2026-12-03

User accepted R02 actual results, F-F08 explanation, F-F09 corrective diagnostic verification and limitations. R01 formally superseded; R02 current verified diagnostic only on existing VM. Final findings remain open pending operational replacement. No clean rebuild acceptance.

### F.4.15 AWX-012C.3.6.3 R02 — complete operational replacement draft

**CURRENT — VERIFIED, EXISTING VM ONLY.** Accepted 2026-12-03; exact executed script preserved. Historical draft warning below retained. Clean rebuild blocked.

PENDING VALIDATION — DO NOT EXECUTE WITHOUT APPROVAL. Target ubuntu-awx-01 as deploy. All 17 original groups retained; V08 deferred until local node guard, 12 subchecks. Exact serialized unit argv and conservative no K3S_ running environment override policy may reject benign variations; review before execution. Existing baseline only; no provenance or historical startup proof. No PV/PVC/AWX checks, no reboot or changes. Bash and 11 embedded Python blocks validated by wrapper before execution; actual syntax/runtime pending. Required count 17, any failure blocks acceptance; return complete markers. Next independent execution and acceptance, then supersede operational R01. 

```bash
(
echo '=== BEGIN AWX-012C.3.6.3 R02 EXECUTION WRAPPER ==='
trap 'echo "=== END AWX-012C.3.6.3 R02 EXECUTION WRAPPER ==="' EXIT
SCRIPT=$(cat <<'AWX_OP_R02'
#!/usr/bin/env bash
# Independent read-only verification of existing AWX K3s, not clean rebuild.
# Run as deploy; sudo reads privileged metadata and local API only.
set -u
set -o pipefail
export LC_ALL=C
pass=0; fail=0
finish() {
    rc=$?
    printf 'Required PASS: %s; FAIL: %s; exit: %s\n' "$pass" "$fail" "$rc"
    if (( rc == 0 && fail == 0 && pass == 17 )); then echo 'OPERATIONAL CHECKS: PASS (limited scope)'; else echo 'OPERATIONAL CHECKS: FAIL / BLOCKED'; fi
    echo "Required not completed: $((17-pass-fail))"
    echo '=== END AWX-012C.3.6.3 R02 ==='
}
trap finish EXIT
echo '=== BEGIN AWX-012C.3.6.3 R02 ==='
echo 'Target: ubuntu-awx-01 (172.16.0.17)'
date -u +%FT%TZ
# Named checks suppress raw output; guard failures stop dependent queries.
check() {
    local name="$1"; shift
    if timeout 30s "$@" >/dev/null 2>&1; then
        echo "PASS: $name"; pass=$((pass+1)); return 0
    else
        echo "FAIL: $name"; fail=$((fail+1)); return 1
    fi
}
check 'Target hostname and LAN address' bash -o pipefail -c '
[[ "$(hostname -s)" == ubuntu-awx-01 ]] &&
ip -4 -o addr show dev eth0 | awk "{print \$4}" | grep -Fxq 172.16.0.17/24
' || exit 1
sudo -v || { echo 'BLOCKED: sudo authentication'; exit 1; }
# Compare current state to accepted existing-VM baseline, not future release choice.
check 'Ubuntu release' bash -c '. /etc/os-release; [[ "$ID" == ubuntu && "$VERSION_ID" == 24.04 ]]'
check 'LAN default route' bash -o pipefail -c 'ip -4 route show default | grep -Eq "^default via 172\.16\.0\.1 dev eth0( |$)"'
check 'Binary matches accepted observed fingerprint' bash -o pipefail -c 'sudo -n sha256sum /usr/local/bin/k3s | grep -Eq "^265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda "' || exit 1
check 'K3s version' bash -o pipefail -c '/usr/local/bin/k3s --version | grep -Eq "^k3s version v1\.37\.2\+k3s1 "'
check 'Service active' systemctl is-active --quiet k3s.service
check 'Service enabled' bash -c '[[ "$(systemctl is-enabled k3s.service)" == enabled ]]'
# V08 deferred until local kubeconfig and node guards pass.
# Verify mount identity independently of the dependency declaration.
check 'Dedicated ext4 UUID and read-write mount' python3 -I -c '
import subprocess,json
d=json.loads(subprocess.check_output(["findmnt","--json","--mountpoint","/var/lib/awx-postgresql","-o","TARGET,SOURCE,FSTYPE,UUID,OPTIONS"]))
m=d["filesystems"]; assert len(m)==1
x=m[0]; assert x["target"]=="/var/lib/awx-postgresql" and x["fstype"]=="ext4"
assert x["uuid"]=="532571bf-d66d-4b59-8d99-2bdaca4e3253" and "rw" in x["options"].split(",")
root=subprocess.check_output(["findmnt","-n","-o","UUID","--mountpoint","/"],text=True).strip()
assert root and root!=x["uuid"]
'
check 'Effective RequiresMountsFor and exact dependency tokens' python3 -I -c '
import subprocess
def prop(p): return subprocess.check_output(["systemctl","show","k3s.service","-p",p,"--value"],text=True).strip()
u=subprocess.check_output(["systemd-escape","--path","--suffix=mount","/var/lib/awx-postgresql"],text=True).strip()
assert "/var/lib/awx-postgresql" in prop("RequiresMountsFor").split()
for p in ["Requires","After"]:
    tokens=[t.strip(chr(34)).replace(chr(92)*2,chr(92)) for t in prop(p).split()]
    assert u in tokens
assert subprocess.check_output(["systemctl","is-active",u],text=True).strip()=="active"
'
check 'Kubeconfig regular root-owned mode 600' sudo -n python3 -I -c '
import os,stat
s=os.lstat("/etc/rancher/k3s/k3s.yaml")
assert stat.S_ISREG(s.st_mode) and s.st_uid==0 and s.st_gid==0 and stat.S_IMODE(s.st_mode)==0o600
' || exit 1
# Local API guard: never emit kubeconfig, never use ambient context or proxy.
check 'Local kubeconfig endpoint and auth guard' sudo -n env -i PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/root LC_ALL=C python3 -I -c '
import subprocess,json
d=json.loads(subprocess.check_output(["/usr/local/bin/k3s","kubectl","--kubeconfig=/etc/rancher/k3s/k3s.yaml","config","view","--minify","-o","json"]))
assert len(d["clusters"])==len(d["users"])==1
c=d["clusters"][0]["cluster"]; u=d["users"][0]["user"]
assert c["server"]=="https://127.0.0.1:6443" and not c.get("proxy-url") and not c.get("insecure-skip-tls-verify")
assert not u.get("exec") and not u.get("auth-provider")
' || exit 1
k=(sudo -n env -i PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/root LC_ALL=C /usr/local/bin/k3s kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml --server=https://127.0.0.1:6443 --request-timeout=15s)
# JSON assertions run in Python; only named results are emitted.
api_check() {
    local label="$1" code="$2"; shift 2
    if timeout 25s "${k[@]}" "$@" 2>/dev/null | python3 -I -c "$code" >/dev/null 2>&1; then
        echo "PASS: $label"; pass=$((pass+1)); return 0
    else
        echo "FAIL: $label"; fail=$((fail+1)); return 1
    fi
}
api_check 'Expected sole local node identity' '
import json,sys
n=json.load(sys.stdin)["items"]; assert len(n)==1
x=n[0]; assert x["metadata"]["name"]=="ubuntu-awx-01"
assert any(a["type"]=="InternalIP" and a["address"]=="172.16.0.17" for a in x["status"]["addresses"])
' get nodes -o json || exit 1
# V08: complete configured startup and runtime corroboration, bounded and sanitized.
if timeout 150s sudo -n python3 -I - <<'V08PY'
import os, pathlib, subprocess, re, hashlib, sys, stat, json
stage='D02'
launcher='/usr/local/bin/k3s'
root='/var/lib/rancher/k3s/data'
expected='265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda'
def prop(p):
    return subprocess.check_output(["systemctl","show","k3s.service","-p",p,"--value"],text=True,stderr=subprocess.DEVNULL,timeout=10).strip()
# Read regular root-owned executable; reject writable group/other.
def meta(s):
    return (s.st_dev,s.st_ino,s.st_size,s.st_mtime_ns,s.st_ctime_ns,s.st_uid,s.st_gid,s.st_mode)
def inspect(p):
    with os.fdopen(os.open(p,os.O_RDONLY|os.O_NONBLOCK),"rb") as f:
        s=os.fstat(f.fileno())
        if not stat.S_ISREG(s.st_mode) or s.st_uid!=0 or s.st_gid!=0 or s.st_mode&0o022:
            raise RuntimeError()
        h=hashlib.sha256()
        for b in iter(lambda:f.read(1024*1024),b""): h.update(b)
        if meta(s)!=meta(os.fstat(f.fileno())): raise RuntimeError()
        return meta(s),h.hexdigest()
def starttime(base):
    return (base/"stat").read_text().rsplit(")",1)[1].split()[19]
def guard():
    if int(prop("MainPID"))!=pid or prop("ActiveState")!="active" or starttime(base)!=start:
        raise RuntimeError()
    if os.readlink(base/"exe")!=runtime or os.path.realpath(root+"/current")!=str(pathlib.Path(runtime).parent.parent):
        raise RuntimeError()
    if meta(os.stat(base/"exe"))!=rm or meta(os.stat(runtime))!=cm or meta(os.stat(launcher))!=lm:
        raise RuntimeError()
def require(ok,label):
    if not ok:
        print("V08 FAIL:",label)
        raise RuntimeError()
try:
    pid=int(prop("MainPID"))
    if pid<=0: raise RuntimeError()
    base=pathlib.Path("/proc")/str(pid)
    print("D02 MainPID:",pid)
    stage="D03"
    start=starttime(base)
    runtime=os.readlink(base/"exe")
    if not re.fullmatch(re.escape(root)+r"/[0-9a-f]{64}/bin/k3s",runtime):
        raise RuntimeError()
    if os.path.realpath(runtime)!=runtime or os.path.realpath(launcher)!=launcher:
        raise RuntimeError()
    if not os.path.islink(root+"/current"): raise RuntimeError()
    lm,lh=inspect(launcher)
    rm,rh=inspect(base/"exe")
    cm,ch=inspect(runtime)
    if lh!=expected or rm!=cm or rh!=ch: raise RuntimeError()
    if not re.search(r"(?:^|[ {;])path=/usr/local/bin/k3s(?:\s|;|$)",prop("ExecStart")):
        raise RuntimeError()
    guard()
    print("D03 PASS: launcher baseline, runtime candidate, current link and stable service identity")
    print("V08.01 PASS: executable identity")
    unit=prop("ExecStart")
    # Require the exact approved serialized argv, not merely substrings.
    m=re.fullmatch(r"\{\s*path=/usr/local/bin/k3s\s*;\s*argv\[\]=([^;]+);[^{}]*\}",unit)
    require(m is not None,"unit serialization")
    args=m.group(1).split()
    require(args==["/usr/local/bin/k3s","server","--disable","traefik","--disable","servicelb","--node-ip","172.16.0.17","--write-kubeconfig-mode","600"],"approved exact argv")
    for i in range(2,7): print("V08.%02d PASS: approved unit configuration"%i)
    # Conservative allowlist: no K3S_ overrides except known non-config values.
    env=dict(x.split(b"=",1) for x in (base/"environ").read_bytes().split(b"\0") if b"=" in x)
    require(not any(k.startswith(b"K3S_") for k in env),"unexpected K3S environment key")
    require(not os.path.lexists("/etc/rancher/k3s/config.yaml"),"default config")
    require(not list(pathlib.Path("/etc/rancher/k3s/config.yaml.d").glob("*.yaml")),"config drop-ins")
    require(not prop("NeedDaemonReload")!="no","unit reload pending")
    print("V08.07 PASS: bounded running environment/config review")
    cfg="/etc/rancher/k3s/k3s.yaml"
    ks=os.lstat(cfg)
    if not stat.S_ISREG(ks.st_mode) or ks.st_uid!=0 or ks.st_gid!=0 or stat.S_IMODE(ks.st_mode)!=0o600:
        raise RuntimeError()
    if os.path.realpath(cfg)!=cfg: raise RuntimeError()
    print("V08.09 PASS: kubeconfig metadata")
    # Minimal environment avoids proxy and ambient Kubernetes overrides.
    cleanenv={"PATH":"/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","HOME":"/root","LC_ALL":"C"}
    cmd=[launcher,"kubectl","--kubeconfig="+cfg]
    def query(args,api=False):
        guard()
        if meta(os.lstat(cfg))!=meta(ks): raise RuntimeError()
        flags=["--server=https://127.0.0.1:6443","--request-timeout=15s"] if api else []
        return json.loads(subprocess.check_output(cmd+flags+args,env=cleanenv,stderr=subprocess.DEVNULL,timeout=25))
    d=query(["config","view","--minify","-o","json"])
    if len(d["clusters"])!=1 or len(d["users"])!=1: raise RuntimeError()
    c=d["clusters"][0]["cluster"]; u=d["users"][0]["user"]
    if c["server"]!="https://127.0.0.1:6443" or c.get("proxy-url") or c.get("insecure-skip-tls-verify") or u.get("exec") or u.get("auth-provider"):
        raise RuntimeError()
    print("D08 local API configuration guard: PASS")
    n=query(["get","nodes","-o","json"],True)["items"]
    if len(n)!=1 or n[0]["metadata"]["name"]!="ubuntu-awx-01" or not any(a["type"]=="InternalIP" and a["address"]=="172.16.0.17" for a in n[0]["status"]["addresses"]):
        raise RuntimeError()
    print("V08.08 PASS: local node IP")
    names=[x["metadata"]["name"] for x in query(["-n","kube-system","get","deployments,daemonsets,services","-o","json"],True)["items"]]
    require(not any(x=="traefik" or x.startswith("traefik-") for x in names),"Traefik named resources")
    print("V08.10 PASS")
    require(not any(x.startswith("svclb-") for x in names),"ServiceLB named resources")
    print("V08.11 PASS")
    guard()
    if meta(os.lstat(cfg))!=meta(ks): raise RuntimeError()
    print("V08.12 PASS: final identity consistency")
except Exception as e:
    print("V08 collection failed:",type(e).__name__)
    sys.exit(1)
V08PY
then echo 'PASS: V08 configured startup and operational corroboration'; pass=$((pass+1)); else echo 'FAIL: V08 configured startup and operational corroboration'; fail=$((fail+1)); exit 1; fi
api_check 'API readyz returns ok' 'import sys; assert sys.stdin.read().strip()=="ok"' get --raw=/readyz
api_check 'Node Ready, control-plane, version and runtime' '
import json,sys
n=json.load(sys.stdin); s=n["status"]
assert "node-role.kubernetes.io/control-plane" in n["metadata"]["labels"]
assert any(c["type"]=="Ready" and c["status"]=="True" for c in s["conditions"])
assert s["nodeInfo"]["kubeletVersion"]=="v1.37.2+k3s1"
assert s["nodeInfo"]["containerRuntimeVersion"]=="containerd://2.3.7-k3s1"
' get node ubuntu-awx-01 -o json
api_check 'Required system deployments available' '
import json,sys
d={x["metadata"]["name"]:x for x in json.load(sys.stdin)["items"]}
for name in ["coredns","local-path-provisioner","metrics-server"]:
    x=d[name]; s=x["status"]; r=x["spec"].get("replicas",1)
    assert r>=1 and s.get("observedGeneration",0)>=x["metadata"]["generation"]
    assert s.get("readyReplicas",0)==r and s.get("availableReplicas",0)==r
' -n kube-system get deployments -o json
api_check 'Approved storage classes and sole default' '
import json,sys
d={x["metadata"]["name"]:x for x in json.load(sys.stdin)["items"]}
def default(x):
    a=x["metadata"].get("annotations",{})
    return any(a.get(k)=="true" for k in ["storageclass.kubernetes.io/is-default-class","storageclass.beta.kubernetes.io/is-default-class"])
assert [n for n,x in d.items() if default(x)]==["local-path"]
for n,p,r in [("local-path","rancher.io/local-path","Delete"),("awx-postgresql","kubernetes.io/no-provisioner","Retain")]:
    x=d[n]; assert x["provisioner"]==p and x["reclaimPolicy"]==r
    assert x["volumeBindingMode"]=="WaitForFirstConsumer" and not x.get("allowVolumeExpansion",False)
' get storageclass -o json
# Optional observations: no raw firewall rules or environment contents.
echo '--- Informational observations ---'
if command -v ufw >/dev/null; then
    if status=$(timeout 15s sudo -n ufw status verbose 2>/dev/null); then
        printf '%s\n' "$status" | awk '/^Status: (active|inactive)$/ {print; found=1} END {if(!found) print "UFW status: unrecognized"}'
    else echo 'UFW status: unavailable (informational)'; fi
else echo 'UFW absent (informational)'; fi
sudo -n python3 -I -c '
import os
print("K3s service environment file present:",os.path.exists("/etc/systemd/system/k3s.service.env"))
print("Default config file present:",os.path.exists("/etc/rancher/k3s/config.yaml"))
' 2>/dev/null || echo 'Configuration source indicators unavailable'
echo 'Effective environment/config precedence and CNI backend not established by these checks.'
(( fail == 0 && pass == 17 ))
AWX_OP_R02
)
if ! bash -n <<< "$SCRIPT"; then echo 'Bash syntax FAIL'; exit 1; fi
echo 'Bash syntax PASS'
if ! python3 -I -c '
import sys,re
s=sys.stdin.read()
blocks=re.findall(r"python3 -I -c \x27(.*?)\x27",s,re.S)
blocks+=re.findall(r"api_check \x27[^\x27]*\x27 \x27(.*?)\x27",s,re.S)
blocks+=re.findall(r"<<\x27V08PY\x27\n(.*?)\nV08PY",s,re.S)
if len(blocks)!=11: print("Unexpected Python block count:",len(blocks)); sys.exit(1)
for i,b in enumerate(blocks): compile(b,"<embedded %d>"%i,"exec")
print("Python syntax PASS:",len(blocks),"blocks")
' <<< "$SCRIPT"; then echo 'Python syntax FAIL'; exit 1; fi
bash -c "$SCRIPT"
rc=$?
echo "Operational script exit code: $rc"
if (( rc == 0 )); then echo 'EXECUTION WRAPPER: PASS'; else echo 'EXECUTION WRAPPER: FAIL'; fi
exit "$rc"
)
```

### F.4.16 Operational R02 authorization and actual execution — 2026-12-03

User accepted formal diagnostic supersession, complete operational R02, 17 groups, 12 V08 subchecks, safety improvements and limitations, and authorized execution on ubuntu-awx-01 as deploy. Published F.4.15 script supplied unchanged. Actual user output at 2026-12-03T23:08:02Z: Bash syntax PASS; Python syntax PASS: 11 blocks. Target ubuntu-awx-01 (172.16.0.17). All required groups PASS: target hostname/LAN address, Ubuntu release, LAN default route, accepted observed binary fingerprint, K3s version, service active, service enabled, dedicated ext4 UUID/read-write mount, effective RequiresMountsFor/exact dependency tokens, kubeconfig regular root-owned mode 600, local kubeconfig endpoint/auth guard, expected sole local node identity, V08 configured startup/operational corroboration, API readyz ok, node Ready/control-plane/version/runtime, required system deployments available, approved storage classes/sole default. MainPID 945; D03 PASS launcher baseline/runtime candidate/current link/stable service identity. V08.01 executable identity PASS; V08.02–06 approved unit configuration PASS; V08.07 bounded running environment/config review PASS; V08.09 kubeconfig metadata PASS; local API guard PASS; V08.08 local node IP PASS; V08.10 and .11 PASS; V08.12 final identity consistency PASS. Informational UFW Status: inactive; service environment file present True; default config file present False; effective environment/config precedence and CNI backend not established. Required PASS 17, FAIL 0, exit 0, not completed 0; OPERATIONAL CHECKS PASS (limited scope); wrapper exit 0 PASS; complete markers received.

R02 actual operational verification PASS on existing VM, awaiting explicit acceptance and R01 supersession. F-F08 and F-F09 corrective verification PASS, proposed closure of verification-design defects only; final disposition pending user acceptance and cumulative register reconciliation. F-F07 previously explained/accepted, cumulative disposition pending. No infrastructure remediation reported. No clean-rebuild acceptance, trusted provenance, historical launch proof, exhaustive override review, CNI validation, reboot/negative storage tests, PV/PVC or AWX application verification established here. The R02 comment about known K3S_ exceptions is inaccurate: implementation rejects every K3S_ key; actual check passed. Preserve exact executed script; clarify comment in future controlled revision if needed. Nine Appendix F findings, 28 existing open requirements retained. C.3.6.4 remains blocked pending acceptance and reconciliation. No new execution authorized.

### F.4.17 Final operational acceptance — 2026-12-03

User explicitly accepted 17/17 groups, 12/12 V08 subchecks, syntax and runtime evidence, documentation and limitations. R01 superseded; R02 current verified existing VM only. F-F08 and F-F09 CLOSED for verification-design defects only. Evidence F.4.2, F.4.6, F.4.10, F.4.13–16. No clean rebuild requirements closed. F-F01–07 dispositions remain for cumulative review; 28 existing open requirements retained. Master rebuild index AWX-006 remains BLOCKED. Exact executed code preserved including inaccurate K3S_ comment; no new execution authorized.

### F.5 AWX-012C.3.6.4 — pinned version, installer and binary provenance policy (review draft)

Classification REQUIRED for repeatable manual AWX deployment under ARCH-AWX-001 and ARCH-ENV-001. Target for future installation: explicitly authorized AWX rebuild VM only; preparation/research from development workstation, no live AWX changes. Existing v1.37.2+k3s1 and observed launcher digest are historical evidence, not approved future pins. F-F04 remains open. No installer execution or download on guest authorized.

| Gate | Required evidence and acceptance |
|---|---|
| P01 | Explicitly approve exact K3s tag, Linux amd64, Ubuntu/kernel and AWX Operator/AWX compatibility; record upstream support and known issues, distinguish tested from documented compatibility. |
| P02 | Select immutable installer source commit from official k3s-io/k3s repository; verify commit/tag association independently, record exact URL, commit and SHA256 of installer bytes; do not use mutable get.k3s.io or pipe curl to shell. |
| P03 | Select exact release binary and architecture checksum asset from official release; validate HTTPS, bounded downloads, redirects only to approved upstream asset hosts, reject HTML/empty/truncated content and unexpected names. |
| P04 | Parse exactly one checksum record for expected binary; validate 64 hex digits, compare computed digest; reject duplicate/missing records or mismatch. Independently approve expected digest from trusted release metadata; checksum from same origin alone is integrity, not independent authenticity. |
| P05 | Assess upstream signature/attestation availability for selected release; verify against approved trust roots if available; otherwise document residual trust in upstream HTTPS/release account and obtain explicit approval before installation. No invented signature claims. |
| P06 | Inspect pinned installer behavior and supported offline/skip-download and skip-start controls; stage verified bytes in root-controlled location, rehash before use, ensure no unexpected downloads or automatic service start. Exact invocation belongs to C.3.6.5 after review. |
| P07 | Record sanitized manifest: tag, architecture, source URLs, commit, expected/actual hashes, byte sizes, UTC time, verification outcomes, compatibility rationale, approval, tool versions; never tokens or credentials. Preserve immutable evidence. |
| P08 | Independent verifier checks manifest against approved inputs and staged bytes; negative fixtures for HTML, wrong architecture, duplicate/missing checksum, digest mismatch, unapproved redirect, missing approval, changed installer and missing provenance evidence. Any failure blocks installation. |

Proposed sequence: approve compatibility/pins and trust policy; prepare workstation-only acquisition/verification procedure with syntax validation; review and authorize execution separately; record actual results; only then prepare guarded installation C.3.6.5. No current version selection, external source verification, artifact acquisition or tests performed in this draft. No script yet: exact approved pins and trust inputs required before a complete executable revision can be prepared. Historical installer bytes cannot be retroactively proven by a fresh download. No change to current AWX, PKI, reference or target VMs. Next: user review of policy and authorization of source/compatibility research, not installation.

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](../architecture/Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. F.5 integration: K3s first implementation, P01–P08 retained; C.3.6.4.1 research awaits design acceptance and authorization. Existing R02 unchanged; F-F04 open.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](../architecture/Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING; R01 historical at 7c0714d658f613964f4e0b40bb556306c1967b55. K3s remains first provenance implementation F.5; temporary AWX validation later under SW-VERSION-009–014; no change to accepted operational R02 or authorization for guest execution.

## SV-D01 — formal R02 acceptance (2026-12-03)

SW-VERSION-001–014 formally accepted by user; governing design acceptance commit 87fc6964500ea4d18b8fcd8820e0807bc13df018. APPROVED DESIGN — IMPLEMENTATION PENDING. SV-D01 approval recorded; reconciliation completion tracked in cumulative checkpoint. SV-D02–14 pending; 14 lifecycle requirements unimplemented; 28 existing rebuild requirements OPEN; seven remaining Appendix F findings and two scoped closures unchanged. All prior safety gates and limitations retained. AWX-012C.3.6.4.1 research NOT AUTHORIZED; stop for review. No implementation, infrastructure changes, downloads, release promotion or transition authorized. Earlier planning and draft status statements are historical, not current authorization.

## Manual AWX scope realignment — approved 2026-12-04

Current priority: independent manual AWX creation, operational verification, recovery and complete accepted manual runbook under ARCH-AWX-001 and DOC-RUNBOOK-001. SV-D01 remains COMPLETE; R02 and SW-VERSION-001–014 remain approved design, 14 requirements unimplemented. SV-D02–14 DEFERRED UNTIL ANSIBLE PHASE; no lifecycle framework implementation prerequisite for manual AWX completion. Reproducible infrastructure framework and proposed INFRA-CONFIG-001–010 deferred, not accepted design. Automated disposable provisioning, centralized registry, portable schemas, automated regression library and lifecycle orchestration deferred. Ordinary manual exact release selection, upstream provenance, checksum/trust checks, guarded installation, independent verification, recovery and documentation retained; no safety waiver. Manual evidence may later inform Ansible but does not complete lifecycle milestones. Existing 28 OPEN rebuild requirements, seven remaining Appendix F findings and two scoped closures unchanged. Separate Documentation Framework Design phase and final handover gates retained; no Ansible transition authorized. This decision supersedes earlier sequencing statements requiring lifecycle implementation before manual AWX. AWX-012C.3.6.4.1 manual source/compatibility research NOT AUTHORIZED until separate approval. No infrastructure changes, downloads or research authorized by this reconciliation.

### F.5.1 Current manual execution plan (scope realignment)

F.5 P01–P08 retained as manual provenance review criteria, not a requirement to implement the lifecycle framework. C.3.6.4.1: research official release, architecture, compatibility and upstream installer source/trust evidence for manual rebuild; no downloads. C.3.6.4.2: review exact release, installer reference, expected checksum and trust limitations; explicit approval. C.3.6.4.3: prepare complete commented manual acquisition/check procedure, syntax review and independent verification criteria. C.3.6.4.4: separately authorized acquisition; .5 independent integrity and applicable negative checks using bounded local fixtures (not automated regression framework); .6 publish actual evidence; .7 explicit manual provenance acceptance. Exact fixture/test procedure remains for review; no P08 waiver. No new registry, artifact service, automated provisioning or framework consumer required. Historical observed version/hash are not approved future inputs; F-F04 remains OPEN and original installer provenance cannot be retroactively established. C.3.6.5 guarded installation procedure preparation; .6 dedicated filesystem and startup dependency; .7 API/node/system/network readiness; .8 restart persistence and missing/wrong storage tests only on explicitly authorized safe target; .9 cumulative finding reconciliation including D-R11; .10 manual K3s acceptance. Existing operational R02 remains verified existing VM only. Subsequent AWX operator/application, storage, access, recovery and runbook acceptance remain required. No execution authorization; stop for review.


## Local-only AWX and AWS automation direction — 2026-12-04

User direction: complete the manual AWX Installation Runbook, then independently recreate AWX as ubuntu-awx-02 from a new VM, preserving ubuntu-awx-01 as the reference. Manual rebuild, independent verification, recovery and formal acceptance remain required; no cloning or dependency on Ansible. New hostname-specific network, MAC, disk and filesystem inputs require separate approval; do not reuse historical identifiers blindly.

AWX shall be hosted exclusively on local Hyper-V, not AWS. Intended future role of ubuntu-awx-02 after manual acceptance and authorized transition: local Ansible development and orchestration controller for local testing, disposable AWS validation and eventual real AWS production. GitHub remains the authoritative source of playbooks, roles and sanitized documentation/evidence; local AWX synchronizes executable project copies. Proposed execution environments contain approved amazon.aws/community.aws collections and compatible Python AWS SDK dependencies. Credentials remain protected, never in the public repository; prefer short-lived scoped AWS authentication where feasible. AWS API provisioning can be initiated locally; private target access may require separately approved connectivity. No AWS-hosted AWX is required. Production workloads and essential monitoring/recovery must not depend on local AWX uptime.

Future design direction, not implementation approval: provision AWS validation resources on demand, verify, preserve evidence and tear down with independent cleanup checks; distinguish persistent artifacts/backups from disposable resources. Separate validation and production accounts/permissions, explicit target identity checks, production approval gates and teardown protection are proposed safeguards requiring design approval. Real production is persistent, not a disposable validation target. AWS resource charges can persist after compute stops; actual cost and resource inventory require later review. Repository layout, exact collections/versions, AWS services, authentication, connectivity, account design and controller retention decisions remain pending. No AWS artifact storage is required for Ansible source.

Phase boundary: no Ansible/AWS implementation, lifecycle framework, infrastructure changes, downloads or K3s research authorized. Existing 28 open rebuild requirements, seven remaining Appendix F findings, two scoped closures and approved SW-VERSION-001–014 design remain unchanged. SV-D02–14 and reproducible infrastructure framework remain deferred. Next step AWX-012C.3.6.4.1 remains NOT AUTHORIZED pending separate approval.


## 2026-12-09 — AWX-002.5 R01 accepted

Administrator formally accepted corrected runtime: script integrity and syntax PASS; ISO-V01–15 all PASS; acquisition explicitly authorized; mode Downloaded; final size 4080486400 bytes. Implementation `c7539dc963dff4d00c0847a33a65d484259ba541`, SHA256 `1B5D4EB343840F65B25AB5224D753DE29CEBC0C2D20F1EB3D31797A39369208E`. Initial lock overload failure retained in prior checkpoint. Approved signing fingerprint 843938DF228D22F7B3742BC0D94AA3F0EFE21092; authenticated and permanent ISO SHA256 both 97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8. Process/User pointers agreed; machine scope unchanged. Final END marker PASS. Local paths, host identity and capacity omitted. Raw JSON not independently inspected; reuse, resume, replacement, negative paths and independent customer-host testing remain open. No VM creation or clean rebuild closure. Next AWX-002.6 — Collect and validate machine-specific parameters; design review only, execution not authorized.


## 2026-12-09 — Approved AWX-002.6–12 consolidation

Administrator approved one PowerShell implementation and one customer-facing execution procedure for AWX-002.6 through AWX-002.12. Retain all seven identifiers as internal phases with individual verification and traceability. Preserve accepted AWX-002.1–5 and executable scripts. The consolidated procedure prepares machine configuration, password hash, user-data, meta-data, Windows IMAPI CIDATA seed ISO and installation readiness evidence; original authenticated ISO remains unchanged. No VM creation, VHDX creation, host networking changes, Ubuntu installation or Ansible implementation. Detailed design begins with CON-D01 (scope and architecture); parameter register, schema, security, artifact generation, verification and recovery design remain pending. No consolidated script released or executed; explicit execution authorization required. Existing acceptance qualifications and open rebuild requirements remain unchanged.


## 2026-12-09 — CON-D01 R01 accepted

Administrator formally accepted consolidated scope and architecture CON-ARCH-001–020 subject to outstanding detailed design decisions. Governing design publication f9b9198b27b436d479a04c8a692fbdd66eca011c. Next CON-D02 — complete machine-specific parameter register, reviewing accepted AWX-002.3 R02 schema, directories and prior architecture. CON-D03–08 detailed design pending; no script development, execution, VM creation or infrastructure changes authorized. Existing acceptance qualifications and open rebuild requirements unchanged.


## 2026-12-09 — Simplified consolidated AWX-002.6–12 development

Administrator approved simplifying the remaining work to three activities: design (required inputs, configuration format, processing and expected results), development (one extensively commented PowerShell script and one customer-facing procedure), and verification (review, publication, independent verification and separately authorized execution). This supersedes the CON-D02–11 development sequence; the unaccepted 122-parameter proposal is discarded. Preserve accepted CON-D01 architecture where applicable, AWX-002.1–5 scripts, existing Seed directory and all seven internal AWX-002.6–12 identifiers. Discover reliable values, request only necessary customer inputs, use documented defaults, retain essential security, validation and safe failure handling. Defer advanced automation and lifecycle management to Ansible. Next: review one practical consolidated design. No script development or execution, VM/VHDX creation or infrastructure changes authorized by this checkpoint. Prior runtime qualifications and open rebuild requirements remain unchanged.


### AWX-002.6–12 R02 — observed execution, 2026-12-09

Customer-provided console evidence: AWX-002.6 through AWX-002.11 PASS; AWX-002.12 REVIEW_REQUIRED (installer schema pending). Invalid processor input rejected and reprompted successfully; selected interface and gateway/DNS defaults displayed; lowercase confirmation accepted; password hashing and recomputation succeeded; user-data structural round-trip, meta-data, IMAPI seed creation and mounted label/root names/bytes checks passed. R01 failures retained: empty IPv4 terminated; later password phase failed with exact cause unconfirmed. No credentials, network identifiers or raw configuration published. Local artifacts not independently inspected. Full retry coverage, negative tests, reuse/replacement, independent host and actual installer validation remain open. User accepted proceeding to AWX-002.12 schema validation. No VM creation authorized; AWX-003 blocked pending readiness.


### 2026-12-09 — Research closure and installation candidates

User approved research closure and actual installer acceptance at AWX-003. Research conclusion 8108db7877cfe43f8e9a86d5de7a23cafe53051a. Preparation R03 31e38b1a12924eb0ff7d5f0a33c305ccb8f11b1e SHA256 206152A846E979C961AA9AF110726623020BA993406B420D5B9119482B01CD1E; VM creation R01 27bc971f8fb3e61ff9b1d0a2677db2aab0e5fe5d SHA256 C6911B2137ACE747AA4261D2607FE1A2EA1BB964047EDD87FB2AFCDBEF16683A; runbook fe8c9015bd40cd6ffd627e6aa75ad3906d37e728. All immutable/main content verified. Next execute R03 then AWX-003 only after readiness. No VM created by assistant. R03 retains incomplete retry coverage; both candidates require Windows runtime testing. Post-install checks manual; no clean rebuild acceptance. Research POC login and SSH observed historically, no formal unattended certification.


### 2026-12-09 — Password transport defect and restart

R03 observed all preparation phases PASS; AWX-003 R01 reached Ubuntu 24.04.5 console with expected hostname after manual autoinstall authorization, but console authentication failed. Public fixed-salt diagnostic demonstrated CRLF/LF divergence; Linux OpenSSL independently reproduced both exact hashes. R04 explicitly sets LF in both password operations and adds known-answer gate. Corrected authentication not yet demonstrated. User authorized failed test VM recreation; reset candidate archives OS disk rather than deleting it, verifies identity/configuration/off state and single disk, requires explicit confirmation. No VM changes executed by assistant. Published reset a548d158ddc2959b571aaa67c144f62265c6894b, R04 4538c0a374ba3151fe39aeb5fd1cda76c355adf1, AWX-003 R02 fc11011efd1f7df33ef9c352bad221074553aa98, runbook 1e6775854605bac47f31e5d7eef9aef9bd286bb9; immutable/main verified. Next shut down failed VM, execute reset, R04, then AWX-003 R02. Runtime tests pending; no clean rebuild acceptance. Prior R03/R01 superseded. No private identifiers or credentials included in this update.


### Reset R03 — resume after empty directory failure

Reset R02 removed VM registration and OS disk; read-only diagnostic confirmed database disk absent and only two nested empty directories remained. R03 supports resuming when both VM and OS disk are absent; refuses an orphan OS disk, files and reparse points. Removes empty directories bottom-up, preserves configuration and invalidates readiness. Requires DELETE followed by VM name. Supersedes Reset R02. Runtime verification pending. Commit 29dda396d557019b656c03181d6795444d29c73e; SHA256 FE5ED806BB16A9FC44ADECE7733822050E7021E6FE8A7F101C6F200943B59620.


### Reset R03 runtime verification — PASS

Observed customer execution: script integrity and syntax PASS, explicit DELETE confirmation, RESET PASS. Following R02 partial removal, R03 completed residual empty-directory cleanup and readiness invalidation according to its success path. Saved configuration retained. This validates the observed resume path, not every reset branch; raw local files not independently inspected. Next execute AWX-002.6–12 R04 from the runbook, require known-answer test and READY_FOR_INSTALLATION before AWX-003 R02. No private paths or credentials published.


## Archived installation procedure revisions — 2026-12-09

Historical reference only; do not execute. Exact former runbook preserved at [immutable revision](https://github.com/jshealysh/secureheadway-infrastructure/blob/45b617013e40a723ff0bf87f3d56e0fa5509fbf7/documentation/installation/AWX-Installation-Runbook.md). Superseded procedures and observations removed from active runbook:

### AWX-002.6–12 — Prepare and verify machine-specific installation configuration and NoCloud seed

One PowerShell procedure will collect and validate machine-specific settings, securely generate the Linux account password hash, generate and validate user-data and meta-data, create and verify the CIDATA seed ISO using Windows IMAPI, and verify installation readiness. The original authenticated Ubuntu ISO remains unchanged. The seven internal phases are not separate customer execution steps. Execution instructions are not yet available. Do not create or start a VM at this stage.


The consolidated procedure will reuse the existing installation configuration and Seed directory, discover host information, request remaining required installation inputs, securely generate the password hash and NoCloud files, create and verify the seed ISO, and report readiness. Use documented defaults for virtual hardware policies. One execution block will be supplied after development and verification; no VM creation occurs here.


## AWX-002.6–12 R01 — Development test procedure

Run in elevated Windows PowerShell 5.1 x64 on the Hyper-V host. Requires accepted AWX-002.1–5, Git for Windows 2.56.1.2 or later in Program Files, and the existing configuration pointer. Confirm VM resources, disk paths, external switch, MAC/IP availability, Linux identity, regional settings and SSH method. Key mode currently requires an Ed25519 .pub file; password requires 12–128 printable ASCII characters. Confirm local file replacement when prompted. The script generates protected seed files and VMConfiguration.json, verifies mounted ISO contents and writes REVIEW_REQUIRED evidence. No VM or VHDX creation. Do not proceed to AWX-003 until installer compatibility and test results are reviewed. Share only sanitized BEGIN/END and phase results, never user-data or credentials. On failure stop and report the failing phase; rerun only after correction.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/22de98f4708e4b26c6a32ddf705619ab8dfc9618/documentation/installation/installation-runbook-scripts/AWX-002.6-12-R01.ps1'
$expected = '427C98DC62E8B9060F4C3AB14EAF52C6D2EDA75E87EE7CFBDB8EF06676BE0661'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'AWX-002.6-12-R01.ps1'
try {
    Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
    $tokens = $null; $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
    if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
    Write-Host 'Script integrity and syntax: PASS'
    & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```


### AWX-002.6–12 R02 — Current development retest

Supersedes R01 execution pin. R01 reached AWX-002.6 PASS, then AWX-002.7 FAIL; exact cause not established. R02 removes minimum password length and retries empty, mismatched and unsupported password input, numeric/choice input, IPv4 syntax, DNS syntax, switch, identity and regional syntax. Cross-field, path, MAC and SSH key errors may still terminate; full retry coverage remains open. Password transport remains printable ASCII, maximum 256 characters. Network defaults are discovered where available. No VM creation. Runtime and installer schema verification pending; expected final status REVIEW_REQUIRED.

Script commit: `edb91a314145fba61c7f74d53369dfc9db230b5b`; SHA256: `22DCAD387A686F40371B4518E0585CEAAC8133DA47635FAA485C876343F1163C`.

Use elevated Windows PowerShell 5.1 x64. Execute only this block:

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/edb91a314145fba61c7f74d53369dfc9db230b5b/documentation/installation/installation-runbook-scripts/AWX-002.6-12-R02.ps1'
$expected = '22DCAD387A686F40371B4518E0585CEAAC8133DA47635FAA485C876343F1163C'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'AWX-002.6-12-R02.ps1'
try {
    Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
    $tokens = $null; $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
    if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
    Write-Host 'Script integrity and syntax: PASS'
    & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```
Return sanitized phase results only; never share password, hash or seed contents.


### AWX-002.6–12 R02 — observed execution, 2026-12-09

Customer-provided console evidence: AWX-002.6 through AWX-002.11 PASS; AWX-002.12 REVIEW_REQUIRED (installer schema pending). Invalid processor input rejected and reprompted successfully; selected interface and gateway/DNS defaults displayed; lowercase confirmation accepted; password hashing and recomputation succeeded; user-data structural round-trip, meta-data, IMAPI seed creation and mounted label/root names/bytes checks passed. R01 failures retained: empty IPv4 terminated; later password phase failed with exact cause unconfirmed. No credentials, network identifiers or raw configuration published. Local artifacts not independently inspected. Full retry coverage, negative tests, reuse/replacement, independent host and actual installer validation remain open. User accepted proceeding to AWX-002.12 schema validation. No VM creation authorized; AWX-003 blocked pending readiness.


### AWX-002.12 — R02 observed result and schema research

R02 observed AWX-002.6–11 PASS, AWX-002.12 REVIEW_REQUIRED. Canonical documents a JSON schema and a Linux pre-validator (https://canonical-subiquity.readthedocs-hosted.com/en/latest/howto/autoinstall-validation.html). Identify the Subiquity revision embedded in the authenticated original ISO before selecting a matching schema. Do not use latest main as release-specific evidence. Use existing Windows tools for read-only media discovery; no new dependencies or VM creation authorized. Validate actual local user-data without publishing credential-bearing content; schema success is not runtime installation success. Full input retry and reuse tests remain open. AWX-003 remains blocked.


## Current execution procedure — R03 preparation and AWX-003 R01 (2026-12-09)

Supersedes prior R02 execution and schema gate. Run on elevated Windows PowerShell 5.1 on Hyper-V host. Complete AWX-002.1–5 first. Review existing configuration defaults, verify unused IP/MAC and DHCP exclusions, supply Linux password interactively. No formal customer acceptance document required. R03 checks pre-installation readiness only; actual installer acceptance is tested in AWX-003. Existing R02 partial retry coverage remains; R03 not runtime tested.

### Step 1 — Prepare configuration and seed

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/31e38b1a12924eb0ff7d5f0a33c305ccb8f11b1e/documentation/installation/installation-runbook-scripts/AWX-002.6-12-R03.ps1'
$expected = '206152A846E979C961AA9AF110726623020BA993406B420D5B9119482B01CD1E'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'install.ps1'
try {
 Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
 $tokens=$null; $errors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
 if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
 Write-Host 'Script integrity and syntax: PASS'
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```

Require END READY_FOR_INSTALLATION. Do not proceed on error. Do not share seed contents or passwords.

### Step 2 — Create and start Ubuntu VM

Confirm destination paths are unused, parent directories exist, LAN identity and resources are available. Only OS disk is created; database disk deferred. First confirmation authorizes creation, second authorizes boot. If partial failure occurs, stop and inspect; no automatic deletion or overwrite.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/27bc971f8fb3e61ff9b1d0a2677db2aab0e5fe5d/documentation/installation/installation-runbook-scripts/AWX-003-R01.ps1'
$expected = 'C6911B2137ACE747AA4261D2607FE1A2EA1BB964047EDD87FB2AFCDBEF16683A'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'install.ps1'
try {
 Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
 $tokens=$null; $errors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
 if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
 Write-Host 'Script integrity and syntax: PASS'
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```


## CURRENT procedure — corrected password transport and failed installation restart

Supersedes R03 and AWX-003 R01; do not execute those revisions. R03 preparation passed and installed Ubuntu reached expected console hostname, but login failed. Windows CRLF and LF hashes differed with public DiagnosticTest123! and AWXTestSalt; independently reproduced with Linux OpenSSL. Both R04 customer password operations explicitly use LF and a public known-answer test gates hashing. Actual authentication remains pending. No actual password or private host identifiers published.

### Restart only after a failed disposable VM installation

Skip reset for a fresh installation. For failed test VM, use Hyper-V Manager Shut Down (not Save); if unavailable, use Turn Off only after confirming installer has finished and no writes are in progress. Reset verifies recorded VM ID, configuration digest, sole OS disk, off state, no checkpoints and no other VM sharing disk. Type RESET followed by configured VM name only after reviewing paths. VM registration is removed; OS disk and remaining configuration directory archived beside originals, readiness record archived. Retain archive privately; it contains credentials and installed data. Stop on partial failure; do not rerun blindly. No database disk deletion. No automatic archive deletion.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/a548d158ddc2959b571aaa67c144f62265c6894b/documentation/installation/installation-runbook-scripts/AWX-003-Reset-R01.ps1'
$expected = '970B55C9AD5E984F0BE0C768A850FB8B6CDC41CF53297E0C0DAE08CA72CDA413'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'install.ps1'
try {
 Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
 $tokens=$null; $errors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
 if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
 Write-Host 'Script integrity and syntax: PASS'
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```

Require RESET PASS before continuing.


### Superseding reset procedure — permanent removal

User elected permanent removal of failed disposable VM and OS disk, not archiving. Reset R02 bbb85349fe19b483a2e1a0d4a9eb46f3a6022d62, SHA256 13F71EFF546A2C723A7ED4323B9C4AEC09607CD0AF0AFC5872AA4EBD509E311E, supersedes Reset R01 only. Shut down VM first; verify displayed disk path; type DELETE followed by configured VM name. Preserves installation configuration and verification records; removes VM registration, verified OS disk and empty VM directory only. Stop on partial failure or nonempty directory; do not rerun blindly. R04 preparation and AWX-003 R02 unchanged. Runtime testing pending.

```powershell
$ErrorActionPreference = 'Stop'
$uri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/bbb85349fe19b483a2e1a0d4a9eb46f3a6022d62/documentation/installation/installation-runbook-scripts/AWX-003-Reset-R02.ps1'
$expected = '13F71EFF546A2C723A7ED4323B9C4AEC09607CD0AF0AFC5872AA4EBD509E311E'
$dir = Join-Path $env:TEMP ('AWX-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$file = Join-Path $dir 'install.ps1'
try {
 Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $file
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Checksum mismatch.' }
 $tokens=$null; $errors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
 if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
 if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -cne $expected) { throw 'Pre-execution checksum mismatch.' }
 & $file
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
```




### R04 runtime verification — READY_FOR_INSTALLATION

Observed customer execution after successful Reset R03: saved configuration defaults reused, network inventory confirmed, replacement authorized, AWX-002.6 PASS, PWD-V05 LF known-answer test PASS on Windows, AWX-002.7 password hash PASS, AWX-002.8 structural round-trip PASS, AWX-002.9 metadata PASS, AWX-002.10 seed creation PASS, AWX-002.11 mounted label/root names/bytes PASS, AWX-002.12 pre-installation readiness PASS; final READY_FOR_INSTALLATION. Instance ID retained. No credentials, hashes of credential-bearing artifacts, or private configuration identifiers published. Raw local artifacts not independently inspected. Actual installer acceptance and console/SSH authentication pending AWX-003 R02; no clean rebuild closure. Next execute current AWX-003 R02 from consolidated runbook.


## 2026-12-09 — AWX-003 R02 runtime completion

Status: PASS for the observed local manual installation; full clean rebuild remains open. Preparation R04 (4538c0a374ba3151fe39aeb5fd1cda76c355adf1) passed its LF known-answer gate and readiness checks. Installation R02 (fc11011efd1f7df33ef9c352bad221074553aa98) was executed from the runbook as reported by the operator. The previous console authentication failure did not recur; console login and sudo succeeded. Manual autoinstall authorization is retained; unattended installation is not certified.

| Verification | Evidence / result |
|---|---|
| OS identity | Ubuntu 24.04.5 LTS, x86-64, Microsoft virtualization, expected hostname; PASS |
| Console and sudo | Successful; PASS |
| Installation media and firmware | Operator screenshots: both DVD media None, Ubuntu shimx64.efi first, Secure Boot enabled; PASS |
| Network configuration | Configured static IPv4/prefix, gateway and DNS matched; PASS |
| Network connectivity | Gateway and external IPv4 each 4/4 replies, zero loss; DNS resolution successful; PASS |
| Storage | Sole 80 GiB OS disk, 1 GiB EFI, 78.9 GiB root, ext4 read/write; database disk absent; PASS |
| Cloud-init | Privileged status disabled-by-marker-file, no reported errors or recoverable errors; PASS for current state |
| SSH | Remote login reported; service active, socket enabled/active, reciprocal trigger relationship, TCP 22 listening IPv4/IPv6; PASS |
| Restart persistence | Operator confirmed successful SSH reconnection after VM restart; subsequent storage, SSH and DNS output supplied; PASS by operator confirmation |

The runbook now recognizes socket activation and includes detailed media removal, UEFI, network, host-key and restart checks: commit 8f0377ff9e63c65c0a1dea8a897e1714a109daec. No executable script changes. The observed authentication defect is closed for this installation; the exact failed account hash was not independently examined. Host-side R02 transcript, explicit boot-ID comparison, host-key comparison, exact remote authentication method, automatic checkpoint setting and raw installer logs were not supplied; do not claim independent verification of these items. HTTPS/package access, independent customer-host tests, full retry/negative/reset branch coverage and cumulative clean rebuild remain open. No credentials, private network identifiers, host fingerprints, machine/boot IDs or raw logs included in this entry. No infrastructure changes by assistant.

Next: AWX-004 dedicated database disk configuration, pending design/development/verification; no disk creation or attachment authorized by this closure. Manual AWX scope remains in force; Ansible and reproducibility work deferred. Pause at this checkpoint.


## 2026-12-09 — Alternative storage location regression and R05 correction

Operator retest of R04 with alternative local storage locations and increased database capacity failed after parameter collection: "Select a path with an existing parent directory." Read-only diagnostic confirmed one required parent absent and another present. Root cause: R04 required all destination parents to exist and terminated instead of supporting new storage locations. User directed automatic parent creation, without separate per-directory prompts.

R05 validates local fixed drives, unused targets, existing ancestor types, reparse points, parent/target overlap and capacity; lists distinct parents and creates missing ones only after overall confirmation. Rechecks parents and target absence; no VM/VHDX creation or existing data deletion by the new path logic. Empty parents may remain on later failure. Existing password transport retained. Other interactive validation limitations remain. AWX-003 R03 changes readiness revision gate to R05 and report revision to R03; reset unchanged. Current runbook replaces old executable pins.

- Preparation R05: 72bb38d0ae6b014d9e7a239f13fe42d2cee23a69; SHA256 942A4248BD57BC979DB1A87811491D3540863B92CD98E406070E54C993893CB2.
- VM creation R03: 2e0b45e0e5c0b804afa62f440503b89a16051c1d; SHA256 FB1490F6B08B733D432988445AF3CC77FE34E7A0D3603350CD9FA643ABF9EC73.
- Runbook: b61491b57a533dfccfac7fd4bbf03a0442bf9440.

Immutable/main content verified; Windows PowerShell runtime and syntax validation pending operator retest. Previous local installation PASS retained as historical evidence, not proof of R05. Next run R05 with missing parent intact, require PATH PASS and READY_FOR_INSTALLATION; then AWX-003 R03 and post-install verification. AWX-004 deferred. No private paths or credentials included in this entry.

## 2026-12-10 — R08 preparation and R06 VM creation publication

User approved publication before final clean customer-workflow installation, followed by reset to the end of AWX-002.5 and execution from the published runbook. R08 supports native folder selection, separate directory and filename input, existing empty VM directories, shared disk parents, collision retry and combined capacity checks. Targeted storage regression V01–V12 functional PASS, V13–V15 source PASS; R04 exercised 18 simulated capacity boundaries and three parent tests. Integrated R08 preparation READY_FOR_INSTALLATION; operator confirmed native picker use; invalid OS and DB directory retry and password mismatch retry observed. Duplicate filename retry verified in controlled regression only. Independent ART-V01–V12 PASS, actual configured disk paths absent, eight artifacts unchanged, seed mounted and dismounted, ACL allowlist inspected. Effective access audit and installer acceptance not established.

- Preparation R08: 8a4b86e0b8dcbe3f75d05c601e958e6722c67359; SHA256 461FEC4BEF339E5918B85C3E5C2C206B064D2FC2A4D80DAD2A73CFAF9F23B1DF.
- VM creation R06: d6984c040ded7d89f247c7659cf31095becb5eee; SHA256 05B82C99BF1D383870451EE5B4BABA464E63F7EF8872BBE722D5ADBDCA0BAD5D.
- Runbook: 0e39fc1ae55ed286dc499bff8cf5b726784e35c0.

Uploaded source digests verified locally; published text retrieved from immutable commits and main matched submitted text. Current runbook replaces R05/R03 installation instructions; reset R03 unchanged and revised-layout compatibility pending. Next: guarded local preparation reset preserving AWX-002.1–5 prerequisites and historical evidence, then execute published R08 and R06, verify console login, SSH and reboot. No infrastructure changes by assistant. Full clean rebuild and independent customer host validation remain open; AWX-004 deferred. Private paths, credentials and raw seed evidence excluded.

## 2026-12-10 — Active installation script directory cleanup

Removed 13 superseded scripts from main, preserving Git history. Compared all 32 prior filenames with current runbook and inspected 19 retained script sources for literal references to obsolete filenames; none found. Final deletion commit b25b57b8c56f1030767e333d88bf0955fd7eea25. Independently retrieved directory: 19 retained files, all blob SHAs unchanged from pre-cleanup checkpoint 5978a29e52e3c161afc628d491b6200252e11c19. No active runbook or script changes. Scope is current installation runbook and retained scripts, not a repository-wide dynamic dependency audit. Next: local preparation reset, published R08, then R06. No infrastructure changes.

## 2026-12-22 — AWX-001.2 R08 Windows Update advisory

Customer approved Windows Update decisions as optional for AWX installation. R07 could block host readiness when the configured update service returned no visible updates but Microsoft listed a newer build. R08 records available updates, build comparison and incomplete update queries as OS-V10 ADVISORY; only OS-V01–09 determine OS-V11 readiness. Pending servicing restarts, supported OS lifecycle and remaining prerequisites retain their previous gates. No update installation, payload download, automatic restart or update-policy change is requested. Security and critical update findings remain visible for customer review.

- Executable R08: 3f980b15c83af9a882b1e3fb59fa5d66605431a5; SHA256 8C9C64A9C29ECD2DE9A4A79A36C28DC3906637C4DC52BCF07A7E5C330985962F.
- Invocation R07: 56dde3e7784a1b8ea4b2bd084ab9e63bc0a32291; SHA256 DA049A4FA22AC452EBD6EDF8D9ED7CFDFA88EBA9C4001D1E3638D1127A5E4685.
- Customer caller R07 is in AWX-Host-Preparation-Guide.md; old R07/R06/R06 chain superseded for current use, historical bytes retained.
- Exact published executable and invocation bytes retrieved and SHA256 checked. Windows PowerShell 5.1 parsing and execution on the intended host remain pending customer validation. User-authored architecture and installation runbook changes in 4fdded3e518838bf754dab1b61a7203ead6cde9a are preserved. No infrastructure changes.

## 2026-12-22 — AWX-001.2 R09 physical host review

Customer directed that normal execution must not require editing the caller to clear host identity review. R09 removes HostConfirmed from the executable, invocation and caller. OS-V01 PASS describes observed local NetBIOS name consistency only; mismatched or missing name still terminates execution. Independent physical host verification remains an informational customer review (Settings > System > About > Device name and local inventory); stop if the host is not the intended computer. No user acknowledgment or script edit is required. R08 Windows Update advisory behavior and all other required checks are unchanged.

- Executable R09: 0110402e084d7f4d007a3da61bf2f8ad9c789286; SHA256 2D35AFEBAFD1FA411396493E2630D3076B569D85C90A9A23DF4671769AF3D38E.
- Invocation R08: 9886a0c2a6f478a2ee2077f4ac89534ab4225999; SHA256 91E05EF47CC77E04263F80B0F7F0112792508CF6FF7CBDBC011757A3D2762DC9.
- Customer caller R08 is in AWX-Host-Preparation-Guide.md; previous R08/R07/R07 chain superseded for current use. Historical bytes retained.
- Published script bytes independently retrieved and matched to local SHA256. Windows PowerShell 5.1 syntax/runtime validation pending on customer host. Only AWX-001.2 procedure changed; later host procedures retain their existing requirements. No infrastructure changes.

## 2026-12-22 — AWX-001.3 hardware verification without caller edits

Customer directed that the hardware verification caller must not require script changes to clear HW-H01. Executable R06 removes the host confirmation flag; HW-H01 PASS describes local NetBIOS name consistency and elevation only. Independent intended-host review is informational (Settings > System > About > Device name; stop if wrong host). Missing/mismatched local name still terminates. Removed the event resolution flag as well: only if relevant events exist, the script asks whether all matching events in the reported interval have been investigated and explained or resolved without outstanding or recurring concerns. Explicit Y confirms customer evidence; N, blank or unavailable prompt retains REVIEW REQUIRED. Genuine hardware findings remain blocking. No script edits, automatic remediation, log clearing or new infrastructure changes.

- Executable AWX-001.3.4 R06: cd19d9debebd239a93d658ccdc38add9f9cf7c4b; SHA256 1612F8CE38F95A85369A9C159C35542E9B128D975AFDEF83CCF0341E9770B23A.
- Invocation AWX-001.3.3 R06: 00b29db66bc50403111c6b147d718fc1ed3e9eb2; SHA256 AD5BD05DA1D919997F1B2FB9C38C3AE7DAC9568A10334E64E40A03384A899FA0.
- Caller AWX-001.3.5 R08: AWX-Host-Preparation-Guide.md. Previous R05/R05/R07 chain superseded for current use; historical bytes retained.
- Published script bytes independently retrieved and SHA256 verified. PowerShell 5.1 syntax and Windows runtime testing pending customer execution. Main installation runbook unchanged.

## 2026-12-22 — AWX-003C R02 guide publication correction

During the clean-installation retest the R01 completion caller failed at immediate media verification. Subsequent read-only inventory showed the VM Off, operating normally, with both DVD paths empty and both media types None. This supports a transient media-state reporting explanation but does not establish its exact cause. The repository already contained R02 with bounded 60-second polling for two empty DVD drives and media type None; the supporting guide still pinned R01. Updated the guide to select R02 rather than create another script revision. Preserved historical bytes and original runbook anchor. No VM reset, infrastructure changes or manual media change performed by the assistant.

- R02 pinned commit: 4a48ff765be3690c5d32b6a3440b42e3210955bb; SHA256 ECF6C90458370D19FD00968B604D81E1678CA933776C26AF89B2AB55B413A4C9 (retrieved exact bytes from immutable reference).
- Updated supporting guide commit: 225a5cf857e847d6a98e6324a54d04234be026a1.
- Next: rerun R02 on the recorded VM; already detached media is supported. Require READY_FOR_VERIFICATION and then AWX-003V. Recovery-path runtime and fresh detachment timing validation remain pending.
