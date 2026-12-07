#!/bin/sh
# Runs inside the LXC rootfs chroot during the build.
set -e
export DEBIAN_FRONTEND=noninteractive

# Debian sources incl. updates and security, all components
rm -f /etc/apt/sources.list
cat > /etc/apt/sources.list.d/debian.sources <<SRC
Types: deb
URIs: http://deb.debian.org/debian
Suites: trixie trixie-updates
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

Types: deb
URIs: http://security.debian.org/debian-security
Suites: trixie-security
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
SRC

apt-get update
apt-get -y full-upgrade

# Docker from the official repository (same hook as the desktop ISO)
sh /tmp/0200-docker.hook.chroot

# Default language English; all other locales are available via locales-all
echo "LANG=en_US.UTF-8" > /etc/default/locale

# Login banner
cat > /etc/motd <<MOTD

  Kade OS Server (based on Debian 13 trixie)

  - Docker:   docker run hello-world  |  docker compose up -d
  - Kade AI:  kade-ai start   (your own private AI chat in the browser, port 3000)
  - Updates:  installed automatically every day (see /var/log/unattended-upgrades/)
  - Language: echo LANG=nl_NL.UTF-8 > /etc/default/locale  (then log in again)

MOTD
echo "Kade OS Server (based on Debian 13 trixie) \\n \\l" > /etc/issue

systemctl enable ssh.service cron.service unattended-upgrades.service

# Clean up: Proxmox sets hostname, network, resolv.conf and generates SSH host keys
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
rm -f /etc/ssh/ssh_host_*
: > /etc/machine-id
rm -f /var/lib/dbus/machine-id
