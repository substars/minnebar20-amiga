FILE         ?= rainbow
AMIGA_DIR    ?= $(error AMIGA_DIR is not set)
ADF_DIR      ?= $(error ADF_DIR is not set)

.PHONY: build install adf install-adf clean

build: $(FILE).exe

%.exe: %.o # run the linker
	vlink -b amigahunk -o $@ $<

%.o: %.asm # run the Motorola assembler
	vasmm68k_mot -Fhunk -nosym -o $@ $<

install: build
	cp $(FILE).exe "$(AMIGA_DIR)"

adf: $(FILE).exe
	./gadf -i $<

install-adf: adf
	cp $(FILE).adf "$(ADF_DIR)"

clean:
	rm -f *.o *.exe *.adf
