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

## Pasted heredoc looked cut off in the terminal
- Symptom: after pasting the script v7 heredoc, the echoed lines in the
  terminal looked cut off and mixed with the next command.
- Check: cat of the script showed the complete file, and the script ran
  with exit code 0 and wrote the .sha256 file.
- Cause: not found. The file on disk was correct.
- Lesson: after writing a script with a heredoc, always cat it back and
  run it. Trust the file on disk, not the echo of the paste.

## scp run in the wrong terminal
- Symptom: scp asked for a password and said the local path configs/root-crontab.txt does not exist.
- Cause: I ran it in the VM tab, where the repo folder does not exist.
- Fix: run the scp in the host tab, in the repo folder.
- Lesson: check the terminal tab name (web-server or backup-system-lab)
  before pasting. hostname also tells you where you are.
