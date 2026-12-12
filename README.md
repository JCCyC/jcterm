# jcterm

jcterm is a telnet client and ANSI terminal for MSX2 computers with a TCP/IP UNAPI network
adapter. Its goal is to work better than its parents when you telnet into a modern Linux
machine and run full-screen text programs there (ncurses applications such as `mc`, `htop` or
`nano`).

Source and releases: <https://github.com/JCCyC/jcterm>

**Download the latest JCTERM.COM:**
<https://github.com/JCCyC/jcterm/releases/latest/download/JCTERM.COM>

It is a fork of two programs by Oduvaldo Pavan Junior (ducasp):

- **TELNET 1.34**, the MSX UNAPI telnet client
  (<https://github.com/ducasp/MSX-Development>, `UNAPI/TELNET`);
- **MSX2ANSI 1.7**, the V9938 ANSI renderer TELNET uses. It is based on Tobias Keizer's
  ANSI-DRV, with contributions from Piter Punk (`SDCC/MSX2ANSI` in the same repository).

jcterm was created by Juan Carlos Castro y Castro with the help of Claude, Anthropic's AI
assistant.

## What changed from TELNET 1.34

- **Linux keys.** F1–F10 send the Linux console's codes (`ESC[[A`–`ESC[[E`,
  `ESC[17~`–`ESC[21~`). On the MSX, F6–F10 are SHIFT+F1–F5. HOME, INS and DEL send `ESC[1~`,
  `ESC[2~` and `ESC[3~`.
- **TELNET's own commands moved to CTRL.** They are now CTRL+F1 (file transfer), CTRL+F2 (local
  echo), CTRL+F3 (CR or CR+LF) and CTRL+F5 (quit). Plain F-keys go to the remote program.
- **Rendering fixes in MSX2ANSI**:
  - the wrap after the last column is immediate, as `TERM=cygwin` says (htop relies on it),
    except in the bottom-right corner, where it's deferred as on VT100/xterm, so a full last
    row (elinks' status bar) doesn't scroll the screen;
  - `ESC M` (reverse index) is supported;
  - after `ESC[S`/`ESC[T` scrolls, text is drawn on the right row;
  - the colour lookup table is aligned to a 256-byte page.
- **Smaller changes.** The program is now `JCTERM.COM`. The HispaMSX BBS splash screen and its
  H hotkey are gone (see below).

For the complete list, diff against commit `c3a0f55`, which holds the upstream sources unchanged.

## Using it

jcterm needs:

- an MSX2 with at least 128K of mapped RAM, running MSX-DOS 2. TELNET also ran on an MSX1 under MSX-DOS 1,
  but jcterm hasn't been tested there;
- a TCP/IP UNAPI implementation, such as GR8NET, ObsoNET, an SM-X/OCM Wi-Fi adapter, or openMSX
  22's `smxwifi`.

```
MODE 80
JCTERM host[:port] [a] [r] [o] [c]
```

The port defaults to 23. The options are those of TELNET, described in `TELNET.TXT`:

| Option | Effect |
|---|---|
| `a` | no automatic download detection |
| `r` | for BBSs that misbehave during file transfers |
| `o` | no ANSI rendering (plain MSX-DOS text) |
| `c` | no CP437 font on MSX1 |

CTRL+F5 quits.

### The Linux side: `msxvars`

Out of the box, a Linux login session has the wrong terminal type, locale and erase key for
jcterm. So after logging in, *source* this small file (save it as `~/msxvars` on the Linux
machine):

```sh
export LANG=C
export LANGUAGE=en
export TERM=cygwin
stty erase ^H
```

```sh
. ~/msxvars
```

It must be sourced (`.` or `source`), not run, or the settings vanish with the subshell. What
each line does:

- **`LANG=C`** stops programs from sending UTF-8. jcterm draws each byte as one CP437
  character, so a multi-byte UTF-8 character turns into two or three garbage glyphs and pushes
  the rest of the line out of place. In the C locale, ncurses programs draw their boxes with
  CP437 line-drawing characters, which jcterm shows correctly.
- **`LANGUAGE=en`** keeps messages in English. With `LANG=C`, translated messages in another
  language would lose their accented letters. If you want messages in your own language, set it
  here instead, but only unaccented letters will display correctly.
- **`TERM=cygwin`** is the terminfo entry that matches jcterm best. It has the same F-keys as
  the Linux console and draws lines with CP437 characters, as ANSI does. `TERM=ansi` has no
  F-keys. `TERM=linux` (and `xterm`) switch to the VT100 line-drawing character set
  (`ESC ) 0` and SO/SI), which jcterm doesn't implement, so their boxes come out as letters.
- **`stty erase ^H`**: the MSX BS key sends CTRL+H, while Linux expects DEL (`^?`) by default.

Don't source it from `~/.profile` for every login, because it would also change your modern
terminals. If you want it sourced automatically, keep a separate account for MSX logins and
source it from that account's `~/.profile`.

#### elinks

elinks doesn't use terminfo, so `TERM=cygwin` doesn't give it line drawing. It has its own
per-`TERM` setting, and for a terminal name it doesn't know, such as `cygwin`, it falls back to
"dumb", which draws boxes with `+`, `-` and `|`. Tell it that `cygwin` is a Linux-console-style
terminal, which makes it send CP437 line-drawing characters, by adding this line to
`~/.elinks/elinks.conf`:

```
set terminal.cygwin.type = 2
```

Or, in elinks, pick Setup → Terminal options → "Linux or compatible" and save. Don't pick
"VT100": that uses the VT100 line-drawing character set, which jcterm doesn't implement.

### HispaMSX BBS

TELNET 1.34 opened with a HispaMSX BBS splash screen and a hotkey (H) that dialled it. jcterm
drops both, because it is aimed at Linux hosts. The BBS is still well worth a visit, and jcterm
reaches it like any other host:

```
JCTERM bbs.hispamsx.org:23
```

## Building

```sh
git clone https://github.com/JCCyC/jcterm
cd jcterm
```

### Requirements

The commands below are for Debian, Ubuntu and Linux Mint. jcterm is developed on Linux Mint
21.3.

- **SDCC 4.0.0** (exactly). TELNET 1.34 was built with it. SDCC 4.2 changed the calling
  convention that Fusion-C's and MSX2ANSI's assembly code relies on, so newer versions build a
  program that doesn't work. Ubuntu 22.04 and Mint 21 ship 4.0.0:

  ```sh
  sudo apt install sdcc make binutils mtools unzip curl
  sdcc --version   # must say 4.0.0
  ```

  On newer distributions, build SDCC 4.0.0 from its source tarball
  (<https://sourceforge.net/projects/sdcc/files/sdcc/4.0.0/>) and put it first in your `PATH`.
- **Fusion-C 1.2** (<https://github.com/ericb59/Fusion-C-v1.2>), plus Konamiman's `asm.lib`
  and `asm.h`. ducasp ships copies of these in the TELNET repository. The Makefile expects the
  library in `/opt/fusion-c`. Use `make FUSIONC=/other/path` to point it elsewhere.

  ```sh
  sudo git clone https://github.com/ericb59/Fusion-C-v1.2 /opt/Fusion-C-v1.2
  sudo ln -s "/opt/Fusion-C-v1.2/Working Folder/fusion-c" /opt/fusion-c
  git clone --depth 1 https://github.com/ducasp/MSX-Development /tmp/ducasp
  sudo cp /tmp/ducasp/MSX-SM/WiFi/TELNETSM/fusion-c/lib/asm.lib /opt/fusion-c/lib/
  sudo cp /tmp/ducasp/MSX-SM/WiFi/TELNETSM/fusion-c/header/asm.h /opt/fusion-c/header/
  ```

  Don't copy Fusion-C's "modified z80.lib" into SDCC. It was made for an older SDCC, and jcterm
  links SDCC's own.

With these installed, `make build/JCTERM.COM` builds the program on its own.

### The test disk

Plain `make` also builds `build/jcterm-net.dsk`: a bootable 720K MSX-DOS 2 floppy with
JCTERM.COM and some network tools on it. It needs two inputs from outside this repository. Their
default locations are those of the author's workspace, so you will probably have to set them on
the `make` command line:

- **`DOS2DSK`**: a bootable 720K floppy image holding `MSXDOS2.SYS` and `COMMAND2.COM`. MSX-DOS
  2 is not freely redistributable, so take both files from your own copy. To make the image, let
  openMSX create an empty disk with a proper MSX boot sector, then copy the files onto it:

  ```sh
  openmsx -machine C-BIOS_MSX1 -command "diskmanipulator create $PWD/dos2.dsk 720k" -command exit
  mcopy -i dos2.dsk MSXDOS2.SYS COMMAND2.COM ::/
  ```

- **`NETBIN`**: a directory with the upstream binaries copied to the disk. Its layout is
  `konamiman/TCPIP.COM`, `konamiman/PING.COM`, `ducasp/HGET.COM` and `ducasp/TELNET.zip`,
  upstream's current TELNET pack. The disk gets its `TELNET.COM` (2.03 or later, with jcterm's
  changes merged as options), for comparison, its readme and licence as `TELNET.TXT` and its
  manual as `TELMAN.TXT`:

  ```sh
  mkdir -p netbin/konamiman netbin/ducasp
  curl -fL -o netbin/konamiman/TCPIP.COM https://www.konamiman.com/msx/networking/tcpip.com
  curl -fL -o netbin/konamiman/PING.COM  https://www.konamiman.com/msx/networking/ping.com
  D=https://raw.githubusercontent.com/ducasp/MSX-Development/master/UNAPI
  curl -fL -o netbin/ducasp/HGET.COM   $D/HGET/hget.com
  curl -fL -o netbin/ducasp/TELNET.zip $D/TELNET/BINARY_PACK/TELNET.zip
  ```

Then build:

```sh
make DOS2DSK=$PWD/dos2.dsk NETBIN=$PWD/netbin
```

The disk boots with `MODE 80` (from `AUTOEXEC.BAT`) and carries a short `README.TXT`. Its
MSX-DOS 2 files are yours, so don't publish the image.

`make clean` removes the build output. The link step warns that `_sprintf` is defined in both
`fusion.lib` and SDCC's `z80.lib`. TELNET's own build does the same, and the warning is harmless:
Fusion-C's version is used.

### Releases

`./release.sh` publishes the next GitHub release, `v0.<N+1>`. It needs the
[GitHub CLI](https://cli.github.com/) (`gh`), logged in. The working tree must be clean and
`main` pushed to GitHub. The script rebuilds from scratch and asks before publishing. It then
creates the tag on GitHub, attaches `build/JCTERM.COM` and uses GitHub's generated release notes.
To put your own summary above those notes, pass a Markdown file: `./release.sh notes.md`.

The newest build is always at
<https://github.com/JCCyC/jcterm/releases/latest/download/JCTERM.COM>.

## Running in openMSX

`make run` boots the test disk in **openMSX 22 or newer**, which added the `smxwifi` network
device. openMSX 17 and older have no network device. `smxwifi` emulates an ESP32 Wi-Fi adapter
with a TCP/IP UNAPI ROM and uses the host computer's own network. So, inside the emulator,
`JCTERM 127.0.0.1` reaches a telnet server running on the host itself.

The emulated machine is a Philips NMS 8250 (MSX2, 128K) with the ASCII MSX-DOS 2 cartridge and
`smxwifi`:

```sh
make run              # windowed
make FS=1 run         # fullscreen
make VIDEO=1 run      # also record the session to videos/
make CMDONLY=1 run    # only print the openMSX command
```

### Installing openMSX 22

If your distribution's openMSX is older than 22, use the Flatpak:

```sh
flatpak install flathub org.openmsx.openMSX
```

The Makefile runs `openmsx22` if it is in your `PATH`, otherwise `openmsx`. Choose another
command with `OPENMSX_BIN`. For the Flatpak, give it access to the disk image's directory:

```sh
make OPENMSX_BIN="flatpak run --filesystem=$PWD org.openmsx.openMSX" run
```

### System ROMs

openMSX needs ROM images for the machine and the extensions. It finds them by SHA1 checksum in
its `systemroms` directory: `~/.openMSX/share/systemroms/`, or
`~/.var/app/org.openmsx.openMSX/openMSX/share/systemroms/` for the Flatpak.

| Used for | Files openMSX looks for | Where to get it |
|---|---|---|
| Philips NMS 8250 machine | `nms8250_basic-bios2.rom`, `nms8250_msx2sub.rom`, `nms8250_disk.rom` | dump them from your own machine |
| `ASCII_MSX-DOS2` cartridge | `ascii_msxdos22.rom` (MSX-DOS 2.20) | dump it from your own cartridge |
| `smxwifi` network device | `ESPUNAPI_IO.rom` (SHA1 `8ef4c1777db8a913fa4694204228c4af44077ffe`) | free, from ducasp (below) |

The machine and DOS ROMs are copyrighted, so dump them from hardware you own. Any other MSX2
with 128K of RAM or more works too: change `-machine` in the Makefile's `run` target. Some
machines have MSX-DOS 2 built in and don't need the cartridge.

The `smxwifi` ROM is ducasp's free ESP UNAPI BIOS. openMSX 22 asks for one specific build:

```sh
curl -fL -o ESPUNAPI_IO.rom \
  https://raw.githubusercontent.com/ducasp/MSX-Development/20fcedf1377b1ea3d1346e87e5bf7cc42ebe2c76/UNAPI_BIOS_CUSTOM_ESP_V2/ESPUNAPI_IO.rom
sha1sum ESPUNAPI_IO.rom    # 8ef4c1777db8a913fa4694204228c4af44077ffe
cp ESPUNAPI_IO.rom ~/.openMSX/share/systemroms/   # or the Flatpak's systemroms directory
```

### Telnet to your own machine

Install a telnet server on the host (for example `sudo apt install telnetd`, which runs from
`inetd`), boot the test disk, and type `JCTERM 127.0.0.1`. Log in, then source `~/msxvars`.
telnet sends passwords in clear text, so don't expose a telnet server to untrusted networks.

## Licence

jcterm's own changes are under the MIT licence. The TELNET and MSX2ANSI code it is built on
keeps its original licence. Together, those licences mean that jcterm **may not be sold or used
commercially** without the upstream authors' permission, and that the **source code of any
derivative work must be published**. See [LICENSE](LICENSE) for the full terms.
