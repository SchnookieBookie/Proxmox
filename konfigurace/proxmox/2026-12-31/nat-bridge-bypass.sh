#!/bin/sh
R="-m physdev --physdev-is-bridged -j ACCEPT"
sleep 15
while iptables -t nat -D POSTROUTING $R 2>/dev/null; do :; done
iptables -t nat -I POSTROUTING 1 $R
