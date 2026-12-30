# Secure Headway — AWX Ubuntu Virtual Machine Installation Guide

Use the authenticated local installation bundle and matching evidence revisions. Do not run fresh-install procedures on existing reference or PKI VMs. Stop on FAIL or REVIEW REQUIRED. See the [local execution instructions](AWX-Installation-Runbook.md#local-installation-components) before running commands.


>

This guide contains the detailed execution, completion, verification and recovery procedures for [Section 5 of the AWX Installation Runbook](AWX-Installation-Runbook.md#5-create-and-install-the-ubuntu-virtual-machine-awx-003). Complete the applicable procedures in order. The reset and manual troubleshooting paths are not part of a successful normal installation.

Reference execution evidence: the operator reported successful media detachment and restart after an initial completion failure, followed by AWX-003V R06 with 29 PASS, 0 failed and 0 unresolved in static-IP key mode. This does not establish clean-runtime acceptance of every pinned revision, fresh-host path, recovery branch, DHCP or other authentication variant. Preserve the required checks and review actual results on each installation.

<a id="awx-003--create-and-install-ubuntu-vm-r07"></a>

<a id="awx-003--create-and-install-ubuntu-vm-r08"></a>
<a id="awx-003--create-and-install-ubuntu-vm-r09"></a>

## AWX-003 — Create and install Ubuntu VM (R09)

Require R11 readiness. Confirm the VM directory is absent or empty, both disk destinations are unused, parents exist, and LAN identity and resources are available. R09 rechecks the CPU, configured memory, host reserve and existing disk/placement constraints before mutation; the clean customer workflow remains pending testing. Only OS disk created; database disk deferred. First confirmation authorizes creation, second authorizes boot. Stop on partial failure; no automatic overwrite.

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-003'
```

Require `INSTALLATION_STARTED`.



<a id="awx-003c-r01--complete-ubuntu-vm-installation"></a>

## AWX-003C R02 — Complete Ubuntu VM installation

After the installer has successfully completed, run this on the Hyper-V host in elevated Windows PowerShell 5.1. This unchanged completion controller is used with the R09 fresh-install VM after successful installation; historical R07 completion remains documented in the archived guide. Confirm successful installation and authorize graceful shutdown, media detachment, disk boot and restart at the single prompt. Do not confirm if installation is still running or failed. No forced shutdown, disk deletion or reset. If shutdown fails, stop and investigate. The shutdown timeout applies to polling after the Hyper-V shutdown command returns. R02 waits up to 60 seconds for both DVD paths to be empty and both media types to report None before setting disk boot and restarting. If detachment is not verified, the VM remains off; investigate before rerunning the unchanged caller. R02 runtime acceptance pending.

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-003C'
```

Require `READY_FOR_VERIFICATION`. Then run AWX-003V R08. Its SSH checks establish successful installed guest boot; answer the restart confirmation only if completion succeeded and SSH reconnected. No manual DVD or firmware operations are required in the normal path.



### Manual completion and troubleshooting (fallback only)

1. Open Hyper-V Manager and Connect to the configured VM. In VMConnect expect `Continue with autoinstall? (yes|no)`. Verify only the new empty OS disk is attached before entering `yes`. Installation is automated with manual authorization, not unattended. Observe completion; stop on installer errors.
2. Use the installer shutdown option if available; otherwise boot the installed OS and sign in, then run `sudo shutdown -h now`. Confirm the VM is Off (not Saved).
3. In Hyper-V Manager select the VM > Settings > SCSI Controller. Select each DVD Drive, set Media to None and Apply. Keep both virtual DVD devices; do not delete the ISO files. Confirm only the configured OS VHDX is attached and the database disk is absent.
4. Under Firmware inspect Boot Order. If the Ubuntu file entry (`\\EFI\\ubuntu\\shimx64.efi`) is already first, leave it unchanged. Otherwise move the Ubuntu entry, or the OS disk if no Ubuntu entry exists, ahead of DVD/network boot entries. Keep Secure Boot enabled with the Ubuntu-compatible template. Under Checkpoints verify automatic checkpoints are disabled; checkpoint type alone does not prove this.
5. Start the VM and sign in with the configured Linux installation account. Run the following read-only checks (sudo prompts for the configured password):

```bash
hostnamectl
cat /etc/os-release
ip -4 addr
ip route
resolvectl status
lsblk
findmnt /
systemctl is-active ssh
sudo cloud-init status --long
```

Compare hostname, Ubuntu release, IPv4/prefix, gateway, DNS and OS disk size with the saved installation configuration. Root must be mounted read/write; the database disk must be absent. A disabled cloud-init status with `disabled-by-marker-file` and no reported errors is consistent with the observed installed system; do not remove the marker merely to change status. This status does not prove historical cloud-init execution.

6. Verify network connectivity. Substitute the configured or DHCP-assigned gateway and a permitted external IPv4 test endpoint for the examples below. ICMP may be blocked by local policy; investigate failures rather than assuming installation failure.

```bash
ping -c 4 <gateway>
ping -c 4 <permitted-external-IPv4>
resolvectl query archive.ubuntu.com
```

Replace angle-bracket placeholders before executing. DNS resolution and ICMP do not prove HTTPS/package access.

7. Verify SSH startup and listening state:

```bash
systemctl is-enabled ssh.service
systemctl is-active ssh.service
systemctl is-enabled ssh.socket
systemctl is-active ssh.socket
systemctl show ssh.service -p TriggeredBy
systemctl show ssh.socket -p Triggers
sudo ss -lntp 'sport = :22'
```

Either direct service activation (enabled and active service) or socket activation (enabled and active socket, correct trigger relationship, active service after connection) is acceptable, with a listening port and successful remote authentication. Do not enable the service unnecessarily when socket activation works.

8. From the console obtain the ED25519 host key fingerprint with `sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`. From Windows PowerShell connect using the configured username and guest IP: `ssh username@guest-ip` (replace both placeholders). For password mode use `ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no username@guest-ip`; for key mode use the matching private key with `-i`. Compare the offered host fingerprint with the console fingerprint before trusting it. If a changed host key is reported, stop and verify the replacement VM identity before removing any stale known-host entry. Run `whoami` and `hostname` remotely and compare with configuration.
9. From the authenticated session run `sudo reboot`. Expect disconnection; reconnect using the same SSH method after startup. Repeat identity, network, root filesystem, SSH activation and DNS checks above. Confirm successful restart and reconnection; boot IDs may be compared locally but need not be published.
10. Continue to AWX-004 only after successful checks. Keep credentials, seed artifacts, host fingerprints, machine/boot IDs and raw installer logs private. Retain sanitized evidence locally. R11 retains explicit LF password transport and a public known-answer gate; do not substitute superseded preparation revisions.

## AWX-003 Reset R03 — Failed installation recovery

Skip for fresh installation or if reset already passed. Only for a failed disposable VM. Shut down (not Save); use Turn Off only after confirming installation finished and no writes in progress. Verify displayed identity and disk path; type DELETE followed by configured VM name to permanently remove VM and verified OS disk. R03 can resume when both are absent; removes empty directories bottom-up, refuses orphan disks, unexpected files and reparse points. Preserves configuration and invalidates readiness. Stop on failure; do not rerun blindly. Observed resume path verified; other branches pending.

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-003-Reset'
```
Require RESET PASS before R11 preparation. Reset R03 is unchanged; compatibility with the revised storage layout remains pending.



<a id="awx-003v-r06--verify-ubuntu-vm-installation-reference-test"></a>

<a id="awx-003v-r07--verify-ubuntu-vm-installation"></a>
<a id="awx-003v-r08--verify-ubuntu-vm-installation"></a>

## AWX-003V R08 — Verify Ubuntu VM installation


After detaching both installation ISOs and restarting, run the verifier below; native SSH establishes installation-scoped trust. Run on the Hyper-V host in elevated Windows PowerShell 5.1. This verifier requires R11 readiness and R09 VM preparation. R06 reference execution previously returned PASS; R08 retains the actual guest capacity readings introduced in R07; clean runtime validation remains pending. Native SSH may prompt twice, plus sudo. Key mode uses the saved private key path automatically for R11 configurations. Never bypass host-key verification. Confirm the historical restart only if performed. No VM configuration changes or automatic reboot. Local JSON evidence contains private configuration; do not publish it unredacted. Continue only on PASS.

```powershell
.\Invoke-AWXComponent.ps1 -Activity 'AWX-003V'
```

Expected final marker: `=== END AWX-003V R08 | PASS ===`. FAIL or REVIEW REQUIRED blocks AWX-004. Evidence: `Verification/VMInstallationVerification.json`. Retain console output locally. R08 covers 32 host/guest checks, including OS-V17 online CPUs >=4, OS-V18 MemTotal >=8,388,608 KiB and OS-V19 available root filesystem bytes >=16,106,127,360 (15 GiB). Missing/malformed measurements cannot pass. If a capacity check fails, review the selected allocation or free space and rerun verification; the script does not automatically resize anything. Later stage capacity checks still apply. Historical restart is customer-confirmed, not independently measured. Cloud-init marker state is observed, not proof of historical installer execution. Earlier R06 Windows static-IP key-mode reference execution returned 29 PASS, 0 failed and 0 unresolved. DHCP and other variants are not established by this test.




### SSH trust during installation verification

R06 uses native ssh.exe, not ssh-keyscan. On first use or guarded recreation, answer yes at the native SSH identity prompt only when the installation is expected and the local network trusted. This is trust on first use, not independent authentication. Then enter credentials at native prompts. Existing VM-ID-scoped trust uses StrictHostKeyChecking=yes. General known_hosts is untouched. Preserve the scoped record in Verification. If the same VM identity changes unexpectedly, stop; independently compare the console fingerprint (`sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`) with the new fingerprint. R06 does not automate replacement of an existing scoped key; seek support for controlled replacement after independent verification. Never delete the record to bypass trust. Native diagnostics appear on console; JSON records exit code and trust outcome. Earlier manual trust instructions are troubleshooting only. R06 static-IP key-mode reference result: 29 PASS, 0 failed, 0 unresolved (operator-supplied evidence).

