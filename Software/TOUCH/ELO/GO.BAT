@ECHO OFF
C:\TOUCH\ELODEV 2310,4,9600,3 -C1,2,3,4,5,6
C:\TOUCH\ELOCALIB -m3,4,13,12 -s+ -u+ -q
IF ERRORLEVEL 1 GOTO :err2
GOTO :noerr2
:err2
ECHO ELOCALIB aborted. ELODEV NOT calibrated. See troubleshooting appendix.
GOTO :done
:noerr2
ECHO 컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴�
ECHO If you reconfigure your touchscreen hardware, type "SETUP". To install
ECHO additional software, re-run INSTALL from the DOS and Windows Driver Disk.
:done
ERASE GO.BAT > NUL