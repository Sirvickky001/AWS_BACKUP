#!/bin/bash
SOURCE_DIR="$HOME/projects"
BACKUP_DIR="$HOME/backups"
LOG_FILE="$HOME/s3_backups.log"
BUCKET_NAME="vickkydemobucket"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
ARCHIVE_FILE="$BACKUP_DIR/projects_backup_$DATE.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "[$DATE] Starting backup..." >> "LOG_FILE"
tar -czf "$ARCHIVE_FILE" "$SOURCE_DIR" 2>> "LOG_FILE"

if [ $? -eq 0 ]; then
	echo "[$DATE] Backup created:
$ARCHIVE_FILE" >> "$LOG_FILE"
else 
	echo "[$DATE] Backup failed during compression" >> "$LOG_FILE"
	exit 1
fi 

# Upload to s3
aws s3 cp "$ARCHIVE_FILE" s3://"$BUCKET_NAME"/2 >> "LOG_FILE"

if [ $? -eq 0 ]; then
	echo "[$DATE] Successfully uploaded to S3: s3://$BUCKET_NAME/" >> "LOG_FILE"
else
	echo "[$DATE] Failed to upload to S3" >> "LOG_FILE"
	exit 1
fi
echo "[$DATE] Backup process completed" >> "$LOG_FILE"
