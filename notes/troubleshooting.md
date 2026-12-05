# Troubleshooting

## Lock test did not refuse the second run
- Symptom: both runs finished with exit code 0, no "already running" error.
- Cause: I started the second run 23 seconds after the first one ended, so
  the two never overlapped.
- Fix: start the first run in the background and the second one 3 seconds
  later in the same command block (script &, sleep 3, script, wait).
- Lesson: a concurrency test only proves something if the timestamps show
  the runs overlapped.

## tar: Removing leading '/' from member names
- Normal warning, not an error. The archive stores relative paths.

## scp closed the connection once
- Symptom: scp printed "Connection closed by ... port 22" right after the
  passphrase prompt, and the file in scripts/ was still the old version.
- Check: the VM was running, and the same scp worked on the next try.
- Cause: not found. I did not guess; the retry succeeded.
- Lesson: after every scp, confirm the copy is the new one (file size, or
  grep for a line that only exists in the new version) before committing.
