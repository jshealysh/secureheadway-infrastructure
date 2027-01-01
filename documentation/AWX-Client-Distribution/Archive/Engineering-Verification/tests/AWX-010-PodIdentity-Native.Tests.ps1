#requires -Version 5.1
# Engineering-only unit fixtures. No AWX, SSH, Hyper-V, network or installer execution.
$ErrorActionPreference = 'Stop'
$path = Join-Path $PSScriptRoot '..\..\installation\installation-runbook-scripts\AWX-011-012-R05.ps1'
$tokens=$null; $errors=$null
$ast=[System.Management.Automation.Language.Parser]::ParseFile($path,[ref]$tokens,[ref]$errors)
if (@($errors).Count -ne 0) { throw 'Controller native syntax failed.' }
$names=@('Test-AwxJobPodIdentity','CheckRuntime','Guard')
foreach($name in $names) {
    $matches=@($ast.FindAll({param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq $name},$false))
    if($matches.Count -ne 1){throw "Function not unique: $name"}
    . ([scriptblock]::Create($matches[0].Extent.Text))
}
$cases=@(
    @{Name='explicit';Pod='automation-job-42';Generate='';Ok=$true},
    @{Name='generated';Pod='automation-job-42-k5p7w';Generate='automation-job-42-';Ok=$true},
    @{Name='wrong ID';Pod='automation-job-420-k5p7w';Generate='automation-job-420-';Ok=$false},
    @{Name='missing prefix';Pod='automation-job-42-k5p7w';Generate='';Ok=$false},
    @{Name='wrong prefix';Pod='automation-job-42-k5p7w';Generate='automation-job-43-';Ok=$false},
    @{Name='null metadata';Pod='automation-job-42-k5p7w';Generate=$null;Ok=$false},
    @{Name='short suffix';Pod='automation-job-42-k5p7';Generate='automation-job-42-';Ok=$false},
    @{Name='long suffix';Pod='automation-job-42-k5p7wx';Generate='automation-job-42-';Ok=$false},
    @{Name='case';Pod='automation-job-42-K5p7w';Generate='automation-job-42-';Ok=$false},
    @{Name='extra delimiter';Pod='automation-job-42-k5-p7w';Generate='automation-job-42-';Ok=$false},
    @{Name='trailing newline';Pod="automation-job-42-k5p7w`n";Generate='automation-job-42-';Ok=$false},
    @{Name='explicit with prefix';Pod='automation-job-42';Generate='automation-job-42-';Ok=$false}
)
foreach($case in $cases) {
    if ((Test-AwxJobPodIdentity '42' $case.Pod $case.Generate) -ne $case.Ok) { throw "Fixture failed: $($case.Name)" }
    Write-Host "PASS: $($case.Name)"
}
if (Test-AwxJobPodIdentity '042' 'automation-job-042' '') { throw 'Noncanonical job ID accepted.' }
# Exercise the full actual API job/runtime correlation, not merely name matching.
$approvedEE='quay.io/ansible/awx-ee:24.6.1@sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
$uuidPattern='^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
$manifest='sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
$config='sha256:f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217'
$runtime=[pscustomobject]@{started_utc='2026-12-31T12:00:00Z';finished_utc='2026-12-31T12:00:05Z';proof=[pscustomobject]@{
    job_id=42;pod='automation-job-42-k5p7w';pod_generate_name='automation-job-42-';pod_uid='11111111-2222-3333-4444-555555555555'
    namespace='awx';container=('containerd://' + ('a'*64));image=$approvedEE;manifest=$manifest;config=$config
    repo_digest=('quay.io/ansible/awx-ee@'+$manifest);image_id=$config;captured_utc='2026-12-31T12:00:03Z'
}}
$job=[pscustomobject]@{id=42;is_container_group=$true;work_unit_id='test-work-unit';started='2026-12-31T12:00:02Z';finished='2026-12-31T12:00:05Z'}
$source=[pscustomobject]@{Guest=[pscustomobject]@{boot='same-boot'}}
CheckRuntime $runtime $job $source $source
$job.id=43
$rejected=$false
try { CheckRuntime $runtime $job $source $source } catch { $rejected=$true }
if(!$rejected){throw 'Different API job ID accepted.'}
$job.id=42
$runtime.proof.config='sha256:' + ('b'*64)
$rejected=$false
try { CheckRuntime $runtime $job $source $source } catch { $rejected=$true }
if(!$rejected){throw 'Different image config accepted.'}
Write-Host 'PASS: actual CheckRuntime correlation and negative API job/image checks.'
