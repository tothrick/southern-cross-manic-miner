; ============================================================================
; Manic Miner (1983) - In-Game / Demo Mode Music
; ("In the Hall of the Mountain King" by Edvard Grieg)
; Target: Southern Cross Z80 SBC (4 MHz, Speaker on port 85h bit D7)
; Start address: 2000h
; ============================================================================

        ORG 2000h

START:
        LD HL, MOUNTAIN_KING    ; Kottatablazat kezdocime

NEXT_NOTE:
        LD A, (HL)              ; Hangjegy frekvencia oszto
        CP 0FFh                 ; Vege jel (0xFF)?
        JR Z, TUNE_END

        LD D, A                 ; D = frekvencia oszto
        INC HL
        LD C, (HL)              ; C = hanghossz (also bajt)
        INC HL
        LD B, (HL)              ; B = hanghossz (felso bajt)
        INC HL

        LD A, D
        OR A                    ; Szunet (00h)?
        JR Z, DO_REST

        PUSH HL
        CALL PLAY_TONE          ; Tiszta negyszogjel generalasa
        POP HL

        ; Rovid staccato szunet a hangjegyek kozott
        LD BC, 1200h
GAP_LOOP:
        DEC BC
        LD A, B
        OR C
        JR NZ, GAP_LOOP
        JR NEXT_NOTE

DO_REST:
        ; Szunet idozitese (BC * belso ciklus)
REST_OUTER:
        LD E, 80h
REST_INNER:
        DEC E
        JR NZ, REST_INNER
        DEC BC
        LD A, B
        OR C
        JR NZ, REST_OUTER
        JR NEXT_NOTE

TUNE_END:
        XOR A                   ; Hangszoro kikapcsolasa
        OUT (85h), A
        RET                     ; Visszateres a monitorba

; ----------------------------------------------------------------------------
; Kalibralt 4 MHz-es hangkelto rutin (torzitasmentes C4-C5 tartomany)
; Bemenet: D = felperiodus oszto, BC = felperiodusok szama (hanghossz)
; ----------------------------------------------------------------------------
PLAY_TONE:
        XOR A                   ; A = 00h (hangszoro alapallapot)

TONE_HALF_CYCLE:
        XOR 80h                 ; D7 bit billegtetese
        OUT (85h), A            ; Kiiras a 85h portra

        LD E, D                 ; Felperiodus kesleltetes betoltese
DELAY_LOOP:
        NOP                     ; Idohuzo utasitasok a pontos zenei
        NOP                     ; hangmagassag beallitasahoz (4 MHz)
        NOP
        NOP
        DEC E
        JR NZ, DELAY_LOOP

        DEC BC                  ; 16-bites periodusszamlalo csokkentese
        LD E, A                 ; Hangszoro allapot ideiglenes mentese
        LD A, B
        OR C
        LD A, E                 ; Hangszoro allapot visszaallitasa
        JR NZ, TONE_HALF_CYCLE
        RET

; ----------------------------------------------------------------------------
; Kottaadatok: [Frekvencia oszto (4 MHz kalibralt), Hossz LO, Hossz HI]
; Edvard Grieg: "A hegyi kiraly csarnokaban" - teljes tema
; ----------------------------------------------------------------------------
MOUNTAIN_KING:
        ; 1. sor: C4 - D4 - Eb4 - F4 - G4 - Eb4 - G4
        DB 0E5h, 048h, 000h     ; C4  (261.6 Hz)
        DB 0CCh, 050h, 000h     ; D4  (293.7 Hz)
        DB 0C0h, 056h, 000h     ; Eb4 (311.1 Hz)
        DB 0ACh, 060h, 000h     ; F4  (349.2 Hz)
        DB 099h, 06Ch, 000h     ; G4  (392.0 Hz)
        DB 0C0h, 056h, 000h     ; Eb4 (311.1 Hz)
        DB 099h, 0D8h, 000h     ; G4  (hosszu)

        ; 2. sor: F#4 - D4 - F#4 - F4 - Db4 - F4
        DB 0A2h, 066h, 000h     ; F#4 (370.0 Hz)
        DB 0CCh, 050h, 000h     ; D4  (293.7 Hz)
        DB 0A2h, 0CCh, 000h     ; F#4 (hosszu)
        DB 0ACh, 060h, 000h     ; F4  (349.2 Hz)
        DB 0D8h, 04Ch, 000h     ; Db4 (277.2 Hz)
        DB 0ACh, 0C0h, 000h     ; F4  (hosszu)

        ; 3. sor: C4 - D4 - Eb4 - F4 - G4 - Eb4 - G4
        DB 0E5h, 048h, 000h     ; C4
        DB 0CCh, 050h, 000h     ; D4
        DB 0C0h, 056h, 000h     ; Eb4
        DB 0ACh, 060h, 000h     ; F4
        DB 099h, 06Ch, 000h     ; G4
        DB 0C0h, 056h, 000h     ; Eb4
        DB 099h, 06Ch, 000h     ; G4

        ; 4. sor: C5 - A4 - G4 - Eb4 - G4 - C5
        DB 072h, 090h, 000h     ; C5  (523.3 Hz)
        DB 088h, 07Ah, 000h     ; A4  (440.0 Hz)
        DB 099h, 06Ch, 000h     ; G4  (392.0 Hz)
        DB 0C0h, 056h, 000h     ; Eb4 (311.1 Hz)
        DB 099h, 06Ch, 000h     ; G4  (392.0 Hz)
        DB 072h, 020h, 001h     ; C5  (hosszu)

        ; 5. sor (ismetles magasabb fekvesben): G4 - A4 - Bb4 - C5 - D5 - Bb4 - D5
        DB 099h, 06Ch, 000h     ; G4
        DB 088h, 07Ah, 000h     ; A4
        DB 080h, 082h, 000h     ; Bb4 (466.2 Hz)
        DB 072h, 090h, 000h     ; C5  (523.3 Hz)
        DB 066h, 0A2h, 000h     ; D5  (587.3 Hz)
        DB 080h, 082h, 000h     ; Bb4
        DB 066h, 044h, 001h     ; D5  (hosszu)

        ; 6. sor: Eb5 - Bb4 - Eb5 - D5 - Bb4 - D5
        DB 060h, 0ACh, 000h     ; Eb5 (622.3 Hz)
        DB 080h, 082h, 000h     ; Bb4
        DB 060h, 058h, 001h     ; Eb5 (hosszu)
        DB 066h, 0A2h, 000h     ; D5
        DB 080h, 082h, 000h     ; Bb4
        DB 066h, 044h, 001h     ; D5  (hosszu)

        ; 7. sor (zaro futam): G4 - A4 - Bb4 - C5 - D5 - Bb4 - D5 - G5 - F5 - D5 - Bb4 - D5 - G5
        DB 099h, 06Ch, 000h     ; G4
        DB 088h, 07Ah, 000h     ; A4
        DB 080h, 082h, 000h     ; Bb4
        DB 072h, 090h, 000h     ; C5
        DB 066h, 0A2h, 000h     ; D5
        DB 080h, 082h, 000h     ; Bb4
        DB 066h, 0A2h, 000h     ; D5
        DB 04Ch, 0D8h, 000h     ; G5  (784.0 Hz)
        DB 056h, 0C0h, 000h     ; F5  (698.5 Hz)
        DB 066h, 0A2h, 000h     ; D5
        DB 080h, 082h, 000h     ; Bb4
        DB 066h, 0A2h, 000h     ; D5
        DB 04Ch, 0B0h, 001h     ; G5  (zaro hosszu hang)

        DB 0FFh                 ; Vege marker
