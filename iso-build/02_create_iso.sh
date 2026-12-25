#!/bin/bash

set -eu -o pipefail
echo >&2 "===]> Info: Getting Kernel version ... "
echo $T2_KERNEL

if [ "$SUBIQUITY" = "no" ]; then
    echo >&2 "===]> Info: Copying Linux vmlinuz and initrd ... "
    cp "$CHROOT_DIR/boot/vmlinuz-$T2_KERNEL" "$ISO_WORK_DIR/casper/vmlinuz"
    cp "$CHROOT_DIR/boot/initrd.img-$T2_KERNEL" "$ISO_WORK_DIR/casper/initrd"
fi

# Update GRUB Configuration in ISO
echo >&2 "===]> Info: Modify existing grub.cfg ..."
if [ "$SUBIQUITY" = "yes" ]; then
    sed -i 's/--- quiet splash/--- quiet splash intel_iommu=on iommu=pt pm_async=off/g' "$ISO_WORK_DIR/boot/grub/grub.cfg"
else
    sed -i 's/--- quiet splash/boot=casper quiet splash intel_iommu=on iommu=pt pm_async=off ---/g' "$ISO_WORK_DIR/boot/grub/grub.cfg"
fi

echo >&2 "===]> Info: Creating EFI image ... "
dd if=/dev/zero of="$ISO_WORK_DIR/EFI/efiboot.img" bs=1M count=10
mkfs.vfat "$ISO_WORK_DIR/EFI/efiboot.img"

mkdir -p /mnt/efiboot
mount "$ISO_WORK_DIR/EFI/efiboot.img" /mnt/efiboot
# Create the EFI/boot directory
mkdir -p /mnt/efiboot/EFI/boot
cp "$ISO_WORK_DIR/EFI/boot/grubx64.efi" /mnt/efiboot/EFI/boot/bootx64.efi
# Clean up EFI temp folders
umount /mnt/efiboot
rmdir /mnt/efiboot
echo >&2 "===]> Info: Generating final ISO ... "
(cd "$ISO_WORK_DIR" && find . -type f ! -name md5sum.txt -print0 | xargs -0 md5sum > md5sum.txt)

# Ensure the output directory exists
mkdir -p "$(dirname "$ISO_IMAGE_OUTPUT")"

# Same layout as Ubuntu's official ISOs. Without the GPT and the appended EFI partition, some Macs do not
# list a USB stick written from the ISO (t2linux/T2-Ubuntu issue 173).
EFI_IMG=$(mktemp)
mv "$ISO_WORK_DIR/EFI/efiboot.img" "$EFI_IMG"
sed -i -e '/ \.\/EFI\/efiboot\.img$/d' -e '/ \.\/boot\/grub\/i386-pc\/eltorito\.img$/d' -e '/ \.\/boot\.catalog$/d' "$ISO_WORK_DIR/md5sum.txt"

xorriso -as mkisofs -r \
  -iso-level 3 \
  -volid "T2-$(echo ${FLAVOUR} | tr '[a-z]' '[A-Z]')" \
  --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
  -partition_offset 16 \
  --mbr-force-bootable \
  -append_partition 2 28732ac11ff8d211ba4b00a0c93ec93b "$EFI_IMG" \
  -appended_part_as_gpt \
  -iso_mbr_part_type a2a0d0ebe5b9334487c068b6b72699c7 \
  -c boot.catalog \
  -b boot/grub/i386-pc/eltorito.img \
  -no-emul-boot -boot-load-size 4 -boot-info-table --grub2-boot-info \
  -eltorito-alt-boot \
  -e --interval:appended_partition_2::: \
  -no-emul-boot \
  -output "${ISO_IMAGE_OUTPUT}" \
  "${ISO_WORK_DIR}"
rm -f "$EFI_IMG"

echo >&2 "===]> Info: Custom ISO creation process complete. Find the ISO at ${ISO_IMAGE_OUTPUT} ..."


