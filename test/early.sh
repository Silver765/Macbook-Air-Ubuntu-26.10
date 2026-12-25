cd /vm; python3 vmq.py stop a; sleep 1; rm -f a.* e.* i.*
for n in e i; do qemu-img create -q -f qcow2 -b /o/iso/new.iso -F raw $n.st.qcow2 62026416128; done; qemu-img create -q -f qcow2 i.hd.qcow2 60G
python3 vmq.py start e --iso /vm/e.st.qcow2 --mac --mem 3000 --cpus 4; python3 vmq.py start i --iso /vm/i.st.qcow2 --disk /vm/i.hd.qcow2 --mac --offline --mem 4096 --cpus 6
sleep 12; python3 vmq.py key e ret; python3 vmq.py key i ret
for t in $(seq 60); do qemu-img dd -U -f qcow2 -O raw bs=512 skip=15096068 count=$((15096068+32768)) if=e.st.qcow2 of=e.r 2>/dev/null; python3 -I /src/test/readrec.py e.r > e.rec; grep -q "##### start 1" e.rec && break; sleep .2; done
kill -9 $(cat e.pid); bash /src/test/rec.sh e; grep -oE "^@[0-9.]+" e.rec | tail -1; grep -c "install-logs\|EXT4-fs" e.rec
