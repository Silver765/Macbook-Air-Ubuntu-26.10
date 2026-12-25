cd /vm; python3 vmq.py run i @st10.sh 40; python3 vmq.py run i 'sha256sum /usr/lib/firmware/brcm/*hawaii.bin; systemctl is-enabled get-apple-firmware; modprobe brcmfmac && echo wifi driver loads; (sleep 1; systemctl poweroff) >/dev/null 2>&1 &' 15
for t in $(seq 30); do sleep 1; kill -0 $(cat i.pid 2>/dev/null) 2>/dev/null || { echo "installed copy powered off after ${t}s"; break; }; done
kill $(cat i.pid 2>/dev/null) 2>/dev/null; rm -f i.st.qcow2 i.disk i.vars; qemu-img create -q -f qcow2 -b /o/iso/new.iso -F raw i.st.qcow2 62026416128; qemu-img create -q -f qcow2 i.disk 60G
python3 vmq.py start i --iso /vm/i.st.qcow2 --disk /vm/i.disk --mac --offline --mem 4096 --cpus 6; sleep 10; python3 vmq.py key i ret
