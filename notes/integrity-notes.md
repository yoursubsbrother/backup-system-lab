# Integrity notes

## Verify after creation (Milestone 6.1)
- tar -tzf "$ARCHIVE" > /dev/null reads the whole archive without
  extracting it. If gzip or tar find damage, it exits non-zero, set -e stops
  the script, and the ERR trap logs "backup failed at line N".
- Tested on a copy in /tmp, never on a real backup. head -c 1000 cut the
  copy down to exactly 1000 bytes. tar -tzf listed a few entries, then
  printed "gzip: stdin: unexpected end of file" and "tar: Unexpected EOF in
  archive", and exited with code 2.
- Limit: this proves the archive can be read to the end. It does not prove
  the contents match the original data. The checksum covers a different
  risk: the file changing after it was created.

## Checksum files (Milestone 6.2)
- (cd "$BACKUP_DIR" && sha256sum "$ARCHIVE_NAME" > "${ARCHIVE_NAME}.sha256")
  runs inside the backup folder, so the .sha256 file holds only the file
  name and no path. That is why sha256sum -c works from the backup folder
  and later from the host copy.
- Only archives made from this step on have a checksum. Earlier test
  archives have none, so the restore test in Step 7 uses a new archive.
- Tested: sha256sum -c printed OK on the real archive. On a copy with one
  byte appended it printed FAILED, "WARNING: 1 computed checksum did NOT
  match", and exited with code 1.
- Rotation now matches both web-server_*.tar.gz and
  web-server_*.tar.gz.sha256, still with -maxdepth 1 and the web-server_
  prefix, so a checksum is deleted together with its archive.
