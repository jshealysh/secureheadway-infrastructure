[CmdletBinding()]
param (
    # No mandatory binding: missing name fails in the body, not a prompt.
    [string]$ComputerName = '',
    # Untyped intentionally: reject non-Boolean input before any execution.
    $ExecutionApproved = $false,
    # Customer-selected event interval; no implicit type conversion.
    $EventLookbackDays = 7,
    [string]$ExecutablePath = ''
)

& {
    # AWX-001.3.3 R07 - Resolve, verify and invoke AWX-001.3.4 R06.
    # Run on the intended physical Windows host in elevated Windows PowerShell 5.1.
    # This invocation reads an authenticated local component.
    $ErrorActionPreference = 'Stop'
    $status = 'FAIL'
    Write-Host '=== BEGIN AWX-001.3.3 R07 | Windows host ==='
    try {
        # 1. Invocation inputs are supplied by the caller; the child may request event-review confirmation.
        # Require a genuine Boolean; strings such as 'false' must not authorize execution.
        if ($ExecutionApproved -isnot [bool]) { throw 'ExecutionApproved must be Boolean.' }

        if ($EventLookbackDays -isnot [int] -or $EventLookbackDays -lt 1 -or $EventLookbackDays -gt 30) {
            throw 'Lookback must be an integer from 1 through 30 days.'
        }
        Write-Host "Event lookback days: $EventLookbackDays"

        # 2. Approved executable identity (immutable SHA-256).
        $ExpectedSHA256 = '1612F8CE38F95A85369A9C159C35542E9B128D975AFDEF83CCF0341E9770B23A'

        # 3. Validate the shell, elevation and local name before invocation.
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

        # 4. The launcher supplies the exact verified sibling file.
        $ScriptPath = Join-Path $PSScriptRoot 'AWX-001.3.4-R06.ps1'
        if ([string]::IsNullOrWhiteSpace($ExecutablePath) -or
            $ExecutablePath -notmatch '^[A-Za-z]:\\' -or
            [IO.Path]::GetFullPath($ExecutablePath) -ne $ScriptPath) {
            throw 'Expected verified local sibling executable path.'
        }
        $cursor = $ScriptPath
        while ($cursor) {
            $item = Get-Item -LiteralPath $cursor -Force -ErrorAction Stop
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Reparse point rejected.' }
            if ($cursor -eq $ScriptPath -and $item.PSIsContainer) { throw 'Executable must be a file.' }
            $parent = [IO.Path]::GetDirectoryName($cursor)
            if (-not $parent -or $parent -eq $cursor) { break }
            $cursor = $parent
        }
        Write-Host "Local executable path: $ScriptPath"

        # 5. Verify local bytes against the published digest.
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
        Write-Host "=== END AWX-001.3.3 R07 | Windows host | $status ==="
    }
}
