sha=$(head -c 64M /dev/nvme0n1p2 | sha256sum); echo "macOS partition: $sha"; sfdisk -d /dev/nvme0n1 | tail -3 | cut -c1-140; blkid /dev/nvme0n1p1
tail -3 /var/log/installer/subiquity-server-debug.log | cut -c1-200; mount | grep target | head -3
