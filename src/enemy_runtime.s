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

        jmp     enemy_init_impl
        jmp     enemy_tick_impl
        jmp     enemy_release_impl
        jmp     enemy_collect_impl
        jmp     player_compose_impl
        jmp     gate_compose_impl
        jmp     player_draw_impl
        jmp     enemy_render_impl
        jmp     frame_render_impl
        jmp     framebuffer_init_impl
        jmp     framebuffer_irq_impl
        jmp     sparse_blit_fb
        jmp     build_enemy_nest_cache

ENEMY_ANIM     equ $0054
ENEMY_TIMER    equ $0055
ENEMY_ACTIVE   equ $0058
ENEMY_RELEASED equ $0059
VEG_STATE      equ $005A
FREEZE_TIMER   equ $005B
ENEMY_WORK     equ $005D
ENEMY_PTR      equ $005E
ENEMY_NEST_DIRTY equ $0060
ENEMY_MOVE     equ $0061
ENEMY_DEATH_LATCH equ $0062
; @audit {"id":"enemy-copy-row","kind":"scratch","symbol":"ENEMY_ROW","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy renderer","lifetime":"Owned by the current copy operation: full-copy row counter; horizontal width then extra-byte flag; vertical packed row advance. No caller retains it after that operation.","initialization":"Selected full/horizontal/vertical capture initializes before use","clobbers":"roam_ring_slot and roam_bg_address preserve this byte; rub_columns reads the flag without changing it. Other render operations may overwrite it after capture returns."}
ENEMY_ROW      equ $0063
BOX_TIMER      equ $004A
BOX_INDEX      equ $004B
BOX_PHASE      equ $004C
STAGE_COUNT    equ $0064
STAGE_PIXEL    equ $0065
STAGE_SOURCE   equ $0066
PLAYER_BG_VALID equ $006A       ; PLAYER_BG_PTR contains restorable pixels
PLAYER_TICK_PENDING equ $006B
PLAYER_OLD_FB   equ $0067
PLAYER_DX       equ $006C
PLAYER_DY       equ $006D
PLAYER_ROW      equ $006E
GATE_COMPOSE_MODE equ $006F
GATE_RECT_FB    equ $0070
GATE_RECT_WIDTH equ $0072
GATE_RECT_ROWS  equ $0073
GATE_START_X    equ $0074
GATE_START_Y    equ $0075
GATE_END_X      equ $0076
GATE_END_Y      equ $0077
GATE_SHADOW_PAGE equ $0078
; @audit {"id":"capture-direction-count","kind":"scratch","symbol":"GATE_COPY_COUNT","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy foreground renderer","lifetime":"Capture entry stores signed displacement high byte through roam_ring_slot; horizontal setup replaces it with physical column through roam_bg_address. Other copy operations later reuse it as a count.","initialization":"Each selected capture or restore path initializes before use","clobbers":"roam_ring_slot and roam_bg_address preserve this byte; no caller retains its value after the owning capture operation."}
GATE_COPY_COUNT equ $0079
; @audit {"id":"restore-row-count","kind":"scratch","symbol":"GATE_COPY_ROWS","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy renderer","lifetime":"Row-run count during restore/copy; wrapped restore invokes two bounded runs.","initialization":"Consuming loop writes count before reading","clobbers":"Copy/render callers must not retain this counter across callee execution"}
GATE_COPY_ROWS  equ $007A
GATE_WORK_ID    equ $007B
ENEMY_CANDIDATE equ $007C
ENEMY_REVERSE   equ $007D
ENEMY_ROAMING   equ $007E
RENDER_FLAGS    equ $007F
RENDER_FLAGS2   equ $0080
RENDER_BOX_INDEX equ $0081
RENDER_BOX_COLOR equ $0082
RENDER_LETTER_X equ $0083
RENDER_LETTER_Y equ $0084
RENDER_LETTER_COLOR equ $0085
ENEMY_OLD_VALID equ $0086
ENEMY_RENDER_FLAGS equ $0087
RENDER_GATE_ID  equ $0088
RENDER_GATE_MODE equ $0089
RENDER_GATE2_ID equ $008A
RENDER_GATE2_MODE equ $008B
RENDER_ZONE_Y   equ $008C
RENDER_GATE_STYLE equ $008D
RENDER_GATE2_STYLE equ $008E
FB_FRONT_ID    equ $008F
FB_BACK_ID     equ $0090
FB_RENDER_PENDING equ $0091
FB_COMMIT_SEQ  equ $0092
FB_SIM_SEQ     equ $0094
FB_MISSED_COMMIT equ $0096
FB_RENDER_ACTIVE equ $0098
FB_WRITE_FRONT_FAULT equ $0099
FB_INIT_STATE  equ $009A
ENEMY_CAPTURE_DIRTY equ $009B
; Mirrored page-$34 state.  $A89C is reserved between the ring bytes and
; framebuffer ledgers; keep it separate from direct-page RING_BASE ($009E).
; @audit {"id":"entity-cache-colour","kind":"scratch","symbol":"ENTITY_CACHE_COLOR","width":1,"mapping":"physical-page-34","phases":["foreground"],"owner":"entity colour cache","lifetime":"Persistent across render calls until recolour invalidation, separate from direct-page ring pointer.","initialization":"colour_prepare_nest compares and updates colour validity","clobbers":"Caller must not retain contents across the named owner operation."}
ENTITY_CACHE_COLOR equ $A89C       ; shared sparse-cache colour validity
; Isolated BUG086 fit candidate: enemy state0 bit0 active, bits4..6 type0..7.
ENEMY_NORMAL_CURSOR equ $A89D
ENEMY_PENDING_TYPE equ $A89E
ENEMY_CACHE_TYPE equ $A89F
ENEMY_CACHE_GUARD_HELPER equ $A8A0
ENEMY_NORMAL_HELPER equ $A8AC
ENEMY_PREVIEW_HELPER equ $A8C5
ENEMY_FRAME_NUMBER equ $A8D2
efn_normal equ ENEMY_NORMAL_HELPER
efn_preview equ ENEMY_PREVIEW_HELPER
efn_cache_guard equ ENEMY_CACHE_GUARD_HELPER
enemy_frame_number equ ENEMY_FRAME_NUMBER

RING_PHASE     equ $009C
; @audit {"id":"capture-row-phase","kind":"scratch","symbol":"RING_ROW","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy foreground renderer","lifetime":"Capture horizontal setup uses exposed column then row index; vertical capture uses packed row nibble advancing by $10. Restore uses unpacked row index. Each operation initializes its own representation.","initialization":"Each selected capture or restore path initializes before use","clobbers":"Capture callees roam_bg_address, rub_columns and roam_capture_ring_row preserve this byte; owning capture/restore loops update it. It is not retained between operations."}
RING_ROW       equ $009D
; @audit {"id":"ring-base","kind":"scratch","symbol":"RING_BASE","width":2,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"enemy background renderer","lifetime":"Pointer lives across ring row capture/restore; dispatch also reuses both bytes. $009F is not free.","initialization":"roam_bg_address and row-copy setup assign the pointer before use","clobbers":"Caller must not retain contents across the named owner operation."}
RING_BASE      equ $009E
INITIAL_ENTRY_STATE equ $00A0
PLAYER_VISIBLE_ROWS equ $00A1
ENTRY_INACTIVE equ 0
ENTRY_WAIT_STAGE equ 1
ENTRY_WALKOUT equ 2
ENTRY_OFFSCREEN equ 3
ENTRY_MAZE_ENTRY equ 4
PLAYER_BG_PTR  equ $00A2        ; selected A/B player save-under buffer
GATE_ID         equ $0013
GATE_X          equ $0014
GATE_Y          equ $0015
GATE_ANIM_ID    equ $0019
TEST_X          equ $0010
TEST_Y          equ $0011
HUD_X           equ $0027
HUD_Y           equ $0028
HUD_COLOR       equ $0029
PLAYER_CELL_X  equ $0009
PLAYER_CELL_Y  equ $000A
PLAYER_FB      equ $000B
PLAYER_DIR     equ $0006
PLAYER_FACE    equ $0007
PLAYER_WANT    equ $000F
PLAYER_ANIM    equ $004F
DEATH_STATE    equ $004D
DEATH_FRAME    equ $004E
PICKUP_TIMER   equ $0051
PLAYER_ERASED equ $0069
SCORE_BCD      equ $001D
HIGH_BCD       equ $0020
STAGE          equ $0024
ENTITY_COUNT   equ $0032
ENTITY_PTR     equ $003E
ENTITY_X       equ $0036
ENTITY_Y       equ $0037
RNG_STATE      equ $0034
LAST_FRAME     equ $0000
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

ENTITY_TABLE   equ $A380
PLAYER_BG      equ $A300
ACTOR_STAGE    equ $1800        ; always-mapped low-RAM sparse decode surface
PLAYER_STAGE   equ ACTOR_STAGE
PLAYER_OLD_STAGE equ ACTOR_STAGE+128
ENTITY_SKULL   equ 1
ENEMY_TABLE    equ $A470
GATE_STATE     equ $A240
ENEMY_ZONE_BG  equ $A490
ENEMY_NEST_CACHE equ $AD80      ; four native dormant frames, 4 * 128 bytes
ENEMY_ZONE_STAGE equ ACTOR_STAGE
ENEMY_BG_BASE  equ $A690
ENEMY_OLD_FB   equ $A890
ENEMY_BG_RING  equ $A898        ; packed row/column phase for current BACK
FB_META_A      equ $A900        ; 256-byte A ownership/damage ledger
FB_META_B      equ $AA00        ; 256-byte B ownership/damage ledger
PLAYER_BG_B    equ $AB00        ; B-side player restoration bytes
ENEMY_BG_B     equ $AB80        ; four B-side enemy restoration buffers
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
SPARSE_ENEMY_INDEX_ADDR equ $A000
SPARSE_PLAYER_INDEX_ADDR equ $A000

; Record: active, framebuffer pointer, pixel phase, cell x, cell y,
; saved-background valid, selected direction.
enemy_init_impl
        lbsr    reset_enemy_state
        lda     ENEMY_RENDER_FLAGS
        ora     #ERF_INIT|ERF_DIRTY
        sta     ENEMY_RENDER_FLAGS
        rts

enemy_release_impl
        tst     DEATH_STATE
        bne     er_done
        lda     ENEMY_ACTIVE
        cmpa    #4
        bhs     er_done
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
er_find
        tst     ,x
        beq     er_use
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     er_find
        rts
er_use
        lda     ENEMY_PENDING_TYPE
        bpl     er_kind_ready
        lbsr    efn_normal
        inc     ENEMY_NORMAL_CURSOR
er_kind_ready
        lsla
        lsla
        lsla
        lsla
        inca
        sta     ,x
        coma
        sta     ENEMY_PENDING_TYPE
        ldd     #ENEMY_FB
        std     1,x
        clr     3,x
        lda     #12
        sta     4,x
        sta     5,x
        clr     6,x
        clr     7,x              ; verified den exit begins North
        inc     ENEMY_ACTIVE
        inc     ENEMY_RELEASED
        inc     ENEMY_NEST_DIRTY
        lda     ENEMY_RENDER_FLAGS
        ora     #ERF_DIRTY|ERF_NEST
        sta     ENEMY_RENDER_FLAGS
        lda     ENEMY_ACTIVE
        cmpa    #4
        bne     er_done
        lda     #1
        sta     VEG_STATE
er_done
        rts

enemy_tick_impl
        lda     ENEMY_RENDER_FLAGS
        bita    #ERF_DIRTY
        bne     et_snapshot_ready
        lbsr    roam_snapshot_old
et_snapshot_ready
        lda     DEATH_STATE
        beq     et_alive
        tst     ENEMY_DEATH_LATCH
        bne     et_death_animate
et_begin_death
        clr     ENEMY_MOVE
        lbsr    reset_enemy_state
        lda     #1
        sta     ENEMY_DEATH_LATCH
        inc     ENEMY_NEST_DIRTY
        lda     ENEMY_RENDER_FLAGS
        ora     #ERF_DIRTY|ERF_NEST
        sta     ENEMY_RENDER_FLAGS
        rts
et_death_animate
        ; Death suppresses releases and active movement, but the newly reset
        ; dormant pattern continues its normal four-frame animation.
        clr     ENEMY_MOVE
        bra     et_animation_timer
et_alive
        clr     ENEMY_DEATH_LATCH
        ; Collision is independent of movement and animation dirtiness. This
        ; keeps enemies stopped at the first decision point collidable.
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
et_contact_scan
        tst     ,x
        beq     et_contact_scan_next
        lbsr    enemy_player_contact
        lbcs    et_player_death
et_contact_scan_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     et_contact_scan
        ; Advance cheap timers first. Full compositing is required only when
        ; an actor moves, the shared animation changes, or external state
        ; marks the den/vegetable layer dirty.
        clr     ENEMY_MOVE
et_animation_timer
        dec     ENEMY_TIMER
        bne     et_freeze_timer
        lda     #8
        sta     ENEMY_TIMER
        inc     ENEMY_ANIM
        lda     ENEMY_ANIM
        anda    #3
        sta     ENEMY_ANIM
        tst     ENEMY_NEST_DIRTY
        bne     et_freeze_timer
        inc     ENEMY_NEST_DIRTY
        lda     ENEMY_RENDER_FLAGS
        ; Sprite animation is visual work even when movement is paused.
        ora     #ERF_NEST_ANIM|ERF_DIRTY
        sta     ENEMY_RENDER_FLAGS
et_freeze_timer
        tst     DEATH_STATE
        bne     et_render_test
et_find_movement
        jsr     $A3C5           ; elapsed first, then approved freeze/admission gate
        beq     et_render_test
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
et_move_scan
        tst     ,x
        beq     et_move_next
        lda     7,x
        cmpa    #DIR_NONE
        beq     et_move_next
        lda     ENEMY_MOVE
        ora     #ERF_DIRTY
        tst     6,x
        bne     et_mark_move
        ora     #ERF_NEST
et_mark_move
        sta     ENEMY_MOVE
et_move_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     et_move_scan
et_render_test
        tst     ENEMY_NEST_DIRTY
        bne     et_update
        tst     ENEMY_MOVE
        bne     et_update
        rts

et_update
        tst     ENEMY_MOVE
        lbeq    et_compose
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
et_update_loop
        tst     ,x
        beq     et_update_next
        lda     7,x
        beq     et_step_north
        cmpa    #1
        beq     et_step_east
        cmpa    #2
        beq     et_step_south
        ldd     1,x
        subd    #1
        bra     et_store_step
et_step_north
        ldd     1,x
        subd    #320
        bra     et_store_step
et_step_east
        ldd     1,x
        addd    #1
        bra     et_store_step
et_step_south
        ldd     1,x
        addd    #320
et_store_step
        std     1,x
        inc     3,x
        lda     3,x
        cmpa    #4
        blo     et_contact
        clr     3,x
        lda     7,x
        beq     et_arrive_north
        cmpa    #1
        beq     et_arrive_east
        cmpa    #2
        beq     et_arrive_south
        dec     4,x
        bra     et_choose_arrival
et_arrive_north
        dec     5,x
        bra     et_choose_arrival
et_arrive_east
        inc     4,x
        bra     et_choose_arrival
et_arrive_south
        inc     5,x
et_choose_arrival
        lbsr    enemy_choose_direction
        lda     ENEMY_WORK
        pshs    a,x
        lbsr    enemy_skull_test
        puls    a,x
        sta     ENEMY_WORK
        tst     ,x
        beq     et_update_next
et_contact
        bra     et_update_next
et_player_death
        lda     #1
        sta     DEATH_STATE
        lda     #DIR_NONE
        sta     PLAYER_DIR
        sta     PLAYER_WANT
        lbra    et_begin_death
et_update_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     et_update_loop
et_compose
et_finish
        lda     ENEMY_RENDER_FLAGS
        ora     ENEMY_MOVE
        sta     ENEMY_RENDER_FLAGS
        rts

; Consume gameplay-owned enemy intents after all state mutation for this Vbord.
enemy_render_impl
        lda     ENEMY_RENDER_FLAGS
        bita    #ERF_INIT
        beq     eri_refresh
        ; ERF_INIT is consumed by the pre-entity stage hook. Never capture an
        ; ordinary framebuffer here because draw_entities may already be live.
        anda    #$FE
        sta     ENEMY_RENDER_FLAGS
eri_refresh
        ; RF_ENTITIES restores every recorded footprint, including a cleared
        ; skull record whose coordinates remain in the table. The stage hook
        ; captured ENEMY_ZONE_BG before entities were drawn, so a zone refresh
        ; must not copy live framebuffer pixels back into that clean base.
eri_dirty
        lda     ENEMY_RENDER_FLAGS
        bita    #ERF_DIRTY|ERF_NEST|ERF_NEST_ANIM
        beq     eri_done
        ifne    PERSISTENT_FB
        bita    #ERF_NEST
        bne     eri_nest
        bita    #ERF_NEST_ANIM
        beq     eri_finish
eri_nest_anim
        lbsr    nest_active_in_zone
        bcs     eri_nest
        lbsr    compose_enemy_animation
        bra     eri_finish
eri_nest
        lbsr    compose_enemy_zone
eri_finish
        else
        lbsr    roam_prepare_shadow
        tst     ENEMY_NEST_DIRTY
        beq     eri_finish
        lbsr    compose_enemy_zone
eri_finish
        lbsr    roam_finish_shadow
        endc
        clr     ENEMY_NEST_DIRTY
eri_done
        clr     ENEMY_RENDER_FLAGS
        rts

; Single framebuffer owner for the completed Vbord state.
        ifne ADAPTIVE_RENDERING
frame_render_impl
        jmp AD_RENDER_EXEC
        fill $12,$09FD-*
        includebin "ladybug-adaptive-mapped.bin"
        else
frame_render_impl
        ifne    PERSISTENT_FB
        lbsr    framebuffer_prepare_back
        bcs    fri_abort
        tst     FB_INIT_STATE
        beq     fri_render
        clr     ENEMY_CAPTURE_DIRTY
        lbsr    colour_prepare_nest
        lbsr    actor_closure_restore
        lbsr    framebuffer_queue_damage
        bsr    framebuffer_project_damage
        lbsr    roam_mark_underlay
        bcs     fri_actor_closure
        else
        lbsr    framebuffer_begin_fallback
        endc
fri_render
        lbsr    frame_render_background
        ifne    PERSISTENT_FB
fri_actor_closure
        ifne COMPLETE_PROFILE
        lda     RENDER_FLAGS
        anda    #RF_STAGE
        jsr     skull_render_back
        endc
        lbsr    actor_closure_draw
        endc
        ifne    PERSISTENT_FB
        lbsr    framebuffer_finish_back
        else
        lbsr    framebuffer_finish_fallback
        endc
        clr     RENDER_FLAGS
        clr     RENDER_FLAGS2
        clr     RENDER_GATE_ID
        clr     RENDER_GATE2_ID
        clr     PLAYER_ERASED
        rts
fri_abort
        clr     FB_RENDER_ACTIVE
        rts

; Project one persistent-damage record without consuming the current epoch's
; intents. The record contains exact affected coverage, while each drawing
; routine reads the latest frozen logical state.
framebuffer_project_damage
        lbsr    framebuffer_back_meta
        ; A stage rebuild owns the whole BACK surface and invalidates cache
        ; geometry.  Discard older pending work before any cache/gate consumer;
        ; the current RF_STAGE is still queued to the other owner normally.
        lda     RENDER_FLAGS
        bita    #RF_STAGE
        beq     fbpd_damage
        clr     FBM_DAMAGE,u
        andcc   #$FE
        rts
fbpd_damage
        tst     FBM_DAMAGE,u
        lbeq    fbpd_generic
        ; Coalesce an obsolete matching final before replaying any other
        ; pending coverage; a historical diagonal must never replace it.
        tst     RENDER_GATE_MODE
        beq     fbpd_project_gate
        lda     RENDER_GATE_ID
        beq     fbpd_project_gate
        cmpa    FBM_PENDING_INTENTS+9,u
        bne     fbpd_second_gate
        clr     FBM_PENDING_INTENTS+9,u
        clr     FBM_PENDING_INTENTS+10,u
        ; Byte 13 is RENDER_ZONE_Y; primary style is byte 14.
        clr     FBM_PENDING_INTENTS+14,u
        bra     fbpd_save_current
fbpd_second_gate
        cmpa    FBM_PENDING_INTENTS+11,u
        bne     fbpd_project_gate
        clr     FBM_PENDING_INTENTS+11,u
        clr     FBM_PENDING_INTENTS+12,u
        ; Secondary style follows the secondary mode at byte 15.
        clr     FBM_PENDING_INTENTS+15,u
fbpd_project_gate
        jsr     framebuffer_project_gate_only
        bcs     fbpd_save_current
        rts
fbpd_save_current
        lda     PLAYER_ERASED
        pshs    a
        clr     PLAYER_ERASED
        ldd     PLAYER_CELL_X
        pshs    d
        ldx     #RENDER_FLAGS
        ldb     #16
fbpd_save
        lda     ,x+
        pshs    a
        decb
        bne     fbpd_save
        leau    FBM_PENDING_INTENTS,u
        ldx     #RENDER_FLAGS
        ldb     #16
fbpd_load
        lda     ,u+
        sta     ,x+
        decb
        bne     fbpd_load
        ldd     ,u
        std     PLAYER_CELL_X
        bsr     roam_mark_underlay
        lbsr    framebuffer_back_meta
        clr     FBM_DAMAGE,u
        lbsr    frame_render_background
        ldx     #RENDER_GATE2_STYLE
        ldb     #16
fbpd_restore
        puls    a
        sta     ,x
        leax    -1,x
        decb
        bne     fbpd_restore
        puls    d
        std     PLAYER_CELL_X
        puls    a
        sta     PLAYER_ERASED
fbpd_generic
        andcc   #$FE
fbpd_done
        rts

; Queue this epoch's persistent coverage for the buffer not currently being
; rendered. Actor/popup/death state is buffer-local and is excluded here.
framebuffer_queue_damage
        ldu     #FB_META_B
        tst     FB_BACK_ID
        beq     fbqd_meta
        ldu     #FB_META_A
fbqd_meta
        leau    FBM_PENDING_INTENTS,u
        ldx     #RENDER_FLAGS
        ldb     #16
fbqd_copy
        lda     ,x+
        sta     ,u+
        decb
        bne     fbqd_copy
        ldd     PLAYER_CELL_X
        std     ,u
        leau    -16,u
        lda     ,u
        anda    #RF_HUD|RF_LIVES|RF_ENTITIES|RF_BOX|RF_DOT|RF_STAGE
        sta     ,u
        lda     1,u
        anda    #RF2_MULTIPLIER|RF2_LETTER|RF2_PERIM_RESET|RF2_COLOUR
        sta     1,u
        lda     ENEMY_RENDER_FLAGS
        anda    #ERF_NEST|ERF_NEST_ANIM
        sta     8,u
        clr     FBM_DAMAGE-FBM_PENDING_INTENTS,u
        lda     ,u
        ora     1,u
        ora     8,u
        ora     9,u              ; RENDER_GATE_ID
        ora     11,u             ; RENDER_GATE2_ID
        beq     fbqd_done
        inc     FBM_DAMAGE-FBM_PENDING_INTENTS,u
fbqd_done
        rts

        endc

; Any projected layer that can intersect a roaming footprint invalidates strip
; reuse for this BACK transaction. HUD, lives, and perimeter never intersect.
roam_mark_underlay
        pshs    cc
        lda     RENDER_FLAGS
        anda    #RF_ENTITIES|RF_DOT|RF_STAGE
        bne     rmu_dirty
        lda     ENEMY_RENDER_FLAGS
        anda    #ERF_INIT|ERF_ZONE_REFRESH|ERF_NEST
        beq     rmu_done
rmu_dirty
        lda     #$FF
        sta     ENEMY_CAPTURE_DIRTY
rmu_done
        puls    cc
        rts

; Prepare colour-only nest ownership and roaming save-under dirtiness before
; actor closure captures any destination.  Current and pending colour intents
; share the latest logical entity table; an upper live bonus requires the
; conservative full nest compositor and all-slot capture fallback.
colour_prepare_nest
        ; Full stage construction and broad entity cleanup own all structural
        ; pixels.  Their precedence excludes a stale colour-only decision.
        lda     RENDER_FLAGS
        bita    #RF_STAGE|RF_ENTITIES
        bne     cpn_done
        lda     RENDER_FLAGS2
        bita    #RF2_COLOUR
        bne     cpn_colour
        lbsr    framebuffer_back_meta
        tst     FBM_DAMAGE,u
        beq     cpn_done
        lda     FBM_PENDING_INTENTS+1,u
        bita    #RF2_COLOUR
        beq     cpn_done
cpn_colour
        bsr    colour_has_upper_bonus
        bcc     colour_mark_roaming
cpn_full_nest
        lda     #$FF
        sta     ENEMY_CAPTURE_DIRTY
        ; Queued upper colour work already owns ERF_NEST. Do not promote it
        ; into current intents unless current colour work also requires it.
        lda     RENDER_FLAGS2
        bita    #RF2_COLOUR
        beq     cpn_done
        lda     ENEMY_RENDER_FLAGS
        ora     #ERF_NEST
        sta     ENEMY_RENDER_FLAGS
cpn_done
        rts

; Return carry set when a live, non-skull bonus occupies the clipped upper
; nest cell (12,10).  This scan is logical-state only and does not inspect FB.
colour_has_upper_bonus
        ldx     #ENTITY_TABLE
        lda     ENTITY_COUNT
        beq     chub_no
        sta     ENEMY_WORK
chub_loop
        lda     2,x
        beq     chub_next
        cmpa    #ENTITY_SKULL
        beq     chub_next
        ldd     ,x
        cmpd    #$0C0A
        beq     chub_yes
chub_next
        leax    4,x
        dec     ENEMY_WORK
        bne     chub_loop
chub_no
        andcc   #$FE
        rts
chub_yes
        orcc    #$01
        rts

; Union per-slot full-capture bits for valid roaming actors in the bounded
; cell neighbourhood of every live bonus.  A cell-neighbour test includes the
; actor's sub-cell phase and is conservative without forcing all four slots.
colour_mark_roaming
        lda     ENTITY_COUNT
        beq     cmr_done
        sta     GATE_WORK_ID
        ldx     #ENTITY_TABLE
cmr_entity
        stx     ENTITY_PTR
        lda     2,x
        beq     cmr_entity_next
        cmpa    #ENTITY_SKULL
        beq     cmr_entity_next
        ; Existing rectangle predicate includes actor cells [a-2,a+1].
        ; Bounds [e-1,e] therefore select exactly |a-e| <= 2 per axis.
        ; Legal bonus coordinates are positive; preserve the outer slot
        ; counter in GATE_WORK_ID, not the helper's GATE_COPY_COUNT scratch.
        ldd     ,x
        std     GATE_END_X
        suba    #1
        subb    #1
        std     GATE_START_X
        jsr     mark_gate_enemy_overlap
cmr_entity_next
        ldx     ENTITY_PTR
        leax    4,x
        dec     GATE_WORK_ID
        bne     cmr_entity
cmr_done
        rts

; Draw only persistent background state. Damage replay uses this entry so an
; older ledger cannot save or publish actor pixels before closure completes.
frame_render_background
        lda     RENDER_FLAGS
        bita    #RF_STAGE
        lbne    fri_stage_background
        ifeq    PERSISTENT_FB
        ; The fallback has no owner-local cache synchronization or pending
        ; ledger.  Preserve its original full entity refresh for colour work.
        lda     RENDER_FLAGS2
        bita    #RF2_COLOUR
        beq     fri_fallback_colour_done
        lda     RENDER_FLAGS
        ora     #RF_ENTITIES
        sta     RENDER_FLAGS
fri_fallback_colour_done
        lbsr    render_exposed_player
        endc

        lda     RENDER_FLAGS
        bita    #RF_ENTITIES
        beq     fri_colour
        jsr     erase_entity_footprints
        jsr     repair_settled_entity_gates
        jsr     draw_entities
        ; Entity removal/recolour changes the structural nest layer as well.
        lda     ENEMY_RENDER_FLAGS
        ora     #ERF_NEST
        sta     ENEMY_RENDER_FLAGS
        bra     fri_dot
fri_colour
        lda     RENDER_FLAGS2
        bita    #RF2_COLOUR
        beq     fri_dot
        jsr     render_entity_colour
fri_dot
        lda     RENDER_FLAGS
        bita    #RF_DOT
        beq     fri_hud
        lda     PLAYER_CELL_X
        sta     TEST_X
        lda     PLAYER_CELL_Y
        sta     TEST_Y
        jsr     draw_maze_state_cell
fri_hud
        lbsr    enemy_render_impl
        ifeq COMPLETE_PROFILE
        lda     RENDER_FLAGS
        bita    #RF_HUD
        beq     fri_lives
        jsr     draw_hud
fri_lives
        lda     RENDER_FLAGS
        bita    #RF_LIVES
        beq     fri_box
        jsr     draw_lives
        endc
fri_box
        lda     RENDER_FLAGS
        bita    #RF_BOX
        beq     fri_secondary
        lda     BOX_INDEX
        pshs    a
        lda     RENDER_BOX_INDEX
        sta     BOX_INDEX
        lda     RENDER_BOX_COLOR
        sta     HUD_COLOR
        jsr     perimeter_box_coordinates
        jsr     draw_perimeter_box
        puls    a
        sta     BOX_INDEX
fri_secondary
        lda     RENDER_FLAGS2
        bita    #RF2_PERIM_RESET
        beq     fri_letter
        ifeq    PERSISTENT_FB
        lbsr    render_perimeter_reset
        else
        bsr     render_perimeter_reset
        endc
fri_letter
        ifeq COMPLETE_PROFILE
        lda     RENDER_FLAGS2
        bita    #RF2_LETTER
        beq     fri_gate
        lda     RENDER_LETTER_X
        sta     HUD_X
        lda     RENDER_LETTER_Y
        sta     HUD_Y
        lda     RENDER_LETTER_COLOR
        sta     HUD_COLOR
        jsr     draw_recolored_map_tile
        endc
fri_gate
        lda     RENDER_GATE_ID
        beq     fri_background_done
        lda     RENDER_GATE_MODE
        sta     GATE_COMPOSE_MODE
        lbsr    gate_compose_impl
        lda     RENDER_GATE2_ID
        beq     fri_background_done
        sta     RENDER_GATE_ID
        lda     RENDER_GATE2_MODE
        sta     RENDER_GATE_MODE
        sta     GATE_COMPOSE_MODE
        lda     RENDER_GATE2_STYLE
        sta     RENDER_GATE_STYLE
        lbsr    gate_compose_impl
fri_background_done
        ifeq    PERSISTENT_FB
        bra     fri_presentation
        else
        rts
        endc

        ifeq    PERSISTENT_FB
fri_presentation
        lda     RENDER_FLAGS2
        bita    #RF2_POPUP
        beq     fri_death
        jsr     save_player
        jsr     draw_score_popup
        bra     fri_done
fri_death
        lda     RENDER_FLAGS
        bita    #RF_DEATH
        beq     fri_player
        lda     DEATH_STATE
        beq     fri_player
        cmpa    #3
        bhs     fri_done
        lda     DEATH_FRAME
        cmpa    #$FF
        beq     fri_done
        jsr     draw_death_frame
        bra     fri_done
fri_player
        lda     RENDER_FLAGS
        bita    #RF_PLAYER
        beq     fri_done
        lda     PICKUP_TIMER
        bne     fri_done
        lda     DEATH_STATE
        bne     fri_done
        tst     PLAYER_ERASED
        bne     fri_player_direct
        lbsr    player_compose_impl
        bra     fri_done
fri_player_direct
        jsr     draw_player
fri_done
        rts
        endc

render_exposed_player
        tst     PLAYER_ERASED
        beq     rep_done
        tst     PLAYER_BG_VALID
        beq     rep_done
        ldd     PLAYER_FB
        pshs    d
        ldd     PLAYER_OLD_FB
        std     PLAYER_FB
        jsr     restore_player
        puls    d
        std     PLAYER_FB
rep_done
        rts

render_perimeter_reset
        jsr     PERIMETER_RESET_HELPER
perimeter_reset_published
        rts

fri_stage_background
        jsr     draw_screen
        ; Clear authored dot/flower pixels beneath randomized collectibles
        ; before gate art and entity sprites are published on stage load.
        jsr     erase_entity_footprints
        jsr     draw_all_gates
        ; Capture the actor-free, gate-composed underlay before any collectible
        ; is drawn. ERF_INIT is consumed by enemy_render_impl below.
        lbsr    capture_zone_bg
        jsr     draw_entities
        ifne COMPLETE_PROFILE
        lda     #PRESENTATION_HUD_DRAW_ALL
        clrb
        jsr     PRES_MAIN_SHARED_HUD
        else
        jsr     draw_hud
        jsr     draw_word_progress_hud
        jsr     draw_lives
        endc
        lbsr    enemy_render_impl
        ifeq    PERSISTENT_FB
        jsr     draw_player
        endc
        rts

        ifne    PERSISTENT_FB
; Restore only the visible rows recorded for this BACK owner.  The caller has
; already hydrated PLAYER_VISIBLE_ROWS and PLAYER_BG_PTR from that ledger.
restore_player_visible
        lbsr    player_entry_width
        cmpb    #8
        beq     rpv_full
        tstb
        beq     rpv_invalidate
        lda     #16
        sta     PLAYER_ROW
        ldx     PLAYER_FB
        ldu     PLAYER_BG_PTR
rpv_row
        ldb     PLAYER_DX
rpv_byte
        lda     ,u+
        sta     ,x+
        decb
        bne     rpv_byte
        ldb     #8
        subb    PLAYER_DX
        leau    b,u
        leax    152,x
        leax    b,x
        dec     PLAYER_ROW
        bne     rpv_row
rpv_invalidate
        clr     PLAYER_BG_VALID
        rts
rpv_full
        jmp     restore_player

; Conservative transitive overlap closure for the five moving actors.
; Restoring every owned old footprint avoids geometry bookkeeping and ensures
; no destination background is captured until every prior actor is absent.
actor_closure_restore
        lda     INITIAL_ENTRY_STATE
        cmpa    #ENTRY_WAIT_STAGE
        beq     acr_done
        tst     PLAYER_BG_VALID
        beq     acr_enemies
        ldd     PLAYER_FB
        pshs    d
        ldd     PLAYER_OLD_FB
        std     PLAYER_FB
        bsr    restore_player_visible
        jsr     restore_angel_col9
        puls    d
        std     PLAYER_FB
        lda     #1
        sta     PLAYER_ERASED
acr_enemies
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
acr_enemy_loop
        ldb     ENEMY_WORK
        ldy     #roam_reverse_masks
        ldb     b,y
        andb    ENEMY_OLD_VALID
        beq     acr_enemy_next
        lbsr    roam_old_slot
        ldd     ,u
        pshs    x
        tfr     d,x
        lbsr    roam_bg_address
        lbsr    roam_copy_bg_to_fb
        puls    x
acr_enemy_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     acr_enemy_loop
acr_done
        rts

; Capture every current roaming destination from actor-free BACK, then draw
; enemies and the player presentation in stable painter order.
actor_closure_draw
        ifne    COMPLETE_PROFILE
        jsr     draw_entry_score_flash
        else
        lda     INITIAL_ENTRY_STATE
        endc
        cmpa    #ENTRY_WAIT_STAGE
        lbeq    acd_done
        cmpa    #ENTRY_OFFSCREEN
        lbeq    acd_done
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
acd_save_loop
        tst     ,x
        beq     acd_save_next
        tst     6,x
        bne     acd_save_actor
        lda     5,x
        cmpa    #10
        bhi     acd_save_next
acd_save_actor
        pshs    x
        lbsr    roam_update_background
        puls    x
        lda     #1
        sta     6,x
acd_save_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     acd_save_loop

        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
acd_draw_loop
        tst     ,x
        beq     acd_draw_next
        tst     6,x
        beq     acd_draw_next
        ldb     7,x
        pshs    x
        ldx     1,x
        lbsr    draw_enemy_fb
        puls    x
acd_draw_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     acd_draw_loop

        tst     PICKUP_TIMER
        beq     acd_death
acd_popup
        jsr     save_player
        jsr     draw_score_popup
        rts
acd_death
        lda     RENDER_FLAGS
        bita    #RF_DEATH
        beq     acd_player
        lda     DEATH_STATE
        beq     acd_player
        cmpa    #3
        bhs     acd_done
        lda     DEATH_FRAME
        cmpa    #$FF
        beq     acd_done
        jsr     draw_death_frame
        rts
acd_player
        lda     DEATH_STATE
        bne     acd_done
        lda     RENDER_FLAGS
        bita    #RF_PLAYER|RF_STAGE
        bne     acd_draw_player
        tst     PLAYER_ERASED
        bne     acd_draw_player
        tst     PLAYER_BG_VALID
        bne     acd_done
acd_draw_player
        lda     INITIAL_ENTRY_STATE
        cmpa    #ENTRY_WALKOUT
        beq     acd_entry_player
        cmpa    #ENTRY_MAZE_ENTRY
        bne     acd_normal_player
acd_entry_player
        jsr     player_compose_impl
        bra     acd_done
acd_normal_player
        jsr     draw_player
acd_done
        rts
        endc

; Initialize owner state before enabling framebuffer commits. Legacy startup
; clones A's pixels. Cold GMC startup will render both owners from the map.
framebuffer_init_impl
        ldd     #1
        std     FB_FRONT_ID
        clrb
        std     FB_RENDER_PENDING
        std     FB_COMMIT_SEQ+1
        std     FB_SIM_SEQ+1
        std     FB_MISSED_COMMIT+1
        clr     FB_WRITE_FRONT_FAULT

        ifne COMPLETE_PROFILE
        tst     <BOOT_LOADING_OWNER
        bmi     fbi_player_copy
        endc
        lda     #FB_B_PAGE0
        pshs    a
        ldx     #$2000
fbi_page
        lda     ,s
        sta     GIME_PAR5
        ldu     #$A000
        ldy     #4096
fbi_page_word
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     fbi_page_word
        inc     ,s
        cmpx    #$A000
        blo     fbi_page
        leas    1,s
        lda     #$34
        sta     GIME_PAR5

fbi_player_copy
        ldx     #PLAYER_BG
        ldu     #PLAYER_BG_B
        ldy     #64
fbi_player_bg
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     fbi_player_bg
        ldx     #ENEMY_BG_BASE
        ldu     #ENEMY_BG_B
        ldy     #256
fbi_enemy_bg
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     fbi_enemy_bg

        ldx     #FB_META_A
        ldy     #256
        clra
        clrb
fbi_clear_meta
        std     ,x++
        leay    -1,y
        bne     fbi_clear_meta
        lbsr    framebuffer_capture_a
        ldx     #FB_META_A
        ldu     #FB_META_B
        ldy     #128
fbi_copy_meta
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     fbi_copy_meta
        lda     #1
        sta     FB_INIT_STATE
        rts

; Map and hydrate the non-scanned owner before any framebuffer write. Actor
; save-under ownership is buffer-local; the logical records remain untouched.
framebuffer_prepare_back
        tst     FB_INIT_STATE
        beq     fbp_ok
        lda     FB_BACK_ID
        cmpa    FB_FRONT_ID
        bne     fbp_owned
fbp_write_front_fault
        inc     FB_WRITE_FRONT_FAULT
        orcc    #$01
        rts
fbp_owned
        lda     #1
        sta     FB_RENDER_ACTIVE
        lbsr    gate_map_live
        lbsr    framebuffer_back_meta
        lda     FBM_PLAYER_VALID,u
        sta     PLAYER_BG_VALID
        lda     FBM_PLAYER_RESERVED,u
        sta     PLAYER_VISIBLE_ROWS
        ldd     FBM_PLAYER_FB,u
        std     PLAYER_OLD_FB
        ldx     #PLAYER_BG
        tst     FB_BACK_ID
        beq     fbp_enemies
        ldx     #PLAYER_BG_B
fbp_enemies
        stx     PLAYER_BG_PTR
        leau    FBM_ENEMIES,u
        ldy     #ENEMY_OLD_FB
        clr     ENEMY_OLD_VALID
        ldx     #roam_slot_masks
        clr     ENEMY_WORK
fbp_enemy
        ldd     1,u
        std     ,y++
        tst     6,u
        beq     fbp_enemy_next
        ldb     ENEMY_WORK
        lda     b,x
        ora     ENEMY_OLD_VALID
        sta     ENEMY_OLD_VALID
fbp_enemy_next
        leau    RECORD_SIZE,u
        inc     ENEMY_WORK
        lda     ENEMY_WORK
        cmpa    #4
        blo     fbp_enemy
        leau    4,u
        ldd     ,u
        std     ENEMY_BG_RING
        ldd     2,u
        std     ENEMY_BG_RING+2
        ; Shared cache values are rebound once after owner preparation and
        ; before pending/current cache or gate consumers can traverse them.
        jsr     sync_entity_cache_colour
fbp_ok
        andcc   #$FE
        rts

; Capture buffer-local ownership, then publish readiness as one IRQ-masked
; transaction. PLAYER_BG_PTR continues to identify the rendered owner.
framebuffer_finish_back
        tst     FB_INIT_STATE
        beq     fbf_done
        bsr    framebuffer_capture_back
fbf_ready
        orcc    #$10
        clr     FB_RENDER_ACTIVE
        lda     #1
        sta     FB_RENDER_PENDING
        andcc   #$EF
fbf_done
        rts


; @audit {"id":"framebuffer-ledger","kind":"background","symbol":"FB_META_A","owner":"A/B framebuffer transaction","extent":"256-byte ledger per owner at FB_META_A / FB_META_B","clean_source":"Live BACK owner fields after drawing; metadata, not pixel capture","capture":["framebuffer_capture_back"],"restore":["framebuffer_prepare_back"],"draw":["actor_closure_draw"],"validity":["FB_RENDER_PENDING"],"invalidation":["framebuffer_init_impl"],"publication":["framebuffer_capture_back"],"order":"Hydrate selected BACK metadata; restore affected actor closure; capture clean pixels; draw actors; publish metadata. Declaration, not control-flow proof.","overlap":"Closure restoration must remove overlapping actors before capture. A/B owner metadata follows the selected framebuffer, not the actor alone.","verifier":["scripts/verify_enemy_framebuffer.py"]}
framebuffer_capture_back
        lbsr    framebuffer_back_meta
        lda     #FBM_VALID
        sta     FBM_STATE,u
        clr     FBM_DAMAGE,u
        lda     PLAYER_BG_VALID
        sta     FBM_PLAYER_VALID,u
        beq     fcb_no_player_rows
        lda     PLAYER_VISIBLE_ROWS
        sta     FBM_PLAYER_RESERVED,u
        bra     fcb_player_rows_done
fcb_no_player_rows
        clr     FBM_PLAYER_RESERVED,u
fcb_player_rows_done
        ldd     PLAYER_FB
        std     FBM_PLAYER_FB,u
        leau    FBM_ENEMIES,u
        ldx     #ENEMY_TABLE
        ldy     #16
fbcb_enemy
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     fbcb_enemy
        clra
        clrb
        std     ,u
        std     2,u
        ldd     ENEMY_BG_RING
        std     4,u
        ldd     ENEMY_BG_RING+2
        std     6,u
        rts

; Vbord is the only display-owner commit point. The handler touches only
; always-mapped direct-page state and the display offset register; PAR5 state
; is therefore irrelevant even when sparse decoding is interrupted.
framebuffer_irq_impl
        lda     GIME_IRQEN
        inc     FRAMES+1
        bne     fbiq_ready
        inc     FRAMES
fbiq_ready
        tst     FB_RENDER_PENDING
        beq     fbiq_missed
        lda     FB_BACK_ID
        lsla
        lsla
        lsla
        lsla
        nega
        adda    #$C0
fbiq_publish
        sta     GIME_VOFF1
        lda     FB_FRONT_ID
        ldb     FB_BACK_ID
        stb     FB_FRONT_ID
        sta     FB_BACK_ID
        clr     FB_RENDER_PENDING
        inc     FB_COMMIT_SEQ+1
        bne     fbiq_sim
        inc     FB_COMMIT_SEQ
fbiq_sim
        inc     FB_SIM_SEQ+1
        bne     fbiq_done
        inc     FB_SIM_SEQ
fbiq_done
        rts
fbiq_missed
        tst     FB_RENDER_ACTIVE
        beq     fbiq_done
        inc     FB_MISSED_COMMIT+1
        bne     fbiq_done
        inc     FB_MISSED_COMMIT
        rts

framebuffer_capture_a
        lda     #FBM_VALID
        sta     FB_META_A+FBM_STATE
        clr     FB_META_A+FBM_DAMAGE
        lda     PLAYER_BG_VALID
        sta     FB_META_A+FBM_PLAYER_VALID
        beq     fca_no_player_rows
        lda     PLAYER_VISIBLE_ROWS
        sta     FB_META_A+FBM_PLAYER_RESERVED
        bra     fca_player_rows_done
fca_no_player_rows
        clr     FB_META_A+FBM_PLAYER_RESERVED
fca_player_rows_done
        ldd     PLAYER_FB
        std     FB_META_A+FBM_PLAYER_FB
        ldx     #ENEMY_TABLE
        ldu     #FB_META_A+FBM_ENEMIES
        ldy     #16
fbca_enemy
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     fbca_enemy
        clra
        clrb
        std     FB_META_A+FBM_ENEMY_RESERVED
        std     FB_META_A+FBM_ENEMY_RESERVED+2
        ldd     ENEMY_BG_RING
        std     FB_META_A+FBM_ENEMY_RINGS
        ldd     ENEMY_BG_RING+2
        std     FB_META_A+FBM_ENEMY_RINGS+2
        rts

        ifeq    PERSISTENT_FB
framebuffer_begin_fallback
        tst     FB_INIT_STATE
        beq     fbb_done
        lda     #FBM_FULL_REBUILD
        sta     FB_META_B+FBM_STATE
fbb_done
        rts

framebuffer_finish_fallback
        tst     FB_INIT_STATE
        beq     fbff_done
        lbsr    framebuffer_capture_a
fbff_done
        rts
        endc

enemy_collect_impl
        lda     VEG_STATE
        cmpa    #1
        bne     ec_done
        lda     PLAYER_CELL_X
        cmpa    #11
        blo     ec_done
        cmpa    #13
        bhi     ec_done
        lda     PLAYER_CELL_Y
        cmpa    #11
        blo     ec_done
        cmpa    #13
        bhi     ec_done
        lda     #2
        sta     VEG_STATE
        inc     ENEMY_NEST_DIRTY
        lda     ENEMY_RENDER_FLAGS
        ora     #ERF_DIRTY|ERF_NEST
        sta     ENEMY_RENDER_FLAGS
        ldd     #300
        std     FREEZE_TIMER
        ; Level-1 cucumber placeholder score: 1,000 points.
        lda     SCORE_BCD+1
        adda    #$10
        daa
        sta     SCORE_BCD+1
        bcc     ec_score_done
        lda     SCORE_BCD
        adca    #0
        daa
        sta     SCORE_BCD
ec_score_done
        ifeq    SHARED_TEXT_ENABLED
        ldd     SCORE_BCD
        std     HIGH_BCD
        lda     SCORE_BCD+2
        sta     HIGH_BCD+2
        endc
        lda     RENDER_FLAGS
        ora     #$02
        sta     RENDER_FLAGS
ec_done
        rts

; Try the resident Arcade pursuit candidate, then scan pseudo-random legal
; directions. Reversal remains available only when other choices are blocked.
enemy_choose_direction
        jsr     ai_chase_candidate
        bcc     ecd_random
        bsr     enemy_direction_legal
        bcs     ecd_choose
ecd_random
        lda     RNG_STATE+1
        adda    ENEMY_WORK
        anda    #3
        sta     ENEMY_CANDIDATE
        lda     #4
        sta     GATE_COPY_COUNT
ecd_scan
        lda     ENEMY_CANDIDATE
        cmpa    ENEMY_REVERSE
        beq     ecd_next
        bsr     enemy_direction_legal
        bcs     ecd_choose
ecd_next
        inc     ENEMY_CANDIDATE
        lda     ENEMY_CANDIDATE
        anda    #3
        sta     ENEMY_CANDIDATE
        dec     GATE_COPY_COUNT
        bne     ecd_scan
        lda     ENEMY_REVERSE
        sta     ENEMY_CANDIDATE
        bsr    enemy_direction_legal
        bcc     ecd_blocked
ecd_choose
        ldx     ENEMY_PTR
        lda     ENEMY_CANDIDATE
        sta     7,x
        rts
ecd_blocked
        ldx     ENEMY_PTR
        lda     #DIR_NONE
        sta     7,x
        rts

enemy_direction_legal
        ldx     ENEMY_PTR
        lda     5,x
        cmpa    #11
        blo     edl_slow         ; retain the den-entrance exception
        ldb     #24
        mul
        addb    4,x
        adca    #0
        ldy     #maze_nav
        leay    d,y
        lda     ,y
        ldy     #enemy_exit_masks
        ldb     ENEMY_CANDIDATE
        anda    b,y
        lbeq    edl_clear
        ; A non-gate current cell can still enter a gate-owned target. Recheck
        ; that target before accepting the static fast path.
        leau    enemy_target_offsets,pcr
        ldb     ENEMY_CANDIDATE
        ldb     b,u
        leay    b,y
        leay    maze_gate_owner-maze_nav,y
        lda     ,y
        bne     edl_slow         ; target gate state must be authoritative
        orcc    #$01
        rts
edl_slow
        lda     4,x
        sta     ENTITY_X
        lda     5,x
        sta     ENTITY_Y
        ldb     ENEMY_CANDIDATE
        beq     edl_north
        cmpb    #1
        beq     edl_east
        cmpb    #2
        beq     edl_south
        dec     ENTITY_X
        bra     edl_bounds
edl_north
        dec     ENTITY_Y
        bra     edl_bounds
edl_east
        inc     ENTITY_X
        bra     edl_bounds
edl_south
        inc     ENTITY_Y
edl_bounds
        lda     ENTITY_X
        cmpa    #24
        lbhs    edl_clear
        lda     ENTITY_Y
        cmpa    #24
        lbhs    edl_clear
        ldx     ENEMY_PTR
        lda     5,x
        cmpa    #10
        bhi     edl_offset
        lda     ENTITY_X
        cmpa    #12
        bne     edl_offset
        lda     ENTITY_Y
        cmpa    #11
        lbeq    edl_clear       ; do not re-enter the den from cell (12,10)
edl_offset
        lda     ENTITY_Y
        ldb     #24
        mul
        addb    ENTITY_X
        adca    #0
        ldy     #maze_gate_owner
        leay    d,y
        lda     ,y
        bne     edl_gate
        leay    maze_nav-maze_gate_owner,y
        ldb     ,y
        ldx     #enemy_entry_masks
        lda     ENEMY_CANDIDATE
        andb    a,x
        beq     edl_clear
        orcc    #$01
        rts
edl_gate
        deca
        sta     GATE_WORK_ID
        ldb     #3
        mul
        ldy     #maze_gates
        leay    d,y
        lda     ,y
        sta     GATE_X
        lda     1,y
        sta     GATE_Y
        ldy     #GATE_STATE
        ldb     GATE_WORK_ID
        lda     b,y
        bita    #1
        bne     edl_vertical_gate
        lda     ENTITY_X
        cmpa    GATE_X
        bne     edl_clear
        lda     ENTITY_Y
        suba    GATE_Y
        beq     edl_clear
        cmpa    #1
        beq     edl_horizontal_dir
        cmpa    #-1
        bne     edl_clear
edl_horizontal_dir
        lda     ENEMY_CANDIDATE
        cmpa    #1
        beq     edl_set
        cmpa    #3
        beq     edl_set
        bra     edl_clear
edl_vertical_gate
        lda     ENTITY_Y
        cmpa    GATE_Y
        bne     edl_clear
        lda     ENTITY_X
        suba    GATE_X
        beq     edl_clear
        cmpa    #1
        beq     edl_vertical_dir
        cmpa    #-1
        bne     edl_clear
edl_vertical_dir
        lda     ENEMY_CANDIDATE
        beq     edl_set
        cmpa    #2
        bne     edl_clear
edl_set
        orcc    #$01
        rts
edl_clear
        andcc   #$FE
        rts

enemy_entry_masks
        fcb     $04,$08,$01,$02
enemy_exit_masks
        fcb     $01,$02,$04,$08
enemy_target_offsets
        fcb     -24,1,24,-1

enemy_player_contact
        jmp     resident_enemy_player_contact

; X points at the active record. Only the matching skull record is removed.
enemy_skull_test
        stx     ENEMY_PTR
        ldu     #ENTITY_TABLE
        lda     ENTITY_COUNT
        beq     est_done
        sta     ENEMY_WORK
est_loop
        lda     2,u
        cmpa    #ENTITY_SKULL
        beq     est_skull
        tsta
        beq     est_next         ; cleared skulls remain inside the prefix
        rts                      ; randomized skull records are always first
est_skull
        lda     ,u
        ldx     ENEMY_PTR
        cmpa    4,x
        bne     est_next
        lda     1,u
        cmpa    5,x
        bne     est_next
        clr     2,u
        lda     ,u
        sta     ENTITY_X
        lda     1,u
        sta     ENTITY_Y
        sta     RENDER_ZONE_Y
        ldx     ENEMY_PTR
        lda     ,x
        lsra
        lsra
        lsra
        lsra
        sta     ENEMY_PENDING_TYPE
        clr     ,x
        clr     6,x
        dec     ENEMY_ACTIVE
        clr     VEG_STATE
        inc     ENEMY_NEST_DIRTY
        lda     RENDER_FLAGS
        ora     #RF_ENTITIES
        sta     RENDER_FLAGS
        lda     ENEMY_RENDER_FLAGS
        ora     #ERF_DIRTY|ERF_ZONE_REFRESH|ERF_NEST
        sta     ENEMY_RENDER_FLAGS
        rts
est_next
        leau    4,u
        dec     ENEMY_WORK
        bne     est_loop
est_done
        rts

; Snapshot framebuffer ownership before gameplay mutates any enemy record.
; This routine writes state only; the renderer consumes the snapshot later.
roam_snapshot_old
        ldu     #ENEMY_OLD_FB
        clra
        clrb
        std     ,u
        std     2,u
        std     4,u
        std     6,u
        clr     ENEMY_OLD_VALID
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
rsn_loop
        tst     ,x
        beq     rsn_next
        tst     6,x
        bne     rsn_actor
        lda     5,x
        cmpa    #11
        bhi     rsn_next
rsn_actor
        ifne    PERSISTENT_FB
        bsr    roam_old_slot
        else
        lbsr    roam_old_slot
        endc
        ldd     1,x
        std     ,u
        tst     6,x
        beq     rsn_next
        ldb     ENEMY_WORK
        ldy     #roam_reverse_masks
        ldb     b,y
        orb     ENEMY_OLD_VALID
        stb     ENEMY_OLD_VALID
rsn_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     rsn_loop
        rts

roam_reverse_masks
        fcb     0,8,4,2,1
roam_slot_masks
        fcb     1,2,4,8

; Import the final old/new unions after gameplay mutation, then remove every
; owned old actor in shadow before capturing any destination background.
        ifeq    PERSISTENT_FB
roam_prepare_shadow
        clr     ENEMY_ROAMING
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
rps_copy_loop
        lbsr    roam_old_slot
        ldd     ,u
        beq     rps_copy_next
        inc     ENEMY_ROAMING
        tst     ,x
        beq     rps_old_only
        lbsr    roam_set_final_union
        bra     rps_copy_region
rps_old_only
        std     GATE_RECT_FB
        lda     #8
        sta     GATE_RECT_WIDTH
        lda     #16
        sta     GATE_RECT_ROWS
rps_copy_region
        pshs    x
        lbsr    gate_region_to_shadow
        puls    x
rps_copy_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     rps_copy_loop
        tst     ENEMY_ROAMING
        beq     rps_done
        lbsr    gate_map_shadow
        ; A transition seeded from the freshly rebuilt nest can overlap an
        ; established roaming actor. Restore every valid old actor once so
        ; all destination saves observe actor-free pixels.
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
rps_restore_loop
        ldb     ENEMY_WORK
        ldy     #roam_reverse_masks
        ldb     b,y
        andb    ENEMY_OLD_VALID
        beq     rps_restore_next
        lbsr    roam_old_slot
        ldd     ,u
        pshs    x
        tfr     d,x
        lbsr    roam_bg_address
        lbsr    roam_copy_bg_to_fb
        puls    x
rps_restore_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     rps_restore_loop
        lbsr    gate_map_live
rps_done
        rts

; After the nest has been republished, stage any newly transitioned enemy,
; save every clean destination, draw every actor, then publish final unions.
roam_finish_shadow
        tst     ENEMY_ROAMING
        lbeq    rfs_done
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
rfs_seed_loop
        tst     ,x
        beq     rfs_seed_next
        lda     5,x
        cmpa    #10
        bhi     rfs_seed_next
        tst     6,x
        bne     rfs_seed_next
        lbsr    roam_set_final_union
        pshs    x
        lbsr    gate_region_to_shadow
        puls    x
rfs_seed_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     rfs_seed_loop

        lbsr    gate_map_shadow
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
rfs_save_loop
        tst     ,x
        beq     rfs_save_next
        tst     6,x
        bne     rfs_save_actor
        lda     5,x
        cmpa    #10
        bhi     rfs_save_next
rfs_save_actor
        pshs    x
        ldx     1,x
        lbsr    roam_bg_address
        lbsr    roam_copy_fb_to_bg
        puls    x
        lda     #1
        sta     6,x
rfs_save_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     rfs_save_loop

        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
rfs_draw_loop
        tst     ,x
        beq     rfs_draw_next
        tst     6,x
        beq     rfs_draw_next
        ldb     7,x
        pshs    x
        ldx     1,x
        lbsr    draw_enemy_fb
        puls    x
rfs_draw_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     rfs_draw_loop
        lbsr    gate_map_live

        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
rfs_publish_loop
        lbsr    roam_old_slot
        ldd     ,u
        beq     rfs_publish_next
        lbsr    roam_set_final_union
        pshs    x
        lbsr    gate_region_from_shadow
        puls    x
rfs_publish_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     rfs_publish_loop
rfs_done
        rts

; Restore and publish every roaming footprint before lifecycle reset clears
; the records. Nest occupants are removed by the normal nest composition.
roam_despawn_all
        lbsr    roam_prepare_shadow
        tst     ENEMY_ROAMING
        beq     rda_done
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
rda_loop
        lbsr    roam_old_slot
        ldd     ,u
        beq     rda_next
        std     GATE_RECT_FB
        lda     #8
        sta     GATE_RECT_WIDTH
        lda     #16
        sta     GATE_RECT_ROWS
        pshs    x
        lbsr    gate_region_from_shadow
        puls    x
rda_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     rda_loop
rda_done
        rts
        endc

; U returns the old-pointer slot or this record's 128-byte background buffer.
roam_old_slot
        lda     #4
        suba    ENEMY_WORK
        lsla
        ldu     #ENEMY_OLD_FB
        leau    a,u
        rts

roam_bg_address
        lda     #4
        suba    ENEMY_WORK
        ldb     #128
        mul
        tst     FB_BACK_ID
        bne     rba_buffer_b
        addd    #ENEMY_BG_BASE
        bra     rba_done
rba_buffer_b
        addd    #ENEMY_BG_B
rba_done
        tfr     d,u
        rts

        ifne    PERSISTENT_FB
; U returns this actor's packed row/column ring phase.
roam_ring_slot
        lda     #4
        suba    ENEMY_WORK
        ldu     #ENEMY_BG_RING
        leau    a,u
        rts

; Retain an unchanged clean destination, rotate/capture a recognized exposed
; strip, or normalize with a full capture for every conservative fallback.
; Input: X = current enemy record.
; @audit {"id":"enemy-background","kind":"background","symbol":"ENEMY_BG_BASE","owner":"Selected BACK roaming enemy slots","extent":"Four 128-byte save-under buffers per owner; ring phases in ENEMY_BG_RING","clean_source":"Actor-free framebuffer closure, refreshed strips or full recapture","capture":["roam_update_background","roam_copy_fb_to_bg"],"restore":["roam_copy_bg_to_fb","actor_closure_restore"],"draw":["actor_closure_draw"],"validity":["ENEMY_CAPTURE_DIRTY","ENEMY_BG_RING"],"invalidation":["roam_mark_underlay","framebuffer_init_impl"],"publication":["framebuffer_capture_back"],"order":"Hydrate selected BACK metadata; restore affected actor closure; capture clean pixels; draw actors; publish metadata. Declaration, not control-flow proof.","overlap":"Closure restoration must remove overlapping actors before capture. A/B owner metadata follows the selected framebuffer, not the actor alone.","verifier":["scripts/verify_enemy_framebuffer.py"]}
roam_update_background
        ldb     ENEMY_WORK
        ldy     #roam_reverse_masks
        ldb     b,y
        bitb    ENEMY_CAPTURE_DIRTY
        bne     rub_full
        andb    ENEMY_OLD_VALID
        beq     rub_full
        bsr    roam_old_slot
        ldd     1,x
        subd    ,u
        beq     rub_done
        sta     GATE_COPY_COUNT ; STA sets N from the signed high byte
        bpl     rub_absolute
        coma
        comb
        addd    #1
rub_absolute
        cmpd    #2
        bls     rub_horizontal
        cmpd    #320
        lbeq    rub_vertical
        cmpd    #640
        lbeq    rub_vertical

rub_full
        bsr    roam_ring_slot
        clr     ,u
        pshs    x
        ldx     1,x
        bsr    roam_bg_address
        lbsr    roam_copy_fb_to_bg
        puls    x
rub_done
        rts
; B = absolute horizontal byte count, 1 or 2; sign remains in GATE_COPY_COUNT.
rub_horizontal
        stb     ENEMY_ROW
        pshs    x
        bsr     roam_ring_slot
        lda     ,u
        sta     RING_PHASE
        anda    #7
        tst     GATE_COPY_COUNT
        bmi     rub_shift_left
        sta     GATE_COPY_COUNT ; exposed physical column starts at old phase
        adda    ENEMY_ROW
        ldb     #8
        subb    ENEMY_ROW
        stb     RING_ROW        ; exposed framebuffer column: 7 or 6
        bra     rub_store_column
rub_shift_left
        suba    ENEMY_ROW
        anda    #7
        sta     GATE_COPY_COUNT
        clr     RING_ROW
rub_store_column
        ; Replace only the low three bits; retain the original row nibble.
        eora    RING_PHASE
        anda    #7
        eora    RING_PHASE
        sta     ,u
        ldx     1,x
        ldb     RING_ROW
        leax    b,x
        lbsr    roam_bg_address
        ldb     GATE_COPY_COUNT
        leau    b,u
        lda     RING_PHASE
        lsra
        lsra
        lsra
        lsra
        sta     RING_ROW
        lsla
        lsla
        lsla
        leau    a,u
        tfr     u,y
        leay    1,y
        cmpb    #7
        bne     rub_second_column
        leay    -8,y           ; second byte wraps within its physical row
rub_second_column
        dec     ENEMY_ROW      ; extra-byte flag: zero or one
        ldb     #16
        subb    RING_ROW
        bsr     rub_columns
        ldb     RING_ROW
        beq     rub_column_done
        leau    -128,u
        leay    -128,y
        bsr     rub_columns
rub_column_done
        puls    x
        rts
; DOC-002 source-contract mirror contract rub_columns profile=copy: Copy a bounded row run of one or two exposed background columns.
; X source, U first column, Y second column, B row count, ENEMY_ROW extra-byte flag.
rub_columns
        tst     ENEMY_ROW
        beq     rub_column_single
rub_column_pair
        lda     ,x
        sta     ,u
        lda     1,x
        sta     ,y
        leax    160,x
        leau    8,u
        leay    8,y
        decb
        bne     rub_column_pair
        rts
rub_column_single
        lda     ,x
        sta     ,u
        leax    160,x
        leau    8,u
        decb
        bne     rub_column_single
        rts

; A = 1 or 2 from absolute delta 320 or 640; two or four framebuffer rows.
rub_vertical
        lsla
        sta     GATE_COPY_ROWS
        pshs    x
        lbsr    roam_ring_slot
        lda     ,u
        tfr     a,b
        andb    #7
        stb     RING_PHASE
        ldb     GATE_COPY_ROWS
        lslb
        lslb
        lslb
        lslb
        stb     ENEMY_ROW      ; row advance encoded in the phase's high nibble
        tst     GATE_COPY_COUNT
        bmi     rub_shift_up
        sta     RING_ROW       ; down overwrites original leading physical rows
        adda    ENEMY_ROW
        sta     ,u
        lda     #16
        suba    GATE_COPY_ROWS
        ldb     #160
        mul
        addd    1,x
        tfr     d,x
        bra     rub_vertical_fb
rub_shift_up
        suba    ENEMY_ROW
        sta     RING_ROW       ; up overwrites new leading physical rows
        sta     ,u
        ldx     1,x
rub_vertical_fb
        lbsr    roam_bg_address
        stu     RING_BASE
rub_row_loop
        ldu     RING_BASE
        lda     RING_ROW
        anda    #$F0
        lsra
        leau    a,u
        bsr     roam_capture_ring_row
        leax    152,x
        lda     RING_ROW
        adda    #$10
        sta     RING_ROW
        dec     GATE_COPY_ROWS
        bne     rub_row_loop
        puls    x
        rts

; Capture one logical framebuffer row into a column-rotated physical row.
roam_capture_ring_row
        ldb     RING_PHASE
        bne     rcrr_rotated
        ; The dominant phase-zero row is contiguous in both source and ring.
        ; Pull four bytes per instruction and leave X at the next FB byte.
        exg     x,u
        pulu    d,y
        std     ,x++
        sty     ,x++
        pulu    d,y
        std     ,x++
        sty     ,x++
        tfr     u,x
        rts
rcrr_rotated
        ; B is 1..7. Copy [phase,8), then [0,phase), without per-byte wrap.
        ; Caller recomputes U for each physical row; only X progress is retained.
        leau    b,u
        negb
        addb    #8
rcrr_byte
        lda     ,x+
        sta     ,u+
        decb
        bne     rcrr_byte
        leau    -8,u
        ldb     RING_PHASE
rcrr_wrap_byte
        lda     ,x+
        sta     ,u+
        decb
        bne     rcrr_wrap_byte
        rts
        endc

        ifeq    PERSISTENT_FB
roam_set_prepare_union
        ldd     1,x
        std     GATE_RECT_FB
        lda     #8
        sta     GATE_RECT_WIDTH
        lda     #16
        sta     GATE_RECT_ROWS
        tst     ENEMY_MOVE
        beq     rspu_done
        lda     7,x
        beq     rspu_north
        cmpa    #1
        beq     rspu_east
        cmpa    #2
        beq     rspu_south
        ldd     GATE_RECT_FB
        subd    #1
        std     GATE_RECT_FB
rspu_east
        inc     GATE_RECT_WIDTH
        rts
rspu_north
        ldd     GATE_RECT_FB
        subd    #320
        std     GATE_RECT_FB
rspu_south
        lda     #18
        sta     GATE_RECT_ROWS
rspu_done
        rts

roam_set_final_union
        lbsr    roam_old_slot
        ldd     ,u
        std     GATE_RECT_FB
        lda     #8
        sta     GATE_RECT_WIDTH
        lda     #16
        sta     GATE_RECT_ROWS
        ldd     1,x
        subd    ,u
        beq     rsfu_done
        cmpd    #1
        beq     rsfu_horizontal
        cmpd    #-1
        beq     rsfu_west
        cmpd    #320
        beq     rsfu_vertical
        ldd     1,x
        std     GATE_RECT_FB
rsfu_vertical
        lda     #18
        sta     GATE_RECT_ROWS
        rts
rsfu_west
        ldd     1,x
        std     GATE_RECT_FB
rsfu_horizontal
        inc     GATE_RECT_WIDTH
rsfu_done
        rts
        endc

roam_copy_bg_to_fb
        ifne    PERSISTENT_FB
        stu     RING_BASE
        lbsr    roam_ring_slot
        lda     ,u
        sta     RING_PHASE
        bita    #$F0
        lbne    rcbtf_ring_setup
        ldb     #16
        stb     GATE_COPY_ROWS
        anda    #7
        lsla
        ldu     RING_BASE
        ldy     #rcbtf_fast_table
        ldy     a,y
        sty     RING_BASE       ; row loop dispatch, also used by wrapped rows
        jmp     ,y

rcbtf_fast_table
        fdb     rcbtf_phase0_rows,rcbtf_phase1_rows
        fdb     rcbtf_phase2_rows,rcbtf_phase3_rows
        fdb     rcbtf_phase4_rows,rcbtf_phase5_rows
        fdb     rcbtf_phase6_rows,rcbtf_phase7_rows

rcbtf_phase0
rcbtf_phase0_rows
rcbtf_phase0_row
        pulu    d,y
        std     ,x
        sty     2,x
        pulu    d,y
        std     4,x
        sty     6,x
        leax    160,x
        dec     GATE_COPY_ROWS
        bne     rcbtf_phase0_row
        rts

rcbtf_phase1
rcbtf_phase1_rows
rcbtf_phase1_row
        ldd     1,u
        std     ,x
        ldd     3,u
        std     2,x
        ldd     5,u
        std     4,x
        lda     7,u
        ldb     ,u
        std     6,x
        bra     rcbtf_row_finish

rcbtf_phase2
rcbtf_phase2_rows
rcbtf_phase2_row
        ldd     2,u
        std     ,x
        ldd     4,u
        std     2,x
        ldd     6,u
        std     4,x
        ldd     ,u
        std     6,x
        bra     rcbtf_row_finish

rcbtf_phase3
rcbtf_phase3_rows
rcbtf_phase3_row
        ldd     3,u
        std     ,x
        ldd     5,u
        std     2,x
        lda     7,u
        ldb     ,u
        std     4,x
        ldd     1,u
        std     6,x
        bra     rcbtf_row_finish

rcbtf_phase5
rcbtf_phase5_rows
rcbtf_phase5_row
        ldd     5,u
        std     ,x
        lda     7,u
        ldb     ,u
        std     2,x
        ldd     1,u
        std     4,x
        ldd     3,u
        std     6,x
        bra     rcbtf_row_finish

rcbtf_phase6
rcbtf_phase6_rows
rcbtf_phase6_row
        ldd     6,u
        std     ,x
        ldd     ,u
        std     2,x
        ldd     2,u
        std     4,x
        ldd     4,u
        std     6,x
        bra     rcbtf_row_finish

rcbtf_phase7
rcbtf_phase7_rows
rcbtf_phase7_row
        lda     7,u
        ldb     ,u
        std     ,x
        ldd     1,u
        std     2,x
        ldd     3,u
        std     4,x
        ldd     5,u
        std     6,x
rcbtf_row_finish
        leau    8,u
rcbtf_row_advanced
        leax    160,x
        dec     GATE_COPY_ROWS
        beq     rcbtf_rows_done
        jmp     [RING_BASE]
rcbtf_phase4
rcbtf_phase4_rows
rcbtf_phase4_row
        ldd     4,u
        std     ,x
        ldd     6,u
        std     2,x
        ldd     ,u
        std     4,x
        ldd     2,u
        std     6,x
        leau    8,u
        leax    160,x
        dec     GATE_COPY_ROWS
        bne     rcbtf_phase4_row
        ; Fall through to the existing shared return.

rcbtf_rows_done
        rts

rcbtf_ring_setup
        lda     RING_PHASE
        anda    #$F0
        lsra
        lsra
        lsra
        lsra
        sta     RING_ROW        ; first physical row
        ldb     #8
        mul
        addd    RING_BASE
        tfr     d,u
        lda     RING_PHASE
        anda    #7
        lsla
        ldy     #rcbtf_fast_table
        ldy     a,y
        sty     RING_BASE       ; selected column-phase row copier
        ldb     #16
        subb    RING_ROW
        stb     GATE_COPY_ROWS
        jsr     [RING_BASE]
        lda     RING_ROW
        leau    -128,u
        sta     GATE_COPY_ROWS
        jsr     [RING_BASE]
rcbtf_ring_done
        rts
        else
        ldy     #16
rcbtf_row
        ldd     ,u++
        std     ,x++
        ldd     ,u++
        std     ,x++
        ldd     ,u++
        std     ,x++
        ldd     ,u++
        std     ,x++
        leax    152,x
        leay    -1,y
        bne     rcbtf_row
        rts
        endc

roam_copy_fb_to_bg
        ; Full fallback uses four-byte transfers, like save_player.
        exg     x,u
        lda     #16
        sta     ENEMY_ROW
; Inputs: U=strided framebuffer source; X=contiguous background destination;
; ENEMY_ROW=nonzero row count. Clobbers D,Y,CC; advances U by 160 and X by 8
; per row. Both roam_copy_fb_to_bg and capture_zone_bg initialize this contract.
copy_fb_rows
rcftb_row
        pulu    d,y
        std     ,x++
        sty     ,x++
        pulu    d,y
        std     ,x++
        sty     ,x++
        leau    152,u
        dec     ENEMY_ROW
        bne     rcftb_row
        rts


draw_enemy_fb
        lbsr    enemy_frame_number
        lbsr    sparse_enemy_stream
        lbsr    sparse_blit_fb
        rts

; Build the complete 16-by-32 nest layer in compact RAM, then publish only
; final pixels to the visible framebuffer. Intermediate restores are never
; visible, including when every active record overlaps.
compose_enemy_zone
        ldx     #ENEMY_ZONE_BG
        ldu     #ENEMY_ZONE_STAGE
        ldy     #128
cez_copy_bg
        lbsr    bnc_copy

        ; Static collectibles are a structural layer between the clean base
        ; and all nest actors. The resident mask/LUT routine performs the two
        ; stage-valid clipped intersections without touching the framebuffer.
        lda     ENEMY_RENDER_FLAGS
        ora     #ERF_ZONE_ENTITY
        sta     ENEMY_RENDER_FLAGS
        jsr     draw_entities

        ; Active actors first.
        ldu     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
cez_active_loop
        tst     ,u
        beq     cez_active_next
        tst     6,u
        bne     cez_active_next
        lda     5,u
        suba    #11
        cmpa    #1
        bhi     cez_active_next
        inca
        lsla
        lsla
        suba    3,u
        ldb     #16
        mul
        addd    #ENEMY_ZONE_STAGE
        tfr     d,x
        ldb     7,u
        pshs    u
        lbsr    draw_enemy_stage
        puls    u
cez_active_next
        leau    RECORD_SIZE,u
        dec     ENEMY_WORK
        bne     cez_active_loop

        ; The vegetable replaces the dormant actor. Keep the nest empty after
        ; collection while all four enemies remain active.
        lda     VEG_STATE
        cmpa    #1
        beq     cez_vegetable
        cmpa    #2
        bne     cez_dormant
        lda     ENEMY_ACTIVE
        cmpa    #4
        beq     cez_commit
cez_dormant
        ldx     #ENEMY_ZONE_STAGE+128
        ldb     #0
        lbsr    draw_enemy_stage
        bra     cez_commit
cez_vegetable
        ldx     #ENEMY_ZONE_STAGE+128
        lbsr    draw_vegetable_stage
cez_commit
        ldx     #ENEMY_ZONE_STAGE
        ldu     #ENEMY_ZONE_FB
        ldy     #ENEMY_ZONE_ROWS
cez_commit_row
        lbsr    copy_native_row
        leau    152,u
        leay    -1,y
        bne     cez_commit_row
        rts

; Animation-only nest damage may update the dormant rectangle directly in
; hidden BACK. Structural changes and nest-owned active overlap retain the
; complete 16-by-32 compositor above.
compose_enemy_animation
        lda     VEG_STATE
        bne     cea_done
        lda     ENEMY_ACTIVE
        cmpa    #4
        beq     cea_done
        lbsr    efn_preview
        lbsr    efn_cache_guard
cea_cache_ready
        lda     ENEMY_ANIM
        ldb     #128
        mul
        addd    #ENEMY_NEST_CACHE
        tfr     d,x
        ldu     #ENEMY_FB
        ldy     #16
        bra    cez_commit_row
cea_done
        rts

; Carry set when a non-roaming enemy occupies either active nest row. A
; dormant-cache rectangle is unsafe for that state because the live actor
; overlay is structural and must be replayed from the clean zone base.
nest_active_in_zone
        ldx     #ENEMY_TABLE
        lda     #4
        sta     ENEMY_WORK
naz_loop
        tst     ,x
        beq     naz_next
        tst     6,x
        bne     naz_next
        lda     5,x
        suba    #11
        cmpa    #1
        bls     naz_hit
naz_next
        leax    RECORD_SIZE,x
        dec     ENEMY_WORK
        bne     naz_loop
        andcc   #$FE
        rts
naz_hit
        orcc    #$01
        rts

; Build the clean new player rectangle from the old save-under plus newly
; exposed edge pixels. Publish the complete new sprite before erasing only the
; old strips it no longer covers, so scanout never sees a player-free frame.
player_compose_impl
        ifne    PERSISTENT_FB
        ; Persistent closure already restores the owner's old rectangle.
        ; The compatibility delta/strip compositor below is not its owner.
        ; Fall through after conditional exclusion of the compatibility body.
        else
        ldx     PLAYER_BG_PTR
        ldu     #PLAYER_OLD_STAGE
        ldy     #64
pci_copy_old
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     pci_copy_old
        ldd     PLAYER_FB
        subd    PLAYER_OLD_FB
        cmpd    #160
        bge     pci_down
        cmpd    #-160
        ble     pci_up
        stb     PLAYER_DX
        clr     PLAYER_DY
        bra     pci_build
pci_down
        subd    #320
        stb     PLAYER_DX
        lda     #2
        sta     PLAYER_DY
        bra     pci_build
pci_up
        addd    #320
        stb     PLAYER_DX
        lda     #-2
        sta     PLAYER_DY

pci_build
        ldx     PLAYER_FB
        ldy     #PLAYER_STAGE
        clr     PLAYER_ROW
pci_row
        lda     PLAYER_ROW
        adda    PLAYER_DY
        bmi     pci_visible_row
        cmpa    #16
        bhs     pci_visible_row
        ldb     #8
        mul
        ldu     #PLAYER_OLD_STAGE
        leau    d,u
        lda     PLAYER_DX
        beq     pci_old_full
        bmi     pci_old_left

        ; New rectangle is one byte right: old columns 1..7 plus exposed 7.
        ldd     1,u
        std     ,y++
        ldd     3,u
        std     ,y++
        ldd     5,u
        std     ,y++
        lda     7,u
        sta     ,y+
        lda     7,x
        sta     ,y+
        bra     pci_next_row
pci_old_left
        ; New rectangle is one byte left: exposed 0 plus old columns 0..6.
        lda     ,x
        sta     ,y+
        ldd     ,u
        std     ,y++
        ldd     2,u
        std     ,y++
        ldd     4,u
        std     ,y++
        lda     6,u
        sta     ,y+
        bra     pci_next_row
pci_old_full
        ldd     ,u
        std     ,y++
        ldd     2,u
        std     ,y++
        ldd     4,u
        std     ,y++
        ldd     6,u
        std     ,y++
        bra     pci_next_row
pci_visible_row
        ldd     ,x
        std     ,y++
        ldd     2,x
        std     ,y++
        ldd     4,x
        std     ,y++
        ldd     6,x
        std     ,y++
pci_next_row
        leax    160,x
        inc     PLAYER_ROW
        lda     PLAYER_ROW
        cmpa    #16
        blo     pci_row

        ; Preserve the clean result before overlaying the selected frame.
        ldx     #PLAYER_STAGE
        ldu     PLAYER_BG_PTR
        ldy     #64
pci_save_loop
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     pci_save_loop
        lda     #1
        sta     PLAYER_BG_VALID

        lda     PLAYER_FACE
        lsla
        lsla
        adda    PLAYER_ANIM
        lbsr    sparse_player_stream
        ldx     #PLAYER_STAGE
        lbsr    sparse_blit_stage

        ; Commit the final new rectangle before removing old-only strips.
        ldx     #PLAYER_STAGE
        ldu     PLAYER_FB
        lda     #16
        sta     PLAYER_ROW
pci_commit_row
        lbsr    copy_native_row
        leau    152,u
        dec     PLAYER_ROW
        bne     pci_commit_row

        lda     PLAYER_DY
        beq     pci_horizontal_strip
        bmi     pci_restore_bottom
        ldx     PLAYER_OLD_FB
        ldu     #PLAYER_OLD_STAGE
        lbsr    copy_two_fb_rows
        bra     pci_horizontal_strip
pci_restore_bottom
        ldx     PLAYER_OLD_FB
        leax    2240,x
        ldu     #PLAYER_OLD_STAGE+112
        lbsr    copy_two_fb_rows

pci_horizontal_strip
        lda     PLAYER_DX
        beq     pci_done
        ldx     PLAYER_OLD_FB
        ldu     #PLAYER_OLD_STAGE
        ldb     #16
        tsta
        bmi     pci_restore_right
pci_restore_left_loop
        lda     ,u
        sta     ,x
        leax    160,x
        leau    8,u
        decb
        bne     pci_restore_left_loop
        bra     pci_done
pci_restore_right
        lda     7,u
        sta     7,x
        leax    160,x
        leau    8,u
        decb
        bne     pci_restore_right
pci_done
        rts
        endc

; Entry-only compositor.  It never reads or writes beyond the visible rows at
; the lower edge.  The complete decoded sprite remains bounded by PLAYER_STAGE
; so the sparse decoder cannot touch framebuffer bytes outside that extent.
        ifne    PERSISTENT_FB
player_compose_entry
        lbsr    player_entry_width
        lda     #16
        sta     PLAYER_VISIBLE_ROWS
        ldx     #PLAYER_STAGE
        ldy     #64
        clra
        clrb
pce_clear_stage
        std     ,x++
        leay    -1,y
        bne     pce_clear_stage
        ldb     PLAYER_DX
        beq     pce_no_visible
        lda     #16
        sta     PLAYER_ROW
        ldx     PLAYER_FB
        ldu     PLAYER_BG_PTR
        ldy     #PLAYER_STAGE
pce_capture_row
        ldb     PLAYER_DX
pce_capture_byte
        lda     ,x+
        sta     ,u+
        sta     ,y+
        decb
        bne     pce_capture_byte
        ldb     #8
        subb    PLAYER_DX
        leau    b,u
        leay    b,y
        leax    152,x
        leax    b,x
        dec     PLAYER_ROW
        bne     pce_capture_row
        lda     #1
        sta     PLAYER_BG_VALID
        bra     pce_decode
pce_no_visible
        clr     PLAYER_BG_VALID
pce_decode
        lda     PLAYER_FACE
        lsla
        lsla
        adda    PLAYER_ANIM
        lbsr    sparse_player_stream
        ldx     #PLAYER_STAGE
        lbsr    sparse_blit_stage
        ldb     PLAYER_DX
        beq     pce_done
        lda     #16
        sta     PLAYER_ROW
        ldx     #PLAYER_STAGE
        ldu     PLAYER_FB
pce_commit_row
        ldb     PLAYER_DX
pce_commit_byte
        lda     ,x+
        sta     ,u+
        decb
        bne     pce_commit_byte
        ldb     #8
        subb    PLAYER_DX
        leax    b,x
        leau    152,u
        leau    b,u
        dec     PLAYER_ROW
        bne     pce_commit_row
pce_done
        rts

; HUD row starts are page aligned. Only WALKOUT/OFFSCREEN may use low byte
; as horizontal byte-column. Maze entry and normal actors remain full width.
; PLAYER_DX is compatibility-only scratch, unused by persistent sparse decode.
; DOC-002 source-contract mirror contract player_entry_width profile=render: Bound HUD entry width using the hydrated old or current framebuffer pointer; preserve full width for ordinary actors.
player_entry_width
        ldb     #8
        lda     INITIAL_ENTRY_STATE
        cmpa    #ENTRY_WALKOUT
        blo     pew_store
        cmpa    #ENTRY_OFFSCREEN
        bhi     pew_store
        ldb     #160
        subb    PLAYER_FB+1
        bcs     pew_zero
        cmpb    #8
        bls     pew_store
        ldb     #8
pew_store
        stb     PLAYER_DX
        rts
pew_zero
        clrb
        bra     pew_store

        else
player_compose_entry
        bsr     player_visible_rows
        ; Clear the complete stage before decoding, including all nonvisible
        ; rows.  This is stage RAM, not a framebuffer read.
        ldx     #PLAYER_STAGE
        ldy     #64
        clra
        clrb
pce_clear_stage
        std     ,x++
        leay    -1,y
        bne     pce_clear_stage

        ; Capture only clean destination rows for this owner.  Zero rows do
        ; not access the framebuffer and remain invalid in the ledger.
        lda     PLAYER_VISIBLE_ROWS
        beq     pce_no_visible
        sta     PLAYER_ROW
        ldx     PLAYER_FB
        ldu     PLAYER_BG_PTR
        ldy     #PLAYER_STAGE
pce_capture_row
        ldd     ,x++
        std     ,u++
        std     ,y++
        ldd     ,x++
        std     ,u++
        std     ,y++
        ldd     ,x++
        std     ,u++
        std     ,y++
        ldd     ,x++
        std     ,u++
        std     ,y++
        leax    152,x
        dec     PLAYER_ROW
        bne     pce_capture_row
        lda     #1
        sta     PLAYER_BG_VALID
        bra     pce_decode
pce_no_visible
        clr     PLAYER_BG_VALID
pce_decode
        lda     PLAYER_FACE
        lsla
        lsla
        adda    PLAYER_ANIM
        lbsr    sparse_player_stream
        ldx     #PLAYER_STAGE
        lbsr    sparse_blit_stage

        ; Commit only the bounded visible prefix.  At logical row 192 the
        ; count is zero, so the new rectangle receives no framebuffer access.
        lda     PLAYER_VISIBLE_ROWS
        beq     pce_done
        sta     PLAYER_ROW
        ldx     #PLAYER_STAGE
        ldu     PLAYER_FB
pce_commit_row
        lbsr    copy_native_row
        leau    152,u
        dec     PLAYER_ROW
        bne     pce_commit_row
pce_done
        rts

; visible_rows = max(0,min(16,192-y)), where PLAYER_FB is the row-major
; framebuffer pointer.  Entry positions are at or below row 168, so reducing
; from row 160 keeps the division bounded while retaining the exact pointer.
player_visible_rows
        ldd     PLAYER_FB
        cmpd    #$8400
        blo     pvr_full
        subd    #$8400
        ldu     #160
pvr_row_loop
        cmpd    #160
        blo     pvr_row_done
        subd    #160
        leau    1,u
        bra     pvr_row_loop
pvr_row_done
        tfr     u,d
        cmpb    #192
        bhs     pvr_zero
        stb     PLAYER_VISIBLE_ROWS
        lda     #192
        suba    PLAYER_VISIBLE_ROWS
        cmpa    #16
        bls     pvr_store
        lda     #16
pvr_store
        sta     PLAYER_VISIBLE_ROWS
        rts
pvr_full
        lda     #16
        sta     PLAYER_VISIBLE_ROWS
        rts
pvr_zero
        clr     PLAYER_VISIBLE_ROWS
        rts

        endc

        ifeq    PERSISTENT_FB
copy_two_fb_rows
        ldy     #2
ctfr_row
        ldd     ,u++
        std     ,x++
        ldd     ,u++
        std     ,x++
        ldd     ,u++
        std     ,x++
        ldd     ,u++
        std     ,x++
        leax    152,x
        leay    -1,y
        bne     ctfr_row
        rts
        endc

; Render a gate transition against hidden physical framebuffer pages $2C-$2F.
; The GIME continues scanning live pages $30-$33. Only the exact gate union and
; player footprint are copied in and published; all resident drawing code runs
; unchanged through the temporary PAR1-PAR4 mapping.
gate_compose_impl
        lda     RENDER_GATE_ID
        beq     gci_done
        ifne    PERSISTENT_FB
        tst     GATE_COMPOSE_MODE
        bne     gci_final
        jsr     draw_gate_transition
        bra     gci_mark_overlap
gci_final
        jsr     restore_gate_diagonal_dots
        jsr     draw_gate_transition
gci_mark_overlap
        jsr     mark_gate_enemy_overlap
        else
        deca
        sta     GATE_WORK_ID
        sta     GATE_ID
        lbsr    gate_compute_region
        lbsr    gate_region_to_shadow
        lbsr    gate_set_player_region
        lbsr    gate_region_to_shadow
        lbsr    gate_map_shadow
        jsr     gate_render_hidden
        lbsr    gate_map_live
        lda     GATE_WORK_ID
        sta     GATE_ID
        lbsr    gate_compute_region
        lbsr    gate_region_from_shadow
        lbsr    gate_set_player_region
        lbsr    gate_region_from_shadow
        endc
gci_done
        lda     #$34
        sta     GIME_PAR5
        rts

        ifeq    PERSISTENT_FB
gate_compute_region
        lda     GATE_WORK_ID
        ldb     #3
        mul
        ldx     #maze_gates
        leax    d,x
        lda     ,x
        sta     GATE_X
        suba    #2
        sta     GATE_START_X
        lda     GATE_X
        inca
        sta     GATE_END_X
        lda     1,x
        sta     GATE_Y
        suba    #2
        sta     GATE_START_Y
        lda     GATE_Y
        inca
        sta     GATE_END_Y

        ldx     #gate_redraw_neighbors
        ldb     GATE_WORK_ID
        lda     b,x
        beq     gcr_dimensions
        deca
        ldb     #3
        mul
        ldx     #maze_gates
        leax    d,x
        lda     ,x
        suba    #2
        cmpa    GATE_START_X
        bhs     gcr_neighbor_end_x
        sta     GATE_START_X
gcr_neighbor_end_x
        lda     ,x
        inca
        cmpa    GATE_END_X
        bls     gcr_neighbor_start_y
        sta     GATE_END_X
gcr_neighbor_start_y
        lda     1,x
        suba    #2
        cmpa    GATE_START_Y
        bhs     gcr_neighbor_end_y
        sta     GATE_START_Y
gcr_neighbor_end_y
        lda     1,x
        inca
        cmpa    GATE_END_Y
        bls     gcr_dimensions
        sta     GATE_END_Y

gcr_dimensions
        lda     GATE_END_X
        suba    GATE_START_X
        inca
        lsla
        lsla
        sta     GATE_RECT_WIDTH
        lda     GATE_END_Y
        suba    GATE_START_Y
        inca
        lsla
        lsla
        lsla
        sta     GATE_RECT_ROWS

        lda     GATE_START_Y
        ldb     #5
        mul
        tfr     b,a
        clrb
        addd    #$2000
        std     GATE_RECT_FB
        lda     GATE_START_X
        adda    #8
        lsla
        lsla
        tfr     a,b
        clra
        addd    GATE_RECT_FB
        std     GATE_RECT_FB
        rts

gate_set_player_region
        ldd     PLAYER_FB
        std     GATE_RECT_FB
        lda     #8
        sta     GATE_RECT_WIDTH
        lda     #16
        sta     GATE_RECT_ROWS
        rts

gate_map_shadow
        lda     #FB_SCRATCH_PAGE0
        sta     GIME_PAR1
        inca
        sta     GIME_PAR1+1
        inca
        sta     GIME_PAR1+2
        inca
        sta     GIME_PAR1+3
        rts
        endc

gate_map_live
        lda     #LIVE_PAGE0
        ifne    PERSISTENT_FB
        tst     FB_INIT_STATE
        beq     gml_map
        tst     FB_BACK_ID
        beq     gml_map
        lda     #FB_B_PAGE0
gml_map
        endc
        sta     GIME_PAR1
        inca
        sta     GIME_PAR1+1
        inca
        sta     GIME_PAR1+2
        inca
        sta     GIME_PAR1+3
        rts

; X is a live framebuffer address. Map the corresponding shadow physical page
; at $A000 and return U at the identical offset inside that page.
        ifeq    PERSISTENT_FB
gate_map_shadow_window
        tfr     x,d
        cmpa    #$40
        blo     gmsw_page0
        cmpa    #$60
        blo     gmsw_page1
        cmpa    #$80
        blo     gmsw_page2
        lda     #FB_SCRATCH_PAGE0+3
        bra     gmsw_map
gmsw_page0
        lda     #FB_SCRATCH_PAGE0
        bra     gmsw_map
gmsw_page1
        lda     #FB_SCRATCH_PAGE0+1
        bra     gmsw_map
gmsw_page2
        lda     #FB_SCRATCH_PAGE0+2
gmsw_map
        sta     GATE_SHADOW_PAGE
        sta     GIME_PAR5
        tfr     x,d
        anda    #$1F
        addd    #$A000
        tfr     d,u
        rts

gate_region_to_shadow
        ldx     GATE_RECT_FB
        lda     GATE_RECT_ROWS
        sta     GATE_COPY_ROWS
        lbsr    gate_map_shadow_window
grts_row
        lda     GATE_RECT_WIDTH
        sta     GATE_COPY_COUNT
grts_byte
        lda     ,x+
        sta     ,u+
        cmpu    #$C000
        bne     grts_byte_done
        inc     GATE_SHADOW_PAGE
        lda     GATE_SHADOW_PAGE
        sta     GIME_PAR5
        ldu     #$A000
grts_byte_done
        dec     GATE_COPY_COUNT
        bne     grts_byte
        dec     GATE_COPY_ROWS
        beq     grts_done
        ldb     #160
        subb    GATE_RECT_WIDTH
        abx
        clra
        leau    d,u
        cmpu    #$C000
        blo     grts_row
        leau    -$2000,u
        inc     GATE_SHADOW_PAGE
        lda     GATE_SHADOW_PAGE
        sta     GIME_PAR5
        bra     grts_row
grts_done
        lda     #$34
        sta     GIME_PAR5
        rts

gate_region_from_shadow
        ldx     GATE_RECT_FB
        lda     GATE_RECT_ROWS
        sta     GATE_COPY_ROWS
        lbsr    gate_map_shadow_window
grfs_row
        lda     GATE_RECT_WIDTH
        sta     GATE_COPY_COUNT
grfs_byte
        lda     ,u+
        sta     ,x+
        cmpu    #$C000
        bne     grfs_byte_done
        inc     GATE_SHADOW_PAGE
        lda     GATE_SHADOW_PAGE
        sta     GIME_PAR5
        ldu     #$A000
grfs_byte_done
        dec     GATE_COPY_COUNT
        bne     grfs_byte
        dec     GATE_COPY_ROWS
        beq     grfs_done
        ldb     #160
        subb    GATE_RECT_WIDTH
        abx
        clra
        leau    d,u
        cmpu    #$C000
        blo     grfs_row
        leau    -$2000,u
        inc     GATE_SHADOW_PAGE
        lda     GATE_SHADOW_PAGE
        sta     GIME_PAR5
        bra     grfs_row
grfs_done
        lda     #$34
        sta     GIME_PAR5
        rts
        endc

draw_enemy_stage
        lbsr   enemy_frame_number
        bsr    sparse_enemy_stream
        lbsr    sparse_blit_stage
        rts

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
player_draw_impl
        lda     PLAYER_FACE
        lsla
        lsla
        adda    PLAYER_ANIM
        bsr    sparse_player_stream
        bsr    sparse_blit_fb
        rts

; Resolve A's always-mapped enemy index entry and map its stream page.
; @audit {"id":"sprite-index","kind":"index","symbol":"SPARSE_ENEMY_INDEX_ADDR","producer":"sparse-index","domain":"Frame ordinal; three bytes per frame, physical page plus big-endian stream address","encoding":"Map index page, fetch page/address, map payload page; packed offset is relocatable","bounds":[0,65535],"index_bytes":"gmc-bootstrap:SPARSE_ENEMY_INDEX_BYTES","index_page":"SPARSE_ENEMY_PAYLOAD_PAGE","stride":3,"mirrors":[["SPARSE_ENEMY_INDEX_ADDR","gmc-bootstrap:SPARSE_ENEMY_INDEX_ADDR"],["SPARSE_ENEMY_PAYLOAD_PAGE","gmc-bootstrap:SPARSE_ENEMY_PAYLOAD_PAGE"]]}
sparse_enemy_stream
        ldb     #3
        mul
; @audit-use {"id": "sprite-index", "symbol": "SPARSE_ENEMY_INDEX_ADDR"}
        ldu     #SPARSE_ENEMY_INDEX_ADDR
        leau    d,u
        lda     #SPARSE_ENEMY_PAYLOAD_PAGE
        sta     GIME_PAR5
        ldd     1,u
        pshs    d
        lda     ,u
        sta     GIME_PAR5
        puls    u
        rts

; Resolve A's always-mapped player index entry and map its stream page.
; @audit {"id":"player-sprite-index","kind":"index","symbol":"SPARSE_PLAYER_INDEX_ADDR","producer":"sparse-index","domain":"Frame ordinal; three bytes per frame, physical page plus big-endian stream address","encoding":"Map index page, fetch page/address, map payload page; packed offset is relocatable","bounds":[0,65535],"index_bytes":"gmc-bootstrap:SPARSE_PLAYER_INDEX_BYTES","index_page":"SPARSE_PLAYER_PAYLOAD_PAGE","stride":3,"mirrors":[["SPARSE_PLAYER_INDEX_ADDR","gmc-bootstrap:SPARSE_PLAYER_INDEX_ADDR"],["SPARSE_PLAYER_PAYLOAD_PAGE","gmc-bootstrap:SPARSE_PLAYER_PAYLOAD_PAGE"]]}
sparse_player_stream
        ldb     #3
        mul
; @audit-use {"id": "player-sprite-index", "symbol": "SPARSE_PLAYER_INDEX_ADDR"}
        ldu     #SPARSE_PLAYER_INDEX_ADDR
        leau    d,u
        lda     #SPARSE_PLAYER_PAYLOAD_PAGE
        sta     GIME_PAR5
        ldd     1,u
        pshs    d
        lda     ,u
        sta     GIME_PAR5
        puls    u
        rts

; Decode shared destination deltas into the mapped BACK framebuffer.
sparse_blit_fb
        bra     sbf_delta
sbf_partial
        andb    #$7F
sbf_partial_byte
        lda     ,u+
        anda    ,x
        ora     ,u+
        sta     ,x+
        decb
        bne     sbf_partial_byte
sbf_delta
        ldb     ,u+
        cmpb    #$FF
        beq     sbf_extended
        abx
sbf_command
        ldb     ,u+
        bmi     sbf_partial
        cmpb    #5
        beq     sbf_opaque5
        cmpb    #4
        blo     sbf_opaque_small
        beq     sbf_opaque4
        cmpb    #6
        beq     sbf_opaque6
sbf_opaque_byte
        lda     ,u+
        sta     ,x+
        decb
        bne     sbf_opaque_byte
        bra     sbf_delta
sbf_opaque_small
        ; Measured gameplay favors lengths 1/3 over 2; keep length 5 first.
        cmpb    #2
        blo     sbf_opaque1
        beq     sbf_opaque2
sbf_opaque3
        ldd     ,u++
        std     ,x++
        bra     sbf_opaque1
sbf_opaque5
        pulu    d,y
        std     ,x++
        sty     ,x++
sbf_opaque1
        lda     ,u+
        sta     ,x+
        bra     sbf_delta
sbf_opaque6
        pulu    d,y
        std     ,x++
        sty     ,x++
sbf_opaque2
        ldd     ,u++
        std     ,x++
        bra     sbf_delta
sbf_opaque4
        pulu    d,y
        std     ,x++
        sty     ,x++
        bra     sbf_delta
sbf_extended
        ldd     ,u++
        beq     sparse_decode_done
        leax    d,x
        leau    1,u
        bra     sbf_command

sparse_decode_done
        lda     #$34
        sta     GIME_PAR5
        rts

; Decode shared destination deltas into the 8-byte-wide actor stage.
sparse_blit_stage
sbs_delta
        ldb     ,u+
        cmpb    #$FF
        beq     sbs_extended
        bitb    #$80
        beq     sbs_add_delta
        subb    #152
sbs_add_delta
        abx
sbs_command
        ldb     ,u+
        bmi     sbs_partial
sbs_opaque_byte
        lda     ,u+
        sta     ,x+
        decb
        bne     sbs_opaque_byte
        bra     sbs_delta
sbs_partial
        andb    #$7F
sbs_partial_byte
        lda     ,u+
        anda    ,x
        ora     ,u+
        sta     ,x+
        decb
        bne     sbs_partial_byte
        bra     sbs_delta
sbs_extended
        ldd     ,u++
        beq     sparse_decode_done
        ldb     ,u+
        abx
        bra     sbs_command

draw_vegetable_stage
        ifne ADAPTIVE_RENDERING
        ; The existing page-$39 prefix is 2294+832+896 bytes. The builder
        ; checks this index placement before extending its boot stream.
; @audit {"id":"vegetable-stage-index","kind":"index","symbol":"VEGETABLE_SPARSE_INDEX","requires_symbol":"VEGETABLE_SPARSE_INDEX","producer":"vegetable-sparse","domain":"Stage0/1 selects frame0; stage2..18 selects frame1..17; stages19..255 clamp to17","encoding":"Three-byte page/address entries in the existing boot-expanded page39 payload; decoder restores page34","bounds":[40960,49151],"index_bytes":"VEGETABLE_SPARSE_INDEX_BYTES","index_page":"VEGETABLE_SPARSE_PAGE","stride":3}
VEGETABLE_SPARSE_INDEX equ $AFB6
VEGETABLE_SPARSE_INDEX_BYTES equ 54
VEGETABLE_SPARSE_PAGE equ $39
        lda     STAGE
        beq     dvs_sparse_first
        deca
        cmpa    #18
        blo     dvs_sparse_index
        lda     #17
        bra     dvs_sparse_index
dvs_sparse_first
        clra
dvs_sparse_index
        ldb     #3
        mul
; @audit-use {"id":"vegetable-stage-index","symbol":"VEGETABLE_SPARSE_INDEX","requires_symbol":"VEGETABLE_SPARSE_INDEX"}
        ldu     #VEGETABLE_SPARSE_INDEX
        leau    d,u
        lda     #$39
        sta     GIME_PAR5
        ldu     1,u
        lbra    sparse_blit_stage
        else
        pshs    x
        lda     STAGE
        beq     dvs_first
        deca
        cmpa    #18
        blo     dvs_indexed
        lda     #17
dvs_indexed
        ldb     #SPRITE_SOURCE_SIZE
        mul
        ldy     #vegetable_sprites
        leay    d,y
        bra     dvs_draw
dvs_first
        ldy     #vegetable_sprites
dvs_draw
        puls    x
        ldu     #sprite_attr0_pairs
        ; Fall through to the compact vegetable painter.
        endc

; Expand one 64-byte 2bpp source into a compact 128-byte 4bpp surface.
blit_stage_sprite
        lda     #SPRITE_SOURCE_SIZE
        sta     STAGE_COUNT
bss_source
        lda     ,y+
        sta     STAGE_SOURCE
        lsra
        lsra
        lsra
        lsra
        lda     a,u
        bsr    merge_stage_pixel
        lda     STAGE_SOURCE
        anda    #$0F
        lda     a,u
        bsr    merge_stage_pixel
        dec     STAGE_COUNT
        bne     bss_source
        rts

merge_stage_pixel
        sta     STAGE_PIXEL
        clrb
        bita    #$F0
        bne     msp_high
        orb     #$F0
msp_high
        bita    #$0F
        bne     msp_low
        orb     #$0F
msp_low
        andb    ,x
        orb     STAGE_PIXEL
        stb     ,x+
        rts

capture_zone_bg
        ldu     #ENEMY_ZONE_FB
        ldx     #ENEMY_ZONE_BG
        lda     #ENEMY_ZONE_ROWS
        sta     ENEMY_ROW
        lbsr    copy_fb_rows
        ; Fall through after capturing the complete clean nest underlay.

; Expand the four stage-selected dormant frames once when the authoritative
; nest background is captured. Animation frames then publish one native
; 16-by-16 rectangle without sparse decoding or a 16-by-32 rebuild.
; @audit {"id":"nest-background","kind":"background","symbol":"ENEMY_ZONE_BG","owner":"Enemy nest compositor","extent":"Clean base: ENEMY_ZONE_ROWS (32) x 8 = 256 bytes at ENEMY_ZONE_BG. Composed dormant cache: four 128-byte frames = 512 bytes at ENEMY_NEST_CACHE.","clean_source":"capture_zone_bg captures the actor-free nest base. build_enemy_nest_cache copies its lower 128 bytes and composes each dormant frame; composed cache pixels are not an actor-free save-under.","capture":["capture_zone_bg","build_enemy_nest_cache"],"restore":["compose_enemy_zone"],"draw":["compose_enemy_animation"],"validity":["ENTITY_CACHE_COLOR"],"invalidation":["colour_prepare_nest","roam_mark_underlay"],"publication":["framebuffer_capture_back"],"order":"Hydrate selected BACK metadata; restore affected actor closure; capture clean pixels; draw actors; publish metadata. Declaration, not control-flow proof.","overlap":"Closure restoration must remove overlapping actors before capture. A/B owner metadata follows the selected framebuffer, not the actor alone.","verifier":["scripts/verify_enemy_framebuffer.py"]}
build_enemy_nest_cache
        lda     ENEMY_ANIM
        pshs    a
        clr     ENEMY_ANIM
        clr     ENEMY_WORK
        ldu     #ENEMY_NEST_CACHE
benc_frame
        pshs    u
        ldx     #ENEMY_ZONE_BG+128
        ldu     #ENEMY_ZONE_STAGE
        bsr    copy_nest_128
        ldx     #ENEMY_ZONE_STAGE
        ldb     #0
        lbsr    draw_enemy_stage
        puls    u
        ldx     #ENEMY_ZONE_STAGE
        bsr    copy_nest_128
        inc     ENEMY_ANIM
        lda     ENEMY_ANIM
        cmpa    #4
        blo     benc_frame
        puls    a
        sta     ENEMY_ANIM
        rts

copy_nest_128
        ldy     #64
bnc_copy
        ldd     ,x++
        std     ,u++
        leay    -1,y
        bne     bnc_copy
        rts

; Resident main.s aliases these immutable bytes at the fixed tail address
; $17A0. Keep this block below the shared ACTOR_STAGE at $1800.
copy_native_row
        ldd     ,x++
        std     ,u++
        ldd     ,x++
        std     ,u++
        ldd     ,x++
        std     ,u++
        ldd     ,x++
        std     ,u++
        rts

        ifne    PERSISTENT_FB
        zmb     $17A0-*
        endc
object_mask_lut
        fcb     $FF,$F0,$F0,$F0,$0F,$00,$00,$00
        fcb     $0F,$00,$00,$00,$0F,$00,$00,$00
object_red_lut
        fcb     $00,$00,$01,$04,$00,$00,$01,$04
        fcb     $10,$10,$11,$14,$40,$40,$41,$44
object_yellow_lut
        fcb     $00,$00,$02,$04,$00,$00,$02,$04
        fcb     $20,$20,$22,$24,$40,$40,$42,$44
object_blue_lut
        fcb     $00,$00,$03,$04,$00,$00,$03,$04
        fcb     $30,$30,$33,$34,$40,$40,$43,$44
object_skull_lut
        fcb     $00,$00,$06,$06,$00,$00,$06,$06
        fcb     $60,$60,$66,$66,$60,$60,$66,$66

framebuffer_back_meta
        ldu     #FB_META_A
        tst     FB_BACK_ID
        beq     fbm_done
        ldu     #FB_META_B
fbm_done
        rts

enemy_runtime_end
        end
