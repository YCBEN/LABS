# Phase notes

## Phase 1

- Done: PLC and field simulator on Open vSwitch (VLAN 100 control, VLAN 90 field);
  OpenPLC runs the tank-level program; switch state saved in `configs/ovs-phase1.txt`.
- Skipped: a stand-alone packet-capture baseline. Capturing from GNS3 links hit file
  permission problems, and the baseline will be recorded by Malcolm in Phase 4.
- Incident write-up: see `troubleshooting.md`.

## Phase 2 (in progress)

- Part 1, step B done: OPNsense VM created in GNS3 (QEMU, 2 vCPU, 2 GB RAM, qcow2 disk,
  KVM acceleration, VNC console, 2 adapters) and installed to disk.
- Next: wire adapter 0 to the Open vSwitch trunk (eth0), management VLAN 99, VLAN
  interfaces 100, 200 and 210, then Part 2 (Level 2 containers and conduit rules).
- Credentials are kept out of the repository. The firewall configuration export is
  private because it contains password hashes.

## Phase 2, Part 1 (in progress)

- Done: OPNsense installed; trunk to Open vSwitch eth0; out-of-band management through a
  dedicated card (vtnet2, 10.250.99.1/24) with a verified ping.
- Design change: management no longer uses a VLAN on the switch (see ip-vlan-plan.md).
- Next: disable the placeholder WAN, create VLAN interfaces 100, 200 and 210, then Part 2.
- LAB1 stays strictly air-gapped; outbound-only access is left to a later lab.

- Part 1 done: OPNsense interfaces L1_CONTROL (vlan01, tag 100, 10.250.10.1), L2_HMI (vlan02,
  tag 200, 10.250.20.1) and L2_EWS (vlan03, tag 210, 10.250.21.1) on the trunk card vtnet0;
  WAN disabled; management on vtnet2 (10.250.99.1). The VM reaches the lab through a route
  10.250.0.0/16 via 10.250.99.1. All three addresses answer a ping.
- Issue met: the L1_CONTROL address was first applied to the parent card vtnet0 and the
  assignment change was not applied until the Apply button was clicked.

- Part 2: FUXA HMI container (frangoteam/fuxa) on VLAN 200 via OVS eth5, 10.250.20.11,
  gateway 10.250.20.1; web UI answers on port 1881 through the firewall.

- FUXA tank view: device plc1 (Modbus TCP 10.250.10.11:502), tags level (input register 100)
  and pump (coil 800), view "Tank" with gauge and pump lamp; polling passes rule 2.

## Phase 3 (in progress)

- Switch extended from 8 to 16 adapters; the trunk to OPNsense now carries 100, 200, 210, 300,
  310 and 400. GNS3 refuses to change the adapter count while links are attached, so the six
  links were deleted and redrawn on the same ports; the Phase 2 test matrix passed again
  (12 of 12). A backup of the project was taken first.

- Phase 3: NTP and syslog host (chrony and rsyslog, image otlab-ntp-syslog) on VLAN 300 at
  10.250.30.12 via switch port eth8. Rule 5 lets the PLC, HMI and EWS zones use UDP 123 and 514
  on it; test script configs/test-phase3.sh: 7 of 7 PASS (time from three zones, syslog from
  three zones, TCP 22 blocked and logged by the default deny).
- Rules 2 and 6 are floating rules; rule 6 matches TCP only, so it does not affect rule 5 (UDP).

- Phase 3: MISP (misp-docker stack: core, nginx, modules, MariaDB, Valkey) reachable at
  https://10.250.30.10:8443. Only misp-nginx has a lab address (macvlan on tap1, switch eth9,
  VLAN 300); the stack's own network is internal, so it has no path to the internet. Rule 1c
  lets the jump host reach it (alias MISP_HOST, HTTPS_PORT = 8443). Lesson: the web server
  refused to start with an https BASE_URL until a certificate existed in ssl/.

- Phase 3: FUXA stores the tags level and pump in the InfluxDB historian every 10 seconds
  through rule 4; a query on the historian returns recent values.

## Phase 3 done

- Level 3 services: NTP and syslog host, MISP, InfluxDB historian (FUXA pushes tags through rule 4),
  patch repository and a sandbox that may fetch patches but reach nothing else (rules 9 and 7).
- Incident: the broad "Default allow LAN to any" rule reappeared on the management interface;
  the Phase 2 test caught it (tests 1x and 1z). Lessons: re-run the matrices after every
  change, and a rule's name is not a test's name.

## Phase 4 (in progress)

- Capture: switch mirror of eth0 and eth2 to eth7, third Cloud node, VM interface tap2.
- Malcolm 26.12.1: web page on 10.250.30.11 (rule 1d), internal default network, netsniff
  capture and Zeek and Suricata live on tap2. Strelka left out (backend image failed with
  "unable to find user root"), so no file scanning.

## Phase 4 done

- Malcolm shows the HMI to PLC Modbus traffic and blocked attempts from the EWS zone.
- MISP and Malcolm are run one at a time when memory is tight.
