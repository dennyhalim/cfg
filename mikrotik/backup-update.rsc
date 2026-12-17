# denny.wordpress.com
# --- BACKUP ---
:local router [/system identity get name]
:local date [/system clock get date]
:local dow (([:tonum [:pick [:tostr [:timestamp]] 0 1]]) )
:local dd [:pick $date 8 10]
:local filename ($router . "-" . $dd)
:local mypass "replacewithyourbackuppassword"
:local recipient "replacewithyourmikrotikbackupaddress@dennyhalim.com"

/export file=$filename
/system backup save name=$filename #password=$mypass
#do {/system/backup/cloud/remove-file number=0} on-error={}
#/system/backup/cloud/upload-file action=create-and-upload password=$mypass 

# --- EMAIL ---
/tool e-mail send \
        to=$recipient \
        subject=($filename . " - Router Backup") \
        body=("Backup completed for " . $router . " on " . $date) \
        file=($filename . ".backup," . $filename . ".rsc")

# --- UPDATE ---
/system package update install
