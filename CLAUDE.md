# jcterm

Goal: a test bed for ducasp's MSX UNAPI TELNET: build it from source, find bugs against modern
text-mode Linux (ncurses apps, xterm/VT100 escape sequences, line drawing, etc.), fix them here
and send the fixes upstream. jcterm's earlier fixes were merged into TELNET 2.01-2.10, so it
starts again from upstream's unchanged sources. Public repo: https://github.com/JCCyC/jcterm (`origin`, branch `main`).
Workspace docs: `../MSXDEV.md`, `../HARD-EARNED-EXPERIENCE.md`,
`../docs/unapi-tcpip/README.md` (networking guide; TELNET is in §6).

## Upstream and licence

- TELNET source: the user's clone of https://github.com/ducasp/MSX-Development in
  `~/src/MSX-Development` (`UNAPI/TELNET/`, SDCC + Fusion-C). Its ANSI renderer is MSX2ANSI
  (`.../SDCC/MSX2ANSI/SOURCECODE/msx2ansi.asm`, V9938, by Tobias Keizer and ducasp).
- Licences (both from the source headers): TELNET is BSD-style plus "**may not be sold or used
  commercially** without permission" and "**source code of derivative works MUST be published**".
  MSX2ANSI: non-commercial use is free if code changes are published and the original authors are
  credited; commercial use needs the author's agreement. So jcterm must stay non-commercial, keep
  the original copyright notices, and have its source published.
- `LICENSE`: jcterm's own changes are MIT (GPL can't be used: it forbids the upstream
  no-commercial-use term), followed by the upstream licence texts. `README.md` is the public doc
  (build, requirements, ROMs, LINUX profile); keep it in step with the Makefile and key changes.

## Source layout

- `src/`: TELNET 2.10 (`UNAPI/TELNET/src`, plus its `README.MD` and `BUILDINSTRUCTIONS.MD`),
  `msx2ansi/`: MSX2ANSI 1.10 (`SDCC/MSX2ANSI/SOURCECODE/msx2ansi.asm`, `msx2ansi.h`,
  `README.MD`), both unchanged from ducasp's commit 50f70be; diff against it to see our changes.
  Upstream files keep their CRLF line endings. To re-baseline, copy those files again from
  `~/src/MSX-Development` (its committed state, not local edits there).
- The sources include `../../fusion-c/header/msx2ansi.h`, i.e. `/opt/fusion-c/header/msx2ansi.h`;
  the Makefile stops unless it equals `msx2ansi/msx2ansi.h`. When MSX2ANSI changes, the user
  copies it there (sudo), so give them the command.
- Fixes go upstream as `git am --keep-cr` patches against ducasp's repo (its paths): apply the
  jcterm commit to a scratch clone with `git am -p2 --directory=...` and `format-patch`; the
  result must match jcterm's file byte for byte. Files that sit outside `UNAPI/TELNET/src` upstream
  (`src/README.MD` is `UNAPI/TELNET/README.MD`) are copied into a scratch clone at their own paths
  instead. A new series goes in `upstream-patches/` (with a README.txt; the ignored
  `upstream-patches.zip` is its zipped copy). Earlier series (for d1e4f43 and 2916ed9) were
  merged and removed; they are in git history.
- Only the UNAPI build is made. `src/` also holds upstream's BaDCaT/Fossil serial variant
  (`AOFossilHelper.c`, `16C550CZiModem.c`, `fossil_interface.h`, `-DAO_FOSSIL_ADAPTER`), not built.

## Build and run

- Toolchain: the system SDCC 4.0.0 (`/usr/bin/sdcc`), not MSXgl's 4.6.0. ducasp builds 2.10 with
  4.1.0, but 4.0.0's build works (verified below); 4.2+ changed the calling convention that Fusion-C's and MSX2ANSI's assembly rely on.
  Fusion-C 1.2 (https://github.com/ericb59/Fusion-C-v1.2, CC BY-SA 4.0) is installed in
  `/opt/fusion-c` (`FUSIONC=` overrides it), with Konamiman's `asm.lib`/`asm.h` added. Don't put
  Fusion-C's "modified z80.lib" into the system SDCC: it comes from an older SDCC.
- `make` compiles `src/*.c`, assembles `msx2ansi/msx2ansi.asm` into `build/msx2ansi.lib`, links
  `build/JCTERM.COM` (`objcopy` replaces hex2bin) and builds `build/jcterm-net.dsk`: the shared
  MSX-DOS 2 floppy (`../personal-assets/msxdos2-720k.dsk`) plus JCTERM.COM, upstream's current
  TELNET.COM, its readme TELNET.TXT and manual TELMAN.TXT (from ducasp's `BINARY_PACK/TELNET.zip`, now 2.10;
  the user may redistribute it), TCPIP.COM, PING.COM, HGET.COM, `disk/AUTOEXEC.BAT` (`MODE 80`) and `disk/README.TXT`. Upstream binaries come from
  `../docs/unapi-tcpip/software/` (filled by its `fetch.sh`).
- The link warns that `_sprintf` is defined in both `fusion.lib` and SDCC's `z80.lib`. That's
  expected (upstream had it too): `fusion.lib` comes first, so Fusion-C's `sprintf` is used.
- `make run`: Philips NMS 8250 + `ASCII_MSX-DOS2` + `smxwifi` on openMSX 22 (`../openmsx22`, the
  Flatpak; 17.0 has no network device). The run targets take the `FS=1`, `VIDEO=1` and `CMDONLY=1`
  switches (see `../MSXDEV.md`, "Project Makefile").
- `release.sh`: the user's script for the next GitHub release (`v0.<N+1>`, `gh release create`
  with JCTERM.COM and `--generate-notes`). It publishes, so the user runs it, not Claude.
- MSX-DOS 2 needs a 128K mapper, so the Expert can't boot this disk (TELNET itself runs on MSX1
  under DOS 1).
- The disk image holds MSXDOS2.SYS/COMMAND2.COM from the user's SD card: don't commit or publish
  `build/`.

## Verified (2026-12-03)

Headless openMSX 22, NMS 8250: `TCPIP s` shows "ESP TCP-IP UNAPI", network OPEN. `TELNET
192.168.0.4:2323` against a test server on the host: TELNET replied WILL TTYPE / WILL NAWS, sent
NAWS 80x25 and TTYPE "ANSI", rendered colours, reverse video and cursor positioning, and sent
typed keys with CR.

`smxwifi` uses the host's sockets, so `TELNET 127.0.0.1` on the MSX reaches the host's own
telnetd. The user's telnetd listens on 0.0.0.0, but their iptables rules drop non-lo
connections: that is deliberate, use 127.0.0.1 for tests. Verified: Linux Mint login prompt shown.

Self-built TELNET.COM (26,901 bytes against the release's 27,054, so not byte-identical), same
headless NMS 8250 run: HISPAMSX ANSI splash rendered, `TELNET 127.0.0.1` reached the login prompt.

2026-12-12, 2.03 baseline: JCTERM.COM built with SDCC 4.0.0 from the 2.03 sources (31,317 bytes;
the release's TELNET.COM is 31,093), same headless run: v2.03 banner, `JCTERM 127.0.0.1` reached
the login prompt.

2026-12-14, 2.10 baseline (ducasp's 50f70be, with the NCURSES_GPM_TERMS fix): JCTERM.COM 31,344
bytes (the release's TELNET.COM is 31,120), same headless run: v2.10 banner, `JCTERM 127.0.0.1`
reached the login prompt.
