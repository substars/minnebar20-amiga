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

# Strip SECTION directives — they cause cross-section PC expressions in -Fbin mode
$(FILE)-flat.asm: $(FILE).asm
	sed '/^[[:space:]]*SECTION/Id' $< > $@

# Splice the stripped source into boot.asm at the marker
boot-$(FILE).asm: boot.asm $(FILE)-flat.asm
	sed 's|;--- PUT MY CODE HERE ---|    INCLUDE "$(FILE)-flat.asm"|' boot.asm > $@

$(FILE)-boot.bin: boot-$(FILE).asm $(FILE)-flat.asm
	vasmm68k_mot -Fbin -o $@ $<

$(FILE).adf: $(FILE)-boot.bin
	dd if=/dev/zero bs=512 count=1760 of=$@
	dd if=$< of=$@ bs=512 skip=3 count=2 conv=notrunc
	python3 fix_checksum.py $@

adf: $(FILE).adf

install-adf: adf
	cp $(FILE).adf "$(ADF_DIR)"

clean:
	rm -f *.o *.exe *.bin *.adf boot-*.asm *-flat.asm
