# AWX local installation qualification — R12

CLIENT-017.13 dynamic installation identity menu: launcher R09, AWX-002.3 R04, inventory R09, release R12. See [implementation record](../../Requirements-and-Design/CLIENT-017.13-Dynamic-Installation-Menu-R01.md). All other active components unchanged.

Update the trusted checkout and follow [AWX-002.3](../../../installation/AWX-Ubuntu-Installation-Preparation-Guide.md#awx-0023--establish-the-installation-directory-structure). If no valid saved configuration is found, choose 1 (New) or 2 (Locate existing manually); if a valid saved configuration is found, choose 1 (Resume), 2 (New) or 3 (Locate another). Cancel as displayed. Review actual target name and configuration before confirming; proceed only on R04 identity selection PASS. Keep the same elevated console, reselect after opening a new session.

Native R03 source/component syntax was observed PASS; the operator stopped at the menu. R04 native execution and isolated fresh installation, smoke/recovery and signed client package qualification remain pending.
