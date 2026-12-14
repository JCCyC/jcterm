# jcterm: an MSX terminal emulator for modern text-mode Linux.
#
# Builds JCTERM.COM from src/ (ducasp's TELNET 1.34, the program jcterm starts
# from) and msx2ansi/ (its V9938 ANSI renderer), puts it on the test disk
# (MSX-DOS 2 + networking tools) and runs that on openMSX 22 with the smxwifi
# TCP/IP UNAPI device (emulated ESP32 on the host network).
#
# Toolchain: the system SDCC 4.0.0 (the version TELNET 1.34 was built with;
# 4.2+ changed the calling convention that Fusion-C and MSX2ANSI rely on) and
# Fusion-C 1.2 in $(FUSIONC), with Konamiman's asm.lib/asm.h added to it.

# Inputs from outside this repo (see README.md, "Building"); override on the
# command line, e.g. make DOS2DSK=~/msxdos2.dsk NETBIN=~/netbin
WS      := ..
NETBIN  ?= $(WS)/docs/unapi-tcpip/software/bin
DOS2DSK ?= $(WS)/personal-assets/msxdos2-720k.dsk
DISK    := build/jcterm-net.dsk

# Files added to the DOS 2 floppy: <host file>=<name on disk>
DISK_FILES := \
	build/JCTERM.COM=JCTERM.COM \
	build/TELNET.TXT=TELNET.TXT \
	build/TELMAN.TXT=TELMAN.TXT \
	build/TELNET.COM=TELNET.COM \
	$(NETBIN)/konamiman/TCPIP.COM=TCPIP.COM \
	$(NETBIN)/konamiman/PING.COM=PING.COM \
	$(NETBIN)/ducasp/HGET.COM=HGET.COM \
	disk/AUTOEXEC.BAT=AUTOEXEC.BAT \
	disk/README.TXT=README.TXT

all: $(DISK)

# --- JCTERM.COM ---------------------------------------------------------------

FUSIONC ?= /opt/fusion-c
OBJ     := build/obj
SDCC    := sdcc
# The sources include "../../fusion-c/header/<file>.h", which -I$(FUSIONC)/header
# resolves to $(FUSIONC)/header: its msx2ansi.h must be MSX2ANSI 1.10's (the copy
# in msx2ansi/).
CFLAGS  := -mz80 --opt-code-speed --disable-warning 196 --allow-unsafe-read \
	-I$(FUSIONC)/header
LDFLAGS := -mz80 --no-std-crt0 --out-fmt-ihx --code-loc 0x180 --data-loc 0x0
# The UNAPI build. src/ also holds upstream's BaDCaT/Fossil serial variant
# (AOFossilHelper.c, 16C550CZiModem.c, -DAO_FOSSIL_ADAPTER), not built here.
TELNET_SRC := Telnet print UnapiHelper XYMODEM
TELNET_REL := $(TELNET_SRC:%=$(OBJ)/%.rel)

$(OBJ)/%.rel: src/%.c $(wildcard src/*.h) $(OBJ)/hdrcheck
	@mkdir -p $(OBJ)
	$(SDCC) $(CFLAGS) -c $< -o $@

$(OBJ)/hdrcheck: msx2ansi/msx2ansi.h $(FUSIONC)/header/msx2ansi.h
	@mkdir -p $(OBJ)
	@cmp -s $^ || { echo "$(FUSIONC)/header/msx2ansi.h differs from msx2ansi/msx2ansi.h: copy ours there"; exit 1; }
	@touch $@

build/msx2ansi.lib: msx2ansi/msx2ansi.asm
	@mkdir -p $(OBJ)
	sdasz80 -o $(OBJ)/msx2ansi.rel $<
	rm -f $@ && sdar -rc $@ $(OBJ)/msx2ansi.rel

# Library order as upstream: fusion.lib comes before SDCC's z80.lib, so the
# linker takes Fusion-C's sprintf and warns that z80.lib has one too.
build/JCTERM.ihx: $(TELNET_REL) build/msx2ansi.lib
	$(SDCC) $(LDFLAGS) -o $@ $(FUSIONC)/include/crt0_msxdos_advanced.rel \
		build/msx2ansi.lib $(FUSIONC)/lib/asm.lib $(FUSIONC)/lib/fusion.lib $(TELNET_REL)

# A .COM loads at 0100h; pad gaps with FFh as hex2bin does.
build/JCTERM.COM: build/JCTERM.ihx
	objcopy -I ihex -O binary --gap-fill 0xff $< $@
	@ls -l $@

# Upstream's current TELNET (ducasp's BINARY_PACK/TELNET.zip, 2.10 or later, with
# jcterm's patches merged), its readme (changelog, licence) and its manual, to
# compare with JCTERM.COM.
build/TELNET.TXT: $(NETBIN)/ducasp/TELNET.zip
	@mkdir -p build
	unzip -p $< README.TXT | sed 's/\r*$$/\r/' > $@

build/TELMAN.TXT: $(NETBIN)/ducasp/TELNET.zip
	@mkdir -p build
	unzip -p $< MANUAL.TXT | sed 's/\r*$$/\r/' > $@

build/TELNET.COM: $(NETBIN)/ducasp/TELNET.zip
	@mkdir -p build
	unzip -p $< Telnet.com > $@

$(DISK): $(DOS2DSK) $(foreach f,$(DISK_FILES),$(firstword $(subst =, ,$(f)))) Makefile
	@mkdir -p build
	cp $(DOS2DSK) $@.tmp
	$(foreach f,$(DISK_FILES),mcopy -o -i $@.tmp $(firstword $(subst =, ,$(f))) ::$(lastword $(subst =, ,$(f))) &&) true
	mv $@.tmp $@
	@mdir -i $@ ::

# Any run target: make FS=1 run starts openMSX fullscreen (else windowed),
# make VIDEO=1 run records the session to videos/<target>-<date>-<time>.avi.
# make CMDONLY=1 run only prints the openMSX command (after building).
# Each switch is on only when it's a nonzero number.
# $(call OPENMSX,machine and media options)
# openMSX 22 or newer; openmsx22 is the workspace's wrapper for the Flatpak.
OPENMSX_BIN ?= $(if $(shell command -v openmsx22),openmsx22,openmsx)
nonzero = $(shell ([ $$(($(1)+0)) -ne 0 ] && echo 1) 2>/dev/null)
FS_MODE := $(if $(call nonzero,$(FS)),on,off)
VIDEO_ON := $(call nonzero,$(VIDEO))
CMDONLY_ON := $(call nonzero,$(CMDONLY))
OPENMSX_CMD = $(OPENMSX_BIN) -command "set fullscreen $(FS_MODE)" $(1)$(if $(VIDEO_ON), -command "record start {$$v}")
OPENMSX = $(if $(CMDONLY_ON),@)$(if $(VIDEO_ON),mkdir -p videos; v=$(CURDIR)/videos/$@-$$(date +%Y%m%d-%H%M%S).avi; )$(if $(CMDONLY_ON),echo "$(subst ",\",$(OPENMSX_CMD))",$(OPENMSX_CMD)$(if $(VIDEO_ON),; \
	if [ -f "$$v" ]; then echo "Video created at $$v"; else echo "No video was created"; exit 1; fi))

# Philips NMS 8250 (MSX2, 128K mapper) + ASCII MSX-DOS 2 cartridge + smxwifi.
# openMSX 22 (Flatpak, via ../openmsx22): 17.0 has no network device.
# The Expert (MSX1, 64K, no mapper) can't run MSX-DOS 2.
# Host dead keys (US-International ' " ` ~ ^): openMSX 21.0-22.0 drop the text they
# compose (openMSX issue #1441, fixed after 22.0 by PR #2268), and Xlib's compose
# swallows their key events, so even POSITIONAL mode sees nothing. An empty compose
# table (XCOMPOSEFILE=/dev/null, for openMSX only) lets the key events through, and
# POSITIONAL mode maps them to the MSX keys in the same place.
run: export XCOMPOSEFILE = /dev/null
run: $(DISK)
	$(call OPENMSX,-machine Philips_NMS_8250 -ext ASCII_MSX-DOS2 -ext smxwifi -command "set kbd_mapping_mode POSITIONAL" -diska $(CURDIR)/$(DISK))

clean:
	rm -rf build/obj build/*.COM build/*.TXT build/*.dsk build/*.tmp build/*.ihx \
		build/*.lk build/*.map build/*.noi build/*.lib

.PHONY: all run clean
