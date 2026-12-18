param([Parameter(Mandatory)][string]$Profile)
. (Join-Path $PSScriptRoot 'common.ps1')
$p = Read-BrowserProfile $Profile
# Only MCP protocol messages may go to stdout. Chrome starts on first browser use.
$node = (Get-Command node.exe -CommandType Application | Select-Object -First 1).Source
$npm = Join-Path (Split-Path $node) 'node_modules\npm\bin\npx-cli.js'
if (!(Test-Path -LiteralPath $npm)) { throw 'Use a Node.js installation with bundled npm and npx.' }
$flags = @('--browser','chrome','--user-data-dir',$p.Directory,'--output-dir',$p.Output)
if ($p.Mode -eq 'headless') { $flags += '--headless' }
Push-Location -LiteralPath $store
try {
    & $node $npm --yes '@playwright/mcp@0.0.88' @flags
    $result = $LASTEXITCODE
} finally { Pop-Location }
exit $result
