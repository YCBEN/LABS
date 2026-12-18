# Phase 2 conduit test results

Run: 2026-12-18 22:31 UTC

| Test | Expected | Actual | Result |
|---|---|---|---|
| 1a Jump host to HMI web 1881 | 200 | 200 | PASS |
| 1b Jump host to EWS 8080 (PLC UI) | 302 | 302 | PASS |
| 1x Jump host to PLC 8080 direct (must stay blocked) | 000 | 000 | PASS |
| 1y Jump host to firewall GUI 443 (built-in rule) | 200 | 200 | PASS |
| 1z Jump host ping to HMI (must get no reply) | none | none | PASS |
| 2a HMI to PLC Modbus 502 | open | open | PASS |
| 2b HMI to PLC web 8080 | blocked | blocked | PASS |
| 2c HMI to EWS 8080 | blocked | blocked | PASS |
| 3a EWS to PLC web 8080 | open | open | PASS |
| 3b EWS to PLC Modbus 502 | blocked | blocked | PASS |
| 3c EWS to HMI web 1881 | blocked | blocked | PASS |
| 6 PLC outbound to HMI 1881 | 000 | 000 | PASS |

Summary: 12 passed, 0 failed
