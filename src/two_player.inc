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
