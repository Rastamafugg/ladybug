; BUG-012 release-profile demo route director, copied to low RAM $0300.
; DOC-002 source-contract mirror begins. Canonical definitions:
; wiki/internal/implementation/routine-catalog.html
; DOC-002 source-contract mirror profile presentation Inputs: Presentation state, interval timer, input edges, current map, and the selected auxiliary profile
; DOC-002 source-contract mirror profile presentation Outputs: Updated presentation state and the dispatcher retain/release status when applicable
; DOC-002 source-contract mirror profile presentation Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile presentation Reads: Presentation direct-page state, cold payloads, authored map streams, and input state
; DOC-002 source-contract mirror profile presentation Writes: Presentation state, mapped BACK pixels, and presentation-owned persistent metadata
; DOC-002 source-contract mirror profile presentation Side effects: May retain the foreground interval or produce a complete presentation surface
; DOC-002 source-contract mirror profile presentation Invariants: Gameplay simulation begins only after release; hidden hydration may prepare initial-stage state and hold it unchanged until release; FRONT publication remains IRQ-owned
; DOC-002 source-contract mirror contract demo_runtime_tick profile=presentation: Advance the deterministic release-demo route at eligible semantic cells.
; DOC-002 source-contract mirror ends.

; The ranking variant carries both the banked phase helper and the low-RAM overlay.
; The assembler chooses one arm at a time. Shared state and callbacks form the interface between them.

        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_presentation.inc"
        include "ladybug_presentation_symbols.inc"

PAR5    equ $FFA5
PLAYER_DIR equ $0006
PLAYER_FACE equ $0007
PLAYER_STEP equ $0008
PLAYER_FB equ $000B
PLAYER_CELL_X equ $0009
PLAYER_CELL_Y equ $000A
TEST_X        equ $0010
TEST_Y        equ $0011
PLAYER_WANT equ $000F
PLAYER_MANUAL equ $0018

; === Variable ===
; Name: PRES_DEMO_ROUTE
; Type: Variable
; Category: Presentation state
; Summary: Next action index in the cold deterministic demo stream.
; Deep dive: screen-flow-and-intermissions
; Reads: Demo route tick.
; Writes: Demo route setup and tick.
; Side effects: None
; Invariants: Advances only once per newly accepted cell.
; === End ===
PRES_DEMO_ROUTE equ $00DA

; === Variable ===
; Name: PRES_DEMO_LAST_X
; Type: Variable
; Category: Presentation state
; Summary: Column of the last accepted scripted demo cell.
; Deep dive: screen-flow-and-intermissions
; Reads: Demo anchor check.
; Writes: Demo route tick.
; Side effects: None
; Invariants: Aliases the first byte of the Name Entry owner-A cursor pointer in a disjoint phase.
; === End ===
PRES_DEMO_LAST_X equ $00DB

; === Variable ===
; Name: PRES_DEMO_LAST_Y
; Type: Variable
; Category: Presentation state
; Summary: Row of the last accepted scripted demo cell.
; Deep dive: screen-flow-and-intermissions
; Reads: Demo anchor check.
; Writes: Demo route tick.
; Side effects: None
; Invariants: An unchanged aligned cell does not consume another command.
; === End ===
PRES_DEMO_LAST_Y equ $00DC

; === Variable ===
; Name: PRES_DEMO_DIR
; Type: Variable
; Category: Presentation state
; Summary: Turn or hold command to reassert while the demo is active.
; Deep dive: screen-flow-and-intermissions
; Reads: Demo route tick.
; Writes: Demo route tick.
; Side effects: None
; Invariants: $FF requests no direction after the stream expires.
; === End ===
PRES_DEMO_DIR equ $00DD

; === Variable ===
; Name: PRES_NAME_ROW
; Type: Variable
; Category: Presentation state
; Summary: Current logical Name Entry row.
; Deep dive: screen-flow-and-intermissions
; Reads: Name cursor movement.
; Writes: Name setup and cursor movement.
; Side effects: None
; Invariants: Tracks PLAYER_CELL_Y at the logical anchor.
; === End ===
PRES_NAME_ROW equ $00DF

; === Variable ===
; Name: PRES_NAME_COL
; Type: Variable
; Category: Presentation state
; Summary: Current logical Name Entry column.
; Deep dive: screen-flow-and-intermissions
; Reads: Name cursor movement.
; Writes: Name setup and cursor movement.
; Side effects: None
; Invariants: Tracks PLAYER_CELL_X at the logical anchor.
; === End ===
PRES_NAME_COL equ $00E0

; === Variable ===
; Name: PRES_NAME_REPEAT
; Type: Variable
; Category: Presentation state
; Summary: Phase-owned scratch for text or movement repeat state.
; Deep dive: screen-flow-and-intermissions
; Reads: Name Entry and stage panel code.
; Writes: Name Entry and stage panel code.
; Side effects: None
; Invariants: Shares $E1 with PRES_TICK_PHASE and menu dirty state across disjoint uses.
; === End ===
PRES_NAME_REPEAT equ $00E1

; === Variable ===
; Name: PRES_NAME_LAST_DIR
; Type: Variable
; Category: Presentation state
; Summary: Legacy direction history in the Name Entry scratch range.
; Deep dive: screen-flow-and-intermissions
; Reads: Legacy presentation code where enabled.
; Writes: Legacy presentation code where enabled.
; Side effects: None
; Invariants: Shares $E2 with the Name Entry completion flag.
; === End ===
PRES_NAME_LAST_DIR equ $00E2

; === Variable ===
; Name: PRES_TICK_PHASE
; Type: Variable
; Category: Presentation state
; Summary: Name Entry timer tile update and cue phase.
; Deep dive: screen-flow-and-intermissions
; Reads: Banked high-score phase tick.
; Writes: High-score setup and timer tick.
; Side effects: None
; Invariants: Values $80 and $81 identify the two framebuffer update passes.
; === End ===
PRES_TICK_PHASE equ $00E1

; === Variable ===
; Name: PRES_NAME_FLAGS
; Type: Variable
; Category: Presentation state
; Summary: Name Entry completion and audio-wait state.
; Deep dive: screen-flow-and-intermissions
; Reads: High-score phase tick.
; Writes: Name setup, cursor action, and completion path.
; Side effects: None
; Invariants: A nonzero flag leaves ordinary name movement.
; === End ===
PRES_NAME_FLAGS equ $00E2

; === Variable ===
; Name: PRES_NAME_TIMER_PHASE
; Type: Variable
; Category: Presentation state
; Summary: Timer subcounter, reused for a logo phase and temporary score painter state.
; Deep dive: screen-flow-and-intermissions
; Reads: Timer tick and logo painter.
; Writes: Timer and logo phases, or a bracketed score draw.
; Side effects: None
; Invariants: The active screen determines the interpretation.
; === End ===
PRES_NAME_TIMER_PHASE equ $00E8

; === Variable ===
; Name: PRES_NAME_TIMER_BOX
; Type: Variable
; Category: Presentation state
; Summary: Next name timer tile index or current logo record index.
; Deep dive: screen-flow-and-intermissions
; Reads: Timer tile or logo painter.
; Writes: Timer and logo dispatch.
; Side effects: None
; Invariants: The active transaction supplies the matching record bounds.
; === End ===
PRES_NAME_TIMER_BOX equ $00E9

; === Variable ===
; Name: PRES_NAME_OWNER
; Type: Variable
; Category: Framebuffer owner state
; Summary: Owner index for cursor restoration, reused as a logo phase cache.
; Deep dive: framebuffer-publication
; Reads: Name cursor painters or logo tick.
; Writes: Name frame setup or logo tick.
; Side effects: None
; Invariants: Name Entry initializes the byte before interpreting it as an owner index.
; === End ===
PRES_NAME_OWNER equ $00E3

; === Workspace ===
; Name: PRES_NAME_PTR
; Type: Workspace
; Category: Presentation scratch
; Summary: Scratch word for a page-$24 continuation or a temporary record pointer.
; Deep dive: screen-flow-and-intermissions
; Reads: Resident return gateway and name painters.
; Writes: Banked callbacks and local ranking painter.
; Side effects: None
; Invariants: A gateway continuation must stay valid until the banked return.
; === End ===
PRES_NAME_PTR equ $00E4

; === Variable ===
; Name: PRES_NAME_TILE
; Type: Variable
; Category: Presentation state
; Summary: Last inspected action glyph or direction scratch.
; Deep dive: screen-flow-and-intermissions
; Reads: Name action and edge probe code.
; Writes: Name action and edge probe code.
; Side effects: None
; Invariants: Shares $E6 with PRES_NAME_DIR during movement-related uses.
; === End ===
PRES_NAME_TILE equ $00E6

; === Variable ===
; Name: PRES_HS_READY
; Type: Variable
; Category: Ranking state
; Summary: Session flag indicating that the nine ranking rows have been seeded.
; Deep dive: scores-turns-and-pause
; Reads: Ranking setup and painters.
; Writes: Initialization code.
; Side effects: None
; Invariants: Set after the last record is completely written.
; === End ===
PRES_HS_READY equ $00E7
; High-score test only: demo-route scratch bytes hold the two owner-local
; cursor destinations; the name tile byte holds the latched move direction.
; === Workspace ===
; Name: PRES_NAME_PTR_A
; Type: Workspace
; Category: Framebuffer owner state
; Summary: Saved cursor destination for framebuffer owner A.
; Deep dive: framebuffer-publication
; Reads: Cursor background restore.
; Writes: Initial capture and owner A redraw.
; Side effects: None
; Invariants: Phase-aliases demo route scratch and is valid for Name Entry.
; === End ===
PRES_NAME_PTR_A equ $00DA

; === Workspace ===
; Name: PRES_NAME_PTR_B
; Type: Workspace
; Category: Framebuffer owner state
; Summary: Saved cursor destination for framebuffer owner B.
; Deep dive: framebuffer-publication
; Reads: Cursor background restore.
; Writes: Initial capture and owner B redraw.
; Side effects: None
; Invariants: Phase-aliases demo route scratch and is valid for Name Entry.
; === End ===
PRES_NAME_PTR_B equ $00DC

; === Variable ===
; Name: PRES_NAME_STEPS
; Type: Variable
; Category: Presentation state
; Summary: Number of framebuffer steps remaining until the next name cell.
; Deep dive: screen-flow-and-intermissions
; Reads: Name tick and advance.
; Writes: Name cursor setup, reversal, and movement.
; Side effects: None
; Invariants: A zero count is an aligned cursor anchor.
; === End ===
PRES_NAME_STEPS equ $00DE

; === Variable ===
; Name: PRES_NAME_DIR
; Type: Variable
; Category: Presentation state
; Summary: Direction scratch for Name Entry movement.
; Deep dive: screen-flow-and-intermissions
; Reads: Name Entry cursor code where enabled.
; Writes: Name Entry cursor code where enabled.
; Side effects: None
; Invariants: Shares $E6 with PRES_NAME_TILE.
; === End ===
PRES_NAME_DIR equ $00E6

; === Variable ===
; Name: PRES_MODE
; Type: Variable
; Category: Presentation state
; Summary: Current presentation dispatcher mode.
; Deep dive: screen-flow-and-intermissions
; Reads: Name Entry, logo, and menu dispatch.
; Writes: Presentation screen and phase controller.
; Side effects: None
; Invariants: Mode and authored screen ID describe separate aspects of the current presentation.
; === End ===
PRES_MODE equ $00A5

; === Variable ===
; Name: PRES_SCREEN
; Type: Variable
; Category: Presentation state
; Summary: Current authored presentation map ID.
; Deep dive: screen-flow-and-intermissions
; Reads: Panel, menu, and clock dispatch.
; Writes: Presentation screen transitions.
; Side effects: None
; Invariants: The map ID determines ownership of reused scratch.
; === End ===
PRES_SCREEN equ $00A6

; === Workspace ===
; Name: PRES_IN
; Type: Workspace
; Category: Presentation scratch
; Summary: Shared presentation scratch address for input or copy state.
; Deep dive: screen-flow-and-intermissions
; Reads: Presentation paths that own the scratch window.
; Writes: Current presentation scratch owner.
; Side effects: None
; Invariants: Its interpretation follows the active presentation operation.
; === End ===
PRES_IN equ $00B5

; === Workspace ===
; Name: PRES_OUT
; Type: Workspace
; Category: Presentation scratch
; Summary: Shared presentation scratch address for output or copy state.
; Deep dive: screen-flow-and-intermissions
; Reads: Presentation paths that own the scratch window.
; Writes: Current presentation scratch owner.
; Side effects: None
; Invariants: Its interpretation follows the active presentation operation.
; === End ===
PRES_OUT equ $00B7

; === Workspace ===
; Name: PRES_TMP_H
; Type: Workspace
; Category: Presentation scratch
; Summary: First byte of phase-local presentation scratch.
; Deep dive: screen-flow-and-intermissions
; Reads: Timer, ranking and panel code.
; Writes: Those phases' formatters and handoffs.
; Side effects: None
; Invariants: Interpret according to the active operation, such as timer tile index or stage.
; === End ===
PRES_TMP_H equ $00C2

; === Workspace ===
; Name: PRES_TMP_M
; Type: Workspace
; Category: Presentation scratch
; Summary: Second byte of phase-local presentation scratch.
; Deep dive: screen-flow-and-intermissions
; Reads: Stage number and text formatters.
; Writes: Stage number and text formatters.
; Side effects: None
; Invariants: Shares the temporary record with PRES_TMP_H and PRES_TMP_L.
; === End ===
PRES_TMP_M equ $00C3

; === Workspace ===
; Name: PRES_TMP_L
; Type: Workspace
; Category: Presentation scratch
; Summary: Third byte of phase-local presentation scratch.
; Deep dive: screen-flow-and-intermissions
; Reads: Stage panel renderer.
; Writes: Stage panel renderer.
; Side effects: None
; Invariants: Holds a count for the active glyph or text operation.
; === End ===
PRES_TMP_L equ $00C4

; === Variable ===
; Name: PRES_INSERT
; Type: Variable
; Category: Ranking state
; Summary: Zero-based pending insertion rank.
; Deep dive: scores-turns-and-pause
; Reads: Name Entry displays, qualifier, and committer.
; Writes: High Score qualification.
; Side effects: None
; Invariants: $FF denotes an unqualified score.
; === End ===
PRES_INSERT equ $00C9

; === Variable ===
; Name: PRES_NAME_LEN
; Type: Variable
; Category: Ranking state
; Summary: Count of glyphs entered so far.
; Deep dive: scores-turns-and-pause
; Reads: Name Entry action handler.
; Writes: Name setup and letter or clear actions.
; Side effects: None
; Invariants: Range is zero through seven.
; === End ===
PRES_NAME_LEN equ $00CB

; === Variable ===
; Name: PRES_SCORE_H
; Type: Variable
; Category: Ranking state
; Summary: Most significant packed-decimal byte of the pending score.
; Deep dive: scores-turns-and-pause
; Reads: Qualification, ranking commit, and score painters.
; Writes: Name preparation.
; Side effects: None
; Invariants: First byte of a contiguous three-byte score.
; === End ===
PRES_SCORE_H equ $00BF

; === Variable ===
; Name: PRES_SCORE_M
; Type: Variable
; Category: Ranking state
; Summary: Middle packed-decimal byte of the pending score.
; Deep dive: scores-turns-and-pause
; Reads: Qualification, ranking commit, and score painters.
; Writes: Name preparation.
; Side effects: None
; Invariants: Second byte of a contiguous three-byte score.
; === End ===
PRES_SCORE_M equ $00C0

; === Variable ===
; Name: PRES_SCORE_L
; Type: Variable
; Category: Ranking state
; Summary: Least significant packed-decimal byte of the pending score.
; Deep dive: scores-turns-and-pause
; Reads: Qualification, ranking commit, and score painters.
; Writes: Name preparation.
; Side effects: None
; Invariants: Third byte of a contiguous three-byte score.
; === End ===
PRES_SCORE_L equ $00C1

; === Variable ===
; Name: PRES_TIMER
; Type: Variable
; Category: Presentation state
; Summary: Presentation interval counter.
; Deep dive: screen-flow-and-intermissions
; Reads: Automatic rotation and high-score handlers.
; Writes: Presentation controller and eligible helper ticks.
; Side effects: None
; Invariants: The logo clock derives phase separately from IRQ-owned FRAMES.
; === End ===
PRES_TIMER equ $00B0

; === Workspace ===
; Name: PRES_HIGHSCORE_BASE
; Type: Workspace
; Category: Banked ranking memory
; Summary: Nine session ranking records through the page-$34 PAR5 window.
; Deep dive: scores-turns-and-pause
; Reads: Low-RAM qualifier and ranking painters.
; Writes: Ranking initialization and commit paths.
; Side effects: None
; Invariants: A record has three score bytes followed by seven glyphs.
; === End ===
PRES_HIGHSCORE_BASE equ $AF84

; === Workspace ===
; Name: PRES_PENDING_NAME
; Type: Workspace
; Category: Banked ranking memory
; Summary: Seven pending Name Entry glyphs through the page-$34 PAR5 window.
; Deep dive: scores-turns-and-pause
; Reads: Name-field painter and Name Entry action handler.
; Writes: Name preparation and letter or clear actions.
; Side effects: None
; Invariants: Unused cells are padded with the authored black tile.
; === End ===
PRES_PENDING_NAME equ $AFDE
; The page-$24 helper executes through PAR5, so page-$34 score state uses a
; temporary PAR4 alias instead of dereferencing the helper's own window.
; === Workspace ===
; Name: PRES_HIGHSCORE_ALIAS
; Type: Workspace
; Category: Banked ranking memory
; Summary: PAR4 alias of the page-$34 ranking records for code executing through PAR5.
; Deep dive: scores-turns-and-pause
; Reads: Banked qualifier and table committer.
; Writes: Rank initialization and commit through PAR4.
; Side effects: None
; Invariants: Same physical bytes as PRES_HIGHSCORE_BASE with page $34 mapped through PAR4.
; === End ===
PRES_HIGHSCORE_ALIAS equ $8F84

; === Workspace ===
; Name: PRES_PENDING_NAME_ALIAS
; Type: Workspace
; Category: Banked ranking memory
; Summary: PAR4 alias of the pending name for the page-$24 commit helper.
; Deep dive: scores-turns-and-pause
; Reads: Banked rank committer.
; Writes: Banked name preparation.
; Side effects: None
; Invariants: Same physical bytes as PRES_PENDING_NAME with page $34 mapped through PAR4.
; === End ===
PRES_PENDING_NAME_ALIAS equ $8FDE

; === Workspace ===
; Name: PRES_CURSOR_SAVE_A
; Type: Workspace
; Category: Framebuffer owner state
; Summary: Contiguous cursor background for framebuffer owner A.
; Deep dive: framebuffer-publication
; Reads: restore_cursor.
; Writes: Initial capture and owner A recapture.
; Side effects: None
; Invariants: 128 bytes represent eight bytes by sixteen scanlines.
; === End ===
PRES_CURSOR_SAVE_A equ $A590

; === Workspace ===
; Name: PRES_CURSOR_SAVE_B
; Type: Workspace
; Category: Framebuffer owner state
; Summary: Contiguous cursor background for framebuffer owner B.
; Deep dive: framebuffer-publication
; Reads: restore_cursor.
; Writes: Initial copy and owner B recapture.
; Side effects: None
; Invariants: 128 bytes represent eight bytes by sixteen scanlines.
; === End ===
PRES_CURSOR_SAVE_B equ $A610
PRES_NAME_CL equ $FE
PRES_NAME_END equ $FD
PRES_HS_BLACK equ PRESENTATION_NAME_ENTRY_BLACK_TILE
PRESENTATION_GAMEPLAY_TILES equ $E3D0
MODE_LOAD equ 1
MODE_GAMEOVER equ 7
MODE_NAME equ 8
MAP_HIGH_SCORE equ PRESENTATION_MAP_HIGH_SCORE
MAP_ENTER_HIGH_SCORE equ PRESENTATION_MAP_ENTER_HIGH_SCORE
DIR_N equ 0
DIR_E equ 1
DIR_S equ 2
DIR_W equ 3
DIR_NONE equ $FF

; === Variable ===
; Name: FB_BACK_ID
; Type: Variable
; Category: Framebuffer owner state
; Summary: Current BACK owner index.
; Deep dive: framebuffer-publication
; Reads: Name, menu, and logo painters.
; Writes: Framebuffer ownership routines.
; Side effects: None
; Invariants: Index selects the A or B owner record.
; === End ===
FB_BACK_ID equ $0090

; === Variable ===
; Name: FB_PENDING
; Type: Variable
; Category: Framebuffer owner state
; Summary: Pending framebuffer publication request.
; Deep dive: framebuffer-publication
; Reads: Presentation, logo, and menu hold guards.
; Writes: Framebuffer request and IRQ publication code.
; Side effects: None
; Invariants: Presentation waits while a submitted BACK is awaiting publication.
; === End ===
FB_PENDING equ $0091

; === Variable ===
; Name: FB_RENDER_ACTIVE
; Type: Variable
; Category: Framebuffer owner state
; Summary: Flag for a foreground render transaction in progress.
; Deep dive: framebuffer-publication
; Reads: Automatic wake guard.
; Writes: Framebuffer prepare and finish paths.
; Side effects: None
; Invariants: A wake transition waits for active rendering to finish.
; === End ===
FB_RENDER_ACTIVE equ $0098

; === Variable ===
; Name: PRES_HOLD_STATE
; Type: Variable
; Category: Presentation state
; Summary: Owner handoff state for a presentation interval.
; Deep dive: screen-flow-and-intermissions
; Reads: Menu wake and Name Entry dispatch.
; Writes: Presentation controller and hold retirement paths.
; Side effects: None
; Invariants: A final hold can be retired once publication permits.
; === End ===
PRES_HOLD_STATE equ $00D4
PRES_HOLD_FINAL equ $81
PAR1 equ $FFA1
PAR2 equ $FFA2
PAR3 equ $FFA3
PAR4 equ $FFA4
JOY_DIR equ $0005
FRAMES equ $0002
PRES_MODULE_DRAW equ $0821
PRES_MAIN_PLAYER_DRAW equ $0812
PLAYER_ANIM equ $004F
PLAYER_ANIM_TIMER equ $0050

        ifne    HIGHSCORE_PHASE_HELPER

; Page-$23 high-score helper.  It remains mapped only while the low-RAM
; high-score owner calls it.  All calls that may change PAR5 return through
; presentation_page24_resume in resident code.
SND_DATA equ $FF41

        org     HIGHSCORE_PHASE_HELPER_ADDRESS

; === Subroutine ===
; Name: highscore_phase_tick
; Type: Subroutine
; Category: Presentation
; Summary: Run the Game Over or Name Entry phase and apply timer changes to both framebuffer owners.
;   The build binds HIGHSCORE_PHASE_HELPER_ADDRESS to this entry.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: A=0 allows the low-RAM Name Entry motion path. A=1 retains the interval.
; Clobbers: A, B, X, Y, U, CC
; Reads: Presentation screen and mode, name completion and timer state, pending publication, and
;   timer tile records.
; Writes: Presentation timer state, continuation pointer, and one timer tile per prepared owner.
; Side effects: May call back through resident code, change screens, or commit a name.
; Invariants: A persistent timer change reaches both owners before the box index advances.
; Other entry points:
;   highscore_after_prepare - resident prepare has mapped BACK. PRES_TMP_H selects the timer tile
;   highscore_after_tile - resident tile callback has returned. Clear A to release name movement
;   highscore_after_name_start - the resident screen-start callback has returned. Retain the interval
;   highscore_after_highscore_start - the resident leaderboard start callback has returned. Retain the interval
; === End ===
highscore_phase_tick
        lda     PRES_MODE ; Read pres mode into A.
        cmpa    #MODE_GAMEOVER ; Compare A with MODE_GAMEOVER to set branch flags.
        lbeq    highscore_gameover_tick ; Branch to highscore_gameover_tick if A equals MODE_GAMEOVER.
        tst     PRES_NAME_FLAGS ; Set N and Z from pres name flags.
        lbne    highscore_commit_done ; Branch to highscore_commit_done when pres name flags is nonzero.
        lda     PRES_TICK_PHASE ; Read name timer transaction phase into A.
        lbmi    highscore_timer_owner ; Branch to highscore_timer_owner on negative.
        tsta ; Set N and Z from A.
        beq     highscore_timer_frame ; Branch to highscore_timer_frame when A is zero.
        dec     PRES_TICK_PHASE ; Decrement name timer transaction phase and update N and Z.
        lda     PRES_TICK_PHASE ; Read name timer transaction phase into A.
        cmpa    #2 ; Compare A with 2 to set branch flags.
        lbeq    highscore_tick_second ; Branch to highscore_tick_second if A equals 2.
        tsta ; Set N and Z from A.
        bne     highscore_timer_frame ; Branch to highscore_timer_frame when A is nonzero.
        lda     #$9F ; Use $9F in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
highscore_timer_frame
        inc     PRES_NAME_TIMER_PHASE ; Increment pres name timer phase and update N and Z.
        lda     PRES_NAME_TIMER_PHASE ; Read pres name timer phase into A.
        cmpa    #PRESENTATION_NAME_ENTRY_TIMER_FRAMES ; Compare A with PRESENTATION_NAME_ENTRY_TIMER_FRAMES to set branch flags.
        lblo    highscore_phase_hold ; Branch to highscore_phase_hold if A is below PRESENTATION_NAME_ENTRY_TIMER_FRAMES.
        clr     PRES_NAME_TIMER_PHASE ; Clear pres name timer phase and set Z.
        lda     PRES_NAME_TIMER_BOX ; Read pres name timer box into A.
        cmpa    #PRESENTATION_NAME_ENTRY_TIMER_COUNT ; Compare A with PRESENTATION_NAME_ENTRY_TIMER_COUNT to set branch flags.
        lbhs    highscore_commit_done ; Branch to highscore_commit_done if A is at least PRESENTATION_NAME_ENTRY_TIMER_COUNT.
        lda     #$80 ; Mark the first owner pass of this timer tile.
        sta     PRES_TICK_PHASE ; Store A in name timer transaction phase.
; Store the timer index across the BACK prepare callback. The stacked resident gateway remaps this helper and jumps to the saved continuation.
highscore_timer_prepare
        lda     PRES_NAME_TIMER_BOX ; Read pres name timer box into A.
        sta     PRES_TMP_H ; Store A in first presentation scratch byte.
        ldd     #highscore_after_prepare ; Use highscore_after_prepare in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        jmp     PRES_MAIN_FB_PREPARE ; Prepare BACK in the resident framebuffer owner.

highscore_after_prepare
; Use the timer index to select the authored destination and its tile source in the active helper variant.
highscore_timer_draw
        lda     PRES_TMP_H ; Read first presentation scratch byte into A.
        ldb     #PRESENTATION_NAME_ENTRY_TIMER_RECORD_BYTES ; Use PRESENTATION_NAME_ENTRY_TIMER_RECORD_BYTES in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        ldx     #highscore_timer_records ; Point X at highscore timer records.
        leax    d,x ; Advance X to X indexed by D.
        ldd     ,x ; Load D from X.
        tfr     d,y ; Use the computed address or offset in D as the Y pointer.
        ldd     #highscore_after_tile ; Use highscore_after_tile in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        ldd     2,x ; Load D from X plus 2.
        jmp     PRES_MODULE_DRAW_RAW_TILE ; Draw one tile from a logical cold-payload offset.

; Raw lwasm output concatenates discontinuous ORG regions instead of emitting
; their address gap.  Materialize this reserved continuation window so every
; absolute helper label retains the same file offset after loading at $AC40.
; === Workspace ===
; Name: highscore_phase_helper_gap
; Type: Workspace
; Category: Presentation scratch
; Summary: Explicit padding between the helper prefix and fixed continuation.
; Deep dive: screen-flow-and-intermissions
; Reads: Image packer and loader use the emitted span.
; Writes: Assembler reserves the span.
; Side effects: None
; Invariants: Preserves raw binary offsets at the configured continuation address.
; === End ===
highscore_phase_helper_gap
        rmb     HIGHSCORE_PHASE_HELPER_RESUME-*
highscore_after_tile
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.

; A timer tile is persistent state.  Apply it to the current BACK, allow the
; low-RAM name renderer to close and publish every dynamic layer, wait for the
; IRQ owner swap, then repeat the same one-tile transaction for the other
; owner.  $80 is first-owner published; $81 is second-owner published.
highscore_timer_owner
        inc     PRES_NAME_TIMER_PHASE ; Increment pres name timer phase and update N and Z.
        tst     FB_PENDING ; Set N and Z from pending publication flag.
        bne     highscore_phase_busy ; Branch to highscore_phase_busy when pending publication flag is nonzero.
        cmpa    #$80 ; Compare A with $80 to set branch flags.
        bne     highscore_timer_complete ; Branch to highscore_timer_complete if A differs from $80.
        inc     PRES_TICK_PHASE ; Increment name timer transaction phase and update N and Z.
        lbra    highscore_timer_prepare ; Continue at highscore_timer_prepare.
highscore_timer_complete
        inc     PRES_NAME_TIMER_BOX ; Increment pres name timer box and update N and Z.
        lda     #4 ; Use 4 in A.
        sta     PRES_TICK_PHASE ; Store A in name timer transaction phase.
        lda     #$86 ; Use $86 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     #$35 ; Use $35 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     #$91 ; Use $91 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     PRES_NAME_TIMER_BOX ; Read pres name timer box into A.
        cmpa    #PRESENTATION_NAME_ENTRY_TIMER_COUNT ; Compare A with PRESENTATION_NAME_ENTRY_TIMER_COUNT to set branch flags.
        bhs     highscore_commit_done ; Branch to highscore_commit_done if A is at least PRESENTATION_NAME_ENTRY_TIMER_COUNT.
highscore_phase_hold
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.
highscore_phase_busy
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.

highscore_tick_second
        lda     #$8A ; Use $8A in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     #$23 ; Use $23 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     #$92 ; Use $92 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lbra    highscore_timer_frame ; Continue at highscore_timer_frame.

; After acceptance or timeout, commit if qualified and hand off to the next Name Entry or ranking screen. The complete profile first gives acceptance audio time to finish.
highscore_commit_done
        lbsr    highscore_commit_name ; Insert the pending score and name, shifting records from the bottom toward the insertion point.
        ldd     #highscore_after_highscore_start ; Use highscore_after_highscore_start in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        lda     #MAP_HIGH_SCORE ; Use MAP_HIGH_SCORE in A.
        jmp     PRES_MODULE_START_SCREEN ; Start loading the selected presentation map.
highscore_after_highscore_start
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.

; Count the 180-tick Game Over dwell before choosing the next screen.
highscore_gameover_tick
        ldd     PRES_TIMER ; Read pres timer into D.
        addd    #1 ; Add 1 to D.
        std     PRES_TIMER ; Store D in pres timer.
        cmpd    #180 ; Compare D with 180 to set branch flags.
        blo     highscore_phase_hold ; Branch to highscore_phase_hold if D is below 180.
        lbsr    highscore_prepare_name ; Initialize the ranking records if needed, qualify the live score, and reset pending name state.
        lda     PRES_INSERT ; Read pending insertion rank into A.
        cmpa    #$FF ; Compare A with $FF to set branch flags.
        lbeq    highscore_commit_done ; Branch to highscore_commit_done if A equals $FF.
        ldd     #highscore_after_name_start ; Use highscore_after_name_start in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        lda     #MAP_ENTER_HIGH_SCORE ; Use MAP_ENTER_HIGH_SCORE in A.
        jmp     PRES_MODULE_START_SCREEN ; Start loading the selected presentation map.
highscore_after_name_start
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.

; === Subroutine ===
; Name: highscore_prepare_name
; Type: Subroutine
; Category: Scores and turns
; Summary: Initialize the ranking records if needed, qualify the live score, and reset pending name
;   state.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: PRES_INSERT=rank index 0 to 8, or $FF if the score misses.
; Clobbers: A, B, X, Y, U. CC is restored on the PAR4 alias path.
; Reads: Three-byte packed-decimal score, ranking readiness and rows, and default glyphs.
; Writes: Ranking seed data when needed, pending score and name, cursor state, and timer scratch.
; Side effects: Temporarily maps page $34 through PAR4 with IRQ masked on the banked path.
; Invariants: Ranks compare most significant byte first. This version requires a strictly greater score.
; Other entry points: None
; === End ===
highscore_prepare_name
        pshs    cc ; Save the interrupt masks and condition flags before taking the mapping.
        orcc    #$10 ; Mask IRQ while the hardware window or shared state is borrowed.
        lda     PAR4 ; Read GIME PAR4 page register into A.
        pshs    a ; Save A on the system stack.
        lda     #$34 ; Borrow PAR4 as an alias for state on physical page $34.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        tst     PRES_HS_READY ; Set N and Z from ranking initialization flag.
        bne     highscore_prepare_ready ; Branch to highscore_prepare_ready when ranking initialization flag is nonzero.
        ldu     #PRES_HIGHSCORE_ALIAS ; Point U at pres highscore alias.
        lda     #9 ; Use 9 in A.
highscore_prepare_row
        sta     ,u+ ; Store A in U with postincrement by 1.
        clr     ,u+ ; Clear U with postincrement by 1 and set Z.
        clr     ,u+ ; Clear U with postincrement by 1 and set Z.
        pshs    a ; Save A on the system stack.
        ldx     #highscore_default_name_data ; Point X at highscore default name data.
        ldy     #7 ; Point Y at 7.
highscore_prepare_default
        lda     ,x+ ; Read the current source element into A and advance X.
        sta     ,u+ ; Store A in U with postincrement by 1.
        leay    -1,y ; Count down the remaining rows or bytes in Y and set Z when exhausted.
        bne     highscore_prepare_default ; Branch to highscore_prepare_default on nonzero.
        puls    a ; Restore A from the system stack.
        deca ; Decrement A and update N and Z.
        bne     highscore_prepare_row ; Branch to highscore_prepare_row when A is nonzero.
        inc     PRES_HS_READY ; Increment ranking initialization flag and update N and Z.
; Reset timer flags before filling the pending score and cursor state. The score source depends on the assembly profile.
highscore_prepare_ready
        clr     PRES_NAME_FLAGS ; Clear pres name flags and set Z.
        clr     PRES_TICK_PHASE ; Clear name timer transaction phase and set Z.
        clr     PRES_NAME_TIMER_PHASE ; Clear pres name timer phase and set Z.
        clr     PRES_NAME_TIMER_BOX ; Clear pres name timer box and set Z.
        ldd     $001D           ; actual packed-BCD gameplay score
        std     PRES_SCORE_H ; Store D in high pending score byte.
        lda     $001F ; Read $001F into A.
        sta     PRES_SCORE_L ; Store A in low pending score byte.
        lda     #$FF ; Default to an unqualified score until an eligible rank is found.
        sta     PRES_INSERT ; Store A in pending insertion rank.
        ldx     #PRES_HIGHSCORE_ALIAS ; Point X at pres highscore alias.
        clrb ; Clear B and set Z.
highscore_qualify_loop
        lda     PRES_SCORE_H ; Read high pending score byte into A.
        cmpa    ,x ; Compare A with memory at X to set branch flags.
        bhi     highscore_qualify_found ; Branch to highscore_qualify_found if A is above memory at X.
        blo     highscore_qualify_next ; Branch to highscore_qualify_next on unsigned lower.
        lda     PRES_SCORE_M ; Read middle pending score byte into A.
        cmpa    1,x ; Compare A with memory at X plus 1 to set branch flags.
        bhi     highscore_qualify_found ; Branch to highscore_qualify_found if A is above memory at X plus 1.
        blo     highscore_qualify_next ; Branch to highscore_qualify_next on unsigned lower.
        lda     PRES_SCORE_L ; Read low pending score byte into A.
        cmpa    2,x ; Compare A with memory at X plus 2 to set branch flags.
        bhi     highscore_qualify_found ; Branch to highscore_qualify_found if A is above memory at X plus 2.
highscore_qualify_next
        leax    10,x ; Advance X to X plus 10.
        incb ; Increment B and update N and Z.
        cmpb    #9 ; Compare B with 9 to set branch flags.
        blo     highscore_qualify_loop ; Branch to highscore_qualify_loop if B is below 9.
        bra     highscore_qualify_done ; Continue at highscore_qualify_done.
highscore_qualify_found
        stb     PRES_INSERT ; Store B in pending insertion rank.
highscore_qualify_done
        clr     PRES_NAME_LEN ; Clear pres name len and set Z.
        lda     #19 ; Use 19 in A.
        sta     PRES_NAME_COL ; Store A in pres name col.
        sta     PLAYER_CELL_X ; Store A in player cell column.
        lda     #22 ; Use 22 in A.
        sta     PRES_NAME_ROW ; Store A in pres name row.
        sta     PLAYER_CELL_Y ; Store A in player cell row.
        lda     #DIR_NONE ; Use DIR_NONE in A.
        sta     PLAYER_DIR ; Store A in active motion direction.
        sta     PLAYER_WANT ; Store A in queued turn direction.
        lda     #DIR_N ; Use DIR_N in A.
        sta     PLAYER_FACE ; Store A in facing direction.
        clr     PLAYER_ANIM ; Clear cursor animation frame and set Z.
        clr     PRES_NAME_STEPS ; Clear remaining cursor steps and set Z.
        clr     $56             ; gameplay-compatible late-turn state
        lda     #8 ; Use 8 in A.
        sta     PLAYER_ANIM_TIMER ; Store A in animation countdown.
        ldx     #PRES_PENDING_NAME_ALIAS ; Point X at pres pending name alias.
        lda     #PRES_HS_BLACK ; Use PRES_HS_BLACK in A.
        ldb     #7 ; Use 7 in B.
highscore_prepare_blank
        sta     ,x+ ; Store A in X with postincrement by 1.
        decb ; Decrement B and update N and Z.
        bne     highscore_prepare_blank ; Branch to highscore_prepare_blank when B is nonzero.
        puls    a ; Restore A from the system stack.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        puls    cc ; Restore CC from the system stack.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: highscore_commit_name
; Type: Subroutine
; Category: Scores and turns
; Summary: Insert the pending score and name, shifting records from the bottom toward the insertion
;   point.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, U and any resident TOP refresh clobbers.
; Reads: Insertion index, pending score and seven glyphs, and existing rank records.
; Writes: Ranking rows and, on the complete path, the resident TOP score.
; Side effects: For a qualifying insertion, borrows PAR4 with IRQ masked, then restores both.
; Invariants: A $FF insertion index leaves the table untouched. Bottom-up copying protects overlapping
;   source rows.
; Other entry points: None
; === End ===
highscore_commit_name
        lda     PRES_INSERT ; Read pending insertion rank into A.
        cmpa    #$FF ; Compare A with $FF to set branch flags.
        beq     highscore_commit_return ; Branch to highscore_commit_return if A equals $FF.
        pshs    cc ; Save the interrupt masks and condition flags before taking the mapping.
        orcc    #$10 ; Mask IRQ while the hardware window or shared state is borrowed.
        lda     PAR4 ; Read GIME PAR4 page register into A.
        pshs    a ; Save A on the system stack.
        lda     #$34 ; Borrow PAR4 as an alias for state on physical page $34.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        lda     #7 ; Use 7 in A.
        sta     PRES_TMP_H ; Store A in first presentation scratch byte.
        ldx     #PRES_HIGHSCORE_ALIAS+70 ; Point X at PRES_HIGHSCORE_ALIAS+70.
        ldu     #PRES_HIGHSCORE_ALIAS+80 ; Point U at PRES_HIGHSCORE_ALIAS+80.
; Move complete ten-byte records from the bottom upward before writing the incoming score and name.
highscore_commit_shift
        lda     PRES_TMP_H ; Read first presentation scratch byte into A.
        bmi     highscore_commit_write ; Branch to highscore_commit_write on negative.
        cmpa    PRES_INSERT ; Compare A with memory at pending insertion rank to set branch flags.
        blo     highscore_commit_write ; Branch to highscore_commit_write if A is below memory at pending insertion rank.
        ldb     #10 ; Use 10 in B.
highscore_commit_record
        lda     ,x+ ; Read the current source element into A and advance X.
        sta     ,u+ ; Store A in U with postincrement by 1.
        decb ; Decrement B and update N and Z.
        bne     highscore_commit_record ; Branch to highscore_commit_record when B is nonzero.
        leax    -20,x ; Advance X to X plus -20.
        leau    -20,u ; Advance U to U plus -20.
        dec     PRES_TMP_H ; Decrement first presentation scratch byte and update N and Z.
        bra     highscore_commit_shift ; Continue at highscore_commit_shift.
; Convert the rank index to a row pointer. Write the score ahead of the complete pending name.
highscore_commit_write
        ldx     #PRES_HIGHSCORE_ALIAS ; Point X at pres highscore alias.
        ldb     PRES_INSERT ; Read pending insertion rank into B.
highscore_commit_find
        beq     highscore_commit_score ; Branch to highscore_commit_score on zero.
        leax    10,x ; Advance X to X plus 10.
        decb ; Decrement B and update N and Z.
        bra     highscore_commit_find ; Continue at highscore_commit_find.
highscore_commit_score
        lda     PRES_SCORE_H ; Read high pending score byte into A.
        sta     ,x+ ; Store A in X with postincrement by 1.
        lda     PRES_SCORE_M ; Read middle pending score byte into A.
        sta     ,x+ ; Store A in X with postincrement by 1.
        lda     PRES_SCORE_L ; Read low pending score byte into A.
        sta     ,x+ ; Store A in X with postincrement by 1.
        ldu     #PRES_PENDING_NAME_ALIAS ; Point U at pres pending name alias.
        ldb     #7 ; Use 7 in B.
highscore_commit_name_loop
        lda     ,u+ ; Load A from U with postincrement by 1.
        sta     ,x+ ; Store A in X with postincrement by 1.
        decb ; Decrement B and update N and Z.
        bne     highscore_commit_name_loop ; Branch to highscore_commit_name_loop when B is nonzero.
        puls    a ; Restore A from the system stack.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        puls    cc ; Restore CC from the system stack.
highscore_commit_return
        rts ; Return to the address on the system stack.

; === Table ===
; Name: highscore_timer_records
; Type: Table
; Category: Authored display and input data
; Summary: Generated timer tile destinations and source identifiers in draw order.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Banked Name Entry timer draw.
; Writes: None
; Side effects: None
; Invariants: Record width follows PRESENTATION_NAME_ENTRY_TIMER_RECORD_BYTES and the selected tile
;   interface.
; === End ===
highscore_timer_records
        include "ladybug_presentation_timer_records.inc"

; === Table ===
; Name: highscore_default_name_data
; Type: Table
; Category: Authored display and input data
; Summary: Seven authored default ranking glyphs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Ranking initialization.
; Writes: None
; Side effects: None
; Invariants: Every seeded row receives the same seven glyphs.
; === End ===
highscore_default_name_data
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_0
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_1
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_2
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_3
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_4
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_5
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_6

        ifne    PRESENTATION_STAGE_PANEL_ENABLED
        include "ladybug_runtime_symbols.inc"
        rmb     $B080-*
; BUG-035: called during hidden level-start hydration, before publication.
; Uses the existing page-$24 helper and resident vegetable sprite/blitter.
; === Subroutine ===
; Name: stage_panel_draw
; Type: Subroutine
; Category: Presentation
; Summary: Paint the older Level Start panel in one pass after map hydration.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Screen and stage context, stage records, and vegetable graphics.
; Writes: Level Start text and sprite spans on BACK, and panel scratch.
; Side effects: Calls the local glyph painter and resident sprite blitter.
; Invariants: Only Level Start consumes this fixed helper entry.
; Other entry points: None
; === End ===
stage_panel_draw
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    #PRESENTATION_MAP_LEVEL_START ; Compare A with PRESENTATION_MAP_LEVEL_START to set branch flags.
        lbne    stage_panel_return ; Branch to stage_panel_return if A differs from PRESENTATION_MAP_LEVEL_START.
        lda     #1 ; Use 1 in A.
        ldb     $00A7          ; PRES_CONTEXT: next-stage retains current STAGE
        cmpb    #2 ; Compare B with 2 to set branch flags.
        bne     stage_panel_selected ; Branch to stage_panel_selected if B differs from 2.
        lda     $24 ; Read stage byte into A.
stage_panel_selected
        sta     PRES_TMP_H ; Store A in first presentation scratch byte.
        lda     #3 ; Use 3 in A.
        sta     $29 ; Store A in glyph colour.
        ldx     #$3458          ; PART number, column 22 row 4
        lbsr    stage_panel_number ; Draw a three-cell stage number with a blank hundreds cell when appropriate.
        lda     PRES_TMP_H ; Read first presentation scratch byte into A.
        bne     stage_panel_nonzero ; Branch to stage_panel_nonzero on nonzero.
        inca ; Increment A and update N and Z.
stage_panel_nonzero
        cmpa    #18 ; Compare A with 18 to set branch flags.
        bls     stage_panel_index ; Branch to stage_panel_index if A is at most 18.
        lda     #18 ; Use 18 in A.
stage_panel_index
        deca ; Decrement A and update N and Z.
        sta     PRES_TMP_H ; Store A in first presentation scratch byte.
        ldb     #20 ; Use 20 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        ldy     #stage_panel_records ; Point Y at stage_panel_records.
        leay    d,y ; Advance Y to Y indexed by D.
        lda     #2 ; Use 2 in A.
        sta     $29 ; Store A in glyph colour.
        ldx     #$4D30          ; centred 16-cell vegetable name, row 9
        ldb     #16 ; Use 16 in B.
        lbsr    stage_panel_text ; Draw a count-delimited run of authored panel glyphs.
        lda     #5 ; Use 5 in A.
        sta     $29 ; Store A in glyph colour.
        ldx     #$434C          ; bonus digits, column 19 row 7
        pshs    y ; Save Y on the system stack.
        ldb     #4 ; Use 4 in B.
        lbsr    stage_panel_text ; Draw a count-delimited run of authored panel glyphs.
        puls    y ; Restore Y from the system stack.
        ldx     #$618C          ; HUD bonus, column 35 row 13
        ldb     #4 ; Use 4 in B.
        lbsr    stage_panel_text ; Draw a count-delimited run of authored panel glyphs.
        lda     #1 ; Use 1 in A.
        sta     $29 ; Store A in glyph colour.
        ldx     #$8440 ; Point X at $8440.
        ldy     #stage_panel_good_luck ; Point Y at stage panel good luck.
        ldb     #9 ; Use 9 in B.
        lbsr    stage_panel_text ; Draw a count-delimited run of authored panel glyphs.
        lda     PRES_TMP_H ; Read first presentation scratch byte into A.
        ldb     #64 ; Use 64 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        ldy     #vegetable_sprites ; Point Y at vegetable_sprites.
        leay    d,y ; Advance Y to Y indexed by D.
        pshs    y ; Save Y on the system stack.
        ldu     #sprite_attr0_pairs ; Point U at sprite_attr0_pairs.
        ldx     #$3E40          ; cucumber/vegetable, column 16 row 6
        jsr     blit_packed_sprite ; Call blit_packed_sprite.
        puls    y ; Restore Y from the system stack.
        ldu     #sprite_attr0_pairs ; Point U at sprite_attr0_pairs.
        ldx     #PRESENTATION_PART_VEGETABLE_DST ; Point X at PRESENTATION_PART_VEGETABLE_DST.
        jsr     blit_packed_sprite ; Call blit_packed_sprite.
stage_panel_return
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: stage_panel_number
; Type: Subroutine
; Category: Presentation
; Summary: Draw the stage number with leading zeroes suppressed.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=destination, $29=colour.
; Returns: X advances by the number of digits emitted.
; Clobbers: A, B, X, CC
; Reads: PRES_TMP_H and panel font.
; Writes: BACK pixels and decimal-conversion scratch.
; Side effects: Calls the local glyph painter.
; Invariants: Stage zero is rendered as one. The units digit is always painted.
; Other entry points: None
; === End ===
stage_panel_number
        lda     PRES_TMP_H ; Read first presentation scratch byte into A.
        bne     spn_nonzero ; Branch to spn_nonzero on nonzero.
        inca ; Increment A and update N and Z.
spn_nonzero
        clrb ; Clear B and set Z.
spn_hundreds
        cmpa    #100 ; Compare A with 100 to set branch flags.
        blo     spn_hundreds_done ; Branch to spn_hundreds_done if A is below 100.
        suba    #100 ; Subtract 100 from A.
        incb ; Increment B and update N and Z.
        bra     spn_hundreds ; Continue at spn_hundreds.
spn_hundreds_done
        sta     PRES_TMP_M ; Store A in second presentation scratch byte.
        stb     PRES_NAME_REPEAT ; Store B in pres name repeat.
        tstb ; Set N and Z from B.
        beq     spn_tens_begin ; Branch to spn_tens_begin when B is zero.
        tfr     b,a ; Copy B into A without changing flags.
        lbsr    stage_panel_char ; Translate an authored glyph and paint its resident mask.
spn_tens_begin
        lda     PRES_TMP_M ; Read second presentation scratch byte into A.
        clrb ; Clear B and set Z.
spn_tens
        cmpa    #10 ; Compare A with 10 to set branch flags.
        blo     spn_tens_done ; Branch to spn_tens_done if A is below 10.
        suba    #10 ; Subtract 10 from A.
        incb ; Increment B and update N and Z.
        bra     spn_tens ; Continue at spn_tens.
spn_tens_done
        sta     PRES_TMP_M ; Store A in second presentation scratch byte.
        tstb ; Set N and Z from B.
        bne     spn_write_tens ; Branch to spn_write_tens when B is nonzero.
        tst     PRES_NAME_REPEAT ; Set N and Z from pres name repeat.
        beq     spn_units ; Branch to spn_units when pres name repeat is zero.
spn_write_tens
        tfr     b,a ; Copy B into A without changing flags.
        lbsr    stage_panel_char ; Translate an authored glyph and paint its resident mask.
spn_units
        lda     PRES_TMP_M ; Read second presentation scratch byte into A.
        lbra    stage_panel_char ; Continue at stage_panel_char.

; === Subroutine ===
; Name: stage_panel_text
; Type: Subroutine
; Category: Presentation
; Summary: Draw a count-delimited run of authored panel glyphs.
; Deep dive: screen-flow-and-intermissions
; Arguments: Y=source glyphs, X=destination, B=positive count, $29=colour.
; Returns: X and Y point past the run. B=0.
; Clobbers: A, B, X, Y, CC
; Reads: Glyph codes and resident shared mask data.
; Writes: Prepared BACK pixels.
; Side effects: Calls the shared mask painter for each cell.
; Invariants: Each glyph advances X by four bytes.
; Other entry points: None
; === End ===
stage_panel_text
        lda     ,y+ ; Read the next glyph or descriptor byte and advance Y.
        lbsr    stage_panel_char ; Translate an authored glyph and paint its resident mask.
        decb ; Decrement B and update N and Z.
        bne     stage_panel_text ; Branch to stage_panel_text when B is nonzero.
        rts ; Return to the address on the system stack.

; A=0..36 glyph, X=destination, $29=colour. Preserve A/B/Y/U; advance X.
; === Subroutine ===
; Name: stage_panel_char
; Type: Subroutine
; Category: Presentation
; Summary: Expand an eight-row local font mask into packed four-bit framebuffer pixels.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=glyph code 0 to 36, X=destination, $29=colour.
; Returns: X advances four bytes. A, B, Y and U are preserved.
; Clobbers: X and CC
; Reads: Local font bytes and foreground colour.
; Writes: One BACK cell and mask and row-count scratch.
; Side effects: None
; Invariants: Each source bit selects the colour or zero. An eight-pixel row occupies four bytes.
; Other entry points: None
; === End ===
stage_panel_char
        pshs    a,b,x,y,u ; Save A, B, X, Y, U on the system stack.
        ldb     #8 ; Use 8 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        ldy     #stage_panel_font ; Point Y at stage_panel_font.
        leay    d,y ; Advance Y to Y indexed by D.
        lda     #8 ; Use 8 in A.
        sta     PRES_TMP_L ; Store A in third presentation scratch byte.
spc_row
        lda     ,y+ ; Read the next glyph or descriptor byte and advance Y.
        sta     PRES_NAME_TILE ; Store A in name action or probe direction scratch.
        ldu     #4 ; Point U at 4.
spc_pair
        clra ; Clear A and set Z.
        lsl     PRES_NAME_TILE ; Shift name action or probe direction scratch left and put the outgoing bit in carry.
        bcc     spc_low ; Branch to spc_low on carry clear.
        lda     $29 ; Read glyph colour into A.
        lsla ; Shift A left and put the outgoing bit in carry.
        lsla ; Shift A left and put the outgoing bit in carry.
        lsla ; Shift A left and put the outgoing bit in carry.
        lsla ; Shift A left and put the outgoing bit in carry.
spc_low
        lsl     PRES_NAME_TILE ; Shift name action or probe direction scratch left and put the outgoing bit in carry.
        bcc     spc_store ; Branch to spc_store on carry clear.
        ora     $29 ; Combine A with memory at glyph colour.
spc_store
        sta     ,x+ ; Store A in X with postincrement by 1.
        leau    -1,u ; Advance U to U plus -1.
        cmpu    #0 ; Compare U with 0 to set branch flags.
        bne     spc_pair ; Branch to spc_pair if U differs from 0.
        leax    156,x ; Skip the remainder of the 160-byte scanline.
        dec     PRES_TMP_L ; Decrement third presentation scratch byte and update N and Z.
        bne     spc_row ; Branch to spc_row when third presentation scratch byte is nonzero.
        puls    a,b,x,y,u ; Restore A, B, X, Y, U from the system stack.
        leax    4,x ; Advance one four-byte-wide text cell.
        rts ; Return to the address on the system stack.

; === Table ===
; Name: stage_panel_good_luck
; Type: Table
; Category: Authored display and input data
; Summary: Authored GOOD LUCK caption.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Stage panel painter.
; Writes: None
; Side effects: None
; Invariants: Nine glyphs including the central space.
; === End ===
stage_panel_good_luck
        fcb     16,24,24,13,36,21,30,12,20
        include "ladybug_stage_panel.inc"
        endc
highscore_phase_helper_end

        else

        org $0300

; === Subroutine ===
; Name: demo_runtime_tick
; Type: Subroutine
; Category: Presentation
; Summary: Feed one authored turn to the demo when it reaches a new aligned maze cell.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None in release demo. High-score profile dispatches by screen and mode.
; Clobbers: A, B, X, CC on the release path. High-score paths follow their chosen handler.
; Reads: Entrance and motion state, last cell, route index, and cold route bytes.
; Writes: Demo route state, held direction, desired direction, and player facing.
; Side effects: Temporarily maps the cold route page through PAR5.
; Invariants: The route starts at (12,18), advances once per even/even anchor, and restores PAR5 to page
;   $34 after a read.
; Other entry points: None
; === End ===
demo_runtime_tick
        ifne    HIGHSCORE_TEST_PROFILE
        lda     PRES_MODE ; Read pres mode into A.
        cmpa    #5 ; Compare A with 5 to set branch flags.
        lbeq    highscore_name_tick ; Branch to highscore_name_tick if A equals 5.
        cmpa    #MODE_NAME ; Compare A with MODE_NAME to set branch flags.
        lbeq    highscore_name_tick ; Branch to highscore_name_tick if A equals MODE_NAME.
        cmpa    #MODE_GAMEOVER ; Compare A with MODE_GAMEOVER to set branch flags.
        ifne    COMPLETE_PHASE_AUX
        lbeq    highscore_name_tick ; Branch to highscore_name_tick if A equals MODE_GAMEOVER.
        else
        lbeq    prepare_name ; Branch to prepare_name on zero.
        endc
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    #MAP_ENTER_HIGH_SCORE ; Compare A with MAP_ENTER_HIGH_SCORE to set branch flags.
        lbeq    render_name_screen ; Branch to render_name_screen if A equals MAP_ENTER_HIGH_SCORE.
        cmpa    #MAP_HIGH_SCORE ; Compare A with MAP_HIGH_SCORE to set branch flags.
        lbeq    render_high_score ; Branch to render_high_score if A equals MAP_HIGH_SCORE.
        else
        tst     PLAYER_MANUAL ; Set N and Z from player input ownership flag.
        beq     demo_route_wait_entrance ; Branch to demo_route_wait_entrance when player input ownership flag is zero.
        lda     PRES_DEMO_DIR ; Read latched demo direction into A.
        sta     JOY_DIR ; Store A in live input direction.
        sta     PLAYER_WANT ; Store A in queued turn direction.
demo_route_reasserted
        cmpa    #$FF ; Compare A with $FF to set branch flags.
        beq     demo_route_aligned ; Branch to demo_route_aligned if A equals $FF.
        sta     PLAYER_FACE ; Store A in facing direction.
        bra     demo_route_aligned ; Continue at demo_route_aligned.
; Let normal entrance movement finish before replacing its input. The script starts at the aligned (12,18) entrance.
demo_route_wait_entrance
        tst     PLAYER_STEP ; Set N and Z from in-progress movement count.
        bne     demo_route_done ; Branch to demo_route_done when in-progress movement count is nonzero.
        lda     PLAYER_CELL_X ; Read player cell column into A.
        cmpa    #12 ; Compare A with 12 to set branch flags.
        bne     demo_route_done ; Branch to demo_route_done if A differs from 12.
        lda     PLAYER_CELL_Y ; Read player cell row into A.
        cmpa    #18 ; Compare A with 18 to set branch flags.
        bne     demo_route_done ; Branch to demo_route_done if A differs from 18.
        lda     #1 ; Use 1 in A.
        sta     PLAYER_MANUAL ; Store A in player input ownership flag.
; A command belongs to a whole maze anchor. Ignore intermediate steps, odd coordinates, and repeats at the last accepted cell.
demo_route_aligned
        tst     PLAYER_STEP ; Set N and Z from in-progress movement count.
        bne     demo_route_done ; Branch to demo_route_done when in-progress movement count is nonzero.
        lda     PLAYER_CELL_X ; Read player cell column into A.
        bita    #1 ; Test A against 1 while preserving the accumulator.
        bne     demo_route_done ; Branch to demo_route_done if A and 1 have a set bit in common.
        cmpa    PRES_DEMO_LAST_X ; Compare A with memory at saved demo column to set branch flags.
        bne     demo_route_new_cell ; Branch to demo_route_new_cell if A differs from memory at saved demo column.
        lda     PLAYER_CELL_Y ; Read player cell row into A.
        bita    #1 ; Test A against 1 while preserving the accumulator.
        bne     demo_route_done ; Branch to demo_route_done if A and 1 have a set bit in common.
        cmpa    PRES_DEMO_LAST_Y ; Compare A with memory at saved demo row to set branch flags.
        beq     demo_route_done ; Branch to demo_route_done if A equals memory at saved demo row.
; Add the command index to the payload offset, split it into an 8 KiB page and a 13-bit address, then restore the game page before publishing the command.
demo_route_new_cell
        lda     PLAYER_CELL_Y ; Read player cell row into A.
        bita    #1 ; Test A against 1 while preserving the accumulator.
        bne     demo_route_done ; Branch to demo_route_done if A and 1 have a set bit in common.
        ldb     PRES_DEMO_ROUTE ; Read next demo command index into B.
        cmpb    #PRESENTATION_DEMO_ROUTE_ACTIONS ; Compare B with PRESENTATION_DEMO_ROUTE_ACTIONS to set branch flags.
        bhs     demo_route_hold ; Branch to demo_route_hold if B is at least PRESENTATION_DEMO_ROUTE_ACTIONS.
        clra ; Clear A and set Z.
        addd    #PRESENTATION_DEMO_ROUTE_OFFSET ; Add PRESENTATION_DEMO_ROUTE_OFFSET to D.
        tfr     d,x ; Use the computed address or offset in D as the X pointer.
        tfr     a,b ; Copy A into B without changing flags.
        andb    #$E0 ; Mask B with $E0.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        addb    #PRESENTATION_COLD_PAGE ; Add PRESENTATION_COLD_PAGE to B.
        stb     PAR5 ; Switch the PAR5 mapping to the page in B.
        tfr     x,d ; Copy X into D without changing flags.
        anda    #$1F ; Mask A with $1F.
        adda    #$A0 ; Add $A0 to A.
        tfr     d,x ; Use the computed address or offset in D as the X pointer.
        lda     ,x ; Load A from X.
        pshs    a ; Save A on the system stack.
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        puls    a ; Restore A from the system stack.
        sta     PRES_DEMO_DIR ; Store A in latched demo direction.
        lda     PLAYER_CELL_X ; Read player cell column into A.
        sta     PRES_DEMO_LAST_X ; Store A in saved demo column.
        lda     PLAYER_CELL_Y ; Read player cell row into A.
        sta     PRES_DEMO_LAST_Y ; Store A in saved demo row.
        lda     PRES_DEMO_DIR ; Read latched demo direction into A.
        sta     JOY_DIR ; Store A in live input direction.
        sta     PLAYER_WANT ; Store A in queued turn direction.
        sta     PLAYER_FACE ; Store A in facing direction.
demo_route_advance
        inc     PRES_DEMO_ROUTE ; Increment next demo command index and update N and Z.
demo_route_advanced
demo_route_done
        rts ; Return to the address on the system stack.
; The route is exhausted. Keep feeding the no-direction sentinel instead of reading past the stream.
demo_route_hold
        lda     #$FF ; Use the no-direction command once the script is exhausted.
        sta     PRES_DEMO_DIR ; Store A in latched demo direction.
        sta     JOY_DIR ; Store A in live input direction.
        sta     PLAYER_WANT ; Store A in queued turn direction.
demo_route_held
        rts ; Return to the address on the system stack.
        endc
        ifne    HIGHSCORE_TEST_PROFILE
demo_runtime_done
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: init_scores
; Type: Subroutine
; Category: Scores and turns
; Summary: Seed the nine rank records once per session with 10,000 and the default name.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, X, Y, U, CC
; Reads: Readiness byte and the seven default glyphs.
; Writes: Nine ten-byte ranking rows and readiness byte.
; Side effects: Selects page $34 in PAR5.
; Invariants: Writes readiness only after the final row, so subsequent calls preserve earned scores.
; Other entry points: None
; === End ===
init_scores
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        tst     PRES_HS_READY ; Set N and Z from ranking initialization flag.
        bne     init_scores_done ; Branch to init_scores_done when ranking initialization flag is nonzero.
        ldu     #PRES_HIGHSCORE_BASE ; Point U at pres highscore base.
        ldb     #9 ; Use 9 in B.
init_scores_row
        lda     #1 ; Use 1 in A.
        sta     ,u+ ; Store A in U with postincrement by 1.
        clr     ,u+ ; Clear U with postincrement by 1 and set Z.
        clr     ,u+ ; Clear U with postincrement by 1 and set Z.
        ldx     #highscore_default_name_data ; Point X at highscore default name data.
        ldy     #7 ; Point Y at 7.
init_scores_name
        lda     ,x+ ; Read the current source element into A and advance X.
        sta     ,u+ ; Store A in U with postincrement by 1.
        leay    -1,y ; Count down the remaining rows or bytes in Y and set Z when exhausted.
        bne     init_scores_name ; Branch to init_scores_name on nonzero.
        decb ; Decrement B and update N and Z.
        bne     init_scores_row ; Branch to init_scores_row when B is nonzero.
        inc     PRES_HS_READY ; Increment ranking initialization flag and update N and Z.
init_scores_done
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: highscore_name_tick
; Type: Subroutine
; Category: Presentation
; Summary: Wait for the final screen hold, then run the page-$24 phase helper from low RAM.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: A=1 after the local cursor tick or a hold. A nonzero phase-helper return is passed through.
; Clobbers: A, B, X, Y, U, CC
; Reads: Final hold state, publication flag, and presentation mode.
; Writes: Hold state and PAR5, plus changes made by the phase helper and cursor tick.
; Side effects: Calls a banked helper and can invoke local Name Entry motion.
; Invariants: Restores PAR5 to page $34 before inspecting the helper result.
; Other entry points: None
; === End ===
highscore_name_tick
        lda     PRES_HOLD_STATE ; Read presentation hold state into A.
        cmpa    #PRES_HOLD_FINAL ; Compare A with PRES_HOLD_FINAL to set branch flags.
        bne     highscore_name_ready ; Branch to highscore_name_ready if A differs from PRES_HOLD_FINAL.
        tst     FB_PENDING ; Set N and Z from pending publication flag.
        bne     highscore_name_hold ; Branch to highscore_name_hold when pending publication flag is nonzero.
        clr     PRES_HOLD_STATE ; Clear presentation hold state and set Z.
highscore_name_ready
        lda     #$24 ; Make the page-$24 presentation helper executable through PAR5.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        jsr     HIGHSCORE_PHASE_HELPER_ADDRESS ; Call HIGHSCORE_PHASE_HELPER_ADDRESS.
        pshs    a ; Save A on the system stack.
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        puls    a ; Restore A from the system stack.
        tsta ; Set N and Z from A.
        bne     demo_runtime_done ; Branch to demo_runtime_done when A is nonzero.
        lda     PRES_MODE ; Read pres mode into A.
        cmpa    #MODE_GAMEOVER ; Compare A with MODE_GAMEOVER to set branch flags.
        beq     highscore_name_hold ; Branch to highscore_name_hold if A equals MODE_GAMEOVER.
        lbsr    name_tick ; Sample cursor input, animate it, and resolve movement or a stationary redraw.
highscore_name_hold
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.

; Enter from the page-$24 timer helper.  The code which selects page $34
; must execute in low RAM; the helper's stacked resident return bridge
; restores page $24 before fetching its continuation.
; === Subroutine ===
; Name: highscore_prepare_back
; Type: Subroutine
; Category: Framebuffer
; Summary: Remap the gameplay page from low RAM, then prepare BACK.
; Deep dive: framebuffer-publication
; Arguments: The resident page-$24 return gateway is on the system stack.
; Returns: The resident prepare routine returns through the stacked gateway.
; Clobbers: As for PRES_MAIN_FB_PREPARE, plus A.
; Reads: Caller-provided framebuffer transaction state.
; Writes: PAR5 and framebuffer prepare state.
; Side effects: Tail-jumps to the resident owner.
; Invariants: Code must remain executable while PAR5 changes. The gateway reinstates page $24.
; Other entry points: None
; === End ===
highscore_prepare_back
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        jmp     PRES_MAIN_FB_PREPARE ; Prepare BACK in the resident framebuffer owner.

        ifeq    COMPLETE_PHASE_AUX

; === Subroutine ===
; Name: prepare_name
; Type: Subroutine
; Category: Scores and turns
; Summary: Qualify the current score and reset the local Name Entry cursor and pending fields.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: PRES_INSERT records the qualifying row or $FF.
; Clobbers: A, B, X, Y, U, CC
; Reads: Gameplay score, existing table rows, and rank readiness.
; Writes: Pending entry and cursor state.
; Side effects: Uses the low-RAM profile's ranking table and screen routes.
; Invariants: Compares the packed score against ranked records using a strictly greater qualification.
; Other entry points: None
; === End ===
prepare_name
        bsr     init_scores ; Seed the nine rank records once per session with 10,000 and the default name.
        clr     PRES_NAME_FLAGS ; Clear pres name flags and set Z.
        clr     PRES_TICK_PHASE ; Clear name timer transaction phase and set Z.
        clr     PRES_NAME_TIMER_PHASE ; Clear pres name timer phase and set Z.
        clr     PRES_NAME_TIMER_BOX ; Clear pres name timer box and set Z.
        ldd     $001D           ; actual packed-BCD gameplay score
        std     PRES_SCORE_H ; Store D in high pending score byte.
        lda     $001F ; Read $001F into A.
        sta     PRES_SCORE_L ; Store A in low pending score byte.
        lda     #$FF ; Default to an unqualified score until an eligible rank is found.
        sta     PRES_INSERT ; Store A in pending insertion rank.
        ldx     #PRES_HIGHSCORE_ALIAS ; Point X at pres highscore alias.
        clrb ; Clear B and set Z.
highscore_qualify_loop
        lda     PRES_SCORE_H ; Read high pending score byte into A.
        cmpa    ,x ; Compare A with memory at X to set branch flags.
        bhi     highscore_qualify_found ; Branch to highscore_qualify_found if A is above memory at X.
        blo     highscore_qualify_next ; Branch to highscore_qualify_next on unsigned lower.
        lda     PRES_SCORE_M ; Read middle pending score byte into A.
        cmpa    1,x ; Compare A with memory at X plus 1 to set branch flags.
        bhi     highscore_qualify_found ; Branch to highscore_qualify_found if A is above memory at X plus 1.
        blo     highscore_qualify_next ; Branch to highscore_qualify_next on unsigned lower.
        lda     PRES_SCORE_L ; Read low pending score byte into A.
        cmpa    2,x ; Compare A with memory at X plus 2 to set branch flags.
        bhi     highscore_qualify_found ; Branch to highscore_qualify_found if A is above memory at X plus 2.
highscore_qualify_next
        leax    10,x ; Advance X to X plus 10.
        incb ; Increment B and update N and Z.
        cmpb    #9 ; Compare B with 9 to set branch flags.
        blo     highscore_qualify_loop ; Branch to highscore_qualify_loop if B is below 9.
        bra     highscore_qualify_done ; Continue at highscore_qualify_done.
highscore_qualify_found
        stb     PRES_INSERT ; Store B in pending insertion rank.
highscore_qualify_done
        clr     PRES_NAME_LEN ; Clear pres name len and set Z.
        lda     #9 ; Use 9 in A.
        sta     PRES_NAME_ROW ; Store A in pres name row.
        lda     #2 ; Use 2 in A.
        sta     PRES_NAME_COL ; Store A in pres name col.
        lda     #DIR_NONE ; Use DIR_NONE in A.
        sta     PLAYER_DIR ; Store A in active motion direction.
        sta     PLAYER_WANT ; Store A in queued turn direction.
        lda     #DIR_N ; Use DIR_N in A.
        sta     PLAYER_FACE ; Store A in facing direction.
        clr     PLAYER_ANIM ; Clear cursor animation frame and set Z.
        lda     #8 ; Use 8 in A.
        sta     PLAYER_ANIM_TIMER ; Store A in animation countdown.
        lda     #19 ; Use 19 in A.
        sta     PLAYER_CELL_X ; Store A in player cell column.
        sta     PRES_NAME_COL ; Store A in pres name col.
        lda     #22 ; Use 22 in A.
        sta     PLAYER_CELL_Y ; Store A in player cell row.
        sta     PRES_NAME_ROW ; Store A in pres name row.
        ldx     #PRES_PENDING_NAME ; Point X at pres pending name.
        lda     #PRES_HS_BLACK ; Use PRES_HS_BLACK in A.
        ldb     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Use PRESENTATION_HIGHSCORE_NAME_BYTES in B.
prepare_name_blank
        sta     ,x+ ; Store A in X with postincrement by 1.
        decb ; Decrement B and update N and Z.
        bne     prepare_name_blank ; Branch to prepare_name_blank when B is nonzero.
        rts ; Return to the address on the system stack.
        endc

        ifne    0
qualify_score
        lbsr    init_scores ; Seed the nine rank records once per session with 10,000 and the default name.
        lda     #$FF ; Default to an unqualified score until an eligible rank is found.
        sta     PRES_INSERT ; Store A in pending insertion rank.
        ldx     #PRES_HIGHSCORE_BASE ; Point X at pres highscore base.
        clrb ; Clear B and set Z.
qualify_loop
        lda     PRES_SCORE_H ; Read high pending score byte into A.
        cmpa    ,x ; Compare A with memory at X to set branch flags.
        bhi     qualify_found ; Branch to qualify_found if A is above memory at X.
        blo     qualify_next ; Branch to qualify_next on unsigned lower.
        lda     PRES_SCORE_M ; Read middle pending score byte into A.
        cmpa    1,x ; Compare A with memory at X plus 1 to set branch flags.
        bhi     qualify_found ; Branch to qualify_found if A is above memory at X plus 1.
        blo     qualify_next ; Branch to qualify_next on unsigned lower.
        lda     PRES_SCORE_L ; Read low pending score byte into A.
        cmpa    2,x ; Compare A with memory at X plus 2 to set branch flags.
        bhi     qualify_found ; Branch to qualify_found if A is above memory at X plus 2.
qualify_next
        leax    10,x ; Advance X to X plus 10.
        incb ; Increment B and update N and Z.
        cmpb    #9 ; Compare B with 9 to set branch flags.
        blo     qualify_loop ; Branch to qualify_loop if B is below 9.
        rts ; Return to the address on the system stack.
qualify_found
        stb     PRES_INSERT ; Store B in pending insertion rank.
        rts ; Return to the address on the system stack.
        endc

; === Subroutine ===
; Name: name_tick
; Type: Subroutine
; Category: Scores and turns
; Summary: Sample cursor input, animate it, and resolve movement or a stationary redraw.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A is the local movement or redraw result.
; Clobbers: A, B, X, Y, U, CC
; Reads: Input, frame parity, cursor coordinates, move progress, and the maze edge probe.
; Writes: Desired and actual cursor directions, animation and move state, pixels.
; Side effects: Calls the resident input, late-turn, and rendering helpers on the complete path.
; Invariants: Movement checks authored edges before leaving an anchor. A reversal converts the remaining
;   distance and updates the logical anchor.
; Other entry points: None
; === End ===
name_tick
        dec     PLAYER_ANIM_TIMER ; Decrement animation countdown and update N and Z.
        bne     name_animation_ready ; Branch to name_animation_ready when animation countdown is nonzero.
        lda     #8 ; Use 8 in A.
        sta     PLAYER_ANIM_TIMER ; Store A in animation countdown.
        inc     PLAYER_ANIM ; Increment cursor animation frame and update N and Z.
        lda     PLAYER_ANIM ; Read cursor animation frame into A.
        anda    #3 ; Mask A with 3.
        sta     PLAYER_ANIM ; Store A in cursor animation frame.
name_animation_ready
        jsr     PRES_MAIN_READ_JOY ; Sample gameplay direction via the resident input service.
name_joy_ready
        lda     JOY_DIR ; Read live input direction into A.
        cmpa    #DIR_NONE ; Compare A with DIR_NONE to set branch flags.
        beq     name_idle ; Branch to name_idle if A equals DIR_NONE.
        sta     PLAYER_WANT ; Store A in queued turn direction.
        lda     FRAMES+1 ; Read low frame-counter byte into A.
        lsra ; Move frame parity into carry to pace cursor input.
        bcs     name_idle ; Branch to name_idle on carry set.
        ldd     PLAYER_CELL_X ; Read player cell column into D.
        std     TEST_X ; Store D in probe column.
        ldx     #name_can_move ; Point X at name_can_move.
        jsr     PRES_MAIN_NAME_LATE_TURN ; Call PRES_MAIN_NAME_LATE_TURN.
        tsta ; Set N and Z from A.
        bne     name_idle ; Branch to name_idle when A is nonzero.
        tst     PRES_NAME_STEPS ; Set N and Z from remaining cursor steps.
        beq     name_move_start ; Branch to name_move_start when remaining cursor steps is zero.
        lda     PLAYER_WANT ; Read queued turn direction into A.
        eora    #2 ; Toggle bits of A with 2.
        cmpa    PLAYER_DIR ; Compare A with memory at active motion direction to set branch flags.
        bne     name_move_active ; Branch to name_move_active if A differs from memory at active motion direction.
        ; Reverse relative to the old target, preserving the physical position.
        lda     #4 ; Use 4 in A.
        suba    PRES_NAME_STEPS ; Subtract memory at remaining cursor steps from A.
        sta     PRES_NAME_STEPS ; Store A in remaining cursor steps.
        lda     PLAYER_DIR ; Read active motion direction into A.
        beq     name_reverse_n ; Branch to name_reverse_n on zero.
        cmpa    #DIR_E ; Compare A with DIR_E to set branch flags.
        beq     name_reverse_e ; Branch to name_reverse_e if A equals DIR_E.
        cmpa    #DIR_S ; Compare A with DIR_S to set branch flags.
        beq     name_reverse_s ; Branch to name_reverse_s if A equals DIR_S.
        dec     PLAYER_CELL_X ; Decrement player cell column and update N and Z.
        dec     PRES_NAME_COL ; Decrement pres name col and update N and Z.
        bra     name_reverse_done ; Continue at name_reverse_done.
name_reverse_n
        dec     PLAYER_CELL_Y ; Decrement player cell row and update N and Z.
        dec     PRES_NAME_ROW ; Decrement pres name row and update N and Z.
        bra     name_reverse_done ; Continue at name_reverse_done.
name_reverse_e
        inc     PLAYER_CELL_X ; Increment player cell column and update N and Z.
        inc     PRES_NAME_COL ; Increment pres name col and update N and Z.
        bra     name_reverse_done ; Continue at name_reverse_done.
name_reverse_s
        inc     PLAYER_CELL_Y ; Increment player cell row and update N and Z.
        inc     PRES_NAME_ROW ; Increment pres name row and update N and Z.
; The direction and anchor now correspond to a reversed step sequence. Continue against the remaining distance.
name_reverse_done
        lda     PLAYER_WANT ; Read queued turn direction into A.
        sta     PLAYER_DIR ; Store A in active motion direction.
        sta     PLAYER_FACE ; Store A in facing direction.
        bra     name_move_active ; Continue at name_move_active.
; Validate the selected edge before starting a four-step move from an aligned cell.
name_move_start
        lda     PLAYER_WANT ; Read queued turn direction into A.
        cmpa    #DIR_NONE ; Compare A with DIR_NONE to set branch flags.
        beq     name_idle ; Branch to name_idle if A equals DIR_NONE.
        bsr     name_can_move ; Probe one cardinal edge and return the complete cell mask where available.
        beq     name_idle ; Branch to name_idle on zero.
        lda     PLAYER_WANT ; Read queued turn direction into A.
        sta     PLAYER_DIR ; Store A in active motion direction.
        sta     PLAYER_FACE ; Store A in facing direction.
        lda     #4 ; Use 4 in A.
        sta     PRES_NAME_STEPS ; Store A in remaining cursor steps.
name_move_active
        bsr     name_advance ; Move the cursor by one framebuffer step and process its destination cell on arrival.
        rts ; Return to the address on the system stack.
name_idle
        lbsr    update_name_frame ; Rebuild one BACK owner's dynamic name fields and cursor, then request publication.
name_idle_done
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.

; === Subroutine ===
; Name: name_advance
; Type: Subroutine
; Category: Scores and turns
; Summary: Move the cursor by one framebuffer step and process its destination cell on arrival.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A reports the local movement or arrival result.
; Clobbers: A, B, X, Y, U, CC
; Reads: Cursor direction, current framebuffer pointer, remaining steps, and coordinates.
; Writes: Cursor pointer, coordinates, step count, and any cell action or redraw.
; Side effects: May invoke name_cell_arrival and request a cursor redraw.
; Invariants: Moves the logical cell coordinates when the movement reaches the next anchor.
; Other entry points: None
; === End ===
name_advance
        ldx     PLAYER_FB ; Read cursor framebuffer pointer into X.
        lda     PLAYER_DIR ; Read active motion direction into A.
        cmpa    #DIR_N ; Compare A with DIR_N to set branch flags.
        beq     name_step_n ; Branch to name_step_n if A equals DIR_N.
        cmpa    #DIR_E ; Compare A with DIR_E to set branch flags.
        beq     name_step_e ; Branch to name_step_e if A equals DIR_E.
        cmpa    #DIR_S ; Compare A with DIR_S to set branch flags.
        beq     name_step_s ; Branch to name_step_s if A equals DIR_S.
        leax    -1,x ; Move the cursor two packed pixels left.
        bra     name_step_store ; Continue at name_step_store.
name_step_n
        leax    -320,x ; Move the cursor two scanlines up.
        bra     name_step_store ; Continue at name_step_store.
name_step_e
        leax    1,x ; Move the cursor two packed pixels right.
        bra     name_step_store ; Continue at name_step_store.
name_step_s
        leax    320,x ; Move the cursor two scanlines down.
; Record the new framebuffer position before ticking down the interpolation count. Update the logical cell only on arrival.
name_step_store
        stx     PLAYER_FB ; Store X in cursor framebuffer pointer.
        dec     PRES_NAME_STEPS ; Decrement remaining cursor steps and update N and Z.
        bne     name_cursor_redraw ; Branch to name_cursor_redraw when remaining cursor steps is nonzero.
        lda     PLAYER_DIR ; Read active motion direction into A.
        cmpa    #DIR_N ; Compare A with DIR_N to set branch flags.
        bne     move_s ; Branch to move_s if A differs from DIR_N.
        dec     PRES_NAME_ROW ; Decrement pres name row and update N and Z.
        dec     PLAYER_CELL_Y ; Decrement player cell row and update N and Z.
        bra     move_node ; Continue at move_node.
move_s
        cmpa    #DIR_S ; Compare A with DIR_S to set branch flags.
        bne     move_w ; Branch to move_w if A differs from DIR_S.
        inc     PRES_NAME_ROW ; Increment pres name row and update N and Z.
        inc     PLAYER_CELL_Y ; Increment player cell row and update N and Z.
        bra     move_node ; Continue at move_node.
move_w
        cmpa    #DIR_W ; Compare A with DIR_W to set branch flags.
        bne     move_e ; Branch to move_e if A differs from DIR_W.
        dec     PRES_NAME_COL ; Decrement pres name col and update N and Z.
        dec     PLAYER_CELL_X ; Decrement player cell column and update N and Z.
        bra     move_node ; Continue at move_node.
move_e
        inc     PRES_NAME_COL ; Increment pres name col and update N and Z.
        inc     PLAYER_CELL_X ; Increment player cell column and update N and Z.
        bra     move_node ; Continue at move_node.
; A partial movement still requires a new cursor frame and owner-local background snapshot.
name_cursor_redraw
        lbsr    update_name_frame ; Rebuild one BACK owner's dynamic name fields and cursor, then request publication.
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.
move_node
        bsr     name_cell_arrival ; Apply the authored key at the cursor's cell to the pending name.
        tsta ; Set N and Z from A.
        bne     move_end ; Branch to move_end when A is nonzero.
        lbsr    update_name_frame ; Rebuild one BACK owner's dynamic name fields and cursor, then request publication.
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.
move_end
        lbsr    update_name_frame ; Rebuild one BACK owner's dynamic name fields and cursor, then request publication.
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.

; === Subroutine ===
; Name: name_can_move
; Type: Subroutine
; Category: Scores and turns
; Summary: Probe one cardinal edge and return the complete cell mask where available.
; Deep dive: scores-turns-and-pause
; Arguments: A=cardinal direction. Probe coordinates in TEST_X/Y in the shared profile. Legacy path uses
;   the live cell.
; Returns: A=0 and Z set for blocked, A=1 and Z clear for open. B exposes the cell mask in the shared
;   profile.
; Clobbers: A, B, X, CC
; Reads: Cell coordinates and an authored cold edge-mask byte.
; Writes: PRES_NAME_TILE scratch and PAR5.
; Side effects: Maps the relevant cold page and restores PAR5 to page $34.
; Invariants: The shared profile reserves the high nibble for swept-edge hazards and uses the low nibble
;   for direction bits.
; Other entry points: None
; === End ===
name_can_move
        sta     PRES_NAME_TILE ; Store A in name action or probe direction scratch.
        lda     TEST_Y ; Read probe row into A.
        ldb     #24 ; Use 24 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        addb    TEST_X ; Add memory at probe column to B.
        adca    #0 ; Add 0 and carry to A.
        addd    #PRESENTATION_NAME_ENTRY_FULL_EDGE_MASK_TABLE-8 ; Add PRESENTATION_NAME_ENTRY_FULL_EDGE_MASK_TABLE-8 to D.
        jsr     PRES_MODULE_COLD_PTR ; Map the cold payload page and resolve its address.
        ldb     ,x ; Load B from X.
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        ; A reports the requested edge. B retains the full table byte.
        pshs    b ; Save B on the system stack.
        lda     #1 ; Use 1 in A.
        ldb     PRES_NAME_TILE ; Read name action or probe direction scratch into B.
        beq     name_mask_ready ; Branch to name_mask_ready on zero.
name_mask_rotate
        lsla ; Shift A left and put the outgoing bit in carry.
        decb ; Decrement B and update N and Z.
        bne     name_mask_rotate ; Branch to name_mask_rotate when B is nonzero.
name_mask_ready
        anda    ,s ; Mask A with memory at S.
        puls    b ; Restore B from the system stack.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: name_cell_arrival
; Type: Subroutine
; Category: Scores and turns
; Summary: Apply the authored key at the cursor's cell to the pending name.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: A reports the local action result.
; Clobbers: A, B, X, CC
; Reads: Cursor cell, cold action records, and current name length.
; Writes: Pending glyphs, length or completion state.
; Side effects: Borrows the cold atlas window and can hand off a completed name in the legacy path.
; Invariants: The action table has three-byte records. Name length stays between zero and seven.
; Other entry points: None
; === End ===
name_cell_arrival
        ldd     #PRESENTATION_NAME_ENTRY_ACTION_TABLE ; Use PRESENTATION_NAME_ENTRY_ACTION_TABLE in D.
        jsr     PRES_MODULE_COLD_PTR ; Map the cold payload page and resolve its address.
        ldb     #PRESENTATION_NAME_ENTRY_ACTION_BYTES/3 ; Use PRESENTATION_NAME_ENTRY_ACTION_BYTES/3 in B.
; Compare the screen-space cursor against the local 24-column action table. Subtract eight columns before comparing the X coordinate.
name_action_loop
        ; The generated action table is local to the 24-cell maze window;
        ; player coordinates remain screen-space columns 8..31.
        lda     PLAYER_CELL_X ; Read player cell column into A.
        suba    #8 ; Subtract 8 from A.
        cmpa    ,x ; Compare A with memory at X to set branch flags.
        bne     name_action_next ; Branch to name_action_next if A differs from memory at X.
        lda     PLAYER_CELL_Y ; Read player cell row into A.
        cmpa    1,x ; Compare A with memory at X plus 1 to set branch flags.
        bne     name_action_next ; Branch to name_action_next if A differs from memory at X plus 1.
        lda     2,x ; Load A from X plus 2.
        sta     PRES_NAME_TILE ; Store A in name action or probe direction scratch.
        cmpa    #PRES_NAME_END ; Compare A with PRES_NAME_END to set branch flags.
        beq     name_action_end ; Branch to name_action_end if A equals PRES_NAME_END.
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        lda     PRES_NAME_TILE ; Read name action or probe direction scratch into A.
        cmpa    #PRES_NAME_CL ; Compare A with PRES_NAME_CL to set branch flags.
        beq     name_action_cl ; Branch to name_action_cl if A equals PRES_NAME_CL.
        lda     PRES_NAME_LEN ; Read pres name len into A.
        cmpa    #7 ; Compare A with 7 to set branch flags.
        bhs     name_action_done ; Branch to name_action_done if A is at least 7.
        tfr     a,b ; Copy A into B without changing flags.
        ldx     #PRES_PENDING_NAME ; Point X at pres pending name.
        abx ; Index X by the unsigned byte in B.
        lda     PRES_NAME_TILE ; Read name action or probe direction scratch into A.
        sta     ,x ; Store A in X.
        inc     PRES_NAME_LEN ; Increment pres name len and update N and Z.
        bra     name_action_done ; Continue at name_action_done.
; Erase the most recent glyph only if one exists. Replace it with the authored blank so painting the whole field removes it.
name_action_cl
        tst     PRES_NAME_LEN ; Set N and Z from pres name len.
        beq     name_action_done ; Branch to name_action_done when pres name len is zero.
        dec     PRES_NAME_LEN ; Decrement pres name len and update N and Z.
        ldx     #PRES_PENDING_NAME ; Point X at pres pending name.
        lda     PRES_NAME_LEN ; Read pres name len into A.
        tfr     a,b ; Copy A into B without changing flags.
        abx ; Index X by the unsigned byte in B.
        ldb     #PRES_HS_BLACK ; Use PRES_HS_BLACK in B.
        stb     ,x ; Store B in X.
name_action_done
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.
name_action_next
        leax    3,x ; Advance to the next three-byte action record.
        decb ; Decrement B and update N and Z.
        bne     name_action_loop ; Branch to name_action_loop when B is nonzero.
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.
; Handle the authored END action at the cursor cell and let this profile complete Name Entry.
name_action_end
        inc     PRES_NAME_FLAGS ; Increment pres name flags and update N and Z.
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.

        ifne    0
commit_name
        lda     PRES_INSERT ; Read pending insertion rank into A.
        cmpa    #$FF ; Compare A with $FF to set branch flags.
        beq     commit_done ; Branch to commit_done if A equals $FF.
        sta     PRES_TMP_H ; Store A in first presentation scratch byte.
        ldx     #PRES_HIGHSCORE_BASE+70 ; Point X at PRES_HIGHSCORE_BASE+70.
        ldu     #PRES_HIGHSCORE_BASE+80 ; Point U at PRES_HIGHSCORE_BASE+80.
commit_shift
        lda     PRES_TMP_H ; Read first presentation scratch byte into A.
        cmpa    PRES_INSERT ; Compare A with memory at pending insertion rank to set branch flags.
        blo     commit_write ; Branch to commit_write if A is below memory at pending insertion rank.
        ldb     #10 ; Use 10 in B.
commit_record
        lda     ,x+ ; Read the current source element into A and advance X.
        sta     ,u+ ; Store A in U with postincrement by 1.
        decb ; Decrement B and update N and Z.
        bne     commit_record ; Branch to commit_record when B is nonzero.
        leax    -20,x ; Advance X to X plus -20.
        leau    -20,u ; Advance U to U plus -20.
        dec     PRES_TMP_H ; Decrement first presentation scratch byte and update N and Z.
        bra     commit_shift ; Continue at commit_shift.
commit_write
        ldx     #PRES_HIGHSCORE_BASE ; Point X at pres highscore base.
        ldb     PRES_INSERT ; Read pending insertion rank into B.
commit_find
        beq     commit_score ; Branch to commit_score on zero.
        leax    10,x ; Advance X to X plus 10.
        decb ; Decrement B and update N and Z.
        bra     commit_find ; Continue at commit_find.
commit_score
        lda     PRES_SCORE_H ; Read high pending score byte into A.
        sta     ,x+ ; Store A in X with postincrement by 1.
        lda     PRES_SCORE_M ; Read middle pending score byte into A.
        sta     ,x+ ; Store A in X with postincrement by 1.
        lda     PRES_SCORE_L ; Read low pending score byte into A.
        sta     ,x+ ; Store A in X with postincrement by 1.
        ldu     #PRES_PENDING_NAME ; Point U at pres pending name.
        ldb     #7 ; Use 7 in B.
commit_name_loop
        lda     ,u+ ; Load A from U with postincrement by 1.
        sta     ,x+ ; Store A in X with postincrement by 1.
        decb ; Decrement B and update N and Z.
        bne     commit_name_loop ; Branch to commit_name_loop when B is nonzero.
commit_done
        rts ; Return to the address on the system stack.
        endc

; === Subroutine ===
; Name: render_name_screen
; Type: Subroutine
; Category: Scores and turns
; Summary: Map prepared BACK and hydrate entry fields and initial cursor state.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Pending record and rank, current screen state, and initial cursor destination.
; Writes: Name Entry pixels, cursor motion and owner save state.
; Side effects: Uses the framebuffer mapper and calls score, name, and cursor painters.
; Invariants: Initial cursor sampling occurs after static fields are painted.
; Other entry points: None
; === End ===
render_name_screen
        clr     PRES_NAME_STEPS ; Clear remaining cursor steps and set Z.
        ifeq    COMPLETE_PHASE_AUX
        lbsr    prepare_name ; Qualify the current score and reset the local Name Entry cursor and pending fields.
        endc
        jsr     PRES_MODULE_MAP_BACK ; Map the active BACK framebuffer.
        ifeq    COMPLETE_PHASE_AUX
        ifne    COMPLETE_PROFILE
        jsr     PRES_MAIN_HUD_CAPTURE_PLAYER ; Call PRES_MAIN_HUD_CAPTURE_PLAYER.
        endc
        lda     #PRESENTATION_HUD_DRAW_ALL ; Use PRESENTATION_HUD_DRAW_ALL in A.
        clrb ; Clear B and set Z.
        jsr     PRES_MAIN_SHARED_HUD ; Call PRES_MAIN_SHARED_HUD.
        endc
        bsr     draw_name_fields ; Paint the pending name and the TOP name appropriate to the insertion rank.
        bsr     draw_entry_scores ; Paint the entry score and the existing or preview TOP values at their authored destinations.
        lbsr    capture_initial ; Seed both framebuffer owners' cursor origins and saved backgrounds.
        lbsr    draw_cursor ; Tail-call the resident player renderer at the Name Entry cursor position.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: draw_name_fields
; Type: Subroutine
; Category: Scores and turns
; Summary: Paint the pending name at both authored Name Entry spans.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Pending name and timer or colour scratch. The older phase can also read the first ranking
;   record.
; Writes: Name fields on prepared BACK.
; Side effects: Calls draw_record_name.
; Invariants: Restores the incoming phase scratch. The older phase also paints the saved TOP name.
; Other entry points: None
; === End ===
draw_name_fields
        lda PRES_NAME_TIMER_PHASE ; Read pres name timer phase into A.
        pshs a ; Save A on the system stack.
        lda #6 ; Use 6 in A.
        sta PRES_NAME_TIMER_PHASE ; Store A in pres name timer phase.
        ldx     #PRES_PENDING_NAME ; Point X at pres pending name.
        ldy     #PRESENTATION_NAME_ENTRY_NAME_DST ; Point Y at PRESENTATION_NAME_ENTRY_NAME_DST.
        bsr     draw_record_name ; Paint the fixed-width name component of a ranking record.
        lda #1 ; Use 1 in A.
        sta PRES_NAME_TIMER_PHASE ; Store A in pres name timer phase.
        ifeq COMPLETE_PHASE_AUX
        ldx     #PRES_HIGHSCORE_BASE+3 ; Point X at PRES_HIGHSCORE_BASE+3.
        ldy     #PRESENTATION_NAME_ENTRY_TOP_NAME_DST ; Point Y at PRESENTATION_NAME_ENTRY_TOP_NAME_DST.
        bsr     draw_record_name ; Paint the fixed-width name component of a ranking record.
        endc
        ldx #PRES_PENDING_NAME ; Point X at pres pending name.
        ldy #$7F04             ; left pending name, authored x1,row19
        bsr draw_record_name ; Paint the fixed-width name component of a ranking record.
draw_name_done
        puls a ; Restore A from the system stack.
        sta PRES_NAME_TIMER_PHASE ; Store A in pres name timer phase.

; === Subroutine ===
; Name: render_high_score
; Type: Subroutine
; Category: Scores and turns
; Summary: Return from the old direct High Score render path.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: The slice renderer supplies the ranking fields. This retained entry is a return.
; Other entry points: None
; === End ===
render_high_score
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: draw_entry_scores
; Type: Subroutine
; Category: Scores and turns
; Summary: Paint the pending score into the lower-left Name Entry field.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: As for the shared score painter, plus A, X and Y.
; Reads: Pending score and current text colour scratch.
; Writes: Lower-left score pixels on BACK.
; Side effects: Calls draw_score and reuses the draw_name_done cleanup.
; Invariants: Restores the phase byte after temporarily choosing the score field colour.
; Other entry points: None
; === End ===
draw_entry_scores
        lda PRES_NAME_TIMER_PHASE ; Read pres name timer phase into A.
        pshs a ; Save A on the system stack.
        lda #1 ; Use 1 in A.
        sta PRES_NAME_TIMER_PHASE ; Store A in pres name timer phase.
        ldx     #PRES_SCORE_H ; Point X at high pending score byte.
        ldb #TEXT_HIGH_SCORE ; Use TEXT_HIGH_SCORE in B.
        ldy #$8408             ; pending score, right-justified to authored x7 zero
        bsr draw_score ; Forward a packed-decimal score and its destination to the shared presentation score painter.
        bra draw_name_done ; Continue at draw_name_done.

; Draw one initialized record field at the selected destination. Before ranking
; state is ready, leave the blank High Score map fields untouched.
; Indirect high-score painter entry: draw one initialized record name or score at the supplied destination; preserve the map-authored defaults until PRES_HS_READY is set.
; === Subroutine ===
; Name: ranking_slice
; Type: Subroutine
; Category: Scores and turns
; Summary: Paint a single score or name from the selected ranking record.
; Deep dive: scores-turns-and-pause
; Arguments: X=record address, Y=destination, B=nonzero for name or zero for score.
; Returns: As for the selected painter.
; Clobbers: A, B, X, Y, CC
; Reads: Ranking ready flag and selected initialized record.
; Writes: Prepared BACK field and ranking colour scratch.
; Side effects: Selects physical page $34 through PAR5. Tail-calls the field painter after qualification.
; Invariants: Before initialization the authored field remains intact.
; Other entry points: None
; === End ===
ranking_slice
        pshs b,x,y ; Save B, X, Y on the system stack.
        lda #$34 ; Select page $34 for the gameplay and ranking window.
        sta PAR5 ; Switch the PAR5 mapping to the page in A.
        tst PRES_HS_READY ; Set N and Z from ranking initialization flag.
        beq ranking_slice_authored_defaults ; Branch to ranking_slice_authored_defaults when ranking initialization flag is zero.
        puls b,x,y ; Restore B, X, Y from the system stack.
        lda #7 ; Use 7 in A.
        cmpx #PRES_HIGHSCORE_BASE ; Compare X with PRES_HIGHSCORE_BASE to set branch flags.
        bne ranking_colour_ready ; Branch to ranking_colour_ready if X differs from PRES_HIGHSCORE_BASE.
        lda #1 ; Use 1 in A.
ranking_colour_ready
        sta PRES_NAME_TIMER_PHASE ; Store A in pres name timer phase.
        tstb ; Set N and Z from B.
        beq ranking_score ; Branch to ranking_score when B is zero.
        leax 3,x ; Advance X to X plus 3.
        bra draw_record_name ; Continue at draw_record_name.
ranking_slice_authored_defaults
        puls b,x,y ; Restore B, X, Y from the system stack.
        rts ; Return to the address on the system stack.
ranking_score
        tfr a,b ; Copy A into B without changing flags.
        bra draw_score ; Continue at draw_score.

; === Subroutine ===
; Name: draw_record_name
; Type: Subroutine
; Category: Scores and turns
; Summary: Paint the fixed-width name component of a ranking record.
; Deep dive: scores-turns-and-pause
; Arguments: X=first glyph, Y=destination.
; Returns: X and Y advance through the seven-cell name.
; Clobbers: A, B, X, Y, CC
; Reads: Seven stored glyphs and presentation tile data.
; Writes: Prepared BACK name cells and PAR5 mapping.
; Side effects: Calls the presentation tile renderer once per glyph.
; Invariants: A zero glyph is replaced with the authored black tile.
; Other entry points: None
; === End ===
draw_record_name
        ldb     #PRESENTATION_HIGHSCORE_NAME_BYTES ; Use PRESENTATION_HIGHSCORE_NAME_BYTES in B.
record_name_loop
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        lda     ,x+ ; Read the current source element into A and advance X.
        pshs    b,x,y ; Save B, X, Y on the system stack.
        tsta ; Set N and Z from A.
        bne     record_name_tile ; Branch to record_name_tile when A is nonzero.
        ldb     #PRES_HS_BLACK ; Use PRES_HS_BLACK in B.
        bra     record_name_draw ; Continue at record_name_draw.
record_name_tile
        tfr     a,b ; Copy A into B without changing flags.
record_name_draw
        jsr     PRES_MODULE_DRAW_TILE ; Draw a presentation tile by ID.
        puls    b,x,y ; Restore B, X, Y from the system stack.
        leay    4,y ; Advance Y to Y plus 4.
        decb ; Decrement B and update N and Z.
        bne     record_name_loop ; Branch to record_name_loop when B is nonzero.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: draw_score
; Type: Subroutine
; Category: Scores and turns
; Summary: Forward a packed-decimal score and its destination to the shared presentation score
;   painter.
; Deep dive: scores-turns-and-pause
; Arguments: X=score bytes, Y=destination. Other painter inputs follow PRES_MODULE_DRAW_SCORE.
; Returns: As for PRES_MODULE_DRAW_SCORE.
; Clobbers: As for PRES_MODULE_DRAW_SCORE.
; Reads: Packed score and shared score glyph resources.
; Writes: Prepared score pixels.
; Side effects: Tail-jumps to the shared painter.
; Invariants: The score format is three packed-decimal bytes.
; Other entry points: None
; === End ===
draw_score
        jmp     PRES_MODULE_DRAW_SCORE ; Tail-transfer to PRES_MODULE_DRAW_SCORE.

; === Subroutine ===
; Name: capture_initial
; Type: Subroutine
; Category: Framebuffer
; Summary: Seed both framebuffer owners' cursor origins and saved backgrounds.
; Deep dive: framebuffer-publication
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Initial cursor destination and prepared BACK.
; Writes: PLAYER_FB, both saved origins, and both 128-byte save areas.
; Side effects: Selects page $34 through PAR5.
; Invariants: Cursor starts at the same logical position on both owners.
; Other entry points: None
; === End ===
capture_initial
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        ldx     #PRESENTATION_NAME_ENTRY_CURSOR_DST ; Point X at PRESENTATION_NAME_ENTRY_CURSOR_DST.
        stx     PLAYER_FB ; Store X in cursor framebuffer pointer.
        stx     PRES_NAME_PTR_A ; Store X in pres name ptr a.
        stx     PRES_NAME_PTR_B ; Store X in pres name ptr b.
        ldu     #PRES_CURSOR_SAVE_A ; Point U at pres cursor save a.
        bsr     capture_cursor ; Save the 16-scanline cursor footprint from BACK into a contiguous buffer.
        ldx     #PRES_CURSOR_SAVE_A ; Point X at pres cursor save a.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at pres cursor save b.
        ldy     #64 ; Point Y at 64.
capture_copy
        ldd     ,x++ ; Fetch a two-byte source word and advance X.
        std     ,u++ ; Append the pixel word to the contiguous save area.
        leay    -1,y ; Count down the remaining rows or bytes in Y and set Z when exhausted.
        bne     capture_copy ; Branch to capture_copy on nonzero.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: update_name_frame
; Type: Subroutine
; Category: Framebuffer
; Summary: Rebuild one BACK owner's dynamic name fields and cursor, then request publication.
; Deep dive: framebuffer-publication
; Arguments: None
; Returns: As for PRES_MAIN_FB_FINISH.
; Clobbers: A, B, X, Y, U, CC
; Reads: BACK identity, name fields, cursor state, and owner save pairs.
; Writes: Prepared BACK pixels and current owner snapshot.
; Side effects: Calls prepare and finish and maps framebuffer pages for the painter.
; Invariants: Restore the old footprint, repaint names, capture the new footprint, then draw the cursor
;   in that order.
; Other entry points:
;   highscore_finish_back - the cursor frame is complete. Restore page $34 and tail-call resident finish
; === End ===
update_name_frame
        lda     FB_BACK_ID ; Read BACK owner ID into A.
        sta     PRES_NAME_OWNER ; Store A in pres name owner.
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        jsr     PRES_MAIN_FB_PREPARE ; Prepare BACK in the resident framebuffer owner.
        jsr     PRES_MODULE_MAP_BACK ; Map the active BACK framebuffer.
        bsr     restore_cursor ; Restore the saved background of the current framebuffer owner.
        lbsr    draw_name_fields ; Paint the pending name and the TOP name appropriate to the insertion rank.
        lbsr    draw_entry_scores ; Paint the entry score and the existing or preview TOP values at their authored destinations.
        bsr     capture_owner ; Record the new cursor origin and save its background for the painted owner.
        bsr     draw_cursor ; Tail-call the resident player renderer at the Name Entry cursor position.
highscore_finish_back
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        jmp     PRES_MAIN_FB_FINISH ; Finish and request publication through the resident owner.

; === Subroutine ===
; Name: capture_cursor
; Type: Subroutine
; Category: Framebuffer
; Summary: Save the 16-scanline cursor footprint from BACK into a contiguous buffer.
; Deep dive: framebuffer-publication
; Arguments: X=source, U=128-byte destination.
; Returns: X and U advance. Y is exhausted.
; Clobbers: A, B, X, Y, U, CC
; Reads: Eight framebuffer bytes per scanline.
; Writes: 128 saved background bytes.
; Side effects: None
; Invariants: Framebuffer pitch is 160 bytes and the save area has no row padding.
; Other entry points: None
; === End ===
capture_cursor
        ldy     #16 ; Point Y at 16.
; Copy four words of pixels, then skip the rest of the 160-byte framebuffer scanline.
capture_row
        ldd     ,x++ ; Fetch a two-byte source word and advance X.
        std     ,u++ ; Append the pixel word to the contiguous save area.
        ldd     ,x++ ; Fetch a two-byte source word and advance X.
        std     ,u++ ; Append the pixel word to the contiguous save area.
        ldd     ,x++ ; Fetch a two-byte source word and advance X.
        std     ,u++ ; Append the pixel word to the contiguous save area.
        ldd     ,x++ ; Fetch a two-byte source word and advance X.
        std     ,u++ ; Append the pixel word to the contiguous save area.
        leax    152,x ; Skip the remainder of the 160-byte scanline.
        leay    -1,y ; Count down the remaining rows or bytes in Y and set Z when exhausted.
        bne     capture_row ; Branch to capture_row on nonzero.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: restore_cursor
; Type: Subroutine
; Category: Framebuffer
; Summary: Restore the saved background of the current framebuffer owner.
; Deep dive: framebuffer-publication
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Owner selector, saved origin, and corresponding 128-byte background.
; Writes: Sixteen eight-byte scanline spans in BACK.
; Side effects: Selects page $34 through PAR5.
; Invariants: Use the matching owner's save area and old origin.
; Other entry points: None
; === End ===
restore_cursor
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        lda     PRES_NAME_OWNER ; Read pres name owner into A.
        beq     restore_a ; Branch to restore_a on zero.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at pres cursor save b.
        ldx     PRES_NAME_PTR_B ; Read pres name ptr b into X.
        bra     restore_ready ; Continue at restore_ready.
restore_a
        ldu     #PRES_CURSOR_SAVE_A ; Point U at pres cursor save a.
        ldx     PRES_NAME_PTR_A ; Read pres name ptr a into X.
restore_ready
        ldy     #16 ; Point Y at 16.
; Replay the contiguous saved words into the owner-specific rectangle using the framebuffer stride.
restore_row
        ldd     ,u++ ; Fetch the next saved pixel word and advance U.
        std     ,x++ ; Restore or write the pixel word and advance X.
        ldd     ,u++ ; Fetch the next saved pixel word and advance U.
        std     ,x++ ; Restore or write the pixel word and advance X.
        ldd     ,u++ ; Fetch the next saved pixel word and advance U.
        std     ,x++ ; Restore or write the pixel word and advance X.
        ldd     ,u++ ; Fetch the next saved pixel word and advance U.
        std     ,x++ ; Restore or write the pixel word and advance X.
        leax    152,x ; Skip the remainder of the 160-byte scanline.
        leay    -1,y ; Count down the remaining rows or bytes in Y and set Z when exhausted.
        bne     restore_row ; Branch to restore_row on nonzero.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: capture_owner
; Type: Subroutine
; Category: Framebuffer
; Summary: Record the new cursor origin and save its background for the painted owner.
; Deep dive: framebuffer-publication
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Owner selector, PLAYER_FB, and current BACK pixels.
; Writes: The selected owner's origin and 128-byte save area.
; Side effects: Selects page $34 through PAR5.
; Invariants: The other owner's snapshot stays available.
; Other entry points: None
; === End ===
capture_owner
        lda     #$34 ; Select page $34 for the gameplay and ranking window.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        lda     PRES_NAME_OWNER ; Read pres name owner into A.
        beq     capture_a ; Branch to capture_a on zero.
        ldu     #PRES_CURSOR_SAVE_B ; Point U at pres cursor save b.
        ldx     PLAYER_FB ; Read cursor framebuffer pointer into X.
        stx     PRES_NAME_PTR_B ; Store X in pres name ptr b.
        bra     capture_cursor ; Continue at capture_cursor.
capture_a
        ldu     #PRES_CURSOR_SAVE_A ; Point U at pres cursor save a.
        ldx     PLAYER_FB ; Read cursor framebuffer pointer into X.
        stx     PRES_NAME_PTR_A ; Store X in pres name ptr a.
        bra     capture_cursor ; Continue at capture_cursor.

; === Subroutine ===
; Name: draw_cursor
; Type: Subroutine
; Category: Framebuffer
; Summary: Tail-call the resident player renderer at the Name Entry cursor position.
; Deep dive: framebuffer-publication
; Arguments: None
; Returns: As for the resident player renderer.
; Clobbers: As for the resident player renderer, plus X.
; Reads: PLAYER_FB and player graphic state.
; Writes: Cursor pixels on prepared BACK.
; Side effects: Calls the resident player graphics path.
; Invariants: The caller has saved the underlying pixels before drawing.
; Other entry points: None
; === End ===
draw_cursor
        ldx     PLAYER_FB ; Read cursor framebuffer pointer into X.
        jmp     PRES_MAIN_PLAYER_DRAW ; Tail-transfer to PRES_MAIN_PLAYER_DRAW.


; === Table ===
; Name: highscore_default_name_data
; Type: Table
; Category: Authored display and input data
; Summary: Seven authored default ranking glyphs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Ranking initialization.
; Writes: None
; Side effects: None
; Invariants: Every seeded row receives the same seven glyphs.
; === End ===
highscore_default_name_data
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_0
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_1
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_2
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_3
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_4
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_5
        fcb     PRESENTATION_HIGHSCORE_DEFAULT_NAME_6

        ifne    0

; === Subroutine ===
; Name: draw_tile
; Type: Subroutine
; Category: Fixed interfaces
; Summary: Resolve a fixed tile number into the cold graphics stream and paint it.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: B=tile number, Y=destination.
; Returns: Uses draw_cold return.
; Clobbers: A, B, X, Y, U, CC
; Reads: Cold tile layout and tile bytes.
; Writes: Framebuffer scanlines and PAR5.
; Side effects: May tail-enter the shared cold tile draw.
; Invariants: Tile graphics occupy 32-byte records. Gameplay tile IDs use a lookup before the resident
;   blit.
; Other entry points: None
; === End ===
draw_tile
        cmpb    #PRESENTATION_GAMEPLAY_TILE_BASE ; Compare B with PRESENTATION_GAMEPLAY_TILE_BASE to set branch flags.
        blo     draw_cold ; Branch to draw_cold if B is below PRESENTATION_GAMEPLAY_TILE_BASE.
        subb    #PRESENTATION_GAMEPLAY_TILE_BASE ; Subtract PRESENTATION_GAMEPLAY_TILE_BASE from B.
        clra ; Clear A and set Z.
        addd    #PRESENTATION_GAMEPLAY_LOOKUP_OFFSET ; Add PRESENTATION_GAMEPLAY_LOOKUP_OFFSET to D.
        lbsr    cold_ptr ; Resolve a logical cold-payload offset into its banked pointer.
        lda     ,x ; Load A from X.
        ldb     #32 ; Use 32 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        ldu     #PRESENTATION_GAMEPLAY_TILES ; Point U at PRESENTATION_GAMEPLAY_TILES.
        leau    d,u ; Advance U to U indexed by D.
        tfr     y,x ; Copy Y into X without changing flags.
        tfr     u,y ; Copy U into Y without changing flags.
        jmp     PRES_MAIN_BLIT_TILE ; Tail-transfer to PRES_MAIN_BLIT_TILE.

; === Subroutine ===
; Name: draw_cold
; Type: Subroutine
; Category: Fixed interfaces
; Summary: Resolve a tile ID in the cold atlas and tail-call the resident tile blitter.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: B=tile ID, Y=destination.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Cold tile data in the PAR5 window.
; Writes: Destination framebuffer pixels and PAR5.
; Side effects: Maps the atlas page and passes X=destination and Y=source to the resident blitter.
; Invariants: Each atlas tile starts 32 bytes after its predecessor.
; Other entry points: None
; === End ===
draw_cold
        tfr     b,a ; Copy B into A without changing flags.
        ldb     #32 ; Use 32 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        addd    #PRESENTATION_TILE_ATLAS_OFFSET ; Add PRESENTATION_TILE_ATLAS_OFFSET to D.
        lbsr    cold_ptr ; Resolve a logical cold-payload offset into its banked pointer.
        tfr     x,u ; Copy X into U without changing flags.
        tfr     y,x ; Copy Y into X without changing flags.
        tfr     u,y ; Copy U into Y without changing flags.
        jmp     PRES_MAIN_BLIT_TILE ; Tail-transfer to PRES_MAIN_BLIT_TILE.

; === Subroutine ===
; Name: cold_ptr
; Type: Subroutine
; Category: Fixed interfaces
; Summary: Resolve a logical cold-payload offset into its banked pointer.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: D=payload-relative byte offset.
; Returns: X=absolute address in the $A000 window.
; Clobbers: A, B, X, CC
; Reads: Cold payload base page and logical offset.
; Writes: PAR5.
; Side effects: Makes one cold payload page visible through PAR5.
; Invariants: The low 13 address bits select a byte within the chosen 8 KiB page.
; Other entry points: None
; === End ===
cold_ptr
        tfr     d,x ; Use the computed address or offset in D as the X pointer.
        tfr     a,b ; Copy A into B without changing flags.
        andb    #$E0 ; Mask B with $E0.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        addb    #PRESENTATION_COLD_PAGE ; Add PRESENTATION_COLD_PAGE to B.
        stb     PAR5 ; Switch the PAR5 mapping to the page in B.
        tfr     x,d ; Copy X into D without changing flags.
        anda    #$1F ; Mask A with $1F.
        adda    #$A0 ; Add $A0 to A.
        tfr     d,x ; Use the computed address or offset in D as the X pointer.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: map_back
; Type: Subroutine
; Category: Framebuffer
; Summary: Map the current BACK owner's framebuffer pages in the inactive historical renderer.
; Deep dive: framebuffer-publication
; Arguments: None
; Returns: A=$3A after remapping.
; Clobbers: A and CC
; Reads: FB_BACK_ID.
; Writes: PAR1 through PAR5.
; Side effects: Replaces the visible CPU framebuffer and auxiliary page mappings.
; Invariants: The active module uses the resident BACK mapper instead.
; Other entry points: None
; === End ===
map_back
        lda     FB_BACK_ID ; Read BACK owner ID into A.
        bne     map_back_b ; Branch to map_back_b on nonzero.
        lda     #$30 ; Use $30 in A.
        bra     map_back_set ; Continue at map_back_set.
map_back_b
        lda     #$2C ; Use $2C in A.
map_back_set
        sta     PAR1 ; Store A in PAR1.
        inca ; Increment A and update N and Z.
        sta     PAR2 ; Store A in PAR2.
        inca ; Increment A and update N and Z.
        sta     PAR3 ; Store A in PAR3.
        inca ; Increment A and update N and Z.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        lda     #$3A ; Use $3A in A.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        rts ; Return to the address on the system stack.
        endc

        endc
demo_runtime_end
        endc
