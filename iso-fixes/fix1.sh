set -e
python3 /vm/vmq.py stop i 2>/dev/null || true
R=/w/root; cp $R/usr/lib/modprobe.d/blacklist_linux_7.3.0-9-generic.conf $R/etc/modprobe.d/blacklist-watchdog.conf
for d in dev proc sys; do mount --rbind /$d $R/$d; mount --make-rslave $R/$d; done
chroot $R bash -c 'export DEBIAN_FRONTEND=noninteractive; P=$(dpkg-query -W -f "\${Package}\n" | grep -E "^linux-(image|modules|headers|main-modules|tools)-.*7\.3\.0-9|^linux-(image-|headers-)?generic-hwe-26\.04$|^linux-tools-7\.3\.0-9"); echo $P; apt-get purge -y $P; apt-mark manual linux-t2 linux-image-6.18.71-1-t2-stonking linux-image-7.4.0-1-t2-stonking >/dev/null
sed -i "s/^GRUB_TIMEOUT_STYLE=.*/GRUB_TIMEOUT_STYLE=menu/; s/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=5/" /etc/default/grub; cd /boot; ln -sf vmlinuz-7.4.0-1-t2-stonking vmlinuz; ln -sf initrd.img-7.4.0-1-t2-stonking initrd.img; rm -f vmlinuz.old initrd.img.old; update-grub; apt-get clean' > /w/fix1.log 2>&1 || { tail -15 /w/fix1.log; X=1; }
for d in dev proc sys; do umount -Rl $R/$d; done; [ -z "${X:-}" ]
grep -E "Removing|Purging|newly inst|NEW" /w/fix1.log | cut -c1-120; ls -l $R/boot; ls $R/usr/lib/modules; grep -v "^#" $R/etc/default/grub | grep .; chroot $R dpkg --audit; chroot $R dpkg -l | grep -E "^.[^ ]? +(linux-|dkms|ubuntu-desktop)" | awk '{print $1,$2}'
grep -oE "vmlinuz-[^ ]+" $R/boot/grub/grub.cfg | sort | uniq -c
rm -f /w/sq.log; nohup bash -c 'rm -f /w/iso/casper/minimal.squashfs /w/minimal.squashfs; mksquashfs /w/root /w/minimal.squashfs -comp zstd -Xcompression-level 15 -noappend -no-progress > /w/sq.log 2>&1; echo "rc $?" >> /w/sq.log' >/dev/null 2>&1 &
