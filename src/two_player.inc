; Foreground session state. The bootstrap uses the same low RAM as scratch.
PLAYER_COUNT    equ $02F4
ACTIVE_PLAYER   equ $02F5
PLAYER_INIT     equ $02F6
PLAYER_FINISHED equ $02F7
PLAYER_QUALIFY  equ $02F8
PLAYER_NAME     equ $02F9
TURN_STATE      equ $02FA
TURN_TARGET     equ $02FB

TURN_LEVEL      equ 1
TURN_GAME_OVER  equ 2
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
MENU_SKULL_MODE equ $02FC
SKULLS_LEFT     equ $02FD
SKULL_SAFE_SLOT equ $02FE
SKULL_DROP_PENDING equ $02FF
FBM_SKULL_PENDING equ 195
FBM_SKULL_COUNT equ 196
TP_SKULL_TICK equ $801B
TP_SKULL_DOT equ $801E

; Retired bootstrap proof, segment count and box cursor; runtime only.
; @audit {"id":"pause-retired-bootstrap-state","kind":"scratch","symbol":"PAUSE_FLAG","aliases":["PAUSE_BREAK","PAUSE_DISPLAY"],"width":3,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Page-$27 pause controller and dedicated VBLANK IRQ","initialization":"startup_gmc_entry clears all three bytes after bootstrap retirement","lifetime":"Runtime session after bootstrap proof and segment scratch retires","clobbers":"Pause flag, physical BREAK history and private display request only","reference_modules":["resident-runtime","two-player-runtime"],"modules":["resident-runtime"]}
PAUSE_FLAG equ $02F1
PAUSE_BREAK equ $02F2
PAUSE_DISPLAY equ $02F3
TP_MENU_REPEAT equ $8021
TP_PAUSE_CHECK equ $8024
TP_PAUSE_IRQ equ $8027
