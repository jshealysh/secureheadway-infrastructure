# AWX local installation qualification — R01

This is the authoritative local installation, not a customer release. Run on a new isolated AWX VM; never target an existing AWX reference or PKI installation. No customer archive until fresh-install, smoke and independent recovery qualification pass.

## 1. Stage the exact local installation on the development workstation

Update the trusted development repository (fast-forward only). From its root, use elevated Windows PowerShell 5.1 and the immutable **published remediation commit** supplied with the publication record. The stage script extracts only 56 approved files from Git blobs; it validates every file against the exact manifest (not working-tree line endings). Choose a new local destination with an existing parent. No client ZIP is generated.

```powershell
git pull --ff-only
$SourceCommit = Read-Host 'Exact published remediation commit'
.\documentation\AWX-Client-Distribution\Stage-AWXLocalQualification-R01.ps1 -RepositoryRoot (Get-Location).Path -SourceCommit $SourceCommit -Destination 'C:\AWX-Local-Qualification'
```

Before executing, independently authenticate the staging script and manifest against the publication record. Copy the resulting entire directory to the physical Hyper-V host, for example `E:\Research\AWX-Local-Qualification` (choose an unused path). Do not mix files with prior installations.

## 2. Validate on the Hyper-V host

Use elevated Windows PowerShell 5.1 x64. Compare both exact hashes before calling the launcher.

```powershell
Set-Location 'E:\Research\AWX-Local-Qualification'
$env:SECUREHEADWAY_AWX_MANIFEST_SHA256 = '72E3E13CACE7056E1C47D600AA7F2167E658427C02ED61E180CB86889E550F34'
if ((Get-FileHash -LiteralPath .\ReleaseManifest.json -Algorithm SHA256).Hash -cne $env:SECUREHEADWAY_AWX_MANIFEST_SHA256) { throw 'Manifest mismatch' }
if ((Get-FileHash -LiteralPath .\Invoke-AWXComponent.ps1 -Algorithm SHA256).Hash -cne '800AC584C880C9F81C6A038CEA3FCE10DD12679A1DF98C9B77A1A5161A29D669') { throw 'Launcher mismatch' }
.\Invoke-AWXComponent.ps1 -Activity 'AWX-001.2' -ValidateOnly
```

Expected: release component closure and syntax PASS; VALIDATION PASS – NO EXECUTION. Do not bypass execution policy. If blocked, stop and review. Native fixture [AWX-LocalSmoke-Native.Tests.ps1](../Engineering-Verification/tests/AWX-LocalSmoke-Native.Tests.ps1) verifies launcher behavior separately on an isolated Windows host using exact component bytes. Native stage/fixture/installation and recovery are still to be performed. If any native validation fails, report the output and stop.

## 3. Follow the local runbook

Open the copied `documentation/installation/AWX-Installation-Runbook.md` in VS Code and begin at Section 2.1, Installation activities. Retain the same elevated shell for the manifest authentication environment variable or reauthenticate in a new shell. Follow all applicable steps with the new distinct VM identity, unique address and storage paths. Existing host results may be reused only where current, applicable and accepted by the specific procedure. Do not reuse previous VM evidence or rerun an existing reference installation. Paste sanitized actual outputs for review before advancing. Local components never require the internal development repository at runtime; approved external software downloads remain required.

AWX-008 R09 creates the immutable local smoke ConfigMap, AWX-009 R07 checks it after restart, AWX-010 R02 uses a manual local project, AWX-011/012 R03 verifies final evidence. Recovery R03 / utility R02 recreates the exact local source before native restore on a distinct recovery VM. Actual isolated installation, runtime smoke, native recovery and release readiness are NOT yet PASS.
