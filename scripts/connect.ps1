#Requires -Version 7.0
param([Parameter(Mandatory)][string]$Id,[switch]$Register,[switch]$Login)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
$manager=Join-Path $PSScriptRoot 'profiles.ps1'
$launcher=Join-Path $PSScriptRoot 'start-mcp.ps1'
$dir=Get-ProfileFolder $Id
foreach($cmd in 'node.exe','pwsh.exe'){
    $null=Get-Command $cmd -CommandType Application -ErrorAction Stop
}
if([int](& node.exe -p 'process.versions.node.split(".")[0]') -lt 20){ throw 'Node.js 20+ required.' }
if(!(Get-Command npx.cmd,npx.exe -ErrorAction SilentlyContinue)){throw 'npx missing'}
if(!(Test-Path -LiteralPath $dir)){ & $manager add $Id | Out-Null }
$p=Read-BrowserProfile $Id
if($Register){
    $list=& codex mcp list --json
    if($LASTEXITCODE -ne 0){throw 'Cannot check Codex configuration.'}
    $item=$list | ConvertFrom-Json | Where-Object name -eq $p.Server
    if(!$item){ & $manager register $Id }
    elseif(!$item.enabled -or $item.transport.command -ne 'pwsh' -or
      ($item.transport.args -join '|') -cne (@('-NoProfile','-File',$launcher,'-Profile',$Id) -join '|')){
        throw 'Existing server configuration differs. No changes made to it.'
    }else{"Already registered: $($p.Server)"}
}else{ & $manager config $Id }
if($Login){ & (Join-Path $PSScriptRoot 'start-browser.ps1') -Profile $Id -Visible }
"Restart Codex after registration. Server: $($p.Server)"
