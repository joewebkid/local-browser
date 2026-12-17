param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('work', 'test', 'both')]
    [string]$Profile,
    [switch]$Visible
)
$ErrorActionPreference = 'Stop'
$skillRoot = Split-Path -Parent $PSScriptRoot
$codexRoot = Split-Path -Parent (Split-Path -Parent $skillRoot)
$profiles = Get-Content -LiteralPath (Join-Path $skillRoot 'profiles.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$chromePath = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$keys = if ($Profile -eq 'both') { @('work', 'test') } else { @($Profile) }

foreach ($key in $keys) {
    $info = $profiles.$key
    $dataDir = Join-Path $codexRoot ('browser-profiles\' + $info.directory)
    $markerPath = Join-Path $dataDir 'codex-profile.json'
    if (-not (Test-Path -LiteralPath $markerPath)) {
        New-Item -ItemType Directory -Path $dataDir -ErrorAction Stop | Out-Null
        @{profile=$key;port=$info.port;profile_directory='Default'} | ConvertTo-Json | Set-Content -LiteralPath $markerPath -Encoding UTF8
    }
    $marker = Get-Content -LiteralPath $markerPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($marker.profile -ne $key -or $marker.port -ne $info.port) {
        throw "Profile '$key' has an unexpected identity or port."
    }
    $endpoint = 'http://127.0.0.1:' + $info.port
    $listener = Get-NetTCPConnection -State Listen -LocalPort $info.port -ErrorAction SilentlyContinue
    if ($listener) {
        $chromeProcess = Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" |
            Where-Object { $_.ProcessId -in $listener.OwningProcess -and $_.CommandLine.Contains($dataDir) }
        if (-not $chromeProcess -or ($listener | Where-Object { $_.LocalAddress -notin @('127.0.0.1', '::1') })) {
            throw "Port $($info.port) is occupied by an unexpected or non-local listener."
        }
        $isHeadless = $chromeProcess.CommandLine -match '--headless'
        if ($isHeadless -eq [bool]$Visible) {
            throw "Profile '$key' is already running in the other display mode. Close only this automation instance before switching modes."
        }
    } else {
        $existingProcess = Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" |
            Where-Object { $_.CommandLine -and $_.CommandLine.Contains($dataDir) -and $_.CommandLine -notmatch '--type=' }
        if ($existingProcess) { throw "Profile '$key' is already open without its expected debugging port. Close that profile window and retry." }
        $chromeArgs = @(
            ('--user-data-dir="' + $dataDir + '"'),
            ('--profile-directory="' + $(if ($marker.profile_directory) { $marker.profile_directory } else { 'Default' }) + '"'),
            ('--remote-debugging-port=' + $info.port),
            '--remote-debugging-address=127.0.0.1',
            '--no-first-run', '--no-default-browser-check', '--disable-sync', '--disable-extensions',
            '--restore-last-session', '--window-size=1440,1000',
            'about:blank'
        )
        if (-not $Visible) { $chromeArgs += '--headless=new' }
        $windowStyle = if ($Visible) { 'Normal' } else { 'Hidden' }
        Start-Process -FilePath $chromePath -ArgumentList $chromeArgs -WindowStyle $windowStyle | Out-Null
    }
    $version = $null
    for ($attempt = 0; $attempt -lt 40; $attempt++) {
        try { $version = Invoke-RestMethod -Uri ($endpoint + '/json/version') -TimeoutSec 1; break }
        catch { Start-Sleep -Milliseconds 250 }
    }
    if (-not $version.webSocketDebuggerUrl) { throw "Chrome '$key' did not expose its local CDP endpoint." }
    [pscustomobject]@{ Profile = $key; Name = $info.name; Endpoint = $endpoint; Headless = (-not $Visible); Ready = $true }
}
