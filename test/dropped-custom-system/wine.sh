# Runs as the live user on the real X session, using the same command a double-click uses
cat >/tmp/w.sh <<'S'
export DISPLAY=:0 XAUTHORITY=$(ls /run/sddm/xauth_* /tmp/xauth_* 2>/dev/null | head -1) XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
cd ~; for f in x86_64 i386; do cp /opt/wine-stable/lib/wine/$f-windows/notepad.exe Downloads/notepad-$f.exe; done
echo "type: $(xdg-mime query filetype Downloads/notepad-i386.exe) -> $(xdg-mime query default $(xdg-mime query filetype Downloads/notepad-i386.exe))"
s=$(date +%s)
setsid wisp-windows-run Downloads/notepad-x86_64.exe >/tmp/w64.log 2>&1 &
for i in $(seq 100); do [ -e .wine/.wisp-ready ] && break; sleep 1; done
echo "first-run setup: $(( $(date +%s)-s ))s"; 
setsid wisp-windows-run Downloads/notepad-i386.exe >/tmp/w32.log 2>&1 &
sleep 6; ps -eo rss,args | grep -i 'notepad.*exe' | grep -v grep
echo ".NET:"; export WINEDEBUG=-all
wine reg query 'HKLM\Software\Microsoft\NET Framework Setup\NDP\v4\Full' /v Release 2>/dev/null | grep Release
du -sh .wine; df -h /home/live | tail -1; cat /tmp/w64.log /tmp/w32.log | tail
S
chmod 644 /tmp/w.sh; runuser -u live -- bash /tmp/w.sh
