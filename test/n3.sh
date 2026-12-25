# reboot into the installed disk only (no stick)
cd /vm; python3 vmq.py run i 'sync; (sleep 1; systemctl poweroff) >/dev/null 2>&1 &' 10; for t in $(seq 40); do sleep 1; kill -0 $(cat i.pid 2>/dev/null) 2>/dev/null || { echo "installer session powered off after ${t}s"; break; }; done
kill $(cat i.pid 2>/dev/null) 2>/dev/null; sleep 1; python3 vmq.py start i --disk /vm/i.disk --mac --offline --mem 4096 --cpus 6; sleep 45; python3 vmq.py shot i /src/test/shots/fin.png
