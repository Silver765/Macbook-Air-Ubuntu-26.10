v=$1; mkdir -p /w/fw/$v; cd /w/fw/$v; python3 -I ../f.py -s $v 2>&1 | tr "\r" "\n" | tail -1 | cut -c1-150
dmg2img -s BaseSystem.dmg fw.img; 7z x -y -ox fw.img '*/usr/share/firmware/*' >7z.log 2>&1
S=$(find x -type d -path '*usr/share/firmware' | head -1); bash ../rn.sh "$S" $PWD/r.tar 2>&1 | tail -2; mkdir -p out; tar -xf r.tar -C out
while read h e; do f="out/brcmfmac4355c1-pcie.apple,hawaii.$e"; [ "$(sha256sum < "$f" | cut -c1-64)" = $h ] && echo "$v $e MATCH" || echo "$v $e DIFFERENT"; done < ../want
strings "out/brcmfmac4355c1-pcie.apple,hawaii.bin" | tail -1; rm -f fw.img
