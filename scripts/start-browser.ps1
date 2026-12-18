param([Parameter(Mandatory)][string]$Profile,[switch]$Visible)
. (Join-Path $PSScriptRoot 'common.ps1')
$p = Read-BrowserProfile $Profile
if (!$Visible) { throw 'Use the MCP server for automated browsing. Add -Visible only for an interactive manual session.' }
if (Find-ProfileChrome $p.Directory) { throw "Profile '$Profile' is already open. Close only its browser before switching." }
$chrome = @($env:ProgramFiles,${env:ProgramFiles(x86)},$env:LOCALAPPDATA) |
    Where-Object { $_ } | ForEach-Object { Join-Path $_ 'Google\Chrome\Application\chrome.exe' } |
    Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
if (!$chrome) { throw 'Google Chrome was not found in the standard Windows locations.' }
$flags = @(('--user-data-dir="' + $p.Directory + '"'),'--no-first-run','--no-default-browser-check','--disable-sync','--disable-extensions','about:blank')
Start-Process -FilePath $chrome -ArgumentList $flags -WindowStyle Normal
"Manual browser for '$Profile' opened. Close this profile window before using MCP."
