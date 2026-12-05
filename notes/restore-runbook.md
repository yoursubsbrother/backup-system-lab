# Restore runbook: web-server

Run everything on the web-server VM. The backups are in /var/backups/lab.

1. Find the newest archive that has a checksum file:
   ls -lt /var/backups/lab/ | head
2. Restore it into a separate folder, never over live data:
   sudo /usr/local/bin/lab-restore.sh ARCHIVE_NAME /tmp/restore-drill
   The script checks the checksum first and stops if it does not match.
3. Look at what came back:
   ls /tmp/restore-drill
   The paths start at var/, etc/ and srv/ because tar stored them without
   the leading slash.
4. Copy back only what is damaged, keeping owners and permissions:
   sudo cp -a /tmp/restore-drill/srv/lab-data/documents /srv/lab-data/
   sudo cp -a /tmp/restore-drill/var/www/lab-site/index.html /var/www/lab-site/index.html
5. Check owners:
   ls -l /var/www/lab-site
   The web files must belong to www-data. If they do not, fix with:
   sudo chown -R www-data:www-data /var/www/lab-site
6. Compare the restored data with the copy:
   sudo diff -r /srv/lab-data /tmp/restore-drill/srv/lab-data
   sudo diff -r /var/www/lab-site /tmp/restore-drill/var/www/lab-site
   No output means identical.
7. Open the site in a browser and confirm it is back.
8. Remove the temporary folder:
   sudo rm -r /tmp/restore-drill

Measured time for steps 2 to 7 in the drill: 1 minute 52 seconds.
