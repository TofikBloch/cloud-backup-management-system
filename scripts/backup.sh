#!/bin/bash

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

SOURCE="$BASE_DIR/backups"
COMPRESSED="$BASE_DIR/compressed"

BUCKET="s3://tofik-cloud-backups-2026"
LOG="$BASE_DIR/logs/backup.log"

DATE=$(date +"%Y-%m-%d_%H-%M-%S")
ARCHIVE_NAME="backup_$DATE.tar.gz"

echo "==================================" >> "$LOG"
echo "Backup started at $(date)" >> "$LOG"

if [ ! -d "$SOURCE" ]; then
	echo "ERROR: Backup folder missing"
	exit 1
fi

echo "" >> "$LOG"

tar -czf "$COMPRESSED/$ARCHIVE_NAME" -c "$SOURCE" >> "$LOG" 2>> "$LOG"

if [ ! -f "$COMPRESSED/$ARCHIVE_NAME" ]; then
	echo "ERROR: Compression failed" >> "$LOG"
	exit 1
fi

echo "Archive Created: $ARCHIVE_NAME" >> "$LOG"

echo "" >> "$LOG"

	aws s3 cp "$COMPRESSED/$ARCHIVE_NAME" "$BUCKET" >> "$LOG" 2>> "$LOG"

echo "" >> "$LOG"

if [ $? -eq 0 ]; then
	echo "Upload Successful" >> "$LOG"
else
	echo "Error: Upload Failed" >> "$LOG"
fi

echo "" >> "$LOG"

echo "Backup completed at $(date)" >> "$LOG"
