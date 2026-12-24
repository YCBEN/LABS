# LAB2: Vendor remote access through a privileged access bastion

## Goal

Replace the traditional vendor VPN with a self-hosted, open-source, air-gapped
**privileged remote access (RPAM)** solution. The vendor gets **pixels only** through an
HTTPS browser session (TCP 443). There is no Layer 3 path from the vendor to the OT
network (Purdue levels 1-3). The protocol break happens in the **IDMZ (level 3.5)**.

## Architecture

```
 SUPPLIER ZONE              IDMZ (level 3.5)                 OT ZONE (levels 1-3)
 VMnet10                    VMnet2                           VMnet3
 192.168.10.0/24            10.35.0.0/24                     10.100.0.0/24

 Supplier PC                JumpServer CE  10.35.0.10        PLC (OpenPLC)
 192.168.10.50              Engineering host 10.35.0.20      10.100.0.50
      |                            |                              |
      +--- WAN em0 ------ [ OPNsense ] ------ OPT1 em2 -----------+
          192.168.10.1      LAN em1 10.35.0.1                10.100.0.1
```

Session path: vendor browser -> HTTPS 443 -> JumpServer (MFA, approval, recording)
-> RDP -> engineering host (OEM tools) -> PLC on allowed OT ports only.

## Addressing

| Zone | Network | Host | IP |
|---|---|---|---|
| Supplier | `VMnet11` 192.168.10.0/24 | Firewall WAN | 192.168.10.1 |
| Supplier | `VMnet11` | Supplier PC | 192.168.10.50 |
| IDMZ 3.5 | `VMnet12` 10.35.0.0/24 | Firewall LAN | 10.35.0.1 |
| IDMZ 3.5 | `VMnet12` | JumpServer CE | 10.35.0.10 |
| IDMZ 3.5 | `VMnet12` | Engineering host | 10.35.0.20 |
| OT | `VMnet13` 10.100.0.0/24 | Firewall OPT1 | 10.100.0.1 |
| OT | `VMnet13` | PLC | 10.100.0.50 |

The VMware host only has an adapter on `VMnet2` (10.35.0.2, no gateway), for
administration. It has no foothold in the supplier or OT zones.

## Virtual machines

| VM | OS | vCPU | RAM | Disk |
|---|---|---|---|---|
| Firewall | OPNsense | 2 | 2 GB | 16 GB |
| Bastion | Ubuntu Server 24.04 + JumpServer CE | 4 | 8 GB | 80 GB |
| Engineering host | Windows Server 2022 (evaluation) | 2 | 6 GB | 60 GB |
| PLC | Debian 12 + OpenPLC | 1 | 1 GB | 16 GB |
| Supplier PC | Debian 12 + XFCE + Firefox ESR | 1 | 2 GB | 20 GB |

## Firewall policy (default deny)

| # | Source | Destination | Port | Action |
|---|---|---|---|---|
| 1 | Supplier 192.168.10.0/24 | WAN:443 -> 10.35.0.10 | TCP 443 | Allow (DNAT) |
| 2 | Supplier | Everything else | Any | Block + log |
| 3 | 10.35.0.20 | 10.100.0.50 | 102, 502, 8080, 44818 | Allow |
| 4 | 10.35.0.0/24 | Firewall 10.35.0.1 | UDP 123 | Allow (NTP) |
| 5 | OT 10.100.0.0/24 | Anything | Any | Block + log |

Known limit: JumpServer and the engineering host share a /24, so traffic between them
does not cross the firewall. In production they belong in separate subnets or VLANs.

## Build method

The lab is built **connected first, then isolated**: the JumpServer VM is created on
`VMnet8` (NAT) to pull Docker and the JumpServer images, then moved to `VMnet2` and cut
off from the Internet. JumpServer CE has no official all-in-one offline bundle, so image
pulling needs a one-time online step.

## Progress

| Step | Content | Status |
|---|---|---|
| 1 | VMware networks `VMnet10`, `VMnet2`, `VMnet3` | To do |
| 2 | JumpServer CE install (online build) | To do |
| 3 | OPNsense: interfaces, NAT, rules, NTP | To do |
| 4 | Isolation: bastion moved to `VMnet2` | To do |
| 5 | Engineering host: RDP lockdown, AppLocker, clipboard and drive redirection off | To do |
| 6 | PLC (OpenPLC) and supplier PC | To do |
| 7 | JumpServer policy: MFA TOTP, vault, approval, recording | To do |
| 8 | Isolation tests and evidence | To do |

## Repository layout

```
LAB2/
  README.md
  docs/        one page per step: commands and checkpoints
  configs/     sanitized configuration files (nftables, sshd, chrony, netplan)
  scripts/     quarantine scripts and test commands
  evidence/    screenshots of the tests (no secrets)
```

## Do not commit

ISOs, VM disks, private keys and certificates, `config.txt` from the JumpServer
installer, passwords, TOTP seeds and QR codes, full OPNsense `config.xml` exports, and
screenshots that show credentials or your home network.
