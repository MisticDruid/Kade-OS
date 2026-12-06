#!/bin/sh
# Build the ISO locally in a Debian trixie container (requires Docker).
# Usage: ./build.sh   -> builds mijn-debian-amd64.hybrid.iso
set -e
cd "$(dirname "$0")"

docker run --rm --privileged \
  -v "$PWD":/build -w /build \
  debian:trixie sh -c '
    set -e
    apt-get update
    apt-get install -y --no-install-recommends live-build debootstrap xorriso squashfs-tools cpio ca-certificates
    lb clean --purge || true
    lb config
    lb build
    chown -R '"$(id -u):$(id -g)"' /build
  '

ls -lh ./*.iso
