; Isolated active phase: demo prefix $0300-$038E remains intact.
; DOC-002 source-contract mirror contract check_stage_clear profile=state: Set STAGE_PENDING once when DOTS_LEFT and BONUS_LEFT are both zero.
; DOC-002 source-contract mirror contract add_special_score profile=state: Flag the SPECIAL intermission in PRES_INTERMISSION; the 100,000-point bonus is awarded upon coin arrival.
; DOC-002 source-contract mirror contract extra_complete profile=state: Flag the EXTRA intermission in PRES_INTERMISSION and request stage transition; progress clears and Cue 10/life award occur in intermission_runtime.
; DOC-002 source-contract mirror profile state Inputs: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; DOC-002 source-contract mirror profile state Outputs: Updated authoritative state and condition codes used by the immediate caller
; DOC-002 source-contract mirror profile state Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile state Reads: Owned direct-page and page-$34 state needed for the operation
; DOC-002 source-contract mirror profile state Writes: Only the owned state fields and render intents required by the operation
; DOC-002 source-contract mirror profile state Side effects: May enqueue rendering work but does not publish FRONT
; DOC-002 source-contract mirror profile state Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
        pragma 6809
        include "adaptive_interface.inc"
        include "adaptive_reference.inc"
        include "ladybug_audio_symbols.inc"
        include "audio_layout.inc"

; === Workspace ===
; Name: HISTORY_A
; Type: Workspace
; Category: Adaptive scheduling
; Summary: Framebuffer A retained damage history: eight eighteen-byte records (144 bytes).
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_reduce for owner zero.
; Writes: adaptive_reset and adaptive_append.
; Side effects: None; equ emits no bytes.
; Invariants: Physical page $34; count advances only after a complete record; IRQ never reads this span.
; === End ===
HISTORY_A equ $BC04

; === Workspace ===
; Name: HISTORY_B
; Type: Workspace
; Category: Adaptive scheduling
; Summary: Framebuffer B retained damage history: eight eighteen-byte records (144 bytes).
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_reduce for owner one.
; Writes: adaptive_reset and adaptive_append.
; Side effects: None; equ emits no bytes.
; Invariants: Physical page $34; retiring A never consumes B history.
; === End ===
HISTORY_B equ $BC94

; === Workspace ===
; Name: STATE
; Type: Workspace
; Category: Adaptive scheduling
; Summary: Thirty-two-byte adaptive clock, cadence, journal-count and reducer workspace.
; Deep dive: adaptive-frame-scheduling
; Reads: Adaptive scheduler and foreground bindings.
; Writes: Adaptive scheduler and foreground bindings.
; Side effects: None; equ emits no bytes.
; Invariants: Physical page $34 at $BD24; no IRQ-owned scratch; cleared before first use.
; === End ===
STATE equ $BD24

; === Variable ===
; Name: AD_END_TIME
; Type: Variable
; Category: Adaptive scheduling
; Summary: Active alias of AD_END: completion word and temporary high-byte stage marker.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_work.
; Writes: Renderer, stage binding and completion.
; Side effects: None; equ emits no bytes.
; Invariants: Marker tested before completion replaces it with a clock word.
; === End ===
AD_END_TIME equ $BD2E

; === Variable ===
; Name: AD_DUE_TIME
; Type: Variable
; Category: Adaptive scheduling
; Summary: Active alias of the next composition deadline word at STATE+12.
; Deep dive: adaptive-frame-scheduling
; Reads: Scheduler admission.
; Writes: Static-time rebase and completion.
; Side effects: None; equ emits no bytes.
; Invariants: Static reconstruction rebases this with LAST and BEGIN.
; === End ===
AD_DUE_TIME equ $BD30

; === Variable ===
; Name: AD_FAULT_BYTE
; Type: Variable
; Category: Adaptive scheduling
; Summary: Active alias of latched scheduler fault byte at STATE+22.
; Deep dive: adaptive-frame-scheduling
; Reads: Scheduler admission.
; Writes: adaptive_work refusal path.
; Side effects: None; equ emits no bytes.
; Invariants: Nonzero suppresses further adaptive batching.
; === End ===
AD_FAULT_BYTE equ $BD3A

; === Variable ===
; Name: AD_COUNT_A_ACTIVE
; Type: Variable
; Category: Adaptive scheduling
; Summary: Active alias of owner A retained-record count at STATE+20.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_work capacity reservation.
; Writes: Core reset/append/completion.
; Side effects: None; equ emits no bytes.
; Invariants: Count five or more forces composition before the next batch.
; === End ===
AD_COUNT_A_ACTIVE equ $BD38

; === Variable ===
; Name: AD_COUNT_B_ACTIVE
; Type: Variable
; Category: Adaptive scheduling
; Summary: Active alias of owner B retained-record count at STATE+21.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_work capacity reservation.
; Writes: Core reset/append/completion.
; Side effects: None; equ emits no bytes.
; Invariants: Count five or more forces composition before the next batch.
; === End ===
AD_COUNT_B_ACTIVE equ $BD39

; === Variable ===
; Name: PRES_TIMER
; Type: Variable
; Category: Adaptive scheduling
; Summary: Word elapsed demo logical-tick counter in presentation direct-page state.
; Deep dive: adaptive-frame-scheduling
; Reads: Demo end admission.
; Writes: Demo initialization and adaptive_tick_binding.
; Side effects: None; equ emits no bytes.
; Invariants: At 3600 ticks request stage handoff unless a death sequence remains active.
; === End ===
PRES_TIMER equ $00B0
; Nine fixed three-byte JMP slots match adaptive_interface.inc. The $0300 demo prefix stays intact.
        org $038F
        jmp adaptive_work                ; Fixed active vector: tail-transfer to foreground work.
        jmp adaptive_tick_binding        ; Fixed active vector: tail-transfer to one logical simulation tick.
        jmp adaptive_global_binding      ; Fixed active vector: tail-transfer to global damage dispatch.
        jmp adaptive_key_binding         ; Fixed active vector: tail-transfer to keyed damage dispatch.
        jmp adaptive_audio_binding       ; Service the selected audio action and restore PAR5=$34.
        jmp adaptive_render              ; Compose coherent BACK pixels; C set reports refusal.
        jmp check_stage_clear            ; Tail-transfer to the installed collectible-count stage-clear check.
        jmp add_special_score            ; Tail-transfer to the deferred SPECIAL intermission request.
        jmp extra_complete               ; Tail-transfer to the deferred EXTRA intermission request.

; === Subroutine ===
; Name: check_stage_clear
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Request one stage handoff when neither dots nor bonuses remain.
; Deep dive: adaptive-frame-scheduling
; Arguments: Current STAGE_PENDING, DOTS_LEFT and BONUS_LEFT.
; Returns: STAGE_PENDING incremented only if zero and both remaining counts are zero.
; Clobbers: A and condition codes.
; Reads: STAGE_PENDING; DOTS_LEFT; BONUS_LEFT.
; Writes: STAGE_PENDING if stage newly cleared.
; Side effects: Requests the existing stage-transition path.
; Invariants: An already pending stage is left unchanged.
; Other entry points: None
; === End ===
check_stage_clear
        tst     STAGE_PENDING            ; Leave an existing stage handoff request alone.
        bne     csc_done                 ; If Z=0, leave the current stage request unchanged.
        lda     DOTS_LEFT                ; Dots must all be gone before requesting the stage handoff.
        bne     csc_done                 ; If Z=0, leave the current stage request unchanged.
        lda     BONUS_LEFT               ; Bonus objects must also all be gone.
        bne     csc_done                 ; If Z=0, leave the current stage request unchanged.
        inc     STAGE_PENDING            ; Assert the previously clear transition request exactly once.
csc_done
        rts                              ; Return to the caller; preserve the final condition codes.

; === Subroutine ===
; Name: add_special_score
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Select the SPECIAL intermission without awarding its deferred coin bonus here.
; Deep dive: adaptive-frame-scheduling
; Arguments: Completed SPECIAL word.
; Returns: PRES_INTERMISSION = 2.
; Clobbers: A and condition codes.
; Reads: None.
; Writes: PRES_INTERMISSION.
; Side effects: Requests SPECIAL presentation; coin arrival owns the 100,000-point award.
; Invariants: Does not change score or force STAGE_PENDING.
; Other entry points: None
; === End ===
add_special_score
        lda     #2                       ; Intermission kind two selects the SPECIAL coin sequence.
        sta     PRES_INTERMISSION        ; Queue SPECIAL; its later coin arrival awards the score bonus.
        rts                              ; Return to the caller; preserve the final condition codes.

; === Subroutine ===
; Name: extra_complete
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Select the EXTRA intermission and request the stage-transition path.
; Deep dive: adaptive-frame-scheduling
; Arguments: Completed EXTRA word.
; Returns: PRES_INTERMISSION = 1; STAGE_PENDING incremented.
; Clobbers: A and condition codes.
; Reads: STAGE_PENDING for increment.
; Writes: PRES_INTERMISSION; STAGE_PENDING.
; Side effects: Defers progress reset, life award and Cue 10 to intermission runtime.
; Invariants: Caller owns one-shot completion admission; this routine does not test an existing request.
; Other entry points: None
; === End ===
extra_complete
        lda     #1                       ; Intermission kind one selects the EXTRA life-award sequence.
        sta     PRES_INTERMISSION        ; Queue EXTRA so intermission runtime owns its deferred effects.
        inc     STAGE_PENDING            ; Request the stage-transition path that admits the intermission.
        rts                              ; Return to the caller; preserve the final condition codes.

; === Subroutine ===
; Name: adaptive_work
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Service foreground audio/input, accumulate damage and finish a coherent BACK image.
; Deep dive: adaptive-frame-scheduling
; Arguments: Active gameplay/demo state and installed adaptive vectors.
; Returns: Completed work enters framebuffer_finish_back; refusal latches AD_FAULT_BYTE.
; Clobbers: A, B, D, X, Y, U and condition codes through callees.
; Reads: PRES_MODE, current intents, both counts, FB_BACK_ID and commit sequence.
; Writes: Simulation, journals, scheduler timestamps, render flags, BACK state and fault byte.
; Side effects: Scans live input, services audio and invokes the ordinary framebuffer completion gateway.
; Invariants: Demo skips live input; static reconstruction time is rebased out of simulation time.
; Other entry points: None
; === End ===
adaptive_work
        clra                             ; Audio action zero services elapsed foreground audio time.
        jsr adaptive_audio_binding       ; Service the selected audio action and restore PAR5=$34.
        lda PRES_MODE                    ; Determine whether input is supplied by the demo script.
        cmpa #4                          ; Presentation mode four owns scripted demo input.
        beq aw_input_done                ; If Z=1, preserve demo-script input ownership.
        jsr read_joystick                ; Scan current live controls; demo input bypasses this call.
aw_input_done
        lda RENDER_FLAGS                 ; Check for a static stage rebuild before ordinary batching.
        bita #$40                        ; A static-stage request bypasses ordinary simulation batching.
        beq aw_batch                     ; If Z=1, consider ordinary simulation batching.
        lda #1                           ; Audio action one admits pending semantic events after elapsed-time service.
        jsr adaptive_audio_binding       ; Service the selected audio action and restore PAR5=$34.
        jsr AD_APPEND_EXEC               ; Record static-stage damage in both retained histories; C reports refusal.
        bcs aw_fault                     ; If C=1, latch active-work refusal.
        lda #1                           ; Audio action one admits pending semantic events after elapsed-time service.
        sta AD_BARRIER_FLAG              ; Record A as mandatory-publication barrier.
        ldd FB_COMMIT_SEQ                ; Take IRQ publication sequence into D.
        std AD_BARRIER_COMMIT            ; Record D as barrier publication sequence.
        bra aw_compose                   ; Continue to compose before advancing more logic; test flags are unchanged.
; Retained histories have eight slots. The conservative five-record threshold leaves room before another simulation batch.
aw_batch
        ; Keep a conservative four-record reserve in both histories. If a retained
        ; owner has more than four records, compose before advancing logic.
        lda AD_COUNT_A_ACTIVE            ; Check owner A reserve before admitting more paired-history records.
        cmpa #5                          ; At five retained records, compose first to preserve journal reserve.
        bhs aw_compose                   ; If unsigned greater/equal (C=0), compose before advancing more logic.
        lda AD_COUNT_B_ACTIVE            ; Owner B may retain more damage, so check its reserve independently.
        cmpa #5                          ; At five retained records, compose first to preserve journal reserve.
        bhs aw_compose                   ; If unsigned greater/equal (C=0), compose before advancing more logic.
        jsr AD_BATCH_EXEC                ; Run the installed bounded scheduler; C set requests composition.
        bcc aw_output                    ; If C=0, service audio output without publishing.
; Compose before completion bookkeeping. A stage rebuild marks AD_END_TIME high byte and requires raw-clock rebasing.
aw_compose
        jsr adaptive_render              ; Compose coherent BACK pixels; C set reports refusal.
        bcs aw_fault                     ; If C=1, latch active-work refusal.
        tst AD_END_TIME                  ; High byte marks a full static reconstruction, not simulation time.
        beq aw_output_commit             ; If Z=1, finish measured work and request publication.
        ; Static rebuild time is not simulation time; preserve debt/history.
        jsr AD_CLOCK_EXEC                ; Read raw clock for static-rebuild timestamp rebasing.
        std AD_LAST_TIME                 ; Exclude static reconstruction from the next elapsed-debt sample.
        std AD_BEGIN_TIME                ; Restart the measured completion interval after static rebuilding.
        std AD_DUE_TIME                  ; Rebase the composition deadline with the same raw timestamp.
        lda #3                           ; Audio action three rebases its elapsed-time service after static work.
        jsr adaptive_audio_binding       ; Service the selected audio action and restore PAR5=$34.
        lda #1                           ; Audio action one admits pending semantic events after elapsed-time service.
        jsr adaptive_audio_binding       ; Service the selected audio action and restore PAR5=$34.
; Flush audio inside the measured work interval, retire only BACK history, then use the existing framebuffer publication gateway.
aw_output_commit
        lda #2                           ; Audio action two flushes pending hardware output.
        jsr adaptive_audio_binding       ; Service the selected audio action and restore PAR5=$34.
        lda FB_BACK_ID                   ; Identify the owner whose pixels were composed and may now be consumed.
        jsr AD_COMPLETE_EXEC             ; Measure finished work and clear only the selected owner count.
        jsr framebuffer_finish_back      ; Submit completed BACK through the existing publication gateway.
        clr RENDER_FLAGS                 ; Retire current primary intents after submitting their completed pixels.
        clr RENDER_FLAGS2                ; Retire current secondary intents after successful completion.
        clr RENDER_GATE_ID               ; Retire the primary gate intent after its pixels have been submitted.
        clr RENDER_GATE2_ID              ; Retire the secondary gate intent as part of the same completed image.
        clr PLAYER_ERASED                ; Release player erase bookkeeping for the next selected BACK owner.
        rts                              ; Return to the caller; preserve the final condition codes.
aw_output
        lda #2                           ; Audio action two flushes pending hardware output.
        jmp adaptive_audio_binding       ; Service the selected audio action and restore PAR5=$34.
; Latch refusal; do not retire retained history or request publication of incomplete work.
aw_fault
        lda #1                           ; Latch active-work refusal so future scheduler admission stops.
        sta AD_FAULT_BYTE                ; Record A as latched active-driver refusal.
        rts                              ; Return to the caller; preserve the final condition codes.

; === Subroutine ===
; Name: adaptive_render
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Restore selected-buffer actors, replay retained damage and redraw all actors into BACK.
; Deep dive: adaptive-frame-scheduling
; Arguments: BACK is available; selected owner history and current actor state valid.
; Returns: Carry clear = composed BACK; set = preparation/reducer refusal.
; Clobbers: A, B, D, X, Y, U and condition codes through callees.
; Reads: BACK ownership, actor save-under state, histories and gameplay HUD snapshot.
; Writes: BACK pixels/metadata, FB_RENDER_ACTIVE, ENEMY_CAPTURE_DIRTY and AD_END_TIME high byte.
; Side effects: Calls shared background, skull and actor compositors without publishing FRONT.
; Invariants: Actor restoration precedes journal replay; AD_END_TIME high byte flags a static rebuild.
; Other entry points: None
; === End ===
; Restore all buffer-old actor coverage before replay, then redraw actors once on the final reconstructed background.
adaptive_render
        jsr framebuffer_prepare_back     ; Select/prepare BACK ownership; C set means unavailable.
        bcs ar_bad                       ; If C=1, cancel active composition and report carry set.
        lda #1                           ; Mark ownership of an active foreground BACK composition.
        sta FB_RENDER_ACTIVE             ; Let shared drawing helpers see the in-progress composition.
        clr ENEMY_CAPTURE_DIRTY          ; Start this composition with clean enemy capture bookkeeping.
        jsr colour_prepare_nest          ; Prepare nest/background damage for this composition.
        jsr actor_closure_restore        ; Restore all selected-buffer old actor footprints before replay.
        clr AD_END_TIME                  ; Clear only the high-byte stage marker before reducer callbacks.
        jsr hud_snapshot_capture_player  ; Capture player HUD state once for this entire reduction.
        lda FB_BACK_ID                   ; Reduce the journal belonging to these selected BACK pixels.
        jsr AD_REDUCE_EXEC               ; Replay this owner damage history through global/key bindings.
        bcs ar_bad                       ; If C=1, cancel active composition and report carry set.
        lda AD_END_TIME                  ; Pass the stage-rebuild marker to skull background repair.
        jsr skull_render_back            ; Repair skull coverage using the static-rebuild marker in A.
        jsr actor_closure_draw           ; Capture/redraw all actors on the final reconstructed BACK.
        andcc #$FE                       ; Clear carry. Report a fully composed BACK image.
        rts                              ; Return to the caller; preserve the final condition codes.
ar_bad
        clr FB_RENDER_ACTIVE             ; Cancel the active-composition marker on refusal.
        orcc #1                          ; Set carry. Report BACK composition refusal.
        rts                              ; Return carry set: BACK composition was refused.

; === Subroutine ===
; Name: adaptive_audio_binding
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Invoke the banked audio action and restore page-$34 scheduler visibility.
; Deep dive: adaptive-frame-scheduling
; Arguments: A = audio action; AUDIO_ACTIVE_PAGE identifies installed audio bank.
; Returns: A = audio API result; PAR5 restored to $34.
; Clobbers: B, X, Y, U and condition codes as defined by audio API; A result retained.
; Reads: AUDIO_ACTIVE_PAGE; AUDIO_ADAPTIVE_EXEC action-specific state.
; Writes: GIME task-0 PAR5 at $FFA5; action-specific audio state and hardware.
; Side effects: Temporarily maps the audio bank into $A000-$BFFF.
; Invariants: Runs from always-mapped low RAM; entry and return scheduler mapping is physical $34.
; Other entry points: None
; === End ===
; Low RAM remains executable while PAR5 selects the audio bank; stack-save A across each mapping write.
adaptive_audio_binding
        pshs a                           ; Protect the audio action/result while A carries the bank number.
        lda AUDIO_ACTIVE_PAGE            ; Fetch the installed physical bank containing the audio API.
        sta $FFA5                        ; Switch task-0 $A000-$BFFF to the selected physical page.
        puls a                           ; Restore the requested action before invoking the banked API.
        jsr AUDIO_ADAPTIVE_EXEC          ; Run the banked audio API with the saved action in A.
        pshs a                           ; Protect the audio action/result while A carries the bank number.
        lda #$34                         ; Restore the physical scheduler/history page after the banked API.
        sta $FFA5                        ; Switch task-0 $A000-$BFFF to the selected physical page.
        puls a,pc                        ; Return the API result in A after restoring scheduler visibility.

; === Subroutine ===
; Name: adaptive_tick_binding
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Advance one real simulation tick and report whether its transient image must publish.
; Deep dive: adaptive-frame-scheduling
; Arguments: AD_SIM_TIME advanced; gameplay or demo phase active.
; Returns: A = zero for ordinary continuation, nonzero for mandatory publication barrier.
; Clobbers: A, B, D, X, Y, U and condition codes through gameplay/audio callees.
; Reads: Simulation clock, presentation mode/timer, entry/death/pickup/gate and stage state.
; Writes: LAST_FRAME, player tick admission, game/enemy/timer/RNG state and render intents.
; Side effects: Feeds demo input, updates simulation and admits semantic audio on the normal tick path.
; Invariants: Never rewrites IRQ FRAMES or framebuffer commit sequence; demo-end request returns before normal tick audio.
; Other entry points: None
; === End ===
adaptive_tick_binding
        ; LAST_FRAME is also the enemy movement parity source. Do not alter
        ; the IRQ's FRAMES or framebuffer committed sequence.
        lda AD_SIM_TIME+1                ; Use the low byte of logical time for existing movement parity.
        sta LAST_FRAME                   ; Keep existing enemy/player parity logic on simulation time.
        anda #1                          ; Admit player movement on alternating logical ticks.
        sta PLAYER_TICK_PENDING          ; Publish this tick player half-rate movement admission.
        tst PRES_MODE                    ; Test live/demo presentation mode without changing it; Z identifies zero.
        beq atb_live                     ; If Z=1, continue the current live/demo simulation state.
        ldd PRES_TIMER                   ; Count demo duration in logical ticks rather than render completions.
        addd #1                          ; Count one elapsed demo simulation tick.
        std PRES_TIMER                   ; Store the advanced demo elapsed count before testing its limit.
        cmpd #3600                       ; End the demo after 3600 logical ticks, subject to death completion.
        bhs atb_demo_end                 ; If unsigned greater/equal (C=0), request the timed demo handoff.
        jsr $0300                        ; Run the retained demo-input prefix before simulation.
; Initial-entry movement owns its full tick. Even its final state release must publish before normal movement resumes.
atb_live
        tst INITIAL_ENTRY_STATE          ; Test initial-entry animation state without changing it; Z identifies zero.
        beq atb_normal                   ; If Z=1, run normal gate/player/enemy animation.
        jsr player_animation_tick        ; Advance player animation for this logical tick.
        jsr initial_entry_tick           ; Advance initial-entry state without admitting ordinary movement.
        ; State release cannot permit normal movement in this same batch.
        bra atb_popup_publish            ; Continue to publish this entry/popup image before catch-up; test flags are unchanged.
; Animate gates/player/enemies first. Pickup popups suppress player/perimeter progression and force a visible step.
atb_normal
        jsr finish_gate_animation        ; Advance or finish the active rotating gate.
        jsr player_animation_tick        ; Advance player animation for this logical tick.
        jsr enemy_tick                   ; Advance enemy simulation and its render intents.
        tst PICKUP_TIMER                 ; Test pickup popup countdown without changing it; Z identifies zero.
        beq atb_no_popup                 ; If Z=1, allow ordinary player movement admission.
        jsr pickup_tick                  ; Advance pickup popup state while ordinary movement remains paused.
        tst BONUS_LEFT                   ; Test remaining bonus-object count without changing it; Z identifies zero.
        beq atb_popup_publish            ; If Z=1, publish this entry/popup image before catch-up.
        jsr bonus_color_tick             ; Advance remaining bonus-object colour cycling.
atb_popup_publish
        ; Even timer-to-zero must publish the restored player before catch-up.
        lda #1                           ; Force publication of this entry/popup step before another simulation tick.
        bra atb_done                     ; Continue to preserve the barrier while admitting tick audio; test flags are unchanged.
; Only a living player with an admitted parity tick moves; enemy collection follows that movement.
atb_no_popup
        tst DEATH_STATE                  ; Test death animation state without changing it; Z identifies zero.
        bne atb_after_player             ; If Z=0, skip player movement this tick.
        tst PLAYER_TICK_PENDING          ; Test player half-rate tick admission without changing it; Z identifies zero.
        beq atb_after_player             ; If Z=1, skip player movement this tick.
        clr PLAYER_TICK_PENDING          ; Consume this player admission once before running movement.
        jsr player_tick                  ; Advance the admitted player movement step.
        jsr enemy_collect                ; Apply enemy collection after player movement.
atb_after_player
        jsr check_bonus_life             ; Check the updated score for bonus-life admission.
        tst DEATH_STATE                  ; Test death animation state without changing it; Z identifies zero.
        bne atb_after_timers             ; If Z=0, skip the paused perimeter countdown.
        tst BONUS_LEFT                   ; Test remaining bonus-object count without changing it; Z identifies zero.
        beq atb_bonus_done               ; If Z=1, bypass colour cycling with no bonuses.
        jsr bonus_color_tick             ; Advance remaining bonus-object colour cycling.
atb_bonus_done
        tst PICKUP_TIMER                 ; Test pickup popup countdown without changing it; Z identifies zero.
        bne atb_after_timers     ; collection onset holds the perimeter too
        jsr perimeter_timer_tick         ; Advance the perimeter timer only outside pickup pause.
atb_after_timers
        jsr rng_next                     ; Advance game randomness once per admitted logical tick.
        tst DEATH_STATE                  ; Test death animation state without changing it; Z identifies zero.
        beq atb_barrier                  ; If Z=1, collect mandatory publication reasons.
        jsr death_tick                   ; Advance the active death sequence and its render intents.
; Combine all mandatory transient/static handoff indicators. Any nonzero result stops additional catch-up ticks.
atb_barrier
        ; Never catch up through a mandatory transient or a static handoff.
        lda INITIAL_ENTRY_STATE          ; Start combining all reasons this tick must publish before catch-up.
        ora DEATH_STATE                  ; Merge death animation state into A; Z reports an empty combined request.
        ora PICKUP_TIMER                 ; Merge pickup popup countdown into A; Z reports an empty combined request.
        ora STAGE_PENDING                ; Merge stage-transition request into A; Z reports an empty combined request.
        ora RENDER_GATE_ID               ; Merge primary one-based gate ID into A; Z reports an empty combined request.
        ora RENDER_GATE2_ID              ; Merge secondary one-based gate ID into A; Z reports an empty combined request.
        beq atb_done                     ; If Z=1, preserve the barrier while admitting tick audio.
        lda #1                           ; Normalize any combined transient reason to a one-byte barrier.
; Semantic audio admission runs once for each logical tick; preserve the barrier result across its banked call.
atb_done
        pshs a                           ; Protect the computed barrier from the banked audio service.
        lda #1                           ; Audio action one admits semantic events from this logical tick.
        jsr adaptive_audio_binding       ; Service the selected audio action and restore PAR5=$34.
        puls a,pc                        ; Return the exact simulation barrier after semantic audio admission.
atb_demo_end
        tst DEATH_STATE                  ; Test death animation state without changing it; Z identifies zero.
        bne atb_live                     ; If Z=0, continue the current live/demo simulation state.
        lda #1                           ; Request the timed demo stage handoff and return a barrier.
        sta STAGE_PENDING                ; Record A as stage-transition request.
        rts                              ; Return to the caller; preserve the final condition codes.

; === Subroutine ===
; Name: adaptive_global_binding
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Mask and draw one global damage class while preserving the caller intent flags.
; Deep dive: adaptive-frame-scheduling
; Arguments: A = 0 entities, 1 HUD/lives, 2 perimeter reset/multiplier, 3 stage.
; Returns: A and original RENDER_FLAGS pair/ENEMY_RENDER_FLAGS restored.
; Clobbers: B, X, Y, U and condition codes through rendering; A restored.
; Reads: agb_masks; current render flags and historical intent payload.
; Writes: BACK, temporary flags/gate IDs; AD_END_TIME high byte for stage rebuild.
; Side effects: Repairs background/nest underlay and selected shared HUD groups.
; Invariants: Stage class marks static reconstruction; no publication or journal-count consumption.
; Other entry points: None
; === End ===
adaptive_global_binding
        pshs a                           ; Keep the requested global class for restoration on return.
        ldd RENDER_FLAGS                 ; Snapshot both primary and secondary flag bytes together.
        pshs d                           ; Protect the caller full render flag pair across class masking.
        ldb ENEMY_RENDER_FLAGS           ; Save the original enemy flags before applying class-specific damage.
        pshs b                           ; Keep original enemy flags above the saved render flag pair.
        lda 3,s                          ; Recover callback class above saved enemy byte and primary/secondary pair.
        cmpa #3                          ; Global class three requests full stage reconstruction.
        bne agb_not_stage                ; If Z=0, select the requested global class mask.
        inc AD_END_TIME                  ; Mark the static-stage rebuild in completion word high-byte scratch.
        ldb #9                           ; Seed stage enemy reconstruction flags before applying the stage mask.
        stb ENEMY_RENDER_FLAGS           ; Install stage reconstruction flags, or restore caller flags after drawing.
; Three mask bytes per global class select primary, secondary and enemy damage. Preserve original flags for the outer reducer.
agb_not_stage
        ldx #agb_masks                   ; Locate the immutable three-mask row for this global class.
        ldb #3                           ; Each global class row contains three one-byte masks.
        mul                              ; Form unsigned A times B in D for a fixed-stride record/table offset.
        leax d,x                         ; Apply class times three to select its mask row.
        lda ,x+                          ; Take the next primary/secondary mask and advance within its row.
        anda RENDER_FLAGS                ; Keep only primary damage flags in A; Z reports no selected bits.
        sta RENDER_FLAGS                 ; Record A as primary damage flags.
        lda ,x+                          ; Take the next primary/secondary mask and advance within its row.
        anda RENDER_FLAGS2               ; Keep only secondary damage flags in A; Z reports no selected bits.
        sta RENDER_FLAGS2                ; Record A as secondary damage flags.
        lda ,x                           ; Take this row enemy damage mask.
        anda ENEMY_RENDER_FLAGS          ; Keep only enemy/background damage flags in A; Z reports no selected bits.
        sta ENEMY_RENDER_FLAGS           ; Record A as enemy/background damage flags.
        clr RENDER_GATE_ID               ; Reset primary one-based gate ID to zero; Z=1, C=0.
        clr RENDER_GATE2_ID              ; Reset secondary one-based gate ID to zero; Z=1, C=0.
        jsr colour_prepare_nest          ; Prepare nest/background damage for this composition.
        jsr roam_mark_underlay           ; Mark background underlay needed by this selected damage.
        jsr frame_render_background      ; Draw the currently masked persistent background damage.
        puls b                           ; Recover the caller enemy flags before drawing shared HUD groups.
        stb ENEMY_RENDER_FLAGS           ; Install stage reconstruction flags, or restore caller flags after drawing.
        jsr adaptive_draw_hud_intents    ; Translate retained HUD damage into shared draw groups.
        puls d                           ; Recover the caller full primary/secondary flag pair.
        std RENDER_FLAGS                 ; Record D as primary damage flags.
        puls a,pc                        ; Restore callback class A and return to the reducer.

; === Table ===
; Name: agb_masks
; Type: Table
; Category: Adaptive scheduling
; Summary: Four three-byte global class masks: entities, HUD/lives, perimeter/multiplier, stage.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_global_binding indexes by three times A.
; Writes: None; immutable assembled bytes.
; Side effects: Selects RENDER_FLAGS, RENDER_FLAGS2 and ENEMY_RENDER_FLAGS masks.
; Invariants: Exactly four rows of three bytes; stage row enables full reconstruction.
; === End ===
agb_masks
        fcb $08,$10,$18                  ; Entities: primary $08, secondary $10, enemy $18.
        fcb $06,0,0                      ; HUD/lives: primary $06; no secondary/enemy damage.
        fcb 0,$0A,0                      ; Perimeter/multiplier: secondary $0A only.
        fcb $40,0,$FF                    ; Stage: primary $40 and all enemy classes; no secondary mask.


; === Subroutine ===
; Name: adaptive_key_binding
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Draw one latest surviving keyed item through the shared background compositor.
; Deep dive: adaptive-frame-scheduling
; Arguments: A = 0 dot, 1 box, 2 letter, 3 primary gate, 4 secondary gate; historical packet loaded.
; Returns: Original RENDER_FLAGS and RENDER_FLAGS2 restored; B restored to supplied class.
; Clobbers: A, D, X, Y, U and condition codes through rendering; B restored.
; Reads: akb_masks; current historical key payload and pickup/gate data.
; Writes: BACK, gate lanes, ENEMY_RENDER_FLAGS and temporary render flags.
; Side effects: Moves secondary gate payload into the primary lane; dot removal repairs intersecting objects.
; Invariants: Reducer reloads the next record and restores the caller packet after all keys.
; Other entry points: None
; === End ===
adaptive_key_binding
        ; Record will be reloaded before the next key and complete caller
        ; intents restored by adaptive_reduce. Copy secondary gate into the
        ; primary lane before suppressing the secondary compositor call.
        tfr a,b                          ; Keep the requested class in B for normalized mask indexing.
        pshs b                           ; Save the original class so B can be returned after normalization.
        lda RENDER_FLAGS                 ; Take primary damage flags into A.
        pshs a                           ; Save A on the descending stack for later restoration.
        lda RENDER_FLAGS2                ; Take secondary damage flags into A.
        pshs a                           ; Save A on the descending stack for later restoration.
        lda 2,s                          ; Recover the requested keyed class above the two saved flag bytes.
        tfr a,b                          ; Keep the requested class in B for normalized mask indexing.
        cmpa #4                          ; Secondary-gate class needs its payload moved into the primary lane.
        bne akb_primary                  ; If Z=0, retain the current primary keyed lane.
        ldd RENDER_GATE2_ID              ; Copy the secondary gate ID and companion byte as a pair.
        std RENDER_GATE_ID               ; Record D as primary one-based gate ID.
        lda RENDER_GATE2_STYLE           ; Take secondary gate style into A.
        sta RENDER_GATE_STYLE            ; Record A as primary gate style.
        ldb #3                           ; Normalize secondary-gate dispatch to the primary-gate mask row.
; Map secondary-gate requests to the primary renderer lane; suppress duplicate secondary composition.
akb_primary
        cmpb #3                          ; Only gate class retains an explicit primary gate ID.
        beq akb_gate                     ; If Z=1, retain the gate ID only for a gate class.
        clr RENDER_GATE_ID               ; Reset primary one-based gate ID to zero; Z=1, C=0.
; Two mask bytes select the keyed class. Gate classes intentionally use zero broad masks and the explicit gate ID.
akb_gate
        clr RENDER_GATE2_ID              ; Reset secondary one-based gate ID to zero; Z=1, C=0.
        ldx #akb_masks                   ; Locate the two-byte primary/secondary mask rows.
        lslb                             ; Scale normalized class by the two-byte mask row size.
        abx                              ; Add unsigned B to X to select this keyed mask row; flags unchanged.
        ldd ,x                           ; Fetch both mask bytes for the normalized keyed class.
        std RENDER_FLAGS                 ; Record D as primary damage flags.
        clr ENEMY_RENDER_FLAGS           ; Reset enemy/background damage flags to zero; Z=1, C=0.
        jsr roam_mark_underlay           ; Mark background underlay needed by this selected damage.
        lda RENDER_FLAGS                 ; Take primary damage flags into A.
        cmpa #RF_DOT                     ; Only dot removal needs pickup footprint and skull underlay repair.
        bne akb_finish                   ; If Z=0, draw the selected non-dot keyed damage.
        ldx #TP_SKULL_DOT                ; Select skull-dot underlay repair before the removed pickup is composed.
        jsr tp_call                      ; Dispatch the selected two-player skull-dot repair service.
        bsr pickup_key_prepare           ; Repair removed pickup coverage before background composition.
akb_finish
        jsr frame_render_background      ; Draw the currently masked persistent background damage.
        jsr adaptive_draw_hud_intents    ; Translate retained HUD damage into shared draw groups.
        puls a                           ; Restore A from the stack in reverse save order.
        sta RENDER_FLAGS2                ; Record A as secondary damage flags.
        puls a                           ; Restore A from the stack in reverse save order.
        sta RENDER_FLAGS                 ; Record A as primary damage flags.
        puls b                           ; Return the original supplied class in B.
        rts                              ; Return to the caller; preserve the final condition codes.

; Repaint only shared HUD groups named by restored gameplay render intents.
; The player snapshot was captured once before AD_REDUCE_EXEC.
; A letter intent carries its changed one-based column in RENDER_LETTER_X;
; zero selects the full affected word after a completion/reset.

; === Subroutine ===
; Name: adaptive_draw_hud_intents
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Translate restored gameplay HUD damage into selective shared HUD draw groups.
; Deep dive: adaptive-frame-scheduling
; Arguments: Player HUD snapshot captured; render flag/letter payload selects affected groups.
; Returns: Selected shared HUD groups drawn; zero group mask returns without drawing.
; Clobbers: A, B, D, X, Y, U and condition codes through draw_shared_hud.
; Reads: RENDER_FLAGS/FLAGS2, RENDER_LETTER_X/Y and shared player HUD snapshot.
; Writes: BACK HUD pixels and temporary one-byte stack group mask.
; Side effects: Passes changed one-based letter column in B; zero requests full affected word.
; Invariants: SPECIAL and EXTRA progress rows select distinct word groups; balanced stack on all paths.
; Other entry points: None
; === End ===
; Build a shared-HUD group mask on the stack. Letter-row identity chooses SPECIAL or EXTRA; column zero redraws the full word.
adaptive_draw_hud_intents
        lda RENDER_FLAGS                 ; Take primary damage flags into A.
        anda #RF_HUD|RF_LIVES            ; Keep only score/lives damage bits constant in A; Z reports no selected bits.
        lsra                             ; Align primary score/lives bits with shared HUD group-bit positions.
        pshs a                           ; Keep the accumulating shared-HUD group mask on the stack.
        lda RENDER_FLAGS2                ; Take secondary damage flags into A.
        bita #RF2_MULTIPLIER             ; Test multiplier damage bit constant in A without modifying the damage flags.
        beq adhi_letter                  ; If Z=1, consider word-progress damage.
        lda ,s                           ; Recover the partial shared-HUD group mask before adding another group.
        ora #PRESENTATION_HUD_DRAW_MULTIPLIER ; Merge shared HUD multiplier group constant into A; Z reports an empty combined request.
        sta ,s                           ; Retain the augmented group mask until all intent classes are considered.
adhi_letter
        lda RENDER_FLAGS2                ; Take secondary damage flags into A.
        bita #RF2_LETTER                 ; Test word-progress damage bit constant in A without modifying the damage flags.
        beq adhi_dispatch                ; If Z=1, dispatch the accumulated HUD groups.
        lda RENDER_LETTER_Y              ; Use the changed word row to choose SPECIAL versus EXTRA progress.
        cmpa #PRESENTATION_HUD_SPECIAL_PROGRESS_Y ; Compare A with SPECIAL progress row constant; set flags for the following branch.
        beq adhi_special                 ; If Z=1, add the SPECIAL word group.
        cmpa #PRESENTATION_HUD_EXTRA_PROGRESS_Y ; Compare A with EXTRA progress row constant; set flags for the following branch.
        bne adhi_dispatch                ; If Z=0, dispatch the accumulated HUD groups.
        lda ,s                           ; Recover the partial shared-HUD group mask before adding another group.
        ora #PRESENTATION_HUD_DRAW_EXTRA ; Merge shared HUD EXTRA group constant into A; Z reports an empty combined request.
        sta ,s                           ; Retain the augmented group mask until all intent classes are considered.
        bra adhi_dispatch                ; Continue to dispatch the accumulated HUD groups; test flags are unchanged.
adhi_special
        lda ,s                           ; Recover the partial shared-HUD group mask before adding another group.
        ora #PRESENTATION_HUD_DRAW_SPECIAL ; Merge shared HUD SPECIAL group constant into A; Z reports an empty combined request.
        sta ,s                           ; Retain the augmented group mask until all intent classes are considered.
; Only a letter request carries a changed column. Other HUD groups use zero, and an empty group mask bypasses drawing.
adhi_dispatch
        clrb                             ; Default to a full affected word when no changed letter column is supplied.
        lda RENDER_FLAGS2                ; Take secondary damage flags into A.
        bita #RF2_LETTER                 ; Test word-progress damage bit constant in A without modifying the damage flags.
        beq adhi_column_ready            ; If Z=1, use zero column for non-letter requests.
        ldb RENDER_LETTER_X              ; Pass the changed one-based letter column; zero redraws the affected word.
adhi_column_ready
        lda ,s+                          ; Pop the completed HUD group mask; Z bypasses an empty draw request.
        beq adhi_done                    ; If Z=1, return because no shared HUD group is dirty.
        jsr draw_shared_hud              ; Draw group mask A using changed letter column B.
adhi_done
        rts                              ; Return to the caller; preserve the final condition codes.

; === Table ===
; Name: akb_masks
; Type: Table
; Category: Adaptive scheduling
; Summary: Four two-byte keyed masks: dot, box, letter and explicit gate.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_key_binding indexes by twice the normalized class.
; Writes: None; immutable assembled bytes.
; Side effects: Selects primary and secondary render flag bytes.
; Invariants: Secondary gate class four is normalized to class three before indexing.
; === End ===
akb_masks
        fcb $20,0,$10,0,0,$04,0,0        ; Dot, box, letter, gate rows: two bytes per normalized keyed class.

; PERF-008 keyed pickup footprint, gate-intersection, and nest repair.

; === Subroutine ===
; Name: pickup_key_prepare
; Type: Subroutine
; Category: Adaptive scheduling
; Summary: Repair removed pickup coverage, intersecting settled gates and structural nest intent.
; Deep dive: adaptive-frame-scheduling
; Arguments: Historical dot/pickup key loaded; pickup helpers identify removed coverage.
; Returns: Affected gate/background underlay repaired; nest enemy intent set when required.
; Clobbers: A, B, D, X, Y, U and condition codes through helpers.
; Reads: Pickup footprint, gate entity bounds, GATE_ANIM_ID and nest classification.
; Writes: GATE_COPY_COUNT, RENDER_GATE_ID, RENDER_FLAGS, ENEMY_RENDER_FLAGS and BACK.
; Side effects: Repaints intersecting settled gate unions before the final background compositor.
; Invariants: Skips the currently animating gate; iterates MAZE_GATE_COUNT records with declared stride.
; Other entry points: None
; === End ===
pickup_key_prepare
        jsr pickup_prepare_removed       ; Locate removed pickup footprint; Z set means no repair.
        beq pk_done                      ; If Z=1, return after pickup/nest preparation.
        clr GATE_COPY_COUNT              ; Begin intersection repair at gate record zero.
; Test the pickup footprint against each settled gate bounding rectangle; a currently animating gate is repaired by its own path.
pk_gate
        lda GATE_COPY_COUNT              ; Address or advance the current gate in the bounded repair pass.
        ldb #GATE_ENTITY_RECORD_SIZE     ; Scale gate index by the declared bounding-record stride.
        mul                              ; Form unsigned A times B in D for a fixed-stride record/table offset.
        addd #GATE_ENTITY_LISTS          ; Convert the scaled gate offset into its bounds-table address.
        tfr d,y                          ; Keep the current gate bounding rectangle address in Y.
        lda PLAYER_CELL_X                ; Use the historical pickup X coordinate for horizontal overlap.
        cmpa ,y                          ; Reject pickup cells left of this gate union.
        blo pk_gate_next                 ; If unsigned lower (C=1), skip this nonintersecting or animating gate.
        deca                             ; Convert the far footprint coordinate or one-based gate ID for its next consumer.
        cmpa 2,y                         ; Reject footprint right of this gate maximum X.
        bhi pk_gate_next                 ; If unsigned greater (C=0 and Z=0), skip this nonintersecting or animating gate.
        lda PLAYER_CELL_Y                ; Use the historical pickup Y coordinate for vertical overlap.
        cmpa 1,y                         ; Reject pickup cells above this gate union.
        blo pk_gate_next                 ; If unsigned lower (C=1), skip this nonintersecting or animating gate.
        deca                             ; Convert the far footprint coordinate or one-based gate ID for its next consumer.
        cmpa 3,y                         ; Reject footprint below this gate maximum Y.
        bhi pk_gate_next                 ; If unsigned greater (C=0 and Z=0), skip this nonintersecting or animating gate.
        lda GATE_COPY_COUNT              ; Address or advance the current gate in the bounded repair pass.
        inca                             ; Convert the zero-based scan index to a one-based gate ID.
        cmpa GATE_ANIM_ID                ; Compare A with currently animating one-based gate ID; set flags for the following branch.
        beq pk_gate_next                 ; If Z=1, skip this nonintersecting or animating gate.
        sta RENDER_GATE_ID               ; Select the intersecting settled gate for background/entity repair.
        deca                             ; Convert the far footprint coordinate or one-based gate ID for its next consumer.
        jsr draw_gate                    ; Repair this settled gate background using zero-based A.
        jsr draw_gate_entities           ; Redraw surviving entities within the repaired gate union.
; After all gate intersections, clear temporary keyed flags and ask the nest helper whether structural enemy underlay must be redrawn.
pk_gate_next
        inc GATE_COPY_COUNT              ; Move to the next gate after repair or rejection.
        lda GATE_COPY_COUNT              ; Address or advance the current gate in the bounded repair pass.
        cmpa #MAZE_GATE_COUNT            ; Stop after every declared maze gate has been considered.
        blo pk_gate                      ; If unsigned lower (C=1), test the next gate bounds.
        clr RENDER_GATE_ID               ; Remove the temporary gate selection before nest classification.
        clr RENDER_FLAGS                 ; Let nest preparation rebuild only the required structural damage.
        jsr pickup_prepare_nest          ; Classify pickup/nest repair; Z and B select structural damage.
        bne pk_done                      ; If Z=0, return after pickup/nest preparation.
        andb #$FB                        ; Ignore nest classification bit 2 before structural-type comparison.
        cmpb #10                         ; Only structural nest classification ten requests this enemy repair.
        bne pk_done                      ; If Z=0, return after pickup/nest preparation.
        lda #8                           ; Request nest enemy-background reconstruction only.
        sta ENEMY_RENDER_FLAGS           ; Record A as enemy/background damage flags.
pk_done
        rts                              ; Return to the caller; preserve the final condition codes.
; Exclusive end marker used by the active-helper allocation checks.
adaptive_active_end
