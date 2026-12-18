#!/bin/sh
# Phase 3 test matrix (rules 1c, 4, 5, 7, 9). Run on the VM with the lab up.
NTP=$(docker ps -qf name=NTP); EWS=$(docker ps -qf name=EWS); PLC=$(docker ps -qf name=PLC1); HMI=$(docker ps -qf name=SCADA)
HIST=$(docker ps -qf name=Historian); SBX=$(docker ps -qf name=Sandbox)
for v in "$NTP" "$EWS" "$PLC" "$HMI" "$HIST" "$SBX"; do [ -n "$v" ] || { echo "A node container is missing"; exit 1; }; done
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
hmi_tcp() { docker exec "$HMI" node -e "const s=require('net').connect({host:'$1',port:$2,timeout:3000});s.on('connect',()=>{console.log('open');s.destroy()});s.on('timeout',()=>{console.log('blocked');s.destroy()});s.on('error',e=>console.log(e.code))"; }
nm() { s=$(docker exec "$1" nmap -Pn -p "$3" "$2" 2>/dev/null | awk '/\/tcp/{print $2}'); [ "$s" = filtered ] && s=blocked; echo "$s"; }
vm_http() { curl -k -s -o /dev/null -m 5 -w '%{http_code}' "$1"; }
pass=0; fail=0
check() { if [ "$2" = "$3" ]; then r=PASS; pass=$((pass+1)); else r=FAIL; fail=$((fail+1)); fi; printf '| %s | %s | %s | %s |\n' "$1" "$2" "$3" "$r"; }
echo "# Phase 3 test results"; echo; echo "Run: $(date -u '+%Y-%m-%d %H:%M UTC')"; echo
echo "| Test | Expected | Actual | Result |"; echo "|---|---|---|---|"
check "R5a EWS time from NTP host"        ok      "$(py_client "$EWS" ews)"
check "R5b HMI time from NTP host"        ok      "$(node_client "$HMI" hmi)"
check "R5c PLC time from NTP host"        ok      "$(py_client "$PLC" plc)"
sleep 2
for t in ews hmi plc; do check "R5d syslog from $t arrived" found "$(docker exec "$NTP" grep -rl "rule5-$t" /var/log/lab >/dev/null 2>&1 && echo found || echo missing)"; done
check "R5e EWS to NTP host TCP 22"        blocked "$(nm "$EWS" 10.250.30.12 22)"
check "R1c Jump host to MISP web 8443"    302     "$(vm_http https://10.250.30.10:8443)"
check "R1c2 EWS to MISP 8443"             blocked "$(nm "$EWS" 10.250.30.10 8443)"
check "R4a HMI to historian 8086"         open    "$(hmi_tcp 10.250.31.10 8086)"
check "R4b EWS to historian 8086"         blocked "$(nm "$EWS" 10.250.31.10 8086)"
check "R4c tags stored in the historian"  stored  "$(docker exec "$HIST" influx query --org lab --token lab-token-123456 'from(bucket:"tank") |> range(start:-5m) |> limit(n:1)' 2>/dev/null | grep -q _value && echo stored || echo empty)"
check "R9 sandbox gets patch, checksum ok" ok     "$(docker exec "$SBX" sh -c 'cd /tmp && curl -s -m 4 -O http://10.250.31.20/patches/example-patch-1.0.txt && curl -s -m 4 -O http://10.250.31.20/patches/SHA256SUMS && sha256sum -c SHA256SUMS >/dev/null 2>&1 && echo ok || echo fail')"
check "R7a sandbox to PLC 8080"           blocked "$(nm "$SBX" 10.250.10.11 8080)"
check "R7b sandbox to HMI 1881"           blocked "$(nm "$SBX" 10.250.20.11 1881)"
check "R7c sandbox to historian 8086"     blocked "$(nm "$SBX" 10.250.31.10 8086)"
check "R7d sandbox to MISP 8443"          blocked "$(nm "$SBX" 10.250.30.10 8443)"
check "R7e EWS to sandbox 22"             blocked "$(nm "$EWS" 10.250.40.10 22)"
echo; echo "Summary: $pass passed, $fail failed"
