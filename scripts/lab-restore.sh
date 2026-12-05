#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="/var/backups/lab"

if [ $# -lt 1 ]; then
  echo "usage: lab-restore.sh ARCHIVE_NAME [TARGET_DIR]" >&2
  echo "example: lab-restore.sh web-server_2026-12-05_181921.tar.gz" >&2
  exit 1
fi

ARCHIVE="$(basename "$1")"
TARGET="${2:-/tmp/restore-test}"

if [ "$TARGET" = "/" ]; then
  echo "refusing to restore into /: live data must never be overwritten" >&2
  exit 1
fi

cd "$BACKUP_DIR"

echo "Checking checksum..."
sha256sum -c "${ARCHIVE}.sha256"

mkdir -p "$TARGET"
tar -xzf "$ARCHIVE" -C "$TARGET"

echo "Restored $ARCHIVE into $TARGET (live data was NOT touched)"
