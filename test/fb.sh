cd /vm; cp i.vars i2.vars; rm -f j.* h.*
# j: startup settings as left by the first attempt; h: clean settings, helper replaced by GRUB itself
for n in j h; do qemu-img create -q -f qcow2 -b /vm/i.hd.qcow2 -F qcow2 $n.hd.qcow2; done; cp i2.vars j.vars
modprobe nbd 2>/dev/null
cp esp.img esp2.img; mkdir -p esp; mount -o loop,offset=1048576 esp2.img esp; rm esp/EFI/BOOT/fbx64.efi; cp esp/EFI/ubuntu/grubx64.efi esp/EFI/BOOT/grubx64.efi; ls esp/EFI/BOOT; umount esp
qemu-img dd -f raw -O raw bs=1M count=1200 if=esp2.img of=esp3.img; qemu-io -f qcow2 -c "write -q -s /vm/esp3.img 0 1258291200" h.hd.qcow2 || echo writefail
for n in j h; do python3 vmq.py start $n --disk /vm/$n.hd.qcow2 --mac --offline --mem 3500 --cpus 4; done; sleep 9; python3 vmq.py shot j /tmp/1.png; python3 vmq.py shot h /tmp/2.png; sleep 40; python3 vmq.py shot j /tmp/3.png; python3 vmq.py shot h /tmp/4.png
cd /tmp; convert 1.png 2.png -resize 800x +append r1.png; convert 3.png 4.png -resize 800x +append r2.png; convert r1.png r2.png -append /src/test/shots/fb.png
