#!/usr/bin/env sh
set -eux

pacman -Fy

mkdir -p /tmp/pacman-download-updates
ln -fs /var/lib/pacman/local /tmp/pacman-download-updates
pacman -Syuw --noconfirm \
	--logfile /dev/null \
	--dbpath /tmp/pacman-download-updates
