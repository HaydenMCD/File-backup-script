# Set default error action
$ErrorActionPreference = "Stop"

# Set path variables
$root = $PSScriptRoot
$tempLogPath = "$root\tempBackup_log.txt"
$backupLog = "$root\backup_log.txt"

$eventSource = "BackupMonitor"

# SMTP configuration
$SMTPserver = "127.0.0.1"
$SMTPPORT = "25"

# Maximum number of tries to send an email before trowing error
$maxTries = 3                
$tries = 0

# Check if the temp log file exists. If not wait 5 seconds for the backup script creates the file.
if (-not (Test-Path $tempLogPath)) {
    Write-Host "Log file directory does not exist. Waiting for log to be crated"
    Start-Sleep -Seconds 5
}

# check if the event log already exists
New-EventLog -LogName "Application" -Source $eventSource -ErrorAction ignore

# Do while loop will run indefinitely until manually stopped.
do {
    $currentTime = Get-Date
    $sourceLogTime = (Get-Item $tempLogPath).LastWriteTime
    $lastBackup = $currentTime.AddSeconds(-60)

    Write-Host "Checked for backup at $currentTime"
    Write-Host "Last backup: $sourceLogTime"

    # Check file lastWriteTime, if edited in the last 60 seconds, get changes and store in a temp file
    if ($sourceLogTime -gt $lastBackup) {

        # TODO: Add events logging when backup has been completed

        # Searches for new and deleted files in the temp log file
        $newFiles = Get-Content -path $tempLogPath | Where-Object { $_ -match "New File" }
        $deletedFiles = Get-Content -path $tempLogPath | Where-Object { $_ -match "\*EXTRA File" }

        # Adds timestamp, new files and deleted files with their directory paths to a permanent log file
        Add-Content -Path $backupLog -Value "Backup Time: $sourceLogTime"
        Add-Content -Path $backupLog -Value $newFiles
        Add-Content -Path $backupLog -Value $deletedFiles

        # Create an email hastable
        $email = @{
            To         = "test@email.com"
            From       = "hayden@email.com"
            Subject    = "Notification: New backup detected"
            Body       = "New Files: $($newFiles | Out-String ) Deleted files: $($deletedFiles | Out-String)"
            smtpserver = $SMTPserver
            Port       = $SMTPPort
        }
        do {
            try {
                # Try to send the email to the SMTP server
                $tries = 0 # Reset number of tries
                Send-MailMessage @email
                Write-Host "Email sent successfully."
                if ($? -eq $false) {
                    throw ("SMTP Server Connection Failure")
                }
                else {
                    $sent = $true
                    Write-EventLog -LogName "Application" -Source $eventSource -EntryType Information -EventID 200 -Message "Backup completed and email sent successfully. New Files: $newFiles. Deleted Files: $deletedFiles"
                }
            }
            catch [Exception] {
                $SMTPError = $_.Exception.Message
                Write-Host "Error:: $SMTPError"
                $tries++
                # TODO: Add events logging for email error
                Write-EventLog -LogName "Application" -Source $eventSource -EntryType Warning -EventID 100 -Message "Email attempt $tries Error: $SMTPError."
                $sent = $false
                # Wait two seconds before retrying
                Write-Host "Retrying..."
                Start-Sleep -Seconds 2
            }
        } while (-not $sent -and $tries -lt $maxTries)
    }
    else {
        # If no changes were made since the last check. Restart loop
        Write-Host "No new backup since last check at: $lastBackup"
    }
    Clear-Content -Path $tempLogPath
    Start-Sleep -Seconds 60
} while ($true)