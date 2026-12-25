# $1 = name, $2 = keep|mask : start stick, optionally mask casper.service, power off, watch
n=$1; cd /vm; rm -f $n.*; qemu-img create -q -f qcow2 -b /o/iso/ubuntu-26.10-t2-stonking.iso -F raw $n.st.qcow2 62026416128
python3 vmq.py start $n --iso /vm/$n.st.qcow2 --mac --mem 3072 --cpus 4 >/dev/null; sleep 10; python3 vmq.py key $n ret; sleep 22
[ $2 = mask ] && M='systemctl mask --runtime casper.service;' || M=
python3 vmq.py run $n "for i in \$(seq 40); do pgrep gnome-shell >/dev/null && break; sleep 1; done; $M dmesg -n 7; (sleep 1; systemctl poweroff) >/dev/null 2>&1 &" 50
for t in $(seq 25); do sleep 1; kill -0 $(cat $n.pid 2>/dev/null) 2>/dev/null || { echo "$n $2: POWERED OFF after ${t}s"; exit; }; done
echo "$n $2: STILL ON after 25s"; python3 vmq.py shot $n /src/test/shots/$n.png; kill $(cat $n.pid)
