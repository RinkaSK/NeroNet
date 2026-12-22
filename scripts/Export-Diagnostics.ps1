# Write a diagnostic package (zip) beside start.bat for an issue report. diagnostics.bat runs this
# script. Nothing is sent anywhere; secrets and message texts are left out, numbers are masked.
param([string]$HomeDirectory,[string]$NodePath)
$ErrorActionPreference='Stop'
$main={
 $root=Split-Path -Parent $PSScriptRoot
 . (Join-Path $PSScriptRoot 'Resolve-NeroNetNode.ps1')
 . (Join-Path $PSScriptRoot 'Get-FolderPath.ps1')
 $NodePath=Resolve-NeroNetNode $root $NodePath
 $arguments=@((Join-Path $root 'app\index.mjs'),'diagnostics','--out',$root,'--show','yes')
 # Without -HomeDirectory the command uses the data folder start uses (<package>\data or %LOCALAPPDATA%\NeroNet).
 if($HomeDirectory){$arguments+=@('--home',[IO.Path]::GetFullPath((Get-FolderPath $HomeDirectory)))}
 # Node writes the result to the console itself (Chinese text and paths stay readable).
 & $NodePath @arguments
 if($LASTEXITCODE){throw '生成诊断包失败'}
}
if($env:NERONET_LAUNCHER -eq '1'){
 . (Join-Path $PSScriptRoot 'Write-LauncherFailure.ps1')
 try{& $main}catch{Write-LauncherFailure $_ '导出诊断包';exit 1}
}else{& $main}
