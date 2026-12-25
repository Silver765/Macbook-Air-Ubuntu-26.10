L=/var/log/installer
for i in $(seq 100); do pgrep -f "curtin curthooks" >/dev/null || { sleep 3; pgrep -f "curtin curthooks" >/dev/null || break; }; sleep 1; done; pgrep -f "curtin curthooks" >/dev/null && echo STILL-RUNNING
ls /target/lib/modules /target/boot; for k in /target/lib/modules/*; do echo "$k: $(ls $k/updates/dkms 2>/dev/null | tr '\n' ' ')"; done
chroot /target dkms status; grep -iE "dkms|error|fail|try '--help'" -B1 $L/curtin-install.log | cut -c1-220 | tail -50
grep -n "linux-" $L/curtin-install.log | grep -E "Get:|Remv|Removing|Setting up" | cut -c1-160 | tail -12; tail -2 $L/subiquity-server-debug.log | cut -c1-250
