@ECHO off
SET DIRECTORY=%~dp0
SET ROBOCOPY=%DIRECTORY%DiffBackup.ps1
SET EMAILMONITOR=%DIRECTORY%Email.ps1

START PowerShell.exe -NoProfile -ExecutionPolicy Bypass -File "%ROBOCOPY%"
timeout /t 5 /nobreak >nul
START PowerShell.exe -NoProfile -ExecutionPolicy Bypass -File "%EMAILMONITOR%"