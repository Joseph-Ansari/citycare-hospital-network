
# What to paste into each file

With the fault active, copy the commands and their output into the file named below.

| File | On the PC | On the device |
|---|---|---|
| fault1.txt | `ipconfig`, `ping 10.10.0.1` | MAIN-ASW1: `show ip interface brief`, `show interfaces fa0/1` |
| fault2.txt | MAIN-CLINICS: `ping 10.10.1.1` | MAIN-CORE1: `show interfaces trunk`, `show vlan brief` |
| fault3.txt | ANNEX-ADMIN: `ipconfig /all`, `ping 10.20.0.193` | ANNEX-ASW1: `show port-security interface fa0/3`, `show ip interface brief` |
| fault4.txt | MAIN-WARDS: `ping 10.20.0.10`, `tracert 10.20.0.10` | MAIN-R1: `show ip route` |
| fault5.txt | MAIN-WARDS: `ping 10.10.1.139`, browser to `http://10.10.1.139` (describe what you see) | MAIN-R1: `show access-lists`, `show ip interface g0/0.10` |
