#!/usr/bin/env bash
# Install and bootstrap CFEngine in every running LXC container on this
# Proxmox host that doesn't have it yet. Run by role_proxmox.
#
#   bootstrap-lxc-guests.sh HUB VERSION GUEST_SCRIPT
#
# Containers tagged "no-cfengine" in Proxmox are skipped, as are
# non-Debian-based ones. Already bootstrapped containers cost one
# `pct exec test` each.
set -uo pipefail

hub="$1"
version="$2"
guest_script="$3"

for id in $(/usr/sbin/pct list | awk 'NR > 1 && $2 == "running" { print $1 }'); do
	if /usr/sbin/pct config "$id" | grep -qE '^tags:.*\bno-cfengine\b'; then
		continue
	fi
	if /usr/sbin/pct exec "$id" -- test -x /var/cfengine/bin/cf-agent; then
		continue
	fi
	if ! /usr/sbin/pct exec "$id" -- test -r /etc/debian_version; then
		echo "CT $id: not Debian-based, skipping"
		continue
	fi
	echo "CT $id: installing CFEngine $version and bootstrapping to $hub"
	if ! /usr/sbin/pct exec "$id" -- bash -s -- "$hub" "$version" <"$guest_script"; then
		echo "CT $id: bootstrap failed" >&2
	fi
done
