# installed disk only: check fixes, then hidden menu + Esc
cd /vm; kill $(cat i.pid 2>/dev/null) 2>/dev/null; sleep 1
python3 vmq.py start i --disk /vm/i.disk --mac --offline --mem 4096 --cpus 6
for t in 1 2 3 4 5 6 7 8; do sleep 1; python3 vmq.py shot i /tmp/b$t.png; done; sleep 28
python3 vmq.py run i 'for i in $(seq 25); do pgrep gnome-shell >/dev/null && break; sleep 1; done; echo "INSTALLED up $(uname -r)"; cat /proc/cmdline; ls /usr/lib/firmware/brcm/*hawaii* | wc -l; dpkg -s kdump-tools linux-crashdump 2>&1 | grep -E "Status|not inst"; ls /etc/default/grub.d /etc/udev/rules.d/89* /usr/lib/systemd/system-sleep/kbd*; grep -E "timeout" /boot/grub/grub.cfg; grep -c menuentry /boot/grub/grub.cfg; systemctl --failed --no-legend; free -m | sed -n 2p; powerprofilesctl get; dpkg --audit; (sleep 1; systemctl poweroff) >/dev/null 2>&1 &' 40
for t in $(seq 30); do sleep 1; kill -0 $(cat i.pid 2>/dev/null) 2>/dev/null || { echo "installed off after ${t}s"; break; }; done
python3 vmq.py start i --disk /vm/i.disk --mac --offline --mem 4096 --cpus 6; for t in $(seq 12); do python3 vmq.py key i esc; sleep .5; [ $((t%3)) = 0 ] && python3 vmq.py shot i /tmp/e$t.png; done; sleep 6; python3 vmq.py shot i /tmp/e15.png
cd /tmp; convert \( b2.png b4.png b6.png b8.png -resize 480x +append \) \( e3.png e6.png e12.png e15.png -resize 480x +append \) -append /src/test/shots/esc.png
