
# Answer key

Do not show this to the person being tested.

## Fault 1: Ward PC port shut down (Layer 1 Physical)

| Item | Detail |
|---|---|
| Change made | MAIN-ASW1: interface fa0/1 > shutdown |
| Check with | show ip interface brief |
| Fix | interface fa0/1 > no shutdown |
| Expected fix result | MAIN-WARDS pings 10.10.0.1 with replies and Fa0/1 shows up/up |
| Seen while broken | Fa0/1 administratively down; ping 0/4 |
| Seen after fix | Ward ping 4/4 |
| Evidence | [fault1.txt](outputs/fault1.txt) |

## Fault 2: Clinics VLAN removed from trunk (Layer 2 Data link)

| Item | Detail |
|---|---|
| Change made | MAIN-CORE1: interface fa0/24 > switchport trunk allowed vlan remove 20 |
| Check with | show interfaces trunk |
| Fix | interface fa0/24 > switchport trunk allowed vlan add 20 |
| Expected fix result | VLAN 20 is listed on the trunk again and MAIN-CLINICS pings 10.10.1.1 |
| Seen while broken | VLAN 20 missing; Clinics ping 0/3, Wards 4/4 |
| Seen after fix | Fa0/24 carries VLANs 1,10,20,30 (after-fault2.txt) |
| Evidence | [fault2.txt](outputs/fault2.txt) |

## Fault 3: Port security violation (Layer 2 Data link)

| Item | Detail |
|---|---|
| Change made | ANNEX-ADMIN MAC changed from 0009.7C95.55CA to 0000.1111.2222 |
| Check with | show port-security interface fa0/3 |
| Fix | Restore MAC; ANNEX-ASW1: interface fa0/3 > shutdown > no shutdown |
| Expected fix result | Port shows Secure-up and ANNEX-ADMIN pings 10.20.0.193 |
| Seen while broken | Secure-shutdown, 1 violation; ping 0/4 |
| Seen after fix | Ping 4/4 |
| Evidence | [fault3.txt](outputs/fault3.txt) |

## Fault 4: Static route removed (Layer 3 Network)

| Item | Detail |
|---|---|
| Change made | MAIN-R1: no ip route 10.20.0.0 255.255.254.0 10.0.0.2 |
| Check with | show ip route |
| Fix | ip route 10.20.0.0 255.255.254.0 10.0.0.2 |
| Expected fix result | Route to 10.20.0.0/23 is back and MAIN-WARDS pings 10.20.0.10 |
| Seen while broken | No Annex route; ping 0/4, local ping 4/4 |
| Seen after fix | Ping 4/4 |
| Evidence | [fault4.txt](outputs/fault4.txt) |

## Fault 5: Web traffic blocked by ACL (Layer 4 Transport)

| Item | Detail |
|---|---|
| Change made | MAIN-R1: ACL BLOCK-WEB (deny TCP 80) applied in on g0/0.10 |
| Check with | show access-lists |
| Fix | interface g0/0.10 > no ip access-group BLOCK-WEB in |
| Expected fix result | http://10.10.1.139 loads on MAIN-WARDS |
| Seen while broken | Ping 4/4; page Request Timeout; 32 deny matches |
| Seen after fix | No inbound ACL on G0/0.10 (after-fault5.txt); page loads (after-fault5-browser.png) |
| Evidence | [fault5.txt](outputs/fault5.txt) |
