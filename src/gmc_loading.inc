; Loading-screen code and state for all-RAM mode. The bootstrap installs this area once;
; the resident runtime retires it after both Attract buffers are hydrated.

; === Workspace ===
; Name: BOOT_LOADING_IRQ
; Type: Workspace
; Category: loading
; Summary: Forced-RAM destination for the relocated Loading IRQ image.
; Deep dive: boot-and-bank-mapping
; Reads: CPU through JT_IRQ.
; Writes: boot_loading_video.
; Side effects: Runs while the cartridge window is remapped.
; Invariants: Internal branches in the copied image are position independent.
; === End ===
BOOT_LOADING_IRQ     equ $FE00

; === Workspace ===
; Name: BOOT_LOADING_HYDRATE
; Type: Workspace
; Category: loading
; Summary: Fixed entry in the copied image for the resident two-surface Attract handoff.
; Deep dive: boot-and-bank-mapping
; Reads: Resident startup.
; Writes: Installed with the Loading IRQ image.
; Side effects: May replace JT_IRQ with the resident handler.
; Invariants: Padding fixes the entry at $FE60.
; === End ===
BOOT_LOADING_HYDRATE equ $FE60

; === Variable ===
; Name: BOOT_LOADING_READY
; Type: Variable
; Category: loading
; Summary: Indicates that the resident framebuffer IRQ is callable.
; Deep dive: boot-and-bank-mapping
; Reads: boot_loading_irq.
; Writes: Bootstrap initializes it and resident startup sets it.
; Side effects: Enables delegation to FB_MODULE_IRQ.
; Invariants: When zero, the temporary handler acknowledges VBORD itself and still advances the dot timer.
; === End ===
BOOT_LOADING_READY   equ $FE8B

; === Variable ===
; Name: BOOT_LOADING_TICKS
; Type: Variable
; Category: loading
; Summary: VBORD countdown to the next dot update.
; Deep dive: boot-and-bank-mapping
; Reads: boot_loading_irq.
; Writes: Bootstrap and boot_loading_irq.
; Side effects: None
; Invariants: Reloads to 15 after each update.
; === End ===
BOOT_LOADING_TICKS   equ $FE8C

; === Variable ===
; Name: BOOT_LOADING_OFFSET
; Type: Variable
; Category: loading
; Summary: Byte offset of the next dot slot in the visible Loading frame.
; Deep dive: boot-and-bank-mapping
; Reads: boot_loading_irq.
; Writes: Bootstrap and boot_loading_irq.
; Side effects: None
; Invariants: Increments by four and resets at 28 after seven dots.
; === End ===
BOOT_LOADING_OFFSET  equ $FE8D

; === Workspace ===
; Name: BOOT_LOADING_DOT
; Type: Workspace
; Category: loading
; Summary: Two raster bytes copied from the generated Loading image.
; Deep dive: boot-and-bank-mapping
; Reads: boot_loading_irq.
; Writes: boot_loading_video.
; Side effects: None
; Invariants: High byte forms the top raster and low byte the second.
; === End ===
BOOT_LOADING_DOT     equ $FE8E

; === Variable ===
; Name: BOOT_LOADING_OWNER
; Type: Variable
; Category: loading
; Summary: Resident direct-page flag for the cold Attract hydration owner.
; Deep dive: boot-and-bank-mapping
; Reads: Resident presentation startup.
; Writes: boot_loading_video and boot_loading_hydrate.
; Side effects: Defers normal Attract publication until both surfaces are ready.
; Invariants: The owner marker is negative during cold hydration.
; === End ===
BOOT_LOADING_OWNER   equ $00D9   ; negative while cold Attract owns hydration
