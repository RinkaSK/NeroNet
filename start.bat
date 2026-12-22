@echo off
rem Start NeroNet: app\index.mjs start with the Node.js in this folder, or the one on PATH.
rem Options as before, e.g. -BotPid 1234 (see docs\DEPLOY.md).
setlocal
if not exist "%~dp0scripts\find-node.cmd" goto incomplete
rem Through a variable: call expands its line once more, which a folder name with a percent sign or
rem a caret does not survive.
set "NERONET_FIND_NODE=%~dp0scripts\find-node.cmd"
call "%%NERONET_FIND_NODE%%"
if errorlevel 1 (
  echo.
  pause
  exit /b 1
)
"%NERONET_NODE%" "%~dp0app\index.mjs" start %*
set "NERONET_EXIT=%ERRORLEVEL%"
echo.
pause
exit /b %NERONET_EXIT%
rem At the end and on one line: cmd reads a batch file line by line with the code page of the moment, so
rem Chinese text is read right only after chcp, and the line after a Chinese one may start in the wrong place.
:incomplete
"%SystemRoot%\System32\chcp.com" 65001 >nul
echo 这个文件夹里没有完整的 NeroNet 文件。请先把压缩包完整解压到一个文件夹，再运行解压出来的 start.bat。& pause& exit /b 1
