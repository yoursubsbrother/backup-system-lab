# Script notes

## Manual test (Milestone 3.1)
- Command: tar -czf /tmp/test.tar.gz /var/www/lab-site /etc/nginx /srv/lab-data
- Source data: about 21 MB. Archive: 29K. Ratio: roughly 700:1.
- The ratio is unrealistically high because big.bin is 20 MB of zeros.
  Normal data compresses about 3 to 5 times.
- tar prints "Removing leading '/' from member names". This is normal: the
  archive stores relative paths (var/www/..., etc/nginx/...), so a restore
  can go into any folder.

## set -euo pipefail
- -e: stop the script when a command fails.
- -u: stop when the script uses a variable that was never set (catches typos).
- pipefail: a pipe fails if any command in it fails, not only the last one.

## Script v1
- /usr/local/bin/lab-backup.sh, mode 755, owner root.
- Only the basics: shebang, strict mode, variables, timestamp, one tar line.
- Archive name: web-server_YYYY-MM-DD_HHMMSS.tar.gz
- Known gap: no umask yet, so the archive is created world-readable
  (-rw-r--r--). The 2750 folder still blocks other users. Fixed in Step 4.
