ASM = pasmo
SRC = src/manic_miner.asm
HEX = build/manic_miner.hex

all: $(HEX)

$(HEX): $(SRC)
	mkdir -p build
	$(ASM) --hex $(SRC) $(HEX)

clean:
	rm -rf build/*.hex

.PHONY: all clean
