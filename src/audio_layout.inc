; Unbanked foreground gateway and state, shared by the resident callers.
; === Variable ===
; Name: AUDIO_ACTIVE_PAGE
; Type: Variable
; Category: audio-memory-layout
; Summary: Physical page currently selected for banked audio.
; Deep dive: audio-events-and-backends
; Reads: Resident gateways and audio switch paths
; Writes: Boot and validated backend selection
; Side effects: None
; Invariants: One byte. Maps through PAR5.
; === End ===
AUDIO_ACTIVE_PAGE      equ $02BE
; === Workspace ===
; Name: AUDIO_GUARD_RAM
; Type: Workspace
; Category: audio-memory-layout
; Summary: Resident address for the copied audio completion guard.
; Deep dive: audio-events-and-backends
; Reads: Transition callers
; Writes: audio_init_impl copies 21 bytes
; Side effects: Defines storage used to transfer control from a fixed address.
; Invariants: Used after boot descriptors retire; ends at the published busy byte.
; === End ===
AUDIO_GUARD_RAM        equ $02BF
; === Workspace ===
; Name: AUDIO_SERVICE_GATEWAY
; Type: Workspace
; Category: audio-memory-layout
; Summary: Resident address for the copied phase gate and bank-restoring return.
; Deep dive: audio-events-and-backends
; Reads: Foreground tick callers
; Writes: audio_init_impl copies 19 bytes
; Side effects: Defines storage used to transfer control from a fixed address.
; Invariants: Gameplay and return entry offsets are verified against the template.
; === End ===
AUDIO_SERVICE_GATEWAY  equ $02DD
; === Variable ===
; Name: AUDIO_SERVICE_GAMEPLAY
; Type: Variable
; Category: audio-memory-layout
; Summary: Fixed resident entry inside the audio gate that skips phase dispatch.
; Deep dive: audio-events-and-backends
; Reads: Gameplay callers use this address
; Writes: None
; Side effects: None
; Invariants: Build checks the offset against audio_service_gameplay_bytes.
; === End ===
AUDIO_SERVICE_GAMEPLAY equ $02E3
; === Variable ===
; Name: AUDIO_SERVICE_RETURN
; Type: Variable
; Category: audio-memory-layout
; Summary: Fixed resident return entry used when banked audio must restore PAR5.
; Deep dive: audio-events-and-backends
; Reads: Banked service and initializer use this address
; Writes: None
; Side effects: None
; Invariants: A supplies the restored page; return executes outside PAR5.
; === End ===
AUDIO_SERVICE_RETURN   equ $02EC

; Retained boot inventory in unbanked page $38. Backend order is the bit order.
; === Workspace ===
; Name: DISK_SELECT_BANK
; Type: Workspace
; Category: audio-memory-layout
; Summary: Resident disk-selector bank-switch entry address.
; Deep dive: audio-events-and-backends
; Reads: Disk boot selector
; Writes: Disk boot installs the helper
; Side effects: None
; Invariants: Used during disk boot.
; === End ===
DISK_SELECT_BANK       equ $01E0
; === Variable ===
; Name: DISK_BUILD_FLAG
; Type: Variable
; Category: audio-memory-layout
; Summary: Cookie indicating whether the retained disk sound inventory is valid.
; Deep dive: audio-events-and-backends
; Reads: Sound Options and disk selection
; Writes: Disk boot sets $5A; cartridge boot clears it
; Side effects: None
; Invariants: Only disk boot publishes the backend table.
; === End ===
DISK_BUILD_FLAG        equ $01F0
; === Variable ===
; Name: SOUND_DETECTED_MASK
; Type: Variable
; Category: audio-memory-layout
; Summary: Bit set of detected disk audio backends.
; Deep dive: audio-events-and-backends
; Reads: Options sound selection
; Writes: Disk device detection
; Side effects: None
; Invariants: Bit position matches backend ID and both parallel table offsets.
; === End ===
SOUND_DETECTED_MASK    equ $01F1
; === Table ===
; Name: SOUND_BACKEND_PAGES
; Type: Table
; Category: audio-memory-layout
; Summary: Seven physical audio page bytes indexed by backend ID.
; Deep dive: audio-events-and-backends
; Reads: Disk audio selection and Options
; Writes: Disk boot inventory
; Side effects: None
; Invariants: Entry order matches SOUND_DETECTED_MASK.
; === End ===
SOUND_BACKEND_PAGES    equ $01F2
; === Table ===
; Name: SOUND_BACKEND_SLOTS
; Type: Table
; Category: audio-memory-layout
; Summary: Seven Multi-Pak Interface slot bytes indexed by backend ID.
; Deep dive: audio-events-and-backends
; Reads: Disk audio selection and Options
; Writes: Disk boot inventory
; Side effects: None
; Invariants: Entry order matches SOUND_BACKEND_PAGES.
; === End ===
SOUND_BACKEND_SLOTS    equ $01F9
; @audit {"id":"menu-sound-mode","kind":"scratch","symbol":"MENU_SOUND_MODE","modules":["resident-runtime"],"reference_modules":["resident-runtime","highscore-helper","audio-runtime","options-runtime","two-player-runtime"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Options sound selection","initialization":"disk_choose_audio before boot handoff","lifetime":"Disk boot session; cartridge never reads it","clobbers":"Validated Options sound switch writes the detected backend ID, 0 through 6."}
; === Variable ===
; Name: MENU_SOUND_MODE
; Type: Variable
; Category: audio-memory-layout
; Summary: Validated active sound backend ID on disk.
; Deep dive: audio-events-and-backends
; Reads: Options sound provider
; Writes: Disk boot and sound selection
; Side effects: None
; Invariants: Values 0 through 6 correspond to inventory IDs.
; === End ===
MENU_SOUND_MODE       equ $02D9
; @audit {"id":"menu-sound-wave","kind":"scratch","symbol":"MENU_SOUND_WAVE","modules":["resident-runtime"],"reference_modules":["resident-runtime","audio-runtime","options-runtime","sound-panel"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Sound options","initialization":"disk_choose_audio and cartridge boot initialize zero","lifetime":"Retained from boot through all foreground phases","clobbers":"Waveform, zero for triangle and one for square."}
; === Variable ===
; Name: MENU_SOUND_WAVE
; Type: Variable
; Category: audio-memory-layout
; Summary: Sampled waveform preference.
; Deep dive: audio-events-and-backends
; Reads: Sampled driver initialization and publication
; Writes: Boot and Options
; Side effects: None
; Invariants: Zero selects triangle and one selects square; one-bit output has its own shape.
; === End ===
MENU_SOUND_WAVE equ $02DA
; @audit {"id":"menu-sound-octave","kind":"scratch","symbol":"MENU_SOUND_OCTAVE","modules":["resident-runtime"],"reference_modules":["resident-runtime","audio-runtime","options-runtime","sound-panel"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Sound options","initialization":"disk_choose_audio and cartridge boot initialize zero","lifetime":"Retained from boot through all foreground phases","clobbers":"Octave, zero for normal and one for minus one octave."}
; === Variable ===
; Name: MENU_SOUND_OCTAVE
; Type: Variable
; Category: audio-memory-layout
; Summary: Sampled pitch offset preference.
; Deep dive: audio-events-and-backends
; Reads: Sampled publication
; Writes: Boot and Options
; Side effects: None
; Invariants: Zero is normal and one halves supported nonzero increments.
; === End ===
MENU_SOUND_OCTAVE equ $02DB
; @audit {"id":"menu-sound-mix","kind":"scratch","symbol":"MENU_SOUND_MIX","modules":["resident-runtime"],"reference_modules":["resident-runtime","audio-runtime","options-runtime","sound-panel"],"width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"Sound options","initialization":"disk_choose_audio and cartridge boot initialize zero","lifetime":"Retained from boot through all foreground phases","clobbers":"Mix preference, zero for balanced, one for music and two for effects."}
; === Variable ===
; Name: MENU_SOUND_MIX
; Type: Variable
; Category: audio-memory-layout
; Summary: Software mixer preference.
; Deep dive: audio-events-and-backends
; Reads: audio_mix
; Writes: Boot and Options
; Side effects: None
; Invariants: Zero balances by priority, one favors music, two favors effects.
; === End ===
MENU_SOUND_MIX equ $01EF
; Fixed banked ABI owned by audio_runtime.s; build_disk.py checks every page.
; === Variable ===
; Name: AUDIO_INIT_BANKED
; Type: Variable
; Category: audio-memory-layout
; Summary: Fixed initialization vector address in each mapped backend.
; Deep dive: audio-events-and-backends
; Reads: Resident audio switch and pause code
; Writes: None
; Side effects: None
; Invariants: Disk build validates the vector across backend pages.
; === End ===
AUDIO_INIT_BANKED     equ $A003
; === Variable ===
; Name: AUDIO_MUTE_BANKED
; Type: Variable
; Category: audio-memory-layout
; Summary: Fixed mute vector address in each mapped backend.
; Deep dive: audio-events-and-backends
; Reads: Resident audio switch and pause code
; Writes: None
; Side effects: None
; Invariants: Valid only with the corresponding backend mapped.
; === End ===
AUDIO_MUTE_BANKED     equ $A2BA
