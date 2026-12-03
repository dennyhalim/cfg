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
    "Microsoft.Bing*",
    "Microsoft.Zune*",
    "*Onenote*",
    "*Outlook*"
)

$apps = @("XPFFZHVGQWWLHB", "Microsoft.Outlook","Microsoft.OneDrive")

$PresetGroups = @(
#	"Acer Product Registration",
#	"AcerSense",
#    "Delivery Optimization",
#    "File and Printer Sharing (Restrictive) (LLMNR-UDP-In)",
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
    "Windows Feature Experience Pack"
)

$gpobak = "\\backupserver\backuppath\gpo"

# --- Functions dennyhalim.github.io ---
function mulai {
	reagentc.exe /enable
	Enable-ComputerRestore -Drive C:
	Checkpoint-Computer -Description Polaris
	Invoke-CimMethod -MethodName Create -ClassName Win32_ShadowCopy -Arguments @{ Volume= "C:\\" }
	if (!(Get-Module -ListAvailable PSWindowsUpdate)) {Install-PackageProvider NuGet -Force;Install-Module PSWindowsUpdate -Force}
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

function one {
    Write-Host "Running Function 1..."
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

function set-chrome {
curl.exe -O  "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/chrome-policies.reg"
reg.exe import chrome-policies.reg
}

function set-pol {
curl.exe -O  "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/setupwin11.cmd"
reg.exe import setupwin11.cmd
}

function reset-wup {
	Remove-Item -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate -Recurse -Force
	New-Item -Force  -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU
	New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU -Force -Name ScheduledInstallDay  -PropertyType DWord -Value 2
#	New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU -Force -Name ScheduledInstallTime  -PropertyType DWord -Value 11
	New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate -Force -Name TargetReleaseVersion -PropertyType DWord -Value 1
	New-ItemProperty -Path HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate -Force -Name TargetReleaseVersionInfo -PropertyType String -Value 23H2
}

function task-updater {
	if (!(Get-Module -ListAvailable PSWindowsUpdate)) {Install-PackageProvider NuGet -Force;Install-Module PSWindowsUpdate -Force}
	iwr "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/userupdatertask.xml"  -OutFile userupdatertask.xml
	iwr "https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/winupdatertask.xml"  -OutFile winupdatertask.xml
	Register-ScheduledTask -TaskName "updater-user" -Xml (Get-Content ".\userupdatertask.xml" -Raw) -Force
	Register-ScheduledTask -TaskName "updater-system" -Xml (Get-Content ".\winupdatertask.xml" -Raw) -Force
}

function help {
    Write-Host "Usage: .\app.ps1 one | two | denny | halim"
}

# --- Main / Direct Call ---
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($isAdmin) {mulai} else {Write-Host "Not Run as administrator"} 
# Find the function, but ONLY if it's defined in THIS file
$Func = Get-Command $Action -CommandType Function -ErrorAction SilentlyContinue

if ($Func -and $Func.ScriptBlock.File -eq $PSCommandPath) {
    & $Action
} else {
    help
}
