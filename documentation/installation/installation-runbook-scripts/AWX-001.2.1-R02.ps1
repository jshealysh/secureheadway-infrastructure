[CmdletBinding()]
param (
    # No mandatory binding: missing name fails in the body, not a prompt.
    [string]$ExpectedComputerName = '',
    # Untyped intentionally: reject non-Boolean input before any download.
    $ExecutionApproved = $false
)

& {
    # AWX-001.2.1 R02 - Retrieve, verify and invoke AWX-001.2 R03.
    # Run on the intended physical Windows host in elevated Windows PowerShell 5.1.
    # This invocation is read-only except for a temporary downloaded script file.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.2.1 R02 | Windows host ==='
    try {
        # 1. Inputs are supplied by the customer caller, never prompted.
        # Require a genuine Boolean; strings such as 'false' must not authorize execution.
        if ($ExecutionApproved -isnot [bool]) { throw 'ExecutionApproved must be Boolean.' }

        # 2. APPROVED SOURCE - do not change these release-specific values.
        # The commit pins the actual executable, not a moving main branch.
        $SourceCommit = '0a9c258a69a5d60d989382c2f1eb6a8a63530703'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.2-R03.ps1'
        $ExpectedSHA256 = '612376D707D3C5E90826E27C65FCDAC41B1ED7743D422EF11876148E713B6F2A'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 3. Validate the shell, elevation and approved host before downloading.
        # Computer name is a guard, not proof of physical identity.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        if ([string]::IsNullOrWhiteSpace($ExpectedComputerName) -or
            $ExpectedComputerName -eq 'REPLACE_WITH_APPROVED_WINDOWS_COMPUTER_NAME' -or
            $ExpectedComputerName -ne $env:COMPUTERNAME) {
            throw 'Approve and supply the intended physical computer name.'
        }
        Write-Host 'Target, shell and elevation: PASS'

        # 4. Retrieve exact bytes to a unique temporary path.
        # OutFile avoids text re-encoding; never edit the downloaded executable.
        $ScriptPath = Join-Path $env:TEMP (
            'AWX-001.2-R03-' + [guid]::NewGuid().ToString() + '.ps1'
        )
        Invoke-WebRequest -Uri $Url -OutFile $ScriptPath -UseBasicParsing
        Write-Host "Source commit: $SourceCommit"
        Write-Host "Source path: $RelativePath"
        Write-Host "Downloaded path: $ScriptPath"

        # 5. Verify downloaded bytes against the published digest.
        # A mismatch blocks execution; never replace the expected hash with actual.
        $actual = (Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash
        Write-Host "Executable SHA256: $actual"
        if ($actual -ne $ExpectedSHA256) { throw 'Executable checksum mismatch.' }
        Write-Host 'Executable integrity: PASS'

        # 6. Parse the file without executing it. Syntax PASS is not runtime PASS.
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile(
            $ScriptPath, [ref]$tokens, [ref]$errors
        )
        if (@($errors).Count -gt 0) {
            $errors | Out-Host
            throw 'PowerShell syntax validation failed.'
        }
        Write-Host 'PowerShell syntax: PASS'

        # 7. Preparation is the safe default; explicit approval is external.
        Write-Host "Expected NetBIOS name: $ExpectedComputerName"
        Write-Host "Execution approved: $ExecutionApproved"
        if (-not $ExecutionApproved) {
            Write-Host 'Executable execution: NOT PERFORMED'
            $status = 'PREPARATION PASS'
            return
        }

        # 8. Recheck integrity immediately before calling the unchanged file.
        # Do not bypass execution policy or remove security markings automatically.
        if ((Get-FileHash -LiteralPath $ScriptPath -Algorithm SHA256).Hash -ne $ExpectedSHA256) {
            throw 'Pre-execution checksum mismatch.'
        }
        Write-Host 'Pre-execution integrity: PASS'
        & $ScriptPath -ExpectedComputerName $ExpectedComputerName
        # Terminating errors prevent PASS. Review both invocation and child markers.
        $status = 'EXECUTION PASS'
    } finally {
        Write-Host "=== END AWX-001.2.1 R02 | Windows host | $status ==="
    }
}
