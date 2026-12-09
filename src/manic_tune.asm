; ============================================================================
; Manic Miner (1983) - In-Game / Demo Mode Music
; ("In the Hall of the Mountain King" by Edvard Grieg)
; Ported from ZX Spectrum (port 0xFE) to Southern Cross Z80 SBC (port 0x85)
; Start address: 0x2000 (User RAM)
; ============================================================================

        ORG 2000h

START:
        LD HL, MOUNTAIN_KING    ; Kottatablazat kezdocime

NEXT_NOTE:
        LD A, (HL)              ; Hangjegy frekvencia oszto beolvasasa
        CP 0FFh                 ; Vege jel (0xFF) ellenorzese
        JR Z, TUNE_END          ; Ha vege, visszateres a monitorba

        INC HL
        LD B, (HL)              ; Hangjegy idotartama (ciklusok szama)
        INC HL

        OR A                    ; Szunet (00h) ellenorzese
        JR Z, REST_NOTE

        PUSH HL                 ; Kottamutato mentese
        CALL PLAY_BEEP          ; Hang megszolaltatasa
        POP HL                  ; Kottamutato visszaallitasa

        ; Rovid szunet ket hangjegy kozott (a jellegzetes staccato hangzasert)
        LD DE, 0600h
STACCATO_GAP:
        DEC DE
        LD A, D
        OR E
        JR NZ, STACCATO_GAP

        JR NEXT_NOTE

REST_NOTE:
        ; Szunet idozitese
        LD DE, 1800h
REST_LOOP:
        DEC DE
        LD A, D
        OR E
        JR NZ, REST_LOOP
        JR NEXT_NOTE

TUNE_END:
        XOR A                   ; Hangszoro bit torlese
        OUT (85h), A
        RET                     ; Visszateres a Southern Cross monitorba

; ----------------------------------------------------------------------------
; Egyszolamu, nagy sebessegu beeper rutin (Manic Miner demo/in-game stilus)
; Bemenet: A = frekvencia oszto (kisebb ertek = magasabb hang), B = hossz
; Kimenet: 85h port D7 bit (80h maszk)
; ----------------------------------------------------------------------------
PLAY_BEEP:
        LD D, A                 ; Frekvencia oszto mentese D-be
        XOR A                   ; A = 00h (hangszoro kiindulási allapot)

BEEP_OUTER:
        LD E, D                 ; Felperiodus szamlalo betoltese
        XOR 80h                 ; Hangszoro bit (D7) megforditasa
        OUT (85h), A            ; Kiiras a 85h portra

BEEP_INNER:
        DEC E                   ; Frekvencia kesleltetes
        JR NZ, BEEP_INNER

        DJNZ BEEP_OUTER         ; Periodusok szamlalasa (hanghossz)
        RET

; ----------------------------------------------------------------------------
; Kottaadatok: [Frekvencia oszto, Periodusok szama]
; Edvard Grieg: "A hegyi kiraly csarnokaban" (Manic Miner demo tema)
; ----------------------------------------------------------------------------
MOUNTAIN_KING:
        ; 1. utem: C - D - Eb - F - G - Eb - G
        DB 7Ah, 28h             ; C4
        DB 6Dh, 2Ch             ; D4
        DB 67h, 30h             ; Eb4
        DB 5Ch, 34h             ; F4
        DB 52h, 3Ah             ; G4
        DB 67h, 30h             ; Eb4
        DB 52h, 68h             ; G4 (hosszu)

        ; 2. utem: F# - D - F# - F - Db - F
        DB 57h, 38h             ; F#4
        DB 6Dh, 2Ch             ; D4
        DB 57h, 64h             ; F#4 (hosszu)
        DB 5Ch, 34h             ; F4
        DB 73h, 2Ah             ; Db4
        DB 5Ch, 60h             ; F4 (hosszu)

        ; 3. utem: C - D - Eb - F - G - Eb - G
        DB 7Ah, 28h             ; C4
        DB 6Dh, 2Ch             ; D4
        DB 67h, 30h             ; Eb4
        DB 5Ch, 34h             ; F4
        DB 52h, 3Ah             ; G4
        DB 67h, 30h             ; Eb4
        DB 52h, 3Ah             ; G4

        ; 4. utem: C5 - A - G - Eb - G - C5
        DB 3Dh, 4Eh             ; C5
        DB 49h, 42h             ; A4
        DB 52h, 3Ah             ; G4
        DB 67h, 30h             ; Eb4
        DB 52h, 3Ah             ; G4
        DB 3Dh, 8Ch             ; C5 (zaro hosszu hang)

        DB 0FFh                 ; Vege marker
