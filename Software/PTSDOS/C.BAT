ptsctl b+
if exist a:\config.pts goto DANGER
if exist a:\autopts.bat goto DANGER

xcopy /s a:\*.* c:\
ptsctl b-

goto exit
:danger
@echo off
cls
echo.
echo.
echo   !! DANGER !! Update Disk seems to be no PP-Update
echo.
goto exit



:exit
