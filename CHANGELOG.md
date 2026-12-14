# Changelog

## 1.2.0 (beta 1) - 2026-12-14

- Servers over SSH: manage the screen sessions on a server, such as a
  seedbox, from the "Sessions on" list in the window or with
  `--host user@server`. One SSH connection is shared, so you log in once.
  Attach opens `ssh -t server screen -r` in your terminal. Use
  `user@server:port` when SSH isn't on port 22.
- Terminal interface: `screen-manager --tui` (or just `screen-manager` when
  there's no desktop). Arrow keys to choose, Enter to attach, Ctrl+A D to
  come back, and keys for new sessions and windows, sending commands and
  keys, reading output, logging, renaming, detaching and killing.
- GTK is now optional, so it runs on servers and desktops without it.
  The .deb depends only on python3 and screen and recommends the rest.
- Real `--help` text.

## 1.1.1 - 2026-12-13

- Added a Debian package (`build-deb.sh`), which installs to /usr/bin.
- Autostart now runs whichever copy is installed: the package (/usr/bin) or
  the per-user one (~/.local/bin).
- When the window opens, it repairs the login and boot autostart hooks if
  they're missing or point to a copy that no longer exists.

## 1.1.0

- Autostart: start chosen sessions at login (XDG autostart) or at boot
  (systemd user service with lingering).

## 1.0.0

- First version: create, rename, attach, detach and kill sessions, manage
  windows, send commands, live preview and output viewer.
