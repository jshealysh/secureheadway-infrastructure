# AWX local installation qualification — R04

Update the intended trusted Secure Headway main checkout using `git pull --rebase`. Open [AWX Installation Runbook Section 2.1](../../../installation/AWX-Installation-Runbook.md#prepare-the-local-installation-source) in VS Code and follow the required initialization in elevated 64-bit Windows PowerShell 5.1. Enter the installation root only. Require source authentication, reconciliation and session initialization PASS; then proceed to AWX-001.2 and applicable activities. Repeat initialization for a new session or revision. No SHA-256 entry, staging, temporary downloads, customer ZIP or repository access during activity execution.

The existing launcher R03 and all 39 associated components are unchanged. The root manifest revision is AWX-LOCAL-QUALIFICATION-20261230-R04 because two customer documents changed. Existing matching prerequisite and installation evidence rules remain unchanged. Do not target reference AWX or PKI VMs.

Customer extraction uses the same selected components and authenticated manifest plus a signed CMS envelope. No real signing certificate, signature or customer ZIP has been issued. Complete signing/provisioning and clean package qualification separately. Native Windows initialization, actual isolated install, smoke and recovery remain pending; source verification is not runtime acceptance.
