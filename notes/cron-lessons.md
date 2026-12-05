# Cron lessons

- Absolute paths: cron does not start in my home folder. The script uses
  full paths for every file and folder (/var/backups/lab, /var/log/...).
- Minimal PATH: cron jobs get a short PATH, not the one from my login
  shell. All the commands the script uses live in /usr/bin, which is on
  it. I checked with command -v.
- Redirect output: cron has no screen, so stdout and stderr are appended
  to /var/log/lab-backup-cron.log with >> and 2>&1. The tar warnings
  (stderr) show up there.
- Test with a 1-minute schedule first: it proved cron runs the script
  before I trusted the 02:30 line. Remove the test line right after, and
  check cron's own log with journalctl -u cron.
