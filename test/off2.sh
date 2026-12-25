cd /vm; python3 vmq.py run s 'cat /sbin/casper-stop; (sleep 1; systemctl poweroff) >/dev/null 2>&1 &' 15
for t in 8 16 24 40; do sleep 8; [ $t = 40 ] && sleep 8; kill -0 $(cat s.pid) 2>/dev/null || { echo "powered off by $t s"; break; }; python3 vmq.py shot s /tmp/o$t.png && echo "still on at $t"; done
cd /tmp; convert $(ls o*.png | sort -V) -resize 900x -append /src/test/shots/off.png
