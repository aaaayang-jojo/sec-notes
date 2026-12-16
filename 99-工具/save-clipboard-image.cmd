@echo off
rem Saves the clipboard image into sec-notes\assets,
rem then puts the markdown reference on the clipboard.
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0save-clipboard-image.ps1"
if errorlevel 1 pause
