param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('work', 'test')]
    [string]$Profile
)
$ErrorActionPreference = 'Stop'
# Codex starts MCP servers for chats and discovery. Never open Chrome here.
# Launch it explicitly through start-browser.ps1 only for a browser task.
$skillRoot = Split-Path -Parent $PSScriptRoot
$codexRoot = Split-Path -Parent (Split-Path -Parent $skillRoot)
$profiles = Get-Content -LiteralPath (Join-Path $skillRoot 'profiles.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$port = $profiles.$Profile.port
$cli = Join-Path $codexRoot 'tools\browser-mcp\node_modules\@playwright\mcp\cli.js'
$artifacts = Join-Path $codexRoot ('tools\browser-mcp\artifacts\' + $Profile)
& node $cli --cdp-endpoint "http://127.0.0.1:$port" --output-dir $artifacts
exit $LASTEXITCODE
