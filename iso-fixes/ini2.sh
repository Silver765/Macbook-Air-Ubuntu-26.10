set -e
python3 /vm/vmq.py stop a || true; python3 /vm/vmq.py stop b || true
which gcc >/dev/null || DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends gcc libc6-dev >/dev/null 2>&1
gcc -O2 -Wall -Wextra -static -o /w/bootrec /o/T2-Ubuntu/bootrec/bootrec.c; strip /w/bootrec; ls -l /w/bootrec
bash /src/test/ov.sh up; R=/w/ovm; cp /w/bootrec $R/usr/local/bin/bootrec
printf '#!/bin/sh -e\n[ "$1" = prereqs ] && exit 0\n. /usr/share/initramfs-tools/hook-functions\ncopy_exec /usr/local/bin/bootrec /bin\n' > $R/etc/initramfs-tools/hooks/bootrec
mkdir -p $R/etc/initramfs-tools/scripts/init-premount
printf '#!/bin/sh\n[ "$1" = prereqs ] && exit 0\n/bin/bootrec || true\nexit 0\n' > $R/etc/initramfs-tools/scripts/init-premount/bootrec
chmod 755 $R/etc/initramfs-tools/hooks/bootrec $R/etc/initramfs-tools/scripts/init-premount/bootrec
mk(){ chroot $R env CASPER_GENERATE_UUID=1 mkinitramfs -o /tmp/$2 $1 > /w/$2.log 2>&1; cp $R/tmp/$2 /w/$2
 chroot $R bash -c "rm -rf /tmp/x$2; unmkinitramfs /tmp/$2 /tmp/x$2"; cat $(find $R/tmp/x$2 -path "*conf/uuid.conf") > /w/$2.uuid; echo "$2 $(cat /w/$2.uuid) $(find $R/tmp/x$2 -name bootrec | wc -l) mods $(find $R/tmp/x$2 -name '*.ko*' | wc -l)"; }
mk 7.4.0-1-t2-stonking initrd & mk 6.18.71-1-t2-stonking initrd-lts & wait
bash /src/test/ov.sh down; rm -rf /w/up /w/wk
I=/w/iso; cp /w/initrd /w/initrd-lts $I/casper/; chmod 644 $I/casper/initrd*; cp /w/initrd.uuid $I/.disk/casper-uuid-t2; cp /w/initrd-lts.uuid $I/.disk/casper-uuid-t2-lts; cat $I/.disk/casper-uuid*
