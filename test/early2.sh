cd /vm; rm -f e.*; qemu-img create -q -f qcow2 -b /o/iso/new.iso -F raw e.st.qcow2 62026416128
python3 vmq.py start e --iso /vm/e.st.qcow2 --mac --mem 3000 --cpus 4; sleep 12; python3 vmq.py key e ret
for t in $(seq 150); do rm -f e.r; qemu-img dd -U -f qcow2 -O raw bs=512 skip=15096068 count=$((15096068+32768)) if=e.st.qcow2 of=e.r 2>/dev/null; python3 -I /src/test/readrec.py e.r > e.rec 2>/dev/null; grep -q "##### start 1" e.rec && { echo "seen on poll $t"; break; }; sleep .1; done
kill -9 $(cat e.pid); rm -f e.r; bash /src/test/rec.sh e; echo "first and last heartbeat:"; grep -oE "^@[0-9.]+ alive" e.rec | sed -n '1p;$p'
