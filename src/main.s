; DOC-002 source-contract mirror contract skull_tick profile=state: Dispatch an aligned pending drop or safe departure check through the page-$27 controller.
; DOC-002 source-contract mirror contract skull_render_back profile=render: Apply pending skull overlays and inventory changes to the selected actor-free BACK surface.
; DOC-002 source-contract mirror contract draw_entity_record profile=render: Load an entity record into draw scratch and draw its native mask.
; DOC-002 source-contract mirror contract entity_framebuffer profile=copy: Resolve the current entity coordinate to its native framebuffer origin.
; DOC-002 source-contract mirror contract ceo_preserve profile=render: Close the cached run and advance past one transparent framebuffer byte.
; DOC-002 source-contract mirror contract init_entities_live profile=state: Initialize stage entities using the selected live skull rule.
; DOC-002 source-contract mirror contract tp_hud_scores profile=render: Draw player score fields through the banked painter while preserving PAR4.
; DOC-002 source-contract mirror contract tp_call profile=state: Map page $27 for one controller callback and restore caller PAR4 and condition codes.
; DOC-002 source-contract mirror contract hud_active_stage profile=render: Read the active stage or the authored Instructions preview stage.
; DOC-002 source-contract mirror contract tp_gameplay_reentry profile=state: Restore gameplay mapping and invalidate both framebuffer ledgers.
; DOC-002 source-contract mirror contract tp_after_over profile=state: Schedule the survivor after credits dwell on Game Over.
; DOC-002 source-contract mirror contract tp_name_next profile=state: Load the next finished player's ranking candidate.
; DOC-002 source-contract mirror contract tp_begin_turn profile=state: Apply a pending handoff while preserving the framebuffer mapping.
; DOC-002 source-contract mirror contract tp_death profile=state: Save the active player and schedule the next eligible turn.
; DOC-002 source-contract mirror contract tp_new_session profile=state: Reset alternating-session ownership for the selected player count.
; DOC-002 source-contract mirror contract reset_bonus_colour profile=state: Initialize the existing collectible cycle red with thirty scheduled ticks and invalidate the existing entity colour cache at initial and next-stage boundaries.
; DOC-002 source-contract mirror contract presentation_key_service profile=input: Call the bounded physical key component, restore the caller bank mapping, and advance directional menu repeat after a scan.
; DOC-002 source-contract mirror contract menu_repeat profile=input: Call the relocated page-$27 directional repeat controller while preserving PAR4.
; DOC-002 source-contract mirror contract KEY_SERVICE_EXEC profile=input: Generated page-$3D entry address for key_service, placed after the audio runtime with $BA00 as the minimum.
; DOC-002 source-contract mirror contract asset_draw_hud_digit profile=render: Draw one shared-font HUD digit.
; DOC-002 source-contract mirror contract asset_draw_two_digits profile=render: Draw a two-digit HUD value with a leading zero.
; DOC-002 source-contract mirror contract life_marker_position profile=render: Map reserve slots 0-11 to authored HUD tile roots; write HUD_X and HUD_Y only.
; DOC-002 source-contract mirror contract adaptive_install_active profile=copy: Restore the active low-RAM driver from staged page $3D after a presentation overlay retires.
; DOC-002 source-contract mirror contract AD_WORK_EXEC profile=framebuffer: Execute the active logical batch, damage reduction, audio service and BACK publication transaction.
; DOC-002 source-contract mirror contract AD_RESET_EXEC profile=state: Rebase adaptive phase time and clear both damage journals outside active publication.
; DOC-002 source-contract mirror contract AD_CLOCK_EXEC profile=root: Read an atomic raw VBlank snapshot through the fitted mapped gateway.
        include "adaptive_interface.inc"
        ifndef ADAPTIVE_RENDERING
ADAPTIVE_RENDERING equ 0
        endc
; DOC-002 source-contract mirror contract asset_draw_top_hud profile=render: Draw the shared player score on every screen except demo, where its authored zero remains visible, then draw the committed TOP name and score.
; DOC-002 source-contract mirror contract hud_snapshot_init profile=copy: Clear the shared HUD snapshot after boot streams retire, seed PART to the first stage, and copy TOP from the current table leader.
; DOC-002 source-contract mirror contract hud_snapshot_capture_player profile=copy: Copy the current player-owned score, stage, lives, multiplier, and SPECIAL/EXTRA progress into the shared snapshot before HUD drawing.
; DOC-002 source-contract mirror contract check_bonus_life profile=score-bonus-life: Award every reached score threshold during credited, living gameplay.
; DOC-002 source-contract mirror contract check_special_bonus_life profile=score-bonus-life: Award reached thresholds after the live SPECIAL route and Cue 11 finish, including thresholds crossed before six-digit rollover.
; DOC-002 source-contract mirror profile score-bonus-life Inputs: PAR5 maps page $34; the SPECIAL entry is called only when exiting a live SPECIAL intermission after the reward and its audio drain.
; DOC-002 source-contract mirror profile score-bonus-life Outputs: Up to 255 reserve lives, next packed BCD threshold or zero, and RF_LIVES for normal HUD redraw when a threshold is crossed.
; DOC-002 source-contract mirror profile score-bonus-life Clobbers: A, B, D, X, and condition codes except interrupt mask bits.
; DOC-002 source-contract mirror profile score-bonus-life Reads: PRES_MODE, DEATH_STATE, SCORE_BCD, MENU_BONUS_LIFE, NEXT_BONUS_BCD, LIVES, and RENDER_FLAGS.
; DOC-002 source-contract mirror profile score-bonus-life Writes: NEXT_BONUS_BCD, LIVES, RENDER_FLAGS, and the mapped audio queue.
; DOC-002 source-contract mirror profile score-bonus-life Side effects: Requests dedicated extra-life Cue 14 for each crossing; the audio queue coalesces duplicate requests. No intermission is requested.
; DOC-002 source-contract mirror profile score-bonus-life Invariants: Restores PAR5 to $34; zero interval or threshold makes no awards; an increment beyond $99 disables further awards for this game.
; DOC-002 source-contract mirror contract hud_snapshot_refresh_top profile=copy: Copy the committed ten-byte row-one score and name into the shared TOP snapshot.
; DOC-002 source-contract mirror contract draw_shared_hud profile=render: Shared entry alias to draw_hud; Instructions uses nonzero B for its event descriptor, selected word groups use B=0 for a full row or B=1..7 for one column.
; DOC-002 source-contract mirror contract HUD_WORD_EXEC profile=render: Generated page-$3D address of the shared word painter at $BF00.
; DOC-002 source-contract mirror contract dynamic_dispatch profile=render: Resolve one generated tile descriptor to its native graphic or shared glyph painter.
; DOC-002 source-contract mirror contract gameplay_dispatch profile=state: Gameplay dispatch.
; DOC-002 source-contract mirror contract initial_entry_tick profile=movement: Initial entry tick.
; DOC-002 source-contract mirror contract keyboard_read_axis profile=input: Keyboard read axis.
; DOC-002 source-contract mirror contract nlt_delta profile=state: Resolve a late-turn direction displacement.
; DOC-002 source-contract mirror contract presentation_dispatch profile=state: Presentation dispatch.
; DOC-002 source-contract mirror contract presentation_page24_resume profile=root: Restore PAR5 to physical page $24, then resume the saved page-$24 presentation continuation after a resident borrow.
; DOC-002 source-contract mirror contract primary_cache_mask profile=render: Rebind cached primary/accent palette bits.
; DOC-002 source-contract mirror contract rebind_cache_value profile=render: Rebind cached primary/accent palette bits.
; DOC-002 source-contract mirror contract replay_entity_overlay_common profile=render: Replay entity overlay common.
; DOC-002 source-contract mirror contract shared_mask profile=render: Shared mask.
;==============================================================================
; Ladybug — main.s
;==============================================================================
; DOC-002 source-contract mirror begins. Canonical definitions:
; wiki/internal/implementation/routine-catalog.html
; DOC-002 source-contract mirror profile copy Inputs: Source and destination identities, bounded count or stream metadata, and any required mapped page
; DOC-002 source-contract mirror profile copy Outputs: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; DOC-002 source-contract mirror profile copy Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile copy Reads: The declared source stream, table, framebuffer rows, or metadata record
; DOC-002 source-contract mirror profile copy Writes: Only the declared bounded destination record, cache, row range, or scratch fields
; DOC-002 source-contract mirror profile copy Side effects: May temporarily map a required GIME page while moving or decoding data
; DOC-002 source-contract mirror profile copy Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; DOC-002 source-contract mirror profile framebuffer Inputs: ACTIVE/PENDING state, BACK identity, owner metadata, and the current worklist
; DOC-002 source-contract mirror profile framebuffer Outputs: A prepared, captured, finished, or published framebuffer transaction as named by the routine
; DOC-002 source-contract mirror profile framebuffer Clobbers: A, B, D, X, Y, U, and condition codes unless the fixed entry contract narrows them
; DOC-002 source-contract mirror profile framebuffer Reads: Always-mapped framebuffer protocol bytes and owner-local metadata
; DOC-002 source-contract mirror profile framebuffer Writes: Framebuffer protocol bytes, BACK pixels, owner-local metadata, and GIME display offset only at IRQ publication
; DOC-002 source-contract mirror profile framebuffer Side effects: Advances one bounded phase of the persistent A/B transaction
; DOC-002 source-contract mirror profile framebuffer Invariants: Foreground code may arm PENDING but only Vbord IRQ publishes FRONT; mapping-sensitive pointers do not outlive PAR changes
; DOC-002 source-contract mirror profile input Inputs: PIA input state, prior sampled state, and axis or key selection
; DOC-002 source-contract mirror profile input Outputs: Normalized input state, edge bits, or axis sample
; DOC-002 source-contract mirror profile input Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile input Reads: PIA registers and prior input samples
; DOC-002 source-contract mirror profile input Writes: Owned input state and temporary PIA scan selection
; DOC-002 source-contract mirror profile input Side effects: Temporarily drives keyboard or joystick scan hardware
; DOC-002 source-contract mirror profile input Invariants: PIA control and drive state are restored to the runtime convention before return
; DOC-002 source-contract mirror profile movement Inputs: Current actor coordinates, direction, maze topology, gate state, and collision state
; DOC-002 source-contract mirror profile movement Outputs: A legality result, selected direction, contact result, or updated actor state
; DOC-002 source-contract mirror profile movement Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile movement Reads: Authoritative actor records, maze and gate tables, and movement scratch
; DOC-002 source-contract mirror profile movement Writes: Owned actor state, collision flags, and render intents required by the movement result
; DOC-002 source-contract mirror profile movement Side effects: May change authoritative gameplay state and queue later composition
; DOC-002 source-contract mirror profile movement Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; DOC-002 source-contract mirror profile render Inputs: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; DOC-002 source-contract mirror profile render Outputs: Updated destination pixels and any owner-local history required by later restoration
; DOC-002 source-contract mirror profile render Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile render Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; DOC-002 source-contract mirror profile render Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; DOC-002 source-contract mirror profile render Side effects: Changes a non-visible composition surface or its metadata
; DOC-002 source-contract mirror profile render Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; DOC-002 source-contract mirror profile root Inputs: Entry-specific machine state and the shared direct-page protocol named by the routine purpose
; DOC-002 source-contract mirror profile root Outputs: Control transfers or status values defined by the routine purpose
; DOC-002 source-contract mirror profile root Clobbers: A, B, D, X, Y, U, and condition codes unless the caller-facing entry contract states otherwise
; DOC-002 source-contract mirror profile root Reads: Always-mapped direct-page protocol state plus the module-owned state required by the selected operation
; DOC-002 source-contract mirror profile root Writes: Module-owned state and mapped hardware registers required to establish or dispatch the operation
; DOC-002 source-contract mirror profile root Side effects: May change mapping, interrupt, rendering, or lifecycle ownership as stated by the routine purpose
; DOC-002 source-contract mirror profile root Invariants: The stack remains balanced and every temporary PAR mapping is restored or deliberately handed off before return
; DOC-002 source-contract mirror profile state Inputs: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; DOC-002 source-contract mirror profile state Outputs: Updated authoritative state and condition codes used by the immediate caller
; DOC-002 source-contract mirror profile state Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile state Reads: Owned direct-page and page-$34 state needed for the operation
; DOC-002 source-contract mirror profile state Writes: Only the owned state fields and render intents required by the operation
; DOC-002 source-contract mirror profile state Side effects: May enqueue rendering work but does not publish FRONT
; DOC-002 source-contract mirror profile state Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; DOC-002 source-contract mirror contract add_bonus_score profile=state: Add bonus score.
; DOC-002 source-contract mirror contract add_dot_score profile=state: Add dot score.
; DOC-002 source-contract mirror contract add_special_score profile=state: Add special score.
; DOC-002 source-contract mirror contract apply_letter_pickup profile=state: Update SPECIAL/EXTRA state; complete-profile letter fields are painted by the queued shared HUD refresh.
; DOC-002 source-contract mirror contract begin_score_popup profile=state: Begin score popup.
; DOC-002 source-contract mirror contract blit_packed_sprite profile=render: Blit packed sprite.
; DOC-002 source-contract mirror contract blit_tile profile=render: Blit tile.
; DOC-002 source-contract mirror contract blit_transparent profile=render: Blit transparent.
; DOC-002 source-contract mirror contract bonus_color_tick profile=state: Advance bonus color state for one scheduled tick.
; DOC-002 source-contract mirror contract build_gate_entity_lists profile=copy: Build gate entity lists.
; DOC-002 source-contract mirror contract cache_entity_operation profile=copy: Cache entity operation.
; DOC-002 source-contract mirror contract cache_entity_overlay profile=copy: Cache entity overlay.
; DOC-002 source-contract mirror contract can_move profile=movement: Determine whether move.
; DOC-002 source-contract mirror contract check_entity_pickup profile=state: Check entity pickup.
; DOC-002 source-contract mirror contract AD_STAGE_CLEAR_EXEC profile=state: Set stage-clear pending after all dots and bonuses are cleared.
; DOC-002 source-contract mirror contract AD_SPECIAL_SCORE_EXEC profile=state: Fixed low-RAM entry to the active-image SPECIAL 100,000-point reward and intermission flag helper.
; DOC-002 source-contract mirror contract AD_EXTRA_COMPLETE_EXEC profile=state: Fixed low-RAM entry to the active-image EXTRA completion, 255-saturating reserve life, and intermission flag helper.
; DOC-002 source-contract mirror contract clear_life_marker profile=state: Clear life marker.
; DOC-002 source-contract mirror contract death_tick profile=state: Advance death state for one scheduled tick.
; DOC-002 source-contract mirror contract draw_all_gates profile=render: Draw all gates.
; DOC-002 source-contract mirror contract draw_authored_hud_tile profile=render: Draw authored hud tile.
; DOC-002 source-contract mirror contract draw_bcd_line profile=render: Draw bcd line.
; DOC-002 source-contract mirror contract draw_cell_overlay profile=render: Draw cell overlay.
; DOC-002 source-contract mirror contract draw_cell_tile profile=render: Draw cell tile.
; DOC-002 source-contract mirror contract draw_death_frame profile=render: Draw death frame using page-$39 right-aligned sparse streams, saving the 9th column for Angel.
; DOC-002 source-contract mirror contract draw_entities profile=render: Draw entities.
; DOC-002 source-contract mirror contract draw_entity_object profile=render: Draw entity object.
; DOC-002 source-contract mirror contract draw_gate profile=render: Draw gate.
; DOC-002 source-contract mirror contract draw_gate_diagonal profile=render: Draw gate diagonal.
; DOC-002 source-contract mirror contract draw_gate_entities profile=render: Draw gate entities.
; DOC-002 source-contract mirror contract draw_gate_overlay profile=render: Draw gate overlay.
; DOC-002 source-contract mirror contract draw_gate_transition profile=render: Draw gate transition.
; DOC-002 source-contract mirror contract draw_hud profile=render: Draw A-selected common HUD groups from the owner snapshot; Instructions uses nonzero B for its event descriptor, selected word groups use B=0 for a full row or B=1..7 for a column, and PAR5 is preserved.
; DOC-002 source-contract mirror contract draw_hud_digit profile=render: Draw hud digit.
; DOC-002 source-contract mirror contract draw_hud_tile profile=render: Draw hud tile.
; DOC-002 source-contract mirror contract draw_life_marker profile=render: Draw life marker.
; DOC-002 source-contract mirror contract draw_lives profile=render: Draw lives.
; DOC-002 source-contract mirror contract draw_maze_state_cell profile=render: Draw maze state cell.
; DOC-002 source-contract mirror contract draw_multiplier_hud profile=render: Repaint all three generated multiplier fields, showing the owner multiplier in blue and the other values gray; Instructions forces all three inactive.
; DOC-002 source-contract mirror contract draw_perimeter_box profile=render: Draw perimeter box.
; DOC-002 source-contract mirror contract draw_player profile=render: Draw player.
; DOC-002 source-contract mirror contract draw_popup_multiplier profile=render: Draw popup multiplier.
; DOC-002 source-contract mirror contract draw_recolored_map_tile profile=render: Draw recolored map tile.
; DOC-002 source-contract mirror contract draw_score_popup profile=render: Draw score popup.
; DOC-002 source-contract mirror contract draw_screen profile=render: Draw screen.
; DOC-002 source-contract mirror contract draw_vegetable_fb profile=render: Draw vegetable index 0..17 at BACK destination X using page-$39 sparse streams and restore caller PAR5.
; DOC-002 source-contract mirror contract draw_vegetable_hud profile=render: Draw vegetable hud.
; DOC-002 source-contract mirror contract draw_word_progress_hud profile=render: Save PAR5, map page $3D, call generated HUD_WORD_EXEC with A/B selection, and restore the exact caller mapping.
; DOC-002 source-contract mirror contract dwph_word profile=render: Draw one SPECIAL or EXTRA progress word by recoloring each generated letter tile from its progress bit.
; DOC-002 source-contract mirror contract eat_dot profile=state: Consume the current maze dot, update score and remaining-dot state, and queue the required HUD or stage work.
; DOC-002 source-contract mirror contract enemy_collect profile=state: Dispatch vegetable collection to the installed enemy runtime.
; DOC-002 source-contract mirror contract enemy_release profile=movement: Dispatch an enemy release request to the installed enemy runtime.
; DOC-002 source-contract mirror contract enemy_tick profile=movement: Advance enemy state for one scheduled tick.
; DOC-002 source-contract mirror contract entry profile=root: Enter and initialize the stable resident runtime.
; DOC-002 source-contract mirror contract startup_gmc_entry profile=root: Initialize resident state after GMC loading video is active and arm the temporary IRQ to delegate framebuffer commits.
; DOC-002 source-contract mirror contract erase_entity_footprints profile=render: Restore authored cell pixels beneath every placed entity before runtime overlays are composed.
; DOC-002 source-contract mirror contract expose_player_background profile=render: Expose the background beneath the player for persistent redraw.
; DOC-002 source-contract mirror contract finish_gate_animation profile=state: Finish gate animation.
; DOC-002 source-contract mirror contract framebuffer_project_gate_only profile=framebuffer: Promote pending gate-only intents into the normal framebuffer background worklist.
; DOC-002 source-contract mirror contract gate_render_hidden profile=render: Recompose a gate mutation on the mapped hidden framebuffer without changing visible ownership.
; DOC-002 source-contract mirror contract init_enemy profile=state: Initialize enemy.
; DOC-002 source-contract mirror contract init_entities profile=state: Initialize entities.
; DOC-002 source-contract mirror contract init_game_state profile=state: Initialize score, lives, stage, bonus, death, pickup, and render-protocol state for an Attract preview or fresh game; clear SPECIAL/EXTRA progress, reset multiplier, and seed the repeating score threshold.
; DOC-002 source-contract mirror contract init_gate_state profile=state: Initialize gate state.
; DOC-002 source-contract mirror contract init_joystick profile=state: Initialize joystick.
; DOC-002 source-contract mirror contract init_maze_state profile=state: Initialize maze state.
; DOC-002 source-contract mirror contract init_player profile=state: Initialize player.
; DOC-002 source-contract mirror contract install_phase_tiles_for_screen profile=state: Run the ordered fresh-game initializers after the level-start preparation wrapper restores gameplay mappings.
; DOC-002 source-contract mirror contract read_stage_letter_variants profile=copy: Copy the final three active entity variant bytes through the caller-mapped page-$34 alias into presentation scratch and return U=$C2, B=3.
; DOC-002 source-contract mirror contract irq_handler profile=framebuffer: Service Vbord by delegating the sole framebuffer publication point, then return from interrupt.
; DOC-002 source-contract mirror contract joy_read_axis profile=input: Sample and normalize one joystick axis through the PIA comparator.
; DOC-002 source-contract mirror contract mark_gate_enemy_overlap profile=state: Mark roaming enemy captures whose destinations intersect the current gate mutation.
; DOC-002 source-contract mirror contract merge_sprite_byte profile=state: Merge sprite byte.
; DOC-002 source-contract mirror contract next_stage profile=state: Advance the stage and reinitialize maze, gate, entity, player, enemy, bonus, and render state; reset only the multiplier and retain SPECIAL/EXTRA progress.
; DOC-002 source-contract mirror contract perimeter_box_coordinates profile=copy: Convert the active perimeter box index into its semantic screen coordinates.
; DOC-002 source-contract mirror contract perimeter_timer_tick profile=state: Advance perimeter timer state for one scheduled tick.
; DOC-002 source-contract mirror contract pickup_tick profile=state: Advance pickup state for one scheduled tick.
; DOC-002 source-contract mirror contract place_entity profile=state: Place entity.
; DOC-002 source-contract mirror contract prepare_cell_tile profile=render: Resolve one semantic maze cell and screen tile to framebuffer and tile-source pointers.
; DOC-002 source-contract mirror contract player_animation_tick profile=state: Advance player animation state for one scheduled tick.
; DOC-002 source-contract mirror contract player_cell_offset profile=movement: Convert the player's semantic cell coordinates into a row-major maze offset.
; DOC-002 source-contract mirror contract player_tick profile=movement: Advance player state for one scheduled tick.
; DOC-002 source-contract mirror contract queue_gate_render profile=state: Record the current gate as pending framebuffer work.
; DOC-002 source-contract mirror contract read_joystick profile=input: Sample joystick direction, suppressing player movement writes during wake-only samples.
; DOC-002 source-contract mirror contract refresh_enemy_zone_dot profile=state: Refresh enemy zone dot.
; DOC-002 source-contract mirror contract ai_chase_candidate profile=movement: Prepare a non-reversing Arcade flow direction for the bank-3 chooser's live legality check.
; DOC-002 source-contract mirror contract ai_cell_index profile=movement: Convert even maze coordinates to the row-major pursuit flow index.
; DOC-002 source-contract mirror contract ai_seed_coordinate profile=movement: Round one player coordinate down to an even intersection and clamp it to the pursuit grid.
; DOC-002 source-contract mirror contract ai_pursuit_tick profile=state: Advance the live Arcade chase clocks and one bounded slice of the maze flow sweep.
; DOC-002 source-contract mirror contract reload_box_timer profile=state: Reload the gameplay perimeter timer from the selected difficulty curve or the Demo Easy curve.
; DOC-002 source-contract mirror contract reload_enemy_box_timer profile=state: Route enemy lifecycle timer reloads through the shared difficulty curve.
; DOC-002 source-contract mirror contract render_frame profile=render: Render frame.
; DOC-002 source-contract mirror contract replay_gate_entity_overlay profile=state: Replay gate entity overlay.
; DOC-002 source-contract mirror contract reset_enemy_state profile=state: Reset the enemy lifecycle, pursuit clocks, and flow field.
; DOC-002 source-contract mirror contract reset_perimeter_visual profile=state: Reset perimeter visual.
; DOC-002 source-contract mirror contract restore_entity_footprint profile=render: Restore entity footprint.
; DOC-002 source-contract mirror contract restore_gate_background profile=render: Restore gate background.
; DOC-002 source-contract mirror contract restore_gate_diagonal_dots profile=render: Restore gate diagonal dots.
; DOC-002 source-contract mirror contract restore_angel_col9 profile=render: Restore the saved 9th byte column (rows 0..15 at PLAYER_OLD_FB+8) for the active BACK owner if valid, then clear its valid flag.
; DOC-002 source-contract mirror contract restore_player profile=render: Restore player.
; DOC-002 source-contract mirror contract rng_next profile=state: Advance rng next and return its next value.
; DOC-002 source-contract mirror contract save_angel_col9 profile=render: Save the 9th byte column (rows 0..15 at PLAYER_FB+8) into the active BACK owner ledger when drawing Angel.
; DOC-002 source-contract mirror contract save_player profile=render: Save player.
; DOC-002 source-contract mirror contract test_cell_offset profile=movement: Test cell offset.
; DOC-002 source-contract mirror ends.
; Phase 4: joystick-driven Lady Bug movement over the authored screen.
;
; Builds on Phase 2.3 (hi-res 320×192×16 + MMU + palette + IRQ tick) by:
;   - Compiling tiled/coco-screen.tmx into a one-byte tile map and a
;     deduplicated packed 4bpp tile atlas before assembly.
;   - Flattening visible Tiled layers and applying horizontal/vertical flips.
;   - blit_tile: 8 rows x 4 bytes, stride 160.
;   - Polling the right joystick through the PIA DAC/comparator path.
;   - Transparent 16x16 player frames with background save/restore.
;   - Semantic maze collision and dot removal.
;
; Visible: the authored screen with a moving, maze-constrained Lady Bug.
;==============================================================================

        pragma  nodollarlocal,6809
        ifndef  PERSISTENT_FB
PERSISTENT_FB equ 1
        endc

;------------------------------------------------------------------------------
; DP allocation (page $00)
;------------------------------------------------------------------------------
        setdp   $00
        include "ladybug_audio_symbols.inc"
        include "audio_layout.inc"
        include "ladybug_feat011_fixture.inc"
        ifne COMPLETE_PROFILE
        include "ladybug_text_colours.inc"
        endc
        ifndef  FEAT011_FIXTURE
FEAT011_FIXTURE equ 0
        endc
        ifndef  INPUT_JOYSTICK
INPUT_JOYSTICK equ 0            ; direct CoCo arrows unless explicitly selected
        endc

        ifne COMPLETE_PROFILE
AUDIO_ENGINE_EXEC   equ AUDIO_SERVICE_GAMEPLAY
AUDIO_ENQUEUE_EXEC  equ $A006
        else
AUDIO_ENGINE_EXEC   equ $0300
AUDIO_ENQUEUE_EXEC  equ $0306
        endc
AUDIO_INIT_EXEC     equ $0303
; === Variable ===
; Name: PRES_NAME_PTR
; Type: Variable
; Category: screen-flow
; Summary: Saved continuation for page-$24 presentation code crossing a resident bank borrow.
; Deep dive: screen-flow-and-intermissions
; Reads: Saved continuation for page-$24 presentation code crossing a resident bank borrow.
; Writes: Presentation control or entry handling owns changes to this field.
; Side effects: None
; Invariants: Presentation control or entry handling owns changes to this field.
; === End ===
PRES_NAME_PTR       equ $00E4

; === Variable ===
; Name: LAST_FRAME
; Type: Variable
; Category: maze-and-actors
; Summary: Last foreground-consumed low byte of the vertical-border frame counter.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Last foreground-consumed low byte of the vertical-border frame counter.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
LAST_FRAME    equ $0000         ; last processed Vbord counter low byte
; === Variable ===
; Name: JOY_X
; Type: Variable
; Category: input
; Summary: Raw horizontal axis sample for the joystick or its keyboard equivalent.
; Deep dive: screen-flow-and-intermissions
; Reads: Raw horizontal axis sample for the joystick or its keyboard equivalent.
; Writes: Foreground input code owns the main sample and scratch writes.
; Side effects: None
; Invariants: Foreground input code owns the main sample and scratch writes.
; === End ===
JOY_X         equ $0001         ; analog X 0..63; keyboard virtual X 0,32,64
; === Variable ===
; Name: FRAMES
; Type: Variable
; Category: maze-and-actors
; Summary: Big-endian vertical-border frame counter shared by foreground and IRQ.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Big-endian vertical-border frame counter shared by foreground and IRQ.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
FRAMES        equ $0002         ; u16 frame counter
JOY_Y         equ $0004         ; analog Y 0..63; keyboard virtual Y 0,32,64
; === Variable ===
; Name: JOY_DIR
; Type: Variable
; Category: input
; Summary: Most recent cardinal input request, with $FF used for neutral.
; Deep dive: screen-flow-and-intermissions
; Reads: Most recent cardinal input request, with $FF used for neutral.
; Writes: Foreground input code owns the main sample and scratch writes.
; Side effects: None
; Invariants: Foreground input code owns the main sample and scratch writes.
; === End ===
JOY_DIR       equ $0005         ; requested direction or $FF
; === Variable ===
; Name: PLAYER_DIR
; Type: Variable
; Category: maze-and-actors
; Summary: Current movement direction, with $FF used while stopped.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Current movement direction, with $FF used while stopped.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
PLAYER_DIR    equ $0006         ; active direction or $FF
PLAYER_FACE   equ $0007         ; last active direction, 0..3
PLAYER_STEP   equ $0008         ; 2-pixel steps since last cell centre, 0..3
; === Variable ===
; Name: PLAYER_CELL_X
; Type: Variable
; Category: maze-and-actors
; Summary: Current semantic maze column and following row byte.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Current semantic maze column and following row byte.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
PLAYER_CELL_X equ $0009         ; semantic maze column
PLAYER_CELL_Y equ $000A         ; semantic maze row
; === Variable ===
; Name: PLAYER_FB
; Type: Variable
; Category: maze-and-actors
; Summary: First byte of the active player's sprite rectangle in the virtual framebuffer.
; Deep dive: maze-gates-and-enemy-motion
; Reads: First byte of the active player's sprite rectangle in the virtual framebuffer.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
PLAYER_FB     equ $000B         ; u16 framebuffer pointer at sprite top-left
JOY_DX        equ $000D         ; absolute X displacement from centre
JOY_DY        equ $000E         ; absolute Y displacement from centre
; === Variable ===
; Name: PLAYER_WANT
; Type: Variable
; Category: maze-and-actors
; Summary: Last non-neutral cardinal direction requested by the player.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Last non-neutral cardinal direction requested by the player.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
PLAYER_WANT   equ $000F         ; last non-neutral requested direction
; === Workspace ===
; Name: TEST_X
; Type: Workspace
; Category: maze-and-actors
; Summary: Candidate column, row and direction scratch for movement probes and maze drawing.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Candidate column, row and direction scratch for movement probes and maze drawing.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
TEST_X        equ $0010         ; candidate/draw maze column
TEST_Y        equ $0011         ; candidate/draw maze row
TEST_DIR      equ $0012         ; direction under collision test
; === Variable ===
; Name: GATE_ID
; Type: Variable
; Category: maze-and-actors
; Summary: Current gate index and pivot coordinates used by probes and the compositor.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Current gate index and pivot coordinates used by probes and the compositor.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
GATE_ID       equ $0013         ; active gate index
GATE_X        equ $0014         ; active gate pivot column
GATE_Y        equ $0015         ; active gate pivot row
DRAW_COUNT    equ $0016         ; gate redraw loop counter
DRAW_TILE     equ $0017         ; tile ID for draw_cell_tile
PLAYER_MANUAL equ $0018         ; nonzero after first directional input
; === Variable ===
; Name: PRES_MODE
; Type: Variable
; Category: screen-flow
; Summary: Presentation dispatcher mode that selects gameplay, demo or presentation ownership.
; Deep dive: screen-flow-and-intermissions
; Reads: Presentation dispatcher mode that selects gameplay, demo or presentation ownership.
; Writes: Presentation control or entry handling owns changes to this field.
; Side effects: None
; Invariants: Presentation control or entry handling owns changes to this field.
; === End ===
PRES_MODE     equ $00A5         ; presentation dispatcher mode
MODE_DEMO     equ 4              ; autonomous demo owns joystick direction
; @audit {"id":"menu-difficulty","kind":"scratch","symbol":"MENU_DIFFICULTY","reference_modules":["resident-runtime","highscore-helper"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Options difficulty selection","initialization":"Cold boot clears to Arcade","lifetime":"Boot session, including stage changes and new games","clobbers":"Options Left or Right toggles Arcade (0) and Easy (1)."}
; === Variable ===
; Name: MENU_DIFFICULTY
; Type: Variable
; Category: maze-and-actors
; Summary: Session option selecting Arcade or Easy behaviour.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Session option selecting Arcade or Easy behaviour.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
MENU_DIFFICULTY equ $029B
; @audit {"id":"menu-bonus-life","kind":"scratch","symbol":"MENU_BONUS_LIFE","reference_modules":["resident-runtime","highscore-helper"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Options bonus-life selection","initialization":"Cold boot clears to Off","lifetime":"Boot session, including stage changes and new games","clobbers":"Options Left and Right step between Off (0) and 10000 through 50000 (1 through 5)."}
; === Variable ===
; Name: MENU_BONUS_LIFE
; Type: Variable
; Category: score-and-turns
; Summary: Session option selecting Off or a repeating 10,000-point increment.
; Deep dive: scores-turns-and-pause
; Reads: Session option selecting Off or a repeating 10,000-point increment.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
MENU_BONUS_LIFE equ $02D5
; @audit {"id":"menu-direction-repeat","kind":"scratch","symbol":"MENU_REPEAT_DIR","width":3,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"resident menu direction repeat","initialization":"Startup clears the direction byte; arming a direction writes its countdown and interval step.","lifetime":"The direction is cleared on screen changes, capture, release and directional chords. Countdown and interval step are live only for a nonzero direction.","clobbers":"Resident repeat owns the three bytes; presentation start_screen also clears the direction.","reference_modules":["resident-runtime","presentation-runtime","two-player-runtime"]}
; === Workspace ===
; Name: MENU_REPEAT_DIR
; Type: Workspace
; Category: input
; Summary: Direction, countdown and repeat interval scratch for held menu input.
; Deep dive: screen-flow-and-intermissions
; Reads: Direction, countdown and repeat interval scratch for held menu input.
; Writes: Foreground input code owns the main sample and scratch writes.
; Side effects: None
; Invariants: Foreground input code owns the main sample and scratch writes.
; === End ===
MENU_REPEAT_DIR equ $02D6
MENU_HELD equ $DF
MENU_EVENT equ $D0
KB_STATE equ $0298
; === Variable ===
; Name: GATE_ANIM_ID
; Type: Variable
; Category: maze-and-actors
; Summary: Gate index plus one while a diagonal transition is pending, and an adjacent style byte.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Gate index plus one while a diagonal transition is pending, and an adjacent style byte.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
GATE_ANIM_ID  equ $0019         ; rotating gate ID+1; zero when idle
GATE_ANIM_STYLE equ $001A       ; 0=slash, 1=backslash
; === Workspace ===
; Name: BLIT_ROWS
; Type: Workspace
; Category: maze-and-actors
; Summary: Remaining row count and adjacent packed-byte width for transparent blending.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Remaining row count and adjacent packed-byte width for transparent blending.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
BLIT_ROWS     equ $001B         ; transparent-blit row counter
BLIT_WIDTH    equ $001C         ; transparent-blit bytes per row
; === Variable ===
; Name: SCORE_BCD
; Type: Variable
; Category: score-and-turns
; Summary: Six active-player score digits in three packed binary-coded decimal (BCD) bytes.
; Deep dive: scores-turns-and-pause
; Reads: Six active-player score digits in three packed binary-coded decimal (BCD) bytes.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
SCORE_BCD     equ $001D         ; packed BCD score, six digits
; === Variable ===
; Name: HIGH_BCD
; Type: Variable
; Category: score-and-turns
; Summary: Six session-high score digits in three packed BCD bytes.
; Deep dive: scores-turns-and-pause
; Reads: Six session-high score digits in three packed BCD bytes.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
HIGH_BCD      equ $0020         ; packed BCD session high score
PRES_HS_READY equ $00E7
; === Variable ===
; Name: PRES_SCREEN
; Type: Variable
; Category: screen-flow
; Summary: Current authored screen identifier read by shared HUD and presentation code.
; Deep dive: screen-flow-and-intermissions
; Reads: Current authored screen identifier read by shared HUD and presentation code.
; Writes: Presentation control or entry handling owns changes to this field.
; Side effects: None
; Invariants: Presentation control or entry handling owns changes to this field.
; === End ===
PRES_SCREEN equ $00A6
; === Variable ===
; Name: PRES_INTERMISSION
; Type: Variable
; Category: screen-flow
; Summary: Pending intermission reason, zero for none or a SPECIAL/EXTRA selector.
; Deep dive: screen-flow-and-intermissions
; Reads: Pending intermission reason, zero for none or a SPECIAL/EXTRA selector.
; Writes: Presentation control or entry handling owns changes to this field.
; Side effects: None
; Invariants: Presentation control or entry handling owns changes to this field.
; === End ===
PRES_INTERMISSION equ $00A8     ; 0=none, 1=EXTRA, 2=SPECIAL (FEAT-011)
PRES_TMP_H equ $00C2
PRES_HIGHSCORE_BASE equ $AF84
; FEAT-013 shared snapshot; boot streams have retired before initialization.
; @audit {"id":"hud-shared-snapshot","kind":"scratch","symbol":"HUD_SHARED_BASE","width":30,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"resident HUD provider","lifetime":"Gameplay values are refreshed before their selected BACK draw; TOP persists from boot seed through committed ranking changes; flash phase and owner pens are live through the entry handoff.","initialization":"hud_snapshot_init after boot-stream retirement; hud_snapshot_capture_player sets HUD_PLAYER_VALID after all active-player bytes are copied; init_game_state and entry completion reset flash state","clobbers":"The provider exclusively owns $02A0-$02BD; The inactive record retains its most recently captured HUD values.","aliases":["HUD_ENTRY_SCORE_PHASE","HUD_ENTRY_SCORE_PENS"],"reference_modules":["resident-runtime","hud-word-helper","two-player-runtime"]}
; @audit {"id":"audio-active-page","kind":"scratch","symbol":"AUDIO_ACTIVE_PAGE","width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio foreground mapping","lifetime":"Initialized before resident audio can run.","initialization":"Cartridge bootstrap, disk sound detection, or direct resident entry","clobbers":"Retains the boot-selected audio page.","reference_modules":["resident-runtime","two-player-runtime"]}
; @audit {"id":"disk-sound-inventory","kind":"scratch","symbol":"DISK_BUILD_FLAG","width":16,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Disk boot sound inventory","lifetime":"Retained after boot; the inventory fields are defined when the flag is $5A.","initialization":"Disk loader publishes the inventory after final DSKCON read; cartridge bootstrap clears the flag.","clobbers":"The foreground leaves this block intact.","reference_modules":["resident-runtime","two-player-runtime"]}
; === Workspace ===
; Name: HUD_SHARED_BASE
; Type: Workspace
; Category: score-and-turns
; Summary: Thirty-byte shared HUD snapshot containing both players, committed TOP and entry flash state.
; Deep dive: scores-turns-and-pause
; Reads: Thirty-byte shared HUD snapshot containing both players, committed TOP and entry flash state.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
HUD_SHARED_BASE equ $02A0
HUD_P1_SCORE equ HUD_SHARED_BASE
HUD_P1_STAGE equ HUD_SHARED_BASE+3
HUD_P1_LIVES equ HUD_SHARED_BASE+4
HUD_P1_MULTIPLIER equ HUD_SHARED_BASE+5
HUD_P1_SPECIAL_BITS equ HUD_SHARED_BASE+6
HUD_P1_EXTRA_BITS equ HUD_SHARED_BASE+7
HUD_P2_SCORE equ HUD_SHARED_BASE+8
HUD_P2_STAGE equ HUD_SHARED_BASE+11
HUD_P2_LIVES equ HUD_SHARED_BASE+12
HUD_P2_MULTIPLIER equ HUD_SHARED_BASE+13
HUD_P2_SPECIAL_BITS equ HUD_SHARED_BASE+14
HUD_P2_EXTRA_BITS equ HUD_SHARED_BASE+15
HUD_TOP_SCORE equ HUD_SHARED_BASE+16
HUD_TOP_NAME equ HUD_SHARED_BASE+19
HUD_PLAYER_VALID equ HUD_SHARED_BASE+26
; Entry-only display state in the reserved tail of the HUD snapshot.
; Phase 0..29 counts publications; 30 holds green through control handoff.
; The two pen bytes describe the last entry paint for owners A and B.
; === Variable ===
; Name: HUD_ENTRY_SCORE_PHASE
; Type: Variable
; Category: score-and-turns
; Summary: Entry flash publication phase, saturating at thirty for green during handoff.
; Deep dive: scores-turns-and-pause
; Reads: Entry flash publication phase, saturating at thirty for green during handoff.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
HUD_ENTRY_SCORE_PHASE equ HUD_SHARED_BASE+27
; === Variable ===
; Name: HUD_ENTRY_SCORE_PENS
; Type: Variable
; Category: score-and-turns
; Summary: Two bytes recording the most recent entry score pen on owners A and B.
; Deep dive: scores-turns-and-pause
; Reads: Two bytes recording the most recent entry score pen on owners A and B.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
HUD_ENTRY_SCORE_PENS equ HUD_SHARED_BASE+28
; === Variable ===
; Name: LIVES
; Type: Variable
; Category: score-and-turns
; Summary: Reserve lives available in addition to the currently active life.
; Deep dive: scores-turns-and-pause
; Reads: Reserve lives available in addition to the currently active life.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
LIVES         equ $0023         ; reserve lives after the active player enters
MAX_RESERVE_LIVES equ 12        ; active life is additional to these HUD markers
; === Variable ===
; Name: STAGE
; Type: Variable
; Category: maze-and-actors
; Summary: One-based current stage, capped by the byte-sized stage domain.
; Deep dive: maze-gates-and-enemy-motion
; Reads: One-based current stage, capped by the byte-sized stage domain.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
STAGE         equ $0024         ; current stage, 1..255
; === Variable ===
; Name: DOTS_LEFT
; Type: Variable
; Category: maze-and-actors
; Summary: Number of unconsumed flowers in the current maze.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Number of unconsumed flowers in the current maze.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
DOTS_LEFT     equ $0025         ; remaining flowers in this stage
; === Variable ===
; Name: STAGE_PENDING
; Type: Variable
; Category: maze-and-actors
; Summary: Stage-completion latch consumed by the next eligible transition.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Stage-completion latch consumed by the next eligible transition.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
STAGE_PENDING equ $0026         ; nonzero requests a stage transition
; === Workspace ===
; Name: HUD_X
; Type: Workspace
; Category: maze-and-actors
; Summary: Base of the resident HUD position, colour and painter scratch block.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Base of the resident HUD position, colour and painter scratch block.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
HUD_X         equ $0027         ; HUD tile column scratch
HUD_Y         equ $0028         ; HUD tile row scratch
HUD_COLOR     equ $0029         ; palette index for digit rendering
HUD_BYTE      equ $002A         ; packed BCD / mask scratch
HUD_COUNT     equ $002B         ; byte/row loop scratch
HUD_WIDTH     equ $002C         ; packed-byte loop scratch
HUD_BCD_BYTE  equ $002D         ; preserved BCD byte during digit blits
HUD_BCD_COUNT equ $002E         ; packed BCD byte loop
; === Variable ===
; Name: BONUS_COLOR
; Type: Variable
; Category: maze-and-actors
; Summary: Current shared colour pen for bonus objects.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Current shared colour pen for bonus objects.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
BONUS_COLOR   equ $002F         ; global bonus colour, palette index
; === Variable ===
; Name: BONUS_TIMER
; Type: Variable
; Category: maze-and-actors
; Summary: Big-endian countdown until the next scheduled bonus colour change.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Big-endian countdown until the next scheduled bonus colour change.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
BONUS_TIMER   equ $0030         ; u16 frames remaining in current colour
; === Variable ===
; Name: ENTITY_COUNT
; Type: Variable
; Category: maze-and-actors
; Summary: Number of active stage entity records.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Number of active stage entity records.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
ENTITY_COUNT  equ $0032         ; active entity-table record count
BONUS_LEFT    equ $0033         ; uncollected hearts and letters
; === Variable ===
; Name: RNG_STATE
; Type: Variable
; Category: maze-and-actors
; Summary: Nonzero 16-bit feedback register for randomized stage placement.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Nonzero 16-bit feedback register for randomized stage placement.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
RNG_STATE     equ $0034         ; u16 placement LFSR
RNG_ENTROPY   equ $BFFE         ; untouched game-state RAM sampled at cold start
; === Workspace ===
; Name: ENTITY_X
; Type: Workspace
; Category: maze-and-actors
; Summary: Base of shared entity coordinate, type and mask-index scratch.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Base of shared entity coordinate, type and mask-index scratch.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
ENTITY_X      equ $0036         ; entity/draw scratch
ENTITY_Y      equ $0037
ENTITY_TYPE   equ $0038
ENTITY_VARIANT equ $0039
; === Variable ===
; Name: DEATH_TIMER
; Type: Variable
; Category: maze-and-actors
; Summary: Death phase age, also used for entry wait or offscreen padding.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Death phase age, also used for entry wait or offscreen padding.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
DEATH_TIMER   equ $003A         ; death age plus initial-entry wait/padding sentinel
; === Variable ===
; Name: MULTIPLIER
; Type: Variable
; Category: score-and-turns
; Summary: Current score multiplier, one of 1, 2, 3 or 5.
; Deep dive: scores-turns-and-pause
; Reads: Current score multiplier, one of 1, 2, 3 or 5.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
MULTIPLIER    equ $003B         ; score multiplier: 1,2,3,5
; === Variable ===
; Name: SPECIAL_BITS
; Type: Variable
; Category: score-and-turns
; Summary: Bitset of collected letters by SPECIAL HUD position.
; Deep dive: scores-turns-and-pause
; Reads: Bitset of collected letters by SPECIAL HUD position.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
SPECIAL_BITS equ $003C         ; collected SPECIAL letters, bit per HUD position
; === Variable ===
; Name: EXTRA_BITS
; Type: Variable
; Category: score-and-turns
; Summary: Bitset of collected letters by EXTRA HUD position.
; Deep dive: scores-turns-and-pause
; Reads: Bitset of collected letters by EXTRA HUD position.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
EXTRA_BITS   equ $003D         ; collected EXTRA letters, bit per HUD position
ENTITY_PTR   equ $003E         ; u16 current entity record pointer
; === Workspace ===
; Name: OBJ_SOURCE
; Type: Workspace
; Category: maze-and-actors
; Summary: Base of object-mask expansion and sparse operation scratch.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Base of object-mask expansion and sparse operation scratch.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
OBJ_SOURCE   equ $0040         ; u16 object-mask source pointer
OBJ_ROWS     equ $0042
OBJ_BYTES    equ $0043
OBJ_VALUE    equ $0044
OBJ_INDEX    equ $0045
OBJ_PRIMARY  equ $0046
OBJ_ACCENT   equ $0047
ENTITY_WORK  equ $0048         ; entity placement / loop scratch
ENTITY_TOTAL equ $0049         ; total records allocated this stage
; === Variable ===
; Name: BOX_TIMER
; Type: Variable
; Category: maze-and-actors
; Summary: Countdown to the next box in the perimeter release circuit.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Countdown to the next box in the perimeter release circuit.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
BOX_TIMER    equ $004A         ; frames until next perimeter-box update
; === Variable ===
; Name: BOX_INDEX
; Type: Variable
; Category: maze-and-actors
; Summary: Current perimeter box, ordered clockwise from the authored top start.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Current perimeter box, ordered clockwise from the authored top start.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
BOX_INDEX    equ $004B         ; clockwise perimeter position, 0..91
BOX_PHASE    equ $004C         ; 0=White-to-Green, 1=Green-to-White
; === Variable ===
; Name: DEATH_STATE
; Type: Variable
; Category: maze-and-actors
; Summary: Live/death pose state, including the terminal game-over state.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Live/death pose state, including the terminal game-over state.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
DEATH_STATE  equ $004D         ; 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over
DEATH_FRAME  equ $004E         ; selected curated death frame
PLAYER_ANIM  equ $004F         ; walk animation phase 0,1,2,3
PLAYER_ANIM_TIMER equ $0050    ; Vbord countdown to next player frame
; === Variable ===
; Name: PICKUP_TIMER
; Type: Variable
; Category: maze-and-actors
; Summary: Remaining duration of the score popup, with adjacent frozen frame and multiplier.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Remaining duration of the score popup, with adjacent frozen frame and multiplier.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
PICKUP_TIMER equ $0051         ; score-sprite hold; zero when inactive
PICKUP_FRAME equ $0052         ; 0=100, 1=300, 2=800
PICKUP_MULTIPLIER equ $0053    ; multiplier in force before this pickup
ENEMY_ANIM   equ $0054         ; first den enemy animation phase
ENEMY_TIMER  equ $0055         ; Vbord countdown to next enemy frame
; === Variable ===
; Name: TURN_SNAP
; Type: Variable
; Category: maze-and-actors
; Summary: Remaining diagonal correction steps and adjacent original direction.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Remaining diagonal correction steps and adjacent original direction.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
TURN_SNAP    equ $0056         ; diagonal late-turn updates remaining, 0..3
TURN_OLD     equ $0057         ; direction being corrected during late turn
; === Variable ===
; Name: ENEMY_ACTIVE
; Type: Variable
; Category: maze-and-actors
; Summary: Current active enemy count, reduced when skulls kill roaming enemies.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Current active enemy count, reduced when skulls kill roaming enemies.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
ENEMY_ACTIVE equ $0058         ; active enemy count, reduced by skull deaths
ENEMY_RELEASED equ $0059       ; total timer releases this stage
VEG_STATE    equ $005A         ; 0=dormant enemy, 1=vegetable, 2=collected
FREEZE_TIMER equ $005B         ; u16 enemy freeze countdown
; === Variable ===
; Name: ENEMY_WORK
; Type: Variable
; Category: maze-and-actors
; Summary: Foreground enemy iteration count and adjacent record pointer.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Foreground enemy iteration count and adjacent record pointer.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
ENEMY_WORK   equ $005D         ; banked enemy loop scratch
ENEMY_PTR    equ $005E         ; u16 banked enemy record pointer
ENEMY_CANDIDATE equ $007C      ; banked enemy direction probe
ENEMY_REVERSE equ $007D        ; banked enemy forbidden first choice
ENEMY_NEST_DIRTY equ $0060
ENEMY_MOVE   equ $0061
ENEMY_DEATH_LATCH equ $0062    ; 0=alive, 1=reset pending, 2=reset published
; === Variable ===
; Name: OBJ_CACHE_BASE
; Type: Variable
; Category: maze-and-actors
; Summary: Address of the current entity's 128-byte sparse cache slot.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Address of the current entity's 128-byte sparse cache slot.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
OBJ_CACHE_BASE equ $0063       ; u16 beginning of this entity's 128-byte record
; === Variable ===
; Name: PLAYER_OLD_FB
; Type: Variable
; Category: framebuffer
; Summary: Framebuffer origin associated with the selected owner's player save-under.
; Deep dive: framebuffer-publication
; Reads: Framebuffer origin associated with the selected owner's player save-under.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
PLAYER_OLD_FB equ $0067        ; framebuffer pointer owned by PLAYER_BG_PTR
PLAYER_ERASED equ $0069        ; nonzero after old player background is exposed
; === Variable ===
; Name: PLAYER_BG_VALID
; Type: Variable
; Category: framebuffer
; Summary: Whether the selected owner contains a restorable player background.
; Deep dive: framebuffer-publication
; Reads: Whether the selected owner contains a restorable player background.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
PLAYER_BG_VALID equ $006A      ; PLAYER_BG_PTR contains restorable pixels
PLAYER_COPY_ROWS equ $006E      ; save-under copy loop scratch
PLAYER_TICK_PENDING equ $006B  ; nonzero when next Vbord must update/render player
OBJ_CACHE_CURSOR equ $006C     ; u16 destination immediately after last cached op
; === Variable ===
; Name: GATE_COMPOSE_MODE
; Type: Variable
; Category: maze-and-actors
; Summary: Selects diagonal intermediate or settled gate composition.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Selects diagonal intermediate or settled gate composition.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
GATE_COMPOSE_MODE equ $006F    ; 0=diagonal intermediate, 1=final gate state
; === Variable ===
; Name: GATE_START_X
; Type: Variable
; Category: maze-and-actors
; Summary: Base of the inclusive gate/entity redraw bounds.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Base of the inclusive gate/entity redraw bounds.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
GATE_START_X   equ $0074       ; gate/entity redraw union, inclusive
GATE_START_Y   equ $0075
GATE_END_X     equ $0076
GATE_END_Y     equ $0077
GATE_COPY_COUNT equ $0079     ; shared gate/actor scan scratch
GATE_ENTITY_SLOT equ $0070    ; stage-built gate/entity association scratch
OBJ_CACHE_LUT  equ $0071       ; u16 selected object colour lookup
OBJ_CACHE_REMAIN equ $0073     ; bytes remaining after run-count header
OBJ_CACHE_RUN_LENGTH equ $007A ; u16 current cache run-length byte pointer
GATE_TRANSITION_PAGE equ $39
GATE_TRANSITION_PAYLOAD equ $A8F6
FBM_DAMAGE equ 1
FBM_PENDING_INTENTS equ 160
; === Variable ===
; Name: RENDER_FLAGS
; Type: Variable
; Category: framebuffer
; Summary: Primary and secondary render intent bytes and following intent payloads.
; Deep dive: framebuffer-publication
; Reads: Primary and secondary render intent bytes and following intent payloads.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
RENDER_FLAGS   equ $007F       ; primary per-Vbord render intents
RENDER_FLAGS2  equ $0080       ; secondary per-Vbord render intents
RENDER_BOX_INDEX equ $0081     ; perimeter box snapshot
RENDER_BOX_COLOR equ $0082     ; perimeter colour snapshot
RENDER_LETTER_X equ $0083      ; zero=full selected word, nonzero=changed one-based column
RENDER_LETTER_Y equ $0084
RENDER_LETTER_COLOR equ $0085
ENEMY_OLD_VALID equ $0086      ; saved-background ownership before enemy mutation
ENEMY_RENDER_FLAGS equ $0087   ; bank-3 renderer intents
; === Variable ===
; Name: RENDER_GATE_ID
; Type: Variable
; Category: framebuffer
; Summary: First queued gate index plus one and associated composition mode.
; Deep dive: framebuffer-publication
; Reads: First queued gate index plus one and associated composition mode.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
RENDER_GATE_ID equ $0088       ; first queued gate ID+1
RENDER_GATE_MODE equ $0089     ; first queued gate mode
; === Variable ===
; Name: PLAYER_BG_PTR
; Type: Variable
; Category: framebuffer
; Summary: Selected framebuffer owner's player save-under address.
; Deep dive: framebuffer-publication
; Reads: Selected framebuffer owner's player save-under address.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
PLAYER_BG_PTR equ $00A2        ; selected A/B player save-under buffer
; === Variable ===
; Name: INITIAL_ENTRY_STATE
; Type: Variable
; Category: screen-flow
; Summary: Live automatic entry transition, from marker consumption through maze handoff.
; Deep dive: screen-flow-and-intermissions
; Reads: Live automatic entry transition, from marker consumption through maze handoff.
; Writes: Presentation control or entry handling owns changes to this field.
; Side effects: None
; Invariants: Presentation control or entry handling owns changes to this field.
; === End ===
INITIAL_ENTRY_STATE equ $00A0  ; live-only initial marker/maze-entry state
PLAYER_VISIBLE_ROWS equ $00A1  ; selected owner's saved visible player rows
; Audio-owned published snapshot; resident entry code reads, never writes.
; === Variable ===
; Name: AUDIO_MUSIC_PUBLISHED_BUSY
; Type: Variable
; Category: audio
; Summary: Audio-owned status snapshot used to pace resident entry.
; Deep dive: audio-events-and-backends
; Reads: Audio-owned status snapshot used to pace resident entry.
; Writes: The audio service publishes the value for foreground consumers.
; Side effects: None
; Invariants: The audio service publishes the value for foreground consumers.
; === End ===
AUDIO_MUSIC_PUBLISHED_BUSY equ $02D4
ENTRY_INACTIVE equ 0
ENTRY_WAIT_STAGE equ 1
ENTRY_WALKOUT equ 2
ENTRY_OFFSCREEN equ 3
ENTRY_MAZE_ENTRY equ 4
; === Variable ===
; Name: RENDER_GATE2_ID
; Type: Variable
; Category: framebuffer
; Summary: Optional second queued gate index plus one and its composition mode.
; Deep dive: framebuffer-publication
; Reads: Optional second queued gate index plus one and its composition mode.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
RENDER_GATE2_ID equ $008A      ; optional second gate ID+1
RENDER_GATE2_MODE equ $008B
RENDER_GATE_STYLE equ $008D
RENDER_GATE2_STYLE equ $008E
; === Variable ===
; Name: FB_FRONT_ID
; Type: Variable
; Category: framebuffer
; Summary: Owner currently selected for display by the vertical-border IRQ.
; Deep dive: framebuffer-publication
; Reads: Owner currently selected for display by the vertical-border IRQ.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
FB_FRONT_ID    equ $008F       ; 0=A ($30-$33), 1=B ($2C-$2F)
; === Variable ===
; Name: FB_BACK_ID
; Type: Variable
; Category: framebuffer
; Summary: Owner currently selected for foreground composition.
; Deep dive: framebuffer-publication
; Reads: Owner currently selected for foreground composition.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
FB_BACK_ID     equ $0090
; === Variable ===
; Name: FB_RENDER_PENDING
; Type: Variable
; Category: framebuffer
; Summary: Complete BACK image waiting for publication by the vertical-border IRQ.
; Deep dive: framebuffer-publication
; Reads: Complete BACK image waiting for publication by the vertical-border IRQ.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
FB_RENDER_PENDING equ $0091
; === Variable ===
; Name: FB_COMMIT_SEQ
; Type: Variable
; Category: framebuffer
; Summary: Big-endian count of successful framebuffer publications.
; Deep dive: framebuffer-publication
; Reads: Big-endian count of successful framebuffer publications.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
FB_COMMIT_SEQ  equ $0092       ; u16 successful Vbord commits
; === Variable ===
; Name: FB_SIM_SEQ
; Type: Variable
; Category: framebuffer
; Summary: Big-endian logical epoch count committed with published frames.
; Deep dive: framebuffer-publication
; Reads: Big-endian logical epoch count committed with published frames.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
FB_SIM_SEQ     equ $0094       ; u16 committed logical epochs
FB_MISSED_COMMIT equ $0096     ; u16 Vbords without a ready back image
; === Variable ===
; Name: FB_RENDER_ACTIVE
; Type: Variable
; Category: framebuffer
; Summary: Foreground render transaction is in progress.
; Deep dive: framebuffer-publication
; Reads: Foreground render transaction is in progress.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Owner-specific data follows the selected surface across publication.
; === End ===
FB_RENDER_ACTIVE equ $0098
FB_WRITE_FRONT_FAULT equ $0099
FB_INIT_STATE  equ $009A       ; nonzero after cold A/B convergence
ENEMY_CAPTURE_DIRTY equ $009B  ; $FF all actors, otherwise per-slot bits
; Reserved page-$34 game-state byte after ENEMY_BG_RING ($A898-$A89B) and
; before the framebuffer ledgers.  This must not alias direct-page RING_BASE.
; === Variable ===
; Name: ENTITY_CACHE_COLOR
; Type: Variable
; Category: maze-and-actors
; Summary: Validity and pen of the shared sparse entity cache values.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Validity and pen of the shared sparse entity cache values.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
ENTITY_CACHE_COLOR equ $A89C   ; 0 invalid; 1..3 means shared caches coherent
; === Variable ===
; Name: PRES_MAGIC
; Type: Variable
; Category: screen-flow
; Summary: Initialization sentinel for the presentation dispatcher.
; Deep dive: screen-flow-and-intermissions
; Reads: Initialization sentinel for the presentation dispatcher.
; Writes: Presentation control or entry handling owns changes to this field.
; Side effects: None
; Invariants: Presentation control or entry handling owns changes to this field.
; === End ===
PRES_MAGIC     equ $00A4       ; presentation state must be cold on cartridge boot
; === Variable ===
; Name: BOOT_FLAG
; Type: Variable
; Category: boot
; Summary: Boot handoff marker indicating the executive mapping and loading IRQ are installed.
; Deep dive: boot-and-bank-mapping
; Reads: Boot handoff marker indicating the executive mapping and loading IRQ are installed.
; Writes: Boot selection is established before resident initialization.
; Side effects: None
; Invariants: Boot selection is established before resident initialization.
; === End ===
BOOT_FLAG    equ $02F0         ; $A5 when GMC bootstrap relocated runtime to RAM
        ifne COMPLETE_PROFILE
        include "gmc_loading.inc"
        endc

DIR_NORTH     equ 0
DIR_EAST      equ 1
DIR_SOUTH     equ 2
DIR_WEST      equ 3
DIR_NONE      equ $FF
PICKUP_HOLD_FRAMES equ 30      ; measured MAME frames 705-734 inclusive

COLOR_RED         equ 1
COLOR_YELLOW      equ 2
COLOR_LIGHT_GREEN equ 8
COLOR_BLUE        equ 3
COLOR_PINK        equ 4
COLOR_GREEN       equ 5
COLOR_WHITE       equ 6
COLOR_GRAY        equ 7

ENTITY_NONE       equ 0
ENTITY_SKULL      equ 1
ENTITY_HEART      equ 2
ENTITY_LETTER     equ 3

OBJECT_SKULL      equ 0
OBJECT_HEART      equ 1
OBJECT_A          equ 2
OBJECT_C          equ 3
OBJECT_E          equ 4
OBJECT_I          equ 5
OBJECT_L          equ 6
OBJECT_P          equ 7
OBJECT_R          equ 8
OBJECT_S          equ 9
OBJECT_T          equ 10
OBJECT_X          equ 11

;------------------------------------------------------------------------------
; Hardware
;------------------------------------------------------------------------------
PIA1_DA    equ  $FF00
PIA1_CRA   equ  $FF01
PIA1_DB    equ  $FF02
PIA1_CRB   equ  $FF03
PIA2_DA    equ  $FF20
PIA2_CRA   equ  $FF21
PIA2_DB    equ  $FF22
PIA2_CRB   equ  $FF23

GIME_INIT0 equ  $FF90
GIME_IRQEN equ  $FF92
GIME_VMODE equ  $FF98
GIME_VRES  equ  $FF99
GIME_BORDER equ $FF9A
GIME_VOFF1 equ  $FF9D           ; addr bits Y18..Y11
GIME_VOFF0 equ  $FF9E           ; addr bits Y10..Y3
PAR_EXEC   equ  $FFA0           ; PAR0 of executive set ($FFA0..$FFA7)
PAL_BASE   equ  $FFB0

SAM_FAST   equ  $FFD9
SAM_ROMRAM equ  $FFDE

JT_IRQ     equ  $FEF7

;------------------------------------------------------------------------------
; Memory map (post-Phase-2.3 with MMU on)
;------------------------------------------------------------------------------
FB_VIRT    equ  $2000           ; virtual base of framebuffer (PAR1)
FB_END     equ  $9800           ; one past last FB byte (192 rows × 160 B)
FB_PHYS    equ  $30             ; physical page 0 of FB
; === Workspace ===
; Name: MAZE_STATE
; Type: Workspace
; Category: maze-and-actors
; Summary: Writable row-major copy of the 24-by-24 maze-cell map.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Writable row-major copy of the 24-by-24 maze-cell map.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
MAZE_STATE equ  $A000           ; writable 576-byte maze-cell copy (PAR5)
; === Workspace ===
; Name: GATE_STATE
; Type: Workspace
; Category: maze-and-actors
; Summary: Writable orientation byte for each authored maze gate.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Writable orientation byte for each authored maze gate.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
GATE_STATE equ  $A240           ; rotation state N/W/S/E; parity selects H/V bar
; @audit {"id":"enemy-pursuit","kind":"scratch","symbol":"AI_FLOW_FIELD","aliases":["AI_BFS_QUEUE","AI_BFS_HEAD","AI_BFS_TAIL","AI_CHASE_TIMER","AI_SEC_TICK","AI_RR_INDEX"],"width":169,"mapping":"physical-page-34","phases":["foreground"],"owner":"Resident Arcade enemy pursuit","initialization":"reset_enemy_state clears chase clocks and initializes all 121 cells to unvisited","lifetime":"One enemy lifecycle; low flow nibble remains readable during each sweep","clobbers":"Pursuit scheduler updates flow nibbles, bounded queue and chase clocks; gate rotation abandons the in-flight queue."}
; === Workspace ===
; Name: AI_FLOW_FIELD
; Type: Workspace
; Category: maze-and-actors
; Summary: Arcade chase workspace with published/work flow nibbles, bounded queue and chase clocks.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Arcade chase workspace with published/work flow nibbles, bounded queue and chase clocks.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
AI_FLOW_FIELD equ $A254
AI_FLOW_NODES equ 121
AI_NODES_PER_TICK equ 12
AI_QUEUE_CAP  equ 40
AI_BFS_QUEUE  equ AI_FLOW_FIELD+AI_FLOW_NODES
AI_BFS_HEAD   equ AI_BFS_QUEUE+AI_QUEUE_CAP
AI_BFS_TAIL   equ AI_BFS_HEAD+1
AI_CHASE_TIMER equ AI_BFS_TAIL+1 ; four slot-indexed seconds
AI_SEC_TICK   equ AI_CHASE_TIMER+4
AI_RR_INDEX   equ AI_SEC_TICK+1
; @audit {"id":"next-bonus-bcd","kind":"scratch","symbol":"NEXT_BONUS_BCD","width":1,"mapping":"physical-page-34","phases":["foreground"],"owner":"Repeating score bonus lives","initialization":"init_game_state copies MENU_BONUS_LIFE","lifetime":"One game, including stage changes and intermissions","clobbers":"Score bonus processing advances the packed BCD threshold in units of 10000; zero disables further awards."}
; === Variable ===
; Name: NEXT_BONUS_BCD
; Type: Variable
; Category: score-and-turns
; Summary: Next repeating bonus-life threshold in packed BCD units of 10,000.
; Deep dive: scores-turns-and-pause
; Reads: Next repeating bonus-life threshold in packed BCD units of 10,000.
; Writes: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; Side effects: None
; Invariants: The resident lifecycle or HUD provider controls the lifetime of these bytes.
; === End ===
NEXT_BONUS_BCD equ $A2FE
; === Workspace ===
; Name: PLAYER_BG
; Type: Workspace
; Category: framebuffer
; Summary: Compact 128-byte save-under selected initially for the player sprite.
; Deep dive: framebuffer-publication
; Reads: Compact 128-byte save-under selected initially for the player sprite.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
PLAYER_BG  equ  $A300           ; 128-byte saved background under player
; === Workspace ===
; Name: ENTITY_TABLE
; Type: Workspace
; Category: maze-and-actors
; Summary: Twelve stage entity records of four bytes each, ordered x, y, type, mask index.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Twelve stage entity records of four bytes each, ordered x, y, type, mask index.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
ENTITY_TABLE equ $A380          ; twelve x/y/type/variant records
; === Workspace ===
; Name: ENTITY_GATE_CACHE
; Type: Workspace
; Category: maze-and-actors
; Summary: Twelve fixed 128-byte slots for sparse entity framebuffer operations.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Twelve fixed 128-byte slots for sparse entity framebuffer operations.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
ENTITY_GATE_CACHE equ $B000     ; twelve 16x16 static overlays, 128 bytes each
; === Workspace ===
; Name: GATE_ENTITY_LISTS
; Type: Workspace
; Category: maze-and-actors
; Summary: Per-gate bounds, intersecting count and precomputed entity/cache/framebuffer pointers.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Per-gate bounds, intersecting count and precomputed entity/cache/framebuffer pointers.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
GATE_ENTITY_LISTS equ $B600     ; 20 x 77-byte gate/entity replay records, ends $BC03
GATE_ENTITY_RECORD_SIZE equ 77  ; bounds/count + twelve {entity, cache, framebuffer} pointers
ENEMY_FB    equ $57EC          ; top-left at lower nest cell (12,12)
; === Workspace ===
; Name: ENEMY_TABLE
; Type: Workspace
; Category: maze-and-actors
; Summary: Four eight-byte active enemy records.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Four eight-byte active enemy records.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
ENEMY_TABLE equ $A470          ; four 8-byte active enemy records
; === Workspace ===
; Name: ENEMY_ZONE_BG
; Type: Workspace
; Category: maze-and-actors
; Summary: Compact clean 16-by-32 nest background used by the enemy compositor.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Compact clean 16-by-32 nest background used by the enemy compositor.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
ENEMY_ZONE_BG equ $A490        ; 256-byte clean 16-by-32 nest background
; === Workspace ===
; Name: ENEMY_ZONE_STAGE
; Type: Workspace
; Category: maze-and-actors
; Summary: Compact nest composition work surface shared with the enemy renderer.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Compact nest composition work surface shared with the enemy renderer.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Foreground game-state routines write these bytes at the owning phase.
; === End ===
ENEMY_ZONE_STAGE equ $1800     ; shared compact nest composition stage
; Immutable object colour/mask LUTs are resident in the bank-3 runtime tail
; at fixed low-RAM addresses, below ACTOR_STAGE. The enemy module has a
; build-verified 4-KiB bound and exact-address guard for this 80-byte block.
; === Table ===
; Name: object_mask_lut
; Type: Table
; Category: asset-rendering
; Summary: Fixed low-RAM mask lookup used by resident object rendering.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_entity_object and cache_entity_overlay
; Writes: None
; Side effects: None
; Invariants: Fixed low-RAM mask lookup used by resident object rendering.
; === End ===
object_mask_lut equ $17A0
; === Table ===
; Name: object_red_lut
; Type: Table
; Category: asset-rendering
; Summary: Fixed low-RAM red lookup used by resident object rendering.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_entity_object and cache_entity_overlay
; Writes: None
; Side effects: None
; Invariants: Fixed low-RAM red lookup used by resident object rendering.
; === End ===
object_red_lut equ $17B0
; === Table ===
; Name: object_yellow_lut
; Type: Table
; Category: asset-rendering
; Summary: Fixed low-RAM yellow lookup used by resident object rendering.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_entity_object and cache_entity_overlay
; Writes: None
; Side effects: None
; Invariants: Fixed low-RAM yellow lookup used by resident object rendering.
; === End ===
object_yellow_lut equ $17C0
; === Table ===
; Name: object_blue_lut
; Type: Table
; Category: asset-rendering
; Summary: Fixed low-RAM blue lookup used by resident object rendering.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_entity_object and cache_entity_overlay
; Writes: None
; Side effects: None
; Invariants: Fixed low-RAM blue lookup used by resident object rendering.
; === End ===
object_blue_lut equ $17D0
; === Table ===
; Name: object_skull_lut
; Type: Table
; Category: asset-rendering
; Summary: Fixed low-RAM skull lookup used by resident object rendering.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_entity_object and cache_entity_overlay
; Writes: None
; Side effects: None
; Invariants: Fixed low-RAM skull lookup used by resident object rendering.
; === End ===
object_skull_lut equ $17E0
ENEMY_OLD_FB equ $A890
ENEMY_NORMAL_CURSOR equ $A89D
ENEMY_PENDING_TYPE equ $A89E
ENEMY_CACHE_TYPE equ $A89F
; === Workspace ===
; Name: ENEMY_BG_RING
; Type: Workspace
; Category: maze-and-actors
; Summary: Enemy background capture ring metadata in game-state RAM.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Enemy background capture ring metadata in game-state RAM.
; Writes: Foreground game-state routines write these bytes at the owning phase.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
ENEMY_BG_RING equ $A898
; === Workspace ===
; Name: FB_META_A
; Type: Workspace
; Category: framebuffer
; Summary: Owner A ledger for pending framebuffer intents and save-under validity.
; Deep dive: framebuffer-publication
; Reads: Owner A ledger for pending framebuffer intents and save-under validity.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
FB_META_A   equ $A900          ; A framebuffer ownership ledger
; === Workspace ===
; Name: FB_META_B
; Type: Workspace
; Category: framebuffer
; Summary: Owner B ledger for pending framebuffer intents and save-under validity.
; Deep dive: framebuffer-publication
; Reads: Owner B ledger for pending framebuffer intents and save-under validity.
; Writes: Owner-specific data follows the selected surface across publication.
; Side effects: None
; Invariants: Page $34 must be mapped at the game-state window for this access.
; === End ===
FB_META_B   equ $AA00          ; B framebuffer ownership ledger
FBM_PLAYER_VALID equ 2
FBM_PLAYER_RESERVED equ 3
FBM_ANGEL_COL9_VALID equ 178    ; nonzero when active owner holds Angel 9th-col backup
FBM_ANGEL_COL9_BG equ 179       ; 16-byte backup for rows 0..15 of PLAYER_FB+8
; @audit {"id":"death-sparse-index","kind":"index","symbol":"DEATH_SPARSE_INDEX","requires_symbol":"DEATH_SPARSE_INDEX","producer":"death-sparse","domain":"Death frames 0..12 (16x16 right-aligned 1 px) and 13 (Angel 18x16 right-aligned 1 px)","encoding":"Fourteen 2-byte big-endian page-$39 stream addresses in boot-expanded page-$39 payload; sparse_blit_fb restores PAR5=$34","bounds":[40960,49151],"index_bytes":"DEATH_SPARSE_INDEX_BYTES","index_page":"DEATH_SPARSE_PAGE","stride":2}
        ifne    ADAPTIVE_RENDERING
; === Table ===
; Name: DEATH_SPARSE_INDEX
; Type: Table
; Category: asset-rendering
; Summary: Page-$39 index of fourteen big-endian sparse death-frame stream pointers.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_death_frame
; Writes: None
; Side effects: None
; Invariants: Page-$39 index of fourteen big-endian sparse death-frame stream pointers.
; === End ===
DEATH_SPARSE_INDEX equ $B676
        else
; === Table ===
; Name: DEATH_SPARSE_INDEX
; Type: Table
; Category: asset-rendering
; Summary: Page-$39 index of fourteen big-endian sparse death-frame stream pointers.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_death_frame
; Writes: None
; Side effects: None
; Invariants: Page-$39 index of fourteen big-endian sparse death-frame stream pointers.
; === End ===
DEATH_SPARSE_INDEX equ $AFB6
        endc
DEATH_SPARSE_INDEX_BYTES equ 28
DEATH_SPARSE_PAGE equ $39

ENEMY_MODULE_INIT    equ $0800
ENEMY_MODULE_TICK    equ $0803
ENEMY_MODULE_RELEASE equ $0806
ENEMY_MODULE_COLLECT equ $0809
PLAYER_MODULE_COMPOSE equ $080C
GATE_MODULE_COMPOSE equ $080F
PLAYER_MODULE_DRAW  equ $0812
ENEMY_MODULE_RENDER equ $0815
FB_MODULE_INIT      equ $081B
FB_MODULE_IRQ       equ $081E
PRESENTATION_MODULE_DRAW equ $0821
ENEMY_MODULE_BUILD_CACHE equ $0824
GIME_PAR5           equ $FFA5

RF_PLAYER      equ $01
RF_HUD         equ $02
RF_LIVES       equ $04
RF_ENTITIES    equ $08
RF_BOX         equ $10
RF_DOT         equ $20
RF_STAGE       equ $40
RF_DEATH       equ $80

RF2_POPUP      equ $01
RF2_MULTIPLIER equ $02
RF2_LETTER     equ $04
RF2_PERIM_RESET equ $08
RF2_COLOUR     equ $10        ; replayable primary-only collectible recolour

ERF_INIT       equ $01
ERF_DIRTY      equ $02
ERF_ZONE_ENTITY equ $80        ; transient resident request: overlay entities in nest stage

;==============================================================================
;  Cart ROM
;==============================================================================
; @audit {"id":"two-player-controls","kind":"scratch","symbol":"PLAYER_COUNT","aliases":["ACTIVE_PLAYER","PLAYER_INIT","PLAYER_FINISHED","PLAYER_QUALIFY","PLAYER_NAME","TURN_STATE","TURN_TARGET"],"width":8,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Alternating player session","initialization":"tp_new_session after final bootstrap prepare","lifetime":"From resident startup through return to Attract and subsequent sessions.","clobbers":"Reuse of boot-only $02F4-$02FB after final loading-screen tile write.","reference_modules":["resident-runtime","presentation-runtime","two-player-runtime","hud-word-helper","highscore-runtime","highscore-helper"]}
; @audit {"id":"skull-rule-state","kind":"scratch","symbol":"MENU_SKULL_MODE","width":4,"aliases":["SKULLS_LEFT","SKULL_SAFE_SLOT","SKULL_DROP_PENDING"],"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Options skull rule and active player drop state","lifetime":"Rule persists for the boot session after bootstrap decode retires. Remaining bytes belong to the active stage and turn.","initialization":"Resident startup clears the rule and inventory in one word store. Stage setup grants the quota. Enemy and turn resets clear grace and pending input.","clobbers":"Options changes the rule. Stage setup, the ACTION scanner and the turn controller update active player state.","reference_modules":["resident-runtime","options-runtime","highscore-helper","two-player-runtime","keybinding-runtime"]}
        include "two_player.inc"

        org     $C000

        fcc     "DK"            ; ROM-pack autostart magic; FIRQ -> $C002

;==============================================================================
; entry
;==============================================================================
; === Subroutine ===
; Name: entry
; Type: Subroutine
; Category: boot
; Summary: Establish low RAM, video and interrupt state, then enter the foreground dispatcher.
; Deep dive: boot-and-bank-mapping
; Arguments: ROM autostart at $C002 with either cold boot state or BOOT_FLAG=$A5.
; Returns: Transfers to the foreground loop.
; Clobbers: A, B, X, Y, U, DP, S and CC.
; Reads: BOOT_FLAG, par_table, palette_table, PIA data/status and the state consumed by resident initialization.
; Writes: Executive GIME mappings, video and palette registers, initial framebuffer, boot/session state, direct page, stack and IRQ setup.
; Side effects: Mask interrupts during setup, select the fast clock, and join the foreground loop after unmasking IRQ.
; Invariants: Low RAM contains the resident stack and direct page. The GMC-loaded path retains the installed loading video and IRQ vector.
; Other entry points: None
; === End ===
entry   orcc    #$50            ; mask IRQ + FIRQ
        lds     #$1FFE          ; stack at top of low RAM page

        clra                    ; DP = $00, shared with bank-3 runtime
        tfr     a,dp                    ; Make short direct-page operands resolve in low RAM.

        ; --- Quiet legacy PIA interrupts ---
        clra                            ; Prepare zero for PIA1_CRA.
        sta     PIA1_CRA                ; Program PIA1_CRA from the prepared value.
        sta     PIA1_CRB                ; Program PIA1_CRB from the prepared value.
        sta     PIA2_CRA                ; Program PIA2_CRA from the prepared value.
        sta     PIA2_CRB                ; Program PIA2_CRB from the prepared value.
        lda     PIA1_DA                 ; Fetch PIA keyboard rows or joystick comparator for the next calculation.
        lda     PIA1_DB                 ; Fetch PIA keyboard column select for the next calculation.
        lda     PIA2_DA                 ; Fetch PIA DAC output for the next calculation.
        lda     PIA2_DB                 ; Fetch PIA2_DB for the next calculation.

        ; Disk firmware hands off through $C002 with the executive PARs and
        ; loading IRQ already installed. Keep that MMU state active.
        lda     BOOT_FLAG               ; Fetch $A5 when GMC bootstrap relocated runtime to RAM for the next calculation.
        cmpa    #$A5                    ; Check the working value against #$A5, retaining it for the selected path.
        ifne COMPLETE_PROFILE
        beq     startup_gmc_entry       ; The relocated boot path already owns video and the executive mapping.
        endc
        lda     #%10101000              ; Prepare #%10101000 for GIME MMU and interrupt configuration.
        sta     GIME_INIT0              ; Program GIME MMU and interrupt configuration from the prepared value.
        ifeq COMPLETE_PROFILE
        lda     BOOT_FLAG               ; Fetch $A5 when GMC bootstrap relocated runtime to RAM for the next calculation.
        cmpa    #$A5                    ; Check the working value against #$A5, retaining it for the selected path.
        beq     entry_ram_loaded        ; Zero result from the #$A5 test takes entry_ram_loaded.
        endc
        sta     SAM_ROMRAM       ; plain-cart fallback selects TY=0
entry_ram_loaded

        ; --- Enter runtime from direct ROM or GMC-loaded RAM ---
        ; Direct fallback keeps TY=0. XRoar discards writes to the selected cartridge window,
        ; so the former same-address self-copy never populated phys $3E-$3F.
        ; PAR6=$3E keeps $C000-$DFFF cartridge-backed after MMU enable while
        ; the framebuffer and writable state use ordinary RAM pages below $3C.

; Select the executive register set before writing the eight mappings that the resident address space assumes.
; Named internal control point within the enclosing routine
startup_par_setup_entry
        ; --- Force executive PAR set ($FFA0-$FFA7) to be active ---
        clr     $FF91                   ; Reset GIME task selection to its zero state.
; Named internal control point within the enclosing routine
startup_init1_complete

        ; --- Set up MMU PARs (executive set) ---
        ; PAR0 ($0000) = phys $38   low RAM (DP, stack)
        ; PAR1 ($2000) = phys $30   FB page 0
        ; PAR2 ($4000) = phys $31   FB page 1
        ; PAR3 ($6000) = phys $32   FB page 2
        ; PAR4 ($8000) = phys $33   FB page 3
        ; PAR5 ($A000) = phys $34   game state (Phase 4+)
        ; PAR6 ($C000) = phys $3E   cartridge code (current 8 K window)
        ; PAR7 ($E000) = phys $3F   cartridge/ROM window + IO + jump table
        leax    par_table,pcr           ; Locate par_table without depending on its final assembled address.
; Named internal control point within the enclosing routine
startup_par_table_ready
        ldy     #PAR_EXEC               ; Use #PAR_EXEC as the Y cursor base.
; Named internal control point within the enclosing routine
startup_par_register_base
        ldb     #8                      ; Use 8 as the immediate value for the following calculation.
; Named internal control point within the enclosing routine
startup_par_count_ready
parloop lda     ,x+                     ; Fetch X stream, advancing 1 byte for the next store.
        sta     ,y+                     ; Store the prepared field at the Y stream, advancing 1 byte.
; Named internal control point within the enclosing routine
startup_par_write_complete
        decb                            ; Count the current item against the loop limit in B.
        bne     parloop                 ; Continue until all eight executive page registers are set.
; Named internal control point within the enclosing routine
startup_par_setup_complete

        ; --- Fast clock 1.78 MHz ---
        sta     SAM_FAST                ; Program fast-clock strobe from the prepared value.

; Named internal control point within the enclosing routine
startup_video_setup_entry
        ; --- Set up display (still blanked via CRES=11) ---
        lda     #%10000000      ; BP=1 (graphics)
        sta     GIME_VMODE              ; Program GIME graphics mode from the prepared value.

        lda     #$1F            ; VRES=00 HRES=111 CRES=11 (BLANKED)
        sta     GIME_VRES               ; Program GIME blanking and raster format from the prepared value.

        clr     GIME_BORDER     ; canonical Black outside the active framebuffer

        ; FB at phys $30 → physical address $060000.
        ;   Y18=1, Y17=1, Y16..Y3 = 0
        ;   V1 ($FF9D) = Y18..Y11 = %11000000 = $C0
        ;   V0 ($FF9E) = Y10..Y3  = $00
        lda     #$C0                    ; Prepare #$C0 for display base high bits.
        sta     GIME_VOFF1              ; Program display base high bits from the prepared value.
        clr     GIME_VOFF0              ; Reset display base low bits to its zero state.

        ; --- Init0 — turn on MMU + switch to hi-res. Display still blanked. ---
        ; %01101000 = COCO=0 MMU=1 ACVCIRQ=1 ACVCFIRQ=0 force-$FExx=1 SCS=0 ROMmap=00
; Named internal control point within the enclosing routine
startup_mmu_enable
        lda     #%01101000              ; Prepare #%01101000 for GIME MMU and interrupt configuration.
        sta     GIME_INIT0              ; Program GIME MMU and interrupt configuration from the prepared value.
; Named internal control point within the enclosing routine
startup_mmu_enabled

; --- Load palette (16 entries) ---
        leax    palette_table,pcr       ; Locate palette_table without depending on its final assembled address.
; Named internal control point within the enclosing routine
startup_palette_entry
        ldy     #PAL_BASE               ; Use #PAL_BASE as the Y cursor base.
        ldb     #16                     ; Use 16 as the immediate value for the following calculation.
palloop lda     ,x+                     ; Fetch X stream, advancing 1 byte for the next store.
        sta     ,y+                     ; Store the prepared field at the Y stream, advancing 1 byte.
        decb                            ; Count the current item against the loop limit in B.
        bne     palloop                 ; Continue until all sixteen palette pens are installed.
; Named internal control point within the enclosing routine
startup_palette_complete

        ; --- Clear FB to palette idx 0 (black) ---
        ; 30720 bytes = 15360 STDs.
        ldx     #FB_VIRT                ; Use virtual framebuffer base as the X cursor base.
        ldd     #$0000                  ; Prepare #$0000 for X stream, advancing 2 bytes.
; Keep the display blank until the initial surface and palette are ready.
; Named internal control point within the enclosing routine
startup_clear_entry
clr_fb  std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        cmpx    #FB_END                 ; Check the working value against exclusive framebuffer end, retaining it for the selected path.
        blo     clr_fb                  ; Clear through the last packed framebuffer word.
; Named internal control point within the enclosing routine
startup_clear_complete
        ifne COMPLETE_PROFILE
        clr     BOOT_FLAG       ; plain-cart entry owns the legacy video path
        clr     <$D4            ; PRES_HOLD_STATE
        clr     <BOOT_LOADING_OWNER     ; Reset BOOT_LOADING_OWNER to its zero state.
        endc
        lda     #AUDIO_RUNTIME_PAGE     ; Prepare #AUDIO_RUNTIME_PAGE for AUDIO_ACTIVE_PAGE.
        sta     AUDIO_ACTIVE_PAGE       ; Commit the prepared value to AUDIO_ACTIVE_PAGE.
        ifne COMPLETE_PROFILE
; === Subroutine ===
; Name: startup_gmc_entry
; Type: Subroutine
; Category: boot
; Summary: Join resident initialization with the relocated runtime and loading video already installed.
; Deep dive: boot-and-bank-mapping
; Arguments: Resident code relocated, low RAM ready and BOOT_FLAG=$A5.
; Returns: Transfers to the foreground loop after loading IRQ handoff.
; Clobbers: A, B, X, Y, U and CC.
; Reads: BOOT_FLAG, entropy and sample inputs, authored initial score name, and installed boot state.
; Writes: Boot-session options, HUD and ranking defaults, framebuffer ownership state, frame counters, and BOOT_LOADING_READY.
; Side effects: Signal the loading IRQ that the resident startup is ready.
; Invariants: The boot path has already established the executive mapping. Its loading IRQ remains installed through this handoff.
; Other entry points: None
; === End ===
startup_gmc_entry
        endc

        ; Configure the joystick and seed the gameplay LFSR without creating
        ; gameplay state. The seed survives until the presentation director
        ; enters the first level or demo.
        lbsr    init_joystick           ; Configure the PIA registers for the selected analog or keyboard input build.
        ifne COMPLETE_PROFILE
        clr     PAUSE_FLAG              ; Reset PAUSE_FLAG to its zero state.
        clr     PAUSE_BREAK             ; Reset PAUSE_BREAK to its zero state.
        clr     PAUSE_DISPLAY           ; Reset PAUSE_DISPLAY to its zero state.
        clr     MENU_REPEAT_DIR         ; Reset MENU_REPEAT_DIR to its zero state.
        ldb     #3                      ; Use 3 as the immediate value for the following calculation.
        lbsr    presentation_key_service ; Call the bounded physical key component, restore the caller bank mapping, and advance directional menu repeat after a scan.
        endc
        lbsr    read_joystick           ; Sample joystick direction, suppressing player movement writes during wake-only samples.
        ldd     RNG_ENTROPY             ; Fetch untouched game-state RAM sampled at cold start for the next calculation.
        eora    JOY_X                   ; Toggle bits selected by analog X 0..63.
        eorb    JOY_Y                   ; Toggle bits selected by analog Y 0..63.
        cmpd    #0                      ; Check the working value against #0, retaining it for the selected path.
        bne     startup_seed_ready      ; A nonzero seed keeps the feedback register out of its zero lock.
        ldd     #$1D0F                  ; Prepare #$1D0F for u16 placement LFSR.
startup_seed_ready
        std     RNG_STATE               ; Commit the prepared value to u16 placement LFSR.
        clr     MENU_DIFFICULTY         ; Reset MENU_DIFFICULTY to its zero state.
        clr     MENU_BONUS_LIFE         ; Reset MENU_BONUS_LIFE to its zero state.
        ifne COMPLETE_PROFILE
        ldd     #0                      ; Prepare #0 for MENU_SKULL_MODE.
        std     MENU_SKULL_MODE         ; Commit the prepared value to MENU_SKULL_MODE.
        endc

        ; --- Presentation-safe framebuffer ownership ---
        ; Gameplay state is initialized by presentation_runtime when the level
        ; start screen expires. Boot must not render a gameplay frame before
        ; the attract map has been published.
        ifne    COMPLETE_PROFILE
        clr     PRES_MAGIC              ; Reset presentation state must be cold on cartridge boot to its zero state.
        clr     PRES_HS_READY           ; Reset PRES_HS_READY to its zero state.
        lda     #3                      ; Prepare #3 for $EA.
        sta     $EA                     ; Commit the prepared value to $EA.
        lda     #1                      ; Prepare #1 for $EB.
        sta     $EB                     ; Commit the prepared value to $EB.
        clr     $DF                     ; Reset $DF to its zero state.
        ldx     #PRES_HIGHSCORE_BASE    ; Use #PRES_HIGHSCORE_BASE as the X cursor base.
        ldy     #PRESENTATION_HIGHSCORE_COUNT ; Use #PRESENTATION_HIGHSCORE_COUNT as the Y cursor base.
startup_score_row
        lda     #1                      ; Prepare #1 for X stream, advancing 1 byte.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        clr     ,x+                     ; Reset X stream, advancing 1 byte to its zero state.
        clr     ,x+                     ; Reset X stream, advancing 1 byte to its zero state.
        leau    asset_top_default_name,pcr ; Locate asset_top_default_name without depending on its final assembled address.
        ldb     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Select #PRESENTATION_HIGHSCORE_NAME_BYTES for the next operation.
startup_top_name
        lda     ,u+                     ; Fetch U stream, advancing 1 byte for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        decb                            ; Count the current item against the loop limit in B.
        bne     startup_top_name        ; Repeat startup_top_name while the counter or cursor has work remaining.
        leay    -1,y                    ; Count down in Y, setting Z at the end of the loop.
        bne     startup_score_row       ; Repeat startup_score_row while the counter or cursor has work remaining.
        inc     PRES_HS_READY           ; Advance PRES_HS_READY, record the new state.
        jsr     hud_snapshot_init       ; Clear the shared HUD snapshot after boot streams retire, seed PART to the first stage, and copy TOP from the current table leader.
        ldb     #1                      ; Use 1 as the immediate value for the following calculation.
        lbsr    tp_new_session          ; Reset alternating-session ownership for the selected player count.
        endc
        clr     PLAYER_BG_VALID         ; Reset PLAYER_BG_PTR contains restorable pixels to its zero state.
        clra                            ; Start the next calculation or result with A cleared.
        clrb                            ; Prepare zero for current player sprite origin.
        std     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        std     ENEMY_BG_RING           ; Commit the prepared value to ENEMY_BG_RING.
        std     ENEMY_BG_RING+2         ; Commit the prepared value to ENEMY_BG_RING+2.
        ldd     #PLAYER_BG              ; Prepare #PLAYER_BG for selected A/B player save-under buffer.
        std     PLAYER_BG_PTR           ; Commit the prepared value to selected A/B player save-under buffer.
        clr     ENEMY_OLD_VALID         ; Reset saved-background ownership before enemy mutation to its zero state.
; Named internal control point within the enclosing routine
startup_fb_init_entry
        jsr     FB_MODULE_INIT          ; Call framebuffer ownership initializer.
; Named internal control point within the enclosing routine
startup_complete
        ifne COMPLETE_PROFILE
        tst     BOOT_FLAG               ; Check whether $A5 when GMC bootstrap relocated runtime to RAM before choosing a path.
        bne     startup_irq_state       ; Keep the loading IRQ vector until its handoff completes.
        endc

        ; --- Un-blank: 320×192×16 (CRES=10 + HRES=111 → 4bpp on this build) ---
        lda     #$1E                    ; Prepare #$1E for GIME blanking and raster format.
        sta     GIME_VRES               ; Program GIME blanking and raster format from the prepared value.

        ; --- IRQ handler at $FEF7 jump-table slot ---
        lda     #$7E            ; JMP extended
        sta     JT_IRQ                  ; Commit the prepared value to JT_IRQ.
        ldd     #irq_handler            ; Prepare irq_handler address for JT_IRQ+1.
        std     JT_IRQ+1                ; Commit the prepared value to JT_IRQ+1.
        ifne COMPLETE_PROFILE
startup_irq_state
        endc

        clra                            ; Start the next calculation or result with A cleared.
        clrb                            ; Prepare zero for vertical-border frame count.
        std     FRAMES                  ; Commit the prepared value to vertical-border frame count.
        clr     LAST_FRAME              ; Reset last consumed frame low byte to its zero state.
        std     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        clr     RENDER_GATE_ID          ; Reset first queued gate ID+1 to its zero state.
        clr     RENDER_GATE2_ID         ; Reset optional second gate ID+1 to its zero state.
        clr     ENEMY_RENDER_FLAGS      ; Reset bank-3 renderer intents to its zero state.

        ifne ADAPTIVE_RENDERING
        jsr AD_RESET_EXEC               ; Call adaptive clock and journal reset gateway.
        lda #$FF                        ; Prepare #$FF for AD_MODE_BYTE.
        sta AD_MODE_BYTE                ; Commit the prepared value to AD_MODE_BYTE.
        endc

        ifne COMPLETE_PROFILE
        tst     BOOT_FLAG               ; Check whether $A5 when GMC bootstrap relocated runtime to RAM before choosing a path.
        beq     startup_enable_vbord    ; Zero result from the $A5 when GMC bootstrap relocated runtime to RAM test takes startup_enable_vbord.
        inc     BOOT_LOADING_READY      ; Advance BOOT_LOADING_READY, record the new state.
        bra     startup_unmask_irq      ; Continue at startup_unmask_irq with the current working state.
startup_enable_vbord
        endc
        ; --- Enable Vbord ---
        lda     #%00001000              ; Prepare #%00001000 for GIME IRQ enable or pending status.
        sta     GIME_IRQEN              ; Program GIME IRQ enable or pending status from the prepared value.
        lda     GIME_IRQEN              ; Fetch GIME IRQ enable or pending status for the next calculation.
startup_unmask_irq
        andcc   #%11101111      ; unmask IRQ

;==============================================================================
; mainloop — sample every Vbord; advance two pixels every second Vbord.
;==============================================================================
        ifne ADAPTIVE_RENDERING
; === Subroutine ===
; Name: mainloop
; Type: Subroutine
; Category: adaptive
; Summary: Wait for a fresh Vbord with BACK available, then dispatch one foreground phase.
; Deep dive: adaptive-frame-scheduling
; Arguments: Resident mapping and IRQ installed.
; Returns: None. Repeats on vertical-border wakeups.
; Clobbers: A, B, X, Y, U and CC.
; Reads: IRQ clock or FRAMES, FB_RENDER_PENDING, presentation mode and gameplay intent state.
; Writes: Processed time, gameplay/presentation state and render intents via the selected scheduler.
; Side effects: Wake on IRQ, then prepare active or presentation work when publication permits.
; Invariants: Foreground never does the IRQ's visible buffer selection. Adaptive and legacy arms use different clock and dispatch paths.
; Other entry points: None
; === End ===
mainloop
        sync                            ; Sleep until IRQ can acknowledge vertical border or publish BACK.
        tst FB_RENDER_PENDING           ; Do not compose again while the previous BACK is queued.
        bne mainloop                    ; Leave the ready BACK alone until IRQ completes publication.
        jsr AD_CLOCK_EXEC               ; Read a coherent raw vertical-border count through the mapped clock gateway.
        cmpd AD_LAST_TIME               ; Check for a newer raw clock sample before beginning work.
        beq mainloop                    ; Return to SYNC if the raw vertical-border count has not advanced.
        std AD_BEGIN_TIME               ; Record the raw clock sample for the adaptive transaction.
        stb LAST_FRAME                  ; Mirror the low clock byte for resident presentation consumers.
        jsr $1900                       ; Run presentation first so its current mode owns the frame dispatch.
        beq ad_dispatch_active          ; Zero selects the active gameplay scheduler.
        ; Cold presentation reads may leave PAR5 on $3A/$3B. Reset owns $34.
        lda #$34                        ; Select the physical page containing game state and adaptive journals.
        sta $FFA5                       ; Restore the game-state mapping before resetting scheduler history.
        jsr AD_RESET_EXEC               ; Call adaptive clock and journal reset gateway.
        lda PRES_MODE                   ; Fetch presentation dispatcher mode for the next store.
        sta AD_MODE_BYTE                ; Commit the prepared value to AD_MODE_BYTE.
        bra mainloop                    ; Return to the vertical-border wait.
; Presentation may displace the low-RAM driver. Restore it and rebase time when gameplay ownership changes.
ad_dispatch_active
        lda PRES_MODE                   ; Fetch presentation dispatcher mode for the next calculation.
        cmpa AD_MODE_BYTE               ; Check whether presentation has changed the active overlay owner.
        beq ad_dispatch_work            ; The fitted driver already owns this presentation mode.
        jsr adaptive_install_active     ; Restore the active low-RAM driver from staged page $3D after a presentation overlay retires.
        jsr AD_RESET_EXEC               ; Call adaptive clock and journal reset gateway.
        lda PRES_MODE                   ; Fetch presentation dispatcher mode for the next store.
        sta AD_MODE_BYTE                ; Commit the prepared value to AD_MODE_BYTE.
; The fitted runner owns simulation, damage reduction and the request to publish BACK.
ad_dispatch_work
        jsr AD_WORK_EXEC                ; Call adaptive render transaction gateway.
        bra mainloop                    ; Return to the vertical-border wait.
; === Subroutine ===
; Name: adaptive_install_active
; Type: Subroutine
; Category: maze-and-actors
; Summary: Restore the active low-RAM driver from staged page $3D after a presentation overlay retires.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: AUDIO_ACTIVE_PAGE identifies the staged adaptive driver.
; Returns: Transfers to AD_AUDIO_EXEC with A=3.
; Clobbers: A, X, Y, U and CC before the audio tail call.
; Reads: AUDIO_ACTIVE_PAGE and the fitted AUDIO_ADAPTIVE_STAGE byte span.
; Writes: Low RAM from $038F and GIME_PAR5.
; Side effects: Tail-call AD_AUDIO_EXEC with the reinstallation selector.
; Invariants: Complete the copy while its source audio page is mapped. The final transfer begins with PAR5=$34.
; Other entry points: None
; === End ===
adaptive_install_active
        lda AUDIO_ACTIVE_PAGE           ; Select the physical audio page holding the staged active driver.
        sta $FFA5                       ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        ldx #AUDIO_ADAPTIVE_STAGE       ; Point X at the staged bytes within the selected audio page.
        ldu #$038F                      ; Point U at the low-RAM execution address of the active driver.
        ldy #AUDIO_ADAPTIVE_CODE_BYTES  ; Use the fitted byte count so the copy stops at the driver boundary.
ad_install_loop
        lda ,x+                         ; Consume the next staged driver byte.
        sta ,u+                         ; Install the byte at its low-RAM execution address.
        leay -1,y                       ; Count down in Y, setting Z at the end of the loop.
        bne ad_install_loop             ; Repeat until all staged driver bytes are installed.
        lda #$34                        ; Select game-state page $34 for the scheduler and its journals.
        sta $FFA5                       ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        lda #3                          ; Request the active audio entry's reinstallation action.
        jmp AD_AUDIO_EXEC               ; Transfer control to AD_AUDIO_EXEC.
        else
; === Subroutine ===
; Name: mainloop
; Type: Subroutine
; Category: adaptive
; Summary: Wait for a fresh Vbord with BACK available, then dispatch one foreground phase.
; Deep dive: adaptive-frame-scheduling
; Arguments: Resident mapping and IRQ installed.
; Returns: None. Repeats on vertical-border wakeups.
; Clobbers: A, B, X, Y, U and CC.
; Reads: IRQ clock or FRAMES, FB_RENDER_PENDING, presentation mode and gameplay intent state.
; Writes: Processed time, gameplay/presentation state and render intents via the selected scheduler.
; Side effects: Wake on IRQ, then prepare active or presentation work when publication permits.
; Invariants: Foreground never does the IRQ's visible buffer selection. Adaptive and legacy arms use different clock and dispatch paths.
; Other entry points: None
; === End ===
mainloop
        sync                            ; Wait for IRQ to wake the fixed-rate foreground.
        tst     FB_RENDER_PENDING       ; Check whether the last foreground image still awaits publication.
        bne     mainloop                ; Wait for IRQ to release the queued surface.
        lda     FRAMES+1                ; Use the low frame byte for the fixed-rate wakeup comparison.
        cmpa    LAST_FRAME              ; Detect whether this IRQ delivered a new frame to process.
        beq     mainloop                ; Return to SYNC on a repeated frame count.
        sta     LAST_FRAME              ; Record the accepted foreground epoch before dispatch.
        jsr     $1900                   ; Call resident presentation dispatcher.
        bne     mainloop                ; Presentation consumed the frame. Resume the wakeup loop.
        lda     #1                      ; Mark a foreground render transaction as active.
        sta     FB_RENDER_ACTIVE        ; Publish the active flag before advancing gameplay.
; Named internal control point within the enclosing routine
main_game_tick
        ifne    HIGHSCORE_TEST_PROFILE
        ; This historical profile cold-starts in name entry, not live play.
        else
        lda     INITIAL_ENTRY_STATE     ; Test live-only initial marker/maze-entry state while loading the working value into A.
        beq     main_game_tick_normal   ; Zero result selects main_game_tick_normal.
        lbsr    player_animation_tick   ; Advance player animation state for one scheduled tick.
        lbsr   initial_entry_tick       ; Advance the live reserve-marker departure and automatic maze entry.
        ; Keep the existing two-commit/30 Hz schedule while the entrant owns
        ; the tick.  The state dispatcher above consumes a pending tick; an
        ; even committed epoch arms the next one before this render.
        lda     FB_SIM_SEQ+1            ; Fetch FB_SIM_SEQ+1 for the next calculation.
        anda    #$01                    ; Keep only bits allowed by #$01.
        bne     main_entry_render       ; Nonzero result selects main_entry_render.
        lda     #1                      ; Prepare #1 for queued logical player step.
        sta     PLAYER_TICK_PENDING     ; Commit the prepared value to queued logical player step.
main_entry_render
        ; Initial and replacement entries publish audio before the first pose.
        jsr     AUDIO_ENGINE_EXEC       ; Call foreground audio service.
        lbsr    render_frame            ; Transfer current render intents to the installed framebuffer compositor.
        bra     mainloop                ; Return to the vertical-border wait.
        endc
; Advance actor and timer state before rendering. A pickup popup can suspend normal movement and the release circuit.
main_game_tick_normal
        ; Keep every player restore/mutation/redraw at the front of Vbord.
        ; Logical movement remains 30 Hz, queued by the preceding even frame.
        lbsr    finish_gate_animation   ; Move the previous tick's diagonal gate to its final settled composition intent.
        lbsr    player_animation_tick   ; Advance player animation state for one scheduled tick.
        ; Publish the shared nest first so the player remains the final owner
        ; when the two regions overlap at the vegetable/spawner cell.
        lbsr    enemy_tick              ; Advance enemy state for one scheduled tick.
        tst     PICKUP_TIMER            ; Check whether score-sprite hold before choosing a path.
        beq     main_no_popup           ; Zero result from the score-sprite hold test takes main_no_popup.
        lbsr    pickup_tick             ; Count down the frozen pickup score pose and request repaint when it expires.
        tst     BONUS_LEFT              ; Check whether uncollected hearts and letters before choosing a path.
        beq     main_popup_render       ; Zero result from the uncollected hearts and letters test takes main_popup_render.
        lbsr    bonus_color_tick        ; Advance bonus color state for one scheduled tick.
main_popup_render
        lbra    main_render             ; Continue at main_render with the current working state.
main_no_popup
        lda     DEATH_STATE             ; Test 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over while loading the working value into A.
        bne     main_after_player       ; Nonzero result selects main_after_player.
        tst     PLAYER_TICK_PENDING     ; Check whether queued logical player step before choosing a path.
        beq     main_after_player       ; Zero result from the queued logical player step test takes main_after_player.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        lbsr    player_tick             ; Advance player state for one scheduled tick.
        lbsr    enemy_collect           ; Dispatch vegetable collection to the installed enemy runtime.
main_after_player
        ifne COMPLETE_PROFILE
        lbsr    check_bonus_life        ; Award every reached score threshold during credited, living gameplay.
        endc
        lda     DEATH_STATE             ; Test 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over while loading the working value into A.
        bne     main_after_timers       ; Nonzero result selects main_after_timers.
        tst     BONUS_LEFT              ; Check whether uncollected hearts and letters before choosing a path.
        beq     main_bonus_exhausted    ; Zero result from the uncollected hearts and letters test takes main_bonus_exhausted.
        lbsr    bonus_color_tick        ; Advance bonus color state for one scheduled tick.
main_bonus_exhausted
        tst     PICKUP_TIMER            ; Check whether score-sprite hold before choosing a path.
        bne     main_after_timers ; collection onset holds the perimeter too
        lbsr    perimeter_timer_tick    ; Advance perimeter timer state for one scheduled tick.
main_after_timers
        lbsr    rng_next         ; stage placement depends on elapsed play time
        lda     DEATH_STATE             ; Test 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over while loading the working value into A.
        beq     main_alive              ; Zero result selects main_alive.
; Named internal control point within the enclosing routine
main_death
        ; The perimeter release circuit is reset by the enemy death path and
        ; remains frozen until the replacement player has entered.
        lbsr    death_tick              ; Advance the death poses and hand off to replacement entry or game-over flow.
          ifeq    HIGHSCORE_TEST_PROFILE
        tst     INITIAL_ENTRY_STATE     ; Check whether live-only initial marker/maze-entry state before choosing a path.
        bne     main_entry_render       ; Nonzero result from the live-only initial marker/maze-entry state test takes main_entry_render.
          endc
        bra     main_render             ; Continue at main_render with the current working state.
main_alive
        lda     PICKUP_TIMER            ; Test score-sprite hold while loading the working value into A.
        bne     main_render             ; Nonzero result selects main_render.
        lda     FB_SIM_SEQ+1            ; Fetch FB_SIM_SEQ+1 for the next calculation.
        anda    #$01                    ; Keep only bits allowed by #$01.
        bne     main_render             ; Nonzero result selects main_render.
; Named internal control point within the enclosing routine
phase4_before_tick
        lda     #1                      ; Prepare #1 for queued logical player step.
        sta     PLAYER_TICK_PENDING     ; Commit the prepared value to queued logical player step.
        lda     STAGE_PENDING           ; Test nonzero requests a stage transition while loading the working value into A.
        beq     main_render             ; Zero result selects main_render.
        lda     PRES_MODE               ; Fetch presentation dispatcher mode for the next calculation.
        cmpa    #MODE_DEMO              ; Check the working value against Demo mode, retaining it for the selected path.
        bne     main_render             ; Nonzero result from the Demo mode test takes main_render.
        ; The presentation dispatcher consumes a demo level completion.
main_render
        lbsr    render_frame            ; Transfer current render intents to the installed framebuffer compositor.
        lda     PRES_MODE               ; Fetch presentation dispatcher mode for the next calculation.
        cmpa    #MODE_DEMO              ; Check the working value against Demo mode, retaining it for the selected path.
        beq     main_demo_input_owned   ; Zero result from the Demo mode test takes main_demo_input_owned.
        lbsr    read_joystick           ; Sample joystick direction, suppressing player movement writes during wake-only samples.
main_demo_input_owned
; Shared post-render audio service and return path for ordinary gameplay and demo frames.
main_entry_audio
        jsr     AUDIO_ENGINE_EXEC       ; Call foreground audio service.
        lbra    mainloop                ; Return to the vertical-border wait.

        endc

;==============================================================================
; initial_entry_tick — live-only marker transfer and automatic maze entry.
;
; WAIT_STAGE is deliberately held through the first RF_STAGE render.  The
; mainloop's FB_RENDER_PENDING gate then makes the following dispatch the only
; place that consumes the rightmost marker.  WALKOUT and MAZE_ENTRY use the
; existing PLAYER_TICK_PENDING cadence but never call gameplay movement.
;==============================================================================
        ifeq    HIGHSCORE_TEST_PROFILE
; === Subroutine ===
; Name: initial_entry_tick
; Type: Subroutine
; Category: screen-flow
; Summary: Advance the live reserve-marker departure and automatic maze entry.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current actor coordinates, direction, maze topology, gate state, and collision state
; Returns: A legality result, selected direction, contact result, or updated actor state
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: INITIAL_ENTRY_STATE, RENDER_FLAGS, DEATH_TIMER, LIVES, AUDIO_MUSIC_PUBLISHED_BUSY
; Writes: PLAYER_TICK_PENDING, LIVES, DEATH_TIMER
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
initial_entry_tick
        lda     INITIAL_ENTRY_STATE     ; Fetch live-only initial marker/maze-entry state for the next calculation.
        cmpa    #ENTRY_WAIT_STAGE       ; Check the working value against #ENTRY_WAIT_STAGE, retaining it for the selected path.
        beq     iet_wait_stage          ; Zero result from the #ENTRY_WAIT_STAGE test takes iet_wait_stage.
        cmpa    #ENTRY_WALKOUT          ; Check the working value against #ENTRY_WALKOUT, retaining it for the selected path.
        beq     iet_walkout             ; Zero result from the #ENTRY_WALKOUT test takes iet_walkout.
        cmpa    #ENTRY_OFFSCREEN        ; Check the working value against #ENTRY_OFFSCREEN, retaining it for the selected path.
        beq     iet_offscreen           ; Zero result from the #ENTRY_OFFSCREEN test takes iet_offscreen.
        cmpa    #ENTRY_MAZE_ENTRY       ; Check the working value against #ENTRY_MAZE_ENTRY, retaining it for the selected path.
        lbeq    iet_maze_entry          ; Zero result from the #ENTRY_MAZE_ENTRY test takes iet_maze_entry.
        rts                             ; Return to the caller.

; Wait until the first stage image can be published before consuming the rightmost reserve marker.
iet_wait_stage
        ; The first dispatch must leave the marker count and actor untouched.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        bita    #RF_STAGE               ; Test the selected bits of #RF_STAGE without consuming the working value.
        lbne    iet_done                ; Nonzero result from the #RF_STAGE test takes iet_done.

        ; Nonzero means death already consumed this reserve; hold until the
        ; latest music publication is idle.  Zero begins fresh-game entry.
        tst     DEATH_TIMER             ; Check whether death age plus initial-entry wait/padding sentinel before choosing a path.
        bne     iet_wait_music          ; Nonzero result from the death age plus initial-entry wait/padding sentinel test takes iet_wait_music.

        ; The committed stage image is now the handoff boundary.  The
        ; rightmost marker and the entrant are one life unit.
        dec     LIVES                   ; Count down reserve lives after the active player enters, zero marks completion.
        tst     AUDIO_MUSIC_PUBLISHED_BUSY ; Check whether AUDIO_MUSIC_PUBLISHED_BUSY before choosing a path.
        beq     marker_entry_begin      ; Zero result from the AUDIO_MUSIC_PUBLISHED_BUSY test takes marker_entry_begin.
        inc     DEATH_TIMER             ; Advance death age plus initial-entry wait/padding sentinel, record the new state.
        rts                             ; Return to the caller.
iet_wait_music
        tst     AUDIO_MUSIC_PUBLISHED_BUSY ; Check whether AUDIO_MUSIC_PUBLISHED_BUSY before choosing a path.
        lbne    iet_done                ; Nonzero result from the AUDIO_MUSIC_PUBLISHED_BUSY test takes iet_done.
        clr     DEATH_TIMER             ; Reset death age plus initial-entry wait/padding sentinel to its zero state.
; DOC-002 source-contract mirror contract marker_entry_begin profile=movement: Arm an already-consumed HUD marker departure (clamping reserves above 11 to slot 11), seed logical exit padding, and derive its full-width framebuffer address.
; === Subroutine ===
; Name: marker_entry_begin
; Type: Subroutine
; Category: screen-flow
; Summary: Arm an already-consumed HUD marker departure (clamping reserves above 11 to slot 11), seed logical exit padding, and derive its full-width framebuffer address.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current actor coordinates, direction, maze topology, gate state, and collision state
; Returns: A legality result, selected direction, contact result, or updated actor state
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: LIVES, RENDER_FLAGS, PLAYER_TICK_PENDING, DEATH_TIMER, PLAYER_FB, FB_META_A, FB_META_B, PLAYER_CELL_Y, PLAYER_STEP, AUDIO_MUSIC_PUBLISHED_BUSY, PRES_MODE, HUD_ENTRY_SCORE_PENS
; Writes: DEATH_TIMER, PLAYER_FB, PLAYER_DIR, PLAYER_FACE, INITIAL_ENTRY_STATE, RENDER_FLAGS, PLAYER_TICK_PENDING, PLAYER_STEP, PLAYER_CELL_Y, HUD_ENTRY_SCORE_PHASE, HUD_ENTRY_SCORE_PENS
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
marker_entry_begin
        lda     LIVES                   ; Fetch reserve lives after the active player enters for the next calculation.
        cmpa    #MAX_RESERVE_LIVES-1    ; Check the working value against #MAX_RESERVE_LIVES-1, retaining it for the selected path.
        bls     meb_slot_ok             ; At or below the unsigned bound from the #MAX_RESERVE_LIVES-1 test takes meb_slot_ok.
        lda     #MAX_RESERVE_LIVES-1    ; Select #MAX_RESERVE_LIVES-1 for the next operation.
meb_slot_ok
        jsr     life_marker_position    ; Map reserve slots 0-11 to authored HUD tile roots; write HUD_X and HUD_Y only.
        lda     #80                     ; Prepare #80 for death age plus initial-entry wait/padding sentinel.
        sta     DEATH_TIMER             ; Commit the prepared value to death age plus initial-entry wait/padding sentinel.
        lbsr    hud_fb_address          ; Convert HUD tile coordinates to the first packed framebuffer byte in X.
        stx     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        lda     #DIR_EAST               ; Prepare east direction for active direction or $FF.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        sta     PLAYER_FACE             ; Commit the prepared value to last active direction, 0..3.
        lda     #ENTRY_WALKOUT          ; Prepare #ENTRY_WALKOUT for live-only initial marker/maze-entry state.
        sta     INITIAL_ENTRY_STATE     ; Commit the prepared value to live-only initial marker/maze-entry state.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_LIVES|RF_PLAYER     ; Combine the current bits with #RF_LIVES|RF_PLAYER.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        rts                             ; Return to the caller.

iet_walkout
        tst     PLAYER_TICK_PENDING     ; Check whether queued logical player step before choosing a path.
        beq     iet_done                ; Zero result from the queued logical player step test takes iet_done.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        dec     DEATH_TIMER             ; Count down death age plus initial-entry wait/padding sentinel, zero marks completion.
        inc     PLAYER_FB+1    ; one packed byte = two pixels; HUD row is page aligned
        lda     PLAYER_FB+1             ; Fetch PLAYER_FB+1 for the next calculation.
        cmpa    #160                    ; Check the working value against #160, retaining it for the selected path.
        blo     iet_walkout_render      ; Below the unsigned bound from the #160 test takes iet_walkout_render.
        ; Column 160 is x320. OFFSCREEN restores owner-local old histories
        ; without capturing or committing any new rectangle.
        lda     #ENTRY_OFFSCREEN        ; Prepare #ENTRY_OFFSCREEN for live-only initial marker/maze-entry state.
        sta     INITIAL_ENTRY_STATE     ; Commit the prepared value to live-only initial marker/maze-entry state.
iet_walkout_render
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_PLAYER              ; Combine the current bits with #RF_PLAYER.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        rts                             ; Return to the caller.

iet_offscreen
        ; Count only accepted logical ticks, but inspect owner histories on
        ; every callback so restore completion cannot be skipped.
        tst     PLAYER_TICK_PENDING     ; Check whether queued logical player step before choosing a path.
        beq     iet_offscreen_owners    ; Zero result from the queued logical player step test takes iet_offscreen_owners.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        tst     DEATH_TIMER             ; Check whether death age plus initial-entry wait/padding sentinel before choosing a path.
        beq     iet_offscreen_owners    ; Zero result from the death age plus initial-entry wait/padding sentinel test takes iet_offscreen_owners.
        dec     DEATH_TIMER             ; Count down death age plus initial-entry wait/padding sentinel, zero marks completion.
iet_offscreen_owners
        ; The selected BACK owner is restored by the renderer after this
        ; dispatch.  Transition only after both owner ledgers are invalid.
        lda     FB_META_A+FBM_PLAYER_VALID ; Fetch FB_META_A+FBM_PLAYER_VALID for the next calculation.
        ora     FB_META_B+FBM_PLAYER_VALID ; Combine the current bits with FB_META_B+FBM_PLAYER_VALID.
        bne     iet_done                ; Nonzero result selects iet_done.
        tst     DEATH_TIMER             ; Check whether death age plus initial-entry wait/padding sentinel before choosing a path.
        bne     iet_done                ; Nonzero result from the death age plus initial-entry wait/padding sentinel test takes iet_done.
        lbsr    init_player             ; Reset player movement and seed the stage's player position and facing.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        lda     #ENTRY_MAZE_ENTRY       ; Prepare #ENTRY_MAZE_ENTRY for live-only initial marker/maze-entry state.
        sta     INITIAL_ENTRY_STATE     ; Commit the prepared value to live-only initial marker/maze-entry state.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_PLAYER              ; Combine the current bits with #RF_PLAYER.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        rts                             ; Return to the caller.

iet_maze_entry
        lda     PLAYER_CELL_Y           ; Fetch player maze row for the next calculation.
        cmpa    #18                     ; Check the working value against #18, retaining it for the selected path.
        beq     iet_final_wait          ; Zero result from the #18 test takes iet_final_wait.
        tst     PLAYER_TICK_PENDING     ; Check whether queued logical player step before choosing a path.
        beq     iet_done                ; Zero result from the queued logical player step test takes iet_done.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        leax    -320,x                  ; Position X at the X-relative field at -320 for the following access.
        stx     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        inc     PLAYER_STEP             ; Advance 2-pixel steps since last cell centre, 0..3, record the new state.
        lda     PLAYER_STEP             ; Fetch 2-pixel steps since last cell centre, 0..3 for the next calculation.
        cmpa    #4                      ; Check the working value against #4, retaining it for the selected path.
        blo     iet_maze_render         ; Below the unsigned bound from the #4 test takes iet_maze_render.
        clr     PLAYER_STEP             ; Reset 2-pixel steps since last cell centre, 0..3 to its zero state.
        dec     PLAYER_CELL_Y           ; Count down player maze row, zero marks completion.
iet_maze_render
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_PLAYER              ; Combine the current bits with #RF_PLAYER.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
iet_done
        rts                             ; Return to the caller.
iet_final_wait
        ; The mainloop's FB_RENDER_PENDING gate permits this callback only
        ; after the final RF_PLAYER pose has been committed by the IRQ.
        tst     AUDIO_MUSIC_PUBLISHED_BUSY ; Check whether AUDIO_MUSIC_PUBLISHED_BUSY before choosing a path.
        bne     iet_done                ; Nonzero result from the AUDIO_MUSIC_PUBLISHED_BUSY test takes iet_done.
        ifne    COMPLETE_PROFILE
        tst     PRES_MODE               ; Check whether presentation dispatcher mode before choosing a path.
        bne     iet_enable_input        ; Nonzero result from the presentation dispatcher mode test takes iet_enable_input.
        ldd     HUD_ENTRY_SCORE_PENS    ; Fetch HUD_ENTRY_SCORE_PENS for the next calculation.
        cmpd    #COLOR_LIGHT_GREEN*$0101 ; Check the working value against #COLOR_LIGHT_GREEN*$0101, retaining it for the selected path.
        beq     iet_enable_input        ; Zero result from the #COLOR_LIGHT_GREEN*$0101 test takes iet_enable_input.
        ; Let BACK publication settle both owners before gameplay can run.
        lda     #30                     ; Prepare #30 for HUD_ENTRY_SCORE_PHASE.
        sta     HUD_ENTRY_SCORE_PHASE   ; Commit the prepared value to HUD_ENTRY_SCORE_PHASE.
        rts                             ; Return to the caller.
iet_enable_input
        clr     HUD_ENTRY_SCORE_PHASE   ; Reset HUD_ENTRY_SCORE_PHASE to its zero state.
        clra                            ; Start the next calculation or result with A cleared.
        clrb                            ; Prepare zero for HUD_ENTRY_SCORE_PENS.
        std     HUD_ENTRY_SCORE_PENS    ; Commit the prepared value to HUD_ENTRY_SCORE_PENS.
        endc
        clr     INITIAL_ENTRY_STATE     ; Reset live-only initial marker/maze-entry state to its zero state.
        rts                             ; Return to the caller.
        endc

;==============================================================================
; Phase 5 score, HUD, and no-enemy stage state.
;==============================================================================
; === Subroutine ===
; Name: init_game_state
; Type: Subroutine
; Category: maze-and-actors
; Summary: Initialize score, lives, stage, bonus, death, pickup, and render-protocol state for an Attract preview or fresh game; clear SPECIAL/EXTRA progress, reset multiplier, and seed the repeating score threshold.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: MENU_BONUS_LIFE
; Writes: HUD_PLAYER_VALID, HUD_ENTRY_SCORE_PHASE, HUD_ENTRY_SCORE_PENS, FB_INIT_STATE, RENDER_FLAGS, RENDER_GATE_ID, RENDER_GATE2_ID, ENEMY_RENDER_FLAGS, SCORE_BCD, SPECIAL_BITS, HIGH_BCD, NEXT_BONUS_BCD, LIVES, STAGE, DOTS_LEFT, STAGE_PENDING, PRES_INTERMISSION, DEATH_TIMER, DEATH_STATE, INITIAL_ENTRY_STATE, PLAYER_VISIBLE_ROWS, PLAYER_ANIM, PLAYER_ANIM_TIMER, PLAYER_TICK_PENDING, PICKUP_TIMER, PICKUP_MULTIPLIER, TURN_SNAP, MULTIPLIER, BOX_INDEX, BOX_PHASE
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
init_game_state
        ifne COMPLETE_PROFILE
        ldx     #TP_INIT_GAME           ; Use #TP_INIT_GAME as the X cursor base.
        lbra    tp_call                 ; Continue at tp_call with the current working state.
        else
        ifne COMPLETE_PROFILE
        clr     HUD_PLAYER_VALID        ; Reset HUD_PLAYER_VALID to its zero state.
        clr     HUD_ENTRY_SCORE_PHASE   ; Reset HUD_ENTRY_SCORE_PHASE to its zero state.
        clr     HUD_ENTRY_SCORE_PENS    ; Reset HUD_ENTRY_SCORE_PENS to its zero state.
        clr     HUD_ENTRY_SCORE_PENS+1  ; Reset HUD_ENTRY_SCORE_PENS+1 to its zero state.
        endc
        clr     FB_INIT_STATE           ; Reset nonzero after cold A/B convergence to its zero state.
        clra                            ; Start the next calculation or result with A cleared.
        clrb                            ; Prepare zero for primary render intents.
        std     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        clr     RENDER_GATE_ID          ; Reset first queued gate ID+1 to its zero state.
        clr     RENDER_GATE2_ID         ; Reset optional second gate ID+1 to its zero state.
        clr     ENEMY_RENDER_FLAGS      ; Reset bank-3 renderer intents to its zero state.
        std     SCORE_BCD               ; Commit the prepared value to packed decimal score.
        std     SCORE_BCD+2             ; Commit the prepared value to SCORE_BCD+2.
        std     SPECIAL_BITS            ; Commit the prepared value to collected SPECIAL letters, bit per HUD position.
        ifeq    COMPLETE_PROFILE
        std     HIGH_BCD+1              ; Commit the prepared value to HIGH_BCD+1.
        endc
        lda     #3                      ; Use 3 as the immediate value for the following calculation.
        ldb     #1                      ; Use 1 as the immediate value for the following calculation.
        ifne COMPLETE_PROFILE
        tst     $A7             ; presentation context: zero is unattended demo
        beq     igs_defaults            ; Use the seeded defaults during the first game-state initialization.
        lda     $EA                     ; Fetch $EA for the next calculation.
        ldb     $EB                     ; Fetch $EB for the next calculation.
igs_defaults
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     MENU_BONUS_LIFE         ; Fetch MENU_BONUS_LIFE for the next store.
        sta     NEXT_BONUS_BCD          ; Commit the prepared value to NEXT_BONUS_BCD.
        puls    a                       ; Recover A for the next operation.
        endc
        sta     LIVES                   ; Commit the prepared value to reserve lives after the active player enters.
        stb     STAGE                   ; Commit the prepared value to current stage, 1..255.
        lda     #MAZE_DOT_COUNT         ; Prepare #MAZE_DOT_COUNT for remaining flowers in this stage.
        sta     DOTS_LEFT               ; Commit the prepared value to remaining flowers in this stage.
        clr     STAGE_PENDING           ; Reset nonzero requests a stage transition to its zero state.
        clr     PRES_INTERMISSION       ; Reset 0=none, 1=EXTRA, 2=SPECIAL (FEAT-011) to its zero state.
        clr     DEATH_TIMER             ; Reset death age plus initial-entry wait/padding sentinel to its zero state.
        clr     DEATH_STATE             ; Reset 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over to its zero state.
        clr     INITIAL_ENTRY_STATE     ; Reset live-only initial marker/maze-entry state to its zero state.
        clr     PLAYER_VISIBLE_ROWS     ; Reset selected owner's saved visible player rows to its zero state.
        clr     PLAYER_ANIM             ; Reset walk animation phase 0,1,2,3 to its zero state.
        lda     #8                      ; Prepare #8 for Vbord countdown to next player frame.
        sta     PLAYER_ANIM_TIMER       ; Commit the prepared value to Vbord countdown to next player frame.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        clr     PICKUP_TIMER            ; Reset score-sprite hold to its zero state.
        clr     PICKUP_MULTIPLIER       ; Reset multiplier in force before this pickup to its zero state.
        clr     TURN_SNAP               ; Reset diagonal late-turn updates remaining, 0..3 to its zero state.
        lda     #1                      ; Prepare #1 for score multiplier: 1,2,3,5.
        sta     MULTIPLIER              ; Commit the prepared value to score multiplier: 1,2,3,5.
        lbsr    reload_box_timer        ; Reload the gameplay perimeter timer from the selected difficulty curve or the Demo Easy curve.
        clr     BOX_INDEX               ; Reset clockwise perimeter position, 0..91 to its zero state.
        clr     BOX_PHASE               ; Reset 0=White-to-Green, 1=Green-to-White to its zero state.
        endc
; DOC-002 source-contract mirror contract reset_bonus_colour profile=state: Initialize the level collectible cycle red for thirty scheduled ticks and invalidate its existing cache.
; === Subroutine ===
; Name: reset_bonus_colour
; Type: Subroutine
; Category: maze-and-actors
; Summary: Initialize the existing collectible cycle red with thirty scheduled ticks and invalidate the existing entity colour cache at initial and next-stage boundaries.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: BONUS_COLOR, ENTITY_CACHE_COLOR, BONUS_TIMER
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
reset_bonus_colour
        lda     #COLOR_RED              ; Prepare red pen for active bonus colour.
        sta     BONUS_COLOR             ; Commit the prepared value to active bonus colour.
        clr     ENTITY_CACHE_COLOR      ; Reset 0 invalid to its zero state.
        ldd     #30                     ; Prepare #30 for bonus colour countdown.
        std     BONUS_TIMER             ; Commit the prepared value to bonus colour countdown.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: next_stage
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance the stage and reinitialize maze, gate, entity, player, enemy, bonus, and render state; reset only the multiplier and retain SPECIAL/EXTRA progress.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: STAGE, RENDER_FLAGS
; Writes: HUD_PLAYER_VALID, STAGE_PENDING, STAGE, DOTS_LEFT, MULTIPLIER, BOX_INDEX, BOX_PHASE, RENDER_FLAGS
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
next_stage
        ifne COMPLETE_PROFILE
        clr     HUD_PLAYER_VALID        ; Reset HUD_PLAYER_VALID to its zero state.
        endc
        clr     STAGE_PENDING           ; Reset nonzero requests a stage transition to its zero state.
        inc     STAGE                   ; Advance current stage, 1..255, record the new state.
        bne     ns_stage_valid          ; Nonzero result selects ns_stage_valid.
        inc     STAGE                   ; Advance current stage, 1..255, record the new state.
ns_stage_valid
        lda     #MAZE_DOT_COUNT         ; Prepare #MAZE_DOT_COUNT for remaining flowers in this stage.
        sta     DOTS_LEFT               ; Commit the prepared value to remaining flowers in this stage.
        lda     #1                      ; Prepare #1 for score multiplier: 1,2,3,5.
        sta     MULTIPLIER              ; Commit the prepared value to score multiplier: 1,2,3,5.
        lbsr    reload_box_timer        ; Reload the gameplay perimeter timer from the selected difficulty curve or the Demo Easy curve.
        clr     BOX_INDEX               ; Reset clockwise perimeter position, 0..91 to its zero state.
        clr     BOX_PHASE               ; Reset 0=White-to-Green, 1=Green-to-White to its zero state.
        lbsr    init_maze_state         ; Initialize maze state.
        lbsr    init_gate_state         ; Copy each authored initial orientation into the writable gate-state table.
        bsr     reset_bonus_colour      ; Initialize the existing collectible cycle red with thirty scheduled ticks and invalidate the existing entity colour cache at initial and next-stage boundaries.
        lbsr    init_entities_live      ; Initialize stage entities using the selected live skull rule.
        lbsr    init_player             ; Reset player movement and seed the stage's player position and facing.
        lbsr    init_enemy              ; Transfer to the fitted helper for enemy lifecycle initialization.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_STAGE               ; Combine the current bits with #RF_STAGE.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: add_dot_score
; Type: Subroutine
; Category: score-and-turns
; Summary: Add ten points per multiplier step to the six-digit packed decimal score.
; Deep dive: scores-turns-and-pause
; Arguments: SCORE_BCD contains six packed digits and MULTIPLIER is active.
; Returns: Updated score and a queued HUD repaint.
; Clobbers: A, B and CC.
; Reads: MULTIPLIER, SCORE_BCD, ENTITY_WORK, RENDER_FLAGS
; Writes: ENTITY_WORK, SCORE_BCD, HIGH_BCD, RENDER_FLAGS
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
add_dot_score
        lda     MULTIPLIER              ; Count one ten-point addition per active multiplier step.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
; Add one ten-point unit for each multiplier step. Decimal adjustment carries through the three packed bytes.
ads_ten_loop
        lda     SCORE_BCD+2             ; Fetch SCORE_BCD+2 for the next calculation.
        adda    #$10            ; ten points
        daa                             ; Adjust the two low digits after adding ten in packed decimal.
        sta     SCORE_BCD+2             ; Commit the prepared value to SCORE_BCD+2.
        bcc     ads_ten_next            ; Propagate decimal carry only if the low two digits wrapped.
        lda     SCORE_BCD+1             ; Fetch SCORE_BCD+1 for the next calculation.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        daa                             ; Correct the preceding addition to packed decimal and propagate decimal carry.
        sta     SCORE_BCD+1             ; Commit the prepared value to SCORE_BCD+1.
        bcc     ads_ten_next            ; Carry clear selects ads_ten_next.
        lda     SCORE_BCD               ; Fetch packed decimal score for the next calculation.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        daa                             ; Correct the preceding addition to packed decimal and propagate decimal carry.
        sta     SCORE_BCD               ; Commit the prepared value to packed decimal score.
ads_ten_next
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     ads_ten_loop            ; Repeat ads_ten_loop while the counter or cursor has work remaining.
; Named internal control point within the enclosing routine
ads_copy_high
        ifeq    COMPLETE_PROFILE
        ldd     SCORE_BCD               ; Fetch packed decimal score for the next store.
        std     HIGH_BCD                ; Commit the prepared value to packed decimal session high score.
        lda     SCORE_BCD+2             ; Fetch SCORE_BCD+2 for the next store.
        sta     HIGH_BCD+2              ; Commit the prepared value to HIGH_BCD+2.
        endc
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_HUD                 ; Combine the current bits with #RF_HUD.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: add_bonus_score
; Type: Subroutine
; Category: score-and-turns
; Summary: Add the collected heart or letter's colour value times the active score multiplier.
; Deep dive: scores-turns-and-pause
; Arguments: BONUS_COLOR determines the base award and MULTIPLIER determines repeats.
; Returns: Updated score and a queued HUD repaint.
; Clobbers: A, B and CC.
; Reads: BONUS_COLOR, MULTIPLIER, SCORE_BCD, ENTITY_WORK, RENDER_FLAGS
; Writes: ENTITY_WORK, SCORE_BCD, HIGH_BCD, RENDER_FLAGS
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
add_bonus_score
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next calculation.
        cmpa    #COLOR_RED              ; Check the working value against red pen, retaining it for the selected path.
        beq     abs_red                 ; Zero result from the red pen test takes abs_red.
        cmpa    #COLOR_YELLOW           ; Check the working value against yellow pen, retaining it for the selected path.
        beq     abs_yellow              ; Zero result from the yellow pen test takes abs_yellow.
        lda     #1                      ; Use 1 as the immediate value for the following calculation.
        bra     abs_multiply            ; Continue at abs_multiply with the current working state.
abs_yellow
        lda     #3                      ; Use 3 as the immediate value for the following calculation.
        bra     abs_multiply            ; Continue at abs_multiply with the current working state.
abs_red
        lda     #8                      ; Use 8 as the immediate value for the following calculation.
abs_multiply
        ldb     MULTIPLIER              ; Fetch score multiplier: 1,2,3,5 for the next calculation.
        mul                             ; Form the unsigned byte product in D for a word-sized offset or value.
        stb     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
; The selected colour supplies one, three or eight hundreds before multiplication. The low two score digits stay intact.
abs_hundred
        lda     SCORE_BCD+1             ; Fetch SCORE_BCD+1 for the next calculation.
        adda    #$01                    ; Add one hundred without touching the low score byte.
        daa                             ; Correct the preceding addition to packed decimal and propagate decimal carry.
        sta     SCORE_BCD+1             ; Commit the prepared value to SCORE_BCD+1.
        bcc     abs_next                ; Carry clear selects abs_next.
        lda     SCORE_BCD               ; Fetch packed decimal score for the next calculation.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        daa                             ; Correct the preceding addition to packed decimal and propagate decimal carry.
        sta     SCORE_BCD               ; Commit the prepared value to packed decimal score.
abs_next
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     abs_hundred             ; Repeat abs_hundred while the counter or cursor has work remaining.
        ifeq    COMPLETE_PROFILE
        ldd     SCORE_BCD               ; Fetch packed decimal score for the next store.
        std     HIGH_BCD                ; Commit the prepared value to packed decimal session high score.
        lda     SCORE_BCD+2             ; Fetch SCORE_BCD+2 for the next store.
        sta     HIGH_BCD+2              ; Commit the prepared value to HIGH_BCD+2.
        endc
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_HUD                 ; Combine the current bits with #RF_HUD.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: apply_letter_pickup
; Type: Subroutine
; Category: score-and-turns
; Summary: Update SPECIAL/EXTRA state; complete-profile letter fields are painted by the queued shared HUD refresh.
; Deep dive: scores-turns-and-pause
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: BONUS_COLOR, ENTITY_VARIANT, SPECIAL_BITS, STAGE_PENDING, RENDER_FLAGS2, HUD_X, HUD_Y, HUD_COLOR, EXTRA_BITS, LIVES, RENDER_FLAGS
; Writes: SPECIAL_BITS, PRES_INTERMISSION, STAGE_PENDING, RENDER_LETTER_X, RENDER_LETTER_Y, RENDER_FLAGS2, HUD_X, HUD_Y, HUD_COLOR, RENDER_LETTER_COLOR, EXTRA_BITS, LIVES, RENDER_FLAGS
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
apply_letter_pickup
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next calculation.
        cmpa    #COLOR_RED              ; Check the working value against red pen, retaining it for the selected path.
        beq     alp_special             ; Zero result from the red pen test takes alp_special.
        cmpa    #COLOR_YELLOW           ; Check the working value against yellow pen, retaining it for the selected path.
        beq     alp_extra               ; Zero result from the yellow pen test takes alp_extra.
        rts                             ; Return to the caller.
alp_special
        lda     ENTITY_VARIANT          ; Fetch ENTITY_VARIANT for the next calculation.
        leax    special_letter_bits,pcr ; Locate special_letter_bits without depending on its final assembled address.
        ldb     a,x                     ; Test A-indexed entry at X while loading the working value into B.
        beq     alp_done                ; Zero result selects alp_done.
        orb     SPECIAL_BITS            ; Combine the current bits with collected SPECIAL letters, bit per HUD position.
        stb     SPECIAL_BITS            ; Commit the prepared value to collected SPECIAL letters, bit per HUD position.
        cmpb    #$7F                    ; Check the working value against #$7F, retaining it for the selected path.
        bne     alp_special_draw        ; Nonzero result from the #$7F test takes alp_special_draw.
        ifeq    COMPLETE_PROFILE
        clr     SPECIAL_BITS            ; Reset collected SPECIAL letters, bit per HUD position to its zero state.
        endc
        ifne    ADAPTIVE_RENDERING
        jsr     AD_SPECIAL_SCORE_EXEC   ; Fixed low-RAM entry to the active-image SPECIAL 100,000-point reward and intermission flag helper.
        else
        ifne    COMPLETE_PROFILE
        lda     #2                      ; Prepare #2 for 0=none, 1=EXTRA, 2=SPECIAL (FEAT-011).
        sta     PRES_INTERMISSION       ; Commit the prepared value to 0=none, 1=EXTRA, 2=SPECIAL (FEAT-011).
        else
        bsr     add_special_score       ; Apply the 100,000-point SPECIAL reward and request its intermission as configured.
        endc
        endc
        inc     STAGE_PENDING           ; Advance nonzero requests a stage transition, record the new state.
alp_special_draw
        ifne COMPLETE_PROFILE
        lda     ENTITY_VARIANT          ; Fetch ENTITY_VARIANT for the next calculation.
        leax    special_letter_x,pcr    ; Locate special_letter_x without depending on its final assembled address.
        ldb     a,x                     ; Fetch A-indexed entry at X for the next store.
        stb     RENDER_LETTER_X         ; Commit the prepared value to zero=full selected word, nonzero=changed one-based column.
        lda     #PRESENTATION_HUD_SPECIAL_PROGRESS_Y ; Prepare #PRESENTATION_HUD_SPECIAL_PROGRESS_Y for RENDER_LETTER_Y.
        sta     RENDER_LETTER_Y         ; Commit the prepared value to RENDER_LETTER_Y.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_LETTER             ; Combine the current bits with #RF2_LETTER.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        rts                     ; shared refresh redraws earned SPECIAL progress
        else
        lda     ENTITY_VARIANT          ; Fetch ENTITY_VARIANT for the next calculation.
        leax    special_letter_x,pcr    ; Locate special_letter_x without depending on its final assembled address.
        ldb     a,x                     ; Fetch A-indexed entry at X for the next store.
        stb     HUD_X                   ; Commit the prepared value to HUD tile column.
        ifne COMPLETE_PROFILE
        lda     #PRESENTATION_HUD_SPECIAL_PROGRESS_Y ; Select #PRESENTATION_HUD_SPECIAL_PROGRESS_Y for the next operation.
        else
        lda     #1                      ; Prepare #1 for HUD tile row.
        endc
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        ifne COMPLETE_PROFILE
        lda     #TEXT_SPECIAL           ; Select #TEXT_SPECIAL for the next operation.
        else
        lda     #COLOR_RED              ; Prepare red pen for glyph palette pen.
        endc
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lda     HUD_X                   ; Fetch HUD tile column for the next store.
        sta     RENDER_LETTER_X         ; Commit the prepared value to zero=full selected word, nonzero=changed one-based column.
        lda     HUD_Y                   ; Fetch HUD tile row for the next store.
        sta     RENDER_LETTER_Y         ; Commit the prepared value to RENDER_LETTER_Y.
        lda     HUD_COLOR               ; Fetch glyph palette pen for the next store.
        sta     RENDER_LETTER_COLOR     ; Commit the prepared value to RENDER_LETTER_COLOR.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_LETTER             ; Combine the current bits with #RF2_LETTER.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        rts                             ; Return to the caller.
        endc
alp_extra
        lda     ENTITY_VARIANT          ; Fetch ENTITY_VARIANT for the next calculation.
        leax    extra_letter_bits,pcr   ; Locate extra_letter_bits without depending on its final assembled address.
        ldb     a,x                     ; Test A-indexed entry at X while loading the working value into B.
        beq     alp_done                ; Zero result selects alp_done.
        orb     EXTRA_BITS              ; Combine the current bits with collected EXTRA letters, bit per HUD position.
        stb     EXTRA_BITS              ; Commit the prepared value to collected EXTRA letters, bit per HUD position.
        cmpb    #$1F                    ; Check the working value against #$1F, retaining it for the selected path.
        bne     alp_extra_draw          ; Nonzero result from the #$1F test takes alp_extra_draw.
        ifne    ADAPTIVE_RENDERING
        jsr     AD_EXTRA_COMPLETE_EXEC  ; Fixed low-RAM entry to the active-image EXTRA completion, 255-saturating reserve life, and intermission flag helper.
        else
        ifne    COMPLETE_PROFILE
        lda     #1                      ; Prepare #1 for 0=none, 1=EXTRA, 2=SPECIAL (FEAT-011).
        sta     PRES_INTERMISSION       ; Commit the prepared value to 0=none, 1=EXTRA, 2=SPECIAL (FEAT-011).
        inc     STAGE_PENDING           ; Advance nonzero requests a stage transition, record the new state.
        else
        clr     EXTRA_BITS              ; Reset collected EXTRA letters, bit per HUD position to its zero state.
        ; LIVES counts reserve lives after the active player has entered.
        ; Saturate the reserve count before it wraps to zero.
        lda     LIVES                   ; Fetch reserve lives after the active player enters for the next calculation.
        cmpa    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        bhs     alp_extra_pending       ; At or above the unsigned bound from the #$FF test takes alp_extra_pending.
        inc     LIVES                   ; Advance reserve lives after the active player enters, record the new state.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_LIVES               ; Combine the current bits with #RF_LIVES.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
alp_extra_pending
        inc     STAGE_PENDING           ; Advance nonzero requests a stage transition, record the new state.
        endc
        endc
alp_extra_draw
        ifne COMPLETE_PROFILE
        lda     ENTITY_VARIANT          ; Fetch ENTITY_VARIANT for the next calculation.
        leax    extra_letter_x,pcr      ; Locate extra_letter_x without depending on its final assembled address.
        ldb     a,x                     ; Fetch A-indexed entry at X for the next store.
        stb     RENDER_LETTER_X         ; Commit the prepared value to zero=full selected word, nonzero=changed one-based column.
        lda     #PRESENTATION_HUD_EXTRA_PROGRESS_Y ; Prepare #PRESENTATION_HUD_EXTRA_PROGRESS_Y for RENDER_LETTER_Y.
        sta     RENDER_LETTER_Y         ; Commit the prepared value to RENDER_LETTER_Y.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_LETTER             ; Combine the current bits with #RF2_LETTER.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        rts                     ; shared refresh redraws earned EXTRA progress
        else
        lda     ENTITY_VARIANT          ; Fetch ENTITY_VARIANT for the next calculation.
        leax    extra_letter_x,pcr      ; Locate extra_letter_x without depending on its final assembled address.
        ldb     a,x                     ; Fetch A-indexed entry at X for the next store.
        stb     HUD_X                   ; Commit the prepared value to HUD tile column.
        ifne COMPLETE_PROFILE
        lda     #PRESENTATION_HUD_EXTRA_PROGRESS_Y ; Select #PRESENTATION_HUD_EXTRA_PROGRESS_Y for the next operation.
        else
        lda     #4                      ; Prepare #4 for HUD tile row.
        endc
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        ifne COMPLETE_PROFILE
        lda     #TEXT_EXTRA             ; Select #TEXT_EXTRA for the next operation.
        else
        lda     #COLOR_YELLOW           ; Prepare yellow pen for glyph palette pen.
        endc
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lda     HUD_X                   ; Fetch HUD tile column for the next store.
        sta     RENDER_LETTER_X         ; Commit the prepared value to zero=full selected word, nonzero=changed one-based column.
        lda     HUD_Y                   ; Fetch HUD tile row for the next store.
        sta     RENDER_LETTER_Y         ; Commit the prepared value to RENDER_LETTER_Y.
        lda     HUD_COLOR               ; Fetch glyph palette pen for the next store.
        sta     RENDER_LETTER_COLOR     ; Commit the prepared value to RENDER_LETTER_COLOR.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_LETTER             ; Combine the current bits with #RF2_LETTER.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        endc
alp_done
        rts                             ; Return to the caller.

        ifeq    ADAPTIVE_RENDERING
; === Subroutine ===
; Name: add_special_score
; Type: Subroutine
; Category: score-and-turns
; Summary: Apply the 100,000-point SPECIAL reward and request its intermission as configured.
; Deep dive: scores-turns-and-pause
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: SCORE_BCD, RENDER_FLAGS
; Writes: SCORE_BCD, HIGH_BCD, RENDER_FLAGS
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
add_special_score
        lda     SCORE_BCD               ; Fetch packed decimal score for the next calculation.
        adda    #$10            ; 1.0 SPECIAL reward: 100,000 points
        daa                             ; Correct the preceding addition to packed decimal and propagate decimal carry.
        sta     SCORE_BCD               ; Commit the prepared value to packed decimal score.
        ifeq    COMPLETE_PROFILE
        ldd     SCORE_BCD               ; Fetch packed decimal score for the next store.
        std     HIGH_BCD                ; Commit the prepared value to packed decimal session high score.
        lda     SCORE_BCD+2             ; Fetch SCORE_BCD+2 for the next store.
        sta     HIGH_BCD+2              ; Commit the prepared value to HIGH_BCD+2.
        endc
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_HUD                 ; Combine the current bits with #RF_HUD.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        rts                             ; Return to the caller.
        endc

; @audit {"id":"multiplier-x","kind":"index","symbol":"PRESENTATION_MULTIPLIER_X_GRAPHIC","producer":"text-graphic","domain":"Final shared text/native graphic descriptor index","encoding":"8-bit graphic ID; generated after packing; never a stable numeric literal","bounds":[0,255]}
; @audit {"id":"multiplier-x-inactive","kind":"index","symbol":"PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC","producer":"text-graphic","domain":"Final shared text/native graphic descriptor index","encoding":"8-bit graphic ID; generated after packing; never a stable numeric literal","bounds":[0,255]}
; === Subroutine ===
; Name: draw_multiplier_hud
; Type: Subroutine
; Category: hud
; Summary: Repaint all three generated multiplier fields, showing the owner multiplier in blue and the other values gray; Instructions forces all three inactive.
; Deep dive: scores-turns-and-pause
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GIME_PAR5, PRES_SCREEN, MULTIPLIER and the selected source tile, mask or existing destination pixels as applicable.
; Writes: HUD_BCD_BYTE, HUD_X, GIME_PAR5
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_multiplier_hud
        ifne COMPLETE_PROFILE
        lda     GIME_PAR5               ; Fetch PAR5 bank at $A000-$BFFF for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     PRES_SCREEN             ; Fetch PRES_SCREEN for the next calculation.
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS ; Check the working value against #PRESENTATION_MAP_INSTRUCTIONS, retaining it for the selected path.
        beq     dmh_instructions        ; Zero result from the #PRESENTATION_MAP_INSTRUCTIONS test takes dmh_instructions.
        lda     MULTIPLIER              ; Fetch score multiplier: 1,2,3,5 for the next calculation.
        bra     dmh_value_ready         ; Continue at dmh_value_ready with the current working state.
dmh_instructions
        lda     #1                      ; Prepare #1 for packed score or letter bits.
dmh_value_ready
        sta     HUD_BCD_BYTE            ; Commit the prepared value to packed score or letter bits.
        ldd     #(PRESENTATION_HUD_MULTIPLIER_X2_X*256+PRESENTATION_HUD_MULTIPLIER_X2_Y) ; Prepare #(PRESENTATION_HUD_MULTIPLIER_X2_X*256+PRESENTATION_HUD_MULTIPLIER_X2_Y) for HUD tile column.
        std     HUD_X                   ; Commit the prepared value to HUD tile column.
        ldy     #PRESENTATION_HUD_MULTIPLIER_X2_DST ; Use #PRESENTATION_HUD_MULTIPLIER_X2_DST as the Y cursor base.
        lda     #2                      ; Use 2 as the immediate value for the following calculation.
        bsr     draw_multiplier_slot    ; Draw one generated multiplier field with gray X and value before it is earned and blue X and value once the player's multiplier reaches it.
        ldd     #(PRESENTATION_HUD_MULTIPLIER_X3_X*256+PRESENTATION_HUD_MULTIPLIER_X3_Y) ; Prepare #(PRESENTATION_HUD_MULTIPLIER_X3_X*256+PRESENTATION_HUD_MULTIPLIER_X3_Y) for HUD tile column.
        std     HUD_X                   ; Commit the prepared value to HUD tile column.
        ldy     #PRESENTATION_HUD_MULTIPLIER_X3_DST ; Use #PRESENTATION_HUD_MULTIPLIER_X3_DST as the Y cursor base.
        lda     #3                      ; Use 3 as the immediate value for the following calculation.
        bsr     draw_multiplier_slot    ; Draw one generated multiplier field with gray X and value before it is earned and blue X and value once the player's multiplier reaches it.
        ldd     #(PRESENTATION_HUD_MULTIPLIER_X5_X*256+PRESENTATION_HUD_MULTIPLIER_X5_Y) ; Prepare #(PRESENTATION_HUD_MULTIPLIER_X5_X*256+PRESENTATION_HUD_MULTIPLIER_X5_Y) for HUD tile column.
        std     HUD_X                   ; Commit the prepared value to HUD tile column.
        ldy     #PRESENTATION_HUD_MULTIPLIER_X5_DST ; Use #PRESENTATION_HUD_MULTIPLIER_X5_DST as the Y cursor base.
        lda     #5                      ; Use 5 as the immediate value for the following calculation.
        bsr     draw_multiplier_slot    ; Draw one generated multiplier field with gray X and value before it is earned and blue X and value once the player's multiplier reaches it.
        puls    a                       ; Recover A for the next operation.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        rts                             ; Return to the caller.
; === Subroutine ===
; Name: draw_multiplier_slot
; Type: Subroutine
; Category: hud
; Summary: Draw one generated multiplier field with gray X and value before it is earned and blue X and value once the player's multiplier reaches it.
; Deep dive: scores-turns-and-pause
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: HUD_BCD_BYTE, HUD_BCD_COUNT, HUD_X, MULTIPLIER and the selected source tile, mask or existing destination pixels as applicable.
; Writes: HUD_BCD_COUNT, HUD_COLOR, HUD_X, HUD_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_multiplier_slot
        sta     HUD_BCD_COUNT           ; Commit the prepared value to remaining packed BCD bytes.
        lda     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE ; Prepare #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        ldb     HUD_BCD_BYTE            ; Fetch packed score or letter bits for the next calculation.
        cmpb    HUD_BCD_COUNT           ; Check the working value against remaining packed BCD bytes, retaining it for the selected path.
        blo     dms_draw_inactive       ; Below the unsigned bound from the remaining packed BCD bytes test takes dms_draw_inactive.
        lda     #TEXT_MULTIPLIER        ; Prepare #TEXT_MULTIPLIER for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
; @audit-use {"id":"multiplier-x","symbol":"PRESENTATION_MULTIPLIER_X_GRAPHIC"}
        ldb     #PRESENTATION_MULTIPLIER_X_GRAPHIC ; Select #PRESENTATION_MULTIPLIER_X_GRAPHIC for the next operation.
        bra     dms_draw                ; Continue at dms_draw with the current working state.
dms_draw_inactive
; @audit-use {"id":"multiplier-x-inactive","symbol":"PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC"}
        ldb     #PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC ; Select #PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC for the next operation.
dms_draw
        pshs    y                       ; Keep Y on the stack across the next operation.
; DOC-002 source-contract mirror contract draw_multiplier_slot profile=render: Draw one generated multiplier field with gray X and value before it is earned and blue X and value once the player's multiplier reaches it.
        jsr     presentation_dispatch   ; Decode a presentation tile ID as a native graphic or shared text glyph.
        puls    y                       ; Recover Y for the next operation.
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        jmp     draw_recolored_map_tile ; Tail-call to paint the authored HUD glyph at the current cell using the selected colour.
        else
        lda     MULTIPLIER              ; Fetch score multiplier: 1,2,3,5 for the next calculation.
        cmpa    #2                      ; Check the working value against #2, retaining it for the selected path.
        bne     dmh_legacy_draw         ; Nonzero result from the #2 test takes dmh_legacy_draw.
        deca                            ; Count the current item against the loop limit in A.
dmh_legacy_draw
        sta     HUD_X                   ; Commit the prepared value to HUD tile column.
        lda     #7                      ; Prepare #7 for HUD tile row.
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        lda     #COLOR_BLUE             ; Prepare blue pen for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lbsr    draw_recolored_map_tile ; Paint the authored HUD glyph at the current cell using the selected colour.
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        lbsr    draw_recolored_map_tile ; Paint the authored HUD glyph at the current cell using the selected colour.
        rts                             ; Return to the caller.
        endc

; Indexed by object-mask number 0..11.
; === Table ===
; Name: special_letter_bits
; Type: Table
; Category: hud
; Summary: Map each object mask to its SPECIAL progress bit, or zero for nonmembers.
; Deep dive: scores-turns-and-pause
; Reads: apply_letter_pickup
; Writes: None
; Side effects: None
; Invariants: Map each object mask to its SPECIAL progress bit, or zero for nonmembers.
; === End ===
special_letter_bits
        fcb     0,0,$20,$08,$04,$10,$40,$02,0,$01,0,0
; === Table ===
; Name: special_letter_x
; Type: Table
; Category: hud
; Summary: Map each object mask to its one-based SPECIAL HUD column.
; Deep dive: scores-turns-and-pause
; Reads: apply_letter_pickup
; Writes: None
; Side effects: None
; Invariants: Map each object mask to its one-based SPECIAL HUD column.
; === End ===
special_letter_x
        fcb     0,0,6,4,3,5,7,2,0,1,0,0
; === Table ===
; Name: extra_letter_bits
; Type: Table
; Category: hud
; Summary: Map each object mask to its EXTRA progress bit, or zero for nonmembers.
; Deep dive: scores-turns-and-pause
; Reads: apply_letter_pickup
; Writes: None
; Side effects: None
; Invariants: Map each object mask to its EXTRA progress bit, or zero for nonmembers.
; === End ===
extra_letter_bits
        fcb     0,0,$10,0,$01,0,0,0,$08,0,$04,$02
; === Table ===
; Name: extra_letter_x
; Type: Table
; Category: hud
; Summary: Map each object mask to its one-based EXTRA HUD column.
; Deep dive: scores-turns-and-pause
; Reads: apply_letter_pickup
; Writes: None
; Side effects: None
; Invariants: Map each object mask to its one-based EXTRA HUD column.
; === End ===
extra_letter_x
        fcb     0,0,5,0,1,0,0,0,4,0,3,2

        ifeq ADAPTIVE_RENDERING
; === Subroutine ===
; Name: check_stage_clear
; Type: Subroutine
; Category: maze-and-actors
; Summary: Latch stage completion after the last dot and the last bonus are consumed.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: None
; Returns: None
; Clobbers: A and CC.
; Reads: STAGE_PENDING, DOTS_LEFT and BONUS_LEFT.
; Writes: STAGE_PENDING when both remaining counts are zero.
; Side effects: None.
; Invariants: An already pending stage request stays latched.
; Other entry points: None
; === End ===
check_stage_clear
        tst     STAGE_PENDING           ; Check whether nonzero requests a stage transition before choosing a path.
        bne     csc_done                ; Nonzero result from the nonzero requests a stage transition test takes csc_done.
        lda     DOTS_LEFT               ; Test remaining flowers in this stage while loading the working value into A.
        bne     csc_done                ; Nonzero result selects csc_done.
        lda     BONUS_LEFT              ; Test uncollected hearts and letters while loading the working value into A.
        bne     csc_done                ; Nonzero result selects csc_done.
        inc     STAGE_PENDING           ; Advance nonzero requests a stage transition, record the new state.
csc_done
        rts                             ; Return to the caller.
        endc

;==============================================================================
; draw_word_progress_hud
;
; Inputs: A selects SPECIAL/EXTRA; B is zero for a full redraw or the changed column
; Returns: A, B, X, Y, U, CC undefined
; Side effects: maps page $3D for the shared word painter, then restores PAR5
;==============================================================================
; === Subroutine ===
; Name: draw_word_progress_hud
; Type: Subroutine
; Category: hud
; Summary: Save PAR5, map page $3D, call generated HUD_WORD_EXEC with A/B selection, and restore the exact caller mapping.
; Deep dive: scores-turns-and-pause
; Arguments: A selects SPECIAL or EXTRA groups, B selects a changed column or zero for a full repaint. The legacy path uses the live word bits.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: Complete-profile bank binding and snapshot, or legacy SPECIAL_BITS and EXTRA_BITS.
; Writes: Shared HUD scratch and selected word pixels.
; Side effects: Borrow physical page $3D on the complete profile to call HUD_WORD_EXEC.
; Invariants: The complete profile restores the exact caller PAR5. Legacy paints earned letters from the live bitsets.
; Other entry points: None
; === End ===
draw_word_progress_hud
        ifne COMPLETE_PROFILE
        pshs    a,b                     ; Keep A,B on the stack across the next operation.
        lda     GIME_PAR5               ; Fetch PAR5 bank at $A000-$BFFF for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     #$3D                    ; Prepare physical shared code page $3D for PAR5 bank at $A000-$BFFF.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        lda     1,s                     ; Fetch stacked value at offset 1 for the next calculation.
        ldb     2,s                     ; Fetch stacked value at offset 2 for the next calculation.
        jsr     HUD_WORD_EXEC           ; Generated page-$3D address of the shared word painter at $BF00.
        puls    a                       ; Recover A for the next operation.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        leas    2,s                     ; Discard 2 byte(s) of temporary stack state.
        rts                             ; Return to the caller.
        else
        lda     SPECIAL_BITS            ; Fetch collected SPECIAL letters, bit per HUD position for the next store.
        sta     HUD_BCD_BYTE            ; Commit the prepared value to packed score or letter bits.
        lda     #1                      ; Prepare #1 for HUD tile column.
        sta     HUD_X                   ; Commit the prepared value to HUD tile column.
dwph_special
        lsr     HUD_BCD_BYTE            ; Shift packed score or letter bits toward the low bits and expose its outgoing bit in carry.
        bcc     dwph_special_next       ; Carry clear selects dwph_special_next.
        lda     #COLOR_RED              ; Prepare red pen for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lda     #1                      ; Prepare #1 for HUD tile row.
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        lbsr    draw_recolored_map_tile ; Paint the authored HUD glyph at the current cell using the selected colour.
dwph_special_next
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        lda     HUD_X                   ; Fetch HUD tile column for the next calculation.
        cmpa    #8                      ; Check the working value against #8, retaining it for the selected path.
        blo     dwph_special            ; Below the unsigned bound from the #8 test takes dwph_special.
        lda     EXTRA_BITS              ; Fetch collected EXTRA letters, bit per HUD position for the next store.
        sta     HUD_BCD_BYTE            ; Commit the prepared value to packed score or letter bits.
        lda     #1                      ; Prepare #1 for HUD tile column.
        sta     HUD_X                   ; Commit the prepared value to HUD tile column.
dwph_extra
        lsr     HUD_BCD_BYTE            ; Shift packed score or letter bits toward the low bits and expose its outgoing bit in carry.
        bcc     dwph_extra_next         ; Carry clear selects dwph_extra_next.
        lda     #COLOR_YELLOW           ; Prepare yellow pen for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lda     #4                      ; Prepare #4 for HUD tile row.
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        lbsr    draw_recolored_map_tile ; Paint the authored HUD glyph at the current cell using the selected colour.
dwph_extra_next
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        lda     HUD_X                   ; Fetch HUD tile column for the next calculation.
        cmpa    #6                      ; Check the working value against #6, retaining it for the selected path.
        blo     dwph_extra              ; Below the unsigned bound from the #6 test takes dwph_extra.
        rts                             ; Return to the caller.
        endc

        ifne COMPLETE_PROFILE
; === Subroutine ===
; Name: hud_active_stage
; Type: Subroutine
; Category: hud
; Summary: Read the active stage or the authored Instructions preview stage.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A = active stage, or 1 on Instructions.
; Clobbers: A and CC.
; Reads: PRES_SCREEN, STAGE
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
hud_active_stage
        lda     PRES_SCREEN             ; Fetch PRES_SCREEN for the next calculation.
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS ; Check the working value against #PRESENTATION_MAP_INSTRUCTIONS, retaining it for the selected path.
        beq     hud_instruction_stage   ; Zero result from the #PRESENTATION_MAP_INSTRUCTIONS test takes hud_instruction_stage.
        lda     STAGE                   ; Fetch current stage, 1..255 for the next calculation.
        rts                             ; Return to the caller.
hud_instruction_stage
        lda     #1                      ; Use 1 as the immediate value for the following calculation.
        rts                             ; Return to the caller.
        endc

; === Subroutine ===
; Name: draw_hud
; Type: Subroutine
; Category: hud
; Summary: Draw A-selected common HUD groups from the owner snapshot; Instructions uses nonzero B for its event descriptor, selected word groups use B=0 for a full row or B=1..7 for a column, and PAR5 is preserved.
; Deep dive: scores-turns-and-pause
; Arguments: A selects HUD groups. B is zero for a full word, 1..7 for a changed column, or a nonzero event selector on Instructions with X pointing at its descriptor.
; Returns: None
; Clobbers: X, Y, U and condition codes. A, B and PAR5 are restored.
; Reads: Shared owner snapshot, PRES_SCREEN and the requested HUD group or Instructions descriptor.
; Writes: Painter scratch and selected BACK HUD pixels.
; Side effects: Dispatch the requested HUD groups or authored Instructions event tiles.
; Invariants: The complete path restores PAR5 and the caller's A and B. The owner snapshot is captured before painting.
; Other entry points: None
; === End ===
draw_hud
        ifne COMPLETE_PROFILE
; A selects HUD groups. On Instructions, nonzero B selects its generated
; event descriptor in X. Other callers redraw each selected group fully.
; Callers capture owner data before dispatch; this routine never edits it.
        pshs    a                       ; Keep A on the stack across the next operation.
        pshs    b                       ; Keep B on the stack across the next operation.
        lda     GIME_PAR5               ; Fetch PAR5 bank at $A000-$BFFF for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     PRES_SCREEN             ; Fetch PRES_SCREEN for the next calculation.
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS ; Check the working value against #PRESENTATION_MAP_INSTRUCTIONS, retaining it for the selected path.
        bne     dhu_group_fields        ; Nonzero result from the #PRESENTATION_MAP_INSTRUCTIONS test takes dhu_group_fields.
        tst     1,s                     ; Check whether stacked value at offset 1 before choosing a path.
        bne     dhu_event_tiles         ; Nonzero result from the stacked value at offset 1 test takes dhu_event_tiles.
dhu_group_fields
; === Subroutine ===
; Name: draw_shared_hud
; Type: Subroutine
; Category: maze-and-actors
; Summary: Shared entry alias to draw_hud; Instructions uses nonzero B for its event descriptor, selected word groups use B=0 for a full row or B=1..7 for one column.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A selects HUD groups. B is zero for a full word, 1..7 for a changed column, or a nonzero event selector on Instructions with X pointing at its descriptor.
; Returns: None
; Clobbers: X, Y, U and condition codes. A, B and PAR5 are restored.
; Reads: STAGE and the selected source tile, mask or existing destination pixels as applicable.
; Writes: HUD_X, HUD_Y, HUD_COLOR, GIME_PAR5
; Side effects: None at the alias. Execution follows the target entry.
; Invariants: Assembly-time alias resolves directly to draw_hud.
; Other entry points: None
; === End ===
draw_shared_hud equ draw_hud
        lda     2,s                     ; Fetch stacked value at offset 2 for the next calculation.
        bita    #PRESENTATION_HUD_DRAW_PRIMARY ; Test the selected bits of #PRESENTATION_HUD_DRAW_PRIMARY without consuming the working value.
        beq     dhu_no_primary          ; Zero result from the #PRESENTATION_HUD_DRAW_PRIMARY test takes dhu_no_primary.
        jsr     asset_draw_top_hud      ; Draw the shared player score on every screen except demo, where its authored zero remains visible, then draw the committed TOP name and score.
        lda     #PRESENTATION_HUD_PART_VALUE_X ; Prepare #PRESENTATION_HUD_PART_VALUE_X for HUD tile column.
        sta     HUD_X                   ; Commit the prepared value to HUD tile column.
        lda     #PRESENTATION_HUD_PART_VALUE_Y ; Prepare #PRESENTATION_HUD_PART_VALUE_Y for HUD tile row.
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        lda     #TEXT_PART              ; Prepare #TEXT_PART for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lbsr    hud_active_stage        ; Read the active stage or the authored Instructions preview stage.
        jsr     asset_draw_part_value   ; Draw blank-or-hundreds followed by fixed two-digit part digits using existing immutable font tail.
        bsr     draw_vegetable_hud      ; Paint the current stage vegetable and its packed-decimal value in the HUD.
dhu_no_primary
        lda     2,s                     ; Fetch stacked value at offset 2 for the next calculation.
        bita    #PRESENTATION_HUD_DRAW_SPECIAL|PRESENTATION_HUD_DRAW_EXTRA ; Test the selected bits of #PRESENTATION_HUD_DRAW_SPECIAL|PRESENTATION_HUD_DRAW_EXTRA without consuming the working value.
        beq     dhu_no_words            ; Zero result from the #PRESENTATION_HUD_DRAW_SPECIAL|PRESENTATION_HUD_DRAW_EXTRA test takes dhu_no_words.
        anda    #PRESENTATION_HUD_DRAW_SPECIAL|PRESENTATION_HUD_DRAW_EXTRA ; Keep only bits allowed by #PRESENTATION_HUD_DRAW_SPECIAL|PRESENTATION_HUD_DRAW_EXTRA.
        ldb     1,s                     ; Fetch stacked value at offset 1 for the next calculation.
        jsr     draw_word_progress_hud  ; Save PAR5, map page $3D, call generated HUD_WORD_EXEC with A/B selection, and restore the exact caller mapping.
dhu_no_words
        lda     2,s                     ; Fetch stacked value at offset 2 for the next calculation.
        bita    #PRESENTATION_HUD_DRAW_LIVES ; Test the selected bits of #PRESENTATION_HUD_DRAW_LIVES without consuming the working value.
        beq     dhu_no_lives            ; Zero result from the #PRESENTATION_HUD_DRAW_LIVES test takes dhu_no_lives.
        jsr     draw_lives              ; Reconcile the visible reserve markers with the current life count.
dhu_no_lives
        lda     2,s                     ; Fetch stacked value at offset 2 for the next calculation.
        bita    #PRESENTATION_HUD_DRAW_MULTIPLIER ; Test the selected bits of #PRESENTATION_HUD_DRAW_MULTIPLIER without consuming the working value.
        beq     dhu_shared_done         ; Zero result from the #PRESENTATION_HUD_DRAW_MULTIPLIER test takes dhu_shared_done.
        jsr     draw_multiplier_hud     ; Repaint all three generated multiplier fields, showing the owner multiplier in blue and the other values gray; Instructions forces all three inactive.
dhu_shared_done
        puls    a                       ; Recover A for the next operation.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        puls    b                       ; Recover B for the next operation.
        puls    a                       ; Recover A for the next operation.
        rts                             ; Return to the caller.
dhu_event_tiles
; X points to one generated instruction event. Read its typed descriptors
; before the dynamic tile dispatcher maps PAR5 to graphic data.
        ldy     8,x                     ; Test X-relative field at 8 while loading the working value into Y.
        beq     dhu_shared_done         ; Zero result selects dhu_shared_done.
        ldb     10,x                    ; Test X-relative field at 10 while loading the working value into B.
        beq     dhu_event_single        ; Zero result selects dhu_event_single.
        lda     11,x                    ; Fetch X-relative field at 11 for the next calculation.
        pshs    a,y                     ; Keep A,Y on the stack across the next operation.
        leay    4,y                     ; Position Y at the Y-relative field at 4 for the following access.
        jsr     dynamic_dispatch        ; Resolve one generated tile descriptor to its native graphic or shared glyph painter.
        puls    b,y                     ; Recover B,Y for the next operation.
        jsr     dynamic_dispatch        ; Resolve one generated tile descriptor to its native graphic or shared glyph painter.
        bra     dhu_shared_done         ; Continue at dhu_shared_done with the current working state.
dhu_event_single
        ldb     11,x                    ; Fetch X-relative field at 11 for the next calculation.
        jsr     dynamic_dispatch        ; Resolve one generated tile descriptor to its native graphic or shared glyph painter.
        bra     dhu_shared_done         ; Continue at dhu_shared_done with the current working state.
        else
        lda     #6                      ; Prepare #6 for HUD tile row.
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        lda     #COLOR_LIGHT_GREEN      ; Prepare #COLOR_LIGHT_GREEN for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lda     #33                     ; Prepare #33 for HUD tile column.
        sta     HUD_X                   ; Commit the prepared value to HUD tile column.
        ldu     #SCORE_BCD              ; Use #SCORE_BCD as the U cursor base.
        lbsr    draw_bcd_line           ; Expand each packed BCD nibble into a consecutive HUD glyph.
        lda     #13                     ; Prepare #13 for HUD tile row.
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        lda     #COLOR_RED              ; Prepare red pen for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lda     #33                     ; Prepare #33 for HUD tile column.
        sta     HUD_X                   ; Commit the prepared value to HUD tile column.
        ldu     #HIGH_BCD               ; Use #HIGH_BCD as the U cursor base.
        lbsr    draw_bcd_line           ; Expand each packed BCD nibble into a consecutive HUD glyph.
        ldd     #$2701                  ; Prepare #$2701 for HUD tile column.
        std     HUD_X                   ; Commit the prepared value to HUD tile column.
        lda     #COLOR_BLUE             ; Prepare blue pen for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lda     STAGE                   ; Fetch current stage, 1..255 for the next calculation.
dhu_mod10
        cmpa    #10                     ; Check the working value against #10, retaining it for the selected path.
        blo     dhu_stage_digit         ; Below the unsigned bound from the #10 test takes dhu_stage_digit.
        suba    #10                     ; Subtract #10 in the working value.
        bra     dhu_mod10               ; Continue at dhu_mod10 with the current working state.
dhu_stage_digit
        lbsr    draw_hud_digit          ; Paint one digit at the HUD tile coordinates using the selected pen.
        endc
        ; Fall through: the vegetable renderer returns to draw_hud's caller.
        endc

; Display the stage vegetable at the destination generated from its authored
; marker (cell (33,3), sprite root (33,2)), followed by
; its four-digit 1000..9500 value at columns 36-39 on row 3.
; === Subroutine ===
; Name: draw_vegetable_hud
; Type: Subroutine
; Category: hud
; Summary: Paint the current stage vegetable and its packed-decimal value in the HUD.
; Deep dive: scores-turns-and-pause
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: STAGE, ENTITY_WORK and the selected source tile, mask or existing destination pixels as applicable.
; Writes: ENTITY_WORK, HUD_X, HUD_Y, HUD_COLOR, HUD_BCD_COUNT
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_vegetable_hud
        ifne COMPLETE_PROFILE
        lbsr    hud_active_stage        ; Read the active stage or the authored Instructions preview stage.
        else
        lda     STAGE                   ; Fetch current stage, 1..255 for the next calculation.
        endc
        cmpa    #18                     ; Check the working value against #18, retaining it for the selected path.
        bls     dvh_stage_ok            ; At or below the unsigned bound from the #18 test takes dvh_stage_ok.
        lda     #18                     ; Use 18 as the immediate value for the following calculation.
dvh_stage_ok
        deca                            ; Count the current item against the loop limit in A.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
        ifne ADAPTIVE_RENDERING
        ldx     #PRESENTATION_HUD_VEGETABLE_ICON_DST ; Use #PRESENTATION_HUD_VEGETABLE_ICON_DST as the X cursor base.
        bsr     draw_vegetable_fb       ; Draw vegetable index 0..17 at BACK destination X using page-$39 sparse streams and restore caller PAR5.
        else
        ldb     #PACKED_SPRITE_SIZE     ; Select the PACKED_SPRITE_SIZE-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by PACKED_SPRITE_SIZE to obtain a word-sized offset in D.
        leay    vegetable_sprites,pcr   ; Locate vegetable_sprites without depending on its final assembled address.
        leay    d,y                     ; Position Y at the D-indexed entry at Y for the following access.
        ldx     #PRESENTATION_HUD_VEGETABLE_ICON_DST ; Use #PRESENTATION_HUD_VEGETABLE_ICON_DST as the X cursor base.
        leau    sprite_attr0_pairs,pcr  ; Locate sprite_attr0_pairs without depending on its final assembled address.
        lbsr    blit_packed_sprite      ; Expand a 16-by-16 native 2-bit sprite and merge visible pixels into packed BACK.
        endc

        ifne COMPLETE_PROFILE
        lda     ENTITY_WORK             ; Fetch remaining entity iterations for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        leax    vegetable_values,pcr    ; Locate vegetable_values without depending on its final assembled address.
        leax    a,x                     ; Position X at the A-indexed entry at X for the following access.
        ldy     #PRESENTATION_HUD_VEGETABLE_VALUE_DST ; Use #PRESENTATION_HUD_VEGETABLE_VALUE_DST as the Y cursor base.
        ldb     #TEXT_BONUS             ; Select #TEXT_BONUS for the next operation.
        jmp     PRES_MODULE_DRAW_SCORE_SHORT ; Transfer control to PRES_MODULE_DRAW_SCORE_SHORT.
        else
        lda     ENTITY_WORK             ; Fetch remaining entity iterations for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        leau    vegetable_values,pcr    ; Locate vegetable_values without depending on its final assembled address.
        leau    a,u                     ; Position U at the A-indexed entry at U for the following access.
        lda     #PRESENTATION_HUD_VEGETABLE_VALUE_X ; Prepare #PRESENTATION_HUD_VEGETABLE_VALUE_X for HUD tile column.
        sta     HUD_X                   ; Commit the prepared value to HUD tile column.
        lda     #PRESENTATION_HUD_VEGETABLE_VALUE_Y ; Prepare #PRESENTATION_HUD_VEGETABLE_VALUE_Y for HUD tile row.
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        lda     #COLOR_GREEN            ; Prepare green pen for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        lda     #2                      ; Prepare #2 for remaining packed BCD bytes.
        sta     HUD_BCD_COUNT           ; Commit the prepared value to remaining packed BCD bytes.
        bra     dbl_byte                ; Continue at dbl_byte with the current working state.
        endc

; === Table ===
; Name: vegetable_values
; Type: Table
; Category: hud
; Summary: Packed BCD score values indexed by zero-based stage vegetable.
; Deep dive: scores-turns-and-pause
; Reads: draw_vegetable_hud
; Writes: None
; Side effects: None
; Invariants: Packed BCD score values indexed by zero-based stage vegetable.
; === End ===
vegetable_values
        fdb     $1000,$1500,$2000,$2500,$3000,$3500
        fdb     $4000,$4500,$5000,$5500,$6000,$6500
        fdb     $7000,$7500,$8000,$8500,$9000,$9500

; === Table ===
; Name: VEGETABLE_SPARSE_INDEX
; Type: Table
; Category: asset-rendering
; Summary: Page-$39 index of sparse vegetable stream pointers by stage vegetable.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_vegetable_fb
; Writes: None
; Side effects: None
; Invariants: Page-$39 index of sparse vegetable stream pointers by stage vegetable.
; === End ===
VEGETABLE_SPARSE_INDEX equ $AFB6
; Inputs: A = 0..17 vegetable index, X = BACK framebuffer destination.
; Preserves caller GIME_PAR5 across the temporary page-$39 sparse decode.
; === Subroutine ===
; Name: draw_vegetable_fb
; Type: Subroutine
; Category: hud
; Summary: Draw vegetable index 0..17 at BACK destination X using page-$39 sparse streams and restore caller PAR5.
; Deep dive: scores-turns-and-pause
; Arguments: A = vegetable index 0..17, X = BACK destination.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: GIME_PAR5 and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GIME_PAR5
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_vegetable_fb
        ldb     GIME_PAR5               ; Fetch PAR5 bank at $A000-$BFFF for the next calculation.
        pshs    b                       ; Keep B on the stack across the next operation.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
; @audit-use {"id":"vegetable-stage-index","symbol":"VEGETABLE_SPARSE_INDEX","requires_symbol":"VEGETABLE_SPARSE_INDEX"}
        ldu     #VEGETABLE_SPARSE_INDEX ; Use #VEGETABLE_SPARSE_INDEX as the U cursor base.
        leau    d,u                     ; Position U at the D-indexed entry at U for the following access.
        lda     #PRESENTATION_PAYLOAD_PAGE ; Prepare #PRESENTATION_PAYLOAD_PAGE for PAR5 bank at $A000-$BFFF.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        ldu     1,u                     ; Fetch U-relative field at 1 for the next calculation.
        jsr     PRESENTATION_MODULE_DRAW ; Invoke PRESENTATION_MODULE_DRAW.
        puls    a                       ; Recover A for the next operation.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        rts                             ; Return to the caller.

        ifeq COMPLETE_PROFILE
; === Subroutine ===
; Name: draw_bcd_line
; Type: Subroutine
; Category: hud
; Summary: Expand each packed BCD nibble into a consecutive HUD glyph.
; Deep dive: scores-turns-and-pause
; Arguments: U = source of three packed BCD bytes, HUD_X/Y and HUD_COLOR select the destination.
; Returns: U advances across the score and HUD_X advances six cells.
; Clobbers: A, B, X, Y, U and CC.
; Reads: HUD_X, HUD_BCD_BYTE, HUD_BCD_COUNT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: HUD_BCD_COUNT, HUD_BCD_BYTE, HUD_X
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_bcd_line
        lda     #3                      ; Prepare #3 for remaining packed BCD bytes.
        sta     HUD_BCD_COUNT           ; Commit the prepared value to remaining packed BCD bytes.
dbl_byte
        lda     ,u+                     ; Fetch U stream, advancing 1 byte for the next store.
        sta     HUD_BCD_BYTE            ; Commit the prepared value to packed score or letter bits.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        ifne COMPLETE_PROFILE
        jsr     draw_hud_digit          ; Paint one digit at the HUD tile coordinates using the selected pen.
        else
        bsr     draw_hud_digit          ; Paint one digit at the HUD tile coordinates using the selected pen.
        endc
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        lda     HUD_BCD_BYTE            ; Fetch packed score or letter bits for the next calculation.
        anda    #$0F                    ; Keep only the low pixel nibble.
        ifne COMPLETE_PROFILE
        jsr     draw_hud_digit          ; Paint one digit at the HUD tile coordinates using the selected pen.
        else
        bsr     draw_hud_digit          ; Paint one digit at the HUD tile coordinates using the selected pen.
        endc
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        dec     HUD_BCD_COUNT           ; Count down remaining packed BCD bytes, zero marks completion.
        bne     dbl_byte                ; Repeat dbl_byte while the counter or cursor has work remaining.
        rts                             ; Return to the caller.
        endc

; A=digit 0..9. HUD_X/HUD_Y/HUD_COLOR select destination and colour.
        ifne COMPLETE_PROFILE
; === Subroutine ===
; Name: draw_hud_digit
; Type: Subroutine
; Category: hud
; Summary: Paint one digit at the HUD tile coordinates using the selected pen.
; Deep dive: scores-turns-and-pause
; Arguments: A = compact glyph index. HUD_X/Y and HUD_COLOR select destination and colour.
; Returns: None
; Clobbers: A, B, X, Y and CC.
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: None at the alias. Execution follows the target entry.
; Invariants: Assembly-time alias resolves directly to asset_draw_hud_digit.
; Other entry points: None
; === End ===
draw_hud_digit equ asset_draw_hud_digit
; === Subroutine ===
; Name: draw_recolored_map_tile
; Type: Subroutine
; Category: maze-and-actors
; Summary: Paint the authored HUD glyph at the current cell using the selected colour.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: HUD_X/Y select the cell and HUD_COLOR supplies the replacement pen.
; Returns: None
; Clobbers: A, B, X, Y and CC.
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: None at the alias. Execution follows the target entry.
; Invariants: Assembly-time alias resolves directly to asset_draw_recolored_map_tile.
; Other entry points: None
; === End ===
draw_recolored_map_tile equ asset_draw_recolored_map_tile
draw_text_at_y equ asset_draw_text_at_y
        else

; === Subroutine ===
; Name: draw_hud_digit
; Type: Subroutine
; Category: hud
; Summary: Paint one digit at the HUD tile coordinates using the selected pen.
; Deep dive: scores-turns-and-pause
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_hud_digit
        ldb     #HUD_DIGIT_SIZE         ; Select the HUD_DIGIT_SIZE-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by HUD_DIGIT_SIZE to obtain a word-sized offset in D.
        leay    hud_digit_tiles,pcr     ; Locate hud_digit_tiles without depending on its final assembled address.
        bra     drmt_recolour           ; Continue at drmt_recolour with the current working state.

; Recolour the authored non-Black pixels at HUD_X,HUD_Y with HUD_COLOR.
; === Subroutine ===
; Name: draw_recolored_map_tile
; Type: Subroutine
; Category: maze-and-actors
; Summary: Paint the authored HUD glyph at the current cell using the selected colour.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: HUD_Y, HUD_X, HUD_BYTE, HUD_COLOR, HUD_WIDTH, HUD_COUNT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: HUD_COUNT, HUD_WIDTH, HUD_BYTE
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_recolored_map_tile
        lda     HUD_Y                   ; Fetch HUD tile row for the next calculation.
        ldb     #40                     ; Select the 40-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 40 to obtain a word-sized offset in D.
        addb    HUD_X                   ; Accumulate HUD tile column in the working value.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        leay    screen_map,pcr          ; Locate screen_map without depending on its final assembled address.
        ldb     d,y                     ; Fetch D-indexed entry at Y for the next calculation.
        clra                            ; Start the next calculation or result with A cleared.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        leay    screen_tiles,pcr        ; Locate screen_tiles without depending on its final assembled address.
drmt_recolour
        leay    d,y                     ; Position Y at the D-indexed entry at Y for the following access.
        lda     HUD_Y                   ; Fetch HUD tile row for the next calculation.
        ldb     #5                      ; Select the 5-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 5 to obtain a word-sized offset in D.
        tfr     b,a                     ; Carry the working value in B forward in A.
        clrb                            ; Start the next calculation or result with B cleared.
        addd    #FB_VIRT                ; Accumulate virtual framebuffer base in the working value.
        tfr     d,x                     ; Carry the working value in D forward in X.
        clra                            ; Start the next calculation or result with A cleared.
        ldb     HUD_X                   ; Fetch HUD tile column for the next calculation.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     #8                      ; Prepare #8 for byte/row loop scratch.
        sta     HUD_COUNT               ; Commit the prepared value to byte/row loop scratch.
dhd_row
        lda     #4                      ; Prepare #4 for packed-byte loop scratch.
        sta     HUD_WIDTH               ; Commit the prepared value to packed-byte loop scratch.
dhd_byte
        lda     ,y+                     ; Fetch Y stream, advancing 1 byte for the next store.
        sta     HUD_BYTE                ; Commit the prepared value to saved packed glyph byte.
        clra                            ; Start the next calculation or result with A cleared.
        ldb     HUD_BYTE                ; Fetch saved packed glyph byte for the next calculation.
        bitb    #$F0                    ; Test the selected bits of #$F0 without consuming the working value.
        beq     dhd_low                 ; Zero result from the #$F0 test takes dhd_low.
        lda     HUD_COLOR               ; Fetch glyph palette pen for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
dhd_low
        bitb    #$0F                    ; Test the selected bits of #$0F without consuming the working value.
        beq     dhd_store               ; Zero result from the #$0F test takes dhd_store.
        ora     HUD_COLOR               ; Combine the current bits with glyph palette pen.
dhd_store
        sta     ,x+                     ; Commit the prepared pixel or record data to the X stream, advancing 1 byte.
        dec     HUD_WIDTH               ; Count down packed-byte loop scratch, zero marks completion.
        bne     dhd_byte                ; Repeat dhd_byte while the counter or cursor has work remaining.
        leax    156,x                   ; Skip the rest of the 160-byte scanline after four packed bytes.
        dec     HUD_COUNT               ; Count down byte/row loop scratch, zero marks completion.
        bne     dhd_row                 ; Repeat dhd_row while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

        endc

        ifne COMPLETE_PROFILE
; DOC-002 source-contract mirror contract asset_draw_part_value profile=render: Draw blank-or-hundreds followed by fixed two-digit part digits using existing immutable font tail.
; === Subroutine ===
; Name: asset_draw_part_value
; Type: Subroutine
; Category: asset-rendering
; Summary: Draw blank-or-hundreds followed by fixed two-digit part digits using existing immutable font tail.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
asset_draw_part_value
        clrb                            ; Start the next calculation or result with B cleared.
asset_part_hundreds
        cmpa    #100                    ; Check the working value against #100, retaining it for the selected path.
        blo     asset_part_finish       ; Below the unsigned bound from the #100 test takes asset_part_finish.
        suba    #100                    ; Subtract #100 in the working value.
        incb                            ; Advance the byte index or count in B.
        bra     asset_part_hundreds     ; Continue at asset_part_hundreds with the current working state.
asset_part_finish
        jmp     asset_part_digits       ; Tail-call to compose the hundreds or blank glyph followed by the stage's two trailing digits.
        endc

; === Subroutine ===
; Name: draw_lives
; Type: Subroutine
; Category: hud
; Summary: Reconcile the visible reserve markers with the current life count.
; Deep dive: scores-turns-and-pause
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENTITY_WORK, PRES_SCREEN, LIVES and the selected source tile, mask or existing destination pixels as applicable.
; Writes: ENTITY_WORK, HUD_X, HUD_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_lives
        ifne COMPLETE_PROFILE
        clr     ENTITY_WORK             ; Reset remaining entity iterations to its zero state.
dl_marker
        lda     ENTITY_WORK             ; Fetch remaining entity iterations for the next calculation.
        jsr     life_marker_position    ; Map reserve slots 0-11 to authored HUD tile roots; write HUD_X and HUD_Y only.
        lda     ENTITY_WORK             ; Fetch remaining entity iterations for the next calculation.
        ldb     PRES_SCREEN             ; Fetch PRES_SCREEN for the next calculation.
        cmpb    #PRESENTATION_MAP_INSTRUCTIONS ; Check the working value against #PRESENTATION_MAP_INSTRUCTIONS, retaining it for the selected path.
        beq     dl_erase                ; Zero result from the #PRESENTATION_MAP_INSTRUCTIONS test takes dl_erase.
        cmpa    LIVES                   ; Check the working value against reserve lives after the active player enters, retaining it for the selected path.
        bhs     dl_erase                ; At or above the unsigned bound from the reserve lives after the active player enters test takes dl_erase.
        bsr     draw_life_marker        ; Paint a two-by-two reserve marker from the authored HUD quarters.
        bra     dl_next                 ; Continue at dl_next with the current working state.
dl_erase
        bsr     clear_life_marker       ; Replace one reserve marker rectangle with black pixels.
dl_next
        inc     ENTITY_WORK             ; Advance remaining entity iterations, record the new state.
        lda     ENTITY_WORK             ; Fetch remaining entity iterations for the next calculation.
        cmpa    #MAX_RESERVE_LIVES      ; Check the working value against #MAX_RESERVE_LIVES, retaining it for the selected path.
        blo     dl_marker               ; Below the unsigned bound from the #MAX_RESERVE_LIVES test takes dl_marker.
        rts                             ; Return to the caller.
        else
        clr     ENTITY_WORK             ; Reset remaining entity iterations to its zero state.
dl_marker
        lda     ENTITY_WORK             ; Fetch remaining entity iterations for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        adda    #33                     ; Accumulate #33 in the working value.
        sta     HUD_X                   ; Commit the prepared value to HUD tile column.
        lda     #21                     ; Prepare #21 for HUD tile row.
        sta     HUD_Y                   ; Commit the prepared value to HUD tile row.
        lda     ENTITY_WORK             ; Fetch remaining entity iterations for the next calculation.
        cmpa    LIVES                   ; Check the working value against reserve lives after the active player enters, retaining it for the selected path.
        bhs     dl_erase                ; At or above the unsigned bound from the reserve lives after the active player enters test takes dl_erase.
        bsr    draw_life_marker         ; Paint a two-by-two reserve marker from the authored HUD quarters.
        bra     dl_next                 ; Continue at dl_next with the current working state.
dl_erase
        bsr    clear_life_marker        ; Replace one reserve marker rectangle with black pixels.
dl_next
        inc     ENTITY_WORK             ; Advance remaining entity iterations, record the new state.
        lda     ENTITY_WORK             ; Fetch remaining entity iterations for the next calculation.
        cmpa    #3                      ; Check the working value against #3, retaining it for the selected path.
        blo     dl_marker               ; Below the unsigned bound from the #3 test takes dl_marker.
        rts                             ; Return to the caller.
        endc

; === Subroutine ===
; Name: clear_life_marker
; Type: Subroutine
; Category: hud
; Summary: Replace one reserve marker rectangle with black pixels.
; Deep dive: scores-turns-and-pause
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: HUD_COUNT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: HUD_COUNT
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
clear_life_marker
        bsr     hud_fb_address          ; Convert HUD tile coordinates to the first packed framebuffer byte in X.
        lda     #16                     ; Prepare #16 for byte/row loop scratch.
        sta     HUD_COUNT               ; Commit the prepared value to byte/row loop scratch.
clm_row
        ldd     #0                      ; Prepare #0 for X stream, advancing 2 bytes.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        leax    152,x                   ; Skip the rest of the scanline after eight packed sprite bytes.
        dec     HUD_COUNT               ; Count down byte/row loop scratch, zero marks completion.
        bne     clm_row                 ; Repeat clm_row while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; DOC-002 source-contract mirror contract hud_fb_address profile=render: Compute the framebuffer destination selected by HUD_X and HUD_Y.
; === Subroutine ===
; Name: hud_fb_address
; Type: Subroutine
; Category: hud
; Summary: Convert HUD tile coordinates to the first packed framebuffer byte in X.
; Deep dive: scores-turns-and-pause
; Arguments: HUD_X/Y select an 8-pixel tile position.
; Returns: X = first packed framebuffer byte of that tile.
; Clobbers: A, B, X and CC.
; Reads: HUD_Y, HUD_X
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
hud_fb_address
        lda     HUD_Y                   ; Fetch HUD tile row for the next calculation.
        ldb     #5                      ; Select the 5-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 5 to obtain a word-sized offset in D.
        tfr     b,a                     ; Carry the working value in B forward in A.
        clrb                            ; Start the next calculation or result with B cleared.
        addd    #FB_VIRT                ; Accumulate virtual framebuffer base in the working value.
        tfr     d,x                     ; Carry the working value in D forward in X.
        clra                            ; Start the next calculation or result with A cleared.
        ldb     HUD_X                   ; Fetch HUD tile column for the next calculation.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: draw_life_marker
; Type: Subroutine
; Category: hud
; Summary: Paint a two-by-two reserve marker from the authored HUD quarters.
; Deep dive: scores-turns-and-pause
; Arguments: HUD_X/Y identify the destination tile root.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: screen_map, HUD_X, HUD_Y and the selected source tile, mask or existing destination pixels as applicable.
; Writes: HUD_X, HUD_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_life_marker
        ifne COMPLETE_PROFILE
; The authored marker quarters exist only at the bottom-left HUD root.
; Read those fixed source cells while keeping each requested destination.
        ldb     screen_map+873          ; Fetch screen_map+873 for the next calculation.
        bsr     draw_hud_tile           ; Resolve and copy one authored opaque tile at the HUD tile coordinates.
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        ldb     screen_map+874          ; Fetch screen_map+874 for the next calculation.
        bsr     draw_hud_tile           ; Resolve and copy one authored opaque tile at the HUD tile coordinates.
        dec     HUD_X                   ; Count down HUD tile column, zero marks completion.
        inc     HUD_Y                   ; Advance HUD tile row, record the new state.
        ldb     screen_map+913          ; Fetch screen_map+913 for the next calculation.
        bsr     draw_hud_tile           ; Resolve and copy one authored opaque tile at the HUD tile coordinates.
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        ldb     screen_map+914          ; Fetch screen_map+914 for the next calculation.
        bsr     draw_hud_tile           ; Resolve and copy one authored opaque tile at the HUD tile coordinates.
        else
        bsr     draw_authored_hud_tile  ; Resolve one HUD tile from screen_map at HUD_X/Y for the legacy life-marker painter.
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        bsr     draw_authored_hud_tile  ; Resolve one HUD tile from screen_map at HUD_X/Y for the legacy life-marker painter.
        dec     HUD_X                   ; Count down HUD tile column, zero marks completion.
        inc     HUD_Y                   ; Advance HUD tile row, record the new state.
        bsr     draw_authored_hud_tile  ; Resolve one HUD tile from screen_map at HUD_X/Y for the legacy life-marker painter.
        inc     HUD_X                   ; Advance HUD tile column, record the new state.
        bsr     draw_authored_hud_tile  ; Resolve one HUD tile from screen_map at HUD_X/Y for the legacy life-marker painter.
        endc
        rts                             ; Return to the caller.

        ifeq COMPLETE_PROFILE
; === Subroutine ===
; Name: draw_authored_hud_tile
; Type: Subroutine
; Category: maze-and-actors
; Summary: Resolve one HUD tile from screen_map at HUD_X/Y for the legacy life-marker painter.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: HUD_Y, HUD_X and the selected source tile, mask or existing destination pixels as applicable.
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_authored_hud_tile
        lda     HUD_Y                   ; Fetch HUD tile row for the next calculation.
        ldb     #40                     ; Select the 40-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 40 to obtain a word-sized offset in D.
        addb    HUD_X                   ; Accumulate HUD tile column in the working value.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        leay    screen_map,pcr          ; Locate screen_map without depending on its final assembled address.
        ldb     d,y                     ; Fetch D-indexed entry at Y for the next store.
        endc
; === Subroutine ===
; Name: draw_hud_tile
; Type: Subroutine
; Category: hud
; Summary: Resolve and copy one authored opaque tile at the HUD tile coordinates.
; Deep dive: scores-turns-and-pause
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: DRAW_TILE and the selected source tile, mask or existing destination pixels as applicable.
; Writes: DRAW_TILE
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_hud_tile
        stb     DRAW_TILE               ; Commit the prepared value to tile ID for draw_cell_tile.
        bsr     hud_fb_address          ; Convert HUD tile coordinates to the first packed framebuffer byte in X.
        ldb     DRAW_TILE               ; Fetch tile ID for draw_cell_tile for the next calculation.
        lda     DRAW_TILE               ; Fetch tile ID for draw_cell_tile for the next calculation.
        ldb     #32                     ; Select the 32-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 32 to obtain a word-sized offset in D.
        leay    screen_tiles,pcr        ; Locate screen_tiles without depending on its final assembled address.
        leay    d,y                     ; Position Y at the D-indexed entry at Y for the following access.
        lbsr    blit_tile               ; Copy an opaque 8-by-8 packed tile into the current framebuffer.
        rts                             ; Return to the caller.

;==============================================================================
; init_maze_state — copy immutable maze cells to writable game-state RAM.
;
; Inputs:
;   None
;
; Returns:
;   X, Y, U, A, CC — undefined
;
; Side effects:
;   Writes 576 bytes at MAZE_STATE.
;==============================================================================
; === Subroutine ===
; Name: init_maze_state
; Type: Subroutine
; Category: maze-and-actors
; Summary: Initialize maze state.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: None
; Returns: None
; Clobbers: A, X, Y, U and CC.
; Reads: Immutable maze_cells bytes.
; Writes: The 576-byte MAZE_STATE buffer.
; Side effects: None.
; Invariants: Game-state page $34 is visible through PAR5.
; Other entry points: None
; === End ===
init_maze_state
        leax    maze_cells,pcr          ; Locate maze_cells without depending on its final assembled address.
        ldy     #MAZE_STATE             ; Use #MAZE_STATE as the Y cursor base.
ims_copy
        lda     ,x+                     ; Fetch X stream, advancing 1 byte for the next store.
        sta     ,y+                     ; Store the prepared field at the Y stream, advancing 1 byte.
        cmpy    #MAZE_STATE+576         ; Check the working value against #MAZE_STATE+576, retaining it for the selected path.
        blo     ims_copy                ; Below the unsigned bound from the #MAZE_STATE+576 test takes ims_copy.
        rts                             ; Return to the caller.

;==============================================================================
; Randomized stage objects. Each four-byte record is x,y,type,mask index.
;==============================================================================
; === Subroutine ===
; Name: init_entities
; Type: Subroutine
; Category: maze-and-actors
; Summary: Initialize entities.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
init_entities
        ifne COMPLETE_PROFILE
        lda     <$A7             ; Level Start context: zero is unattended Demo
        beq     ie_setup                ; Zero result: initialize the stage inventory mode before quota selection.
; === Subroutine ===
; Name: init_entities_live
; Type: Subroutine
; Category: maze-and-actors
; Summary: Initialize stage entities using the selected live skull rule.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: MENU_SKULL_MODE
; Writes: SKULLS_LEFT
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
init_entities_live
        lda     MENU_SKULL_MODE         ; Fetch MENU_SKULL_MODE for the next store.
; Initialize the stage inventory mode before quota selection.
ie_setup
        sta     SKULLS_LEFT             ; Commit the prepared value to SKULLS_LEFT.
        else
; === Subroutine ===
; Name: init_entities_live
; Type: Subroutine
; Category: maze-and-actors
; Summary: Initialize stage entities using the selected live skull rule.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: MAZE_STATE, DOTS_LEFT, STAGE, SKULLS_LEFT, ENTITY_WORK, ENTITY_TOTAL
; Writes: ENTITY_TOTAL, ENTITY_CACHE_COLOR, BONUS_LEFT, MAZE_STATE, DOTS_LEFT, SKULLS_LEFT, ENTITY_WORK, ENTITY_TYPE, ENTITY_VARIANT, ENTITY_Y, SPECIAL_BITS, EXTRA_BITS, BONUS_COLOR, BONUS_TIMER, ENTITY_COUNT
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
init_entities_live
        endc
        clr     ENTITY_TOTAL            ; Reset total records allocated this stage to its zero state.
        clr     ENTITY_CACHE_COLOR      ; Reset 0 invalid to its zero state.
        lda     #6                      ; Prepare #6 for uncollected hearts and letters.
        sta     BONUS_LEFT              ; Commit the prepared value to uncollected hearts and letters.
        ifne    FEAT011_FIXTURE
        ; Reserve cell (10,18) = index 442 ($01BA) for deterministic OBJECT_E.
        lda     MAZE_STATE+442          ; Fetch MAZE_STATE+442 for the next calculation.
        anda    #$7F                    ; Keep only bits allowed by #$7F.
        sta     MAZE_STATE+442          ; Commit the prepared value to MAZE_STATE+442.
        dec     DOTS_LEFT               ; Count down remaining flowers in this stage, zero marks completion.
        endc
        lda     STAGE                   ; Fetch current stage, 1..255 for the next calculation.
        ldb     #2                      ; Use 2 as the immediate value for the following calculation.
        leax    ie_skull_thresholds,pcr ; Locate ie_skull_thresholds without depending on its final assembled address.
; Resolve the stage skull quota against increasing thresholds.
ie_quota
        cmpa    ,x+                     ; Check the working value against X stream, advancing 1 byte, retaining it for the selected path.
        blo     ie_place_skulls         ; Below the unsigned bound from the X stream, advancing 1 byte test takes ie_place_skulls.
        incb                            ; Advance the byte index or count in B.
        cmpb    #6                      ; Check the working value against #6, retaining it for the selected path.
        blo     ie_quota                ; Below the unsigned bound: resolve the stage skull quota against increasing thresholds.
ie_place_skulls
        tfr     b,a                     ; Carry the working value in B forward in A.
        ifne COMPLETE_PROFILE
        tst     SKULLS_LEFT             ; Check whether SKULLS_LEFT before choosing a path.
        beq     ie_arcade               ; Zero result: place the original randomized skull records.
        sta     SKULLS_LEFT             ; Commit the prepared value to SKULLS_LEFT.
        sta     ENTITY_TOTAL            ; Commit the prepared value to total records allocated this stage.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        ldx     #ENTITY_TABLE           ; Use #ENTITY_TABLE as the X cursor base.
; Clear the leading unspent skull records.
ie_reserve
        clr     ,x+                     ; Reset X stream, advancing 1 byte to its zero state.
        decb                            ; Count the current item against the loop limit in B.
        bne     ie_reserve              ; Nonzero result: clear the leading unspent skull records.
        bra     ie_hearts               ; Continue: continue with the shared six hearts and letters.
; Place the original randomized skull records.
ie_arcade
        endc
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
ie_skull_loop
        lda     #ENTITY_SKULL           ; Select #ENTITY_SKULL for the next operation.
        ldb     #OBJECT_SKULL           ; Select #OBJECT_SKULL for the next operation.
        bsr     place_entity            ; Choose an unused legal cell and install one entity record in the active stage.
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     ie_skull_loop           ; Repeat ie_skull_loop while the counter or cursor has work remaining.
; Continue with the shared six hearts and letters.
ie_hearts
        lda     #3                      ; Prepare #3 for remaining entity iterations.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
ie_heart_loop
        lda     #ENTITY_HEART           ; Select #ENTITY_HEART for the next operation.
        ldb     #OBJECT_HEART           ; Select #OBJECT_HEART for the next operation.
        bsr     place_entity            ; Choose an unused legal cell and install one entity record in the active stage.
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     ie_heart_loop           ; Repeat ie_heart_loop while the counter or cursor has work remaining.

        ; One letter from X/T/R.
        lbsr    rng_next                ; Advance the nonzero 16-bit placement feedback register and return the new value in D.
ie_xtr_mod
        cmpb    #3                      ; Check the working value against #3, retaining it for the selected path.
        blo     ie_xtr_pick             ; Below the unsigned bound from the #3 test takes ie_xtr_pick.
        subb    #3                      ; Subtract #3 in the working value.
        bra     ie_xtr_mod              ; Continue at ie_xtr_mod with the current working state.
ie_xtr_pick
        leax    letter_xtr,pcr          ; Locate letter_xtr without depending on its final assembled address.
        ldb     b,x                     ; Fetch B-indexed entry at X for the next calculation.
        lda     #ENTITY_LETTER          ; Select #ENTITY_LETTER for the next operation.
        bsr     place_entity            ; Choose an unused legal cell and install one entity record in the active stage.

        ; One letter from S/P/C/I/L.
        lbsr    rng_next                ; Advance the nonzero 16-bit placement feedback register and return the new value in D.
ie_spcil_mod
        cmpb    #5                      ; Check the working value against #5, retaining it for the selected path.
        blo     ie_spcil_pick           ; Below the unsigned bound from the #5 test takes ie_spcil_pick.
        subb    #5                      ; Subtract #5 in the working value.
        bra     ie_spcil_mod            ; Continue at ie_spcil_mod with the current working state.
ie_spcil_pick
        leax    letter_spcil,pcr        ; Locate letter_spcil without depending on its final assembled address.
        ldb     b,x                     ; Fetch B-indexed entry at X for the next calculation.
        lda     #ENTITY_LETTER          ; Select #ENTITY_LETTER for the next operation.
        bsr     place_entity            ; Choose an unused legal cell and install one entity record in the active stage.

        ifne    FEAT011_FIXTURE
        ; Non-release FEAT-011 fixture: deterministic OBJECT_E at cell (10,18).
        lda     #ENTITY_LETTER          ; Prepare #ENTITY_LETTER for ENTITY_TYPE.
        sta     ENTITY_TYPE             ; Commit the prepared value to ENTITY_TYPE.
        lda     #OBJECT_E               ; Prepare #OBJECT_E for ENTITY_VARIANT.
        sta     ENTITY_VARIANT          ; Commit the prepared value to ENTITY_VARIANT.
        lda     #18                     ; Prepare #18 for ENTITY_Y.
        sta     ENTITY_Y                ; Commit the prepared value to ENTITY_Y.
        ldb     #10                     ; Use 10 as the immediate value for the following calculation.
        bsr     pe_coordinates          ; Store the reduced cell column and append the completed entity record.
        ifeq    FEAT011_FIXTURE-1
        lda     #$7B                    ; Prepare #$7B for collected SPECIAL letters, bit per HUD position.
        sta     SPECIAL_BITS            ; Commit the prepared value to collected SPECIAL letters, bit per HUD position.
        clr     EXTRA_BITS              ; Reset collected EXTRA letters, bit per HUD position to its zero state.
        lda     #COLOR_RED              ; Select red pen for the next operation.
        else
        clr     SPECIAL_BITS            ; Reset collected SPECIAL letters, bit per HUD position to its zero state.
        lda     #$1E                    ; Prepare #$1E for collected EXTRA letters, bit per HUD position.
        sta     EXTRA_BITS              ; Commit the prepared value to collected EXTRA letters, bit per HUD position.
        lda     #COLOR_YELLOW           ; Prepare yellow pen for active bonus colour.
        endc
        sta     BONUS_COLOR             ; Commit the prepared value to active bonus colour.
        ldd     #$FFFF                  ; Prepare #$FFFF for bonus colour countdown.
        std     BONUS_TIMER             ; Commit the prepared value to bonus colour countdown.
        else
        ; One letter from E/A.
        bsr     rng_next                ; Advance the nonzero 16-bit placement feedback register and return the new value in D.
        andb    #1                      ; Keep only bits allowed by #1.
        leax    letter_ea,pcr           ; Locate letter_ea without depending on its final assembled address.
        ldb     b,x                     ; Fetch B-indexed entry at X for the next calculation.
        lda     #ENTITY_LETTER          ; Select #ENTITY_LETTER for the next operation.
        bsr     place_entity            ; Choose an unused legal cell and install one entity record in the active stage.
        endc
        lda     ENTITY_TOTAL            ; Fetch total records allocated this stage for the next store.
        sta     ENTITY_COUNT            ; Commit the prepared value to active entity-table record count.
        lbsr    build_gate_entity_lists ; Precompute each gate's affected bounds and sparse entity replay records.
        lbsr    erase_entity_footprints ; Restore authored cell pixels beneath every placed entity before runtime overlays are composed.
        rts                             ; Return to the caller.

; === Table ===
; Name: ie_skull_thresholds
; Type: Table
; Category: entities
; Summary: Stage thresholds controlling the live skull quota.
; Deep dive: maze-gates-and-enemy-motion
; Reads: init_entities_live
; Writes: None
; Side effects: None
; Invariants: Stage thresholds controlling the live skull quota.
; === End ===
ie_skull_thresholds
        fcb     2,5,9,18
; === Table ===
; Name: letter_xtr
; Type: Table
; Category: entities
; Summary: Mask indices for the letters unique to EXTRA.
; Deep dive: maze-gates-and-enemy-motion
; Reads: init_entities
; Writes: None
; Side effects: None
; Invariants: Mask indices for the letters unique to EXTRA.
; === End ===
letter_xtr
        fcb     OBJECT_X,OBJECT_T,OBJECT_R
; === Table ===
; Name: letter_spcil
; Type: Table
; Category: entities
; Summary: Mask indices for the letters unique to SPECIAL.
; Deep dive: maze-gates-and-enemy-motion
; Reads: init_entities
; Writes: None
; Side effects: None
; Invariants: Mask indices for the letters unique to SPECIAL.
; === End ===
letter_spcil
        fcb     OBJECT_S,OBJECT_P,OBJECT_C,OBJECT_I,OBJECT_L
; === Table ===
; Name: letter_ea
; Type: Table
; Category: entities
; Summary: Mask indices for E and A, shared by both words.
; Deep dive: maze-gates-and-enemy-motion
; Reads: init_entities
; Writes: None
; Side effects: None
; Invariants: Mask indices for E and A, shared by both words.
; === End ===
letter_ea
        fcb     OBJECT_E,OBJECT_A

; A=entity type, B=object-mask index.
; === Subroutine ===
; Name: place_entity
; Type: Subroutine
; Category: maze-and-actors
; Summary: Choose an unused legal cell and install one entity record in the active stage.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: DOTS_LEFT, ENTITY_Y
; Writes: ENTITY_TYPE, ENTITY_VARIANT, DOTS_LEFT, ENTITY_Y
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
place_entity
        sta     ENTITY_TYPE             ; Commit the prepared value to ENTITY_TYPE.
        stb     ENTITY_VARIANT          ; Commit the prepared value to ENTITY_VARIANT.
pe_retry
        bsr     rng_next                ; Advance the nonzero 16-bit placement feedback register and return the new value in D.
pe_reduce
        cmpd    #576                    ; Check the working value against #576, retaining it for the selected path.
        blo     pe_candidate            ; Below the unsigned bound from the #576 test takes pe_candidate.
        subd    #576                    ; Subtract #576 in the working value.
        bra     pe_reduce               ; Continue at pe_reduce with the current working state.
pe_candidate
        tfr     d,y                     ; Carry the working value in D forward in Y.
        ldx     #MAZE_STATE             ; Use #MAZE_STATE as the X cursor base.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     ,x                      ; Test byte or word at X while loading the working value into A.
        bpl     pe_retry                ; Nonnegative result selects pe_retry.
        anda    #$7F                    ; Keep only bits allowed by #$7F.
        sta     ,x                      ; Store the prepared field at the byte or word at X.
        dec     DOTS_LEFT               ; Count down remaining flowers in this stage, zero marks completion.

        clra                            ; Start the next calculation or result with A cleared.
        clr     ENTITY_Y                ; Reset ENTITY_Y to its zero state.
        tfr     y,d                     ; Carry the working value in Y forward in D.
pe_row
        cmpd    #24                     ; Check the working value against #24, retaining it for the selected path.
        blo     pe_coordinates          ; Below the unsigned bound from the #24 test takes pe_coordinates.
        subd    #24                     ; Subtract #24 in the working value.
        inc     ENTITY_Y                ; Advance ENTITY_Y, record the new state.
        bra     pe_row                  ; Continue at pe_row with the current working state.
; === Subroutine ===
; Name: pe_coordinates
; Type: Subroutine
; Category: maze-and-actors
; Summary: Store the reduced cell column and append the completed entity record.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: D = column remainder, ENTITY_Y = quotient, and entity type and mask are staged.
; Returns: One record appended to ENTITY_TABLE.
; Clobbers: A, B, X and CC.
; Reads: ENTITY_TOTAL, ENTITY_X, ENTITY_Y, ENTITY_TYPE, ENTITY_VARIANT
; Writes: ENTITY_X, ENTITY_TOTAL
; Side effects: None
; Invariants: Input and output pointers refer to the current owner and entry context.
; Other entry points: None
; === End ===
pe_coordinates
        stb     ENTITY_X                ; Commit the prepared value to entity/draw scratch.
        lda     ENTITY_TOTAL            ; Fetch total records allocated this stage for the next calculation.
        ldb     #4                      ; Select the 4-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 4 to obtain a word-sized offset in D.
        ldx     #ENTITY_TABLE           ; Use #ENTITY_TABLE as the X cursor base.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     ENTITY_X                ; Fetch entity/draw scratch for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        lda     ENTITY_Y                ; Fetch ENTITY_Y for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        lda     ENTITY_TYPE             ; Fetch ENTITY_TYPE for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        lda     ENTITY_VARIANT          ; Fetch ENTITY_VARIANT for the next store.
        sta     ,x                      ; Store the prepared field at the byte or word at X.
        inc     ENTITY_TOTAL            ; Advance total records allocated this stage, record the new state.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: rng_next
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance the nonzero 16-bit placement feedback register and return the new value in D.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: None
; Returns: D = new feedback register value.
; Clobbers: A, B and CC.
; Reads: RNG_STATE
; Writes: RNG_STATE
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
rng_next
        ldd     RNG_STATE               ; Fetch u16 placement LFSR for the next calculation.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        rorb                            ; Rotate B through carry to move a bit across the byte boundary.
        bcc     rn_store                ; Carry clear selects rn_store.
        eora    #$B4                    ; Toggle bits selected by #$B4.
rn_store
        std     RNG_STATE               ; Commit the prepared value to u16 placement LFSR.
        rts                             ; Return to the caller.

;==============================================================================
; Dynamic object drawing and the MAME-measured global colour cycle.
;==============================================================================
; === Subroutine ===
; Name: draw_entities
; Type: Subroutine
; Category: maze-and-actors
; Summary: Walk the entity table to draw sprites or replay the selected sparse-cache operation.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENTITY_COUNT, OBJ_ACCENT, OBJ_CACHE_BASE and the selected source tile, mask or existing destination pixels as applicable.
; Writes: OBJ_ACCENT, OBJ_CACHE_BASE, ENTITY_WORK, ENTITY_PTR, ENTITY_X, ENTITY_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_entities
        ; Fall through to the common record loop. Transient stage mode skips
        ; sparse-cache writes after the shared object draw.
        clr     OBJ_ACCENT              ; Reset sparse replay mode or accent pen to its zero state.
de_normal
        ldx     #ENTITY_TABLE           ; Use #ENTITY_TABLE as the X cursor base.
        ldd     #ENTITY_GATE_CACHE      ; Prepare #ENTITY_GATE_CACHE for u16 beginning of this entity's 128-byte record.
        std     OBJ_CACHE_BASE          ; Commit the prepared value to u16 beginning of this entity's 128-byte record.
        lda     ENTITY_COUNT            ; Test active entity-table record count while loading the working value into A.
        beq     de_finish               ; Zero result selects de_finish.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
de_loop
        stx     ENTITY_PTR              ; Commit the prepared value to u16 current entity record pointer.
        lda     2,x                     ; Test X-relative field at 2 while loading the working value into A.
        beq     de_next                 ; Zero result selects de_next.
        tst     OBJ_ACCENT              ; Check whether sparse replay mode or accent pen before choosing a path.
        bne     de_colour               ; Nonzero result from the sparse replay mode or accent pen test takes de_colour.
        lbsr    draw_entity_record      ; Load an entity record into draw scratch and draw its native mask.
        bra     de_next                 ; Continue at de_next with the current working state.
de_colour
        cmpa    #ENTITY_SKULL           ; Check the working value against #ENTITY_SKULL, retaining it for the selected path.
        beq     de_next                 ; Zero result from the #ENTITY_SKULL test takes de_next.
        tst     OBJ_ACCENT              ; Check whether sparse replay mode or accent pen before choosing a path.
        bmi     de_rebind               ; Negative result from the sparse replay mode or accent pen test takes de_rebind.
        lda     ,x                      ; Fetch byte or word at X for the next store.
        sta     ENTITY_X                ; Commit the prepared value to entity/draw scratch.
        lda     1,x                     ; Fetch X-relative field at 1 for the next store.
        sta     ENTITY_Y                ; Commit the prepared value to ENTITY_Y.
        cmpa    #10                     ; Check the working value against #10, retaining it for the selected path.
        bne     de_colour_destination   ; Nonzero result from the #10 test takes de_colour_destination.
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        cmpa    #12                     ; Check the working value against #12, retaining it for the selected path.
        beq     de_next                 ; Zero result from the #12 test takes de_next.
de_colour_destination
        bsr     entity_framebuffer      ; Resolve the current entity coordinate to its native framebuffer origin.
        ldu     OBJ_CACHE_BASE          ; Fetch u16 beginning of this entity's 128-byte record for the next calculation.
        lbsr    replay_entity_overlay_common ; Walk sparse cache runs in full-copy, primary-only or colour-rebind mode.
        bra     de_next                 ; Continue at de_next with the current working state.
; === Subroutine ===
; Name: entity_framebuffer
; Type: Subroutine
; Category: maze-and-actors
; Summary: Resolve the current entity coordinate to its native framebuffer origin.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Source and destination identities, bounded count or stream metadata, and any required mapped page
; Returns: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENTITY_Y, ENTITY_X, OBJ_CACHE_BASE, ENTITY_PTR, ENTITY_WORK, OBJ_ACCENT, ENEMY_RENDER_FLAGS, BONUS_COLOR
; Writes: OBJ_CACHE_BASE, ENTITY_WORK, ENTITY_CACHE_COLOR, ENEMY_RENDER_FLAGS
; Side effects: May temporarily map a required GIME page while moving or decoding data
; Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; Other entry points: None
; === End ===
entity_framebuffer
        lda     ENTITY_Y                ; Fetch ENTITY_Y for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        ldb     #5                      ; Select the 5-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 5 to obtain a word-sized offset in D.
        tfr     b,a                     ; Carry the working value in B forward in A.
        clrb                            ; Start the next calculation or result with B cleared.
        addd    #FB_VIRT                ; Accumulate virtual framebuffer base in the working value.
        tfr     d,x                     ; Carry the working value in D forward in X.
        lda     ENTITY_X                ; Fetch entity/draw scratch for the next calculation.
        adda    #7                      ; Accumulate #7 in the working value.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        leax    a,x                     ; Position X at the A-indexed entry at X for the following access.
        rts                             ; Return to the caller.
de_rebind
        ldu     OBJ_CACHE_BASE          ; Fetch u16 beginning of this entity's 128-byte record for the next calculation.
        bsr     replay_entity_overlay_common ; Walk sparse cache runs in full-copy, primary-only or colour-rebind mode.
de_next
        ldx     ENTITY_PTR              ; Fetch u16 current entity record pointer for the next calculation.
        leax    4,x                     ; Position X at the X-relative field at 4 for the following access.
        ldd     OBJ_CACHE_BASE          ; Fetch u16 beginning of this entity's 128-byte record for the next calculation.
        addd    #128                    ; Accumulate #128 in the working value.
        std     OBJ_CACHE_BASE          ; Commit the prepared value to u16 beginning of this entity's 128-byte record.
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     de_loop                 ; Repeat de_loop while the counter or cursor has work remaining.
de_finish
        tst     OBJ_ACCENT              ; Check whether sparse replay mode or accent pen before choosing a path.
        bmi     secc_store              ; Negative result from the sparse replay mode or accent pen test takes secc_store.
        bne     de_colour_done          ; Nonzero result selects de_colour_done.
        ; A normal draw has rebuilt every live cache record, including skulls. Nest
        ; staging deliberately skips caches and therefore never establishes
        ; shared colour validity.
        tst     ENEMY_RENDER_FLAGS      ; Check whether bank-3 renderer intents before choosing a path.
        bmi     de_no_cache_validity    ; Negative result from the bank-3 renderer intents test takes de_no_cache_validity.
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next store.
        sta     ENTITY_CACHE_COLOR      ; Commit the prepared value to 0 invalid.
de_no_cache_validity
        lda     ENEMY_RENDER_FLAGS      ; Fetch bank-3 renderer intents for the next calculation.
        anda    #$7F                    ; Keep only bits allowed by #$7F.
        sta     ENEMY_RENDER_FLAGS      ; Commit the prepared value to bank-3 renderer intents.
de_colour_done
        rts                             ; Return to the caller.

; Synchronize the shared sparse cache values once for the frozen logical
; BONUS_COLOR.  This runs after BACK owner preparation and before any pending
; or current cache/gate consumer.  Geometry, run headers, preserve masks and
; unused tail bytes remain unchanged.
; Inputs: shared game state and ENTITY_TABLE.
; Returns: registers/CC undefined; PAR5 remains the caller's game-state map.
; === Subroutine ===
; Name: sync_entity_cache_colour
; Type: Subroutine
; Category: maze-and-actors
; Summary: Rebind existing sparse bonus-cache values to the frozen cycle colour.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Resident working state for the operation described above.
; Returns: None
; Clobbers: A, B, X, Y, U and condition codes may change.
; Reads: ENTITY_CACHE_COLOR, BONUS_COLOR, OBJ_VALUE
; Writes: OBJ_VALUE, OBJ_ACCENT, ENTITY_CACHE_COLOR
; Side effects: None
; Invariants: Input and output pointers refer to the current owner and entry context.
; Other entry points: None
; === End ===
sync_entity_cache_colour
        lda     ENTITY_CACHE_COLOR      ; Test 0 invalid while loading the working value into A.
        beq     secc_done              ; stage construction must build unknown geometry
        cmpa    BONUS_COLOR             ; Check the working value against active bonus colour, retaining it for the selected path.
        beq     secc_done               ; Zero result from the active bonus colour test takes secc_done.
; Negative replay owns replicated colour and Y for its complete cache pass.
; @audit {"id":"cache-rebind-colour","kind":"scratch","symbol":"OBJ_VALUE","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"negative cache replay","lifetime":"After colour replication through the complete negative replay pass; mode-exclusive with positive primary replay.","initialization":"BONUS_COLOR replicated into both nibbles before de_normal","clobbers":"Negative replay preserves OBJ_VALUE and Y; IRQ does not use this scratch and restores Y. Positive replay initializes OBJ_VALUE independently.","alias_group":"foreground-obj-value","alias_reason":"Sequential foreground render phases; each initializes OBJ_VALUE before use, no nesting or retained consumer, IRQ does not touch it."}
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next store.
        sta     OBJ_VALUE               ; Commit the prepared value to OBJ_VALUE.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        ora     OBJ_VALUE               ; Combine the current bits with OBJ_VALUE.
        sta     OBJ_VALUE               ; Commit the prepared value to OBJ_VALUE.
; @audit-use {"id":"primary-mask-table","symbol":"primary_preserve_table"}
        ldy     #primary_preserve_table ; Use primary_preserve_table address as the Y cursor base.
        lda     #$80                    ; Prepare #$80 for sparse replay mode or accent pen.
        sta     OBJ_ACCENT              ; Commit the prepared value to sparse replay mode or accent pen.
        lbra    de_normal               ; Continue at de_normal with the current working state.
secc_store
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next store.
        sta     ENTITY_CACHE_COLOR      ; Commit the prepared value to 0 invalid.
secc_done
        rts                             ; Return to the caller.

; Shared iteration selects negative mode for rebinding every live bonus slot.
; Count/header/masks and unused tails are never rewritten.
; Shared colour kernel.  Primary replay enters with OBJ_ACCENT positive and
; returns a preserve mask in A while retaining the cached value in OBJ_VALUE.
; Cache rebinding enters with OBJ_ACCENT negative and returns the rebound
; value in A.  The compiled bonus/skull LUT guard justifies the bit tests.
; Callers select the operation before entering their per-byte loop.
; Distinct entries select existing-table rebinding or primary preserve masking.
; === Subroutine ===
; Name: rebind_cache_value
; Type: Subroutine
; Category: maze-and-actors
; Summary: Replace selected primary nibbles with the current cycle colour while retaining accent pixels.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A = cached value, Y = primary_preserve_table, OBJ_VALUE = new colour in both nibbles.
; Returns: A = rebound cached value.
; Clobbers: A, B and CC.
; Reads: OBJ_VALUE, OBJ_PRIMARY and the selected source tile, mask or existing destination pixels as applicable.
; Writes: OBJ_PRIMARY
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: cache_colour_kernel - Same inputs and result as the named entry.
; === End ===
rebind_cache_value
; Fall-through or indirect entry in current assembled source; inspect adjacent instructions.
cache_colour_kernel
; A=cached value; Y=immutable table; OBJ_VALUE=colour replicated into nibbles.
; B/CC are scratch; retain X/Y/U and OBJ_VALUE. OBJ_PRIMARY is transient.
        tfr     a,b                     ; Carry the working value in A forward in B.
        anda    #$CC                    ; Keep only bits allowed by #$CC.
        sta     OBJ_PRIMARY             ; Commit the prepared value to OBJ_PRIMARY.
        tfr     b,a                     ; Carry the working value in B forward in A.
        anda    #$33                    ; Keep the primary-presence bits for the indexed preserve lookup.
        lda     a,y                     ; Fetch A-indexed entry at Y for the next calculation.
        coma                            ; Invert the bits of A for the next step.
        anda    OBJ_VALUE               ; Keep only bits allowed by OBJ_VALUE.
        ora     OBJ_PRIMARY             ; Combine the current bits with OBJ_PRIMARY.
        rts                             ; Return to the caller.

; Input A=cached value, B=preserve mask, Y=primary_preserve_table.
; render_entity_colour owns Y through the complete primary replay.
; Output A=B=combined mask; OBJ_VALUE retains input; caller CMPA replaces flags.
; === Subroutine ===
; Name: primary_cache_mask
; Type: Subroutine
; Category: maze-and-actors
; Summary: Combine the original preserve mask with the mask for missing primary nibbles.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A = cached value, B = preserve mask, Y = primary_preserve_table.
; Returns: A and B = combined preserve mask, OBJ_VALUE = original cached value.
; Clobbers: A, B and CC.
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: OBJ_VALUE
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: cck_primary - Same cached value, preserve-mask and lookup inputs as the named entry.
; === End ===
primary_cache_mask
; Alias of the direct primary-mask entry; no ambient mode dispatch.
cck_primary
        sta     OBJ_VALUE               ; Commit the prepared value to OBJ_VALUE.
        anda    #$33                    ; Keep the primary-presence bits for the indexed preserve lookup.
        orb     a,y                     ; Combine the current bits with A-indexed entry at Y.
        tfr     b,a                     ; Carry the working value in B forward in A.
        rts                             ; Return to the caller.

; Project one cache record to the current BACK.  U points to the sparse slot
; and X to its eight-byte-wide native framebuffer destination. OBJ_ACCENT is
; the private mode byte: zero replays the full cached value, nonzero projects
; primary nibbles only.
; Apply one selected static entity's exact sparse original operations.  U is
; the precomputed cache pointer and X is the precomputed framebuffer base.
; === Subroutine ===
; Name: replay_gate_entity_overlay
; Type: Subroutine
; Category: maze-and-actors
; Summary: Apply a cached entity's complete mask/value operations to BACK.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X = BACK origin and U = sparse cache slot.
; Returns: None
; Clobbers: A, B, X, U and CC.
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: OBJ_ACCENT
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
replay_gate_entity_overlay
        clr     OBJ_ACCENT              ; Reset sparse replay mode or accent pen to its zero state.

; Fall-through or indirect entry in current assembled source; inspect adjacent instructions.
replay_entity_primary_overlay
; === Subroutine ===
; Name: replay_entity_overlay_common
; Type: Subroutine
; Category: maze-and-actors
; Summary: Walk sparse cache runs in full-copy, primary-only or colour-rebind mode.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X = BACK origin, U = sparse cache slot, OBJ_ACCENT = replay mode, Y = preserve lookup for colour modes.
; Returns: None
; Clobbers: A, B, X, U and CC.
; Reads: OBJ_ACCENT, OBJ_VALUE, OBJ_PRIMARY, OBJ_BYTES, OBJ_ROWS and the selected source tile, mask or existing destination pixels as applicable.
; Writes: OBJ_ROWS, OBJ_BYTES, OBJ_PRIMARY
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: replay_entity_primary_overlay - Same X, U and OBJ_ACCENT inputs as the common entry.
; === End ===
replay_entity_overlay_common
        lda     ,u+                     ; Test U stream, advancing 1 byte while loading the working value into A.
        beq     repco_done              ; Zero result selects repco_done.
        sta     OBJ_ROWS                ; Commit the prepared value to remaining sparse runs.
repco_run
        ldb     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        cmpb    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        beq     repco_long_delta        ; Zero result from the #$FF test takes repco_long_delta.
        clra                            ; Start the next calculation or result with A cleared.
        bra     repco_delta_ready       ; Continue at repco_delta_ready with the current working state.
repco_long_delta
        ldd     ,u++                    ; Fetch U stream, advancing 2 bytes for the next calculation.
repco_delta_ready
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        ldb     ,u+                     ; Test U stream, advancing 1 byte while loading the working value into B.
        lbeq    cache_entity_overflow   ; Zero result selects cache_entity_overflow.
        stb     OBJ_BYTES               ; Commit the prepared value to remaining pairs in the sparse run.
        lda     OBJ_ACCENT              ; Test sparse replay mode or accent pen while loading the working value into A.
        beq     repco_full_pair         ; Zero mode applies the original complete cache pair.
        bmi     repco_rebind_pair       ; Negative mode updates the cached value in place.
repco_primary_pair
        ldb     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        lda     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        bsr     primary_cache_mask      ; Combine the original preserve mask with the mask for missing primary nibbles.
        cmpa    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        beq     repco_primary_skip      ; Both nibbles are preserved. Advance without a framebuffer store.
        tfr     a,b                     ; Carry the working value in A forward in B.
        comb                            ; Invert the bits of B for the next step.
        andb    OBJ_VALUE               ; Keep only bits allowed by OBJ_VALUE.
        stb     OBJ_PRIMARY             ; Commit the prepared value to OBJ_PRIMARY.
        anda    ,x                      ; Keep only bits allowed by byte or word at X.
        ora     OBJ_PRIMARY             ; Combine the current bits with OBJ_PRIMARY.
        sta     ,x                      ; Commit the prepared pixel or record data to the byte or word at X.
repco_primary_skip
        leax    1,x                  ; cursor advances for every cached pair
        dec     OBJ_BYTES               ; Count down remaining pairs in the sparse run, zero marks completion.
        bne     repco_primary_pair      ; Repeat repco_primary_pair while the counter or cursor has work remaining.
        bra     repco_row_done          ; Continue at repco_row_done with the current working state.
repco_rebind_pair
        ldb     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        lda     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        bsr     rebind_cache_value      ; Replace selected primary nibbles with the current cycle colour while retaining accent pixels.
        sta     -1,u                    ; Commit the prepared pixel or record data to the U-relative field at -1.
        dec     OBJ_BYTES               ; Count down remaining pairs in the sparse run, zero marks completion.
        bne     repco_rebind_pair       ; Negative mode updates the cached value in place.
        bra     repco_row_done          ; Continue at repco_row_done with the current working state.
repco_full_pair
        ldb     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        andb    ,x                      ; Keep only bits allowed by byte or word at X.
        orb     ,u+                     ; Combine the current bits with U stream, advancing 1 byte.
        stb     ,x+                     ; Commit the prepared pixel or record data to the X stream, advancing 1 byte.
        dec     OBJ_BYTES               ; Count down remaining pairs in the sparse run, zero marks completion.
        bne     repco_full_pair         ; Zero mode applies the original complete cache pair.
repco_row_done
        dec     OBJ_ROWS                ; Count down remaining sparse runs, zero marks completion.
        bne     repco_run               ; Repeat repco_run while the counter or cursor has work remaining.
repco_done
        rts                             ; Return to the caller.

; Draw sparse primary-only colour updates through the common entity loop.  An
; affected upper nest record is omitted because enemy_render_impl owns its full
; clean base/current-clipped composition; lower records retain their writes.
; === Subroutine ===
; Name: render_entity_colour
; Type: Subroutine
; Category: maze-and-actors
; Summary: Apply primary-only bonus recolouring through the shared sprite cache walker.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Resident working state for the operation described above.
; Returns: None
; Clobbers: A, B, X, Y, U and condition codes may change.
; Reads: Caller registers and source data named by this entry. and the selected source tile, mask or existing destination pixels as applicable.
; Writes: OBJ_ACCENT
; Side effects: Updates the selected surface through the caller mapping.
; Invariants: The caller selects the destination mapping and keeps it valid for the entire paint.
; Other entry points: None
; === End ===
render_entity_colour
        lda     #1                      ; Prepare #1 for sparse replay mode or accent pen.
        sta     OBJ_ACCENT              ; Commit the prepared value to sparse replay mode or accent pen.
; @audit-use {"id":"primary-mask-table","symbol":"primary_preserve_table"}
        ldy     #primary_preserve_table ; Use primary_preserve_table address as the Y cursor base.
        lbra    de_normal               ; Continue at de_normal with the current working state.

; Placement changes MAZE_STATE before the objects are drawn. Restore each
; 16x16 footprint once so the authored flowers do not show through sprites.
; === Subroutine ===
; Name: erase_entity_footprints
; Type: Subroutine
; Category: maze-and-actors
; Summary: Restore authored cell pixels beneath every placed entity before runtime overlays are composed.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENTITY_COUNT, ENTITY_PTR, ENTITY_WORK and the selected source tile, mask or existing destination pixels as applicable.
; Writes: ENTITY_WORK, ENTITY_PTR, ENTITY_X
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
erase_entity_footprints
        ldx     #ENTITY_TABLE           ; Use #ENTITY_TABLE as the X cursor base.
        lda     ENTITY_COUNT            ; Fetch active entity-table record count for the next store.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
eef_loop
        stx     ENTITY_PTR              ; Commit the prepared value to u16 current entity record pointer.
        ldd     ,x                      ; Fetch byte or word at X for the next calculation.
        tstb                            ; Check whether B is zero or negative before choosing a path.
        beq     eef_next        ; a never-placed reservation has no footprint
        std     ENTITY_X                ; Commit the prepared value to entity/draw scratch.
        lbsr    restore_entity_footprint ; Redraw the current four maze cells underneath a removed or newly placed entity.
        ldx     ENTITY_PTR              ; Fetch u16 current entity record pointer for the next calculation.
; Continue the footprint pass after a placed or reserved record.
eef_next
        leax    4,x                     ; Advance X to the next four-byte entity record.
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     eef_loop                ; Repeat eef_loop while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: draw_entity_record
; Type: Subroutine
; Category: maze-and-actors
; Summary: Load an entity record into draw scratch and draw its native mask.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: ENTITY_TYPE, ENTITY_X, ENTITY_VARIANT
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_entity_record
        sta     ENTITY_TYPE             ; Commit the prepared value to ENTITY_TYPE.
        ldd     ,x                      ; Fetch byte or word at X for the next store.
        std     ENTITY_X                ; Commit the prepared value to entity/draw scratch.
        lda     3,x                     ; Fetch X-relative field at 3 for the next store.
        sta     ENTITY_VARIANT          ; Commit the prepared value to ENTITY_VARIANT.
; === Subroutine ===
; Name: draw_entity_object
; Type: Subroutine
; Category: maze-and-actors
; Summary: Choose the object mask and colour table, then compose at the entity's native position.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENTITY_VARIANT, ENTITY_TYPE, BONUS_COLOR, ENEMY_RENDER_FLAGS, ENTITY_X, ENTITY_Y, OBJ_SOURCE and the selected source tile, mask or existing destination pixels as applicable.
; Writes: OBJ_SOURCE, OBJ_ROWS, OBJ_CACHE_LUT, OBJ_CACHE_CURSOR
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_entity_object
        lda     ENTITY_VARIANT          ; Fetch ENTITY_VARIANT for the next calculation.
        ldb     #OBJECT_MASK_SIZE       ; Select the OBJECT_MASK_SIZE-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by OBJECT_MASK_SIZE to obtain a word-sized offset in D.
        leay    object_masks,pcr        ; Locate object_masks without depending on its final assembled address.
        leay    d,y                     ; Position Y at the D-indexed entry at Y for the following access.
        sty     OBJ_SOURCE              ; Commit the prepared value to u16 object-mask source pointer.

        lda     ENTITY_TYPE             ; Fetch ENTITY_TYPE for the next calculation.
        cmpa    #ENTITY_SKULL           ; Check the working value against #ENTITY_SKULL, retaining it for the selected path.
        bne     deo_bonus               ; Nonzero result from the #ENTITY_SKULL test takes deo_bonus.
        ; Skull collectibles are static white; BONUS_COLOR applies only to
        ; hearts and letters in the bonus-colour cycle.
        leau    object_skull_lut,pcr    ; Locate object_skull_lut without depending on its final assembled address.
        bra     deo_destination         ; Continue at deo_destination with the current working state.
deo_bonus
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next calculation.
        cmpa    #COLOR_RED              ; Check the working value against red pen, retaining it for the selected path.
        beq     deo_red                 ; Zero result from the red pen test takes deo_red.
        cmpa    #COLOR_YELLOW           ; Check the working value against yellow pen, retaining it for the selected path.
        beq     deo_yellow              ; Zero result from the yellow pen test takes deo_yellow.
        leau    object_blue_lut,pcr     ; Locate object_blue_lut without depending on its final assembled address.
        bra     deo_destination         ; Continue at deo_destination with the current working state.
deo_red
        leau    object_red_lut,pcr      ; Locate object_red_lut without depending on its final assembled address.
        bra     deo_destination         ; Continue at deo_destination with the current working state.
deo_yellow
        leau    object_yellow_lut,pcr   ; Locate object_yellow_lut without depending on its final assembled address.
deo_destination
        tst     ENEMY_RENDER_FLAGS      ; Check whether bank-3 renderer intents before choosing a path.
        bpl     deo_native              ; Nonnegative result from the bank-3 renderer intents test takes deo_native.
        lda     ENTITY_X                ; Fetch entity/draw scratch for the next calculation.
        cmpa    #12                     ; Check the working value against #12, retaining it for the selected path.
        bne    deo_done                 ; Nonzero result from the #12 test takes deo_done.
        lda     ENTITY_Y                ; Fetch ENTITY_Y for the next calculation.
        cmpa    #10                     ; Check the working value against #10, retaining it for the selected path.
        beq     deo_zone_upper          ; Zero result from the #10 test takes deo_zone_upper.
        cmpa    #14                     ; Check the working value against #14, retaining it for the selected path.
        bne    deo_done                 ; Nonzero result from the #14 test takes deo_done.
        ldx     #ENEMY_ZONE_STAGE+248   ; Use #ENEMY_ZONE_STAGE+248 as the X cursor base.
        bra     deo_zone_source         ; Continue at deo_zone_source with the current working state.
deo_zone_upper
        ldx     #ENEMY_ZONE_STAGE       ; Use #ENEMY_ZONE_STAGE as the X cursor base.
deo_zone_source
        lda     ENTITY_Y                ; Fetch ENTITY_Y for the next calculation.
        cmpa    #10                     ; Check the working value against #10, retaining it for the selected path.
        bne     deo_zone_one_row        ; Nonzero result from the #10 test takes deo_zone_one_row.
        ldy     OBJ_SOURCE              ; Fetch u16 object-mask source pointer for the next calculation.
        leay    4,y                     ; Position Y at the Y-relative field at 4 for the following access.
        sty     OBJ_SOURCE              ; Commit the prepared value to u16 object-mask source pointer.
        lda     #15                     ; Use 15 as the immediate value for the following calculation.
        bra     deo_zone_rows           ; Continue at deo_zone_rows with the current working state.
deo_zone_one_row
        lda     #1                      ; Prepare #1 for remaining sparse runs.
deo_zone_rows
        sta     OBJ_ROWS                ; Commit the prepared value to remaining sparse runs.
        stu     OBJ_CACHE_LUT           ; Commit the prepared value to u16 selected object colour lookup.
        bra    ceo_row                  ; Continue at ceo_row with the current working state.
deo_native
        lbsr    entity_framebuffer      ; Resolve the current entity coordinate to its native framebuffer origin.
        stx     OBJ_CACHE_CURSOR ; cache builder reuses this exact base
        bra     cache_entity_overlay    ; Continue at cache_entity_overlay with the current working state.
deo_done
        rts                             ; Return to the caller.

; Store the original nontransparent destination operations as bounded sparse
; runs.  The record begins with a run count.  Each run is
; {delta-from-prior-cursor, length, preserve-mask, opaque-value...}; delta is
; one byte except $FF followed by a 16-bit delta.  A normal object produces
; 29..37 pairs in 10..12 row-bounded runs, so the 128-byte/entity allocation
; remains hard bounded while preserving both writes generated from every source
; byte.  The cache is refreshed with every normal draw/recolour.
; Inputs: U selected LUT; ENTITY_PTR and draw scratch. Returns: registers undefined.
; Side effects: writes one bounded sparse cache record for the current entity.
; === Subroutine ===
; Name: cache_entity_overlay
; Type: Subroutine
; Category: maze-and-actors
; Summary: Encode one entity's framebuffer operations as row-bounded sparse runs.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Source and destination identities, bounded count or stream metadata, and any required mapped page
; Returns: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: OBJ_CACHE_BASE, OBJ_SOURCE, OBJ_INDEX, OBJ_BYTES, ENEMY_RENDER_FLAGS, OBJ_ROWS, OBJ_CACHE_REMAIN
; Writes: OBJ_CACHE_LUT, OBJ_CACHE_REMAIN, OBJ_CACHE_RUN_LENGTH, OBJ_ROWS, OBJ_BYTES, OBJ_SOURCE, OBJ_INDEX
; Side effects: May temporarily map a required GIME page while moving or decoding data
; Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; Other entry points: None
; === End ===
cache_entity_overlay
        ; Full drawing and bounded cache construction share one source pass.
        stu     OBJ_CACHE_LUT           ; Commit the prepared value to u16 selected object colour lookup.
        ldu     OBJ_CACHE_BASE          ; Fetch u16 beginning of this entity's 128-byte record for the next calculation.
        clr     ,u                      ; Reset byte or word at U to its zero state.
        leau    1,u                     ; Position U at the U-relative field at 1 for the following access.
        lda     #127                    ; Prepare #127 for bytes remaining after run-count header.
        sta     OBJ_CACHE_REMAIN        ; Commit the prepared value to bytes remaining after run-count header.
        clr     OBJ_CACHE_RUN_LENGTH ; current run-length byte pointer, or zero
        clr     OBJ_CACHE_RUN_LENGTH+1  ; Reset OBJ_CACHE_RUN_LENGTH+1 to its zero state.

        lda     #16                     ; Prepare #16 for remaining sparse runs.
        sta     OBJ_ROWS                ; Commit the prepared value to remaining sparse runs.
ceo_row
        lda     #4                      ; Prepare #4 for remaining pairs in the sparse run.
        sta     OBJ_BYTES               ; Commit the prepared value to remaining pairs in the sparse run.
ceo_byte
        ldy     OBJ_SOURCE              ; Fetch u16 object-mask source pointer for the next calculation.
        lda     ,y+                     ; Fetch Y stream, advancing 1 byte for the next store.
        sty     OBJ_SOURCE              ; Commit the prepared value to u16 object-mask source pointer.
        sta     OBJ_INDEX               ; Commit the prepared value to OBJ_INDEX.
        beq     ceo_empty_byte          ; Zero result: skip both transparent nibbles and close the current sparse run.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        bsr     cache_entity_operation  ; Append a nontransparent mask/value pair or close the current sparse run.
        lda     OBJ_INDEX               ; Fetch OBJ_INDEX for the next calculation.
        anda    #$0F                    ; Keep only the low pixel nibble.
        bsr     cache_entity_operation  ; Append a nontransparent mask/value pair or close the current sparse run.
        bra     ceo_byte_done           ; Continue: advance the source-byte count after a cached or transparent mask byte.
; Skip both transparent nibbles and close the current sparse run.
ceo_empty_byte
        ; Two transparent nibbles close the run and advance two pixel pairs.
        leax    1,x                     ; Position X at the X-relative field at 1 for the following access.
        lbsr    ceo_preserve            ; Close the cached run and advance past one transparent framebuffer byte.
; Advance the source-byte count after a cached or transparent mask byte.
ceo_byte_done
        dec     OBJ_BYTES               ; Count down remaining pairs in the sparse run, zero marks completion.
        bne     ceo_byte                ; Repeat ceo_byte while the counter or cursor has work remaining.
        clr     OBJ_CACHE_RUN_LENGTH ; runs are always row-bounded
        clr     OBJ_CACHE_RUN_LENGTH+1  ; Reset OBJ_CACHE_RUN_LENGTH+1 to its zero state.
        tst     ENEMY_RENDER_FLAGS      ; Check whether bank-3 renderer intents before choosing a path.
        bmi     ceo_next_row            ; Negative result from the bank-3 renderer intents test takes ceo_next_row.
        leax    152,x                   ; Skip the rest of the scanline after eight packed sprite bytes.
ceo_next_row
        dec     OBJ_ROWS                ; Count down remaining sparse runs, zero marks completion.
        bne     ceo_row                 ; Repeat ceo_row while the counter or cursor has work remaining.
        tst     ENEMY_RENDER_FLAGS      ; Check whether bank-3 renderer intents before choosing a path.
        bmi     deo_done                ; Negative result from the bank-3 renderer intents test takes deo_done.
        tst     OBJ_CACHE_REMAIN ; secondary post-build capacity assertion
        bmi     cache_entity_overflow   ; Negative result from the bytes remaining after run-count header test takes cache_entity_overflow.
        rts                             ; Return to the caller.

cache_entity_overflow
        swi                         ; cache corruption must not be replayed
        rts                             ; Return to the caller.

; A contains one original object-mask nibble and X its exact framebuffer
; destination.  Preserve=$FF is the only omitted operation.
; Inputs: A mask nibble, X destination, U cache write pointer. Returns: X next destination.
; Side effects: appends an exact nontransparent operation or terminates a run.
; === Subroutine ===
; Name: cache_entity_operation
; Type: Subroutine
; Category: maze-and-actors
; Summary: Append a nontransparent mask/value pair or close the current sparse run.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A = mask nibble, X = destination, U = cache cursor.
; Returns: X = next destination and U = updated cache cursor.
; Clobbers: A, B and CC.
; Reads: OBJ_CACHE_LUT, OBJ_VALUE, ENEMY_RENDER_FLAGS, OBJ_CACHE_RUN_LENGTH, OBJ_CACHE_CURSOR, OBJ_CACHE_REMAIN, OBJ_CACHE_BASE
; Writes: OBJ_VALUE, OBJ_CACHE_REMAIN, OBJ_CACHE_BASE, OBJ_CACHE_RUN_LENGTH, OBJ_CACHE_CURSOR
; Side effects: May temporarily map a required GIME page while moving or decoding data
; Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; Other entry points: None
; === End ===
cache_entity_operation
        leay    object_mask_lut,pcr     ; Locate object_mask_lut without depending on its final assembled address.
        ldb     a,y                     ; Fetch A-indexed entry at Y for the next calculation.
        cmpb    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        beq     ceo_preserve            ; Zero result from the #$FF test takes ceo_preserve.
        pshs    b                       ; Keep B on the stack across the next operation.
        ldy     OBJ_CACHE_LUT           ; Fetch u16 selected object colour lookup for the next calculation.
        lda     a,y                     ; Fetch A-indexed entry at Y for the next store.
        sta     OBJ_VALUE               ; Commit the prepared value to OBJ_VALUE.
        andb    ,x                      ; Keep only bits allowed by byte or word at X.
        orb     OBJ_VALUE               ; Combine the current bits with OBJ_VALUE.
        stb     ,x                      ; Commit the prepared pixel or record data to the byte or word at X.
        tst     ENEMY_RENDER_FLAGS      ; Check whether bank-3 renderer intents before choosing a path.
        bmi     ceo_zone_written        ; Negative result from the bank-3 renderer intents test takes ceo_zone_written.
        tst     OBJ_CACHE_RUN_LENGTH    ; Check whether u16 current cache run-length byte pointer before choosing a path.
        bne     ceo_pair                ; Nonzero result from the u16 current cache run-length byte pointer test takes ceo_pair.

        ; Begin a run at X.  Cursor is immediately after the prior cached
        ; operation, or the entity's precomputed framebuffer pointer initially.
        tfr     x,d                     ; Carry the working value in X forward in D.
        subd    OBJ_CACHE_CURSOR        ; Subtract u16 destination immediately after last cached op in the working value.
        tsta                            ; Check whether A is zero or negative before choosing a path.
        bne     ceo_long_delta          ; Nonzero result selects ceo_long_delta.
        cmpb    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        beq     ceo_long_delta          ; Zero result from the #$FF test takes ceo_long_delta.
        pshs    d                       ; Keep D on the stack across the next operation.
        lda     OBJ_CACHE_REMAIN        ; Fetch bytes remaining after run-count header for the next calculation.
        suba    #2                      ; Subtract #2 in the working value.
        bcs     cache_entity_overflow   ; Carry set selects cache_entity_overflow.
        sta     OBJ_CACHE_REMAIN        ; Commit the prepared value to bytes remaining after run-count header.
        puls    d                       ; Recover D for the next operation.
        stb     ,u+                     ; Commit the prepared pixel or record data to the U stream, advancing 1 byte.
        clr     ,u+                     ; Reset U stream, advancing 1 byte to its zero state.
        bra     ceo_run_header_done     ; Continue at ceo_run_header_done with the current working state.
ceo_long_delta
        pshs    d                       ; Keep D on the stack across the next operation.
        lda     OBJ_CACHE_REMAIN        ; Fetch bytes remaining after run-count header for the next calculation.
        suba    #4                      ; Subtract #4 in the working value.
        bcs     cache_entity_overflow   ; Carry set selects cache_entity_overflow.
        sta     OBJ_CACHE_REMAIN        ; Commit the prepared value to bytes remaining after run-count header.
        puls    d                       ; Recover D for the next operation.
        pshs    d                       ; Keep D on the stack across the next operation.
        lda     #$FF                    ; Prepare #$FF for U stream, advancing 1 byte.
        sta     ,u+                     ; Commit the prepared pixel or record data to the U stream, advancing 1 byte.
        puls    d                       ; Recover D for the next operation.
        std     ,u++                    ; Commit the prepared pixel or record data to the U stream, advancing 2 bytes.
        clr     ,u+                     ; Reset U stream, advancing 1 byte to its zero state.
ceo_run_header_done
        inc     [OBJ_CACHE_BASE]        ; Advance [OBJ_CACHE_BASE], record the new state.
        leau    -1,u                    ; Count down in U, setting Z at the end of the loop.
        stu     OBJ_CACHE_RUN_LENGTH    ; Commit the prepared value to u16 current cache run-length byte pointer.
        leau    1,u                     ; Position U at the U-relative field at 1 for the following access.
ceo_pair
        lda     OBJ_CACHE_REMAIN        ; Fetch bytes remaining after run-count header for the next calculation.
        suba    #2                      ; Subtract #2 in the working value.
        bcs     cache_entity_overflow   ; Carry set selects cache_entity_overflow.
        sta     OBJ_CACHE_REMAIN        ; Commit the prepared value to bytes remaining after run-count header.
        puls    b                       ; Recover B for the next operation.
        stb     ,u+                     ; Commit the prepared pixel or record data to the U stream, advancing 1 byte.
        lda     OBJ_VALUE               ; Fetch OBJ_VALUE for the next store.
        sta     ,u+                     ; Commit the prepared pixel or record data to the U stream, advancing 1 byte.
        inc     [OBJ_CACHE_RUN_LENGTH]  ; Advance [OBJ_CACHE_RUN_LENGTH], record the new state.
        leax    1,x                     ; Position X at the X-relative field at 1 for the following access.
        stx     OBJ_CACHE_CURSOR        ; Commit the prepared value to u16 destination immediately after last cached op.
        rts                             ; Return to the caller.
ceo_zone_written
        puls    b                       ; Recover B for the next operation.
        leax    1,x                     ; Position X at the X-relative field at 1 for the following access.
        rts                             ; Return to the caller.
; === Subroutine ===
; Name: ceo_preserve
; Type: Subroutine
; Category: maze-and-actors
; Summary: Close the cached run and advance past one transparent framebuffer byte.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X = destination and U = cache cursor.
; Returns: X advances across the preserved byte and U is unchanged.
; Clobbers: X and CC.
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: OBJ_CACHE_RUN_LENGTH
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
ceo_preserve
        clr     OBJ_CACHE_RUN_LENGTH    ; Reset u16 current cache run-length byte pointer to its zero state.
        clr     OBJ_CACHE_RUN_LENGTH+1  ; Reset OBJ_CACHE_RUN_LENGTH+1 to its zero state.
        leax    1,x                     ; Position X at the X-relative field at 1 for the following access.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: bonus_color_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance bonus color state for one scheduled tick.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: BONUS_TIMER, BONUS_COLOR, RENDER_FLAGS2, PICKUP_TIMER, PLAYER_ERASED, PLAYER_FB, RENDER_FLAGS
; Writes: BONUS_TIMER, BONUS_COLOR, RENDER_FLAGS2, PLAYER_OLD_FB, RENDER_FLAGS
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
bonus_color_tick
        ldd     BONUS_TIMER             ; Fetch bonus colour countdown for the next calculation.
        subd    #1                      ; Subtract #1 in the working value.
        std     BONUS_TIMER             ; Commit the prepared value to bonus colour countdown.
        bne     bct_done                ; Nonzero result selects bct_done.
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next calculation.
        cmpa    #COLOR_BLUE             ; Check the working value against blue pen, retaining it for the selected path.
        beq     bct_to_red              ; Zero result from the blue pen test takes bct_to_red.
        cmpa    #COLOR_RED              ; Check the working value against red pen, retaining it for the selected path.
        beq     bct_to_yellow           ; Zero result from the red pen test takes bct_to_yellow.
        lda     #COLOR_BLUE             ; Prepare blue pen for active bonus colour.
        sta     BONUS_COLOR             ; Commit the prepared value to active bonus colour.
        ldd     #420                    ; Use 420 as the immediate value for the following calculation.
        bra     bct_redraw              ; Continue at bct_redraw with the current working state.
bct_to_red
        lda     #COLOR_RED              ; Prepare red pen for active bonus colour.
        sta     BONUS_COLOR             ; Commit the prepared value to active bonus colour.
        ldd     #30                     ; Use 30 as the immediate value for the following calculation.
        bra     bct_redraw              ; Continue at bct_redraw with the current working state.
bct_to_yellow
        lda     #COLOR_YELLOW           ; Prepare yellow pen for active bonus colour.
        sta     BONUS_COLOR             ; Commit the prepared value to active bonus colour.
        ldd     #150                    ; Prepare #150 for bonus colour countdown.
bct_redraw
        std     BONUS_TIMER             ; Commit the prepared value to bonus colour countdown.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_COLOUR             ; Combine the current bits with #RF2_COLOUR.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        lda     PICKUP_TIMER            ; Test score-sprite hold while loading the working value into A.
        bne     bct_entities            ; Nonzero result selects bct_entities.
        tst     PLAYER_ERASED           ; Check whether nonzero after old player background is exposed before choosing a path.
        bne     bct_player_marked       ; Nonzero result from the nonzero after old player background is exposed test takes bct_player_marked.
        ldd     PLAYER_FB               ; Fetch current player sprite origin for the next store.
        std     PLAYER_OLD_FB           ; Commit the prepared value to previous saved sprite origin.
        lbsr    expose_player_background ; Set the request to expose the old player background during composition.
bct_player_marked
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_PLAYER              ; Combine the current bits with #RF_PLAYER.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        bra     bct_done                ; Continue at bct_done with the current working state.
bct_entities
        ; RF2_COLOUR carries the replayable sparse path; RF_ENTITIES remains
        ; reserved for pickup/skull/full-stage cleanup owners.
bct_done
        rts                             ; Return to the caller.

; Advance the 92-box release circuit at the current part cadence.
; === Subroutine ===
; Name: perimeter_timer_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance perimeter timer state for one scheduled tick.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: BOX_TIMER, BOX_PHASE, BOX_INDEX, RENDER_FLAGS
; Writes: BOX_TIMER, RENDER_BOX_COLOR, RENDER_BOX_INDEX, RENDER_FLAGS, BOX_INDEX, BOX_PHASE
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
perimeter_timer_tick
        dec     BOX_TIMER               ; Count down perimeter timer countdown, zero marks completion.
        bne     ptt_done                ; Repeat ptt_done while the counter or cursor has work remaining.
        bsr    reload_box_timer         ; Reload the gameplay perimeter timer from the selected difficulty curve or the Demo Easy curve.
        bsr    perimeter_box_coordinates ; Convert the active perimeter box index into its semantic screen coordinates.
        lda     BOX_PHASE               ; Test 0=White-to-Green, 1=Green-to-White while loading the working value into A.
        beq     ptt_green               ; Zero result selects ptt_green.
        lda     #COLOR_WHITE            ; Select white pen for the next operation.
        bra     ptt_draw                ; Continue at ptt_draw with the current working state.
ptt_green
        lda     #5              ; COLOR_GREEN
ptt_draw
        sta     RENDER_BOX_COLOR        ; Commit the prepared value to perimeter colour snapshot.
        lda     BOX_INDEX               ; Fetch clockwise perimeter position, 0..91 for the next store.
        sta     RENDER_BOX_INDEX        ; Commit the prepared value to perimeter box snapshot.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_BOX                 ; Combine the current bits with #RF_BOX.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        inc     BOX_INDEX               ; Advance clockwise perimeter position, 0..91, record the new state.
        lda     BOX_INDEX               ; Fetch clockwise perimeter position, 0..91 for the next calculation.
        cmpa    #92                     ; Check the working value against #92, retaining it for the selected path.
        blo     ptt_done                ; Below the unsigned bound from the #92 test takes ptt_done.
        clr     BOX_INDEX               ; Reset clockwise perimeter position, 0..91 to its zero state.
        lda     BOX_PHASE               ; Fetch 0=White-to-Green, 1=Green-to-White for the next calculation.
        eora    #1                      ; Toggle bits selected by #1.
        sta     BOX_PHASE               ; Commit the prepared value to 0=White-to-Green, 1=Green-to-White.
        lbsr    enemy_release           ; Dispatch an enemy release request to the installed enemy runtime.
ptt_done
        rts                             ; Return to the caller.

; Round Easy and Demo parts up after dividing by two, then use the arcade
; $35E3 thresholds for both curves.
; === Subroutine ===
; Name: reload_box_timer
; Type: Subroutine
; Category: maze-and-actors
; Summary: Reload the gameplay perimeter timer from the selected difficulty curve or the Demo Easy curve.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: STAGE, PRES_MODE, MENU_DIFFICULTY
; Writes: BOX_TIMER
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
reload_box_timer
        lda     STAGE                   ; Fetch current stage, 1..255 for the next calculation.
        ldb     PRES_MODE               ; Fetch presentation dispatcher mode for the next calculation.
        cmpb    #MODE_DEMO              ; Check the working value against Demo mode, retaining it for the selected path.
        beq     rbt_easy                ; Zero result from the Demo mode test takes rbt_easy.
        tst     MENU_DIFFICULTY         ; Check whether MENU_DIFFICULTY before choosing a path.
        beq     rbt_curve               ; Zero result from the MENU_DIFFICULTY test takes rbt_curve.
rbt_easy
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
rbt_curve
        ldb     #9                      ; Use 9 as the immediate comparison or update value.
        cmpa    #2                      ; Check the working value against #2, retaining it for the selected path.
        blo     rbt_store               ; Below the unsigned bound from the #2 test takes rbt_store.
        subb    #3                      ; Subtract #3 in the working value.
        cmpa    #5                      ; Check the working value against #5, retaining it for the selected path.
        blo     rbt_store               ; Below the unsigned bound from the #5 test takes rbt_store.
        subb    #3                      ; Subtract #3 in the working value.
rbt_store
        stb     BOX_TIMER               ; Commit the prepared value to perimeter timer countdown.
        rts                             ; Return to the caller.

; Publish the reset timer state immediately. State reset alone leaves the old
; Green progress visible until the new circuit eventually reaches each tile.
; === Subroutine ===
; Name: reset_perimeter_visual
; Type: Subroutine
; Category: maze-and-actors
; Summary: Request repaint of the full release circuit from its reset state.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: RENDER_FLAGS2
; Writes: BOX_INDEX, RENDER_FLAGS2
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
reset_perimeter_visual
        clr     BOX_INDEX               ; Reset clockwise perimeter position, 0..91 to its zero state.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_PERIM_RESET        ; Combine the current bits with #RF2_PERIM_RESET.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        rts                             ; Return to the caller.

; Index 0 is the thirteenth top box from the left.  Continue clockwise.
; === Subroutine ===
; Name: perimeter_box_coordinates
; Type: Subroutine
; Category: maze-and-actors
; Summary: Convert the active perimeter box index into its semantic screen coordinates.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Source and destination identities, bounded count or stream metadata, and any required mapped page
; Returns: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: BOX_INDEX, TEST_Y
; Writes: TEST_X, TEST_Y
; Side effects: May temporarily map a required GIME page while moving or decoding data
; Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; Other entry points: None
; === End ===
perimeter_box_coordinates
        lda     BOX_INDEX               ; Fetch clockwise perimeter position, 0..91 for the next calculation.
        cmpa    #12                     ; Check the working value against #12, retaining it for the selected path.
        bhs     pbc_right               ; At or above the unsigned bound from the #12 test takes pbc_right.
        adda    #12                     ; Accumulate #12 in the working value.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        clr     TEST_Y                  ; Reset candidate maze row to its zero state.
        rts                             ; Return to the caller.
pbc_right
        suba    #12                     ; Subtract #12 in the working value.
        cmpa    #23                     ; Check the working value against #23, retaining it for the selected path.
        bhs     pbc_bottom              ; At or above the unsigned bound from the #23 test takes pbc_bottom.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        inc     TEST_Y                  ; Advance candidate maze row, record the new state.
        lda     #23                     ; Prepare #23 for candidate maze column.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        rts                             ; Return to the caller.
pbc_bottom
        suba    #23                     ; Subtract #23 in the working value.
        cmpa    #23                     ; Check the working value against #23, retaining it for the selected path.
        bhs     pbc_left                ; At or above the unsigned bound from the #23 test takes pbc_left.
        nega                            ; Reverse the sign of A for the next step.
        adda    #22                     ; Accumulate #22 in the working value.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        lda     #23                     ; Prepare #23 for candidate maze row.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        rts                             ; Return to the caller.
pbc_left
        suba    #23                     ; Subtract #23 in the working value.
        cmpa    #22                     ; Check the working value against #22, retaining it for the selected path.
        bhs     pbc_top_left            ; At or above the unsigned bound from the #22 test takes pbc_top_left.
        nega                            ; Reverse the sign of A for the next step.
        adda    #22                     ; Accumulate #22 in the working value.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        clr     TEST_X                  ; Reset candidate maze column to its zero state.
        rts                             ; Return to the caller.
pbc_top_left
        suba    #22                     ; Subtract #22 in the working value.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        clr     TEST_Y                  ; Reset candidate maze row to its zero state.
        rts                             ; Return to the caller.

; Redraw an authored perimeter tile, replacing White pixels only.  Pink inner
; borders and Black separators remain unchanged.
; @audit {"id":"perimeter-colour","kind":"scratch","symbol":"OBJ_VALUE","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"perimeter tile renderer","lifetime":"After prepare_cell_tile returns until draw_perimeter_box returns; high-nibble replacement colour, including zero-match tiles. No caller retains it.","initialization":"HUD_COLOR shifted four times before the row loop","clobbers":"No nested calls in the loop; framebuffer IRQ does not use OBJ_VALUE or HUD_COLOR. Other render operations initialize their own scratch after return.","alias_group":"foreground-obj-value","alias_reason":"Sequential foreground render phases; each initializes OBJ_VALUE before use, no nesting or retained consumer, IRQ does not touch it."}
; === Subroutine ===
; Name: draw_perimeter_box
; Type: Subroutine
; Category: maze-and-actors
; Summary: Replace the white pixels of one authored perimeter box with its current timer colour.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: TEST_Y, TEST_X, HUD_COLOR, HUD_BYTE, OBJ_VALUE, HUD_WIDTH, HUD_COUNT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: OBJ_VALUE, HUD_COUNT, HUD_WIDTH, HUD_BYTE
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_perimeter_box
        lda     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        ldb     #40                     ; Select the 40-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 40 to obtain a word-sized offset in D.
        addb    TEST_X                  ; Accumulate candidate maze column in the working value.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        addd    #8                      ; Accumulate #8 in the working value.
        leay    screen_map,pcr          ; Locate screen_map without depending on its final assembled address.
        ldb     d,y                     ; Fetch D-indexed entry at Y for the next calculation.
        lbsr    prepare_cell_tile       ; Resolve one semantic maze cell and screen tile to framebuffer and tile-source pointers.
        lda     HUD_COLOR               ; Fetch glyph palette pen for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        sta     OBJ_VALUE               ; Commit the prepared value to OBJ_VALUE.
        lda     #8                      ; Prepare #8 for byte/row loop scratch.
        sta     HUD_COUNT               ; Commit the prepared value to byte/row loop scratch.
dpb_row
        lda     #4                      ; Prepare #4 for packed-byte loop scratch.
        sta     HUD_WIDTH               ; Commit the prepared value to packed-byte loop scratch.
dpb_byte
        lda     ,y+                     ; Fetch Y stream, advancing 1 byte for the next store.
        sta     HUD_BYTE                ; Commit the prepared value to saved packed glyph byte.
        anda    #$F0                    ; Keep the high pixel nibble and clear the low nibble.
        cmpa    #$60                    ; Check the working value against #$60, retaining it for the selected path.
        bne     dpb_low                 ; Nonzero result from the #$60 test takes dpb_low.
        lda     HUD_BYTE                ; Fetch saved packed glyph byte for the next calculation.
        anda    #$0F                    ; Keep only the low pixel nibble.
        ora     OBJ_VALUE               ; Combine the current bits with OBJ_VALUE.
        sta     HUD_BYTE                ; Commit the prepared value to saved packed glyph byte.
dpb_low
        lda     HUD_BYTE                ; Fetch saved packed glyph byte for the next calculation.
        anda    #$0F                    ; Keep only the low pixel nibble.
        cmpa    #COLOR_WHITE            ; Check the working value against white pen, retaining it for the selected path.
        bne     dpb_store               ; Nonzero result from the white pen test takes dpb_store.
        lda     HUD_BYTE                ; Fetch saved packed glyph byte for the next calculation.
        anda    #$F0                    ; Keep the high pixel nibble and clear the low nibble.
        ora     HUD_COLOR               ; Combine the current bits with glyph palette pen.
        sta     HUD_BYTE                ; Commit the prepared value to saved packed glyph byte.
dpb_store
        lda     HUD_BYTE                ; Fetch saved packed glyph byte for the next store.
        sta     ,x+                     ; Commit the prepared pixel or record data to the X stream, advancing 1 byte.
        dec     HUD_WIDTH               ; Count down packed-byte loop scratch, zero marks completion.
        bne     dpb_byte                ; Repeat dpb_byte while the counter or cursor has work remaining.
        leax    156,x                   ; Skip the rest of the 160-byte scanline after four packed bytes.
        dec     HUD_COUNT               ; Count down byte/row loop scratch, zero marks completion.
        bne     dpb_row                 ; Repeat dpb_row while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

;==============================================================================
; init_gate_state
;
; Inputs: none
; Returns: A, B, X, Y, CC undefined
; Side effects: copies 20 captured initial states to GATE_STATE.
;==============================================================================
; === Subroutine ===
; Name: init_gate_state
; Type: Subroutine
; Category: maze-and-actors
; Summary: Copy each authored initial orientation into the writable gate-state table.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Three-byte maze_gates definition records.
; Writes: GATE_STATE orientation bytes.
; Side effects: None.
; Invariants: The third byte of each authored record seeds one runtime gate.
; Other entry points: None
; === End ===
init_gate_state
        leax    maze_gates,pcr          ; Locate maze_gates without depending on its final assembled address.
        ldy     #GATE_STATE             ; Use #GATE_STATE as the Y cursor base.
        ldb     #MAZE_GATE_COUNT        ; Select #MAZE_GATE_COUNT for the next operation.
igs_loop
        lda     2,x                     ; Fetch X-relative field at 2 for the next store.
        sta     ,y+                     ; Store the prepared field at the Y stream, advancing 1 byte.
        leax    3,x                     ; Position X at the X-relative field at 3 for the following access.
        decb                            ; Count the current item against the loop limit in B.
        bne     igs_loop                ; Repeat igs_loop while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

;==============================================================================
; init_joystick — configure the PIAs for right-joystick DAC conversion.
;
; Inputs:
;   None
;
; Returns:
;   A, CC — undefined
;
; Side effects:
;   Configures PIA1 PA as input, PIA1 PB as output, PIA2 PA7-PA2 as DAC
;   output, and selects/enables the right joystick analog multiplexer.
;==============================================================================
; === Subroutine ===
; Name: init_joystick
; Type: Subroutine
; Category: input
; Summary: Configure the PIA registers for the selected analog or keyboard input build.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: PIA1_CRA, PIA1_DA, PIA1_CRB, PIA1_DB, PIA2_CRA, PIA2_DA, PIA2_CRB
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
init_joystick
        clr     PIA1_CRA        ; select PIA1 PA direction register
        clr     PIA1_DA         ; all PA bits input, including comparator PA7
        clr     PIA1_CRB        ; select PIA1 PB direction register
        ldd     #$FF34                  ; Prepare #$FF34 for PIA keyboard column select.
        std     PIA1_DB         ; PB output DDR, then data/CB2-low control
        stb     PIA1_CRA        ; data register, static CA2 low: right X

        clr     PIA2_CRA        ; select PIA2 PA direction register
        lda     #$FC                    ; Prepare #$FC for PIA DAC output.
        sta     PIA2_DA         ; PA7-PA2 are the six-bit DAC
        lda     #$04            ; data-register access
        sta     PIA2_CRA                ; Program PIA2_CRA from the prepared value.
        clr     PIA2_CRB                ; Reset PIA2_CRB to its zero state.
        ldd     #$3480          ; analog mux enabled, centred DAC value
        sta     PIA2_CRB                ; Program PIA2_CRB from the prepared value.
        stb     PIA2_DA                 ; Program PIA DAC output from the prepared value.
        rts                             ; Return to the caller.

;==============================================================================
; init_player — initialize the player at maze cell (12,18).
;
; Inputs:
;   None
;
; Returns:
;   A, B, D, CC — undefined
;
; Side effects:
;   Initializes direct-page player state.
;==============================================================================
; === Subroutine ===
; Name: init_player
; Type: Subroutine
; Category: maze-and-actors
; Summary: Reset player movement and seed the stage's player position and facing.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: PLAYER_CELL_X, PLAYER_DIR, PLAYER_FACE, PLAYER_STEP, TURN_SNAP, JOY_DIR, PLAYER_WANT, PLAYER_MANUAL, GATE_ANIM_ID, PLAYER_FB
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
init_player
        ldd     #$0C16                  ; Prepare #$0C16 for player maze column.
        std     PLAYER_CELL_X           ; Commit the prepared value to player maze column.
        clr     PLAYER_DIR      ; initially face and move north
        clr     PLAYER_FACE             ; Reset last active direction, 0..3 to its zero state.
        clr     PLAYER_STEP             ; Reset 2-pixel steps since last cell centre, 0..3 to its zero state.
        clr     TURN_SNAP               ; Reset diagonal late-turn updates remaining, 0..3 to its zero state.
        lda     #DIR_NONE               ; Prepare neutral direction for requested direction or $FF.
        sta     JOY_DIR                 ; Commit the prepared value to requested direction or $FF.
        sta     PLAYER_WANT             ; Commit the prepared value to last non-neutral requested direction.
        clr     PLAYER_MANUAL           ; Reset nonzero after first directional input to its zero state.
        clr     GATE_ANIM_ID            ; Reset gate transition index plus one to its zero state.
        ldd     #$89EC          ; final anchor $75EC plus 32 entrance pixels
        std     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        rts                             ; Return to the caller.

;==============================================================================
; read_joystick — acquire selected controls and resolve four-way direction.
; The exported entry also serves name input. Keyboard builds never select
; analog axes or gate cartridge audio; opposing keys cancel each axis.
;
; Inputs:
;   None
;
; Returns:
;   A, B, CC — undefined
;
; Side effects:
;   Updates JOY_X, JOY_Y, JOY_DX, JOY_DY, and JOY_DIR.
;==============================================================================
; === Subroutine ===
; Name: read_joystick
; Type: Subroutine
; Category: input
; Summary: Sample joystick direction, suppressing player movement writes during wake-only samples.
; Deep dive: screen-flow-and-intermissions
; Arguments: PIA input state, prior sampled state, and axis or key selection
; Returns: Normalized input state, edge bits, or axis sample
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: JOY_X, JOY_Y, JOY_DX, JOY_DY, INITIAL_ENTRY_STATE, PLAYER_MANUAL, PLAYER_DIR
; Writes: PIA2_CRB, PIA1_CRA, PIA1_CRB, JOY_X, JOY_Y, PIA2_DA, PIA1_DB, JOY_DX, JOY_DY, JOY_DIR, PLAYER_WANT, PLAYER_FACE, PLAYER_MANUAL
; Side effects: Temporarily drives keyboard or joystick scan hardware
; Invariants: PIA control and drive state are restored to the runtime convention before return
; Other entry points: None
; === End ===
read_joystick
        ifne    INPUT_JOYSTICK
        lda     #$34            ; static CA2 low: right X
        sta     PIA2_CRB        ; break analog route before selecting joystick
        sta     PIA1_CRA                ; Program PIA1_CRA from the prepared value.
        sta     PIA1_CRB        ; selector 0 = right joystick
        bsr     joy_read_axis           ; Sample and normalize one joystick axis through the PIA comparator.
        stb     JOY_X                   ; Commit the prepared value to analog X 0..63.
        lda     #$3C            ; static CA2 high: right Y
        sta     PIA1_CRA                ; Program PIA1_CRA from the prepared value.
        bsr     joy_read_axis           ; Sample and normalize one joystick axis through the PIA comparator.
        stb     JOY_Y                   ; Commit the prepared value to analog Y 0..63.
        lda     #$80                    ; Prepare #$80 for PIA DAC output.
        sta     PIA2_DA                 ; Program PIA DAC output from the prepared value.
        else
        ifne COMPLETE_PROFILE
        lda     #8              ; RIGHT action bit, then LEFT
        bsr     keyboard_read_axis      ; Turn an opposing key pair into a centred virtual joystick axis.
        stb     JOY_X                   ; Commit the prepared value to analog X 0..63.
        lda     #2              ; DOWN action bit, then UP
        bsr     keyboard_read_axis      ; Turn an opposing key pair into a centred virtual joystick axis.
        stb     JOY_Y                   ; Commit the prepared value to analog Y 0..63.
        else
        lda     #$BF            ; PB6 right, then PB5 left; row PA3
        bsr     keyboard_read_axis      ; Turn an opposing key pair into a centred virtual joystick axis.
        stb     JOY_X                   ; Commit the prepared value to analog X 0..63.
        lda     #$EF            ; PB4 down, then PB3 up; row PA3
        bsr     keyboard_read_axis      ; Turn an opposing key pair into a centred virtual joystick axis.
        stb     JOY_Y                   ; Commit the prepared value to analog Y 0..63.
        lda     #$FF            ; release keyboard columns, preserve CA2/CB2
        sta     PIA1_DB                 ; Program PIA keyboard column select from the prepared value.
        endc
        endc

        lda     JOY_X                   ; Fetch analog X 0..63 for the next calculation.
        suba    #32                     ; Subtract #32 in the working value.
        bpl     rj_x_abs                ; Nonnegative result selects rj_x_abs.
        nega                            ; Reverse the sign of A for the next step.
rj_x_abs
        sta     JOY_DX                  ; Commit the prepared value to absolute X displacement from centre.
        lda     JOY_Y                   ; Fetch analog Y 0..63 for the next calculation.
        suba    #32                     ; Subtract #32 in the working value.
        bpl     rj_y_abs                ; Nonnegative result selects rj_y_abs.
        nega                            ; Reverse the sign of A for the next step.
rj_y_abs
        sta     JOY_DY                  ; Commit the prepared value to absolute Y displacement from centre.

        lda     #DIR_NONE               ; Prepare neutral direction for requested direction or $FF.
        sta     JOY_DIR                 ; Commit the prepared value to requested direction or $FF.
        lda     JOY_DX                  ; Fetch absolute X displacement from centre for the next calculation.
        cmpa    JOY_DY                  ; Check the working value against absolute Y displacement from centre, retaining it for the selected path.
        blo     rj_vertical             ; Below the unsigned bound from the absolute Y displacement from centre test takes rj_vertical.
        cmpa    #8              ; centred dead zone
        bls     rj_done                 ; At or below the unsigned bound from the #8 test takes rj_done.
        lda     JOY_X                   ; Fetch analog X 0..63 for the next calculation.
        cmpa    #32                     ; Check the working value against #32, retaining it for the selected path.
        blo     rj_west                 ; Below the unsigned bound from the #32 test takes rj_west.
        lda     #DIR_EAST               ; Select east direction for the next operation.
        bra     rj_request              ; Continue at rj_request with the current working state.
rj_west
        lda     #DIR_WEST               ; Select west direction for the next operation.
        bra     rj_request              ; Continue at rj_request with the current working state.
rj_vertical
        lda     JOY_DY                  ; Fetch absolute Y displacement from centre for the next calculation.
        cmpa    #8                      ; Check the working value against #8, retaining it for the selected path.
        bls     rj_done                 ; At or below the unsigned bound from the #8 test takes rj_done.
        lda     JOY_Y                   ; Fetch analog Y 0..63 for the next calculation.
        cmpa    #32                     ; Check the working value against #32, retaining it for the selected path.
        blo     rj_north                ; Below the unsigned bound from the #32 test takes rj_north.
        lda     #DIR_SOUTH              ; Select south direction for the next operation.
        bra     rj_request              ; Continue at rj_request with the current working state.
rj_north
        lda     #DIR_NORTH              ; Select north direction for the next operation.
rj_request
        ifne    COMPLETE_PROFILE
        ; A wake-only sample reports direction without controlling the player.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     $028D                   ; Fetch $028D for the next calculation.
        bita    #$40                    ; Test the selected bits of #$40 without consuming the working value.
        puls    a                       ; Recover A for the next operation.
        beq     rj_gameplay_request     ; Zero result: continue normal player input only when the wake-only sampling flag is clear.
        sta     JOY_DIR                 ; Commit the prepared value to requested direction or $FF.
        bra     rj_done                 ; Continue at rj_done with the current working state.
; Continue normal player input only when the wake-only sampling flag is clear.
rj_gameplay_request
        endc
        ; Transfer owns facing and manual state; axes still sample normally.
        tst     INITIAL_ENTRY_STATE     ; Check whether live-only initial marker/maze-entry state before choosing a path.
        bne     rj_done                 ; Nonzero result from the live-only initial marker/maze-entry state test takes rj_done.
        ; Preserve automatic north until the center-stop clears PLAYER_DIR.
        ldb     PLAYER_MANUAL           ; Fetch nonzero after first directional input for the next calculation.
        orb     PLAYER_DIR              ; Combine the current bits with active direction or $FF.
        beq     rj_done                 ; Zero result selects rj_done.
        sta     JOY_DIR                 ; Commit the prepared value to requested direction or $FF.
        sta     PLAYER_WANT      ; buffer turns across intermediate steps
        sta     PLAYER_FACE      ; facing follows live input even when blocked
        lda     #1                      ; Prepare #1 for nonzero after first directional input.
        sta     PLAYER_MANUAL           ; Commit the prepared value to nonzero after first directional input.
rj_done
        rts                             ; Return to the caller.

;==============================================================================
; joy_read_axis — convert the selected analog joystick axis through the DAC.
;
; Inputs:
;   PIA1 CA2/CB2 — selected analog source
;
; Returns:
;   B — position, 0..63
;   A, CC — undefined
;
; Side effects:
;   Sweeps the PIA2 DAC output.
;==============================================================================
        ifne    INPUT_JOYSTICK
; === Subroutine ===
; Name: joy_read_axis
; Type: Subroutine
; Category: input
; Summary: Sample and normalize one joystick axis through the PIA comparator.
; Deep dive: screen-flow-and-intermissions
; Arguments: PIA mux already selects the requested axis.
; Returns: B = normalized analog sample in the range 0..63.
; Clobbers: A, B and CC.
; Reads: PIA1_DA
; Writes: PIA2_DA
; Side effects: Temporarily drives keyboard or joystick scan hardware
; Invariants: PIA control and drive state are restored to the runtime convention before return
; Other entry points: None
; === End ===
joy_read_axis
        clrb                            ; Begin the DAC sweep at its lowest voltage.
jra_loop
        stb     PIA2_DA                 ; Drive the current coarse threshold through the DAC.
        lda     PIA1_DA                 ; Sample the joystick comparator on PIA1 port A bit seven.
        bpl     jra_refine      ; PA7 clear: DAC reached analog voltage
        addb    #8                      ; Advance eight DAC units per coarse step.
        bcc     jra_loop                ; Carry clear selects jra_loop.
        ldb     #$FC                    ; Clamp the last DAC level if the coarse threshold wrapped.
        bra     jra_done                ; Continue at jra_done with the current working state.
jra_refine
        subb    #4              ; test the skipped midpoint
        bcc     jra_refine_test         ; Carry clear selects jra_refine_test.
        clrb                            ; Start the next calculation or result with B cleared.
        bra     jra_done                ; Continue at jra_done with the current working state.
jra_refine_test
        stb     PIA2_DA                 ; Program PIA DAC output from the prepared value.
        lda     PIA1_DA                 ; Test PIA keyboard rows or joystick comparator while loading the working value into A.
        bpl     jra_done                ; Nonnegative result selects jra_done.
        addb    #4                      ; Accumulate #4 in the working value.
jra_done
        lsrb                            ; Shift B toward the low bits and expose its outgoing bit in carry.
        lsrb                            ; Shift B toward the low bits and expose its outgoing bit in carry.
        rts                             ; Return to the caller.
        else
; A = positive-key column mask. Next lower column is its opposing key.
; B = 0,32,64 for negative, neutral (including both held), positive.
; X/Y/U remain untouched; only keyboard data registers are accessed.
; === Subroutine ===
; Name: keyboard_read_axis
; Type: Subroutine
; Category: input
; Summary: Turn an opposing key pair into a centred virtual joystick axis.
; Deep dive: screen-flow-and-intermissions
; Arguments: A = positive-key column mask.
; Returns: B = 0 negative, 32 neutral or 64 positive.
; Clobbers: A, B and CC.
; Reads: PIA1_DA
; Writes: PIA1_DB
; Side effects: Temporarily drives keyboard or joystick scan hardware
; Invariants: PIA control and drive state are restored to the runtime convention before return
; Other entry points: None
; === End ===
keyboard_read_axis
        ifne COMPLETE_PROFILE
        ldb     #32                     ; Use 32 as the immediate value for the following calculation.
        bita    $0296                   ; Test the selected bits of cached held-key mask without consuming the working value.
        beq     kra_negative            ; Zero result from the cached held-key mask test takes kra_negative.
        addb    #32                     ; Accumulate #32 in the working value.
kra_negative
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        bita    $0296                   ; Test the selected bits of cached held-key mask without consuming the working value.
        beq     kra_done                ; Zero result from the cached held-key mask test takes kra_done.
        subb    #32                     ; Subtract #32 in the working value.
kra_done
        rts                             ; Return to the caller.
        else
        ldb     #32                     ; Use 32 as the immediate value for the following calculation.
        sta     PIA1_DB                 ; Program PIA keyboard column select from the prepared value.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     PIA1_DA                 ; Fetch PIA keyboard rows or joystick comparator for the next calculation.
        bita    #$08                    ; Test the selected bits of #$08 without consuming the working value.
        bne     kra_negative            ; Nonzero result from the #$08 test takes kra_negative.
        addb    #32                     ; Accumulate #32 in the working value.
kra_negative
        puls    a                       ; Recover A for the next operation.
        asra                    ; move active-low column right, filling with 1
        sta     PIA1_DB                 ; Program PIA keyboard column select from the prepared value.
        lda     PIA1_DA                 ; Fetch PIA keyboard rows or joystick comparator for the next calculation.
        bita    #$08                    ; Test the selected bits of #$08 without consuming the working value.
        bne     kra_done                ; Nonzero result from the #$08 test takes kra_done.
        subb    #32                     ; Subtract #32 in the working value.
kra_done
        rts                             ; Return to the caller.
        endc
        endc

;==============================================================================
; player_tick — restore, move, collect a dot, and redraw the player.
;
; Inputs:
;   Direct-page player and joystick state
;
; Returns:
;   A, B, D, X, Y, U, CC — undefined
;
; Side effects:
;   Updates player state, framebuffer, saved background, and MAZE_STATE.
;==============================================================================
; === Subroutine ===
; Name: player_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance player state for one scheduled tick.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current actor coordinates, direction, maze topology, gate state, and collision state
; Returns: A legality result, selected direction, contact result, or updated actor state
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_ERASED, PLAYER_FB, PLAYER_MANUAL, JOY_DIR, TURN_SNAP, PLAYER_STEP, PLAYER_WANT, PLAYER_DIR, PLAYER_CELL_X, PLAYER_CELL_Y, TURN_OLD, DEATH_STATE, PICKUP_TIMER, RENDER_FLAGS
; Writes: PLAYER_OLD_FB, PLAYER_ERASED, PLAYER_FACE, PLAYER_STEP, PLAYER_CELL_X, PLAYER_CELL_Y, PLAYER_DIR, TEST_X, TEST_Y, TEST_DIR, TURN_OLD, TURN_SNAP, PLAYER_WANT, PLAYER_FB, RENDER_FLAGS
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
player_tick
        tst     PLAYER_ERASED           ; Check whether nonzero after old player background is exposed before choosing a path.
        bne     pt_snapshot_ready       ; Nonzero result from the nonzero after old player background is exposed test takes pt_snapshot_ready.
        ldd     PLAYER_FB               ; Fetch current player sprite origin for the next store.
        std     PLAYER_OLD_FB           ; Commit the prepared value to previous saved sprite origin.
        clr     PLAYER_ERASED           ; Reset nonzero after old player background is exposed to its zero state.
pt_snapshot_ready
        ifne COMPLETE_PROFILE
        lbsr    skull_tick              ; Dispatch an aligned pending drop or safe departure check through the page-$27 controller.
        endc
; Named internal control point within the enclosing routine
pt_alive
        lda     PLAYER_MANUAL           ; Test nonzero after first directional input while loading the working value into A.
        beq     pt_input_active  ; preserve automatic entrance movement
        lda     JOY_DIR                 ; Fetch requested direction or $FF for the next calculation.
        cmpa    #DIR_NONE               ; Check the working value against neutral direction, retaining it for the selected path.
        lbeq    pt_draw          ; neutral stops immediately without losing buffered turn
pt_input_active
        lda     TURN_SNAP               ; Test diagonal late-turn updates remaining, 0..3 while loading the working value into A.
        lbne    pt_snap_advance         ; Nonzero result selects pt_snap_advance.
        lda     PLAYER_STEP             ; Test 2-pixel steps since last cell centre, 0..3 while loading the working value into A.
        lbeq    pt_at_center            ; Zero result selects pt_at_center.
        lda     PLAYER_MANUAL           ; Test nonzero after first directional input while loading the working value into A.
        lbeq    pt_advance       ; preserve the automatic entrance movement
        lda     PLAYER_WANT      ; arcade request persists through neutral input
        cmpa    PLAYER_DIR              ; Check the working value against active direction or $FF, retaining it for the selected path.
        lbeq    pt_advance              ; Zero result from the active direction or $FF test takes pt_advance.
        eora    #2              ; opposite directions differ by bit 1
        cmpa    PLAYER_DIR              ; Check the working value against active direction or $FF, retaining it for the selected path.
        bne     pt_try_late_turn        ; Nonzero result from the active direction or $FF test takes pt_try_late_turn.
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next store.
        sta     PLAYER_FACE             ; Commit the prepared value to last active direction, 0..3.
        lda     #4                      ; Use 4 as the immediate comparison or update value.
        suba    PLAYER_STEP             ; Subtract 2-pixel steps since last cell centre, 0..3 in the working value.
        sta     PLAYER_STEP             ; Commit the prepared value to 2-pixel steps since last cell centre, 0..3.
        lda     PLAYER_DIR      ; rebase against the old direction's target
        beq     pt_rebase_north         ; Zero result selects pt_rebase_north.
        cmpa    #DIR_EAST               ; Check the working value against east direction, retaining it for the selected path.
        beq     pt_rebase_east          ; Zero result from the east direction test takes pt_rebase_east.
        cmpa    #DIR_SOUTH              ; Check the working value against south direction, retaining it for the selected path.
        beq     pt_rebase_south         ; Zero result from the south direction test takes pt_rebase_south.
        dec     PLAYER_CELL_X           ; Count down player maze column, zero marks completion.
        bra     pt_reversed             ; Continue at pt_reversed with the current working state.
pt_rebase_north
        dec     PLAYER_CELL_Y           ; Count down player maze row, zero marks completion.
        bra     pt_reversed             ; Continue at pt_reversed with the current working state.
pt_rebase_east
        inc     PLAYER_CELL_X           ; Advance player maze column, record the new state.
        bra     pt_reversed             ; Continue at pt_reversed with the current working state.
pt_rebase_south
        inc     PLAYER_CELL_Y           ; Advance player maze row, record the new state.
pt_reversed
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next store.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        lbra    pt_advance              ; Continue at pt_advance with the current working state.
; A late perpendicular request probes a near-center turn without committing gate state until the route is admitted.
pt_try_late_turn
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next calculation.
        lbsr    can_move         ; test from the last aligned cell; may turn gate
        bcs     pt_begin_late_turn      ; Carry set selects pt_begin_late_turn.
        ; A rejected current-cell turn may be legal at the next center.  Keep
        ; the preview read-only until the old-axis move reaches step 3.
        lda     PLAYER_CELL_X           ; Fetch player maze column for the next store.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        lda     PLAYER_CELL_Y           ; Fetch player maze row for the next store.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        lda     PLAYER_DIR              ; Fetch active direction or $FF for the next store.
        sta     TEST_DIR                ; Commit the prepared value to candidate move direction.
        lbsr    cm_step_test            ; Advance the probe origin by one cardinal cell using TEST_DIR without reading world state.
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next store.
        sta     TEST_DIR                ; Commit the prepared value to candidate move direction.
        lbsr    cm_admit_from_test      ; Classify one candidate cell against ordinary navigation or current gate state without committing gameplay or render state.
        lbcc    pt_draw                 ; Carry clear selects pt_draw.
        pshs    b                       ; Keep B on the stack across the next operation.
        ldb     PLAYER_STEP             ; Fetch 2-pixel steps since last cell centre, 0..3 for the next calculation.
        cmpb    #3                      ; Check the working value against #3, retaining it for the selected path.
        puls    b                       ; Recover B for the next operation.
        lbne    pt_advance              ; Nonzero result selects pt_advance.
        tsta                            ; Check whether A is zero or negative before choosing a path.
        lbeq    pt_advance              ; Zero result selects pt_advance.
        lbsr    cm_commit               ; Commit the deferred gate-state action, animation metadata, and existing gate redraw.
        lbra    pt_advance              ; Continue at pt_advance with the current working state.
pt_begin_late_turn
        lda     PLAYER_DIR              ; Fetch active direction or $FF for the next store.
        sta     TURN_OLD                ; Commit the prepared value to direction being corrected during late turn.
        lda     PLAYER_STEP             ; Fetch 2-pixel steps since last cell centre, 0..3 for the next store.
        sta     TURN_SNAP               ; Commit the prepared value to diagonal late-turn updates remaining, 0..3.
        clr     PLAYER_STEP             ; Reset 2-pixel steps since last cell centre, 0..3 to its zero state.
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next store.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        sta     PLAYER_FACE             ; Commit the prepared value to last active direction, 0..3.
        lbra    pt_draw          ; arcade shows the new face before diagonal snap
pt_at_center
        lda     PLAYER_MANUAL           ; Test nonzero after first directional input while loading the working value into A.
        bne     pt_choose_direction     ; Nonzero result selects pt_choose_direction.
        lda     PLAYER_CELL_X           ; Fetch player maze column for the next calculation.
        cmpa    #12                     ; Check the working value against #12, retaining it for the selected path.
        bne     pt_choose_direction     ; Nonzero result from the #12 test takes pt_choose_direction.
        lda     PLAYER_CELL_Y           ; Fetch player maze row for the next calculation.
        cmpa    #18                     ; Check the working value against #18, retaining it for the selected path.
        bne     pt_choose_direction     ; Nonzero result from the #18 test takes pt_choose_direction.
        lda     #DIR_NONE               ; Prepare neutral direction for active direction or $FF.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        sta     PLAYER_WANT             ; Commit the prepared value to last non-neutral requested direction.
        lbra    pt_draw                 ; Continue at pt_draw with the current working state.
pt_choose_direction
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next calculation.
        cmpa    #DIR_NONE               ; Check the working value against neutral direction, retaining it for the selected path.
        beq     pt_check_active         ; Zero result from the neutral direction test takes pt_check_active.
        lbsr    can_move                ; Probe the requested maze edge and commit a gate rotation only on admitted movement.
        bcc     pt_blocked_request      ; Carry clear selects pt_blocked_request.
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next store.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        sta     PLAYER_FACE             ; Commit the prepared value to last active direction, 0..3.
        bra     pt_check_active         ; Continue at pt_check_active with the current working state.
pt_blocked_request
        lda     #DIR_NONE               ; Prepare neutral direction for active direction or $FF.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        lbra    pt_draw                 ; Continue at pt_draw with the current working state.
pt_check_active
        lda     PLAYER_DIR              ; Fetch active direction or $FF for the next calculation.
        cmpa    #DIR_NONE               ; Check the working value against neutral direction, retaining it for the selected path.
        lbeq    pt_draw                 ; Zero result from the neutral direction test takes pt_draw.
        lbsr    can_move                ; Probe the requested maze edge and commit a gate rotation only on admitted movement.
        bcs     pt_advance              ; Carry set selects pt_advance.
        lda     #DIR_NONE               ; Prepare neutral direction for active direction or $FF.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        lbra    pt_draw                 ; Continue at pt_draw with the current working state.

pt_snap_advance
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        lda     TURN_OLD                ; Test direction being corrected during late turn while loading the working value into A.
        beq     pt_snap_from_north      ; Zero result selects pt_snap_from_north.
        cmpa    #DIR_EAST               ; Check the working value against east direction, retaining it for the selected path.
        beq     pt_snap_from_east       ; Zero result from the east direction test takes pt_snap_from_east.
        cmpa    #DIR_SOUTH              ; Check the working value against south direction, retaining it for the selected path.
        beq     pt_snap_from_south      ; Zero result from the south direction test takes pt_snap_from_south.
        leax    1,x              ; reverse old West movement
        bra     pt_snap_new_axis        ; Continue at pt_snap_new_axis with the current working state.
pt_snap_from_north
        leax    320,x                   ; Advance X by two 160-byte scanlines.
        bra     pt_snap_new_axis        ; Continue at pt_snap_new_axis with the current working state.
pt_snap_from_east
        leax    -1,x                    ; Count down in X, setting Z at the end of the loop.
        bra     pt_snap_new_axis        ; Continue at pt_snap_new_axis with the current working state.
pt_snap_from_south
        leax    -320,x                  ; Position X at the X-relative field at -320 for the following access.
pt_snap_new_axis
        lda     PLAYER_DIR              ; Test active direction or $FF while loading the working value into A.
        beq     pt_snap_north           ; Zero result selects pt_snap_north.
        cmpa    #DIR_EAST               ; Check the working value against east direction, retaining it for the selected path.
        beq     pt_snap_east            ; Zero result from the east direction test takes pt_snap_east.
        cmpa    #DIR_SOUTH              ; Check the working value against south direction, retaining it for the selected path.
        beq     pt_snap_south           ; Zero result from the south direction test takes pt_snap_south.
        leax    -1,x                    ; Count down in X, setting Z at the end of the loop.
        bra     pt_snap_store           ; Continue at pt_snap_store with the current working state.
pt_snap_north
        leax    -320,x                  ; Position X at the X-relative field at -320 for the following access.
        bra     pt_snap_store           ; Continue at pt_snap_store with the current working state.
pt_snap_east
        leax    1,x                     ; Position X at the X-relative field at 1 for the following access.
        bra     pt_snap_store           ; Continue at pt_snap_store with the current working state.
pt_snap_south
        leax    320,x                   ; Advance X by two 160-byte scanlines.
pt_snap_store
        stx     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        inc     PLAYER_STEP             ; Advance 2-pixel steps since last cell centre, 0..3, record the new state.
        dec     TURN_SNAP               ; Count down diagonal late-turn updates remaining, 0..3, zero marks completion.
        bra     pt_draw                 ; Continue at pt_draw with the current working state.

pt_advance
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        lda     PLAYER_DIR              ; Test active direction or $FF while loading the working value into A.
        beq     pt_north                ; Zero result selects pt_north.
        cmpa    #DIR_EAST               ; Check the working value against east direction, retaining it for the selected path.
        beq     pt_east                 ; Zero result from the east direction test takes pt_east.
        cmpa    #DIR_SOUTH              ; Check the working value against south direction, retaining it for the selected path.
        beq     pt_south                ; Zero result from the south direction test takes pt_south.
        leax    -1,x                    ; Count down in X, setting Z at the end of the loop.
        bra     pt_store_fb             ; Continue at pt_store_fb with the current working state.
pt_north
        leax    -320,x                  ; Position X at the X-relative field at -320 for the following access.
        bra     pt_store_fb             ; Continue at pt_store_fb with the current working state.
pt_east
        leax    1,x                     ; Position X at the X-relative field at 1 for the following access.
        bra     pt_store_fb             ; Continue at pt_store_fb with the current working state.
pt_south
        leax    320,x                   ; Advance X by two 160-byte scanlines.
pt_store_fb
        stx     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        inc     PLAYER_STEP             ; Advance 2-pixel steps since last cell centre, 0..3, record the new state.
        lda     PLAYER_STEP             ; Fetch 2-pixel steps since last cell centre, 0..3 for the next calculation.
        cmpa    #4                      ; Check the working value against #4, retaining it for the selected path.
        blo     pt_draw                 ; Below the unsigned bound from the #4 test takes pt_draw.
        clr     PLAYER_STEP             ; Reset 2-pixel steps since last cell centre, 0..3 to its zero state.
        lda     PLAYER_DIR              ; Test active direction or $FF while loading the working value into A.
        beq     pt_cell_north           ; Zero result selects pt_cell_north.
        cmpa    #DIR_EAST               ; Check the working value against east direction, retaining it for the selected path.
        beq     pt_cell_east            ; Zero result from the east direction test takes pt_cell_east.
        cmpa    #DIR_SOUTH              ; Check the working value against south direction, retaining it for the selected path.
        beq     pt_cell_south           ; Zero result from the south direction test takes pt_cell_south.
        dec     PLAYER_CELL_X           ; Count down player maze column, zero marks completion.
        bra     pt_arrived              ; Continue at pt_arrived with the current working state.
pt_cell_north
        dec     PLAYER_CELL_Y           ; Count down player maze row, zero marks completion.
        bra     pt_arrived              ; Continue at pt_arrived with the current working state.
pt_cell_east
        inc     PLAYER_CELL_X           ; Advance player maze column, record the new state.
        bra     pt_arrived              ; Continue at pt_arrived with the current working state.
pt_cell_south
        inc     PLAYER_CELL_Y           ; Advance player maze row, record the new state.
; A completed cell step admits collision and pickup work at the new logical coordinate.
pt_arrived
        ifne COMPLETE_PROFILE
        lbsr    skull_tick              ; Dispatch an aligned pending drop or safe departure check through the page-$27 controller.
        endc
        lbsr    check_entity_pickup     ; Resolve a live entity at the player cell and dispatch its skull, heart or letter effect.
        lda     DEATH_STATE             ; Test 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over while loading the working value into A.
        bne     pt_draw                 ; Nonzero result selects pt_draw.
        lbsr    eat_dot                 ; Consume the current maze dot, update score and remaining-dot state, and queue the required HUD or stage work.
pt_draw
        lda     DEATH_STATE             ; Test 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over while loading the working value into A.
        bne     pt_done                 ; Nonzero result selects pt_done.
        lda     PICKUP_TIMER            ; Test score-sprite hold while loading the working value into A.
        bne     pt_done                 ; Nonzero result selects pt_done.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_PLAYER              ; Combine the current bits with #RF_PLAYER.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
pt_done
        rts                             ; Return to the caller.

; Restore the old player rectangle only when another renderer must mutate the
; maze beneath it during this tick. Ordinary movement remains off-screen.
; === Subroutine ===
; Name: expose_player_background
; Type: Subroutine
; Category: framebuffer
; Summary: Set the request to expose the old player background during composition.
; Deep dive: framebuffer-publication
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_ERASED.
; Writes: PLAYER_ERASED, set on the first request.
; Side effects: Queues exposure for compositor consumption.
; Invariants: Subsequent requests leave the flag set.
; Other entry points: None
; === End ===
expose_player_background
        tst     PLAYER_ERASED           ; Check whether nonzero after old player background is exposed before choosing a path.
        bne     epb_done                ; Nonzero result from the nonzero after old player background is exposed test takes epb_done.
        inc     PLAYER_ERASED           ; Advance nonzero after old player background is exposed, record the new state.
epb_done
        rts                             ; Return to the caller.

;==============================================================================
; player_cell_offset — return row*24+column for the current maze cell.
;
; Inputs:
;   PLAYER_CELL_X, PLAYER_CELL_Y
;
; Returns:
;   D — row-major maze offset, 0..575
;   CC — undefined
;==============================================================================
; === Subroutine ===
; Name: player_cell_offset
; Type: Subroutine
; Category: maze-and-actors
; Summary: Convert the player's semantic cell coordinates into a row-major maze offset.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current PLAYER_CELL_X/Y.
; Returns: D = row-major cell offset.
; Clobbers: A, B and CC.
; Reads: PLAYER_CELL_X and PLAYER_CELL_Y.
; Writes: None.
; Side effects: None.
; Invariants: The maze has 24 columns. Add column carry into the high offset byte.
; Other entry points: None
; === End ===
player_cell_offset
        lda     #24                     ; Use 24 as the immediate value for the following calculation.
        ldb     PLAYER_CELL_Y           ; Fetch player maze row for the next calculation.
        mul                             ; Form the unsigned byte product in D for a word-sized offset or value.
        addb    PLAYER_CELL_X           ; Accumulate player maze column in the working value.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        rts                             ; Return to the caller.

;==============================================================================
; can_move — test the current cell's navigation bit for a direction.
;
; Inputs:
;   A — direction, 0=N, 1=E, 2=S, 3=W
;
; Returns:
;   C — set if passable, clear if blocked
;   A, B, D, X, Y, CC — otherwise undefined
;==============================================================================
; Side effects: a legal endpoint push updates GATE_STATE and redraws the gate.
; === Subroutine ===
; Name: can_move
; Type: Subroutine
; Category: maze-and-actors
; Summary: Probe the requested maze edge and commit a gate rotation only on admitted movement.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current actor coordinates, direction, maze topology, gate state, and collision state
; Returns: A legality result, selected direction, contact result, or updated actor state
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_CELL_X, PLAYER_CELL_Y
; Writes: TEST_DIR, TEST_X, TEST_Y
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
can_move
        sta     TEST_DIR                ; Commit the prepared value to candidate move direction.
        lda     PLAYER_CELL_X           ; Fetch player maze column for the next store.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        lda     PLAYER_CELL_Y           ; Fetch player maze row for the next store.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.

        bsr     cm_admit_from_test      ; Classify one candidate cell against ordinary navigation or current gate state without committing gameplay or render state.
        bcc     cm_adapter_done         ; Carry clear selects cm_adapter_done.
        tsta                            ; Check whether A is zero or negative before choosing a path.
        beq     cm_adapter_done         ; Zero result selects cm_adapter_done.
        lbsr    cm_commit               ; Commit the deferred gate-state action, animation metadata, and existing gate redraw.
        orcc    #$01            ; queue_gate_render does not preserve carry
cm_adapter_done
        rts                             ; Return with carry set.

;==============================================================================
; cm_admit_from_test
;
; Inputs: TEST_X/Y is an origin cell center; TEST_DIR is a cardinal request.
; Returns: C set when admitted; A=0 means no gate action, A=1..4 means the
;          new gate state is A-1; B is animation style when A is nonzero.
; Side effects: TEST_*, GATE_ID, GATE_X and GATE_Y scratch only.
;==============================================================================
; Separate movement admission from committing the deferred gate rotation so speculative probes can share the same geometry.
; === Subroutine ===
; Name: cm_admit_from_test
; Type: Subroutine
; Category: maze-and-actors
; Summary: Classify one candidate cell against ordinary navigation or current gate state without committing gameplay or render state.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: TEST_X/Y origin coordinates, cardinal TEST_DIR, maze navigation and gate tables, and current GATE_STATE
; Returns: C set on admission; A=0 for ordinary or no-action admission, or A=1..4 for a deferred gate-state action; B is the animation style only when A is nonzero
; Clobbers: A, B, D, X, and condition codes; TEST_X/Y and GATE_ID/X/Y are probe scratch
; Reads: TEST_X, TEST_Y, GATE_ID, GATE_X, GATE_Y, TEST_DIR
; Writes: GATE_ID, GATE_X, GATE_Y
; Side effects: Classifies a move and any endpoint rotation action without committing a gate or queueing a redraw
; Invariants: A=0 means ordinary/no-action admission; A=1..4 encodes new gate state A-1 and B carries the requested style; authoritative world and visible rendering remain unchanged
; Other entry points: None
; === End ===
cm_admit_from_test
        lbsr    cm_step_test            ; Advance the probe origin by one cardinal cell using TEST_DIR without reading world state.
; Internal branch target that rejects TEST_X/Y outside the authored maze bounds; it is not a public routine or data owner.
cm_bounds
        lda     TEST_X                  ; Fetch candidate maze column for the next calculation.
        cmpa    #MAZE_WIDTH             ; Check the working value against #MAZE_WIDTH, retaining it for the selected path.
        lbhs    cm_blocked              ; At or above the unsigned bound from the #MAZE_WIDTH test takes cm_blocked.
        lda     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        cmpa    #MAZE_HEIGHT            ; Check the working value against #MAZE_HEIGHT, retaining it for the selected path.
        lbhs    cm_blocked              ; At or above the unsigned bound from the #MAZE_HEIGHT test takes cm_blocked.
        lbsr    test_cell_offset        ; Convert TEST_X/Y to a row-major maze offset in D.
        leax    maze_gate_owner,pcr     ; Locate maze_gate_owner without depending on its final assembled address.
        lda     d,x                     ; Test D-indexed entry at X while loading the working value into A.
        lbeq    cm_regular              ; Zero result selects cm_regular.
        deca                            ; Count the current item against the loop limit in A.
        sta     GATE_ID                 ; Commit the prepared value to current gate index.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
        leax    maze_gates,pcr          ; Locate maze_gates without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     ,x                      ; Fetch byte or word at X for the next store.
        sta     GATE_X                  ; Commit the prepared value to active gate pivot column.
        lda     1,x                     ; Fetch X-relative field at 1 for the next store.
        sta     GATE_Y                  ; Commit the prepared value to active gate pivot row.
        ldx     #GATE_STATE             ; Use #GATE_STATE as the X cursor base.
        ldb     GATE_ID                 ; Fetch current gate index for the next calculation.
        lda     b,x                     ; Fetch B-indexed entry at X for the next calculation.

        ; Both corridors parallel to the current bar remain open.  The four
        ; states retain rotation direction, but collision depends on parity.
        bita    #1                      ; Test the selected bits of #1 without consuming the working value.
        bne     cm_check_vertical_passages ; Nonzero result from the #1 test takes cm_check_vertical_passages.
        lda     TEST_X                  ; Fetch candidate maze column for the next calculation.
        cmpa    GATE_X                  ; Check the working value against active gate pivot column, retaining it for the selected path.
        bne     cm_try_rotate           ; Nonzero result from the active gate pivot column test takes cm_try_rotate.
        lda     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        suba    GATE_Y                  ; Subtract active gate pivot row in the working value.
        cmpa    #1                      ; Check the working value against #1, retaining it for the selected path.
        beq     cm_pass_horizontal      ; Zero result from the #1 test takes cm_pass_horizontal.
        cmpa    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        bne     cm_try_rotate           ; Nonzero result from the #$FF test takes cm_try_rotate.
        bra     cm_pass_horizontal      ; Continue at cm_pass_horizontal with the current working state.
cm_check_vertical_passages
        lda     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        cmpa    GATE_Y                  ; Check the working value against active gate pivot row, retaining it for the selected path.
        bne     cm_try_rotate           ; Nonzero result from the active gate pivot row test takes cm_try_rotate.
        lda     TEST_X                  ; Fetch candidate maze column for the next calculation.
        suba    GATE_X                  ; Subtract active gate pivot column in the working value.
        cmpa    #1                      ; Check the working value against #1, retaining it for the selected path.
        beq     cm_pass_vertical        ; Zero result from the #1 test takes cm_pass_vertical.
        cmpa    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        bne     cm_try_rotate           ; Nonzero result from the #$FF test takes cm_try_rotate.
        bra     cm_pass_vertical        ; Continue at cm_pass_vertical with the current working state.

cm_pass_horizontal
        lda     TEST_DIR                ; Fetch candidate move direction for the next calculation.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        bcc     cm_try_rotate           ; Carry clear selects cm_try_rotate.
        lbra    cm_allowed              ; Continue at cm_allowed with the current working state.

cm_pass_vertical
        lda     TEST_DIR                ; Fetch candidate move direction for the next calculation.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        bcs     cm_try_rotate           ; Carry set selects cm_try_rotate.
        lbra    cm_allowed              ; Continue at cm_allowed with the current working state.

cm_try_rotate
        ; Rotation requires a perpendicular push on a gate endpoint.
        ldx     #GATE_STATE             ; Use #GATE_STATE as the X cursor base.
        ldb     GATE_ID                 ; Fetch current gate index for the next calculation.
        lda     b,x                     ; Fetch B-indexed entry at X for the next calculation.
        tfr     a,b                     ; Carry the working value in A forward in B.
        eorb    TEST_DIR                ; Toggle bits selected by candidate move direction.
        bitb    #1                      ; Test the selected bits of #1 without consuming the working value.
        bne     cm_blocked              ; Nonzero result from the #1 test takes cm_blocked.
        bita    #1                      ; Test the selected bits of #1 without consuming the working value.
        bne     cm_vertical_bar         ; Nonzero result from the #1 test takes cm_vertical_bar.
        lda     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        cmpa    GATE_Y                  ; Check the working value against active gate pivot row, retaining it for the selected path.
        bne     cm_blocked              ; Nonzero result from the active gate pivot row test takes cm_blocked.
        lda     TEST_X                  ; Fetch candidate maze column for the next calculation.
        cmpa    GATE_X                  ; Check the working value against active gate pivot column, retaining it for the selected path.
        blo     cm_set_west             ; Below the unsigned bound from the active gate pivot column test takes cm_set_west.
        bhi     cm_set_east             ; Above the unsigned bound selects cm_set_east.
        bra     cm_blocked              ; Continue at cm_blocked with the current working state.
cm_set_west
        ldb     TEST_DIR                ; Fetch candidate move direction for the next calculation.
        lsrb                            ; Shift B toward the low bits and expose its outgoing bit in carry.
        eorb    #1                      ; Toggle bits selected by #1.
        lda     #2              ; committed state 1, encoded as action 2
        bra     cm_admitted             ; Continue at cm_admitted with the current working state.
cm_set_east
        ldb     TEST_DIR                ; Fetch candidate move direction for the next calculation.
        lsrb                            ; Shift B toward the low bits and expose its outgoing bit in carry.
        lda     #4              ; committed state 3, encoded as action 4
        bra     cm_admitted             ; Continue at cm_admitted with the current working state.

        ; A vertical bar rotates only when a horizontal move pushes an end.
cm_vertical_bar
        lda     TEST_X                  ; Fetch candidate maze column for the next calculation.
        cmpa    GATE_X                  ; Check the working value against active gate pivot column, retaining it for the selected path.
        bne     cm_blocked              ; Nonzero result from the active gate pivot column test takes cm_blocked.
        lda     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        cmpa    GATE_Y                  ; Check the working value against active gate pivot row, retaining it for the selected path.
        blo     cm_set_north            ; Below the unsigned bound from the active gate pivot row test takes cm_set_north.
        bhi     cm_set_south            ; Above the unsigned bound selects cm_set_south.
        bra     cm_blocked              ; Continue at cm_blocked with the current working state.
cm_set_north
        ldb     TEST_DIR                ; Fetch candidate move direction for the next calculation.
        lsrb                            ; Shift B toward the low bits and expose its outgoing bit in carry.
        lda     #1              ; committed state 0, encoded as action 1
        bra     cm_admitted             ; Continue at cm_admitted with the current working state.
cm_set_south
        ldb     TEST_DIR                ; Fetch candidate move direction for the next calculation.
        lsrb                            ; Shift B toward the low bits and expose its outgoing bit in carry.
        eorb    #1                      ; Toggle bits selected by #1.
        lda     #3              ; committed state 2, encoded as action 3
        bra     cm_admitted             ; Continue at cm_admitted with the current working state.

cm_regular
        bsr    test_cell_offset         ; Convert TEST_X/Y to a row-major maze offset in D.
        leax    maze_nav,pcr            ; Locate maze_nav without depending on its final assembled address.
        ldb     d,x                     ; Fetch D-indexed entry at X for the next calculation.
        leax    cm_entry_masks,pcr      ; Locate cm_entry_masks without depending on its final assembled address.
        lda     TEST_DIR                ; Fetch candidate move direction for the next calculation.
        andb    a,x             ; target must admit the reciprocal direction
        beq     cm_blocked              ; Zero result selects cm_blocked.
cm_allowed
        clra                            ; Start the next calculation or result with A cleared.
cm_admitted
        orcc    #$01                    ; Set carry.
        rts                             ; Return with carry set.
cm_blocked
        andcc   #$FE                    ; Clear carry.
        rts                             ; Return with carry clear.

; Inputs: A=deferred gate action (new state + 1), B=animation style,
;         GATE_ID=gate index.
; Side effects: commits gate state/style and queues the existing redraw.
; === Subroutine ===
; Name: cm_commit
; Type: Subroutine
; Category: maze-and-actors
; Summary: Commit the deferred gate-state action, animation metadata, and existing gate redraw.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GATE_ID
; Writes: GATE_ANIM_STYLE, AI_BFS_HEAD, AI_BFS_TAIL, GATE_ANIM_ID, GATE_COMPOSE_MODE
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
cm_commit
        stb     GATE_ANIM_STYLE         ; Commit the prepared value to 0=slash, 1=backslash.
        deca                            ; Count the current item against the loop limit in A.
        ldx     #GATE_STATE             ; Use #GATE_STATE as the X cursor base.
        ldb     GATE_ID                 ; Fetch current gate index for the next store.
        sta     b,x                     ; Store the prepared field at the B-indexed entry at X.
        ; Discard the working sweep. The chooser rechecks live legality
        ; before using a direction from the last completed sweep.
        clr     AI_BFS_HEAD             ; Reset pursuit queue read cursor to its zero state.
        clr     AI_BFS_TAIL             ; Reset pursuit queue write cursor to its zero state.
        lda     GATE_ID                 ; Fetch current gate index for the next calculation.
        inca                            ; Advance the byte index or count in A.
        sta     GATE_ANIM_ID            ; Commit the prepared value to gate transition index plus one.
        clr     GATE_COMPOSE_MODE       ; Reset 0=diagonal intermediate, 1=final gate state to its zero state.
        lbra    queue_gate_render       ; Continue at queue_gate_render with the current working state.

; === Table ===
; Name: cm_entry_masks
; Type: Table
; Category: maze-and-actors
; Summary: Direction-indexed navigation masks selecting the entry edge on a candidate cell.
; Deep dive: maze-gates-and-enemy-motion
; Reads: cm_admit_from_test
; Writes: None
; Side effects: None
; Invariants: Direction-indexed navigation masks selecting the entry edge on a candidate cell.
; === End ===
cm_entry_masks
        fcb     $04,$08,$01,$02 ; requested N/E/S/W enters through S/W/N/E

; Move TEST_X/Y one cell along TEST_DIR without inspecting world state.
; === Subroutine ===
; Name: cm_step_test
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance the probe origin by one cardinal cell using TEST_DIR without reading world state.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: TEST_X/Y origin coordinates and cardinal TEST_DIR
; Returns: TEST_X/Y advanced by one cell along TEST_DIR
; Clobbers: B and condition codes; A, X, Y, and U are preserved
; Reads: TEST_DIR, TEST_Y, TEST_X
; Writes: TEST_Y, TEST_X
; Side effects: Advances the probe coordinate without reading maze, gate, actor, or rendering state
; Invariants: Exactly one cardinal coordinate changes by one cell; authoritative actor coordinates, gate state, and rendering remain untouched
; Other entry points: None
; === End ===
cm_step_test
        ldb     TEST_DIR                ; Fetch candidate move direction for the next calculation.
        lsrb                            ; Shift B toward the low bits and expose its outgoing bit in carry.
        bcs     cm_step_horizontal      ; Carry set selects cm_step_horizontal.
        bne     cm_step_south           ; Nonzero result selects cm_step_south.
        dec     TEST_Y                  ; Count down candidate maze row, zero marks completion.
        rts                             ; Return to the caller.
cm_step_south
        inc     TEST_Y                  ; Advance candidate maze row, record the new state.
        rts                             ; Return to the caller.
cm_step_horizontal
        bne     cm_step_west            ; Nonzero result selects cm_step_west.
        inc     TEST_X                  ; Advance candidate maze column, record the new state.
        rts                             ; Return to the caller.
cm_step_west
        dec     TEST_X                  ; Count down candidate maze column, zero marks completion.
        rts                             ; Return to the caller.

;==============================================================================
; test_cell_offset
;
; Inputs: TEST_X, TEST_Y
; Returns: D = row-major maze offset; CC undefined
;==============================================================================
; === Subroutine ===
; Name: test_cell_offset
; Type: Subroutine
; Category: maze-and-actors
; Summary: Convert TEST_X/Y to a row-major maze offset in D.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: TEST_X/Y = candidate maze coordinates.
; Returns: D = row-major cell offset.
; Clobbers: A, B and CC.
; Reads: TEST_X and TEST_Y.
; Writes: None.
; Side effects: None.
; Invariants: The maze has 24 columns. Add column carry into the high offset byte.
; Other entry points: None
; === End ===
test_cell_offset
        lda     #24                     ; Use 24 as the immediate value for the following calculation.
        ldb     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        mul                             ; Form the unsigned byte product in D for a word-sized offset or value.
        addb    TEST_X                  ; Accumulate candidate maze column in the working value.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        rts                             ; Return to the caller.

;==============================================================================
; draw_gate
;
; Inputs: A = gate ID, 0..19
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: restores contextual background, overlays this gate, then
;              re-overlays an intersecting neighbouring gate if present.
;==============================================================================
; === Subroutine ===
; Name: draw_gate
; Type: Subroutine
; Category: maze-and-actors
; Summary: Recompose one gate with its current settled background and overlays.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A = gate ID 0..19.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: GATE_ID and the selected source tile, mask or existing destination pixels as applicable.
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_gate
        bsr    restore_gate_background  ; Restore the contextual maze tiles under one gate before overlaying its art.
        lda     GATE_ID                 ; Fetch current gate index for the next calculation.
        lbsr    draw_gate_overlay       ; Choose and paint the opaque bars belonging to a settled gate orientation.
        leax    gate_redraw_neighbors,pcr ; Locate gate_redraw_neighbors without depending on its final assembled address.
        ldb     GATE_ID                 ; Fetch current gate index for the next calculation.
        lda     b,x                     ; Test B-indexed entry at X while loading the working value into A.
        beq     dg_done                 ; Zero result selects dg_done.
        deca                            ; Count the current item against the loop limit in A.
        lbsr    draw_gate_overlay       ; Choose and paint the opaque bars belonging to a settled gate orientation.
dg_done
        rts                             ; Return to the caller.

;==============================================================================
; draw_all_gates
;
; Inputs: GATE_STATE
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: replaces authored gate pixels with canonical runtime overlays
;==============================================================================
; === Subroutine ===
; Name: draw_all_gates
; Type: Subroutine
; Category: maze-and-actors
; Summary: Paint the canonical runtime state of each authored gate.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GATE_ID and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GATE_ID
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_all_gates
        clr     GATE_ID                 ; Reset current gate index to its zero state.
dag_loop
        lda     GATE_ID                 ; Fetch current gate index for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
        bsr    draw_gate                ; Recompose one gate with its current settled background and overlays.
        puls    a                       ; Recover A for the next operation.
        inca                            ; Advance the byte index or count in A.
        sta     GATE_ID                 ; Commit the prepared value to current gate index.
        cmpa    #MAZE_GATE_COUNT        ; Check the working value against #MAZE_GATE_COUNT, retaining it for the selected path.
        blo     dag_loop                ; Below the unsigned bound from the #MAZE_GATE_COUNT test takes dag_loop.
        rts                             ; Return to the caller.

;==============================================================================
; repair_settled_entity_gates
;
; Inputs: GATE_ENTITY_LISTS, current pending gate IDs
; Returns: registers and condition codes undefined
; Side effects: redraws associated settled gate unions into current BACK;
;               leaves pending/current gate intents for later composition
;==============================================================================
; === Subroutine ===
; Name: repair_settled_entity_gates
; Type: Subroutine
; Category: maze-and-actors
; Summary: Rebuild settled gate unions whose entity patches may have been overwritten by the current redraw.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Resident working state for the operation described above.
; Returns: None
; Clobbers: A, B, X, Y, U and condition codes may change.
; Reads: GATE_COPY_COUNT, RENDER_GATE_ID, RENDER_GATE2_ID, GATE_ANIM_ID
; Writes: GATE_COPY_COUNT
; Side effects: None
; Invariants: Input and output pointers refer to the current owner and entry context.
; Other entry points: None
; === End ===
repair_settled_entity_gates
        clr     GATE_COPY_COUNT         ; Reset shared gate/actor scan scratch to its zero state.
rseg_gate
        lda     GATE_COPY_COUNT         ; Fetch shared gate/actor scan scratch for the next calculation.
        ldb     #GATE_ENTITY_RECORD_SIZE ; Select the GATE_ENTITY_RECORD_SIZE-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by GATE_ENTITY_RECORD_SIZE to obtain a word-sized offset in D.
        addd    #GATE_ENTITY_LISTS      ; Accumulate #GATE_ENTITY_LISTS in the working value.
        tfr     d,y                     ; Carry the working value in D forward in Y.
        lda     4,y                     ; Test Y-relative field at 4 while loading the working value into A.
        beq     rseg_next               ; Zero result selects rseg_next.
        lda     GATE_COPY_COUNT         ; Fetch shared gate/actor scan scratch for the next calculation.
        inca                            ; Advance the byte index or count in A.
        cmpa    RENDER_GATE_ID          ; Check the working value against first queued gate ID+1, retaining it for the selected path.
        beq     rseg_next               ; Zero result from the first queued gate ID+1 test takes rseg_next.
        cmpa    RENDER_GATE2_ID         ; Check the working value against optional second gate ID+1, retaining it for the selected path.
        beq     rseg_next               ; Zero result from the optional second gate ID+1 test takes rseg_next.
        cmpa    GATE_ANIM_ID            ; Check the working value against gate transition index plus one, retaining it for the selected path.
        beq     rseg_next               ; Zero result from the gate transition index plus one test takes rseg_next.
        lda     GATE_COPY_COUNT         ; Fetch shared gate/actor scan scratch for the next calculation.
        bsr    draw_gate                ; Recompose one gate with its current settled background and overlays.
rseg_next
        inc     GATE_COPY_COUNT         ; Advance shared gate/actor scan scratch, record the new state.
        lda     GATE_COPY_COUNT         ; Fetch shared gate/actor scan scratch for the next calculation.
        cmpa    #MAZE_GATE_COUNT        ; Check the working value against #MAZE_GATE_COUNT, retaining it for the selected path.
        blo     rseg_gate               ; Below the unsigned bound from the #MAZE_GATE_COUNT test takes rseg_gate.
        rts                             ; Return to the caller.

; Restore the seven contextual cells without drawing dynamic gate art.
; === Subroutine ===
; Name: restore_gate_background
; Type: Subroutine
; Category: maze-and-actors
; Summary: Restore the contextual maze tiles under one gate before overlaying its art.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GATE_ID, GATE_X, GATE_Y, DRAW_COUNT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GATE_ID, GATE_X, GATE_Y, DRAW_COUNT, TEST_X, TEST_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
restore_gate_background
        sta     GATE_ID                 ; Commit the prepared value to current gate index.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
        leax    maze_gates,pcr          ; Locate maze_gates without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     ,x                      ; Fetch byte or word at X for the next store.
        sta     GATE_X                  ; Commit the prepared value to active gate pivot column.
        lda     1,x                     ; Fetch X-relative field at 1 for the next store.
        sta     GATE_Y                  ; Commit the prepared value to active gate pivot row.

        leau    gate_background_index,pcr ; Locate gate_background_index without depending on its final assembled address.
        ldb     GATE_ID                 ; Fetch current gate index for the next calculation.
        lda     b,u                     ; Fetch B-indexed entry at U for the next calculation.
        ldb     #7                      ; Select the 7-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 7 to obtain a word-sized offset in D.
        leau    gate_background_tiles,pcr ; Locate gate_background_tiles without depending on its final assembled address.
        leau    d,u                     ; Position U at the D-indexed entry at U for the following access.
        leax    gate_cross_offsets,pcr  ; Locate gate_cross_offsets without depending on its final assembled address.
        lda     #7                      ; Prepare #7 for gate redraw loop counter.
        sta     DRAW_COUNT              ; Commit the prepared value to gate redraw loop counter.
dg_restore
        lda     GATE_X                  ; Fetch active gate pivot column for the next calculation.
        adda    ,x+                     ; Accumulate X stream, advancing 1 byte in the working value.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        lda     GATE_Y                  ; Fetch active gate pivot row for the next calculation.
        adda    ,x+                     ; Accumulate X stream, advancing 1 byte in the working value.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        ldb     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        pshs    x,u                     ; Keep X,U on the stack across the next operation.
        lbsr    draw_cell_tile          ; Replace one semantic maze cell with an opaque authored tile.
        puls    x,u                     ; Recover X,U for the next operation.
        dec     DRAW_COUNT              ; Count down gate redraw loop counter, zero marks completion.
        bne     dg_restore              ; Repeat dg_restore while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

;==============================================================================
; draw_gate_overlay
;
; Inputs: A = gate ID, 0..19
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: transparently overlays five active gate-art tiles.
;==============================================================================
; === Subroutine ===
; Name: draw_gate_overlay
; Type: Subroutine
; Category: maze-and-actors
; Summary: Choose and paint the opaque bars belonging to a settled gate orientation.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GATE_ID, GATE_X, GATE_Y, DRAW_COUNT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GATE_ID, GATE_X, GATE_Y, DRAW_COUNT, TEST_X, TEST_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_gate_overlay
        sta     GATE_ID                 ; Commit the prepared value to current gate index.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
        leax    maze_gates,pcr          ; Locate maze_gates without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     ,x                      ; Fetch byte or word at X for the next store.
        sta     GATE_X                  ; Commit the prepared value to active gate pivot column.
        lda     1,x                     ; Fetch X-relative field at 1 for the next store.
        sta     GATE_Y                  ; Commit the prepared value to active gate pivot row.

        ldx     #GATE_STATE             ; Use #GATE_STATE as the X cursor base.
        ldb     GATE_ID                 ; Fetch current gate index for the next calculation.
        lda     b,x                     ; Fetch B-indexed entry at X for the next calculation.
        ldb     #15                     ; Select the 15-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 15 to obtain a word-sized offset in D.
        leax    gate_state_tiles,pcr    ; Locate gate_state_tiles without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     #5                      ; Prepare #5 for gate redraw loop counter.
        sta     DRAW_COUNT              ; Commit the prepared value to gate redraw loop counter.
dg_tiles
        lda     GATE_X                  ; Fetch active gate pivot column for the next calculation.
        adda    ,x+                     ; Accumulate X stream, advancing 1 byte in the working value.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        lda     GATE_Y                  ; Fetch active gate pivot row for the next calculation.
        adda    ,x+                     ; Accumulate X stream, advancing 1 byte in the working value.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        ldb     ,x+                     ; Fetch X stream, advancing 1 byte for the next calculation.
        pshs    x                       ; Keep X on the stack across the next operation.
        lbsr    draw_cell_overlay       ; Blend one gate-only tile on its semantic maze cell.
        puls    x                       ; Recover X for the next operation.
        dec     DRAW_COUNT              ; Count down gate redraw loop counter, zero marks completion.
        bne     dg_tiles                ; Repeat dg_tiles while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; Draw one arcade diagonal intermediate over a gate-free background.
; === Subroutine ===
; Name: draw_gate_diagonal
; Type: Subroutine
; Category: maze-and-actors
; Summary: Paint the intermediate diagonal and repair the cells affected by its stroke.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GATE_X, GATE_ID, RENDER_GATE_ID, RENDER_GATE_STYLE, GATE_Y, DRAW_COUNT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GATE_X, GATE_ID, DRAW_COUNT, TEST_X, TEST_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_gate_diagonal
        ifeq    PERSISTENT_FB
        lbsr    restore_gate_background ; Restore the contextual maze tiles under one gate before overlaying its art.
        ldd     GATE_X                  ; Fetch active gate pivot column for the next calculation.
        pshs    d                       ; Keep D on the stack across the next operation.
        leax    gate_redraw_neighbors,pcr ; Locate gate_redraw_neighbors without depending on its final assembled address.
        ldb     GATE_ID                 ; Fetch current gate index for the next calculation.
        lda     b,x                     ; Test B-indexed entry at X while loading the working value into A.
        beq     dgd_no_neighbor         ; Zero result selects dgd_no_neighbor.
        deca                            ; Count the current item against the loop limit in A.
        lbsr    draw_gate_overlay       ; Choose and paint the opaque bars belonging to a settled gate orientation.
dgd_no_neighbor
        puls    d                       ; Recover D for the next operation.
        std     GATE_X                  ; Commit the prepared value to active gate pivot column.
        lda     RENDER_GATE_ID          ; Fetch first queued gate ID+1 for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        sta     GATE_ID                 ; Commit the prepared value to current gate index.
        lda     RENDER_GATE_STYLE       ; Fetch RENDER_GATE_STYLE for the next calculation.
        ldb     #21                     ; Select the 21-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 21 to obtain a word-sized offset in D.
        leax    gate_diagonal_tiles,pcr ; Locate gate_diagonal_tiles without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     #7                      ; Prepare #7 for gate redraw loop counter.
        sta     DRAW_COUNT              ; Commit the prepared value to gate redraw loop counter.
dgd_tile
        lda     GATE_X                  ; Fetch active gate pivot column for the next calculation.
        adda    ,x+                     ; Accumulate X stream, advancing 1 byte in the working value.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        lda     GATE_Y                  ; Fetch active gate pivot row for the next calculation.
        adda    ,x+                     ; Accumulate X stream, advancing 1 byte in the working value.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        ldb     ,x+                     ; Fetch X stream, advancing 1 byte for the next calculation.
        pshs    x                       ; Keep X on the stack across the next operation.
        lbsr    draw_cell_tile          ; Replace one semantic maze cell with an opaque authored tile.
        puls    x                       ; Recover X for the next operation.
        dec     DRAW_COUNT              ; Count down gate redraw loop counter, zero marks completion.
        bne     dgd_tile                ; Repeat dgd_tile while the counter or cursor has work remaining.
        lbsr    draw_gate_entities      ; Apply the precomputed sparse entity overlays intersecting one gate.
        rts                             ; Return to the caller.
        else
        rts                         ; exported compatibility-only entry
        endc

;==============================================================================
; draw_gate_transition
;
; Inputs: RENDER_GATE_ID = gate ID+1; GATE_COMPOSE_MODE; RENDER_GATE_STYLE
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: applies one generated gate-relative byte-patch stream directly
;               to persistent BACK, then redraws intersecting static entities.
;==============================================================================
; === Subroutine ===
; Name: draw_gate_transition
; Type: Subroutine
; Category: maze-and-actors
; Summary: Decode the sparse packed diagonal transition into BACK, then reapply affected entities.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: RENDER_GATE_ID, GATE_Y, GATE_X, GATE_ID, GATE_COMPOSE_MODE, RENDER_GATE_STYLE and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GATE_ID, GATE_X, PAR_EXEC
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_gate_transition
        lda     RENDER_GATE_ID          ; Fetch first queued gate ID+1 for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        sta     GATE_ID                 ; Commit the prepared value to current gate index.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
        leax    maze_gates,pcr          ; Locate maze_gates without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        ldd     ,x                      ; Fetch byte or word at X for the next store.
        std     GATE_X                  ; Commit the prepared value to active gate pivot column.

        lda     GATE_Y                  ; Fetch active gate pivot row for the next calculation.
        ldb     #5                      ; Select the 5-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 5 to obtain a word-sized offset in D.
        tfr     b,a                     ; Carry the working value in B forward in A.
        clrb                            ; Start the next calculation or result with B cleared.
        addd    #FB_VIRT                ; Accumulate virtual framebuffer base in the working value.
        tfr     d,x                     ; Carry the working value in D forward in X.
        lda     GATE_X                  ; Fetch active gate pivot column for the next calculation.
        adda    #8                      ; Accumulate #8 in the working value.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        leax    a,x                     ; Position X at the A-indexed entry at X for the following access.

        ldu     #GATE_STATE             ; Use #GATE_STATE as the U cursor base.
        ldb     GATE_ID                 ; Fetch current gate index for the next calculation.
        lda     b,u                     ; Fetch B-indexed entry at U for the next calculation.
        anda    #1                      ; Keep only bits allowed by #1.
        tst     GATE_COMPOSE_MODE       ; Check whether 0=diagonal intermediate, 1=final gate state before choosing a path.
        bne     dgt_final               ; Nonzero result from the 0=diagonal intermediate, 1=final gate state test takes dgt_final.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        adda    RENDER_GATE_STYLE       ; Accumulate RENDER_GATE_STYLE in the working value.
        bra     dgt_index               ; Continue at dgt_index with the current working state.
dgt_final
        adda    #4                      ; Accumulate #4 in the working value.
dgt_index
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        tfr     a,b                     ; Carry the working value in A forward in B.
        lda     #GATE_TRANSITION_PAGE   ; Prepare #GATE_TRANSITION_PAGE for PAR5 bank at $A000-$BFFF.
        sta     PAR_EXEC+5              ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        ldu     #GATE_TRANSITION_PAYLOAD ; Use #GATE_TRANSITION_PAYLOAD as the U cursor base.
        ldd     b,u                     ; Fetch B-indexed entry at U for the next calculation.
        leau    d,u                     ; Position U at the D-indexed entry at U for the following access.

        ldd     ,u++                    ; Fetch U stream, advancing 2 bytes for the next calculation.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        bra     dgt_length              ; Continue at dgt_length with the current working state.
; Sparse rows alternate destination skips and literal runs. The sentinel terminates while the source payload is still mapped.
dgt_token
        ldb     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        cmpb    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        beq     dgt_done                ; The end token closes the page-$39 sparse stream.
        tstb                            ; Check whether B is zero or negative before choosing a path.
        beq     dgt_extended            ; Zero introduces a 16-bit destination skip.
        abx                             ; Advance X by the unsigned byte offset in B.
dgt_length
        ldb     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
dgt_store
        lda     ,u+                     ; Fetch U stream, advancing 1 byte for the next store.
        sta     ,x+                     ; Commit the prepared pixel or record data to the X stream, advancing 1 byte.
        decb                            ; Count the current item against the loop limit in B.
        bne     dgt_store               ; Repeat dgt_store while the counter or cursor has work remaining.
        bra     dgt_token               ; Continue at dgt_token with the current working state.
dgt_extended
        ldd     ,u++                    ; Fetch U stream, advancing 2 bytes for the next calculation.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        bra     dgt_length              ; Continue at dgt_length with the current working state.
dgt_done
        lda     #$34                    ; Prepare physical game-state page $34 for PAR5 bank at $A000-$BFFF.
        sta     PAR_EXEC+5              ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        lbsr    draw_gate_entities      ; Apply the precomputed sparse entity overlays intersecting one gate.
        rts                             ; Return to the caller.

; Called from bank-3 projection with U at the target framebuffer ledger.
; Carry set means a sole queued gate was promoted to current render intents;
; clear leaves the generic projection path selected.
; Inputs: U framebuffer metadata. Returns: registers undefined.
; Side effects: promotes the pending gate-only worklist for normal background
; composition after collectible/entity redraw.
; === Subroutine ===
; Name: framebuffer_project_gate_only
; Type: Subroutine
; Category: framebuffer
; Summary: Promote pending gate-only intents into the normal framebuffer background worklist.
; Deep dive: framebuffer-publication
; Arguments: U = selected framebuffer ledger.
; Returns: Carry clear if gate work was promoted, set if the caller should use generic projection.
; Clobbers: A, B and CC.
; Reads: FBM_PENDING_INTENTS, RENDER_GATE_ID
; Writes: RENDER_GATE_ID, RENDER_GATE_MODE, RENDER_GATE_STYLE, RENDER_GATE2_ID, RENDER_GATE2_MODE, RENDER_GATE2_STYLE
; Side effects: Advances one bounded phase of the persistent A/B transaction
; Invariants: An unsupported worklist leaves projection to the generic caller. This routine does not publish FRONT.
; Other entry points: None
; === End ===
framebuffer_project_gate_only
        lda     FBM_PENDING_INTENTS,u   ; Fetch U-relative field at FBM_PENDING_INTENTS for the next calculation.
        ora     FBM_PENDING_INTENTS+1,u ; Combine the current bits with U-relative field at FBM_PENDING_INTENTS+1.
        ora     FBM_PENDING_INTENTS+8,u ; Combine the current bits with U-relative field at FBM_PENDING_INTENTS+8.
        ora     FBM_PENDING_INTENTS+11,u ; Combine the current bits with U-relative field at FBM_PENDING_INTENTS+11.
        bne     fpg_no                  ; Nonzero result selects fpg_no.
        lda     FBM_PENDING_INTENTS+9,u ; Test U-relative field at FBM_PENDING_INTENTS+9 while loading the working value into A.
        beq     fpg_no                  ; Zero result selects fpg_no.
        ldd     FBM_PENDING_INTENTS+9,u ; Fetch U-relative field at FBM_PENDING_INTENTS+9 for the next calculation.
        tst     RENDER_GATE_ID          ; Check whether first queued gate ID+1 before choosing a path.
        bne     fpg_second              ; Nonzero result from the first queued gate ID+1 test takes fpg_second.
        std     RENDER_GATE_ID          ; Commit the prepared value to first queued gate ID+1.
        stb     RENDER_GATE_MODE        ; Commit the prepared value to first queued gate mode.
        lda     FBM_PENDING_INTENTS+14,u ; Fetch U-relative field at FBM_PENDING_INTENTS+14 for the next store.
        sta     RENDER_GATE_STYLE       ; Commit the prepared value to RENDER_GATE_STYLE.
        bra     fpg_ready               ; Continue at fpg_ready with the current working state.
fpg_second
        std     RENDER_GATE2_ID         ; Commit the prepared value to optional second gate ID+1.
        stb     RENDER_GATE2_MODE       ; Commit the prepared value to RENDER_GATE2_MODE.
        lda     FBM_PENDING_INTENTS+14,u ; Fetch U-relative field at FBM_PENDING_INTENTS+14 for the next store.
        sta     RENDER_GATE2_STYLE      ; Commit the prepared value to RENDER_GATE2_STYLE.
; The sole gate request now exists in the current packet. Carry clear selects the short projection path.
fpg_ready
        andcc   #$FE                    ; Clear carry.
        rts                             ; Return with carry clear.
; Keep the pending packet with generic projection whenever other work is present or the gate ID is empty.
fpg_no
        orcc    #$01                    ; Set carry.
        rts                             ; Return with carry set.

; Complete the pending one-Vbord diagonal frame before this frame's movement.
; === Subroutine ===
; Name: finish_gate_animation
; Type: Subroutine
; Category: maze-and-actors
; Summary: Move the previous tick's diagonal gate to its final settled composition intent.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GATE_ANIM_ID
; Writes: GATE_COMPOSE_MODE, GATE_ANIM_ID
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
finish_gate_animation
        lda     GATE_ANIM_ID            ; Test gate transition index plus one while loading the working value into A.
        beq     fga_done                ; Zero result selects fga_done.
        lda     #1                      ; Prepare #1 for 0=diagonal intermediate, 1=final gate state.
        sta     GATE_COMPOSE_MODE       ; Commit the prepared value to 0=diagonal intermediate, 1=final gate state.
        bsr    queue_gate_render        ; Record the current gate as pending framebuffer work.
        clr     GATE_ANIM_ID            ; Reset gate transition index plus one to its zero state.
fga_done
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: queue_gate_render
; Type: Subroutine
; Category: maze-and-actors
; Summary: Record the current gate as pending framebuffer work.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: RENDER_GATE_ID, GATE_ANIM_ID, GATE_COMPOSE_MODE, GATE_ANIM_STYLE
; Writes: RENDER_GATE_ID, RENDER_GATE_MODE, RENDER_GATE_STYLE, RENDER_GATE2_ID, RENDER_GATE2_MODE, RENDER_GATE2_STYLE
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
queue_gate_render
        lda     RENDER_GATE_ID          ; Test first queued gate ID+1 while loading the working value into A.
        bne     qgr_second              ; Nonzero result selects qgr_second.
        lda     GATE_ANIM_ID            ; Fetch gate transition index plus one for the next store.
        sta     RENDER_GATE_ID          ; Commit the prepared value to first queued gate ID+1.
        lda     GATE_COMPOSE_MODE       ; Fetch 0=diagonal intermediate, 1=final gate state for the next store.
        sta     RENDER_GATE_MODE        ; Commit the prepared value to first queued gate mode.
        lda     GATE_ANIM_STYLE         ; Fetch 0=slash, 1=backslash for the next store.
        sta     RENDER_GATE_STYLE       ; Commit the prepared value to RENDER_GATE_STYLE.
        rts                             ; Return to the caller.
qgr_second
        lda     GATE_ANIM_ID            ; Fetch gate transition index plus one for the next store.
        sta     RENDER_GATE2_ID         ; Commit the prepared value to optional second gate ID+1.
        lda     GATE_COMPOSE_MODE       ; Fetch 0=diagonal intermediate, 1=final gate state for the next store.
        sta     RENDER_GATE2_MODE       ; Commit the prepared value to RENDER_GATE2_MODE.
        lda     GATE_ANIM_STYLE         ; Fetch 0=slash, 1=backslash for the next store.
        sta     RENDER_GATE2_STYLE      ; Commit the prepared value to RENDER_GATE2_STYLE.
        rts                             ; Return to the caller.

; Bank 3 maps a hidden framebuffer before calling this renderer. The visible
; GIME source remains untouched until bank 3 publishes completed rows.
; === Subroutine ===
; Name: gate_render_hidden
; Type: Subroutine
; Category: maze-and-actors
; Summary: Recompose a gate mutation on the mapped hidden framebuffer without changing visible ownership.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_BG_VALID, GATE_COMPOSE_MODE, RENDER_GATE_ID and the selected source tile, mask or existing destination pixels as applicable.
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
gate_render_hidden
        ifeq    PERSISTENT_FB
        tst     PLAYER_BG_VALID         ; Check whether PLAYER_BG_PTR contains restorable pixels before choosing a path.
        beq     grh_gate                ; Zero result from the PLAYER_BG_PTR contains restorable pixels test takes grh_gate.
        lbsr    restore_player          ; Restore saved player pixels at PLAYER_FB and clear the selected save-under validity.
grh_gate
        tst     GATE_COMPOSE_MODE       ; Check whether 0=diagonal intermediate, 1=final gate state before choosing a path.
        bne     grh_final               ; Nonzero result from the 0=diagonal intermediate, 1=final gate state test takes grh_final.
        lda     RENDER_GATE_ID          ; Fetch first queued gate ID+1 for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        lbsr    draw_gate_diagonal      ; Paint the intermediate diagonal and repair the cells affected by its stroke.
        bra     grh_player              ; Continue at grh_player with the current working state.
grh_final
        lbsr    restore_gate_diagonal_dots ; Repaint remaining dots in diagonal-overlap cells without replacing the diagonal itself.
        lda     RENDER_GATE_ID          ; Fetch first queued gate ID+1 for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        lbsr    draw_gate               ; Recompose one gate with its current settled background and overlays.
        lbsr    draw_entities           ; Walk the entity table to draw sprites or replay the selected sparse-cache operation.
grh_player
        lbsr    draw_player             ; Transfer to the installed bank-3 player sprite painter.
        rts                             ; Return to the caller.
        else
        rts                         ; persistent final uses draw_gate_transition
        endc

; Restore the two dot cells overwritten by the selected diagonal style.
; === Subroutine ===
; Name: restore_gate_diagonal_dots
; Type: Subroutine
; Category: maze-and-actors
; Summary: Repaint remaining dots in diagonal-overlap cells without replacing the diagonal itself.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: RENDER_GATE_ID, RENDER_GATE_STYLE, GATE_X, GATE_Y, DRAW_COUNT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GATE_X, DRAW_COUNT, TEST_X, TEST_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
restore_gate_diagonal_dots
        lda     RENDER_GATE_ID          ; Fetch first queued gate ID+1 for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
        leax    maze_gates,pcr          ; Locate maze_gates without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        ldd     ,x                      ; Fetch byte or word at X for the next store.
        std     GATE_X                  ; Commit the prepared value to active gate pivot column.
        lda     RENDER_GATE_STYLE       ; Fetch RENDER_GATE_STYLE for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        leax    gate_diagonal_dot_offsets,pcr ; Locate gate_diagonal_dot_offsets without depending on its final assembled address.
        leax    a,x                     ; Position X at the A-indexed entry at X for the following access.
        lda     #2                      ; Prepare #2 for gate redraw loop counter.
        sta     DRAW_COUNT              ; Commit the prepared value to gate redraw loop counter.
rgdd_cell
        lda     GATE_X                  ; Fetch active gate pivot column for the next calculation.
        adda    ,x+                     ; Accumulate X stream, advancing 1 byte in the working value.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        lda     GATE_Y                  ; Fetch active gate pivot row for the next calculation.
        adda    ,x+                     ; Accumulate X stream, advancing 1 byte in the working value.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        pshs    x                       ; Keep X on the stack across the next operation.
        lbsr    test_cell_offset        ; Convert TEST_X/Y to a row-major maze offset in D.
        ldx     #MAZE_STATE             ; Use #MAZE_STATE as the X cursor base.
        lda     d,x                     ; Test D-indexed entry at X while loading the working value into A.
        bpl     rgdd_clean              ; Nonnegative result selects rgdd_clean.
        ldb     #MAZE_DOT_TILE          ; Select #MAZE_DOT_TILE for the next operation.
        bra     rgdd_draw               ; Continue at rgdd_draw with the current working state.
rgdd_clean
        ldb     #MAZE_CLEAN_TILE        ; Select #MAZE_CLEAN_TILE for the next operation.
rgdd_draw
        lbsr    draw_cell_tile          ; Replace one semantic maze cell with an opaque authored tile.
        puls    x                       ; Recover X for the next operation.
        dec     DRAW_COUNT              ; Count down gate redraw loop counter, zero marks completion.
        bne     rgdd_cell               ; Repeat rgdd_cell while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; Build immutable per-stage replay records for each gate's visual union.
; Record: start/end bounds, count, then up to twelve stable
; {entity-table pointer, native-overlay pointer, framebuffer pointer} triples.
; The entity type remains live: a collected entity skips its precomputed triple.
; Inputs: stage entity table and maze gate data. Returns: registers undefined.
; Side effects: builds all 20 bounded gate/entity association records.
; === Subroutine ===
; Name: build_gate_entity_lists
; Type: Subroutine
; Category: maze-and-actors
; Summary: Precompute each gate's affected bounds and sparse entity replay records.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Source and destination identities, bounded count or stream metadata, and any required mapped page
; Returns: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GATE_ID, GATE_START_X, GATE_END_X, GATE_START_Y, GATE_END_Y, ENTITY_COUNT, GATE_COPY_COUNT, ENTITY_WORK, OBJ_SOURCE
; Writes: GATE_ID, GATE_START_X, GATE_END_X, GATE_START_Y, GATE_END_Y, OBJ_SOURCE, GATE_COPY_COUNT, ENTITY_WORK
; Side effects: May temporarily map a required GIME page while moving or decoding data
; Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; Other entry points: None
; === End ===
build_gate_entity_lists
        ifne COMPLETE_PROFILE
        ldx     #TP_BUILD_GATE_LISTS    ; Use #TP_BUILD_GATE_LISTS as the X cursor base.
        lbra    tp_call                 ; Continue at tp_call with the current working state.
        else
        clr     GATE_ID                 ; Reset current gate index to its zero state.
bgel_gate
        lda     GATE_ID                 ; Fetch current gate index for the next calculation.
        ldb     #GATE_ENTITY_RECORD_SIZE ; Select the GATE_ENTITY_RECORD_SIZE-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by GATE_ENTITY_RECORD_SIZE to obtain a word-sized offset in D.
        addd    #GATE_ENTITY_LISTS      ; Accumulate #GATE_ENTITY_LISTS in the working value.
        tfr     d,y                     ; Carry the working value in D forward in Y.
        clr     ,y                      ; Reset byte or word at Y to its zero state.
        lda     GATE_ID                 ; Fetch current gate index for the next calculation.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
        leax    maze_gates,pcr          ; Locate maze_gates without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        suba    #2                      ; Subtract #2 in the working value.
        sta     GATE_START_X            ; Commit the prepared value to gate/entity redraw union, inclusive.
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        inca                            ; Advance the byte index or count in A.
        sta     GATE_END_X              ; Commit the prepared value to GATE_END_X.
        lda     1,x                     ; Fetch X-relative field at 1 for the next calculation.
        suba    #2                      ; Subtract #2 in the working value.
        sta     GATE_START_Y            ; Commit the prepared value to GATE_START_Y.
        lda     1,x                     ; Fetch X-relative field at 1 for the next calculation.
        inca                            ; Advance the byte index or count in A.
        sta     GATE_END_Y              ; Commit the prepared value to GATE_END_Y.
        leax    gate_redraw_neighbors,pcr ; Locate gate_redraw_neighbors without depending on its final assembled address.
        ldb     GATE_ID                 ; Fetch current gate index for the next calculation.
        lda     b,x                     ; Test B-indexed entry at X while loading the working value into A.
        beq     bgel_scan               ; Zero result selects bgel_scan.
        deca                            ; Count the current item against the loop limit in A.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
        leax    maze_gates,pcr          ; Locate maze_gates without depending on its final assembled address.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        suba    #2                      ; Subtract #2 in the working value.
        cmpa    GATE_START_X            ; Check the working value against gate/entity redraw union, inclusive, retaining it for the selected path.
        bhs     bgel_neighbor_end_x     ; At or above the unsigned bound from the gate/entity redraw union, inclusive test takes bgel_neighbor_end_x.
        sta     GATE_START_X            ; Commit the prepared value to gate/entity redraw union, inclusive.
bgel_neighbor_end_x
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        inca                            ; Advance the byte index or count in A.
        cmpa    GATE_END_X              ; Check the working value against GATE_END_X, retaining it for the selected path.
        bls     bgel_neighbor_start_y   ; At or below the unsigned bound from the GATE_END_X test takes bgel_neighbor_start_y.
        sta     GATE_END_X              ; Commit the prepared value to GATE_END_X.
bgel_neighbor_start_y
        lda     1,x                     ; Fetch X-relative field at 1 for the next calculation.
        suba    #2                      ; Subtract #2 in the working value.
        cmpa    GATE_START_Y            ; Check the working value against GATE_START_Y, retaining it for the selected path.
        bhs     bgel_neighbor_end_y     ; At or above the unsigned bound from the GATE_START_Y test takes bgel_neighbor_end_y.
        sta     GATE_START_Y            ; Commit the prepared value to GATE_START_Y.
bgel_neighbor_end_y
        lda     1,x                     ; Fetch X-relative field at 1 for the next calculation.
        inca                            ; Advance the byte index or count in A.
        cmpa    GATE_END_Y              ; Check the working value against GATE_END_Y, retaining it for the selected path.
        bls     bgel_scan               ; At or below the unsigned bound from the GATE_END_Y test takes bgel_scan.
        sta     GATE_END_Y              ; Commit the prepared value to GATE_END_Y.
bgel_scan
        ldd     GATE_START_X            ; Fetch gate/entity redraw union, inclusive for the next store.
        std     ,y                      ; Store the prepared field at the byte or word at Y.
        ldd     GATE_END_X              ; Fetch GATE_END_X for the next store.
        std     2,y                     ; Store the prepared field at the Y-relative field at 2.
        clr     4,y                     ; Reset Y-relative field at 4 to its zero state.
        sty     OBJ_SOURCE              ; Commit the prepared value to u16 object-mask source pointer.
        clr     GATE_COPY_COUNT         ; Reset shared gate/actor scan scratch to its zero state.
        leay    5,y                     ; Position Y at the Y-relative field at 5 for the following access.
        ldx     #ENTITY_TABLE           ; Use #ENTITY_TABLE as the X cursor base.
        lda     ENTITY_COUNT            ; Fetch active entity-table record count for the next store.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
        ldu     #ENTITY_GATE_CACHE      ; Use #ENTITY_GATE_CACHE as the U cursor base.
bgel_entity
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        cmpa    GATE_START_X            ; Check the working value against gate/entity redraw union, inclusive, retaining it for the selected path.
        blo     bgel_next               ; Below the unsigned bound from the gate/entity redraw union, inclusive test takes bgel_next.
        deca                            ; Count the current item against the loop limit in A.
        cmpa    GATE_END_X              ; Check the working value against GATE_END_X, retaining it for the selected path.
        bhi     bgel_next               ; Above the unsigned bound from the GATE_END_X test takes bgel_next.
        lda     1,x                     ; Fetch X-relative field at 1 for the next calculation.
        cmpa    GATE_START_Y            ; Check the working value against GATE_START_Y, retaining it for the selected path.
        blo     bgel_next               ; Below the unsigned bound from the GATE_START_Y test takes bgel_next.
        deca                            ; Count the current item against the loop limit in A.
        cmpa    GATE_END_Y              ; Check the working value against GATE_END_Y, retaining it for the selected path.
        bhi     bgel_next               ; Above the unsigned bound from the GATE_END_Y test takes bgel_next.
        inc     GATE_COPY_COUNT         ; Advance shared gate/actor scan scratch, record the new state.
        ; Entity-table pointer is stable for the stage.
        stx     ,y++                    ; Store the prepared field at the Y stream, advancing 2 bytes.
        ; U walks the fixed 128-byte cache slots in entity-table order.
        stu     ,y++                    ; Store the prepared field at the Y stream, advancing 2 bytes.
        pshs    u                       ; Keep U on the stack across the next operation.
        ; FB_VIRT + (entity_y - 1) * 160 + (entity_x + 7) * 4.
        lda     1,x                     ; Fetch X-relative field at 1 for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        ldb     #5                      ; Select the 5-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 5 to obtain a word-sized offset in D.
        tfr     b,a                     ; Carry the working value in B forward in A.
        clrb                            ; Start the next calculation or result with B cleared.
        addd    #FB_VIRT                ; Accumulate virtual framebuffer base in the working value.
        tfr     d,u                     ; Carry the working value in D forward in U.
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        adda    #7                      ; Accumulate #7 in the working value.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        leau    a,u                     ; Position U at the A-indexed entry at U for the following access.
        stu     ,y++                    ; Store the prepared field at the Y stream, advancing 2 bytes.
        puls    u                       ; Recover U for the next operation.
bgel_next
        leau    128,u                   ; Position U at the U-relative field at 128 for the following access.
        leax    4,x                     ; Position X at the X-relative field at 4 for the following access.
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     bgel_entity             ; Repeat bgel_entity while the counter or cursor has work remaining.
        ldy     OBJ_SOURCE              ; Fetch u16 object-mask source pointer for the next calculation.
        lda     GATE_COPY_COUNT         ; Fetch shared gate/actor scan scratch for the next store.
        sta     4,y                     ; Store the prepared field at the Y-relative field at 4.
        inc     GATE_ID                 ; Advance current gate index, record the new state.
        lda     GATE_ID                 ; Fetch current gate index for the next calculation.
        cmpa    #MAZE_GATE_COUNT        ; Check the working value against #MAZE_GATE_COUNT, retaining it for the selected path.
        lblo    bgel_gate               ; Below the unsigned bound from the #MAZE_GATE_COUNT test takes bgel_gate.
        rts                             ; Return to the caller.
        endc

;==============================================================================
; draw_gate_entities
;
; Inputs: RENDER_GATE_ID = gate ID+1; ENTITY_TABLE/ENTITY_COUNT
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: restores cached static objects intersecting the restored
;               current-gate plus visual-neighbour union.
;==============================================================================
; === Subroutine ===
; Name: draw_gate_entities
; Type: Subroutine
; Category: maze-and-actors
; Summary: Apply the precomputed sparse entity overlays intersecting one gate.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: RENDER_GATE_ID, ENTITY_WORK and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GATE_START_X, GATE_END_X, ENTITY_WORK
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_gate_entities
        lda     RENDER_GATE_ID          ; Fetch first queued gate ID+1 for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        ldb     #GATE_ENTITY_RECORD_SIZE ; Select the GATE_ENTITY_RECORD_SIZE-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by GATE_ENTITY_RECORD_SIZE to obtain a word-sized offset in D.
        addd    #GATE_ENTITY_LISTS      ; Accumulate #GATE_ENTITY_LISTS in the working value.
        tfr     d,y                     ; Carry the working value in D forward in Y.
        ldd     ,y                      ; Fetch byte or word at Y for the next store.
        std     GATE_START_X            ; Commit the prepared value to gate/entity redraw union, inclusive.
        ldd     2,y                     ; Fetch Y-relative field at 2 for the next store.
        std     GATE_END_X              ; Commit the prepared value to GATE_END_X.
        lda     4,y                     ; Fetch Y-relative field at 4 for the next store.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
        beq     dge_done                ; Zero result selects dge_done.
        leay    5,y                     ; Position Y at the Y-relative field at 5 for the following access.
dge_loop
        ldx     ,y++                    ; Fetch Y stream, advancing 2 bytes for the next calculation.
        lda     2,x                     ; Test X-relative field at 2 while loading the working value into A.
        beq     dge_skip                ; Zero result selects dge_skip.
        ldu     ,y++                    ; Fetch Y stream, advancing 2 bytes for the next calculation.
        ldx     ,y++                    ; Fetch Y stream, advancing 2 bytes for the next calculation.
        lbsr    replay_gate_entity_overlay ; Apply a cached entity's complete mask/value operations to BACK.
        bra     dge_next                ; Continue at dge_next with the current working state.
dge_skip
        leay    4,y                     ; Position Y at the Y-relative field at 4 for the following access.
dge_next
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     dge_loop                ; Repeat dge_loop while the counter or cursor has work remaining.
dge_done
        rts                             ; Return to the caller.

; Apply one selected static entity's exact sparse original operations.  U is
; the precomputed cache pointer and X is the precomputed framebuffer base.
; Transparent nibbles are absent, matching draw_entity_object exactly.
; Inputs: U sparse cache record, X framebuffer base. Returns: registers undefined.
; Side effects: replays exact cached preserve-mask/value operations.
; Mark only roaming actor destinations that intersect the gate mutation.
; ENEMY_CAPTURE_DIRTY=$FF remains the all-actor fallback for non-gate damage;
; positive values are per-slot full-capture bits consumed by bank 3.
; === Subroutine ===
; Name: mark_gate_enemy_overlap
; Type: Subroutine
; Category: maze-and-actors
; Summary: Mark roaming enemy captures whose destinations intersect the current gate mutation.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: GATE_START_X, GATE_END_X, GATE_START_Y, GATE_END_Y, ENEMY_CAPTURE_DIRTY, GATE_COPY_COUNT, ENEMY_WORK
; Writes: GATE_COPY_COUNT, ENEMY_WORK, ENEMY_CAPTURE_DIRTY
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
mark_gate_enemy_overlap
        ldx     #ENEMY_TABLE            ; Use #ENEMY_TABLE as the X cursor base.
        lda     #1                      ; Prepare #1 for shared gate/actor scan scratch.
        sta     GATE_COPY_COUNT         ; Commit the prepared value to shared gate/actor scan scratch.
        ldb     #4                      ; Prepare #4 for banked enemy loop scratch.
        stb     ENEMY_WORK              ; Commit the prepared value to banked enemy loop scratch.
mgeo_loop
        tst     ,x                      ; Check whether byte or word at X before choosing a path.
        beq     mgeo_next               ; Zero result from the byte or word at X test takes mgeo_next.
        tst     6,x                     ; Check whether X-relative field at 6 before choosing a path.
        beq     mgeo_next               ; Zero result from the X-relative field at 6 test takes mgeo_next.
        lda     4,x                     ; Fetch X-relative field at 4 for the next calculation.
        inca                            ; Advance the byte index or count in A.
        cmpa    GATE_START_X            ; Check the working value against gate/entity redraw union, inclusive, retaining it for the selected path.
        blo     mgeo_next               ; Below the unsigned bound from the gate/entity redraw union, inclusive test takes mgeo_next.
        suba    #3                      ; Subtract #3 in the working value.
        bmi     mgeo_y                  ; Negative result selects mgeo_y.
        cmpa    GATE_END_X              ; Check the working value against GATE_END_X, retaining it for the selected path.
        bhi     mgeo_next               ; Above the unsigned bound from the GATE_END_X test takes mgeo_next.
mgeo_y
        lda     5,x                     ; Fetch X-relative field at 5 for the next calculation.
        inca                            ; Advance the byte index or count in A.
        cmpa    GATE_START_Y            ; Check the working value against GATE_START_Y, retaining it for the selected path.
        blo     mgeo_next               ; Below the unsigned bound from the GATE_START_Y test takes mgeo_next.
        suba    #3                      ; Subtract #3 in the working value.
        bmi     mgeo_hit                ; Negative result selects mgeo_hit.
        cmpa    GATE_END_Y              ; Check the working value against GATE_END_Y, retaining it for the selected path.
        bhi     mgeo_next               ; Above the unsigned bound from the GATE_END_Y test takes mgeo_next.
mgeo_hit
        lda     ENEMY_CAPTURE_DIRTY     ; Fetch $FF all actors, otherwise per-slot bits for the next calculation.
        ora     GATE_COPY_COUNT         ; Combine the current bits with shared gate/actor scan scratch.
        sta     ENEMY_CAPTURE_DIRTY     ; Commit the prepared value to $FF all actors, otherwise per-slot bits.
mgeo_next
        asl     GATE_COPY_COUNT         ; Shift shared gate/actor scan scratch toward the high bits for scaling or carry propagation.
        leax    8,x                     ; Position X at the X-relative field at 8 for the following access.
        dec     ENEMY_WORK              ; Count down banked enemy loop scratch, zero marks completion.
        bne     mgeo_loop               ; Repeat mgeo_loop while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; === Table ===
; Name: gate_cross_offsets
; Type: Table
; Category: maze-and-actors
; Summary: Signed cell offsets covering the authored gate's horizontal and vertical span.
; Deep dive: maze-gates-and-enemy-motion
; Reads: restore_gate_background
; Writes: None
; Side effects: None
; Invariants: Signed cell offsets covering the authored gate's horizontal and vertical span.
; === End ===
gate_cross_offsets
        fcb     0,-2,0,-1,-2,0,-1,0,0,0,1,0,0,1
; === Table ===
; Name: gate_diagonal_dot_offsets
; Type: Table
; Category: maze-and-actors
; Summary: Signed cell offsets whose flowers require repair around the diagonal.
; Deep dive: maze-gates-and-enemy-motion
; Reads: restore_gate_diagonal_dots
; Writes: None
; Side effects: None
; Invariants: Signed cell offsets whose flowers require repair around the diagonal.
; === End ===
gate_diagonal_dot_offsets
        fcb     1,-1,-1,1,-1,-1,1,1

;==============================================================================
; Object collision, pickup, death, and state-preserving respawn.
;==============================================================================
; === Subroutine ===
; Name: check_entity_pickup
; Type: Subroutine
; Category: maze-and-actors
; Summary: Resolve a live entity at the player cell and dispatch its skull, heart or letter effect.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENTITY_COUNT, PLAYER_CELL_X, PLAYER_CELL_Y, ENTITY_PTR, ENTITY_TYPE, RENDER_FLAGS, BONUS_LEFT, MULTIPLIER, BONUS_COLOR, RENDER_FLAGS2, PRES_MODE, MENU_SKULL_MODE, SKULL_SAFE_SLOT, ENTITY_WORK
; Writes: ENTITY_WORK, ENTITY_PTR, ENTITY_TYPE, ENTITY_VARIANT, ENTITY_X, ENTITY_Y, RENDER_FLAGS, BONUS_LEFT, PICKUP_MULTIPLIER, MULTIPLIER, RENDER_FLAGS2, DEATH_TIMER, DEATH_STATE, PLAYER_DIR, PLAYER_WANT
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
check_entity_pickup
        ldx     #ENTITY_TABLE           ; Use #ENTITY_TABLE as the X cursor base.
        lda     ENTITY_COUNT            ; Fetch active entity-table record count for the next store.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
cep_loop
        stx     ENTITY_PTR              ; Commit the prepared value to u16 current entity record pointer.
        lda     2,x                     ; Test X-relative field at 2 while loading the working value into A.
        lbeq    cep_next                ; Zero result selects cep_next.
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        cmpa    PLAYER_CELL_X           ; Check the working value against player maze column, retaining it for the selected path.
        lbne    cep_next                ; Nonzero result from the player maze column test takes cep_next.
        lda     1,x                     ; Fetch X-relative field at 1 for the next calculation.
        cmpa    PLAYER_CELL_Y           ; Check the working value against player maze row, retaining it for the selected path.
        lbne    cep_next                ; Nonzero result from the player maze row test takes cep_next.
        lda     2,x                     ; Fetch X-relative field at 2 for the next store.
        sta     ENTITY_TYPE             ; Commit the prepared value to ENTITY_TYPE.
        lda     3,x                     ; Fetch X-relative field at 3 for the next store.
        sta     ENTITY_VARIANT          ; Commit the prepared value to ENTITY_VARIANT.
        lda     ,x                      ; Fetch byte or word at X for the next store.
        sta     ENTITY_X                ; Commit the prepared value to entity/draw scratch.
        lda     1,x                     ; Fetch X-relative field at 1 for the next store.
        sta     ENTITY_Y                ; Commit the prepared value to ENTITY_Y.
        lbsr    expose_player_background ; Set the request to expose the old player background during composition.
        ldx     ENTITY_PTR              ; Fetch u16 current entity record pointer for the next calculation.
        lda     ENTITY_TYPE             ; Fetch ENTITY_TYPE for the next calculation.
        cmpa    #ENTITY_SKULL           ; Check the working value against #ENTITY_SKULL, retaining it for the selected path.
        beq     cep_skull               ; Zero result from the #ENTITY_SKULL test takes cep_skull.
        clr     2,x                     ; Reset X-relative field at 2 to its zero state.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ifne    ADAPTIVE_RENDERING
        ora     #RF_DOT                 ; Combine the current bits with #RF_DOT.
        else
        ora     #RF_ENTITIES            ; Combine the current bits with #RF_ENTITIES.
        endc
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        dec     BONUS_LEFT              ; Count down uncollected hearts and letters, zero marks completion.
        lda     MULTIPLIER              ; Fetch score multiplier: 1,2,3,5 for the next store.
        sta     PICKUP_MULTIPLIER       ; Commit the prepared value to multiplier in force before this pickup.
        lbsr    add_bonus_score         ; Add the collected heart or letter's colour value times the active score multiplier.
        lda     ENTITY_TYPE             ; Fetch ENTITY_TYPE for the next calculation.
        cmpa    #ENTITY_HEART           ; Check the working value against #ENTITY_HEART, retaining it for the selected path.
        bne     cep_letter              ; Nonzero result from the #ENTITY_HEART test takes cep_letter.
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next calculation.
        cmpa    #COLOR_BLUE             ; Check the working value against blue pen, retaining it for the selected path.
        bne     cep_check_clear         ; Nonzero result from the blue pen test takes cep_check_clear.
        lda     MULTIPLIER              ; Fetch score multiplier: 1,2,3,5 for the next calculation.
        cmpa    #5                      ; Check the working value against #5, retaining it for the selected path.
        beq     cep_check_clear         ; Zero result from the #5 test takes cep_check_clear.
        cmpa    #3                      ; Check the working value against #3, retaining it for the selected path.
        beq     cep_multiplier_five     ; Zero result from the #3 test takes cep_multiplier_five.
        inca                            ; Advance the byte index or count in A.
        sta     MULTIPLIER              ; Commit the prepared value to score multiplier: 1,2,3,5.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_MULTIPLIER         ; Combine the current bits with #RF2_MULTIPLIER.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        bra     cep_check_clear         ; Continue at cep_check_clear with the current working state.
cep_multiplier_five
        lda     #5                      ; Prepare #5 for score multiplier: 1,2,3,5.
        sta     MULTIPLIER              ; Commit the prepared value to score multiplier: 1,2,3,5.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_MULTIPLIER         ; Combine the current bits with #RF2_MULTIPLIER.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        bra     cep_check_clear         ; Continue at cep_check_clear with the current working state.
cep_letter
        lbsr    apply_letter_pickup     ; Update SPECIAL/EXTRA state; complete-profile letter fields are painted by the queued shared HUD refresh.
cep_check_clear
        bsr    begin_score_popup        ; Freeze the collected object's colour tier and multiplier for its score popup.
        ifne ADAPTIVE_RENDERING
        jsr     AD_STAGE_CLEAR_EXEC     ; Set stage-clear pending after all dots and bonuses are cleared.
        else
        lbsr    check_stage_clear       ; Latch stage completion after the last dot and the last bonus are consumed.
        endc
        rts                             ; Return to the caller.
cep_skull
        ifne COMPLETE_PROFILE
        tst     PRES_MODE               ; Check whether presentation dispatcher mode before choosing a path.
        bne     cep_arcade_skull        ; Nonzero result: clear the stage skulls under the original collision rule.
        tst     MENU_SKULL_MODE         ; Check whether MENU_SKULL_MODE before choosing a path.
        beq     cep_arcade_skull        ; Zero result: clear the stage skulls under the original collision rule.
        ldb     SKULL_SAFE_SLOT         ; Fetch SKULL_SAFE_SLOT for the next calculation.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        addb    #(ENTITY_TABLE-4)&$FF   ; Accumulate #(ENTITY_TABLE-4)&$FF in the working value.
        cmpb    ENTITY_PTR+1            ; Check the working value against ENTITY_PTR+1, retaining it for the selected path.
        bne     cep_drop_hit            ; Nonzero result from the ENTITY_PTR+1 test takes cep_drop_hit.
        rts                             ; Return to the caller.
cep_drop_hit
        clr     2,x                     ; Reset X-relative field at 2 to its zero state.
        bra     cep_skull_dirty         ; Continue at cep_skull_dirty with the current working state.
; Clear the stage skulls under the original collision rule.
cep_arcade_skull
        endc
        ldx     #ENTITY_TABLE           ; Use #ENTITY_TABLE as the X cursor base.
        lda     ENTITY_COUNT            ; Fetch active entity-table record count for the next store.
        sta     ENTITY_WORK             ; Commit the prepared value to remaining entity iterations.
cep_skull_loop
        lda     2,x                     ; Fetch X-relative field at 2 for the next calculation.
        cmpa    #ENTITY_SKULL           ; Check the working value against #ENTITY_SKULL, retaining it for the selected path.
        bne     cep_skull_next          ; Nonzero result from the #ENTITY_SKULL test takes cep_skull_next.
        clr     2,x                     ; Reset X-relative field at 2 to its zero state.
cep_skull_next
        leax    4,x                     ; Advance X to the next four-byte entity record.
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        bne     cep_skull_loop          ; Repeat cep_skull_loop while the counter or cursor has work remaining.
cep_skull_dirty
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_ENTITIES            ; Combine the current bits with #RF_ENTITIES.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
; Begin the player death sequence after resolving the skull rule.
cep_start_death
        clr     DEATH_TIMER             ; Reset death age plus initial-entry wait/padding sentinel to its zero state.
        lda     #1                      ; Prepare #1 for 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        sta     DEATH_STATE             ; Commit the prepared value to 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        lda     #DIR_NONE               ; Prepare neutral direction for active direction or $FF.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        sta     PLAYER_WANT             ; Commit the prepared value to last non-neutral requested direction.
        lbsr    enemy_tick              ; Advance enemy state for one scheduled tick.
        rts                             ; Return to the caller.

; Replace the player with the collected colour's score graphic for the exact
; 30-frame MAME hold. The Vbord countdown is independent of joystick input.
; Movement pauses, so the existing player background remains authoritative.
; === Subroutine ===
; Name: begin_score_popup
; Type: Subroutine
; Category: maze-and-actors
; Summary: Freeze the collected object's colour tier and multiplier for its score popup.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: BONUS_COLOR, RENDER_FLAGS2
; Writes: PICKUP_FRAME, PICKUP_TIMER, RENDER_FLAGS2
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
begin_score_popup
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next calculation.
        cmpa    #COLOR_BLUE             ; Check the working value against blue pen, retaining it for the selected path.
        beq     bsp_blue                ; Zero result from the blue pen test takes bsp_blue.
        cmpa    #COLOR_YELLOW           ; Check the working value against yellow pen, retaining it for the selected path.
        beq     bsp_yellow              ; Zero result from the yellow pen test takes bsp_yellow.
        lda     #2              ; Red 800 frame
        bra     bsp_frame               ; Continue at bsp_frame with the current working state.
bsp_blue
        clra                    ; Blue 100 frame
        bra     bsp_frame               ; Continue at bsp_frame with the current working state.
bsp_yellow
        lda     #1              ; Yellow 300 frame
bsp_frame
        sta     PICKUP_FRAME            ; Commit the prepared value to 0=100, 1=300, 2=800.
        lda     #PICKUP_HOLD_FRAMES     ; Prepare #PICKUP_HOLD_FRAMES for score-sprite hold.
        sta     PICKUP_TIMER            ; Commit the prepared value to score-sprite hold.
        lbsr    expose_player_background ; Set the request to expose the old player background during composition.
        lda     RENDER_FLAGS2           ; Fetch secondary render intents for the next calculation.
        ora     #RF2_POPUP              ; Combine the current bits with #RF2_POPUP.
        sta     RENDER_FLAGS2           ; Commit the prepared value to secondary render intents.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: pickup_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Count down the frozen pickup score pose and request repaint when it expires.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PICKUP_TIMER, PLAYER_FB, RENDER_FLAGS
; Writes: PICKUP_TIMER, PLAYER_OLD_FB, RENDER_FLAGS
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
pickup_tick
        lda     PICKUP_TIMER            ; Test score-sprite hold while loading the working value into A.
        beq     put_done                ; Zero result selects put_done.
        dec     PICKUP_TIMER            ; Count down score-sprite hold, zero marks completion.
        bne     put_done                ; Repeat put_done while the counter or cursor has work remaining.
        ldd     PLAYER_FB               ; Fetch current player sprite origin for the next store.
        std     PLAYER_OLD_FB           ; Commit the prepared value to previous saved sprite origin.
        lbsr    expose_player_background ; Set the request to expose the old player background during composition.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_PLAYER              ; Combine the current bits with #RF_PLAYER.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
put_done
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: draw_score_popup
; Type: Subroutine
; Category: maze-and-actors
; Summary: Paint the frozen pickup score and any multiplier over the player position.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PICKUP_FRAME, BONUS_COLOR, PLAYER_FB and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GIME_PAR5
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_score_popup
        lda     PICKUP_FRAME            ; Fetch 0=100, 1=300, 2=800 for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     BONUS_COLOR             ; Fetch active bonus colour for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        ldb     #3                      ; Select the 3-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 3 to obtain a word-sized offset in D.
        addb    ,s+                     ; Accumulate stacked value at offset 0 in the working value.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        leau    popup_sparse_streams,pcr ; Locate popup_sparse_streams without depending on its final assembled address.
        leau    d,u                     ; Position U at the D-indexed entry at U for the following access.
        ldu     ,u                      ; Fetch byte or word at U for the next calculation.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        leax    -800,x          ; score pixels occupy rows 0-5 of the footprint
        lda     #PRESENTATION_PAYLOAD_PAGE ; Prepare #PRESENTATION_PAYLOAD_PAGE for PAR5 bank at $A000-$BFFF.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        jsr     PRESENTATION_MODULE_DRAW ; Invoke PRESENTATION_MODULE_DRAW.
        bsr    draw_popup_multiplier    ; Paint the small multiplier attached to the frozen pickup score.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: draw_popup_multiplier
; Type: Subroutine
; Category: maze-and-actors
; Summary: Paint the small multiplier attached to the frozen pickup score.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PICKUP_MULTIPLIER, PLAYER_FB and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GIME_PAR5
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_popup_multiplier
        lda     PICKUP_MULTIPLIER       ; Fetch multiplier in force before this pickup for the next calculation.
        cmpa    #1                      ; Check the working value against #1, retaining it for the selected path.
        beq     dpm_done                ; Zero result from the #1 test takes dpm_done.
        cmpa    #2                      ; Check the working value against #2, retaining it for the selected path.
        beq     dpm_two                 ; Zero result from the #2 test takes dpm_two.
        cmpa    #3                      ; Check the working value against #3, retaining it for the selected path.
        beq     dpm_three               ; Zero result from the #3 test takes dpm_three.
        lda     #2                      ; Use 2 as the immediate value for the following calculation.
        bra     dpm_select              ; Continue at dpm_select with the current working state.
dpm_two
        clra                            ; Start the next calculation or result with A cleared.
        bra     dpm_select              ; Continue at dpm_select with the current working state.
dpm_three
        lda     #1                      ; Use 1 as the immediate value for the following calculation.
dpm_select
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        leau    popup_multiplier_sparse_streams,pcr ; Locate popup_multiplier_sparse_streams without depending on its final assembled address.
        leau    a,u                     ; Position U at the A-indexed entry at U for the following access.
        ldu     ,u                      ; Fetch byte or word at U for the next calculation.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        leax    803,x            ; right-centre multiplier in footprint rows 7-12
        lda     #PRESENTATION_PAYLOAD_PAGE ; Prepare #PRESENTATION_PAYLOAD_PAGE for PAR5 bank at $A000-$BFFF.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        jsr     PRESENTATION_MODULE_DRAW ; Invoke PRESENTATION_MODULE_DRAW.
dpm_done
        rts                             ; Return to the caller.

; MAME-measured death sequence: R6C7 for 29 frames, the next twelve
; shrink/wing frames for five frames each, R7C11 stationary for 30 frames,
; then 114 moving frames and a 37-frame blank before the replacement enters.
; === Subroutine ===
; Name: death_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance the death poses and hand off to replacement entry or game-over flow.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: DEATH_STATE, PLAYER_ERASED, PLAYER_FB, PLAYER_BG_VALID, RENDER_FLAGS, DEATH_TIMER, DEATH_FRAME, LIVES, AUDIO_MUSIC_PUBLISHED_BUSY
; Writes: PLAYER_OLD_FB, RENDER_FLAGS, DEATH_FRAME, DEATH_TIMER, DEATH_STATE, PLAYER_FB, LIVES, PLAYER_BG_VALID, FB_META_A, FB_META_B, INITIAL_ENTRY_STATE, PLAYER_DIR, PLAYER_WANT, PLAYER_TICK_PENDING
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
death_tick
        lda     DEATH_STATE             ; Fetch 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over for the next calculation.
        cmpa    #4                      ; Check the working value against #4, retaining it for the selected path.
        lbeq    dt_done                 ; Zero result from the #4 test takes dt_done.
        tst     PLAYER_ERASED           ; Check whether nonzero after old player background is exposed before choosing a path.
        bne     dt_mark_render          ; Nonzero result from the nonzero after old player background is exposed test takes dt_mark_render.
        ldd     PLAYER_FB               ; Fetch current player sprite origin for the next store.
        std     PLAYER_OLD_FB           ; Commit the prepared value to previous saved sprite origin.
        tst     PLAYER_BG_VALID         ; Check whether PLAYER_BG_PTR contains restorable pixels before choosing a path.
        beq     dt_mark_render          ; Zero result from the PLAYER_BG_PTR contains restorable pixels test takes dt_mark_render.
        lbsr    expose_player_background ; Set the request to expose the old player background during composition.
dt_mark_render
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_DEATH               ; Combine the current bits with #RF_DEATH.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        lda     DEATH_STATE             ; Fetch 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over for the next calculation.
        cmpa    #1                      ; Check the working value against #1, retaining it for the selected path.
        beq     dt_shrink               ; Zero result from the #1 test takes dt_shrink.
        cmpa    #2                      ; Check the working value against #2, retaining it for the selected path.
        beq     dt_wings                ; Zero result from the #2 test takes dt_wings.
        cmpa    #3                      ; Check the working value against #3, retaining it for the selected path.
        lbeq    dt_blank                ; Zero result from the #3 test takes dt_blank.
        rts                     ; state 4: terminal game-over hold
dt_shrink
        lda     DEATH_TIMER             ; Fetch death age plus initial-entry wait/padding sentinel for the next calculation.
        cmpa    #29                     ; Check the working value against #29, retaining it for the selected path.
        blo     dt_first_circle         ; Below the unsigned bound from the #29 test takes dt_first_circle.
        suba    #29                     ; Subtract #29 in the working value.
        ldb     #1                      ; Use 1 as the immediate comparison or update value.
dt_shrink_divide
        cmpa    #5                      ; Check the working value against #5, retaining it for the selected path.
        blo     dt_shrink_frame         ; Below the unsigned bound from the #5 test takes dt_shrink_frame.
        suba    #5                      ; Subtract #5 in the working value.
        incb                            ; Advance the byte index or count in B.
        bra     dt_shrink_divide        ; Continue at dt_shrink_divide with the current working state.
dt_shrink_frame
        stb     DEATH_FRAME             ; Commit the prepared value to selected curated death frame.
        bra     dt_shrink_draw          ; Continue at dt_shrink_draw with the current working state.
dt_first_circle
        clr     DEATH_FRAME             ; Reset selected curated death frame to its zero state.
dt_shrink_draw
        inc     DEATH_TIMER             ; Advance death age plus initial-entry wait/padding sentinel, record the new state.
        lda     DEATH_TIMER             ; Fetch death age plus initial-entry wait/padding sentinel for the next calculation.
        cmpa    #89             ; first frame 29, next twelve 5 each
        lblo    dt_done                 ; Below the unsigned bound from the #89 test takes dt_done.
        lda     #2                      ; Prepare #2 for 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        sta     DEATH_STATE             ; Commit the prepared value to 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        clr     DEATH_TIMER             ; Reset death age plus initial-entry wait/padding sentinel to its zero state.
        rts                             ; Return to the caller.
dt_wings
        lda     DEATH_TIMER             ; Fetch death age plus initial-entry wait/padding sentinel for the next calculation.
        cmpa    #144            ; 30 stationary + 114 moving frames
        bhs     dt_finish_wings         ; At or above the unsigned bound from the #144 test takes dt_finish_wings.
        ldb     DEATH_FRAME             ; Fetch selected curated death frame for the next calculation.
        cmpb    #$FF                    ; Check the working value against #$FF, retaining it for the selected path.
        beq     dt_swing_hidden         ; Zero result from the #$FF test takes dt_swing_hidden.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        cmpa    #30                     ; Check the working value against #30, retaining it for the selected path.
        blo     dt_swing_store          ; Below the unsigned bound from the #30 test takes dt_swing_store.
        suba    #30                     ; Subtract #30 in the working value.
        clrb                            ; Start the next calculation or result with B cleared.
dt_swing_quarter
        cmpa    #15                     ; Check the working value against #15, retaining it for the selected path.
        blo     dt_swing_phase          ; Below the unsigned bound from the #15 test takes dt_swing_phase.
        suba    #15                     ; Subtract #15 in the working value.
        incb                            ; Advance the byte index or count in B.
        bra     dt_swing_quarter        ; Continue at dt_swing_quarter with the current working state.
dt_swing_phase
        cmpa    #2                      ; Check the working value against #2, retaining it for the selected path.
        blo     dt_swing_horizontal     ; Below the unsigned bound from the #2 test takes dt_swing_horizontal.
        cmpa    #10                     ; Check the working value against #10, retaining it for the selected path.
        bhs     dt_swing_horizontal     ; At or above the unsigned bound from the #10 test takes dt_swing_horizontal.
        cmpx    #FB_VIRT+160            ; Check the working value against #FB_VIRT+160, retaining it for the selected path.
        bhs     dt_swing_rise           ; At or above the unsigned bound from the #FB_VIRT+160 test takes dt_swing_rise.
        lda     #$FF            ; origin crossed top edge; keep timing off-screen
        sta     DEATH_FRAME             ; Commit the prepared value to selected curated death frame.
        bra     dt_swing_hidden         ; Continue at dt_swing_hidden with the current working state.
dt_swing_rise
        leax    -160,x           ; one arcade pixel upward
dt_swing_horizontal
        cmpa    #6                      ; Check the working value against #6, retaining it for the selected path.
        bhs     dt_swing_store          ; At or above the unsigned bound from the #6 test takes dt_swing_store.
        bita    #1                      ; Test the selected bits of #1 without consuming the working value.
        beq     dt_swing_store  ; two CoCo pixels every second arcade step
        andb    #$03            ; repeat the captured four-quarter motion cycle
        cmpb    #1                      ; Check the working value against #1, retaining it for the selected path.
        beq     dt_swing_left           ; Zero result from the #1 test takes dt_swing_left.
        cmpb    #2                      ; Check the working value against #2, retaining it for the selected path.
        beq     dt_swing_left           ; Zero result from the #2 test takes dt_swing_left.
        leax    1,x                     ; Position X at the X-relative field at 1 for the following access.
        bra     dt_swing_store          ; Continue at dt_swing_store with the current working state.
dt_swing_left
        leax    -1,x                    ; Count down in X, setting Z at the end of the loop.
dt_swing_store
        stx     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        lda     #DEATH_ANGEL_FRAME      ; Prepare #DEATH_ANGEL_FRAME for selected curated death frame.
        sta     DEATH_FRAME             ; Commit the prepared value to selected curated death frame.
dt_swing_hidden
        inc     DEATH_TIMER             ; Advance death age plus initial-entry wait/padding sentinel, record the new state.
        rts                             ; Return to the caller.
dt_finish_wings
        lda     #3                      ; Prepare #3 for 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        sta     DEATH_STATE             ; Commit the prepared value to 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        lda     #37                     ; Prepare #37 for death age plus initial-entry wait/padding sentinel.
        sta     DEATH_TIMER             ; Commit the prepared value to death age plus initial-entry wait/padding sentinel.
        rts                             ; Return to the caller.
dt_blank
        lda     DEATH_TIMER             ; Test death age plus initial-entry wait/padding sentinel while loading the working value into A.
        beq     dt_finish_blank         ; Zero result selects dt_finish_blank.
        dec     DEATH_TIMER             ; Count down death age plus initial-entry wait/padding sentinel, zero marks completion.
        rts                             ; Return to the caller.
dt_finish_blank
        lda     LIVES                   ; Test reserve lives after the active player enters while loading the working value into A.
        beq     dt_game_over            ; Zero result selects dt_game_over.
        deca                            ; Count the current item against the loop limit in A.
        sta     LIVES                   ; Commit the prepared value to reserve lives after the active player enters.
        ifne COMPLETE_PROFILE
        clrb                            ; Start the next calculation or result with B cleared.
        lbsr    tp_death                ; Save the active player and schedule the next eligible turn.
        tsta                            ; Check whether A is zero or negative before choosing a path.
        bne     dt_game_over_pose       ; Nonzero result selects dt_game_over_pose.
        endc
        clr     PLAYER_BG_VALID         ; Reset PLAYER_BG_PTR contains restorable pixels to its zero state.
        clr     FB_META_A+FBM_PLAYER_VALID ; Reset FB_META_A+FBM_PLAYER_VALID to its zero state.
        clr     FB_META_B+FBM_PLAYER_VALID ; Reset FB_META_B+FBM_PLAYER_VALID to its zero state.
        clr     FB_META_A+FBM_ANGEL_COL9_VALID ; Reset FB_META_A+FBM_ANGEL_COL9_VALID to its zero state.
        clr     FB_META_B+FBM_ANGEL_COL9_VALID ; Reset FB_META_B+FBM_ANGEL_COL9_VALID to its zero state.
        ifeq    HIGHSCORE_TEST_PROFILE
        tst     AUDIO_MUSIC_PUBLISHED_BUSY ; Check whether AUDIO_MUSIC_PUBLISHED_BUSY before choosing a path.
        beq     dt_entry_music_idle     ; Zero result from the AUDIO_MUSIC_PUBLISHED_BUSY test takes dt_entry_music_idle.
        inc     DEATH_TIMER             ; Advance death age plus initial-entry wait/padding sentinel, record the new state.
        lda     #ENTRY_WAIT_STAGE       ; Prepare #ENTRY_WAIT_STAGE for live-only initial marker/maze-entry state.
        sta     INITIAL_ENTRY_STATE     ; Commit the prepared value to live-only initial marker/maze-entry state.
        bra     dt_entry_done           ; Continue at dt_entry_done with the current working state.
dt_entry_music_idle
        lbsr    marker_entry_begin ; death path already consumed the reserve
dt_entry_done
        endc
        clr     DEATH_STATE             ; Reset 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over to its zero state.
        rts                             ; Return to the caller.
dt_game_over
        ifne COMPLETE_PROFILE
        ldb     #1                      ; Use 1 as the immediate value for the following calculation.
        lbsr    tp_death                ; Save the active player and schedule the next eligible turn.
        endc
dt_game_over_pose
        lda     #4                      ; Prepare #4 for 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        sta     DEATH_STATE             ; Commit the prepared value to 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        lda     #DIR_NONE               ; Prepare neutral direction for active direction or $FF.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        sta     PLAYER_WANT             ; Commit the prepared value to last non-neutral requested direction.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        clr     PLAYER_BG_VALID         ; Reset PLAYER_BG_PTR contains restorable pixels to its zero state.
        clr     FB_META_A+FBM_ANGEL_COL9_VALID ; Reset FB_META_A+FBM_ANGEL_COL9_VALID to its zero state.
        clr     FB_META_B+FBM_ANGEL_COL9_VALID ; Reset FB_META_B+FBM_ANGEL_COL9_VALID to its zero state.
dt_done
        rts                             ; Return to the caller.

; The sparse decoder borrows page $39 for the death art. The wider Angel pose also needs one extra saved byte column.
; === Subroutine ===
; Name: draw_death_frame
; Type: Subroutine
; Category: maze-and-actors
; Summary: Draw death frame using page-$39 right-aligned sparse streams, saving the 9th column for Angel.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: DEATH_FRAME, PLAYER_FB and the selected source tile, mask or existing destination pixels as applicable.
; Writes: GIME_PAR5
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_death_frame
        lbsr    save_player             ; Save player.
        lda     DEATH_FRAME             ; Fetch selected curated death frame for the next calculation.
        cmpa    #DEATH_ANGEL_FRAME      ; Check the working value against #DEATH_ANGEL_FRAME, retaining it for the selected path.
        bne     ddf_map                 ; Nonzero result from the #DEATH_ANGEL_FRAME test takes ddf_map.
        bsr     save_angel_col9         ; Save the 9th byte column (rows 0..15 at PLAYER_FB+8) into the active BACK owner ledger when drawing Angel.
        lda     DEATH_FRAME             ; Fetch selected curated death frame for the next calculation.
ddf_map
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
; @audit-use {"id":"death-sparse-index","symbol":"DEATH_SPARSE_INDEX","requires_symbol":"DEATH_SPARSE_INDEX"}
        ldu     #DEATH_SPARSE_INDEX     ; Use #DEATH_SPARSE_INDEX as the U cursor base.
        ldb     #PRESENTATION_PAYLOAD_PAGE ; Prepare #PRESENTATION_PAYLOAD_PAGE for PAR5 bank at $A000-$BFFF.
        stb     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        ldu     a,u                     ; Fetch A-indexed entry at U for the next calculation.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        jsr     PRESENTATION_MODULE_DRAW ; Invoke PRESENTATION_MODULE_DRAW.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: save_angel_col9
; Type: Subroutine
; Category: framebuffer
; Summary: Save the 9th byte column (rows 0..15 at PLAYER_FB+8) into the active BACK owner ledger when drawing Angel.
; Deep dive: framebuffer-publication
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: FB_BACK_ID, PLAYER_FB and the selected source tile, mask or existing destination pixels as applicable.
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
save_angel_col9
        ldu     #FB_META_A+FBM_ANGEL_COL9_VALID ; Use #FB_META_A+FBM_ANGEL_COL9_VALID as the U cursor base.
        tst     FB_BACK_ID              ; Check whether composition framebuffer owner before choosing a path.
        beq     sac_ready               ; Zero result from the composition framebuffer owner test takes sac_ready.
        ldu     #FB_META_B+FBM_ANGEL_COL9_VALID ; Use #FB_META_B+FBM_ANGEL_COL9_VALID as the U cursor base.
sac_ready
        lda     #1                      ; Prepare #1 for U stream, advancing 1 byte.
        sta     ,u+                     ; Store the prepared field at the U stream, advancing 1 byte.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        leax    8,x                     ; Position X at the X-relative field at 8 for the following access.
        ldb     #16                     ; Use 16 as the immediate value for the following calculation.
sac_row
        lda     ,x                      ; Fetch byte or word at X for the next store.
        sta     ,u+                     ; Store the prepared field at the U stream, advancing 1 byte.
        leax    160,x                   ; Position X at the X-relative field at 160 for the following access.
        decb                            ; Count the current item against the loop limit in B.
        bne     sac_row                 ; Repeat sac_row while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: restore_angel_col9
; Type: Subroutine
; Category: framebuffer
; Summary: Restore the saved 9th byte column (rows 0..15 at PLAYER_OLD_FB+8) for the active BACK owner if valid, then clear its valid flag.
; Deep dive: framebuffer-publication
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: FB_BACK_ID, PLAYER_FB, ENTITY_PTR, ENTITY_WORK and the selected source tile, mask or existing destination pixels as applicable.
; Writes: ENTITY_WORK
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
restore_angel_col9
        ldu     #FB_META_A+FBM_ANGEL_COL9_VALID ; Use #FB_META_A+FBM_ANGEL_COL9_VALID as the U cursor base.
        tst     FB_BACK_ID              ; Check whether composition framebuffer owner before choosing a path.
        beq     rac_check               ; Zero result from the composition framebuffer owner test takes rac_check.
        ldu     #FB_META_B+FBM_ANGEL_COL9_VALID ; Use #FB_META_B+FBM_ANGEL_COL9_VALID as the U cursor base.
rac_check
        tst     ,u                      ; Check whether byte or word at U before choosing a path.
        beq     rac_done                ; Zero result from the byte or word at U test takes rac_done.
        clr     ,u+                     ; Reset U stream, advancing 1 byte to its zero state.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        leax    8,x                     ; Position X at the X-relative field at 8 for the following access.
        ldb     #16                     ; Use 16 as the immediate value for the following calculation.
rac_row
        lda     ,u+                     ; Fetch U stream, advancing 1 byte for the next store.
        sta     ,x                      ; Commit the prepared pixel or record data to the byte or word at X.
        leax    160,x                   ; Position X at the X-relative field at 160 for the following access.
        decb                            ; Count the current item against the loop limit in B.
        bne     rac_row                 ; Repeat rac_row while the counter or cursor has work remaining.
rac_done
        rts                             ; Return to the caller.

cep_next
        ldx     ENTITY_PTR              ; Fetch u16 current entity record pointer for the next calculation.
        leax    4,x                     ; Position X at the X-relative field at 4 for the following access.
        dec     ENTITY_WORK             ; Count down remaining entity iterations, zero marks completion.
        lbne    cep_loop                ; Repeat cep_loop while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: restore_entity_footprint
; Type: Subroutine
; Category: maze-and-actors
; Summary: Redraw the current four maze cells underneath a removed or newly placed entity.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENTITY_X, ENTITY_Y, TEST_X, TEST_Y and the selected source tile, mask or existing destination pixels as applicable.
; Writes: TEST_X, TEST_Y
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
restore_entity_footprint
        lda     ENTITY_X                ; Fetch entity/draw scratch for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        sta     TEST_X                  ; Commit the prepared value to candidate maze column.
        lda     ENTITY_Y                ; Fetch ENTITY_Y for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        sta     TEST_Y                  ; Commit the prepared value to candidate maze row.
        bsr     draw_maze_state_cell    ; Select the tile for a writable maze cell, including its remaining flower.
        inc     TEST_X                  ; Advance candidate maze column, record the new state.
        bsr     draw_maze_state_cell    ; Select the tile for a writable maze cell, including its remaining flower.
        dec     TEST_X                  ; Count down candidate maze column, zero marks completion.
        inc     TEST_Y                  ; Advance candidate maze row, record the new state.
        bsr     draw_maze_state_cell    ; Select the tile for a writable maze cell, including its remaining flower.
        inc     TEST_X                  ; Advance candidate maze column, record the new state.
        bsr     draw_maze_state_cell    ; Select the tile for a writable maze cell, including its remaining flower.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: draw_maze_state_cell
; Type: Subroutine
; Category: maze-and-actors
; Summary: Select the tile for a writable maze cell, including its remaining flower.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: TEST_Y, TEST_X and the selected source tile, mask or existing destination pixels as applicable.
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_maze_state_cell
        lbsr    test_cell_offset        ; Convert TEST_X/Y to a row-major maze offset in D.
        ldx     #MAZE_STATE             ; Use #MAZE_STATE as the X cursor base.
        lda     d,x                     ; Test D-indexed entry at X while loading the working value into A.
        bmi     dmsc_dot                ; Negative result selects dmsc_dot.
        ; Recover this cell's authored screen tile unless it was a consumed dot.
        lda     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        ldb     #40                     ; Select the 40-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 40 to obtain a word-sized offset in D.
        addb    TEST_X                  ; Accumulate candidate maze column in the working value.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        addd    #8                      ; Accumulate #8 in the working value.
        leax    screen_map,pcr          ; Locate screen_map without depending on its final assembled address.
        ldb     d,x                     ; Fetch D-indexed entry at X for the next calculation.
        cmpb    #MAZE_DOT_TILE          ; Check the working value against #MAZE_DOT_TILE, retaining it for the selected path.
        bne     dmsc_draw               ; Nonzero result from the #MAZE_DOT_TILE test takes dmsc_draw.
        ldb     #MAZE_CLEAN_TILE        ; Select #MAZE_CLEAN_TILE for the next operation.
        bra     dmsc_draw               ; Continue at dmsc_draw with the current working state.
dmsc_dot
        ldb     #MAZE_DOT_TILE          ; Select #MAZE_DOT_TILE for the next operation.
dmsc_draw
        bsr    draw_cell_tile           ; Replace one semantic maze cell with an opaque authored tile.
        rts                             ; Return to the caller.

;==============================================================================
; prepare_cell_tile
;
; Inputs: B = screen tile ID; TEST_X,TEST_Y = semantic maze cell
; Returns: X = framebuffer destination; Y = packed tile source
; Clobbers: A, B, D, CC
;==============================================================================
; === Subroutine ===
; Name: prepare_cell_tile
; Type: Subroutine
; Category: maze-and-actors
; Summary: Resolve one semantic maze cell and screen tile to framebuffer and tile-source pointers.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: TEST_Y, TEST_X, DRAW_TILE and the selected source tile, mask or existing destination pixels as applicable.
; Writes: DRAW_TILE
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
prepare_cell_tile
        stb     DRAW_TILE               ; Commit the prepared value to tile ID for draw_cell_tile.
        lda     TEST_Y                  ; Fetch candidate maze row for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        adda    TEST_Y                  ; Accumulate candidate maze row in the working value.
        clrb                            ; Start the next calculation or result with B cleared.
        addd    #FB_VIRT                ; Accumulate virtual framebuffer base in the working value.
        tfr     d,x                     ; Carry the working value in D forward in X.
        lda     TEST_X                  ; Fetch candidate maze column for the next calculation.
        adda    #8                      ; Accumulate #8 in the working value.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        leax    a,x                     ; Position X at the A-indexed entry at X for the following access.
        lda     DRAW_TILE               ; Fetch tile ID for draw_cell_tile for the next calculation.
        ldb     #32                     ; Select the 32-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 32 to obtain a word-sized offset in D.
        leay    screen_tiles,pcr        ; Locate screen_tiles without depending on its final assembled address.
        leay    d,y                     ; Position Y at the D-indexed entry at Y for the following access.
        rts                             ; Return to the caller.

;==============================================================================
; draw_cell_tile
;
; Inputs: B = screen tile ID; TEST_X,TEST_Y = semantic maze cell
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: writes one 8x8 tile to the framebuffer.
;==============================================================================
; === Subroutine ===
; Name: draw_cell_tile
; Type: Subroutine
; Category: maze-and-actors
; Summary: Replace one semantic maze cell with an opaque authored tile.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: B = tile ID, TEST_X/Y = semantic maze cell.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_cell_tile
        bsr    prepare_cell_tile        ; Resolve one semantic maze cell and screen tile to framebuffer and tile-source pointers.
        lbsr    blit_tile               ; Copy an opaque 8-by-8 packed tile into the current framebuffer.
        rts                             ; Return to the caller.

;==============================================================================
; draw_cell_overlay
;
; Inputs: B = transparent gate tile ID; TEST_X,TEST_Y = semantic maze cell
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: blends one gate-only 8x8 tile into the framebuffer.
;==============================================================================
; === Subroutine ===
; Name: draw_cell_overlay
; Type: Subroutine
; Category: maze-and-actors
; Summary: Blend one gate-only tile on its semantic maze cell.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: B = transparent gate tile ID, TEST_X/Y = semantic maze cell.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_cell_overlay
        bsr    prepare_cell_tile        ; Resolve one semantic maze cell and screen tile to framebuffer and tile-source pointers.
        lda     #8                      ; Use 8 as the immediate value for the following calculation.
        ldb     #4                      ; Use 4 as the immediate value for the following calculation.
        lbsr    blit_transparent        ; Blend packed rows into the current framebuffer using pen zero as transparency.
        rts                             ; Return to the caller.

;==============================================================================
; eat_dot — clear a newly entered dotted cell and redraw its clean tile.
;
; Inputs:
;   Current player cell and framebuffer pointer
;
; Returns:
;   A, B, D, X, Y, U, CC — undefined
;
; Side effects:
;   Clears bit 7 in MAZE_STATE and updates one framebuffer tile.
;==============================================================================
; === Subroutine ===
; Name: eat_dot
; Type: Subroutine
; Category: maze-and-actors
; Summary: Consume the current maze dot, update score and remaining-dot state, and queue the required HUD or stage work.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: RENDER_FLAGS, DOTS_LEFT
; Writes: RENDER_FLAGS, DOTS_LEFT
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
eat_dot
        lbsr    player_cell_offset      ; Convert the player's semantic cell coordinates into a row-major maze offset.
        ldx     #MAZE_STATE             ; Use #MAZE_STATE as the X cursor base.
        leax    d,x                     ; Position X at the D-indexed entry at X for the following access.
        lda     ,x                      ; Test byte or word at X while loading the working value into A.
        bpl     ed_done                 ; Nonnegative result selects ed_done.
        pshs    x                       ; Keep X on the stack across the next operation.
        lbsr    expose_player_background ; Set the request to expose the old player background during composition.
        puls    x                       ; Recover X for the next operation.
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        anda    #$7F                    ; Keep only bits allowed by #$7F.
        sta     ,x                      ; Store the prepared field at the byte or word at X.
        lda     RENDER_FLAGS            ; Fetch primary render intents for the next calculation.
        ora     #RF_DOT                 ; Combine the current bits with #RF_DOT.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        bsr    refresh_enemy_zone_dot   ; Refresh enemy zone dot.
        lbsr    add_dot_score           ; Add ten points per multiplier step to the six-digit packed decimal score.
        dec     DOTS_LEFT               ; Count down remaining flowers in this stage, zero marks completion.
        ifne ADAPTIVE_RENDERING
        jsr     AD_STAGE_CLEAR_EXEC     ; Set stage-clear pending after all dots and bonuses are cleared.
        else
        lbsr    check_stage_clear       ; Latch stage completion after the last dot and the last bonus are consumed.
        endc
ed_done
        rts                             ; Return to the caller.

; Keep the nest compositor's authoritative background synchronized with the
; collectible directly above the den. Its 8x8 cell begins at compact offset
; seven rows plus four bytes inside the 16x32 nest surface.
; === Subroutine ===
; Name: refresh_enemy_zone_dot
; Type: Subroutine
; Category: maze-and-actors
; Summary: Refresh enemy zone dot.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_CELL_X, PLAYER_CELL_Y, DRAW_COUNT
; Writes: DRAW_COUNT
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
refresh_enemy_zone_dot
        lda     PLAYER_CELL_X           ; Fetch player maze column for the next calculation.
        cmpa    #12                     ; Check the working value against #12, retaining it for the selected path.
        bne     red_done                ; Nonzero result from the #12 test takes red_done.
        lda     PLAYER_CELL_Y           ; Fetch player maze row for the next calculation.
        cmpa    #10                     ; Check the working value against #10, retaining it for the selected path.
        bne     red_done                ; Nonzero result from the #10 test takes red_done.
        leax    screen_tiles+(MAZE_CLEAN_TILE*32),pcr ; Locate screen_tiles+(MAZE_CLEAN_TILE*32) without depending on its final assembled address.
        ldu     #ENEMY_ZONE_BG+60       ; Use #ENEMY_ZONE_BG+60 as the U cursor base.
        lda     #8                      ; Prepare #8 for gate redraw loop counter.
        sta     DRAW_COUNT              ; Commit the prepared value to gate redraw loop counter.
red_row
        ldd     ,x++                    ; Fetch X stream, advancing 2 bytes for the next store.
        std     ,u++                    ; Store the prepared field at the U stream, advancing 2 bytes.
        ldd     ,x++                    ; Fetch X stream, advancing 2 bytes for the next store.
        std     ,u++                    ; Store the prepared field at the U stream, advancing 2 bytes.
        leau    4,u                     ; Position U at the U-relative field at 4 for the following access.
        dec     DRAW_COUNT              ; Count down gate redraw loop counter, zero marks completion.
        bne     red_row                 ; Repeat red_row while the counter or cursor has work remaining.
red_done
        rts                             ; Return to the caller.

;==============================================================================
; Framebuffer ownership boundary. Gameplay publishes compact render intents;
; only this phase invokes framebuffer-writing compositors.
;==============================================================================
; === Subroutine ===
; Name: render_frame
; Type: Subroutine
; Category: framebuffer
; Summary: Transfer current render intents to the installed framebuffer compositor.
; Deep dive: framebuffer-publication
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
render_frame
        jsr     $0818                   ; Invoke $0818.
        rts                             ; Return to the caller.

;==============================================================================
; draw_player — save background and mask-blit the selected player frame.
;
; Inputs:
;   Player position, facing, and animation state
;
; Returns:
;   A, B, D, X, Y, U, CC — undefined
;
; Side effects:
;   Writes the selected player save-under and the 16x16 framebuffer rectangle.
;==============================================================================
; === Subroutine ===
; Name: draw_player
; Type: Subroutine
; Category: framebuffer
; Summary: Transfer to the installed bank-3 player sprite painter.
; Deep dive: framebuffer-publication
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_FB and the selected source tile, mask or existing destination pixels as applicable.
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_player
        lbsr    save_player             ; Save player.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        jsr     PLAYER_MODULE_DRAW      ; Invoke PLAYER_MODULE_DRAW.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: player_animation_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance player animation state for one scheduled tick.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PICKUP_TIMER, DEATH_STATE, PLAYER_ANIM_TIMER, PLAYER_ANIM
; Writes: PLAYER_ANIM_TIMER, PLAYER_ANIM
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
player_animation_tick
        lda     PICKUP_TIMER            ; Test score-sprite hold while loading the working value into A.
        bne     pat_done                ; Nonzero result selects pat_done.
        lda     DEATH_STATE             ; Test 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over while loading the working value into A.
        beq     pat_count               ; Zero result selects pat_count.
        cmpa    #3                      ; Check the working value against #3, retaining it for the selected path.
        bne     pat_done                ; Nonzero result from the #3 test takes pat_done.
pat_count
        dec     PLAYER_ANIM_TIMER       ; Count down Vbord countdown to next player frame, zero marks completion.
        bne     pat_done                ; Repeat pat_done while the counter or cursor has work remaining.
        lda     #8                      ; Prepare #8 for Vbord countdown to next player frame.
        sta     PLAYER_ANIM_TIMER       ; Commit the prepared value to Vbord countdown to next player frame.
        inc     PLAYER_ANIM             ; Advance walk animation phase 0,1,2,3, record the new state.
        lda     PLAYER_ANIM             ; Fetch walk animation phase 0,1,2,3 for the next calculation.
        anda    #3                      ; Keep only bits allowed by #3.
        sta     PLAYER_ANIM             ; Commit the prepared value to walk animation phase 0,1,2,3.
pat_done
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: init_enemy
; Type: Subroutine
; Category: maze-and-actors
; Summary: Transfer to the fitted helper for enemy lifecycle initialization.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
init_enemy
        jmp     $A469           ; approved rate reset shim tail-calls enemy init

; === Subroutine ===
; Name: enemy_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance enemy state for one scheduled tick.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current actor coordinates, direction, maze topology, gate state, and collision state
; Returns: A legality result, selected direction, contact result, or updated actor state
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENEMY_DEATH_LATCH
; Writes: ENEMY_DEATH_LATCH
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
enemy_tick
        lbsr    ai_pursuit_tick         ; Advance the live Arcade chase clocks and one bounded slice of the maze flow sweep.
        jsr     ENEMY_MODULE_TICK       ; Invoke ENEMY_MODULE_TICK.
        lda     ENEMY_DEATH_LATCH       ; Fetch 0=alive, 1=reset pending, 2=reset published for the next calculation.
        cmpa    #1                      ; Check the working value against #1, retaining it for the selected path.
        bne     etw_done                ; Nonzero result from the #1 test takes etw_done.
        inca                            ; Advance the byte index or count in A.
        sta     ENEMY_DEATH_LATCH       ; Commit the prepared value to 0=alive, 1=reset pending, 2=reset published.
        lbsr    reset_perimeter_visual  ; Request repaint of the full release circuit from its reset state.
etw_done
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: enemy_release
; Type: Subroutine
; Category: maze-and-actors
; Summary: Dispatch an enemy release request to the installed enemy runtime.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current actor coordinates, direction, maze topology, gate state, and collision state
; Returns: A legality result, selected direction, contact result, or updated actor state
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Authoritative actor records, maze and gate tables, and movement scratch
; Writes: Owned actor state, collision flags, and render intents required by the movement result
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
enemy_release
        jmp     ENEMY_MODULE_RELEASE    ; Transfer control to ENEMY_MODULE_RELEASE.

; === Subroutine ===
; Name: enemy_collect
; Type: Subroutine
; Category: maze-and-actors
; Summary: Dispatch vegetable collection to the installed enemy runtime.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
enemy_collect
        jmp     ENEMY_MODULE_COLLECT    ; Transfer control to ENEMY_MODULE_COLLECT.

; Expand one 16x16 native 2bpp sprite. U selects a 16-byte table mapping
; each two-pixel source nibble to one packed GIME 4bpp destination byte.
; === Subroutine ===
; Name: blit_packed_sprite
; Type: Subroutine
; Category: framebuffer
; Summary: Expand a 16-by-16 native 2-bit sprite and merge visible pixels into packed BACK.
; Deep dive: framebuffer-publication
; Arguments: X = BACK destination, Y = packed native 2bpp source, U = two-pixel palette lookup.
; Returns: None
; Clobbers: A, B, X, Y and CC.
; Reads: OBJ_VALUE, BLIT_WIDTH, BLIT_ROWS and the selected source tile, mask or existing destination pixels as applicable.
; Writes: BLIT_ROWS, BLIT_WIDTH, OBJ_VALUE
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
blit_packed_sprite
        lda     #16                     ; Prepare #16 for transparent-blit row counter.
        sta     BLIT_ROWS               ; Commit the prepared value to transparent-blit row counter.
bps_row
        lda     #4                      ; Prepare #4 for transparent-blit bytes per row.
        sta     BLIT_WIDTH              ; Commit the prepared value to transparent-blit bytes per row.
bps_byte
        lda     ,y+                     ; Fetch Y stream, advancing 1 byte for the next store.
        sta     OBJ_VALUE               ; Commit the prepared value to OBJ_VALUE.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lda     a,u                     ; Fetch A-indexed entry at U for the next calculation.
        bsr     merge_sprite_byte       ; Replace each destination nibble whose expanded source nibble is visible.
        lda     OBJ_VALUE               ; Fetch OBJ_VALUE for the next calculation.
        anda    #$0F                    ; Keep only the low pixel nibble.
        lda     a,u                     ; Fetch A-indexed entry at U for the next calculation.
        bsr     merge_sprite_byte       ; Replace each destination nibble whose expanded source nibble is visible.
        dec     BLIT_WIDTH              ; Count down transparent-blit bytes per row, zero marks completion.
        bne     bps_byte                ; Repeat bps_byte while the counter or cursor has work remaining.
        leax    152,x                   ; Skip the rest of the scanline after eight packed sprite bytes.
        dec     BLIT_ROWS               ; Count down transparent-blit row counter, zero marks completion.
        bne     bps_row                 ; Repeat bps_row while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; Merge packed source A at X, preserving destination nibbles where source=0.
; === Subroutine ===
; Name: merge_sprite_byte
; Type: Subroutine
; Category: maze-and-actors
; Summary: Replace each destination nibble whose expanded source nibble is visible.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A = expanded two-pixel source, X = packed destination.
; Returns: None
; Clobbers: A, B and CC.
; Reads: HUD_BYTE
; Writes: HUD_BYTE
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
merge_sprite_byte
        sta     HUD_BYTE                ; Commit the prepared value to saved packed glyph byte.
        clrb                            ; Start the next calculation or result with B cleared.
        bita    #$F0                    ; Test the selected bits of #$F0 without consuming the working value.
        bne     msb_high                ; Nonzero result from the #$F0 test takes msb_high.
        orb     #$F0                    ; Keep the high pixel nibble and clear the low nibble.
msb_high
        bita    #$0F                    ; Test the selected bits of #$0F without consuming the working value.
        bne     msb_low                 ; Nonzero result from the #$0F test takes msb_low.
        orb     #$0F                    ; Combine the current bits with #$0F.
msb_low
        andb    ,x                      ; Keep only bits allowed by byte or word at X.
        orb     HUD_BYTE                ; Combine the current bits with saved packed glyph byte.
        stb     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        rts                             ; Return to the caller.

; Immutable sprite colour tables live in the existing asset region below.
;==============================================================================
; save_player — save the 16x16 framebuffer rectangle under the player.
;
; Inputs:
;   PLAYER_FB
;
; Returns:
;   D, X, Y, U, CC — undefined
;
; Side effects:
;   Writes 128 bytes at PLAYER_BG_PTR.
;==============================================================================
; @audit {"id":"player-background","kind":"background","symbol":"PLAYER_BG_PTR","owner":"Selected BACK player buffer","extent":"128 bytes per owner, 16 rows x 8 bytes","clean_source":"Actor-free selected BACK pixels after closure restore","capture":["save_player"],"restore":["restore_player","enemy-runtime:restore_player_visible"],"draw":["draw_player"],"validity":["PLAYER_BG_VALID"],"invalidation":["restore_player","enemy-runtime:framebuffer_init_impl"],"publication":["enemy-runtime:framebuffer_capture_back"],"order":"Hydrate selected BACK metadata; restore affected actor closure; capture clean pixels; draw actors; publish metadata. Declaration, not control-flow proof.","overlap":"Closure restoration must remove overlapping actors before capture. A/B owner metadata follows the selected framebuffer, not the actor alone.","verifier":["scripts/verify_enemy_framebuffer.py"],"reference_modules":["resident-runtime","enemy-runtime"]}
; === Subroutine ===
; Name: save_player
; Type: Subroutine
; Category: framebuffer
; Summary: Save player.
; Deep dive: framebuffer-publication
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_FB, PLAYER_BG_PTR, PLAYER_COPY_ROWS and the selected source tile, mask or existing destination pixels as applicable.
; Writes: PLAYER_VISIBLE_ROWS, PLAYER_COPY_ROWS, PLAYER_BG_VALID
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
save_player
        lda     #16                     ; Prepare #16 for selected owner's saved visible player rows.
        sta     PLAYER_VISIBLE_ROWS     ; Commit the prepared value to selected owner's saved visible player rows.
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        ldu     PLAYER_BG_PTR           ; Fetch selected A/B player save-under buffer for the next calculation.
        exg     x,u             ; U = framebuffer source, X = linear save-under
        lda     #16                     ; Prepare #16 for save-under copy loop scratch.
        sta     PLAYER_COPY_ROWS        ; Commit the prepared value to save-under copy loop scratch.
sp_row
        pulu    d,y                        ; Read the first four packed bytes from the framebuffer row.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        sty     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        pulu    d,y                        ; Read the last four packed bytes from the framebuffer row.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        sty     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        leau    152,u                   ; Skip the rest of the scanline after eight packed sprite bytes.
        dec     PLAYER_COPY_ROWS        ; Count down save-under copy loop scratch, zero marks completion.
        bne     sp_row                  ; Repeat sp_row while the counter or cursor has work remaining.
        lda     #1                      ; Prepare #1 for PLAYER_BG_PTR contains restorable pixels.
        sta     PLAYER_BG_VALID         ; Commit the prepared value to PLAYER_BG_PTR contains restorable pixels.
        rts                             ; Return to the caller.

;==============================================================================
; restore_player — restore the saved 16x16 player background.
;
; Inputs:
;   PLAYER_FB, PLAYER_BG_PTR
;
; Returns:
;   D, X, Y, U, CC — undefined
;
; Side effects:
;   Writes the prior 16x16 rectangle to the framebuffer.
;==============================================================================
; === Subroutine ===
; Name: restore_player
; Type: Subroutine
; Category: framebuffer
; Summary: Restore saved player pixels at PLAYER_FB and clear the selected save-under validity.
; Deep dive: framebuffer-publication
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_FB, PLAYER_BG_PTR and sixteen packed rows of save-under data.
; Writes: Eight packed bytes on each of sixteen framebuffer rows, PLAYER_COPY_ROWS and PLAYER_BG_VALID.
; Side effects: Replaces the previous player rectangle with its captured background.
; Invariants: The caller supplies the intended destination via PLAYER_FB and selects the matching owner save-under.
; Other entry points: None
; === End ===
restore_player
        ldx     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        ldu     PLAYER_BG_PTR           ; Fetch selected A/B player save-under buffer for the next calculation.
        lda     #16                     ; Prepare #16 for save-under copy loop scratch.
        sta     PLAYER_COPY_ROWS        ; Commit the prepared value to save-under copy loop scratch.
rp_row
        pulu    d,y                        ; Read the first four packed bytes from the compact save-under row.
        std     ,x                      ; Commit the prepared pixel or record data to the byte or word at X.
        sty     2,x                     ; Commit the prepared pixel or record data to the X-relative field at 2.
        pulu    d,y                        ; Read the last four packed bytes from the compact save-under row.
        std     4,x                     ; Commit the prepared pixel or record data to the X-relative field at 4.
        sty     6,x                     ; Commit the prepared pixel or record data to the X-relative field at 6.
        leax    160,x                   ; Position X at the X-relative field at 160 for the following access.
        dec     PLAYER_COPY_ROWS        ; Count down save-under copy loop scratch, zero marks completion.
        bne     rp_row                  ; Repeat rp_row while the counter or cursor has work remaining.
        clr     PLAYER_BG_VALID         ; Reset PLAYER_BG_PTR contains restorable pixels to its zero state.
        rts                             ; Return to the caller.

;==============================================================================
; draw_screen — render the compiled 40x24 tile map.
;
; Inputs:
;   None
;
; Returns:
;   A, B, X, Y, U, D, CC — undefined
;
; Side effects:
;   Writes 960 8x8 tiles in row-major order to the framebuffer.
;==============================================================================
; === Subroutine ===
; Name: draw_screen
; Type: Subroutine
; Category: maze-and-actors
; Summary: Paint the full authored 40-by-24 screen map from its tile descriptors.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: ENTITY_PTR and the selected source tile, mask or existing destination pixels as applicable.
; Writes: ENTITY_PTR
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
draw_screen
        ldy     #MAZE_STATE             ; Prepare #MAZE_STATE for u16 current entity record pointer.
        sty     ENTITY_PTR              ; Commit the prepared value to u16 current entity record pointer.
        leau    screen_map,pcr          ; Locate screen_map without depending on its final assembled address.
        ldx     #FB_VIRT                ; Use virtual framebuffer base as the X cursor base.
        lda     #SCREEN_HEIGHT          ; Select #SCREEN_HEIGHT for the next operation.
ds_row
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     #SCREEN_WIDTH           ; Select #SCREEN_WIDTH for the next operation.
ds_column
        pshs    a,x                     ; Keep A,X on the stack across the next operation.
        ldb     ,u+                     ; Fetch U stream, advancing 1 byte for the next calculation.
        cmpa    #32                     ; Check the working value against #32, retaining it for the selected path.
        bhi     ds_draw                 ; Above the unsigned bound from the #32 test takes ds_draw.
        cmpa    #8                      ; Check the working value against #8, retaining it for the selected path.
        bls     ds_draw                 ; At or below the unsigned bound from the #8 test takes ds_draw.
        ldy     ENTITY_PTR              ; Fetch u16 current entity record pointer for the next calculation.
        lda     ,y+                     ; Fetch Y stream, advancing 1 byte for the next store.
        sty     ENTITY_PTR              ; Commit the prepared value to u16 current entity record pointer.
        tsta                            ; Check whether A is zero or negative before choosing a path.
        bmi     ds_draw                 ; Negative result selects ds_draw.
        cmpb    #MAZE_DOT_TILE          ; Check the working value against #MAZE_DOT_TILE, retaining it for the selected path.
        bne     ds_draw                 ; Nonzero result from the #MAZE_DOT_TILE test takes ds_draw.
        ldb     #MAZE_CLEAN_TILE        ; Select #MAZE_CLEAN_TILE for the next operation.
ds_draw
        ifne COMPLETE_PROFILE
        jsr gameplay_dispatch           ; Resolve a gameplay ID to a native tile or a glyph-and-pen descriptor.
        else
        clra                            ; Start the next calculation or result with A cleared.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        rola                            ; Rotate A through carry to move a bit across the byte boundary.
        leay    screen_tiles,pcr        ; Locate screen_tiles without depending on its final assembled address.
        leay    d,y                     ; Position Y at the D-indexed entry at Y for the following access.
        lbsr    blit_tile               ; Copy an opaque 8-by-8 packed tile into the current framebuffer.
        endc
        puls    a,x                     ; Recover A,X for the next operation.
        leax    4,x                     ; Position X at the X-relative field at 4 for the following access.
        deca                            ; Count the current item against the loop limit in A.
        bne     ds_column               ; Repeat ds_column while the counter or cursor has work remaining.
        puls    a                       ; Recover A for the next operation.
        leax    1120,x                  ; Position X at the X-relative field at 1120 for the following access.
        deca                            ; Count the current item against the loop limit in A.
        bne     ds_row                  ; Repeat ds_row while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

;==============================================================================
; blit_tile — copy an 8x8 tile to a framebuffer byte address.
;
; Inputs:
;   X — destination framebuffer byte address
;   Y — source glyph data, 32 packed 4bpp bytes
;
; Returns:
;   A, B, D, X, Y, U, CC — undefined
;
; Side effects:
;   Writes 8 rows x 4 bytes; advances 156 bytes after each written row.
;==============================================================================
; === Subroutine ===
; Name: blit_tile
; Type: Subroutine
; Category: framebuffer
; Summary: Copy an opaque 8-by-8 packed tile into the current framebuffer.
; Deep dive: framebuffer-publication
; Arguments: X = framebuffer destination, Y = source of 32 packed bytes.
; Returns: X and Y advance through the destination rows and source.
; Clobbers: A, B, X, Y, U and CC.
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
blit_tile
        ; ldd ,y++ clobbers B, so use a Y-vs-sentinel loop instead of decb.
        ; See wiki/internal/implementation/lessons-learned.html
        ; §"LDD ,Y++ clobbers B".
        pshs    u                       ; Keep U on the stack across the next operation.
        leau    32,y            ; sentinel = end of tile data
        pshs    u                       ; Keep U on the stack across the next operation.
btrow   ldd     ,y++                    ; Fetch Y stream, advancing 2 bytes for the next store.
        std     ,x++                    ; Commit the prepared pixel or record data to the X stream, advancing 2 bytes.
        ldd     ,y++                    ; Fetch Y stream, advancing 2 bytes for the next store.
        std     ,x++                    ; Commit the prepared pixel or record data to the X stream, advancing 2 bytes.
        leax    156,x           ; advance to next FB row, same column
        cmpy    ,s                      ; Check the working value against stacked value at offset 0, retaining it for the selected path.
        blo     btrow                   ; Below the unsigned bound from the stacked value at offset 0 test takes btrow.
        leas    2,s                     ; Discard 2 byte(s) of temporary stack state.
        puls    u,pc                    ; Restore U and return using the stacked address.

;==============================================================================
; blit_transparent — overlay nonzero packed nibbles from a rectangle.
;
; Inputs:
;   A — source row count
;   B — packed bytes per row (4 for tiles, 8 for player frames)
;   X — destination framebuffer byte address
;   Y — packed 4bpp source data; colour 0 is transparent
;
; Returns: A, B, X, Y, CC undefined
; Side effects: blends the requested rectangle into the framebuffer.
;==============================================================================
; === Subroutine ===
; Name: blit_transparent
; Type: Subroutine
; Category: framebuffer
; Summary: Blend packed rows into the current framebuffer using pen zero as transparency.
; Deep dive: framebuffer-publication
; Arguments: A = rows, B = packed bytes per row, X = framebuffer origin, Y = packed source.
; Returns: None
; Clobbers: A, B, X, Y and CC.
; Reads: BLIT_WIDTH, BLIT_ROWS and the selected source tile, mask or existing destination pixels as applicable.
; Writes: BLIT_ROWS, BLIT_WIDTH
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
blit_transparent
        sta     BLIT_ROWS               ; Commit the prepared value to transparent-blit row counter.
        stb     BLIT_WIDTH              ; Commit the prepared value to transparent-blit bytes per row.
btt_row
        lda     BLIT_WIDTH              ; Fetch transparent-blit bytes per row for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
btt_byte
        lda     ,y+                     ; Fetch Y stream, advancing 1 byte for the next calculation.
        clrb                            ; Start the next calculation or result with B cleared.
        bita    #$F0                    ; Test the selected bits of #$F0 without consuming the working value.
        bne     btt_high_opaque         ; Nonzero result from the #$F0 test takes btt_high_opaque.
        orb     #$F0                    ; Keep the high pixel nibble and clear the low nibble.
btt_high_opaque
        bita    #$0F                    ; Test the selected bits of #$0F without consuming the working value.
        bne     btt_low_opaque          ; Nonzero result from the #$0F test takes btt_low_opaque.
        orb     #$0F                    ; Combine the current bits with #$0F.
btt_low_opaque
        andb    ,x                      ; Keep only bits allowed by byte or word at X.
        pshs    b                       ; Keep B on the stack across the next operation.
        ora     ,s+                     ; Combine the current bits with stacked value at offset 0.
        sta     ,x+                     ; Commit the prepared pixel or record data to the X stream, advancing 1 byte.
        dec     ,s                      ; Count down stacked value at offset 0, zero marks completion.
        bne     btt_byte                ; Repeat btt_byte while the counter or cursor has work remaining.
        leas    1,s                     ; Discard 1 byte(s) of temporary stack state.
        lda     BLIT_WIDTH              ; Fetch transparent-blit bytes per row for the next calculation.
        cmpa    #4                      ; Check the working value against #4, retaining it for the selected path.
        beq     btt_tile_row            ; Zero result from the #4 test takes btt_tile_row.
        leax    152,x                   ; Skip the rest of the scanline after eight packed sprite bytes.
        bra     btt_next_row            ; Continue at btt_next_row with the current working state.
btt_tile_row
        leax    156,x                   ; Skip the rest of the 160-byte scanline after four packed bytes.
btt_next_row
        dec     BLIT_ROWS               ; Count down transparent-blit row counter, zero marks completion.
        bne     btt_row                 ; Repeat btt_row while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

;==============================================================================
; irq_handler — Vbord (60 Hz)
;==============================================================================
; === Subroutine ===
; Name: irq_handler
; Type: Subroutine
; Category: framebuffer
; Summary: Service Vbord by delegating the sole framebuffer publication point, then return from interrupt.
; Deep dive: framebuffer-publication
; Arguments: Full IRQ frame on S.
; Returns: Interrupt return restores the interrupted registers.
; Clobbers: None
; Reads: PAUSE_FLAG in complete builds and vertical-border state via the selected IRQ handler.
; Writes: IRQ acknowledgement and publication state through the selected handler.
; Side effects: Dispatches pause or gameplay vertical-border handling before RTI.
; Invariants: The hardware-stacked IRQ context is restored by RTI.
; Other entry points: None
; === End ===
irq_handler
        ifne COMPLETE_PROFILE
        tst     PAUSE_FLAG              ; Check whether PAUSE_FLAG before choosing a path.
        beq     irq_gameplay            ; Zero result from the PAUSE_FLAG test takes irq_gameplay.
        jsr     TP_PAUSE_IRQ            ; Invoke TP_PAUSE_IRQ.
        rti                             ; Resume the interrupted context from the hardware IRQ frame.
irq_gameplay
        endc
        jsr     FB_MODULE_IRQ           ; Call vertical-border publication handler.
        rti                             ; Resume the interrupted context from the hardware IRQ frame.

; Cold enemy lifecycle reset lives in resident space so the frame-critical
; bank-3 module retains room for bounded compositor paths.
; === Subroutine ===
; Name: reset_enemy_state
; Type: Subroutine
; Category: maze-and-actors
; Summary: Reset enemy records, freeze state, and the Arcade chase field for the new life.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: ENEMY_NORMAL_CURSOR, ENEMY_PENDING_TYPE, ENEMY_CACHE_TYPE, ENEMY_ANIM, ENEMY_TIMER, VEG_STATE, ENEMY_DEATH_LATCH, PLAYER_TICK_PENDING, ENEMY_OLD_VALID, ENEMY_CAPTURE_DIRTY, BOX_INDEX, ENEMY_ACTIVE, FREEZE_TIMER, ENEMY_NEST_DIRTY, ENEMY_BG_RING
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
reset_enemy_state
        ifne COMPLETE_PROFILE
        ldx     #TP_RESET_ENEMIES       ; Use #TP_RESET_ENEMIES as the X cursor base.
        bra     tp_call                 ; Continue at tp_call with the current working state.
        else
        clr     ENEMY_NORMAL_CURSOR     ; Reset ENEMY_NORMAL_CURSOR to its zero state.
        lda     #$FF                    ; Prepare #$FF for ENEMY_PENDING_TYPE.
        sta     ENEMY_PENDING_TYPE      ; Commit the prepared value to ENEMY_PENDING_TYPE.
        sta     ENEMY_CACHE_TYPE        ; Commit the prepared value to ENEMY_CACHE_TYPE.
        clr     ENEMY_ANIM              ; Reset first den enemy animation phase to its zero state.
        lda     #8                      ; Prepare #8 for Vbord countdown to next enemy frame.
        sta     ENEMY_TIMER             ; Commit the prepared value to Vbord countdown to next enemy frame.
        bsr     reload_enemy_box_timer  ; Route enemy lifecycle timer reloads through the shared difficulty curve.
        clr     VEG_STATE               ; Reset 0=dormant enemy, 1=vegetable, 2=collected to its zero state.
        clr     ENEMY_DEATH_LATCH       ; Reset 0=alive, 1=reset pending, 2=reset published to its zero state.
        clr     PLAYER_TICK_PENDING     ; Reset queued logical player step to its zero state.
        clr     ENEMY_OLD_VALID         ; Reset saved-background ownership before enemy mutation to its zero state.
        clr     ENEMY_CAPTURE_DIRTY     ; Reset $FF all actors, otherwise per-slot bits to its zero state.
        ldx     #ENEMY_OLD_FB           ; Use #ENEMY_OLD_FB as the X cursor base.
        clra                            ; Start the next calculation or result with A cleared.
        clrb                            ; Prepare zero for clockwise perimeter position, 0..91.
        std     BOX_INDEX               ; Commit the prepared value to clockwise perimeter position, 0..91.
        std     ENEMY_ACTIVE            ; Commit the prepared value to active enemy count, reduced by skull deaths.
        std     FREEZE_TIMER            ; Commit the prepared value to u16 enemy freeze countdown.
        std     ENEMY_NEST_DIRTY        ; Commit the prepared value to ENEMY_NEST_DIRTY.
        std     ,x                      ; Store the prepared field at the byte or word at X.
        std     2,x                     ; Store the prepared field at the X-relative field at 2.
        std     4,x                     ; Store the prepared field at the X-relative field at 4.
        std     6,x                     ; Store the prepared field at the X-relative field at 6.
        std     ENEMY_BG_RING           ; Commit the prepared value to ENEMY_BG_RING.
        std     ENEMY_BG_RING+2         ; Commit the prepared value to ENEMY_BG_RING+2.
        ldx     #ENEMY_TABLE            ; Use #ENEMY_TABLE as the X cursor base.
        ldb     #32                     ; Use 32 as the immediate value for the following calculation.
reset_enemy_clear
        clr     ,x+                     ; Reset X stream, advancing 1 byte to its zero state.
        decb                            ; Count the current item against the loop limit in B.
        bne     reset_enemy_clear       ; Repeat reset_enemy_clear while the counter or cursor has work remaining.
        ldx     #AI_BFS_HEAD            ; Use #AI_BFS_HEAD as the X cursor base.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        std     ,x                      ; Store the prepared field at the byte or word at X.
        ldx     #AI_FLOW_FIELD          ; Use #AI_FLOW_FIELD as the X cursor base.
        ldd     #$FF00+AI_FLOW_NODES    ; Select #$FF00+AI_FLOW_NODES for the next operation.
ai_reset_field
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        decb                            ; Count the current item against the loop limit in B.
        bne     ai_reset_field          ; Repeat ai_reset_field while the counter or cursor has work remaining.
        rts                             ; Return to the caller.
        endc

        ifne COMPLETE_PROFILE
; === Subroutine ===
; Name: skull_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Dispatch an aligned pending drop or safe departure check through the page-$27 controller.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: SKULL_DROP_PENDING, SKULL_SAFE_SLOT, PLAYER_STEP, TURN_SNAP
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
skull_tick
        lda     SKULL_DROP_PENDING      ; Fetch SKULL_DROP_PENDING for the next calculation.
        ora     SKULL_SAFE_SLOT         ; Combine the current bits with SKULL_SAFE_SLOT.
        beq     skull_tick_done         ; Zero result: return with no aligned drop or safe departure work.
        lda     PLAYER_STEP             ; Fetch 2-pixel steps since last cell centre, 0..3 for the next calculation.
        ora     TURN_SNAP               ; Combine the current bits with diagonal late-turn updates remaining, 0..3.
        bne     skull_tick_done         ; Nonzero result: return with no aligned drop or safe departure work.
        ldx     #TP_SKULL_TICK          ; Use #TP_SKULL_TICK as the X cursor base.
        bra     tp_call                 ; Continue at tp_call with the current working state.
; Return with no aligned drop or safe departure work.
skull_tick_done
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: tp_new_session
; Type: Subroutine
; Category: score-and-turns
; Summary: Reset alternating-session ownership for the selected player count.
; Deep dive: scores-turns-and-pause
; Arguments: B = number of players.
; Returns: None
; Clobbers: A, B, X, Y and U.
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
tp_new_session
        ldx     #TP_NEW_SESSION         ; Use #TP_NEW_SESSION as the X cursor base.
        bra     tp_call                 ; Continue at tp_call with the current working state.
; === Subroutine ===
; Name: tp_death
; Type: Subroutine
; Category: score-and-turns
; Summary: Save the active player and schedule the next eligible turn.
; Deep dive: scores-turns-and-pause
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PLAYER_COUNT
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
tp_death
        lda     PLAYER_COUNT            ; Fetch PLAYER_COUNT for the next calculation.
        cmpa    #2                      ; Check the working value against #2, retaining it for the selected path.
        beq     tp_death_banked         ; Zero result from the #2 test takes tp_death_banked.
        clra                            ; Start the next calculation or result with A cleared.
        rts                             ; Return the zero result to the caller.
tp_death_banked
        ldx     #TP_DEATH               ; Use #TP_DEATH as the X cursor base.
        bra     tp_call                 ; Continue at tp_call with the current working state.
; === Subroutine ===
; Name: tp_begin_turn
; Type: Subroutine
; Category: score-and-turns
; Summary: Apply a pending handoff while preserving the framebuffer mapping.
; Deep dive: scores-turns-and-pause
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
tp_begin_turn
        ldx     #TP_BEGIN_TURN          ; Use #TP_BEGIN_TURN as the X cursor base.
        bra     tp_call                 ; Continue at tp_call with the current working state.
; === Subroutine ===
; Name: tp_name_next
; Type: Subroutine
; Category: score-and-turns
; Summary: Load the next finished player's ranking candidate.
; Deep dive: scores-turns-and-pause
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
tp_name_next
        ldx     #TP_NAME_NEXT           ; Use #TP_NAME_NEXT as the X cursor base.
        bra     tp_call                 ; Continue at tp_call with the current working state.
; === Subroutine ===
; Name: tp_after_over
; Type: Subroutine
; Category: score-and-turns
; Summary: Schedule the survivor after credits dwell on Game Over.
; Deep dive: scores-turns-and-pause
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
tp_after_over
        ldx     #TP_AFTER_OVER          ; Use #TP_AFTER_OVER as the X cursor base.
        bra     tp_call                 ; Continue at tp_call with the current working state.
; === Subroutine ===
; Name: menu_repeat
; Type: Subroutine
; Category: input
; Summary: Call the relocated page-$27 directional repeat controller while preserving PAR4.
; Deep dive: screen-flow-and-intermissions
; Arguments: PIA input state, prior sampled state, and axis or key selection
; Returns: Normalized input state, edge bits, or axis sample
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PIA registers and prior input samples
; Writes: Owned input state and temporary PIA scan selection
; Side effects: Temporarily drives keyboard or joystick scan hardware
; Invariants: PIA control and drive state are restored to the runtime convention before return
; Other entry points: None
; === End ===
menu_repeat
        ldx     #TP_MENU_REPEAT         ; Use #TP_MENU_REPEAT as the X cursor base.
        bra     tp_call                 ; Continue at tp_call with the current working state.

; === Subroutine ===
; Name: tp_hud_scores
; Type: Subroutine
; Category: score-and-turns
; Summary: Draw player score fields through the banked painter while preserving PAR4.
; Deep dive: scores-turns-and-pause
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
tp_hud_scores
        ldx     #TP_HUD_SCORES          ; Use #TP_HUD_SCORES as the X cursor base.
; === Subroutine ===
; Name: tp_call
; Type: Subroutine
; Category: score-and-turns
; Summary: Map page $27 for one controller callback and restore caller PAR4 and condition codes.
; Deep dive: scores-turns-and-pause
; Arguments: X = page-$27 callback address. Callback-specific values in remaining registers.
; Returns: Callback result registers except B, which is used to restore PAR4.
; Clobbers: Callback may clobber A, X, Y and U. B is overwritten. CC and PAR4 are restored.
; Reads: PAR4 and the callback selected by X.
; Writes: Temporary PAR4 mapping and callback-owned state.
; Side effects: Mask IRQ while page $27 occupies PAR4, leaving FIRQ available.
; Invariants: Restore the saved PAR4 and CC after the callback.
; Other entry points: None
; === End ===
tp_call
        ; Vbord may remap BACK. Sampled audio FIRQ uses only unbanked state
        ; and I/O, so keep it available during snapshot and HUD work.
        pshs    cc                      ; Keep CC on the stack across the next operation.
        orcc    #$10                    ; Set IRQ mask.
        lda     PAR_EXEC+4              ; Fetch PAR4 bank at $8000-$9FFF for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     #$27                    ; Prepare #$27 for PAR4 bank at $8000-$9FFF.
        sta     PAR_EXEC+4              ; Program PAR4 bank at $8000-$9FFF from the prepared value.
        jsr     ,x                      ; Invoke the callback at X under the current bank mapping.
        puls    b                       ; Recover B for the next operation.
        stb     PAR_EXEC+4              ; Program PAR4 bank at $8000-$9FFF from the prepared value.
        puls    cc,pc                   ; Restore CC and return using the stacked address.
; A is nonzero after a complete stage redraw. BACK is actor-free.
; === Subroutine ===
; Name: skull_render_back
; Type: Subroutine
; Category: maze-and-actors
; Summary: Apply pending skull overlays and inventory changes to the selected actor-free BACK surface.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; Returns: Updated destination pixels and any owner-local history required by later restoration
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: FB_BACK_ID, ENTITY_PTR, OBJ_CACHE_BASE, ENTITY_X, SKULLS_LEFT and the selected source tile, mask or existing destination pixels as applicable.
; Writes: ENTITY_PTR, OBJ_CACHE_BASE, ENTITY_X, GATE_END_X, GATE_START_X, HUD_COLOR
; Side effects: Changes a non-visible composition surface or its metadata
; Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; Other entry points: None
; === End ===
skull_render_back
        ldu     #FB_META_A+FBM_SKULL_PENDING ; Use #FB_META_A+FBM_SKULL_PENDING as the U cursor base.
        tst     FB_BACK_ID              ; Check whether composition framebuffer owner before choosing a path.
        beq     skull_render_owner      ; Zero result: resolve the selected ledger after the owner offset.
        leau    $100,u                  ; Position U at the U-relative field at $100 for the following access.
; Resolve the selected ledger after the owner offset.
skull_render_owner
        tsta                            ; Check whether A is zero or negative before choosing a path.
        beq     skull_render_pending    ; Zero result: read pending skull slots on the selected ledger.
        clr     ,u                      ; Reset byte or word at U to its zero state.
        clr     1,u                     ; Reset U-relative field at 1 to its zero state.
; Read pending skull slots on the selected ledger.
skull_render_pending
        lda     ,u                      ; Test byte or word at U while loading the working value into A.
        beq     skull_render_hud        ; Zero result: reconcile inventory pixels with the selected owner count.
        pshs    a,u                     ; Keep A,U on the stack across the next operation.
        clr     ,u                      ; Reset byte or word at U to its zero state.
        ldx     #ENTITY_TABLE           ; Prepare #ENTITY_TABLE for u16 current entity record pointer.
        stx     ENTITY_PTR              ; Commit the prepared value to u16 current entity record pointer.
        ldd     #ENTITY_GATE_CACHE      ; Prepare #ENTITY_GATE_CACHE for u16 beginning of this entity's 128-byte record.
; Project one pending skull slot in index order.
skull_render_slot
        std     OBJ_CACHE_BASE          ; Commit the prepared value to u16 beginning of this entity's 128-byte record.
        lsr     ,s                      ; Shift stacked value at offset 0 toward the low bits and expose its outgoing bit in carry.
        bcc     skull_render_next       ; Carry clear: advance the pending-slot walk.
        ldx     ENTITY_PTR              ; Fetch u16 current entity record pointer for the next calculation.
        lda     2,x                     ; Test X-relative field at 2 while loading the working value into A.
        beq     skull_render_next       ; Zero result: advance the pending-slot walk.
        ldu     OBJ_CACHE_BASE          ; Fetch u16 beginning of this entity's 128-byte record for the next calculation.
        tst     ,u                      ; Check whether byte or word at U before choosing a path.
        beq     skull_render_build      ; Zero result: build the shared sparse cache on the first owner paint.
        ldd     ,x                      ; Fetch byte or word at X for the next store.
        std     ENTITY_X                ; Commit the prepared value to entity/draw scratch.
        lbsr    entity_framebuffer      ; Resolve the current entity coordinate to its native framebuffer origin.
        lbsr    replay_gate_entity_overlay ; Apply a cached entity's complete mask/value operations to BACK.
        bra     skull_render_overlap    ; Continue: mark intersecting roaming enemies for background recapture.
; Build the shared sparse cache on the first owner paint.
skull_render_build
        lbsr    draw_entity_record      ; Load an entity record into draw scratch and draw its native mask.
; Mark intersecting roaming enemies for background recapture.
skull_render_overlap
        ldd     ENTITY_X                ; Fetch entity/draw scratch for the next store.
        std     GATE_END_X              ; Commit the prepared value to GATE_END_X.
        subd    #$0101                  ; Subtract #$0101 in the working value.
        std     GATE_START_X            ; Commit the prepared value to gate/entity redraw union, inclusive.
        lbsr    mark_gate_enemy_overlap ; Mark roaming enemy captures whose destinations intersect the current gate mutation.
; Advance the pending-slot walk.
skull_render_next
        ldx     ENTITY_PTR              ; Fetch u16 current entity record pointer for the next calculation.
        leax    4,x                     ; Position X at the X-relative field at 4 for the following access.
        stx     ENTITY_PTR              ; Commit the prepared value to u16 current entity record pointer.
        ldd     OBJ_CACHE_BASE          ; Fetch u16 beginning of this entity's 128-byte record for the next calculation.
        addd    #128                    ; Accumulate #128 in the working value.
        tst     ,s                      ; Check whether stacked value at offset 0 before choosing a path.
        bne     skull_render_slot       ; Nonzero result: project one pending skull slot in index order.
        puls    a,u                     ; Recover A,U for the next operation.
; Reconcile inventory pixels with the selected owner count.
skull_render_hud
        ldb     1,u                     ; Fetch U-relative field at 1 for the next calculation.
        cmpb    SKULLS_LEFT             ; Check the working value against SKULLS_LEFT, retaining it for the selected path.
        beq     skull_render_done       ; Zero result: return with the selected skull inventory current.
        lda     #6                      ; Prepare #6 for glyph palette pen.
        sta     HUD_COLOR               ; Commit the prepared value to glyph palette pen.
        blo     skull_hud_add           ; Below the unsigned bound: add one icon after full stage composition.
        decb                            ; Count the current item against the loop limit in B.
        stb     1,u                     ; Store the prepared field at the U-relative field at 1.
        lda     #SKULL_HUD_BLANK        ; Select #SKULL_HUD_BLANK for the next operation.
        bra     skull_hud_glyph         ; Continue: draw the selected skull or blank glyph at the adjusted HUD column.
; Add one icon after full stage composition.
skull_hud_add
        inc     1,u                     ; Advance U-relative field at 1, record the new state.
        lda     #SKULL_HUD_GLYPH        ; Select #SKULL_HUD_GLYPH for the next operation.
; Draw the selected skull or blank glyph at the adjusted HUD column.
skull_hud_glyph
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        ldx     #$9384                  ; Use #$9384 as the X cursor base.
        abx                             ; Advance X by the unsigned byte offset in B.
        lbsr    shared_mask             ; Expand an 8-by-8 compact glyph into packed 4-bit pixels through the selected colour table.
        bra     skull_render_hud        ; Continue: reconcile inventory pixels with the selected owner count.
; Return with the selected skull inventory current.
skull_render_done
        rts                             ; Return to the caller.
        include "ladybug_skull_glyph.inc"

        endc

; === Subroutine ===
; Name: reload_enemy_box_timer
; Type: Subroutine
; Category: maze-and-actors
; Summary: Route enemy lifecycle timer reloads through the shared difficulty curve.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
reload_enemy_box_timer
        lbra    reload_box_timer        ; Continue at reload_box_timer with the current working state.

; Bank-3 chooser entry. The caller retains X and the ENEMY_WORK countdown.
; Return C set with ENEMY_CANDIDATE ready for the caller's live legality test.
; === Subroutine ===
; Name: ai_chase_candidate
; Type: Subroutine
; Category: maze-and-actors
; Summary: Prepare a non-reversing Arcade flow direction for the bank-3 chooser's live legality check.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X = active enemy record. Page $34 is mapped.
; Returns: Carry set with ENEMY_CANDIDATE ready for live legality testing.
; Clobbers: A, B, Y and CC. X and ENEMY_WORK are retained.
; Reads: MENU_DIFFICULTY, PRES_MODE, ENEMY_WORK, ENEMY_REVERSE
; Writes: ENEMY_PTR, ENEMY_REVERSE, ENEMY_CANDIDATE
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
ai_chase_candidate
        stx     ENEMY_PTR               ; Commit the prepared value to u16 banked enemy record pointer.
        lda     7,x                     ; Fetch X-relative field at 7 for the next calculation.
        eora    #2                      ; Toggle bits selected by #2.
        sta     ENEMY_REVERSE           ; Commit the prepared value to banked enemy forbidden first choice.
        tst     MENU_DIFFICULTY         ; Check whether MENU_DIFFICULTY before choosing a path.
        bne     ai_no_chase             ; Nonzero result from the MENU_DIFFICULTY test takes ai_no_chase.
        lda     PRES_MODE               ; Fetch presentation dispatcher mode for the next calculation.
        cmpa    #MODE_DEMO              ; Check the working value against Demo mode, retaining it for the selected path.
        beq     ai_no_chase             ; Zero result from the Demo mode test takes ai_no_chase.
        ldy     #AI_CHASE_TIMER         ; Use #AI_CHASE_TIMER as the Y cursor base.
        ldb     #4                      ; Use 4 as the immediate comparison or update value.
        subb    ENEMY_WORK              ; Subtract banked enemy loop scratch in the working value.
        tst     b,y                     ; Check whether B-indexed entry at Y before choosing a path.
        beq     ai_no_chase             ; Zero result from the B-indexed entry at Y test takes ai_no_chase.
        ldd     4,x                     ; Fetch X-relative field at 4 for the next calculation.
        bita    #1                      ; Test the selected bits of #1 without consuming the working value.
        bne     ai_no_chase             ; Nonzero result from the #1 test takes ai_no_chase.
        bitb    #1                      ; Test the selected bits of #1 without consuming the working value.
        bne     ai_no_chase             ; Nonzero result from the #1 test takes ai_no_chase.
        cmpa    #2                      ; Check the working value against #2, retaining it for the selected path.
        blo     ai_no_chase             ; Below the unsigned bound from the #2 test takes ai_no_chase.
        cmpa    #22                     ; Check the working value against #22, retaining it for the selected path.
        bhi     ai_no_chase             ; Above the unsigned bound from the #22 test takes ai_no_chase.
        cmpb    #2                      ; Check the working value against #2, retaining it for the selected path.
        blo     ai_no_chase             ; Below the unsigned bound from the #2 test takes ai_no_chase.
        cmpb    #22                     ; Check the working value against #22, retaining it for the selected path.
        bhi     ai_no_chase             ; Above the unsigned bound from the #22 test takes ai_no_chase.
        bsr     ai_cell_index           ; Convert even maze coordinates to the row-major pursuit flow index.
        ldy     #AI_FLOW_FIELD          ; Use #AI_FLOW_FIELD as the Y cursor base.
        lda     b,y                     ; Fetch B-indexed entry at Y for the next calculation.
        anda    #$0F                    ; Keep only the low pixel nibble.
        cmpa    #3                      ; Check the working value against #3, retaining it for the selected path.
        bhi     ai_no_chase             ; Above the unsigned bound from the #3 test takes ai_no_chase.
        cmpa    ENEMY_REVERSE           ; Check the working value against banked enemy forbidden first choice, retaining it for the selected path.
        beq     ai_no_chase             ; Zero result from the banked enemy forbidden first choice test takes ai_no_chase.
        sta     ENEMY_CANDIDATE         ; Commit the prepared value to banked enemy direction probe.
        orcc    #1                      ; Set selected condition-code bits.
        rts                             ; Return with carry set.
ai_no_chase
        andcc   #$FE                    ; Clear carry.
        rts                             ; Return with carry clear.

; D = even X,Y (2..22). B = row-major flow index.
; === Subroutine ===
; Name: ai_cell_index
; Type: Subroutine
; Category: maze-and-actors
; Summary: Convert even maze coordinates to the row-major pursuit flow index.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: D = even X and Y, each 2..22.
; Returns: B = row-major index in the 11-by-11 chase field.
; Clobbers: A, B and CC.
; Reads: Authoritative actor records, maze and gate tables, and movement scratch
; Writes: Owned actor state, collision flags, and render intents required by the movement result
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
ai_cell_index
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        deca                            ; Count the current item against the loop limit in A.
        pshs    a                       ; Keep A on the stack across the next operation.
        lsrb                            ; Shift B toward the low bits and expose its outgoing bit in carry.
        decb                            ; Count the current item against the loop limit in B.
        tfr     b,a                     ; Carry the working value in B forward in A.
        ldb     #11                     ; Select the 11-byte or coordinate scale for the product.
        mul                             ; Scale the index in A by 11 to obtain a word-sized offset in D.
        addb    ,s+                     ; Accumulate stacked value at offset 0 in the working value.
        rts                             ; Return to the caller.

; Both gameplay schedulers call through enemy_tick with page $34 mapped.
; === Subroutine ===
; Name: ai_pursuit_tick
; Type: Subroutine
; Category: maze-and-actors
; Summary: Advance the live Arcade chase clocks and one bounded slice of the maze flow sweep.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PRES_MODE, MENU_DIFFICULTY, DEATH_STATE, PICKUP_TIMER, FREEZE_TIMER, AI_SEC_TICK, AI_RR_INDEX, STAGE, AI_BFS_HEAD, AI_BFS_TAIL, PLAYER_CELL_X, PLAYER_CELL_Y
; Writes: AI_SEC_TICK, AI_RR_INDEX, AI_BFS_QUEUE, AI_BFS_HEAD, AI_BFS_TAIL
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
ai_pursuit_tick
        lda     PRES_MODE       ; zero is credited gameplay
        ora     MENU_DIFFICULTY         ; Combine the current bits with MENU_DIFFICULTY.
        ora     DEATH_STATE             ; Combine the current bits with 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        ora     PICKUP_TIMER            ; Combine the current bits with score-sprite hold.
        ora     FREEZE_TIMER            ; Combine the current bits with u16 enemy freeze countdown.
        ora     FREEZE_TIMER+1          ; Combine the current bits with FREEZE_TIMER+1.
        beq     ai_clock                ; Zero result selects ai_clock.
        rts                             ; Return to the caller.
ai_clock
        inc     AI_SEC_TICK             ; Advance pursuit subsecond countdown, record the new state.
        lda     AI_SEC_TICK             ; Fetch pursuit subsecond countdown for the next calculation.
        cmpa    #60                     ; Check the working value against #60, retaining it for the selected path.
        blo     ai_bfs_tick             ; Below the unsigned bound from the #60 test takes ai_bfs_tick.
        clr     AI_SEC_TICK             ; Reset pursuit subsecond countdown to its zero state.
        ldx     #AI_CHASE_TIMER         ; Use #AI_CHASE_TIMER as the X cursor base.
ai_chase_count
        tst     ,x                      ; Check whether byte or word at X before choosing a path.
        beq     ai_chase_next           ; Zero result from the byte or word at X test takes ai_chase_next.
        dec     ,x                      ; Count down byte or word at X, zero marks completion.
ai_chase_next
        leax    1,x                     ; Position X at the X-relative field at 1 for the following access.
        cmpx    #AI_CHASE_TIMER+4       ; Check the working value against #AI_CHASE_TIMER+4, retaining it for the selected path.
        blo     ai_chase_count          ; Below the unsigned bound from the #AI_CHASE_TIMER+4 test takes ai_chase_count.
        ldb     AI_RR_INDEX             ; Fetch AI_RR_INDEX for the next calculation.
        leax    b,x                     ; Position X at the B-indexed entry at X for the following access.
        leax    -4,x                    ; Position X at the X-relative field at -4 for the following access.
        lda     AI_RR_INDEX             ; Fetch AI_RR_INDEX for the next calculation.
        inca                            ; Advance the byte index or count in A.
        anda    #3                      ; Keep only bits allowed by #3.
        sta     AI_RR_INDEX             ; Commit the prepared value to AI_RR_INDEX.
        tst     ,x                      ; Check whether byte or word at X before choosing a path.
        bne     ai_bfs_tick             ; Nonzero result from the byte or word at X test takes ai_bfs_tick.
        aslb                            ; Shift B toward the high bits for scaling or carry propagation.
        aslb                            ; Shift B toward the high bits for scaling or carry propagation.
        aslb                            ; Shift B toward the high bits for scaling or carry propagation.
        ldy     #ENEMY_TABLE            ; Use #ENEMY_TABLE as the Y cursor base.
        leay    b,y                     ; Position Y at the B-indexed entry at Y for the following access.
        tst     ,y                      ; Check whether byte or word at Y before choosing a path.
        beq     ai_bfs_tick             ; Zero result from the byte or word at Y test takes ai_bfs_tick.
        ldd     4,y                     ; Fetch Y-relative field at 4 for the next calculation.
        cmpd    #$0C0B                  ; Check the working value against #$0C0B, retaining it for the selected path.
        beq     ai_bfs_tick             ; Zero result from the #$0C0B test takes ai_bfs_tick.
        cmpd    #$0C0C                  ; Check the working value against #$0C0C, retaining it for the selected path.
        beq     ai_bfs_tick             ; Zero result from the #$0C0C test takes ai_bfs_tick.
        lda     STAGE                   ; Fetch current stage, 1..255 for the next calculation.
        deca                            ; Count the current item against the loop limit in A.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        adda    #3                      ; Accumulate #3 in the working value.
        cmpa    #10                     ; Check the working value against #10, retaining it for the selected path.
        bls     ai_chase_store          ; At or below the unsigned bound from the #10 test takes ai_chase_store.
        lda     #10                     ; Prepare #10 for byte or word at X.
ai_chase_store
        sta     ,x                      ; Store the prepared field at the byte or word at X.
; Pursuit has a fixed per-tick budget. Build the high-nibble work field over several ticks while the low-nibble field remains available.
ai_bfs_tick
        lda     AI_BFS_HEAD             ; Fetch pursuit queue read cursor for the next calculation.
        cmpa    AI_BFS_TAIL             ; Check the working value against pursuit queue write cursor, retaining it for the selected path.
        bne     ai_expand               ; Nonzero result from the pursuit queue write cursor test takes ai_expand.

        ; Clear only the working nibble. Ties round toward the top/left.
        ldx     #AI_FLOW_FIELD          ; Use #AI_FLOW_FIELD as the X cursor base.
ai_clear_work
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        ora     #$F0                    ; Keep the high pixel nibble and clear the low nibble.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        cmpx    #AI_FLOW_FIELD+AI_FLOW_NODES ; Check the working value against #AI_FLOW_FIELD+AI_FLOW_NODES, retaining it for the selected path.
        blo     ai_clear_work           ; Below the unsigned bound from the #AI_FLOW_FIELD+AI_FLOW_NODES test takes ai_clear_work.
        lda     PLAYER_CELL_X           ; Fetch player maze column for the next calculation.
        bsr     ai_seed_coordinate      ; Round one player coordinate down to an even intersection and clamp it to the pursuit grid.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     PLAYER_CELL_Y           ; Fetch player maze row for the next calculation.
        bsr     ai_seed_coordinate      ; Round one player coordinate down to an even intersection and clamp it to the pursuit grid.
        tfr     a,b                     ; Carry the working value in A forward in B.
        puls    a                       ; Recover A for the next operation.
        cmpd    #$0C0C           ; never seed in the enclosed den
        bne     ai_seed                 ; Nonzero result from the #$0C0C test takes ai_seed.
        ldb     #10                     ; Use 10 as the immediate value for the following calculation.
; Seed the sweep from the player's snapped intersection. The published nibble remains available until the work field is complete.
ai_seed
        lbsr    ai_cell_index           ; Convert even maze coordinates to the row-major pursuit flow index.
        ldx     #AI_FLOW_FIELD          ; Use #AI_FLOW_FIELD as the X cursor base.
        lda     b,x                     ; Fetch B-indexed entry at X for the next calculation.
        anda    #$0F                    ; Keep only the low pixel nibble.
        ora     #$80             ; visited seed, no direction
        sta     b,x                     ; Store the prepared field at the B-indexed entry at X.
        stb     AI_BFS_QUEUE            ; Commit the prepared value to AI_BFS_QUEUE.
        clr     AI_BFS_HEAD             ; Reset pursuit queue read cursor to its zero state.
        lda     #1                      ; Prepare #1 for pursuit queue write cursor.
        sta     AI_BFS_TAIL             ; Commit the prepared value to pursuit queue write cursor.
        bra     ai_expand               ; Continue at ai_expand with the current working state.
; === Subroutine ===
; Name: ai_seed_coordinate
; Type: Subroutine
; Category: maze-and-actors
; Summary: Round one player coordinate down to an even intersection and clamp it to the pursuit grid.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A = one player coordinate.
; Returns: A = rounded-down even intersection coordinate clamped to 2..22.
; Clobbers: A and CC.
; Reads: AI_BFS_HEAD, AI_BFS_TAIL
; Writes: AI_BFS_HEAD, AI_BFS_TAIL
; Side effects: May change authoritative gameplay state and queue later composition
; Invariants: Movement remains on legal semantic cells and does not write framebuffer pixels directly
; Other entry points: None
; === End ===
ai_seed_coordinate
        anda    #$FE                    ; Keep only bits allowed by #$FE.
        cmpa    #2                      ; Check the working value against #2, retaining it for the selected path.
        bhs     ai_seed_high            ; At or above the unsigned bound from the #2 test takes ai_seed_high.
        lda     #2                      ; Use 2 as the immediate comparison or update value.
ai_seed_high
        cmpa    #22                     ; Check the working value against #22, retaining it for the selected path.
        bls     ai_seed_done            ; At or below the unsigned bound from the #22 test takes ai_seed_done.
        lda     #22                     ; Use 22 as the immediate value for the following calculation.
ai_seed_done
        rts                             ; Return to the caller.

ai_expand
        lda     #AI_NODES_PER_TICK      ; Select #AI_NODES_PER_TICK for the next operation.
        pshs    a                       ; Keep A on the stack across the next operation.
ai_node
        ldx     #AI_BFS_QUEUE           ; Use #AI_BFS_QUEUE as the X cursor base.
        lda     AI_BFS_HEAD             ; Fetch pursuit queue read cursor for the next calculation.
        ldb     a,x                     ; Fetch A-indexed entry at X for the next calculation.
        inca                            ; Advance the byte index or count in A.
        cmpa    #AI_QUEUE_CAP           ; Check the working value against #AI_QUEUE_CAP, retaining it for the selected path.
        blo     ai_head_ready           ; Below the unsigned bound from the #AI_QUEUE_CAP test takes ai_head_ready.
        clra                            ; Prepare zero for pursuit queue read cursor.
ai_head_ready
        sta     AI_BFS_HEAD             ; Commit the prepared value to pursuit queue read cursor.
        ldx     #AI_FLOW_FIELD          ; Use #AI_FLOW_FIELD as the X cursor base.
        leax    b,x                     ; Position X at the B-indexed entry at X for the following access.
        lda     #1                      ; Use 1 as the immediate comparison or update value.
ai_divide_row
        subb    #11                     ; Subtract #11 in the working value.
        blo     ai_node_offset          ; Below the unsigned bound selects ai_node_offset.
        inca                            ; Advance the byte index or count in A.
        bra     ai_divide_row           ; Continue at ai_divide_row with the current working state.
ai_node_offset
        addb    #12             ; column + 1 after the final borrow
        aslb                            ; Shift B toward the high bits for scaling or carry propagation.
        pshs    b                       ; Keep B on the stack across the next operation.
        ldb     #48             ; 2 cell rows, 24 cells each
        mul                             ; Scale the index in A by 48 to obtain a word-sized offset in D.
        addb    ,s+                     ; Accumulate stacked value at offset 0 in the working value.
        adca    #0                      ; Accumulate #0 in the working value including carry or borrow.
        ldy     #maze_nav               ; Use maze_nav address as the Y cursor base.
        leay    d,y                     ; Position Y at the D-indexed entry at Y for the following access.
        leau    ai_edges,pcr            ; Locate ai_edges without depending on its final assembled address.
ai_edge
        ; Even nodes are ungated. Each midpoint is a straight corridor,
        ; turnstile endpoint, den entrance, or blocked.
        ldd     ,u                      ; Fetch byte or word at U for the next calculation.
        lda     d,y                     ; Fetch D-indexed entry at Y for the next calculation.
        bita    #$20            ; the den entrance is never an edge
        bne     ai_edge_next            ; Nonzero result from the #$20 test takes ai_edge_next.
        bita    3,u                     ; Test the selected bits of U-relative field at 3 without consuming the working value.
        beq     ai_edge_next            ; Zero result from the U-relative field at 3 test takes ai_edge_next.
        ldb     2,u                     ; Fetch U-relative field at 2 for the next calculation.
        lda     b,x                     ; Fetch B-indexed entry at X for the next calculation.
        cmpa    #$F0                    ; Check the working value against #$F0, retaining it for the selected path.
        blo     ai_edge_next            ; Below the unsigned bound from the #$F0 test takes ai_edge_next.
        ; The alternate gate endpoint can lack the navigation gate bit.
        ; The owner table covers both orientations, as in enemy movement.
        ldd     ,u                      ; Fetch byte or word at U for the next calculation.
        addd    #maze_gate_owner-maze_nav ; Accumulate #maze_gate_owner-maze_nav in the working value.
        lda     d,y                     ; Test D-indexed entry at Y while loading the working value into A.
        beq     ai_edge_open            ; Zero result selects ai_edge_open.
        deca                            ; Count the current item against the loop limit in A.
        pshs    x                       ; Keep X on the stack across the next operation.
        ldx     #GATE_STATE             ; Use #GATE_STATE as the X cursor base.
        lda     a,x                     ; Fetch A-indexed entry at X for the next calculation.
        puls    x                       ; Recover X for the next operation.
        eora    4,u                     ; Toggle bits selected by U-relative field at 4.
        bita    #1                      ; Test the selected bits of #1 without consuming the working value.
        bne     ai_edge_next            ; Nonzero result from the #1 test takes ai_edge_next.
ai_edge_open
        ldb     2,u                     ; Fetch U-relative field at 2 for the next calculation.
        lda     AI_BFS_TAIL             ; Fetch pursuit queue write cursor for the next calculation.
        inca                            ; Advance the byte index or count in A.
        cmpa    #AI_QUEUE_CAP           ; Check the working value against #AI_QUEUE_CAP, retaining it for the selected path.
        blo     ai_tail_ready           ; Below the unsigned bound from the #AI_QUEUE_CAP test takes ai_tail_ready.
        clra                            ; Start the next calculation or result with A cleared.
ai_tail_ready
        cmpa    AI_BFS_HEAD     ; reserve one empty slot
        beq     ai_overflow             ; Zero result from the pursuit queue read cursor test takes ai_overflow.
        pshs    a,y                     ; Keep A,Y on the stack across the next operation.
        lda     b,x                     ; Fetch B-indexed entry at X for the next calculation.
        anda    #$0F                    ; Keep only the low pixel nibble.
        ora     5,u             ; reverse edge into the working nibble
        sta     b,x                     ; Store the prepared field at the B-indexed entry at X.
        tfr     x,d                     ; Carry the working value in X forward in D.
        addb    2,u                     ; Accumulate U-relative field at 2 in the working value.
        subb    #AI_FLOW_FIELD&$FF ; all flow bytes share one page
        ldy     #AI_BFS_QUEUE           ; Use #AI_BFS_QUEUE as the Y cursor base.
        lda     AI_BFS_TAIL             ; Fetch pursuit queue write cursor for the next store.
        stb     a,y                     ; Store the prepared field at the A-indexed entry at Y.
        puls    a,y                     ; Recover A,Y for the next operation.
        sta     AI_BFS_TAIL             ; Commit the prepared value to pursuit queue write cursor.
ai_edge_next
        leau    6,u                     ; Position U at the U-relative field at 6 for the following access.
        cmpu    #ai_edges_end           ; Check the working value against ai_edges_end address, retaining it for the selected path.
        blo     ai_edge                 ; Below the unsigned bound from the ai_edges_end address test takes ai_edge.
        lda     AI_BFS_HEAD             ; Fetch pursuit queue read cursor for the next calculation.
        cmpa    AI_BFS_TAIL             ; Check the working value against pursuit queue write cursor, retaining it for the selected path.
        beq     ai_publish              ; Zero result from the pursuit queue write cursor test takes ai_publish.
        dec     ,s                      ; Count down stacked value at offset 0, zero marks completion.
        lbne    ai_node                 ; Repeat ai_node while the counter or cursor has work remaining.
        bra     ai_slice_done           ; Continue at ai_slice_done with the current working state.
ai_overflow
        ; Keep the last complete field and seed again on the next tick.
        sta     AI_BFS_TAIL             ; Commit the prepared value to pursuit queue write cursor.
        bra     ai_slice_done           ; Continue at ai_slice_done with the current working state.
; Only a completed sweep transfers work nibbles into the published chase field.
ai_publish
        ldx     #AI_FLOW_FIELD          ; Use #AI_FLOW_FIELD as the X cursor base.
ai_publish_cell
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        lsra                            ; Shift A toward the low bits and expose its outgoing bit in carry.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        cmpx    #AI_FLOW_FIELD+AI_FLOW_NODES ; Check the working value against #AI_FLOW_FIELD+AI_FLOW_NODES, retaining it for the selected path.
        blo     ai_publish_cell         ; Below the unsigned bound from the #AI_FLOW_FIELD+AI_FLOW_NODES test takes ai_publish_cell.
ai_slice_done
        leas    1,s                     ; Discard 1 byte(s) of temporary stack state.
        rts                             ; Return to the caller.

; === Table ===
; Name: ai_edges
; Type: Table
; Category: maze-and-actors
; Summary: Cardinal midpoint offsets, neighbour deltas, gate parity and reverse direction.
; Deep dive: maze-gates-and-enemy-motion
; Reads: ai_pursuit_tick
; Writes: None
; Side effects: None
; Invariants: Cardinal midpoint offsets, neighbour deltas, gate parity and reverse direction.
; === End ===
ai_edges
        ; Midpoint offset, node delta, nav bit, open parity, reverse nibble.
        fdb     -24
        fcb     -11,$01,1,$20
        fdb     1
        fcb     1,$02,0,$30
        fdb     24
        fcb     11,$04,1,$00
        fdb     -1
        fcb     -1,$08,0,$10
; Exclusive cardinal pursuit record limit for the bounded neighbor scan.
ai_edges_end

;==============================================================================
; Data tables (read directly from cartridge ROM)
;==============================================================================

;-- PAR values for executive set (PAR0..PAR7) ---------------------------------
; === Table ===
; Name: par_table
; Type: Table
; Category: boot
; Summary: Eight executive page register values written in order from PAR0 through PAR7.
; Deep dive: boot-and-bank-mapping
; Reads: entry
; Writes: None
; Side effects: None
; Invariants: Eight executive page register values written in order from PAR0 through PAR7.
; === End ===
par_table
        fcb     $38,$30,$31,$32,$33,$34,$3E,$3F

; Curated animation frames occupy resident ROM because the immutable asset
; window is at its guard limit.
        include "ladybug_resident.inc"

        ifne    COMPLETE_PROFILE
        include "ladybug_presentation.inc"
; Restore the game-state page and map all four pages of the selected BACK before invalidating its A/B history.
; === Subroutine ===
; Name: tp_gameplay_reentry
; Type: Subroutine
; Category: score-and-turns
; Summary: Restore gameplay mapping and invalidate both framebuffer ledgers.
; Deep dive: scores-turns-and-pause
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: FB_BACK_ID
; Writes: PAR_EXEC
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
tp_gameplay_reentry
        lda     #$34            ; shared initializers write game-state through PAR_EXEC+5
        sta     PAR_EXEC+5              ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        lda     FB_BACK_ID         ; owner 0 -> $30; owner 1 -> $2C
        nega                            ; Reverse the sign of A for the next step.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        adda    #$30                    ; Accumulate #$30 in the working value.
        ldx     #PAR_EXEC+1             ; Use #PAR_EXEC+1 as the X cursor base.
        ldb     #4                      ; Use 4 as the immediate value for the following calculation.
tp_gameplay_reentry_map_page
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        inca                            ; Advance the byte index or count in A.
        decb                            ; Count the current item against the loop limit in B.
        bne     tp_gameplay_reentry_map_page ; Repeat tp_gameplay_reentry_map_page while the counter or cursor has work remaining.
        ldx     #FB_META_A      ; invalidate both 256-byte A/B ledgers
        clra                            ; Start the next calculation or result with A cleared.
        clrb                            ; Prepare zero for X stream, advancing 2 bytes.
tp_gameplay_reentry_clear
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        cmpx    #FB_META_B+$100         ; Check the working value against #FB_META_B+$100, retaining it for the selected path.
        blo     tp_gameplay_reentry_clear ; Below the unsigned bound from the #FB_META_B+$100 test takes tp_gameplay_reentry_clear.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: install_phase_tiles_for_screen
; Type: Subroutine
; Category: screen-flow
; Summary: Run the ordered fresh-game initializers after the level-start preparation wrapper restores gameplay mappings.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current authoritative gameplay or presentation state; register arguments are named by the routine label and immediate caller
; Returns: Updated authoritative state and condition codes used by the immediate caller
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: Owned direct-page and page-$34 state needed for the operation
; Writes: FB_INIT_STATE, RENDER_FLAGS
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
install_phase_tiles_for_screen
        lbsr    tp_begin_turn           ; Apply a pending handoff while preserving the framebuffer mapping.
        tsta                            ; Check whether A is zero or negative before choosing a path.
        bne     tp_restore_stage        ; Nonzero result selects tp_restore_stage.
        lbsr    init_game_state         ; Initialize score, lives, stage, bonus, death, pickup, and render-protocol state for an Attract preview or fresh game; clear SPECIAL/EXTRA progress, reset multiplier, and seed the repeating score threshold.
        lbsr    init_maze_state         ; Initialize maze state.
        lbsr    init_gate_state         ; Copy each authored initial orientation into the writable gate-state table.
        lbsr    init_entities           ; Initialize entities.
        bra     tp_init_actors          ; Continue at tp_init_actors with the current working state.
tp_restore_stage
        lbsr    build_gate_entity_lists ; Precompute each gate's affected bounds and sparse entity replay records.
tp_init_actors
        lbsr    init_player             ; Reset player movement and seed the stage's player position and facing.
        lbsr    init_enemy              ; Transfer to the fitted helper for enemy lifecycle initialization.
        lda     #1                      ; Prepare #1 for nonzero after cold A/B convergence.
        sta     FB_INIT_STATE           ; Commit the prepared value to nonzero after cold A/B convergence.
        lda     #RF_STAGE               ; Prepare #RF_STAGE for primary render intents.
        sta     RENDER_FLAGS            ; Commit the prepared value to primary render intents.
        rts                             ; Return to the caller.

; Copy the final three active record variants to $C2-$C4 through PAR4.
; === Subroutine ===
; Name: read_stage_letter_variants
; Type: Subroutine
; Category: maze-and-actors
; Summary: Copy the final three active entity variant bytes through the caller-mapped page-$34 alias into presentation scratch and return U=$C2, B=3.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Source and destination identities, bounded count or stream metadata, and any required mapped page
; Returns: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; Reads: PAR_EXEC, ENTITY_COUNT
; Writes: PAR_EXEC
; Side effects: May temporarily map a required GIME page while moving or decoding data
; Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; Other entry points: None
; === End ===
read_stage_letter_variants
        pshs    cc                      ; Keep CC on the stack across the next operation.
        orcc    #$10                    ; Set IRQ mask.
        lda     PAR_EXEC+4              ; Fetch PAR4 bank at $8000-$9FFF for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     #$34                    ; Prepare physical game-state page $34 for PAR4 bank at $8000-$9FFF.
        sta     PAR_EXEC+4              ; Program PAR4 bank at $8000-$9FFF from the prepared value.
        ldx     #$8377                  ; Use #$8377 as the X cursor base.
        ldb     <ENTITY_COUNT           ; Fetch active entity-table record count for the next calculation.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        abx                             ; Advance X by the unsigned byte offset in B.
        lda     ,x                      ; Fetch byte or word at X for the next calculation.
        ldb     4,x                     ; Fetch X-relative field at 4 for the next store.
        std     <$C2                    ; Commit the prepared value to $C2.
        lda     8,x                     ; Fetch X-relative field at 8 for the next store.
        sta     <$C4                    ; Commit the prepared value to $C4.
        ldu     #PRES_TMP_H             ; Use #PRES_TMP_H as the U cursor base.
        ldb     #3                      ; Use 3 as the immediate value for the following calculation.
        puls    a                       ; Recover A for the next operation.
        sta     PAR_EXEC+4              ; Program PAR4 bank at $8000-$9FFF from the prepared value.
        puls    cc,pc                   ; Restore CC and return using the stacked address.

; Return bridge for code executing from the page-$24 auxiliary through a
; resident routine that temporarily changes PAR5. The caller stores its
; continuation in PRES_NAME_PTR before placing this address on the stack.
; === Subroutine ===
; Name: presentation_page24_resume
; Type: Subroutine
; Category: screen-flow
; Summary: Restore PAR5 to physical page $24, then resume the saved page-$24 presentation continuation after a resident borrow.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_NAME_PTR records the caller's continuation.
; Returns: Transfers to the saved page-$24 address.
; Clobbers: A and CC.
; Reads: Always-mapped direct-page protocol state plus the module-owned state required by the selected operation
; Writes: PAR_EXEC
; Side effects: May change mapping, interrupt, rendering, or lifecycle ownership as stated by the routine purpose
; Invariants: The stack remains balanced and every temporary PAR mapping is restored or deliberately handed off before return
; Other entry points: None
; === End ===
presentation_page24_resume
        lda     #$24                    ; Prepare #$24 for PAR5 bank at $A000-$BFFF.
        sta     PAR_EXEC+5              ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        jmp     [PRES_NAME_PTR]         ; Transfer control to [PRES_NAME_PTR].

; B=scan0/paint1/tick2/defaults3. Return B from the bounded key component.
; Resident return path preserves the caller's PAR5, including audio/game owners.
; === Subroutine ===
; Name: presentation_key_service
; Type: Subroutine
; Category: screen-flow
; Summary: Call the bounded physical key component, restore the caller bank mapping, and advance directional menu repeat after a scan.
; Deep dive: screen-flow-and-intermissions
; Arguments: B = scan 0, paint 1, tick 2 or defaults 3.
; Returns: B = result from the key component or the resulting menu action.
; Clobbers: A, B, X, Y, U and CC.
; Reads: PAR_EXEC
; Writes: PAR_EXEC
; Side effects: Temporarily drives keyboard or joystick scan hardware
; Invariants: PIA control and drive state are restored to the runtime convention before return
; Other entry points: None
; === End ===
presentation_key_service
        lda     PAR_EXEC+5              ; Fetch PAR5 bank at $A000-$BFFF for the next calculation.
        pshs    a,b                     ; Keep A,B on the stack across the next operation.
        lda     #$3D                    ; Prepare physical shared code page $3D for PAR5 bank at $A000-$BFFF.
        sta     PAR_EXEC+5              ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        jsr     KEY_SERVICE_EXEC        ; Generated page-$3D entry address for key_service, placed after the audio runtime with $BA00 as the minimum.
        puls    a                       ; Recover A for the next operation.
        sta     PAR_EXEC+5              ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        tst     ,s+                     ; Check whether stacked value at offset 0 before choosing a path.
        lbeq    menu_repeat             ; Zero result from the stacked value at offset 0 test takes menu_repeat.
        rts                             ; Return to the caller.

        endc

        ifne    HIGHSCORE_TEST_PROFILE
        include "ladybug_presentation_resident.inc"
        endc

; Name entry uses its own remaining-step counter at $DE. X is the
; wall-only callback, returning the requested edge in A and full mask in B.
        ifne    COMPLETE_PROFILE
; === Subroutine ===
; Name: name_late_turn
; Type: Subroutine
; Category: screen-flow
; Summary: Admit a safe name-entry snap, advance toward a legal next-center exit, or hold the cursor.
; Deep dive: screen-flow-and-intermissions
; Arguments: X points to the name-edge probe; TEST_X/Y hold the current name-entry anchor; PLAYER_WANT holds the active cardinal request
; Returns: A=1 handles a snap or hold; A=0 lets the caller start, advance, or reverse
; Clobbers: A, B, U and condition codes; X is preserved
; Reads: TURN_SNAP, PLAYER_WANT, PLAYER_DIR, TURN_OLD, PLAYER_FB
; Writes: TURN_OLD, TURN_SNAP, PLAYER_DIR, PLAYER_FACE, TEST_DIR, PLAYER_FB
; Side effects: Tests the current edge and six-pixel hazard; a rejected request may probe a straight exit at the next center
; Invariants: Lookahead leaves live coordinates, pose, remaining steps, snap state and attempted facing intact; stack and callback X are preserved
; Other entry points: None
; === End ===
name_late_turn
        tst     TURN_SNAP               ; Check whether diagonal late-turn updates remaining, 0..3 before choosing a path.
        bne     nlt_snap                ; Nonzero result from the diagonal late-turn updates remaining, 0..3 test takes nlt_snap.
        tst     $DE                     ; Check whether $DE before choosing a path.
        beq     nlt_no                  ; Zero result from the $DE test takes nlt_no.
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next calculation.
        cmpa    PLAYER_DIR              ; Check the working value against active direction or $FF, retaining it for the selected path.
        beq     nlt_no                  ; Zero result from the active direction or $FF test takes nlt_no.
        eora    #2                      ; Toggle bits selected by #2.
        cmpa    PLAYER_DIR              ; Check the working value against active direction or $FF, retaining it for the selected path.
        bne     nlt_turn                ; Nonzero result from the active direction or $FF test takes nlt_turn.
nlt_no
        clra                            ; Start the next calculation or result with A cleared.
        rts                             ; Return the zero result to the caller.
nlt_turn
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next calculation.
        pshs    x                       ; Keep X on the stack across the next operation.
        jsr     ,x                      ; Invoke the callback at X under the current bank mapping.
        puls    x                       ; Recover X for the next operation.
        tsta                            ; Check whether A is zero or negative before choosing a path.
        beq     nlt_assist              ; Zero result selects nlt_assist.
        lda     $DE                     ; Fetch $DE for the next calculation.
        cmpa    #1              ; One step remaining means six pixels moved.
        bne     nlt_begin               ; Nonzero result from the #1 test takes nlt_begin.
        lda     PLAYER_DIR              ; Fetch active direction or $FF for the next calculation.
        inca                            ; Advance the byte index or count in A.
        anda    #3                      ; Keep only bits allowed by #3.
        cmpa    PLAYER_WANT             ; Check the working value against last non-neutral requested direction, retaining it for the selected path.
        beq     nlt_pair_old            ; Zero result from the last non-neutral requested direction test takes nlt_pair_old.
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next calculation.
        bra     nlt_pair_bit            ; Continue at nlt_pair_bit with the current working state.
nlt_pair_old
        lda     PLAYER_DIR              ; Fetch active direction or $FF for the next calculation.
nlt_pair_bit
        ; Select the first direction in NE, ES, SW, WN order. Convert the
        ; existing entry bit back to an exit bit, then shift to the high nibble.
        eora    #2                      ; Toggle bits selected by #2.
        ldu     #cm_entry_masks         ; Use cm_entry_masks address as the U cursor base.
        lda     a,u                     ; Fetch A-indexed entry at U for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        pshs    b                       ; Keep B on the stack across the next operation.
        bita    ,s+                     ; Test the selected bits of stacked value at offset 0 without consuming the working value.
        bne     nlt_assist              ; Nonzero result from the stacked value at offset 0 test takes nlt_assist.
nlt_begin
        lda     PLAYER_DIR              ; Fetch active direction or $FF for the next store.
        sta     TURN_OLD                ; Commit the prepared value to direction being corrected during late turn.
        lda     #4                      ; Use 4 as the immediate comparison or update value.
        suba    $DE                     ; Subtract $DE in the working value.
        sta     TURN_SNAP               ; Commit the prepared value to diagonal late-turn updates remaining, 0..3.
        lda     #4                      ; Prepare #4 for $DE.
        sta     $DE                     ; Commit the prepared value to $DE.
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next store.
        sta     PLAYER_DIR              ; Commit the prepared value to active direction or $FF.
        sta     PLAYER_FACE             ; Commit the prepared value to last active direction, 0..3.
        bra     nlt_yes                 ; Continue at nlt_yes with the current working state.
nlt_assist
        ; Look ahead only if the current cell still admits the old axis.
        lda     PLAYER_DIR              ; Fetch active direction or $FF for the next store.
        sta     TEST_DIR                ; Commit the prepared value to candidate move direction.
        eora    #2                      ; Toggle bits selected by #2.
        ldu     #cm_entry_masks         ; Use cm_entry_masks address as the U cursor base.
        lda     a,u                     ; Fetch A-indexed entry at U for the next calculation.
        pshs    b                       ; Keep B on the stack across the next operation.
        bita    ,s+                     ; Test the selected bits of stacked value at offset 0 without consuming the working value.
        beq     nlt_yes                 ; Zero result from the stacked value at offset 0 test takes nlt_yes.
        lbsr    cm_step_test            ; Advance the probe origin by one cardinal cell using TEST_DIR without reading world state.
        lda     PLAYER_WANT             ; Fetch last non-neutral requested direction for the next calculation.
        pshs    x                       ; Keep X on the stack across the next operation.
        jsr     ,x                      ; Invoke the callback at X under the current bank mapping.
        puls    x                       ; Recover X for the next operation.
        tsta                            ; Check whether A is zero or negative before choosing a path.
        bne     nlt_no          ; The next center admits the requested straight exit.
        bra     nlt_yes         ; Hold pose, movement state and the attempted facing.
nlt_snap
        ldb     TURN_OLD                ; Fetch direction being corrected during late turn for the next calculation.
        eorb    #2                      ; Toggle bits selected by #2.
        bsr     nlt_delta               ; Resolve a late-turn direction displacement.
        addd    PLAYER_FB               ; Accumulate current player sprite origin in the working value.
        std     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        ldb     PLAYER_DIR              ; Fetch active direction or $FF for the next calculation.
        bsr     nlt_delta               ; Resolve a late-turn direction displacement.
        addd    PLAYER_FB               ; Accumulate current player sprite origin in the working value.
        std     PLAYER_FB               ; Commit the prepared value to current player sprite origin.
        dec     $DE                     ; Count down $DE, zero marks completion.
        dec     TURN_SNAP               ; Count down diagonal late-turn updates remaining, 0..3, zero marks completion.
nlt_yes
        lda     #1                      ; Use 1 as the immediate value for the following calculation.
        rts                             ; Return to the caller.
; === Subroutine ===
; Name: nlt_delta
; Type: Subroutine
; Category: screen-flow
; Summary: Resolve a late-turn direction displacement.
; Deep dive: screen-flow-and-intermissions
; Arguments: B = cardinal direction index.
; Returns: D = signed byte displacement for one two-pixel step.
; Clobbers: A, B, U and CC.
; Reads: nlt_deltas.
; Writes: None.
; Side effects: None.
; Invariants: N, E, S, W indices select signed displacements for two-pixel steps.
; Other entry points: None
; === End ===
nlt_delta
        lslb                            ; Shift B toward the high bits for scaling or carry propagation.
        ldu     #nlt_deltas             ; Use nlt_deltas address as the U cursor base.
        ldd     b,u                     ; Fetch B-indexed entry at U for the next calculation.
        rts                             ; Return to the caller.
; === Table ===
; Name: nlt_deltas
; Type: Table
; Category: screen-flow
; Summary: Signed framebuffer-byte displacement for each cardinal two-pixel cursor step.
; Deep dive: screen-flow-and-intermissions
; Reads: nlt_delta
; Writes: None
; Side effects: None
; Invariants: Signed framebuffer-byte displacement for each cardinal two-pixel cursor step.
; === End ===
nlt_deltas
        fdb     -320,1,320,-1
        endc

        ifne COMPLETE_PROFILE
; DOC-002 source-contract mirror contract draw_entry_score_flash profile=entry-score-flash: Advance the credited entry flash and repaint the selected BACK score and label.
; DOC-002 source-contract mirror contract HUD_ENTRY_SCORE_EXEC profile=entry-score-flash: Generated page-$3D address of the entry score painter with the selected pen in B.
; DOC-002 source-contract mirror profile entry-score-flash Inputs: Mapped BACK after background repair. The banked entry takes the selected pen in B and requires PAR5 to map page $3D.
; DOC-002 source-contract mirror profile entry-score-flash Outputs: Selected fields use the current flash pen with their digit and label shapes intact. The flash entry returns INITIAL_ENTRY_STATE in A.
; DOC-002 source-contract mirror profile entry-score-flash Clobbers: A, B, X, Y and condition codes.
; DOC-002 source-contract mirror profile entry-score-flash Reads: PRES_MODE, INITIAL_ENTRY_STATE, RENDER_FLAGS, FB_BACK_ID, the HUD entry phase and pen bytes, and selected BACK field pixels.
; DOC-002 source-contract mirror profile entry-score-flash Writes: HUD entry phase and selected owner pen, HUD_COLOR, HUD_BYTE, and the selected BACK active-player label and score.
; DOC-002 source-contract mirror profile entry-score-flash Side effects: None outside the declared display state and BACK pixels.
; DOC-002 source-contract mirror profile entry-score-flash Invariants: No FRONT writes, score-value changes or Demo painting. Restore the caller's PAR5 mapping. Final entry publication uses green.
; === Subroutine ===
; Name: draw_entry_score_flash
; Type: Subroutine
; Category: score-and-turns
; Summary: Advance the credited entry flash and repaint the selected BACK score and label.
; Deep dive: scores-turns-and-pause
; Arguments: BACK mapped and repaired.
; Returns: A = INITIAL_ENTRY_STATE.
; Clobbers: A, B, X, Y and CC.
; Reads: INITIAL_ENTRY_STATE, PRES_MODE, HUD_ENTRY_SCORE_PHASE, GIME_PAR5 and the selected source tile, mask or existing destination pixels as applicable.
; Writes: HUD_ENTRY_SCORE_PHASE, GIME_PAR5
; Side effects: None outside the declared display state and BACK pixels.
; Invariants: No FRONT writes, score-value changes or Demo painting. Restore the caller's PAR5 mapping. Final entry publication uses green.
; Other entry points: None
; === End ===
draw_entry_score_flash
        tst     INITIAL_ENTRY_STATE     ; Check whether live-only initial marker/maze-entry state before choosing a path.
        beq     desf_done               ; Zero result from the live-only initial marker/maze-entry state test takes desf_done.
        tst     PRES_MODE               ; Check whether presentation dispatcher mode before choosing a path.
        bne     desf_done               ; Nonzero result from the presentation dispatcher mode test takes desf_done.
        ldb     #COLOR_LIGHT_GREEN      ; Select #COLOR_LIGHT_GREEN for the next operation.
        lda     HUD_ENTRY_SCORE_PHASE   ; Fetch HUD_ENTRY_SCORE_PHASE for the next calculation.
        cmpa    #30                     ; Check the working value against #30, retaining it for the selected path.
        bhs     desf_pen                ; At or above the unsigned bound from the #30 test takes desf_pen.
        cmpa    #15                     ; Check the working value against #15, retaining it for the selected path.
        bhs     desf_step               ; At or above the unsigned bound from the #15 test takes desf_step.
        ldb     #COLOR_GRAY             ; Select gray pen for the next operation.
desf_step
        inca                            ; Advance the byte index or count in A.
        cmpa    #30                     ; Check the working value against #30, retaining it for the selected path.
        blo     desf_save               ; Below the unsigned bound from the #30 test takes desf_save.
        clra                            ; Prepare zero for HUD_ENTRY_SCORE_PHASE.
desf_save
        sta     HUD_ENTRY_SCORE_PHASE   ; Commit the prepared value to HUD_ENTRY_SCORE_PHASE.
desf_pen
        lda     GIME_PAR5               ; Fetch PAR5 bank at $A000-$BFFF for the next calculation.
        pshs    a                       ; Keep A on the stack across the next operation.
        lda     #AUDIO_RUNTIME_PAGE     ; Prepare #AUDIO_RUNTIME_PAGE for PAR5 bank at $A000-$BFFF.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        jsr     HUD_ENTRY_SCORE_EXEC    ; Generated page-$3D address of the entry score painter with the selected pen in B.
        puls    a                       ; Recover A for the next operation.
        sta     GIME_PAR5               ; Program PAR5 bank at $A000-$BFFF from the prepared value.
desf_done
        lda     INITIAL_ENTRY_STATE     ; Fetch live-only initial marker/maze-entry state for the next calculation.
        rts                             ; Return to the caller.

; Clear the shared snapshot after boot descriptors are retired. The boot path
; has already seeded table row one and passes its mapped ten-byte record.
; === Subroutine ===
; Name: hud_snapshot_init
; Type: Subroutine
; Category: score-and-turns
; Summary: Clear the shared HUD snapshot after boot streams retire, seed PART to the first stage, and copy TOP from the current table leader.
; Deep dive: scores-turns-and-pause
; Arguments: Page $34 is mapped and committed row one is initialized.
; Returns: None
; Clobbers: A, B, X, U and CC.
; Reads: The initialized row at PRES_HIGHSCORE_BASE.
; Writes: Thirty HUD snapshot bytes followed by initialized P1 stage and committed TOP fields.
; Side effects: Falls through to hud_snapshot_refresh_top.
; Invariants: The startup path has finished using the storage for boot streams.
; Other entry points: hud_snapshot_refresh_top - U points to an accessible committed ten-byte ranking record.
; === End ===
hud_snapshot_init
        ldx     #HUD_SHARED_BASE        ; Use #HUD_SHARED_BASE as the X cursor base.
        ldb     #30                     ; Use 30 as the immediate value for the following calculation.
hsi_clear
        clr     ,x+                     ; Reset X stream, advancing 1 byte to its zero state.
        decb                            ; Count the current item against the loop limit in B.
        bne     hsi_clear               ; Repeat hsi_clear while the counter or cursor has work remaining.
        inc     HUD_P1_STAGE            ; Advance HUD_P1_STAGE, record the new state.
        ldu     #PRES_HIGHSCORE_BASE    ; Use #PRES_HIGHSCORE_BASE as the U cursor base.

; U points to an accessible committed ten-byte row-one record.
; === Subroutine ===
; Name: hud_snapshot_refresh_top
; Type: Subroutine
; Category: score-and-turns
; Summary: Copy the committed ten-byte row-one score and name into the shared TOP snapshot.
; Deep dive: scores-turns-and-pause
; Arguments: U = committed ten-byte ranking record.
; Returns: None
; Clobbers: A, B, X, U and CC.
; Reads: Ten bytes from the committed ranking record addressed by U.
; Writes: HUD_TOP_SCORE and HUD_TOP_NAME.
; Side effects: None.
; Invariants: Record layout is three packed BCD bytes followed by seven name descriptor IDs.
; Other entry points: None
; === End ===
hud_snapshot_refresh_top
        ldx     #HUD_TOP_SCORE          ; Use #HUD_TOP_SCORE as the X cursor base.
        ldb     #10                     ; Use 10 as the immediate value for the following calculation.
hst_copy
        lda     ,u+                     ; Fetch U stream, advancing 1 byte for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        decb                            ; Count the current item against the loop limit in B.
        bne     hst_copy                ; Repeat hst_copy while the counter or cursor has work remaining.
        rts                             ; Return to the caller.

; Capture the current player-owned values before any gameplay HUD painter runs.
; === Subroutine ===
; Name: hud_snapshot_capture_player
; Type: Subroutine
; Category: score-and-turns
; Summary: Copy the current player-owned score, stage, lives, multiplier, and SPECIAL/EXTRA progress into the shared snapshot before HUD drawing.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X and CC.
; Reads: ACTIVE_PLAYER, SCORE_BCD, STAGE, LIVES, MULTIPLIER, SPECIAL_BITS and EXTRA_BITS.
; Writes: The selected eight-byte HUD player snapshot, then HUD_PLAYER_VALID.
; Side effects: None.
; Invariants: The valid flag is published after the active record is complete.
; Other entry points: None
; === End ===
hud_snapshot_capture_player
        lda     ACTIVE_PLAYER           ; Fetch ACTIVE_PLAYER for the next calculation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        lsla                            ; Shift A toward the high bits for scaling or carry propagation.
        ldx     #HUD_P1_SCORE           ; Use #HUD_P1_SCORE as the X cursor base.
        leax    a,x                     ; Position X at the A-indexed entry at X for the following access.
        ldd     <SCORE_BCD              ; Fetch packed decimal score for the next store.
        std     ,x++                    ; Store the prepared field at the X stream, advancing 2 bytes.
        lda     <SCORE_BCD+2            ; Fetch SCORE_BCD+2 for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        lda     STAGE                   ; Fetch current stage, 1..255 for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        lda     LIVES                   ; Fetch reserve lives after the active player enters for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        lda     MULTIPLIER              ; Fetch score multiplier: 1,2,3,5 for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        lda     SPECIAL_BITS            ; Fetch collected SPECIAL letters, bit per HUD position for the next store.
        sta     ,x+                     ; Store the prepared field at the X stream, advancing 1 byte.
        lda     EXTRA_BITS              ; Fetch collected EXTRA letters, bit per HUD position for the next store.
        sta     ,x                      ; Store the prepared field at the byte or word at X.
        lda     #1                      ; Prepare #1 for HUD_PLAYER_VALID.
        sta     HUD_PLAYER_VALID        ; Commit the prepared value to HUD_PLAYER_VALID.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: check_bonus_life
; Type: Subroutine
; Category: score-and-turns
; Summary: Award every reached score threshold during credited, living gameplay.
; Deep dive: scores-turns-and-pause
; Arguments: PAR5 maps page $34; the SPECIAL entry is called only when exiting a live SPECIAL intermission after the reward and its audio drain.
; Returns: Up to 255 reserve lives, next packed BCD threshold or zero, and RF_LIVES for normal HUD redraw when a threshold is crossed.
; Clobbers: A, B, D, X, and condition codes except interrupt mask bits.
; Reads: PRES_MODE, DEATH_STATE, SCORE_BCD
; Writes: NEXT_BONUS_BCD, LIVES, RENDER_FLAGS, and the mapped audio queue.
; Side effects: Requests dedicated extra-life Cue 14 for each crossing; the audio queue coalesces duplicate requests. No intermission is requested.
; Invariants: Restores PAR5 to $34; zero interval or threshold makes no awards; an increment beyond $99 disables further awards for this game.
; Other entry points: None
; === End ===
check_bonus_life
        lda     PRES_MODE               ; Fetch presentation dispatcher mode for the next calculation.
        ora     DEATH_STATE             ; Combine the current bits with 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over.
        bne     cbl_done                ; Nonzero result selects cbl_done.
        lda     <SCORE_BCD              ; Fetch packed decimal score for the next calculation.
        bra     cbl_apply               ; Continue at cbl_apply with the current working state.
; === Subroutine ===
; Name: check_special_bonus_life
; Type: Subroutine
; Category: score-and-turns
; Summary: Award reached thresholds after the live SPECIAL route and Cue 11 finish, including thresholds crossed before six-digit rollover.
; Deep dive: scores-turns-and-pause
; Arguments: PAR5 maps page $34; the SPECIAL entry is called only when exiting a live SPECIAL intermission after the reward and its audio drain.
; Returns: Up to 255 reserve lives, next packed BCD threshold or zero, and RF_LIVES for normal HUD redraw when a threshold is crossed.
; Clobbers: A, B, D, X, and condition codes except interrupt mask bits.
; Reads: SCORE_BCD, MENU_BONUS_LIFE, NEXT_BONUS_BCD, LIVES, RENDER_FLAGS, AUDIO_ACTIVE_PAGE
; Writes: LIVES, RENDER_FLAGS, NEXT_BONUS_BCD, PAR_EXEC
; Side effects: Requests dedicated extra-life Cue 14 for each crossing; the audio queue coalesces duplicate requests. No intermission is requested.
; Invariants: Restores PAR5 to $34; zero interval or threshold makes no awards; an increment beyond $99 disables further awards for this game.
; Other entry points: None
; === End ===
check_special_bonus_life
        lda     <SCORE_BCD              ; Fetch packed decimal score for the next calculation.
        cmpa    #$10                    ; Check the working value against #$10, retaining it for the selected path.
        bhs     cbl_apply               ; At or above the unsigned bound from the #$10 test takes cbl_apply.
        lda     #$99                    ; Select #$99 for the next operation.
cbl_apply
        tst     MENU_BONUS_LIFE         ; Check whether MENU_BONUS_LIFE before choosing a path.
        beq     cbl_done                ; Zero result from the MENU_BONUS_LIFE test takes cbl_done.
        ldb     NEXT_BONUS_BCD          ; Test NEXT_BONUS_BCD while loading the working value into B.
        beq     cbl_done                ; Zero result selects cbl_done.
        pshs    a                       ; Keep A on the stack across the next operation.
; Apply each reached threshold in order. One score award can cross several bonus-life boundaries.
cbl_loop
        cmpb    ,s                      ; Check the working value against stacked value at offset 0, retaining it for the selected path.
        bhi     cbl_return              ; Above the unsigned bound from the stacked value at offset 0 test takes cbl_return.
        inc     <LIVES                  ; Advance reserve lives after the active player enters, record the new state.
        bne     cbl_render              ; Nonzero result selects cbl_render.
        dec     <LIVES                  ; Count down reserve lives after the active player enters, zero marks completion.
cbl_render
        lda     <RENDER_FLAGS           ; Fetch primary render intents for the next calculation.
        ora     #RF_LIVES               ; Combine the current bits with #RF_LIVES.
        sta     <RENDER_FLAGS           ; Commit the prepared value to primary render intents.
        tfr     b,a                     ; Carry the working value in B forward in A.
        adda    MENU_BONUS_LIFE         ; Accumulate MENU_BONUS_LIFE in the working value.
        daa                             ; Correct the preceding addition to packed decimal and propagate decimal carry.
        bcc     cbl_store               ; Carry clear selects cbl_store.
        clra                            ; Prepare zero for NEXT_BONUS_BCD.
cbl_store
        sta     NEXT_BONUS_BCD          ; Commit the prepared value to NEXT_BONUS_BCD.
        lda     AUDIO_ACTIVE_PAGE       ; Fetch AUDIO_ACTIVE_PAGE for the next store.
        sta     PAR_EXEC+5              ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        lda     #14                     ; Use 14 as the immediate value for the following calculation.
        clrb                            ; Start the next calculation or result with B cleared.
        jsr     AUDIO_ENQUEUE_EXEC      ; Call audio event enqueue entry.
        lda     #$34                    ; Prepare physical game-state page $34 for PAR5 bank at $A000-$BFFF.
        sta     PAR_EXEC+5              ; Program PAR5 bank at $A000-$BFFF from the prepared value.
        ldb     NEXT_BONUS_BCD          ; Test NEXT_BONUS_BCD while loading the working value into B.
        bne     cbl_loop                ; Nonzero result selects cbl_loop.
cbl_return
        leas    1,s                     ; Discard 1 byte(s) of temporary stack state.
cbl_done
        rts                             ; Return to the caller.
        endc

; DOC-002 source-contract mirror contract resident_enemy_player_contact profile=actor-contact: Test the arcade eight-pixel player-enemy hitbox using the current sprite origins.
; DOC-002 source-contract mirror profile actor-contact Inputs: X points to an active enemy record; both sprite origins use the gameplay framebuffer layout
; DOC-002 source-contract mirror profile actor-contact Outputs: C set when both axis separations are at most eight pixels; C clear otherwise
; DOC-002 source-contract mirror profile actor-contact Clobbers: A, B, D, and condition codes except interrupt mask bits
; DOC-002 source-contract mirror profile actor-contact Reads: PLAYER_FB and the enemy framebuffer pointer at 1,X
; DOC-002 source-contract mirror profile actor-contact Writes: None
; DOC-002 source-contract mirror profile actor-contact Side effects: None
; DOC-002 source-contract mirror profile actor-contact Invariants: X is preserved; both origins share two-pixel row parity and are within the same 160-byte-wide logical framebuffer
;
; The two-pixel strides are 1 byte horizontally and 320 bytes vertically.
; Contact windows span four bytes either side of 0, 320, 640, 960 and
; 1280; the row width prevents horizontal deltas aliasing a vertical step.
; === Subroutine ===
; Name: resident_enemy_player_contact
; Type: Subroutine
; Category: maze-and-actors
; Summary: Test the arcade eight-pixel player-enemy hitbox using the current sprite origins.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X points to an active enemy record; both sprite origins use the gameplay framebuffer layout
; Returns: C set when both axis separations are at most eight pixels; C clear otherwise
; Clobbers: A, B, D, and condition codes except interrupt mask bits
; Reads: PLAYER_FB
; Writes: None
; Side effects: None
; Invariants: X is preserved; both origins share two-pixel row parity and are within the same 160-byte-wide logical framebuffer
; Other entry points: None
; === End ===
resident_enemy_player_contact
        ldd     PLAYER_FB               ; Fetch current player sprite origin for the next calculation.
        subd    1,x                     ; Subtract X-relative field at 1 in the working value.
        bcc     repc_bound              ; Carry clear: reject address separations beyond the last contact window, then bias toward its lower edge.
        ldd     1,x                     ; Fetch X-relative field at 1 for the next calculation.
        subd    PLAYER_FB               ; Subtract current player sprite origin in the working value.
; Reject address separations beyond the last contact window, then bias toward its lower edge.
repc_bound
        cmpd    #1285                   ; Check the working value against #1285, retaining it for the selected path.
        bhs     repc_done               ; At or above the unsigned bound: return the carry result from the window test or either miss path.
        addd    #4                      ; Accumulate #4 in the working value.
; Test the current two-pixel vertical offset and advance to the next window without accepting an unsigned underflow.
repc_row
        cmpd    #9                      ; Check the working value against #9, retaining it for the selected path.
        blo     repc_done               ; Below the unsigned bound: return the carry result from the window test or either miss path.
        subd    #320                    ; Subtract #320 in the working value.
        bcc     repc_row                ; Carry clear: test the current two-pixel vertical offset and advance to the next window without accepting an unsigned underflow.
        andcc   #$FE                    ; Clear carry.
; Return the carry result from the window test or either miss path.
repc_done
        rts                             ; Return with carry clear.

; PERF-008 helper contract mirrors for keyed pickup background repair.
; DOC-002 source-contract mirror contract pickup_prepare_removed profile=state: Resolve removed keyed entity and restore its four-cell footprint.
; DOC-002 source-contract mirror contract pickup_prepare_nest profile=state: Return the frozen keyed cell and its nest-column predicate.


resident_end

; Immutable cartridge data occupies the upper ROM region.  Keep executable
; code and hot constants below $E000; scripts/build.sh enforces both limits.
        align   $2000,$FF
asset_start

;-- Build-generated palette, screen map, and packed tile atlas. --------------
;   scripts/build.sh compiles tiled/coco-screen.tmx with arcade character data
;   before invoking lwasm.
        include "ladybug_screen.inc"
        include "ladybug_maze.inc"

        ifne COMPLETE_PROFILE
        include "ladybug_shared_link.inc"
        include "ladybug_presentation_resident.inc"
        include "ladybug_shared_text.inc"
        include "shared_text_runtime.inc"
        endc
; Reuse the upper region's exact 128-byte margin without changing mappings.
; === Table ===
; Name: sprite_attr0_pairs
; Type: Table
; Category: asset-rendering
; Summary: Packed two-pixel expansion lookup for the attr0 sprite palette.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Packed sprite painters
; Writes: None
; Side effects: None
; Invariants: Packed two-pixel expansion lookup for the attr0 sprite palette.
; === End ===
sprite_attr0_pairs
        fcb     $00,$0C,$05,$02,$C0,$CC,$C5,$C2
        fcb     $50,$5C,$55,$52,$20,$2C,$25,$22
; === Table ===
; Name: sprite_red_pairs
; Type: Table
; Category: asset-rendering
; Summary: Packed two-pixel expansion lookup for the red sprite palette.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Packed sprite painters
; Writes: None
; Side effects: None
; Invariants: Packed two-pixel expansion lookup for the red sprite palette.
; === End ===
sprite_red_pairs
        fcb     $00,$01,$01,$01,$10,$11,$11,$11
        fcb     $10,$11,$11,$11,$10,$11,$11,$11
; === Table ===
; Name: sprite_yellow_pairs
; Type: Table
; Category: asset-rendering
; Summary: Packed two-pixel expansion lookup for the yellow sprite palette.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Packed sprite painters
; Writes: None
; Side effects: None
; Invariants: Packed two-pixel expansion lookup for the yellow sprite palette.
; === End ===
sprite_yellow_pairs
        fcb     $00,$02,$02,$02,$20,$22,$22,$22
        fcb     $20,$22,$22,$22,$20,$22,$22,$22
; === Table ===
; Name: sprite_blue_pairs
; Type: Table
; Category: asset-rendering
; Summary: Packed two-pixel expansion lookup for the blue sprite palette.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Packed sprite painters
; Writes: None
; Side effects: None
; Invariants: Packed two-pixel expansion lookup for the blue sprite palette.
; === End ===
sprite_blue_pairs
        fcb     $00,$03,$03,$03,$30,$33,$33,$33
        fcb     $30,$33,$33,$33,$30,$33,$33,$33
; === Table ===
; Name: sprite_white_pairs
; Type: Table
; Category: asset-rendering
; Summary: Packed two-pixel expansion lookup for the white sprite palette.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Packed sprite painters
; Writes: None
; Side effects: None
; Invariants: Packed two-pixel expansion lookup for the white sprite palette.
; === End ===
sprite_white_pairs
        fcb     $00,$06,$06,$06,$60,$66,$66,$66
        fcb     $60,$66,$66,$66,$60,$66,$66,$66
; Set-B score palettes preserve the graphic's colored body, Green details,
; and White digits instead of collapsing all nonzero pens into one shape.
; === Table ===
; Name: sprite_score_red_pairs
; Type: Table
; Category: asset-rendering
; Summary: Packed two-pixel expansion lookup for the score red sprite palette.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Packed sprite painters
; Writes: None
; Side effects: None
; Invariants: Packed two-pixel expansion lookup for the score red sprite palette.
; === End ===
sprite_score_red_pairs
        fcb     $00,$01,$05,$06,$10,$11,$15,$16
        fcb     $50,$51,$55,$56,$60,$61,$65,$66
; === Table ===
; Name: sprite_score_yellow_pairs
; Type: Table
; Category: asset-rendering
; Summary: Packed two-pixel expansion lookup for the score yellow sprite palette.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Packed sprite painters
; Writes: None
; Side effects: None
; Invariants: Packed two-pixel expansion lookup for the score yellow sprite palette.
; === End ===
sprite_score_yellow_pairs
        fcb     $00,$02,$05,$06,$20,$22,$25,$26
        fcb     $50,$52,$55,$56,$60,$62,$65,$66
; === Table ===
; Name: sprite_score_blue_pairs
; Type: Table
; Category: asset-rendering
; Summary: Packed two-pixel expansion lookup for the score blue sprite palette.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Packed sprite painters
; Writes: None
; Side effects: None
; Invariants: Packed two-pixel expansion lookup for the score blue sprite palette.
; === End ===
sprite_score_blue_pairs
        fcb     $00,$03,$05,$06,$30,$33,$35,$36
        fcb     $50,$53,$55,$56,$60,$63,$65,$66

; Immutable primary-mask lookup; reachable indexes are value & $33.
; @audit-producer {"id": "primary-mask-constants", "symbols": ["primary_preserve_table"], "description": "Authored immutable table: for index i, ($F0 if i&$30 is zero else 0) OR ($0F if i&3 is zero else 0)."}
; @audit {"id":"primary-mask-table","kind":"index","symbol":"primary_preserve_table","producer":"primary-mask-constants","domain":"Cached value AND $33, sixteen reachable offsets in 52 bytes","encoding":"One-byte extra preserve mask; high absent -> $F0, low absent -> $0F. render_entity_colour and sync_entity_cache_colour initialize Y once for positive and negative replay respectively. Both loops preserve Y; IRQ restores Y. Positive OBJ_VALUE retains source byte; negative OBJ_VALUE retains replicated colour.","bounds":[57344,64972]}
; === Table ===
; Name: primary_preserve_table
; Type: Table
; Category: maze-and-actors
; Summary: Extra nibble-preserve mask indexed by cached value AND $33.
; Deep dive: maze-gates-and-enemy-motion
; Reads: render_entity_colour and sync_entity_cache_colour
; Writes: None
; Side effects: None
; Invariants: Extra nibble-preserve mask indexed by cached value AND $33.
; === End ===
primary_preserve_table
        fcb     $FF,$F0,$F0,$F0,$FF,$F0,$F0,$F0,$FF,$F0,$F0,$F0,$FF,$F0,$F0,$F0,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00
; PERF-008 immutable helpers share the existing upper-ROM code region.
        ifne ADAPTIVE_RENDERING
; === Subroutine ===
; Name: pickup_prepare_removed
; Type: Subroutine
; Category: maze-and-actors
; Summary: Resolve removed keyed entity and restore its four-cell footprint.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Frozen player cell keys the removed record.
; Returns: A = 1 if its footprint was restored, 0 if no removed record matched.
; Clobbers: A, B, X, Y, U and CC.
; Reads: ENTITY_COUNT, PLAYER_CELL_X, ENTITY_WORK
; Writes: ENTITY_WORK, ENTITY_X
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
pickup_prepare_removed
        ldx #ENTITY_TABLE               ; Use #ENTITY_TABLE as the X cursor base.
        lda ENTITY_COUNT                ; Fetch active entity-table record count for the next store.
        sta ENTITY_WORK                 ; Commit the prepared value to remaining entity iterations.
ppr_scan
        tst 2,x                         ; Check whether X-relative field at 2 before choosing a path.
        bne ppr_next                    ; Nonzero result from the X-relative field at 2 test takes ppr_next.
        ldd ,x                          ; Fetch byte or word at X for the next calculation.
        cmpd PLAYER_CELL_X              ; Check the working value against player maze column, retaining it for the selected path.
        beq ppr_removed                 ; Zero result from the player maze column test takes ppr_removed.
ppr_next
        leax 4,x                        ; Advance X to the next four-byte entity record.
        dec ENTITY_WORK                 ; Count down remaining entity iterations, zero marks completion.
        bne ppr_scan                    ; Repeat ppr_scan while the counter or cursor has work remaining.
        clra                            ; Start the next calculation or result with A cleared.
        rts                             ; Return the zero result to the caller.
ppr_removed
        ldd ,x                          ; Fetch byte or word at X for the next store.
        std ENTITY_X                    ; Commit the prepared value to entity/draw scratch.
        jsr restore_entity_footprint    ; Redraw the current four maze cells underneath a removed or newly placed entity.
        lda #1                          ; Use 1 as the immediate value for the following calculation.
        rts                             ; Return to the caller.
; === Subroutine ===
; Name: pickup_prepare_nest
; Type: Subroutine
; Category: maze-and-actors
; Summary: Return the frozen keyed cell and its nest-column predicate.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Frozen player cell.
; Returns: D = cell X/Y and Z set when column is 12.
; Clobbers: A, B and CC.
; Reads: PLAYER_CELL_X
; Writes: Only the owned state fields and render intents required by the operation
; Side effects: May enqueue rendering work but does not publish FRONT
; Invariants: Authoritative state changes precede their render intents; framebuffer publication remains IRQ-owned
; Other entry points: None
; === End ===
pickup_prepare_nest
        ldd PLAYER_CELL_X               ; Fetch player maze column for the next calculation.
        cmpa #12                        ; Check the working value against #12, retaining it for the selected path.
        rts                             ; Return to the caller.
        endc
asset_end

        end

; DOC-002 source-contract mirror contract cm_admit_from_test profile=movement-admission: Classify one candidate cell against ordinary navigation or current gate state without committing gameplay or render state.
; DOC-002 source-contract mirror contract cm_commit profile=state: Commit the deferred gate-state action, animation metadata, and existing gate redraw.
; DOC-002 source-contract mirror contract cm_step_test profile=movement-step: Advance the probe origin by one cardinal cell using TEST_DIR without reading world state.
; DOC-002 source-contract mirror contract name_late_turn profile=name-late-turn: Admit a safe name-entry snap, advance toward a legal next-center exit, or hold the cursor.
; DOC-002 source-contract mirror profile name-late-turn Inputs: X points to the name-edge probe; TEST_X/Y hold the current name-entry anchor; PLAYER_WANT holds the active cardinal request
; DOC-002 source-contract mirror profile name-late-turn Outputs: A=1 handles a snap or hold; A=0 lets the caller start, advance, or reverse
; DOC-002 source-contract mirror profile name-late-turn Clobbers: A, B, U and condition codes; X is preserved
; DOC-002 source-contract mirror profile name-late-turn Reads: PLAYER_WANT, PLAYER_DIR, PLAYER_FB, TURN_OLD, TURN_SNAP, remaining name steps, and the name-edge probe result
; DOC-002 source-contract mirror profile name-late-turn Writes: Probe scratch and, on snap admission or continuation, name movement state
; DOC-002 source-contract mirror profile name-late-turn Side effects: Tests the current edge and six-pixel hazard; a rejected request may probe a straight exit at the next center
; DOC-002 source-contract mirror profile name-late-turn Invariants: Lookahead leaves live coordinates, pose, remaining steps, snap state and attempted facing intact; stack and callback X are preserved
; DOC-002 source-contract mirror profile movement-step Inputs: TEST_X/Y origin coordinates and cardinal TEST_DIR
; DOC-002 source-contract mirror profile movement-step Outputs: TEST_X/Y advanced by one cell along TEST_DIR
; DOC-002 source-contract mirror profile movement-step Clobbers: B and condition codes; A, X, Y, and U are preserved
; DOC-002 source-contract mirror profile movement-step Reads: TEST_DIR and the current TEST_X/Y scratch coordinates
; DOC-002 source-contract mirror profile movement-step Writes: Only the selected TEST_X or TEST_Y probe coordinate
; DOC-002 source-contract mirror profile movement-step Side effects: Advances the probe coordinate without reading maze, gate, actor, or rendering state
; DOC-002 source-contract mirror profile movement-step Invariants: Exactly one cardinal coordinate changes by one cell; authoritative actor coordinates, gate state, and rendering remain untouched
; DOC-002 source-contract mirror profile movement-admission Inputs: TEST_X/Y origin coordinates, cardinal TEST_DIR, maze navigation and gate tables, and current GATE_STATE
; DOC-002 source-contract mirror profile movement-admission Outputs: C set on admission; A=0 for ordinary or no-action admission, or A=1..4 for a deferred gate-state action; B is the animation style only when A is nonzero
; DOC-002 source-contract mirror profile movement-admission Clobbers: A, B, D, X, and condition codes; TEST_X/Y and GATE_ID/X/Y are probe scratch
; DOC-002 source-contract mirror profile movement-admission Reads: TEST_DIR, TEST_X/Y, maze_nav, maze_gate_owner, maze_gates, and GATE_STATE
; DOC-002 source-contract mirror profile movement-admission Writes: TEST_X/Y and GATE_ID/X/Y probe scratch only; never GATE_STATE, GATE_ANIM_STYLE, GATE_ANIM_ID, GATE_COMPOSE_MODE, actor records, or render surfaces
; DOC-002 source-contract mirror profile movement-admission Side effects: Classifies a move and any endpoint rotation action without committing a gate or queueing a redraw
; DOC-002 source-contract mirror profile movement-admission Invariants: A=0 means ordinary/no-action admission; A=1..4 encodes new gate state A-1 and B carries the requested style; authoritative world and visible rendering remain unchanged
