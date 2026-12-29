# CityCare Hospital: OPNsense edge firewall (Task 12)

Previous lab work: [TASK11.md](TASK11.md). The firewall is a VirtualBox model of the hospital edge; Packet Tracer is not connected to it.

```mermaid
flowchart LR
  I((Internet)) --- N[VirtualBox NAT] --- W[WAN em1: DHCP] --- F[OPNsense] --- L[LAN em0: 192.168.1.1/24] --- T[Lubuntu test VM]
  L --- V10[VLAN10 Wards]
  L --- V20[VLAN20 Clinics]
  L --- V30[VLAN30 Admin]
  L --- V40[VLAN40 Guest]
```

## Interfaces
| Interface | Device | Address |
|---|---|---|
| WAN | em1 | DHCP |
| LAN | em0 | 192.168.1.1/24 |
| WARDS | VLAN 10 on em0 | 172.16.10.1/24 |
| CLINICS | VLAN 20 on em0 | 172.16.20.1/24 |
| ADMIN | VLAN 30 on em0 | 172.16.30.1/24 |
| GUEST | VLAN 40 on em0 | 172.16.40.1/24 |

## NAT
Automatic outbound NAT: all internal networks are translated to the WAN address.

## Rules (in order, first match wins, all logged)
Alias `PRIVATE`: 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16

| # | Interface | Action | Destination | Purpose |
|---|---|---|---|---|
| 1 | WARDS | Block | PRIVATE | No access to other segments |
| 2 | WARDS | Pass | any | Internet |
| 3 | CLINICS | Block | PRIVATE | No access to other segments |
| 4 | CLINICS | Pass | any | Internet |
| 5 | ADMIN | Block | any | No internet |
| 6 | GUEST | Block | PRIVATE | Isolate guests |
| 7 | GUEST | Pass | any | Internet |

## Test results
| Source | Target | Expected | Result |
|---|---|---|---|
| Wards | 1.1.1.1:443 | Allowed | Allowed |
| Clinics | 1.1.1.1:443 | Allowed | Allowed |
| Admin | 1.1.1.1:443 | Blocked | Blocked |
| Guest | 1.1.1.1:443 | Allowed | Allowed |
| Guest | 172.16.30.1:443 | Blocked | Blocked |

Log excerpts: [firewall-log.txt](outputs/firewall-log.txt).

## Screenshots
![test-output](outputs/screenshots/test-output.png)
![rules](outputs/screenshots/rules.png)
![interfaces-1](outputs/screenshots/interfaces-1.png)
![interfaces-2](outputs/screenshots/interfaces-2.png)
![live-log-1](outputs/screenshots/live-log-1.png)
![live-log-2](outputs/screenshots/live-log-2.png)
![live-log-3](outputs/screenshots/live-log-3.png)


## Security review
1. **Guests reaching hospital systems.** Rule 6 blocks all private addresses before rule 7 allows internet.
2. **Admin systems exposed to the internet.** Rule 5 blocks and logs all Admin traffic. Inbound connections from WAN are denied by default.

Remaining risk: the LAN default allow rule and management access on LAN should be restricted in production.
![nat-1](outputs/screenshots/nat-1.png)
![nat-2](outputs/screenshots/nat-2.png)
