# jcterm

jcterm is a test bed for ducasp's MSX UNAPI TELNET client: it builds TELNET from source, runs it
against modern Linux text programs (ncurses applications such as `mc`, `htop` or `nano`),
and is where bugs get found and fixes made before they are sent upstream. Fixes made here in the
past (Linux function keys, VT100-style wrap, line drawing, reverse index and more) are now part
of TELNET itself, so jcterm currently holds upstream's sources unchanged.

Source and releases: <https://github.com/JCCyC/jcterm>

**Download the latest JCTERM.COM:**
<https://github.com/JCCyC/jcterm/releases/latest/download/JCTERM.COM>

It is built from two programs by Oduvaldo Pavan Junior (ducasp),
<https://github.com/ducasp/MSX-Development>:

- **TELNET 2.10** (`UNAPI/TELNET`), in `src/`;
- **MSX2ANSI 1.10** (`SDCC/MSX2ANSI`), the V9938 ANSI renderer TELNET uses, in `msx2ansi/`. It
  is based on Tobias Keizer's ANSI-DRV, with contributions from Piter Punk and JCCyC.

Both come from ducasp's commit `50f70be`. Diff `src/` and `msx2ansi/` against that commit to
see jcterm's changes, if any.

jcterm is maintained by Juan Carlos Castro y Castro with the help of Claude, Anthropic's AI
assistant.

## Using it

jcterm needs:

- an MSX2 with at least 128K of mapped RAM, running MSX-DOS 2 (TELNET also runs on an MSX1
  under MSX-DOS 1);
- a TCP/IP UNAPI implementation, such as GR8NET, ObsoNET, an SM-X/OCM Wi-Fi adapter, or openMSX
  22's `smxwifi`.

```
MODE 80
JCTERM host[:port] [a] [b] [r] [o] [c]
```

JCTERM.COM is TELNET under another name, so TELNET's manual applies: `TELMAN.TXT` on the test
disk (`MANUAL.TXT` in ducasp's TELNET pack). The port defaults to 23. The options:

| Option | Effect |
|---|---|
| `a` | no automatic download detection |
| `b` | no blink support (faster rendering) |
| `r` | for BBSs that misbehave during file transfers |
| `o` | no ANSI rendering (plain MSX-DOS text) |
| `c` | no CP437 font on MSX1 |

CTRL+F5 quits.

### Linux hosts: the LINUX profile

TELNET starts in its BBS ANSI profile. For a Linux host, press CTRL+SHIFT+F5 to switch to the
LINUX profile (Linux console keys, deferred wrap, custom tab stops, Backspace sends DEL), log
in, then press CTRL+SHIFT+F5 again at the shell prompt. That types

```sh
export LANG=C; export LANGUAGE=en; export TERM=linux; export NCURSES_GPM_TERMS=
```

`LANG=C` stops programs from sending UTF-8, which TELNET would draw as two or three CP437
glyphs per character. `LANGUAGE=en` keeps messages in English, since accented letters would be
lost. `TERM=linux` matches the profile's keys, and MSX2ANSI draws its line-drawing characters.
An empty `NCURSES_GPM_TERMS` stops ncurses from using a GPM mouse daemon on the host (GPM only
works on a real console). With TERM=linux and gpm running, ncurses opens GPM, gpm drops the
connection, and ncurses then waits for a key forever, so htop and similar programs only refresh
when a key is pressed.

## Building

```sh
git clone https://github.com/JCCyC/jcterm
cd jcterm
```

### Requirements

The commands below are for Debian, Ubuntu and Linux Mint. jcterm is developed on Linux Mint
21.3.

- **SDCC 4.0.0**. ducasp builds TELNET 2.10 with SDCC 4.1.0, and 4.0.0 builds a working
  program too. SDCC 4.2 changed the calling convention that Fusion-C's and MSX2ANSI's assembly
  code relies on, so newer versions build a program that doesn't work. Ubuntu 22.04 and Mint 21
  ship 4.0.0:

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
  sudo cp msx2ansi/msx2ansi.h /opt/fusion-c/header/
  ```

  TELNET's sources include `../../fusion-c/header/msx2ansi.h`, so the compiler takes MSX2ANSI's
  header from Fusion-C's directory. The Makefile stops if that copy differs from
  `msx2ansi/msx2ansi.h`; copy it again whenever MSX2ANSI is updated.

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
  upstream's current TELNET pack. The disk gets its released `TELNET.COM`, to compare with
  JCTERM.COM, its readme (changelog and licence) as `TELNET.TXT` and its manual as `TELMAN.TXT`:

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

`make run` sets openMSX's keyboard to `POSITIONAL` mode, where keys map to the MSX key in the
same place. It also runs openMSX with `XCOMPOSEFILE=/dev/null`, which turns off the desktop's
dead keys in openMSX only. openMSX 21.0 to 22.0 throw away the characters that host dead keys
produce, so on a US-International layout `'`, `"`, `` ` ``, `~` and `^` would type nothing
(openMSX issue [#1441](https://github.com/openMSX/openMSX/issues/1441), fixed after 22.0). With
both settings, those keys type their character at once, without a following space.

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
`inetd`), boot the test disk, and type `JCTERM 127.0.0.1`. Switch to the LINUX profile and log in, as described above.
telnet sends passwords in clear text, so don't expose a telnet server to untrusted networks.

## Licence

jcterm's own changes are under the MIT licence. The TELNET and MSX2ANSI code it is built on
keeps its original licence. Together, those licences mean that jcterm **may not be sold or used
commercially** without the upstream authors' permission, and that the **source code of any
derivative work must be published**. See [LICENSE](LICENSE) for the full terms.
