#!/usr/bin/env bash
set -eu -o pipefail

GROUP=(
	tree-sitter-grammars
)

EXPLICIT=(
	alacritty
	ansible
	ansible-lint
	bat
	btop
	chromium
	dash
	ddcutil
	difftastic
	dive # explore container layers
	dust
	eza
	fd
	file-roller # archives
	fish
	flatpak
	fzf
	gdm
	git
	gnome-backgrounds
	gnome-calculator
	gnome-characters
	gnome-console
	gnome-disk-utility
	gnome-power-manager
	gnome-screenshot
	gnome-shell-extension-caffeine
	gnome-software
	gnome-sudoku
	gnome-text-editor
	gnome-themes-extra # Adwaita-dark
	guvcview
	htop
	hugo
	hyperfine
	impression
	kicad
	libreoffice-fresh
	lostfiles
	loupe # image viewer
	miniserve
	moreutils # sponge
	mqttui
	mumble
	nautilus
	neovim
	networkmanager
	newsflash
	nmap
	npm
	nvm
	opendoas
	openssh
	papers
	pdfpc
	pkgstats
	platformio-core
	podman
	resources
	ripgrep
	ripgrep-all
	rpi-imager
	shfmt
	starship
	syncthing
	tealdeer # tldr
	teamtype
	telegram-desktop
	texlive-langenglish
	texlive-langgerman
	texlive-meta
	thermald
	time # builtins dont have --format
	tinyxxd
	tmux
	tokei
	tree-sitter-cli
	xorg-xeyes # easily know which windows are still X11
	zed
	zram-generator
	zsh-completions
	zsh-history-substring-search
	zsh-syntax-highlighting

	# arch base
	base
	base-devel
	efibootmgr
	man-db
	man-pages
	pacman-contrib

	# languages
	hunspell-de
	hunspell-en_gb
	hunspell-en_us
	hyphen-de
	hyphen-en
	languagetool
	mythes-de
	mythes-en
	typos

	# fonts
	noto-fonts-emoji # emoji support (in terminal, notifications, ...)
	otf-atkinson-hyperlegible
	ttf-atkinson-hyperlegible
	ttf-dejavu
	ttf-firacode-nerd

	# picture
	d2
	gimp
	gnuplot
	graphviz
	imagemagick
	inkscape
	oxipng

	# audio / video
	ffmpeg
	helvum
	kid3-qt
	mpc
	mpd
	mpd-mpris
	mpv
	mpv-mpris
	yt-dlp

	# data
	fx
	yq # and thereby jq

	# network
	bind
	curl
	dog
	rsync
	wget
	whois

	# programming Rust
	rustup
	cargo-audit
	cargo-deb
	cargo-expand
	cargo-flamegraph
	cargo-hack
	cargo-llvm-cov
	cargo-msrv
	cargo-public-api
	cargo-semver-checks
	cargo-show-asm
	cargo-sort
	cargo-spellcheck
	cross

	# Browser
	firefox
	firefox-dark-reader
	firefox-ublock-origin
	## https://addons.mozilla.org/firefox/addon/clearurls/
	## https://addons.mozilla.org/firefox/addon/languagetool/
	## https://addons.mozilla.org/firefox/addon/sponsorblock/
)

DEPS=(
	bash-completion
	crun
	dart-sass
	dbus-broker-units
	dosfstools
	fprintd
	gnome-control-center
	gnome-keyring
	gst-plugin-pipewire
	jre-openjdk # mainly for languagetool
	kicad-library
	kicad-library-3d
	libmythes # thesaurus
	linux
	linux-firmware
	lm_sensors
	ntfsprogs
	platformio-core-udev
	power-profiles-daemon
	qt5-wayland
	qt6-wayland
	trash-cli
	udisks2-btrfs
	xdg-utils # xdg-open
	yt-dlp-ejs

	# Audio / Video Tools
	pipewire-jack
	pipewire-pulse
	pipewire-v4l2
	pipewire-zeroconf
	python-mutagen
	wireplumber

	# file-roller optionals
	7zip
	# lrzip
	# squashfs-tools
	# unace
	# unrar
	unzip
	zip

	# remote locations
	gvfs-afc
	gvfs-goa
	gvfs-gphoto2
	gvfs-smb
)

if grep -Eq "^\[multilib\]" /etc/pacman.conf; then
	EXPLICIT+=(
		steam
	)
fi

if [ "$(uname -m)" = "x86_64" ]; then
	EXPLICIT+=(
		code
		deno
		obs-studio
		reflector # Update mirrorlist
		shellcheck
		signal-desktop
		teamspeak3
	)

	DEPS+=(
		linux-headers # dkms
		v4l2loopback-dkms # obs virtual cam
	)
fi

if grep -q 'GenuineIntel' /proc/cpuinfo; then
	EXPLICIT+=(
		intel-ucode
	)
	DEPS+=(
		intel-media-sdk
		libva-intel-driver
		vulkan-intel
	)
	grep -Eq "^\[multilib\]" /etc/pacman.conf && DEPS+=(lib32-vulkan-intel)
elif grep -q 'AuthenticAMD' /proc/cpuinfo; then
	EXPLICIT+=(
		amd-ucode
	)
	DEPS+=(
		rocm-smi-lib
		vulkan-radeon
	)
	grep -Eq "^\[multilib\]" /etc/pacman.conf && DEPS+=(lib32-vulkan-radeon)
else
	echo 'Unknown CPU vendor'
fi

pacman -Rc fwupd passim || true

pacman -Syu --needed --asdeps "${GROUP[@]}" "${DEPS[@]}" "${EXPLICIT[@]}"

pacman -D --asexplicit --quiet "${EXPLICIT[@]}"
pacman -Qqgt "${GROUP[@]}" | xargs --no-run-if-empty pacman -D --asexplicit --quiet

echo "v4l2loopback" >/etc/modules-load.d/v4l2.conf

echo "[zram0]" >/etc/systemd/zram-generator.conf

echo "%wheel ALL=(ALL:ALL) ALL" >/etc/sudoers.d/wheel
chmod 0400 /etc/sudoers.d/*

# Set doas settings
echo "permit persist setenv { EDITOR SYSTEMD_PAGER VISUAL LANG LC_ALL LC_ADDRESS LC_MEASUREMENT LC_MONETARY LC_NUMERIC LC_PAPER LC_TELEPHONE LC_TIME PATH=/usr/local/bin:/usr/local/sbin:/usr/bin:/usr/sbin } :wheel" >/etc/doas.conf
chmod 0400 /etc/doas.conf

# npm is updated by the system (or nvm)
echo "update-notifier=false" >/etc/npmrc

# communicate with monitors via ddc (ddcutil)
echo "i2c-dev" >/etc/modules-load.d/ddc.conf

# Prevent to expose user mpd.socket to the network
sed -i 's/=6600/=127.0.0.1:6600/g' /usr/lib/systemd/user/mpd.socket

# AirPlay via PipeWire (start avahi-daemon.service when wanted)
cat <<EOF >/etc/pipewire/pipewire.conf.d/raop-discover.conf
context.modules = [
	{
		name = libpipewire-module-raop-discover
		args = { }
	}
]
EOF

# see fwupd
systemctl mask --now passim.service
rm -rf /var/cache/fwupd /var/lib/fwupd

ln --symbolic --force /usr/bin/dash /usr/local/bin/sh
ln --symbolic --force /usr/bin/xdg-open /usr/local/bin/open
ln --symbolic --force /usr/bin/zeditor /usr/local/bin/zed
for file in bin/*; do
	chmod +x "$file"
	filename=$(basename "$file")
	install --verbose --compare -m755 \
		"$file" "/usr/local/bin/${filename%.*}"
done

# sensors
sensors-detect --auto >/dev/null

systemctl enable --now --no-block \
	bluetooth.service \
	gdm.service \
	NetworkManager.service \
	thermald.service
