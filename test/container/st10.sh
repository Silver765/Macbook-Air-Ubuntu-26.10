for i in $(seq 60); do pgrep -f gdm-greeter\|gnome-shell >/dev/null && break; sleep 1; done; sleep 15
echo "up $(cut -d. -f1 /proc/uptime)s kernel $(uname -r)"; cat /proc/cmdline; cat /run/casper-md5check.json 2>/dev/null; echo
findmnt -no SOURCE,FSTYPE /; findmnt | grep -E "cdrom|writable|squash" | head; systemctl --failed --no-legend
pgrep -a gnome-shell | head -2; lsmod | grep -E "t2bce|apple" ; for m in t2bce_core t2bce_audio bcm5974 apfs brcmfmac i915; do modprobe -n -v $m | tail -1; done
ls /var/log/journal | head; dmesg | grep -iE "BUG|oops|panic|call trace" | head; dpkg -l linux-t2 | tail -1; dkms status 2>&1 | head -3
