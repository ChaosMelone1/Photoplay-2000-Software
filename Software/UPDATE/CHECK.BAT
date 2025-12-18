@echo off
rem
rem   Check for Updates on drives A,D,E,R
rem
rem                                                last modified 27.12.97
rem
cd\update
checkupd a:\pp2000.bat
if errorlevel 1 call doupdate a:
checkupd d:\pp2000.bat
if errorlevel 1 call doupdate d:
checkupd e:\pp2000.bat
if errorlevel 1 call doupdate e:
checkupd r:\pp2000.bat
if errorlevel 1 call doupdate r:
