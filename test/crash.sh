# start both kernels, reset one early and one later, then read the recorder from the stick
cd /vm; rm -f a.* b.*
for n in a b; do qemu-img create -q -f qcow2 -b /o/iso/new.iso -F raw $n.st.qcow2 62026416128; python3 vmq.py start $n --iso /vm/$n.st.qcow2 --mac --mem 3500 --cpus 4; done
sleep 12; python3 vmq.py key a ret; python3 vmq.py key b down ret
wt(){ for i in $(seq 200); do qemu-img map -U --output=json $1.st.qcow2 >/dev/null 2>&1; sleep .5; [ $(($(date +%s)-T)) -ge $2 ] && break; done; kill -9 $(cat $1.pid); echo "$1 power cut after $(($(date +%s)-T))s"; }
T=$(date +%s); wt a 26 & wt b 45 & wait
for n in a b; do
 qemu-img convert -O raw -S 4k $n.st.qcow2 $n.raw; L=$(losetup -fP --show $n.raw); O=$(sfdisk -l -o Start $n.raw | tail -1 | tr -d ' '); losetup -d $L
 mkdir -p mnt; mount -o loop,offset=$((O*512)) $n.raw mnt; echo "=== $n"; find mnt -type f | head -8
 for f in $(find mnt -name bootrec.log); do tr -d '\0' <$f > $n.log; done; umount mnt; rm -f $n.raw
 wc $n.log; grep -c "module " $n.log; grep -m1 "Linux version" $n.log | cut -c1-90; grep -oE "systemd\[1\]: (systemd [0-9]+|Hostname).*" $n.log | head -2 | cut -c1-70; tail -6 $n.log | cut -c1-150
done
