; The AY compiler uses the same tone command shape as GMC, with a period
; scaled to the selected chip clock. The SSC exposes the AY through its
; cartridge firmware's $AF direct-register command rather than a raw bus.
; === Variable ===
; Name: AUDIO_AY_ADDRESS
; Type: Variable
; Category: ay-and-ssc-output
; Summary: Direct AY register-number port.
; Deep dive: audio-events-and-backends
; Reads: None
; Writes: audio_ay_register for driver 5
; Side effects: None
; Invariants: Register address must precede the data byte.
; === End ===
AUDIO_AY_ADDRESS equ $FF5C
; === Variable ===
; Name: AUDIO_AY_DATA
; Type: Variable
; Category: ay-and-ssc-output
; Summary: Direct AY register-value port.
; Deep dive: audio-events-and-backends
; Reads: None
; Writes: audio_ay_register for driver 5
; Side effects: None
; Invariants: Applies to the last selected register.
; === End ===
AUDIO_AY_DATA    equ $FF5D
; === Variable ===
; Name: SSC_RESET
; Type: Variable
; Category: ay-and-ssc-output
; Summary: Speech/Sound Cartridge reset port.
; Deep dive: audio-events-and-backends
; Reads: None
; Writes: audio_ssc_reset
; Side effects: None
; Invariants: Pulsed high then low.
; === End ===
SSC_RESET        equ $FF7D
; === Variable ===
; Name: SSC_COMMAND
; Type: Variable
; Category: ay-and-ssc-output
; Summary: Speech/Sound Cartridge ready and command port.
; Deep dive: audio-events-and-backends
; Reads: SSC ready polling
; Writes: audio_ssc_send
; Side effects: None
; Invariants: Bit 7 is polled before transmitting each byte.
; === End ===
SSC_COMMAND      equ $FF7E

; === Subroutine ===
; Name: audio_driver_init
; Type: Subroutine
; Category: ay-and-ssc-output
; Summary: Initialize AY output and reset the SSC transport if selected.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Install flag, output mix and optional SSC readiness
; Writes: Mix, AY shadow and hardware; SSC mode on driver 6
; Side effects: Driver 6 enables cartridge select around reset, then falls through to mute.
; Invariants: Driver 5 addresses AY directly; driver 6 uses SSC commands.
; Other entry points: None
; === End ===
audio_driver_init
        ifeq AUDIO_DRIVER-6
        lda     #$6C                 ; Open the cartridge I/O window before reset
        sta     GIME_INIT0           ; Enable SCS for the reset pulse
        jsr     audio_ssc_reset      ; Start the reset-to-command countdown
        lda     #$68                 ; Restore normal mapping before entering mute
        sta     GIME_INIT0           ; Close the reset transaction
        endc
; === Subroutine ===
; Name: audio_driver_mute
; Type: Subroutine
; Category: ay-and-ssc-output
; Summary: Clear the mix and send the resulting silence to AY.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Install flag and AY shadow
; Writes: Mix, AY or SSC ports and register shadow
; Side effects: Uses the ordinary AY publication path.
; Invariants: Cue queues and voice records survive.
; Other entry points: None
; === End ===
audio_driver_mute
        jsr     audio_mix_clear      ; Start with a silent output snapshot
; === Subroutine ===
; Name: audio_hw_publish
; Type: Subroutine
; Category: ay-and-ssc-output
; Summary: Map three tones and optional noise onto AY registers and amplitudes.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: Carry set on SSC failure; clear on successful or deferred publication
; Clobbers: A, B, X, Y, CC
; Reads: Mix periods, attenuation, noise, shadow and optional SSC mode
; Writes: AY or SSC hardware, shadow and SSC mode
; Side effects: Skips SSC I/O while settling. Restores normal INIT0 after a transaction.
; Invariants: Noise borrows channel C only when its tone amplitude is silent.
; Other entry points: None
; === End ===
audio_hw_publish
        ifeq AUDIO_DRIVER-6
        tst     audio_ssc_mode       ; Negative values count the publications still to skip
        bpl     audio_ssc_open       ; Zero is ready for mode entry, two for shadow updates
        inc     audio_ssc_mode       ; Advance toward zero without touching the cartridge
        andcc   #$FE                 ; Report a deferred publication without a transport error
        rts
; The cooldown has expired, so the cartridge I/O window can be opened.
audio_ssc_open
        endc
        lda     #$6C                 ; Select the cartridge I/O window
        sta     GIME_INIT0           ; Enable cartridge select in INIT0
        jsr     audio_select_analog_cart ; Enable the analog cartridge path
        ifeq AUDIO_DRIVER-6
        tst     audio_ssc_mode       ; Check whether SSC is already in raw register mode
        bne     audio_ay_ready       ; Skip mode entry on an already configured SSC
        lda     #$AF                 ; Load the SSC direct-register command
        lbsr    audio_ssc_send       ; Wait for readiness and send the mode command
        lbcs    audio_ay_finish      ; Reset and settle again if the mode command timed out
; Keep mode zero until all owned AY registers have been published.
audio_ay_ready
        endc
        ldx     #audio_mix_periods   ; Point X at the start of the mixed tone pairs
        ldy     #audio_mix_shadow    ; Point Y at the register shadow base
        clrb                         ; Start with AY register zero, tone A low byte
; The mix word order matches the AY register pairs, so six sequential writes cover tones A through C.
audio_ay_tones
        lda     ,x+                  ; Get the next low or high tone byte
        bsr     audio_ay_register    ; Write the tone register or reuse its shadow
        bcs     audio_ay_finish      ; Exit on a failed SSC transfer
        incb                         ; Select the next tone register
        cmpb    #6                   ; Test whether all three register pairs were sent
        blo     audio_ay_tones       ; Continue through AY register 5
        ldx     #audio_mix_atten     ; Point X at the three output attenuation bytes
        lda     audio_mix_noise+1    ; Read the requested noise attenuation
        cmpa    #15                  ; Check whether noise is muted
        bhs     audio_ay_mix_tones   ; Keep the three tone channels when noise is silent
        lda     2,x                  ; Inspect the channel C tone attenuation
        cmpa    #15                  ; Check whether channel C is available for noise
        blo     audio_ay_mix_tones   ; Keep its tone if it is already audible
        lda     audio_mix_noise      ; Fetch the noise period byte for register 6
        bsr     audio_ay_register    ; Send the noise period
        bcs     audio_ay_finish      ; Stop publication if SSC reports a failure
        lda     audio_mix_noise+1    ; Recover the requested noise attenuation
        bra     audio_ay_mix_noise   ; Select the channel C noise path
audio_ay_mix_tones
        ifeq AUDIO_DRIVER-6
        tst     audio_ssc_mode       ; Include register 6 in the full SSC replay with noise disabled
        bne     audio_ay_mix_tones_mask ; The steady-state tone path does not use the noise period
        lda     audio_mix_noise      ; Read the current noise period
        bsr     audio_ay_register    ; Publish the final period register
        bcs     audio_ay_finish      ; Abort the replay if its noise period write timed out
; Select the tone-only routing mask for both steady-state updates and full replay.
audio_ay_mix_tones_mask
        endc
        lda     #$38                 ; Enable all three tones and disable all noise inputs
        bra     audio_ay_mix_register ; Use the common mixer-register writer
audio_ay_mix_noise
        ; AY has three amplitude registers. Noise uses C when that tone
        ; channel is available.
        lda     #$1C                 ; Disable tone C and enable noise on C; retain tones A and B
; Program the channel-enable mask before converting attenuation to amplitude.
audio_ay_mix_register
        ldb     #7                   ; Select AY register 7, the tone/noise enable mask
        bsr     audio_ay_register    ; Apply the selected routing mask
        bcs     audio_ay_finish      ; Stop on transport failure
        ldb     #8                   ; Start amplitudes at AY register 8
; AY uses larger values for louder sound. Invert the common attenuation scale.
audio_ay_volume
        lda     #15                  ; Start at maximum AY amplitude
        suba    ,x+                  ; Convert the next tone attenuation and advance X
        cmpb    #10                  ; Check for the channel C register
        bne     audio_ay_volume_write ; Only channel C can be repurposed for noise
        pshs    a                    ; Save the candidate tone amplitude
        lda     7,y                  ; Read the mixer routing mask from the shadow
        cmpa    #$1C                 ; Check for noise routed on C
        puls    a                    ; Restore the amplitude without changing the routing comparison
        bne     audio_ay_volume_write ; Keep the tone amplitude unless noise owns C
        lda     #15                  ; Start the channel C amplitude conversion
        suba    audio_mix_noise+1    ; Use noise attenuation to set amplitude when noise owns C
audio_ay_volume_write
        bsr     audio_ay_register    ; Send the selected channel amplitude
        bcs     audio_ay_finish      ; Exit on a failed transport
        incb                         ; Increment the AY amplitude register index
        cmpb    #11                  ; Test against the first register after the three amplitudes
        blo     audio_ay_volume      ; Write channels through register 10
audio_ay_finish
        ifeq AUDIO_DRIVER-6
        bcs     audio_ay_recover     ; Reset after a failed command, address, or data byte
        lda     #2                   ; Mark the SSC shadow complete after a successful pass
        sta     audio_ssc_mode       ; Allow subsequent equal-value writes to be skipped
        bra     audio_ay_leave       ; Restore normal INIT0 with carry clear
; Reset within the open cartridge I/O window and return with carry set.
audio_ay_recover
        bsr     audio_ssc_reset      ; Restart the countdown and invalidate the shadow
audio_ay_leave
        endc
        lda     #$68                 ; Restore the base GIME mapping controls
        sta     GIME_INIT0           ; Disable the cartridge-select window
        rts                          ; Return with the publication carry result

; A = value, B = register, Y = shadow. Preserve A/B/X/Y and return carry
; on transport failure so a partially sent SSC pair cannot advance the loop.
; === Subroutine ===
; Name: audio_ay_register
; Type: Subroutine
; Category: ay-and-ssc-output
; Summary: Publish one AY register by raw bus or SSC command pair.
; Deep dive: audio-events-and-backends
; Arguments: A = register value, B = register index, Y = shadow base
; Returns: Carry set on SSC failure, clear on success or shadow hit
; Clobbers: CC and A on SSC failure
; Reads: Register shadow and, for SSC, transport status
; Writes: AY register and shadow
; Side effects: Reports transport failure to the publisher for reset and delayed replay.
; Invariants: Shadow updates only after successful writes.
; Other entry points: None
; === End ===
audio_ay_register
        ifeq AUDIO_DRIVER-6
        pshs    a                    ; Save the intended AY value
        lda     audio_ssc_mode       ; Read the SSC shadow validity state
        cmpa    #2                   ; Only state two permits skipping an unchanged value
        puls    a                    ; Restore the value without changing the comparison result
        bne     audio_ay_register_write ; Force a physical register write during initial replay
        endc
        cmpa    b,y                  ; Compare against the last published value for register B
        beq     audio_ay_register_done ; Skip an identical value when the shadow is valid
; Commit the register shadow only after both bytes of an SSC pair have been accepted.
audio_ay_register_write
        ifeq AUDIO_DRIVER-6
        pshs    d                    ; Save the original value and register index before sending
        tfr     b,a                  ; Put the register index in A for SSC
        bsr     audio_ssc_send       ; Send the register index first
        bcs     audio_ssc_failed     ; Unwind and reset if the address byte failed
        lda     ,s                   ; Reload the saved register value from the stack
        bsr     audio_ssc_send       ; Send the value as the second byte of the pair
        bcs     audio_ssc_failed     ; Unwind and reset if the value byte failed
        puls    d                    ; Restore the register index and value for shadow update
        else
        stb     AUDIO_AY_ADDRESS     ; Select the register on the raw AY address port
        sta     AUDIO_AY_DATA        ; Send the value to the raw AY data port
        endc
        sta     b,y                  ; Commit the new shadow for register B
audio_ay_register_done
        andcc   #$FE                 ; Clear carry for the successful or unchanged result
        rts

        ifeq AUDIO_DRIVER-6
; === Subroutine ===
; Name: audio_ssc_failed
; Type: Subroutine
; Category: ay-and-ssc-output
; Summary: Unwind a failed register/value pair for publisher recovery.
; Deep dive: audio-events-and-backends
; Arguments: One saved D word on S from audio_ay_register
; Returns: Carry set
; Clobbers: A, B, CC
; Reads: Saved D word
; Writes: None
; Side effects: Drops the saved register pair before returning to the publisher.
; Invariants: This recovery path returns to the publisher's caller of audio_ay_register.
; Other entry points: None
; === End ===
audio_ssc_failed
        puls    d                    ; Restore the register pair without disturbing timeout carry
        rts
; === Subroutine ===
; Name: audio_ssc_reset
; Type: Subroutine
; Category: ay-and-ssc-output
; Summary: Reset the Speech/Sound Cartridge transport to its initial state.
; Deep dive: audio-events-and-backends
; Arguments: Cartridge select enabled in GIME INIT0
; Returns: Carry set for publisher recovery
; Clobbers: A, CC
; Reads: None
; Writes: SSC_RESET and audio_ssc_mode
; Side effects: Pulses reset, invalidates the shadow, and starts a five-publication countdown.
; Invariants: The init path can consume one skip immediately, leaving four deferred ticks.
; Other entry points: None
; === End ===
audio_ssc_reset
        lda     #1                   ; Prepare an asserted reset control value
        sta     SSC_RESET            ; Assert the SSC reset line
        clr     SSC_RESET            ; Release reset after the pulse
        lda     #-5                  ; Allow for init's immediate mute plus four deferred publications
        sta     audio_ssc_mode       ; Defer mode entry while the SSC firmware starts
        orcc    #1                   ; Preserve the failure result when called during recovery
        rts
; === Subroutine ===
; Name: audio_ssc_send
; Type: Subroutine
; Category: ay-and-ssc-output
; Summary: Write one command byte once the SSC goes ready.
; Deep dive: audio-events-and-backends
; Arguments: A = byte to send
; Returns: Carry clear if sent, set on timeout
; Clobbers: B, CC
; Reads: SSC_COMMAND ready bit
; Writes: SSC_COMMAND on success
; Side effects: Polls for at most 256 reads.
; Invariants: A survives the send.
; Other entry points: None
; === End ===
audio_ssc_send
        ldb     #0                   ; Read 0 into B
; B starts at zero and wraps through $FF, giving the ready bit 256 polls before timeout.
audio_ssc_wait
        tst     SSC_COMMAND          ; Sample the command port; bit 7 becomes N
        bmi     audio_ssc_write      ; Send when the ready bit is set
        decb                         ; Count down unsuccessful polls with byte wrap
        bne     audio_ssc_wait       ; Poll again while the counter is nonzero
        orcc    #1                   ; Set carry to report timeout
        rts                          ; Return without sending the byte
audio_ssc_write
        sta     SSC_COMMAND          ; Write A to the SSC ready/command port
        andcc   #$FE                 ; Clear carry for the successful or unchanged result
        rts
; === Variable ===
; Name: audio_ssc_mode
; Type: Variable
; Category: ay-and-ssc-output
; Summary: Transport mode and shadow validity for the SSC backend.
; Deep dive: audio-events-and-backends
; Reads: AY publisher and register sender
; Writes: Reset, deferred publications and successful SSC publication
; Side effects: None
; Invariants: Negative counts deferred publications, zero requires mode entry and replay, two permits shadow skips.
; === End ===
audio_ssc_mode fcb 0
        endc

; === Subroutine ===
; Name: audio_select_analog_cart
; Type: Subroutine
; Category: ay-and-ssc-output
; Summary: Route the CoCo analog selector to cartridge audio.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, CC
; Reads: None
; Writes: PIA1_CRA, PIA1_CRB and PIA2_CRB
; Side effects: Enables the shared analog path.
; Invariants: Both selector lines are configured before enabling output.
; Other entry points: None
; === End ===
audio_select_analog_cart
        lda     #$34                 ; Prepare the first control value for the cartridge analog route
        sta     PIA1_CRA             ; Write A to the first analog selector line
        lda     #$3C                 ; Prepare the second selector and analog enable value
        sta     PIA1_CRB             ; Write A to the second analog selector line
        sta     PIA2_CRB             ; Write A to the analog sound enable control
        rts
