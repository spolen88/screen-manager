#!/usr/bin/env bash
# install.sh - Install Screen Manager for your user (no root needed).
#
#   ./install.sh             install or update
#   ./install.sh --uninstall remove it (settings, logs and autostart list are kept)
set -euo pipefail

HERE="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
BIN="$HOME/.local/bin"
APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
DESKTOP="$APPS/screen-manager.desktop"

if [[ "${1:-}" == "--uninstall" ]]; then
  rm -f "$BIN/screen-manager" "$DESKTOP"
  rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/autostart/screen-manager-autostart.desktop"
  if [[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/screen-manager-autostart.service" ]]; then
    systemctl --user disable screen-manager-autostart.service 2>/dev/null || true
    rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/screen-manager-autostart.service"
    systemctl --user daemon-reload 2>/dev/null || true
  fi
  command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" 2>/dev/null || true
  echo "Screen Manager removed. Login/boot autostart turned off. Settings, the autostart list and logs (~/screenlogs) were kept."
  exit 0
fi

missing=()
command -v screen >/dev/null || missing+=(screen)
python3 -c 'import gi; gi.require_version("Gtk","3.0"); from gi.repository import Gtk' 2>/dev/null \
  || missing+=(python3-gi gir1.2-gtk-3.0)
if (( ${#missing[@]} )); then
  echo "Missing packages: ${missing[*]}"
  echo "Install them as root with:  su -c 'apt install ${missing[*]}'"
  exit 1
fi

mkdir -p "$BIN" "$APPS"
install -m 755 "$HERE/screen-manager" "$BIN/screen-manager"
cat > "$DESKTOP" <<EOF
[Desktop Entry]
Type=Application
Name=Screen Manager
GenericName=Screen session manager
Comment=Create, rename, attach and control GNU screen sessions
Exec=$BIN/screen-manager
Icon=utilities-terminal
Terminal=false
Categories=System;Utility;
Keywords=screen;terminal;session;detach;
EOF
command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" 2>/dev/null || true

echo "Installed Screen Manager."
echo "  Menu:     Applications > System Tools > Screen Manager"
echo "  Command:  screen-manager"
case ":$PATH:" in *":$BIN:"*) ;; *) echo "  (Add $BIN to your PATH to run it by name, or use $BIN/screen-manager)";; esac
