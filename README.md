# Manic Miner Music for Southern Cross Z80 SBC

A ZX Spectrum **Manic Miner** (1983, Matthew Smith) játékbeli zenéjének (*Edvard Grieg: A hegyi király csarnokában / In the Hall of the Mountain King*) önálló, megszakításmentes (`DI`/`EI`), 1 bites Z80 assembly portja a **Southern Cross Z80** egykártyás számítógépre.

## Hardveres és szoftveres jellemzők
- **Processzor:** Zilog Z80 (4,00 MHz-re kalibrált időzítés)
- **Hangszóró I/O port:** `85h` (D7 bit / `80h` maszk)
- **Kezdő memóriacím:** `2000h` (User RAM)
- **Időzítés:** Állandó időtartamú (constant-time) hanggenerátor rutin, így a ritmus és a staccato szünetek függetlenek a hangmagasságtól.

## Projekt felépítése
```text
├── src/
│   └── manic_miner.asm      # Teljes Z80 assembly forráskód és kottaadatok
├── build/
│   ├── manic_miner.hex      # Soros porton feltölthető Intel HEX fájl
├── Makefile                 # Automatizált fordítás pasmo assemblerrel
└── README.md
```

## Fordítás (Linux / WSL)
Szükséges eszköz: `pasmo` Z80 cross-assembler (`sudo apt install pasmo`).

```bash
make
```

## Futtatás a Southern Cross Z80-on
1. Töltsd fel a `build/manic_miner.hex` fájlt a monitorprogram soros betöltőjén keresztül a `2000h` memóriacímre.
2. Állítsd a címet `2000h`-ra, majd nyomd meg a **GO** gombot.
3. A 3 gyorsuló kör lejátszása után a program kikapcsolja a hangszórót, visszaállítja a megszakításokat (`EI`), és `RET` utasítással visszatér a monitorprogramba.
