@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
call :restore "TianyiAgent-3.2.2-x64.exe" 313d5264a564c17d7178a437dc4dc53ecee364fdcb5cfff3b559ae1a072c16c9 || goto fail
call :restore "ResonanceTerminal-3.1.2-x64.exe" 97d59984db201e3d9b5469bdbca5de2e47043a0cd58a22209c78eedfeefdb6aa || goto fail
echo OK. Both EXEs verified.
popd
pause
exit /b 0

:restore
if exist "%~1" (
  call :verify "%~1" %2
  if errorlevel 1 exit /b 1
  exit /b 0
)
if not exist "parts\%~1.001" exit /b 1
if not exist "parts\%~1.002" exit /b 1
set "tmpfile=%~1.%RANDOM%.tmp"
if exist "%tmpfile%" exit /b 1
copy /b "parts\%~1.001"+"parts\%~1.002" "%tmpfile%" >nul || exit /b 1
call :verify "%tmpfile%" %2 || (
  del "%tmpfile%"
  exit /b 1
)
ren "%tmpfile%" "%~1" || exit /b 1
exit /b 0

:verify
powershell.exe -NoProfile -NonInteractive -Command "if ((Get-FileHash -LiteralPath '%~1' -Algorithm SHA256 -ErrorAction Stop).Hash -ne '%~2') { exit 1 }" 
exit /b %errorlevel%

:fail
echo Restore failed. Check parts and existing EXE hashes. No existing EXE was overwritten.
popd
pause
exit /b 1
