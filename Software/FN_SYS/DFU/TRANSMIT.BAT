@echo off

rem -----------------------------------------------------------

SET MODRES=
\FN_SYS\FN_SYS /setting=MODRES;MODEM ERROR

\FN_SYS\FN_SYS /datatrans_start

\FN_SYS\FN_SYS /export
if ERRORLEVEL 1 goto FEHLER

rem -----------------------------------------------------------

del \fn_sys\dfu\trans\trans.dat

IF NOT EXIST \fn_sys\dfu\trans\trans.bat GOTO NO_TRANS

call \fn_sys\dfu\trans\trans.bat
cd \fn_sys\dfu

:NO_TRANS

rem -----------------------------------------------------------

LSL
PPP
IPSTUB

rem -----------------------------------------------------------

PPPMENU /CONNECT
if ERRORLEVEL 200 goto FEHLER

PPPSTATE WAIT=30 LCP
if ERRORLEVEL 1 goto FEHLER

PPPSTATE WAIT=30 IP
if ERRORLEVEL 1 goto FEHLER

PPPWAT

CLIENT
if ERRORLEVEL 1 goto FEHLER

rem -----------------------------------------------------------

CALL MODRES.BAT
DEL MODRES.BAT
\FN_SYS\FN_SYS /setting=MODRES;%MODRES%
SET MODRES=

\FN_SYS\FN_SYS /datatrans_success

IPSTUB U
PPP U
LSL U

GOTO ENDE

rem -----------------------------------------------------------

:FEHLER

CALL MODRES.BAT
DEL MODRES.BAT
\FN_SYS\FN_SYS /setting=MODRES;%MODRES%
SET MODRES=

\FN_SYS\FN_SYS /datatrans_error

IPSTUB U
PPP U
LSL U

:ENDE

rem ------------- execute updates -------------------

call \fn_sys\update\execute\update.bat

rem ------------ execute newspages ------------------

cd \fn_news\newspage
newspage.exe
del newspage.exe
cd \fn_sys\dfu

