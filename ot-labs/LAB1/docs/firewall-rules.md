
## Implemented so far (OPNsense, Phase 2)

Aliases: PLC_HOSTS 10.250.10.11, EWS_HOSTS 10.250.21.10, HMI_HOSTS 10.250.20.11,
MODBUS_PORT 502, PLC_WEB_PORT 8080. Source port is always "any"; the destination port is the
allowed service.

| Rule | Interface | Pass | Tested |
|---|---|---|---|
| 2 | L2_HMI | HMI_HOSTS to PLC_HOSTS, TCP MODBUS_PORT | FUXA to 502 open; FUXA to 8080 timeout |
| 3 | L2_EWS | EWS_HOSTS to PLC_HOSTS, TCP PLC_WEB_PORT | EWS to 8080 open; EWS to 502 filtered |

Lesson: a rule with the service port in "Source Port" matches nothing, because clients use a
random source port.

| Rule | Interface | Behaviour | Tested |
|---|---|---|---|
| 1a | LAN (management) | JUMP_HOST to HMI_HOSTS, TCP 1881 | 200 |
| 1b | LAN (management) | JUMP_HOST to EWS_HOSTS, TCP 8080 (EWS forwards to the PLC UI) | 302 |
| 6 | L1_CONTROL | PLC_HOSTS to any: block and log | PLC to HMI timeout |
| 8 | all | Default deny, logged (Firewall > Settings > Advanced) | red entries in live view |

The default allow rules on the management interface are disabled, not deleted. Rules 4, 5 and
7 wait for Level 3 (Phase 3). The full test matrix is in test-results-phase2.md.

| Rule | Interface | Behaviour | Tested |
|---|---|---|---|
| 5 | L1_CONTROL, L2_HMI, L2_EWS | each zone net to NTP_SYSLOG_HOST, UDP NTP_SYSLOG_PORTS (123, 514) | see test-results-phase3.md |

Rules 2 and 6 are implemented as floating rules (evaluated before the interface rules); rule 6
matches TCP only, so it does not interfere with rule 5, which is UDP.

| Rule | Interface | Behaviour | Tested |
|---|---|---|---|
| 1c | LAN | JUMP_HOST to MISP_HOST, TCP 8443 | 302 from the jump host; EWS to 8443 filtered |

The built-in "Default allow LAN to any" rules were removed from the management interface; its
only passes are the narrow rules 1a, 1b and 1c plus OPNsense's built-in anti-lockout rule. The
Phase 2 test caught it when it came back: tests 1x (no direct PLC access) and 1z (no ping).

## Level 3 rules (Phase 3)

| Rule | Interface | Behaviour | Tested |
|---|---|---|---|
| 1c | LAN | JUMP_HOST to MISP_HOST, TCP 8443 | 302; EWS to 8443 blocked |
| 4 | L2_HMI | HMI_HOSTS to HISTORIAN_HOST, TCP 8086 (data moves up) | HMI open, EWS blocked, data stored |
| 5 | L1_CONTROL, L2_HMI, L2_EWS | each zone to NTP_SYSLOG_HOST, UDP 123 and 514 | time and syslog from three zones |
| 9 | SANDBOX | SANDBOX_HOST to PATCH_REPO, TCP 80 | patch downloaded, checksum verified |
| 7 | SANDBOX | SANDBOX_HOST to LIVE_ZONES: block and log (below rule 9) | PLC, HMI, historian, MISP all blocked |

Level 3 hosts: NTP and syslog 10.250.30.12 (eth8), MISP 10.250.30.10 (eth9 via tap1), historian
10.250.31.10 (eth11), patch repository 10.250.31.20 (eth12), sandbox 10.250.40.10 (eth13).
Test script: configs/test-phase3.sh; results in test-results-phase3.md.

| Rule | Interface | Behaviour | Tested |
|---|---|---|---|
| 1d | LAN | JUMP_HOST to MALCOLM_HOST, TCP 443 | login page from the VM; EWS filtered |
