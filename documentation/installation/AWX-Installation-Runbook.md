# Secure Headway — AWX Installation Runbook

Status: incremental review draft | 2026-12-02 | AWX-012C.3.1

## 1. Infrastructure planning and preflight (AWX-001 / AWX-002A–B)

### 1.1 Scope and prerequisites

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
| Platform | Ubuntu 24.04 LTS, single-node K3s, AWX Operator |
| Database | Dedicated AWX PostgreSQL |

### 1.2 Historical evidence

Source: [Current State Index](../current-state-index.md), blob a981bd352a2aa6da1a06fdb9bd5504f0f9137c3f, entries AWX planning decision, AWX-002 CPU and memory approval and AWX-002B, dated 2026-11-22.

| Step | Recorded observation | Historical result |
|---|---|---|
| AWX-001 | 11 VMs, 14 NICs inventoried | PASS |
| AWX-002A | VM name available; no static MAC collision | PASS |
| AWX-002B | Free RAM 87.61 GiB; external switch confirmed | PASS |
| AWX-002B | C: free 1650.26 GiB; E: free 3547.31 GiB | PASS for resource availability |
| AWX-002B | Default VM and VHDX paths observed | Inventory only |

These are recorded summaries, not verbatim console output. Exact original scripts and full stdout have not been recovered. Historical resource availability does not establish present capacity or concurrent-cluster sizing.

### 1.3 Reconstructed read-only preflight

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

### 1.4 Independent acceptance gates

- Confirm expected host and external switch, available VM name and MAC, and no existing disk path.
- Confirm static IP allocation independently using DHCP/reservation records and network administrator review. Lack of ping response is not proof of availability.
- Confirm MAC does not overlap the dynamic pool or other physical/virtual systems.
- Confirm adequate concurrent-cluster capacity and storage headroom beyond minimum allocations.
- Record actual timestamp, target, script revision, complete sanitized output and result. A script PASS alone does not satisfy the manual gates.
- Stop on any failure; preserve evidence. No automatic teardown or remediation.

### 1.5 Documentation status

Historical planning/preflight PASS as recorded above. Reconstructed script not executed. User review and cross-document validation pending. No infrastructure changes. Next section: AWX-012C.3.2, Ubuntu autoinstall and NoCloud.

References: [Architecture](../architecture/AWX-Architecture.md), [Configuration baseline](../configuration/AWX-Configuration-Baseline.md), [Implementation Approach](../SecureHeadway-Ansible-AWX-Implementation-Approach.md).

## Publication issue register

DOC-PUB-001 — 2026-12-02 — Original AWX-012C.3 full-document GitHub creation blocked by OpenAI tool safety check; exact triggering text unknown. Subsequent fetch returned HTTP 404. No infrastructure impact. The earlier local procedural draft is not accepted as a complete rebuild runbook. This independently scoped planning section is new documentation, not a replay of the blocked request.
