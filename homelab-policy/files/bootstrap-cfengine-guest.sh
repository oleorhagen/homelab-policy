#!/usr/bin/env bash
# Runs inside a container (piped in by bootstrap-lxc-guests.sh): install
# CFEngine Community from the official apt repository and bootstrap to HUB.
#
#   bash -s -- HUB VERSION
#
# The repository is set up with a keyring and signed-by, since the official
# quick-install script relies on apt-key, which Debian 13 no longer has.
set -euo pipefail

hub="$1"
version="$2"
repo="https://cfengine-package-repos.s3.amazonaws.com"
keyring="/usr/share/keyrings/cfengine-community.gpg"

export DEBIAN_FRONTEND=noninteractive LC_ALL=C

apt-get -q update
apt-get -q install -y curl gpg ca-certificates
curl -fsSL "$repo/pub/gpg.key" | gpg --dearmor --yes -o "$keyring"
echo "deb [signed-by=$keyring] $repo/pub/apt/packages stable main" \
	>/etc/apt/sources.list.d/cfengine-community.list
apt-get -q update
apt-get -q install -y "cfengine-community=$version"

/var/cfengine/bin/cf-agent --bootstrap "$hub"
