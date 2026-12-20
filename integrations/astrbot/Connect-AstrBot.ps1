# Connect a NeroNet installation to AstrBot (aiocqhttp, reverse WebSocket) in one step.
#   Same machine:   .\Connect-AstrBot.ps1 -AstrBotData <AstrBot\data>
#   Remote/Docker:  .\Connect-AstrBot.ps1 -Url ws://<AstrBot host>:6199/ws -ShowToken
# Without -Url the saved address is kept (first run: ws://127.0.0.1:6199/ws).
# -NodePath and -HomeDirectory default to the NeroNet folder's node.exe (else Node on PATH) and the data folder start uses.
# Add -Check to see what would change without writing. Restart NeroNet afterwards
# (and AstrBot when its configuration was changed). See README.md in this directory.
param(
 [string]$HomeDirectory,
 [string]$NodePath,
 [string]$AstrBotData,
 [string]$Url,
 [string]$Token,
 [string]$Uin,
 [switch]$Check,
 [switch]$ShowToken
)
$ErrorActionPreference='Stop'
# Without the \ (or a stray quote) at the end: Windows PowerShell passes "C:\a b\" on as C:\a b" and what follows it.
function Get-FolderPath([string]$Path){$p=$Path.Trim().TrimEnd('"','\');if($p -match '^[A-Za-z]:$'){$p+'\'}else{$p}}
# Double-clicked (connect-astrbot.bat) without parameters: ask for the AstrBot folder.
if($env:NERONET_LAUNCHER -eq '1' -and $PSBoundParameters.Count -eq 0){
 $AstrBotData=(Read-Host 'AstrBot 的 data 文件夹（AstrBot 在这台电脑上时填写；在 Docker 或其他电脑上时直接回车，只配置 NeroNet 一侧）').Trim().Trim('"')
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
$arguments=@((Join-Path $PSScriptRoot 'connect-astrbot.mjs'),'--home',(Get-FolderPath $HomeDirectory))
if($Url){$arguments+=@('--url',$Url)}
if($AstrBotData){$arguments+=@('--astrbot-data',(Get-FolderPath $AstrBotData))}
if($Token){$arguments+=@('--token',$Token)}
if($Uin){$arguments+=@('--uin',$Uin)}
if($Check){$arguments+='--check'}
if($ShowToken){$arguments+='--show-token'}
# The tool words its hints for this script: -ShowToken here, --show-token when it is run with node.
$env:NERONET_TOOL_ENTRY='powershell'
& $NodePath @arguments
if($LASTEXITCODE){throw '配置没有完成（原因见上面一行）。没有启动或重启任何程序'}
