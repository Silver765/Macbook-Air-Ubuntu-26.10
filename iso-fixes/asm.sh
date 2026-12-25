set -euo pipefail
I=/w/iso; O=/o/iso/ubuntu-26.10-t2-stonking.iso; N=/o/iso/new.iso
S=17000000000; echo -n $S >$I/casper/minimal.size; sed -i "s/^  size: .*/  size: $S/" $I/casper/install-sources.yaml
ln -f /w/minimal.squashfs $I/casper/minimal.squashfs
read ST SZ < <(sfdisk -d $O | sed -nE 's/.*iso2 : start= *([0-9]+), size= *([0-9]+), type=C12A7328.*/\1 \2/p'); echo "EFI part $ST $SZ"; [ "$SZ" = 20480 ]
dd if=$O of=/w/efi.img bs=512 skip=$ST count=$SZ status=none; mdir -i /w/efi.img ::/EFI/boot
rm -f $I/md5sum.txt; (cd $I; find . -type f ! -name md5sum.txt ! -path ./boot/grub/i386-pc/eltorito.img -print0 | xargs -0 -P8 -n20 md5sum > /w/md5sum.txt; sort -k2 /w/md5sum.txt > md5sum.txt; wc -l md5sum.txt)
sed -n '/^xorriso/,/^rm/p' /o/T2-Ubuntu/02_create_iso.sh | sed '$d' >/w/x.sh
{ printf 'T2-BOOTREC-AREA-1\n'; head -c 16M /dev/zero; } | head -c 16M > /w/bootrec.img
sed -i 's#^  -appended_part_as_gpt#  -append_partition 3 0fc63daf-8483-4772-8e79-3d69d8477de4 /w/bootrec.img \\\n&#' /w/x.sh; grep -A1 append_part /w/x.sh
rm -f $N; FLAVOUR=ubuntu EFI_IMG=/w/efi.img ISO_IMAGE_OUTPUT=$N ISO_WORK_DIR=$I bash -eu /w/x.sh 2>&1 | grep -v '% done' | tail -4
fdisk -l $N; ls -l $N
