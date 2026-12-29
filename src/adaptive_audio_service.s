; Included at end of banked audio runtime. Foreground only; active game/demo.
; A=0 elapsed existing notes; 1 semantic admission; 2 audible publication;
; 3 rebase after static work/phase entry. Newly decoded notes are admitted
; now, never through elapsed time before they were decoded/published.
; === Subroutine ===
; Name: audio_adaptive_api
; Type: Subroutine
; Category: adaptive-audio
; Summary: Dispatch one adaptive foreground audio operation by phase.
; Deep dive: audio-events-and-backends
; Arguments: A = 0 elapsed, 1 admit, 2 publish, or 3 rebase
; Returns: A = 0 for valid operation, 1 for unknown operation
; Clobbers: A, B, X, Y, U, CC
; Reads: Raw clock, semantic inputs, voice state and selected operation
; Writes: Operation-specific clock, queue, voice or output state
; Side effects: Publication is an explicit operation independent of elapsed service.
; Invariants: Newly admitted voices never age over elapsed time preceding their admission.
; Other entry points: None
; === End ===
audio_adaptive_api
        tsta                         ; Set Z from the adaptive operation selector
        beq aas_elapsed              ; Dispatch zero to elapsed-note service
        cmpa #1                      ; Test for foreground semantic admission
        lbeq aas_admit               ; Dispatch one to the admission phase
        cmpa #2                      ; Test for an explicit output publication
        lbeq aas_output              ; Dispatch two to hardware publication
        cmpa #3                      ; Test for a new clock anchor
        beq aas_rebase               ; Dispatch three to phase rebase
        lda #1                       ; Return a nonzero status for an unknown operation
        rts                          ; Leave the sequencer untouched
; === Subroutine ===
; Name: aas_clock
; Type: Subroutine
; Category: adaptive-audio
; Summary: Read the raw vertical-blank count atomically against the normal interrupt.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: D = 16-bit raw count
; Clobbers: A, B
; Reads: Raw counter at $0002
; Writes: None
; Side effects: Masks IRQ for the read, then restores caller CC.
; Invariants: The raw counter is read as one coherent snapshot.
; Other entry points: None
; === End ===
aas_clock
        pshs cc                      ; Save the caller condition codes and interrupt mask
        orcc #$10                    ; Mask normal IRQ while reading the shared clock
        ldd $0002                    ; Read the raw vertical-blank counter into D
        puls cc,pc                   ; Restore caller condition codes and return
; === Subroutine ===
; Name: aas_rebase
; Type: Subroutine
; Category: adaptive-audio
; Summary: Anchor elapsed service to the current raw clock and clear lateness.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = 0
; Clobbers: A, B, CC
; Reads: Raw vertical-blank counter
; Writes: audio_adaptive_last and audio_adaptive_late
; Side effects: Drops the elapsed interval before this phase entry.
; Invariants: Voice dwell counters retain their current values.
; Other entry points: None
; === End ===
aas_rebase
        bsr aas_clock                ; Read a coherent raw clock word in D
        std audio_adaptive_last      ; Write D to the last raw clock sample
        clr audio_adaptive_late      ; Clear the sticky late-service marker
        clra                         ; Return zero status
        rts
; Compute elapsed time modulo the clock width and commit the new anchor before walking slots.
; === Subroutine ===
; Name: aas_elapsed
; Type: Subroutine
; Category: adaptive-audio
; Summary: Apply elapsed raw ticks to voice dwells with at most one stream boundary per slot.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = 0
; Clobbers: A, B, X, Y, U, CC
; Reads: Raw count, last count, music slot and occupied voice waits
; Writes: Last count, delta, lateness and eligible voice fields
; Side effects: Records an overdue boundary instead of consuming later dwells.
; Invariants: 16-bit subtraction is modulo the clock width; cue 12 waits behind active music.
; Other entry points: None
; === End ===
aas_elapsed
        bsr aas_clock                ; Read the raw clock as one word in D
        pshs d                       ; Keep the new anchor while calculating the difference
        subd audio_adaptive_last     ; Subtract the previous anchor modulo 65536
        std audio_adaptive_delta     ; Retain the elapsed amount for all four voices
        puls d                       ; Recover the newly sampled raw clock
        std audio_adaptive_last      ; Commit the anchor even if no tick elapsed
        ldd audio_adaptive_delta     ; Test the entire 16-bit elapsed count for zero
        lbeq aas_ok                  ; Skip the slot scan when there is no elapsed work
        clr AUDIO_WORK_SLOT          ; Start scanning with the dedicated music slot
aas_elapsed_slot
        jsr audio_slot_base          ; Resolve the selected slot into X
        lda ,x                       ; Read the slot's cue ID into A
        cmpa #$FF                    ; Compare A with the free-slot marker
        beq aas_elapsed_next         ; When equal or zero, move to the next slot without aging this one further
        cmpa #12                     ; Compare A with 12
        bne aas_elapsed_wait         ; Age ordinary cues without testing the music slot
        lda audio_slot0              ; Read the active music ID into A
        cmpa #$FF                    ; Compare A with the free-slot marker
        bne aas_elapsed_next         ; When different or nonzero, move to the next slot without aging this one further
; With a nonzero high byte, the elapsed count necessarily meets or exceeds a byte-sized wait.
aas_elapsed_wait
        ldd audio_adaptive_delta     ; Read the full elapsed count
        tsta                         ; Check its high byte before comparing a byte-sized wait
        bne aas_elapsed_due          ; A nonzero high byte always crosses the boundary
        cmpb 3,x                     ; Compare elapsed low byte against this voice's remaining dwell
        bhs aas_elapsed_due          ; Equality or overshoot reaches the next boundary
        negb                         ; Negate elapsed ticks to form the subtraction term
        addb 3,x                     ; Subtract from the existing dwell via byte addition
        stb 3,x                      ; Keep the shortened positive dwell
        bra aas_elapsed_next         ; Leave this voice's cursor untouched
aas_elapsed_due
        ; At most one note boundary per voice per audible publication.
        ; Its encoded dwell starts now. Record late delivery instead of
        ; silently expiring later important notes in the unserviced interval.
        clra                         ; Clear the upper byte for a word comparison
        ldb 3,x                      ; Zero-extend the remaining wait into D
        cmpd audio_adaptive_delta    ; Compare this wait to the entire elapsed interval
        beq aas_due_on_time          ; Treat exact equality as on time
        lda #1                       ; Prepare the sticky missed-boundary indication
        sta audio_adaptive_late      ; Record the lateness until explicit rebase
aas_due_on_time
        clr 3,x                      ; Clear the expired dwell
        jsr audio_advance_slot       ; Decode one boundary with a fresh wait starting now
aas_elapsed_next
        inc AUDIO_WORK_SLOT          ; Increment the slot selector or scan counter
        lda AUDIO_WORK_SLOT          ; Read the slot selector or scan counter into A
        cmpa #4                      ; Compare A with the four-entry limit
        blo aas_elapsed_slot         ; Continue through all four slots
        bra aas_ok                   ; Return success
; === Subroutine ===
; Name: aas_admit
; Type: Subroutine
; Category: adaptive-audio
; Summary: Poll changed gameplay semantics without aging any active voice.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = 0
; Clobbers: A, B, X, Y, U, CC
; Reads: Life marker, presentation mode, gameplay snapshot and pending requests
; Writes: Poll history, queues and newly primed voice fields
; Side effects: Demo path invalidates live poll history.
; Invariants: Existing nonzero dwell counters are skipped by priming.
; Other entry points: None
; === End ===
aas_admit
        ; Reuse the previous-state byte for live new-life maze entry.
        lda $00A0                    ; Read the live life-entry marker into A
        ldb AUDIO_LAST_MODE          ; Read the previous life-entry marker into B
        sta AUDIO_LAST_MODE          ; Write A to the previous life-entry marker
        cmpb #2                      ; Compare B with 2
        beq aas_poll                 ; Skip a repeated observation of the new-life state
        cmpa #2                      ; Compare A with 2
        bne aas_poll                 ; Require a new observation of the life-entry marker
        tst PRES_MODE                ; Test the current presentation phase for zero
        bne aas_poll                 ; Skip live maze-entry music while presentation or demo owns the phase
        lda #6                       ; Select cue 6 for new-life maze entry
        clrb                         ; Supply a zero event parameter
        jsr audio_enqueue_impl       ; Route the cue ID and parameter in A:B
aas_poll
        tst PRES_MODE                ; Check whether live gameplay owns semantic polling
        bne aas_demo                 ; Demo skips live gameplay admission
        jsr aas_dirty                ; Check the cached snapshot and pending work
        bcc aas_ok                   ; Return when carry says no work is pending
        jsr audio_poll_gameplay      ; Poll gameplay and update the semantic snapshot
        jsr audio_process_queue      ; Admit pending effects
        jsr audio_music_dispatch     ; Dispatch pending music to slot zero if available
        bra aas_prime                ; Decode newly admitted voices before returning
aas_demo
        clr audio_poll_valid         ; Clear gameplay history validity
        bra aas_ok                   ; Return success
; === Subroutine ===
; Name: aas_output
; Type: Subroutine
; Category: adaptive-audio
; Summary: Prime zero-wait voices and publish the backend snapshot.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: A = 0
; Clobbers: A, B, X, Y, U, CC
; Reads: Current voice and mix state
; Writes: Voice fields, output state and published music status
; Side effects: May decode a pending first dwell before mixing.
; Invariants: No elapsed time is subtracted in this entry path.
; Other entry points: None
; === End ===
aas_output
        jsr aas_prime                ; Decode occupied zero-wait slots without aging active waits
        jsr audio_mix_write          ; Publish a mix and update semantic busy state
aas_ok
        clra                         ; Return zero status
        rts                          ; Return the common success status
; === Subroutine ===
; Name: aas_prime
; Type: Subroutine
; Category: adaptive-audio
; Summary: Decode occupied zero-wait voice records to their next dwell or end.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Active IDs and waits in four slots
; Writes: Selected voice fields and decoder scratch
; Side effects: Cue 12 stays deferred while music occupies slot zero.
; Invariants: Existing nonzero waits remain intact.
; Other entry points: None
; === End ===
aas_prime
        clr AUDIO_WORK_SLOT          ; Clear the slot selector or scan counter
; Apply the cue 12 deferral in both the elapsed scan and the zero-wait scan.
aas_prime_slot
        jsr audio_slot_base          ; Resolve the selected slot into X
        lda ,x                       ; Read the slot's cue ID into A
        cmpa #$FF                    ; Compare A with the free-slot marker
        beq aas_prime_next           ; When equal or zero, move to the next slot without decoding this one
        cmpa #12                     ; Compare A with 12
        bne aas_prime_wait           ; Check the wait immediately for cues other than the deferred cue
        lda audio_slot0              ; Read the active music ID into A
        cmpa #$FF                    ; Compare A with the free-slot marker
        bne aas_prime_next           ; When different or nonzero, move to the next slot without decoding this one
aas_prime_wait
        tst 3,x                      ; Test the slot's remaining dwell for zero
        bne aas_prime_next           ; When different or nonzero, move to the next slot without decoding this one
        jsr audio_advance_slot       ; Decode this slot up to its next wait or end
aas_prime_next
        inc AUDIO_WORK_SLOT          ; Increment the slot selector or scan counter
        lda AUDIO_WORK_SLOT          ; Read the slot selector or scan counter into A
        cmpa #4                      ; Compare A with the four-entry limit
        blo aas_prime_slot           ; Continue through all four slots
        rts
; Exact-change guard for the existing ten semantic poll fields. Queue and
; deferred-stop work still run even when no gameplay counter changed.
; === Subroutine ===
; Name: aas_dirty
; Type: Subroutine
; Category: adaptive-audio
; Summary: Report whether a semantic poll or pending admission is needed.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: Carry set for changed or queued work, clear for an exact match
; Clobbers: A, CC
; Reads: Validity flag, pending queues, stop flag and ten polled fields
; Writes: None
; Side effects: None
; Invariants: A pending request forces work even when gameplay fields are unchanged.
; Other entry points: None
; === End ===
aas_dirty
        tst audio_poll_valid         ; Test gameplay history validity for zero
        beq aas_dirty_yes            ; When equal or zero, report pending semantic work using carry
        tst AUDIO_Q_COUNT            ; Test the pending effect count for zero
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        tst audio_music_count        ; Test the pending music count for zero
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        tst audio_stop_pending       ; Test the deferred stop flag for zero
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_DOTS          ; Read the live remaining ordinary dots into A
        cmpa audio_poll_dots         ; Check for an exact change against the saved remaining ordinary dots
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_BONUS         ; Read the live remaining bonus pickups into A
        cmpa audio_poll_bonus        ; Check for an exact change against the saved remaining bonus pickups
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_BOX           ; Read the live enemy release-box counter into A
        cmpa audio_poll_box          ; Check for an exact change against the saved enemy release-box counter
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_GATE          ; Read the live gate activity latch into A
        cmpa audio_poll_gate         ; Check for an exact change against the saved gate activity latch
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_DEATH         ; Read the live death phase into A
        cmpa audio_poll_death        ; Check for an exact change against the saved death phase
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_VEG           ; Read the live vegetable state into A
        cmpa audio_poll_veg          ; Check for an exact change against the saved vegetable state
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_RELEASE       ; Read the live release state into A
        cmpa audio_poll_release      ; Check for an exact change against the saved release state
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_SPECIAL       ; Read the live special-award flag into A
        cmpa audio_poll_special      ; Check for an exact change against the saved special-award flag
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_EXTRA         ; Read the live extra-life flag into A
        cmpa audio_poll_extra        ; Check for an exact change against the saved extra-life flag
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        lda AUDIO_GAME_STAGE         ; Read the live stage transition flag into A
        cmpa audio_poll_stage        ; Check for an exact change against the saved stage transition flag
        bne aas_dirty_yes            ; When different or nonzero, report pending semantic work using carry
        andcc #$FE                   ; Clear carry for the successful or unchanged result
        rts
aas_dirty_yes
        orcc #1                      ; Set carry to report dirty state or transport failure
        rts                          ; Return carry set to request admission work

; @audit {"id":"adaptive-audio-clock","kind":"scratch","requires_symbol":"audio_adaptive_api","symbol":"audio_adaptive_last","width":2,"mapping":"physical-page-3D","phases":["foreground"],"owner":"adaptive foreground audio service","lifetime":"Raw snapshot retained between services; delta initialized before each elapsed scan; late flag retained until explicit rebase.","initialization":"aas_rebase initializes last and late; aas_elapsed initializes delta before any consumer","clobbers":"API advances only pre-existing voices; new admissions are primed separately and never aged through older elapsed ticks."}
; === Variable ===
; Name: audio_adaptive_last
; Type: Variable
; Category: adaptive-audio
; Summary: Previous atomic raw vertical-blank clock snapshot.
; Deep dive: audio-events-and-backends
; Reads: Elapsed service
; Writes: Rebase and elapsed service
; Side effects: None
; Invariants: Two-byte clock value; delta subtraction wraps modulo 65536.
; === End ===
audio_adaptive_last rmb 2
; @audit {"id":"adaptive-audio-delta","kind":"scratch","requires_symbol":"audio_adaptive_api","symbol":"audio_adaptive_delta","width":2,"mapping":"physical-page-3D","phases":["foreground"],"owner":"adaptive foreground audio service","lifetime":"Bounded elapsed VBlank count for one API call only.","initialization":"aas_elapsed writes delta before scanning slots","clobbers":"No decoder retains the value after the call."}
; === Variable ===
; Name: audio_adaptive_delta
; Type: Variable
; Category: adaptive-audio
; Summary: Raw elapsed tick count for the current scan.
; Deep dive: audio-events-and-backends
; Reads: Elapsed voice loop
; Writes: Elapsed service before slot traversal
; Side effects: None
; Invariants: Two bytes live for a single elapsed call.
; === End ===
audio_adaptive_delta rmb 2
; @audit {"id":"adaptive-audio-late","kind":"scratch","requires_symbol":"audio_adaptive_api","symbol":"audio_adaptive_late","width":1,"mapping":"physical-page-3D","phases":["foreground"],"owner":"adaptive foreground audio service","lifetime":"Retained missed-deadline marker until explicit phase rebase.","initialization":"aas_rebase clears it","clobbers":"Overdue existing-note service sets it; no acceptance may treat a set flag as on-time delivery."}
; === Variable ===
; Name: audio_adaptive_late
; Type: Variable
; Category: adaptive-audio
; Summary: Sticky marker that a note boundary was delivered after its due tick.
; Deep dive: audio-events-and-backends
; Reads: Adaptive diagnostics
; Writes: Elapsed service sets, rebase clears
; Side effects: None
; Invariants: An exact boundary leaves any earlier late marker set.
; === End ===
audio_adaptive_late fcb 0
; === Table ===
; Name: audio_adaptive_stage
; Type: Table
; Category: adaptive-audio
; Summary: Staged executable image for active adaptive scheduling.
; Deep dive: audio-events-and-backends
; Reads: Adaptive installer
; Writes: None
; Side effects: None
; Invariants: Extent is delimited by audio_adaptive_stage_end.
; === End ===
audio_adaptive_stage
        includebin "ladybug-adaptive-active.bin"
audio_adaptive_stage_end
