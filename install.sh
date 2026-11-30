#!/bin/bash
# neolambda installer for an arch system you already have
#   git clone https://github.com/tristynhunt/neolambda ~/neolambda && bash ~/neolambda/install.sh
# run it as yourself, it asks for sudo when it needs it
#   1. updates the system (pacman -Syu)
#   2. installs the desktop packages, graphics bits, yay and the cursor
#   3. moves any of your configs that are in the way to ~/.config-backup and stows everything
#   4. writes hosts/<hostname>.lua if theres nvidia or a laptop screen to set up
#   5. turns on bluetooth and power modes if the machine has them
# pacman asks before every change and so does anything touching your shell or login. safe to re-run
# apps arent installed, their themes are ready for neo-apps once you do
set -euo pipefail
D=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
PKGS=(bin btop cava eza fastfetch filechooser fish fontconfig fonts gtk hypr imv kitty nvim spicetify starship superfile vencord zathura)

say() { printf '  %s\n' "$*"; }
step() { printf '\n\e[1;35mλ.\e[0m \e[1m%s\e[0m\n' "$*"; }
warn() { printf '\e[1;31m!!\e[0m %s\n' "$*"; }
die() { warn "$*" >&2; exit 1; }
yes() { # yes "question" Y|N, enter takes the default
	local a
	read -rp "  $1 [$([ "$2" = Y ] && echo Y/n || echo y/N)] " a
	[[ ${a:-$2} =~ ^[Yy] ]]
}
list() { sed 's/#.*//' "$@" | tr -s '[:space:]' '\n' | grep -v '^$'; }

# moves whatever would block a config landing at ~/$1 into the backup folder
# links that already point into this repo are left alone since theyre stows own
clear_way() {
	local rel=$1 part="" b t bits
	IFS=/ read -ra bits <<<"$rel"
	for b in "${bits[@]}"; do
		part=${part:+$part/}$b
		t=$HOME/$part
		case $part in # shared folders always get looked inside even if theyre links
		.config | .local | .local/share | .local/bin | .local/state) [ -d "$t" ] && continue ;;
		esac
		if [ -L "$t" ]; then
			[[ $(readlink -f "$t") == "$D"/* ]] || stash "$part"
			return 0
		fi
		[ -e "$t" ] || return 0
		[ -d "$t" ] && [ "$part" != "$rel" ] && continue # a real folder on the way so look inside
		stash "$part"
		return 0
	done
}
stash() {
	mkdir -p "$BACKUP/$(dirname "$1")"
	mv "$HOME/$1" "$BACKUP/$1"
	say "moved ~/$1"
}

main() {
	[ -t 0 ] || exec </dev/tty
	[ -f /etc/arch-release ] || die "this is for arch linux"
	[ "$(id -u)" != 0 ] || die "run it as yourself not root, it uses sudo when it needs to"
	command -v sudo >/dev/null || die "needs sudo: su -c 'pacman -S sudo' then add yourself to the wheel group"
	ping -c1 -W3 archlinux.org >/dev/null 2>&1 || die "youre offline, connect to the internet first"

	printf '\n   \e[1m┌────────────────────────────────────┐\n'
	printf '   │   \e[35mλ.\e[39m  neolambda                     │█\n'
	printf '   └────────────────────────────────────┘█\n'
	printf '    ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀\e[0m\n'
	say "puts the neolambda desktop (hyprland, quickshell and the configs) on this system"
	say "disks and the boot loader arent touched, configs in the way go to ~/.config-backup"
	yes "carry on?" Y || exit 0

	step "sudo (kept alive while this runs)"
	sudo -v || die "sudo said no, are you in the wheel group?"
	while kill -0 $$ 2>/dev/null; do sudo -n true; sleep 50; done 2>/dev/null &

	step "looking at the hardware"
	local gpus NVIDIA=0 INTEL=0 AMD=0 LAPTOP=0 BT=0 PANEL="" SCALE="" mode="" e n cm hw
	sudo pacman -S --needed --noconfirm pciutils >/dev/null
	gpus=$(lspci | grep -E 'VGA|3D|Display' || true)
	grep -qi nvidia <<<"$gpus" && NVIDIA=1
	grep -q Intel <<<"$gpus" && INTEL=1
	grep -qE 'AMD|ATI|Radeon' <<<"$gpus" && AMD=1
	compgen -G '/sys/class/power_supply/BAT*' >/dev/null && LAPTOP=1
	compgen -G '/sys/class/bluetooth/hci*' >/dev/null && BT=1
	# laptop screens get a scale worked out from their physical size (edid)
	for e in /sys/class/drm/card*-eDP-*; do
		[ "$(cat "$e/status" 2>/dev/null)" = connected ] || continue
		n=${e##*/}
		PANEL=${n#card*-}
		mode=$(head -1 "$e/modes" 2>/dev/null || true)
		cm=$(od -An -tu1 -j21 -N1 "$e/edid" 2>/dev/null | tr -d ' ' || true)
		if [ -n "$mode" ] && [ "${cm:-0}" -gt 0 ]; then
			SCALE=$(awk -v px="${mode%x*}" -v cm="$cm" 'BEGIN {
				want = px / (cm / 2.54) / 104; best = 1
				n = split("1 1.25 1.333333 1.5 1.6 1.666667 2 2.5 3", s, " ")
				for (i = 1; i <= n; i++) { d = s[i] - want; b = best - want; if (d * d < b * b) best = s[i] }
				print best }')
		fi
		break
	done
	hw="$(grep -q GenuineIntel /proc/cpuinfo && echo intel || echo amd) cpu"
	((NVIDIA)) && hw+=" · nvidia"
	((INTEL)) && hw+=" · intel graphics"
	((AMD)) && hw+=" · amd graphics"
	((LAPTOP)) && hw+=" · laptop (battery)"
	((BT)) && hw+=" · bluetooth"
	say "$hw"
	[ -z "$PANEL" ] || say "built-in screen $PANEL $mode, scale ${SCALE:-auto}"

	step "updating the system first"
	sudo pacman -Syu
	sudo pacman -S --needed git base-devel stow fish neovim openssh less curl

	step "the desktop (pacman shows what itll add and asks first)"
	local pk=()
	mapfile -t pk < <(list "$D/packages/desktop.txt")
	pk+=(mesa)
	((LAPTOP)) && mapfile -t -O "${#pk[@]}" pk < <(list "$D/packages/laptop.txt")
	((INTEL)) && pk+=(vulkan-intel intel-media-driver)
	((AMD)) && pk+=(vulkan-radeon)
	sudo pacman -S --needed "${pk[@]}"
	if ((NVIDIA)) && ! pacman -Qq | grep -q '^nvidia'; then
		warn "theres an nvidia card but no nvidia driver, install nvidia-open (or nvidia-open-dkms"
		warn "for a kernel other than linux) then reboot"
	fi

	step "yay and the cursor"
	if ! command -v yay >/dev/null; then
		local build
		build=$(mktemp -d)
		git clone -q https://aur.archlinux.org/yay-bin.git "$build/yay-bin"
		(cd "$build/yay-bin" && makepkg -si --noconfirm)
	fi
	local aur=()
	mapfile -t aur < <(list "$D/packages/aur.txt")
	yay -S --needed --noconfirm --answerdiff None --answerclean None "${aur[@]}" ||
		warn "the aur bits didnt install, try  yay -S ${aur[*]}  later"

	step "configs into place"
	BACKUP=$HOME/.config-backup/neolambda-$(date +%Y%m%d-%H%M%S)
	local p f
	for p in "${PKGS[@]}"; do
		while IFS= read -r -d '' f; do
			clear_way "${f#"$D/$p/"}"
		done < <(find "$D/$p" -mindepth 1 \( -type f -o -type l \) -print0)
	done
	# quickshell is linked as one folder so hot reload sees edits
	# and an old hyprland.conf would win over the lua config so it gets moved too
	[[ -L ~/.config/quickshell && $(readlink -f ~/.config/quickshell) == "$D"/* ]] || clear_way .config/quickshell
	[ ! -e ~/.config/hypr/hyprland.conf ] || clear_way .config/hypr/hyprland.conf
	stow -d "$D" -t ~ --no-folding "${PKGS[@]}"
	stow -d "$D" -t ~ quickshell
	fc-cache -f # picks up the bundled maple mono build
	[ -d "$BACKUP" ] && say "your old ones are in $BACKUP" || say "nothing of yours was in the way"

	local hostfile=$D/hypr/.config/hypr/hosts/$HOSTNAME.lua
	if [ ! -e "$hostfile" ] && { ((NVIDIA)) || [ -n "$PANEL" ]; }; then
		{
			echo "-- written by install.sh on $(date +%F)"
			echo "-- run hyprctl monitors to see whats connected and what modes they support"
			if ((NVIDIA)); then
				echo 'hl.env("LIBVA_DRIVER_NAME", "nvidia")'
				echo 'hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")'
				echo 'hl.env("NVD_BACKEND", "direct")'
			fi
			[ -z "$PANEL" ] || echo "hl.monitor({ output = \"$PANEL\", mode = \"preferred\", position = \"0x0\", scale = ${SCALE:-\"auto\"} })"
			echo "-- anything else you plug in gets its preferred mode"
			echo 'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })'
		} >"$hostfile"
		say "wrote hosts/$HOSTNAME.lua"
		if ! Hyprland --verify-config -c ~/.config/hypr/hyprland.lua >/tmp/neolambda-verify.log 2>&1 &&
			grep -q "hosts/$HOSTNAME" /tmp/neolambda-verify.log; then
			mv "$hostfile" "$hostfile.broken"
			warn "it broke the hyprland config so its been moved to $hostfile.broken"
		fi
	fi

	step "services for whats in the machine"
	((BT)) && sudo systemctl enable --now bluetooth
	if ((LAPTOP)); then
		pacman -Q power-profiles-daemon >/dev/null 2>&1 && sudo systemctl enable --now power-profiles-daemon
		# lets the power key open the power mode picker instead of shutting down
		sudo mkdir -p /etc/systemd/logind.conf.d
		printf '[Login]\nHandlePowerKey=ignore\n' | sudo tee /etc/systemd/logind.conf.d/power-key.conf >/dev/null
	fi
	xdg-user-dirs-update || true
	xdg-mime default superfile.desktop inode/directory || true
	xdg-mime default imv.desktop $(sed -n 's/^MimeType=//p' /usr/share/applications/imv.desktop | tr ';' ' ') || true
	xdg-mime default org.pwmt.zathura.desktop application/pdf || true

	step "logging in"
	if [ "$(getent passwd "$USER" | cut -d: -f7)" != /usr/bin/fish ] &&
		yes "make fish your shell? (the λ. prompt and ls setup live there)" Y; then
		sudo chsh -s /usr/bin/fish "$USER"
	fi
	local dm=""
	[ -L /etc/systemd/system/display-manager.service ] &&
		dm=$(basename "$(readlink -f /etc/systemd/system/display-manager.service)" .service)
	local q="log in automatically on tty1 and open hyprland at the lock screen?"
	[ -z "$dm" ] || q+=" (turns off $dm from the next boot)"
	if yes "$q" "$([ -z "$dm" ] && echo Y || echo N)"; then
		[ -z "$dm" ] || sudo systemctl disable "$dm"
		sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
		printf '[Service]\nExecStart=\nExecStart=-/usr/bin/agetty -o %s --noclear --autologin %s %%I $TERM\n' \
			"'-p -f -- \\\\u'" "$USER" | sudo tee /etc/systemd/system/getty@tty1.service.d/autologin.conf >/dev/null
	elif [ -n "$dm" ]; then
		say "pick hyprland in $dm's session menu. it still locks once it opens since its made for autologin,"
		say "so drop the hyprlock line in ~/.config/hypr/autostart.lua if thats one login too many"
	fi

	step "done"
	say "reboot to start fresh:  sudo reboot"
	say "apps: install one, open it once, then run  neo-apps  to theme it"
	say "spotify and discord need  neo-apps install  first"
}

[ -n "${NEOLAMBDA_TEST:-}" ] || main "$@"
