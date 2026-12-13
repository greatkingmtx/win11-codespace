@echo off
REM Runs inside the Windows guest after install (dockur mounts this dir as C:\OEM).
REM Enables Remote Desktop and opens the firewall so RDP from Tailscale works.

reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f
netsh advfirewall firewall set rule group="@FirewallAPI.dll,-28752" new enable=Yes
netsh advfirewall firewall set rule group="remote desktop" new enable=Yes
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v UserAuthentication /t REG_DWORD /d 0 /f

echo RDP enabled > C:\OEM\rdp-enabled.txt
