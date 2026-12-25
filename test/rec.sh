cd /vm; for n in "$@"; do rm -f $n.r; qemu-img dd -U -f qcow2 -O raw bs=512 skip=15096068 count=$((15096068+32768)) if=$n.st.qcow2 of=$n.r || qemu-img dd -U -f qcow2 -O raw bs=512 skip=15096068 count=32768 if=$n.st.qcow2 of=$n.r; ls -l $n.r | awk '{print $5}'
python3 -I /src/test/readrec.py $n.r > $n.rec; echo "=== $n"
grep -E "magic|MAGIC|#####" $n.rec; grep -oE "^@.*module (usb_storage|nvme|overlay|thunderbolt)$|EXT4-fs.*mounted|systemd\[1\]: Hostname.*|Command line.*" $n.rec | cut -c1-230; tail -1 $n.rec; done
