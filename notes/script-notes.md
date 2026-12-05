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

## Script v1 (Step 3)
- /usr/local/bin/lab-backup.sh, mode 755, owner root.
- Only the basics: shebang, strict mode, variables, timestamp, one tar line.
- Archive name: web-server_YYYY-MM-DD_HHMMSS.tar.gz
- Known gap at the time: no umask, so the archive was world-readable
  (-rw-r--r--). The 2750 folder still blocked other users.

## Logging and umask (Milestone 4.1)
- log() prints "date [LEVEL] message" and appends it to
  /var/log/lab-backup.log with tee -a, so one line goes to the screen and
  to the file.
- umask 027: new files get mode 640. The log and the new archives are
  -rw-r-----. The first archive from Step 3 stays -rw-r--r-- because it
  was made before the umask; rotation removes it later.
- du -h shows 32K (rounded to disk blocks), ls shows 29346 bytes. Same file.

## Safety checks (Milestone 4.2)
- Free space: df -Pm on the backup folder, awk reads the free MB. The
  script stops below MIN_FREE_MB=500.
- Sources: the script stops with an ERROR if one of the three folders is
  missing.
- Both checks run before tar, so a failed check never leaves a
  half-written archive.
- Tested on purpose: renaming /srv/lab-data gave "missing source", and
  MIN_FREE_MB=999999 gave "only 4761 MB free, need 999999 MB". Both exited
  with code 1 and created no archive.
- ERR trap: trap 'log ERROR "backup failed at line $LINENO"' ERR logs any
  unexpected failure with its line number. A deliberate exit 1 does not
  trigger it, because it is not a command failure.

## Lock (Milestone 4.3)
- exec 9>"$LOCK_FILE" opens the lock file on file descriptor 9, and
  flock -n 9 takes the lock without waiting. If it fails, the script logs
  "another backup is already running" and exits 1.
- The lock is released when the script ends and fd 9 closes. The lock
  file stays on disk (0 bytes) and that is normal.
- The lock comes before the safety checks, so a second copy touches
  nothing.
- Tested with a temporary sleep 30 after the tar line: the second copy was
  refused 3 seconds after the first one started. The sleep was removed
  afterwards and a clean run confirmed.
