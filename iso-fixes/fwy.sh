losetup -D 2>/dev/null; cd /w/fw
{ echo 'verbose='; sed -n '/^rename_firmware () {/,/^EOF$/p' gaf.sh; echo '}'; echo 'rename_firmware "$1" "$2"'; } > rn.sh
sed -n "$(grep -n '^EOF$' gaf.sh | head -1 | cut -d: -f1),+3p" gaf.sh
bash rn.sh "x/macOS Base System/usr/share/firmware" /w/fw/r.tar 2>&1 | tail -3; rm -rf out; mkdir out; tar -xf r.tar -C out; find out -name '*4355c1*hawaii*' | xargs sha256sum
cat > want <<'W'
54c19222552b12ec0f40a55fabd61e8014713b80ec6044af4dfcb7f11b9e1469  bin
128b177a8319d70c1c3c5d34062327ab1184cdc5b124a53ab91424e46b7acd46  clm_blob
3eb4a0fa0bf09d4f7d35464ff4971343c49b7241d4b0ac1acd0a8c0af8daea86  txcap_blob
W
while read h e; do f=$(find out -name "brcmfmac4355c1-pcie.apple,hawaii.$e"); [ "$(sha256sum < "$f" | cut -c1-64)" = $h ] && echo "$e MATCH" || echo "$e DIFFERENT"; done < want
