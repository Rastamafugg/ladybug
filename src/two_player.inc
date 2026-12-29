; Foreground session state. The bootstrap uses the same low RAM as scratch.

; === Variable ===
; Name: PLAYER_COUNT
; Type: Variable
; Category: session
; Summary: Selected number of players in the current session.
; Deep dive: scores-turns-and-pause
; Reads: Score and turn dispatch.
; Writes: tp_new_session_impl.
; Side effects: None
; Invariants: The valid values are 1 and 2.
; === End ===
PLAYER_COUNT    equ $02F4

; === Variable ===
; Name: ACTIVE_PLAYER
; Type: Variable
; Category: session
; Summary: Zero-based index of the player who owns live state.
; Deep dive: scores-turns-and-pause
; Reads: Turn controller and HUD.
; Writes: Session start and tp_begin_turn_impl.
; Side effects: None
; Invariants: 0 denotes P1 and 1 denotes P2.
; === End ===
ACTIVE_PLAYER   equ $02F5

; === Variable ===
; Name: PLAYER_INIT
; Type: Variable
; Category: session
; Summary: Bit mask of players whose initial turn has begun.
; Deep dive: scores-turns-and-pause
; Reads: tp_begin_turn_impl.
; Writes: Session start and turn controller.
; Side effects: None
; Invariants: Each initialized player is saved on departure before restoring that player's turn.
; === End ===
PLAYER_INIT     equ $02F6

; === Variable ===
; Name: PLAYER_FINISHED
; Type: Variable
; Category: session
; Summary: Bit mask of players retired by terminal death.
; Deep dive: scores-turns-and-pause
; Reads: Turn controller.
; Writes: Session start and tp_death_impl.
; Side effects: None
; Invariants: Mask value 3 means both players are finished.
; === End ===
PLAYER_FINISHED equ $02F7

; === Variable ===
; Name: PLAYER_QUALIFY
; Type: Variable
; Category: session
; Summary: Bit mask of players whose final scores qualify for Name Entry.
; Deep dive: scores-turns-and-pause
; Reads: High-score naming flow.
; Writes: tp_new_session_impl clears it and highscore_next_player sets qualifying bits.
; Side effects: None
; Invariants: Candidate numbers 1 and 2 are their respective bit masks.
; === End ===
PLAYER_QUALIFY  equ $02F8

; === Variable ===
; Name: PLAYER_NAME
; Type: Variable
; Category: session
; Summary: Zero-based cursor for deferred Name Entry.
; Deep dive: scores-turns-and-pause
; Reads: tp_name_next_impl.
; Writes: Session start and tp_name_next_impl.
; Side effects: None
; Invariants: $FF places the next increment before the first candidate.
; === End ===
PLAYER_NAME     equ $02F9

; === Variable ===
; Name: TURN_STATE
; Type: Variable
; Category: session
; Summary: Pending Level Start or Game Over transition code.
; Deep dive: scores-turns-and-pause
; Reads: Turn controller and pause eligibility.
; Writes: Turn controller and pause Quit.
; Side effects: None
; Invariants: 0 means no pending handoff.
; === End ===
TURN_STATE      equ $02FA

; === Variable ===
; Name: TURN_TARGET
; Type: Variable
; Category: session
; Summary: Zero-based incoming player for the next Level Start.
; Deep dive: scores-turns-and-pause
; Reads: tp_begin_turn_impl.
; Writes: Death and post-Game Over controller.
; Side effects: None
; Invariants: Meaningful when TURN_STATE is TURN_LEVEL.
; === End ===
TURN_TARGET     equ $02FB

TURN_LEVEL      equ 1
TURN_GAME_OVER  equ 2

; === Table ===
; Name: TP_RESET_ENEMIES
; Type: Table
; Category: interface
; Summary: First fixed entry address in the page-$27 controller jump table.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Resident and presentation callers.
; Writes: None
; Side effects: Each entry dispatches to one helper in the mapped controller.
; Invariants: Three-byte JMP entries start at $8000, in the same order as two_player_runtime.s.
; === End ===
TP_RESET_ENEMIES equ $8000
TP_NEW_SESSION   equ $8003
TP_DEATH         equ $8006
TP_BEGIN_TURN    equ $8009
TP_NAME_NEXT     equ $800C
TP_AFTER_OVER    equ $800F
TP_INIT_GAME     equ $8012
TP_HUD_SCORES    equ $8015
TP_BUILD_GATE_LISTS equ $8018

; Retired bootstrap decoder scratch. The option is shared by both players.

; === Variable ===
; Name: MENU_SKULL_MODE
; Type: Variable
; Category: gameplay
; Summary: Shared Options setting for droppable skulls.
; Deep dive: scores-turns-and-pause
; Reads: Gameplay and menu code.
; Writes: Options and startup.
; Side effects: None
; Invariants: Shared across both players while the inventory is per player.
; === End ===
MENU_SKULL_MODE equ $02FC

; === Variable ===
; Name: SKULLS_LEFT
; Type: Variable
; Category: gameplay
; Summary: Unspent skull inventory in the active stage.
; Deep dive: scores-turns-and-pause
; Reads: Gameplay and HUD.
; Writes: Stage init, turn restore and successful drops.
; Side effects: None
; Invariants: Included in each packed 665-byte turn record.
; === End ===
SKULLS_LEFT     equ $02FD

; === Variable ===
; Name: SKULL_SAFE_SLOT
; Type: Variable
; Category: gameplay
; Summary: One-based index of the dropped skull whose cell the player has yet to leave.
; Deep dive: scores-turns-and-pause
; Reads: Skull tick and collision logic.
; Writes: Drop, movement and transition logic.
; Side effects: None
; Invariants: 0 disables the temporary collision exemption.
; === End ===
SKULL_SAFE_SLOT equ $02FE

; === Variable ===
; Name: SKULL_DROP_PENDING
; Type: Variable
; Category: gameplay
; Summary: Latched request to try a drop when gameplay resolves the aligned cell.
; Deep dive: scores-turns-and-pause
; Reads: tp_skull_tick_impl.
; Writes: Input, drop and transition paths.
; Side effects: None
; Invariants: Successful placement consumes the pending request.
; === End ===
SKULL_DROP_PENDING equ $02FF

; === Variable ===
; Name: FBM_SKULL_PENDING
; Type: Variable
; Category: rendering
; Summary: Offset of the pending skull replay mask in each framebuffer metadata record.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Skull renderer and dot reduction path.
; Writes: Skull drop, dot reduction and owner redraw.
; Side effects: Marks the selected owner for a later replay.
; Invariants: One bit per reserved skull slot and independent masks for A and B.
; === End ===
FBM_SKULL_PENDING equ 195

; === Variable ===
; Name: FBM_SKULL_COUNT
; Type: Variable
; Category: rendering
; Summary: Offset of the number of skull inventory glyphs currently painted on a framebuffer owner.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Skull HUD renderer.
; Writes: Skull HUD renderer.
; Side effects: None
; Invariants: Owner records retain separate counts so an A/B swap cannot suppress a needed redraw.
; === End ===
FBM_SKULL_COUNT equ 196
TP_SKULL_TICK equ $801B
TP_SKULL_DOT equ $801E

; Retired bootstrap proof, segment count and box cursor; runtime only.
; @audit {"id":"pause-retired-bootstrap-state","kind":"scratch","symbol":"PAUSE_FLAG","aliases":["PAUSE_BREAK","PAUSE_DISPLAY"],"width":3,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Page-$27 pause controller and dedicated VBLANK IRQ","initialization":"startup_gmc_entry clears all three bytes after bootstrap retirement","lifetime":"Runtime session after bootstrap proof and segment scratch retires","clobbers":"Pause flag, physical BREAK history and private display request only","reference_modules":["resident-runtime","two-player-runtime"],"modules":["resident-runtime"]}
; === Variable ===
; Name: PAUSE_FLAG
; Type: Variable
; Category: pause
; Summary: Nonzero while the private pause interrupt path owns scanout.
; Deep dive: scores-turns-and-pause
; Reads: Resident IRQ dispatcher.
; Writes: Startup and pause_run.
; Side effects: Changes which IRQ path runs.
; Invariants: Shares the retired boot-proof address at $02F1.
; === End ===
PAUSE_FLAG equ $02F1

; === Variable ===
; Name: PAUSE_BREAK
; Type: Variable
; Category: input
; Summary: Previous physical BREAK bit, used to recognize a new press.
; Deep dive: scores-turns-and-pause
; Reads: pause_check.
; Writes: Startup, pause_check and pause_prime.
; Side effects: None
; Invariants: Uses the raw $20 bit.
; === End ===
PAUSE_BREAK equ $02F2

; === Variable ===
; Name: PAUSE_DISPLAY
; Type: Variable
; Category: pause
; Summary: Pending private VBLANK operation, acknowledged by clearing the byte.
; Deep dive: scores-turns-and-pause
; Reads: pause_publish and pause_irq.
; Writes: Startup, pause_run, pause_publish and pause_irq.
; Side effects: Requests a scanout change or options redraw.
; Invariants: 0 is idle, 1 is repaint, and other used values are scanout high bytes.
; === End ===
PAUSE_DISPLAY equ $02F3
TP_MENU_REPEAT equ $8021
TP_PAUSE_CHECK equ $8024
TP_PAUSE_IRQ equ $8027
