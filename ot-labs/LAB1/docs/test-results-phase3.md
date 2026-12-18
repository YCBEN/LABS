# Phase 3 test results

Run: 2026-12-18 22:30 UTC

| Test | Expected | Actual | Result |
|---|---|---|---|
| R5a EWS time from NTP host | ok | ok | PASS |
| R5b HMI time from NTP host | ok | ok | PASS |
| R5c PLC time from NTP host | ok | ok | PASS |
| R5d syslog from ews arrived | found | found | PASS |
| R5d syslog from hmi arrived | found | found | PASS |
| R5d syslog from plc arrived | found | found | PASS |
| R5e EWS to NTP host TCP 22 | blocked | blocked | PASS |
| R1c Jump host to MISP web 8443 | 302 | 302 | PASS |
| R1c2 EWS to MISP 8443 | blocked | blocked | PASS |
| R4a HMI to historian 8086 | open | open | PASS |
| R4b EWS to historian 8086 | blocked | blocked | PASS |
| R4c tags stored in the historian | stored | stored | PASS |
| R9 sandbox gets patch, checksum ok | ok | ok | PASS |
| R7a sandbox to PLC 8080 | blocked | blocked | PASS |
| R7b sandbox to HMI 1881 | blocked | blocked | PASS |
| R7c sandbox to historian 8086 | blocked | blocked | PASS |
| R7d sandbox to MISP 8443 | blocked | blocked | PASS |
| R7e EWS to sandbox 22 | blocked | blocked | PASS |

Summary: 18 passed, 0 failed
