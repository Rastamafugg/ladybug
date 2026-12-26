; DOC-002 source-contract mirror contract audio_init_entry profile=audio: Reset the mapped backend queues and slots, initialize hardware, and exit through the unbanked return gateway to PAR5 page 34.
; DOC-002 source-contract mirror contract audio_adaptive_api profile=audio: Separate elapsed-note service, semantic admission, audible publication and explicit phase rebase.
; DOC-002 source-contract mirror contract aas_prime profile=audio: Decode only newly admitted zero-wait voices; never age an existing dwell.
; DOC-002 source-contract mirror contract aas_dirty profile=audio: Detect semantic-state or queue changes before admitting audio; no note ages here.
; DOC-002 source-contract mirror contract aas_clock profile=audio: Read an atomic raw VBlank snapshot without changing caller IRQ state.
        ifndef ADAPTIVE_RENDERING
ADAPTIVE_RENDERING equ 0
        endc
; DOC-002 source-contract mirror contract audio_admit profile=audio: Audio admit.
; DOC-002 source-contract mirror contract audio_advance_all profile=audio: Audio advance all.
; DOC-002 source-contract mirror contract audio_advance_slot profile=audio: Audio advance slot.
; DOC-002 source-contract mirror contract audio_drain_busy profile=audio: Audio drain busy.
; DOC-002 source-contract mirror contract audio_enqueue_impl profile=audio: Audio enqueue impl.
; DOC-002 source-contract mirror contract audio_mix profile=audio: Audio mix.
; DOC-002 source-contract mirror contract audio_mix_clear profile=audio: Audio mix clear.
; DOC-002 source-contract mirror contract audio_mix_slot profile=audio: Audio mix slot.
; DOC-002 source-contract mirror contract audio_mix_write profile=audio: Publish the mixed output through the selected driver and refresh the semantic music-busy byte.
; DOC-002 source-contract mirror contract audio_hw_init profile=audio: Initialize the selected driver and establish muted output while its audio page is mapped.
; DOC-002 source-contract mirror contract audio_hw_mute profile=audio: Silence the selected output without changing cue queues or slot lifetimes.
; DOC-002 source-contract mirror contract audio_driver_init profile=audio: Implement the selected backend's hardware initializer behind the shared vector.
; DOC-002 source-contract mirror contract audio_driver_mute profile=audio: Implement the selected backend's hardware mute behind the shared vector.
; DOC-002 source-contract mirror contract audio_install_page profile=audio: Select AUDIO_ACTIVE_PAGE, copy its engine to low RAM, and tail-enter initialization.
; DOC-002 source-contract mirror contract audio_hw_publish profile=audio: Send the current mix to the selected sound device or publish an unbanked sample snapshot.
; DOC-002 source-contract mirror contract audio_publish_status profile=audio: Refresh the unbanked music-busy byte from current slot and queue state after output publication.
; DOC-002 source-contract mirror contract audio_music_busy profile=audio: Audio music busy.
; DOC-002 source-contract mirror contract audio_music_dispatch profile=audio: Audio music dispatch.
; DOC-002 source-contract mirror contract audio_poll_enqueue profile=audio: Audio poll enqueue.
; DOC-002 source-contract mirror contract audio_poll_gameplay profile=audio: Admit live gameplay cues on state edges; Cue 5 runs to natural completion across enemy release.
; DOC-002 source-contract mirror contract audio_poll_name profile=audio: Audio poll name.
; DOC-002 source-contract mirror contract audio_priority_for_id profile=audio: Audio priority for id.
; DOC-002 source-contract mirror contract audio_process_queue profile=audio: Audio process queue.
; DOC-002 source-contract mirror contract audio_select_gmc profile=audio: Audio select gmc.
; DOC-002 source-contract mirror contract audio_slot_base profile=audio: Audio slot base.
; DOC-002 source-contract mirror contract audio_tick profile=audio: Audio tick.
; DOC-002 source-contract mirror contract audio_transition_guard profile=audio: Audio transition guard.
; DOC-002 source-contract mirror contract audio_write profile=audio: Audio write.
; DOC-002 source-contract mirror profile audio Inputs: Cue IDs, slot state and foreground phase; detailed register arguments remain at the source call site
; DOC-002 source-contract mirror profile audio Outputs: Updated audio queue, voice selection, status or PSG output as named by the routine
; DOC-002 source-contract mirror profile audio Clobbers: A, B, D, X, Y, U and condition codes unless source saves a narrower set
; DOC-002 source-contract mirror profile audio Reads: Audio direct-page bytes, active-page cue streams and slots, and polled gameplay/name state
; DOC-002 source-contract mirror profile audio Writes: Audio-owned queue, scratch, slots, mix shadows and sound/interface registers as required by the operation
; DOC-002 source-contract mirror profile audio Side effects: May select sound output and program the chosen driver; foreground callers own the bank-restoring gateway
; DOC-002 source-contract mirror profile audio Invariants: Audio-owned scratch is not game scratch; non-audio caller returns through the guarded bank-restoring gateway
; Foreground audio sequencer with a build-selected driver.
; The assembled image is copied to physical page $3D.  The first bounded
; engine section is copied to low RAM $0300 after presentation handoff.
; Command data remains at its absolute page-$3D address.
        pragma  nodollarlocal,6809
        setdp   $00

        include "audio_layout.inc"
        include "audio_backend.inc"

; === Variable ===
; Name: PAR5
; Type: Variable
; Category: Audio sequencing
; Summary: Page Address Register governing $A000 through $BFFF.
; Deep dive: audio-events-and-backends
; Reads: Bank guards
; Writes: Resident gateways and foreground dispatch
; Side effects: None
; Invariants: Mapping changes execute outside the switched window.
; === End ===
PAR5        equ $FFA5
; === Variable ===
; Name: GIME_INIT0
; Type: Variable
; Category: Audio sequencing
; Summary: GIME base configuration register.
; Deep dive: audio-events-and-backends
; Reads: None in this module
; Writes: Backend hardware init, mute and publication
; Side effects: None
; Invariants: Cartridge-select and fast-interrupt flags depend on the backend.
; === End ===
GIME_INIT0  equ $FF90
; === Variable ===
; Name: SND_DATA
; Type: Variable
; Category: Audio sequencing
; Summary: Game Master Cartridge SN76489 write port.
; Deep dive: audio-events-and-backends
; Reads: None
; Writes: audio_write
; Side effects: None
; Invariants: Selected cartridge must be routed on the sound control window.
; === End ===
SND_DATA    equ $FF41
; === Variable ===
; Name: PIA1_CRA
; Type: Variable
; Category: Audio sequencing
; Summary: First analog selector control on peripheral interface adapter 1.
; Deep dive: audio-events-and-backends
; Reads: None in audio
; Writes: Analog path selectors
; Side effects: None
; Invariants: Program before enabling the sound path.
; === End ===
PIA1_CRA    equ $FF01
; === Variable ===
; Name: PIA1_CRB
; Type: Variable
; Category: Audio sequencing
; Summary: Second analog selector control on peripheral interface adapter 1.
; Deep dive: audio-events-and-backends
; Reads: None in audio
; Writes: Analog path selectors
; Side effects: None
; Invariants: Program before enabling the sound path.
; === End ===
PIA1_CRB    equ $FF03
; === Variable ===
; Name: PIA2_CRB
; Type: Variable
; Category: Audio sequencing
; Summary: Analog audio gate and port B control on peripheral interface adapter 2.
; Deep dive: audio-events-and-backends
; Reads: Sampled init and internal DAC interrupt
; Writes: Analog path selectors and sampled init
; Side effects: None
; Invariants: Joystick acquisition shares the analog path.
; === End ===
PIA2_CRB    equ $FF23
; === Workspace ===
; Name: AUDIO_RAM
; Type: Workspace
; Category: Audio sequencing
; Summary: Base of the low-RAM copy of the foreground audio engine.
; Deep dive: audio-events-and-backends
; Reads: Resident foreground callers
; Writes: Engine installer
; Side effects: None
; Invariants: The copied initializer has offset three.
; === End ===
AUDIO_RAM   equ $0300
        ifeq AUDIO_DRIVER
AUDIO_SAMPLED equ 0
        else
        iflt AUDIO_DRIVER-4
AUDIO_SAMPLED equ 1
        else
AUDIO_SAMPLED equ 0
        endc
        endc

; === Variable ===
; Name: AUDIO_Q_HEAD
; Type: Variable
; Category: Audio sequencing
; Summary: Byte offset of the next effect pair to dequeue.
; Deep dive: audio-events-and-backends
; Reads: audio_process_queue and full-ring scan
; Writes: Init, dequeue and deferred stop
; Side effects: None
; Invariants: Even offset modulo eight.
; === End ===
AUDIO_Q_HEAD       equ $00EC
; === Variable ===
; Name: AUDIO_Q_TAIL
; Type: Variable
; Category: Audio sequencing
; Summary: Byte offset at which to append the next effect pair.
; Deep dive: audio-events-and-backends
; Reads: Effect enqueue
; Writes: Init, enqueue and deferred stop
; Side effects: None
; Invariants: Even offset modulo eight.
; === End ===
AUDIO_Q_TAIL       equ $00ED
; === Variable ===
; Name: AUDIO_Q_COUNT
; Type: Variable
; Category: Audio sequencing
; Summary: Number of pending effect pairs in the ring.
; Deep dive: audio-events-and-backends
; Reads: Enqueue, drain and adaptive work guard
; Writes: Init, append, pop and deferred stop
; Side effects: None
; Invariants: Range is zero through four.
; === End ===
AUDIO_Q_COUNT      equ $00EE
; === Variable ===
; Name: AUDIO_Q_OVERFLOW
; Type: Variable
; Category: Audio sequencing
; Summary: Saturating loss/contention counter for effect requests.
; Deep dive: audio-events-and-backends
; Reads: Drop and replacement paths
; Writes: Init and effect rejection or full-ring handling
; Side effects: None
; Invariants: Never wraps past $FF.
; === End ===
AUDIO_Q_OVERFLOW   equ $00EF
; === Variable ===
; Name: AUDIO_INSTALLED
; Type: Variable
; Category: Audio sequencing
; Summary: Foreground audio engine readiness flag.
; Deep dive: audio-events-and-backends
; Reads: Service gate and mix-shadow initialization
; Writes: audio_init_impl
; Side effects: None
; Invariants: Set after the gateways, voice state and hardware are initialized.
; === End ===
AUDIO_INSTALLED    equ $00F0
; === Workspace ===
; Name: AUDIO_Q_DATA
; Type: Workspace
; Category: Audio sequencing
; Summary: Eight direct-page bytes holding four effect ID and parameter pairs.
; Deep dive: audio-events-and-backends
; Reads: Effect dequeue and replacement scan
; Writes: Effect enqueue and replacement
; Side effects: None
; Invariants: Contents are valid only within the live ring interval.
; === End ===
AUDIO_Q_DATA       equ $00F1
; === Variable ===
; Name: AUDIO_SAVED_ID
; Type: Variable
; Category: Audio sequencing
; Summary: Working cue ID shared by enqueue and admission paths.
; Deep dive: audio-events-and-backends
; Reads: Queue append, effect replacement and descriptor lookup
; Writes: Enqueue, dequeue and music dispatch
; Side effects: None
; Invariants: Owned by the foreground sequencer.
; === End ===
AUDIO_SAVED_ID     equ $00F9
; === Variable ===
; Name: AUDIO_SAVED_PARAM
; Type: Variable
; Category: Audio sequencing
; Summary: Working event parameter for an effect pair.
; Deep dive: audio-events-and-backends
; Reads: Effect append and replacement
; Writes: Enqueue and dequeue
; Side effects: None
; Invariants: Stored alongside its cue ID.
; === End ===
AUDIO_SAVED_PARAM  equ $00FA
; @audit {"id":"audio-work","kind":"scratch","symbol":"AUDIO_WORK_SLOT","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"audio foreground service","lifetime":"Selected slot index during audio service; not game scratch.","initialization":"audio service selects the working slot","clobbers":"Caller must not retain contents across the named owner operation."}
; === Variable ===
; Name: AUDIO_WORK_SLOT
; Type: Variable
; Category: Audio sequencing
; Summary: Active loop slot index or a temporary replacement scan counter.
; Deep dive: audio-events-and-backends
; Reads: Slot lookup, scans and mixer
; Writes: Foreground audio operations
; Side effects: None
; Invariants: Slot lookup is called only with an index from zero through three.
; === End ===
AUDIO_WORK_SLOT    equ $00FB
; === Variable ===
; Name: AUDIO_WORK_VOICE
; Type: Variable
; Category: Audio sequencing
; Summary: Per-command tone index or scratch offset for an effect scan.
; Deep dive: audio-events-and-backends
; Reads: Decoder, mixer, GMC publisher and full-ring scan
; Writes: Current foreground audio operation
; Side effects: None
; Invariants: Each path initializes the byte before consuming it.
; === End ===
AUDIO_WORK_VOICE   equ $00FC
; === Variable ===
; Name: AUDIO_MIX_COUNT
; Type: Variable
; Category: Audio sequencing
; Summary: Number of tone channels already claimed in this mix.
; Deep dive: audio-events-and-backends
; Reads: audio_mix_slot
; Writes: Mix clear and channel allocation
; Side effects: None
; Invariants: At most one for sampled drivers, three for chip drivers.
; === End ===
AUDIO_MIX_COUNT    equ $00FD
; === Variable ===
; Name: AUDIO_BEST_SLOT
; Type: Variable
; Category: Audio sequencing
; Summary: Winning candidate slot or effect ring byte offset.
; Deep dive: audio-events-and-backends
; Reads: Admission, mixer and full-ring replacement
; Writes: Foreground comparison passes
; Side effects: None
; Invariants: $FF is the no-candidate sentinel when configured by the scan.
; === End ===
AUDIO_BEST_SLOT    equ $00FE
; === Variable ===
; Name: AUDIO_BEST_PRI
; Type: Variable
; Category: Audio sequencing
; Summary: Best priority seen in the current scan.
; Deep dive: audio-events-and-backends
; Reads: Admission, mixer and full-ring replacement
; Writes: Foreground comparison passes
; Side effects: None
; Invariants: The caller chooses the initial bound for min or max selection.
; === End ===
AUDIO_BEST_PRI     equ $00FF
; @audit {"id":"audio-mode-pending","kind":"scratch","symbol":"AUDIO_LAST_MODE","width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio runtime","lifetime":"Installed only after boot_streams_retired; boot descriptors share these addresses in the boot phase.","initialization":"audio_init_impl","clobbers":"Audio owns this storage after initialization; no boot descriptor consumers remain."}
; @audit {"id":"audio-bank-guard","kind":"scratch","symbol":"AUDIO_GUARD_RAM","width":21,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio runtime","lifetime":"Installed after boot_streams_retired; shares addresses with boot descriptors only in separate phases.","initialization":"audio_guard_copy","clobbers":"Retained bank-restoring guard; no descriptor consumer after initialization."}
; @audit {"id":"audio-music-published-busy","kind":"scratch","symbol":"AUDIO_MUSIC_PUBLISHED_BUSY","width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio runtime","lifetime":"Retained post-PSG status after boot retirement; entry state consumes the latest published snapshot.","initialization":"audio_init_impl after queue and slot reset, before AUDIO_INSTALLED","clobbers":"Audio rewrites after each PSG publication; readers consume only the last completed publication."}
; === Variable ===
; Name: AUDIO_MUSIC_PUBLISHED_BUSY
; Type: Variable
; Category: Audio sequencing
; Summary: Resident snapshot of semantic music occupancy.
; Deep dive: audio-events-and-backends
; Reads: Entry state and other resident readers
; Writes: audio_publish_status
; Side effects: None
; Invariants: One means queued or active music; publication follows output handling.
; === End ===
AUDIO_MUSIC_PUBLISHED_BUSY equ $02D4
; === Variable ===
; Name: AUDIO_LAST_MODE
; Type: Variable
; Category: Audio sequencing
; Summary: Previous live life-entry marker used to detect a new maze entry.
; Deep dive: audio-events-and-backends
; Reads: Fixed and adaptive audio services
; Writes: Initialization and each live-marker observation
; Side effects: None
; Invariants: Retains the prior $00A0 value, despite the historical name.
; === End ===
AUDIO_LAST_MODE equ $02DC
; @audit {"id":"audio-service-gateway","kind":"scratch","symbol":"AUDIO_SERVICE_GATEWAY","width":19,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio runtime","lifetime":"Installed only after boot_streams_retired; boot descriptors share these addresses in the boot phase.","initialization":"audio_init_impl","clobbers":"Audio owns this storage after initialization; no boot descriptor consumers remain."}
; === Variable ===
; Name: PRES_MODE
; Type: Variable
; Category: Audio sequencing
; Summary: Direct-page presentation phase consulted by the sequencer.
; Deep dive: audio-events-and-backends
; Reads: Foreground audio handlers
; Writes: Presentation owner
; Side effects: None
; Invariants: Zero is live gameplay; demo and name entry use distinct modes.
; === End ===
PRES_MODE equ $00A5
MODE_LEVEL equ 6
MODE_DEMO equ 4

; Slot layout: id, priority, policy, wait, stream pointer, three periods,
; three attenuations, noise control, noise attenuation, padding.
; === Variable ===
; Name: AUDIO_SLOT_BYTES
; Type: Variable
; Category: Audio sequencing
; Summary: Stride of a sequencer voice record.
; Deep dive: audio-events-and-backends
; Reads: Slot allocation and mixer key walk
; Writes: None
; Side effects: None
; Invariants: Twenty-eight bytes with active fields at offsets zero through sixteen.
; === End ===
AUDIO_SLOT_BYTES equ 28

        org     $A000

; === Subroutine ===
; Name: audio_engine_start
; Type: Subroutine
; Category: Audio sequencing
; Summary: Enter the copied foreground service vector.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Installed flag and active page
; Writes: PAR5 and foreground audio state
; Side effects: Returns through the resident mapping gateway.
; Invariants: Vector is the first statement in the copied engine.
; Other entry points: None
; === End ===
audio_engine_start
        lbra    audio_service_impl   ; Enter installed-state dispatch in the copied engine
; === Subroutine ===
; Name: audio_init_entry
; Type: Subroutine
; Category: Audio sequencing
; Summary: Enter the shared backend initializer through its fixed banked vector.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped in PAR5
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Active-page gateway templates and driver selection
; Writes: Queues, voices, hardware, resident gateway and status
; Side effects: Returns with PAR5 restored to page $34.
; Invariants: Vector remains at $A003 in every backend.
; Other entry points: None
; === End ===
audio_init_entry
        lbra    audio_init_impl      ; Enter the common reset path at its copied or mapped address
; === Subroutine ===
; Name: audio_enqueue_entry
; Type: Subroutine
; Category: Audio sequencing
; Summary: Enter the cue dispatcher through the copied engine vector.
; Deep dive: audio-events-and-backends
; Arguments: A = cue ID, B = parameter
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Active cue and pending queues
; Writes: Pending queues, request scratch and overflow count
; Side effects: May defer a stop until music drains.
; Invariants: Caller maps the active backend before entry.
; Other entry points: None
; === End ===
audio_enqueue_entry
        lbra    audio_enqueue_impl   ; Route the cue ID and parameter in A:B

; The low-RAM copy can replace PAR5 without switching out the executing code.
; === Subroutine ===
; Name: audio_service_impl
; Type: Subroutine
; Category: Audio sequencing
; Summary: Run one installed foreground tick and restore the game page.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: AUDIO_INSTALLED and AUDIO_ACTIVE_PAGE
; Writes: PAR5 and tick-owned state
; Side effects: Returns through the unbanked gateway even when service is skipped.
; Invariants: Page $34 is selected from unbanked code.
; Other entry points: None
; === End ===
audio_service_impl
        tst     AUDIO_INSTALLED      ; Test the engine readiness flag for zero
        beq     audio_service_done   ; When equal or zero, finish through the game-page gateway
        lda     AUDIO_ACTIVE_PAGE    ; Read the selected backend page into A
        sta     PAR5                 ; Map the physical page in A into the $A000 window
        jsr     audio_tick           ; Run the ordinary fixed-step foreground service
        bra     audio_service_done   ; Finish through the game-page gateway
; === Subroutine ===
; Name: audio_tick
; Type: Subroutine
; Category: Audio sequencing
; Summary: Poll the active phase, admit pending cues, advance voices and publish one mix.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Life-entry marker, presentation mode, phase inputs, queues and voice records
; Writes: Poll histories, queues, voices, mix, published busy byte
; Side effects: Publishes backend output after decoding.
; Invariants: Gameplay and name-entry polling have distinct phase guards.
; Other entry points: None
; === End ===
audio_tick
        ; Test the edge into life-entry state 2 while live gameplay owns the frame.
        lda     <$A0                 ; Read the live life-entry marker into A
        ldb     AUDIO_LAST_MODE      ; Read the previous life-entry marker into B
        sta     AUDIO_LAST_MODE      ; Write A to the previous life-entry marker
        cmpb    #2              ; skip if already in the new-life state
        beq     audio_mode_ready     ; When equal or zero, skip the new-life request and poll the phase owner
        cmpa    #2                   ; Compare A with 2
        bne     audio_mode_ready     ; When different or nonzero, skip the new-life request and poll the phase owner
        tst     PRES_MODE            ; Test the current presentation phase for zero
        bne     audio_mode_ready     ; When different or nonzero, skip the new-life request and poll the phase owner
audio_mode_level_start
        lda     #6                   ; Select cue 6 for new-life maze entry
        clrb                         ; Supply a zero event parameter
        lbsr    audio_enqueue_impl   ; Route the cue ID and parameter in A:B
audio_mode_ready
        tst     PRES_MODE            ; Test the current presentation phase for zero
        bne     audio_presentation_owner ; When different or nonzero, poll presentation-owned audio state
        jsr     audio_poll_gameplay  ; Admit cues from live gameplay edges
        bra     audio_poll_done      ; Proceed to admission and decode
audio_presentation_owner
        clr     audio_poll_valid     ; Clear gameplay history validity
        jsr     audio_poll_name      ; Check name-entry event edges for this phase

audio_poll_done
        lbsr    audio_process_queue  ; Consume effect requests into sequencer slots
        jsr     audio_music_dispatch ; Start pending music if slot zero is available
        lbsr    audio_advance_all    ; Age each occupied slot once
        jsr     audio_mix_write      ; Publish a mix and update semantic busy state
        rts
audio_service_done
        lda     #$34                 ; Choose game-state page $34 for the return gateway
        jmp     AUDIO_SERVICE_RETURN ; Map the page in A outside PAR5 and return to the original caller

; Keep the readiness flag clear while reclaiming retired boot storage and resetting the engine.
; === Subroutine ===
; Name: audio_init_impl
; Type: Subroutine
; Category: Audio sequencing
; Summary: Reset sequencer state and install the resident dispatch and drain gateways.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped in PAR5
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Gateway templates, slot address table, backend vectors
; Writes: Resident gateway code, queues, slot fields, driver state and status
; Side effects: Initializes output and leaves PAR5 mapped to $34.
; Invariants: Boot descriptors have retired. Installed flag is set after status publication.
; Other entry points: None
; === End ===
audio_init_impl
        clr     AUDIO_INSTALLED      ; Clear the engine readiness flag
        clr     audio_music_count    ; Clear the pending music count
        clr     audio_name_valid     ; Clear the name history validity latch
        clr     audio_stop_pending   ; Clear the deferred stop flag
        lda     #$FF                 ; Read $FF into A
        sta     AUDIO_LAST_MODE      ; Write A to the previous life-entry marker
        ldx     #audio_service_gateway_bytes ; Point X at audio_service_gateway_bytes
        ldy     #AUDIO_SERVICE_GATEWAY ; Point Y at AUDIO_SERVICE_GATEWAY
        ldb     #audio_service_gateway_end-audio_service_gateway_bytes ; Prepare audio_service_gateway_end-audio_service_gateway_bytes in B
audio_gateway_copy
        lda     ,x+                  ; Read the value at X, advancing the pointer into A
        sta     ,y+                  ; Write A to the value at Y, advancing the pointer
        decb                         ; Count down the service gateway bytes that still need copying
        bne     audio_gateway_copy   ; Repeat until every byte of the resident template is copied
        ldx     #audio_guard_bytes   ; Point X at audio_guard_bytes
        ldy     #AUDIO_GUARD_RAM     ; Point Y at AUDIO_GUARD_RAM
        ldb     #audio_guard_end-audio_guard_bytes ; Prepare audio_guard_end-audio_guard_bytes in B
audio_guard_copy
        lda     ,x+                  ; Read the value at X, advancing the pointer into A
        sta     ,y+                  ; Write A to the value at Y, advancing the pointer
        decb                         ; Count down the completion guard bytes that still need copying
        bne     audio_guard_copy     ; Repeat until every byte of the resident template is copied
        clr     AUDIO_Q_HEAD         ; Clear the ring read offset
        clr     AUDIO_Q_TAIL         ; Clear the ring write offset
        clr     AUDIO_Q_COUNT        ; Clear the pending effect count
        clr     AUDIO_Q_OVERFLOW     ; Clear the saturating overflow tally
        clr     audio_poll_valid     ; Clear gameplay history validity
        clr     AUDIO_WORK_SLOT      ; Clear the slot selector or scan counter
; Reset just the active fields. Slot zero's trailing bytes belong to the chip register shadow.
audio_init_slot_loop
        lbsr    audio_slot_base      ; Resolve the selected slot into X
        lda     #$FF                 ; Use the free-slot marker
        sta     ,x                   ; Write A to the slot's cue ID
        clr     1,x                  ; Clear the slot's priority
        clr     2,x                  ; Clear the slot's policy bits
        clr     3,x                  ; Clear the slot's remaining dwell
        lda     #1                   ; Read 1 into A
        sta     6,x                  ; Write A to the slot's tone 0 period low byte
        clr     7,x                  ; Clear the slot's tone 0 period high byte
        sta     8,x                  ; Write A to the slot's tone 1 period low byte
        clr     9,x                  ; Clear the slot's tone 1 period high byte
        sta     10,x                 ; Write A to the slot's tone 2 period low byte
        clr     11,x                 ; Clear the slot's tone 2 period high byte
        lda     #15                  ; Use maximum attenuation to silence this channel
        sta     12,x                 ; Write A to the slot's tone 0 attenuation
        sta     13,x                 ; Write A to the slot's tone 1 attenuation
        sta     14,x                 ; Write A to the slot's tone 2 attenuation
        clr     15,x                 ; Clear the slot's noise control
        sta     16,x                 ; Write A to the slot's noise attenuation
        inc     AUDIO_WORK_SLOT      ; Increment the slot selector or scan counter
        lda     AUDIO_WORK_SLOT      ; Read the slot selector or scan counter into A
        cmpa    #4                   ; Compare A with the four-entry limit
        blo     audio_init_slot_loop ; Continue through all four slots
        jsr     audio_hw_init        ; Initialize hardware through its fixed vector
        jsr     audio_publish_status ; Commit the current music-busy predicate to resident state
        lda     #1                   ; Read 1 into A
        sta     AUDIO_INSTALLED      ; Write A to the engine readiness flag
        ; Also callable through the banked $A003 entry: leave PAR5 only from
        ; the unbanked gateway installed above, never under this instruction.
        lda     #$34                 ; Choose game-state page $34 for the return gateway
        jmp     AUDIO_SERVICE_RETURN ; Map the page in A outside PAR5 and return to the original caller
        nop                     ; retain the shared engine/installer/vector ABI

; === Subroutine ===
; Name: audio_enqueue_impl
; Type: Subroutine
; Category: Audio sequencing
; Summary: Tail-dispatch a request to music, effects, or deferred stop handling.
; Deep dive: audio-events-and-backends
; Arguments: A = cue ID, B = parameter
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Cue ID, active voice and queue state
; Writes: Pending queues, stop flag and request scratch
; Side effects: Duplicate music requests may coalesce.
; Invariants: Expected IDs come from foreground semantic producers.
; Other entry points: None
; === End ===
audio_enqueue_impl
        jmp     audio_enqueue_route  ; Classify this request without adding a stack frame
; Ring offsets count bytes, so each paired write advances the logical tail by two.
; === Subroutine ===
; Name: audio_effect_enqueue
; Type: Subroutine
; Category: Audio sequencing
; Summary: Append an effect pair to the ring or attempt priority replacement when full.
; Deep dive: audio-events-and-backends
; Arguments: A = effect ID, B = parameter
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Effect ring state, cue priorities
; Writes: Effect ring, request scratch, saturating overflow count
; Side effects: May replace the first lowest-priority queued effect.
; Invariants: Head and tail are even byte offsets modulo eight.
; Other entry points: audio_enqueue_store - A and B supply a prevalidated effect pair
; === End ===
audio_effect_enqueue
        cmpa    #18                  ; Compare A with 18
        bhs     audio_enqueue_drop   ; At or above the unsigned limit, account for queue pressure or an invalid request
audio_enqueue_store
        sta     AUDIO_SAVED_ID       ; Write A to the working cue ID
        stb     AUDIO_SAVED_PARAM    ; Write B to the working cue parameter
        ldb     AUDIO_Q_COUNT        ; Read the pending effect count into B
        cmpb    #4                   ; Compare B with the four-entry limit
        lbhs    audio_effect_full    ; At or above the unsigned limit, look for a replaceable queued effect
        ldb     AUDIO_Q_TAIL         ; Read the ring write offset into B
        ldx     #AUDIO_Q_DATA        ; Point X at the effect pair array base
        lda     AUDIO_SAVED_ID       ; Read the working cue ID into A
        sta     b,x                  ; Store the effect ID at the current pair offset
        incb                         ; Advance to the parameter byte in the same pair
        lda     AUDIO_SAVED_PARAM    ; Read the working cue parameter into A
        sta     b,x                  ; Store its parameter alongside the ID
        lda     AUDIO_Q_TAIL         ; Read the ring write offset into A
        adda    #2                   ; Advance by the two bytes occupied by one ring entry
        anda    #7                   ; Wrap the byte offset inside the eight-byte ring
        sta     AUDIO_Q_TAIL         ; Write A to the ring write offset
        inc     AUDIO_Q_COUNT        ; Increment the pending effect count
        rts
audio_enqueue_drop
        lda     AUDIO_Q_OVERFLOW     ; Read the saturating overflow tally into A
        cmpa    #$FF                 ; Check whether the overflow tally is already saturated
        beq     audio_enqueue_done   ; When equal or zero, leave the saturated counter alone
        inca                         ; Count the dropped request because the tally has room
        sta     AUDIO_Q_OVERFLOW     ; Write A to the saturating overflow tally
audio_enqueue_done
        rts

; === Subroutine ===
; Name: audio_process_queue
; Type: Subroutine
; Category: Audio sequencing
; Summary: Consume queued effect pairs in ring order and attempt to assign each a slot.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Effect ring and cue descriptors
; Writes: Ring head/count, request scratch and voice records
; Side effects: Admission may reject an effect or evict a lower-priority voice.
; Invariants: A pair is removed before admission.
; Other entry points: None
; === End ===
audio_process_queue
audio_process_next
        tst     AUDIO_Q_COUNT        ; Test the pending effect count for zero
        beq     audio_process_done   ; When equal or zero, return with the effect ring empty
        ldb     AUDIO_Q_HEAD         ; Read the ring read offset into B
        ldx     #AUDIO_Q_DATA        ; Point X at the effect pair array base
        lda     b,x                  ; Fetch the oldest pending effect ID
        sta     AUDIO_SAVED_ID       ; Write A to the working cue ID
        incb                         ; Move from that pair's ID to its parameter
        lda     b,x                  ; Fetch the parameter that accompanied this effect
        sta     AUDIO_SAVED_PARAM    ; Write A to the working cue parameter
        lda     AUDIO_Q_HEAD         ; Read the ring read offset into A
        adda    #2                   ; Advance by the two bytes occupied by one ring entry
        anda    #7                   ; Wrap the byte offset inside the eight-byte ring
        sta     AUDIO_Q_HEAD         ; Write A to the ring read offset
        dec     AUDIO_Q_COUNT        ; Decrement the pending effect count
        bsr     audio_admit       ; recover source bytes without moving entries
        bra     audio_process_next   ; Keep draining until the pending count reaches zero
audio_process_done
        rts

; Multiply the cue ID by the eight-byte descriptor stride. U keeps the descriptor while X scans slots.
; === Subroutine ===
; Name: audio_admit
; Type: Subroutine
; Category: Audio sequencing
; Summary: Install a cue descriptor in its reserved or selected voice record.
; Deep dive: audio-events-and-backends
; Arguments: AUDIO_SAVED_ID = cue ID
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Cue descriptor table and active effect priorities
; Writes: Selected voice, selection scratch and overflow count
; Side effects: A strictly stronger effect can replace the weakest active effect.
; Invariants: Music uses slot zero; cue fields stop before slot-zero shadow storage.
; Other entry points: None
; === End ===
audio_admit
        lda     AUDIO_SAVED_ID
        ldb     #8
        mul
        ldx     #gmc_cue_descriptors ; Point X at the backend cue descriptor table
        leax    d,x                  ; Select the descriptor at table base plus cue ID times eight
        tfr     x,u                  ; Keep the descriptor pointer in U across slot selection
        lda     ,x                   ; Read the packed priority and policy byte
        sta     audio_scratch        ; Write A to the current temporary byte
        lda     2,x                  ; Read the routing flags independently of priority
        anda    #$80                 ; Test the descriptor routing bit for the reserved music slot
        beq     audio_admit_effect   ; When equal or zero, choose among the three effect slots
        clr     AUDIO_WORK_SLOT      ; Clear the slot selector or scan counter
        bra     audio_admit_start    ; Initialize the chosen slot
audio_admit_effect
        lda     #1                   ; Read 1 into A
        sta     AUDIO_WORK_SLOT      ; Write A to the slot selector or scan counter
audio_find_free
        lbsr    audio_slot_base      ; Resolve the selected slot into X
        lda     ,x                   ; Read the slot's cue ID into A
        cmpa    #$FF                 ; Compare A with the free-slot marker
        beq     audio_admit_start    ; When equal or zero, initialize the chosen slot
        inc     AUDIO_WORK_SLOT      ; Increment the slot selector or scan counter
        lda     AUDIO_WORK_SLOT      ; Read the slot selector or scan counter into A
        cmpa    #4                   ; Compare A with the four-entry limit
        blo     audio_find_free      ; Below the unsigned limit, inspect the next effect slot for a free record
        lda     #1                   ; Read 1 into A
        sta     AUDIO_WORK_SLOT      ; Write A to the slot selector or scan counter
        lda     #$FF                 ; Read $FF into A
        sta     AUDIO_BEST_PRI       ; Write A to the current priority bound
        lda     #$FF                 ; Read $FF into A
        sta     AUDIO_BEST_SLOT      ; Write A to the current candidate position
; Look for the lowest priority among occupied effect slots. A tie keeps the earlier slot.
audio_find_low
        bsr     audio_slot_base      ; Resolve the selected slot into X
        lda     ,x                   ; Read the slot's cue ID into A
        cmpa    #$FF                 ; Compare A with the free-slot marker
        beq     audio_admit_start    ; When equal or zero, initialize the chosen slot
        lda     1,x                  ; Read the slot's priority into A
        cmpa    AUDIO_BEST_PRI       ; Compare A with the current priority bound
        bhs     audio_find_low_next  ; At or above the unsigned limit, keep the existing weakest candidate
        sta     AUDIO_BEST_PRI       ; Write A to the current priority bound
        lda     AUDIO_WORK_SLOT      ; Read the slot selector or scan counter into A
        sta     AUDIO_BEST_SLOT      ; Write A to the current candidate position
audio_find_low_next
        inc     AUDIO_WORK_SLOT      ; Increment the slot selector or scan counter
        lda     AUDIO_WORK_SLOT      ; Read the slot selector or scan counter into A
        cmpa    #4                   ; Compare A with the four-entry limit
        blo     audio_find_low       ; Below the unsigned limit, compare the next effect slot
        lda     audio_scratch        ; Read the current temporary byte into A
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        cmpa    AUDIO_BEST_PRI       ; Compare A with the current priority bound
        bls     audio_admit_drop     ; At or below the unsigned limit, discard the arrival and count the rejected admission
        lda     AUDIO_BEST_SLOT      ; Read the current candidate position into A
        sta     AUDIO_WORK_SLOT      ; Write A to the slot selector or scan counter
        bra     audio_admit_start    ; Initialize the chosen slot
; Commit this selection with a zero wait, a fresh cursor and muted channels.
audio_admit_start
        lda     audio_scratch        ; Read the current temporary byte into A
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        sta     AUDIO_BEST_PRI       ; Write A to the current priority bound
        bsr     audio_slot_base      ; Resolve the selected slot into X
        tfr     x,y                  ; Keep the slot pointer in Y while X is reused
        sta     1,y                  ; Write A to the slot's priority
        lda     ,u                   ; Reload the packed policy byte from the saved descriptor pointer
        sta     2,y                  ; Write A to the slot's policy bits
        lda     AUDIO_SAVED_ID       ; Read the working cue ID into A
        sta     ,y                   ; Write A to the slot's cue ID
        clr     3,y                  ; Clear the slot's remaining dwell
        ldd     4,u                  ; Read the new cue's stream start address
        std     4,y                  ; Write D to the slot's stream cursor
        lda     #1                   ; Read 1 into A
        sta     6,y                  ; Write A to the slot's tone 0 period low byte
        clr     7,y                  ; Clear the slot's tone 0 period high byte
        sta     8,y                  ; Write A to the slot's tone 1 period low byte
        clr     9,y                  ; Clear the slot's tone 1 period high byte
        sta     10,y                 ; Write A to the slot's tone 2 period low byte
        clr     11,y                 ; Clear the slot's tone 2 period high byte
        lda     #15                  ; Use maximum attenuation to silence this channel
        sta     12,y                 ; Write A to the slot's tone 0 attenuation
        sta     13,y                 ; Write A to the slot's tone 1 attenuation
        sta     14,y                 ; Write A to the slot's tone 2 attenuation
        clr     15,y                 ; Clear the slot's noise control
        sta     16,y                 ; Write A to the slot's noise attenuation
audio_admit_done
        rts
audio_admit_drop
        lda     AUDIO_Q_OVERFLOW     ; Read the saturating overflow tally into A
        cmpa    #$FF                 ; Check whether the overflow tally is already saturated
        beq     audio_admit_done     ; When equal or zero, return without wrapping the overflow tally
        inca                         ; Count a rejected voice admission without wrapping through zero
        sta     AUDIO_Q_OVERFLOW     ; Write A to the saturating overflow tally
        rts

; === Subroutine ===
; Name: audio_slot_base
; Type: Subroutine
; Category: Audio sequencing
; Summary: Look up the selected voice record.
; Deep dive: audio-events-and-backends
; Arguments: AUDIO_WORK_SLOT = slot index 0 through 3
; Returns: X = voice record pointer
; Clobbers: B, X, CC
; Reads: AUDIO_WORK_SLOT and audio_slot_base_table
; Writes: None
; Side effects: None
; Invariants: Index addresses a two-byte pointer.
; Other entry points: None
; === End ===
audio_slot_base
        ldb     AUDIO_WORK_SLOT      ; Read the slot selector or scan counter into B
        aslb                         ; Double the slot index to address word pointers
        ldx     #audio_slot_base_table ; Point X at the slot pointer table
        ldx     b,x                  ; Replace the table base with the selected slot pointer
        rts

; === Subroutine ===
; Name: audio_advance_all
; Type: Subroutine
; Category: Audio sequencing
; Summary: Age every occupied voice by one ordinary audio tick.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Voice IDs, waits and stream cursors
; Writes: Wait counters, voice fields and decoder scratch
; Side effects: Decodes voices with zero or newly expired waits.
; Invariants: Four slots are visited once.
; Other entry points: None
; === End ===
audio_advance_all
        clr     AUDIO_WORK_SLOT      ; Clear the slot selector or scan counter
audio_advance_next
        bsr     audio_slot_base      ; Resolve the selected slot into X
        lda     ,x                   ; Read the slot's cue ID into A
        cmpa    #$FF                 ; Compare A with the free-slot marker
        beq     audio_advance_skip   ; When equal or zero, move on without decoding this voice
audio_advance_wait
        lda     3,x                  ; Read the slot's remaining dwell into A
        beq     audio_advance_stream ; When equal or zero, decode immediately when the dwell is already zero
        dec     3,x                  ; Decrement the slot's remaining dwell
        bne     audio_advance_skip   ; When different or nonzero, move on without decoding this voice
audio_advance_stream
        bsr     audio_advance_slot   ; Decode this slot up to its next wait or end
audio_advance_skip
        inc     AUDIO_WORK_SLOT      ; Increment the slot selector or scan counter
        lda     AUDIO_WORK_SLOT      ; Read the slot selector or scan counter into A
        cmpa    #4                   ; Compare A with the four-entry limit
        blo     audio_advance_next   ; Below the unsigned limit, age the next slot
        rts

; === Subroutine ===
; Name: audio_advance_slot
; Type: Subroutine
; Category: Audio sequencing
; Summary: Decode commands until one dwell is scheduled or the cue ends.
; Deep dive: audio-events-and-backends
; Arguments: X = active voice record
; Returns: None
; Clobbers: A, X, Y, U, CC (D also used by tone commands)
; Reads: Current cursor and encoded cue commands
; Writes: Voice fields and decoder scratch
; Side effects: End or unknown opcode marks the slot free.
; Invariants: Zero encoded dwell becomes one tick; periods retain stream byte order.
; Other entry points: None
; === End ===
audio_advance_slot
        tfr     x,y                  ; Keep the slot pointer in Y while X is reused
        ldx     4,y                  ; Read the slot's stream cursor into X
; Consume consecutive channel changes in one service. Only a wait command yields a resumable cursor.
audio_command
        lda     ,x+                  ; Fetch an opcode and advance the stream cursor
        lbeq    audio_command_end    ; Opcode zero marks the end of the cue
        cmpa    #2                   ; Check for the encoded dwell command
        beq     audio_command_wait   ; Schedule a wait and resume from the following byte
        cmpa    #$10                 ; Check the lower edge of the tone opcode range
        blo     audio_command_other  ; Route lower non-tone tags to the special decoder
        cmpa    #$13                 ; Compare with the first opcode after the three tones
        bhs     audio_command_other  ; Route higher tags to the special decoder
        suba    #$10                 ; Convert the tag to tone index zero through two
        sta     AUDIO_WORK_VOICE     ; Keep the unscaled index for attenuation addressing
        lsla                         ; Double the index for a two-byte period word
        leau    6,y                  ; Point U at the first period in this slot
        leau    a,u                  ; Select the addressed tone's word
        ldd     ,x++                 ; Read both period bytes and advance past them
        std     ,u                   ; Store the pair in unchanged little-endian stream order
        leau    12,y                 ; Point U at the attenuation array within this slot
        lda     AUDIO_WORK_VOICE     ; Recover the unscaled tone index
        leau    a,u                  ; Select its attenuation byte
        lda     ,x+                  ; Read the attenuation operand and move to the next opcode
        sta     ,u                   ; Set this tone's attenuation without publishing output yet
        bra     audio_command        ; Continue decoding within the same dwell boundary
audio_command_other
        cmpa    #$1C                 ; Compare A with $1C
        beq     audio_command_noise  ; Decode the noise control and attenuation operands for tag $1C
        cmpa    #$1D                 ; Compare A with $1D
        beq     audio_command_noise_volume ; Decode only noise attenuation for tag $1D
        cmpa    #$1E                 ; Compare A with $1E
        beq     audio_command_mute   ; Decode the channel mute mask for tag $1E
        bra     audio_command_end    ; Retire the voice on an unknown opcode
audio_command_noise
        lda     ,x+                  ; Read the value at X, advancing the pointer into A
        sta     15,y                 ; Write A to the slot's noise control
        lda     ,x+                  ; Read the value at X, advancing the pointer into A
        sta     16,y                 ; Write A to the slot's noise attenuation
        bra     audio_command        ; Read the next opcode in the current dwell
audio_command_noise_volume
        lda     ,x+                  ; Read the value at X, advancing the pointer into A
        sta     16,y                 ; Write A to the slot's noise attenuation
        bra     audio_command        ; Read the next opcode in the current dwell
; The operand is a channel mask, low bits for the three tones and bit 3 for noise.
audio_command_mute
        lda     ,x+                  ; Read the value at X, advancing the pointer into A
        sta     audio_scratch        ; Write A to the current temporary byte
        bita    #1                   ; Test mask bit 0 for the first tone
        beq     audio_mute_tone1     ; Skip the channel when its mute-mask bit is clear
        lda     #15                  ; Use maximum attenuation to silence this channel
        sta     12,y                 ; Write A to the slot's tone 0 attenuation
audio_mute_tone1
        lda     audio_scratch        ; Read the current temporary byte into A
        bita    #2                   ; Test mask bit 1 for the second tone
        beq     audio_mute_tone2     ; Skip the channel when its mute-mask bit is clear
        lda     #15                  ; Use maximum attenuation to silence this channel
        sta     13,y                 ; Write A to the slot's tone 1 attenuation
audio_mute_tone2
        lda     audio_scratch        ; Read the current temporary byte into A
        bita    #4                   ; Test mask bit 2 for the third tone
        beq     audio_mute_tone3     ; Skip the channel when its mute-mask bit is clear
        lda     #15                  ; Use maximum attenuation to silence this channel
        sta     14,y                 ; Write A to the slot's tone 2 attenuation
audio_mute_tone3
        lda     audio_scratch        ; Read the current temporary byte into A
        bita    #8                   ; Test mask bit 3 for noise
        beq     audio_command        ; Keep the noise volume if its mute-mask bit is clear
        lda     #15                  ; Use maximum attenuation to silence this channel
        sta     16,y                 ; Write A to the slot's noise attenuation
        bra     audio_command        ; Read the next opcode in the current dwell
audio_command_wait
        lda     ,x+                  ; Read the value at X, advancing the pointer into A
        bne     audio_wait_valid     ; When different or nonzero, commit the valid dwell and resume cursor
        lda     #1                   ; Read 1 into A
audio_wait_valid
        sta     3,y                  ; Write A to the slot's remaining dwell
        stx     4,y                  ; Write X to the slot's stream cursor
        rts
audio_command_end
        lda     #$FF                 ; Use the free-slot marker
        sta     ,y                   ; Write A to the slot's cue ID
        rts

audio_engine_end

; === Subroutine ===
; Name: audio_service_gateway_bytes
; Type: Subroutine
; Category: Audio sequencing
; Summary: Gate service by phase, then map the backend and dispatch from resident RAM.
; Deep dive: audio-events-and-backends
; Arguments: Call the installed copy, with a caller return address on S
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: PRES_MODE and AUDIO_ACTIVE_PAGE
; Writes: PAR5 and tick-owned state
; Side effects: Dispatch may fall through to the game-page return path.
; Invariants: Copies are installed before foreground service.
; Other entry points: audio_service_gameplay_bytes - bypass the phase gate in active gameplay
;   audio_service_return_bytes - A supplies the page to map before returning to the caller
; === End ===
audio_service_gateway_bytes
        lda     PRES_MODE            ; Read the current presentation phase into A
        anda    #$FB                 ; Mask the demo-mode bit so this gate skips both demo and live gameplay
        beq     audio_service_return_done ; When equal or zero, return without remapping from the gated path
audio_service_gameplay_bytes
        lda     AUDIO_ACTIVE_PAGE    ; Read the selected backend page into A
        sta     PAR5                 ; Map the physical page in A into the $A000 window
        jmp     $A000                ; Dispatch through the mapped service vector
audio_service_return_bytes
        sta     PAR5                 ; Map the physical page in A into the $A000 window
audio_service_return_done
        rts                          ; Resume the original caller from unbanked RAM
audio_service_gateway_end

        ifne AUDIO_SERVICE_GAMEPLAY-AUDIO_SERVICE_GATEWAY-(audio_service_gameplay_bytes-audio_service_gateway_bytes)
        error "Audio gameplay gateway address disagrees with its template"
        endc
        ifne AUDIO_SERVICE_RETURN-AUDIO_SERVICE_GATEWAY-(audio_service_return_bytes-audio_service_gateway_bytes)
        error "Audio return gateway address disagrees with its template"
        endc

; The presentation handoff enters through page $3D. The ABI has the same
; installer address and continuation in every backend, including page $3D.
; === Subroutine ===
; Name: audio_install_page
; Type: Subroutine
; Category: Audio sequencing
; Summary: Copy the selected backend's bounded engine and tail-enter its initializer.
; Deep dive: audio-events-and-backends
; Arguments: AUDIO_ACTIVE_PAGE already selected
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Active backend page and engine-end address
; Writes: PAR5 and resident engine at $0300, then initialization state
; Side effects: Initializer restores game mapping before consuming the original return address.
; Invariants: Installer offsets and copied entry offsets agree across backend pages.
; Other entry points: None
; === End ===
audio_install_page
        lda     AUDIO_ACTIVE_PAGE    ; Read the selected backend page into A
        sta     PAR5                 ; Map the physical page in A into the $A000 window
        ldx     #$A000               ; Read $A000 into X
        ldy     #$0300               ; Read $0300 into Y
audio_install_loop
        lda     ,x+                  ; Read the value at X, advancing the pointer into A
        sta     ,y+                  ; Write A to the value at Y, advancing the pointer
        cmpx    #audio_engine_end    ; Compare X with audio_engine_end
        blo     audio_install_loop   ; Below the unsigned limit, copy the engine up to its exclusive end
        ; Tail-enter the copied initializer before changing PAR5.  Its RTS
        ; consumes the presentation caller's existing return address after
        ; restoring the normal game-state mapping.
        jmp     $0303                ; Tail-enter the copied initializer with the original return address intact

; Common ABI follows the backend-independent low-RAM installer.
; === Subroutine ===
; Name: audio_hw_init
; Type: Subroutine
; Category: Audio sequencing
; Summary: Tail-dispatch through the fixed hardware-init vector.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: Backend-specific
; Clobbers: A, B, X, Y, U, CC as used by driver
; Reads: Backend entry and retained sound preferences where applicable
; Writes: Backend hardware state
; Side effects: May install and enable sampled fast interrupts.
; Invariants: All backends expose the same vector address.
; Other entry points: None
; === End ===
audio_hw_init
        jmp     audio_driver_init    ; Tail-call the selected driver initializer
; === Subroutine ===
; Name: audio_hw_mute
; Type: Subroutine
; Category: Audio sequencing
; Summary: Tail-dispatch through the fixed hardware-mute vector.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: Backend-specific
; Clobbers: A, B, X, Y, U, CC as used by driver
; Reads: Selected backend entry
; Writes: Hardware output and backend-specific mix or oscillator state
; Side effects: Silences output while retaining semantic cues.
; Invariants: Cue queues and slot lifetimes survive.
; Other entry points: None
; === End ===
audio_hw_mute
        jmp     audio_driver_mute    ; Tail-call the selected driver mute entry

; Semantic event polling runs from mapped page $3D, outside the copied
; foreground engine. It snapshots authoritative gameplay state and enqueues
; one cue per detected transition before the queue is admitted and mixed.
; === Variable ===
; Name: AUDIO_GAME_DOTS
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the remaining ordinary dots.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_DOTS     equ $0025
; === Variable ===
; Name: AUDIO_GAME_STAGE
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the stage transition flag.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_STAGE    equ $0026
; === Variable ===
; Name: AUDIO_GAME_BONUS
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the remaining bonus pickups.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_BONUS    equ $0033
; === Variable ===
; Name: AUDIO_GAME_SPECIAL
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the special-award flag.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_SPECIAL  equ $003C
; === Variable ===
; Name: AUDIO_GAME_EXTRA
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the extra-life flag.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_EXTRA    equ $003D
; === Variable ===
; Name: AUDIO_GAME_BOX
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the enemy release-box counter.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_BOX      equ $004B
; === Variable ===
; Name: AUDIO_GAME_DEATH
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the death phase.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_DEATH    equ $004D
; === Variable ===
; Name: AUDIO_GAME_GATE
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the gate activity latch.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_GATE     equ $0019
; === Variable ===
; Name: AUDIO_GAME_ACTIVE
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the number of active enemies.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_ACTIVE   equ $0058
; === Variable ===
; Name: AUDIO_GAME_RELEASE
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the release state.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_RELEASE  equ $0059
; === Variable ===
; Name: AUDIO_GAME_VEG
; Type: Variable
; Category: Audio sequencing
; Summary: Game-owned direct-page byte for the vegetable state.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll
; Writes: Gameplay state owner
; Side effects: None
; Invariants: Audio reads the live value.
; === End ===
AUDIO_GAME_VEG      equ $005A

; === Subroutine ===
; Name: audio_poll_gameplay
; Type: Subroutine
; Category: Audio sequencing
; Summary: Convert live gameplay transitions into queued requests.
; Deep dive: audio-events-and-backends
; Arguments: Live gameplay owns the sampled state
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Current gameplay bytes and prior poll snapshots
; Writes: Snapshots and pending audio requests
; Side effects: First poll establishes history; release changes do not truncate cue 5.
; Invariants: Edges are evaluated against the preceding gameplay snapshot.
; Other entry points: None
; === End ===
audio_poll_gameplay
        tst     audio_poll_valid     ; Test gameplay history validity for zero
        bne     audio_poll_scan      ; When different or nonzero, compare with the primed gameplay snapshot
        lda     AUDIO_GAME_DOTS      ; Read the live remaining ordinary dots into A
        sta     audio_poll_dots      ; Retain A as the saved remaining ordinary dots for the next edge comparison
        lda     AUDIO_GAME_BONUS     ; Read the live remaining bonus pickups into A
        sta     audio_poll_bonus     ; Retain A as the saved remaining bonus pickups for the next edge comparison
        lda     AUDIO_GAME_BOX       ; Read the live enemy release-box counter into A
        sta     audio_poll_box       ; Retain A as the saved enemy release-box counter for the next edge comparison
        lda     AUDIO_GAME_GATE      ; Read the live gate activity latch into A
        sta     audio_poll_gate      ; Retain A as the saved gate activity latch for the next edge comparison
        lda     AUDIO_GAME_DEATH     ; Read the live death phase into A
        sta     audio_poll_death     ; Retain A as the saved death phase for the next edge comparison
        lda     AUDIO_GAME_VEG       ; Read the live vegetable state into A
        sta     audio_poll_veg       ; Retain A as the saved vegetable state for the next edge comparison
        lda     AUDIO_GAME_RELEASE   ; Read the live release state into A
        sta     audio_poll_release   ; Retain A as the saved release state for the next edge comparison
        lda     AUDIO_GAME_SPECIAL   ; Read the live special-award flag into A
        sta     audio_poll_special   ; Retain A as the saved special-award flag for the next edge comparison
        lda     AUDIO_GAME_EXTRA     ; Read the live extra-life flag into A
        sta     audio_poll_extra     ; Retain A as the saved extra-life flag for the next edge comparison
        lda     AUDIO_GAME_STAGE     ; Read the live stage transition flag into A
        sta     audio_poll_stage     ; Retain A as the saved stage transition flag for the next edge comparison
        inc     audio_poll_valid     ; Increment gameplay history validity
        rts
; Compare live values to the retained snapshot, then reload live values after enqueue clobbers A.
audio_poll_scan
        lda     AUDIO_GAME_DOTS      ; Read the live remaining ordinary dots into A
        cmpa    audio_poll_dots      ; Compare A with the saved remaining ordinary dots
        bhs     audio_poll_dots_saved ; At or above the unsigned limit, go straight to updating the dots baseline
        lda     #3                   ; Select the cue for this scan transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_poll_dots_saved
        lda     AUDIO_GAME_DOTS      ; Read the live remaining ordinary dots into A
        sta     audio_poll_dots      ; Retain A as the saved remaining ordinary dots for the next edge comparison

        lda     AUDIO_GAME_BONUS     ; Read the live remaining bonus pickups into A
        cmpa    audio_poll_bonus     ; Compare A with the saved remaining bonus pickups
        bhs     audio_poll_bonus_saved ; At or above the unsigned limit, go straight to updating the bonus baseline
        lda     #2                   ; Select the cue for this dots transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_poll_bonus_saved
        lda     AUDIO_GAME_BONUS     ; Read the live remaining bonus pickups into A
        sta     audio_poll_bonus     ; Retain A as the saved remaining bonus pickups for the next edge comparison

        lda     AUDIO_GAME_BOX       ; Read the live enemy release-box counter into A
        cmpa    audio_poll_box       ; Compare A with the saved enemy release-box counter
        beq     audio_poll_box_saved ; When equal or zero, go straight to updating the box baseline
        lda     AUDIO_GAME_DEATH     ; Read the live death phase into A
        bne     audio_poll_box_saved ; When different or nonzero, go straight to updating the box baseline
        lda     #4                   ; Select the cue for this bonus transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
        ; Cue 5 anticipates release: the current box count must be 81.
        lda     AUDIO_GAME_BOX       ; Read the live enemy release-box counter into A
        cmpa    #81                  ; Compare A with 81
        bne     audio_poll_box_saved ; When different or nonzero, go straight to updating the box baseline
        lda     AUDIO_GAME_ACTIVE    ; Read the live number of active enemies into A
        cmpa    #4                   ; Compare A with the four-entry limit
        bhs     audio_poll_box_saved ; At or above the unsigned limit, go straight to updating the box baseline
        lda     #5                   ; Select the cue for this bonus transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
; The release counter is tracked independently from the box timer cue.
audio_poll_box_saved
        lda     AUDIO_GAME_BOX       ; Read the live enemy release-box counter into A
        sta     audio_poll_box       ; Retain A as the saved enemy release-box counter for the next edge comparison

        lda     AUDIO_GAME_GATE      ; Read the live gate activity latch into A
        beq     audio_poll_gate_saved ; When equal or zero, go straight to updating the gate baseline
        tst     audio_poll_gate      ; Test the saved gate activity latch for zero
        bne     audio_poll_gate_saved ; When different or nonzero, go straight to updating the gate baseline
        lda     #0                   ; Select the cue for this box transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_poll_gate_saved
        lda     AUDIO_GAME_GATE      ; Read the live gate activity latch into A
        sta     audio_poll_gate      ; Retain A as the saved gate activity latch for the next edge comparison

        lda     AUDIO_GAME_VEG       ; Read the live vegetable state into A
        cmpa    #2                   ; Compare A with 2
        bne     audio_poll_veg_saved ; When different or nonzero, go straight to updating the veg baseline
        lda     audio_poll_veg       ; Read the saved vegetable state into A
        cmpa    #1                   ; Compare A with 1
        bne     audio_poll_veg_saved ; When different or nonzero, go straight to updating the veg baseline
        lda     #1                   ; Select the cue for this gate transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_poll_veg_saved
        lda     AUDIO_GAME_VEG       ; Read the live vegetable state into A
        sta     audio_poll_veg       ; Retain A as the saved vegetable state for the next edge comparison

        lda     AUDIO_GAME_RELEASE   ; Read the live release state into A
        sta     audio_poll_release   ; Retain A as the saved release state for the next edge comparison

        lda     AUDIO_GAME_SPECIAL   ; Read the live special-award flag into A
        bne     audio_poll_special_saved ; When different or nonzero, go straight to updating the special baseline
        tst     audio_poll_special   ; Test the saved special-award flag for zero
        beq     audio_poll_special_saved ; When equal or zero, go straight to updating the special baseline
        lda     #11                  ; Select the cue for this veg transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_poll_special_saved
        lda     AUDIO_GAME_SPECIAL   ; Read the live special-award flag into A
        sta     audio_poll_special   ; Retain A as the saved special-award flag for the next edge comparison

        lda     AUDIO_GAME_EXTRA     ; Read the live extra-life flag into A
        bne     audio_poll_extra_saved ; When different or nonzero, go straight to updating the extra baseline
        tst     audio_poll_extra     ; Test the saved extra-life flag for zero
        beq     audio_poll_extra_saved ; When equal or zero, go straight to updating the extra baseline
        lda     #10                  ; Select the cue for this special transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_poll_extra_saved
        lda     AUDIO_GAME_EXTRA     ; Read the live extra-life flag into A
        sta     audio_poll_extra     ; Retain A as the saved extra-life flag for the next edge comparison

        lda     AUDIO_GAME_STAGE     ; Read the live stage transition flag into A
        bne     audio_poll_stage_pending ; Check for a stage request only while the live flag is set
        bra     audio_poll_stage_saved ; Update the saved stage flag without queuing a cue
; Require the stage latch to rise with both collectible counts exhausted.
audio_poll_stage_pending
        tst     audio_poll_stage     ; Test the saved stage transition flag for zero
        bne     audio_poll_stage_saved ; When different or nonzero, go straight to updating the stage baseline
        lda     AUDIO_GAME_DOTS      ; Read the live remaining ordinary dots into A
        bne     audio_poll_stage_saved ; When different or nonzero, go straight to updating the stage baseline
        lda     AUDIO_GAME_BONUS     ; Read the live remaining bonus pickups into A
        bne     audio_poll_stage_saved ; When different or nonzero, go straight to updating the stage baseline
        lda     #9                   ; Select the cue for this stage transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_poll_stage_saved
        lda     AUDIO_GAME_STAGE     ; Read the live stage transition flag into A
        sta     audio_poll_stage     ; Retain A as the saved stage transition flag for the next edge comparison

        lda     AUDIO_GAME_DEATH     ; Read the live death phase into A
        bne     audio_poll_death_pending ; Evaluate the death edge while the death phase is active
        bra     audio_poll_death_saved ; Update the saved death state without queuing a cue
audio_poll_death_pending
        tst     audio_poll_death     ; Test the saved death phase for zero
        bne     audio_poll_death_saved ; When different or nonzero, go straight to updating the death baseline
        lda     #13                  ; Select the cue for this death transition
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_poll_death_saved
        lda     AUDIO_GAME_DEATH     ; Read the live death phase into A
        sta     audio_poll_death     ; Retain A as the saved death phase for the next edge comparison
        rts

; Publish an output snapshot and then update the semantic drain status.
; === Subroutine ===
; Name: audio_mix_write
; Type: Subroutine
; Category: Audio sequencing
; Summary: Publish output and then refresh semantic music status.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = published music-busy value
; Clobbers: A, B, X, Y, U, CC
; Reads: Active voice state, queues, mix options and backend
; Writes: Mix, output state and AUDIO_MUSIC_PUBLISHED_BUSY
; Side effects: Silent build skips physical output but still publishes status.
; Invariants: Status reflects semantic music work after the publication path.
; Other entry points: None
; === End ===
audio_mix_write
        ifne AUDIO_DRIVER-4
        jsr     audio_mix            ; Select and combine the audible channels
        jsr     audio_hw_publish     ; Hand the mix snapshot to the selected hardware path
        else
        bra     audio_publish_status ; Commit the current music-busy predicate to resident state
        zmb     4               ; retain the common adaptive ABI offsets
        endc
; === Subroutine ===
; Name: audio_publish_status
; Type: Subroutine
; Category: Audio sequencing
; Summary: Copy the current music-busy predicate to resident RAM.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = 0 idle or 1 busy
; Clobbers: A, CC
; Reads: Music queue count and slot zero ID
; Writes: AUDIO_MUSIC_PUBLISHED_BUSY
; Side effects: Makes the foreground result visible outside the audio mapping.
; Invariants: Ordinary effects do not contribute.
; Other entry points: None
; === End ===
audio_publish_status
        jsr     audio_music_busy     ; Return queued-or-active music state in A
        sta     AUDIO_MUSIC_PUBLISHED_BUSY ; Write A to the resident music-busy snapshot
        rts

; === Subroutine ===
; Name: audio_poll_enqueue
; Type: Subroutine
; Category: Audio sequencing
; Summary: Submit a semantic poll cue with no parameter.
; Deep dive: audio-events-and-backends
; Arguments: A = cue ID
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: A and enqueue state
; Writes: Request queues and enqueue scratch
; Side effects: Uses the same routing as a direct foreground enqueue.
; Invariants: B is zero on entry to the dispatcher.
; Other entry points: None
; === End ===
audio_poll_enqueue
        clrb                         ; Supply a zero event parameter
        jsr     audio_enqueue_impl   ; Route the cue ID and parameter in A:B
        rts

; === Variable ===
; Name: audio_poll_dots
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the remaining ordinary dots.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_dots
        fcb     0
; === Variable ===
; Name: audio_poll_bonus
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the remaining bonus pickups.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_bonus
        fcb     0
; === Variable ===
; Name: audio_poll_box
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the enemy release-box counter.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_box
        fcb     0
; === Variable ===
; Name: audio_poll_gate
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the gate activity latch.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_gate
        fcb     0
; === Variable ===
; Name: audio_poll_death
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the death phase.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_death
        fcb     0
; === Variable ===
; Name: audio_poll_veg
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the vegetable state.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_veg
        fcb     0
; === Variable ===
; Name: audio_poll_release
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the release state.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_release
        fcb     0
; === Variable ===
; Name: audio_poll_special
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the special-award flag.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_special
        fcb     0
; === Variable ===
; Name: audio_poll_extra
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the extra-life flag.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_extra
        fcb     0
; === Variable ===
; Name: audio_poll_stage
; Type: Variable
; Category: Audio sequencing
; Summary: Previous audio observation of the stage transition flag.
; Deep dive: audio-events-and-backends
; Reads: Gameplay event poll and adaptive dirty guard
; Writes: Gameplay event poll
; Side effects: None
; Invariants: Valid only while audio_poll_valid is set.
; === End ===
audio_poll_stage
        fcb     0
; === Variable ===
; Name: audio_poll_valid
; Type: Variable
; Category: Audio sequencing
; Summary: Validity of the ten retained gameplay samples.
; Deep dive: audio-events-and-backends
; Reads: Gameplay poll and adaptive dirty guard
; Writes: Audio init, presentation or demo transition and gameplay poll
; Side effects: None
; Invariants: The first live poll after invalidation primes the history without emitting edge cues.
; === End ===
audio_poll_valid
        fcb     0

; === Subroutine ===
; Name: audio_mix
; Type: Subroutine
; Category: Audio sequencing
; Summary: Choose an exclusive voice or sort all active voices and combine audible channels.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Active voice IDs, priorities, policies and MENU_SOUND_MIX
; Writes: Mix buffers, channel count, sort keys and selection scratch
; Side effects: Higher-ranked voices claim channels first.
; Invariants: Equal priorities keep lower slot first; sampled backends admit at most one tone.
; Other entry points: None
; === End ===
audio_mix
        jsr     audio_mix_clear      ; Start with a silent output snapshot
        lda     #$FF                 ; Read $FF into A
        sta     AUDIO_BEST_SLOT      ; Write A to the current candidate position
        clr     AUDIO_BEST_PRI       ; Clear the current priority bound
        clr     AUDIO_WORK_SLOT      ; Clear the slot selector or scan counter
; An occupied exclusive slot bypasses the normal priority merge if its priority wins.
audio_mix_find_exclusive
        lbsr    audio_slot_base      ; Resolve the selected slot into X
        lda     ,x                   ; Read the slot's cue ID into A
        cmpa    #$FF                 ; Compare A with the free-slot marker
        beq     audio_mix_exclusive_next ; When equal or zero, continue the exclusive search without choosing this slot
        lda     2,x                  ; Read the slot's policy bits into A
        bita    #1                   ; Check the policy bit that requests an exclusive mix
        beq     audio_mix_exclusive_next ; When equal or zero, continue the exclusive search without choosing this slot
        lda     1,x                  ; Read the slot's priority into A
        cmpa    AUDIO_BEST_PRI       ; Compare A with the current priority bound
        bls     audio_mix_exclusive_next ; At or below the unsigned limit, continue the exclusive search without choosing this slot
        sta     AUDIO_BEST_PRI       ; Write A to the current priority bound
        lda     AUDIO_WORK_SLOT      ; Read the slot selector or scan counter into A
        sta     AUDIO_BEST_SLOT      ; Write A to the current candidate position
audio_mix_exclusive_next
        inc     AUDIO_WORK_SLOT      ; Increment the slot selector or scan counter
        lda     AUDIO_WORK_SLOT      ; Read the slot selector or scan counter into A
        cmpa    #4                   ; Compare A with the four-entry limit
        blo     audio_mix_find_exclusive ; Below the unsigned limit, inspect the next exclusive candidate
        lda     AUDIO_BEST_SLOT      ; Read the current candidate position into A
        cmpa    #$FF                 ; Compare A with the free-slot marker
        beq     audio_mix_all_slots  ; When equal or zero, build priority keys for ordinary merging
        sta     AUDIO_WORK_SLOT      ; Write A to the slot selector or scan counter
        lbsr    audio_slot_base      ; Resolve the selected slot into X
        lbsr    audio_mix_slot       ; Claim free mix channels from the selected slot
        rts
audio_mix_all_slots
        ; Stable descending priority keys; lower slot wins equal priority.
        ldx     #audio_slot0         ; Point X at audio_slot0
        ldu     #audio_mix_order     ; Point U at the base of the four mixer keys
        lda     #3                   ; Read 3 into A
        sta     audio_mix_priority   ; Write A to the tie-break or sorted read index
; Encode (priority + 1) in the upper bits and reverse slot order in the low two.
audio_mix_key_next
        clra                         ; Make zero the default sort key for an unoccupied slot
        ldb     ,x                   ; Read the slot's cue ID into B
        cmpb    #$FF                 ; Compare B with the free-slot marker
        beq     audio_mix_key_store  ; When equal or zero, commit the current slot key
        lda     1,x                  ; Read the slot's priority into A
        inca                         ; Bias active priority so even priority zero sorts ahead of inactive slots
        lsla                         ; Begin shifting the biased priority above the low slot bits
        lsla                         ; Finish reserving the two low bits for the slot tie-break
        adda    audio_mix_priority   ; Add the reverse slot order to break ties
        cmpx    #audio_slot0         ; Compare X with audio_slot0
        bne     audio_mix_key_store  ; When different or nonzero, commit the current slot key
        ldb     MENU_SOUND_MIX       ; Read the retained mix preference into B
        beq     audio_mix_key_store  ; When equal or zero, commit the current slot key
        lda     #$FF            ; music first, retaining slot 0's low bits
        decb                         ; Test whether the nonzero preference is music first
        beq     audio_mix_key_store  ; When equal or zero, commit the current slot key
        lda     #3              ; after every active SFX, before inactive slots
audio_mix_key_store
        sta     ,u+                  ; Write A to the value at U, advancing the pointer
        leax    AUDIO_SLOT_BYTES,x   ; Advance to the next 28-byte slot record
        dec     audio_mix_priority   ; Decrement the tie-break or sorted read index
        bpl     audio_mix_key_next   ; If N is clear, build the key for the next record
        lda     audio_mix_order+0    ; Read mixer key 0 into A
        cmpa    audio_mix_order+1    ; Compare A with mixer key 1
        bhs     audio_mix_sorted_0   ; Leave this key pair in place if already in descending order
        ldb     audio_mix_order+1    ; Read mixer key 1 into B
        stb     audio_mix_order+0    ; Write B to mixer key 0
        sta     audio_mix_order+1    ; Write A to mixer key 1
; Finish the fixed four-input descending sort with cross-pair comparisons.
audio_mix_sorted_0
        lda     audio_mix_order+2    ; Read mixer key 2 into A
        cmpa    audio_mix_order+3    ; Compare A with mixer key 3
        bhs     audio_mix_sorted_1   ; Leave this key pair in place if already in descending order
        ldb     audio_mix_order+3    ; Read mixer key 3 into B
        stb     audio_mix_order+2    ; Write B to mixer key 2
        sta     audio_mix_order+3    ; Write A to mixer key 3
audio_mix_sorted_1
        lda     audio_mix_order+0    ; Read mixer key 0 into A
        cmpa    audio_mix_order+2    ; Compare A with mixer key 2
        bhs     audio_mix_sorted_2   ; Leave this key pair in place if already in descending order
        ldb     audio_mix_order+2    ; Read mixer key 2 into B
        stb     audio_mix_order+0    ; Write B to mixer key 0
        sta     audio_mix_order+2    ; Write A to mixer key 2
audio_mix_sorted_2
        lda     audio_mix_order+1    ; Read mixer key 1 into A
        cmpa    audio_mix_order+3    ; Compare A with mixer key 3
        bhs     audio_mix_sorted_3   ; Leave this key pair in place if already in descending order
        ldb     audio_mix_order+3    ; Read mixer key 3 into B
        stb     audio_mix_order+1    ; Write B to mixer key 1
        sta     audio_mix_order+3    ; Write A to mixer key 3
audio_mix_sorted_3
        lda     audio_mix_order+1    ; Read mixer key 1 into A
        cmpa    audio_mix_order+2    ; Compare A with mixer key 2
        bhs     audio_mix_sorted_4   ; Leave this key pair in place if already in descending order
        ldb     audio_mix_order+2    ; Read mixer key 2 into B
        stb     audio_mix_order+1    ; Write B to mixer key 1
        sta     audio_mix_order+2    ; Write A to mixer key 2
audio_mix_sorted_4
        clr     audio_mix_priority   ; Clear the tie-break or sorted read index
; Decode the low bits back into a slot index and stop at the first inactive key.
audio_mix_all_next
        ldx     #audio_mix_order     ; Point X at the base of the four mixer keys
        ldb     audio_mix_priority   ; Read the tie-break or sorted read index into B
        lda     b,x                  ; Read the next sorted key from the four-entry list
        beq     audio_mix_all_done   ; When equal or zero, return when active keys are exhausted
        anda    #3                   ; Isolate the two reverse slot-index bits from the key
        eora    #3                   ; Invert both low bits to recover the forward slot index
        sta     AUDIO_WORK_SLOT      ; Write A to the slot selector or scan counter
        lbsr    audio_slot_base      ; Resolve the selected slot into X
        bsr     audio_mix_slot       ; Claim free mix channels from the selected slot
        inc     audio_mix_priority   ; Increment the tie-break or sorted read index
        lda     audio_mix_priority   ; Read the tie-break or sorted read index into A
        cmpa    #4                   ; Compare A with the four-entry limit
        blo     audio_mix_all_next   ; Below the unsigned limit, mix the next sorted slot while keys remain
audio_mix_all_done
        rts

; === Subroutine ===
; Name: audio_mix_clear
; Type: Subroutine
; Category: Audio sequencing
; Summary: Reset mix periods, attenuations, noise and output-channel count.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, CC
; Reads: AUDIO_INSTALLED
; Writes: Mix buffers, channel count and initial hardware shadow
; Side effects: During initialization, fills the shadow with an invalid comparison value.
; Invariants: Attenuation 15 is silent; an installed driver's shadow persists across mixes.
; Other entry points: None
; === End ===
audio_mix_clear
        ldx     #audio_mix_periods   ; Point X at the start of the mixed tone pairs
        ldd     #$0100               ; Prepare stream-order bytes for the initial tone value of one
        std     ,x                   ; Reset the first tone word
        std     2,x                  ; Reset the second tone word
        std     4,x                  ; Reset the third tone word
        ldx     #audio_mix_atten     ; Point X at the first mixed attenuation address
        ldd     #$0F0F               ; Prepare silence for two attenuation bytes at once
        std     ,x                   ; Mute the first two tone channels in one store
        sta     2,x                  ; Mute the third tone channel
        ldx     #audio_mix_noise     ; Point X at the mixed noise record address
        ldd     #$000F               ; Prepare zero noise control and full noise attenuation
        std     ,x                   ; Set noise control to zero with silent attenuation
        clr     AUDIO_MIX_COUNT      ; Clear the number of allocated tone channels
        tst     AUDIO_INSTALLED      ; Test the engine readiness flag for zero
        bne     audio_mix_clear_done ; When different or nonzero, preserve the installed hardware shadow
        ldx     #audio_mix_shadow    ; Point X at the register shadow base
        ldb     #11                  ; Read 11 into B
        lda     #$55                 ; Seed the shadow with a deliberately invalid comparison byte
audio_mix_shadow_init
        sta     ,x+                  ; Write A to the value at X, advancing the pointer
        decb                         ; Count down the register shadow bytes still needing the sentinel
        bne     audio_mix_shadow_init ; Repeat while the byte counter is nonzero
audio_mix_clear_done
        rts

; === Subroutine ===
; Name: audio_mix_slot
; Type: Subroutine
; Category: Audio sequencing
; Summary: Copy the selected slot's audible channels into remaining mix positions.
; Deep dive: audio-events-and-backends
; Arguments: X = voice record
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Slot periods, attenuation, noise and current mix occupancy
; Writes: Output mix, work voice and scratch
; Side effects: May claim the single noise record if it is still silent.
; Invariants: Three tone candidates are considered in slot order.
; Other entry points: None
; === End ===
audio_mix_slot
        tfr     x,y                  ; Keep the slot pointer in Y while X is reused
        clr     AUDIO_WORK_VOICE     ; Clear the channel or ring offset scratch
; Separate source channel from destination position: muted channels never claim a destination.
audio_mix_tone_next
        leau    12,y                 ; Point U at the slot's three tone attenuation bytes
        ldb     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into B
        lda     b,u                  ; Read this source tone's attenuation
        cmpa    #15                  ; Compare A with the silent attenuation threshold
        bhs     audio_mix_tone_skip  ; At or above the unsigned limit, move to the next source channel without allocating output
        lda     AUDIO_MIX_COUNT      ; Read the number of allocated tone channels into A
        ifne AUDIO_SAMPLED
        cmpa    #1                   ; Compare A with 1
        else
        cmpa    #3                   ; Compare A with 3
        endc
        bhs     audio_mix_tone_skip  ; At or above the unsigned limit, move to the next source channel without allocating output
        sta     audio_scratch        ; Write A to the current temporary byte
        lsla                         ; Convert the next output channel index to a word offset
        tfr     a,b                  ; Move the doubled output position to the low byte of D
        clra                         ; Zero-extend the output position before transferring D to U
        tfr     d,u                  ; Keep the doubled destination offset in U for the period store
        leax    6,y                  ; Point X at the slot's first little-endian tone pair
        ldb     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into B
        aslb                         ; Convert the source channel number to a byte offset
        ldd     b,x                  ; Read the source tone pair in its original byte order
        std     audio_mix_periods,u  ; Store the pair into the claimed output tone channel
        ldb     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into B
        leax    12,y                 ; Point X at the source slot's attenuation array
        lda     b,x                  ; Read the source tone's attenuation
        ldx     #audio_mix_atten     ; Point X at the first mixed attenuation address
        ldb     audio_scratch        ; Read the current temporary byte into B
        sta     b,x                  ; Store attenuation at the same destination position as its tone word
        inc     AUDIO_MIX_COUNT      ; Increment the number of allocated tone channels
; After three tone candidates, give this slot a chance to claim the single noise record.
audio_mix_tone_skip
        inc     AUDIO_WORK_VOICE     ; Increment the channel or ring offset scratch
        lda     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into A
        cmpa    #3                   ; Compare A with 3
        blo     audio_mix_tone_next  ; Continue until all three source tone channels have been tested
        lda     16,y                 ; Read the slot's noise attenuation
        cmpa    #15                  ; Compare A with the silent attenuation threshold
        bhs     audio_mix_slot_done  ; At or above the unsigned limit, leave noise unchanged
        ldx     #audio_mix_noise     ; Point X at the mixed noise record address
        lda     1,x                  ; Check whether an earlier slot already filled the noise channel
        cmpa    #15                  ; Compare A with the silent attenuation threshold
        blo     audio_mix_slot_done  ; Below the unsigned limit, leave noise unchanged
        lda     15,y                 ; Fetch the selected slot's noise control byte
        sta     ,x                   ; Claim the output noise control
        lda     16,y                 ; Reload the source noise attenuation
        sta     1,x                  ; Commit the output noise attenuation
audio_mix_slot_done
        rts


; BUG-037 fitted prototype. Boot descriptors at $1800-$187E have retired;
; This unbanked gate preserves PAR5 for presentation and page-$24 name helpers.
; === Subroutine ===
; Name: audio_guard_bytes
; Type: Subroutine
; Category: Audio sequencing
; Summary: Call the transition guard under a temporary audio page mapping.
; Deep dive: audio-events-and-backends
; Arguments: Call the installed unbanked copy
; Returns: A and Z from the transition result
; Clobbers: A, B, X, Y, U, CC
; Reads: PAR5, AUDIO_ACTIVE_PAGE and current phase
; Writes: Temporary PAR5 mapping and any drain-owned audio state
; Side effects: Restores the caller's mapping before testing the result.
; Invariants: Previous PAR5 is saved on the stack across the call.
; Other entry points: None
; === End ===
audio_guard_bytes
        ldb     PAR5                 ; Read the $A000 bank mapping into B
        pshs    b                    ; Preserve B across the call or descriptor multiply
        lda     AUDIO_ACTIVE_PAGE    ; Read the selected backend page into A
        sta     PAR5                 ; Map the physical page in A into the $A000 window
        jsr     audio_transition_guard ; Evaluate whether the current transition needs audio drain
        puls    b                    ; Recover the saved byte without changing the comparison flags
        stb     PAR5                 ; Map the physical page in B into the $A000 window
        tsta                         ; Set Z from the guard result after restoring the mapping
        rts
audio_guard_end
        ifne AUDIO_GUARD_RAM+audio_guard_end-audio_guard_bytes-AUDIO_MUSIC_PUBLISHED_BUSY
        error "Audio completion guard does not fit its unbanked slot"
        endc

; === Subroutine ===
; Name: audio_transition_guard
; Type: Subroutine
; Category: Audio sequencing
; Summary: Hold eligible transitions while their admitted audio still needs service.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = 0 free or 1 held
; Clobbers: A, B, X, Y, U, CC
; Reads: Presentation phase, popup/death/stage state and drain status
; Writes: Tick or adaptive audio state if held
; Side effects: Name-entry mode returns the drain predicate directly.
; Invariants: Live popup animation retains its own service before drain.
; Other entry points: None
; === End ===
audio_transition_guard
        lda     PRES_MODE            ; Read the current presentation phase into A
        cmpa    #8                   ; Compare A with the eight-entry limit
        lbeq    audio_drain_busy     ; Name entry queries both music and effect drain state directly
        tsta                         ; Test whether any other presentation phase owns the frame
        bne     audio_guard_free     ; When different or nonzero, report that this transition may proceed
        tst     <$51             ; popup owns its animation ticks before draining
        bne     audio_guard_free     ; When different or nonzero, report that this transition may proceed
        lda     <$4D                 ; Read the live death phase
        cmpa    #4                   ; Compare A with the four-entry limit
        beq     audio_guard_boundary ; When equal or zero, check whether the boundary still has audio to drain
        tst     <$26                 ; Test whether the live stage transition flag is set
        beq     audio_guard_free     ; When equal or zero, report that this transition may proceed
audio_guard_boundary
        jsr     audio_drain_busy     ; Test for remaining music or effect work
        tsta                         ; Check whether the sequencer still has audio work to drain
        beq     audio_guard_free     ; When equal or zero, report that this transition may proceed
        ifne ADAPTIVE_RENDERING
        clra                         ; Select elapsed service before considering any new admissions
        jsr audio_adaptive_api       ; Perform the adaptive service operation selected in A
        ; Drain owns already queued admissions as well as elapsed notes.
        ; Admit only after aging old voices, before publishing new notes.
        lda #1                       ; Read 1 into A
        jsr audio_adaptive_api       ; Perform the adaptive service operation selected in A
        lda #2                       ; Read 2 into A
        jsr audio_adaptive_api       ; Perform the adaptive service operation selected in A
        else
        jsr audio_tick               ; Run the ordinary fixed-step foreground service
        endc
        lda #1                       ; Read 1 into A
        rts
audio_guard_free
        clra                         ; Return zero status
        rts                          ; Return zero to release the transition
; === Subroutine ===
; Name: audio_music_busy
; Type: Subroutine
; Category: Audio sequencing
; Summary: Report pending or active music without advancing the sequencer.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = 0 idle or 1 busy
; Clobbers: A, CC
; Reads: Music queue count and slot zero ID
; Writes: None
; Side effects: None
; Invariants: Effect slots and pending stop do not qualify as music.
; Other entry points: None
; === End ===
audio_music_busy
        lda     audio_music_count    ; Read the pending music count into A
        bne     audio_busy_yes       ; Report busy immediately when any music request is pending
        lda     audio_slot0          ; Read the active music ID into A
        cmpa    #$FF                 ; Compare A with the free-slot marker
        beq     audio_guard_free     ; When equal or zero, report that this transition may proceed
audio_busy_yes
        lda     #1                   ; Read 1 into A
        rts                          ; Return the occupancy predicate in A

; Eight distinct authored music IDs (6..11,13,14), independent of effect FIFO.
; Append in arrival order and coalesce duplicates. Dispatch later selects by priority.
; === Subroutine ===
; Name: audio_enqueue_route
; Type: Subroutine
; Category: Audio sequencing
; Summary: Route semantic request IDs to their appropriate pending state.
; Deep dive: audio-events-and-backends
; Arguments: A = ID, B = effect parameter
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Active music ID, pending music IDs, effect queue
; Writes: Music or effect queue, deferred stop, request scratch
; Side effects: Coalesces active and pending duplicate music IDs.
; Invariants: Music queue holds at most eight IDs; requests 16 and 17 set the stop flag.
; Other entry points: None
; === End ===
audio_enqueue_route
        cmpa    #16                  ; Compare A with 16
        bhs     audio_system_request ; Route IDs 16 and above to the system-request handler
        cmpa    #6                   ; Compare A with 6
        blo     audio_effect_route   ; Route low-numbered cues to the effect ring
        cmpa    #15                  ; Compare A with the silent attenuation threshold
        beq     audio_effect_route   ; Treat cue 15 as an effect despite its high ID
        cmpa    #12                  ; Compare A with 12
        beq     audio_effect_route   ; Treat the deferred cue 12 as an effect
        cmpa    audio_slot0          ; Compare A with the active music ID
        beq     audio_music_return   ; When equal or zero, return without changing or advancing music
        sta     AUDIO_SAVED_ID       ; Write A to the working cue ID
        ldx     #audio_music_queue   ; Point X at audio_music_queue
        ldb     audio_music_count    ; Read the pending music count into B
        beq     audio_music_append   ; Append directly if no pending IDs can be duplicates
audio_music_duplicate
        cmpa    ,x+                  ; Compare A with the value at X, advancing the pointer
        beq     audio_music_return   ; When equal or zero, return without changing or advancing music
        decb                         ; Count down remaining pending IDs to compare
        bne     audio_music_duplicate ; When different or nonzero, compare the next pending ID
audio_music_append
        ldb     audio_music_count    ; Read the pending music count into B
        cmpb    #8                   ; Compare B with the eight-entry limit
        bhs     audio_music_return   ; At or above the unsigned limit, return without changing or advancing music
        ldx     #audio_music_queue   ; Point X at audio_music_queue
        sta     b,x                  ; Append the music ID at the current end of the queue
        inc     audio_music_count    ; Increment the pending music count
        rts
audio_music_return
        rts
audio_effect_route
        jmp     audio_effect_enqueue ; Pass the effect ID and parameter straight to the ring
audio_system_request
        cmpa    #18                  ; Compare A with 18
        bhs     audio_music_return   ; At or above the unsigned limit, return without changing or advancing music
        lda     #1                   ; Read 1 into A
        sta     audio_stop_pending   ; Write A to the deferred stop flag
        rts
; A channel-stop request cannot truncate music. Reset/init is
; the explicit abort. Ordinary effects are silenced only after music drains.
; === Subroutine ===
; Name: audio_system_finish
; Type: Subroutine
; Category: Audio sequencing
; Summary: Apply a pending effect stop after music has drained.
; Deep dive: audio-events-and-backends
; Arguments: Slot zero and music queue are empty
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Stop flag and effect slot IDs
; Writes: Stop flag, ring indices and occupancy, effect slot IDs
; Side effects: Clears ordinary effects while retaining cue 12.
; Invariants: Caller checks both active music and queued music before entry.
; Other entry points: None
; === End ===
audio_system_finish
        tst     audio_stop_pending   ; Test the deferred stop flag for zero
        beq     audio_music_return   ; When equal or zero, return without changing or advancing music
        clr     audio_stop_pending   ; Clear the deferred stop flag
        clr     AUDIO_Q_COUNT        ; Clear the pending effect count
        clr     AUDIO_Q_HEAD         ; Clear the ring read offset
        clr     AUDIO_Q_TAIL         ; Clear the ring write offset
        ldx     #audio_slot_base_table+2 ; Point X at the first effect slot pointer
        ldb     #3                   ; Read 3 into B
audio_system_clear_effect
        ldy     ,x++                 ; Read the value at X, advancing the pointer into Y
        lda     ,y                   ; Read the slot's cue ID into A
        cmpa    #12                  ; Compare A with 12
        beq     audio_system_next    ; When equal or zero, preserve the exempt slot
        lda     #$FF                 ; Read $FF into A
        sta     ,y                   ; Write A to the slot's cue ID
audio_system_next
        decb                         ; Count down the three effect records
        bne     audio_system_clear_effect ; Repeat while the byte counter is nonzero
        rts

; === Subroutine ===
; Name: audio_music_dispatch
; Type: Subroutine
; Category: Audio sequencing
; Summary: Start the highest-priority pending music cue when slot zero is free.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Slot zero, queued IDs and cue descriptor priorities
; Writes: Music queue, selection scratch and selected voice
; Side effects: Runs deferred stop if no music is waiting.
; Invariants: The earliest request wins equal priority; remaining entries keep order.
; Other entry points: None
; === End ===
audio_music_dispatch
        lda     audio_slot0          ; Read the active music ID into A
        cmpa    #$FF                 ; Compare A with the free-slot marker
        bne     audio_music_return   ; When different or nonzero, return without changing or advancing music
        tst     audio_music_count    ; Test the pending music count for zero
        beq     audio_system_finish  ; When equal or zero, handle deferred stop now that music is empty
        clr     audio_music_best_priority ; Start the winner priority at zero
        clr     audio_music_best_index ; Default to the earliest pending request
        clrb                         ; Begin comparing at the first queued ID
audio_music_find
        ldx     #audio_music_queue   ; Point X at audio_music_queue
        lda     b,x                  ; Load the ID at this pending music index
        pshs    b                    ; Preserve B across the call or descriptor multiply
        ldb     #8                   ; Use the eight-byte descriptor stride
        mul                          ; Multiply cue ID by eight to obtain the descriptor offset in D
        ldx     #gmc_cue_descriptors ; Point X at the backend cue descriptor table
        lda     d,x                  ; Fetch the descriptor's leading packed byte
        anda    #$E0                 ; Isolate the descriptor priority bits
        puls    b                    ; Recover the saved byte without changing the comparison flags
        cmpa    audio_music_best_priority ; Compare the masked priority with the best so far
        bls     audio_music_find_next ; At or below the unsigned limit, retain the earlier priority winner
        sta     audio_music_best_priority ; Update the winning priority only on a strict increase
        stb     audio_music_best_index ; Remember the index associated with the new winner
audio_music_find_next
        incb                         ; Move on to the next pending music ID
        cmpb    audio_music_count    ; Compare B with the pending music count
        blo     audio_music_find     ; Continue while the queue index is below its count
        ldx     #audio_music_queue   ; Point X at audio_music_queue
        ldb     audio_music_best_index ; Get the selected queue position
        lda     b,x                  ; Read the winning cue ID
        sta     AUDIO_SAVED_ID       ; Write A to the working cue ID
        dec     audio_music_count    ; Decrement the pending music count
        abx                          ; Point X at the entry being removed before shifting the tail
audio_music_remove
        cmpb    audio_music_count    ; Compare B with the pending music count
        bhs     audio_music_start    ; At or above the unsigned limit, admit the selected ID after compaction
        lda     1,x                  ; Read the next ID from the remaining suffix
        sta     ,x+                  ; Write A to the value at X, advancing the pointer
        incb                         ; Advance the logical position in parallel with X
        bra     audio_music_remove   ; Repeat until the gap has been closed
audio_music_start
        jmp     audio_admit          ; Apply the selected cue descriptor to a suitable slot

audio_effect_priority
        lda     AUDIO_SAVED_ID       ; Read the working cue ID into A
; === Subroutine ===
; Name: audio_priority_for_id
; Type: Subroutine
; Category: Audio sequencing
; Summary: Return the rank used for a queued effect replacement comparison.
; Deep dive: audio-events-and-backends
; Arguments: A = effect ID
; Returns: A = queue priority
; Clobbers: A, B, Y, CC
; Reads: Cue ID and descriptor table
; Writes: None
; Side effects: None
; Invariants: Gate ID 0 and pellet ID 3 use explicit overrides.
; Other entry points: audio_effect_priority - load the cue ID from AUDIO_SAVED_ID
; === End ===
audio_priority_for_id
        tsta                         ; Test for effect ID zero
        beq     audio_priority_gate  ; Give the gate cue its explicit queue priority
        cmpa    #3                   ; Compare A with 3
        bne     audio_priority_descriptor ; Use the descriptor priority for all other IDs except pellet cue 3
        lda     #1                   ; Read 1 into A
        rts
audio_priority_gate
        lda     #3                   ; Read 3 into A
        rts
audio_priority_descriptor
        ldb     #8                   ; Use the eight-byte descriptor stride
        mul                          ; Multiply cue ID by eight to obtain the descriptor offset in D
        ldy     #gmc_cue_descriptors ; Point Y at the backend cue descriptor table
        lda     d,y                  ; Read the packed priority byte at the indexed descriptor
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        lsra                         ; Shift the packed priority field toward the low bits
        rts

; Full effect FIFO retains higher-priority requests instead of letting
; queued pellets/ticks hide a later gate, release or collectible.
; === Subroutine ===
; Name: audio_effect_full
; Type: Subroutine
; Category: Audio sequencing
; Summary: Retain a stronger arrival by replacing the weakest queued effect in place.
; Deep dive: audio-events-and-backends
; Arguments: AUDIO_SAVED_ID and AUDIO_SAVED_PARAM hold the incoming pair
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Four queued pairs and their queue priorities
; Writes: Comparison scratch, optional queue pair and overflow tally
; Side effects: Saturating overflow is recorded whether the arrival replaces or is discarded.
; Invariants: Queue count and offsets stay fixed; ties do not replace.
; Other entry points: None
; === End ===
audio_effect_full
        lda     AUDIO_SAVED_ID       ; Read the working cue ID into A
        bsr     audio_priority_for_id ; Return the queued effect rank for ID in A
        sta     audio_scratch        ; Write A to the current temporary byte
        lda     #$FF                 ; Read $FF into A
        sta     AUDIO_BEST_PRI       ; Write A to the current priority bound
        lda     #4                   ; Read 4 into A
        sta     AUDIO_WORK_SLOT      ; Write A to the slot selector or scan counter
        ldb     AUDIO_Q_HEAD         ; Read the ring read offset into B
        ldx     #AUDIO_Q_DATA        ; Point X at the effect pair array base
audio_effect_find_low
        stb     AUDIO_WORK_VOICE     ; Write B to the channel or ring offset scratch
        lda     b,x                  ; Read the effect ID at the current ring offset
        bsr     audio_priority_for_id ; Return the queued effect rank for ID in A
        cmpa    AUDIO_BEST_PRI       ; Compare A with the current priority bound
        bhs     audio_effect_find_next ; At or above the unsigned limit, retain the earlier weakest queued request
        sta     AUDIO_BEST_PRI       ; Write A to the current priority bound
        lda     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into A
        sta     AUDIO_BEST_SLOT      ; Write A to the current candidate position
audio_effect_find_next
        ldb     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into B
        addb    #2                   ; Advance by the two bytes occupied by one ring entry
        andb    #7                   ; Wrap the byte offset inside the eight-byte ring
        dec     AUDIO_WORK_SLOT      ; Decrement the slot selector or scan counter
        bne     audio_effect_find_low ; Repeat while the byte counter is nonzero
        lda     audio_scratch        ; Read the current temporary byte into A
        cmpa    AUDIO_BEST_PRI       ; Compare A with the current priority bound
        bls     audio_effect_overflow ; At or below the unsigned limit, record pressure without replacing the candidate
        ldb     AUDIO_BEST_SLOT      ; Read the current candidate position into B
        lda     AUDIO_SAVED_ID       ; Read the working cue ID into A
        sta     b,x                  ; Replace the lowest-ranked pair's cue ID
        incb                         ; Move to the replacement pair's parameter byte
        lda     AUDIO_SAVED_PARAM    ; Read the working cue parameter into A
        sta     b,x                  ; Replace its parameter in the same ring position
audio_effect_overflow
        jmp     audio_enqueue_drop   ; Account for queue pressure or an invalid request

; === Variable ===
; Name: audio_stop_pending
; Type: Variable
; Category: Audio sequencing
; Summary: Deferred stop request considered after the last music cue.
; Deep dive: audio-events-and-backends
; Reads: Music dispatch and adaptive dirty guard
; Writes: Enqueue route, init and deferred stop
; Side effects: None
; Invariants: Cue 12 is exempt when effects are cleared.
; === End ===
audio_stop_pending fcb 0
; === Variable ===
; Name: audio_music_count
; Type: Variable
; Category: Audio sequencing
; Summary: Number of queued distinct music IDs.
; Deep dive: audio-events-and-backends
; Reads: Dispatch, enqueue and busy tests
; Writes: Init, append and dispatch
; Side effects: None
; Invariants: Range is zero through eight.
; === End ===
audio_music_count fcb 0
; === Workspace ===
; Name: audio_music_queue
; Type: Workspace
; Category: Audio sequencing
; Summary: Pending music IDs in arrival order.
; Deep dive: audio-events-and-backends
; Reads: Duplicate scan and dispatch
; Writes: Music enqueue and dispatch compaction
; Side effects: None
; Invariants: Only the prefix of audio_music_count entries is live.
; === End ===
audio_music_queue rmb 8
; === Variable ===
; Name: audio_music_best_priority
; Type: Variable
; Category: Audio sequencing
; Summary: Highest masked descriptor priority found so far in a dispatch scan.
; Deep dive: audio-events-and-backends
; Reads: Music priority scan
; Writes: audio_music_dispatch
; Side effects: None
; Invariants: Starts at zero; equal ranks preserve the earliest candidate.
; === End ===
audio_music_best_priority fcb 0
; === Variable ===
; Name: audio_music_best_index
; Type: Variable
; Category: Audio sequencing
; Summary: Index of the current winning music candidate.
; Deep dive: audio-events-and-backends
; Reads: Music selection and pop
; Writes: audio_music_dispatch
; Side effects: None
; Invariants: Used only while the queue is nonempty.
; === End ===
audio_music_best_index fcb 0
; === Variable ===
; Name: audio_mix_priority
; Type: Variable
; Category: Audio sequencing
; Summary: Reverse slot tie-break during key generation, then sorted-key index.
; Deep dive: audio-events-and-backends
; Reads: audio_mix
; Writes: audio_mix
; Side effects: None
; Invariants: Phase changes after sorting, before reading the keys.
; === End ===
audio_mix_priority fcb 0
; @audit {"id":"audio-mix-order","kind":"scratch","symbol":"audio_mix_order","width":4,"mapping":"physical-page-3D","phases":["foreground"],"owner":"foreground audio mixer","lifetime":"Four keys live from key construction through final mixed slot; no alias with decoder scratch or retained PSG shadow.","initialization":"audio_mix_key_next writes all four keys before sorting","clobbers":"Mixer owns bytes until audio_mix_all_done; callees must preserve keys"}
; === Workspace ===
; Name: audio_mix_order
; Type: Workspace
; Category: Audio sequencing
; Summary: Four sortable keys pairing priority with reverse slot index.
; Deep dive: audio-events-and-backends
; Reads: Mixer sorting network and slot traversal
; Writes: audio_mix key construction and swaps
; Side effects: None
; Invariants: Zero denotes an inactive slot; low two bits encode the reverse index.
; === End ===
audio_mix_order rmb 4


; Name-entry events use the same banked foreground clock as gameplay.
; === Subroutine ===
; Name: audio_poll_name
; Type: Subroutine
; Category: Audio sequencing
; Summary: Admit audio for name edits, END confirmation and the enabled timer tick.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: PRES_MODE, name length, end marker and timer controls
; Writes: Name history and pending requests
; Side effects: Leaving name entry invalidates its history.
; Invariants: Timer tick emits once per negative interval when the gate allows it.
; Other entry points: None
; === End ===
audio_poll_name
        lda     PRES_MODE            ; Read the current presentation phase into A
        cmpa    #8                   ; Compare A with the eight-entry limit
        beq     audio_name_mode      ; Enter the name-specific poll only in name-entry mode
        clr     audio_name_valid     ; Clear the name history validity latch
        rts
audio_name_mode
        tst     audio_name_valid     ; Test the name history validity latch for zero
        bne     audio_name_scan      ; Compare against the retained state if already initialized
        lda     <$CB                 ; Read the live name length into A
        sta     audio_name_length    ; Write A to the retained name length
        clr     audio_name_end       ; Clear the retained END marker
        clr     audio_name_timer     ; Clear the current timer-interval latch
        inc     audio_name_valid     ; Increment the name history validity latch
; Length, confirmation, and timer latches are independent event sources for name entry.
audio_name_scan
        lda     <$CB                 ; Read the live name length into A
        cmpa    audio_name_length    ; Compare A with the retained name length
        beq     audio_name_length_done ; Skip the length cue when the current length did not change
        sta     audio_name_length    ; Write A to the retained name length
        blo     audio_name_clear     ; Select the deletion cue if the new name is shorter
        lda     #2                   ; Read 2 into A
        bra     audio_name_emit_length ; Emit the insertion cue for a longer name
audio_name_clear
        lda     #9                   ; Read 9 into A
audio_name_emit_length
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_name_length_done
        lda     <$E2                 ; Read the live END marker into A
        cmpa    audio_name_end       ; Compare A with the retained END marker
        beq     audio_name_end_done  ; Skip confirmation handling when the marker did not change
        sta     audio_name_end       ; Write A to the retained END marker
        cmpa    #1                   ; Compare A with 1
        bne     audio_name_end_done  ; Emit confirmation only for a transition to one
        lda     #8                   ; Read 8 into A
        jsr     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_name_end_done
        lda     <$E1                 ; Read the live signed timer byte into A
        bpl     audio_name_timer_reset ; If N is clear, rearm the one-cue timer latch
        tst     <$91                 ; Test the timer-audio suppression flag for zero
        bne     audio_name_done      ; When different or nonzero, leave the current timer interval alone
        tst     audio_name_timer     ; Test the current timer-interval latch for zero
        bne     audio_name_done      ; When different or nonzero, leave the current timer interval alone
        inc     audio_name_timer     ; Increment the current timer-interval latch
        lda     #4                   ; Read 4 into A
        jmp     audio_poll_enqueue   ; Queue the event in A with a zero parameter
audio_name_timer_reset
        clr     audio_name_timer     ; Clear the current timer-interval latch
audio_name_done
        rts
; Name exit drains admitted action/tick effects as well as music.
; Flags freeze controls during this drain; timer expiry uses flag2, END flag1.
; === Subroutine ===
; Name: audio_drain_busy
; Type: Subroutine
; Category: Audio sequencing
; Summary: Report whether music or ordinary queued or active effects still need service.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = 0 idle or 1 busy
; Clobbers: A, B, X, Y, CC
; Reads: Music status, effect ring count and IDs in slots 1 through 3
; Writes: None
; Side effects: None
; Invariants: Checks occupancy without advancing any cue.
; Other entry points: None
; === End ===
audio_drain_busy
        jsr     audio_music_busy     ; Return queued-or-active music state in A
        tsta                         ; Inspect the boolean returned by the music check
        bne     audio_drain_busy_done ; Return immediately when music already blocks the drain
        lda     AUDIO_Q_COUNT        ; Read the pending effect count into A
        bne     audio_drain_busy_yes ; When different or nonzero, report an outstanding cue
        ldx     #audio_slot_base_table+2 ; Point X at the first effect slot pointer
        ldb     #3                   ; Read 3 into B
; Once both queues are empty, any occupied effect slot still delays name exit.
audio_drain_busy_slot
        ldy     ,x++                 ; Read the value at X, advancing the pointer into Y
        lda     ,y                   ; Read the slot's cue ID into A
        cmpa    #$FF                 ; Compare A with the free-slot marker
        bne     audio_drain_busy_yes ; When different or nonzero, report an outstanding cue
        decb                         ; Count down the effect slots remaining in the scan
        bne     audio_drain_busy_slot ; Repeat while the byte counter is nonzero
        clra                         ; Return zero status
        rts
audio_drain_busy_yes
        lda     #1                   ; Read 1 into A
audio_drain_busy_done
        rts                          ; Return the occupancy predicate in A
; === Variable ===
; Name: audio_name_valid
; Type: Variable
; Category: Audio sequencing
; Summary: Whether the name-entry history has been primed for this phase.
; Deep dive: audio-events-and-backends
; Reads: audio_poll_name
; Writes: Init and name poll
; Side effects: None
; Invariants: Leaving name mode clears validity.
; === End ===
audio_name_valid fcb 0
; === Variable ===
; Name: audio_name_length
; Type: Variable
; Category: Audio sequencing
; Summary: Previous name length for append versus delete edges.
; Deep dive: audio-events-and-backends
; Reads: audio_poll_name
; Writes: Name poll baseline and scan
; Side effects: None
; Invariants: Updated before the matching effect is queued.
; === End ===
audio_name_length fcb 0
; === Variable ===
; Name: audio_name_end
; Type: Variable
; Category: Audio sequencing
; Summary: Previous END marker for confirmation cue edges.
; Deep dive: audio-events-and-backends
; Reads: audio_poll_name
; Writes: Name poll baseline and scan
; Side effects: None
; Invariants: The confirmation request uses a transition to one.
; === End ===
audio_name_end fcb 0
; === Variable ===
; Name: audio_name_timer
; Type: Variable
; Category: Audio sequencing
; Summary: Latch that allows one timer cue per eligible negative interval.
; Deep dive: audio-events-and-backends
; Reads: audio_poll_name
; Writes: Name poll baseline and scan
; Side effects: None
; Invariants: A nonnegative timer sample clears the latch.
; === End ===
audio_name_timer fcb 0

; === Table ===
; Name: audio_slot_base_table
; Type: Table
; Category: Audio sequencing
; Summary: Four absolute pointers to the mutable voice records.
; Deep dive: audio-events-and-backends
; Reads: Slot lookup, drain and deferred-stop scans
; Writes: None
; Side effects: None
; Invariants: Entries are words ordered by physical slot index.
; === End ===
audio_slot_base_table
        fdb     audio_slot0,audio_slot1,audio_slot2,audio_slot3

; @audit {"id":"audio-slot-zero","kind":"scratch","symbol":"audio_slot0","width":28,"mapping":"physical-page-3D","phases":["foreground"],"owner":"audio foreground service","initialization":"audio_init_impl and audio_mix_shadow_init","lifetime":"Retained between audio ticks; fields 0..16 hold voice state, bytes 17..27 hold PSG shadows.","clobbers":"Slot reset must preserve the shadow padding contract.","alias_group":"slot-zero-padding","alias_reason":"PSG shadow bytes intentionally occupy only slot-zero padding at offsets 17..27; active cue fields occupy offsets 0..16."}
; === Workspace ===
; Name: audio_slot0
; Type: Workspace
; Category: Audio sequencing
; Summary: Voice record reserved for music.
; Deep dive: audio-events-and-backends
; Reads: Sequencer and mixer
; Writes: Init, admission, decoder and stop handling
; Side effects: None
; Invariants: ID $FF means free. Offsets 0 through 16 hold cue, wait, cursor and channels. Offsets 17 through 27 also hold the register shadow.
; === End ===
audio_slot0
        rmb     AUDIO_SLOT_BYTES
; === Workspace ===
; Name: audio_slot1
; Type: Workspace
; Category: Audio sequencing
; Summary: Voice record reserved for effect 1.
; Deep dive: audio-events-and-backends
; Reads: Sequencer and mixer
; Writes: Init, admission, decoder and stop handling
; Side effects: None
; Invariants: ID $FF means free. Offsets 0 through 16 hold cue, wait, cursor and channels.
; === End ===
audio_slot1
        rmb     AUDIO_SLOT_BYTES
; === Workspace ===
; Name: audio_slot2
; Type: Workspace
; Category: Audio sequencing
; Summary: Voice record reserved for effect 2.
; Deep dive: audio-events-and-backends
; Reads: Sequencer and mixer
; Writes: Init, admission, decoder and stop handling
; Side effects: None
; Invariants: ID $FF means free. Offsets 0 through 16 hold cue, wait, cursor and channels.
; === End ===
audio_slot2
        rmb     AUDIO_SLOT_BYTES
; === Workspace ===
; Name: audio_slot3
; Type: Workspace
; Category: Audio sequencing
; Summary: Voice record reserved for effect 3.
; Deep dive: audio-events-and-backends
; Reads: Sequencer and mixer
; Writes: Init, admission, decoder and stop handling
; Side effects: None
; Invariants: ID $FF means free. Offsets 0 through 16 hold cue, wait, cursor and channels.
; === End ===
audio_slot3
        rmb     AUDIO_SLOT_BYTES

; === Workspace ===
; Name: audio_mix_periods
; Type: Workspace
; Category: Audio sequencing
; Summary: Three little-endian mixed tone words in output channel order.
; Deep dive: audio-events-and-backends
; Reads: Chip publishers and sampled step conversion
; Writes: Mix clear and slot mixer
; Side effects: None
; Invariants: Sampled output consumes only the first pair.
; === End ===
audio_mix_periods
        rmb     6
; === Workspace ===
; Name: audio_mix_atten
; Type: Workspace
; Category: Audio sequencing
; Summary: Three attenuation bytes corresponding to the mixed tone pairs.
; Deep dive: audio-events-and-backends
; Reads: Backend output publishers
; Writes: Mix clear and slot mixer
; Side effects: None
; Invariants: 15 means silent, zero means loudest.
; === End ===
audio_mix_atten
        rmb     3
; === Workspace ===
; Name: audio_mix_noise
; Type: Workspace
; Category: Audio sequencing
; Summary: Mixed noise control followed by attenuation.
; Deep dive: audio-events-and-backends
; Reads: Chip publishers
; Writes: Mix clear and slot mixer
; Side effects: None
; Invariants: Only the first audible candidate claims the record.
; === End ===
audio_mix_noise
        rmb     2
; @audit {"id":"audio-scratch","kind":"scratch","symbol":"audio_scratch","width":2,"mapping":"physical-page-3D","phases":["foreground"],"owner":"audio foreground service","lifetime":"Temporary bytes reused by sequential decode/mix/PSG routines; no interleaved caller may retain them.","initialization":"Each consuming routine writes its required bytes before reading","clobbers":"Caller must not retain contents across the named owner operation."}
; === Workspace ===
; Name: audio_scratch
; Type: Workspace
; Category: Audio sequencing
; Summary: Two transient bytes reused by decoder, effect replacement, mixer and GMC publisher.
; Deep dive: audio-events-and-backends
; Reads: Foreground audio owners
; Writes: Each consuming path initializes its own bytes
; Side effects: None
; Invariants: No nested operation may retain values across an owner change.
; === End ===
audio_scratch
        rmb     2

; Eleven output shadows reuse the padding in the first 28-byte slot record:
; GMC uses three shadow bytes per tone plus two for noise. AY indexes by register number.
; @audit {"id":"audio-shadow","kind":"scratch","symbol":"audio_mix_shadow","width":11,"mapping":"physical-page-3D","phases":["foreground"],"owner":"audio foreground service","initialization":"audio_init_impl and audio_mix_shadow_init","lifetime":"Retained between audio ticks; fields 0..16 hold voice state, bytes 17..27 hold PSG shadows.","clobbers":"Slot reset must preserve the shadow padding contract.","alias_group":"slot-zero-padding","alias_reason":"PSG shadow bytes intentionally occupy only slot-zero padding at offsets 17..27; active cue fields occupy offsets 0..16."}
; === Workspace ===
; Name: audio_mix_shadow
; Type: Workspace
; Category: Audio sequencing
; Summary: Eleven retained output register shadows inside slot zero padding.
; Deep dive: audio-events-and-backends
; Reads: Chip publication routines
; Writes: Mix init and successful register writes
; Side effects: None
; Invariants: Aliases offsets 17 through 27 only; voice fields stop at offset 16.
; === End ===
audio_mix_shadow equ audio_slot0+17

        ifne ADAPTIVE_RENDERING
        include "adaptive_audio_service.s"
        endc

        ifeq AUDIO_DRIVER
; The GMC and right joystick share the analog selector controls. Gameplay
; sampling leaves the analog master disabled; select the GMC before semantic
; polling so the break-before-make window remains bounded to input acquisition.
; === Subroutine ===
; Name: audio_select_gmc
; Type: Subroutine
; Category: Audio sequencing
; Summary: Route the shared analog selector to the Game Master Cartridge sound path.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, CC
; Reads: None
; Writes: PIA1_CRA, PIA1_CRB and PIA2_CRB
; Side effects: Reconnects cartridge audio after joystick acquisition.
; Invariants: PIA control writes choose the analog path and enable it.
; Other entry points: None
; === End ===
audio_select_gmc
        lda     #$34                 ; Prepare the first control value for the cartridge analog route
        sta     PIA1_CRA             ; Write A to the first analog selector line
        lda     #$3C                 ; Prepare the second selector and analog enable value
        sta     PIA1_CRB             ; Write A to the second analog selector line
        sta     PIA2_CRB             ; Write A to the analog sound enable control
        rts

; The stream stores each 10-bit period little-endian. Repack it into the
; SN76489 latch nibble and bits-4..9 continuation byte used by the proven
; keyboard cue tester. Keep the physical-channel loop in direct-page state;
; LDD owns B and must never also own the loop counter.
; === Subroutine ===
; Name: audio_driver_init
; Type: Subroutine
; Category: GMC output
; Summary: Initialize GMC output by falling through to the shared mute path.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Install flag and GMC shadow
; Writes: Mix and GMC output registers
; Side effects: Selects cartridge audio and sends a muted mix.
; Invariants: Shares its address with audio_driver_mute.
; Other entry points: audio_driver_mute - same address; clear and publish silence
; === End ===
audio_driver_init
; === Subroutine ===
; Name: audio_driver_mute
; Type: Subroutine
; Category: GMC output
; Summary: Publish a cleared mix to the GMC chip.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Install flag and GMC shadow
; Writes: Mix and GMC output registers
; Side effects: Sends silence through the normal publication path.
; Invariants: Sequencer queues and voice records survive.
; Other entry points: None
; === End ===
audio_driver_mute
        jsr     audio_mix_clear      ; Start with a silent output snapshot
; === Subroutine ===
; Name: audio_hw_publish
; Type: Subroutine
; Category: GMC output
; Summary: Repack the mix as SN76489 register writes.
; Deep dive: audio-events-and-backends
; Arguments: Active backend mapped
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Three mixed tone pairs, attenuation, noise and GMC shadow
; Writes: PSG ports, shadow, work voice and scratch
; Side effects: Enables cartridge select during writes and restores normal INIT0 afterwards.
; Invariants: Each tone latch is always issued before possible continuation data.
; Other entry points: None
; === End ===
audio_hw_publish
        lda     #$6C                 ; Enable the cartridge-select window while keeping normal mapping
        sta     GIME_INIT0           ; Open SCS for the cartridge write transaction
        jsr     audio_select_gmc     ; Route cartridge audio through the analog selector
        ldx     #audio_mix_periods   ; Point X at the start of the mixed tone pairs
        ldy     #audio_mix_atten     ; Point Y at the first mixed attenuation address
        ldu     #audio_mix_shadow    ; Point U at the register shadow base
        clr     AUDIO_WORK_VOICE     ; Clear the channel or ring offset scratch
; Read the stream word as two bytes. A holds the low byte and B the high byte.
audio_write_tone
        ldd     ,x++                 ; Read the value at X, advancing the pointer into D
        sta     audio_scratch+1      ; Write A to the second temporary byte
        lda     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into A
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        adda    #$80                 ; Add the PSG tone latch tag above the shifted channel index
        sta     audio_scratch        ; Write A to the current temporary byte
        lda     audio_scratch+1      ; Read the second temporary byte into A
        anda    #$0F                 ; Isolate the low four bits of the current period
        ora     audio_scratch        ; Combine the first period nibble with the channel-select latch
        ; Always select this tone register before a possible data-only write.
        sta     ,u                   ; Record the tone latch command in the channel's shadow triplet
        bsr     audio_write          ; Send A to the PSG and honor its write interval
; Shift the high period byte left four and the low byte right four. Merge the results into the six-bit continuation.
audio_write_tone_latch_done
        lslb
        lslb
        lslb
        lslb
        stb     audio_scratch        ; Write B to the current temporary byte
        lda     audio_scratch+1      ; Read the second temporary byte into A
        lsra
        lsra
        lsra
        lsra
        ora     audio_scratch        ; Combine the two shifted portions of the period
        anda    #$3F                 ; Limit the continuation byte to the six data bits
        cmpa    1,u                  ; Compare with this channel's last continuation byte
        beq     audio_write_tone_data_done ; When equal or zero, skip the unchanged continuation byte
        sta     1,u                  ; Remember the new continuation byte before sending it
        bsr     audio_write          ; Send A to the PSG and honor its write interval
; Build the attenuation latch for the same physical channel and suppress duplicates.
audio_write_tone_data_done
        lda     ,y+                  ; Read the value at Y, advancing the pointer into A
        sta     audio_scratch+1      ; Write A to the second temporary byte
        lda     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into A
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        lsla                         ; Move the physical channel index toward PSG latch bits 6 and 5
        adda    #$90                 ; Add the PSG volume latch tag to the shifted channel index
        ora     audio_scratch+1      ; Insert the four-bit attenuation into the volume latch
        cmpa    2,u                  ; Compare with the channel's previous volume command
        beq     audio_write_tone_atten_done ; When equal or zero, skip the unchanged volume byte
        sta     2,u                  ; Record the new volume command before sending it
        bsr     audio_write          ; Send A to the PSG and honor its write interval
audio_write_tone_atten_done
        leau    3,u                  ; Advance to the next channel's three shadow bytes
        inc     AUDIO_WORK_VOICE     ; Increment the channel or ring offset scratch
        lda     AUDIO_WORK_VOICE     ; Read the channel or ring offset scratch into A
        cmpa    #3                   ; Compare A with 3
        blo     audio_write_tone     ; Publish all three tone channels before handling noise
        ldx     #audio_mix_noise     ; Point X at the mixed noise record address
        lda     ,x                   ; Fetch the mixed noise mode bits
        ora     #$E0                 ; Construct the PSG noise control latch
        cmpa    ,u                   ; Compare the new noise control command against its shadow
        beq     audio_write_noise_control_done ; When equal or zero, skip the unchanged noise control byte
        sta     ,u                   ; Remember the new noise control command
        bsr     audio_write          ; Send A to the PSG and honor its write interval
audio_write_noise_control_done
        lda     1,x                  ; Fetch the mixed noise attenuation
        ora     #$F0                 ; Construct the PSG noise attenuation latch
        cmpa    1,u                  ; Compare with the previous noise volume command
        beq     audio_write_noise_atten_done ; When equal or zero, skip the unchanged noise attenuation
        sta     1,u                  ; Remember the updated noise volume before placing it on the bus
        bsr     audio_write          ; Send A to the PSG and honor its write interval
audio_write_noise_atten_done
audio_mix_write_done
        lda     #$68                 ; Select the normal GIME configuration with cartridge select off
        sta     GIME_INIT0           ; Return GIME routing to the normal foreground configuration
        rts

; XRoar's GMC SN76489 accepts a write only after 32 reference-clock cycles.
; Four NOPs plus BSR/RTS overhead preserve the tester-proven minimum spacing.
; === Subroutine ===
; Name: audio_write
; Type: Subroutine
; Category: GMC output
; Summary: Write one byte to the SN76489 with the established inter-write delay.
; Deep dive: audio-events-and-backends
; Arguments: A = encoded PSG byte; cartridge select enabled
; Returns: None
; Clobbers: CC
; Reads: A
; Writes: SND_DATA
; Side effects: NOPs and caller overhead provide the tested write spacing.
; Invariants: A and B remain available to the caller.
; Other entry points: None
; === End ===
audio_write
        sta     SND_DATA             ; Write the encoded latch or data byte to the PSG
        nop                          ; Contribute two CPU cycles to the PSG write interval
        nop                          ; Contribute two CPU cycles to the PSG write interval
        nop                          ; Contribute two CPU cycles to the PSG write interval
        nop                          ; Contribute two CPU cycles to the PSG write interval
        rts
        else
        ifne AUDIO_SAMPLED
        include "audio_hw_sampled.inc"
        else
        ifeq AUDIO_DRIVER-4
; === Subroutine ===
; Name: audio_driver_init
; Type: Subroutine
; Category: Silent output
; Summary: Enter the silent backend's shared return.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Shares one address with mute and publication.
; Other entry points: audio_driver_mute - same address; no hardware operation
;   audio_hw_publish - same address; no hardware operation
; === End ===
audio_driver_init
; === Subroutine ===
; Name: audio_driver_mute
; Type: Subroutine
; Category: Silent output
; Summary: Return through the silent backend's shared vector.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: The silent backend has no hardware output to mute.
; Other entry points: audio_hw_publish - same address; return immediately
; === End ===
audio_driver_mute
; === Subroutine ===
; Name: audio_hw_publish
; Type: Subroutine
; Category: Silent output
; Summary: Return without issuing hardware writes in the silent build.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Semantic status is published separately by audio_mix_write.
; Other entry points: None
; === End ===
audio_hw_publish
        rts
        else
        include "audio_hw_ay.inc"
        endc
        endc
        endc
        include "audio_cues.inc"

        end
