# CityCare Hospital: two-campus network with Rapid PVST+

A Cisco Packet Tracer lab of a hospital network with a Main campus and an Annex. Each campus has separate VLANs for Wards, Clinics and Admin, two core switches and two access switches. All addresses and host counts are sample values.

## Contents

- [Topology](#topology)
- [VLAN matrix](#vlan-matrix)
- [Addressing table](#addressing-table)
- [Cabling](#cabling)
- [Design choices](#design-choices)
- [Results and evidence](#results-and-evidence)
- [Troubleshooting notes](#troubleshooting-notes)
- [Known limits](#known-limits)

## Topology

![Packet Tracer topology](topology.png)

Summary drawing (its host counts are usable addresses per subnet, not planned hosts):

![Summary drawing](citycare-topology.png)

Each campus has 1 Cisco 2911 router, 4 Cisco 2960 switches and 3 test PCs.

## VLAN matrix

The same on both campuses.

| VLAN | Name | CORE1 | CORE2 | Access port (ASW1 and ASW2) | Blocked on access switches |
|---|---|---|---|---|---|
| 10 | Wards | Root (4096) | Secondary (8192) | F0/1 | F0/24 |
| 20 | Clinics | Root (4096) | Secondary (8192) | F0/2 | F0/24 |
| 30 | Admin | Secondary (8192) | Root (4096) | F0/3 | F0/23 |

## Addressing table

| Campus | VLAN | Hosts planned | Subnet | Usable | Gateway | Test PC |
|---|---|---|---|---|---|---|
| Main | 10 Wards | 200 | 10.10.0.0/24 | 254 | 10.10.0.1 | 10.10.0.10 |
| Main | 20 Clinics | 100 | 10.10.1.0/25 | 126 | 10.10.1.1 | 10.10.1.10 |
| Main | 30 Admin | 50 | 10.10.1.128/26 | 62 | 10.10.1.129 | 10.10.1.138 |
| Annex | 10 Wards | 100 | 10.20.0.0/25 | 126 | 10.20.0.1 | 10.20.0.10 |
| Annex | 20 Clinics | 50 | 10.20.0.128/26 | 62 | 10.20.0.129 | 10.20.0.138 |
| Annex | 30 Admin | 25 | 10.20.0.192/27 | 30 | 10.20.0.193 | 10.20.0.202 |

WAN link: 10.0.0.0/30 (MAIN-R1 10.0.0.1, ANNEX-R1 10.0.0.2). The test PCs are all on ASW1.

## Cabling

The same on both campuses.

| From | To | Purpose |
|---|---|---|
| R1 G0/0 | CORE1 F0/24 | 802.1Q trunk to the gateways |
| CORE1 G0/1-2 | CORE2 G0/1-2 | LACP EtherChannel (Po1) |
| CORE1 F0/1, F0/2 | ASW1, ASW2 F0/23 | Trunk uplinks |
| CORE2 F0/1, F0/2 | ASW1, ASW2 F0/24 | Trunk uplinks |

MAIN-R1 G0/1 connects to ANNEX-R1 G0/1.

## Design choices

- **VLSM:** each subnet is sized for its planned hosts, so larger departments get larger subnets.
- **Split root bridges:** CORE1 is root for Wards and Clinics, CORE2 for Admin, so both uplinks carry traffic. Each core is secondary for the other's VLANs.
- **LACP EtherChannel:** two core-to-core links act as one logical link, and one can fail without losing it.
- **Router-on-a-stick:** one router subinterface per VLAN provides the gateways.
- **Static routes:** each router reaches the other campus through one /23 summary.

## Results and evidence

- [Ping test table](outputs/00-ping-test-table.md): all 15 pairs passed
- [Root bridge, blocked port and EtherChannel proof](outputs/00-stp-etherchannel-proof.txt)
- [Packet Tracer file](project.pkt)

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

## Troubleshooting notes

- **All pings failed at first.** The router subinterfaces, VLANs and trunks were correct. `ipconfig` showed the PC had no IP address. Setting the PC addresses fixed it.
- **First ping sometimes lost one packet.** Repeating the ping returned 4 of 4.

## Known limits

- Each router connects only to CORE1, so CORE1 and the router are single points of failure for gateway traffic.
- On the Main campus, VLAN 1 (unused) did not converge as planned: MAIN-ASW2 reports itself as root, MAIN-CORE2 uses Fa0/2 instead of Po1 as its root port, and MAIN-ASW1 shows no root port. VLANs 10, 20 and 30 converged as designed.
