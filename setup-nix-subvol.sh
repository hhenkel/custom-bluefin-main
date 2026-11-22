#!/usr/bin/env bash
set -euo pipefail

# Exit if /var/nix is already a Btrfs subvolume (inode 256)
if [ "$(stat -f -c %T /var 2>/dev/null)" = "btrfs" ] && [ "$(stat -c %i /var/nix 2>/dev/null)" = "256" ]; then
    exit 0
fi

# If /var/nix exists as an empty directory, remove it so btrfs can create a subvolume
if [ -d /var/nix ] && [ -z "$(ls -A /var/nix)" ]; then
    rmdir /var/nix
fi

# Create the subvolume directly inside /var
if [ ! -e /var/nix ]; then
    btrfs subvolume create /var/nix
    restorecon -RF /var/nix || true
fi
