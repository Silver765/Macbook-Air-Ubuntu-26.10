set -euo pipefail
kill $(cat /vm/l.pid) 2>/dev/null || true; sleep 1; rm -f /vm/l.st.qcow2 /vm/i.st.qcow2; L=/w/live
for d in system user; do mkdir -p $L/etc/systemd/$d.conf.d; printf '# Live USB only: do not wait 90 s for programs that ignore shutdown\n[Manager]\nDefaultTimeoutStopSec=15s\n' > $L/etc/systemd/$d.conf.d/50-live-stop.conf; done
[ ! -e /w/root/etc/systemd/system.conf.d/50-live-stop.conf ]; ls -l $L/etc/systemd/*.conf.d
mksquashfs $L /w/live-new.squashfs -comp zstd -Xcompression-level 15 -noappend -no-progress >/w/lsq.log 2>&1
rm -f /w/iso/casper/minimal.standard.live.squashfs; cp /w/live-new.squashfs /w/iso/casper/minimal.standard.live.squashfs
bash /src/test/asm.sh; sha256sum /o/iso/new.iso; echo BUILD-OK
