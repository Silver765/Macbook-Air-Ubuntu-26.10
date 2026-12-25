cat /proc/cmdline; echo "state: $(systemctl is-system-running)"; systemctl --failed --no-legend --plain
free -m | sed -n 2p; swapon --show --noheadings
echo "-- biggest processes"; ps -eo rss,args --sort=-rss | head -12 | cut -c1-100
echo "-- boot"; systemd-analyze | head -2
echo "-- errors"; journalctl -b -p3 --no-pager -o cat | sort | uniq -c | tail -20
for u in wisp-t2-audio wisp-t2-firmware t2fanrd earlyoom; do echo "$u: $(systemctl show -P ActiveState,Result $u | xargs) $(systemctl show -P ExecConditionResult $u)"; done
echo "dpi: $(cat /home/*/.config/wisp-dpi 2>/dev/null)"
