# everything except minimal.squashfs
set -e
I=/w/iso; rm -rf $I; mkdir -p $I; cd /m; find . -path ./casper/minimal.squashfs -prune -o -path ./md5sum.txt -prune -o -path ./boot.catalog -prune -o -print0 | cpio -0pdm --quiet $I; chmod -R u+w $I
K=/w/root/boot; cp $K/vmlinuz-7.4.0-1-t2-stonking $I/casper/vmlinuz; cp $K/vmlinuz-6.18.71-1-t2-stonking $I/casper/vmlinuz-lts
cp /w/initrd $I/casper/initrd; cp /w/initrd-lts $I/casper/initrd-lts; chmod 644 $I/casper/vmlinuz* $I/casper/initrd*
rm -f $I/.disk/casper-uuid-generic; for o in initrd initrd-lts; do awk 'length==36' <(cat /w/$o.uuid) > $I/.disk/casper-uuid-t2$([ $o = initrd ] || echo -lts); done
chroot /w/root dpkg-query -W --showformat='${Package}\t${Version}\n' > $I/casper/minimal.manifest
S=$(du -sx --block-size=1 /w/root | cut -f1); echo -n $S > $I/casper/minimal.size; sed -i "s/^  size: .*/  size: $S/" $I/casper/install-sources.yaml
python3 - <<'P'
E="intel_iommu=on iommu=pt pm_async=off"
def e(t,k='',pre=''): return f'''menuentry "{t}" {{
    set gfxpayload=keep
    linux  /casper/vmlinuz{k} loglevel=7 {pre+" " if pre else ""}--- {E}
    initrd /casper/initrd{k}
}}
'''
p='/w/iso/boot/grub/grub.cfg'; s=open(p).read(); i=s.index('menuentry "Try or Install'); j=s.index('grub_platform',i)
b='t2bce_core,t2bce_dma,t2bce_vhci,t2bce_audio,t2bce_ave'
m=e('Try or Install Ubuntu')+e('Ubuntu - older Mac kernel','-lts')+e('Ubuntu - without Mac sound','','modprobe.blacklist=t2bce_audio')+e('Ubuntu - without Mac keyboard, trackpad and sound (needs USB keyboard and mouse)','',f'modprobe.blacklist={b} systemd.mask=get-apple-firmware.service')+e('Ubuntu (safe graphics)','','nomodeset')
open(p,'w').write(s[:i]+m+s[j:])
P
cat $I/boot/grub/grub.cfg; cat $I/casper/install-sources.yaml | tail -5; ls -la $I/casper $I/.disk; ls $I
