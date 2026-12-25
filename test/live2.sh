for i in $(seq 50); do pgrep gnome-shell >/dev/null && break; sleep 1; done; sleep 12
uname -r; systemctl --failed --no-legend; lsmod | grep -cE "^apple_bce|^apfs"; flatpak list --columns=application,version; systemctl is-enabled flatpak-update.timer; free -m | head -2; ip -br a
U=$(id -un 1000); echo user $U; ls /run/user/1000 | head -20
