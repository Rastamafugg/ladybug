; Integrated BUG-087 page-$34 enemy-rate helper.
; Called only while PAR5 maps physical page $34. The timer lives just after
; the resident pursuit state. Low RAM $029C-$029F holds the remaining clock.
; DOC-002 source-contract mirror profile state Inputs: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; DOC-002 source-contract mirror profile state Outputs: Updated authoritative state and condition codes used by the immediate caller
; DOC-002 source-contract mirror profile state Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile state Reads: Owned direct-page and page-$34 state needed for the operation
; DOC-002 source-contract mirror profile state Writes: Only the owned state fields and render intents required by the operation
; DOC-002 source-contract mirror profile state Side effects: May enqueue rendering work but does not publish FRONT
; DOC-002 source-contract mirror profile state Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; DOC-002 source-contract mirror contract rate_reset profile=state: Reset retired bootstrap rate state for the current part.
; DOC-002 source-contract mirror contract rate_tick profile=state: Advance elapsed time before the preserved freeze and shared movement admission gate.
; DOC-002 source-contract mirror contract rate_select profile=state: Select the approved arcade default part and saturated elapsed fractional addend.
; DOC-002 source-contract mirror contract rate_enemy_init_shim profile=state: Reset rate state then tail-call the true enemy initializer without resident growth.
        setdp   $00
; === Variable ===
; Name: STAGE
; Type: Variable
; Category: runtime-state
; Summary: One-based current part number, with zero possible after counter wrap.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_select
; Writes: Resident game and stage lifecycle
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
STAGE           equ     $0024
; === Variable ===
; Name: FREEZE_TIMER
; Type: Variable
; Category: runtime-state
; Summary: 16-bit freeze countdown; rate_tick consumes one tick while movement is held.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_tick
; Writes: Resident reset, enemy_collect_impl and rate_tick
; Side effects: None
; Invariants: Two-byte big-endian countdown in the direct page.
; === End ===
FREEZE_TIMER    equ     $005B
; === Variable ===
; Name: PICKUP_TIMER
; Type: Variable
; Category: runtime-state
; Summary: Score popup timing byte; nonzero pauses enemy movement.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_tick
; Writes: Resident pickup and score-popup lifecycle
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PICKUP_TIMER    equ     $0051
; @audit {"id":"enemy-rate-timer","kind":"scratch","symbol":"RATE_TIMER","width":1,"mapping":"physical-page-34","phases":["foreground"],"owner":"BUG-087 enemy rate clock","initialization":"rate_reset loads 96 through the game and stage init shim","lifetime":"One part, including player death and pickup holds","clobbers":"rate_tick counts down or reloads to 60."}
; === Variable ===
; Name: RATE_TIMER
; Type: Variable
; Category: runtime-state
; Summary: Page-$34 countdown to the next elapsed bucket increment.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_tick
; Writes: rate_reset, rate_tick
; Side effects: None
; Invariants: PAR5 must map physical page $34. Zero on decrement reloads the 60-tick steady interval.
; === End ===
RATE_TIMER      equ     $A2FD
; === Variable ===
; Name: RATE_BUCKET
; Type: Variable
; Category: runtime-state
; Summary: Elapsed counter capped at $F0; the high nibble feeds the rate selector.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_tick, rate_select
; Writes: rate_reset, rate_tick
; Side effects: None
; Invariants: The high nibble changes only after 16 steady intervals. The count saturates at $F0.
; === End ===
RATE_BUCKET     equ     $029C
; === Variable ===
; Name: RATE_FRAC
; Type: Variable
; Category: runtime-state
; Summary: Low byte of the fractional movement accumulator; carry admits an extra move.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_tick
; Writes: rate_reset, rate_tick
; Side effects: None
; Invariants: One byte of accumulator state. The carry out of the sum is consumed before any flag-changing arithmetic.
; === End ===
RATE_FRAC       equ     $029D
; === Variable ===
; Name: RATE_ADDEND
; Type: Variable
; Category: runtime-state
; Summary: Increment used by the fractional movement accumulator.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_tick
; Writes: rate_reset, rate_select
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RATE_ADDEND     equ     $029E
; === Variable ===
; Name: RATE_PHASE
; Type: Variable
; Category: runtime-state
; Summary: Alternating base movement phase, advanced on non-carry cadence ticks.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_tick
; Writes: rate_reset, rate_tick
; Side effects: None
; Invariants: Zero and one are the two base phases. Fractional carry admits a move without changing phase.
; === End ===
RATE_PHASE      equ     $029F

        org     $A3B0

; One clock governs movement admission for all active enemies. Keeping it outside the actor records preserves phase across freezes and holds.
; === Subroutine ===
; Name: rate_reset
; Type: Subroutine
; Category: state
; Summary: Initialize the current part's elapsed-time and movement cadence.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34; STAGE is set
; Returns: Rate addend selected for the current part
; Clobbers: D, X, CC
; Reads: STAGE, rate_stage_offsets
; Writes: RATE_TIMER, RATE_BUCKET, RATE_FRAC, RATE_ADDEND, RATE_PHASE
; Side effects: None
; Invariants: Elapsed starts at zero with a 96-tick first period.
; Other entry points: None
; === End ===
rate_reset
        lda     #96             ; Start the part with a 96-tick first elapsed interval.
        sta     RATE_TIMER      ; Store A in page-$34 countdown to the next elapsed bucket increment.
        clr     RATE_BUCKET     ; Clear elapsed counter capped at $F0 and update the result flags.
        clr     RATE_FRAC       ; Clear low byte of the fractional movement accumulator and update the result flags.
        clr     RATE_ADDEND     ; Clear increment used by the fractional movement accumulator and update the result flags.
        clr     RATE_PHASE      ; Clear RATE_PHASE and update the result flags.
        lbsr    rate_select     ; Call rate_select to choose the default difficulty addend from part and elapsed bucket.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: rate_tick
; Type: Subroutine
; Category: state
; Summary: Advance elapsed time, then gate movement through freeze, pickup and cadence.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: A=1 and Z clear for admission; A=0 and Z set for a hold
; Clobbers: D, X, CC
; Reads: RATE_TIMER, RATE_BUCKET, FREEZE_TIMER, PICKUP_TIMER, RATE_FRAC, RATE_ADDEND, RATE_PHASE, STAGE as needed
; Writes: Clock state, FREEZE_TIMER, rate fraction and phase when admitted to cadence
; Side effects: Can consume a freeze tick even while movement is blocked.
; Invariants: Elapsed advances during holds; accumulator and phase advance only outside freeze and pickup.
; Other entry points: None
; === End ===
rate_tick
        dec     RATE_TIMER      ; Decrement page-$34 countdown to the next elapsed bucket increment and update the result flags.
        bne     rt_freeze_gate  ; Repeat at rt_freeze_gate while the decremented count is nonzero.
        lda     #60             ; Reload the elapsed clock for subsequent 60-tick intervals.
        sta     RATE_TIMER      ; Store A in page-$34 countdown to the next elapsed bucket increment.
        lda     RATE_BUCKET     ; Read elapsed counter capped at $F0 into A.
        cmpa    #$F0            ; Compare A with high-nibble mask or limit; keep A intact.
        bhs     rt_freeze_gate  ; Take rt_freeze_gate if the unsigned value is at least high-nibble mask or limit.
        inc     RATE_BUCKET     ; Increment elapsed counter capped at $F0 and update the result flags.
        lda     RATE_BUCKET     ; Read elapsed counter capped at $F0 into A.
        anda    #$0F            ; Keep the bits of A selected by low-nibble mask.
        bne     rt_freeze_gate  ; Take rt_freeze_gate when the preceding result was nonzero.
        lbsr    rate_select     ; Call rate_select to choose the default difficulty addend from part and elapsed bucket.
; Elapsed accounting above is independent of the hold conditions below. Held ticks skip fractional accumulation.
rt_freeze_gate
        ldd     FREEZE_TIMER    ; Load and test both bytes of the freeze count.
        beq     rt_pickup_gate  ; Branch if the 16-bit freeze count was zero (Z set).
        subd    #1              ; Subtract 1 from D.
        std     FREEZE_TIMER    ; Store D in 16-bit freeze countdown.
        clra                    ; frozen calls advance elapsed time only, not frac/phase
        rts                     ; Return with Z indicating whether movement is held.
rt_pickup_gate
        tst     PICKUP_TIMER    ; Test score popup timing byte without modifying it.
        beq     rt_accumulate   ; Branch if no score pickup hold is active (Z set).
        clra                    ; score popup pauses movement, not sprite animation
        rts                     ; Return with Z indicating whether movement is held.
; A fractional carry admits an extra move without consuming the alternating base phase.
rt_accumulate
        lda     RATE_FRAC       ; Read low byte of the fractional movement accumulator into A.
        adda    RATE_ADDEND     ; Add the rate increment; carry records accumulator wrap.
        sta     RATE_FRAC       ; Store the low fractional byte without disturbing the carry result.
        bcs     rt_fraction_extra  ; Branch if the fractional byte increment carried out (C set).
        tst     RATE_PHASE      ; Select the next alternating base-motion result when the fraction did not carry.
        beq     rt_base_pixel   ; Branch if the alternating phase is zero (Z set).
        clr     RATE_PHASE      ; Clear RATE_PHASE and update the result flags.
        lda     #1              ; Load 1 into A.
        rts                     ; Return with Z indicating whether movement is held.
rt_base_pixel
        inc     RATE_PHASE      ; Increment RATE_PHASE and update the result flags.
        clra                    ; Clear A and update the result flags.
        rts                     ; Return with Z indicating whether movement is held.
rt_fraction_extra
        lda     #1              ; Load 1 into A.
        rts                     ; Return with Z indicating whether movement is held.

; Source-policy selector for default Easy/Medium. STAGE is CoCo's one-based
; stage number; source-to-CoCo elapsed and dispatcher conversion is not set.
; === Subroutine ===
; Name: rate_select
; Type: Subroutine
; Category: state
; Summary: Choose the default difficulty addend from part and elapsed bucket.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: A is the selected addend and RATE_ADDEND is updated
; Clobbers: D, X, CC
; Reads: STAGE, RATE_BUCKET, rate_stage_offsets
; Writes: RATE_ADDEND
; Side effects: None
; Invariants: The combined index saturates at 15. Part zero uses base zero.
; Other entry points: None
; === End ===
rate_select
        lda     STAGE           ; Read STAGE into A.
        beq     rs_counter_wrap  ; Take rs_counter_wrap when the preceding result was zero.
        cmpa    #18             ; Compare A with 18; keep A intact.
        bhs     rs_late_parts   ; Take rs_late_parts if the unsigned value is at least 18.
        deca                    ; Decrement A and update the result flags.
        leax    rate_stage_offsets,pcr  ; Set X to PCR plus rate_stage_offsets for the next address.
        lda     a,x             ; Read X+A into A.
        tfr     a,b             ; Copy A into B for the next calculation.
        bra     rs_offset_ready  ; Continue at rs_offset_ready with the current register state.
rs_counter_wrap
        clrb                    ; Clear B and update the result flags.
        bra     rs_offset_ready  ; Continue at rs_offset_ready with the current register state.
rs_late_parts
        ldb     #15             ; Load 15 into B.
; Add the high elapsed nibble to the part baseline, then saturate before selecting the increment.
rs_offset_ready
        lda     RATE_BUCKET     ; Read elapsed counter capped at $F0 into A.
        lsra                    ; Shift the packed value toward its low bits.
        lsra                    ; Shift the packed value toward its low bits.
        lsra                    ; Shift the packed value toward its low bits.
        lsra                    ; Shift the packed value toward its low bits.
        pshs    b               ; Save B on the system stack across the next operation.
        adda    ,s+             ; Add the saved part baseline and release its stack byte.
        cmpa    #15             ; Compare A with 15; keep A intact.
        bls     rs_rate_ready   ; Take rs_rate_ready if the unsigned value is at most 15.
        lda     #15             ; Load 15 into A.
rs_rate_ready
        cmpa    #6              ; Indices 0 through 5 run at the base rate.
        blo     rs_rate_100     ; Take rs_rate_100 if the unsigned value is below 6.
        cmpa    #12             ; Indices 6 through 11 use the $33 fractional increment.
        blo     rs_rate_120     ; Take rs_rate_120 if the unsigned value is below 12.
        cmpa    #15             ; Indices 12 through 14 use the $80 increment; 15 uses $CC.
        blo     rs_rate_150     ; Take rs_rate_150 if the unsigned value is below 15.
        lda     #$CC            ; Load $CC into A.
        bra     rs_store_addend  ; Continue at rs_store_addend with the current register state.
rs_rate_150
        lda     #$80            ; Load $80 into A.
        bra     rs_store_addend  ; Continue at rs_store_addend with the current register state.
rs_rate_120
        lda     #$33            ; Load $33 into A.
        bra     rs_store_addend  ; Continue at rs_store_addend with the current register state.
rs_rate_100
        clra                    ; Clear A and update the result flags.
rs_store_addend
        sta     RATE_ADDEND     ; Store A in increment used by the fractional movement accumulator.
        rts                     ; Return A with the same addend just stored.

; === Table ===
; Name: rate_stage_offsets
; Type: Table
; Category: lookup
; Summary: Base difficulty index for parts 1 through 17, in part order.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rate_select
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
rate_stage_offsets
        fcb     0,2,4,1,3,5,6,8,5,7,9,10,11,8,12,13,14  ; Emit the next entries in index order.

; Keep the hot rate_tick entry at $A3C5; init resets then tail-calls true init.
; === Subroutine ===
; Name: rate_enemy_init_shim
; Type: Subroutine
; Category: state
; Summary: Reset the rate clock, then tail-call the enemy module's fixed initializer.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34; STAGE is set
; Returns: Enemy and rate state initialized
; Clobbers: D, X, Y, U, CC
; Reads: Rate selector and resident reset inputs
; Writes: Rate clock and enemy initialization state
; Side effects: None
; Invariants: The fixed hot tick address remains independent of the init shim.
; Other entry points: None
; === End ===
rate_enemy_init_shim
        lbsr    rate_reset      ; Call rate_reset to initialize the current part's elapsed-time and movement cadence.
        jmp     $0800           ; Tail-transfer to $0800 with the current caller return address.
; End marker allows the packer to bound the staged helper independently of the hot rate entry.
rate_module_end
