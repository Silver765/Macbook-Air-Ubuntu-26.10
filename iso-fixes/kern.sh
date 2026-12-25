set -e
umount -Rl /w/ovm 2>/dev/null || true; rm -rf /w/up /w/wk
R=/w/root; mkdir -p $R/tmp/d; cp /w/debs/linux-*7.4.0* /w/debs/linux-image-6.18* $R/tmp/d/
for d in dev proc sys; do mount --rbind /$d $R/$d; mount --make-rslave $R/$d; done
ls -la $R/etc/resolv.conf; mkdir -p $R/run/systemd/resolve; cp /etc/resolv.conf $R/run/systemd/resolve/stub-resolv.conf
chroot $R bash -c 'export DEBIAN_FRONTEND=noninteractive; cd /tmp/d; apt-get install -y --no-install-recommends ./*.deb' > /w/kern.log 2>&1 && echo "apt ok" || { tail -20 /w/kern.log; F=1; }
for d in dev proc sys; do umount -Rl $R/$d; done; rm -rf $R/tmp/d $R/run/systemd/resolve; chroot $R apt-get clean
grep -iE "error|warn|fail|Removing|Unpacking|Setting up|Found linux" /w/kern.log | cut -c1-140 | tail -40
chroot $R dpkg -l | grep -E "linux-(t2|image|headers)" | awk '{print $1,$2,$3}'; chroot $R dpkg --audit
ls -la $R/boot; ls $R/usr/lib/modules $R/var/lib/dkms $R/usr/src; ls $R/etc/modprobe.d/18069.conf
[ -z "${F:-}" ] || exit 1
find $R/usr/lib/modules -name "apple-bce*"; grep -E "^menuentry|submenu" $R/boot/grub/grub.cfg | cut -c1-90
