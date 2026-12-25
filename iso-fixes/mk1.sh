set -e
bash /src/test/ov.sh down; rm -rf /w/up /w/wk
rm -f /w/minimal.squashfs
mksquashfs /w/root /w/minimal.squashfs -comp zstd -Xcompression-level 15 -noappend -no-progress > /w/sq.log 2>&1
echo "rc $?" >> /w/sq.log
