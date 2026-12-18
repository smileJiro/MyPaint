@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0devlog-stat.ps1" %*
exit /b %ERRORLEVEL%
