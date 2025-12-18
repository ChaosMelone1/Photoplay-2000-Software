@ECHO OFF
PATH \PTSDOS

call \update\check.bat

call \touch\tch_init.bat
call \sound\snd_init.bat
rem **** MT-Util. Use only on advice from funworld
rem \touch\mt\mtutil.exe /COM=3E8,3 /EARTHFIX

rem ******************************************************************
rem Start the Photo Play 2000
rem ******************************************************************

:restart

cd\menu
main.com

rem ------------------------------------------------------------------
if errorlevel 100 goto transmit

if errorlevel 42 goto 25p42
if errorlevel 40 goto 25p40
if errorlevel 34 goto 25p34
if errorlevel 33 goto 25p33

goto exit

rem ******************************************************************
rem 25 points calibration     
rem ******************************************************************

:25p42
cd \touch\mt
monitor /c3 /i12 /25
del \menu\touch.ini
goto restart

:25p40
cd \touch\mt
monitor /c3 /i10 /25
del \menu\touch.ini
goto restart

:25p34
cd \touch\mt
monitor /c3 /i4 /25
del \menu\touch.ini
goto restart

:25p33
cd \touch\mt
monitor /c3 /i3 /25
del \menu\touch.ini
goto restart

rem ******************************************************************
rem funnet datatransmission
rem ******************************************************************

:transmit
cd \fn_sys\dfu
call transmit.bat
\fn_sys\dfu\lsl u
goto restart

:exit
