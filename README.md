# Manic Miner Music for Southern Cross Z80 SBC

A ZX Spectrum **Manic Miner** (1983, Matthew Smith) bemutató mód (demo mode) zenéjének (*A hegyi király csarnokában*), 1 bites Z80 assembly portja a **Southern Cross Z80** egykártyás számítógépre.

## Hardveres működés
- **Processzor:** Zilog Z80 (4 MHz)
- **Hangszóró I/O port:** `85h` (D7 bit / `80h` maszk)
- **Kezdő memóriacím:** `2000h` (User RAM)

## Fordítás (Linux / WSL)
Szükséges eszköz: `pasmo` Z80 cross-assembler.

```bash
make
```

A fordítás eredménye a `build/` mappában jön létre:
- `build/manic_tune.hex` – Intel HEX formátum soros portos feltöltéshez
- `build/manic_tune.bin` – Nyers gépi kódú bináris

## Futtatás a Southern Cross Z80-on
1. Töltsd fel a `build/manic_tune.hex` fájlt a monitorprogram soros betöltőjén keresztül a `2000h` címre.
2. Állítsd a címet `2000h`-ra, majd nyomd meg a **GO** gombot.
3. A dallam lejátszása után a program `RET` utasítással visszatér a monitorba.
# southern-cross-manic-miner
