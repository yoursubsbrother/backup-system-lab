# backup-system-lab

An automated backup system in Bash for a Debian web server VM: a nightly cron job with logging, locking, disk checks, checksums and 7-day rotation, an off-machine copy pulled by the host over a restricted SSH key, and a restore that was tested for real.

## Restore drill: the proof that the backups work

I backed up the web server, then destroyed the documents folder and overwrote the home page with the word "hacked". I restored from the backup and compared the result with `diff -r`.

| Before: site destroyed | After: restored from backup |
| --- | --- |
| ![Hacked page](screenshots/07-site-broken.png) | ![Restored page](screenshots/07-site-restored.png) |

- Measured restore time: **1 minute 52 seconds**. The target was under 15 minutes.
- The commands finished in under a second. Most of that time was me switching to the browser and refreshing. A real incident adds the time to notice the damage and to pick the right archive, which this drill does not measure.
- `diff -r` of the restored data against the live data printed nothing and exited with code 0 for `/srv/lab-data`, `/var/www/lab-site` and `/etc/nginx`.
- File owners and dates survived the restore (the home page is owned by `www-data`).

![diff -r identical](screenshots/07-diff-identical.png)

Details: [notes/restore-drill.md](notes/restore-drill.md) and the numbered steps in [notes/restore-runbook.md](notes/restore-runbook.md).

## Goal

Back up `/var/www/lab-site`, `/etc/nginx` and `/srv/lab-data` on the `web-server` VM every night, keep 7 days, log every run, copy the archives to the host, and prove with a restore that the backups are usable.

- RPO (data I can afford to lose): 24 hours
- RTO (time a restore may take): under 15 minutes. Measured: 1 minute 52 seconds.

## Architecture
/var/www/lab-site
/etc/nginx >-- lab-backup.sh --> /var/backups/lab/ --- rsync over ssh ---> ~/vm-backups/web-server/
/srv/lab-data / (root cron, .tar.gz + .sha256 (restricted key, (host cron, 03:15,
02:30 daily) 7 days kept pulled by the host) no --delete)
The 3-2-1 rule at lab scale: the live data, the backup folder on the VM and the copy on the host are three copies on two places. The host and the VM run on the same physical machine, so only one copy is truly off-machine in a lab sense.

## What the script does

`scripts/lab-backup.sh` (shellcheck clean, including style hints):

| Feature | How |
| --- | --- |
| Strict mode | `set -euo pipefail` stops on errors, unset variables and failed pipes |
| Logging | timestamped `[INFO]` and `[ERROR]` lines to `/var/log/lab-backup.log` |
| Private files | `umask 027`, backup folder `root:backupread` with mode 2750 |
| Lock | `flock -n` on a lock file, so a second copy refuses to run |
| Disk check | stops with an error below 500 MB free |
| Source check | stops with an error if a source folder is missing |
| Error trap | an unexpected failure is logged with its line number |
| Verification | `tar -tzf` reads the whole archive right after creation |
| Checksum | a `.sha256` file next to every archive |
| Rotation | deletes archives and checksums older than 7 days, only with the `web-server_` prefix, `-maxdepth 1`, and logs every deletion |

`scripts/lab-restore.sh` requires an archive name, checks the checksum first, extracts into a separate folder (default `/tmp/restore-test`) and never writes over live data on its own.

Every safety feature was tested on purpose: a renamed source folder, a huge free-space threshold, two copies running at once, a corrupted archive, and a changed byte in a checksummed file.

| Test | Result |
| --- | --- |
| Missing source | error logged, exit code 1, no archive created |
| Not enough free space | error logged, exit code 1, no archive created |
| Two runs at once | the second one refused 3 seconds after the first started |
| Truncated archive (1000 bytes) | `tar -tzf` failed with exit code 2 |
| One byte appended to a copy | `sha256sum -c` printed FAILED, exit code 1 |

## Schedule

- VM, root crontab: `30 2 * * *` runs the backup at 02:30 ([configs/root-crontab.txt](configs/root-crontab.txt))
- Host, user crontab: `15 3 * * *` pulls the backups with rsync at 03:15 ([configs/host-crontab.txt](configs/host-crontab.txt))
- Both were tested first with an every-minute schedule. The VM schedule was also tested a few minutes ahead of its real time. The host pull has not yet run unattended at its real 03:15 time, because the VM is normally shut off.

![Cron every minute](screenshots/08-cron-every-minute.png)

## Off-machine copy

The host pulls from the VM, so the VM holds no login for the host. The pull uses a dedicated key with no passphrase (cron cannot type one). On the VM, that key is restricted with `from=`, `no-pty`, `no-agent-forwarding`, `no-port-forwarding` and `no-X11-forwarding`. rsync runs without `--delete`, so the host keeps older copies after the VM rotates them out. Details: [notes/offsite-notes.md](notes/offsite-notes.md).

## Repository layout

- `scripts/`: `lab-backup.sh`, `lab-restore.sh`
- `configs/`: the two crontabs
- `notes/`: plan, layout, script notes, rotation, integrity, cron, off-machine copy, restore drill and runbook, troubleshooting
- `screenshots/`: proof for each step, named by step number

## Honest limits

- Backups are not encrypted.
- Nothing alerts me when a backup or a pull fails. I would have to read the logs.
- Cron only runs while the machines are on. The VM is normally shut off, so a night only produces a backup when I leave it running, and the host pull needs the host on at 03:15 and the VM address to stay `192.168.122.10`.
- The backup key can still run any command as `sysadmin` from the host (without a terminal). A forced command that only allows rsync would be stricter.
- The host and the VM share one physical machine, so this is 3-2-1 at lab scale only.

## What I learned

- A backup only counts after a restore. The drill was the most useful part of the project.
- `set -euo pipefail`, an ERR trap and deliberate failure tests make a script's failures visible instead of silent.
- Rotation deserves a dry run first. The same `find` with `-print` showed exactly what `-delete` would remove.
- A test only proves something if it really happens. My first lock test never overlapped the two runs, so it proved nothing until I started the second run 3 seconds after the first.
- cron has a minimal environment, so full paths, redirected output and a one-minute test schedule save a lot of guessing.
- Restricting a key without a passphrase (`from=`, no terminal, no forwarding) limits the damage if it leaks.

## What I would do next

- Encrypt the archives with `gpg --symmetric` before they leave the VM, and practice restoring one.
- Send a Telegram message when a backup fails, and a dead-man's switch: an Uptime Kuma push monitor that the script calls after each success.
- Lock the backup key to rsync only with a forced command.
- Replace the cron line with a systemd timer and compare the two.
- Try incremental backups with `rsync --link-dest`.

## CV line

Built an automated backup system in Bash: nightly cron job with logging, locking, disk checks, checksums, 7-day rotation, off-machine copies via restricted SSH key, and a tested restore runbook.
