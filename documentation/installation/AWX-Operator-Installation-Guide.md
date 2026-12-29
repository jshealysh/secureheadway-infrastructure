# AWX Operator Installation Guide

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-007 activity list](AWX-Installation-Runbook.md#102-installation-activities) · [Previous: AWX-006](AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006)

> **AWX-CD-001A.8.1 — Corrected development source (native qualification pending):** [Evidence lineage correction R01](../AWX-Client-Distribution/AWX-CD-001A.8.1-Evidence-Lineage-Correction-Implementation-R01.md) resolves CD-A8-F01 using AWX-003V R08's exact 32 unique PASS IDs. Current sequence: AWX-002.4/.5 R02, AWX-002.6–12 R11, AWX-003 R09, AWX-003V R08, AWX-004 R05, AWX-005 R04, AWX-006 R06, AWX-007 R06, AWX-008 R08, AWX-009 R06, AWX-010 R01 and AWX-011/012 R02 (recovery R02 runbook / utility R01). Do not mix earlier evidence revisions. Offline source reconciliation passed; native Windows PowerShell and isolated installation/recovery qualification remain pending under separately authorized AWX-CD-001B. Never execute this candidate on existing reference or PKI VMs.
>
> Historical reference PASS evidence remains unchanged: use the [A.3 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/3a02314eb5d18762c95ff6a12d9100ade8f1381f/documentation/installation/AWX-Operator-Installation-Guide.md) for A.3 partial installations, the [A.2 archived guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/a303ba5a9c0c319ad8f9abe7db7da3c2d6fb8094/documentation/installation/AWX-Operator-Installation-Guide.md) for A.2 partial installations or [earlier reference guide](https://github.com/jshealysh/secureheadway-infrastructure/blob/62ef54b0ef8d6b52b84046eea18192e274182fbe/documentation/installation/AWX-Operator-Installation-Guide.md) for their original compatible evidence. Never mix revision sets; do not run fresh-install procedures on the reference AWX or PKI VMs.

[Return to Section 10](AWX-Installation-Runbook.md#10-install-the-awx-operator-awx-007)

**Historical reference runtime verification PASS (7/7). R01 Steps 1–4 and R02 Steps 5–7 passed, including verification-only recovery and restart. R06 is the corrected fresh-install controller; revised runtime verification pending.**

## 1. Overview

Install the AWX Operator on the verified single-node K3s VM. The operator will manage AWX application resources in the dedicated `awx` namespace. AWX-007 installs only the operator and its supporting resources; AWX-008 creates the AWX application and PostgreSQL workloads. Preserve the verified 80 GiB PostgreSQL PV in Available/unclaimed state.

## 2. Approved configuration

| Setting | Selection |
|---|---|
| Target | Verified AWX-006 reference installation or matching customer-configured VM |
| Kubernetes | Approved K3s v1.37.4+k3s1, Linux amd64 |
| Namespace | awx |
| Operator Deployment | awx-operator-controller-manager, one replica |
| Installation method | Local pinned Kustomize sources; built-in K3s kubectl kustomize |
| Expected containers | awx-manager and kube-rbac-proxy |
| Metrics | Internal ClusterIP service; authenticated/authorized proxy retained |
| PostgreSQL | Existing dedicated StorageClass and 80 GiB static PV remain Available |
| AWS, Ansible provisioning, OPNsense, public ingress | Outside scope |

Operator permissions include management of workloads, Secrets and PVCs within the AWX namespace, and upstream-defined cluster-scoped CRDs and proxy permissions. Review and preserve the pinned RBAC; no cluster-admin binding for the operator. Do not broaden privileges, expose the metrics endpoint externally, create registry credentials or change the default Kubernetes context.

## 3. Release and provenance review — 2026-12-25

**Approved release: AWX Operator 2.19.1.** The [official release list](https://github.com/ansible/awx-operator/releases) identifies 2.19.1 (2024-07-02) as Latest and associates it with AWX 24.6.1. An earlier Secure Headway research VM successfully ran this operator and replacement proxy on K3s v1.37.2+k3s1. This is historical evidence, not vendor certification of the target K3s v1.37.4+k3s1 combination. AWX 24.6.1 and PostgreSQL 15 are context for the next milestone, not deployment approvals here. The release is aged; security/advisory review is not an assertion of absence of vulnerabilities or a production suitability assessment.

[Official installation instructions](https://docs.ansible.com/projects/awx-operator/en/latest/installation/basic-install.html) specify Kustomize. Use the [immutable release commit](https://github.com/ansible/awx-operator/commit/dd37ebd440edf953d822f2c134833a44a8e77532) rather than remote Kustomize resources at a mutable tag. GitHub reports a verified commit signature; no independent offline signature/key or image attestation verification performed. All 20 required source files were independently retrieved via tag and full commit, matched byte-for-byte and matched the reported Git blob SHA-1 when recomputed. SHA-256 and lengths appear in Appendix A.

### Approved image pins — fresh registry verification required

| Image | Historical manifest-list/index digest | Historical linux/amd64 child digest |
|---|---|---|
| quay.io/ansible/awx-operator:2.19.1 | sha256:7302e0c8e5a79c11275848b36c63c61d8e7487840164c109b7cda9aa93456901 | sha256:53ac69ccc5d8f492f92daa9bfee894797a3aa091bc9291c80b333ebc04779a33 |
| quay.io/brancz/kube-rbac-proxy:v0.15.0 | sha256:2c7b120590cbe9f634f5099f2cbb91d0b668569023a81505ca124a5c437e7663 | sha256:a02db6144ae2a082e799f0c3a4ecd82f28a91dbd9885040221ff904e957ab95a |

The pins are from successful AWX-007D/E and AWX-007J/K/M/N historical research, not newly retrieved registry metadata. Fresh Quay API retrieval was unavailable in research. Before deployment, retrieve the registry index and linux/amd64 child by immutable digest, independently hash exact response bytes and verify descriptors, image config platform and expected image associations. Fail closed if unavailable or mismatched; no silent fallback/tag update. Verify the running container identities against the approved image chain after pull and after restart. Registry TLS and content digests provide transport and content integrity, not independent publisher authentication or a vulnerability assessment. User approved this residual trust and compatibility limitation on 2026-12-25. Step 2 freshly verifies the registry from the Ubuntu VM; Step 3 repeats and retains the exact received manifest and config bytes.

### Known proxy correction

The pinned [manager proxy patch](https://github.com/ansible/awx-operator/blob/dd37ebd440edf953d822f2c134833a44a8e77532/config/default/manager_auth_proxy_patch.yaml) references gcr.io/kubebuilder/kube-rbac-proxy:v0.15.0. That image failed with NotFound in the research VM. The [Kubebuilder discontinuation notice](https://github.com/kubernetes-sigs/kubebuilder/discussions/3907) and [AWX issue](https://github.com/ansible/awx/issues/16335) corroborate the retired registry and replacement workaround. Retain the proxy's existing authentication/authorization and network configuration, override only the image with the historically tested Quay replacement and digest. Do not disable the proxy to make an unhealthy deployment pass. The pinned upstream manager references a Red Hat image pull secret; remove that unused deployment reference for the explicitly public pinned images, without creating/deleting or reading any Secret. Review the explicit patch and reject unapproved differences. This is a community workaround, not an official new AWX Operator release.

## 4. Execution approach

One consolidated PowerShell controller and one guest script, retrieved by immutable repository commits with expected SHA-256 and PowerShell syntax gate. No manual edits to customer scripts. Run once per activity from the physical Hyper-V host with elevated Windows PowerShell 5.1 x64, using the existing verified SSH trust and native authentication prompts. Read-only procedures execute after automated checks; separate authorization before acquisitions, filesystem/cluster changes and restarts.

Use the configuration and local evidence from AWX-006; do not hard-code a customer's VM name, IP, credentials or identifiers. Match the new boot, node and PV identity, K3s embedded executable digest, 100 GiB or approved larger database disk with 80 GiB PV, storage startup guard, mount identity, Kubernetes readiness, and evidence lineage. Preserve all other VMs/clusters. Use root-controlled artifact storage, explicit local kubeconfig and namespace on every operation. Fail on existing conflicting resources, unexpected namespace objects, manifests, images, missing dependencies or stale evidence. Do not automatically delete resources, replay interrupted mutations or bypass verification.

<a id="run-awx-007-r02"></a>

### Run AWX-007 R06

On the physical Hyper-V host, open elevated Windows PowerShell 5.1 x64 under the Windows account used for the installation. The Ubuntu VM must be running, with AWX-006 R06 Step 7 passed. Use the same launcher for each of the seven activities. It reads local evidence to select the next incomplete step, verifies both scripts by immutable commit and SHA-256, and parses the controller before execution. Do not edit the scripts or checksum values.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or
        $PSVersionTable.PSVersion.Major -ne 5 -or
        $PSVersionTable.PSVersion.Minor -ne 1 -or
        -not [Environment]::Is64BitProcess) {
        throw 'Use Windows PowerShell 5.1 x64.'
    }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevation required.'
        }
    } finally { $identity.Dispose() }

    $baseUri = 'https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/'
    $relativePath = 'documentation/installation/installation-runbook-scripts/'
    $files = @(
        @{ Name = 'AWX-007-R06.ps1'; Commit = 'b14fbdaa7cfc5a211e7adcf9d329f3426bb2267f'; SHA256 = '7BDF085E1919731CD3B7874BCC521D2DAE8629747F9D7219680BF532DB77D039' }
        @{ Name = 'AWX-007-Guest-R02.sh'; Commit = '95343c0d2d58f099ace4ce953edf751ce620f19a'; SHA256 = '5685C7B35E2AD9E79E26FA5344A740D2495476972D591840BC972331CB53C858' }
    )
    $dir = Join-Path $env:TEMP ('AWX-007-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    try {
        foreach ($source in $files) {
            $url = $baseUri + $source.Commit + '/' + $relativePath + $source.Name
            $path = Join-Path $dir $source.Name
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $path
            if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -cne $source.SHA256) {
                throw "Checksum mismatch: $($source.Name)"
            }
        }
        $controller = Join-Path $dir 'AWX-007-R06.ps1'
        $guest = Join-Path $dir 'AWX-007-Guest-R02.sh'
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile(
            $controller, [ref]$tokens, [ref]$errors
        )
        if ($errors.Count -gt 0) { $errors | Out-Host; throw 'Syntax validation failed.' }
        foreach ($source in $files) {
            if ((Get-FileHash -LiteralPath (Join-Path $dir $source.Name) -Algorithm SHA256).Hash -cne $source.SHA256) {
                throw "Pre-execution checksum mismatch: $($source.Name)"
            }
        }
        Write-Host 'AWX-007 R06 script integrity and PowerShell syntax: PASS'
        & $controller -GuestScriptPath $guest
    } finally {
        Remove-Item -LiteralPath $dir -Recurse -Force
    }
}
```

For a new installation, start with AWX-007.1 and review its output. R06 accepts only the corrected chain and matching R06 evidence; matching R06 pending Step 5 may use the existing verification-only recovery. Historical R01/R02 evidence must use the archived procedure. Do not delete resources or pending markers. Run the same launcher again for each subsequent step. Enter SSH passphrase/password and sudo password only at native prompts. A completed step ends with `=== END AWX-007 R06 | Step n | PASS ===`. Stop on failure; do not remove pending markers, delete resources or retry a mutation. After all seven steps pass, a rerun reports prior completion, not renewed verification.

**Implementation and verification details:** Step 1 checks CPU (at least two logical processors), memory (at least 4 GiB reported), OS free disk (5 GiB), Python PyYAML availability and Kubernetes APIs. These are script preflight floors, not production sizing recommendations; the reference VM retains 4 vCPU and 12 GiB. Step 2 accesses public Quay registry manifests by digest and independently hashes the exact index, matching amd64 child and config, without storing authorization tokens. Step 3 downloads exact source files on the host and transfers the ZIP over verified SSH; guest extracts only the allowlisted content with exact byte/hash verification. No mutable tags, remote Kustomize dependencies, or secret changes. Create only the 16 reviewed objects (namespace first, remaining 15 after server-side dry-run). Root-owned source/render/registry proof is retained under `/var/lib/secureheadway-awx-007/<VM-ID>/`; host source and ZIP under `AWX-Operator-R01-<run token>`. Step evidence is retained as `Verification/AWX-007-Step-01.json` through `AWX-007-Step-07.json`. Host and guest pending mutation markers prevent automatic replay. No forced shutdown or automated rollback.

**Development validation:** All 20 source files freshly matched approved hashes. Bash syntax and embedded Python compilation passed. Source-derived 16-resource render fixture and exact three-field change check passed; unexpected resource, altered proxy, unapproved pull-secret reference and image rejection fixtures passed. Mocked registry success and corrupt child/config rejection passed; guest hash and compressed command length checks passed. R01 reference Steps 1–4 passed, including live registry verification, source acquisition and Kustomize render, and namespace creation. Step 5 created the resources, and read-only D01 showed both containers Ready, four CRDs, leader election and internal metrics endpoint. D02 showed that only the API-generated manager Role creationTimestamp differed; all four Role/ClusterRole rule lists were identical. R02 offline regression fixtures passed for the timestamp normalization, rejection of changed RBAC/metadata and mismatched pending recovery identity/stage/status/attempt/boot, and the guarded branch retains the full verifier with no Kubernetes mutation. R02 reference recovery, image identity, separate readiness and automatic restart verification all passed as reported in the operator console transcripts. See [clean-rebuild verification](../../verification/AWX-Clean-Rebuild-Verification.md#2026-12-25--awx-007-permanent-reference-awx-operator-verification). This demonstrates the reference installation, not exhaustive negative-path tests or universal compatibility. The launcher checks PowerShell syntax locally before execution. No infrastructure changes were performed by the assistant.

**Historical R02 recovery (archived revision set):** R01 incorrectly compared the pinned upstream Role's `metadata.creationTimestamp: null` to the API-generated timestamp. R02 recognizes only a valid generated timestamp for a null top-level desired creationTimestamp, without changing the rendered artifact or ignoring other metadata. Role and ClusterRole rules must match exactly; role references remain exact. Readiness waits report the current verification condition periodically. The controller accepts matching R01 Steps 1–4 and matching pending Step 5 host/guest records. Guest recovery requires the same boot, namespace, installation, node and PV identity and independently re-verifies every approved resource and running container image. It does not create, apply, restart, delete or re-pull resources. The original pending records are archived after successful validation; the completed R01 evidence is preserved. Other pending mutations stop for review. No approved image, source or permission changes.

## 5. Installation activities

<a id="awx-007-step-1"></a>

### AWX-007.1 — Verify Kubernetes prerequisites

If the verified guest reports missing PyYAML (python3 -c 'import yaml' fails), follow the [conditional signed Ubuntu utility procedure](../architecture/AWX-External-Dependencies.md#conditional-ubuntu-utilities) for python3-yaml only. Repeat the capability check and AWX-007.1. No arbitrary minimum version or automatic package upgrade. R06 requires the corrected AWX-006 archive and system-image verification evidence; the previous Operator image registry checks and source pins are unchanged.
Read-only: verify AWX-006 completion, target, node and K3s identity, API and system workloads, storage mount and PV, CPU/memory, built-in Kustomize capability, absence of existing AWX namespace/CRDs/operator and PVCs, and supported required API groups. Do not modify the cluster.

<a id="awx-007-step-2"></a>

### AWX-007.2 — Verify approved operator release
Confirm approved exact commit, source manifest, operator/proxy index and platform digests and trust decision. Read-only registry/provenance and compatibility preflight; unknown or unavailable information blocks deployment rather than introducing mutable references.

<a id="awx-007-step-3"></a>

### AWX-007.3 — Acquire and verify installation artifacts
Acquire only the approved 20 source files by full commit and verify lengths and SHA-256 on host and guest; verify registry manifests and platform config. Render the verified local sources using K3s built-in Kustomize. Apply the three approved render-time changes in the guest script: replace the two Deployment container image fields with their approved index digest references and remove the exact unused public-image pull-secret reference. Retain the upstream render and the reviewed final namespace and operator JSON artifacts; verify the final artifact equals the original resource inventory with only those changes. Retain exact original and rendered artifacts/hashes locally. Inspect the 16 expected resources (namespace, four CRDs, service account, RBAC, ConfigMap, metrics Service and operator Deployment), object identities, APIs, namespace scope, RBAC, resource limits, image refs and security settings. No AWX CR, PVC, PostgreSQL deployment, external service or other unapproved resource. No Kubernetes resource created.

<a id="awx-007-step-4"></a>

### AWX-007.4 — Create AWX namespace
Verify absence and authorize creation of only the rendered `awx` namespace. Confirm Active and no unrelated resources. No operator or AWX application installed.

<a id="awx-007-step-5"></a>

### AWX-007.5 — Deploy AWX Operator
Recheck exact rendered artifact, namespace/provenance and resource absence; perform strict Kubernetes server-side dry-run of the reviewed resources. Authorize creation of only the expected operator objects. Use bounded waits and normal verified image pulls. No AWX instance or PostgreSQL database created. If creation partially succeeds, preserve evidence and stop for review; never delete CRDs or automatically replay the operation.

<a id="awx-007-step-6"></a>

### AWX-007.6 — Verify operator readiness
Verify four CRDs Established/served, operator Deployment one available replica, 2/2 Ready containers, matching image identity, correct namespace, service account, leader election, metrics Service/endpoints and expected RBAC. Confirm no AWX custom resources, application deployments, database StatefulSets or PVCs; existing PV remains Available and K3s Ready. Summarize only non-secret evidence; no raw logs/credentials/config dumps.

<a id="awx-007-step-7"></a>

### AWX-007.7 — Restart and verify
Authorize graceful VM restart. Verify new boot, automatic mount and K3s startup, node/PV identity, unchanged namespace and operator Deployment/CRD identities, renewed operator readiness and image identity after restart, no AWX application or PostgreSQL workload. Record evidence. No manual service startup or mount restoration.

## 6. Expected outcome

Operator is operational and remains operational after VM restart, existing Kubernetes/storage configuration is preserved, PostgreSQL PV remains Available, approved artifacts and sanitized step evidence are retained. Only after AWX-007 PASS proceed to separate AWX-008 design and release review. A successful operator rollout is not proof that AWX application reconciliation and database storage binding work.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-007 activity list](AWX-Installation-Runbook.md#102-installation-activities) · [Previous: AWX-006](AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006) · [Next after PASS: AWX-008](AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008)


## Appendix A — Approved immutable source manifest

All paths are relative to ansible/awx-operator at dd37ebd440edf953d822f2c134833a44a8e77532. Each file was retrieved by tag and full commit with byte equality; local Git blob SHA-1 recomputation matched GitHub blob identity. SHA-256 values pin the exact UTF-8 bytes including line endings. Only these files are required by the pinned default Kustomize dependency tree.

| Path | Bytes | SHA-256 |
|---|---:|---|
| `config/default/kustomization.yaml` | 872 | `28C1BF3F11B52AFAF8DF331012C2B3DE1608ABE333CF252B3B5BFECF6C5F0558` |
| `config/default/manager_auth_proxy_patch.yaml` | 1143 | `4883CD2752F2223CF80D7BA91014F3F976B0CA63C67887462B5567A02C63EB43` |
| `config/manager/kustomization.yaml` | 316 | `E66B62D386ECE6D66B69ED0F5C4B129BA6413EBFE80C19877EEC7F45949F7E94` |
| `config/manager/manager.yaml` | 2397 | `498A86EB3DE2F63A2AA9C2712AB5967EC8F92EFE129B769449EDF455314F1096` |
| `config/manager/controller_manager_config.yaml` | 897 | `C7D1E4C9A1B9BC2428D9D33BBA9764C7D1C51563D02C708DCF7C43658D7B624B` |
| `config/crd/kustomization.yaml` | 405 | `FAF370A0439962712754068389ACA154750FC8508658BF5C6FF95C0831CC4301` |
| `config/crd/bases/awx.ansible.com_awxs.yaml` | 90998 | `AE553CB0CEC8F07D920A541654F59486C66A08CCDA53E6F41CCDF14368379EE8` |
| `config/crd/bases/awx.ansible.com_awxbackups.yaml` | 5794 | `55A54CB986D2C98ECBFB59CABE5098B2664904CEDA0C8CFD96E37064365FBA71` |
| `config/crd/bases/awx.ansible.com_awxrestores.yaml` | 5913 | `7C383A5EC8DC4AA839336120424A928063C04DF27CAB2E456BB8CCBCACE4C70B` |
| `config/crd/bases/awx.ansible.com_awxmeshingresses.yaml` | 21053 | `B8FBB352B13298B5E5C2CD80B68541E85BD0984162F495EC1266287907D1F4E6` |
| `config/rbac/kustomization.yaml` | 693 | `F2C96481BB1050C3C524222AAB0808FEFE34117497DB20B14FB7F562A851CD0C` |
| `config/rbac/service_account.yaml` | 93 | `825ECFE0AF80CF0429628F1A210BE3FE039B290D399CAAA632C014651CC54C52` |
| `config/rbac/role.yaml` | 2490 | `12BDC53A44AE0C00D3FB144B26D83E715AEDE80DFA2C30BD50C628C26CF17F04` |
| `config/rbac/role_binding.yaml` | 254 | `221D35EEBF2F757D265A3F065F8AD3FC277FBB34AEAB649FDF0D118637FF31F7` |
| `config/rbac/leader_election_role.yaml` | 476 | `48F377170A622E1C59E5553168144C606E84967ED31F31431B7E3A1F84392F3A` |
| `config/rbac/leader_election_role_binding.yaml` | 274 | `AE75534F40D53D1C287607EDD33B4CD54BD613F1FF5D2FF078CAEB53F0B685ED` |
| `config/rbac/auth_proxy_service.yaml` | 286 | `4E09FD89EC2A92193CD4BCFA6CA4F135C02D8703106D9BEF5C268DA1D8695032` |
| `config/rbac/auth_proxy_role.yaml` | 280 | `711C647635220035FA64424EA9F0398BE7D02DE1480C2122F108A53254D33DFE` |
| `config/rbac/auth_proxy_role_binding.yaml` | 268 | `900E0937FBCFDD4A5D7C44461675BABBDD65224F4EF8544F138E5E5060F7D923` |
| `config/rbac/auth_proxy_client_clusterrole.yaml` | 150 | `265C1A9EB994019C6F8CF3F919A83452BB3615893D15BEDFE65399BC369D7F6F` |

Source and image pins approved. Live registry and Kubernetes verification remain mandatory.

**Navigation:** [Installation roadmap](AWX-Installation-Runbook.md#21-installation-activities) · [Return to AWX-007 activity list](AWX-Installation-Runbook.md#102-installation-activities) · [Previous: AWX-006](AWX-Installation-Runbook.md#9-install-and-configure-k3s-awx-006) · [Next after PASS: AWX-008](AWX-Installation-Runbook.md#11-deploy-awx-and-postgresql-awx-008)
