#!/bin/sh
# Nightly pg_dump (custom format) uploaded to s3://$S3_BUCKET/backups/, keeping 14 days.
# Run once now:  docker compose exec backup /usr/local/bin/backup.sh once
# Restore:       see README.md, "Backup and restore".
set -eu

export AWS_ACCESS_KEY_ID="$S3_ACCESS_KEY" AWS_SECRET_ACCESS_KEY="$S3_SECRET_KEY" AWS_DEFAULT_REGION=us-east-1
S3="aws --endpoint-url http://minio:9000 s3"
RETENTION_DAYS="${RETENTION_DAYS:-14}"

dump() {
  name="mrj-$(date +%Y%m%d-%H%M%S).dump"
  pg_dump --format=custom --no-owner --file="/tmp/$name"
  $S3 cp --only-show-errors "/tmp/$name" "s3://$S3_BUCKET/backups/$name"
  rm -f "/tmp/$name"
  echo "{\"level\":\"info\",\"msg\":\"backup uploaded\",\"object\":\"backups/$name\"}"
  cutoff=$(date -d "-${RETENTION_DAYS} days" +%Y%m%d)
  $S3 ls "s3://$S3_BUCKET/backups/" | awk '{print $4}' | while read -r obj; do
    day=$(echo "$obj" | sed -n 's/^mrj-\([0-9]\{8\}\)-.*/\1/p')
    if [ -n "$day" ] && [ "$day" -lt "$cutoff" ]; then
      $S3 rm --only-show-errors "s3://$S3_BUCKET/backups/$obj"
      echo "{\"level\":\"info\",\"msg\":\"backup expired\",\"object\":\"backups/$obj\"}"
    fi
  done
}

if [ "${1:-}" = "once" ]; then
  dump
  exit 0
fi

while true; do
  now=$(date +%s)
  next=$(date -d "today ${BACKUP_HOUR}:00" +%s)
  [ "$next" -le "$now" ] && next=$(date -d "tomorrow ${BACKUP_HOUR}:00" +%s)
  sleep $((next - now))
  dump || echo "{\"level\":\"error\",\"msg\":\"backup failed\"}"
done