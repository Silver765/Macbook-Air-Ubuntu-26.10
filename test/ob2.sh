cat >/tmp/r.sh <<'R'
export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
eval "$(systemctl --user show-environment | grep -E '^(DISPLAY|WAYLAND_DISPLAY|XAUTHORITY)=' | sed 's/^/export /')"
pkill -f gnome-initial-setup; nohup gtk-launch app.openbubbles.OpenBubbles >/tmp/ob.log 2>&1 &
sleep 28; pgrep -af bin/OpenBubbles | head -2 | cut -c1-120
R
chmod 755 /tmp/r.sh; sudo -u tester bash /tmp/r.sh
systemd-run --unit=upg -p Type=oneshot --no-block --setenv=DEBIAN_FRONTEND=noninteractive bash -c 'apt-get -y -o Dpkg::Options::=--force-confold dist-upgrade >/var/log/upg.log 2>&1; echo "exit $?" >>/var/log/upg.log'
