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
; @audit {"id":"menu-sound-mode","kind":"scratch","symbol":"MENU_SOUND_MODE","modules":["resident-runtime"],"reference_modules":["resident-runtime","highscore-helper","audio-runtime","options-runtime"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Options sound selection","initialization":"disk_choose_audio before boot handoff","lifetime":"Disk boot session; cartridge never reads it","clobbers":"Validated Options sound switch writes the detected backend ID, 0 through 6."}
MENU_SOUND_MODE       equ $02D9
; Fixed banked ABI owned by audio_runtime.s; build_disk.py checks every page.
AUDIO_INIT_BANKED     equ $A003
AUDIO_MUTE_BANKED     equ $A2BA
