Windows Registry Editor Version 5.00
;echo press Ctrl+C to cancel
;timeout /t 7
;REG.EXE import "%~f0"
;exit
;
; !!! TEST BEFORE USED ON PRODUCTION !!! ;
; !!! I WILL NOT BE RESPONSIBLE IF YOUR COMPUTER CRASH OR EXPLODE !!! ;
;follow some DoD STIG plus some preferences
;open command prompt as administrator
;curl -O https://dennyhalim.github.io/cfg/windows/unattended.win10/Setup/Scripts/chrome-lockdown.cmd
;edit to suite your need
;chrome-lockdown.cmd

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Update]
"RollbackToTargetVersion"=dword:00000001
"targetChannel"="extended"

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Chrome]
"DnsOverHttpsMode"="secure"
"DnsOverHttpsTemplates"="https://all.dns.mullvad.net/dns-query"
"BackgroundModeEnabled"=dword:00000000
"RemoteAccessHostFirewallTraversal"=dword:00000000
"DefaultPopupsSetting"=dword:00000002
"DefaultGeolocationSetting"=dword:00000002
"DefaultSearchProviderName"="DuckDuckGo Html"
"DefaultSearchProviderEnabled"=dword:00000001
"PasswordManagerEnabled"=dword:00000000
"SyncDisabled"=dword:00000001
"MetricsReportingEnabled"=dword:00000000
"SearchSuggestEnabled"=dword:00000000
"ImportSavedPasswords"=dword:00000000
"IncognitoModeAvailability"=dword:00000001
"SavingBrowserHistoryDisabled"=dword:00000000
"PromptForDownloadLocation"=dword:00000001
"SafeBrowsingExtendedReportingEnabled"=dword:00000000
"DefaultWebUsbGuardSetting"=dword:00000002
"EnableMediaRouter"=dword:00000000
"UrlKeyedAnonymizedDataCollectionEnabled"=dword:00000000
"WebRtcEventLogCollectionAllowed"=dword:00000000
"NetworkPredictionOptions"=dword:00000002
"BrowserGuestModeEnabled"=dword:00000000
"ImportAutofillFormData"=dword:00000000
"SafeBrowsingProtectionLevel"=dword:00000001
"DefaultSearchProviderSearchURL"="https://html.duckduckgo.com/html?q={searchTerms}"
"DownloadRestrictions"=dword:00000001
"DefaultWebBluetoothGuardSetting"=dword:00000002
"QuicAllowed"=dword:00000000
"EnableOnlineRevocationChecks"=dword:00000001
"BlockThirdPartyCookies"=dword:00000001
"BookmarkBarEnabled"=dword:00000001
"BrowserNetworkTimeQueriesEnabled"=dword:00000000
"ForceGoogleSafeSearch"=dword:00000001
"HardwareAccelerationModeEnabled"=dword:00000000
"MediaRouterCastAllowAllIPs"=dword:00000000
"SharedClipboardEnabled"=dword:00000000
"SignedHTTPExchangeEnabled"=dword:00000001
"SitePerProcess"=dword:00000001
"SpellCheckServiceEnabled"=dword:00000000
"SpellcheckEnabled"=dword:00000000
"TaskManagerEndProcessEnabled"=dword:00000001
"VideoCaptureAllowed"=dword:00000000
"TranslateEnabled"=dword:00000000
"RemoteAccessHostAllowFileTransfer"=dword:00000000
"RemoteAccessHostAllowClientPairing"=dword:00000000
"PasswordLeakDetectionEnabled"=dword:00000000
"NativeMessagingUserLevelHosts"=dword:00000000
"ShowCastIconInToolbar"=dword:00000000
"AllowDeletingBrowserHistory"=dword:00000000
"AutoplayAllowed"=dword:00000000
"AutofillCreditCardEnabled"=dword:00000000
"AutofillAddressEnabled"=dword:00000000
"AbusiveExperienceInterventionEnforce"=dword:00000001
"AdsSettingForIntrusiveAdsSites"=dword:00000002
"AdvancedProtectionAllowed"=dword:00000001
"HighEfficiencyModeEnabled"=dword:00000001
;"MemorySaverModeSavings"=dword:00000002
;"BatterySaverModeAvailability"=dword:00000002
;"DeveloperToolsAvailability"=dword:00000002

;notsupported/deprecated
;"CloudPrintSubmitEnabled"=dword:00000000
;"ChromeCleanupEnabled"=dword:00000000
;"ChromeCleanupReportingEnabled"=dword:00000000
;"CloudPrintProxyEnabled"=dword:00000000
;"StricterMixedContentTreatmentEnabled"=dword:00000001
;"TLS13HardeningForLocalAnchorsEnabled"=dword:00000001
;"SSLVersionMin"="tls1.2"
;"ThirdPartyBlockingEnabled"=dword:00000001
;"AutoFillEnabled"=dword:00000000

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Chrome\AutoplayAllowlist]
"901"="[*.]mil"
"902"="[*.]gov"

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Chrome\ClearBrowsingDataOnExitList]
"901"="cached_images_and_files"

[-HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Chrome\ExtensionInstallAllowlist]

;[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Chrome\ExtensionInstallBlocklist]
;"901"="*"

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist]
"901"="lgblnfidahcdcjddiepkckcfdhpknnjh"
"902"="jfofijpkapingknllefalncmbiienkab"
"903"="oboonakemofpalcgghocfoadofidjkkk"

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Chrome\ExtensionSettings]
;"*"="{\"blocked_permissions\":[\"debugger\",\"clipboardRead\",\"sessions\",\"management\",\"vpnProvider\",\"proxy\",\"experimental\",\"history\",\"tabs\",\"privacy\",\"downloads\",\"serial\"]}"
"*"="{\"blocked_permissions\":[\"debugger\",\"clipboardRead\",\"sessions\",\"management\",\"vpnProvider\",\"proxy\",\"experimental\"]}"

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Google\Chrome\URLBlocklist]
"901"="javascript://*"
