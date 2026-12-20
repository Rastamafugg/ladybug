; Fixed RAM independent of PAR5. The boot loading IRQ retires before this
; owner starts. The template is position independent and cannot call game code.
AUDIO_FIRQ_RAM   equ $FE90
AUDIO_FIRQ_PHASE equ $FEC0
AUDIO_FIRQ_STEP  equ $FEC2
AUDIO_FIRQ_LEVEL equ $FEC4
AUDIO_FIRQ_BIAS  equ $FEC5
AUDIO_FIRQ_JUMP  equ $FEF4
GIME_FIRQEN      equ $FF93
GIME_INIT1       equ $FF91
GIME_TIMER       equ $FF94
AUDIO_TIMER_RELOAD equ 893
AUDIO_PIA_B      equ $FF22

audio_driver_init
        jsr     audio_hw_mute
        ifeq AUDIO_DRIVER-1
        lda     PIA2_CRB
        anda    #$FB
        sta     PIA2_CRB
        lda     AUDIO_PIA_B
        ora     #2
        sta     AUDIO_PIA_B
        lda     #$34
        sta     PIA2_CRB
        endc
        clr     AUDIO_FIRQ_PHASE
        clr     AUDIO_FIRQ_PHASE+1
        ldx     #audio_firq_bytes
        ldb     #audio_firq_end-audio_firq_bytes
        ifne AUDIO_DRIVER-1
        tst     MENU_SOUND_WAVE
        beq     audio_firq_selected
        ldx     #audio_firq_square
        ldb     #audio_firq_square_end-audio_firq_square
audio_firq_selected
        endc
        ldy     #AUDIO_FIRQ_RAM
audio_firq_copy
        lda     ,x+
        sta     ,y+
        decb
        bne     audio_firq_copy
        ldd     #$7EFE
        std     AUDIO_FIRQ_JUMP
        lda     #AUDIO_FIRQ_RAM&$FF
        sta     AUDIO_FIRQ_JUMP+2
        ; Select the 3.579545 MHz fast timer clock (TINS=1, 279.365 ns) without
        ; changing the executive PAR set. Reload takes effect on the high-byte write.
        lda     #$20
        sta     GIME_INIT1
        ldd     #AUDIO_TIMER_RELOAD
        stb     GIME_TIMER+1
        sta     GIME_TIMER
        lda     GIME_FIRQEN
        lda     #$20
        sta     GIME_FIRQEN
        ifeq AUDIO_DRIVER-3
        lda     #$7C            ; GIME FIRQ and cartridge SCS
        else
        lda     #$78
        endc
        sta     GIME_INIT0
        andcc   #$BF
        rts

audio_driver_mute
        orcc    #$40
        clr     GIME_FIRQEN
        lda     GIME_FIRQEN
        clr     GIME_INIT1
        lda     #$68
        sta     GIME_INIT0
        clr     AUDIO_FIRQ_LEVEL
        lda     #$80
        sta     AUDIO_FIRQ_BIAS
        clr     AUDIO_FIRQ_STEP
        clr     AUDIO_FIRQ_STEP+1
        ifeq AUDIO_DRIVER-1
        lda     AUDIO_PIA_B
        anda    #$FD
        sta     AUDIO_PIA_B
        else
        lda     #$80
        ifeq AUDIO_DRIVER-2
        sta     $FF20
        else
        sta     $FF7A
        sta     $FF7B
        endc
        endc
        rts

audio_hw_publish
        ifeq AUDIO_DRIVER-2
        ; Joystick acquisition disconnects CB2 before sweeping the DAC.
        ; Connect the sound path again only after acquisition returns.
        lda     #$34
        sta     PIA1_CRA
        sta     PIA1_CRB
        lda     #$3C
        sta     PIA2_CRB
        endc
        ; Publish the two-byte increment and the level as one snapshot.
        pshs    cc
        orcc    #$40
        ifeq AUDIO_DRIVER-1
        ldb     audio_mix_atten
        clra
        cmpb    #15
        bhs     audio_sample_level
        lda     #2
audio_sample_level
        sta     AUDIO_FIRQ_LEVEL
        else
        lda     #15
        suba    audio_mix_atten
        lsla
        lsla
        tst     MENU_SOUND_WAVE
        bne     audio_sample_square
        lsla
        sta     AUDIO_FIRQ_LEVEL
        lsra
        lsra
        nega
        adda    #$80
        sta     AUDIO_FIRQ_BIAS
        bra     audio_sample_step
audio_sample_square
        sta     AUDIO_FIRQ_LEVEL
audio_sample_step
        endc
        ; The shared stream stores phase increments little-endian.
        ldb     audio_mix_periods
        lda     audio_mix_periods+1
        tst     MENU_SOUND_OCTAVE
        beq     audio_sample_publish_step
        cmpd    #2
        blo     audio_sample_publish_step  ; preserve zero and clamp one
        lsra
        rorb
audio_sample_publish_step
        std     AUDIO_FIRQ_STEP
        puls    cc,pc

AUDIO_FIRQ_TEMPLATE macro
        pshs    d
        lda     GIME_FIRQEN
        ifeq AUDIO_DRIVER-2
        lda     PIA2_CRB
        bita    #8
        beq     @done
        endc
        ldd     AUDIO_FIRQ_PHASE
        addd    AUDIO_FIRQ_STEP
        std     AUDIO_FIRQ_PHASE
        ifeq AUDIO_DRIVER-1
        ldb     AUDIO_PIA_B
        andb    #$FD
        tsta
        bpl     @pb1_write
        orb     AUDIO_FIRQ_LEVEL
@pb1_write
        stb     AUDIO_PIA_B
        else
        ifne \1
        tsta
        bpl     @triangle
        coma
@triangle
        ldb     AUDIO_FIRQ_LEVEL
        mul
        adda    AUDIO_FIRQ_BIAS
        else
        lsla
        lda     #0
        sbca    #0
        anda    AUDIO_FIRQ_LEVEL
        adda    #$80
        endc
        ifeq AUDIO_DRIVER-2
        sta     $FF20
        else
        tfr     a,b
        std     $FF7A
        endc
        endc
@done
        puls    d
        rti
        endm

audio_firq_bytes
        AUDIO_FIRQ_TEMPLATE 1
audio_firq_end
        ifgt AUDIO_FIRQ_RAM+audio_firq_end-audio_firq_bytes-AUDIO_FIRQ_PHASE
        error "Audio FIRQ code overlaps its state"
        endc
        ifne AUDIO_DRIVER-1
audio_firq_square
        AUDIO_FIRQ_TEMPLATE 0
audio_firq_square_end
        ifgt AUDIO_FIRQ_RAM+audio_firq_square_end-audio_firq_square-AUDIO_FIRQ_PHASE
        error "Square audio FIRQ code overlaps its state"
        endc
        endc
