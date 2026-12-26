# LAB2: Vendor remote access through a privileged access bastion

## Goal

Replace the traditional vendor VPN with a self-hosted, open-source, air-gapped
**privileged remote access (RPAM)** solution. The vendor gets **pixels only** through an
HTTPS browser session (TCP 443). There is no Layer 3 path from the vendor to the OT
network (Purdue levels 1-3). The protocol break happens in the **IDMZ (level 3.5)**.

## Platform

The whole lab runs in its own **GNS3 project, `LAB2-RPAM`**, separate from LAB1. Zones
are isolated by one Ethernet switch per zone, with no link between switches. All
inter-zone traffic must cross the firewall. There is no host adapter and no Cloud node.

## Architecture

```
 SUPPLIER ZONE            IDMZ (level 3.5)                 OT ZONE (levels 1-3)
 SW-SUP                   SW-IDMZ                          SW-OT
 192.168.110.0/24         10.135.0.0/24                    10.200.0.0/24

 Supplier PC              Admin PC        10.135.0.5       PLC (OpenPLC)
 192.168.110.50           JumpServer CE   10.135.0.10      10.200.0.50
                          Engineering host 10.135.0.20
      |                          |                               |
      +--- WAN em0 ------- [ OPNsense ] ------- OPT1 em2 --------+
          192.168.110.1      LAN em1 10.135.0.1             10.200.0.1
```

Session path: vendor browser -> HTTPS 443 -> JumpServer (MFA, approval, recording)
-> RDP -> engineering host -> PLC on allowed OT ports only.

## Addressing

| Zone | Switch | Node | IP | Gateway |
|---|---|---|---|---|
| Supplier | `SW-SUP` | Firewall WAN (em0) | 192.168.110.1/24 | none |
| Supplier | `SW-SUP` | Supplier PC | 192.168.110.50/24 | 192.168.110.1 |
| IDMZ 3.5 | `SW-IDMZ` | Firewall LAN (em1) | 10.135.0.1/24 | none |
| IDMZ 3.5 | `SW-IDMZ` | Admin PC | 10.135.0.5/24 | 10.135.0.1 |
| IDMZ 3.5 | `SW-IDMZ` | JumpServer CE | 10.135.0.10/24 | 10.135.0.1 |
| IDMZ 3.5 | `SW-IDMZ` | Engineering host | 10.135.0.20/24 | 10.135.0.1 |
| OT | `SW-OT` | Firewall OPT1 (em2) | 10.200.0.1/24 | none |
| OT | `SW-OT` | PLC | 10.200.0.50/24 | 10.200.0.1 |

The admin PC replaces a host adapter: the firewall GUI (`https://10.135.0.1:8443`) is
only reachable from the IDMZ.

## Nodes

| Node | GNS3 type | Image | Resources |
|---|---|---|---|
| Firewall | QEMU VM | OPNsense (fresh install, 3 x e1000) | 2 vCPU, 2 GB RAM, 16 GB disk |
| Bastion | QEMU VM | Ubuntu Server 24.04 + JumpServer CE (Docker) | 4 vCPU, 8 GB RAM, 80 GB disk |
| Supplier PC | Docker | `lab2-desktop` (XFCE + Firefox ESR) | ~1 GB RAM |
| Admin PC | Docker | `lab2-desktop` | ~1 GB RAM |
| Engineering host | Docker | `lab2-desktop` (xrdp) | ~1 GB RAM |
| PLC | Docker | `openplcproject/openplc:v3` | ~0.5 GB RAM |

OPNsense is FreeBSD and cannot run as a container. JumpServer starts its own containers
and runs more reliably in a VM than nested in a GNS3 Docker node.

## Firewall policy (default deny)

| # | Source | Destination | Port | Action |
|---|---|---|---|---|
| 1 | Supplier 192.168.110.0/24 | WAN:443 -> 10.135.0.10 | TCP 443 | Allow (DNAT) |
| 2 | Supplier | Everything else | Any | Block + log |
| 3 | 10.135.0.20 | 10.200.0.50 | 102, 502, 8080, 44818 | Allow |
| 4 | 10.135.0.0/24 | Firewall 10.135.0.1 | UDP 123 | Allow (NTP) |
| 5 | OT 10.200.0.0/24 | Anything | Any | Block + log |

## Build method

**Connected first, then isolated.** JumpServer CE has no official all-in-one offline
bundle, so its Docker images are pulled once online:

1. Build the container images (`lab2-desktop`) and pull `openplc` on the GNS3 server.
2. Link the JumpServer VM to a GNS3 **NAT** node, install Docker and JumpServer, take a
   snapshot (`JMS-installed-online`).
3. Remove the NAT link, connect the VM to `SW-IDMZ`, set the static IP.
4. Verify the air gap: `ping 8.8.8.8` must fail from every node.

## Known limits

- **JumpServer and the engineering host share a /24**, so traffic between them does not
  cross the firewall. In production they belong in separate subnets or VLANs.
- **The engineering host is a Linux desktop, not Windows.** GPO and AppLocker lockdown
  cannot be demonstrated here, and OEM tools (TIA Portal, Studio 5000) are not tested.
  Compatibility must be validated separately on a real Windows host.
- **xrdp does not support NLA**, so NLA is disabled on the RDP asset in JumpServer.
- The lab NTP source is local (firewall). Production needs a site-approved time source.
- TLS uses a self-signed lab certificate. Production needs the internal OT PKI.

## Progress

| Step | Content | Status |
|---|---|---|
| 1 | GNS3 project `LAB2-RPAM` with three isolated switches | To do |
| 2 | Container images: `lab2-desktop`, `openplc` | To do |
| 3 | OPNsense install, interfaces, GUI on 8443 | To do |
| 4 | JumpServer CE install (online build), then isolation | To do |
| 5 | Firewall rules and DNAT 443 | To do |
| 6 | JumpServer policy: MFA TOTP, vault, approval, recording | To do |
| 7 | Engineering host and PLC configuration | To do |
| 8 | Isolation tests and evidence | To do |

## Repository layout

```
LAB2/
  README.md
  docs/        one page per step: commands and checkpoints
  docker/      Dockerfiles (desktop image), no passwords
  configs/     sanitized configuration files (nftables, sshd, chrony, netplan)
  scripts/     test commands
  evidence/    screenshots of the tests (no secrets)
```

## Do not commit

ISOs, VM disks, saved Docker images, private keys and certificates, `config.txt` from the
JumpServer installer, passwords, TOTP seeds and QR codes, full OPNsense `config.xml`
exports, and screenshots that show credentials or your home network. 
