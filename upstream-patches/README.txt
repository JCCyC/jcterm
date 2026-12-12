Patches for ducasp/MSX-Development from jcterm
==============================================

jcterm (https://github.com/JCCyC/jcterm) builds TELNET 2.03 and MSX2ANSI
1.10 from your sources and tests them against modern Linux hosts. These
are its changes to your code, in your repo's layout. They are made against
commit 2916ed9 and apply cleanly there with:

    git am --keep-cr 000*.patch

(--keep-cr because the sources use CRLF line endings.)

TELNET (UNAPI/TELNET/src/Telnet.h, UNAPI/TELNET/README.MD)
  0001  The LINUX profile's setup line (second CTRL+SHIFT+F5) also sends
        "export NCURSES_GPM_TERMS=". With TERM=linux, ncurses connects to
        the host's GPM mouse daemon if one is running. GPM only works on a
        real console, so gpm drops the connection, and ncurses (6.3) then
        waits for input with no timeout: htop's process list stopped
        refreshing until a key was pressed. It happens on a local pty too,
        without telnet, and htop's -M (no mouse) doesn't help. An empty
        NCURSES_GPM_TERMS turns ncurses' GPM support off; it is harmless
        on hosts without gpm. README.MD explains it.

The source code in each patch matches what jcterm builds and was tested on:
SDCC 4.0.0 + Fusion-C 1.2, openMSX 22 (Philips NMS 8250 + smxwifi), against
a Linux telnetd on a host running gpm. Apart from these patches, jcterm's
copies of your sources are unchanged from 2916ed9.
