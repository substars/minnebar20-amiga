# Amiga Demos

Motorola 68000 assembly demos for the Commodore Amiga, targeting AmigaOS via the Copper and Blitter custom chips.

For [Minnebar 20](https://sessions.minnestar.org/sessions/2011) -- thanks to everyone who organized and participated!

## External Resources

Here are some resources that I consulted to put this session together:

- [WinUAE](https://www.winuae.net) - the gold standard in Amiga emulation.
- [Boing! ball demo](https://www.sca.ch/amiga/guests/boing.html)
- [Juggler demo](https://www.randelshofer.ch/animations/anims/eric_graham/Juggler.anim.html)
- [Amiga Animations](https://www.randelshofer.ch/animations/amiga.html)
- [68000 Assembly programming for the The Commodore Amiga (500)](https://www.chibiakumas.com/68000/amiga.php)
- [Amiga Hardware Reference Manual](https://www.amigarealm.com/computing/nkb6e.htm)
- [Meet the Copper](https://www.youtube.com/watch?v=fdVrh7RnS-0)
- [Brute Force Colors!](https://arnaud-carre.github.io/2022-12-30-amiga-ham/)

## Demo Code

| File | Description |
|------|-------------|
| `copperlist.asm` | Simple Copper demo — allocates Chip RAM at runtime, installs a 7-color copperlist, waits for left mouse button |
| `rainbow.asm` | Static rainbow gradient — uses a hardcoded copperlist to sweep through red → orange → yellow → green → cyan → blue → purple |
| `gradient.asm` | Smooth rainbow gradient — 150-scanline color transition with 2-scanline steps across the full spectrum |
| `gradient-blitter.asm` | Animated cycling gradient — uses the Blitter to stride-copy 76 colors from a cycling offset into the copperlist each frame |

## Prerequisites

### Assembler — vasm

Download the **Motorola syntax** build of [vasm](http://sun.hasenbraten.de/vasm/):

```
vasmm68k_mot
```

On Debian/Ubuntu you can build it from source:

```sh
wget http://sun.hasenbraten.de/vasm/release/vasm.tar.gz
tar xf vasm.tar.gz && cd vasm
make CPU=m68k SYNTAX=mot
sudo cp vasmm68k_mot /usr/local/bin/
```

### Linker — vlink

Download [vlink](http://sun.hasenbraten.de/vlink/):

```sh
wget http://sun.hasenbraten.de/vlink/release/vlink.tar.gz
tar xf vlink.tar.gz && cd vlink
make
sudo cp vlink /usr/local/bin/
```

### ADF tool — gadf

[gadf](https://github.com/sphair/gadf) creates bootable Amiga Disk File images from an AmigaOS executable.
Install the executable in your path.

### make

Any standard `make` (GNU make works).

## Building

### Build an executable (.exe)

```sh
make                      # builds rainbow.exe (default)
make FILE=gradient        # builds gradient.exe
make FILE=gradient-blitter
make FILE=copperlist
```

The Makefile assembles the `.asm` to a `.o` hunk object, then links it into an AmigaOS hunk executable.

### Create a bootable ADF

```sh
make adf                      # builds rainbow.adf
make adf FILE=gradient-blitter
```

This calls `gadf -i <file>.exe` to produce a bootable 880 KB ADF image.

### Install targets (WSL / WinUAE setup)

The Makefile has two install targets that copy output to paths read from environment variables.

- set `AMIGA_DIR` to an output directory for executables (e.g. for mounting in emulator environments)
- set `ADF_DIR` to an output directory for ADF disk images (for booting or writing to a real disk)

```sh
export AMIGA_DIR="/path/to/emulator/shared/folder"
export ADF_DIR="/mnt/c/Users/Public/Documents/Amiga Files/demodisks"

make install        # copies .exe to AMIGA_DIR (for mounting in emulator)
make install-adf    # copies .adf to ADF_DIR (for disk swapping in emulator)
```

Both variables must be set before running the install targets; `make` will error with a clear message if either is missing.

### Clean Up

```sh
make clean
```

## Running

Boot the ADF in any Amiga emulator (WinUAE, FS-UAE) or on real hardware. The demos take over the display directly and run until reset; `copperlist.asm` additionally exits cleanly on left mouse button press.
