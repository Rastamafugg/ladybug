; DOC-002 source-contract mirror contract MENU_TICK profile=presentation: Dispatch fresh Attract and menu input during selected-screen loading and Attract runtime.
; DOC-002 source-contract mirror contract menu_runtime_dispatch profile=presentation: Call the page-$24 menu updater for fresh input or pending Attract repaint work, restore PAR5 to $34, and return to the caller.
; DOC-002 source-contract mirror contract MENU_SCAN profile=input: Call the banked scanner, which may route a safe automatic-loop wake.
        ifndef ADAPTIVE_RENDERING
ADAPTIVE_RENDERING equ 0
        endc
; DOC-002 source-contract mirror contract install_demo_runtime profile=presentation: Install demo runtime.
; DOC-002 source-contract mirror contract install_highscore_runtime profile=presentation: Install highscore runtime.
; DOC-002 source-contract mirror contract install_instruction_runtime profile=presentation: Install instruction runtime.
; DOC-002 source-contract mirror contract start_screen_no_instruction_install profile=presentation: Restart the selected map stream and map its BACK without reinstalling the Instructions runtime.
; DOC-002 source-contract mirror contract load_done_publish profile=presentation: Queue the completed BACK for VBORD and enter the mode associated with the loaded screen.
        include "ladybug_shared_mode.inc"
        ifne COMPLETE_PROFILE
; FEAT-002 low-RAM presentation flow, copied to $1900 during GMC boot.
; DOC-002 source-contract mirror begins. Canonical definitions:
; wiki/internal/implementation/routine-catalog.html
; DOC-002 source-contract mirror profile copy Inputs: Source and destination identities, bounded count or stream metadata, and any required mapped page
; DOC-002 source-contract mirror profile copy Outputs: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; DOC-002 source-contract mirror profile copy Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile copy Reads: The declared source stream, table, framebuffer rows, or metadata record
; DOC-002 source-contract mirror profile copy Writes: Only the declared bounded destination record, cache, row range, or scratch fields
; DOC-002 source-contract mirror profile copy Side effects: May temporarily map a required GIME page while moving or decoding data
; DOC-002 source-contract mirror profile copy Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; DOC-002 source-contract mirror profile input Inputs: PIA input state, prior sampled state, and axis or key selection
; DOC-002 source-contract mirror profile input Outputs: Normalized input state, edge bits, or axis sample
; DOC-002 source-contract mirror profile input Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile input Reads: PIA registers and prior input samples
; DOC-002 source-contract mirror profile input Writes: Owned input state and temporary PIA scan selection
; DOC-002 source-contract mirror profile input Side effects: Temporarily drives keyboard or joystick scan hardware
; DOC-002 source-contract mirror profile input Invariants: PIA control and drive state are restored to the runtime convention before return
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
; DOC-002 source-contract mirror contract cold_ptr profile=copy: Resolve a pointer into the currently mapped presentation cold payload.
; DOC-002 source-contract mirror contract cold_read_byte profile=copy: Read one byte from the presentation cold payload while preserving mapping ownership.
; DOC-002 source-contract mirror contract colour_surface profile=render: Apply a generated sparse nibble-colour stream to a selected 16-by-16 presentation surface.
; DOC-002 source-contract mirror contract colour_tile profile=render: Replace every nonzero packed pixel pair in one selected 8-by-8 instruction tile.
; DOC-002 source-contract mirror contract draw_actor_overlay profile=render: Draw the selected presentation actor stream into the current presentation destination.
; DOC-002 source-contract mirror contract draw_cell profile=render: Draw cell.
; DOC-002 source-contract mirror contract draw_tile_id profile=render: Draw tile id.
; DOC-002 source-contract mirror contract PRES_MAIN_DYNAMIC_TEXT profile=render: Render one dynamic glyph or graphic descriptor at the supplied destination, routing glyphs to the shared mask-font renderer and graphics to the presentation blitter.
; DOC-002 source-contract mirror contract draw_score_value profile=presentation: Render packed-BCD scores right-aligned within the caller-provided digit span using B as the HUD color, blanking leading zeroes, preserving internal zeroes, showing an all-zero value as one zero, and restoring the caller's PAR5 mapping before return.
; DOC-002 source-contract mirror contract draw_score_value_short profile=presentation: Render two packed-BCD bytes through the shared score painter using B as the HUD color, blanking leading zeroes and restoring the caller's PAR5 mapping before return.
; DOC-002 source-contract mirror contract draw_score_value_digit profile=presentation: Render one score digit in HUD_COLOR or a blank leading cell, set the significance flag when the first nonzero digit is encountered, and advance Y by one tile.
; DOC-002 source-contract mirror contract start_screen profile=presentation: Load the requested screen; clear menu repeat and shared P1 validity on complete-profile screen changes, initialize Instructions player fields to score zero, stage one, and no lives, multiplier, SPECIAL, or EXTRA progress before marking that snapshot ready; Level Start resets bonus state only for Attract preview or fresh-game context.
; DOC-002 source-contract mirror contract gameplay_reentry profile=presentation: Restore gameplay mappings and state after presentation releases the interval.
; DOC-002 source-contract mirror contract init_gameplay profile=presentation: Prepare Attract preview and fresh-game Level Start before display; skip next-stage context so SPECIAL/EXTRA progress persists while its multiplier resets.
; DOC-002 source-contract mirror contract install_aux_runtime profile=presentation: Install aux runtime.
; DOC-002 source-contract mirror contract map_back profile=copy: Map back.
; DOC-002 source-contract mirror contract presentation_flow_tick profile=presentation: Dispatch the current presentation interval and return retain or release status.
; DOC-002 source-contract mirror contract scan_keys profile=input: Scan keys and, in complete profile, route an eligible automatic-loop wake.
; DOC-002 source-contract mirror contract timer profile=presentation: Advance and return the current presentation interval timer.
; DOC-002 source-contract mirror ends.
        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_presentation.inc"
        include "ladybug_presentation_symbols.inc"
        include "ladybug_audio_symbols.inc"
        include "audio_layout.inc"
        include "gmc_loading.inc"

PAR1    equ $FFA1
PAR2    equ $FFA2
PAR3    equ $FFA3
PAR4    equ $FFA4
PAR5    equ $FFA5

; === Variable ===
; Name: HUD_COLOR
; Type: Variable
; Category: presentation
; Summary: Shared HUD foreground colour.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Consumed by the resident glyph renderer.
; === End ===
HUD_COLOR equ $0029

; === Workspace ===
; Name: HUD_P1_SCORE
; Type: Workspace
; Category: presentation
; Summary: Start of the player-one HUD snapshot.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instructions setup clears eight score and progress bytes starting here.
; === End ===
HUD_P1_SCORE equ $02A0

; === Variable ===
; Name: MENU_REPEAT_DIR
; Type: Variable
; Category: presentation
; Summary: Held menu repeat direction.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: A complete-profile map change disarms it.
; === End ===
MENU_REPEAT_DIR equ $02D6
PIA_DA  equ $FF00
PIA_CRA equ $FF01
PIA_DB  equ $FF02
PIA_CRB equ $FF03
PRESENTATION_MODULE_DRAW equ $0821
PRESENTATION_HOLD_BEGIN equ $06C5
PRESENTATION_HOLD_TICK equ $06C7
PRESENTATION_ATTRACT_OVERLAY equ $06C9
PRES_MAIN_HIGHSCORE_PHASE_ENTRY equ $AC40
PRESENTATION_INTERMISSION_STAGE_ENTRY equ $B900
INSTRUCTION_RUNTIME_TICK equ $0300
DEMO_RUNTIME_TICK equ $0300
AUDIO_INIT_EXEC equ $0303
BLIT_TILE equ PRES_MAIN_BLIT_TILE
SPARSE_ENEMY_PAYLOAD_PAGE equ $35
SPARSE_PLAYER_PAYLOAD_PAGE equ $39
SPARSE_ENEMY_INDEX_ADDR equ $A000
SPARSE_PLAYER_INDEX_ADDR equ $A000
PRESENTATION_GAMEPLAY_TILES equ $E3D0
ATTRACT_PLAYER_DST equ $661C
ATTRACT_ENEMY_DST equ $2CA4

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
PLAYER_FB equ $000B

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
PLAYER_BG_PTR equ $00A2

; === Variable ===
; Name: INITIAL_ENTRY_STATE
; Type: Variable
; Category: presentation
; Summary: Automatic maze-entry state.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: A nonzero state prevents a held start from replacing the active entrant.
; === End ===
INITIAL_ENTRY_STATE equ $00A0
ENTRY_WAIT_STAGE equ 1

; === Variable ===
; Name: PLAYER_BG_VALID
; Type: Variable
; Category: presentation
; Summary: Player save-under validity flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The actor is restored only when the save record is valid.
; === End ===
PLAYER_BG_VALID equ $006A

; === Workspace ===
; Name: PLAYER_BG
; Type: Workspace
; Category: presentation
; Summary: Default player save-under workspace.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: Resident player save buffer when the default pointer is selected.
; Side effects: None.
; Invariants: Screen completion restores this base pointer before clearing validity.
; === End ===
PLAYER_BG equ $A300

; === Variable ===
; Name: BACK_ID
; Type: Variable
; Category: framebuffer
; Summary: Hidden framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: Zero maps A at page $30; nonzero maps B at $2C.
; === End ===
BACK_ID equ $0090

; === Variable ===
; Name: PENDING
; Type: Variable
; Category: framebuffer
; Summary: Framebuffer publication request.
; Deep dive: framebuffer-publication
; Reads: Resident vertical-border interrupt and foreground publication guards.
; Writes: Foreground publication producers and the resident vertical-border interrupt.
; Side effects: None.
; Invariants: The interrupt handler consumes this flag at the vertical border.
; === End ===
PENDING equ $0091

; === Variable ===
; Name: ACTIVE
; Type: Variable
; Category: framebuffer
; Summary: Foreground framebuffer work flag.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Hydration and frame helpers use it to coordinate outstanding work.
; === End ===
ACTIVE  equ $0098

; === Variable ===
; Name: FB_INIT_STATE
; Type: Variable
; Category: framebuffer
; Summary: Framebuffer initialization state.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Legacy gameplay setup marks initialization after shared reset.
; === End ===
FB_INIT_STATE equ $009A

; === Workspace ===
; Name: FB_META_A
; Type: Workspace
; Category: presentation
; Summary: Start of the two gameplay framebuffer ledgers.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Legacy reentry clears both owner ledgers up to FB_META_END.
; === End ===
FB_META_A equ $A900
FB_META_END equ $AB00
ENTITY_TABLE equ $A380
ENTITY_SKULL equ 1
DEATH   equ $004D
DEATH_T equ $003A

; === Variable ===
; Name: STAGE_PENDING
; Type: Variable
; Category: presentation
; Summary: Pending stage advance flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The normal dispatcher checks it before moving into Level Start.
; === End ===
STAGE_PENDING equ $0026
JOY_DIR equ $0005
PLAYER_DIR equ $0006
PLAYER_FACE equ $0007
PLAYER_WANT equ $000F
PLAYER_MANUAL equ $0018
PLAYER_STEP equ $0008
PLAYER_CELL_X equ $0009
PLAYER_CELL_Y equ $000A
SCORE   equ $001D
RF_STAGE equ $40
DIR_N   equ 0
DIR_E   equ 1
DIR_S   equ 2
DIR_W   equ 3
DIR_NONE equ $FF

MODE_NORMAL equ 0
MODE_LOAD equ 1
MODE_ATTRACT equ 2
MODE_INSTRUCTIONS equ 3
MODE_DEMO equ 4
MODE_PRESENTATION_UI equ 5
MODE_LEVEL equ 6
MODE_GAMEOVER equ 7
MODE_NAME equ 8
MODE_INTERMISSION equ 9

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
PRES_INTERMISSION equ $00A8
PRESENTATION_ROTATION_TICKS equ 558 ; shared Attract and high-score hold
PRES_CONTEXT_NEXT_STAGE equ 2
PRES_CONTEXT_DEMO_HIGH_SCORE equ 3

        ifne    COMPLETE_PROFILE
ATTRACT_OVERLAY_ENABLED equ 1
        else
        ifeq    BUG011_DEVELOPMENT_PROFILE
ATTRACT_OVERLAY_ENABLED equ 1
        else
ATTRACT_OVERLAY_ENABLED equ 0
        endc
        endc

        org $1900

; The dispatcher has two jobs: establish the phase owners on its first call, then decide who
; owns each foreground interval. A zero return lets the normal simulation run. Retaining the
; interval lets presentation complete an input, rendering or transition step before gameplay
; resumes.
;
; === Subroutine ===
; Name: presentation_flow_tick
; Type: Subroutine
; Category: presentation
; Summary: Initialize presentation once, service input and audio as configured, then dispatch the foreground interval by mode.
; Deep dive: screen-flow-and-intermissions
; Arguments: Direct page $00; foreground interval at the resident entry.
; Returns: A=0 releases to gameplay, A=1 retains the interval.
; Clobbers: A, B, X, Y, U, CC via dispatched handler.
; Reads: PRES_MAGIC, PRES_MODE, input edges and profile-selected phase owners.
; Writes: Presentation mode, timers and handler-owned state.
; Side effects: May compose or queue BACK, or hand the interval to another overlay.
; Invariants: The resident interrupt handler owns FRONT publication.
; Other entry points: None
; === End ===
presentation_flow_tick
        lda     <PRES_MAGIC      ; Read the initialization signature into A.
        cmpa    #$A5             ; Compare A with $A5, leaving the result in the flags.
        beq     pft_helper_ready ; If equal to $A5, skip reinstalling presentation phase owners.
        ifne COMPLETE_PROFILE
        lda     #AUDIO_RUNTIME_PAGE ; Use audio runtime page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     AUDIO_INSTALL_EXEC ; Install the selected audio runtime through its banked entry.
        endc
        ifeq COMPLETE_PROFILE
        lbsr    install_aux_runtime ; Use the profile-selected installer for the low-RAM auxiliary slot.
        endc
pft_helper_ready
        ifne COMPLETE_PROFILE
        jsr     AUDIO_SERVICE_GATEWAY ; Service the selected audio backend.
        endc
        ifeq    HIGHSCORE_TEST_PROFILE
        lbsr    scan_keys        ; Collect new key edges or delegate to the complete banked input owner.
        ifne COMPLETE_PROFILE
pft_pause_check
        ldx     #$8024           ; TP_PAUSE_CHECK, page-$27 controller
        jsr     PRES_MAIN_TP_CALL ; Invoke the two-player controller gateway at the entry in X.
        tsta                     ; Test A without changing it.
        beq     pft_pause_done   ; When equal or zero, branch to pft_pause_done.
        clra                    ; QUIT goes directly to Attract
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
pft_pause_done
        endc
        endc
        lda     <PRES_MAGIC      ; Read the initialization signature into A.
        cmpa    #$A5             ; Compare A with $A5, leaving the result in the flags.
        beq     pft_ready        ; If equal to $A5, dispatch the already initialized phase.
        lda     #$A5             ; Use $A5 in A.
        sta     <PRES_MAGIC      ; Save A as the initialization signature.
        clr     <PRES_MODE       ; Clear foreground presentation mode to zero.
        clr     <PRES_CONTEXT    ; Clear Level Start or presentation context to zero.
        clr     <PRES_DEMO_CAUSE ; Clear demo exit bookkeeping to zero.
        clr     <PRES_DEMO_ROUTE ; Clear demo route cursor to zero.
        clr     <PRES_ACTOR_FRAME ; Clear current sparse actor frame to zero.
        ifne    HIGHSCORE_TEST_PROFILE
        lda     #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Use map enter high score in A.
        else
        lda     #PRESENTATION_MAP_ATTRACT ; Use map attract in A.
        endc
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
pft_ready
        ifne    HIGHSCORE_TEST_PROFILE
        lbra    pft_dispatch     ; Enter mode dispatch after setup and input checks.
        endc

; Mode dispatch happens after the first-use and input checks. The branch to a phase handler
; shares the original call frame, so the handler's A value reaches the foreground loop
; directly.
pft_dispatch
        lda     <PRES_MODE       ; Read the foreground presentation mode into A.
        beq     normal_tick      ; When equal or zero, branch to normal_tick.
        cmpa    #MODE_LOAD       ; Compare A with mode load, leaving the result in the flags.
        lbeq    load_tick        ; If equal to mode load, branch to load_tick.
        cmpa    #MODE_ATTRACT    ; Compare A with mode attract, leaving the result in the flags.
        lbeq    attract_tick     ; If equal to mode attract, branch to attract_tick.
        ifne    BUG011_DEVELOPMENT_PROFILE
        cmpa    #MODE_INSTRUCTIONS ; Compare A with mode instructions, leaving the result in the flags.
        lbeq    instructions_tick ; If equal to mode instructions, branch to instructions_tick.
        endc
        ifne    COMPLETE_PROFILE
        cmpa    #MODE_DEMO       ; Compare A with mode demo, leaving the result in the flags.
        lbeq    demo_tick        ; If equal to mode demo, branch to demo_tick.
        else
        ifeq    BUG011_DEVELOPMENT_PROFILE
        cmpa    #MODE_DEMO       ; Compare A with mode demo, leaving the result in the flags.
        lbeq    demo_tick        ; If equal to mode demo, branch to demo_tick.
        endc
        endc
        cmpa    #MODE_PRESENTATION_UI ; Compare A with mode presentation ui, leaving the result in the flags.
        lbeq    presentation_ui_tick ; If equal to mode presentation ui, branch to presentation_ui_tick.
        cmpa    #MODE_LEVEL      ; Compare A with mode level, leaving the result in the flags.
        lbeq    level_tick       ; If equal to mode level, branch to level_tick.
        ifne    HIGHSCORE_TEST_PROFILE
        cmpa    #MODE_GAMEOVER   ; Compare A with mode gameover, leaving the result in the flags.
        lbeq    gameover_tick    ; If equal to mode gameover, branch to gameover_tick.
        cmpa    #MODE_NAME       ; Compare A with mode name, leaving the result in the flags.
        lbeq    name_tick        ; If equal to mode name, branch to name_tick.
        lbra    attract_tick     ; Continue at attract_tick.
        else
        ifne    BUG011_DEVELOPMENT_PROFILE
        ifne    COMPLETE_PROFILE
        jmp     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
        else
        lbra    attract_tick     ; Continue at attract_tick.
        endc
        else
        cmpa    #MODE_GAMEOVER   ; Compare A with mode gameover, leaving the result in the flags.
        lbeq    gameover_tick    ; If equal to mode gameover, branch to gameover_tick.
        lbra    name_tick        ; Continue at name_tick.
        endc
        endc

        ifne    COMPLETE_PROFILE

; === Subroutine ===
; Name: install_aux_runtime
; Type: Subroutine
; Category: copy
; Summary: Use the profile-selected installer for the low-RAM auxiliary slot.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: Page-$24 auxiliary image staged by the loader.
; Returns: Phase-selected runtime installed at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Generated source address and byte count for the selected image.
; Writes: The low-RAM overlay slot and PAR5.
; Side effects: Assembler alias for install_instruction_runtime; dispatch and effects belong to the target.
; Invariants: Caller owns the phase transition before replacing live low-RAM code.
; Other entry points: None
; === End ===
install_aux_runtime equ install_instruction_runtime
        else

; === Subroutine ===
; Name: install_aux_runtime
; Type: Subroutine
; Category: copy
; Summary: Use the profile-selected installer for the low-RAM auxiliary slot.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: Page-$24 auxiliary image staged by the loader.
; Returns: Phase-selected runtime installed at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Generated source address and byte count for the selected image.
; Writes: The low-RAM overlay slot and PAR5.
; Side effects: Replaces the previous overlay image.
; Invariants: Caller owns the phase transition before replacing live low-RAM code.
; Other entry points: None
; === End ===
install_aux_runtime
        ifne    BUG011_DEVELOPMENT_PROFILE
        ldx     #PRESENTATION_INSTRUCTION_RUNTIME_ADDRESS ; Point X at runtime address.
        ldu     #PRESENTATION_INSTRUCTION_RUNTIME_BYTES ; Point U at runtime bytes.
        else
        ldx     #PRESENTATION_DEMO_RUNTIME_ADDRESS ; Point X at demo runtime address.
        ldu     #PRESENTATION_DEMO_RUNTIME_BYTES ; Point U at demo runtime bytes.
        endc
        lda     #$24             ; Select the staged presentation page value in A.
        bra     install_aux_runtime_copy ; Join the common low-RAM overlay copy.
        endc

        ifne    COMPLETE_PROFILE

; === Subroutine ===
; Name: install_instruction_runtime
; Type: Subroutine
; Category: copy
; Summary: Install the staged development Instructions owner in the low-RAM slot.
; Deep dive: screen-flow-and-intermissions
; Arguments: Staged Instructions payload and generated length available.
; Returns: Image copied at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Page-$24 Instructions image and generated byte count.
; Writes: Low overlay RAM and PAR5.
; Side effects: Joins the shared copy loop.
; Invariants: The source image fits the reserved execution slot.
; Other entry points: None
; === End ===
install_instruction_runtime
        ldx     #PRESENTATION_INSTRUCTION_RUNTIME_ADDRESS ; Point X at runtime address.
        ldu     #PRESENTATION_INSTRUCTION_RUNTIME_BYTES ; Point U at runtime bytes.
        lda     #$24             ; Select the staged presentation page value in A.
        bra     install_aux_runtime_copy ; Join the common low-RAM overlay copy.

; === Subroutine ===
; Name: install_demo_runtime
; Type: Subroutine
; Category: copy
; Summary: Install the staged demo owner in the low-RAM slot.
; Deep dive: screen-flow-and-intermissions
; Arguments: Staged demo payload and generated length available.
; Returns: Image copied at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Page-$24 demo image and generated byte count.
; Writes: Low overlay RAM and PAR5.
; Side effects: Joins the shared copy loop.
; Invariants: The source image fits the reserved execution slot.
; Other entry points: None
; === End ===
install_demo_runtime
        ldx     #PRESENTATION_DEMO_RUNTIME_ADDRESS ; Point X at demo runtime address.
        ldu     #PRESENTATION_DEMO_RUNTIME_BYTES ; Point U at demo runtime bytes.
        lda     #$24             ; Select the staged presentation page value in A.
        bra     install_aux_runtime_copy ; Join the common low-RAM overlay copy.

; === Subroutine ===
; Name: install_highscore_runtime
; Type: Subroutine
; Category: copy
; Summary: Install the staged ranking and name-entry owner in the low-RAM slot.
; Deep dive: screen-flow-and-intermissions
; Arguments: Staged high-score payload and generated length available.
; Returns: Image copied at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Page-$24 ranking image and generated byte count.
; Writes: Low overlay RAM and PAR5.
; Side effects: Falls through to the shared copy loop.
; Invariants: The source image fits the reserved execution slot.
; Other entry points: None
; === End ===
install_highscore_runtime
        ldx     #PRESENTATION_HIGHSCORE_RUNTIME_ADDRESS ; Point X at highscore runtime address.
        ldu     #PRESENTATION_HIGHSCORE_RUNTIME_BYTES ; Point U at highscore runtime bytes.
        lda     #$24             ; Select the staged presentation page value in A.
        endc

; The source is staged in page $24 and execution is elsewhere while the loop overwrites the
; previous low-RAM owner. A positive generated length in Y controls the copy independently
; of the source and destination addresses.
;
; === Subroutine ===
; Name: install_aux_runtime_copy
; Type: Subroutine
; Category: copy
; Summary: Copy a staged phase-owner image into the shared execution slot.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A=source bank, X=mapped source address, U=positive byte count.
; Returns: Source and destination pointers advanced, Y=0 and PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Exactly U input bytes from the selected page.
; Writes: Exactly U bytes from $0300 and PAR5.
; Side effects: Changes the owner of the low executable overlay.
; Invariants: The helper executes outside the slot it replaces.
; Other entry points: None
; === End ===
install_aux_runtime_copy
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        exg     u,y              ; Exchange U and Y for the next register or owner handoff.
        ldu     #$0300           ; Use $0300 in U.
install_aux_runtime_byte
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        sta     ,u+              ; Write A to the byte at U and advance U by 1.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     install_aux_runtime_byte ; While -1,y is nonzero, branch to install_aux_runtime_byte.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with the new overlay installed and game-state RAM mapped.

        ifne COMPLETE_PROFILE
        include "two_player.inc"
        endc

; Normal play lends the foreground interval to a new screen only at a safe state boundary.
; Complete-profile intermissions are checked before the audio guard, but share the stage
; handoff's wait for restoration and gate animation.
;
; === Subroutine ===
; Name: normal_tick
; Type: Subroutine
; Category: presentation
; Summary: Choose between normal gameplay, stage handoff and game-over presentation.
; Deep dive: screen-flow-and-intermissions
; Arguments: Foreground dispatch with PRES_MODE=0.
; Returns: A=0 continues gameplay, A=1 retains for presentation.
; Clobbers: A, B, X, Y, U, CC via screen/stage helpers.
; Reads: Turn, death, stage, input and intermission state.
; Writes: PRES_CONTEXT and state of any newly started screen.
; Side effects: Complete builds can install and enter the intermission overlay.
; Invariants: Stage handoff waits for player restoration; complete builds also wait for the gate animation to settle.
; Other entry points: None
; === End ===
normal_tick
        ifne    COMPLETE_PROFILE
        tst     <PRES_INTERMISSION ; Test the pending word-reward kind for zero or a set sign bit.
        bne     normal_intermission ; While pending word-reward kind is nonzero, branch to normal_intermission.
        endc
        jsr     AUDIO_GUARD_RAM  ; Poll the resident transition guard before ordinary stage or game-over work.
        bne     normal_hold      ; While nonzero or unequal, return presentation's retain status.
        ifne COMPLETE_PROFILE
        lda     TURN_STATE       ; Read the two-player turn state into A.
        cmpa    #TURN_LEVEL      ; Compare A with turn level, leaving the result in the flags.
        beq     normal_level     ; If equal to turn level, branch to normal_level.
        endc
        lda     <DEATH           ; Read the gameplay death state into A.
        cmpa    #4               ; Compare A with 4, leaving the result in the flags.
        bne     normal_stage     ; If different from 4, branch to normal_stage.
        ifne    HIGHSCORE_TEST_PROFILE
        lda     #PRESENTATION_MAP_GAME_OVER ; Use map game over in A.
        else
        ifne    BUG011_DEVELOPMENT_PROFILE
        ifne    COMPLETE_PROFILE
        ; Complete installs phase owners before loading the screen selector.
        else
        lda     #PRESENTATION_MAP_ATTRACT ; Use map attract in A.
        endc
        else
        lda     #PRESENTATION_MAP_GAME_OVER ; Use map game over in A.
        endc
        endc
        ifne    COMPLETE_PROFILE
        bsr     install_highscore_runtime ; Install the staged ranking and name-entry owner in the low-RAM slot.
        lda     #PRESENTATION_MAP_GAME_OVER ; Use map game over in A.
        endc
        bra     normal_begin_screen ; Start loading the selected screen.
normal_stage
        tst     <STAGE_PENDING   ; Test the pending stage advance flag for zero or a set sign bit.
        beq     normal_start     ; When pending stage advance flag is zero, branch to normal_start.
        ifne    COMPLETE_PROFILE
normal_intermission
        endc
        lda     <$51            ; publish restored player before stage handoff
        ora     <$19            ; GATE_ANIM_ID: settle the turnstile first
        bne     normal_game      ; While nonzero or unequal, release this interval to the normal gameplay loop.
        ifne    COMPLETE_PROFILE
        lda     #$24             ; Select the staged presentation page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jmp     PRESENTATION_INTERMISSION_STAGE_ENTRY ; Tail-enter the staged intermission copy stub.
        else
        jsr     PRES_MAIN_NEXT_STAGE ; Run resident next-stage initialization on BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        sta     <PRES_CONTEXT    ; Save A as the Level Start or presentation context.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        bra     normal_begin_screen ; Start loading the selected screen.
        endc
normal_start
        tst     INITIAL_ENTRY_STATE ; Test the automatic maze-entry state for zero or a set sign bit.
        bne     normal_game       ; held start cannot replace an active entrant
        lda     <PRES_EVENT      ; Read the fresh presentation input edges into A.
        bita    #1               ; Test mask 1 against A without changing the register.
        beq     normal_game      ; When 1 is zero, release this interval to the normal gameplay loop.
normal_level
        lda     #1               ; Use 1 in A.
        sta     <PRES_CONTEXT    ; Save A as the Level Start or presentation context.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
normal_begin_screen
        bsr     start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
normal_hold
        lda     #1               ; Set the foreground retain status.
        rts                      ; Return A=1 to retain this foreground interval.
normal_game
        clra                     ; Clear A to zero.
        rts                      ; Return A=0 to the interval caller.

; Keep the selected screen identity separate from the decoder cursors. Hydrating a second
; framebuffer owner can reset the cursors for the same map without replacing the low-RAM
; runtime.
;
; === Subroutine ===
; Name: start_screen
; Type: Subroutine
; Category: presentation
; Summary: Select a map, reset its run decoder, and map the destination BACK.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=generated map selector.
; Returns: Map loading initialized; no register status.
; Clobbers: A, B, X, Y, U, CC via initialization and hold helpers.
; Reads: PRES_SCREEN, PRES_CONTEXT and generated map directory.
; Writes: PRES_SCREEN, PRES_MODE, decode cursors, and profile-specific HUD/menu state.
; Side effects: May install the Instructions overlay, reset the session or start the presentation hold.
; Invariants: Complete profile preserves next-stage context; reuse entry skips overlay initialization.
; Other entry points: None
; === End ===
start_screen
        ifne COMPLETE_PROFILE
        cmpa    <PRES_SCREEN     ; Compare A with selected map number, leaving the result in the flags.
        beq     menu_screen_retained ; If equal to selected map number, keep already initialized menu state.
        clr     $E0              ; Clear $E0 to zero.
        clr     $E1             ; retire menu replay before another phase
        ; Disarm repeat even when the same key stays down across the change.
        clr     MENU_REPEAT_DIR  ; Clear held menu repeat direction to zero.
        ldb     #$3F             ; Use $3F in B.
        stb     $DF              ; Save B as the $DF.
        clr     HUD_PLAYER_VALID ; Clear hud player valid to zero.
menu_screen_retained
        endc
        sta     <PRES_SCREEN     ; Save A as the selected map number.
        ifeq    HIGHSCORE_TEST_PROFILE
        ifne    COMPLETE_PROFILE
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with map attract, leaving the result in the flags.
        bne     start_screen_context_ready ; If different from map attract, branch to start_screen_context_ready.
        clr     <PRES_CONTEXT    ; Clear Level Start or presentation context to zero.
        ldb     #1               ; Use 1 in B for the next flag, count or status.
        jsr     TP_MAIN_NEW_SESSION ; Initialize a resident session using the player count in B.
        lda     <PRES_SCREEN     ; Read the selected map number into A.
start_screen_context_ready
        endc
        ifne    COMPLETE_PROFILE
        jsr     init_gameplay    ; Prepare gameplay assets and mapping for Level Start when the context requires it.
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS ; Compare A with map instructions, leaving the result in the flags.
        bne     start_screen_instruction_check_done ; If different from map instructions, branch to start_screen_instruction_check_done.
        ldx     #HUD_P1_SCORE    ; Point X at hud p1 score.
        ldb     #8               ; Use 8 in B.
start_screen_clear_player_hud
        clr     ,x+              ; Clear byte at X and advance X by 1 to zero.
        decb                     ; Count down B; Z marks zero.
        bne     start_screen_clear_player_hud ; While nonzero or unequal, branch to start_screen_clear_player_hud.
        lda     #1               ; Use 1 in A.
        sta     HUD_P1_STAGE     ; Save A as the hud p1 stage.
        sta     HUD_PLAYER_VALID ; Save A as the hud player valid.
        clra                     ; Clear A to zero.
start_screen_instruction_check_done
        tsta                     ; Test A without changing it.
        bne     start_screen_no_instruction_install ; While nonzero or unequal, branch to start_screen_no_instruction_install.
start_screen_instruction_install
        lbsr    install_instruction_runtime ; Install the staged development Instructions owner in the low-RAM slot.
        lda     <PRES_SCREEN     ; Read the selected map number into A.

; At this join, the map selector is already in A and any auxiliary installation has been
; handled. The hydration path can enter here to restart at cell zero for its second owner.
;
; === Subroutine ===
; Name: start_screen_no_instruction_install
; Type: Subroutine
; Category: presentation
; Summary: Restart map hydration without overwriting the installed low-RAM overlay.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=current map selector; PRES_SCREEN already records that screen.
; Returns: Map decoder and BACK set up for another pass.
; Clobbers: A, B, X, Y, U, CC via mapping and hold helpers.
; Reads: Generated map directory and PRES_SCREEN.
; Writes: PRES_MODE, PRES_IN, PRES_RUN, PRES_CELL, PRES_X, PRES_Y and PRES_DST.
; Side effects: Maps the second owner during a held presentation load.
; Invariants: Caller selects the intended BACK owner before entering.
; Other entry points: None
; === End ===
start_screen_no_instruction_install
        endc
        endc
        tfr     a,b              ; Pass the value in A onward in B.
        aslb                     ; Double B, shifting its high bit into carry.
        ifne    HIGHSCORE_TEST_PROFILE+COMPLETE_PROFILE
        ldx     #PRES_MAIN_MAP_STREAM_OFFSETS ; Point X at main map stream offsets.
        else
        leax    map_stream_offsets,pcr ; Address map stream offsets relative to the current code in X.
        endc
        ldd     b,x              ; Read the word at X+B into D.
        std     PRES_IN          ; Save D as the 16-bit cold stream cursor.
        clr     PRES_RUN         ; Clear packet or render loop count to zero.
        lda     #MODE_LOAD       ; Use mode load in A.
        sta     <PRES_MODE       ; Save A as the foreground presentation mode.
        clra                     ; Clear A to zero.
        clrb                     ; Clear B to zero.
        std     PRES_CELL        ; Save D as the 16-bit decoded map cell count.
        std     PRES_X           ; Save D as the decoded map column.
start_screen_map
        ldd     #$2000           ; Use $2000 in D.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
        lbsr    map_back         ; Map the four framebuffer pages for the current hidden owner.
        lda     <PRES_SCREEN     ; Read the selected map number into A.
        cmpa    #PRESENTATION_MAP_LEVEL_START ; Compare A with map level start, leaving the result in the flags.
        beq     start_screen_done ; If equal to map level start, branch to start_screen_done.
start_screen_hold
        jsr     PRESENTATION_HOLD_BEGIN ; Start the hold protocol for the selected screen.
start_screen_done
        rts                      ; Return with the selected map ready to decode into BACK.

; Negative hold states give the interval to the hold helper. Otherwise the incremental run
; decoder works up to 32 cells from the current stream, retaining the run and raster cursors
; for its next slice.
;
; === Subroutine ===
; Name: load_tick
; Type: Subroutine
; Category: presentation
; Summary: Decode up to 32 cells of the current map and handle completed-screen publication.
; Deep dive: screen-flow-and-intermissions
; Arguments: Foreground presentation dispatch during MODE_LOAD.
; Returns: A=1 on the ordinary load path; delegated helpers supply their own status.
; Clobbers: A, B, X, Y, U, CC via map and phase helpers.
; Reads: Cold run packets, decode cursor, screen and hold state.
; Writes: Mapped BACK pixels, decode state, hold and publication state.
; Side effects: Complete builds can service pending menu commands before decoding.
; Invariants: Cells advance in row order; the interrupt handler publishes pending BACK.
; Other entry points: None
; === End ===
load_tick
        ifne COMPLETE_PROFILE
        tst     <BOOT_LOADING_OWNER ; Test the boot loading owner for zero or a set sign bit.
        bmi     menu_load_continue ; If the value is negative, resume map decoding.
        lda     <PRES_SCREEN     ; Read the selected map number into A.
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with map attract, leaving the result in the flags.
        beq     menu_load_event  ; If equal to map attract, branch to menu_load_event.
        cmpa    #PRESENTATION_MAP_HIGH_SCORE ; Compare A with map high score, leaving the result in the flags.
        beq     menu_load_discard_event ; If equal to map high score, branch to menu_load_discard_event.
        cmpa    #PRESENTATION_MAP_OPTIONS ; Compare A with map options, leaving the result in the flags.
        blo     menu_load_continue ; If unsigned below the threshold, resume map decoding.
menu_load_event
        tst     <$D0             ; Test the $D0 for zero or a set sign bit.
        beq     menu_load_continue ; When $D0 is zero, resume map decoding.

; === Subroutine ===
; Name: menu_runtime_dispatch
; Type: Subroutine
; Category: presentation
; Summary: Run the banked menu updater for a fresh event or queued repaint.
; Deep dive: screen-flow-and-intermissions
; Arguments: Page-$24 menu payload available; shared menu state initialized.
; Returns: A=1; PAR5 restored to $34.
; Clobbers: A, B, X, Y, U, CC via menu tick.
; Reads: Menu event, screen and repaint state.
; Writes: Menu state, PAR5 and menu-owned rendering state.
; Side effects: The updater may start a new screen or queue a repaint.
; Invariants: The return path restores the game-state page before any caller resumes.
; Other entry points: None
; === End ===
menu_runtime_dispatch
        lda     #$24             ; Select the staged presentation page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     MENU_TICK        ; Call the menu runtime in the page-$24 window.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
menu_load_discard_event
        clr     <$D0             ; Clear $D0 to zero.
menu_load_continue
        endc
        lda     PRES_HOLD_STATE  ; Read the held-publication phase into A.
        bpl     load_tick_normal ; If the value is nonnegative, give this tick to incremental map decoding.
        jmp     PRESENTATION_HOLD_TICK ; Delegate this interval to the held-publication helper.
load_tick_normal
        lda     #32              ; Use 32 in A.
        sta     PRES_ROWS        ; Save A as the remaining cells in the current load slice.

; Each new run loads a count and tile ID. In the complete map stream, IDs starting at 174
; also carry a colour byte. Advance the destination even for a complete-profile $FF skip
; cell, so authored cell positions stay aligned with the raster.
load_cells
        ldd     PRES_CELL        ; Read the 16-bit decoded map cell count into D.
        cmpd    #PRESENTATION_MAP_BYTES ; Compare D with map bytes, leaving the result in the flags.
        bhs     load_done        ; If unsigned at or above the threshold, complete the hidden surface and prepare publication.
        tst     PRES_RUN         ; Test the packet or render loop count for zero or a set sign bit.
        bne     load_value_ready ; While packet or render loop count is nonzero, draw another cell from the current run.
        lbsr    cold_read_byte   ; Read the next mapped stream byte and advance its logical cursor.
        sta     PRES_RUN         ; Save A as the packet or render loop count.
        lbsr    cold_read_byte   ; Read the next mapped stream byte and advance its logical cursor.
        sta     PRES_VALUE       ; Save A as the map tile or recolour temporary.
        cmpa    #174             ; Compare A with 174, leaving the result in the flags.
        blo     load_value_ready ; If unsigned below the threshold, draw another cell from the current run.
        lbsr    cold_read_byte   ; Read the next mapped stream byte and advance its logical cursor.
        sta     $29              ; Save A as the $29.
load_value_ready
        ldb     PRES_VALUE       ; Read the map tile or recolour temporary into B.
        lbsr    draw_cell        ; Paint or skip a map cell and advance the destination by one tile.
        dec     PRES_RUN         ; Count down packet or render loop count; Z marks zero.
        inc     PRES_CELL+1      ; Advance low byte of the 16-bit decoded map cell count by one.
        bne     load_advance     ; While low byte of the 16-bit decoded map cell count is nonzero, advance the map column after accounting for the cell.
        inc     PRES_CELL        ; Advance 16-bit decoded map cell count by one.

; Forty four-byte tiles fill one packed scanline. The cell painter has already advanced
; through those 160 bytes, so add seven more scanlines (1120 bytes) to move from the end of
; one tile row to the start of the next.
load_advance
        inc     PRES_X           ; Advance decoded map column by one.
        lda     PRES_X           ; Read the decoded map column into A.
        cmpa    #40              ; Compare A with 40, leaving the result in the flags.
        blo     load_next        ; If unsigned below the threshold, continue within the current load budget.
        clr     PRES_X           ; Clear decoded map column to zero.
        inc     PRES_Y           ; Advance decoded map row by one.
        ldd     PRES_DST         ; Read the 16-bit drawing destination into D.
        addd    #1120            ; Add 1120 to D.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
load_next
        dec     PRES_ROWS        ; Count down remaining cells in the current load slice; Z marks zero.
        bne     load_cells       ; While remaining cells in the current load slice is nonzero, decode the next map cell within this slice.
        ifne    COMPLETE_PROFILE
        lda     $29              ; Read the $29 into A.
        pshs    a                ; Save A on the system stack.
        lda     #$24             ; Select the staged presentation page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     PRES_STAGE_SLICE ; Render the banked stage-panel slice before returning to map work.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        puls    a                ; Recover A from the system stack.
        sta     $29              ; Save A as the $29.
        endc
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return A=1 so the next interval can decode the next slice.

; After the last static cell, finish any screen-specific overlay while BACK is still hidden.
; A held screen goes through both owners before ordinary ticks resume.
load_done
        ifne    COMPLETE_PROFILE
        lda     #$24             ; Select the staged presentation page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     $B080           ; existing page-$24 helper: stage panel
        lda     #$34            ; restore game-state page before later helpers
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        endc
        ifeq    COMPLETE_PROFILE
        ldb     PRES_SCREEN      ; Read the selected map number into B.
        cmpb    #PRESENTATION_MAP_INSTRUCTIONS ; Compare B with map instructions, leaving the result in the flags.
        bne     load_done_no_cucumber ; If different from map instructions, branch to load_done_no_cucumber.
        ldd     #PRESENTATION_INSTRUCTION_CUCUMBER_STREAM ; Use cucumber stream in D.
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        tfr     x,u              ; Pass the value in X onward in U.
        ldx     #PRESENTATION_INSTRUCTION_CUCUMBER_DST ; Point X at cucumber dst.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
load_done_no_cucumber
        endc
        ifne    HIGHSCORE_TEST_PROFILE
        ldb     PRES_SCREEN      ; Read the selected map number into B.
        cmpb    #PRESENTATION_MAP_HIGH_SCORE ; Compare B with map high score, leaving the result in the flags.
        beq     load_done_dynamic_high ; If equal to map high score, branch to load_done_dynamic_high.
        cmpb    #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Compare B with map enter high score, leaving the result in the flags.
        bne     load_done_dynamic_ready ; If different from map enter high score, branch to load_done_dynamic_ready.
        jsr     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
        bra     load_done_dynamic_ready ; Continue at load_done_dynamic_ready.
load_done_dynamic_high
        ifne    COMPLETE_PROFILE
        lbsr    install_demo_runtime ; Install the staged demo owner in the low-RAM slot.
        endc
        jsr     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
load_done_dynamic_ready
        else
        ifne    COMPLETE_PROFILE
        ldb     PRES_SCREEN      ; Read the selected map number into B.
        cmpb    #PRESENTATION_MAP_HIGH_SCORE ; Compare B with map high score, leaving the result in the flags.
        blo     load_done_dynamic_ready ; If unsigned below the threshold, branch to load_done_dynamic_ready.
        cmpb    #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Compare B with map enter high score, leaving the result in the flags.
        bhi     load_done_dynamic_ready ; If unsigned above the threshold, branch to load_done_dynamic_ready.
load_done_dynamic_owner
        jsr     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
load_done_dynamic_ready
        endc
        endc
        lda     PRES_HOLD_STATE  ; Read the held-publication phase into A.
        beq     load_done_publish ; When equal or zero, request publication of the completed BACK.
        cmpa    #PRES_HOLD_HYDRATE ; Compare A with hold hydrate, leaving the result in the flags.
        bne     load_done_publish ; If different from hold hydrate, request publication of the completed BACK.
        lda     PRES_SCREEN      ; Read the selected map number into A.
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with map attract, leaving the result in the flags.
        bne     load_done_hold_plain ; If different from map attract, capture the hidden surface without an actor overlay.
        ifne    ATTRACT_OVERLAY_ENABLED
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_ACTOR_PHASE ; Save A as the selected actor overlay phase.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     PRESENTATION_ATTRACT_OVERLAY ; Render the next actor presentation update on BACK.
        bra     load_done_hold_owner ; Continue the held two-owner hydration sequence.
        else
        bra     load_done_hold_plain ; Capture the hidden surface without an actor overlay.
        endc
load_done_hold_plain
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        clr     PLAYER_BG_VALID  ; Clear player save-under validity flag to zero.
        jsr     PRES_MAIN_FB_CAPTURE ; Capture the completed framebuffer owner metadata.

; The hold path points CPU writes at each owner in sequence. The first pass exchanges
; front/back IDs and restarts the map; the second restores the ID order before normal
; publication.
load_done_hold_owner
        tst     PRES_HOLD_OWNER  ; Test the hydration owner marker for zero or a set sign bit.
        lbmi    BOOT_LOADING_HYDRATE ; If the value is negative, branch to BOOT_LOADING_HYDRATE.
        bne     load_done_hold_second ; While nonzero or unequal, branch to load_done_hold_second.
        inc     PRES_HOLD_OWNER  ; Advance hydration owner marker by one.
        ldd     FB_FRONT_ID      ; Read the published framebuffer owner ID into D.
        exg     a,b              ; Exchange A and B for the next register or owner handoff.
        std     FB_FRONT_ID      ; Save D as the published framebuffer owner ID.
        lda     PRES_SCREEN      ; Read the selected map number into A.
        ifne    COMPLETE_PROFILE
        lbsr    start_screen_no_instruction_install ; Restart map hydration without overwriting the installed low-RAM overlay.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        else
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        endc
        rts                      ; Retain the interval while the second owner loads.
load_done_hold_second
        orcc    #$10             ; Mask IRQ before the shared publication or owner update.
        ldd     FB_FRONT_ID      ; Read the published framebuffer owner ID into D.
        exg     a,b              ; Exchange A and B for the next register or owner handoff.
        std     FB_FRONT_ID      ; Save D as the published framebuffer owner ID.
        ; Both owners are hydrated. Retire the hold before publishing BACK.
        clr     <PRES_HOLD_STATE ; Clear held-publication phase to zero.
        clr     <ACTIVE          ; Clear foreground framebuffer work flag to zero.

; Separate composition from visibility: set the pending flag with IRQ masked, then select
; the new foreground dispatch mode. The vertical-border interrupt uses the pending flag to
; publish the completed BACK.
;
; === Subroutine ===
; Name: load_done_publish
; Type: Subroutine
; Category: presentation
; Summary: Queue the completed BACK for vertical-border publication and initialize the next mode.
; Deep dive: framebuffer-publication
; Arguments: BACK contains the completed map; PRES_SCREEN identifies its mode table entry.
; Returns: A=1; PAR5=$34.
; Clobbers: A, B, X, CC.
; Reads: PRES_SCREEN and the screen-to-mode table.
; Writes: PENDING, PRES_MODE, phase and timing state, player save-under state and PAR5.
; Side effects: Masks IRQ while setting PENDING, then reenables IRQ.
; Invariants: The interrupt handler consumes PENDING to publish BACK.
; Other entry points: None
; === End ===
load_done_publish
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        orcc    #$10             ; Mask IRQ around the shared publication request store.
        lda     #1               ; Prepare the pending flag value for the vertical-border IRQ.
        sta     PENDING          ; Save A as the framebuffer publication request.
        andcc   #$EF             ; Reenable IRQ so the interrupt handler can publish the queued frame.
        ifne    HIGHSCORE_TEST_PROFILE+COMPLETE_PROFILE
        ldx     #PRES_MAIN_SCREEN_MODES ; Point X at main screen modes.
        else
        ldx     #screen_modes    ; Point X at screen_modes.
        endc
        ldb     PRES_SCREEN      ; Read the selected map number into B.
        lda     b,x              ; Read the byte at X+B into A.
        sta     <PRES_MODE       ; Save A as the foreground presentation mode.
load_done_normal
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_PHASE       ; Save A as the screen-local script phase.
        ldd     #PLAYER_BG       ; Use player bg in D.
        std     PLAYER_BG_PTR    ; Save D as the 16-bit player save-under pointer.
        clr     PLAYER_BG_VALID  ; Clear player save-under validity flag to zero.
load_timer_reset
        clr     PRES_TIMER       ; Clear 16-bit presentation clock to zero.
        clr     PRES_TIMER+1     ; Clear low byte of the 16-bit presentation clock to zero.
        clr     <PRES_IDLE_ORIGIN ; Clear 16-bit Attract idle origin to zero.
        clr     <PRES_IDLE_ORIGIN+1 ; Clear low byte of the 16-bit Attract idle origin to zero.
        ifne    ATTRACT_OVERLAY_ENABLED
        ; Startup leaves page-$34 scratch untouched. Invalidate the BUG-081
        ; clock tag after PAR5 was restored to $34, before the logo can tick.
        clr     $A8FF            ; Clear $A8FF to zero.
        endc
        ifne    HIGHSCORE_TEST_PROFILE
        clr     PRES_NAME_TIMER_PHASE ; Clear name countdown frame counter to zero.
        clr     PRES_NAME_TIMER_BOX ; Clear next name countdown box index to zero.
        endc
        lda     #1               ; Return the retain status for the newly loaded phase.
        rts                      ; Return A=1 after resetting the next mode's timer and phase state.

; === Subroutine ===
; Name: draw_cell
; Type: Subroutine
; Category: render
; Summary: Paint or skip a map cell and advance the destination by one tile.
; Deep dive: screen-flow-and-intermissions
; Arguments: B=map tile ID; PRES_DST=next tile in mapped BACK.
; Returns: PRES_DST advances four bytes.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: PRES_DST and tile data; complete builds treat $FF as skip.
; Writes: Tile pixels when drawn, PRES_DST and renderer scratch.
; Side effects: The tile renderer may select an asset page.
; Invariants: Four bytes represent eight horizontal pixels.
; Other entry points: None
; === End ===
draw_cell
        cmpb    #$FF             ; Compare B with $FF, leaving the result in the flags.
        beq     draw_cell_advance ; If equal to $FF, branch to draw_cell_advance.
        ldy     PRES_DST         ; Read the 16-bit drawing destination into Y.
        jsr    draw_tile_id      ; Draw one static presentation tile or gameplay tile at the supplied destination.
draw_cell_advance
        ldx     PRES_DST         ; Read the 16-bit drawing destination into X.
        leax    4,x              ; Advance X by 4 to the next position.
        stx     PRES_DST         ; Save X as the 16-bit drawing destination.
        rts                      ; Leave PRES_DST at the next tile cell.

; === Subroutine ===
; Name: draw_tile_id
; Type: Subroutine
; Category: render
; Summary: Alias the resident static-text renderer for map cell drawing.
; Deep dive: screen-flow-and-intermissions
; Arguments: B=tile ID; Y=destination in mapped BACK.
; Returns: Tile pixels written; no register status.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Tile ID, generated lookup and tile art.
; Writes: Destination pixels and renderer mapping/scratch.
; Side effects: Assembler alias for PRES_MAIN_STATIC_TEXT; dispatch and effects belong to the target.
; Invariants: Caller supplies space for an 8-by-8 packed-pixel tile.
; Other entry points: None
; === End ===
draw_tile_id equ PRES_MAIN_STATIC_TEXT

; Return X as a CPU pointer into the cold physical page selected by D.
; === Subroutine ===
; Name: draw_raw_tile
; Type: Subroutine
; Category: render
; Summary: Map an already resolved cold 32-byte tile and tail-call the ordinary blitter.
; Deep dive: screen-flow-and-intermissions
; Arguments: D=cold byte offset; Y=destination in mapped BACK.
; Returns: Tile pixels written; return goes directly to the caller.
; Clobbers: A, B, X, Y, U, CC via blitter.
; Reads: Cold tile bytes through the PAR5 window.
; Writes: Destination tile and PAR5.
; Side effects: Leaves the cold asset selected for the blitter.
; Invariants: The authored tile fits within its cold page.
; Other entry points: None
; === End ===
draw_raw_tile
        bsr     cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        exg     x,y              ; Exchange X and Y for the next register or owner handoff.
        jmp     BLIT_TILE        ; Copy the 8-by-8 packed tile from Y to X.

; The high three bits of the 16-bit bundle offset choose one of eight 8 KiB pages. Keep its
; low 13 bits and move the resulting pointer into the $A000 window controlled by PAR5.
;
; === Subroutine ===
; Name: cold_ptr
; Type: Subroutine
; Category: copy
; Summary: Translate a bundle byte offset to its GIME page and $A000-window address.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: D=16-bit offset from the first cold page.
; Returns: X=CPU pointer; D=X; PAR5 selects that page.
; Clobbers: A, B, X, CC.
; Reads: D and the generated first cold page constant.
; Writes: PAR5.
; Side effects: The mapped window is replaced until the next PAR5 write.
; Invariants: The low 13 offset bits index an 8 KiB page.
; Other entry points: None
; === End ===
cold_ptr
        tfr     d,x              ; Keep the full bundle offset in X while extracting the GIME page number.
        tfr     a,b              ; Use a copy of the high offset byte to extract bits 15 through 13.
        rolb                     ; Rotate another high offset bit toward the low three-bit page field.
        rolb                     ; Rotate another high offset bit toward the low three-bit page field.
        rolb                     ; Rotate another high offset bit toward the low three-bit page field.
        rolb                     ; Rotate another high offset bit toward the low three-bit page field.
        andb    #7               ; Keep only the three-bit page index in B.
        addb    #PRESENTATION_COLD_PAGE ; Add cold page to B.
        stb     PAR5             ; Map the physical page in B into the GIME $A000-$BFFF window.
        tfr     x,d              ; Pass the value in X onward in D.
        anda    #$1F             ; Keep the high five bits of the 13-bit offset within the page.
        adda    #$A0             ; Place the page-relative offset in the CPU $A000 window.
        tfr     d,x              ; Keep the full bundle offset in X while extracting the GIME page number.
        rts                      ; Return the mapped pointer or byte with its cold page still selected.

; === Subroutine ===
; Name: cold_read_byte
; Type: Subroutine
; Category: copy
; Summary: Read the next mapped stream byte and advance its logical cursor.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: PRES_IN=offset of the next cold byte.
; Returns: A=byte; X points to that byte in the selected page.
; Clobbers: A, B, X, CC.
; Reads: PRES_IN and the cold bundle.
; Writes: PRES_IN and PAR5.
; Side effects: Leaves the byte's page mapped; the next read can select a different page.
; Invariants: Cursor progression is in bundle offsets so it crosses page boundaries.
; Other entry points: None
; === End ===
cold_read_byte
        ldd     <PRES_IN         ; Read the 16-bit cold stream cursor into D.
        ldx     <PRES_IN         ; Read the 16-bit cold stream cursor into X.
        leax    1,x              ; Advance the logical stream offset before choosing its physical page.
        stx     <PRES_IN         ; Save X as the 16-bit cold stream cursor.
        bsr     cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        lda     ,x               ; Read the byte at X into A.
        rts                      ; Return the mapped pointer or byte with its cold page still selected.

; === Subroutine ===
; Name: map_back
; Type: Subroutine
; Category: copy
; Summary: Map the four framebuffer pages for the current hidden owner.
; Deep dive: framebuffer-publication
; Arguments: BACK_ID=0 for A or 1 for B.
; Returns: PAR1 through PAR4 map BACK; PAR5=$3A.
; Clobbers: A and CC.
; Reads: BACK_ID.
; Writes: PAR1, PAR2, PAR3, PAR4 and PAR5.
; Side effects: Changes CPU access windows while scanout still uses the published FRONT.
; Invariants: Owner A begins at physical page $30 and owner B at $2C.
; Other entry points: None
; === End ===
map_back
        lda     BACK_ID          ; Read the hidden framebuffer owner ID into A.
        bne     map_b            ; While nonzero or unequal, branch to map_b.
        lda     #$30             ; Choose physical pages $30 through $33 for hidden owner A.
        bra     map_store        ; Write the first page register and its three successors.
map_b
        lda     #$2C             ; Choose physical pages $2C through $2F for hidden owner B.
map_store
        sta     PAR1             ; Map the physical page in A into the GIME $2000-$3FFF window.
        inca                     ; Advance A by one.
        sta     PAR2             ; Map the physical page in A into the GIME $4000-$5FFF window.
        inca                     ; Advance A by one.
        sta     PAR3             ; Map the physical page in A into the GIME $6000-$7FFF window.
        inca                     ; Advance A by one.
        sta     PAR4             ; Map the physical page in A into the GIME $8000-$9FFF window.
        lda     #$3A             ; Leave the presentation work page above the four framebuffer windows.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with the hidden framebuffer mapped into PAR1 through PAR4.

; === Subroutine ===
; Name: hold
; Type: Subroutine
; Category: presentation
; Summary: Return the retain status shared by presentation handlers.
; Deep dive: screen-flow-and-intermissions
; Arguments: None.
; Returns: A=1.
; Clobbers: A and CC.
; Reads: None.
; Writes: None.
; Side effects: None.
; Invariants: Only the retain status is returned.
; Other entry points: None
; === End ===
hold
        lda     #1               ; Set the foreground retain status.
        rts                      ; Return A=1 to retain this foreground interval.

; === Subroutine ===
; Name: timer
; Type: Subroutine
; Category: presentation
; Summary: Advance the modulo-65536 interval clock by one tick.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_TIMER=elapsed tick count.
; Returns: D=incremented clock.
; Clobbers: A, B and CC.
; Reads: PRES_TIMER.
; Writes: PRES_TIMER.
; Side effects: None.
; Invariants: May wrap; handlers reset it on screen entry.
; Other entry points: None
; === End ===
timer
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        addd    #1               ; Add 1 to D.
        std     PRES_TIMER       ; Save D as the 16-bit presentation clock.
        rts                      ; Return the updated word tick in D.

; Wait for a final held map to become visible before advancing Attract. New input and queued
; menu repaint have priority over actor animation and the ranking/logo helper, so an
; animation cannot publish a stale highlight.
;
; === Subroutine ===
; Name: attract_tick
; Type: Subroutine
; Category: presentation
; Summary: Run Attract menu replay, timed animation and the automatic screen transition.
; Deep dive: screen-flow-and-intermissions
; Arguments: Attract mode active; hold and input state initialized.
; Returns: A=1 or the delegated menu handler status.
; Clobbers: A, B, X, Y, U, CC via phase helpers.
; Reads: PRES_TIMER, idle origin, PENDING, hold and menu state.
; Writes: Attract clock, overlay or menu state and next map selection.
; Side effects: Menu repaint can consume the interval before actor or ranking refresh.
; Invariants: The final held surface must publish before ordinary Attract work proceeds.
; Other entry points: None
; === End ===
attract_tick
        lda     PRES_HOLD_STATE  ; Read the held-publication phase into A.
        cmpa    #PRES_HOLD_FINAL ; Compare A with hold final, leaving the result in the flags.
        bne     attract_tick_prepare ; If different from hold final, branch to attract_tick_prepare.
        tst     PENDING          ; Test the framebuffer publication request for zero or a set sign bit.
        bne     hold             ; While framebuffer publication request is nonzero, retain the foreground interval.
        clr     PRES_HOLD_STATE  ; Clear held-publication phase to zero.
attract_tick_prepare
        ifne    COMPLETE_PROFILE
        tst     <$D0             ; Test the $D0 for zero or a set sign bit.
        beq     attract_tick_ready ; When $D0 is zero, branch to attract_tick_ready.
        lbra    menu_runtime_dispatch ; Enter the banked menu updater.
        endc
attract_tick_ready
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        ifne    ATTRACT_OVERLAY_ENABLED
        subd    <PRES_IDLE_ORIGIN ; Subtract 16-bit Attract idle origin from D.
        endc
        cmpd    #PRESENTATION_ROTATION_TICKS ; Compare D with rotation ticks, leaving the result in the flags.
        bhs     attract_next     ; If unsigned at or above the threshold, begin the next automatic-rotation screen.
        ifne    COMPLETE_PROFILE
        ; Replay the new highlight on BACK before an overlay can publish it.
        tst     <$E1             ; Test the $E1 for zero or a set sign bit.
        beq     attract_tick_animation ; When $E1 is zero, allow animation after menu repaint has had priority.
        lbsr    menu_runtime_dispatch ; Run the banked menu updater for a fresh event or queued repaint.
        tst     PENDING          ; Test the framebuffer publication request for zero or a set sign bit.
        bne     hold             ; While framebuffer publication request is nonzero, retain the foreground interval.
attract_tick_animation
        endc
        ifne    ATTRACT_OVERLAY_ENABLED
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     PRESENTATION_ATTRACT_OVERLAY ; Render the next actor presentation update on BACK.
        tst     PENDING          ; Test the framebuffer publication request for zero or a set sign bit.
        bne     hold             ; While framebuffer publication request is nonzero, retain the foreground interval.
        ldd     #PRES_MAIN_HIGHSCORE_PHASE_ENTRY ; Use main highscore phase entry in D.
        std     PRES_NAME_PTR    ; Save D as the 16-bit ranking record or phase entry pointer.
        jsr     PRES_MAIN_PAGE24_RESUME ; Enter the selected page-$24 ranking helper using the saved pointer.
        endc
        bra     hold             ; Retain the interval through the common status return.
attract_next
        ifne    BUG011_DEVELOPMENT_PROFILE
        ifne    HIGHSCORE_TEST_PROFILE
        clr     <PRES_CONTEXT    ; Clear Level Start or presentation context to zero.
        endc
        lda     #PRESENTATION_MAP_INSTRUCTIONS ; Use map instructions in A.
        ifne    HIGHSCORE_TEST_PROFILE
        lbsr    install_aux_runtime ; Use the profile-selected installer for the low-RAM auxiliary slot.
        endc
        else
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        endc
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Retain the interval for the newly selected screen.
        ifne    BUG011_DEVELOPMENT_PROFILE

; === Subroutine ===
; Name: instructions_tick
; Type: Subroutine
; Category: presentation
; Summary: Advance the development instruction choreography once its held map has published.
; Deep dive: screen-flow-and-intermissions
; Arguments: Development Instructions mode with its low-RAM runtime installed.
; Returns: A=1; completion starts a Level Start load.
; Clobbers: A, B, X, Y, U, CC via runtime.
; Reads: PRES_TIMER, PENDING and hold state.
; Writes: Clock, hold state, instruction runtime state and next map.
; Side effects: Calls the phase-exclusive $0300 overlay.
; Invariants: The installed $0300 image must be the Instructions owner.
; Other entry points: None
; === End ===
instructions_tick
        lda     PRES_HOLD_STATE  ; Read the held-publication phase into A.
        cmpa    #PRES_HOLD_FINAL ; Compare A with hold final, leaving the result in the flags.
        bne     instructions_tick_ready ; If different from hold final, branch to instructions_tick_ready.
        tst     PENDING          ; Test the framebuffer publication request for zero or a set sign bit.
        bne     hold             ; While framebuffer publication request is nonzero, retain the foreground interval.
        clr     PRES_HOLD_STATE  ; Clear held-publication phase to zero.
instructions_tick_ready
        bsr     timer            ; Advance the modulo-65536 interval clock by one tick.
        jsr     INSTRUCTION_RUNTIME_TICK ; Run the installed $0300 instruction overlay.
instructions_runtime_return
        tsta                     ; Test A without changing it.
        beq     hold             ; When equal or zero, retain the foreground interval.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Retain presentation while Level Start loads.
        endc

; === Subroutine ===
; Name: presentation_ui_tick
; Type: Subroutine
; Category: presentation
; Summary: Dispatch interactive menu or ranking work according to the active screen.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_SCREEN identifies an interactive presentation map.
; Returns: Status from the selected updater.
; Clobbers: A, B, X, Y, U, CC via selected updater.
; Reads: PRES_SCREEN and overlay state.
; Writes: Menu or ranking state and any changed BACK pixels.
; Side effects: May tail-call the banked menu updater or $0300 owner.
; Invariants: The active screen determines which overlay owns the interval.
; Other entry points: None
; === End ===
presentation_ui_tick
        ifne    COMPLETE_PROFILE
        lda     <PRES_SCREEN     ; Read the selected map number into A.
        cmpa    #PRESENTATION_MAP_HIGH_SCORE ; Compare A with map high score, leaving the result in the flags.
        lbeq    menu_runtime_dispatch ; If equal to map high score, enter the banked menu updater.
        cmpa    #PRESENTATION_MAP_OPTIONS ; Compare A with map options, leaving the result in the flags.
        lbhs    menu_runtime_dispatch ; If unsigned at or above the threshold, enter the banked menu updater.
        endc
        jmp     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.

; Level Start's 180-tick dwell is followed by a context-dependent handoff. The complete
; next-stage route releases directly; fresh play and demo wait for the relevant framebuffer
; work and reenter gameplay through their configured route.
;
; === Subroutine ===
; Name: level_tick
; Type: Subroutine
; Category: presentation
; Summary: Hold the Level Start screen, then release to a live turn, next stage or demo.
; Deep dive: screen-flow-and-intermissions
; Arguments: Level Start map active, with its caller-supplied context.
; Returns: A=1 during the hold, A=0 on a gameplay or demo release.
; Clobbers: A, B, X, Y, U, CC via phase helpers.
; Reads: PRES_CONTEXT, elapsed ticks, PENDING and ACTIVE.
; Writes: Mode, context, player entry state and demo route state.
; Side effects: May install the demo image or restart Attract depending on profile.
; Invariants: A continued stage uses the preexisting stage setup; other releases respect pending framebuffer work.
; Other entry points: None
; === End ===
level_tick
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        cmpd    #180             ; Compare D with 180, leaving the result in the flags.
        lblo    hold             ; If unsigned below the threshold, retain the foreground interval.
        ifne    COMPLETE_PROFILE
        lda     <PRES_CONTEXT    ; Read the Level Start or presentation context into A.
        beq     level_tick_demo_check ; When equal or zero, branch to level_tick_demo_check.
        cmpa    #PRES_CONTEXT_NEXT_STAGE ; Compare A with context next stage, leaving the result in the flags.
        bne     live_begin       ; If different from context next stage, return ownership to a live gameplay turn.
        clr     PRES_CONTEXT     ; Clear Level Start or presentation context to zero.
        clr     <PRES_MODE       ; Clear foreground presentation mode to zero.
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.
level_tick_demo_check
        endc
        tst     PENDING          ; Test the framebuffer publication request for zero or a set sign bit.
        ifne    COMPLETE_PROFILE
        lbne    hold             ; While framebuffer publication request is nonzero, retain the foreground interval.
        else
        bne     hold             ; While nonzero or unequal, retain the foreground interval.
        endc
        tst     ACTIVE           ; Test the foreground framebuffer work flag for zero or a set sign bit.
        ifne    COMPLETE_PROFILE
        lbne    hold             ; While foreground framebuffer work flag is nonzero, retain the foreground interval.
        else
        bne     hold             ; While nonzero or unequal, retain the foreground interval.
        endc
        tst     <PRES_CONTEXT    ; Test the Level Start or presentation context for zero or a set sign bit.
        bne     live_begin       ; While Level Start or presentation context is nonzero, return ownership to a live gameplay turn.
        ifne    COMPLETE_PROFILE
        jsr     gameplay_reentry ; Return the CPU windows and render state to gameplay ownership.
        clr     PRES_TIMER       ; Clear 16-bit presentation clock to zero.
        clr     PRES_TIMER+1     ; Clear low byte of the 16-bit presentation clock to zero.
        clr     PRES_DEMO_ROUTE ; CoCo walk starts after automatic maze entry
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_DEMO_LAST_X ; Save A as the last demo cell column.
        sta     PRES_DEMO_LAST_Y ; Save A as the last demo cell row.
        sta     PRES_DEMO_DIR    ; Save A as the scripted demo direction.
        lbsr    install_demo_runtime ; Install the staged demo owner in the low-RAM slot.
        lda     #MODE_DEMO       ; Use mode demo in A.
        sta     PRES_MODE        ; Save A as the foreground presentation mode.
        clra                     ; Clear A to zero.
        rts                      ; Release the initialized demo to gameplay.
        else
        ifne    BUG011_DEVELOPMENT_PROFILE
        lda     #PRESENTATION_MAP_ATTRACT ; Use map attract in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Release the initialized demo to gameplay.
        else
        bsr     init_gameplay    ; Prepare gameplay assets and mapping for Level Start when the context requires it.
        clr     PRES_TIMER       ; Clear 16-bit presentation clock to zero.
        clr     PRES_TIMER+1     ; Clear low byte of the 16-bit presentation clock to zero.
        clr     PRES_DEMO_ROUTE ; CoCo walk starts after automatic maze entry
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_DEMO_LAST_X ; Save A as the last demo cell column.
        sta     PRES_DEMO_LAST_Y ; Save A as the last demo cell row.
        sta     PRES_DEMO_DIR    ; Save A as the scripted demo direction.
        lda     #MODE_DEMO       ; Use mode demo in A.
        sta     PRES_MODE        ; Save A as the foreground presentation mode.
        clra                     ; Clear A to zero.
        rts                      ; Release the initialized demo to gameplay.
        endc
        endc
live_begin
        jsr     gameplay_reentry ; Return the CPU windows and render state to gameplay ownership.
        lda     #ENTRY_WAIT_STAGE ; Use entry wait stage in A.
        sta     INITIAL_ENTRY_STATE ; Save A as the automatic maze-entry state.
        clr     <PRES_MODE       ; Clear foreground presentation mode to zero.
        clra                     ; Clear A to zero.
        rts                      ; Return A=0 to the interval caller.

; === Subroutine ===
; Name: init_gameplay
; Type: Subroutine
; Category: presentation
; Summary: Prepare gameplay assets and mapping for Level Start when the context requires it.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=map ID; PRES_CONTEXT selects the reset path.
; Returns: A preserved.
; Clobbers: B, X, Y, U and CC via initialization helpers.
; Reads: A and PRES_CONTEXT.
; Writes: Game mapping and phase tiles if initialized.
; Side effects: May call the resident gameplay reentry and phase tile installer.
; Invariants: The complete profile skips reinitialization for a next-stage Level Start.
; Other entry points: None
; === End ===
init_gameplay
        cmpa    #PRESENTATION_MAP_LEVEL_START ; Compare A with map level start, leaving the result in the flags.
        bne     init_gameplay_done ; If different from map level start, branch to init_gameplay_done.
        ldb     <PRES_CONTEXT    ; Read the Level Start or presentation context into B.
        cmpb    #PRES_CONTEXT_NEXT_STAGE ; Compare B with context next stage, leaving the result in the flags.
        beq     init_gameplay_done ; If equal to context next stage, branch to init_gameplay_done.
        pshs    a                ; Save A on the system stack.
        jsr     gameplay_reentry ; Return the CPU windows and render state to gameplay ownership.
        jsr     PRES_MAIN_INSTALL_PHASE_TILES ; Install the gameplay tile payload for the upcoming phase.
        puls    a                ; Recover A from the system stack.
init_gameplay_done
        rts                      ; Return after preserving the requested map selector.

        ifne COMPLETE_PROFILE

; === Subroutine ===
; Name: gameplay_reentry
; Type: Subroutine
; Category: presentation
; Summary: Return the CPU windows and render state to gameplay ownership.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current BACK_ID and suitable resident gameplay state.
; Returns: Gameplay mapping ready; no register status.
; Clobbers: A, B, X, Y, U, CC via the resident alias; legacy path uses A, B, X and CC.
; Reads: BACK_ID and framebuffer metadata layout.
; Writes: PAR1 through PAR5 and renderer state.
; Side effects: Assembler alias for TP_MAIN_GAMEPLAY_REENTRY; dispatch and effects belong to the target.
; Invariants: Gameplay writes target hidden BACK.
; Other entry points: None
; === End ===
gameplay_reentry equ TP_MAIN_GAMEPLAY_REENTRY
        else

; === Subroutine ===
; Name: gameplay_reentry
; Type: Subroutine
; Category: presentation
; Summary: Return the CPU windows and render state to gameplay ownership.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current BACK_ID and suitable resident gameplay state.
; Returns: Gameplay mapping ready; no register status.
; Clobbers: A, B, X, Y, U, CC via the resident alias; legacy path uses A, B, X and CC.
; Reads: BACK_ID and framebuffer metadata layout.
; Writes: PAR1 through PAR5 and renderer state.
; Side effects: Legacy code clears both framebuffer metadata ledgers; complete uses the resident gateway.
; Invariants: Gameplay writes target hidden BACK.
; Other entry points: None
; === End ===
gameplay_reentry
        lda     #$34            ; shared initializers write game-state through PAR5
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     BACK_ID         ; owner 0 -> $30; owner 1 -> $2C
        nega                     ; Negate A to form the descending index.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        adda    #$30             ; Add $30 to A.
        ldx     #PAR1            ; Point X at par1.
        ldb     #4               ; Use 4 in B.

; The page calculation uses the hidden owner ID to select $30 or $2C. The four adjacent
; register writes map the complete framebuffer; the metadata clear forces both owners to
; rebuild their gameplay render state.
gameplay_reentry_map_page
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        inca                     ; Advance A by one.
        decb                     ; Count down B; Z marks zero.
        bne     gameplay_reentry_map_page ; While nonzero or unequal, branch to gameplay_reentry_map_page.
        ldx     #FB_META_A      ; invalidate both 256-byte A/B ledgers
        clra                     ; Clear A to zero.
        clrb                     ; Clear B to zero.
gameplay_reentry_clear
        std     ,x++             ; Write D to the word at X and advance X by 2.
        cmpx    #FB_META_END     ; Compare X with fb meta end, leaving the result in the flags.
        blo     gameplay_reentry_clear ; If unsigned below the threshold, branch to gameplay_reentry_clear.
        rts                      ; Return to the calling phase.
        endc

        ifne    HIGHSCORE_TEST_PROFILE

; === Subroutine ===
; Name: demo_tick
; Type: Subroutine
; Category: presentation
; Summary: Keep or release a demo interval and route completed runs to the ranking screen where enabled.
; Deep dive: screen-flow-and-intermissions
; Arguments: Demo phase selected; gameplay and demo overlay state supplied by profile.
; Returns: A=0 releases, A=1 retains; ranking-test stub retains.
; Clobbers: A, B, X, Y, U, CC via forwarded work.
; Reads: Death, stage-clear and profile-specific demo timing state.
; Writes: Demo clock, next presentation context and optional overlay installation.
; Side effects: Adaptive builds leave active demo/death work to their scheduler.
; Invariants: A full completed death ends the ordinary demo before respawn.
; Other entry points: None
; === End ===
demo_tick
        lbra    hold             ; Retain the interval through the common status return.

; === Subroutine ===
; Name: gameover_tick
; Type: Subroutine
; Category: presentation
; Summary: Hold the Game Over phase, then start name entry in the legacy route.
; Deep dive: screen-flow-and-intermissions
; Arguments: Game Over mode selected.
; Returns: A=1.
; Clobbers: A, B, X, Y, U, CC via screen loader.
; Reads: PRES_TIMER in legacy; ranking-test stub ignores it.
; Writes: Legacy clock and eventual map selection.
; Side effects: Legacy starts Enter High Score after the dwell.
; Invariants: Ranking-test stub remains in its current phase.
; Other entry points: None
; === End ===
gameover_tick
        lbra    hold             ; Retain the interval through the common status return.

; === Subroutine ===
; Name: name_tick
; Type: Subroutine
; Category: presentation
; Summary: Drive name entry and commit or leave its screen according to the selected profile.
; Deep dive: screen-flow-and-intermissions
; Arguments: Name-entry phase active.
; Returns: A=1 retains presentation control.
; Clobbers: A, B, X, Y, U, CC via phase helpers.
; Reads: Name timer and owner status in ranking test; start event in legacy.
; Writes: Name timer, ranking record or next screen state as applicable.
; Side effects: Ranking test can commit on timeout or owner completion.
; Invariants: Legacy path waits for a fresh start event.
; Other entry points: None
; === End ===
name_tick
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        inc     PRES_NAME_TIMER_PHASE ; Advance name countdown frame counter by one.
        lda     PRES_NAME_TIMER_PHASE ; Read the name countdown frame counter into A.
        cmpa    #PRESENTATION_NAME_ENTRY_TIMER_FRAMES ; Compare A with name entry timer frames, leaving the result in the flags.
        blo     name_input       ; If unsigned below the threshold, branch to name_input.
        clr     PRES_NAME_TIMER_PHASE ; Clear name countdown frame counter to zero.
        lda     PRES_NAME_TIMER_BOX ; Read the next name countdown box index into A.
        lbsr    name_timer_draw  ; Repaint timer boxes from the last affected box backward to box zero.
        inc     PRES_NAME_TIMER_BOX ; Advance next name countdown box index by one.
        lda     PRES_NAME_TIMER_BOX ; Read the next name countdown box index into A.
        cmpa    #PRESENTATION_NAME_ENTRY_TIMER_COUNT ; Compare A with name entry timer count, leaving the result in the flags.
        bhs     name_timeout     ; If unsigned at or above the threshold, branch to name_timeout.
name_input
        jsr     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
        tsta                     ; Test A without changing it.
        beq     name_hold        ; When equal or zero, branch to name_hold.
name_timeout
        lbsr    module_commit_name ; Shift the ranking tail by one record and write the candidate score and name.
        clr     PRES_HOLD_STATE  ; Clear held-publication phase to zero.
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        clr     PENDING          ; Clear framebuffer publication request to zero.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Keep presentation in control for the ranking redraw.
name_hold
        lbra    hold             ; Retain the interval through the common status return.

; === Subroutine ===
; Name: name_timer_draw
; Type: Subroutine
; Category: render
; Summary: Repaint timer boxes from the last affected box backward to box zero.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=last box index in generated timer directory.
; Returns: Timer box pixels drawn; PAR5=$34.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: Timer-table records and selected BACK.
; Writes: Timer boxes, PRES_TMP_H and PAR5.
; Side effects: Prepares BACK before painting.
; Invariants: Record count and box index must match the generated directory.
; Other entry points: None
; === End ===
name_timer_draw
        sta     PRES_TMP_H       ; Save A as the temporary byte or score byte count.
        lda     FB_BACK_ID       ; Read the hidden framebuffer owner ID into A.
        jsr     PRES_MAIN_FB_PREPARE ; Acquire and map BACK for this render pass.
name_timer_next
        lda     PRES_TMP_H       ; Read the temporary byte or score byte count into A.
        ldb     #PRESENTATION_NAME_ENTRY_TIMER_RECORD_BYTES ; Use name entry timer record bytes in B.
        mul                      ; Scale A by name entry timer record bytes; the unsigned product is in D.
        addd    #PRESENTATION_NAME_ENTRY_TIMER_TABLE ; Add name entry timer table to D.
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        ldd     ,x               ; Read the word at X into D.
        tfr     d,y              ; Pass the value in D onward in Y.
        ldb     3,x              ; Read the byte at X+3 into B.
        jsr    draw_tile_id      ; Draw one static presentation tile or gameplay tile at the supplied destination.
        dec     PRES_TMP_H       ; Count down temporary byte or score byte count; Z marks zero.
        bpl     name_timer_next  ; If the value is nonnegative, branch to name_timer_next.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with PAR5 restored to the game-state page.
        else
        ifne    COMPLETE_PROFILE

; === Subroutine ===
; Name: demo_tick
; Type: Subroutine
; Category: presentation
; Summary: Keep or release a demo interval and route completed runs to the ranking screen where enabled.
; Deep dive: screen-flow-and-intermissions
; Arguments: Demo phase selected; gameplay and demo overlay state supplied by profile.
; Returns: A=0 releases, A=1 retains; ranking-test stub retains.
; Clobbers: A, B, X, Y, U, CC via forwarded work.
; Reads: Death, stage-clear and profile-specific demo timing state.
; Writes: Demo clock, next presentation context and optional overlay installation.
; Side effects: Adaptive builds leave active demo/death work to their scheduler.
; Invariants: A full completed death ends the ordinary demo before respawn.
; Other entry points: None
; === End ===
demo_tick
        lda     DEATH            ; Read the gameplay death state into A.
        beq     demo_run         ; When equal or zero, branch to demo_run.
        cmpa    #3               ; Compare A with 3, leaving the result in the flags.
        bne     demo_death_tick  ; If different from 3, branch to demo_death_tick.
        tst     DEATH_T          ; Test the death phase countdown for zero or a set sign bit.
        beq     demo_death_done  ; When death phase countdown is zero, branch to demo_death_done.
demo_death_tick
        ifne ADAPTIVE_RENDERING
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.
        else
        jsr PRES_MAIN_DEATH      ; Advance the resident death sequence.
        jsr PRES_MAIN_RENDER     ; Request the resident gameplay render pass.
        lbra hold                ; Retain the interval through the common status return.
        endc
demo_death_done
        clr     <STAGE_PENDING   ; Clear pending stage advance flag to zero.
        lda     #PRES_CONTEXT_DEMO_HIGH_SCORE ; Use context demo high score in A.
        sta     <PRES_CONTEXT    ; Save A as the Level Start or presentation context.
        lbsr    install_highscore_runtime ; Install the staged ranking and name-entry owner in the low-RAM slot.
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Retain the interval to load the ranking screen.
demo_run
        tst     <STAGE_PENDING   ; Test the pending stage advance flag for zero or a set sign bit.
        bne     demo_death_done  ; While pending stage advance flag is nonzero, branch to demo_death_done.
        ifeq ADAPTIVE_RENDERING
        lbsr timer               ; Advance the modulo-65536 interval clock by one tick.
        jsr DEMO_RUNTIME_TICK    ; Enter the active $0300 auxiliary owner.
        endc
demo_return
        clra                     ; Clear A to zero.
        rts                      ; Return A=0 to the interval caller.
        else
        ifeq    BUG011_DEVELOPMENT_PROFILE

; === Subroutine ===
; Name: demo_tick
; Type: Subroutine
; Category: presentation
; Summary: Keep or release a demo interval and route completed runs to the ranking screen where enabled.
; Deep dive: screen-flow-and-intermissions
; Arguments: Demo phase selected; gameplay and demo overlay state supplied by profile.
; Returns: A=0 releases, A=1 retains; ranking-test stub retains.
; Clobbers: A, B, X, Y, U, CC via forwarded work.
; Reads: Death, stage-clear and profile-specific demo timing state.
; Writes: Demo clock, next presentation context and optional overlay installation.
; Side effects: Adaptive builds leave active demo/death work to their scheduler.
; Invariants: A full completed death ends the ordinary demo before respawn.
; Other entry points: None
; === End ===
demo_tick
        lda     DEATH            ; Read the gameplay death state into A.
        beq     demo_run         ; When equal or zero, branch to demo_run.
        cmpa    #3               ; Compare A with 3, leaving the result in the flags.
        bne     demo_death_tick  ; If different from 3, branch to demo_death_tick.
        tst     DEATH_T          ; Test the death phase countdown for zero or a set sign bit.
        beq     demo_death_done ; first complete death ends the demo before respawn
demo_death_tick
        ifne ADAPTIVE_RENDERING
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.
        else
        jsr PRES_MAIN_DEATH      ; Advance the resident death sequence.
        jsr PRES_MAIN_RENDER     ; Request the resident gameplay render pass.
        lbra hold                ; Retain the interval through the common status return.
        endc
demo_death_done
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Retain the interval to load the ranking screen.
demo_run
        ifeq ADAPTIVE_RENDERING
        lbsr timer               ; Advance the modulo-65536 interval clock by one tick.
        jsr DEMO_RUNTIME_TICK    ; Enter the active $0300 auxiliary owner.
        endc
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    #3600            ; Compare D with 3600, leaving the result in the flags.
        blo     demo_return      ; If unsigned below the threshold, branch to demo_return.
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
demo_return
        clra                     ; Clear A to zero.
        rts                      ; Return A=0 to the interval caller.

; === Subroutine ===
; Name: gameover_tick
; Type: Subroutine
; Category: presentation
; Summary: Hold the Game Over phase, then start name entry in the legacy route.
; Deep dive: screen-flow-and-intermissions
; Arguments: Game Over mode selected.
; Returns: A=1.
; Clobbers: A, B, X, Y, U, CC via screen loader.
; Reads: PRES_TIMER in legacy; ranking-test stub ignores it.
; Writes: Legacy clock and eventual map selection.
; Side effects: Legacy starts Enter High Score after the dwell.
; Invariants: Ranking-test stub remains in its current phase.
; Other entry points: None
; === End ===
gameover_tick
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        cmpd    #180             ; Compare D with 180, leaving the result in the flags.
        lblo    hold             ; If unsigned below the threshold, retain the foreground interval.
        lda     #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Use map enter high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_tick
; Type: Subroutine
; Category: presentation
; Summary: Drive name entry and commit or leave its screen according to the selected profile.
; Deep dive: screen-flow-and-intermissions
; Arguments: Name-entry phase active.
; Returns: A=1 retains presentation control.
; Clobbers: A, B, X, Y, U, CC via phase helpers.
; Reads: Name timer and owner status in ranking test; start event in legacy.
; Writes: Name timer, ranking record or next screen state as applicable.
; Side effects: Ranking test can commit on timeout or owner completion.
; Invariants: Legacy path waits for a fresh start event.
; Other entry points: None
; === End ===
name_tick
        lda     <PRES_EVENT      ; Read the fresh presentation input edges into A.
        bita    #1               ; Test mask 1 against A without changing the register.
        lbeq    hold             ; When 1 is zero, retain the foreground interval.
        lda     #PRESENTATION_MAP_ATTRACT ; Use map attract in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
        endc
        endc
        endc
        ifne    0

; The following local ranking/editor implementation is retained under an always-false
; conditional. The active ranking overlay has its own owner and entry points.
;
; === Subroutine ===
; Name: init_high_scores
; Type: Subroutine
; Category: copy
; Summary: Zero the retained 90-byte ranking workspace in the disabled local implementation.
; Deep dive: screen-flow-and-intermissions
; Arguments: Game-state page $34 is available.
; Returns: Ranking records cleared.
; Clobbers: A, X, U, CC.
; Reads: None.
; Writes: Ninety ranking bytes and PAR5.
; Side effects: Maps ranking RAM.
; Invariants: This local ranking implementation is assembled out.
; Other entry points: None
; === End ===
init_high_scores
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldu     #90              ; Point U at 90.
        clra                     ; Clear A to zero.
init_high_scores_loop
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        leau    -1,u             ; Back up U by 1 to the next position.
        bne     init_high_scores_loop ; While -1,u is nonzero, branch to init_high_scores_loop.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: prepare_name_entry
; Type: Subroutine
; Category: presentation
; Summary: Capture the score and reset name-grid navigation in the disabled local implementation.
; Deep dive: screen-flow-and-intermissions
; Arguments: SCORE supplies three packed decimal bytes.
; Returns: Name cursor and repeat state reset.
; Clobbers: A, B, X, U, CC.
; Reads: SCORE.
; Writes: PRES_SCORE_H/M/L and name navigation state.
; Side effects: None.
; Invariants: Initial node is row 8, column 2.
; Other entry points: None
; === End ===
prepare_name_entry
        ldx     #SCORE           ; Point X at score.
        ldu     #PRES_SCORE_H    ; Point U at score h.
        ldb     #3               ; Use 3 in B.
prepare_name_score
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        sta     ,u+              ; Write A to the byte at U and advance U by 1.
        decb                     ; Count down B; Z marks zero.
        bne     prepare_name_score ; While nonzero or unequal, branch to prepare_name_score.
        clr     PRES_NAME_LEN    ; Clear pending name length to zero.
        lda     #8               ; Use 8 in A.
        sta     PRES_NAME_ROW    ; Save A as the name grid row.
        lda     #2               ; Use 2 in A.
        sta     PRES_NAME_COL    ; Save A as the name grid column.
        lda     #DIR_NONE        ; Use dir none in A.
        sta     PRES_NAME_LAST_DIR ; Save A as the previous name-grid direction.
        clr     PRES_NAME_REPEAT ; Clear name-grid repeat countdown to zero.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: qualify_score
; Type: Subroutine
; Category: presentation
; Summary: Scan the disabled local ranking records for the first smaller score.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_SCORE_H/M/L contain a candidate score.
; Returns: PRES_INSERT=record index or $FF.
; Clobbers: A, B, X, CC.
; Reads: Candidate score and ranking records.
; Writes: PRES_INSERT and PAR5.
; Side effects: Maps ranking RAM.
; Invariants: Equal scores keep their existing order.
; Other entry points: None
; === End ===
qualify_score
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_INSERT      ; Save A as the candidate ranking slot.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        clrb                     ; Clear B to zero.
qualify_next
        lda     PRES_SCORE_H     ; Read the most significant packed score byte into A.
        cmpa    ,x               ; Compare A with byte at X, leaving the result in the flags.
        bhi     qualify_found    ; If unsigned above the threshold, branch to qualify_found.
        blo     qualify_advance  ; If unsigned below the threshold, branch to qualify_advance.
        lda     PRES_SCORE_M     ; Read the middle packed score byte into A.
        cmpa    1,x              ; Compare A with byte at X+1, leaving the result in the flags.
        bhi     qualify_found    ; If unsigned above the threshold, branch to qualify_found.
        blo     qualify_advance  ; If unsigned below the threshold, branch to qualify_advance.
        lda     PRES_SCORE_L     ; Read the least significant packed score byte into A.
        cmpa    2,x              ; Compare A with byte at X+2, leaving the result in the flags.
        bhi     qualify_found    ; If unsigned above the threshold, branch to qualify_found.
qualify_advance
        leax    10,x             ; Advance X by 10 to the next position.
        incb                     ; Advance B by one.
        cmpb    #PRESENTATION_HIGHSCORE_COUNT ; Compare B with highscore count, leaving the result in the flags.
        blo     qualify_next     ; If unsigned below the threshold, branch to qualify_next.
        rts                      ; Return to the calling phase.
qualify_found
        stb     PRES_INSERT      ; Save B as the candidate ranking slot.
        rts                      ; Return with the qualifying ranking position recorded.

; === Subroutine ===
; Name: name_input_tick
; Type: Subroutine
; Category: input
; Summary: Update the disabled local name editor from direction and repeat state.
; Deep dive: screen-flow-and-intermissions
; Arguments: Resident directional input and initialized cursor state.
; Returns: A=1 on END, otherwise 0.
; Clobbers: A, B, X, Y, U, CC via movement and drawing.
; Reads: JOY_DIR, last direction and repeat timer.
; Writes: Navigation, name and redraw state.
; Side effects: Can call name_move for a fresh or repeated direction.
; Invariants: Neutral input produces no edit.
; Other entry points: None
; === End ===
name_input_tick
        jsr     PRES_MAIN_READ_JOY ; Sample the configured gameplay direction input.
        lda     JOY_DIR          ; Read the current directional input into A.
        cmpa    #DIR_NONE        ; Compare A with dir none, leaving the result in the flags.
        beq     name_input_none  ; If equal to dir none, branch to name_input_none.
        cmpa    PRES_NAME_LAST_DIR ; Compare A with previous name-grid direction, leaving the result in the flags.
        bne     name_input_move  ; If different from previous name-grid direction, branch to name_input_move.
        dec     PRES_NAME_REPEAT ; Count down name-grid repeat countdown; Z marks zero.
        bne     name_input_none  ; While name-grid repeat countdown is nonzero, branch to name_input_none.
name_input_move
        sta     PRES_NAME_LAST_DIR ; Save A as the previous name-grid direction.
        lda     #6               ; Use 6 in A.
        sta     PRES_NAME_REPEAT ; Save A as the name-grid repeat countdown.
        lbsr    name_move        ; Move the disabled local name cursor and apply the selected node action.
        tsta                     ; Test A without changing it.
        rts                      ; Return to the calling phase.
name_input_none
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_move
; Type: Subroutine
; Category: presentation
; Summary: Move the disabled local name cursor and apply the selected node action.
; Deep dive: screen-flow-and-intermissions
; Arguments: JOY_DIR and current name row/column valid.
; Returns: A=1 for END, otherwise 0.
; Clobbers: A, B, X, Y, U, CC via draw helpers.
; Reads: Direction, node table and pending name length.
; Writes: Cursor, pending glyphs and BACK redraw state.
; Side effects: CL deletes the last glyph; a legal glyph appends if room remains.
; Invariants: The grid is bounded to nine rows and five columns.
; Other entry points: None
; === End ===
name_move
        lda     JOY_DIR          ; Read the current directional input into A.
        cmpa    #DIR_N           ; Compare A with dir n, leaving the result in the flags.
        bne     name_move_south  ; If different from dir n, branch to name_move_south.
        tst     PRES_NAME_ROW    ; Test the name grid row for zero or a set sign bit.
        beq     name_moved       ; When name grid row is zero, branch to name_moved.
        dec     PRES_NAME_ROW    ; Count down name grid row; Z marks zero.
        bra     name_moved       ; Continue at name_moved.
name_move_south
        cmpa    #DIR_S           ; Compare A with dir s, leaving the result in the flags.
        bne     name_move_west   ; If different from dir s, branch to name_move_west.
        lda     PRES_NAME_ROW    ; Read the name grid row into A.
        cmpa    #8               ; Compare A with 8, leaving the result in the flags.
        bhs     name_moved       ; If unsigned at or above the threshold, branch to name_moved.
        inc     PRES_NAME_ROW    ; Advance name grid row by one.
        bra     name_moved       ; Continue at name_moved.
name_move_west
        cmpa    #DIR_W           ; Compare A with dir w, leaving the result in the flags.
        bne     name_move_east   ; If different from dir w, branch to name_move_east.
        tst     PRES_NAME_COL    ; Test the name grid column for zero or a set sign bit.
        beq     name_moved       ; When name grid column is zero, branch to name_moved.
        dec     PRES_NAME_COL    ; Count down name grid column; Z marks zero.
        bra     name_moved       ; Continue at name_moved.
name_move_east
        lda     PRES_NAME_COL    ; Read the name grid column into A.
        cmpa    #4               ; Compare A with 4, leaving the result in the flags.
        bhs     name_moved       ; If unsigned at or above the threshold, branch to name_moved.
        inc     PRES_NAME_COL    ; Advance name grid column by one.
name_moved
        lda     PRES_NAME_ROW    ; Read the name grid row into A.
        ldb     #5               ; Use 5 in B.
        mul                      ; Scale A by 5; the unsigned product is in D.
        addb    PRES_NAME_COL    ; Add name grid column to B.
        tfr     d,x              ; Pass the value in D onward in X.
        leax    PRESENTATION_NAME_ENTRY_NODE_TILES,pcr ; Address name entry node tiles relative to the current code in X.
        abx                      ; Add the unsigned byte index in B to X.
        ldb     ,x               ; Read the byte at X into B.
        cmpb    #PRES_NAME_END   ; Compare B with name end, leaving the result in the flags.
        beq     name_end         ; If equal to name end, branch to name_end.
        cmpb    #PRES_NAME_CL    ; Compare B with name cl, leaving the result in the flags.
        beq     name_delete      ; If equal to name cl, branch to name_delete.
        cmpb    #PRES_NAME_END   ; Compare B with name end, leaving the result in the flags.
        bhs     name_redraw      ; If unsigned at or above the threshold, branch to name_redraw.
        lda     PRES_NAME_LEN    ; Read the pending name length into A.
        cmpa    #PRESENTATION_HIGHSCORE_NAME_BYTES ; Compare A with highscore name bytes, leaving the result in the flags.
        bhs     name_redraw      ; If unsigned at or above the threshold, branch to name_redraw.
        stb     PRES_NAME_TILE   ; Save B as the pending name glyph temporary.
        tfr     a,b              ; Pass the value in A onward in B.
        ldx     #PRESENTATION_PENDING_NAME ; Point X at pending name.
        abx                      ; Add the unsigned byte index in B to X.
        lda     PRES_NAME_TILE   ; Read the pending name glyph temporary into A.
        sta     ,x               ; Write A to the byte at X.
        inc     PRES_NAME_LEN    ; Advance pending name length by one.
        bra     name_redraw      ; Continue at name_redraw.
name_delete
        tst     PRES_NAME_LEN    ; Test the pending name length for zero or a set sign bit.
        beq     name_redraw      ; When pending name length is zero, branch to name_redraw.
        dec     PRES_NAME_LEN    ; Count down pending name length; Z marks zero.
        ldx     #PRESENTATION_PENDING_NAME ; Point X at pending name.
        lda     PRES_NAME_LEN    ; Read the pending name length into A.
        leax    a,x              ; Advance X by A to the next position.
        ldb     #PRESENTATION_NAME_ENTRY_BLACK_TILE ; Use name entry black tile in B.
        stb     ,x               ; Write B to the byte at X.
name_redraw
        lbsr    name_update_frame ; Repaint the disabled local name fields and cursor for the selected owner.
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.
name_end
        lda     #1               ; Use 1 in A.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: commit_name
; Type: Subroutine
; Category: copy
; Summary: Shift score records and insert the pending name in the disabled local implementation.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_INSERT points to a qualified slot or is $FF.
; Returns: Ranking updated only for a qualified slot.
; Clobbers: A, B, X, U, CC.
; Reads: Candidate score, pending name and affected ranking records.
; Writes: Selected ranking records, PRES_TMP_H and PAR5.
; Side effects: Moves lower-ranked records down before inserting.
; Invariants: Overlapping records are shifted from the tail toward the insertion slot.
; Other entry points: None
; === End ===
commit_name
        lda     PRES_INSERT      ; Read the candidate ranking slot into A.
        cmpa    #$FF             ; Compare A with $FF, leaving the result in the flags.
        beq     commit_done      ; If equal to $FF, branch to commit_done.
        sta     PRES_TMP_H       ; Save A as the temporary byte or score byte count.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE+70 ; Point X at highscore base+70.
        ldu     #PRESENTATION_HIGHSCORE_BASE+80 ; Point U at highscore base+80.
commit_shift
        lda     PRES_TMP_H       ; Read the temporary byte or score byte count into A.
        cmpa    PRES_INSERT      ; Compare A with candidate ranking slot, leaving the result in the flags.
        blo     commit_write     ; If unsigned below the threshold, branch to commit_write.
        ldb     #10              ; Use 10 in B.
commit_record
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        sta     ,u+              ; Write A to the byte at U and advance U by 1.
        decb                     ; Count down B; Z marks zero.
        bne     commit_record    ; While nonzero or unequal, branch to commit_record.
        leax    -20,x            ; Back up X by 20 to the next position.
        leau    -20,u            ; Back up U by 20 to the next position.
        dec     PRES_TMP_H       ; Count down temporary byte or score byte count; Z marks zero.
        bra     commit_shift     ; Continue at commit_shift.
commit_write
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldb     PRES_INSERT      ; Read the candidate ranking slot into B.
        beq     commit_write_score ; When equal or zero, branch to commit_write_score.
commit_find
        leax    10,x             ; Advance X by 10 to the next position.
        decb                     ; Count down B; Z marks zero.
        bne     commit_find      ; While nonzero or unequal, branch to commit_find.
commit_write_score
        lda     PRES_SCORE_H     ; Read the most significant packed score byte into A.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        lda     PRES_SCORE_M     ; Read the middle packed score byte into A.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        lda     PRES_SCORE_L     ; Read the least significant packed score byte into A.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        ldu     #PRESENTATION_PENDING_NAME ; Point U at pending name.
        ldb     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Use highscore name bytes in B.
commit_write_name
        lda     ,u+              ; Read the byte at U into A and advance U by 1.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        decb                     ; Count down B; Z marks zero.
        bne     commit_write_name ; While nonzero or unequal, branch to commit_write_name.
commit_done
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_name_screen
; Type: Subroutine
; Category: render
; Summary: Compose the disabled local name-entry text, score fields and cursor.
; Deep dive: screen-flow-and-intermissions
; Arguments: Name fields and score records initialized.
; Returns: Name-entry surface painted; PAR5=$34.
; Clobbers: A, B, X, Y, U, CC via helpers.
; Reads: Pending name, candidate and top scores, cursor state.
; Writes: BACK and the initial cursor snapshots.
; Side effects: Maps BACK before composing.
; Invariants: Captures the underlying cursor area before overlaying its pixels.
; Other entry points: None
; === End ===
draw_name_screen
        lbsr    map_back         ; Map the four framebuffer pages for the current hidden owner.
        lbsr    draw_name_fields ; Blank the name field and repaint the pending characters.
        lbsr    draw_entry_scores ; Paint candidate and top scores in separate name-entry fields.
        lbsr    name_capture_initial ; Use the initial cursor underlay for both dormant name-render owners.
        lbsr    name_draw_cursor ; Translate a name-grid node to the authored cursor destination and draw the sparse stream.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_name_fields
; Type: Subroutine
; Category: render
; Summary: Blank the name field and repaint the pending characters.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_NAME_LEN and pending name initialized.
; Returns: Name field painted.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Pending name and its length.
; Writes: Name field on BACK.
; Side effects: None.
; Invariants: Unused cells stay blank.
; Other entry points: None
; === End ===
draw_name_fields
        ldy     #PRESENTATION_NAME_ENTRY_NAME_DST ; Point Y at name entry name dst.
        ldb     #PRESENTATION_NAME_ENTRY_BLACK_TILE ; Use name entry black tile in B.
        lda     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Use highscore name bytes in A.
draw_name_clear
        pshs    a,y              ; Save A, Y on the system stack.
        jsr    draw_tile_id      ; Draw one static presentation tile or gameplay tile at the supplied destination.
        puls    a,y              ; Recover A, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        deca                     ; Count down A; Z marks zero.
        bne     draw_name_clear  ; While nonzero or unequal, branch to draw_name_clear.
        ldx     #PRESENTATION_PENDING_NAME ; Point X at pending name.
        ldy     #PRESENTATION_NAME_ENTRY_NAME_DST ; Point Y at name entry name dst.
        lda     PRES_NAME_LEN    ; Read the pending name length into A.
        beq     draw_name_done   ; When equal or zero, branch to draw_name_done.
draw_name_chars
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        pshs    a,x,y            ; Save A, X, Y on the system stack.
        jsr    draw_tile_id      ; Draw one static presentation tile or gameplay tile at the supplied destination.
        puls    a,x,y            ; Recover A, X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        deca                     ; Count down A; Z marks zero.
        bne     draw_name_chars  ; While nonzero or unequal, branch to draw_name_chars.
draw_name_done
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_entry_scores
; Type: Subroutine
; Category: render
; Summary: Paint candidate and top scores in separate name-entry fields.
; Deep dive: screen-flow-and-intermissions
; Arguments: Candidate score and ranking table available.
; Returns: Both score fields drawn.
; Clobbers: A, B, X, Y, U, CC via score renderer.
; Reads: PRES_SCORE_H/M/L and first ranking record.
; Writes: BACK score fields and formatter scratch.
; Side effects: Sets PAR5 to $34 before reading the top record.
; Invariants: Each field has six cells.
; Other entry points: None
; === End ===
draw_entry_scores
        ldb     #TEXT_SCORE      ; Use text score in B.
        ldx     #PRES_SCORE_H    ; Point X at score h.
        ldy     #PRESENTATION_NAME_ENTRY_SCORE_DST ; Point Y at name entry score dst.
        lbsr    draw_score_value ; Paint six digits from three packed decimal bytes, with leading blanks.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldy     #PRESENTATION_NAME_ENTRY_TOP_DST ; Point Y at name entry top dst.
        ldb     #TEXT_HIGH_SCORE ; Use text high score in B.
        lbsr    draw_score_value ; Paint six digits from three packed decimal bytes, with leading blanks.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_high_score_screen
; Type: Subroutine
; Category: render
; Summary: Draw the top ranking entry and remaining rows in the disabled local implementation.
; Deep dive: screen-flow-and-intermissions
; Arguments: Ranking table ready and BACK mapped.
; Returns: Full ranking panel painted.
; Clobbers: A, B, X, Y, U, CC via entry renderer.
; Reads: Ranking table and authored field coordinates.
; Writes: BACK ranking fields and render scratch.
; Side effects: Maps ranking RAM through PAR5.
; Invariants: The top entry uses separate hero coordinates; later entries share a row stride.
; Other entry points: None
; === End ===
draw_high_score_screen
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldu     #PRESENTATION_HIGHSCORE_TOP_NAME_DST ; Point U at highscore top name dst.
        ldy     #PRESENTATION_HIGHSCORE_TOP_SCORE_DST ; Point Y at highscore top score dst.
        lbsr    draw_high_score_entry ; Draw a single ranking record's name and score.
        leau    PRESENTATION_HIGHSCORE_ENTRY_NAME_DST-PRESENTATION_HIGHSCORE_TOP_NAME_DST,u ; Advance U by PRESENTATION_HIGHSCORE_ENTRY_NAME_DST-PRESENTATION_HIGHSCORE_TOP_NAME_DST to the next position.
        leay    PRESENTATION_HIGHSCORE_ENTRY_SCORE_DST-PRESENTATION_HIGHSCORE_TOP_SCORE_DST-24,y ; Advance Y by PRESENTATION_HIGHSCORE_ENTRY_SCORE_DST-PRESENTATION_HIGHSCORE_TOP_SCORE_DST-24 to the next position.
        ldb     #PRESENTATION_HIGHSCORE_COUNT-1 ; Use highscore count-1 in B.
draw_high_score_rows
        pshs    b                ; Save B on the system stack.
        lbsr    draw_high_score_entry ; Draw a single ranking record's name and score.
        puls    b                ; Recover B from the system stack.
        leau    1280,u           ; Advance U by 1280 to the next position.
        leay    1256,y           ; Advance Y by 1256 to the next position.
        decb                     ; Count down B; Z marks zero.
        bne     draw_high_score_rows ; While nonzero or unequal, branch to draw_high_score_rows.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_high_score_entry
; Type: Subroutine
; Category: render
; Summary: Draw a single ranking record's name and score.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=record, U=name tile root and Y=score tile root.
; Returns: X advances one record, Y advances six score cells.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Three packed score bytes and seven name bytes.
; Writes: The ranking row and PRES_NAME_PTR.
; Side effects: None.
; Invariants: Scores precede names in ten-byte records.
; Other entry points: None
; === End ===
draw_high_score_entry
        stx     PRES_NAME_PTR    ; Save X as the 16-bit ranking record or phase entry pointer.
        pshs    y                ; Save Y on the system stack.
        tfr     u,y              ; Pass the value in U onward in Y.
        ldx     PRES_NAME_PTR    ; Read the 16-bit ranking record or phase entry pointer into X.
        leax    3,x              ; Advance X by 3 to the next position.
        lbsr    draw_name_record ; Paint each stored name byte or a blank cell for zero.
        puls    y                ; Recover Y from the system stack.
        ldx     PRES_NAME_PTR    ; Read the 16-bit ranking record or phase entry pointer into X.
        ldb     #TEXT_HIGH_SCORE ; Use text high score in B.
        lbsr    draw_score_value ; Paint six digits from three packed decimal bytes, with leading blanks.
        leax    7,x              ; Advance X by 7 to the next position.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_name_record
; Type: Subroutine
; Category: render
; Summary: Paint each stored name byte or a blank cell for zero.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=first name byte and Y=first destination tile.
; Returns: X and Y advance past the name field.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Seven name bytes.
; Writes: Name tiles on BACK.
; Side effects: None.
; Invariants: Zero is displayed as the black cell descriptor.
; Other entry points: None
; === End ===
draw_name_record
        ldb     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Use highscore name bytes in B.
draw_name_record_loop
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        pshs    b,x,y            ; Save B, X, Y on the system stack.
        tsta                     ; Test A without changing it.
        bne     draw_name_record_tile ; While nonzero or unequal, branch to draw_name_record_tile.
        ldb     #PRESENTATION_NAME_ENTRY_BLACK_TILE ; Use name entry black tile in B.
        bra     draw_name_record_draw ; Continue at draw_name_record_draw.
draw_name_record_tile
        tfr     a,b              ; Pass the value in A onward in B.
draw_name_record_draw
        jsr    draw_tile_id      ; Draw one static presentation tile or gameplay tile at the supplied destination.
        puls    b,x,y            ; Recover B, X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        decb                     ; Count down B; Z marks zero.
        bne     draw_name_record_loop ; While nonzero or unequal, branch to draw_name_record_loop.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_capture_initial
; Type: Subroutine
; Category: copy
; Summary: Use the initial cursor underlay for both dormant name-render owners.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current BACK has the name scene without cursor overlay.
; Returns: Both owner underlays initialized.
; Clobbers: A, B, X, Y, U, CC.
; Reads: Sixteen source rows at the cursor root.
; Writes: PRES_CURSOR_SAVE_A/B and PAR5.
; Side effects: Maps the scratch page where underlays live.
; Invariants: Each underlay is 128 packed bytes.
; Other entry points: None
; === End ===
name_capture_initial
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_NAME_ENTRY_CURSOR_DST ; Point X at name entry cursor dst.
        ldu     #PRES_CURSOR_SAVE_A ; Point U at cursor save a.
        lbsr    cursor_capture   ; Pack a strided 16-by-16 cursor underlay into contiguous scratch.
        ldx     #PRES_CURSOR_SAVE_A ; Point X at cursor save a.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at cursor save b.
        ldy     #64              ; Point Y at 64.
name_copy_save
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     name_copy_save   ; While -1,y is nonzero, branch to name_copy_save.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_update_frame
; Type: Subroutine
; Category: render
; Summary: Repaint the disabled local name fields and cursor for the selected owner.
; Deep dive: screen-flow-and-intermissions
; Arguments: A current hidden BACK is available.
; Returns: Tail-returns through the framebuffer finish helper.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: BACK owner and pending text/cursor state.
; Writes: Name pixels, cursor underlay and publication state.
; Side effects: Restores old underlay before painting persistent text.
; Invariants: New cursor capture precedes drawing the overlay.
; Other entry points: None
; === End ===
name_update_frame
        lda     FB_BACK_ID       ; Read the hidden framebuffer owner ID into A.
        sta     PRES_NAME_OWNER  ; Save A as the name cursor underlay owner.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     PRES_MAIN_FB_PREPARE ; Acquire and map BACK for this render pass.
        lbsr    map_back         ; Map the four framebuffer pages for the current hidden owner.
        lbsr    cursor_restore   ; Copy the selected owner's saved cursor underlay back into the strided surface.
        lbsr    draw_name_fields ; Blank the name field and repaint the pending characters.
        lbsr    name_capture_owner ; Capture the cursor underlay into the selected owner's save buffer.
        lbsr    name_draw_cursor ; Translate a name-grid node to the authored cursor destination and draw the sparse stream.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jmp     PRES_MAIN_FB_FINISH ; Finish BACK work through the resident publication protocol.

; === Subroutine ===
; Name: cursor_capture
; Type: Subroutine
; Category: copy
; Summary: Pack a strided 16-by-16 cursor underlay into contiguous scratch.
; Deep dive: framebuffer-publication
; Arguments: X=BACK cursor surface and U=save buffer.
; Returns: X advances sixteen scanlines, U advances 128 bytes.
; Clobbers: A, B, X, Y, U, CC.
; Reads: Eight packed bytes on each of sixteen framebuffer rows.
; Writes: 128 contiguous bytes at U.
; Side effects: None.
; Invariants: Caller maps the scratch page and selects the correct owner buffer.
; Other entry points: None
; === End ===
cursor_capture
        ldy     #16              ; Point Y at 16.
cursor_capture_row
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        leax    152,x            ; Advance X by 152 to the next position.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     cursor_capture_row ; While -1,y is nonzero, branch to cursor_capture_row.
        rts                      ; Return after packing sixteen rows into the owner buffer.

; === Subroutine ===
; Name: cursor_restore
; Type: Subroutine
; Category: copy
; Summary: Copy the selected owner's saved cursor underlay back into the strided surface.
; Deep dive: framebuffer-publication
; Arguments: PRES_NAME_OWNER selects A/B; scratch and BACK mapped.
; Returns: Sixteen cursor rows restored.
; Clobbers: A, B, X, Y, U, CC.
; Reads: PRES_CURSOR_SAVE_A or PRES_CURSOR_SAVE_B.
; Writes: Cursor rectangle in BACK.
; Side effects: None.
; Invariants: The restore uses only the selected owner's 128-byte save.
; Other entry points: None
; === End ===
cursor_restore
        lda     PRES_NAME_OWNER  ; Read the name cursor underlay owner into A.
        beq     cursor_restore_a ; When equal or zero, branch to cursor_restore_a.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at cursor save b.
        bra     cursor_restore_ready ; Continue at cursor_restore_ready.
cursor_restore_a
        ldu     #PRES_CURSOR_SAVE_A ; Point U at cursor save a.
cursor_restore_ready
        ldx     #PRESENTATION_NAME_ENTRY_CURSOR_DST ; Point X at name entry cursor dst.
        ldy     #16              ; Point Y at 16.
cursor_restore_row
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        leax    152,x            ; Advance X by 152 to the next position.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     cursor_restore_row ; While -1,y is nonzero, branch to cursor_restore_row.
        rts                      ; Return after restoring sixteen scanlines on BACK.

; === Subroutine ===
; Name: name_capture_owner
; Type: Subroutine
; Category: copy
; Summary: Capture the cursor underlay into the selected owner's save buffer.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_NAME_OWNER selects A/B and cursor root is ready.
; Returns: Owner save refreshed.
; Clobbers: A, B, X, Y, U, CC.
; Reads: Name grid cursor rectangle in BACK.
; Writes: PRES_CURSOR_SAVE_A or PRES_CURSOR_SAVE_B.
; Side effects: Calls the 16-row capture helper.
; Invariants: Capture occurs before the actor overlay writes the cursor.
; Other entry points: None
; === End ===
name_capture_owner
        lda     PRES_NAME_OWNER  ; Read the name cursor underlay owner into A.
        beq     name_capture_a   ; When equal or zero, branch to name_capture_a.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at cursor save b.
        bra     name_capture_ready ; Continue at name_capture_ready.
name_capture_a
        ldu     #PRES_CURSOR_SAVE_A ; Point U at cursor save a.
name_capture_ready
        ldx     #PRESENTATION_NAME_ENTRY_CURSOR_DST ; Point X at name entry cursor dst.
        lbsr    cursor_capture   ; Pack a strided 16-by-16 cursor underlay into contiguous scratch.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_draw_cursor
; Type: Subroutine
; Category: render
; Summary: Translate a name-grid node to the authored cursor destination and draw the sparse stream.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_NAME_ROW/COL select the current node.
; Returns: Cursor drawn on BACK.
; Clobbers: A, B, X, Y, U, CC via sparse renderer.
; Reads: Node destination table and cold cursor stream.
; Writes: Cursor pixels and PAR5.
; Side effects: Maps the cold stream page.
; Invariants: Each node resolves to one destination word.
; Other entry points: None
; === End ===
name_draw_cursor
        lda     PRES_NAME_ROW    ; Read the name grid row into A.
        ldb     #5               ; Use 5 in B.
        mul                      ; Scale A by 5; the unsigned product is in D.
        addb    PRES_NAME_COL    ; Add name grid column to B.
        lslb                     ; Double B, shifting its high bit into carry.
        ldx     #PRESENTATION_NAME_ENTRY_NODE_DESTINATIONS ; Point X at name entry node destinations.
        abx                      ; Add the unsigned byte index in B to X.
        ldd     ,x               ; Read the word at X into D.
        tfr     d,x              ; Pass the value in D onward in X.
        pshs    x                ; Save X on the system stack.
        ldd     #PRESENTATION_NAME_ENTRY_CURSOR_OFFSET ; Use name entry cursor offset in D.
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        tfr     x,u              ; Pass the value in X onward in U.
        puls    x                ; Recover X from the system stack.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
        rts                      ; Return to the calling phase.

        endc

        ifne    HIGHSCORE_TEST_PROFILE

; === Subroutine ===
; Name: module_qualify_score
; Type: Subroutine
; Category: presentation
; Summary: Search the ranked records for a candidate insertion position in the high-score test branch.
; Deep dive: scores-turns-and-pause
; Arguments: Candidate score and ranking RAM available.
; Returns: PRES_INSERT is selected slot or $FF.
; Clobbers: A, B, X and CC.
; Reads: PRES_SCORE_H/M/L and ranking records.
; Writes: PRES_INSERT.
; Side effects: None.
; Invariants: Candidate must exceed the compared record to qualify ahead of it.
; Other entry points: None
; === End ===
module_qualify_score
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_INSERT      ; Save A as the candidate ranking slot.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        clrb                     ; Clear B to zero.
module_qualify_loop
        ldd     PRES_SCORE_H     ; Read the most significant packed score byte into D.
        cmpd    ,x               ; Compare D with word at X, leaving the result in the flags.
        bhi     module_qualify_found ; If unsigned above the threshold, branch to module_qualify_found.
        blo     module_qualify_next ; If unsigned below the threshold, branch to module_qualify_next.
        lda     PRES_SCORE_L     ; Read the least significant packed score byte into A.
        cmpa    2,x              ; Compare A with byte at X+2, leaving the result in the flags.
        bhi     module_qualify_found ; If unsigned above the threshold, branch to module_qualify_found.
module_qualify_next
        leax    10,x             ; Advance X by 10 to the next position.
        incb                     ; Advance B by one.
        cmpb    #PRESENTATION_HIGHSCORE_COUNT ; Compare B with highscore count, leaving the result in the flags.
        blo     module_qualify_loop ; If unsigned below the threshold, branch to module_qualify_loop.
        rts                      ; Return to the calling phase.
module_qualify_found
        stb     PRES_INSERT      ; Save B as the candidate ranking slot.
        rts                      ; Return with the qualifying ranking position recorded.

; === Subroutine ===
; Name: module_commit_name
; Type: Subroutine
; Category: copy
; Summary: Shift the ranking tail by one record and write the candidate score and name.
; Deep dive: scores-turns-and-pause
; Arguments: PRES_INSERT is a valid slot; ranking RAM and pending name accessible.
; Returns: Candidate inserted at that slot.
; Clobbers: A, B, X, Y, U and CC.
; Reads: Existing ranking tail, candidate score and seven pending name bytes.
; Writes: Ranking records at and below the insertion slot.
; Side effects: Copies overlapping tail bytes backward before the write.
; Invariants: Ten-byte record layout is three score bytes followed by seven name bytes.
; Other entry points: None
; === End ===
module_commit_name
        ldx     #PRESENTATION_HIGHSCORE_BASE+80 ; Point X at highscore base+80.
        ldu     #PRESENTATION_HIGHSCORE_BASE+90 ; Point U at highscore base+90.
        ldb     #PRESENTATION_HIGHSCORE_COUNT-1 ; Use highscore count-1 in B.
        subb    PRES_INSERT      ; Subtract candidate ranking slot from B.
        beq     module_commit_write ; When equal or zero, branch to module_commit_write.
        lda     #PRESENTATION_HIGHSCORE_RECORD_BYTES ; Use highscore record bytes in A.
        mul                      ; Multiply A by B; keep the unsigned product in D.
        tfr     d,y              ; Pass the value in D onward in Y.
module_commit_shift
        lda     ,-x              ; Read the byte before X, moving X back 1 into A.
        sta     ,-u              ; Write A to the byte before U, moving U back 1.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     module_commit_shift ; While -1,y is nonzero, branch to module_commit_shift.
module_commit_write
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldb     PRES_INSERT      ; Read the candidate ranking slot into B.
module_commit_find
        beq     module_commit_score ; When equal or zero, branch to module_commit_score.
        leax    10,x             ; Advance X by 10 to the next position.
        decb                     ; Count down B; Z marks zero.
        bra     module_commit_find ; Continue at module_commit_find.
module_commit_score
        ldd     PRES_SCORE_H     ; Read the most significant packed score byte into D.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        lda     PRES_SCORE_L     ; Read the least significant packed score byte into A.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        ldu     #PRESENTATION_PENDING_NAME ; Point U at pending name.
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        ldb     #5               ; Use 5 in B.
module_commit_name_loop
        lda     ,u+              ; Read the byte at U into A and advance U by 1.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        decb                     ; Count down B; Z marks zero.
        bne     module_commit_name_loop ; While nonzero or unequal, branch to module_commit_name_loop.
module_commit_done
        rts                      ; Return after writing the entire ranking record.
        endc

; === Subroutine ===
; Name: scan_keys
; Type: Subroutine
; Category: input
; Summary: Collect new key edges or delegate to the complete banked input owner.
; Deep dive: screen-flow-and-intermissions
; Arguments: Input hardware available in the current interval.
; Returns: Edges in PRES_EVENT or complete menu input state.
; Clobbers: A, B, X, Y, U, CC via scanner.
; Reads: PIA, previous matrix samples and menu state.
; Writes: PIA row drive, edge latches, sample history and PAR5 in complete builds.
; Side effects: Complete scanner may trigger an automatic-loop wake; legacy releases matrix drive to $FF.
; Invariants: Keyboard-only builds leave audio selectors alone.
; Other entry points: None
; === End ===
scan_keys
        ifne COMPLETE_PROFILE
        lda     #$24             ; Select the staged presentation page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     MENU_SCAN        ; Scan complete-profile input through the page-$24 owner.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return to the calling phase.
        else
        clr     <PRES_EVENT      ; Clear fresh presentation input edges to zero.
        ldy     #PRES_PREV       ; Point Y at prev.
        ifne    HIGHSCORE_TEST_PROFILE+COMPLETE_PROFILE
        ldx     #PRES_MAIN_SCAN_DRIVES ; Point X at main scan drives.
        ldu     #PRES_MAIN_SCAN_BITS ; Point U at main scan bits.
        clrb                     ; Clear B to zero.
        else
        leax    scan_drives,pcr  ; Address scan drives relative to the current code in X.
        leau    scan_bits,pcr    ; Address scan bits relative to the current code in U.
        ldb     #0               ; Use 0 in B.
        endc
scan_loop
        lda     b,x              ; Read the byte at X+B into A.
        sta     PIA_DB           ; Write A to the PIA matrix drive port.
        lda     PIA_DA           ; Read the current PIA matrix sense port into A.
        ifne    COMPLETE_PROFILE
        ifne    INPUT_JOYSTICK
        anda    #$7F            ; retain the opt-in joystick control build
        else
        anda    #$10            ; preserve only the fixed Return/start key event
        endc
        else
        ifeq    INPUT_JOYSTICK
        anda    #$10            ; preserve only the fixed Return/start key event
        endc
        endc
        pshs    a                ; Save A on the system stack.
        coma                     ; Invert A to turn active-low bits into set bits.
        anda    b,y              ; Mask A with byte at Y+B.
        beq     scan_next        ; When equal or zero, branch to scan_next.
        lda     PRES_EVENT       ; Read the fresh presentation input edges into A.
        ora     b,u              ; Combine A with byte at U+B.
        sta     <PRES_EVENT      ; Save A as the fresh presentation input edges.
scan_next
        puls    a                ; Recover A from the system stack.
        sta     b,y              ; Write A to the byte at Y+B.
        incb                     ; Advance B by one.
        cmpb    #3               ; Compare B with 3, leaving the result in the flags.
        blo     scan_loop        ; If unsigned below the threshold, branch to scan_loop.
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PIA_DB           ; Write A to the PIA matrix drive port.
        ifne    INPUT_JOYSTICK
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PIA_CRA          ; Write A to the PIA port A control register.
        ifne    COMPLETE_PROFILE
        nop                     ; gameplay input owns the joystick selector
        nop                      ; Preserve the input helper's instruction spacing.
        nop                      ; Preserve the input helper's instruction spacing.
        else
        sta     PIA_CRB          ; Write A to the PIA port B control register.
        endc
        endc                    ; keyboard scanning leaves audio selectors alone
        rts                      ; Return after releasing the driven keyboard columns.
        endc
        ifne    HIGHSCORE_TEST_PROFILE

; === Subroutine ===
; Name: draw_actor_overlay
; Type: Subroutine
; Category: render
; Summary: Resolve an enemy sparse frame and draw it at PRES_DST.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_ACTOR_FRAME=frame index; PRES_DST=hidden destination.
; Returns: Sparse pixels composited; ranking-test stub returns immediately.
; Clobbers: A, B, X, Y, U, CC via sparse blitter.
; Reads: Sparse index, payload and PRES_DST.
; Writes: BACK pixels and PAR5; no writes in ranking-test stub.
; Side effects: Normal path leaves the mapped frame page selected.
; Invariants: Sparse index entries contain one page byte and one pointer word.
; Other entry points: None
; === End ===
draw_actor_overlay
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: colour_tile
; Type: Subroutine
; Category: render
; Summary: Replace each nonzero packed byte in an 8-by-8 tile with the active colour pair.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=tile root and PRES_HIGHLIGHT=4-bit colour.
; Returns: Tile recoloured; ranking-test alias returns immediately.
; Clobbers: A, B, X, CC on the recolour path.
; Reads: 32 pixel bytes and PRES_HIGHLIGHT.
; Writes: Nonzero destination bytes and PRES_RUN.
; Side effects: Assembler alias for draw_actor_overlay; dispatch and effects belong to the target.
; Invariants: A zero packed byte is left intact.
; Other entry points: None
; === End ===
colour_tile equ draw_actor_overlay

; === Subroutine ===
; Name: colour_surface
; Type: Subroutine
; Category: render
; Summary: Replace selected low, high or paired pixel nibbles using a generated sparse selector stream.
; Deep dive: screen-flow-and-intermissions
; Arguments: U=selector payload; legacy stream needs X=16-by-16 surface root.
; Returns: Specified pixels recoloured; ranking-test alias returns immediately.
; Clobbers: A, B, X, U, CC on the recolour path.
; Reads: Selector stream, destination bytes and PRES_HIGHLIGHT.
; Writes: Selected pixel nibbles and recolour scratch.
; Side effects: Assembler alias for draw_actor_overlay; dispatch and effects belong to the target.
; Invariants: Complete stream uses three counted groups of absolute addresses; legacy uses deltas and one selector per entry.
; Other entry points: None
; === End ===
colour_surface equ draw_actor_overlay
        else

; === Subroutine ===
; Name: draw_actor_overlay
; Type: Subroutine
; Category: render
; Summary: Resolve an enemy sparse frame and draw it at PRES_DST.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_ACTOR_FRAME=frame index; PRES_DST=hidden destination.
; Returns: Sparse pixels composited; ranking-test stub returns immediately.
; Clobbers: A, B, X, Y, U, CC via sparse blitter.
; Reads: Sparse index, payload and PRES_DST.
; Writes: BACK pixels and PAR5; no writes in ranking-test stub.
; Side effects: Normal path leaves the mapped frame page selected.
; Invariants: Sparse index entries contain one page byte and one pointer word.
; Other entry points: None
; === End ===
draw_actor_overlay
        ldb     PRES_ACTOR_FRAME ; Read the current sparse actor frame into B.
        lda     #SPARSE_ENEMY_PAYLOAD_PAGE ; Use sparse enemy payload page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     #3               ; Use 3 in A.
        mul                      ; Multiply A by B; keep the unsigned product in D.
        ldx     #SPARSE_ENEMY_INDEX_ADDR ; Point X at sparse enemy index addr.
actor_index_ready
        leax    d,x              ; Advance X by D to the next position.
        ldu     1,x              ; Read the word at X+1 into U.
        lda     ,x               ; Read the byte at X into A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     PRES_DST         ; Read the 16-bit drawing destination into X.
        jmp     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.

; Recolour each nonzero packed pixel pair in the selected instruction cell.
; === Subroutine ===
; Name: colour_tile
; Type: Subroutine
; Category: render
; Summary: Replace each nonzero packed byte in an 8-by-8 tile with the active colour pair.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=tile root and PRES_HIGHLIGHT=4-bit colour.
; Returns: Tile recoloured; ranking-test alias returns immediately.
; Clobbers: A, B, X, CC on the recolour path.
; Reads: 32 pixel bytes and PRES_HIGHLIGHT.
; Writes: Nonzero destination bytes and PRES_RUN.
; Side effects: Changes one mapped tile.
; Invariants: A zero packed byte is left intact.
; Other entry points: None
; === End ===
colour_tile
        lda     #8               ; Use 8 in A.
        sta     PRES_RUN         ; Save A as the packet or render loop count.
colour_tile_row
        ldb     #4               ; Use 4 in B.
colour_tile_byte
        lda     ,x               ; Read the byte at X into A.
        beq     colour_tile_skip ; When equal or zero, branch to colour_tile_skip.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        adda    PRES_HIGHLIGHT   ; Add current colour nibble to A.
        sta     ,x               ; Write A to the byte at X.
colour_tile_skip
        leax    1,x              ; Advance X by 1 to the next position.
        decb                     ; Count down B; Z marks zero.
        bne     colour_tile_byte ; While nonzero or unequal, branch to colour_tile_byte.
        leax    156,x            ; Advance X by 156 to the next position.
        dec     PRES_RUN         ; Count down packet or render loop count; Z marks zero.
        bne     colour_tile_row  ; While packet or render loop count is nonzero, branch to colour_tile_row.
        rts                      ; Return to the calling phase.

; U selects a generated {count, delta, nibble-selector} stream and X selects
; its 16x16 destination. Selectors 1/2/3 replace low/high/both nibbles.

; The complete branch consumes separate low-, high- and paired-nibble address lists. The
; legacy branch instead walks deltas from the surface root; a $FF delta marker selects the
; following 16-bit displacement.
;
; === Subroutine ===
; Name: colour_surface
; Type: Subroutine
; Category: render
; Summary: Replace selected low, high or paired pixel nibbles using a generated sparse selector stream.
; Deep dive: screen-flow-and-intermissions
; Arguments: U=selector payload; legacy stream needs X=16-by-16 surface root.
; Returns: Specified pixels recoloured; ranking-test alias returns immediately.
; Clobbers: A, B, X, U, CC on the recolour path.
; Reads: Selector stream, destination bytes and PRES_HIGHLIGHT.
; Writes: Selected pixel nibbles and recolour scratch.
; Side effects: Writes mapped BACK at generated addresses.
; Invariants: Complete stream uses three counted groups of absolute addresses; legacy uses deltas and one selector per entry.
; Other entry points: None
; === End ===
colour_surface
        ldb ,u+                  ; Read the byte at U into B and advance U by 1.
        beq cs_high              ; When equal or zero, branch to cs_high.
cs_low_loop
        ldx ,u++                 ; Read the word at U into X and advance U by 2.
        lda ,x                   ; Read the byte at X into A.
        anda #$F0                ; Mask A with $F0.
        ora PRES_HIGHLIGHT       ; Combine A with current colour nibble.
        sta ,x                   ; Write A to the byte at X.
        decb                     ; Count down B; Z marks zero.
        bne cs_low_loop          ; While nonzero or unequal, branch to cs_low_loop.
cs_high
        lda PRES_HIGHLIGHT       ; Read the current colour nibble into A.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        sta PRES_VALUE           ; Save A as the map tile or recolour temporary.
        ldb ,u+                  ; Read the byte at U into B and advance U by 1.
        beq cs_both              ; When equal or zero, branch to cs_both.
cs_high_loop
        ldx ,u++                 ; Read the word at U into X and advance U by 2.
        lda ,x                   ; Read the byte at X into A.
        anda #$0F                ; Mask A with $0F.
        ora PRES_VALUE           ; Combine A with map tile or recolour temporary.
        sta ,x                   ; Write A to the byte at X.
        decb                     ; Count down B; Z marks zero.
        bne cs_high_loop         ; While nonzero or unequal, branch to cs_high_loop.
cs_both
        lda PRES_VALUE           ; Read the map tile or recolour temporary into A.
        ora PRES_HIGHLIGHT       ; Combine A with current colour nibble.
        ldb ,u+                  ; Read the byte at U into B and advance U by 1.
        beq cs_done              ; When equal or zero, branch to cs_done.
cs_both_loop
        ldx ,u++                 ; Read the word at U into X and advance U by 2.
        sta ,x                   ; Write A to the byte at X.
        decb                     ; Count down B; Z marks zero.
        bne cs_both_loop         ; While nonzero or unequal, branch to cs_both_loop.
cs_done
        rts                      ; Return after applying all three nibble groups.

        endc

        ifeq    BUG011_DEVELOPMENT_PROFILE

; === Table ===
; Name: instruction_phase_rows
; Type: Table
; Category: presentation
; Summary: Legacy instruction phase colour bytes.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy instruction phase selection.
; Writes: None.
; Side effects: None.
; Invariants: Six bytes cycle through palette indices 1, 2 and 3. The adjacent instruction_phase_colors label resolves to the same bytes.
; === End ===
instruction_phase_rows

; === Table ===
; Name: instruction_phase_colors
; Type: Table
; Category: presentation
; Summary: Alternate name for the six legacy phase colour bytes.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy instruction phase selection.
; Writes: None.
; Side effects: None.
; Invariants: Shares its address with instruction_phase_rows.
; === End ===
instruction_phase_colors
        fcb     1,2,3,1,2,3

; === Table ===
; Name: instruction_phase_starts
; Type: Table
; Category: presentation
; Summary: Legacy instruction phase framebuffer roots.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy instruction phase selection.
; Writes: None.
; Side effects: None.
; Invariants: Six destination words follow the same phase order as instruction_phase_colors.
; === End ===
instruction_phase_starts
        fdb     $3940,$4834,$5234,$7540,$7F34,$8434
        endc

        ifeq    HIGHSCORE_TEST_PROFILE+COMPLETE_PROFILE

; === Table ===
; Name: map_stream_offsets
; Type: Table
; Category: presentation
; Summary: Legacy directory of compressed map stream offsets.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy start_screen.
; Writes: None.
; Side effects: None.
; Invariants: One big-endian word per screen ID. Each offset is relative to the cold bundle base.
; === End ===
map_stream_offsets
        fdb PRESENTATION_MAP_STREAM_0
        fdb PRESENTATION_MAP_STREAM_1
        fdb PRESENTATION_MAP_STREAM_2
        fdb PRESENTATION_MAP_STREAM_3
        fdb PRESENTATION_MAP_STREAM_4
        fdb PRESENTATION_MAP_STREAM_5

; === Table ===
; Name: screen_modes
; Type: Table
; Category: presentation
; Summary: Legacy screen-to-runtime-mode lookup.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy load_done_publish.
; Writes: None.
; Side effects: None.
; Invariants: One byte per map in stream-directory order. The Instructions map runs its script only in the development profile.
; === End ===
screen_modes
        ifne    BUG011_DEVELOPMENT_PROFILE
        fcb MODE_ATTRACT,MODE_INSTRUCTIONS,MODE_LEVEL,MODE_PRESENTATION_UI,MODE_GAMEOVER,MODE_NAME
        else
        fcb MODE_ATTRACT,MODE_LEVEL,MODE_LEVEL,MODE_PRESENTATION_UI,MODE_GAMEOVER,MODE_NAME
        endc

; === Table ===
; Name: scan_drives
; Type: Table
; Category: presentation
; Summary: Legacy active-low PIA column drive masks.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy scan_keys when selecting the next PIA drive.
; Writes: None.
; Side effects: None.
; Invariants: The three drive bytes use the same order as scan_bits.
; === End ===
scan_drives
        fcb $FD,$DF,$BF

; === Table ===
; Name: scan_bits
; Type: Table
; Category: presentation
; Summary: Legacy event-bit masks for the three matrix samples.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy scan_keys when latching a newly pressed key.
; Writes: None.
; Side effects: None.
; Invariants: Entry order follows scan_drives and PRES_PREV.
; === End ===
scan_bits
        fcb $01,$02,$04
        endc

; === Variable ===
; Name: PRES_MAGIC
; Type: Variable
; Category: presentation
; Summary: Initialization signature.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_flow_tick before installing phase owners.
; Writes: First-use presentation dispatcher.
; Side effects: None.
; Invariants: Set to $A5 after first-use overlay and presentation setup.
; === End ===
PRES_MAGIC equ $00A4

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
PRES_MODE equ $00A5

; === Variable ===
; Name: PRES_SCREEN
; Type: Variable
; Category: presentation
; Summary: Selected map number.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: start_screen.
; Side effects: None.
; Invariants: Indexes both the cold map directory and the completed-map mode table.
; === End ===
PRES_SCREEN equ $00A6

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
PRES_CONTEXT equ $00A7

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
PRES_EVENT equ $00A9

; === Variable ===
; Name: PRES_CELL
; Type: Variable
; Category: presentation
; Summary: 16-bit decoded map cell count.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Counts the cells already consumed from the active map stream.
; === End ===
PRES_CELL equ $00AA

; === Variable ===
; Name: PRES_X
; Type: Variable
; Category: presentation
; Summary: Decoded map column.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Wraps after forty tiles.
; === End ===
PRES_X equ $00AC

; === Variable ===
; Name: PRES_Y
; Type: Variable
; Category: presentation
; Summary: Decoded map row.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Advances when the decoder wraps its column.
; === End ===
PRES_Y equ $00AD

; === Variable ===
; Name: PRES_DST
; Type: Variable
; Category: presentation
; Summary: 16-bit drawing destination.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Screen load advances it by one four-byte tile and corrects it at each row wrap.
; === End ===
PRES_DST equ $00AE

; === Variable ===
; Name: PRES_WORK
; Type: Variable
; Category: presentation
; Summary: Phase-owned work byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction rendering uses this as a target, multiplier or death-frame index.
; === End ===
PRES_WORK equ $00D1

; === Variable ===
; Name: PRES_TIMER
; Type: Variable
; Category: presentation
; Summary: 16-bit presentation clock.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: timer advances it; screen transitions reset it.
; Side effects: None.
; Invariants: Counts ticks from the active interval entry and wraps modulo 65536.
; === End ===
PRES_TIMER equ $00B0

; === Workspace ===
; Name: PRES_PREV
; Type: Workspace
; Category: presentation
; Summary: Three previous matrix samples.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy scan_keys before updating the current matrix sample.
; Writes: Legacy scan_keys once per sampled drive.
; Side effects: None.
; Invariants: Legacy key scan saves one byte per selected column drive for edge detection.
; === End ===
PRES_PREV equ $00B2

; === Variable ===
; Name: PRES_IN
; Type: Variable
; Category: presentation
; Summary: 16-bit cold stream cursor.
; Deep dive: screen-flow-and-intermissions
; Reads: cold_read_byte before resolving a physical page.
; Writes: start_screen and cold_read_byte.
; Side effects: None.
; Invariants: Tracks the next byte as an offset from the cold bundle base.
; === End ===
PRES_IN equ $00B5

; === Variable ===
; Name: PRES_OUT
; Type: Variable
; Category: presentation
; Summary: 16-bit phase-owned output cursor.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction choreography uses it as the actor's framebuffer root.
; === End ===
PRES_OUT equ $00B7

; === Variable ===
; Name: PRES_REMAIN
; Type: Variable
; Category: presentation
; Summary: Reserved presentation count slot.
; Deep dive: screen-flow-and-intermissions
; Reads: None in this source file.
; Writes: None in this source file.
; Side effects: None.
; Invariants: Shares the direct-page layout with presentation helpers.
; === End ===
PRES_REMAIN equ $00B9
        ifne    HIGHSCORE_TEST_PROFILE

; === Variable ===
; Name: PRES_RUN
; Type: Variable
; Category: presentation
; Summary: Packet or render loop count.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: A zero map run triggers another run header; the address depends on HIGHSCORE_TEST_PROFILE.
; === End ===
PRES_RUN equ $00EA

; === Variable ===
; Name: PRES_VALUE
; Type: Variable
; Category: presentation
; Summary: Map tile or recolour temporary.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Persists the current map tile across load slices; the address depends on HIGHSCORE_TEST_PROFILE.
; === End ===
PRES_VALUE equ $00EB
        else

; === Variable ===
; Name: PRES_RUN
; Type: Variable
; Category: presentation
; Summary: Packet or render loop count.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: A zero map run triggers another run header; the address depends on HIGHSCORE_TEST_PROFILE.
; === End ===
PRES_RUN equ $00BB

; === Variable ===
; Name: PRES_VALUE
; Type: Variable
; Category: presentation
; Summary: Map tile or recolour temporary.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Persists the current map tile across load slices; the address depends on HIGHSCORE_TEST_PROFILE.
; === End ===
PRES_VALUE equ $00BC
        endc

; === Variable ===
; Name: PRES_MAPS
; Type: Variable
; Category: presentation
; Summary: Reserved presentation map slot.
; Deep dive: screen-flow-and-intermissions
; Reads: None in this source file.
; Writes: None in this source file.
; Side effects: None.
; Invariants: Named in the shared direct-page layout.
; === End ===
PRES_MAPS equ $00BD

; === Variable ===
; Name: PRES_SCORE_H
; Type: Variable
; Category: presentation
; Summary: Most significant packed score byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Starts the contiguous three-byte candidate score record.
; === End ===
PRES_SCORE_H equ $00BF

; === Variable ===
; Name: PRES_SCORE_M
; Type: Variable
; Category: presentation
; Summary: Middle packed score byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Follows the high byte in the candidate score record.
; === End ===
PRES_SCORE_M equ $00C0

; === Variable ===
; Name: PRES_SCORE_L
; Type: Variable
; Category: presentation
; Summary: Least significant packed score byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Completes the three-byte candidate score record.
; === End ===
PRES_SCORE_L equ $00C1

; === Variable ===
; Name: PRES_TMP_H
; Type: Variable
; Category: presentation
; Summary: Temporary byte or score byte count.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Score formatting decrements it after a pair of digits.
; === End ===
PRES_TMP_H equ $00C2

; === Variable ===
; Name: PRES_TMP_M
; Type: Variable
; Category: presentation
; Summary: Score significance flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Zero blanks leading zeroes; the first significant digit sets it.
; === End ===
PRES_TMP_M equ $00C3

; === Variable ===
; Name: PRES_TMP_L
; Type: Variable
; Category: presentation
; Summary: Latched packed score byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Preserves both nibbles across rendering the first digit.
; === End ===
PRES_TMP_L equ $00C4

; === Variable ===
; Name: PRES_DIGIT
; Type: Variable
; Category: presentation
; Summary: Reserved digit scratch slot.
; Deep dive: screen-flow-and-intermissions
; Reads: None in this source file.
; Writes: None in this source file.
; Side effects: None.
; Invariants: Named in the shared direct-page layout.
; === End ===
PRES_DIGIT equ $00C5

; === Variable ===
; Name: PRES_ROWS
; Type: Variable
; Category: presentation
; Summary: Remaining cells in the current load slice.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The decoder starts each slice with a budget of 32 cells.
; === End ===
PRES_ROWS equ $00C6

; === Variable ===
; Name: PRES_INSERT
; Type: Variable
; Category: presentation
; Summary: Candidate ranking slot.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Qualification uses $FF to represent no insertion slot.
; === End ===
PRES_INSERT equ $00C9

; === Variable ===
; Name: PRES_PHASE
; Type: Variable
; Category: presentation
; Summary: Screen-local script phase.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: $FF requests phase initialization; Instructions increments it after each consumed event.
; === End ===
PRES_PHASE equ $00CA

; === Variable ===
; Name: PRES_NAME_LEN
; Type: Variable
; Category: presentation
; Summary: Pending name length.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The disabled local editor bounds it by the name record width.
; === End ===
PRES_NAME_LEN equ $00CB

; === Variable ===
; Name: PRES_IDLE_ORIGIN
; Type: Variable
; Category: presentation
; Summary: 16-bit Attract idle origin.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Subtract from the presentation clock to obtain idle elapsed ticks.
; === End ===
PRES_IDLE_ORIGIN equ $00CC

; === Variable ===
; Name: PRES_ACTOR_FRAME
; Type: Variable
; Category: presentation
; Summary: Current sparse actor frame.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Indexes frame records in the currently selected actor payload.
; === End ===
PRES_ACTOR_FRAME equ $00CE

; === Variable ===
; Name: PRES_HIGHLIGHT
; Type: Variable
; Category: presentation
; Summary: Current colour nibble.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction choreography cycles 1 through 3.
; === End ===
PRES_HIGHLIGHT equ $00CF

; === Variable ===
; Name: PRES_ACTOR_KIND
; Type: Variable
; Category: presentation
; Summary: Phase-owned actor selector.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Shares a direct-page address with other phase-local uses.
; === End ===
PRES_ACTOR_KIND equ $00D0

; === Variable ===
; Name: PRES_DEMO_CAUSE
; Type: Variable
; Category: presentation
; Summary: Demo exit bookkeeping.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Shares $D1 with phase-local scratch.
; === End ===
PRES_DEMO_CAUSE equ $00D1

; === Variable ===
; Name: PRES_PREP_STATE
; Type: Variable
; Category: presentation
; Summary: Phase-owned preparation state.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Shares direct-page scratch with auxiliary overlays.
; === End ===
PRES_PREP_STATE equ $00D2

; === Variable ===
; Name: PRES_ACTOR_PHASE
; Type: Variable
; Category: presentation
; Summary: Selected actor overlay phase.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The loader uses $FF to force preparation for a new surface.
; === End ===
PRES_ACTOR_PHASE equ $00D3

; === Variable ===
; Name: PRES_HOLD_STATE
; Type: Variable
; Category: presentation
; Summary: Held-publication phase.
; Deep dive: screen-flow-and-intermissions
; Reads: Map loader and held-screen phase handlers.
; Writes: Hold and hydration helpers and completed-screen dispatch.
; Side effects: None.
; Invariants: Negative states divert the load tick to the hold helper.
; === End ===
PRES_HOLD_STATE equ $00D4

; === Variable ===
; Name: PRES_HOLD_CHUNK
; Type: Variable
; Category: presentation
; Summary: Held-copy progress.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The hold helper tracks chunk progress across ticks.
; === End ===
PRES_HOLD_CHUNK equ $00D5

; === Variable ===
; Name: PRES_HOLD_SAVED_FRONT
; Type: Variable
; Category: presentation
; Summary: Saved FRONT owner ID.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Used by the held-publication helper when restoring ownership.
; === End ===
PRES_HOLD_SAVED_FRONT equ $00D6

; === Variable ===
; Name: PRES_HOLD_SAVED_BACK
; Type: Variable
; Category: presentation
; Summary: Saved BACK owner ID.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Used by the held-publication helper when restoring ownership.
; === End ===
PRES_HOLD_SAVED_BACK equ $00D7

; === Variable ===
; Name: PRES_HOLD_GEN
; Type: Variable
; Category: presentation
; Summary: Held-publication generation.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Phase-local generation scratch for the hold helper.
; === End ===
PRES_HOLD_GEN equ $00D8

; === Variable ===
; Name: PRES_HOLD_OWNER
; Type: Variable
; Category: presentation
; Summary: Hydration owner marker.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Zero denotes the first owner; the complete loader also recognizes a negative boot marker.
; === End ===
PRES_HOLD_OWNER equ $00D9

; === Variable ===
; Name: PRES_DEMO_ROUTE
; Type: Variable
; Category: presentation
; Summary: Demo route cursor.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Entry clears it before the scripted maze movement.
; === End ===
PRES_DEMO_ROUTE equ $00DA

; === Variable ===
; Name: PRES_DEMO_LAST_X
; Type: Variable
; Category: presentation
; Summary: Last demo cell column.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dispatcher initializes this sentinel to $FF.
; === End ===
PRES_DEMO_LAST_X equ $00DB

; === Variable ===
; Name: PRES_DEMO_LAST_Y
; Type: Variable
; Category: presentation
; Summary: Last demo cell row.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dispatcher initializes this sentinel to $FF.
; === End ===
PRES_DEMO_LAST_Y equ $00DC

; === Variable ===
; Name: PRES_DEMO_DIR
; Type: Variable
; Category: presentation
; Summary: Scripted demo direction.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dispatcher initializes this sentinel to $FF.
; === End ===
PRES_DEMO_DIR equ $00DD

; === Variable ===
; Name: PRES_DEMO_NEXT
; Type: Variable
; Category: presentation
; Summary: Demo route lookahead.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Owned by the demo phase while the low overlay is installed.
; === End ===
PRES_DEMO_NEXT equ $00DE
PRES_HOLD_COPY equ $80
PRES_HOLD_PUBLISH equ $81
PRES_HOLD_HYDRATE equ 3
PRES_HOLD_FINAL equ $81

; === Variable ===
; Name: FB_FRONT_ID
; Type: Variable
; Category: framebuffer
; Summary: Published framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: Lives next to BACK_ID so hydration can swap the owner pair with one word store.
; === End ===
FB_FRONT_ID equ $008F

; === Variable ===
; Name: FB_BACK_ID
; Type: Variable
; Category: framebuffer
; Summary: Hidden framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: The foreground uses it to select the drawing surface and its metadata.
; === End ===
FB_BACK_ID equ $0090

; === Workspace ===
; Name: PRESENTATION_PENDING_NAME
; Type: Workspace
; Category: presentation
; Summary: Pending high-score glyph workspace.
; Deep dive: screen-flow-and-intermissions
; Reads: Name field drawing and ranking record commit.
; Writes: Name-entry editor for the current ranking candidate.
; Side effects: None.
; Invariants: Seven name bytes follow the three score bytes when committed.
; === End ===
PRESENTATION_PENDING_NAME equ $AFDE

; === Variable ===
; Name: PRES_NAME_ROW
; Type: Variable
; Category: presentation
; Summary: Name grid row.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor bounds it to 0 through 8.
; === End ===
PRES_NAME_ROW equ $00DF

; === Variable ===
; Name: PRES_NAME_COL
; Type: Variable
; Category: presentation
; Summary: Name grid column.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor bounds it to 0 through 4.
; === End ===
PRES_NAME_COL equ $00E0

; === Variable ===
; Name: PRES_NAME_REPEAT
; Type: Variable
; Category: presentation
; Summary: Name-grid repeat countdown.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor reloads it to six for a new move.
; === End ===
PRES_NAME_REPEAT equ $00E1

; === Variable ===
; Name: PRES_NAME_LAST_DIR
; Type: Variable
; Category: presentation
; Summary: Previous name-grid direction.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor compares it before accepting repeats.
; === End ===
PRES_NAME_LAST_DIR equ $00E2

; === Variable ===
; Name: PRES_NAME_OWNER
; Type: Variable
; Category: presentation
; Summary: Name cursor underlay owner.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Zero selects A and nonzero selects B.
; === End ===
PRES_NAME_OWNER equ $00E3

; === Variable ===
; Name: PRES_NAME_PTR
; Type: Variable
; Category: presentation
; Summary: 16-bit ranking record or phase entry pointer.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The usage depends on the current presentation owner.
; === End ===
PRES_NAME_PTR equ $00E4

; === Variable ===
; Name: PRES_NAME_TILE
; Type: Variable
; Category: presentation
; Summary: Pending name glyph temporary.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor saves the chosen glyph while indexing the name array.
; === End ===
PRES_NAME_TILE equ $00E6

; === Variable ===
; Name: PRES_NAME_FLAGS
; Type: Variable
; Category: presentation
; Summary: Name-entry flags.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Shares phase-owned direct-page storage with menu and other screens.
; === End ===
PRES_NAME_FLAGS equ $00E7

; === Variable ===
; Name: PRES_NAME_TIMER_PHASE
; Type: Variable
; Category: presentation
; Summary: Name countdown frame counter.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Resets when another timer box is due.
; === End ===
PRES_NAME_TIMER_PHASE equ $00E8

; === Variable ===
; Name: PRES_NAME_TIMER_BOX
; Type: Variable
; Category: presentation
; Summary: Next name countdown box index.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Reaching the generated box count triggers the timeout path.
; === End ===
PRES_NAME_TIMER_BOX equ $00E9

; === Workspace ===
; Name: PRES_CURSOR_SAVE_A
; Type: Workspace
; Category: presentation
; Summary: 128-byte cursor underlay for owner A.
; Deep dive: screen-flow-and-intermissions
; Reads: Disabled local cursor_restore for owner A.
; Writes: Initial and A-owner capture in the disabled local name editor.
; Side effects: None.
; Invariants: The disabled local name painter stores sixteen rows of eight bytes.
; === End ===
PRES_CURSOR_SAVE_A equ $A590

; === Workspace ===
; Name: PRES_CURSOR_SAVE_B
; Type: Workspace
; Category: presentation
; Summary: 128-byte cursor underlay for owner B.
; Deep dive: screen-flow-and-intermissions
; Reads: Disabled local cursor_restore for owner B.
; Writes: Initial and B-owner capture in the disabled local name editor.
; Side effects: None.
; Invariants: Keeps owner B restoration independent of A.
; === End ===
PRES_CURSOR_SAVE_B equ $A610
PRES_NAME_CL equ $FE
PRES_NAME_END equ $FD

; Shared by the Attract ranking refresh and post-game name-entry painters.
; === Subroutine ===
; Name: draw_score_value
; Type: Subroutine
; Category: render
; Summary: Paint six digits from three packed decimal bytes, with leading blanks.
; Deep dive: scores-turns-and-pause
; Arguments: B=palette, X=packed score on page $34 and Y=first of six BACK cells.
; Returns: X advances three bytes, Y six cells; U and caller PAR5 restored.
; Clobbers: A, B, CC, HUD_COLOR and PRES_TMP_H/M/L.
; Reads: Three packed BCD (binary-coded decimal) bytes.
; Writes: Six tile cells, palette and digit scratch.
; Side effects: Maps the score page before reading each source byte.
; Invariants: Internal zeroes remain digits; an all-zero score ends with a visible zero.
; Other entry points: None
; === End ===
draw_score_value
        lda     #PRESENTATION_HIGHSCORE_SCORE_BYTES ; Use highscore score bytes in A.
        bra     draw_score_value_init ; Initialize the shared packed-score loop.

; === Subroutine ===
; Name: draw_score_value_short
; Type: Subroutine
; Category: render
; Summary: Paint four digits using the same decoder and significance tracking as the six-digit entry.
; Deep dive: scores-turns-and-pause
; Arguments: B=palette, X=two packed decimal bytes on page $34 and Y=first of four BACK cells.
; Returns: X advances two bytes, Y four cells; U and caller PAR5 restored.
; Clobbers: A, B, CC, HUD_COLOR and PRES_TMP_H/M/L.
; Reads: Two packed BCD bytes.
; Writes: Four tile cells, palette and digit scratch.
; Side effects: Falls through into the common score decoder.
; Invariants: Source bytes contain decimal nibbles; an all-zero value still prints one zero.
; Other entry points:
;   draw_score_value_init - A is a positive packed byte count, B the colour, X the score and Y the destination.
; === End ===
draw_score_value_short
        lda     #PRESENTATION_HIGHSCORE_SCORE_BYTES-1 ; Use highscore score bytes-1 in A.

; Preserve the caller's mapping and U across the entire field. Re-select page $34 before
; reading each packed score byte because a digit or blank renderer can change PAR5.
draw_score_value_init
        stb     HUD_COLOR        ; Save B as the shared HUD foreground colour.
        sta     PRES_TMP_H       ; Save A as the temporary byte or score byte count.
        lda     PAR5             ; Read the current GIME $A000-$BFFF window into A.
        pshs    a                ; Save A on the system stack.
        pshs    u                ; Preserve U across text and descriptor renderer calls.
        clr     PRES_TMP_M       ; Clear significance so leading zero nibbles produce blank cells.

; Emit high nibble, then low nibble from the same saved packed byte. Preserve field width by
; painting an explicit blank for each suppressed leading digit. If no digit was significant,
; revisit the last cell and paint a numeric zero there.
draw_score_value_byte
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        sta     PRES_TMP_L       ; Save A as the latched packed score byte.
        lsra                     ; Shift A right, placing its low bit in carry.
        lsra                     ; Shift A right, placing its low bit in carry.
        lsra                     ; Shift A right, placing its low bit in carry.
        lsra                     ; Shift A right, placing its low bit in carry.
        anda    #$0F             ; Mask A with $0F.
        bsr     draw_score_value_digit ; Draw one decimal glyph or the blank leading-cell descriptor.
        lda     PRES_TMP_L       ; Read the latched packed score byte into A.
        anda    #$0F             ; Mask A with $0F.
        bsr     draw_score_value_digit ; Draw one decimal glyph or the blank leading-cell descriptor.
        dec     PRES_TMP_H       ; Count down temporary byte or score byte count; Z marks zero.
        bne     draw_score_value_byte ; While temporary byte or score byte count is nonzero, read the next packed byte from score RAM.
        tst     PRES_TMP_M       ; Test the score significance flag for zero or a set sign bit.
        bne     draw_score_value_done ; While score significance flag is nonzero, branch to draw_score_value_done.
        leay    -4,y             ; Revisit the last tile cell for an all-zero value.
        inc     PRES_TMP_M       ; Advance score significance flag by one.
        clra                     ; Clear A to zero.
        bsr     draw_score_value_digit ; Draw one decimal glyph or the blank leading-cell descriptor.
draw_score_value_done
        puls    u                ; Recover U from the system stack.
        puls    a                ; Recover A from the system stack.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return after restoring the incoming page mapping.

; === Subroutine ===
; Name: draw_score_value_digit
; Type: Subroutine
; Category: render
; Summary: Draw one decimal glyph or the blank leading-cell descriptor.
; Deep dive: scores-turns-and-pause
; Arguments: A=0 to 9, Y=tile, HUD_COLOR=palette and PRES_TMP_M=significance flag.
; Returns: Y advances four bytes and X is preserved.
; Clobbers: A, B, U, CC.
; Reads: A, HUD_COLOR and PRES_TMP_M.
; Writes: One tile and possibly PRES_TMP_M.
; Side effects: Calls a resident glyph or descriptor renderer.
; Invariants: After the first nonzero digit, zeroes are painted numerically.
; Other entry points: None
; === End ===
draw_score_value_digit
        tst     PRES_TMP_M       ; Test the score significance flag for zero or a set sign bit.
        bne     draw_score_value_numeric ; While score significance flag is nonzero, paint the numeric glyph, including internal zeroes.
        tsta                     ; Test A without changing it.
        bne     draw_score_value_start ; While nonzero or unequal, branch to draw_score_value_start.
        ldb     #PRESENTATION_NAME_ENTRY_BLACK_TILE ; Use name entry black tile in B.
        bra     draw_score_value_blank ; Paint the blank leading-cell descriptor.
draw_score_value_start
        inc     PRES_TMP_M       ; Latch the first significant digit so later zeroes are printed.
draw_score_value_numeric
        pshs    x,y              ; Save X, Y on the system stack.
        tfr     y,x              ; Pass the value in Y onward in X.
        jsr     PRES_MAIN_SHARED_MASK ; A is the numeric glyph; HUD_COLOR sets its field color.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        rts                      ; Return with Y pointing at the next digit cell.
draw_score_value_blank
        pshs    b,x,y            ; Save B, X, Y on the system stack.
        jsr     PRES_MAIN_DYNAMIC_TEXT ; B is the black leading-cell descriptor ID.
        puls    b,x,y            ; Recover B, X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        rts                      ; Return with Y pointing at the next digit cell.

presentation_module_end

        else
; FEAT-002 low-RAM presentation flow, copied to $1900 during GMC boot.
; DOC-002 source-contract mirror begins. Canonical definitions:
; wiki/internal/implementation/routine-catalog.html
; DOC-002 source-contract mirror profile copy Inputs: Source and destination identities, bounded count or stream metadata, and any required mapped page
; DOC-002 source-contract mirror profile copy Outputs: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; DOC-002 source-contract mirror profile copy Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile copy Reads: The declared source stream, table, framebuffer rows, or metadata record
; DOC-002 source-contract mirror profile copy Writes: Only the declared bounded destination record, cache, row range, or scratch fields
; DOC-002 source-contract mirror profile copy Side effects: May temporarily map a required GIME page while moving or decoding data
; DOC-002 source-contract mirror profile copy Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; DOC-002 source-contract mirror profile input Inputs: PIA input state, prior sampled state, and axis or key selection
; DOC-002 source-contract mirror profile input Outputs: Normalized input state, edge bits, or axis sample
; DOC-002 source-contract mirror profile input Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile input Reads: PIA registers and prior input samples
; DOC-002 source-contract mirror profile input Writes: Owned input state and temporary PIA scan selection
; DOC-002 source-contract mirror profile input Side effects: Temporarily drives keyboard or joystick scan hardware
; DOC-002 source-contract mirror profile input Invariants: PIA control and drive state are restored to the runtime convention before return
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
; DOC-002 source-contract mirror contract cold_ptr profile=copy: Resolve a pointer into the currently mapped presentation cold payload.
; DOC-002 source-contract mirror contract cold_read_byte profile=copy: Read one byte from the presentation cold payload while preserving mapping ownership.
; DOC-002 source-contract mirror contract colour_surface profile=render: Apply a generated sparse nibble-colour stream to a selected 16-by-16 presentation surface.
; DOC-002 source-contract mirror contract colour_tile profile=render: Replace every nonzero packed pixel pair in one selected 8-by-8 instruction tile.
; DOC-002 source-contract mirror contract draw_actor_overlay profile=render: Draw the selected presentation actor stream into the current presentation destination.
; DOC-002 source-contract mirror contract draw_cell profile=render: Draw cell.
; DOC-002 source-contract mirror contract draw_tile_id profile=render: Draw tile id.
; DOC-002 source-contract mirror contract gameplay_reentry profile=presentation: Restore gameplay mappings and state after presentation releases the interval.
; DOC-002 source-contract mirror contract init_gameplay profile=presentation: Initialize gameplay.
; DOC-002 source-contract mirror contract install_aux_runtime profile=presentation: Install aux runtime.
; DOC-002 source-contract mirror contract map_back profile=copy: Map back.
; DOC-002 source-contract mirror contract presentation_flow_tick profile=presentation: Dispatch the current presentation interval and return retain or release status.
; DOC-002 source-contract mirror contract scan_keys profile=input: Scan keys and, in complete profile, route an eligible automatic-loop wake.
; DOC-002 source-contract mirror contract start_screen profile=presentation: Load the requested screen; clear menu repeat and shared P1 validity on complete-profile screen changes, initialize Instructions player fields to score zero, stage one, and no lives, multiplier, SPECIAL, or EXTRA progress before marking that snapshot ready; Level Start resets bonus state only for Attract preview or fresh-game context.
; DOC-002 source-contract mirror contract timer profile=presentation: Advance and return the current presentation interval timer.
; DOC-002 source-contract mirror ends.
        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_presentation.inc"
        include "ladybug_presentation_symbols.inc"
        include "ladybug_audio_symbols.inc"

PAR1    equ $FFA1
PAR2    equ $FFA2
PAR3    equ $FFA3
PAR4    equ $FFA4
PAR5    equ $FFA5
PIA_DA  equ $FF00
PIA_CRA equ $FF01
PIA_DB  equ $FF02
PIA_CRB equ $FF03
PRESENTATION_MODULE_DRAW equ $0821
PRESENTATION_HOLD_BEGIN equ $06C5
PRESENTATION_HOLD_TICK equ $06C7
PRESENTATION_ATTRACT_OVERLAY equ $06C9
INSTRUCTION_RUNTIME_TICK equ $0300
DEMO_RUNTIME_TICK equ $0300
AUDIO_INIT_EXEC equ $0303
BLIT_TILE equ PRES_MAIN_BLIT_TILE
SPARSE_ENEMY_PAYLOAD_PAGE equ $35
SPARSE_PLAYER_PAYLOAD_PAGE equ $39
SPARSE_ENEMY_INDEX_ADDR equ $A000
SPARSE_PLAYER_INDEX_ADDR equ $A000
PRESENTATION_GAMEPLAY_TILES equ $E3D0
ATTRACT_PLAYER_DST equ $661C
ATTRACT_ENEMY_DST equ $2CA4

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
PLAYER_FB equ $000B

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
PLAYER_BG_PTR equ $00A2

; === Variable ===
; Name: INITIAL_ENTRY_STATE
; Type: Variable
; Category: presentation
; Summary: Automatic maze-entry state.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: A nonzero state prevents a held start from replacing the active entrant.
; === End ===
INITIAL_ENTRY_STATE equ $00A0
ENTRY_WAIT_STAGE equ 1

; === Variable ===
; Name: PLAYER_BG_VALID
; Type: Variable
; Category: presentation
; Summary: Player save-under validity flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The actor is restored only when the save record is valid.
; === End ===
PLAYER_BG_VALID equ $006A

; === Workspace ===
; Name: PLAYER_BG
; Type: Workspace
; Category: presentation
; Summary: Default player save-under workspace.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: Resident player save buffer when the default pointer is selected.
; Side effects: None.
; Invariants: Screen completion restores this base pointer before clearing validity.
; === End ===
PLAYER_BG equ $A300

; === Variable ===
; Name: BACK_ID
; Type: Variable
; Category: framebuffer
; Summary: Hidden framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: Zero maps A at page $30; nonzero maps B at $2C.
; === End ===
BACK_ID equ $0090

; === Variable ===
; Name: PENDING
; Type: Variable
; Category: framebuffer
; Summary: Framebuffer publication request.
; Deep dive: framebuffer-publication
; Reads: Resident vertical-border interrupt and foreground publication guards.
; Writes: Foreground publication producers and the resident vertical-border interrupt.
; Side effects: None.
; Invariants: The interrupt handler consumes this flag at the vertical border.
; === End ===
PENDING equ $0091

; === Variable ===
; Name: ACTIVE
; Type: Variable
; Category: framebuffer
; Summary: Foreground framebuffer work flag.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Hydration and frame helpers use it to coordinate outstanding work.
; === End ===
ACTIVE  equ $0098

; === Variable ===
; Name: FB_INIT_STATE
; Type: Variable
; Category: framebuffer
; Summary: Framebuffer initialization state.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Legacy gameplay setup marks initialization after shared reset.
; === End ===
FB_INIT_STATE equ $009A

; === Workspace ===
; Name: FB_META_A
; Type: Workspace
; Category: presentation
; Summary: Start of the two gameplay framebuffer ledgers.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Legacy reentry clears both owner ledgers up to FB_META_END.
; === End ===
FB_META_A equ $A900
FB_META_END equ $AB00
ENTITY_TABLE equ $A380
ENTITY_SKULL equ 1
DEATH   equ $004D
DEATH_T equ $003A

; === Variable ===
; Name: STAGE_PENDING
; Type: Variable
; Category: presentation
; Summary: Pending stage advance flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The normal dispatcher checks it before moving into Level Start.
; === End ===
STAGE_PENDING equ $0026
JOY_DIR equ $0005
PLAYER_DIR equ $0006
PLAYER_FACE equ $0007
PLAYER_WANT equ $000F
PLAYER_MANUAL equ $0018
PLAYER_STEP equ $0008
PLAYER_CELL_X equ $0009
PLAYER_CELL_Y equ $000A
SCORE   equ $001D
RF_STAGE equ $40
DIR_N   equ 0
DIR_E   equ 1
DIR_S   equ 2
DIR_W   equ 3
DIR_NONE equ $FF

MODE_NORMAL equ 0
MODE_LOAD equ 1
MODE_ATTRACT equ 2
MODE_INSTRUCTIONS equ 3
MODE_DEMO equ 4
MODE_PRESENTATION_UI equ 5
MODE_LEVEL equ 6
MODE_GAMEOVER equ 7
MODE_NAME equ 8
PRES_CONTEXT_NEXT_STAGE equ 2

        ifne    COMPLETE_PROFILE
ATTRACT_OVERLAY_ENABLED equ 1
        else
        ifeq    BUG011_DEVELOPMENT_PROFILE
ATTRACT_OVERLAY_ENABLED equ 1
        else
ATTRACT_OVERLAY_ENABLED equ 0
        endc
        endc

        org $1900

; The dispatcher has two jobs: establish the phase owners on its first call, then decide who
; owns each foreground interval. A zero return lets the normal simulation run. Retaining the
; interval lets presentation complete an input, rendering or transition step before gameplay
; resumes.
;
; === Subroutine ===
; Name: presentation_flow_tick
; Type: Subroutine
; Category: presentation
; Summary: Initialize presentation once, service input and audio as configured, then dispatch the foreground interval by mode.
; Deep dive: screen-flow-and-intermissions
; Arguments: Direct page $00; foreground interval at the resident entry.
; Returns: A=0 releases to gameplay, A=1 retains the interval.
; Clobbers: A, B, X, Y, U, CC via dispatched handler.
; Reads: PRES_MAGIC, PRES_MODE, input edges and profile-selected phase owners.
; Writes: Presentation mode, timers and handler-owned state.
; Side effects: May compose or queue BACK, or hand the interval to another overlay.
; Invariants: The resident interrupt handler owns FRONT publication.
; Other entry points: None
; === End ===
presentation_flow_tick
        lda     PRES_MAGIC       ; Read the initialization signature into A.
        cmpa    #$A5             ; Compare A with $A5, leaving the result in the flags.
        beq     pft_helper_ready ; If equal to $A5, skip reinstalling presentation phase owners.
        lbsr    install_aux_runtime ; Use the profile-selected installer for the low-RAM auxiliary slot.
pft_helper_ready
        ifeq    HIGHSCORE_TEST_PROFILE
        lbsr    scan_keys        ; Collect new key edges or delegate to the complete banked input owner.
        endc
        lda     PRES_MAGIC       ; Read the initialization signature into A.
        cmpa    #$A5             ; Compare A with $A5, leaving the result in the flags.
        beq     pft_ready        ; If equal to $A5, dispatch the already initialized phase.
        lda     #$A5             ; Use $A5 in A.
        sta     PRES_MAGIC       ; Save A as the initialization signature.
        clr     PRES_MODE        ; Clear foreground presentation mode to zero.
        clr     PRES_CONTEXT     ; Clear Level Start or presentation context to zero.
        clr     PRES_DEMO_CAUSE  ; Clear demo exit bookkeeping to zero.
        clr     PRES_DEMO_ROUTE  ; Clear demo route cursor to zero.
        clr     PRES_ACTOR_FRAME ; Clear current sparse actor frame to zero.
        ifne    HIGHSCORE_TEST_PROFILE
        lda     #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Use map enter high score in A.
        else
        lda     #PRESENTATION_MAP_ATTRACT ; Use map attract in A.
        endc
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return A=1 after routing quit to the Attract load.
pft_ready
        ifne    HIGHSCORE_TEST_PROFILE
        lbra    pft_dispatch     ; Enter mode dispatch after setup and input checks.
        endc

; Mode dispatch happens after the first-use and input checks. The branch to a phase handler
; shares the original call frame, so the handler's A value reaches the foreground loop
; directly.
pft_dispatch
        lda     <PRES_MODE       ; Read the foreground presentation mode into A.
        beq     normal_tick      ; When equal or zero, branch to normal_tick.
        cmpa    #MODE_LOAD       ; Compare A with mode load, leaving the result in the flags.
        lbeq    load_tick        ; If equal to mode load, branch to load_tick.
        cmpa    #MODE_ATTRACT    ; Compare A with mode attract, leaving the result in the flags.
        lbeq    attract_tick     ; If equal to mode attract, branch to attract_tick.
        ifne    BUG011_DEVELOPMENT_PROFILE
        cmpa    #MODE_INSTRUCTIONS ; Compare A with mode instructions, leaving the result in the flags.
        lbeq    instructions_tick ; If equal to mode instructions, branch to instructions_tick.
        endc
        ifne    COMPLETE_PROFILE
        cmpa    #MODE_DEMO       ; Compare A with mode demo, leaving the result in the flags.
        lbeq    demo_tick        ; If equal to mode demo, branch to demo_tick.
        else
        ifeq    BUG011_DEVELOPMENT_PROFILE
        cmpa    #MODE_DEMO       ; Compare A with mode demo, leaving the result in the flags.
        lbeq    demo_tick        ; If equal to mode demo, branch to demo_tick.
        endc
        endc
        cmpa    #MODE_PRESENTATION_UI ; Compare A with mode presentation ui, leaving the result in the flags.
        lbeq    presentation_ui_tick ; If equal to mode presentation ui, branch to presentation_ui_tick.
        cmpa    #MODE_LEVEL      ; Compare A with mode level, leaving the result in the flags.
        lbeq    level_tick       ; If equal to mode level, branch to level_tick.
        ifne    HIGHSCORE_TEST_PROFILE
        cmpa    #MODE_GAMEOVER   ; Compare A with mode gameover, leaving the result in the flags.
        lbeq    gameover_tick    ; If equal to mode gameover, branch to gameover_tick.
        cmpa    #MODE_NAME       ; Compare A with mode name, leaving the result in the flags.
        lbeq    name_tick        ; If equal to mode name, branch to name_tick.
        lbra    attract_tick     ; Continue at attract_tick.
        else
        ifne    BUG011_DEVELOPMENT_PROFILE
        ifne    COMPLETE_PROFILE
        jmp     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
        else
        lbra    attract_tick     ; Continue at attract_tick.
        endc
        else
        cmpa    #MODE_GAMEOVER   ; Compare A with mode gameover, leaving the result in the flags.
        lbeq    gameover_tick    ; If equal to mode gameover, branch to gameover_tick.
        lbra    name_tick        ; Continue at name_tick.
        endc
        endc

; === Subroutine ===
; Name: install_aux_runtime
; Type: Subroutine
; Category: copy
; Summary: Use the profile-selected installer for the low-RAM auxiliary slot.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: Page-$24 auxiliary image staged by the loader.
; Returns: Phase-selected runtime installed at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Generated source address and byte count for the selected image.
; Writes: The low-RAM overlay slot and PAR5.
; Side effects: Replaces the previous overlay image.
; Invariants: Caller owns the phase transition before replacing live low-RAM code.
; Other entry points: None
; === End ===
install_aux_runtime
        ifne    COMPLETE_PROFILE
        bra     install_instruction_runtime ; Continue at install_instruction_runtime.
        else
        ifne    BUG011_DEVELOPMENT_PROFILE
        ldx     #PRESENTATION_INSTRUCTION_RUNTIME_ADDRESS ; Point X at runtime address.
        ldu     #PRESENTATION_INSTRUCTION_RUNTIME_BYTES ; Point U at runtime bytes.
        else
        ldx     #PRESENTATION_DEMO_RUNTIME_ADDRESS ; Point X at demo runtime address.
        ldu     #PRESENTATION_DEMO_RUNTIME_BYTES ; Point U at demo runtime bytes.
        endc
        lda     #$24             ; Select the staged presentation page value in A.
        bra     install_aux_runtime_copy ; Join the common low-RAM overlay copy.
        endc

        ifne    COMPLETE_PROFILE

; === Subroutine ===
; Name: install_instruction_runtime
; Type: Subroutine
; Category: copy
; Summary: Install the staged development Instructions owner in the low-RAM slot.
; Deep dive: screen-flow-and-intermissions
; Arguments: Staged Instructions payload and generated length available.
; Returns: Image copied at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Page-$24 Instructions image and generated byte count.
; Writes: Low overlay RAM and PAR5.
; Side effects: Joins the shared copy loop.
; Invariants: The source image fits the reserved execution slot.
; Other entry points: None
; === End ===
install_instruction_runtime
        ldx     #PRESENTATION_INSTRUCTION_RUNTIME_ADDRESS ; Point X at runtime address.
        ldu     #PRESENTATION_INSTRUCTION_RUNTIME_BYTES ; Point U at runtime bytes.
        lda     #$24             ; Select the staged presentation page value in A.
        bra     install_aux_runtime_copy ; Join the common low-RAM overlay copy.

; === Subroutine ===
; Name: install_demo_runtime
; Type: Subroutine
; Category: copy
; Summary: Install the staged demo owner in the low-RAM slot.
; Deep dive: screen-flow-and-intermissions
; Arguments: Staged demo payload and generated length available.
; Returns: Image copied at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Page-$24 demo image and generated byte count.
; Writes: Low overlay RAM and PAR5.
; Side effects: Joins the shared copy loop.
; Invariants: The source image fits the reserved execution slot.
; Other entry points: None
; === End ===
install_demo_runtime
        ldx     #PRESENTATION_DEMO_RUNTIME_ADDRESS ; Point X at demo runtime address.
        ldu     #PRESENTATION_DEMO_RUNTIME_BYTES ; Point U at demo runtime bytes.
        lda     #$24             ; Select the staged presentation page value in A.
        bra     install_aux_runtime_copy ; Join the common low-RAM overlay copy.

; === Subroutine ===
; Name: install_highscore_runtime
; Type: Subroutine
; Category: copy
; Summary: Install the staged ranking and name-entry owner in the low-RAM slot.
; Deep dive: screen-flow-and-intermissions
; Arguments: Staged high-score payload and generated length available.
; Returns: Image copied at $0300; PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Page-$24 ranking image and generated byte count.
; Writes: Low overlay RAM and PAR5.
; Side effects: Falls through to the shared copy loop.
; Invariants: The source image fits the reserved execution slot.
; Other entry points: None
; === End ===
install_highscore_runtime
        ldx     #PRESENTATION_HIGHSCORE_RUNTIME_ADDRESS ; Point X at highscore runtime address.
        ldu     #PRESENTATION_HIGHSCORE_RUNTIME_BYTES ; Point U at highscore runtime bytes.
        lda     #$24             ; Select the staged presentation page value in A.
        endc

; The source is staged in page $24 and execution is elsewhere while the loop overwrites the
; previous low-RAM owner. A positive generated length in Y controls the copy independently
; of the source and destination addresses.
;
; === Subroutine ===
; Name: install_aux_runtime_copy
; Type: Subroutine
; Category: copy
; Summary: Copy a staged phase-owner image into the shared execution slot.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A=source bank, X=mapped source address, U=positive byte count.
; Returns: Source and destination pointers advanced, Y=0 and PAR5=$34.
; Clobbers: A, X, Y, U, CC.
; Reads: Exactly U input bytes from the selected page.
; Writes: Exactly U bytes from $0300 and PAR5.
; Side effects: Changes the owner of the low executable overlay.
; Invariants: The helper executes outside the slot it replaces.
; Other entry points: None
; === End ===
install_aux_runtime_copy
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        exg     u,y              ; Exchange U and Y for the next register or owner handoff.
        ldu     #$0300           ; Use $0300 in U.
install_aux_runtime_byte
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        sta     ,u+              ; Write A to the byte at U and advance U by 1.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     install_aux_runtime_byte ; While -1,y is nonzero, branch to install_aux_runtime_byte.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with the new overlay installed and game-state RAM mapped.

; Stage handoff and start requests stay in the foreground dispatcher. Let the old player
; footprint settle before the stage initializer changes BACK.
;
; === Subroutine ===
; Name: normal_tick
; Type: Subroutine
; Category: presentation
; Summary: Choose between legacy gameplay, stage handoff and game-over presentation.
; Deep dive: screen-flow-and-intermissions
; Arguments: Foreground dispatch with PRES_MODE=0.
; Returns: A=0 continues gameplay, A=1 retains for presentation.
; Clobbers: A, B, X, Y, U, CC via screen/stage helpers.
; Reads: Turn, death, stage, input and intermission state.
; Writes: PRES_CONTEXT and state of any newly started screen.
; Side effects: Complete builds can install and enter the intermission overlay.
; Invariants: Stage handoff waits for restoration of the previous player footprint.
; Other entry points: None
; === End ===
normal_tick
        lda     DEATH            ; Read the gameplay death state into A.
        cmpa    #4               ; Compare A with 4, leaving the result in the flags.
        bne     normal_stage     ; If different from 4, branch to normal_stage.
        ifne    HIGHSCORE_TEST_PROFILE
        lda     #PRESENTATION_MAP_GAME_OVER ; Use map game over in A.
        else
        ifne    BUG011_DEVELOPMENT_PROFILE
        ifne    COMPLETE_PROFILE
        ; Complete installs phase owners before loading the screen selector.
        else
        lda     #PRESENTATION_MAP_ATTRACT ; Use map attract in A.
        endc
        else
        lda     #PRESENTATION_MAP_GAME_OVER ; Use map game over in A.
        endc
        endc
        ifne    COMPLETE_PROFILE
        jsr     AUDIO_INIT_EXEC  ; Call the low-RAM audio initialization entry.
        bsr     install_highscore_runtime ; Install the staged ranking and name-entry owner in the low-RAM slot.
        lda     #PRESENTATION_MAP_GAME_OVER ; Use map game over in A.
        endc
        bsr     start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
normal_stage
        tst     STAGE_PENDING    ; Test the pending stage advance flag for zero or a set sign bit.
        beq     normal_start     ; When pending stage advance flag is zero, branch to normal_start.
        tst     <$51             ; Test the $51 for zero or a set sign bit.
        bne     normal_game      ; While $51 is nonzero, release this interval to the normal gameplay loop.
        jsr     PRES_MAIN_NEXT_STAGE ; Run resident next-stage initialization on BACK.
        ifne    COMPLETE_PROFILE
        lda     #PRES_CONTEXT_NEXT_STAGE ; Use context next stage in A.
        else
        lda     #1               ; Use 1 in A.
        endc
        sta     <PRES_CONTEXT    ; Save A as the Level Start or presentation context.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        bsr     start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
normal_start
        tst     INITIAL_ENTRY_STATE ; Test the automatic maze-entry state for zero or a set sign bit.
        bne     normal_game       ; held start cannot replace an active entrant
        lda     PRES_EVENT       ; Read the fresh presentation input edges into A.
        bita    #1               ; Test mask 1 against A without changing the register.
        beq     normal_game      ; When 1 is zero, release this interval to the normal gameplay loop.
        lda     #1               ; Use 1 in A.
        sta     PRES_CONTEXT     ; Save A as the Level Start or presentation context.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        bsr     start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Keep presentation in control while Level Start loads.
normal_game
        clra                     ; Clear A to zero.
        rts                      ; Return A=0 to the interval caller.

; Keep the selected screen identity separate from the decoder cursors. Hydrating a second
; framebuffer owner can reset the cursors for the same map without replacing the low-RAM
; runtime.
;
; === Subroutine ===
; Name: start_screen
; Type: Subroutine
; Category: presentation
; Summary: Select a map, reset its run decoder, and map the destination BACK.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=generated map selector.
; Returns: Map loading initialized; no register status.
; Clobbers: A, B, X, Y, U, CC via initialization and hold helpers.
; Reads: PRES_SCREEN, PRES_CONTEXT and generated map directory.
; Writes: PRES_SCREEN, PRES_MODE, decode cursors, and profile-specific HUD/menu state.
; Side effects: May install the Instructions overlay, reset the session or start the presentation hold.
; Invariants: Complete profile preserves next-stage context; reuse entry skips overlay initialization.
; Other entry points: None
; === End ===
start_screen
        sta     <PRES_SCREEN     ; Save A as the selected map number.
        ifeq    HIGHSCORE_TEST_PROFILE
        ifne    COMPLETE_PROFILE
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with map attract, leaving the result in the flags.
        bne     start_screen_context_ready ; If different from map attract, branch to start_screen_context_ready.
        clr     PRES_CONTEXT     ; Clear Level Start or presentation context to zero.
start_screen_context_ready
        endc
        ifne    COMPLETE_PROFILE
        jsr     PRES_MAIN_INSTALL_PHASE_TILES ; Install the gameplay tile payload for the upcoming phase.
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS ; Compare A with map instructions, leaving the result in the flags.
        beq     start_screen_instruction_install ; If equal to map instructions, branch to start_screen_instruction_install.
        tsta                     ; Test A without changing it.
        bne     start_screen_no_instruction_install ; While nonzero or unequal, branch to start_screen_no_instruction_install.
start_screen_instruction_install
        lbsr    install_instruction_runtime ; Install the staged development Instructions owner in the low-RAM slot.
        lda     PRES_SCREEN      ; Read the selected map number into A.

; At this join, the map selector is already in A and any auxiliary installation has been
; handled. The hydration path can enter here to restart at cell zero for its second owner.
;
; === Subroutine ===
; Name: start_screen_no_instruction_install
; Type: Subroutine
; Category: presentation
; Summary: Restart map hydration without overwriting the installed low-RAM overlay.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=current map selector; PRES_SCREEN already records that screen.
; Returns: Map decoder and BACK set up for another pass.
; Clobbers: A, B, X, Y, U, CC via mapping and hold helpers.
; Reads: Generated map directory and PRES_SCREEN.
; Writes: PRES_MODE, PRES_IN, PRES_RUN, PRES_CELL, PRES_X, PRES_Y and PRES_DST.
; Side effects: Maps the second owner during a held presentation load.
; Invariants: Caller selects the intended BACK owner before entering.
; Other entry points: None
; === End ===
start_screen_no_instruction_install
        endc
        endc
        tfr     a,b              ; Pass the value in A onward in B.
        aslb                     ; Double B, shifting its high bit into carry.
        ifne    HIGHSCORE_TEST_PROFILE+COMPLETE_PROFILE
        ldx     #PRES_MAIN_MAP_STREAM_OFFSETS ; Point X at main map stream offsets.
        else
        leax    map_stream_offsets,pcr ; Address map stream offsets relative to the current code in X.
        endc
        ldd     b,x              ; Read the word at X+B into D.
        std     PRES_IN          ; Save D as the 16-bit cold stream cursor.
        clr     PRES_RUN         ; Clear packet or render loop count to zero.
        lda     #MODE_LOAD       ; Use mode load in A.
        sta     PRES_MODE        ; Save A as the foreground presentation mode.
        clra                     ; Clear A to zero.
        clrb                     ; Clear B to zero.
        std     PRES_CELL        ; Save D as the 16-bit decoded map cell count.
        std     PRES_X           ; Save D as the decoded map column.
start_screen_map
        ldd     #$2000           ; Use $2000 in D.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
        lbsr    map_back         ; Map the four framebuffer pages for the current hidden owner.
        lda     PRES_SCREEN      ; Read the selected map number into A.
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS ; Compare A with map instructions, leaving the result in the flags.
        bls     start_screen_hold ; If unsigned at or below the threshold, branch to start_screen_hold.
        cmpa    #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Compare A with map enter high score, leaving the result in the flags.
        bne     start_screen_done ; If different from map enter high score, branch to start_screen_done.
start_screen_hold
        jsr     PRESENTATION_HOLD_BEGIN ; Start the hold protocol for the selected screen.
start_screen_done
        rts                      ; Return with the selected map ready to decode into BACK.

; Negative hold states give the interval to the hold helper. Otherwise the incremental run
; decoder works up to 32 cells from the current stream, retaining the run and raster cursors
; for its next slice.
;
; === Subroutine ===
; Name: load_tick
; Type: Subroutine
; Category: presentation
; Summary: Decode up to 32 cells of the current map and handle completed-screen publication.
; Deep dive: screen-flow-and-intermissions
; Arguments: Foreground presentation dispatch during MODE_LOAD.
; Returns: A=1 on the ordinary load path; delegated helpers supply their own status.
; Clobbers: A, B, X, Y, U, CC via map and phase helpers.
; Reads: Cold run packets, decode cursor, screen and hold state.
; Writes: Mapped BACK pixels, decode state, hold and publication state.
; Side effects: Complete builds can service pending menu commands before decoding.
; Invariants: Cells advance in row order; the interrupt handler publishes pending BACK.
; Other entry points: None
; === End ===
load_tick
        lda     PRES_HOLD_STATE  ; Read the held-publication phase into A.
        bpl     load_tick_normal ; If the value is nonnegative, give this tick to incremental map decoding.
        jmp     PRESENTATION_HOLD_TICK ; Delegate this interval to the held-publication helper.
load_tick_normal
        lda     #32              ; Use 32 in A.
        sta     PRES_ROWS        ; Save A as the remaining cells in the current load slice.

; Read a count and tile ID when the previous legacy run ends. A run may continue into the
; next slice; the packed raster destination advances one tile per decoded cell.
load_cells
        ldd     PRES_CELL        ; Read the 16-bit decoded map cell count into D.
        cmpd    #PRESENTATION_MAP_BYTES ; Stop when the linear map cell count reaches the generated map size.
        bhs     load_done        ; If unsigned at or above the threshold, complete the hidden surface and prepare publication.
        tst     PRES_RUN         ; Test the packet or render loop count for zero or a set sign bit.
        bne     load_value_ready ; While packet or render loop count is nonzero, draw another cell from the current run.
        lbsr    cold_read_byte   ; Read the next mapped stream byte and advance its logical cursor.
        sta     PRES_RUN         ; Save A as the packet or render loop count.
        lbsr    cold_read_byte   ; Read the next mapped stream byte and advance its logical cursor.
        sta     PRES_VALUE       ; Save A as the map tile or recolour temporary.
load_value_ready
        ldb     PRES_VALUE       ; Read the map tile or recolour temporary into B.
        lbsr    draw_cell        ; Paint or skip a map cell and advance the destination by one tile.
        dec     PRES_RUN         ; Count down packet or render loop count; Z marks zero.
        inc     PRES_CELL+1      ; Advance low byte of the 16-bit decoded map cell count by one.
        bne     load_advance     ; While low byte of the 16-bit decoded map cell count is nonzero, advance the map column after accounting for the cell.
        inc     PRES_CELL        ; Advance 16-bit decoded map cell count by one.

; Forty four-byte tiles fill one packed scanline. The cell painter has already advanced
; through those 160 bytes, so add seven more scanlines (1120 bytes) to move from the end of
; one tile row to the start of the next.
load_advance
        inc     PRES_X           ; Advance decoded map column by one.
        lda     PRES_X           ; Read the decoded map column into A.
        cmpa    #40              ; Detect the wrap at the fortieth tile column.
        blo     load_next        ; If unsigned below the threshold, continue within the current load budget.
        clr     PRES_X           ; Clear decoded map column to zero.
        inc     PRES_Y           ; Advance decoded map row by one.
        ldd     PRES_DST         ; Read the 16-bit drawing destination into D.
        addd    #1120            ; Skip seven 160-byte scanlines to the next tile row.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
load_next
        dec     PRES_ROWS        ; Count down remaining cells in the current load slice; Z marks zero.
        bne     load_cells       ; While remaining cells in the current load slice is nonzero, decode the next map cell within this slice.
        lda     #1               ; Use 1 in A.
        rts                      ; Return A=1 so the next interval can decode the next slice.

; After the last static cell, finish any screen-specific overlay while BACK is still hidden.
; A held screen goes through both owners before ordinary ticks resume.
load_done
        ifeq COMPLETE_PROFILE
        ldb     PRES_SCREEN      ; Read the selected map number into B.
        cmpb    #PRESENTATION_MAP_INSTRUCTIONS ; Compare B with map instructions, leaving the result in the flags.
        bne     load_done_no_cucumber ; If different from map instructions, branch to load_done_no_cucumber.
        ldd     #PRESENTATION_INSTRUCTION_CUCUMBER_STREAM ; Use cucumber stream in D.
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        tfr     x,u              ; Pass the value in X onward in U.
        ldx     #PRESENTATION_INSTRUCTION_CUCUMBER_DST ; Point X at cucumber dst.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
load_done_no_cucumber
        endc
        ifne    HIGHSCORE_TEST_PROFILE
        ldb     PRES_SCREEN      ; Read the selected map number into B.
        cmpb    #PRESENTATION_MAP_HIGH_SCORE ; Compare B with map high score, leaving the result in the flags.
        beq     load_done_dynamic_high ; If equal to map high score, branch to load_done_dynamic_high.
        cmpb    #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Compare B with map enter high score, leaving the result in the flags.
        bne     load_done_dynamic_ready ; If different from map enter high score, branch to load_done_dynamic_ready.
        jsr     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
        bra     load_done_dynamic_ready ; Continue at load_done_dynamic_ready.
load_done_dynamic_high
        ifne    COMPLETE_PROFILE
        lbsr    install_demo_runtime ; Install the staged demo owner in the low-RAM slot.
        endc
        jsr     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
load_done_dynamic_ready
        else
        ifne    COMPLETE_PROFILE
        ldb     PRES_SCREEN      ; Read the selected map number into B.
        cmpb    #PRESENTATION_MAP_HIGH_SCORE ; Compare B with map high score, leaving the result in the flags.
        blo     load_done_dynamic_ready ; If unsigned below the threshold, branch to load_done_dynamic_ready.
        jsr     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
load_done_dynamic_ready
        endc
        endc
        lda     PRES_HOLD_STATE  ; Read the held-publication phase into A.
        beq     load_done_publish ; When equal or zero, request publication of the completed BACK.
        cmpa    #PRES_HOLD_HYDRATE ; Compare A with hold hydrate, leaving the result in the flags.
        bne     load_done_publish ; If different from hold hydrate, request publication of the completed BACK.
        lda     PRES_SCREEN      ; Read the selected map number into A.
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with map attract, leaving the result in the flags.
        bne     load_done_hold_plain ; If different from map attract, capture the hidden surface without an actor overlay.
        ifne    ATTRACT_OVERLAY_ENABLED
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_ACTOR_PHASE ; Save A as the selected actor overlay phase.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     PRESENTATION_ATTRACT_OVERLAY ; Render the next actor presentation update on BACK.
        bra     load_done_hold_owner ; Continue the held two-owner hydration sequence.
        else
        bra     load_done_hold_plain ; Capture the hidden surface without an actor overlay.
        endc
load_done_hold_plain
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        clr     PLAYER_BG_VALID  ; Clear player save-under validity flag to zero.
        jsr     PRES_MAIN_FB_CAPTURE ; Capture the completed framebuffer owner metadata.

; The hold path points CPU writes at each owner in sequence. The first pass exchanges
; front/back IDs and restarts the map; the second restores the ID order before normal
; publication.
load_done_hold_owner
        tst     PRES_HOLD_OWNER  ; Test the hydration owner marker for zero or a set sign bit.
        bne     load_done_hold_second ; While hydration owner marker is nonzero, branch to load_done_hold_second.
        lda     #1               ; Use 1 in A.
        sta     PRES_HOLD_OWNER  ; Save A as the hydration owner marker.
        ldd     FB_FRONT_ID      ; Read the published framebuffer owner ID into D.
        exg     a,b              ; Exchange A and B for the next register or owner handoff.
        std     FB_FRONT_ID      ; Save D as the published framebuffer owner ID.
        lda     PRES_SCREEN      ; Read the selected map number into A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        rts                      ; Retain the interval while the second owner loads.
load_done_hold_second
        orcc    #$10             ; Mask IRQ before the shared publication or owner update.
        ldd     FB_FRONT_ID      ; Read the published framebuffer owner ID into D.
        exg     a,b              ; Exchange A and B for the next register or owner handoff.
        std     FB_FRONT_ID      ; Save D as the published framebuffer owner ID.
        andcc   #$EF             ; Clear the IRQ mask after the shared update.
        jsr     PRES_MAIN_FB_FINISH ; Finish BACK work through the resident publication protocol.
        lda     #PRES_HOLD_FINAL ; Use hold final in A.
        sta     PRES_HOLD_STATE  ; Save A as the held-publication phase.

; Separate composition from visibility: set the pending flag with IRQ masked, then select
; the new foreground dispatch mode. The vertical-border interrupt uses the pending flag to
; publish the completed BACK.
;
; === Subroutine ===
; Name: load_done_publish
; Type: Subroutine
; Category: presentation
; Summary: Queue the completed BACK for vertical-border publication and initialize the next mode.
; Deep dive: framebuffer-publication
; Arguments: BACK contains the completed map; PRES_SCREEN identifies its mode table entry.
; Returns: A=1; PAR5=$34.
; Clobbers: A, B, X, CC.
; Reads: PRES_SCREEN and the screen-to-mode table.
; Writes: PENDING, PRES_MODE, phase and timing state, player save-under state and PAR5.
; Side effects: Masks IRQ while setting PENDING, then reenables IRQ.
; Invariants: The interrupt handler consumes PENDING to publish BACK.
; Other entry points: None
; === End ===
load_done_publish
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        orcc    #$10             ; Mask IRQ around the shared publication request store.
        lda     #1               ; Prepare the pending flag value for the vertical-border IRQ.
        sta     PENDING          ; Save A as the framebuffer publication request.
        andcc   #$EF             ; Reenable IRQ so the interrupt handler can publish the queued frame.
        ifne    HIGHSCORE_TEST_PROFILE+COMPLETE_PROFILE
        ldx     #PRES_MAIN_SCREEN_MODES ; Point X at main screen modes.
        else
        ldx     #screen_modes    ; Point X at screen_modes.
        endc
        ldb     PRES_SCREEN      ; Read the selected map number into B.
        lda     b,x              ; Read the byte at X+B into A.
        sta     PRES_MODE        ; Save A as the foreground presentation mode.
load_done_normal
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_PHASE       ; Save A as the screen-local script phase.
        ldd     #PLAYER_BG       ; Use player bg in D.
        std     PLAYER_BG_PTR    ; Save D as the 16-bit player save-under pointer.
        clr     PLAYER_BG_VALID  ; Clear player save-under validity flag to zero.
load_timer_reset
        clr     PRES_TIMER       ; Clear 16-bit presentation clock to zero.
        clr     PRES_TIMER+1     ; Clear low byte of the 16-bit presentation clock to zero.
        clr     <PRES_IDLE_ORIGIN ; Clear 16-bit Attract idle origin to zero.
        clr     <PRES_IDLE_ORIGIN+1 ; Clear low byte of the 16-bit Attract idle origin to zero.
        ifne    HIGHSCORE_TEST_PROFILE
        clr     PRES_NAME_TIMER_PHASE ; Clear name countdown frame counter to zero.
        clr     PRES_NAME_TIMER_BOX ; Clear next name countdown box index to zero.
        endc
        lda     #1               ; Return the retain status for the newly loaded phase.
        rts                      ; Return A=1 after resetting the next mode's timer and phase state.

; === Subroutine ===
; Name: draw_cell
; Type: Subroutine
; Category: render
; Summary: Paint or skip a map cell and advance the destination by one tile.
; Deep dive: screen-flow-and-intermissions
; Arguments: B=map tile ID; PRES_DST=next tile in mapped BACK.
; Returns: PRES_DST advances four bytes.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: PRES_DST and the static tile ID in B.
; Writes: Tile pixels, PRES_DST and renderer scratch.
; Side effects: The tile renderer may select an asset page.
; Invariants: Four bytes represent eight horizontal pixels.
; Other entry points: None
; === End ===
draw_cell
        ldy     PRES_DST         ; Read the 16-bit drawing destination into Y.
        lbsr    draw_tile_id     ; Draw one static presentation tile or gameplay tile at the supplied destination.
        ldx     PRES_DST         ; Read the 16-bit drawing destination into X.
        leax    4,x              ; Advance X by 4 to the next position.
        stx     PRES_DST         ; Save X as the 16-bit drawing destination.
        rts                      ; Leave PRES_DST at the next tile cell.

; === Subroutine ===
; Name: draw_tile_id
; Type: Subroutine
; Category: render
; Summary: Draw one static presentation tile or gameplay tile at the supplied destination.
; Deep dive: screen-flow-and-intermissions
; Arguments: B=tile ID; Y=destination in mapped BACK.
; Returns: Tile pixels written; no register status.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Tile ID, generated lookup and tile art.
; Writes: Destination pixels and renderer mapping/scratch.
; Side effects: May map cold atlas or use gameplay tile data.
; Invariants: Caller supplies space for an 8-by-8 packed-pixel tile.
; Other entry points: None
; === End ===
draw_tile_id
        cmpb    #PRESENTATION_GAMEPLAY_TILE_BASE ; Compare B with gameplay tile base, leaving the result in the flags.
        blo     draw_cold_tile   ; If unsigned below the threshold, branch to draw_cold_tile.
        subb    #PRESENTATION_GAMEPLAY_TILE_BASE ; Subtract gameplay tile base from B.
        clra                     ; Clear A to zero.
        addd    #PRESENTATION_GAMEPLAY_LOOKUP_OFFSET ; Add gameplay lookup offset to D.
        ifne    COMPLETE_PROFILE
        bsr     cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        else
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        endc
        lda     ,x               ; Read the byte at X into A.
        ldb     #32              ; Use 32 in B.
        mul                      ; Scale A by 32; the unsigned product is in D.
        ldu     #PRESENTATION_GAMEPLAY_TILES ; Point U at gameplay tiles.
        leau    d,u              ; Advance U by D to the next position.
        tfr     y,x              ; Pass the value in Y onward in X.
        tfr     u,y              ; Pass the value in U onward in Y.
        jsr     BLIT_TILE        ; Copy the 8-by-8 packed tile from Y to X.
        rts                      ; Return to the calling phase.
draw_cold_tile
        tfr     b,a              ; Pass the value in B onward in A.
        ldb     #32              ; Use 32 in B.
        mul                      ; Scale A by 32; the unsigned product is in D.
        addd    #PRESENTATION_TILE_ATLAS_OFFSET ; Add tile atlas offset to D.
        ifne    COMPLETE_PROFILE
        bsr     cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        else
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        endc
        tfr     x,u              ; Pass the value in X onward in U.
        tfr     y,x              ; Pass the value in Y onward in X.
        tfr     u,y              ; Pass the value in U onward in Y.
        jsr     BLIT_TILE        ; Copy the 8-by-8 packed tile from Y to X.
        rts                      ; Return to the calling phase.

; Return X as a CPU pointer into the cold physical page selected by D.
; === Subroutine ===
; Name: draw_raw_tile
; Type: Subroutine
; Category: render
; Summary: Map an already resolved cold 32-byte tile and tail-call the ordinary blitter.
; Deep dive: screen-flow-and-intermissions
; Arguments: D=cold byte offset; Y=destination in mapped BACK.
; Returns: Tile pixels written; return goes directly to the caller.
; Clobbers: A, B, X, Y, U, CC via blitter.
; Reads: Cold tile bytes through the PAR5 window.
; Writes: Destination tile and PAR5.
; Side effects: Leaves the cold asset selected for the blitter.
; Invariants: The authored tile fits within its cold page.
; Other entry points: None
; === End ===
draw_raw_tile
        bsr     cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        exg     x,y              ; Exchange X and Y for the next register or owner handoff.
        jmp     BLIT_TILE        ; Copy the 8-by-8 packed tile from Y to X.

; The high three bits of the 16-bit bundle offset choose one of eight 8 KiB pages. Keep its
; low 13 bits and move the resulting pointer into the $A000 window controlled by PAR5.
;
; === Subroutine ===
; Name: cold_ptr
; Type: Subroutine
; Category: copy
; Summary: Translate a bundle byte offset to its GIME page and $A000-window address.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: D=16-bit offset from the first cold page.
; Returns: X=CPU pointer; D=X; PAR5 selects that page.
; Clobbers: A, B, X, CC.
; Reads: D and the generated first cold page constant.
; Writes: PAR5.
; Side effects: The mapped window is replaced until the next PAR5 write.
; Invariants: The low 13 offset bits index an 8 KiB page.
; Other entry points: None
; === End ===
cold_ptr
        tfr     d,x              ; Keep the full bundle offset in X while extracting the GIME page number.
        tfr     a,b              ; Use a copy of the high offset byte to extract bits 15 through 13.
        rolb                     ; Rotate another high offset bit toward the low three-bit page field.
        rolb                     ; Rotate another high offset bit toward the low three-bit page field.
        rolb                     ; Rotate another high offset bit toward the low three-bit page field.
        rolb                     ; Rotate another high offset bit toward the low three-bit page field.
        andb    #7               ; Keep only the three-bit page index in B.
        addb    #PRESENTATION_COLD_PAGE ; Add cold page to B.
        stb     PAR5             ; Map the physical page in B into the GIME $A000-$BFFF window.
        tfr     x,d              ; Pass the value in X onward in D.
        anda    #$1F             ; Keep the high five bits of the 13-bit offset within the page.
        adda    #$A0             ; Place the page-relative offset in the CPU $A000 window.
        tfr     d,x              ; Keep the full bundle offset in X while extracting the GIME page number.
        rts                      ; Return the mapped pointer or byte with its cold page still selected.

; === Subroutine ===
; Name: cold_read_byte
; Type: Subroutine
; Category: copy
; Summary: Read the next mapped stream byte and advance its logical cursor.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: PRES_IN=offset of the next cold byte.
; Returns: A=byte; X points to that byte in the selected page.
; Clobbers: A, B, X, CC.
; Reads: PRES_IN and the cold bundle.
; Writes: PRES_IN and PAR5.
; Side effects: Leaves the byte's page mapped; the next read can select a different page.
; Invariants: Cursor progression is in bundle offsets so it crosses page boundaries.
; Other entry points: None
; === End ===
cold_read_byte
        ldd     PRES_IN          ; Read the 16-bit cold stream cursor into D.
        addd    #1               ; Add 1 to D.
        std     PRES_IN          ; Save D as the 16-bit cold stream cursor.
        subd    #1               ; Subtract 1 from D.
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        lda     ,x               ; Read the byte at X into A.
        rts                      ; Return the mapped pointer or byte with its cold page still selected.

; === Subroutine ===
; Name: map_back
; Type: Subroutine
; Category: copy
; Summary: Map the four framebuffer pages for the current hidden owner.
; Deep dive: framebuffer-publication
; Arguments: BACK_ID=0 for A or 1 for B.
; Returns: PAR1 through PAR4 map BACK; PAR5=$3A.
; Clobbers: A and CC.
; Reads: BACK_ID.
; Writes: PAR1, PAR2, PAR3, PAR4 and PAR5.
; Side effects: Changes CPU access windows while scanout still uses the published FRONT.
; Invariants: Owner A begins at physical page $30 and owner B at $2C.
; Other entry points: None
; === End ===
map_back
        lda     BACK_ID          ; Read the hidden framebuffer owner ID into A.
        bne     map_b            ; While nonzero or unequal, branch to map_b.
        lda     #$30             ; Choose physical pages $30 through $33 for hidden owner A.
        bra     map_store        ; Write the first page register and its three successors.
map_b
        lda     #$2C             ; Choose physical pages $2C through $2F for hidden owner B.
map_store
        sta     PAR1             ; Map the physical page in A into the GIME $2000-$3FFF window.
        inca                     ; Advance A by one.
        sta     PAR2             ; Map the physical page in A into the GIME $4000-$5FFF window.
        inca                     ; Advance A by one.
        sta     PAR3             ; Map the physical page in A into the GIME $6000-$7FFF window.
        inca                     ; Advance A by one.
        sta     PAR4             ; Map the physical page in A into the GIME $8000-$9FFF window.
        lda     #$3A             ; Leave the presentation work page above the four framebuffer windows.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with the hidden framebuffer mapped into PAR1 through PAR4.

; === Subroutine ===
; Name: hold
; Type: Subroutine
; Category: presentation
; Summary: Return the retain status shared by presentation handlers.
; Deep dive: screen-flow-and-intermissions
; Arguments: None.
; Returns: A=1.
; Clobbers: A and CC.
; Reads: None.
; Writes: None.
; Side effects: None.
; Invariants: Only the retain status is returned.
; Other entry points: None
; === End ===
hold
        lda     #1               ; Set the foreground retain status.
        rts                      ; Return A=1 to retain this foreground interval.

; === Subroutine ===
; Name: timer
; Type: Subroutine
; Category: presentation
; Summary: Advance the modulo-65536 interval clock by one tick.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_TIMER=elapsed tick count.
; Returns: D=incremented clock.
; Clobbers: A, B and CC.
; Reads: PRES_TIMER.
; Writes: PRES_TIMER.
; Side effects: None.
; Invariants: May wrap; handlers reset it on screen entry.
; Other entry points: None
; === End ===
timer
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        addd    #1               ; Add 1 to D.
        std     PRES_TIMER       ; Save D as the 16-bit presentation clock.
        rts                      ; Return the updated word tick in D.

; Wait for final publication of the held map, then use the elapsed clock to choose the next
; screen.
;
; === Subroutine ===
; Name: attract_tick
; Type: Subroutine
; Category: presentation
; Summary: Run Attract menu replay, timed animation and the automatic screen transition.
; Deep dive: screen-flow-and-intermissions
; Arguments: Attract mode active; hold and input state initialized.
; Returns: A=1 or the delegated menu handler status.
; Clobbers: A, B, X, Y, U, CC via phase helpers.
; Reads: PRES_TIMER, idle origin, PENDING, hold and menu state.
; Writes: Attract clock, overlay or menu state and next map selection.
; Side effects: Menu repaint can consume the interval before actor or ranking refresh.
; Invariants: The final held surface must publish before ordinary Attract work proceeds.
; Other entry points: None
; === End ===
attract_tick
        lda     PRES_HOLD_STATE  ; Read the held-publication phase into A.
        cmpa    #PRES_HOLD_FINAL ; Compare A with hold final, leaving the result in the flags.
        bne     attract_tick_prepare ; If different from hold final, branch to attract_tick_prepare.
        tst     PENDING          ; Test the framebuffer publication request for zero or a set sign bit.
        bne     hold             ; While framebuffer publication request is nonzero, retain the foreground interval.
        clr     PRES_HOLD_STATE  ; Clear held-publication phase to zero.
attract_tick_prepare
attract_tick_ready
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    #PRESENTATION_ROTATION_TICKS ; Compare D with rotation ticks, leaving the result in the flags.
        bhs     attract_next     ; If unsigned at or above the threshold, begin the next automatic-rotation screen.
        ifne    ATTRACT_OVERLAY_ENABLED
        jsr     PRESENTATION_ATTRACT_OVERLAY ; Render the next actor presentation update on BACK.
        endc
        bra     hold             ; Retain the interval through the common status return.
attract_next
        ifne    BUG011_DEVELOPMENT_PROFILE
        ifne    HIGHSCORE_TEST_PROFILE
        clr     PRES_CONTEXT     ; Clear Level Start or presentation context to zero.
        endc
        lda     #PRESENTATION_MAP_INSTRUCTIONS ; Use map instructions in A.
        ifne    HIGHSCORE_TEST_PROFILE
        lbsr    install_aux_runtime ; Use the profile-selected installer for the low-RAM auxiliary slot.
        endc
        else
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        endc
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Retain the interval for the newly selected screen.
        ifne    BUG011_DEVELOPMENT_PROFILE

; === Subroutine ===
; Name: instructions_tick
; Type: Subroutine
; Category: presentation
; Summary: Advance the development instruction choreography once its held map has published.
; Deep dive: screen-flow-and-intermissions
; Arguments: Development Instructions mode with its low-RAM runtime installed.
; Returns: A=1; completion starts a Level Start load.
; Clobbers: A, B, X, Y, U, CC via runtime.
; Reads: PRES_TIMER, PENDING and hold state.
; Writes: Clock, hold state, instruction runtime state and next map.
; Side effects: Calls the phase-exclusive $0300 overlay.
; Invariants: The installed $0300 image must be the Instructions owner.
; Other entry points: None
; === End ===
instructions_tick
        lda     PRES_HOLD_STATE  ; Read the held-publication phase into A.
        cmpa    #PRES_HOLD_FINAL ; Compare A with hold final, leaving the result in the flags.
        bne     instructions_tick_ready ; If different from hold final, branch to instructions_tick_ready.
        tst     PENDING          ; Test the framebuffer publication request for zero or a set sign bit.
        bne     hold             ; While framebuffer publication request is nonzero, retain the foreground interval.
        clr     PRES_HOLD_STATE  ; Clear held-publication phase to zero.
instructions_tick_ready
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        jsr     INSTRUCTION_RUNTIME_TICK ; Run the installed $0300 instruction overlay.
instructions_runtime_return
        tsta                     ; Test A without changing it.
        beq     hold             ; When equal or zero, retain the foreground interval.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use map level start in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Retain presentation while Level Start loads.
        endc

; === Subroutine ===
; Name: presentation_ui_tick
; Type: Subroutine
; Category: presentation
; Summary: Dispatch interactive menu or ranking work according to the active screen.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_SCREEN identifies an interactive presentation map.
; Returns: Status from the selected updater.
; Clobbers: A, B, X, Y, U, CC via selected updater.
; Reads: PRES_SCREEN and overlay state.
; Writes: Menu or ranking state and any changed BACK pixels.
; Side effects: May tail-call the banked menu updater or $0300 owner.
; Invariants: The active screen determines which overlay owns the interval.
; Other entry points: None
; === End ===
presentation_ui_tick
        bra     hold             ; Retain the interval through the common status return.

; Count the Level Start dwell before choosing a live release or the configured demo/Attract
; route.
;
; === Subroutine ===
; Name: level_tick
; Type: Subroutine
; Category: presentation
; Summary: Hold the Level Start screen, then release to a live turn, next stage or demo.
; Deep dive: screen-flow-and-intermissions
; Arguments: Level Start map active, with its caller-supplied context.
; Returns: A=1 during the hold, A=0 on a gameplay or demo release.
; Clobbers: A, B, X, Y, U, CC via phase helpers.
; Reads: PRES_CONTEXT, elapsed ticks, PENDING and ACTIVE.
; Writes: Mode, context, player entry state and demo route state.
; Side effects: May install the demo image or restart Attract depending on profile.
; Invariants: A continued stage uses the preexisting stage setup; other releases respect pending framebuffer work.
; Other entry points: None
; === End ===
level_tick
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        cmpd    #180             ; Compare D with 180, leaving the result in the flags.
        blo     hold             ; If unsigned below the threshold, retain the foreground interval.
        ifne    COMPLETE_PROFILE
        lda     <PRES_CONTEXT    ; Read the Level Start or presentation context into A.
        beq     level_tick_demo_check ; When equal or zero, branch to level_tick_demo_check.
        cmpa    #PRES_CONTEXT_NEXT_STAGE ; Compare A with context next stage, leaving the result in the flags.
        bne     live_begin       ; If different from context next stage, return ownership to a live gameplay turn.
        clr     PRES_CONTEXT     ; Clear Level Start or presentation context to zero.
        clr     PRES_MODE        ; Clear foreground presentation mode to zero.
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.
level_tick_demo_check
        endc
        tst     PENDING          ; Test the framebuffer publication request for zero or a set sign bit.
        ifne    COMPLETE_PROFILE
        lbne    hold             ; While framebuffer publication request is nonzero, retain the foreground interval.
        else
        bne     hold             ; While nonzero or unequal, retain the foreground interval.
        endc
        tst     ACTIVE           ; Test the foreground framebuffer work flag for zero or a set sign bit.
        ifne    COMPLETE_PROFILE
        lbne    hold             ; While foreground framebuffer work flag is nonzero, retain the foreground interval.
        else
        bne     hold             ; While nonzero or unequal, retain the foreground interval.
        endc
        tst     <PRES_CONTEXT    ; Test the Level Start or presentation context for zero or a set sign bit.
        bne     live_begin       ; While Level Start or presentation context is nonzero, return ownership to a live gameplay turn.
        ifne    COMPLETE_PROFILE
        bsr     init_gameplay    ; Prepare gameplay assets and mapping for Level Start when the context requires it.
        clr     PRES_TIMER       ; Clear 16-bit presentation clock to zero.
        clr     PRES_TIMER+1     ; Clear low byte of the 16-bit presentation clock to zero.
        clr     PRES_DEMO_ROUTE ; CoCo walk starts after automatic maze entry
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_DEMO_LAST_X ; Save A as the last demo cell column.
        sta     PRES_DEMO_LAST_Y ; Save A as the last demo cell row.
        sta     PRES_DEMO_DIR    ; Save A as the scripted demo direction.
        lbsr    install_demo_runtime ; Install the staged demo owner in the low-RAM slot.
        lda     #MODE_DEMO       ; Use mode demo in A.
        sta     PRES_MODE        ; Save A as the foreground presentation mode.
        clra                     ; Clear A to zero.
        rts                      ; Release the initialized demo to gameplay.
        else
        ifne    BUG011_DEVELOPMENT_PROFILE
        lda     #PRESENTATION_MAP_ATTRACT ; Use map attract in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Release the initialized demo to gameplay.
        else
        lbsr    init_gameplay    ; Prepare gameplay assets and mapping for Level Start when the context requires it.
        clr     PRES_TIMER       ; Clear 16-bit presentation clock to zero.
        clr     PRES_TIMER+1     ; Clear low byte of the 16-bit presentation clock to zero.
        clr     PRES_DEMO_ROUTE ; CoCo walk starts after automatic maze entry
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_DEMO_LAST_X ; Save A as the last demo cell column.
        sta     PRES_DEMO_LAST_Y ; Save A as the last demo cell row.
        sta     PRES_DEMO_DIR    ; Save A as the scripted demo direction.
        lda     #MODE_DEMO       ; Use mode demo in A.
        sta     PRES_MODE        ; Save A as the foreground presentation mode.
        clra                     ; Clear A to zero.
        rts                      ; Release the initialized demo to gameplay.
        endc
        endc
live_begin
        bsr     init_gameplay    ; Prepare gameplay assets and mapping for Level Start when the context requires it.
        lda     #ENTRY_WAIT_STAGE ; Use entry wait stage in A.
        sta     INITIAL_ENTRY_STATE ; Save A as the automatic maze-entry state.
        clr     PRES_MODE        ; Clear foreground presentation mode to zero.
        clra                     ; Clear A to zero.
        rts                      ; Return A=0 to the interval caller.

; === Subroutine ===
; Name: init_gameplay
; Type: Subroutine
; Category: presentation
; Summary: Initialize gameplay, prepare maze actors and request a full stage redraw.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current BACK identity and generated resident initializer entry points.
; Returns: Gameplay initialization complete; no register status.
; Clobbers: A, B, X, Y, U, CC via resident helpers.
; Reads: BACK_ID, resident initializer entry points and stage data.
; Writes: Gameplay state, framebuffer ledgers, FB_INIT_STATE and render flags.
; Side effects: Runs gameplay reentry, installs audio and initializes maze, gates, entities, player and enemy.
; Invariants: Ordinary gameplay will replace both presentation surfaces with the requested stage redraw.
; Other entry points: None
; === End ===
init_gameplay
        bsr     gameplay_reentry ; Return the CPU windows and render state to gameplay ownership.
        jsr     PRES_MAIN_INIT   ; Reset the resident gameplay state.
        jsr     PRES_MAIN_MAZE   ; Initialize the maze state for the next run.
        jsr     PRES_MAIN_GATES  ; Initialize gate state for the maze.
        jsr     PRES_MAIN_ENTITIES ; Initialize consumable and fixed maze entities.
        jsr     PRES_MAIN_PLAYER ; Set up the player for maze entry.
        jsr     PRES_MAIN_ENEMY  ; Initialize enemy state for the stage.
        inc     FB_INIT_STATE   ; shared initialization clears this ownership flag
        lda     #RF_STAGE       ; replace the presentation map on both A/B owners
        sta     $007F            ; Save A as the $007F.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: gameplay_reentry
; Type: Subroutine
; Category: presentation
; Summary: Return the CPU windows and render state to gameplay ownership.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current BACK_ID and suitable resident gameplay state.
; Returns: Gameplay mapping ready; no register status.
; Clobbers: A, B, X, Y, U, CC via the resident alias; legacy path uses A, B, X and CC.
; Reads: BACK_ID and framebuffer metadata layout.
; Writes: PAR1 through PAR5 and renderer state.
; Side effects: Maps BACK, clears both render ledgers, then enters the audio installer through its mapped page.
; Invariants: Framebuffer mapping targets the hidden owner throughout the handoff.
; Other entry points: None
; === End ===
gameplay_reentry
        lda     #$34            ; shared initializers write game-state through PAR5
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     BACK_ID         ; owner 0 -> $30; owner 1 -> $2C
        nega                     ; Negate A to form the descending index.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        adda    #$30             ; Add $30 to A.
        ldx     #PAR1            ; Point X at par1.
        ldb     #4               ; Use 4 in B.

; The page calculation uses the hidden owner ID to select $30 or $2C. The four adjacent
; register writes map the complete framebuffer; the metadata clear forces both owners to
; rebuild their gameplay render state.
gameplay_reentry_map_page
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        inca                     ; Advance A by one.
        decb                     ; Count down B; Z marks zero.
        bne     gameplay_reentry_map_page ; While nonzero or unequal, branch to gameplay_reentry_map_page.
        ldx     #FB_META_A      ; invalidate both 256-byte A/B ledgers
        clra                     ; Clear A to zero.
        clrb                     ; Clear B to zero.
gameplay_reentry_clear
        std     ,x++             ; Write D to the word at X and advance X by 2.
        cmpx    #FB_META_END     ; Compare X with fb meta end, leaving the result in the flags.
        blo     gameplay_reentry_clear ; If unsigned below the threshold, branch to gameplay_reentry_clear.
        lda     #AUDIO_RUNTIME_PAGE ; Use audio runtime page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     AUDIO_INSTALL_EXEC ; Install the selected audio runtime through its banked entry.
        rts                      ; Return to the calling phase.

        ifne    HIGHSCORE_TEST_PROFILE

; === Subroutine ===
; Name: demo_tick
; Type: Subroutine
; Category: presentation
; Summary: Keep or release a demo interval and route completed runs to the ranking screen where enabled.
; Deep dive: screen-flow-and-intermissions
; Arguments: Demo phase selected; gameplay and demo overlay state supplied by profile.
; Returns: A=0 releases, A=1 retains; ranking-test stub retains.
; Clobbers: A, B, X, Y, U, CC via forwarded work.
; Reads: Death, stage-clear and profile-specific demo timing state.
; Writes: Demo clock, next presentation context and optional overlay installation.
; Side effects: Adaptive builds leave active demo/death work to their scheduler.
; Invariants: A full completed death ends the ordinary demo before respawn.
; Other entry points: None
; === End ===
demo_tick
        lbra    hold             ; Retain the interval through the common status return.

; === Subroutine ===
; Name: gameover_tick
; Type: Subroutine
; Category: presentation
; Summary: Hold the Game Over phase, then start name entry in the legacy route.
; Deep dive: screen-flow-and-intermissions
; Arguments: Game Over mode selected.
; Returns: A=1.
; Clobbers: A, B, X, Y, U, CC via screen loader.
; Reads: PRES_TIMER in legacy; ranking-test stub ignores it.
; Writes: Legacy clock and eventual map selection.
; Side effects: Legacy starts Enter High Score after the dwell.
; Invariants: Ranking-test stub remains in its current phase.
; Other entry points: None
; === End ===
gameover_tick
        lbra    hold             ; Retain the interval through the common status return.

; === Subroutine ===
; Name: name_tick
; Type: Subroutine
; Category: presentation
; Summary: Drive name entry and commit or leave its screen according to the selected profile.
; Deep dive: screen-flow-and-intermissions
; Arguments: Name-entry phase active.
; Returns: A=1 retains presentation control.
; Clobbers: A, B, X, Y, U, CC via phase helpers.
; Reads: Name timer and owner status in ranking test; start event in legacy.
; Writes: Name timer, ranking record or next screen state as applicable.
; Side effects: Ranking test can commit on timeout or owner completion.
; Invariants: Legacy path waits for a fresh start event.
; Other entry points: None
; === End ===
name_tick
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        inc     PRES_NAME_TIMER_PHASE ; Advance name countdown frame counter by one.
        lda     PRES_NAME_TIMER_PHASE ; Read the name countdown frame counter into A.
        cmpa    #PRESENTATION_NAME_ENTRY_TIMER_FRAMES ; Compare A with name entry timer frames, leaving the result in the flags.
        blo     name_input       ; If unsigned below the threshold, branch to name_input.
        clr     PRES_NAME_TIMER_PHASE ; Clear name countdown frame counter to zero.
        lda     PRES_NAME_TIMER_BOX ; Read the next name countdown box index into A.
        lbsr    name_timer_draw  ; Repaint timer boxes from the last affected box backward to box zero.
        inc     PRES_NAME_TIMER_BOX ; Advance next name countdown box index by one.
        lda     PRES_NAME_TIMER_BOX ; Read the next name countdown box index into A.
        cmpa    #PRESENTATION_NAME_ENTRY_TIMER_COUNT ; Compare A with name entry timer count, leaving the result in the flags.
        bhs     name_timeout     ; If unsigned at or above the threshold, branch to name_timeout.
name_input
        jsr     DEMO_RUNTIME_TICK ; Enter the active $0300 auxiliary owner.
        tsta                     ; Test A without changing it.
        beq     name_hold        ; When equal or zero, branch to name_hold.
name_timeout
        lbsr    module_commit_name ; Shift the ranking tail by one record and write the candidate score and name.
        clr     PRES_HOLD_STATE  ; Clear held-publication phase to zero.
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        clr     PENDING          ; Clear framebuffer publication request to zero.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Keep presentation in control for the ranking redraw.
name_hold
        lbra    hold             ; Retain the interval through the common status return.

; === Subroutine ===
; Name: name_timer_draw
; Type: Subroutine
; Category: render
; Summary: Repaint timer boxes from the last affected box backward to box zero.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=last box index in generated timer directory.
; Returns: Timer box pixels drawn; PAR5=$34.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: Timer-table records and selected BACK.
; Writes: Timer boxes, PRES_TMP_H and PAR5.
; Side effects: Prepares BACK before painting.
; Invariants: Record count and box index must match the generated directory.
; Other entry points: None
; === End ===
name_timer_draw
        sta     PRES_TMP_H       ; Save A as the temporary byte or score byte count.
        lda     FB_BACK_ID       ; Read the hidden framebuffer owner ID into A.
        jsr     PRES_MAIN_FB_PREPARE ; Acquire and map BACK for this render pass.
name_timer_next
        lda     PRES_TMP_H       ; Read the temporary byte or score byte count into A.
        ldb     #PRESENTATION_NAME_ENTRY_TIMER_RECORD_BYTES ; Use name entry timer record bytes in B.
        mul                      ; Scale A by name entry timer record bytes; the unsigned product is in D.
        addd    #PRESENTATION_NAME_ENTRY_TIMER_TABLE ; Add name entry timer table to D.
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        ldd     ,x               ; Read the word at X into D.
        tfr     d,y              ; Pass the value in D onward in Y.
        ldb     3,x              ; Read the byte at X+3 into B.
        lbsr    draw_tile_id     ; Draw one static presentation tile or gameplay tile at the supplied destination.
        dec     PRES_TMP_H       ; Count down temporary byte or score byte count; Z marks zero.
        bpl     name_timer_next  ; If the value is nonnegative, branch to name_timer_next.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return with PAR5 restored to the game-state page.
        else
        ifne    COMPLETE_PROFILE

; === Subroutine ===
; Name: demo_tick
; Type: Subroutine
; Category: presentation
; Summary: Keep or release a demo interval and route completed runs to the ranking screen where enabled.
; Deep dive: screen-flow-and-intermissions
; Arguments: Demo phase selected; gameplay and demo overlay state supplied by profile.
; Returns: A=0 releases, A=1 retains; ranking-test stub retains.
; Clobbers: A, B, X, Y, U, CC via forwarded work.
; Reads: Death, stage-clear and profile-specific demo timing state.
; Writes: Demo clock, next presentation context and optional overlay installation.
; Side effects: Adaptive builds leave active demo/death work to their scheduler.
; Invariants: A full completed death ends the ordinary demo before respawn.
; Other entry points: None
; === End ===
demo_tick
        lda     DEATH            ; Read the gameplay death state into A.
        beq     demo_run         ; When equal or zero, branch to demo_run.
        cmpa    #3               ; Compare A with 3, leaving the result in the flags.
        bne     demo_death_tick  ; If different from 3, branch to demo_death_tick.
        tst     DEATH_T          ; Test the death phase countdown for zero or a set sign bit.
        beq     demo_death_done  ; When death phase countdown is zero, branch to demo_death_done.
demo_death_tick
        ifne ADAPTIVE_RENDERING
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.
        else
        jsr PRES_MAIN_DEATH      ; Advance the resident death sequence.
        jsr PRES_MAIN_RENDER     ; Request the resident gameplay render pass.
        lbra hold                ; Retain the interval through the common status return.
        endc
demo_death_done
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Retain the interval to load the ranking screen.
demo_run
        ifeq ADAPTIVE_RENDERING
        lbsr timer               ; Advance the modulo-65536 interval clock by one tick.
        jsr DEMO_RUNTIME_TICK    ; Enter the active $0300 auxiliary owner.
        endc
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    #3600            ; Compare D with 3600, leaving the result in the flags.
        blo     demo_return      ; If unsigned below the threshold, branch to demo_return.
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
demo_return
        clra                     ; Clear A to zero.
        rts                      ; Return A=0 to the interval caller.
        else
        ifeq    BUG011_DEVELOPMENT_PROFILE

; === Subroutine ===
; Name: demo_tick
; Type: Subroutine
; Category: presentation
; Summary: Keep or release a demo interval and route completed runs to the ranking screen where enabled.
; Deep dive: screen-flow-and-intermissions
; Arguments: Demo phase selected; gameplay and demo overlay state supplied by profile.
; Returns: A=0 releases, A=1 retains; ranking-test stub retains.
; Clobbers: A, B, X, Y, U, CC via forwarded work.
; Reads: Death, stage-clear and profile-specific demo timing state.
; Writes: Demo clock, next presentation context and optional overlay installation.
; Side effects: Adaptive builds leave active demo/death work to their scheduler.
; Invariants: A full completed death ends the ordinary demo before respawn.
; Other entry points: None
; === End ===
demo_tick
        lda     DEATH            ; Read the gameplay death state into A.
        beq     demo_run         ; When equal or zero, branch to demo_run.
        cmpa    #3               ; Compare A with 3, leaving the result in the flags.
        bne     demo_death_tick  ; If different from 3, branch to demo_death_tick.
        tst     DEATH_T          ; Test the death phase countdown for zero or a set sign bit.
        beq     demo_death_done ; first complete death ends the demo before respawn
demo_death_tick
        ifne ADAPTIVE_RENDERING
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.
        else
        jsr PRES_MAIN_DEATH      ; Advance the resident death sequence.
        jsr PRES_MAIN_RENDER     ; Request the resident gameplay render pass.
        lbra hold                ; Retain the interval through the common status return.
        endc
demo_death_done
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Retain the interval to load the ranking screen.
demo_run
        ifeq ADAPTIVE_RENDERING
        lbsr timer               ; Advance the modulo-65536 interval clock by one tick.
        jsr DEMO_RUNTIME_TICK    ; Enter the active $0300 auxiliary owner.
        endc
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    #3600            ; Compare D with 3600, leaving the result in the flags.
        blo     demo_return      ; If unsigned below the threshold, branch to demo_return.
        lda     #PRESENTATION_MAP_HIGH_SCORE ; Use map high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
demo_return
        clra                     ; Clear A to zero.
        rts                      ; Return A=0 to the interval caller.

; === Subroutine ===
; Name: gameover_tick
; Type: Subroutine
; Category: presentation
; Summary: Hold the Game Over phase, then start name entry in the legacy route.
; Deep dive: screen-flow-and-intermissions
; Arguments: Game Over mode selected.
; Returns: A=1.
; Clobbers: A, B, X, Y, U, CC via screen loader.
; Reads: PRES_TIMER in legacy; ranking-test stub ignores it.
; Writes: Legacy clock and eventual map selection.
; Side effects: Legacy starts Enter High Score after the dwell.
; Invariants: Ranking-test stub remains in its current phase.
; Other entry points: None
; === End ===
gameover_tick
        lbsr    timer            ; Advance the modulo-65536 interval clock by one tick.
        cmpd    #180             ; Compare D with 180, leaving the result in the flags.
        lblo    hold             ; If unsigned below the threshold, retain the foreground interval.
        lda     #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Use map enter high score in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_tick
; Type: Subroutine
; Category: presentation
; Summary: Drive name entry and commit or leave its screen according to the selected profile.
; Deep dive: screen-flow-and-intermissions
; Arguments: Name-entry phase active.
; Returns: A=1 retains presentation control.
; Clobbers: A, B, X, Y, U, CC via phase helpers.
; Reads: Name timer and owner status in ranking test; start event in legacy.
; Writes: Name timer, ranking record or next screen state as applicable.
; Side effects: Ranking test can commit on timeout or owner completion.
; Invariants: Legacy path waits for a fresh start event.
; Other entry points: None
; === End ===
name_tick
        lda     PRES_EVENT       ; Read the fresh presentation input edges into A.
        bita    #1               ; Test mask 1 against A without changing the register.
        lbeq    hold             ; When 1 is zero, retain the foreground interval.
        lda     #PRESENTATION_MAP_ATTRACT ; Use map attract in A.
        lbsr    start_screen     ; Select a map, reset its run decoder, and map the destination BACK.
        lda     #1               ; Use 1 in A for the next flag, count or status.
        rts                      ; Return to the calling phase.
        endc
        endc
        endc
        ifne    0

; The following local ranking/editor implementation is retained under an always-false
; conditional. The active ranking overlay has its own owner and entry points.
;
; === Subroutine ===
; Name: init_high_scores
; Type: Subroutine
; Category: copy
; Summary: Zero the retained 90-byte ranking workspace in the disabled local implementation.
; Deep dive: screen-flow-and-intermissions
; Arguments: Game-state page $34 is available.
; Returns: Ranking records cleared.
; Clobbers: A, X, U, CC.
; Reads: None.
; Writes: Ninety ranking bytes and PAR5.
; Side effects: Maps ranking RAM.
; Invariants: This local ranking implementation is assembled out.
; Other entry points: None
; === End ===
init_high_scores
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldu     #90              ; Point U at 90.
        clra                     ; Clear A to zero.
init_high_scores_loop
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        leau    -1,u             ; Back up U by 1 to the next position.
        bne     init_high_scores_loop ; While -1,u is nonzero, branch to init_high_scores_loop.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: prepare_name_entry
; Type: Subroutine
; Category: presentation
; Summary: Capture the score and reset name-grid navigation in the disabled local implementation.
; Deep dive: screen-flow-and-intermissions
; Arguments: SCORE supplies three packed decimal bytes.
; Returns: Name cursor and repeat state reset.
; Clobbers: A, B, X, U, CC.
; Reads: SCORE.
; Writes: PRES_SCORE_H/M/L and name navigation state.
; Side effects: None.
; Invariants: Initial node is row 8, column 2.
; Other entry points: None
; === End ===
prepare_name_entry
        ldx     #SCORE           ; Point X at score.
        ldu     #PRES_SCORE_H    ; Point U at score h.
        ldb     #3               ; Use 3 in B.
prepare_name_score
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        sta     ,u+              ; Write A to the byte at U and advance U by 1.
        decb                     ; Count down B; Z marks zero.
        bne     prepare_name_score ; While nonzero or unequal, branch to prepare_name_score.
        clr     PRES_NAME_LEN    ; Clear pending name length to zero.
        lda     #8               ; Use 8 in A.
        sta     PRES_NAME_ROW    ; Save A as the name grid row.
        lda     #2               ; Use 2 in A.
        sta     PRES_NAME_COL    ; Save A as the name grid column.
        lda     #DIR_NONE        ; Use dir none in A.
        sta     PRES_NAME_LAST_DIR ; Save A as the previous name-grid direction.
        clr     PRES_NAME_REPEAT ; Clear name-grid repeat countdown to zero.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: qualify_score
; Type: Subroutine
; Category: presentation
; Summary: Scan the disabled local ranking records for the first smaller score.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_SCORE_H/M/L contain a candidate score.
; Returns: PRES_INSERT=record index or $FF.
; Clobbers: A, B, X, CC.
; Reads: Candidate score and ranking records.
; Writes: PRES_INSERT and PAR5.
; Side effects: Maps ranking RAM.
; Invariants: Equal scores keep their existing order.
; Other entry points: None
; === End ===
qualify_score
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_INSERT      ; Save A as the candidate ranking slot.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        clrb                     ; Clear B to zero.
qualify_next
        lda     PRES_SCORE_H     ; Read the most significant packed score byte into A.
        cmpa    ,x               ; Compare A with byte at X, leaving the result in the flags.
        bhi     qualify_found    ; If unsigned above the threshold, branch to qualify_found.
        blo     qualify_advance  ; If unsigned below the threshold, branch to qualify_advance.
        lda     PRES_SCORE_M     ; Read the middle packed score byte into A.
        cmpa    1,x              ; Compare A with byte at X+1, leaving the result in the flags.
        bhi     qualify_found    ; If unsigned above the threshold, branch to qualify_found.
        blo     qualify_advance  ; If unsigned below the threshold, branch to qualify_advance.
        lda     PRES_SCORE_L     ; Read the least significant packed score byte into A.
        cmpa    2,x              ; Compare A with byte at X+2, leaving the result in the flags.
        bhi     qualify_found    ; If unsigned above the threshold, branch to qualify_found.
qualify_advance
        leax    10,x             ; Advance X by 10 to the next position.
        incb                     ; Advance B by one.
        cmpb    #PRESENTATION_HIGHSCORE_COUNT ; Compare B with highscore count, leaving the result in the flags.
        blo     qualify_next     ; If unsigned below the threshold, branch to qualify_next.
        rts                      ; Return to the calling phase.
qualify_found
        stb     PRES_INSERT      ; Save B as the candidate ranking slot.
        rts                      ; Return with the qualifying ranking position recorded.

; === Subroutine ===
; Name: name_input_tick
; Type: Subroutine
; Category: input
; Summary: Update the disabled local name editor from direction and repeat state.
; Deep dive: screen-flow-and-intermissions
; Arguments: Resident directional input and initialized cursor state.
; Returns: A=1 on END, otherwise 0.
; Clobbers: A, B, X, Y, U, CC via movement and drawing.
; Reads: JOY_DIR, last direction and repeat timer.
; Writes: Navigation, name and redraw state.
; Side effects: Can call name_move for a fresh or repeated direction.
; Invariants: Neutral input produces no edit.
; Other entry points: None
; === End ===
name_input_tick
        jsr     PRES_MAIN_READ_JOY ; Sample the configured gameplay direction input.
        lda     JOY_DIR          ; Read the current directional input into A.
        cmpa    #DIR_NONE        ; Compare A with dir none, leaving the result in the flags.
        beq     name_input_none  ; If equal to dir none, branch to name_input_none.
        cmpa    PRES_NAME_LAST_DIR ; Compare A with previous name-grid direction, leaving the result in the flags.
        bne     name_input_move  ; If different from previous name-grid direction, branch to name_input_move.
        dec     PRES_NAME_REPEAT ; Count down name-grid repeat countdown; Z marks zero.
        bne     name_input_none  ; While name-grid repeat countdown is nonzero, branch to name_input_none.
name_input_move
        sta     PRES_NAME_LAST_DIR ; Save A as the previous name-grid direction.
        lda     #6               ; Use 6 in A.
        sta     PRES_NAME_REPEAT ; Save A as the name-grid repeat countdown.
        lbsr    name_move        ; Move the disabled local name cursor and apply the selected node action.
        tsta                     ; Test A without changing it.
        rts                      ; Return to the calling phase.
name_input_none
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_move
; Type: Subroutine
; Category: presentation
; Summary: Move the disabled local name cursor and apply the selected node action.
; Deep dive: screen-flow-and-intermissions
; Arguments: JOY_DIR and current name row/column valid.
; Returns: A=1 for END, otherwise 0.
; Clobbers: A, B, X, Y, U, CC via draw helpers.
; Reads: Direction, node table and pending name length.
; Writes: Cursor, pending glyphs and BACK redraw state.
; Side effects: CL deletes the last glyph; a legal glyph appends if room remains.
; Invariants: The grid is bounded to nine rows and five columns.
; Other entry points: None
; === End ===
name_move
        lda     JOY_DIR          ; Read the current directional input into A.
        cmpa    #DIR_N           ; Compare A with dir n, leaving the result in the flags.
        bne     name_move_south  ; If different from dir n, branch to name_move_south.
        tst     PRES_NAME_ROW    ; Test the name grid row for zero or a set sign bit.
        beq     name_moved       ; When name grid row is zero, branch to name_moved.
        dec     PRES_NAME_ROW    ; Count down name grid row; Z marks zero.
        bra     name_moved       ; Continue at name_moved.
name_move_south
        cmpa    #DIR_S           ; Compare A with dir s, leaving the result in the flags.
        bne     name_move_west   ; If different from dir s, branch to name_move_west.
        lda     PRES_NAME_ROW    ; Read the name grid row into A.
        cmpa    #8               ; Compare A with 8, leaving the result in the flags.
        bhs     name_moved       ; If unsigned at or above the threshold, branch to name_moved.
        inc     PRES_NAME_ROW    ; Advance name grid row by one.
        bra     name_moved       ; Continue at name_moved.
name_move_west
        cmpa    #DIR_W           ; Compare A with dir w, leaving the result in the flags.
        bne     name_move_east   ; If different from dir w, branch to name_move_east.
        tst     PRES_NAME_COL    ; Test the name grid column for zero or a set sign bit.
        beq     name_moved       ; When name grid column is zero, branch to name_moved.
        dec     PRES_NAME_COL    ; Count down name grid column; Z marks zero.
        bra     name_moved       ; Continue at name_moved.
name_move_east
        lda     PRES_NAME_COL    ; Read the name grid column into A.
        cmpa    #4               ; Compare A with 4, leaving the result in the flags.
        bhs     name_moved       ; If unsigned at or above the threshold, branch to name_moved.
        inc     PRES_NAME_COL    ; Advance name grid column by one.
name_moved
        lda     PRES_NAME_ROW    ; Read the name grid row into A.
        ldb     #5               ; Use 5 in B.
        mul                      ; Scale A by 5; the unsigned product is in D.
        addb    PRES_NAME_COL    ; Add name grid column to B.
        tfr     d,x              ; Pass the value in D onward in X.
        leax    PRESENTATION_NAME_ENTRY_NODE_TILES,pcr ; Address name entry node tiles relative to the current code in X.
        abx                      ; Add the unsigned byte index in B to X.
        ldb     ,x               ; Read the byte at X into B.
        cmpb    #PRES_NAME_END   ; Compare B with name end, leaving the result in the flags.
        beq     name_end         ; If equal to name end, branch to name_end.
        cmpb    #PRES_NAME_CL    ; Compare B with name cl, leaving the result in the flags.
        beq     name_delete      ; If equal to name cl, branch to name_delete.
        cmpb    #PRES_NAME_END   ; Compare B with name end, leaving the result in the flags.
        bhs     name_redraw      ; If unsigned at or above the threshold, branch to name_redraw.
        lda     PRES_NAME_LEN    ; Read the pending name length into A.
        cmpa    #PRESENTATION_HIGHSCORE_NAME_BYTES ; Compare A with highscore name bytes, leaving the result in the flags.
        bhs     name_redraw      ; If unsigned at or above the threshold, branch to name_redraw.
        stb     PRES_NAME_TILE   ; Save B as the pending name glyph temporary.
        tfr     a,b              ; Pass the value in A onward in B.
        ldx     #PRESENTATION_PENDING_NAME ; Point X at pending name.
        abx                      ; Add the unsigned byte index in B to X.
        lda     PRES_NAME_TILE   ; Read the pending name glyph temporary into A.
        sta     ,x               ; Write A to the byte at X.
        inc     PRES_NAME_LEN    ; Advance pending name length by one.
        bra     name_redraw      ; Continue at name_redraw.
name_delete
        tst     PRES_NAME_LEN    ; Test the pending name length for zero or a set sign bit.
        beq     name_redraw      ; When pending name length is zero, branch to name_redraw.
        dec     PRES_NAME_LEN    ; Count down pending name length; Z marks zero.
        ldx     #PRESENTATION_PENDING_NAME ; Point X at pending name.
        lda     PRES_NAME_LEN    ; Read the pending name length into A.
        leax    a,x              ; Advance X by A to the next position.
        ldb     #PRESENTATION_NAME_ENTRY_BLACK_TILE ; Use name entry black tile in B.
        stb     ,x               ; Write B to the byte at X.
name_redraw
        lbsr    name_update_frame ; Repaint the disabled local name fields and cursor for the selected owner.
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.
name_end
        lda     #1               ; Use 1 in A.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: commit_name
; Type: Subroutine
; Category: copy
; Summary: Shift score records and insert the pending name in the disabled local implementation.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_INSERT points to a qualified slot or is $FF.
; Returns: Ranking updated only for a qualified slot.
; Clobbers: A, B, X, U, CC.
; Reads: Candidate score, pending name and affected ranking records.
; Writes: Selected ranking records, PRES_TMP_H and PAR5.
; Side effects: Moves lower-ranked records down before inserting.
; Invariants: Overlapping records are shifted from the tail toward the insertion slot.
; Other entry points: None
; === End ===
commit_name
        lda     PRES_INSERT      ; Read the candidate ranking slot into A.
        cmpa    #$FF             ; Compare A with $FF, leaving the result in the flags.
        beq     commit_done      ; If equal to $FF, branch to commit_done.
        sta     PRES_TMP_H       ; Save A as the temporary byte or score byte count.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE+70 ; Point X at highscore base+70.
        ldu     #PRESENTATION_HIGHSCORE_BASE+80 ; Point U at highscore base+80.
commit_shift
        lda     PRES_TMP_H       ; Read the temporary byte or score byte count into A.
        cmpa    PRES_INSERT      ; Compare A with candidate ranking slot, leaving the result in the flags.
        blo     commit_write     ; If unsigned below the threshold, branch to commit_write.
        ldb     #10              ; Use 10 in B.
commit_record
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        sta     ,u+              ; Write A to the byte at U and advance U by 1.
        decb                     ; Count down B; Z marks zero.
        bne     commit_record    ; While nonzero or unequal, branch to commit_record.
        leax    -20,x            ; Back up X by 20 to the next position.
        leau    -20,u            ; Back up U by 20 to the next position.
        dec     PRES_TMP_H       ; Count down temporary byte or score byte count; Z marks zero.
        bra     commit_shift     ; Continue at commit_shift.
commit_write
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldb     PRES_INSERT      ; Read the candidate ranking slot into B.
        beq     commit_write_score ; When equal or zero, branch to commit_write_score.
commit_find
        leax    10,x             ; Advance X by 10 to the next position.
        decb                     ; Count down B; Z marks zero.
        bne     commit_find      ; While nonzero or unequal, branch to commit_find.
commit_write_score
        lda     PRES_SCORE_H     ; Read the most significant packed score byte into A.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        lda     PRES_SCORE_M     ; Read the middle packed score byte into A.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        lda     PRES_SCORE_L     ; Read the least significant packed score byte into A.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        ldu     #PRESENTATION_PENDING_NAME ; Point U at pending name.
        ldb     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Use highscore name bytes in B.
commit_write_name
        lda     ,u+              ; Read the byte at U into A and advance U by 1.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        decb                     ; Count down B; Z marks zero.
        bne     commit_write_name ; While nonzero or unequal, branch to commit_write_name.
commit_done
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_name_screen
; Type: Subroutine
; Category: render
; Summary: Compose the disabled local name-entry text, score fields and cursor.
; Deep dive: screen-flow-and-intermissions
; Arguments: Name fields and score records initialized.
; Returns: Name-entry surface painted; PAR5=$34.
; Clobbers: A, B, X, Y, U, CC via helpers.
; Reads: Pending name, candidate and top scores, cursor state.
; Writes: BACK and the initial cursor snapshots.
; Side effects: Maps BACK before composing.
; Invariants: Captures the underlying cursor area before overlaying its pixels.
; Other entry points: None
; === End ===
draw_name_screen
        lbsr    map_back         ; Map the four framebuffer pages for the current hidden owner.
        lbsr    draw_name_fields ; Blank the name field and repaint the pending characters.
        lbsr    draw_entry_scores ; Paint candidate and top scores in separate name-entry fields.
        lbsr    name_capture_initial ; Use the initial cursor underlay for both dormant name-render owners.
        lbsr    name_draw_cursor ; Translate a name-grid node to the authored cursor destination and draw the sparse stream.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_name_fields
; Type: Subroutine
; Category: render
; Summary: Blank the name field and repaint the pending characters.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_NAME_LEN and pending name initialized.
; Returns: Name field painted.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Pending name and its length.
; Writes: Name field on BACK.
; Side effects: None.
; Invariants: Unused cells stay blank.
; Other entry points: None
; === End ===
draw_name_fields
        ldy     #PRESENTATION_NAME_ENTRY_NAME_DST ; Point Y at name entry name dst.
        ldb     #PRESENTATION_NAME_ENTRY_BLACK_TILE ; Use name entry black tile in B.
        lda     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Use highscore name bytes in A.
draw_name_clear
        pshs    a,y              ; Save A, Y on the system stack.
        lbsr    draw_tile_id     ; Draw one static presentation tile or gameplay tile at the supplied destination.
        puls    a,y              ; Recover A, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        deca                     ; Count down A; Z marks zero.
        bne     draw_name_clear  ; While nonzero or unequal, branch to draw_name_clear.
        ldx     #PRESENTATION_PENDING_NAME ; Point X at pending name.
        ldy     #PRESENTATION_NAME_ENTRY_NAME_DST ; Point Y at name entry name dst.
        lda     PRES_NAME_LEN    ; Read the pending name length into A.
        beq     draw_name_done   ; When equal or zero, branch to draw_name_done.
draw_name_chars
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        pshs    a,x,y            ; Save A, X, Y on the system stack.
        lbsr    draw_tile_id     ; Draw one static presentation tile or gameplay tile at the supplied destination.
        puls    a,x,y            ; Recover A, X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        deca                     ; Count down A; Z marks zero.
        bne     draw_name_chars  ; While nonzero or unequal, branch to draw_name_chars.
draw_name_done
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_entry_scores
; Type: Subroutine
; Category: render
; Summary: Paint candidate and top scores in separate name-entry fields.
; Deep dive: screen-flow-and-intermissions
; Arguments: Candidate score and ranking table available.
; Returns: Both score fields drawn.
; Clobbers: A, B, X, Y, U, CC via score renderer.
; Reads: PRES_SCORE_H/M/L and first ranking record.
; Writes: BACK score fields and formatter scratch.
; Side effects: Sets PAR5 to $34 before reading the top record.
; Invariants: Each field has six cells.
; Other entry points: None
; === End ===
draw_entry_scores
        lda     #TEXT_SCORE      ; Use text score in A.
        sta     HUD_COLOR        ; Save A as the shared HUD foreground colour.
        ldx     #PRES_SCORE_H    ; Point X at score h.
        ldy     #PRESENTATION_NAME_ENTRY_SCORE_DST ; Point Y at name entry score dst.
        lbsr    draw_score_value ; Paint six digits from three packed decimal bytes, with leading blanks.
        lda     #TEXT_HIGH_SCORE ; Use text high score in A.
        sta     HUD_COLOR        ; Save A as the shared HUD foreground colour.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldy     #PRESENTATION_NAME_ENTRY_TOP_DST ; Point Y at name entry top dst.
        lbsr    draw_score_value ; Paint six digits from three packed decimal bytes, with leading blanks.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_high_score_screen
; Type: Subroutine
; Category: render
; Summary: Draw the top ranking entry and remaining rows in the disabled local implementation.
; Deep dive: screen-flow-and-intermissions
; Arguments: Ranking table ready and BACK mapped.
; Returns: Full ranking panel painted.
; Clobbers: A, B, X, Y, U, CC via entry renderer.
; Reads: Ranking table and authored field coordinates.
; Writes: BACK ranking fields and render scratch.
; Side effects: Maps ranking RAM through PAR5.
; Invariants: The top entry uses separate hero coordinates; later entries share a row stride.
; Other entry points: None
; === End ===
draw_high_score_screen
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     #TEXT_HIGH_SCORE ; Use text high score in A.
        sta     HUD_COLOR        ; Save A as the shared HUD foreground colour.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldu     #PRESENTATION_HIGHSCORE_TOP_NAME_DST ; Point U at highscore top name dst.
        ldy     #PRESENTATION_HIGHSCORE_TOP_SCORE_DST ; Point Y at highscore top score dst.
        lbsr    draw_high_score_entry ; Draw a single ranking record's name and score.
        leau    PRESENTATION_HIGHSCORE_ENTRY_NAME_DST-PRESENTATION_HIGHSCORE_TOP_NAME_DST,u ; Advance U by PRESENTATION_HIGHSCORE_ENTRY_NAME_DST-PRESENTATION_HIGHSCORE_TOP_NAME_DST to the next position.
        leay    PRESENTATION_HIGHSCORE_ENTRY_SCORE_DST-PRESENTATION_HIGHSCORE_TOP_SCORE_DST-24,y ; Advance Y by PRESENTATION_HIGHSCORE_ENTRY_SCORE_DST-PRESENTATION_HIGHSCORE_TOP_SCORE_DST-24 to the next position.
        ldb     #PRESENTATION_HIGHSCORE_COUNT-1 ; Use highscore count-1 in B.
draw_high_score_rows
        lbsr    draw_high_score_entry ; Draw a single ranking record's name and score.
        leau    1280,u           ; Advance U by 1280 to the next position.
        leay    1256,y           ; Advance Y by 1256 to the next position.
        decb                     ; Count down B; Z marks zero.
        bne     draw_high_score_rows ; While nonzero or unequal, branch to draw_high_score_rows.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_high_score_entry
; Type: Subroutine
; Category: render
; Summary: Draw a single ranking record's name and score.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=record, U=name tile root and Y=score tile root.
; Returns: X advances one record, Y advances six score cells.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Three packed score bytes and seven name bytes.
; Writes: The ranking row and PRES_NAME_PTR.
; Side effects: None.
; Invariants: Scores precede names in ten-byte records.
; Other entry points: None
; === End ===
draw_high_score_entry
        stx     PRES_NAME_PTR    ; Save X as the 16-bit ranking record or phase entry pointer.
        pshs    y                ; Save Y on the system stack.
        tfr     u,y              ; Pass the value in U onward in Y.
        ldx     PRES_NAME_PTR    ; Read the 16-bit ranking record or phase entry pointer into X.
        leax    3,x              ; Advance X by 3 to the next position.
        lbsr    draw_name_record ; Paint each stored name byte or a blank cell for zero.
        puls    y                ; Recover Y from the system stack.
        ldx     PRES_NAME_PTR    ; Read the 16-bit ranking record or phase entry pointer into X.
        lbsr    draw_score_value ; Paint six digits from three packed decimal bytes, with leading blanks.
        leax    7,x              ; Advance X by 7 to the next position.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_name_record
; Type: Subroutine
; Category: render
; Summary: Paint each stored name byte or a blank cell for zero.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=first name byte and Y=first destination tile.
; Returns: X and Y advance past the name field.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Seven name bytes.
; Writes: Name tiles on BACK.
; Side effects: None.
; Invariants: Zero is displayed as the black cell descriptor.
; Other entry points: None
; === End ===
draw_name_record
        ldb     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Use highscore name bytes in B.
draw_name_record_loop
        lda     ,x+              ; Read the byte at X into A and advance X by 1.
        pshs    b,x,y            ; Save B, X, Y on the system stack.
        tsta                     ; Test A without changing it.
        bne     draw_name_record_tile ; While nonzero or unequal, branch to draw_name_record_tile.
        ldb     #PRESENTATION_NAME_ENTRY_BLACK_TILE ; Use name entry black tile in B.
        bra     draw_name_record_draw ; Continue at draw_name_record_draw.
draw_name_record_tile
        tfr     a,b              ; Pass the value in A onward in B.
draw_name_record_draw
        lbsr    draw_tile_id     ; Draw one static presentation tile or gameplay tile at the supplied destination.
        puls    b,x,y            ; Recover B, X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        decb                     ; Count down B; Z marks zero.
        bne     draw_name_record_loop ; While nonzero or unequal, branch to draw_name_record_loop.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_capture_initial
; Type: Subroutine
; Category: copy
; Summary: Use the initial cursor underlay for both dormant name-render owners.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current BACK has the name scene without cursor overlay.
; Returns: Both owner underlays initialized.
; Clobbers: A, B, X, Y, U, CC.
; Reads: Sixteen source rows at the cursor root.
; Writes: PRES_CURSOR_SAVE_A/B and PAR5.
; Side effects: Maps the scratch page where underlays live.
; Invariants: Each underlay is 128 packed bytes.
; Other entry points: None
; === End ===
name_capture_initial
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     #PRESENTATION_NAME_ENTRY_CURSOR_DST ; Point X at name entry cursor dst.
        ldu     #PRES_CURSOR_SAVE_A ; Point U at cursor save a.
        lbsr    cursor_capture   ; Pack a strided 16-by-16 cursor underlay into contiguous scratch.
        ldx     #PRES_CURSOR_SAVE_A ; Point X at cursor save a.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at cursor save b.
        ldy     #64              ; Point Y at 64.
name_copy_save
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     name_copy_save   ; While -1,y is nonzero, branch to name_copy_save.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_update_frame
; Type: Subroutine
; Category: render
; Summary: Repaint the disabled local name fields and cursor for the selected owner.
; Deep dive: screen-flow-and-intermissions
; Arguments: A current hidden BACK is available.
; Returns: Tail-returns through the framebuffer finish helper.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: BACK owner and pending text/cursor state.
; Writes: Name pixels, cursor underlay and publication state.
; Side effects: Restores old underlay before painting persistent text.
; Invariants: New cursor capture precedes drawing the overlay.
; Other entry points: None
; === End ===
name_update_frame
        lda     FB_BACK_ID       ; Read the hidden framebuffer owner ID into A.
        sta     PRES_NAME_OWNER  ; Save A as the name cursor underlay owner.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jsr     PRES_MAIN_FB_PREPARE ; Acquire and map BACK for this render pass.
        lbsr    map_back         ; Map the four framebuffer pages for the current hidden owner.
        lbsr    cursor_restore   ; Copy the selected owner's saved cursor underlay back into the strided surface.
        lbsr    draw_name_fields ; Blank the name field and repaint the pending characters.
        lbsr    name_capture_owner ; Capture the cursor underlay into the selected owner's save buffer.
        lbsr    name_draw_cursor ; Translate a name-grid node to the authored cursor destination and draw the sparse stream.
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        jmp     PRES_MAIN_FB_FINISH ; Finish BACK work through the resident publication protocol.

; === Subroutine ===
; Name: cursor_capture
; Type: Subroutine
; Category: copy
; Summary: Pack a strided 16-by-16 cursor underlay into contiguous scratch.
; Deep dive: framebuffer-publication
; Arguments: X=BACK cursor surface and U=save buffer.
; Returns: X advances sixteen scanlines, U advances 128 bytes.
; Clobbers: A, B, X, Y, U, CC.
; Reads: Eight packed bytes on each of sixteen framebuffer rows.
; Writes: 128 contiguous bytes at U.
; Side effects: None.
; Invariants: Caller maps the scratch page and selects the correct owner buffer.
; Other entry points: None
; === End ===
cursor_capture
        ldy     #16              ; Point Y at 16.
cursor_capture_row
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        ldd     ,x++             ; Read the word at X into D and advance X by 2.
        std     ,u++             ; Write D to the word at U and advance U by 2.
        leax    152,x            ; Advance X by 152 to the next position.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     cursor_capture_row ; While -1,y is nonzero, branch to cursor_capture_row.
        rts                      ; Return after packing sixteen rows into the owner buffer.

; === Subroutine ===
; Name: cursor_restore
; Type: Subroutine
; Category: copy
; Summary: Copy the selected owner's saved cursor underlay back into the strided surface.
; Deep dive: framebuffer-publication
; Arguments: PRES_NAME_OWNER selects A/B; scratch and BACK mapped.
; Returns: Sixteen cursor rows restored.
; Clobbers: A, B, X, Y, U, CC.
; Reads: PRES_CURSOR_SAVE_A or PRES_CURSOR_SAVE_B.
; Writes: Cursor rectangle in BACK.
; Side effects: None.
; Invariants: The restore uses only the selected owner's 128-byte save.
; Other entry points: None
; === End ===
cursor_restore
        lda     PRES_NAME_OWNER  ; Read the name cursor underlay owner into A.
        beq     cursor_restore_a ; When equal or zero, branch to cursor_restore_a.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at cursor save b.
        bra     cursor_restore_ready ; Continue at cursor_restore_ready.
cursor_restore_a
        ldu     #PRES_CURSOR_SAVE_A ; Point U at cursor save a.
cursor_restore_ready
        ldx     #PRESENTATION_NAME_ENTRY_CURSOR_DST ; Point X at name entry cursor dst.
        ldy     #16              ; Point Y at 16.
cursor_restore_row
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        leax    152,x            ; Advance X by 152 to the next position.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     cursor_restore_row ; While -1,y is nonzero, branch to cursor_restore_row.
        rts                      ; Return after restoring sixteen scanlines on BACK.

; === Subroutine ===
; Name: name_capture_owner
; Type: Subroutine
; Category: copy
; Summary: Capture the cursor underlay into the selected owner's save buffer.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_NAME_OWNER selects A/B and cursor root is ready.
; Returns: Owner save refreshed.
; Clobbers: A, B, X, Y, U, CC.
; Reads: Name grid cursor rectangle in BACK.
; Writes: PRES_CURSOR_SAVE_A or PRES_CURSOR_SAVE_B.
; Side effects: Calls the 16-row capture helper.
; Invariants: Capture occurs before the actor overlay writes the cursor.
; Other entry points: None
; === End ===
name_capture_owner
        lda     PRES_NAME_OWNER  ; Read the name cursor underlay owner into A.
        beq     name_capture_a   ; When equal or zero, branch to name_capture_a.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at cursor save b.
        bra     name_capture_ready ; Continue at name_capture_ready.
name_capture_a
        ldu     #PRES_CURSOR_SAVE_A ; Point U at cursor save a.
name_capture_ready
        ldx     #PRESENTATION_NAME_ENTRY_CURSOR_DST ; Point X at name entry cursor dst.
        lbsr    cursor_capture   ; Pack a strided 16-by-16 cursor underlay into contiguous scratch.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: name_draw_cursor
; Type: Subroutine
; Category: render
; Summary: Translate a name-grid node to the authored cursor destination and draw the sparse stream.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_NAME_ROW/COL select the current node.
; Returns: Cursor drawn on BACK.
; Clobbers: A, B, X, Y, U, CC via sparse renderer.
; Reads: Node destination table and cold cursor stream.
; Writes: Cursor pixels and PAR5.
; Side effects: Maps the cold stream page.
; Invariants: Each node resolves to one destination word.
; Other entry points: None
; === End ===
name_draw_cursor
        lda     PRES_NAME_ROW    ; Read the name grid row into A.
        ldb     #5               ; Use 5 in B.
        mul                      ; Scale A by 5; the unsigned product is in D.
        addb    PRES_NAME_COL    ; Add name grid column to B.
        lslb                     ; Double B, shifting its high bit into carry.
        ldx     #PRESENTATION_NAME_ENTRY_NODE_DESTINATIONS ; Point X at name entry node destinations.
        abx                      ; Add the unsigned byte index in B to X.
        ldd     ,x               ; Read the word at X into D.
        tfr     d,x              ; Pass the value in D onward in X.
        pshs    x                ; Save X on the system stack.
        ldd     #PRESENTATION_NAME_ENTRY_CURSOR_OFFSET ; Use name entry cursor offset in D.
        lbsr    cold_ptr         ; Translate a bundle byte offset to its GIME page and $A000-window address.
        tfr     x,u              ; Pass the value in X onward in U.
        puls    x                ; Recover X from the system stack.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
        rts                      ; Return to the calling phase.

        endc

        ifne    HIGHSCORE_TEST_PROFILE

; === Subroutine ===
; Name: module_qualify_score
; Type: Subroutine
; Category: presentation
; Summary: Search the ranked records for a candidate insertion position in the high-score test branch.
; Deep dive: scores-turns-and-pause
; Arguments: Candidate score and ranking RAM available.
; Returns: PRES_INSERT is selected slot or $FF.
; Clobbers: A, B, X and CC.
; Reads: PRES_SCORE_H/M/L and ranking records.
; Writes: PRES_INSERT.
; Side effects: None.
; Invariants: Candidate must exceed the compared record to qualify ahead of it.
; Other entry points: None
; === End ===
module_qualify_score
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_INSERT      ; Save A as the candidate ranking slot.
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        clrb                     ; Clear B to zero.
module_qualify_loop
        ldd     PRES_SCORE_H     ; Read the most significant packed score byte into D.
        cmpd    ,x               ; Compare D with word at X, leaving the result in the flags.
        bhi     module_qualify_found ; If unsigned above the threshold, branch to module_qualify_found.
        blo     module_qualify_next ; If unsigned below the threshold, branch to module_qualify_next.
        lda     PRES_SCORE_L     ; Read the least significant packed score byte into A.
        cmpa    2,x              ; Compare A with byte at X+2, leaving the result in the flags.
        bhi     module_qualify_found ; If unsigned above the threshold, branch to module_qualify_found.
module_qualify_next
        leax    10,x             ; Advance X by 10 to the next position.
        incb                     ; Advance B by one.
        cmpb    #PRESENTATION_HIGHSCORE_COUNT ; Compare B with highscore count, leaving the result in the flags.
        blo     module_qualify_loop ; If unsigned below the threshold, branch to module_qualify_loop.
        rts                      ; Return to the calling phase.
module_qualify_found
        stb     PRES_INSERT      ; Save B as the candidate ranking slot.
        rts                      ; Return with the qualifying ranking position recorded.

; === Subroutine ===
; Name: module_commit_name
; Type: Subroutine
; Category: copy
; Summary: Shift the ranking tail by one record and write the candidate score and name.
; Deep dive: scores-turns-and-pause
; Arguments: PRES_INSERT is a valid slot; ranking RAM and pending name accessible.
; Returns: Candidate inserted at that slot.
; Clobbers: A, B, X, Y, U and CC.
; Reads: Existing ranking tail, candidate score and seven pending name bytes.
; Writes: Ranking records at and below the insertion slot.
; Side effects: Copies overlapping tail bytes backward before the write.
; Invariants: Ten-byte record layout is three score bytes followed by seven name bytes.
; Other entry points: None
; === End ===
module_commit_name
        ldx     #PRESENTATION_HIGHSCORE_BASE+80 ; Point X at highscore base+80.
        ldu     #PRESENTATION_HIGHSCORE_BASE+90 ; Point U at highscore base+90.
        ldb     #PRESENTATION_HIGHSCORE_COUNT-1 ; Use highscore count-1 in B.
        subb    PRES_INSERT      ; Subtract candidate ranking slot from B.
        beq     module_commit_write ; When equal or zero, branch to module_commit_write.
        lda     #PRESENTATION_HIGHSCORE_RECORD_BYTES ; Use highscore record bytes in A.
        mul                      ; Multiply A by B; keep the unsigned product in D.
        tfr     d,y              ; Pass the value in D onward in Y.
module_commit_shift
        lda     ,-x              ; Read the byte before X, moving X back 1 into A.
        sta     ,-u              ; Write A to the byte before U, moving U back 1.
        leay    -1,y             ; Count down in Y; Z marks the last iteration.
        bne     module_commit_shift ; While -1,y is nonzero, branch to module_commit_shift.
module_commit_write
        ldx     #PRESENTATION_HIGHSCORE_BASE ; Point X at highscore base.
        ldb     PRES_INSERT      ; Read the candidate ranking slot into B.
module_commit_find
        beq     module_commit_score ; When equal or zero, branch to module_commit_score.
        leax    10,x             ; Advance X by 10 to the next position.
        decb                     ; Count down B; Z marks zero.
        bra     module_commit_find ; Continue at module_commit_find.
module_commit_score
        ldd     PRES_SCORE_H     ; Read the most significant packed score byte into D.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        lda     PRES_SCORE_L     ; Read the least significant packed score byte into A.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        ldu     #PRESENTATION_PENDING_NAME ; Point U at pending name.
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        std     ,x++             ; Write D to the word at X and advance X by 2.
        ldb     #5               ; Use 5 in B.
module_commit_name_loop
        lda     ,u+              ; Read the byte at U into A and advance U by 1.
        sta     ,x+              ; Write A to the byte at X and advance X by 1.
        decb                     ; Count down B; Z marks zero.
        bne     module_commit_name_loop ; While nonzero or unequal, branch to module_commit_name_loop.
module_commit_done
        rts                      ; Return after writing the entire ranking record.
        endc

; === Subroutine ===
; Name: scan_keys
; Type: Subroutine
; Category: input
; Summary: Collect new key edges or delegate to the complete banked input owner.
; Deep dive: screen-flow-and-intermissions
; Arguments: Input hardware available in the current interval.
; Returns: Edges in PRES_EVENT or complete menu input state.
; Clobbers: A, B, X, Y, U, CC via scanner.
; Reads: PIA, previous matrix samples and menu state.
; Writes: PIA row drive, edge latches, sample history and PAR5 in complete builds.
; Side effects: Complete scanner may trigger an automatic-loop wake; legacy releases matrix drive to $FF.
; Invariants: Keyboard-only builds leave audio selectors alone.
; Other entry points: None
; === End ===
scan_keys
        clr     <PRES_EVENT      ; Clear fresh presentation input edges to zero.
        ldy     #PRES_PREV       ; Point Y at prev.
        ifne    HIGHSCORE_TEST_PROFILE+COMPLETE_PROFILE
        ldx     #PRES_MAIN_SCAN_DRIVES ; Point X at main scan drives.
        ldu     #PRES_MAIN_SCAN_BITS ; Point U at main scan bits.
        clrb                     ; Clear B to zero.
        else
        leax    scan_drives,pcr  ; Address scan drives relative to the current code in X.
        leau    scan_bits,pcr    ; Address scan bits relative to the current code in U.
        ldb     #0               ; Use 0 in B.
        endc
scan_loop
        lda     b,x              ; Read the byte at X+B into A.
        sta     PIA_DB           ; Write A to the PIA matrix drive port.
        lda     PIA_DA           ; Read the current PIA matrix sense port into A.
        ifne    COMPLETE_PROFILE
        ifne    INPUT_JOYSTICK
        anda    #$7F            ; retain the opt-in joystick control build
        else
        anda    #$10            ; preserve only the fixed Return/start key event
        endc
        else
        ifeq    INPUT_JOYSTICK
        anda    #$10            ; preserve only the fixed Return/start key event
        endc
        endc
        pshs    a                ; Save A on the system stack.
        coma                     ; Invert A to turn active-low bits into set bits.
        anda    b,y              ; Mask A with byte at Y+B.
        beq     scan_next        ; When equal or zero, branch to scan_next.
        lda     PRES_EVENT       ; Read the fresh presentation input edges into A.
        ora     b,u              ; Combine A with byte at U+B.
        sta     <PRES_EVENT      ; Save A as the fresh presentation input edges.
scan_next
        puls    a                ; Recover A from the system stack.
        sta     b,y              ; Write A to the byte at Y+B.
        incb                     ; Advance B by one.
        cmpb    #3               ; Compare B with 3, leaving the result in the flags.
        blo     scan_loop        ; If unsigned below the threshold, branch to scan_loop.
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PIA_DB           ; Write A to the PIA matrix drive port.
        ifne    INPUT_JOYSTICK
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PIA_CRA          ; Write A to the PIA port A control register.
        ifne    COMPLETE_PROFILE
        nop                     ; gameplay input owns the joystick selector
        nop                      ; Preserve the input helper's instruction spacing.
        nop                      ; Preserve the input helper's instruction spacing.
        else
        sta     PIA_CRB          ; Write A to the PIA port B control register.
        endc
        endc                    ; keyboard scanning leaves audio selectors alone
        rts                      ; Return after releasing the driven keyboard columns.
        ifne    HIGHSCORE_TEST_PROFILE

; === Subroutine ===
; Name: draw_actor_overlay
; Type: Subroutine
; Category: render
; Summary: Resolve an enemy sparse frame and draw it at PRES_DST.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_ACTOR_FRAME=frame index; PRES_DST=hidden destination.
; Returns: Sparse pixels composited; ranking-test stub returns immediately.
; Clobbers: A, B, X, Y, U, CC via sparse blitter.
; Reads: Sparse index, payload and PRES_DST.
; Writes: BACK pixels and PAR5; no writes in ranking-test stub.
; Side effects: Normal path leaves the mapped frame page selected.
; Invariants: Sparse index entries contain one page byte and one pointer word.
; Other entry points: None
; === End ===
draw_actor_overlay
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: colour_tile
; Type: Subroutine
; Category: render
; Summary: Replace each nonzero packed byte in an 8-by-8 tile with the active colour pair.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=tile root and PRES_HIGHLIGHT=4-bit colour.
; Returns: Tile recoloured; ranking-test alias returns immediately.
; Clobbers: A, B, X, CC on the recolour path.
; Reads: 32 pixel bytes and PRES_HIGHLIGHT.
; Writes: Nonzero destination bytes and PRES_RUN.
; Side effects: Assembler alias for draw_actor_overlay; dispatch and effects belong to the target.
; Invariants: A zero packed byte is left intact.
; Other entry points: None
; === End ===
colour_tile equ draw_actor_overlay

; === Subroutine ===
; Name: colour_surface
; Type: Subroutine
; Category: render
; Summary: Recolour selected pixels using a sparse delta stream.
; Deep dive: screen-flow-and-intermissions
; Arguments: U=nonempty delta stream, X=surface root, PRES_HIGHLIGHT=4-bit colour.
; Returns: Specified pixels recoloured; ranking-test alias returns immediately.
; Clobbers: A, B, X, U, CC on the recolour path.
; Reads: Selector stream, destination bytes and PRES_HIGHLIGHT.
; Writes: Selected pixel nibbles and recolour scratch.
; Side effects: Assembler alias for draw_actor_overlay; dispatch and effects belong to the target.
; Invariants: A $FF short delta is followed by a 16-bit delta; selectors 1, 2 and 3 replace low, high and both nibbles.
; Other entry points: None
; === End ===
colour_surface equ draw_actor_overlay
        else

; === Subroutine ===
; Name: draw_actor_overlay
; Type: Subroutine
; Category: render
; Summary: Resolve an enemy sparse frame and draw it at PRES_DST.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_ACTOR_FRAME=frame index; PRES_DST=hidden destination.
; Returns: Sparse pixels composited; ranking-test stub returns immediately.
; Clobbers: A, B, X, Y, U, CC via sparse blitter.
; Reads: Sparse index, payload and PRES_DST.
; Writes: BACK pixels and PAR5; no writes in ranking-test stub.
; Side effects: Normal path leaves the mapped frame page selected.
; Invariants: Sparse index entries contain one page byte and one pointer word.
; Other entry points: None
; === End ===
draw_actor_overlay
        ldb     PRES_ACTOR_FRAME ; Read the current sparse actor frame into B.
        lda     #SPARSE_ENEMY_PAYLOAD_PAGE ; Use sparse enemy payload page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     #3               ; Use 3 in A.
        mul                      ; Multiply A by B; keep the unsigned product in D.
        ldx     #SPARSE_ENEMY_INDEX_ADDR ; Point X at sparse enemy index addr.
actor_index_ready
        leax    d,x              ; Advance X by D to the next position.
        ldu     1,x              ; Read the word at X+1 into U.
        lda     ,x               ; Read the byte at X into A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     PRES_DST         ; Read the 16-bit drawing destination into X.
        jmp     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.

; Recolour each nonzero packed pixel pair in the selected instruction cell.
; === Subroutine ===
; Name: colour_tile
; Type: Subroutine
; Category: render
; Summary: Replace each nonzero packed byte in an 8-by-8 tile with the active colour pair.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=tile root and PRES_HIGHLIGHT=4-bit colour.
; Returns: Tile recoloured; ranking-test alias returns immediately.
; Clobbers: A, B, X, CC on the recolour path.
; Reads: 32 pixel bytes and PRES_HIGHLIGHT.
; Writes: Nonzero destination bytes and PRES_RUN.
; Side effects: Changes one mapped tile.
; Invariants: A zero packed byte is left intact.
; Other entry points: None
; === End ===
colour_tile
        lda     #8               ; Use 8 in A.
        sta     PRES_RUN         ; Save A as the packet or render loop count.
colour_tile_row
        ldb     #4               ; Use 4 in B.
colour_tile_byte
        lda     ,x               ; Read the byte at X into A.
        beq     colour_tile_skip ; When equal or zero, branch to colour_tile_skip.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        adda    PRES_HIGHLIGHT   ; Add current colour nibble to A.
        sta     ,x               ; Write A to the byte at X.
colour_tile_skip
        leax    1,x              ; Advance X by 1 to the next position.
        decb                     ; Count down B; Z marks zero.
        bne     colour_tile_byte ; While nonzero or unequal, branch to colour_tile_byte.
        leax    156,x            ; Advance X by 156 to the next position.
        dec     PRES_RUN         ; Count down packet or render loop count; Z marks zero.
        bne     colour_tile_row  ; While packet or render loop count is nonzero, branch to colour_tile_row.
        rts                      ; Return to the calling phase.

; U selects a generated {count, delta, nibble-selector} stream and X selects
; its 16x16 destination. Selectors 1/2/3 replace low/high/both nibbles.

; Walk byte deltas from the authored surface root. The $FF marker supplies a wider delta to
; reach distant pixels. Preserve any nibble that the selector leaves untouched.
;
; === Subroutine ===
; Name: colour_surface
; Type: Subroutine
; Category: render
; Summary: Recolour selected pixels using a sparse delta stream.
; Deep dive: screen-flow-and-intermissions
; Arguments: U=nonempty delta stream, X=surface root, PRES_HIGHLIGHT=4-bit colour.
; Returns: Specified pixels recoloured; ranking-test alias returns immediately.
; Clobbers: A, B, X, U, CC on the recolour path.
; Reads: Selector stream, destination bytes and PRES_HIGHLIGHT.
; Writes: Selected pixel nibbles and recolour scratch.
; Side effects: Writes mapped BACK at generated addresses.
; Invariants: A $FF short delta is followed by a 16-bit delta; selectors 1, 2 and 3 replace low, high and both nibbles.
; Other entry points: None
; === End ===
colour_surface
        ldb     ,u+              ; Read the byte at U into B and advance U by 1.
        stb     PRES_RUN         ; Save B as the packet or render loop count.
colour_surface_next
        ldb     ,u+              ; Read the byte at U into B and advance U by 1.
        cmpb    #$FF             ; Compare B with $FF, leaving the result in the flags.
        beq     colour_surface_extended ; If equal to $FF, branch to colour_surface_extended.
        abx                      ; Add the unsigned byte index in B to X.
        bra     colour_surface_selector ; Continue at colour_surface_selector.
colour_surface_extended
        ldd     ,u++             ; Read the word at U into D and advance U by 2.
        leax    d,x              ; Advance X by D to the next position.
colour_surface_selector
        lda     ,u+              ; Read the byte at U into A and advance U by 1.
        cmpa    #3               ; Compare A with 3, leaving the result in the flags.
        beq     colour_surface_both ; If equal to 3, branch to colour_surface_both.
        cmpa    #2               ; Compare A with 2, leaving the result in the flags.
        beq     colour_surface_high ; If equal to 2, branch to colour_surface_high.
        lda     ,x               ; Read the byte at X into A.
        anda    #$F0             ; Mask A with $F0.
        ora     PRES_HIGHLIGHT   ; Combine A with current colour nibble.
        sta     ,x               ; Write A to the byte at X.
        bra     colour_surface_advance ; Continue at colour_surface_advance.
colour_surface_high
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        sta     PRES_VALUE       ; Save A as the map tile or recolour temporary.
        lda     ,x               ; Read the byte at X into A.
        anda    #$0F             ; Mask A with $0F.
        ora     PRES_VALUE       ; Combine A with map tile or recolour temporary.
        sta     ,x               ; Write A to the byte at X.
        bra     colour_surface_advance ; Continue at colour_surface_advance.
colour_surface_both
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        lsla                     ; Double A, shifting its high bit into carry.
        adda    PRES_HIGHLIGHT   ; Add current colour nibble to A.
        sta     ,x               ; Write A to the byte at X.
colour_surface_advance
        dec     PRES_RUN         ; Count down packet or render loop count; Z marks zero.
        bne     colour_surface_next ; While packet or render loop count is nonzero, branch to colour_surface_next.
        rts                      ; Return after processing the last selector.
        endc

        ifeq    BUG011_DEVELOPMENT_PROFILE

; === Table ===
; Name: instruction_phase_rows
; Type: Table
; Category: presentation
; Summary: Legacy instruction phase colour bytes.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy instruction phase selection.
; Writes: None.
; Side effects: None.
; Invariants: Six bytes cycle through palette indices 1, 2 and 3. The adjacent instruction_phase_colors label resolves to the same bytes.
; === End ===
instruction_phase_rows

; === Table ===
; Name: instruction_phase_colors
; Type: Table
; Category: presentation
; Summary: Alternate name for the six legacy phase colour bytes.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy instruction phase selection.
; Writes: None.
; Side effects: None.
; Invariants: Shares its address with instruction_phase_rows.
; === End ===
instruction_phase_colors
        fcb     1,2,3,1,2,3

; === Table ===
; Name: instruction_phase_starts
; Type: Table
; Category: presentation
; Summary: Legacy instruction phase framebuffer roots.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy instruction phase selection.
; Writes: None.
; Side effects: None.
; Invariants: Six destination words follow the same phase order as instruction_phase_colors.
; === End ===
instruction_phase_starts
        fdb     $3940,$4834,$5234,$7540,$7F34,$8434
        endc

        ifeq    HIGHSCORE_TEST_PROFILE+COMPLETE_PROFILE

; === Table ===
; Name: map_stream_offsets
; Type: Table
; Category: presentation
; Summary: Legacy directory of compressed map stream offsets.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy start_screen.
; Writes: None.
; Side effects: None.
; Invariants: One big-endian word per screen ID. Each offset is relative to the cold bundle base.
; === End ===
map_stream_offsets
        fdb PRESENTATION_MAP_STREAM_0
        fdb PRESENTATION_MAP_STREAM_1
        fdb PRESENTATION_MAP_STREAM_2
        fdb PRESENTATION_MAP_STREAM_3
        fdb PRESENTATION_MAP_STREAM_4
        fdb PRESENTATION_MAP_STREAM_5

; === Table ===
; Name: screen_modes
; Type: Table
; Category: presentation
; Summary: Legacy screen-to-runtime-mode lookup.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy load_done_publish.
; Writes: None.
; Side effects: None.
; Invariants: One byte per map in stream-directory order. The Instructions map runs its script only in the development profile.
; === End ===
screen_modes
        ifne    BUG011_DEVELOPMENT_PROFILE
        fcb MODE_ATTRACT,MODE_INSTRUCTIONS,MODE_LEVEL,MODE_PRESENTATION_UI,MODE_GAMEOVER,MODE_NAME
        else
        fcb MODE_ATTRACT,MODE_LEVEL,MODE_LEVEL,MODE_PRESENTATION_UI,MODE_GAMEOVER,MODE_NAME
        endc

; === Table ===
; Name: scan_drives
; Type: Table
; Category: presentation
; Summary: Legacy active-low PIA column drive masks.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy scan_keys when selecting the next PIA drive.
; Writes: None.
; Side effects: None.
; Invariants: The three drive bytes use the same order as scan_bits.
; === End ===
scan_drives
        fcb $FD,$DF,$BF

; === Table ===
; Name: scan_bits
; Type: Table
; Category: presentation
; Summary: Legacy event-bit masks for the three matrix samples.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy scan_keys when latching a newly pressed key.
; Writes: None.
; Side effects: None.
; Invariants: Entry order follows scan_drives and PRES_PREV.
; === End ===
scan_bits
        fcb $01,$02,$04
        endc

; === Variable ===
; Name: PRES_MAGIC
; Type: Variable
; Category: presentation
; Summary: Initialization signature.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_flow_tick before installing phase owners.
; Writes: First-use presentation dispatcher.
; Side effects: None.
; Invariants: Set to $A5 after first-use overlay and presentation setup.
; === End ===
PRES_MAGIC equ $00A4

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
PRES_MODE equ $00A5

; === Variable ===
; Name: PRES_SCREEN
; Type: Variable
; Category: presentation
; Summary: Selected map number.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: start_screen.
; Side effects: None.
; Invariants: Indexes both the cold map directory and the completed-map mode table.
; === End ===
PRES_SCREEN equ $00A6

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
PRES_CONTEXT equ $00A7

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
PRES_EVENT equ $00A9

; === Variable ===
; Name: PRES_CELL
; Type: Variable
; Category: presentation
; Summary: 16-bit decoded map cell count.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Counts the cells already consumed from the active map stream.
; === End ===
PRES_CELL equ $00AA

; === Variable ===
; Name: PRES_X
; Type: Variable
; Category: presentation
; Summary: Decoded map column.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Wraps after forty tiles.
; === End ===
PRES_X equ $00AC

; === Variable ===
; Name: PRES_Y
; Type: Variable
; Category: presentation
; Summary: Decoded map row.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Advances when the decoder wraps its column.
; === End ===
PRES_Y equ $00AD

; === Variable ===
; Name: PRES_DST
; Type: Variable
; Category: presentation
; Summary: 16-bit drawing destination.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Screen load advances it by one four-byte tile and corrects it at each row wrap.
; === End ===
PRES_DST equ $00AE

; === Variable ===
; Name: PRES_WORK
; Type: Variable
; Category: presentation
; Summary: Phase-owned work byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction rendering uses this as a target, multiplier or death-frame index.
; === End ===
PRES_WORK equ $00D1

; === Variable ===
; Name: PRES_TIMER
; Type: Variable
; Category: presentation
; Summary: 16-bit presentation clock.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: timer advances it; screen transitions reset it.
; Side effects: None.
; Invariants: Counts ticks from the active interval entry and wraps modulo 65536.
; === End ===
PRES_TIMER equ $00B0

; === Workspace ===
; Name: PRES_PREV
; Type: Workspace
; Category: presentation
; Summary: Three previous matrix samples.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy scan_keys before updating the current matrix sample.
; Writes: Legacy scan_keys once per sampled drive.
; Side effects: None.
; Invariants: Legacy key scan saves one byte per selected column drive for edge detection.
; === End ===
PRES_PREV equ $00B2

; === Variable ===
; Name: PRES_IN
; Type: Variable
; Category: presentation
; Summary: 16-bit cold stream cursor.
; Deep dive: screen-flow-and-intermissions
; Reads: cold_read_byte before resolving a physical page.
; Writes: start_screen and cold_read_byte.
; Side effects: None.
; Invariants: Tracks the next byte as an offset from the cold bundle base.
; === End ===
PRES_IN equ $00B5

; === Variable ===
; Name: PRES_OUT
; Type: Variable
; Category: presentation
; Summary: 16-bit phase-owned output cursor.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction choreography uses it as the actor's framebuffer root.
; === End ===
PRES_OUT equ $00B7

; === Variable ===
; Name: PRES_REMAIN
; Type: Variable
; Category: presentation
; Summary: Reserved presentation count slot.
; Deep dive: screen-flow-and-intermissions
; Reads: None in this source file.
; Writes: None in this source file.
; Side effects: None.
; Invariants: Shares the direct-page layout with presentation helpers.
; === End ===
PRES_REMAIN equ $00B9
        ifne    HIGHSCORE_TEST_PROFILE

; === Variable ===
; Name: PRES_RUN
; Type: Variable
; Category: presentation
; Summary: Packet or render loop count.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: A zero map run triggers another run header; the address depends on HIGHSCORE_TEST_PROFILE.
; === End ===
PRES_RUN equ $00EA

; === Variable ===
; Name: PRES_VALUE
; Type: Variable
; Category: presentation
; Summary: Map tile or recolour temporary.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Persists the current map tile across load slices; the address depends on HIGHSCORE_TEST_PROFILE.
; === End ===
PRES_VALUE equ $00EB
        else

; === Variable ===
; Name: PRES_RUN
; Type: Variable
; Category: presentation
; Summary: Packet or render loop count.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: A zero map run triggers another run header; the address depends on HIGHSCORE_TEST_PROFILE.
; === End ===
PRES_RUN equ $00BB

; === Variable ===
; Name: PRES_VALUE
; Type: Variable
; Category: presentation
; Summary: Map tile or recolour temporary.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Persists the current map tile across load slices; the address depends on HIGHSCORE_TEST_PROFILE.
; === End ===
PRES_VALUE equ $00BC
        endc

; === Variable ===
; Name: PRES_MAPS
; Type: Variable
; Category: presentation
; Summary: Reserved presentation map slot.
; Deep dive: screen-flow-and-intermissions
; Reads: None in this source file.
; Writes: None in this source file.
; Side effects: None.
; Invariants: Named in the shared direct-page layout.
; === End ===
PRES_MAPS equ $00BD

; === Variable ===
; Name: PRES_SCORE_H
; Type: Variable
; Category: presentation
; Summary: Most significant packed score byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Starts the contiguous three-byte candidate score record.
; === End ===
PRES_SCORE_H equ $00BF

; === Variable ===
; Name: PRES_SCORE_M
; Type: Variable
; Category: presentation
; Summary: Middle packed score byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Follows the high byte in the candidate score record.
; === End ===
PRES_SCORE_M equ $00C0

; === Variable ===
; Name: PRES_SCORE_L
; Type: Variable
; Category: presentation
; Summary: Least significant packed score byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Completes the three-byte candidate score record.
; === End ===
PRES_SCORE_L equ $00C1

; === Variable ===
; Name: PRES_TMP_H
; Type: Variable
; Category: presentation
; Summary: Temporary byte or score byte count.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Score formatting decrements it after a pair of digits.
; === End ===
PRES_TMP_H equ $00C2

; === Variable ===
; Name: PRES_TMP_M
; Type: Variable
; Category: presentation
; Summary: Score significance flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Zero blanks leading zeroes; the first significant digit sets it.
; === End ===
PRES_TMP_M equ $00C3

; === Variable ===
; Name: PRES_TMP_L
; Type: Variable
; Category: presentation
; Summary: Latched packed score byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Preserves both nibbles across rendering the first digit.
; === End ===
PRES_TMP_L equ $00C4

; === Variable ===
; Name: PRES_DIGIT
; Type: Variable
; Category: presentation
; Summary: Reserved digit scratch slot.
; Deep dive: screen-flow-and-intermissions
; Reads: None in this source file.
; Writes: None in this source file.
; Side effects: None.
; Invariants: Named in the shared direct-page layout.
; === End ===
PRES_DIGIT equ $00C5

; === Variable ===
; Name: PRES_ROWS
; Type: Variable
; Category: presentation
; Summary: Remaining cells in the current load slice.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The decoder starts each slice with a budget of 32 cells.
; === End ===
PRES_ROWS equ $00C6

; === Variable ===
; Name: PRES_INSERT
; Type: Variable
; Category: presentation
; Summary: Candidate ranking slot.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Qualification uses $FF to represent no insertion slot.
; === End ===
PRES_INSERT equ $00C9

; === Variable ===
; Name: PRES_PHASE
; Type: Variable
; Category: presentation
; Summary: Screen-local script phase.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: $FF requests phase initialization; Instructions increments it after each consumed event.
; === End ===
PRES_PHASE equ $00CA

; === Variable ===
; Name: PRES_NAME_LEN
; Type: Variable
; Category: presentation
; Summary: Pending name length.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The disabled local editor bounds it by the name record width.
; === End ===
PRES_NAME_LEN equ $00CB

; === Variable ===
; Name: PRES_IDLE_ORIGIN
; Type: Variable
; Category: presentation
; Summary: 16-bit Attract idle origin.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Subtract from the presentation clock to obtain idle elapsed ticks.
; === End ===
PRES_IDLE_ORIGIN equ $00CC

; === Variable ===
; Name: PRES_ACTOR_FRAME
; Type: Variable
; Category: presentation
; Summary: Current sparse actor frame.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Indexes frame records in the currently selected actor payload.
; === End ===
PRES_ACTOR_FRAME equ $00CE

; === Variable ===
; Name: PRES_HIGHLIGHT
; Type: Variable
; Category: presentation
; Summary: Current colour nibble.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction choreography cycles 1 through 3.
; === End ===
PRES_HIGHLIGHT equ $00CF

; === Variable ===
; Name: PRES_ACTOR_KIND
; Type: Variable
; Category: presentation
; Summary: Phase-owned actor selector.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Shares a direct-page address with other phase-local uses.
; === End ===
PRES_ACTOR_KIND equ $00D0

; === Variable ===
; Name: PRES_DEMO_CAUSE
; Type: Variable
; Category: presentation
; Summary: Demo exit bookkeeping.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Shares $D1 with phase-local scratch.
; === End ===
PRES_DEMO_CAUSE equ $00D1

; === Variable ===
; Name: PRES_PREP_STATE
; Type: Variable
; Category: presentation
; Summary: Phase-owned preparation state.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Shares direct-page scratch with auxiliary overlays.
; === End ===
PRES_PREP_STATE equ $00D2

; === Variable ===
; Name: PRES_ACTOR_PHASE
; Type: Variable
; Category: presentation
; Summary: Selected actor overlay phase.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The loader uses $FF to force preparation for a new surface.
; === End ===
PRES_ACTOR_PHASE equ $00D3

; === Variable ===
; Name: PRES_HOLD_STATE
; Type: Variable
; Category: presentation
; Summary: Held-publication phase.
; Deep dive: screen-flow-and-intermissions
; Reads: Map loader and held-screen phase handlers.
; Writes: Hold and hydration helpers and completed-screen dispatch.
; Side effects: None.
; Invariants: Negative states divert the load tick to the hold helper.
; === End ===
PRES_HOLD_STATE equ $00D4

; === Variable ===
; Name: PRES_HOLD_CHUNK
; Type: Variable
; Category: presentation
; Summary: Held-copy progress.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The hold helper tracks chunk progress across ticks.
; === End ===
PRES_HOLD_CHUNK equ $00D5

; === Variable ===
; Name: PRES_HOLD_SAVED_FRONT
; Type: Variable
; Category: presentation
; Summary: Saved FRONT owner ID.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Used by the held-publication helper when restoring ownership.
; === End ===
PRES_HOLD_SAVED_FRONT equ $00D6

; === Variable ===
; Name: PRES_HOLD_SAVED_BACK
; Type: Variable
; Category: presentation
; Summary: Saved BACK owner ID.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Used by the held-publication helper when restoring ownership.
; === End ===
PRES_HOLD_SAVED_BACK equ $00D7

; === Variable ===
; Name: PRES_HOLD_GEN
; Type: Variable
; Category: presentation
; Summary: Held-publication generation.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Phase-local generation scratch for the hold helper.
; === End ===
PRES_HOLD_GEN equ $00D8

; === Variable ===
; Name: PRES_HOLD_OWNER
; Type: Variable
; Category: presentation
; Summary: Hydration owner marker.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Zero denotes the first owner; the complete loader also recognizes a negative boot marker.
; === End ===
PRES_HOLD_OWNER equ $00D9

; === Variable ===
; Name: PRES_DEMO_ROUTE
; Type: Variable
; Category: presentation
; Summary: Demo route cursor.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Entry clears it before the scripted maze movement.
; === End ===
PRES_DEMO_ROUTE equ $00DA

; === Variable ===
; Name: PRES_DEMO_LAST_X
; Type: Variable
; Category: presentation
; Summary: Last demo cell column.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dispatcher initializes this sentinel to $FF.
; === End ===
PRES_DEMO_LAST_X equ $00DB

; === Variable ===
; Name: PRES_DEMO_LAST_Y
; Type: Variable
; Category: presentation
; Summary: Last demo cell row.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dispatcher initializes this sentinel to $FF.
; === End ===
PRES_DEMO_LAST_Y equ $00DC

; === Variable ===
; Name: PRES_DEMO_DIR
; Type: Variable
; Category: presentation
; Summary: Scripted demo direction.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dispatcher initializes this sentinel to $FF.
; === End ===
PRES_DEMO_DIR equ $00DD

; === Variable ===
; Name: PRES_DEMO_NEXT
; Type: Variable
; Category: presentation
; Summary: Demo route lookahead.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Owned by the demo phase while the low overlay is installed.
; === End ===
PRES_DEMO_NEXT equ $00DE
PRES_HOLD_COPY equ $80
PRES_HOLD_PUBLISH equ $81
PRES_HOLD_HYDRATE equ 3
PRES_HOLD_FINAL equ $81

; === Variable ===
; Name: FB_FRONT_ID
; Type: Variable
; Category: framebuffer
; Summary: Published framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: Lives next to BACK_ID so hydration can swap the owner pair with one word store.
; === End ===
FB_FRONT_ID equ $008F

; === Variable ===
; Name: FB_BACK_ID
; Type: Variable
; Category: framebuffer
; Summary: Hidden framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: The foreground uses it to select the drawing surface and its metadata.
; === End ===
FB_BACK_ID equ $0090

; === Workspace ===
; Name: PRESENTATION_PENDING_NAME
; Type: Workspace
; Category: presentation
; Summary: Pending high-score glyph workspace.
; Deep dive: screen-flow-and-intermissions
; Reads: Name field drawing and ranking record commit.
; Writes: Name-entry editor for the current ranking candidate.
; Side effects: None.
; Invariants: Seven name bytes follow the three score bytes when committed.
; === End ===
PRESENTATION_PENDING_NAME equ $AFDE

; === Variable ===
; Name: PRES_NAME_ROW
; Type: Variable
; Category: presentation
; Summary: Name grid row.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor bounds it to 0 through 8.
; === End ===
PRES_NAME_ROW equ $00DF

; === Variable ===
; Name: PRES_NAME_COL
; Type: Variable
; Category: presentation
; Summary: Name grid column.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor bounds it to 0 through 4.
; === End ===
PRES_NAME_COL equ $00E0

; === Variable ===
; Name: PRES_NAME_REPEAT
; Type: Variable
; Category: presentation
; Summary: Name-grid repeat countdown.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor reloads it to six for a new move.
; === End ===
PRES_NAME_REPEAT equ $00E1

; === Variable ===
; Name: PRES_NAME_LAST_DIR
; Type: Variable
; Category: presentation
; Summary: Previous name-grid direction.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor compares it before accepting repeats.
; === End ===
PRES_NAME_LAST_DIR equ $00E2

; === Variable ===
; Name: PRES_NAME_OWNER
; Type: Variable
; Category: presentation
; Summary: Name cursor underlay owner.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Zero selects A and nonzero selects B.
; === End ===
PRES_NAME_OWNER equ $00E3

; === Variable ===
; Name: PRES_NAME_PTR
; Type: Variable
; Category: presentation
; Summary: 16-bit ranking record or phase entry pointer.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The usage depends on the current presentation owner.
; === End ===
PRES_NAME_PTR equ $00E4

; === Variable ===
; Name: PRES_NAME_TILE
; Type: Variable
; Category: presentation
; Summary: Pending name glyph temporary.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The dormant editor saves the chosen glyph while indexing the name array.
; === End ===
PRES_NAME_TILE equ $00E6

; === Variable ===
; Name: PRES_NAME_FLAGS
; Type: Variable
; Category: presentation
; Summary: Name-entry flags.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Shares phase-owned direct-page storage with menu and other screens.
; === End ===
PRES_NAME_FLAGS equ $00E7

; === Variable ===
; Name: PRES_NAME_TIMER_PHASE
; Type: Variable
; Category: presentation
; Summary: Name countdown frame counter.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Resets when another timer box is due.
; === End ===
PRES_NAME_TIMER_PHASE equ $00E8

; === Variable ===
; Name: PRES_NAME_TIMER_BOX
; Type: Variable
; Category: presentation
; Summary: Next name countdown box index.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Reaching the generated box count triggers the timeout path.
; === End ===
PRES_NAME_TIMER_BOX equ $00E9

; === Workspace ===
; Name: PRES_CURSOR_SAVE_A
; Type: Workspace
; Category: presentation
; Summary: 128-byte cursor underlay for owner A.
; Deep dive: screen-flow-and-intermissions
; Reads: Disabled local cursor_restore for owner A.
; Writes: Initial and A-owner capture in the disabled local name editor.
; Side effects: None.
; Invariants: The disabled local name painter stores sixteen rows of eight bytes.
; === End ===
PRES_CURSOR_SAVE_A equ $A590

; === Workspace ===
; Name: PRES_CURSOR_SAVE_B
; Type: Workspace
; Category: presentation
; Summary: 128-byte cursor underlay for owner B.
; Deep dive: screen-flow-and-intermissions
; Reads: Disabled local cursor_restore for owner B.
; Writes: Initial and B-owner capture in the disabled local name editor.
; Side effects: None.
; Invariants: Keeps owner B restoration independent of A.
; === End ===
PRES_CURSOR_SAVE_B equ $A610
PRES_NAME_CL equ $FE
PRES_NAME_END equ $FD

presentation_module_end

        endc

        end
