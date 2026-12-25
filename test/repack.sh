#!/bin/bash
# Gives the already built ISO the boot layout from 02_create_iso.sh, keeping its files.
set -euo pipefail
O=/o/iso/ubuntu-26.10-t2-stonking.iso; N=/o/iso/new.iso
mkdir -p /m /t; mount -o loop,ro $O /m
cp /m/EFI/efiboot.img /t/efi.img
grep -vE ' \./(EFI/efiboot\.img|boot/grub/i386-pc/eltorito\.img|boot\.catalog|md5sum\.txt)$' /m/md5sum.txt >/t/md5sum.txt
diff /m/md5sum.txt /t/md5sum.txt || true
sed -n '/^xorriso/,/^rm/p' /o/T2-Ubuntu/02_create_iso.sh | sed '$d' >/t/x.sh
sed -i -e 's#"${ISO_WORK_DIR}"#-m efiboot.img -m boot.catalog -m md5sum.txt -graft-points /=/m /md5sum.txt=/t/md5sum.txt#' /t/x.sh
FLAVOUR=ubuntu EFI_IMG=/t/efi.img ISO_IMAGE_OUTPUT=$N bash -eu /t/x.sh 2>&1 | grep -vE '% done' | tail -15
fdisk -l $N; xorriso -indev $N -report_el_torito plain 2>&1 | grep -E 'boot img|platform'
mkdir -p /n; mount -o loop,ro $N /n
echo "file list differences:"; diff <(cd /m; find . -printf '%p %y %l %s\n' | grep -v '^\./\?\S* d ' | sort) <(cd /n; find . -printf '%p %y %l %s\n' | grep -v '^\./\?\S* d ' | sort) || true
echo REPACK OK
