$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$logPath = "$root\"
$backupDestinationPath = "$root\File_Backups"
$sourcePath = "$root\Files"

# Robocopy configuration
$numberOfChanges = 1 # changes to trigger backup
$checkInterval = 1 # time per check in minutes (1 is default)

# Test if the source directory exists. If not, error out.
if (-not (Test-Path $sourcePath)) {
    Write-Error "Source path does not exist: $sourcePath"
}

# Test if the log file desctination exists. If not create it
if (-not (Test-Path $logPath)) {
    Write-Host "Log file directory does not exist. Creating: $logPath"
    New-Item -Path $logPath -ItemType "Directory"
}

# Copies files from one directory to another.
robocopy $sourcePath $backupDestinationPath /S /Z /MIR /mot:$checkInterval /mon:$numberOfChanges /log:$logPath\tempBackup_log.txt /NDL /NP /NS /NJH /NJS

# /S copies sub-directories.
# /Z RESTART IF INTERUPTED
# /MIR Mirror / incremental copy
# /MON:<n>	Monitors the source and runs again when more than n changes are detected.
# /MOT:<m>	Monitors the source and runs again in m minutes if changes are detected.
# /NDL No Directory List
# /NP No Progress
# /NS No Size
# /NJH No Job Header
# /NJS No Job Summary