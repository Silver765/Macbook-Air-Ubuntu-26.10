L=/var/log/installer/subiquity-server-debug.log
for i in $(seq 110); do grep -qE "finish: subiquity/Install/install/postinstall|state.*DONE|ApplicationState.DONE" $L && { echo DONE; break; }; ls /var/crash/*.crash 2>/dev/null && break; grep -qE "ApplicationState.ERROR|state.*ERROR" $L && { echo ERR; break; }; sleep 5; done
uptime; free -m | head -2; tail -4 $L | cut -c1-250; grep -iE "Traceback|CalledProcessError" $L | tail -3
