⚠️ Use at your own risk - review/edit before running, you are responsible for your system.

all config are set one-way, non-reversible by script.


## pstools
### Start Command Prompt - Run as administrator

download
```
curl.exe -O "https://dennyhalim.github.io/cfg/windows/scripts/pstools.ps1"
```

windows registries & policies
```
powershell.exe -ep bypass .\pstools.ps1 set-pol
```

reset windows update, locked to preset version
```
powershell.exe -ep bypass .\pstools.ps1 reset-wup
```

schedule task for windows updater
```
powershell.exe -ep bypass .\pstools.ps1 task-updater
powershell.exe -ep bypass .\pstools.ps1 task-user
```

lockdown chrome
```
powershell.exe -ep bypass .\pstools.ps1 set-chrome
```

disable oem firewall presets
```
powershell.exe -ep bypass .\pstools.ps1 dis-fwpreset
```

disable services for security, privacy and performance
```
powershell.exe -ep bypass .\pstools.ps1 dis-services
```


## old stuffs below.

### windows registries & policies
```
curl.exe -O "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/setupwin11.cmd" 
.\setupwin11.cmd
```

### windows auto updater task scheduler

```
curl.exe -O  "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/userupdatertask.xml"
curl.exe -O  "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/winupdatertask.xml"
schtasks.exe /Create /TN "update-user" /XML ".\userupdatertask.xml" /F
schtasks.exe /Create /TN "update-system" /XML ".\winupdatertask.xml" /F
```

### google chrome lockdown

```
curl.exe -O  "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/chrome-policies.reg"
reg.exe import chrome-policies.reg
```
