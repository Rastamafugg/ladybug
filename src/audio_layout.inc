; Unbanked foreground gateway and state, shared by the resident callers.
AUDIO_ACTIVE_PAGE      equ $02BE
AUDIO_GUARD_RAM        equ $02BF
AUDIO_SERVICE_GATEWAY  equ $02DD
AUDIO_SERVICE_GAMEPLAY equ $02E3
AUDIO_SERVICE_RETURN   equ $02EC

; Retained boot inventory in unbanked page $38. Backend order is the bit order.
DISK_SELECT_BANK       equ $01E0
DISK_BUILD_FLAG        equ $01F0
SOUND_DETECTED_MASK    equ $01F1
SOUND_BACKEND_PAGES    equ $01F2
SOUND_BACKEND_SLOTS    equ $01F9
