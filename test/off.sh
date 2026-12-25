cd /vm; rm -f s.*; ISO=/o/iso/ubuntu-26.10-t2-stonking.iso
qemu-img create -q -f qcow2 -b $ISO -F raw s.st.qcow2 62026416128
python3 vmq.py start s --iso /vm/s.st.qcow2 --mac --mem 4096 --cpus 6; sleep 10; python3 vmq.py key s ret; sleep 22
python3 vmq.py run s 'for i in $(seq 40); do pgrep gnome-shell >/dev/null && break; sleep 1; done; cut -d. -f1 /proc/uptime; lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS /dev/sda; cat /etc/fstab; findmnt -no TARGET,SOURCE,FSTYPE / /cdrom /var/log /rofs; losetup -a | head; systemctl --failed --no-legend; dmesg | grep -iE "sda|beyond" | tail; ls /usr/lib/systemd/system-shutdown /run/initramfs 2>&1; systemctl cat casper.service casper-md5check 2>/dev/null | head -40' 55
