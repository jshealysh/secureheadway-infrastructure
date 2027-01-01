#requires -Version 5.1
# Engineering-only native parser and actual verifier function unit tests.
# No Hyper-V, SSH, AWX network access or installation invocation.
$ErrorActionPreference='Stop'
$path=Join-Path $PSScriptRoot '..\..\installation\installation-runbook-scripts\AWX-011-012-R06.ps1'
$tokens=$null;$errors=$null
$ast=[System.Management.Automation.Language.Parser]::ParseFile($path,[ref]$tokens,[ref]$errors)
if(@($errors).Count){throw 'Controller native syntax failed.'}
foreach($name in @('Guard','Test-AwxJobPodIdentity','CheckRuntime','Wait-AwxJobEvents')){
    $matches=@($ast.FindAll({param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq $name},$false))
    if($matches.Count -ne 1){throw "Function not unique: $name"}
    . ([scriptblock]::Create($matches[0].Extent.Text))
}
$approvedEE='quay.io/ansible/awx-ee:24.6.1@sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
$uuidPattern='^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
$manifest='sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
$config='sha256:f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217'
$index='sha256:89593d2a0268acacdbd1c075d8810ab50d961cf7769e36de19219bb6cb4efcc1'
$repo='quay.io/ansible/awx-ee'
$endpoint='unix:///run/k3s/containerd/containerd.sock'
$job=[pscustomobject]@{id=42;is_container_group=$true;work_unit_id='test-work-unit';started='2026-12-31T12:00:02.800Z';finished='2026-12-31T12:00:05Z'}
$source=[pscustomobject]@{Guest=[pscustomobject]@{boot='same-boot'}}
function MakeRuntime {
    [pscustomobject]@{started_utc='2026-12-31T12:00:00Z';finished_utc='2026-12-31T12:00:08Z';proof=[pscustomobject]@{
        job_id=42;pod='automation-job-42-k5p7w';pod_generate_name='automation-job-42-';pod_uid='11111111-2222-3333-4444-555555555555'
        namespace='awx';container=('containerd://' + ('a'*64));image=$approvedEE;manifest=$manifest;config=$config
        repo_digest=($repo+'@'+$manifest);image_id=$manifest;captured_utc='2026-12-31T12:00:04Z'
        cri_endpoint=$endpoint;cri_lookup=($repo+'@'+$manifest);cri_lookup_mode='observed-repo-digest'
        capture_state='running';container_started_utc='2026-12-31T12:00:02Z';container_finished_utc=''
    }}
}
function Reject([string]$Name,[scriptblock]$Test,[string]$Expected) {
    $caught=$false
    try{& $Test}catch{if($_.Exception.Message -notlike "*$Expected*"){throw};$caught=$true}
    if(!$caught){throw "Unsafe fixture accepted: $Name"}
    Write-Host "PASS reject: $Name"
}
$r=MakeRuntime;CheckRuntime $r $job $source $source
$r=MakeRuntime;$r.proof.image_id=$config;$r.proof.cri_lookup=$config;$r.proof.cri_lookup_mode='observed-config';CheckRuntime $r $job $source $source
$r=MakeRuntime;$r.proof.image_id=$index;$r.proof.cri_lookup=$config;$r.proof.cri_lookup_mode='verified-config-fallback';CheckRuntime $r $job $source $source
$r=MakeRuntime;$r.proof.capture_state='terminated';$r.proof.container_finished_utc='2026-12-31T12:00:06Z';$r.proof.captured_utc='2026-12-31T12:00:07Z'
CheckRuntime $r $job $source $source
Write-Host 'PASS: running/terminated timing and immutable config/manifest/index resolution'
$r=MakeRuntime;$r.proof.cri_lookup=$manifest
Reject 'bare manifest digest lookup' {CheckRuntime $r $job $source $source} 'Immutable repository/config lookup'
$r=MakeRuntime;$r.proof.cri_endpoint='unix:///other.sock'
Reject 'other endpoint' {CheckRuntime $r $job $source $source} 'CRI endpoint differs'
$r=MakeRuntime;$r.proof.config='sha256:' + ('b'*64)
Reject 'other config' {CheckRuntime $r $job $source $source} 'manifest correlation'
$r=MakeRuntime;$r.proof.repo_digest=$repo+'@'+$index
Reject 'other manifest' {CheckRuntime $r $job $source $source} 'manifest correlation'
$r=MakeRuntime;$r.proof.pod='automation-job-43-x7k2m'
Reject 'other job pod' {CheckRuntime $r $job $source $source} 'pod name/generateName'
$r=MakeRuntime;$r.proof.container_started_utc='2026-12-31T11:59:58Z'
Reject 'old container' {CheckRuntime $r $job $source $source} 'does not bracket'
$r=MakeRuntime;$r.proof.captured_utc='2026-12-31T12:00:07Z'
Reject 'running snapshot after job finish' {CheckRuntime $r $job $source $source} 'Running container capture outside'
$r=MakeRuntime;$r.proof.capture_state='terminated';$r.proof.container_finished_utc='2026-12-31T12:00:07Z'
Reject 'future termination' {CheckRuntime $r $job $source $source} 'Terminated container interval'
$r=MakeRuntime;$r.proof.capture_state='terminated';$r.proof.container_finished_utc='2026-12-31T12:00:05Z';$r.proof.captured_utc='2026-12-31T12:03:01Z';$r.finished_utc='2026-12-31T12:03:02Z'
Reject 'outside observer window' {CheckRuntime $r $job $source $source} 'does not bracket'
$r=MakeRuntime
Reject 'changed boot' {CheckRuntime $r $job $source ([pscustomobject]@{Guest=[pscustomobject]@{boot='different'}})} 'does not bracket'
# Invoke the real bounded polling function with a deterministic, in-memory API.
function Start-Sleep([int]$Seconds){if($Seconds -ne 2){throw 'Unexpected wait interval'}}
function AwxGet([string]$Relative){
    if($Relative -cne '/api/v2/jobs/42/'){throw 'Unexpected API route'}
    $script:reads++
    if($script:responses.Count -gt 1){return $script:responses.Dequeue()}
    return $script:responses.Peek()
}
function ApiResult($Status,$Events,[int]$Id=42){[pscustomobject]@{id=$Id;status=$Status;event_processing_finished=$Events}}
function SetResponses($Values){
    $script:reads=0;$script:responses=New-Object 'System.Collections.Generic.Queue[object]'
    foreach($value in $Values){$script:responses.Enqueue($value)}
}
SetResponses @((ApiResult 'running' $false),(ApiResult 'successful' $false),(ApiResult 'successful' $true))
$result=Wait-AwxJobEvents 42
if($reads -ne 3 -or !$result.event_processing_finished){throw 'Delayed events not resolved'}
SetResponses @((ApiResult 'failed' $true))
Reject 'failed job' {Wait-AwxJobEvents 42} 'complete event processing not verified'
if($reads -ne 1){throw 'Failed job should stop immediately'}
SetResponses @((ApiResult 'successful' $false),(ApiResult 'successful' $true 43))
Reject 'different job during poll' {Wait-AwxJobEvents 42} 'Unexpected job ID'
SetResponses @((ApiResult 'successful' $false))
Reject 'incomplete events' {Wait-AwxJobEvents 42} 'complete event processing not verified'
if($reads -ne 61){throw 'Expected bounded 60 follow-up reads'}
Write-Host 'PASS: bounded job-event polling, strict job ID, complete successful events required.'
