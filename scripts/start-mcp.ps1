param([Parameter(Mandatory)][string]$Profile)
. (Join-Path $PSScriptRoot 'common.ps1')
$p = Read-BrowserProfile $Profile
# Only MCP protocol messages may go to stdout. Chrome starts on first browser use.
$npx = (Get-Command npx.cmd, npx.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1)
if (!$npx) { throw 'Install Node.js 20+ with npm. Make npx.cmd or npx.exe available on PATH.' }
$flags = @('--browser','chrome','--user-data-dir',$p.Directory,'--output-dir',$p.Output)
if ($p.Mode -eq 'headless') { $flags += '--headless' }
Push-Location -LiteralPath $store
try {
    & $npx.Source --yes '@playwright/mcp@0.0.88' @flags
    $result = $LASTEXITCODE
} finally { Pop-Location }
exit $result
