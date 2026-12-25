# start stick, normal startup, then "$1" (poweroff|reboot)
cd /vm; n=$2; rm -f $n.*; qemu-img create -q -f qcow2 -b /o/iso/new.iso -F raw $n.st.qcow2 62026416128
python3 vmq.py start $n --iso /vm/$n.st.qcow2 --mac --offline --mem 3072 --cpus 5; sleep 10; python3 vmq.py key $n ret; sleep 50
python3 vmq.py run $n "for i in \$(seq 40); do systemctl is-active -q snapd.seeded && pgrep -f ubuntu_bootstrap >/dev/null && break; sleep 1; done; sleep 5; systemctl show -P DefaultTimeoutStopUSec; systemctl --failed --no-legend; (sleep 1; systemctl poweroff) >/dev/null 2>&1 &" 50
for t in $(seq 40); do sleep 1; kill -0 $(cat $n.pid 2>/dev/null) 2>/dev/null || { echo "$n POWERED OFF after ${t}s"; exit; }; done; echo "$n STILL ON"
