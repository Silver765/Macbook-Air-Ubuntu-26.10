# Fixes from daily use on the real Mac: speaker tuning, keyboard light, startup animation, hidden menu, video driver, no kdump
set -euo pipefail
R=/w/root; U=/o/Macbook-Air-Ubuntu-26.10/setup-ubuntu.sh; export DEBIAN_FRONTEND=noninteractive LC_ALL=C
cleanup(){ [ ! -e /w/cdrom.sources ] || mv /w/cdrom.sources $R/etc/apt/sources.list.d/; for m in dev/pts dev sys proc; do ! mountpoint -q $R/$m || umount $R/$m; done; rm -f $R/usr/sbin/policy-rc.d; if [ -e /w/resolv.sav ] || [ -L /w/resolv.sav ]; then rm -f $R/etc/resolv.conf; mv /w/resolv.sav $R/etc/resolv.conf; fi; }
trap cleanup EXIT
mv $R/etc/resolv.conf /w/resolv.sav; cp -L /etc/resolv.conf $R/etc/resolv.conf
mount -t proc proc $R/proc; mount -t sysfs -o ro sysfs $R/sys; mount --bind /dev $R/dev; mount --bind /dev/pts $R/dev/pts
printf '#!/bin/sh\nexit 101\n' > $R/usr/sbin/policy-rc.d; chmod 755 $R/usr/sbin/policy-rc.d
chroot $R dpkg-query -W -f='${Package}\n' | sort > /w/pk.before; ls -l $R/boot > /w/boot.before
mv $R/etc/apt/sources.list.d/cdrom.sources /w/   # the install disc isn't there while building
chroot $R apt-get update -qq
chroot $R apt-get install -y -q --no-upgrade t2-dsp t2fanrd libpipewire-0.3-modules-extra libspa-0.2-modules-extra intel-media-va-driver > /w/mac-apt.log 2>&1 || { tail -20 /w/mac-apt.log; exit 1; }
chroot $R apt-get purge -y -q kdump-tools >> /w/mac-apt.log 2>&1
# same files as setup-ubuntu.sh, taken from it so the two can't differ
grep -oE "ACTION==\"add\", SUBSYSTEM==\"sound\".*t2-8_1\"" $U > $R/etc/udev/rules.d/89-t2-dsp-t2bce.rules
sed -n "/kbd-backlight-upower <<'K'/,/^K\$/p" $U | sed '1d;$d' > $R/usr/lib/systemd/system-sleep/kbd-backlight-upower; chmod 755 $R/usr/lib/systemd/system-sleep/kbd-backlight-upower
sed -n "/60-startup-animation.cfg <<'G'/,/^G\$/p" $U | sed '1d;$d' > $R/etc/default/grub.d/60-startup-animation.cfg
printf '# Press Esc right after turning the Mac on to see the menu\nGRUB_TIMEOUT_STYLE=hidden\nGRUB_TIMEOUT=2\n' > $R/etc/default/grub.d/61-hide-menu.cfg
chroot $R apt-get clean; rm -rf $R/var/lib/apt/lists/*; chroot $R dpkg --audit
chroot $R dpkg-query -W -f='${Package}\n' | sort | diff /w/pk.before - || true; echo "== boot"; ls -l $R/boot | diff /w/boot.before - || true
wc -l $R/etc/udev/rules.d/89-t2* $R/usr/lib/systemd/system-sleep/kbd* $R/etc/default/grub.d/6*; ls $R/etc/default/grub.d
