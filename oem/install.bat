@echo off
REM OEM setup: runs inside the Windows guest at the end of the automatic install.
REM - Enables RDP and opens the firewall
REM - Installs RustDesk silently with a permanent password
REM - Disables sleep so the VM stays reachable

reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v UserAuthentication /t REG_DWORD /d 0 /f
netsh advfirewall firewall set rule group="@FirewallAPI.dll,-28752" new enable=Yes
netsh advfirewall firewall add rule name="RDP-TCP-3389" dir=in action=allow protocol=tcp localport=3389 enable=yes

REM No sleep while "plugged in" (the VM is always plugged in)
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
powercfg /change monitor-timeout-ac 0
powercfg /hibernate off

REM RustDesk silent install: --silent-install is the documented flag.
set "RD=%~dp0rustdesk.exe"
if not exist "%RD%" curl -fsSL "https://github.com/rustdesk/rustdesk/releases/download/1.5.5/rustdesk-1.5.5-x86_64.exe" -o "%RD%"
if exist "%RD%" (
  "%RD%" --silent-install
  timeout /t 40 /nobreak
  REM Permanent password so the phone can connect without a one-time code
  if exist "C:\Program Files\RustDesk\rustdesk.exe" (
    for /f "usebackq delims=" %%p in ("%~dp0rustdesk-password.txt") do set "RDPW=%%p"
    if defined RDPW "C:\Program Files\RustDesk\rustdesk.exe" --password "%RDPW%"
  )
)

echo Setup complete > C:\OEM\setup-complete.txt
