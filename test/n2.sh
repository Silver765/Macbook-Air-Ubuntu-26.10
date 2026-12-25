cd /vm; python3 vmq.py run l '(sleep 1; systemctl poweroff) >/dev/null 2>&1 &' 10
for t in $(seq 40); do sleep 1; kill -0 $(cat l.pid 2>/dev/null) 2>/dev/null || { echo "live stick POWERED OFF after ${t}s"; exit; }; done; echo "STILL ON"; python3 vmq.py shot l /src/test/shots/l.png
