#!/bin/sh
# Phase 3 tests (rule 5 so far). Run on the VM with the lab up.
NTP=$(docker ps -qf name=NTP); EWS=$(docker ps -qf name=EWS); PLC=$(docker ps -qf name=PLC1); HMI=$(docker ps -qf name=SCADA)
[ -n "$NTP" ] && [ -n "$EWS" ] && [ -n "$PLC" ] && [ -n "$HMI" ] || { echo "A node container is missing"; exit 1; }
py_client() { docker exec -i "$1" python3 - "$2" <<'PY'
import socket,sys
s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM);s.settimeout(3)
s.sendto(b'\x1b'+47*b'\0',('10.250.30.12',123))
try: r='ok' if s.recvfrom(48)[0][1]==10 else 'bad'
except Exception: r='blocked'
s.sendto(('<14>rule5-'+sys.argv[1]).encode(),('10.250.30.12',514))
print(r)
PY
}
node_client() { docker exec "$1" node -e "const d=require('dgram').createSocket('udp4');const b=Buffer.alloc(48);b[0]=0x1b;let r='blocked';d.on('message',m=>{r=m[1]===10?'ok':'bad'});d.send(b,123,'10.250.30.12',()=>{});setTimeout(()=>{d.send(Buffer.from('<14>rule5-'+process.argv[1]),514,'10.250.30.12',()=>{setTimeout(()=>{console.log(r);process.exit()},300)})},3000)" "$2"; }
pass=0; fail=0
check() { if [ "$2" = "$3" ]; then r=PASS; pass=$((pass+1)); else r=FAIL; fail=$((fail+1)); fi; printf '| %s | %s | %s | %s |\n' "$1" "$2" "$3" "$r"; }
echo "# Phase 3 test results"; echo; echo "Run: $(date -u '+%Y-%m-%d %H:%M UTC')"; echo
echo "| Test | Expected | Actual | Result |"; echo "|---|---|---|---|"
check "5a EWS to NTP 123"  ok "$(py_client "$EWS" ews)"
check "5b HMI to NTP 123"  ok "$(node_client "$HMI" hmi)"
check "5c PLC to NTP 123"  ok "$(py_client "$PLC" plc)"
sleep 2
for t in ews hmi plc; do check "5d syslog from $t arrived" found "$(docker exec "$NTP" grep -rl "rule5-$t" /var/log/lab >/dev/null 2>&1 && echo found || echo missing)"; done
s=$(docker exec "$EWS" nmap -Pn -p 22 10.250.30.12 2>/dev/null | awk '/\/tcp/{print $2}'); [ "$s" = filtered ] && s=blocked
check "5e EWS to NTP host TCP 22" blocked "$s"
echo; echo "Summary: $pass passed, $fail failed"
