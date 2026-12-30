# Task 14: Config backup, compliance check and auto-fix

## Hosts
| Host | IP | Role |
|---|---|---|
| zabbix | 10.0.2.3 | runs script and playbook |
| core-sw | 10.0.2.101 | simulated switch |
| server | 10.0.2.102 | server |

## Files
| File | Purpose |
|---|---|
| check.py | Netmiko: backs up sshd_config, reports COMPLIANT or DRIFT |
| fix.yml | Ansible: sets `PermitRootLogin no`, restarts SSH |
| hosts | Ansible inventory |
| backups/ | timestamped config copies |
| reports/ | dated compliance results |

## Flow
```mermaid
flowchart LR
A[check.py: backup and check] -->|DRIFT| B[fix.yml] --> C[check.py again] --> D[COMPLIANT]
```

## Handover: how to run
1. `sudo apt install -y python3-netmiko ansible`
2. Copy the SSH key to both hosts with `ssh-copy-id`.
3. `python3 check.py`
4. If DRIFT: `ansible-playbook -i hosts fix.yml -K`, then check again.

## Limits
- Checks one setting only, in the main sshd_config file.
- Run by hand, not scheduled.

## Evidence
### before-drift
![](screenshots/1-before-drift.png)

### playbook
![](screenshots/2-playbook.png)

### compliant
![](screenshots/3-compliant.png)

### drift-test
![](screenshots/4-drift-test.png)

### fixed
![](screenshots/5-fixed.png)


---

# Network monitoring with Zabbix

Zabbix 7.0 on Ubuntu 22.04 in VirtualBox (NAT Network). `core-sw` and `server` are Ubuntu VMs: one stands in for a core switch, one is a server.

## Hosts

| Host | IP | Templates |
|---|---|---|
| core-sw | 10.0.2.101 | Linux by Zabbix agent, ICMP Ping |
| server | 10.0.2.102 | Linux by Zabbix agent, ICMP Ping |

![hosts](outputs/screenshots/zabbix/hosts.png)

## Items

The agent template collects system metrics. The triggers use these ping items (1 minute interval):

| Item | Key |
|---|---|
| ICMP ping | `icmpping` |
| ICMP loss | `icmppingloss` |
| ICMP response time | `icmppingsec` |

![items](outputs/screenshots/zabbix/items.png)

## Triggers (on both hosts)

| Trigger | Severity | Expression |
|---|---|---|
| Link Down | High | `max(/HOST/icmpping,#2)=0` |
| High latency | Warning | `avg(/HOST/icmppingsec,#3)>0.1` |

"Link Down" needs two failed pings, so one lost packet does not raise an alert. "High latency" means an average above 100 ms. It was configured but not fired in testing.

![triggers-core-sw](outputs/screenshots/zabbix/triggers-core-sw.png)
![triggers-server](outputs/screenshots/zabbix/triggers-server.png)

## Measured result

The virtual cable of `core-sw` was disconnected and reconnected.

| Event | Time (UTC, 30 Dec 2026) | Measured |
|---|---|---|
| core-sw link cut | 10:14:23 | |
| "Link Down" alert | 10:15:31 | 68 s after the cut |
| Link restored | 10:16:33 | |
| Problem resolved | 10:17:31 | 58 s after restore |

The network recovered when the cable was reconnected, and Zabbix closed the problem by itself. Full record: [zabbix-result.md](outputs/zabbix-result.md).

![alert](outputs/screenshots/zabbix/alert.png)
![test-times](outputs/screenshots/zabbix/test-times.png)
![resolved](outputs/screenshots/zabbix/resolved.png)
![dashboard](outputs/screenshots/zabbix/dashboard.png)

The dashboard shot is from a second outage.

## Trade-off: virtual machines instead of real switches

Linux VMs cost nothing and are safe to break, and the agent is quick to set up. They do not behave like switches: there are no switch ports, VLANs or spanning tree to watch. On real devices I would use SNMP to read each port's status. A shorter ping interval would alert sooner but add load.

## What Zabbix would have caught among the five earlier faults

This is an assessment; these faults were not replayed against Zabbix.

| Fault | Caught? | What it needs |
|---|---|---|
| 1. Ward PC port shut down | Yes | Ping on the PC, or SNMP port status |
| 2. VLAN 20 removed from trunk | Only with a probe in VLAN 20 | Ping a VLAN 20 address across the trunk |
| 3. Port security violation | Yes | Ping on the PC, or SNMP port status |
| 4. Static route removed | Yes, if probing across campuses | Ping from Main to an Annex address |
| 5. ACL blocking web traffic | Not with these triggers | An HTTP or TCP 80 check from the Wards VLAN, since ping still works |

---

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
