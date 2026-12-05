#!/usr/bin/env bash
set -euo pipefail

# --- settings ---
SOURCES=("/var/www/lab-site" "/etc/nginx" "/srv/lab-data")
BACKUP_DIR="/var/backups/lab"
HOST_NAME="$(hostname)"
STAMP="$(date +%Y-%m-%d_%H%M%S)"
ARCHIVE_NAME="${HOST_NAME}_${STAMP}.tar.gz"
ARCHIVE="${BACKUP_DIR}/${ARCHIVE_NAME}"

# --- backup ---
tar -czf "$ARCHIVE" "${SOURCES[@]}"
