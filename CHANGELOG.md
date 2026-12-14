# Changelog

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
