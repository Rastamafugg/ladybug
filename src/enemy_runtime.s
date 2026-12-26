        include "adaptive_interface.inc"
        ifndef ADAPTIVE_RENDERING
ADAPTIVE_RENDERING equ 0
        endc
; DOC-002 source-contract mirror contract refresh_zone_bg_footprint profile=copy: Refresh zone bg footprint.
; DOC-002 source-contract mirror contract bnc_copy profile=copy: Copy the bounded nest-cache byte span.
; DOC-002 source-contract mirror contract colour_has_upper_bonus profile=render: Colour has upper bonus.
; DOC-002 source-contract mirror contract colour_prepare_nest profile=render: Colour prepare nest.
; DOC-002 source-contract mirror contract copy_fb_rows profile=copy: Copy framebuffer rows with the framebuffer stride.
; DOC-002 source-contract mirror contract copy_native_row profile=copy: Copy one eight-byte native row.
; DOC-002 source-contract mirror contract nest_active_in_zone profile=movement: Nest active in zone.
; DOC-002 source-contract mirror contract player_visible_rows profile=movement: Player visible rows.
; DOC-002 source-contract mirror contract restore_player_visible profile=render: Restore player visible.
; GMC bank-3 enemy runtime, copied to low RAM $0800 during boot.
; Entry table offsets are part of the resident/runtime contract.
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
; DOC-002 source-contract mirror contract actor_closure_draw profile=render: Paint the entry score flash and draw the actors selected by the current BACK damage closure.
; DOC-002 source-contract mirror contract actor_closure_restore profile=render: Restore background for the actors selected by the current damage closure.
; DOC-002 source-contract mirror contract blit_stage_sprite profile=render: Blit stage sprite.
; DOC-002 source-contract mirror contract build_enemy_nest_cache profile=copy: Build enemy nest cache.
; DOC-002 source-contract mirror contract capture_zone_bg profile=render: Capture the current zone background before an actor overlay changes it.
; DOC-002 source-contract mirror contract compose_enemy_animation profile=render: Compose enemy animation.
; DOC-002 source-contract mirror contract compose_enemy_zone profile=render: Compose enemy zone.
; DOC-002 source-contract mirror contract copy_nest_128 profile=copy: Copy nest 128.
; DOC-002 source-contract mirror contract copy_two_fb_rows profile=copy: Copy two fb rows.
; DOC-002 source-contract mirror contract draw_enemy_fb profile=render: Draw enemy fb.
; DOC-002 source-contract mirror contract draw_enemy_stage profile=render: Draw enemy stage.
; DOC-002 source-contract mirror contract draw_vegetable_stage profile=render: Draw vegetable stage.
; DOC-002 source-contract mirror contract enemy_choose_direction profile=movement: Try an Arcade pursuit direction against live legality before falling back to the existing non-reversing random scan.
; DOC-002 source-contract mirror contract enemy_collect_impl profile=state: Resolve the vegetable collection transition and its enemy-state consequences.
; DOC-002 source-contract mirror contract enemy_direction_legal profile=movement: Test whether a proposed enemy direction is legal at the current semantic cell.
; DOC-002 source-contract mirror contract enemy_init_impl profile=state: Reset enemy lifecycle state and mark enemy composition dirty.
; DOC-002 source-contract mirror contract enemy_player_contact profile=actor-contact: Tail-call the resident arcade hitbox check for the active enemy and player.
; DOC-002 source-contract mirror profile actor-contact Inputs: X points to an active enemy record; both sprite origins use the gameplay framebuffer layout
; DOC-002 source-contract mirror profile actor-contact Outputs: C set when both axis separations are at most eight pixels; C clear otherwise
; DOC-002 source-contract mirror profile actor-contact Clobbers: A, B, D, and condition codes except interrupt mask bits
; DOC-002 source-contract mirror profile actor-contact Reads: PLAYER_FB and the enemy framebuffer pointer at 1,X
; DOC-002 source-contract mirror profile actor-contact Writes: None
; DOC-002 source-contract mirror profile actor-contact Side effects: None
; DOC-002 source-contract mirror profile actor-contact Invariants: X is preserved; both origins share two-pixel row parity and are within the same 160-byte-wide logical framebuffer
; DOC-002 source-contract mirror contract enemy_release_impl profile=movement: Release an eligible enemy from the nest into authoritative gameplay state.
; DOC-002 source-contract mirror contract enemy_render_impl profile=render: Compose current enemy actors and their owner-local background history.
; DOC-002 source-contract mirror contract enemy_skull_test profile=movement: Test whether the current enemy position triggers the skull interaction.
; DOC-002 source-contract mirror contract enemy_tick_impl profile=movement: Advance enemy lifecycle, movement, contact, and render-intent state for one gameplay tick.
; DOC-002 source-contract mirror contract frame_render_background profile=render: Reconstruct BACK background work before actor overlays are drawn.
; DOC-002 source-contract mirror contract frame_render_impl profile=root: Compose the selected BACK surface and arm its completed transaction.
; DOC-002 source-contract mirror contract framebuffer_back_meta profile=framebuffer: Resolve the owner-local metadata record for the current BACK framebuffer.
; DOC-002 source-contract mirror contract framebuffer_begin_fallback profile=framebuffer: Begin the bounded full-surface fallback transaction.
; DOC-002 source-contract mirror contract framebuffer_capture_a profile=framebuffer: Capture owner-A restoration state for persistent A/B initialization.
; DOC-002 source-contract mirror contract framebuffer_capture_back profile=framebuffer: Capture current BACK owner metadata after composition.
; DOC-002 source-contract mirror contract framebuffer_finish_back profile=framebuffer: Finish the current BACK transaction and arm PENDING publication.
; DOC-002 source-contract mirror contract framebuffer_finish_fallback profile=framebuffer: Finish the fallback full-surface transaction.
; DOC-002 source-contract mirror contract framebuffer_init_impl profile=framebuffer: Initialize persistent A/B owner metadata and clone A pixels only for legacy startup.
; DOC-002 source-contract mirror contract framebuffer_irq_impl profile=framebuffer: Publish a completed PENDING framebuffer at Vbord and maintain frame counters.
; DOC-002 source-contract mirror contract framebuffer_prepare_back profile=framebuffer: Prepare owner-local history and damage state for the selected BACK framebuffer.
; DOC-002 source-contract mirror contract framebuffer_project_damage profile=framebuffer: Project pending damage intents into the selected BACK worklist.
; DOC-002 source-contract mirror contract framebuffer_queue_damage profile=framebuffer: Append one bounded damage intent to owner-local metadata.
; DOC-002 source-contract mirror contract gate_compose_impl profile=render: Compose the selected gate mutation and its intersecting overlays into BACK.
; DOC-002 source-contract mirror contract gate_compute_region profile=copy: Compute the bounded framebuffer region affected by the current gate.
; DOC-002 source-contract mirror contract gate_map_live profile=copy: Map the live gate region used for final composition.
; DOC-002 source-contract mirror contract gate_map_shadow profile=copy: Map the shadow gate region used for restoration.
; DOC-002 source-contract mirror contract gate_map_shadow_window profile=copy: Map the page window containing the current shadow gate region.
; DOC-002 source-contract mirror contract gate_region_from_shadow profile=copy: Translate a shadow-region identity into the live region representation.
; DOC-002 source-contract mirror contract gate_region_to_shadow profile=copy: Translate a live gate region into its shadow representation.
; DOC-002 source-contract mirror contract gate_set_player_region profile=copy: Add the player's footprint to the current gate damage region when they intersect.
; DOC-002 source-contract mirror contract merge_stage_pixel profile=render: Merge stage pixel.
; DOC-002 source-contract mirror contract player_compose_impl profile=render: Compose the player and its owner-local save-under history into BACK.
; DOC-002 source-contract mirror contract player_draw_impl profile=state: Draw the selected player sparse stream into BACK.
; DOC-002 source-contract mirror contract render_exposed_player profile=render: Render exposed player.
; DOC-002 source-contract mirror contract render_perimeter_reset profile=render: Render perimeter reset.
; DOC-002 source-contract mirror contract roam_bg_address profile=copy: Resolve the background-ring address for one roaming actor slot.
; DOC-002 source-contract mirror contract roam_capture_ring_row profile=copy: Capture one framebuffer row into a roaming actor background-ring slot.
; DOC-002 source-contract mirror contract roam_copy_bg_to_fb profile=copy: Restore a roaming actor background record into framebuffer pixels.
; DOC-002 source-contract mirror contract roam_copy_fb_to_bg profile=copy: Capture framebuffer pixels into a roaming actor background record.
; DOC-002 source-contract mirror contract roam_finish_shadow profile=copy: Finalize shadow metadata after roaming actor restoration.
; DOC-002 source-contract mirror contract roam_mark_underlay profile=copy: Mark the roaming actor underlay that must be captured after background work.
; DOC-002 source-contract mirror contract roam_old_slot profile=copy: Resolve the prior background-ring slot for one roaming actor.
; DOC-002 source-contract mirror contract roam_prepare_shadow profile=copy: Prepare shadow state for a roaming actor update.
; DOC-002 source-contract mirror contract roam_ring_slot profile=copy: Resolve the current background-ring slot for one roaming actor.
; DOC-002 source-contract mirror contract roam_set_final_union profile=copy: Commit the union of old and new roaming actor damage regions.
; DOC-002 source-contract mirror contract roam_snapshot_old profile=copy: Snapshot the prior roaming actor position and background ownership.
; DOC-002 source-contract mirror contract roam_update_background profile=copy: Update roaming actor background history after composition.
; DOC-002 source-contract mirror contract sparse_blit_fb profile=render: Decode a sparse sprite stream directly into framebuffer pixels.
; DOC-002 source-contract mirror contract sparse_blit_stage profile=render: Decode a sparse sprite stream into the bounded stage buffer.
; DOC-002 source-contract mirror contract sparse_enemy_stream profile=render: Resolve the sparse stream for the selected enemy frame.
; DOC-002 source-contract mirror contract sparse_player_stream profile=render: Resolve the sparse stream for the selected player frame.
; DOC-002 source-contract mirror ends.

        pragma  nodollarlocal,6809
        include "ladybug_runtime_symbols.inc"
        include "ladybug_presentation_symbols.inc"
        include "ladybug_shared_mode.inc"
        ifne COMPLETE_PROFILE
        include "gmc_loading.inc"
        endc
        org     $0800

        ifndef  PERSISTENT_FB
PERSISTENT_FB  equ 1
        endc

        jmp     enemy_init_impl  ; Tail-transfer to enemy_init_impl with the current caller return address.
        jmp     enemy_tick_impl  ; Tail-transfer to enemy_tick_impl with the current caller return address.
        jmp     enemy_release_impl  ; Tail-transfer to enemy_release_impl with the current caller return address.
        jmp     enemy_collect_impl  ; Tail-transfer to enemy_collect_impl with the current caller return address.
        jmp     player_compose_impl  ; Tail-transfer to player_compose_impl with the current caller return address.
        jmp     gate_compose_impl  ; Tail-transfer to gate_compose_impl with the current caller return address.
        jmp     player_draw_impl  ; Tail-transfer to player_draw_impl with the current caller return address.
        jmp     enemy_render_impl  ; Tail-transfer to enemy_render_impl with the current caller return address.
        jmp     frame_render_impl  ; Tail-transfer to frame_render_impl with the current caller return address.
        jmp     framebuffer_init_impl  ; Tail-transfer to framebuffer_init_impl with the current caller return address.
        jmp     framebuffer_irq_impl  ; Tail-transfer to framebuffer_irq_impl with the current caller return address.
        jmp     sparse_blit_fb  ; Tail-transfer to sparse_blit_fb with the current caller return address.
        jmp     build_enemy_nest_cache  ; Tail-transfer to build_enemy_nest_cache with the current caller return address.

; Enemy simulation and foreground intent fields live in the resident direct page. The following aliases name existing RAM and allocate no storage.
; === Variable ===
; Name: ENEMY_ANIM
; Type: Variable
; Category: runtime-state
; Summary: Shared two-bit enemy animation phase.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_tick_impl, compose_enemy_animation, build_enemy_nest_cache
; Writes: Resident reset, enemy_tick_impl and build_enemy_nest_cache
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_ANIM     equ $0054
; === Variable ===
; Name: ENEMY_TIMER
; Type: Variable
; Category: runtime-state
; Summary: Countdown until the shared enemy animation phase advances.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_tick_impl
; Writes: enemy_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_TIMER    equ $0055
; === Variable ===
; Name: ENEMY_ACTIVE
; Type: Variable
; Category: runtime-state
; Summary: Count of live enemy records, bounded by four.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_release_impl, enemy_skull_test, compose_enemy_zone, compose_enemy_animation
; Writes: enemy_release_impl, enemy_skull_test
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_ACTIVE   equ $0058
; === Variable ===
; Name: ENEMY_RELEASED
; Type: Variable
; Category: runtime-state
; Summary: Count of releases recorded by the enemy lifecycle.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_release_impl
; Writes: enemy_release_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_RELEASED equ $0059
; === Variable ===
; Name: VEG_STATE
; Type: Variable
; Category: runtime-state
; Summary: Nest vegetable lifecycle: absent, available or consumed.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_collect_impl, compose_enemy_zone, compose_enemy_animation
; Writes: enemy_release_impl, enemy_collect_impl, enemy_skull_test
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
VEG_STATE      equ $005A
; === Variable ===
; Name: FREEZE_TIMER
; Type: Variable
; Category: runtime-state
; Summary: 16-bit freeze countdown; rate_tick consumes one tick while movement is held.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Resident reset, enemy_collect_impl and rate_tick
; Side effects: None
; Invariants: Two-byte big-endian countdown in the direct page.
; === End ===
FREEZE_TIMER   equ $005B
; === Workspace ===
; Name: ENEMY_WORK
; Type: Workspace
; Category: runtime-state
; Summary: Scratch count or remaining slot index for the current scan.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_release_impl, enemy_tick_impl, colour_has_upper_bonus, actor_closure_restore
; Writes: The current enemy lifecycle, renderer or scanner
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_WORK     equ $005D
; === Workspace ===
; Name: ENEMY_PTR
; Type: Workspace
; Category: runtime-state
; Summary: Saved enemy record pointer during pursuit, legality and skull scans.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_choose_direction, enemy_direction_legal, enemy_skull_test
; Writes: enemy_skull_test
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_PTR      equ $005E
; === Variable ===
; Name: ENEMY_NEST_DIRTY
; Type: Variable
; Category: runtime-state
; Summary: Nest repaint request consumed by enemy rendering.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_release_impl, enemy_tick_impl, enemy_render_impl, enemy_collect_impl
; Writes: enemy_release_impl, enemy_tick_impl, enemy_render_impl, enemy_collect_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_NEST_DIRTY equ $0060
; === Workspace ===
; Name: ENEMY_MOVE
; Type: Workspace
; Category: runtime-state
; Summary: Accumulated enemy movement and nest intent bits for this tick.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_tick_impl, roam_set_prepare_union
; Writes: enemy_tick_impl
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_MOVE     equ $0061
; === Variable ===
; Name: ENEMY_DEATH_LATCH
; Type: Variable
; Category: runtime-state
; Summary: One-shot latch for enemy reset during the player death sequence.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_tick_impl
; Writes: enemy_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_DEATH_LATCH equ $0062
; @audit {"id":"enemy-copy-row","kind":"scratch","symbol":"ENEMY_ROW","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy renderer","lifetime":"Owned by the current copy operation: full-copy row counter; horizontal width then extra-byte flag; vertical packed row advance. No caller retains it after that operation.","initialization":"Selected full/horizontal/vertical capture initializes before use","clobbers":"roam_ring_slot and roam_bg_address preserve this byte; rub_columns reads the flag without changing it. Other render operations may overwrite it after capture returns."}
; === Workspace ===
; Name: ENEMY_ROW
; Type: Workspace
; Category: runtime-state
; Summary: Copy count or capture mode scratch for enemy background operations.
; Deep dive: maze-gates-and-enemy-motion
; Reads: roam_update_background, rub_columns, copy_fb_rows
; Writes: roam_update_background, rub_columns, roam_copy_fb_to_bg, copy_fb_rows
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_ROW      equ $0063
; === Variable ===
; Name: BOX_TIMER
; Type: Variable
; Category: runtime-state
; Summary: Perimeter timing countdown shared with the resident driver.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
BOX_TIMER      equ $004A
; === Variable ===
; Name: BOX_INDEX
; Type: Variable
; Category: runtime-state
; Summary: Current perimeter box ordinal, temporarily substituted during replay.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
BOX_INDEX      equ $004B
; === Variable ===
; Name: BOX_PHASE
; Type: Variable
; Category: runtime-state
; Summary: Current perimeter indicator colour phase.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
BOX_PHASE      equ $004C
; === Workspace ===
; Name: STAGE_COUNT
; Type: Workspace
; Category: runtime-state
; Summary: Remaining packed source bytes in the legacy stage sprite decoder.
; Deep dive: maze-gates-and-enemy-motion
; Reads: blit_stage_sprite
; Writes: blit_stage_sprite
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
STAGE_COUNT    equ $0064
; === Workspace ===
; Name: STAGE_PIXEL
; Type: Workspace
; Category: runtime-state
; Summary: Native palette pair held while computing a transparent merge mask.
; Deep dive: maze-gates-and-enemy-motion
; Reads: merge_stage_pixel
; Writes: merge_stage_pixel
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
STAGE_PIXEL    equ $0065
; === Workspace ===
; Name: STAGE_SOURCE
; Type: Workspace
; Category: runtime-state
; Summary: Packed source byte or enemy direction-and-phase suffix, depending on the active decoder.
; Deep dive: maze-gates-and-enemy-motion
; Reads: blit_stage_sprite
; Writes: blit_stage_sprite
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
STAGE_SOURCE   equ $0066
; === Variable ===
; Name: PLAYER_BG_VALID
; Type: Variable
; Category: runtime-state
; Summary: Validity byte for the current owner's player save-under.
; Deep dive: framebuffer-publication
; Reads: render_exposed_player, actor_closure_restore, actor_closure_draw, framebuffer_capture_back
; Writes: restore_player_visible, framebuffer_prepare_back, player_compose_impl, player_compose_entry
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_BG_VALID equ $006A       ; PLAYER_BG_PTR contains restorable pixels
; === Variable ===
; Name: PLAYER_TICK_PENDING
; Type: Variable
; Category: runtime-state
; Summary: Resident player tick work pending.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_TICK_PENDING equ $006B
; === Workspace ===
; Name: PLAYER_OLD_FB
; Type: Workspace
; Category: runtime-state
; Summary: Saved origin of the player's prior footprint on the render owner.
; Deep dive: maze-gates-and-enemy-motion
; Reads: render_exposed_player, actor_closure_restore, player_compose_impl
; Writes: framebuffer_prepare_back
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PLAYER_OLD_FB   equ $0067
; === Workspace ===
; Name: PLAYER_DX
; Type: Workspace
; Category: runtime-state
; Summary: Horizontal displacement scratch in legacy composition; clipped byte width during entry.
; Deep dive: maze-gates-and-enemy-motion
; Reads: restore_player_visible, player_compose_impl, player_compose_entry
; Writes: player_compose_impl, player_entry_width
; Side effects: None
; Invariants: Legacy composition stores a signed byte displacement. The persistent entry path stores a clipped width from 0 through 8.
; === End ===
PLAYER_DX       equ $006C
; === Workspace ===
; Name: PLAYER_DY
; Type: Workspace
; Category: runtime-state
; Summary: Signed vertical displacement scratch for legacy player composition.
; Deep dive: maze-gates-and-enemy-motion
; Reads: player_compose_impl
; Writes: player_compose_impl
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PLAYER_DY       equ $006D
; === Workspace ===
; Name: PLAYER_ROW
; Type: Workspace
; Category: runtime-state
; Summary: Remaining rows in the player capture, restore or composition loop.
; Deep dive: maze-gates-and-enemy-motion
; Reads: restore_player_visible, player_compose_impl, player_compose_entry
; Writes: restore_player_visible, player_compose_impl, player_compose_entry
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PLAYER_ROW      equ $006E
; === Variable ===
; Name: GATE_COMPOSE_MODE
; Type: Variable
; Category: runtime-state
; Summary: Chooses gate transition composition or final diagonal-dot restoration.
; Deep dive: maze-gates-and-enemy-motion
; Reads: gate_compose_impl
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
GATE_COMPOSE_MODE equ $006F
; === Workspace ===
; Name: GATE_RECT_FB
; Type: Workspace
; Category: runtime-state
; Summary: Framebuffer address of the top-left byte of the current copy rectangle.
; Deep dive: maze-gates-and-enemy-motion
; Reads: roam_set_prepare_union, gate_compute_region, gate_region_to_shadow, gate_region_from_shadow
; Writes: roam_prepare_shadow, roam_finish_shadow, roam_set_prepare_union, roam_set_final_union
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_RECT_FB    equ $0070
; === Workspace ===
; Name: GATE_RECT_WIDTH
; Type: Workspace
; Category: runtime-state
; Summary: Copy rectangle width in framebuffer bytes.
; Deep dive: maze-gates-and-enemy-motion
; Reads: roam_set_prepare_union, roam_set_final_union, gate_region_to_shadow, gate_region_from_shadow
; Writes: roam_prepare_shadow, roam_finish_shadow, roam_set_prepare_union, roam_set_final_union
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_RECT_WIDTH equ $0072
; === Workspace ===
; Name: GATE_RECT_ROWS
; Type: Workspace
; Category: runtime-state
; Summary: Copy rectangle height in scanlines.
; Deep dive: maze-gates-and-enemy-motion
; Reads: gate_region_to_shadow, gate_region_from_shadow
; Writes: roam_prepare_shadow, roam_finish_shadow, roam_set_prepare_union, roam_set_final_union
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_RECT_ROWS  equ $0073
; === Workspace ===
; Name: GATE_START_X
; Type: Workspace
; Category: runtime-state
; Summary: Left cell bound used for gate damage and actor overlap.
; Deep dive: maze-gates-and-enemy-motion
; Reads: gate_compute_region
; Writes: colour_mark_roaming, gate_compute_region
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_START_X    equ $0074
; === Workspace ===
; Name: GATE_START_Y
; Type: Workspace
; Category: runtime-state
; Summary: Top cell bound used for gate damage and actor overlap.
; Deep dive: maze-gates-and-enemy-motion
; Reads: gate_compute_region
; Writes: gate_compute_region
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_START_Y    equ $0075
; === Workspace ===
; Name: GATE_END_X
; Type: Workspace
; Category: runtime-state
; Summary: Right inclusive cell bound for gate damage and actor overlap.
; Deep dive: maze-gates-and-enemy-motion
; Reads: gate_compute_region
; Writes: colour_mark_roaming, gate_compute_region
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_END_X      equ $0076
; === Workspace ===
; Name: GATE_END_Y
; Type: Workspace
; Category: runtime-state
; Summary: Bottom inclusive cell bound for gate damage and actor overlap.
; Deep dive: maze-gates-and-enemy-motion
; Reads: gate_compute_region
; Writes: gate_compute_region
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_END_Y      equ $0077
; === Workspace ===
; Name: GATE_SHADOW_PAGE
; Type: Workspace
; Category: runtime-state
; Summary: Physical legacy shadow page currently selected through PAR5.
; Deep dive: maze-gates-and-enemy-motion
; Reads: gate_region_to_shadow, gate_region_from_shadow
; Writes: gate_map_shadow_window, gate_region_to_shadow, gate_region_from_shadow
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_SHADOW_PAGE equ $0078
; @audit {"id":"capture-direction-count","kind":"scratch","symbol":"GATE_COPY_COUNT","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy foreground renderer","lifetime":"Capture entry stores signed displacement high byte through roam_ring_slot; horizontal setup replaces it with physical column through roam_bg_address. Other copy operations later reuse it as a count.","initialization":"Each selected capture or restore path initializes before use","clobbers":"roam_ring_slot and roam_bg_address preserve this byte; no caller retains its value after the owning capture operation."}
; === Workspace ===
; Name: GATE_COPY_COUNT
; Type: Workspace
; Category: runtime-state
; Summary: Remaining column bytes or saved signed displacement during ring capture.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_choose_direction, roam_update_background, rub_columns, gate_region_to_shadow
; Writes: enemy_choose_direction, roam_update_background, gate_region_to_shadow, gate_region_from_shadow
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_COPY_COUNT equ $0079
; @audit {"id":"restore-row-count","kind":"scratch","symbol":"GATE_COPY_ROWS","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy renderer","lifetime":"Row-run count during restore/copy; wrapped restore invokes two bounded runs.","initialization":"Consuming loop writes count before reading","clobbers":"Copy/render callers must not retain this counter across callee execution"}
; === Workspace ===
; Name: GATE_COPY_ROWS
; Type: Workspace
; Category: runtime-state
; Summary: Remaining scanlines in the current restore or copy run.
; Deep dive: maze-gates-and-enemy-motion
; Reads: rub_columns, roam_copy_bg_to_fb, gate_region_to_shadow, gate_region_from_shadow
; Writes: rub_columns, roam_copy_bg_to_fb, gate_region_to_shadow, gate_region_from_shadow
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_COPY_ROWS  equ $007A
; === Workspace ===
; Name: GATE_WORK_ID
; Type: Workspace
; Category: runtime-state
; Summary: Zero-based legacy gate index or outer entity scan count.
; Deep dive: maze-gates-and-enemy-motion
; Reads: colour_mark_roaming, enemy_direction_legal, gate_compose_impl, gate_compute_region
; Writes: colour_mark_roaming, enemy_direction_legal, gate_compose_impl
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
GATE_WORK_ID    equ $007B
; === Workspace ===
; Name: ENEMY_CANDIDATE
; Type: Workspace
; Category: runtime-state
; Summary: Proposed direction ordinal for the live maze-legality test.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_choose_direction, enemy_direction_legal
; Writes: enemy_choose_direction
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_CANDIDATE equ $007C
; === Workspace ===
; Name: ENEMY_REVERSE
; Type: Workspace
; Category: runtime-state
; Summary: Reverse direction held back for the final fallback candidate.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_choose_direction
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_REVERSE   equ $007D
; === Workspace ===
; Name: ENEMY_ROAMING
; Type: Workspace
; Category: runtime-state
; Summary: Roaming state scratch in the legacy shadow compositor.
; Deep dive: maze-gates-and-enemy-motion
; Reads: roam_prepare_shadow, roam_finish_shadow
; Writes: roam_prepare_shadow
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_ROAMING   equ $007E
; === Variable ===
; Name: RENDER_FLAGS
; Type: Variable
; Category: runtime-state
; Summary: Primary request bits for foreground background and actor work.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_impl, framebuffer_project_damage, roam_mark_underlay, colour_prepare_nest
; Writes: frame_render_impl, frame_render_background, enemy_collect_impl, enemy_skull_test
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_FLAGS    equ $007F
; === Variable ===
; Name: RENDER_FLAGS2
; Type: Variable
; Category: runtime-state
; Summary: Secondary requests for popup, HUD, colour and perimeter work.
; Deep dive: maze-gates-and-enemy-motion
; Reads: colour_prepare_nest, frame_render_background
; Writes: frame_render_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_FLAGS2   equ $0080
; === Variable ===
; Name: RENDER_BOX_INDEX
; Type: Variable
; Category: runtime-state
; Summary: Perimeter box ordinal saved with the render request.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_BOX_INDEX equ $0081
; === Variable ===
; Name: RENDER_BOX_COLOR
; Type: Variable
; Category: runtime-state
; Summary: Palette value saved for a queued perimeter box repaint.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_BOX_COLOR equ $0082
; === Variable ===
; Name: RENDER_LETTER_X
; Type: Variable
; Category: runtime-state
; Summary: Tile column saved for the queued letter recolour.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_LETTER_X equ $0083
; === Variable ===
; Name: RENDER_LETTER_Y
; Type: Variable
; Category: runtime-state
; Summary: Tile row saved for the queued letter recolour.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_LETTER_Y equ $0084
; === Variable ===
; Name: RENDER_LETTER_COLOR
; Type: Variable
; Category: runtime-state
; Summary: Palette value saved for the queued letter recolour.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_LETTER_COLOR equ $0085
; === Workspace ===
; Name: ENEMY_OLD_VALID
; Type: Workspace
; Category: runtime-state
; Summary: Bitmask of previous enemy footprints with valid clean save-under.
; Deep dive: maze-gates-and-enemy-motion
; Reads: actor_closure_restore, framebuffer_prepare_back, roam_snapshot_old, roam_prepare_shadow
; Writes: framebuffer_prepare_back, roam_snapshot_old
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_OLD_VALID equ $0086
; === Variable ===
; Name: ENEMY_RENDER_FLAGS
; Type: Variable
; Category: runtime-state
; Summary: Control bits for nest initialization, structural and animation damage.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_init_impl, enemy_release_impl, enemy_tick_impl, enemy_render_impl
; Writes: enemy_init_impl, enemy_release_impl, enemy_tick_impl, enemy_render_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_RENDER_FLAGS equ $0087
; === Variable ===
; Name: RENDER_GATE_ID
; Type: Variable
; Category: runtime-state
; Summary: Primary queued gate identity, encoded as one plus its index.
; Deep dive: maze-gates-and-enemy-motion
; Reads: framebuffer_project_damage, frame_render_background, gate_compose_impl
; Writes: frame_render_impl, frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_GATE_ID  equ $0088
; === Variable ===
; Name: RENDER_GATE_MODE
; Type: Variable
; Category: runtime-state
; Summary: Primary gate repaint mode.
; Deep dive: maze-gates-and-enemy-motion
; Reads: framebuffer_project_damage, frame_render_background
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_GATE_MODE equ $0089
; === Variable ===
; Name: RENDER_GATE2_ID
; Type: Variable
; Category: runtime-state
; Summary: Secondary queued gate identity, encoded as one plus its index.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background
; Writes: frame_render_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_GATE2_ID equ $008A
; === Variable ===
; Name: RENDER_GATE2_MODE
; Type: Variable
; Category: runtime-state
; Summary: Secondary gate repaint mode.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_GATE2_MODE equ $008B
; === Variable ===
; Name: RENDER_ZONE_Y
; Type: Variable
; Category: runtime-state
; Summary: Entity row attached to the nest refresh intent.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: enemy_skull_test
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_ZONE_Y   equ $008C
; === Variable ===
; Name: RENDER_GATE_STYLE
; Type: Variable
; Category: runtime-state
; Summary: Style byte associated with the primary gate repaint.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_GATE_STYLE equ $008D
; === Variable ===
; Name: RENDER_GATE2_STYLE
; Type: Variable
; Category: runtime-state
; Summary: Style byte associated with the secondary gate repaint.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background, framebuffer_project_damage
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RENDER_GATE2_STYLE equ $008E
; The IRQ and foreground share direct-page identities and counters even when PAR5 is borrowed by another subsystem.
; === Variable ===
; Name: FB_FRONT_ID
; Type: Variable
; Category: runtime-state
; Summary: Vbord-owned identifier for the framebuffer scanned by the display.
; Deep dive: framebuffer-publication
; Reads: framebuffer_prepare_back, framebuffer_irq_impl
; Writes: framebuffer_init_impl, framebuffer_irq_impl
; Side effects: None
; Invariants: The GIME display offset and FRONT ID change together at the IRQ commit point during gameplay.
; === End ===
FB_FRONT_ID    equ $008F
; === Variable ===
; Name: FB_BACK_ID
; Type: Variable
; Category: runtime-state
; Summary: Logical BACK owner byte, adjacent to PENDING.
; Deep dive: framebuffer-publication
; Reads: framebuffer_queue_damage, framebuffer_prepare_back, framebuffer_irq_impl, roam_bg_address
; Writes: framebuffer_irq_impl
; Side effects: None
; Invariants: Gameplay prepares the writable owner only when it differs from FRONT. Presentation also uses temporary compatibility owner 2.
; === End ===
FB_BACK_ID     equ $0090
; === Variable ===
; Name: FB_RENDER_PENDING
; Type: Variable
; Category: runtime-state
; Summary: Completed BACK transaction ready for Vbord commit.
; Deep dive: framebuffer-publication
; Reads: framebuffer_irq_impl
; Writes: framebuffer_init_impl, framebuffer_finish_back, framebuffer_irq_impl
; Side effects: None
; Invariants: Foreground sets readiness after finishing BACK and capturing its metadata. The IRQ consumes it when committing.
; === End ===
FB_RENDER_PENDING equ $0091
; === Variable ===
; Name: FB_COMMIT_SEQ
; Type: Variable
; Category: runtime-state
; Summary: 16-bit count of completed framebuffer commits.
; Deep dive: framebuffer-publication
; Reads: framebuffer_irq_impl
; Writes: framebuffer_init_impl, framebuffer_irq_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
FB_COMMIT_SEQ  equ $0092
; === Variable ===
; Name: FB_SIM_SEQ
; Type: Variable
; Category: runtime-state
; Summary: 16-bit simulation sequence advanced with a completed commit.
; Deep dive: framebuffer-publication
; Reads: framebuffer_irq_impl
; Writes: framebuffer_init_impl, framebuffer_irq_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
FB_SIM_SEQ     equ $0094
; === Variable ===
; Name: FB_MISSED_COMMIT
; Type: Variable
; Category: runtime-state
; Summary: 16-bit count of Vbord intervals that find a render still active.
; Deep dive: framebuffer-publication
; Reads: framebuffer_irq_impl
; Writes: framebuffer_init_impl, framebuffer_irq_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
FB_MISSED_COMMIT equ $0096
; === Variable ===
; Name: FB_RENDER_ACTIVE
; Type: Variable
; Category: runtime-state
; Summary: Foreground rendering is in progress against BACK.
; Deep dive: framebuffer-publication
; Reads: framebuffer_irq_impl
; Writes: frame_render_impl, framebuffer_prepare_back, framebuffer_finish_back
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
FB_RENDER_ACTIVE equ $0098
; === Variable ===
; Name: FB_WRITE_FRONT_FAULT
; Type: Variable
; Category: runtime-state
; Summary: Count of attempts to prepare BACK while it aliases FRONT.
; Deep dive: framebuffer-publication
; Reads: framebuffer_prepare_back
; Writes: framebuffer_init_impl, framebuffer_prepare_back
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
FB_WRITE_FRONT_FAULT equ $0099
; === Variable ===
; Name: FB_INIT_STATE
; Type: Variable
; Category: runtime-state
; Summary: Owner metadata hydration and commit protocol initialized.
; Deep dive: framebuffer-publication
; Reads: frame_render_impl, framebuffer_prepare_back, framebuffer_finish_back, framebuffer_begin_fallback
; Writes: framebuffer_init_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
FB_INIT_STATE  equ $009A
; === Workspace ===
; Name: ENEMY_CAPTURE_DIRTY
; Type: Workspace
; Category: runtime-state
; Summary: Per-actor mask requiring a full capture instead of strip reuse.
; Deep dive: maze-gates-and-enemy-motion
; Reads: roam_update_background
; Writes: frame_render_impl, roam_mark_underlay, colour_prepare_nest
; Side effects: None
; Invariants: A set bit suppresses strip reuse for that slot in the current BACK transaction.
; === End ===
ENEMY_CAPTURE_DIRTY equ $009B
; Mirrored page-$34 state.  $A89C is reserved between the ring bytes and
; framebuffer ledgers; keep it separate from direct-page RING_BASE ($009E).
; @audit {"id":"entity-cache-colour","kind":"scratch","symbol":"ENTITY_CACHE_COLOR","width":1,"mapping":"physical-page-34","phases":["foreground"],"owner":"entity colour cache","lifetime":"Persistent across render calls until recolour invalidation, separate from direct-page ring pointer.","initialization":"colour_prepare_nest compares and updates colour validity","clobbers":"Caller must not retain contents across the named owner operation."}
; === Variable ===
; Name: ENTITY_CACHE_COLOR
; Type: Variable
; Category: runtime-state
; Summary: Palette identity of the cached sparse entity art.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENTITY_CACHE_COLOR equ $A89C       ; shared sparse-cache colour validity
; Isolated BUG086 fit candidate: enemy state0 bit0 active, bits4..6 type0..7.
; === Variable ===
; Name: ENEMY_NORMAL_CURSOR
; Type: Variable
; Category: runtime-state
; Summary: Low two bits cycle the four ordinary spawn choices on later stages.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_release_impl
; Writes: Resident reset and enemy_release_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_NORMAL_CURSOR equ $A89D
; === Variable ===
; Name: ENEMY_PENDING_TYPE
; Type: Variable
; Category: runtime-state
; Summary: Unpacked replacement type when nonnegative; negative selects the ordinary preview.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_release_impl
; Writes: Resident reset, enemy_release_impl and enemy_skull_test
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_PENDING_TYPE equ $A89E
; === Variable ===
; Name: ENEMY_CACHE_TYPE
; Type: Variable
; Category: runtime-state
; Summary: Packed dormant preview type last used to build the nest cache.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_CACHE_TYPE equ $A89F
ENEMY_CACHE_GUARD_HELPER equ $A8A0
ENEMY_NORMAL_HELPER equ $A8AC
ENEMY_PREVIEW_HELPER equ $A8C5
ENEMY_FRAME_NUMBER equ $A8D2
efn_normal equ ENEMY_NORMAL_HELPER
efn_preview equ ENEMY_PREVIEW_HELPER
efn_cache_guard equ ENEMY_CACHE_GUARD_HELPER
enemy_frame_number equ ENEMY_FRAME_NUMBER

; === Workspace ===
; Name: RING_PHASE
; Type: Workspace
; Category: runtime-state
; Summary: Packed physical row and column rotation for the current owner-local save-under.
; Deep dive: framebuffer-publication
; Reads: roam_update_background, roam_capture_ring_row, roam_copy_bg_to_fb
; Writes: roam_update_background, rub_columns, roam_copy_bg_to_fb
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
RING_PHASE     equ $009C
; @audit {"id":"capture-row-phase","kind":"scratch","symbol":"RING_ROW","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy foreground renderer","lifetime":"Capture horizontal setup uses exposed column then row index; vertical capture uses packed row nibble advancing by $10. Restore uses unpacked row index. Each operation initializes its own representation.","initialization":"Each selected capture or restore path initializes before use","clobbers":"Capture callees roam_bg_address, rub_columns and roam_capture_ring_row preserve this byte; owning capture/restore loops update it. It is not retained between operations."}
; === Workspace ===
; Name: RING_ROW
; Type: Workspace
; Category: runtime-state
; Summary: Current row or packed row rotation scratch for ring capture and restore.
; Deep dive: framebuffer-publication
; Reads: roam_update_background, rub_columns, roam_copy_bg_to_fb
; Writes: roam_update_background, rub_columns, roam_copy_bg_to_fb
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
RING_ROW       equ $009D
; @audit {"id":"ring-base","kind":"scratch","symbol":"RING_BASE","width":2,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy background renderer","lifetime":"Pointer lives across ring row capture/restore; dispatch also reuses both bytes. $009F is not free.","initialization":"roam_bg_address and row-copy setup assign the pointer before use","clobbers":"Caller must not retain contents across the named owner operation."}
; === Workspace ===
; Name: RING_BASE
; Type: Workspace
; Category: runtime-state
; Summary: Two-byte ring base or selected row copier address during restoration.
; Deep dive: framebuffer-publication
; Reads: rub_columns, roam_copy_bg_to_fb
; Writes: rub_columns, roam_copy_bg_to_fb
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
RING_BASE      equ $009E
; === Variable ===
; Name: INITIAL_ENTRY_STATE
; Type: Variable
; Category: runtime-state
; Summary: Player entry phase, including waiting, walkout and maze entry.
; Deep dive: maze-gates-and-enemy-motion
; Reads: actor_closure_restore, actor_closure_draw, player_entry_width
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
INITIAL_ENTRY_STATE equ $00A0
; === Workspace ===
; Name: PLAYER_VISIBLE_ROWS
; Type: Workspace
; Category: runtime-state
; Summary: Visible captured row count for the current or hydrated player footprint.
; Deep dive: maze-gates-and-enemy-motion
; Reads: framebuffer_capture_back, framebuffer_capture_a, player_compose_entry, player_visible_rows
; Writes: framebuffer_prepare_back, player_compose_entry, player_visible_rows
; Side effects: None
; Invariants: Persistent HUD entry uses horizontal clipping with 16 rows. The legacy path clips vertically to the bottom of the display.
; === End ===
PLAYER_VISIBLE_ROWS equ $00A1
ENTRY_INACTIVE equ 0
ENTRY_WAIT_STAGE equ 1
ENTRY_WALKOUT equ 2
ENTRY_OFFSCREEN equ 3
ENTRY_MAZE_ENTRY equ 4
; === Workspace ===
; Name: PLAYER_BG_PTR
; Type: Workspace
; Category: runtime-state
; Summary: Pointer to the player save-under owned by the selected BACK.
; Deep dive: framebuffer-publication
; Reads: restore_player_visible, player_compose_impl, player_compose_entry
; Writes: framebuffer_prepare_back
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PLAYER_BG_PTR  equ $00A2        ; selected A/B player save-under buffer
; === Variable ===
; Name: GATE_ID
; Type: Variable
; Category: runtime-state
; Summary: Zero-based gate identity used by resident drawing helpers.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: gate_compose_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
GATE_ID         equ $0013
; === Variable ===
; Name: GATE_X
; Type: Variable
; Category: runtime-state
; Summary: Gate cell column for bounds and live legality checks.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_direction_legal, gate_compute_region
; Writes: enemy_direction_legal, gate_compute_region
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
GATE_X          equ $0014
; === Variable ===
; Name: GATE_Y
; Type: Variable
; Category: runtime-state
; Summary: Gate cell row for bounds and live legality checks.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_direction_legal, gate_compute_region
; Writes: enemy_direction_legal, gate_compute_region
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
GATE_Y          equ $0015
; === Variable ===
; Name: GATE_ANIM_ID
; Type: Variable
; Category: runtime-state
; Summary: Resident gate animation identity.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
GATE_ANIM_ID    equ $0019
; === Variable ===
; Name: TEST_X
; Type: Variable
; Category: runtime-state
; Summary: Maze cell column argument to the resident tile painter.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
TEST_X          equ $0010
; === Variable ===
; Name: TEST_Y
; Type: Variable
; Category: runtime-state
; Summary: Maze cell row argument to the resident tile painter.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
TEST_Y          equ $0011
; === Variable ===
; Name: HUD_X
; Type: Variable
; Category: runtime-state
; Summary: Requested HUD repaint column.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
HUD_X           equ $0027
; === Variable ===
; Name: HUD_Y
; Type: Variable
; Category: runtime-state
; Summary: Requested HUD repaint row.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
HUD_Y           equ $0028
; === Variable ===
; Name: HUD_COLOR
; Type: Variable
; Category: runtime-state
; Summary: Palette value used by resident HUD or perimeter painters.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: frame_render_background
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
HUD_COLOR       equ $0029
; === Variable ===
; Name: PLAYER_CELL_X
; Type: Variable
; Category: runtime-state
; Summary: Logical player maze column.
; Deep dive: maze-gates-and-enemy-motion
; Reads: framebuffer_project_damage, framebuffer_queue_damage, frame_render_background, enemy_collect_impl
; Writes: framebuffer_project_damage
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_CELL_X  equ $0009
; === Variable ===
; Name: PLAYER_CELL_Y
; Type: Variable
; Category: runtime-state
; Summary: Logical player maze row.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background, enemy_collect_impl
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_CELL_Y  equ $000A
; === Variable ===
; Name: PLAYER_FB
; Type: Variable
; Category: runtime-state
; Summary: Framebuffer pointer for the player's current sprite origin.
; Deep dive: maze-gates-and-enemy-motion
; Reads: render_exposed_player, restore_player_visible, actor_closure_restore, framebuffer_capture_back
; Writes: render_exposed_player, actor_closure_restore
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_FB      equ $000B
; === Variable ===
; Name: PLAYER_DIR
; Type: Variable
; Category: runtime-state
; Summary: Current player direction; DIR_NONE stops movement.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: enemy_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_DIR     equ $0006
; === Variable ===
; Name: PLAYER_FACE
; Type: Variable
; Category: runtime-state
; Summary: Facing direction used to choose the sparse player frame group.
; Deep dive: maze-gates-and-enemy-motion
; Reads: player_compose_impl, player_compose_entry, player_draw_impl
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_FACE    equ $0007
; === Variable ===
; Name: PLAYER_WANT
; Type: Variable
; Category: runtime-state
; Summary: Requested player direction; cleared to DIR_NONE on enemy contact.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: enemy_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_WANT    equ $000F
; === Variable ===
; Name: PLAYER_ANIM
; Type: Variable
; Category: runtime-state
; Summary: Frame phase within the player's facing group.
; Deep dive: maze-gates-and-enemy-motion
; Reads: player_compose_impl, player_compose_entry, player_draw_impl
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_ANIM    equ $004F
; === Variable ===
; Name: DEATH_STATE
; Type: Variable
; Category: runtime-state
; Summary: Player death sequence state, zero while alive.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_release_impl, enemy_tick_impl, frame_render_background, actor_closure_draw
; Writes: enemy_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
DEATH_STATE    equ $004D
; === Variable ===
; Name: DEATH_FRAME
; Type: Variable
; Category: runtime-state
; Summary: Selected death sprite frame; $FF suppresses drawing.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background, actor_closure_draw
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
DEATH_FRAME    equ $004E
; === Variable ===
; Name: PICKUP_TIMER
; Type: Variable
; Category: runtime-state
; Summary: Score popup timing byte; nonzero pauses enemy movement.
; Deep dive: maze-gates-and-enemy-motion
; Reads: frame_render_background, actor_closure_draw
; Writes: Resident pickup and score-popup lifecycle
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PICKUP_TIMER   equ $0051
; === Variable ===
; Name: PLAYER_ERASED
; Type: Variable
; Category: runtime-state
; Summary: The old player footprint was erased and needs recomposition.
; Deep dive: maze-gates-and-enemy-motion
; Reads: framebuffer_project_damage, frame_render_background, render_exposed_player, actor_closure_draw
; Writes: frame_render_impl, framebuffer_project_damage, actor_closure_restore
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PLAYER_ERASED equ $0069
; === Variable ===
; Name: SCORE_BCD
; Type: Variable
; Category: runtime-state
; Summary: Three-byte packed-decimal player score.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_collect_impl
; Writes: enemy_collect_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
SCORE_BCD      equ $001D
; === Variable ===
; Name: HIGH_BCD
; Type: Variable
; Category: runtime-state
; Summary: Three-byte packed-decimal high score.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: enemy_collect_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
HIGH_BCD       equ $0020
; === Variable ===
; Name: STAGE
; Type: Variable
; Category: runtime-state
; Summary: One-based current part number, with zero possible after counter wrap.
; Deep dive: maze-gates-and-enemy-motion
; Reads: draw_vegetable_stage
; Writes: Resident game and stage lifecycle
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
STAGE          equ $0024
; === Variable ===
; Name: ENTITY_COUNT
; Type: Variable
; Category: runtime-state
; Summary: Number of semantic entity records in the active prefix.
; Deep dive: maze-gates-and-enemy-motion
; Reads: colour_has_upper_bonus, colour_mark_roaming, enemy_skull_test
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENTITY_COUNT   equ $0032
; === Workspace ===
; Name: ENTITY_PTR
; Type: Workspace
; Category: runtime-state
; Summary: Saved pointer to the live entity being scanned.
; Deep dive: maze-gates-and-enemy-motion
; Reads: colour_mark_roaming
; Writes: colour_mark_roaming
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENTITY_PTR     equ $003E
; === Workspace ===
; Name: ENTITY_X
; Type: Workspace
; Category: runtime-state
; Summary: Temporary entity or candidate cell column.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_direction_legal
; Writes: enemy_direction_legal, enemy_skull_test
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENTITY_X       equ $0036
; === Workspace ===
; Name: ENTITY_Y
; Type: Workspace
; Category: runtime-state
; Summary: Temporary entity or candidate cell row.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_direction_legal
; Writes: enemy_direction_legal, enemy_skull_test
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENTITY_Y       equ $0037
; === Variable ===
; Name: RNG_STATE
; Type: Variable
; Category: runtime-state
; Summary: Resident random state; the low byte seeds fallback direction order.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_choose_direction
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
RNG_STATE      equ $0034
; === Variable ===
; Name: LAST_FRAME
; Type: Variable
; Category: runtime-state
; Summary: Resident last-serviced frame counter.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
LAST_FRAME     equ $0000
; === Variable ===
; Name: FRAMES
; Type: Variable
; Category: runtime-state
; Summary: 16-bit vertical-border frame counter.
; Deep dive: maze-gates-and-enemy-motion
; Reads: framebuffer_irq_impl
; Writes: framebuffer_irq_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
FRAMES         equ $0002

RF_ENTITIES    equ $08
RF_PLAYER      equ $01
RF_HUD         equ $02
RF_LIVES       equ $04
RF_BOX         equ $10
RF_DOT         equ $20
RF_STAGE       equ $40
RF_DEATH       equ $80
RF2_POPUP      equ $01
RF2_MULTIPLIER equ $02
RF2_LETTER     equ $04
RF2_PERIM_RESET equ $08
RF2_COLOUR     equ $10
ERF_INIT       equ $01
ERF_DIRTY      equ $02
ERF_ZONE_REFRESH equ $04
ERF_NEST       equ $08
ERF_NEST_ANIM  equ $10
ERF_ZONE_ENTITY equ $80        ; transient resident request: overlay entities in nest stage
COLOR_WHITE    equ 6

; Page-$34 holds game-state records and owner histories. The compact actor stage at $1800 stays mapped while the stream decoder borrows PAR5.
; === Variable ===
; Name: ENTITY_TABLE
; Type: Variable
; Category: runtime-state
; Summary: Four-byte semantic entity records with cell coordinates and type.
; Deep dive: maze-gates-and-enemy-motion
; Reads: colour_has_upper_bonus, colour_mark_roaming, enemy_skull_test
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENTITY_TABLE   equ $A380
; === Workspace ===
; Name: PLAYER_BG
; Type: Workspace
; Category: runtime-state
; Summary: Owner A's 128-byte player save-under.
; Deep dive: framebuffer-publication
; Reads: framebuffer_init_impl, framebuffer_prepare_back
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PLAYER_BG      equ $A300
; === Workspace ===
; Name: ACTOR_STAGE
; Type: Workspace
; Category: runtime-state
; Summary: Unbanked actor composition workspace shared by player and nest drawing.
; Deep dive: maze-gates-and-enemy-motion
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ACTOR_STAGE    equ $1800        ; always-mapped low-RAM sparse decode surface
; === Workspace ===
; Name: PLAYER_STAGE
; Type: Workspace
; Category: runtime-state
; Summary: Native stage surface for the current player sprite and its clean background.
; Deep dive: maze-gates-and-enemy-motion
; Reads: player_compose_impl, player_compose_entry
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PLAYER_STAGE   equ ACTOR_STAGE
; === Workspace ===
; Name: PLAYER_OLD_STAGE
; Type: Workspace
; Category: runtime-state
; Summary: Native staging area for the prior player footprint during legacy repair.
; Deep dive: maze-gates-and-enemy-motion
; Reads: player_compose_impl
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PLAYER_OLD_STAGE equ ACTOR_STAGE+128
ENTITY_SKULL   equ 1
; === Variable ===
; Name: ENEMY_TABLE
; Type: Variable
; Category: runtime-state
; Summary: Four eight-byte enemy records; record byte zero combines active bit and packed type.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_release_impl, enemy_tick_impl, actor_closure_restore, actor_closure_draw
; Writes: Resident reset, enemy_release_impl, enemy_tick_impl, enemy_skull_test and actor_closure_draw
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_TABLE    equ $A470
; === Variable ===
; Name: GATE_STATE
; Type: Variable
; Category: runtime-state
; Summary: Live state bytes indexed by zero-based gate identity.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_direction_legal
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
GATE_STATE     equ $A240
; === Workspace ===
; Name: ENEMY_ZONE_BG
; Type: Workspace
; Category: runtime-state
; Summary: Clean compact nest underlay with 32 rows of eight bytes each.
; Deep dive: maze-gates-and-enemy-motion
; Reads: compose_enemy_zone, capture_zone_bg, build_enemy_nest_cache
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_ZONE_BG  equ $A490
; === Workspace ===
; Name: ENEMY_NEST_CACHE
; Type: Workspace
; Category: runtime-state
; Summary: Four 128-byte dormant frames composed over the lower nest.
; Deep dive: maze-gates-and-enemy-motion
; Reads: compose_enemy_animation, build_enemy_nest_cache
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_NEST_CACHE equ $AD80      ; four native dormant frames, 4 * 128 bytes
; === Workspace ===
; Name: ENEMY_ZONE_STAGE
; Type: Workspace
; Category: runtime-state
; Summary: Compact 32-row nest staging surface over the shared actor workspace.
; Deep dive: maze-gates-and-enemy-motion
; Reads: compose_enemy_zone, build_enemy_nest_cache
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_ZONE_STAGE equ ACTOR_STAGE
; === Workspace ===
; Name: ENEMY_BG_BASE
; Type: Workspace
; Category: runtime-state
; Summary: Owner A's four 128-byte roaming save-under slots.
; Deep dive: framebuffer-publication
; Reads: framebuffer_init_impl, roam_bg_address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_BG_BASE  equ $A690
; === Workspace ===
; Name: ENEMY_OLD_FB
; Type: Workspace
; Category: runtime-state
; Summary: Four prior framebuffer pointers, indexed in enemy record order.
; Deep dive: maze-gates-and-enemy-motion
; Reads: framebuffer_prepare_back, roam_snapshot_old, roam_old_slot
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_OLD_FB   equ $A890
; === Workspace ===
; Name: ENEMY_BG_RING
; Type: Workspace
; Category: runtime-state
; Summary: Four owner-local packed row and column phases for roaming save-under.
; Deep dive: framebuffer-publication
; Reads: framebuffer_capture_back, framebuffer_capture_a, roam_ring_slot
; Writes: framebuffer_prepare_back
; Side effects: None
; Invariants: Each slot packs the physical row in its high nibble and the column phase in bits 2:0.
; === End ===
ENEMY_BG_RING  equ $A898        ; packed row/column phase for current BACK
; === Workspace ===
; Name: FB_META_A
; Type: Workspace
; Category: runtime-state
; Summary: Owner A's 256-byte restoration and damage ledger.
; Deep dive: framebuffer-publication
; Reads: framebuffer_back_meta and owner hydration
; Writes: owner capture and pending damage replay/queue
; Side effects: None
; Invariants: The two owner ledgers have identical offsets and belong to physical page $34.
; === End ===
FB_META_A      equ $A900        ; 256-byte A ownership/damage ledger
; === Workspace ===
; Name: FB_META_B
; Type: Workspace
; Category: runtime-state
; Summary: Owner B's 256-byte restoration and damage ledger.
; Deep dive: framebuffer-publication
; Reads: framebuffer_back_meta and owner hydration
; Writes: owner capture and pending damage replay/queue
; Side effects: None
; Invariants: The two owner ledgers have identical offsets and belong to physical page $34.
; === End ===
FB_META_B      equ $AA00        ; 256-byte B ownership/damage ledger
; === Workspace ===
; Name: PLAYER_BG_B
; Type: Workspace
; Category: runtime-state
; Summary: Owner B's 128-byte player save-under.
; Deep dive: framebuffer-publication
; Reads: framebuffer_init_impl, framebuffer_prepare_back
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PLAYER_BG_B    equ $AB00        ; B-side player restoration bytes
; === Workspace ===
; Name: ENEMY_BG_B
; Type: Workspace
; Category: runtime-state
; Summary: Owner B's four 128-byte roaming save-under slots.
; Deep dive: framebuffer-publication
; Reads: framebuffer_init_impl, roam_bg_address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_BG_B     equ $AB80        ; four B-side enemy restoration buffers
; Each owner uses the same ledger offsets. Actor save-under pixels live outside the ledger; this format stores locations, validity and pending coverage.
FBM_STATE      equ 0
FBM_DAMAGE     equ 1
FBM_PLAYER_VALID equ 2
FBM_PLAYER_RESERVED equ 3
FBM_PLAYER_FB  equ 4
FBM_ENEMIES   equ 8
FBM_ENEMY_RESERVED equ 40
FBM_ENEMY_RINGS equ 44
FBM_MAZE_DAMAGE equ 48          ; 72-byte, 576-cell reserved ledger
FBM_GATE_DAMAGE equ 120         ; three-byte, 20-gate reserved ledger
FBM_ENTITY_DAMAGE equ 123       ; twelve-byte record ledger
FBM_PERIM_DAMAGE equ 135        ; twelve-byte, 92-box reserved ledger
FBM_HUD_DAMAGE equ 147
FBM_NEST_DAMAGE equ 149
FBM_PRESENT_DAMAGE equ 150
FBM_PENDING_INTENTS equ 160       ; 18-byte intent block plus dot cell coverage
FBM_VALID      equ $01
FBM_FULL_REBUILD equ $02
ENEMY_ZONE_FB  equ $4DEC
ENEMY_FB       equ $57EC
SPRITE_SOURCE_SIZE equ 64
ENEMY_ZONE_ROWS equ 32
RECORD_SIZE    equ 8
DIR_NONE       equ $FF
GIME_PAR1      equ $FFA1
GIME_PAR5      equ $FFA5
PERIMETER_RESET_HELPER equ $06B2
GIME_IRQEN     equ $FF92
GIME_VOFF1     equ $FF9D
        ifne    PERSISTENT_FB
FB_SCRATCH_PAGE0 equ $28
        else
FB_SCRATCH_PAGE0 equ $2C
        endc
FB_B_PAGE0     equ $2C
LIVE_PAGE0     equ $30
SPARSE_ENEMY_PAYLOAD_PAGE equ $35
SPARSE_PLAYER_PAYLOAD_PAGE equ $39
; === Table ===
; Name: SPARSE_ENEMY_INDEX_ADDR
; Type: Table
; Category: lookup
; Summary: Generated enemy frame directory containing page and 16-bit stream address triples.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: sparse_enemy_stream
; Writes: None
; Side effects: None
; Invariants: Three bytes per generated record: physical page, then big-endian CPU stream address.
; === End ===
SPARSE_ENEMY_INDEX_ADDR equ $A000
; === Table ===
; Name: SPARSE_PLAYER_INDEX_ADDR
; Type: Table
; Category: lookup
; Summary: Generated player frame directory containing page and 16-bit stream address triples.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: sparse_player_stream
; Writes: None
; Side effects: None
; Invariants: Three bytes per generated record: physical page, then big-endian CPU stream address.
; === End ===
SPARSE_PLAYER_INDEX_ADDR equ $A000

; Record: active, framebuffer pointer, pixel phase, cell x, cell y,
; saved-background valid, selected direction.
; === Subroutine ===
; Name: enemy_init_impl
; Type: Subroutine
; Category: state
; Summary: Reset enemy state and request a fresh nest composition.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: Reset gameplay records and a dirty nest intent
; Clobbers: D, X, Y, U, CC (includes resident reset)
; Reads: ENEMY_RENDER_FLAGS
; Writes: Enemy reset state; ENEMY_RENDER_FLAGS
; Side effects: None
; Invariants: ERF_INIT is consumed by the stage capture path.
; Other entry points: None
; === End ===
enemy_init_impl
        lbsr    reset_enemy_state  ; Reset resident enemy lifecycle and record state.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     #ERF_INIT|ERF_DIRTY  ; Set the indicated bits of A from ERF_INIT|ERF_DIRTY.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: enemy_release_impl
; Type: Subroutine
; Category: movement
; Summary: Place the next eligible enemy at the den origin and expose the vegetable at four active enemies.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: New record and counters on success
; Clobbers: D, X, CC
; Reads: DEATH_STATE, ENEMY_ACTIVE, ENEMY_PENDING_TYPE, ENEMY_TABLE, STAGE
; Writes: ENEMY_TABLE, ENEMY_WORK, ENEMY_NORMAL_CURSOR, ENEMY_PENDING_TYPE, ENEMY_ACTIVE, ENEMY_RELEASED, ENEMY_NEST_DIRTY, ENEMY_RENDER_FLAGS, VEG_STATE
; Side effects: None
; Invariants: Only a vacant record is reused. New actors face north and have no save-under.
; Other entry points: None
; === End ===
enemy_release_impl
        tst     DEATH_STATE     ; Test player death sequence state, zero while alive without modifying it.
        bne     er_done         ; Branch if this entry cannot release another actor or has completed the release (Z clear).
        lda     ENEMY_ACTIVE    ; Read count of live enemy records, bounded by four into A.
        cmpa    #4              ; Compare A with 4; keep A intact.
        bhs     er_done         ; Branch if this entry cannot release another actor or has completed the release (unsigned at least).
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
; Find a vacant record before consuming a queued type or advancing the ordinary cursor.
er_find
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     er_use          ; Branch if the active/type byte marks a vacant slot (Z set).
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     er_find         ; Repeat at er_find while the decremented count is nonzero.
        rts                     ; Return to the caller.
; A nonnegative pending type represents a skull replacement. Pack the selected type with the active bit before installing the record.
er_use
        lda     ENEMY_PENDING_TYPE  ; Read the unpacked replacement selector. BPL uses its sign to distinguish an available replacement.
        bpl     er_kind_ready   ; Use the stored replacement when its sign bit is clear.
        lbsr    efn_normal      ; Call efn_normal to resolve the ordinary spawn type for the current stage and cursor.
        inc     ENEMY_NORMAL_CURSOR  ; Advance the ordinary type sequence only after choosing an ordinary spawn.
er_kind_ready
        lsla                    ; Move the packed identity one bit toward the high nibble of A.
        lsla                    ; Move the packed identity one bit toward the high nibble of A.
        lsla                    ; Move the packed identity one bit toward the high nibble of A.
        lsla                    ; Move the packed identity one bit toward the high nibble of A.
        inca                    ; Set the active bit after moving the type into the high nibble.
        sta     ,x              ; Write a byte from A to enemy record active/type byte.
        coma                    ; Make the pending slot negative so the next normal release uses the cursor.
        sta     ENEMY_PENDING_TYPE  ; Store A in unpacked replacement type when nonnegative.
        ldd     #ENEMY_FB       ; Load the lower nest sprite origin for the newly active actor.
        std     1,x             ; Install the initial two-byte framebuffer origin in the chosen record.
        clr     3,x             ; Clear enemy record sub-cell movement phase and update the result flags.
        lda     #12             ; Load 12 into A.
        sta     4,x             ; Install nest spawn column 12.
        sta     5,x             ; Install nest spawn row 12.
        clr     6,x             ; Mark the new record as lacking roaming save-under.
        clr     7,x              ; verified den exit begins North
        inc     ENEMY_ACTIVE    ; Increment count of live enemy records, bounded by four and update the result flags.
        inc     ENEMY_RELEASED  ; Increment count of releases recorded by the enemy lifecycle and update the result flags.
        inc     ENEMY_NEST_DIRTY  ; Increment nest repaint request consumed by enemy rendering and update the result flags.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     #ERF_DIRTY|ERF_NEST  ; Set the indicated bits of A from ERF_DIRTY|ERF_NEST.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
        lda     ENEMY_ACTIVE    ; Read count of live enemy records, bounded by four into A.
        cmpa    #4              ; Compare A with 4; keep A intact.
        bne     er_done         ; Branch if this entry cannot release another actor or has completed the release (Z clear).
        lda     #1              ; Load 1 into A.
        sta     VEG_STATE       ; Store A in VEG_STATE.
er_done
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: enemy_tick_impl
; Type: Subroutine
; Category: movement
; Summary: Advance enemy contact, animation, rate admission and movement for one simulation tick.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: Updated actor records, death state and accumulated render intents
; Clobbers: D, X, Y, U, CC
; Reads: Enemy and player records, rate state, maze and entity state
; Writes: Enemy records, old footprint snapshot, animation and rate state, movement scratch, death state and render intents
; Side effects: None
; Invariants: Contact is checked even on ticks where the movement gate stays closed.
; Other entry points: et_find_movement - Alive path with animation advanced; run the mapped rate gate before scanning actors.
; === End ===
enemy_tick_impl
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        bita    #ERF_DIRTY      ; Test A against enemy dirty intent without storing the AND result.
        bne     et_snapshot_ready  ; Take et_snapshot_ready when the preceding result was nonzero.
        lbsr    roam_snapshot_old  ; Call roam_snapshot_old to snapshot previous enemy footprint addresses and valid bits.
et_snapshot_ready
        lda     DEATH_STATE     ; Read player death sequence state, zero while alive into A.
        beq     et_alive        ; Skip death handling when the death sequence is idle.
        tst     ENEMY_DEATH_LATCH  ; Test one-shot latch for enemy reset during the player death sequence without modifying it.
        bne     et_death_animate  ; Take et_death_animate when one-shot latch for enemy reset during the player death sequence is nonzero.
et_begin_death
        clr     ENEMY_MOVE      ; Clear accumulated enemy movement and nest intent bits for this tick and update the result flags.
        lbsr    reset_enemy_state  ; Reset resident enemy lifecycle and record state.
        lda     #1              ; Load 1 into A.
        sta     ENEMY_DEATH_LATCH  ; Store A in one-shot latch for enemy reset during the player death sequence.
        inc     ENEMY_NEST_DIRTY  ; Increment nest repaint request consumed by enemy rendering and update the result flags.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     #ERF_DIRTY|ERF_NEST  ; Set the indicated bits of A from ERF_DIRTY|ERF_NEST.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
        rts                     ; Return to the caller.
et_death_animate
        ; Death suppresses releases and active movement, but the newly reset
        ; dormant pattern continues its normal four-frame animation.
        clr     ENEMY_MOVE      ; Clear accumulated enemy movement and nest intent bits for this tick and update the result flags.
        bra     et_animation_timer  ; Continue at et_animation_timer with the current register state.
et_alive
        clr     ENEMY_DEATH_LATCH  ; Clear one-shot latch for enemy reset during the player death sequence and update the result flags.
        ; Collision is independent of movement and animation dirtiness. This
        ; keeps enemies stopped at the first decision point collidable.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
; Check contact using the previous position before asking whether this tick will admit a step.
et_contact_scan
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     et_contact_scan_next  ; Branch if this slot is inactive (Z set).
        lbsr    enemy_player_contact  ; Call enemy_player_contact to tail-call the resident arcade hitbox check.
        lbcs    et_player_death  ; Branch if the hitbox helper reported contact (C set).
et_contact_scan_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     et_contact_scan  ; Repeat at et_contact_scan while the decremented count is nonzero.
        ; Advance cheap timers first. Full compositing is required only when
        ; an actor moves, the shared animation changes, or external state
        ; marks the den/vegetable layer dirty.
        clr     ENEMY_MOVE      ; Clear accumulated enemy movement and nest intent bits for this tick and update the result flags.
et_animation_timer
        dec     ENEMY_TIMER     ; Decrement countdown until the shared enemy animation phase advances and update the result flags.
        bne     et_freeze_timer  ; Repeat at et_freeze_timer while the decremented count is nonzero.
        lda     #8              ; Load 8 into A.
        sta     ENEMY_TIMER     ; Store A in countdown until the shared enemy animation phase advances.
        inc     ENEMY_ANIM      ; Increment shared two-bit enemy animation phase and update the result flags.
        lda     ENEMY_ANIM      ; Read shared two-bit enemy animation phase into A.
        anda    #3              ; Keep the bits of A selected by 3.
        sta     ENEMY_ANIM      ; Store A in shared two-bit enemy animation phase.
        tst     ENEMY_NEST_DIRTY  ; Test nest repaint request consumed by enemy rendering without modifying it.
        bne     et_freeze_timer  ; Take et_freeze_timer when nest repaint request consumed by enemy rendering is nonzero.
        inc     ENEMY_NEST_DIRTY  ; Increment nest repaint request consumed by enemy rendering and update the result flags.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ; Sprite animation is visual work even when movement is paused.
        ora     #ERF_NEST_ANIM|ERF_DIRTY  ; Set the indicated bits of A from ERF_NEST_ANIM|ERF_DIRTY.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
et_freeze_timer
        tst     DEATH_STATE     ; Test player death sequence state, zero while alive without modifying it.
        bne     et_render_test  ; Branch if gameplay is dead or the common movement gate did not admit a step (Z clear).
et_find_movement
        jsr     $A3C5           ; elapsed first, then approved freeze/admission gate
        beq     et_render_test  ; Branch if gameplay is dead or the common movement gate did not admit a step (Z set).
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
et_move_scan
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     et_move_next    ; Take et_move_next when enemy record active/type byte is zero.
        lda     7,x             ; Read enemy record direction byte into A.
        cmpa    #DIR_NONE       ; Exclude records with no admitted direction from the move intent.
        beq     et_move_next    ; Take et_move_next when A equals no-direction sentinel.
        lda     ENEMY_MOVE      ; Read accumulated enemy movement and nest intent bits for this tick into A.
        ora     #ERF_DIRTY      ; Set the indicated bits of A from enemy dirty intent.
        tst     6,x             ; Check whether the actor already owns roaming background.
        bne     et_mark_move    ; Take et_mark_move when enemy record save-under valid byte is nonzero.
        ora     #ERF_NEST       ; Request structural nest composition for a moving nest-owned record.
et_mark_move
        sta     ENEMY_MOVE      ; Store A in accumulated enemy movement and nest intent bits for this tick.
et_move_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     et_move_scan    ; Repeat at et_move_scan while the decremented count is nonzero.
et_render_test
        tst     ENEMY_NEST_DIRTY  ; Test nest repaint request consumed by enemy rendering without modifying it.
        bne     et_update       ; Take et_update when nest repaint request consumed by enemy rendering is nonzero.
        tst     ENEMY_MOVE      ; Test accumulated enemy movement and nest intent bits for this tick without modifying it.
        bne     et_update       ; Take et_update when accumulated enemy movement and nest intent bits for this tick is nonzero.
        rts                     ; Return to the caller.

et_update
        tst     ENEMY_MOVE      ; Test accumulated enemy movement and nest intent bits for this tick without modifying it.
        lbeq    et_compose      ; Take et_compose when accumulated enemy movement and nest intent bits for this tick is zero.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
; A step is two native pixels. Each 4-step cell arrival refreshes the turn decision and checks the skull prefix.
et_update_loop
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     et_update_next  ; Take et_update_next when enemy record active/type byte is zero.
        lda     7,x             ; Read enemy record direction byte into A.
        beq     et_step_north   ; Take et_step_north when the preceding result was zero.
        cmpa    #1              ; Compare A with 1; keep A intact.
        beq     et_step_east    ; Take et_step_east when A equals 1.
        cmpa    #2              ; Compare A with 2; keep A intact.
        beq     et_step_south   ; Take et_step_south when A equals 2.
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        subd    #1              ; Move west by one packed byte, or two pixels.
        bra     et_store_step   ; Continue at et_store_step with the current register state.
et_step_north
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        subd    #320            ; Move north by two 160-byte scanlines.
        bra     et_store_step   ; Continue at et_store_step with the current register state.
et_step_east
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        addd    #1              ; Move east by one packed byte, or two pixels.
        bra     et_store_step   ; Continue at et_store_step with the current register state.
et_step_south
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        addd    #320            ; Move south by two 160-byte scanlines.
et_store_step
        std     1,x             ; Write a word from D to enemy record framebuffer origin.
        inc     3,x             ; Record one more two-pixel step inside the current maze cell.
        lda     3,x             ; Read enemy record sub-cell movement phase into A.
        cmpa    #4              ; Four movement steps reach the next cell center.
        blo     et_contact      ; Take et_contact if the unsigned value is below 4.
        clr     3,x             ; Clear enemy record sub-cell movement phase and update the result flags.
        lda     7,x             ; Read enemy record direction byte into A.
        beq     et_arrive_north  ; Take et_arrive_north when the preceding result was zero.
        cmpa    #1              ; Compare A with 1; keep A intact.
        beq     et_arrive_east  ; Take et_arrive_east when A equals 1.
        cmpa    #2              ; Compare A with 2; keep A intact.
        beq     et_arrive_south  ; Take et_arrive_south when A equals 2.
        dec     4,x             ; Decrement enemy record maze cell column and update the result flags.
        bra     et_choose_arrival  ; Continue at et_choose_arrival with the current register state.
et_arrive_north
        dec     5,x             ; Decrement enemy record maze cell row and update the result flags.
        bra     et_choose_arrival  ; Continue at et_choose_arrival with the current register state.
et_arrive_east
        inc     4,x             ; Increment enemy record maze cell column and update the result flags.
        bra     et_choose_arrival  ; Continue at et_choose_arrival with the current register state.
et_arrive_south
        inc     5,x             ; Increment enemy record maze cell row and update the result flags.
et_choose_arrival
        lbsr    enemy_choose_direction  ; Call enemy_choose_direction to test the pursuit candidate, then scan the random order and try reversal last.
        lda     ENEMY_WORK      ; Read scratch count or remaining slot index for the current scan into A.
        pshs    a,x             ; Save A, X on the system stack across the next operation.
        lbsr    enemy_skull_test  ; Call enemy_skull_test to remove the matching skull when an enemy arrives at its cell.
        puls    a,x             ; Recover A, X from the system stack.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     et_update_next  ; Take et_update_next when enemy record active/type byte is zero.
et_contact
        bra     et_update_next  ; Continue at et_update_next with the current register state.
et_player_death
        lda     #1              ; Load 1 into A.
        sta     DEATH_STATE     ; Start the player death sequence.
        lda     #DIR_NONE       ; Load no-direction sentinel into A.
        sta     PLAYER_DIR      ; Stop movement in the current direction.
        sta     PLAYER_WANT     ; Discard the most recently queued direction.
        lbra    et_begin_death  ; Continue at et_begin_death with the current register state.
et_update_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     et_update_loop  ; Repeat at et_update_loop while the decremented count is nonzero.
; Publish simulation results as intent bits. The foreground renderer owns all subsequent pixel writes.
et_compose
et_finish
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     ENEMY_MOVE      ; Set the indicated bits of A from accumulated enemy movement and nest intent bits for this tick.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
        rts                     ; Return to the caller.

; Consume gameplay-owned enemy intents after all state mutation for this Vbord.
; === Subroutine ===
; Name: enemy_render_impl
; Type: Subroutine
; Category: render
; Summary: Consume the current nest rendering intents.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Mapped render surface; PAR5 maps page $34
; Returns: Nest pixels updated as needed; enemy intents consumed
; Clobbers: D, X, Y, U, CC
; Reads: ENEMY_RENDER_FLAGS, ENEMY_NEST_DIRTY, nest cache and actor records
; Writes: Nest pixels and render scratch; ENEMY_NEST_DIRTY and ENEMY_RENDER_FLAGS
; Side effects: None
; Invariants: The stage rebuild captures the clean base before entity art has been painted.
; Other entry points: None
; === End ===
enemy_render_impl
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        bita    #ERF_INIT       ; Test A against enemy representation initialization intent without storing the AND result.
        beq     eri_refresh     ; Take eri_refresh when the preceding result was zero.
        ; ERF_INIT is consumed by the pre-entity stage hook. Never capture an
        ; ordinary framebuffer here because draw_entities may already be live.
        anda    #$FE            ; Keep the bits of A selected by $FE.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
eri_refresh
        ; RF_ENTITIES restores every recorded footprint, including a cleared
        ; skull record whose coordinates remain in the table. The stage hook
        ; captured ENEMY_ZONE_BG before entities were drawn, so a zone refresh
        ; must not copy live framebuffer pixels back into that clean base.
eri_dirty
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        bita    #ERF_DIRTY|ERF_NEST|ERF_NEST_ANIM  ; Test A against ERF_DIRTY|ERF_NEST|ERF_NEST_ANIM without storing the AND result.
        beq     eri_done        ; Take eri_done when the preceding result was zero.
        ifne    PERSISTENT_FB
        bita    #ERF_NEST       ; Test A against structural nest damage without storing the AND result.
        bne     eri_nest        ; Take eri_nest when the preceding result was nonzero.
        bita    #ERF_NEST_ANIM  ; Test A against animation-only nest damage without storing the AND result.
        beq     eri_finish      ; Take eri_finish when the preceding result was zero.
eri_nest_anim
        lbsr    nest_active_in_zone  ; Call nest_active_in_zone to test whether an active enemy still occupies one of the two nest rows.
        bcs     eri_nest        ; Take eri_nest when the prior result is C set.
        lbsr    compose_enemy_animation  ; Call compose_enemy_animation to refresh only the cached dormant nest rectangle for the current animation phase.
        bra     eri_finish      ; Continue at eri_finish with the current register state.
eri_nest
        lbsr    compose_enemy_zone  ; Call compose_enemy_zone to rebuild the full nest rectangle from clean underlay and current occupants.
eri_finish
        else
        lbsr    roam_prepare_shadow  ; Call roam_prepare_shadow to stage roaming damage and restore old actors on the legacy shadow surface.
        tst     ENEMY_NEST_DIRTY  ; Test nest repaint request consumed by enemy rendering without modifying it.
        beq     eri_finish      ; Take eri_finish when nest repaint request consumed by enemy rendering is zero.
        lbsr    compose_enemy_zone  ; Call compose_enemy_zone to rebuild the full nest rectangle from clean underlay and current occupants.
eri_finish
        lbsr    roam_finish_shadow  ; Call roam_finish_shadow to capture and draw new roaming actors, then copy legacy shadow unions back.
        endc
        clr     ENEMY_NEST_DIRTY  ; Clear nest repaint request consumed by enemy rendering and update the result flags.
eri_done
        clr     ENEMY_RENDER_FLAGS  ; Clear ENEMY_RENDER_FLAGS and update the result flags.
        rts                     ; Return to the caller.

; Single framebuffer owner for the completed Vbord state.
        ifne ADAPTIVE_RENDERING
; === Subroutine ===
; Name: frame_render_impl
; Type: Subroutine
; Category: root
; Summary: Tail-dispatch the fixed render entry to the mapped adaptive executor.
; Deep dive: framebuffer-publication
; Arguments: Current foreground render intents and owner state
; Returns: Dispatcher-dependent transaction result
; Clobbers: D, X, Y, U, CC
; Reads: Current render intents and framebuffer ownership
; Writes: BACK, owner metadata and render bookkeeping
; Side effects: May produce a ready BACK transaction for a subsequent Vbord commit.
; Invariants: The generated mapped payload begins at $09FD after fixed-slot padding.
; Other entry points: None
; === End ===
frame_render_impl
        jmp AD_RENDER_EXEC      ; Tail-transfer to AD_RENDER_EXEC with the current caller return address.
        fill $12,$09FD-*        ; Keep the mapped adaptive payload at its fixed start with $12 padding.
        includebin "ladybug-adaptive-mapped.bin"  ; Embed the build-generated adaptive mapped payload.
        else
; === Subroutine ===
; Name: frame_render_impl
; Type: Subroutine
; Category: root
; Summary: Compose persistent BACK or the legacy surface and finish the render transaction.
; Deep dive: framebuffer-publication
; Arguments: Current foreground render intents and owner state
; Returns: Dispatcher-dependent transaction result
; Clobbers: D, X, Y, U, CC
; Reads: Current render intents and framebuffer ownership
; Writes: BACK, owner metadata and render bookkeeping
; Side effects: May produce a ready BACK transaction for a subsequent Vbord commit.
; Invariants: Restore prior actor pixels before capturing overlapping destinations.
; Other entry points: None
; === End ===
frame_render_impl
        ifne    PERSISTENT_FB
        lbsr    framebuffer_prepare_back  ; Call framebuffer_prepare_back to reject a FRONT alias, then map and hydrate the selected BACK owner.
        bcs    fri_abort        ; Take fri_abort when the prior result is C set.
        tst     FB_INIT_STATE   ; Test owner metadata hydration and commit protocol initialized without modifying it.
        beq     fri_render      ; Take fri_render when owner metadata hydration and commit protocol initialized is zero.
        clr     ENEMY_CAPTURE_DIRTY  ; Clear per-actor mask requiring a full capture instead of strip reuse and update the result flags.
        lbsr    colour_prepare_nest  ; Call colour_prepare_nest to choose full-nest repaint or per-actor capture invalidation for colour changes.
        lbsr    actor_closure_restore  ; Call actor_closure_restore to remove prior actors from BACK before any new save-under capture.
        lbsr    framebuffer_queue_damage  ; Call framebuffer_queue_damage to record persistent work for the other framebuffer to replay.
        bsr    framebuffer_project_damage  ; Call framebuffer_project_damage to replay pending BACK coverage using the latest logical state.
        lbsr    roam_mark_underlay  ; Call roam_mark_underlay to invalidate roaming strip reuse when structural background damage can intersect an actor.
        bcs     fri_actor_closure  ; Take fri_actor_closure when the prior result is C set.
        else
        lbsr    framebuffer_begin_fallback  ; Call framebuffer_begin_fallback to flag B for a full rebuild when the legacy path begins.
        endc
fri_render
        lbsr    frame_render_background  ; Call frame_render_background to rebuild persistent layers in their painter order before actor capture.
        ifne    PERSISTENT_FB
fri_actor_closure
        ifne COMPLETE_PROFILE
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        anda    #RF_STAGE       ; Keep the bits of A selected by full-stage background intent.
        jsr     skull_render_back  ; Apply the current skull layer to back.
        endc
        lbsr    actor_closure_draw  ; Call actor_closure_draw to capture current actor destinations and draw enemy, player and transient overlays.
        endc
        ifne    PERSISTENT_FB
        lbsr    framebuffer_finish_back  ; Call framebuffer_finish_back to snapshot renderer history and arm the finished BACK for Vbord.
        else
        lbsr    framebuffer_finish_fallback  ; Call framebuffer_finish_fallback to refresh A-side restoration history at the end of a legacy transaction.
        endc
        clr     RENDER_FLAGS    ; Clear primary request bits for foreground background and actor work and update the result flags.
        clr     RENDER_FLAGS2   ; Clear secondary requests for popup, HUD, colour and perimeter work and update the result flags.
        clr     RENDER_GATE_ID  ; Clear primary queued gate identity, encoded as one plus its index and update the result flags.
        clr     RENDER_GATE2_ID  ; Clear secondary queued gate identity, encoded as one plus its index and update the result flags.
        clr     PLAYER_ERASED   ; Clear the old player footprint was erased and needs recomposition and update the result flags.
        rts                     ; Return to the caller.
fri_abort
        clr     FB_RENDER_ACTIVE  ; Clear foreground rendering is in progress against BACK and update the result flags.
        rts                     ; Return to the caller.

; Project one persistent-damage record without consuming the current epoch's
; intents. The record contains exact affected coverage, while each drawing
; routine reads the latest frozen logical state.
; === Subroutine ===
; Name: framebuffer_project_damage
; Type: Subroutine
; Category: framebuffer
; Summary: Replay pending BACK coverage using the latest logical state.
; Deep dive: framebuffer-publication
; Arguments: Selected BACK mapped; current render intents live
; Returns: C clear after dropping, promoting or replaying pending coverage in this implementation
; Clobbers: D, X, Y, U, CC
; Reads: Selected owner ledger, render intents, current gameplay state
; Writes: Pending ledger, BACK background pixels, render scratch
; Side effects: May replay historical coverage into BACK immediately.
; Invariants: Stage rebuild supersedes older coverage. Gate-only promotion leaves gate work queued for the normal background pass. Generic replay restores the current intent snapshot.
; Other entry points: None
; === End ===
framebuffer_project_damage
        lbsr    framebuffer_back_meta  ; Call framebuffer_back_meta to return the metadata record belonging to the current BACK owner.
        ; A stage rebuild owns the whole BACK surface and invalidates cache
        ; geometry.  Discard older pending work before any cache/gate consumer;
        ; the current RF_STAGE is still queued to the other owner normally.
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_STAGE       ; Test A against full-stage background intent without storing the AND result.
        beq     fbpd_damage     ; Take fbpd_damage when the preceding result was zero.
        clr     FBM_DAMAGE,u    ; Clear U+FBM_DAMAGE and update the result flags.
        andcc   #$FE            ; Clear carry to report this outcome without touching IRQ masks.
        rts                     ; Return to the caller.
fbpd_damage
        tst     FBM_DAMAGE,u    ; Test U+FBM_DAMAGE without modifying it.
        lbeq    fbpd_generic    ; Branch if there is no older coverage to replay (Z set).
        ; Coalesce an obsolete matching final before replaying any other
        ; pending coverage; a historical diagonal must never replace it.
        tst     RENDER_GATE_MODE  ; Test primary gate repaint mode without modifying it.
        beq     fbpd_project_gate  ; Take fbpd_project_gate when primary gate repaint mode is zero.
        lda     RENDER_GATE_ID  ; Read primary queued gate identity, encoded as one plus its index into A.
        beq     fbpd_project_gate  ; Take fbpd_project_gate when the preceding result was zero.
        cmpa    FBM_PENDING_INTENTS+9,u  ; Compare A with U+FBM_PENDING_INTENTS+9; keep A intact.
        bne     fbpd_second_gate  ; Take fbpd_second_gate when A differs from FBM_PENDING_INTENTS+9,u.
        clr     FBM_PENDING_INTENTS+9,u  ; Clear U+FBM_PENDING_INTENTS+9 and update the result flags.
        clr     FBM_PENDING_INTENTS+10,u  ; Clear U+FBM_PENDING_INTENTS+10 and update the result flags.
        ; Byte 13 is RENDER_ZONE_Y; primary style is byte 14.
        clr     FBM_PENDING_INTENTS+14,u  ; Clear U+FBM_PENDING_INTENTS+14 and update the result flags.
        bra     fbpd_save_current  ; Continue at fbpd_save_current with the current register state.
fbpd_second_gate
        cmpa    FBM_PENDING_INTENTS+11,u  ; Compare A with U+FBM_PENDING_INTENTS+11; keep A intact.
        bne     fbpd_project_gate  ; Take fbpd_project_gate when A differs from FBM_PENDING_INTENTS+11,u.
        clr     FBM_PENDING_INTENTS+11,u  ; Clear U+FBM_PENDING_INTENTS+11 and update the result flags.
        clr     FBM_PENDING_INTENTS+12,u  ; Clear U+FBM_PENDING_INTENTS+12 and update the result flags.
        ; Secondary style follows the secondary mode at byte 15.
        clr     FBM_PENDING_INTENTS+15,u  ; Clear U+FBM_PENDING_INTENTS+15 and update the result flags.
fbpd_project_gate
        jsr     framebuffer_project_gate_only  ; Try the specialized pending gate replay.
        bcs     fbpd_save_current  ; Use generic historical replay if the gate-only helper declined promotion.
        rts                     ; Return to the caller.
; Temporarily substitute the stored render intent block and dot cell, then restore the live epoch from the stack.
fbpd_save_current
        lda     PLAYER_ERASED   ; Read the old player footprint was erased and needs recomposition into A.
        pshs    a               ; Save A on the system stack across the next operation.
        clr     PLAYER_ERASED   ; Clear the old player footprint was erased and needs recomposition and update the result flags.
        ldd     PLAYER_CELL_X   ; Read logical player maze column into D.
        pshs    d               ; Save D on the system stack across the next operation.
        ldx     #RENDER_FLAGS   ; Point X to primary request bits for foreground background and actor work.
        ldb     #16             ; Load 16 into B.
fbpd_save
        lda     ,x+             ; Read X, advancing X by 1 into A.
        pshs    a               ; Save A on the system stack across the next operation.
        decb                    ; Decrement B and update the result flags.
        bne     fbpd_save       ; Repeat at fbpd_save while the decremented count is nonzero.
        leau    FBM_PENDING_INTENTS,u  ; Set U to U plus FBM_PENDING_INTENTS for the next address.
        ldx     #RENDER_FLAGS   ; Point X to primary request bits for foreground background and actor work.
        ldb     #16             ; Load 16 into B.
fbpd_load
        lda     ,u+             ; Read U, advancing U by 1 into A.
        sta     ,x+             ; Write a byte from A to X, advancing X by 1.
        decb                    ; Decrement B and update the result flags.
        bne     fbpd_load       ; Repeat at fbpd_load while the decremented count is nonzero.
        ldd     ,u              ; Load the historical dot cell from the two bytes following the intent block.
        std     PLAYER_CELL_X   ; Substitute both cell coordinates for the pending dot repaint.
        bsr     roam_mark_underlay  ; Call roam_mark_underlay to invalidate roaming strip reuse when structural background damage can intersect an actor.
        lbsr    framebuffer_back_meta  ; Call framebuffer_back_meta to return the metadata record belonging to the current BACK owner.
        clr     FBM_DAMAGE,u    ; Clear U+FBM_DAMAGE and update the result flags.
        lbsr    frame_render_background  ; Call frame_render_background to rebuild persistent layers in their painter order before actor capture.
        ldx     #RENDER_GATE2_STYLE  ; Point X to style byte associated with the secondary gate repaint.
        ldb     #16             ; Load 16 into B.
fbpd_restore
        puls    a               ; Pop the last saved intent byte and rebuild the block in reverse order.
        sta     ,x              ; Write a byte from A to X.
        leax    -1,x            ; Set X to X plus -1 for the next address.
        decb                    ; Decrement B and update the result flags.
        bne     fbpd_restore    ; Repeat at fbpd_restore while the decremented count is nonzero.
        puls    d               ; Recover D from the system stack.
        std     PLAYER_CELL_X   ; Restore the live cell coordinate pair after historical replay.
        puls    a               ; Pop the last saved intent byte and rebuild the block in reverse order.
        sta     PLAYER_ERASED   ; Restore the live actor-erasure intent.
fbpd_generic
        andcc   #$FE            ; Clear carry to report this outcome without touching IRQ masks.
fbpd_done
        rts                     ; Return to the caller.

; Queue this epoch's persistent coverage for the buffer not currently being
; rendered. Actor/popup/death state is buffer-local and is excluded here.
; === Subroutine ===
; Name: framebuffer_queue_damage
; Type: Subroutine
; Category: framebuffer
; Summary: Record persistent work for the other framebuffer to replay.
; Deep dive: framebuffer-publication
; Arguments: FB_BACK_ID selects the current render owner
; Returns: Other owner's pending coverage updated
; Clobbers: D, X, U, CC
; Reads: FB_BACK_ID, RENDER_FLAGS through RENDER_GATE2_STYLE, player cell, enemy render flags
; Writes: Other owner's FBM_PENDING_INTENTS and FBM_DAMAGE
; Side effects: None
; Invariants: Player motion, popup and death overlays are excluded from this persistent record.
; Other entry points: None
; === End ===
framebuffer_queue_damage
        ldu     #FB_META_B      ; Point U to owner B's 256-byte restoration and damage ledger.
        tst     FB_BACK_ID      ; Test logical BACK owner byte, adjacent to PENDING without modifying it.
        beq     fbqd_meta       ; Take fbqd_meta when logical BACK owner byte, adjacent to PENDING is zero.
        ldu     #FB_META_A      ; Point U to owner A's 256-byte restoration and damage ledger.
; Save the ordinary intents first, then filter out transient actor work before marking the other owner dirty.
fbqd_meta
        leau    FBM_PENDING_INTENTS,u  ; Set U to U plus FBM_PENDING_INTENTS for the next address.
        ldx     #RENDER_FLAGS   ; Point X to primary request bits for foreground background and actor work.
        ldb     #16             ; Load 16 into B.
fbqd_copy
        lda     ,x+             ; Read X, advancing X by 1 into A.
        sta     ,u+             ; Write a byte from A to U, advancing U by 1.
        decb                    ; Decrement B and update the result flags.
        bne     fbqd_copy       ; Repeat at fbqd_copy while the decremented count is nonzero.
        ldd     PLAYER_CELL_X   ; Read logical player maze column into D.
        std     ,u              ; Write a word from D to U.
        leau    -16,u           ; Set U to U plus -16 for the next address.
        lda     ,u              ; Read U into A.
        anda    #RF_HUD|RF_LIVES|RF_ENTITIES|RF_BOX|RF_DOT|RF_STAGE  ; Keep the bits of A selected by RF_HUD|RF_LIVES|RF_ENTITIES|RF_BOX|RF_DOT|RF_STAGE.
        sta     ,u              ; Write a byte from A to U.
        lda     1,u             ; Read U+1 into A.
        anda    #RF2_MULTIPLIER|RF2_LETTER|RF2_PERIM_RESET|RF2_COLOUR  ; Keep the bits of A selected by RF2_MULTIPLIER|RF2_LETTER|RF2_PERIM_RESET|RF2_COLOUR.
        sta     1,u             ; Write a byte from A to U+1.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        anda    #ERF_NEST|ERF_NEST_ANIM  ; Keep the bits of A selected by ERF_NEST|ERF_NEST_ANIM.
        sta     8,u             ; Write a byte from A to U+8.
        clr     FBM_DAMAGE-FBM_PENDING_INTENTS,u  ; Clear U+FBM_DAMAGE-FBM_PENDING_INTENTS and update the result flags.
        lda     ,u              ; Read U into A.
        ora     1,u             ; Set the indicated bits of A from U+1.
        ora     8,u             ; Set the indicated bits of A from U+8.
        ora     9,u              ; RENDER_GATE_ID
        ora     11,u             ; RENDER_GATE2_ID
        beq     fbqd_done       ; Take fbqd_done when the preceding result was zero.
        inc     FBM_DAMAGE-FBM_PENDING_INTENTS,u  ; Increment U+FBM_DAMAGE-FBM_PENDING_INTENTS and update the result flags.
fbqd_done
        rts                     ; Return to the caller.

        endc

; Any projected layer that can intersect a roaming footprint invalidates strip
; reuse for this BACK transaction. HUD, lives, and perimeter never intersect.
; === Subroutine ===
; Name: roam_mark_underlay
; Type: Subroutine
; Category: copy
; Summary: Invalidate roaming strip reuse when structural background damage can intersect an actor.
; Deep dive: framebuffer-publication
; Arguments: Current or projected render intents installed
; Returns: Existing condition codes preserved
; Clobbers: A
; Reads: RENDER_FLAGS, ENEMY_RENDER_FLAGS
; Writes: ENEMY_CAPTURE_DIRTY
; Side effects: None
; Invariants: An unaffected pass preserves any dirty bits already set.
; Other entry points: None
; === End ===
roam_mark_underlay
        pshs    cc              ; Save CC on the system stack across the next operation.
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        anda    #RF_ENTITIES|RF_DOT|RF_STAGE  ; Keep the bits of A selected by RF_ENTITIES|RF_DOT|RF_STAGE.
        bne     rmu_dirty       ; Take rmu_dirty when the preceding result was nonzero.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        anda    #ERF_INIT|ERF_ZONE_REFRESH|ERF_NEST  ; Keep the bits of A selected by ERF_INIT|ERF_ZONE_REFRESH|ERF_NEST.
        beq     rmu_done        ; Take rmu_done when the preceding result was zero.
rmu_dirty
        lda     #$FF            ; Load $FF into A.
        sta     ENEMY_CAPTURE_DIRTY  ; Store A in per-actor mask requiring a full capture instead of strip reuse.
rmu_done
        puls    cc              ; Recover CC from the system stack.
        rts                     ; Return to the caller.

; Prepare colour-only nest ownership and roaming save-under dirtiness before
; actor closure captures any destination.  Current and pending colour intents
; share the latest logical entity table; an upper live bonus requires the
; conservative full nest compositor and all-slot capture fallback.
; === Subroutine ===
; Name: colour_prepare_nest
; Type: Subroutine
; Category: render
; Summary: Choose full-nest repaint or per-actor capture invalidation for colour changes.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Selected BACK ledger and current intents available
; Returns: Capture invalidations accumulated
; Clobbers: D, X, Y, U, CC
; Reads: Current and queued colour coverage, ENTITY_TABLE
; Writes: ENEMY_CAPTURE_DIRTY, ENEMY_RENDER_FLAGS, scan and rectangle scratch
; Side effects: None
; Invariants: A stage rebuild or broad entity refresh owns the structural repaint.
; Other entry points: None
; === End ===
colour_prepare_nest
        ; Full stage construction and broad entity cleanup own all structural
        ; pixels.  Their precedence excludes a stale colour-only decision.
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_STAGE|RF_ENTITIES  ; Test A against RF_STAGE|RF_ENTITIES without storing the AND result.
        bne     cpn_done        ; Take cpn_done when the preceding result was nonzero.
        lda     RENDER_FLAGS2   ; Read secondary requests for popup, HUD, colour and perimeter work into A.
        bita    #RF2_COLOUR     ; Test A against entity colour update intent without storing the AND result.
        bne     cpn_colour      ; Take cpn_colour when the preceding result was nonzero.
        lbsr    framebuffer_back_meta  ; Call framebuffer_back_meta to return the metadata record belonging to the current BACK owner.
        tst     FBM_DAMAGE,u    ; Test U+FBM_DAMAGE without modifying it.
        beq     cpn_done        ; Take cpn_done when U+FBM_DAMAGE is zero.
        lda     FBM_PENDING_INTENTS+1,u  ; Read U+FBM_PENDING_INTENTS+1 into A.
        bita    #RF2_COLOUR     ; Test A against entity colour update intent without storing the AND result.
        beq     cpn_done        ; Take cpn_done when the preceding result was zero.
cpn_colour
        bsr    colour_has_upper_bonus  ; Call colour_has_upper_bonus to look for a live non-skull bonus in the upper nest cell at (12,10).
        bcc     colour_mark_roaming  ; Take colour_mark_roaming when the prior result is C clear.
cpn_full_nest
        lda     #$FF            ; Load $FF into A.
        sta     ENEMY_CAPTURE_DIRTY  ; Store A in per-actor mask requiring a full capture instead of strip reuse.
        ; Queued upper colour work already owns ERF_NEST. Do not promote it
        ; into current intents unless current colour work also requires it.
        lda     RENDER_FLAGS2   ; Read secondary requests for popup, HUD, colour and perimeter work into A.
        bita    #RF2_COLOUR     ; Test A against entity colour update intent without storing the AND result.
        beq     cpn_done        ; Take cpn_done when the preceding result was zero.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     #ERF_NEST       ; Set the indicated bits of A from structural nest damage.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
cpn_done
        rts                     ; Return to the caller.

; Return carry set when a live, non-skull bonus occupies the clipped upper
; nest cell (12,10).  This scan is logical-state only and does not inspect FB.
; === Subroutine ===
; Name: colour_has_upper_bonus
; Type: Subroutine
; Category: render
; Summary: Look for a live non-skull bonus in the upper nest cell at (12,10).
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: C set on a matching bonus, clear otherwise
; Clobbers: D, X, CC
; Reads: ENTITY_COUNT, ENTITY_TABLE
; Writes: ENEMY_WORK
; Side effects: None
; Invariants: Only live bonus records qualify.
; Other entry points: None
; === End ===
colour_has_upper_bonus
        ldx     #ENTITY_TABLE   ; Point X to four-byte semantic entity records with cell coordinates and type.
        lda     ENTITY_COUNT    ; Read number of semantic entity records in the active prefix into A.
        beq     chub_no         ; Take chub_no when the preceding result was zero.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
chub_loop
        lda     2,x             ; Read X+2 into A.
        beq     chub_next       ; Take chub_next when the preceding result was zero.
        cmpa    #ENTITY_SKULL   ; Compare A with entity skull; keep A intact.
        beq     chub_next       ; Take chub_next when A equals entity skull.
        ldd     ,x              ; Read X into D.
        cmpd    #$0C0A          ; Compare D with packed cell coordinates (12,10); keep D intact.
        beq     chub_yes        ; Take chub_yes when D equals packed cell coordinates (12,10).
chub_next
        leax    4,x             ; Set X to X plus 4 for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     chub_loop       ; Repeat at chub_loop while the decremented count is nonzero.
chub_no
        andcc   #$FE            ; Clear carry to report this outcome without touching IRQ masks.
        rts                     ; Return the test result in carry.
chub_yes
        orcc    #$01            ; Set carry to report this outcome without touching IRQ masks.
        rts                     ; Return the test result in carry.

; Union per-slot full-capture bits for valid roaming actors in the bounded
; cell neighbourhood of every live bonus.  A cell-neighbour test includes the
; actor's sub-cell phase and is conservative without forcing all four slots.
; === Subroutine ===
; Name: colour_mark_roaming
; Type: Subroutine
; Category: render
; Summary: Invalidate roaming capture slots near live bonuses.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: Capture mask updated through the overlap helper
; Clobbers: D, X, Y, U, CC
; Reads: ENTITY_TABLE, ENTITY_COUNT, roaming records
; Writes: ENTITY_PTR, GATE_WORK_ID, gate rectangle scratch, ENEMY_CAPTURE_DIRTY
; Side effects: None
; Invariants: Each bounding box includes sub-cell overlap through the shared rectangle predicate.
; Other entry points: None
; === End ===
colour_mark_roaming
        lda     ENTITY_COUNT    ; Read number of semantic entity records in the active prefix into A.
        beq     cmr_done        ; Take cmr_done when the preceding result was zero.
        sta     GATE_WORK_ID    ; Store A in zero-based legacy gate index or outer entity scan count.
        ldx     #ENTITY_TABLE   ; Point X to four-byte semantic entity records with cell coordinates and type.
cmr_entity
        stx     ENTITY_PTR      ; Store X in saved pointer to the live entity being scanned.
        lda     2,x             ; Read X+2 into A.
        beq     cmr_entity_next  ; Take cmr_entity_next when the preceding result was zero.
        cmpa    #ENTITY_SKULL   ; Compare A with entity skull; keep A intact.
        beq     cmr_entity_next  ; Take cmr_entity_next when A equals entity skull.
        ; Existing rectangle predicate includes actor cells [a-2,a+1].
        ; Bounds [e-1,e] therefore select exactly |a-e| <= 2 per axis.
        ; Legal bonus coordinates are positive; preserve the outer slot
        ; counter in GATE_WORK_ID, not the helper's GATE_COPY_COUNT scratch.
        ldd     ,x              ; Read X into D.
        std     GATE_END_X      ; Store D in right inclusive cell bound for gate damage and actor overlap.
        suba    #1              ; Subtract 1 from A.
        subb    #1              ; Subtract 1 from B.
        std     GATE_START_X    ; Store D in left cell bound used for gate damage and actor overlap.
        jsr     mark_gate_enemy_overlap  ; Mark the roaming saves overlapped by the rectangle.
cmr_entity_next
        ldx     ENTITY_PTR      ; Read saved pointer to the live entity being scanned into X.
        leax    4,x             ; Set X to X plus 4 for the next address.
        dec     GATE_WORK_ID    ; Decrement zero-based legacy gate index or outer entity scan count and update the result flags.
        bne     cmr_entity      ; Repeat at cmr_entity while the decremented count is nonzero.
cmr_done
        rts                     ; Return to the caller.

; Draw only persistent background state. Damage replay uses this entry so an
; older ledger cannot save or publish actor pixels before closure completes.
; === Subroutine ===
; Name: frame_render_background
; Type: Subroutine
; Category: render
; Summary: Rebuild persistent layers in their painter order before actor capture.
; Deep dive: framebuffer-publication
; Arguments: Render intents and selected framebuffer mapping
; Returns: Mapped background layers composed
; Clobbers: D, X, Y, U, CC
; Reads: Render intents, maze, gate, nest, entity and HUD state
; Writes: Mapped pixels and compositor scratch
; Side effects: None
; Invariants: Persistent mode draws actors separately after background replay.
; Other entry points: None
; === End ===
frame_render_background
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_STAGE       ; Test A against full-stage background intent without storing the AND result.
        lbne    fri_stage_background  ; Take fri_stage_background when the preceding result was nonzero.
        ifeq    PERSISTENT_FB
        ; The fallback has no owner-local cache synchronization or pending
        ; ledger.  Preserve its original full entity refresh for colour work.
        lda     RENDER_FLAGS2   ; Read secondary requests for popup, HUD, colour and perimeter work into A.
        bita    #RF2_COLOUR     ; Test A against entity colour update intent without storing the AND result.
        beq     fri_fallback_colour_done  ; Take fri_fallback_colour_done when the preceding result was zero.
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        ora     #RF_ENTITIES    ; Set the indicated bits of A from broad entity redraw intent.
        sta     RENDER_FLAGS    ; Store A in primary request bits for foreground background and actor work.
fri_fallback_colour_done
        lbsr    render_exposed_player  ; Call render_exposed_player to restore old player pixels when gameplay has already marked the player erased.
        endc

        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_ENTITIES    ; Test A against broad entity redraw intent without storing the AND result.
        beq     fri_colour      ; Take fri_colour when the preceding result was zero.
        jsr     erase_entity_footprints  ; Erase prior entity footprints using their recorded positions.
        jsr     repair_settled_entity_gates  ; Repair settled gate art affected by erasure.
        jsr     draw_entities   ; Paint entities from the current semantic records.
        ; Entity removal/recolour changes the structural nest layer as well.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     #ERF_NEST       ; Set the indicated bits of A from structural nest damage.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
        bra     fri_dot         ; Continue at fri_dot with the current register state.
fri_colour
        lda     RENDER_FLAGS2   ; Read secondary requests for popup, HUD, colour and perimeter work into A.
        bita    #RF2_COLOUR     ; Test A against entity colour update intent without storing the AND result.
        beq     fri_dot         ; Take fri_dot when the preceding result was zero.
        jsr     render_entity_colour  ; Repaint the live entities for the new palette state.
fri_dot
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_DOT         ; Test A against single-cell redraw intent without storing the AND result.
        beq     fri_hud         ; Take fri_hud when the preceding result was zero.
        lda     PLAYER_CELL_X   ; Read logical player maze column into A.
        sta     TEST_X          ; Store A in maze cell column argument to the resident tile painter.
        lda     PLAYER_CELL_Y   ; Read logical player maze row into A.
        sta     TEST_Y          ; Store A in maze cell row argument to the resident tile painter.
        jsr     draw_maze_state_cell  ; Redraw the logical maze cell at test_x/test_y.
fri_hud
        lbsr    enemy_render_impl  ; Call enemy_render_impl to consume the current nest rendering intents.
        ifeq COMPLETE_PROFILE
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_HUD         ; Test A against HUD redraw intent without storing the AND result.
        beq     fri_lives       ; Take fri_lives when the preceding result was zero.
        jsr     draw_hud        ; Paint the resident score and stage fields.
fri_lives
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_LIVES       ; Test A against life-marker redraw intent without storing the AND result.
        beq     fri_box         ; Take fri_box when the preceding result was zero.
        jsr     draw_lives      ; Paint the current life markers.
        endc
fri_box
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_BOX         ; Test A against perimeter box redraw intent without storing the AND result.
        beq     fri_secondary   ; Take fri_secondary when the preceding result was zero.
        lda     BOX_INDEX       ; Read BOX_INDEX into A.
        pshs    a               ; Save A on the system stack across the next operation.
        lda     RENDER_BOX_INDEX  ; Read perimeter box ordinal saved with the render request into A.
        sta     BOX_INDEX       ; Store A in BOX_INDEX.
        lda     RENDER_BOX_COLOR  ; Read palette value saved for a queued perimeter box repaint into A.
        sta     HUD_COLOR       ; Store A in palette value used by resident HUD or perimeter painters.
        jsr     perimeter_box_coordinates  ; Resolve the queued box index to screen coordinates.
        jsr     draw_perimeter_box  ; Paint the perimeter box using the selected colour.
        puls    a               ; Recover A from the system stack.
        sta     BOX_INDEX       ; Store A in BOX_INDEX.
fri_secondary
        lda     RENDER_FLAGS2   ; Read secondary requests for popup, HUD, colour and perimeter work into A.
        bita    #RF2_PERIM_RESET  ; Test A against rf2 perim reset without storing the AND result.
        beq     fri_letter      ; Take fri_letter when the preceding result was zero.
        ifeq    PERSISTENT_FB
        lbsr    render_perimeter_reset  ; Call render_perimeter_reset to invoke the low-RAM gateway that redraws the perimeter.
        else
        bsr     render_perimeter_reset  ; Call render_perimeter_reset to invoke the low-RAM gateway that redraws the perimeter.
        endc
fri_letter
        ifeq COMPLETE_PROFILE
        lda     RENDER_FLAGS2   ; Read secondary requests for popup, HUD, colour and perimeter work into A.
        bita    #RF2_LETTER     ; Test A against rf2 letter without storing the AND result.
        beq     fri_gate        ; Take fri_gate when the preceding result was zero.
        lda     RENDER_LETTER_X  ; Read tile column saved for the queued letter recolour into A.
        sta     HUD_X           ; Store A in requested HUD repaint column.
        lda     RENDER_LETTER_Y  ; Read tile row saved for the queued letter recolour into A.
        sta     HUD_Y           ; Store A in requested HUD repaint row.
        lda     RENDER_LETTER_COLOR  ; Read palette value saved for the queued letter recolour into A.
        sta     HUD_COLOR       ; Store A in palette value used by resident HUD or perimeter painters.
        jsr     draw_recolored_map_tile  ; Paint the requested letter tile with its colour.
        endc
fri_gate
        lda     RENDER_GATE_ID  ; Read primary queued gate identity, encoded as one plus its index into A.
        beq     fri_background_done  ; Take fri_background_done when the preceding result was zero.
        lda     RENDER_GATE_MODE  ; Read primary gate repaint mode into A.
        sta     GATE_COMPOSE_MODE  ; Store A in GATE_COMPOSE_MODE.
        lbsr    gate_compose_impl  ; Call gate_compose_impl to apply queued gate art, using shadow-region copy on legacy builds.
        lda     RENDER_GATE2_ID  ; Read secondary queued gate identity, encoded as one plus its index into A.
        beq     fri_background_done  ; Take fri_background_done when the preceding result was zero.
        sta     RENDER_GATE_ID  ; Store A in primary queued gate identity, encoded as one plus its index.
        lda     RENDER_GATE2_MODE  ; Read secondary gate repaint mode into A.
        sta     RENDER_GATE_MODE  ; Store A in primary gate repaint mode.
        sta     GATE_COMPOSE_MODE  ; Store A in GATE_COMPOSE_MODE.
        lda     RENDER_GATE2_STYLE  ; Read style byte associated with the secondary gate repaint into A.
        sta     RENDER_GATE_STYLE  ; Store A in style byte associated with the primary gate repaint.
        lbsr    gate_compose_impl  ; Call gate_compose_impl to apply queued gate art, using shadow-region copy on legacy builds.
fri_background_done
        ifeq    PERSISTENT_FB
        bra     fri_presentation  ; Continue at fri_presentation with the current register state.
        else
        rts                     ; Return to the caller.
        endc

        ifeq    PERSISTENT_FB
fri_presentation
        lda     RENDER_FLAGS2   ; Read secondary requests for popup, HUD, colour and perimeter work into A.
        bita    #RF2_POPUP      ; Test A against score-popup draw intent without storing the AND result.
        beq     fri_death       ; Take fri_death when the preceding result was zero.
        jsr     save_player     ; Capture the clean player footprint.
        jsr     draw_score_popup  ; Paint the pickup score overlay.
        bra     fri_done        ; Continue at fri_done with the current register state.
fri_death
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_DEATH       ; Test A against death-frame redraw intent without storing the AND result.
        beq     fri_player      ; Take fri_player when the preceding result was zero.
        lda     DEATH_STATE     ; Read player death sequence state, zero while alive into A.
        beq     fri_player      ; Take fri_player when the preceding result was zero.
        cmpa    #3              ; Compare A with 3; keep A intact.
        bhs     fri_done        ; Take fri_done if the unsigned value is at least 3.
        lda     DEATH_FRAME     ; Read selected death sprite frame into A.
        cmpa    #$FF            ; Compare A with $FF; keep A intact.
        beq     fri_done        ; Take fri_done when A equals $FF.
        jsr     draw_death_frame  ; Draw the current player death image.
        bra     fri_done        ; Continue at fri_done with the current register state.
fri_player
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_PLAYER      ; Test A against player redraw intent without storing the AND result.
        beq     fri_done        ; Take fri_done when the preceding result was zero.
        lda     PICKUP_TIMER    ; Read score popup timing byte into A.
        bne     fri_done        ; Take fri_done when the preceding result was nonzero.
        lda     DEATH_STATE     ; Read player death sequence state, zero while alive into A.
        bne     fri_done        ; Take fri_done when the preceding result was nonzero.
        tst     PLAYER_ERASED   ; Test the old player footprint was erased and needs recomposition without modifying it.
        bne     fri_player_direct  ; Take fri_player_direct when the old player footprint was erased and needs recomposition is nonzero.
        lbsr    player_compose_impl  ; Call player_compose_impl to compose the current player with clipping or legacy save-under repair.
        bra     fri_done        ; Continue at fri_done with the current register state.
fri_player_direct
        jsr     draw_player     ; Run the resident player painter.
fri_done
        rts                     ; Return to the caller.
        endc

; === Subroutine ===
; Name: render_exposed_player
; Type: Subroutine
; Category: render
; Summary: Restore old player pixels when gameplay has already marked the player erased.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Player save-under ownership is hydrated
; Returns: PLAYER_FB restored to its incoming value
; Clobbers: D, X, Y, U, CC
; Reads: PLAYER_ERASED, PLAYER_BG_VALID, PLAYER_OLD_FB, PLAYER_FB and player save-under
; Writes: Old footprint and restore scratch
; Side effects: None
; Invariants: Invalid save-under is never restored.
; Other entry points: None
; === End ===
render_exposed_player
        tst     PLAYER_ERASED   ; Test the old player footprint was erased and needs recomposition without modifying it.
        beq     rep_done        ; Take rep_done when the old player footprint was erased and needs recomposition is zero.
        tst     PLAYER_BG_VALID  ; Test validity byte for the current owner's player save-under without modifying it.
        beq     rep_done        ; Take rep_done when validity byte for the current owner's player save-under is zero.
        ldd     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into D.
        pshs    d               ; Save D on the system stack across the next operation.
        ldd     PLAYER_OLD_FB   ; Read saved origin of the player's prior footprint on the render owner into D.
        std     PLAYER_FB       ; Store D in framebuffer pointer for the player's current sprite origin.
        jsr     restore_player  ; Restore the player save-under.
        puls    d               ; Recover D from the system stack.
        std     PLAYER_FB       ; Store D in framebuffer pointer for the player's current sprite origin.
rep_done
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: render_perimeter_reset
; Type: Subroutine
; Category: render
; Summary: Invoke the low-RAM gateway that redraws the perimeter.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Mapped destination framebuffer
; Returns: Perimeter reset completed
; Clobbers: D, X, Y, U, CC
; Reads: Boot-synthesized page-$20 reset program
; Writes: Destination perimeter pixels; PAR5 during call
; Side effects: Runs the generated reset through the low-RAM page gateway.
; Invariants: Gateway returns with page $34 mapped.
; Other entry points: perimeter_reset_published - Payload has returned and the gateway has already restored page $34.
; === End ===
render_perimeter_reset
        jsr     PERIMETER_RESET_HELPER  ; Call PERIMETER_RESET_HELPER to run the boot-synthesized perimeter reset while the payload owns PAR5.
perimeter_reset_published
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: fri_stage_background
; Type: Subroutine
; Category: render
; Summary: Paint the full stage and capture the nest underlay in layer order.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Mapped destination and current stage state
; Returns: Stage surface initialized
; Clobbers: D, X, Y, U, CC
; Reads: Maze, gate and HUD state and stage art
; Writes: Mapped pixels, nest base and render scratch
; Side effects: None
; Invariants: Nest capture precedes entities and actor overlays.
; Other entry points: None
; === End ===
fri_stage_background
        jsr     draw_screen     ; Paint the authored stage surface.
        ; Clear authored dot/flower pixels beneath randomized collectibles
        ; before gate art and entity sprites are published on stage load.
        jsr     erase_entity_footprints  ; Erase prior entity footprints using their recorded positions.
        jsr     draw_all_gates  ; Paint gate art before capturing the clean nest.
        ; Capture the actor-free, gate-composed underlay before any collectible
        ; is drawn. ERF_INIT is consumed by enemy_render_impl below.
        lbsr    capture_zone_bg  ; Call capture_zone_bg to capture the clean nest base and rebuild its dormant-frame cache.
        jsr     draw_entities   ; Paint entities from the current semantic records.
        ifne COMPLETE_PROFILE
        lda     #PRESENTATION_HUD_DRAW_ALL  ; Load presentation hud draw all into A.
        clrb                    ; Clear B and update the result flags.
        jsr     PRES_MAIN_SHARED_HUD  ; Dispatch the requested resident common hud operation.
        else
        jsr     draw_hud        ; Paint the resident score and stage fields.
        jsr     draw_word_progress_hud  ; Paint resident word progress.
        jsr     draw_lives      ; Paint the current life markers.
        endc
        lbsr    enemy_render_impl  ; Call enemy_render_impl to consume the current nest rendering intents.
        ifeq    PERSISTENT_FB
        jsr     draw_player     ; Run the resident player painter.
        endc
        rts                     ; Return to the caller.

        ifne    PERSISTENT_FB
; Restore only the visible rows recorded for this BACK owner.  The caller has
; already hydrated PLAYER_VISIBLE_ROWS and PLAYER_BG_PTR from that ledger.
; === Subroutine ===
; Name: restore_player_visible
; Type: Subroutine
; Category: render
; Summary: Restore the saved player rows for this BACK owner, clipping at entry edges.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PLAYER_FB and PLAYER_BG_PTR describe the old footprint; entry state selects clipping
; Returns: Old pixels restored; validity cleared
; Clobbers: D, X, Y, U, CC
; Reads: Player save-under, framebuffer origin and entry state
; Writes: Mapped old footprint, PLAYER_DX, PLAYER_ROW and PLAYER_BG_VALID
; Side effects: None
; Invariants: Clipped HUD rows retain the eight-byte save-under stride. Full-width restore uses the resident row-count path.
; Other entry points: None
; === End ===
restore_player_visible
        lbsr    player_entry_width  ; Call player_entry_width to compute entry sprite width in framebuffer bytes.
        cmpb    #8              ; Compare B with 8; keep B intact.
        beq     rpv_full        ; Take rpv_full when B equals 8.
        tstb                    ; Test B without modifying it.
        beq     rpv_invalidate  ; Branch if the clipped width is zero (Z set).
        lda     #16             ; Load 16 into A.
        sta     PLAYER_ROW      ; Store A in remaining rows in the player capture, restore or composition loop.
        ldx     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into X.
        ldu     PLAYER_BG_PTR   ; Read pointer to the player save-under owned by the selected BACK into U.
rpv_row
        ldb     PLAYER_DX       ; Read horizontal displacement scratch in legacy composition into B.
rpv_byte
        lda     ,u+             ; Read U, advancing U by 1 into A.
        sta     ,x+             ; Write a byte from A to X, advancing X by 1.
        decb                    ; Decrement B and update the result flags.
        bne     rpv_byte        ; Repeat at rpv_byte while the decremented count is nonzero.
        ldb     #8              ; Load 8 into B.
        subb    PLAYER_DX       ; Subtract horizontal displacement scratch in legacy composition from B.
        leau    b,u             ; Set U to U plus b for the next address.
        leax    152,x           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        leax    b,x             ; Set X to X plus b for the next address.
        dec     PLAYER_ROW      ; Decrement remaining rows in the player capture, restore or composition loop and update the result flags.
        bne     rpv_row         ; Repeat at rpv_row while the decremented count is nonzero.
rpv_invalidate
        clr     PLAYER_BG_VALID  ; Clear validity byte for the current owner's player save-under and update the result flags.
        rts                     ; Return to the caller.
; For an unclipped footprint, let the resident restore path use its ordinary full-width transfer.
rpv_full
        jmp     restore_player  ; Tail-transfer to restore_player with the current caller return address.

; Conservative transitive overlap closure for the five moving actors.
; Restoring every owned old footprint avoids geometry bookkeeping and ensures
; no destination background is captured until every prior actor is absent.
; === Subroutine ===
; Name: actor_closure_restore
; Type: Subroutine
; Category: render
; Summary: Remove prior actors from BACK before any new save-under capture.
; Deep dive: framebuffer-publication
; Arguments: Selected BACK metadata hydrated
; Returns: Actor-free background available to the next composition step
; Clobbers: D, X, Y, U, CC
; Reads: Old player and roaming records, BACK save-under data
; Writes: Actor footprints, player and roaming compositor scratch
; Side effects: None
; Invariants: Every old owned footprint is restored before capturing any new overlapping actor.
; Other entry points: None
; === End ===
actor_closure_restore
        lda     INITIAL_ENTRY_STATE  ; Read player entry phase, including waiting, walkout and maze entry into A.
        cmpa    #ENTRY_WAIT_STAGE  ; Compare A with entry wait stage; keep A intact.
        beq     acr_done        ; Take acr_done when A equals entry wait stage.
        tst     PLAYER_BG_VALID  ; Test validity byte for the current owner's player save-under without modifying it.
        beq     acr_enemies     ; Take acr_enemies when validity byte for the current owner's player save-under is zero.
        ldd     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into D.
        pshs    d               ; Save D on the system stack across the next operation.
        ldd     PLAYER_OLD_FB   ; Read saved origin of the player's prior footprint on the render owner into D.
        std     PLAYER_FB       ; Store D in framebuffer pointer for the player's current sprite origin.
        bsr    restore_player_visible  ; Call restore_player_visible to restore the saved player rows for this BACK owner, clipping at entry edges.
        jsr     restore_angel_col9  ; Repair the entry graphic column after player erasure.
        puls    d               ; Recover D from the system stack.
        std     PLAYER_FB       ; Store D in framebuffer pointer for the player's current sprite origin.
        lda     #1              ; Load 1 into A.
        sta     PLAYER_ERASED   ; Store A in the old player footprint was erased and needs recomposition.
acr_enemies
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
acr_enemy_loop
        ldb     ENEMY_WORK      ; Read scratch count or remaining slot index for the current scan into B.
        ldy     #roam_reverse_masks  ; Point Y to descending slot count to actor bit conversion.
        ldb     b,y             ; Read Y+B into B.
        andb    ENEMY_OLD_VALID  ; Keep the bits of B selected by bitmask of previous enemy footprints with valid clean save-under.
        beq     acr_enemy_next  ; Take acr_enemy_next when the preceding result was zero.
        lbsr    roam_old_slot   ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        ldd     ,u              ; Read U into D.
        pshs    x               ; Save X on the system stack across the next operation.
        tfr     d,x             ; Copy D into X for the next calculation.
        lbsr    roam_bg_address  ; Call roam_bg_address to locate this enemy's compact save-under buffer for the selected owner.
        lbsr    roam_copy_bg_to_fb  ; Call roam_copy_bg_to_fb to restore a 16-row roaming footprint from compact save-under.
        puls    x               ; Recover X from the system stack.
acr_enemy_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     acr_enemy_loop  ; Repeat at acr_enemy_loop while the decremented count is nonzero.
acr_done
        rts                     ; Return to the caller.

; Capture every current roaming destination from actor-free BACK, then draw
; enemies and the player presentation in stable painter order.
; === Subroutine ===
; Name: actor_closure_draw
; Type: Subroutine
; Category: render
; Summary: Capture current actor destinations and draw enemy, player and transient overlays.
; Deep dive: framebuffer-publication
; Arguments: Actor-free BACK underlay already composed
; Returns: Current actors and their save-under state ready for capture into owner ledger
; Clobbers: D, X, Y, U, CC
; Reads: Live actor records, death and popup state, clean BACK
; Writes: BACK actor pixels and save-under records
; Side effects: None
; Invariants: Capture runs before drawing overlapping actors.
; Other entry points: None
; === End ===
actor_closure_draw
        ifne    COMPLETE_PROFILE
        jsr     draw_entry_score_flash  ; Compose the entry score flash and obtain the entry phase.
        else
        lda     INITIAL_ENTRY_STATE  ; Read player entry phase, including waiting, walkout and maze entry into A.
        endc
        cmpa    #ENTRY_WAIT_STAGE  ; Compare A with entry wait stage; keep A intact.
        lbeq    acd_done        ; Take acd_done when A equals entry wait stage.
        cmpa    #ENTRY_OFFSCREEN  ; Compare A with entry offscreen; keep A intact.
        lbeq    acd_done        ; Take acd_done when A equals entry offscreen.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
; Capture every participating roaming destination before starting the actor draw pass.
acd_save_loop
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     acd_save_next   ; Take acd_save_next when enemy record active/type byte is zero.
        tst     6,x             ; Test enemy record save-under valid byte without modifying it.
        bne     acd_save_actor  ; Take acd_save_actor when enemy record save-under valid byte is nonzero.
        lda     5,x             ; Read enemy record maze cell row into A.
        cmpa    #10             ; Compare A with 10; keep A intact.
        bhi     acd_save_next   ; Take acd_save_next if the unsigned value exceeds 10.
acd_save_actor
        pshs    x               ; Save X on the system stack across the next operation.
        lbsr    roam_update_background  ; Call roam_update_background to reuse, rotate or fully refresh the roaming actor's save-under.
        puls    x               ; Recover X from the system stack.
        lda     #1              ; Load 1 into A.
        sta     6,x             ; Write a byte from A to enemy record save-under valid byte.
acd_save_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     acd_save_loop   ; Repeat at acd_save_loop while the decremented count is nonzero.

        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
; Draw in stable slot order after all roaming save-under captures are complete.
acd_draw_loop
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     acd_draw_next   ; Take acd_draw_next when enemy record active/type byte is zero.
        tst     6,x             ; Test enemy record save-under valid byte without modifying it.
        beq     acd_draw_next   ; Take acd_draw_next when enemy record save-under valid byte is zero.
        ldb     7,x             ; Read enemy record direction byte into B.
        pshs    x               ; Save X on the system stack across the next operation.
        ldx     1,x             ; Read enemy record framebuffer origin into X.
        lbsr    draw_enemy_fb   ; Call draw_enemy_fb to select the enemy frame and decode it into the mapped framebuffer.
        puls    x               ; Recover X from the system stack.
acd_draw_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     acd_draw_loop   ; Repeat at acd_draw_loop while the decremented count is nonzero.

        tst     PICKUP_TIMER    ; Test score popup timing byte without modifying it.
        beq     acd_death       ; Take acd_death when score popup timing byte is zero.
acd_popup
        jsr     save_player     ; Capture the clean player footprint.
        jsr     draw_score_popup  ; Paint the pickup score overlay.
        rts                     ; Return to the caller.
acd_death
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_DEATH       ; Test A against death-frame redraw intent without storing the AND result.
        beq     acd_player      ; Take acd_player when the preceding result was zero.
        lda     DEATH_STATE     ; Read player death sequence state, zero while alive into A.
        beq     acd_player      ; Take acd_player when the preceding result was zero.
        cmpa    #3              ; Compare A with 3; keep A intact.
        bhs     acd_done        ; Take acd_done if the unsigned value is at least 3.
        lda     DEATH_FRAME     ; Read selected death sprite frame into A.
        cmpa    #$FF            ; Compare A with $FF; keep A intact.
        beq     acd_done        ; Take acd_done when A equals $FF.
        jsr     draw_death_frame  ; Draw the current player death image.
        rts                     ; Return to the caller.
acd_player
        lda     DEATH_STATE     ; Read player death sequence state, zero while alive into A.
        bne     acd_done        ; Take acd_done when the preceding result was nonzero.
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        bita    #RF_PLAYER|RF_STAGE  ; Test A against RF_PLAYER|RF_STAGE without storing the AND result.
        bne     acd_draw_player  ; Take acd_draw_player when the preceding result was nonzero.
        tst     PLAYER_ERASED   ; Test the old player footprint was erased and needs recomposition without modifying it.
        bne     acd_draw_player  ; Take acd_draw_player when the old player footprint was erased and needs recomposition is nonzero.
        tst     PLAYER_BG_VALID  ; Test validity byte for the current owner's player save-under without modifying it.
        bne     acd_done        ; Take acd_done when validity byte for the current owner's player save-under is nonzero.
acd_draw_player
        lda     INITIAL_ENTRY_STATE  ; Read player entry phase, including waiting, walkout and maze entry into A.
        cmpa    #ENTRY_WALKOUT  ; Compare A with entry walkout; keep A intact.
        beq     acd_entry_player  ; Take acd_entry_player when A equals entry walkout.
        cmpa    #ENTRY_MAZE_ENTRY  ; Compare A with entry maze entry; keep A intact.
        bne     acd_normal_player  ; Take acd_normal_player when A differs from entry maze entry.
acd_entry_player
        jsr     player_compose_impl  ; Call player_compose_impl to compose the current player with clipping or legacy save-under repair.
        bra     acd_done        ; Continue at acd_done with the current register state.
acd_normal_player
        jsr     draw_player     ; Run the resident player painter.
acd_done
        rts                     ; Return to the caller.
        endc

; Initialize owner state before enabling framebuffer commits. Legacy startup
; clones A's pixels. Cold GMC startup will render both owners from the map.
; === Subroutine ===
; Name: framebuffer_init_impl
; Type: Subroutine
; Category: framebuffer
; Summary: Initialize A/B ownership, counters and both save-under ledgers.
; Deep dive: framebuffer-publication
; Arguments: Startup with A-side history available
; Returns: FB_INIT_STATE becomes 1
; Clobbers: D, X, Y, U, CC
; Reads: A-side save-under and metadata source; loading-owner flag in complete profile
; Writes: A/B ledgers, B save-under, optionally B framebuffer pixels, PAR5 and ownership counters
; Side effects: Uses PAR5 to reach legacy B pixels; selects initial owner IDs.
; Invariants: Cold loading handoff can skip the pixel clone.
; Other entry points: None
; === End ===
framebuffer_init_impl
        ldd     #1              ; Load 1 into D.
        std     FB_FRONT_ID     ; Store D in vbord-owned identifier for the framebuffer scanned by the display.
        clrb                    ; Clear B and update the result flags.
        std     FB_RENDER_PENDING  ; Store D in completed BACK transaction ready for Vbord commit.
        std     FB_COMMIT_SEQ+1  ; Write a word from D to FB_COMMIT_SEQ at byte offset +1.
        std     FB_SIM_SEQ+1    ; Write a word from D to FB_SIM_SEQ at byte offset +1.
        std     FB_MISSED_COMMIT+1  ; Write a word from D to FB_MISSED_COMMIT at byte offset +1.
        clr     FB_WRITE_FRONT_FAULT  ; Clear count of attempts to prepare BACK while it aliases FRONT and update the result flags.

        ifne COMPLETE_PROFILE
        tst     <BOOT_LOADING_OWNER  ; Test <boot loading owner without modifying it.
        bmi     fbi_player_copy  ; Take fbi_player_copy when <boot loading owner is negative.
        endc
        lda     #FB_B_PAGE0     ; Load fb b page0 into A.
        pshs    a               ; Save A on the system stack across the next operation.
        ldx     #$2000          ; Load base of the first framebuffer CPU window into X.
; Clone one 8 KiB page through PAR5 while X walks the four mapped A windows.
fbi_page
        lda     ,s              ; Read temporary byte at the top of S into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        ldu     #$A000          ; Load base of the PAR5 window into U.
        ldy     #4096           ; Use Y to count 4096 words.
fbi_page_word
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     fbi_page_word   ; Repeat while Y still counts work.
        inc     ,s              ; Increment temporary byte at the top of S and update the result flags.
        cmpx    #$A000          ; Compare X with base of the PAR5 window; keep X intact.
        blo     fbi_page        ; Take fbi_page if the unsigned value is below base of the PAR5 window.
        leas    1,s             ; Discard 1 temporary stack byte(s).
        lda     #$34            ; Load physical page $34 for gameplay RAM into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.

fbi_player_copy
        ldx     #PLAYER_BG      ; Point X to owner A's 128-byte player save-under.
        ldu     #PLAYER_BG_B    ; Point U to owner B's 128-byte player save-under.
        ldy     #64             ; Use Y to count 64 words.
fbi_player_bg
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     fbi_player_bg   ; Repeat while Y still counts work.
        ldx     #ENEMY_BG_BASE  ; Point X to owner A's four 128-byte roaming save-under slots.
        ldu     #ENEMY_BG_B     ; Point U to owner B's four 128-byte roaming save-under slots.
        ldy     #256            ; Use Y to count 256 words.
fbi_enemy_bg
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     fbi_enemy_bg    ; Repeat while Y still counts work.

        ldx     #FB_META_A      ; Point X to owner A's 256-byte restoration and damage ledger.
        ldy     #256            ; Use Y to count 256 words.
        clra                    ; Clear A and update the result flags.
        clrb                    ; Clear B and update the result flags.
fbi_clear_meta
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     fbi_clear_meta  ; Repeat while Y still counts work.
        lbsr    framebuffer_capture_a  ; Call framebuffer_capture_a to record A-side restoration metadata during initialization or legacy rendering.
        ldx     #FB_META_A      ; Point X to owner A's 256-byte restoration and damage ledger.
        ldu     #FB_META_B      ; Point U to owner B's 256-byte restoration and damage ledger.
        ldy     #128            ; Use Y to count 128 words.
fbi_copy_meta
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     fbi_copy_meta   ; Repeat while Y still counts work.
        lda     #1              ; Load 1 into A.
        sta     FB_INIT_STATE   ; Store A in owner metadata hydration and commit protocol initialized.
        rts                     ; Return to the caller.

; Map and hydrate the non-scanned owner before any framebuffer write. Actor
; save-under ownership is buffer-local; the logical records remain untouched.
; === Subroutine ===
; Name: framebuffer_prepare_back
; Type: Subroutine
; Category: framebuffer
; Summary: Reject a FRONT alias, then map and hydrate the selected BACK owner.
; Deep dive: framebuffer-publication
; Arguments: Current FRONT and BACK identifiers
; Returns: C set on FRONT alias; C clear when admitted
; Clobbers: D, X, Y, U, CC
; Reads: Owner IDs and selected BACK ledger
; Writes: PAR1-PAR4, actor restoration scratch, render-active or fault state
; Side effects: Maps CPU framebuffer windows without changing the video scan offset.
; Invariants: No pixel write occurs before the owner check.
; Other entry points: None
; === End ===
framebuffer_prepare_back
        tst     FB_INIT_STATE   ; Test owner metadata hydration and commit protocol initialized without modifying it.
        beq     fbp_ok          ; Take fbp_ok when owner metadata hydration and commit protocol initialized is zero.
        lda     FB_BACK_ID      ; Read logical BACK owner byte, adjacent to PENDING into A.
        cmpa    FB_FRONT_ID     ; Compare A with vbord-owned identifier for the framebuffer scanned by the display; keep A intact.
        bne     fbp_owned       ; Branch if the CPU write owner differs from the scanned owner (Z clear).
fbp_write_front_fault
        inc     FB_WRITE_FRONT_FAULT  ; Increment count of attempts to prepare BACK while it aliases FRONT and update the result flags.
        orcc    #$01            ; Set carry to report this outcome without touching IRQ masks.
        rts                     ; Return to the caller.
; Once BACK is distinct from FRONT, set the in-progress flag and hydrate the save-under pointers and validity.
fbp_owned
        lda     #1              ; Load 1 into A.
        sta     FB_RENDER_ACTIVE  ; Store A in foreground rendering is in progress against BACK.
        lbsr    gate_map_live   ; Call gate_map_live to map the current framebuffer owner into CPU framebuffer windows.
        lbsr    framebuffer_back_meta  ; Call framebuffer_back_meta to return the metadata record belonging to the current BACK owner.
        lda     FBM_PLAYER_VALID,u  ; Read U+FBM_PLAYER_VALID into A.
        sta     PLAYER_BG_VALID  ; Store A in validity byte for the current owner's player save-under.
        lda     FBM_PLAYER_RESERVED,u  ; Read U+FBM_PLAYER_RESERVED into A.
        sta     PLAYER_VISIBLE_ROWS  ; Store A in PLAYER_VISIBLE_ROWS.
        ldd     FBM_PLAYER_FB,u  ; Read U+FBM_PLAYER_FB into D.
        std     PLAYER_OLD_FB   ; Store D in saved origin of the player's prior footprint on the render owner.
        ldx     #PLAYER_BG      ; Point X to owner A's 128-byte player save-under.
        tst     FB_BACK_ID      ; Test logical BACK owner byte, adjacent to PENDING without modifying it.
        beq     fbp_enemies     ; Take fbp_enemies when logical BACK owner byte, adjacent to PENDING is zero.
        ldx     #PLAYER_BG_B    ; Point X to owner B's 128-byte player save-under.
fbp_enemies
        stx     PLAYER_BG_PTR   ; Store X in pointer to the player save-under owned by the selected BACK.
        leau    FBM_ENEMIES,u   ; Set U to U plus FBM_ENEMIES for the next address.
        ldy     #ENEMY_OLD_FB   ; Point Y to four prior framebuffer pointers, indexed in enemy record order.
        clr     ENEMY_OLD_VALID  ; Clear bitmask of previous enemy footprints with valid clean save-under and update the result flags.
        ldx     #roam_slot_masks  ; Point X to zero-based enemy record index to validity-bit conversion.
        clr     ENEMY_WORK      ; Clear scratch count or remaining slot index for the current scan and update the result flags.
; Reconstruct restoration validity from the saved owner records, separate from the authoritative simulation records.
fbp_enemy
        ldd     1,u             ; Read the stored framebuffer origin of this previously composed enemy.
        std     ,y++            ; Save that origin in the corresponding old-position slot.
        tst     6,u             ; Test the prior owner record for a valid roaming save-under.
        beq     fbp_enemy_next  ; Take fbp_enemy_next when U+6 is zero.
        ldb     ENEMY_WORK      ; Read scratch count or remaining slot index for the current scan into B.
        lda     b,x             ; Read the one-hot mask for this actor slot.
        ora     ENEMY_OLD_VALID  ; Set the indicated bits of A from bitmask of previous enemy footprints with valid clean save-under.
        sta     ENEMY_OLD_VALID  ; Store A in bitmask of previous enemy footprints with valid clean save-under.
fbp_enemy_next
        leau    RECORD_SIZE,u   ; Set U to U plus RECORD_SIZE for the next address.
        inc     ENEMY_WORK      ; Increment scratch count or remaining slot index for the current scan and update the result flags.
        lda     ENEMY_WORK      ; Read scratch count or remaining slot index for the current scan into A.
        cmpa    #4              ; Compare A with 4; keep A intact.
        blo     fbp_enemy       ; Take fbp_enemy if the unsigned value is below 4.
        leau    4,u             ; Set U to U plus 4 for the next address.
        ldd     ,u              ; Read U into D.
        std     ENEMY_BG_RING   ; Store D in ENEMY_BG_RING.
        ldd     2,u             ; Read U+2 into D.
        std     ENEMY_BG_RING+2  ; Write a word from D to ENEMY_BG_RING at byte offset +2.
        ; Shared cache values are rebound once after owner preparation and
        ; before pending/current cache or gate consumers can traverse them.
        jsr     sync_entity_cache_colour  ; Rebind the shared entity cache to the active owner colour.
fbp_ok
        andcc   #$FE            ; Clear carry to report this outcome without touching IRQ masks.
        rts                     ; Return to the caller.

; Capture buffer-local ownership, then publish readiness as one IRQ-masked
; transaction. PLAYER_BG_PTR continues to identify the rendered owner.
; === Subroutine ===
; Name: framebuffer_finish_back
; Type: Subroutine
; Category: framebuffer
; Summary: Snapshot renderer history and arm the finished BACK for Vbord.
; Deep dive: framebuffer-publication
; Arguments: Selected BACK contains a completed transaction
; Returns: Pending publication when owner tracking is initialized
; Clobbers: D, X, Y, U, CC
; Reads: FB_INIT_STATE and current BACK metadata source
; Writes: BACK ledger, FB_RENDER_ACTIVE, FB_RENDER_PENDING and IRQ mask
; Side effects: Sets the readiness flag within a short IRQ-masked section.
; Invariants: Readiness becomes visible only after metadata capture.
; Other entry points: fbf_ready - BACK capture has completed; arm publication and release render-active state.
; === End ===
framebuffer_finish_back
        tst     FB_INIT_STATE   ; Test owner metadata hydration and commit protocol initialized without modifying it.
        beq     fbf_done        ; Take fbf_done when owner metadata hydration and commit protocol initialized is zero.
        bsr    framebuffer_capture_back  ; Call framebuffer_capture_back to save current actor restoration history to the selected BACK ledger.
fbf_ready
        orcc    #$10            ; Mask IRQ during the shared owner/ready update.
        clr     FB_RENDER_ACTIVE  ; Clear foreground rendering is in progress against BACK and update the result flags.
        lda     #1              ; Load 1 into A.
        sta     FB_RENDER_PENDING  ; Store A in completed BACK transaction ready for Vbord commit.
        andcc   #$EF            ; Release the IRQ mask after the update.
fbf_done
        rts                     ; Return to the caller.


; @audit {"id":"framebuffer-ledger","kind":"background","symbol":"FB_META_A","owner":"A/B framebuffer transaction","extent":"256-byte ledger per owner at FB_META_A / FB_META_B","clean_source":"Live BACK owner fields after drawing; metadata, not pixel capture","capture":["framebuffer_capture_back"],"restore":["framebuffer_prepare_back"],"draw":["actor_closure_draw"],"validity":["FB_RENDER_PENDING"],"invalidation":["framebuffer_init_impl"],"publication":["framebuffer_capture_back"],"order":"Hydrate selected BACK metadata; restore affected actor closure; capture clean pixels; draw actors; publish metadata. Declaration, not control-flow proof.","overlap":"Closure restoration must remove overlapping actors before capture. A/B owner metadata follows the selected framebuffer, not the actor alone.","verifier":["scripts/verify_enemy_framebuffer.py"]}
; === Subroutine ===
; Name: framebuffer_capture_back
; Type: Subroutine
; Category: framebuffer
; Summary: Save current actor restoration history to the selected BACK ledger.
; Deep dive: framebuffer-publication
; Arguments: Selected BACK already composed; PAR5 maps page $34
; Returns: Selected metadata ledger marked valid
; Clobbers: D, X, Y, U, CC
; Reads: Player save-under metadata, ENEMY_TABLE, ENEMY_BG_RING and FB_BACK_ID
; Writes: Selected owner ledger
; Side effects: None
; Invariants: Invalid player history records zero visible rows; pending damage clears on capture.
; Other entry points: None
; === End ===
framebuffer_capture_back
        lbsr    framebuffer_back_meta  ; Call framebuffer_back_meta to return the metadata record belonging to the current BACK owner.
        lda     #FBM_VALID      ; Load ledger validity flag into A.
        sta     FBM_STATE,u     ; Store A in U+FBM_STATE.
        clr     FBM_DAMAGE,u    ; Clear U+FBM_DAMAGE and update the result flags.
        lda     PLAYER_BG_VALID  ; Read validity byte for the current owner's player save-under into A.
        sta     FBM_PLAYER_VALID,u  ; Store A in U+FBM_PLAYER_VALID.
        beq     fcb_no_player_rows  ; Take fcb_no_player_rows when the preceding result was zero.
        lda     PLAYER_VISIBLE_ROWS  ; Read PLAYER_VISIBLE_ROWS into A.
        sta     FBM_PLAYER_RESERVED,u  ; Store A in U+FBM_PLAYER_RESERVED.
        bra     fcb_player_rows_done  ; Continue at fcb_player_rows_done with the current register state.
fcb_no_player_rows
        clr     FBM_PLAYER_RESERVED,u  ; Clear U+FBM_PLAYER_RESERVED and update the result flags.
fcb_player_rows_done
        ldd     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into D.
        std     FBM_PLAYER_FB,u  ; Store D in U+FBM_PLAYER_FB.
        leau    FBM_ENEMIES,u   ; Set U to U plus FBM_ENEMIES for the next address.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        ldy     #16             ; Use Y to count 16 iterations.
; The four saved records occupy sixteen words. Append the active ring phases after the reserved bytes.
fbcb_enemy
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     fbcb_enemy      ; Repeat while Y still counts work.
        clra                    ; Clear A and update the result flags.
        clrb                    ; Clear B and update the result flags.
        std     ,u              ; Write a word from D to U.
        std     2,u             ; Write a word from D to U+2.
        ldd     ENEMY_BG_RING   ; Read ENEMY_BG_RING into D.
        std     4,u             ; Write a word from D to U+4.
        ldd     ENEMY_BG_RING+2  ; Read ENEMY_BG_RING at byte offset +2 into D.
        std     6,u             ; Write a word from D to U+6.
        rts                     ; Return to the caller.

; Vbord is the only display-owner commit point. The handler touches only
; always-mapped direct-page state and the display offset register; PAR5 state
; is therefore irrelevant even when sparse decoding is interrupted.
; === Subroutine ===
; Name: framebuffer_irq_impl
; Type: Subroutine
; Category: framebuffer
; Summary: Commit completed BACK at vertical border and advance frame counters.
; Deep dive: framebuffer-publication
; Arguments: Called by the resident interrupt handler
; Returns: Owner IDs exchanged only when a completed frame was pending
; Clobbers: D, CC
; Reads: GIME_IRQEN, FB_RENDER_PENDING, FB_RENDER_ACTIVE, FRONT/BACK IDs
; Writes: GIME_VOFF1, FRAMES, owner IDs, pending and transaction counters
; Side effects: Acknowledges the GIME interrupt and may update the display scan offset.
; Invariants: No banked data is required during IRQ service.
; Other entry points: None
; === End ===
framebuffer_irq_impl
        lda     GIME_IRQEN      ; Read GIME interrupt status to acknowledge the source.
        inc     FRAMES+1        ; Increment FRAMES at byte offset +1 and update the result flags.
        bne     fbiq_ready      ; Take fbiq_ready when the preceding result was nonzero.
        inc     FRAMES          ; Increment 16-bit vertical-border frame counter and update the result flags.
fbiq_ready
        tst     FB_RENDER_PENDING  ; Test completed BACK transaction ready for Vbord commit without modifying it.
        beq     fbiq_missed     ; Branch if the readiness flag is clear at Vbord (Z set).
        lda     FB_BACK_ID      ; Read logical BACK owner byte, adjacent to PENDING into A.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        nega                    ; Negate the scaled owner ID for the descending physical framebuffer pages.
        adda    #$C0            ; Convert owner 0/1 to the GIME offset byte $C0/$B0.
; Commit the display offset first, then exchange the software owner IDs and consume the ready flag.
fbiq_publish
        sta     GIME_VOFF1      ; Switch the GIME display offset to the completed owner at Vbord.
        lda     FB_FRONT_ID     ; Save the just-retired display owner in A.
        ldb     FB_BACK_ID      ; Read the completed owner that is now being scanned.
        stb     FB_FRONT_ID     ; Record the completed owner as the new FRONT.
        sta     FB_BACK_ID      ; Return the former FRONT to foreground ownership.
        clr     FB_RENDER_PENDING  ; Consume readiness so the same BACK cannot commit twice.
        inc     FB_COMMIT_SEQ+1  ; Increment FB_COMMIT_SEQ at byte offset +1 and update the result flags.
        bne     fbiq_sim        ; Take fbiq_sim when the preceding result was nonzero.
        inc     FB_COMMIT_SEQ   ; Increment 16-bit count of completed framebuffer commits and update the result flags.
fbiq_sim
        inc     FB_SIM_SEQ+1    ; Increment FB_SIM_SEQ at byte offset +1 and update the result flags.
        bne     fbiq_done       ; Take fbiq_done when the preceding result was nonzero.
        inc     FB_SIM_SEQ      ; Increment 16-bit simulation sequence advanced with a completed commit and update the result flags.
fbiq_done
        rts                     ; Return to the caller.
fbiq_missed
        tst     FB_RENDER_ACTIVE  ; Test foreground rendering is in progress against BACK without modifying it.
        beq     fbiq_done       ; Take fbiq_done when foreground rendering is in progress against BACK is zero.
        inc     FB_MISSED_COMMIT+1  ; Increment FB_MISSED_COMMIT at byte offset +1 and update the result flags.
        bne     fbiq_done       ; Take fbiq_done when the preceding result was nonzero.
        inc     FB_MISSED_COMMIT  ; Increment 16-bit count of Vbord intervals that find a render still active and update the result flags.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: framebuffer_capture_a
; Type: Subroutine
; Category: framebuffer
; Summary: Record A-side restoration metadata during initialization or legacy rendering.
; Deep dive: framebuffer-publication
; Arguments: PAR5 maps page $34; A-side player and enemy history is live
; Returns: FB_META_A updated
; Clobbers: D, X, Y, U, CC
; Reads: Player metadata, ENEMY_TABLE, ENEMY_BG_RING
; Writes: FB_META_A
; Side effects: None
; Invariants: Clears pending coverage for the freshly captured owner.
; Other entry points: None
; === End ===
framebuffer_capture_a
        lda     #FBM_VALID      ; Load ledger validity flag into A.
        sta     FB_META_A+FBM_STATE  ; Write a byte from A to fb meta a+fbm state.
        clr     FB_META_A+FBM_DAMAGE  ; Clear fb meta a+fbm damage and update the result flags.
        lda     PLAYER_BG_VALID  ; Read validity byte for the current owner's player save-under into A.
        sta     FB_META_A+FBM_PLAYER_VALID  ; Write a byte from A to fb meta a+fbm player valid.
        beq     fca_no_player_rows  ; Take fca_no_player_rows when the preceding result was zero.
        lda     PLAYER_VISIBLE_ROWS  ; Read PLAYER_VISIBLE_ROWS into A.
        sta     FB_META_A+FBM_PLAYER_RESERVED  ; Write a byte from A to fb meta a+fbm player reserved.
        bra     fca_player_rows_done  ; Continue at fca_player_rows_done with the current register state.
fca_no_player_rows
        clr     FB_META_A+FBM_PLAYER_RESERVED  ; Clear fb meta a+fbm player reserved and update the result flags.
fca_player_rows_done
        ldd     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into D.
        std     FB_META_A+FBM_PLAYER_FB  ; Write a word from D to fb meta a+fbm player fb.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        ldu     #FB_META_A+FBM_ENEMIES  ; Point U to FB_META_A+FBM_ENEMIES.
        ldy     #16             ; Use Y to count 16 iterations.
fbca_enemy
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     fbca_enemy      ; Repeat while Y still counts work.
        clra                    ; Clear A and update the result flags.
        clrb                    ; Clear B and update the result flags.
        std     FB_META_A+FBM_ENEMY_RESERVED  ; Write a word from D to fb meta a+fbm enemy reserved.
        std     FB_META_A+FBM_ENEMY_RESERVED+2  ; Write a word from D to fb meta a+fbm enemy reserved+2.
        ldd     ENEMY_BG_RING   ; Read ENEMY_BG_RING into D.
        std     FB_META_A+FBM_ENEMY_RINGS  ; Write a word from D to fb meta a+fbm enemy rings.
        ldd     ENEMY_BG_RING+2  ; Read ENEMY_BG_RING at byte offset +2 into D.
        std     FB_META_A+FBM_ENEMY_RINGS+2  ; Write a word from D to fb meta a+fbm enemy rings+2.
        rts                     ; Return to the caller.

        ifeq    PERSISTENT_FB
; === Subroutine ===
; Name: framebuffer_begin_fallback
; Type: Subroutine
; Category: framebuffer
; Summary: Flag B for a full rebuild when the legacy path begins.
; Deep dive: framebuffer-publication
; Arguments: Legacy build; PAR5 maps page $34
; Returns: None
; Clobbers: A, CC
; Reads: FB_INIT_STATE
; Writes: FB_META_B state byte
; Side effects: None
; Invariants: Uninitialized ledgers are left alone.
; Other entry points: None
; === End ===
framebuffer_begin_fallback
        tst     FB_INIT_STATE   ; Test owner metadata hydration and commit protocol initialized without modifying it.
        beq     fbb_done        ; Take fbb_done when owner metadata hydration and commit protocol initialized is zero.
        lda     #FBM_FULL_REBUILD  ; Load full-rebuild flag into A.
        sta     FB_META_B+FBM_STATE  ; Write a byte from A to fb meta b+fbm state.
fbb_done
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: framebuffer_finish_fallback
; Type: Subroutine
; Category: framebuffer
; Summary: Refresh A-side restoration history at the end of a legacy transaction.
; Deep dive: framebuffer-publication
; Arguments: Legacy build; A-side pixels and restoration history are current
; Returns: None
; Clobbers: D, X, Y, U, CC
; Reads: FB_INIT_STATE and A-side capture inputs
; Writes: FB_META_A
; Side effects: None
; Invariants: Capture is conditional on initialized ownership.
; Other entry points: None
; === End ===
framebuffer_finish_fallback
        tst     FB_INIT_STATE   ; Test owner metadata hydration and commit protocol initialized without modifying it.
        beq     fbff_done       ; Take fbff_done when owner metadata hydration and commit protocol initialized is zero.
        lbsr    framebuffer_capture_a  ; Call framebuffer_capture_a to record A-side restoration metadata during initialization or legacy rendering.
fbff_done
        rts                     ; Return to the caller.
        endc

; === Subroutine ===
; Name: enemy_collect_impl
; Type: Subroutine
; Category: state
; Summary: Consume the visible vegetable when the player enters the nest pickup cells.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Current player cell and vegetable state
; Returns: On pickup, consumed flag, movement freeze and score update
; Clobbers: D, CC
; Reads: VEG_STATE, PLAYER_CELL_X/Y, SCORE_BCD, current render flags
; Writes: VEG_STATE, FREEZE_TIMER, SCORE_BCD, optional HIGH_BCD and render intents
; Side effects: Queues HUD and nest work and suspends enemy movement after a pickup.
; Invariants: A consumed or absent vegetable cannot be scored a second time.
; Other entry points: None
; === End ===
enemy_collect_impl
        lda     VEG_STATE       ; Read VEG_STATE into A.
        cmpa    #1              ; Compare A with 1; keep A intact.
        bne     ec_done         ; Take ec_done when A differs from 1.
        lda     PLAYER_CELL_X   ; Read logical player maze column into A.
        cmpa    #11             ; Compare A with 11; keep A intact.
        blo     ec_done         ; Take ec_done if the unsigned value is below 11.
        cmpa    #13             ; Compare A with 13; keep A intact.
        bhi     ec_done         ; Take ec_done if the unsigned value exceeds 13.
        lda     PLAYER_CELL_Y   ; Read logical player maze row into A.
        cmpa    #11             ; Compare A with 11; keep A intact.
        blo     ec_done         ; Take ec_done if the unsigned value is below 11.
        cmpa    #13             ; Compare A with 13; keep A intact.
        bhi     ec_done         ; Take ec_done if the unsigned value exceeds 13.
        lda     #2              ; Load 2 into A.
        sta     VEG_STATE       ; Store A in VEG_STATE.
        inc     ENEMY_NEST_DIRTY  ; Increment nest repaint request consumed by enemy rendering and update the result flags.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     #ERF_DIRTY|ERF_NEST  ; Set the indicated bits of A from ERF_DIRTY|ERF_NEST.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
        ldd     #300            ; Load 300 into D.
        std     FREEZE_TIMER    ; Store D in 16-bit freeze countdown.
        ; Level-1 cucumber placeholder score: 1,000 points.
        lda     SCORE_BCD+1     ; Read middle packed-decimal score byte into A.
        adda    #$10            ; Add $10 to A.
        daa                     ; Correct A to packed decimal and propagate decimal carry.
        sta     SCORE_BCD+1     ; Write a byte from A to middle packed-decimal score byte.
        bcc     ec_score_done   ; Take ec_score_done when the prior result is C clear.
        lda     SCORE_BCD       ; Read three-byte packed-decimal player score into A.
        adca    #0              ; Add 0 and the incoming carry to A.
        daa                     ; Correct A to packed decimal and propagate decimal carry.
        sta     SCORE_BCD       ; Store A in three-byte packed-decimal player score.
ec_score_done
        ifeq    SHARED_TEXT_ENABLED
        ldd     SCORE_BCD       ; Read three-byte packed-decimal player score into D.
        std     HIGH_BCD        ; Store D in three-byte packed-decimal high score.
        lda     SCORE_BCD+2     ; Read SCORE_BCD at byte offset +2 into A.
        sta     HIGH_BCD+2      ; Write a byte from A to HIGH_BCD at byte offset +2.
        endc
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        ora     #$02            ; Set the indicated bits of A from $02.
        sta     RENDER_FLAGS    ; Store A in primary request bits for foreground background and actor work.
ec_done
        rts                     ; Return to the caller.

; Try the resident Arcade pursuit candidate, then scan pseudo-random legal
; directions. Reversal remains available only when other choices are blocked.
; === Subroutine ===
; Name: enemy_choose_direction
; Type: Subroutine
; Category: movement
; Summary: Test the pursuit candidate, then scan the random order and try reversal last.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X points to an active enemy record. The resident pursuit helper establishes ENEMY_PTR and ENEMY_REVERSE.
; Returns: Record direction selected, or DIR_NONE if blocked
; Clobbers: D, X, Y, U, CC
; Reads: Enemy and player cells, pursuit state, RNG_STATE, legal exits
; Writes: Record direction, pursuit and legality scratch
; Side effects: None
; Invariants: Every selected direction passes the live legality check.
; Other entry points: None
; === End ===
enemy_choose_direction
        jsr     ai_chase_candidate  ; Ask resident pursuit for a candidate, reported through carry.
        bcc     ecd_random      ; Take ecd_random when the prior result is C clear.
        bsr     enemy_direction_legal  ; Call enemy_direction_legal to validate movement using maze exits, the den exception and live gate ownership.
        bcs     ecd_choose      ; Take ecd_choose when the prior result is C set.
ecd_random
        lda     RNG_STATE+1     ; Read low random-state byte into A.
        adda    ENEMY_WORK      ; Add scratch count or remaining slot index for the current scan to A.
        anda    #3              ; Keep the bits of A selected by 3.
        sta     ENEMY_CANDIDATE  ; Store A in proposed direction ordinal for the live maze-legality test.
        lda     #4              ; Load 4 into A.
        sta     GATE_COPY_COUNT  ; Store A in GATE_COPY_COUNT.
ecd_scan
        lda     ENEMY_CANDIDATE  ; Read proposed direction ordinal for the live maze-legality test into A.
        cmpa    ENEMY_REVERSE   ; Compare A with reverse direction held back for the final fallback candidate; keep A intact.
        beq     ecd_next        ; Take ecd_next when A equals ENEMY_REVERSE.
        bsr     enemy_direction_legal  ; Call enemy_direction_legal to validate movement using maze exits, the den exception and live gate ownership.
        bcs     ecd_choose      ; Take ecd_choose when the prior result is C set.
ecd_next
        inc     ENEMY_CANDIDATE  ; Increment proposed direction ordinal for the live maze-legality test and update the result flags.
        lda     ENEMY_CANDIDATE  ; Read proposed direction ordinal for the live maze-legality test into A.
        anda    #3              ; Keep the bits of A selected by 3.
        sta     ENEMY_CANDIDATE  ; Store A in proposed direction ordinal for the live maze-legality test.
        dec     GATE_COPY_COUNT  ; Decrement GATE_COPY_COUNT and update the result flags.
        bne     ecd_scan        ; Repeat at ecd_scan while the decremented count is nonzero.
        lda     ENEMY_REVERSE   ; Read reverse direction held back for the final fallback candidate into A.
        sta     ENEMY_CANDIDATE  ; Store A in proposed direction ordinal for the live maze-legality test.
        bsr    enemy_direction_legal  ; Call enemy_direction_legal to validate movement using maze exits, the den exception and live gate ownership.
        bcc     ecd_blocked     ; Take ecd_blocked when the prior result is C clear.
ecd_choose
        ldx     ENEMY_PTR       ; Read saved enemy record pointer during pursuit, legality and skull scans into X.
        lda     ENEMY_CANDIDATE  ; Read proposed direction ordinal for the live maze-legality test into A.
        sta     7,x             ; Write a byte from A to enemy record direction byte.
        rts                     ; Return to the caller.
ecd_blocked
        ldx     ENEMY_PTR       ; Read saved enemy record pointer during pursuit, legality and skull scans into X.
        lda     #DIR_NONE       ; Load no-direction sentinel into A.
        sta     7,x             ; Write a byte from A to enemy record direction byte.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: enemy_direction_legal
; Type: Subroutine
; Category: movement
; Summary: Validate movement using maze exits, the den exception and live gate ownership.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: ENEMY_PTR points to enemy record; ENEMY_CANDIDATE is 0-3
; Returns: C set for legal movement
; Clobbers: D, X, Y, U, CC
; Reads: Enemy cell, candidate, maze navigation, gate ownership and gate state
; Writes: ENTITY_X/Y, GATE_WORK_ID, GATE_X/Y on the slow path
; Side effects: None
; Invariants: A gate-owned target is rechecked against current orientation.
; Other entry points: None
; === End ===
enemy_direction_legal
        ldx     ENEMY_PTR       ; Read saved enemy record pointer during pursuit, legality and skull scans into X.
        lda     5,x             ; Read enemy record maze cell row into A.
        cmpa    #11             ; Compare A with 11; keep A intact.
        blo     edl_slow         ; retain the den-entrance exception
        ldb     #24             ; Load 24 into B.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        addb    4,x             ; Add enemy record maze cell column to B.
        adca    #0              ; Add 0 and the incoming carry to A.
        ldy     #maze_nav       ; Point Y to static maze navigation bytes.
        leay    d,y             ; Set Y to Y plus d for the next address.
        lda     ,y              ; Read Y into A.
        ldy     #enemy_exit_masks  ; Point Y to source exit bits for north, east, south and west travel.
        ldb     ENEMY_CANDIDATE  ; Read proposed direction ordinal for the live maze-legality test into B.
        anda    b,y             ; Keep the bits of A selected by Y+B.
        lbeq    edl_clear       ; Take edl_clear when the preceding result was zero.
        ; A non-gate current cell can still enter a gate-owned target. Recheck
        ; that target before accepting the static fast path.
        leau    enemy_target_offsets,pcr  ; Set U to PCR plus enemy_target_offsets for the next address.
        ldb     ENEMY_CANDIDATE  ; Read proposed direction ordinal for the live maze-legality test into B.
        ldb     b,u             ; Read U+B into B.
        leay    b,y             ; Set Y to Y plus b for the next address.
        leay    maze_gate_owner-maze_nav,y  ; Set Y to Y plus maze_gate_owner-maze_nav for the next address.
        lda     ,y              ; Read Y into A.
        bne     edl_slow         ; target gate state must be authoritative
        orcc    #$01            ; Set carry to report this outcome without touching IRQ masks.
        rts                     ; Return the test result in carry.
; Compute and bounds-check the semantic target before consulting gate orientation or its static entry mask.
edl_slow
        lda     4,x             ; Read enemy record maze cell column into A.
        sta     ENTITY_X        ; Store A in temporary entity or candidate cell column.
        lda     5,x             ; Read enemy record maze cell row into A.
        sta     ENTITY_Y        ; Store A in temporary entity or candidate cell row.
        ldb     ENEMY_CANDIDATE  ; Decode the requested N/E/S/W direction to compute the target cell.
        beq     edl_north       ; Take edl_north when the preceding result was zero.
        cmpb    #1              ; Compare B with 1; keep B intact.
        beq     edl_east        ; Take edl_east when B equals 1.
        cmpb    #2              ; Compare B with 2; keep B intact.
        beq     edl_south       ; Take edl_south when B equals 2.
        dec     ENTITY_X        ; Decrement temporary entity or candidate cell column and update the result flags.
        bra     edl_bounds      ; Continue at edl_bounds with the current register state.
edl_north
        dec     ENTITY_Y        ; Decrement temporary entity or candidate cell row and update the result flags.
        bra     edl_bounds      ; Continue at edl_bounds with the current register state.
edl_east
        inc     ENTITY_X        ; Increment temporary entity or candidate cell column and update the result flags.
        bra     edl_bounds      ; Continue at edl_bounds with the current register state.
edl_south
        inc     ENTITY_Y        ; Increment temporary entity or candidate cell row and update the result flags.
edl_bounds
        lda     ENTITY_X        ; Read temporary entity or candidate cell column into A.
        cmpa    #24             ; Reject negative wraparound and coordinates beyond the 24-cell edge.
        lbhs    edl_clear       ; Take edl_clear if the unsigned value is at least 24.
        lda     ENTITY_Y        ; Read temporary entity or candidate cell row into A.
        cmpa    #24             ; Reject negative wraparound and coordinates beyond the 24-cell edge.
        lbhs    edl_clear       ; Take edl_clear if the unsigned value is at least 24.
        ldx     ENEMY_PTR       ; Read saved enemy record pointer during pursuit, legality and skull scans into X.
        lda     5,x             ; Read X+5 into A.
        cmpa    #10             ; Compare A with 10; keep A intact.
        bhi     edl_offset      ; Take edl_offset if the unsigned value exceeds 10.
        lda     ENTITY_X        ; Read temporary entity or candidate cell column into A.
        cmpa    #12             ; Compare A with 12; keep A intact.
        bne     edl_offset      ; Take edl_offset when A differs from 12.
        lda     ENTITY_Y        ; Read temporary entity or candidate cell row into A.
        cmpa    #11             ; Compare A with 11; keep A intact.
        lbeq    edl_clear       ; do not re-enter the den from cell (12,10)
edl_offset
        lda     ENTITY_Y        ; Read temporary entity or candidate cell row into A.
        ldb     #24             ; Load 24 into B.
        mul                     ; Multiply target row by the maze width in cells.
        addb    ENTITY_X        ; Add temporary entity or candidate cell column to B.
        adca    #0              ; Propagate the column add carry into the high byte of the cell index.
        ldy     #maze_gate_owner  ; Point Y to cell-to-gate ownership map.
        leay    d,y             ; Set Y to Y plus d for the next address.
        lda     ,y              ; Read Y into A.
        bne     edl_gate        ; Take edl_gate when the preceding result was nonzero.
        leay    maze_nav-maze_gate_owner,y  ; Set Y to Y plus maze_nav-maze_gate_owner for the next address.
        ldb     ,y              ; Read Y into B.
        ldx     #enemy_entry_masks  ; Point X to destination entry bits for north, east, south and west travel.
        lda     ENEMY_CANDIDATE  ; Read proposed direction ordinal for the live maze-legality test into A.
        andb    a,x             ; Keep the bits of B selected by X+A.
        beq     edl_clear       ; Take edl_clear when the preceding result was zero.
        orcc    #$01            ; Set carry to report this outcome without touching IRQ masks.
        rts                     ; Return the test result in carry.
; The gate-owner table is one-based. Resolve the gate geometry and test movement along the open corridor.
edl_gate
        deca                    ; Convert the nonzero owner byte to a zero-based gate index.
        sta     GATE_WORK_ID    ; Store A in zero-based legacy gate index or outer entity scan count.
        ldb     #3              ; Set the three-byte record stride before scaling the index.
        mul                     ; Scale the zero-based gate ordinal to the three-byte geometry record.
        ldy     #maze_gates     ; Point Y to packed gate coordinates and geometry.
        leay    d,y             ; Set Y to Y plus d for the next address.
        lda     ,y              ; Read Y into A.
        sta     GATE_X          ; Store A in gate cell column for bounds and live legality checks.
        lda     1,y             ; Read Y+1 into A.
        sta     GATE_Y          ; Store A in gate cell row for bounds and live legality checks.
        ldy     #GATE_STATE     ; Point Y to live state bytes indexed by zero-based gate identity.
        ldb     GATE_WORK_ID    ; Read zero-based legacy gate index or outer entity scan count into B.
        lda     b,y             ; Read Y+B into A.
        bita    #1              ; Test the orientation flag before checking the gate offsets and travel axis.
        bne     edl_vertical_gate  ; Take edl_vertical_gate when the preceding result was nonzero.
        lda     ENTITY_X        ; Read temporary entity or candidate cell column into A.
        cmpa    GATE_X          ; Compare A with gate cell column for bounds and live legality checks; keep A intact.
        bne     edl_clear       ; Take edl_clear when A differs from GATE_X.
        lda     ENTITY_Y        ; Read temporary entity or candidate cell row into A.
        suba    GATE_Y          ; Subtract gate cell row for bounds and live legality checks from A.
        beq     edl_clear       ; Take edl_clear when the preceding result was zero.
        cmpa    #1              ; Compare A with 1; keep A intact.
        beq     edl_horizontal_dir  ; Take edl_horizontal_dir when A equals 1.
        cmpa    #-1             ; Compare A with -1; keep A intact.
        bne     edl_clear       ; Take edl_clear when A differs from -1.
edl_horizontal_dir
        lda     ENEMY_CANDIDATE  ; Read proposed direction ordinal for the live maze-legality test into A.
        cmpa    #1              ; Compare A with 1; keep A intact.
        beq     edl_set         ; Take edl_set when A equals 1.
        cmpa    #3              ; Compare A with 3; keep A intact.
        beq     edl_set         ; Take edl_set when A equals 3.
        bra     edl_clear       ; Continue at edl_clear with the current register state.
edl_vertical_gate
        lda     ENTITY_Y        ; Read temporary entity or candidate cell row into A.
        cmpa    GATE_Y          ; Compare A with gate cell row for bounds and live legality checks; keep A intact.
        bne     edl_clear       ; Take edl_clear when A differs from GATE_Y.
        lda     ENTITY_X        ; Read temporary entity or candidate cell column into A.
        suba    GATE_X          ; Subtract gate cell column for bounds and live legality checks from A.
        beq     edl_clear       ; Take edl_clear when the preceding result was zero.
        cmpa    #1              ; Compare A with 1; keep A intact.
        beq     edl_vertical_dir  ; Take edl_vertical_dir when A equals 1.
        cmpa    #-1             ; Compare A with -1; keep A intact.
        bne     edl_clear       ; Take edl_clear when A differs from -1.
edl_vertical_dir
        lda     ENEMY_CANDIDATE  ; Read proposed direction ordinal for the live maze-legality test into A.
        beq     edl_set         ; Take edl_set when the preceding result was zero.
        cmpa    #2              ; Compare A with 2; keep A intact.
        bne     edl_clear       ; Take edl_clear when A differs from 2.
edl_set
        orcc    #$01            ; Set carry to report this outcome without touching IRQ masks.
        rts                     ; Return the test result in carry.
edl_clear
        andcc   #$FE            ; Clear carry to report this outcome without touching IRQ masks.
        rts                     ; Return the test result in carry.

; Direction-indexed tables are in north, east, south, west order. Source exit bits and target entry bits face opposite sides.
; === Table ===
; Name: enemy_entry_masks
; Type: Table
; Category: lookup
; Summary: Destination entry bits for north, east, south and west travel.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_direction_legal
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
enemy_entry_masks
        fcb     $04,$08,$01,$02  ; Emit the next entries in index order.
; === Table ===
; Name: enemy_exit_masks
; Type: Table
; Category: lookup
; Summary: Source exit bits for north, east, south and west travel.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_direction_legal
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
enemy_exit_masks
        fcb     $01,$02,$04,$08  ; Emit the next entries in index order.
; === Table ===
; Name: enemy_target_offsets
; Type: Table
; Category: lookup
; Summary: Signed neighbouring cell offsets in the 24-column maze, in direction order.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_direction_legal
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
enemy_target_offsets
        fcb     -24,1,24,-1     ; Emit the next entries in index order.

; === Subroutine ===
; Name: enemy_player_contact
; Type: Subroutine
; Category: actor-contact
; Summary: Tail-call the resident arcade hitbox check.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X points to an active enemy record
; Returns: C set when both axis separations are at most eight pixels
; Clobbers: D, CC except interrupt masks
; Reads: PLAYER_FB and framebuffer origin at 1,X
; Writes: None
; Side effects: None
; Invariants: X is preserved. Origins share two-pixel row parity.
; Other entry points: None
; === End ===
enemy_player_contact
        jmp     resident_enemy_player_contact  ; Tail-transfer to resident_enemy_player_contact with the current caller return address.

; X points at the active record. Only the matching skull record is removed.
; === Subroutine ===
; Name: enemy_skull_test
; Type: Subroutine
; Category: movement
; Summary: Remove the matching skull when an enemy arrives at its cell.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X points to the active enemy record
; Returns: Matching interaction consumed and render dirtied
; Clobbers: A, X, U, CC
; Reads: Enemy cell, ENTITY_COUNT, ENTITY_TABLE
; Writes: Matching entity and enemy records, active and nest state, render scratch
; Side effects: Retains the removed enemy type for the next release.
; Invariants: Only a live matching skull triggers removal.
; Other entry points: None
; === End ===
enemy_skull_test
        stx     ENEMY_PTR       ; Store X in saved enemy record pointer during pursuit, legality and skull scans.
        ldu     #ENTITY_TABLE   ; Point U to four-byte semantic entity records with cell coordinates and type.
        lda     ENTITY_COUNT    ; Read number of semantic entity records in the active prefix into A.
        beq     est_done        ; Take est_done when the preceding result was zero.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
est_loop
        lda     2,u             ; Read U+2 into A.
        cmpa    #ENTITY_SKULL   ; Compare A with entity skull; keep A intact.
        beq     est_skull       ; Branch if the entity type identifies a live skull (Z set).
        tsta                    ; Test A without modifying it.
        beq     est_next         ; cleared skulls remain inside the prefix
        rts                      ; randomized skull records are always first
est_skull
        lda     ,u              ; Read U into A.
        ldx     ENEMY_PTR       ; Read saved enemy record pointer during pursuit, legality and skull scans into X.
        cmpa    4,x             ; Compare A with enemy record maze cell column; keep A intact.
        bne     est_next        ; Take est_next when A differs from 4,x.
        lda     1,u             ; Read U+1 into A.
        cmpa    5,x             ; Compare A with enemy record maze cell row; keep A intact.
        bne     est_next        ; Take est_next when A differs from 5,x.
        clr     2,u             ; Clear U+2 and update the result flags.
        lda     ,u              ; Read U into A.
        sta     ENTITY_X        ; Store A in temporary entity or candidate cell column.
        lda     1,u             ; Read U+1 into A.
        sta     ENTITY_Y        ; Store A in temporary entity or candidate cell row.
        sta     RENDER_ZONE_Y   ; Store A in entity row attached to the nest refresh intent.
        ldx     ENEMY_PTR       ; Read saved enemy record pointer during pursuit, legality and skull scans into X.
        lda     ,x              ; Read enemy record active/type byte into A.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        sta     ENEMY_PENDING_TYPE  ; Store A in unpacked replacement type when nonnegative.
        clr     ,x              ; Clear enemy record active/type byte and update the result flags.
        clr     6,x             ; Clear enemy record save-under valid byte and update the result flags.
        dec     ENEMY_ACTIVE    ; Decrement count of live enemy records, bounded by four and update the result flags.
        clr     VEG_STATE       ; Clear VEG_STATE and update the result flags.
        inc     ENEMY_NEST_DIRTY  ; Increment nest repaint request consumed by enemy rendering and update the result flags.
        lda     RENDER_FLAGS    ; Read primary request bits for foreground background and actor work into A.
        ora     #RF_ENTITIES    ; Set the indicated bits of A from broad entity redraw intent.
        sta     RENDER_FLAGS    ; Store A in primary request bits for foreground background and actor work.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     #ERF_DIRTY|ERF_ZONE_REFRESH|ERF_NEST  ; Set the indicated bits of A from ERF_DIRTY|ERF_ZONE_REFRESH|ERF_NEST.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
        rts                     ; Return to the caller.
est_next
        leau    4,u             ; Set U to U plus 4 for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     est_loop        ; Repeat at est_loop while the decremented count is nonzero.
est_done
        rts                     ; Return to the caller.

; Snapshot framebuffer ownership before gameplay mutates any enemy record.
; This routine writes state only; the renderer consumes the snapshot later.
; === Subroutine ===
; Name: roam_snapshot_old
; Type: Subroutine
; Category: copy
; Summary: Snapshot previous enemy footprint addresses and valid bits.
; Deep dive: framebuffer-publication
; Arguments: PAR5 maps page $34
; Returns: Old-slot metadata ready for rendering
; Clobbers: D, X, Y, U, CC in the shared scan
; Reads: ENEMY_TABLE
; Writes: ENEMY_OLD_FB, ENEMY_OLD_VALID, ENEMY_WORK
; Side effects: None
; Invariants: Uses the four slot positions even when some records are inactive.
; Other entry points: None
; === End ===
roam_snapshot_old
        ldu     #ENEMY_OLD_FB   ; Point U to four prior framebuffer pointers, indexed in enemy record order.
        clra                    ; Clear A and update the result flags.
        clrb                    ; Clear B and update the result flags.
        std     ,u              ; Write a word from D to U.
        std     2,u             ; Write a word from D to U+2.
        std     4,u             ; Write a word from D to U+4.
        std     6,u             ; Write a word from D to U+6.
        clr     ENEMY_OLD_VALID  ; Clear bitmask of previous enemy footprints with valid clean save-under and update the result flags.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
rsn_loop
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     rsn_next        ; Take rsn_next when enemy record active/type byte is zero.
        tst     6,x             ; Test enemy record save-under valid byte without modifying it.
        bne     rsn_actor       ; Take rsn_actor when enemy record save-under valid byte is nonzero.
        lda     5,x             ; Read enemy record maze cell row into A.
        cmpa    #11             ; Compare A with 11; keep A intact.
        bhi     rsn_next        ; Take rsn_next if the unsigned value exceeds 11.
rsn_actor
        ifne    PERSISTENT_FB
        bsr    roam_old_slot    ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        else
        lbsr    roam_old_slot   ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        endc
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        std     ,u              ; Write a word from D to U.
        tst     6,x             ; Test enemy record save-under valid byte without modifying it.
        beq     rsn_next        ; Take rsn_next when enemy record save-under valid byte is zero.
        ldb     ENEMY_WORK      ; Read scratch count or remaining slot index for the current scan into B.
        ldy     #roam_reverse_masks  ; Point Y to descending slot count to actor bit conversion.
        ldb     b,y             ; Read Y+B into B.
        orb     ENEMY_OLD_VALID  ; Set the indicated bits of B from bitmask of previous enemy footprints with valid clean save-under.
        stb     ENEMY_OLD_VALID  ; Store B in bitmask of previous enemy footprints with valid clean save-under.
rsn_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     rsn_loop        ; Repeat at rsn_loop while the decremented count is nonzero.
        rts                     ; Return to the caller.

; === Table ===
; Name: roam_reverse_masks
; Type: Table
; Category: lookup
; Summary: Descending slot count to actor bit conversion; index zero has no slot.
; Deep dive: framebuffer-publication
; Reads: Actor restore, strip capture and old-position snapshot
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
roam_reverse_masks
        fcb     0,8,4,2,1       ; Emit the next entries in index order.
; === Table ===
; Name: roam_slot_masks
; Type: Table
; Category: lookup
; Summary: Zero-based enemy record index to validity-bit conversion.
; Deep dive: framebuffer-publication
; Reads: framebuffer_prepare_back
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
roam_slot_masks
        fcb     1,2,4,8         ; Emit the next entries in index order.

; Import the final old/new unions after gameplay mutation, then remove every
; owned old actor in shadow before capturing any destination background.
        ifeq    PERSISTENT_FB
; === Subroutine ===
; Name: roam_prepare_shadow
; Type: Subroutine
; Category: copy
; Summary: Stage roaming damage and restore old actors on the legacy shadow surface.
; Deep dive: framebuffer-publication
; Arguments: Legacy build; old roaming snapshot is available
; Returns: Old actor footprints removed before new captures
; Clobbers: D, X, Y, U, CC
; Reads: Current and saved enemy positions and save-under
; Writes: Shadow pixels, roaming and rectangle scratch, framebuffer mappings
; Side effects: None
; Invariants: Clean underlay is recovered before any overlapping new capture.
; Other entry points: None
; === End ===
roam_prepare_shadow
        clr     ENEMY_ROAMING   ; Clear roaming state scratch in the legacy shadow compositor and update the result flags.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
rps_copy_loop
        lbsr    roam_old_slot   ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        ldd     ,u              ; Read U into D.
        beq     rps_copy_next   ; Take rps_copy_next when the preceding result was zero.
        inc     ENEMY_ROAMING   ; Increment roaming state scratch in the legacy shadow compositor and update the result flags.
        tst     ,x              ; Test X without modifying it.
        beq     rps_old_only    ; Take rps_old_only when X is zero.
        lbsr    roam_set_final_union  ; Call roam_set_final_union to build the legacy copy-back rectangle covering the old and new footprints.
        bra     rps_copy_region  ; Continue at rps_copy_region with the current register state.
rps_old_only
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
        lda     #8              ; Set the eight-byte native sprite width.
        sta     GATE_RECT_WIDTH  ; Store A in copy rectangle width in framebuffer bytes.
        lda     #16             ; Load 16 into A.
        sta     GATE_RECT_ROWS  ; Store A in copy rectangle height in scanlines.
rps_copy_region
        pshs    x               ; Save X on the system stack across the next operation.
        lbsr    gate_region_to_shadow  ; Call gate_region_to_shadow to copy the bounded live rectangle into corresponding shadow pages.
        puls    x               ; Recover X from the system stack.
rps_copy_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     rps_copy_loop   ; Repeat at rps_copy_loop while the decremented count is nonzero.
        tst     ENEMY_ROAMING   ; Test roaming state scratch in the legacy shadow compositor without modifying it.
        beq     rps_done        ; Take rps_done when roaming state scratch in the legacy shadow compositor is zero.
        lbsr    gate_map_shadow  ; Call gate_map_shadow to map legacy shadow pages over the four framebuffer windows.
        ; A transition seeded from the freshly rebuilt nest can overlap an
        ; established roaming actor. Restore every valid old actor once so
        ; all destination saves observe actor-free pixels.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
rps_restore_loop
        ldb     ENEMY_WORK      ; Read scratch count or remaining slot index for the current scan into B.
        ldy     #roam_reverse_masks  ; Point Y to descending slot count to actor bit conversion.
        ldb     b,y             ; Read Y+B into B.
        andb    ENEMY_OLD_VALID  ; Keep the bits of B selected by bitmask of previous enemy footprints with valid clean save-under.
        beq     rps_restore_next  ; Take rps_restore_next when the preceding result was zero.
        lbsr    roam_old_slot   ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        ldd     ,u              ; Read U into D.
        pshs    x               ; Save X on the system stack across the next operation.
        tfr     d,x             ; Copy D into X for the next calculation.
        lbsr    roam_bg_address  ; Call roam_bg_address to locate this enemy's compact save-under buffer for the selected owner.
        lbsr    roam_copy_bg_to_fb  ; Call roam_copy_bg_to_fb to restore a 16-row roaming footprint from compact save-under.
        puls    x               ; Recover X from the system stack.
rps_restore_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     rps_restore_loop  ; Repeat at rps_restore_loop while the decremented count is nonzero.
        lbsr    gate_map_live   ; Call gate_map_live to map the current framebuffer owner into CPU framebuffer windows.
rps_done
        rts                     ; Return to the caller.

; After the nest has been republished, stage any newly transitioned enemy,
; save every clean destination, draw every actor, then publish final unions.
; === Subroutine ===
; Name: roam_finish_shadow
; Type: Subroutine
; Category: copy
; Summary: Capture and draw new roaming actors, then copy legacy shadow unions back.
; Deep dive: framebuffer-publication
; Arguments: Legacy build; old actors removed from shadow
; Returns: Final roaming regions composed
; Clobbers: D, X, Y, U, CC
; Reads: Enemy records and old/new footprint unions
; Writes: Save-under, shadow and live framebuffer pixels, mapping and roaming scratch
; Side effects: None
; Invariants: The legacy path publishes complete unions after drawing.
; Other entry points: None
; === End ===
roam_finish_shadow
        tst     ENEMY_ROAMING   ; Test roaming state scratch in the legacy shadow compositor without modifying it.
        lbeq    rfs_done        ; Take rfs_done when roaming state scratch in the legacy shadow compositor is zero.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
rfs_seed_loop
        tst     ,x              ; Test X without modifying it.
        beq     rfs_seed_next   ; Take rfs_seed_next when X is zero.
        lda     5,x             ; Read X+5 into A.
        cmpa    #10             ; Compare A with 10; keep A intact.
        bhi     rfs_seed_next   ; Take rfs_seed_next if the unsigned value exceeds 10.
        tst     6,x             ; Test X+6 without modifying it.
        bne     rfs_seed_next   ; Take rfs_seed_next when X+6 is nonzero.
        lbsr    roam_set_final_union  ; Call roam_set_final_union to build the legacy copy-back rectangle covering the old and new footprints.
        pshs    x               ; Save X on the system stack across the next operation.
        lbsr    gate_region_to_shadow  ; Call gate_region_to_shadow to copy the bounded live rectangle into corresponding shadow pages.
        puls    x               ; Recover X from the system stack.
rfs_seed_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     rfs_seed_loop   ; Repeat at rfs_seed_loop while the decremented count is nonzero.

        lbsr    gate_map_shadow  ; Call gate_map_shadow to map legacy shadow pages over the four framebuffer windows.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
rfs_save_loop
        tst     ,x              ; Test X without modifying it.
        beq     rfs_save_next   ; Take rfs_save_next when X is zero.
        tst     6,x             ; Test X+6 without modifying it.
        bne     rfs_save_actor  ; Take rfs_save_actor when X+6 is nonzero.
        lda     5,x             ; Read X+5 into A.
        cmpa    #10             ; Compare A with 10; keep A intact.
        bhi     rfs_save_next   ; Take rfs_save_next if the unsigned value exceeds 10.
rfs_save_actor
        pshs    x               ; Save X on the system stack across the next operation.
        ldx     1,x             ; Read X+1 into X.
        lbsr    roam_bg_address  ; Call roam_bg_address to locate this enemy's compact save-under buffer for the selected owner.
        lbsr    roam_copy_fb_to_bg  ; Call roam_copy_fb_to_bg to initialize a full 16-row capture of the current roaming rectangle.
        puls    x               ; Recover X from the system stack.
        lda     #1              ; Load 1 into A.
        sta     6,x             ; Write a byte from A to X+6.
rfs_save_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     rfs_save_loop   ; Repeat at rfs_save_loop while the decremented count is nonzero.

        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
rfs_draw_loop
        tst     ,x              ; Test X without modifying it.
        beq     rfs_draw_next   ; Take rfs_draw_next when X is zero.
        tst     6,x             ; Test X+6 without modifying it.
        beq     rfs_draw_next   ; Take rfs_draw_next when X+6 is zero.
        ldb     7,x             ; Read X+7 into B.
        pshs    x               ; Save X on the system stack across the next operation.
        ldx     1,x             ; Read X+1 into X.
        lbsr    draw_enemy_fb   ; Call draw_enemy_fb to select the enemy frame and decode it into the mapped framebuffer.
        puls    x               ; Recover X from the system stack.
rfs_draw_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     rfs_draw_loop   ; Repeat at rfs_draw_loop while the decremented count is nonzero.
        lbsr    gate_map_live   ; Call gate_map_live to map the current framebuffer owner into CPU framebuffer windows.

        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
rfs_publish_loop
        lbsr    roam_old_slot   ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        ldd     ,u              ; Read U into D.
        beq     rfs_publish_next  ; Take rfs_publish_next when the preceding result was zero.
        lbsr    roam_set_final_union  ; Call roam_set_final_union to build the legacy copy-back rectangle covering the old and new footprints.
        pshs    x               ; Save X on the system stack across the next operation.
        lbsr    gate_region_from_shadow  ; Call gate_region_from_shadow to copy the finished shadow rectangle back to the live framebuffer.
        puls    x               ; Recover X from the system stack.
rfs_publish_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     rfs_publish_loop  ; Repeat at rfs_publish_loop while the decremented count is nonzero.
rfs_done
        rts                     ; Return to the caller.

; Restore and publish every roaming footprint before lifecycle reset clears
; the records. Nest occupants are removed by the normal nest composition.
roam_despawn_all
        lbsr    roam_prepare_shadow  ; Call roam_prepare_shadow to stage roaming damage and restore old actors on the legacy shadow surface.
        tst     ENEMY_ROAMING   ; Test roaming state scratch in the legacy shadow compositor without modifying it.
        beq     rda_done        ; Take rda_done when roaming state scratch in the legacy shadow compositor is zero.
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
rda_loop
        lbsr    roam_old_slot   ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        ldd     ,u              ; Read U into D.
        beq     rda_next        ; Take rda_next when the preceding result was zero.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
        lda     #8              ; Set the eight-byte native sprite width.
        sta     GATE_RECT_WIDTH  ; Store A in copy rectangle width in framebuffer bytes.
        lda     #16             ; Load 16 into A.
        sta     GATE_RECT_ROWS  ; Store A in copy rectangle height in scanlines.
        pshs    x               ; Save X on the system stack across the next operation.
        lbsr    gate_region_from_shadow  ; Call gate_region_from_shadow to copy the finished shadow rectangle back to the live framebuffer.
        puls    x               ; Recover X from the system stack.
rda_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     rda_loop        ; Repeat at rda_loop while the decremented count is nonzero.
rda_done
        rts                     ; Return to the caller.
        endc

; U returns the old-pointer slot or this record's 128-byte background buffer.
; === Subroutine ===
; Name: roam_old_slot
; Type: Subroutine
; Category: copy
; Summary: Resolve the saved framebuffer pointer slot for this enemy.
; Deep dive: framebuffer-publication
; Arguments: ENEMY_WORK is the descending record count, 4 through 1
; Returns: U points to the two-byte old address
; Clobbers: A, U, CC
; Reads: ENEMY_WORK
; Writes: None
; Side effects: None
; Invariants: Record index is 4 minus ENEMY_WORK.
; Other entry points: None
; === End ===
roam_old_slot
        lda     #4              ; Load 4 into A.
        suba    ENEMY_WORK      ; Subtract scratch count or remaining slot index for the current scan from A.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        ldu     #ENEMY_OLD_FB   ; Point U to four prior framebuffer pointers, indexed in enemy record order.
        leau    a,u             ; Set U to U plus a for the next address.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: roam_bg_address
; Type: Subroutine
; Category: copy
; Summary: Locate this enemy's compact save-under buffer for the selected owner.
; Deep dive: framebuffer-publication
; Arguments: ENEMY_WORK is 4 through 1
; Returns: U points to the 128-byte save-under
; Clobbers: D, U, CC
; Reads: ENEMY_WORK, FB_BACK_ID
; Writes: None
; Side effects: None
; Invariants: Each owner has four equally spaced buffers.
; Other entry points: None
; === End ===
roam_bg_address
        lda     #4              ; Load 4 into A.
        suba    ENEMY_WORK      ; Subtract scratch count or remaining slot index for the current scan from A.
        ldb     #128            ; Load 128 into B.
        mul                     ; Compute record index × 128 for the owner-local buffer offset.
        tst     FB_BACK_ID      ; Test logical BACK owner byte, adjacent to PENDING without modifying it.
        bne     rba_buffer_b    ; Take rba_buffer_b when logical BACK owner byte, adjacent to PENDING is nonzero.
        addd    #ENEMY_BG_BASE  ; Add owner A's four 128-byte roaming save-under slots to D.
        bra     rba_done        ; Continue at rba_done with the current register state.
rba_buffer_b
        addd    #ENEMY_BG_B     ; Add owner B's four 128-byte roaming save-under slots to D.
rba_done
        tfr     d,u             ; Copy D into U for the next calculation.
        rts                     ; Return to the caller.

        ifne    PERSISTENT_FB
; U returns this actor's packed row/column ring phase.
; === Subroutine ===
; Name: roam_ring_slot
; Type: Subroutine
; Category: copy
; Summary: Find the packed row and column phase byte for this enemy.
; Deep dive: framebuffer-publication
; Arguments: ENEMY_WORK is 4 through 1
; Returns: U points to the active ring phase byte
; Clobbers: A, U, CC
; Reads: ENEMY_WORK
; Writes: None
; Side effects: None
; Invariants: Slot order matches ENEMY_TABLE.
; Other entry points: None
; === End ===
roam_ring_slot
        lda     #4              ; Load 4 into A.
        suba    ENEMY_WORK      ; Subtract scratch count or remaining slot index for the current scan from A.
        ldu     #ENEMY_BG_RING  ; Point U to ENEMY_BG_RING.
        leau    a,u             ; Set U to U plus a for the next address.
        rts                     ; Return to the caller.

; Retain an unchanged clean destination, rotate/capture a recognized exposed
; strip, or normalize with a full capture for every conservative fallback.
; Input: X = current enemy record.
; @audit {"id":"enemy-background","kind":"background","symbol":"ENEMY_BG_BASE","owner":"Selected BACK roaming enemy slots","extent":"Four 128-byte save-under buffers per owner; ring phases in ENEMY_BG_RING","clean_source":"Actor-free framebuffer closure, refreshed strips or full recapture","capture":["roam_update_background","roam_copy_fb_to_bg"],"restore":["roam_copy_bg_to_fb","actor_closure_restore"],"draw":["actor_closure_draw"],"validity":["ENEMY_CAPTURE_DIRTY","ENEMY_BG_RING"],"invalidation":["roam_mark_underlay","framebuffer_init_impl"],"publication":["framebuffer_capture_back"],"order":"Hydrate selected BACK metadata; restore affected actor closure; capture clean pixels; draw actors; publish metadata. Declaration, not control-flow proof.","overlap":"Closure restoration must remove overlapping actors before capture. A/B owner metadata follows the selected framebuffer, not the actor alone.","verifier":["scripts/verify_enemy_framebuffer.py"]}
; === Subroutine ===
; Name: roam_update_background
; Type: Subroutine
; Category: copy
; Summary: Reuse, rotate or fully refresh the roaming actor's save-under.
; Deep dive: framebuffer-publication
; Arguments: X points to the current enemy record; BACK is actor-free
; Returns: Current destination underlay recorded
; Clobbers: D, Y, U, CC; X restored
; Reads: Prior owner history and dirty bit, current enemy location, clean BACK
; Writes: Selected ring phase, save-under pixels and copy scratch
; Side effects: None
; Invariants: Strip reuse requires valid unmodified old pixels and a supported displacement.
; Other entry points: None
; === End ===
roam_update_background
        ldb     ENEMY_WORK      ; Read scratch count or remaining slot index for the current scan into B.
        ldy     #roam_reverse_masks  ; Point Y to descending slot count to actor bit conversion.
        ldb     b,y             ; Read Y+B into B.
        bitb    ENEMY_CAPTURE_DIRTY  ; Test B against per-actor mask requiring a full capture instead of strip reuse without storing the AND result.
        bne     rub_full        ; Take rub_full when the preceding result was nonzero.
        andb    ENEMY_OLD_VALID  ; Keep the bits of B selected by bitmask of previous enemy footprints with valid clean save-under.
        beq     rub_full        ; Take rub_full when the preceding result was zero.
        bsr    roam_old_slot    ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        ldd     1,x             ; Read X+1 into D.
        subd    ,u              ; Subtract U from D.
        beq     rub_done        ; Take rub_done when the preceding result was zero.
        sta     GATE_COPY_COUNT ; STA sets N from the signed high byte
        bpl     rub_absolute    ; Take rub_absolute when the preceding result was nonnegative.
        coma                    ; Complement A for the signed or mask calculation.
        comb                    ; Complement B for the signed or mask calculation.
        addd    #1              ; Add 1 to D.
; Only stationary, one- or two-byte horizontal, and two- or four-row vertical cases can reuse a prior capture.
rub_absolute
        cmpd    #2              ; Compare D with 2; keep D intact.
        bls     rub_horizontal  ; Take rub_horizontal if the unsigned value is at most 2.
        cmpd    #320            ; Compare D with 320; keep D intact.
        lbeq    rub_vertical    ; Take rub_vertical when D equals 320.
        cmpd    #640            ; Compare D with 640; keep D intact.
        lbeq    rub_vertical    ; Take rub_vertical when D equals 640.

; Discard both rotations before replacing the complete compact save-under.
rub_full
        bsr    roam_ring_slot   ; Call roam_ring_slot to find the packed row and column phase byte for this enemy.
        clr     ,u              ; Set both ring phases to zero for a full linear recapture.
        pshs    x               ; Save X on the system stack across the next operation.
        ldx     1,x             ; Read enemy record framebuffer origin into X.
        bsr    roam_bg_address  ; Call roam_bg_address to locate this enemy's compact save-under buffer for the selected owner.
        lbsr    roam_copy_fb_to_bg  ; Call roam_copy_fb_to_bg to initialize a full 16-row capture of the current roaming rectangle.
        puls    x               ; Recover X from the system stack.
rub_done
        rts                     ; Return after completing the bounded transfer.
; B = absolute horizontal byte count, 1 or 2; sign remains in GATE_COPY_COUNT.
; Rotate the column phase and replace just the exposed columns. Split the scan at the physical row wrap if needed.
rub_horizontal
        stb     ENEMY_ROW       ; Store B in copy count or capture mode scratch for enemy background operations.
        pshs    x               ; Save X on the system stack across the next operation.
        bsr     roam_ring_slot  ; Call roam_ring_slot to find the packed row and column phase byte for this enemy.
        lda     ,u              ; Read U into A.
        sta     RING_PHASE      ; Store A in RING_PHASE.
        anda    #7              ; Keep the bits of A selected by 7.
        tst     GATE_COPY_COUNT  ; Test GATE_COPY_COUNT without modifying it.
        bmi     rub_shift_left  ; Take rub_shift_left when GATE_COPY_COUNT is negative.
        sta     GATE_COPY_COUNT ; exposed physical column starts at old phase
        adda    ENEMY_ROW       ; Add copy count or capture mode scratch for enemy background operations to A.
        ldb     #8              ; Load 8 into B.
        subb    ENEMY_ROW       ; Subtract copy count or capture mode scratch for enemy background operations from B.
        stb     RING_ROW        ; exposed framebuffer column: 7 or 6
        bra     rub_store_column  ; Continue at rub_store_column with the current register state.
rub_shift_left
        suba    ENEMY_ROW       ; Subtract copy count or capture mode scratch for enemy background operations from A.
        anda    #7              ; Keep the bits of A selected by 7.
        sta     GATE_COPY_COUNT  ; Store A in GATE_COPY_COUNT.
        clr     RING_ROW        ; Clear RING_ROW and update the result flags.
rub_store_column
        ; Replace only the low three bits; retain the original row nibble.
        eora    RING_PHASE      ; Use XOR with the old packed phase to isolate or rejoin changed column bits.
        anda    #7              ; Keep the bits of A selected by 7.
        eora    RING_PHASE      ; Use XOR with the old packed phase to isolate or rejoin changed column bits.
        sta     ,u              ; Write a byte from A to U.
        ldx     1,x             ; Read enemy record framebuffer origin into X.
        ldb     RING_ROW        ; Read RING_ROW into B.
        leax    b,x             ; Set X to X plus b for the next address.
        lbsr    roam_bg_address  ; Call roam_bg_address to locate this enemy's compact save-under buffer for the selected owner.
        ldb     GATE_COPY_COUNT  ; Read GATE_COPY_COUNT into B.
        leau    b,u             ; Set U to U plus b for the next address.
        lda     RING_PHASE      ; Read RING_PHASE into A.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        sta     RING_ROW        ; Store A in RING_ROW.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        leau    a,u             ; Set U to U plus a for the next address.
        tfr     u,y             ; Copy U into Y for the next calculation.
        leay    1,y             ; Set Y to Y plus 1 for the next address.
        cmpb    #7              ; Compare B with 7; keep B intact.
        bne     rub_second_column  ; Take rub_second_column when B differs from 7.
        leay    -8,y           ; second byte wraps within its physical row
rub_second_column
        dec     ENEMY_ROW      ; extra-byte flag: zero or one
        ldb     #16             ; Load 16 into B.
        subb    RING_ROW        ; Subtract RING_ROW from B.
        bsr     rub_columns     ; Call rub_columns to copy exposed horizontal bytes across a bounded row run.
        ldb     RING_ROW        ; Read RING_ROW into B.
        beq     rub_column_done  ; Take rub_column_done when the preceding result was zero.
        leau    -128,u          ; Wrap U to the first physical ring row.
        leay    -128,y          ; Wrap Y to the first physical ring row.
        bsr     rub_columns     ; Call rub_columns to copy exposed horizontal bytes across a bounded row run.
rub_column_done
        puls    x               ; Recover X from the system stack.
        rts                     ; Return after completing the bounded transfer.
; DOC-002 source-contract mirror contract rub_columns profile=copy: Copy a bounded row run of one or two exposed background columns.
; X source, U first column, Y second column, B row count, ENEMY_ROW extra-byte flag.
; === Subroutine ===
; Name: rub_columns
; Type: Subroutine
; Category: copy
; Summary: Copy exposed horizontal bytes across a bounded row run.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X source, U first column, Y second column, B nonzero row count
; Returns: X, U and Y advance through the run as used
; Clobbers: D, X, Y, U, CC
; Reads: Framebuffer rows, ENEMY_ROW extra-byte flag
; Writes: Selected compact ring columns
; Side effects: None
; Invariants: Each row contributes one or two bytes as selected by ENEMY_ROW.
; Other entry points: None
; === End ===
rub_columns
        tst     ENEMY_ROW       ; Test copy count or capture mode scratch for enemy background operations without modifying it.
        beq     rub_column_single  ; Take rub_column_single when copy count or capture mode scratch for enemy background operations is zero.
rub_column_pair
        lda     ,x              ; Read X in the framebuffer row into A.
        sta     ,u              ; Write a byte from A to U in the compact ring row.
        lda     1,x             ; Read X+1 in the framebuffer row into A.
        sta     ,y              ; Write a byte from A to Y in the compact ring row.
        leax    160,x           ; Advance X to the next 160-byte framebuffer row.
        leau    8,u             ; Advance U by one compact eight-byte row.
        leay    8,y             ; Advance Y by one compact eight-byte row.
        decb                    ; Decrement B and update the result flags.
        bne     rub_column_pair  ; Repeat at rub_column_pair while the decremented count is nonzero.
        rts                     ; Return after completing the bounded transfer.
rub_column_single
        lda     ,x              ; Read X in the framebuffer row into A.
        sta     ,u              ; Write a byte from A to U in the compact ring row.
        leax    160,x           ; Advance X to the next 160-byte framebuffer row.
        leau    8,u             ; Advance U by one compact eight-byte row.
        decb                    ; Decrement B and update the result flags.
        bne     rub_column_single  ; Repeat at rub_column_single while the decremented count is nonzero.
        rts                     ; Return after completing the bounded transfer.

; A = 1 or 2 from absolute delta 320 or 640; two or four framebuffer rows.
; Rotate the row phase and capture only the new scanlines. Keep the column rotation within each physical row.
rub_vertical
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        sta     GATE_COPY_ROWS  ; Store A in remaining scanlines in the current restore or copy run.
        pshs    x               ; Save X on the system stack across the next operation.
        lbsr    roam_ring_slot  ; Call roam_ring_slot to find the packed row and column phase byte for this enemy.
        lda     ,u              ; Read U into A.
        tfr     a,b             ; Copy A into B for the next calculation.
        andb    #7              ; Keep the bits of B selected by 7.
        stb     RING_PHASE      ; Store B in RING_PHASE.
        ldb     GATE_COPY_ROWS  ; Read remaining scanlines in the current restore or copy run into B.
        lslb                    ; Shift B one bit left, shifting the outgoing bit into C.
        lslb                    ; Shift B one bit left, shifting the outgoing bit into C.
        lslb                    ; Shift B one bit left, shifting the outgoing bit into C.
        lslb                    ; Shift B one bit left, shifting the outgoing bit into C.
        stb     ENEMY_ROW      ; row advance encoded in the phase's high nibble
        tst     GATE_COPY_COUNT  ; Test GATE_COPY_COUNT without modifying it.
        bmi     rub_shift_up    ; Take rub_shift_up when GATE_COPY_COUNT is negative.
        sta     RING_ROW       ; down overwrites original leading physical rows
        adda    ENEMY_ROW       ; Add copy count or capture mode scratch for enemy background operations to A.
        sta     ,u              ; Write a byte from A to U.
        lda     #16             ; Load 16 into A.
        suba    GATE_COPY_ROWS  ; Subtract remaining scanlines in the current restore or copy run from A.
        ldb     #160            ; Set B to the native framebuffer stride in bytes.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        addd    1,x             ; Add enemy record framebuffer origin to D.
        tfr     d,x             ; Copy D into X for the next calculation.
        bra     rub_vertical_fb  ; Continue at rub_vertical_fb with the current register state.
rub_shift_up
        suba    ENEMY_ROW       ; Subtract copy count or capture mode scratch for enemy background operations from A.
        sta     RING_ROW       ; up overwrites new leading physical rows
        sta     ,u              ; Write a byte from A to U.
        ldx     1,x             ; Read enemy record framebuffer origin into X.
rub_vertical_fb
        lbsr    roam_bg_address  ; Call roam_bg_address to locate this enemy's compact save-under buffer for the selected owner.
        stu     RING_BASE       ; Store U in RING_BASE.
rub_row_loop
        ldu     RING_BASE       ; Read RING_BASE into U.
        lda     RING_ROW        ; Read RING_ROW into A.
        anda    #$F0            ; Keep the bits of A selected by high-nibble mask or limit.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        leau    a,u             ; Set U to U plus a for the next address.
        bsr     roam_capture_ring_row  ; Call roam_capture_ring_row to copy one native framebuffer row into a rotated compact row.
        leax    152,x           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        lda     RING_ROW        ; Read RING_ROW into A.
        adda    #$10            ; Add $10 to A.
        sta     RING_ROW        ; Store A in RING_ROW.
        dec     GATE_COPY_ROWS  ; Decrement remaining scanlines in the current restore or copy run and update the result flags.
        bne     rub_row_loop    ; Repeat at rub_row_loop while the decremented count is nonzero.
        puls    x               ; Recover X from the system stack.
        rts                     ; Return after completing the bounded transfer.

; Capture one logical framebuffer row into a column-rotated physical row.
; === Subroutine ===
; Name: roam_capture_ring_row
; Type: Subroutine
; Category: copy
; Summary: Copy one native framebuffer row into a rotated compact row.
; Deep dive: framebuffer-publication
; Arguments: X source; U physical destination row; RING_PHASE gives column phase
; Returns: One row captured
; Clobbers: D, X, Y, U, CC
; Reads: Eight source bytes and RING_PHASE
; Writes: Eight destination bytes
; Side effects: None
; Invariants: Writes wrap within the same physical ring row.
; Other entry points: None
; === End ===
roam_capture_ring_row
        ldb     RING_PHASE      ; Read RING_PHASE into B.
        bne     rcrr_rotated    ; Take rcrr_rotated when the preceding result was nonzero.
        ; The dominant phase-zero row is contiguous in both source and ring.
        ; Pull four bytes per instruction and leave X at the next FB byte.
        exg     x,u             ; Exchange X and U to match the copy loop pointer convention.
        pulu    d,y             ; Read the next four source bytes into D, Y; advance U.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        sty     ,x++            ; Write a word from Y to X, advancing X by 2.
        pulu    d,y             ; Read the next four source bytes into D, Y; advance U.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        sty     ,x++            ; Write a word from Y to X, advancing X by 2.
        tfr     u,x             ; Copy U into X for the next calculation.
        rts                     ; Return to the caller.
rcrr_rotated
        ; B is 1..7. Copy [phase,8), then [0,phase), without per-byte wrap.
        ; Caller recomputes U for each physical row; only X progress is retained.
        leau    b,u             ; Set U to U plus b for the next address.
        negb                    ; Negate the physical column phase to prepare the first-run length.
        addb    #8              ; Add 8 to B.
rcrr_byte
        lda     ,x+             ; Read X in the framebuffer row, advancing X by 1 into A.
        sta     ,u+             ; Write a byte from A to U in the compact ring row, advancing U by 1.
        decb                    ; Decrement B and update the result flags.
        bne     rcrr_byte       ; Repeat at rcrr_byte while the decremented count is nonzero.
        leau    -8,u            ; Set U to U plus -8 for the next address.
        ldb     RING_PHASE      ; Read RING_PHASE into B.
rcrr_wrap_byte
        lda     ,x+             ; Read X in the framebuffer row, advancing X by 1 into A.
        sta     ,u+             ; Write a byte from A to U in the compact ring row, advancing U by 1.
        decb                    ; Decrement B and update the result flags.
        bne     rcrr_wrap_byte  ; Repeat at rcrr_wrap_byte while the decremented count is nonzero.
        rts                     ; Return to the caller.
        endc

        ifeq    PERSISTENT_FB
; === Subroutine ===
; Name: roam_set_prepare_union
; Type: Subroutine
; Category: copy
; Summary: Bound the old legacy roaming footprint plus the next anticipated step.
; Deep dive: framebuffer-publication
; Arguments: X enemy record, ENEMY_MOVE indicates shared movement
; Returns: Rectangle address, byte width and row count set
; Clobbers: D, CC
; Reads: Enemy framebuffer origin, direction and movement intent
; Writes: GATE_RECT_FB, GATE_RECT_WIDTH, GATE_RECT_ROWS
; Side effects: None
; Invariants: The rectangle extends only along the step axis.
; Other entry points: None
; === End ===
roam_set_prepare_union
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
        lda     #8              ; Set the eight-byte native sprite width.
        sta     GATE_RECT_WIDTH  ; Store A in copy rectangle width in framebuffer bytes.
        lda     #16             ; Load 16 into A.
        sta     GATE_RECT_ROWS  ; Store A in copy rectangle height in scanlines.
        tst     ENEMY_MOVE      ; Test accumulated enemy movement and nest intent bits for this tick without modifying it.
        beq     rspu_done       ; Take rspu_done when accumulated enemy movement and nest intent bits for this tick is zero.
        lda     7,x             ; Read enemy record direction byte into A.
        beq     rspu_north      ; Take rspu_north when the preceding result was zero.
        cmpa    #1              ; Compare A with 1; keep A intact.
        beq     rspu_east       ; Take rspu_east when A equals 1.
        cmpa    #2              ; Compare A with 2; keep A intact.
        beq     rspu_south      ; Take rspu_south when A equals 2.
        ldd     GATE_RECT_FB    ; Read GATE_RECT_FB into D.
        subd    #1              ; Subtract 1 from D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
rspu_east
        inc     GATE_RECT_WIDTH  ; Increment copy rectangle width in framebuffer bytes and update the result flags.
        rts                     ; Return to the caller.
rspu_north
        ldd     GATE_RECT_FB    ; Read GATE_RECT_FB into D.
        subd    #320            ; Subtract 320 from D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
rspu_south
        lda     #18             ; Load 18 into A.
        sta     GATE_RECT_ROWS  ; Store A in copy rectangle height in scanlines.
rspu_done
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: roam_set_final_union
; Type: Subroutine
; Category: copy
; Summary: Build the legacy copy-back rectangle covering the old and new footprints.
; Deep dive: framebuffer-publication
; Arguments: X points to enemy record; ENEMY_WORK selects old slot
; Returns: GATE_RECT_FB, GATE_RECT_WIDTH, GATE_RECT_ROWS set
; Clobbers: D, U, CC
; Reads: Current and previous framebuffer origins
; Writes: Gate rectangle scratch
; Side effects: None
; Invariants: Recognized steps are one byte horizontally or two scanlines vertically.
; Other entry points: None
; === End ===
roam_set_final_union
        lbsr    roam_old_slot   ; Call roam_old_slot to resolve the saved framebuffer pointer slot for this enemy.
        ldd     ,u              ; Read U into D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
        lda     #8              ; Set the eight-byte native sprite width.
        sta     GATE_RECT_WIDTH  ; Store A in copy rectangle width in framebuffer bytes.
        lda     #16             ; Load 16 into A.
        sta     GATE_RECT_ROWS  ; Store A in copy rectangle height in scanlines.
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        subd    ,u              ; Subtract U from D.
        beq     rsfu_done       ; Take rsfu_done when the preceding result was zero.
        cmpd    #1              ; Compare D with 1; keep D intact.
        beq     rsfu_horizontal  ; Take rsfu_horizontal when D equals 1.
        cmpd    #-1             ; Compare D with -1; keep D intact.
        beq     rsfu_west       ; Take rsfu_west when D equals -1.
        cmpd    #320            ; Compare D with 320; keep D intact.
        beq     rsfu_vertical   ; Take rsfu_vertical when D equals 320.
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
rsfu_vertical
        lda     #18             ; Load 18 into A.
        sta     GATE_RECT_ROWS  ; Store A in copy rectangle height in scanlines.
        rts                     ; Return to the caller.
rsfu_west
        ldd     1,x             ; Read enemy record framebuffer origin into D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
rsfu_horizontal
        inc     GATE_RECT_WIDTH  ; Increment copy rectangle width in framebuffer bytes and update the result flags.
rsfu_done
        rts                     ; Return to the caller.
        endc

; === Subroutine ===
; Name: roam_copy_bg_to_fb
; Type: Subroutine
; Category: copy
; Summary: Restore a 16-row roaming footprint from compact save-under.
; Deep dive: framebuffer-publication
; Arguments: U is save-under base; X is mapped framebuffer destination
; Returns: Framebuffer footprint restored
; Clobbers: D, X, Y, U, CC
; Reads: Compact save-under and, in persistent mode, owner ring phase
; Writes: Framebuffer pixels, ring dispatch and row scratch
; Side effects: None
; Invariants: Persistent mode unwraps row and column phases. Legacy rows are linear.
; Other entry points: rcbtf_phase0_rows - Persistent row copier. X is the live destination, U the compact source, and GATE_COPY_ROWS the positive count. Column phase is 0.
;   rcbtf_phase1_rows - Persistent row copier. X is the live destination, U the compact source, and GATE_COPY_ROWS the positive count. Column phase is 1.
;   rcbtf_phase2_rows - Persistent row copier. X is the live destination, U the compact source, and GATE_COPY_ROWS the positive count. Column phase is 2.
;   rcbtf_phase3_rows - Persistent row copier. X is the live destination, U the compact source, and GATE_COPY_ROWS the positive count. Column phase is 3.
;   rcbtf_phase4_rows - Persistent row copier. X is the live destination, U the compact source, and GATE_COPY_ROWS the positive count. Column phase is 4.
;   rcbtf_phase5_rows - Persistent row copier. X is the live destination, U the compact source, and GATE_COPY_ROWS the positive count. Column phase is 5.
;   rcbtf_phase6_rows - Persistent row copier. X is the live destination, U the compact source, and GATE_COPY_ROWS the positive count. Column phase is 6.
;   rcbtf_phase7_rows - Persistent row copier. X is the live destination, U the compact source, and GATE_COPY_ROWS the positive count. Column phase is 7.
; === End ===
roam_copy_bg_to_fb
        ifne    PERSISTENT_FB
        stu     RING_BASE       ; Store U in RING_BASE.
        lbsr    roam_ring_slot  ; Call roam_ring_slot to find the packed row and column phase byte for this enemy.
        lda     ,u              ; Read U into A.
        sta     RING_PHASE      ; Store A in RING_PHASE.
        bita    #$F0            ; Test A against high-nibble mask or limit without storing the AND result.
        lbne    rcbtf_ring_setup  ; Branch if the high nibble reports a rotated starting row (Z clear).
        ldb     #16             ; Load 16 into B.
        stb     GATE_COPY_ROWS  ; Store B in remaining scanlines in the current restore or copy run.
        anda    #7              ; Keep the bits of A selected by 7.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        ldu     RING_BASE       ; Read RING_BASE into U.
        ldy     #rcbtf_fast_table  ; Point Y to eight row-copy entry addresses indexed by column rotation times two.
        ldy     a,y             ; Read Y+A into Y.
        sty     RING_BASE       ; row loop dispatch, also used by wrapped rows
        jmp     ,y              ; Dispatch through Y.

; One dispatch per ring restore chooses the column copier. The row count bounds either the full restore or one run of a wrapped ring.
; === Table ===
; Name: rcbtf_fast_table
; Type: Table
; Category: lookup
; Summary: Eight row-copy entry addresses indexed by column rotation times two.
; Deep dive: framebuffer-publication
; Reads: roam_copy_bg_to_fb
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
rcbtf_fast_table
        fdb     rcbtf_phase0_rows,rcbtf_phase1_rows  ; Emit logical row-copier addresses as big-endian words.
        fdb     rcbtf_phase2_rows,rcbtf_phase3_rows  ; Emit logical row-copier addresses as big-endian words.
        fdb     rcbtf_phase4_rows,rcbtf_phase5_rows  ; Emit logical row-copier addresses as big-endian words.
        fdb     rcbtf_phase6_rows,rcbtf_phase7_rows  ; Emit logical row-copier addresses as big-endian words.

; The unrotated row can move in register pairs. Other phases copy pairs in logical column order and wrap inside eight bytes.
rcbtf_phase0
rcbtf_phase0_rows
rcbtf_phase0_row
        pulu    d,y             ; Read the next four source bytes into D, Y; advance U.
        std     ,x              ; Write a word from D to X in the framebuffer row.
        sty     2,x             ; Write a word from Y to X+2 in the framebuffer row.
        pulu    d,y             ; Read the next four source bytes into D, Y; advance U.
        std     4,x             ; Write a word from D to X+4 in the framebuffer row.
        sty     6,x             ; Write a word from Y to X+6 in the framebuffer row.
        leax    160,x           ; Advance X to the next 160-byte framebuffer row.
        dec     GATE_COPY_ROWS  ; Decrement remaining scanlines in the current restore or copy run and update the result flags.
        bne     rcbtf_phase0_row  ; Repeat at rcbtf_phase0_row while the decremented count is nonzero.
        rts                     ; Return after completing the bounded transfer.

rcbtf_phase1
rcbtf_phase1_rows
rcbtf_phase1_row
        ldd     1,u             ; Read U+1 in the compact ring row into D.
        std     ,x              ; Write a word from D to X in the framebuffer row.
        ldd     3,u             ; Read U+3 in the compact ring row into D.
        std     2,x             ; Write a word from D to X+2 in the framebuffer row.
        ldd     5,u             ; Read U+5 in the compact ring row into D.
        std     4,x             ; Write a word from D to X+4 in the framebuffer row.
        lda     7,u             ; Read U+7 in the compact ring row into A.
        ldb     ,u              ; Read U in the compact ring row into B.
        std     6,x             ; Write a word from D to X+6 in the framebuffer row.
        bra     rcbtf_row_finish  ; Continue at rcbtf_row_finish with the current register state.

rcbtf_phase2
rcbtf_phase2_rows
rcbtf_phase2_row
        ldd     2,u             ; Read U+2 in the compact ring row into D.
        std     ,x              ; Write a word from D to X in the framebuffer row.
        ldd     4,u             ; Read U+4 in the compact ring row into D.
        std     2,x             ; Write a word from D to X+2 in the framebuffer row.
        ldd     6,u             ; Read U+6 in the compact ring row into D.
        std     4,x             ; Write a word from D to X+4 in the framebuffer row.
        ldd     ,u              ; Read U in the compact ring row into D.
        std     6,x             ; Write a word from D to X+6 in the framebuffer row.
        bra     rcbtf_row_finish  ; Continue at rcbtf_row_finish with the current register state.

rcbtf_phase3
rcbtf_phase3_rows
rcbtf_phase3_row
        ldd     3,u             ; Read U+3 in the compact ring row into D.
        std     ,x              ; Write a word from D to X in the framebuffer row.
        ldd     5,u             ; Read U+5 in the compact ring row into D.
        std     2,x             ; Write a word from D to X+2 in the framebuffer row.
        lda     7,u             ; Read U+7 in the compact ring row into A.
        ldb     ,u              ; Read U in the compact ring row into B.
        std     4,x             ; Write a word from D to X+4 in the framebuffer row.
        ldd     1,u             ; Read U+1 in the compact ring row into D.
        std     6,x             ; Write a word from D to X+6 in the framebuffer row.
        bra     rcbtf_row_finish  ; Continue at rcbtf_row_finish with the current register state.

rcbtf_phase5
rcbtf_phase5_rows
rcbtf_phase5_row
        ldd     5,u             ; Read U+5 in the compact ring row into D.
        std     ,x              ; Write a word from D to X in the framebuffer row.
        lda     7,u             ; Read U+7 in the compact ring row into A.
        ldb     ,u              ; Read U in the compact ring row into B.
        std     2,x             ; Write a word from D to X+2 in the framebuffer row.
        ldd     1,u             ; Read U+1 in the compact ring row into D.
        std     4,x             ; Write a word from D to X+4 in the framebuffer row.
        ldd     3,u             ; Read U+3 in the compact ring row into D.
        std     6,x             ; Write a word from D to X+6 in the framebuffer row.
        bra     rcbtf_row_finish  ; Continue at rcbtf_row_finish with the current register state.

rcbtf_phase6
rcbtf_phase6_rows
rcbtf_phase6_row
        ldd     6,u             ; Read U+6 in the compact ring row into D.
        std     ,x              ; Write a word from D to X in the framebuffer row.
        ldd     ,u              ; Read U in the compact ring row into D.
        std     2,x             ; Write a word from D to X+2 in the framebuffer row.
        ldd     2,u             ; Read U+2 in the compact ring row into D.
        std     4,x             ; Write a word from D to X+4 in the framebuffer row.
        ldd     4,u             ; Read U+4 in the compact ring row into D.
        std     6,x             ; Write a word from D to X+6 in the framebuffer row.
        bra     rcbtf_row_finish  ; Continue at rcbtf_row_finish with the current register state.

rcbtf_phase7
rcbtf_phase7_rows
rcbtf_phase7_row
        lda     7,u             ; Read U+7 in the compact ring row into A.
        ldb     ,u              ; Read U in the compact ring row into B.
        std     ,x              ; Write a word from D to X in the framebuffer row.
        ldd     1,u             ; Read U+1 in the compact ring row into D.
        std     2,x             ; Write a word from D to X+2 in the framebuffer row.
        ldd     3,u             ; Read U+3 in the compact ring row into D.
        std     4,x             ; Write a word from D to X+4 in the framebuffer row.
        ldd     5,u             ; Read U+5 in the compact ring row into D.
        std     6,x             ; Write a word from D to X+6 in the framebuffer row.
rcbtf_row_finish
        leau    8,u             ; Advance U by one compact eight-byte row.
rcbtf_row_advanced
        leax    160,x           ; Advance X to the next 160-byte framebuffer row.
        dec     GATE_COPY_ROWS  ; Decrement remaining scanlines in the current restore or copy run and update the result flags.
        beq     rcbtf_rows_done  ; Take rcbtf_rows_done when the preceding result was zero.
        jmp     [RING_BASE]     ; Dispatch through selected physical-phase row copier.
rcbtf_phase4
rcbtf_phase4_rows
rcbtf_phase4_row
        ldd     4,u             ; Read U+4 in the compact ring row into D.
        std     ,x              ; Write a word from D to X in the framebuffer row.
        ldd     6,u             ; Read U+6 in the compact ring row into D.
        std     2,x             ; Write a word from D to X+2 in the framebuffer row.
        ldd     ,u              ; Read U in the compact ring row into D.
        std     4,x             ; Write a word from D to X+4 in the framebuffer row.
        ldd     2,u             ; Read U+2 in the compact ring row into D.
        std     6,x             ; Write a word from D to X+6 in the framebuffer row.
        leau    8,u             ; Advance U by one compact eight-byte row.
        leax    160,x           ; Advance X to the next 160-byte framebuffer row.
        dec     GATE_COPY_ROWS  ; Decrement remaining scanlines in the current restore or copy run and update the result flags.
        bne     rcbtf_phase4_row  ; Repeat at rcbtf_phase4_row while the decremented count is nonzero.
        ; Fall through to the existing shared return.

rcbtf_rows_done
        rts                     ; Return after completing the bounded transfer.

; A row rotation splits the restore at the end of the compact buffer. The same column copier handles both runs.
rcbtf_ring_setup
        lda     RING_PHASE      ; Read RING_PHASE into A.
        anda    #$F0            ; Keep the bits of A selected by high-nibble mask or limit.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        sta     RING_ROW        ; first physical row
        ldb     #8              ; Load 8 into B.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        addd    RING_BASE       ; Add RING_BASE to D.
        tfr     d,u             ; Copy D into U for the next calculation.
        lda     RING_PHASE      ; Read RING_PHASE into A.
        anda    #7              ; Keep the bits of A selected by 7.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        ldy     #rcbtf_fast_table  ; Point Y to eight row-copy entry addresses indexed by column rotation times two.
        ldy     a,y             ; Read Y+A into Y.
        sty     RING_BASE       ; selected column-phase row copier
        ldb     #16             ; Load 16 into B.
        subb    RING_ROW        ; Subtract RING_ROW from B.
        stb     GATE_COPY_ROWS  ; Store B in remaining scanlines in the current restore or copy run.
        jsr     [RING_BASE]     ; Call selected physical-phase row copier using its shared entry.
        lda     RING_ROW        ; Read RING_ROW into A.
        leau    -128,u          ; Wrap U to the first physical ring row.
        sta     GATE_COPY_ROWS  ; Store A in remaining scanlines in the current restore or copy run.
        jsr     [RING_BASE]     ; Call selected physical-phase row copier using its shared entry.
rcbtf_ring_done
        rts                     ; Return after completing the bounded transfer.
        else
        ldy     #16             ; Use Y to count 16 iterations.
rcbtf_row
        ldd     ,u++            ; Read U, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        ldd     ,u++            ; Read U, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        ldd     ,u++            ; Read U, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        ldd     ,u++            ; Read U, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        leax    152,x           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     rcbtf_row       ; Repeat while Y still counts work.
        rts                     ; Return after completing the bounded transfer.
        endc

; === Subroutine ===
; Name: roam_copy_fb_to_bg
; Type: Subroutine
; Category: copy
; Summary: Initialize a full 16-row capture of the current roaming rectangle.
; Deep dive: framebuffer-publication
; Arguments: X is framebuffer source; U is compact destination
; Returns: X and U advance through compact destination and source respectively
; Clobbers: D, X, Y, U, CC
; Reads: 16 clean framebuffer rows
; Writes: 128 save-under bytes and ENEMY_ROW
; Side effects: None
; Invariants: Falls through to copy_fb_rows after exchanging pointers.
; Other entry points: None
; === End ===
roam_copy_fb_to_bg
        ; Full fallback uses four-byte transfers, like save_player.
        exg     x,u             ; Exchange X and U to match the copy loop pointer convention.
        lda     #16             ; Load 16 into A.
        sta     ENEMY_ROW       ; Store A in copy count or capture mode scratch for enemy background operations.
; Inputs: U=strided framebuffer source; X=contiguous background destination;
; ENEMY_ROW=nonzero row count. Clobbers D,Y,CC; advances U by 160 and X by 8
; per row. Both roam_copy_fb_to_bg and capture_zone_bg initialize this contract.
; === Subroutine ===
; Name: copy_fb_rows
; Type: Subroutine
; Category: copy
; Summary: Copy eight bytes per row from a strided framebuffer to packed storage.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: U source, X destination, ENEMY_ROW positive row count
; Returns: U advances 160 bytes and X advances eight bytes per row
; Clobbers: D, X, Y, U, CC
; Reads: Framebuffer rows and ENEMY_ROW
; Writes: Packed destination and ENEMY_ROW
; Side effects: None
; Invariants: A nonzero initialized count bounds the copy.
; Other entry points: None
; === End ===
copy_fb_rows
rcftb_row
        pulu    d,y             ; Read the next four source bytes into D, Y; advance U.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        sty     ,x++            ; Write a word from Y to X, advancing X by 2.
        pulu    d,y             ; Read the next four source bytes into D, Y; advance U.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        sty     ,x++            ; Write a word from Y to X, advancing X by 2.
        leau    152,u           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        dec     ENEMY_ROW       ; Decrement copy count or capture mode scratch for enemy background operations and update the result flags.
        bne     rcftb_row       ; Repeat at rcftb_row while the decremented count is nonzero.
        rts                     ; Return after completing the bounded transfer.


; === Subroutine ===
; Name: draw_enemy_fb
; Type: Subroutine
; Category: render
; Summary: Select the enemy frame and decode it into the mapped framebuffer.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: B direction; X destination; ENEMY_WORK selects slot
; Returns: Enemy pixels merged into destination
; Clobbers: D, X, Y, U, CC
; Reads: Enemy frame selector, index, sparse stream and destination pixels
; Writes: Mapped framebuffer pixels, selector scratch and PAR5
; Side effects: None
; Invariants: Decoder restores PAR5 to page $34.
; Other entry points: None
; === End ===
draw_enemy_fb
        lbsr    enemy_frame_number  ; Call enemy_frame_number to combine enemy type, direction and animation into a sparse frame ordinal.
        lbsr    sparse_enemy_stream  ; Call sparse_enemy_stream to resolve and map the indexed enemy sparse stream.
        lbsr    sparse_blit_fb  ; Call sparse_blit_fb to decode opaque runs and masked pixel pairs directly into a framebuffer.
        rts                     ; Return to the caller.

; Build the complete 16-by-32 nest layer in compact RAM, then publish only
; final pixels to the visible framebuffer. Intermediate restores are never
; visible, including when every active record overlaps.
; === Subroutine ===
; Name: compose_enemy_zone
; Type: Subroutine
; Category: render
; Summary: Rebuild the full nest rectangle from clean underlay and current occupants.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Mapped destination, clean ENEMY_ZONE_BG and current enemy state
; Returns: Completed nest pixels copied to the mapped display surface
; Clobbers: D, X, Y, U, CC
; Reads: Clean nest base, live enemy/vegetable state and optional entity overlay
; Writes: Nest stage, mapped nest pixels and rendering scratch
; Side effects: None
; Invariants: The complete staged layer is copied after overlays have been composed.
; Other entry points: cez_commit_row - X is packed source, U is mapped destination and Y is the nonzero row count.
; === End ===
compose_enemy_zone
        ldx     #ENEMY_ZONE_BG  ; Point X to clean compact nest underlay with 32 rows of eight bytes each.
        ldu     #ENEMY_ZONE_STAGE  ; Point U to compact 32-row nest staging surface over the shared actor workspace.
        ldy     #128            ; Use Y to count 128 iterations.
cez_copy_bg
        lbsr    bnc_copy        ; Call bnc_copy to copy the requested count of contiguous native words.

        ; Static collectibles are a structural layer between the clean base
        ; and all nest actors. The resident mask/LUT routine performs the two
        ; stage-valid clipped intersections without touching the framebuffer.
        lda     ENEMY_RENDER_FLAGS  ; Read ENEMY_RENDER_FLAGS into A.
        ora     #ERF_ZONE_ENTITY  ; Set the indicated bits of A from erf zone entity.
        sta     ENEMY_RENDER_FLAGS  ; Store A in ENEMY_RENDER_FLAGS.
        jsr     draw_entities   ; Paint entities from the current semantic records.

        ; Active actors first.
        ldu     #ENEMY_TABLE    ; Point U to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
cez_active_loop
        tst     ,u              ; Test U without modifying it.
        beq     cez_active_next  ; Take cez_active_next when U is zero.
        tst     6,u             ; Test U+6 without modifying it.
        bne     cez_active_next  ; Take cez_active_next when U+6 is nonzero.
        lda     5,u             ; Read U+5 into A.
        suba    #11             ; Subtract 11 from A.
        cmpa    #1              ; Compare A with 1; keep A intact.
        bhi     cez_active_next  ; Take cez_active_next if the unsigned value exceeds 1.
        inca                    ; Increment A and update the result flags.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        suba    3,u             ; Subtract U+3 from A.
        ldb     #16             ; Load 16 into B.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        addd    #ENEMY_ZONE_STAGE  ; Add compact 32-row nest staging surface over the shared actor workspace to D.
        tfr     d,x             ; Copy D into X for the next calculation.
        ldb     7,u             ; Read U+7 into B.
        pshs    u               ; Save U on the system stack across the next operation.
        lbsr    draw_enemy_stage  ; Call draw_enemy_stage to select the enemy frame and decode it into the compact actor stage.
        puls    u               ; Recover U from the system stack.
cez_active_next
        leau    RECORD_SIZE,u   ; Set U to U plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     cez_active_loop  ; Repeat at cez_active_loop while the decremented count is nonzero.

        ; The vegetable replaces the dormant actor. Keep the nest empty after
        ; collection while all four enemies remain active.
        lda     VEG_STATE       ; Read VEG_STATE into A.
        cmpa    #1              ; Compare A with 1; keep A intact.
        beq     cez_vegetable   ; Take cez_vegetable when A equals 1.
        cmpa    #2              ; Compare A with 2; keep A intact.
        bne     cez_dormant     ; Take cez_dormant when A differs from 2.
        lda     ENEMY_ACTIVE    ; Read count of live enemy records, bounded by four into A.
        cmpa    #4              ; Compare A with 4; keep A intact.
        beq     cez_commit      ; Take cez_commit when A equals 4.
cez_dormant
        ldx     #ENEMY_ZONE_STAGE+128  ; Point X to ENEMY_ZONE_STAGE+128.
        ldb     #0              ; Load 0 into B.
        lbsr    draw_enemy_stage  ; Call draw_enemy_stage to select the enemy frame and decode it into the compact actor stage.
        bra     cez_commit      ; Continue at cez_commit with the current register state.
cez_vegetable
        ldx     #ENEMY_ZONE_STAGE+128  ; Point X to ENEMY_ZONE_STAGE+128.
        lbsr    draw_vegetable_stage  ; Call draw_vegetable_stage to select the stage vegetable and blend it onto the actor stage.
cez_commit
        ldx     #ENEMY_ZONE_STAGE  ; Point X to compact 32-row nest staging surface over the shared actor workspace.
        ldu     #ENEMY_ZONE_FB  ; Point U to top-left framebuffer byte of the full nest rectangle.
        ldy     #ENEMY_ZONE_ROWS  ; Point Y to enemy zone rows.
; Commit eight bytes per scanline. This row loop is shared by complete nest and cached lower-patch publication.
cez_commit_row
        lbsr    copy_native_row  ; Call copy_native_row to copy one eight-byte row of native packed pixels.
        leau    152,u           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     cez_commit_row  ; Repeat while Y still counts work.
        rts                     ; Return to the caller.

; Animation-only nest damage may update the dormant rectangle directly in
; hidden BACK. Structural changes and nest-owned active overlap retain the
; complete 16-by-32 compositor above.
; === Subroutine ===
; Name: compose_enemy_animation
; Type: Subroutine
; Category: render
; Summary: Refresh only the cached dormant nest rectangle for the current animation phase.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Mapped BACK; no active overlap requiring full nest composition
; Returns: Dormant patch drawn when applicable
; Clobbers: D, X, Y, U, CC
; Reads: Vegetable/active state, cache preview, ENEMY_ANIM, ENEMY_NEST_CACHE
; Writes: Mapped nest pixels and cache/render scratch
; Side effects: None
; Invariants: Structural overlap takes the full compositor path via the caller.
; Other entry points: None
; === End ===
compose_enemy_animation
        lda     VEG_STATE       ; Read VEG_STATE into A.
        bne     cea_done        ; Take cea_done when the preceding result was nonzero.
        lda     ENEMY_ACTIVE    ; Read count of live enemy records, bounded by four into A.
        cmpa    #4              ; Compare A with 4; keep A intact.
        beq     cea_done        ; Take cea_done when A equals 4.
        lbsr    efn_preview     ; Call efn_preview to pack the pending replacement type or the next ordinary type for drawing.
        lbsr    efn_cache_guard  ; Call efn_cache_guard to rebuild the dormant nest cache only when the packed preview identity changes.
cea_cache_ready
        lda     ENEMY_ANIM      ; Read shared two-bit enemy animation phase into A.
        ldb     #128            ; Load 128 into B.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        addd    #ENEMY_NEST_CACHE  ; Add four 128-byte dormant frames composed over the lower nest to D.
        tfr     d,x             ; Copy D into X for the next calculation.
        ldu     #ENEMY_FB       ; Point U to framebuffer origin of the lower nest sprite.
        ldy     #16             ; Use Y to count 16 iterations.
        bra    cez_commit_row   ; Continue at cez_commit_row with the current register state.
cea_done
        rts                     ; Return to the caller.

; Carry set when a non-roaming enemy occupies either active nest row. A
; dormant-cache rectangle is unsafe for that state because the live actor
; overlay is structural and must be replayed from the clean zone base.
; === Subroutine ===
; Name: nest_active_in_zone
; Type: Subroutine
; Category: movement
; Summary: Test whether an active enemy still occupies one of the two nest rows.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: C set for a matching non-roaming enemy
; Clobbers: A, X, CC
; Reads: ENEMY_TABLE
; Writes: ENEMY_WORK
; Side effects: None
; Invariants: Roaming save-under ownership excludes the record from this test.
; Other entry points: None
; === End ===
nest_active_in_zone
        ldx     #ENEMY_TABLE    ; Point X to four eight-byte enemy records.
        lda     #4              ; Set the scan count to four enemy records.
        sta     ENEMY_WORK      ; Store A in scratch count or remaining slot index for the current scan.
naz_loop
        tst     ,x              ; Test enemy record active/type byte without modifying it.
        beq     naz_next        ; Take naz_next when enemy record active/type byte is zero.
        tst     6,x             ; Test enemy record save-under valid byte without modifying it.
        bne     naz_next        ; Take naz_next when enemy record save-under valid byte is nonzero.
        lda     5,x             ; Read enemy record maze cell row into A.
        suba    #11             ; Subtract 11 from A.
        cmpa    #1              ; Compare A with 1; keep A intact.
        bls     naz_hit         ; Take naz_hit if the unsigned value is at most 1.
naz_next
        leax    RECORD_SIZE,x   ; Set X to X plus RECORD_SIZE for the next address.
        dec     ENEMY_WORK      ; Decrement scratch count or remaining slot index for the current scan and update the result flags.
        bne     naz_loop        ; Repeat at naz_loop while the decremented count is nonzero.
        andcc   #$FE            ; Clear carry to report this outcome without touching IRQ masks.
        rts                     ; Return the test result in carry.
naz_hit
        orcc    #$01            ; Set carry to report this outcome without touching IRQ masks.
        rts                     ; Return the test result in carry.

; Build the clean new player rectangle from the old save-under plus newly
; exposed edge pixels. Publish the complete new sprite before erasing only the
; old strips it no longer covers, so scanout never sees a player-free frame.
; === Subroutine ===
; Name: player_compose_impl
; Type: Subroutine
; Category: render
; Summary: Compose the current player with clipping or legacy save-under repair.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Mapped destination; live player and owner history available
; Returns: Player pixels and save-under updated
; Clobbers: D, X, Y, U, CC
; Reads: PLAYER_FB, player entry and animation state, old save-under and destination pixels
; Writes: Mapped player pixels, save-under, stage and clipping scratch
; Side effects: None
; Invariants: Persistent composition uses clipped bounds; legacy staging manages old-strip repair.
; Other entry points: None
; === End ===
player_compose_impl
        ifne    PERSISTENT_FB
        ; Persistent closure already restores the owner's old rectangle.
        ; The compatibility delta/strip compositor below is not its owner.
        ; Fall through after conditional exclusion of the compatibility body.
        else
        ldx     PLAYER_BG_PTR   ; Read pointer to the player save-under owned by the selected BACK into X.
        ldu     #PLAYER_OLD_STAGE  ; Point U to PLAYER_OLD_STAGE.
        ldy     #64             ; Use Y to count 64 iterations.
pci_copy_old
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     pci_copy_old    ; Repeat while Y still counts work.
        ldd     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into D.
        subd    PLAYER_OLD_FB   ; Subtract saved origin of the player's prior footprint on the render owner from D.
        cmpd    #160            ; Compare D with 160; keep D intact.
        bge     pci_down        ; Take pci_down if the signed value is at least 160.
        cmpd    #-160           ; Compare D with -160; keep D intact.
        ble     pci_up          ; Take pci_up if the signed value is at most -160.
        stb     PLAYER_DX       ; Store B in horizontal displacement scratch in legacy composition.
        clr     PLAYER_DY       ; Clear signed vertical displacement scratch for legacy player composition and update the result flags.
        bra     pci_build       ; Continue at pci_build with the current register state.
pci_down
        subd    #320            ; Subtract 320 from D.
        stb     PLAYER_DX       ; Store B in horizontal displacement scratch in legacy composition.
        lda     #2              ; Load 2 into A.
        sta     PLAYER_DY       ; Store A in signed vertical displacement scratch for legacy player composition.
        bra     pci_build       ; Continue at pci_build with the current register state.
pci_up
        addd    #320            ; Add 320 to D.
        stb     PLAYER_DX       ; Store B in horizontal displacement scratch in legacy composition.
        lda     #-2             ; Load -2 into A.
        sta     PLAYER_DY       ; Store A in signed vertical displacement scratch for legacy player composition.

; Build the new clean rectangle from the old compact save-under and exposed live pixels. The signed step determines which source bytes still overlap.
pci_build
        ldx     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into X.
        ldy     #PLAYER_STAGE   ; Point Y to PLAYER_STAGE.
        clr     PLAYER_ROW      ; Clear remaining rows in the player capture, restore or composition loop and update the result flags.
pci_row
        lda     PLAYER_ROW      ; Read remaining rows in the player capture, restore or composition loop into A.
        adda    PLAYER_DY       ; Add signed vertical displacement scratch for legacy player composition to A.
        bmi     pci_visible_row  ; Take pci_visible_row when the preceding result was negative.
        cmpa    #16             ; Compare A with 16; keep A intact.
        bhs     pci_visible_row  ; Take pci_visible_row if the unsigned value is at least 16.
        ldb     #8              ; Load 8 into B.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        ldu     #PLAYER_OLD_STAGE  ; Point U to PLAYER_OLD_STAGE.
        leau    d,u             ; Set U to U plus d for the next address.
        lda     PLAYER_DX       ; Read horizontal displacement scratch in legacy composition into A.
        beq     pci_old_full    ; Take pci_old_full when the preceding result was zero.
        bmi     pci_old_left    ; Take pci_old_left when the preceding result was negative.

        ; New rectangle is one byte right: old columns 1..7 plus exposed 7.
        ldd     1,u             ; Read U+1 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     3,u             ; Read U+3 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     5,u             ; Read U+5 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        lda     7,u             ; Read U+7 into A.
        sta     ,y+             ; Write a byte from A to Y, advancing Y by 1.
        lda     7,x             ; Read X+7 into A.
        sta     ,y+             ; Write a byte from A to Y, advancing Y by 1.
        bra     pci_next_row    ; Continue at pci_next_row with the current register state.
pci_old_left
        ; New rectangle is one byte left: exposed 0 plus old columns 0..6.
        lda     ,x              ; Read X into A.
        sta     ,y+             ; Write a byte from A to Y, advancing Y by 1.
        ldd     ,u              ; Read U into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     2,u             ; Read U+2 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     4,u             ; Read U+4 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        lda     6,u             ; Read U+6 into A.
        sta     ,y+             ; Write a byte from A to Y, advancing Y by 1.
        bra     pci_next_row    ; Continue at pci_next_row with the current register state.
pci_old_full
        ldd     ,u              ; Read U into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     2,u             ; Read U+2 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     4,u             ; Read U+4 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     6,u             ; Read U+6 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        bra     pci_next_row    ; Continue at pci_next_row with the current register state.
pci_visible_row
        ldd     ,x              ; Read X into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     2,x             ; Read X+2 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     4,x             ; Read X+4 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
        ldd     6,x             ; Read X+6 into D.
        std     ,y++            ; Write a word from D to Y, advancing Y by 2.
pci_next_row
        leax    160,x           ; Advance X to the next 160-byte framebuffer row.
        inc     PLAYER_ROW      ; Increment remaining rows in the player capture, restore or composition loop and update the result flags.
        lda     PLAYER_ROW      ; Read remaining rows in the player capture, restore or composition loop into A.
        cmpa    #16             ; Compare A with 16; keep A intact.
        blo     pci_row         ; Take pci_row if the unsigned value is below 16.

        ; Preserve the clean result before overlaying the selected frame.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        ldu     PLAYER_BG_PTR   ; Read pointer to the player save-under owned by the selected BACK into U.
        ldy     #64             ; Use Y to count 64 iterations.
pci_save_loop
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     pci_save_loop   ; Repeat while Y still counts work.
        lda     #1              ; Load 1 into A.
        sta     PLAYER_BG_VALID  ; Store A in validity byte for the current owner's player save-under.

        lda     PLAYER_FACE     ; Read facing direction used to choose the sparse player frame group into A.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        adda    PLAYER_ANIM     ; Add frame phase within the player's facing group to A.
        lbsr    sparse_player_stream  ; Call sparse_player_stream to resolve and map the indexed player sparse stream.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        lbsr    sparse_blit_stage  ; Call sparse_blit_stage to decode shared sparse commands using the compact stage stride.

        ; Commit the final new rectangle before removing old-only strips.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        ldu     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into U.
        lda     #16             ; Load 16 into A.
        sta     PLAYER_ROW      ; Store A in remaining rows in the player capture, restore or composition loop.
pci_commit_row
        lbsr    copy_native_row  ; Call copy_native_row to copy one eight-byte row of native packed pixels.
        leau    152,u           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        dec     PLAYER_ROW      ; Decrement remaining rows in the player capture, restore or composition loop and update the result flags.
        bne     pci_commit_row  ; Repeat at pci_commit_row while the decremented count is nonzero.

        lda     PLAYER_DY       ; Read signed vertical displacement scratch for legacy player composition into A.
        beq     pci_horizontal_strip  ; Take pci_horizontal_strip when the preceding result was zero.
        bmi     pci_restore_bottom  ; Take pci_restore_bottom when the preceding result was negative.
        ldx     PLAYER_OLD_FB   ; Read saved origin of the player's prior footprint on the render owner into X.
        ldu     #PLAYER_OLD_STAGE  ; Point U to PLAYER_OLD_STAGE.
        lbsr    copy_two_fb_rows  ; Call copy_two_fb_rows to copy two eight-byte-wide rows with framebuffer stride.
        bra     pci_horizontal_strip  ; Continue at pci_horizontal_strip with the current register state.
pci_restore_bottom
        ldx     PLAYER_OLD_FB   ; Read saved origin of the player's prior footprint on the render owner into X.
        leax    2240,x          ; Set X to X plus 2240 for the next address.
        ldu     #PLAYER_OLD_STAGE+112  ; Point U to PLAYER_OLD_STAGE+112.
        lbsr    copy_two_fb_rows  ; Call copy_two_fb_rows to copy two eight-byte-wide rows with framebuffer stride.

pci_horizontal_strip
        lda     PLAYER_DX       ; Read horizontal displacement scratch in legacy composition into A.
        beq     pci_done        ; Take pci_done when the preceding result was zero.
        ldx     PLAYER_OLD_FB   ; Read saved origin of the player's prior footprint on the render owner into X.
        ldu     #PLAYER_OLD_STAGE  ; Point U to PLAYER_OLD_STAGE.
        ldb     #16             ; Load 16 into B.
        tsta                    ; Test A without modifying it.
        bmi     pci_restore_right  ; Take pci_restore_right when A is negative.
pci_restore_left_loop
        lda     ,u              ; Read U into A.
        sta     ,x              ; Write a byte from A to X.
        leax    160,x           ; Advance X to the next 160-byte framebuffer row.
        leau    8,u             ; Advance U by one compact eight-byte row.
        decb                    ; Decrement B and update the result flags.
        bne     pci_restore_left_loop  ; Repeat at pci_restore_left_loop while the decremented count is nonzero.
        bra     pci_done        ; Continue at pci_done with the current register state.
pci_restore_right
        lda     7,u             ; Read U+7 into A.
        sta     7,x             ; Write a byte from A to X+7.
        leax    160,x           ; Advance X to the next 160-byte framebuffer row.
        leau    8,u             ; Advance U by one compact eight-byte row.
        decb                    ; Decrement B and update the result flags.
        bne     pci_restore_right  ; Repeat at pci_restore_right while the decremented count is nonzero.
pci_done
        rts                     ; Return to the caller.
        endc

; Entry-only compositor.  It never reads or writes beyond the visible rows at
; the lower edge.  The complete decoded sprite remains bounded by PLAYER_STAGE
; so the sparse decoder cannot touch framebuffer bytes outside that extent.
        ifne    PERSISTENT_FB
; === Subroutine ===
; Name: player_compose_entry
; Type: Subroutine
; Category: render
; Summary: Capture and draw the clipped entry sprite.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PLAYER_FB is the current entry origin. PLAYER_BG_PTR points to the selected save-under.
; Returns: Visible player footprint and restoration state updated
; Clobbers: D, X, Y, U, CC
; Reads: Entry state, player frame, mapped pixels and owner save-under pointer where applicable
; Writes: Player stage, save-under, visible pixels and clipping scratch
; Side effects: None
; Invariants: For the page-aligned HUD entry rows, clip horizontally and advance 16 scanlines.
; Other entry points: None
; === End ===
player_compose_entry
        lbsr    player_entry_width  ; Call player_entry_width to compute entry sprite width in framebuffer bytes.
        lda     #16             ; Load 16 into A.
        sta     PLAYER_VISIBLE_ROWS  ; Store A in PLAYER_VISIBLE_ROWS.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        ldy     #64             ; Use Y to count 64 iterations.
        clra                    ; Clear A and update the result flags.
        clrb                    ; Clear B and update the result flags.
pce_clear_stage
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     pce_clear_stage  ; Repeat while Y still counts work.
        ldb     PLAYER_DX       ; Read horizontal displacement scratch in legacy composition into B.
        beq     pce_no_visible  ; Take pce_no_visible when the preceding result was zero.
        lda     #16             ; Load 16 into A.
        sta     PLAYER_ROW      ; Store A in remaining rows in the player capture, restore or composition loop.
        ldx     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into X.
        ldu     PLAYER_BG_PTR   ; Read pointer to the player save-under owned by the selected BACK into U.
        ldy     #PLAYER_STAGE   ; Point Y to PLAYER_STAGE.
pce_capture_row
        ldb     PLAYER_DX       ; Read horizontal displacement scratch in legacy composition into B.
pce_capture_byte
        lda     ,x+             ; Read X in the framebuffer row, advancing X by 1 into A.
        sta     ,u+             ; Write a byte from A to U in the compact row, advancing U by 1.
        sta     ,y+             ; Write a byte from A to Y in the compact row, advancing Y by 1.
        decb                    ; Decrement B and update the result flags.
        bne     pce_capture_byte  ; Repeat at pce_capture_byte while the decremented count is nonzero.
        ldb     #8              ; Load 8 into B.
        subb    PLAYER_DX       ; Subtract horizontal displacement scratch in legacy composition from B.
        leau    b,u             ; Set U to U plus b for the next address.
        leay    b,y             ; Set Y to Y plus b for the next address.
        leax    152,x           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        leax    b,x             ; Set X to X plus b for the next address.
        dec     PLAYER_ROW      ; Decrement remaining rows in the player capture, restore or composition loop and update the result flags.
        bne     pce_capture_row  ; Repeat at pce_capture_row while the decremented count is nonzero.
        lda     #1              ; Load 1 into A.
        sta     PLAYER_BG_VALID  ; Store A in validity byte for the current owner's player save-under.
        bra     pce_decode      ; Continue at pce_decode with the current register state.
pce_no_visible
        clr     PLAYER_BG_VALID  ; Clear validity byte for the current owner's player save-under and update the result flags.
; Decode the complete sprite into compact RAM. The following commit loop controls which staged pixels can reach the framebuffer.
pce_decode
        lda     PLAYER_FACE     ; Read facing direction used to choose the sparse player frame group into A.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        adda    PLAYER_ANIM     ; Add frame phase within the player's facing group to A.
        lbsr    sparse_player_stream  ; Call sparse_player_stream to resolve and map the indexed player sparse stream.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        lbsr    sparse_blit_stage  ; Call sparse_blit_stage to decode shared sparse commands using the compact stage stride.
        ldb     PLAYER_DX       ; Read horizontal displacement scratch in legacy composition into B.
        beq     pce_done        ; Take pce_done when the preceding result was zero.
        lda     #16             ; Load 16 into A.
        sta     PLAYER_ROW      ; Store A in remaining rows in the player capture, restore or composition loop.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        ldu     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into U.
pce_commit_row
        ldb     PLAYER_DX       ; Read horizontal displacement scratch in legacy composition into B.
pce_commit_byte
        lda     ,x+             ; Read X in the compact row, advancing X by 1 into A.
        sta     ,u+             ; Write a byte from A to U in the framebuffer row, advancing U by 1.
        decb                    ; Decrement B and update the result flags.
        bne     pce_commit_byte  ; Repeat at pce_commit_byte while the decremented count is nonzero.
        ldb     #8              ; Load 8 into B.
        subb    PLAYER_DX       ; Subtract horizontal displacement scratch in legacy composition from B.
        leax    b,x             ; Set X to X plus b for the next address.
        leau    152,u           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        leau    b,u             ; Set U to U plus b for the next address.
        dec     PLAYER_ROW      ; Decrement remaining rows in the player capture, restore or composition loop and update the result flags.
        bne     pce_commit_row  ; Repeat at pce_commit_row while the decremented count is nonzero.
pce_done
        rts                     ; Return after completing the bounded transfer.

; HUD row starts are page aligned. Only WALKOUT/OFFSCREEN may use low byte
; as horizontal byte-column. Maze entry and normal actors remain full width.
; PLAYER_DX is compatibility-only scratch, unused by persistent sparse decode.
; DOC-002 source-contract mirror contract player_entry_width profile=render: Bound HUD entry width using the hydrated old or current framebuffer pointer; preserve full width for ordinary actors.
; === Subroutine ===
; Name: player_entry_width
; Type: Subroutine
; Category: render
; Summary: Compute entry sprite width in framebuffer bytes.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PLAYER_FB and INITIAL_ENTRY_STATE describe the footprint
; Returns: B is width, 0 through 8
; Clobbers: D, CC
; Reads: Player framebuffer origin and entry state
; Writes: PLAYER_DX
; Side effects: None
; Invariants: Only WALKOUT and OFFSCREEN apply horizontal clipping.
; Other entry points: None
; === End ===
player_entry_width
        ldb     #8              ; Load 8 into B.
        lda     INITIAL_ENTRY_STATE  ; Read player entry phase, including waiting, walkout and maze entry into A.
        cmpa    #ENTRY_WALKOUT  ; Compare A with entry walkout; keep A intact.
        blo     pew_store       ; Take pew_store if the unsigned value is below entry walkout.
        cmpa    #ENTRY_OFFSCREEN  ; Compare A with entry offscreen; keep A intact.
        bhi     pew_store       ; Take pew_store if the unsigned value exceeds entry offscreen.
        ldb     #160            ; Set B to the native framebuffer stride in bytes.
        subb    PLAYER_FB+1     ; Subtract PLAYER_FB at byte offset +1 from B.
        bcs     pew_zero        ; Take pew_zero when the prior result is C set.
        cmpb    #8              ; Compare B with 8; keep B intact.
        bls     pew_store       ; Take pew_store if the unsigned value is at most 8.
        ldb     #8              ; Load 8 into B.
pew_store
        stb     PLAYER_DX       ; Store B in horizontal displacement scratch in legacy composition.
        rts                     ; Return to the caller.
pew_zero
        clrb                    ; Clear B and update the result flags.
        bra     pew_store       ; Continue at pew_store with the current register state.

        else
; === Subroutine ===
; Name: player_compose_entry
; Type: Subroutine
; Category: render
; Summary: Capture and draw the clipped entry sprite.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PLAYER_FB is the current entry origin. PLAYER_BG_PTR points to the selected save-under.
; Returns: Visible player footprint and restoration state updated
; Clobbers: D, X, Y, U, CC
; Reads: Entry state, player frame, mapped pixels and owner save-under pointer where applicable
; Writes: Player stage, save-under, visible pixels and clipping scratch
; Side effects: None
; Invariants: Copy only the prefix above logical row 192.
; Other entry points: None
; === End ===
player_compose_entry
        bsr     player_visible_rows  ; Call player_visible_rows to bound the number of visible rows of an entry sprite.
        ; Clear the complete stage before decoding, including all nonvisible
        ; rows.  This is stage RAM, not a framebuffer read.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        ldy     #64             ; Use Y to count 64 iterations.
        clra                    ; Clear A and update the result flags.
        clrb                    ; Clear B and update the result flags.
pce_clear_stage
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     pce_clear_stage  ; Repeat while Y still counts work.

        ; Capture only clean destination rows for this owner.  Zero rows do
        ; not access the framebuffer and remain invalid in the ledger.
        lda     PLAYER_VISIBLE_ROWS  ; Read PLAYER_VISIBLE_ROWS into A.
        beq     pce_no_visible  ; Take pce_no_visible when the preceding result was zero.
        sta     PLAYER_ROW      ; Store A in remaining rows in the player capture, restore or composition loop.
        ldx     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into X.
        ldu     PLAYER_BG_PTR   ; Read pointer to the player save-under owned by the selected BACK into U.
        ldy     #PLAYER_STAGE   ; Point Y to PLAYER_STAGE.
pce_capture_row
        ldd     ,x++            ; Read X in the framebuffer row, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U in the compact row, advancing U by 2.
        std     ,y++            ; Write a word from D to Y in the compact row, advancing Y by 2.
        ldd     ,x++            ; Read X in the framebuffer row, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U in the compact row, advancing U by 2.
        std     ,y++            ; Write a word from D to Y in the compact row, advancing Y by 2.
        ldd     ,x++            ; Read X in the framebuffer row, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U in the compact row, advancing U by 2.
        std     ,y++            ; Write a word from D to Y in the compact row, advancing Y by 2.
        ldd     ,x++            ; Read X in the framebuffer row, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U in the compact row, advancing U by 2.
        std     ,y++            ; Write a word from D to Y in the compact row, advancing Y by 2.
        leax    152,x           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        dec     PLAYER_ROW      ; Decrement remaining rows in the player capture, restore or composition loop and update the result flags.
        bne     pce_capture_row  ; Repeat at pce_capture_row while the decremented count is nonzero.
        lda     #1              ; Load 1 into A.
        sta     PLAYER_BG_VALID  ; Store A in validity byte for the current owner's player save-under.
        bra     pce_decode      ; Continue at pce_decode with the current register state.
pce_no_visible
        clr     PLAYER_BG_VALID  ; Clear validity byte for the current owner's player save-under and update the result flags.
; Decode the complete sprite into compact RAM. The following commit loop controls which staged pixels can reach the framebuffer.
pce_decode
        lda     PLAYER_FACE     ; Read facing direction used to choose the sparse player frame group into A.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        adda    PLAYER_ANIM     ; Add frame phase within the player's facing group to A.
        lbsr    sparse_player_stream  ; Call sparse_player_stream to resolve and map the indexed player sparse stream.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        lbsr    sparse_blit_stage  ; Call sparse_blit_stage to decode shared sparse commands using the compact stage stride.

        ; Commit only the bounded visible prefix.  At logical row 192 the
        ; count is zero, so the new rectangle receives no framebuffer access.
        lda     PLAYER_VISIBLE_ROWS  ; Read PLAYER_VISIBLE_ROWS into A.
        beq     pce_done        ; Take pce_done when the preceding result was zero.
        sta     PLAYER_ROW      ; Store A in remaining rows in the player capture, restore or composition loop.
        ldx     #PLAYER_STAGE   ; Point X to PLAYER_STAGE.
        ldu     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into U.
pce_commit_row
        lbsr    copy_native_row  ; Call copy_native_row to copy one eight-byte row of native packed pixels.
        leau    152,u           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        dec     PLAYER_ROW      ; Decrement remaining rows in the player capture, restore or composition loop and update the result flags.
        bne     pce_commit_row  ; Repeat at pce_commit_row while the decremented count is nonzero.
pce_done
        rts                     ; Return after completing the bounded transfer.

; visible_rows = max(0,min(16,192-y)), where PLAYER_FB is the row-major
; framebuffer pointer.  Entry positions are at or below row 168, so reducing
; from row 160 keeps the division bounded while retaining the exact pointer.
; === Subroutine ===
; Name: player_visible_rows
; Type: Subroutine
; Category: movement
; Summary: Bound the number of visible rows of an entry sprite.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PLAYER_FB describes the sprite origin
; Returns: PLAYER_VISIBLE_ROWS holds the clipped count, 0 through 16
; Clobbers: D, U, CC
; Reads: PLAYER_FB
; Writes: PLAYER_VISIBLE_ROWS
; Side effects: None
; Invariants: Rows are determined against the 192-row framebuffer.
; Other entry points: None
; === End ===
player_visible_rows
        ldd     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into D.
        cmpd    #$8400          ; Compare D with framebuffer address of row 160; keep D intact.
        blo     pvr_full        ; Take pvr_full if the unsigned value is below framebuffer address of row 160.
        subd    #$8400          ; Subtract framebuffer address of row 160 from D.
        ldu     #160            ; Load 160 into U.
pvr_row_loop
        cmpd    #160            ; Compare D with 160; keep D intact.
        blo     pvr_row_done    ; Take pvr_row_done if the unsigned value is below 160.
        subd    #160            ; Subtract 160 from D.
        leau    1,u             ; Set U to U plus 1 for the next address.
        bra     pvr_row_loop    ; Continue at pvr_row_loop with the current register state.
pvr_row_done
        tfr     u,d             ; Copy U into D for the next calculation.
        cmpb    #192            ; Compare B with 192; keep B intact.
        bhs     pvr_zero        ; Take pvr_zero if the unsigned value is at least 192.
        stb     PLAYER_VISIBLE_ROWS  ; Store B in PLAYER_VISIBLE_ROWS.
        lda     #192            ; Load 192 into A.
        suba    PLAYER_VISIBLE_ROWS  ; Subtract PLAYER_VISIBLE_ROWS from A.
        cmpa    #16             ; Compare A with 16; keep A intact.
        bls     pvr_store       ; Take pvr_store if the unsigned value is at most 16.
        lda     #16             ; Load 16 into A.
pvr_store
        sta     PLAYER_VISIBLE_ROWS  ; Store A in PLAYER_VISIBLE_ROWS.
        rts                     ; Return to the caller.
pvr_full
        lda     #16             ; Load 16 into A.
        sta     PLAYER_VISIBLE_ROWS  ; Store A in PLAYER_VISIBLE_ROWS.
        rts                     ; Return to the caller.
pvr_zero
        clr     PLAYER_VISIBLE_ROWS  ; Clear PLAYER_VISIBLE_ROWS and update the result flags.
        rts                     ; Return to the caller.

        endc

        ifeq    PERSISTENT_FB
; === Subroutine ===
; Name: copy_two_fb_rows
; Type: Subroutine
; Category: copy
; Summary: Copy two eight-byte-wide rows with framebuffer stride.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: U is packed source and X is strided framebuffer destination
; Returns: U advances 16 bytes; X advances two framebuffer rows
; Clobbers: D, X, Y, U, CC
; Reads: Two source rows
; Writes: Two destination rows
; Side effects: None
; Invariants: Eight bytes copied per row with a 160-byte destination stride.
; Other entry points: None
; === End ===
copy_two_fb_rows
        ldy     #2              ; Load 2 into Y.
ctfr_row
        ldd     ,u++            ; Read U, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        ldd     ,u++            ; Read U, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        ldd     ,u++            ; Read U, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        ldd     ,u++            ; Read U, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X, advancing X by 2.
        leax    152,x           ; Skip the 152 framebuffer bytes outside the eight-byte row already copied.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     ctfr_row        ; Repeat while Y still counts work.
        rts                     ; Return to the caller.
        endc

; Render a gate transition against hidden physical framebuffer pages $2C-$2F.
; The GIME continues scanning live pages $30-$33. Only the exact gate union and
; player footprint are copied in and published; all resident drawing code runs
; unchanged through the temporary PAR1-PAR4 mapping.
; === Subroutine ===
; Name: gate_compose_impl
; Type: Subroutine
; Category: render
; Summary: Apply queued gate art, using shadow-region copy on legacy builds.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: RENDER_GATE_ID and mode describe the queued gate; framebuffer mapped
; Returns: Gate pixels and relevant underlay damage updated
; Clobbers: D, X, Y, U, CC
; Reads: Queued gate state, gate art, player position and mapped pixels
; Writes: Gate region pixels, mapping and compositor scratch
; Side effects: None
; Invariants: PAR5 is page $34 on return; persistent mode marks affected roaming captures.
; Other entry points: None
; === End ===
gate_compose_impl
        lda     RENDER_GATE_ID  ; Read primary queued gate identity, encoded as one plus its index into A.
        beq     gci_done        ; Take gci_done when the preceding result was zero.
        ifne    PERSISTENT_FB
        tst     GATE_COMPOSE_MODE  ; Test GATE_COMPOSE_MODE without modifying it.
        bne     gci_final       ; Take gci_final when GATE_COMPOSE_MODE is nonzero.
        jsr     draw_gate_transition  ; Paint the gate transition or final orientation.
        bra     gci_mark_overlap  ; Continue at gci_mark_overlap with the current register state.
gci_final
        jsr     restore_gate_diagonal_dots  ; Restore dot pixels beneath the old gate diagonal.
        jsr     draw_gate_transition  ; Paint the gate transition or final orientation.
gci_mark_overlap
        jsr     mark_gate_enemy_overlap  ; Mark the roaming saves overlapped by the rectangle.
        else
        deca                    ; Decrement A and update the result flags.
        sta     GATE_WORK_ID    ; Store A in zero-based legacy gate index or outer entity scan count.
        sta     GATE_ID         ; Store A in zero-based gate identity used by resident drawing helpers.
        lbsr    gate_compute_region  ; Call gate_compute_region to compute the legacy union of the selected gate and its redraw neighbour.
        lbsr    gate_region_to_shadow  ; Call gate_region_to_shadow to copy the bounded live rectangle into corresponding shadow pages.
        lbsr    gate_set_player_region  ; Call gate_set_player_region to set the legacy copy rectangle to the player's complete footprint.
        lbsr    gate_region_to_shadow  ; Call gate_region_to_shadow to copy the bounded live rectangle into corresponding shadow pages.
        lbsr    gate_map_shadow  ; Call gate_map_shadow to map legacy shadow pages over the four framebuffer windows.
        jsr     gate_render_hidden  ; Composite gate art through the shadow mapping.
        lbsr    gate_map_live   ; Call gate_map_live to map the current framebuffer owner into CPU framebuffer windows.
        lda     GATE_WORK_ID    ; Read zero-based legacy gate index or outer entity scan count into A.
        sta     GATE_ID         ; Store A in zero-based gate identity used by resident drawing helpers.
        lbsr    gate_compute_region  ; Call gate_compute_region to compute the legacy union of the selected gate and its redraw neighbour.
        lbsr    gate_region_from_shadow  ; Call gate_region_from_shadow to copy the finished shadow rectangle back to the live framebuffer.
        lbsr    gate_set_player_region  ; Call gate_set_player_region to set the legacy copy rectangle to the player's complete footprint.
        lbsr    gate_region_from_shadow  ; Call gate_region_from_shadow to copy the finished shadow rectangle back to the live framebuffer.
        endc
gci_done
        lda     #$34            ; Load physical page $34 for gameplay RAM into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        rts                     ; Return to the caller.

        ifeq    PERSISTENT_FB
; === Subroutine ===
; Name: gate_compute_region
; Type: Subroutine
; Category: copy
; Summary: Compute the legacy union of the selected gate and its redraw neighbour.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: GATE_WORK_ID is a zero-based gate index
; Returns: Rectangle address, byte width and row count in GATE_RECT fields
; Clobbers: D, X, CC
; Reads: maze_gates, gate_redraw_neighbors, GATE_WORK_ID
; Writes: Gate origin, bounds and rectangle scratch
; Side effects: None
; Invariants: Cell bounds convert to four bytes by eight scanlines per cell.
; Other entry points: None
; === End ===
gate_compute_region
        lda     GATE_WORK_ID    ; Read zero-based legacy gate index or outer entity scan count into A.
        ldb     #3              ; Set the three-byte record stride before scaling the index.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        ldx     #maze_gates     ; Point X to packed gate coordinates and geometry.
        leax    d,x             ; Set X to X plus d for the next address.
        lda     ,x              ; Read X into A.
        sta     GATE_X          ; Store A in gate cell column for bounds and live legality checks.
        suba    #2              ; Subtract 2 from A.
        sta     GATE_START_X    ; Store A in left cell bound used for gate damage and actor overlap.
        lda     GATE_X          ; Read gate cell column for bounds and live legality checks into A.
        inca                    ; Increment A and update the result flags.
        sta     GATE_END_X      ; Store A in right inclusive cell bound for gate damage and actor overlap.
        lda     1,x             ; Read X+1 into A.
        sta     GATE_Y          ; Store A in gate cell row for bounds and live legality checks.
        suba    #2              ; Subtract 2 from A.
        sta     GATE_START_Y    ; Store A in top cell bound used for gate damage and actor overlap.
        lda     GATE_Y          ; Read gate cell row for bounds and live legality checks into A.
        inca                    ; Increment A and update the result flags.
        sta     GATE_END_Y      ; Store A in bottom inclusive cell bound for gate damage and actor overlap.

        ldx     #gate_redraw_neighbors  ; Point X to gate redraw-neighbour directory.
        ldb     GATE_WORK_ID    ; Read zero-based legacy gate index or outer entity scan count into B.
        lda     b,x             ; Read X+B into A.
        beq     gcr_dimensions  ; Take gcr_dimensions when the preceding result was zero.
        deca                    ; Decrement A and update the result flags.
        ldb     #3              ; Set the three-byte record stride before scaling the index.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        ldx     #maze_gates     ; Point X to packed gate coordinates and geometry.
        leax    d,x             ; Set X to X plus d for the next address.
        lda     ,x              ; Read X into A.
        suba    #2              ; Subtract 2 from A.
        cmpa    GATE_START_X    ; Compare A with left cell bound used for gate damage and actor overlap; keep A intact.
        bhs     gcr_neighbor_end_x  ; Take gcr_neighbor_end_x if the unsigned value is at least GATE_START_X.
        sta     GATE_START_X    ; Store A in left cell bound used for gate damage and actor overlap.
gcr_neighbor_end_x
        lda     ,x              ; Read X into A.
        inca                    ; Increment A and update the result flags.
        cmpa    GATE_END_X      ; Compare A with right inclusive cell bound for gate damage and actor overlap; keep A intact.
        bls     gcr_neighbor_start_y  ; Take gcr_neighbor_start_y if the unsigned value is at most GATE_END_X.
        sta     GATE_END_X      ; Store A in right inclusive cell bound for gate damage and actor overlap.
gcr_neighbor_start_y
        lda     1,x             ; Read X+1 into A.
        suba    #2              ; Subtract 2 from A.
        cmpa    GATE_START_Y    ; Compare A with top cell bound used for gate damage and actor overlap; keep A intact.
        bhs     gcr_neighbor_end_y  ; Take gcr_neighbor_end_y if the unsigned value is at least GATE_START_Y.
        sta     GATE_START_Y    ; Store A in top cell bound used for gate damage and actor overlap.
gcr_neighbor_end_y
        lda     1,x             ; Read X+1 into A.
        inca                    ; Increment A and update the result flags.
        cmpa    GATE_END_Y      ; Compare A with bottom inclusive cell bound for gate damage and actor overlap; keep A intact.
        bls     gcr_dimensions  ; Take gcr_dimensions if the unsigned value is at most GATE_END_Y.
        sta     GATE_END_Y      ; Store A in bottom inclusive cell bound for gate damage and actor overlap.

gcr_dimensions
        lda     GATE_END_X      ; Read right inclusive cell bound for gate damage and actor overlap into A.
        suba    GATE_START_X    ; Subtract left cell bound used for gate damage and actor overlap from A.
        inca                    ; Increment A and update the result flags.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        sta     GATE_RECT_WIDTH  ; Store A in copy rectangle width in framebuffer bytes.
        lda     GATE_END_Y      ; Read bottom inclusive cell bound for gate damage and actor overlap into A.
        suba    GATE_START_Y    ; Subtract top cell bound used for gate damage and actor overlap from A.
        inca                    ; Increment A and update the result flags.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        sta     GATE_RECT_ROWS  ; Store A in copy rectangle height in scanlines.

        lda     GATE_START_Y    ; Read top cell bound used for gate damage and actor overlap into A.
        ldb     #5              ; Load 5 into B.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        tfr     b,a             ; Copy B into A for the next calculation.
        clrb                    ; Clear B and update the result flags.
        addd    #$2000          ; Add base of the first framebuffer CPU window to D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
        lda     GATE_START_X    ; Read left cell bound used for gate damage and actor overlap into A.
        adda    #8              ; Add 8 to A.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        tfr     a,b             ; Copy A into B for the next calculation.
        clra                    ; Clear A and update the result flags.
        addd    GATE_RECT_FB    ; Add GATE_RECT_FB to D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: gate_set_player_region
; Type: Subroutine
; Category: copy
; Summary: Set the legacy copy rectangle to the player's complete footprint.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PLAYER_FB is a valid framebuffer origin
; Returns: GATE_RECT fields describe an 8-byte by 16-row rectangle
; Clobbers: D, CC
; Reads: PLAYER_FB
; Writes: GATE_RECT_FB, GATE_RECT_WIDTH, GATE_RECT_ROWS
; Side effects: None
; Invariants: The caller decides when to copy this extra rectangle.
; Other entry points: None
; === End ===
gate_set_player_region
        ldd     PLAYER_FB       ; Read framebuffer pointer for the player's current sprite origin into D.
        std     GATE_RECT_FB    ; Store D in GATE_RECT_FB.
        lda     #8              ; Set the eight-byte native sprite width.
        sta     GATE_RECT_WIDTH  ; Store A in copy rectangle width in framebuffer bytes.
        lda     #16             ; Load 16 into A.
        sta     GATE_RECT_ROWS  ; Store A in copy rectangle height in scanlines.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: gate_map_shadow
; Type: Subroutine
; Category: copy
; Summary: Map legacy shadow pages over the four framebuffer windows.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Legacy branch
; Returns: PAR1-PAR4 select four contiguous shadow pages
; Clobbers: A, CC
; Reads: FB_SCRATCH_PAGE0 constant
; Writes: GIME_PAR1 through GIME_PAR1+3
; Side effects: Rebinds four CPU memory windows to shadow RAM.
; Invariants: Changes CPU access windows and leaves the display offset alone.
; Other entry points: None
; === End ===
gate_map_shadow
        lda     #FB_SCRATCH_PAGE0  ; Load fb scratch page0 into A.
        sta     GIME_PAR1       ; Map the first framebuffer page at $2000-$3FFF.
        inca                    ; Increment A and update the result flags.
        sta     GIME_PAR1+1     ; Map the second framebuffer page at $4000-$5FFF.
        inca                    ; Increment A and update the result flags.
        sta     GIME_PAR1+2     ; Map the third framebuffer page at $6000-$7FFF.
        inca                    ; Increment A and update the result flags.
        sta     GIME_PAR1+3     ; Map the fourth framebuffer page at $8000-$9FFF.
        rts                     ; Return to the caller.
        endc

; === Subroutine ===
; Name: gate_map_live
; Type: Subroutine
; Category: copy
; Summary: Map the current framebuffer owner into CPU framebuffer windows.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Initialized persistent state selects by FB_BACK_ID, otherwise A
; Returns: PAR1-PAR4 select a contiguous framebuffer
; Clobbers: A, CC
; Reads: FB_INIT_STATE and FB_BACK_ID in persistent mode
; Writes: GIME_PAR1 through GIME_PAR1+3
; Side effects: Rebinds four CPU memory windows.
; Invariants: The display offset is committed separately by the IRQ path.
; Other entry points: None
; === End ===
gate_map_live
        lda     #LIVE_PAGE0     ; Load live page0 into A.
        ifne    PERSISTENT_FB
        tst     FB_INIT_STATE   ; Test owner metadata hydration and commit protocol initialized without modifying it.
        beq     gml_map         ; Take gml_map when owner metadata hydration and commit protocol initialized is zero.
        tst     FB_BACK_ID      ; Test logical BACK owner byte, adjacent to PENDING without modifying it.
        beq     gml_map         ; Take gml_map when logical BACK owner byte, adjacent to PENDING is zero.
        lda     #FB_B_PAGE0     ; Load fb b page0 into A.
gml_map
        endc
        sta     GIME_PAR1       ; Map the first framebuffer page at $2000-$3FFF.
        inca                    ; Increment A and update the result flags.
        sta     GIME_PAR1+1     ; Map the second framebuffer page at $4000-$5FFF.
        inca                    ; Increment A and update the result flags.
        sta     GIME_PAR1+2     ; Map the third framebuffer page at $6000-$7FFF.
        inca                    ; Increment A and update the result flags.
        sta     GIME_PAR1+3     ; Map the fourth framebuffer page at $8000-$9FFF.
        rts                     ; Return to the caller.

; X is a live framebuffer address. Map the corresponding shadow physical page
; at $A000 and return U at the identical offset inside that page.
        ifeq    PERSISTENT_FB
; === Subroutine ===
; Name: gate_map_shadow_window
; Type: Subroutine
; Category: copy
; Summary: Map the legacy shadow window for a framebuffer pointer.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X points inside $2000-$9FFF
; Returns: U points to the matching byte in the PAR5 window
; Clobbers: D, U, CC
; Reads: Framebuffer address in X
; Writes: GATE_SHADOW_PAGE and GIME_PAR5
; Side effects: Rebinds the $A000-$BFFF CPU window.
; Invariants: X stays at the live address; U keeps the same 8 KiB page offset.
; Other entry points: None
; === End ===
gate_map_shadow_window
        tfr     x,d             ; Copy X into D for the next calculation.
        cmpa    #$40            ; Compare A with $40; keep A intact.
        blo     gmsw_page0      ; Branch if X is below $4000 (unsigned below).
        cmpa    #$60            ; Compare A with $60; keep A intact.
        blo     gmsw_page1      ; Branch if X belongs to $4000-$5FFF (unsigned below).
        cmpa    #$80            ; Compare A with $80; keep A intact.
        blo     gmsw_page2      ; Branch if X belongs to $6000-$7FFF (unsigned below).
        lda     #FB_SCRATCH_PAGE0+3  ; Load FB_SCRATCH_PAGE0+3 into A.
        bra     gmsw_map        ; Continue at gmsw_map with the current register state.
gmsw_page0
        lda     #FB_SCRATCH_PAGE0  ; Load fb scratch page0 into A.
        bra     gmsw_map        ; Continue at gmsw_map with the current register state.
gmsw_page1
        lda     #FB_SCRATCH_PAGE0+1  ; Load FB_SCRATCH_PAGE0+1 into A.
        bra     gmsw_map        ; Continue at gmsw_map with the current register state.
gmsw_page2
        lda     #FB_SCRATCH_PAGE0+2  ; Load FB_SCRATCH_PAGE0+2 into A.
gmsw_map
        sta     GATE_SHADOW_PAGE  ; Store A in physical legacy shadow page currently selected through PAR5.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        tfr     x,d             ; Copy X into D for the next calculation.
        anda    #$1F            ; Keep the bits of A selected by $1F.
        addd    #$A000          ; Add base of the PAR5 window to D.
        tfr     d,u             ; Copy D into U for the next calculation.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: gate_region_to_shadow
; Type: Subroutine
; Category: copy
; Summary: Copy the bounded live rectangle into corresponding shadow pages.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: GATE_RECT fields describe a positive bounded rectangle
; Returns: Shadow rectangle captured; PAR5 restored
; Clobbers: D, X, U, CC
; Reads: Mapped live pixels and rectangle bounds
; Writes: Shadow pixels, copy counts, GATE_SHADOW_PAGE and GIME_PAR5
; Side effects: None
; Invariants: Remaps at each shadow window boundary and restores page $34.
; Other entry points: None
; === End ===
gate_region_to_shadow
        ldx     GATE_RECT_FB    ; Read GATE_RECT_FB into X.
        lda     GATE_RECT_ROWS  ; Read copy rectangle height in scanlines into A.
        sta     GATE_COPY_ROWS  ; Store A in remaining scanlines in the current restore or copy run.
        lbsr    gate_map_shadow_window  ; Call gate_map_shadow_window to map the legacy shadow window for a framebuffer pointer.
; Walk matching live and shadow rows; advance PAR5 when a byte transfer or row skip reaches the window end.
grts_row
        lda     GATE_RECT_WIDTH  ; Read copy rectangle width in framebuffer bytes into A.
        sta     GATE_COPY_COUNT  ; Store A in GATE_COPY_COUNT.
grts_byte
        lda     ,x+             ; Read X in the live row, advancing X by 1 into A.
        sta     ,u+             ; Write a byte from A to U in the shadow row, advancing U by 1.
        cmpu    #$C000          ; Compare U with exclusive upper bound of the PAR5 window; keep U intact.
        bne     grts_byte_done  ; Take grts_byte_done when U differs from exclusive upper bound of the PAR5 window.
        inc     GATE_SHADOW_PAGE  ; Increment physical legacy shadow page currently selected through PAR5 and update the result flags.
        lda     GATE_SHADOW_PAGE  ; Read physical legacy shadow page currently selected through PAR5 into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        ldu     #$A000          ; Load base of the PAR5 window into U.
grts_byte_done
        dec     GATE_COPY_COUNT  ; Decrement GATE_COPY_COUNT and update the result flags.
        bne     grts_byte       ; Repeat at grts_byte while the decremented count is nonzero.
        dec     GATE_COPY_ROWS  ; Decrement remaining scanlines in the current restore or copy run and update the result flags.
        beq     grts_done       ; Take grts_done when the preceding result was zero.
        ldb     #160            ; Set B to the native framebuffer stride in bytes.
        subb    GATE_RECT_WIDTH  ; Subtract copy rectangle width in framebuffer bytes from B.
        abx                     ; Apply the unsigned byte offset in B to X.
        clra                    ; Clear A and update the result flags.
        leau    d,u             ; Set U to U plus d for the next address.
        cmpu    #$C000          ; Compare U with exclusive upper bound of the PAR5 window; keep U intact.
        blo     grts_row        ; Take grts_row if the unsigned value is below exclusive upper bound of the PAR5 window.
        leau    -$2000,u        ; Set U to U plus -$2000 for the next address.
        inc     GATE_SHADOW_PAGE  ; Increment physical legacy shadow page currently selected through PAR5 and update the result flags.
        lda     GATE_SHADOW_PAGE  ; Read physical legacy shadow page currently selected through PAR5 into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        bra     grts_row        ; Continue at grts_row with the current register state.
grts_done
        lda     #$34            ; Load physical page $34 for gameplay RAM into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: gate_region_from_shadow
; Type: Subroutine
; Category: copy
; Summary: Copy the finished shadow rectangle back to the live framebuffer.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: GATE_RECT fields describe a positive bounded rectangle
; Returns: Live rectangle updated; PAR5 restored
; Clobbers: D, X, U, CC
; Reads: Shadow pixels and rectangle bounds
; Writes: Mapped pixels, copy counts, GATE_SHADOW_PAGE and GIME_PAR5
; Side effects: None
; Invariants: Remaps at each shadow window boundary and restores page $34.
; Other entry points: None
; === End ===
gate_region_from_shadow
        ldx     GATE_RECT_FB    ; Read GATE_RECT_FB into X.
        lda     GATE_RECT_ROWS  ; Read copy rectangle height in scanlines into A.
        sta     GATE_COPY_ROWS  ; Store A in remaining scanlines in the current restore or copy run.
        lbsr    gate_map_shadow_window  ; Call gate_map_shadow_window to map the legacy shadow window for a framebuffer pointer.
; Reverse the transfer after hidden composition, keeping the same source page rollover and row stride.
grfs_row
        lda     GATE_RECT_WIDTH  ; Read copy rectangle width in framebuffer bytes into A.
        sta     GATE_COPY_COUNT  ; Store A in GATE_COPY_COUNT.
grfs_byte
        lda     ,u+             ; Read U in the shadow row, advancing U by 1 into A.
        sta     ,x+             ; Write a byte from A to X in the live row, advancing X by 1.
        cmpu    #$C000          ; Compare U with exclusive upper bound of the PAR5 window; keep U intact.
        bne     grfs_byte_done  ; Take grfs_byte_done when U differs from exclusive upper bound of the PAR5 window.
        inc     GATE_SHADOW_PAGE  ; Increment physical legacy shadow page currently selected through PAR5 and update the result flags.
        lda     GATE_SHADOW_PAGE  ; Read physical legacy shadow page currently selected through PAR5 into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        ldu     #$A000          ; Load base of the PAR5 window into U.
grfs_byte_done
        dec     GATE_COPY_COUNT  ; Decrement GATE_COPY_COUNT and update the result flags.
        bne     grfs_byte       ; Repeat at grfs_byte while the decremented count is nonzero.
        dec     GATE_COPY_ROWS  ; Decrement remaining scanlines in the current restore or copy run and update the result flags.
        beq     grfs_done       ; Take grfs_done when the preceding result was zero.
        ldb     #160            ; Set B to the native framebuffer stride in bytes.
        subb    GATE_RECT_WIDTH  ; Subtract copy rectangle width in framebuffer bytes from B.
        abx                     ; Apply the unsigned byte offset in B to X.
        clra                    ; Clear A and update the result flags.
        leau    d,u             ; Set U to U plus d for the next address.
        cmpu    #$C000          ; Compare U with exclusive upper bound of the PAR5 window; keep U intact.
        blo     grfs_row        ; Take grfs_row if the unsigned value is below exclusive upper bound of the PAR5 window.
        leau    -$2000,u        ; Set U to U plus -$2000 for the next address.
        inc     GATE_SHADOW_PAGE  ; Increment physical legacy shadow page currently selected through PAR5 and update the result flags.
        lda     GATE_SHADOW_PAGE  ; Read physical legacy shadow page currently selected through PAR5 into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        bra     grfs_row        ; Continue at grfs_row with the current register state.
grfs_done
        lda     #$34            ; Load physical page $34 for gameplay RAM into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        rts                     ; Return to the caller.
        endc

; === Subroutine ===
; Name: draw_enemy_stage
; Type: Subroutine
; Category: render
; Summary: Select the enemy frame and decode it into the compact actor stage.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: B direction; X destination; ENEMY_WORK selects slot
; Returns: Enemy pixels merged into the stage
; Clobbers: D, X, U, CC
; Reads: Enemy selector, sparse index and stream, stage pixels
; Writes: Stage pixels, selector scratch and PAR5
; Side effects: None
; Invariants: Compact stage stride is eight bytes; decoder restores page $34.
; Other entry points: None
; === End ===
draw_enemy_stage
        lbsr   enemy_frame_number  ; Call enemy_frame_number to combine enemy type, direction and animation into a sparse frame ordinal.
        bsr    sparse_enemy_stream  ; Call sparse_enemy_stream to resolve and map the indexed enemy sparse stream.
        lbsr    sparse_blit_stage  ; Call sparse_blit_stage to decode shared sparse commands using the compact stage stride.
        rts                     ; Return to the caller.

; player_draw_impl: draw the selected player stream into BACK.
;
; Inputs:
;   PLAYER_FACE - direction 0..3
;   PLAYER_ANIM - animation phase 0..3
;   X - destination framebuffer address
;
; Returns:
;   A, B, X, Y, U, CC - undefined
;
; Side effects:
;   Temporarily maps PAR5 to the indexed player stream and restores page $34.
; === Subroutine ===
; Name: player_draw_impl
; Type: Subroutine
; Category: state
; Summary: Draw the player frame indexed by facing and animation phase.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X framebuffer destination; PLAYER_FACE and PLAYER_ANIM are 0 through 3
; Returns: Selected frame merged into BACK
; Clobbers: D, X, Y, U, CC
; Reads: Player frame selectors, sparse stream and BACK pixel bytes
; Writes: Destination pixels and PAR5
; Side effects: None
; Invariants: PAR5 is restored to page $34 by sparse_blit_fb.
; Other entry points: None
; === End ===
player_draw_impl
        lda     PLAYER_FACE     ; Read facing direction used to choose the sparse player frame group into A.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        adda    PLAYER_ANIM     ; Add frame phase within the player's facing group to A.
        bsr    sparse_player_stream  ; Call sparse_player_stream to resolve and map the indexed player sparse stream.
        bsr    sparse_blit_fb   ; Call sparse_blit_fb to decode opaque runs and masked pixel pairs directly into a framebuffer.
        rts                     ; Return to the caller.

; Resolve A's always-mapped enemy index entry and map its stream page.
; @audit {"id":"sprite-index","kind":"index","symbol":"SPARSE_ENEMY_INDEX_ADDR","producer":"sparse-index","domain":"Frame ordinal; three bytes per frame, physical page plus big-endian stream address","encoding":"Map index page, fetch page/address, map payload page; packed offset is relocatable","bounds":[0,65535],"index_bytes":"gmc-bootstrap:SPARSE_ENEMY_INDEX_BYTES","index_page":"SPARSE_ENEMY_PAYLOAD_PAGE","stride":3,"mirrors":[["SPARSE_ENEMY_INDEX_ADDR","gmc-bootstrap:SPARSE_ENEMY_INDEX_ADDR"],["SPARSE_ENEMY_PAYLOAD_PAGE","gmc-bootstrap:SPARSE_ENEMY_PAYLOAD_PAGE"]]}
; === Subroutine ===
; Name: sparse_enemy_stream
; Type: Subroutine
; Category: render
; Summary: Resolve and map the indexed enemy sparse stream.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A frame ordinal; X destination to preserve
; Returns: U points at stream in the mapped PAR5 window
; Clobbers: D, U, CC
; Reads: Three-byte generated enemy index records
; Writes: GIME_PAR5
; Side effects: None
; Invariants: Caller consumes the mapped stream before restoring page $34.
; Other entry points: None
; === End ===
sparse_enemy_stream
        ldb     #3              ; Set the three-byte record stride before scaling the index.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
; @audit-use {"id": "sprite-index", "symbol": "SPARSE_ENEMY_INDEX_ADDR"}
        ldu     #SPARSE_ENEMY_INDEX_ADDR  ; Point U to SPARSE_ENEMY_INDEX_ADDR.
        leau    d,u             ; Set U to U plus d for the next address.
        lda     #SPARSE_ENEMY_PAYLOAD_PAGE  ; Load sparse enemy payload page into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        ldd     1,u             ; Read U+1 into D.
        pshs    d               ; Save D on the system stack across the next operation.
        lda     ,u              ; Read U into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        puls    u               ; Recover U from the system stack.
        rts                     ; Return to the caller.

; Resolve A's always-mapped player index entry and map its stream page.
; @audit {"id":"player-sprite-index","kind":"index","symbol":"SPARSE_PLAYER_INDEX_ADDR","producer":"sparse-index","domain":"Frame ordinal; three bytes per frame, physical page plus big-endian stream address","encoding":"Map index page, fetch page/address, map payload page; packed offset is relocatable","bounds":[0,65535],"index_bytes":"gmc-bootstrap:SPARSE_PLAYER_INDEX_BYTES","index_page":"SPARSE_PLAYER_PAYLOAD_PAGE","stride":3,"mirrors":[["SPARSE_PLAYER_INDEX_ADDR","gmc-bootstrap:SPARSE_PLAYER_INDEX_ADDR"],["SPARSE_PLAYER_PAYLOAD_PAGE","gmc-bootstrap:SPARSE_PLAYER_PAYLOAD_PAGE"]]}
; === Subroutine ===
; Name: sparse_player_stream
; Type: Subroutine
; Category: render
; Summary: Resolve and map the indexed player sparse stream.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A frame ordinal; X destination to preserve
; Returns: U points at stream in the mapped PAR5 window
; Clobbers: D, U, CC
; Reads: Three-byte generated player index records
; Writes: GIME_PAR5
; Side effects: None
; Invariants: Caller consumes the mapped stream before restoring page $34.
; Other entry points: None
; === End ===
sparse_player_stream
        ldb     #3              ; Set the three-byte record stride before scaling the index.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
; @audit-use {"id": "player-sprite-index", "symbol": "SPARSE_PLAYER_INDEX_ADDR"}
        ldu     #SPARSE_PLAYER_INDEX_ADDR  ; Point U to SPARSE_PLAYER_INDEX_ADDR.
        leau    d,u             ; Set U to U plus d for the next address.
        lda     #SPARSE_PLAYER_PAYLOAD_PAGE  ; Load sparse player payload page into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        ldd     1,u             ; Read U+1 into D.
        pshs    d               ; Save D on the system stack across the next operation.
        lda     ,u              ; Read U into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        puls    u               ; Recover U from the system stack.
        rts                     ; Return to the caller.

; Decode shared destination deltas into the mapped BACK framebuffer.
; === Subroutine ===
; Name: sparse_blit_fb
; Type: Subroutine
; Category: render
; Summary: Decode opaque runs and masked pixel pairs directly into a framebuffer.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: U mapped stream, X framebuffer origin
; Returns: X and U advanced; PAR5 restored at terminator
; Clobbers: D, X, Y, U, CC
; Reads: Sparse stream and destination bytes selected by masks
; Writes: Framebuffer pixels and GIME_PAR5
; Side effects: None
; Invariants: The generated stream bounds all destination writes.
; Other entry points: sparse_decode_done - The extended delta was zero; restore page $34 and return to the decoder caller.
; === End ===
sparse_blit_fb
        bra     sbf_delta       ; Run complete. Read the next destination delta.
; For partial runs, each pair supplies a preservation mask and the replacement pixel bits.
sbf_partial
        andb    #$7F            ; Remove the partial-run marker, retaining the number of masked bytes.
sbf_partial_byte
        lda     ,u+             ; Fetch the preservation mask and advance U to the replacement byte.
        anda    ,x              ; Keep only the destination pixel bits selected by the mask.
        ora     ,u+             ; Combine the preserved bits with the supplied replacement pixels.
        sta     ,x+             ; Write a byte from A to X in the sprite destination, advancing X by 1.
        decb                    ; Decrement B and update the result flags.
        bne     sbf_partial_byte  ; Repeat at sbf_partial_byte while the decremented count is nonzero.
; Each run begins with a destination delta. A marker byte introduces a 16-bit delta or the zero terminator.
sbf_delta
        ldb     ,u+             ; Read the next framebuffer destination delta or $FF escape.
        cmpb    #$FF            ; Compare B with $FF; keep B intact.
        beq     sbf_extended    ; Branch if the delta byte is the extended marker (Z set).
        abx                     ; Apply the unsigned byte offset in B to X.
sbf_command
        ldb     ,u+             ; Fetch the opaque length or high-bit-marked partial run count.
        bmi     sbf_partial     ; Branch if the run length byte has its high bit set (N set).
        cmpb    #5              ; Compare B with 5; keep B intact.
        beq     sbf_opaque5     ; Take sbf_opaque5 when B equals 5.
        cmpb    #4              ; Compare B with 4; keep B intact.
        blo     sbf_opaque_small  ; Take sbf_opaque_small if the unsigned value is below 4.
        beq     sbf_opaque4     ; Take sbf_opaque4 when the preceding result was zero.
        cmpb    #6              ; Compare B with 6; keep B intact.
        beq     sbf_opaque6     ; Take sbf_opaque6 when B equals 6.
sbf_opaque_byte
        lda     ,u+             ; Fetch a fully opaque packed pixel pair.
        sta     ,x+             ; Replace both destination pixels and advance to the next byte.
        decb                    ; Decrement B and update the result flags.
        bne     sbf_opaque_byte  ; Repeat at sbf_opaque_byte while the decremented count is nonzero.
        bra     sbf_delta       ; Run complete. Read the next destination delta.
sbf_opaque_small
        ; Measured gameplay favors lengths 1/3 over 2; keep length 5 first.
        cmpb    #2              ; Dispatch short opaque spans to specialized lengths one, two or three.
        blo     sbf_opaque1     ; Take sbf_opaque1 if the unsigned value is below 2.
        beq     sbf_opaque2     ; Take sbf_opaque2 when the preceding result was zero.
sbf_opaque3
        ldd     ,u++            ; Read the first two opaque bytes of the three-byte run.
        std     ,x++            ; Write the first four pixels before the shared final byte.
        bra     sbf_opaque1     ; Continue at sbf_opaque1 with the current register state.
sbf_opaque5
        pulu    d,y             ; Load the first four opaque bytes, then fall through to the final byte.
        std     ,x++            ; Write a word from D to X in the sprite destination, advancing X by 2.
        sty     ,x++            ; Write a word from Y to X in the sprite destination, advancing X by 2.
sbf_opaque1
        lda     ,u+             ; Read U in the sparse stream, advancing U by 1 into A.
        sta     ,x+             ; Write a byte from A to X in the sprite destination, advancing X by 1.
        bra     sbf_delta       ; Run complete. Read the next destination delta.
sbf_opaque6
        pulu    d,y             ; Load the first four opaque bytes, then fall through to the last word.
        std     ,x++            ; Write a word from D to X in the sprite destination, advancing X by 2.
        sty     ,x++            ; Write a word from Y to X in the sprite destination, advancing X by 2.
sbf_opaque2
        ldd     ,u++            ; Read U in the sparse stream, advancing U by 2 into D.
        std     ,x++            ; Write a word from D to X in the sprite destination, advancing X by 2.
        bra     sbf_delta       ; Run complete. Read the next destination delta.
sbf_opaque4
        pulu    d,y             ; Load all four opaque bytes without a count loop.
        std     ,x++            ; Write a word from D to X in the sprite destination, advancing X by 2.
        sty     ,x++            ; Write a word from Y to X in the sprite destination, advancing X by 2.
        bra     sbf_delta       ; Run complete. Read the next destination delta.
sbf_extended
        ldd     ,u++            ; Fetch the 16-bit framebuffer delta after the escape marker.
        beq     sparse_decode_done  ; Branch if the extended delta word is zero (Z set).
        leax    d,x             ; Set X to X plus d for the next address.
        leau    1,u             ; Skip the compact delta byte used only by the stage decoder.
        bra     sbf_command     ; Decode the run at the updated destination.

sparse_decode_done
        lda     #$34            ; Load physical page $34 for gameplay RAM into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        rts                     ; Return to the caller.

; Decode shared destination deltas into the 8-byte-wide actor stage.
; === Subroutine ===
; Name: sparse_blit_stage
; Type: Subroutine
; Category: render
; Summary: Decode shared sparse commands using the compact stage stride.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: U mapped stream, X compact stage origin
; Returns: X and U advanced; PAR5 restored at terminator
; Clobbers: D, X, U, CC
; Reads: Sparse stream and masked destination pixels
; Writes: Stage pixels and GIME_PAR5
; Side effects: None
; Invariants: Conversion reduces the framebuffer row skip by 152 bytes.
; Other entry points: None
; === End ===
sparse_blit_stage
; Convert the ordinary framebuffer delta to the compact stride when it contains a scanline step.
sbs_delta
        ldb     ,u+             ; Read the next shared destination delta or $FF escape.
        cmpb    #$FF            ; Compare B with $FF; keep B intact.
        beq     sbs_extended    ; Branch if the delta byte is the extended marker (Z set).
        bitb    #$80            ; Test B against $80 without storing the AND result.
        beq     sbs_add_delta   ; Take sbs_add_delta when the preceding result was zero.
        subb    #152            ; Convert a 160-byte row step to the eight-byte compact stage stride.
sbs_add_delta
        abx                     ; Apply the unsigned byte offset in B to X.
sbs_command
        ldb     ,u+             ; Fetch the opaque length or high-bit-marked partial run count.
        bmi     sbs_partial     ; Branch if the run length byte has its high bit set (N set).
sbs_opaque_byte
        lda     ,u+             ; Fetch a fully opaque packed pixel pair.
        sta     ,x+             ; Replace both staged pixels and advance to the next byte.
        decb                    ; Decrement B and update the result flags.
        bne     sbs_opaque_byte  ; Repeat at sbs_opaque_byte while the decremented count is nonzero.
        bra     sbs_delta       ; Run complete. Read the next destination delta.
sbs_partial
        andb    #$7F            ; Remove the partial-run marker, retaining the number of masked bytes.
sbs_partial_byte
        lda     ,u+             ; Fetch the preservation mask and advance U to the replacement byte.
        anda    ,x              ; Keep only the destination pixel bits selected by the mask.
        ora     ,u+             ; Combine the preserved bits with the supplied replacement pixels.
        sta     ,x+             ; Write a byte from A to X in the sprite destination, advancing X by 1.
        decb                    ; Decrement B and update the result flags.
        bne     sbs_partial_byte  ; Repeat at sbs_partial_byte while the decremented count is nonzero.
        bra     sbs_delta       ; Run complete. Read the next destination delta.
; Read the extended offset to detect termination, then use its separately encoded compact delta.
sbs_extended
        ldd     ,u++            ; Read the framebuffer delta word only to test for the zero terminator.
        beq     sparse_decode_done  ; Branch if the extended delta word is zero (Z set).
        ldb     ,u+             ; Read the dedicated compact delta after the nonzero framebuffer delta.
        abx                     ; Apply the unsigned byte offset in B to X.
        bra     sbs_command     ; Decode the run at the updated destination.

; === Subroutine ===
; Name: draw_vegetable_stage
; Type: Subroutine
; Category: render
; Summary: Select the stage vegetable and blend it onto the actor stage.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X compact stage destination; STAGE is the one-based stage counter
; Returns: Vegetable art merged into stage
; Clobbers: D, X, Y, U, CC
; Reads: STAGE, generated sparse index/stream or legacy vegetable sprite table
; Writes: Compact pixels, PAR5 in adaptive mode, and decode scratch
; Side effects: None
; Invariants: Stage zero selects the first image; late stages clamp to the last.
; Other entry points: None
; === End ===
draw_vegetable_stage
        ifne ADAPTIVE_RENDERING
        ; The existing page-$39 prefix is 2294+832+896 bytes. The builder
        ; checks this index placement before extending its boot stream.
; @audit {"id":"vegetable-stage-index","kind":"index","symbol":"VEGETABLE_SPARSE_INDEX","requires_symbol":"VEGETABLE_SPARSE_INDEX","producer":"vegetable-sparse","domain":"Stage0/1 selects frame0; stage2..18 selects frame1..17; stages19..255 clamp to17","encoding":"Three-byte page/address entries in the existing boot-expanded page39 payload; decoder restores page34","bounds":[40960,49151],"index_bytes":"VEGETABLE_SPARSE_INDEX_BYTES","index_page":"VEGETABLE_SPARSE_PAGE","stride":3}
; === Table ===
; Name: VEGETABLE_SPARSE_INDEX
; Type: Table
; Category: lookup
; Summary: Generated directory of 18 vegetable records in the page-$39 payload.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: draw_vegetable_stage
; Writes: None
; Side effects: None
; Invariants: 18 three-byte records share the page-$39 payload with the vegetable streams.
; === End ===
VEGETABLE_SPARSE_INDEX equ $AFB6
VEGETABLE_SPARSE_INDEX_BYTES equ 54
VEGETABLE_SPARSE_PAGE equ $39
        lda     STAGE           ; Read STAGE into A.
        beq     dvs_sparse_first  ; Take dvs_sparse_first when the preceding result was zero.
        deca                    ; Decrement A and update the result flags.
        cmpa    #18             ; Compare A with 18; keep A intact.
        blo     dvs_sparse_index  ; Take dvs_sparse_index if the unsigned value is below 18.
        lda     #17             ; Load 17 into A.
        bra     dvs_sparse_index  ; Continue at dvs_sparse_index with the current register state.
; Part zero can follow a stage-counter wrap. Use the same first frame selected for part one.
dvs_sparse_first
        clra                    ; Clear A and update the result flags.
dvs_sparse_index
        ldb     #3              ; Set the three-byte record stride before scaling the index.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
; @audit-use {"id":"vegetable-stage-index","symbol":"VEGETABLE_SPARSE_INDEX","requires_symbol":"VEGETABLE_SPARSE_INDEX"}
        ldu     #VEGETABLE_SPARSE_INDEX  ; Point U to generated directory of 18 vegetable records in the page-$39 payload.
        leau    d,u             ; Set U to U plus d for the next address.
        lda     #$39            ; Load $39 into A.
        sta     GIME_PAR5       ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        ldu     1,u             ; Read U+1 into U.
        lbra    sparse_blit_stage  ; Continue at sparse_blit_stage with the current register state.
        else
        pshs    x               ; Save X on the system stack across the next operation.
        lda     STAGE           ; Read STAGE into A.
        beq     dvs_first       ; Take dvs_first when the preceding result was zero.
        deca                    ; Decrement A and update the result flags.
        cmpa    #18             ; Compare A with 18; keep A intact.
        blo     dvs_indexed     ; Take dvs_indexed if the unsigned value is below 18.
        lda     #17             ; Load 17 into A.
dvs_indexed
        ldb     #SPRITE_SOURCE_SIZE  ; Load sprite source size into B.
        mul                     ; Multiply unsigned A by B, leaving the scaled offset in D.
        ldy     #vegetable_sprites  ; Point Y to legacy packed vegetable frame sequence.
        leay    d,y             ; Set Y to Y plus d for the next address.
        bra     dvs_draw        ; Continue at dvs_draw with the current register state.
dvs_first
        ldy     #vegetable_sprites  ; Point Y to legacy packed vegetable frame sequence.
dvs_draw
        puls    x               ; Recover X from the system stack.
        ldu     #sprite_attr0_pairs  ; Point U to palette expansion table for vegetable pixel pairs.
        ; Fall through to the compact vegetable painter.
        endc

; Expand one 64-byte 2bpp source into a compact 128-byte 4bpp surface.
; === Subroutine ===
; Name: blit_stage_sprite
; Type: Subroutine
; Category: render
; Summary: Expand packed two-bit source pixels into four-bit stage pixels.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Y source, U palette pair table, X stage destination
; Returns: 64 source bytes consumed, 128 destination bytes traversed
; Clobbers: D, X, Y, CC
; Reads: Packed art, nibble-to-pixel table and existing stage pixels
; Writes: Stage pixels and STAGE_COUNT, STAGE_SOURCE, STAGE_PIXEL
; Side effects: None
; Invariants: Zero palette nibbles preserve the existing destination pixel.
; Other entry points: None
; === End ===
blit_stage_sprite
        lda     #SPRITE_SOURCE_SIZE  ; Load sprite source size into A.
        sta     STAGE_COUNT     ; Store A in remaining packed source bytes in the legacy stage sprite decoder.
bss_source
        lda     ,y+             ; Read Y, advancing Y by 1 into A.
        sta     STAGE_SOURCE    ; Store A in STAGE_SOURCE.
        lsra                    ; Shift the packed value toward its low bits.
        lsra                    ; Shift the packed value toward its low bits.
        lsra                    ; Shift the packed value toward its low bits.
        lsra                    ; Shift the packed value toward its low bits.
        lda     a,u             ; Read U+A into A.
        bsr    merge_stage_pixel  ; Call merge_stage_pixel to merge a native pixel pair while preserving zero-valued nibbles.
        lda     STAGE_SOURCE    ; Read STAGE_SOURCE into A.
        anda    #$0F            ; Keep the bits of A selected by low-nibble mask.
        lda     a,u             ; Read U+A into A.
        bsr    merge_stage_pixel  ; Call merge_stage_pixel to merge a native pixel pair while preserving zero-valued nibbles.
        dec     STAGE_COUNT     ; Decrement remaining packed source bytes in the legacy stage sprite decoder and update the result flags.
        bne     bss_source      ; Repeat at bss_source while the decremented count is nonzero.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: merge_stage_pixel
; Type: Subroutine
; Category: render
; Summary: Merge a native pixel pair while preserving zero-valued nibbles.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A converted pixel pair; X destination
; Returns: X advances one byte
; Clobbers: B, X, CC
; Reads: A and destination pixels
; Writes: One stage byte and STAGE_PIXEL
; Side effects: None
; Invariants: Each nonzero nibble replaces only its corresponding pixel.
; Other entry points: None
; === End ===
merge_stage_pixel
        sta     STAGE_PIXEL     ; Store A in native palette pair held while computing a transparent merge mask.
        clrb                    ; Clear B and update the result flags.
        bita    #$F0            ; Test A against high-nibble mask or limit without storing the AND result.
        bne     msp_high        ; Take msp_high when the preceding result was nonzero.
        orb     #$F0            ; Set the indicated bits of B from high-nibble mask or limit.
msp_high
        bita    #$0F            ; Test A against low-nibble mask without storing the AND result.
        bne     msp_low         ; Take msp_low when the preceding result was nonzero.
        orb     #$0F            ; Set the indicated bits of B from low-nibble mask.
msp_low
        andb    ,x              ; Keep the bits of B selected by X.
        orb     STAGE_PIXEL     ; Set the indicated bits of B from native palette pair held while computing a transparent merge mask.
        stb     ,x+             ; Write a byte from B to X, advancing X by 1.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: capture_zone_bg
; Type: Subroutine
; Category: render
; Summary: Capture the clean nest base and rebuild its dormant-frame cache.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Mapped framebuffer contains the nest before actor/entity overlay
; Returns: Clean base and four cached frames available
; Clobbers: D, X, Y, U, CC
; Reads: Nest framebuffer rectangle, stage and preview state
; Writes: ENEMY_ZONE_BG, ENEMY_NEST_CACHE and staging scratch
; Side effects: None
; Invariants: The clean base is captured before composing a dormant frame.
; Other entry points: None
; === End ===
capture_zone_bg
        ldu     #ENEMY_ZONE_FB  ; Point U to top-left framebuffer byte of the full nest rectangle.
        ldx     #ENEMY_ZONE_BG  ; Point X to clean compact nest underlay with 32 rows of eight bytes each.
        lda     #ENEMY_ZONE_ROWS  ; Load enemy zone rows into A.
        sta     ENEMY_ROW       ; Store A in copy count or capture mode scratch for enemy background operations.
        lbsr    copy_fb_rows    ; Call copy_fb_rows to copy eight bytes per row from a strided framebuffer to packed storage.
        ; Fall through after capturing the complete clean nest underlay.

; Expand the four stage-selected dormant frames once when the authoritative
; nest background is captured. Animation frames then publish one native
; 16-by-16 rectangle without sparse decoding or a 16-by-32 rebuild.
; @audit {"id":"nest-background","kind":"background","symbol":"ENEMY_ZONE_BG","owner":"Enemy nest compositor","extent":"Clean base: ENEMY_ZONE_ROWS (32) x 8 = 256 bytes at ENEMY_ZONE_BG. Composed dormant cache: four 128-byte frames = 512 bytes at ENEMY_NEST_CACHE.","clean_source":"capture_zone_bg captures the actor-free nest base. build_enemy_nest_cache copies its lower 128 bytes and composes each dormant frame; composed cache pixels are not an actor-free save-under.","capture":["capture_zone_bg","build_enemy_nest_cache"],"restore":["compose_enemy_zone"],"draw":["compose_enemy_animation"],"validity":["ENTITY_CACHE_COLOR"],"invalidation":["colour_prepare_nest","roam_mark_underlay"],"publication":["framebuffer_capture_back"],"order":"Hydrate selected BACK metadata; restore affected actor closure; capture clean pixels; draw actors; publish metadata. Declaration, not control-flow proof.","overlap":"Closure restoration must remove overlapping actors before capture. A/B owner metadata follows the selected framebuffer, not the actor alone.","verifier":["scripts/verify_enemy_framebuffer.py"]}
; === Subroutine ===
; Name: build_enemy_nest_cache
; Type: Subroutine
; Category: copy
; Summary: Cache four dormant animation phases over copies of the clean lower nest.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: Clean ENEMY_ZONE_BG and current preview identity
; Returns: Four native dormant frames; incoming ENEMY_ANIM restored
; Clobbers: D, X, Y, U, CC
; Reads: Lower half of clean nest base and dormant enemy art
; Writes: ENEMY_NEST_CACHE, stage and selector scratch
; Side effects: None
; Invariants: Frames are 128 bytes each and stored in animation order.
; Other entry points: None
; === End ===
build_enemy_nest_cache
        lda     ENEMY_ANIM      ; Read shared two-bit enemy animation phase into A.
        pshs    a               ; Save A on the system stack across the next operation.
        clr     ENEMY_ANIM      ; Clear shared two-bit enemy animation phase and update the result flags.
        clr     ENEMY_WORK      ; Clear scratch count or remaining slot index for the current scan and update the result flags.
        ldu     #ENEMY_NEST_CACHE  ; Point U to four 128-byte dormant frames composed over the lower nest.
; Start each phase from the same clean lower nest. Cache its completed pixels, then advance the phase.
benc_frame
        pshs    u               ; Save U on the system stack across the next operation.
        ldx     #ENEMY_ZONE_BG+128  ; Point X to ENEMY_ZONE_BG+128.
        ldu     #ENEMY_ZONE_STAGE  ; Point U to compact 32-row nest staging surface over the shared actor workspace.
        bsr    copy_nest_128    ; Call copy_nest_128 to copy one packed 16-by-16 native rectangle.
        ldx     #ENEMY_ZONE_STAGE  ; Point X to compact 32-row nest staging surface over the shared actor workspace.
        ldb     #0              ; Load 0 into B.
        lbsr    draw_enemy_stage  ; Call draw_enemy_stage to select the enemy frame and decode it into the compact actor stage.
        puls    u               ; Recover U from the system stack.
        ldx     #ENEMY_ZONE_STAGE  ; Point X to compact 32-row nest staging surface over the shared actor workspace.
        bsr    copy_nest_128    ; Call copy_nest_128 to copy one packed 16-by-16 native rectangle.
        inc     ENEMY_ANIM      ; Increment shared two-bit enemy animation phase and update the result flags.
        lda     ENEMY_ANIM      ; Read shared two-bit enemy animation phase into A.
        cmpa    #4              ; Compare A with 4; keep A intact.
        blo     benc_frame      ; Take benc_frame if the unsigned value is below 4.
        puls    a               ; Recover A from the system stack.
        sta     ENEMY_ANIM      ; Store A in shared two-bit enemy animation phase.
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: copy_nest_128
; Type: Subroutine
; Category: copy
; Summary: Copy one packed 16-by-16 native rectangle.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X source, U destination
; Returns: X and U advance 128 bytes
; Clobbers: D, X, Y, U, CC
; Reads: 128 contiguous bytes at X
; Writes: 128 contiguous bytes at U
; Side effects: None
; Invariants: Falls through to bnc_copy with Y set to 64 words.
; Other entry points: None
; === End ===
copy_nest_128
        ldy     #64             ; Use Y to count 64 iterations.
; === Subroutine ===
; Name: bnc_copy
; Type: Subroutine
; Category: copy
; Summary: Copy the requested count of contiguous native words.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X source, U destination, Y positive word count
; Returns: X and U advanced, Y zero
; Clobbers: D, X, Y, U, CC
; Reads: Y words at X
; Writes: Y words at U
; Side effects: None
; Invariants: Y counts words, not bytes.
; Other entry points: None
; === End ===
bnc_copy
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     bnc_copy        ; Repeat while Y still counts work.
        rts                     ; Return after completing the bounded transfer.

; Resident main.s aliases these immutable bytes at the fixed tail address
; $17A0. Keep this block below the shared ACTOR_STAGE at $1800.
; === Subroutine ===
; Name: copy_native_row
; Type: Subroutine
; Category: copy
; Summary: Copy one eight-byte row of native packed pixels.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: X source, U destination
; Returns: X and U advance eight bytes
; Clobbers: D, X, U, CC
; Reads: Eight bytes at X
; Writes: Eight bytes at U
; Side effects: None
; Invariants: Four word transfers span one 16-pixel row.
; Other entry points: None
; === End ===
copy_native_row
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        ldd     ,x++            ; Read X, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U, advancing U by 2.
        rts                     ; Return after completing the bounded transfer.

        ifne    PERSISTENT_FB
        zmb     $17A0-*         ; Pad to the fixed resident object-table base at $17A0.
        endc
; === Table ===
; Name: object_mask_lut
; Type: Table
; Category: lookup
; Summary: Nibble-indexed preservation masks for expanding 2bpp object art to native 4bpp pixels.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Resident sparse object painting
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
object_mask_lut
        fcb     $FF,$F0,$F0,$F0,$0F,$00,$00,$00  ; Emit the next entries in index order.
        fcb     $0F,$00,$00,$00,$0F,$00,$00,$00  ; Emit the next entries in index order.
; === Table ===
; Name: object_red_lut
; Type: Table
; Category: lookup
; Summary: Nibble-indexed native red object pixel pairs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Resident sparse object painting
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
object_red_lut
        fcb     $00,$00,$01,$04,$00,$00,$01,$04  ; Emit the next entries in index order.
        fcb     $10,$10,$11,$14,$40,$40,$41,$44  ; Emit the next entries in index order.
; === Table ===
; Name: object_yellow_lut
; Type: Table
; Category: lookup
; Summary: Nibble-indexed native yellow object pixel pairs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Resident sparse object painting
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
object_yellow_lut
        fcb     $00,$00,$02,$04,$00,$00,$02,$04  ; Emit the next entries in index order.
        fcb     $20,$20,$22,$24,$40,$40,$42,$44  ; Emit the next entries in index order.
; === Table ===
; Name: object_blue_lut
; Type: Table
; Category: lookup
; Summary: Nibble-indexed native blue object pixel pairs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Resident sparse object painting
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
object_blue_lut
        fcb     $00,$00,$03,$04,$00,$00,$03,$04  ; Emit the next entries in index order.
        fcb     $30,$30,$33,$34,$40,$40,$43,$44  ; Emit the next entries in index order.
; === Table ===
; Name: object_skull_lut
; Type: Table
; Category: lookup
; Summary: Nibble-indexed native skull pixel pairs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Resident sparse object painting
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
object_skull_lut
        fcb     $00,$00,$06,$06,$00,$00,$06,$06  ; Emit the next entries in index order.
        fcb     $60,$60,$66,$66,$60,$60,$66,$66  ; Emit the next entries in index order.

; === Subroutine ===
; Name: framebuffer_back_meta
; Type: Subroutine
; Category: framebuffer
; Summary: Return the metadata record belonging to the current BACK owner.
; Deep dive: framebuffer-publication
; Arguments: FB_BACK_ID selects A or B
; Returns: U points to FB_META_A or FB_META_B
; Clobbers: U, CC
; Reads: FB_BACK_ID
; Writes: None
; Side effects: None
; Invariants: Zero selects A; nonzero selects B.
; Other entry points: None
; === End ===
framebuffer_back_meta
        ldu     #FB_META_A      ; Point U to owner A's 256-byte restoration and damage ledger.
        tst     FB_BACK_ID      ; Test logical BACK owner byte, adjacent to PENDING without modifying it.
        beq     fbm_done        ; Take fbm_done when logical BACK owner byte, adjacent to PENDING is zero.
        ldu     #FB_META_B      ; Point U to owner B's 256-byte restoration and damage ledger.
fbm_done
        rts                     ; Return to the caller.

enemy_runtime_end
        end
