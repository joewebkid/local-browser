# Run with pwsh. This smoke test uses a new directory and never starts Chrome.
$ErrorActionPreference = 'Stop'
$original = $env:LOCALAPPDATA
$root = Join-Path ([IO.Path]::GetTempPath()) ('browser-test-' + [guid]::NewGuid())
$manager = Join-Path $PSScriptRoot 'profiles.ps1'
try {
    $env:LOCALAPPDATA = $root
    $items = @(foreach ($id in 'studio','qa-2','demo','team_4','other') { & $manager add $id })
    if (($items.Directory | Sort-Object -Unique).Count -ne 5) { throw 'Shared browser data' }
    if (($items.Output | Sort-Object -Unique).Count -ne 5) { throw 'Shared outputs' }
    if (@(& $manager list).Count -ne 5) { throw 'List mismatch' }
    $updated = & $manager set qa-2 -Mode visible -Label 'Локальный тест'
    if ($updated.Mode -ne 'visible' -or $updated.Directory -ne $items[1].Directory) { throw 'Settings mismatch' }
    if ((& $manager show studio).Mode -ne 'headless') { throw 'Settings leaked' }
    foreach ($case in @(@('add','studio'),@('show','missing'),@('add','../bad'),@('add','Bad'),@('add','a b'))) {
        $blocked = $false
        try { & $manager @case | Out-Null } catch { $blocked = $true }
        if (!$blocked) { throw "Accepted invalid operation: $case" }
    }
    $config = & $manager config team_4
    if ($config[0] -ne '[mcp_servers.local_browser_team_4]') { throw 'Wrong server' }
    'Profile tests passed.'
} finally {
    $env:LOCALAPPDATA = $original
    if (Test-Path -LiteralPath $root) {
        $resolved = (Resolve-Path -LiteralPath $root).Path
        if ($resolved -eq $root -and (Split-Path $resolved -Leaf) -match '^browser-test-[0-9a-f-]{36}$') {
            Remove-Item -LiteralPath $resolved -Recurse -Force
        }
    }
}
