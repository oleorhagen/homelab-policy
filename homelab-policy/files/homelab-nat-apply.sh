#!/bin/sh
# Loads pm1's port forwarding into 10.10.10.0/24 from /etc/homelab/nat.rules
# (rendered by CFEngine, role_proxmox). Run by homelab-nat.service at boot and
# by CFEngine whenever the rules change.
#
# Only the HOMELAB-* chains are touched: declaring a chain in an
# iptables-restore file flushes it, and --noflush leaves every other chain
# (Tailscale's ts-*, Docker, the Proxmox firewall) alone. The whole nat table
# update is one atomic commit, so traffic never sees a half-written rule set.
#
# pm1 uses the legacy iptables backend (as does Tailscale), so this stays on
# iptables rather than nftables: mixing both for NAT makes rule order ambiguous.
set -eu

RULES=/etc/homelab/nat.rules

sysctl -qw net.ipv4.ip_forward=1
iptables-restore --noflush < "$RULES"

# Jump into our chains first. Inserting at position 1 also means these win
# over any leftover hand-made DNAT rules further down until the next reboot.
for chain in PREROUTING POSTROUTING; do
  iptables -t nat -C "$chain" -j "HOMELAB-$chain" 2>/dev/null ||
    iptables -t nat -I "$chain" 1 -j "HOMELAB-$chain"
done
