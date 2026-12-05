#!/usr/bin/env bash
set -euo pipefail
umask 027

# --- settings ---
SOURCES=("/var/www/lab-site" "/etc/nginx" "/srv/lab-data")
BACKUP_DIR="/var/backups/lab"
LOG_FILE="/var/log/lab-backup.log"
LOCK_FILE="/var/lock/lab-backup.lock"
KEEP_DAYS=7
MIN_FREE_MB=500
HOST_NAME="$(hostname)"
STAMP="$(date +%Y-%m-%d_%H%M%S)"
ARCHIVE_NAME="${HOST_NAME}_${STAMP}.tar.gz"
ARCHIVE="${BACKUP_DIR}/${ARCHIVE_NAME}"

log() { echo "$(date '+%F %T') [$1] $2" | tee -a "$LOG_FILE"; }

trap 'log ERROR "backup failed at line $LINENO"' ERR

# --- only one copy at a time ---
exec 9>"$LOCK_FILE"
if ! flock -n 9; then
  log ERROR "another backup is already running"
  exit 1
fi

# --- safety checks ---
mkdir -p "$BACKUP_DIR"

FREE_MB="$(df -Pm "$BACKUP_DIR" | awk 'NR==2 {print $4}')"
if [ "$FREE_MB" -lt "$MIN_FREE_MB" ]; then
  log ERROR "only ${FREE_MB} MB free, need ${MIN_FREE_MB} MB"
  exit 1
fi

for src in "${SOURCES[@]}"; do
  if [ ! -e "$src" ]; then
    log ERROR "missing source: $src"
    exit 1
  fi
done

# --- backup ---
log INFO "starting backup: $ARCHIVE_NAME"
tar -czf "$ARCHIVE" "${SOURCES[@]}"

# --- verify ---
tar -tzf "$ARCHIVE" > /dev/null
(cd "$BACKUP_DIR" && sha256sum "$ARCHIVE_NAME" > "${ARCHIVE_NAME}.sha256")

SIZE="$(du -h "$ARCHIVE" | cut -f1)"
log INFO "backup ok: $ARCHIVE_NAME ($SIZE)"

# --- rotation ---
log INFO "removing backups older than ${KEEP_DAYS} days"
find "$BACKUP_DIR" -maxdepth 1 -type f \
  \( -name "${HOST_NAME}_*.tar.gz" -o -name "${HOST_NAME}_*.tar.gz.sha256" \) \
  -mtime +$((KEEP_DAYS - 1)) -print -delete | while read -r old; do
  log INFO "deleted: $old"
done

log INFO "finished"
