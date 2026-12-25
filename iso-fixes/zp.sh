set -euo pipefail
kill $(cat /vm/i.pid) 2>/dev/null || true
grep -rlE "zpool|zfs" /dev/null || true
L=/w/live; ls -l $L/usr/sbin/zpool; rm -f $L/usr/sbin/zpool; find $L/usr $L/etc -name zpool | head
mksquashfs $L /w/live-new.squashfs -comp zstd -Xcompression-level 15 -noappend -no-progress >/w/lsq.log 2>&1
rm -f /w/iso/casper/minimal.standard.live.squashfs; cp /w/live-new.squashfs /w/iso/casper/minimal.standard.live.squashfs
sleep 1; rm -f /vm/i.st.qcow2 /vm/l.st.qcow2; bash /src/test/asm.sh; sha256sum /o/iso/new.iso; echo BUILD-OK
