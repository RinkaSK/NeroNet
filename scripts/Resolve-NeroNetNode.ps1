# The Node.js the launchers use: -NodePath, else node.exe in the NeroNet folder, else node.exe on PATH.
function Resolve-NeroNetNode {
 param([string]$Root,[string]$NodePath)
 if(!$NodePath){$local=Join-Path $Root 'node.exe';$NodePath=if(Test-Path -LiteralPath $local -PathType Leaf){$local}else{'node.exe'}}
 $command=Get-Command $NodePath -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
 if(!$command){throw '找不到 Node.js。请安装 Node.js 24（x64），或把 node.exe 放进 NeroNet 文件夹，或用 -NodePath 指定它的位置'}
 $command.Path
}
