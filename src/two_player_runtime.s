; @audit {"id": "pause-controller-private-state", "kind": "scratch", "symbol": "pause_selection", "aliases": ["pause_previous", "pause_result", "pause_oscillator"], "width": 9, "mapping": "physical-page-27", "phases": ["foreground"], "owner": "Pause controller", "initialization": "Opening the menu sets selection and previous key state; audio suspend writes all oscillator bytes before resume reads them", "lifetime": "One pause transaction", "clobbers": "Only private pause routines access this storage"}
; DOC-002 source-contract mirror contract pause_check profile=pause: Track BREAK through every phase and enter the menu only on an eligible live rising edge.
; DOC-002 source-contract mirror contract pause_run profile=pause: Freeze after pending publication, run the private pause loop and return a direct QUIT result.
; DOC-002 source-contract mirror contract pause_publish profile=pause: Wait for the dedicated VBLANK handler to consume a private display request.
; DOC-002 source-contract mirror contract pause_irq profile=pause: Acknowledge VBLANK and service pause scanout or selection without advancing gameplay time.
; DOC-002 source-contract mirror contract pause_copy_front profile=pause: Copy exactly 30720 visible FRONT bytes into compatibility surface C without changing A/B.
; DOC-002 source-contract mirror contract pause_paint profile=pause: Clear the full menu rectangle and paint its six authored green border masks and shared-font text.
; DOC-002 source-contract mirror contract pause_paint_options profile=pause: Repaint the two option labels on C using yellow selection and white unselected text.
; DOC-002 source-contract mirror contract pause_text profile=pause: Paint shared-font glyphs on C while preserving HUD scratch and borrowed mappings.
; DOC-002 source-contract mirror contract pause_scan profile=pause: Sample physical keyboard columns and fixed pause keys without admitting ACTION edges.
; DOC-002 source-contract mirror contract pause_key_down profile=pause: Test a physical switch in the private sampled keyboard rows while preserving indexes.
; DOC-002 source-contract mirror contract pause_prime profile=pause: Prime held gameplay and menu histories from live physical keys before releasing the pause.
; DOC-002 source-contract mirror contract pause_audio_suspend profile=pause: Save oscillator state and mute the selected backend without clearing semantic slots or queues.
; DOC-002 source-contract mirror contract pause_audio_resume profile=pause: Reinitialize sampled hardware, restore oscillator state and output retained slots without ticking.
; DOC-002 source-contract mirror contract pause_audio_abort profile=pause: Initialize the selected backend, remap its page after the initializer returns to gameplay mapping, and mute to abort all cues while retaining sound preferences.
; DOC-002 source-contract mirror contract pause_audio_copy profile=pause: Copy the six sampled oscillator bytes under caller-owned FIRQ exclusion.
; DOC-002 source-contract mirror contract pause_menu_repeat profile=pause: Add repeat pulses for one held menu direction after an accelerating scan delay; reset on release, chords, and capture.
; DOC-002 source-contract mirror profile pause Inputs: PAR4 maps page $27; BREAK history, current foreground phase, selected FRONT and backend identify the bounded pause transaction.
; DOC-002 source-contract mirror profile pause Outputs: A returns one for QUIT or zero for continued gameplay; surface C shows the private menu only while paused.
; DOC-002 source-contract mirror profile pause Clobbers: A, B, D, X, Y, U and condition codes; caller mapping and interrupt mask are restored by tp_call.
; DOC-002 source-contract mirror profile pause Reads: Physical keyboard, immutable shared font, visible FRONT, selected audio page and authoritative gameplay phase.
; DOC-002 source-contract mirror profile pause Writes: Pause state, physical input histories, surface C, audio hardware and explicitly retired requests on QUIT.
; DOC-002 source-contract mirror profile pause Side effects: Temporarily maps FRONT and C pages; suspends audio output and publishes only private scanout requests at VBLANK.
; DOC-002 source-contract mirror profile pause Invariants: A/B pixels, framebuffer owners, save-unders, ledgers, FRAMES and adaptive debt remain unchanged through pause and resume; all borrowed mappings and shared HUD scratch are restored.
; DOC-002 source-contract mirror contract tp_skull_dot_impl profile=state: Queue the skull overlay again if a keyed dot update touches its footprint.
; DOC-002 source-contract mirror contract tp_skull_tick_impl profile=state: Resolve an aligned drop request, spend one skull, and enqueue both owners and any intersecting gates.
; DOC-002 source-contract mirror contract skull_gate_intersects profile=state: Test the entity footprint against the stored gate bounds.
; DOC-002 source-contract mirror contract gate_entity_tuple profile=state: Append the entity pointer, cache pointer, and framebuffer address to a gate record.
; DOC-002 source-contract mirror profile state Inputs: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; DOC-002 source-contract mirror profile state Outputs: Updated authoritative state and condition codes used by the immediate caller
; DOC-002 source-contract mirror profile state Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile state Reads: Owned direct-page and page-$34 state needed for the operation
; DOC-002 source-contract mirror profile state Writes: Only the owned state fields and render intents required by the operation
; DOC-002 source-contract mirror profile state Side effects: May enqueue rendering work but does not publish FRONT
; DOC-002 source-contract mirror profile state Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; DOC-002 source-contract mirror profile render Inputs: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; DOC-002 source-contract mirror profile render Outputs: Updated destination pixels and any owner-local history required by later restoration
; DOC-002 source-contract mirror profile render Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile render Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; DOC-002 source-contract mirror profile render Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; DOC-002 source-contract mirror profile render Side effects: Changes a non-visible composition surface or its metadata
; DOC-002 source-contract mirror profile render Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; DOC-002 source-contract mirror contract hps_blank_field profile=render: Clear a player score field on the selected BACK stage surface.
; DOC-002 source-contract mirror contract hud_player_scores profile=render: Paint the score and rank label fields for the selected BACK surface.
; DOC-002 source-contract mirror contract hps_label profile=render: Paint the three authored player rank glyphs.
; DOC-002 source-contract mirror contract tp_copy_range profile=state: Copy a bounded contiguous range of snapshot bytes.
; DOC-002 source-contract mirror contract tp_snapshot_addr profile=state: Resolve a zero-based player index to its snapshot memory.
; DOC-002 source-contract mirror contract tp_restore profile=state: Restore the active player's complete snapshot to live state.
; DOC-002 source-contract mirror contract tp_save profile=state: Save the active player's live state to its snapshot.
; DOC-002 source-contract mirror contract tp_init_game_impl profile=state: Initialize the complete-profile fresh gameplay record.
; DOC-002 source-contract mirror contract tp_name_next_impl profile=state: Load the finished player score and stage in player order.
; DOC-002 source-contract mirror contract tp_after_over_impl profile=state: Select a survivor after the Game Over dwell.
; DOC-002 source-contract mirror contract tp_begin_turn_impl profile=state: Restore an initialized player or prepare an independent fresh turn.
; DOC-002 source-contract mirror contract tp_death_impl profile=state: Record terminal retirement or save a player with a consumed reserve.
; DOC-002 source-contract mirror contract tp_new_session_impl profile=state: Initialize player ownership and the unused player-two HUD record.
; DOC-002 source-contract mirror contract tp_reset_enemies_impl profile=state: Reset enemy lifecycle, perimeter timer and pursuit for a new life.
; DOC-002 source-contract mirror contract tp_build_gate_lists_impl profile=state: Build all twenty gate-entity replay records from the active stage entity table.
        pragma nodollarlocal,6809
        setdp $00
        include "two_player.inc"
        include "ladybug_two_player_symbols.inc"
        include "ladybug_hud_layout.inc"
        include "ladybug_presentation_symbols.inc"
        include "ladybug_text_colours.inc"

        org     $8000
        jmp     tp_reset_enemies_impl
        jmp     tp_new_session_impl
        jmp     tp_death_impl
        jmp     tp_begin_turn_impl
        jmp     tp_name_next_impl
        jmp     tp_after_over_impl
        jmp     tp_init_game_impl
        jmp     hud_player_scores
        jmp     tp_build_gate_lists_impl
        jmp     tp_skull_tick_impl
        jmp     tp_skull_dot_impl
        jmp     pause_menu_repeat
        jmp     pause_check
        jmp     pause_irq

; @audit {"id":"two-player-p1-snapshot","kind":"scratch","symbol":"P1_SNAPSHOT","width":665,"mapping":"physical-page-27","phases":["foreground"],"owner":"Player 1 persistence","initialization":"tp_save fully populates the record before its first read","lifetime":"Retained between turns through final ranking; the session invalidates both records.","clobbers":"Only a completed outgoing turn overwrites its matching record."}
P1_SNAPSHOT equ $9800
; @audit {"id":"two-player-p2-snapshot","kind":"scratch","symbol":"P2_SNAPSHOT","width":665,"mapping":"physical-page-27","phases":["foreground"],"owner":"Player 2 persistence","initialization":"tp_save fully populates the record before its first read","lifetime":"Retained between turns through final ranking; the session invalidates both records.","clobbers":"Only a completed outgoing turn overwrites its matching record."}
P2_SNAPSHOT equ $9B00

; B holds the selected player count. Snapshot RAM is initialized on save;
; PLAYER_INIT protects unused records from being read before that save.
tp_new_session_impl
        stb     PLAYER_COUNT
        ldx     #ACTIVE_PLAYER
        clra
        clrb
        std     ,x++
        std     ,x++
        deca
        std     ,x++
        clr     ,x
        ldx     #HUD_P2_SCORE
        clra
        std     ,x++
        std     ,x++
        std     ,x++
        std     ,x
        rts

; B is 0 for a consumed reserve, 1 for terminal death. Return A nonzero
; only for a pending nonterminal handoff.
tp_death_impl
        tst     PRES_MODE
        bne     tp_no_switch
        tstb
        beq     tp_test_survivor
        lda     ACTIVE_PLAYER
        inca
        ora     PLAYER_FINISHED
        sta     PLAYER_FINISHED
        jsr     hud_snapshot_capture_player
        lbsr    tp_save
        lda     #TURN_GAME_OVER
        sta     TURN_STATE
        rts
tp_test_survivor
        lda     ACTIVE_PLAYER
        eora    #1
        sta     TURN_TARGET
        inca
        bita    PLAYER_FINISHED
        bne     tp_no_switch
        jsr     hud_snapshot_capture_player
        lbsr    tp_save
        lda     #TURN_LEVEL
        sta     TURN_STATE
        rts
tp_no_switch
        clra
        rts

; Consume the selected Level Start handoff. A is nonzero for restored state.
tp_begin_turn_impl
        lda     TURN_STATE
        cmpa    #TURN_LEVEL
        bne     tp_initial_p1
        clr     TURN_STATE
        clr     SKULL_SAFE_SLOT
        clr     SKULL_DROP_PENDING
        lda     TURN_TARGET
        sta     ACTIVE_PLAYER
        inca
        bita    PLAYER_INIT
        beq     tp_fresh_other
        lbsr    tp_restore
        clra
        clrb
        std     RENDER_FLAGS
        clr     RENDER_GATE_ID
        clr     RENDER_GATE2_ID
        clr     ENEMY_RENDER_FLAGS
        clr     HUD_ENTRY_SCORE_PHASE
        std     HUD_ENTRY_SCORE_PENS
        clr     ENTITY_CACHE_COLOR
        clr     INITIAL_ENTRY_STATE
        clr     DEATH_STATE
        clr     PICKUP_TIMER
        clr     PICKUP_MULTIPLIER
        clr     PLAYER_ANIM
        clr     PLAYER_VISIBLE_ROWS
        lda     #8
        sta     PLAYER_ANIM_TIMER
        lda     #1
        sta     DEATH_TIMER     ; entry reuses the reserve consumed on departure
        rts
tp_fresh_other
        pshs    a
        ldd     FRAMES
        eora    #$A7
        orb     #1
        std     RNG_STATE
        puls    a
        bra     tp_mark_initialized
tp_initial_p1
        tst     $A7             ; demo uses the same initializer
        beq     tp_no_switch
        lda     #1
tp_mark_initialized
        ora     PLAYER_INIT
        sta     PLAYER_INIT
        bra     tp_no_switch

; Game Over dwell has completed. Keep final snapshots for ranking.
tp_after_over_impl
        lda     PLAYER_FINISHED
        cmpa    #3
        beq     tp_no_switch
        lda     ACTIVE_PLAYER
        eora    #1
        sta     TURN_TARGET
        lda     #TURN_LEVEL
        sta     TURN_STATE
        rts

; Select the next ranking candidate. Return A=1 for P1, 2 for P2,
; zero after both. Only score and stage are needed by Name Entry.
tp_name_next_impl
        clr     TURN_STATE
        inc     PLAYER_NAME
        lda     PLAYER_NAME
        cmpa    #2
        blo     tp_name_candidate
        lda     #$FF
        sta     PLAYER_NAME
        clra
        rts
tp_name_candidate
        bsr     tp_snapshot_addr
        ldd     ,u
        std     SCORE_BCD
        lda     2,u
        sta     SCORE_BCD+2
        lda     4,u
        sta     STAGE
        lda     PLAYER_NAME
        inca
        rts

tp_save
        lda     ACTIVE_PLAYER
        bsr     tp_snapshot_addr
        clra
        bra     tp_transfer
tp_restore
        lda     ACTIVE_PLAYER
        bsr     tp_snapshot_addr
        lda     #1
tp_transfer
        pshs    a
        ldy     #tp_ranges
tp_range
        ldx     ,y++
        beq     tp_transfer_done
        ldd     ,y++
        tst     ,s
        beq     tp_store_range
        ; Swap live and snapshot pointers for the copy, then advance both.
        exg     x,u
        bsr     tp_copy_range
        exg     x,u
        bra     tp_range
tp_store_range
        bsr     tp_copy_range
        bra     tp_range
tp_copy_range
        pshs    y
        tfr     d,y
tp_copy_byte
        lda     ,x+
        sta     ,u+
        leay    -1,y
        bne     tp_copy_byte
        puls    y,pc
tp_transfer_done
        puls    a,pc

tp_snapshot_addr
        ldu     #P1_SNAPSHOT
        tsta
        beq     tp_snapshot_ready
        ldu     #P2_SNAPSHOT
tp_snapshot_ready
        rts

tp_ranges
        fdb $001D,3,$0023,4,$002F,7,$003B,3,$0049,1,$00A8,1
        fdb $A000,576,$A240,20,$A2FE,1,$A380,48,SKULLS_LEFT,1,0

tp_reset_enemies_impl
        clr     SKULL_SAFE_SLOT
        clr     SKULL_DROP_PENDING
        clr     ENEMY_NORMAL_CURSOR
        lda     #$FF
        sta     ENEMY_PENDING_TYPE
        sta     ENEMY_CACHE_TYPE
        clr     ENEMY_ANIM
        lda     #8
        sta     ENEMY_TIMER
        jsr     reload_box_timer
        clr     VEG_STATE
        clr     ENEMY_DEATH_LATCH
        clr     PLAYER_TICK_PENDING
        clr     ENEMY_OLD_VALID
        clr     ENEMY_CAPTURE_DIRTY
        ldx     #ENEMY_OLD_FB
        clra
        clrb
        std     BOX_INDEX
        std     ENEMY_ACTIVE
        std     FREEZE_TIMER
        std     ENEMY_NEST_DIRTY
        std     ,x
        std     2,x
        std     4,x
        std     6,x
        std     ENEMY_BG_RING
        std     ENEMY_BG_RING+2
        ldx     #ENEMY_TABLE
        ldb     #32
reset_enemy_clear
        clr     ,x+
        decb
        bne     reset_enemy_clear
        ldx     #AI_BFS_HEAD
        std     ,x++
        std     ,x++
        std     ,x++
        std     ,x
        ldx     #AI_FLOW_FIELD
        ldd     #$FF00+AI_FLOW_NODES
ai_reset_field
        sta     ,x+
        decb
        bne     ai_reset_field
        rts

tp_init_game_impl
        clr     HUD_PLAYER_VALID
        clr     HUD_ENTRY_SCORE_PHASE
        clr     HUD_ENTRY_SCORE_PENS
        clr     HUD_ENTRY_SCORE_PENS+1
        clr     FB_INIT_STATE
        clra
        clrb
        std     RENDER_FLAGS
        clr     RENDER_GATE_ID
        clr     RENDER_GATE2_ID
        clr     ENEMY_RENDER_FLAGS
        std     SCORE_BCD
        clr     SCORE_BCD+2
        std     SPECIAL_BITS
        lda     #3
        ldb     #1
        tst     $A7             ; presentation context: zero is unattended demo
        beq     igs_defaults
        lda     $EA
        ldb     $EB
igs_defaults
        pshs    a
        lda     MENU_BONUS_LIFE
        sta     NEXT_BONUS_BCD
        puls    a
        sta     LIVES
        stb     STAGE
        lda     #MAZE_DOT_COUNT
        sta     DOTS_LEFT
        clr     STAGE_PENDING
        clr     PRES_INTERMISSION
        clr     DEATH_TIMER
        clr     DEATH_STATE
        clr     INITIAL_ENTRY_STATE
        clr     PLAYER_VISIBLE_ROWS
        clr     PLAYER_ANIM
        lda     #8
        sta     PLAYER_ANIM_TIMER
        clr     PLAYER_TICK_PENDING
        clr     PICKUP_TIMER
        clr     PICKUP_MULTIPLIER
        clr     TURN_SNAP
        lda     #1
        sta     MULTIPLIER
        jsr     reload_box_timer
        clr     BOX_INDEX
        clr     BOX_PHASE
        jmp     reset_bonus_colour

; PAR4 is borrowed for this routine. All four generated HUD fields are below
; the PAR4 framebuffer window; the guard rejects a layout that crosses it.
        ifgt PRESENTATION_HUD_P2_SCORE_DST+7*160+24-$8000
        error "Player scores cross the PAR4 framebuffer window"
        endc
; The common score renderer temporarily borrows PAR5 and restores it.
hud_player_scores
        ldb     #TEXT_SCORE
        lda     PLAYER_COUNT
        cmpa    #2
        bne     hps_first_score
        tst     ACTIVE_PLAYER
        beq     hps_first_label
        ldb     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE
hps_first_label
        stb     HUD_COLOR
        ldx     #PRESENTATION_HUD_P1_LABEL_DST
        ldu     #hps_first_glyphs
        bsr     hps_label
        ldb     HUD_COLOR
hps_first_score
        ldx     #HUD_P1_SCORE
        ldy     #PRESENTATION_HUD_P1_SCORE_DST
        jsr     PRES_MODULE_DRAW_SCORE
        lda     PLAYER_COUNT
        cmpa    #2
        bne     hps_hide_second
        ldb     #TEXT_SCORE
        tst     ACTIVE_PLAYER
        bne     hps_second_label
        ldb     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE
hps_second_label
        stb     HUD_COLOR
        ldx     #PRESENTATION_HUD_P2_LABEL_DST
        ldu     #hps_second_glyphs
        bsr     hps_label
        ldb     HUD_COLOR
        ldx     #HUD_P2_SCORE
        ldy     #PRESENTATION_HUD_P2_SCORE_DST
        jmp     PRES_MODULE_DRAW_SCORE
hps_hide_second
        lda     RENDER_FLAGS
        bita    #RF_STAGE
        beq     hps_done
        clr     HUD_COLOR
        ldx     #PRESENTATION_HUD_P2_LABEL_DST
        ldb     #PRESENTATION_HUD_P2_LABEL_WIDTH
        bsr     hps_blank_field
        ldx     #PRESENTATION_HUD_P2_SCORE_DST
        ldb     #PRESENTATION_HUD_P2_SCORE_WIDTH
hps_blank_field
        pshs    b,x
        clra
        jsr     PRES_MAIN_SHARED_MASK
        puls    b,x
        leax    4,x
        decb
        bne     hps_blank_field
hps_done
        rts

hps_label
        ldb     #3
hps_label_glyph
        pshs    b,x
        lda     ,u+
        ldy     #stage_source_glyphs
        lda     a,y
        jsr     PRES_MAIN_SHARED_MASK
        puls    b,x
        leax    4,x
        decb
        bne     hps_label_glyph
        rts
hps_first_glyphs
        fcb     1,28,29
hps_second_glyphs
        fcb     2,23,13
        include "ladybug_stage_glyphs.inc"

tp_build_gate_lists_impl
        clr     GATE_ID
bgel_gate
        lda     GATE_ID
        ldb     #GATE_ENTITY_RECORD_SIZE
        mul
        addd    #GATE_ENTITY_LISTS
        tfr     d,y
        clr     ,y
        lda     GATE_ID
        ldb     #3
        mul
        ldx     #maze_gates
        leax    d,x
        lda     ,x
        suba    #2
        sta     GATE_START_X
        lda     ,x
        inca
        sta     GATE_END_X
        lda     1,x
        suba    #2
        sta     GATE_START_Y
        lda     1,x
        inca
        sta     GATE_END_Y
        ldx     #gate_redraw_neighbors
        ldb     GATE_ID
        lda     b,x
        beq     bgel_scan
        deca
        ldb     #3
        mul
        ldx     #maze_gates
        leax    d,x
        lda     ,x
        suba    #2
        cmpa    GATE_START_X
        bhs     bgel_neighbor_end_x
        sta     GATE_START_X
bgel_neighbor_end_x
        lda     ,x
        inca
        cmpa    GATE_END_X
        bls     bgel_neighbor_start_y
        sta     GATE_END_X
bgel_neighbor_start_y
        lda     1,x
        suba    #2
        cmpa    GATE_START_Y
        bhs     bgel_neighbor_end_y
        sta     GATE_START_Y
bgel_neighbor_end_y
        lda     1,x
        inca
        cmpa    GATE_END_Y
        bls     bgel_scan
        sta     GATE_END_Y
bgel_scan
        ldd     GATE_START_X
        std     ,y
        ldd     GATE_END_X
        std     2,y
        clr     4,y
        sty     OBJ_SOURCE
        clr     GATE_COPY_COUNT
        leay    5,y
        ldx     #ENTITY_TABLE
        lda     ENTITY_COUNT
        sta     ENTITY_WORK
        ldu     #ENTITY_GATE_CACHE
bgel_entity
        tst     2,x
        beq     bgel_next
        pshs    y
        ldy     OBJ_SOURCE
        lbsr    skull_gate_intersects
        puls    y
        bcc     bgel_next
        inc     GATE_COPY_COUNT
        lbsr    gate_entity_tuple
bgel_next
        leau    128,u
        leax    4,x
        dec     ENTITY_WORK
        bne     bgel_entity
        ldy     OBJ_SOURCE
        lda     GATE_COPY_COUNT
        sta     4,y
        inc     GATE_ID
        lda     GATE_ID
        cmpa    #MAZE_GATE_COUNT
        lblo    bgel_gate
        rts


; Aligned player coordinate is stable even after a mid-cell reversal.
tp_skull_tick_impl
        ldb     SKULL_SAFE_SLOT
        beq     tst_request
        decb
        lslb
        lslb
        ldx     #ENTITY_TABLE
        abx
        ldd     PLAYER_CELL_X
        cmpd    ,x
        beq     tst_request
        clr     SKULL_SAFE_SLOT
tst_request
        tst     SKULL_DROP_PENDING
        lbeq    tst_done
        ldd     PLAYER_CELL_X
        std     TEST_X
        jsr     test_cell_offset
        ldx     #maze_gate_owner
        tst     d,x
        lbne    tst_done
        ldx     #maze_nav
        lda     d,x
        anda    #$2F
        lbeq    tst_done
        bita    #$20
        lbne    tst_done

        ldx     #ENTITY_TABLE
        ldb     ENTITY_COUNT
        lslb
        lslb
        leay    b,x
        ldd     #0              ; first never-spent slot
        pshs    d
tst_scan
        tst     1,x
        bne     tst_occupied
        tst     ,s
        bne     tst_next
        stx     ,s
        bra     tst_next
tst_occupied
        tst     2,x
        beq     tst_next
        ldd     PLAYER_CELL_X
        cmpd    ,x
        beq     tst_blocked
tst_next
        leax    4,x
        pshs    x
        cmpy    ,s++
        bhi     tst_scan
        puls    x
        cmpx    #0
        lbeq    tst_done
        ldd     PLAYER_CELL_X
        std     ,x
        ldd     #ENTITY_SKULL*256+OBJECT_SKULL
        std     2,x
        dec     SKULLS_LEFT
        clr     SKULL_DROP_PENDING

        tfr     x,d
        subd    #ENTITY_TABLE
        lsrb
        lsrb
        ldy     #skull_slot_bits
        lda     b,y
        pshs    a
        incb
        stb     SKULL_SAFE_SLOT
        decb
        lda     #128
        mul
        addd    #ENTITY_GATE_CACHE
        tfr     d,u
        clr     ,u
        lda     ,s
        ora     FB_META_A+FBM_SKULL_PENDING
        sta     FB_META_A+FBM_SKULL_PENDING
        puls    a
        ora     FB_META_B+FBM_SKULL_PENDING
        sta     FB_META_B+FBM_SKULL_PENDING

        ldy     #GATE_ENTITY_LISTS
tst_gate
        bsr     skull_gate_intersects
        bcc     tst_gate_next
        pshs    y
        lda     4,y
        inc     4,y
        ldb     #6
        mul
        leay    d,y
        leay    5,y
        bsr     gate_entity_tuple
        puls    y
tst_gate_next
        leay    GATE_ENTITY_RECORD_SIZE,y
        cmpy    #GATE_ENTITY_LISTS+MAZE_GATE_COUNT*GATE_ENTITY_RECORD_SIZE
        blo     tst_gate
tst_done
        rts
tst_blocked
        leas    2,s
        rts

skull_slot_bits
        fcb     1,2,4,8,16,32

; X is the entity and Y is the precomputed gate record.
skull_gate_intersects
        lda     1,x
        beq     sgi_no
        cmpa    1,y
        blo     sgi_no
        deca
        cmpa    3,y
        bhi     sgi_no
        lda     ,x
        cmpa    ,y
        blo     sgi_no
        deca
        cmpa    2,y
        bhi     sgi_no
        orcc    #1
        rts
sgi_no
        andcc   #$FE
        rts

; Append the same six-byte cache tuple on stage load or a live drop.
gate_entity_tuple
        stx     ,y++
        stu     ,y++
        pshs    u
        lda     1,x
        deca
        ldb     #5
        mul
        tfr     b,a
        clrb
        addd    #FB_VIRT
        tfr     d,u
        lda     ,x
        adda    #7
        lsla
        lsla
        leau    a,u
        stu     ,y++
        puls    u,pc

; A keyed dot redraw can replace one quadrant of an already painted skull.
; Keep its slot pending on this owner through the rest of the reduction.
tp_skull_dot_impl
        tst MENU_SKULL_MODE
        beq sdo_done
        tst PRES_MODE
        bne sdo_done
        ldu #FB_META_A+FBM_SKULL_PENDING
        tst FB_BACK_ID
        beq sdo_owner
        leau $100,u
sdo_owner
        ldx #ENTITY_TABLE
        ldb #1
sdo_slot
        lda 2,x
        deca                        ; ENTITY_SKULL = 1
        bne sdo_next
        lda ,x
        suba PLAYER_CELL_X
        lsra                        ; only offsets 0 and 1 fit this quadrant
        bne sdo_next
        lda 1,x
        suba PLAYER_CELL_Y
        lsra
        bne sdo_next
        tfr b,a
        ora ,u
        sta ,u
sdo_next
        leax 4,x
        lslb
        cmpb #64
        blo sdo_slot
sdo_done
        rts

        include "pause_runtime.inc"
two_player_end
        ifgt two_player_end-$9800
        error "Two-player controller overlaps snapshots"
        endc
