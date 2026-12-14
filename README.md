# Screen Manager

A small program for [GNU screen](https://www.gnu.org/software/screen/), with a
GTK 3 desktop window and a terminal (curses) interface. Start, rename, attach,
detach and kill sessions, manage the windows inside them, type commands into
them, read their output without attaching, and have sessions start by
themselves at login or when the computer boots.

It works with the sessions on your own computer or on a server you reach over
SSH, such as a seedbox, so you can keep an eye on long downloads, rtorrent,
or anything else you leave running in screen there.

![Screen Manager main window](docs/screenshot.png)

It's a single Python file that needs only Python 3 and screen. The desktop
window also needs GTK 3, and managing a server needs `ssh`. It was written and
tested on Debian 13 with the MATE desktop.

## Install

### Debian, Ubuntu, Mint and other apt-based systems

Download the .deb from the [Releases](https://github.com/spolen88/screen-manager/releases) page, then run as root:

```
apt install ./screen-manager_1.2.0_all.deb
```

(`su -c 'apt install ./screen-manager_1.2.0_all.deb'` or `sudo apt install ./screen-manager_1.2.0_all.deb`)

apt installs screen if you don't have it, plus GTK (python3-gi,
gir1.2-gtk-3.0) and ssh unless you've turned off recommended packages. Open
it from Applications > System Tools > Screen Manager, or run `screen-manager`.
To remove it, run `apt remove screen-manager` as root.

### Any distribution, for your user only (no root)

```
git clone https://github.com/spolen88/screen-manager.git
cd screen-manager
./install.sh
```

This copies it to `~/.local/bin` and adds a menu entry if GTK is installed.
Run `./install.sh --uninstall` to remove it. You need `screen`. For the desktop
window you also need `python3-gi` and the GTK 3 introspection data
(`gir1.2-gtk-3.0` on Debian and Ubuntu, `python3-gobject` and `gtk3` on Fedora
or Arch). Without GTK it installs the terminal interface only, which is what
you want on a seedbox or other server where you don't have root.

You can also run it straight from the folder: `./screen-manager`.

## Servers and seedboxes

You can manage the screen sessions on a server from your desktop, from a
terminal, or right on the server.

**From your desktop window:** pick "Add a server..." in the **Sessions on**
list under the toolbar and type `user@server` (or a Host name from
`~/.ssh/config`). Everything works the same as on your own computer: the live
preview, sending commands, the output viewer, logging, new sessions and
windows. Attach opens `ssh -t server screen -d -r ...` in your terminal.
Servers you add are remembered in the list.

**From a terminal on your computer:**

```
screen-manager --tui --host user@seedbox.example.com
```

**On the server itself**, over SSH: install it for your user (no root needed)
and run it there. With no desktop it starts the terminal interface by itself.

```
git clone https://github.com/spolen88/screen-manager.git
cd screen-manager && ./install.sh
~/.local/bin/screen-manager
```

Notes for servers:

- Screen Manager shares one SSH connection (`ControlMaster`), so you log in
  once and refreshes are quick. If the server needs a password, it asks for it
  once in a terminal, then keeps the connection for an hour. An SSH key is
  easier: `ssh-copy-id user@server`.
- Seedboxes often run SSH on a port other than 22. Add the port after a
  colon: `screen-manager --tui --host you@203.0.113.5:56279`. Or add it to
  `~/.ssh/config`:

  ```
  Host seedbox
      HostName seedbox.example.com
      Port 2222
      User you
  ```

  then use `seedbox` as the server name.
- The server needs `screen` installed. Most seedbox providers include it.
- Logs from server sessions are saved on the server, in `~/screenlogs`.
- Autostart is for your own computer. To start sessions when a server
  reboots, add a line like this to `crontab -e` on the server:

  ```
  @reboot screen -dmS rtorrent rtorrent
  ```

## Terminal interface

Run `screen-manager --tui`, or just `screen-manager` in a terminal with no
desktop. It shows the sessions at the top (green = attached, cyan = detached,
red = dead), the chosen window's screen below, and the keys at the bottom.

| Key | Action | Key | Action |
|---|---|---|---|
| Up/Down | Choose a session | Left/Right or [ ] | Choose a window |
| Enter or a | Attach | A | Attach shared (`screen -x`) |
| n | New session | t | New window |
| s | Send a command line | S | Send Enter, Ctrl+C, Ctrl+D, Ctrl+Z, Tab or Esc |
| o | Output with scrollback (/ to search, w to save) | l | Logging on/off |
| r | Rename | d | Detach |
| x | Kill (or remove a dead session) | c | Clean up dead sessions |
| h | Switch between this computer and a server | / | Filter by name |
| g or F5 | Refresh | ? | Help |
| q | Quit (sessions keep running) | | |

After attaching, Ctrl+A then D detaches and brings you back to the list.

## Using it

### Main window

- **Sessions on:** this computer, or a server you've added (see above).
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
screen-manager --tui               # terminal interface
screen-manager --host user@server  # sessions on a server (window or --tui)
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
