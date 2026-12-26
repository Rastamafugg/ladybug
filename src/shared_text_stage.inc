; DOC-002 source-contract mirror contract menu_sound_visible profile=presentation: Test the supplied Sound row bit against the current provider mask while preserving B and X.
; DOC-002 source-contract mirror contract menu_paint_sound profile=presentation: Paint the disk-only SOUND label at row 18 with the current Options selection colour.
; DOC-002 source-contract mirror contract menu_sound_cycle profile=presentation: Forward Sound sub-menu input from the High Score helper to the Options tail.
; DOC-002 source-contract mirror contract menu_sound_switch profile=presentation: Reject cartridge, invalid and undetected IDs before copying the bank-switch helper onto the unbanked stack and invoking it.
; DOC-002 source-contract mirror contract menu_sound_gate profile=presentation: Execute only from a temporary stack copy: mute the outgoing backend, update mode/page/SCS, initialize the incoming backend and restore PAR5 to page 24.
; DOC-002 source-contract mirror contract menu_paint_rows profile=presentation: Draw authored menu labels using green for the selected row and grey for remaining rows.
; DOC-002 source-contract mirror contract menu_paint_options profile=presentation: Paint Options labels and replace all eight cells of each right-justified value field on the prepared framebuffer.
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
; DOC-002 source-contract mirror contract logo_vbord_clock profile=presentation: Advance the shared attract and high-score logo phase from an IRQ-atomic VBLANK sample.
; DOC-002 source-contract mirror ends.

; This include supplies the Options tail, the banked presentation helper,
; or the low-RAM demo and Name Entry overlay, selected by the parent unit.

        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_presentation.inc"
        include "ladybug_presentation_symbols.inc"
        include "audio_layout.inc"
        ifndef INPUT_JOYSTICK
INPUT_JOYSTICK equ 0
        endc

; Existing always-mapped perimeter return tail: restore game PAR5, then CC/PC.
PRES_GAME_PAGE_RETURN equ $06BE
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

; === Variable ===
; Name: PRES_IDLE_ORIGIN
; Type: Variable
; Category: Presentation state
; Summary: Timer origin rebased when Attract input refreshes the idle window.
; Deep dive: screen-flow-and-intermissions
; Reads: Presentation idle handling.
; Writes: Attract menu input path.
; Side effects: None
; Invariants: Carries the adjusted word timer value.
; === End ===
PRES_IDLE_ORIGIN equ $00CC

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
; Helper-local copies of values defined by presentation_runtime.s. This
; helper is assembled separately, so its constants must be defined here.
MODE_ATTRACT equ 2
MODE_PRESENTATION_UI equ 5
PRESENTATION_ROTATION_TICKS equ 558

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

        include "options_layout.inc"
        ifndef OPTIONS_PHASE_HELPER
OPTIONS_PHASE_HELPER equ 0
        endc
        ifne OPTIONS_PHASE_HELPER

; === Variable ===
; Name: MENU_LIVES
; Type: Variable
; Category: Presentation state
; Summary: Configured lives option.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and session setup.
; Writes: Options adjustment.
; Side effects: None
; Invariants: The configured value is distinct from the live player's remaining lives.
; === End ===
MENU_LIVES equ $EA

; === Variable ===
; Name: MENU_LEVEL
; Type: Variable
; Category: Presentation state
; Summary: Configured initial stage option.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and session setup.
; Writes: Options adjustment.
; Side effects: None
; Invariants: The setting is stored as a byte.
; === End ===
MENU_LEVEL equ $EB

; === Variable ===
; Name: MENU_DIFFICULTY
; Type: Variable
; Category: Presentation state
; Summary: Binary difficulty rule selected in Options.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and gameplay settings readers.
; Writes: Options toggle.
; Side effects: None
; Invariants: The menu toggles bit 0 between the two rules.
; === End ===
MENU_DIFFICULTY equ $029B

; === Variable ===
; Name: MENU_SKULL_MODE
; Type: Variable
; Category: Presentation state
; Summary: Binary skull rule selected in Options.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and skull logic.
; Writes: Options toggle.
; Side effects: None
; Invariants: The menu toggles bit 0 between the two rules.
; === End ===
MENU_SKULL_MODE equ $02FC

; === Variable ===
; Name: MENU_BONUS_LIFE
; Type: Variable
; Category: Presentation state
; Summary: Configured bonus-life threshold selector.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and gameplay settings readers.
; Writes: Options adjustment.
; Side effects: None
; Invariants: Zero selects OFF in the rendered field.
; === End ===
MENU_BONUS_LIFE equ $02D5

; === Variable ===
; Name: MENU_SELECT
; Type: Variable
; Category: Presentation state
; Summary: Semantic row selected by the active menu.
; Deep dive: screen-flow-and-intermissions
; Reads: Menu tick and painter.
; Writes: Menu navigation and transitions.
; Side effects: None
; Invariants: Disk Sound uses row IDs 8 through 12 even when rows are visually collapsed.
; === End ===
MENU_SELECT equ $E0

; === Variable ===
; Name: MENU_EVENT
; Type: Variable
; Category: Presentation state
; Summary: Current local menu edges or repeated direction bits.
; Deep dive: screen-flow-and-intermissions
; Reads: Menu tick and Sound cycle.
; Writes: Key scan and menu edge handling.
; Side effects: None
; Invariants: Arrow bits occupy the low nibble, ENTER is bit 4, and BACK is bit 5.
; === End ===
MENU_EVENT equ $D0

; === Variable ===
; Name: MENU_PREV
; Type: Variable
; Category: Presentation state
; Summary: Held local menu switches for detecting opposing directions.
; Deep dive: screen-flow-and-intermissions
; Reads: Options and Sound navigation.
; Writes: Key scan while the menu owns the alias.
; Side effects: None
; Invariants: Name Entry uses $DF for its row outside menu phases.
; === End ===
MENU_PREV equ $DF
        include "ladybug_options_imports.inc"
        org OPTIONS_RUNTIME_ADDRESS
options_phase_start

; === Subroutine ===
; Name: options_paint
; Type: Subroutine
; Category: Presentation
; Summary: Enter the fixed Options painter vector for ordinary Options or the disk Sound panel.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Disk marker, selection, value fields, and Sound provider state.
; Writes: Prepared BACK pixels and text scratch.
; Side effects: May temporarily map the Sound panel through PAR4.
; Invariants: The entry is at OPTIONS_RUNTIME_ADDRESS and assumes BACK is already prepared.
; Other entry points: None
; === End ===
options_paint
        lbra options_paint_impl ; Continue at options_paint_impl.

; === Subroutine ===
; Name: options_cycle
; Type: Subroutine
; Category: Options and audio
; Summary: Enter the fixed Sound menu input vector.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: Uses the menu retain or screen-change return.
; Clobbers: A, B, X, Y, U, CC
; Reads: Sound row selection, local events and held directions, and provider settings.
; Writes: Selection, provider settings or presentation transition state.
; Side effects: May invoke the backend switch or return to Options.
; Invariants: Rows keep semantic IDs even when the visible panel compacts them.
; Other entry points: None
; === End ===
options_cycle
        lbra options_cycle_impl ; Continue at options_cycle_impl.

; Options painter or filtered sound-switch control block; see the source-local entry contract.
; === Subroutine ===
; Name: options_paint_impl
; Type: Subroutine
; Category: Presentation
; Summary: Paint Options labels and replace each of the five eight-cell value spans.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Options settings, selection, disk marker, and authored label and value data.
; Writes: Formatted value spans in BACK, text colour, and row scratch.
; Side effects: May switch to Sound panel painting for a disk Sound selection.
; Invariants: Each field is assembled right to left on the stack, then painted as a complete eight-cell
;   run.
; Other entry points: None
; === End ===
options_paint_impl
        lda     DISK_BUILD_FLAG ; Read disk build marker into A.
        cmpa    #$5A ; Compare A with $5A to set branch flags.
        bne     options_paint_rows ; Branch to options_paint_rows if A differs from $5A.
        lda     MENU_SELECT ; Read menu select into A.
        cmpa    #SOUND_FIRST ; Compare A with SOUND_FIRST to set branch flags.
        lbhs    menu_paint_sound_submenu ; Branch to menu_paint_sound_submenu if A is at least SOUND_FIRST.
options_paint_rows
        leay    menu_option_rows,pcr ; Point Y at menu_option_rows using a PC-relative address.
        ldb     #7 ; Use 7 in B.
        lbsr    menu_paint_rows ; Render authored menu records in selection colour or ordinary text colour.
        ldx     #menu_options_fields ; Point X at menu_options_fields.
        clr     $D1 ; Clear painted row index and set Z.
; Prepare a fixed-width value buffer and format it from the right edge. This replaces the entire old value, including trailing digits or brackets.
menu_value_row
        ; Start with eight spaces and build the value from column 30 leftward.
        pshs    x ; Save X on the system stack.
        ldd     #$2424 ; Use $2424 in D.
        tfr     d,y ; Use the computed address or offset in D as the Y pointer.
        pshs    d,y ; Save D, Y on the system stack.
        pshs    d,y ; Save D, Y on the system stack.
        leau    7,s ; Advance U to S plus 7.
        lda     #7 ; Use 7 in A.
        ldb     $D1 ; Read painted row index into B.
        cmpb    MENU_SELECT ; Compare B with memory at menu select to set branch flags.
        bne     menu_value_colour ; Branch to menu_value_colour if B differs from memory at menu select.
        lda     #44 ; Use 44 in A.
        sta     ,u ; Store A in U.
        lda     #10 ; Use 10 in A.
; FEAT-005 local branch boundary: menu value colour.
menu_value_colour
        sta     $29 ; Store A in glyph colour.
        tstb ; Set N and Z from B.
        beq     menu_difficulty_text ; Branch to menu_difficulty_text when B is zero.
        cmpb    #4 ; Compare B with 4 to set branch flags.
        beq     menu_skulls_text ; Branch to menu_skulls_text if B equals 4.
        cmpb    #2 ; Compare B with 2 to set branch flags.
        beq     menu_bonus_text ; Branch to menu_bonus_text if B equals 2.
        lsrb ; Shift B right and put the outgoing bit in carry.
        ldx     #MENU_LIVES ; Point X at menu lives.
        lda     b,x ; Load A from X indexed by B.
        clrb ; Clear B and set Z.
; Separate hundreds from the Options byte value before dividing the remainder into tens and units.
menu_hundreds
        cmpa    #100 ; Compare A with 100 to set branch flags.
        blo     menu_value_tens ; Branch to menu_value_tens if A is below 100.
        suba    #100 ; Subtract 100 from A.
        incb ; Increment B and update N and Z.
        bra     menu_hundreds ; Continue at menu_hundreds.
; Save the hundreds digit while splitting the remainder into tens and units.
menu_value_tens
        pshs    b ; Save B on the system stack.
        clrb ; Clear B and set Z.
; FEAT-005 local branch boundary: menu tens.
menu_tens
        cmpa    #10 ; Compare A with 10 to set branch flags.
        blo     menu_digits ; Branch to menu_digits if A is below 10.
        suba    #10 ; Subtract 10 from A.
        incb ; Increment B and update N and Z.
        bra     menu_tens ; Continue at menu_tens.
; FEAT-005 local branch boundary: menu digits.
menu_digits
        sta     ,-u ; Store A in U after predecrement by 1.
        stb     ,-u ; Store B in U after predecrement by 1.
        puls    a ; Restore A from the system stack.
        tsta ; Set N and Z from A.
        beq     menu_value_marker ; Branch to menu_value_marker when A is zero.
        sta     ,-u ; Store A in U after predecrement by 1.
        bra     menu_value_marker ; Continue at menu_value_marker.
menu_skulls_text
        ldx     #menu_difficulty_values ; Point X at menu_difficulty_values.
        ldb     #10 ; Use 10 in B.
        tst     MENU_SKULL_MODE ; Set N and Z from menu skull mode.
        bra     menu_rule_text ; Continue at menu_rule_text.
; Options painter or filtered sound-switch control block; see the source-local entry contract.
menu_difficulty_text
        ldx     #menu_difficulty_values ; Point X at menu_difficulty_values.
        ldb     #6 ; Use 6 in B.
        tst     MENU_DIFFICULTY ; Set N and Z from menu difficulty.
menu_rule_text
        beq     menu_arcade_text ; Branch to menu_arcade_text when menu difficulty is zero.
        abx ; Index X by the unsigned byte in B.
        ldb     #4 ; Use 4 in B.
        bra     menu_value_text ; Continue at menu_value_text.
menu_arcade_text
        ldb     #6 ; Use 6 in B.
        bra     menu_value_text ; Continue at menu_value_text.
; Options painter or filtered sound-switch control block; see the source-local entry contract.
menu_bonus_text
        lda     MENU_BONUS_LIFE ; Read menu bonus life into A.
        beq     menu_bonus_off ; Branch to menu_bonus_off on zero.
        clr     ,-u ; Clear U after predecrement by 1 and set Z.
        clr     ,-u ; Clear U after predecrement by 1 and set Z.
        clr     ,-u ; Clear U after predecrement by 1 and set Z.
        clr     ,-u ; Clear U after predecrement by 1 and set Z.
        sta     ,-u ; Store A in U after predecrement by 1.
        bra     menu_value_marker ; Continue at menu_value_marker.
; Options painter or filtered sound-switch control block; see the source-local entry contract.
menu_bonus_off
        leax    menu_bonus_off_value,pcr ; Point X at menu_bonus_off_value using a PC-relative address.
        incb ; Increment B and update N and Z.
; Options painter or filtered sound-switch control block; see the source-local entry contract.
menu_value_text
        lda     ,x+ ; Read the current source element into A and advance X.
        sta     ,-u ; Store A in U after predecrement by 1.
        decb ; Decrement B and update N and Z.
        bne     menu_value_text ; Branch to menu_value_text when B is nonzero.
; Insert the opening selector immediately before the first glyph of the selected value.
menu_value_marker
        lda     7,s ; Load A from S plus 7.
        cmpa    #44 ; Compare A with 44 to set branch flags.
        bne     menu_value_paint ; Branch to menu_value_paint if A differs from 44.
        deca ; Decrement A and update N and Z.
        sta     ,-u ; Store A in U after predecrement by 1.
; Paint all eight stack-buffered glyphs at the generated field destination.
menu_value_paint
        ldx     8,s ; Load X from S plus 8.
        leay    ,s ; Advance Y to S.
        ldb     #8 ; Use 8 in B.
        lbsr    stage_panel_text ; Draw a count-delimited run of authored panel glyphs.
        leas    10,s ; Adjust the stack pointer to S plus 10.
        ; The five value rows are separated by two 40-cell rows (2560 bytes).
        leax    2528,x ; Advance X to X plus 2528.
        inc     $D1 ; Increment painted row index and update N and Z.
        lda     $D1 ; Read painted row index into A.
        cmpa    #5 ; Compare A with 5 to set branch flags.
        lblo    menu_value_row ; Branch to menu_value_row if A is below 5.
        lda     DISK_BUILD_FLAG ; Read disk build marker into A.
        cmpa    #$5A ; Compare A with $5A to set branch flags.
        beq     menu_paint_sound ; Branch to menu_paint_sound if A equals $5A.
        rts ; Return to the address on the system stack.

; Disk SOUND occupies unused row 18; the cartridge TMX remains untouched.
; === Subroutine ===
; Name: menu_paint_sound
; Type: Subroutine
; Category: Options and audio
; Summary: Draw the disk-only SOUND label in its fixed Options row.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: As for stage_panel_text.
; Clobbers: A, B, X, Y, CC
; Reads: Options selection and five label glyphs.
; Writes: BACK row 18 and glyph colour scratch.
; Side effects: Tail-calls the stage text painter.
; Invariants: The caller has verified the disk marker.
; Other entry points: None
; === End ===
menu_paint_sound
        lda     #7 ; Use 7 in A.
        ldb     MENU_SELECT ; Read menu select into B.
        cmpb    #6 ; Compare B with 6 to set branch flags.
        bne     menu_sound_colour ; Branch to menu_sound_colour if B differs from 6.
        lda     #10 ; Use 10 in A.
; Apply selected or unselected SOUND label colour.
menu_sound_colour
        sta     $29 ; Store A in glyph colour.
        leay    menu_sound_label,pcr ; Point Y at menu_sound_label using a PC-relative address.
        ldx     #$7A24           ; row 18, column 9
        ldb     #5 ; Use 5 in B.
        jmp     stage_panel_text ; Tail-transfer to stage_panel_text.

; Selection 8..12 identifies a Sound row independently of its visible index.
; MENU_EVENT and MENU_PREV are the existing edge/repeat and held-input bytes.
; Options painter or filtered sound-switch control block; see the source-local entry contract.
; === Subroutine ===
; Name: options_cycle_impl
; Type: Subroutine
; Category: Options and audio
; Summary: Dispatch repeated Sound input to visible-row movement or per-provider edits.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: Uses the menu retain or screen-change return.
; Clobbers: A, B, X, Y, U, CC
; Reads: Menu events and held bits, selected row, provider visibility and settings.
; Writes: Selection, provider parameters, dirty bits, or screen transition state.
; Side effects: May reinitialize the selected backend when its waveform changes.
; Invariants: Opposing held directions do not move or adjust along that axis.
; Other entry points: None
; === End ===
options_cycle_impl
        lda     MENU_EVENT ; Read menu event into A.
        bita    #32 ; Test A against 32 while preserving the accumulator.
        bne     menu_sound_back ; Branch to menu_sound_back if A and 32 have a set bit in common.
        ldb     MENU_SELECT ; Read menu select into B.
        bita    #16 ; Test A against 16 while preserving the accumulator.
        bne     menu_sound_enter ; Branch to menu_sound_enter if A and 16 have a set bit in common.
        ldb     MENU_PREV ; Read menu prev into B.
        andb    #3 ; Mask B with 3.
        cmpb    #3 ; Compare B with 3 to set branch flags.
        beq     menu_sound_horizontal ; Branch to menu_sound_horizontal if B equals 3.
        bita    #3 ; Test A against 3 while preserving the accumulator.
        bne     menu_sound_move ; Branch to menu_sound_move if A and 3 have a set bit in common.
menu_sound_horizontal
        ldb     MENU_PREV ; Read menu prev into B.
        andb    #12 ; Mask B with 12.
        cmpb    #12 ; Compare B with 12 to set branch flags.
        lbeq    menu_idle ; Branch to menu_idle if B equals 12.
        bita    #12 ; Test A against 12 while preserving the accumulator.
        lbeq    menu_idle ; Branch to menu_idle if A and 12 have no set bit in common.
        ldb     MENU_SELECT ; Read menu select into B.
        subb    #SOUND_FIRST ; Subtract SOUND_FIRST from B.
        lbeq    menu_sound_cycle_source ; Branch to menu_sound_cycle_source on zero.
        decb ; Decrement B and update N and Z.
        beq     menu_sound_wave ; Branch to menu_sound_wave when B is zero.
        decb ; Decrement B and update N and Z.
        beq     menu_sound_octave ; Branch to menu_sound_octave when B is zero.
        decb ; Decrement B and update N and Z.
        lbne    menu_idle ; Branch to menu_idle when B is nonzero.
        ldb     MENU_SOUND_MIX ; Read channel mix setting into B.
        bita    #4 ; Test A against 4 while preserving the accumulator.
        bne     menu_sound_mix_left ; Branch to menu_sound_mix_left if A and 4 have a set bit in common.
        incb ; Increment B and update N and Z.
        cmpb    #3 ; Compare B with 3 to set branch flags.
        blo     menu_sound_mix_save ; Branch to menu_sound_mix_save if B is below 3.
        clrb ; Clear B and set Z.
        bra     menu_sound_mix_save ; Continue at menu_sound_mix_save.
menu_sound_mix_left
        decb ; Decrement B and update N and Z.
        bpl     menu_sound_mix_save ; Branch to menu_sound_mix_save on nonnegative.
        ldb     #2 ; Use 2 in B.
menu_sound_mix_save
        stb     MENU_SOUND_MIX ; Store B in channel mix setting.
        lbra    menu_redraw ; Continue at menu_redraw.
menu_sound_octave
        lda     MENU_SOUND_OCTAVE ; Read octave setting into A.
        eora    #1 ; Toggle bits of A with 1.
        sta     MENU_SOUND_OCTAVE ; Store A in octave setting.
        lbra    menu_redraw ; Continue at menu_redraw.
menu_sound_wave
        lda     MENU_SOUND_WAVE ; Read waveform setting into A.
        eora    #1 ; Toggle bits of A with 1.
        sta     MENU_SOUND_WAVE ; Store A in waveform setting.
        ldb     MENU_SOUND_MODE ; Read selected backend ID into B.
        bra     menu_sound_apply ; Continue at menu_sound_apply.
menu_sound_enter
        cmpb    #SOUND_LAST ; Compare B with SOUND_LAST to set branch flags.
        lbne    menu_idle ; Branch to menu_idle if B differs from SOUND_LAST.
menu_sound_back
        lda     #PRESENTATION_MAP_OPTIONS ; Use PRESENTATION_MAP_OPTIONS in A.
        jmp     menu_change ; Tail-transfer to menu_change.

menu_sound_move
        bita    #1 ; Test A against 1 while preserving the accumulator.
        bne     menu_sound_up ; Branch to menu_sound_up if A and 1 have a set bit in common.
        lda     #1 ; Use 1 in A.
        bra     menu_sound_step_ready ; Continue at menu_sound_step_ready.
menu_sound_up
        lda     #-1 ; Use -1 in A.
menu_sound_step_ready
        ldb     MENU_SELECT ; Read menu select into B.
        ldx     #menu_sound_row_bits-SOUND_FIRST ; Point X at menu_sound_row_bits-SOUND_FIRST.
; Walk semantic row IDs with wrap-around. A provider-specific mask skips hidden rows without changing their IDs.
menu_sound_step
        pshs    a ; Save A on the system stack.
        addb    ,s ; Add memory at S to B.
        cmpb    #SOUND_FIRST ; Compare B with SOUND_FIRST to set branch flags.
        bhs     menu_sound_step_max ; Branch to menu_sound_step_max if B is at least SOUND_FIRST.
        ldb     #SOUND_LAST ; Use SOUND_LAST in B.
menu_sound_step_max
        cmpb    #SOUND_LAST ; Compare B with SOUND_LAST to set branch flags.
        bls     menu_sound_check_row ; Branch to menu_sound_check_row if B is at most SOUND_LAST.
        ldb     #SOUND_FIRST ; Use SOUND_FIRST in B.
menu_sound_check_row
        lda     b,x ; Load A from X indexed by B.
        lbsr    menu_sound_visible ; Test a semantic Sound row bit against the current provider's visible mask.
        puls    a ; Restore A from the system stack.
        beq     menu_sound_step ; Branch to menu_sound_step on zero.
        stb     MENU_SELECT ; Store B in menu select.
        lbra    menu_redraw ; Continue at menu_redraw.

; Z clear if A's row bit is set in the current provider mask. Preserve B/X.
; === Subroutine ===
; Name: menu_sound_visible
; Type: Subroutine
; Category: Options and audio
; Summary: Test a semantic Sound row bit against the current provider's visible mask.
; Deep dive: audio-events-and-backends
; Arguments: A=row bit.
; Returns: Z clear when visible. A, B and X are preserved.
; Clobbers: CC
; Reads: Provider index and row visibility table.
; Writes: None
; Side effects: None
; Invariants: Provider index is in the seven-entry mask table.
; Other entry points: None
; === End ===
menu_sound_visible
        pshs    b,x ; Save B, X on the system stack.
        ldb     MENU_SOUND_MODE ; Read selected backend ID into B.
        leax    menu_sound_row_masks,pcr ; Point X at menu_sound_row_masks using a PC-relative address.
        bita    b,x ; Test A against memory at X indexed by B while preserving the accumulator.
        puls    b,x,pc ; Restore B, X and return through the stacked PC.

menu_sound_cycle_source
        lda     DISK_BUILD_FLAG ; Read disk build marker into A.
        cmpa    #$5A ; Compare A with $5A to set branch flags.
        lbne    menu_idle ; Branch to menu_idle if A differs from $5A.
        lda     SOUND_DETECTED_MASK ; Read detected provider bitmask into A.
        anda    #$7F ; Mask A with $7F.
        lbeq    menu_idle ; Branch to menu_idle when A is zero.
        ldb     MENU_SOUND_MODE ; Read selected backend ID into B.
        cmpb    #7 ; Compare B with 7 to set branch flags.
        lbhs    menu_idle ; Branch to menu_idle if B is at least 7.
; Search the seven provider IDs in the requested direction until a detected provider is found.
menu_sound_next
        lda     MENU_EVENT ; Read menu event into A.
        bita    #4 ; Test A against 4 while preserving the accumulator.
        bne     menu_sound_previous ; Branch to menu_sound_previous if A and 4 have a set bit in common.
        incb ; Increment B and update N and Z.
        cmpb    #7 ; Compare B with 7 to set branch flags.
        blo     menu_sound_candidate ; Branch to menu_sound_candidate if B is below 7.
        clrb ; Clear B and set Z.
        bra     menu_sound_candidate ; Continue at menu_sound_candidate.
; Wrap a left move from GMC to Tandy SSC.
menu_sound_previous
        decb ; Decrement B and update N and Z.
        bpl     menu_sound_candidate ; Branch to menu_sound_candidate on nonnegative.
        ldb     #6 ; Use 6 in B.
; Filter the candidate by the retained boot detection mask.
menu_sound_candidate
        leax    menu_sound_bits,pcr ; Point X at menu_sound_bits using a PC-relative address.
        lda     b,x ; Load A from X indexed by B.
        bita    SOUND_DETECTED_MASK ; Test A against memory at detected provider bitmask while preserving the accumulator.
        beq     menu_sound_next ; Branch to menu_sound_next if A and memory at detected provider bitmask have no set bit in common.
menu_sound_apply
        lbsr    menu_sound_switch ; Validate the requested backend and execute a stack-resident bank-switch copy.
        lbra    menu_redraw ; Continue at menu_redraw.

; B = backend ID. Validate before any hardware write or stack allocation.
; === Subroutine ===
; Name: menu_sound_switch
; Type: Subroutine
; Category: Options and audio
; Summary: Validate the requested backend and execute a stack-resident bank-switch copy.
; Deep dive: audio-events-and-backends
; Arguments: B=backend ID.
; Returns: None
; Clobbers: A, B, X, Y, CC on the switching path.
; Reads: Disk marker, detection bits and stack-copy template.
; Writes: Transient stack copy and backend state through the gate.
; Side effects: May mute and initialize hardware through menu_sound_gate.
; Invariants: Rejects non-disk, out-of-range, or undetected IDs before changing any audio hardware.
; Other entry points: None
; === End ===
menu_sound_switch
        lda     DISK_BUILD_FLAG ; Read disk build marker into A.
        cmpa    #$5A ; Compare A with $5A to set branch flags.
        bne     menu_sound_reject ; Branch to menu_sound_reject if A differs from $5A.
        cmpb    #7 ; Compare B with 7 to set branch flags.
        bhs     menu_sound_reject ; Branch to menu_sound_reject if B is at least 7.
        leax    menu_sound_bits,pcr ; Point X at menu_sound_bits using a PC-relative address.
        lda     b,x ; Load A from X indexed by B.
        bita    SOUND_DETECTED_MASK ; Test A against memory at detected provider bitmask while preserving the accumulator.
        beq     menu_sound_reject ; Branch to menu_sound_reject if A and memory at detected provider bitmask have no set bit in common.
        pshs    b ; Save B on the system stack.
        leas    -(menu_sound_gate_end-menu_sound_gate),s ; Reserve or release the local stack workspace at S plus -(menu_sound_gate_end-menu_sound_gate).
        leax    menu_sound_gate,pcr ; Point X at menu_sound_gate using a PC-relative address.
        leay    ,s ; Advance Y to S.
        ldb     #menu_sound_gate_end-menu_sound_gate ; Use menu_sound_gate_end-menu_sound_gate in B.
; Copy the position-independent gate to the system stack. Its instructions remain visible while PAR5 serves the audio backend.
menu_sound_gate_copy
        lda     ,x+ ; Read the current source element into A and advance X.
        sta     ,y+ ; Store A in Y with postincrement by 1.
        decb ; Decrement B and update N and Z.
        bne     menu_sound_gate_copy ; Branch to menu_sound_gate_copy when B is nonzero.
        ldb     menu_sound_gate_end-menu_sound_gate,s ; Load B from S plus menu_sound_gate_end-menu_sound_gate.
        leax    ,s ; Advance X to S.
        jsr     ,x ; Call the address in X.
        leas    menu_sound_gate_end-menu_sound_gate+1,s ; Adjust the stack pointer to S plus menu_sound_gate_end-menu_sound_gate+1.
; Return without side effects for a rejected backend.
menu_sound_reject
        rts ; Return to the address on the system stack.

; Position-independent template: runs only from the unbanked system stack.
; The stack owns this temporary code until PAR5=$24 and its call has returned.
; === Subroutine ===
; Name: menu_sound_gate
; Type: Subroutine
; Category: Options and audio
; Summary: Switch active audio backends while executing from unbanked stack memory.
; Deep dive: audio-events-and-backends
; Arguments: B=validated backend ID. PC is inside the stack copy.
; Returns: PAR5=$24. The incoming driver's FIRQ mask is retained.
; Clobbers: A, X and any driver-initialization clobbers. B is saved by the gate itself.
; Reads: Outgoing page, backend page and slot tables, and cartridge select state.
; Writes: Active page, backend mode, PAR5, hardware state, and eligible SCS bits.
; Side effects: Masks IRQ and FIRQ around backend change, then calls outgoing mute and incoming init.
; Invariants: The opcode template uses position-independent branching and restores caller IRQ state
;   before returning to banked code.
; Other entry points: None
; === End ===
menu_sound_gate
        pshs    cc,b ; Save CC, B on the system stack.
        orcc    #$50 ; Mask IRQ and FIRQ for the banked handoff.
        lda     AUDIO_ACTIVE_PAGE ; Read active audio code page into A.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        jsr     AUDIO_MUTE_BANKED ; outgoing mute, including sampled FIRQ
        ldb     1,s ; Load B from S plus 1.
        stb     MENU_SOUND_MODE ; Store B in selected backend ID.
        ldx     #SOUND_BACKEND_PAGES ; Point X at SOUND_BACKEND_PAGES.
        lda     b,x ; Load A from X indexed by B.
        sta     AUDIO_ACTIVE_PAGE ; Store A in active audio code page.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        ldx     #SOUND_BACKEND_SLOTS ; Point X at SOUND_BACKEND_SLOTS.
        ldb     b,x ; Load B from X indexed by B.
        cmpb    #4 ; Compare B with 4 to set branch flags.
        bhs     menu_sound_gate_init ; Branch to menu_sound_gate_init if B is at least 4.
        lda     $FF7F ; Read cartridge slot control register into A.
        anda    #$FC            ; replace only SCS; retain CTS and other bits
        pshs    b ; Save B on the system stack.
        ora     ,s+ ; Combine A with memory at S with postincrement by 1.
        sta     $FF7F ; Apply the new SCS slot bits while retaining the other slot controls.
; Initialize the new mapped page after any MPI SCS update.
menu_sound_gate_init
        jsr     AUDIO_INIT_BANKED ; exits through the unbanked gateway
        ; Preserve caller IRQ state, but retain the new driver's FIRQ mask.
        tfr     cc,a ; Copy CC into A without changing flags.
        anda    #$40 ; Mask A with $40.
        ldb     ,s ; Load B from S.
        andb    #$BF ; Mask B with $BF.
        pshs    a ; Save A on the system stack.
        orb     ,s+ ; Combine B with memory at S with postincrement by 1.
        stb     ,s ; Store B in S.
        lda     #$24 ; Make the page-$24 presentation helper executable through PAR5.
        sta     PAR5 ; Switch the PAR5 mapping to the page in A.
        puls    cc,b,pc ; Restore CC, B and return through the stacked PC.
menu_sound_gate_end

; === Table ===
; Name: menu_sound_bits
; Type: Table
; Category: Authored display and input data
; Summary: One detection-mask bit per backend ID.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Provider cycling and switch validation.
; Writes: None
; Side effects: None
; Invariants: Contains seven entries ordered by backend ID.
; === End ===
menu_sound_bits
        fcb     1,2,4,8,16,32,64

; === Table ===
; Name: menu_sound_label
; Type: Table
; Category: Authored display and input data
; Summary: Five authored glyphs for the plain Options SOUND label.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: menu_paint_sound.
; Writes: None
; Side effects: None
; Invariants: Uses an explicit glyph count.
; === End ===
menu_sound_label
        fcb     28,24,30,23,13

; === Table ===
; Name: menu_sound_row_bits
; Type: Table
; Category: Authored display and input data
; Summary: One bit for each semantic Sound row.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound navigation.
; Writes: None
; Side effects: None
; Invariants: Index is semantic row minus SOUND_FIRST.
; === End ===
menu_sound_row_bits
        fcb     1,2,4,8,16

; === Table ===
; Name: menu_sound_row_masks
; Type: Table
; Category: Authored display and input data
; Summary: Provider-specific Sound visibility masks.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound navigation and painter handoff.
; Writes: None
; Side effects: None
; Invariants: Rows use fixed bits and every provider exposes BACK.
; === End ===
menu_sound_row_masks
        fcb     $19,$1D,$1F,$1F,$11,$19,$19

; The original BACK label is the only Options text above $8000.
; Clear it before borrowing PAR4, then restore the prepared BACK mapping.
; === Subroutine ===
; Name: menu_paint_sound_submenu
; Type: Subroutine
; Category: Options and audio
; Summary: Erase the old BACK label and map the separate Sound painter through PAR4.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: PAR4 and CC restored.
; Clobbers: A, B, X, Y, U
; Reads: Provider mask, existing Options BACK span, and Sound panel page constant.
; Writes: Prepared BACK pixels and transient PAR4 mapping.
; Side effects: Masks IRQ while PAR4 hosts panel code.
; Invariants: The mapped painter only touches destinations below the borrowed aperture.
; Other entry points: None
; === End ===
menu_paint_sound_submenu
        leay    menu_sound_blank,pcr ; Point Y at menu_sound_blank using a PC-relative address.
        ldx     #$8448 ; Point X at $8448.
        ldb     #4 ; Use 4 in B.
        lbsr    stage_panel_text ; Draw a count-delimited run of authored panel glyphs.
        pshs    cc ; Save the interrupt masks and condition flags before taking the mapping.
        orcc    #$10 ; Mask IRQ while the hardware window or shared state is borrowed.
        lda     PAR4 ; Read GIME PAR4 page register into A.
        pshs    a ; Save A on the system stack.
        lda     #SOUND_PANEL_PAGE ; Use SOUND_PANEL_PAGE in A.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        ldb     MENU_SOUND_MODE ; Read selected backend ID into B.
        leax    menu_sound_row_masks,pcr ; Point X at menu_sound_row_masks using a PC-relative address.
        lda     b,x ; Load A from X indexed by B.
        jsr     SOUND_PANEL_PAINT ; Call SOUND_PANEL_PAINT.
        puls    a ; Restore A from the system stack.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        puls    cc,pc ; Restore caller flags and return to the stacked address.

; === Table ===
; Name: menu_sound_blank
; Type: Table
; Category: Authored display and input data
; Summary: Four space glyphs used to erase the Options BACK label.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: menu_paint_sound_submenu.
; Writes: None
; Side effects: None
; Invariants: The clear runs before PAR4 is borrowed.
; === End ===
menu_sound_blank
        fcb     36,36,36,36

options_phase_end
        ifgt options_phase_end-$BF80
        error "Options tail exceeds $BCD0-$BF7F"
        endc
        else
        ifne    HIGHSCORE_PHASE_HELPER

; Page-$23 high-score helper.  It remains mapped only while the low-RAM
; high-score owner calls it.  All calls that may change PAR5 return through
; presentation_page24_resume in resident code.
SND_DATA equ $FF41

        include "two_player.inc"

        org     HIGHSCORE_PHASE_HELPER_ADDRESS

; === Subroutine ===
; Name: highscore_phase_tick
; Type: Subroutine
; Category: Presentation
; Summary: Dispatch the banked presentation tick and apply Name Entry timer changes to both
;   framebuffer owners. The build binds HIGHSCORE_PHASE_HELPER_ADDRESS to this entry.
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
; === End ===
highscore_phase_tick
        ; Attract uses the same page-$23 logo strips; decorative actors remain
        ; owned by the low-RAM overlay after this resident-gateway call returns.
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with PRESENTATION_MAP_ATTRACT to set branch flags.
        lbeq    logo_tick ; Branch to logo_tick if A equals PRESENTATION_MAP_ATTRACT.
        lda     PRES_MODE ; Read pres mode into A.
        cmpa    #5 ; Compare A with 5 to set branch flags.
        lbeq    menu_tick ; Branch to menu_tick if A equals 5.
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
        ifeq COMPLETE_PHASE_AUX
        cmpa    #2 ; Compare A with 2 to set branch flags.
        lbeq    highscore_tick_second ; Branch to highscore_tick_second if A equals 2.
        tsta ; Set N and Z from A.
        bne     highscore_timer_frame ; Branch to highscore_timer_frame when A is nonzero.
        lda     #$9F ; Use $9F in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        endc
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
        jmp     PRES_HIGHSCORE_FB_PREPARE ; Prepare BACK through the low-RAM High Score gateway.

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

; The reserved continuation interval ends at $AD00. This logo clock occupies
; its fitted 80-byte range without changing the mapped owner or return path.
; Raw lwasm concatenates ORG regions, so retain zero padding before the fixed
; continuation label after the clock.
; Retain elapsed VBLANK time independently of PRES_TIMER, which also drives
; high-score text. $A8FD-$A8FF is the reserved three-byte logo-clock slot.
; === Subroutine ===
; Name: logo_vbord_clock
; Type: Subroutine
; Category: Presentation
; Summary: Derive the shared logo phase from the vertical blank frame counter.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: A=phase, either zero or one.
; Clobbers: A, B, U, X. CC is restored.
; Reads: FRAMES, PRES_SCREEN, PAR4, and the three-byte clock on page $34.
; Writes: Clock epoch and token. Invalidates both logo-owner phase bytes when the screen changes.
; Side effects: Masks IRQ while reading the frame counter and temporarily maps page $34 through PAR4.
; Invariants: Restores caller PAR4 and CC. Every complete 31-frame interval flips phase. Leaves the
;   screen timer and actor phase alone.
; Other entry points: None
; === End ===
logo_vbord_clock
        pshs    cc ; Save the interrupt masks and condition flags before taking the mapping.
        orcc    #$10 ; Mask IRQ while the hardware window or shared state is borrowed.
        lda     PAR4 ; Read GIME PAR4 page register into A.
        pshs    a ; Save A on the system stack.
        lda     #$34 ; Borrow PAR4 as an alias for state on physical page $34.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        ldu     FRAMES ; Read IRQ-owned frame counter into U.
        lda     PRES_SCREEN ; Read pres screen into A.
        lsla ; Shift A left and put the outgoing bit in carry.
        ora     #$80 ; Combine A with $80.
        tfr     a,b ; Copy A into B without changing flags.
        ldx     #$88FD ; Point X at $88FD.
        eora    2,x ; Toggle bits of A with memory at X plus 2.
        anda    #$FE ; Mask A with $FE.
        bne     logo_vbord_init ; Branch to logo_vbord_init when A is nonzero.
; Use unsigned modular subtraction to measure elapsed frames. Keep unconsumed fractional time by advancing the saved epoch by 31.
logo_vbord_advance
        tfr     u,d ; Copy U into D without changing flags.
        subd    ,x ; Subtract memory at X from D.
        cmpd    #31 ; Compare D with 31 to set branch flags.
        blo     logo_vbord_return ; Branch to logo_vbord_return if D is below 31.
        ldd     ,x ; Load D from X.
        addd    #31 ; Add 31 to D.
        std     ,x ; Store D in X.
        lda     2,x ; Load A from X plus 2.
        eora    #1 ; Toggle bits of A with 1.
        sta     2,x ; Store A in X plus 2.
        bra     logo_vbord_advance ; Continue at logo_vbord_advance.
logo_vbord_init
        stu     ,x ; Store U in X.
        stb     2,x ; Store B in X plus 2.
        lda     #$FF ; Use $FF in A.
        sta     $D2 ; Store A in owner-A logo phase cache.
        sta     PRES_NAME_OWNER ; Store A in pres name owner.
logo_vbord_return
        ldb     2,x ; Load B from X plus 2.
        andb    #1 ; Mask B with 1.
        puls    a ; Restore A from the system stack.
        sta     PAR4 ; Switch the PAR4 mapping to the page in A.
        tfr     b,a ; Copy B into A without changing flags.
        puls    cc,pc ; Restore caller flags and return to the stacked address.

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
        ifeq COMPLETE_PHASE_AUX
        lda     #$86 ; Use $86 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     #$35 ; Use $35 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     #$91 ; Use $91 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        endc
        lda     PRES_NAME_TIMER_BOX ; Read pres name timer box into A.
        cmpa    #PRESENTATION_NAME_ENTRY_TIMER_COUNT ; Compare A with PRESENTATION_NAME_ENTRY_TIMER_COUNT to set branch flags.
        bhs     highscore_commit_done ; Branch to highscore_commit_done if A is at least PRESENTATION_NAME_ENTRY_TIMER_COUNT.
highscore_phase_hold
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.
highscore_phase_busy
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.

        ifeq COMPLETE_PHASE_AUX
highscore_tick_second
        lda     #$8A ; Use $8A in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     #$23 ; Use $23 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lda     #$92 ; Use $92 in A.
        sta     SND_DATA ; Send the sound control byte in A to the legacy audio port.
        lbra    highscore_timer_frame ; Continue at highscore_timer_frame.
        endc

; After acceptance or timeout, commit if qualified and hand off to the next Name Entry or ranking screen. The complete profile first gives acceptance audio time to finish.
highscore_commit_done
        ifne COMPLETE_PHASE_AUX
        lda     PRES_MODE ; Read pres mode into A.
        cmpa    #MODE_NAME ; Compare A with MODE_NAME to set branch flags.
        bne     highscore_audio_done ; Branch to highscore_audio_done if A differs from MODE_NAME.
        tst     PRES_NAME_FLAGS ; Set N and Z from pres name flags.
        bne     highscore_audio_query ; Branch to highscore_audio_query when pres name flags is nonzero.
        lda     #2 ; Use 2 in A.
        sta     PRES_NAME_FLAGS ; Store A in pres name flags.
highscore_audio_query
        jsr     AUDIO_GUARD_RAM ; Call AUDIO_GUARD_RAM.
        bne     highscore_phase_busy ; Branch to highscore_phase_busy on nonzero.
highscore_audio_done
        endc
        lbsr    highscore_commit_name ; Insert the pending score and name, shifting records from the bottom toward the insertion point.
        lda     PLAYER_COUNT ; Read PLAYER_COUNT into A.
        cmpa    #2 ; Compare A with 2 to set branch flags.
        lbeq    highscore_next_player ; Branch to highscore_next_player if A equals 2.
highscore_show_table
        lda     #MAP_HIGH_SCORE ; Use MAP_HIGH_SCORE in A.
        bra     highscore_switch_screen ; Continue at highscore_switch_screen.

; Count the 180-tick Game Over dwell before choosing the next screen.
highscore_gameover_tick
        ldd     PRES_TIMER ; Read pres timer into D.
        addd    #1 ; Add 1 to D.
        std     PRES_TIMER ; Store D in pres timer.
        cmpd    #180 ; Compare D with 180 to set branch flags.
        blo     highscore_phase_hold ; Branch to highscore_phase_hold if D is below 180.
        lda     PLAYER_COUNT ; Read PLAYER_COUNT into A.
        cmpa    #2 ; Compare A with 2 to set branch flags.
        bne     highscore_single_player ; Branch to highscore_single_player if A differs from 2.
        jsr     TP_MAIN_AFTER_OVER ; Call TP_MAIN_AFTER_OVER.
        tsta ; Set N and Z from A.
        lbeq    highscore_next_player ; Branch to highscore_next_player when A is zero.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use PRESENTATION_MAP_LEVEL_START in A.
        bra     highscore_switch_screen ; Continue at highscore_switch_screen.
highscore_single_player
        bsr     highscore_prepare_name ; Initialize the ranking records if needed, qualify the live score, and reset pending name state.
        lda     PRES_INSERT ; Read pending insertion rank into A.
        inca ; Increment A and update N and Z.
        beq     highscore_show_table ; Branch to highscore_show_table when A is zero.
highscore_name_screen
        lda     #MAP_ENTER_HIGH_SCORE ; Use MAP_ENTER_HIGH_SCORE in A.
highscore_switch_screen
        pshs    a ; Save A on the system stack.
        ldd     #highscore_after_name_start ; Use highscore_after_name_start in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        puls    a ; Restore A from the system stack.
        ldx     #PRES_MAIN_PAGE24_RESUME ; Point X at resident gateway back to the page-$24 continuation.
        pshs    x ; Save X on the system stack.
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
; Invariants: Ranks compare most significant byte first. Equal scores qualify ahead of existing equals.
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
        ldb     #9 ; Use 9 in B.
highscore_prepare_row
        lda     #1 ; Use 1 in A.
        sta     ,u+ ; Store A in U with postincrement by 1.
        clr     ,u+ ; Clear U with postincrement by 1 and set Z.
        clr     ,u+ ; Clear U with postincrement by 1 and set Z.
        ldx     #highscore_default_name_data ; Point X at highscore default name data.
        ldy     #7 ; Point Y at 7.
highscore_prepare_default
        lda     ,x+ ; Read the current source element into A and advance X.
        sta     ,u+ ; Store A in U with postincrement by 1.
        leay    -1,y ; Count down the remaining rows or bytes in Y and set Z when exhausted.
        bne     highscore_prepare_default ; Branch to highscore_prepare_default on nonzero.
        decb ; Decrement B and update N and Z.
        bne     highscore_prepare_row ; Branch to highscore_prepare_row when B is nonzero.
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
        bhs     highscore_qualify_found ; Branch to highscore_qualify_found if A is at least memory at X plus 2.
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
; Side effects: For a qualified insertion, borrows PAR4 with IRQ masked. The complete path calls the TOP
;   refresh helper.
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
        ldu     #PRES_HIGHSCORE_ALIAS ; Point U at pres highscore alias.
        jsr     PRES_MAIN_HUD_TOP_REFRESH ; Refresh the HUD TOP value from row one.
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

; === Subroutine ===
; Name: stage_select
; Type: Subroutine
; Category: Presentation
; Summary: Copy the current stage into the shared panel scratch byte.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: A contains the stage byte.
; Clobbers: A, CC
; Reads: Gameplay stage at $24.
; Writes: PRES_TMP_H.
; Side effects: None
; Invariants: The source stage byte is preserved.
; Other entry points: None
; === End ===
stage_select
        lda $24 ; Read stage byte into A.
        sta PRES_TMP_H ; Store A in first presentation scratch byte.
        rts ; Return to the address on the system stack.
; BUG-108: draw the insertion-rank ordinal during hidden row12 hydration.
; Select only544 phrase,768 left rank,576 part and608 value hidden name slices; default returns without painting.
; === Subroutine ===
; Name: stage_name_dispatch
; Type: Subroutine
; Category: Presentation
; Summary: Dispatch Enter High Score ordinal and text draws by the current map loader slice.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Map load offset and the qualified insertion index.
; Writes: Text pixels and stage formatting scratch on a matching slice.
; Side effects: May tail-call a stage text renderer.
; Invariants: Unrelated slices leave the authored destination pixels alone.
; Other entry points: None
; === End ===
stage_name_dispatch
        ldd $AA ; Read map loader offset into D.
        cmpd #544 ; Compare D with 544 to set branch flags.
        beq name_phrase_rank ; Branch to name_phrase_rank if D equals 544.
        cmpd #768 ; Compare D with 768 to set branch flags.
        beq name_left_rank ; Branch to name_left_rank if D equals 768.
        cmpd #576 ; Compare D with 576 to set branch flags.
        lbeq stage_name_schedule_ready ; Branch to stage_name_schedule_ready if D equals 576.
        cmpd #608 ; Compare D with 608 to set branch flags.
        lbeq stage_name_schedule_ready ; Branch to stage_name_schedule_ready if D equals 608.
        rts ; Return to the address on the system stack.
; Select approved BUG108 row12 x1-3 destination and continue existing glyph-text renderer path.
name_phrase_rank
        ldx #$5C04 ; Point X at $5C04.
        bra name_rank_format ; Continue at name_rank_format.
; Select separate BUG110 row18 x1-3 destination after its base cells retire.
name_left_rank
        ldx #$7A04 ; Point X at $7A04.
        bra name_rank_format ; Continue at name_rank_format.

; Select existing red1 mask colour and the current three-byte raw ordinal record; tail-call existing stage_panel_text.
name_rank_format
        lda #1 ; Use 1 in A.
        sta $29 ; Store A in glyph colour.
        lda PRES_INSERT ; Read pending insertion rank into A.
        ldb #3 ; Use 3 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        leay name_rank_data,pcr ; Point Y at name_rank_data using a PC-relative address.
        leay d,y ; Advance Y to Y indexed by D.
        ldb #3 ; Use 3 in B.
        lbra stage_panel_text ; Continue at stage_panel_text.

; === Table ===
; Name: name_rank_data
; Type: Table
; Category: Authored display and input data
; Summary: Three authored glyphs per insertion rank, from TOP through 9TH.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Name Entry rank formatter.
; Writes: None
; Side effects: None
; Invariants: Index is three times PRES_INSERT for a qualified score.
; === End ===
name_rank_data
        fcb 29,24,25
        fcb 2,23,13
        fcb 3,27,13
        fcb 4,29,17
        fcb 5,29,17
        fcb 6,29,17
        fcb 7,29,17
        fcb 8,29,17
        fcb 9,29,17

; The resident reader returns U/B, leaving only the PAR4 alias wrapper here.
; === Subroutine ===
; Name: highscore_next_player
; Type: Subroutine
; Category: Scores and turns
; Summary: Find the next finished two-player score that qualifies for name entry.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: Continues into the Name Entry or High Score screen handoff.
; Clobbers: A, B, X, Y, U, CC
; Reads: Finished-player queue, current candidate identity, and ranking table.
; Writes: Candidate score and name state, qualification bits, and next screen state.
; Side effects: Repeatedly calls the resident queue reader until a candidate qualifies or the queue is
;   empty.
; Invariants: A rejected candidate does not enter Name Entry.
; Other entry points: None
; === End ===
highscore_next_player
        jsr     TP_MAIN_NAME_NEXT ; Call TP_MAIN_NAME_NEXT.
        tsta ; Set N and Z from A.
        lbeq    highscore_show_table ; Branch to highscore_show_table when A is zero.
        lbsr    highscore_prepare_name ; Initialize the ranking records if needed, qualify the live score, and reset pending name state.
        lda     PRES_INSERT ; Read pending insertion rank into A.
        inca ; Increment A and update N and Z.
        beq     highscore_next_player ; Branch to highscore_next_player when A is zero.
        lda     PLAYER_NAME ; Read PLAYER_NAME into A.
        inca ; Increment A and update N and Z.
        ora     PLAYER_QUALIFY ; Combine A with memory at PLAYER_QUALIFY.
        sta     PLAYER_QUALIFY ; Store A in PLAYER_QUALIFY.
        lbra    highscore_name_screen ; Continue at highscore_name_screen.
        rmb     $B080-*
; BUG-035: called during hidden level-start hydration, before publication.
; Uses the existing page-$24 helper and resident vegetable sprite/blitter.
; === Subroutine ===
; Name: stage_panel_draw
; Type: Subroutine
; Category: Presentation
; Summary: Enter the fixed helper vector for finish-of-load panel painting.
; Deep dive: screen-flow-and-intermissions
; Arguments: Same as menu_load_finish.
; Returns: Same as menu_load_finish.
; Clobbers: As for menu_load_finish.
; Reads: Current screen and its panel data.
; Writes: Prepared BACK.
; Side effects: Tail-jumps to the panel painter.
; Invariants: The vector remains at the start of the fixed helper entry area.
; Other entry points: None
; === End ===
stage_panel_draw
        jmp menu_load_finish ; Tail-transfer to menu_load_finish.

; === Subroutine ===
; Name: stage_panel_slice_entry
; Type: Subroutine
; Category: Presentation
; Summary: Enter the fixed helper vector for slice-specific panel work.
; Deep dive: screen-flow-and-intermissions
; Arguments: Same as stage_panel_slice.
; Returns: Same as stage_panel_slice.
; Clobbers: As for stage_panel_slice.
; Reads: Current screen and map loader offset.
; Writes: Prepared BACK where a slice owns dynamic fields.
; Side effects: Tail-jumps to the slice dispatcher.
; Invariants: The entry stays three bytes after stage_panel_draw.
; Other entry points: None
; === End ===
stage_panel_slice_entry
        jmp stage_panel_slice ; Tail-transfer to stage_panel_slice.
; FEAT-005 local branch boundary: menu scan entry.
; === Subroutine ===
; Name: menu_scan_entry
; Type: Subroutine
; Category: Presentation
; Summary: Enter the fixed helper vector for presentation input acquisition.
; Deep dive: screen-flow-and-intermissions
; Arguments: Same as menu_scan.
; Returns: Same as menu_scan.
; Clobbers: As for menu_scan.
; Reads: Keyboard and presentation state.
; Writes: Input history and eligible presentation state.
; Side effects: Tail-jumps to menu_scan.
; Invariants: The caller has mapped the page-$24 helper.
; Other entry points: None
; === End ===
menu_scan_entry
        jmp menu_scan ; Tail-transfer to menu_scan.

; === Subroutine ===
; Name: menu_tick_entry
; Type: Subroutine
; Category: Presentation
; Summary: Enter the fixed helper vector for menu and High Score interval dispatch.
; Deep dive: screen-flow-and-intermissions
; Arguments: Same as menu_tick.
; Returns: Same as menu_tick.
; Clobbers: As for menu_tick.
; Reads: Current screen, input edges, and timers.
; Writes: Menu, timer, or screen state.
; Side effects: Tail-jumps to menu_tick.
; Invariants: The caller has mapped the page-$24 helper.
; Other entry points: None
; === End ===
menu_tick_entry
        jmp menu_tick ; Tail-transfer to menu_tick.

; === Subroutine ===
; Name: stage_panel_slice
; Type: Subroutine
; Category: Presentation
; Summary: Select a scheduled panel action after the corresponding map cells have loaded.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Map offset, current screen, schedule, and current stage or ranking state.
; Writes: Prepared BACK pixels and per-slice scratch.
; Side effects: May hand off to the logo, ranking, or text painter.
; Invariants: Dispatch follows the screen's own slice geometry.
; Other entry points: None
; === End ===
stage_panel_slice
        lbsr presentation_panel_slice ; Initiate the High Score logo draw on its final map load slice.
        ldd $AA ; Read map loader offset into D.
        cmpd #960 ; Compare D with 960 to set branch flags.
        bne stage_panel_regular_slice ; Branch to stage_panel_regular_slice if D differs from 960.
        lda PRES_SCREEN ; Read pres screen into A.
        cmpa #PRESENTATION_MAP_HIGH_SCORE ; Compare A with PRESENTATION_MAP_HIGH_SCORE to set branch flags.
        bne stage_panel_regular_slice ; Branch to stage_panel_regular_slice if A differs from PRESENTATION_MAP_HIGH_SCORE.
        clr PRES_NAME_TIMER_PHASE ; Clear pres name timer phase and set Z.
        clr PRES_NAME_TIMER_BOX ; Clear pres name timer box and set Z.
        lbra highscore_logo_prepared ; Continue at highscore_logo_prepared.
stage_panel_regular_slice
        lda PRES_SCREEN ; Read pres screen into A.
        cmpa #PRESENTATION_MAP_HIGH_SCORE ; Compare A with PRESENTATION_MAP_HIGH_SCORE to set branch flags.
        lbeq ranking_schedule_tick ; Branch to ranking_schedule_tick if A equals PRESENTATION_MAP_HIGH_SCORE.
        lda PRES_SCREEN ; Read pres screen into A.
        cmpa #PRESENTATION_MAP_LEVEL_START ; Compare A with PRESENTATION_MAP_LEVEL_START to set branch flags.
        beq stage_name_schedule_ready ; Branch to stage_name_schedule_ready if A equals PRESENTATION_MAP_LEVEL_START.
        cmpa #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Compare A with PRESENTATION_MAP_ENTER_HIGH_SCORE to set branch flags.
        bne  stage_slice_return ; Branch to stage_slice_return if A differs from PRESENTATION_MAP_ENTER_HIGH_SCORE.
        lbra stage_name_dispatch ; Continue at stage_name_dispatch.
stage_name_schedule_ready
        ldd $AA ; Read map loader offset into D.
        leay stage_schedule,pcr ; Point Y at stage_schedule using a PC-relative address.
; Match the current map offset before writing any cells. The map loader has already filled the matching authored destination.
stage_schedule_find
        cmpd ,y ; Compare D with memory at Y to set branch flags.
        beq stage_schedule_found ; Branch to stage_schedule_found if D equals memory at Y.
        leay 8,y ; Advance Y to Y plus 8.
        cmpy #stage_schedule_end ; Compare Y with stage_schedule_end to set branch flags.
        blo stage_schedule_find ; Branch to stage_schedule_find if Y is below stage_schedule_end.
        rts ; Return to the address on the system stack.
stage_schedule_found
        leay 2,y ; Advance Y to Y plus 2.
        lbsr stage_select ; Copy the current stage into the shared panel scratch byte.
        ldx ,y ; Load X from Y.
        lda 5,y ; Load A from Y plus 5.
        sta $29 ; Store A in glyph colour.
        lda 2,y ; Load A from Y plus 2.
        cmpa #1 ; Compare A with 1 to set branch flags.
        beq stage_slice_part ; Branch to stage_slice_part if A equals 1.
        pshs x ; Save X on the system stack.
        ldb 3,y ; Load B from Y plus 3.
        stb PRES_TMP_M ; Store B in second presentation scratch byte.
        ldb 4,y ; Load B from Y plus 4.
        stb PRES_TMP_L ; Store B in third presentation scratch byte.
        cmpa #4 ; Compare A with 4 to set branch flags.
        beq stage_slice_luck ; Branch to stage_slice_luck if A equals 4.
        pshs a ; Save A on the system stack.
        lda PRES_TMP_H ; Read first presentation scratch byte into A.
        bne stage_slice_nonzero ; Branch to stage_slice_nonzero on nonzero.
        inca ; Increment A and update N and Z.
stage_slice_nonzero
        cmpa #18 ; Compare A with 18 to set branch flags.
        bls stage_slice_index ; Branch to stage_slice_index if A is at most 18.
        lda #18 ; Use 18 in A.
stage_slice_index
        deca ; Decrement A and update N and Z.
        ldb #20 ; Use 20 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        leay stage_panel_records,pcr ; Point Y at stage_panel_records using a PC-relative address.
        leay d,y ; Advance Y to Y indexed by D.
        puls a ; Restore A from the system stack.
        cmpa #3 ; Compare A with 3 to set branch flags.
        bne stage_slice_offset ; Branch to stage_slice_offset if A differs from 3.
        leay 16,y ; Advance Y to Y plus 16.
        bra stage_slice_offset ; Continue at stage_slice_offset.
stage_slice_luck
        leay stage_panel_good_luck,pcr ; Point Y at stage_panel_good_luck using a PC-relative address.
stage_slice_offset
        ldb PRES_TMP_M ; Read second presentation scratch byte into B.
        leay b,y ; Advance Y to Y indexed by B.
        ldb PRES_TMP_L ; Read third presentation scratch byte into B.
        puls x ; Restore X from the system stack.
        lbra stage_panel_text ; Continue at stage_panel_text.
stage_slice_part
        lbra stage_panel_number ; Continue at stage_panel_number.
stage_slice_return
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: stage_panel_finish
; Type: Subroutine
; Category: Presentation
; Summary: Paint stage or player fields after the map load reaches the finish callback.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Screen ID and stage data. The complete path also reads player identity and HUD state.
; Writes: Prepared BACK, panel formatting scratch, and complete-path HUD snapshot.
; Side effects: May invoke the vegetable, letter, and shared HUD painters.
; Invariants: The map load owns BACK when these dynamic overlays are added.
; Other entry points: None
; === End ===
stage_panel_finish
        lda PLAYER_COUNT ; Read PLAYER_COUNT into A.
        cmpa #2 ; Compare A with 2 to set branch flags.
        bne stage_panel_finish_screen ; Branch to stage_panel_finish_screen if A differs from 2.
        lda PRES_SCREEN ; Read pres screen into A.
        ldx #$6140 ; Point X at $6140.
        ldb ACTIVE_PLAYER ; Read ACTIVE_PLAYER into B.
        cmpa #PRESENTATION_MAP_GAME_OVER ; Compare A with PRESENTATION_MAP_GAME_OVER to set branch flags.
        beq stage_player_label ; Branch to stage_player_label if A equals PRESENTATION_MAP_GAME_OVER.
        ldx #$2A40 ; Point X at $2A40.
        cmpa #PRESENTATION_MAP_LEVEL_START ; Compare A with PRESENTATION_MAP_LEVEL_START to set branch flags.
        beq stage_player_label ; Branch to stage_player_label if A equals PRESENTATION_MAP_LEVEL_START.
        cmpa #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Compare A with PRESENTATION_MAP_ENTER_HIGH_SCORE to set branch flags.
        bne stage_panel_finish_screen ; Branch to stage_panel_finish_screen if A differs from PRESENTATION_MAP_ENTER_HIGH_SCORE.
        ldx #$2A40 ; Point X at $2A40.
        ldb PLAYER_NAME ; Read PLAYER_NAME into B.
stage_player_label
        pshs b ; Save B on the system stack.
        lda #8 ; Use 8 in A.
        sta $29 ; Store A in glyph colour.
        leay stage_player_text,pcr ; Point Y at stage_player_text using a PC-relative address.
        ldb #7 ; Use 7 in B.
        lbsr stage_panel_text ; Draw a count-delimited run of authored panel glyphs.
        puls a ; Restore A from the system stack.
        inca ; Increment A and update N and Z.
        lbsr stage_panel_char ; Translate an authored glyph and paint its resident mask.
stage_panel_finish_screen
        lda PRES_SCREEN ; Read pres screen into A.
        cmpa #PRESENTATION_MAP_ENTER_HIGH_SCORE ; Compare A with PRESENTATION_MAP_ENTER_HIGH_SCORE to set branch flags.
        beq stage_name_pending_score ; Branch to stage_name_pending_score if A equals PRESENTATION_MAP_ENTER_HIGH_SCORE.
        cmpa #PRESENTATION_MAP_LEVEL_START ; Compare A with PRESENTATION_MAP_LEVEL_START to set branch flags.
        beq stage_name_sprite_selected ; Branch to stage_name_sprite_selected if A equals PRESENTATION_MAP_LEVEL_START.
        cmpa #PRESENTATION_MAP_INSTRUCTIONS ; Compare A with PRESENTATION_MAP_INSTRUCTIONS to set branch flags.
        beq stage_finish_instructions ; Branch to stage_finish_instructions if A equals PRESENTATION_MAP_INSTRUCTIONS.
        cmpa #PRESENTATION_MAP_GAME_OVER ; Compare A with PRESENTATION_MAP_GAME_OVER to set branch flags.
        beq stage_finish_game_over ; Branch to stage_finish_game_over if A equals PRESENTATION_MAP_GAME_OVER.
        rts ; Return to the address on the system stack.
stage_finish_instructions
        lda #PRESENTATION_HUD_DRAW_ALL ; Use PRESENTATION_HUD_DRAW_ALL in A.
        clrb ; Clear B and set Z.
        jmp PRES_MAIN_SHARED_HUD ; Tail-transfer to PRES_MAIN_SHARED_HUD.
stage_finish_game_over
        jsr PRES_MAIN_HUD_CAPTURE_PLAYER ; Call PRES_MAIN_HUD_CAPTURE_PLAYER.
        lda #PRESENTATION_HUD_DRAW_ALL ; Use PRESENTATION_HUD_DRAW_ALL in A.
        clrb ; Clear B and set Z.
        jmp PRES_MAIN_SHARED_HUD ; Tail-transfer to PRES_MAIN_SHARED_HUD.
stage_name_sprite_selected
        lbsr stage_select ; Copy the current stage into the shared panel scratch byte.
        lda PRES_TMP_H ; Read first presentation scratch byte into A.
        bne stage_finish_nonzero ; Branch to stage_finish_nonzero on nonzero.
        inca ; Increment A and update N and Z.
stage_finish_nonzero
        cmpa #18 ; Compare A with 18 to set branch flags.
        bls stage_finish_index ; Branch to stage_finish_index if A is at most 18.
        lda #18 ; Use 18 in A.
stage_finish_index
        deca ; Decrement A and update N and Z.
        ldx #$3E40 ; Point X at $3E40.
        jsr draw_vegetable_fb ; Call draw_vegetable_fb.
        lda PRES_SCREEN ; Read pres screen into A.
        cmpa #PRESENTATION_MAP_LEVEL_START ; Compare A with PRESENTATION_MAP_LEVEL_START to set branch flags.
        bne stage_name_pending_score ; Branch to stage_name_pending_score if A differs from PRESENTATION_MAP_LEVEL_START.
        jsr PRES_MAIN_READ_STAGE_LETTERS ; Call PRES_MAIN_READ_STAGE_LETTERS.
        ldx #$6644 ; Point X at $6644.
stage_panel_letter_loop
        lda ,u+ ; Load A from U with postincrement by 1.
        pshs b,u ; Save B, U on the system stack.
        ldb #64 ; Use 64 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        addd #object_masks ; Add object_masks to D.
        tfr d,y ; Use the computed address or offset in D as the Y pointer.
        ldu #sprite_blue_pairs ; Point U at sprite_blue_pairs.
        jsr blit_packed_sprite ; Call blit_packed_sprite.
        puls b,u ; Restore B, U from the system stack.
        leax -2552,x ; Advance X to X plus -2552.
        decb ; Decrement B and update N and Z.
        bne stage_panel_letter_loop ; Branch to stage_panel_letter_loop when B is nonzero.
        jsr PRES_MAIN_HUD_CAPTURE_PLAYER ; Call PRES_MAIN_HUD_CAPTURE_PLAYER.
        lda #PRESENTATION_HUD_DRAW_ALL ; Use PRESENTATION_HUD_DRAW_ALL in A.
        clrb ; Clear B and set Z.
        jmp PRES_MAIN_SHARED_HUD ; Tail-transfer to PRES_MAIN_SHARED_HUD.
; Enter High Score map-finish path that paints the pending score before the shared HUD.
stage_name_pending_score
        lda PRES_NAME_TIMER_PHASE ; Read pres name timer phase into A.
        pshs a ; Save A on the system stack.
        lda #1 ; Use 1 in A.
        sta PRES_NAME_TIMER_PHASE ; Store A in pres name timer phase.
        ldx #PRES_SCORE_H ; Point X at high pending score byte.
        ldb #TEXT_HIGH_SCORE ; Use TEXT_HIGH_SCORE in B.
        ldy #$8408               ; local lower-left score span ends at the authored zero, row20
        jsr PRES_MODULE_DRAW_SCORE ; Call PRES_MODULE_DRAW_SCORE.
        puls a ; Restore A from the system stack.
        sta PRES_NAME_TIMER_PHASE ; Store A in pres name timer phase.
; Draw the common HUD after screen-specific map-finish work.
stage_name_common_hud
        jsr     PRES_MAIN_HUD_CAPTURE_PLAYER ; Call PRES_MAIN_HUD_CAPTURE_PLAYER.
        lda #PRESENTATION_HUD_DRAW_ALL ; Use PRESENTATION_HUD_DRAW_ALL in A.
        clrb ; Clear B and set Z.
        jmp PRES_MAIN_SHARED_HUD ; Tail-transfer to PRES_MAIN_SHARED_HUD.

; === Table ===
; Name: stage_schedule
; Type: Table
; Category: Authored display and input data
; Summary: Stage and Name Entry panel events keyed by map load offset.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: stage_panel_slice.
; Writes: None
; Side effects: None
; Invariants: Each record contains a word offset, word destination, action ID, glyph offset, count and
;   colour.
; === End ===
stage_schedule
        fdb 288
        fdb $3458
        fcb 1,0,3,TEXT_STAGE_PART
        fdb 320
        fdb $434C
        fcb 3,0,4,TEXT_STAGE_BONUS
        fdb 448
        fdb $4D30
        fcb 2,0,4,TEXT_STAGE_NAME
        fdb 480
        fdb $4D40
        fcb 2,4,4,TEXT_STAGE_NAME
        fdb 512
        fdb $4D50
        fcb 2,8,4,TEXT_STAGE_NAME
        fdb 544
        fdb $4D60
        fcb 2,12,4,TEXT_STAGE_NAME
        fdb 608
        fdb $618C
        fcb 3,0,4,TEXT_STAGE_BONUS
        fdb 896
        fdb $8440
        fcb 4,0,3,TEXT_STAGE_GOOD_LUCK
        fdb 928
        fdb $844C
        fcb 4,3,3,TEXT_STAGE_GOOD_LUCK
        fdb 960
        fdb $8458
        fcb 4,6,3,TEXT_STAGE_GOOD_LUCK
stage_schedule_end

; === Subroutine ===
; Name: stage_panel_number
; Type: Subroutine
; Category: Presentation
; Summary: Draw a three-cell stage number with a blank hundreds cell when appropriate.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=first destination cell. $29=colour.
; Returns: X advances by three glyph cells.
; Clobbers: A, B, CC
; Reads: PRES_TMP_H and shared glyph data.
; Writes: BACK pixels and decimal-conversion scratch.
; Side effects: Calls stage_panel_char for each cell.
; Invariants: Stage zero is rendered as one.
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
        tfr     b,a ; Copy B into A without changing flags.
        tsta ; Set N and Z from A.
        bne     spn_hundreds_write ; Branch to spn_hundreds_write when A is nonzero.
        lda     #36 ; Use 36 in A.
spn_hundreds_write
        bsr     stage_panel_char ; Translate an authored glyph and paint its resident mask.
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
spn_write_tens
        tfr     b,a ; Copy B into A without changing flags.
        bsr     stage_panel_char ; Translate an authored glyph and paint its resident mask.
spn_units
        lda     PRES_TMP_M ; Read second presentation scratch byte into A.
        bra     stage_panel_char ; Continue at stage_panel_char.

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
        bsr     stage_panel_char ; Translate an authored glyph and paint its resident mask.
        decb ; Decrement B and update N and Z.
        bne     stage_panel_text ; Branch to stage_panel_text when B is nonzero.
        rts ; Return to the address on the system stack.

; A=0..45 authored glyph, X=destination, $29=colour; advance X.
; === Subroutine ===
; Name: stage_panel_char
; Type: Subroutine
; Category: Presentation
; Summary: Translate an authored glyph and paint its resident mask.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=glyph code, X=destination, $29=colour.
; Returns: X advances four bytes. A, B, Y, U are preserved in the shared-mask path.
; Clobbers: X and CC.
; Reads: Stage source glyph map and resident glyph masks, or matching legacy packed pixels.
; Writes: One glyph cell in prepared BACK.
; Side effects: Calls the resident shared mask renderer.
; Invariants: X is the start of an eight-pixel-wide destination cell.
; Other entry points: None
; === End ===
stage_panel_char
        pshs a,b,x,y,u ; Save A, B, X, Y, U on the system stack.
        leay stage_source_glyphs,pcr ; Point Y at stage_source_glyphs using a PC-relative address.
        lda a,y ; Load A from Y indexed by A.
        jsr PRES_MAIN_SHARED_MASK ; Paint the translated glyph mask through the resident renderer.
        puls a,b,x,y,u ; Restore A, B, X, Y, U from the system stack.
        leax 4,x ; Advance one four-byte-wide text cell.
        rts ; Return to the address on the system stack.
        include "ladybug_stage_glyphs.inc"

; === Table ===
; Name: stage_player_text
; Type: Table
; Category: Authored display and input data
; Summary: Authored PLAYER text and trailing space before the player number.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: stage_panel_finish.
; Writes: None
; Side effects: None
; Invariants: Contains seven glyphs. The caller paints the number separately.
; === End ===
stage_player_text
        fcb 25,21,10,34,14,27,36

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

; === Subroutine ===
; Name: ranking_schedule_tick
; Type: Subroutine
; Category: Scores and turns
; Summary: Paint a scheduled rank field once its authored destination cells have loaded.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Current map offset, schedule records, and per-rank name and score destinations.
; Writes: Prepared BACK rank field on a matching event.
; Side effects: Tail-jumps to the resident ranking slice painter on a match.
; Invariants: Each event names exactly one of the nine rows and selects name or score.
; Other entry points: None
; === End ===
ranking_schedule_tick
        ldd $AA ; Read map loader offset into D.
        leau ranking_schedule_data,pcr ; Point U at ranking_schedule_data using a PC-relative address.
; Each event paints one field after its map cells are hydrated. Scan the four-byte records for the current map offset.
ranking_schedule_find
        cmpd ,u ; Compare D with memory at U to set branch flags.
        beq ranking_schedule_found ; Branch to ranking_schedule_found if D equals memory at U.
        leau 4,u ; Advance U to U plus 4.
        cmpu #ranking_schedule_end ; Compare U with ranking_schedule_end to set branch flags.
        blo ranking_schedule_find ; Branch to ranking_schedule_find if U is below ranking_schedule_end.
        rts ; Return to the address on the system stack.
ranking_schedule_found
        lda 2,u ; Load A from U plus 2.
        ldb #PRESENTATION_HIGHSCORE_RECORD_BYTES ; Use PRESENTATION_HIGHSCORE_RECORD_BYTES in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        addd #PRESENTATION_HIGHSCORE_BASE ; Add PRESENTATION_HIGHSCORE_BASE to D.
        tfr d,x ; Use the computed address or offset in D as the X pointer.
        lda 2,u ; Load A from U plus 2.
        ldb #4 ; Use 4 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        leay highscore_row_destinations,pcr ; Point Y at highscore_row_destinations using a PC-relative address.
        leay d,y ; Advance Y to Y indexed by D.
        lda 3,u ; Load A from U plus 3.
        beq ranking_schedule_score_destination ; Branch to ranking_schedule_score_destination on zero.
        ldd ,y ; Load D from Y.
        bra ranking_schedule_destination_ready ; Continue at ranking_schedule_destination_ready.
ranking_schedule_score_destination
        ldd 2,y ; Load D from Y plus 2.
ranking_schedule_destination_ready
        tfr d,y ; Use the computed address or offset in D as the Y pointer.
        ldb 3,u ; Load B from U plus 3.
        jmp PRES_RANKING_SLICE ; Tail-transfer to PRES_RANKING_SLICE.

; === Table ===
; Name: ranking_schedule_data
; Type: Table
; Category: Authored display and input data
; Summary: High Score hydration events for each rank's name and score field.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: ranking_schedule_tick.
; Writes: None
; Side effects: None
; Invariants: Four-byte records carry the map offset, zero-based rank and field selector.
; === End ===
ranking_schedule_data
        ; Events run after the map loader has painted each field's destination cells.
        fdb 192
        fcb 0,1
        fdb 224
        fcb 0,0
        fdb 288
        fcb 1,1
        fdb 320
        fcb 1,0
        fdb 352
        fcb 2,1
        fdb 384
        fcb 2,0
        fdb 416
        fcb 3,1
        fdb 448
        fcb 3,0
        fdb 480
        fcb 4,1
        fdb 512
        fcb 4,0
        fdb 544
        fcb 5,1
        fdb 576
        fcb 5,0
        fdb 608
        fcb 6,1
        fdb 640
        fcb 6,0
        fdb 672
        fcb 7,1
        fdb 704
        fcb 7,0
        fdb 736
        fcb 8,1
        fdb 768
        fcb 8,0
ranking_schedule_end

; === Table ===
; Name: highscore_row_destinations
; Type: Table
; Category: Authored display and input data
; Summary: Name and score destinations for all nine ranks.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: ranking_schedule_tick.
; Writes: None
; Side effects: None
; Invariants: Each four-byte entry holds the name address followed by the score address.
; === End ===
highscore_row_destinations
        fdb PRESENTATION_HIGHSCORE_RANK_01_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_01_SCORE_DST
        fdb PRESENTATION_HIGHSCORE_RANK_02_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_02_SCORE_DST
        fdb PRESENTATION_HIGHSCORE_RANK_03_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_03_SCORE_DST
        fdb PRESENTATION_HIGHSCORE_RANK_04_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_04_SCORE_DST
        fdb PRESENTATION_HIGHSCORE_RANK_05_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_05_SCORE_DST
        fdb PRESENTATION_HIGHSCORE_RANK_06_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_06_SCORE_DST
        fdb PRESENTATION_HIGHSCORE_RANK_07_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_07_SCORE_DST
        fdb PRESENTATION_HIGHSCORE_RANK_08_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_08_SCORE_DST
        fdb PRESENTATION_HIGHSCORE_RANK_09_NAME_DST
        fdb PRESENTATION_HIGHSCORE_RANK_09_SCORE_DST

; FEAT-010: redraw shared frame cells relative to the active screen's Tiled root.
; === Subroutine ===
; Name: logo_tick
; Type: Subroutine
; Category: Presentation
; Summary: Update the logo clock and repaint changed logo cells on an idle BACK owner.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: A=1 on the regular retain path.
; Clobbers: A, B, X, Y, U, CC
; Reads: PRES_SCREEN, logo phase, publication status, BACK owner, and generated logo records.
; Writes: High Score timer when applicable, per-owner phase cache, root cache, and logo pixels.
; Side effects: Uses resident prepare/draw/finish callbacks to access the framebuffer and request
;   publication.
; Invariants: Attract has a separate timer. Logo cache bytes are phase-owned and every tile destination
;   is relative to the current screen root.
; Other entry points:
;   highscore_logo_prepared - BACK is prepared or still owned by the map loader. Paint the changing cells
;   highscore_logo_drawn - resident raw tile draw has completed. Continue with the next tile
;   highscore_logo_hold - return A=1 after a retain or resident finish path
; === End ===
logo_tick
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with PRESENTATION_MAP_ATTRACT to set branch flags.
        beq     highscore_logo_vbord ; Branch to highscore_logo_vbord if A equals PRESENTATION_MAP_ATTRACT.
        ldd     PRES_TIMER ; Read pres timer into D.
        addd    #1 ; Add 1 to D.
        std     PRES_TIMER ; Store D in pres timer.
highscore_logo_vbord
        lbsr    logo_vbord_clock ; Derive the shared logo phase from the vertical blank frame counter.
        sta     PRES_NAME_TIMER_PHASE ; Store A in pres name timer phase.
        tst     FB_PENDING ; Set N and Z from pending publication flag.
        lbne    highscore_logo_hold ; Branch to highscore_logo_hold when pending publication flag is nonzero.
        ldb     PRES_NAME_TIMER_PHASE ; Read pres name timer phase into B.
        ; D3 remains exclusively the decorative actor phase. D2 is logo A;
        ; E3 is logo B only on attract/menu, and is initialized as cursor owner
        ; by update_name_frame before name-phase use. No new DP allocation.
        ldx     #$D2 ; Point X at owner-A logo phase cache.
        lda     FB_BACK_ID ; Read BACK owner ID into A.
        beq     highscore_logo_cache_ready ; Branch to highscore_logo_cache_ready on zero.
        ldx     #PRES_NAME_OWNER ; Point X at pres name owner.
; Skip work when this BACK owner already contains the sampled phase. The other owner tracks its phase separately.
highscore_logo_cache_ready
        cmpb    ,x ; Compare B with memory at X to set branch flags.
        lbeq    highscore_logo_hold ; Branch to highscore_logo_hold if B equals memory at X.
        stb     ,x ; Store B in X.
        ldd     #highscore_logo_prepared ; Use highscore_logo_prepared in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        ; Attract owns the instruction overlay, so its high-score low-RAM
        ; callback addresses are invalid. Reuse the existing bank-return tail
        ; and stacked resident continuation; no low-RAM code allocation.
        ldd     #PRES_MAIN_FB_PREPARE ; Use PRES_MAIN_FB_PREPARE in D.
        pshs    cc,d ; Stack caller flags and the resident target for the bank-return tail.
        orcc    #$50 ; Mask IRQ and FIRQ for the banked handoff.
        jmp     PRES_GAME_PAGE_RETURN ; Resident tail that restores the game page and returns through the stacked target.
highscore_logo_prepared
        ; Cache the Tiled root once when the active screen changes. The raw
        ; tile renderer clobbers registers, so the root lives in this page-$24
        ; helper rather than across the draw callback in a CPU register.
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    highscore_logo_root_screen ; Compare A with memory at highscore logo root screen to set branch flags.
        beq     highscore_logo_root_ready ; Branch to highscore_logo_root_ready if A equals memory at highscore logo root screen.
        sta     highscore_logo_root_screen ; Store A in highscore logo root screen.
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with PRESENTATION_MAP_ATTRACT to set branch flags.
        beq     highscore_logo_root_attract ; Branch to highscore_logo_root_attract if A equals PRESENTATION_MAP_ATTRACT.
        ldd     #PRESENTATION_HIGH_SCORE_LOGO_ROOT ; Use PRESENTATION_HIGH_SCORE_LOGO_ROOT in D.
        bra     highscore_logo_root_store ; Continue at highscore_logo_root_store.
highscore_logo_root_attract
        ldd     #PRESENTATION_ATTRACT_LOGO_ROOT ; Use PRESENTATION_ATTRACT_LOGO_ROOT in D.
highscore_logo_root_store
        std     highscore_logo_root ; Store D in highscore logo root.
highscore_logo_root_ready
        clr     PRES_NAME_TIMER_BOX ; Clear pres name timer box and set Z.
; A record supplies a relative destination and implies a pair of 32-byte source frames in the cold payload.
highscore_logo_tile
        lda     PRES_NAME_TIMER_BOX ; Read pres name timer box into A.
        ldb     #2 ; Use 2 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        leax    highscore_logo_records,pcr ; Point X at highscore_logo_records using a PC-relative address.
        leax    d,x ; Advance X to X indexed by D.
        ldd     ,x ; Load D from X.
        addd    highscore_logo_root ; Add memory at highscore logo root to D.
        tfr     d,y ; Use the computed address or offset in D as the Y pointer.
        lda     PRES_NAME_TIMER_BOX ; Read pres name timer box into A.
        ldb     #64 ; Use 64 in B.
        mul ; Multiply unsigned A by B. The 16-bit product in D is the byte offset.
        ; Frame pairs end the cold payload. Each two-byte record owns 64 bytes.
        addd    #(PRESENTATION_COLD_SIZE-((highscore_logo_records_end-highscore_logo_records)*32)) ; Add (PRESENTATION_COLD_SIZE-((highscore_logo_records_end-highscore_logo_records)*32)) to D.
        tst     PRES_NAME_TIMER_PHASE ; Set N and Z from pres name timer phase.
        beq     highscore_logo_source ; Branch to highscore_logo_source when pres name timer phase is zero.
        addd    #32 ; Add 32 to D.
highscore_logo_source
        tfr     d,u ; Use the computed address or offset in D as the U pointer.
        ldd     #highscore_logo_drawn ; Use highscore_logo_drawn in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        tfr     u,d ; Copy U into D without changing flags.
        jmp     PRES_MODULE_DRAW_RAW_TILE ; Draw one tile from a logical cold-payload offset.
; Resident drawing may remap the helper window between tiles. Resume with the next record until the whole logo is updated.
highscore_logo_drawn
        inc     PRES_NAME_TIMER_BOX ; Increment pres name timer box and update N and Z.
        lda     PRES_NAME_TIMER_BOX ; Read pres name timer box into A.
        cmpa    #((highscore_logo_records_end-highscore_logo_records)/2) ; Compare A with ((highscore_logo_records_end-highscore_logo_records)/2) to set branch flags.
        blo     highscore_logo_tile ; Branch to highscore_logo_tile if A is below ((highscore_logo_records_end-highscore_logo_records)/2).
        lda     PRES_MODE ; Read pres mode into A.
        cmpa    #MODE_LOAD ; Compare A with MODE_LOAD to set branch flags.
        beq     highscore_logo_loaded ; Branch to highscore_logo_loaded if A equals MODE_LOAD.
        ldd     #highscore_logo_hold ; Use highscore_logo_hold in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        ; Attract owns the instruction overlay, so its high-score low-RAM
        ; callback addresses are invalid. Reuse the existing bank-return tail
        ; and stacked resident continuation; no low-RAM code allocation.
        ldd     #PRES_MAIN_FB_FINISH ; Use PRES_MAIN_FB_FINISH in D.
        pshs    cc,d ; Stack caller flags and the resident target for the bank-return tail.
        orcc    #$50 ; Mask IRQ and FIRQ for the banked handoff.
        jmp     PRES_GAME_PAGE_RETURN ; Resident tail that restores the game page and returns through the stacked target.
highscore_logo_hold
        lda     #1 ; Use 1 in A.
highscore_logo_loaded
        rts ; Return with the result set on the preceding line.
; Start of the generated High Score logo record table; its runtime count is derived from the table end.
; === Table ===
; Name: highscore_logo_records
; Type: Table
; Category: Authored display and input data
; Summary: Generated offsets for every tile that changes with logo phase.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: logo_tick.
; Writes: None
; Side effects: None
; Invariants: Each word is relative to the current screen's logo root and has a corresponding 64-byte
;   frame pair in the cold payload.
; === End ===
highscore_logo_records
        include "ladybug_highscore_logo.inc"

; Keep the high-score logo and TOP record updates without cabinet-credit UI.
; === Subroutine ===
; Name: presentation_panel_slice
; Type: Subroutine
; Category: Presentation
; Summary: Initiate the High Score logo draw on its final map load slice.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC on the logo path.
; Reads: Map load offset and screen ID.
; Writes: Initial logo phase, tile index, and prepared BACK logo pixels on a match.
; Side effects: Tail-enters the logo continuation only on High Score slice 960.
; Invariants: The active map loader still owns publication.
; Other entry points: None
; === End ===
presentation_panel_slice
        ldd     $AA ; Read map loader offset into D.
        cmpd    #960 ; Compare D with 960 to set branch flags.
        bne     presentation_panel_done ; Branch to presentation_panel_done if D differs from 960.
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    #PRESENTATION_MAP_HIGH_SCORE ; Compare A with PRESENTATION_MAP_HIGH_SCORE to set branch flags.
        bne     presentation_panel_done ; Branch to presentation_panel_done if A differs from PRESENTATION_MAP_HIGH_SCORE.
        clr     PRES_NAME_TIMER_PHASE ; Clear pres name timer phase and set Z.
        clr     PRES_NAME_TIMER_BOX ; Clear pres name timer box and set Z.
        lbra    highscore_logo_prepared ; Continue at highscore_logo_prepared.
presentation_panel_done
        rts ; Return to the address on the system stack.

; FEAT-005: existing page-$24 owner handles menus. State is direct-page;
; drawing uses the established resident font without remapping PAR5.
; === Variable ===
; Name: MENU_LIVES
; Type: Variable
; Category: Presentation state
; Summary: Configured lives option.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and session setup.
; Writes: Options adjustment.
; Side effects: None
; Invariants: The configured value is distinct from the live player's remaining lives.
; === End ===
MENU_LIVES equ $EA

; === Variable ===
; Name: MENU_LEVEL
; Type: Variable
; Category: Presentation state
; Summary: Configured initial stage option.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and session setup.
; Writes: Options adjustment.
; Side effects: None
; Invariants: The setting is stored as a byte.
; === End ===
MENU_LEVEL equ $EB

; === Variable ===
; Name: MENU_DIFFICULTY
; Type: Variable
; Category: Presentation state
; Summary: Binary difficulty rule selected in Options.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and gameplay settings readers.
; Writes: Options toggle.
; Side effects: None
; Invariants: The menu toggles bit 0 between the two rules.
; === End ===
MENU_DIFFICULTY equ $029B

; === Variable ===
; Name: MENU_BONUS_LIFE
; Type: Variable
; Category: Presentation state
; Summary: Configured bonus-life threshold selector.
; Deep dive: screen-flow-and-intermissions
; Reads: Options painter and gameplay settings readers.
; Writes: Options adjustment.
; Side effects: None
; Invariants: Zero selects OFF in the rendered field.
; === End ===
MENU_BONUS_LIFE equ $02D5

; === Variable ===
; Name: MENU_SELECT
; Type: Variable
; Category: Presentation state
; Summary: Semantic row selected by the active menu.
; Deep dive: screen-flow-and-intermissions
; Reads: Menu tick and painter.
; Writes: Menu navigation and transitions.
; Side effects: None
; Invariants: Disk Sound uses row IDs 8 through 12 even when rows are visually collapsed.
; === End ===
MENU_SELECT equ $E0

; === Variable ===
; Name: MENU_PREV
; Type: Variable
; Category: Presentation state
; Summary: Held local menu switches for detecting opposing directions.
; Deep dive: screen-flow-and-intermissions
; Reads: Options and Sound navigation.
; Writes: Key scan while the menu owns the alias.
; Side effects: None
; Invariants: Name Entry uses $DF for its row outside menu phases.
; === End ===
MENU_PREV equ $DF

; === Variable ===
; Name: MENU_EVENT
; Type: Variable
; Category: Presentation state
; Summary: Current local menu edges or repeated direction bits.
; Deep dive: screen-flow-and-intermissions
; Reads: Menu tick and Sound cycle.
; Writes: Key scan and menu edge handling.
; Side effects: None
; Invariants: Arrow bits occupy the low nibble, ENTER is bit 4, and BACK is bit 5.
; === End ===
MENU_EVENT equ $D0

; === Variable ===
; Name: PRES_MAGIC
; Type: Variable
; Category: Presentation state
; Summary: Marker indicating initialized presentation state.
; Deep dive: screen-flow-and-intermissions
; Reads: Automatic-loop wake guard.
; Writes: Presentation state setup.
; Side effects: None
; Invariants: Wake proceeds only after the expected $A5 marker.
; === End ===
PRES_MAGIC equ $00A4

; === Variable ===
; Name: PRES_CONTEXT
; Type: Variable
; Category: Presentation state
; Summary: Origin or purpose of the current presentation flow.
; Deep dive: screen-flow-and-intermissions
; Reads: Menu wake and screen transition code.
; Writes: Presentation transition code.
; Side effects: None
; Invariants: Demo High Score has its own context value for automatic wake.
; === End ===
PRES_CONTEXT equ $00A7
PRES_CONTEXT_DEMO_HIGH_SCORE equ 3

; === Variable ===
; Name: KB_WAKE
; Type: Variable
; Category: Keyboard state
; Summary: Wake latch and keyboard or joystick edge history bits.
; Deep dive: screen-flow-and-intermissions
; Reads: Keyboard scan and presentation wake checks.
; Writes: key_init, key_scan, and menu_scan.
; Side effects: None
; Invariants: Bit 7 primes keyboard history, bit 6 marks joystick wake sampling, bits 1 to 3 hold its
;   previous direction, and bit 0 is the wake edge.
; === End ===
KB_WAKE equ $028D
; Menu HOLD only: owner A/B dirty bits. Name entry owns this as repeat state.
; === Variable ===
; Name: MENU_DIRTY
; Type: Variable
; Category: Presentation state
; Summary: Which framebuffer owners still require a menu repaint.
; Deep dive: screen-flow-and-intermissions
; Reads: Menu redraw dispatch.
; Writes: Selection changes and menu_updated.
; Side effects: None
; Invariants: Bit 0 is owner A and bit 1 is owner B.
; === End ===
MENU_DIRTY equ $E1

; === Subroutine ===
; Name: menu_scan
; Type: Subroutine
; Category: Presentation
; Summary: Sample physical input and consume an automatic-loop wake only at a safe transition point.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Keyboard wake and menu edges, presentation identity, render flags, and optional joystick
;   direction.
; Writes: Input history, eligible wake and hold state, and transition state when waking.
; Side effects: Calls the key service and, in joystick builds, the joystick reader. Can request Attract.
;   The wake path shares the menu_tick screen-change entry.
; Invariants: Local menu edges keep their meaning. Joystick wake sampling restores the live direction.
; Other entry points: None
; === End ===
menu_scan
        ldb #0 ; Use 0 in B.
        jsr PRES_MAIN_KEY_SERVICE ; Call the resident gateway to the banked keyboard service.
        lda PRES_MAGIC ; Read pres magic into A.
        cmpa #$A5 ; Compare A with $A5 to set branch flags.
        lbne menu_wake_clear ; Branch to menu_wake_clear if A differs from $A5.
        lda PRES_MODE ; Read pres mode into A.
        lbeq menu_wake_clear ; Branch to menu_wake_clear on zero.
        cmpa #MODE_GAMEOVER ; Compare A with MODE_GAMEOVER to set branch flags.
        lbhs menu_wake_clear ; Branch to menu_wake_clear if A is at least MODE_GAMEOVER.
        lda PRES_SCREEN ; Read pres screen into A.
        cmpa #PRESENTATION_MAP_OPTIONS ; Compare A with PRESENTATION_MAP_OPTIONS to set branch flags.
        lbhs menu_wake_clear ; Branch to menu_wake_clear if A is at least PRESENTATION_MAP_OPTIONS.
        ifne INPUT_JOYSTICK
        ; Sample without modifying the autonomous demo direction or player.
        lda KB_WAKE ; Read wake state and latch into A.
        ora #$40 ; Combine A with $40.
        sta KB_WAKE ; Store A in wake state and latch.
        lda JOY_DIR ; Read live input direction into A.
        pshs a ; Save A on the system stack.
        jsr PRES_MAIN_READ_JOY ; Sample gameplay direction via the resident input service.
        lda JOY_DIR ; Read live input direction into A.
        cmpa #$FF ; Compare A with $FF to set branch flags.
        bne menu_wake_joy_code ; Branch to menu_wake_joy_code if A differs from $FF.
        lda #4 ; Use 4 in A.
; Encode the current joystick direction for edge comparison.
menu_wake_joy_code
        lsla ; Shift A left and put the outgoing bit in carry.
        pshs a ; Save A on the system stack.
        ldb KB_WAKE ; Read wake state and latch into B.
        andb #$0E ; Mask B with $0E.
        cmpb ,s ; Compare B with memory at S to set branch flags.
        beq menu_wake_joy_same ; Branch to menu_wake_joy_same if B equals memory at S.
        lda KB_WAKE ; Read wake state and latch into A.
        anda #$F1 ; Mask A with $F1.
        ora ,s ; Combine A with memory at S.
        sta KB_WAKE ; Store A in wake state and latch.
        lda ,s ; Load A from S.
        cmpa #8 ; Compare A with 8 to set branch flags.
        beq menu_wake_joy_same ; Branch to menu_wake_joy_same if A equals 8.
        lda KB_WAKE ; Read wake state and latch into A.
        ora #1 ; Combine A with 1.
        sta KB_WAKE ; Store A in wake state and latch.
; Restore the autonomous direction and retire wake-only sampling.
menu_wake_joy_same
        leas 1,s ; Adjust the stack pointer to S plus 1.
        puls a ; Restore A from the system stack.
        sta JOY_DIR ; Store A in live input direction.
        lda KB_WAKE ; Read wake state and latch into A.
        anda #$BF ; Mask A with $BF.
        sta KB_WAKE ; Store A in wake state and latch.
        endc
        lda PRES_SCREEN ; Read pres screen into A.
        cmpa #PRESENTATION_MAP_ATTRACT ; Compare A with PRESENTATION_MAP_ATTRACT to set branch flags.
        beq menu_wake_clear ; Branch to menu_wake_clear if A equals PRESENTATION_MAP_ATTRACT.
        cmpa #PRESENTATION_MAP_HIGH_SCORE ; Compare A with PRESENTATION_MAP_HIGH_SCORE to set branch flags.
        beq menu_wake_demo_high_score ; Branch to menu_wake_demo_high_score if A equals PRESENTATION_MAP_HIGH_SCORE.
        lda PRES_CONTEXT ; Read pres context into A.
        beq menu_wake_auto ; Branch to menu_wake_auto on zero.
        bra menu_wake_clear ; Continue at menu_wake_clear.
; Restrict High Score wake to the demo-origin presentation.
menu_wake_demo_high_score
        lda PRES_CONTEXT ; Read pres context into A.
        cmpa #PRES_CONTEXT_DEMO_HIGH_SCORE ; Compare A with PRES_CONTEXT_DEMO_HIGH_SCORE to set branch flags.
        bne menu_wake_clear ; Branch to menu_wake_clear if A differs from PRES_CONTEXT_DEMO_HIGH_SCORE.
; A latched press can request Attract after map load and render activity are clear. Keep the latch while an in-flight transaction owns BACK.
menu_wake_auto
        lda KB_WAKE ; Read wake state and latch into A.
        bita #1 ; Test A against 1 while preserving the accumulator.
        beq menu_wake_done ; Branch to menu_wake_done if A and 1 have no set bit in common.
        lda PRES_MODE ; Read pres mode into A.
        cmpa #MODE_LOAD ; Compare A with MODE_LOAD to set branch flags.
        beq menu_wake_done ; Branch to menu_wake_done if A equals MODE_LOAD.
        tst FB_PENDING ; Set N and Z from pending publication flag.
        bne menu_wake_done ; Branch to menu_wake_done when pending publication flag is nonzero.
        tst FB_RENDER_ACTIVE ; Set N and Z from active render flag.
        bne menu_wake_done ; Branch to menu_wake_done when active render flag is nonzero.
        lda PRES_HOLD_STATE ; Read presentation hold state into A.
        beq menu_wake_ready ; Branch to menu_wake_ready on zero.
        cmpa #PRES_HOLD_FINAL ; Compare A with PRES_HOLD_FINAL to set branch flags.
        bne menu_wake_done ; Branch to menu_wake_done if A differs from PRES_HOLD_FINAL.
        clr PRES_HOLD_STATE ; Clear presentation hold state and set Z.
; Consume the wake edge and select the Attract return.
menu_wake_ready
        lda KB_WAKE ; Read wake state and latch into A.
        anda #$FE ; Mask A with $FE.
        sta KB_WAKE ; Store A in wake state and latch.
        clr MENU_EVENT ; Clear menu event and set Z.
        lda #PRESENTATION_MAP_ATTRACT ; Use PRESENTATION_MAP_ATTRACT in A.
        lbra menu_change ; Continue at menu_change.
; Discard a wake edge on excluded local or live routes.
menu_wake_clear
        lda KB_WAKE ; Read wake state and latch into A.
        anda #$FE ; Mask A with $FE.
        sta KB_WAKE ; Store A in wake state and latch.
; Return to the existing presentation dispatcher.
menu_wake_done
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: menu_tick
; Type: Subroutine
; Category: Presentation
; Summary: Dispatch the current menu, settings change, High Score dwell, or selection handoff.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: A=1 on the standard retain path.
; Clobbers: A, B, X, Y, U, CC
; Reads: Screen and mode, local edge and held bits, selected row, configuration bytes, and
;   publication state.
; Writes: Selected and dirty rows, menu settings, High Score timer, or screen transition state.
; Side effects: May start a session, request a screen, or prepare and publish a BACK update.
; Invariants: High Score waits for its initial publication before rotating or accepting ENTER.
; Other entry points:
;   menu_change - A is the destination screen ID. Reset selection and request a map load
;   menu_idle - check whether the current screen needs an owner-local repaint
;   menu_redraw - mark both BACK owners dirty, then enter the idle redraw check
;   menu_hold - return A=1 to retain the presentation interval
; === End ===
menu_tick
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    #8 ; Compare A with 8 to set branch flags.
        bne     menu_tick_not_keybinding ; Branch to menu_tick_not_keybinding if A differs from 8.
        ldb     #2 ; Use 2 in B.
        jsr     PRES_MAIN_KEY_SERVICE ; Call the resident gateway to the banked keyboard service.
        cmpb    #$FF ; Compare B with $FF to set branch flags.
        lbeq    menu_idle ; Branch to menu_idle if B equals $FF.
        tfr     b,a ; Copy B into A without changing flags.
        lbra    menu_change ; Continue at menu_change.
; A zero timer identifies initial publication. While it is pending, drop local input and leave the visible dwell clock stopped.
menu_tick_not_keybinding
        cmpa    #PRESENTATION_MAP_HIGH_SCORE ; Compare A with PRESENTATION_MAP_HIGH_SCORE to set branch flags.
        bne     menu_tick_not_high_score ; Branch to menu_tick_not_high_score if A differs from PRESENTATION_MAP_HIGH_SCORE.
        ldd     PRES_TIMER
        bne     menu_tick_high_score_visible
        tst     FB_PENDING
        bne     menu_tick_high_score_initial_pending
; Consume ENTER as a local return. Otherwise give the High Score display its full timer and wait for the last pending publication.
menu_tick_high_score_visible
        lda     MENU_EVENT ; Read menu event into A.
        bita    #16 ; Test A against 16 while preserving the accumulator.
        beq     menu_tick_high_score_no_enter ; Branch to menu_tick_high_score_no_enter if A and 16 have no set bit in common.
        clr     MENU_EVENT ; Clear menu event and set Z.
        lda     #PRESENTATION_MAP_ATTRACT ; Use PRESENTATION_MAP_ATTRACT in A.
        lbra    menu_change ; Continue at menu_change.
menu_tick_high_score_no_enter
        clr     MENU_EVENT ; Clear menu event and set Z.
        lbsr    logo_tick ; Update the logo clock and repaint changed logo cells on an idle BACK owner.
        ldd     PRES_TIMER ; Read pres timer into D.
        cmpd    #PRESENTATION_ROTATION_TICKS ; Compare D with PRESENTATION_ROTATION_TICKS to set branch flags.
        lblo    menu_hold ; Branch to menu_hold if D is below PRESENTATION_ROTATION_TICKS.
        tst     FB_PENDING
        lbne    menu_hold
        clr     MENU_EVENT ; Clear menu event and set Z.
        lda     #PRESENTATION_MAP_ATTRACT ; Use PRESENTATION_MAP_ATTRACT in A.
        lbra    menu_change ; Continue at menu_change.
menu_tick_high_score_initial_pending
        clr     MENU_EVENT ; Clear menu event and set Z.
        lbra    menu_hold ; Continue at menu_hold.
menu_tick_not_high_score
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with PRESENTATION_MAP_ATTRACT to set branch flags.
        bne     menu_non_attract_event ; Branch to menu_non_attract_event if A differs from PRESENTATION_MAP_ATTRACT.
        lda     MENU_EVENT ; Read menu event into A.
        lbeq    menu_idle ; Branch to menu_idle on zero.
        ; Re-anchor only idle expiry; keep the timer phase used by the actor.
        ldd     <PRES_TIMER ; Read pres timer into D.
        subd    #6 ; Subtract 6 from D.
        blo     menu_clock_addback ; Branch to menu_clock_addback on unsigned lower.
        clra ; Clear A and set Z.
        andb    #31 ; Mask B with 31.
menu_clock_addback
        addd    #6 ; Add 6 to D.
        std     <PRES_TIMER ; Store D in pres timer.
        std     <PRES_IDLE_ORIGIN ; Store D in pres idle origin.
        lda     <MENU_EVENT ; Read menu event into A.
        bita    #32 ; Test A against 32 while preserving the accumulator.
        lbne    menu_hold ; Branch to menu_hold if A and 32 have a set bit in common.
        bra     menu_event_ready ; Continue at menu_event_ready.
menu_non_attract_event
        lda     MENU_EVENT ; Read menu event into A.
        lbeq    menu_idle ; Branch to menu_idle on zero.
        ldb     MENU_SELECT ; Read menu select into B.
        cmpb    #SOUND_FIRST ; Compare B with SOUND_FIRST to set branch flags.
        lbhs    menu_sound_cycle ; Branch to menu_sound_cycle if B is at least SOUND_FIRST.
        bita    #32 ; Test A against 32 while preserving the accumulator.
        lbne    menu_back ; Branch to menu_back if A and 32 have a set bit in common.
menu_event_ready
        ldb     PRES_SCREEN ; Read pres screen into B.
        cmpb    #PRESENTATION_MAP_CREDITS ; Compare B with PRESENTATION_MAP_CREDITS to set branch flags.
        bne     menu_interactive ; Branch to menu_interactive if B differs from PRESENTATION_MAP_CREDITS.
        bita    #16 ; Test A against 16 while preserving the accumulator.
        lbne    menu_back ; Branch to menu_back if A and 16 have a set bit in common.
        lbra    menu_hold ; Continue at menu_hold.
menu_interactive
        bita    #16 ; Test A against 16 while preserving the accumulator.
        lbne    menu_enter ; Branch to menu_enter if A and 16 have a set bit in common.
        ; Opposing held inputs cancel, including a newly pressed opposite.
        ldb     MENU_PREV ; Read menu prev into B.
        andb    #3 ; Mask B with 3.
        cmpb    #3 ; Compare B with 3 to set branch flags.
        beq     menu_horizontal ; Branch to menu_horizontal if B equals 3.
        bita    #1 ; Test A against 1 while preserving the accumulator.
        bne     menu_up ; Branch to menu_up if A and 1 have a set bit in common.
        bita    #2 ; Test A against 2 while preserving the accumulator.
        bne     menu_down ; Branch to menu_down if A and 2 have a set bit in common.
; Opposing horizontal holds suppress adjustment. Options changes only the setting represented by the selected editable row.
menu_horizontal
        ldb     PRES_SCREEN ; Read pres screen into B.
        cmpb    #PRESENTATION_MAP_OPTIONS ; Compare B with PRESENTATION_MAP_OPTIONS to set branch flags.
        lbne    menu_idle ; Branch to menu_idle if B differs from PRESENTATION_MAP_OPTIONS.
        ldb     MENU_PREV ; Read menu prev into B.
        andb    #12 ; Mask B with 12.
        cmpb    #12 ; Compare B with 12 to set branch flags.
        lbeq    menu_idle ; Branch to menu_idle if B equals 12.
        bita    #12 ; Test A against 12 while preserving the accumulator.
        lbeq    menu_idle ; Branch to menu_idle if A and 12 have no set bit in common.
        ldx     #MENU_DIFFICULTY ; Point X at menu difficulty.
        ldb     MENU_SELECT ; Read menu select into B.
        beq     menu_toggle_rule ; Branch to menu_toggle_rule on zero.
        cmpb    #4 ; Compare B with 4 to set branch flags.
        lbhi    menu_idle ; Branch to menu_idle if B is above 4.
        beq     menu_toggle_skulls ; Branch to menu_toggle_skulls on zero.
        cmpb    #2 ; Compare B with 2 to set branch flags.
        beq     menu_bonus_adjust ; Branch to menu_bonus_adjust if B equals 2.
        ldx     #MENU_LEVEL ; Point X at menu level.
        ldb     #255 ; Use 255 in B.
        bhs     menu_maximum ; Branch to menu_maximum on unsigned at least.
        leax    -1,x ; Advance X to X plus -1.
        ldb     #12 ; Use 12 in B.
        bra     menu_maximum ; Continue at menu_maximum.
menu_bonus_adjust
        ldx     #MENU_BONUS_LIFE ; Point X at menu bonus life.
        ldb     #5 ; Use 5 in B.
; FEAT-005 local branch boundary: menu maximum.
menu_maximum
        bita    #4 ; Test A against 4 while preserving the accumulator.
        bne     menu_decrease ; Branch to menu_decrease if A and 4 have a set bit in common.
        cmpb    ,x ; Compare B with memory at X to set branch flags.
        lbls    menu_idle ; Branch to menu_idle if B is at most memory at X.
        inc     ,x ; Increment X and update N and Z.
        bra     menu_redraw ; Continue at menu_redraw.
; FEAT-005 local branch boundary: menu decrease.
menu_decrease
        lda     ,x ; Load A from X.
        lbeq    menu_idle ; Branch to menu_idle on zero.
        deca ; Decrement A and update N and Z.
        bne     menu_store ; Branch to menu_store when A is nonzero.
        cmpb    #5 ; Compare B with 5 to set branch flags.
        lbne    menu_idle ; Branch to menu_idle if B differs from 5.
menu_store
        sta     ,x ; Store A in X.
        bra     menu_redraw ; Continue at menu_redraw.
menu_toggle_skulls
        ldx     #MENU_SKULL_MODE ; Point X at menu skull mode.
menu_toggle_rule
        lda     ,x ; Load A from X.
        eora    #1 ; Toggle bits of A with 1.
        sta     ,x ; Store A in X.
        bra     menu_redraw ; Continue at menu_redraw.
; FEAT-005 local branch boundary: menu up.
menu_up
        ldb     #-1 ; Use -1 in B.
        bra     menu_step ; Continue at menu_step.
; FEAT-005 local branch boundary: menu down.
menu_down
        ldb     #1 ; Use 1 in B.
menu_step
        addb    MENU_SELECT ; Add memory at menu select to B.
        lda     #3 ; Use 3 in A.
        tst     PRES_SCREEN     ; Attract map ID is zero.
        beq     menu_last ; Branch to menu_last when pres screen is zero.
        lda     #6 ; Use 6 in A.
        pshs    b ; Save B on the system stack.
        ldb     DISK_BUILD_FLAG ; Read disk build marker into B.
        cmpb    #$5A ; Compare B with $5A to set branch flags.
        bne     menu_last_disk_ready ; Branch to menu_last_disk_ready if B differs from $5A.
        inca ; Increment A and update N and Z.
; Restore the candidate menu index after choosing the disk or cartridge item count.
menu_last_disk_ready
        puls    b ; Restore B from the system stack.
; FEAT-005 local branch boundary: menu last.
menu_last
        stb     MENU_SELECT ; Store B in menu select.
        bmi     menu_select_wrap ; Branch to menu_select_wrap on negative.
        pshs    b ; Save B on the system stack.
        cmpa    ,s+ ; Compare A with memory at S with postincrement by 1 to set branch flags.
        bhs     menu_redraw ; Branch to menu_redraw if A is at least memory at S with postincrement by 1.
        clra ; Clear A and set Z.
menu_select_wrap
        sta     MENU_SELECT ; Store A in menu select.
; FEAT-005 local branch boundary: menu redraw.
menu_redraw
        lda     #3 ; Mark both framebuffer owners for repaint.
        sta     MENU_DIRTY ; Store A in menu dirty.
        bra     menu_idle ; Continue at menu_idle.
; FEAT-005 local branch boundary: menu enter.
menu_enter
        cmpb    #PRESENTATION_MAP_ATTRACT ; Compare B with PRESENTATION_MAP_ATTRACT to set branch flags.
        bne     menu_enter_option ; Branch to menu_enter_option if B differs from PRESENTATION_MAP_ATTRACT.
        lda     MENU_SELECT ; Read menu select into A.
        cmpa    #2 ; Compare A with 2 to set branch flags.
        blo     menu_start_free ; Branch to menu_start_free if A is below 2.
        beq     menu_attract_options ; Branch to menu_attract_options on zero.
        lda     #PRESENTATION_MAP_CREDITS ; Use PRESENTATION_MAP_CREDITS in A.
        bra     menu_change ; Continue at menu_change.
menu_start_free
        tfr     a,b ; Copy A into B without changing flags.
        incb ; Increment B and update N and Z.
        jsr     TP_MAIN_NEW_SESSION ; Call TP_MAIN_NEW_SESSION.
        lda     #1 ; Use 1 in A.
        sta     $A7 ; Store A in $A7.
        lda     #PRESENTATION_MAP_LEVEL_START ; Use PRESENTATION_MAP_LEVEL_START in A.
        bra     menu_change ; Continue at menu_change.
menu_attract_options
        lda     #PRESENTATION_MAP_OPTIONS ; Use PRESENTATION_MAP_OPTIONS in A.
        bra     menu_change ; Continue at menu_change.
; FEAT-005 local branch boundary: menu enter option.
menu_enter_option
        lda     MENU_SELECT ; Read menu select into A.
        cmpa    #5 ; Compare A with 5 to set branch flags.
        bne     menu_enter_back ; Branch to menu_enter_back if A differs from 5.
        lda     #8 ; Use 8 in A.
        bra     menu_change ; Continue at menu_change.
menu_enter_back
        cmpa    #6 ; Compare A with 6 to set branch flags.
        blo     menu_idle ; Branch to menu_idle if A is below 6.
        bhi     menu_back       ; selection 7 exists only on disk
        ldb     DISK_BUILD_FLAG ; Read disk build marker into B.
        cmpb    #$5A ; Compare B with $5A to set branch flags.
        bne     menu_back ; Branch to menu_back if B differs from $5A.
        lda     #SOUND_FIRST ; Use SOUND_FIRST in A.
        sta     MENU_SELECT ; Store A in menu select.
        bra     menu_redraw ; Continue at menu_redraw.
; FEAT-005 local branch boundary: menu back.
menu_back
        lda     #PRESENTATION_MAP_ATTRACT ; Use PRESENTATION_MAP_ATTRACT in A.
; FEAT-005 local branch boundary: menu change.
menu_change
        clr     MENU_SELECT ; Clear menu select and set Z.
; FEAT-005 local branch boundary: menu start.
menu_start
        pshs    a ; Save A on the system stack.
        ldd     #menu_hold ; Use menu_hold in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        puls    a ; Restore A from the system stack.
        ldx     #PRES_MAIN_PAGE24_RESUME ; Point X at resident gateway back to the page-$24 continuation.
        pshs    x ; Save X on the system stack.
        jmp     PRES_MODULE_START_SCREEN ; Start loading the selected presentation map.
; FEAT-005 local branch boundary: menu idle.
menu_idle
        ; Loading still accepts input, but cannot publish a field transaction.
        lda     PRES_MODE ; Read pres mode into A.
        cmpa    #MODE_ATTRACT ; Compare A with MODE_ATTRACT to set branch flags.
        beq     menu_idle_active ; Branch to menu_idle_active if A equals MODE_ATTRACT.
        cmpa    #MODE_PRESENTATION_UI ; Compare A with MODE_PRESENTATION_UI to set branch flags.
        bne     menu_hold ; Branch to menu_hold if A differs from MODE_PRESENTATION_UI.
; Check the dirty bit belonging to the current BACK owner. A repaint retires the current owner bit after preparation.
menu_idle_active
        tst     MENU_DIRTY ; Set N and Z from menu dirty.
        beq     menu_hold ; Branch to menu_hold when menu dirty is zero.
        tst     FB_PENDING ; Set N and Z from pending publication flag.
        bne     menu_hold ; Branch to menu_hold when pending publication flag is nonzero.
        lda     FB_BACK_ID ; Read BACK owner ID into A.
        inca                    ; owner 0 -> bit 1, owner 1 -> bit 2
        anda    MENU_DIRTY ; Mask A with memory at menu dirty.
        beq     menu_hold ; Branch to menu_hold when A is zero.
        ldd     #menu_updated ; Use menu_updated in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        ldd     #PRES_MAIN_FB_PREPARE ; Use PRES_MAIN_FB_PREPARE in D.
        pshs    cc,d ; Stack caller flags and the resident target for the bank-return tail.
        orcc    #$50 ; Mask IRQ and FIRQ for the banked handoff.
        jmp     PRES_GAME_PAGE_RETURN ; Resident tail that restores the game page and returns through the stacked target.

; === Subroutine ===
; Name: menu_updated
; Type: Subroutine
; Category: Presentation
; Summary: Close a prepared menu redraw and clear only the painted owner's dirty bit.
; Deep dive: screen-flow-and-intermissions
; Arguments: None. Resident prepare callback has returned to page $24.
; Returns: Retains through menu_hold after the finish callback.
; Clobbers: A, B, X, Y, U, CC
; Reads: Current screen, BACK owner, and dirty mask.
; Writes: Prepared BACK, owner dirty bit, and resident continuation pointer.
; Side effects: Jumps via the bank return tail to request framebuffer finish.
; Invariants: The other owner's dirty bit survives and the IRQ owns publication.
; Other entry points: None
; === End ===
menu_updated
        bsr     menu_load_finish ; Dispatch the current screen's dynamic fields into the mapped BACK surface.
        lda     FB_BACK_ID ; Read BACK owner ID into A.
        inca ; Increment A and update N and Z.
        coma ; Complement A to form the mask of bits to retain.
        anda    MENU_DIRTY ; Mask A with memory at menu dirty.
        sta     MENU_DIRTY ; Store A in menu dirty.
        ldd     #menu_hold ; Use menu_hold in D.
        std     PRES_NAME_PTR ; Store D in callback continuation word.
        ldd     #PRES_MAIN_PAGE24_RESUME ; Use PRES_MAIN_PAGE24_RESUME in D.
        pshs    d ; Stack the unbanked return gateway for the mapped callback.
        ldd     #PRES_MAIN_FB_FINISH ; Use PRES_MAIN_FB_FINISH in D.
        pshs    cc,d ; Stack caller flags and the resident target for the bank-return tail.
        orcc    #$50 ; Mask IRQ and FIRQ for the banked handoff.
        jmp     PRES_GAME_PAGE_RETURN ; Resident tail that restores the game page and returns through the stacked target.
; FEAT-005 local branch boundary: menu hold.
menu_hold
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.

; === Subroutine ===
; Name: menu_load_finish
; Type: Subroutine
; Category: Presentation
; Summary: Dispatch the current screen's dynamic fields into the mapped BACK surface.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Screen ID, selection, stage or ranking state, and authored records.
; Writes: Prepared BACK pixels, colour and row scratch.
; Side effects: May enter keyboard, Options, or stage panel code through fixed interfaces.
; Invariants: The caller prepares a screen-compatible BACK surface first.
; Other entry points: None
; === End ===
menu_load_finish
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    #8 ; Compare A with 8 to set branch flags.
        bne     menu_load_original ; Branch to menu_load_original if A differs from 8.
        ldb     #1 ; Use 1 in B.
        jmp     PRES_MAIN_KEY_SERVICE ; Call the resident gateway to the banked keyboard service.
menu_load_original
        lda     PRES_SCREEN ; Read pres screen into A.
        cmpa    #PRESENTATION_MAP_ATTRACT ; Compare A with PRESENTATION_MAP_ATTRACT to set branch flags.
        beq     menu_paint_attract ; Branch to menu_paint_attract if A equals PRESENTATION_MAP_ATTRACT.
        cmpa    #PRESENTATION_MAP_OPTIONS ; Compare A with PRESENTATION_MAP_OPTIONS to set branch flags.
        beq     menu_paint_options ; Branch to menu_paint_options if A equals PRESENTATION_MAP_OPTIONS.
        cmpa    #PRESENTATION_MAP_CREDITS ; Compare A with PRESENTATION_MAP_CREDITS to set branch flags.
        beq     menu_paint_credits ; Branch to menu_paint_credits if A equals PRESENTATION_MAP_CREDITS.
        jmp     stage_panel_finish ; Tail-transfer to stage_panel_finish.
menu_paint_attract
        leay    menu_attract_rows,pcr ; Point Y at menu_attract_rows using a PC-relative address.
        ldb     #4 ; Use 4 in B.
        bra     menu_paint_rows ; Continue at menu_paint_rows.
menu_paint_credits
        lda     #10 ; Select the green highlight glyph colour.
        sta     $29 ; Store A in glyph colour.
        leay    menu_back_glyphs,pcr ; Point Y at menu_back_glyphs using a PC-relative address.
        ldx     #menu_credit_back ; Point X at menu_credit_back.
        ldb     #4 ; Use 4 in B.
        lbra    stage_panel_text ; Continue at stage_panel_text.

; === Subroutine ===
; Name: menu_paint_rows
; Type: Subroutine
; Category: Presentation
; Summary: Render authored menu records in selection colour or ordinary text colour.
; Deep dive: screen-flow-and-intermissions
; Arguments: Y=record stream. B=positive row count.
; Returns: B restored. Y advances over the records.
; Clobbers: A, X, Y, CC
; Reads: Record destinations, glyph counts and codes, selected row, and disk marker.
; Writes: BACK pixels, text colour at $29, and row counter at $D1.
; Side effects: Calls stage_panel_text for each label.
; Invariants: Records begin with a destination word and a length byte. Disk inserts SOUND before BACK
;   without changing the authored BACK record.
; Other entry points: None
; === End ===
menu_paint_rows
        pshs    b ; Save B on the system stack.
        clr     $D1 ; Clear painted row index and set Z.
; FEAT-005 local branch boundary: menu label row.
menu_label_row
        ldb     $D1 ; Read painted row index into B.
        cmpb    #6 ; Compare B with 6 to set branch flags.
        bne     menu_label_select ; Branch to menu_label_select if B differs from 6.
        lda     DISK_BUILD_FLAG ; Read disk build marker into A.
        cmpa    #$5A ; Compare A with $5A to set branch flags.
        bne     menu_label_select ; Branch to menu_label_select if A differs from $5A.
        incb                    ; disk-only SOUND precedes BACK
; Select label colour after translating disk BACK to index six.
menu_label_select
        lda     #7 ; Use 7 in A.
        cmpb    MENU_SELECT ; Compare B with memory at menu select to set branch flags.
        bne     menu_label_colour ; Branch to menu_label_colour if B differs from memory at menu select.
        lda     #10 ; Use 10 in A.
; FEAT-005 local branch boundary: menu label colour.
menu_label_colour
        sta     $29 ; Store A in glyph colour.
        ldx     ,y++ ; Read the next destination word into X and advance past it.
        ldb     ,y+ ; Load B from Y with postincrement by 1.
        lbsr    stage_panel_text ; Draw a count-delimited run of authored panel glyphs.
        inc     $D1 ; Increment painted row index and update N and Z.
        lda     $D1 ; Read painted row index into A.
        cmpa    ,s ; Compare A with memory at S to set branch flags.
        blo     menu_label_row ; Branch to menu_label_row if A is below memory at S.
        puls    b,pc ; Restore B and return through the stacked PC.

; === Subroutine ===
; Name: menu_paint_options
; Type: Subroutine
; Category: Presentation
; Summary: Forward Options painting to the fixed page-$24 tail vector.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: As for options_paint.
; Reads: Selection, provider and Options values.
; Writes: Prepared BACK pixels.
; Side effects: Tail-jumps to OPTIONS_PAINT_EXEC.
; Invariants: Options module and shared glyph helpers must already occupy their page-$24 slots.
; Other entry points: None
; === End ===
menu_paint_options
        jmp     OPTIONS_PAINT_EXEC ; Tail-transfer to OPTIONS_PAINT_EXEC.

; === Subroutine ===
; Name: menu_sound_cycle
; Type: Subroutine
; Category: Options and audio
; Summary: Forward Sound input to the Options tail's fixed cycle entry.
; Deep dive: audio-events-and-backends
; Arguments: None
; Returns: Same as options_cycle.
; Clobbers: Same as options_cycle.
; Reads: Selection, menu events, and provider state.
; Writes: Same as options_cycle.
; Side effects: Tail-jumps to OPTIONS_CYCLE_EXEC.
; Invariants: The Options tail and High Score helper are resident together on page $24.
; Other entry points: None
; === End ===
menu_sound_cycle
        jmp     OPTIONS_CYCLE_EXEC ; Tail-transfer to OPTIONS_CYCLE_EXEC.
        include "ladybug_menu_records.inc"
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
        lda     #9 ; Use 9 in A.
init_scores_row
        sta     ,u+ ; Store A in U with postincrement by 1.
        clr     ,u+ ; Clear U with postincrement by 1 and set Z.
        clr     ,u+ ; Clear U with postincrement by 1 and set Z.
        pshs    a ; Save A on the system stack.
        ldx     #highscore_default_name_data ; Point X at highscore default name data.
        ldy     #7 ; Point Y at 7.
init_scores_name
        lda     ,x+ ; Read the current source element into A and advance X.
        sta     ,u+ ; Store A in U with postincrement by 1.
        leay    -1,y ; Count down the remaining rows or bytes in Y and set Z when exhausted.
        bne     init_scores_name ; Branch to init_scores_name on nonzero.
        puls    a ; Restore A from the system stack.
        deca ; Decrement A and update N and Z.
        bne     init_scores_row ; Branch to init_scores_row when A is nonzero.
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
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.
highscore_name_hold
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.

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
; Invariants: The insertion candidate has a fixed-width score and seven name cells.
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
        lda     PRES_NAME_TILE ; Read name action or probe direction scratch into A.
        cmpa    #DIR_N ; Compare A with DIR_N to set branch flags.
        beq     name_can_n ; Branch to name_can_n if A equals DIR_N.
        cmpa    #DIR_E ; Compare A with DIR_E to set branch flags.
        beq     name_can_e ; Branch to name_can_e if A equals DIR_E.
        cmpa    #DIR_S ; Compare A with DIR_S to set branch flags.
        beq     name_can_s ; Branch to name_can_s if A equals DIR_S.
        bitb    #8 ; Test B against 8 while preserving the accumulator.
        bra     name_can_result ; Continue at name_can_result.
name_can_n
        bitb    #1 ; Test B against 1 while preserving the accumulator.
        bra     name_can_result ; Continue at name_can_result.
name_can_e
        bitb    #2 ; Test B against 2 while preserving the accumulator.
        bra     name_can_result ; Continue at name_can_result.
name_can_s
        bitb    #4 ; Test B against 4 while preserving the accumulator.
name_can_result
        beq     name_can_blocked ; Branch to name_can_blocked if B and 4 have no set bit in common.
        lda     #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.
name_can_blocked
        clra ; Clear A and set Z.
        rts ; Return with the result set on the preceding line.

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
        bsr     draw_name_fields ; Paint the pending name and the TOP name appropriate to the insertion rank.
        bsr     draw_entry_scores ; Paint the entry score and the existing or preview TOP values at their authored destinations.
        lbsr    capture_initial ; Seed both framebuffer owners' cursor origins and saved backgrounds.
        lbsr    draw_cursor ; Tail-call the resident player renderer at the Name Entry cursor position.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: draw_name_fields
; Type: Subroutine
; Category: Scores and turns
; Summary: Paint the pending name and the TOP name appropriate to the insertion rank.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Pending name, insertion rank, and first ranked name.
; Writes: Two Name Entry name spans on BACK.
; Side effects: Calls draw_record_name.
; Invariants: A rank-zero candidate supplies the preview TOP name.
; Other entry points: None
; === End ===
draw_name_fields
        ldx     #PRES_PENDING_NAME ; Point X at pres pending name.
        ldy     #PRESENTATION_NAME_ENTRY_NAME_DST ; Point Y at PRESENTATION_NAME_ENTRY_NAME_DST.
        lbsr    draw_record_name ; Paint the fixed-width name component of a ranking record.
        lda     PRES_INSERT ; Read pending insertion rank into A.
        bne     entry_name_top_old ; Branch to entry_name_top_old on nonzero.
        ldx     #PRES_PENDING_NAME ; Point X at pres pending name.
        bra     entry_name_top_draw ; Continue at entry_name_top_draw.
entry_name_top_old
        ldx     #PRES_HIGHSCORE_BASE+3 ; Point X at PRES_HIGHSCORE_BASE+3.
entry_name_top_draw
        ldy     #PRESENTATION_NAME_ENTRY_TOP_NAME_DST ; Point Y at PRESENTATION_NAME_ENTRY_TOP_NAME_DST.
        lbsr    draw_record_name ; Paint the fixed-width name component of a ranking record.
draw_name_done
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: draw_entry_scores
; Type: Subroutine
; Category: Scores and turns
; Summary: Paint the entry score and the existing or preview TOP values at their authored
;   destinations.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: As for the shared score painter, plus A, X and Y.
; Reads: Pending score, insertion index, and the current first rank.
; Writes: Name Entry score spans on prepared BACK.
; Side effects: Calls draw_score.
; Invariants: Only a rank-zero candidate replaces displayed TOP before commit.
; Other entry points: None
; === End ===
draw_entry_scores
        ldx     #PRES_SCORE_H ; Point X at high pending score byte.
        ldy     #PRESENTATION_NAME_ENTRY_SCORE_DST ; Point Y at PRESENTATION_NAME_ENTRY_SCORE_DST.
        lbsr    draw_score ; Forward a packed-decimal score and its destination to the shared presentation score painter.
        lda     PRES_INSERT ; Read pending insertion rank into A.
        bne     entry_top_old ; Branch to entry_top_old on nonzero.
        ldx     #PRES_SCORE_H ; Point X at high pending score byte.
        bra     entry_top_right ; Continue at entry_top_right.
; The pending score belongs below the first row. Use the current table leader for TOP.
entry_top_old
        ldx     #PRES_HIGHSCORE_BASE ; Point X at pres highscore base.
entry_top_right
        ldy     #PRESENTATION_NAME_ENTRY_TOP_RIGHT_DST ; Point Y at PRESENTATION_NAME_ENTRY_TOP_RIGHT_DST.
        bsr     draw_score ; Forward a packed-decimal score and its destination to the shared presentation score painter.
        lda     PRES_INSERT ; Read pending insertion rank into A.
        bne     entry_top_left_old ; Branch to entry_top_left_old on nonzero.
        ldx     #PRES_SCORE_H ; Point X at high pending score byte.
        bra     entry_top_left ; Continue at entry_top_left.
entry_top_left_old
        ldx     #PRES_HIGHSCORE_BASE ; Point X at pres highscore base.
entry_top_left
        ldy     #PRESENTATION_NAME_ENTRY_TOP_DST ; Point Y at PRESENTATION_NAME_ENTRY_TOP_DST.
        lbsr    draw_score ; Forward a packed-decimal score and its destination to the shared presentation score painter.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: render_high_score
; Type: Subroutine
; Category: Scores and turns
; Summary: Map BACK, ensure the ranking table is seeded, and paint its rows.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Rank state and authored framebuffer destinations.
; Writes: Ranking pixels and initialization state when first entered.
; Side effects: Calls the framebuffer mapper and ranking painter.
; Invariants: The working ranking table is seeded before the renderer reads it.
; Other entry points: None
; === End ===
render_high_score
        jsr     PRES_MODULE_MAP_BACK ; Map the active BACK framebuffer.
        lbsr    init_scores ; Seed the nine rank records once per session with 10,000 and the default name.
        bsr     draw_high_score_screen ; Walk the ranked records from TOP through the remaining rows.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: draw_high_score_screen
; Type: Subroutine
; Category: Scores and turns
; Summary: Walk the ranked records from TOP through the remaining rows.
; Deep dive: scores-turns-and-pause
; Arguments: X and U are initialized locally.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Table records and authored destination geometry.
; Writes: Prepared ranking screen pixels.
; Side effects: Calls draw_high_score_entry for each row.
; Invariants: The first row uses the separately authored TOP span.
; Other entry points: None
; === End ===
draw_high_score_screen
        ldx     #PRES_HIGHSCORE_BASE ; Point X at pres highscore base.
        ldu     #PRESENTATION_HIGHSCORE_TOP_NAME_DST ; Point U at PRESENTATION_HIGHSCORE_TOP_NAME_DST.
        bsr     draw_high_score_entry ; Render a single rank record's name and score at its paired destinations.
        leau    PRESENTATION_HIGHSCORE_RANK_02_NAME_DST-PRESENTATION_HIGHSCORE_TOP_NAME_DST,u ; Advance U to U plus PRESENTATION_HIGHSCORE_RANK_02_NAME_DST-PRESENTATION_HIGHSCORE_TOP_NAME_DST.
        ldb     #PRESENTATION_HIGHSCORE_COUNT-1 ; Use PRESENTATION_HIGHSCORE_COUNT-1 in B.
draw_high_score_rows
        pshs    b ; Save B on the system stack.
        bsr     draw_high_score_entry ; Render a single rank record's name and score at its paired destinations.
        puls    b ; Restore B from the system stack.
        leau    1280,u ; Advance U to U plus 1280.
        decb ; Decrement B and update N and Z.
        bne     draw_high_score_rows ; Branch to draw_high_score_rows when B is nonzero.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: draw_high_score_entry
; Type: Subroutine
; Category: Scores and turns
; Summary: Render a single rank record's name and score at its paired destinations.
; Deep dive: scores-turns-and-pause
; Arguments: X=record start, U=name destination.
; Returns: X advances to the next record on the normal painter path. U is restored.
; Clobbers: A, B, X, Y, CC
; Reads: Three score bytes, seven name glyphs, and destination geometry.
; Writes: Name and score pixels, and record-pointer scratch.
; Side effects: Calls the name and score painters.
; Invariants: The record remains ten bytes wide.
; Other entry points: None
; === End ===
draw_high_score_entry
        stx     PRES_NAME_PTR ; Store X in callback continuation word.
        pshs    u ; Save U on the system stack.
        tfr     u,y ; Copy U into Y without changing flags.
        ldx     PRES_NAME_PTR ; Read callback continuation word into X.
        leax    3,x ; Advance X to X plus 3.
        bsr     draw_record_name ; Paint the fixed-width name component of a ranking record.
        puls    u ; Restore U from the system stack.
        pshs    u ; Save U on the system stack.
        tfr     u,y ; Copy U into Y without changing flags.
        leay    PRESENTATION_HIGHSCORE_TOP_SCORE_DST-PRESENTATION_HIGHSCORE_TOP_NAME_DST,y ; Advance Y to Y plus PRESENTATION_HIGHSCORE_TOP_SCORE_DST-PRESENTATION_HIGHSCORE_TOP_NAME_DST.
        ldx     PRES_NAME_PTR ; Read callback continuation word into X.
        bsr     draw_score ; Forward a packed-decimal score and its destination to the shared presentation score painter.
        puls    u ; Restore U from the system stack.
        leax    7,x ; Advance X to X plus 7.
        rts ; Return to the address on the system stack.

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
; Other entry points: None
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
        bsr     capture_owner ; Record the new cursor origin and save its background for the painted owner.
        bsr     draw_cursor ; Tail-call the resident player renderer at the Name Entry cursor position.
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
        bsr     capture_cursor ; Save the 16-scanline cursor footprint from BACK into a contiguous buffer.
        rts ; Return to the address on the system stack.
capture_a
        ldu     #PRES_CURSOR_SAVE_A ; Point U at pres cursor save a.
        ldx     PLAYER_FB ; Read cursor framebuffer pointer into X.
        stx     PRES_NAME_PTR_A ; Store X in pres name ptr a.
        bsr     capture_cursor ; Save the 16-scanline cursor footprint from BACK into a contiguous buffer.
        rts ; Return to the address on the system stack.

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


        endc
