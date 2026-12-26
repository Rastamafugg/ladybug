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
; @audit {"id":"menu-sound-mode","kind":"scratch","symbol":"MENU_SOUND_MODE","modules":["resident-runtime"],"reference_modules":["resident-runtime","highscore-helper","audio-runtime","options-runtime","two-player-runtime"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Options sound selection","initialization":"disk_choose_audio before boot handoff","lifetime":"Disk boot session; cartridge never reads it","clobbers":"Validated Options sound switch writes the detected backend ID, 0 through 6."}
MENU_SOUND_MODE       equ $02D9
; @audit {"id":"menu-sound-wave","kind":"scratch","symbol":"MENU_SOUND_WAVE","modules":["resident-runtime"],"reference_modules":["resident-runtime","audio-runtime","options-runtime","sound-panel"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Sound options","initialization":"disk_choose_audio and cartridge boot initialize zero","lifetime":"Retained from boot through all foreground phases","clobbers":"Waveform, zero for triangle and one for square."}
MENU_SOUND_WAVE equ $02DA
; @audit {"id":"menu-sound-octave","kind":"scratch","symbol":"MENU_SOUND_OCTAVE","modules":["resident-runtime"],"reference_modules":["resident-runtime","audio-runtime","options-runtime","sound-panel"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Sound options","initialization":"disk_choose_audio and cartridge boot initialize zero","lifetime":"Retained from boot through all foreground phases","clobbers":"Octave, zero for normal and one for minus one octave."}
MENU_SOUND_OCTAVE equ $02DB
; @audit {"id":"menu-sound-mix","kind":"scratch","symbol":"MENU_SOUND_MIX","modules":["resident-runtime"],"reference_modules":["resident-runtime","audio-runtime","options-runtime","sound-panel"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Sound options","initialization":"disk_choose_audio and cartridge boot initialize zero","lifetime":"Retained from boot through all foreground phases","clobbers":"Mix preference, zero for balanced, one for music and two for effects."}
MENU_SOUND_MIX equ $01EF
; Fixed banked ABI owned by audio_runtime.s; build_disk.py checks every page.
AUDIO_INIT_BANKED     equ $A003
AUDIO_MUTE_BANKED     equ $A2BA
