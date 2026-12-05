# Off-machine copy (Step 9)

## Why the backup key is restricted
- ~/.ssh/vm_backup has no passphrase, because cron cannot type one. It is
  the only key on my host without a passphrase, so I limited what it can do.
- On the VM, the line in authorized_keys starts with:
  from="192.168.122.1",no-pty,no-agent-forwarding,no-port-forwarding,no-X11-forwarding
- from= means only my host (as the VM sees it) can use the key. A stolen
  copy of the key does not work from another machine.
- The other options remove terminal access, agent forwarding, port
  forwarding and X11.
- Test: ssh -t with this key printed "PTY allocation request failed on
  channel 0". I used IdentitiesOnly=yes so the test could not succeed
  through my other key by accident.
- Limit: the key can still run commands as sysadmin without a terminal.
  A forced command that only allows rsync would be stricter.

## Pull model
- The host pulls from the VM. The VM holds no key or login for the host,
  so a break-in on the VM does not reach the host.

## No --delete
- rsync runs without --delete. The VM deletes backups older than 7 days;
  the host keeps its copies. The host copy is therefore the longer
  history. The cost: the host folder grows until I clean it by hand.

## Verification
- Manual pull: 4 files copied, sha256sum -c on the host printed OK for
  both archives.

## Schedule
- Host crontab, 03:15 every day (the VM backs up at 02:30):
  configs/host-crontab.txt
- Each run writes a timestamp, then "rsync ok" if it succeeded, to
  ~/vm-backups/rsync.log. A failed run shows rsync's error and no "rsync ok".
- Tested first with an every-minute line: runs at 20:18:01, 20:19:01 and
  20:20:01, all ok. The test line was removed afterwards.

## Honest limits
- The host must be on at 03:15, and the VM must be on and running too.
  My VM is normally shut off, so a night only produces a copy when I leave
  both running.
- The line uses the VM address 192.168.122.10. If libvirt gives the VM a
  different address, the pull fails (the log shows the error).
- The VM backs up at 02:30 on its own clock (Europe/London) and the host
  pulls at 03:15 on the host clock (Africa/Casablanca). Both showed +00 on
  this day. If the offsets ever differ, check that 03:15 host time is still
  after 02:30 VM time.
- Nothing alerts me when a pull fails.
