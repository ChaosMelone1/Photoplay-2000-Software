@echo off
if "%1"=="" goto error

deltree /y %1
md %1
copy ..\%1\*.wad %1\*.*

cd %1
wad exp
cd..

alchemy -p -Xb128 -Yb80 -o %1\*.pcx -f %1\karten.pcx
call makewad

copy fotoplay.wad %1\fotoplay.wad
del fotoplay.wad
del *.pcx
del %1\*.pcx

goto exit

:error 

cls
echo.
echo.
echo geben Sie die sprache an !!! z.B. update GER
echo.
echo.
pause

:exit

