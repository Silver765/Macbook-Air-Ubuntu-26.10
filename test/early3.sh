cd /vm; rm -f e.*; cp /o/iso/new.iso e.raw; truncate -s 62026416128 e.raw
sed "s/format=qcow2','-device','usb-storage/format=raw','-device','usb-storage/" vmq.py > vmr.py
python3 vmr.py start e --iso /vm/e.raw --mac --mem 3000 --cpus 4; sleep 12; python3 vmr.py key e ret
python3 -I - <<'P'
import time,os,signal
f=open('/vm/e.raw','rb',buffering=0); a=15096068*512+(1<<20); t=time.time()
while time.time()-t<60:
    f.seek(a)
    if f.read(8).startswith(b'T2REC'): print('slot appeared %.1fs after the menu'%(time.time()-t)); break
    time.sleep(.02)
time.sleep(.5); os.kill(int(open('/vm/e.pid').read()),signal.SIGKILL)
P
python3 -I /src/test/readrec.py e.raw $((15096068*512)) > e.rec; grep -E "MAGIC|magic|####" e.rec; grep -oE "^@[0-9.]+ alive" e.rec | sed -n '1p;$p'; grep -cE "module overlay|systemd\[1\]" e.rec; rm -f e.raw
