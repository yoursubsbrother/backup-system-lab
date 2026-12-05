# Cron notes

## The five cron fields
minute  hour  day-of-month  month  day-of-week  command
- minute: 0 to 59
- hour: 0 to 23
- day of month: 1 to 31
- month: 1 to 12
- day of week: 0 to 7 (0 and 7 are Sunday)
- * means every value.
- My nightly line: 30 2 * * * means 02:30 every day.

## What was set up
- Root's crontab on the web-server VM (the script reads /etc/nginx and
  writes to /var/log, so it needs root):
  30 2 * * * /usr/local/bin/lab-backup.sh >> /var/log/lab-backup-cron.log 2>&1
- Saved copy in the repo: configs/root-crontab.txt

## Tests
- Every-minute test: cron ran the script at 19:31:01, 19:32:01 and
  19:33:01, one archive with a .sha256 file each time. The test line was
  removed right after.
- Real-schedule test: the schedule was set 3 minutes ahead (47 19 * * *).
  Cron ran the script at 19:47:01 and the archive was created. The real
  line was put back after the test.
- The test archives were deleted with a dry run first, keeping one good
  backup and its checksum.

## Honest limits
- Cron only runs while the VM is on. The VM is normally shut off, so the
  02:30 job only fires on nights when I leave it running.
- Cron uses the VM clock (Europe/London), not the host clock.
