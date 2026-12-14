# Screen Manager

A small GTK 3 desktop program for [GNU screen](https://www.gnu.org/software/screen/).
Start, rename, attach, detach and kill sessions, manage the windows inside them,
type commands into them, read their output without attaching, and have sessions
start by themselves at login or when the computer boots. You don't need to
remember any of screen's keyboard shortcuts.

![Screen Manager main window](docs/screenshot.png)

It's a single Python file that needs only GTK and screen. It was written and
tested on Debian 13 with the MATE desktop, and it should work on any Linux
desktop that has GTK 3.

## Install

### Debian, Ubuntu, Mint and other apt-based systems

Download the .deb from the [Releases](https://github.com/spolen88/screen-manager/releases) page, then run as root:

```
apt install ./screen-manager_1.1.1_all.deb
```

(`su -c 'apt install ./screen-manager_1.1.1_all.deb'` or `sudo apt install ./screen-manager_1.1.1_all.deb`)

apt installs screen, python3-gi and gir1.2-gtk-3.0 if you don't have them. Open
it from Applications > System Tools > Screen Manager, or run `screen-manager`.
To remove it, run `apt remove screen-manager` as root.

### Any distribution, for your user only (no root)

```
git clone https://github.com/spolen88/screen-manager.git
cd screen-manager
./install.sh
```

This copies it to `~/.local/bin` and adds a menu entry. Run `./install.sh --uninstall`
to remove it. You need `screen`, `python3-gi` and the GTK 3 introspection data
(`gir1.2-gtk-3.0` on Debian and Ubuntu, `python3-gobject` and `gtk3` on Fedora or Arch).

You can also run it straight from the folder: `./screen-manager`.

## Using it

### Main window

- **Top list:** your sessions with their name and status (green = attached,
  blue = detached, red = dead). It also shows the number of windows, the
  autostart setting, the PID and the start time, and it updates by itself.
- **Toolbar:** New, Attach, Detach, Rename, Kill, Output, Autostart, Logs,
  Clean up, Refresh, Settings and About, plus a filter box.
- **Bottom:** the selected session's screen, live. You can pick a window; open,
  rename or close windows; and turn logging on or off. The command box types
  into that window, and the Enter, Ctrl+C and Ctrl+D buttons send those keys.

### New sessions

You can set the name, the command to run, the first window title, the starting
folder, the scrollback size, and when to start automatically (never, when I log
in, or when the computer starts). You can also add a wait before starting, keep
the window open after the command ends, log everything to a file, use multiuser
mode, or open it in a terminal right away.

### Autostart

Open it with the Autostart button, or right-click a running session and pick
"Autostart this session..." (its command and folder are filled in for you). In
the Autostart window you can add, edit and remove sessions, switch each one on
or off, start them now, and view the autostart log.

- **When I log in** adds `~/.config/autostart/screen-manager-autostart.desktop`,
  which also appears in your desktop's Startup Applications.
- **When the computer starts** uses a systemd user service. To start sessions at
  boot before anyone logs in, turn on boot start once in the Autostart window.
  It asks for the root password, or gives you the command to run as root:
  `loginctl enable-linger <your user name>`. Until then, these sessions start
  when you log in instead. They keep running after you log out.

A session that's already running is never started twice. "Wait before starting"
helps commands that need the network or a mounted drive to be ready first. Each
start is recorded in `~/.cache/screen-manager-autostart.log`.

From a terminal:

```
screen-manager --autostart login   # start the login sessions now
screen-manager --autostart boot    # start the boot sessions now
screen-manager --autostart all     # start every enabled autostart session
screen-manager --version
```

### Keyboard shortcuts

| Key | Action | Key | Action |
|---|---|---|---|
| Ctrl+N | New session | Enter or double-click | Attach |
| F2 | Rename | Delete | Kill |
| Ctrl+T | New window | Ctrl+O | Output viewer |
| F5 or Ctrl+R | Refresh | Ctrl+F | Filter |
| Ctrl+Q | Quit | | |

Right-click a session for more options, including "Copy attach command".
Inside an attached session, Ctrl+A then D detaches it so it keeps running.

## Notes

- Attaching opens mate-terminal if it's installed. You can pick another terminal
  (xfce4-terminal, gnome-terminal, konsole, tilix, guake, xterm) in Settings.
- If a session is already open somewhere else, Attach asks whether to move it
  here (`screen -d -r`) or share it (`screen -x`).
- Logs go to `~/screenlogs`. Settings are in `~/.config/screen-manager.json`,
  and the autostart list is in `~/.config/screen-manager-autostart.json`.
- It only shows your own user's sessions. Sessions started as root are separate;
  run screen-manager as root to manage those.
- Boot sessions have no desktop, so they can't open graphical programs.

## Building the .deb

```
./build-deb.sh           # creates dist/screen-manager_<version>_all.deb
./build-deb.sh --check   # also lists what's inside
```

It needs only `dpkg-deb` and `gzip`, and no root. The version comes from
`VERSION = "..."` near the top of `screen-manager`.

## How it was made

Screen Manager was written with the help of an AI assistant (Perplexity). I've
used and tested it on my own machine, Debian 13 with the MATE desktop. Bug
reports and pull requests are welcome, especially from other desktops and
distributions.

## License

MIT. See [LICENSE](LICENSE).
