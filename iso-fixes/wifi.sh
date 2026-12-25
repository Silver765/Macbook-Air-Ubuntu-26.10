# Adds this Mac's Wi-Fi firmware (personal use only, never publish) and the no-eject live layer, then builds new.iso
set -euo pipefail
R=/w/root; B=$R/usr/lib/firmware/brcm; for d in proc sys dev; do ! mountpoint -q $R/$d; done
install -o root -g root -m 644 /w/fw/big-sur/out/brcmfmac4355c1-pcie.apple,hawaii* $B/; ls -l $B/*hawaii*; [ $(ls $B/*hawaii* | wc -l) = 7 ]
# files are already in place, so the "copy from macOS" step must not reload the Wi-Fi driver during startup
rm -f $R/etc/systemd/system/multi-user.target.wants/get-apple-firmware.service
rm -f /w/iso/casper/minimal.squashfs /w/minimal.squashfs
mksquashfs $R /w/minimal.squashfs -comp zstd -Xcompression-level 15 -noappend -no-progress > /w/sq.log 2>&1
rm -f /w/iso/casper/minimal.standard.live.squashfs; cp /w/live-new.squashfs /w/iso/casper/minimal.standard.live.squashfs
bash /src/test/asm.sh
sha256sum /o/iso/new.iso; echo BUILD-OK
