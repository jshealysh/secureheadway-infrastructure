#requires -Version 5.1
<#
.SYNOPSIS
 Read-only native PowerShell parser and evidence validator regression.
.DESCRIPTION
 Run against an integrity-verified local copy of the approved source set.
 Parses source files but never dot-sources or executes an installation script.
 Only the identified, reviewed Test-Awx003VResults function from each
 consumer is invoked with synthetic records; no VM, files, network, trust
 or credentials are changed.
#>
[CmdletBinding()]
param([string]$ScriptRoot = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop' -or
    $PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -ne 1 -or
    ![Environment]::Is64BitProcess) { throw 'Run in Windows PowerShell 5.1 x64.' }

$consumers = @(
    'AWX-004-R05.ps1','AWX-005-R04.ps1','AWX-006-R06.ps1','AWX-007-R06.ps1',
    'AWX-008-R08.ps1','AWX-009-R06.ps1','AWX-011-012-R02.ps1'
)
$otherScripts = @(
    'AWX-001.1.1-R03.ps1','AWX-001.1.1.1-R02.ps1','AWX-001.2-R09.ps1',
    'AWX-001.2.1-R08.ps1','AWX-001.3.3-R06.ps1','AWX-001.3.4-R06.ps1',
    'AWX-001.4-R01.ps1','AWX-001.4.1-R01.ps1','AWX-001.5-R01.ps1',
    'AWX-001.5.1-R01.ps1','AWX-001.6-R02.ps1','AWX-001.6.1-R02.ps1',
    'AWX-002.2.2-R01.ps1','AWX-002.2.2.1-R01.ps1','AWX-002.2.3.2-R02.ps1',
    'AWX-002.3-R02.ps1','AWX-002.4-R02.ps1','AWX-002.5-R02.ps1',
    'AWX-002.6-12-R11.ps1','AWX-003-R09.ps1','AWX-003C-R02.ps1',
    'AWX-003-Reset-R03.ps1','AWX-003V-R08.ps1'
)
$definitions = @{}
foreach ($name in ($otherScripts + $consumers)) {
    # The optional hardware scripts may be in their original sibling directory.
    $path = Join-Path $ScriptRoot $name
    if (!(Test-Path -LiteralPath $path -PathType Leaf) -and $name -like 'AWX-001.1.1*') {
        $path = Join-Path (Join-Path (Split-Path $ScriptRoot -Parent) 'hardware-verification-scripts') $name
    }
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing source: $name" }
    $tokens = $null; $parseErrors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($path,[ref]$tokens,[ref]$parseErrors)
    if (@($parseErrors).Count) { throw "Syntax failure: $name - $($parseErrors | Out-String)" }
    Write-Host "Native syntax PASS: $name"
    if ($consumers -ccontains $name) {
        $defs = @($ast.FindAll({
            param($node)
            $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
            $node.Name -ceq 'Test-Awx003VResults'
        },$false))
        if ($defs.Count -ne 1) { throw "Expected one evidence validator: $name" }
        $definitions[$name] = $defs[0].Extent.Text
    }
}

$ids = @((1..13 | ForEach-Object { 'VM-V{0:D2}' -f $_ }) + (1..19 | ForEach-Object { 'OS-V{0:D2}' -f $_ }))
$valid = @($ids | ForEach-Object { [pscustomobject]@{Id=$_;Status='PASS'} })
$prefix = @($valid[0..30])
$cases = @(
    @{Name='all 32'; Rows=$valid; Expected=$true},
    @{Name='reordered'; Rows=@($valid | Sort-Object Id -Descending); Expected=$true},
    @{Name='historical 29'; Rows=@($valid[0..28]); Expected=$false},
    @{Name='missing'; Rows=$prefix; Expected=$false},
    @{Name='extra'; Rows=@($valid + @($valid[0])); Expected=$false},
    @{Name='duplicate'; Rows=@($prefix + @($valid[0])); Expected=$false},
    @{Name='unknown'; Rows=@($prefix + @([pscustomobject]@{Id='OS-V20';Status='PASS'})); Expected=$false},
    @{Name='wrong case'; Rows=@($prefix + @([pscustomobject]@{Id='os-v19';Status='PASS'})); Expected=$false},
    @{Name='missing property'; Rows=@($prefix + @([pscustomobject]@{Id='OS-V19'})); Expected=$false},
    @{Name='null row'; Rows=@($prefix + @($null)); Expected=$false},
    @{Name='malformed ID'; Rows=@($prefix + @([pscustomobject]@{Id=@('OS-V19');Status='PASS'})); Expected=$false},
    @{Name='malformed status'; Rows=@($prefix + @([pscustomobject]@{Id='OS-V19';Status=@('PASS')})); Expected=$false},
    @{Name='empty'; Rows=@(); Expected=$false},
    @{Name='null'; Rows=$null; Expected=$false}
)
foreach ($state in @('FAIL','REVIEW REQUIRED','NOT TESTED','NOT APPLICABLE','pass')) {
    $cases += @{Name=$state; Rows=@($prefix + @([pscustomobject]@{Id='OS-V19';Status=$state})); Expected=$false}
}
$reference = $definitions[$consumers[0]]
$count = 0
foreach ($name in $consumers) {
    if ($definitions[$name] -cne $reference) { throw "Validator source differs: $name" }
    # Child scope: execute only this approved function definition, never the script.
    $passed = & {
        param($definition,$fixtures)
        . ([scriptblock]::Create($definition))
        $n = 0
        foreach ($case in $fixtures) {
            $result = Test-Awx003VResults $case.Rows
            if ($result -isnot [bool] -or $result -ne $case.Expected) {
                throw "Evidence fixture failed: $($case.Name)"
            }
            $n++
        }
        $n
    } $definitions[$name] $cases
    if ($passed -ne $cases.Count) { throw "Fixture count mismatch: $name" }
    $count += $passed
    Write-Host "Native validator PASS: $name ($passed/$($cases.Count))"
}
Write-Host "=== AWX-CD-001A.8.1 native syntax and validator fixtures: PASS ($($otherScripts.Count + $consumers.Count) parsed; $count cases) ==="
