cat >/tmp/r.sh <<'R'
export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
eval "$(systemctl --user show-environment | grep -E '^(DISPLAY|WAYLAND_DISPLAY|XAUTHORITY)=' | sed 's/^/export /')"
M=$(gdctl show 2>/dev/null | grep -oE 'Monitor [A-Za-z0-9-]+' | head -1 | cut -d' ' -f2); echo "monitor $M"
gdctl set --logical-monitor --primary --scale 2 --monitor "$M" 2>&1 | tail -2
sleep 3; pkill -f ubuntu_bootstrap.*try 2>/dev/null
nohup flatpak run app.openbubbles.OpenBubbles >/tmp/ob.log 2>&1 &
sleep 30; pgrep -af -i openbubbles | head -4 | cut -c1-150; ps -eo rss,comm --sort=-rss | grep -iE 'openbub|java' | head -3; tail -15 /tmp/ob.log | cut -c1-250
R
chmod 755 /tmp/r.sh; sudo -u ubuntu bash /tmp/r.sh
