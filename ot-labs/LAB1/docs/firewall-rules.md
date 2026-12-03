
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
