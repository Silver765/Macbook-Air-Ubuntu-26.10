cd /vm; python3 vmq.py click i 1035 717; sleep 5; python3 vmq.py run i @fin5.sh 590 | grep -vE "DEBUG|current"; sleep 8; python3 vmq.py shot i /tmp/q0.png; python3 vmq.py click i 720 641; p=0
for t in 5 10 15 25 40; do sleep $((t-p)); p=$t; python3 vmq.py shot i /tmp/q$t.png; done
cd /tmp; convert q0.png q5.png q10.png -resize 640x +append r1.png; convert q15.png q25.png q40.png -resize 640x +append r2.png; convert r1.png r2.png -append /src/test/shots/j.png; echo DONE
