#!/bin/sh
# Phase 2 conduit test matrix. Run on the VM with the lab up.
FUXA=$(docker ps -qf name=SCADA); EWS=$(docker ps -qf name=EWS); PLC=$(docker ps -qf name=PLC1)
[ -n "$FUXA" ] && [ -n "$EWS" ] && [ -n "$PLC" ] || { echo "A node container is missing"; exit 1; }
tcp() { docker exec "$1" node -e "const s=require('net').connect({host:'$2',port:$3,timeout:3000});s.on('connect',()=>{console.log('open');s.destroy()});s.on('timeout',()=>{console.log('blocked');s.destroy()});s.on('error',e=>console.log(e.code))"; }
ews_tcp() { s=$(docker exec "$EWS" nmap -Pn -p "$2" "$1" 2>/dev/null | awk '/\/tcp/{print $2}'); [ "$s" = filtered ] && s=blocked; echo "$s"; }
vm_http() { curl -k -s -o /dev/null -m 5 -w '%{http_code}' "$1"; }
pass=0; fail=0
check() { if [ "$2" = "$3" ]; then r=PASS; pass=$((pass+1)); else r=FAIL; fail=$((fail+1)); fi; printf '| %s | %s | %s | %s |\n' "$1" "$2" "$3" "$r"; }
echo "# Phase 2 conduit test results"; echo; echo "Run: $(date -u '+%Y-%m-%d %H:%M UTC')"; echo
echo "| Test | Expected | Actual | Result |"; echo "|---|---|---|---|"
check "1a Jump host to HMI web 1881"      200     "$(vm_http http://10.250.20.11:1881)"
check "1b Jump host to EWS 8080 (PLC UI)" 302     "$(vm_http http://10.250.21.10:8080)"
check "1x Jump host to PLC 8080 direct (must stay blocked)"   000     "$(vm_http http://10.250.10.11:8080)"
check "1y Jump host to firewall GUI 443 (built-in rule)"  200     "$(vm_http https://10.250.99.1)"
check "1z Jump host ping to HMI (must get no reply)"          none    "$(ping -c 1 -W 1 10.250.20.11 >/dev/null 2>&1 && echo reply || echo none)"
check "2a HMI to PLC Modbus 502"          open    "$(tcp "$FUXA" 10.250.10.11 502)"
check "2b HMI to PLC web 8080"            blocked "$(tcp "$FUXA" 10.250.10.11 8080)"
check "2c HMI to EWS 8080"                blocked "$(tcp "$FUXA" 10.250.21.10 8080)"
check "3a EWS to PLC web 8080"            open    "$(ews_tcp 10.250.10.11 8080)"
check "3b EWS to PLC Modbus 502"          blocked "$(ews_tcp 10.250.10.11 502)"
check "3c EWS to HMI web 1881"            blocked "$(ews_tcp 10.250.20.11 1881)"
check "6 PLC outbound to HMI 1881"        000     "$(docker exec "$PLC" curl -s -m 3 -o /dev/null -w '%{http_code}' http://10.250.20.11:1881)"
echo; echo "Summary: $pass passed, $fail failed"
