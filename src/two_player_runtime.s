; @audit {"id": "pause-controller-private-state", "kind": "scratch", "symbol": "pause_selection", "aliases": ["pause_previous", "pause_result", "pause_oscillator"], "width": 9, "mapping": "physical-page-27", "phases": ["foreground"], "owner": "Pause controller", "initialization": "Opening the menu sets selection and previous key state; audio suspend writes all oscillator bytes before resume reads them", "lifetime": "One pause transaction", "clobbers": "Only private pause routines access this storage"}
        pragma nodollarlocal,6809
        setdp $00
        include "two_player.inc"
        include "ladybug_two_player_symbols.inc"
        include "ladybug_hud_layout.inc"
        include "ladybug_presentation_symbols.inc"
        include "ladybug_text_colours.inc"

        org     $8000
        jmp     tp_reset_enemies_impl ; Dispatch the fixed TP_RESET_ENEMIES entry.
        jmp     tp_new_session_impl ; Dispatch session initialization with the selected count in B.
        jmp     tp_death_impl     ; Dispatch death handling after the caller determines whether any reserves remain.
        jmp     tp_begin_turn_impl ; Apply or initialize the player selected for Level Start.
        jmp     tp_name_next_impl ; Read the next saved player score for Name Entry.
        jmp     tp_after_over_impl ; Choose the surviving player after Game Over.
        jmp     tp_init_game_impl ; Initialize the live gameplay record.
        jmp     hud_player_scores ; Paint the common score fields on BACK.
        jmp     tp_build_gate_lists_impl ; Prepare gate replay lists for the live entity table.
        jmp     tp_skull_tick_impl ; Resolve a latched skull drop during gameplay.
        jmp     tp_skull_dot_impl ; Queue skull pixels affected by a BACK dot update.
        jmp     pause_menu_repeat ; Update held-direction repeats for the supported menus.
        jmp     pause_check       ; Test the physical Pause edge during foreground polling.
        jmp     pause_irq         ; Service the private VBLANK request from the resident IRQ.

; @audit {"id":"two-player-p1-snapshot","kind":"scratch","symbol":"P1_SNAPSHOT","width":665,"mapping":"physical-page-27","phases":["foreground"],"owner":"Player 1 persistence","initialization":"tp_save fully populates the record before its first read","lifetime":"Retained between turns through final ranking; the session invalidates both records.","clobbers":"Only a completed outgoing turn overwrites its matching record."}
; === Workspace ===
; Name: P1_SNAPSHOT
; Type: Workspace
; Category: session
; Summary: Player one's packed 665-byte turn record at $9800.
; Deep dive: scores-turns-and-pause
; Reads: tp_restore and tp_name_next_impl.
; Writes: tp_save for player one.
; Side effects: None
; Invariants: PAR4 maps page $27 and PLAYER_INIT gates first restore.
; === End ===
P1_SNAPSHOT equ $9800
; @audit {"id":"two-player-p2-snapshot","kind":"scratch","symbol":"P2_SNAPSHOT","width":665,"mapping":"physical-page-27","phases":["foreground"],"owner":"Player 2 persistence","initialization":"tp_save fully populates the record before its first read","lifetime":"Retained between turns through final ranking; the session invalidates both records.","clobbers":"Only a completed outgoing turn overwrites its matching record."}
; === Workspace ===
; Name: P2_SNAPSHOT
; Type: Workspace
; Category: session
; Summary: Player two's packed 665-byte turn record at $9B00.
; Deep dive: scores-turns-and-pause
; Reads: tp_restore and tp_name_next_impl.
; Writes: tp_save for player two.
; Side effects: None
; Invariants: PAR4 maps page $27 and PLAYER_INIT gates first restore.
; === End ===
P2_SNAPSHOT equ $9B00

; B holds the selected player count. Snapshot RAM is initialized on save;
; PLAYER_INIT protects unused records from being read before that save.

; Session fields share the low-RAM tile cursor left by the loader. Clear through the ranking
; and handoff bytes without clearing the page-$27 snapshots themselves.

; === Subroutine ===
; Name: tp_new_session_impl
; Type: Subroutine
; Category: session
; Summary: Start a player session and invalidate both turn snapshots.
; Deep dive: scores-turns-and-pause
; Arguments: B = player count (1 or 2).
; Returns: None
; Clobbers: A, B, X, CC
; Reads: None
; Writes: Session control bytes and the eight-byte P2 HUD record.
; Side effects: Player 1 becomes active and ranking starts before the first candidate.
; Invariants: Snapshot storage is populated by tp_save before it is restored.
; Other entry points: None
; === End ===
tp_new_session_impl
        stb     PLAYER_COUNT      ; Write B to the selected player count.
        ldx     #ACTIVE_PLAYER    ; Load X with ACTIVE_PLAYER.
        clra                      ; Zero A.
        clrb                      ; Zero B.
        std     ,x++              ; Zero the next two session bytes and advance X.
        std     ,x++              ; Zero the next two session bytes and advance X.
        deca                      ; Form $FF in A for the initial ranking-candidate cursor.
        std     ,x++              ; Zero the next two session bytes and advance X.
        clr     ,x                ; Clear the field addressed by X.
        ldx     #HUD_P2_SCORE     ; Load X with HUD_P2_SCORE.
        clra                      ; Zero A.
        std     ,x++              ; Zero the next two session bytes and advance X.
        std     ,x++              ; Zero the next two session bytes and advance X.
        std     ,x++              ; Zero the next two session bytes and advance X.
        std     ,x                ; Zero the final pair of bytes in P2's cached score and word-progress record.
        rts                       ; Return to the caller.

; B is 0 for a consumed reserve, 1 for terminal death. Return A nonzero
; only for a pending nonterminal handoff.

; === Subroutine ===
; Name: tp_death_impl
; Type: Subroutine
; Category: session
; Summary: Retire a finished player or save an outgoing turn and schedule the other player.
; Deep dive: scores-turns-and-pause
; Arguments: B = 0 after consuming a reserve or 1 on terminal death.
; Returns: A = 0 for no transition, 1 for Level Start, or 2 for terminal Game Over.
; Clobbers: A, B, X, Y, U, CC
; Reads: PRES_MODE, active player, finished mask and live state.
; Writes: HUD snapshot, active player's persistence record, and applicable turn controls.
; Side effects: Terminal death retains score and stage for eventual Name Entry.
; Invariants: The caller has already handled reserve consumption.
; Other entry points: None
; === End ===
tp_death_impl
        tst     PRES_MODE         ; Test the presentation mode for zero.
        bne     tp_no_switch      ; Branch on nonzero/inequality to return with no handoff.
        tstb                      ; Test B for zero.
        beq     tp_test_survivor  ; Branch on zero/equality to check whether the other player can take over.
        lda     ACTIVE_PLAYER     ; Load A with the active player index.
        inca                      ; Increment A.
        ora     PLAYER_FINISHED   ; Combine A with the finished-player mask.
        sta     PLAYER_FINISHED   ; Write A to the finished-player mask.
        jsr     hud_snapshot_capture_player ; Call hud_snapshot_capture_player.
        lbsr    tp_save           ; Pack the active player's live state into its persistent record.
        lda     #TURN_GAME_OVER   ; Load A with TURN_GAME_OVER.
        sta     TURN_STATE        ; Write A to the pending turn transition.
        rts                       ; Return to the caller.

; The outgoing reserve has already been spent. If the other player is finished, leave the
; current player on the normal same-player respawn path.
tp_test_survivor
        lda     ACTIVE_PLAYER     ; Load A with the active player index.
        eora    #1                ; Toggle the selected bits of A using 1.
        sta     TURN_TARGET       ; Write A to the incoming player index.
        inca                      ; Increment A.
        bita    PLAYER_FINISHED   ; Test A against the finished-player mask.
        bne     tp_no_switch      ; Branch on nonzero/inequality to return with no handoff.
        jsr     hud_snapshot_capture_player ; Call hud_snapshot_capture_player.
        lbsr    tp_save           ; Pack the active player's live state into its persistent record.
        lda     #TURN_LEVEL       ; Load A with TURN_LEVEL.
        sta     TURN_STATE        ; Write A to the pending turn transition.
        rts                       ; Return to the caller.
tp_no_switch
        clra                      ; Zero A.
        rts                       ; Return to the caller.

; Consume the selected Level Start handoff. A is nonzero for restored state.

; === Subroutine ===
; Name: tp_begin_turn_impl
; Type: Subroutine
; Category: session
; Summary: Apply the Level Start handoff, restoring a saved player or preparing fresh initialization.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A = 1 for a restored turn or 0 for fresh initialization.
; Clobbers: A, B, X, Y, U, CC
; Reads: Turn state, target, initialized mask, FRAMES and player snapshot.
; Writes: Active player, live snapshot ranges, entry and render controls, or fresh RNG seed.
; Side effects: A restored turn enters with the reserve already consumed on departure.
; Invariants: This runs before a fresh or restored stage is presented.
; Other entry points: None
; === End ===
tp_begin_turn_impl
        lda     TURN_STATE        ; Load A with the pending turn transition.
        cmpa    #TURN_LEVEL       ; Compare A with TURN_LEVEL.
        bne     tp_initial_p1     ; Branch on nonzero/inequality to handle initial P1 or Demo initialization.
        clr     TURN_STATE        ; Clear the pending turn transition.
        clr     SKULL_SAFE_SLOT   ; Clear the temporary safe skull slot.
        clr     SKULL_DROP_PENDING ; Clear the deferred drop request.
        lda     TURN_TARGET       ; Load A with the incoming player index.
        sta     ACTIVE_PLAYER     ; Write A to the active player index.
        inca                      ; Increment A.
        bita    PLAYER_INIT       ; Test A against the initialized-player mask.
        beq     tp_fresh_other    ; Branch on zero/equality to prepare an uninitialized player.
        lbsr    tp_restore        ; Unpack the active player's saved state into the live ranges.
        clra                      ; Zero A.
        clrb                      ; Zero B.
        std     RENDER_FLAGS      ; Clear the first two bytes of render requests with D = 0.
        clr     RENDER_GATE_ID    ; Clear the first queued gate redraw ID.
        clr     RENDER_GATE2_ID   ; Clear the second queued gate redraw ID.
        clr     ENEMY_RENDER_FLAGS ; Clear the enemy redraw flags.
        clr     HUD_ENTRY_SCORE_PHASE ; Clear the entry score flash phase.
        std     HUD_ENTRY_SCORE_PENS ; Write D to the cached flash pens for both BACK owners.
        clr     ENTITY_CACHE_COLOR ; Clear the cached entity color.
        clr     INITIAL_ENTRY_STATE ; Clear the first-entry state.
        clr     DEATH_STATE       ; Clear the death animation state.
        clr     PICKUP_TIMER      ; Clear the pickup display timer.
        clr     PICKUP_MULTIPLIER ; Clear the pickup display multiplier.
        clr     PLAYER_ANIM       ; Clear the player animation index.
        clr     PLAYER_VISIBLE_ROWS ; Clear the count of actor rows ready to show.
        lda     #8                ; Load A with 8.
        sta     PLAYER_ANIM_TIMER ; Write A to the player animation countdown.
        lda     #1                ; Load A with 1.
        sta     DEATH_TIMER     ; entry reuses the reserve consumed on departure
        rts                       ; Return to the caller.

; A never-started player needs live stage initialization. Seed the random stream from FRAMES
; and mark the incoming slot before returning the fresh-turn result.
tp_fresh_other
        pshs    a                 ; Stack A.
        ldd     FRAMES            ; Load D with the current frame counter.
        eora    #$A7              ; Toggle the selected bits of A using $A7.
        orb     #1                ; Combine B with 1.
        std     RNG_STATE         ; Write D to the per-turn random seed.
        puls    a                 ; Restore A.
        bra     tp_mark_initialized ; Continue at tp_mark_initialized.
tp_initial_p1
        tst     $A7             ; demo uses the same initializer
        beq     tp_no_switch      ; Branch on zero/equality to return with no handoff.
        lda     #1                ; Load A with 1.
tp_mark_initialized
        ora     PLAYER_INIT       ; Combine A with the initialized-player mask.
        sta     PLAYER_INIT       ; Write A to the initialized-player mask.
        bra     tp_no_switch      ; Continue at tp_no_switch.

; Game Over dwell has completed. Keep final snapshots for ranking.

; === Subroutine ===
; Name: tp_after_over_impl
; Type: Subroutine
; Category: session
; Summary: Schedule the other player after Game Over if a survivor remains.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A = TURN_LEVEL when a handoff is scheduled, or 0 when both players have finished.
; Clobbers: A, CC
; Reads: PLAYER_FINISHED and ACTIVE_PLAYER.
; Writes: TURN_TARGET and TURN_STATE on handoff.
; Side effects: Leaves both final snapshots available for Name Entry.
; Invariants: The outgoing player is already retired.
; Other entry points: None
; === End ===
tp_after_over_impl
        lda     PLAYER_FINISHED   ; Load A with the finished-player mask.
        cmpa    #3                ; Compare A with 3.
        beq     tp_no_switch      ; Branch on zero/equality to return with no handoff.
        lda     ACTIVE_PLAYER     ; Load A with the active player index.
        eora    #1                ; Toggle the selected bits of A using 1.
        sta     TURN_TARGET       ; Write A to the incoming player index.
        lda     #TURN_LEVEL       ; Load A with TURN_LEVEL.
        sta     TURN_STATE        ; Write A to the pending turn transition.
        rts                       ; Return to the caller.

; Select the next ranking candidate. Return A=1 for P1, 2 for P2,
; zero after both. Only score and stage are needed by Name Entry.

; === Subroutine ===
; Name: tp_name_next_impl
; Type: Subroutine
; Category: session
; Summary: Read the next final score and stage in P1 then P2 order.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A = 1 for P1, 2 for P2, or 0 at the end of the pass.
; Clobbers: A, B, U, CC
; Reads: Ranking cursor and final snapshots.
; Writes: Ranking cursor, TURN_STATE, SCORE_BCD and STAGE.
; Side effects: Resets the cursor to $FF after both candidates.
; Invariants: The caller begins ranking only after final snapshots exist.
; Other entry points: None
; === End ===
tp_name_next_impl
        clr     TURN_STATE        ; Clear the pending turn transition.
        inc     PLAYER_NAME       ; Increment the Name Entry cursor.
        lda     PLAYER_NAME       ; Load A with the Name Entry cursor.
        cmpa    #2                ; Compare A with 2.
        blo     tp_name_candidate ; Branch if unsigned below to tp_name_candidate.
        lda     #$FF              ; Load A with $FF.
        sta     PLAYER_NAME       ; Write A to the Name Entry cursor.
        clra                      ; Zero A.
        rts                       ; Return to the caller.
tp_name_candidate
        bsr     tp_snapshot_addr  ; Resolve a zero-based player index to its snapshot address.
        ldd     ,u                ; Read the first two packed score bytes from the chosen snapshot.
        std     SCORE_BCD         ; Write D to the packed decimal score.
        lda     2,u               ; Read the third packed score byte.
        sta     SCORE_BCD+2       ; Write A to SCORE_BCD+2.
        lda     4,u               ; Read the saved stage after the reserve byte.
        sta     STAGE             ; Write A to the live stage number.
        lda     PLAYER_NAME       ; Load A with the Name Entry cursor.
        inca                      ; Increment A.
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: tp_save
; Type: Subroutine
; Category: session
; Summary: Pack the active player's live state into its persistent record.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A = 0, U advanced past the saved record.
; Clobbers: A, B, X, Y, U, CC
; Reads: ACTIVE_PLAYER, tp_ranges and live state.
; Writes: Active player's 665-byte snapshot.
; Side effects: None
; Invariants: Page $27 is mapped through PAR4 and live maze data through PAR5.
; Other entry points: None
; === End ===
tp_save
        lda     ACTIVE_PLAYER     ; Load A with the active player index.
        bsr     tp_snapshot_addr  ; Resolve a zero-based player index to its snapshot address.
        clra                      ; Zero A.
        bra     tp_transfer       ; Continue at tp_transfer.

; === Subroutine ===
; Name: tp_restore
; Type: Subroutine
; Category: session
; Summary: Unpack the active player's saved state into the live ranges.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A = 1, U advanced past the restored record.
; Clobbers: A, B, X, Y, U, CC
; Reads: ACTIVE_PLAYER, tp_ranges and the selected snapshot.
; Writes: Discontiguous live state ranges.
; Side effects: Replaces the current live maze, score and skull inventory.
; Invariants: The selected snapshot has already been saved.
; Other entry points: tp_transfer - A = 0 to save or 1 to restore; U = selected snapshot base. A retains the operation and U advances through the record.
; === End ===
tp_restore
        lda     ACTIVE_PLAYER     ; Load A with the active player index.
        bsr     tp_snapshot_addr  ; Resolve a zero-based player index to its snapshot address.
        lda     #1                ; Load A with 1.
tp_transfer
        pshs    a                 ; Stack A.
        ldy     #tp_ranges        ; Load Y with tp_ranges.

; X starts at the live span and U at the packed span. Restore swaps the pointers for the
; copy, then swaps them back so U always advances through the record.
tp_range
        ldx     ,y++              ; Read the live-state address and advance to its count word.
        beq     tp_transfer_done  ; Branch on zero/equality to return after the last range.
        ldd     ,y++              ; Read the byte count and advance to the next pair.
        tst     ,s                ; Test the field addressed by S for zero.
        beq     tp_store_range    ; Branch on zero/equality to copy live state into the snapshot.
        ; Swap live and snapshot pointers for the copy, then advance both.
        exg     x,u               ; Swap the live and packed pointers for the directional copy.
        bsr     tp_copy_range     ; Copy one contiguous span in the direction chosen by the caller.
        exg     x,u               ; Swap the live and packed pointers for the directional copy.
        bra     tp_range          ; Continue at tp_range.
tp_store_range
        bsr     tp_copy_range     ; Copy one contiguous span in the direction chosen by the caller.
        bra     tp_range          ; Continue at tp_range.

; === Subroutine ===
; Name: tp_copy_range
; Type: Subroutine
; Category: session
; Summary: Copy one contiguous span in the direction chosen by the caller.
; Deep dive: scores-turns-and-pause
; Arguments: X = source, U = destination, D = nonzero byte count.
; Returns: X and U = first bytes past their spans. Y is preserved.
; Clobbers: A, CC
; Reads: Source span.
; Writes: Destination span.
; Side effects: None
; Invariants: The source and destination are disjoint.
; Other entry points: None
; === End ===
tp_copy_range
        pshs    y                 ; Stack Y.
        tfr     d,y               ; Copy D into Y.
tp_copy_byte
        lda     ,x+               ; Fetch the next byte from the selected copy source.
        sta     ,u+               ; Append the byte to the selected copy destination.
        leay    -1,y              ; Count down the remaining bytes and update Z.
        bne     tp_copy_byte      ; Branch on nonzero/inequality to tp_copy_byte.
        puls    y,pc              ; Restore Y,PC and return.
tp_transfer_done
        puls    a,pc              ; Restore A,PC and return.

; === Subroutine ===
; Name: tp_snapshot_addr
; Type: Subroutine
; Category: session
; Summary: Resolve a zero-based player index to its snapshot address.
; Deep dive: scores-turns-and-pause
; Arguments: A = 0 for P1 or 1 for P2.
; Returns: U = snapshot base. A is preserved.
; Clobbers: U, CC
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Addresses are valid with page $27 in PAR4.
; Other entry points: None
; === End ===
tp_snapshot_addr
        ldu     #P1_SNAPSHOT      ; Load U with P1_SNAPSHOT.
        tsta                      ; Test A for zero.
        beq     tp_snapshot_ready ; Branch on zero/equality to tp_snapshot_ready.
        ldu     #P2_SNAPSHOT      ; Load U with P2_SNAPSHOT.
tp_snapshot_ready
        rts                       ; Return to the caller.

; The first fields pack score and reserve/stage data at the head so Name Entry can read
; directly. The page-$34 ranges retain the maze, gates and entities. The skull inventory is
; the final byte.

; === Table ===
; Name: tp_ranges
; Type: Table
; Category: session
; Summary: Ordered live address and byte-count pairs used to pack both snapshots.
; Deep dive: scores-turns-and-pause
; Reads: tp_save and tp_restore.
; Writes: None
; Side effects: None
; Invariants: The zero address terminator has no count. The preceding lengths total 665 bytes.
; === End ===
tp_ranges
        fdb $001D,3,$0023,4,$002F,7,$003B,3,$0049,1,$00A8,1
        fdb $A000,576,$A240,20,$A2FE,1,$A380,48,SKULLS_LEFT,1,0

; === Subroutine ===
; Name: tp_reset_enemies_impl
; Type: Subroutine
; Category: gameplay
; Summary: Reset enemy, freeze, pursuit and render history for a new life.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Box timer configuration.
; Writes: Enemy records, AI workspace, actor history, and transient skull and pickup state.
; Side effects: Reloads the enemy-box timer.
; Invariants: Flow nodes begin with the $FF unvisited sentinel.
; Other entry points: None
; === End ===
tp_reset_enemies_impl
        clr     SKULL_SAFE_SLOT   ; Clear the temporary safe skull slot.
        clr     SKULL_DROP_PENDING ; Clear the deferred drop request.
        clr     ENEMY_NORMAL_CURSOR ; Clear ENEMY_NORMAL_CURSOR.
        lda     #$FF              ; Load A with $FF.
        sta     ENEMY_PENDING_TYPE ; Write A to ENEMY_PENDING_TYPE.
        sta     ENEMY_CACHE_TYPE  ; Write A to ENEMY_CACHE_TYPE.
        clr     ENEMY_ANIM        ; Clear ENEMY_ANIM.
        lda     #8                ; Load A with 8.
        sta     ENEMY_TIMER       ; Write A to ENEMY_TIMER.
        jsr     reload_box_timer  ; Call reload_box_timer.
        clr     VEG_STATE         ; Clear VEG_STATE.
        clr     ENEMY_DEATH_LATCH ; Clear ENEMY_DEATH_LATCH.
        clr     PLAYER_TICK_PENDING ; Clear PLAYER_TICK_PENDING.
        clr     ENEMY_OLD_VALID   ; Clear ENEMY_OLD_VALID.
        clr     ENEMY_CAPTURE_DIRTY ; Clear ENEMY_CAPTURE_DIRTY.
        ldx     #ENEMY_OLD_FB     ; Load X with ENEMY_OLD_FB.
        clra                      ; Zero A.
        clrb                      ; Zero B.
        std     BOX_INDEX         ; Write D to BOX_INDEX.
        std     ENEMY_ACTIVE      ; Write D to ENEMY_ACTIVE.
        std     FREEZE_TIMER      ; Write D to FREEZE_TIMER.
        std     ENEMY_NEST_DIRTY  ; Write D to ENEMY_NEST_DIRTY.
        std     ,x                ; Write D to the field addressed by X.
        std     2,x               ; Write D to the field at X + 2.
        std     4,x               ; Write D to the field at X + 4.
        std     6,x               ; Write D to the field at X + 6.
        std     ENEMY_BG_RING     ; Write D to ENEMY_BG_RING.
        std     ENEMY_BG_RING+2   ; Write D to ENEMY_BG_RING+2.
        ldx     #ENEMY_TABLE      ; Load X with ENEMY_TABLE.
        ldb     #32               ; Load B with 32.

; Clear the full enemy array before resetting the pursuit queue and filling the flow field
; with the unvisited marker.
reset_enemy_clear
        clr     ,x+               ; Clear the field at X and advance the pointer.
        decb                      ; Decrement B.
        bne     reset_enemy_clear ; Branch on nonzero/inequality to reset_enemy_clear.
        ldx     #AI_BFS_HEAD      ; Load X with AI_BFS_HEAD.
        std     ,x++              ; Write D to the field at X and advance the pointer.
        std     ,x++              ; Write D to the field at X and advance the pointer.
        std     ,x++              ; Write D to the field at X and advance the pointer.
        std     ,x                ; Write D to the field addressed by X.
        ldx     #AI_FLOW_FIELD    ; Load X with AI_FLOW_FIELD.
        ldd     #$FF00+AI_FLOW_NODES ; Load D with $FF00+AI_FLOW_NODES.
ai_reset_field
        sta     ,x+               ; Write A to the field at X and advance the pointer.
        decb                      ; Decrement B.
        bne     ai_reset_field    ; Branch on nonzero/inequality to ai_reset_field.
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: tp_init_game_impl
; Type: Subroutine
; Category: gameplay
; Summary: Initialize the live score, stage, reserves and first-entry state.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Presentation context, Options and maze constants.
; Writes: Score, HUD validity, stage, actor entry, render and bonus state.
; Side effects: Tail-calls reset_bonus_colour after reloading the box timer.
; Invariants: The unattended demo uses three lives and stage one.
; Other entry points: None
; === End ===
tp_init_game_impl
        clr     HUD_PLAYER_VALID  ; Clear the HUD snapshot validity mask.
        clr     HUD_ENTRY_SCORE_PHASE ; Clear the entry score flash phase.
        clr     HUD_ENTRY_SCORE_PENS ; Clear the cached flash pens for both BACK owners.
        clr     HUD_ENTRY_SCORE_PENS+1 ; Clear HUD_ENTRY_SCORE_PENS+1.
        clr     FB_INIT_STATE     ; Clear FB_INIT_STATE.
        clra                      ; Zero A.
        clrb                      ; Zero B.
        std     RENDER_FLAGS      ; Write D to the queued render flags.
        clr     RENDER_GATE_ID    ; Clear the first queued gate redraw ID.
        clr     RENDER_GATE2_ID   ; Clear the second queued gate redraw ID.
        clr     ENEMY_RENDER_FLAGS ; Clear the enemy redraw flags.
        std     SCORE_BCD         ; Write D to the packed decimal score.
        clr     SCORE_BCD+2       ; Clear SCORE_BCD+2.
        std     SPECIAL_BITS      ; Write D to the SPECIAL progress mask.
        lda     #3                ; Load A with 3.
        ldb     #1                ; Load B with 1.
        tst     $A7             ; presentation context: zero is unattended demo
        beq     igs_defaults      ; Branch on zero/equality to igs_defaults.
        lda     $EA               ; Load A with $EA.
        ldb     $EB               ; Load B with $EB.
igs_defaults
        pshs    a                 ; Stack A.
        lda     MENU_BONUS_LIFE   ; Load A with MENU_BONUS_LIFE.
        sta     NEXT_BONUS_BCD    ; Write A to NEXT_BONUS_BCD.
        puls    a                 ; Restore A.
        sta     LIVES             ; Write A to the live reserve count.
        stb     STAGE             ; Write B to the live stage number.
        lda     #MAZE_DOT_COUNT   ; Load A with MAZE_DOT_COUNT.
        sta     DOTS_LEFT         ; Write A to the remaining dot count.
        clr     STAGE_PENDING     ; Clear the pending stage transition.
        clr     PRES_INTERMISSION ; Clear the queued intermission.
        clr     DEATH_TIMER       ; Clear the death/entry countdown.
        clr     DEATH_STATE       ; Clear the death animation state.
        clr     INITIAL_ENTRY_STATE ; Clear the first-entry state.
        clr     PLAYER_VISIBLE_ROWS ; Clear the count of actor rows ready to show.
        clr     PLAYER_ANIM       ; Clear the player animation index.
        lda     #8                ; Load A with 8.
        sta     PLAYER_ANIM_TIMER ; Write A to the player animation countdown.
        clr     PLAYER_TICK_PENDING ; Clear PLAYER_TICK_PENDING.
        clr     PICKUP_TIMER      ; Clear the pickup display timer.
        clr     PICKUP_MULTIPLIER ; Clear the pickup display multiplier.
        clr     TURN_SNAP         ; Clear TURN_SNAP.
        lda     #1                ; Load A with 1.
        sta     MULTIPLIER        ; Write A to MULTIPLIER.
        jsr     reload_box_timer  ; Call reload_box_timer.
        clr     BOX_INDEX         ; Clear BOX_INDEX.
        clr     BOX_PHASE         ; Clear BOX_PHASE.
        jmp     reset_bonus_colour ; Transfer control to reset_bonus_colour.

; PAR4 is borrowed for this routine. All four generated HUD fields are below
; the PAR4 framebuffer window; the guard rejects a layout that crosses it.
        ifgt PRESENTATION_HUD_P2_SCORE_DST+7*160+24-$8000
        error "Player scores cross the PAR4 framebuffer window"
        endc
; The common score renderer temporarily borrows PAR5 and restores it.

; === Subroutine ===
; Name: hud_player_scores
; Type: Subroutine
; Category: rendering
; Summary: Paint score fields and identify the active player on the composition surface.
; Deep dive: scores-turns-and-pause
; Arguments: BACK mapped at the HUD destinations.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Player count, active player, snapshotted scores, render flags and label glyphs.
; Writes: BACK pixels and HUD scratch.
; Side effects: In 1P, clears P2 fields during a stage redraw.
; Invariants: All four HUD destinations lie below the borrowed PAR4 window.
; Other entry points: None
; === End ===
hud_player_scores
        ldb     #TEXT_SCORE       ; Load B with TEXT_SCORE.
        lda     PLAYER_COUNT      ; Load A with the selected player count.
        cmpa    #2                ; Compare A with 2.
        bne     hps_first_score   ; Branch on nonzero/inequality to hps_first_score.
        tst     ACTIVE_PLAYER     ; Test the active player index for zero.
        beq     hps_first_label   ; Branch on zero/equality to hps_first_label.
        ldb     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE ; Load B with TEXT_INSTRUCTION_MULTIPLIER_INACTIVE.
hps_first_label
        stb     HUD_COLOR         ; Write B to the current HUD ink pen.
        ldx     #PRESENTATION_HUD_P1_LABEL_DST ; Load X with PRESENTATION_HUD_P1_LABEL_DST.
        ldu     #hps_first_glyphs ; Load U with hps_first_glyphs.
        bsr     hps_label         ; Draw a three-glyph rank label from its source-glyph indices.
        ldb     HUD_COLOR         ; Load B with the current HUD ink pen.
hps_first_score
        ldx     #HUD_P1_SCORE     ; Load X with HUD_P1_SCORE.
        ldy     #PRESENTATION_HUD_P1_SCORE_DST ; Load Y with PRESENTATION_HUD_P1_SCORE_DST.
        jsr     PRES_MODULE_DRAW_SCORE ; Call PRES_MODULE_DRAW_SCORE.
        lda     PLAYER_COUNT      ; Load A with the selected player count.
        cmpa    #2                ; Compare A with 2.
        bne     hps_hide_second   ; Branch on nonzero/inequality to handle the unused P2 fields.
        ldb     #TEXT_SCORE       ; Load B with TEXT_SCORE.
        tst     ACTIVE_PLAYER     ; Test the active player index for zero.
        bne     hps_second_label  ; Branch on nonzero/inequality to hps_second_label.
        ldb     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE ; Load B with TEXT_INSTRUCTION_MULTIPLIER_INACTIVE.
hps_second_label
        stb     HUD_COLOR         ; Write B to the current HUD ink pen.
        ldx     #PRESENTATION_HUD_P2_LABEL_DST ; Load X with PRESENTATION_HUD_P2_LABEL_DST.
        ldu     #hps_second_glyphs ; Load U with hps_second_glyphs.
        bsr     hps_label         ; Draw a three-glyph rank label from its source-glyph indices.
        ldb     HUD_COLOR         ; Load B with the current HUD ink pen.
        ldx     #HUD_P2_SCORE     ; Load X with HUD_P2_SCORE.
        ldy     #PRESENTATION_HUD_P2_SCORE_DST ; Load Y with PRESENTATION_HUD_P2_SCORE_DST.
        jmp     PRES_MODULE_DRAW_SCORE ; Transfer control to PRES_MODULE_DRAW_SCORE.
hps_hide_second
        lda     RENDER_FLAGS      ; Load A with the queued render flags.
        bita    #RF_STAGE         ; Test A against RF_STAGE.
        beq     hps_done          ; Branch on zero/equality to return without another score operation.
        clr     HUD_COLOR         ; Clear the current HUD ink pen.
        ldx     #PRESENTATION_HUD_P2_LABEL_DST ; Load X with PRESENTATION_HUD_P2_LABEL_DST.
        ldb     #PRESENTATION_HUD_P2_LABEL_WIDTH ; Load B with PRESENTATION_HUD_P2_LABEL_WIDTH.
        bsr     hps_blank_field   ; Clear a row of score or label tile cells.
        ldx     #PRESENTATION_HUD_P2_SCORE_DST ; Load X with PRESENTATION_HUD_P2_SCORE_DST.
        ldb     #PRESENTATION_HUD_P2_SCORE_WIDTH ; Load B with PRESENTATION_HUD_P2_SCORE_WIDTH.

; === Subroutine ===
; Name: hps_blank_field
; Type: Subroutine
; Category: rendering
; Summary: Clear a row of score or label tile cells.
; Deep dive: scores-turns-and-pause
; Arguments: X = destination, B = positive width in tiles, HUD_COLOR = 0.
; Returns: B = 0, X advanced by four bytes per tile.
; Clobbers: A, B, X, Y, U, CC
; Reads: HUD_COLOR and tile count.
; Writes: Selected BACK field.
; Side effects: None
; Invariants: Glyph zero and pen zero are the clear inputs.
; Other entry points: None
; === End ===
hps_blank_field
        pshs    b,x               ; Stack B,X.
        clra                      ; Zero A.
        jsr     PRES_MAIN_SHARED_MASK ; Call PRES_MAIN_SHARED_MASK.
        puls    b,x               ; Restore B,X.
        leax    4,x               ; Point X at the field at X + 4.
        decb                      ; Decrement B.
        bne     hps_blank_field   ; Branch on nonzero/inequality to hps_blank_field.
hps_done
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: hps_label
; Type: Subroutine
; Category: rendering
; Summary: Draw a three-glyph rank label from its source-glyph indices.
; Deep dive: scores-turns-and-pause
; Arguments: X = destination, U = index stream, HUD_COLOR = pen.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Three glyph indices and stage_source_glyphs.
; Writes: Selected BACK field.
; Side effects: None
; Invariants: Each 8-pixel tile occupies four bytes across a raster row. Rank labels read three indices.
; Other entry points: None
; === End ===
hps_label
        ldb     #3                ; Load B with 3.
hps_label_glyph
        pshs    b,x               ; Stack B,X.
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        ldy     #stage_source_glyphs ; Load Y with stage_source_glyphs.
        lda     a,y               ; Load A with a,y.
        jsr     PRES_MAIN_SHARED_MASK ; Call PRES_MAIN_SHARED_MASK.
        puls    b,x               ; Restore B,X.
        leax    4,x               ; Point X at the field at X + 4.
        decb                      ; Decrement B.
        bne     hps_label_glyph   ; Branch on nonzero/inequality to hps_label_glyph.
        rts                       ; Return to the caller.

; === Table ===
; Name: hps_first_glyphs
; Type: Table
; Category: rendering
; Summary: Three indices into stage_source_glyphs for the 1ST label.
; Deep dive: scores-turns-and-pause
; Reads: hps_label.
; Writes: None
; Side effects: None
; Invariants: Exactly three one-byte source indices.
; === End ===
hps_first_glyphs
        fcb     1,28,29

; === Table ===
; Name: hps_second_glyphs
; Type: Table
; Category: rendering
; Summary: Three indices into stage_source_glyphs for the 2ND label.
; Deep dive: scores-turns-and-pause
; Reads: hps_label.
; Writes: None
; Side effects: None
; Invariants: Exactly three one-byte source indices.
; === End ===
hps_second_glyphs
        fcb     2,23,13
        include "ladybug_stage_glyphs.inc"

; === Subroutine ===
; Name: tp_build_gate_lists_impl
; Type: Subroutine
; Category: gameplay
; Summary: Build the bounds and cached entity replay tuples for every gate.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Gate positions, neighbor table, active stage entities and cache layout.
; Writes: GATE_ENTITY_LISTS and gate/entity scan scratch.
; Side effects: Includes neighboring gate damage where authored.
; Invariants: Records contain four bounds bytes, a count and six bytes per tuple.
; Other entry points: None
; === End ===
tp_build_gate_lists_impl
        clr     GATE_ID           ; Clear the gate scan index.

; Each gate has a fixed-size replay record. First derive its redraw rectangle from the gate
; origin, then union it with the optional neighboring rectangle.
bgel_gate
        lda     GATE_ID           ; Load A with the gate scan index.
        ldb     #GATE_ENTITY_RECORD_SIZE ; Load B with GATE_ENTITY_RECORD_SIZE.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        addd    #GATE_ENTITY_LISTS ; Add to D: GATE_ENTITY_LISTS.
        tfr     d,y               ; Copy D into Y.
        clr     ,y                ; Clear the first byte of this gate's replay record.
        lda     GATE_ID           ; Load A with the gate scan index.
        ldb     #3                ; Load B with 3.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        ldx     #maze_gates       ; Load X with maze_gates.
        leax    d,x               ; Point X at d,x.
        lda     ,x                ; Load A with the field addressed by X.
        suba    #2                ; Subtract from A: 2.
        sta     GATE_START_X      ; Write A to the gate left bound.
        lda     ,x                ; Load A with the field addressed by X.
        inca                      ; Increment A.
        sta     GATE_END_X        ; Write A to the gate right bound.
        lda     1,x               ; Load A with the field at X + 1.
        suba    #2                ; Subtract from A: 2.
        sta     GATE_START_Y      ; Write A to the gate top bound.
        lda     1,x               ; Load A with the field at X + 1.
        inca                      ; Increment A.
        sta     GATE_END_Y        ; Write A to the gate bottom bound.
        ldx     #gate_redraw_neighbors ; Load X with gate_redraw_neighbors.
        ldb     GATE_ID           ; Load B with the gate scan index.
        lda     b,x               ; Load A with b,x.
        beq     bgel_scan         ; Branch on zero/equality to begin the entity scan with the final bounds.
        deca                      ; Decrement A.
        ldb     #3                ; Load B with 3.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        ldx     #maze_gates       ; Load X with maze_gates.
        leax    d,x               ; Point X at d,x.
        lda     ,x                ; Load A with the field addressed by X.
        suba    #2                ; Subtract from A: 2.
        cmpa    GATE_START_X      ; Compare A with the gate left bound.
        bhs     bgel_neighbor_end_x ; Branch if unsigned at or above to bgel_neighbor_end_x.
        sta     GATE_START_X      ; Write A to the gate left bound.
bgel_neighbor_end_x
        lda     ,x                ; Load A with the field addressed by X.
        inca                      ; Increment A.
        cmpa    GATE_END_X        ; Compare A with the gate right bound.
        bls     bgel_neighbor_start_y ; Branch if unsigned at or below to bgel_neighbor_start_y.
        sta     GATE_END_X        ; Write A to the gate right bound.
bgel_neighbor_start_y
        lda     1,x               ; Load A with the field at X + 1.
        suba    #2                ; Subtract from A: 2.
        cmpa    GATE_START_Y      ; Compare A with the gate top bound.
        bhs     bgel_neighbor_end_y ; Branch if unsigned at or above to bgel_neighbor_end_y.
        sta     GATE_START_Y      ; Write A to the gate top bound.
bgel_neighbor_end_y
        lda     1,x               ; Load A with the field at X + 1.
        inca                      ; Increment A.
        cmpa    GATE_END_Y        ; Compare A with the gate bottom bound.
        bls     bgel_scan         ; Branch if unsigned at or below to begin the entity scan with the final bounds.
        sta     GATE_END_Y        ; Write A to the gate bottom bound.

; Write the bounds, then walk the stage entity table and its matching cache in parallel. An
; occupied entity contributes exactly one tuple when its footprint intersects.
bgel_scan
        ldd     GATE_START_X      ; Load D with the gate left bound.
        std     ,y                ; Store the first X/Y bounds pair.
        ldd     GATE_END_X        ; Load D with the gate right bound.
        std     2,y               ; Store the second X/Y bounds pair.
        clr     4,y               ; Initialize the tuple count in the gate record.
        sty     OBJ_SOURCE        ; Write Y to the current gate record pointer.
        clr     GATE_COPY_COUNT   ; Clear the intersecting entity count.
        leay    5,y               ; Step over the five-byte header to the first tuple.
        ldx     #ENTITY_TABLE     ; Load X with ENTITY_TABLE.
        lda     ENTITY_COUNT      ; Load A with the stage entity count.
        sta     ENTITY_WORK       ; Write A to the remaining entity count.
        ldu     #ENTITY_GATE_CACHE ; Load U with ENTITY_GATE_CACHE.
bgel_entity
        tst     2,x               ; Test the field at X + 2 for zero.
        beq     bgel_next         ; Branch on zero/equality to advance to the next entity.
        pshs    y                 ; Stack Y.
        ldy     OBJ_SOURCE        ; Load Y with the current gate record pointer.
        lbsr    skull_gate_intersects ; Test whether a two-cell entity overlaps the gate's redraw rectangle.
        puls    y                 ; Restore Y.
        bcc     bgel_next         ; Branch if carry is clear to advance to the next entity.
        inc     GATE_COPY_COUNT   ; Increment the intersecting entity count.
        lbsr    gate_entity_tuple ; Append pointers and a top-left framebuffer address for one entity.
bgel_next
        leau    128,u             ; Advance one entity's cache allocation.
        leax    4,x               ; Advance one four-byte entity record.
        dec     ENTITY_WORK       ; Decrement the remaining entity count.
        bne     bgel_entity       ; Branch on nonzero/inequality to bgel_entity.
        ldy     OBJ_SOURCE        ; Load Y with the current gate record pointer.
        lda     GATE_COPY_COUNT   ; Load A with the intersecting entity count.
        sta     4,y               ; Write A to the field at Y + 4.
        inc     GATE_ID           ; Increment the gate scan index.
        lda     GATE_ID           ; Load A with the gate scan index.
        cmpa    #MAZE_GATE_COUNT  ; Compare A with MAZE_GATE_COUNT.
        lblo    bgel_gate         ; Branch if unsigned below to bgel_gate.
        rts                       ; Return to the caller.


; Aligned player coordinate is stable even after a mid-cell reversal.

; === Subroutine ===
; Name: tp_skull_tick_impl
; Type: Subroutine
; Category: gameplay
; Summary: Resolve a deferred skull drop at the aligned player cell.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Pending request, player cell, navigation, gate ownership and entity slots.
; Writes: On success, installs entity, spends a skull and queues replay on both owners.
; Side effects: Records a safety slot until departure and appends intersecting gate tuples.
; Invariants: An occupied cell, a gate-owned cell, or an invalid navigation cell leaves the request pending.
; Other entry points: None
; === End ===
tp_skull_tick_impl
        ldb     SKULL_SAFE_SLOT   ; Load B with the temporary safe skull slot.
        beq     tst_request       ; Branch on zero/equality to tst_request.
        decb                      ; Decrement B.
        lslb                      ; Shift B left through carry.
        lslb                      ; Shift B left through carry.
        ldx     #ENTITY_TABLE     ; Load X with ENTITY_TABLE.
        abx                       ; Add unsigned B to the base pointer in X.
        ldd     PLAYER_CELL_X     ; Load D with the aligned player X/Y cell.
        cmpd    ,x                ; Compare D with the field addressed by X.
        beq     tst_request       ; Branch on zero/equality to tst_request.
        clr     SKULL_SAFE_SLOT   ; Clear the temporary safe skull slot.
tst_request
        tst     SKULL_DROP_PENDING ; Test the deferred drop request for zero.
        lbeq    tst_done          ; Branch on zero/equality to leave the request unresolved or finish gate replay.
        ldd     PLAYER_CELL_X     ; Load D with the aligned player X/Y cell.
        std     TEST_X            ; Write D to TEST_X.
        jsr     test_cell_offset  ; Call test_cell_offset.
        ldx     #maze_gate_owner  ; Load X with maze_gate_owner.
        tst     d,x               ; Test d,x for zero.
        lbne    tst_done          ; Branch on nonzero/inequality to leave the request unresolved or finish gate replay.
        ldx     #maze_nav         ; Load X with maze_nav.
        lda     d,x               ; Load A with d,x.
        anda    #$2F              ; Mask A with $2F.
        lbeq    tst_done          ; Branch on zero/equality to leave the request unresolved or finish gate replay.
        bita    #$20              ; Test A against $20.
        lbne    tst_done          ; Branch on nonzero/inequality to leave the request unresolved or finish gate replay.

        ldx     #ENTITY_TABLE     ; Load X with ENTITY_TABLE.
        ldb     ENTITY_COUNT      ; Load B with the stage entity count.
        lslb                      ; Shift B left through carry.
        lslb                      ; Shift B left through carry.
        leay    b,x               ; Point Y at b,x.
        ldd     #0              ; first never-spent slot
        pshs    d                 ; Stack D.

; Remember the first never-spent slot while scanning every record for a live entity in the
; requested cell. A spent but inactive slot cannot be recycled.
tst_scan
        tst     1,x               ; A zero Y coordinate identifies a never-used slot.
        bne     tst_occupied      ; Branch on nonzero/inequality to tst_occupied.
        tst     ,s                ; Check the high byte of the remembered page-$34 pointer.
        bne     tst_next          ; Branch on nonzero/inequality to advance to the next candidate slot.
        stx     ,s                ; Remember the first unspent slot address.
        bra     tst_next          ; Continue at tst_next.
tst_occupied
        tst     2,x               ; Check whether the spent slot still hosts an active entity.
        beq     tst_next          ; Branch on zero/equality to advance to the next candidate slot.
        ldd     PLAYER_CELL_X     ; Load D with the aligned player X/Y cell.
        cmpd    ,x                ; Compare the request cell against this active entity position.
        beq     tst_blocked       ; Branch on zero/equality to reject the occupied coordinate.
tst_next
        leax    4,x               ; Point X at the field at X + 4.
        pshs    x                 ; Stack X.
        cmpy    ,s++              ; Test the candidate pointer against the table end and pop the comparison word.
        bhi     tst_scan          ; Branch if unsigned above to tst_scan.
        puls    x                 ; Restore X.
        cmpx    #0                ; Compare X with 0.
        lbeq    tst_done          ; Branch on zero/equality to leave the request unresolved or finish gate replay.
        ldd     PLAYER_CELL_X     ; Load D with the aligned player X/Y cell.
        std     ,x                ; Install the skull's aligned X/Y cell.
        ldd     #ENTITY_SKULL*256+OBJECT_SKULL ; Load D with ENTITY_SKULL*256+OBJECT_SKULL.
        std     2,x               ; Install both entity kind and art identifier.
        dec     SKULLS_LEFT       ; Decrement the active skull inventory.
        clr     SKULL_DROP_PENDING ; Clear the deferred drop request.

        tfr     x,d               ; Copy X into D.
        subd    #ENTITY_TABLE     ; Subtract from D: ENTITY_TABLE.
        lsrb                      ; Shift B right through carry.
        lsrb                      ; Shift B right through carry.
        ldy     #skull_slot_bits  ; Load Y with skull_slot_bits.
        lda     b,y               ; Load A with b,y.
        pshs    a                 ; Stack A.
        incb                      ; Increment B.
        stb     SKULL_SAFE_SLOT   ; Write B to the temporary safe skull slot.
        decb                      ; Decrement B.
        lda     #128              ; Load A with 128.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        addd    #ENTITY_GATE_CACHE ; Add to D: ENTITY_GATE_CACHE.
        tfr     d,u               ; Copy D into U.
        clr     ,u                ; Clear the field addressed by U.
        lda     ,s                ; Load A with the field addressed by S.
        ora     FB_META_A+FBM_SKULL_PENDING ; Combine A with FB_META_A+FBM_SKULL_PENDING.
        sta     FB_META_A+FBM_SKULL_PENDING ; Write A to FB_META_A+FBM_SKULL_PENDING.
        puls    a                 ; Restore A.
        ora     FB_META_B+FBM_SKULL_PENDING ; Combine A with FB_META_B+FBM_SKULL_PENDING.
        sta     FB_META_B+FBM_SKULL_PENDING ; Write A to FB_META_B+FBM_SKULL_PENDING.

        ldy     #GATE_ENTITY_LISTS ; Load Y with GATE_ENTITY_LISTS.

; A new skull joins every intersecting gate's tuple list. The next tuple starts five bytes
; after the header plus six bytes per existing entry.
tst_gate
        bsr     skull_gate_intersects ; Test whether a two-cell entity overlaps the gate's redraw rectangle.
        bcc     tst_gate_next     ; Branch if carry is clear to tst_gate_next.
        pshs    y                 ; Stack Y.
        lda     4,y               ; Read the current gate tuple count.
        inc     4,y               ; Account for the skull tuple about to be appended.
        ldb     #6                ; Use six bytes per existing tuple to locate the append point.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        leay    d,y               ; Point Y at d,y.
        leay    5,y               ; Point Y at the field at Y + 5.
        bsr     gate_entity_tuple ; Append pointers and a top-left framebuffer address for one entity.
        puls    y                 ; Restore Y.
tst_gate_next
        leay    GATE_ENTITY_RECORD_SIZE,y ; Point Y at GATE_ENTITY_RECORD_SIZE,y.
        cmpy    #GATE_ENTITY_LISTS+MAZE_GATE_COUNT*GATE_ENTITY_RECORD_SIZE ; Compare Y with GATE_ENTITY_LISTS+MAZE_GATE_COUNT*GATE_ENTITY_RECORD_SIZE.
        blo     tst_gate          ; Branch if unsigned below to tst_gate.
tst_done
        rts                       ; Return to the caller.
tst_blocked
        leas    2,s               ; Discard 2 stack bytes.
        rts                       ; Return to the caller.

; === Table ===
; Name: skull_slot_bits
; Type: Table
; Category: gameplay
; Summary: One pending-overlay bit for each of the six skull slots.
; Deep dive: scores-turns-and-pause
; Reads: tp_skull_tick_impl.
; Writes: None
; Side effects: None
; Invariants: Slot zero is bit zero and slot five is bit five.
; === End ===
skull_slot_bits
        fcb     1,2,4,8,16,32

; X is the entity and Y is the precomputed gate record.

; === Subroutine ===
; Name: skull_gate_intersects
; Type: Subroutine
; Category: gameplay
; Summary: Test whether a two-cell entity overlaps the gate's redraw rectangle.
; Deep dive: scores-turns-and-pause
; Arguments: X = entity record, Y = gate record.
; Returns: Carry set for overlap, clear otherwise.
; Clobbers: A, CC
; Reads: Entity X/Y and stored inclusive bounds.
; Writes: None
; Side effects: None
; Invariants: The entity's stored position is the lower-right cell of its footprint.
; Other entry points: None
; === End ===
skull_gate_intersects
        lda     1,x               ; Load A with the field at X + 1.
        beq     sgi_no            ; Branch on zero/equality to return with carry clear for no overlap.
        cmpa    1,y               ; Compare A with the field at Y + 1.
        blo     sgi_no            ; Branch if unsigned below to return with carry clear for no overlap.
        deca                      ; Decrement A.
        cmpa    3,y               ; Compare A with the field at Y + 3.
        bhi     sgi_no            ; Branch if unsigned above to return with carry clear for no overlap.
        lda     ,x                ; Load A with the field addressed by X.
        cmpa    ,y                ; Compare A with the field addressed by Y.
        blo     sgi_no            ; Branch if unsigned below to return with carry clear for no overlap.
        deca                      ; Decrement A.
        cmpa    2,y               ; Compare A with the field at Y + 2.
        bhi     sgi_no            ; Branch if unsigned above to return with carry clear for no overlap.
        orcc    #1                ; Set carry to report an intersection.
        rts                       ; Return to the caller.
sgi_no
        andcc   #$FE              ; Clear carry to report no intersection.
        rts                       ; Return to the caller.

; Append the same six-byte cache tuple on stage load or a live drop.

; === Subroutine ===
; Name: gate_entity_tuple
; Type: Subroutine
; Category: gameplay
; Summary: Append pointers and a top-left framebuffer address for one entity.
; Deep dive: scores-turns-and-pause
; Arguments: X = entity, U = cache, Y = next tuple destination.
; Returns: Y advanced by six bytes. X and U are preserved.
; Clobbers: A, B, Y, CC
; Reads: Entity coordinates and framebuffer base.
; Writes: Three words at Y.
; Side effects: None
; Invariants: The framebuffer spans 160 bytes per raster line and eight raster lines per cell.
; Other entry points: None
; === End ===
gate_entity_tuple
        stx     ,y++              ; Append the entity pointer and advance one word.
        stu     ,y++              ; Append the corresponding cache pointer and advance one word.
        pshs    u                 ; Stack U.
        lda     1,x               ; Load A with the field at X + 1.
        deca                      ; Decrement A.
        ldb     #5                ; Scale the tile row by five before shifting by eight bits to get 1280 bytes per row.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        tfr     b,a               ; Copy B into A.
        clrb                      ; Zero B.
        addd    #FB_VIRT          ; Add to D: FB_VIRT.
        tfr     d,u               ; Copy D into U.
        lda     ,x                ; Load A with the field addressed by X.
        adda    #7                ; Add to A: 7.
        lsla                      ; Shift A left through carry.
        lsla                      ; Shift A left through carry.
        leau    a,u               ; Point U at a,u.
        stu     ,y++              ; Append the corresponding cache pointer and advance one word.
        puls    u,pc              ; Restore U,PC and return.

; A keyed dot redraw can replace one quadrant of an already painted skull.
; Keep its slot pending on this owner through the rest of the reduction.

; === Subroutine ===
; Name: tp_skull_dot_impl
; Type: Subroutine
; Category: gameplay
; Summary: Requeue skull pixels when a keyed dot redraw touches their footprint.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, U, CC
; Reads: Skull mode, presentation mode, BACK identity, dot cell and skull records.
; Writes: Skull-pending mask for BACK.
; Side effects: The renderer can replay the skull after the dot pass.
; Invariants: Each of the six skull slots uses one bit in the selected owner's mask.
; Other entry points: None
; === End ===
tp_skull_dot_impl
        tst MENU_SKULL_MODE       ; Test MENU_SKULL_MODE for zero.
        beq sdo_done              ; Branch on zero/equality to sdo_done.
        tst PRES_MODE             ; Test the presentation mode for zero.
        bne sdo_done              ; Branch on nonzero/inequality to sdo_done.
        ldu #FB_META_A+FBM_SKULL_PENDING ; Load U with FB_META_A+FBM_SKULL_PENDING.
        tst FB_BACK_ID            ; Test the BACK surface ID for zero.
        beq sdo_owner             ; Branch on zero/equality to sdo_owner.
        leau $100,u               ; Point U at $100,u.
sdo_owner
        ldx #ENTITY_TABLE         ; Load X with ENTITY_TABLE.
        ldb #1                    ; Load B with 1.

; The entity coordinate is its lower-right cell. A dot within either of the two rows and
; columns can overwrite one quadrant of the skull.
sdo_slot
        lda 2,x                   ; Load A with the field at X + 2.
        deca                        ; ENTITY_SKULL = 1
        bne sdo_next              ; Branch on nonzero/inequality to advance to the next skull slot.
        lda ,x                    ; Load A with the field addressed by X.
        suba PLAYER_CELL_X        ; Subtract from A: the aligned player X/Y cell.
        lsra                        ; only offsets 0 and 1 fit this quadrant
        bne sdo_next              ; Branch on nonzero/inequality to advance to the next skull slot.
        lda 1,x                   ; Load A with the field at X + 1.
        suba PLAYER_CELL_Y        ; Subtract from A: PLAYER_CELL_Y.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        bne sdo_next              ; Branch on nonzero/inequality to advance to the next skull slot.
        tfr b,a                   ; Copy B into A.
        ora ,u                    ; Combine A with the field addressed by U.
        sta ,u                    ; Write A to the field addressed by U.
sdo_next
        leax 4,x                  ; Point X at the field at X + 4.
        lslb                      ; Shift B left through carry.
        cmpb #64                  ; Compare B with 64.
        blo sdo_slot              ; Branch if unsigned below to sdo_slot.
sdo_done
        rts                       ; Return to the caller.

        include "pause_runtime.inc"
two_player_end
        ifgt two_player_end-$9800
        error "Two-player controller overlaps snapshots"
        endc
