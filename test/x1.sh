# new.iso: "i" goes to the installer, "l" checks the live system then shuts down
cd /vm; for n in i l; do kill $(cat $n.pid 2>/dev/null) 2>/dev/null; done; sleep 1; rm -f i.* l.*
for n in i l; do qemu-img create -q -f qcow2 -b /o/iso/new.iso -F raw $n.st.qcow2 62026416128; done; qemu-img create -q -f qcow2 i.disk 60G
python3 vmq.py start i --iso /vm/i.st.qcow2 --disk /vm/i.disk --mac --offline --mem 4096 --cpus 6
python3 vmq.py start l --iso /vm/l.st.qcow2 --mac --offline --mem 3072 --cpus 4; sleep 10; python3 vmq.py key i ret; python3 vmq.py key l ret; sleep 40
python3 vmq.py run l 'for i in $(seq 40); do pgrep gnome-shell >/dev/null && break; sleep 1; done; echo "LIVE up $(uname -r)"; ls /usr/lib/firmware/brcm/*hawaii* | wc -l; systemctl --failed --no-legend; dpkg -s kdump-tools 2>&1 | grep Status; ls /etc/udev/rules.d/89* /usr/lib/x86_64-linux-gnu/dri/iHD_drv_video.so; udevadm verify --no-style /etc/udev/rules.d/89-t2-dsp-t2bce.rules | tail -3; powerprofilesctl get; systemctl is-enabled casper.service' 50
bash /src/test/n2.sh
N=c:1035,717; bash vi.sh j p:1 $N s:3 p:2 2>&1 | grep -v font; cd /tmp; convert 1.png 2.png -resize 700x +append /src/test/shots/j.png
