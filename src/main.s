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
; DOC-002 source-contract mirror contract menu_repeat profile=input: Add repeat pulses for one held menu direction after an accelerating scan delay; reset on release, chords, and capture.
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
PRES_NAME_PTR       equ $00E4

LAST_FRAME    equ $0000         ; last processed Vbord counter low byte
JOY_X         equ $0001         ; analog X 0..63; keyboard virtual X 0,32,64
FRAMES        equ $0002         ; u16 frame counter
JOY_Y         equ $0004         ; analog Y 0..63; keyboard virtual Y 0,32,64
JOY_DIR       equ $0005         ; requested direction or $FF
PLAYER_DIR    equ $0006         ; active direction or $FF
PLAYER_FACE   equ $0007         ; last active direction, 0..3
PLAYER_STEP   equ $0008         ; 2-pixel steps since last cell centre, 0..3
PLAYER_CELL_X equ $0009         ; semantic maze column
PLAYER_CELL_Y equ $000A         ; semantic maze row
PLAYER_FB     equ $000B         ; u16 framebuffer pointer at sprite top-left
JOY_DX        equ $000D         ; absolute X displacement from centre
JOY_DY        equ $000E         ; absolute Y displacement from centre
PLAYER_WANT   equ $000F         ; last non-neutral requested direction
TEST_X        equ $0010         ; candidate/draw maze column
TEST_Y        equ $0011         ; candidate/draw maze row
TEST_DIR      equ $0012         ; direction under collision test
GATE_ID       equ $0013         ; active gate index
GATE_X        equ $0014         ; active gate pivot column
GATE_Y        equ $0015         ; active gate pivot row
DRAW_COUNT    equ $0016         ; gate redraw loop counter
DRAW_TILE     equ $0017         ; tile ID for draw_cell_tile
PLAYER_MANUAL equ $0018         ; nonzero after first directional input
PRES_MODE     equ $00A5         ; presentation dispatcher mode
MODE_DEMO     equ 4              ; autonomous demo owns joystick direction
; @audit {"id":"menu-difficulty","kind":"scratch","symbol":"MENU_DIFFICULTY","reference_modules":["resident-runtime","highscore-helper"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Options difficulty selection","initialization":"Cold boot clears to Arcade","lifetime":"Boot session, including stage changes and new games","clobbers":"Options Left or Right toggles Arcade (0) and Easy (1)."}
MENU_DIFFICULTY equ $029B
; @audit {"id":"menu-bonus-life","kind":"scratch","symbol":"MENU_BONUS_LIFE","reference_modules":["resident-runtime","highscore-helper"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Options bonus-life selection","initialization":"Cold boot clears to Off","lifetime":"Boot session, including stage changes and new games","clobbers":"Options Left and Right step between Off (0) and 10000 through 50000 (1 through 5)."}
MENU_BONUS_LIFE equ $02D5
; @audit {"id":"menu-direction-repeat","kind":"scratch","symbol":"MENU_REPEAT_DIR","width":3,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"resident menu direction repeat","initialization":"Startup clears the direction byte; arming a direction writes its countdown and interval step.","lifetime":"The direction is cleared on screen changes, capture, release and directional chords. Countdown and interval step are live only for a nonzero direction.","clobbers":"Resident repeat owns the three bytes; presentation start_screen also clears the direction.","reference_modules":["resident-runtime","presentation-runtime"]}
MENU_REPEAT_DIR equ $02D6
MENU_HELD equ $DF
MENU_EVENT equ $D0
KB_STATE equ $0298
GATE_ANIM_ID  equ $0019         ; rotating gate ID+1; zero when idle
GATE_ANIM_STYLE equ $001A       ; 0=slash, 1=backslash
BLIT_ROWS     equ $001B         ; transparent-blit row counter
BLIT_WIDTH    equ $001C         ; transparent-blit bytes per row
SCORE_BCD     equ $001D         ; packed BCD score, six digits
HIGH_BCD      equ $0020         ; packed BCD session high score
PRES_HS_READY equ $00E7
PRES_SCREEN equ $00A6
PRES_INTERMISSION equ $00A8     ; 0=none, 1=EXTRA, 2=SPECIAL (FEAT-011)
PRES_TMP_H equ $00C2
PRES_HIGHSCORE_BASE equ $AF84
; FEAT-013 shared snapshot; boot streams have retired before initialization.
; @audit {"id":"hud-shared-snapshot","kind":"scratch","symbol":"HUD_SHARED_BASE","width":30,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"resident HUD provider","lifetime":"Gameplay values are refreshed before their selected BACK draw; TOP persists from boot seed through committed ranking changes; flash phase and owner pens are live through the entry handoff.","initialization":"hud_snapshot_init after boot-stream retirement; hud_snapshot_capture_player sets HUD_PLAYER_VALID after all active-player bytes are copied; init_game_state and entry completion reset flash state","clobbers":"The provider exclusively owns $02A0-$02BD; The inactive record retains its most recently captured HUD values.","aliases":["HUD_ENTRY_SCORE_PHASE","HUD_ENTRY_SCORE_PENS"],"reference_modules":["resident-runtime","hud-word-helper","two-player-runtime"]}
; @audit {"id":"audio-active-page","kind":"scratch","symbol":"AUDIO_ACTIVE_PAGE","width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio foreground mapping","lifetime":"Initialized before resident audio can run.","initialization":"Cartridge bootstrap, disk sound detection, or direct resident entry","clobbers":"Retains the boot-selected audio page."}
; @audit {"id":"disk-sound-inventory","kind":"scratch","symbol":"DISK_BUILD_FLAG","width":16,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Disk boot sound inventory","lifetime":"Retained after boot; the inventory fields are defined when the flag is $5A.","initialization":"Disk loader publishes the inventory after final DSKCON read; cartridge bootstrap clears the flag.","clobbers":"The foreground leaves this block intact."}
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
HUD_ENTRY_SCORE_PHASE equ HUD_SHARED_BASE+27
HUD_ENTRY_SCORE_PENS equ HUD_SHARED_BASE+28
LIVES         equ $0023         ; reserve lives after the active player enters
MAX_RESERVE_LIVES equ 12        ; active life is additional to these HUD markers
STAGE         equ $0024         ; current stage, 1..255
DOTS_LEFT     equ $0025         ; remaining flowers in this stage
STAGE_PENDING equ $0026         ; nonzero requests a stage transition
HUD_X         equ $0027         ; HUD tile column scratch
HUD_Y         equ $0028         ; HUD tile row scratch
HUD_COLOR     equ $0029         ; palette index for digit rendering
HUD_BYTE      equ $002A         ; packed BCD / mask scratch
HUD_COUNT     equ $002B         ; byte/row loop scratch
HUD_WIDTH     equ $002C         ; packed-byte loop scratch
HUD_BCD_BYTE  equ $002D         ; preserved BCD byte during digit blits
HUD_BCD_COUNT equ $002E         ; packed BCD byte loop
BONUS_COLOR   equ $002F         ; global bonus colour, palette index
BONUS_TIMER   equ $0030         ; u16 frames remaining in current colour
ENTITY_COUNT  equ $0032         ; active entity-table record count
BONUS_LEFT    equ $0033         ; uncollected hearts and letters
RNG_STATE     equ $0034         ; u16 placement LFSR
RNG_ENTROPY   equ $BFFE         ; untouched game-state RAM sampled at cold start
ENTITY_X      equ $0036         ; entity/draw scratch
ENTITY_Y      equ $0037
ENTITY_TYPE   equ $0038
ENTITY_VARIANT equ $0039
DEATH_TIMER   equ $003A         ; death age plus initial-entry wait/padding sentinel
MULTIPLIER    equ $003B         ; score multiplier: 1,2,3,5
SPECIAL_BITS equ $003C         ; collected SPECIAL letters, bit per HUD position
EXTRA_BITS   equ $003D         ; collected EXTRA letters, bit per HUD position
ENTITY_PTR   equ $003E         ; u16 current entity record pointer
OBJ_SOURCE   equ $0040         ; u16 object-mask source pointer
OBJ_ROWS     equ $0042
OBJ_BYTES    equ $0043
OBJ_VALUE    equ $0044
OBJ_INDEX    equ $0045
OBJ_PRIMARY  equ $0046
OBJ_ACCENT   equ $0047
ENTITY_WORK  equ $0048         ; entity placement / loop scratch
ENTITY_TOTAL equ $0049         ; total records allocated this stage
BOX_TIMER    equ $004A         ; frames until next perimeter-box update
BOX_INDEX    equ $004B         ; clockwise perimeter position, 0..91
BOX_PHASE    equ $004C         ; 0=White-to-Green, 1=Green-to-White
DEATH_STATE  equ $004D         ; 0=alive, 1=shrink/wings, 2=angel, 3=blank, 4=game over
DEATH_FRAME  equ $004E         ; selected curated death frame
PLAYER_ANIM  equ $004F         ; walk animation phase 0,1,2,3
PLAYER_ANIM_TIMER equ $0050    ; Vbord countdown to next player frame
PICKUP_TIMER equ $0051         ; score-sprite hold; zero when inactive
PICKUP_FRAME equ $0052         ; 0=100, 1=300, 2=800
PICKUP_MULTIPLIER equ $0053    ; multiplier in force before this pickup
ENEMY_ANIM   equ $0054         ; first den enemy animation phase
ENEMY_TIMER  equ $0055         ; Vbord countdown to next enemy frame
TURN_SNAP    equ $0056         ; diagonal late-turn updates remaining, 0..3
TURN_OLD     equ $0057         ; direction being corrected during late turn
ENEMY_ACTIVE equ $0058         ; active enemy count, reduced by skull deaths
ENEMY_RELEASED equ $0059       ; total timer releases this stage
VEG_STATE    equ $005A         ; 0=dormant enemy, 1=vegetable, 2=collected
FREEZE_TIMER equ $005B         ; u16 enemy freeze countdown
ENEMY_WORK   equ $005D         ; banked enemy loop scratch
ENEMY_PTR    equ $005E         ; u16 banked enemy record pointer
ENEMY_CANDIDATE equ $007C      ; banked enemy direction probe
ENEMY_REVERSE equ $007D        ; banked enemy forbidden first choice
ENEMY_NEST_DIRTY equ $0060
ENEMY_MOVE   equ $0061
ENEMY_DEATH_LATCH equ $0062    ; 0=alive, 1=reset pending, 2=reset published
OBJ_CACHE_BASE equ $0063       ; u16 beginning of this entity's 128-byte record
PLAYER_OLD_FB equ $0067        ; framebuffer pointer owned by PLAYER_BG_PTR
PLAYER_ERASED equ $0069        ; nonzero after old player background is exposed
PLAYER_BG_VALID equ $006A      ; PLAYER_BG_PTR contains restorable pixels
PLAYER_COPY_ROWS equ $006E      ; save-under copy loop scratch
PLAYER_TICK_PENDING equ $006B  ; nonzero when next Vbord must update/render player
OBJ_CACHE_CURSOR equ $006C     ; u16 destination immediately after last cached op
GATE_COMPOSE_MODE equ $006F    ; 0=diagonal intermediate, 1=final gate state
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
RENDER_FLAGS   equ $007F       ; primary per-Vbord render intents
RENDER_FLAGS2  equ $0080       ; secondary per-Vbord render intents
RENDER_BOX_INDEX equ $0081     ; perimeter box snapshot
RENDER_BOX_COLOR equ $0082     ; perimeter colour snapshot
RENDER_LETTER_X equ $0083      ; zero=full selected word, nonzero=changed one-based column
RENDER_LETTER_Y equ $0084
RENDER_LETTER_COLOR equ $0085
ENEMY_OLD_VALID equ $0086      ; saved-background ownership before enemy mutation
ENEMY_RENDER_FLAGS equ $0087   ; bank-3 renderer intents
RENDER_GATE_ID equ $0088       ; first queued gate ID+1
RENDER_GATE_MODE equ $0089     ; first queued gate mode
PLAYER_BG_PTR equ $00A2        ; selected A/B player save-under buffer
INITIAL_ENTRY_STATE equ $00A0  ; live-only initial marker/maze-entry state
PLAYER_VISIBLE_ROWS equ $00A1  ; selected owner's saved visible player rows
; Audio-owned published snapshot; resident entry code reads, never writes.
AUDIO_MUSIC_PUBLISHED_BUSY equ $02D4
ENTRY_INACTIVE equ 0
ENTRY_WAIT_STAGE equ 1
ENTRY_WALKOUT equ 2
ENTRY_OFFSCREEN equ 3
ENTRY_MAZE_ENTRY equ 4
RENDER_GATE2_ID equ $008A      ; optional second gate ID+1
RENDER_GATE2_MODE equ $008B
RENDER_GATE_STYLE equ $008D
RENDER_GATE2_STYLE equ $008E
FB_FRONT_ID    equ $008F       ; 0=A ($30-$33), 1=B ($2C-$2F)
FB_BACK_ID     equ $0090
FB_RENDER_PENDING equ $0091
FB_COMMIT_SEQ  equ $0092       ; u16 successful Vbord commits
FB_SIM_SEQ     equ $0094       ; u16 committed logical epochs
FB_MISSED_COMMIT equ $0096     ; u16 Vbords without a ready back image
FB_RENDER_ACTIVE equ $0098
FB_WRITE_FRONT_FAULT equ $0099
FB_INIT_STATE  equ $009A       ; nonzero after cold A/B convergence
ENEMY_CAPTURE_DIRTY equ $009B  ; $FF all actors, otherwise per-slot bits
; Reserved page-$34 game-state byte after ENEMY_BG_RING ($A898-$A89B) and
; before the framebuffer ledgers.  This must not alias direct-page RING_BASE.
ENTITY_CACHE_COLOR equ $A89C   ; 0 invalid; 1..3 means shared caches coherent
PRES_MAGIC     equ $00A4       ; presentation state must be cold on cartridge boot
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
MAZE_STATE equ  $A000           ; writable 576-byte maze-cell copy (PAR5)
GATE_STATE equ  $A240           ; rotation state N/W/S/E; parity selects H/V bar
; @audit {"id":"enemy-pursuit","kind":"scratch","symbol":"AI_FLOW_FIELD","aliases":["AI_BFS_QUEUE","AI_BFS_HEAD","AI_BFS_TAIL","AI_CHASE_TIMER","AI_SEC_TICK","AI_RR_INDEX"],"width":169,"mapping":"physical-page-34","phases":["foreground"],"owner":"Resident Arcade enemy pursuit","initialization":"reset_enemy_state clears chase clocks and initializes all 121 cells to unvisited","lifetime":"One enemy lifecycle; low flow nibble remains readable during each sweep","clobbers":"Pursuit scheduler updates flow nibbles, bounded queue and chase clocks; gate rotation abandons the in-flight queue."}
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
NEXT_BONUS_BCD equ $A2FE
PLAYER_BG  equ  $A300           ; 128-byte saved background under player
ENTITY_TABLE equ $A380          ; twelve x/y/type/variant records
ENTITY_GATE_CACHE equ $B000     ; twelve 16x16 static overlays, 128 bytes each
GATE_ENTITY_LISTS equ $B600     ; 20 x 77-byte gate/entity replay records, ends $BC03
GATE_ENTITY_RECORD_SIZE equ 77  ; bounds/count + twelve {entity, cache, framebuffer} pointers
ENEMY_FB    equ $57EC          ; top-left at lower nest cell (12,12)
ENEMY_TABLE equ $A470          ; four 8-byte active enemy records
ENEMY_ZONE_BG equ $A490        ; 256-byte clean 16-by-32 nest background
ENEMY_ZONE_STAGE equ $1800     ; shared compact nest composition stage
; Immutable object colour/mask LUTs are resident in the bank-3 runtime tail
; at fixed low-RAM addresses, below ACTOR_STAGE. The enemy module has a
; build-verified 4-KiB bound and exact-address guard for this 80-byte block.
object_mask_lut equ $17A0
object_red_lut equ $17B0
object_yellow_lut equ $17C0
object_blue_lut equ $17D0
object_skull_lut equ $17E0
ENEMY_OLD_FB equ $A890
ENEMY_NORMAL_CURSOR equ $A89D
ENEMY_PENDING_TYPE equ $A89E
ENEMY_CACHE_TYPE equ $A89F
ENEMY_BG_RING equ $A898
FB_META_A   equ $A900          ; A framebuffer ownership ledger
FB_META_B   equ $AA00          ; B framebuffer ownership ledger
FBM_PLAYER_VALID equ 2
FBM_PLAYER_RESERVED equ 3
FBM_ANGEL_COL9_VALID equ 178    ; nonzero when active owner holds Angel 9th-col backup
FBM_ANGEL_COL9_BG equ 179       ; 16-byte backup for rows 0..15 of PLAYER_FB+8
; @audit {"id":"death-sparse-index","kind":"index","symbol":"DEATH_SPARSE_INDEX","requires_symbol":"DEATH_SPARSE_INDEX","producer":"death-sparse","domain":"Death frames 0..12 (16x16 right-aligned 1 px) and 13 (Angel 18x16 right-aligned 1 px)","encoding":"Fourteen 2-byte big-endian page-$39 stream addresses in boot-expanded page-$39 payload; sparse_blit_fb restores PAR5=$34","bounds":[40960,49151],"index_bytes":"DEATH_SPARSE_INDEX_BYTES","index_page":"DEATH_SPARSE_PAGE","stride":2}
        ifne    ADAPTIVE_RENDERING
DEATH_SPARSE_INDEX equ $B676
        else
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
entry   orcc    #$50            ; mask IRQ + FIRQ
        lds     #$1FFE          ; stack at top of low RAM page

        clra                    ; DP = $00, shared with bank-3 runtime
        tfr     a,dp

        ; --- Quiet legacy PIA interrupts ---
        clra
        sta     PIA1_CRA
        sta     PIA1_CRB
        sta     PIA2_CRA
        sta     PIA2_CRB
        lda     PIA1_DA
        lda     PIA1_DB
        lda     PIA2_DA
        lda     PIA2_DB

        ; Disk firmware hands off through $C002 with the executive PARs and
        ; loading IRQ already installed. Keep that MMU state active.
        lda     BOOT_FLAG
        cmpa    #$A5
        ifne COMPLETE_PROFILE
        beq     startup_gmc_entry
        endc
        lda     #%10101000
        sta     GIME_INIT0
        ifeq COMPLETE_PROFILE
        lda     BOOT_FLAG
        cmpa    #$A5
        beq     entry_ram_loaded
        endc
        sta     SAM_ROMRAM       ; plain-cart fallback selects TY=0
entry_ram_loaded

        ; --- Enter runtime from direct ROM or GMC-loaded RAM ---
        ; Direct fallback keeps TY=0. XRoar discards writes to the selected cartridge window,
        ; so the former same-address self-copy never populated phys $3E-$3F.
        ; PAR6=$3E keeps $C000-$DFFF cartridge-backed after MMU enable while
        ; the framebuffer and writable state use ordinary RAM pages below $3C.

startup_par_setup_entry
        ; --- Force executive PAR set ($FFA0-$FFA7) to be active ---
        clr     $FF91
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
        leax    par_table,pcr
startup_par_table_ready
        ldy     #PAR_EXEC
startup_par_register_base
        ldb     #8
startup_par_count_ready
parloop lda     ,x+
        sta     ,y+
startup_par_write_complete
        decb
        bne     parloop
startup_par_setup_complete

        ; --- Fast clock 1.78 MHz ---
        sta     SAM_FAST

startup_video_setup_entry
        ; --- Set up display (still blanked via CRES=11) ---
        lda     #%10000000      ; BP=1 (graphics)
        sta     GIME_VMODE

        lda     #$1F            ; VRES=00 HRES=111 CRES=11 (BLANKED)
        sta     GIME_VRES

        clr     GIME_BORDER     ; canonical Black outside the active framebuffer

        ; FB at phys $30 → physical address $060000.
        ;   Y18=1, Y17=1, Y16..Y3 = 0
        ;   V1 ($FF9D) = Y18..Y11 = %11000000 = $C0
        ;   V0 ($FF9E) = Y10..Y3  = $00
        lda     #$C0
        sta     GIME_VOFF1
        clr     GIME_VOFF0

        ; --- Init0 — turn on MMU + switch to hi-res. Display still blanked. ---
        ; %01101000 = COCO=0 MMU=1 ACVCIRQ=1 ACVCFIRQ=0 force-$FExx=1 SCS=0 ROMmap=00
startup_mmu_enable
        lda     #%01101000
        sta     GIME_INIT0
startup_mmu_enabled

; --- Load palette (16 entries) ---
        leax    palette_table,pcr
startup_palette_entry
        ldy     #PAL_BASE
        ldb     #16
palloop lda     ,x+
        sta     ,y+
        decb
        bne     palloop
startup_palette_complete

        ; --- Clear FB to palette idx 0 (black) ---
        ; 30720 bytes = 15360 STDs.
        ldx     #FB_VIRT
        ldd     #$0000
startup_clear_entry
clr_fb  std     ,x++
        cmpx    #FB_END
        blo     clr_fb
startup_clear_complete
        ifne COMPLETE_PROFILE
        clr     BOOT_FLAG       ; plain-cart entry owns the legacy video path
        clr     <$D4            ; PRES_HOLD_STATE
        clr     <BOOT_LOADING_OWNER
        endc
        lda     #AUDIO_RUNTIME_PAGE
        sta     AUDIO_ACTIVE_PAGE
        ifne COMPLETE_PROFILE
startup_gmc_entry
        endc

        ; Configure the joystick and seed the gameplay LFSR without creating
        ; gameplay state. The seed survives until the presentation director
        ; enters the first level or demo.
        lbsr    init_joystick
        ifne COMPLETE_PROFILE
        clr     MENU_REPEAT_DIR
        ldb     #3
        lbsr    presentation_key_service
        endc
        lbsr    read_joystick
        ldd     RNG_ENTROPY
        eora    JOY_X
        eorb    JOY_Y
        cmpd    #0
        bne     startup_seed_ready
        ldd     #$1D0F
startup_seed_ready
        std     RNG_STATE
        clr     MENU_DIFFICULTY
        clr     MENU_BONUS_LIFE
        ifne COMPLETE_PROFILE
        ldd     #0
        std     MENU_SKULL_MODE
        endc

        ; --- Presentation-safe framebuffer ownership ---
        ; Gameplay state is initialized by presentation_runtime when the level
        ; start screen expires. Boot must not render a gameplay frame before
        ; the attract map has been published.
        ifne    COMPLETE_PROFILE
        clr     PRES_MAGIC
        clr     PRES_HS_READY
        lda     #3
        sta     $EA
        lda     #1
        sta     $EB
        clr     $DF
        ldx     #PRES_HIGHSCORE_BASE
        ldy     #PRESENTATION_HIGHSCORE_COUNT
startup_score_row
        lda     #1
        sta     ,x+
        clr     ,x+
        clr     ,x+
        leau    asset_top_default_name,pcr
        ldb     #PRESENTATION_HIGHSCORE_NAME_BYTES
startup_top_name
        lda     ,u+
        sta     ,x+
        decb
        bne     startup_top_name
        leay    -1,y
        bne     startup_score_row
        inc     PRES_HS_READY
        jsr     hud_snapshot_init
        ldb     #1
        lbsr    tp_new_session
        endc
        clr     PLAYER_BG_VALID
        clra
        clrb
        std     PLAYER_FB
        std     ENEMY_BG_RING
        std     ENEMY_BG_RING+2
        ldd     #PLAYER_BG
        std     PLAYER_BG_PTR
        clr     ENEMY_OLD_VALID
startup_fb_init_entry
        jsr     FB_MODULE_INIT
startup_complete
        ifne COMPLETE_PROFILE
        tst     BOOT_FLAG
        bne     startup_irq_state
        endc

        ; --- Un-blank: 320×192×16 (CRES=10 + HRES=111 → 4bpp on this build) ---
        lda     #$1E
        sta     GIME_VRES

        ; --- IRQ handler at $FEF7 jump-table slot ---
        lda     #$7E            ; JMP extended
        sta     JT_IRQ
        ldd     #irq_handler
        std     JT_IRQ+1
        ifne COMPLETE_PROFILE
startup_irq_state
        endc

        clra
        clrb
        std     FRAMES
        clr     LAST_FRAME
        std     RENDER_FLAGS
        clr     RENDER_GATE_ID
        clr     RENDER_GATE2_ID
        clr     ENEMY_RENDER_FLAGS

        ifne ADAPTIVE_RENDERING
        jsr AD_RESET_EXEC
        lda #$FF
        sta AD_MODE_BYTE
        endc

        ifne COMPLETE_PROFILE
        tst     BOOT_FLAG
        beq     startup_enable_vbord
        inc     BOOT_LOADING_READY
        bra     startup_unmask_irq
startup_enable_vbord
        endc
        ; --- Enable Vbord ---
        lda     #%00001000
        sta     GIME_IRQEN
        lda     GIME_IRQEN
startup_unmask_irq
        andcc   #%11101111      ; unmask IRQ

;==============================================================================
; mainloop — sample every Vbord; advance two pixels every second Vbord.
;==============================================================================
        ifne ADAPTIVE_RENDERING
mainloop
        sync
        tst FB_RENDER_PENDING
        bne mainloop
        jsr AD_CLOCK_EXEC
        cmpd AD_LAST_TIME
        beq mainloop
        std AD_BEGIN_TIME
        stb LAST_FRAME
        jsr $1900
        beq ad_dispatch_active
        ; Cold presentation reads may leave PAR5 on $3A/$3B. Reset owns $34.
        lda #$34
        sta $FFA5
        jsr AD_RESET_EXEC
        lda PRES_MODE
        sta AD_MODE_BYTE
        bra mainloop
ad_dispatch_active
        lda PRES_MODE
        cmpa AD_MODE_BYTE
        beq ad_dispatch_work
        jsr adaptive_install_active
        jsr AD_RESET_EXEC
        lda PRES_MODE
        sta AD_MODE_BYTE
ad_dispatch_work
        jsr AD_WORK_EXEC
        bra mainloop
adaptive_install_active
        lda AUDIO_ACTIVE_PAGE
        sta $FFA5
        ldx #AUDIO_ADAPTIVE_STAGE
        ldu #$038F
        ldy #AUDIO_ADAPTIVE_CODE_BYTES
ad_install_loop
        lda ,x+
        sta ,u+
        leay -1,y
        bne ad_install_loop
        lda #$34
        sta $FFA5
        lda #3
        jmp AD_AUDIO_EXEC
        else
mainloop
        sync
        tst     FB_RENDER_PENDING
        bne     mainloop
        lda     FRAMES+1
        cmpa    LAST_FRAME
        beq     mainloop
        sta     LAST_FRAME
        jsr     $1900
        bne     mainloop
        lda     #1
        sta     FB_RENDER_ACTIVE
main_game_tick
        ifne    HIGHSCORE_TEST_PROFILE
        ; This historical profile cold-starts in name entry, not live play.
        else
        lda     INITIAL_ENTRY_STATE
        beq     main_game_tick_normal
        lbsr    player_animation_tick
        lbsr   initial_entry_tick
        ; Keep the existing two-commit/30 Hz schedule while the entrant owns
        ; the tick.  The state dispatcher above consumes a pending tick; an
        ; even committed epoch arms the next one before this render.
        lda     FB_SIM_SEQ+1
        anda    #$01
        bne     main_entry_render
        lda     #1
        sta     PLAYER_TICK_PENDING
main_entry_render
        ; Initial and replacement entries publish audio before the first pose.
        jsr     AUDIO_ENGINE_EXEC
        lbsr    render_frame
        bra     mainloop
        endc
main_game_tick_normal
        ; Keep every player restore/mutation/redraw at the front of Vbord.
        ; Logical movement remains 30 Hz, queued by the preceding even frame.
        lbsr    finish_gate_animation
        lbsr    player_animation_tick
        ; Publish the shared nest first so the player remains the final owner
        ; when the two regions overlap at the vegetable/spawner cell.
        lbsr    enemy_tick
        tst     PICKUP_TIMER
        beq     main_no_popup
        lbsr    pickup_tick
        tst     BONUS_LEFT
        beq     main_popup_render
        lbsr    bonus_color_tick
main_popup_render
        lbra    main_render
main_no_popup
        lda     DEATH_STATE
        bne     main_after_player
        tst     PLAYER_TICK_PENDING
        beq     main_after_player
        clr     PLAYER_TICK_PENDING
        lbsr    player_tick
        lbsr    enemy_collect
main_after_player
        ifne COMPLETE_PROFILE
        lbsr    check_bonus_life
        endc
        lda     DEATH_STATE
        bne     main_after_timers
        tst     BONUS_LEFT
        beq     main_bonus_exhausted
        lbsr    bonus_color_tick
main_bonus_exhausted
        tst     PICKUP_TIMER
        bne     main_after_timers ; collection onset holds the perimeter too
        lbsr    perimeter_timer_tick
main_after_timers
        lbsr    rng_next         ; stage placement depends on elapsed play time
        lda     DEATH_STATE
        beq     main_alive
main_death
        ; The perimeter release circuit is reset by the enemy death path and
        ; remains frozen until the replacement player has entered.
        lbsr    death_tick
          ifeq    HIGHSCORE_TEST_PROFILE
        tst     INITIAL_ENTRY_STATE
        bne     main_entry_render
          endc
        bra     main_render
main_alive
        lda     PICKUP_TIMER
        bne     main_render
        lda     FB_SIM_SEQ+1
        anda    #$01
        bne     main_render
phase4_before_tick
        lda     #1
        sta     PLAYER_TICK_PENDING
        lda     STAGE_PENDING
        beq     main_render
        lda     PRES_MODE
        cmpa    #MODE_DEMO
        bne     main_render
        ; The presentation dispatcher consumes a demo level completion.
main_render
        lbsr    render_frame
        lda     PRES_MODE
        cmpa    #MODE_DEMO
        beq     main_demo_input_owned
        lbsr    read_joystick
main_demo_input_owned
main_entry_audio
        jsr     AUDIO_ENGINE_EXEC
        lbra    mainloop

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
initial_entry_tick
        lda     INITIAL_ENTRY_STATE
        cmpa    #ENTRY_WAIT_STAGE
        beq     iet_wait_stage
        cmpa    #ENTRY_WALKOUT
        beq     iet_walkout
        cmpa    #ENTRY_OFFSCREEN
        beq     iet_offscreen
        cmpa    #ENTRY_MAZE_ENTRY
        lbeq    iet_maze_entry
        rts

iet_wait_stage
        ; The first dispatch must leave the marker count and actor untouched.
        clr     PLAYER_TICK_PENDING
        lda     RENDER_FLAGS
        bita    #RF_STAGE
        lbne    iet_done

        ; Nonzero means death already consumed this reserve; hold until the
        ; latest music publication is idle.  Zero begins fresh-game entry.
        tst     DEATH_TIMER
        bne     iet_wait_music

        ; The committed stage image is now the handoff boundary.  The
        ; rightmost marker and the entrant are one life unit.
        dec     LIVES
        tst     AUDIO_MUSIC_PUBLISHED_BUSY
        beq     marker_entry_begin
        inc     DEATH_TIMER
        rts
iet_wait_music
        tst     AUDIO_MUSIC_PUBLISHED_BUSY
        lbne    iet_done
        clr     DEATH_TIMER
; DOC-002 source-contract mirror contract marker_entry_begin profile=movement: Arm an already-consumed HUD marker departure (clamping reserves above 11 to slot 11), seed logical exit padding, and derive its full-width framebuffer address.
marker_entry_begin
        lda     LIVES
        cmpa    #MAX_RESERVE_LIVES-1
        bls     meb_slot_ok
        lda     #MAX_RESERVE_LIVES-1
meb_slot_ok
        jsr     life_marker_position
        lda     #80
        sta     DEATH_TIMER
        lbsr    hud_fb_address
        stx     PLAYER_FB
        lda     #DIR_EAST
        sta     PLAYER_DIR
        sta     PLAYER_FACE
        lda     #ENTRY_WALKOUT
        sta     INITIAL_ENTRY_STATE
        lda     RENDER_FLAGS
        ora     #RF_LIVES|RF_PLAYER
        sta     RENDER_FLAGS
        rts

iet_walkout
        tst     PLAYER_TICK_PENDING
        beq     iet_done
        clr     PLAYER_TICK_PENDING
        dec     DEATH_TIMER
        inc     PLAYER_FB+1    ; one packed byte = two pixels; HUD row is page aligned
        lda     PLAYER_FB+1
        cmpa    #160
        blo     iet_walkout_render
        ; Column 160 is x320. OFFSCREEN restores owner-local old histories
        ; without capturing or committing any new rectangle.
        lda     #ENTRY_OFFSCREEN
        sta     INITIAL_ENTRY_STATE
iet_walkout_render
        lda     RENDER_FLAGS
        ora     #RF_PLAYER
        sta     RENDER_FLAGS
        rts

iet_offscreen
        ; Count only accepted logical ticks, but inspect owner histories on
        ; every callback so restore completion cannot be skipped.
        tst     PLAYER_TICK_PENDING
        beq     iet_offscreen_owners
        clr     PLAYER_TICK_PENDING
        tst     DEATH_TIMER
        beq     iet_offscreen_owners
        dec     DEATH_TIMER
iet_offscreen_owners
        ; The selected BACK owner is restored by the renderer after this
        ; dispatch.  Transition only after both owner ledgers are invalid.
        lda     FB_META_A+FBM_PLAYER_VALID
        ora     FB_META_B+FBM_PLAYER_VALID
        bne     iet_done
        tst     DEATH_TIMER
        bne     iet_done
        lbsr    init_player
        clr     PLAYER_TICK_PENDING
        lda     #ENTRY_MAZE_ENTRY
        sta     INITIAL_ENTRY_STATE
        lda     RENDER_FLAGS
        ora     #RF_PLAYER
        sta     RENDER_FLAGS
        rts

iet_maze_entry
        lda     PLAYER_CELL_Y
        cmpa    #18
        beq     iet_final_wait
        tst     PLAYER_TICK_PENDING
        beq     iet_done
        clr     PLAYER_TICK_PENDING
        ldx     PLAYER_FB
        leax    -320,x
        stx     PLAYER_FB
        inc     PLAYER_STEP
        lda     PLAYER_STEP
        cmpa    #4
        blo     iet_maze_render
        clr     PLAYER_STEP
        dec     PLAYER_CELL_Y
iet_maze_render
        lda     RENDER_FLAGS
        ora     #RF_PLAYER
        sta     RENDER_FLAGS
iet_done
        rts
iet_final_wait
        ; The mainloop's FB_RENDER_PENDING gate permits this callback only
        ; after the final RF_PLAYER pose has been committed by the IRQ.
        tst     AUDIO_MUSIC_PUBLISHED_BUSY
        bne     iet_done
        ifne    COMPLETE_PROFILE
        tst     PRES_MODE
        bne     iet_enable_input
        ldd     HUD_ENTRY_SCORE_PENS
        cmpd    #COLOR_LIGHT_GREEN*$0101
        beq     iet_enable_input
        ; Let BACK publication settle both owners before gameplay can run.
        lda     #30
        sta     HUD_ENTRY_SCORE_PHASE
        rts
iet_enable_input
        clr     HUD_ENTRY_SCORE_PHASE
        clra
        clrb
        std     HUD_ENTRY_SCORE_PENS
        endc
        clr     INITIAL_ENTRY_STATE
        rts
        endc

;==============================================================================
; Phase 5 score, HUD, and no-enemy stage state.
;==============================================================================
init_game_state
        ifne COMPLETE_PROFILE
        ldx     #TP_INIT_GAME
        lbra    tp_call
        else
        ifne COMPLETE_PROFILE
        clr     HUD_PLAYER_VALID
        clr     HUD_ENTRY_SCORE_PHASE
        clr     HUD_ENTRY_SCORE_PENS
        clr     HUD_ENTRY_SCORE_PENS+1
        endc
        clr     FB_INIT_STATE
        clra
        clrb
        std     RENDER_FLAGS
        clr     RENDER_GATE_ID
        clr     RENDER_GATE2_ID
        clr     ENEMY_RENDER_FLAGS
        std     SCORE_BCD
        std     SCORE_BCD+2
        std     SPECIAL_BITS
        ifeq    COMPLETE_PROFILE
        std     HIGH_BCD+1
        endc
        lda     #3
        ldb     #1
        ifne COMPLETE_PROFILE
        tst     $A7             ; presentation context: zero is unattended demo
        beq     igs_defaults
        lda     $EA
        ldb     $EB
igs_defaults
        pshs    a
        lda     MENU_BONUS_LIFE
        sta     NEXT_BONUS_BCD
        puls    a
        endc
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
        lbsr    reload_box_timer
        clr     BOX_INDEX
        clr     BOX_PHASE
        endc
; DOC-002 source-contract mirror contract reset_bonus_colour profile=state: Initialize the level collectible cycle red for thirty scheduled ticks and invalidate its existing cache.
reset_bonus_colour
        lda     #COLOR_RED
        sta     BONUS_COLOR
        clr     ENTITY_CACHE_COLOR
        ldd     #30
        std     BONUS_TIMER
        rts

next_stage
        ifne COMPLETE_PROFILE
        clr     HUD_PLAYER_VALID
        endc
        clr     STAGE_PENDING
        inc     STAGE
        bne     ns_stage_valid
        inc     STAGE
ns_stage_valid
        lda     #MAZE_DOT_COUNT
        sta     DOTS_LEFT
        lda     #1
        sta     MULTIPLIER
        lbsr    reload_box_timer
        clr     BOX_INDEX
        clr     BOX_PHASE
        lbsr    init_maze_state
        lbsr    init_gate_state
        bsr     reset_bonus_colour
        lbsr    init_entities_live
        lbsr    init_player
        lbsr    init_enemy
        lda     RENDER_FLAGS
        ora     #RF_STAGE
        sta     RENDER_FLAGS
        rts

add_dot_score
        lda     MULTIPLIER
        sta     ENTITY_WORK
ads_ten_loop
        lda     SCORE_BCD+2
        adda    #$10            ; ten points
        daa
        sta     SCORE_BCD+2
        bcc     ads_ten_next
        lda     SCORE_BCD+1
        adca    #0
        daa
        sta     SCORE_BCD+1
        bcc     ads_ten_next
        lda     SCORE_BCD
        adca    #0
        daa
        sta     SCORE_BCD
ads_ten_next
        dec     ENTITY_WORK
        bne     ads_ten_loop
ads_copy_high
        ifeq    COMPLETE_PROFILE
        ldd     SCORE_BCD
        std     HIGH_BCD
        lda     SCORE_BCD+2
        sta     HIGH_BCD+2
        endc
        lda     RENDER_FLAGS
        ora     #RF_HUD
        sta     RENDER_FLAGS
        rts

add_bonus_score
        lda     BONUS_COLOR
        cmpa    #COLOR_RED
        beq     abs_red
        cmpa    #COLOR_YELLOW
        beq     abs_yellow
        lda     #1
        bra     abs_multiply
abs_yellow
        lda     #3
        bra     abs_multiply
abs_red
        lda     #8
abs_multiply
        ldb     MULTIPLIER
        mul
        stb     ENTITY_WORK
abs_hundred
        lda     SCORE_BCD+1
        adda    #$01
        daa
        sta     SCORE_BCD+1
        bcc     abs_next
        lda     SCORE_BCD
        adca    #0
        daa
        sta     SCORE_BCD
abs_next
        dec     ENTITY_WORK
        bne     abs_hundred
        ifeq    COMPLETE_PROFILE
        ldd     SCORE_BCD
        std     HIGH_BCD
        lda     SCORE_BCD+2
        sta     HIGH_BCD+2
        endc
        lda     RENDER_FLAGS
        ora     #RF_HUD
        sta     RENDER_FLAGS
        rts

apply_letter_pickup
        lda     BONUS_COLOR
        cmpa    #COLOR_RED
        beq     alp_special
        cmpa    #COLOR_YELLOW
        beq     alp_extra
        rts
alp_special
        lda     ENTITY_VARIANT
        leax    special_letter_bits,pcr
        ldb     a,x
        beq     alp_done
        orb     SPECIAL_BITS
        stb     SPECIAL_BITS
        cmpb    #$7F
        bne     alp_special_draw
        ifeq    COMPLETE_PROFILE
        clr     SPECIAL_BITS
        endc
        ifne    ADAPTIVE_RENDERING
        jsr     AD_SPECIAL_SCORE_EXEC
        else
        ifne    COMPLETE_PROFILE
        lda     #2
        sta     PRES_INTERMISSION
        else
        bsr     add_special_score
        endc
        endc
        inc     STAGE_PENDING
alp_special_draw
        ifne COMPLETE_PROFILE
        lda     ENTITY_VARIANT
        leax    special_letter_x,pcr
        ldb     a,x
        stb     RENDER_LETTER_X
        lda     #PRESENTATION_HUD_SPECIAL_PROGRESS_Y
        sta     RENDER_LETTER_Y
        lda     RENDER_FLAGS2
        ora     #RF2_LETTER
        sta     RENDER_FLAGS2
        rts                     ; shared refresh redraws earned SPECIAL progress
        else
        lda     ENTITY_VARIANT
        leax    special_letter_x,pcr
        ldb     a,x
        stb     HUD_X
        ifne COMPLETE_PROFILE
        lda     #PRESENTATION_HUD_SPECIAL_PROGRESS_Y
        else
        lda     #1
        endc
        sta     HUD_Y
        ifne COMPLETE_PROFILE
        lda     #TEXT_SPECIAL
        else
        lda     #COLOR_RED
        endc
        sta     HUD_COLOR
        lda     HUD_X
        sta     RENDER_LETTER_X
        lda     HUD_Y
        sta     RENDER_LETTER_Y
        lda     HUD_COLOR
        sta     RENDER_LETTER_COLOR
        lda     RENDER_FLAGS2
        ora     #RF2_LETTER
        sta     RENDER_FLAGS2
        rts
        endc
alp_extra
        lda     ENTITY_VARIANT
        leax    extra_letter_bits,pcr
        ldb     a,x
        beq     alp_done
        orb     EXTRA_BITS
        stb     EXTRA_BITS
        cmpb    #$1F
        bne     alp_extra_draw
        ifne    ADAPTIVE_RENDERING
        jsr     AD_EXTRA_COMPLETE_EXEC
        else
        ifne    COMPLETE_PROFILE
        lda     #1
        sta     PRES_INTERMISSION
        inc     STAGE_PENDING
        else
        clr     EXTRA_BITS
        ; LIVES counts reserve lives after the active player has entered.
        ; Saturate the reserve count before it wraps to zero.
        lda     LIVES
        cmpa    #$FF
        bhs     alp_extra_pending
        inc     LIVES
        lda     RENDER_FLAGS
        ora     #RF_LIVES
        sta     RENDER_FLAGS
alp_extra_pending
        inc     STAGE_PENDING
        endc
        endc
alp_extra_draw
        ifne COMPLETE_PROFILE
        lda     ENTITY_VARIANT
        leax    extra_letter_x,pcr
        ldb     a,x
        stb     RENDER_LETTER_X
        lda     #PRESENTATION_HUD_EXTRA_PROGRESS_Y
        sta     RENDER_LETTER_Y
        lda     RENDER_FLAGS2
        ora     #RF2_LETTER
        sta     RENDER_FLAGS2
        rts                     ; shared refresh redraws earned EXTRA progress
        else
        lda     ENTITY_VARIANT
        leax    extra_letter_x,pcr
        ldb     a,x
        stb     HUD_X
        ifne COMPLETE_PROFILE
        lda     #PRESENTATION_HUD_EXTRA_PROGRESS_Y
        else
        lda     #4
        endc
        sta     HUD_Y
        ifne COMPLETE_PROFILE
        lda     #TEXT_EXTRA
        else
        lda     #COLOR_YELLOW
        endc
        sta     HUD_COLOR
        lda     HUD_X
        sta     RENDER_LETTER_X
        lda     HUD_Y
        sta     RENDER_LETTER_Y
        lda     HUD_COLOR
        sta     RENDER_LETTER_COLOR
        lda     RENDER_FLAGS2
        ora     #RF2_LETTER
        sta     RENDER_FLAGS2
        endc
alp_done
        rts

        ifeq    ADAPTIVE_RENDERING
add_special_score
        lda     SCORE_BCD
        adda    #$10            ; 1.0 SPECIAL reward: 100,000 points
        daa
        sta     SCORE_BCD
        ifeq    COMPLETE_PROFILE
        ldd     SCORE_BCD
        std     HIGH_BCD
        lda     SCORE_BCD+2
        sta     HIGH_BCD+2
        endc
        lda     RENDER_FLAGS
        ora     #RF_HUD
        sta     RENDER_FLAGS
        rts
        endc

; @audit {"id":"multiplier-x","kind":"index","symbol":"PRESENTATION_MULTIPLIER_X_GRAPHIC","producer":"text-graphic","domain":"Final shared text/native graphic descriptor index","encoding":"8-bit graphic ID; generated after packing; never a stable numeric literal","bounds":[0,255]}
; @audit {"id":"multiplier-x-inactive","kind":"index","symbol":"PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC","producer":"text-graphic","domain":"Final shared text/native graphic descriptor index","encoding":"8-bit graphic ID; generated after packing; never a stable numeric literal","bounds":[0,255]}
draw_multiplier_hud
        ifne COMPLETE_PROFILE
        lda     GIME_PAR5
        pshs    a
        lda     PRES_SCREEN
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS
        beq     dmh_instructions
        lda     MULTIPLIER
        bra     dmh_value_ready
dmh_instructions
        lda     #1
dmh_value_ready
        sta     HUD_BCD_BYTE
        ldd     #(PRESENTATION_HUD_MULTIPLIER_X2_X*256+PRESENTATION_HUD_MULTIPLIER_X2_Y)
        std     HUD_X
        ldy     #PRESENTATION_HUD_MULTIPLIER_X2_DST
        lda     #2
        bsr     draw_multiplier_slot
        ldd     #(PRESENTATION_HUD_MULTIPLIER_X3_X*256+PRESENTATION_HUD_MULTIPLIER_X3_Y)
        std     HUD_X
        ldy     #PRESENTATION_HUD_MULTIPLIER_X3_DST
        lda     #3
        bsr     draw_multiplier_slot
        ldd     #(PRESENTATION_HUD_MULTIPLIER_X5_X*256+PRESENTATION_HUD_MULTIPLIER_X5_Y)
        std     HUD_X
        ldy     #PRESENTATION_HUD_MULTIPLIER_X5_DST
        lda     #5
        bsr     draw_multiplier_slot
        puls    a
        sta     GIME_PAR5
        rts
draw_multiplier_slot
        sta     HUD_BCD_COUNT
        lda     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE
        sta     HUD_COLOR
        ldb     HUD_BCD_BYTE
        cmpb    HUD_BCD_COUNT
        blo     dms_draw_inactive
        lda     #TEXT_MULTIPLIER
        sta     HUD_COLOR
; @audit-use {"id":"multiplier-x","symbol":"PRESENTATION_MULTIPLIER_X_GRAPHIC"}
        ldb     #PRESENTATION_MULTIPLIER_X_GRAPHIC
        bra     dms_draw
dms_draw_inactive
; @audit-use {"id":"multiplier-x-inactive","symbol":"PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC"}
        ldb     #PRESENTATION_MULTIPLIER_X_INACTIVE_GRAPHIC
dms_draw
        pshs    y
; DOC-002 source-contract mirror contract draw_multiplier_slot profile=render: Draw one generated multiplier field with gray X and value before it is earned and blue X and value once the player's multiplier reaches it.
        jsr     presentation_dispatch
        puls    y
        inc     HUD_X
        jmp     draw_recolored_map_tile
        else
        lda     MULTIPLIER
        cmpa    #2
        bne     dmh_legacy_draw
        deca
dmh_legacy_draw
        sta     HUD_X
        lda     #7
        sta     HUD_Y
        lda     #COLOR_BLUE
        sta     HUD_COLOR
        lbsr    draw_recolored_map_tile
        inc     HUD_X
        lbsr    draw_recolored_map_tile
        rts
        endc

; Indexed by object-mask number 0..11.
special_letter_bits
        fcb     0,0,$20,$08,$04,$10,$40,$02,0,$01,0,0
special_letter_x
        fcb     0,0,6,4,3,5,7,2,0,1,0,0
extra_letter_bits
        fcb     0,0,$10,0,$01,0,0,0,$08,0,$04,$02
extra_letter_x
        fcb     0,0,5,0,1,0,0,0,4,0,3,2

        ifeq ADAPTIVE_RENDERING
check_stage_clear
        tst     STAGE_PENDING
        bne     csc_done
        lda     DOTS_LEFT
        bne     csc_done
        lda     BONUS_LEFT
        bne     csc_done
        inc     STAGE_PENDING
csc_done
        rts
        endc

;==============================================================================
; draw_word_progress_hud
;
; Inputs: A selects SPECIAL/EXTRA; B is zero for a full redraw or the changed column
; Returns: A, B, X, Y, U, CC undefined
; Side effects: maps page $3D for the shared word painter, then restores PAR5
;==============================================================================
draw_word_progress_hud
        ifne COMPLETE_PROFILE
        pshs    a,b
        lda     GIME_PAR5
        pshs    a
        lda     #$3D
        sta     GIME_PAR5
        lda     1,s
        ldb     2,s
        jsr     HUD_WORD_EXEC
        puls    a
        sta     GIME_PAR5
        leas    2,s
        rts
        else
        lda     SPECIAL_BITS
        sta     HUD_BCD_BYTE
        lda     #1
        sta     HUD_X
dwph_special
        lsr     HUD_BCD_BYTE
        bcc     dwph_special_next
        lda     #COLOR_RED
        sta     HUD_COLOR
        lda     #1
        sta     HUD_Y
        lbsr    draw_recolored_map_tile
dwph_special_next
        inc     HUD_X
        lda     HUD_X
        cmpa    #8
        blo     dwph_special
        lda     EXTRA_BITS
        sta     HUD_BCD_BYTE
        lda     #1
        sta     HUD_X
dwph_extra
        lsr     HUD_BCD_BYTE
        bcc     dwph_extra_next
        lda     #COLOR_YELLOW
        sta     HUD_COLOR
        lda     #4
        sta     HUD_Y
        lbsr    draw_recolored_map_tile
dwph_extra_next
        inc     HUD_X
        lda     HUD_X
        cmpa    #6
        blo     dwph_extra
        rts
        endc

        ifne COMPLETE_PROFILE
hud_active_stage
        lda     PRES_SCREEN
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS
        beq     hud_instruction_stage
        lda     STAGE
        rts
hud_instruction_stage
        lda     #1
        rts
        endc

draw_hud
        ifne COMPLETE_PROFILE
; A selects HUD groups. On Instructions, nonzero B selects its generated
; event descriptor in X. Other callers redraw each selected group fully.
; Callers capture owner data before dispatch; this routine never edits it.
        pshs    a
        pshs    b
        lda     GIME_PAR5
        pshs    a
        lda     PRES_SCREEN
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS
        bne     dhu_group_fields
        tst     1,s
        bne     dhu_event_tiles
dhu_group_fields
draw_shared_hud equ draw_hud
        lda     2,s
        bita    #PRESENTATION_HUD_DRAW_PRIMARY
        beq     dhu_no_primary
        jsr     asset_draw_top_hud
        lda     #PRESENTATION_HUD_PART_VALUE_X
        sta     HUD_X
        lda     #PRESENTATION_HUD_PART_VALUE_Y
        sta     HUD_Y
        lda     #TEXT_PART
        sta     HUD_COLOR
        lbsr    hud_active_stage
        jsr     asset_draw_part_value
        bsr     draw_vegetable_hud
dhu_no_primary
        lda     2,s
        bita    #PRESENTATION_HUD_DRAW_SPECIAL|PRESENTATION_HUD_DRAW_EXTRA
        beq     dhu_no_words
        anda    #PRESENTATION_HUD_DRAW_SPECIAL|PRESENTATION_HUD_DRAW_EXTRA
        ldb     1,s
        jsr     draw_word_progress_hud
dhu_no_words
        lda     2,s
        bita    #PRESENTATION_HUD_DRAW_LIVES
        beq     dhu_no_lives
        jsr     draw_lives
dhu_no_lives
        lda     2,s
        bita    #PRESENTATION_HUD_DRAW_MULTIPLIER
        beq     dhu_shared_done
        jsr     draw_multiplier_hud
dhu_shared_done
        puls    a
        sta     GIME_PAR5
        puls    b
        puls    a
        rts
dhu_event_tiles
; X points to one generated instruction event. Read its typed descriptors
; before the dynamic tile dispatcher maps PAR5 to graphic data.
        ldy     8,x
        beq     dhu_shared_done
        ldb     10,x
        beq     dhu_event_single
        lda     11,x
        pshs    a,y
        leay    4,y
        jsr     dynamic_dispatch
        puls    b,y
        jsr     dynamic_dispatch
        bra     dhu_shared_done
dhu_event_single
        ldb     11,x
        jsr     dynamic_dispatch
        bra     dhu_shared_done
        else
        lda     #6
        sta     HUD_Y
        lda     #COLOR_LIGHT_GREEN
        sta     HUD_COLOR
        lda     #33
        sta     HUD_X
        ldu     #SCORE_BCD
        lbsr    draw_bcd_line
        lda     #13
        sta     HUD_Y
        lda     #COLOR_RED
        sta     HUD_COLOR
        lda     #33
        sta     HUD_X
        ldu     #HIGH_BCD
        lbsr    draw_bcd_line
        ldd     #$2701
        std     HUD_X
        lda     #COLOR_BLUE
        sta     HUD_COLOR
        lda     STAGE
dhu_mod10
        cmpa    #10
        blo     dhu_stage_digit
        suba    #10
        bra     dhu_mod10
dhu_stage_digit
        lbsr    draw_hud_digit
        endc
        ; Fall through: the vegetable renderer returns to draw_hud's caller.
        endc

; Display the stage vegetable at the destination generated from its authored
; marker (cell (33,3), sprite root (33,2)), followed by
; its four-digit 1000..9500 value at columns 36-39 on row 3.
draw_vegetable_hud
        ifne COMPLETE_PROFILE
        lbsr    hud_active_stage
        else
        lda     STAGE
        endc
        cmpa    #18
        bls     dvh_stage_ok
        lda     #18
dvh_stage_ok
        deca
        sta     ENTITY_WORK
        ifne ADAPTIVE_RENDERING
        ldx     #PRESENTATION_HUD_VEGETABLE_ICON_DST
        bsr     draw_vegetable_fb
        else
        ldb     #PACKED_SPRITE_SIZE
        mul
        leay    vegetable_sprites,pcr
        leay    d,y
        ldx     #PRESENTATION_HUD_VEGETABLE_ICON_DST
        leau    sprite_attr0_pairs,pcr
        lbsr    blit_packed_sprite
        endc

        ifne COMPLETE_PROFILE
        lda     ENTITY_WORK
        lsla
        leax    vegetable_values,pcr
        leax    a,x
        ldy     #PRESENTATION_HUD_VEGETABLE_VALUE_DST
        ldb     #TEXT_BONUS
        jmp     PRES_MODULE_DRAW_SCORE_SHORT
        else
        lda     ENTITY_WORK
        lsla
        leau    vegetable_values,pcr
        leau    a,u
        lda     #PRESENTATION_HUD_VEGETABLE_VALUE_X
        sta     HUD_X
        lda     #PRESENTATION_HUD_VEGETABLE_VALUE_Y
        sta     HUD_Y
        lda     #COLOR_GREEN
        sta     HUD_COLOR
        lda     #2
        sta     HUD_BCD_COUNT
        bra     dbl_byte
        endc

vegetable_values
        fdb     $1000,$1500,$2000,$2500,$3000,$3500
        fdb     $4000,$4500,$5000,$5500,$6000,$6500
        fdb     $7000,$7500,$8000,$8500,$9000,$9500

VEGETABLE_SPARSE_INDEX equ $AFB6
; Inputs: A = 0..17 vegetable index, X = BACK framebuffer destination.
; Preserves caller GIME_PAR5 across the temporary page-$39 sparse decode.
draw_vegetable_fb
        ldb     GIME_PAR5
        pshs    b
        ldb     #3
        mul
; @audit-use {"id":"vegetable-stage-index","symbol":"VEGETABLE_SPARSE_INDEX","requires_symbol":"VEGETABLE_SPARSE_INDEX"}
        ldu     #VEGETABLE_SPARSE_INDEX
        leau    d,u
        lda     #PRESENTATION_PAYLOAD_PAGE
        sta     GIME_PAR5
        ldu     1,u
        jsr     PRESENTATION_MODULE_DRAW
        puls    a
        sta     GIME_PAR5
        rts

        ifeq COMPLETE_PROFILE
draw_bcd_line
        lda     #3
        sta     HUD_BCD_COUNT
dbl_byte
        lda     ,u+
        sta     HUD_BCD_BYTE
        lsra
        lsra
        lsra
        lsra
        ifne COMPLETE_PROFILE
        jsr     draw_hud_digit
        else
        bsr     draw_hud_digit
        endc
        inc     HUD_X
        lda     HUD_BCD_BYTE
        anda    #$0F
        ifne COMPLETE_PROFILE
        jsr     draw_hud_digit
        else
        bsr     draw_hud_digit
        endc
        inc     HUD_X
        dec     HUD_BCD_COUNT
        bne     dbl_byte
        rts
        endc

; A=digit 0..9. HUD_X/HUD_Y/HUD_COLOR select destination and colour.
        ifne COMPLETE_PROFILE
draw_hud_digit equ asset_draw_hud_digit
draw_recolored_map_tile equ asset_draw_recolored_map_tile
draw_text_at_y equ asset_draw_text_at_y
        else

draw_hud_digit
        ldb     #HUD_DIGIT_SIZE
        mul
        leay    hud_digit_tiles,pcr
        bra     drmt_recolour

; Recolour the authored non-Black pixels at HUD_X,HUD_Y with HUD_COLOR.
draw_recolored_map_tile
        lda     HUD_Y
        ldb     #40
        mul
        addb    HUD_X
        adca    #0
        leay    screen_map,pcr
        ldb     d,y
        clra
        lslb
        rola
        lslb
        rola
        lslb
        rola
        lslb
        rola
        lslb
        rola
        leay    screen_tiles,pcr
drmt_recolour
        leay    d,y
        lda     HUD_Y
        ldb     #5
        mul
        tfr     b,a
        clrb
        addd    #FB_VIRT
        tfr     d,x
        clra
        ldb     HUD_X
        lslb
        rola
        lslb
        rola
        leax    d,x
        lda     #8
        sta     HUD_COUNT
dhd_row
        lda     #4
        sta     HUD_WIDTH
dhd_byte
        lda     ,y+
        sta     HUD_BYTE
        clra
        ldb     HUD_BYTE
        bitb    #$F0
        beq     dhd_low
        lda     HUD_COLOR
        lsla
        lsla
        lsla
        lsla
dhd_low
        bitb    #$0F
        beq     dhd_store
        ora     HUD_COLOR
dhd_store
        sta     ,x+
        dec     HUD_WIDTH
        bne     dhd_byte
        leax    156,x
        dec     HUD_COUNT
        bne     dhd_row
        rts

        endc

        ifne COMPLETE_PROFILE
; DOC-002 source-contract mirror contract asset_draw_part_value profile=render: Draw blank-or-hundreds followed by fixed two-digit part digits using existing immutable font tail.
asset_draw_part_value
        clrb
asset_part_hundreds
        cmpa    #100
        blo     asset_part_finish
        suba    #100
        incb
        bra     asset_part_hundreds
asset_part_finish
        jmp     asset_part_digits
        endc

draw_lives
        ifne COMPLETE_PROFILE
        clr     ENTITY_WORK
dl_marker
        lda     ENTITY_WORK
        jsr     life_marker_position
        lda     ENTITY_WORK
        ldb     PRES_SCREEN
        cmpb    #PRESENTATION_MAP_INSTRUCTIONS
        beq     dl_erase
        cmpa    LIVES
        bhs     dl_erase
        bsr     draw_life_marker
        bra     dl_next
dl_erase
        bsr     clear_life_marker
dl_next
        inc     ENTITY_WORK
        lda     ENTITY_WORK
        cmpa    #MAX_RESERVE_LIVES
        blo     dl_marker
        rts
        else
        clr     ENTITY_WORK
dl_marker
        lda     ENTITY_WORK
        lsla
        adda    #33
        sta     HUD_X
        lda     #21
        sta     HUD_Y
        lda     ENTITY_WORK
        cmpa    LIVES
        bhs     dl_erase
        bsr    draw_life_marker
        bra     dl_next
dl_erase
        bsr    clear_life_marker
dl_next
        inc     ENTITY_WORK
        lda     ENTITY_WORK
        cmpa    #3
        blo     dl_marker
        rts
        endc

clear_life_marker
        bsr     hud_fb_address
        lda     #16
        sta     HUD_COUNT
clm_row
        ldd     #0
        std     ,x++
        std     ,x++
        std     ,x++
        std     ,x++
        leax    152,x
        dec     HUD_COUNT
        bne     clm_row
        rts

; DOC-002 source-contract mirror contract hud_fb_address profile=render: Compute the framebuffer destination selected by HUD_X and HUD_Y.
hud_fb_address
        lda     HUD_Y
        ldb     #5
        mul
        tfr     b,a
        clrb
        addd    #FB_VIRT
        tfr     d,x
        clra
        ldb     HUD_X
        lslb
        rola
        lslb
        rola
        leax    d,x
        rts

draw_life_marker
        ifne COMPLETE_PROFILE
; The authored marker quarters exist only at the bottom-left HUD root.
; Read those fixed source cells while keeping each requested destination.
        ldb     screen_map+873
        bsr     draw_hud_tile
        inc     HUD_X
        ldb     screen_map+874
        bsr     draw_hud_tile
        dec     HUD_X
        inc     HUD_Y
        ldb     screen_map+913
        bsr     draw_hud_tile
        inc     HUD_X
        ldb     screen_map+914
        bsr     draw_hud_tile
        else
        bsr     draw_authored_hud_tile
        inc     HUD_X
        bsr     draw_authored_hud_tile
        dec     HUD_X
        inc     HUD_Y
        bsr     draw_authored_hud_tile
        inc     HUD_X
        bsr     draw_authored_hud_tile
        endc
        rts

        ifeq COMPLETE_PROFILE
draw_authored_hud_tile
        lda     HUD_Y
        ldb     #40
        mul
        addb    HUD_X
        adca    #0
        leay    screen_map,pcr
        ldb     d,y
        endc
draw_hud_tile
        stb     DRAW_TILE
        bsr     hud_fb_address
        ldb     DRAW_TILE
        lda     DRAW_TILE
        ldb     #32
        mul
        leay    screen_tiles,pcr
        leay    d,y
        lbsr    blit_tile
        rts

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
init_maze_state
        leax    maze_cells,pcr
        ldy     #MAZE_STATE
ims_copy
        lda     ,x+
        sta     ,y+
        cmpy    #MAZE_STATE+576
        blo     ims_copy
        rts

;==============================================================================
; Randomized stage objects. Each four-byte record is x,y,type,mask index.
;==============================================================================
init_entities
        ifne COMPLETE_PROFILE
        lda     <$A7             ; Level Start context: zero is unattended Demo
        beq     ie_setup
init_entities_live
        lda     MENU_SKULL_MODE
ie_setup
        sta     SKULLS_LEFT
        else
init_entities_live
        endc
        clr     ENTITY_TOTAL
        clr     ENTITY_CACHE_COLOR
        lda     #6
        sta     BONUS_LEFT
        ifne    FEAT011_FIXTURE
        ; Reserve cell (10,18) = index 442 ($01BA) for deterministic OBJECT_E.
        lda     MAZE_STATE+442
        anda    #$7F
        sta     MAZE_STATE+442
        dec     DOTS_LEFT
        endc
        lda     STAGE
        ldb     #2
        leax    ie_skull_thresholds,pcr
ie_quota
        cmpa    ,x+
        blo     ie_place_skulls
        incb
        cmpb    #6
        blo     ie_quota
ie_place_skulls
        tfr     b,a
        ifne COMPLETE_PROFILE
        tst     SKULLS_LEFT
        beq     ie_arcade
        sta     SKULLS_LEFT
        sta     ENTITY_TOTAL
        lslb
        lslb
        ldx     #ENTITY_TABLE
ie_reserve
        clr     ,x+
        decb
        bne     ie_reserve
        bra     ie_hearts
ie_arcade
        endc
        sta     ENTITY_WORK
ie_skull_loop
        lda     #ENTITY_SKULL
        ldb     #OBJECT_SKULL
        bsr     place_entity
        dec     ENTITY_WORK
        bne     ie_skull_loop
ie_hearts
        lda     #3
        sta     ENTITY_WORK
ie_heart_loop
        lda     #ENTITY_HEART
        ldb     #OBJECT_HEART
        bsr     place_entity
        dec     ENTITY_WORK
        bne     ie_heart_loop

        ; One letter from X/T/R.
        lbsr    rng_next
ie_xtr_mod
        cmpb    #3
        blo     ie_xtr_pick
        subb    #3
        bra     ie_xtr_mod
ie_xtr_pick
        leax    letter_xtr,pcr
        ldb     b,x
        lda     #ENTITY_LETTER
        bsr     place_entity

        ; One letter from S/P/C/I/L.
        lbsr    rng_next
ie_spcil_mod
        cmpb    #5
        blo     ie_spcil_pick
        subb    #5
        bra     ie_spcil_mod
ie_spcil_pick
        leax    letter_spcil,pcr
        ldb     b,x
        lda     #ENTITY_LETTER
        bsr     place_entity

        ifne    FEAT011_FIXTURE
        ; Non-release FEAT-011 fixture: deterministic OBJECT_E at cell (10,18).
        lda     #ENTITY_LETTER
        sta     ENTITY_TYPE
        lda     #OBJECT_E
        sta     ENTITY_VARIANT
        lda     #18
        sta     ENTITY_Y
        ldb     #10
        bsr     pe_coordinates
        ifeq    FEAT011_FIXTURE-1
        lda     #$7B
        sta     SPECIAL_BITS
        clr     EXTRA_BITS
        lda     #COLOR_RED
        else
        clr     SPECIAL_BITS
        lda     #$1E
        sta     EXTRA_BITS
        lda     #COLOR_YELLOW
        endc
        sta     BONUS_COLOR
        ldd     #$FFFF
        std     BONUS_TIMER
        else
        ; One letter from E/A.
        bsr     rng_next
        andb    #1
        leax    letter_ea,pcr
        ldb     b,x
        lda     #ENTITY_LETTER
        bsr     place_entity
        endc
        lda     ENTITY_TOTAL
        sta     ENTITY_COUNT
        lbsr    build_gate_entity_lists
        lbsr    erase_entity_footprints
        rts

ie_skull_thresholds
        fcb     2,5,9,18
letter_xtr
        fcb     OBJECT_X,OBJECT_T,OBJECT_R
letter_spcil
        fcb     OBJECT_S,OBJECT_P,OBJECT_C,OBJECT_I,OBJECT_L
letter_ea
        fcb     OBJECT_E,OBJECT_A

; A=entity type, B=object-mask index.
place_entity
        sta     ENTITY_TYPE
        stb     ENTITY_VARIANT
pe_retry
        bsr     rng_next
pe_reduce
        cmpd    #576
        blo     pe_candidate
        subd    #576
        bra     pe_reduce
pe_candidate
        tfr     d,y
        ldx     #MAZE_STATE
        leax    d,x
        lda     ,x
        bpl     pe_retry
        anda    #$7F
        sta     ,x
        dec     DOTS_LEFT

        clra
        clr     ENTITY_Y
        tfr     y,d
pe_row
        cmpd    #24
        blo     pe_coordinates
        subd    #24
        inc     ENTITY_Y
        bra     pe_row
pe_coordinates
        stb     ENTITY_X
        lda     ENTITY_TOTAL
        ldb     #4
        mul
        ldx     #ENTITY_TABLE
        leax    d,x
        lda     ENTITY_X
        sta     ,x+
        lda     ENTITY_Y
        sta     ,x+
        lda     ENTITY_TYPE
        sta     ,x+
        lda     ENTITY_VARIANT
        sta     ,x
        inc     ENTITY_TOTAL
        rts

rng_next
        ldd     RNG_STATE
        lsra
        rorb
        bcc     rn_store
        eora    #$B4
rn_store
        std     RNG_STATE
        rts

;==============================================================================
; Dynamic object drawing and the MAME-measured global colour cycle.
;==============================================================================
draw_entities
        ; Fall through to the common record loop. Transient stage mode skips
        ; sparse-cache writes after the shared object draw.
        clr     OBJ_ACCENT
de_normal
        ldx     #ENTITY_TABLE
        ldd     #ENTITY_GATE_CACHE
        std     OBJ_CACHE_BASE
        lda     ENTITY_COUNT
        beq     de_finish
        sta     ENTITY_WORK
de_loop
        stx     ENTITY_PTR
        lda     2,x
        beq     de_next
        tst     OBJ_ACCENT
        bne     de_colour
        lbsr    draw_entity_record
        bra     de_next
de_colour
        cmpa    #ENTITY_SKULL
        beq     de_next
        tst     OBJ_ACCENT
        bmi     de_rebind
        lda     ,x
        sta     ENTITY_X
        lda     1,x
        sta     ENTITY_Y
        cmpa    #10
        bne     de_colour_destination
        lda     ,x
        cmpa    #12
        beq     de_next
de_colour_destination
        bsr     entity_framebuffer
        ldu     OBJ_CACHE_BASE
        lbsr    replay_entity_overlay_common
        bra     de_next
entity_framebuffer
        lda     ENTITY_Y
        deca
        ldb     #5
        mul
        tfr     b,a
        clrb
        addd    #FB_VIRT
        tfr     d,x
        lda     ENTITY_X
        adda    #7
        lsla
        lsla
        leax    a,x
        rts
de_rebind
        ldu     OBJ_CACHE_BASE
        bsr     replay_entity_overlay_common
de_next
        ldx     ENTITY_PTR
        leax    4,x
        ldd     OBJ_CACHE_BASE
        addd    #128
        std     OBJ_CACHE_BASE
        dec     ENTITY_WORK
        bne     de_loop
de_finish
        tst     OBJ_ACCENT
        bmi     secc_store
        bne     de_colour_done
        ; A normal draw has rebuilt every live cache record, including skulls. Nest
        ; staging deliberately skips caches and therefore never establishes
        ; shared colour validity.
        tst     ENEMY_RENDER_FLAGS
        bmi     de_no_cache_validity
        lda     BONUS_COLOR
        sta     ENTITY_CACHE_COLOR
de_no_cache_validity
        lda     ENEMY_RENDER_FLAGS
        anda    #$7F
        sta     ENEMY_RENDER_FLAGS
de_colour_done
        rts

; Synchronize the shared sparse cache values once for the frozen logical
; BONUS_COLOR.  This runs after BACK owner preparation and before any pending
; or current cache/gate consumer.  Geometry, run headers, preserve masks and
; unused tail bytes remain unchanged.
; Inputs: shared game state and ENTITY_TABLE.
; Returns: registers/CC undefined; PAR5 remains the caller's game-state map.
sync_entity_cache_colour
        lda     ENTITY_CACHE_COLOR
        beq     secc_done              ; stage construction must build unknown geometry
        cmpa    BONUS_COLOR
        beq     secc_done
; Negative replay owns replicated colour and Y for its complete cache pass.
; @audit {"id": "cache-rebind-colour", "kind": "scratch", "symbol": "OBJ_VALUE", "width": 1, "mapping": "unbanked-direct-page", "phases": ["foreground"], "owner": "negative cache replay", "lifetime": "After colour replication through the complete negative replay pass; mode-exclusive with positive primary replay.", "initialization": "BONUS_COLOR replicated into both nibbles before de_normal", "clobbers": "Negative replay preserves OBJ_VALUE and Y; IRQ does not use this scratch and restores Y. Positive replay initializes OBJ_VALUE independently.", "alias_group": "foreground-obj-value", "alias_reason": "Sequential foreground render phases; each initializes OBJ_VALUE before use, no nesting or retained consumer, IRQ does not touch it."}
        lda     BONUS_COLOR
        sta     OBJ_VALUE
        lsla
        lsla
        lsla
        lsla
        ora     OBJ_VALUE
        sta     OBJ_VALUE
; @audit-use {"id":"primary-mask-table","symbol":"primary_preserve_table"}
        ldy     #primary_preserve_table
        lda     #$80
        sta     OBJ_ACCENT
        lbra    de_normal
secc_store
        lda     BONUS_COLOR
        sta     ENTITY_CACHE_COLOR
secc_done
        rts

; Shared iteration selects negative mode for rebinding every live bonus slot.
; Count/header/masks and unused tails are never rewritten.
; Shared colour kernel.  Primary replay enters with OBJ_ACCENT positive and
; returns a preserve mask in A while retaining the cached value in OBJ_VALUE.
; Cache rebinding enters with OBJ_ACCENT negative and returns the rebound
; value in A.  The compiled bonus/skull LUT guard justifies the bit tests.
; Callers select the operation before entering their per-byte loop.
; Distinct entries select existing-table rebinding or primary preserve masking.
rebind_cache_value
cache_colour_kernel
; A=cached value; Y=immutable table; OBJ_VALUE=colour replicated into nibbles.
; B/CC are scratch; retain X/Y/U and OBJ_VALUE. OBJ_PRIMARY is transient.
        tfr     a,b
        anda    #$CC
        sta     OBJ_PRIMARY
        tfr     b,a
        anda    #$33
        lda     a,y
        coma
        anda    OBJ_VALUE
        ora     OBJ_PRIMARY
        rts

; Input A=cached value, B=preserve mask, Y=primary_preserve_table.
; render_entity_colour owns Y through the complete primary replay.
; Output A=B=combined mask; OBJ_VALUE retains input; caller CMPA replaces flags.
primary_cache_mask
cck_primary
        sta     OBJ_VALUE
        anda    #$33
        orb     a,y
        tfr     b,a
        rts

; Project one cache record to the current BACK.  U points to the sparse slot
; and X to its eight-byte-wide native framebuffer destination. OBJ_ACCENT is
; the private mode byte: zero replays the full cached value, nonzero projects
; primary nibbles only.
; Apply one selected static entity's exact sparse original operations.  U is
; the precomputed cache pointer and X is the precomputed framebuffer base.
replay_gate_entity_overlay
        clr     OBJ_ACCENT

replay_entity_primary_overlay
replay_entity_overlay_common
        lda     ,u+
        beq     repco_done
        sta     OBJ_ROWS
repco_run
        ldb     ,u+
        cmpb    #$FF
        beq     repco_long_delta
        clra
        bra     repco_delta_ready
repco_long_delta
        ldd     ,u++
repco_delta_ready
        leax    d,x
        ldb     ,u+
        lbeq    cache_entity_overflow
        stb     OBJ_BYTES
        lda     OBJ_ACCENT
        beq     repco_full_pair
        bmi     repco_rebind_pair
repco_primary_pair
        ldb     ,u+
        lda     ,u+
        bsr     primary_cache_mask
        cmpa    #$FF
        beq     repco_primary_skip
        tfr     a,b
        comb
        andb    OBJ_VALUE
        stb     OBJ_PRIMARY
        anda    ,x
        ora     OBJ_PRIMARY
        sta     ,x
repco_primary_skip
        leax    1,x                  ; cursor advances for every cached pair
        dec     OBJ_BYTES
        bne     repco_primary_pair
        bra     repco_row_done
repco_rebind_pair
        ldb     ,u+
        lda     ,u+
        bsr     rebind_cache_value
        sta     -1,u
        dec     OBJ_BYTES
        bne     repco_rebind_pair
        bra     repco_row_done
repco_full_pair
        ldb     ,u+
        andb    ,x
        orb     ,u+
        stb     ,x+
        dec     OBJ_BYTES
        bne     repco_full_pair
repco_row_done
        dec     OBJ_ROWS
        bne     repco_run
repco_done
        rts

; Draw sparse primary-only colour updates through the common entity loop.  An
; affected upper nest record is omitted because enemy_render_impl owns its full
; clean base/current-clipped composition; lower records retain their writes.
render_entity_colour
        lda     #1
        sta     OBJ_ACCENT
; @audit-use {"id":"primary-mask-table","symbol":"primary_preserve_table"}
        ldy     #primary_preserve_table
        lbra    de_normal

; Placement changes MAZE_STATE before the objects are drawn. Restore each
; 16x16 footprint once so the authored flowers do not show through sprites.
erase_entity_footprints
        ldx     #ENTITY_TABLE
        lda     ENTITY_COUNT
        sta     ENTITY_WORK
eef_loop
        stx     ENTITY_PTR
        ldd     ,x
        tstb
        beq     eef_next        ; a never-placed reservation has no footprint
        std     ENTITY_X
        lbsr    restore_entity_footprint
        ldx     ENTITY_PTR
eef_next
        leax    4,x
        dec     ENTITY_WORK
        bne     eef_loop
        rts

draw_entity_record
        sta     ENTITY_TYPE
        ldd     ,x
        std     ENTITY_X
        lda     3,x
        sta     ENTITY_VARIANT
draw_entity_object
        lda     ENTITY_VARIANT
        ldb     #OBJECT_MASK_SIZE
        mul
        leay    object_masks,pcr
        leay    d,y
        sty     OBJ_SOURCE

        lda     ENTITY_TYPE
        cmpa    #ENTITY_SKULL
        bne     deo_bonus
        ; Skull collectibles are static white; BONUS_COLOR applies only to
        ; hearts and letters in the bonus-colour cycle.
        leau    object_skull_lut,pcr
        bra     deo_destination
deo_bonus
        lda     BONUS_COLOR
        cmpa    #COLOR_RED
        beq     deo_red
        cmpa    #COLOR_YELLOW
        beq     deo_yellow
        leau    object_blue_lut,pcr
        bra     deo_destination
deo_red
        leau    object_red_lut,pcr
        bra     deo_destination
deo_yellow
        leau    object_yellow_lut,pcr
deo_destination
        tst     ENEMY_RENDER_FLAGS
        bpl     deo_native
        lda     ENTITY_X
        cmpa    #12
        bne    deo_done
        lda     ENTITY_Y
        cmpa    #10
        beq     deo_zone_upper
        cmpa    #14
        bne    deo_done
        ldx     #ENEMY_ZONE_STAGE+248
        bra     deo_zone_source
deo_zone_upper
        ldx     #ENEMY_ZONE_STAGE
deo_zone_source
        lda     ENTITY_Y
        cmpa    #10
        bne     deo_zone_one_row
        ldy     OBJ_SOURCE
        leay    4,y
        sty     OBJ_SOURCE
        lda     #15
        bra     deo_zone_rows
deo_zone_one_row
        lda     #1
deo_zone_rows
        sta     OBJ_ROWS
        stu     OBJ_CACHE_LUT
        bra    ceo_row
deo_native
        lbsr    entity_framebuffer
        stx     OBJ_CACHE_CURSOR ; cache builder reuses this exact base
        bra     cache_entity_overlay
deo_done
        rts

; Store the original nontransparent destination operations as bounded sparse
; runs.  The record begins with a run count.  Each run is
; {delta-from-prior-cursor, length, preserve-mask, opaque-value...}; delta is
; one byte except $FF followed by a 16-bit delta.  A normal object produces
; 29..37 pairs in 10..12 row-bounded runs, so the 128-byte/entity allocation
; remains hard bounded while preserving both writes generated from every source
; byte.  The cache is refreshed with every normal draw/recolour.
; Inputs: U selected LUT; ENTITY_PTR and draw scratch. Returns: registers undefined.
; Side effects: writes one bounded sparse cache record for the current entity.
cache_entity_overlay
        ; Full drawing and bounded cache construction share one source pass.
        stu     OBJ_CACHE_LUT
        ldu     OBJ_CACHE_BASE
        clr     ,u
        leau    1,u
        lda     #127
        sta     OBJ_CACHE_REMAIN
        clr     OBJ_CACHE_RUN_LENGTH ; current run-length byte pointer, or zero
        clr     OBJ_CACHE_RUN_LENGTH+1

        lda     #16
        sta     OBJ_ROWS
ceo_row
        lda     #4
        sta     OBJ_BYTES
ceo_byte
        ldy     OBJ_SOURCE
        lda     ,y+
        sty     OBJ_SOURCE
        sta     OBJ_INDEX
        beq     ceo_empty_byte
        lsra
        lsra
        lsra
        lsra
        bsr     cache_entity_operation
        lda     OBJ_INDEX
        anda    #$0F
        bsr     cache_entity_operation
        bra     ceo_byte_done
ceo_empty_byte
        ; Two transparent nibbles close the run and advance two pixel pairs.
        leax    1,x
        lbsr    ceo_preserve
ceo_byte_done
        dec     OBJ_BYTES
        bne     ceo_byte
        clr     OBJ_CACHE_RUN_LENGTH ; runs are always row-bounded
        clr     OBJ_CACHE_RUN_LENGTH+1
        tst     ENEMY_RENDER_FLAGS
        bmi     ceo_next_row
        leax    152,x
ceo_next_row
        dec     OBJ_ROWS
        bne     ceo_row
        tst     ENEMY_RENDER_FLAGS
        bmi     deo_done
        tst     OBJ_CACHE_REMAIN ; secondary post-build capacity assertion
        bmi     cache_entity_overflow
        rts

cache_entity_overflow
        swi                         ; cache corruption must not be replayed
        rts

; A contains one original object-mask nibble and X its exact framebuffer
; destination.  Preserve=$FF is the only omitted operation.
; Inputs: A mask nibble, X destination, U cache write pointer. Returns: X next destination.
; Side effects: appends an exact nontransparent operation or terminates a run.
cache_entity_operation
        leay    object_mask_lut,pcr
        ldb     a,y
        cmpb    #$FF
        beq     ceo_preserve
        pshs    b
        ldy     OBJ_CACHE_LUT
        lda     a,y
        sta     OBJ_VALUE
        andb    ,x
        orb     OBJ_VALUE
        stb     ,x
        tst     ENEMY_RENDER_FLAGS
        bmi     ceo_zone_written
        tst     OBJ_CACHE_RUN_LENGTH
        bne     ceo_pair

        ; Begin a run at X.  Cursor is immediately after the prior cached
        ; operation, or the entity's precomputed framebuffer pointer initially.
        tfr     x,d
        subd    OBJ_CACHE_CURSOR
        tsta
        bne     ceo_long_delta
        cmpb    #$FF
        beq     ceo_long_delta
        pshs    d
        lda     OBJ_CACHE_REMAIN
        suba    #2
        bcs     cache_entity_overflow
        sta     OBJ_CACHE_REMAIN
        puls    d
        stb     ,u+
        clr     ,u+
        bra     ceo_run_header_done
ceo_long_delta
        pshs    d
        lda     OBJ_CACHE_REMAIN
        suba    #4
        bcs     cache_entity_overflow
        sta     OBJ_CACHE_REMAIN
        puls    d
        pshs    d
        lda     #$FF
        sta     ,u+
        puls    d
        std     ,u++
        clr     ,u+
ceo_run_header_done
        inc     [OBJ_CACHE_BASE]
        leau    -1,u
        stu     OBJ_CACHE_RUN_LENGTH
        leau    1,u
ceo_pair
        lda     OBJ_CACHE_REMAIN
        suba    #2
        bcs     cache_entity_overflow
        sta     OBJ_CACHE_REMAIN
        puls    b
        stb     ,u+
        lda     OBJ_VALUE
        sta     ,u+
        inc     [OBJ_CACHE_RUN_LENGTH]
        leax    1,x
        stx     OBJ_CACHE_CURSOR
        rts
ceo_zone_written
        puls    b
        leax    1,x
        rts
ceo_preserve
        clr     OBJ_CACHE_RUN_LENGTH
        clr     OBJ_CACHE_RUN_LENGTH+1
        leax    1,x
        rts

bonus_color_tick
        ldd     BONUS_TIMER
        subd    #1
        std     BONUS_TIMER
        bne     bct_done
        lda     BONUS_COLOR
        cmpa    #COLOR_BLUE
        beq     bct_to_red
        cmpa    #COLOR_RED
        beq     bct_to_yellow
        lda     #COLOR_BLUE
        sta     BONUS_COLOR
        ldd     #420
        bra     bct_redraw
bct_to_red
        lda     #COLOR_RED
        sta     BONUS_COLOR
        ldd     #30
        bra     bct_redraw
bct_to_yellow
        lda     #COLOR_YELLOW
        sta     BONUS_COLOR
        ldd     #150
bct_redraw
        std     BONUS_TIMER
        lda     RENDER_FLAGS2
        ora     #RF2_COLOUR
        sta     RENDER_FLAGS2
        lda     PICKUP_TIMER
        bne     bct_entities
        tst     PLAYER_ERASED
        bne     bct_player_marked
        ldd     PLAYER_FB
        std     PLAYER_OLD_FB
        lbsr    expose_player_background
bct_player_marked
        lda     RENDER_FLAGS
        ora     #RF_PLAYER
        sta     RENDER_FLAGS
        bra     bct_done
bct_entities
        ; RF2_COLOUR carries the replayable sparse path; RF_ENTITIES remains
        ; reserved for pickup/skull/full-stage cleanup owners.
bct_done
        rts

; Advance the 92-box release circuit at the current part cadence.
perimeter_timer_tick
        dec     BOX_TIMER
        bne     ptt_done
        bsr    reload_box_timer
        bsr    perimeter_box_coordinates
        lda     BOX_PHASE
        beq     ptt_green
        lda     #COLOR_WHITE
        bra     ptt_draw
ptt_green
        lda     #5              ; COLOR_GREEN
ptt_draw
        sta     RENDER_BOX_COLOR
        lda     BOX_INDEX
        sta     RENDER_BOX_INDEX
        lda     RENDER_FLAGS
        ora     #RF_BOX
        sta     RENDER_FLAGS
        inc     BOX_INDEX
        lda     BOX_INDEX
        cmpa    #92
        blo     ptt_done
        clr     BOX_INDEX
        lda     BOX_PHASE
        eora    #1
        sta     BOX_PHASE
        lbsr    enemy_release
ptt_done
        rts

; Round Easy and Demo parts up after dividing by two, then use the arcade
; $35E3 thresholds for both curves.
reload_box_timer
        lda     STAGE
        ldb     PRES_MODE
        cmpb    #MODE_DEMO
        beq     rbt_easy
        tst     MENU_DIFFICULTY
        beq     rbt_curve
rbt_easy
        lsra
        adca    #0
rbt_curve
        ldb     #9
        cmpa    #2
        blo     rbt_store
        subb    #3
        cmpa    #5
        blo     rbt_store
        subb    #3
rbt_store
        stb     BOX_TIMER
        rts

; Publish the reset timer state immediately. State reset alone leaves the old
; Green progress visible until the new circuit eventually reaches each tile.
reset_perimeter_visual
        clr     BOX_INDEX
        lda     RENDER_FLAGS2
        ora     #RF2_PERIM_RESET
        sta     RENDER_FLAGS2
        rts

; Index 0 is the thirteenth top box from the left.  Continue clockwise.
perimeter_box_coordinates
        lda     BOX_INDEX
        cmpa    #12
        bhs     pbc_right
        adda    #12
        sta     TEST_X
        clr     TEST_Y
        rts
pbc_right
        suba    #12
        cmpa    #23
        bhs     pbc_bottom
        sta     TEST_Y
        inc     TEST_Y
        lda     #23
        sta     TEST_X
        rts
pbc_bottom
        suba    #23
        cmpa    #23
        bhs     pbc_left
        nega
        adda    #22
        sta     TEST_X
        lda     #23
        sta     TEST_Y
        rts
pbc_left
        suba    #23
        cmpa    #22
        bhs     pbc_top_left
        nega
        adda    #22
        sta     TEST_Y
        clr     TEST_X
        rts
pbc_top_left
        suba    #22
        sta     TEST_X
        clr     TEST_Y
        rts

; Redraw an authored perimeter tile, replacing White pixels only.  Pink inner
; borders and Black separators remain unchanged.
; @audit {"id": "perimeter-colour", "kind": "scratch", "symbol": "OBJ_VALUE", "width": 1, "mapping": "unbanked-direct-page", "phases": ["foreground"], "owner": "perimeter tile renderer", "lifetime": "After prepare_cell_tile returns until draw_perimeter_box returns; high-nibble replacement colour, including zero-match tiles. No caller retains it.", "initialization": "HUD_COLOR shifted four times before the row loop", "clobbers": "No nested calls in the loop; framebuffer IRQ does not use OBJ_VALUE or HUD_COLOR. Other render operations initialize their own scratch after return.", "alias_group": "foreground-obj-value", "alias_reason": "Sequential foreground render phases; each initializes OBJ_VALUE before use, no nesting or retained consumer, IRQ does not touch it."}
draw_perimeter_box
        lda     TEST_Y
        ldb     #40
        mul
        addb    TEST_X
        adca    #0
        addd    #8
        leay    screen_map,pcr
        ldb     d,y
        lbsr    prepare_cell_tile
        lda     HUD_COLOR
        lsla
        lsla
        lsla
        lsla
        sta     OBJ_VALUE
        lda     #8
        sta     HUD_COUNT
dpb_row
        lda     #4
        sta     HUD_WIDTH
dpb_byte
        lda     ,y+
        sta     HUD_BYTE
        anda    #$F0
        cmpa    #$60
        bne     dpb_low
        lda     HUD_BYTE
        anda    #$0F
        ora     OBJ_VALUE
        sta     HUD_BYTE
dpb_low
        lda     HUD_BYTE
        anda    #$0F
        cmpa    #COLOR_WHITE
        bne     dpb_store
        lda     HUD_BYTE
        anda    #$F0
        ora     HUD_COLOR
        sta     HUD_BYTE
dpb_store
        lda     HUD_BYTE
        sta     ,x+
        dec     HUD_WIDTH
        bne     dpb_byte
        leax    156,x
        dec     HUD_COUNT
        bne     dpb_row
        rts

;==============================================================================
; init_gate_state
;
; Inputs: none
; Returns: A, B, X, Y, CC undefined
; Side effects: copies 20 captured initial states to GATE_STATE.
;==============================================================================
init_gate_state
        leax    maze_gates,pcr
        ldy     #GATE_STATE
        ldb     #MAZE_GATE_COUNT
igs_loop
        lda     2,x
        sta     ,y+
        leax    3,x
        decb
        bne     igs_loop
        rts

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
init_joystick
        clr     PIA1_CRA        ; select PIA1 PA direction register
        clr     PIA1_DA         ; all PA bits input, including comparator PA7
        clr     PIA1_CRB        ; select PIA1 PB direction register
        ldd     #$FF34
        std     PIA1_DB         ; PB output DDR, then data/CB2-low control
        stb     PIA1_CRA        ; data register, static CA2 low: right X

        clr     PIA2_CRA        ; select PIA2 PA direction register
        lda     #$FC
        sta     PIA2_DA         ; PA7-PA2 are the six-bit DAC
        lda     #$04            ; data-register access
        sta     PIA2_CRA
        clr     PIA2_CRB
        ldd     #$3480          ; analog mux enabled, centred DAC value
        sta     PIA2_CRB
        stb     PIA2_DA
        rts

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
init_player
        ldd     #$0C16
        std     PLAYER_CELL_X
        clr     PLAYER_DIR      ; initially face and move north
        clr     PLAYER_FACE
        clr     PLAYER_STEP
        clr     TURN_SNAP
        lda     #DIR_NONE
        sta     JOY_DIR
        sta     PLAYER_WANT
        clr     PLAYER_MANUAL
        clr     GATE_ANIM_ID
        ldd     #$89EC          ; final anchor $75EC plus 32 entrance pixels
        std     PLAYER_FB
        rts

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
read_joystick
        ifne    INPUT_JOYSTICK
        lda     #$34            ; static CA2 low: right X
        sta     PIA2_CRB        ; break analog route before selecting joystick
        sta     PIA1_CRA
        sta     PIA1_CRB        ; selector 0 = right joystick
        bsr     joy_read_axis
        stb     JOY_X
        lda     #$3C            ; static CA2 high: right Y
        sta     PIA1_CRA
        bsr     joy_read_axis
        stb     JOY_Y
        lda     #$80
        sta     PIA2_DA
        else
        ifne COMPLETE_PROFILE
        lda     #8              ; RIGHT action bit, then LEFT
        bsr     keyboard_read_axis
        stb     JOY_X
        lda     #2              ; DOWN action bit, then UP
        bsr     keyboard_read_axis
        stb     JOY_Y
        else
        lda     #$BF            ; PB6 right, then PB5 left; row PA3
        bsr     keyboard_read_axis
        stb     JOY_X
        lda     #$EF            ; PB4 down, then PB3 up; row PA3
        bsr     keyboard_read_axis
        stb     JOY_Y
        lda     #$FF            ; release keyboard columns, preserve CA2/CB2
        sta     PIA1_DB
        endc
        endc

        lda     JOY_X
        suba    #32
        bpl     rj_x_abs
        nega
rj_x_abs
        sta     JOY_DX
        lda     JOY_Y
        suba    #32
        bpl     rj_y_abs
        nega
rj_y_abs
        sta     JOY_DY

        lda     #DIR_NONE
        sta     JOY_DIR
        lda     JOY_DX
        cmpa    JOY_DY
        blo     rj_vertical
        cmpa    #8              ; centred dead zone
        bls     rj_done
        lda     JOY_X
        cmpa    #32
        blo     rj_west
        lda     #DIR_EAST
        bra     rj_request
rj_west
        lda     #DIR_WEST
        bra     rj_request
rj_vertical
        lda     JOY_DY
        cmpa    #8
        bls     rj_done
        lda     JOY_Y
        cmpa    #32
        blo     rj_north
        lda     #DIR_SOUTH
        bra     rj_request
rj_north
        lda     #DIR_NORTH
rj_request
        ifne    COMPLETE_PROFILE
        ; A wake-only sample reports direction without controlling the player.
        pshs    a
        lda     $028D
        bita    #$40
        puls    a
        beq     rj_gameplay_request
        sta     JOY_DIR
        bra     rj_done
rj_gameplay_request
        endc
        ; Transfer owns facing and manual state; axes still sample normally.
        tst     INITIAL_ENTRY_STATE
        bne     rj_done
        ; Preserve automatic north until the center-stop clears PLAYER_DIR.
        ldb     PLAYER_MANUAL
        orb     PLAYER_DIR
        beq     rj_done
        sta     JOY_DIR
        sta     PLAYER_WANT      ; buffer turns across intermediate steps
        sta     PLAYER_FACE      ; facing follows live input even when blocked
        lda     #1
        sta     PLAYER_MANUAL
rj_done
        rts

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
joy_read_axis
        clrb
jra_loop
        stb     PIA2_DA
        lda     PIA1_DA
        bpl     jra_refine      ; PA7 clear: DAC reached analog voltage
        addb    #8
        bcc     jra_loop
        ldb     #$FC
        bra     jra_done
jra_refine
        subb    #4              ; test the skipped midpoint
        bcc     jra_refine_test
        clrb
        bra     jra_done
jra_refine_test
        stb     PIA2_DA
        lda     PIA1_DA
        bpl     jra_done
        addb    #4
jra_done
        lsrb
        lsrb
        rts
        else
; A = positive-key column mask. Next lower column is its opposing key.
; B = 0,32,64 for negative, neutral (including both held), positive.
; X/Y/U remain untouched; only keyboard data registers are accessed.
keyboard_read_axis
        ifne COMPLETE_PROFILE
        ldb     #32
        bita    $0296
        beq     kra_negative
        addb    #32
kra_negative
        lsra
        bita    $0296
        beq     kra_done
        subb    #32
kra_done
        rts
        else
        ldb     #32
        sta     PIA1_DB
        pshs    a
        lda     PIA1_DA
        bita    #$08
        bne     kra_negative
        addb    #32
kra_negative
        puls    a
        asra                    ; move active-low column right, filling with 1
        sta     PIA1_DB
        lda     PIA1_DA
        bita    #$08
        bne     kra_done
        subb    #32
kra_done
        rts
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
player_tick
        tst     PLAYER_ERASED
        bne     pt_snapshot_ready
        ldd     PLAYER_FB
        std     PLAYER_OLD_FB
        clr     PLAYER_ERASED
pt_snapshot_ready
        ifne COMPLETE_PROFILE
        lbsr    skull_tick
        endc
pt_alive
        lda     PLAYER_MANUAL
        beq     pt_input_active  ; preserve automatic entrance movement
        lda     JOY_DIR
        cmpa    #DIR_NONE
        lbeq    pt_draw          ; neutral stops immediately without losing buffered turn
pt_input_active
        lda     TURN_SNAP
        lbne    pt_snap_advance
        lda     PLAYER_STEP
        lbeq    pt_at_center
        lda     PLAYER_MANUAL
        lbeq    pt_advance       ; preserve the automatic entrance movement
        lda     PLAYER_WANT      ; arcade request persists through neutral input
        cmpa    PLAYER_DIR
        lbeq    pt_advance
        eora    #2              ; opposite directions differ by bit 1
        cmpa    PLAYER_DIR
        bne     pt_try_late_turn
        lda     PLAYER_WANT
        sta     PLAYER_FACE
        lda     #4
        suba    PLAYER_STEP
        sta     PLAYER_STEP
        lda     PLAYER_DIR      ; rebase against the old direction's target
        beq     pt_rebase_north
        cmpa    #DIR_EAST
        beq     pt_rebase_east
        cmpa    #DIR_SOUTH
        beq     pt_rebase_south
        dec     PLAYER_CELL_X
        bra     pt_reversed
pt_rebase_north
        dec     PLAYER_CELL_Y
        bra     pt_reversed
pt_rebase_east
        inc     PLAYER_CELL_X
        bra     pt_reversed
pt_rebase_south
        inc     PLAYER_CELL_Y
pt_reversed
        lda     PLAYER_WANT
        sta     PLAYER_DIR
        lbra    pt_advance
pt_try_late_turn
        lda     PLAYER_WANT
        lbsr    can_move         ; test from the last aligned cell; may turn gate
        bcs     pt_begin_late_turn
        ; A rejected current-cell turn may be legal at the next center.  Keep
        ; the preview read-only until the old-axis move reaches step 3.
        lda     PLAYER_CELL_X
        sta     TEST_X
        lda     PLAYER_CELL_Y
        sta     TEST_Y
        lda     PLAYER_DIR
        sta     TEST_DIR
        lbsr    cm_step_test
        lda     PLAYER_WANT
        sta     TEST_DIR
        lbsr    cm_admit_from_test
        lbcc    pt_draw
        pshs    b
        ldb     PLAYER_STEP
        cmpb    #3
        puls    b
        lbne    pt_advance
        tsta
        lbeq    pt_advance
        lbsr    cm_commit
        lbra    pt_advance
pt_begin_late_turn
        lda     PLAYER_DIR
        sta     TURN_OLD
        lda     PLAYER_STEP
        sta     TURN_SNAP
        clr     PLAYER_STEP
        lda     PLAYER_WANT
        sta     PLAYER_DIR
        sta     PLAYER_FACE
        lbra    pt_draw          ; arcade shows the new face before diagonal snap
pt_at_center
        lda     PLAYER_MANUAL
        bne     pt_choose_direction
        lda     PLAYER_CELL_X
        cmpa    #12
        bne     pt_choose_direction
        lda     PLAYER_CELL_Y
        cmpa    #18
        bne     pt_choose_direction
        lda     #DIR_NONE
        sta     PLAYER_DIR
        sta     PLAYER_WANT
        lbra    pt_draw
pt_choose_direction
        lda     PLAYER_WANT
        cmpa    #DIR_NONE
        beq     pt_check_active
        lbsr    can_move
        bcc     pt_blocked_request
        lda     PLAYER_WANT
        sta     PLAYER_DIR
        sta     PLAYER_FACE
        bra     pt_check_active
pt_blocked_request
        lda     #DIR_NONE
        sta     PLAYER_DIR
        lbra    pt_draw
pt_check_active
        lda     PLAYER_DIR
        cmpa    #DIR_NONE
        lbeq    pt_draw
        lbsr    can_move
        bcs     pt_advance
        lda     #DIR_NONE
        sta     PLAYER_DIR
        lbra    pt_draw

pt_snap_advance
        ldx     PLAYER_FB
        lda     TURN_OLD
        beq     pt_snap_from_north
        cmpa    #DIR_EAST
        beq     pt_snap_from_east
        cmpa    #DIR_SOUTH
        beq     pt_snap_from_south
        leax    1,x              ; reverse old West movement
        bra     pt_snap_new_axis
pt_snap_from_north
        leax    320,x
        bra     pt_snap_new_axis
pt_snap_from_east
        leax    -1,x
        bra     pt_snap_new_axis
pt_snap_from_south
        leax    -320,x
pt_snap_new_axis
        lda     PLAYER_DIR
        beq     pt_snap_north
        cmpa    #DIR_EAST
        beq     pt_snap_east
        cmpa    #DIR_SOUTH
        beq     pt_snap_south
        leax    -1,x
        bra     pt_snap_store
pt_snap_north
        leax    -320,x
        bra     pt_snap_store
pt_snap_east
        leax    1,x
        bra     pt_snap_store
pt_snap_south
        leax    320,x
pt_snap_store
        stx     PLAYER_FB
        inc     PLAYER_STEP
        dec     TURN_SNAP
        bra     pt_draw

pt_advance
        ldx     PLAYER_FB
        lda     PLAYER_DIR
        beq     pt_north
        cmpa    #DIR_EAST
        beq     pt_east
        cmpa    #DIR_SOUTH
        beq     pt_south
        leax    -1,x
        bra     pt_store_fb
pt_north
        leax    -320,x
        bra     pt_store_fb
pt_east
        leax    1,x
        bra     pt_store_fb
pt_south
        leax    320,x
pt_store_fb
        stx     PLAYER_FB
        inc     PLAYER_STEP
        lda     PLAYER_STEP
        cmpa    #4
        blo     pt_draw
        clr     PLAYER_STEP
        lda     PLAYER_DIR
        beq     pt_cell_north
        cmpa    #DIR_EAST
        beq     pt_cell_east
        cmpa    #DIR_SOUTH
        beq     pt_cell_south
        dec     PLAYER_CELL_X
        bra     pt_arrived
pt_cell_north
        dec     PLAYER_CELL_Y
        bra     pt_arrived
pt_cell_east
        inc     PLAYER_CELL_X
        bra     pt_arrived
pt_cell_south
        inc     PLAYER_CELL_Y
pt_arrived
        ifne COMPLETE_PROFILE
        lbsr    skull_tick
        endc
        lbsr    check_entity_pickup
        lda     DEATH_STATE
        bne     pt_draw
        lbsr    eat_dot
pt_draw
        lda     DEATH_STATE
        bne     pt_done
        lda     PICKUP_TIMER
        bne     pt_done
        lda     RENDER_FLAGS
        ora     #RF_PLAYER
        sta     RENDER_FLAGS
pt_done
        rts

; Restore the old player rectangle only when another renderer must mutate the
; maze beneath it during this tick. Ordinary movement remains off-screen.
expose_player_background
        tst     PLAYER_ERASED
        bne     epb_done
        inc     PLAYER_ERASED
epb_done
        rts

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
player_cell_offset
        lda     #24
        ldb     PLAYER_CELL_Y
        mul
        addb    PLAYER_CELL_X
        adca    #0
        rts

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
can_move
        sta     TEST_DIR
        lda     PLAYER_CELL_X
        sta     TEST_X
        lda     PLAYER_CELL_Y
        sta     TEST_Y

        bsr     cm_admit_from_test
        bcc     cm_adapter_done
        tsta
        beq     cm_adapter_done
        lbsr    cm_commit
        orcc    #$01            ; queue_gate_render does not preserve carry
cm_adapter_done
        rts

;==============================================================================
; cm_admit_from_test
;
; Inputs: TEST_X/Y is an origin cell center; TEST_DIR is a cardinal request.
; Returns: C set when admitted; A=0 means no gate action, A=1..4 means the
;          new gate state is A-1; B is animation style when A is nonzero.
; Side effects: TEST_*, GATE_ID, GATE_X and GATE_Y scratch only.
;==============================================================================
cm_admit_from_test
        lbsr    cm_step_test
cm_bounds
        lda     TEST_X
        cmpa    #MAZE_WIDTH
        lbhs    cm_blocked
        lda     TEST_Y
        cmpa    #MAZE_HEIGHT
        lbhs    cm_blocked
        lbsr    test_cell_offset
        leax    maze_gate_owner,pcr
        lda     d,x
        lbeq    cm_regular
        deca
        sta     GATE_ID
        ldb     #3
        mul
        leax    maze_gates,pcr
        leax    d,x
        lda     ,x
        sta     GATE_X
        lda     1,x
        sta     GATE_Y
        ldx     #GATE_STATE
        ldb     GATE_ID
        lda     b,x

        ; Both corridors parallel to the current bar remain open.  The four
        ; states retain rotation direction, but collision depends on parity.
        bita    #1
        bne     cm_check_vertical_passages
        lda     TEST_X
        cmpa    GATE_X
        bne     cm_try_rotate
        lda     TEST_Y
        suba    GATE_Y
        cmpa    #1
        beq     cm_pass_horizontal
        cmpa    #$FF
        bne     cm_try_rotate
        bra     cm_pass_horizontal
cm_check_vertical_passages
        lda     TEST_Y
        cmpa    GATE_Y
        bne     cm_try_rotate
        lda     TEST_X
        suba    GATE_X
        cmpa    #1
        beq     cm_pass_vertical
        cmpa    #$FF
        bne     cm_try_rotate
        bra     cm_pass_vertical

cm_pass_horizontal
        lda     TEST_DIR
        lsra
        bcc     cm_try_rotate
        lbra    cm_allowed

cm_pass_vertical
        lda     TEST_DIR
        lsra
        bcs     cm_try_rotate
        lbra    cm_allowed

cm_try_rotate
        ; Rotation requires a perpendicular push on a gate endpoint.
        ldx     #GATE_STATE
        ldb     GATE_ID
        lda     b,x
        tfr     a,b
        eorb    TEST_DIR
        bitb    #1
        bne     cm_blocked
        bita    #1
        bne     cm_vertical_bar
        lda     TEST_Y
        cmpa    GATE_Y
        bne     cm_blocked
        lda     TEST_X
        cmpa    GATE_X
        blo     cm_set_west
        bhi     cm_set_east
        bra     cm_blocked
cm_set_west
        ldb     TEST_DIR
        lsrb
        eorb    #1
        lda     #2              ; committed state 1, encoded as action 2
        bra     cm_admitted
cm_set_east
        ldb     TEST_DIR
        lsrb
        lda     #4              ; committed state 3, encoded as action 4
        bra     cm_admitted

        ; A vertical bar rotates only when a horizontal move pushes an end.
cm_vertical_bar
        lda     TEST_X
        cmpa    GATE_X
        bne     cm_blocked
        lda     TEST_Y
        cmpa    GATE_Y
        blo     cm_set_north
        bhi     cm_set_south
        bra     cm_blocked
cm_set_north
        ldb     TEST_DIR
        lsrb
        lda     #1              ; committed state 0, encoded as action 1
        bra     cm_admitted
cm_set_south
        ldb     TEST_DIR
        lsrb
        eorb    #1
        lda     #3              ; committed state 2, encoded as action 3
        bra     cm_admitted

cm_regular
        bsr    test_cell_offset
        leax    maze_nav,pcr
        ldb     d,x
        leax    cm_entry_masks,pcr
        lda     TEST_DIR
        andb    a,x             ; target must admit the reciprocal direction
        beq     cm_blocked
cm_allowed
        clra
cm_admitted
        orcc    #$01
        rts
cm_blocked
        andcc   #$FE
        rts

; Inputs: A=deferred gate action (new state + 1), B=animation style,
;         GATE_ID=gate index.
; Side effects: commits gate state/style and queues the existing redraw.
cm_commit
        stb     GATE_ANIM_STYLE
        deca
        ldx     #GATE_STATE
        ldb     GATE_ID
        sta     b,x
        ; Discard the working sweep. The chooser rechecks live legality
        ; before using a direction from the last completed sweep.
        clr     AI_BFS_HEAD
        clr     AI_BFS_TAIL
        lda     GATE_ID
        inca
        sta     GATE_ANIM_ID
        clr     GATE_COMPOSE_MODE
        lbra    queue_gate_render

cm_entry_masks
        fcb     $04,$08,$01,$02 ; requested N/E/S/W enters through S/W/N/E

; Move TEST_X/Y one cell along TEST_DIR without inspecting world state.
cm_step_test
        ldb     TEST_DIR
        lsrb
        bcs     cm_step_horizontal
        bne     cm_step_south
        dec     TEST_Y
        rts
cm_step_south
        inc     TEST_Y
        rts
cm_step_horizontal
        bne     cm_step_west
        inc     TEST_X
        rts
cm_step_west
        dec     TEST_X
        rts

;==============================================================================
; test_cell_offset
;
; Inputs: TEST_X, TEST_Y
; Returns: D = row-major maze offset; CC undefined
;==============================================================================
test_cell_offset
        lda     #24
        ldb     TEST_Y
        mul
        addb    TEST_X
        adca    #0
        rts

;==============================================================================
; draw_gate
;
; Inputs: A = gate ID, 0..19
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: restores contextual background, overlays this gate, then
;              re-overlays an intersecting neighbouring gate if present.
;==============================================================================
draw_gate
        bsr    restore_gate_background
        lda     GATE_ID
        lbsr    draw_gate_overlay
        leax    gate_redraw_neighbors,pcr
        ldb     GATE_ID
        lda     b,x
        beq     dg_done
        deca
        lbsr    draw_gate_overlay
dg_done
        rts

;==============================================================================
; draw_all_gates
;
; Inputs: GATE_STATE
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: replaces authored gate pixels with canonical runtime overlays
;==============================================================================
draw_all_gates
        clr     GATE_ID
dag_loop
        lda     GATE_ID
        pshs    a
        bsr    draw_gate
        puls    a
        inca
        sta     GATE_ID
        cmpa    #MAZE_GATE_COUNT
        blo     dag_loop
        rts

;==============================================================================
; repair_settled_entity_gates
;
; Inputs: GATE_ENTITY_LISTS, current pending gate IDs
; Returns: registers and condition codes undefined
; Side effects: redraws associated settled gate unions into current BACK;
;               leaves pending/current gate intents for later composition
;==============================================================================
repair_settled_entity_gates
        clr     GATE_COPY_COUNT
rseg_gate
        lda     GATE_COPY_COUNT
        ldb     #GATE_ENTITY_RECORD_SIZE
        mul
        addd    #GATE_ENTITY_LISTS
        tfr     d,y
        lda     4,y
        beq     rseg_next
        lda     GATE_COPY_COUNT
        inca
        cmpa    RENDER_GATE_ID
        beq     rseg_next
        cmpa    RENDER_GATE2_ID
        beq     rseg_next
        cmpa    GATE_ANIM_ID
        beq     rseg_next
        lda     GATE_COPY_COUNT
        bsr    draw_gate
rseg_next
        inc     GATE_COPY_COUNT
        lda     GATE_COPY_COUNT
        cmpa    #MAZE_GATE_COUNT
        blo     rseg_gate
        rts

; Restore the seven contextual cells without drawing dynamic gate art.
restore_gate_background
        sta     GATE_ID
        ldb     #3
        mul
        leax    maze_gates,pcr
        leax    d,x
        lda     ,x
        sta     GATE_X
        lda     1,x
        sta     GATE_Y

        leau    gate_background_index,pcr
        ldb     GATE_ID
        lda     b,u
        ldb     #7
        mul
        leau    gate_background_tiles,pcr
        leau    d,u
        leax    gate_cross_offsets,pcr
        lda     #7
        sta     DRAW_COUNT
dg_restore
        lda     GATE_X
        adda    ,x+
        sta     TEST_X
        lda     GATE_Y
        adda    ,x+
        sta     TEST_Y
        ldb     ,u+
        pshs    x,u
        lbsr    draw_cell_tile
        puls    x,u
        dec     DRAW_COUNT
        bne     dg_restore
        rts

;==============================================================================
; draw_gate_overlay
;
; Inputs: A = gate ID, 0..19
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: transparently overlays five active gate-art tiles.
;==============================================================================
draw_gate_overlay
        sta     GATE_ID
        ldb     #3
        mul
        leax    maze_gates,pcr
        leax    d,x
        lda     ,x
        sta     GATE_X
        lda     1,x
        sta     GATE_Y

        ldx     #GATE_STATE
        ldb     GATE_ID
        lda     b,x
        ldb     #15
        mul
        leax    gate_state_tiles,pcr
        leax    d,x
        lda     #5
        sta     DRAW_COUNT
dg_tiles
        lda     GATE_X
        adda    ,x+
        sta     TEST_X
        lda     GATE_Y
        adda    ,x+
        sta     TEST_Y
        ldb     ,x+
        pshs    x
        lbsr    draw_cell_overlay
        puls    x
        dec     DRAW_COUNT
        bne     dg_tiles
        rts

; Draw one arcade diagonal intermediate over a gate-free background.
draw_gate_diagonal
        ifeq    PERSISTENT_FB
        lbsr    restore_gate_background
        ldd     GATE_X
        pshs    d
        leax    gate_redraw_neighbors,pcr
        ldb     GATE_ID
        lda     b,x
        beq     dgd_no_neighbor
        deca
        lbsr    draw_gate_overlay
dgd_no_neighbor
        puls    d
        std     GATE_X
        lda     RENDER_GATE_ID
        deca
        sta     GATE_ID
        lda     RENDER_GATE_STYLE
        ldb     #21
        mul
        leax    gate_diagonal_tiles,pcr
        leax    d,x
        lda     #7
        sta     DRAW_COUNT
dgd_tile
        lda     GATE_X
        adda    ,x+
        sta     TEST_X
        lda     GATE_Y
        adda    ,x+
        sta     TEST_Y
        ldb     ,x+
        pshs    x
        lbsr    draw_cell_tile
        puls    x
        dec     DRAW_COUNT
        bne     dgd_tile
        lbsr    draw_gate_entities
        rts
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
draw_gate_transition
        lda     RENDER_GATE_ID
        deca
        sta     GATE_ID
        ldb     #3
        mul
        leax    maze_gates,pcr
        leax    d,x
        ldd     ,x
        std     GATE_X

        lda     GATE_Y
        ldb     #5
        mul
        tfr     b,a
        clrb
        addd    #FB_VIRT
        tfr     d,x
        lda     GATE_X
        adda    #8
        lsla
        lsla
        leax    a,x

        ldu     #GATE_STATE
        ldb     GATE_ID
        lda     b,u
        anda    #1
        tst     GATE_COMPOSE_MODE
        bne     dgt_final
        lsla
        adda    RENDER_GATE_STYLE
        bra     dgt_index
dgt_final
        adda    #4
dgt_index
        lsla
        tfr     a,b
        lda     #GATE_TRANSITION_PAGE
        sta     PAR_EXEC+5
        ldu     #GATE_TRANSITION_PAYLOAD
        ldd     b,u
        leau    d,u

        ldd     ,u++
        leax    d,x
        bra     dgt_length
dgt_token
        ldb     ,u+
        cmpb    #$FF
        beq     dgt_done
        tstb
        beq     dgt_extended
        abx
dgt_length
        ldb     ,u+
dgt_store
        lda     ,u+
        sta     ,x+
        decb
        bne     dgt_store
        bra     dgt_token
dgt_extended
        ldd     ,u++
        leax    d,x
        bra     dgt_length
dgt_done
        lda     #$34
        sta     PAR_EXEC+5
        lbsr    draw_gate_entities
        rts

; Called from bank-3 projection with U at the target framebuffer ledger.
; Carry set means a sole queued gate was promoted to current render intents;
; clear leaves the generic projection path selected.
; Inputs: U framebuffer metadata. Returns: registers undefined.
; Side effects: promotes the pending gate-only worklist for normal background
; composition after collectible/entity redraw.
framebuffer_project_gate_only
        lda     FBM_PENDING_INTENTS,u
        ora     FBM_PENDING_INTENTS+1,u
        ora     FBM_PENDING_INTENTS+8,u
        ora     FBM_PENDING_INTENTS+11,u
        bne     fpg_no
        lda     FBM_PENDING_INTENTS+9,u
        beq     fpg_no
        ldd     FBM_PENDING_INTENTS+9,u
        tst     RENDER_GATE_ID
        bne     fpg_second
        std     RENDER_GATE_ID
        stb     RENDER_GATE_MODE
        lda     FBM_PENDING_INTENTS+14,u
        sta     RENDER_GATE_STYLE
        bra     fpg_ready
fpg_second
        std     RENDER_GATE2_ID
        stb     RENDER_GATE2_MODE
        lda     FBM_PENDING_INTENTS+14,u
        sta     RENDER_GATE2_STYLE
fpg_ready
        andcc   #$FE
        rts
fpg_no
        orcc    #$01
        rts

; Complete the pending one-Vbord diagonal frame before this frame's movement.
finish_gate_animation
        lda     GATE_ANIM_ID
        beq     fga_done
        lda     #1
        sta     GATE_COMPOSE_MODE
        bsr    queue_gate_render
        clr     GATE_ANIM_ID
fga_done
        rts

queue_gate_render
        lda     RENDER_GATE_ID
        bne     qgr_second
        lda     GATE_ANIM_ID
        sta     RENDER_GATE_ID
        lda     GATE_COMPOSE_MODE
        sta     RENDER_GATE_MODE
        lda     GATE_ANIM_STYLE
        sta     RENDER_GATE_STYLE
        rts
qgr_second
        lda     GATE_ANIM_ID
        sta     RENDER_GATE2_ID
        lda     GATE_COMPOSE_MODE
        sta     RENDER_GATE2_MODE
        lda     GATE_ANIM_STYLE
        sta     RENDER_GATE2_STYLE
        rts

; Bank 3 maps a hidden framebuffer before calling this renderer. The visible
; GIME source remains untouched until bank 3 publishes completed rows.
gate_render_hidden
        ifeq    PERSISTENT_FB
        tst     PLAYER_BG_VALID
        beq     grh_gate
        lbsr    restore_player
grh_gate
        tst     GATE_COMPOSE_MODE
        bne     grh_final
        lda     RENDER_GATE_ID
        deca
        lbsr    draw_gate_diagonal
        bra     grh_player
grh_final
        lbsr    restore_gate_diagonal_dots
        lda     RENDER_GATE_ID
        deca
        lbsr    draw_gate
        lbsr    draw_entities
grh_player
        lbsr    draw_player
        rts
        else
        rts                         ; persistent final uses draw_gate_transition
        endc

; Restore the two dot cells overwritten by the selected diagonal style.
restore_gate_diagonal_dots
        lda     RENDER_GATE_ID
        deca
        ldb     #3
        mul
        leax    maze_gates,pcr
        leax    d,x
        ldd     ,x
        std     GATE_X
        lda     RENDER_GATE_STYLE
        lsla
        lsla
        leax    gate_diagonal_dot_offsets,pcr
        leax    a,x
        lda     #2
        sta     DRAW_COUNT
rgdd_cell
        lda     GATE_X
        adda    ,x+
        sta     TEST_X
        lda     GATE_Y
        adda    ,x+
        sta     TEST_Y
        pshs    x
        lbsr    test_cell_offset
        ldx     #MAZE_STATE
        lda     d,x
        bpl     rgdd_clean
        ldb     #MAZE_DOT_TILE
        bra     rgdd_draw
rgdd_clean
        ldb     #MAZE_CLEAN_TILE
rgdd_draw
        lbsr    draw_cell_tile
        puls    x
        dec     DRAW_COUNT
        bne     rgdd_cell
        rts

; Build immutable per-stage replay records for each gate's visual union.
; Record: start/end bounds, count, then up to twelve stable
; {entity-table pointer, native-overlay pointer, framebuffer pointer} triples.
; The entity type remains live: a collected entity skips its precomputed triple.
; Inputs: stage entity table and maze gate data. Returns: registers undefined.
; Side effects: builds all 20 bounded gate/entity association records.
build_gate_entity_lists
        ifne COMPLETE_PROFILE
        ldx     #TP_BUILD_GATE_LISTS
        lbra    tp_call
        else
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
        leax    maze_gates,pcr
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
        leax    gate_redraw_neighbors,pcr
        ldb     GATE_ID
        lda     b,x
        beq     bgel_scan
        deca
        ldb     #3
        mul
        leax    maze_gates,pcr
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
        lda     ,x
        cmpa    GATE_START_X
        blo     bgel_next
        deca
        cmpa    GATE_END_X
        bhi     bgel_next
        lda     1,x
        cmpa    GATE_START_Y
        blo     bgel_next
        deca
        cmpa    GATE_END_Y
        bhi     bgel_next
        inc     GATE_COPY_COUNT
        ; Entity-table pointer is stable for the stage.
        stx     ,y++
        ; U walks the fixed 128-byte cache slots in entity-table order.
        stu     ,y++
        pshs    u
        ; FB_VIRT + (entity_y - 1) * 160 + (entity_x + 7) * 4.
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
        puls    u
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
        endc

;==============================================================================
; draw_gate_entities
;
; Inputs: RENDER_GATE_ID = gate ID+1; ENTITY_TABLE/ENTITY_COUNT
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: restores cached static objects intersecting the restored
;               current-gate plus visual-neighbour union.
;==============================================================================
draw_gate_entities
        lda     RENDER_GATE_ID
        deca
        ldb     #GATE_ENTITY_RECORD_SIZE
        mul
        addd    #GATE_ENTITY_LISTS
        tfr     d,y
        ldd     ,y
        std     GATE_START_X
        ldd     2,y
        std     GATE_END_X
        lda     4,y
        sta     ENTITY_WORK
        beq     dge_done
        leay    5,y
dge_loop
        ldx     ,y++
        lda     2,x
        beq     dge_skip
        ldu     ,y++
        ldx     ,y++
        lbsr    replay_gate_entity_overlay
        bra     dge_next
dge_skip
        leay    4,y
dge_next
        dec     ENTITY_WORK
        bne     dge_loop
dge_done
        rts

; Apply one selected static entity's exact sparse original operations.  U is
; the precomputed cache pointer and X is the precomputed framebuffer base.
; Transparent nibbles are absent, matching draw_entity_object exactly.
; Inputs: U sparse cache record, X framebuffer base. Returns: registers undefined.
; Side effects: replays exact cached preserve-mask/value operations.
; Mark only roaming actor destinations that intersect the gate mutation.
; ENEMY_CAPTURE_DIRTY=$FF remains the all-actor fallback for non-gate damage;
; positive values are per-slot full-capture bits consumed by bank 3.
mark_gate_enemy_overlap
        ldx     #ENEMY_TABLE
        lda     #1
        sta     GATE_COPY_COUNT
        ldb     #4
        stb     ENEMY_WORK
mgeo_loop
        tst     ,x
        beq     mgeo_next
        tst     6,x
        beq     mgeo_next
        lda     4,x
        inca
        cmpa    GATE_START_X
        blo     mgeo_next
        suba    #3
        bmi     mgeo_y
        cmpa    GATE_END_X
        bhi     mgeo_next
mgeo_y
        lda     5,x
        inca
        cmpa    GATE_START_Y
        blo     mgeo_next
        suba    #3
        bmi     mgeo_hit
        cmpa    GATE_END_Y
        bhi     mgeo_next
mgeo_hit
        lda     ENEMY_CAPTURE_DIRTY
        ora     GATE_COPY_COUNT
        sta     ENEMY_CAPTURE_DIRTY
mgeo_next
        asl     GATE_COPY_COUNT
        leax    8,x
        dec     ENEMY_WORK
        bne     mgeo_loop
        rts

gate_cross_offsets
        fcb     0,-2,0,-1,-2,0,-1,0,0,0,1,0,0,1
gate_diagonal_dot_offsets
        fcb     1,-1,-1,1,-1,-1,1,1

;==============================================================================
; Object collision, pickup, death, and state-preserving respawn.
;==============================================================================
check_entity_pickup
        ldx     #ENTITY_TABLE
        lda     ENTITY_COUNT
        sta     ENTITY_WORK
cep_loop
        stx     ENTITY_PTR
        lda     2,x
        lbeq    cep_next
        lda     ,x
        cmpa    PLAYER_CELL_X
        lbne    cep_next
        lda     1,x
        cmpa    PLAYER_CELL_Y
        lbne    cep_next
        lda     2,x
        sta     ENTITY_TYPE
        lda     3,x
        sta     ENTITY_VARIANT
        lda     ,x
        sta     ENTITY_X
        lda     1,x
        sta     ENTITY_Y
        lbsr    expose_player_background
        ldx     ENTITY_PTR
        lda     ENTITY_TYPE
        cmpa    #ENTITY_SKULL
        beq     cep_skull
        clr     2,x
        lda     RENDER_FLAGS
        ifne    ADAPTIVE_RENDERING
        ora     #RF_DOT
        else
        ora     #RF_ENTITIES
        endc
        sta     RENDER_FLAGS
        dec     BONUS_LEFT
        lda     MULTIPLIER
        sta     PICKUP_MULTIPLIER
        lbsr    add_bonus_score
        lda     ENTITY_TYPE
        cmpa    #ENTITY_HEART
        bne     cep_letter
        lda     BONUS_COLOR
        cmpa    #COLOR_BLUE
        bne     cep_check_clear
        lda     MULTIPLIER
        cmpa    #5
        beq     cep_check_clear
        cmpa    #3
        beq     cep_multiplier_five
        inca
        sta     MULTIPLIER
        lda     RENDER_FLAGS2
        ora     #RF2_MULTIPLIER
        sta     RENDER_FLAGS2
        bra     cep_check_clear
cep_multiplier_five
        lda     #5
        sta     MULTIPLIER
        lda     RENDER_FLAGS2
        ora     #RF2_MULTIPLIER
        sta     RENDER_FLAGS2
        bra     cep_check_clear
cep_letter
        lbsr    apply_letter_pickup
cep_check_clear
        bsr    begin_score_popup
        ifne ADAPTIVE_RENDERING
        jsr     AD_STAGE_CLEAR_EXEC
        else
        lbsr    check_stage_clear
        endc
        rts
cep_skull
        ifne COMPLETE_PROFILE
        tst     PRES_MODE
        bne     cep_arcade_skull
        tst     MENU_SKULL_MODE
        beq     cep_arcade_skull
        ldb     SKULL_SAFE_SLOT
        lslb
        lslb
        addb    #(ENTITY_TABLE-4)&$FF
        cmpb    ENTITY_PTR+1
        bne     cep_start_death
        rts
cep_arcade_skull
        endc
        ldx     #ENTITY_TABLE
        lda     ENTITY_COUNT
        sta     ENTITY_WORK
cep_skull_loop
        lda     2,x
        cmpa    #ENTITY_SKULL
        bne     cep_skull_next
        lda     ,x
        sta     ENTITY_X
        lda     1,x
        sta     ENTITY_Y
        clr     2,x
cep_skull_next
        leax    4,x
        dec     ENTITY_WORK
        bne     cep_skull_loop
        lda     RENDER_FLAGS
        ora     #RF_ENTITIES
        sta     RENDER_FLAGS
cep_start_death
        clr     DEATH_TIMER
        lda     #1
        sta     DEATH_STATE
        lda     #DIR_NONE
        sta     PLAYER_DIR
        sta     PLAYER_WANT
        lbsr    enemy_tick
        rts

; Replace the player with the collected colour's score graphic for the exact
; 30-frame MAME hold. The Vbord countdown is independent of joystick input.
; Movement pauses, so the existing player background remains authoritative.
begin_score_popup
        lda     BONUS_COLOR
        cmpa    #COLOR_BLUE
        beq     bsp_blue
        cmpa    #COLOR_YELLOW
        beq     bsp_yellow
        lda     #2              ; Red 800 frame
        bra     bsp_frame
bsp_blue
        clra                    ; Blue 100 frame
        bra     bsp_frame
bsp_yellow
        lda     #1              ; Yellow 300 frame
bsp_frame
        sta     PICKUP_FRAME
        lda     #PICKUP_HOLD_FRAMES
        sta     PICKUP_TIMER
        lbsr    expose_player_background
        lda     RENDER_FLAGS2
        ora     #RF2_POPUP
        sta     RENDER_FLAGS2
        rts

pickup_tick
        lda     PICKUP_TIMER
        beq     put_done
        dec     PICKUP_TIMER
        bne     put_done
        ldd     PLAYER_FB
        std     PLAYER_OLD_FB
        lbsr    expose_player_background
        lda     RENDER_FLAGS
        ora     #RF_PLAYER
        sta     RENDER_FLAGS
put_done
        rts

draw_score_popup
        lda     PICKUP_FRAME
        pshs    a
        lda     BONUS_COLOR
        deca
        ldb     #3
        mul
        addb    ,s+
        adca    #0
        lslb
        rola
        leau    popup_sparse_streams,pcr
        leau    d,u
        ldu     ,u
        ldx     PLAYER_FB
        leax    -800,x          ; score pixels occupy rows 0-5 of the footprint
        lda     #PRESENTATION_PAYLOAD_PAGE
        sta     GIME_PAR5
        jsr     PRESENTATION_MODULE_DRAW
        bsr    draw_popup_multiplier
        rts

draw_popup_multiplier
        lda     PICKUP_MULTIPLIER
        cmpa    #1
        beq     dpm_done
        cmpa    #2
        beq     dpm_two
        cmpa    #3
        beq     dpm_three
        lda     #2
        bra     dpm_select
dpm_two
        clra
        bra     dpm_select
dpm_three
        lda     #1
dpm_select
        lsla
        leau    popup_multiplier_sparse_streams,pcr
        leau    a,u
        ldu     ,u
        ldx     PLAYER_FB
        leax    803,x            ; right-centre multiplier in footprint rows 7-12
        lda     #PRESENTATION_PAYLOAD_PAGE
        sta     GIME_PAR5
        jsr     PRESENTATION_MODULE_DRAW
dpm_done
        rts

; MAME-measured death sequence: R6C7 for 29 frames, the next twelve
; shrink/wing frames for five frames each, R7C11 stationary for 30 frames,
; then 114 moving frames and a 37-frame blank before the replacement enters.
death_tick
        lda     DEATH_STATE
        cmpa    #4
        lbeq    dt_done
        tst     PLAYER_ERASED
        bne     dt_mark_render
        ldd     PLAYER_FB
        std     PLAYER_OLD_FB
        tst     PLAYER_BG_VALID
        beq     dt_mark_render
        lbsr    expose_player_background
dt_mark_render
        lda     RENDER_FLAGS
        ora     #RF_DEATH
        sta     RENDER_FLAGS
        lda     DEATH_STATE
        cmpa    #1
        beq     dt_shrink
        cmpa    #2
        beq     dt_wings
        cmpa    #3
        lbeq    dt_blank
        rts                     ; state 4: terminal game-over hold
dt_shrink
        lda     DEATH_TIMER
        cmpa    #29
        blo     dt_first_circle
        suba    #29
        ldb     #1
dt_shrink_divide
        cmpa    #5
        blo     dt_shrink_frame
        suba    #5
        incb
        bra     dt_shrink_divide
dt_shrink_frame
        stb     DEATH_FRAME
        bra     dt_shrink_draw
dt_first_circle
        clr     DEATH_FRAME
dt_shrink_draw
        inc     DEATH_TIMER
        lda     DEATH_TIMER
        cmpa    #89             ; first frame 29, next twelve 5 each
        lblo    dt_done
        lda     #2
        sta     DEATH_STATE
        clr     DEATH_TIMER
        rts
dt_wings
        lda     DEATH_TIMER
        cmpa    #144            ; 30 stationary + 114 moving frames
        bhs     dt_finish_wings
        ldb     DEATH_FRAME
        cmpb    #$FF
        beq     dt_swing_hidden
        ldx     PLAYER_FB
        cmpa    #30
        blo     dt_swing_store
        suba    #30
        clrb
dt_swing_quarter
        cmpa    #15
        blo     dt_swing_phase
        suba    #15
        incb
        bra     dt_swing_quarter
dt_swing_phase
        cmpa    #2
        blo     dt_swing_horizontal
        cmpa    #10
        bhs     dt_swing_horizontal
        cmpx    #FB_VIRT+160
        bhs     dt_swing_rise
        lda     #$FF            ; origin crossed top edge; keep timing off-screen
        sta     DEATH_FRAME
        bra     dt_swing_hidden
dt_swing_rise
        leax    -160,x           ; one arcade pixel upward
dt_swing_horizontal
        cmpa    #6
        bhs     dt_swing_store
        bita    #1
        beq     dt_swing_store  ; two CoCo pixels every second arcade step
        andb    #$03            ; repeat the captured four-quarter motion cycle
        cmpb    #1
        beq     dt_swing_left
        cmpb    #2
        beq     dt_swing_left
        leax    1,x
        bra     dt_swing_store
dt_swing_left
        leax    -1,x
dt_swing_store
        stx     PLAYER_FB
        lda     #DEATH_ANGEL_FRAME
        sta     DEATH_FRAME
dt_swing_hidden
        inc     DEATH_TIMER
        rts
dt_finish_wings
        lda     #3
        sta     DEATH_STATE
        lda     #37
        sta     DEATH_TIMER
        rts
dt_blank
        lda     DEATH_TIMER
        beq     dt_finish_blank
        dec     DEATH_TIMER
        rts
dt_finish_blank
        lda     LIVES
        beq     dt_game_over
        deca
        sta     LIVES
        ifne COMPLETE_PROFILE
        clrb
        lbsr    tp_death
        tsta
        bne     dt_game_over_pose
        endc
        clr     PLAYER_BG_VALID
        clr     FB_META_A+FBM_PLAYER_VALID
        clr     FB_META_B+FBM_PLAYER_VALID
        clr     FB_META_A+FBM_ANGEL_COL9_VALID
        clr     FB_META_B+FBM_ANGEL_COL9_VALID
        ifeq    HIGHSCORE_TEST_PROFILE
        tst     AUDIO_MUSIC_PUBLISHED_BUSY
        beq     dt_entry_music_idle
        inc     DEATH_TIMER
        lda     #ENTRY_WAIT_STAGE
        sta     INITIAL_ENTRY_STATE
        bra     dt_entry_done
dt_entry_music_idle
        lbsr    marker_entry_begin ; death path already consumed the reserve
dt_entry_done
        endc
        clr     DEATH_STATE
        rts
dt_game_over
        ifne COMPLETE_PROFILE
        ldb     #1
        lbsr    tp_death
        endc
dt_game_over_pose
        lda     #4
        sta     DEATH_STATE
        lda     #DIR_NONE
        sta     PLAYER_DIR
        sta     PLAYER_WANT
        clr     PLAYER_TICK_PENDING
        clr     PLAYER_BG_VALID
        clr     FB_META_A+FBM_ANGEL_COL9_VALID
        clr     FB_META_B+FBM_ANGEL_COL9_VALID
dt_done
        rts

draw_death_frame
        lbsr    save_player
        lda     DEATH_FRAME
        cmpa    #DEATH_ANGEL_FRAME
        bne     ddf_map
        bsr     save_angel_col9
        lda     DEATH_FRAME
ddf_map
        lsla
; @audit-use {"id":"death-sparse-index","symbol":"DEATH_SPARSE_INDEX","requires_symbol":"DEATH_SPARSE_INDEX"}
        ldu     #DEATH_SPARSE_INDEX
        ldb     #PRESENTATION_PAYLOAD_PAGE
        stb     GIME_PAR5
        ldu     a,u
        ldx     PLAYER_FB
        jsr     PRESENTATION_MODULE_DRAW
        rts

save_angel_col9
        ldu     #FB_META_A+FBM_ANGEL_COL9_VALID
        tst     FB_BACK_ID
        beq     sac_ready
        ldu     #FB_META_B+FBM_ANGEL_COL9_VALID
sac_ready
        lda     #1
        sta     ,u+
        ldx     PLAYER_FB
        leax    8,x
        ldb     #16
sac_row
        lda     ,x
        sta     ,u+
        leax    160,x
        decb
        bne     sac_row
        rts

restore_angel_col9
        ldu     #FB_META_A+FBM_ANGEL_COL9_VALID
        tst     FB_BACK_ID
        beq     rac_check
        ldu     #FB_META_B+FBM_ANGEL_COL9_VALID
rac_check
        tst     ,u
        beq     rac_done
        clr     ,u+
        ldx     PLAYER_FB
        leax    8,x
        ldb     #16
rac_row
        lda     ,u+
        sta     ,x
        leax    160,x
        decb
        bne     rac_row
rac_done
        rts

cep_next
        ldx     ENTITY_PTR
        leax    4,x
        dec     ENTITY_WORK
        lbne    cep_loop
        rts

restore_entity_footprint
        lda     ENTITY_X
        deca
        sta     TEST_X
        lda     ENTITY_Y
        deca
        sta     TEST_Y
        bsr     draw_maze_state_cell
        inc     TEST_X
        bsr     draw_maze_state_cell
        dec     TEST_X
        inc     TEST_Y
        bsr     draw_maze_state_cell
        inc     TEST_X
        bsr     draw_maze_state_cell
        rts

draw_maze_state_cell
        lbsr    test_cell_offset
        ldx     #MAZE_STATE
        lda     d,x
        bmi     dmsc_dot
        ; Recover this cell's authored screen tile unless it was a consumed dot.
        lda     TEST_Y
        ldb     #40
        mul
        addb    TEST_X
        adca    #0
        addd    #8
        leax    screen_map,pcr
        ldb     d,x
        cmpb    #MAZE_DOT_TILE
        bne     dmsc_draw
        ldb     #MAZE_CLEAN_TILE
        bra     dmsc_draw
dmsc_dot
        ldb     #MAZE_DOT_TILE
dmsc_draw
        bsr    draw_cell_tile
        rts

;==============================================================================
; prepare_cell_tile
;
; Inputs: B = screen tile ID; TEST_X,TEST_Y = semantic maze cell
; Returns: X = framebuffer destination; Y = packed tile source
; Clobbers: A, B, D, CC
;==============================================================================
prepare_cell_tile
        stb     DRAW_TILE
        lda     TEST_Y
        lsla
        lsla
        adda    TEST_Y
        clrb
        addd    #FB_VIRT
        tfr     d,x
        lda     TEST_X
        adda    #8
        lsla
        lsla
        leax    a,x
        lda     DRAW_TILE
        ldb     #32
        mul
        leay    screen_tiles,pcr
        leay    d,y
        rts

;==============================================================================
; draw_cell_tile
;
; Inputs: B = screen tile ID; TEST_X,TEST_Y = semantic maze cell
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: writes one 8x8 tile to the framebuffer.
;==============================================================================
draw_cell_tile
        bsr    prepare_cell_tile
        lbsr    blit_tile
        rts

;==============================================================================
; draw_cell_overlay
;
; Inputs: B = transparent gate tile ID; TEST_X,TEST_Y = semantic maze cell
; Returns: A, B, D, X, Y, U, CC undefined
; Side effects: blends one gate-only 8x8 tile into the framebuffer.
;==============================================================================
draw_cell_overlay
        bsr    prepare_cell_tile
        lda     #8
        ldb     #4
        lbsr    blit_transparent
        rts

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
eat_dot
        lbsr    player_cell_offset
        ldx     #MAZE_STATE
        leax    d,x
        lda     ,x
        bpl     ed_done
        pshs    x
        lbsr    expose_player_background
        puls    x
        lda     ,x
        anda    #$7F
        sta     ,x
        lda     RENDER_FLAGS
        ora     #RF_DOT
        sta     RENDER_FLAGS
        bsr    refresh_enemy_zone_dot
        lbsr    add_dot_score
        dec     DOTS_LEFT
        ifne ADAPTIVE_RENDERING
        jsr     AD_STAGE_CLEAR_EXEC
        else
        lbsr    check_stage_clear
        endc
ed_done
        rts

; Keep the nest compositor's authoritative background synchronized with the
; collectible directly above the den. Its 8x8 cell begins at compact offset
; seven rows plus four bytes inside the 16x32 nest surface.
refresh_enemy_zone_dot
        lda     PLAYER_CELL_X
        cmpa    #12
        bne     red_done
        lda     PLAYER_CELL_Y
        cmpa    #10
        bne     red_done
        leax    screen_tiles+(MAZE_CLEAN_TILE*32),pcr
        ldu     #ENEMY_ZONE_BG+60
        lda     #8
        sta     DRAW_COUNT
red_row
        ldd     ,x++
        std     ,u++
        ldd     ,x++
        std     ,u++
        leau    4,u
        dec     DRAW_COUNT
        bne     red_row
red_done
        rts

;==============================================================================
; Framebuffer ownership boundary. Gameplay publishes compact render intents;
; only this phase invokes framebuffer-writing compositors.
;==============================================================================
render_frame
        jsr     $0818
        rts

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
draw_player
        lbsr    save_player
        ldx     PLAYER_FB
        jsr     PLAYER_MODULE_DRAW
        rts

player_animation_tick
        lda     PICKUP_TIMER
        bne     pat_done
        lda     DEATH_STATE
        beq     pat_count
        cmpa    #3
        bne     pat_done
pat_count
        dec     PLAYER_ANIM_TIMER
        bne     pat_done
        lda     #8
        sta     PLAYER_ANIM_TIMER
        inc     PLAYER_ANIM
        lda     PLAYER_ANIM
        anda    #3
        sta     PLAYER_ANIM
pat_done
        rts

init_enemy
        jmp     $A469           ; approved rate reset shim tail-calls enemy init

enemy_tick
        lbsr    ai_pursuit_tick
        jsr     ENEMY_MODULE_TICK
        lda     ENEMY_DEATH_LATCH
        cmpa    #1
        bne     etw_done
        inca
        sta     ENEMY_DEATH_LATCH
        lbsr    reset_perimeter_visual
etw_done
        rts

enemy_release
        jmp     ENEMY_MODULE_RELEASE

enemy_collect
        jmp     ENEMY_MODULE_COLLECT

; Expand one 16x16 native 2bpp sprite. U selects a 16-byte table mapping
; each two-pixel source nibble to one packed GIME 4bpp destination byte.
blit_packed_sprite
        lda     #16
        sta     BLIT_ROWS
bps_row
        lda     #4
        sta     BLIT_WIDTH
bps_byte
        lda     ,y+
        sta     OBJ_VALUE
        lsra
        lsra
        lsra
        lsra
        lda     a,u
        bsr     merge_sprite_byte
        lda     OBJ_VALUE
        anda    #$0F
        lda     a,u
        bsr     merge_sprite_byte
        dec     BLIT_WIDTH
        bne     bps_byte
        leax    152,x
        dec     BLIT_ROWS
        bne     bps_row
        rts

; Merge packed source A at X, preserving destination nibbles where source=0.
merge_sprite_byte
        sta     HUD_BYTE
        clrb
        bita    #$F0
        bne     msb_high
        orb     #$F0
msb_high
        bita    #$0F
        bne     msb_low
        orb     #$0F
msb_low
        andb    ,x
        orb     HUD_BYTE
        stb     ,x+
        rts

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
save_player
        lda     #16
        sta     PLAYER_VISIBLE_ROWS
        ldx     PLAYER_FB
        ldu     PLAYER_BG_PTR
        exg     x,u             ; U = framebuffer source, X = linear save-under
        lda     #16
        sta     PLAYER_COPY_ROWS
sp_row
        pulu    d,y
        std     ,x++
        sty     ,x++
        pulu    d,y
        std     ,x++
        sty     ,x++
        leau    152,u
        dec     PLAYER_COPY_ROWS
        bne     sp_row
        lda     #1
        sta     PLAYER_BG_VALID
        rts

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
restore_player
        ldx     PLAYER_FB
        ldu     PLAYER_BG_PTR
        lda     #16
        sta     PLAYER_COPY_ROWS
rp_row
        pulu    d,y
        std     ,x
        sty     2,x
        pulu    d,y
        std     4,x
        sty     6,x
        leax    160,x
        dec     PLAYER_COPY_ROWS
        bne     rp_row
        clr     PLAYER_BG_VALID
        rts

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
draw_screen
        ldy     #MAZE_STATE
        sty     ENTITY_PTR
        leau    screen_map,pcr
        ldx     #FB_VIRT
        lda     #SCREEN_HEIGHT
ds_row
        pshs    a
        lda     #SCREEN_WIDTH
ds_column
        pshs    a,x
        ldb     ,u+
        cmpa    #32
        bhi     ds_draw
        cmpa    #8
        bls     ds_draw
        ldy     ENTITY_PTR
        lda     ,y+
        sty     ENTITY_PTR
        tsta
        bmi     ds_draw
        cmpb    #MAZE_DOT_TILE
        bne     ds_draw
        ldb     #MAZE_CLEAN_TILE
ds_draw
        ifne COMPLETE_PROFILE
        jsr gameplay_dispatch
        else
        clra
        lslb
        rola
        lslb
        rola
        lslb
        rola
        lslb
        rola
        lslb
        rola
        leay    screen_tiles,pcr
        leay    d,y
        lbsr    blit_tile
        endc
        puls    a,x
        leax    4,x
        deca
        bne     ds_column
        puls    a
        leax    1120,x
        deca
        bne     ds_row
        rts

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
blit_tile
        ; ldd ,y++ clobbers B, so use a Y-vs-sentinel loop instead of decb.
        ; See wiki/internal/implementation/lessons-learned.html
        ; §"LDD ,Y++ clobbers B".
        pshs    u
        leau    32,y            ; sentinel = end of tile data
        pshs    u
btrow   ldd     ,y++
        std     ,x++
        ldd     ,y++
        std     ,x++
        leax    156,x           ; advance to next FB row, same column
        cmpy    ,s
        blo     btrow
        leas    2,s
        puls    u,pc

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
blit_transparent
        sta     BLIT_ROWS
        stb     BLIT_WIDTH
btt_row
        lda     BLIT_WIDTH
        pshs    a
btt_byte
        lda     ,y+
        clrb
        bita    #$F0
        bne     btt_high_opaque
        orb     #$F0
btt_high_opaque
        bita    #$0F
        bne     btt_low_opaque
        orb     #$0F
btt_low_opaque
        andb    ,x
        pshs    b
        ora     ,s+
        sta     ,x+
        dec     ,s
        bne     btt_byte
        leas    1,s
        lda     BLIT_WIDTH
        cmpa    #4
        beq     btt_tile_row
        leax    152,x
        bra     btt_next_row
btt_tile_row
        leax    156,x
btt_next_row
        dec     BLIT_ROWS
        bne     btt_row
        rts

;==============================================================================
; irq_handler — Vbord (60 Hz)
;==============================================================================
irq_handler
        jsr     FB_MODULE_IRQ
        rti

; Cold enemy lifecycle reset lives in resident space so the frame-critical
; bank-3 module retains room for bounded compositor paths.
reset_enemy_state
        ifne COMPLETE_PROFILE
        ldx     #TP_RESET_ENEMIES
        bra     tp_call
        else
        clr     ENEMY_NORMAL_CURSOR
        lda     #$FF
        sta     ENEMY_PENDING_TYPE
        sta     ENEMY_CACHE_TYPE
        clr     ENEMY_ANIM
        lda     #8
        sta     ENEMY_TIMER
        bsr     reload_enemy_box_timer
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
        endc

        ifne COMPLETE_PROFILE
skull_tick
        lda     SKULL_DROP_PENDING
        ora     SKULL_SAFE_SLOT
        beq     skull_tick_done
        lda     PLAYER_STEP
        ora     TURN_SNAP
        bne     skull_tick_done
        ldx     #TP_SKULL_TICK
        bra     tp_call
skull_tick_done
        rts

tp_new_session
        ldx     #TP_NEW_SESSION
        bra     tp_call
tp_death
        lda     PLAYER_COUNT
        cmpa    #2
        beq     tp_death_banked
        clra
        rts
tp_death_banked
        ldx     #TP_DEATH
        bra     tp_call
tp_begin_turn
        ldx     #TP_BEGIN_TURN
        bra     tp_call
tp_name_next
        ldx     #TP_NAME_NEXT
        bra     tp_call
tp_after_over
        ldx     #TP_AFTER_OVER
        bra     tp_call
tp_hud_scores
        ldx     #TP_HUD_SCORES
tp_call
        ; Vbord may remap BACK. Sampled audio FIRQ uses only unbanked state
        ; and I/O, so keep it available during snapshot and HUD work.
        pshs    cc
        orcc    #$10
        lda     PAR_EXEC+4
        pshs    a
        lda     #$27
        sta     PAR_EXEC+4
        jsr     ,x
        puls    b
        stb     PAR_EXEC+4
        puls    cc,pc
; A is nonzero after a complete stage redraw. BACK is actor-free.
skull_render_back
        ldu     #FB_META_A+FBM_SKULL_PENDING
        tst     FB_BACK_ID
        beq     skull_render_owner
        leau    $100,u
skull_render_owner
        tsta
        beq     skull_render_pending
        clr     ,u
        clr     1,u
skull_render_pending
        lda     ,u
        beq     skull_render_hud
        pshs    a,u
        clr     ,u
        ldx     #ENTITY_TABLE
        stx     ENTITY_PTR
        ldd     #ENTITY_GATE_CACHE
skull_render_slot
        std     OBJ_CACHE_BASE
        lsr     ,s
        bcc     skull_render_next
        ldx     ENTITY_PTR
        lda     2,x
        beq     skull_render_next
        ldu     OBJ_CACHE_BASE
        tst     ,u
        beq     skull_render_build
        ldd     ,x
        std     ENTITY_X
        lbsr    entity_framebuffer
        lbsr    replay_gate_entity_overlay
        bra     skull_render_overlap
skull_render_build
        lbsr    draw_entity_record
skull_render_overlap
        ldd     ENTITY_X
        std     GATE_END_X
        subd    #$0101
        std     GATE_START_X
        lbsr    mark_gate_enemy_overlap
skull_render_next
        ldx     ENTITY_PTR
        leax    4,x
        stx     ENTITY_PTR
        ldd     OBJ_CACHE_BASE
        addd    #128
        tst     ,s
        bne     skull_render_slot
        puls    a,u
skull_render_hud
        ldb     1,u
        cmpb    SKULLS_LEFT
        beq     skull_render_done
        lda     #6
        sta     HUD_COLOR
        blo     skull_hud_add
        decb
        stb     1,u
        lda     #SKULL_HUD_BLANK
        bra     skull_hud_glyph
skull_hud_add
        inc     1,u
        lda     #SKULL_HUD_GLYPH
skull_hud_glyph
        lslb
        lslb
        ldx     #$9384
        abx
        lbsr    shared_mask
        bra     skull_render_hud
skull_render_done
        rts
        include "ladybug_skull_glyph.inc"

        endc

reload_enemy_box_timer
        lbra    reload_box_timer

; Bank-3 chooser entry. The caller retains X and the ENEMY_WORK countdown.
; Return C set with ENEMY_CANDIDATE ready for the caller's live legality test.
ai_chase_candidate
        stx     ENEMY_PTR
        lda     7,x
        eora    #2
        sta     ENEMY_REVERSE
        tst     MENU_DIFFICULTY
        bne     ai_no_chase
        lda     PRES_MODE
        cmpa    #MODE_DEMO
        beq     ai_no_chase
        ldy     #AI_CHASE_TIMER
        ldb     #4
        subb    ENEMY_WORK
        tst     b,y
        beq     ai_no_chase
        ldd     4,x
        bita    #1
        bne     ai_no_chase
        bitb    #1
        bne     ai_no_chase
        cmpa    #2
        blo     ai_no_chase
        cmpa    #22
        bhi     ai_no_chase
        cmpb    #2
        blo     ai_no_chase
        cmpb    #22
        bhi     ai_no_chase
        bsr     ai_cell_index
        ldy     #AI_FLOW_FIELD
        lda     b,y
        anda    #$0F
        cmpa    #3
        bhi     ai_no_chase
        cmpa    ENEMY_REVERSE
        beq     ai_no_chase
        sta     ENEMY_CANDIDATE
        orcc    #1
        rts
ai_no_chase
        andcc   #$FE
        rts

; D = even X,Y (2..22). B = row-major flow index.
ai_cell_index
        lsra
        deca
        pshs    a
        lsrb
        decb
        tfr     b,a
        ldb     #11
        mul
        addb    ,s+
        rts

; Both gameplay schedulers call through enemy_tick with page $34 mapped.
ai_pursuit_tick
        lda     PRES_MODE       ; zero is credited gameplay
        ora     MENU_DIFFICULTY
        ora     DEATH_STATE
        ora     PICKUP_TIMER
        ora     FREEZE_TIMER
        ora     FREEZE_TIMER+1
        beq     ai_clock
        rts
ai_clock
        inc     AI_SEC_TICK
        lda     AI_SEC_TICK
        cmpa    #60
        blo     ai_bfs_tick
        clr     AI_SEC_TICK
        ldx     #AI_CHASE_TIMER
ai_chase_count
        tst     ,x
        beq     ai_chase_next
        dec     ,x
ai_chase_next
        leax    1,x
        cmpx    #AI_CHASE_TIMER+4
        blo     ai_chase_count
        ldb     AI_RR_INDEX
        leax    b,x
        leax    -4,x
        lda     AI_RR_INDEX
        inca
        anda    #3
        sta     AI_RR_INDEX
        tst     ,x
        bne     ai_bfs_tick
        aslb
        aslb
        aslb
        ldy     #ENEMY_TABLE
        leay    b,y
        tst     ,y
        beq     ai_bfs_tick
        ldd     4,y
        cmpd    #$0C0B
        beq     ai_bfs_tick
        cmpd    #$0C0C
        beq     ai_bfs_tick
        lda     STAGE
        deca
        lsra
        adda    #3
        cmpa    #10
        bls     ai_chase_store
        lda     #10
ai_chase_store
        sta     ,x
ai_bfs_tick
        lda     AI_BFS_HEAD
        cmpa    AI_BFS_TAIL
        bne     ai_expand

        ; Clear only the working nibble. Ties round toward the top/left.
        ldx     #AI_FLOW_FIELD
ai_clear_work
        lda     ,x
        ora     #$F0
        sta     ,x+
        cmpx    #AI_FLOW_FIELD+AI_FLOW_NODES
        blo     ai_clear_work
        lda     PLAYER_CELL_X
        bsr     ai_seed_coordinate
        pshs    a
        lda     PLAYER_CELL_Y
        bsr     ai_seed_coordinate
        tfr     a,b
        puls    a
        cmpd    #$0C0C           ; never seed in the enclosed den
        bne     ai_seed
        ldb     #10
ai_seed
        lbsr    ai_cell_index
        ldx     #AI_FLOW_FIELD
        lda     b,x
        anda    #$0F
        ora     #$80             ; visited seed, no direction
        sta     b,x
        stb     AI_BFS_QUEUE
        clr     AI_BFS_HEAD
        lda     #1
        sta     AI_BFS_TAIL
        bra     ai_expand
ai_seed_coordinate
        anda    #$FE
        cmpa    #2
        bhs     ai_seed_high
        lda     #2
ai_seed_high
        cmpa    #22
        bls     ai_seed_done
        lda     #22
ai_seed_done
        rts

ai_expand
        lda     #AI_NODES_PER_TICK
        pshs    a
ai_node
        ldx     #AI_BFS_QUEUE
        lda     AI_BFS_HEAD
        ldb     a,x
        inca
        cmpa    #AI_QUEUE_CAP
        blo     ai_head_ready
        clra
ai_head_ready
        sta     AI_BFS_HEAD
        ldx     #AI_FLOW_FIELD
        leax    b,x
        lda     #1
ai_divide_row
        subb    #11
        blo     ai_node_offset
        inca
        bra     ai_divide_row
ai_node_offset
        addb    #12             ; column + 1 after the final borrow
        aslb
        pshs    b
        ldb     #48             ; 2 cell rows, 24 cells each
        mul
        addb    ,s+
        adca    #0
        ldy     #maze_nav
        leay    d,y
        leau    ai_edges,pcr
ai_edge
        ; Even nodes are ungated. Each midpoint is a straight corridor,
        ; turnstile endpoint, den entrance, or blocked.
        ldd     ,u
        lda     d,y
        bita    #$20            ; the den entrance is never an edge
        bne     ai_edge_next
        bita    3,u
        beq     ai_edge_next
        ldb     2,u
        lda     b,x
        cmpa    #$F0
        blo     ai_edge_next
        ; The alternate gate endpoint can lack the navigation gate bit.
        ; The owner table covers both orientations, as in enemy movement.
        ldd     ,u
        addd    #maze_gate_owner-maze_nav
        lda     d,y
        beq     ai_edge_open
        deca
        pshs    x
        ldx     #GATE_STATE
        lda     a,x
        puls    x
        eora    4,u
        bita    #1
        bne     ai_edge_next
ai_edge_open
        ldb     2,u
        lda     AI_BFS_TAIL
        inca
        cmpa    #AI_QUEUE_CAP
        blo     ai_tail_ready
        clra
ai_tail_ready
        cmpa    AI_BFS_HEAD     ; reserve one empty slot
        beq     ai_overflow
        pshs    a,y
        lda     b,x
        anda    #$0F
        ora     5,u             ; reverse edge into the working nibble
        sta     b,x
        tfr     x,d
        addb    2,u
        subb    #AI_FLOW_FIELD&$FF ; all flow bytes share one page
        ldy     #AI_BFS_QUEUE
        lda     AI_BFS_TAIL
        stb     a,y
        puls    a,y
        sta     AI_BFS_TAIL
ai_edge_next
        leau    6,u
        cmpu    #ai_edges_end
        blo     ai_edge
        lda     AI_BFS_HEAD
        cmpa    AI_BFS_TAIL
        beq     ai_publish
        dec     ,s
        lbne    ai_node
        bra     ai_slice_done
ai_overflow
        ; Keep the last complete field and seed again on the next tick.
        sta     AI_BFS_TAIL
        bra     ai_slice_done
ai_publish
        ldx     #AI_FLOW_FIELD
ai_publish_cell
        lda     ,x
        lsra
        lsra
        lsra
        lsra
        sta     ,x+
        cmpx    #AI_FLOW_FIELD+AI_FLOW_NODES
        blo     ai_publish_cell
ai_slice_done
        leas    1,s
        rts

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
ai_edges_end

;==============================================================================
; Data tables (read directly from cartridge ROM)
;==============================================================================

;-- PAR values for executive set (PAR0..PAR7) ---------------------------------
par_table
        fcb     $38,$30,$31,$32,$33,$34,$3E,$3F

; Curated animation frames occupy resident ROM because the immutable asset
; window is at its guard limit.
        include "ladybug_resident.inc"

        ifne    COMPLETE_PROFILE
        include "ladybug_presentation.inc"
tp_gameplay_reentry
        lda     #$34            ; shared initializers write game-state through PAR_EXEC+5
        sta     PAR_EXEC+5
        lda     FB_BACK_ID         ; owner 0 -> $30; owner 1 -> $2C
        nega
        lsla
        lsla
        adda    #$30
        ldx     #PAR_EXEC+1
        ldb     #4
tp_gameplay_reentry_map_page
        sta     ,x+
        inca
        decb
        bne     tp_gameplay_reentry_map_page
        ldx     #FB_META_A      ; invalidate both 256-byte A/B ledgers
        clra
        clrb
tp_gameplay_reentry_clear
        std     ,x++
        cmpx    #FB_META_B+$100
        blo     tp_gameplay_reentry_clear
        rts

install_phase_tiles_for_screen
        lbsr    tp_begin_turn
        tsta
        bne     tp_restore_stage
        lbsr    init_game_state
        lbsr    init_maze_state
        lbsr    init_gate_state
        lbsr    init_entities
        bra     tp_init_actors
tp_restore_stage
        lbsr    build_gate_entity_lists
tp_init_actors
        lbsr    init_player
        lbsr    init_enemy
        lda     #1
        sta     FB_INIT_STATE
        lda     #RF_STAGE
        sta     RENDER_FLAGS
        rts

; Copy the final three active record variants to $C2-$C4 through PAR4.
read_stage_letter_variants
        pshs    cc
        orcc    #$10
        lda     PAR_EXEC+4
        pshs    a
        lda     #$34
        sta     PAR_EXEC+4
        ldx     #$8377
        ldb     <ENTITY_COUNT
        lslb
        lslb
        abx
        lda     ,x
        ldb     4,x
        std     <$C2
        lda     8,x
        sta     <$C4
        ldu     #PRES_TMP_H
        ldb     #3
        puls    a
        sta     PAR_EXEC+4
        puls    cc,pc

; Return bridge for code executing from the page-$24 auxiliary through a
; resident routine that temporarily changes PAR5. The caller stores its
; continuation in PRES_NAME_PTR before placing this address on the stack.
presentation_page24_resume
        lda     #$24
        sta     PAR_EXEC+5
        jmp     [PRES_NAME_PTR]

; B=scan0/paint1/tick2/defaults3. Return B from the bounded key component.
; Resident return path preserves the caller's PAR5, including audio/game owners.
presentation_key_service
        lda     PAR_EXEC+5
        pshs    a,b
        lda     #$3D
        sta     PAR_EXEC+5
        jsr     KEY_SERVICE_EXEC
        puls    a
        sta     PAR_EXEC+5
        tst     ,s+
        beq     menu_repeat
        rts

menu_repeat
        tst     KB_STATE
        bne     menu_repeat_reset
        lda     PRES_SCREEN
        beq     menu_repeat_screen ; Attract map ID is zero.
        cmpa    #PRESENTATION_MAP_OPTIONS
        beq     menu_repeat_screen
        cmpa    #PRESENTATION_MAP_KEYBIND_OPTIONS
        bne     menu_repeat_reset
menu_repeat_screen
        lda     MENU_HELD
        anda    #$0F
        beq     menu_repeat_reset
        ; A single set bit satisfies A & (A - 1) == 0.
        pshs    a
        deca
        bita    ,s
        puls    a
        bne     menu_repeat_reset
        ldx     #MENU_REPEAT_DIR
        cmpa    ,x
        bne     menu_repeat_arm
        dec     1,x
        bne     menu_repeat_done
        ora     MENU_EVENT
        sta     MENU_EVENT
        ldu     #menu_repeat_delays
        lda     2,x
        lda     a,u
        sta     1,x
        cmpa    #3
        beq     menu_repeat_done
        inc     2,x
menu_repeat_done
        rts
menu_repeat_arm
        sta     ,x
        lda     #26
        sta     1,x
        clr     2,x
        rts
menu_repeat_reset
        clr     MENU_REPEAT_DIR
        rts
menu_repeat_delays
        fcb     18,13,9,6,4,3
        endc

        ifne    HIGHSCORE_TEST_PROFILE
        include "ladybug_presentation_resident.inc"
        endc

; Name entry uses its own remaining-step counter at $DE. X is the
; wall-only callback, returning the requested edge in A and full mask in B.
        ifne    COMPLETE_PROFILE
name_late_turn
        tst     TURN_SNAP
        bne     nlt_snap
        tst     $DE
        beq     nlt_no
        lda     PLAYER_WANT
        cmpa    PLAYER_DIR
        beq     nlt_no
        eora    #2
        cmpa    PLAYER_DIR
        bne     nlt_turn
nlt_no
        clra
        rts
nlt_turn
        lda     PLAYER_WANT
        pshs    x
        jsr     ,x
        puls    x
        tsta
        beq     nlt_assist
        lda     $DE
        cmpa    #1              ; One step remaining means six pixels moved.
        bne     nlt_begin
        lda     PLAYER_DIR
        inca
        anda    #3
        cmpa    PLAYER_WANT
        beq     nlt_pair_old
        lda     PLAYER_WANT
        bra     nlt_pair_bit
nlt_pair_old
        lda     PLAYER_DIR
nlt_pair_bit
        ; Select the first direction in NE, ES, SW, WN order. Convert the
        ; existing entry bit back to an exit bit, then shift to the high nibble.
        eora    #2
        ldu     #cm_entry_masks
        lda     a,u
        lsla
        lsla
        lsla
        lsla
        pshs    b
        bita    ,s+
        bne     nlt_assist
nlt_begin
        lda     PLAYER_DIR
        sta     TURN_OLD
        lda     #4
        suba    $DE
        sta     TURN_SNAP
        lda     #4
        sta     $DE
        lda     PLAYER_WANT
        sta     PLAYER_DIR
        sta     PLAYER_FACE
        bra     nlt_yes
nlt_assist
        ; Look ahead only if the current cell still admits the old axis.
        lda     PLAYER_DIR
        sta     TEST_DIR
        eora    #2
        ldu     #cm_entry_masks
        lda     a,u
        pshs    b
        bita    ,s+
        beq     nlt_yes
        lbsr    cm_step_test
        lda     PLAYER_WANT
        pshs    x
        jsr     ,x
        puls    x
        tsta
        bne     nlt_no          ; The next center admits the requested straight exit.
        bra     nlt_yes         ; Hold pose, movement state and the attempted facing.
nlt_snap
        ldb     TURN_OLD
        eorb    #2
        bsr     nlt_delta
        addd    PLAYER_FB
        std     PLAYER_FB
        ldb     PLAYER_DIR
        bsr     nlt_delta
        addd    PLAYER_FB
        std     PLAYER_FB
        dec     $DE
        dec     TURN_SNAP
nlt_yes
        lda     #1
        rts
nlt_delta
        lslb
        ldu     #nlt_deltas
        ldd     b,u
        rts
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
draw_entry_score_flash
        tst     INITIAL_ENTRY_STATE
        beq     desf_done
        tst     PRES_MODE
        bne     desf_done
        ldb     #COLOR_LIGHT_GREEN
        lda     HUD_ENTRY_SCORE_PHASE
        cmpa    #30
        bhs     desf_pen
        cmpa    #15
        bhs     desf_step
        ldb     #COLOR_GRAY
desf_step
        inca
        cmpa    #30
        blo     desf_save
        clra
desf_save
        sta     HUD_ENTRY_SCORE_PHASE
desf_pen
        lda     GIME_PAR5
        pshs    a
        lda     #AUDIO_RUNTIME_PAGE
        sta     GIME_PAR5
        jsr     HUD_ENTRY_SCORE_EXEC
        puls    a
        sta     GIME_PAR5
desf_done
        lda     INITIAL_ENTRY_STATE
        rts

; Clear the shared snapshot after boot descriptors are retired. The boot path
; has already seeded table row one and passes its mapped ten-byte record.
hud_snapshot_init
        ldx     #HUD_SHARED_BASE
        ldb     #30
hsi_clear
        clr     ,x+
        decb
        bne     hsi_clear
        inc     HUD_P1_STAGE
        ldu     #PRES_HIGHSCORE_BASE

; U points to an accessible committed ten-byte row-one record.
hud_snapshot_refresh_top
        ldx     #HUD_TOP_SCORE
        ldb     #10
hst_copy
        lda     ,u+
        sta     ,x+
        decb
        bne     hst_copy
        rts

; Capture the current player-owned values before any gameplay HUD painter runs.
hud_snapshot_capture_player
        lda     ACTIVE_PLAYER
        lsla
        lsla
        lsla
        ldx     #HUD_P1_SCORE
        leax    a,x
        ldd     <SCORE_BCD
        std     ,x++
        lda     <SCORE_BCD+2
        sta     ,x+
        lda     STAGE
        sta     ,x+
        lda     LIVES
        sta     ,x+
        lda     MULTIPLIER
        sta     ,x+
        lda     SPECIAL_BITS
        sta     ,x+
        lda     EXTRA_BITS
        sta     ,x
        lda     #1
        sta     HUD_PLAYER_VALID
        rts

check_bonus_life
        lda     PRES_MODE
        ora     DEATH_STATE
        bne     cbl_done
        lda     <SCORE_BCD
        bra     cbl_apply
check_special_bonus_life
        lda     <SCORE_BCD
        cmpa    #$10
        bhs     cbl_apply
        lda     #$99
cbl_apply
        tst     MENU_BONUS_LIFE
        beq     cbl_done
        ldb     NEXT_BONUS_BCD
        beq     cbl_done
        pshs    a
cbl_loop
        cmpb    ,s
        bhi     cbl_return
        inc     <LIVES
        bne     cbl_render
        dec     <LIVES
cbl_render
        lda     <RENDER_FLAGS
        ora     #RF_LIVES
        sta     <RENDER_FLAGS
        tfr     b,a
        adda    MENU_BONUS_LIFE
        daa
        bcc     cbl_store
        clra
cbl_store
        sta     NEXT_BONUS_BCD
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR_EXEC+5
        lda     #14
        clrb
        jsr     AUDIO_ENQUEUE_EXEC
        lda     #$34
        sta     PAR_EXEC+5
        ldb     NEXT_BONUS_BCD
        bne     cbl_loop
cbl_return
        leas    1,s
cbl_done
        rts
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
resident_enemy_player_contact
        ldd     PLAYER_FB
        subd    1,x
        bcc     repc_bound
        ldd     1,x
        subd    PLAYER_FB
repc_bound
        cmpd    #1285
        bhs     repc_done
        addd    #4
repc_row
        cmpd    #9
        blo     repc_done
        subd    #320
        bcc     repc_row
        andcc   #$FE
repc_done
        rts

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
sprite_attr0_pairs
        fcb     $00,$0C,$05,$02,$C0,$CC,$C5,$C2
        fcb     $50,$5C,$55,$52,$20,$2C,$25,$22
sprite_red_pairs
        fcb     $00,$01,$01,$01,$10,$11,$11,$11
        fcb     $10,$11,$11,$11,$10,$11,$11,$11
sprite_yellow_pairs
        fcb     $00,$02,$02,$02,$20,$22,$22,$22
        fcb     $20,$22,$22,$22,$20,$22,$22,$22
sprite_blue_pairs
        fcb     $00,$03,$03,$03,$30,$33,$33,$33
        fcb     $30,$33,$33,$33,$30,$33,$33,$33
sprite_white_pairs
        fcb     $00,$06,$06,$06,$60,$66,$66,$66
        fcb     $60,$66,$66,$66,$60,$66,$66,$66
; Set-B score palettes preserve the graphic's colored body, Green details,
; and White digits instead of collapsing all nonzero pens into one shape.
sprite_score_red_pairs
        fcb     $00,$01,$05,$06,$10,$11,$15,$16
        fcb     $50,$51,$55,$56,$60,$61,$65,$66
sprite_score_yellow_pairs
        fcb     $00,$02,$05,$06,$20,$22,$25,$26
        fcb     $50,$52,$55,$56,$60,$62,$65,$66
sprite_score_blue_pairs
        fcb     $00,$03,$05,$06,$30,$33,$35,$36
        fcb     $50,$53,$55,$56,$60,$63,$65,$66

; Immutable primary-mask lookup; reachable indexes are value & $33.
; @audit-producer {"id": "primary-mask-constants", "symbols": ["primary_preserve_table"], "description": "Authored immutable table: for index i, ($F0 if i&$30 is zero else 0) OR ($0F if i&3 is zero else 0)."}
; @audit {"id": "primary-mask-table", "kind": "index", "symbol": "primary_preserve_table", "producer": "primary-mask-constants", "domain": "Cached value AND $33, sixteen reachable offsets in 52 bytes", "encoding": "One-byte extra preserve mask; high absent -> $F0, low absent -> $0F. render_entity_colour and sync_entity_cache_colour initialize Y once for positive and negative replay respectively. Both loops preserve Y; IRQ restores Y. Positive OBJ_VALUE retains source byte; negative OBJ_VALUE retains replicated colour.", "bounds": [57344, 64972]}
primary_preserve_table
        fcb     $FF,$F0,$F0,$F0,$FF,$F0,$F0,$F0,$FF,$F0,$F0,$F0,$FF,$F0,$F0,$F0,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00,$0F,$00,$00,$00
; PERF-008 immutable helpers share the existing upper-ROM code region.
        ifne ADAPTIVE_RENDERING
pickup_prepare_removed
        ldx #ENTITY_TABLE
        lda ENTITY_COUNT
        sta ENTITY_WORK
ppr_scan
        tst 2,x
        bne ppr_next
        ldd ,x
        cmpd PLAYER_CELL_X
        beq ppr_removed
ppr_next
        leax 4,x
        dec ENTITY_WORK
        bne ppr_scan
        clra
        rts
ppr_removed
        ldd ,x
        std ENTITY_X
        jsr restore_entity_footprint
        lda #1
        rts
pickup_prepare_nest
        ldd PLAYER_CELL_X
        cmpa #12
        rts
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
