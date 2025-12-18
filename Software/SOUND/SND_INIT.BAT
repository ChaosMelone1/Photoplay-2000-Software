@echo off
rem Version 1.01
rem 1.01  22.8.2000 fixed problem on older Motherboards, where ESS1868 was not initialized

cd \sound
checkmb.exe mobo.csv
call checkmb.bat

if "%MB%"=="6WEV" MB6WEV.BAT
if "%MB%"=="5SFV" MB5SFV.BAT
MBOTHER.BAT
