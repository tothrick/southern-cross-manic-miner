; ============================================================================
; Manic Miner (1983) - Title Screen Music ("The Blue Danube" by J. Strauss II)
; Ported from ZX Spectrum (port 0xFE) to Southern Cross Z80 SBC (port 0x85)
; Start address: 0x2000 (User RAM)
; ============================================================================

        ORG 2000h

START:
        LD HL, TUNE_DATA        ; Kottatablazat kezdocime
        LD B, 00h               ; Hangjegy szamlalo inicializalasa

NEXT_NOTE:
        LD A, (HL)              ; Hangjegy hossza (tempo) beolvasasa
        CP 0FFh                 ; Vege jel (0xFF) ellenorzese?
        JR Z, TUNE_END          ; Ha vege, kilepes a monitorba

        LD C, A                 ; C = hangjegy idotartama
        INC HL
        LD D, (HL)              ; D = 1. szolam frekvencia oszto (dallam)
        INC HL
        LD E, (HL)              ; E = 2. szolam frekvencia oszto (basszus)
        INC HL

        PUSH HL                 ; Kottamutato mentese
        CALL PLAY_DUAL_NOTE     ; Ketszolamu hang megszolaltatasa
        POP HL                  ; Kottamutato visszaallitasa

        ; Rovid szunet a hangjegyek kozott (staccato hatas)
        LD BC, 0400h
GAP_LOOP:
        DEC BC
        LD A, B
        OR C
        JR NZ, GAP_LOOP

        JR NEXT_NOTE

TUNE_END:
        XOR A                   ; Hangszoro es kijelzo bit torlese
        OUT (85h), A
        RET                     ; Visszateres a Southern Cross monitorba

; ----------------------------------------------------------------------------
; Ketszolamu 1-bites beeper rutin (Matthew Smith algoritmusa alapjan)
; Bemenet: C = idotartam, D = 1. frekvencia, E = 2. frekvencia
; Kimenet: 85h port D7 bit (80h maszk)
; ----------------------------------------------------------------------------
PLAY_DUAL_NOTE:
        LD H, D                 ; H = 1. szolam aktualis szamlalo
        LD L, E                 ; L = 2. szolam aktualis szamlalo
        XOR A                   ; A = 00h (hangszoro kimeneti allapot)
        LD B, 00h               ; Belso idozito ciklus (256 lepes)

TONE_LOOP:
        OUT (85h), A            ; Hangszoro allapot kiirasa a 85h portra

        DEC H                   ; 1. szolam szamlalo csokkentese
        JR NZ, CHECK_VOICE2     ; Ha nem nulla, ugras a 2. szolamra
        LD H, D                 ; Szamlalo ujratoltese
        XOR 80h                 ; Hangszoro bit (D7) megforditasa

CHECK_VOICE2:
        DEC L                   ; 2. szolam szamlalo csokkentese
        JR NZ, TIMING_PAD       ; Ha nem nulla, idozites kiegyenlitese
        LD L, E                 ; Szamlalo ujratoltese
        XOR 80h                 ; Hangszoro bit (D7) megforditasa
        JR CONTINUE_LOOP

TIMING_PAD:
        NOP                     ; T-allapot (orajelek) kiegyenlitese,
        NOP                     ; hogy a ket ag azonos ideig tartson

CONTINUE_LOOP:
        DJNZ TONE_LOOP          ; Belso 256-os ciklus
        DEC C                   ; Kulso idotartam csokkentese
        JR NZ, TONE_LOOP        ; Ismetles, amig C el nem eri a 0-t
        RET

; ----------------------------------------------------------------------------
; Kottaadatok: [Idotartam, 1. szolam oszto, 2. szolam oszto]
; "Kek Duna keringo" nyitotema
; ----------------------------------------------------------------------------
TUNE_DATA:
        DB 30h, 98h, 98h        ; D4
        DB 30h, 98h, 98h        ; D4
        DB 30h, 79h, 98h        ; F#4 + D4
        DB 30h, 66h, 98h        ; A4  + D4
        DB 60h, 66h, 98h        ; A4  + D4 (hosszu)
        DB 18h, 00h, 00h        ; Szunet
        DB 30h, 33h, 66h        ; A5  + A4
        DB 30h, 33h, 66h        ; A5  + A4
        DB 18h, 00h, 00h        ; Szunet
        DB 30h, 3Ch, 66h        ; F#5 + A4
        DB 30h, 3Ch, 66h        ; F#5 + A4
        DB 30h, 98h, 98h        ; D4
        DB 30h, 98h, 98h        ; D4
        DB 30h, 79h, 98h        ; F#4 + D4
        DB 30h, 66h, 98h        ; A4  + D4
        DB 60h, 66h, 98h        ; A4  + D4 (hosszu)
        DB 18h, 00h, 00h        ; Szunet
        DB 30h, 2Dh, 66h        ; B5  + A4
        DB 30h, 2Dh, 66h        ; B5  + A4
        DB 18h, 00h, 00h        ; Szunet
        DB 30h, 36h, 66h        ; G5  + A4
        DB 30h, 36h, 66h        ; G5  + A4
        DB 0FFh                 ; Zene vege marker
