cd\
del \logging.out
del \loggin.out
del \lastgame.log
del \menu\*.ini
del \menu\crc_code.txt
del \menu\stat.dat

@echo off
rem games daten rÅcksetzen
copy \foto\settings\games.new \foto\settings\games.dbf
echo on

del \foto\hiscore\*.his
del \foto\temp\*.swp

del /s *.buf
del /s stats.dat
del /s *.log