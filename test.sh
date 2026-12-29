#!/bin/bash
# Run on the Ubuntu test VM: sudo bash test.sh
IF=$(ip route | awk '/^default/{print $5; exit}')
[ -z "$IF" ] && { echo "No network interface found"; exit 1; }
t() { # namespace target
  if ip netns exec $1 timeout 5 bash -c "</dev/tcp/$2/443" 2>/dev/null; then r=ALLOWED; else r=BLOCKED; fi
  echo "$1 -> $2:443  $r"
}
for s in wards:10 clinics:20 admin:30 guest:40; do
  n=${s%:*}; v=${s#*:}
  ip netns del $n 2>/dev/null
  ip netns add $n
  ip link add link $IF name vl$v type vlan id $v
  ip link set vl$v netns $n
  ip -n $n addr add 172.16.$v.10/24 dev vl$v
  ip -n $n link set vl$v up
  ip -n $n route add default via 172.16.$v.1
done
sleep 3
for n in wards clinics admin guest; do t $n 1.1.1.1; done
t guest 172.16.30.1
