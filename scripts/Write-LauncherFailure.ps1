# start.bat and stop.bat show a failure with this: what failed and where, and the same facts in
# data\launcher-failure.log beside the package, so that a screenshot or that file locates it.
function Write-LauncherFailure {
 param([System.Management.Automation.ErrorRecord]$Record,[string]$Action)
 $info=$Record.InvocationInfo
 $where=if($info -and $info.ScriptName){(Split-Path -Leaf $info.ScriptName)+' 第 '+$info.ScriptLineNumber+' 行'}else{'未知'}
 Write-Host ''
 Write-Host ($Action+'失败：'+$Record.Exception.Message) -ForegroundColor Red
 Write-Host ('出错位置：'+$where)
 $statement=if($info -and $info.Line){$info.Line.Trim()}else{''}
 $lines=@(('utc: '+[DateTime]::UtcNow.ToString('o')),('action: '+$Action),('message: '+$Record.Exception.Message),('location: '+$where),
  ('statement: '+$statement),('exception: '+$Record.Exception.GetType().FullName),('windows: '+[Environment]::OSVersion.Version),
  ('powershell: '+$PSVersionTable.PSVersion))
 try{
  $dir=Join-Path (Split-Path -Parent $PSScriptRoot) 'data'
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $file=Join-Path $dir 'launcher-failure.log'
  [IO.File]::AppendAllText($file,(($lines -join "`r`n")+"`r`n`r`n"),(New-Object Text.UTF8Encoding $false))
  Write-Host ('详细记录：'+$file)
 }catch{}
}
