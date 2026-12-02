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

## 8. Historical acceptance checks at B.6 (see section 11 for current status)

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


## 10. Additional validation scripts — complete session commands

The following scripts reproduce the commands supplied in the session, including comments and markers. B.7A, B.8 and B.11 were executed; B.11A was proposed and deferred. These are read-only checks, not automated exit-code gates.

### 10.1 AWX-011B.7A — Host network verification

Target: Hyper-V host 172.16.0.11, administrator PowerShell. Expected: host IP .11, gateway .1, metric 0, DNS 8.8.8.8, gateway replies, SSH TCP 22 and GitHub TCP 443 successful, DNS resolution successful.

```powershell
Write-Host "=== BEGIN AWX-011B.7A: Host Network Verification ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"

$Interface = "vEthernet (Public Virtual Switch)"

# Display the current host IP address, subnet,
# default gateway and DNS configuration.
Write-Host "`n--- Current IP Configuration ---"

Get-NetIPConfiguration -InterfaceAlias $Interface |
    Format-List InterfaceAlias, IPv4Address,
                IPv4DefaultGateway, DNSServer

# Check whether a default route currently exists.
# SilentlyContinue prevents a missing route from
# interrupting the remaining diagnostic checks.
Write-Host "`n--- Default Route ---"

$Routes = Get-NetRoute `
    -InterfaceAlias $Interface `
    -DestinationPrefix "0.0.0.0/0" `
    -ErrorAction SilentlyContinue

if ($Routes) {
    $Routes |
        Format-Table InterfaceAlias, NextHop,
                     RouteMetric -AutoSize
}
else {
    Write-Host "DEFAULT ROUTE: MISSING" -ForegroundColor Red
}

# Display the configured IPv4 DNS servers.
Write-Host "`n--- DNS Configuration ---"

Get-DnsClientServerAddress `
    -InterfaceAlias $Interface `
    -AddressFamily IPv4 |
    Format-List InterfaceAlias, ServerAddresses

# Verify connectivity to the physical LAN gateway.
Write-Host "`n--- Gateway Connectivity ---"

Test-Connection -ComputerName 172.16.0.1 -Count 2

# Verify that the host can reach the AWX SSH service.
Write-Host "`n--- AWX SSH Connectivity ---"

Test-NetConnection -ComputerName 172.16.0.17 -Port 22

# Verify DNS resolution using the system resolver.
Write-Host "`n--- DNS Resolution ---"

Resolve-DnsName github.com -Type A -ErrorAction Continue

# Verify external HTTPS TCP connectivity.
Write-Host "`n--- External Connectivity ---"

Test-NetConnection -ComputerName github.com -Port 443

Write-Host "`n=== END AWX-011B.7A: Host Network Verification ==="
```

Actual evidence (selected fields, identifiers omitted):

```text
InterfaceAlias: vEthernet (Public Virtual Switch)
IPv4Address: {172.16.0.11}
NextHop: 172.16.0.1
RouteMetric: 0
ServerAddresses: {8.8.8.8}
Gateway replies: 3 ms, 5 ms
AWX RemoteAddress: 172.16.0.17
PingSucceeded: False
TcpTestSucceeded: True
RemotePort: 22
InterfaceIndex: 55
SourceAddress: 172.16.0.11
Name: github.com
QueryType: A
TTL: 60
IP4Address: 140.82.112.3
GitHub RemotePort: 443
PingSucceeded: False
TcpTestSucceeded: True
NameResolutionSucceeded: True
```

Assessment: PASS. ICMP and TCP are distinct protocols; failed ping does not negate successful TCP. DNS and routing are verified functionally; TCP 443 alone does not prove TLS/HTTP. Some output appeared after END because of PowerShell formatting; B.8 uses Out-Host to flush formatted results. B.7 repair execution itself is not confirmed. No additional repair required.

### 10.2 AWX-011B.8 — VM network assignment verification

Target: Hyper-V host 172.16.0.11, administrator PowerShell. Expected 15 adapters, 7 public, 4 APP, 2 DB, 2 MGMT, zero differences. This compares desired state with observed state without starting VMs.

```powershell
Write-Host "=== BEGIN AWX-011B.8: VM Network Assignment Verification ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"

# Define the expected network adapter assignments
# using the baseline captured before the migration.
#
# Each entry contains:
#   VMName     - Name of the virtual machine
#   Name       - Name of its virtual network adapter
#   SwitchName - Virtual switch it must be connected to

$Expected = @(
    "k8s-control-01|Network Adapter|Public Virtual Switch"
    "k8s-worker-01|Network Adapter|Public Virtual Switch"
    "k8s-worker-02|Network Adapter|Public Virtual Switch"
    "OPNsense|WAN|Public Virtual Switch"
    "OPNsense|APP|vSwitch-APP"
    "OPNsense|DB|vSwitch-DB"
    "OPNsense|MGMT|vSwitch-MGMT"
    "TimeScaleDB Host|Network Adapter|Public Virtual Switch"
    "Ubuntu_Nginx|Network Adapter|vSwitch-APP"
    "ubuntu-awx-01|Network Adapter|Public Virtual Switch"
    "Ubuntu-Github-Runner|Network Adapter|vSwitch-MGMT"
    "ubuntu-pki-01|Network Adapter|Public Virtual Switch"
    "Ubuntu-TimescaleDB|Network Adapter|vSwitch-DB"
    "Ubuntu-WebAPI|Network Adapter|vSwitch-APP"
    "Ubuntu-Website|Network Adapter|vSwitch-APP"
)

# Retrieve all virtual machine network adapters.
# This includes adapters belonging to powered-off VMs.
$ActualAdapters = @(
    Get-VM -ErrorAction Stop |
        Get-VMNetworkAdapter -ErrorAction Stop
)

Write-Host "`n--- Current VM Network Assignments ---"

# Out-Host forces the formatted results to be displayed
# before continuing to the next section.
$ActualAdapters |
    Sort-Object VMName, Name |
    Format-Table VMName, Name, SwitchName, Status -AutoSize |
    Out-Host

# Convert the actual configuration into the same
# format used by our expected baseline.
$Actual = @(
    $ActualAdapters | ForEach-Object {
        "$($_.VMName)|$($_.Name)|$($_.SwitchName)"
    }
)

Write-Host "`n--- Baseline Comparison ---"

# Compare-Object identifies differences between
# the expected and actual configurations.
#
# <= means an expected assignment is missing.
# => means an unexpected assignment exists.
$Differences = @(
    Compare-Object `
        -ReferenceObject $Expected `
        -DifferenceObject $Actual
)

# Count adapters attached to the external switch.
$PublicSwitchCount = @(
    $ActualAdapters |
        Where-Object {
            $_.SwitchName -eq "Public Virtual Switch"
        }
).Count

Write-Host "Expected adapter count: $($Expected.Count)"
Write-Host "Actual adapter count: $($Actual.Count)"
Write-Host "Expected public switch adapters: 7"
Write-Host "Actual public switch adapters: $PublicSwitchCount"
Write-Host "Configuration differences: $($Differences.Count)"

# Accept the configuration only when all assignments
# match the baseline and the adapter counts are correct.
if (
    $Differences.Count -eq 0 -and
    $Actual.Count -eq $Expected.Count -and
    $PublicSwitchCount -eq 7
) {
    Write-Host "`nAll VM network assignments match the baseline."
    Write-Host "VM NETWORK ASSIGNMENT VERIFICATION: PASS" `
        -ForegroundColor Green
}
else {
    Write-Host "`nUnexpected configuration differences detected."

    $Differences |
        Format-Table InputObject, SideIndicator -AutoSize |
        Out-Host

    Write-Host "VM NETWORK ASSIGNMENT VERIFICATION: FAIL" `
        -ForegroundColor Red
}

Write-Host "`n=== END AWX-011B.8: VM Network Assignment Verification ==="
```

Actual output:

```text
Expected adapter count: 15
Actual adapter count: 15
Expected public switch adapters: 7
Actual public switch adapters: 7
Configuration differences: 0

All VM network assignments match the baseline.
VM NETWORK ASSIGNMENT VERIFICATION: PASS

=== END AWX-011B.8: VM Network Assignment Verification ===
```

All 15 actual rows match the baseline table in section 5; AWX adapter status {Ok}, others blank. PASS for configuration, not functional connectivity of powered-off guests. B.9 and B.10 were not separately executed because B.7A established host SSH and user confirmed workstation tunnel access.

### 10.3 AWX-011B.11 — SSH tunnel and AWX API verification

Target: development workstation 172.16.0.14, PowerShell, MobaXterm tunnel running. Expected listener 18080, TCP True, HTTP 200, AWX 24.6.1. The API ping endpoint is unauthenticated; no password is needed.

```powershell
Write-Host "=== BEGIN AWX-011B.11: SSH Tunnel and AWX API Verification ==="
Write-Host "Target: Windows Development Workstation (172.16.0.14)"

# Define the local tunnel endpoint and AWX API URL.
$LocalPort = 18080
$ApiUrl = "http://127.0.0.1:18080/api/v2/ping/"

try {
    $ErrorActionPreference = "Stop"

    # Verify that a local process is listening
    # on the configured SSH tunnel port.
    Write-Host "`n--- Local SSH Tunnel Listener ---"

    $Listeners = @(
        Get-NetTCPConnection `
            -LocalPort $LocalPort `
            -State Listen `
            -ErrorAction SilentlyContinue
    )

    if ($Listeners.Count -eq 0) {
        throw "No local SSH tunnel listener found."
    }

    $Listeners |
        Format-Table LocalAddress, LocalPort,
                     State, OwningProcess -AutoSize |
        Out-Host

    # Verify that the local TCP endpoint accepts
    # connections before testing the application.
    Write-Host "`n--- Local TCP Connectivity ---"

    $TcpOK = Test-NetConnection `
        -ComputerName 127.0.0.1 `
        -Port $LocalPort `
        -InformationLevel Quiet

    Write-Host "Local TCP connectivity: $TcpOK"

    if (-not $TcpOK) {
        throw "Local TCP connectivity failed."
    }

    # Send an HTTP request through the SSH tunnel.
    # The AWX ping endpoint does not require credentials.
    Write-Host "`n--- AWX API HTTP Verification ---"

    $Response = Invoke-WebRequest `
        -Uri $ApiUrl `
        -UseBasicParsing `
        -TimeoutSec 15

    Write-Host "HTTP status code: $($Response.StatusCode)"

    if ($Response.StatusCode -ne 200) {
        throw "Unexpected HTTP response."
    }

    # Convert the JSON response into a PowerShell
    # object so we can inspect the application version.
    Write-Host "`n--- AWX API Response ---"

    $ApiData = $Response.Content | ConvertFrom-Json

    $ApiData |
        ConvertTo-Json -Depth 10 |
        Out-Host

    # Compare the reported AWX version against
    # our previously verified installation baseline.
    Write-Host "`n--- AWX Version Verification ---"

    $ExpectedVersion = "24.6.1"

    Write-Host "Expected version: $ExpectedVersion"
    Write-Host "Actual version: $($ApiData.version)"

    if ($ApiData.version -ne $ExpectedVersion) {
        throw "Unexpected AWX application version."
    }

    Write-Host "`nSSH TUNNEL AND AWX API VERIFICATION: PASS" `
        -ForegroundColor Green
}
catch {
    Write-Host "`nSSH TUNNEL AND AWX API VERIFICATION: FAIL" `
        -ForegroundColor Red

    Write-Host $_.Exception.Message
}
finally {
    Write-Host "`n=== END AWX-011B.11: SSH Tunnel and AWX API Verification ==="
}
```

Actual output excerpts (installation and instance UUIDs omitted):

```text
LocalAddress LocalPort State  OwningProcess
::               18080 Listen 113832
0.0.0.0          18080 Listen 113832
Local TCP connectivity: True
HTTP status code: 200
Expected version: 24.6.1
Actual version: 24.6.1
SSH TUNNEL AND AWX API VERIFICATION: PASS
=== END AWX-011B.11: SSH Tunnel and AWX API Verification ===
```

API reported ha false, active web node awx-web-7cf548985-cxt77, control node awx-task-84486d8dcb-vk9bl, heartbeat 2026-11-30T23:54:22.988014Z, capacity 119, controlplane group capacity 119 and default group capacity 0 with no registered instances. Capacity is scheduling capacity, not running jobs; default group data alone does not establish an execution failure. Functional PASS. Wildcard listeners permit potential nonlocal access subject to firewall; remote access not tested. The original check did not enforce loopback-only binding.

### 10.4 AWX-011B.11A — Listener isolation (DEFERRED, NOT EXECUTED)

Target: development workstation 172.16.0.14, administrator PowerShell. Expected secure state: at least one listener, only 127.0.0.1 or ::1, zero non-loopback listeners. Based on B.11, failure would be expected if unchanged, but no B.11A output exists. User explicitly deferred this improvement.

```powershell
Write-Host "=== BEGIN AWX-011B.11A: SSH Tunnel Listener Isolation ==="
Write-Host "Target: Windows Development Workstation (172.16.0.14)"

$LocalPort = 18080

# Retrieve all listening TCP endpoints associated
# with our AWX SSH tunnel port.
Write-Host "`n--- Tunnel Listener Addresses ---"

$Listeners = @(
    Get-NetTCPConnection `
        -LocalPort $LocalPort `
        -State Listen `
        -ErrorAction SilentlyContinue
)

$Listeners |
    Format-Table LocalAddress, LocalPort,
                 State, OwningProcess -AutoSize |
    Out-Host

# Identify the process responsible for opening
# the listening port.
Write-Host "`n--- Listener Process Identification ---"

$ProcessIds = @(
    $Listeners |
        Select-Object -ExpandProperty OwningProcess -Unique
)

foreach ($ProcessId in $ProcessIds) {

    Get-Process -Id $ProcessId |
        Format-List Id, ProcessName, Path |
        Out-Host
}

# Define the permitted loopback addresses.
# Connections to these addresses remain local
# to the Windows development workstation.
$AllowedAddresses = @(
    "127.0.0.1"
    "::1"
)

# Identify listeners that are not restricted
# to the permitted loopback addresses.
$UnexpectedListeners = @(
    $Listeners |
        Where-Object {
            $_.LocalAddress -notin $AllowedAddresses
        }
)

Write-Host "`n--- Listener Isolation Verification ---"

Write-Host "Total listeners: $($Listeners.Count)"
Write-Host "Non-loopback listeners: $($UnexpectedListeners.Count)"

# Require at least one listener and ensure that
# every listener is restricted to loopback.
if ($Listeners.Count -eq 0) {

    Write-Host "No active tunnel listener found."
    Write-Host "TUNNEL ISOLATION: FAIL" -ForegroundColor Red

}
elseif ($UnexpectedListeners.Count -gt 0) {

    $UnexpectedListeners |
        Format-Table LocalAddress, LocalPort -AutoSize |
        Out-Host

    Write-Host "Tunnel is not restricted to loopback."
    Write-Host "TUNNEL ISOLATION: FAIL" -ForegroundColor Red

}
else {

    Write-Host "All listeners are restricted to loopback."
    Write-Host "TUNNEL ISOLATION: PASS" -ForegroundColor Green

}

Write-Host "`n=== END AWX-011B.11A: SSH Tunnel Listener Isolation ==="
```

No changes made. This is a reference for future use, not a request to execute it now.

## 11. Current acceptance status (supersedes historical section 8)

| Check | Current result |
|---|---|
| Root cause, baseline, switch identity, uplink and host IP | PASS |
| Default route, DNS, gateway and external TCP | PASS B.7A |
| All VM assignments | PASS B.8 |
| Host SSH TCP | PASS B.7A |
| Workstation SSH tunnel and AWX UI | PASS user-confirmed |
| Tunnel and AWX API | PASS B.11 |
| Tunnel listener isolation | Deferred by user |
| K3s, PostgreSQL and AWX backend health | Pending B.12 |
| Route/DNS persistence | Pending B.13 |
| Final recovery acceptance | Pending B.14 |

Overall: PARTIAL PASS. Next B.12. No additional infrastructure changes authorized by this documentation correction.


## 12. AWX-011B.12 — Backend health verification (proposed, awaiting execution)

Target ubuntu-awx-01, SSH Bash. Read-only. Expected zero failed checks, K3s active/enabled, node Ready, deployments and PostgreSQL ready, dedicated mount and bound PV/PVC, SQL SELECT 1 successful, AWX conditions Successful=True and Failure=False, internal API version 24.6.1. SQL assumes local authentication for awx role; if denied, diagnose without exposing credentials. No actual evidence yet. Subshell preserves SSH session on exit. No restart or configuration changes.

```bash
(
echo "=== BEGIN AWX-011B.12: Backend Health Verification ==="
echo "Target: ubuntu-awx-01 (172.16.0.17)"
set -o pipefail
failures=0
trap 'echo "=== END AWX-011B.12: Backend Health Verification ==="' EXIT

# Record each independent check and retain failures.
check() {
    local label="$1"
    shift
    echo
    echo "--- $label ---"
    if "$@"; then
        echo "CHECK: PASS"
    else
        echo "CHECK: FAIL"
        failures=$((failures + 1))
    fi
}
k() { sudo k3s kubectl "$@"; }

# Confirm the target before performing any further checks.
if [ "$(hostname -s)" != "ubuntu-awx-01" ]; then
    echo "FAIL: Unexpected target hostname"
    exit 1
fi
sudo -v || exit 1

echo "--- Operating system and network ---"
hostname
uptime
ip -br -4 address
ip route

check "Expected LAN address" bash -c     'ip -o -4 addr show | grep -F "172.16.0.17/24"'
check "K3s active" systemctl is-active k3s
check "K3s enabled" systemctl is-enabled k3s
check "Kubernetes node Ready" k wait     --for=condition=Ready node/ubuntu-awx-01 --timeout=15s

# Inspect actual workload state and verify availability.
check "AWX workload inventory" k -n awx get deployments,statefulsets,pods,svc,pvc -o wide
check "AWX Operator available" k -n awx rollout status     deployment/awx-operator-controller-manager --timeout=30s
check "AWX web available" k -n awx rollout status     deployment/awx-web --timeout=30s
check "AWX task available" k -n awx rollout status     deployment/awx-task --timeout=30s
check "PostgreSQL ready" k -n awx rollout status     statefulset/awx-postgres-15 --timeout=30s

# Require the dedicated data mount, not merely a directory.
check "Dedicated PostgreSQL mount" findmnt --mountpoint /var/lib/awx-postgresql
check "PostgreSQL disk capacity" df -h /var/lib/awx-postgresql
check "K3s mount dependency" bash -c     'systemctl show k3s -p RequiresMountsFor --value | grep -F /var/lib/awx-postgresql'

# Verify persistent volume and claim binding.
check "Persistent volume details" k get pv awx-postgresql-pv
check "Persistent volume Bound" k wait     --for=jsonpath='{.status.phase}'=Bound pv/awx-postgresql-pv --timeout=15s
check "PostgreSQL claim Bound" k -n awx wait     --for=jsonpath='{.status.phase}'=Bound pvc/postgres-15-awx-postgres-15-0 --timeout=15s

# Run a read-only SQL query inside PostgreSQL.
check "PostgreSQL SQL connectivity" k -n awx exec awx-postgres-15-0 --     psql -U awx -d awx -v ON_ERROR_STOP=1 -c 'SELECT 1 AS health_check;'

# Verify operator reconciliation conditions.
check "AWX successful condition" k -n awx wait     --for=condition=Successful=True awx/awx --timeout=15s
check "AWX failure condition false" k -n awx wait     --for=condition=Failure=False awx/awx --timeout=15s

# Query the internal service without printing installation UUIDs.
api_check() {
    local service_ip
    service_ip=$(k -n awx get svc awx-service -o jsonpath='{.spec.clusterIP}') || return 1
    echo "AWX service IP: $service_ip"
    curl -fsS --max-time 15 "http://$service_ip/api/v2/ping/" |
        python3 -c 'import json,sys; d=json.load(sys.stdin); print("AWX version:",d.get("version")); sys.exit(0 if d.get("version")=="24.6.1" else 1)'
}
check "Internal AWX API" api_check

echo
echo "Failed checks: $failures"
if [ "$failures" -eq 0 ]; then
    echo "BACKEND HEALTH VERIFICATION: PASS"
    exit 0
else
    echo "BACKEND HEALTH VERIFICATION: FAIL"
    exit 1
fi
)
```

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


## 13. AWX-011B.13A — Persistent network configuration inspection (awaiting execution)

Read-only administrator PowerShell on Hyper-V host .11. Expected manual .11/24 and exactly one default route via .1 metric 0 in both stores; current DHCP disabled and DNS 8.8.8.8. DNS query checks current configuration only, not persistence. No reboot authorized. PASS is inspection only, not proof of post-reboot behavior. No automated exit-code gate.

```powershell
Write-Host "=== BEGIN AWX-011B.13A: Persistent Network Configuration Verification ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
$Interface = "vEthernet (Public Virtual Switch)"
$Failures = 0
try {
    # Compare current and saved static IP and default route.
    foreach ($Store in @("ActiveStore", "PersistentStore")) {
        Write-Host "--- $Store ---"
        $Addresses = @(Get-NetIPAddress -InterfaceAlias $Interface -AddressFamily IPv4 -PolicyStore $Store -ErrorAction Stop)
        $Routes = @(Get-NetRoute -InterfaceAlias $Interface -AddressFamily IPv4 -PolicyStore $Store -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue)
        $Addresses | Format-Table IPAddress, PrefixLength, PrefixOrigin -AutoSize | Out-Host
        $Routes | Format-Table DestinationPrefix, NextHop, RouteMetric -AutoSize | Out-Host
        $IPOK = @($Addresses | Where-Object {
            $_.IPAddress -eq "172.16.0.11" -and $_.PrefixLength -eq 24 -and $_.PrefixOrigin -eq "Manual"
        }).Count -eq 1
        $RouteOK = $Routes.Count -eq 1 -and $Routes[0].NextHop -eq "172.16.0.1" -and $Routes[0].RouteMetric -eq 0
        Write-Host "Expected static IP present: $IPOK"
        Write-Host "Expected default route present: $RouteOK"
        if (-not $IPOK) { $Failures++ }
        if (-not $RouteOK) { $Failures++ }
    }
    # Inspect current DHCP and DNS settings.
    Write-Host "--- DHCP and DNS Configuration ---"
    $IPInterface = Get-NetIPInterface -InterfaceAlias $Interface -AddressFamily IPv4 -ErrorAction Stop
    $DNS = Get-DnsClientServerAddress -InterfaceAlias $Interface -AddressFamily IPv4 -ErrorAction Stop
    $IPInterface | Format-List InterfaceAlias, Dhcp | Out-Host
    $DNS | Format-List InterfaceAlias, ServerAddresses | Out-Host
    if ($IPInterface.Dhcp -ne "Disabled") { $Failures++ }
    if (@($DNS.ServerAddresses).Count -ne 1 -or $DNS.ServerAddresses[0] -ne "8.8.8.8") { $Failures++ }
    Write-Host "Failed checks: $Failures"
    if ($Failures -eq 0) {
        Write-Host "PERSISTENT NETWORK CONFIGURATION INSPECTION: PASS" -ForegroundColor Green
    } else {
        Write-Host "PERSISTENT NETWORK CONFIGURATION INSPECTION: FAIL" -ForegroundColor Red
    }
}
catch {
    Write-Host $_.Exception.Message
    Write-Host "PERSISTENT NETWORK CONFIGURATION INSPECTION: FAIL" -ForegroundColor Red
}
finally {
    Write-Host "=== END AWX-011B.13A: Persistent Network Configuration Verification ==="
}
```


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


## AWX-011B.13B.1 — Post-restart host network verification (2026-12-02)

User confirms Hyper-V host restarted and AWX UI is up. Read-only script below combines B.7A and B.13A checks. Expected: boot time consistent with reported restart (review manually), ten logical checks pass, zero failures. TCP 443 does not prove HTTPS; DNS query uses system resolver. Script prints status, not a process exit-code gate. Pending execution.

```powershell
Write-Host "=== BEGIN AWX-011B.13B.1: Post-Restart Host Network Verification ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
$Interface = "vEthernet (Public Virtual Switch)"
$Failures = 0
try {
    # Record the Windows boot time.
    Get-CimInstance Win32_OperatingSystem -ErrorAction Stop |
        Select-Object CSName, LastBootUpTime | Format-List | Out-Host

    # Verify active and saved static IP and default route.
    foreach ($Store in @("ActiveStore", "PersistentStore")) {
        Write-Host "--- $Store ---"
        $Addresses = @(Get-NetIPAddress -InterfaceAlias $Interface -AddressFamily IPv4 -PolicyStore $Store -ErrorAction Stop)
        $Routes = @(Get-NetRoute -InterfaceAlias $Interface -AddressFamily IPv4 -PolicyStore $Store -DestinationPrefix "0.0.0.0/0" -ErrorAction Stop)
        $Addresses | Format-Table IPAddress, PrefixLength, PrefixOrigin | Out-Host
        $Routes | Format-Table DestinationPrefix, NextHop, RouteMetric | Out-Host
        if (@($Addresses | Where-Object { $_.IPAddress -eq "172.16.0.11" -and $_.PrefixLength -eq 24 -and $_.PrefixOrigin -eq "Manual" }).Count -ne 1) { $Failures++ }
        if ($Routes.Count -ne 1 -or $Routes[0].NextHop -ne "172.16.0.1" -or $Routes[0].RouteMetric -ne 0) { $Failures++ }
    }

    # Verify DHCP and DNS after restart.
    $IP = Get-NetIPInterface -InterfaceAlias $Interface -AddressFamily IPv4 -ErrorAction Stop
    $DNS = Get-DnsClientServerAddress -InterfaceAlias $Interface -AddressFamily IPv4 -ErrorAction Stop
    $IP | Format-List InterfaceAlias, Dhcp | Out-Host
    $DNS | Format-List InterfaceAlias, ServerAddresses | Out-Host
    if ($IP.Dhcp -ne "Disabled") { $Failures++ }
    if (@($DNS.ServerAddresses).Count -ne 1 -or $DNS.ServerAddresses[0] -ne "8.8.8.8") { $Failures++ }

    # Verify gateway, AWX SSH, DNS resolution and GitHub TCP.
    $Gateway = Test-Connection 172.16.0.1 -Count 2 -Quiet
    $SSH = Test-NetConnection 172.16.0.17 -Port 22 -InformationLevel Quiet
    $Records = @(Resolve-DnsName github.com -Type A -ErrorAction Stop | Where-Object { $_.Type -eq "A" })
    $GitHub = Test-NetConnection github.com -Port 443 -InformationLevel Quiet
    Write-Host "Gateway reachable: $Gateway"
    Write-Host "AWX SSH reachable: $SSH"
    Write-Host "GitHub DNS A records: $($Records.Count)"
    Write-Host "GitHub TCP 443 reachable: $GitHub"
    if (-not $Gateway) { $Failures++ }
    if (-not $SSH) { $Failures++ }
    if ($Records.Count -eq 0) { $Failures++ }
    if (-not $GitHub) { $Failures++ }
    Write-Host "Failed checks: $Failures"
    if ($Failures -eq 0) { Write-Host "POST-RESTART HOST NETWORK: PASS" -ForegroundColor Green }
    else { Write-Host "POST-RESTART HOST NETWORK: FAIL" -ForegroundColor Red }
}
catch {
    Write-Host $_.Exception.Message
    Write-Host "POST-RESTART HOST NETWORK: FAIL" -ForegroundColor Red
}
finally {
    Write-Host "=== END AWX-011B.13B.1: Post-Restart Host Network Verification ==="
}
```


### AWX-011B.13B.1 — Post-restart result (2026-12-02)

Script FAIL; assessment PARTIAL PASS. Boot time 2026-12-02 10:30:27 local. Actual normalized evidence: ActiveStore and PersistentStore both 172.16.0.11/24 Manual, default route 0.0.0.0/0 via 172.16.0.1 metric 256 (previously 0). DHCP Disabled; DNS 8.8.8.8; gateway True; AWX SSH True; GitHub DNS A records 1; GitHub TCP 443 True. Failed checks: 2; POST-RESTART HOST NETWORK: FAIL. Eight of ten logical checks passed. Both failures reflect metric mismatch, not missing gateway. Cause of metric change unknown; zero metric requirement not established. No changes recommended pending read-only investigation. User confirms AWX UI accessible. Next B.13B.1A; other restart checks pending.

### AWX-011B.13B.1A — Read-only route metric investigation

Collect all active IPv4 default routes, interface and effective metrics, automatic metric status and selected route to 8.8.8.8. Diagnostic collection is not acceptance. No configuration changes. Pending execution.

```powershell
Write-Host "=== BEGIN AWX-011B.13B.1A: Route Metric Investigation ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
try {
    # Inspect all active IPv4 default routes, including competing interfaces.
    $Routes = @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix "0.0.0.0/0" -PolicyStore ActiveStore -ErrorAction Stop)
    $Routes | ForEach-Object {
        $Route = $_
        $IP = Get-NetIPInterface -InterfaceIndex $Route.InterfaceIndex -AddressFamily IPv4 -ErrorAction Stop
        [pscustomobject]@{
            InterfaceAlias = $Route.InterfaceAlias
            NextHop = $Route.NextHop
            RouteMetric = $Route.RouteMetric
            InterfaceMetric = $IP.InterfaceMetric
            EffectiveMetric = [int]$Route.RouteMetric + [int]$IP.InterfaceMetric
            AutomaticMetric = $IP.AutomaticMetric
            Protocol = $Route.Protocol
        }
    } | Format-Table -AutoSize | Out-Host

    # Inspect the selected route to an external IPv4 destination.
    Find-NetRoute -RemoteIPAddress "8.8.8.8" -ErrorAction Stop |
        Format-List | Out-Host

    Write-Host "ROUTE METRIC DIAGNOSTICS: COLLECTED"
}
catch {
    Write-Host $_.Exception.Message
    Write-Host "ROUTE METRIC DIAGNOSTICS: FAILED"
}
finally {
    Write-Host "=== END AWX-011B.13B.1A: Route Metric Investigation ==="
}
```


### AWX-011B.13B.1A — Diagnostic collection complete (2026-12-02)

Observed one active IPv4 default route in current compartment: vEthernet (Public Virtual Switch), next hop 172.16.0.1, route metric 256, interface metric 25, effective 281, AutomaticMetric Enabled, Protocol NetMgmt. Find-NetRoute 8.8.8.8 returned source 172.16.0.11/24 Manual, interface index 16, Preferred, SkipAsSource False; selected route 0.0.0.0/0 via 172.16.0.1, Alive, ActiveStore. ROUTE METRIC DIAGNOSTICS: COLLECTED. Selected output normalized; instance identifier omitted. No competing default route observed. Metric change cause remains unknown; automatic interface metric does not establish cause of route metric change. No evidence of functional fault. Proposed revised criterion: record metric, require expected gateway in both stores, sole active default route and correct selected source/route. Preserve original B.13B.1 FAIL. Revised acceptance pending execution; no infrastructure changes. B.13B.1B supplements the eight passed checks from B.13B.1 rather than repeating them.

### AWX-011B.13B.1B — Revised route acceptance (pending)

Read-only, four logical checks; console status only, not a process exit-code gate. Single default route criterion applies to current single-uplink design.

```powershell
Write-Host "=== BEGIN AWX-011B.13B.1B: Revised Route Acceptance ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
$Interface = "vEthernet (Public Virtual Switch)"
try {
    # Require the expected default gateway in both stores; record metric only.
    $Failures = 0
    foreach ($Store in @("ActiveStore", "PersistentStore")) {
        $Routes = @(Get-NetRoute -InterfaceAlias $Interface -AddressFamily IPv4 -DestinationPrefix "0.0.0.0/0" -PolicyStore $Store -ErrorAction Stop)
        $OK = $Routes.Count -eq 1 -and $Routes[0].NextHop -eq "172.16.0.1"
        Write-Host "$Store expected gateway: $OK"
        $Routes | Format-Table InterfaceAlias, NextHop, RouteMetric | Out-Host
        if (-not $OK) { $Failures++ }
    }
    # Require a single active default route in the current routing compartment.
    $All = @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix "0.0.0.0/0" -PolicyStore ActiveStore -ErrorAction Stop)
    $OK = $All.Count -eq 1 -and $All[0].InterfaceAlias -eq $Interface -and $All[0].NextHop -eq "172.16.0.1"
    Write-Host "Expected sole default route: $OK"
    if (-not $OK) { $Failures++ }

    # Verify selected source and route for an external destination.
    $Selected = @(Find-NetRoute -RemoteIPAddress "8.8.8.8" -ErrorAction Stop)
    $Source = @($Selected | Where-Object { $_.IPAddress -eq "172.16.0.11" -and $_.InterfaceAlias -eq $Interface })
    $Route = @($Selected | Where-Object { $_.DestinationPrefix -eq "0.0.0.0/0" -and $_.NextHop -eq "172.16.0.1" -and $_.InterfaceAlias -eq $Interface })
    $OK = $Source.Count -eq 1 -and $Route.Count -eq 1
    Write-Host "Expected outbound source and route: $OK"
    if (-not $OK) { $Failures++ }
    Write-Host "Failed checks: $Failures"
    if ($Failures -eq 0) { Write-Host "REVISED ROUTE ACCEPTANCE: PASS" -ForegroundColor Green }
    else { Write-Host "REVISED ROUTE ACCEPTANCE: FAIL" -ForegroundColor Red }
}
catch {
    Write-Host $_.Exception.Message
    Write-Host "REVISED ROUTE ACCEPTANCE: FAIL" -ForegroundColor Red
}
finally {
    Write-Host "=== END AWX-011B.13B.1B: Revised Route Acceptance ==="
}
```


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

### AWX-011B.13B.2 — Post-restart virtual switch verification (pending)

Read-only comparison with pre-migration baseline. Two logical checks: switch identity/binding and adapter assignments. Exact baseline assumes no authorized new VMs since baseline; differences require review, not automatic repair. Console status only; powered-off VM connectivity not proven. Switch GUID is a non-secret identifier already used for migration verification.

```powershell
Write-Host "=== BEGIN AWX-011B.13B.2: Post-Restart Virtual Switch Verification ==="
Write-Host "Target: Hyper-V Host (172.16.0.11)"
try {
    $Failures = 0
    # Verify the existing external switch identity and physical binding.
    $Switch = Get-VMSwitch -Name "Public Virtual Switch" -ErrorAction Stop
    $Switch | Format-List Name, Id, SwitchType, NetAdapterInterfaceDescription, AllowManagementOS | Out-Host
    $OK = $Switch.Id -eq [guid]"7aeb3954-0acb-47d7-a564-c5a6b831f53b" -and $Switch.SwitchType -eq "External" -and $Switch.NetAdapterInterfaceDescription -eq "Marvell AQtion 10Gbit Network Adapter" -and $Switch.AllowManagementOS
    Write-Host "Expected switch identity and binding: $OK"
    if (-not $OK) { $Failures++ }

    # Compare all VM adapter assignments with the pre-migration baseline.
    $Expected = @(
        "k8s-control-01|Network Adapter|Public Virtual Switch"
        "k8s-worker-01|Network Adapter|Public Virtual Switch"
        "k8s-worker-02|Network Adapter|Public Virtual Switch"
        "OPNsense|APP|vSwitch-APP"
        "OPNsense|DB|vSwitch-DB"
        "OPNsense|MGMT|vSwitch-MGMT"
        "OPNsense|WAN|Public Virtual Switch"
        "TimeScaleDB Host|Network Adapter|Public Virtual Switch"
        "Ubuntu_Nginx|Network Adapter|vSwitch-APP"
        "ubuntu-awx-01|Network Adapter|Public Virtual Switch"
        "Ubuntu-Github-Runner|Network Adapter|vSwitch-MGMT"
        "ubuntu-pki-01|Network Adapter|Public Virtual Switch"
        "Ubuntu-TimescaleDB|Network Adapter|vSwitch-DB"
        "Ubuntu-WebAPI|Network Adapter|vSwitch-APP"
        "Ubuntu-Website|Network Adapter|vSwitch-APP"
    )
    $Adapters = @(Get-VM -ErrorAction Stop | Get-VMNetworkAdapter -ErrorAction Stop)
    $Adapters | Format-Table VMName, Name, SwitchName, Status -AutoSize | Out-Host
    $Actual = @($Adapters | ForEach-Object { "$($_.VMName)|$($_.Name)|$($_.SwitchName)" })
    $Differences = @(Compare-Object -ReferenceObject $Expected -DifferenceObject $Actual)
    Write-Host "Expected adapters: $($Expected.Count)"
    Write-Host "Actual adapters: $($Actual.Count)"
    Write-Host "Assignment differences: $($Differences.Count)"
    $Differences | Format-Table -AutoSize | Out-Host
    if ($Actual.Count -ne $Expected.Count -or $Differences.Count -ne 0) { $Failures++ }
    Write-Host "Failed checks: $Failures"
    if ($Failures -eq 0) { Write-Host "POST-RESTART VIRTUAL SWITCH: PASS" -ForegroundColor Green }
    else { Write-Host "POST-RESTART VIRTUAL SWITCH: FAIL" -ForegroundColor Red }
}
catch {
    Write-Host $_.Exception.Message
    Write-Host "POST-RESTART VIRTUAL SWITCH: FAIL" -ForegroundColor Red
}
finally {
    Write-Host "=== END AWX-011B.13B.2: Post-Restart Virtual Switch Verification ==="
}
```


### AWX-011B.13B.2 — Post-restart virtual switch verification PASS (2026-12-02)

Actual observed switch: Public Virtual Switch, ID 7aeb3954-0acb-47d7-a564-c5a6b831f53b, External, Marvell AQtion 10Gbit Network Adapter, AllowManagementOS True. Expected switch identity and binding: True. All 15 adapter assignments match the script baseline (Public 7, APP 4, DB 2, MGMT 2); AWX adapter status {Ok}, other status fields blank. Expected adapters 15; actual adapters 15; assignment differences 0; failed checks 0; POST-RESTART VIRTUAL SWITCH: PASS. Evidence summarized from user stdout; both logical checks passed. No changes. Does not establish guest connectivity for all VMs. Next B.13B.3 workstation tunnel/API, then B.13B.4 backend health.

### AWX-011B.13B.3 — Workstation tunnel verification (pending)

Four logical checks; read-only. Listener isolation remains user-deferred; record bind addresses without gating on them. API ping does not prove authenticated operations or fresh job execution. Console status only.

```powershell
Write-Host "=== BEGIN AWX-011B.13B.3: Post-Restart Workstation Tunnel Verification ==="
Write-Host "Target: Windows Development Workstation (172.16.0.14)"
try {
    $Failures = 0
    # Inspect the local tunnel listener without changing its binding.
    $Listeners = @(Get-NetTCPConnection -LocalPort 18080 -State Listen -ErrorAction Stop)
    $Listeners | Format-Table LocalAddress, LocalPort, State, OwningProcess | Out-Host
    if ($Listeners.Count -eq 0) { $Failures++ }

    # Verify local TCP connectivity through the tunnel.
    $TCP = Test-NetConnection 127.0.0.1 -Port 18080 -InformationLevel Quiet
    Write-Host "Local tunnel TCP reachable: $TCP"
    if (-not $TCP) { $Failures++ }

    # Verify the AWX API responds and reports the expected version.
    $Response = Invoke-WebRequest -Uri "http://127.0.0.1:18080/api/v2/ping/" -UseBasicParsing -TimeoutSec 15 -ErrorAction Stop
    $Ping = $Response.Content | ConvertFrom-Json -ErrorAction Stop
    Write-Host "AWX API HTTP status: $($Response.StatusCode)"
    Write-Host "AWX version: $($Ping.version)"
    if ($Response.StatusCode -ne 200) { $Failures++ }
    if ($Ping.version -ne "24.6.1") { $Failures++ }

    Write-Host "Failed checks: $Failures"
    if ($Failures -eq 0) { Write-Host "POST-RESTART WORKSTATION TUNNEL: PASS" -ForegroundColor Green }
    else { Write-Host "POST-RESTART WORKSTATION TUNNEL: FAIL" -ForegroundColor Red }
}
catch {
    Write-Host $_.Exception.Message
    Write-Host "POST-RESTART WORKSTATION TUNNEL: FAIL" -ForegroundColor Red
}
finally {
    Write-Host "=== END AWX-011B.13B.3: Post-Restart Workstation Tunnel Verification ==="
}
```


### AWX-011B.13B.3 — Post-restart workstation tunnel PASS (2026-12-02)

Actual normalized output: listeners :: and 0.0.0.0 on TCP 18080, same process; local tunnel TCP reachable True; AWX API HTTP status 200; AWX version 24.6.1; failed checks 0; POST-RESTART WORKSTATION TUNNEL: PASS. Four logical checks passed. Listener isolation remains user-deferred; remote accessibility not tested. No configuration changes. Three of four restart stages passed. Next B.13B.4 backend health.

### AWX-011B.13B.4 — Post-restart AWX backend verification (pending)

Read-only, 18 logical checks. Guest boot time manually reviewed. Disk capacity and inventory command success are informational; separate workload and storage gates apply. SQL query and API ping do not prove data fingerprint persistence or fresh job execution. Subshell exit status 0/1; no infrastructure changes.

```bash
(
echo "=== BEGIN AWX-011B.13B.4: Post-Restart AWX Backend Verification ==="
echo "Target: ubuntu-awx-01 (172.16.0.17)"
trap 'echo "=== END AWX-011B.13B.4: Post-Restart AWX Backend Verification ==="' EXIT
failures=0
check() {
    local label="$1"
    shift
    if "$@"; then
        echo "PASS: $label"
    else
        echo "FAIL: $label"
        failures=$((failures + 1))
    fi
}
sudo -v || exit 1
k() { sudo k3s kubectl "$@"; }

# Record guest boot time and verify LAN identity.
uptime -s
check "Expected LAN IP" bash -o pipefail -c 'ip -o -4 addr show dev eth0 | grep -F -- "172.16.0.17/24"'
check "K3s active" systemctl is-active --quiet k3s
check "K3s enabled" systemctl is-enabled --quiet k3s
check "Node Ready" k wait --for=condition=Ready node/ubuntu-awx-01 --timeout=60s

# Verify AWX workloads and display inventory.
check "Pod inventory" k -n awx get pods -o wide
check "Operator ready" k -n awx rollout status deployment/awx-operator-controller-manager --timeout=60s
check "Web ready" k -n awx rollout status deployment/awx-web --timeout=60s
check "Task ready" k -n awx rollout status deployment/awx-task --timeout=60s
check "PostgreSQL ready" k -n awx rollout status statefulset/awx-postgres-15 --timeout=60s

# Verify dedicated database storage and boot dependency.
check "Dedicated disk mounted" bash -c 'test "$(findmnt -n -o SOURCE --mountpoint /var/lib/awx-postgresql)" = /dev/sdb1'
check "Disk capacity display" df -h /var/lib/awx-postgresql
check "K3s mount dependency" bash -o pipefail -c 'systemctl show k3s -p RequiresMountsFor --value | tr " " "\n" | grep -Fx /var/lib/awx-postgresql'
check "PV Bound" k wait --for=jsonpath='{.status.phase}'=Bound pv/awx-postgresql-pv --timeout=30s
check "PVC Bound" k -n awx wait --for=jsonpath='{.status.phase}'=Bound pvc/postgres-15-awx-postgres-15-0 --timeout=30s

# Verify database query and AWX resource conditions.
check "PostgreSQL query" k -n awx exec awx-postgres-15-0 -- psql -U awx -d awx -v ON_ERROR_STOP=1 -c 'SELECT 1 AS health_check;'
check "AWX Successful=True" k -n awx wait --for=condition=Successful=True awx/awx --timeout=30s
check "AWX Failure=False" k -n awx wait --for=condition=Failure=False awx/awx --timeout=30s

# Discover the current service IP and verify API version.
api_check() {
    local ip response
    ip=$(k -n awx get service awx-service -o jsonpath='{.spec.clusterIP}') || return 1
    echo "AWX service IP: $ip"
    response=$(curl -fsS --max-time 15 "http://$ip/api/v2/ping/") || return 1
    python3 -c 'import json,sys; v=json.load(sys.stdin).get("version"); print("AWX version:",v); sys.exit(0 if v=="24.6.1" else 1)' <<< "$response"
}
check "Internal AWX API" api_check
echo "Failed checks: $failures"
if (( failures == 0 )); then
    echo "POST-RESTART AWX BACKEND: PASS"
    exit 0
else
    echo "POST-RESTART AWX BACKEND: FAIL"
    exit 1
fi
)
```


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
