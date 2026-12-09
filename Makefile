ASM = pasmo
SRC = src/manic_tune.asm
HEX = build/manic_tune.hex
BIN = build/manic_tune.bin

all: $(HEX) $(BIN)

$(HEX): $(SRC)
	mkdir -p build
	$(ASM) --hex $(SRC) $(HEX)

$(BIN): $(SRC)
	mkdir -p build
	$(ASM) $(SRC) $(BIN)

clean:
	rm -rf build/*.hex build/*.bin

.PHONY: all clean
