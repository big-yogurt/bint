default: all

AS=fasm

all:
	$(AS) src/bint.asm
	mv src/bint src/..

clean:
	rm bint
