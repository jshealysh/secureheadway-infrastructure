# AWX local installation qualification — R08

R08 is a documentation-only revision of the [Ubuntu installation preparation guide](../../../installation/AWX-Ubuntu-Installation-Preparation-Guide.md). Launcher R05, inventory R05, all 39 related component files and 26 activity mappings are unchanged. The previous guide is preserved in the separate engineering archive and is not distributed in the release manifest. See [simplification record](../Remediation/AWX-002-Customer-Guide-Simplification-R01.md).

Update the trusted checkout using `git pull --rebase`; run the ordinary launcher command in elevated 64-bit Windows PowerShell 5.1 from the repository root. Source authentication runs automatically; no separate initialization, digest entry, or inspection is needed. Execute AWX-002.2.2 and review ten capability checks, COM cleanup and the completion markers, then check Git readiness. Conditional acquisition/installation only if required. Retain output privately.

Prior R06 optional hardware diagnostic and source-authentication PASS remain observed; AWX-002.2.2 inspection PASS was no-execution evidence. Native capability execution under the local launcher, new-host/upgrade, full clean isolated installation, smoke/recovery, negative fixtures and signed release qualification remain pending. No infrastructure changes or customer package.
