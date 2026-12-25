# Live system only: do not eject the USB stick at shutdown while still running from it (ISSUES.md, 7).
# Written down afterwards from the commands that were used.
set -euo pipefail
L=/w/live
rm -f $L/etc/systemd/system/final.target.wants/casper.service
ln -sfn /dev/null $L/etc/systemd/system/casper.service
mksquashfs $L /w/live-new.squashfs -comp zstd -Xcompression-level 15 -noappend -no-progress > /w/lsq.log 2>&1
