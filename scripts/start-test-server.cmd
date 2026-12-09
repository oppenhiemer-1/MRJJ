@echo off
rem Double-click to run the MRJ test server and its public tunnel (see start-test-server.ps1).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-test-server.ps1"
pause
