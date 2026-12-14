#!/usr/bin/env bash
# build-deb.sh - Build a Debian package (.deb) of Screen Manager.
#
#   ./build-deb.sh          build dist/screen-manager_<version>_all.deb
#   ./build-deb.sh --check  build it, then list and inspect what's inside
#
# The version number is read from the program itself (VERSION = "..."), so
# after editing screen-manager just run this again. No root needed to build.
# Set DEB_MAINTAINER="Name <email>" to change the Maintainer field.
#
# Install the package (as root):
#   su -c 'apt install ./dist/screen-manager_<version>_all.deb'
# Remove it:
#   su -c 'apt remove screen-manager'
set -euo pipefail

HERE="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
SRC="$HERE"
DIST="$HERE/dist"
PKG=screen-manager
MAINTAINER="${DEB_MAINTAINER:-spolen88 <26633770+spolen88@users.noreply.github.com>}"

for t in dpkg-deb gzip; do
  command -v "$t" >/dev/null || { echo "Needs $t. Install it with: su -c 'apt install dpkg-dev'"; exit 1; }
done
VERSION="$(sed -n 's/^VERSION = "\(.*\)"$/\1/p' "$SRC/screen-manager" | head -1)"
[[ -n "$VERSION" ]] || { echo "Couldn't find VERSION in $SRC/screen-manager"; exit 1; }
python3 -B -c 'import ast, sys; ast.parse(open(sys.argv[1]).read())' "$SRC/screen-manager" \
  || { echo "src/screen-manager has a syntax error, not building."; exit 1; }

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
ROOT="$STAGE/$PKG"
DOC="$ROOT/usr/share/doc/$PKG"
install -d "$ROOT/DEBIAN" "$ROOT/usr/bin" "$ROOT/usr/share/applications" "$DOC" "$ROOT/usr/share/man/man1"

# Program
install -m 755 "$SRC/screen-manager" "$ROOT/usr/bin/screen-manager"

# Menu entry: Applications > System Tools > Screen Manager
cat > "$ROOT/usr/share/applications/screen-manager.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Screen Manager
GenericName=Screen session manager
Comment=Create, rename, attach and control GNU screen sessions, here or on a server
Exec=screen-manager
Icon=utilities-terminal
Terminal=false
Categories=System;
Keywords=screen;terminal;session;detach;
EOF
chmod 644 "$ROOT/usr/share/applications/screen-manager.desktop"

# Documentation
install -m 644 "$SRC/README.md" "$DOC/README.md"
install -m 644 "$SRC/CHANGELOG.md" "$DOC/CHANGELOG.md"
cat > "$DOC/copyright" <<EOF
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: Screen Manager
Source: https://github.com/spolen88/screen-manager

Files: *
Copyright: 2026 spolen88
License: MIT
$(sed -e 's/^$/./' -e 's/^/ /' "$SRC/LICENSE")
EOF
chmod 644 "$DOC/copyright"
printf '%s (%s) unstable; urgency=low\n\n  * Packaged Screen Manager %s.\n\n -- %s  %s\n' \
  "$PKG" "$VERSION" "$VERSION" "$MAINTAINER" "$(date -R)" | gzip -9n > "$DOC/changelog.Debian.gz"
chmod 644 "$DOC/changelog.Debian.gz"

# Manual page:  man screen-manager
gzip -9n > "$ROOT/usr/share/man/man1/screen-manager.1.gz" <<EOF
.TH SCREEN-MANAGER 1 "$(date '+%B %Y')" "Screen Manager $VERSION" "User Commands"
.SH NAME
screen-manager \- manage GNU screen sessions, locally or on a server over SSH
.SH SYNOPSIS
.B screen-manager
.RB [ \-\-tui ]
.RB [ \-\-host " " \fIuser@server\fR ]
.br
.B screen-manager
.RB \-\-autostart " " login | boot | all
.RB [ \-\-version ]
.RB [ \-\-help ]
.SH DESCRIPTION
Start, rename, attach, detach and kill GNU screen sessions, manage the
windows inside them, send commands, watch their screens live, save their
output, and choose sessions that start by themselves at login or at boot.
It has a GTK 3 window and a terminal (curses) interface, and can manage
the sessions on a server over SSH, such as a seedbox.
With no options it opens the main window, or the terminal interface when
there is no desktop.
.SH OPTIONS
.TP
.B \-\-tui
Use the terminal interface. Press ? in it for the keys.
.TP
.BR \-\-host " " \fIuser@server\fR
Manage the sessions on that server over SSH. The name can also be a Host
from ~/.ssh/config. One SSH connection is shared, so you log in once.
.TP
.BR \-\-autostart " " login | boot | all
Start the enabled autostart sessions for that mode now, without a window.
.TP
.B \-\-version
Print the version.
.SH FILES
.TP
.I ~/.config/screen-manager.json
Settings.
.TP
.I ~/.config/screen-manager-autostart.json
The autostart list.
.TP
.I ~/screenlogs
Session logs.
.SH SEE ALSO
.BR screen (1)
.P
Full guide: /usr/share/doc/screen-manager/README.md
EOF
chmod 644 "$ROOT/usr/share/man/man1/screen-manager.1.gz"

SIZE="$(du -sk --exclude=DEBIAN "$ROOT" | cut -f1)"
cat > "$ROOT/DEBIAN/control" <<EOF
Package: $PKG
Version: $VERSION
Architecture: all
Maintainer: $MAINTAINER
Installed-Size: $SIZE
Depends: python3 (>= 3.7), screen
Recommends: python3-gi, gir1.2-gtk-3.0, mate-terminal | x-terminal-emulator, openssh-client
Homepage: https://github.com/spolen88/screen-manager
Section: utils
Priority: optional
Description: manage GNU screen sessions, locally or over SSH
 Screen Manager is a small program for GNU screen, with a GTK 3 window and
 a terminal (curses) interface. Start, rename, attach, detach and kill
 sessions, manage the windows inside them, type commands into them, read
 their output without attaching, and have sessions start by themselves at
 login or when the computer starts. It can also manage the sessions on a
 server over SSH, such as a seedbox.
EOF

# Refresh the menu after install and removal
for s in postinst postrm; do
  cat > "$ROOT/DEBIAN/$s" <<'EOF'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications || true
fi
exit 0
EOF
  chmod 755 "$ROOT/DEBIAN/$s"
done

( cd "$ROOT" && find usr -type f -exec md5sum {} + | sort -k2 > DEBIAN/md5sums )
chmod 644 "$ROOT/DEBIAN/control" "$ROOT/DEBIAN/md5sums"
find "$ROOT" -type d -exec chmod 755 {} +

mkdir -p "$DIST"
OUT="$DIST/${PKG}_${VERSION}_all.deb"
dpkg-deb --root-owner-group -Zxz --build "$ROOT" "$OUT" >/dev/null
echo "Built $OUT ($(du -h "$OUT" | cut -f1))"
echo "Install it with:  su -c 'apt install $OUT'"

if [[ "${1:-}" == "--check" ]]; then
  echo; dpkg-deb --info "$OUT"; echo; dpkg-deb --contents "$OUT"
fi
