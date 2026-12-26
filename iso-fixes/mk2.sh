set -euo pipefail
R=/w/root; ! mount | grep -q "$R/"; chroot $R dpkg-query -W -f='${Package}\t${Version}\n' > /w/iso/casper/minimal.manifest
rm -f /w/iso/casper/minimal.squashfs /w/minimal.squashfs
mksquashfs $R /w/minimal.squashfs -comp zstd -Xcompression-level 15 -noappend -no-progress > /w/sq.log 2>&1
bash /src/test/asm.sh; sha256sum /o/iso/new.iso; echo BUILD-OK
