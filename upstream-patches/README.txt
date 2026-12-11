Patches for ducasp/MSX-Development from jcterm
==============================================

jcterm (https://github.com/JCCyC/jcterm) is a fork of TELNET 1.34 and
MSX2ANSI 1.7 aimed at modern Linux hosts (ncurses apps such as mc, nano,
less and elinks). These are its changes to your code, rebased onto your
repo's layout. They are made against commit d1e4f43 and apply cleanly there
with:

    git am --keep-cr 000*.patch

(--keep-cr because the sources use CRLF line endings.)

MSX2ANSI (SDCC/MSX2ANSI/SOURCECODE/msx2ansi.asm)
  0001  Deferred wrap: printing in the last column no longer line-feeds at
        once. The wrap happens on the next printable character, and any
        cursor move cancels it, as on VT100/xterm. Without this, a full-width
        line on row 25 scrolls the whole screen.
  0002  The 4-byte color lookup table used by V9938_PrintChar must not cross
        a 256-byte page. In 1.7 it doesn't, but only by luck: 0001 moved it
        and garbled every character. PrintChar now reads a page-safe copy,
        set up at init and refreshed by V9938_SetColors.
  0003  ESC M (reverse index), and ESC[S / ESC[T now refresh the cursor's
        VRAM row (text printed right after them came out one row off).
  0005  Narrows 0001: a character in the last column wraps at once again,
        as in 1.7, except in the bottom-right corner, where the wrap stays
        deferred. TERM=cygwin/ansi (am without xenl) promise an immediate
        wrap, and ncurses apps such as htop garbled the screen without it;
        the corner exception still keeps a full bottom row (elinks' status
        bar) from scrolling the screen.
  0006  Reverse video survives a color change: after ESC[7m, a foreground
        color (30-37, 39) set the foreground and a background color
        (40-47, 49) the background directly, undoing the swap, so text came
        out unreversed. GNU screen sends 7 before its hardstatus colors, so
        its status line lost reverse video. While reversed, they now go to
        the swapped slots, as in xterm.

  Only msx2ansi.asm is changed. msx2ansirom.asm and the prebuilt
  msx2ansi.lib / msx2ansirom.lib are not touched: the .lib files need
  rebuilding, and the ROM version would need the same fixes made by hand.
  0001 changes behavior for every program using the library, though only
  at the right edge of the screen.

TELNET (UNAPI/TELNET/src/Telnet.c, Telnet.h)
  0004  F1-F5, SHIFT+F1-F5 (F6-F10), HOME, INS and DEL send Linux key codes
        (matching TERM=cygwin on the host). This changes the user interface:
        TELNET's own F1/F2/F3/F5 commands (file transfer, echo, CR/CRLF,
        quit) move to CTRL+F1/F2/F3/F5. Take it or leave it as you see fit;
        0001-0003, 0005 and 0006 don't depend on it.

The source code in each patch matches what jcterm builds and was tested on:
SDCC 4.0.0 + Fusion-C 1.2, openMSX (Philips NMS 8250 + smxwifi), against a
Linux telnetd. jcterm's other changes are not included here: include paths
for its own build, the rename to JCTERM.COM, and removing the HispaMSX
splash screen.
