# Two VMs from the new ISO: "i" (offline, empty disk, will be installed) and "l" (live check + shutdown)
cd /vm; rm -f i.* l.* i.disk; ISO=/o/iso/new.iso
for n in i l; do qemu-img create -q -f qcow2 -b $ISO -F raw $n.st.qcow2 62026416128; done; qemu-img create -q -f qcow2 i.disk 60G
python3 vmq.py start i --iso /vm/i.st.qcow2 --disk /vm/i.disk --mac --offline --mem 4096 --cpus 6
python3 vmq.py start l --iso /vm/l.st.qcow2 --mac --offline --mem 3072 --cpus 4; sleep 10; python3 vmq.py key i ret; python3 vmq.py key l ret; sleep 20
cat > lc.sh <<'G'
for i in $(seq 40); do pgrep gnome-shell >/dev/null && break; sleep 1; done; echo "up $(cut -d. -f1 /proc/uptime)s $(uname -r)"
cd /usr/lib/firmware/brcm; ls -l *hawaii*; sha256sum *hawaii.bin; systemctl is-enabled casper.service get-apple-firmware.service; systemctl --failed --no-legend; dmesg | grep -iE "BUG:|oops|panic" | head -3
modprobe -v brcmfmac && lsmod | grep -E "^brcmfmac"
G
python3 vmq.py run l @lc.sh 60; python3 vmq.py shot i /src/test/shots/i.png
