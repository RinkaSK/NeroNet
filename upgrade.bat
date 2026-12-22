@echo off
rem Upgrade this NeroNet folder in place: drop the new package (zip) on this file, or run
rem upgrade.bat <package>. The data folder is kept (app\index.mjs upgrade, see docs\DEPLOY.md).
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
rem The node.exe of this folder is replaced too, and Windows refuses to replace a program file that
rem is running: a copy in this user's own folder (LOCALAPPDATA; other accounts cannot replace it there)
rem runs the upgrade and is removed afterwards. A Node.js from PATH is not part of the package and runs
rem as it is.
set "NERONET_UPGRADE_NODE=%NERONET_NODE%"
set "NERONET_UPGRADE_APP=%~dp0app\index.mjs"
if not exist "%~dp0node.exe" goto run
if not defined LOCALAPPDATA goto run
if not exist "%LOCALAPPDATA%\NeroNet" mkdir "%LOCALAPPDATA%\NeroNet"
rem Copies an earlier upgrade could not remove (still running then) go first.
del /q "%LOCALAPPDATA%\NeroNet\upgrade-node-*.exe" 2>nul
set "NERONET_UPGRADE_COPY=%LOCALAPPDATA%\NeroNet\upgrade-node-%RANDOM%%RANDOM%.exe"
copy /y "%NERONET_NODE%" "%NERONET_UPGRADE_COPY%" >nul && set "NERONET_UPGRADE_NODE=%NERONET_UPGRADE_COPY%"
:run
set "NERONET_SELF=%~f0"
setlocal EnableDelayedExpansion
rem Explorer starts a dropped file as cmd /c ""<this file>" <path>" and quotes the path only when it has
rem spaces: an & or ^ in it would split or change the arguments, and cmd would then run the rest of its line.
rem The arguments are then cut from that command line with delayed expansion, so that nothing in it runs, and
rem the script ends with exit (not exit /b), so that cmd does not go on with the rest of the line.
set "NERONET_LINE=!CMDCMDLINE!"
set "NERONET_QUOTES=!NERONET_LINE:*""=!"
set "NERONET_REST=!NERONET_LINE:*%~nx0" =!"
set "NERONET_DROPPED="
if "!NERONET_QUOTES!"=="!NERONET_LINE!" goto console
if "!NERONET_REST!"=="!NERONET_LINE!" goto console
rem ...and only when the first command of that line is this very file: a script of another name that
rem ends in upgrade.bat and calls this one is not a drop. The first characters of the line after ""
rem are compared with this file's full path (its length counted first).
set "NERONET_S=#!NERONET_SELF!"
set "NERONET_LEN=0"
for %%P in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!NERONET_S:~%%P,1!"=="" set /a "NERONET_LEN+=%%P" & set "NERONET_S=!NERONET_S:~%%P!"
set "NERONET_HEAD=!NERONET_QUOTES:~0,%NERONET_LEN%!"
if /i not "!NERONET_HEAD!"=="!NERONET_SELF!" goto console
set "NERONET_DROPPED=1"
set "NERONET_UPGRADE_ARGS=!NERONET_REST:~0,-1!"
goto upgrade
:console
rem Typed in a console or run by a script: that cmd split the line already, the arguments are safe.
endlocal
set NERONET_UPGRADE_ARGS=%*
setlocal EnableDelayedExpansion
:upgrade
rem The upgrade replaces this file while it runs: everything from here on is one block, read before the
rem upgrade starts (cmd reads a batch file again by position after each command). The values are read
rem with delayed expansion after the block was parsed, so that a path with ) or & in it cannot break it.
(
  "!NERONET_UPGRADE_NODE!" "!NERONET_UPGRADE_APP!" upgrade !NERONET_UPGRADE_ARGS!
  set "NERONET_EXIT=!ERRORLEVEL!"
  if not "!NERONET_UPGRADE_NODE!"=="!NERONET_NODE!" del /q "!NERONET_UPGRADE_NODE!" 2>nul
  echo.
  pause
  if defined NERONET_DROPPED exit !NERONET_EXIT!
  exit /b !NERONET_EXIT!
)
rem At the end and on one line: cmd reads a batch file line by line with the code page of the moment, so
rem Chinese text is read right only after chcp, and the line after a Chinese one may start in the wrong place.
:incomplete
"%SystemRoot%\System32\chcp.com" 65001 >nul
echo 这个文件夹里没有完整的 NeroNet 文件。请先把压缩包完整解压到一个文件夹，再运行解压出来的 upgrade.bat。& pause& exit /b 1
