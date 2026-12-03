jcterm test disk: MSX-DOS 2 + TCP/IP UNAPI tools

Needs MSX-DOS 2 (128K mapper) and a TCP/IP UNAPI implementation
(openMSX 22 "smxwifi", GR8NET, ObsoNET, SM-X Wi-Fi...).

  TCPIP S                 show the UNAPI implementation and IP settings
  TELNET host[:port]      telnet (port 23 if omitted); F5 quits
  TELNET 192.168.0.10     e.g. a Linux machine running telnetd
  TELNET 127.0.0.1        in openMSX smxwifi: the host's own telnetd
  HGET url /L:FILE        HTTP/HTTPS download
  PING host               ICMP echo; ENTER sends another, other keys quit
                          (openMSX smxwifi has no ping: it says so)

AUTOEXEC.BAT sets MODE 80 (80-column text) at boot.
TELNET.TXT is TELNET's own manual (options a, r, o, c) and licence.
TELNET 1.34 (c) 2019-2020 Oduvaldo Pavan Junior.
TCPIP.COM and PING.COM (c) Konamiman.
HGET 1.3 by Oduvaldo Pavan Junior, from Konamiman's HGET.
