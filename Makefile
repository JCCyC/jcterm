# jcterm: an MSX terminal emulator for modern text-mode Linux.
#
# For now this builds the test disk: MSX-DOS 2 + networking tools + ducasp's
# TELNET 1.34 (the program jcterm starts from), and runs it on openMSX 22
# with the smxwifi TCP/IP UNAPI device (emulated ESP32 on the host network).

WS      := ..
NETBIN  := $(WS)/docs/unapi-tcpip/software/bin
DOS2DSK := $(WS)/personal-assets/msxdos2-720k.dsk
DISK    := build/jcterm-net.dsk

# Files added to the DOS 2 floppy: <host file>=<name on disk>
DISK_FILES := \
	build/TELNET.COM=TELNET.COM \
	build/TELNET.TXT=TELNET.TXT \
	$(NETBIN)/konamiman/TCPIP.COM=TCPIP.COM \
	$(NETBIN)/ducasp/HGET.COM=HGET.COM \
	disk/README.TXT=README.TXT

all: $(DISK)

build/TELNET.COM build/TELNET.TXT: $(NETBIN)/ducasp/TELNET.zip
	@mkdir -p build
	unzip -p $< Telnet.com > build/TELNET.COM
	unzip -p $< README.TXT | sed 's/\r*$$/\r/' > build/TELNET.TXT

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
nonzero = $(shell ([ $$(($(1)+0)) -ne 0 ] && echo 1) 2>/dev/null)
FS_MODE := $(if $(call nonzero,$(FS)),on,off)
VIDEO_ON := $(call nonzero,$(VIDEO))
CMDONLY_ON := $(call nonzero,$(CMDONLY))
OPENMSX_CMD = openmsx22 -command "set fullscreen $(FS_MODE)" $(1)$(if $(VIDEO_ON), -command "record start {$$v}")
OPENMSX = $(if $(CMDONLY_ON),@)$(if $(VIDEO_ON),mkdir -p videos; v=$(CURDIR)/videos/$@-$$(date +%Y%m%d-%H%M%S).avi; )$(if $(CMDONLY_ON),echo "$(subst ",\",$(OPENMSX_CMD))",$(OPENMSX_CMD)$(if $(VIDEO_ON),; \
	if [ -f "$$v" ]; then echo "Video created at $$v"; else echo "No video was created"; exit 1; fi))

# Philips NMS 8250 (MSX2, 128K mapper) + ASCII MSX-DOS 2 cartridge + smxwifi.
# openMSX 22 (Flatpak, via ../openmsx22): 17.0 has no network device.
# The Expert (MSX1, 64K, no mapper) can't run MSX-DOS 2.
run: $(DISK)
	$(call OPENMSX,-machine Philips_NMS_8250 -ext ASCII_MSX-DOS2 -ext smxwifi -diska $(CURDIR)/$(DISK))

clean:
	rm -f build/*.COM build/*.TXT build/*.dsk build/*.tmp

.PHONY: all run clean
