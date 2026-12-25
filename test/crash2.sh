cd /vm; rm -f a.* b.*; O=$((15096068*512)); sleep 1
for n in a b; do qemu-img create -q -f qcow2 -b /o/iso/new.iso -F raw $n.st.qcow2 62026416128; python3 vmq.py start $n --iso /vm/$n.st.qcow2 --mac --mem 3500 --cpus 4; done
sleep 12; python3 vmq.py key a ret; python3 vmq.py key b down ret; sleep 9; kill -9 $(cat a.pid); echo "a cut 9s after the menu"
rm -f a.pid; python3 vmq.py start a --iso /vm/a.st.qcow2 --mac --mem 3500 --cpus 4; sleep 12; python3 vmq.py key a down down down down ret; sleep 10; kill -9 $(cat b.pid); echo "b cut 31s after the menu"
for n in a b; do qemu-img convert -U -O raw -S 4k $n.st.qcow2 $n.raw; python3 -I /src/test/readrec.py $n.raw $O > $n.rec; rm -f $n.raw
echo "=== $n"; grep -E "magic|#####" $n.rec; grep -oE "^@.*module (usb_storage|nvme|overlay)$|EXT4-fs.*mounted|systemd\[1\]: Hostname.*|Command line.*" $n.rec | cut -c1-230; tail -2 $n.rec; done
