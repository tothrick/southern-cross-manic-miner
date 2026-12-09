; ============================================================================
; Manic Miner (1983) - In-Game Music ("In the Hall of the Mountain King")
; Clean, constant-time, interrupt-free (DI/EI) Z80 1-bit beeper player
; Target: Southern Cross Z80 @ 4.00 MHz | Speaker: Port 85h, D7 (80h) | ORG 2000h
; ============================================================================

        ORG 2000h

; --- Hangmagassag konstansok (4.00 MHz / 44 T-state ciklusra kalibralva) ---
; Keplet: oszto = 4000000 / (2 * freq_Hz * 44)
NOTE_REST   EQU 0
NOTE_C4     EQU 174     ; 261.63 Hz
NOTE_CS4    EQU 164     ; 277.18 Hz (Db4)
NOTE_D4     EQU 155     ; 293.66 Hz
NOTE_DS4    EQU 146     ; 311.13 Hz (Eb4)
NOTE_E4     EQU 138     ; 329.63 Hz
NOTE_F4     EQU 130     ; 349.23 Hz
NOTE_FS4    EQU 123     ; 369.99 Hz
NOTE_G4     EQU 116     ; 392.00 Hz
NOTE_GS4    EQU 109     ; 415.30 Hz (Ab4)
NOTE_A4     EQU 103     ; 440.00 Hz
NOTE_AS4    EQU 98      ; 466.16 Hz (Bb4)
NOTE_B4     EQU 92      ; 493.88 Hz
NOTE_C5     EQU 87      ; 523.25 Hz
NOTE_CS5    EQU 82      ; 554.37 Hz
NOTE_D5     EQU 77      ; 587.33 Hz
NOTE_DS5    EQU 73      ; 622.25 Hz (Eb5)
NOTE_E5     EQU 69      ; 659.26 Hz
NOTE_F5     EQU 65      ; 698.46 Hz
NOTE_FS5    EQU 61      ; 739.99 Hz
NOTE_G5     EQU 58      ; 783.99 Hz

; --- Valodi idotartam egysegek (1 egyseg = 256 ciklus ~ 11.2 ms) ---
LEN_8       EQU 18      ; Nyolcad hang (~200 ms)
LEN_4       EQU 38      ; Negyed hang (~425 ms)
LEN_4D      EQU 58      ; Pontozott negyed (~650 ms)
LEN_2       EQU 78      ; Fel hang (~875 ms)

; ============================================================================
; Foprogram
; ============================================================================
START:
        DI                      ; Megszakitasok tiltasa
        LD HL, SCORE_DATA       ; Kotta kezdocime

PLAY_NEXT:
        LD A, (HL)              ; Hangjegy frekvencia oszto
        CP 0FFh                 ; Vege marker (FFh)?
        JR Z, EXIT_PLAYER

        LD D, A                 ; D = frekvencia oszto (0 = szunet)
        INC HL
        LD E, (HL)              ; E = idotartam (felso bajt HL-hez)
        INC HL

        PUSH HL                 ; Kottamutato mentese
        CALL PLAY_NOTE          ; Hang vagy szunet lejatszasa
        POP HL                  ; Kottamutato visszaallitasa

        ; Egyseges, rovid staccato szunet a hangok kozott (~40 ms)
        LD BC, 1800h
GAP_WAIT:
        DEC BC
        LD A, B
        OR C
        JR NZ, GAP_WAIT

        JR PLAY_NEXT

EXIT_PLAYER:
        XOR A                   ; Hangszoro kikapcsolasa
        OUT (85h), A
        EI                      ; Megszakitasok engedelyezese
        RET                     ; Visszateres a monitorba

; ============================================================================
; Egyszeru, megbizhato, allando ideju hangkelto rutin
; Bemenet: D = felperiodus oszto (0 = szunet), E = idotartam
; ============================================================================
PLAY_NOTE:
        LD H, E                 ; 16-bites idoszamlalo: HL = E * 256
        LD L, 0
        LD B, 0                 ; B = hangszoro aktualis allapota (00h / 80h)
        LD A, D
        OR A
        JR Z, SILENCE_LOOP      ; Ha D = 0, nema varakozas

        LD C, D                 ; C = felperiodus visszaszamlalo

SOUND_TICK:
        DEC C                   ; Felperiodus lepes
        JR NZ, NO_TOGGLE        ; Ha meg nem telt le, nincs bitvaltas

        LD C, D                 ; Felperiodus ujratoltese
        LD A, B
        XOR 80h                 ; Hangszoro bit (D7) megforditasa
        LD B, A
        OUT (85h), A            ; Kiiras a 85h portra
        JR CHECK_TIME

NO_TOGGLE:
        NOP                     ; Idozites kiegyenlitese, hogy minden
        NOP                     ; iteracio pontosan ugyanannyi ideig tartson
        NOP
        NOP

CHECK_TIME:
        DEC HL                  ; Valodi 16-bites idomero csokkentese
        LD A, H
        OR L
        JR NZ, SOUND_TICK       ; Amig HL > 0, folytatjuk
        RET

SILENCE_LOOP:
        NOP
        NOP
        NOP
        NOP
        DEC HL
        LD A, H
        OR L
        JR NZ, SILENCE_LOOP
        RET

; ============================================================================
; Kotta: Edvard Grieg - "In the Hall of the Mountain King" (Manic Miner)
; ============================================================================
SCORE_DATA:
        ; --- 1. resz (C-moll, pontos G4 zarassal a 26. hangon) ---
        DB NOTE_C4,  LEN_8      ; 1
        DB NOTE_D4,  LEN_8      ; 2
        DB NOTE_DS4, LEN_8      ; 3
        DB NOTE_F4,  LEN_8      ; 4
        DB NOTE_G4,  LEN_8      ; 5
        DB NOTE_DS4, LEN_8      ; 6
        DB NOTE_G4,  LEN_4      ; 7

        DB NOTE_FS4, LEN_8      ; 8
        DB NOTE_D4,  LEN_8      ; 9
        DB NOTE_FS4, LEN_4      ; 10

        DB NOTE_F4,  LEN_8      ; 11
        DB NOTE_CS4, LEN_8      ; 12
        DB NOTE_F4,  LEN_4      ; 13

        DB NOTE_C4,  LEN_8      ; 14
        DB NOTE_D4,  LEN_8      ; 15
        DB NOTE_DS4, LEN_8      ; 16
        DB NOTE_F4,  LEN_8      ; 17
        DB NOTE_G4,  LEN_8      ; 18
        DB NOTE_DS4, LEN_8      ; 19
        DB NOTE_G4,  LEN_8      ; 20
        DB NOTE_C5,  LEN_8      ; 21
        DB NOTE_A4,  LEN_8      ; 22
        DB NOTE_F4,  LEN_8      ; 23
        DB NOTE_D4,  LEN_8      ; 24
        DB NOTE_F4,  LEN_8      ; 25
        DB NOTE_G4,  LEN_4D     ; 26
        DB NOTE_REST, LEN_8

        ; --- 2. resz (G-moll, pontos D5 zarassal) ---
        DB NOTE_G4,  LEN_8
        DB NOTE_A4,  LEN_8
        DB NOTE_AS4, LEN_8
        DB NOTE_C5,  LEN_8
        DB NOTE_D5,  LEN_8
        DB NOTE_AS4, LEN_8
        DB NOTE_D5,  LEN_4

        DB NOTE_DS5, LEN_8
        DB NOTE_C5,  LEN_8
        DB NOTE_DS5, LEN_4

        DB NOTE_D5,  LEN_8
        DB NOTE_AS4, LEN_8
        DB NOTE_D5,  LEN_4

        DB NOTE_G4,  LEN_8
        DB NOTE_A4,  LEN_8
        DB NOTE_AS4, LEN_8
        DB NOTE_C5,  LEN_8
        DB NOTE_D5,  LEN_8
        DB NOTE_AS4, LEN_8
        DB NOTE_D5,  LEN_8
        DB NOTE_G5,  LEN_8
        DB NOTE_E5,  LEN_8
        DB NOTE_C5,  LEN_8
        DB NOTE_A4,  LEN_8
        DB NOTE_C5,  LEN_8
        DB NOTE_D5,  LEN_4D
        DB NOTE_REST, LEN_8

        ; --- 3. resz (Gyorsulo vegjatek) ---
        DB NOTE_C4,  12
        DB NOTE_D4,  12
        DB NOTE_DS4, 12
        DB NOTE_F4,  12
        DB NOTE_G4,  12
        DB NOTE_DS4, 12
        DB NOTE_G4,  25

        DB NOTE_FS4, 12
        DB NOTE_D4,  12
        DB NOTE_FS4, 25

        DB NOTE_F4,  12
        DB NOTE_CS4, 12
        DB NOTE_F4,  25

        DB NOTE_C4,  12
        DB NOTE_D4,  12
        DB NOTE_DS4, 12
        DB NOTE_F4,  12
        DB NOTE_G4,  12
        DB NOTE_DS4, 12
        DB NOTE_G4,  12
        DB NOTE_C5,  12
        DB NOTE_A4,  12
        DB NOTE_F4,  12
        DB NOTE_D4,  12
        DB NOTE_F4,  12
        DB NOTE_G4,  26
        DB NOTE_DS4, 13
        DB NOTE_C4,  52

        DB 0FFh                 ; Zene vege
