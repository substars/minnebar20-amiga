FILE         ?= rainbow
TRANSFER_DIR  = /mnt/c/Users/Public/Documents/Amiga Files/transfer/demos
ADF_DIR       = /mnt/c/Users/Public/Documents/Amiga Files/demodisks

.PHONY: build install adf install-adf clean

build: $(FILE).exe

%.exe: %.o
	vlink -b amigahunk -o $@ $<

%.o: %.asm
	vasmm68k_mot -Fhunk -nosym -o $@ $<

install: build
	cp $(FILE).exe "$(TRANSFER_DIR)"

adf: $(FILE).exe
	./gadf -i $<

install-adf: adf
	cp $(FILE).adf "$(ADF_DIR)"

clean:
	rm -f *.o *.exe *.adf
