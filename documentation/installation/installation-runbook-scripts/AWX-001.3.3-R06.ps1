[CmdletBinding()]
param (
    # No mandatory binding: missing name fails in the body, not a prompt.
    [string]$ComputerName = '',
    # Untyped intentionally: reject non-Boolean input before any download.
    $ExecutionApproved = $false,
    # Customer-selected event interval; no implicit type conversion.
    $EventLookbackDays = 7
)

& {
    # AWX-001.3.3 R06 - Retrieve, verify and invoke AWX-001.3.4 R06.
    # Run on the intended physical Windows host in elevated Windows PowerShell 5.1.
    # This invocation is read-only except for a temporary downloaded script file.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.3 R06 | Windows host ==='
    try {
        # 1. Invocation inputs are supplied by the caller; the child may request event-review confirmation.
        # Require a genuine Boolean; strings such as 'false' must not authorize execution.
        if ($ExecutionApproved -isnot [bool]) { throw 'ExecutionApproved must be Boolean.' }

        if ($EventLookbackDays -isnot [int] -or $EventLookbackDays -lt 1 -or $EventLookbackDays -gt 30) {
            throw 'Lookback must be an integer from 1 through 30 days.'
        }
        Write-Host "Event lookback days: $EventLookbackDays"

        # 2. APPROVED SOURCE - do not change these release-specific values.
        # The commit pins the actual executable, not a moving main branch.
        $SourceCommit = 'cd19d9debebd239a93d658ccdc38add9f9cf7c4b'
        $RelativePath = 'documentation/installation/installation-runbook-scripts/AWX-001.3.4-R06.ps1'
        $ExpectedSHA256 = '1612F8CE38F95A85369A9C159C35542E9B128D975AFDEF83CCF0341E9770B23A'
        $Url = "https://raw.githubusercontent.com/jshealysh/secureheadway-infrastructure/$SourceCommit/$RelativePath"

        # 3. Validate the shell, elevation and local name before downloading.
        # Observed name consistency is not independent target proof.
        if ($PSVersionTable.PSEdition -ne 'Desktop' -or
            $PSVersionTable.PSVersion -lt [version]'5.1') {
            throw 'Use Windows PowerShell 5.1.'
        }
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($identity)
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Elevated PowerShell required.'
        }
        if ([string]::IsNullOrWhiteSpace($ComputerName) -or
            $ComputerName -ne $env:COMPUTERNAME) {
            throw 'Missing or inconsistent observed local computer name.'
        }
        Write-Host 'Target, shell and elevation: PASS'

        # 4. Retrieve exact bytes to a unique temporary path.
        # OutFile avoids text re-encoding; never edit the downloaded executable.
        $ScriptPath = Join-Path $env:TEMP (
            'AWX-001.3.4-R06-' + [guid]::NewGuid().ToString() + '.ps1'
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
        Write-Host "Observed NetBIOS name: $ComputerName"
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
        & $ScriptPath -ComputerName $ComputerName -EventLookbackDays $EventLookbackDays
        # Terminating errors prevent PASS. Review both invocation and child markers.
        $status = 'EXECUTION PASS'
    } finally {
        Write-Host "=== END AWX-001.3.3 R06 | Windows host | $status ==="
    }
}
