; The AY compiler uses the same tone command shape as GMC, with a period
; scaled to the selected chip clock. The SSC exposes the AY through its
; cartridge firmware's $AF direct-register command rather than a raw bus.
AUDIO_AY_ADDRESS equ $FF5C
AUDIO_AY_DATA    equ $FF5D
SSC_RESET        equ $FF7D
SSC_COMMAND      equ $FF7E

audio_driver_init
        ifeq AUDIO_DRIVER-6
        jsr     audio_ssc_reset
        endc
audio_driver_mute
        jsr     audio_mix_clear
audio_hw_publish
        lda     #$6C
        sta     GIME_INIT0
        jsr     audio_select_analog_cart
        ifeq AUDIO_DRIVER-6
        tst     audio_ssc_mode
        bne     audio_ay_ready
        lda     #$AF
        lbsr    audio_ssc_send
        lbcs    audio_ay_finish
        inc     audio_ssc_mode
audio_ay_ready
        endc
        ldx     #audio_mix_periods
        ldy     #audio_mix_shadow
        clrb
audio_ay_tones
        lda     ,x+
        bsr     audio_ay_register
        bcs     audio_ay_finish
        incb
        cmpb    #6
        blo     audio_ay_tones
        ldx     #audio_mix_atten
        lda     audio_mix_noise+1
        cmpa    #15
        bhs     audio_ay_mix_tones
        lda     2,x
        cmpa    #15
        blo     audio_ay_mix_tones
        lda     audio_mix_noise
        bsr     audio_ay_register
        bcs     audio_ay_finish
        lda     audio_mix_noise+1
        bra     audio_ay_mix_noise
audio_ay_mix_tones
        lda     #$38
        bra     audio_ay_mix_register
audio_ay_mix_noise
        ; AY has three amplitude registers. Noise uses C when that tone
        ; channel is available.
        lda     #$1C
audio_ay_mix_register
        ldb     #7
        bsr     audio_ay_register
        bcs     audio_ay_finish
        ldb     #8
audio_ay_volume
        lda     #15
        suba    ,x+
        cmpb    #10
        bne     audio_ay_volume_write
        pshs    a
        lda     7,y
        cmpa    #$1C
        puls    a
        bne     audio_ay_volume_write
        lda     #15
        suba    audio_mix_noise+1
audio_ay_volume_write
        bsr     audio_ay_register
        bcs     audio_ay_finish
        incb
        cmpb    #11
        blo     audio_ay_volume
audio_ay_finish
        ifeq AUDIO_DRIVER-6
        bcs     audio_ay_leave
        lda     #2
        sta     audio_ssc_mode
audio_ay_leave
        endc
        lda     #$68
        sta     GIME_INIT0
        rts

; A = value, B = register, Y = shadow. Preserve A/B/X/Y and return carry
; on transport failure so a partially sent SSC pair cannot advance the loop.
audio_ay_register
        ifeq AUDIO_DRIVER-6
        pshs    a
        lda     audio_ssc_mode
        cmpa    #2
        puls    a
        bne     audio_ay_register_write
        endc
        cmpa    b,y
        beq     audio_ay_register_done
audio_ay_register_write
        ifeq AUDIO_DRIVER-6
        pshs    d
        tfr     b,a
        bsr     audio_ssc_send
        bcs     audio_ssc_failed
        lda     ,s
        bsr     audio_ssc_send
        bcs     audio_ssc_failed
        puls    d
        else
        stb     AUDIO_AY_ADDRESS
        sta     AUDIO_AY_DATA
        endc
        sta     b,y
audio_ay_register_done
        andcc   #$FE
        rts

        ifeq AUDIO_DRIVER-6
audio_ssc_failed
        puls    d
        bsr     audio_ssc_reset
        ; Re-send all PSG values on the next complete publication.
        orcc    #1
        rts
audio_ssc_reset
        lda     #1
        sta     SSC_RESET
        clr     SSC_RESET
        clr     audio_ssc_mode
        rts
audio_ssc_send
        ldb     #0
audio_ssc_wait
        tst     SSC_COMMAND
        bmi     audio_ssc_write
        decb
        bne     audio_ssc_wait
        orcc    #1
        rts
audio_ssc_write
        sta     SSC_COMMAND
        andcc   #$FE
        rts
audio_ssc_mode fcb 0
        endc

audio_select_analog_cart
        lda     #$34
        sta     PIA1_CRA
        lda     #$3C
        sta     PIA1_CRB
        sta     PIA2_CRB
        rts
