cd /w/fw; [ -f fw.img ] || dmg2img -s dl/BaseSystem.dmg fw.img; ls -l fw.img
mkdir -p mnt out; sfdisk -d fw.img 2>/dev/null | tail -3
modprobe hfsplus 2>/dev/null; grep hfs /proc/filesystems
L=$(losetup -fP --show fw.img); sleep 1; ls $L*; P=$(ls $L* | tail -1); mount -o ro -t hfsplus $P mnt && echo mounted || { which 7z || apt-get install -y -qq 7zip >/dev/null 2>&1; 7z x -y -ox fw.img '*/usr/share/firmware/*' >7z.log 2>&1; tail -4 7z.log; ls x; }
S=$(find mnt x -type d -path '*usr/share/firmware' 2>/dev/null | head -1); echo "SRC $S"; ls "$S"; ls "$S/wifi" | head
grep -n 'rename_firmware' gaf.sh | head
