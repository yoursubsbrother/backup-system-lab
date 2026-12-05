# Restore drill: results

## Restore test (Milestone 7.2)
- Fresh backup restored into /tmp/restore-test with lab-restore.sh.
- Checksum check printed OK before extraction.
- diff -r of /srv/lab-data, /var/www/lab-site and /etc/nginx against the
  restored copies: no output, exit code 0 each time. Identical.

## Disaster drill (Milestone 7.3)
- Drill backup: web-server_2026-12-05_190423.tar.gz
- Damage: rm -rf /srv/lab-data/documents, and the web page overwritten with
  "hacked". The browser showed only "hacked".
- Recovery: lab-restore.sh into /tmp/restore-drill, then cp -a of the
  documents folder and index.html back into place.
- Owners and dates were preserved (index.html www-data, documents root).
- diff -r against the restored copy: identical, exit code 0.

## Measured RTO
- Discovered: 19:13:23
- Commands done: 19:13:23 (same second)
- Site confirmed in the browser: 19:15:15
- Measured RTO: 1 minute 52 seconds. Target was under 15 minutes.
- Honest reading: the commands take under a second here. Most of the time
  was me moving to the browser and refreshing. A real incident adds time
  to notice the damage and to choose the right archive, and this drill
  does not measure that.
