@echo off
rem dennyhalim.github.io
rem pushd "%~dp0"
reagentc.exe /enable || goto :noadmin
rem if %errorlevel% neq 0 goto :noadmin

goto :%1
echo salah
goto :eof
exit

:noadmin
echo noadmin
goto :eof

:set-time
w32tm.exe /config /update /manualpeerlist:"time.nist.gov id.pool.ntp.org" /syncfromflags:all
sc.exe triggerinfo w32time start/networkon stop/networkoff
sc.exe stop w32time
sc.exe start w32time
w32tm.exe /resync /rediscover /nowait
w32tm.exe /query /status
goto :eof

:set-samba
rem matikan servis
reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer" /f /v Start /t REG_DWORD /d 4
rem http://aka.ms/StopUsingSMB1
rem matikan samba1
reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" /f /v SMB1 /t REG_DWORD /d 0 
rem audit samba1
reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" /f /v AuditSmb1Access /t REG_DWORD /d 1
rem firewall block
netsh advfirewall firewall add rule name="block-netbios-udp" protocol=udp dir=in action=block localport=135-139
netsh advfirewall firewall add rule name="block-netbios-tcp" protocol=tcp dir=in action=block localport=135-139
netsh advfirewall firewall add rule name="block-samba" protocol=tcp dir=in action=block localport=445
goto :eof

:rm-cache
cd "%localappdata%\Mozilla\Firefox\Profiles\*.default" && rd cache2 /s /q
cd "%localappdata%\Google\Chrome\User Data\Default\" && rd cache /s /q
cd "%localappdata%\Microsoft\Windows" && rd "Temporary Internet Files" /s /q
rem cd "%temp%" && rd . /s /q
goto :eof

:set-uvnc
UltraVNC_1_2_23_X64_Setup.exe" /SILENT /NORESTART
##"%ProgramFiles%\uvnc bvba\UltraVNC\setpasswd.exe" MakeSureYourVncPasswordIsVerySecure
"%ProgramFiles%\uvnc bvba\UltraVNC\winvnc.exe" -install
goto :eof

:reset-gpo
rem dennyhalim.com #fixing gpoupdate fail
cd "%ALLUSERSPROFILE%\Microsoft\Group Policy" && rd History.old /s /q
attrib -r -h -s History
move /y History History.old
REG DELETE "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies.old" /f
REG DELETE "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies.old" /f
REG DELETE "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\History.old" /f
REG DELETE "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\History.old" /f
REG copy "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies" "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies.old" /s /f
REG copy "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies" "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies.old" /s /f
REG copy "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\History" "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\History.old" /s /f
REG copy "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\History" "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\History.old" /s /f
REG DELETE "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies" /f
REG DELETE "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies" /f
REG DELETE "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\History" /f
REG DELETE "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Group Policy\History" /f
DEL /F /Q C:\WINDOWS\security\Database\secedit.sdb.old
move /y %windir%\security\Database\secedit.sdb %windir%\security\Database\secedit.sdb.old
Klist purge
pause 'please restart computer'
rem gpupdate /force
goto :eof
