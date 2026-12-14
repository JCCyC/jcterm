jcterm test disk: MSX-DOS 2 + jcterm + TCP/IP UNAPI tools
https://github.com/JCCyC/jcterm

Needs MSX-DOS 2 (128K mapper) and a TCP/IP UNAPI implementation
(openMSX 22 "smxwifi", GR8NET, ObsoNET, SM-X Wi-Fi...).

  TCPIP S                 show the UNAPI implementation and IP settings
  JCTERM host[:port]      telnet (port 23 if omitted); CTRL+F5 quits
  JCTERM 192.168.0.10     e.g. a Linux machine running telnetd
  JCTERM 127.0.0.1        in openMSX smxwifi: the host's own telnetd
  HGET url /L:FILE        HTTP/HTTPS download
  PING host               ICMP echo; ENTER sends another, other keys quit
                          (openMSX smxwifi has no ping: it says so)

AUTOEXEC.BAT sets MODE 80 (80-column text) at boot.
JCTERM is TELNET 2.10 built from source; TELMAN.TXT is its manual.
For a Linux host press CTRL+SHIFT+F5 (LINUX profile), log in, and
press it again at the prompt to set LANG=C, LANGUAGE=en, TERM=linux
and an empty NCURSES_GPM_TERMS (else htop may not refresh).

TELNET.COM is upstream's released TELNET, to compare with JCTERM;
TELNET.TXT is its changelog and licence.
TELNET 2.10 (c) 2019-2026 Oduvaldo Pavan Junior / Piter Punk / JCCyC,
MSX2ANSI by Tobias Keizer and Oduvaldo Pavan Junior.
TCPIP.COM and PING.COM (c) Konamiman.
HGET 1.3 by Oduvaldo Pavan Junior, from Konamiman's HGET.
