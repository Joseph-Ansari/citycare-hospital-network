
# Troubleshooting log: CityCare Hospital

## Fix summary

| Fault | Command that fixed it |
|---|---|
| 1 | `interface fa0/1 > no shutdown` |
| 2 | `interface fa0/24 > switchport trunk allowed vlan add 20` |
| 3 | `interface fa0/3 > shutdown, no shutdown (approved MAC restored first)` |
| 4 | `ip route 10.20.0.0 255.255.254.0 10.0.0.2` |
| 5 | `interface g0/0.10 > no ip access-group BLOCK-WEB in` |

Final test: [outputs/final-test-table.md](outputs/final-test-table.md)

Outputs were copied from the Packet Tracer lab; long parts are shortened. Items marked **Not captured** have no output.

## Ticket 1: "The ward PC at Main has lost the network completely. It was fine earlier."

### Before: checks in layer order

#### Layer 1: Physical
MAIN-ASW1 (fault active)
```
MAIN-ASW1#show ip interface brief
Interface              IP-Address      OK? Method Status                Protocol
FastEthernet0/1        unassigned      YES manual administratively down down
FastEthernet0/2        unassigned      YES manual up                    up
FastEthernet0/3        unassigned      YES manual up                    up
FastEthernet0/4        unassigned      YES manual up                    up
FastEthernet0/5        unassigned      YES manual down                  down
FastEthernet0/6        unassigned      YES manual down                  down
FastEthernet0/7        unassigned      YES manual down                  down
FastEthernet0/8        unassigned      YES manual down                  down
FastEthernet0/9        unassigned      YES manual down                  down
FastEthernet0/10       unassigned      YES manual down                  down
FastEthernet0/11       unassigned      YES manual down                  down
FastEthernet0/12       unassigned      YES manual down                  down
FastEthernet0/13       unassigned      YES manual down                  down
FastEthernet0/14       unassigned      YES manual down                  down
FastEthernet0/15       unassigned      YES manual down                  down
FastEthernet0/16       unassigned      YES manual down                  down
FastEthernet0/17       unassigned      YES manual down                  down
FastEthernet0/18       unassigned      YES manual down                  down
FastEthernet0/19       unassigned      YES manual down                  down
FastEthernet0/20       unassigned      YES manual down                  down
FastEthernet0/21       unassigned      YES manual down                  down
FastEthernet0/22       unassigned      YES manual down                  down
FastEthernet0/23       unassigned      YES manual up                    up
FastEthernet0/24       unassigned      YES manual up                    up
GigabitEthernet0/1     unassigned      YES manual down                  down
GigabitEthernet0/2     unassigned      YES manual down                  down
Vlan1                  unassigned      YES manual administratively down down
```
MAIN-ASW1 (fault active)
```
MAIN-ASW1#show interfaces fa0/1
FastEthernet0/1 is administratively down, line protocol is down (disabled)
  Hardware is Lance, address is 000a.f3ad.ae01 (bia 000a.f3ad.ae01)
 BW 100000 Kbit, DLY 100 usec,
     reliability 255/255, txload 1/255, rxload 1/255
  Encapsulation ARPA, loopback not set
  Keepalive set (10 sec)
  Full-duplex, 100Mb/s
  input flow-control is off, output flow-control is off
  ARP type: ARPA, ARP Timeout 00:04:00
  Last input 00:00:08, output 00:00:05, output hang never
  Last clearing of "show interface" counters never
  Input queue: 0/75/0/0 (size/max/drops/flushes); Total output drops: 0
  Queueing strategy: fifo
  Output queue :0/40 (size/max)
  5 minute input rate 0 bits/sec, 0 packets/sec
  5 minute output rate 0 bits/sec, 0 packets/sec
     956 packets input, 193351 bytes, 0 no buffer
     Received 956 broadcasts, 0 runts, 0 giants, 0 throttles
     0 input errors, 0 CRC, 0 frame, 0 overrun, 0 ignored, 0 abort
     0 watchdog, 0 multicast, 0 pause input
     0 input packets with dribble condition detected
     2357 packets output, 263570 bytes, 0 underruns
     0 output errors, 0 collisions, 10 interface resets
     0 babbles, 0 late collision, 0 deferred
     0 lost carrier, 0 no carrier
     0 output buffer failures, 0 output buffers swapped out
```

#### Layer 2: Data link
**Not captured.**

#### Layer 3: Network
MAIN-WARDS (fault active)
```
C:\>ipconfig
FastEthernet0 Connection:(default port)
   IPv4 Address....................: 10.10.0.10
   Subnet Mask.....................: 255.255.255.0
   Default Gateway.................: 10.10.0.1
(IPv6 and Bluetooth lines omitted)
```
MAIN-WARDS (fault active)
```
C:\>ping 10.10.0.1

Request timed out.
Request timed out.
Request timed out.
Request timed out.

Ping statistics for 10.10.0.1:
    Packets: Sent = 4, Received = 0, Lost = 4 (100% loss),
```

#### Layer 4: Transport
**Not captured.**

![Red link while the port was down](outputs/fault1-topology.png)

### Root cause
MAIN-ASW1 Fa0/1 was shut down (Layer 1).

### One fix
```
interface fa0/1
 no shutdown
```

### After
```
C:\>ping 10.10.0.1
Reply from 10.10.0.1: bytes=32 time<1ms TTL=255
Reply from 10.10.0.1: bytes=32 time<1ms TTL=255
Reply from 10.10.0.1: bytes=32 time=12ms TTL=255
Reply from 10.10.0.1: bytes=32 time=10ms TTL=255
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
```

Show output after the fix (captured after all five faults were fixed):
```
MAIN-ASW1#show ip interface brief
Interface              IP-Address      OK? Method Status                Protocol
FastEthernet0/1        unassigned      YES manual up                    up
FastEthernet0/2        unassigned      YES manual up                    up
FastEthernet0/3        unassigned      YES manual up                    up
FastEthernet0/4        unassigned      YES manual up                    up
FastEthernet0/23        unassigned      YES manual up                    up
FastEthernet0/24        unassigned      YES manual up                    up
(unused ports omitted: down)
```

### Prevention
Alert on port down (SNMP/syslog). Config standard: label ports and log every shutdown.

## Ticket 2: "Nobody in Main Clinics can open anything. Wards next door are working."

### Before: checks in layer order

#### Layer 1: Physical
**Not captured.**

#### Layer 2: Data link
MAIN-CORE1 (fault active)
```
MAIN-CORE1#show interfaces trunk
Port        Mode         Encapsulation  Status        Native vlan
Po1         on           802.1q         trunking      1
Fa0/1       on           802.1q         trunking      1
Fa0/2       on           802.1q         trunking      1
Fa0/24      on           802.1q         trunking      1

Port        Vlans allowed on trunk
Po1         1-1005
Fa0/1       1-1005
Fa0/2       1-1005
Fa0/24      1-19,21-1005

Port        Vlans allowed and active in management domain
Po1         1,10,20,30
Fa0/1       1,10,20,30
Fa0/2       1,10,20,30
Fa0/24      1,10,30

Port        Vlans in spanning tree forwarding state and not pruned
Po1         1,10,20,30
Fa0/1       1,10,20,30
Fa0/2       1,10,20,30
Fa0/24      1,10,30
```
MAIN-CORE1 (fault active)
```
MAIN-CORE1#show vlan brief

VLAN Name                             Status    Ports
---- -------------------------------- --------- -------------------------------
1    default                          active    Fa0/3, Fa0/4, Fa0/5, Fa0/6
                                                Fa0/7, Fa0/8, Fa0/9, Fa0/10
                                                Fa0/11, Fa0/12, Fa0/13, Fa0/14
                                                Fa0/15, Fa0/16, Fa0/17, Fa0/18
                                                Fa0/19, Fa0/20, Fa0/21, Fa0/22
                                                Fa0/23
10   Wards                            active
20   Clinics                          active
30   Admin                            active
1002 fddi-default                     active
1003 token-ring-default               active
1004 fddinet-default                  active
1005 trnet-default                    active
```

#### Layer 3: Network
MAIN-CLINICS (fault active)
```
C:\>ping 10.10.1.1

Request timed out.
Request timed out.

Ping statistics for 10.10.1.1:
    Packets: Sent = 3, Received = 0, Lost = 3 (100% loss),
Control-C
```
MAIN-WARDS (fault active, not affected)
```
C:\>ping 10.10.0.1

Reply from 10.10.0.1: bytes=32 time<1ms TTL=255
Reply from 10.10.0.1: bytes=32 time<1ms TTL=255
Reply from 10.10.0.1: bytes=32 time=12ms TTL=255
Reply from 10.10.0.1: bytes=32 time=10ms TTL=255

Ping statistics for 10.10.0.1:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
```

#### Layer 4: Transport
**Not captured.**

### Root cause
VLAN 20 was removed from the trunk on MAIN-CORE1 Fa0/24 (Layer 2).

### One fix
```
interface fa0/24
 switchport trunk allowed vlan add 20
```

### After
Final test: MAIN-WARDS pinged the Main Clinics PC 10.10.1.10, 4/4. A ping from MAIN-CLINICS itself was not captured.

Show output after the fix (captured after all five faults were fixed):
```
MAIN-CORE1#show interfaces trunk
Port        Vlans allowed on trunk
Po1         1-1005
Fa0/1       1-1005
Fa0/2       1-1005
Fa0/24      1-1005
Port        Vlans allowed and active in management domain
Fa0/24      1,10,20,30
Port        Vlans in spanning tree forwarding state and not pruned
Fa0/24      1,10,20,30
(other lines omitted)
```

### Prevention
Config standard: a documented VLAN list per trunk, checked against the running config daily.

## Ticket 3: "We changed something on the Annex admin desk and now the computer will not connect."

### Before: checks in layer order

#### Layer 1: Physical
ANNEX-ASW1 (fault active)
```
ANNEX-ASW1#show ip interface brief
Interface              IP-Address      OK? Method Status                Protocol
FastEthernet0/1        unassigned      YES manual up                    up
FastEthernet0/2        unassigned      YES manual up                    up
FastEthernet0/3        unassigned      YES manual down                  down
FastEthernet0/4        unassigned      YES manual down                  down
FastEthernet0/5        unassigned      YES manual down                  down
FastEthernet0/6        unassigned      YES manual down                  down
FastEthernet0/7        unassigned      YES manual down                  down
FastEthernet0/8        unassigned      YES manual down                  down
FastEthernet0/9        unassigned      YES manual down                  down
FastEthernet0/10       unassigned      YES manual down                  down
FastEthernet0/11       unassigned      YES manual down                  down
FastEthernet0/12       unassigned      YES manual down                  down
FastEthernet0/13       unassigned      YES manual down                  down
FastEthernet0/14       unassigned      YES manual down                  down
FastEthernet0/15       unassigned      YES manual down                  down
FastEthernet0/16       unassigned      YES manual down                  down
FastEthernet0/17       unassigned      YES manual down                  down
FastEthernet0/18       unassigned      YES manual down                  down
FastEthernet0/19       unassigned      YES manual down                  down
FastEthernet0/20       unassigned      YES manual down                  down
FastEthernet0/21       unassigned      YES manual down                  down
(listing continues; rest not captured)
```

#### Layer 2: Data link
ANNEX-ASW1 (fault active)
```
ANNEX-ASW1#show port-security interface fa0/3
Port Security              : Enabled
Port Status                : Secure-shutdown
Violation Mode             : Shutdown
Aging Time                 : 0 mins
Aging Type                 : Absolute
SecureStatic Address Aging : Disabled
Maximum MAC Addresses      : 1
Total MAC Addresses        : 1
Configured MAC Addresses   : 0
Sticky MAC Addresses       : 1
Last Source Address:Vlan   : 0000.1111.2222:30
Security Violation Count   : 1
```

#### Layer 3: Network
ANNEX-ADMIN (fault active)
```
C:\>ipconfig /all
FastEthernet0 Connection:(default port)
   Physical Address................: 0000.1111.2222
   IPv4 Address....................: 10.20.0.202
   Subnet Mask.....................: 255.255.255.224
   Default Gateway.................: 10.20.0.193
(IPv6, DHCP, DNS and Bluetooth lines omitted)
```
ANNEX-ADMIN (fault active)
```
C:\>ping 10.20.0.193

Request timed out.
Request timed out.
Request timed out.
Request timed out.

Ping statistics for 10.20.0.193:
    Packets: Sent = 4, Received = 0, Lost = 4 (100% loss),
```

#### Layer 4: Transport
**Not captured.**

### Root cause
An unknown MAC address caused a port security violation on ANNEX-ASW1 Fa0/3 (Layer 2).

### One fix
```
interface fa0/3
 shutdown
 no shutdown
(after putting back the approved MAC 0009.7C95.55CA)
```

### After
```
C:\>ping 10.20.0.193

Reply from 10.20.0.193: bytes=32 time<1ms TTL=255
Reply from 10.20.0.193: bytes=32 time<1ms TTL=255
Reply from 10.20.0.193: bytes=32 time=1ms TTL=255
Reply from 10.20.0.193: bytes=32 time=13ms TTL=255

Ping statistics for 10.20.0.193:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
```

Show output after the fix (captured after all five faults were fixed):
```
ANNEX-ASW1#show port-security interface fa0/3
Port Security              : Enabled
Port Status                : Secure-up
Violation Mode             : Shutdown
Maximum MAC Addresses      : 1
Sticky MAC Addresses       : 1
Last Source Address:Vlan   : 0009.7C95.55CA:30
Security Violation Count   : 0
(other lines omitted)
```

### Prevention
Syslog/SNMP alert on security violations. Standard: register PC or MAC changes first.

## Ticket 4: "From Main we cannot reach anyone at the Annex. Our own site seems fine."

### Before: checks in layer order

#### Layer 1: Physical
**Not captured.**

#### Layer 2: Data link
**Not captured.**

#### Layer 3: Network
MAIN-R1 (fault active)
```
MAIN-R1#show ip route
Codes: L - local, C - connected, S - static, R - RIP, M - mobile, B - BGP
       D - EIGRP, EX - EIGRP external, O - OSPF, IA - OSPF inter area
       N1 - OSPF NSSA external type 1, N2 - OSPF NSSA external type 2
       E1 - OSPF external type 1, E2 - OSPF external type 2, E - EGP
       i - IS-IS, L1 - IS-IS level-1, L2 - IS-IS level-2, ia - IS-IS inter area
       * - candidate default, U - per-user static route, o - ODR
       P - periodic downloaded static route

Gateway of last resort is not set

     10.0.0.0/8 is variably subnetted, 8 subnets, 5 masks
C       10.0.0.0/30 is directly connected, GigabitEthernet0/1
L       10.0.0.1/32 is directly connected, GigabitEthernet0/1
C       10.10.0.0/24 is directly connected, GigabitEthernet0/0.10
L       10.10.0.1/32 is directly connected, GigabitEthernet0/0.10
C       10.10.1.0/25 is directly connected, GigabitEthernet0/0.20
L       10.10.1.1/32 is directly connected, GigabitEthernet0/0.20
C       10.10.1.128/26 is directly connected, GigabitEthernet0/0.30
L       10.10.1.129/32 is directly connected, GigabitEthernet0/0.30
```
MAIN-WARDS (fault active)
```
C:\>ping 10.20.0.10

Reply from 10.10.0.1: Destination host unreachable.
Request timed out.
Reply from 10.10.0.1: Destination host unreachable.
Reply from 10.10.0.1: Destination host unreachable.

Ping statistics for 10.20.0.10:
    Packets: Sent = 4, Received = 0, Lost = 4 (100% loss),
```
MAIN-WARDS (fault active)
```
C:\>tracert 10.20.0.10

Tracing route to 10.20.0.10 over a maximum of 30 hops:

  1   0 ms      0 ms      0 ms      10.10.0.1
  2   0 ms      *         1 ms      10.10.0.1
  3   *         0 ms      *         Request timed out.
  4   0 ms      *         0 ms      10.10.0.1
  5   *         1 ms      *         Request timed out.
  6   0 ms      *         1 ms      10.10.0.1
  7   *         0 ms      *         Request timed out.
  8   0 ms      *         0 ms      10.10.0.1
  9
Control-C
```
MAIN-WARDS (fault active)
```
C:\>ping 10.10.1.10

Reply from 10.10.1.10: bytes=32 time<1ms TTL=127
Reply from 10.10.1.10: bytes=32 time=1ms TTL=127
Reply from 10.10.1.10: bytes=32 time=1ms TTL=127
Reply from 10.10.1.10: bytes=32 time<1ms TTL=127

Ping statistics for 10.10.1.10:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
```

#### Layer 4: Transport
**Not captured.**

### Root cause
The static route to 10.20.0.0/23 was missing on MAIN-R1 (Layer 3).

### One fix
```
ip route 10.20.0.0 255.255.254.0 10.0.0.2
```

### After
```
C:\>ping 10.20.0.10

Reply from 10.20.0.10: bytes=32 time<1ms TTL=126
Reply from 10.20.0.10: bytes=32 time=1ms TTL=126
Reply from 10.20.0.10: bytes=32 time<1ms TTL=126
Reply from 10.20.0.10: bytes=32 time<1ms TTL=126

Ping statistics for 10.20.0.10:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
```

Show output after the fix (captured after all five faults were fixed):
```
MAIN-R1#show ip route
Gateway of last resort is not set
     10.0.0.0/8 is variably subnetted, 9 subnets, 6 masks
C       10.0.0.0/30 is directly connected, GigabitEthernet0/1
L       10.0.0.1/32 is directly connected, GigabitEthernet0/1
C       10.10.0.0/24 is directly connected, GigabitEthernet0/0.10
L       10.10.0.1/32 is directly connected, GigabitEthernet0/0.10
C       10.10.1.0/25 is directly connected, GigabitEthernet0/0.20
L       10.10.1.1/32 is directly connected, GigabitEthernet0/0.20
C       10.10.1.128/26 is directly connected, GigabitEthernet0/0.30
L       10.10.1.129/32 is directly connected, GigabitEthernet0/0.30
S       10.20.0.0/23 [1/0] via 10.0.0.2
(code legend omitted)
```

### Prevention
Monitor a ping from Main to an Annex gateway. Standard: check required routes after every change.

## Ticket 5: "The patient records page will not load on the Main ward PC, although IT says the server is up."

### Before: checks in layer order

#### Layer 1: Physical
**Not captured.**

#### Layer 2: Data link
**Not captured.**

#### Layer 3: Network
MAIN-WARDS (fault active)
```
C:\>ping 10.10.1.139

Reply from 10.10.1.139: bytes=32 time<1ms TTL=127
Reply from 10.10.1.139: bytes=32 time<1ms TTL=127
Reply from 10.10.1.139: bytes=32 time<1ms TTL=127
Reply from 10.10.1.139: bytes=32 time=1ms TTL=127

Ping statistics for 10.10.1.139:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),

Web Browser, http://10.10.1.139: "Request Timeout" (see fault5-browser.png)
```

#### Layer 4: Transport
MAIN-R1 (fault active)
```
MAIN-R1#show access-lists
Extended IP access list BLOCK-WEB
    10 deny tcp 10.10.0.0 0.0.0.255 host 10.10.1.139 eq www (32 match(es))
    20 permit ip any any (4 match(es))
```
MAIN-R1 (fault active)
```
MAIN-R1#show ip interface g0/0.10
GigabitEthernet0/0.10 is up, line protocol is up (connected)
  Internet address is 10.10.0.1/24
  Outgoing access list is not set
  Inbound  access list is BLOCK-WEB
(other lines omitted)
```

![Page timeout while the ACL was applied](outputs/fault5-browser.png)

### Root cause
ACL BLOCK-WEB on MAIN-R1 G0/0.10 denied TCP 80 to the server (Layer 4).

### One fix
```
interface g0/0.10
 no ip access-group BLOCK-WEB in
```

### After
After removing the ACL, `http://10.10.1.139` loads again on MAIN-WARDS (before: Request Timeout). Screenshot taken after all five faults were fixed.

![Records page loads after the fix](outputs/after-fault5-browser.png)

Show output after the fix (captured after all five faults were fixed):
```
MAIN-R1#show ip interface g0/0.10
GigabitEthernet0/0.10 is up, line protocol is up (connected)
  Internet address is 10.10.0.1/24
  Outgoing access list is not set
  Inbound  access list is not set
(other lines omitted)
```

### Prevention
Monitor the web page with an HTTP check, not only ping. Review and test every ACL change.
