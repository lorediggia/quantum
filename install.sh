#!/usr/bin/env bash
set -euo pipefail
((EUID)) || { echo "run as your user, not root" >&2; exit 1; }
root=$(cd "$(dirname "$0")" && pwd) cfg=${XDG_CONFIG_HOME:-$HOME/.config} wal=$HOME/pictures/wal

packages() {
    sudo pacman -Syu --needed --noconfirm base-devel git
    command -v yay >/dev/null || (t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$t"; cd "$t"; makepkg -si --noconfirm)
    yay -S --needed --noconfirm --sudoloop $(<"$root/packages.txt")
}

link() {
    local src dst
    mkdir -p "$cfg" "$root/local/stickers"
    for src in "$root"/config/*; do
        dst=$cfg/${src##*/}
        [[ $(readlink -f "$dst") == "$src" ]] && continue
        [[ -e $dst || -L $dst ]] && mv "$dst" "$dst.bak.$(date +%s)"
        ln -s "$src" "$dst" && echo "linked ${dst/#$HOME/"~"}"
    done
}

seed() { mkdir -p "$wal"; [[ -n $(ls -A "$wal") ]] || magick -size 2560x1440 radial-gradient:'#8a7fd0-#0b0b12' "$wal/quantum.png"; }

theme() {
    [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} || -S ${XDG_RUNTIME_DIR:-/nonexistent}/bus ]] || { dbus-run-session -- bash "$0" theme; return; }
    local k v g=org.gnome.desktop.interface
    local -A as=([gtk-theme-name]=gtk-theme [gtk-icon-theme-name]=icon-theme [gtk-cursor-theme-name]=cursor-theme [gtk-cursor-theme-size]=cursor-size [gtk-font-name]=font-name)
    while IFS='=' read -r k v; do if [[ -n ${as[$k]:-} ]]; then gsettings set $g "${as[$k]}" "$v"; fi; done < "$root/config/gtk-3.0/settings.ini"
    gsettings set $g color-scheme prefer-dark
    gsettings set $g monospace-font-name 'JetBrainsMono Nerd Font 11'
}

services() { sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon; }

(($#)) || set -- packages link seed theme services
for s; do [[ $s == @(packages|link|seed|theme|services) ]] || { echo "usage: install.sh [packages|link|seed|theme|services]..." >&2; exit 1; }; done
for s; do echo "==> $s"; "$s"; done
echo "done: log in on a TTY and run start-hyprland"
