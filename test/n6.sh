cd /vm; rm -f i.*; qemu-img create -q -f qcow2 -b /o/iso/new.iso -F raw i.st.qcow2 62026416128; qemu-img create -q -f qcow2 i.disk 60G; ls -l i.disk
python3 vmq.py start i --iso /vm/i.st.qcow2 --disk /vm/i.disk --mac --offline --mem 4096 --cpus 6; sleep 10; python3 vmq.py key i ret; sleep 72
N=c:1035,717; bash vi.sh j p:1 $N s:4 p:2 2>&1 | grep -v font; cd /tmp; convert 1.png 2.png -resize 700x +append /src/test/shots/j.png
