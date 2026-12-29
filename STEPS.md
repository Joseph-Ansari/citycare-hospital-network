# Steps (do not upload this file)
1. Upload everything else to citycare-hospital-network.
2. OPNsense (https://192.168.1.1):
   - Interfaces > Devices > VLAN: add tags 10, 20, 30, 40 on em0.
   - Interfaces > Assignments: add all four, name them WARDS, CLINICS, ADMIN, GUEST.
   - Open each: Enable, Static IPv4, address from README (/24). Save, Apply.
3. Firewall > Aliases: PRIVATE, type Network(s), the three ranges in README.
4. Firewall > Rules: add the 7 rules in README order. Direction in, IPv4, protocol any, Log ticked. Apply.
5. Firewall > NAT > Outbound: keep Automatic.
6. Ubuntu terminal:
   wget https://raw.githubusercontent.com/Joseph-Ansari/citycare-hospital-network/main/test.sh
   sudo bash test.sh
7. Send 5 screenshots: test output, Firewall > Log Files > Live View, rules, interfaces, NAT.
