uname -r; cat /proc/cmdline | cut -c1-200; systemctl is-system-running; systemctl --failed --no-legend
modprobe apple-bce && lsmod | grep -E "^apple_bce"; modinfo -F filename bcm5974; head -c 64M /dev/nvme0n1p2 | sha256sum; ls /boot/efi/EFI; cat /boot/efi/EFI/APPLE/marker
systemctl is-enabled flatpak-update.timer get-apple-firmware; df -h / | tail -1; free -m | head -2; ls /etc/apt/sources.list.d; loginctl list-sessions --no-legend
