L=/var/log/installer/subiquity-server-debug.log
for i in $(seq 570); do grep -q "finish: subiquity/Install/install: " $L && { echo FINISHED at $(cut -d. -f1 /proc/uptime)s; break; }; ls /var/crash/*.crash >/dev/null 2>&1 && { echo CRASH; break; }; grep -q "finish: subiquity/Install/install.*FAIL" $L && { echo FAILED; break; }; sleep 1; done
sleep 5; grep "FAIL" $L | tail -5 | cut -c1-250; tail -2 $L | cut -c1-200; ls /target/lib/modules; chroot /target dkms status; tail -5 /var/log/installer/curtin-install.log | cut -c1-200; head -c 64M /dev/nvme0n1p2 | sha256sum; sync
