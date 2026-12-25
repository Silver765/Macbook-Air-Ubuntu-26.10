set -e
bash /src/test/ov.sh up; R=/w/ovm
mk(){ v=$1; o=$2; chroot $R env CASPER_GENERATE_UUID=1 mkinitramfs -o /tmp/$o $v > /w/$o.log 2>&1; cp $R/tmp/$o /w/$o; }
mk 7.4.0-1-t2-stonking initrd & mk 6.18.71-1-t2-stonking initrd-lts & wait
grep -v "^$" /w/initrd.log | head -15
cp /m/casper/initrd $R/tmp/i
for o in i initrd initrd-lts; do chroot $R lsinitramfs /tmp/$o | sed 's#usr/lib/modules/[^/]*/#MOD/#; s#^lib/modules/[^/]*/#MOD/#' | sort -u > /w/l.$o; chroot $R bash -c "rm -rf /tmp/x$o; unmkinitramfs /tmp/$o /tmp/x$o"; echo "$o size $(stat -c %s $R/tmp/$o) files $(wc -l </w/l.$o) mods $(grep -c '\.ko' /w/l.$o) uuid $(cat $R/tmp/x$o/conf/uuid.conf $R/tmp/x$o/main/conf/uuid.conf 2>/dev/null)"; done
echo "--- non-module, non-firmware files missing in new"; comm -23 /w/l.i /w/l.initrd | grep -vE 'MOD/|firmware/' | head -30
echo "--- modules missing"; comm -23 /w/l.i /w/l.initrd | grep '\.ko' | sed 's#.*/##' | tr '\n' ' ' | cut -c1-6000
echo; for m in usb-storage uas overlay isofs squashfs loop ext4 xhci-pci nvme vfat nls_cp437 usbhid hid-generic; do printf "%s: " $m; for i in $(ls $R/tmp | grep ^xinitrd); do find $R/tmp/$i -name "$m.ko*" | wc -l | tr '\n' ' '; grep -hE "/$m\.ko" $R/usr/lib/modules/*t2*/modules.builtin | wc -l | tr '\n' ' '; done; echo; done
