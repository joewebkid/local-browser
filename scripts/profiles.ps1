[CmdletBinding()]
param(
    [Parameter(Position=0,Mandatory)]
    [ValidateSet('add','list','show','set','config','status','register')]
    [string]$Action,
    [Parameter(Position=1)][string]$Id,
    [ValidateLength(1,100)][string]$Label,
    [ValidateSet('headless','visible')][string]$Mode
)
. (Join-Path $PSScriptRoot 'common.ps1')
if ($Action -eq 'list') {
    if (Test-Path -LiteralPath $profiles) {
        Get-ChildItem -LiteralPath $profiles -Directory -Filter 'p-*' | Sort-Object Name |
            ForEach-Object { Read-BrowserProfile $_.Name.Substring(2) } |
            Select-Object Id,Label,Mode,Server
    }
    return
}
$dir = Get-ProfileFolder $Id
$path = Join-Path $dir 'profile.json'
if ($Action -in @('add','set')) {
    if ($Label -match '[\x00-\x1f\x7f]') { throw 'Invalid label.' }
    if ($Action -eq 'add') {
        if (Test-Path -LiteralPath $dir) { throw "Profile '$Id' already exists. Use set to change its label or mode." }
        [void][IO.Directory]::CreateDirectory($profiles)
        foreach ($item in @($store,$profiles)) {
            if ((Get-Item -LiteralPath $item -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Refusing linked profile storage: $item"
            }
        }
        $Label = $Label ? $Label : $Id
        $Mode = $Mode ? $Mode : 'headless'
        $tmp = Join-Path $store ([guid]::NewGuid().ToString())
        foreach ($child in 'chrome','output') { [void][IO.Directory]::CreateDirectory((Join-Path $tmp $child)) }
        $path = Join-Path $tmp 'profile.json'
    } else {
        $old = Read-BrowserProfile $Id
        $Label = $Label ? $Label : $old.Label
        $Mode = $Mode ? $Mode : $old.Mode
    }
    $json = @{id=$Id;label=$Label;mode=$Mode.ToLowerInvariant()} | ConvertTo-Json
    $stage = $path + '.' + [guid]::NewGuid().ToString()
    [IO.File]::WriteAllText($stage,$json)
    [IO.File]::Move($stage,$path,$true)
    if ($Action -eq 'add') { [IO.Directory]::Move($tmp,$dir) }
}
$p = Read-BrowserProfile $Id
switch ($Action) {
    'register' {
        $launcher = Join-Path $PSScriptRoot 'start-mcp.ps1'
        $existing = & codex mcp list --json
        if ($LASTEXITCODE -ne 0 -or !$existing) { throw 'Could not check the Codex MCP server list.' }
        $servers = @($existing | ConvertFrom-Json)
        if ($servers | Where-Object { $_.name -eq $p.Server }) {
            throw "Server '$($p.Server)' is already registered. Inspect its configuration before making changes."
        }
        & codex mcp add $p.Server -- pwsh -NoProfile -File $launcher -Profile $Id
        if ($LASTEXITCODE -ne 0) { throw 'Codex registration failed.' }
    }
    'config' {
        $launcher = Join-Path $PSScriptRoot 'start-mcp.ps1'
        $arguments = @('-NoProfile','-File',$launcher,'-Profile',$Id) | ConvertTo-Json -Compress
        "[mcp_servers.$($p.Server)]"
        'command = "pwsh"'
        "args = $arguments"
    }
    'status' {
        $running = @(Find-ProfileChrome $p.Directory)
        [pscustomobject]@{Id=$Id;ChromeRunning=($running.Count -gt 0);Server=$p.Server;Mode=$p.Mode}
    }
    default { $p }
}
