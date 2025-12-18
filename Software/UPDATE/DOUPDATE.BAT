@echo off
rem
rem %1 ... drive containing update
rem 
mode co80
%1
cd\
call pp2000.bat
c:
cd\update
