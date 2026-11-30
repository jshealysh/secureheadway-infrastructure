# Hyper-V external switch migration and AWX connectivity recovery

Date: 2026-11-30 | Workstream: AWX-011A–AWX-011B.7 | Status: PARTIAL PASS — recovery pending

## 1. Purpose and evidence policy

This learning runbook explains the incident, the commands, the reasoning and the observed results. Scripts below are annotated reproductions of the session commands; comments have been added for education. Where a script was proposed but no execution output was supplied, it is explicitly marked unverified. Output excerpts are selected from the supplied console evidence, not fabricated. No credentials are included. Private LAN addresses are retained for reproducibility; hardware MAC and switch GUID are omitted from this public document (the original migration script used the captured GUID).

## 2. Networking concepts and architecture

A physical NIC provides an Ethernet link to the LAN. An external Hyper-V switch is a Layer 2 software switch bound to a particular physical NIC. VM virtual NICs attach to the logical switch, not directly to the physical NIC. With AllowManagementOS enabled, Windows also has a management virtual NIC (vEthernet). Host TCP/IP settings belong on that management NIC when the external switch shares the physical adapter.

The switch GUID identifies the logical switch; its name is a human-readable label. Rebinding the existing switch preserves its identity. Deleting and recreating it would require reconnecting dependent VM NICs. Preserving the switch GUID does not guarantee that Windows preserves IP addresses, routes, DNS or protocol bindings during the underlying NIC transition.

| Component | Value |
|---|---|
| LAN | 172.16.0.0/24 |
| Gateway | 172.16.0.1 |
| Development workstation | 172.16.0.14 |
| Hyper-V host | 172.16.0.11 |
| AWX VM | 172.16.0.17 |
| Original physical uplink | Ethernet 2 — Intel I226-V (2.5 Gbps capable) |
| New physical uplink | Ethernet — Marvell AQtion 10Gbit (negotiated 1 Gbps) |
| Logical switch | Public Virtual Switch, External, management OS enabled |
| AWX access | SSH local forwarding, 127.0.0.1:18080 to 10.43.152.163:80 via 172.16.0.17:22 |

The cable was moved from Intel to Marvell. Windows had an active LAN connection on Marvell, but Hyper-V remained bound to Intel, which had no carrier. A running VM and a virtual NIC status of OK do not prove external network reachability.

```mermaid
flowchart TD
 LAN[Physical LAN] --> M[Marvell Ethernet: link up]
 M --> H[Windows host: 172.16.0.11]
 LAN -. disconnected .-> I[Intel Ethernet 2: no link]
 I --> S[Public Virtual Switch]
 S --> A[AWX VM: 172.16.0.17]
```

Target architecture (switch binding and host IP confirmed; functional recovery pending):

```mermaid
flowchart TD
 LAN[LAN / gateway 172.16.0.1] --> M[Marvell physical Ethernet]
 M --> S[Existing Public Virtual Switch]
 S --> V[Management vEthernet]
 V --> H[Windows host 172.16.0.11]
 S --> A[AWX VM 172.16.0.17]
 S --> O[Other dependent VM NICs]
```

## 3. AWX-011A — Diagnose tunnel from development workstation

Run in Windows PowerShell on 172.16.0.14. Read-only.

```powershell
Write-Host "=== BEGIN AWX-011A: SSH Tunnel Verification ==="
Write-Host "Target: Windows 11 Development Workstation"
# Check whether the remote SSH TCP port is reachable.
Write-Host "`n--- Verify AWX VM SSH Connectivity ---"
Test-NetConnection -ComputerName 172.16.0.17 -Port 22
# A local listener must exist before a browser can connect.
Write-Host "`n--- Verify Local Tunnel Listener ---"
Get-NetTCPConnection -LocalPort 18080 -State Listen -ErrorAction SilentlyContinue |
    Format-Table LocalAddress, LocalPort, State, OwningProcess
# Test TCP independently of HTTP and the browser.
Write-Host "`n--- Verify Local Tunnel Connectivity ---"
Test-NetConnection -ComputerName 127.0.0.1 -Port 18080
# Test AWX's unauthenticated ping endpoint through the tunnel.
Write-Host "`n--- Verify AWX API Response ---"
curl.exe --connect-timeout 5 --max-time 15 http://127.0.0.1:18080/api/v2/ping/
Write-Host "`n=== END AWX-011A: SSH Tunnel Verification ==="
```

**Actual: FAIL.** SSH TCP false; ping DestinationHostUnreachable; source 172.16.0.14; no local listener; local TCP false; curl error 7. Loopback ping true does not prove a TCP service exists. This places the first observed failure upstream of AWX HTTP. It does not establish an AWX application fault.

## 4. AWX-011B — Host investigation

The initial AWX-011B script and expanded AWX-011B.1 script were proposed, but their complete outputs were not supplied. The user instead provided Windows IP configuration: Public Virtual Switch media disconnected; physical Ethernet 172.16.0.11/24, gateway 172.16.0.1; MGMT 172.16.30.2/24. The following are the proposed diagnostic commands (grouped for readability; not claimed as executed in this exact grouping).

```powershell
# Run on the Hyper-V host as administrator. Read-only.
Get-VM -Name "ubuntu-awx-01" |
    Format-List Name, State, Status, Uptime, CPUUsage, MemoryAssigned
# Inspect the virtual NIC and its logical switch attachment.
Get-VMNetworkAdapter -VMName "ubuntu-awx-01" |
    Format-List Name, SwitchName, Status, Connected, MacAddress, IPAddresses
# Inspect logical switches and physical adapter bindings.
Get-VMSwitch | Format-Table Name, SwitchType, NetAdapterInterfaceDescription
Get-VMSwitch | Format-List Name, SwitchType, NetAdapterInterfaceDescription, AllowManagementOS
Get-NetAdapter -Physical | Format-Table Name, InterfaceDescription, Status, LinkSpeed
Get-NetAdapter | Format-Table Name, Status, LinkSpeed
# vms_pp is the Hyper-V Extensible Virtual Switch protocol binding.
Get-NetAdapterBinding -ComponentID vms_pp | Format-Table Name, DisplayName, Enabled
Get-VM | Format-Table Name, State, Status, Uptime
Test-NetConnection -ComputerName 172.16.0.17 -Port 22
```

### AWX-011B.2 — Power state verification

```powershell
Write-Host "=== BEGIN AWX-011B.2: VM Power State Verification ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
# Rule out a powered-off VM before changing networking.
Get-VM | Format-Table Name, State, Status, Uptime -AutoSize
Write-Host "=== END AWX-011B.2: VM Power State Verification ==="
```

**Actual: PASS for power state only.** ubuntu-awx-01 Running, Operating normally, uptime 02:23:23.5460000. All other listed VMs Off. AWX is independent of the other VMs. A graceful sudo reboot was suggested, but no reboot evidence was supplied.

### AWX-011B.3 — Virtual switch verification

```powershell
Write-Host "=== BEGIN AWX-011B.3: Virtual Switch Verification ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
# Inspect the VM's NIC; empty IPAddresses alone is not proof of missing guest IP.
Get-VMNetworkAdapter -VMName "ubuntu-awx-01" |
    Format-List Name, SwitchName, Status, MacAddress, IPAddresses
# Identify the actual physical NIC selected for the external switch.
Get-VMSwitch -Name "Public Virtual Switch" |
    Format-List Name, SwitchType, NetAdapterInterfaceDescription, AllowManagementOS
# Compare physical carrier state and negotiated link speed.
Get-NetAdapter -Physical |
    Format-Table Name, InterfaceDescription, Status, LinkSpeed
# Confirm which physical NIC has the switch protocol enabled.
Get-NetAdapterBinding -ComponentID vms_pp |
    Format-Table Name, DisplayName, Enabled
# Test from the host, eliminating the development workstation as the only cause.
Test-NetConnection -ComputerName 172.16.0.17 -Port 22
Write-Host "`n=== END AWX-011B.3: Virtual Switch Verification ==="
```

**Actual: FAIL.** VM NIC Public Virtual Switch, Status {Ok}, IPAddresses {}. Switch External, Intel(R) Ethernet Controller I226-V, AllowManagementOS True. Ethernet (Marvell) Up 1 Gbps; Ethernet 2 (Intel) Disconnected 0 bps. vms_pp True on Ethernet 2, False on Ethernet. Host SSH test false, DestinationHostUnreachable, source 172.16.0.11.

### AWX-011B.4 — Root cause and corrective decision

User confirmed physically moving the cable. Options were reconnect Intel or rebind existing switch to Marvell. User approved Marvell. Rebinding avoids deleting the switch and reconnecting seven dependent VM NICs. It may interrupt host networking; perform locally, not over RDP. Do not change unrelated APP/DB/MGMT switches.

## 5. AWX-011B.5 — Capture pre-change baseline

```powershell
Write-Host "=== BEGIN AWX-011B.5: Pre-Migration Network Configuration ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
# Record physical NIC identity, carrier and interface index.
Get-NetAdapter -Name "Ethernet" |
    Format-List Name, InterfaceDescription, Status, LinkSpeed, InterfaceIndex
# Record IP and whether it is manual or DHCP-assigned.
Get-NetIPAddress -InterfaceAlias "Ethernet" -AddressFamily IPv4 |
    Format-List IPAddress, PrefixLength, PrefixOrigin, SuffixOrigin
# Capture the default route independently of the IP address.
Get-NetRoute -InterfaceAlias "Ethernet" -DestinationPrefix "0.0.0.0/0" |
    Format-List NextHop, RouteMetric, InterfaceIndex
# Capture DNS independently of routing.
Get-DnsClientServerAddress -InterfaceAlias "Ethernet" |
    Format-List InterfaceAlias, AddressFamily, ServerAddresses
Get-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4 |
    Format-List InterfaceAlias, Dhcp, ConnectionState
# Record the switch GUID and all VM attachments for comparison.
Get-VMSwitch -Name "Public Virtual Switch" |
    Format-List Name, Id, SwitchType, NetAdapterInterfaceDescription, AllowManagementOS
Get-VM | Get-VMNetworkAdapter |
    Format-Table VMName, Name, SwitchName, Status -AutoSize
Write-Host "`n=== END AWX-011B.5: Pre-Migration Network Configuration ==="
```

**Actual: PASS.** Marvell Up, 1 Gbps, index 23. IPv4 172.16.0.11/24 Manual, DHCP Disabled, gateway 172.16.0.1 metric 0, IPv4 DNS 8.8.8.8, no IPv6 DNS listed. Original switch GUID captured, External, Intel, management OS True.

| VM | NIC | Switch |
|---|---|---|
| k8s-control-01 | Network Adapter | Public Virtual Switch |
| k8s-worker-01 | Network Adapter | Public Virtual Switch |
| k8s-worker-02 | Network Adapter | Public Virtual Switch |
| OPNsense | WAN | Public Virtual Switch |
| OPNsense | APP | vSwitch-APP |
| OPNsense | DB | vSwitch-DB |
| OPNsense | MGMT | vSwitch-MGMT |
| TimeScaleDB Host | Network Adapter | Public Virtual Switch |
| Ubuntu_Nginx | Network Adapter | vSwitch-APP |
| ubuntu-awx-01 | Network Adapter | Public Virtual Switch |
| Ubuntu-Github-Runner | Network Adapter | vSwitch-MGMT |
| ubuntu-pki-01 | Network Adapter | Public Virtual Switch |
| Ubuntu-TimescaleDB | Network Adapter | vSwitch-DB |
| Ubuntu-WebAPI | Network Adapter | vSwitch-APP |
| Ubuntu-Website | Network Adapter | vSwitch-APP |

## 6. AWX-011B.6 — Rebind existing switch

**Historical script, not a command to rerun now.** Administrator PowerShell at physical console. The original used the exact GUID from B.5; substitute the independently captured GUID if adapting this script for a future incident. No switch deletion.

```powershell
Write-Host "=== BEGIN AWX-011B.6: Public Virtual Switch Migration ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
try {
    # Stop on cmdlet errors so dependent operations do not continue blindly.
    $ErrorActionPreference = "Stop"
    $SwitchName = "Public Virtual Switch"
    $TargetAdapter = "Ethernet"
    $ExpectedSwitchId = "<GUID captured in AWX-011B.5>"
    # Validate identity before touching the switch.
    $Switch = Get-VMSwitch -Name $SwitchName
    if ($Switch.Id.ToString() -ne $ExpectedSwitchId) {
        throw "Virtual switch ID does not match expected ID."
    }
    # Refuse to bind to a disconnected or unexpected physical adapter.
    $Adapter = Get-NetAdapter -Name $TargetAdapter
    if ($Adapter.Status -ne "Up") {
        throw "Target physical adapter is not operational."
    }
    if ($Adapter.InterfaceDescription -ne "Marvell AQtion 10Gbit Network Adapter") {
        throw "Target physical adapter description does not match."
    }
    # Change the existing switch uplink and keep management OS access.
    Set-VMSwitch -Name $SwitchName -NetAdapterName $TargetAdapter -AllowManagementOS $true
    # Allow time for Windows networking to settle.
    Start-Sleep -Seconds 15
    $Switch = Get-VMSwitch -Name $SwitchName
    $Switch | Format-List Name, Id, SwitchType, NetAdapterInterfaceDescription, AllowManagementOS
    if ($Switch.Id.ToString() -ne $ExpectedSwitchId) {
        throw "Virtual switch identity changed."
    }
    if ($Switch.NetAdapterInterfaceDescription -ne $Adapter.InterfaceDescription) {
        throw "Virtual switch binding does not match target adapter."
    }
    # Inspect host NIC status and IPv4 placement after the change.
    Get-NetAdapter | Format-Table Name, Status, LinkSpeed -AutoSize
    Get-NetIPAddress -AddressFamily IPv4 |
        Format-Table InterfaceAlias, IPAddress, PrefixLength, PrefixOrigin -AutoSize
    # This query threw because no default route existed.
    Get-NetRoute -DestinationPrefix "0.0.0.0/0" |
        Format-Table InterfaceAlias, NextHop, RouteMetric -AutoSize
    # These subsequent checks did not run in the observed execution.
    Get-DnsClientServerAddress -AddressFamily IPv4 |
        Format-Table InterfaceAlias, ServerAddresses -AutoSize
    Get-VM | Get-VMNetworkAdapter |
        Format-Table VMName, Name, SwitchName, Status -AutoSize
    Write-Host "SWITCH MIGRATION: PASS" -ForegroundColor Green
    Write-Host "HOST NETWORK ACCEPTANCE: PENDING"
}
catch {
    Write-Host "SWITCH MIGRATION: FAIL" -ForegroundColor Red
    Write-Host $_.Exception.Message
}
finally {
    Write-Host "=== END AWX-011B.6: Public Virtual Switch Migration ==="
}
```

**Actual: PARTIAL PASS.** Same switch GUID; Marvell binding verified; External and management OS True. Ethernet and vEthernet (Public Virtual Switch) Up at 1 Gbps. Host IP 172.16.0.11/24 Manual on vEthernet; MGMT 172.16.30.2 unchanged. No default route found:

> SWITCH MIGRATION: FAIL
> No MSFT_NetRoute objects found with property 'DestinationPrefix' equal to '0.0.0.0/0'. Verify the value of the property and retry.

The catch label was too broad: the switch migration succeeded, but host network acceptance failed. DNS and VM assignment checks did not execute. Do not repeat the rebind.

### Why the gateway disappeared

Hyper-V had to change protocol bindings on the Marvell NIC and provide host networking through the management vEthernet NIC. Windows stores addresses, routes and DNS separately. The IP address was transferred, but the default route was not present afterward. The exact internal Windows mechanism was not investigated. The evidence proves the missing route, not a specific Windows defect.

A /24 address provides an on-link route for local peers. The default route 0.0.0.0/0 is the fallback for destinations without a more specific route. Missing it may prevent internet access even when local SSH works. DNS resolves names; it is not a substitute for routing.

## 7. AWX-011B.7 — Restore gateway and DNS (prepared, not yet verified)

Run locally as administrator. This is the previously supplied correction, annotated; it has not been confirmed executed. It restores the captured values, not new network policy.

```powershell
Write-Host "=== BEGIN AWX-011B.7: Restore Host Gateway and DNS ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
try {
    $ErrorActionPreference = "Stop"
    $Interface = "vEthernet (Public Virtual Switch)"
    $ExpectedIP = "172.16.0.11"
    $Gateway = "172.16.0.1"
    $DNS = "8.8.8.8"
    # Validate adapter and IP before modifying any routing.
    $Adapter = Get-NetAdapter -Name $Interface
    if ($Adapter.Status -ne "Up") {
        throw "Public Virtual Switch adapter is not operational."
    }
    $IP = Get-NetIPAddress -InterfaceAlias $Interface -AddressFamily IPv4 -IPAddress $ExpectedIP
    if ($IP.PrefixLength -ne 24) { throw "Unexpected IPv4 subnet prefix." }
    $IP | Format-List InterfaceAlias, IPAddress, PrefixLength, PrefixOrigin
    $IPInterface = Get-NetIPInterface -InterfaceAlias $Interface -AddressFamily IPv4
    if ($IPInterface.Dhcp -ne "Disabled") { throw "Unexpected DHCP configuration." }
    # Only create the default route if absent. Do not overwrite an unexpected gateway.
    $ExistingRoute = Get-NetRoute -InterfaceAlias $Interface -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue
    if (-not $ExistingRoute) {
        New-NetRoute -InterfaceAlias $Interface -DestinationPrefix "0.0.0.0/0" -NextHop $Gateway -RouteMetric 0 | Out-Null
        Write-Host "Default gateway restored."
    }
    elseif ($ExistingRoute.NextHop -contains $Gateway) {
        Write-Host "Correct default gateway already exists."
    }
    else { throw "Unexpected default gateway exists." }
    # Restore the original static DNS server.
    Set-DnsClientServerAddress -InterfaceAlias $Interface -ServerAddresses $DNS
    # Inspect resulting configuration rather than assuming success.
    Get-NetIPConfiguration -InterfaceAlias $Interface |
        Format-List InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer
    Get-NetRoute -InterfaceAlias $Interface -DestinationPrefix "0.0.0.0/0" |
        Format-Table InterfaceAlias, NextHop, RouteMetric -AutoSize
    Get-DnsClientServerAddress -InterfaceAlias $Interface -AddressFamily IPv4 |
        Format-List InterfaceAlias, ServerAddresses
    # Test local gateway and AWX SSH, then external DNS.
    $GatewayOK = Test-Connection -ComputerName $Gateway -Count 2 -Quiet
    Write-Host "Gateway reachable: $GatewayOK"
    $SSHOK = Test-NetConnection -ComputerName 172.16.0.17 -Port 22 -InformationLevel Quiet
    Write-Host "AWX SSH reachable: $SSHOK"
    Resolve-DnsName github.com -Server $DNS -Type A |
        Format-Table Name, Type, IPAddress -AutoSize
    if ($GatewayOK -and $SSHOK) {
        Write-Host "HOST NETWORK VERIFICATION: PASS" -ForegroundColor Green
    }
    else { Write-Host "HOST NETWORK VERIFICATION: FAIL" -ForegroundColor Red }
}
catch {
    Write-Host "HOST NETWORK VERIFICATION: FAIL" -ForegroundColor Red
    Write-Host $_.Exception.Message
}
finally {
    Write-Host "=== END AWX-011B.7: Restore Host Gateway and DNS ==="
}
```

Limitations: this script is not a complete acceptance gate. It does not reject multiple default routes if one matches, explicitly assert the DNS list, check route persistence after reboot, verify HTTPS access, or compare VM assignments. ICMP may be blocked even when routing works. It tests explicit DNS server resolution, not the system resolver. These are future improvements, not observed failures.

## 8. Remaining acceptance checks

| Check | Status |
|---|---|
| Root cause identified | PASS |
| Baseline captured | PASS |
| Existing switch identity and Marvell binding | PASS |
| Host IP and prefix | PASS |
| Default route | FAIL at B.6; B.7 pending |
| DNS | Pending |
| All VM assignments compared to baseline | Pending |
| SSH from host and development workstation | Pending |
| MobaXterm listener and AWX API | Pending |
| K3s, PostgreSQL and AWX health | Pending |
| Route/DNS persistence after restart | Pending |

Next: obtain B.7 output; compare assignments; rerun AWX-011A from development workstation with tunnel restarted. Verify guest and application health only after SSH is restored. Suggested read-only guest checks (not executed in this incident):

```bash
# On ubuntu-awx-01, after SSH access is restored.
ip -br address
ip route
sudo systemctl is-active k3s
sudo k3s kubectl get nodes
sudo k3s kubectl -n awx get pods,svc,pvc
findmnt /var/lib/awx-postgresql
```

Check current AWX service IP before relying on the previously verified tunnel destination. Do not expose AWX directly or change firewall rules to bypass the diagnosis. No intentional changes were made to Ubuntu, K3s, AWX, PostgreSQL, SSH or the other virtual switches.

## 9. Lessons for automation

- Separate physical carrier, logical switch, host Layer 3 configuration, guest networking, TCP and application health.
- Capture baseline before mutation, preserve logical resource identity, and compare actual state afterward.
- Distinguish mutation success from acceptance success; report partial changes even when later checks fail.
- Treat missing routes as explicit failed checks, not unhandled exceptions that suppress remaining evidence.
- Make repairs idempotent and reject unexpected state; preserve failure evidence and use a nonzero exit status in automated gates (the historical scripts print status but do not explicitly return nonzero on caught failure).
- Require local-console access and explicit approval for physical uplink changes; do not automatically select another NIC solely because it is Up.
- Verify persistent configuration and application health before accepting a milestone. Publish sanitized evidence, Markdown, diagrams and reports; never publish secrets.
- A 10 Gbps capable NIC negotiating 1 Gbps is not a failure by itself; actual speed depends on the peer, cable and negotiation.

Continuation: AWX-011B.7. The reporting framework workstream remains blocked on verified AWX recovery. This document is an incident learning runbook, not the final AWX cumulative installation checkpoint.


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
