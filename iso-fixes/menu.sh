set -e
cp /m/boot/grub/grub.cfg /w/iso/boot/grub/grub.cfg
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
nk=f'{E} modprobe.blacklist={b} systemd.mask=get-apple-firmware.service pci=noaer'
m=e('Try or Install Ubuntu')+e('Ubuntu - older Mac kernel','-lts')+e('Ubuntu - without Mac sound').replace(E,E+' modprobe.blacklist=t2bce_audio')+e('Ubuntu - without Mac keyboard, trackpad and sound (needs USB keyboard and mouse)').replace(E,nk)+e('Ubuntu - test only, without internal disk and Thunderbolt','','module_blacklist=nvme,thunderbolt pci=noaer')+e('Ubuntu (safe graphics)','','nomodeset')
open(p,'w').write(s[:i]+m+s[j:])
y='/w/iso/casper/install-sources.yaml'; t=open(y).read(); open(y,'w').write(t.replace('default: linux-generic-hwe-26.04','default: linux-image-7.4.0-1-t2-stonking'))
P
chroot /w/root dpkg-query -W --showformat='${Package}\t${Version}\n' > /w/iso/casper/minimal.manifest
cat /w/iso/boot/grub/grub.cfg /w/iso/casper/install-sources.yaml
