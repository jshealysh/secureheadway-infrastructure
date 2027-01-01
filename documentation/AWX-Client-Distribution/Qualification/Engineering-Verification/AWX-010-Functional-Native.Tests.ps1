#requires -Version 5.1
# Read-only offline fixture. Extract actual functions without running installers,
# importing Hyper-V, calling AWX, or accessing actual installation evidence.
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$controller=Join-Path $PSScriptRoot '..\..\..\installation\installation-runbook-scripts\AWX-011-012-R07.ps1'
$t=$null;$e=$null
$ast=[System.Management.Automation.Language.Parser]::ParseFile($controller,[ref]$t,[ref]$e)
if(@($e).Count){throw 'Controller syntax errors.'}
foreach($name in @('Guard','EmptyVars','CheckJobSettings','GetLatestSmokeJobId','CheckEngineeringJobArguments','CheckObserved')){
    $node=$ast.Find({param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq $name},$true)
    if(!$node){throw "Missing function $name"}
    . ([scriptblock]::Create($node.Extent.Text))
}
function New-ObjectFromJson($value){$value | ConvertTo-Json -Depth 15 | ConvertFrom-Json}
function ExpectFailure([scriptblock]$Test,[string]$Expected){
    $failed=$false
    try{& $Test}catch{if($_.Exception.Message -notlike "*$Expected*"){throw};$failed=$true}
    if(!$failed){throw "Expected failure: $Expected"}
}
$job=[pscustomobject]@{id=3;project=1;inventory=2;job_template=9;execution_environment=4;status='successful';scm_revision='';playbook='ansible/playbooks/awx-smoke-test.yml';limit='localhost';job_type='run';started='2026-12-31T18:00:01Z';finished='2026-12-31T18:00:03Z';event_processing_finished=$true;launch_type='manual';extra_vars='{}';job_tags='';skip_tags='';job_slice_count=1;scm_branch='';CredentialCount=0}
# Crucial real schema fixture: job has NO become_enabled field.
CheckJobSettings $job
$tpl=New-ObjectFromJson $job
$tpl | Add-Member -NotePropertyName become_enabled -NotePropertyValue $false
CheckJobSettings $tpl -Template
$tpl.become_enabled=$true
ExpectFailure {CheckJobSettings $tpl -Template} 'Disable template Privilege Escalation'
$tpl.become_enabled=$false
$job.limit='all'
ExpectFailure {CheckJobSettings $job} 'not the isolated smoke configuration'
$job.limit='localhost'
Guard ((GetLatestSmokeJobId ([pscustomobject]@{count=2;results=@([pscustomobject]@{id=3})})) -eq 3) 'Latest existing job not selected.'
ExpectFailure {GetLatestSmokeJobId ([pscustomobject]@{count=0;results=@()})} 'No job found'
ExpectFailure {GetLatestSmokeJobId ([pscustomobject]@{count=2;results=@([pscustomobject]@{id=3},[pscustomobject]@{id=2})})} 'No job found'
$engineering=[pscustomobject]@{job_args='["ansible-playbook","-i","/runner/inventory","ansible/playbooks/awx-smoke-test.yml"]'}
Guard ((CheckEngineeringJobArguments $engineering) -cmatch '^[A-F0-9]{64}$') 'Engineering args digest missing.'
$engineering.job_args='["ansible-playbook","--become","ansible/playbooks/awx-smoke-test.yml"]'
ExpectFailure {CheckEngineeringJobArguments $engineering} 'Unexpected privilege escalation'
$engineering.job_args='["ansible-playbook","-b","ansible/playbooks/awx-smoke-test.yml"]'
ExpectFailure {CheckEngineeringJobArguments $engineering} 'Unexpected privilege escalation'
$engineering.job_args='{}'
ExpectFailure {CheckEngineeringJobArguments $engineering} 'arguments malformed'
# Mock only evidence IO, exercising the real final consumer against the actual
# functional schema, with a clean output fixture and no runtime fields.
$vmid='11111111-2222-3333-4444-555555555555';$cfgHash='CFG';$restartHash='RST'
$approvedEE='quay.io/ansible/awx-ee:24.6.1@sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
$app=New-ObjectFromJson @{Guest=@{https_url='https://192.0.2.10'}}
$nine=[pscustomobject]@{TimestampUtc='2026-12-31T17:59:00Z'}
# Make timestamps past relative to the test machine, independent of its date.
$job.started=[DateTimeOffset]::UtcNow.AddMinutes(-5).ToString('o')
$job.finished=[DateTimeOffset]::UtcNow.AddMinutes(-4).ToString('o')
$nine.TimestampUtc=[DateTimeOffset]::UtcNow.AddMinutes(-10).ToString('o')
$tpl.id=9
$project=New-ObjectFromJson @{id=1;scm_type='';local_path='secureheadway-awx-smoke';scm_url='';scm_revision='';status='ok';credential=$null}
$files=@{
    project=$project; job=$job
    host=(New-ObjectFromJson @{vmid=$vmid;computer=$env:COMPUTERNAME;hypervisor=$true;ApplicableAWX001='OPERATOR_CONFIRMED';VMTopology='PASS'})
    settings=(New-ObjectFromJson @{project=$project;template=$tpl;inventory=@{id=2};host=@{name='localhost';enabled=$true};execution_environment=@{id=4;image=$approvedEE}})
}
$hashes=@{project='P';job='J';host='H';settings='S';stdout='O'}
function TrackPrivateFile([string]$Path){Guard ($hashes.ContainsKey($Path)) 'Missing fixture file';$Path}
function TrackedJson([string]$Path){$files[$Path]}
$script:output=@'
TASK [Begin verification] ****
ok: [localhost] => {"msg":"=== BEGIN AWX Smoke Test ==="}
TASK [Verify Ansible version] ****
ok: [localhost] => {"msg":"Ansible version: 2.15.12"}
TASK [Verify Python availability] ****
ok: [localhost]
TASK [Display Python version] ****
ok: [localhost] => {"msg":"Python 3.9.19"}
TASK [Complete verification] ****
ok: [localhost] => {"msg":"=== END AWX Smoke Test: PASS ==="}
PLAY RECAP ****
localhost : ok=5 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
'@
function Get-Content([string]$LiteralPath,[switch]$Raw){Guard ($LiteralPath -ceq 'stdout') 'Wrong fixture output path';$script:output}
$checks=[ordered]@{};1..6 | ForEach-Object {$checks['SMOKE-V{0:D2}' -f $_]='OBSERVED_PASS'}
$ObservationPath='observation'
$o=New-ObjectFromJson @{
    Schema='AWX-010-R06-functional';VMId=$vmid;ConfigurationSHA256=$cfgHash;RestartEvidenceSHA256=$restartHash
    Controller=$app.Guest.https_url;AWXVersion='24.6.1';HostPrerequisites='OBSERVED_PASS';CurrentAuthenticatedAccess='OBSERVED_PASS'
    ProjectDetailsPath='project';HostEvidencePath='host';JobDetailsPath='job';StdoutPath='stdout';StdoutSHA256='O';SettingsEvidencePath='settings'
    Checks=$checks;ProjectId=1;InventoryId=2;TemplateId=9;EEId=4;JobId=3;ProjectSCMType='';ProjectLocalPath='secureheadway-awx-smoke';ProjectSCMURL='';ProjectSCMRevision='';JobRevision='';ProjectStatus='ok'
    JobStatus='successful';Playbook=$job.playbook;Limit='localhost';InventoryHost='localhost';JobType='run';EEImage=$approvedEE
    JobStartedUtc=$job.started;JobFinishedUtc=$job.finished;FileHashes=$hashes
}
CheckObserved $o -SmokeOnly
$job.status='failed';ExpectFailure {CheckObserved $o -SmokeOnly} 'Actual job API readback differs';$job.status='successful'
$job.event_processing_finished=$false;ExpectFailure {CheckObserved $o -SmokeOnly} 'Completed manual credential-free job required';$job.event_processing_finished=$true
$job.execution_environment=99;ExpectFailure {CheckObserved $o -SmokeOnly} 'Actual job API readback differs';$job.execution_environment=4
$job.job_template=8;ExpectFailure {CheckObserved $o -SmokeOnly} 'Actual job API readback differs';$job.job_template=9
$job.CredentialCount=1;ExpectFailure {CheckObserved $o -SmokeOnly} 'Completed manual credential-free job required';$job.CredentialCount=0
$originalOutput=$script:output;$script:output=$script:output.Replace('failed=0','failed=1')
ExpectFailure {CheckObserved $o -SmokeOnly} 'not a clean localhost-only success';$script:output=$originalOutput
$script:output=$script:output.Replace('=== END AWX Smoke Test: PASS ===','missing')
ExpectFailure {CheckObserved $o -SmokeOnly} 'markers/version output missing';$script:output=$originalOutput
$hashes.stdout='changed';ExpectFailure {CheckObserved $o -SmokeOnly} 'stdout hash differs';$hashes.stdout='O'
$o.Schema='AWX-010-R06-engineering';ExpectFailure {CheckObserved $o -SmokeOnly} 'not bound to this installation';$o.Schema='AWX-010-R06-functional'
$nine.TimestampUtc=[DateTimeOffset]::UtcNow.AddMinutes(-3).ToString('o');ExpectFailure {CheckObserved $o -SmokeOnly} 'not a completed post-restart observation'
Write-Host 'PASS: actual R07 functional settings, latest-job selection, engineering argument guard, exact evidence validation and negative cases.'
