@echo off
rem Connect NeroNet to an adapted qq-bridge. Double-click to be asked for the folders; parameters as in README.md also work.
setlocal
if not exist "%~dp0Connect-QQBridge.ps1" goto incomplete
set "NERONET_LAUNCHER=1"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Connect-QQBridge.ps1" %*
set "NERONET_EXIT=%ERRORLEVEL%"
echo.
pause
exit /b %NERONET_EXIT%
rem At the end and on one line: cmd reads a batch file line by line with the code page of the moment, so
rem Chinese text is read right only after chcp, and the line after a Chinese one may start in the wrong place.
:incomplete
"%SystemRoot%\System32\chcp.com" 65001 >nul
echo 这个文件夹里没有完整的 NeroNet 文件。请先把压缩包完整解压到一个文件夹，再运行解压出来的 integrations\qq-bridge\connect-qqbridge.bat。& pause& exit /b 1
