# Current Checkpoint File Index


> **CLIENT-021 — Active documentation and engineering records separation (approved 2026-12-31):** Start with the [AWX Client Package Creation Runbook](AWX-Client-Distribution/Client-Package-Creation/AWX-Client-Package-Creation-Runbook.md). [Requirements and Design](AWX-Client-Distribution/Requirements-and-Design/README.md), [Qualification](AWX-Client-Distribution/Qualification/README.md), and [Archive](AWX-Client-Distribution/Archive/README.md) separate governing decisions, current evidence and historical records. Prior checkpoints below are historical and do not authorize old procedures. R20 payload remains unchanged; next activity AWX-CD-002.1.1 (developer signer creation). Native signing, trusted package installation, separate engineering/recovery qualification and commercial release approval remain pending.

> **Current AWX qualification checkpoint — AWX-CD-002.1 signing/authentication implementation:** R20 native installation PASS and unsigned 58-entry payload verified. See [native qualification results](AWX-Client-Distribution/Qualification/AWX-CD-001B-Native-Installation-Qualification-Results-R01.md), [package construction](AWX-Client-Distribution/Qualification/AWX-CD-002-Client-Qualification-Bundle-R01.md) and [signing/authentication R01](AWX-Client-Distribution/Requirements-and-Design/AWX-CD-002.1-Client-Package-Signing-and-Authentication-R01.md). CLIENT-020 approved. Start developer execution with the [AWX Client Package Creation Runbook](AWX-Client-Distribution/Client-Package-Creation/AWX-Client-Package-Creation-Runbook.md); package-creation tools and their tests are grouped in that directory. Developer qualification signer, independent host trust/verifier, integrated CMS signing and pre-execution verified protected staging tooling implemented; offline CMS positive and ten negative tests PASS. No real key or signed package created remotely; development workstation signer creation, Hyper-V trust provisioning, signed native package verification, standalone installation, independent engineering/recovery and commercial release approval pending. R20 installation payload and manifest unchanged.

> **Previous AWX qualification checkpoint — runtime container image resolution:** qualification R18, launcher R12, AWX-010 R05 and consolidated AWX-011/012 R06 with guest probe R05. See [qualification R18](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R18.md). Operator supplied successful job 2, 5 clean tasks and complete PASS recap, but R17 automated runtime observation failed with an undifferentiated K3s exit 1; native AWX-010 PASS remains pending. Continue [AWX-010](installation/AWX-Smoke-Job-Verification-Guide.md) using a new temporary Read token. AWX-001–009 evidence producers unchanged. Native smoke/final verification and closure, independent recovery and signed customer distribution remain pending.

> **Previous AWX qualification checkpoint — runtime pod identity remediation:** qualification R17, launcher R11, AWX-010 R04 and consolidated AWX-011/012 R05 with guest probe R04. See [qualification R17](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R17.md). Operator reported a successful AWX smoke job; native R16 runtime observation failed on pod identity and did not establish AWX-010 PASS. Continue with [AWX-010](installation/AWX-Smoke-Job-Verification-Guide.md), using a new temporary Read token. AWX-001–009 evidence producers unchanged. Native smoke/final verification and closure, independent recovery and signed customer distribution remain pending.

> **Previous AWX qualification checkpoint — AWX-010 screen-by-screen guide:** qualification R16 is documentation-only; launcher R10, AWX-010 R03 and consolidated AWX-011/012 R04 are unchanged. See [qualification R16](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R16.md). Continue with [AWX-010](installation/AWX-Smoke-Job-Verification-Guide.md). Native smoke/final verification and closure, independent recovery and signed customer distribution remain pending.

> **Previous AWX qualification checkpoint — automated verification evidence:** qualification R15, launcher R10, AWX-010 R03 and consolidated AWX-011/012 R04. See [CLIENT-018](AWX-Client-Distribution/Requirements-and-Design/CLIENT-018-Automated-Installation-Verification-Evidence-R01.md). Operator-supplied AWX-009 R07 Step 3 PASS for the fresh ubuntu-awx-01, including completed administrator login and warning-free HTTPS after restart. Continue with [AWX-010](installation/AWX-Smoke-Job-Verification-Guide.md). AWX-001–009 evidence producers remain unchanged. Native smoke/final verification and closure, independent recovery and signed customer distribution remain pending.

> **Previous AWX qualification checkpoint — browser access procedure clarified:** qualification R14 is documentation-only. See [qualification R14](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R14.md). Operator-supplied AWX-008.6 and .7 results PASS, including signed NGINX plan and exact HTTPS certificate/IP verification. AWX-008.8 now links directly to certificate verification, explicit trust, troubleshooting and sign-in, before the launcher is run. Actual browser certificate trust and administrator login, AWX-008.8–012, isolated recovery and signed customer distribution remain pending. All component and evidence revisions unchanged.

> **Previous AWX qualification checkpoint — normal application installation command clarified:** qualification R13 is documentation-only; launcher R09, AWX-002.3 R04, AWX-008 R09 and all active component/evidence revisions remain unchanged. See [qualification R13](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R13.md). Operator-supplied results show new-installation selection, fresh Ubuntu ISO, Ubuntu VM 32/32 checks, and AWX-004–007 final verification PASS. Continue at AWX-008 with the unmodified normal launcher command. Recovery-only invocation is in the recovery guide, with independent hash input at a prompt. AWX-008–012, isolated recovery and signed client distribution remain pending.

> **Previous AWX qualification checkpoint — dynamic installation identity menu:** qualification R12, launcher R09, AWX-002.3 R04. See [qualification R12](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R12.md) and [dynamic menu implementation](AWX-Client-Distribution/Requirements-and-Design/CLIENT-017.13-Dynamic-Installation-Menu-R01.md). Choose the applicable displayed action at AWX-002.3 and verify the exact selected identity. Native R03 component syntax observed PASS; R04 native execution, fresh install, smoke/recovery and signed client package qualification remain pending.

> **Previous AWX qualification checkpoint — explicitly selected installation identity:** qualification R11, launcher R08 and AWX-002.3 R03. See [qualification R11](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R11.md) and [CLIENT-017.13 implementation](AWX-Client-Distribution/Requirements-and-Design/CLIENT-017.13-Explicit-Installation-Identity-Selection-R01.md). Update the trusted checkout, select New or Resume at AWX-002.3, confirm the exact VM/root/configuration and continue only after selection PASS. Saved pointers no longer authorize dependent launcher activities. Native Windows and clean installation, smoke/recovery and signed bundle qualification remain pending.

> **Previous AWX qualification checkpoint — conditional Git launcher integration:** qualification R10, launcher R07, Git installer R01 and readiness R03. CLIENT-017.12 now adds automatic protected installer acquisition/authentication and separately authorized native setup to the single authoritative installation. See [qualification R10](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R10.md) and [implementation record](AWX-Client-Distribution/Requirements-and-Design/CLIENT-017.12-Conditional-Git-Acquisition-and-Installation-R01.md). Update the trusted checkout; execute normal AWX-002.2.2 then AWX-002.2.3.2, skip setup if READY. Native discovery, conditional installer, clean installation, smoke/recovery and signed package qualification remain pending.

> **Previous AWX qualification checkpoint — local smoke source:** authoritative local-resolution launcher R02; AWX-008 R09 / guest R06, AWX-009 R07 / guest R03, AWX-010 R02, AWX-011/012 R03 / guest R02, recovery runbook R03 / utility R02. Earlier records below are historical. Native Windows and isolated clean installation, smoke and recovery qualification remain pending. No client distribution package until qualification. See [local qualification procedure](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R01.md).

> **Active PKI continuation:** [PKI-001 planning completion and continuation (2026-12-27)](#2026-12-27--pki-001-planning-completion-and-continuation). The independent AWX client-distribution planning workstream is tracked separately below; PKI sequencing is unchanged.
>
> **AWX client distribution continuation:** [CLIENT-017 local installation component resolution (2026-12-30)](#2026-12-30--client-017-local-installation-component-resolution) — approved local-only runtime; [AWX-CD-001A.9 implementation](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.9-Local-Component-Resolution-Implementation-R01.md) source implemented; native fixtures pending; AWX-only qualification bundle precedes resumed AWX-CD-001B. Native qualification pending. [Previous documentation cleanup](#2026-12-29--awx-cd-001b-customer-runbook-cleanup).

## Overview

This document is the authoritative index of Secure Headway infrastructure checkpoints.

Each checkpoint preserves:

- Target VM — hostname, IP address, and operating system.
- Actual commands — Bash, PowerShell, or Ansible, exactly as executed.
- Execution results — relevant output, failures, and corrections.
- Verification status — PASS, FAIL, or PENDING.
- Infrastructure changes — configurations, services, and Kubernetes resources.
- Architecture diagrams — Mermaid diagrams when applicable.
- Cloud portability — Hyper-V-specific versus AWS EKS/GKE-portable components.
- Documentation verification — consistency between documented and observed configuration.

ChatGPT will provide both the timestamped checkpoint document and its corresponding Markdown index entry at each checkpoint milestone.

## Current Execution State

> Historical planning snapshot below. For current AWX continuation, use the latest dated checkpoint at the end of this document and the [master rebuild execution index](installation/AWX-Installation-Runbook.md#0-master-rebuild-execution-index--doc-runbook-001). Rebuild execution remains blocked.

| Field                           | Value                         |
| ------------------------------- | ----------------------------- |
| Project                         | Secure Headway Infrastructure |
| Current workstream              | AWX management architecture planning |
| Last completed step             | AWX-001 Hyper-V MAC inventory (PASS) |
| Last verified checkpoint        | To be updated                 |
| Next planned step               | AWX-002 VM provisioning (not started) |
| Outstanding issues              | Implement approved disk layout; verify storage persistence, backup/restore and bootstrap |
| Implementation approach version | AWX decisions dated 2026-11-22 |
| Last updated                    | 2026-11-22 (planning update) |

## Checkpoint Naming Convention

`SecureHeadway_K8S_<Milestone>_YYYY-MM-DD_HHMM.md`

Checkpoints must be preserved permanently. Existing checkpoint files must not be overwritten.

## Status Definitions

- **VERIFIED** — All required checks completed and supporting evidence recorded.
- **PASS** — The specified test or milestone passed its defined acceptance criteria.
- **PARTIAL** — Some work completed successfully; outstanding items remain.
- **PENDING** — Not yet executed or awaiting verification.
- **FAIL** — Verification failed; corrective action required.

## Index of Checkpoint Documents

Append each new checkpoint entry chronologically:

- [Milestone description](./checkpoints/SecureHeadway_K8S_Milestone_YYYY-MM-DD_HHMM.md) — **VERIFIED** — Brief summary of completed work.

## Daily Session Procedure

1. Read the Implementation Approach document.
2. Read the Current Execution State section.
3. Open the latest relevant checkpoint.
4. Confirm the next step and prerequisites.
5. Execute the next numbered step.
6. Capture commands, outputs, failures, and corrections.
7. Perform required verification.
8. Generate the timestamped checkpoint.
9. Provide the corresponding Markdown index entry.
10. Update Current Execution State.

## Cumulative Rebuild Requirements

During the Ansible/AWX automation phase, each completed implementation step must trigger a clean cumulative rebuild.

- Iteration 1: Rebuild and verify Step 1.
- Iteration 2: Rebuild and verify Steps 1–2.
- Iteration 3: Rebuild and verify Steps 1–3.
- Iteration N: Rebuild and verify Steps 1–N.

Each iteration must validate the actual infrastructure and generated Markdown documentation before advancing.

A failed verification prevents acceptance of the milestone.

## Documentation Integrity Rules

- Preserve all historical checkpoints.
- Never silently change previously verified results.
- Record corrections in new checkpoints.
- Ensure every index link resolves to an existing document.
- Maintain chronological checkpoint history.
- Update the current execution state after each milestone.
- Record the Git commit associated with verified rebuilds when available.

## AWX planning decision record — 2026-11-22

**Status: PLANNING / NOT DEPLOYED.** The approved AWX design and GitHub evidence/cost policy are documented in [the Implementation Approach](./SecureHeadway-Ansible-AWX-Implementation-Approach.md#awx-management-platform-decisions--2026-11-22).

- Dedicated persistent `ubuntu-awx-01` on Main LAN `172.16.0.17/24`, static MAC `00-15-5D-28-40-14` (reserved), External Hyper-V switch; no OPNsense involvement in AWX hosting.
- Single-node K3s, AWX Operator, AWX-only PostgreSQL in K3s; proposed 4 vCPU and 12 GiB RAM; **approved** 80 GB OS/K3s/AWX disk plus 40 GB AWX-only PostgreSQL disk (120 GB total).
- Public GitHub repository stores sanitized text-based automation, Markdown/Mermaid documentation, compact PASS/FAIL evidence and cumulative rebuild reports. Detailed logs remain local with bounded retention; avoid large binary artifacts, LFS and metered GitHub storage unless separately approved.
- **AWX-001 PASS:** User-provided read-only Hyper-V inventory showed 11 VMs and 14 NICs. AWX-002 is pending. No AWX installation has been verified.
- This is an architecture decision update, not a VERIFIED infrastructure checkpoint; do not create a fictional timestamped execution checkpoint.

### AWX-002 storage decision — 2026-11-22

**APPROVED DESIGN, NOT YET IMPLEMENTED:** Disk 1 = 80 GB for Ubuntu Server, K3s, AWX containers, execution environments and logs; Disk 2 = 40 GB for AWX-only PostgreSQL persistent data. Total = 120 GB. During provisioning, explicitly configure and verify the PostgreSQL persistent-volume path on Disk 2; attaching a second VHDX alone is insufficient. Record actual device identifiers, mount point, storage class/PV/PVC binding, reboot persistence, and restore prerequisites. AWX-002 remains PENDING until executed and verified.

## Parallel-cluster architecture clarification — 2026-11-22

**APPROVED REQUIREMENT / DESIGN ONLY:** Preserve the manually built reference Kubernetes cluster `k8s-control-01` (`172.16.0.40`), `k8s-worker-01` (`.41`), and `k8s-worker-02` (`.42`) while separately provisioning and repeatedly rebuilding a new Ansible-managed target Kubernetes cluster **in parallel**. This supersedes the earlier non-concurrent assumption **for these two clusters**. Both are development/testing simulations, never live production. AWX stays on persistent `ubuntu-awx-01` (`172.16.0.17`).

**User-confirmed reserved** target VM addresses: `ansible-k8s-control-01` = `172.16.0.50` / `00-15-5D-28-40-15`, `ansible-k8s-worker-01` = `172.16.0.51` / `00-15-5D-28-40-16`, `ansible-k8s-worker-02` = `172.16.0.52` / `00-15-5D-28-40-17`. Hyper-V dynamic MAC pool verified as `00-15-5D-00-0B-00`–`00-15-5D-00-0B-FF`, with no overlap. Separate external MetalLB VIP, DNS, TLS identities, inventories, disks, and kubeconfig contexts are required. Add hard destructive-operation guardrails to protect the reference cluster. Validate concurrent Hyper-V capacity. See [Implementation Approach](./SecureHeadway-Ansible-AWX-Implementation-Approach.md#parallel-kubernetes-reference-and-ansible-target-architecture--2026-11-22).

**Status:** Architecture documented; target IP/MAC reservations confirmed by user; no new target VM creation verified. AWX-002 remains pending.

### Ansible target network reservation milestone — 2026-11-22

**RESERVED (user-confirmed):** `ansible-k8s-control-01` = `172.16.0.50` / `00-15-5D-28-40-15`; `ansible-k8s-worker-01` = `172.16.0.51` / `00-15-5D-28-40-16`; `ansible-k8s-worker-02` = `172.16.0.52` / `00-15-5D-28-40-17`. Hyper-V dynamic MAC range checked and non-overlapping. This is a reservation milestone, **not** a deployed/verified Kubernetes target-cluster checkpoint.

### MetalLB VIP allocation decision — 2026-11-22

**User-selected:** reference Kubernetes MetalLB VIP `172.16.0.200`; disposable Ansible target MetalLB VIP `172.16.0.201`. In MetalLB Layer 2 mode, neither VIP has a fixed standalone MAC: the announcing node's NIC MAC answers ARP and may change on failover. Do not create dedicated static MAC reservations for VIPs. Exclude these IPs from DHCP allocations and verify actual MetalLB configuration, ARP behavior, and address availability when deployed. Target VIP selection is an architecture decision, not proof of live configuration.

### DHCP VIP exclusion confirmation — 2026-11-22

User confirmed Netgear RAX50v2 DHCP server at `172.16.0.1` was changed and saved with DHCP ending address `172.16.0.199`. Accordingly, reference MetalLB VIP `172.16.0.200` and Ansible target VIP `172.16.0.201` are outside the DHCP allocation range. **Router setting: user-confirmed PASS.** Starting address not captured; independent address-conflict and reference MetalLB health verification remain pending. MetalLB Layer 2 VIPs do not require separate MAC-based DHCP reservations.

### CI/CD and Grafana mandatory target scope — 2026-11-22

**USER-APPROVED REQUIREMENT / NOT DEPLOYED:** The disposable Ansible Kubernetes target must include application CI/CD (GitHub Actions build/test/publish and controlled deployment of ASP.NET Core Web API and Next.js) and Grafana observability (Grafana, Loki, Alloy, datasource/dashboard provisioning, log-ingestion tests; metrics backend and alerting to be finalized). Roadmap Steps 12 and 13 are mandatory cumulative rebuild and PASS/FAIL acceptance gates. Verify deployment provenance, target-only credentials, application health, rollout/rollback, Grafana queries, persistence, and documentation. The existing reference cluster must remain untouched. See [Implementation Approach](./SecureHeadway-Ansible-AWX-Implementation-Approach.md#cicd-and-grafana-target-scope-approval--2026-11-22). **AWX-002 still pending.**

### Prometheus / Alertmanager scope approval — 2026-11-22

**USER-APPROVED REQUIREMENT / NOT DEPLOYED:** Step 12 on the disposable Ansible Kubernetes target must include Prometheus, Alertmanager, node-exporter and kube-state-metrics, together with Grafana, Loki and Alloy. Proposed deployment uses pinned `kube-prometheus-stack`, one Grafana instance, Longhorn-backed persistent data, provisioned Prometheus/Loki datasources, dashboards, alert routing, and automated PASS/FAIL checks for targets, application metrics, logs, queries, persistence and cumulative rebuild. Initial sizing and 15-day/30-second scrape settings are estimates pending validation, not deployed facts. Existing reference cluster remains protected. **AWX-002 still pending.** See [Implementation Approach](./SecureHeadway-Ansible-AWX-Implementation-Approach.md#prometheus-and-alertmanager-mandatory-observability-decision--2026-11-22).

### Failure investigation / rebuild approval policy — 2026-11-22

**APPROVED OPERATING REQUIREMENT / PLANNING:** When a deployment or verification step fails, **preserve the disposable target and its diagnostic evidence**; do not automatically tear it down or start the next cumulative rebuild. Investigation and in-place experiments may continue across sessions until the root cause is understood. Record hypotheses, commands, outputs, temporary corrections and unresolved issues. Implement the verified fix in Ansible/tests/docs; targeted tests alone do not establish clean-rebuild acceptance. **Every destructive clean rebuild requires explicit user authorization after investigation**, plus target identity safeguards. Only after clean rebuilding Steps 01..N and passing functional, idempotency and documentation gates may the milestone be accepted. Existing manually built reference cluster is never a destructive target. **AWX-002 remains pending.**

### NET-003 MetalLB VIP verification — 2026-11-22

**Executed by user on Hyper-V host `172.16.0.11`; status PARTIAL PASS (read-only).** `172.16.0.200` neighbor table entry: `00-15-5D-28-40-12`, `Reachable`, interface `vEthernet (Public Virtual Switch)`. This matches the recorded reference `k8s-worker-02` MAC and supports active Layer 2 VIP advertisement. `172.16.0.201` neighbor entry: `00-00-00-00-00-00`, `Unreachable`, same interface; no active neighbor resolved at test time, consistent with target cluster not yet deployed. No ICMP response objects were displayed for either VIP. **Not verified:** application/Gateway health on .200, conclusive freedom from IP conflict on .201, actual MetalLB configuration. No changes made. Next: targeted verification of reference Gateway/service and target address availability as needed; AWX-002 remains PENDING.

### AWX-002 CPU and memory approval — 2026-11-22

**USER-APPROVED DESIGN / NOT DEPLOYED:** `ubuntu-awx-01` allocated 4 vCPUs and 12 GiB static RAM, plus approved 80 GB OS/K3s/AWX and 40 GB PostgreSQL disks. Planned Gen 2 Ubuntu Server 24.04 LTS, `Public Virtual Switch`, `172.16.0.17/24`, static MAC `00-15-5D-28-40-14`. Next action is read-only Hyper-V preflight for resources, VM identity, switch, MAC and disk paths before VM creation. **AWX-002 remains PENDING** until provisioning and checks are completed.

### AWX-002B Hyper-V resource/storage preflight — 2026-11-22

**USER-EXECUTED READ-ONLY VERIFICATION: PASS for present resource availability, VM creation still PENDING.** Host `SHEALYLLM` free RAM **87.61 GiB**; `Public Virtual Switch` is **External**; Hyper-V default VM path `C:\\ProgramData\\Microsoft\\Windows\\Hyper-V`, default VHDX path `C:\\ProgramData\\Microsoft\\Windows\\Virtual Hard Disks`; available disk space: `C:` **1650.26 GiB**, `E:` (Data) **3547.31 GiB**, `D:` Ubuntu ISO volume 0 GiB, `F:` cidata 0 GiB. AWX-002A earlier found VM name available and no static MAC collision. Proposed, **not yet user-approved**, AWX disk placement: `E:\\VM Disks\\Ubuntu-AWX-01\\` with separate 80 GB OS and 40 GB PostgreSQL VHDX files. Confirm placement and existing directory/file collisions before creation. Host memory is a point-in-time observation; concurrent-cluster capacity requires later validation.

### AWX-002C existing cloud-init seed inventory — 2026-11-22

**USER-EXECUTED READ-ONLY INVENTORY: PASS for directory/files; source-content review PENDING.** Existing seed directory `E:\\SecureHeadway Tools and ISO Images\\Linux\\Kubernetes\\Seed` exists. Four seed ISOs present: `seed-k8s-control-01-final.iso`, `seed-k8s-worker-01.iso`, `seed-k8s-worker-02.iso`, `seed-ubuntu-pki-01.iso` (roughly 366–370 KiB each). Four corresponding `Source\\<vm>\\meta-data` and `user-data` pairs present. **No AWX-specific seed ISO or source was listed.** Proposed new `Source\\ubuntu-awx-01` plus `seed-ubuntu-awx-01.iso`; do not overwrite existing seed files. Need inspect existing PKI `meta-data`/`user-data` for safe reusable conventions before authoring AWX-specific cloud-init. Do not disclose or commit secrets; review sanitized content only. AWX VM not created.

### AWX-002D/E cloud-init review and ISO tooling — 2026-11-22

**User-executed, read-only.** AWX-002D existing `ubuntu-pki-01` seed source inspected: NoCloud meta-data instance-id/hostname, Ubuntu autoinstall identity `deploy`, SSH server and authorized key, static MAC/IP, gateway, external DNS, packages, security updates and reboot. **Critical finding:** existing `storage.layout.match.size: smallest` would select a 40 GB PostgreSQL disk instead of the intended 80 GB OS disk if both are attached. Plan: attach **only 80 GB OS disk during autoinstall**; add 40 GB PostgreSQL disk afterward with explicit guest mount and PVC validation. Existing password hash was redacted and must not be committed or echoed.

**AWX-002E inventory:** `E:\\SecureHeadway Tools and ISO Images\\Linux\\Kubernetes\\secureheadway-ubuntu-24.04.5-autoinstall.iso` exists; existing four seed ISOs and their source pairs listed. `oscdimg.exe`, `genisoimage.exe`, `mkisofs.exe`, `xorriso.exe` were **not found in Windows PATH**. Seed ISO build method not yet determined; avoid assuming tools are absent or creating replacement media. Next: read-only inspection of installed tools, WSL distributions and any existing seed-generation scripts, without altering reference assets. AWX VM still not created.

### AWX-002F seed ISO tooling discovery — 2026-11-22

**USER-EXECUTED READ-ONLY DISCOVERY:** `wsl.exe --list --verbose` showed Ubuntu WSL2 (default, stopped) and docker-desktop WSL2 (stopped). No `oscdimg.exe` found in inspected Windows ADK/tools paths; no `.ps1`, `.sh`, `.cmd`, `.bat`, or `.py` build scripts found in inspected Kubernetes media tree. **Next:** query existing Ubuntu WSL2 for `xorriso`/`genisoimage`/`mkisofs` and test read access to seed source, without installing packages or modifying existing ISO assets. Starting stopped WSL for inspection is non-destructive but changes its running state. AWX provisioning remains pending.

### AWX-002G cloud-init source creation — 2026-11-22

**USER-EXECUTED: PASS for local AWX source creation and displayed field checks.** Under `E:\\SecureHeadway Tools and ISO Images\\Linux\\Kubernetes\\Seed\\Source\\ubuntu-awx-01`, new `meta-data` and `user-data` were created by copying the existing PKI autoinstall template and replacing identity/network settings. Observed `meta-data`: `instance-id: secureheadway-ubuntu-awx-01`, `local-hostname: ubuntu-awx-01`. Observed filtered `user-data`: hostname `ubuntu-awx-01`, SSH server enabled, MAC `00:15:5d:28:40:14`, static IP `172.16.0.17/24`, `storage.layout.match.size: smallest`. Source-preservation and SSH-copy checks reported PASS. **No full cloud-init schema validation or boot verification yet.** Existing password hash copied locally; do not publish. Only the 80 GB OS disk may be attached during autoinstall. Next: check Ubuntu WSL2 ISO tool availability, then create AWX-specific NoCloud seed ISO without touching existing media. AWX VM remains PENDING.

### AWX-002H.1 / AWX-002H.2 WSL and ISO tooling — 2026-11-22

User-executed read-only checks: **PASS**. WSL `Ubuntu` Running, version 2; `wsl.exe -d Ubuntu -- /bin/bash -c 'echo WSL_COMMAND_SUCCESS'` returned expected text and exit code 0. Direct `which` checks found `/usr/bin/genisoimage`, `/usr/bin/xorriso`, `/usr/bin/mkisofs`, `/usr/bin/cloud-localds`. Original AWX-002H nested-shell output was inconclusive; resolved by simpler command invocation. Next AWX-002I: generate unique `cidata` ISO from existing AWX source, verify ISO label and root file names; no VM created yet.

### AWX-002I seed ISO generation — 2026-11-22

User-executed result: **PARTIAL PASS / filename validation pending**. `seed-ubuntu-awx-01.iso` created (360448 bytes); `isoinfo -d` reported volume id `cidata`. Default `isoinfo -f` displayed ISO9660 names `/META_DAT.;1` and `/USER_DAT.;1`, causing the script's exact-name test to FAIL. This listing alone does not establish whether Rock Ridge names are present; next read-only step is to inspect `isoinfo -R -f` and `isoinfo -d` extension info before deciding whether ISO needs regeneration. No VM created.

### AWX-002J seed ISO filename diagnosis — 2026-11-22

**PASS (diagnostic):** User executed `isoinfo -f`, `isoinfo -R -f`, and extension checks against AWX seed ISO. Both listings show `/META_DAT.;1` and `/USER_DAT.;1`; `isoinfo -d` reports `NO Joliet present`, `NO Rock Ridge present`, volume `cidata`. Current AWX ISO is **NOT ACCEPTED** for NoCloud autoinstall. Next: explicitly authorized repair only of `seed-ubuntu-awx-01.iso`, add Rock Ridge and Joliet and verify exact names. Preserve all existing PKI/Kubernetes seed files and original Ubuntu autoinstall ISO.

### AWX-002K corrected NoCloud seed ISO — 2026-11-22

**USER-EXECUTED PASS.** Original AWX-only seed ISO preserved as `seed-ubuntu-awx-01.iso.bak`. Corrected `seed-ubuntu-awx-01.iso` generated with `genisoimage -R -J -V cidata`; `isoinfo -R -f` returned exact `/meta-data` and `/user-data`; `isoinfo -d` confirmed `Volume id: cidata`, Joliet UCS level 3, Rock Ridge version 1. ISO size 374784 bytes. Source files and other seed media unchanged. This verifies ISO structure only; Ubuntu autoinstall not yet tested. Next: create persistent AWX Hyper-V VM with 80 GB OS disk only during installation; PostgreSQL disk to attach later because seed storage match selects smallest disk.

### AWX-003A Hyper-V VM creation — 2026-11-22

**USER-EXECUTED PASS.** Hyper-V host created `ubuntu-awx-01` (Gen 2), 4 vCPUs, static 12884901888-byte/12-GiB memory, connected to `Public Virtual Switch`, static MAC `00155D284014`. Exactly one OS VHDX attached: `E:\\VM Disks\\Ubuntu-AWX-01\\Ubuntu-AWX-01-OS.vhdx` (creation requested 80 GB). DVD drives attached to existing `secureheadway-ubuntu-24.04.5-autoinstall.iso` and corrected `Seed\\seed-ubuntu-awx-01.iso`. Output confirms VM State Off, single OS disk, and PASS markers. PostgreSQL disk NOT attached. Next: read-only firmware, boot order, VM generation, DVD, VHDX capacity and VM settings preboot check; do not start before review.

### AWX-003B / AWX-003B.1 final preboot verification — 2026-11-22

**USER-EXECUTED PASS after correction to verification logic.** AWX-003B verified Gen2, 4 vCPUs, 12 GiB static memory, exactly one 80 GB OS VHDX, correct Public Virtual Switch and MAC, both ISOs, Secure Boot Off. Its final check failed because script incorrectly expected `BootType = DVD`; Hyper-V reports DVD as `BootType = Drive`. AWX-003B.1 confirmed first boot `Device type: DvdDrive` at SCSI controller 0 location 1 pointing to existing `secureheadway-ubuntu-24.04.5-autoinstall.iso`; seed ISO is second DVD at controller 0 location 2; VM remains Off. **Preboot PASS; no firmware correction required.** Next AWX-003C: user-authorized first boot and unattended Ubuntu install, with only 80 GB OS disk attached. VM install and network verification pending.

### AWX-003C first boot and remote login — 2026-11-22

**USER-REPORTED SUCCESS:** Ubuntu installed on `ubuntu-awx-01`; user is logged in remotely from development workstation `172.16.0.14`. This supports first-boot/install and SSH access success but does not independently verify the guest's IP, OS release, disk layout, or services. Next AWX-003D read-only checks on guest for hostname, OS, IPv4/routes/DNS, disk/mounts, SSH service and uptime. PostgreSQL disk not yet attached; no K3s/AWX installation yet.

### AWX-003D Ubuntu installation verification — 2026-11-22

**USER-EXECUTED PASS.** Guest `ubuntu-awx-01` reports Ubuntu 24.04.5 LTS, Linux `6.8.0-151-generic`, Microsoft Hyper-V Gen2 UEFI. `eth0` UP at `172.16.0.17/24`; static default route via `172.16.0.1`; DNS `1.1.1.1`, `8.8.8.8`. Storage: `sda` 80G, `sda1` 1G VFAT `/boot/efi`, `sda2` 78.9G ext4 `/`; `df -h /`: 78G filesystem, 6.8G used, 67G available, 10% usage. `sr0` installer ISO and `sr1` 366K seed ISO remain attached. SSH service `active`, user `deploy`; remote login from workstation `172.16.0.14` confirmed. No 40GB PostgreSQL data disk attached yet. Next: host-side check and create/attach dedicated 40GB VHDX; do not initialize or format guest storage until disk identity is independently verified.

### AWX-004A.2 PostgreSQL VHDX creation and attachment — 2026-11-22

**USER-EXECUTED PASS:** 40GB dynamic VHDX created at `E:\\VM Disks\\Ubuntu-AWX-01\\Ubuntu-AWX-01-PostgreSQL.vhdx`, attached to `ubuntu-awx-01` on SCSI controller 0 location 3. Two disks attached, VM remains Off. Hyper-V reported OS disk at SCSI 0 location 0 with unexpected GUID-suffixed name `Ubuntu-AWX-01-OS_35416DE3-4E80-45C2-9455-C92389B...` (truncated in output). **Investigate whether OS VHDX is checkpoint/differencing chain before boot or any disk operations.** AWX-004B read-only inspection of Get-VHD ParentPath/VhdType and Get-VMSnapshot requested. No PostgreSQL guest partitioning/formatting yet.

### AWX-004B Hyper-V disk chain and automatic checkpoint — 2026-11-22

**USER-EXECUTED PASS (read-only diagnosis).** `ubuntu-awx-01` remains Off. OS disk at SCSI 0:0 is `E:\\VM Disks\\Ubuntu-AWX-01\\Ubuntu-AWX-01-OS_35416DE3-4E80-45C2-9455-C92389BF8424.avhdx`, type Differencing, virtual size 80GB, parent `E:\\VM Disks\\Ubuntu-AWX-01\\Ubuntu-AWX-01-OS.vhdx`. PostgreSQL disk SCSI 0:3 `...\\Ubuntu-AWX-01-PostgreSQL.vhdx` type Dynamic, 40GB, no parent. One `Standard` automatic checkpoint `Automatic Checkpoint - ubuntu-awx-01 - (11/22/2026 - 8:16:37 PM)`; `CheckpointType: Standard`, `AutomaticCheckpointsEnabled: True`. Recommend disable future automatic checkpoints for persistent AWX VM, **preserve existing checkpoint** pending separate explicit decision. Never manually delete .avhdx; no guest PostgreSQL formatting yet.

### AWX-004C disable future automatic checkpoints — 2026-11-22

**USER-EXECUTED PASS.** On Hyper-V host, `Set-VM -Name ubuntu-awx-01 -AutomaticCheckpointsEnabled $false` succeeded and was verified. Existing single Standard automatic checkpoint dated 2026-11-22 20:16:37 was preserved, VM remains Off. OS .avhdx differencing chain remains in place. 40GB PostgreSQL VHDX attached but not initialized. Next: start VM and run read-only guest storage discovery to distinguish existing OS `sda` from newly attached 40GB device; no formatting yet.

### AWX-004D.2 guest PostgreSQL disk discovery — 2026-11-22

**USER-EXECUTED PASS (read-only).** Guest hostname `ubuntu-awx-01`; `/dev/sda` 80 GiB OS disk with GPT, `/dev/sda1` EFI VFAT and `/dev/sda2` ext4 mounted at `/`. New `/dev/sdb` 40 GiB (42949672960 bytes), no partition table or partitions reported by `fdisk -l`, no filesystem signatures in `blkid`, no mounts. `df -hT` confirms OS root `/dev/sda2` 78G, 6.8G used, 67G available; `sr1` cidata ISO still present. Ready for separately gated, explicitly targeted data-disk partitioning/formatting, UUID-based mount; do not touch `/dev/sda`. AWX-004D.1 host start output not supplied, but guest running evidenced by successful SSH commands.

### AWX-004E.1 PostgreSQL data disk partition — 2026-11-22

**USER-EXECUTED PASS.** On `ubuntu-awx-01`, validated `/dev/sdb` is empty 40 GiB disk; `sgdisk --clear --new=1:0:0 --typecode=1:8300 --change-name=1:AWX-PostgreSQL /dev/sdb` completed successfully. `lsblk` now shows `sdb` 40G disk and `sdb1` 40G partition with no filesystem or mountpoint. OS disk `sda` not targeted. Next AWX-004E.2: gated ext4 formatting of `/dev/sdb1` only; mount by UUID separately after verification.

### AWX-004E.2 ext4 formatting — 2026-11-22

**USER-EXECUTED PASS.** `ubuntu-awx-01`: preformat guards verified empty `/dev/sdb1` on 40GiB `/dev/sdb`. `mkfs.ext4 -L AWX-PostgreSQL /dev/sdb1` completed, with UUID `532571bf-d66d-4b59-8d99-2bdaca4e3253`; postcheck `blkid` returned ext4 type and UUID. `lsblk -f` display omitted FSTYPE/UUID columns in supplied output despite `blkid` PASS; independently verify before mounting. Filesystem not yet mounted; next AWX-004E.3 guarded UUID-based `/var/lib/awx-postgresql` mount and `/etc/fstab` entry, with backup and validation.

### AWX-004E.3 persistent PostgreSQL mount — 2026-11-23 UTC

**USER-EXECUTED PASS (pre-reboot).** On `ubuntu-awx-01`, independently verified ext4 UUID `532571bf-d66d-4b59-8d99-2bdaca4e3253` on `/dev/sdb1`. Backed up `/etc/fstab` to `/etc/fstab.awx-20261123-012924.bak`. Added UUID-based ext4 entry for `/var/lib/awx-postgresql`; `findmnt --verify --verbose` reported **0 parse errors, 0 errors, 2 warnings** (pre-existing `/swap.img` file source, systemd reload pending); `systemctl daemon-reload` then executed. `mount` succeeded. `findmnt` confirms `/var/lib/awx-postgresql` mounted from `/dev/sdb1` ext4 with expected UUID and `rw,relatime`; `df -hT`: 40G total, 24K used, 38G available. **Pending:** independent reboot/persistence verification before K3s or AWX Operator deployment. Existing Hyper-V automatic checkpoint preserved; automatic checkpoints disabled.

### AWX-004E.4B post-reboot PostgreSQL storage verification — 2026-11-23

**USER-EXECUTED PASS, storage milestone complete.** After reboot, guest `ubuntu-awx-01` reports OS `/dev/sda` 80G, `sda1` VFAT at `/boot/efi`, `sda2` ext4 at `/`; dedicated `/dev/sdb` 40G with `sdb1` ext4 automatically mounted at `/var/lib/awx-postgresql`. `findmnt` confirms UUID `532571bf-d66d-4b59-8d99-2bdaca4e3253`, ext4, `rw,relatime`; `df -hT` reports 40G size, 24K used, 38G available. All post-reboot checks passed. Next: read-only K3s host prerequisite audit before making installation changes; AWX PostgreSQL PV integration not yet configured.

### AWX-005A K3s host prerequisite audit — 2026-11-23

**USER-EXECUTED AUDIT COMPLETE.** `ubuntu-awx-01` Ubuntu 24.04.5 LTS, kernel 6.8.0-151-generic, Hyper-V Gen2, x86-64, 4 vCPUs, 11GiB usable memory; OS root 67GiB free; PostgreSQL mount 38GiB free; eth0 172.16.0.17/24 UP, default route 172.16.0.1, DNS 1.1.1.1/8.8.8.8 configured. `/swap.img` 4GiB enabled (0 used); `overlay` and `br_netfilter` absent from loaded modules; `net.ipv4.ip_forward=0`; no `k3s`, `kubectl`, or `helm` executable; k3s service inactive. **Pending prerequisites:** disable swap persistently, load overlay and br_netfilter and configure persistence, enable IPv4 forwarding (and required bridge netfilter settings), then re-audit before K3s installation. No changes made by AWX-005A.

### AWX-005B disable swap for K3s — 2026-11-23

**USER-EXECUTED PASS.** `ubuntu-awx-01`: original active `/swap.img` 4G (0 used), active `/etc/fstab` swap entry line 12 confirmed. Backup created `/etc/fstab.awx-swap-20261123-013146.bak`. Executed `swapoff -a`, commented `/swap.img` fstab entry, ran `systemctl daemon-reload`; verified no active swap and no active swap fstab entry. Original swap file preserved. Persistence after reboot not yet separately checked. Next AWX-005C: configure `overlay`, `br_netfilter`, and forwarding sysctls with backup and verification.

### AWX-005C K3s kernel prerequisites — 2026-11-23

**USER-EXECUTED PASS (pre-reboot).** On `ubuntu-awx-01`, `modprobe overlay` and `modprobe br_netfilter` succeeded, verified loaded via `lsmod` and `/sys/module`. Created `/etc/modules-load.d/99-awx-k3s.conf` with `overlay` and `br_netfilter`. Created `/etc/sysctl.d/99-awx-k3s.conf` with `net.ipv4.ip_forward = 1` and `net.bridge.bridge-nf-call-iptables = 1`. `sysctl -p` applied both, and readback verified both equal 1. No preexisting files at these paths. **Pending:** reboot verification of persistent swap-off, modules, sysctls, and PostgreSQL UUID mount before K3s installation.

### AWX-005D.2 K3s prerequisite reboot verification — 2026-11-23

**USER-EXECUTED PASS.** After reboot, `ubuntu-awx-01` hostname verified; no active swap; `overlay` and `br_netfilter` loaded; `net.ipv4.ip_forward=1` and `net.bridge.bridge-nf-call-iptables=1`; PostgreSQL ext4 filesystem mounted persistently at `/var/lib/awx-postgresql` with expected UUID `532571bf-d66d-4b59-8d99-2bdaca4e3253`. `df -hT`: root `/dev/sda2` 78G total/67G available; PostgreSQL `/dev/sdb1` 40G total/38G available. **AWX-005 host prerequisite milestone PASS.** Next AWX-006A: read-only port and container runtime audit before K3s installation; do not touch protected Kubernetes cluster.

### AWX-006A K3s pre-installation network/runtime audit — 2026-11-23

**USER-EXECUTED PASS (read-only).** `ubuntu-awx-01` eth0 UP at `172.16.0.17/24`. `ss -tulnp` showed only SSH TCP 22, local systemd-resolved DNS TCP/UDP 53, SSH forwarding loopback 6010; no listeners on checked ports 6443, 10250, 2379, 2380, 8472, 51820, 51821, 80, 443. No docker, containerd, crio, ctr, nerdctl, k3s, kubectl, or helm executable. k3s/kubelet/containerd/docker services inactive. UFW inactive (no host firewall changes requested). `getent ahostsv4` resolved `github.com` and `get.k3s.io` successfully (DNS only; HTTPS reachability not yet verified). Next AWX-006B: read-only inspect version-pinned K3s release availability and installer HTTPS before installation; protected reference cluster must remain untouched.

### AWX-006B K3s source audit — partial PASS, version retrieval FAIL

User execution: HTTPS to get.k3s.io and GitHub k3s releases returned HTTP 200. Stable channel request https://update.k3s.io/v1-release/channels/stable followed redirects to GitHub release HTML, not a machine-readable version string; prior script incorrectly printed PASS despite invalid version. No K3s installed. Next AWX-006B.1: inspect redirect effective URL, extract and validate release tag; do not install yet.

### AWX-006B.1 — PASS: K3s stable release verification

Verified on ubuntu-awx-01: channel https://update.k3s.io/v1-release/channels/stable returned HTTP 200, effective URL https://github.com/k3s-io/k3s/releases/tag/v1.37.2+k3s1. Extracted release tag v1.37.2+k3s1 passed strict validation. No K3s installation performed. Next: review pinned K3s single-node installation configuration before execution.

### AWX-006C pinned K3s installation — PARTIAL PASS / node registration pending

User-executed on ubuntu-awx-01: installer selected v1.37.2+k3s1, downloaded sha256sum and binary, reported binary checksum verification, installed /usr/local/bin/k3s and kubectl/crictl/ctr symlinks, created/enabled/started k3s systemd unit. `systemctl is-active k3s` returned active. `k3s --version` returned v1.37.2+k3s1 (f6973cb8), Go 1.26.10. However, `sudo k3s kubectl get nodes -o wide` returned `No resources found`. **Do not mark node readiness PASS or install AWX Operator yet.** Next AWX-006D: read-only diagnosis of node registration and K3s journal, service state, cluster objects, and configuration.

### AWX-006D — PASS: K3s node registration and control plane healthy

User-provided diagnostic output (2026-11-23 01:36 UTC) on ubuntu-awx-01: K3s systemd service active and enabled, Kubernetes /readyz returned `ok`, one node `ubuntu-awx-01` Ready control-plane at 172.16.0.17, Kubernetes v1.37.2+k3s1, containerd 2.3.7-k3s1. kube-system CoreDNS, local-path-provisioner, metrics-server all 1/1 Running; helm-install-gateway-api-crd job Completed. Startup transient readiness warnings for CoreDNS and metrics-server, no evidence of ongoing failure in snapshot. ExecStart verified `--disable traefik --disable servicelb --node-ip 172.16.0.17 --write-kubeconfig-mode 600`. Initial AWX-006C `No resources found` was transient during initialization; no remediation applied. Next: verify storage class, capacity and persistence architecture before AWX Operator installation.

### AWX-006E — PASS: K3s storage inventory and dedicated PostgreSQL mount

User verified on ubuntu-awx-01: default StorageClass `local-path` uses `rancher.io/local-path`, reclaim policy Delete, binding WaitForFirstConsumer, expansion false. `local-path-config` nodePathMap default path `/var/lib/rancher/k3s/storage` (OS disk). No PVs or PVCs exist. Dedicated `/dev/sdb1` ext4 mounted rw at `/var/lib/awx-postgresql`, 40G total / 38G available / 24K used. No storage configuration changes made. Architecture decision proposed: retain default local-path for general workloads, configure a dedicated PostgreSQL-specific provisioner path and non-default StorageClass on /var/lib/awx-postgresql; ensure isolation from default OS storage and explicit AWX database PVC selection. Next AWX-006F: read-only inspect provisioner configuration/RBAC before modifying storage.

### AWX-006F — PASS: inspected local-path provisioner and PostgreSQL mount

User observed on ubuntu-awx-01: local-path-provisioner Deployment 1/1 Available, image rancher/local-path-provisioner:v0.0.37, no container args; default StorageClass local-path provisioner rancher.io/local-path, reclaim Delete, WaitForFirstConsumer, K3s-managed addon local-storage. ConfigMap kube-system/local-path-config nodePathMap default paths only /var/lib/rancher/k3s/storage; setup mkdir/chmod and teardown rm -rf VOL_DIR. /var/lib/awx-postgresql mounted rw from /dev/sdb1 ext4, directory root:root 0755, 38G available; root /dev/sda2 ext4 66G available. Read-only inspection PASS. Plan: do not mutate K3s-managed default local-storage addon; inspect chart/operator support and design isolated PostgreSQL provisioner/storage class with distinct provisioner name and disk-specific path before making changes. No resources changed.

### AWX-006G — PASS: dedicated PostgreSQL disk identity and mount prerequisites

User verified on ubuntu-awx-01: /dev/sdb1 ext4 LABEL AWX-PostgreSQL, filesystem UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253, PARTUUID e7faff63-b0e1-447f-8ae0-fe86eee93ebb. /etc/fstab entry `UUID=532571bf-d66d-4b59-8d99-2bdaca4e3253 /var/lib/awx-postgresql ext4 defaults 0 2`; active mount rw ext4 /dev/sdb1; directory root:root mode 0755. Only StorageClass local-path (default, rancher.io/local-path, Delete, WaitForFirstConsumer), no PVs/PVCs. All read-only checks PASS; no changes. Planned: isolated PostgreSQL storage with non-default StorageClass, Retain policy, disk mount preflight, while leaving K3s-managed default unchanged. Need to verify operator PostgreSQL deployment configuration and choose implementation before applying.

### AWX-006H — PASS: dedicated PostgreSQL storage safety

User executed on ubuntu-awx-01: expected filesystem UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253 exactly matched active findmnt UUID for /var/lib/awx-postgresql; mount /dev/sdb1 ext4 rw,relatime. OS /dev/sda2 ext4 mounted /; distinct source confirmed. OS 78G total 66G free; dedicated PostgreSQL 40G total 38G free. All verification PASS; no changes. Next: determine supported AWX Operator database storage class/PVC configuration and implement isolated PostgreSQL storage using dedicated filesystem, preserving K3s default local-path.

### AWX-006I — PASS: static PostgreSQL PV prerequisites

User verified on ubuntu-awx-01: node Ready control-plane v1.37.2+k3s1 at 172.16.0.17, spec.unschedulable empty (no unschedulable flag), dedicated PostgreSQL mount UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253 matches, proposed StorageClass awx-postgresql absent, proposed PV awx-postgresql-pv absent, no PVCs, K3s default local-path unchanged. All checks PASS. Proposed architecture: static local PV with non-default StorageClass kubernetes.io/no-provisioner, WaitForFirstConsumer, Retain, node affinity ubuntu-awx-01; explicitly bind AWX PostgreSQL claim. Before creation, verify supported AWX Operator PostgreSQL PVC/storage class options and local mount-path safety. No changes yet.

### AWX-006J — PASS: local PostgreSQL volume path inspection

User observed on ubuntu-awx-01: dedicated /var/lib/awx-postgresql mount UUID preflight passed, ext4 rw /dev/sdb1, directory contains only standard ext4 lost+found, no PostgreSQL processes detected, Kubernetes node ubuntu-awx-01, only default local-path StorageClass and no PVs or PVCs. Read-only PASS; no changes. Next: plan static local PV against a dedicated subdirectory rather than filesystem root, and verify supported AWX Operator managed PostgreSQL storageClassName/PVC settings before creation.

### AWX-006K — PASS: PostgreSQL data directory prepared

User executed on ubuntu-awx-01: hostname and dedicated ext4 mount UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253 verified, confirmed /var/lib/awx-postgresql/data absent, created directory using install -d mode 0755 owner root:root, verified directory resides on dedicated /dev/sdb1 filesystem, verified empty. Disk 40G total / 38G available / 28K used. No PostgreSQL or Kubernetes PV/PVC installed. Next: verify AWX Operator PostgreSQL storageClassName/claim capabilities and compatibility before applying static local PV.

### AWX-006L — PASS: GitHub published release discovery (compatibility NOT established)

User ran on ubuntu-awx-01: GitHub API releases/latest HTTP 200; returned ansible/awx-operator tag 2.19.1, release URL https://github.com/ansible/awx-operator/releases/tag/2.19.1, published 2024-07-02T21:53:58Z, draft=false, prerelease=false. K3s node version v1.37.2+k3s1. Discovery PASS only. This does NOT confirm newest tag overall, AWX Operator compatibility with Kubernetes 1.37, or PostgreSQL storage configuration support. No installation/configuration changes. Next AWX-006M: read-only inspect repository tags and versioned AWX Operator PostgreSQL storage documentation before choosing version.

### AWX-006M — PARTIAL PASS: tags and deployment inventory; storage documentation unresolved

User on ubuntu-awx-01 retrieved first 30 ansible/awx-operator repository tags via GitHub API, headed by 2.19.1, 2.19.0, 2.18.0, through 2.1.0. Attempted raw URL for tag 2.19.1 docs/user-guide/advanced-configuration/persisting-data.md returned HTTP 404, so PostgreSQL storage fields and compatibility remain unverified. K3s deployments kube-system coredns, local-path-provisioner, metrics-server all 1/1, no AWX CRDs shown. No changes. Status PARTIAL PASS; next AWX-006N inspect repository tree and versioned CRD/roles directly before choosing PostgreSQL storage configuration.

### AWX-006N — PASS: AWX Operator 2.19.1 repository tree located

User executed on ubuntu-awx-01 read-only GitHub API tree for tag 2.19.1: 299 files, untruncated. Found docs/user-guide/database-configuration.md; config/crd/bases/awx.ansible.com_awxs.yaml; roles/installer/templates/statefulsets/postgres.yaml.j2; other PostgreSQL templates and installer tasks. Repository source paths verified, but exact storage fields and compatibility with K3s v1.37.2+k3s1 not yet established. No Kubernetes or filesystem changes. Next AWX-006O inspect versioned database docs, AWX CRD storage properties, and PostgreSQL StatefulSet template before storage provisioning.

### AWX-006O — PASS: AWX Operator 2.19.1 PostgreSQL storage configuration source inspected

User executed read-only source inspection on ubuntu-awx-01, with successful results: docs/user-guide/database-configuration.md documents postgres_storage_requirements (default 8Gi), postgres_storage_class (defaults to cluster default when unspecified), postgres_data_volume_init; AWX CRD config/crd/bases/awx.ansible.com_awxs.yaml declares those fields; roles/installer/templates/statefulsets/postgres.yaml.j2 uses volumeClaimTemplates ReadWriteOnce, optional storageClassName from postgres_storage_class and requests.storage. postgres_data_volume_init mounts PVC via subPath and handles permissions; postgres_data_path customization not supported with default PostgreSQL 15 image. Proposed CR postgres_storage_class: awx-postgresql, requests.storage: 30Gi, postgres_data_volume_init: true; 30Gi is design proposal, not a default. Source-level feature verification PASS. Compatibility with Kubernetes v1.37.2+k3s1 not yet established. Next: prepare static local PV and non-default StorageClass manifest, inspect via kubectl client-side dry-run before applying; retain policy, node affinity and mount guards. No resources changed.

### AWX-006P — PASS: client-side validation of static PostgreSQL StorageClass and PV

User ran on ubuntu-awx-01: verified dedicated filesystem UUID and data directory; created local ~/awx-postgresql-storage.yaml with non-default StorageClass awx-postgresql (kubernetes.io/no-provisioner, WaitForFirstConsumer, Retain, allowVolumeExpansion false) and static local PV awx-postgresql-pv (30Gi, ReadWriteOnce, Retain, path /var/lib/awx-postgresql/data, nodeAffinity kubernetes.io/hostname ubuntu-awx-01). kubectl apply --dry-run=client --validate=true reported both created (dry run); post-check confirmed neither resource actually exists. PASS for client-side validation only; not applied. Safety gap: local PV does not validate underlying filesystem UUID; verify mount dependency before deployment.

### AWX-006Q — PASS: K3s systemd mount dependency inspection

User verified on ubuntu-awx-01: k3s service active/enabled; FragmentPath /etc/systemd/system/k3s.service, no DropInPaths, RequiresMountsFor empty. Unit currently Wants/After network-online.target, Restart=always, K3s server with traefik/servicelb disabled and node-ip 172.16.0.17. systemd mount unit var-lib-awx\\x2dpostgresql.mount generated from /etc/fstab active (mounted) /dev/sdb1 ext4, UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253, rw. Inspection PASS; no changes. Next: prepare narrowly scoped systemd drop-in RequiresMountsFor=/var/lib/awx-postgresql, inspect syntax before activation; note path dependency does not independently check UUID and cannot protect after mount loss.

### AWX-006R — PASS: K3s mount-dependency drop-in created, not yet activated

User executed on ubuntu-awx-01: verified correct PostgreSQL filesystem UUID and active K3s, confirmed drop-in absent, created /etc/systemd/system/k3s.service.d/10-require-awx-postgresql-mount.conf with [Unit] RequiresMountsFor=/var/lib/awx-postgresql and mode 0644, displayed contents, sudo systemd-analyze verify k3s.service returned no errors, K3s remained active. PASS for creation and syntax verification. No systemctl daemon-reload or K3s restart yet. Next AWX-006S: systemctl daemon-reload (no restart), inspect RequiresMountsFor, Requires and After and mount unit; verify K3s active and Kubernetes Ready. Caveat RequiresMountsFor is a startup ordering/requirement, not independent UUID validation or protection after mount disappears.

### AWX-006S — PARTIAL PASS: systemd dependency activated; verification assertion failed

User on ubuntu-awx-01 verified correct PostgreSQL mount UUID and drop-in, ran systemctl daemon-reload successfully. systemctl show k3s displayed RequiresMountsFor=/var/lib/awx-postgresql and DropInPaths=/etc/systemd/system/k3s.service.d/10-require-awx-postgresql-mount.conf. Requires and After each include escaped/quoted mount unit var-lib-awx\\x2dpostgresql.mount. Script halted at Step 6 due to strict grep comparison of systemd escaped representation, not evidence of a missing dependency. Steps 7-10 not executed; K3s readiness after reload not yet reverified. No K3s restart. Next AWX-006S.1 use systemctl show -p RequiresMountsFor and systemctl list-dependencies --plain --all k3s.service or systemctl show -p Requires/-p After with normalized output, verify mount active and node Ready. No further changes until verified.

### AWX-006S.1 — PASS: corrected K3s PostgreSQL mount dependency verification

User verified on ubuntu-awx-01: systemctl show k3s RequiresMountsFor=/var/lib/awx-postgresql; systemctl list-dependencies k3s.service --all --plain includes var-lib-awx\\x2dpostgresql.mount, dev-sdb1.device and filesystem-check unit for UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253; mount unit active; mounted UUID matches; k3s active; node ubuntu-awx-01 Ready; kube-system coredns/local-path-provisioner/metrics-server each 1/1. Corrected verification PASS; resolves AWX-006S earlier escaped-name assertion failure. No restart or other changes. Next AWX-006T apply previously validated nondefault awx-postgresql StorageClass and static local PV, after rechecking filesystem and resource absence. Caution: RequiresMountsFor enforces startup dependency, not ongoing UUID monitoring or guaranteed failure protection after mount loss.

### AWX-006T — PASS: PostgreSQL static local StorageClass and PersistentVolume created

User executed on ubuntu-awx-01: verified expected UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253, data directory and K3s RequiresMountsFor, revalidated ~/awx-postgresql-storage.yaml with kubectl client dry run, then successfully applied. StorageClass awx-postgresql provisioner kubernetes.io/no-provisioner, reclaim Retain, WaitForFirstConsumer, allowVolumeExpansion false, nondefault. PV awx-postgresql-pv 30Gi RWO Retain storageClass awx-postgresql, local.path /var/lib/awx-postgresql/data, phase Available, no claim. Default K3s local-path remains default (rancher.io/local-path, Delete). PASS. No AWX Operator or PostgreSQL workload installed. Next AWX-006U: read-only post-creation inspect storageClass, PV node affinity and PVC inventory, mount identity and K3s node readiness; then operator deployment planning. Note 30Gi is declared PV capacity not enforced filesystem quota.

### AWX-006U — PASS: independent live Kubernetes PostgreSQL storage verification

User executed on ubuntu-awx-01: confirmed UUID 532571bf-d66d-4b59-8d99-2bdaca4e3253 mounted at /var/lib/awx-postgresql. Live StorageClass awx-postgresql: kubernetes.io/no-provisioner, Retain, WaitForFirstConsumer, allowVolumeExpansion false. Live PV awx-postgresql-pv: 30Gi, ReadWriteOnce, Retain, local.path /var/lib/awx-postgresql/data, node affinity kubernetes.io/hostname In [ubuntu-awx-01], Available; assertions PASS. No PVCs in any namespace. Default local-path StorageClass unchanged. Kubernetes node ubuntu-awx-01 Ready. PASS. PostgreSQL storage foundation verified; no operator or database deployed. Next AWX-007A: read-only operator installation prerequisites and cluster compatibility inspection before deploying AWX Operator 2.19.1 on K3s v1.37.2+k3s1.

### AWX-007A — PASS: read-only AWX Operator installation prerequisite inspection

User executed on ubuntu-awx-01: K3s client/server v1.37.2+k3s1, Kustomize v5.8.1, single node ubuntu-awx-01 Ready control-plane 172.16.0.17 Ubuntu 24.04.5 LTS kernel 6.8.0-151-generic, containerd 2.3.7-k3s1; 4 CPUs, 12247640Ki memory, 110 pod capacity. git/curl installed; make/docker/helm absent. Only default Kubernetes namespaces; no AWX CRDs or deployments. kube-system coredns/local-path-provisioner/metrics-server 1/1. Static PostgreSQL PV awx-postgresql-pv 30Gi RWO Retain Available; awx-postgresql nondefault StorageClass, local-path remains default. git ls-remote tag 2.19.1 reachable at dd37ebd440edf953d822f2c134833a44a8e77532. K3s service active. Inspection PASS, installation readiness conditional on installation method and operator compatibility with Kubernetes 1.37; no changes made. Next AWX-007B: inspect pinned operator release installation manifests and prerequisites using read-only git archive/clone or GitHub source before choosing tools, with no operator deployment.

### AWX-007B — PASS with installation follow-up: pinned operator source inspection

User executed on ubuntu-awx-01: K3s node Ready; git ls-remote tag 2.19.1 resolves dd37ebd440edf953d822f2c134833a44a8e77532; README retrieved (documentation hosted at awx-operator.readthedocs.io); config/default/kustomization.yaml retrieved: namespace awx, namePrefix awx-operator-, resources ../crd, ../rbac, ../manager, manager_auth_proxy_patch.yaml. config/manager/manager.yaml shows development image controller:latest, WATCH_NAMESPACE, resources, pull-secret reference. No AWX deployments present (only healthy kube-system). Read-only inspection PASS. Installation method/image substitution not yet verified; do NOT deploy raw manager manifest with controller:latest. Next AWX-007C inspect tag's release image references, config/manager/kustomization.yaml, installation documentation and examples, with no cluster mutation. K3s 1.37 runtime compatibility remains unverified.

### AWX-007C — PASS: operator release image and official Kustomize installation documented

User-provided output from ubuntu-awx-01: pinned tag 2.19.1 config/manager/kustomization.yaml maps image controller to quay.io/ansible/awx-operator with newTag latest; manager.yaml has controller:latest and IfNotPresent, WATCH_NAMESPACE from metadata.namespace, imagePullSecrets redhat-operators-pull-secret. Makefile IMG defaults quay.io/ansible/awx-operator:$(VERSION), deploy sets image via kustomize. docs/installation/basic-install.md documents local kustomization.yaml with remote resource github.com/ansible/awx-operator/config/default?ref=<tag>, images override newTag <tag>, namespace awx, then kubectl apply -k . GitHub source read PASS; K3s node Ready; no AWX deployments. No installation performed. Plan: pin operator 2.19.1 explicitly, render and inspect manifests before apply, validate registry image availability and Kubernetes API compatibility separately. Do not expose admin passwords or secrets from sample docs.

### AWX-007D — PASS: AWX Operator 2.19.1 registry tag and OCI image index verified

User executed on ubuntu-awx-01: uname -m x86_64; Kubernetes node architecture amd64. Quay API tag ansible/awx-operator:2.19.1 exists, last modified 2024-07-02, manifest list true, 8 child manifests present, index digest sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901. Registry HEAD returned HTTP/2 200, content-type application/vnd.oci.image.index.v1+json and matching docker-content-digest. K3s node Ready; no AWX deployments. PASS for tag/index existence, NOT YET proof of linux/amd64 child architecture, successful image pull, or compatibility with K3s v1.37.2. No cluster changes. Next AWX-007E read-only GET OCI index and check linux/amd64 platform and digest; avoid exposing secrets.

### AWX-007E — PASS: pinned AWX Operator OCI index includes Linux/AMD64

User output from ubuntu-awx-01: Kubernetes node architecture amd64; GET quay.io/v2/ansible/awx-operator/manifests/2.19.1 returned OCI index application/vnd.oci.image.index.v1+json with linux/amd64 child digest sha256:53ac69ccc5d8f492f92daa9bfee894797a3aa091bc9291c80b333ebc04779a33; other platform entries arm64, s390x, ppc64le and unknown/unknown metadata entries. Pinned image index digest from AWX-007D sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901. Node Ready; only kube-system deployments, no AWX. PASS for registry architecture check; actual image pull and runtime compatibility on Kubernetes v1.37.2+k3s1 not yet proven. No changes. Next AWX-007F prepare local pinned Kustomize overlay, render without applying, inspect namespace/CRDs/RBAC/deployment/image and any deprecated APIs; do not deploy.

### AWX-007F — PASS: pinned Kustomize operator manifests rendered locally without deployment

User executed on ubuntu-awx-01. Created /home/deploy/awx-operator-install/kustomization.yaml with remote resource github.com/ansible/awx-operator/config/default?ref=2.19.1, namespace awx, immutable image index digest sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901. sudo k3s kubectl kustomize rendered /home/deploy/awx-operator-install/operator-rendered.yaml (3280 lines, 132705 bytes). Image substitution verified at line 3248. Render includes Namespace awx; 4 CRDs (awxbackups, awxmeshingresses, awxrestores, awxs); ServiceAccount, Roles, ClusterRoles, bindings, ConfigMap, Service, operator Deployment. K3s node Ready before/after; no AWX deployment in cluster. PASS for render only; server-side API acceptance and runtime compatibility with K3s v1.37.2 unverified. No cluster mutation. Next AWX-007G validate rendered manifest locally/client-side and inspect API compatibility, namespace, RBAC, deployment before any apply; avoid relying on server dry-run to prove CRDs can be installed without effects.

### AWX-007G — PARTIAL PASS: client validation succeeds; server dry-run blocked by absent awx namespace

User ran on ubuntu-awx-01: rendered manifest exists; immutable image digest verified. kubectl create --dry-run=client --validate=false -f rendered.yaml -o name recognized 16 resources (namespace, four AWX CRDs, service account, RBAC, ConfigMap, Service, Deployment). kubectl apply --dry-run=server --validate=strict accepted namespace, four CRDs and three cluster-scoped RBAC objects, but eight namespace-scoped objects returned NotFound: namespaces awx not found because server dry-run does not persist the namespace. Script continued as designed and ended. Confirmed awx namespace absent, no AWX deployment, node Ready. PARTIAL PASS (namespace dependency; not evidence of incompatible APIs). No cluster mutations. Next AWX-007H create ONLY empty namespace awx after explicit step authorization, then repeat strict server dry-run and inspect unchanged cluster. Do not apply operator resources yet. K3s 1.37 runtime compatibility remains unverified.

### AWX-007H — PASS: empty awx namespace created; strict server-side operator dry-run accepted

User executed on ubuntu-awx-01: K3s node Ready; verified namespace awx absent, then created only namespace awx (Active). sudo k3s kubectl apply --dry-run=server --validate=strict -f /home/deploy/awx-operator-install/operator-rendered.yaml accepted all 16 rendered resources: namespace, 4 AWX CRDs, ServiceAccount, 2 Roles, 2 ClusterRoles, 2 RoleBindings, 1 ClusterRoleBinding, ConfigMap, Service, Deployment. Namespace produced expected missing last-applied-configuration annotation warning from imperative creation; dry-run reported configured but did not persist patch. No Deployment or Pods in awx; no AWX CRDs installed; node Ready. PASS for API acceptance; no operator deployed. Next AWX-007I install pinned operator manifests using previously validated rendered YAML only, then check rollout and pods/logs; no AWX custom resource creation or PostgreSQL PVC yet. Operator runtime compatibility with K3s 1.37.2 still unproven until rollout.

### AWX-007I — PARTIAL PASS: operator resources installed; rollout blocked by unavailable kube-rbac-proxy image

User executed on ubuntu-awx-01. Applied pinned /home/deploy/awx-operator-install/operator-rendered.yaml. Namespace awx configured (expected last-applied annotation warning); four AWX CRDs created (awxbackups v1beta1, awxmeshingresses v1alpha1, awxrestores v1beta1, awxs v1beta1); ServiceAccount, RBAC, ConfigMap, metrics Service, Deployment created. Operator rollout timed out after 180s; Deployment awx-operator-controller-manager 0/1, Pod 1/2 ImagePullBackOff. Container awx-manager using quay.io/ansible/awx-operator@sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901 pulled, started and became leader. kube-rbac-proxy image gcr.io/kubebuilder/kube-rbac-proxy:v0.15.0 returned NotFound and ErrImagePull/ImagePullBackOff; missing redhat-operators-pull-secret warning also observed but operator manager pulled successfully. PV awx-postgresql-pv 30Gi RWO Retain remains Available; node Ready. No AWX application custom resource or PostgreSQL PVC created. PARTIAL PASS; next AWX-007J read-only inspect Deployment proxy args/ports/security, source kustomize proxy patch, and alternative image registry metadata, before controlled patch. Do not reinstall operator or change unrelated cluster.

### AWX-007J — PASS: read-only diagnosis isolates operator rollout to missing proxy image

On ubuntu-awx-01, inspected live awx-operator-controller-manager Deployment: kube-rbac-proxy image gcr.io/kubebuilder/kube-rbac-proxy:v0.15.0, args secure-listen 0.0.0.0:8443 upstream http://127.0.0.1:8080/, logtostderr=true, v=0; 8443/TCP, requests 5m/64Mi, limits 500m/128Mi. awx-manager pinned quay.io/ansible/awx-operator@sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901, health 6789, metrics 127.0.0.1:8080, leader election; ready/running. Original proxy registry HEAD HTTP 404. Alternative quay.io/brancz/kube-rbac-proxy:v0.15.0 HEAD HTTP 200, Docker manifest list digest sha256:2c7b120590cbe9f634f5099f2cbb91d0b668569023a81505ca124a5c437e7663. Pod 1/2 ImagePullBackOff solely proxy; missing redhat-operators-pull-secret warning but manager image pulled. Node Ready. Read-only diagnosis PASS; rollout still blocked. Next AWX-007K read-only check replacement OCI/Docker manifest list includes linux/amd64 before patching and persist future Kustomize patch. No changes performed in AWX-007J.

### AWX-007K — PASS: alternative kube-rbac-proxy OCI index includes Linux/AMD64

Read-only on ubuntu-awx-01. Kubernetes node architecture amd64. quay.io/brancz/kube-rbac-proxy:v0.15.0 returned Docker manifest list with linux/amd64 child sha256:a02db6144ae2a082e799f0c3a4ecd82f28a91dbd9885040221ff904e957ab95a (also arm, arm64, ppc64le, s390x). Registry-reported immutable manifest-list digest from AWX-007J: sha256:2c7b120590cbe9f634f5099f2cbb91d0b668569023a81505ca124a5c437e7663. Operator Deployment remains 0/1; Pod 1/2 ImagePullBackOff for unavailable gcr.io/kubebuilder/kube-rbac-proxy:v0.15.0; node Ready. PASS for architecture check; image pull/runtime not yet verified. Next AWX-007L persist Kustomize image override for proxy with immutable digest, render and inspect without cluster changes; subsequent step will apply controlled correction.

### AWX-007L — PASS: persistent proxy image override rendered; no cluster changes

On ubuntu-awx-01, updated /home/deploy/awx-operator-install/kustomization.yaml to retain AWX operator image quay.io/ansible/awx-operator@sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901 and override unavailable gcr.io/kubebuilder/kube-rbac-proxy with quay.io/brancz/kube-rbac-proxy@sha256:2c7b120590cbe9f634f5099f2cbb91d0b668569023a81505ca124a5c437e7663. Rendered /home/deploy/awx-operator-install/operator-corrected.yaml successfully. Diff against original operator-rendered.yaml showed exactly one changed line at ~3213 (proxy image reference), no other manifest changes. Verified old image absent from corrected manifest. Live Deployment remains unchanged: proxy still gcr.io/kubebuilder/kube-rbac-proxy:v0.15.0, AWX manager pinned digest. K3s node Ready. PASS, no cluster changes. Next AWX-007M strict server-side dry-run corrected manifest, then apply only if validation succeeds, wait for rollout and inspect events; no AWX custom resource or PostgreSQL PVC.

### AWX-007M — PASS: corrected pinned AWX Operator successfully rolled out

User supplied complete AWX-007M terminal output (2026-11-23 UTC). On ubuntu-awx-01, strict server-side dry-run accepted corrected /home/deploy/awx-operator-install/operator-corrected.yaml. Applied 16 resources; namespace, CRDs, SA, RBAC, ConfigMap and Service largely unchanged; manager Role configured; operator Deployment configured. Verified proxy image quay.io/brancz/kube-rbac-proxy@sha256:2c7b120590cbe9f634f5099f2cbb91d0b668569023a81505ca124a5c437e7663 and AWX manager image quay.io/ansible/awx-operator@sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901. kubectl rollout status succeeded; Deployment 1/1 available. New Pod awx-operator-controller-manager-5bc888784-tgrkz 2/2 Running, 0 restarts, node ubuntu-awx-01; old Pod awx-operator-controller-manager-5dddf49d-rgjjt terminating and old ReplicaSet scaled to 0. Quay proxy image successfully pulled (~25MB) and started; AWX manager started. Old image pull errors in events refer to previous Pod. awx-postgresql-pv 30Gi RWO Retain Available; node Ready. PASS for operator rollout; no AWX custom resource or PostgreSQL PVC created. Next AWX-007N verify steady-state pods, deployment, CRDs, operator logs and PV before AWX instance provisioning.

### AWX-007N — PASS: AWX Operator steady-state health verified

User executed read-only verification on ubuntu-awx-01 (2026-11-23 UTC). Deployment awx-operator-controller-manager 1/1 available and rolled out. Pod awx-operator-controller-manager-5bc888784-tgrkz 2/2 Running, zero restarts; awx-manager and kube-rbac-proxy ready. Manager logs show watching namespace awx, leader lease acquired 02:05:00Z, controllers for AWX, AWXBackup, AWXRestore and AWXMeshIngress started with four workers each, metrics and health listeners started; no errors in shown log tail. Proxy logs warn deprecated --logtostderr and future removal of insecure listen/certless operation; proxy generated self-signed TLS cert and listening securely on 0.0.0.0:8443. Four AWX CRDs installed. No AWX custom resource yet. StorageClass awx-postgresql no-provisioner Retain WaitForFirstConsumer; static PV awx-postgresql-pv 30Gi RWO Retain Available; no PVCs. K3s node Ready. PASS; operator installation and initial health verification complete. Next AWX-008A inspect AWX CRD schema and operator-supported PostgreSQL/ingress/service fields read-only before authoring AWX instance custom resource. No app/database created.

### AWX-008A — PASS: installed AWX CRD supports planned PostgreSQL storage configuration

Read-only on ubuntu-awx-01. AWX Operator Deployment rolled out. AWX v1beta1 CRD schema includes postgres_storage_class (string), postgres_storage_requirements (object with requests/limits), postgres_data_volume_init (boolean); service_type enum ClusterIP/NodePort/LoadBalancer (case variants); replicas default 1, admin_user default admin; ingress and secret configuration supported. StorageClass awx-postgresql kubernetes.io/no-provisioner Retain WaitForFirstConsumer; PV awx-postgresql-pv 30Gi RWO Retain Available; no PVCs in awx; no AWX custom resource; node Ready. PASS. Next AWX-008B read-only inspect operator source for PostgreSQL PVC template, generated PVC name, selectors, capacity, and pod scheduling behavior before creating AWX custom resource. No app or DB created.

### AWX-008B — PARTIAL PASS: PostgreSQL storage verified; candidate PVC template URL 404

On ubuntu-awx-01, AWX Operator rollout successful. Candidate source URL https://raw.githubusercontent.com/ansible/awx-operator/2.19.1/roles/installer/templates/postgres-pvc.yml.j2 returned HTTP 404; path unverified, no inference of operator defect. Git tag 2.19.1 resolves dd37ebd440edf953d822f2c134833a44a8e77532. StorageClass awx-postgresql provisioner kubernetes.io/no-provisioner, Retain, WaitForFirstConsumer, expansion false. PV awx-postgresql-pv 30Gi RWO Filesystem Retain, local path /var/lib/awx-postgresql/data, nodeAffinity kubernetes.io/hostname=ubuntu-awx-01, Available. No PVCs or AWX CR in namespace awx. Node Ready. PARTIAL PASS due to missing source template inspection. Next AWX-008B.1 read-only inspect pinned git source tree via shallow checkout/archive to locate actual PVC template and report name/storage fields; no cluster changes.

### AWX-008B.1 — PASS: located PostgreSQL storage generation in pinned operator source

Read-only on ubuntu-awx-01. Cloned AWX Operator tag 2.19.1 to temporary directory; verified exact commit dd37ebd440edf953d822f2c134833a44a8e77532. Source inspection located PostgreSQL StatefulSet template roles/installer/templates/statefulsets/postgres.yaml.j2, with postgres_storage_class at lines 159-160 and postgres_storage_requirements.limits.storage / requests.storage at 163-169; defaults roles/installer/defaults/main.yml around line 397; separate storage PVC template roles/installer/templates/storage/persistent.yaml.j2. No standalone postgres-pvc template; prior 404 was wrong path. The source search found PVC kind in backup/restore and storage templates, indicating need to inspect StatefulSet volumeClaimTemplates directly. Operator rollout successful, StorageClass awx-postgresql and static PV awx-postgresql-pv 30Gi RWO Retain Available; no AWX CR or PVC; node Ready. PASS source location, not yet validated generated claim name/access mode. Next AWX-008B.2 inspect exact relevant source lines and default values read-only before authoring AWX CR.

### AWX-008B.2 — PASS: PostgreSQL StatefulSet claim template verified against pinned source

User-provided source inspection from AWX Operator tag 2.19.1 commit dd37ebd440edf953d822f2c134833a44a8e77532. roles/installer/templates/statefulsets/postgres.yaml.j2: StatefulSet name '{{ ansible_operator_meta.name }}-postgres-{{ supported_pg_version }}' (line 6), replicas 1; volumeClaimTemplates metadata.name 'postgres-{{ supported_pg_version }}' (line 155), accessModes ReadWriteOnce (lines 157-158), storageClassName from postgres_storage_class (159-160), resources.requests.storage from postgres_storage_requirements.requests.storage (167-169), optional limits.storage (163-165). Postgres container and optional init container mount claim via subPath. roles/installer/defaults/main.yml:397-399 default postgres storage request 8Gi, postgres_data_volume_init false at 418, postgres_init_container_commands default chown 26:0 /var/lib/pgsql/data at 419-420. roles/installer/templates/storage/persistent.yaml.j2 is for projects persistence, not PostgreSQL. Existing StorageClass awx-postgresql no-provisioner Retain WaitForFirstConsumer, PV awx-postgresql-pv 30Gi RWO Retain Available; no PVC, no AWX CR; operator rolled out. PASS. Plan explicit postgres_storage_class=awx-postgresql and requests.storage=30Gi, postgres_data_volume_init=true; first verify supported_pg_version and effective defaults before creating AWX CR, then dry-run. StatefulSet-created PVC naming depends on resolved PostgreSQL version and instance name; not yet established.

### AWX-008C — PASS: PostgreSQL 15 and StatefulSet PVC naming verified

Read-only inspection on ubuntu-awx-01 of AWX Operator 2.19.1 pinned source commit dd37ebd440edf953d822f2c134833a44a8e77532. roles/installer/vars/main.yml:7 supported_pg_version: 15. roles/installer/defaults/main.yml:260-261 default PostgreSQL image quay.io/sclorg/postgresql-15-c9s:latest (database_configuration.yml may select RELATED_IMAGE_AWX_POSTGRES or user image instead); defaults postgres_data_volume_init false and init commands chown 26:0 /var/lib/pgsql/data, chmod 700 /var/lib/pgsql/data. StatefulSet template name '{{ ansible_operator_meta.name }}-postgres-15', volumeClaimTemplates name postgres-15, RWO, configurable postgres_storage_class and postgres_storage_requirements.requests.storage. If AWX CR metadata.name=awx, predicted StatefulSet awx-postgres-15, Pod awx-postgres-15-0, PVC postgres-15-awx-postgres-15-0 (Kubernetes StatefulSet naming convention); these resources do not exist yet. Operator rollout successful. StorageClass awx-postgresql no-provisioner Retain WaitForFirstConsumer; PV awx-postgresql-pv 30Gi RWO Retain Available. No AWX CR or PVC. PASS. Next step prepare and server-side dry-run AWX CR with explicit ClusterIP, postgres_storage_class awx-postgresql, request 30Gi, postgres_data_volume_init true, optionally postgres_keep_pvc_after_upgrade true; no actual apply yet. Verify planned name and CRD validation.

### AWX-008D — PASS: AWX application manifest created and server-side strict dry-run validated

User executed on ubuntu-awx-01. Created /home/deploy/awx-application/awx.yaml (refused overwrite if already existed) with AWX v1beta1 custom resource metadata.name=awx, namespace=awx; spec service_type ClusterIP, replicas 1, postgres_storage_class awx-postgresql, postgres_storage_requirements.requests.storage 30Gi, postgres_data_volume_init true, postgres_keep_pvc_after_upgrade true. Operator Deployment rollout successful. sudo k3s kubectl apply --dry-run=server --validate=strict -f /home/deploy/awx-application/awx.yaml returned 'awx.awx.ansible.com/awx created (server dry run)'. No AWX CR or PVC was actually created. Dedicated PV awx-postgresql-pv 30Gi RWO Retain Available/unclaimed, StorageClass awx-postgresql; node Ready. PASS: Kubernetes API schema acceptance only, not proof of runtime reconciliation, image pulls, PVC binding or AWX readiness. Next AWX-008E apply exact reviewed manifest, then inspect AWX CR, PVC, PV, pods, events; avoid outputting secret values and do not change unrelated clusters.

### AWX-008E — PARTIAL PASS: AWX CR applied, PostgreSQL running and dedicated PV bound; AWX web/task initializing

User ran on ubuntu-awx-01. Operator rollout successful and AWX CR awx created after strict server-side dry-run. After 30-second initial reconciliation, operator Pod 2/2 Running zero restarts; PostgreSQL StatefulSet awx-postgres-15 1/1 Ready, Pod awx-postgres-15-0 1/1 Running zero restarts; PVC postgres-15-awx-postgres-15-0 Bound to dedicated awx-postgresql-pv 30Gi RWO StorageClass awx-postgresql; PV Bound claim awx/postgres-15-awx-postgres-15-0 Retain. AWX task Deployment 0/1, Pod 0/4 Init:0/2 at age 4 seconds; AWX web Deployment 0/1, Pod 0/3 ContainerCreating at age 5 seconds. Services: awx-service ClusterIP 10.43.152.163:80, PostgreSQL headless service 5432. Events show PostgreSQL image quay.io/sclorg/postgresql-15-c9s:latest pulled and started, AWX quay.io/ansible/awx:24.6.1 being pulled, redis:7 pulled/started. Historical old operator proxy ImagePullBackOff warnings are from replaced pod, not current. Node Ready. PARTIAL PASS because AWX application readiness unverified; no external access configured. Next AWX-008F read-only wait and inspect web/task rollout, Pods, AWX status, PVC and recent events; avoid secrets.

### AWX-008F — PASS: AWX 24.6.1 web/task and PostgreSQL workloads ready

User verification on ubuntu-awx-01: operator deployment rolled out; awx-web deployment 1/1 Available, Pod 3/3 Running zero restarts; awx-task deployment 1/1 Available, Pod 4/4 Running zero restarts; PostgreSQL StatefulSet awx-postgres-15 1/1, Pod 1/1 Running zero restarts; operator Pod 2/2 Running zero restarts. AWX migration Job awx-migration-24.6.1 Completed zero restarts. AWX CR generation 1, version 24.6.1, image quay.io/ansible/awx:24.6.1, conditions Running=True, Failure=False, Successful=False at time of capture (operator reconciliation status should be rechecked; do not misstate Successful=True). Admin username admin and Secret names are reported; secret values not recorded. PVC postgres-15-awx-postgres-15-0 Bound to awx-postgresql-pv 30Gi RWO Retain. Service awx-service ClusterIP 10.43.152.163:80, no external IP. Node Ready. PASS for Kubernetes workload readiness; application HTTP/API functionality and user login still unverified. Next AWX-008G read-only internal HTTP checks through kubectl service port-forward with local curl, AWX CR conditions, endpoints and migration job; do not reveal credentials or expose service publicly.

### AWX-008G — PASS: Internal AWX HTTP and API functional checks

On ubuntu-awx-01, awx-web and awx-task Deployments successfully rolled out. awx-service ClusterIP 10.43.152.163:80 backed by endpoint 10.42.0.9:8052. AWX migration Job awx-migration-24.6.1 Complete 1/1 (65 seconds). Temporary loopback-only kubectl port-forward service/awx-service 18080:80 started; initial curl connection refused during startup then succeeded. GET /api/ returned valid AWX REST API root JSON; GET /api/v2/ping/ returned version 24.6.1, ha False, active_node awx-web-7cf548985-cxt77 (install UUID redacted). GET / returned HTTP 200. AWX CR conditions Failure=False, Running=True reason Successful, Successful=True reason Successful. Deprecated v1 Endpoints informational warning. PASS for internal HTTP/API functionality; no authenticated login or workstation browser access yet. Next AWX-008H verify controlled SSH tunnel prerequisites and connectivity without changing service exposure or disclosing credentials. Do not publish secrets.

### AWX-008H — PARTIAL PASS: SSH service active, enablement check stopped script

On ubuntu-awx-01, hostname check PASS. systemctl is-active ssh returned active; systemctl is-enabled ssh returned disabled (nonzero), causing set -e to terminate script during section 2. No subsequent effective sshd forwarding settings, listener, AWX readiness, EndpointSlice, or conditions were executed; do not infer their status. No configuration changed. Next AWX-008H.1 inspect ssh.service and ssh.socket enablement, active state, unit triggers and effective forwarding settings read-only; decide whether service is socket-activated before enabling anything.

### AWX-008H.1 — PASS: SSH socket activation and TCP forwarding verified

Read-only checks on ubuntu-awx-01: ssh.service active/running but disabled; ssh.socket active/running and enabled, listening on 0.0.0.0:22 and [::]:22, triggering ssh.service. Thus ssh.service disabled is expected socket activation, not an error; no change required. sshd effective settings: pubkeyauthentication yes, gatewayports no, allowtcpforwarding yes, disableforwarding no, permitopen any. ss confirms port 22 listeners. SSH logs show successful deploy account ED25519 public-key logins from Windows workstation 172.16.0.14 (fingerprint omitted). PASS. Next step Windows PowerShell localhost SSH tunnel to ubuntu-awx-01 (172.16.0.17) with local port 18080; AWX Kubernetes service remains ClusterIP. Need verify key path before assuming it is the staging key; avoid putting credentials in public documentation.

### AWX-008I — PARTIAL PASS: Windows SSH tunnel blocked by public-key authentication

Windows workstation 172.16.0.14: OpenSSH client located at C:\\WINDOWS\\System32\\OpenSSH\\ssh.exe; local TCP 18080 available. Attempted localhost-only SSH local forwarding 127.0.0.1:18080 to AWX service 10.43.152.163:80 via deploy@172.16.0.17. First-use ED25519 host-key prompt accepted and host recorded in known_hosts without out-of-band fingerprint verification; observed fingerprint SHA256:llc/QNclZ6QYc/uZ/OMFCNqRINhGNPiM4dBAEdWYfu4 (public host fingerprint, not a credential). SSH authentication failed: Permission denied (publickey). Tunnel not established. Next step: verify ED25519 host-key fingerprint via existing authenticated SSH session/Hyper-V console and identify correct Windows private key before retry. No SSH server or Kubernetes changes.

### AWX-008I.1A — PASS: SSH host identity fingerprint matched

User ran ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub -E sha256 on ubuntu-awx-01 and reported ED25519 SHA256:llc/QNclZ6QYc/uZ/OMFCNqRINhGNPiM4dBAEdWYfu4. This exactly matches the Windows first-connect SSH host-key prompt from AWX-008I.1. Host identity verified assuming the command ran in trusted existing session or Hyper-V console. No host key changes required. AWX-008I.1B Windows key/agent inventory remains pending; tunnel not yet established.

### AWX-008I.1B — PASS: Windows SSH key inventory; agent unavailable

Windows PowerShell output lists private-key filenames C:\\Users\\johns\\.ssh\\id_ed25519_k8s and C:\\Users\\johns\\.ssh\\secureheadway_staging. ssh-add -l reports Error connecting to agent: No such file or directory. SSH agent service listing contained name ssh-agent but its status/start type were not clearly visible in pasted table; do not infer start type. Direct ssh -i key selection is available without agent. No key contents or secret material published. Next AWX-008I.2 test public-key authentication against deploy@172.16.0.17 using explicit key files, BatchMode, IdentitiesOnly, no remote commands other than harmless hostname, and no port forwarding yet. AWX tunnel still pending.

### AWX-008I.2 — BLOCKED: SSH host-key trust lookup fails before key authentication

On Windows workstation, both private key files id_ed25519_k8s and secureheadway_staging exist. Each explicit ssh -i -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes deploy@172.16.0.17 hostname attempt stopped with 'No ED25519 host key is known for 172.16.0.17' and 'Host key verification failed'. Therefore neither key was actually tested for server authorization; do not classify them unauthorized. Earlier AWX-008I first-connect prompt had reported adding host to known_hosts and AWX-008I.1A independently verified host ED25519 SHA256:llc/QNclZ6QYc/uZ/OMFCNqRINhGNPiM4dBAEdWYfu4. Next AWX-008I.3 read-only inspect Windows ssh -G effective userknownhostsfile, hostname, identityfile, SSH config, and ssh-keygen -F known-hosts entries; no automatic acceptance or bypass of host key checking. Tunnel not established.

### AWX-008I.3 — PARTIAL PASS: workstation host trust established; staging key rejected

User clarified first AWX host-key acceptance occurred on Hyper-V host 172.16.0.11, while later key tests occurred on Windows development workstation 172.16.0.14, explaining distinct known_hosts trust. On Windows 172.16.0.14 (INTEL_I9_JAS), private key secureheadway_staging exists. SSH connection to deploy@172.16.0.17 prompted with ED25519 SHA256:llc/QNclZ6QYc/uZ/OMFCNqRINhGNPiM4dBAEdWYfu4, independently verified previously; user accepted and host added to workstation known_hosts. Explicit -i secureheadway_staging -o IdentitiesOnly=yes authentication returned Permission denied (publickey). Therefore workstation SSH host trust PASS, staging key authentication FAIL. Next test id_ed25519_k8s with strict host key checking and explicit key, read-only; no server changes or secrets published. SSH tunnel still not established.

### AWX-008I.4 — PASS: Windows OpenSSH authenticates using MobaXterm key

On Windows development workstation 172.16.0.14, C:\\Users\\johns\\.ssh\\id_ed25519_k8s exists. Interactive ssh.exe -i <key> -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes deploy@172.16.0.17 hostname prompted for private-key passphrase, returned ubuntu-awx-01, exit code 0. Confirms successful deploy SSH authentication using same key configured in working MobaXterm session. Earlier BatchMode=yes prevented interactive passphrase entry, explaining failure of key test. Host ED25519 fingerprint previously independently verified and workstation known_hosts populated. No SSH server changes, new keys or agent configuration necessary. Next AWX-008J open SSH tunnel with explicit key and interactive passphrase; verify from separate PowerShell terminal that localhost:18080 serves AWX. Tunnel not yet confirmed.

### AWX-008J — PARTIAL PASS: SSH tunnel reportedly remains connected

User answered yes to whether Windows PowerShell SSH local-forward command stayed connected without an error. Explicit passphrase-protected key C:\\Users\\johns\\.ssh\\id_ed25519_k8s and verified host identity used for SSH forwarding from Windows 127.0.0.1:18080 via deploy@172.16.0.17 to AWX ClusterIP 10.43.152.163:80. Report suggests tunnel process remains open, but no client-side HTTP request or forwarded traffic has yet been verified. Do not claim tunnel end-to-end functional until localhost HTTP/API tests. Next AWX-008K read-only Windows PowerShell test TCP localhost:18080 and HTTP GET / and /api/v2/ping/ with short timeout; redact install UUID. Keep tunnel PowerShell window open.

### AWX-008K — PASS: Windows-to-AWX SSH tunnel and HTTP/API connectivity verified

Windows workstation 172.16.0.14, with an established SSH local-forward tunnel to ubuntu-awx-01 172.16.0.17, verified Test-NetConnection 127.0.0.1:18080 TcpTestSucceeded=True. Invoke-WebRequest http://127.0.0.1:18080/ returned HTTP 200. Invoke-RestMethod http://127.0.0.1:18080/api/v2/ping/ returned AWX version 24.6.1, ha False (expected single instance). PASS: AWX service reachable end-to-end from Windows via encrypted SSH tunnel without public exposure or Kubernetes service changes. Browser visual login page and authenticated administrator login have not yet been verified. Next AWX-008L retrieve initial AWX admin password securely on ubuntu-awx-01 without printing it into chat, logs or public GitHub; verify browser login manually. SSH tunnel must remain running.

### AWX-008L — PASS: Administrator login verified; initial installation milestone complete

User confirmed successful interactive administrator login to AWX web interface from Windows workstation via established localhost SSH tunnel. Previous AWX-008K confirmed local TCP 127.0.0.1:18080, HTTP 200, AWX REST API v24.6.1. AWX-008L administrator login success is user-confirmed; secret password value was not shared, logged, or stored in public documentation. AWX installation milestone: dedicated ubuntu-awx-01, K3s, AWX Operator 2.19.1, AWX 24.6.1 web/task, PostgreSQL 15 with persistent dedicated PV, migration job, internal API, SSH tunnel and administrator login verified. AWX remains Kubernetes ClusterIP, not exposed publicly. Pending future validation: AWX project/inventory/credentials and job execution, GitHub integration, restart persistence, and operational hardening. Do not mark these as completed.

### AWX-009A — PASS: Pre-restart health and evidence of successful recent startup

User output UTC 2026-11-23 22:53:57 on ubuntu-awx-01: uptime 2 minutes; K3s service active and enabled; node Ready v1.37.2+k3s1 IP 172.16.0.17. AWX Operator, web, task deployments each 1/1 available; PostgreSQL StatefulSet 1/1; operator Pod 2/2, postgres Pod 1/1, task Pod 4/4, web Pod 3/3 all Running. AWX migration Pod Completed. Pods ~20h old despite 2-minute uptime, consistent with recovery across VM reboot; restart counters present, precise restart causes not yet established. PostgreSQL PVC postgres-15-awx-postgres-15-0 Bound to local PV awx-postgresql-pv 30Gi RWO Retain. /dev/sdb1 ext4 mounted rw at /var/lib/awx-postgresql; k3s systemd RequiresMountsFor=/var/lib/awx-postgresql and Requires/After mount unit verified. AWX CR version 24.6.1 conditions Failure=False, Running=True reason Successful, Successful=True reason Successful. awx-service ClusterIP 10.43.152.163:80; GET /api/v2/ping/ returned version 24.6.1, ha False. Host /var/lib/awx-postgresql and /var/lib/awx-postgresql/data show root:root mode 755; do not alter permissions without inspecting actual nested PGDATA and pod volume mount. All 15 checks completed. PASS for observed health; persistent DB data integrity and startup sequence require further read-only checks. No restart executed as part of AWX-009A.

### AWX-009B — PASS: PostgreSQL persistent storage mapping and ownership verified

On ubuntu-awx-01, /dev/sdb1 ext4 mounted rw at /var/lib/awx-postgresql. Host directory /var/lib/awx-postgresql/data root:root mode 755; nested /var/lib/awx-postgresql/data/data owner UID 26:root mode 700; actual nested userdata and PostgreSQL subdirectories UID 26, mode 700. PostgreSQL Pod awx-postgres-15-0 Ready; pg_isready reports /var/run/postgresql:5432 accepting connections. postgres, logger, checkpointer, background writer, walwriter, autovacuum and logical replication processes present; AWX task/web client connections visible. Inside container /var/lib/pgsql/data owned postgres:root mode 700 and /var/lib/pgsql/data/userdata owned postgres:postgres mode 700. PostgreSQL container mounts volume postgres-15 at /var/lib/pgsql/data, referencing PVC postgres-15-awx-postgres-15-0; PVC Bound to dedicated PV awx-postgresql-pv 30Gi RWO. Host paths and container mounts are consistent with persistent local volume mapping. PASS for storage path, permissions, readiness and database connection acceptance. Do not alter permissions. Logical AWX database tables/records and integrity have not yet been verified; next AWX-009C read-only schema and row-count checks without credentials or sensitive data output.

### AWX-009C — PASS: AWX PostgreSQL schema and persisted record verification

On ubuntu-awx-01, PostgreSQL Pod awx-postgres-15-0 Ready; local psql connected to database awx as user awx, PostgreSQL server version 15.19. Public schema contains 170 base tables. All six checked core tables exist: auth_user, django_migrations, main_inventory, main_job, main_organization, main_project. Aggregate record counts: users=1, organizations=1, inventories=1, projects=1, jobs=0, migrations=294. Database size 22 MB. All seven scripted checks completed with no SQL errors. No secrets or individual user records exposed. PASS for database availability and expected schema/records after recent VM startup; controlled before/after reboot comparison and workload readiness following deliberate reboot remain to be tested.

### AWX-009D — PARTIAL PASS: PostgreSQL fingerprint not captured; stdin forwarding correction required

Target ubuntu-awx-01 verified. PostgreSQL PVC postgres-15-awx-postgres-15-0 remained Bound to awx-postgresql-pv 30Gi RWO; /dev/sdb1 ext4 mounted rw at /var/lib/awx-postgresql. Fingerprint section printed no results because kubectl exec invocation omitted -i while passing psql SQL via heredoc; without stdin forwarding, psql received no statements and returned successfully. No database baseline captured, no controlled restart authorized. Correct with kubectl exec -i and repeat AWX-009D; verify expected fields are present before any restart. No secrets captured.

### AWX-009D.1 — PASS: Validated pre-restart PostgreSQL fingerprint

On ubuntu-awx-01, corrected kubectl exec -i successfully forwarded read-only SQL to PostgreSQL. Captured and individually validated all 10 fingerprint fields: database=awx; postgres_version=15.19; system_identifier=7711184318677762075; table_count=170; users=1; organizations=1; inventories=1; projects=1; jobs=0; migrations=294. All 10 field-presence checks PASS. PVC postgres-15-awx-postgres-15-0 Bound to awx-postgresql-pv 30Gi RWO. Dedicated /dev/sdb1 ext4 mounted rw at /var/lib/awx-postgresql. No secrets or individual account details recorded. Baseline established for controlled restart comparison; reboot not yet executed at this checkpoint.

### AWX-009E.2 — PASS: Controlled VM reboot and automatic AWX service recovery

User confirmed reboot of ubuntu-awx-01; post-reboot script observed boot time 2026-11-23 22:59:28 UTC and uptime ~1 minute. K3s active and enabled; Kubernetes node Ready v1.37.2+k3s1. Deployments awx-operator-controller-manager, awx-task and awx-web each 1/1 ready and available; PostgreSQL StatefulSet awx-postgres-15 1/1 ready. Pods operator 2/2, postgres 1/1, task 4/4, web 3/3 all Running, with restart counters incremented and recent restart times. Previous migration job remains Completed. /dev/sdb1 ext4 mounted rw at /var/lib/awx-postgresql; PVC postgres-15-awx-postgres-15-0 remains Bound to awx-postgresql-pv 30Gi RWO. AWX CR conditions Failure=False, Running=True, Successful=True. AWX API /api/v2/ping/ responded version 24.6.1, ha=False. PASS for automatic service recovery and storage binding after deliberate reboot. Final PostgreSQL system identifier and aggregate record fingerprint comparison against AWX-009D.1 remains pending; no database continuity claim beyond verified mount/PVC until that comparison.

### AWX-009F — PASS: Post-restart PostgreSQL fingerprint matches baseline; AWX persistence/recovery milestone COMPLETE

After the controlled ubuntu-awx-01 restart verified in AWX-009E.2, read-only SQL against PostgreSQL returned the exact AWX-009D.1 baseline: database=awx; postgres_version=15.19; system_identifier=7711184318677762075; table_count=170; users=1; organizations=1; inventories=1; projects=1; jobs=0; migrations=294. Script's strict string comparison reported PASS. Dedicated /dev/sdb1 ext4 remained mounted rw at /var/lib/awx-postgresql. Together with AWX-009E.2 (K3s active/enabled, node Ready, AWX Operator/Web/Task and PostgreSQL ready, AWX reconciliation successful, AWX API v24.6.1 responding), this completes the controlled VM restart and persistent database recovery milestone. No backups, restore, or disaster recovery tests performed. Note: record-count parity is not a row-level integrity check; system identifier establishes same PostgreSQL cluster.

### AWX-010A.1 — PARTIAL PASS: Backend healthy; Organizations browser error unresolved

On ubuntu-awx-01 all AWX deployments operator/task/web 1/1 available; PostgreSQL StatefulSet 1/1 and operator/postgres/task/web Pods running. GET /api/v2/ping/ without authentication returned HTTP 200. GET /api/v2/organizations/ without authentication returned HTTP 401, expected for protected API. Web logs explicitly identify AnonymousUser and curl/8.5.0 for this request; these are not evidence of a browser-side or backend fault. User's authenticated AWX Organizations UI displayed 'Something went wrong' and 'There was an error loading this content'; root cause remains undetermined. Next step: inspect UI error Details and browser request status without exposing cookies/tokens. No AWX configuration changes made.

### AWX-010A.2–010A.4 — PASS: AWX Organizations UI recovered after MobaXterm tunnel restart

Browser initially showed Organizations 'Something went wrong' with AxiosError: Network Error. Following the VM reboot, Edge later displayed 127.0.0.1:18080 ERR_CONNECTION_REFUSED, indicating no listener on the Windows local forwarded port. User restarted MobaXterm SSH tunnel; subsequent screenshot confirms AWX Organizations page loaded successfully at http://127.0.0.1:18080, logged in as admin. Existing organization 'Default' listed with 0 members and 0 teams. User-confirmed tunnel restart resolved current browser connection failure; a separate AWX backend defect was not established. No organization changes made. Next: inspect existing Default organization before deciding whether to rename or create an organization. No secrets recorded.

### AWX-010B — PASS: Inspected existing Default organization

User-provided AWX UI screenshot confirms organization 'Default' exists, created 2026-11-22 21:15:12 (UI-displayed time) by admin, last modified same displayed time by admin. Organization Details shows an associated Galaxy API Token credential label (truncated in UI; no credential value inspected), with Access, Teams, Execution Environments, Notifications tabs. Previous list showed 0 members and 0 teams. No changes made. Decision: preserve Default and its Galaxy credential unchanged; create separate organization 'Secure Headway' with description 'Secure Headway Infrastructure Automation' for dedicated automation resources. Creation not yet executed or verified.

### AWX-010C — PASS: Secure Headway organization created

User screenshot of AWX Organization Details confirms organization name 'Secure Headway', description 'Secure Headway Infrastructure Automation', created and last modified 2026-11-23 18:20:41 (AWX UI local time) by admin. Galaxy Credentials displays a truncated 'Galaxy API Token: An...' entry; no secret value inspected or recorded. Organization's Execution Environments tab is available, but no specific EE selection is evidenced in the screenshot. Existing Default organization was intentionally preserved. Next step: inspect current AWX inventories before creating dedicated Secure Headway inventory, avoiding duplicates.

### AWX-010D — PASS: Existing inventories inspected

User screenshot of AWX Resources > Inventories shows exactly one inventory: 'Demo Inventory', Type=Inventory, Organization=Default, Sync Status=Disabled. No inventory belonging to the Secure Headway organization is shown. Decision: preserve Demo Inventory unchanged; create a separate dedicated inventory for Secure Headway. No changes made during inspection.

### AWX-010E — PASS: Secure Headway Infrastructure inventory created

AWX inventory Details screenshot verifies Name='Secure Headway Infrastructure', Organization='Secure Headway', Type='Inventory', Description='Managed infrastructure for Secure Headway automated provisioning and verification', Total hosts=0, Variables YAML empty ('---'), created and last modified 2026-11-23 18:24:31 (AWX UI local time) by admin. Dedicated inventory created without altering Default organization's Demo Inventory. Next step: inspect Groups tab and establish non-destructive group hierarchy, keeping AWX controller and existing disposable test Kubernetes nodes out of automated targeting until explicitly authorized.

### AWX-010F — PASS: Inventory groups initial state verified

User confirmed the 'Groups' tab for 'Secure Headway Infrastructure' inventory contains no groups. This is a user-reported observation (no screenshot attached for this step). No groups or hosts have been added yet. Next AWX-010G: create first empty group ubuntu_servers; do not add or target any hosts, including AWX controller or existing disposable Kubernetes test nodes.

### AWX-010G — PASS (user-confirmed): First inventory group created

User confirmed that group 'ubuntu_servers' appears in the 'Secure Headway Infrastructure' inventory after the AWX-010G creation step. Intended group description: 'Ubuntu servers explicitly authorized for Secure Headway infrastructure automation'; exact saved description and group variables not independently inspected. No hosts or child groups were requested to be added. Next step: inspect group details to confirm description, variables, and host count before expanding inventory hierarchy.

### AWX-010H — PASS (user-confirmed): ubuntu_servers group empty and non-targeting

User confirmed in AWX UI that group 'ubuntu_servers' exists in 'Secure Headway Infrastructure', has zero hosts, zero related/child groups, and empty Variables ('---'). Exact saved description has not been independently verified. No hosts were added, and no automation targets have been authorized. Next step: inspect existing AWX Projects before configuring GitHub SCM integration, preserving demo resources and avoiding duplicates.

### AWX-010I — PASS: Existing AWX projects inspected

User screenshot shows one project, Demo Project, status Successful, type Git, revision 347e44f. Organization not displayed in list. Preserve existing project unchanged. Next AWX-010J: create dedicated Secure Headway project using public HTTPS Git repository https://github.com/jshealysh/secureheadway-infrastructure.git, branch main, without SCM credentials. Verify synchronization separately. No hosts or jobs targeted.

### AWX-010J — PASS: Secure Headway GitHub project created and synchronized

AWX project Details screenshot confirms Secure Headway Infrastructure Automation, organization Secure Headway, Git URL https://github.com/jshealysh/secureheadway-infrastructure.git, branch main, successful last job, revision d8e6278 matching AWX-010I documentation commit, cache timeout 0 seconds, project base path /var/lib/awx/projects, playbook directory _8__secure_headway_infrastructure_automation. Enabled options discard local changes before syncing and update revision on job launch. Created 2026-11-23 18:33:57 UI local time by admin. Public repository synchronization verified; no provisioning jobs or infrastructure hosts targeted. Next inspect available execution environments before selecting one for a safe controller-only verification job.

### AWX-010K — PASS: Existing execution environments inspected

User screenshot confirms three globally available execution environments: AWX EE (24.6.1), quay.io/ansible/awx-ee:24.6.1; AWX EE (latest), quay.io/ansible/awx-ee:latest; Control Plane Execution Environment, quay.io/ansible/awx-ee:24.6.1. Select AWX EE (24.6.1) for initial verification jobs; preserve existing EE definitions and control plane configuration. Version tag is not an immutable digest. Future dedicated Secure Headway EE will use version-controlled dependencies and pinned image digest. No job execution verified in this step. Next assign organization default EE and verify saved configuration.

### AWX-010L — PASS: Organization default execution environment configured

User screenshot confirms Secure Headway organization default execution environment AWX EE (24.6.1), description unchanged, Galaxy credential label still displayed, last modified 2026-11-23 18:38:00 UI local time by admin. Initial EE configuration verified; execution of a Secure Headway playbook remains pending. Next prepare an isolated localhost-only smoke test in the execution environment, without SSH credentials or managed infrastructure targets.

### AWX-010M — PASS: Smoke test playbook committed and reviewed

Retrieved ansible/playbooks/awx-smoke-test.yml from GitHub, blob SHA d2cb19fc17ebb6d959fcf9f3a501c74b4356ac11. Static review confirms localhost-only, connection local, gather_facts false, BEGIN/END markers, Ansible version reporting, python3 --version with changed_when false, and no infrastructure configuration changes or SSH credential requirement. No edits needed. Runtime validation pending. Next manually synchronize AWX project and verify successful revision before creating job template.

### AWX-010N — PASS: Project synchronized with smoke test playbook revision

User screenshot confirms Secure Headway Infrastructure Automation project Last Job Status Successful, Git branch main, source control revision 41a1bd5 matching AWX-010M documentation commit, cache timeout 0 seconds, discard local changes and update revision on job launch enabled. Next create localhost-only smoke test job template using empty Secure Headway Infrastructure inventory, AWX EE (24.6.1), no credentials, and limit localhost. No playbook execution yet.

### AWX-010O — PASS: First smoke test job template created

Screenshot verifies Secure Headway - AWX Smoke Test, organization Secure Headway, inventory Secure Headway Infrastructure, project Secure Headway Infrastructure Automation, EE AWX EE (24.6.1), playbook ansible/playbooks/awx-smoke-test.yml, job type run, limit localhost, forks 0 (default), verbosity 0, timeout 120, job slicing 1, show changes off, empty variables, no credentials displayed. Created 2026-11-23 18:49:59 UI local time by admin. Runtime verification pending. Next launch isolated smoke test and inspect task output and recap; require actual localhost execution, zero failures and zero changes.

### AWX-010P — PARTIAL PASS: First smoke test job launched; output verification pending

User screenshot shows job ID 3, Secure Headway - AWX Smoke Test, status Successful, elapsed 00:00:02, UI Tasks counter 4, and 'No output found for this job.' Actual task results, Ansible/Python versions, PASS marker and recap are not visible. Do not accept runtime milestone until actual stdout confirms five successful localhost tasks and zero changes/failures/unreachable. Next retrieve job stdout through authenticated AWX API or download control; no relaunch or configuration changes yet.

### AWX-010P.1 — PASS: First end-to-end Secure Headway Ansible job verified

2026-11-23: User retrieved downloaded stdout for job ID 3 (previous UI status Successful). Actual stdout confirms all five tasks executed on localhost, Ansible 2.15.12, Python 3.9.19, BEGIN and END PASS markers, recap ok=5 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0. Empty inventory warning expected for implicit localhost; no remote targets or configuration changes. UI previously showed no output and Tasks counter 4; downloaded stdout confirms execution and output retention, but UI display discrepancy root cause remains unverified. Initial AWX controller configuration and GitHub-to-Ansible smoke test milestone accepted. Next inspect job Details for actual SCM revision and execution environment evidence before closing the cumulative checkpoint.

### AWX-010Q — PASS: Final job execution metadata and milestone acceptance

Job ID 3 Details screenshot confirms Successful, launched by admin, started 2026-11-23 18:50:55 and finished 18:50:57 (UI local time), Playbook Run, revision d0aee1a0c59c56459a324e903874e2025fec0ffe matching AWX-010O commit, EE AWX EE (24.6.1), controller node awx-task-84486d8dcb-vk9bl, container group default, inventory Secure Headway Infrastructure, project Secure Headway Infrastructure Automation, playbook ansible/playbooks/awx-smoke-test.yml, limit localhost, timeout 120 seconds, empty variables and artifacts. Combined with AWX-010P.1 downloaded stdout, all five tasks passed with zero changes, failures or unreachable hosts. Initial AWX installation, persistence, configuration, GitHub integration and isolated execution milestone accepted. Inline output display discrepancy remains open; downloaded stdout verified. No remote infrastructure targets authorized or modified. Next prepare cumulative AWX checkpoint before managed-host automation.

### AWX-011A–AWX-011B.7 — PARTIAL PASS: Hyper-V uplink migration and AWX recovery

2026-11-30: SSH and tunnel failed after physical cable moved from Intel to Marvell. AWX VM running; external switch bound to disconnected Intel NIC. Baseline captured; user approved in-place rebind to Marvell. B.6 verified original switch identity, active uplink and host static IP 172.16.0.11/24 on management vEthernet; default route missing, DNS and VM assignment checks skipped after exception. B.7 gateway/DNS correction prepared but execution unverified. Next obtain B.7 output, verify assignments, workstation tunnel and AWX health. Detailed annotated learning runbook: [Hyper-V external switch migration and AWX recovery](operations/2026-11-30-hyper-v-external-switch-migration-and-awx-recovery.md). Reporting framework remains pending recovery.


### 2026-11-30 — Functional connectivity update

User confirms SSH tunnel and AWX web access are working. Workstation SSH through tunnel, MobaXterm tunnel operation and AWX UI accessibility: PASS (user-confirmed). Direct SSH test from host, explicit AWX API response, host default route/DNS, VM assignment comparison, backend health and persistence remain unverified. No B.7 execution output supplied. Next inspect host network configuration read-only before deciding whether repair is needed. Overall recovery remains partial PASS.


### AWX-011B.7A — PASS: Read-only host network verification

2026-11-30. Actual output: management vEthernet Public Virtual Switch, IPv4 172.16.0.11, default route 172.16.0.1 metric 0, DNS 8.8.8.8; gateway ICMP replies 3 and 5 ms; AWX 172.16.0.17 TCP 22 True; github.com A answer 140.82.112.3 TTL 60; GitHub TCP 443 True. Both TCP tests used source 172.16.0.11 and management interface index 55. PingSucceeded False for AWX and GitHub does not invalidate successful TCP tests. TCP 443 does not establish full TLS/HTTP success. PowerShell formatting emitted some results after END marker; future scripts should explicitly format output before END. B.7 execution itself remains unverified; no further gateway/DNS repair required. Route persistence, VM attachment comparison, explicit AWX API and backend health remain pending. Next AWX-011B.8 read-only VM assignment comparison. Overall recovery partial PASS.


### AWX-011B.8 — PASS: VM network assignment verification

2026-11-30. Read-only PowerShell Get-VM | Get-VMNetworkAdapter, normalized VMName|Name|SwitchName and Compare-Object against B.5 baseline. Actual adapter count 15 (expected 15), Public Virtual Switch count 7 (expected 7), APP 4, DB 2, MGMT 2; configuration differences 0. All 15 assignments match the baseline table in the recovery runbook. AWX adapter Status {Ok}; other status fields blank. BEGIN/END markers and explicit PASS supplied. No changes made. Configuration preservation verified, not functional connectivity of powered-off VMs. Host SSH TCP already verified in B.7A and workstation tunnel/UI user-confirmed, so do not repeat those checks unnecessarily. Next explicit AWX API ping through workstation tunnel (B.11), followed by backend health and persistence verification. Overall recovery remains partial PASS.


### AWX-011B.11 — Functional PASS; listener isolation finding

2026-11-30. Workstation tunnel port 18080 listening on IPv4 0.0.0.0 and IPv6 ::, local TCP True, GET /api/v2/ping/ HTTP 200, version 24.6.1 matches baseline, ha false, control instance heartbeat reported, controlplane capacity 119, default capacity 0 with no registered instances. UUIDs omitted. Functional tunnel/API verification PASS; wildcard binding differs from intended loopback-only listener and may expose AWX HTTP to other LAN devices subject to firewall rules. Actual remote exposure not tested. Original script checked port presence but not bind address. Next B.11A inspect listener process and MobaXterm local bind configuration before changing anything. Backend health and persistence pending. Overall recovery partial PASS.


### AWX-011B.11A — DEFERRED: Tunnel listener isolation

User elected not to pursue additional tunnel changes at this time because the environment is private, development/testing only, and single-user. Functional B.11 PASS retained. Wildcard listener remains a documented potential exposure, not verified remote access; loopback-only binding improvement deferred and not marked PASS. No listener or firewall changes. Next B.12 backend health verification, then persistence and final acceptance.

### AWX-011B.12 — PASS: Actual backend verification evidence

All 19 scripted checks passed, zero failures. Host ubuntu-awx-01, uptime 42 min, load 0.23/0.11/0.07; eth0 UP 172.16.0.17/24, default via 172.16.0.1 proto static; flannel.1 10.42.0.0/32, cni0 10.42.0.1/24. K3s active/enabled; node Ready.

| Workload | Ready | Status | Historical restarts |
|---|---|---|---|
| Operator deployment/pod | 1/1 deployment, 2/2 containers | Running | 6 |
| AWX web | 1/1 deployment, 3/3 containers | Running | 9 |
| AWX task | 1/1 deployment, 4/4 containers | Running | 12 |
| PostgreSQL 15 | 1/1 StatefulSet, 1/1 container | Running | 3 |
| Migration 24.6.1 | 0/1 | Completed | 0 |

All rollout checks passed. Operator and proxy pinned digests unchanged from installation baseline; AWX and EE 24.6.1, redis:7, PostgreSQL image quay.io/sclorg/postgresql-15-c9s:latest. Historical restart causes not established.

Actual selected output:
```text
/var/lib/awx-postgresql /dev/sdb1 ext4 rw,relatime
/dev/sdb1 40G 78M 37G 1% /var/lib/awx-postgresql
K3s RequiresMountsFor: /var/lib/awx-postgresql
awx-postgresql-pv 30Gi RWO Retain Bound awx/postgres-15-awx-postgres-15-0 awx-postgresql
persistentvolume/awx-postgresql-pv condition met
persistentvolumeclaim/postgres-15-awx-postgres-15-0 condition met
health_check
------------
1
(1 row)
AWX Successful=True: condition met
AWX Failure=False: condition met
AWX service IP: 10.43.152.163
AWX version: 24.6.1
Failed checks: 0
BACKEND HEALTH VERIFICATION: PASS
=== END AWX-011B.12: Backend Health Verification ===
```
Evidence is selected/normalized, not verbatim full stdout. SQL local authentication succeeded; no credentials published. Disk utilization displayed, not threshold-gated. Inventory command success alone does not prove health, but rollout, SQL, condition and API checks separately passed. No changes required. Backend health PASS does not establish host route persistence after reboot or fresh AWX job execution. Next B.13 inspect Windows persistent network configuration read-only; actual reboot validation requires explicit approval. Overall recovery partial PASS; tunnel isolation deferred.


### AWX-011B.13A — PASS: Persistent network configuration inspection

Actual output (normalized from supplied stdout):

```text
=== BEGIN AWX-011B.13A: Persistent Network Configuration Verification ===
Target: Hyper-V Host (172.16.0.11)
--- ActiveStore ---
IPAddress  PrefixLength PrefixOrigin
172.16.0.11 24 Manual
DestinationPrefix NextHop RouteMetric
0.0.0.0/0 172.16.0.1 0
Expected static IP present: True
Expected default route present: True
--- PersistentStore ---
IPAddress  PrefixLength PrefixOrigin
172.16.0.11 24 Manual
DestinationPrefix NextHop RouteMetric
0.0.0.0/0 172.16.0.1 0
Expected static IP present: True
Expected default route present: True
--- DHCP and DNS Configuration ---
InterfaceAlias: vEthernet (Public Virtual Switch)
Dhcp: Disabled
ServerAddresses: {8.8.8.8}
Failed checks: 0
PERSISTENT NETWORK CONFIGURATION INSPECTION: PASS
=== END AWX-011B.13A: Persistent Network Configuration Verification ===
```

Six scripted checks passed: IP and route in each store, current DHCP and DNS. Saved static IP and default route verified; current DNS verified, DNS persistence and actual post-reboot behavior not verified. No configuration changes. Recommend avoiding a dedicated host reboot and validating at next normal restart, subject to user approval. B.13B post-restart verification pending, not PASS or formally deferred yet. Functional recovery verified through B.12; final B.14 acceptance pending user decision on reboot. B.11A listener isolation remains user-deferred. Complete B.13A script is in runbook section 13, commit ee2d94efca3a5b9d49605d83536f6ba42c67b7da.


## Current recovery acceptance summary — after AWX-011B.13A

| Step | Result |
|---|---|
| B.7A host network and external TCP | PASS |
| B.8 all 15 VM network assignments | PASS |
| B.11 tunnel and AWX API | Functional PASS |
| B.11A loopback isolation | User-deferred |
| B.12 backend health | PASS, 19 checks, zero failures |
| B.13A persistent IP and route inspection | PASS, six checks, zero failures |
| B.13B actual post-restart verification | Pending; recommended at next normal host restart |
| B.14 final acceptance | Pending |

Functional recovery is verified. Static IP 172.16.0.11/24 and default route via 172.16.0.1 metric 0 match in ActiveStore and PersistentStore. Current DHCP disabled and DNS 8.8.8.8 verified. Actual restart behavior and DNS persistence remain unverified. No dedicated restart or further configuration changes authorized. Recommendation: validate at next normal restart; explicit approval of deferral remains outstanding. Complete scripts and evidence are retained in the recovery runbook sections 10, 12 and 13. This summary supersedes earlier status tables without changing historical evidence. Next decision: accept functional recovery with post-restart check deferred, then complete cumulative AWX installation documentation and automation framework design.


## AWX-011B.14 — Final recovery acceptance (2026-11-30)

**Status: Functional recovery accepted — PASS with deferred restart verification.**

User explicitly approved deferring AWX-011B.13B until the next normal Hyper-V host restart. No dedicated restart or additional configuration changes requested.

| Acceptance item | Result |
|---|---|
| Existing external switch migration to Marvell adapter | Verified |
| Host network connectivity | PASS (B.7A) |
| All 15 VM adapter assignments preserved | PASS (B.8) |
| Workstation tunnel and AWX API | Functional PASS (B.11) |
| Tunnel listener isolation | User-deferred (B.11A) |
| AWX backend health | PASS (B.12; 19 checks, zero failures) |
| Saved static IP and default route | PASS (B.13A; six checks, zero failures including current DHCP/DNS) |
| Actual host restart recovery and DNS persistence | Deferred by user (B.13B), not verified |
| Functional recovery acceptance | PASS with deferred verification (B.14) |

At next normal host restart, repeat read-only host network checks B.7A and B.13A, confirm VM switch assignments B.8, verify workstation tunnel/API B.11 and AWX backend B.12 after AWX VM startup. Record actual results under B.13B; do not infer PASS from saved settings alone. Fresh AWX job execution after this incident has not been tested. Exact B.7 repair execution remains unconfirmed. No new infrastructure changes performed during acceptance.

**Continuation:** Close active network recovery workstream with deferred follow-up retained. Proposed next checkpoint AWX-012: cumulative AWX installation/configuration documentation, followed by review of the implementation approach and automated documentation, verification and reporting framework. Preserve historical records; this acceptance supersedes earlier pending status summaries.


### AWX-011B.13B.1 — Post-restart result (2026-12-02)

Script FAIL; assessment PARTIAL PASS. Boot time 2026-12-02 10:30:27 local. Actual normalized evidence: ActiveStore and PersistentStore both 172.16.0.11/24 Manual, default route 0.0.0.0/0 via 172.16.0.1 metric 256 (previously 0). DHCP Disabled; DNS 8.8.8.8; gateway True; AWX SSH True; GitHub DNS A records 1; GitHub TCP 443 True. Failed checks: 2; POST-RESTART HOST NETWORK: FAIL. Eight of ten logical checks passed. Both failures reflect metric mismatch, not missing gateway. Cause of metric change unknown; zero metric requirement not established. No changes recommended pending read-only investigation. User confirms AWX UI accessible. Next B.13B.1A; other restart checks pending.


### AWX-011B.13B.1A — Diagnostic collection complete (2026-12-02)

Observed one active IPv4 default route in current compartment: vEthernet (Public Virtual Switch), next hop 172.16.0.1, route metric 256, interface metric 25, effective 281, AutomaticMetric Enabled, Protocol NetMgmt. Find-NetRoute 8.8.8.8 returned source 172.16.0.11/24 Manual, interface index 16, Preferred, SkipAsSource False; selected route 0.0.0.0/0 via 172.16.0.1, Alive, ActiveStore. ROUTE METRIC DIAGNOSTICS: COLLECTED. Selected output normalized; instance identifier omitted. No competing default route observed. Metric change cause remains unknown; automatic interface metric does not establish cause of route metric change. No evidence of functional fault. Proposed revised criterion: record metric, require expected gateway in both stores, sole active default route and correct selected source/route. Preserve original B.13B.1 FAIL. Revised acceptance pending execution; no infrastructure changes. B.13B.1B supplements the eight passed checks from B.13B.1 rather than repeating them.


### AWX-011B.13B.1B — Revised route acceptance PASS (2026-12-02)

Actual normalized output:

```text
=== BEGIN AWX-011B.13B.1B: Revised Route Acceptance ===
Target: Hyper-V Host (172.16.0.11)
ActiveStore expected gateway: True
vEthernet (Public Virtual Switch) 172.16.0.1 256
PersistentStore expected gateway: True
vEthernet (Public Virtual Switch) 172.16.0.1 256
Expected sole default route: True
Expected outbound source and route: True
Failed checks: 0
REVISED ROUTE ACCEPTANCE: PASS
=== END AWX-011B.13B.1B: Revised Route Acceptance ===
```

Four revised checks passed; combined with eight previously passed checks, host network accepted under revised criteria. Original B.13B.1 FAIL preserved. Metric 256 informational, cause of change unknown; no infrastructure change. Next B.13B.2 switch and adapter verification. B.13B.3 and B.13B.4 pending.


### AWX-011B.13B.2 — Post-restart virtual switch verification PASS (2026-12-02)

Actual observed switch: Public Virtual Switch, ID 7aeb3954-0acb-47d7-a564-c5a6b831f53b, External, Marvell AQtion 10Gbit Network Adapter, AllowManagementOS True. Expected switch identity and binding: True. All 15 adapter assignments match the script baseline (Public 7, APP 4, DB 2, MGMT 2); AWX adapter status {Ok}, other status fields blank. Expected adapters 15; actual adapters 15; assignment differences 0; failed checks 0; POST-RESTART VIRTUAL SWITCH: PASS. Evidence summarized from user stdout; both logical checks passed. No changes. Does not establish guest connectivity for all VMs. Next B.13B.3 workstation tunnel/API, then B.13B.4 backend health.


### AWX-011B.13B.3 — Post-restart workstation tunnel PASS (2026-12-02)

Actual normalized output: listeners :: and 0.0.0.0 on TCP 18080, same process; local tunnel TCP reachable True; AWX API HTTP status 200; AWX version 24.6.1; failed checks 0; POST-RESTART WORKSTATION TUNNEL: PASS. Four logical checks passed. Listener isolation remains user-deferred; remote accessibility not tested. No configuration changes. Three of four restart stages passed. Next B.13B.4 backend health.


### AWX-011B.13B.4 — Post-restart AWX backend verification PASS (2026-12-02)

User-supplied evidence, normalized (sudo prompt omitted):

```text
=== BEGIN AWX-011B.13B.4: Post-Restart AWX Backend Verification ===
Target: ubuntu-awx-01 (172.16.0.17)
Guest boot time: 2026-12-02 15:34:57 (guest timezone not established)
eth0: 172.16.0.17/24
PASS: Expected LAN IP
PASS: K3s active
PASS: K3s enabled
node/ubuntu-awx-01 condition met
PASS: Node Ready
NAME READY STATUS RESTARTS AGE IP
awx-migration-24.6.1-2nzfn 0/1 Completed 0 9d <none>
awx-operator-controller-manager-5bc888784-tgrkz 2/2 Running 10 (17h ago) 9d 10.42.0.47
awx-postgres-15-0 1/1 Running 5 (17h ago) 9d 10.42.0.46
awx-task-84486d8dcb-vk9bl 4/4 Running 20 (3h12m ago) 9d 10.42.0.50
awx-web-7cf548985-cxt77 3/3 Running 15 (3h12m ago) 9d 10.42.0.48
PASS: Pod inventory
PASS: Operator ready
PASS: Web ready
PASS: Task ready
PASS: PostgreSQL ready
PASS: Dedicated disk mounted
/dev/sdb1 40G 79M 37G 1% /var/lib/awx-postgresql
PASS: Disk capacity display
/var/lib/awx-postgresql
PASS: K3s mount dependency
PASS: PV Bound
PASS: PVC Bound
PostgreSQL health_check: 1 (1 row)
PASS: PostgreSQL query
PASS: AWX Successful=True
PASS: AWX Failure=False
AWX service IP: 10.43.152.163
AWX version: 24.6.1
PASS: Internal AWX API
Failed checks: 0
POST-RESTART AWX BACKEND: PASS
=== END AWX-011B.13B.4: Post-Restart AWX Backend Verification ===
```

All 18 scripted checks passed; ten long-running containers ready, migration Completed. Restart counts increased since November 30 (operator 6 to 10, postgres 3 to 5, task 12 to 20, web 9 to 15); causes not established. Guest boot time recorded without assuming timezone alignment with host. Disk capacity display is not a threshold gate. SQL and API health do not prove historical database fingerprint persistence or fresh Ansible execution. No infrastructure changes.

## AWX-011B.13B — Final post-restart acceptance (2026-12-02)

| Stage | Result |
|---|---|
| B.13B.1 host network | PASS under revised criteria; original metric mismatch FAIL retained, diagnostics B.13B.1A and revised test B.13B.1B PASS |
| B.13B.2 switch and VM assignments | PASS; original switch ID, Marvell binding, 15/15 assignments |
| B.13B.3 workstation tunnel/API | Functional PASS; four checks |
| B.13B.4 backend | PASS; 18 checks |

**Post-restart recovery verification: PASS under revised criteria.** Deferred B.13B item from B.14 is completed. Original B.14 historical acceptance remains intact. No additional configuration changes. Route metric 256 is informational; exact cause unknown. Current DNS after restart verified. B.11A listener isolation remains user-deferred; wildcard binds observed, remote access not tested. Fresh job execution after incident and historical database fingerprint comparison not performed; exact B.7 repair execution unconfirmed. Other VM functional connectivity not established by adapter inventory. Next: AWX-012A inventory existing AWX documentation and verification evidence; reconcile stale introductory current-state sections during AWX-012. No new destructive actions authorized.

## Architecture reconciliation — 2026-12-03

User accepted Appendix E documentation-only, including both findings; subsequently requested independent manual AWX deployment and clarified four target VM names. Approved architecture reconciliation: ARCH-AWX-001, manual AWX deployment/recovery without Ansible; managed ubuntu-k8s-control-01 (.50), ubuntu-k8s-worker-01 (.51), ubuntu-k8s-worker-02 (.52), ubuntu-pki-01 (.16). PKI persistent, only target Kubernetes nodes routinely disposable with explicit authorization; reference cluster and TimescaleDB protected. See [overall architecture](architecture/SecureHeadway-Infrastructure-Architecture.md), [AWX architecture](architecture/AWX-Architecture.md), [target architecture](architecture/Ansible-Target-Infrastructure-Architecture.md). Recorded VIPs .200/.201 pending reconciliation. Appendix F planning scope corrected; next C.3.6.1 after plan acceptance. No infrastructure changes. 28 open validation requirements retained, 25 cumulative lessons including ARCH-L01. This entry supersedes earlier execution-state summaries; full historical index reconciliation remains pending C.3.11.

## DOC-FRAMEWORK-001 milestone established — 2026-12-03

User authorized creation of [Documentation Framework Design and Validation](framework/Documentation-Framework-Design.md), charter commit 47e72358450723c1c568201d414782124875a1c6. Status PLANNED / OPEN; DOC-001–014 pending. Complete AWX manual deployment/readiness and obtain explicit transition approval before starting the separate Documentation Framework Design chat. Framework design, non-destructive proof of concept, positive/negative tests and explicit acceptance are mandatory prerequisites to AWX-TRANSITION-001 and the separate Ansible Automation Implementation chat. No verified infrastructure without verified documentation. Detailed schemas, templates, tools, repository extensions and tests require review; no implementation or infrastructure changes authorized. Existing numbered target roadmap retained, with framework acceptance as a prerequisite. Current work remains architecture user review and corrected Appendix F plan acceptance; next AWX-012C.3.6.1 only after authorization. No existing validation requirements closed.

## ARCH-ENV-001 approved — 2026-12-03

User authorized development-first flexibility policy. [Overall architecture](architecture/SecureHeadway-Infrastructure-Architecture.md#arch-env-001--development-environment-and-configuration-flexibility-2026-12-03) governs: local development/test only, no mandatory production hardening absent approved test objective, simple configurable controls and diagnostic access. AWX and target architecture, Implementation Approach, DOC-FRAMEWORK-001, AWX runbook and validation register updated to carry policy. Review 28 OPEN requirements individually for applicability before affected execution; no closure or waiver. Preserve safety, credentials, persistent infrastructure, verification and documentation gates. No live changes. Current architecture review and corrected Appendix F acceptance remain pending; next C.3.6.1 after authorization. DOC-FRAMEWORK-001 remains PLANNED, 0/14 completed; transition gates unchanged.

## Appendix F planning acceptance — 2026-12-03

User accepted corrected Appendix F plan (“Appendix F is acceptable”). Runbook F.1.3 records acceptance. Next AWX-012C.3.6.1 historical evidence and configuration reconciliation, documentation only. Architecture review acceptance not inferred; no live execution authorized. ARCH-ENV-001 applies; 28 open requirements retained pending individual applicability review. DOC-FRAMEWORK-001 remains planned; transition gates unchanged.

## AWX-TRANSITION-001 handover draft created — 2026-12-03

[AWX-to-Ansible Implementation Handover](transition/AWX-to-Ansible-Implementation-Handover.md) created at user request, commit d32a557b7c3a0d5d616418597abd0221209e8f01. Status DRAFT / NOT ACCEPTED / TRANSITION BLOCKED. Eleven proposed acceptance gates T01–T11 pending final review. Complete AWX manual readiness, then explicitly authorize the separate Documentation Framework Design chat; complete and accept DOC-FRAMEWORK-001 before final handover and explicit authorization of the separate Ansible Automation Implementation chat. ARCH-ENV-001 development-first policy and ARCH-AWX-001 manual AWX boundary retained. Final baseline, evidence, outstanding requirement dispositions and first implementation step pending. Appendix F plan accepted; next AWX-012C.3.6.1 documentation-only after authorization. Architecture review acceptance not inferred. No live changes, new chats or requirement closures.

## Handover document approval — 2026-12-03

User stated “I approve the documents” following handover creation and governing-document updates. Approval recorded for the handover draft and associated planning updates; not final AWX-TRANSITION-001 acceptance. DOC-FRAMEWORK-001 remains planned, all eleven transition gates pending final verification, 28 open validation requirements retained. Separate architecture acceptance not inferred. Next AWX-012C.3.6.1 documentation-only upon authorization. No live changes.

## AWX-012C.3.6.1 — Historical K3s reconciliation — 2026-12-03

User authorized documentation-only reconciliation applying ARCH-ENV-001. Runbook F.2–F.2.3 published at commit ec2f3438ac8092a59efe02457e08e83b257f721a, exact retrieval PASS. Historical K3s configuration consistent across reviewed records; six findings F-F01–06 recorded (version discovery, readiness, escaped mount dependency assertion, installer provenance, startup sequencing, current effective state). Historical partial failures preserved. Development applicability classifications proposed, not approved individual reclassifications. No live commands, infrastructure changes or clean rebuild tests. 28 existing OPEN requirements retained; E-F01/E-F02 and D-R11 carried forward; cumulative F register update planned C.3.6.9. Documentation review complete with findings, user acceptance pending. Next C.3.6.2 present sanitized read-only inventory for separate approval; no execution until authorized. Architecture acceptance not inferred; DOC-FRAMEWORK-001 and AWX-TRANSITION-001 unchanged.

## AWX-012C.3.6.2 preparation — 2026-12-03

User accepted C.3.6.1, six findings, Appendix F applicability classifications and outstanding requirements; authorized preparation only. Runbook F.2.4 and F.3 published commit dfd0765c6cdf7929f1da3ba2957d5e8a4ff839dc, exact retrieval PASS. Proposed read-only collector targets ubuntu-awx-01 .17 with local API/node guards and sanitized output. Collection success is not operational acceptance. Script not syntax/runtime tested; option, CNI and firewall indicators are limited. Await explicit execution approval; no VM commands or changes performed. 28 open requirements retained; C.3.6.3 follows actual inventory acceptance.

## AWX-012C.3.6.2 execution authorization — 2026-12-03

User accepted read-only inventory procedure and limitations, requested full script with syntax check. Runbook F.3.1 records approval and in-memory wrapper. Await actual user-executed output and exit code; no live execution by assistant, no infrastructure changes, no requirement closures. C.3.6.3 blocked pending inventory review and acceptance.

## AWX-012C.3.6.2 actual inventory — 2026-12-03

User-executed 22:30:59 UTC on ubuntu-awx-01 .17: Bash syntax PASS, local API/node guards PASS, 18/18 collection groups PASS, zero failures, exit 0. Normalized evidence and review in runbook F.3.2 commit 6890e7f60090eed0b1e44a629e8aa1d9e835a096, exact retrieval PASS. Historical K3s version, network, mount UUID, dependency indicators, storage classes match; kubeconfig root:root 600, API ok, node Ready, three system workloads Ready. F-F07 UFW service active/enabled versus historical inactive observation; effective rules unknown, informational under ARCH-ENV-001, no change authorized. Binary hash observed not provenance verified; environment file present, CNI indicators not definitive. No clean rebuild, fresh reboot or AWX app/PV/PVC checks in this step. Inventory PASS with observation, user acceptance pending. 28 open requirements retained; next C.3.6.3 prepare independent verification only after acceptance.

## AWX-012C.3.6.3 preparation — 2026-12-03

User accepted C.3.6.2 actual results, documentation, F-F07 informational under ARCH-ENV-001 and outstanding requirements. Authorized preparation only. Runbook F.3.3/F.4 published commit d2c5a9ce6171dd72979974da1a51bb35ae39fd3d, exact retrieval PASS. Proposed independent read-only verifier has 17 required checks, local identity guards, current baseline version/hash, mount/dependency, kubeconfig, API/node/deployment and storage class assertions. UFW status informational, rules withheld. Effective configuration precedence/CNI, trusted provenance, functional DNS/metrics, restart and negative tests remain unverified. Bash syntax/runtime not tested. Await explicit execution approval; no live commands or changes. 28 OPEN requirements retained.

## AWX-012C.3.6.3 execution authorization — 2026-12-03

User accepted 17 required assertions and limitations, requested complete script with Bash syntax validation. Runbook F.4.1 records approval and in-memory wrapper. Await user-executed output; no guest execution by assistant, no changes or requirement closures. C.3.6.4 blocked pending actual results review and acceptance.

## AWX-012C.3.6.3 actual verification — 2026-12-03

User-executed 22:36:26 UTC on ubuntu-awx-01 .17. Bash syntax PASS, 16/17 required PASS, V08 running server flag indicators FAIL, exit 1, wrapper FAIL. Runbook F.4.2 actual evidence commit 0b87b03d139c322c4955ed446ede1aeaeedd3e13 exact retrieval PASS. F-F08 OPEN: root cause unknown; possible process title/argument parser or actual configuration difference. No waiver or remediation. F-F07 actual UFW status inactive, consistent with historical firewall; service active/enabled does not imply enforcement. No changes reported. 28 existing OPEN requirements retained, eight Appendix F findings. C.3.6.4 BLOCKED. Proposed C.3.6.3.1 read-only diagnostic preparation requires user approval; preserve failed result and review evidence before corrected assertion/full rerun.

## AWX-012C.3.6.3.1 preparation — 2026-12-03

User accepted C.3.6.3 failure review, documentation, F-F07 explanation and F-F08 finding. Runbook F.4.3/F.4.4 published commit 801ecc5111ef513c8e042659918338ffa1cf14a1, exact retrieval PASS. Proposed read-only D01–D08 diagnostics inspect target, running executable, argv shape, individual flags, original assertion outcomes, systemd indicators, allowlisted override indicators and local Kubernetes corroboration. No raw argv/env/config publication. Diagnostic completion not V08 acceptance; title heuristic, serialized unit parsing and override coverage limited. Syntax/runtime tests pending. Await explicit execution approval. F-F08 OPEN/BLOCKING, C.3.6.4 blocked, 28 existing requirements open; no live commands or changes.

## AWX-012C.3.6.3.1 execution authorization — 2026-12-03

User accepted eight diagnostic groups and limitations, requested complete script with Bash syntax validation. Runbook F.4.5 records approval and in-memory wrapper. Await actual user-executed output; no guest execution by assistant, no changes or requirement closures. F-F08 and C.3.6.4 remain blocked pending diagnosis, corrected verification and acceptance.

## AWX-012C.3.6.3.1 actual diagnostics — 2026-12-03

User execution 22:41:04 UTC, ubuntu-awx-01 .17: Bash syntax and target PASS, MainPID 945, running executable same inode False and accepted fingerprint match False; D03 guard stopped, D04–D08 not executed, exit 1. Runbook F.4.6 commit f463810474befc7e0a790842e5726748ca06ad6f exact retrieval PASS. F-F09 OPEN: launcher/runtime equality assumption may be invalid; extracted runtime plausible but unverified. F-F08 unresolved. Proposed C.3.6.3.2 read-only executable identity diagnostic preparation pending user approval. No unknown executable execution or infrastructure changes authorized. Nine Appendix F findings, 28 existing requirements OPEN, C.3.6.4 BLOCKED.

## AWX-012C.3.6.3.2 preparation — 2026-12-03

User accepted C.3.6.3.1 failure review, documentation and F-F09. Runbook F.4.7/F.4.8 published commit 948b2e7b63dfe93c27a4ffe5d4d43f068a06fd1f exact retrieval PASS. Proposed E01–E08 read-only executable identity diagnostics: target, PID/start, path/deleted marker, launcher/runtime metadata and hashes, candidate/current link and service consistency. No unknown binary execution, raw argv/env or API queries. Expected default layout hypothesis; local hashes not provenance. Syntax/runtime pending; execution approval pending. F-F08/F-F09 blocking, nine findings, 28 open requirements, C.3.6.4 blocked. No guest commands or changes.

## AWX-012C.3.6.3.2 execution authorization — 2026-12-03

User accepted eight executable diagnostic groups and limitations, requested full script with Bash and embedded Python syntax validation. Runbook F.4.9 records approval and wrapper: bash -n, exact single heredoc extraction, Python compile without execution, then validated script execution. Await actual guest output; no guest execution by assistant, no changes or requirement closures. F-F08/F-F09 and C.3.6.4 remain blocked.

## AWX-012C.3.6.3.2 actual executable diagnostics — 2026-12-03

User execution 22:44:35 UTC on ubuntu-awx-01 .17: Bash/Python syntax PASS (384 Python lines), E01–E08 collection complete, exit 0 wrapper PASS. MainPID 945 stable; launcher accepted hash matches; running executable expected hashed data directory, not deleted, same inode and SHA256 as runtime candidate, current symlink matches, active service and unit launcher indicator True. Runbook F.4.10 commit 5ce9e829c0ce3111c5ff00fc4f5d61ee3fa3b0b2 exact retrieval PASS. F-F09 proposed explanation: inappropriate launcher/runtime equality guard, local consistency established, trusted provenance/extraction lineage not proven; awaiting acceptance. F-F08 OPEN/BLOCKING, D04–D08 unexecuted. Proposed C.3.6.3.3 preparation after approval: fresh corrected identity guard and resume sanitized diagnostics with dual syntax validation. Nine findings, 28 existing open requirements, no changes reported; C.3.6.4 blocked.

## DOC-RUNBOOK-001 approval and implementation checkpoint — 2026-12-03

User approved master execution index, revision management, separation of diagnostics/history and mandatory correction lifecycle. Published standard in [AWX runbook](installation/AWX-Installation-Runbook.md#0-master-rebuild-execution-index--doc-runbook-001) commit bc2b4f5bd428ffb93d22241c0b6237addb49e874, [Implementation Approach](SecureHeadway-Ansible-AWX-Implementation-Approach.md) c4621d3a5ca8c7277e2dbdc844cb3fd8550c3b39, [Documentation Framework](framework/Documentation-Framework-Design.md) 8145efbbc65216fbd5e6a53f0543ad5c6a57f998; each exact published content comparison PASS. Initial master index is provisional, all 11 composite rows BLOCKED, no authoritative rebuild revision accepted; expand and validate dependency order and direct links, separate complete Part A/B/C procedures before final acceptance. Original C.3.6.3 R01 and C.3.6.3.1 R01 explicitly FAILED — DO NOT EXECUTE, C.3.6.3.2 R01 DIAGNOSTIC ONLY, replacements R02 pending. F-F09 explanation awaits explicit acceptance; F-F08 unresolved; C.3.6.3.3 preparation requires approval. Correct full procedures, validate, independently rerun all 17 operational assertions, accept, supersede and update registers/index before final closure or C.3.6.4. Nine Appendix F findings, 28 existing open requirements retained. Framework tests and full runbook migration pending. No infrastructure changes or execution authorized. This checkpoint supersedes stale introductory execution state for this workstream.

## AWX-012C.3.6.3.3 preparation — 2026-12-03

User accepted DOC-RUNBOOK-001 implementation and outstanding requirements and F-F09 explanation. F-F09 explained/accepted, corrective implementation pending. Runbook F.4.11 complete replacement AWX-012C.3.6.3.1 R02, commit a944d0bc222529b28a6bae70f7d4758f48700dd2 exact retrieval PASS. D01–D08, corrected launcher/runtime guard, root ownership and mode, stable PID/start, guarded local API, isolated Python, in-memory Bash/Python syntax wrapper. Diagnostic only, pending validation and explicit execution approval; R01 prohibited. No guest commands or changes. F-F08 unresolved; F-F09 final closure pending replacement acceptance and full operational R02 verification. Nine findings, 28 existing open requirements, C.3.6.4 blocked. Syntax/runtime and final semantic validation pending.

## AWX-012C.3.6.3.1 R02 execution authorization — 2026-12-03

User accepted complete R02 procedure and limitations and authorized read-only execution on ubuntu-awx-01 as deploy. Published F.4.11 script retrieved and supplied unchanged, 185 lines, Bash/Python validation included. F.4.12 records authorization. Await complete actual output. R01 prohibited; R02 pending validation; F-F08 blocking and F-F09 corrective implementation pending; C.3.6.4 blocked. No guest commands by assistant or infrastructure changes authorized.

## AWX-012C.3.6.3.1 R02 actual execution — 2026-12-03

22:59:01 UTC ubuntu-awx-01 .17: Bash/Python PASS, D01–D08 complete, corrected D03 PASS, PID945, argv count1 and both title indicators False, original V08 three assertions False; systemd four pairs MATCH; selected overrides absent except service env file exists; D08 kubeconfig/local API/node MATCH and named Traefik/svclb absent. Exit0 wrapper PASS. Runbook F.4.13 commit eb5aae6bcd7a3351e4ddf087c8dc8743498732c0 exact retrieval PASS. R02 diagnostic verified on existing VM awaiting acceptance/supersession. F-F08 proposed explanation: original argv verification unsuitable; exact rewrite mechanism unknown; limited override and operational corroboration not proof of launch flags. F-F09 corrected guard verified, final closure pending. Next after explicit approval prepare complete C.3.6.3 R02 with all 17 assertions, corrected V08 configured flag/operational corroboration and bounded override checks, no silent waiver. Nine findings, 28 open requirements, no infrastructure changes reported; C.3.6.4 blocked.

## AWX-012C.3.6.3 R02 preparation and diagnostic supersession — 2026-12-03

User accepted diagnostic R02 execution, F-F08 explanation and F-F09 corrective verification. Runbook F.4.14 formally supersedes diagnostic R01 and designates R02 CURRENT — VERIFIED, DIAGNOSTIC ONLY on existing VM. F.4.15 complete 263-line operational R02 draft retains 17 groups and 12 V08 subchecks, exact configured argv, conservative running K3S_ environment review, local API corroboration and identity guard; dual syntax wrapper (11 Python blocks), actual validation pending. Runbook commit 1a50bd6f36feb72739d884df8ec1ad8610ef60c1 exact retrieval PASS. Operational R01 remains prohibited; R02 pending review and explicit execution approval. F-F08/F-F09 explanations accepted, final closure pending full operational verification and acceptance. Conservative checks may reject benign variations; no exhaustive precedence, historical startup proof or trusted provenance. No VM changes authorized. Nine findings, 28 existing open requirements, C.3.6.4 blocked.

## AWX-012C.3.6.3 R02 authorization and actual operational PASS — 2026-12-03

User authorized published R02 unchanged. Actual 23:08:02 UTC ubuntu-awx-01 .17: Bash PASS, Python 11/11 PASS, 17/17 required groups PASS, V08.01–12 all PASS, PID945, zero failed/uncompleted, exit0 wrapper PASS. UFW inactive, service env file present, default config absent. Runbook F.4.16 commit c863a8598a7d94e45bb69b0e1dee42d4dbc4348b exact retrieval PASS. R02 verified execution on existing VM, acceptance and R01 supersession pending. F-F08/F-F09 corrective evidence PASS, proposed closure limited to verification-design defects; cumulative register reconciliation pending. No clean-rebuild, provenance, exhaustive config precedence, CNI, reboot/negative storage or AWX application validation established. Comment on K3S_ exceptions inaccurate; actual implementation rejects all such keys and passed. Nine findings, 28 existing open requirements retained; no infrastructure remediation reported. C.3.6.4 blocked pending acceptance and reconciliation.

## AWX-012C.3.6.3 R02 final acceptance and C.3.6.4 preparation — 2026-12-03

User explicitly accepted operational R02 17/17, V08 12/12, documentation and limitations; authorized formal supersession and scoped closure. Runbook F.4.17, commit e323a7c23a78fe35f3338faeb0a61e7defb4c033 exact retrieval PASS; correction register operational R01 SUPERSEDED, R02 CURRENT — VERIFIED EXISTING VM ONLY; diagnostic R01 superseded, R02 current verified diagnostic only. F-F08/F-F09 CLOSED verification-design scope only; nine cumulative findings, two closed, seven remaining for disposition; 28 existing OPEN rebuild requirements unchanged. Validation register and lessons reconciled. Master AWX-006 and all rebuild index rows remain blocked. F.5 C.3.6.4 provenance policy draft P01–P08 prepared for review; exact pins, upstream compatibility/source research, trust decision and acquisition script pending. No guest execution, download or installation authorized. Next user review and approval of workstation-only source research. Historical version/hash not future pins; F-F04 open. No transition authorization.

## SW-VERSION-001–008 — governing design integration (2026-12-03)

[Software Version and Release Lifecycle Design R01](architecture/Software-Version-Lifecycle-Design.md) — historical R01 draft, superseded for design authority by accepted R02. User approved design preparation; R01 commit 7c0714d658f613964f4e0b40bb556306c1967b55 exact refetch PASS. SW-VERSION-001–008 draft, SV-D01–08 pending; K3s first implementation; no pins, registry, scripts, monitoring or infrastructure changes. 28 open rebuild requirements, seven remaining F findings, two scoped closures unchanged. Next explicit design acceptance and C.3.6.4.1 research authorization.

## SW-VERSION-009–014 — automated validation design integration (2026-12-03)

[Software Version and Release Lifecycle Design R02](architecture/Software-Version-Lifecycle-Design.md) — APPROVED DESIGN — IMPLEMENTATION PENDING. User approved expansion preparation. R02 commit 5390c553da5ed09cfb6a3380fc6c3fa311952a8c exact refetch PASS, 14 requirements; R01 historical. SV-D01–14 pending. Existing 28 OPEN rebuild requirements and seven remaining F findings unchanged; two scoped closures retained. K3s first provenance implementation; next explicit R02 design acceptance and C.3.6.4.1 research authorization. No VM changes, scripts, workflows, pins or resource allocations.

## SV-D01 — formal R02 acceptance (2026-12-03)

SW-VERSION-001–014 formally accepted by user; governing design acceptance commit 87fc6964500ea4d18b8fcd8820e0807bc13df018. APPROVED DESIGN — IMPLEMENTATION PENDING. SV-D01 approval recorded; reconciliation completion tracked in cumulative checkpoint. SV-D02–14 pending; 14 lifecycle requirements unimplemented; 28 existing rebuild requirements OPEN; seven remaining Appendix F findings and two scoped closures unchanged. All prior safety gates and limitations retained. AWX-012C.3.6.4.1 research NOT AUTHORIZED; stop for review. No implementation, infrastructure changes, downloads, release promotion or transition authorized. Earlier planning and draft status statements are historical, not current authorization.

## SV-D01 cumulative acceptance checkpoint — 2026-12-03

SV-D01 COMPLETE — PASS (design acceptance and documentation scope only). R02 APPROVED DESIGN — IMPLEMENTATION PENDING. User accepted all 14 requirements, decisions, milestones and limitations; SV-D02–14 pending; 14 lifecycle requirements unimplemented; 28 existing rebuild requirements OPEN; seven remaining Appendix F findings, two scoped closures unchanged. Ten documents reconciled and independently retrieved with final exact comparison PASS; targeted acceptance consistency 10/10 PASS (status, counts, remaining milestones, research authorization and stale lifecycle link labels). Not full semantic validation of all historical content. Initial register comparison failed; main matched committed content, duplicate historical draft labels corrected, final exact comparison PASS. Design heading normalized for consistency check and requirements table blank line corrected. Historical draft commits retained.

| Document | Verified reconciliation commit |
|---|---|
| Lifecycle design | 15950100aaaae555489530fac25076e550468595 |
| Overall architecture | 9bb84b29c883e75c5affd3ec165dc9db9399e556 |
| AWX architecture | 74653674bd7dc09e338b093a7c65cfd7d91b1003 |
| Target architecture | 88bcaaadf9425e1f84bdecd80860e85b93469406 |
| Implementation approach | bb90cf7854ef1ce09535e26ee8101d7e68145684 |
| Documentation framework | 63eb34f75af332c091aa339e3002d7b9943c568d |
| AWX runbook | 9df156299a5654fe1d873735e180a6183f78528c |
| Validation register | 406b25b8da3ea84ed6bdc7379c42fb6acb2697d8 |
| Handover | 22aa93ffb0739925478a5b77976b04ec789477da |
| Index before checkpoint | 5c133d3afcc05aab5b1f97d1290d0036729de6de |

Next: STOP for user review. AWX-012C.3.6.4.1 research NOT AUTHORIZED until separate explicit approval. No research, downloads, execution, infrastructure modifications, promotion or transition performed. Checkpoint publication must itself pass exact retrieval before reporting completion.

## Manual AWX scope realignment — approved 2026-12-04

Current priority: independent manual AWX creation, operational verification, recovery and complete accepted manual runbook under ARCH-AWX-001 and DOC-RUNBOOK-001. SV-D01 remains COMPLETE; R02 and SW-VERSION-001–014 remain approved design, 14 requirements unimplemented. SV-D02–14 DEFERRED UNTIL ANSIBLE PHASE; no lifecycle framework implementation prerequisite for manual AWX completion. Reproducible infrastructure framework and proposed INFRA-CONFIG-001–010 deferred, not accepted design. Automated disposable provisioning, centralized registry, portable schemas, automated regression library and lifecycle orchestration deferred. Ordinary manual exact release selection, upstream provenance, checksum/trust checks, guarded installation, independent verification, recovery and documentation retained; no safety waiver. Manual evidence may later inform Ansible but does not complete lifecycle milestones. Existing 28 OPEN rebuild requirements, seven remaining Appendix F findings and two scoped closures unchanged. Separate Documentation Framework Design phase and final handover gates retained; no Ansible transition authorized. This decision supersedes earlier sequencing statements requiring lifecycle implementation before manual AWX. AWX-012C.3.6.4.1 manual source/compatibility research NOT AUTHORIZED until separate approval. No infrastructure changes, downloads or research authorized by this reconciliation.

### Cumulative continuation checkpoint

Prior SV-D01 acceptance preserved at deba583e0cf017e36c5f1ed75a470f30771fe6ac. Nine other governing documents independently retrieved, exact comparison and targeted scope consistency PASS after correction. Overall architecture initial exact comparison failed; current scope entry was retrieved and republished with explicit phase precedence; final exact comparison PASS. No comprehensive historical semantic validation claimed. The following commits identify the reconciled documents:

| Document | Commit |
|---|---|
| Lifecycle design | 6f6be8ad1dc0ed7695c33576aae566c94c3fe906 |
| Implementation approach | 5ce51a4984937fd163ef9fa0bcbbbfb78ebd5eef |
| AWX runbook | db782854137868a9631ec8d2858da07476876521 |
| Overall architecture | c6a041c2515b62fcccd522f525308873756dfb13 |
| AWX architecture | 880f0cec578b76920244518d547d9fe5190281a7 |
| Target architecture | a14885c9ad2e41a15f4c8103a3d752003f1be435 |
| Documentation framework | 58459c5862518314448bced5941d0e2135e92ec6 |
| Validation register | 24110d651b87c03e75ae2384a8821fa9658b70bc |
| Handover | e3402b34c4574b90eb6940a53d8218cb54525ec1 |

Manual execution plan: runbook F.5.1 retains C.3.6.4.1–.7 manual provenance review, acquisition and acceptance, then C.3.6.5–.10 guarded installation, storage/startup dependency, readiness, persistence and safe negative tests, finding reconciliation and acceptance. Existing R02 operational verification remains accepted existing VM only. F-F04 OPEN; observed version/hash not future approved inputs. Subsequent manual AWX storage/operator/application/access/recovery/runbook gates remain. No new verification requirement closures. Next: STOP for user review; separate authorization required for manual upstream research only. Index checkpoint must pass exact retrieval and scope consistency before reporting completion. No research or infrastructure execution performed.


## Local-only AWX and AWS automation direction — 2026-12-04

User direction: complete the manual AWX Installation Runbook, then independently recreate AWX as ubuntu-awx-02 from a new VM, preserving ubuntu-awx-01 as the reference. Manual rebuild, independent verification, recovery and formal acceptance remain required; no cloning or dependency on Ansible. New hostname-specific network, MAC, disk and filesystem inputs require separate approval; do not reuse historical identifiers blindly.

AWX shall be hosted exclusively on local Hyper-V, not AWS. Intended future role of ubuntu-awx-02 after manual acceptance and authorized transition: local Ansible development and orchestration controller for local testing, disposable AWS validation and eventual real AWS production. GitHub remains the authoritative source of playbooks, roles and sanitized documentation/evidence; local AWX synchronizes executable project copies. Proposed execution environments contain approved amazon.aws/community.aws collections and compatible Python AWS SDK dependencies. Credentials remain protected, never in the public repository; prefer short-lived scoped AWS authentication where feasible. AWS API provisioning can be initiated locally; private target access may require separately approved connectivity. No AWS-hosted AWX is required. Production workloads and essential monitoring/recovery must not depend on local AWX uptime.

Future design direction, not implementation approval: provision AWS validation resources on demand, verify, preserve evidence and tear down with independent cleanup checks; distinguish persistent artifacts/backups from disposable resources. Separate validation and production accounts/permissions, explicit target identity checks, production approval gates and teardown protection are proposed safeguards requiring design approval. Real production is persistent, not a disposable validation target. AWS resource charges can persist after compute stops; actual cost and resource inventory require later review. Repository layout, exact collections/versions, AWS services, authentication, connectivity, account design and controller retention decisions remain pending. No AWS artifact storage is required for Ansible source.

Phase boundary: no Ansible/AWS implementation, lifecycle framework, infrastructure changes, downloads or K3s research authorized. Existing 28 open rebuild requirements, seven remaining Appendix F findings, two scoped closures and approved SW-VERSION-001–014 design remain unchanged. SV-D02–14 and reproducible infrastructure framework remain deferred. Next step AWX-012C.3.6.4.1 remains NOT AUTHORIZED pending separate approval.

### Session-end cumulative continuation checkpoint — 2026-12-04

Six documentation updates published and independently retrieved at their exact commits; full text and blob SHA comparisons PASS (6/6). Historical content preserved. No comprehensive historical semantic audit or live infrastructure verification claimed.

| Document | Commit |
|---|---|
| documentation/SecureHeadway-Ansible-AWX-Implementation-Approach.md | cfb808a05dbe5232843a1cc2f556955d60473b07 |
| documentation/architecture/AWX-Architecture.md | f4f4f7d98b3826229ca4acb69218219635331340 |
| documentation/architecture/SecureHeadway-Infrastructure-Architecture.md | c33a32b4f7bd297b41feb38092a888f721a7d065 |
| documentation/installation/AWX-Installation-Runbook.md | 5af2f4214fa9d245bf935462fd5f982d5dd414dc |
| verification/Clean-Rebuild-Validation-Register.md | 04a8b0321b0084e29d7818c8bdc129c514b613c5 |
| documentation/transition/AWX-to-Ansible-Implementation-Handover.md | e58489590ead6a3f7166b9201833fcbf143a186a |

Resume by reviewing this index and the Implementation Approach, then obtain separate authorization for AWX-012C.3.6.4.1 research only. No new requirement closures. Manual acceptance and Ansible transition pending. This checkpoint records the user direction and proposed future safeguards, not approval of detailed AWS design.


## AWX documentation separation — approved 2026-12-05

DOC-SEP-001–010 extend DOC-RUNBOOK-001: separate installation, research, history and verification; only approved current complete executable procedures in installation; preserve failed/superseded exact scripts separately; corrected scripts explain correction rationale in comments; distinguish observations from approved inputs; installation independent of reference VM; actual evidence separate; preserve all requirements/findings/evidence/acceptance; distinguish pending and verified; independently sufficient rebuild runbook. Operational recovery has a separate runbook.

The original mixed AWX-Installation-Runbook.md is preserved byte-for-byte in documentation/history/AWX-Implementation-History.md (blob dcf6e1685c42380cbd1ebf1bd8dd46f6b585b1b0). All former section/appendix references, including A–F, refer to that historical document unless explicitly designated otherwise. Migration mapping: original lines 1–4272 (entire file, exact blob authoritative) retained in history; A–F discovery and diagnostics indexed in documentation/research/AWX-Implementation-Research.md; original execution and acceptance evidence remains in history, future ubuntu-awx-02 evidence in verification/AWX-Clean-Rebuild-Verification.md; operational recovery preparation in documentation/operations/AWX-Recovery-Runbook.md. Installation-only draft replaces mixed runbook; complete procedure-by-procedure classification, correction comments, promotion and cross-reference audit remain pending. No historical script is authorized for rebuild by migration. All 28 open rebuild requirements, seven remaining Appendix F findings, two scoped closures, approved lifecycle design and phase deferrals unchanged. No infrastructure changes or research authorized. Next: complete and accept documentation migration before separately authorizing AWX-012C.3.6.4.1 research.

Checkpoint: history ef4d2008490c8365cd75f50df3abefa9e02502fd; research 3aef66105a2b4da4096fe6269aa14707a3785bc5; verification f6c032caa056e749120a8f058e02d9ff576db196; recovery 9103a209452f8c4f91d10e78f20382e3c48ced95; installation draft cef94c801ca14d387b8beb006a3bad26cad94f98. Exact retrieval PASS for all five; original history blob matches. This is a partial migration checkpoint, not final restructuring acceptance.

## Continuation checkpoint — 2026-12-06 — approved from-scratch AWX build

Supersedes prior sequencing: incremental customer-facing manual installation from suitable unconfigured Windows host, ubuntu-awx-02 target, ubuntu-awx-01 protected research only. DOC-SEP-001–033 approved. Start AWX-001 planning and read-only host health research; separate execution approval required. No scripts executed, no infrastructure changes, no findings closed. Ansible and reproducible infrastructure deferred. Fresh-host branches not exercised remain untested. Historical migration and cross-reference audit pending incrementally.

Published and independently retrieved exact content and blob SHA PASS (7/7):

| Document | Commit |
|---|---|
| Implementation Approach | b92b97894ec30c5df263aa6d3d6927f51258fb5d |
| Documentation Framework | 15c649a77bb61e8b611690412251c57c2eaa0350 |
| Installation Runbook | b5c364511d25ceaa11fbe726aae7ee6b5606cc30 |
| Research | f2bbec23a763936342e1b28a7775286fccd2e41a |
| Validation Register | 570b2aeb845202d93f9c6de406891a0a96d54353 |
| Clean-Rebuild Verification | 7dff312e247111954650fd1f727eb028dffe62c4 |
| Handover | a4eaf43ba3de1dbeafabfcb1002a8d9f2cbd2176 |

Next: prepare AWX-001.1 planning and read-only host research procedure for review; no runtime authorization yet. New VM identity and resource allocation pending.

## 2026-12-06 — Customer documentation separation checkpoint

DOC-SEP-034–040 approved. Customer hardware guide 3b9dfeeb17d1f9456442ca78d354f89ff6848625; public research stub 7be74f7098e7d79262c1a4fd66daaa22d9b95eba; implementation approach 322523632536ad5fbf9f2cd72eea7fd150d7329c; framework 1081b1d982c9b839209c5b90fa7f7d463013f5c6; installation runbook 082b36b6a7f3b638688193df6483928199309bb3; rebuild verification 153a65eeb3ffe5169e0877383972418962dd169b. Exact retrieval verified for all six. Customer procedures require no existing AWX VM. Internal research and private evidence excluded from future public publication. Private archival destination and historical disclosure review pending. No history rewrite, infrastructure change or acceptance closure. AWX-001.2 next planned activity subject to internal prerequisite acceptance. Customer hardware scripts adapted but not runtime validated in adapted form.

## 2026-12-06 — AWX-001.2 acceptance and AWX-001.3 preparation checkpoint

AWX-001.2 R01 existing-host path formally accepted. OS-V01–11 disposition recorded; fresh-host and negative paths pending. Approved script unchanged; source commit 12c79ea2cc4b980e05d824bfbd5b9b8429242712; independently matched SHA-256 5AF58946EBA9433DC3D9BBCF47C7CD3B101D5ADFF209D951C24D9D2AFFDE35ED. Customer-facing updates verified: installation a3f74311e535567d993cf3703b383431f10b7e9f; register 9c2e6cea2b9088e444b44336db6a3ef604484ddf; rebuild verification 715e1e2002f775da84872a881b385e62c0612d27. AWX-001.3 proposed review criteria HW-H01–08 published and verified in hardware guide b727c2191bcc107d499cf23d9a18d52eb000c089. Internal host readiness conditionally accepted by administrator; post-maintenance inventory review pending. No private outputs published. No infrastructure changes by assistant, no VM creation, no closure of original 28 rebuild requirements. Next gate: approve AWX-001.3 review and configured script before execution. Private archive and historical cross-reference audit remain pending.

## 2026-12-06 — AWX-001.3 documentation correction checkpoint

Administrator approved relocation of all required hardware scripts into installation runbook. Published and independently verified runbook commit 952d457d67945b17425323e2bf1e5eeb6c1ea623 (AWX-001.3.1–.9, three complete scripts); inventory body exact match to prior source b727c2191bcc107d499cf23d9a18d52eb000c089. Supplementary guide commit b3a5dd039e24afb01c24769e70623767b448e220 verified; duplicate required inventory removed, optional diagnostic retained. Existing-host configured inventory, original preparation and execution passed; generic relocated supporting scripts require runtime validation. Formal AWX-001.3 acceptance pending review. No private hardware outputs or customer-specific configured hashes published by this correction. No infrastructure changes; original rebuild requirements unchanged. Next gate: review corrected section and approve validation of relocated procedure before final acceptance.

## DOC-SEP-041 — Script identifier consistency (approved 2026-12-06)

Every future installation script must use the exact runbook section ID and revision consistently in heading, header comments, BEGIN/END markers, generated filenames, evidence and acceptance records. Include target in markers. Any byte change requires a new revision, immutable historical reference, recalculated template/configured hashes as applicable, independent publication verification and runtime validation before acceptance. Do not silently rename accepted historical evidence. AWX-001.3.3/.4/.5 R02 apply this standard; existing earlier scripts retain historical IDs until controlled revision.

R02 authoritative runbook b1504002bb3a0b72a55fe81269d9b77917f0138d verified exact content, three blocks and matching identifiers. R01 preserved at 952d457d67945b17425323e2bf1e5eeb6c1ea623. Intermediate failed publication 16583fae0cb35ecc4e79b3afc03ee0f384f60c9a duplicated blocks due to replacement expansion; superseded and never executed. R02 runtime validation and formal acceptance pending. No infrastructure changes or private configured hashes published.

## 2026-12-06 — DOC-SEP-042–058 restricted manual installation architecture checkpoint

Approved: standalone executable files and parameterized Markdown invocation exclusively for customer-facing manual ubuntu-awx-02 installation. Internal discovery/research/environment-specific diagnostics excluded; Ansible separately designed later. Embedded executable requirements superseded for migrated procedures. Existing acceptance and historical revisions preserved. Governing updates independently retrieved with exact content and blob SHA PASS:

| Document | Commit |
|---|---|
| Implementation Approach | a5efe862e293d47fd4d4b6e10a8ed42f565a7858 |
| Documentation Framework | 7caef6dc466281e9feba817edca873c4ad595fb9 |
| Installation Runbook | 05b538fe24dcba12b547798a1e84361abfb7e758 |
| Hardware Verification | 19c836fba97ebbfb99fd17f97ab0e8758071b9e6 |
| Clean Rebuild Verification | 74d1a28de63068190e7622a1c09189cdcb86ef22 |
| Validation Register | 12c6af70c6f8916427bc8be8f53fe7e455116793 |
| Handover | 0e23a1ce1c3300eb8dc45af90b15a0be00cd0552 |
| Public Research Boundary | 230f097925d35eae73ac5e1efc4909f8f102733e |

Next: incremental AWX-001.2 migration, then AWX-001.3 and optional customer hardware diagnostic. Associated directories will be created by first real script files, not empty placeholders. No scripts migrated yet. Existing AWX-001.2 R01 acceptance remains valid for tested revision; AWX-001.3 R02 acceptance pending. No infrastructure changes, runtime authorization, Ansible work or requirement closures. Historical cross-reference audit and private archive pending.

## AWX-001.2 standalone migration checkpoint — 2026-12-06

DOC-SEP-042–058 first migration: executable AWX-001.2 R02 at documentation/installation/installation-runbook-scripts/AWX-001.2-R02.ps1, immutable commit df94d9b350b355cfbadcef1fac878afab32b16a6, SHA-256 66D142C16D2D4E3696A64409DF0C48D084B1D0CFD2B1CEE1FFC127A1C3D49146. Runbook invocation AWX-001.2.1 R01 at commit 683e4a620389bd252ae866b785345de34a10210e. Exact retrieved executable and runbook content verified; historical R01 acceptance text unchanged. R02 adds mandatory ExpectedComputerName guard; all original OS checks retained. Invocation verifies target/elevation/shell, immutable download, checksum, syntax, explicit approval and immediate pre-execution rehash. Runtime and Windows PowerShell syntax validation not performed in this publication session. R01 existing-host acceptance preserved for exact tested revision only. R02 candidate pending review and separate runtime authorization; no requirement closure, infrastructure execution or Ansible work. First associated directory established by real script file. Next: review migrated procedure, authorize validation separately; AWX-001.3 and optional customer diagnostic migrations pending.

## 2026-12-07 — Approved non-interactive manual installation checkpoint

DOC-SEP-059–068 approved, exclusively customer-facing manual ubuntu-awx-02 installation; internal discovery and Ansible excluded. Full requirements in Implementation Approach e954ebd2c60c63f55d3568def85640ee74781d02 and Framework 45ce96c34a57948f6c1945273a66e715484d6a9c; hardware guide e8629ac05f937e518fd4b275cabed01474e0436f. Runbook 14b5da4b2e4bf604f574d4cb44fde9eaeea64ecc contains AWX-001.2.2 R01 customer caller and parameter acquisition instructions. Associated files in documentation/installation/installation-runbook-scripts:

| Revision | Immutable commit | SHA-256 |
|---|---|---|
| AWX-001.2 R03 | 0a9c258a69a5d60d989382c2f1eb6a8a63530703 | 612376D707D3C5E90826E27C65FCDAC41B1ED7743D422EF11876148E713B6F2A |
| AWX-001.2.1 R02 | b6666b6c91b242d6421724e43904ae66f0228aaf | 49E432711186BF0CEA45B20B638090B26D7365702BD11A48103811DDD53D3F40 |

All six publication contents independently retrieved and matched; script hashes computed from retrieved exact ASCII-compatible UTF-8 text. R01 acceptance unchanged; R02 executable and R01 invocation superseded candidates retained. Required name supplied explicitly, missing name fails without mandatory binding prompt. Approval defaults false; reject non-Boolean values rather than coercion. Preparation calls verified invocation but not OS inventory; execution requires separate external approval and repeats integrity/syntax checks. Record both immutable sources/digests, three revisions, mode, approved private inputs and actual outputs. No scripts executed, no Windows parser or runtime validation performed, no infrastructure changes, no requirement closure. Next: review and separately authorize preparation validation, then execution validation and acceptance. AWX-001.3 and optional customer diagnostic migrations pending. Historical cross-reference audit/private archive pending.

## Approved automatic parameter discovery — DOC-SEP-069–074 (2026-12-07)

| ID | Requirement |
|---|---|
| DOC-SEP-069 | Automatically discover values whenever technically feasible, reliable and safe. |
| DOC-SEP-070 | Avoid manual entry of safely discoverable values. |
| DOC-SEP-071 | Document acquisition, interpretation and validation of discovered values. |
| DOC-SEP-072 | Distinguish automatically discovered, customer-configured and explicitly approved values. |
| DOC-SEP-073 | Retain independent target verification for destructive and configuration-changing operations. |
| DOC-SEP-074 | Limit to customer-facing manual AWX installation procedures. |

Read-only local inventory uses observed NetBIOS name, not independent target proof; administrator confirms physical identity. No manually entered host IP/name. Lookback defaults 7 days, bounded integer 1–30; approval defaults Boolean false. DOC-SEP-059–068 remain. No internal discovery or Ansible changes. Current runbook 994b13af35c035af91f1d1629f08ba0422294fa5 (two caller blocks); hardware guide e9206fb51a7bff4cab2d754e008f1d70b2df739a (one caller block). Six standalone files independently retrieved with exact content matches:

| Revision | Commit | SHA-256 |
|---|---|---|
| AWX-001.2 R04 | 9a370e36aa160045bba3eb9fc23959a22aa34540 | 1BBBB58F7010CAFE3C12FBC5AAB6DB2B6CC5DF1025F0BE015C13B839C163949B |
| AWX-001.2.1 R03 | 65e42b0362e280492b8a08fa03e216cb11a4b96b | 7108EE058A0C0813E1D52A4273A35300361F395784671D5F76DFD0BDF231F7FA |
| AWX-001.3.4 R03 | a1d4b4ca258893484b322f3960cee02b15fc15f9 | 54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3 |
| AWX-001.3.3 R03 | 9a5609273b6c8ef86608dde30134a88645129e50 | 4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D |
| AWX-001.1.1 R02 | 10d4129580bc1164bbdde8aa3fcced705b0fda2c | 336708EBAE9E0F47B1C0AFEC1444D7A40B94F662DA8AE3DF3FB645358AD9B5CB |
| AWX-001.1.1.1 R01 | fe731a7cfc0b7cb17b057d8251b9c994d11c38a8 | 8A73F3BFC80BDF4B8FB3B0EDB50BB279A0C2334680F7BED5E4BADA017D49DBB3 |

Caller revisions AWX-001.2.2 R02, AWX-001.3.5 R03, AWX-001.1.1.2 R01. Prior sources preserved in Git history. Validation sequence OS, inventory, optional diagnostic (included in planned validation), cumulative review, formal acceptance. Separate authorization for preparation and execution of each; no blanket approval. No scripts executed or Windows parser validation performed. No requirement closure. Historical cross-reference audit/private archive remain pending.

## 2026-12-07 — AWX-001.2 preparation-mode acceptance

Administrator formally accepted PREP-V01–15 (15 PASS, 0 FAIL), including independent physical host confirmation. Existing Windows host preparation evidence: AWX-001.2.2 R02 caller and AWX-001.2.1 R03 invocation both PREPARATION PASS; automatic NetBIOS discovery and propagation verified; Boolean approval false; immutable invocation commit 65e42b0362e280492b8a08fa03e216cb11a4b96b SHA-256 7108EE058A0C0813E1D52A4273A35300361F395784671D5F76DFD0BDF231F7FA and executable commit 9a370e36aa160045bba3eb9fc23959a22aa34540 SHA-256 1BBBB58F7010CAFE3C12FBC5AAB6DB2B6CC5DF1025F0BE015C13B839C163949B matched actual reported hashes. Both PowerShell syntax checks passed. Executable execution NOT PERFORMED; no executable BEGIN marker or unexpected error reported. PREP-V01–15 respectively cover physical identity, shell/elevation, discovery, false approval, invocation source/hash/syntax, propagation, executable source/hash/syntax, non-execution, invocation and caller preparation status, and absence of unexpected errors/prompts in reported evidence. Private host details and local paths excluded. Administrator separately authorized AWX-001.2 execution mode only; rerun current caller with Boolean true after reviewing publication. Runtime inventory, fresh-host and negative-path validation remain pending; no original rebuild requirement closure. No infrastructure changes or subsequent step authorization.

## 2026-12-07 — AWX-001.2 R04 existing-host execution acceptance

Administrator formally accepted OS-V01–11 for the existing-host path, retaining prior servicing acceptance for OS-V06 and OS-V10; current patch currency and lifecycle were not independently re-established by this execution. PREP-V01–15 previously accepted. Actual reported execution: AWX-001.2.2 R02 and AWX-001.2.1 R03 EXECUTION PASS; AWX-001.2 R04 PASS. Both immutable source references and reported SHA-256 values matched the published baselines; both syntax checks and pre-execution integrity passed. Automatic local name discovery, parameter propagation and Boolean true execution path verified. OS family, edition, architecture, elevation, shell, feature state and common restart indicators passed. Manual servicing and identity review remains required for customers. No unexpected errors reported. Private host identity, build, paths, maintenance and hardware details excluded. Fresh-host and negative-path tests remain pending; no operational Hyper-V readiness or original clean-rebuild requirement closure implied. Administrator authorized AWX-001.3 preparation only, using caller AWX-001.3.5 R03, invocation AWX-001.3.3 R03 and executable AWX-001.3.4 R03, Boolean false and default seven-day lookback. Inventory execution not authorized.

## 2026-12-07 — AWX-001.3 R03 preparation acceptance and R04 caller correction

Administrator formally accepted PREP-V01–17 (17 PASS, 0 FAIL) for caller AWX-001.3.5 R03, invocation AWX-001.3.3 R03 and executable AWX-001.3.4 R03. Prior independent physical host confirmation retained; automatic name discovery, Boolean false and seven-day integer lookback propagated successfully. Immutable invocation commit 9a5609273b6c8ef86608dde30134a88645129e50 SHA-256 4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D and executable commit a1d4b4ca258893484b322f3960cee02b15fc15f9 SHA-256 54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3 matched reported values. Both syntax checks passed; both outer markers PREPARATION PASS; inventory NOT PERFORMED. PREP-V16 verifies bounded default seven-day interval; PREP-V17 verifies propagation to invocation. PREP-V01–15 retain prior definitions, with hardware inventory as the protected executable. No unexpected errors or prompts reported. Private evidence excluded.

Approved R04 caller corrects section 6 comment from both values to all three values and updates caller heading, header and BEGIN/END identifiers only. R03 evidence remains accepted for that revision; historical runbook commit 7e44ab24e16f83d7e6248a2a8b509ab2587948db preserves R03. Both standalone R03 files remain unchanged. R04 preparation authorized with Boolean false and default seven-day lookback; repeat PREP-V01–17 before separate inventory execution authorization. HW-H01–08, fresh-host and negative-path validation remain pending for current procedure. No original rebuild requirement closure or infrastructure changes.

Corrected runbook publication: 439a0b54b46f7edf8ef821b71842ab78d20d083a.

## 2026-12-07 — AWX-001.3.5 R04 preparation acceptance

Administrator formally accepted PREP-V01–17 (17 PASS, 0 FAIL) and closure of the caller comment discrepancy. R04 caller and unchanged AWX-001.3.3 R03 invocation reported PREPARATION PASS; AWX-001.3.4 R03 inventory NOT PERFORMED. Prior physical host confirmation retained. Automatic name discovery, Boolean false and seven-day lookback propagation verified. Reported invocation commit 9a5609273b6c8ef86608dde30134a88645129e50 SHA-256 4877C7C7C37EDF64BF9185B89BFDEC62D55D3D02AA5D119C0EDF6603EFFABF6D and executable commit a1d4b4ca258893484b322f3960cee02b15fc15f9 SHA-256 54DBE8932DB455524D2535DEC679FDD1421F11D2E15F6CFF54BD131A6E515EB3 matched published baselines; both syntax checks passed. No unexpected errors or prompts reported. R03 historical acceptance preserved. Private evidence excluded. Administrator separately authorized read-only inventory execution using R04 caller with Boolean true and seven-day lookback. Published safe default remains false. HW-H01–08 runtime acceptance, fresh-host and negative-path validation remain pending. No original rebuild requirement closure or infrastructure changes authorized.

## 2026-12-07 — AWX-001.3 existing-host execution acceptance

Administrator formally accepted HW-H01–08: HW-H01–06 PASS, HW-H07 conditional readiness accepted for local development/testing with concurrent workload management and review of hardware event recurrence, HW-H08 administrator acceptance complete. AWX-001.3.5 R04 caller and AWX-001.3.3 R03 invocation EXECUTION PASS; AWX-001.3.4 R03 executable PASS. Both immutable source references and reported digests matched published baselines; syntax and pre-execution integrity passed; automatic name, Boolean true and seven-day interval propagated. Collection success is not hardware stability certification. Actual host identity, inventory, event counts, incident details and paths remain private. Stop on new unexplained critical hardware errors, unexpected restarts or inadequate resources. Final VM storage placement, direct virtualization verification, fresh-host and negative-path testing remain pending. No original rebuild requirement closure. Administrator authorized AWX-001.1.1 preparation only. Source review identified caller AWX-001.1.1.2 R01 section 6 comment incorrectly describing two rather than three parameters; preparation held pending approved revision correction. Standalone invocation R01 and executable R02 unchanged. No diagnostic execution or infrastructure changes authorized.

## 2026-12-07 — AWX-001.1.1.2 R02 caller correction

Administrator approved SRC-V01–18 and the comment correction. Caller heading, header and BEGIN/END identifiers advance to R02; section 6 now accurately describes all three parameters. No executable logic changes. Historical R01 guide preserved at commit 0e4e254a56b65129fc35e7420cacf2a37081c39e. Standalone invocation AWX-001.1.1.1 R01 (fe731a7cfc0b7cb17b057d8251b9c994d11c38a8) and executable AWX-001.1.1 R02 (10d4129580bc1164bbdde8aa3fcced705b0fda2c) remain unchanged. Preparation-only validation authorized with Boolean false and integer seven-day lookback; runtime evidence and formal acceptance pending. No diagnostic execution or infrastructure changes authorized. SRC-V01–17 passed prior static review; SRC-V18 caller comment correction subject to publication verification. Historical status descriptions remain subject to cumulative reconciliation. Private evidence excluded.

Corrected guide publication: 10268911536cbb5b6d2010da7a38d22304ee2a6a; independently retrieved content and blob matched. SRC-V18 identified caller comment discrepancy corrected; static review 18/18 for scoped checks, not runtime acceptance.

## 2026-12-07 — AWX-001.1.1.2 R02 preparation acceptance

Administrator formally accepted SRC-V01–18, PREP-V01–17 and resolution of the caller comment discrepancy. Both outer scripts reported PREPARATION PASS; diagnostic executable NOT PERFORMED. Prior physical host confirmation retained. Automatic name discovery, Boolean false and seven-day integer lookback propagation verified. Invocation commit fe731a7cfc0b7cb17b057d8251b9c994d11c38a8 SHA-256 8A73F3BFC80BDF4B8FB3B0EDB50BB279A0C2334680F7BED5E4BADA017D49DBB3 and executable commit 10d4129580bc1164bbdde8aa3fcced705b0fda2c SHA-256 336708EBAE9E0F47B1C0AFEC1444D7A40B94F662DA8AE3DF3FB645358AD9B5CB matched reported values; both syntax checks passed. No unexpected errors or prompts reported. Administrator authorized read-only diagnostic execution with R02 caller, Boolean true and seven-day lookback. Published safe default remains false. Standalone files unchanged. Private host information and incident evidence excluded. Diagnostic runtime, fresh-host and negative-path validation and cumulative documentation reconciliation remain pending. No original rebuild requirement closure or infrastructure changes authorized.

## 2026-12-07 — AWX-001.1.1 execution acceptance

Administrator formally accepted EXEC-V01–14 and qualified HW-V01–09 dispositions. Caller R02 and invocation R01 EXECUTION PASS; executable R02 PASS. Both reported immutable source references and SHA-256 digests matched approved baselines; syntax, pre-execution integrity, Boolean true and seven-day interval propagation passed. Event collection, timing, grouping, device inventory and recurrence review completed. Reporting-device correlation does not establish root cause or permanent stability. Existing conditional local development/testing readiness and concurrent workload restrictions retained. Private host and incident evidence excluded. All six current standalone scripts have passed existing-host preparation/execution paths; fresh-host and negative-path coverage remains outstanding. Cumulative read-only documentation and script review authorized; corrections require approval. AWX-001.4 and infrastructure changes not authorized. No original rebuild requirement closure.

## 2026-12-07 — Approved customer procedure corrections and revalidation

CV-F01–08 customer documentation reconciled in runbook commit c51856d8175cbaf66788018d0e47e2f935b8c4f9 and hardware guide commit aebb6c27e1caa7cca2a27ad5a942d137d4a4eee7. Historical baseline 38d071e922dd8a7edafca481faa732640535e962 retained. CV-F09–12 corrected in inventory executable R04 and diagnostic executable R03; associated invocations R04/R02 and callers R05/R03 respectively. OS chain unchanged. New files and documents independently retrieved with exact content match. Prior acceptance remains revision-specific; new revisions require preparation and execution validation directly from published documents. CV-F13 error propagation limitation and negative-path tests retained. HW-V historical wording reconciliation remains qualified. Full historical traceability, fresh-host and negative-path coverage and original rebuild requirements remain open. Simplified workflow approved: review, publish, independently verify, customer retrieves caller from document, preparation, separate execution authorization, review and acceptance. No private evidence published, no infrastructure changes or AWX-001.4 authorization. Next: OS preparation mode, then inventory and diagnostic in sequence.


## 2026-12-07 — Read-only customer execution simplification

Administrator approved direct execution of read-only verification and diagnostic callers after automated prerequisite, immutable source, checksum and syntax checks. Separate preparation runs are optional; configuration-changing procedures, provisioning, destructive actions and restarts retain explicit authorization. This supersedes earlier mandatory two-pass instructions for read-only callers only. Current callers: AWX-001.2.2 R03 and AWX-001.3.5 R06 (runbook commit `4fdf5c6daa21646e4a9d1cbc91803d3f3f8b6d19`); AWX-001.1.1.2 R04 (hardware guide commit `cb53546f6b8ab356caa42f9d27d53a13721cf48c`). All six associated standalone scripts and pins unchanged. Prior preparation evidence retained; revised caller runtime pending. Seven superseded standalone files removed from main in cleanup ending `5ba58e885c06c5d56439479244f74ec70a38d81e`; historical commits retained. Next: run current callers directly, review outputs, consolidate verification, then AWX-001.4. No infrastructure changes or clean rebuild acceptance.


## 2026-12-07 — Simplified read-only caller runtime verification

All three current customer callers completed direct execution on the existing reference Windows host: AWX-001.2.2 R03, AWX-001.3.5 R06 and AWX-001.1.1.2 R04. Immutable invocation and executable pins, SHA-256 checks, syntax checks, parameter propagation, pre-execution integrity and completion markers matched expectations. Prior preparation evidence retained. Existing-host runtime validation complete; fresh-host, negative-path, independent lifecycle currency and virtualization capability verification remain outstanding. Prior conditional readiness restrictions retained; no private inventory or incident details published. No infrastructure changes or clean rebuild acceptance. Next logical procedure: AWX-001.4 hardware virtualization verification; develop and publish current customer procedure before execution. The simplified direct-execution policy applies to read-only procedures only.


## 2026-12-07 — AWX-001.4 virtualization verification published

Read-only procedure AWX-001.4 R01 executable commit `fc9cc381c2b5263a4bd5f81bae0d7b621f9c8903`, SHA-256 `E633119B8C0520D09F61ED06183D6FA8C8FD39D708A5562605EB9E3DBD62197D`; AWX-001.4.1 R01 invocation commit `4c9e7ad19838b758278efa5a1a27e9937cce2af2`, SHA-256 `A01DB562B1C793A7483FD80DFC09B7DE8B706BFEBF14E742D7FCD4F590DC9A38`; AWX-001.4.2 R01 customer caller in runbook commit `2395da3e161b995aad70a790eb6b029ad8029392`. Exact content independently retrieved; digests computed from retrieved ASCII script content with known-vector and prior invocation digest checks. Direct execution defaults true in Markdown. Existing active Hyper-V path requires x64, DEP, enabled feature, active hypervisor, running vmms and local Get-VMHost; fresh path requires affirmative processor flags. Other states stop for review. Runtime, fresh-host and negative-path validation pending; no Windows parser executed by publisher. Next: customer runs published caller and returns output for VT-V01–06 review. No infrastructure changes, private evidence publication or clean rebuild acceptance.


## 2026-12-07 — AWX-001.4 existing-host runtime verification

AWX-001.4.2 R01 caller and AWX-001.4.1 R01 invocation reported EXECUTION PASS; AWX-001.4 R01 executable reported PASS. Both immutable source references and reported SHA-256 digests matched the published baseline. Syntax, pre-execution integrity, direct execution and completion markers passed. VT-V01–06 reviewed: prior physical identity confirmation retained; x64 and DEP checks passed; existing active Hyper-V path selected; enabled feature, running management service and local Get-VMHost query verified. Processor capability flags are not independently established under an active hypervisor. Existing-host gate complete, qualified by path limitations; fresh-host, negative-path and guest boot testing remain outstanding. Prior conditional hardware readiness and workload restrictions retained. No private host details published, no infrastructure changes or clean rebuild acceptance. Next: AWX-001.5 Hyper-V installation or verification; configuration changes require explicit authorization.


## 2026-12-07 — AWX-001.5 Hyper-V verification published

Read-only executable AWX-001.5 R01 commit `fdcb7127b46191b16a5b5faeb1842dcab816c3f2`, SHA-256 `EF3F4F704D8E6773A56AF21033F05EF2798804680815F8CD4AB388F013E344C3`; invocation AWX-001.5.1 R01 commit `83db302e687e1877ace092b5874f661787154f2b`, SHA-256 `535B825458CA40B1537D0BC5E989D5709AC36EBB30E8061042967C1380B79D3D`; caller AWX-001.5.2 R01 in runbook commit `4523d32605818563c3015d9245130bf92f1f5d32`. Exact published content independently retrieved; SHA-256 calculated from retrieved ASCII content with known vector and previous invocation digest checks. Read-only caller defaults true. Separate manual fresh-host feature enablement instructions require explicit authorization and separate restart authorization; not executed. Existing-host runtime, fresh-host installation, negative-path and Windows parser validation pending. Next: execute published read-only caller and review HV-V01–06. No infrastructure changes or private evidence publication.


## 2026-12-07 — AWX-001.5 existing-host runtime verification

AWX-001.5.2 R01 caller and AWX-001.5.1 R01 invocation reported EXECUTION PASS; AWX-001.5 R01 executable reported PASS. Both immutable source references and reported SHA-256 digests matched published pins. Syntax, pre-execution integrity, target, shell and elevation checks passed. HV-V01–06 passed for the existing-host path: common servicing restart indicators absent, required Hyper-V components enabled, active hypervisor and running management service verified, required cmdlets discovered and local host, VM and switch queries succeeded. Graphical client also enabled. Fresh-host installation, negative-path tests and actual provisioning operations remain untested; restart indicators are not exhaustive. Prior conditional hardware readiness retained. No private inventory details published or infrastructure changes performed. Next: AWX-001.6 Hyper-V host configuration verification. No clean rebuild acceptance.


## 2026-12-07 — AWX-001.6 host configuration verification published

Read-only executable AWX-001.6 R01 commit `50e930ad1a7c42e362369d2322121c184bf81334`, SHA-256 `41AC5039E7C6902E72C8A116BC7132C6C6F288F2765ED69C417217DB7B325AF7`; invocation AWX-001.6.1 R01 commit `0c9b55f5f872e874631dfbaf26b057afc9c219cf`, SHA-256 `9F8FA0DD926B3DDE6094823112EB8AC73303B1BDFF139E88D9D3D16C54EEF5D4`; caller AWX-001.6.2 R01 in runbook commit `431f9b83bb1f1660b3bef897644eec2b26dfab98`. Exact content independently retrieved; SHA-256 calculated from retrieved ASCII content with known vector and previous invocation digest checks. Direct read-only execution defaults true. Discover default paths, physical disk/partition/volume mapping, external switches/adapters, MAC range and VM adapter inventory, proposed name availability and CPU/RAM capacity. Final placement, network identity and resource approval remain manual gates. Existing external switch required for this gate; absent switch requires separately authorized configuration. Runtime, Windows parser and negative-path validation pending. Next: execute published caller and review HC-V01–07. No infrastructure changes or private evidence publication.


## 2026-12-07 — AWX-001.6 existing-host runtime verification

AWX-001.6.2 R01 caller and AWX-001.6.1 R01 invocation reported EXECUTION PASS; AWX-001.6 R01 executable reported PASS. Both immutable source references and reported SHA-256 digests matched published pins. Syntax, pre-execution integrity, target, shell and elevation checks passed. HC-V01–07 reviewed: default paths exist, MAC range valid, disk/partition/volume mapping and capacity reviewed, external switch and active physical adapter association established, proposed VM name absent and local adapter inventory reviewed. CPU/RAM snapshot supports proposed VM subject to host overhead and prior concurrent workload restrictions. Final storage placement, network identity, LAN-wide uniqueness and resource approval remain pending. No private inventory details published or infrastructure changes performed. Next: AWX-001.7 cumulative independent verification; no clean rebuild acceptance.


## 2026-12-07 — AWX-001.7 cumulative independent verification

Six current customer callers reviewed; twelve standalone scripts retrieved at pinned commits and main, exact content/blob matches and independently recalculated SHA-256 matches (ASCII content, known test vector). All six callers default true; BEGIN identifiers consistent; previously reviewed existing-host runtime evidence retained. No repeat execution. Current status reconciliation: runbook `0e47892901eabe54bba394b2cd4921696574552e`, hardware guide `190dbf3b7a5b0360a06eab225f151e6d16cfedd8`, verification `3daca10b6c947de97d9c5665a928548c0fdaf6e0`, register `4e0909da948f7d83c61c6d904e07cd5cea678d09`, implementation approach `c382dbe2f9fbf19e05bec1a4cad2301663455573`; all independently retrieved exact content; caller code unchanged. CIV-01–08 scoped qualified PASS for formal conditional host acceptance review. Final placement/network/resource approval, LAN uniqueness, fresh-host and negative-path testing, historical disclosure/private archive review outstanding. No clean-rebuild requirement closure, infrastructure changes or private evidence publication. Next AWX-001.8 formal administrator acceptance; not provisioning authorization.


## 2026-12-07 — Customer instructional approach approved

Administrator accepted separation of customer task instructions from internal implementation governance. Customer procedures provide configuration, execution, verification, troubleshooting and continuation instructions; no formal milestone acceptance or documentation administration required of customers. Technical safety and target/configuration confirmation gates retained. Governing approach commit `151cb95fe1bbe0377c635efd37f5dac2c5c2ac17` and documentation framework commit `01057a18d03fd857e4a5ab8eb83e49986bcd09c1` independently retrieved exact content. Next develop and verify customer AWX-001.8 Final host preparation and configuration planning; internal formal acceptance remains pending. No infrastructure changes or AWX-002 authorization.


## 2026-12-07 — AWX-001.8 customer procedure published

Prior checkpoint 56d4202954c99e9b99b1f8b40b537db758780b1d independently retrieved; previous checkpoint content preserved as exact prefix, approved entry present and main matched. Customer AWX-001.8 Final host preparation and configuration planning published in runbook commit `ec0b3cc6ac6637f0a196c45cd19e9558e2275322`; independently retrieved exact content and unchanged PowerShell blocks. Seven instructional sections cover prerequisite interpretation, CPU/RAM budgeting, storage placement, external switch selection, static IP/MAC selection, local configuration notes and continuation gates. No customer formal acceptance or additional script required. Examples generic; final environment-specific values and actual provisioning checks remain pending. Internal AWX-001.8 acceptance pending customer procedure review; no fresh-host or negative-path validation, clean-rebuild closure, infrastructure changes or AWX-002 execution.


## 2026-12-07 — AWX-001.8 architecture and parameter overview

Customer-requested AWX-001.8.0 overview published in runbook commit `ffa8bd3b2f3334f94bd7de0af00d2e43a414e634`; exact content independently retrieved and original runbook preserved after removal of the new insertion. Covers objective, Mermaid architecture, NoCloud files, parameter purpose/destination/acquisition timing, illustrative non-executable YAML and AWX-002–004 boundaries. Pending customer review and internal AWX-001 acceptance. Exact installer schema, boot configuration, Secure Boot and final seed settings remain pending AWX-002/003; no research execution, media acquisition, infrastructure changes or clean-rebuild closure.


## 2026-12-07 — Three-ISO installation architecture approved for documentation

Runbook commit `3c3c1ee14743c7986b7e4e25fc1230f58e8782f5` independently retrieved exact content; existing PowerShell blocks unchanged. AWX-001.8.0 now explains upstream source ISO, reusable customized GRUB boot ISO, per-VM NoCloud seed, illustrative historical creation commands, verification and attachment lifecycle. AWX-002.1–12 planned from-scratch media preparation sequence added. Historical command patterns are illustrative; actual local media bytes, exact tools, release, boot and schema remain unverified. Internal AWX-001 acceptance pending; no AWX-002 execution, downloads, infrastructure changes or clean-rebuild closure.


## 2026-12-07 — AWX-001 internal milestone acceptance

Administrator accepted the expanded customer-facing host preparation and three-ISO architecture documentation. AWX-001 existing-host verification and planning accepted conditionally, retaining hardware readiness and concurrent workload restrictions. Customer follows task instructions without formal acceptance. Final VM resources, paths, unique IP/MAC and network configuration must be confirmed before dependent tasks; no proposed placement or version is approved by this acceptance. Fresh-host and negative-path tests, historical privacy review/private evidence archive and all outstanding clean-rebuild requirements remain open. No infrastructure changes or AWX-002 execution authorized. Runbook acceptance publication `c591c34025ba760640aeb094ef60fcf785a0a63e` independently verified.


## 2026-12-07 — AWX-002.1 instructional procedure complete

Reopened accepted AWX-001.8.0 overview and reused it as authoritative explanation. AWX-002.1 customer procedure published in runbook commit `011bce5f3b3382af220684f88eddf18fa5424942`, independently retrieved exact content. Reading-only step, no customer acceptance form or script. No local media inspection, research execution, downloads, ISO creation or infrastructure changes. Next AWX-002.2 source media selection, acquisition and verification; research/acquisition not yet authorized. Existing open requirements retained.


## 2026-12-08 — Approved PowerShell two-ISO architecture

Administrator approved replacement of the active three-ISO design with the original authenticated Ubuntu Server ISO and a per-VM CIDATA seed generated by Windows IMAPI through PowerShell. Research demonstrated VM creation, Ubuntu installation, installed OS boot, administrative console login, DHCP connectivity and SSH access after a manual password-authentication correction. Fully unattended operation and installer log evidence were not independently established; static networking, initial usable SSH authentication, checkpoint control and media removal require formal implementation verification. No research VM constitutes clean-rebuild acceptance. Git for Windows supplies GnuPG and OpenSSL; no standalone MSYS2, WSL or customized ISO required. Revised AWX-002.1–12 sequence is in [the reconciled runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/ac77851dff2d4000d0fc60dc5278867a23e67897/documentation/installation/AWX-Installation-Runbook.md). Historical identifiers retain their original meaning. Prior host acceptance conditions, open requirements, manual AWX scope and deferred Ansible design remain unchanged. Next AWX-002.2 — Establish installation prerequisites and tools. No infrastructure changes authorized by this documentation step.


## 2026-12-08 — AWX-002.2.1 instructional procedure complete

Administrator approved the software prerequisite explanation, PRE-001–012 (including Authenticode), reuse of compatible verified Git for Windows without unnecessary upgrades, and the instructional scope. Runbook publication commit `72c9e1f21039f3905a37d41ff9aaeffb366d5189` independently retrieved at immutable commit and main; exact content matched, prior runbook preserved as exact prefix, twelve prerequisite identifiers verified. AWX-002.2.1 is reading-only; no scripts, downloads, software installation or infrastructure changes. Exact version pins and capability runtime checks remain pending. Next: AWX-002.2.2 — Verify existing Windows capabilities; develop and review customer procedure before publication and execution. Prior acceptance conditions and open clean-rebuild requirements unchanged.


## 2026-12-08 — AWX-002.2.2 customer procedure published; execution pending

Windows PowerShell 5.1 Desktop x64 retained; later PowerShell compatibility testing deferred until AWX implementation complete. Parameter acquisition documentation and six defensive improvements approved. Implementation R01 published at `b0d2b2f9d61636d36bf270a25877b58b2454cd49`, SHA-256 `F33B5E58B19383F856E895E7E1AA5417E11BD31BA30A381728834A1780A44D4B`. Invocation R01 published at `e67080244f55ce3ca4b0e4e56cf348af51c1eb00`, SHA-256 `9950647F797ECAF21779F2735EBC279A759F79C869F5E4471DE023180968A08A`. Both independently retrieved at immutable commit and main; exact content matched. Runbook with parameter acquisition, verification traceability, pinned caller, expected results and troubleshooting published at `a0c8f4b14af63dd9b1a464b4a60ac4600fa79e56`; independently retrieved at commit and main, prior content preserved as exact prefix. Next: execute published caller on intended Windows host and review actual evidence. Parser and runtime verification pending; no capability acceptance or infrastructure changes claimed. Prior clean-rebuild requirements remain open.


## 2026-12-08 — AWX-002.2.2 execution and access documentation clarified

Administrator requested explicit working directory, temporary file destinations, local permissions and anonymous public GitHub access requirements. Runbook sections B.1–B.3 published at `df2934ecbaa09845b4678f3f275b233f3a2d14af`, including direct TCP diagnostic and non-executing HTTPS retrieval check, proxy/TLS considerations and no GitHub credential requirement. Independently retrieved at immutable commit and main; exact content matched and all previous content preserved. Script pins and caller unchanged. Runtime verification remains pending; next execute published AWX-002.2.2 caller on intended Windows host. No infrastructure changes.


## 2026-12-09 — AWX-002.2.2 R01 accepted

Administrator accepted existing-host runtime evidence from 2026-12-08. All WIN-V01–10 passed; failed 0, not executed 0, COM cleanup PASS. Caller and invocation EXECUTION PASS; implementation PASS; published pins and reported SHA-256 matched, syntax and pre-execution checks passed. Sanitized verification published at `2b100d794dacd919ecb89130cb37e1cc6914c5a8` and independently retrieved at commit and main. One Git candidate detected; authenticity and compatibility pending. Next AWX-002.2.3 conditional acquisition decision, with existing candidate evaluation before any replacement; AWX-002.2.4 conditional installation and AWX-002.2.5 bundled capability verification remain pending. Windows PowerShell 5.1 Desktop x64 retained; later compatibility architecture deferred. No private evidence publication, infrastructure changes or clean-rebuild closure.


## 2026-12-09 — AWX-002.2.3.1 instructional procedure accepted

Administrator accepted capability-based existing Git reuse, version-pinned new acquisition, GIT-R01–09 and GIT-A01–12. Sections A–J published in runbook commit `4dfb21857db71c25352a15420b5175b8f5498bd4`; independently retrieved at commit and main, exact content matched and prior content preserved. Reading-only activity; no scripts, downloads or infrastructure changes. Research versions are references, not minimum requirements. Existing installed-file trust/integrity method and security suitability criteria remain to be designed. Next AWX-002.2.3.2 evaluate existing Git candidate; final reuse contingent on AWX-002.2.5 capability verification. Later PowerShell compatibility deferred; clean-rebuild requirements remain open.


## 2026-12-09 — AWX-002.2.3.2 evaluation approach accepted

Administrator approved five subordinate evaluation activities, GIT-I01–12 inventory design, no execution of unverified Git utilities during initial inventory, and incremental documentation publication. Internal design published at `0d69f773ced277626bc5e3ad14b5fe54971be62c` (documentation/architecture/AWX-Git-Installation-Evaluation-Design.md); customer overview published at `46764f00c0ae8cfe11f4d1c8db85bdd5506ab900`. Both independently retrieved at immutable commits and main, exact content matched; previous runbook preserved. Detailed trust/reference extraction, dependency scope and security criteria remain pending. Next AWX-002.2.3.2.1 develop detailed customer procedure and commented scripts for review before publication. No scripts executed or developed, software acquired or infrastructure changed. No clean-rebuild closure.


## 2026-12-09 — Simplified Git readiness design accepted

Administrator approved replacing five subordinate evaluation procedures with one AWX-002.2.3.2 readiness check returning READY, UPGRADE REQUIRED, INSTALLATION REQUIRED or VERIFICATION FAILED. No JSON report, additional storage or AWX-002.3 reordering. Existing trust and acquisition requirements retained; final AWX-002.2.5 verification retained. Internal design `f1b110639368658e838f5756e4ca064f049b89c1`; reconciled runbook `3bb7d7e9d2a1a7487d1e9c227126d11bde462d94`; both independently retrieved at immutable commit and main with exact matches. Superseded approach preserved in Git history and internal design. Next develop practical trust and release suitability criteria and simplified implementation/invocation/caller for review. No executable scripts published or executed; no infrastructure changes or clean-rebuild closure.


## 2026-12-09 — Minimum Git release accepted

Administrator accepted Git for Windows 2.56.1.2 minimum for manual AWX. Design commit `9077ef188ebc33b6d749755b492e856da1ae11b2`, runbook commit `e21a0bb18c4dc9bd7832c4d416029f8bdcab627a`; independently retrieved at immutable commits and main, exact matches. Earlier releases require upgrade by project policy; equal/later releases require remaining verification. Existing trust mechanism and executable readiness script remain pending. No software execution or infrastructure changes.


## 2026-12-09 — Git readiness R01 preparation delivery

Implementation review draft published at `f018a214907ab500aa3f4247ed95b2ede615b8eb`, SHA256 E3CAA9398095E1A27141061D3E343EFC261A0A64373FF4B48EA1830D7F685B38. Preparation-only invocation published at `54733e9777a50d9c631202a7e34e1b77f28254ca`, SHA256 F047E600F84398897D8E4969813FAB2824BA29D2C71B8649617E1D2185F7064E. Both publication contents independently compared. Runbook preparation caller and instructions published at `bd86e55b50175ff57e9c59d178cb469c4d0468ac`, independently retrieved at immutable commit and main with exact matches and prior content preserved. ExecutionApproved false; invocation explicitly blocks implementation execution. Next validate preparation on Windows host, then complete trust and capability criteria and release executable revision. No runtime evidence, readiness acceptance, software installation or infrastructure changes.


## 2026-12-09 — AWX-002.2.3.2 R01 preparation accepted

Administrator accepted preparation validation (15/15 evidence review checks passed). Sanitized verification evidence published at `ae01317329394eb4d82e20937d97df9b30e29a92`, independently retrieved at immutable commit and main with exact content matches. Both caller and invocation PREPARATION PASS; implementation not executed. Next: complete executable readiness implementation R02, including installed trust and required capability checks, then publish pinned invocation and caller and validate runtime. No Git readiness or clean rebuild acceptance. No infrastructure changes.


## 2026-12-09 — Single-script Git readiness consolidation

User directed consolidation into one GitHub-hosted implementation with automatic pinned download, SHA256, syntax validation and execution in one inline runbook block. R02 source published at `50afa38cb2989fe1ea512c9d64814e8c6f648871`; exact publication comparison passed. Runbook retired the separate R01 preparation procedure at `aed79c22b0d72f17370c0c9704dd381d9bac3115`; immutable and main content verified. Historical R01 scripts and accepted evidence retained. R02 is incomplete and not customer execution approved; trust, security suitability, functional checks and confirmed absence handling remain open. Final executable block pending. No software or infrastructure changes.


## 2026-12-09 — Simplified Git readiness R02 executable procedure

User approved practical prerequisite checks assuming administrator-trusted existing software; independent installed-file auditing and vulnerability evaluation deferred. Installer authentication retained. R02 implementation commit `88bdf6cf06d664e37193c75afa9ecca87cc78440`, SHA256 72150FCE8F266E3CA5FFD11D93A5743E87BC10EDB474351675531E44C984653B; runbook single-action execution block commit `72f2322112d9013b6285d37502b764afefe741d2`. Exact publication comparison passed. Functional checks include utility startup, SHA512 crypt output format and path conversion; full signature verification later. Runtime and negative-path validation pending. No software or infrastructure changes.


## 2026-12-09 — R02 syntax correction

First Windows execution attempt passed download and SHA256 but parser rejected malformed regex expressions; implementation did not execute. Corrected two replacement-string corruption sites, preserving remaining source. Corrected commit `9c376380d9b4927431416f4a68b2570819e9adfa`, SHA256 F35282BA34F6007486B24469B1C046AAD9855C2C1467107624C9A79CA8368C32; runbook pin update `b1d7bab495636d14a3656b9a85d64bb4beacd737`. Exact publication verification passed. Windows parser and runtime retest pending. No infrastructure changes.


## 2026-12-09 — AWX-002.2.3.2 R02 accepted

User accepted successful corrected R02 execution. Installed version 2.56.1.2 equals minimum; GIT-V01–06 PASS, GIT-V07 READY. Sanitized runtime evidence published at `518b9cdea0813b3d1c48cafbaed073973d59d6d0` and independently verified against immutable and main content. Corrected script `9c376380d9b4927431416f4a68b2570819e9adfa`. Prior syntax failure retained in history. No installation or upgrade required on demonstrated host. Skip AWX-002.2.3.3–.5; next AWX-002.2.3.6, then skip conditional AWX-002.2.4 and proceed to AWX-002.2.5. Alternative branches, independent customer-host validation and later signature verification remain open. No infrastructure changes or clean rebuild closure.


## 2026-12-09 — AWX-002.2 consolidated completion (existing-installation path)

User authorized publication of consolidated completion. Runbook de59e48cf8d696b57c698708b59ebb80ec15e08e; verification 299b19a1c4ad54d48439c15aa07f442d7655da66; both exact immutable/main comparisons passed. AWX-002.2.3.6, .2.5 and .2.6 satisfied by accepted Windows and Git readiness evidence; no repeated execution. Conditional acquisition and installation skipped on demonstrated host, not completed for other customers. Independent customer-host and alternative branch validation remain open. Next AWX-002.3 — Establish the installation directory structure. No infrastructure changes or clean rebuild closure.


## 2026-12-09 — AWX-002.3 R01 execution delivery

User approved interactive inputs, automatic discovery where appropriate, documented input acquisition, reusable non-sensitive JSON, parameter support and confirmation. Implementation cd873813fa7455ee33ac16af383b41522a754156, SHA256 B0B3A326C20D40628066DD675B2354ADB82A461731227ED0F1DDEC01BB731243; runbook 65e89007d715654c1d143788a5998ed149815a28. Exact immutable/main comparisons passed. Windows parser/runtime validation pending; execute published inline block and review evidence. No infrastructure changes performed by publication.


## 2026-12-09 — AWX-002.3 R01 accepted

User accepted interactive directory creation: 9/9 PASS, configuration PASS, final PASS. Sanitized evidence 91ae04b28edde571be9d1b045bc1cc469fda6873, exact immutable/main comparison passed. Reuse validated local InstallationConfiguration.json. Negative paths and independent customer-host validation remain open. Next AWX-002.4 — Acquire and authenticate Ubuntu release trust artifacts. No VM creation or clean rebuild closure.


## 2026-12-09 — AWX-002.3 R02 delivery

User approved ENV-001–012 and requested clean-directory retest. R01 acceptance retained historically. R02 8c84c735218ff05fc6f408694326521c1a00d29b, SHA256 E78C6AC8FA5F045767172AD707F5C1D4793BFBF2C59581309DA62AD1439976C6; runbook 7b9af7ca83608f9e40f72ccf0276a7d14024834d. Exact immutable/main comparisons passed. R02 adds verified Process/User configuration pointer, explicit switching confirmation and scope reporting. Windows execution and fresh-shell persistence pending. Subsequent recovery implementation deferred to AWX-002.4; no infrastructure changes by publication.


## 2026-12-09 — AWX-002.3 R02 accepted and cleanup lifecycle approved

User accepted demonstrated R02 runtime and fresh-shell persistence; sanitized evidence dbfe5254feec18417478fa80347b8cb2d0a63989; runbook ENV-013–020 update 9bc439ed4ceddeef7dd1e1e96578078d232c772e. Exact immutable/main comparisons passed. R01 retained; no R02 revision or retest required. Final cleanup implementation deferred until installation closure; preserve all artifacts. Full reboot and recovery branches remain open. Next AWX-002.4 — Acquire and authenticate Ubuntu release trust artifacts. No infrastructure changes by publication.


## 2026-12-09 — AWX-002.4 R01 delivery

Implementation b43a76c5a7c1e82e5b2e6e01ea7eda34f9eaa0eb, SHA256 CEAEF795CDD5B68B97CCBCEDEE6F69B1F1F4338B0053F1B5A93E0211E4B3C33E; runbook c244b42d2e346fc7d28637847f65cf9301f486db. Exact immutable/main comparisons passed. Windows syntax/runtime and recovery tests pending. No ISO acquisition or infrastructure changes by publication. Next execute pinned runbook block and review TRUST-V01–12.


## 2026-12-09 — AWX-002.4 R01 correction

First runtime attempt TRUST-V01–03 PASS, acquisition authorized, pointer guard FAILED before downloads. Source review identified registry loop reusing environment variable name; renamed registry loop variable only. Corrected implementation 35a073a82873439a436cddf1886bde230e8fb737, SHA256 52A8093EFF372DC2E35F669DDA18B7C7EE0E230744C157DAAE6989196D29FD82; runbook e5377a231c6410780ea9625f848c705995a877a6. Exact immutable/main comparisons passed. Retest pending; no trust authentication or acceptance yet.


## 2026-12-09 — AWX-002.4 R01 accepted

User authorized publication of successful corrected runtime evidence. TRUST-V01–12 PASS; script integrity and syntax PASS; approved signing fingerprint and authenticated ISO checksum match research. Sanitized evidence 82d27fb5952fc3b9f4980f50b7802dc11f1f9773; runbook e929333b754d0b54f90c7f2436ff57ad7e8cdeda; corrected implementation 35a073a82873439a436cddf1886bde230e8fb737 unchanged and verified against main. Exact immutable/main documentation comparisons passed. Recovery and negative paths remain open; raw JSON not independently inspected. Next AWX-002.5 — Download and verify original Ubuntu ISO, independently reauthenticate trust artifacts. No ISO download or infrastructure changes by publication.


## 2026-12-09 — AWX-002.5 R01 delivery

Implementation 504f064f222f738a869b992eca6c462c8b903b32, SHA256 3FC04823E8D3820DD7DF56E1172FFC1E6C68D776EE0EFB7B9A1409F687BDCF27; runbook fd37752c14ae10df1504e11f3835d61390490efd. Exact immutable/main comparisons passed. Windows syntax/runtime and recovery tests pending. No ISO acquisition or infrastructure changes by publication. Next execute pinned block and review ISO-V01–15.


## 2026-12-09 — AWX-002.5 R01 lock constructor correction

Initial execution integrity/syntax and ISO-V01–03 PASS; lock creation failed because File.Open has no six-argument overload. Corrected to FileStream constructor preserving exclusive access and DeleteOnClose. Implementation c7539dc963dff4d00c0847a33a65d484259ba541, SHA256 1B5D4EB343840F65B25AB5224D753DE29CEBC0C2D20F1EB3D31797A39369208E; runbook 01869733d0b3019a926253a9b0a10092a6901596. Exact immutable/main comparisons passed. No ISO download observed; retest pending.


## 2026-12-09 — AWX-002.5 R01 accepted

Administrator formally accepted corrected runtime: script integrity and syntax PASS; ISO-V01–15 all PASS; acquisition explicitly authorized; mode Downloaded; final size 4080486400 bytes. Implementation `c7539dc963dff4d00c0847a33a65d484259ba541`, SHA256 `1B5D4EB343840F65B25AB5224D753DE29CEBC0C2D20F1EB3D31797A39369208E`. Initial lock overload failure retained in prior checkpoint. Approved signing fingerprint 843938DF228D22F7B3742BC0D94AA3F0EFE21092; authenticated and permanent ISO SHA256 both 97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8. Process/User pointers agreed; machine scope unchanged. Final END marker PASS. Local paths, host identity and capacity omitted. Raw JSON not independently inspected; reuse, resume, replacement, negative paths and independent customer-host testing remain open. No VM creation or clean rebuild closure. Next AWX-002.6 — Collect and validate machine-specific parameters; design review only, execution not authorized.


## 2026-12-09 — Approved AWX-002.6–12 consolidation

Administrator approved one PowerShell implementation and one customer-facing execution procedure for AWX-002.6 through AWX-002.12. Retain all seven identifiers as internal phases with individual verification and traceability. Preserve accepted AWX-002.1–5 and executable scripts. The consolidated procedure prepares machine configuration, password hash, user-data, meta-data, Windows IMAPI CIDATA seed ISO and installation readiness evidence; original authenticated ISO remains unchanged. No VM creation, VHDX creation, host networking changes, Ubuntu installation or Ansible implementation. Detailed design begins with CON-D01 (scope and architecture); parameter register, schema, security, artifact generation, verification and recovery design remain pending. No consolidated script released or executed; explicit execution authorization required. Existing acceptance qualifications and open rebuild requirements remain unchanged.


## 2026-12-09 — CON-D01 R01 accepted

Administrator formally accepted consolidated scope and architecture CON-ARCH-001–020 subject to outstanding detailed design decisions. Governing design publication f9b9198b27b436d479a04c8a692fbdd66eca011c. History publication d6a7349849d3c536fd495b73ab3e89723f30095f. Next CON-D02 — complete machine-specific parameter register, reviewing accepted AWX-002.3 R02 schema, directories and prior architecture. CON-D03–08 detailed design pending; no script development, execution, VM creation or infrastructure changes authorized. Existing acceptance qualifications and open rebuild requirements unchanged.


## 2026-12-09 — Simplified consolidated AWX-002.6–12 development

Administrator approved simplifying the remaining work to three activities: design (required inputs, configuration format, processing and expected results), development (one extensively commented PowerShell script and one customer-facing procedure), and verification (review, publication, independent verification and separately authorized execution). This supersedes the CON-D02–11 development sequence; the unaccepted 122-parameter proposal is discarded. Preserve accepted CON-D01 architecture where applicable, AWX-002.1–5 scripts, existing Seed directory and all seven internal AWX-002.6–12 identifiers. Discover reliable values, request only necessary customer inputs, use documented defaults, retain essential security, validation and safe failure handling. Defer advanced automation and lifecycle management to Ansible. Next: review one practical consolidated design. No script development or execution, VM/VHDX creation or infrastructure changes authorized by this checkpoint. Prior runtime qualifications and open rebuild requirements remain unchanged.


## AWX-002.6–12 R01 development test checkpoint

Published candidate 22de98f4708e4b26c6a32ddf705619ab8dfc9618; SHA256 427C98DC62E8B9060F4C3AB14EAF52C6D2EDA75E87EE7CFBDB8EF06676BE0661. Immutable and main content matched. Windows syntax/runtime and installer schema pending; expected final status REVIEW_REQUIRED. Run the pinned block in the runbook and review sanitized output. Earlier malformed publication a44a35af43be9ab10c4463dddfab275f4c0ae00e superseded; do not execute it. No VM creation authorized.


### AWX-002.6–12 R02 — Current development retest

Supersedes R01 execution pin. R01 reached AWX-002.6 PASS, then AWX-002.7 FAIL; exact cause not established. R02 removes minimum password length and retries empty, mismatched and unsupported password input, numeric/choice input, IPv4 syntax, DNS syntax, switch, identity and regional syntax. Cross-field, path, MAC and SSH key errors may still terminate; full retry coverage remains open. Password transport remains printable ASCII, maximum 256 characters. Network defaults are discovered where available. No VM creation. Runtime and installer schema verification pending; expected final status REVIEW_REQUIRED.

Script commit: `edb91a314145fba61c7f74d53369dfc9db230b5b`; SHA256: `22DCAD387A686F40371B4518E0585CEAAC8133DA47635FAA485C876343F1163C`.


### AWX-002.6–12 R02 — observed execution, 2026-12-09

Customer-provided console evidence: AWX-002.6 through AWX-002.11 PASS; AWX-002.12 REVIEW_REQUIRED (installer schema pending). Invalid processor input rejected and reprompted successfully; selected interface and gateway/DNS defaults displayed; lowercase confirmation accepted; password hashing and recomputation succeeded; user-data structural round-trip, meta-data, IMAPI seed creation and mounted label/root names/bytes checks passed. R01 failures retained: empty IPv4 terminated; later password phase failed with exact cause unconfirmed. No credentials, network identifiers or raw configuration published. Local artifacts not independently inspected. Full retry coverage, negative tests, reuse/replacement, independent host and actual installer validation remain open. User accepted proceeding to AWX-002.12 schema validation. No VM creation authorized; AWX-003 blocked pending readiness.


### 2026-12-09 — Research closure and installation candidates

User approved research closure and actual installer acceptance at AWX-003. Research conclusion 8108db7877cfe43f8e9a86d5de7a23cafe53051a. Preparation R03 31e38b1a12924eb0ff7d5f0a33c305ccb8f11b1e SHA256 206152A846E979C961AA9AF110726623020BA993406B420D5B9119482B01CD1E; VM creation R01 27bc971f8fb3e61ff9b1d0a2677db2aab0e5fe5d SHA256 C6911B2137ACE747AA4261D2607FE1A2EA1BB964047EDD87FB2AFCDBEF16683A; runbook fe8c9015bd40cd6ffd627e6aa75ad3906d37e728. All immutable/main content verified. Next execute R03 then AWX-003 only after readiness. No VM created by assistant. R03 retains incomplete retry coverage; both candidates require Windows runtime testing. Post-install checks manual; no clean rebuild acceptance. Research POC login and SSH observed historically, no formal unattended certification.


### 2026-12-09 — Password transport defect and restart

R03 observed all preparation phases PASS; AWX-003 R01 reached Ubuntu 24.04.5 console with expected hostname after manual autoinstall authorization, but console authentication failed. Public fixed-salt diagnostic demonstrated CRLF/LF divergence; Linux OpenSSL independently reproduced both exact hashes. R04 explicitly sets LF in both password operations and adds known-answer gate. Corrected authentication not yet demonstrated. User authorized failed test VM recreation; reset candidate archives OS disk rather than deleting it, verifies identity/configuration/off state and single disk, requires explicit confirmation. No VM changes executed by assistant. Published reset a548d158ddc2959b571aaa67c144f62265c6894b, R04 4538c0a374ba3151fe39aeb5fd1cda76c355adf1, AWX-003 R02 fc11011efd1f7df33ef9c352bad221074553aa98, runbook 1e6775854605bac47f31e5d7eef9aef9bd286bb9; immutable/main verified. Next shut down failed VM, execute reset, R04, then AWX-003 R02. Runtime tests pending; no clean rebuild acceptance. Prior R03/R01 superseded. No private identifiers or credentials included in this update.


### Superseding reset procedure — permanent removal

User elected permanent removal of failed disposable VM and OS disk, not archiving. Reset R02 bbb85349fe19b483a2e1a0d4a9eb46f3a6022d62, SHA256 13F71EFF546A2C723A7ED4323B9C4AEC09607CD0AF0AFC5872AA4EBD509E311E, supersedes Reset R01 only. Shut down VM first; verify displayed disk path; type DELETE followed by configured VM name. Preserves installation configuration and verification records; removes VM registration, verified OS disk and empty VM directory only. Stop on partial failure or nonempty directory; do not rerun blindly. R04 preparation and AWX-003 R02 unchanged. Runtime testing pending.


### Reset R03 — resume after empty directory failure

Reset R02 removed VM registration and OS disk; read-only diagnostic confirmed database disk absent and only two nested empty directories remained. R03 supports resuming when both VM and OS disk are absent; refuses an orphan OS disk, files and reparse points. Removes empty directories bottom-up, preserves configuration and invalidates readiness. Requires DELETE followed by VM name. Supersedes Reset R02. Runtime verification pending. Commit 29dda396d557019b656c03181d6795444d29c73e; SHA256 FE5ED806BB16A9FC44ADECE7733822050E7021E6FE8A7F101C6F200943B59620.


### Reset R03 runtime verification — PASS

Observed customer execution: script integrity and syntax PASS, explicit DELETE confirmation, RESET PASS. Following R02 partial removal, R03 completed residual empty-directory cleanup and readiness invalidation according to its success path. Saved configuration retained. This validates the observed resume path, not every reset branch; raw local files not independently inspected. Next execute AWX-002.6–12 R04 from the runbook, require known-answer test and READY_FOR_INSTALLATION before AWX-003 R02. No private paths or credentials published.


### Active runbook consolidation

Customer requested removal of superseded executable procedures. Runbook b5533b525b96ce910bf3bc462fde22a6818ff08e contains one current invocation each for preparation R04, VM creation R02 and optional reset R03, with top navigation. Superseded procedures preserved in implementation history 48d8153c1bb9f51bd8cc4081727155800148ec75. Earlier prerequisites preserved; no script bytes changed. Next execute AWX-002.6–12 R04 — Prepare installation artifacts; reset already passed. Runtime qualifications unchanged.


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

## 2026-12-10 — CLIENT-001–013 and Windows prerequisite continuation

Approved client-facing agreements published in Implementation Approach commit fc165556db6488bfb3e54be58bfb6e909dbc3f34; deferred handover updated cc2d57ae10adfcee2ae5e6ff330ec5cda490c837. Runbook entry, sequence gates and AWX-001.2/001.3 selected wording generalized in 42e1571b78ae01431783039b261ccaa10461a215. This is incremental reconciliation, not a complete audit of all later procedures or scripts.

AWX-001.2 R07 executable fa37bb678ca4fa9342342faea418a23ccbdcc7c2 SHA256 B16EE71E4C67D15D4C9F7B60CBD39E3CB363A65F72A7DDF82F5C74C1B22EC3EC; invocation R06 5be77c4de56fe836ac6fefd2f59b3fc81c08a988 SHA256 82E6DF91741B3AA45989B1E87B54823ECD80E555E5789583E9384FCF2A3DED26; caller R06. Administrator supplied sanitized disposition: existing Windows 11 Pro x64 Hyper-V host, integrity and syntax PASS, lifecycle lookup PASS, online configured-service scan zero blocking and advisory updates, published build comparison PASS, 10/10 checks PASS, HOST READINESS PASS. R06 earlier demonstrated outstanding update detection and host confirmation review. R07 classification and corrective-action branch, fresh host, Enterprise, unsupported release, service outage and independent client host remain untested. No universal compatibility or clean rebuild acceptance claimed. All 28 rebuild requirements retained. Superseded script cleanup requires dependency review; not performed in this checkpoint.

Next: AWX-001.3 client-facing procedure review and execution on intended host; reconcile remaining customer-facing wording incrementally before each affected procedure. Ubuntu preparation R08 and VM creation R06 remain published; actual Ubuntu installation completion not established here. No infrastructure changes by assistant. Manual local AWX only; Ansible and AWS work deferred.

## 2026-12-11 — AWX-001.3 customer readiness correction

Operator supplied R04 inventory execution PASS, not readiness PASS. Reported disk/volume and display health OK; recent corrected hardware warnings and unexpected-shutdown records require investigation. No root cause established. Approved correction under CLIENT-008–010 before AWX-001.4. R05 executable 20867b9719e208d1541e9580e16e2ce594eb338f SHA256 EFE60C48F50BF91611EA63C636317204A76AB1D618DEC3DEBE33E2FF13E26D0B; R05 invocation a7be385801cdc5563ec97ab577ead3d7917cc82c SHA256 C6DC8EB8BCA031279D707A0A31D0E80C0D86ADCA5673A7929DFEF892D0508F54; runbook caller R07 commit 7805740b43eedf4c726d7bbc3cdfa06afd9cb7cd. Immutable/main content and pin references checked. Six primary checks and two derived gates; HW-H05 now verifies usable capacity inventory, actual workload sizing remains mandatory at AWX-001.8. HostConfirmed and EventsResolved default false; latter is explicit customer evidence after investigation, not automated diagnosis. Review new events before proceeding. No log clearing, maintenance or configuration changes. Windows parser/runtime and negative/fresh-host paths pending; old revisions retained. Next: run published caller R07, investigate unresolved event findings, require HOST READINESS PASS before AWX-001.4. No infrastructure changes by assistant.


## 2026-12-13 — Conditional reference workstation continuation approved

Administrator approved HW-CONT-001–006, published in [Implementation Approach](https://github.com/jshealysh/secureheadway-infrastructure/blob/39613777e3275c4059aede9bc4f241b475827a04/documentation/SecureHeadway-Ansible-AWX-Implementation-Approach.md); immutable and main source text independently retrieved and matched. Reference workstation only: AWX-001.3 remains REVIEW REQUIRED (HW-H06–08); conditional continuation is authorized, not hardware readiness PASS. Unresolved hardware investigation remains separate. Latest reported short post-boot observation had no matching hardware or unexpected shutdown events; long-term stability and root cause not established. Suspend infrastructure execution if significant hardware errors, unexpected shutdowns, cooling abnormalities or instability recur. Customer readiness gates and scripts unchanged; do not assert EventsResolved without supporting evidence. No new hardware readiness execution or infrastructure changes. Next: reconcile AWX-001.4–002.5 prior evidence and current runbook, then review guarded reset compatibility with R08 layout before separately authorized reset and published R08/R06 installation test. AWX-004 and Ansible/AWS remain deferred. No private host details or raw evidence published.


## 2026-12-13 — AWX-003V R03 reference verification checkpoint

- AWX-002.6–12 R08 preparation and AWX-003 R06 installation completed on the reference VM. R02 running verification observed 29 PASS, 0 FAIL, 0 unresolved after console-verified SSH host trust remediation. Powered-off test observed 12 PASS, 0 FAIL, 17 unresolved. R02 dependent-count display defect remains historical; no installation failure established.
- R03 script commit `ce5d82d929cf8b29b326c1d7a175a50c8061d83f`, SHA256 `81B89A1BD8F13B62B04C8152793CDCACD3AE48D0CDA6B88C0EF7355F0198613F`; runbook commit `27651b24173b66f8fe3c1a2d85c140cb60c01206`. Both read back from main and immutable commits. R03 fixes dependent counting and classifies SSH failures without bypassing trust. Runtime acceptance pending, particularly native SSH diagnostic capture. DHCP/key paths untested.
- Next activity: run pinned R03 on existing running reference VM; expect 29 PASS, no unresolved or misleading dependent count. No reset/reinstall required. AWX-004 remains pending final verifier acceptance. HW-CONT-001–006 remain in force; no hardware readiness certification implied.


## 2026-12-13 — AWX-003V R03 reference running verification PASS

Operator supplied complete R03 console output: VM-V01–13 PASS, OS-V01–16 PASS, 29 passed, zero failed or unresolved, final PASS. No erroneous dependent-count message. Static IPv4/password reference path verified; restart customer-confirmed. R03 new SSH failure classification and powered-off branch not independently retested; DHCP/key paths untested. Local JSON content not independently inspected. AWX-003 reference running verification complete; next review AWX-004 database storage procedure before execution. HW-CONT-001–006 remain applicable; no hardware readiness certification. No infrastructure changes by assistant.


## 2026-12-13 — R04 SSH trust improvement

Approved revised SSH-TRUST-001–012; R04 script f34506a9c72f1205da2de244f01f9dcaf1a7aa6d SHA256 9588673714A864205F5028B47CCDA41C754429DA3E8217A07648A6E6095A1F37. Normal first use/recreation uses explicitly authorized scoped trust; unexpected same-ID changes require independent fingerprint verification. R03 29/29 reference PASS retained. R04 runtime pending; AWX-004 deferred. No infrastructure changes.


## 2026-12-13 — R05 native SSH trust correction

R04 runtime: 13 host checks PASS, 16 guest checks blocked. D01 TCP 22 reachable; Windows ssh-keyscan failed unsupported sntrup761x25519-sha512@openssh.com KEX, exit 1. D02 native ssh supports Curve25519, R03 previously connected. Authorized R05 removes keyscan; first use native ask, existing strict yes, scoped trust retained. Unexpected change stops; controlled replacement not automated in R05. Native diagnostics visible, JSON exit code. Script 33b141308c2a209cfc737a9992f7a74d4db7e6d7 SHA256 A4FD4AEF9800AE81CFB43BA2E166B1CECE2E428486E5E4AA657E06EB64D4A518. Runtime pending, AWX-004 deferred. No infrastructure changes.


## 2026-12-14 — SSH key usability scope
R05 first-use password verification 29 PASS. R08 key path missing caused preparation failure; user approved SSH-KEY-R01–R12 and suspended key test. Published candidate R09 preparation dfaca783f74515d96dc066ac40c75cfb0c34e8ba, R07 installer 2f25636155d168d6667485c80b007e440249c5b4 (readiness revision compatibility), R06 verifier bcd72b9d87cc7e6f89230acc94ed8f2ba87f4b9d. Pending source review, SHA256 pins, Windows syntax and runtime verification. AWX-004 deferred. No infrastructure changes.


## 2026-12-14 — SSH key reference test invocation publication
Runbook dabeb37f2f28346d32d35a995af0465e45edc29c contains SHA256-pinned invocation instructions for:
- AWX-002.6-12-R09.ps1 | 34d96792bbc775d4afbfa7cf41b668d5d43b82cd | EC07B3109F78FE0769113CF988A2F3B18B4C4B887D3567EB9FB1256B48A83DCC
- AWX-003-R07.ps1 | 2f25636155d168d6667485c80b007e440249c5b4 | 0F6F2F3D5C4EF3D6A1862163FB4B77566BE3B30FEAC28DE5A46BC3CE13B56F61
- AWX-003V-R06.ps1 | bcd72b9d87cc7e6f89230acc94ed8f2ba87f4b9d | 4CEA93F41A0444FF1BC23A553E2C4637E4F687614F17412759E8403ED5D9AC08
Immutable and main source content matched; SHA256 known-answer check passed. Runbook readback matched. Windows syntax checked by wrapper on target; runtime acceptance pending. Start R09 after completed reset; R07 install; R06 verify. AWX-004 remains deferred.


## 2026-12-14 — Guarded automated completion reference test
R09 key generation passed; R06 verification stopped at VM-V13 (one ISO attached). AWX-003C R01 published at 7787028358fed7c44c753365f3eb491976492347, SHA256 C0908149A846E158BF1D55A076BE03B9CDF965799CE96854CF2EB45CEE674782; runbook 240e8387607d12d9155dc10e93acf92b91b37cce. Source and runbook readback verified. Single installer completion confirmation retained; automatic detection deferred. Runtime pending. Existing VM can be completed without reset. AWX-004 blocked pending verification.


## 2026-12-14 — SSH key reference installation verified
AWX-003V R06: 29 PASS, 0 failed, 0 unresolved following AWX-003C R01 recovery. Sanitized evidence commit 1f5f03449b00e1e1f990687691c9dabedda5b25a. Reference VM installation verified; R02 completion correction still requires pinned invocation and runtime test. AWX-004 not executed. No claim of full negative-path coverage.

## 2026-12-25 — Permanent installation AWX-004 R01 publication

User reported completion of the SSH client-access workflow after the clean reset and permanent Ubuntu installation, and approved Section 7 with a 100 GiB database disk. The local AWX-003V R06 PASS evidence is a mandatory controller prerequisite; no new raw customer verification output is published here.

- [AWX-004 guide](installation/AWX-Database-Storage-Configuration-Guide.md) and [Section 7](installation/AWX-Installation-Runbook.md#7-configure-dedicated-database-storage-awx-004) published. Runbook commit d0740cdb5a5cd1d4f07540cb6213a80e09abf60d; guide commit 79130d7276c0d07446ed7a16173e0e97b8aa8fac.
- AWX-004-R01.ps1 | b458835affe78a9eb6b02e443964ac95071f4551 | 9B579A199798332C0DB45A002B1B8E01441B78776352E0AF4BDB25C471A1E6BD
- AWX-004-Guest-R01.sh | d706254fb73ebdb5185e360658f1e7affe974481 | 336A46F2BD6D7335AAF67CB4B4ADA9CED2132704E87CAADAADF013925C207741
- Development verification: Bash and embedded Python syntax PASS, 13 synthetic non-destructive guard fixtures PASS, root delivery wrapper SHA-256 positive/negative fixture PASS. Windows PowerShell syntax and real Hyper-V/Ubuntu attachment, partition, format, mount, and restart verification remain PENDING. Fixture coverage is not destructive-operation runtime acceptance.
- Next: execute AWX-004.1 only, review the recorded capacity and read-only evidence, then validate each succeeding step separately. Do not execute destructive steps against the research VM or existing disks. No host or guest changes were executed by the assistant. Permanent PV capacity remains pending later milestone approval. AWX-005 onward remains deferred until AWX-004 passes.

## 2026-12-25 — AWX-004 R02 swap column correction

R01 Step 1 runtime: PowerShell syntax and integrity, Hyper-V identity, recorded 100 GiB capacity, native SSH and sudo access passed. The guest swap guard stopped before disk creation. Local diagnostics confirmed an OS-only 80 GiB disk and a regular /swap.img swap entry; the R01 swapon option returned extra columns. R02 uses the documented --show=NAME,TYPE option and retains the OS-root backing, regular-file, mount, device identity and all destructive-operation guards. No swap or fstab changes requested. 19 synthetic fixtures passed. R02 sources and guide pins published; runtime acceptance pending. Next: retry Step 1 only; no VM reset. Do not mix prior completed R01 step evidence with R02.

- AWX-004-R02.ps1 | 0127d1c1bc90fc937bed902ee1b5960e3759ba05 | F1BA3252FB65A9F43C7E24F931B8FB9C3E60420141A2F988F725C757F99538A3
- AWX-004-Guest-R02.sh | 23e4a3245565dd4d8f32f2603b9bc54c6c9e34c3 | 9AA9BF0EDE2272F22A0DFE2C903C71015405D3AF3036432055029D5E2BE25223

## 2026-12-25 — AWX-004 R02 permanent reference storage PASS

Operator reported final Step 7 PASS, following successful steps 1–4 and 6; Step 5 inferred from the contiguous controller records and later success. Dedicated 100 GiB dynamic VHDX, GPT, ext4 and UUID-based /var/lib/awx-postgresql automatic mount verified after normal restart. Candidate fstab validation reported zero errors and one existing swap-file warning. No independent local JSON inspection or full negative-path runtime coverage. Sanitized [verification evidence](../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-004-r02-permanent-reference-storage-verification), commit b0b707df35af3b61b32c5c10f61bd146269c7049. R02 executable sources and pins unchanged. Next: AWX-005 — Prepare Ubuntu for Kubernetes; design and execution procedure review. No K3s, PostgreSQL or AWX deployment authorized by this storage checkpoint.

## 2026-12-25 — AWX-005 R01 approved publication

Section 8 and supporting implementation approach approved by the user. The permanent reference installation has reported AWX-004 R02 Step 7 PASS. AWX-005 reuses the approved historical settings: disable only verified OS-backed swap, preserve the swap file and fstab backup, persist overlay and br_netfilter, set net.ipv4.ip_forward=1 and net.bridge.bridge-nf-call-iptables=1, then verify after a normal restart. No firewall, disk, K3s installation or AWX application changes are in scope.

- [Section 8](installation/AWX-Installation-Runbook.md#8-prepare-ubuntu-for-kubernetes-awx-005) | 1220a5f676d560c953eecf49702ab4b98bbd8a75
- [AWX Kubernetes Preparation Guide](installation/AWX-Kubernetes-Preparation-Guide.md) | efd7e051ba340c372320e95a841aede604eecfbf
- AWX-005-R01.ps1 | a471da0346e90c749a428fe78a0d1c0a9bc99afa | 09A00C306BC06E13792C2264562DF0F18F251D4086B3C055DB791D44D4A9BBBB
- AWX-005-Guest-R01.sh | 0adf896119cc7e04d814437c8ce949047791f9b0 | ADA5852A2012C21C490E46B53BAF62D440B02BE06E7AACC3084265787D93B1B3
- Development verification: Bash syntax and embedded Python compilation PASS; isolated swap allowlist, unexpected source, duplicate entry, symlink, fstab preservation and backup, no-overwrite and tamper fixtures PASS; compressed transport round-trip and wrapper valid/invalid digest fixtures PASS. Controller static consistency checked; Windows PowerShell syntax and live Hyper-V/Ubuntu execution PENDING. Immutable and main-branch source/guide/runbook retrieval matched authored bytes. Previously approved runbook prose preserved; roadmap and current availability links updated.
- Next: run the AWX-005 R01 launcher for AWX-005.1 and review the result; proceed one step at a time. AWX-006 remains pending AWX-005 Step 5 PASS. No VM changes were executed by the assistant.

## 2026-12-25 — AWX-005 R01 permanent reference Kubernetes prerequisites PASS

Operator supplied PASS transcripts for all five activities (1–5). Launcher integrity and Windows PowerShell syntax passed; guarded OS-backed swap disablement retained the original file and fstab backup, persistent overlay and br_netfilter loaded, and both approved IPv4 sysctl parameters equal 1. After authorized graceful restart, new boot identity, automatic storage mount, swap disablement, persistent modules/sysctls and verified SSH/sudo access passed. No independent host access, inspection of local JSON or full runtime negative-path coverage claimed. Sanitized [verification evidence](../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-005-r01-permanent-reference-kubernetes-prerequisite-verification), commit d6ebf79607c25190d44774cc7a11cd256bbec354. Approved runbook and R01 executable references unchanged. Next: Section 9 / AWX-006 — review K3s release provenance and single-node installation plus dedicated PostgreSQL persistent storage design, obtain approval before execution. No K3s or AWX components installed by AWX-005.

## 2026-12-25 — AWX-006 Section 9 design approval and candidate version review

User approved Section 9 and the 80 GiB PostgreSQL static local PV on the existing 100 GiB dedicated ext4 database disk. No new disk or filesystem created. AWX-005 completed previously. Approved design recorded in [Section 9](installation/AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006) (b9989656fa918d3f3c48ce9d4b5f192bda9c2836), [AWX K3s Installation Guide](installation/AWX-K3s-Installation-Guide.md) (fb7f681d63b1b9382aa4640d5c8cf84f02d82125), and [AWX Architecture](architecture/AWX-Architecture.md#4-storage-and-startup-dependencies) (cad159341660421368fb5769062bb26b33e6e36c). Main and immutable commit readback matched authored text. Sections 1–8 approved prose preserved, only AWX-006 roadmap link added.

Proposed K3s v1.37.4+k3s1 Linux amd64 (2026-12-16 maintenance release), commit 7543011913203918f19d4049d8cc58ab42d67605. Official tag and immutable commit installer retrieval identical; computed SHA256 ED01F89FD977BF20AC1516BBEBF8370BF3DDBAA55DAC8ABA610956A4C78CC00B. Official GitHub binary asset digest AD6B0A993104A25431E33689048DAA021C446E0DBE084DA22AB3EFE4CEA65107; actual checksum file and binary-byte verification pending acquisition. Official support matrix lists Ubuntu 24.04/x86_64; selected AWX Operator/AWX combination tested historically on earlier K3s patch, not specifically certified/tested on candidate patch. Binary signature/attestation not verified; explicit approval of residual upstream release/HTTPS trust required under F.5 P01–P08. Reviewed pinned installer skip-download/skip-enable/skip-start behavior. No guest downloads, binary acquisition, installation or changes performed. No AWX-006 executable released yet. Next: approve exact release, pinned installer and binary digest, compatibility limitations and residual trust, then develop and validate consolidated R01 procedure. Do not execute Section 9 until published launcher is available.

## 2026-12-25 — AWX-006 R01 release approval and publication

User explicitly approved K3s v1.37.4+k3s1 Linux amd64, exact immutable installer/binary checksum references and upstream trust/compatibility limitations. Previously approved permanent 80 GiB PostgreSQL PV on 100 GiB dedicated disk retained. R01 implements the seven accepted activities, with a root-owned ExecStartPre filesystem identity guard in addition to RequiresMountsFor. The installer is staged with approved hashes and run with skip-download, skip-enable and skip-start controls. Host/guest pending mutation markers prevent automatic replay. No other VM, existing cluster, firewall or disk configuration is intentionally modified. Normal K3s image pulls and networking are part of service startup. No K3s binary acquired or live VM operation executed by assistant.

- [Section 9](installation/AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006) | 36cc2b76e56ff17be568ab1e1ae18bf176af20f2
- [AWX K3s Installation Guide and pinned launcher](installation/AWX-K3s-Installation-Guide.md#4-run-awx-006-r01) | 8f470b32a1c0ac51e1a857c766b5ffb6efa9aa7b
- AWX-006-R01.ps1 | b7b1be6a3ba044affb2fb2fc8922a2838e1ee207 | 2FE09D75374E52CD63DF43C39BA40CCF46EAF7F92EDCD79FE4DF2790507681E1
- AWX-006-Guest-R01.sh | 4f1feae9d1f122930d2efa8d5603e6da5f55da4c | 1877C1C1A78CE272066546CF9676FC5EC77F4B4AEDBCACB50268F9EF566C44BB
- Development verification: Bash and embedded Python syntax PASS; isolated valid/malformed/duplicate/mismatch/wrong-architecture checksum and ELF fixtures PASS; generated storage guard with mocked good, wrong UUID/type/mode/source, duplicate UUID and missing partition PASS; StorageClass/PV structure fixture PASS; gzip/Base64 and wrapper correct/wrong hash PASS; host/guest version, pins, stage and evidence consistency PASS. Immutable and main branch files matched authored content. Windows PowerShell parser, HTTPS acquisition, SCP, actual systemd/Kubernetes operations and end-to-end runtime verification PENDING. Actual binary/architecture checksum file still needs acquisition (step 2). No full live negative-path testing claimed. Prior approved Sections 1–8 preserved.
- Next: run R01 only for AWX-006.1; review output before step 2. AWX-007 pending Step 7 PASS.

## 2026-12-25 — AWX-006 R01 Step 5 verification correction / R02 release

- Reference installation: operator reported R01 Steps 1–4 PASS, including artifact acquisition, independent guest rehash, deferred initial service startup and storage startup dependency. Step 5 enabled and started K3s but the executable identity assertion timed out. Read-only D01 confirmed the service enabled/active, approved launcher digest and version, API ready, matching single node Ready, expected system pods running or completed, default local-path class and correct ext4 database mount. Step 5 remains incomplete in the evidence chain.
- Cause: R01 assumed the running executable was the installed launcher. Reviewed pinned upstream packaging and extraction code: the launcher contains a Zstandard archive, extracted into a directory named after its digest before the runtime executable is invoked.
- R02 verifies the runtime against bytes derived from the embedded archive in the pinned launcher; checks root ownership, canonical path, process inode and bytes, runtime identity, and existing readiness/storage checks. No additional upstream trust or version change. Uses Ubuntu libzstd; unsupported layouts or mismatches block execution.
- R02 guarded recovery accepts matching R01 Steps 1–4 and matching pending Step 5 host/guest markers only for an already-enabled and active service on the same boot as dependency evidence. Operator authorizes verification, not restart or reinstallation. Previous pending bytes are archived after verification, and prior PASS evidence remains unchanged. Other pending mutations stop for review.
- AWX-006-R02.ps1 | b7278e150e864dc75c85c33c54d2c2ee79fea0c8 | 94949EEC224F084D4D6B7E6934954A35C8C50098EADEFBDF026C10A2D7C278FB
- AWX-006-Guest-R02.sh | dc62ce6c3b397fb913fc12f06b692292081c1bce | 146DCF363473A20749EB945BD545D996D4803809912FA36706D8F644D6EC1ABB
- [Guide](installation/AWX-K3s-Installation-Guide.md#4-run-awx-006-r02) 9dd0a0918225523aaabd5c77d38fdc7f1fe7cc86; [Section 9](installation/AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006) 06fa28dd7e86d9a373891a4228f558308fd1c4ff. Exact immutable readbacks matched authored bytes. R01 scripts retained; approved Sections 1–8 unchanged.
- Bash syntax, embedded Python compilation, prior isolated fixtures and new synthetic embedded-archive and recovery identity fixtures PASS. Real release archive execution, Windows PowerShell parsing and live R02 recovery not tested here; launcher checks PowerShell syntax before execution.
- Next: execute the R02 launcher on the Hyper-V host with existing VM running. Verify recovered Step 5, then Steps 6–7. AWX-007 remains pending full AWX-006 verification. No infrastructure actions performed by the assistant.

## 2026-12-25 — AWX-006 reference runtime verification complete

All seven activities passed, R01 Steps 1–4 and R02 Steps 5–7. Operator supplied successful transcripts including authorized R02 guarded recovery of Step 5, embedding-derived runtime identity verification, creation of the 80 GiB Available PostgreSQL local PV on the existing 100 GiB database disk, and graceful restart with automatic filesystem mount and K3s startup. Final marker AWX-006 R02 | Step 7 | PASS. The correction did not require reinstalling K3s or replaying prior steps. Local API, single Ready node, system workloads, storage identity, startup guard, runtime integrity, persistent storage and new boot checks passed. Sanitized [verification evidence](../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-006-permanent-reference-k3s-and-persistent-storage-verification), commit 7fd6b7598fb987ce6f868a05ca57c60ab9abd6bf. 
- [Section 9](installation/AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006) status update: 545063534d851c0b5de37d70b41e7c3f969b4a82.
- [Installation guide](installation/AWX-K3s-Installation-Guide.md) status update: dcf291adf31b0fe4e3e1649834514e7f6a3b366e.
- Existing approved installation procedures and executable references unchanged. Reference runtime verification is based on operator transcripts; no independent direct host or local JSON inspection. No production compatibility or exhaustive negative-path assurance.
- Next: Section 10 / AWX-007 — AWX Operator design, selected release/provenance/compatibility review, approval and pinned implementation. No AWX Operator, AWX or PostgreSQL workload deployed yet. No further infrastructure action authorized by this checkpoint.

## 2026-12-25 — AWX-007 Section 10 activity approval and candidate release review

User approved the seven-activity Section 10 sequence following AWX-006 reference PASS. Added [Section 10](installation/AWX-Installation-Runbook.md#10-install-the-awx-operator-awx-007), commit 80656189bb46007d8a07ce9f3a39f63426313272, and [AWX Operator Installation Guide](installation/AWX-Operator-Installation-Guide.md), commit 92675c77c161701c18deb841430eb834ecd25038; main and immutable readbacks matched. Sections 1–9 approved procedure wording retained; roadmap and availability updated. No executable AWX-007 released yet.

Recommended candidate AWX Operator 2.19.1 (official release list marks Latest and associates AWX 24.6.1), source commit dd37ebd440edf953d822f2c134833a44a8e77532; 20 required local Kustomize source files retrieved by tag and full commit, bytes and recomputed Git blob hashes matched, SHA-256/lengths recorded in guide Appendix A. Historical research operator/proxy digest pins and amd64 child digests are recorded in Section 3 of the guide. Fresh Quay metadata inaccessible during research; runtime registry manifest/index/child verification mandatory before deployment. Upstream signature is reported by GitHub; no independent signature/attestation or vulnerability-free claim. Historical research used the same operator/proxy with earlier K3s patch, not certified compatibility with v1.37.4+k3s1. Proposed explicit persistent override for retired proxy image, preserve authn/authz and internal metrics; remove only unused public-image pull-secret reference subject to approval. Preserve existing 80 GiB Available PV, do not create AWX CR, PostgreSQL or PVC. No infrastructure operation performed.

Next: user review and approval of exact candidate release, historical image pins subject to fresh registry verification, source manifest, explicit overlay changes and residual trust/compatibility limits. Then develop, validate and publish consolidated AWX-007 R01 controller/guest and launcher. No AWX-008 execution authorized.

## 2026-12-25 — AWX-007 R01 release approval and publication

User explicitly approved AWX Operator 2.19.1, the historically tested kube-rbac-proxy v0.15.0 replacement, exact immutable source and image references subject to fresh registry verification, removal of only the unused public-image pull-secret reference (no existing Secret read or modified), and stated trust, age and Kubernetes compatibility limitations. Preserve 80 GiB Available PostgreSQL PV on the dedicated 100 GiB disk; no AWX CR or PostgreSQL workload in this milestone.

- [Section 10](installation/AWX-Installation-Runbook.md#10-install-the-awx-operator-awx-007) | c640958572e4c792d1f9137c7ec3933ef669ea14
- [AWX Operator Installation Guide and launcher](installation/AWX-Operator-Installation-Guide.md#run-awx-007-r01) | f921e605ce35701aa4bce53bf2850b79f2be43f7
- AWX-007-R01.ps1 | 5bdb5a94947a4e3c9124aa5a8351ee13fffe20e4 | A7AC97E330F68E860D9F0F5EF7A0F432A9365F825EB8A58D0F31DDFCECD5491A
- AWX-007-Guest-R01.sh | 699a6a20ca69d7df072ea080d62505dcca9429b7 | BDA24770A49AB817135CAF0FD75034E21BF87EBBF1838A272778D488AF67C69F
- Re-retrieved all 20 pinned source files, exact bytes/lengths/SHA-256 PASS. Bash and embedded Python syntax PASS; source-derived 16-resource render fixture, exact three-field changes and rejection of unexpected resource, altered proxy, other pull-secret reference or image PASS. Mock registry digest verification and corrupted child/config rejection PASS. Compressed guest payload and pinned controller hash gate checked. Main and immutable script/guide/runbook readback matched authored content. Existing approved Sections 1–9 unchanged. Actual Kustomize execution, fresh Quay verification, PowerShell parser, SCP and Kubernetes server-side dry-run/deployment/restart are pending host testing; no live execution or production support claim.
- R01 uses verified local render then explicit two image field replacements and exact pull-secret removal; retains original and final artifacts, creates only approved namespace and operator resources, checks readiness and image chain plus node/PV identity. Interrupted mutations stop for review. No destructive recovery, AWX instance or database deployment.
- Next: run the published R01 launcher for AWX-007.1 on the physical Hyper-V host (VM running). Review PASS before proceeding to AWX-007.2, which tests fresh registry verification. Repeat launcher for seven activities; AWX-008 design review follows full Step 7 PASS.

## 2026-12-25 — AWX-007 R01 Step 5 verification correction / R02 publication

Reference operator reported AWX-007 R01 Steps 1–4 PASS (including fresh Quay registry index/child/config verification, exact source file acquisition, guest Kustomize/render verification and namespace creation). Step 5 created the reviewed operator objects but timed out: Live resource differs: Role/awx-operator-awx-manager-role. D01 confirmed one available Deployment replica, 2/2 running containers, zero restarts, both pinned images successfully pulled, four CRDs, leader lease and internal metrics endpoint. D02 compared all 15 deployed objects with the approved rendered artifacts: only the manager Role's null creationTimestamp versus the Kubernetes-assigned timestamp differed; all four Role/ClusterRole rules identical. These are operator-supplied diagnostic results; Step 5 has not passed formal acceptance.

R02 normalizes only a valid server-generated creationTimestamp for a null top-level desired timestamp, retains other desired-field checks, enforces exact Role/ClusterRole permissions and roleRef, and provides periodic readiness progress. Matching pending Step 5 may recover only by verifying all existing operator resources on the same verified VM/boot, with unchanged namespace/node/PV and artifact lineage; no deployment replay, deletion, restart or reconfiguration. Original pending records archived on successful recovery; previous R01 PASS records remain unchanged. Other interrupted mutations remain blocked. No approved source or image pin changes.

- AWX-007-R02.ps1 | 92922ce664f58f85f72729466dd5754fbee34f99 | BAC99C8302C4E8BE11310F3800FBFDFBB58E20B579B4D913ACEC71A45D54EACB
- AWX-007-Guest-R02.sh | 95343c0d2d58f099ace4ce953edf751ce620f19a | 5685C7B35E2AD9E79E26FA5344A740D2495476972D591840BC972331CB53C858
- [Guide and pinned R02 launcher](installation/AWX-Operator-Installation-Guide.md#run-awx-007-r02) | a523922a7c1b4c27b0f36fa697ebe891479e6890
- [Section 10](installation/AWX-Installation-Runbook.md#10-install-the-awx-operator-awx-007) | fc66df0bdf5ca5a8dfd2e5c5f997f2226a456134
- Bash/Python syntax, R01 source/registry/render fixtures, D02 timestamp normalization and rejection of changed RBAC/metadata, pending identity/stage/status/attempt/boot rejection, recovery branch no-create static check, guest SHA-256 and command length checks PASS. Main and immutable script/guide/runbook readback matched. Sections 1–9 unchanged. R02 host parser and live recovery remain pending.
- Next: leave existing operator running and run R02 on Hyper-V host to recover Step 5, then proceed to Steps 6 and 7 only on PASS. No AWX-008 execution authorized.

## 2026-12-25 — AWX-007 reference runtime verification complete

All seven activities passed: R01 Steps 1–4; R02 Steps 5–7. Operator supplied successful transcripts for guarded verification-only recovery of existing operator deployment, separate readiness verification and graceful restart with automatic database filesystem mount, K3s startup and operator recovery. Final marker AWX-007 R02 | Step 7 | PASS. Approved operator/proxy image identity, CRDs, permissions, leader lease, internal metrics, existing resource identities and 80 GiB Available PostgreSQL PV verified. No AWX/ PostgreSQL application or PVC deployed. No source/image changes or operator redeployment required by recovery. Reference results based on operator transcripts, not direct host or local JSON inspection; no exhaustive failure-path testing or production certification.

- [Clean-rebuild verification](../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-007-permanent-reference-awx-operator-verification) | 548ae82def299c863cfd5a6deead4ab3158fd022
- [Section 10](installation/AWX-Installation-Runbook.md#10-install-the-awx-operator-awx-007) | 7c9142f99d6e7e53cb6af078ed4eb946a561af22
- [Guide](installation/AWX-Operator-Installation-Guide.md) | d5c9c90e9faac2632c13d7d203076f0cdeedf79f
- Main and immutable readbacks verified; approved Sections 1–9 and R02 executable bytes unchanged.
- Next: Section 11 / AWX-008 — review AWX application deployment, managed PostgreSQL and binding to dedicated storage, release compatibility and administrative access design before approval. No AWX-008 execution authorized yet.

## 2026-12-26 — AWX-008 R01 application installation implementation

Operator approved the eight Section 11 activities after AWX-007 reference PASS. Deploy AWX 24.6.1, operator-managed PostgreSQL 15 with 80 GiB PVC on the verified 100 GiB database disk, operator-managed Redis, and local NGINX HTTPS. Existing PKI is not available; defer separate PKI implementation until AWX-010. R01 requires stable static guest IPv4, uses a temporary non-CA server certificate and the verified LAN subnet for access, and does not require a tunnel. No live installation executed by preparation.

- AWX-008-R01.ps1 | b1872fb59d0df585950d7f67fa79637f545cc482 | 5E644785CDCA907C9735A5EBB606FDC52188F85F2E4A16028627A53FF777C590
- AWX-008-Guest-R01.sh | 65e5ae491343b158d71f67e8bed4f30e93b238cf | 89C5FA972C9A390A9495BBB0DD9F0CD3C39E6BF9F7BEFEC33BBD03F001C9E2BD
- [Application guide and immutable R01 launcher](installation/AWX-Application-Installation-Guide.md#run-awx-008-r01) | 576ecfaaa9ff692a73b6f96326173af66084abdd
- [Web access guide](installation/AWX-Web-Access-Configuration-Guide.md) | 07b339535313311b4732d0edd8204954420f382b
- [Section 11](installation/AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008) | 0e0a9c0c8d4d083e039e12758e83ce8752fe05b3
- Five public image index/amd64 manifest/config digest chains captured and independently checked; approval and fresh registry verification required at Step 2. NGINX exact package version selection requires signed APT plan and approval in Step 7. No publisher signature/security attestation or production support claim. Local Bash/Python syntax, operator CRD schema, image construction, negative digest/runtime image tests, exact-certificate TLS fixture with wrong-IP/untrusted-certificate rejection PASS. Native PowerShell 5.1 parse/execute and actual Kubernetes, SCP, APT, browser and Windows TLS tests pending. No approved earlier runbook sections changed. The controller and guest script immutable commit readback matched exact authored content.
- Next: execute published R01 launcher on physical Hyper-V host with VM running for AWX-008.1. Review each step result; no automatic replay after interrupted mutation. AWX-009 restart/persistence and AWX-010 controller configuration/test job follow full AWX-008 PASS. PKI remains deferred.

## 2026-12-26 — AWX-008 R01 Step 5 verification correction / R02 publication

Operator transcripts confirm R01 Steps 1–4 PASS: native PowerShell integrity/syntax, scoped SSH/SCP, live approved image verification, strict server dry-run and AWX CR creation. Step 5 stopped read-only at "Unexpected database partition mounts". D01 confirmed the 80 GiB Retain local PV Bound to the intended PVC, PostgreSQL 1/1, web 3/3, task 4/4, operator 2/2 and completed migration. D02 showed the same verified ext4 device at the primary mount (root /), the PostgreSQL pod local-volume target (root /data), and init and postgres subpaths (root /data/data). Evidence is operator-supplied, not independent direct host inspection. Step 5 remains not accepted until formal R02 verification.

R02 preserves R01 Steps 1–4 and the existing guest lineage, allows only live pod UID/StatefulSet owner, Bound claim/PV, exact container paths and corresponding filesystem roots on the verified device, and requires all expected mounts during database readiness. Other mounts, read-only mounts, wrong root, wrong identity, duplicate or missing mounts fail closed. Before deployment the original primary-only guard remains. No replay, redeployment, restart, formatting, unmount, pending-marker removal or application/image pin changes. No VM changes by preparation.

- AWX-008-R02.ps1 | 8d49d1107a1cdded2480d0cf59ad0194939b830e | 82BCA6209EEE956F6E5F5BE655F50CBCBCFB69A0A3AF7D175C4CB6834F0D8FBB
- AWX-008-Guest-R02.sh | ddbcc0863b6eae95b95eb205707a2fa1bc4e7589 | 04B5C20FD9A5BC8F655BB2A32B7B1BE6199DFF90A1D5B928508DD2DE01BBA52D
- [Current guide and immutable R02 launcher](installation/AWX-Application-Installation-Guide.md#run-awx-008-r02) | 5fff58d34c268af7ea2a04fa310f972972fc77c8
- [Web access guide](installation/AWX-Web-Access-Configuration-Guide.md) | 5b1b69444dcf38842d6dabff035b3e596da98e6a
- [Section 11](installation/AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008) | bcb7176fdc460a4aa304b50fcd54f3559ce09b8d
- Bash/Python syntax, exact D02 mount fixture, primary-only and partial provisioning fixtures, rejection of unexpected root/target/source/type/mode, duplicates, missing primary/subpath, wrong pod UID, claim, node, StatefulSet owner, container subpath/consumer and phase PASS. Controller static lineage/no-replay checks PASS. R01 source bytes preserved. R02 native PowerShell parser/live host verification pending.
- Next: leave the existing AWX deployment running, run published R02 launcher on physical Hyper-V host to resume Step 5. Review PASS before Step 6. Sections 1–10 unchanged.

## 2026-12-26 — AWX-008 R02 Step 7 APT revision correction / R03 publication

Reference operator supplied R02 Step 5 and 6 PASS: expected database mount guard, Bound PostgreSQL storage and application readiness. R02 Step 7 passed existing AWX and storage checks, authorized LAN 172.16.0.0/24, then stopped at signed APT operation before package-plan approval. D01 showed no installed NGINX packages, inactive service, retained isolated signed metadata files, unavailable originally approved package revision 1.24.0-2ubuntu7.19 and Noble candidate 1.24.0-2ubuntu7.23 for nginx and nginx-common. Operator approved .23 on existing Ubuntu 24.04.5; no OS upgrade. D01 is operator-supplied evidence, not independent inspection.

R03 preserves R01 Steps 1–4 and R02 Steps 5–6. Only matching pending R02 Step 7 may recover, after host/guest evidence, boot and lineage verification, absence of installed/partial/residual NGINX, configuration, conflicting listener and service, and identical old source file. Original markers archived before recovery; old APT metadata retained, fresh R03 isolated lists used, exact approved .23 packages simulated with no upgrades/removals; bounded APT error output. Require new plan and LAN approvals. No automatic replay if recovery fails; no redeployment, restart, OS upgrade, storage or image-pin change.

- AWX-008-R03.ps1 | ced21bf8018c8f35e8529d38dfef34bd73b13a13 | BF4BC61C6F1654005C2AACF3FF9D93342E7DBEC202D4018910D8AED167893DB3
- AWX-008-Guest-R03.sh | 74cd92a58947488ad4b4dd921d0f118ca4219172 | 089E54223208447E3C15D411BB90F510289762C4BE65DC0AB8F6F2997698BC0D
- [Current application guide and pinned launcher](installation/AWX-Application-Installation-Guide.md#run-awx-008-r03) | d5010cac0d716423fbc681472ee090e3cb456527
- [Web access guide](installation/AWX-Web-Access-Configuration-Guide.md) | ca2cfab5cf1e13cf44a9d87aa428bf70b9cdd36e
- [Section 11](installation/AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008) | 0415739963dac6c09834dfdd79e3a2a354a55ed8
- Local Bash/Python syntax, D02 mount fixture regression, pending identity and rejection, absent/partial/residual package and port/service guards, APT simulation with exact .23 pins and no removal/upgrade, error output and controller archive/lineage checks PASS. Native R03 PowerShell, actual signed APT plan, actual NGINX and Windows/browser TLS verification pending. Earlier approved sections 1–10 and old scripts unchanged.
- Next: run R03 launcher on physical Hyper-V host with current VM running; review matching pending Step 7 recovery, local LAN and package-plan prompts. Step 8 only after Step 7 PASS. Do not remove pending evidence.

## 2026-12-26 — AWX-008 reference application installation PASS

All eight activities passed: R01 Steps 1–4, R02 Steps 5–6, R03 Steps 7–8. AWX 24.6.1, operator-managed PostgreSQL 15 on the dedicated 100 GiB disk with 80 GiB Bound PV/PVC, application readiness, and NGINX 1.24.0-2ubuntu7.23 LAN-only HTTPS verified. R03 recovered the matching pending package installation, installed exactly two approved signed packages without upgrades/removals, and verified the exact non-CA server certificate and IP. Windows HTTPS/API returned PASS; Edge normal-session warning after trust installation was resolved by restarting Edge, and the operator confirmed successful administrator login without TLS warning. Final marker AWX-008 R03 | Step 8 | PASS. No SSH tunnel required. No script changes at completion; the approved R03 references remain current.

- documentation/installation/AWX-Installation-Runbook.md | 5412e251004ec6f745a13d2a95ac494d73b72743
- documentation/installation/AWX-Application-Installation-Guide.md | fa26475767d030194ac91b2e733a235aeaa7019e
- documentation/installation/AWX-Web-Access-Configuration-Guide.md | b31448d818428c8576df4fe8f947570448eb22fb
- verification/AWX-Clean-Rebuild-Verification.md | bce1f527b166a748f2444691d42d6a67d1223cac

Scope: operator-supplied reference transcripts, not direct independent host access or local JSON inspection. Raw JSON and credentials remain local; no fresh-host all-R03 run, exhaustive negative-path or production qualification claim. No infrastructure changes by assistant. PKI remains deferred. Next: Section 12 / AWX-009 design review and approval before executing a controlled VM restart and persistence verification; AWX-010 controller configuration and test job follows. Do not restart or redeploy before the approved procedure.

## 2026-12-26 — AWX-009 R01 restart and persistence verification implementation

The reference operator reported that the VM had already been restarted and everything worked. This is functional recovery evidence, not a pre/post database fingerprint comparison. Operator approved Section 12 with three activities: prerequisite/baseline, authorized graceful VM shutdown/start, and automatic recovery/persistence verification. No packages, service settings, application records or Kubernetes resources are changed.

R01 consumes the existing AWX-004 through AWX-008 evidence and strict installation SSH trust. It compares the original VM/disks, filesystem, PV/PVC, operator/app identity, existing PostgreSQL cluster identifier/database OID, active administrator identity and migration-history fingerprints, and exact HTTPS certificate. Read-only database checks use existing in-container credentials without exporting secrets. Jobs must be idle before restart; no automatic pending-restart replay. The post-restart boot differs from the baseline. Browser login is operator-confirmed after HTTPS/API checks. These checks are not an exhaustive database comparison or backup/restore qualification.

- AWX-009-R01.ps1 | 53408d28bea030c1fa22fce9bf3f90cb4ec056a3 | 9CC09814AA0C04FE64B0364129C001DFB9F942726A9B4F8235F4CB29FA47EEC2
- AWX-009-Guest-R01.sh | 2a0b5f50a45342e021fa0b151128d857a628f572 | 7E2D99B73B0A619ECB9A40BDE80692F14015982EA185FB89CE8629ADA7C2AE0E
- [Verification guide and pinned launcher](installation/AWX-Restart-Persistence-Verification-Guide.md#run-awx-009-r01) | 8ebf44501f2784f9b61f6e71885df1a7961fc7d8
- [Section 12](installation/AWX-Installation-Runbook.md#12-verify-restart-and-persistence-awx-009) | ce3f65a29af05613fd61104d231d3451676c3903
- Local Bash/Python syntax and mocked database fingerprint, read-only query scope, idle check, changed identity/missing administrator/migration rejection, historical restart and staged guest evidence fixture, new boot/stale attempt rejection, and controller static hash/argument/approval/TLS/pending-marker checks PASS. Both script contents independently retrieved at main and immutable launcher commit and matched local bytes. Native PowerShell 5.1, real PostgreSQL queries, live Hyper-V shutdown/start, SSH/SCP and post-restart Kubernetes/HTTPS verification remain pending. Earlier approved Sections 1–11 untouched; no infrastructure changes by assistant.
- Next: perform AWX-009.1 using the published R01 launcher on the physical Hyper-V host with the VM running. Repeat launcher for Step 2 only after PASS and explicit idle/restart confirmation, then Step 3. Stop on failure. AWX-010 design review follows Step 3 PASS. PKI remains deferred.

## 2026-12-26 — AWX-009 R01 reference restart and persistence PASS

All three R01 activities passed. The baseline established original VM/disk, PostgreSQL cluster/database/selected existing record fingerprints, storage identities, workloads and HTTPS. The operator authorized the idle target-only graceful restart. Post-restart checks confirmed a new guest boot, matching PostgreSQL identity and selected existing data, original persistent storage and automatic recovery of K3s, AWX Operator, PostgreSQL, AWX and NGINX. Windows certificate/API checks and operator-confirmed administrator login without a TLS warning passed. Final marker AWX-009 R01 | Step 3 | PASS. All three steps completed without script corrections; earlier approved sections and scripts unchanged.

- documentation/installation/AWX-Installation-Runbook.md | 8b92c427426c718231f9ab053a76dc2bc9044b2f
- documentation/installation/AWX-Restart-Persistence-Verification-Guide.md | b9f8a91f3e74a23555d5a986dbd340422ac834d2
- verification/AWX-Clean-Rebuild-Verification.md | 468b5468ac7cf6da1c5e1bc75c9680eda021c2a6

Scope: operator-supplied transcripts, not direct host access or inspection of local JSON evidence. No exhaustive database comparison, backup/restore or HA certification. No infrastructure changes by assistant. Next: Section 13 / AWX-010 — review and approve controller configuration and isolated localhost test job design, including reviewed SCM revision and execution environment, before implementation. PKI remains deferred until AWX-010 completes.

## 2026-12-26 — PKI workstream and client-independent Ansible direction

**Decision and current scope: APPROVED DIRECTION — IMPLEMENTATION PENDING.** AWX-001–009 reference results remain PASS (operator-supplied evidence and prior limitations unchanged). AWX-010 deferred, not completed; active workstream PKI planning for `ubuntu-pki-02`. Earlier statements requiring AWX-010 completion before PKI are superseded for current sequencing only. The previous PKI implementation predates current documentation; no dedicated legacy procedure is available in the repository, runtime/availability of `ubuntu-pki-01` remains unverified. Preserve the legacy VM and any trust/state if present; no installation dependency.

Operator approved recording a reusable client-independent Ansible direction: supported client-specific inputs and safe discovery, target authorization, repeatable deployments, idempotent configuration, recreation and independent restoration of persistent identities, actual-state verification, and automatically generated, validated client-specific documentation. Apply it incrementally to the PKI reference, without relocating existing AWX records.

- [ANSIBLE-CLIENT-001 / INFRA-001–015](architecture/Client-Independent-Ansible-Implementation-Design.md) — governing direction and requirements, configuration isolation, execution modes, documentation/publication gate, validation and provider portability.
- [PKI implementation approach](PKI/PKI-Implementation-Approach.md) — target-independent scope, staged PKI roadmap, proposed AWX evaluation, architecture/CA decisions pending and AWX HTTPS first consumer.
- [Ansible implementation area](../ansible/README.md) — prospective shared code/templates/verification organization; client input/output and credentials remain private.
- Cross-references recorded in overall infrastructure, target architecture, implementation approach, documentation framework and transition handover. Existing SW-VERSION-001–014 approval, SV-D02–14 deferral, full documentation/reproducible infrastructure frameworks and general AWX-TRANSITION-001 gate preserved; no requirement or finding closed.

**Next activity: PKI-001.1 — Establish client-independent PKI requirements.** Define required/discovered/configured inputs, target protection, CA persistence and recovery requirements, and required documentation/verification before detailed design. Then review scoped AWX readiness, repository/documentation contract and milestones individually. New VM, CA/DNS, software releases and implementation activity approvals remain pending. No infrastructure, AWX jobs, playbook executables, trust state, or existing verification results changed by this documentation decision.

## 2026-12-27 — PKI-001 planning completion and continuation

Operator approved PKI-001.1, PKI-001.2 (exact revised PKI-SCOPE-001 and PKI-SCOPE-002–008), PKI-001.3 including PKI-DOC-001–014 and REL-001–009 plus three-phase implementation/release/client-test approach on 2026-12-26. On 2026-12-27 operator directed continuation of PKI-001.4 and publication. PKI-001.4 milestone sequence finalized; PKI-001.5 documentation reconciliation published subject to independent readback. **Planning/design scope only; all PKI runtime checks pending.**

- [PKI implementation approach R02](PKI/PKI-Implementation-Approach.md) — PKI-001–010 sequence, subactivity status and subsequent packaging/distribution and independent client installation testing.
- [PKI requirements](PKI/PKI-Requirements.md) — PKI-REQ-001–015, PKI-V01–16, client configuration, discovery/verification, Deploy/Configure/Recreate/Recover/Verify modes and persistent CA protection.
- [PKI implementation scope and organization](PKI/PKI-Implementation-Scope.md) — exact PKI-SCOPE-001, remaining PKI-SCOPE-002–008, PKI-DOC-001–014, role boundaries, one authoritative private client configuration, repository/artifact contract, scoped AWX readiness. Proposed read-only Codex-to-AWX REST API proof of concept in PKI-004 requires separate authorization and verified local connectivity/TLS; no credential, API or job changes performed.
- [Infrastructure release and distribution design](architecture/Infrastructure-Release-and-Distribution-Design.md) — REL-001–009 including exact independent AWX bootstrap, authenticated manifest/dependency resolution and client package qualification without internal development repository access.
- Cross-links added to governing architecture, implementation approach, client-independent design, Ansible README and documentation framework. Existing AWX-001–009 reference evidence, executable bytes, runbooks and historical checkpoints preserved. AWX-010 remains deferred with scoped readiness overlap only; SW-VERSION-001–014 design unchanged, SV-D02–14 and general AWX-TRANSITION-001 deferred. No full framework closure, release qualification or commercial readiness claim.

**Next: PKI-002 — Detailed PKI architecture and software research.** Review CA hierarchy/identity and trust, internal DNS, key custody and lifecycle/recovery, software versions and verified upstream sources, minimum client inputs, component-resolution and documentation contracts. Maintain independent offline root, protected issuing identity/state, verified client-specific inputs and private output. Specific architecture/configuration and execution decisions require approval before provisioning PKI-003. Preserve `ubuntu-pki-01` and any existing trust/state if present; legacy availability still unverified. No infrastructure changes, downloads, AWX jobs, credentials, secrets or executable changes authorized or performed by planning.

## 2026-12-27 — AWX client distribution assessment and remediation planning

**AWX-CD-001: assessment completed. AWX-CD-001A.1: remediation plan R02 and governing principle accepted; publication authorized.** Baseline reviewed: `dcd64fe1feec075b757f3056fc3ee93d4a21c0db`. The assessment identified 35 currently referenced script candidates (35/35 documented SHA-256 pins verified), seven nested internal GitHub retrieval scripts, 22 inline launchers and gaps in clean client installation, configuration constraints, prerequisites, controller verification and independent recovery. Existing AWX-001–009 reference runtime evidence remains valid in its recorded scope; this is not clean-installation, recovery or release qualification.

- [AWX-CD-001 — Existing Implementation Inventory and Dependency Assessment R01](AWX-Client-Distribution/Archive/Implementation-Assessment/AWX-Existing-Implementation-Inventory-and-Dependency-Assessment-R01.md) — baseline evidence, candidates, pins, dependencies and findings.
- [AWX-CD-001A.1 — Existing Implementation Remediation Plan R02](AWX-Client-Distribution/Archive/Implementation-Assessment/AWX-Existing-Implementation-Remediation-Plan-R02.md) — approved planning baseline, prioritized activities, configuration governing principle, candidate change impact and acceptance gates.

Approved governing principle:

- **Default values** — recommended starting configuration that the customer can change.
- **Minimum requirements** — technically justified constraints enforced by installation and verification scripts.
- **Customer-specific values** — hostname, IP address, storage paths, network switch and other environment-specific settings.
- **Discovered values** — information automatically collected from the customer's host.

**Only modify scripts where a genuine deficiency or inconsistency exists.** Preserve valid defaults, configurable inputs, host discovery, accepted verification and historic evidence; do not treat the 12 GiB RAM or 80 GiB OS disk reference defaults as mandatory minima. Reconcile actual guest-visible RAM, free filesystem capacity, four-vCPU app gate and 100 GiB DB/80 GiB PV gate. The approved plan calls for AWX-CD-001A remediation, then AWX-CD-001B isolated corrected-development-baseline validation, before AWX-CD-002 release-local dependency resolution. This parallel planning checkpoint does not change the existing PKI-002 continuation, approved PKI/packaging sequencing or deferred software lifecycle implementation. No source changes, live host operations, AWX jobs or finding closures authorized by documentation publication.

**Next AWX client-distribution activity: AWX-CD-001A.2 — Configuration and Capacity Remediation.** Review precise genuine defects and minimal script/documentation changes, including explicit upstream/downstream evidence revision compatibility before proposing implementation. Review technical limits and actual runtime validation; do not invent fixed configured-RAM or OS VHDX minimums. Preserve all reference AWX/PKI VMs. No script publication or infrastructure execution until the relevant remediation/target authorization.

## 2026-12-27 — AWX-CD-001A.2 configuration and capacity remediation

**Approved scope implemented in the revised fresh-install development baseline; clean-runtime qualification pending.** The operator explicitly rejected CD-F02.2 and CD-F03.3. Preserve the existing database default, 10–65536 GiB input range, storage checks, existing AWX-006 100 GiB minimum and fixed 80 GiB PV. Smaller configured disks may fail the existing later gate; do not infer full installation support. Remaining source changes address customer VM name independence, host necessary vs recommended capacities, CPU/memory validation, early guest capacity observations, and invalid saved suggestions. Historical reference evidence is unchanged.

- [AWX-CD-001A.2 implementation record](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.2-Configuration-and-Capacity-Remediation-Implementation-R01.md) — scope decisions, immutable revisions/hashes, offline verification evidence and limitations.
- [Updated AWX Installation Runbook](installation/AWX-Installation-Runbook.md) — active fresh-install guides and pinned compatible controllers. Historical or partially completed installations retain the [archived compatible runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Installation-Runbook.md).
- Revised executable script commit `c1f7411e82c6e96a8bea21efd4f6c40044fd55c1`; nested discovery wrapper commit `fa00cad1b36379960307da782c86a34438e5adab`. Offline source-contract checks (5) and embedded Bash probe parsing PASS; native Windows PowerShell 5.1 parse and clean runtime tests pending. No actual infrastructure operations or reference-state changes performed. AWX-010, full client-package qualification, PKI and broader automation sequencing unchanged.

**Next: AWX-CD-001A.3 — New Host Preparation Remediation.** Review the missing Hyper-V/external-switch and Git installation/upgrade paths. Separate approval required for changes and any real host actions; protect reference VMs. AWX-CD-001B later qualifies the corrected development baseline end-to-end; no claim of client release readiness.

## 2026-12-27 — AWX-CD-001A.3 new host preparation remediation

**Approved new-host remediation implemented in the fresh-install development baseline; native Windows qualification pending.** CD-F04.1–04.4: conditional native Hyper-V enablement/restart/reverification, external-switch creation with management/network protection, pinned Git installer acquisition/authentication and separately authorized setup/upgrade, consistent existing Git path selection through seed preparation. Reuse existing compliant Hyper-V, switch and Git unchanged. VBS-only/full-Hyper-V-disabled remains a manual review/qualification boundary; never disable security to force PASS. No actual Windows host, reference AWX or PKI VM, database or guest payload changed. A.2 scope decisions including rejected CD-F02.2 and CD-F03.3 remain unchanged.

- [AWX-CD-001A.3 implementation record](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.3-New-Host-Preparation-Remediation-Implementation-R01.md): scope, immutable script pins, verification and open qualification.
- [AWX Installation Runbook](installation/AWX-Installation-Runbook.md): R11 readiness, R09 VM preparation, R08 verification, then compatible AWX-004 R04 / AWX-005 R03 / AWX-006 R04 / AWX-007 R04 / AWX-008 R05 / AWX-009 R03. Preserve [A.2 runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Installation-Runbook.md) for A.2 partial work; historical reference guide remains separately linked.
- Source commit `e44a2fc6994f1d0a042bdbe683e11c9a52a008ef` adds nine PowerShell scripts and the A.3 offline test; five tests plus guest probe Bash parsing PASS; pins and documentation source contracts checked. Native PowerShell 5.1 syntax and host/guest installation/negative-path qualification not executed. Actual Git EXE not downloaded or Windows Authenticode verified. No universal compatibility claim.

**Next work session: AWX-CD-001A.4 — Pinned External Dependency Remediation.** Review the approved upstream dependency pins, actual availability, authentication, security suitability, and failure/change handling before proposing specific corrections. Preserve reference VMs and no infrastructure execution without separate authorization. Complete remaining remediation, AWX-CD-001B qualification and AWX-CD-002 independent client release packaging per REL-009. The client bundle is not ready or created yet.

## 2026-12-27 — CLIENT-014 single installation implementation

**Approved governing principle — documentation decision only.** The operator approved CLIENT-014 verbatim: Secure Headway shall maintain a single authoritative AWX installation implementation for both internal use and customer distribution. Identified installation deficiencies shall be corrected and verified within the authoritative implementation before release packaging. Customer distribution shall reuse approved installation components without introducing separate installation logic, except where explicitly required for packaging, distribution or independent execution.

- [Implementation Approach — CLIENT-014](SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-27--approved-single-installation-implementation-client-014) records the governing requirement alongside CLIENT-001–013.
- [Existing implementation remediation plan R02](AWX-Client-Distribution/Archive/Implementation-Assessment/AWX-Existing-Implementation-Remediation-Plan-R02.md) and [release/distribution design](architecture/Infrastructure-Release-and-Distribution-Design.md) clarify that all approved corrections are made in the authoritative AWX implementation, verified before packaging, and reused in client distribution. AWX-CD-001B qualified development baseline and separate AWX-CD-002 release resolution remain required.

**Current review: AWX-CD-001A.4 — Pinned External Dependency Remediation.** Read-only assessment and proposed CD-F05.1–05.5 presented; individual remediation approval remains pending. Apply approved remedies to current installation scripts/documentation, not a separate client installer. Do not interpret CLIENT-014 approval as approval of the proposed K3s archive, changed pins, code modifications or live dependency acquisition. Retain existing versions, SW-VERSION-001–014, SV-D02–14 deferral, rejected CD-F02.2/CD-F03.3, historical runtime evidence, protected reference infrastructure and PKI sequencing. No executable or infrastructure changes authorized by this governance decision.

## 2026-12-27 — AWX-CD-001A.4 pinned external dependency remediation

**Approved CD-F05.1–05.5 development implementation; native and release qualification pending.** CLIENT-014 single authoritative installation applies. No approved dependency version, sizing default, rejected A.2 scope, reference infrastructure, historical verification evidence or PKI sequencing changed. R02 early ISO exact pin after authentication; R05 K3s controller/R03 guest uses approved release-matched archive and checksum asset with exact identity and import verification controls; AWX-008 R06/R04 guest uses early signed NGINX exact-package simulation, rechecks before actual installation; existing Operator/AWX image checks and dependency versions retained.

- [External dependency engineering reference (preserved R01 inventory)](architecture/AWX-External-Dependency-Engineering-Reference.md): approved pins, trust, signed utility branches, controlled change and release security/availability gate.
- [A.4 implementation record](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.4-Pinned-External-Dependency-Remediation-Implementation-R01.md): exact files and hashes, offline test evidence, limits.
- [Current AWX runbook](installation/AWX-Installation-Runbook.md): coherent R02 ISO steps, R11/R09/R08 prior readiness/install/verification, R04/R03 storage/prereqs, AWX-006 R05, AWX-007 R05, AWX-008 R06, AWX-009 R04. [Archived A.3 runbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Installation-Runbook.md) for its partial installations. Never mix revisions.
- Source revision set 9a98ecd5cc529a0f52e7e3ae6798a39f9b816728; seven offline fixture tests and Bash/Python syntax PASS. No native Windows PowerShell parser/runtime, actual checksum/archive/binary, OCI import or no-fallback test, native APT or registry/image security qualification performed. Live sandbox metadata and actual image snapshot capacity require isolated qualification. No claim of end-to-end or client-release readiness.

**Next: AWX-CD-001A.5 — AWX Smoke Job Remediation.** Review AWX-010 controller/project/job design and preserve scoped PKI-004 sequencing; approval required before controller configuration or job execution. Remaining A.6–A.8 then AWX-CD-001B corrected-baseline isolated validation; AWX-CD-002 independent packaging remains separate per REL-009. No actual client bundle created or source-repository independence claim.

## 2026-12-28 — AWX-CD-001A.5 AWX smoke job remediation

**CD-F06.1–06.5 approved; development documentation correction complete; actual AWX-010 runtime and independent release qualification pending.** Reviewed baseline `f85c5a61e9fa6880b70f26a43e0fba8afb48a800`. CLIENT-014 single authoritative implementation applies; existing playbook unchanged, existing versions and pins unchanged. No live controller, job, credential, VM, or managed infrastructure changes.

- [AWX-010 R01 Smoke Job Verification Guide](installation/AWX-Smoke-Job-Verification-Guide.md) — native UI configuration, exact reviewed SCM source, explicit local-only inventory, approved digest-bound EE, credential-free template, actual job and output verification, V01–V08 plus separate V09 release gate.
- [AWX runbook Section 13](installation/AWX-Installation-Runbook.md#13-configure-and-test-awx-awx-010) — linked R01 procedure and installation sequence.
- [A.5 implementation record](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.5-AWX-Smoke-Job-Remediation-Implementation-R01.md) — approved dispositions, source and limitations.
- [Existing immutable playbook](https://github.com/jshealysh/secureheadway-infrastructure/blob/f85c5a61e9fa6880b70f26a43e0fba8afb48a800/ansible/playbooks/awx-smoke-test.yml) — 720 bytes, SHA-256 `16618f2857b92d3cdbc0603bd4bdd2c6707d055892b0791ea42b3b32063669e5`, Git blob `d2cb19fc17ebb6d959fcf9f3a501c74b4356ac11`. Static review PASS; historical Job 3 is not current runtime evidence. Actual intended controller execution requires separate authorization.

**Next: AWX-CD-001A.6 — Independent Recovery Remediation.** Retain current reference AWX-001–009 evidence and PKI sequencing; actual AWX-010 verification remains pending and must be repeated for AWX-CD-001B corrected clean installation. A.7 final verification and A.8 cumulative readback remain pending. AWX-CD-002 must deliver and qualify the same playbook using release-only source resolution without internal repository access. No actual customer bundle or operational release acceptance.

## 2026-12-28 — AWX-CD-001A.6 independent recovery remediation

**CD-F07.1–07.5, native AWX Operator recovery and default objectives approved; design and native resource contracts published. Executable recovery branch, protected export/import and actual isolated qualification remain pending.** Reviewed development baseline `203744d8bb25c48ebe0e8ce2a17db3de133d7cc5`. CLIENT-014 and REL-009 apply. No dependency version/pin, executable script, playbook, normal install logic, reference runtime evidence, PKI sequence, live controller, backup, credential or infrastructure changes.

- [AWX Recovery Runbook R01](operations/AWX-Recovery-Runbook.md) — approved native AWXBackup/AWXRestore contract with exact approved PostgreSQL image, staged payload (tower.db, awx_object, secrets.yml), protected independent access and recovery key, fresh isolated target, exact restore lineage, V01–V08 plus separate V09 release gate. Design only, not executable.
- [A.6 approval and implementation gate record](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.6-Independent-Recovery-Remediation-Approval-R01.md) — individual CD-F07 dispositions and actual implementation blocker.
- [AWX Installation Runbook](installation/AWX-Installation-Runbook.md) — cross-linked approved recovery design; regular installation sequence unchanged.
- Approved **defaults**, not mandatory sizing or guaranteed performance: manual backup after initial AWX-010 success, material changes and before maintenance, daily on active-use days; RPO 24 hours and RTO 8 working hours; retain at least two independently protected recovery points. Customer-controlled encrypted destination/key custody and actual capacity remain customer-specific. Historical AWX-009 restart PASS is not disaster recovery.

**Next: complete AWX-CD-001A.6 executable recovery integration** (narrow AWX-008 recovery branch, compatible AWX-009 evidence and protected export/import), publish and independently verify exact code revisions before marking CD-F07 implemented. Then AWX-CD-001A.7 final verification and A.8 cumulative readback. AWX-CD-001B isolated clean install/recovery qualification must preserve reference and PKI VMs; AWX-CD-002 qualifies recovery with release-only sources, no internal repository or old AWX/Ansible/PKI dependence. Scope and runtime authorization remain separate. No actual customer bundle or demonstrated restore.

## 2026-12-28 — AWX-CD-001A.6 executable recovery integration

**Approved development implementation candidate published; static checks PASS; isolated native recovery and independent release qualification pending.** Baseline `03096c3686e37d97d9f6465f76b5f7048a11aeda`, [immutable source revision set 5527c7d283c6f7ed943b56f768f56884d7ede4c6](https://github.com/jshealysh/secureheadway-infrastructure/commit/5527c7d283c6f7ed943b56f768f56884d7ede4c6). CLIENT-014 and REL-009 apply. No live infrastructure, keys, credentials, original data, existing versions or historical checkpoints changed.

- [Executable recovery integration record R01](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.6-Executable-Recovery-Integration-R01.md) — exact files, pins, nine offline fixture tests and limitations.
- [Recovery R02 candidate](operations/AWX-Recovery-Runbook.md#candidate-execution-procedure) — native Operator backup, protected GnuPG export/import, explicit backup staging finalization and native restore; approved RPO/RTO unchanged. Independent protected copy and key retrieval, actual restored source data/credential validation, controlled restore staging retirement remain required.
- [Application R07/guest R05](installation/AWX-Application-Installation-Guide.md#run-awx-008-r07) and [restart R05/guest R02](installation/AWX-Restart-Persistence-Verification-Guide.md#run-awx-009-r05) — coherent normal/recovery chain, exact trusted archive and actual receipt, no duplicate client installation logic. A.4/A.5 partial installations use archived guides at `03096c3686e37d97d9f6465f76b5f7048a11aeda`; do not mix. Native Windows syntax and clean runtime not executed.

**Next: AWX-CD-001A.7 — Final Verification Remediation.** A.6 implementation candidate, not runtime PASS. A.8 cumulative readback; AWX-CD-001B separately authorized isolated clean install and recovery qualification, including actual staging/data/credential/restore and negative-case evidence, measured RPO/RTO and controlled staging retirement. AWX-CD-002 independent source resolution and packaging, no access to internal repository or original AWX/Ansible/PKI. Preserve reference and PKI sequencing. No customer bundle or operational recovery acceptance.


## 2026-12-28 — AWX-CD-001A.7 final verification remediation

**CD-F06.6–06.8, CD-F08.1–08.2 and consolidated AWX-011/012 approved; development candidate source published, static/source fixture tests PASS, native operation pending.** Baseline `cf4532de7ff37c2e67c98040c5b21753bb10fb24`, [immutable source commit 0677968b5457591d0cad742a8431114578645663](https://github.com/jshealysh/secureheadway-infrastructure/commit/0677968b5457591d0cad742a8431114578645663).

- [Implementation R01](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.7-Final-Verification-Remediation-Implementation-R01.md) — exact pins, nine tests, limitations and dispositions.
- [Final verification and closure R01](installation/AWX-Final-Verification-and-Closure-Guide.md) — current evidence, actual smoke-job record, read-only health observation and confirmed ENV-014–020 cleanup; no separate customer installer or existing revision changes.
- Historical reference PASS is distinct from candidate source checks. No native Windows parsing/execution, live Hyper-V/SSH/AWX, cleanup, restore or customer bundle demonstrated. Restore staging retirement, independent protected recovery and negative-case qualification remain pending; preserve reference and PKI VMs and sequencing.

**Next: AWX-CD-001A.8 — Remediation Reconciliation.** Then separately authorized AWX-CD-001B clean corrected-baseline install and isolated native recovery/cleanup qualification; AWX-CD-002 client bundle and independent release-only resolution. No actual release qualification implied.


## 2026-12-29 — AWX-CD-001A.8 remediation reconciliation

[Reconciliation R01](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.8-Remediation-Reconciliation-R01.md) — **BLOCKED for compatible candidate acceptance.** Reviewed source baseline a16a0d81f3e9dc062a7291a7840f2bace1553107. Forty immutable references (39 unique files) independently matched exact current baseline bytes, recomputed SHA-256 and Git blob; seven nested launcher pins, six guest/controller digests and final probe/library digests matched. All 35 existing offline fixture tests passed; Bash/Python syntax and smoke YAML parsed in Linux. No native Windows PowerShell, VM or AWX execution performed. Original historical reference results preserved.

**CD-A8-F01:** AWX-003V R08 produces 13 VM + 19 OS results (32). AWX-004 R04, AWX-005 R03, AWX-006 R05, AWX-007 R05, AWX-008 R07, AWX-009 R05 and AWX-011/012 R01 still enforce 29. A successful verification will fail the first downstream guard; do not bypass or edit evidence. The reconciliation documents the proposed coordinated consumer revision, dependent references, exact-ID PASS validation and regression fixture. A.8 publication is evidence of the audit, not acceptance of the incompatible chain. No executable revisions changed.

**Next proposed authorization:** AWX-CD-001A.8.1 — Evidence Lineage Correction. Publish new compatible authoritative revisions and rerun A.8. Then separately authorize AWX-CD-001B (isolated clean install, smoke, backup/restore and final verification; native syntax and branch coverage) before AWX-CD-002 release-local resolver and independent bundle testing. CD-F02.2 and CD-F03.3 remain rejected; select >=100 GiB database capacity for full qualification under unchanged downstream constraint. Existing reference AWX/PKI untouched; PKI sequencing unchanged, actual packaging after PKI-010 unless separately revised. Restore-stage retirement, dependency/security checks and independent release delivery remain pending. Historical verification register remains open.


## 2026-12-29 — AWX-CD-001A.8.1 evidence lineage correction

[Implementation and reconciliation R01](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) — **PASS (development source reconciliation only)**. User approved implementation, publication and independent verification. Exact coherent source/fixture commit [b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f](https://github.com/jshealysh/secureheadway-infrastructure/commit/b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f). CD-A8-F01 corrected by AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06 and AWX-011/012 R02. All seven now require exact 32 distinct VM-V01–13 and OS-V01–19 string ID/PASS checks from unchanged AWX-003V R08. Old source and evidence retained; no source modification in place, no changed capacity, dependency, recovery or smoke playbook. Pending/step/current predecessor and closure revisions reconciled; existing guest and recovery utility bytes unchanged.

Source readback matches all 40 guide pin occurrences (39 unique files); 40/40 offline tests passed including five new regression tests. Six Bash/embedded Python guests, Python components and test sources, and original YAML passed available syntax/parse. Native PowerShell fixture published but not executed; 30 script parses and 133 synthetic native cases pending. No infrastructure execution; no actual clean install, job, recovery or closure verification. Reference AWX/PKI unaffected.

**Next authorization:** AWX-CD-001B — Isolated Clean Installation and Recovery Qualification. Validate exact source and native Windows PowerShell before executing, select distinct installation identity and sufficient existing capacity (>=100 GiB DB for end-to-end under unchanged AWX-006 gate), execute AWX-001–012 with actual smoke/recovery evidence and qualify applicable negative/new-host paths. CD-F02.2 and CD-F03.3 remain rejected. Recovery-stage retirement, actual external dependency availability/security and AWX-CD-002 independent release delivery/packaging remain pending. PKI sequencing unchanged; packaging after PKI-010 unless separately revised. The historical A.8 blocker record is preserved, not erased.

## 2026-12-29 — AWX-CD-001B documentation navigation remediation

**User approved CLIENT-015 and documentation-only navigation correction during AWX-CD-001B customer-perspective installation.** The original roadmap used legacy anchors for AWX-001/002/003/003V/SSH-KEY; AWX-003V led to a table row rather than the current verification procedure, and AWX-008/009 were not linked. Completion of a supporting guide required finding the roadmap or next section manually.

- [CLIENT-015](SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-29--approved-independent-documentation-navigation-client-015) and [release documentation acceptance](architecture/Infrastructure-Release-and-Distribution-Design.md#independent-customer-documentation-navigation-client-015-2026-12-29) record the approved requirement and release gate.
- [Section 2.1 — Installation activities](installation/AWX-Installation-Runbook.md#21-installation-activities) now links all 13 activities to current Markdown headings; AWX-003V opens the R08 procedure directly. Current supporting guide substep/launcher links use heading destinations, with prior explicit anchors preserved for existing references. Each activity and guide supplies return and conditional continuation navigation (including optional SSH, web login and the separate recovery guide). Required PASS/stop gates remain intact.
- Historical archive and immutable development-source references remain distinct from relative navigation. No pin, script, playbook, external dependency, procedure body, default, evidence revision or live infrastructure change. Source-level navigation validation is distinct from native installation qualification. Actual client bundle and local VS Code validation without repository access remain pending in AWX-CD-002; the existing development retrieval mechanism is not yet independently executable.
- Prepublication read-only link check: 13/13 roadmap entries linked; 470 relative link occurrences checked across installation documents and changed navigation/requirement links, 396 heading/fragment occurrences, 208 navigation occurrences; zero missing paths or fragments. 97 fenced code blocks byte-identical as fetched, 168 existing explicit anchors retained, and internal development URLs unchanged in current installation/recovery documents (49 visible internal repository link occurrences, retained for provenance/development). No local VS Code rendering or native execution performed.
- Resume the approved operator-led AWX-CD-001B installation at AWX-001 using the current roadmap, reviewing actual applicable host results. Preserve the existing reference and PKI VMs and previously approved sequencing; native Windows/runtime, actual smoke/recovery, backup-stage retirement and release-only qualification are not complete.

## 2026-12-29 — AWX-CD-001B customer dependency documentation remediation

**User approved CLIENT-016 and a documentation-only separation during the operator-led AWX-CD-001B installation.** The existing dependency document mixed customer instructions, detailed provenance and internal engineering decisions/qualification history.

- [CLIENT-016](SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-29--approved-customer-focused-installation-documentation-client-016) and [release documentation design](architecture/Infrastructure-Release-and-Distribution-Design.md#customer-focused-installation-documentation-client-016-2026-12-29) record the approved governing principle and separate release curation/qualification requirement.
- [AWX External Dependencies](architecture/AWX-External-Dependencies.md) now lists host/guest prerequisites, required versions/capabilities, existing-software reuse, how to resolve missing prerequisites, and automatically installed components with relative links to the authoritative procedures. The conditional gdisk and PyYAML procedure remains active with its original code and controls; other absent base capabilities require resolution before proceeding. No internal repository links or engineering approval/history/qualification text is needed in this customer document.
- [Internal AWX External Dependency Engineering Reference](architecture/AWX-External-Dependency-Engineering-Reference.md) retains the complete original R01 inventory verbatim from `390e94614e59c37f63cbda3b4e4d4863e568258c`, including all original hashes, immutable image pins, signed-package controls, source provenance, historical qualification limitations and change gates. It is not an additional execution path and must not be required client documentation. Internal A.4 references are redirected to the retained engineering inventory. The runbook overview points to the customer list.
- All existing script, playbook, dependency identities, version floors, verification gates, historical runtime evidence, PKI sequence and reference infrastructure remain unchanged. Actual upstream availability/security review, native installation and recovery qualification, and packaging/verification without internal repository access remain pending. Other customer-facing guides will be corrected incrementally as genuine issues are found; this does not claim complete client-ready documentation.
- Prepublication source checks: 31 customer relative link occurrences and 54 total affected/inbound relative links checked (37 fragment occurrences), zero missing paths/anchors. All 26 distinct original SHA-256 strings and complete original inventory preserved; all 3 active conditional Ubuntu script blocks unchanged. No Secure Headway repository links in the customer dependency document. New Windows OpenSSH client missing-feature instruction is a documented Windows Optional Features action, not a new installation script or runtime assertion. No native execution or local packaged-document rendering performed.
- Resume AWX-CD-001B at the current installation activity using the [installation roadmap](installation/AWX-Installation-Runbook.md#21-installation-activities).


## 2026-12-29 — AWX-CD-001B customer runbook cleanup

Customer-focused documentation under CLIENT-016: [active runbook](installation/AWX-Installation-Runbook.md), [preserved engineering reference](history/AWX-Installation-Runbook-Engineering-Reference.md), [retired hardware verification](history/AWX-Hardware-Verification.md), and [migration register](history/AWX-Documentation-Migration-Register.md). Corrected outdated Git acquisition and AWX-007/008/011–012 revision references; clarified existing AWX-006 capacity gate without modifying the existing configuration defaults or constraints. All executable components and existing security controls are unchanged. Independent publication verification is a documentation/source check only; AWX-CD-001B native execution and AWX-CD-002 distribution qualification remain distinct. Continue isolated installation following the activity roadmap and record actual results; do not execute against existing reference or PKI VMs.


## 2026-12-30 — CLIENT-017 local installation component resolution

User approved [CLIENT-017 and CLIENT-017.1–017.9](SecureHeadway-Ansible-AWX-Implementation-Approach.md#2026-12-30--approved-local-installation-component-resolution-client-017), revised implementation roadmap and early AWX-only qualification bundle. [Release/distribution design](architecture/Infrastructure-Release-and-Distribution-Design.md) and [remediation plan sequencing addendum](AWX-Client-Distribution/Archive/Implementation-Assessment/AWX-Existing-Implementation-Remediation-Plan-R02.md) reconciled. A.9 source impact, proposed local resolution contract and acceptance tests are documented in [AWX-CD-001A.9 review R01](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.9-Local-Component-Resolution-Review-R01.md); the detailed implementation was approved and is now documented in [A.9 implementation R01](AWX-Client-Distribution/Archive/Remediation/AWX-CD-001A.9-Local-Component-Resolution-Implementation-R01.md). Source reconciliation and independent static checks PASS; native fixture execution remains pending. The package must resolve the preserved exact smoke SCM revision guard before qualification. Build the AWX-only qualification bundle in AWX-CD-002 after A.9 component reconciliation; resume AWX-CD-001B using that identical local bundle, not the prior GitHub-based execution path. Existing applicable host checks may be reused; AWX-001.2 execution result remains to be confirmed if not already retained. No host, VM, credential or PKI changes, no actual package generated, no runtime qualification and no commercial release approval. Combined release after applicable PKI-010 and release gates. Protect existing reference VMs and private evidence.


## 2026-12-30 — CLIENT-017.10 automated installation integrity verification

Approved and implemented in the authoritative installation runbook. Required first initialization automatically authenticates the manifest and launcher from the trusted Git revision or signed release metadata, validates all local components and enables the current session only on success. No manual checksums, staging or duplicated installation logic. All 40 executable component bytes unchanged; native Windows qualification and actual customer release signing/qualification remain pending. See [implementation R01](AWX-Client-Distribution/Archive/Remediation/AWX-Automated-Integrity-Implementation-R01.md) and [qualification R04](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R04.md).


## 2026-12-30 — AWX-001.1.1 XML extraction remediation

The user approved the narrow diagnostic correction after a native qualification run reached read-only event collection but failed on a missing XML-adapted #text property under strict mode. R04 uses XML DOM selection, named data attributes and InnerText; empty and missing fields remain blank. Launcher R04 and manifest R05 pin the two revised diagnostic files; 37 other executable components are unchanged. Historical R03 scripts and R04 qualification record remain intact. No customer-specific event data, machine identifiers or device details published. See [implementation and test record](AWX-Client-Distribution/Archive/Remediation/AWX-001.1.1-XML-Remediation-R01.md) and [qualification R05](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R05.md). Native corrected runtime verification pending; do not infer host health from collection PASS.


## 2026-12-30 — CLIENT-017.11 automatic installation source authentication

Approved after a qualification revision update correctly rejected a stale session manifest digest. Launcher R05 performs a fresh source authentication for each invocation and no longer consumes manually supplied or cached manifest hashes. The current installation roadmap requires only the trusted local source and elevated PowerShell; no initialization block. Manifest R06, 39 unchanged associated components, 26 unchanged activity mappings and existing guards retained. The corrected optional hardware diagnostic R04 remains unchanged and awaits the actual native rerun. See [qualification R06](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R06.md) and [implementation record](AWX-Client-Distribution/Archive/Remediation/AWX-Automatic-Source-Authentication-Implementation-R01.md). Package publisher certificate and independent entrypoint authentication remain release gates; no customer distribution or infrastructure modifications.


## 2026-12-30 — CLIENT-016 AWX-002.2.2 customer documentation cleanup

User approved removal of optional B.3 inspection from customer procedure and retention of `-InspectSource` for engineering use. R07 revises the Ubuntu preparation guide only within the manifest; all 40 executable component bytes and 26 activity mappings remain unchanged. Adjacent authentication instructions and illustrative completion markers match launcher R05 and invocation R02. Native R06 source inspection was observed PASS with no activity execution; no capability PASS claimed. See [engineering note](AWX-Client-Distribution/Archive/Remediation/AWX-002.2.2-Engineering-Source-Inspection-R01.md) and [qualification R07](AWX-Client-Distribution/Archive/Previous-Qualification-Revisions/AWX-Local-Qualification-R07.md). No private host data published.
