uname -r; cat /proc/cmdline | cut -c1-160; systemctl is-system-running --wait; systemctl --failed --no-legend; dkms status
C=/boot/config-$(uname -r); grep -iE "T2BCE|APPLE_BCE|BCM5974|SENSORS_APPLESMC|HID_APPLE|TOUCHBAR|APFS|BRCMFMAC(=|_PCIE)|HID_MAGICMOUSE|BT_HCIBCM4377" $C
find /lib/modules/$(uname -r) -name "*bce*" -o -name "bcm5974*" -o -name "hid-apple*" -o -name "hid-magicmouse*" -o -name "applesmc*" -o -name "brcmfmac.ko*" | sed 's/.*modules.//'
for m in t2bce_core t2bce_vhci t2bce_audio apple-bce; do modprobe $m 2>/dev/null && echo "$m loads"; done; lsmod | grep -E "bce"
modinfo -F alias t2bce_core apple-bce 2>/dev/null; for k in /lib/modules/*; do echo "$k $(ls $k/updates/dkms 2>/dev/null | tr '\n' ' ')"; done
dpkg --audit | head -3; ls /etc/modprobe.d; grep -rs "bcm5974" /etc/modprobe.d; dpkg -L apple-t2-audio-config | tail -8
pgrep -c gnome-shell; flatpak list --app; head -c 64M /dev/nvme0n1p2 | sha256sum
