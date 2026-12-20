# Connect a NeroNet installation to an adapted qq-bridge (OneBot v11 forward WebSocket + HTTP) in one step.
#   .\Connect-QQBridge.ps1 -BridgeDirectory <qq-bridge> -Check
#   .\Connect-QQBridge.ps1 -BridgeDirectory <qq-bridge>
# -NodePath and -HomeDirectory default to the NeroNet folder's node.exe (else Node on PATH) and the data folder start uses.
# The qq-bridge directory must first be adapted with
#   node adapter\apply-adapter.mjs <qq-bridge>
# Nothing is started or restarted; restart NeroNet and qq-bridge afterwards. See README.md in this directory.
param(
 [string]$HomeDirectory,
 [string]$BridgeDirectory,
 [string]$NodePath,
 [string]$Uin,
 [switch]$Check,
 [switch]$ShowToken
)
$ErrorActionPreference='Stop'
# Without the \ (or a stray quote) at the end: Windows PowerShell passes "C:\a b\" on as C:\a b" and what follows it.
function Get-FolderPath([string]$Path){$p=$Path.Trim().TrimEnd('"','\');if($p -match '^[A-Za-z]:$'){$p+'\'}else{$p}}
# Double-clicked (connect-qqbridge.bat) without parameters: ask for the qq-bridge folder.
if(!$BridgeDirectory){
 if($env:NERONET_LAUNCHER -ne '1'){throw '请用 -BridgeDirectory 指定 qq-bridge 文件夹'}
 $BridgeDirectory=(Read-Host 'qq-bridge 文件夹（已按 README 完成适配）').Trim().Trim('"')
 if(!$BridgeDirectory){throw '没有填写 qq-bridge 文件夹，没有做任何修改'}
}
$package=Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
# Defaults for a NeroNet folder used as it is: its own node.exe (else Node on PATH) and its data folder.
if(!$NodePath){$local=Join-Path $package 'node.exe';$NodePath=if(Test-Path -LiteralPath $local -PathType Leaf){$local}else{'node.exe'}}
$command=Get-Command $NodePath -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if(!$command){throw '找不到 Node.js。请使用带 Node 的 NeroNet 下载包，或安装 Node.js 24，或用 -NodePath 指定 node.exe'}
$NodePath=$command.Source
# Without -HomeDirectory: the data folder start uses (app data-folder: <package>\data or %LOCALAPPDATA%\NeroNet).
if(!$HomeDirectory){$HomeDirectory=(& $NodePath (Join-Path $package 'app\index.mjs') data-folder | Select-Object -Last 1)}
if(!(Test-Path -LiteralPath (Join-Path $HomeDirectory 'config'))){throw ('没有找到 NeroNet 的数据目录：'+$HomeDirectory+'。请先用 start.bat 启动一次 NeroNet，或用 -HomeDirectory 指定数据目录')}
$arguments=@((Join-Path $PSScriptRoot 'connect-qqbridge.mjs'),'--home',(Get-FolderPath $HomeDirectory),'--bridge',(Get-FolderPath $BridgeDirectory))
if($Uin){$arguments+=@('--uin',$Uin)}
if($Check){$arguments+='--check'}
if($ShowToken){$arguments+='--show-token'}
# The tool words its hints for this script: -ShowToken here, --show-token when it is run with node.
$env:NERONET_TOOL_ENTRY='powershell'
& $NodePath @arguments
if($LASTEXITCODE){throw '配置没有完成（原因见上面一行）。没有启动或重启任何程序'}
