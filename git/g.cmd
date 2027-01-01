@echo off
setlocal
if /I "%~1"=="ai" goto :ai
git %*
exit /b %ERRORLEVEL%
:ai
set "PATH=%USERPROFILE%\.local\bin;%PATH%"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\git_ai_commit.ps1"
exit /b %ERRORLEVEL%
