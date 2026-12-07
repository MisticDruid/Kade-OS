#!/bin/sh
# Build the Kade OS Server LXC template (Proxmox) in a Debian trixie container.
# Requires Docker. Output: kade-os-server_13_amd64.tar.zst
set -e
cd "$(dirname "$0")"

docker run --rm --privileged \
  -v "$PWD":/build -w /build \
  debian:trixie sh -c '
    set -e
    apt-get update
    apt-get install -y --no-install-recommends debootstrap zstd ca-certificates
    R=/tmp/rootfs
    PKGS=$(grep -v "^#" lxc/packages.txt | grep . | paste -sd, -)
    debootstrap --variant=minbase --components=main,contrib,non-free-firmware \
      --include="$PKGS" trixie "$R" http://deb.debian.org/debian

    # Prepare chroot
    cp /etc/resolv.conf "$R/etc/resolv.conf"
    printf "#!/bin/sh\nexit 101\n" > "$R/usr/sbin/policy-rc.d"; chmod +x "$R/usr/sbin/policy-rc.d"
    mount -t proc proc "$R/proc"; mount -t sysfs sys "$R/sys"; mount --bind /dev "$R/dev"; mount --bind /dev/pts "$R/dev/pts"

    # Shared config with the desktop ISO: automatic updates
    cp config/includes.chroot/etc/apt/apt.conf.d/20auto-upgrades \
       config/includes.chroot/etc/apt/apt.conf.d/52kade-os-updates "$R/etc/apt/apt.conf.d/"
    # Shared with the desktop ISO: Kade AI (private AI chat with Docker)
    install -m 755 config/includes.chroot/usr/local/bin/kade-ai "$R/usr/local/bin/kade-ai"
    cp config/hooks/normal/0200-docker.hook.chroot lxc/setup.sh "$R/tmp/"
    chroot "$R" sh /tmp/setup.sh

    umount "$R/dev/pts" "$R/dev" "$R/sys" "$R/proc"
    rm -f "$R/usr/sbin/policy-rc.d"
    : > "$R/etc/resolv.conf"

    tar --numeric-owner -C "$R" -cf - . | zstd -19 -T0 > kade-os-server_13_amd64.tar.zst
    chown '"$(id -u):$(id -g)"' kade-os-server_13_amd64.tar.zst
  '
ls -lh kade-os-server_13_amd64.tar.zst
