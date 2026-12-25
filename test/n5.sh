cd /vm; python3 vmq.py click i 1035 717; sleep 5; python3 vmq.py run i @fin5.sh 590 | head -1; sleep 5; python3 vmq.py shot i /src/test/shots/done.png
