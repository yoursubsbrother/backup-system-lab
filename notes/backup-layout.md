# Backup layout and test data

## What lives where (on the web-server VM)
- Sources: /var/www/lab-site, /etc/nginx, /srv/lab-data
- Backups: /var/backups/lab/ (root:backupread, mode 2750)
- Script: /usr/local/bin/lab-backup.sh (Step 3)
- Log: /var/log/lab-backup.log (Step 4)

## Test data in /srv/lab-data
- documents/: clients.txt, invoice-001.txt, invoice-002.txt, big.bin (20 MB of zeros, so compression is visible)
- configs/: app.conf, backup.conf
- notes/: meeting.txt, todo.txt
- 8 files in total

## "Before" state (used for the restore test in Step 7)
- Files in /srv/lab-data: 8
- /srv/lab-data: 21M
- /var/www/lab-site: 12K
- /etc/nginx: 88K

## Permissions on the backup folder
- Group backupread was created and sysadmin was added to it.
- /var/backups/lab is owned by root:backupread with mode 2750.
- 2 = setgid, so new files inherit the backupread group.
- 7 = root can read, write and enter. 5 = the group can read and enter. 0 = everyone else gets nothing.

## Why backups must not be readable by everyone
A backup is a complete copy of the data and configs. Anyone who can read it
gets everything in it, including nginx settings and the business data,
without needing access to the live system. Any local user or service could
copy it. Only root and the backupread group should be able to read it.

## Note on the lab doc
The dd command in the doc has a line-wrap typo in the path (labdata). The
correct path is /srv/lab-data/documents/big.bin.
