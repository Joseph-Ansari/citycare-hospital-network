# CityCare Hospital: two-campus network, monitoring and automation

## Contents
- [Task 14: Config backup, compliance check and auto-fix](#task-14)
- [Task 13: Network monitoring with Zabbix](#task-13)
- [Task 12: OPNsense edge firewall](#task-12)
- [Task 11: Fault tracing and fixes](#task-11)
- [Task 10: Five injected faults](#task-10)
- [Task 9: Two-campus network with Rapid PVST+](#task-9)

## Task 14

**Config backup, compliance check and auto-fix**

### Hosts
| Host | IP | Role |
|---|---|---|
| zabbix | 10.0.2.3 | runs script and playbook |
| core-sw | 10.0.2.101 | simulated switch |
| server | 10.0.2.102 | server |

### Files
| File | Purpose |
|---|---|
| check.py | Netmiko: backs up sshd_config, reports COMPLIANT or DRIFT |
| fix.yml | Ansible: sets `PermitRootLogin no`, restarts SSH |
| hosts | Ansible inventory |
| backups/ | timestamped config copies |
| reports/ | dated compliance results |

### Flow
```mermaid
flowchart LR
A[check.py: backup and check] -->|DRIFT| B[fix.yml] --> C[check.py again] --> D[COMPLIANT]
```

### Handover: how to run
1. `sudo apt install -y python3-netmiko ansible`
2. Copy the SSH key to both hosts with `ssh-copy-id`.
3. `python3 check.py`
4. If DRIFT: `ansible-playbook -i hosts fix.yml -K`, then check again.

### Limits
- Checks one setting only, in the main sshd_config file.
- Run by hand, not scheduled.

### Evidence
#### before-drift
![](screenshots/1-before-drift.png)

#### playbook
![](screenshots/2-playbook.png)

#### compliant
![](screenshots/3-compliant.png)

#### drift-test
![](screenshots/4-drift-test.png)

#### fixed
![](screenshots/5-fixed.png)

## Task 13

**Network monitoring with Zabbix**

Zabbix 7.0 on Ubuntu 22.04 in VirtualBox (NAT Network). `core-sw` and `server` are Ubuntu VMs: one stands in for a core switch, one is a server.

### Hosts

| Host | IP | Templates |
|---|---|---|
| core-sw | 10.0.2.101 | Linux by Zabbix agent, ICMP Ping |
| server | 10.0.2.102 | Linux by Zabbix agent, ICMP Ping |

![hosts](outputs/screenshots/zabbix/hosts.png)

### Items

The agent template collects system metrics. The triggers use these ping items (1 minute interval):

| Item | Key |
|---|---|
| ICMP ping | `icmpping` |
| ICMP loss | `icmppingloss` |
| ICMP response time | `icmppingsec` |

![items](outputs/screenshots/zabbix/items.png)

### Triggers (on both hosts)

| Trigger | Severity | Expression |
|---|---|---|
| Link Down | High | `max(/HOST/icmpping,#2)=0` |
| High latency | Warning | `avg(/HOST/icmppingsec,#3)>0.1` |

"Link Down" needs two failed pings, so one lost packet does not raise an alert. "High latency" means an average above 100 ms. It was configured but not fired in testing.

![triggers-core-sw](outputs/screenshots/zabbix/triggers-core-sw.png)
![triggers-server](outputs/screenshots/zabbix/triggers-server.png)

### Measured result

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

### Trade-off: virtual machines instead of real switches

Linux VMs cost nothing and are safe to break, and the agent is quick to set up. They do not behave like switches: there are no switch ports, VLANs or spanning tree to watch. On real devices I would use SNMP to read each port's status. A shorter ping interval would alert sooner but add load.

### What Zabbix would have caught among the five earlier faults

This is an assessment; these faults were not replayed against Zabbix.

| Fault | Caught? | What it needs |
|---|---|---|
| 1. Ward PC port shut down | Yes | Ping on the PC, or SNMP port status |
| 2. VLAN 20 removed from trunk | Only with a probe in VLAN 20 | Ping a VLAN 20 address across the trunk |
| 3. Port security violation | Yes | Ping on the PC, or SNMP port status |
| 4. Static route removed | Yes, if probing across campuses | Ping from Main to an Annex address |
| 5. ACL blocking web traffic | Not with these triggers | An HTTP or TCP 80 check from the Wards VLAN, since ping still works |

## Task 12

**OPNsense edge firewall**

Previous lab work: [Task 11](#task-11). The firewall is a VirtualBox model of the hospital edge; Packet Tracer is not connected to it.

```mermaid
flowchart LR
  I((Internet)) --- N[VirtualBox NAT] --- W[WAN em1: DHCP] --- F[OPNsense] --- L[LAN em0: 192.168.1.1/24] --- T[Lubuntu test VM]
  L --- V10[VLAN10 Wards]
  L --- V20[VLAN20 Clinics]
  L --- V30[VLAN30 Admin]
  L --- V40[VLAN40 Guest]
```

### Interfaces
| Interface | Device | Address |
|---|---|---|
| WAN | em1 | DHCP |
| LAN | em0 | 192.168.1.1/24 |
| WARDS | VLAN 10 on em0 | 172.16.10.1/24 |
| CLINICS | VLAN 20 on em0 | 172.16.20.1/24 |
| ADMIN | VLAN 30 on em0 | 172.16.30.1/24 |
| GUEST | VLAN 40 on em0 | 172.16.40.1/24 |

### NAT
Automatic outbound NAT: all internal networks are translated to the WAN address.

### Rules (in order, first match wins, all logged)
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

### Test results
| Source | Target | Expected | Result |
|---|---|---|---|
| Wards | 1.1.1.1:443 | Allowed | Allowed |
| Clinics | 1.1.1.1:443 | Allowed | Allowed |
| Admin | 1.1.1.1:443 | Blocked | Blocked |
| Guest | 1.1.1.1:443 | Allowed | Allowed |
| Guest | 172.16.30.1:443 | Blocked | Blocked |

Log excerpts: [firewall-log.txt](outputs/firewall-log.txt).

### Screenshots
![test-output](outputs/screenshots/test-output.png)
![rules](outputs/screenshots/rules.png)
![interfaces-1](outputs/screenshots/interfaces-1.png)
![interfaces-2](outputs/screenshots/interfaces-2.png)
![live-log-1](outputs/screenshots/live-log-1.png)
![live-log-2](outputs/screenshots/live-log-2.png)
![live-log-3](outputs/screenshots/live-log-3.png)


### Security review
1. **Guests reaching hospital systems.** Rule 6 blocks all private addresses before rule 7 allows internet.
2. **Admin systems exposed to the internet.** Rule 5 blocks and logs all Admin traffic. Inbound connections from WAN are denied by default.

Remaining risk: the LAN default allow rule and management access on LAN should be restricted in production.
![nat-1](outputs/screenshots/nat-1.png)
![nat-2](outputs/screenshots/nat-2.png)

## Task 11

**Fault tracing and fixes**

- [troubleshooting.md](troubleshooting.md): five tickets with checks by layer, one fix and prevention
- [outputs/final-test-table.md](outputs/final-test-table.md): reachability results
- outputs/fault1.txt to fault5.txt: captured while each fault was active
- outputs/after-fault1.txt to after-fault5.txt: show output after all fixes

```mermaid
flowchart LR
  A[Symptom] --> B[Layer 1] --> C[Layer 2] --> D[Layer 3] --> E[Layer 4] --> F[One fix] --> G[Test again]
```

- [faults.md](faults.md): fault changes and fixes
- [configs/](configs/): working device configs
- `baseline-task11.pkt`: working network (never save it with a fault active)

![Topology](citycare-topology.png)

- [outputs/after-fault5-browser.png](outputs/after-fault5-browser.png): records page loading after the fix

## Task 10

**Five injected faults**

A fault-finding test built on the two-campus network from the previous task.

- [troubleshooting-task10.md](troubleshooting-task10.md): user complaints only (give this to the person being tested)
- [faults.md](faults.md): answer key with causes and fixes
- [configs/](configs/): working configs
- [outputs/](outputs/): show output captured while each fault was active

### Baseline changes since the previous task

These are part of the working network used for every fault.

1. **Patient records server.** Add a Server-PT named PATIENT-SRV to MAIN-ASW1 F0/4. IP 10.10.1.139, mask 255.255.255.192, gateway 10.10.1.129. Leave HTTP on.

        ! MAIN-ASW1
        interface fa0/4
         switchport mode access
         switchport access vlan 30
         spanning-tree portfast

2. **Port security on the Annex Admin port.** Then ping 10.20.0.193 from ANNEX-ADMIN so the switch learns its MAC address. Note the PC's MAC address before fault 3.

        ! ANNEX-ASW1
        interface fa0/3
         switchport port-security
         switchport port-security maximum 1
         switchport port-security mac-address sticky
         switchport port-security violation shutdown

The working file is `baseline.pkt`, saved with no fault active. Its device configs are saved as text in [configs/](configs/), so each fault starts from that working state and can be checked against it.

### Reproducing a fault

Open `baseline.pkt`, make only the one change below, test, then close **without saving**.

| Fault | Change to make |
|---|---|
| 1 | MAIN-ASW1: `interface fa0/1`, `shutdown` |
| 2 | MAIN-CORE1: `interface fa0/24`, `switchport trunk allowed vlan remove 20` |
| 3 | ANNEX-ADMIN PC: Config > FastEthernet0, change the MAC address, then ping 10.20.0.193 |
| 4 | MAIN-R1: `no ip route 10.20.0.0 255.255.254.0 10.0.0.2` |
| 5 | MAIN-R1: paste the block below |

    ip access-list extended BLOCK-WEB
     deny tcp 10.10.0.0 0.0.0.255 host 10.10.1.139 eq 80
     permit ip any any
    interface g0/0.10
     ip access-group BLOCK-WEB in

Each command block is typed in `enable` then `configure terminal`. The configs for all devices are in [configs/](configs/).

### Network

Screenshot taken with fault 1 active (red link at MAIN-WARDS).

![Topology with fault 1 active](outputs/fault1-topology.png)

### Test flow

```mermaid
flowchart LR
  A[Open baseline.pkt] --> B[Inject one fault] --> C[Capture output] --> D[Apply fix] --> E[Test again] --> F[Close without saving]
```

### Results

| # | Fault | Layer | While broken | After fix |
|---|---|---|---|---|
| 1 | Ward PC port shut down | 1 Physical | Fa0/1 administratively down; ping 0/4 | Ward ping 4/4 |
| 2 | Clinics VLAN removed from trunk | 2 Data link | VLAN 20 missing; Clinics ping 0/3, Wards 4/4 | Not captured |
| 3 | Port security violation | 2 Data link | Secure-shutdown, 1 violation; ping 0/4 | Ping 4/4 |
| 4 | Static route removed | 3 Network | No Annex route; ping 0/4, local ping 4/4 | Ping 4/4 |
| 5 | Web traffic blocked by ACL | 4 Transport | Ping 4/4; page Request Timeout; 32 deny matches | Not captured |

Healthy checks: [outputs/00-baseline.txt](outputs/00-baseline.txt). Text outputs were copied from the lab terminal, and long parts are shortened.

#### Fault 5 browser result

![Request Timeout](outputs/fault5-browser.png)

## Task 9

**Two-campus network with Rapid PVST+**

A Cisco Packet Tracer lab of a hospital network with a Main campus and an Annex. Each campus has separate VLANs for Wards, Clinics and Admin, two core switches and two access switches. All addresses and host counts are sample values.

### Topology

![Packet Tracer topology](topology.png)

Summary drawing (its host counts are usable addresses per subnet, not planned hosts):

![Summary drawing](citycare-topology.png)

Each campus has 1 Cisco 2911 router, 4 Cisco 2960 switches and 3 test PCs.

### VLAN matrix

The same on both campuses.

| VLAN | Name | CORE1 | CORE2 | Access port (ASW1 and ASW2) | Blocked on access switches |
|---|---|---|---|---|---|
| 10 | Wards | Root (4096) | Secondary (8192) | F0/1 | F0/24 |
| 20 | Clinics | Root (4096) | Secondary (8192) | F0/2 | F0/24 |
| 30 | Admin | Secondary (8192) | Root (4096) | F0/3 | F0/23 |

### Addressing table

| Campus | VLAN | Hosts planned | Subnet | Usable | Gateway | Test PC |
|---|---|---|---|---|---|---|
| Main | 10 Wards | 200 | 10.10.0.0/24 | 254 | 10.10.0.1 | 10.10.0.10 |
| Main | 20 Clinics | 100 | 10.10.1.0/25 | 126 | 10.10.1.1 | 10.10.1.10 |
| Main | 30 Admin | 50 | 10.10.1.128/26 | 62 | 10.10.1.129 | 10.10.1.138 |
| Annex | 10 Wards | 100 | 10.20.0.0/25 | 126 | 10.20.0.1 | 10.20.0.10 |
| Annex | 20 Clinics | 50 | 10.20.0.128/26 | 62 | 10.20.0.129 | 10.20.0.138 |
| Annex | 30 Admin | 25 | 10.20.0.192/27 | 30 | 10.20.0.193 | 10.20.0.202 |

WAN link: 10.0.0.0/30 (MAIN-R1 10.0.0.1, ANNEX-R1 10.0.0.2). The test PCs are all on ASW1.

### Cabling

The same on both campuses.

| From | To | Purpose |
|---|---|---|
| R1 G0/0 | CORE1 F0/24 | 802.1Q trunk to the gateways |
| CORE1 G0/1-2 | CORE2 G0/1-2 | LACP EtherChannel (Po1) |
| CORE1 F0/1, F0/2 | ASW1, ASW2 F0/23 | Trunk uplinks |
| CORE2 F0/1, F0/2 | ASW1, ASW2 F0/24 | Trunk uplinks |

MAIN-R1 G0/1 connects to ANNEX-R1 G0/1.

### Design choices

- **VLSM:** each subnet is sized for its planned hosts, so larger departments get larger subnets.
- **Split root bridges:** CORE1 is root for Wards and Clinics, CORE2 for Admin, so both uplinks carry traffic. Each core is secondary for the other's VLANs.
- **LACP EtherChannel:** two core-to-core links act as one logical link, and one can fail without losing it.
- **Router-on-a-stick:** one router subinterface per VLAN provides the gateways.
- **Static routes:** each router reaches the other campus through one /23 summary.

### Results and evidence

- [Ping test table](outputs/00-ping-test-table.md): all 15 pairs passed
- [Root bridge, blocked port and EtherChannel proof](outputs/00-stp-etherchannel-proof.txt)
- [Packet Tracer file](project-task9.pkt)

| Device | Running config | Spanning tree | EtherChannel |
|---|---|---|---|
| MAIN-R1 | [config](configs/MAIN-R1.txt) | - | - |
| MAIN-CORE1 | [config](configs/MAIN-CORE1.txt) | [output](outputs/MAIN-CORE1-spanning-tree.txt) | [output](outputs/MAIN-CORE1-etherchannel.txt) |
| MAIN-CORE2 | [config](configs/MAIN-CORE2.txt) | [output](outputs/MAIN-CORE2-spanning-tree.txt) | [output](outputs/MAIN-CORE2-etherchannel.txt) |
| MAIN-ASW1 | [config](configs/MAIN-ASW1.txt) | [output](outputs/MAIN-ASW1-spanning-tree.txt) | - |
| MAIN-ASW2 | [config](configs/MAIN-ASW2.txt) | [output](outputs/MAIN-ASW2-spanning-tree.txt) | - |
| ANNEX-R1 | [config](configs/ANNEX-R1.txt) | - | - |
| ANNEX-CORE1 | [config](configs/ANNEX-CORE1.txt) | [output](outputs/ANNEX-CORE1-spanning-tree.txt) | [output](outputs/ANNEX-CORE1-etherchannel.txt) |
| ANNEX-CORE2 | [config](configs/ANNEX-CORE2.txt) | [output](outputs/ANNEX-CORE2-spanning-tree.txt) | [output](outputs/ANNEX-CORE2-etherchannel.txt) |
| ANNEX-ASW1 | [config](configs/ANNEX-ASW1.txt) | [output](outputs/ANNEX-ASW1-spanning-tree.txt) | - |
| ANNEX-ASW2 | [config](configs/ANNEX-ASW2.txt) | [output](outputs/ANNEX-ASW2-spanning-tree.txt) | - |

Switch config files also include `show vlan brief`. The text files were assembled from terminal output copied during the lab.

### Troubleshooting notes

- **All pings failed at first.** The router subinterfaces, VLANs and trunks were correct. `ipconfig` showed the PC had no IP address. Setting the PC addresses fixed it.
- **First ping sometimes lost one packet.** Repeating the ping returned 4 of 4.

### Known limits

- Each router connects only to CORE1, so CORE1 and the router are single points of failure for gateway traffic.
- On the Main campus, VLAN 1 (unused) did not converge as planned: MAIN-ASW2 reports itself as root, MAIN-CORE2 uses Fa0/2 instead of Po1 as its root port, and MAIN-ASW1 shows no root port. VLANs 10, 20 and 30 converged as designed.
