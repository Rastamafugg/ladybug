; FEAT-011 EXTRA and SPECIAL intermission runtime.
; Staged in physical page $24 at $B920 and copied into phase-exclusive low RAM
; $0300-$06A9 when handling complete-profile stage/intermission transitions.
; DOC-002 source-contract mirror begins. Canonical definitions:
; wiki/internal/implementation/routine-catalog.html
; DOC-002 source-contract mirror profile presentation Inputs: Presentation state, interval timer, input edges, current map, and the selected auxiliary profile
; DOC-002 source-contract mirror profile presentation Outputs: Updated presentation state and the dispatcher retain/release status when applicable
; DOC-002 source-contract mirror profile presentation Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile presentation Reads: Presentation direct-page state, cold payloads, authored map streams, and input state
; DOC-002 source-contract mirror profile presentation Writes: Presentation state, mapped BACK pixels, and presentation-owned persistent metadata
; DOC-002 source-contract mirror profile presentation Side effects: May retain the foreground interval or produce a complete presentation surface
; DOC-002 source-contract mirror profile presentation Invariants: Gameplay simulation begins only after release; hidden hydration may prepare initial-stage state and hold it unchanged until release; FRONT publication remains IRQ-owned
; DOC-002 source-contract mirror profile render Inputs: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; DOC-002 source-contract mirror profile render Outputs: Updated destination pixels and any owner-local history required by later restoration
; DOC-002 source-contract mirror profile render Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile render Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; DOC-002 source-contract mirror profile render Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; DOC-002 source-contract mirror profile render Side effects: Changes a non-visible composition surface or its metadata
; DOC-002 source-contract mirror profile render Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; DOC-002 source-contract mirror contract intermission_tick profile=presentation: Advance the non-skippable EXTRA or SPECIAL intermission animation, wait for full route and celebration audio completion, and hand off cleanly to Level Start.
; DOC-002 source-contract mirror contract intermission_stage_entry_low profile=presentation: Restore PAR5 to $34 and either run the plain next-stage handoff or initialize MODE_INTERMISSION from PRES_INTERMISSION.
; DOC-002 source-contract mirror contract im_draw_scene profile=render: Render the 24x24 EVD1 event scene from physical pages $26/$25 into BACK columns 8-31 and restore PAR5 to $34.
; DOC-002 source-contract mirror contract im_draw_sprite profile=render: Save owner-local underlay and draw the animated Lady Bug sparse sprite at the current route coordinate, restoring PAR5 to $34.
; DOC-002 source-contract mirror contract im_load_segment profile=presentation: Read the next (dir, steps) route segment from page $26, chaining from the EXTRA shared route into the selected reserve-slot connector, and restore PAR5 to $34.
; DOC-002 source-contract mirror ends.

        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_presentation.inc"
        include "ladybug_presentation_symbols.inc"
        include "ladybug_event_assets.inc"

PAR5                    equ $FFA5
SPARSE_PLAYER_PAGE      equ $39
SPARSE_PLAYER_INDEX     equ $A000
AUDIO_RUNTIME_PAGE      equ $3D
        include "audio_layout.inc"
AUDIO_ENQUEUE_EXEC      equ $A006
PRESENTATION_MODULE_DRAW equ $0821

JOY_DIR                 equ $0005

; === Variable ===
; Name: PLAYER_FB
; Type: Variable
; Category: presentation
; Summary: 16-bit current player framebuffer root.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Save and restore helpers operate on the active mapped BACK.
; === End ===
PLAYER_FB               equ $000B
PLAYER_WANT             equ $000F
SCORE_BCD               equ $001D
LIVES                   equ $0023
SPECIAL_BITS            equ $003C
EXTRA_BITS              equ $003D

; === Variable ===
; Name: FB_BACK
; Type: Variable
; Category: framebuffer
; Summary: Hidden framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: Zero means A and nonzero means B.
; === End ===
FB_BACK                 equ $0090

; === Variable ===
; Name: PLAYER_BG_PTR
; Type: Variable
; Category: presentation
; Summary: 16-bit player save-under pointer.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Points to the selected owner scratch before player save and restore calls.
; === End ===
PLAYER_BG_PTR           equ $00A2

; === Variable ===
; Name: PRES_MODE
; Type: Variable
; Category: presentation
; Summary: Foreground presentation mode.
; Deep dive: screen-flow-and-intermissions
; Reads: Foreground presentation dispatcher.
; Writes: Screen and gameplay handoff handlers.
; Side effects: None.
; Invariants: Dispatch selects the interval owner from this byte.
; === End ===
PRES_MODE               equ $00A5

; === Variable ===
; Name: PRES_CONTEXT
; Type: Variable
; Category: presentation
; Summary: Level Start or presentation context.
; Deep dive: screen-flow-and-intermissions
; Reads: Level Start, demo handoff and session initialization.
; Writes: Session, stage and demo transition handlers.
; Side effects: None.
; Invariants: Distinguishes fresh play, next-stage resume and demo ranking return.
; === End ===
PRES_CONTEXT            equ $00A7

; === Variable ===
; Name: PRES_INTERMISSION
; Type: Variable
; Category: presentation
; Summary: Pending word-reward kind.
; Deep dive: screen-flow-and-intermissions
; Reads: Stage-entry dispatcher and normal gameplay tick.
; Writes: Word completion and the intermission exit path.
; Side effects: None.
; Invariants: Zero selects plain stage clear, 1 EXTRA, 2 SPECIAL.
; === End ===
PRES_INTERMISSION       equ $00A8

; === Variable ===
; Name: PRES_EVENT
; Type: Variable
; Category: presentation
; Summary: Fresh presentation input edges.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Bit 0 is start in the legacy scanner; intermission discards pending edges.
; === End ===
PRES_EVENT              equ $00A9

; === Variable ===
; Name: AUDIO_MUSIC_BUSY
; Type: Variable
; Category: presentation
; Summary: Celebration busy flag.
; Deep dive: screen-flow-and-intermissions
; Reads: im_tick before handing off to Level Start.
; Writes: Resident audio queue/backend; the intermission overlay reads it.
; Side effects: None.
; Invariants: Intermission waits for this flag after both final owner frames and dwell.
; === End ===
AUDIO_MUSIC_BUSY        equ $02D4

; === Workspace ===
; Name: IM_SAVE_A
; Type: Workspace
; Category: presentation
; Summary: Intermission sprite underlay workspace for owner A.
; Deep dive: screen-flow-and-intermissions
; Reads: Resident player restore path with the A buffer selected.
; Writes: Resident player-save helper with the A buffer selected.
; Side effects: None.
; Invariants: Save and restore pair this buffer with im_old_fb_a and im_valid_a.
; === End ===
IM_SAVE_A               equ $A300

; === Workspace ===
; Name: IM_SAVE_B
; Type: Workspace
; Category: presentation
; Summary: Intermission sprite underlay workspace for owner B.
; Deep dive: screen-flow-and-intermissions
; Reads: Resident player restore path with the B buffer selected.
; Writes: Resident player-save helper with the B buffer selected.
; Side effects: None.
; Invariants: Save and restore pair this buffer with im_old_fb_b and im_valid_b.
; === End ===
IM_SAVE_B               equ $AB00
IM_SPECIAL_COIN_FB      equ $2A28       ; coin 16x16 root at (10,2) = (80,16) px

MODE_INTERMISSION       equ 9
PRES_CONTEXT_NEXT_STAGE equ 2

        ; Verify generated marker-derived Part Vegetable destinations match
        ; the shared HUD vegetable destination rendered by draw_shared_hud.
        ifne    FEAT011_SPECIAL_VEGETABLE_DST-PRESENTATION_HUD_VEGETABLE_ICON_DST
        error   "SPECIAL Part Vegetable marker destination diverges from shared HUD"
        endc
        ifne    FEAT011_EXTRA_VEGETABLE_DST-PRESENTATION_HUD_VEGETABLE_ICON_DST
        error   "EXTRA Part Vegetable marker destination diverges from shared HUD"
        endc

        org     $0300

; === Subroutine ===
; Name: intermission_tick
; Type: Subroutine
; Category: presentation
; Summary: Advance the non-skippable EXTRA or SPECIAL animation and hand off after both owners and music finish.
; Deep dive: screen-flow-and-intermissions
; Arguments: Installed $0300 overlay, MODE_INTERMISSION active.
; Returns: A=1 retains foreground for intermission or Level Start.
; Clobbers: A, B, X, Y, U, CC via runtime helpers.
; Reads: Owner masks, route, dwell, music busy and reward state.
; Writes: BACK pixels, owner underlays, route, score/lives and next-stage state.
; Side effects: Enqueues celebration audio once and queues completed frames.
; Invariants: Award occurs at route arrival; Level Start waits for both final frames and the music gate.
; Other entry points:
;   im_tick - Implementation reached with the installed overlay and active intermission state.
; === End ===
intermission_tick
        lbra    im_tick          ; Continue at im_tick.

; === Subroutine ===
; Name: intermission_stage_entry_low
; Type: Subroutine
; Category: presentation
; Summary: Restore the gameplay page and choose plain stage clear or an animated word reward.
; Deep dive: screen-flow-and-intermissions
; Arguments: Overlay just copied; PAR5=$24 and PRES_INTERMISSION identifies the reward, if any.
; Returns: A=1 retains foreground for Level Start or intermission.
; Clobbers: A, B, X, Y, U, CC via runtime helpers.
; Reads: PRES_INTERMISSION, word bits, lives and route data.
; Writes: Mode, route and HUD state, or next-stage state.
; Side effects: Clears completed word bits once the intermission owns presentation.
; Invariants: The no-reward path maps hidden BACK before erasing old entity footprints.
; Other entry points:
;   im_stage_entry - Implementation reached with PAR5 still set to the staged overlay page.
; === End ===
intermission_stage_entry_low
        lbra    im_stage_entry   ; Continue at im_stage_entry.

; ------------------------------------------------------------------------------
; Entry from page-$24 copy stub: PAR5 is still $24 on arrival; restore $34 first.
; ------------------------------------------------------------------------------

; Both entry stubs live in the copied $0300 overlay. The stage-entry path restores the
; game-state page first, then either performs a plain stage clear or initializes the
; word-reward route.
im_stage_entry
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     <PRES_INTERMISSION ; Read the pending word-reward kind into A.
        bne     im_begin_intermission ; While nonzero or unequal, branch to im_begin_intermission.
        ; Plain stage clear (no EXTRA/SPECIAL intermission).
        ; Map hidden BACK before next_stage so erase_entity_footprints never writes FRONT.
        jsr     PRES_MODULE_MAP_BACK ; Map hidden BACK for resident stage writes.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     PRES_MAIN_NEXT_STAGE ; Run resident next-stage initialization on BACK.
        lda     #PRES_CONTEXT_NEXT_STAGE ; Use context next stage in A.
        sta     <PRES_CONTEXT    ; Save A as the Level Start or presentation context.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        jsr     PRES_MODULE_START_SCREEN ; Enter the map load for screen ID A.
        lda     #1               ; Return 1 to let the Level Start map load.
        rts                      ; Return A=1 while the Level Start screen loads.

im_begin_intermission
        sta     im_kind          ; Save A as the active intermission kind.
        lda     #MODE_INTERMISSION ; Use mode intermission in A.
        sta     <PRES_MODE       ; Save A as the foreground presentation mode.
        clr     <PRES_EVENT      ; Clear fresh presentation input edges to zero.
        clr     im_init_mask     ; Clear static scene initialization mask to zero.
        clr     im_final_mask    ; Clear arrival visual refresh mask to zero.
        clr     im_route_done    ; Clear arrival latch to zero.
        clr     im_parity        ; Clear route pacing counter to zero.
        clr     im_anim_tick     ; Clear completed route-step count to zero.
        clr     im_valid_a       ; Clear owner A underlay validity to zero.
        clr     im_valid_b       ; Clear owner B underlay validity to zero.
        clr     im_extra_phase   ; Clear shared-route continuation flag to zero.
        clr     im_audio_started ; Clear celebration cue issued flag to zero.
        lda     #30              ; Use 30 in A.
        sta     im_dwell         ; Save A as the remaining arrival dwell ticks.

        ; Clear the completed word bits now that PRES_MODE == MODE_INTERMISSION
        ; so audio_poll_gameplay cannot fire Cue 10/11 before the animation starts.
        lda     im_kind          ; Read the active intermission kind into A.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     im_clr_extra_bits ; If equal to 1, branch to im_clr_extra_bits.
        clr     <SPECIAL_BITS    ; Clear collected SPECIAL letters to zero.
        bra     im_bits_cleared  ; Continue at im_bits_cleared.
im_clr_extra_bits
        clr     <EXTRA_BITS      ; Clear collected EXTRA letters to zero.
im_bits_cleared

        ; Compute EXTRA reserve target slot = min(pre-award LIVES, 11).
        ; LIVES is incremented upon Lady Bug arrival at the reserve slot.
        lda     <LIVES           ; Read the reserve life count into A.
        cmpa    #11              ; Compare A with 11, leaving the result in the flags.
        bls     im_slot_ok       ; If unsigned at or below the threshold, branch to im_slot_ok.
        lda     #11              ; Use 11 in A.
im_slot_ok
        sta     im_extra_slot    ; Save A as the pre-award lives clamped to slot 11.

        ; Load route start (top-left x,y) and first segment from page $26.
        lda     #EVENT_DATA_PAGE ; Use data page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     im_kind          ; Read the active intermission kind into A.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     im_select_extra  ; If equal to 1, branch to im_select_extra.
        ldx     #EVENT_SPECIAL_ROUTE_ADDR ; Point X at special route addr.
        bra     im_route_selected ; Continue at im_route_selected.
im_select_extra
        lda     #1               ; Use 1 in A.
        sta     im_extra_phase   ; Save A as the shared-route continuation flag.
        ldx     #EVENT_EXTRA_SHARED_ROUTE_ADDR ; Point X at extra shared route addr.
im_route_selected
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     im_pos_x         ; Save D as the signed 16-bit actor X in pixels.
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     im_pos_y         ; Save D as the signed 16-bit actor Y in pixels.
        stx     im_seg_ptr       ; Save X as the route cursor in mapped event-data window.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lbsr    im_load_segment  ; Fetch a direction and step count or follow the EXTRA connector at the shared-route terminator.

        ; Capture pre-award HUD snapshot (score and lives update on arrival).
        jsr     PRES_MAIN_HUD_CAPTURE_PLAYER ; Snapshot authoritative player values for the shared HUD.
        lda     #1               ; Return 1 so the next tick runs the intermission.
        rts                      ; Return A=1 with route and initial HUD state ready.

; ------------------------------------------------------------------------------
; Per-Vbord tick while PRES_MODE == MODE_INTERMISSION (9).
; ------------------------------------------------------------------------------

; Every tick discards start and menu edges. Reward state advances only while it owns a
; renderable BACK. Completion requires the route to terminate, both framebuffer owners to
; show arrival, the dwell to expire and celebration music to clear.
im_tick
        clr     <PRES_EVENT             ; non-skippable: discard menu/start edges
        tst     im_route_done    ; Test the arrival latch for zero or a set sign bit.
        beq     im_render_frame  ; When arrival latch is zero, render or refresh the current hidden owner.
        lda     im_final_mask    ; Read the arrival visual refresh mask into A.
        cmpa    #3               ; Compare A with 3, leaving the result in the flags.
        bne     im_render_frame  ; If different from 3, render or refresh the current hidden owner.
        ; Both buffers show final arrived state; wait for arrival dwell and audio.
        tst     im_dwell         ; Test the remaining arrival dwell ticks for zero or a set sign bit.
        beq     im_wait_audio    ; When remaining arrival dwell ticks is zero, check the celebration music completion flag.
        dec     im_dwell         ; Count down remaining arrival dwell ticks; Z marks zero.
        bra     im_hold          ; Keep the intermission in control for another tick.
im_wait_audio
        tst     AUDIO_MUSIC_BUSY ; Test the celebration busy flag for zero or a set sign bit.
        bne     im_hold          ; While celebration busy flag is nonzero, keep the intermission in control for another tick.
        ; Clean exit: map hidden BACK before next_stage so erase_entity_footprints
        ; never writes to the visible FRONT intermission surface during Level Start load.
        jsr     PRES_MODULE_MAP_BACK ; Map hidden BACK for resident stage writes.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     im_kind          ; Read the active intermission kind into A.
        cmpa    #2               ; Compare A with 2, leaving the result in the flags.
        bne     im_next_stage    ; If different from 2, branch to im_next_stage.
        jsr     PRES_MAIN_CHECK_SPECIAL_BONUS_LIFE ; Check the resident SPECIAL bonus-life rule before next-stage setup.
im_next_stage
        clr     <PRES_INTERMISSION ; Clear pending word-reward kind to zero.
        clr     <PRES_EVENT      ; Clear fresh presentation input edges to zero.
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     <JOY_DIR         ; Save A as the current directional input.
        sta     <PLAYER_WANT     ; Save A as the requested movement direction.
        jsr     PRES_MAIN_NEXT_STAGE ; Run resident next-stage initialization on BACK.
        jsr     PRES_MAIN_HUD_CAPTURE_PLAYER ; Snapshot authoritative player values for the shared HUD.
        lda     #PRES_CONTEXT_NEXT_STAGE ; Use context next stage in A.
        sta     <PRES_CONTEXT    ; Save A as the Level Start or presentation context.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        jsr     PRES_MODULE_START_SCREEN ; Enter the map load for screen ID A.
im_hold
        lda     #1               ; Return 1 to keep the intermission as foreground owner.
        rts                      ; Return A=1 to retain this foreground interval.

im_render_frame
        jsr     PRES_MAIN_FB_PREPARE ; Acquire and map BACK for this render pass.
        bcs     im_hold          ; If carry is set, keep the intermission in control for another tick.

        ; Compute current owner mask bit (1 for A, 2 for B).
        lda     #1               ; Start with owner A's mask bit.
        tst     <FB_BACK         ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        beq     im_owner_bit_ok  ; When hidden framebuffer owner ID is zero, branch to im_owner_bit_ok.
        lda     #2               ; Use 2 in A.
im_owner_bit_ok
        sta     im_cur_bit       ; Save A as the current BACK owner bit.

        ; Step 1: Initialize static event scene + shared HUD once per buffer.
        bita    im_init_mask     ; Test mask static scene initialization mask against A without changing the register.
        bne     im_scene_ready   ; While static scene initialization mask is nonzero, check for a saved sprite underlay on this owner.
        ora     im_init_mask     ; Combine A with static scene initialization mask.
        sta     im_init_mask     ; Save A as the static scene initialization mask.
        lbsr    im_draw_scene    ; Tile the 24-by-24 event scene into columns 8 through 31 of hidden BACK.
        lda     #PRESENTATION_HUD_DRAW_ALL ; Use hud draw all in A.
        clrb                     ; Clear B to zero.
        jsr     PRES_MAIN_SHARED_HUD ; Paint the HUD group in A with item/argument in B.
        ; Clear this owner's stale underlay flag after full scene paint.
        tst     <FB_BACK         ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        bne     im_clr_b         ; While hidden framebuffer owner ID is nonzero, branch to im_clr_b.
        clr     im_valid_a       ; Clear owner A underlay validity to zero.
        bra     im_after_restore ; Evaluate the route advance after restoring any old sprite.
im_clr_b
        clr     im_valid_b       ; Clear owner B underlay validity to zero.
        bra     im_after_restore ; Evaluate the route advance after restoring any old sprite.

im_scene_ready
        ; Step 2: Restore this owner's prior Lady Bug underlay if valid.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        tst     <FB_BACK         ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        bne     im_restore_b     ; While hidden framebuffer owner ID is nonzero, branch to im_restore_b.
        tst     im_valid_a       ; Test the owner A underlay validity for zero or a set sign bit.
        beq     im_after_restore ; When owner A underlay validity is zero, evaluate the route advance after restoring any old sprite.
        ldd     im_old_fb_a      ; Read the owner A saved actor root into D.
        std     <PLAYER_FB       ; Save D as the 16-bit current player framebuffer root.
        ldx     #IM_SAVE_A       ; Point X at intermission save a.
        stx     <PLAYER_BG_PTR   ; Save X as the 16-bit player save-under pointer.
        jsr     PRES_MAIN_RESTORE_PLAYER ; Restore captured player underlay at PLAYER_FB.
        clr     im_valid_a       ; Clear owner A underlay validity to zero.
        bra     im_after_restore ; Evaluate the route advance after restoring any old sprite.
im_restore_b
        tst     im_valid_b       ; Test the owner B underlay validity for zero or a set sign bit.
        beq     im_after_restore ; When owner B underlay validity is zero, evaluate the route advance after restoring any old sprite.
        ldd     im_old_fb_b      ; Read the owner B saved actor root into D.
        std     <PLAYER_FB       ; Save D as the 16-bit current player framebuffer root.
        ldx     #IM_SAVE_B       ; Point X at intermission save b.
        stx     <PLAYER_BG_PTR   ; Save X as the 16-bit player save-under pointer.
        jsr     PRES_MAIN_RESTORE_PLAYER ; Restore captured player underlay at PLAYER_FB.
        clr     im_valid_b       ; Clear owner B underlay validity to zero.

; Route movement starts only once both static scenes are ready. Pacing advances two pixels
; on alternate render ticks, while each owner retains a separate copy of the pixels behind
; the sprite.
im_after_restore
        ; Step 3: Advance route once both buffers are initialized.
        lda     im_init_mask     ; Read the static scene initialization mask into A.
        cmpa    #3               ; Compare A with 3, leaving the result in the flags.
        lbne    im_draw_current  ; If different from 3, redraw from the current route coordinate.
        tst     im_route_done    ; Test the arrival latch for zero or a set sign bit.
        lbne    im_check_final_hud ; While arrival latch is nonzero, branch to im_check_final_hud.
        inc     im_parity        ; Advance route pacing counter by one.
        lda     im_parity        ; Read the route pacing counter into A.
        bita    #1               ; Test mask 1 against A without changing the register.
        lbeq    im_draw_current         ; 2 px every 2nd Vbord = 1 px/frame

        ; Start Cue 10 (EXTRA) or Cue 11 (SPECIAL) once Lady Bug begins moving onscreen.
        tst     im_audio_started ; Test the celebration cue issued flag for zero or a set sign bit.
        bne     im_audio_ready   ; While celebration cue issued flag is nonzero, advance the route after the cue decision.
        tst     im_pos_y         ; Test the signed 16-bit actor Y in pixels for zero or a set sign bit.
        bmi     im_audio_ready   ; If the value is negative, advance the route after the cue decision.
        lda     #1               ; Use 1 in A.
        sta     im_audio_started ; Save A as the celebration cue issued flag.
        lda     AUDIO_ACTIVE_PAGE ; Read the audio active page into A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     #10              ; Use 10 in A.
        ldb     im_kind          ; Read the active intermission kind into B.
        cmpb    #1               ; Compare B with 1, leaving the result in the flags.
        beq     im_enqueue_cue   ; If equal to 1, branch to im_enqueue_cue.
        lda     #11              ; Use 11 in A.
im_enqueue_cue
        clrb                     ; Clear B to zero.
        jsr     AUDIO_ENQUEUE_EXEC ; Queue cue A with argument B on the selected backend.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
im_audio_ready

        ; Advance one 2-pixel step along im_dir.
        lda     im_dir           ; Read the active segment direction into A.
        beq     im_step_n        ; When equal or zero, branch to im_step_n.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     im_step_e        ; If equal to 1, branch to im_step_e.
        cmpa    #2               ; Compare A with 2, leaving the result in the flags.
        beq     im_step_s        ; If equal to 2, branch to im_step_s.
        ; DIR_W
        ldd     im_pos_x         ; Read the signed 16-bit actor X in pixels into D.
        subd    #2               ; Subtract 2 from D.
        std     im_pos_x         ; Save D as the signed 16-bit actor X in pixels.
        bra     im_step_done     ; Advance animation and account for the step.
im_step_n
        ldd     im_pos_y         ; Read the signed 16-bit actor Y in pixels into D.
        subd    #2               ; Subtract 2 from D.
        std     im_pos_y         ; Save D as the signed 16-bit actor Y in pixels.
        bra     im_step_done     ; Advance animation and account for the step.
im_step_e
        ldd     im_pos_x         ; Read the signed 16-bit actor X in pixels into D.
        addd    #2               ; Add 2 to D.
        std     im_pos_x         ; Save D as the signed 16-bit actor X in pixels.
        bra     im_step_done     ; Advance animation and account for the step.
im_step_s
        ldd     im_pos_y         ; Read the signed 16-bit actor Y in pixels into D.
        addd    #2               ; Add 2 to D.
        std     im_pos_y         ; Save D as the signed 16-bit actor Y in pixels.
im_step_done
        inc     im_anim_tick     ; Advance completed route-step count by one.
        dec     im_steps         ; Count down remaining two-pixel steps; Z marks zero.
        bne     im_draw_current  ; While remaining two-pixel steps is nonzero, redraw from the current route coordinate.
        lbsr    im_load_segment  ; Fetch a direction and step count or follow the EXTRA connector at the shared-route terminator.
        tst     im_route_done    ; Test the arrival latch for zero or a set sign bit.
        beq     im_draw_current  ; When arrival latch is zero, redraw from the current route coordinate.
        ; Route just completed: apply the arrival reward before refreshing HUD.
        lda     im_kind          ; Read the active intermission kind into A.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     im_award_extra   ; If equal to 1, branch to im_award_extra.

; Award the reward once when im_load_segment reports route completion. Capture the changed
; HUD values immediately, then give each owner one final visual update when it next becomes
; BACK.
im_award_special
        ; SPECIAL arrival: award 100,000 BCD points when Lady Bug overlaps coin.
        lda     <SCORE_BCD       ; Read the packed score high byte into A.
        adda    #$10             ; Add $10 to A.
        daa                      ; Adjust the high score byte back to valid packed decimal after addition.
        sta     <SCORE_BCD       ; Save A as the packed score high byte.
        bra     im_award_capture ; Capture the authoritative post-award HUD values.
im_award_extra
        ; EXTRA arrival: saturate reserve lives at 255 before replacing sprite.
        lda     <LIVES           ; Read the reserve life count into A.
        cmpa    #$FF             ; Compare A with $FF, leaving the result in the flags.
        bhs     im_award_capture ; If unsigned at or above the threshold, capture the authoritative post-award HUD values.
        inc     <LIVES           ; Advance reserve life count by one.
im_award_capture
        jsr     PRES_MAIN_HUD_CAPTURE_PLAYER ; Snapshot authoritative player values for the shared HUD.

im_check_final_hud
        ; Apply arrival visual update once on each A/B buffer.
        lda     im_cur_bit       ; Read the current BACK owner bit into A.
        bita    im_final_mask    ; Test mask arrival visual refresh mask against A without changing the register.
        bne     im_draw_current  ; While arrival visual refresh mask is nonzero, redraw from the current route coordinate.
        ora     im_final_mask    ; Combine A with arrival visual refresh mask.
        sta     im_final_mask    ; Save A as the arrival visual refresh mask.
        lda     im_kind          ; Read the active intermission kind into A.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     im_final_extra   ; If equal to 1, branch to im_final_extra.
        ; SPECIAL: update active player score HUD and despawn the 16x16 coin at (80,16).
        lda     #PRESENTATION_HUD_DRAW_PRIMARY ; Use hud draw primary in A.
        clrb                     ; Clear B to zero.
        jsr     PRES_MAIN_SHARED_HUD ; Paint the HUD group in A with item/argument in B.
        ldx     #IM_SPECIAL_COIN_FB ; Point X at intermission special coin fb.
        lda     #16              ; Use 16 in A.
        sta     im_row_cnt       ; Save A as the scene or coin row count.
        ldd     #0               ; Use 0 in D.
im_clear_coin_row
        std     ,x               ; Write D to the word at X.
        std     2,x              ; Write D to the word at X+2.
        std     4,x              ; Write D to the word at X+4.
        std     6,x              ; Write D to the word at X+6.
        leax    160,x            ; Advance X by 160 to the next position.
        dec     im_row_cnt       ; Count down scene or coin row count; Z marks zero.
        bne     im_clear_coin_row ; While scene or coin row count is nonzero, branch to im_clear_coin_row.
        bra     im_draw_current  ; Redraw from the current route coordinate.
im_final_extra
        ; EXTRA: paint permanent 16x16 reserve marker in place of moving sprite.
        lda     #PRESENTATION_HUD_DRAW_LIVES ; Use hud draw lives in A.
        clrb                     ; Clear B to zero.
        jsr     PRES_MAIN_SHARED_HUD ; Paint the HUD group in A with item/argument in B.

im_draw_current
        ; Step 4: Draw Lady Bug if onscreen, except after EXTRA settles into HUD.
        tst     im_route_done    ; Test the arrival latch for zero or a set sign bit.
        beq     idc_check_y      ; When arrival latch is zero, branch to idc_check_y.
        lda     im_kind          ; Read the active intermission kind into A.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     im_finish_frame  ; If equal to 1, finish this owner without drawing a transient sprite.
idc_check_y
        tst     im_pos_y         ; Test the signed 16-bit actor Y in pixels for zero or a set sign bit.
        bmi     im_finish_frame  ; If the value is negative, finish this owner without drawing a transient sprite.
        lbsr    im_draw_sprite   ; Capture the active owner's underlay and paint the current sparse Lady Bug frame.
im_finish_frame
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     PRES_MAIN_FB_FINISH ; Finish BACK work through the resident publication protocol.
        lda     #1               ; Return 1 after finishing this hidden frame.
        rts                      ; Return A=1 to retain this foreground interval.

; ------------------------------------------------------------------------------
; im_load_segment: read next (dir, steps) from page $26, chaining EXTRA connector.
; ------------------------------------------------------------------------------
; === Subroutine ===
; Name: im_load_segment
; Type: Subroutine
; Category: copy
; Summary: Fetch a direction and step count or follow the EXTRA connector at the shared-route terminator.
; Deep dive: screen-flow-and-intermissions
; Arguments: im_seg_ptr addresses the next record; im_extra_slot selects the connector.
; Returns: im_dir/im_steps set and pointer advanced, or im_route_done set.
; Clobbers: A, B, X, CC.
; Reads: Route page, im_seg_ptr, im_extra_phase and im_extra_slot.
; Writes: Route cursor, direction, count, completion and PAR5.
; Side effects: Selects event-data page temporarily.
; Invariants: $FF ends a route; PAR5 returns to $34.
; Other entry points: None
; === End ===
im_load_segment
        lda     #EVENT_DATA_PAGE ; Use data page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     im_seg_ptr       ; Read the route cursor in mapped event-data window into X.
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        cmpa    #$FF             ; Check whether the route byte is a terminator instead of a direction.
        bne     ils_store        ; If different from $FF, commit the direction, step count and next route address.
        tst     im_extra_phase   ; Test the shared-route continuation flag for zero or a set sign bit.
        beq     ils_route_end    ; When shared-route continuation flag is zero, mark the overall route complete.
        clr     im_extra_phase   ; Clear shared-route continuation flag to zero.
        lda     im_extra_slot    ; Read the pre-award lives clamped to slot 11 into A.
        ldb     #EVENT_EXTRA_CONNECTOR_STRIDE ; Use extra connector stride in B.
        mul                      ; Scale A by extra connector stride; the unsigned product is in D.
        addd    #EVENT_EXTRA_CONNECTORS_ADDR ; Add extra connectors addr to D.
        tfr     d,x              ; Pass the value in D onward in X.
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        cmpa    #$FF             ; Check whether the route byte is a terminator instead of a direction.
        beq     ils_route_end    ; If equal to $FF, mark the overall route complete.
ils_store
        sta     im_dir           ; Save A as the active segment direction.
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        stb     im_steps         ; Save B as the remaining two-pixel steps.
        stx     im_seg_ptr       ; Save X as the route cursor in mapped event-data window.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with the next segment active and game-state RAM mapped.

; This is the terminal route marker. The EXTRA shared marker instead clears its continuation
; flag, selects the connector by reserve slot and reads that connector's first direction.
ils_route_end
        lda     #1               ; Use a nonzero value for the finished-route latch.
        sta     im_route_done    ; Save A as the arrival latch.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with the route complete and game-state RAM mapped.

; ------------------------------------------------------------------------------
; im_draw_scene: draw 24x24 CoCo Event Scene from pages $26/$25 into BACK.
; ------------------------------------------------------------------------------
; === Subroutine ===
; Name: im_draw_scene
; Type: Subroutine
; Category: render
; Summary: Tile the 24-by-24 event scene into columns 8 through 31 of hidden BACK.
; Deep dive: screen-flow-and-intermissions
; Arguments: im_kind selects map; BACK pages already mapped.
; Returns: Scene painted; PAR5=$34.
; Clobbers: A, B, X, Y, U, CC.
; Reads: Event map entries from page $26 and atlas tiles from page $25.
; Writes: BACK pixels and local row, column and map cursors.
; Side effects: PAR5 changes between map and atlas for each tile.
; Invariants: An 8-by-8 tile spans four packed bytes per scanline, at stride 160.
; Other entry points: None
; === End ===
im_draw_scene
        lda     im_kind          ; Read the active intermission kind into A.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     ids_extra        ; If equal to 1, branch to ids_extra.
        ldx     #EVENT_SPECIAL_MAP_ADDR ; Point X at special map addr.
        bra     ids_start        ; Continue at ids_start.
ids_extra
        ldx     #EVENT_EXTRA_MAP_ADDR ; Point X at extra map addr.
ids_start
        stx     im_map_ptr       ; Save X as the map cursor in mapped event-data window.
        ldy     #$2020                  ; row 0, col 8 ($2000 + 8*4)
        lda     #24              ; Use 24 in A.
        sta     im_row_cnt       ; Save A as the scene or coin row count.
ids_row_loop
        lda     #24              ; Use 24 in A.
        sta     im_col_cnt       ; Save A as the remaining tile columns.
        sty     im_row_fb        ; Save Y as the framebuffer root of current tile row.

; Each map byte selects a 32-byte tile. Map the event-data page to fetch the ID, then the
; atlas page to copy eight rows; both banks occupy the same $A000 CPU window.
ids_col_loop
        lda     #EVENT_DATA_PAGE ; Use data page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     im_map_ptr       ; Read the map cursor in mapped event-data window into X.
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        stx     im_map_ptr       ; Save X as the map cursor in mapped event-data window.
        ldb     #32              ; Scale the map tile ID by the 32-byte atlas record size.
        mul                      ; Scale A by 32; the unsigned product is in D.
        addd    #EVENT_ATLAS_ADDR ; Add atlas addr to D.
        tfr     d,x              ; Pass the value in D onward in X.
        lda     #EVENT_ATLAS_PAGE ; Use atlas page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ; Blit 8x8 tile (8 rows x 4 bytes) from X to BACK Y.
        pshs    y                ; Save Y on the system stack.
        ldb     #8               ; Use 8 in B.
ids_tile_row
        ldu     ,x++             ; Read two packed pixel bytes from the tile and advance its source.
        stu     ,y               ; Write the left half of this tile row into BACK.
        ldu     ,x++             ; Read two packed pixel bytes from the tile and advance its source.
        stu     2,y              ; Write the right half of this tile row into BACK.
        leay    160,y            ; Step down one packed framebuffer scanline.
        decb                     ; Count down B; Z marks zero.
        bne     ids_tile_row     ; While nonzero or unequal, copy another of the tile's eight scanlines.
        puls    y                ; Recover Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        dec     im_col_cnt       ; Count down remaining tile columns; Z marks zero.
        bne     ids_col_loop     ; While remaining tile columns is nonzero, fetch the next tile ID in this map row.
        ldd     im_row_fb        ; Read the framebuffer root of current tile row into D.
        addd    #1280                   ; next tile row (8 * 160)
        tfr     d,y              ; Pass the value in D onward in Y.
        dec     im_row_cnt       ; Count down scene or coin row count; Z marks zero.
        bne     ids_row_loop     ; While scene or coin row count is nonzero, draw the next row of scene tiles.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with the static scene ready for the HUD pass.

; ------------------------------------------------------------------------------
; im_draw_sprite: save owner underlay and draw animated Lady Bug at (x, y).
; ------------------------------------------------------------------------------
; === Subroutine ===
; Name: im_draw_sprite
; Type: Subroutine
; Category: render
; Summary: Capture the active owner's underlay and paint the current sparse Lady Bug frame.
; Deep dive: screen-flow-and-intermissions
; Arguments: Visible route coordinates and BACK mapped; im_dir and animation tick initialized.
; Returns: Owner-specific underlay valid and sprite drawn; PAR5=$34.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: Position, animation phase, direction, BACK owner and sparse frame entry.
; Writes: PLAYER_FB, PLAYER_BG_PTR, owner-local saved position/pixels and BACK.
; Side effects: Temporarily maps the sparse index and selected payload.
; Invariants: Only the current owner's underlay is changed; X position is converted from pixels to packed bytes.
; Other entry points: None
; === End ===
im_draw_sprite
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     im_pos_y+1       ; Read the low byte of the signed 16-bit actor Y in pixels into A.
        ldb     #160             ; Use 160 in B.
        mul                      ; Scale A by 160; the unsigned product is in D.
        addd    #$2000           ; Add $2000 to D.
        std     im_fb_dst        ; Save D as the computed actor destination in BACK.
        ldd     im_pos_x         ; Read the signed 16-bit actor X in pixels into D.
        lsra                     ; Shift the high byte of the pixel X coordinate into carry.
        rorb                     ; Rotate carry through the low byte to halve X for packed pixels.
        clra                     ; Clear A to zero.
        addd    im_fb_dst        ; Add computed actor destination in BACK to D.
        std     im_fb_dst        ; Save D as the computed actor destination in BACK.
        std     <PLAYER_FB       ; Save D as the 16-bit current player framebuffer root.

        tst     <FB_BACK         ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        bne     idsp_save_b      ; While hidden framebuffer owner ID is nonzero, branch to idsp_save_b.
        std     im_old_fb_a      ; Save D as the owner A saved actor root.
        ldx     #IM_SAVE_A       ; Point X at intermission save a.
        stx     <PLAYER_BG_PTR   ; Save X as the 16-bit player save-under pointer.
        jsr     PRES_MAIN_SAVE_PLAYER ; Capture the current BACK bytes under PLAYER_FB.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        sta     im_valid_a       ; Save A as the owner A underlay validity.
        bra     idsp_blit        ; Continue at idsp_blit.
idsp_save_b
        std     im_old_fb_b      ; Save D as the owner B saved actor root.
        ldx     #IM_SAVE_B       ; Point X at intermission save b.
        stx     <PLAYER_BG_PTR   ; Save X as the 16-bit player save-under pointer.
        jsr     PRES_MAIN_SAVE_PLAYER ; Capture the current BACK bytes under PLAYER_FB.
        lda     #1               ; Mark owner B's new underlay valid.
        sta     im_valid_b       ; Save A as the owner B underlay validity.

; The sparse frame directory holds one physical page byte and one 16-bit stream pointer per
; entry. Resolve both while the directory is mapped, then select the payload page before
; calling the renderer.
idsp_blit
        ; Sparse frame index = im_dir * 4 + ((im_anim_tick >> 2) & 3).
        lda     im_anim_tick     ; Read the completed route-step count into A.
        lsra                     ; Shift the high byte of the pixel X coordinate into carry.
        lsra                     ; Shift the high byte of the pixel X coordinate into carry.
        anda    #3               ; Mask A with 3.
        ldb     im_dir           ; Read the active segment direction into B.
        lslb                     ; Double B, shifting its high bit into carry.
        lslb                     ; Double B, shifting its high bit into carry.
        pshs    b                ; Save B on the system stack.
        adda    ,s+              ; Add byte at S and advance S by 1 to A.
        ldb     #3               ; Use 3 in B.
        mul                      ; Scale A by 3; the unsigned product is in D.
        tfr     d,x              ; Pass the value in D onward in X.
        lda     #SPARSE_PLAYER_PAGE ; Use sparse player page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        leax    SPARSE_PLAYER_INDEX,x ; Advance X by SPARSE_PLAYER_INDEX to the next position.
        ldu     1,x              ; Read the word at X+1 into U.
        lda     ,x               ; Read the byte at X into A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     im_fb_dst        ; Read the computed actor destination in BACK into X.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with this owner's saved underlay and new sprite frame.

; ------------------------------------------------------------------------------
; Local RAM state inside $0300-$06A9 (phase-exclusive).
; ------------------------------------------------------------------------------
; === Variable ===
; Name: im_kind
; Type: Variable
; Category: presentation
; Summary: Active intermission kind.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: 1 selects EXTRA, 2 selects SPECIAL.
; === End ===
im_kind         fcb     0

; === Variable ===
; Name: im_init_mask
; Type: Variable
; Category: presentation
; Summary: Static scene initialization mask.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Bits 0 and 1 mark the A and B owners.
; === End ===
im_init_mask    fcb     0

; === Variable ===
; Name: im_final_mask
; Type: Variable
; Category: presentation
; Summary: Arrival visual refresh mask.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: The exit gate waits until both bits are set.
; === End ===
im_final_mask   fcb     0

; === Variable ===
; Name: im_cur_bit
; Type: Variable
; Category: presentation
; Summary: Current BACK owner bit.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: A uses bit 0 and B uses bit 1.
; === End ===
im_cur_bit      fcb     0

; === Variable ===
; Name: im_route_done
; Type: Variable
; Category: presentation
; Summary: Arrival latch.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Set on the final route terminator.
; === End ===
im_route_done   fcb     0

; === Variable ===
; Name: im_parity
; Type: Variable
; Category: presentation
; Summary: Route pacing counter.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Odd values advance the sprite two pixels.
; === End ===
im_parity       fcb     0

; === Variable ===
; Name: im_anim_tick
; Type: Variable
; Category: presentation
; Summary: Completed route-step count.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Bits 2 and 3 select the walking frame.
; === End ===
im_anim_tick    fcb     0

; === Variable ===
; Name: im_extra_phase
; Type: Variable
; Category: presentation
; Summary: Shared-route continuation flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Set only for the EXTRA shared route, then cleared when entering the connector.
; === End ===
im_extra_phase  fcb     0

; === Variable ===
; Name: im_extra_slot
; Type: Variable
; Category: presentation
; Summary: Pre-award lives clamped to slot 11.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Selects the EXTRA connector.
; === End ===
im_extra_slot   fcb     0

; === Variable ===
; Name: im_dir
; Type: Variable
; Category: presentation
; Summary: Active segment direction.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: 0 north, 1 east, 2 south, 3 west.
; === End ===
im_dir          fcb     0

; === Variable ===
; Name: im_steps
; Type: Variable
; Category: presentation
; Summary: Remaining two-pixel steps.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: The count reaching zero fetches the next segment.
; === End ===
im_steps        fcb     0

; === Variable ===
; Name: im_row_cnt
; Type: Variable
; Category: presentation
; Summary: Scene or coin row count.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Scene paint uses 24 tile rows; coin erase uses 16 pixel rows.
; === End ===
im_row_cnt      fcb     0

; === Variable ===
; Name: im_col_cnt
; Type: Variable
; Category: presentation
; Summary: Remaining tile columns.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Counts down from 24 for each event map row.
; === End ===
im_col_cnt      fcb     0

; === Variable ===
; Name: im_valid_a
; Type: Variable
; Category: presentation
; Summary: Owner A underlay validity.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Cleared after restore or complete scene repaint.
; === End ===
im_valid_a      fcb     0

; === Variable ===
; Name: im_valid_b
; Type: Variable
; Category: presentation
; Summary: Owner B underlay validity.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Cleared after restore or complete scene repaint.
; === End ===
im_valid_b      fcb     0

; === Variable ===
; Name: im_dwell
; Type: Variable
; Category: presentation
; Summary: Remaining arrival dwell ticks.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Starts at 30; decrements after both owners show the arrival state.
; === End ===
im_dwell        fcb     0

; === Variable ===
; Name: im_audio_started
; Type: Variable
; Category: presentation
; Summary: Celebration cue issued flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Arms once the route begins moving onscreen.
; === End ===
im_audio_started fcb    0

; === Variable ===
; Name: im_pos_x
; Type: Variable
; Category: presentation
; Summary: Signed 16-bit actor X in pixels.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Even positions align the sprite to packed bytes.
; === End ===
im_pos_x        fdb     0

; === Variable ===
; Name: im_pos_y
; Type: Variable
; Category: presentation
; Summary: Signed 16-bit actor Y in pixels.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: A negative high byte keeps the actor offscreen.
; === End ===
im_pos_y        fdb     0

; === Variable ===
; Name: im_seg_ptr
; Type: Variable
; Category: presentation
; Summary: Route cursor in mapped event-data window.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Points to the next direction/count record.
; === End ===
im_seg_ptr      fdb     0

; === Variable ===
; Name: im_map_ptr
; Type: Variable
; Category: presentation
; Summary: Map cursor in mapped event-data window.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Advances once for every 8-by-8 tile.
; === End ===
im_map_ptr      fdb     0

; === Variable ===
; Name: im_row_fb
; Type: Variable
; Category: presentation
; Summary: Framebuffer root of current tile row.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Row advance uses this root plus 1280 bytes.
; === End ===
im_row_fb       fdb     0

; === Variable ===
; Name: im_fb_dst
; Type: Variable
; Category: presentation
; Summary: Computed actor destination in BACK.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Combines base, scanline stride and half the X coordinate.
; === End ===
im_fb_dst       fdb     0

; === Variable ===
; Name: im_old_fb_a
; Type: Variable
; Category: presentation
; Summary: Owner A saved actor root.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Paired with the A underlay bytes.
; === End ===
im_old_fb_a     fdb     0

; === Variable ===
; Name: im_old_fb_b
; Type: Variable
; Category: presentation
; Summary: Owner B saved actor root.
; Deep dive: screen-flow-and-intermissions
; Reads: The installed intermission overlay.
; Writes: The installed intermission overlay.
; Side effects: None.
; Invariants: Paired with the B underlay bytes.
; === End ===
im_old_fb_b     fdb     0
intermission_runtime_end
