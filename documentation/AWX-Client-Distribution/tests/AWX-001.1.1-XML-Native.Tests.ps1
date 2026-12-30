# Native PowerShell regression fixture. No host event/device queries or launcher dispatch.
# Run only from a trusted source checkout; reads candidate files and runs the extracted parser function.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$SourceRoot)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion -lt [version]'5.1') {
    throw 'Use Windows PowerShell 5.1.'
}
$base = 'documentation/installation/hardware-verification-scripts'
$src = Join-Path $SourceRoot "$base/AWX-001.1.1-R04.ps1"
function Read-Ast([string]$Path) {
    $tokens = $null; $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($Path,[ref]$tokens,[ref]$errors)
    if (@($errors).Count -gt 0) { $errors | Out-Host; throw "Parse failure: $Path" }
    return $ast
}
$ast = Read-Ast $src
$null = Read-Ast (Join-Path $SourceRoot "$base/AWX-001.1.1.1-R04.ps1")
$null = Read-Ast (Join-Path $SourceRoot 'Invoke-AWXComponent.ps1')
$functions = @($ast.FindAll({
    param($node)
    $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
    $node.Name -ceq 'Get-WheaEventData'
}, $true))
if ($functions.Count -ne 1) { throw 'Expected exact diagnostic XML extraction function.' }
# Load only the actual diagnostic function, never execute its top-level script.
. ([scriptblock]::Create($functions[0].Extent.Text))
$fields = @('ErrorSource','PortType','Segment','Bus','Device','Function',
    'SecondaryBus','SecondaryDevice','SecondaryFunction','VendorID','DeviceID',
    'ClassCode','PrimaryDeviceName','SecondaryDeviceName')
function Assert-Case([string]$Name,[xml]$Document,[hashtable]$Expected) {
    $actual = Get-WheaEventData -EventXml $Document -Fields $fields
    if ($actual -isnot [hashtable] -or $actual.Count -ne $Expected.Count) {
        throw "Unexpected extraction result count: $Name"
    }
    foreach ($key in $Expected.Keys) {
        if (-not $actual.ContainsKey($key) -or $actual[$key] -cne $Expected[$key]) {
            throw "Unexpected extracted field: $Name / $key"
        }
    }
    foreach ($field in $fields) {
        if (-not $Expected.ContainsKey($field) -and $null -ne $actual[$field]) {
            throw "Missing field must remain null: $Name / $field"
        }
    }
    Write-Host "PASS: $Name"
}
Assert-Case 'standard namespaced event' ([xml]'<Event xmlns="http://schemas.microsoft.com/win/2004/08/events/event"><EventData><Data Name="VendorID">0x1234</Data><Data Name="PrimaryDeviceName">PCI&amp;EXAMPLE</Data><Data Name="Bus">0x0</Data></EventData></Event>') @{VendorID='0x1234';PrimaryDeviceName='PCI&EXAMPLE';Bus='0x0'}
Assert-Case 'empty self-closing and explicit empty fields' ([xml]'<Event><EventData><Data Name="SecondaryDeviceName"/><Data Name="DeviceID"></Data></EventData></Event>') @{SecondaryDeviceName='';DeviceID=''}
Assert-Case 'empty and populated siblings' ([xml]'<Event><EventData><Data Name="ClassCode"/><Data Name="VendorID">0x4321</Data></EventData></Event>') @{ClassCode='';VendorID='0x4321'}
Assert-Case 'missing fields and unapproved fields' ([xml]'<Event><EventData><Data Name="ErrorSource">4</Data><Data Name="RawData">DO NOT RETURN</Data><Data>unnamed</Data><Data Name="">blank name</Data></EventData></Event>') @{ErrorSource='4'}
Assert-Case 'no EventData' ([xml]'<Event xmlns="http://schemas.microsoft.com/win/2004/08/events/event"><System/></Event>') @{}
Assert-Case 'empty EventData' ([xml]'<Event><EventData/></Event>') @{}
Assert-Case 'CDATA value' ([xml]'<Event><EventData><Data Name="PrimaryDeviceName"><![CDATA[PCI&EXAMPLE]]></Data></EventData></Event>') @{PrimaryDeviceName='PCI&EXAMPLE'}
Assert-Case 'duplicate field retains prior last-value semantics' ([xml]'<Event><EventData><Data Name="VendorID">first</Data><Data Name="vendorid">last</Data></EventData></Event>') @{VendorID='last'}
Write-Host 'NATIVE XML EXTRACTOR FIXTURE: PASS (no hardware queries or installation execution)'
