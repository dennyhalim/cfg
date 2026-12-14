#dennyhalim.github.io
#corporate internal use only
#Use at your own risk - review before running, you are responsible for your system.
param(
    [string]$Action = "help"
)

#preset vars
#cis1
$PresetServices = @('tapisrv', 'winrm', 'bthserv', 'rpclocator', 'remoteaccess')
$PresetServices += @('netbt', 'termservice', 'lanmanserver', 'dmwappushservice', 'diagtrack', 'ssdpsrv', 'upnphost', 'sharedaccess', 'icssvc', 'xboxgipsvc', 'xblgamesave', 'xboxnetapisvc', 'wsearch')

$Packages = @(
    #"Microsoft.Onenote*",
    #"Microsoft.Onedrive*",
    "Microsoft.Bing*",
    "Microsoft.Zune*",
    "*Outlook*"
)

$apps = @("XPFFZHVGQWWLHB", "Microsoft.Outlook","Microsoft.OneDrive")

$PresetGroups = @(
#	"Acer Product Registration",
#	"AcerSense",
#    "Delivery Optimization",
#    "File and Printer Sharing (Restrictive) (LLMNR-UDP-In)",
# "Lenovo Companion",
	"DiagTrack",
	"Solitaire & Casual Games",
	"Microsoft Solitaire Collection",
	"Widgets Platform Runtime",
    "File and Printer Sharing",
    "Network Discovery",
    "Remote Desktop",
    "Remote Assistance",
    "Dropbox promotion",
    "Feedback Hub",
    "Windows Web Experience Pack",
    "Windows Feature Experience Pack"
)

$fwgroups = @(#"registration", "*dropbox*", 
	"*promotion*", "*Remote*", "*Games*", "*ExperienceHost*", "*Experience Pack*", "*Microsoft.Bing*", "*Microsoft.Zune*",
	"File and Printer Sharing", "Network Discovery", "SNMP Trap", "DiagTrack"
	)

$gpobak = "\\backupserver\backuppath\gpo"
#$runner = "c:\ProgramData\POLARIS\runner.exe"

# --- Functions dennyhalim.github.io ---
function mulai {
	reagentc.exe /enable
	Enable-ComputerRestore -Drive C:
	Checkpoint-Computer -Description Polaris
	Invoke-CimMethod -MethodName Create -ClassName Win32_ShadowCopy -Arguments @{ Volume= "C:\\" }
	if (!(Get-Module -ListAvailable PSWindowsUpdate)) {Install-PackageProvider NuGet -Force;Install-Module PSWindowsUpdate -Force}
}

function dis-fw {
	foreach ($k in $fwgroups) {
		Get-NetFirewallRule | Where-Object { $_.Group -like $k } | Disable-NetFirewallRule
	}
}

function coba {
	Write-Host "coba berhasil"
}

function rm-winget {
    foreach ($Id in $Apps) {
        winget.exe uninstall --Id $Id --silent --accept-source-agreements --disable-interactivity
        Write-Host "coba uninstall $Id"
    }
}

function gpo-reset {
	#dennyhalim.com #repairing domain trust relationship problem
	if (-not $isAdmin) {Write-Host "Must Run as Administrator" ; exit}
	if(!(Test-ComputerSecureChannel)) {Test-ComputerSecureChannel -Repair}
	if(!(Test-ComputerSecureChannel)) {Reset-ComputerMachinePassword}
	nltest.exe /sc_reset:$env:USERDNSDOMAIN
	if ($LASTEXITCODE) {nltest.exe /sc_change_pwd:$env:USERDNSDOMAIN}
	nltest.exe /sc_verify:$env:USERDNSDOMAIN
}

function gpo-backup {
	if (-not $isAdmin) {Write-Host "Must Run as Administrator" ; exit}
	if (!(Get-Module -ListAvailable grouppolicy)) {install-module grouppolicy -force}
	Import-Module grouppolicy 
	$date = get-date -format M.d.yyyy 
	New-Item -Path $gpobak\$date -ItemType directory 
	date >>  $gpobak\$date.log
	Backup-Gpo -All -Path $gpobak\$date >> $gpobak\$date.log
}

function dis-services {
    foreach ($Name in $PresetServices) {
        Set-Service -Name $Name -StartupType Disabled -ErrorAction SilentlyContinue
        if ($?) { Write-Host "Disabled: $Name" } else { Write-Host "Failed: $Name" }
        Stop-Service -Name $Name -Force -NoWait -ErrorAction SilentlyContinue
#        sc.exe stop $Name
#		if ($LASTEXITCODE) { Write-Host "Failed: $Name" } else { Write-Host "stopped: $Name" }
    }
}

function dis-fwpreset {
    foreach ($Group in $PresetGroups) {
        Disable-NetFirewallRule -Group $Group -ErrorAction SilentlyContinue
        if ($?) { Write-Host "Disabled: $Group" } else { Write-Host "Failed: $Group" }
    }
}

function en-fwpreset {
    foreach ($Group in $PresetGroups) {
        Enable-NetFirewallRule -Group $Group -ErrorAction SilentlyContinue
        if ($?) { Write-Host "Disabled: $Group" } else { Write-Host "Failed: $Group" }
    }
}

function ls-fwgroups {
    Get-NetFirewallRule | Group-Object Group | Sort-Object Name | Select-Object Count, Name
}

function rm-appx {
	foreach ($Name in $Packages) {
		if ($isAdmin) {Get-AppxPackage -Name $Name -AllUsers -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue}
		Get-AppxPackage -Name $Name -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue
        Write-Host "coba uninstall $Name"
	}
}

function satu {
REAGENTC.EXE /enable
sc.exe start fhsvc
# fhmanagew.exe -target d:
fhmanagew.exe -enable
#wmic.exe /Namespace:\\root\default Path SystemRestore Call CreateRestorePoint "registries denny.wordpress.com", 100, 7   
#wmic.exe shadowcopy call create Volume=C:\\
vssadmin create shadow /for=C:
fhmanagew.exe -backupnow -quiet
bcdedit.exe /set {current} nx OptOut
}

function update {
    $Source = "\\SERVER\Share\App"
    $Dest = $PSScriptRoot
    $FileName = Split-Path $PSCommandPath -Leaf

    Write-Host "Updating from $Source..."
    robocopy $Source $Dest $FileName /R:2 /W:1 /NP

    if ($env:APP_UPDATED -ne "1") {
        $env:APP_UPDATED = "1"
        & $PSCommandPath -Action $Action
        exit
    }
}

function up-scoop {
scoop cleanup *
scoop cache rm *
scoop update *
}

function up-choco {
choco.exe upgrade all -y
}

function up-winget {
if ($isAdmin) {winget.exe upgrade --all --silent --disable-interactivity --accept-source-agreements --accept-package-agreements}
else {winget.exe upgrade --all --scope user --silent --disable-interactivity --accept-source-agreements --accept-package-agreements}
}

function set-chrome {
curl.exe -O  "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/chrome-policies.reg"
reg.exe import chrome-policies.reg
}

function set-pol {
curl.exe -O  "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/setupwin11.cmd"
reg.exe import setupwin11.cmd
}

function set-admin {
echo setup admin user
#$runner set-admin
}

function reset-wup {
	Remove-Item -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate -Recurse -Force
	New-Item -Force  -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU
	New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU -Force -Name ScheduledInstallDay  -PropertyType DWord -Value 2
#	New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU -Force -Name ScheduledInstallTime  -PropertyType DWord -Value 11
	New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate -Force -Name TargetReleaseVersion -PropertyType DWord -Value 1
	New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate -Force -Name TargetReleaseVersionInfo -PropertyType String -Value 23H2
}

function task-oldupdater {
	if (!(Get-Module -ListAvailable PSWindowsUpdate)) {Install-PackageProvider NuGet -Force;Install-Module PSWindowsUpdate -Force}
	iwr "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/userupdatertask.xml"  -OutFile userupdatertask.xml
	iwr "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/winupdatertask.xml"  -OutFile winupdatertask.xml
	Register-ScheduledTask -TaskName "updater-user" -Xml (Get-Content ".\userupdatertask.xml" -Raw) -Force
	Register-ScheduledTask -TaskName "updater-system" -Xml (Get-Content ".\winupdatertask.xml" -Raw) -Force
}

function task-updater {
		$sets = New-ScheduledTaskSettingsSet -RunOnlyIfNetworkAvailable -StartWhenAvailable -AllowStartIfOnBatteries -MultipleInstances IgnoreNew
		$sets.ExecutionTimeLimit = 'PT9H'
		$sets.AllowHardTerminate = $true
		$sets.CimInstanceProperties.Item('MultipleInstances').Value = 3
		$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
		$triggerDaily = New-ScheduledTaskTrigger -Daily -At 11:00AM -RandomDelay '00:40'
		$actions = @()
		$actions += New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-Command ""Checkpoint-Computer -Description Update;if (!(Get-Module -ListAvailable PSWindowsUpdate)) {Install-PackageProvider NuGet -Force;Install-Module PSWindowsUpdate -Force}""" 
		$actions += New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-Command ""ipmo PSWindowsUpdate; Install-WindowsUpdate -Title 'Servicing Stack' -AcceptAll -IgnoreReboot | Out-File `$Env:TEMP\PSWindowsUpdate.log""" 
		$actions += New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-Command ""ipmo PSWindowsUpdate; Install-WindowsUpdate -Title 'Cumulative' -AcceptAll -IgnoreReboot | Out-File `$Env:TEMP\PSWindowsUpdate.log""" 
		$actions += New-ScheduledTaskAction -Execute 'usoclient.exe' -Argument 'ScanInstallWait'
		$actions += New-ScheduledTaskAction -WorkingDirectory 'C:\Program Files\Common Files\microsoft shared\ClickToRun' -Execute 'OfficeC2RClient.exe' -Argument '/update user displaylevel=false'
		$actions += New-ScheduledTaskAction -Execute "winget.exe" -Argument "upgrade --all --silent --disable-interactivity --accept-source-agreements --accept-package-agreements"
#		$actions += New-ScheduledTaskAction -WorkingDirectory "$env:ChocolateyInstall" -Execute "choco.exe" -Argument "upgrade all -y"
		Register-ScheduledTask -Force windows-updater -Settings $sets -Principal $principal -Trigger $triggerDaily -Action $actions -Description dennyhaim.com
		Start-ScheduledTask -TaskName windows-updater
#		schtasks.exe /run /tn windows-updater
}

function task-user {
		$sets = New-ScheduledTaskSettingsSet -RunOnlyIfNetworkAvailable
		$sets.ExecutionTimeLimit = 'PT3H'
		$sets.AllowHardTerminate = $true
		$sets.CimInstanceProperties.Item('MultipleInstances').Value = 3
		$principal = New-ScheduledTaskPrincipal -GroupId 'Users'
		$triggerDaily = New-ScheduledTaskTrigger -Daily -At 1:00AM -RandomDelay '00:50'
		$triggerLogon = New-ScheduledTaskTrigger -AtLogOn -RandomDelay '00:20'
		$rep = (New-ScheduledTaskTrigger -Once -At 10:00AM -RandomDelay '00:50' -RepetitionInterval (New-TimeSpan -Hours 6) -RepetitionDuration (New-TimeSpan -Days 1)).Repetition
		$triggerDaily.Repetition = $rep
		$triggers = @($triggerDaily, $triggerLogon)
		$actions = @()
		$actions += New-ScheduledTaskAction -Execute 'winget.exe' -Argument 'upgrade --all --scope user --silent --disable-interactivity --accept-source-agreements --accept-package-agreements'
		$actions += New-ScheduledTaskAction -Execute "conhost.exe" -Argument "--headless powershell.exe -WindowStyle Hidden -Command ""scoop cleanup * ; scoop rm * ; scoop update * | Out-File `$Env:TEMP\scoopUpdate.log""" 
		Register-ScheduledTask -Force user-updater -Settings $sets -Principal $principal -Trigger $triggers -Action $actions
		Start-ScheduledTask -TaskName user-updater
}

function help {
    Write-Host "Usage: .\app.ps1 one | two | denny | halim"
}

# --- Main / Direct Call ---
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
# Find the function, but ONLY if it's defined in THIS file
$Func = Get-Command $Action -CommandType Function -ErrorAction SilentlyContinue

if ($Func -and $Func.ScriptBlock.File -eq $PSCommandPath) {
    if ($isAdmin) {mulai} else {Write-Host "Not Run as administrator"} 
    & $Action
} else {
    help
}
whoami
(Get-CimInstance -ClassName Win32_BIOS).SerialNumber
