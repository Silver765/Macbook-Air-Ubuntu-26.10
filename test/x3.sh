# hidden menu: one Esc at different moments (e1-e4), and leaving the grub> prompt with "normal" (current VM i)
cd /vm; python3 vmq.py type i normal; python3 vmq.py key i ret; sleep 1.2; python3 vmq.py key i esc; sleep 2; python3 vmq.py shot i /tmp/n.png; kill $(cat i.pid); sleep 1
one(){ n=e$1; rm -f $n.*; qemu-img create -q -f qcow2 -b /vm/i.disk -F qcow2 $n.d.qcow2; cp i.vars $n.vars
 python3 vmq.py start $n --disk /vm/$n.d.qcow2 --mac --offline --mem 1800 --cpus 2 >/dev/null; sleep $2; python3 vmq.py shot $n /tmp/$n.a.png; python3 vmq.py key $n esc; sleep 4; python3 vmq.py shot $n /tmp/$n.png; kill $(cat $n.pid); }
one 1 2 & one 2 2.8 & one 3 3.6 & one 4 4.4 & wait
cd /tmp; convert \( e1.a.png e2.a.png e3.a.png e4.a.png -resize 480x +append \) \( e1.png e2.png e3.png e4.png -resize 480x +append \) \( n.png -resize 480x \) -append /src/test/shots/esc.png; rm -f /vm/e[1-4].*
