Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (!$IsWindows) { throw 'Local Browser requires Windows and PowerShell 7.' }
$store = Join-Path $env:LOCALAPPDATA 'CodexLocalBrowser'
$profiles = Join-Path $store 'profiles'

function Get-ProfileFolder([string]$Id) {
    if ($Id -cnotmatch '\A[a-z][a-z0-9_-]{0,47}\z') {
        throw 'Use 1-48 lowercase ASCII letters, digits, underscores or hyphens. Start with a letter.'
    }
    Join-Path $profiles "p-$Id"
}

function Read-BrowserProfile([string]$Id) {
    $dir = Get-ProfileFolder $Id
    $path = Join-Path $dir 'profile.json'
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Unknown profile '$Id'. Create it first with profiles.ps1 add $Id."
    }
    foreach ($item in @($store,$profiles,$dir,(Join-Path $dir 'chrome'),(Join-Path $dir 'output'),$path)) {
        if ((Get-Item -LiteralPath $item -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Refusing a linked profile path: $item"
        }
    }
    $entry = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    if ($entry.id -cne $Id -or $entry.mode -cnotin @('headless','visible')) {
        throw "Invalid profile settings for $Id."
    }
    [pscustomobject]@{
        Id = $Id
        Label = $entry.label
        Mode = $entry.mode
        Server = "local_browser_$Id"
        Directory = Join-Path $dir 'chrome'
        Output = Join-Path $dir 'output'
    }
}

function Find-ProfileChrome([string]$Directory) {
    $arg = [regex]::Escape($Directory)
    $pattern = '(?:^|\s)(?:"--user-data-dir=' + $arg + '"|--user-data-dir="' + $arg + '"|--user-data-dir=' + $arg + ')(?=\s|$)'
    Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" |
        Where-Object { $_.CommandLine -match $pattern -and $_.CommandLine -notmatch '\s--type=' }
}
