# AWX local installation qualification — R11

CLIENT-017.13 explicit installation identity selection: launcher R08, AWX-002.3 R03, inventory R08, release R11. See [implementation record](../../Requirements-and-Design/CLIENT-017.13-Explicit-Installation-Identity-Selection-R01.md). Other active components unchanged.

Update trusted local checkout with git pull --rebase and follow [AWX-002.3](../../../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0023--establish-the-installation-directory-structure). Select New for a new target, Resume for an existing target; confirm name/root/path and verify selection PASS before AWX-002.4. Keep the same elevated PowerShell session. In a fresh session repeat AWX-002.3 Resume. Prior completed host and external tool checks remain applicable when unchanged.

Source/manifest and offline verification only; native Windows execution for R11, isolated clean installation, conditional installer tests (where applicable), smoke and recovery, and signed client bundle qualification remain pending. No reference or PKI VM changes.
