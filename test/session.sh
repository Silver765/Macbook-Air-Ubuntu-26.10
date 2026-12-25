systemctl is-system-running; cat /etc/sddm.conf; journalctl -b -u sddm --no-pager -o cat | tail -12
echo "-- user procs"; ps -u live -o pid,etime,args | cut -c1-110
echo "-- xsession"; tail -25 /home/live/.local/share/sddm/xorg-session.log /home/live/.xsession-errors 2>/dev/null
ls -la /home/live; systemd-analyze blame | head -6
