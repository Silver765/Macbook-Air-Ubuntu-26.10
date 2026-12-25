D=/dev/nvme0n1; printf 'label: gpt\nsize=200M,type=U,name="EFI System Partition"\nsize=12G,type=7C3457EF-0000-11AA-AA11-00306543ECAC,name="macOS"\ntype=EBD0A0A2-B9E5-4433-87C0-68B6B72699C7,name="Linux"\n' | sfdisk -q $D; udevadm settle
mkfs.vfat -F32 -n EFI ${D}p1 >/dev/null; mkdir -p /e; mount ${D}p1 /e; mkdir -p /e/EFI/APPLE; echo keepme >/e/EFI/APPLE/marker; umount /e
head -c 64M /dev/urandom >${D}p2; sync; head -c 64M ${D}p2 | sha256sum; mkfs.exfat -L Linux ${D}p3 | tail -1; blkid ${D}p1 -s UUID -o value; lsblk -o NAME,SIZE,FSTYPE,PARTLABEL $D
