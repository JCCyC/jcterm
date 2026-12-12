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
In JCTERM, F1-F5 and SHIFT+F1-F5 (= F6-F10) send the Linux
console's F-key codes, and HOME/INS/DEL send ESC[1~/ESC[2~/ESC[3~: use
TERM=cygwin on the host (TERM=linux breaks line drawing); jcterm's
README.md has a msxvars file that sets it. TELNET's own commands
moved to CTRL: CTRL+F1 file transfer, CTRL+F2 local echo,
CTRL+F3 CR/CRLF, CTRL+F5 quit.

TELNET.COM is upstream's current TELNET (2.03 or later), which merged
jcterm's changes as terminal profiles (CTRL+SHIFT+F5 = LINUX);
TELMAN.TXT is its manual, TELNET.TXT its changelog and licence. jcterm is
forked from TELNET 1.34 (c) 2019-2020 Oduvaldo Pavan Junior,
MSX2ANSI by Tobias Keizer and Oduvaldo Pavan Junior.
TCPIP.COM and PING.COM (c) Konamiman.
HGET 1.3 by Oduvaldo Pavan Junior, from Konamiman's HGET.
