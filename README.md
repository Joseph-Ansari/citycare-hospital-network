# CityCare Hospital: five injected faults (Task 10)

A fault-finding test built on the two-campus network from the previous task.

- [troubleshooting.md](troubleshooting.md): user complaints only (give this to the person being tested)
- [faults.md](faults.md): answer key with causes and fixes
- [configs/](configs/): working configs
- [outputs/](outputs/): show output captured while each fault was active

## Baseline changes since the previous task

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

## Reproducing a fault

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

## Network

Screenshot taken with fault 1 active (red link at MAIN-WARDS).

![Topology with fault 1 active](outputs/fault1-topology.png)

## Test flow

```mermaid
flowchart LR
  A[Open baseline.pkt] --> B[Inject one fault] --> C[Capture output] --> D[Apply fix] --> E[Test again] --> F[Close without saving]
```

## Results

| # | Fault | Layer | While broken | After fix |
|---|---|---|---|---|
| 1 | Ward PC port shut down | 1 Physical | Fa0/1 administratively down; ping 0/4 | Ward ping 4/4 |
| 2 | Clinics VLAN removed from trunk | 2 Data link | VLAN 20 missing; Clinics ping 0/3, Wards 4/4 | Not captured |
| 3 | Port security violation | 2 Data link | Secure-shutdown, 1 violation; ping 0/4 | Ping 4/4 |
| 4 | Static route removed | 3 Network | No Annex route; ping 0/4, local ping 4/4 | Ping 4/4 |
| 5 | Web traffic blocked by ACL | 4 Transport | Ping 4/4; page Request Timeout; 32 deny matches | Not captured |

Healthy checks: [outputs/00-baseline.txt](outputs/00-baseline.txt). Text outputs were copied from the lab terminal, and long parts are shortened.

### Fault 5 browser result

![Request Timeout](outputs/fault5-browser.png)
