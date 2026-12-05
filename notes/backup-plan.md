# Backup plan: web-server VM

## What we back up and why
- /var/www/lab-site: the website content (Project 3)
- /etc/nginx: the web server and TLS configuration
- /srv/lab-data: test business data (documents, configs, notes)

These are the things that would be painful to rebuild. The OS itself can be
recreated from the debian-base image, so it is not backed up.

## Where backups go
- On the VM: /var/backups/lab/ (timestamped .tar.gz plus a .sha256 file)
- On the host: ~/vm-backups/web-server/ (pulled by the host with rsync)

## How long we keep them
- VM: the last 7 days, older ones are rotated out by the script
- Host: decided in Step 9

## Schedule
- 02:30 every day: backup on the VM (root cron)
- 03:15 every day: host pulls the backups (user cron)
- Both only run if the machines are on at that time.

## Who can read them
- root and members of the backupread group (sysadmin only).
- Backups contain copies of configs and data, so they must not be
  readable by everyone.

## The 3-2-1 rule
- 3 copies of the data.
- On 2 different places.
- 1 stored somewhere else.

In this lab:
- Copy 1 = the live data on the VM
- Copy 2 = the backup folder on the VM
- Copy 3 = the host copy, which is the one stored somewhere else
- Honest limit: the host and the VM are on the same physical machine, so
  this is 3-2-1 at lab scale only.

## Recovery targets
- RPO (data we can afford to lose): 24 hours
- RTO (how long a restore may take): under 15 minutes
- Measured RTO: to be filled in after the disaster drill (Step 7)
