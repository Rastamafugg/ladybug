; Fixed RAM independent of PAR5. The boot loading IRQ retires before this
; owner starts. The template is position independent and cannot call game code.
; === Workspace ===
; Name: AUDIO_FIRQ_RAM
; Type: Workspace
; Category: Sampled audio output
; Summary: Fixed destination of the sampled fast interrupt routine.
; Deep dive: audio-events-and-backends
; Reads: Live timer vector
; Writes: Sampled driver initialization
; Side effects: Defines storage used to transfer control from a fixed address.
; Invariants: Independent of PAR5 and bounded below $FEC0.
; === End ===
AUDIO_FIRQ_RAM   equ $FE90
; === Variable ===
; Name: AUDIO_FIRQ_PHASE
; Type: Variable
; Category: Sampled audio output
; Summary: 16-bit phase accumulator for the sample oscillator.
; Deep dive: audio-events-and-backends
; Reads: Resident FIRQ template and pause save
; Writes: Driver init, sample interrupt and pause restore
; Side effects: None
; Invariants: Wraps naturally after adding the step.
; === End ===
AUDIO_FIRQ_PHASE equ $FEC0
; === Variable ===
; Name: AUDIO_FIRQ_STEP
; Type: Variable
; Category: Sampled audio output
; Summary: 16-bit phase increment consumed on each sample interrupt.
; Deep dive: audio-events-and-backends
; Reads: Resident FIRQ template and pause save
; Writes: Mute, publication and pause restore
; Side effects: None
; Invariants: Foreground changes occur with fast interrupts masked.
; === End ===
AUDIO_FIRQ_STEP  equ $FEC2
; === Variable ===
; Name: AUDIO_FIRQ_LEVEL
; Type: Variable
; Category: Sampled audio output
; Summary: Amplitude scale or one-bit output mask used by the current waveform.
; Deep dive: audio-events-and-backends
; Reads: Resident FIRQ template and pause save
; Writes: Mute, publication and pause restore
; Side effects: None
; Invariants: Published with the phase increment.
; === End ===
AUDIO_FIRQ_LEVEL equ $FEC4
; === Variable ===
; Name: AUDIO_FIRQ_BIAS
; Type: Variable
; Category: Sampled audio output
; Summary: Triangle output offset used to center the scaled sample.
; Deep dive: audio-events-and-backends
; Reads: Resident triangle waveform and pause save
; Writes: Mute, triangle publication and pause restore
; Side effects: None
; Invariants: Square output adds its midpoint directly.
; === End ===
AUDIO_FIRQ_BIAS  equ $FEC5
; === Workspace ===
; Name: AUDIO_FIRQ_JUMP
; Type: Workspace
; Category: Sampled audio output
; Summary: Fixed RAM vector stub populated with JMP to the copied handler.
; Deep dive: audio-events-and-backends
; Reads: Fast interrupt vector path
; Writes: Sampled driver initialization
; Side effects: Defines storage used to transfer control from a fixed address.
; Invariants: Three-byte JMP is installed before unmasking FIRQ.
; === End ===
AUDIO_FIRQ_JUMP  equ $FEF4
; === Variable ===
; Name: GIME_FIRQEN
; Type: Variable
; Category: Sampled audio output
; Summary: GIME fast interrupt source status and enable port.
; Deep dive: audio-events-and-backends
; Reads: Init, mute and sample interrupt acknowledge pending events
; Writes: Sampled driver enables or disables the timer source
; Side effects: None
; Invariants: Bit 5 is the timer source.
; === End ===
GIME_FIRQEN      equ $FF93
; === Variable ===
; Name: GIME_INIT1
; Type: Variable
; Category: Sampled audio output
; Summary: GIME timer clock select and memory task control.
; Deep dive: audio-events-and-backends
; Reads: None in audio
; Writes: Sampled init and mute
; Side effects: None
; Invariants: Sampled init selects the fast timer clock and task zero.
; === End ===
GIME_INIT1       equ $FF91
; === Variable ===
; Name: GIME_TIMER
; Type: Variable
; Category: Sampled audio output
; Summary: First byte of the two-byte GIME timer reload.
; Deep dive: audio-events-and-backends
; Reads: None in audio
; Writes: Sampled driver init
; Side effects: None
; Invariants: Write the low byte before the high byte takes effect.
; === End ===
GIME_TIMER       equ $FF94
; === Variable ===
; Name: AUDIO_TIMER_RELOAD
; Type: Variable
; Category: Sampled audio output
; Summary: Reload constant for the fast sample timer.
; Deep dive: audio-events-and-backends
; Reads: Sampled driver init
; Writes: None
; Side effects: None
; Invariants: Used with the fast GIME clock.
; === End ===
AUDIO_TIMER_RELOAD equ 893
; === Variable ===
; Name: AUDIO_PIA_B
; Type: Variable
; Category: Sampled audio output
; Summary: PIA2 port B address for sampled one-bit sound.
; Deep dive: audio-events-and-backends
; Reads: One-bit init, mute and sample routine
; Writes: One-bit init, mute and sample routine
; Side effects: None
; Invariants: PB1 forms the output; other bits are preserved by masked writes.
; === End ===
AUDIO_PIA_B      equ $FF22

; === Subroutine ===
; Name: audio_driver_init
; Type: Subroutine
; Category: Sampled audio output
; Summary: Install the selected resident sample interrupt template and start its timer.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Waveform preference and template bytes
; Writes: Fixed interrupt code, phase, vector, timer and sound controls
; Side effects: Unmasks fast interrupts after configuring the handler and reload.
; Invariants: The copied template fits before oscillator workspace at $FEC0.
; Other entry points: None
; === End ===
audio_driver_init
        jsr     audio_hw_mute        ; Quiesce the timer and silence any previous sampled output
        ifeq AUDIO_DRIVER-1
        lda     PIA2_CRB             ; Read PIA2 port B control
        anda    #$FB                 ; Select the port B direction register
        sta     PIA2_CRB             ; Apply the register selection
        lda     AUDIO_PIA_B          ; Read the current port B direction bits
        ora     #2                   ; Make PB1 an output while preserving the others
        sta     AUDIO_PIA_B          ; Commit the PB1 direction bit
        lda     #$34                 ; Select port B data and keep the analog audio path disabled
        sta     PIA2_CRB             ; Apply the port B control value
        endc
        clr     AUDIO_FIRQ_PHASE     ; Zero the high byte of the phase accumulator
        clr     AUDIO_FIRQ_PHASE+1   ; Zero the low byte of the phase accumulator
        ldx     #audio_firq_bytes    ; Select the triangle or one-bit template by default
        ldb     #audio_firq_end-audio_firq_bytes ; Load the exact template length
        ifne AUDIO_DRIVER-1
        tst     MENU_SOUND_WAVE      ; Check which waveform was selected in Options
        beq     audio_firq_selected  ; Keep the default template for triangle
        ldx     #audio_firq_square   ; Point X at the square-wave template instead
        ldb     #audio_firq_square_end-audio_firq_square ; Load the exact square-template length
audio_firq_selected
        endc
        ldy     #AUDIO_FIRQ_RAM      ; Point Y at AUDIO_FIRQ_RAM
; Copy the chosen position-independent path and then install its fixed interrupt trampoline.
audio_firq_copy
        lda     ,x+                  ; Read the next template byte and advance the source
        sta     ,y+                  ; Write that byte into fixed RAM and advance the destination
        decb                         ; Count down the remaining template bytes
        bne     audio_firq_copy      ; Continue until the selected template is installed
        ldd     #$7EFE               ; Form JMP opcode $7E and destination high byte $FE
        std     AUDIO_FIRQ_JUMP      ; Install the first two trampoline bytes
        lda     #AUDIO_FIRQ_RAM&$FF  ; Compute the low byte of the handler entry
        sta     AUDIO_FIRQ_JUMP+2    ; Complete the absolute jump operand
        ; Select the 3.579545 MHz fast timer clock (TINS=1, 279.365 ns) without
        ; changing the executive PAR set. Reload takes effect on the high-byte write.
        lda     #$20                 ; Select the fast timer clock while leaving task zero selected
        sta     GIME_INIT1           ; Write timer clock and task control
        ldd     #AUDIO_TIMER_RELOAD  ; Fetch the 16-bit sample interval reload
        stb     GIME_TIMER+1         ; Set the reload low byte first
        sta     GIME_TIMER           ; Write high byte to activate the timer reload
        lda     GIME_FIRQEN          ; Read the FIRQ status to acknowledge a stale event
        lda     #$20                 ; Select timer as the FIRQ source
        sta     GIME_FIRQEN          ; Enable only the timer FIRQ source
        ifeq AUDIO_DRIVER-3
        lda     #$7C            ; GIME FIRQ and cartridge SCS
        else
        lda     #$78                 ; Prepare INIT0 with fast interrupt enabled for internal sound
        endc
        sta     GIME_INIT0           ; Apply the selected GIME routing
        andcc   #$BF                 ; Clear the CPU fast interrupt mask bit
        rts                          ; Return with the new sample handler running

; === Subroutine ===
; Name: audio_driver_mute
; Type: Subroutine
; Category: Sampled audio output
; Summary: Stop sampled interrupts and drive the selected output to silence.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, CC
; Reads: Backend selection and PIA port for one-bit output
; Writes: Interrupt masks, oscillator step, level and bias, and sound output
; Side effects: Leaves fast interrupts masked for later initialization.
; Invariants: Preserves cue lifetime and phase accumulator.
; Other entry points: None
; === End ===
audio_driver_mute
        orcc    #$40                 ; Mask FIRQ in the CPU before changing its state
        clr     GIME_FIRQEN          ; Disable all GIME FIRQ sources
        lda     GIME_FIRQEN          ; Read the status to acknowledge any pending request
        clr     GIME_INIT1           ; Reset the timer clock and task selection control
        lda     #$68                 ; Prepare base INIT0 with GIME FIRQ disabled
        sta     GIME_INIT0           ; Apply normal GIME routing
        clr     AUDIO_FIRQ_LEVEL     ; Set amplitude or PB1 mask to zero
        lda     #$80                 ; Prepare the DAC midpoint bias
        sta     AUDIO_FIRQ_BIAS      ; Store the silent bias value
        clr     AUDIO_FIRQ_STEP      ; Stop phase motion by zeroing the high step byte
        clr     AUDIO_FIRQ_STEP+1    ; Zero the low step byte
        ifeq AUDIO_DRIVER-1
        lda     AUDIO_PIA_B          ; Read PIA port B for a masked write
        anda    #$FD                 ; Clear PB1 while preserving the other outputs
        sta     AUDIO_PIA_B          ; Drive the one-bit path low
        else
        lda     #$80                 ; Prepare unsigned DAC midpoint, the silent sample
        ifeq AUDIO_DRIVER-2
        sta     $FF20                ; Write the silent value to the internal DAC
        else
        sta     $FF7A                ; Write the silent value to the left cartridge DAC
        sta     $FF7B                ; Set the right cartridge DAC to the same midpoint
        endc
        endc
        rts                          ; Return with fast interrupts still masked

; === Subroutine ===
; Name: audio_hw_publish
; Type: Subroutine
; Category: Sampled audio output
; Summary: Hand one coherent level and phase step to the resident sample handler.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B and arithmetic flags changed by driver 2's analog routing
; Reads: Mixed tone and retained waveform and octave settings
; Writes: Resident oscillator level, bias or step; DAC analog selector on driver 2
; Side effects: Temporarily masks fast interrupts and restores the CPU flags saved before publishing the oscillator state.
; Invariants: Step is assembled high byte first in D from little-endian mix storage.
; Other entry points: None
; === End ===
audio_hw_publish
        ifeq AUDIO_DRIVER-2
        ; Joystick acquisition disconnects CB2 before sweeping the DAC.
        ; Connect the sound path again only after acquisition returns.
        lda     #$34                 ; Read $34 into A
        sta     PIA1_CRA             ; Write A to the first analog selector line
        sta     PIA1_CRB             ; Write A to the second analog selector line
        lda     #$3C                 ; Read $3C into A
        sta     PIA2_CRB             ; Write A to the analog sound enable control
        endc
        ; Publish the two-byte increment and the level as one snapshot.
        pshs    cc                   ; Save the caller condition codes and interrupt mask
        orcc    #$40                 ; Mask FIRQ during the foreground update
        ifeq AUDIO_DRIVER-1
        ldb     audio_mix_atten      ; Read the first mixed attenuation into B
        clra                         ; Default to a zero one-bit amplitude mask
        cmpb    #15                  ; Compare B with the silent attenuation threshold
        bhs     audio_sample_level   ; Keep the output mask zero if this tone is muted
        lda     #2                   ; Read 2 into A
audio_sample_level
        sta     AUDIO_FIRQ_LEVEL     ; Publish zero or the PB1 high-phase mask
        else
        lda     #15                  ; Start from the maximum common amplitude
        suba    audio_mix_atten      ; Invert attenuation so a quiet tone produces a small level
        lsla                         ; Double amplitude before waveform scaling
        lsla                         ; Scale amplitude by four for a square sample swing
        tst     MENU_SOUND_WAVE      ; Check whether Options selected square output
        bne     audio_sample_square  ; Use the square level without triangle bias calculation
        lsla                         ; Double the level again for triangle product scaling
        sta     AUDIO_FIRQ_LEVEL     ; Publish the triangle amplitude multiplier
        lsra                         ; Begin deriving the midpoint correction from the level
        lsra                         ; Divide the triangle multiplier by four
        nega                         ; Subtract the estimated half-swing from midpoint
        adda    #$80                 ; Use unsigned midpoint $80 as the bias reference
        sta     AUDIO_FIRQ_BIAS      ; Publish the triangle offset
        bra     audio_sample_step    ; Continue to the common step update
audio_sample_square
        sta     AUDIO_FIRQ_LEVEL     ; Write A to the resident sample amplitude
; A and B together form the big-endian RAM increment read by the interrupt.
audio_sample_step
        endc
        ; The shared stream stores phase increments little-endian.
        ldb     audio_mix_periods    ; Read the encoded low byte into B
        lda     audio_mix_periods+1  ; Read the encoded high byte into A
        tst     MENU_SOUND_OCTAVE    ; Check whether the octave-down option is enabled
        beq     audio_sample_publish_step ; Publish the original increment at normal octave
        cmpd    #2                   ; Leave zero stopped and preserve the minimum step of one
        blo     audio_sample_publish_step  ; preserve zero and clamp one
        lsra                         ; Shift the high byte right, moving its low bit into carry
        rorb                         ; Rotate carry into the low byte to halve the full word
audio_sample_publish_step
        std     AUDIO_FIRQ_STEP      ; Write D to the resident oscillator step
        puls    cc,pc                ; Restore caller condition codes and return

; === Subroutine ===
; Name: AUDIO_FIRQ_TEMPLATE
; Type: Subroutine
; Category: Sampled audio output
; Summary: Generate the position-independent sampled timer interrupt body.
; Deep dive: audio-events-and-backends
; Arguments: Macro argument 1 selects triangle, 0 selects square where supported
; Returns: Restores interrupted D and returns with RTI
; Clobbers: None on interrupt return
; Reads: FIRQ status, phase, step, amplitude and bias
; Writes: Phase and selected sound port
; Side effects: Acknowledges timer status and may emit one sample.
; Invariants: Copied code calls no banked game routine.
; Other entry points: None
; === End ===
AUDIO_FIRQ_TEMPLATE macro
        pshs    d                    ; Save D because hardware stacks only PC and CC for FIRQ
        lda     GIME_FIRQEN          ; Read timer status to acknowledge the interrupt
        ifeq AUDIO_DRIVER-2
        lda     PIA2_CRB             ; Read analog routing before touching the joystick-shared DAC
        bita    #8                   ; Test whether the audio enable control is active
        beq     @done                ; Skip the sample while joystick acquisition owns that path
        endc
        ldd     AUDIO_FIRQ_PHASE     ; Fetch the current 16-bit oscillator phase
        addd    AUDIO_FIRQ_STEP      ; Add the foreground-published phase increment
        std     AUDIO_FIRQ_PHASE     ; Save the wrapped result as the next phase
        ifeq AUDIO_DRIVER-1
        ldb     AUDIO_PIA_B          ; Read the shared one-bit output port
        andb    #$FD                 ; Clear PB1 while leaving the remaining outputs alone
        tsta                         ; Use the high bit of phase as the half-cycle selector
        bpl     @pb1_write           ; Keep PB1 low in the first half of the cycle
        orb     AUDIO_FIRQ_LEVEL     ; OR in the selected one-bit level during the second half
@pb1_write
        stb     AUDIO_PIA_B          ; Drive the selected one-bit sample
        else
        ifne \1
        tsta                         ; Inspect the phase high bit for triangle folding
        bpl     @triangle            ; Keep the rising half as-is
        coma                         ; Fold the second half by complementing the phase byte
; The folded phase byte times the level yields the sample in the high byte of the product.
@triangle
        ldb     AUDIO_FIRQ_LEVEL     ; Read the triangle amplitude multiplier
        mul                          ; Form the scaled 16-bit product in D
        adda    AUDIO_FIRQ_BIAS      ; Offset the high byte around the DAC midpoint
        else
        lsla                         ; Shift the phase sign into carry for square selection
        lda     #0                   ; Clear the sample register without disturbing carry
        sbca    #0                   ; Form $FF during the high half or zero during the low half
        anda    AUDIO_FIRQ_LEVEL     ; Select the programmed level or zero
        adda    #$80                 ; Bias the unipolar square sample to the DAC midpoint
        endc
        ifeq AUDIO_DRIVER-2
        sta     $FF20                ; Send the sample to the internal DAC
        else
        tfr     a,b                  ; Duplicate A into B for the right cartridge channel
        std     $FF7A                ; Write the same sample to both Orchestra-90 channels
        endc
        endc
@done
        puls    d                    ; Restore the interrupted value of D
        rti                          ; Restore the interrupt frame and resume interrupted code
        endm

; === Table ===
; Name: audio_firq_bytes
; Type: Table
; Category: Sampled audio output
; Summary: Executable byte template for triangle or one-bit output.
; Deep dive: audio-events-and-backends
; Reads: Sampled driver installer
; Writes: None
; Side effects: None
; Invariants: Relative control flow survives copying to fixed RAM.
; === End ===
audio_firq_bytes
        AUDIO_FIRQ_TEMPLATE 1
audio_firq_end
        ifgt AUDIO_FIRQ_RAM+audio_firq_end-audio_firq_bytes-AUDIO_FIRQ_PHASE
        error "Audio FIRQ code overlaps its state"
        endc
        ifne AUDIO_DRIVER-1
; === Table ===
; Name: audio_firq_square
; Type: Table
; Category: Sampled audio output
; Summary: Executable byte template for square sampled output.
; Deep dive: audio-events-and-backends
; Reads: Sampled driver installer
; Writes: None
; Side effects: None
; Invariants: Assembled only for output drivers with a square-wave option.
; === End ===
audio_firq_square
        AUDIO_FIRQ_TEMPLATE 0
audio_firq_square_end
        ifgt AUDIO_FIRQ_RAM+audio_firq_square_end-audio_firq_square-AUDIO_FIRQ_PHASE
        error "Square audio FIRQ code overlaps its state"
        endc
        endc
