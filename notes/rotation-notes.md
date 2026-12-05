# Rotation notes

## What -mtime +6 means
- find -mtime counts whole 24-hour periods since the file was last modified,
  and rounds down. -mtime +6 matches files older than 6 full days, so
  files that are 7 days old or more are deleted.
- That keeps 7 days of backups: today and the 6 days before it.
- In the script: -mtime +$((KEEP_DAYS - 1)), with KEEP_DAYS=7.

## Dry run first
- The same find with only -print listed what would be deleted. Nothing was
  removed.
- Fake test files, named like real archives (web-server_2020-...), had their
  dates set with touch -d: 10 days old, 8 days old and 3 days old.
- The dry run listed only the 10-day and 8-day files.

## Safety limits in the delete
- -maxdepth 1: only files directly in /var/backups/lab, never subfolders.
- -type f: only regular files.
- -name "web-server_*.tar.gz": only files named like our archives. The log
  and anything else in the folder are never matched.
- -print -delete | while read: every deleted path is logged with log INFO.

## Result
- Before: 12 files. After: 11 files (2 fake old files removed, 1 new real
  archive added).
- The 3-day file and all of today's real archives stayed.
- The log shows one "deleted:" line per removed file.

## Still to do
- Checksum files (.sha256) join the rotation in Step 6, when they exist.
- The 0-byte fake file web-server_2020-01-08_000001.tar.gz and today's test
  archives are cleaned up by hand in Step 8.
