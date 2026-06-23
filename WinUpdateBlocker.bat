@echo off
set log=C:\Win10UpdatesPausedOptimization\UpdateBlocker.log

:loop
echo [%date% %time%] --- Script Cycle Start --- >> %log%

echo [%date% %time%] Stopping wuauserv >> %log%
sc stop wuauserv >> %log% 2>&1
sc config wuauserv start= disabled >> %log% 2>&1
sc failure wuauserv actions= none reset= 0 >> %log% 2>&1

echo [%date% %time%] Stopping WaaSMedicSvc >> %log%
sc stop WaaSMedicSvc >> %log% 2>&1
REG add "HKLM\SYSTEM\CurrentControlSet\Services\WaaSMedicSvc" /v Start /t REG_DWORD /d 4 /f >> %log% 2>&1

echo [%date% %time%] Stopping UsoSvc >> %log%
sc stop UsoSvc >> %log% 2>&1
sc config UsoSvc start= disabled >> %log% 2>&1
sc failure UsoSvc actions= none reset= 0 >> %log% 2>&1

echo [%date% %time%] --- Script Cycle End --- >> %log%

timeout /t 60 >nul
goto loop
