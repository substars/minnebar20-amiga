TRANSFER_DIR = /mnt/c/Users/Public/Documents/Amiga Files/transfer/demos

.PHONY: build install

build: rainbow.exe

rainbow.exe: rainbow.o
	vlink -b amigahunk -o rainbow.exe rainbow.o

rainbow.o: rainbow.asm
	vasmm68k_mot -Fhunk -nosym -o rainbow.o rainbow.asm

install: build
	cp rainbow.exe "$(TRANSFER_DIR)"
