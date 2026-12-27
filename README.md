# CityCare Hospital: two-campus network with Rapid PVST+

Lab model of the Main and Annex campuses in Cisco Packet Tracer. All addresses are sample data.

## Topology

![Packet Tracer topology](topology.png)

```mermaid
graph TB
  subgraph MAIN
    MR[MAIN-R1] ---|"G0/0 to F0/24 trunk"| MC1[MAIN-CORE1]
    MC1 ===|"Po1 LACP G0/1-2"| MC2[MAIN-CORE2]
    MC1 ---|"F0/1 to F0/23"| MS1[MAIN-ASW1]
    MC1 ---|"F0/2 to F0/23"| MS2[MAIN-ASW2]
    MC2 ---|"F0/1 to F0/24"| MS1
    MC2 ---|"F0/2 to F0/24"| MS2
    MS1 --- MP["3 PCs: Wards, Clinics, Admin"]
  end
  subgraph ANNEX
    AR[ANNEX-R1] ---|"G0/0 to F0/24 trunk"| AC1[ANNEX-CORE1]
    AC1 ===|"Po1 LACP G0/1-2"| AC2[ANNEX-CORE2]
    AC1 ---|"F0/1 to F0/23"| AS1[ANNEX-ASW1]
    AC1 ---|"F0/2 to F0/23"| AS2[ANNEX-ASW2]
    AC2 ---|"F0/1 to F0/24"| AS1
    AC2 ---|"F0/2 to F0/24"| AS2
    AS1 --- AP["3 PCs: Wards, Clinics, Admin"]
  end
  MR ---|"G0/1 WAN 10.0.0.0/30"| AR
```

## VLAN matrix (both campuses)

| VLAN | Name | CORE1 | CORE2 | Access port on ASW1 and ASW2 |
|---|---|---|---|---|
| 10 | Wards | Root (4096) | Secondary (8192) | F0/1 |
| 20 | Clinics | Root (4096) | Secondary (8192) | F0/2 |
| 30 | Admin | Secondary (8192) | Root (4096) | F0/3 |

## Addressing table (VLSM)

| Campus | VLAN | Hosts planned | Subnet | Gateway | Test PC (on ASW1) |
|---|---|---|---|---|---|
| Main | 10 Wards | 200 | 10.10.0.0/24 | 10.10.0.1 | 10.10.0.10 |
| Main | 20 Clinics | 100 | 10.10.1.0/25 | 10.10.1.1 | 10.10.1.10 |
| Main | 30 Admin | 50 | 10.10.1.128/26 | 10.10.1.129 | 10.10.1.138 |
| Annex | 10 Wards | 100 | 10.20.0.0/25 | 10.20.0.1 | 10.20.0.10 |
| Annex | 20 Clinics | 50 | 10.20.0.128/26 | 10.20.0.129 | 10.20.0.138 |
| Annex | 30 Admin | 25 | 10.20.0.192/27 | 10.20.0.193 | 10.20.0.202 |

WAN link: 10.0.0.0/30 (MAIN-R1 10.0.0.1, ANNEX-R1 10.0.0.2).

## Design choices

- The two cores share root duty: CORE1 for Wards and Clinics, CORE2 for Admin.
- On each access switch, F0/24 blocks for VLANs 10 and 20, and F0/23 blocks for VLAN 30.
- LACP bundles two core-to-core links.
- Static routes connect the two campuses, each summarised as a /23.

## Known limits

- Each router connects only to CORE1, so CORE1 and the router are single points of failure for gateway traffic.
- On the Main campus, VLAN 1 (unused) did not converge as planned: MAIN-ASW2 reports itself as root, MAIN-CORE2 uses Fa0/2 instead of Po1 as its root port, and MAIN-ASW1 shows no root port. VLANs 10, 20 and 30 converged as designed.

## Evidence

- `configs/`: running config of all 10 devices, plus the VLAN list for MAIN-ASW1
- `outputs/`: spanning-tree, EtherChannel and ping results

The text files were assembled from terminal output copied during the lab.
