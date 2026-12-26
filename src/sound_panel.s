; DOC-002 source-contract mirror contract sound_panel_paint profile=presentation: Paint compact provider-specific Sound rows into prepared BACK below the PAR4 window, using the caller-supplied visibility mask.
; DOC-002 source-contract mirror contract menu_sound_text profile=presentation: Render one packed Sound label or value through the page-24 glyph interface.
; DOC-002 source-contract mirror profile presentation Inputs: Presentation state, interval timer, input edges, current map, and the selected auxiliary profile
; DOC-002 source-contract mirror profile presentation Outputs: Updated presentation state and the dispatcher retain/release status when applicable
; DOC-002 source-contract mirror profile presentation Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile presentation Reads: Presentation direct-page state, cold payloads, authored map streams, and input state
; DOC-002 source-contract mirror profile presentation Writes: Presentation state, mapped BACK pixels, and presentation-owned persistent metadata
; DOC-002 source-contract mirror profile presentation Side effects: May retain the foreground interval or produce a complete presentation surface
; DOC-002 source-contract mirror profile presentation Invariants: Gameplay simulation begins only after release; hidden hydration may prepare initial-stage state and hold it unchanged until release; FRONT publication remains IRQ-owned

; The Options tail borrows PAR4 for this compact Sound panel painter.
; The descriptor walk advances screen rows only for fields visible to the active backend.

        include "audio_layout.inc"
        include "options_layout.inc"
        include "ladybug_options_imports.inc"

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
        org SOUND_PANEL_PAINT
; A = provider's visible-row mask. PAR4 maps the Sound panel, PAR5 the
; shared glyph renderer. Every destination is below the borrowed aperture.
; === Subroutine ===
; Name: sound_panel_paint
; Type: Subroutine
; Category: Options and audio
; Summary: Clear the stale Options cells and compact visible Sound rows into BACK.
; Deep dive: audio-events-and-backends
; Arguments: A=visible-row mask.
; Returns: A is preserved.
; Clobbers: B, X, Y, U, CC
; Reads: Clear destinations, row descriptors, provider state, and current selection.
; Writes: Prepared BACK spans and shared glyph colour at $29.
; Side effects: Calls the page-$24 glyph interface.
; Invariants: PAR4 hosts this panel and PAR5 hosts the shared glyph code. All panel destinations are
;   below $8000.
; Other entry points: None
; === End ===
sound_panel_paint
        pshs    a ; Save A on the system stack.
        ldy     #menu_sound_clear_rows ; Point Y at menu sound clear rows.
        ldu     #0 ; Point U at 0.
menu_sound_clear_row
        ldx     ,y++ ; Read the next destination word into X and advance past it.
        ldb     #8 ; Use 8 in B.
; Clear 23 cells on each scanline before rebuilding the compact provider panel.
menu_sound_clear_scan
        pshs    b ; Save B on the system stack.
        ldb     #46             ; 23 cells, two words per scanline cell
menu_sound_clear_pixels
        stu     ,x++ ; Erase two framebuffer bytes with the zero word in U and advance X.
        decb ; Decrement B and update N and Z.
        bne     menu_sound_clear_pixels ; Branch to menu_sound_clear_pixels when B is nonzero.
        leax    68,x ; Skip the remainder of the 160-byte scanline.
        puls    b ; Restore B from the system stack.
        decb ; Decrement B and update N and Z.
        bne     menu_sound_clear_scan ; Branch to menu_sound_clear_scan when B is nonzero.
        cmpy    #menu_sound_clear_end ; Compare Y with menu_sound_clear_end to set branch flags.
        blo     menu_sound_clear_row ; Branch to menu_sound_clear_row if Y is below menu_sound_clear_end.

        ldx     #menu_options_fields-60 ; Point X at menu_options_fields-60.
        ldu     #menu_sound_rows ; Point U at menu sound rows.
        ldb     #SOUND_FIRST ; Use SOUND_FIRST in B.
; Panel rows pack upward into the next visible destination. Advance the descriptor for every semantic row and the screen destination for visible rows only.
menu_sound_draw_row
        pshs    x ; Save X on the system stack.
        ldx     #menu_sound_panel_bits-SOUND_FIRST ; Point X at menu_sound_panel_bits-SOUND_FIRST.
        lda     b,x ; Load A from X indexed by B.
        puls    x ; Restore X from the system stack.
        bita    ,s ; Test A against memory at S while preserving the accumulator.
        beq     menu_sound_draw_next ; Branch to menu_sound_draw_next if A and memory at S have no set bit in common.
        lda     #7 ; Use 7 in A.
        cmpb    MENU_SELECT ; Compare B with memory at menu select to set branch flags.
        bne     menu_sound_draw_colour ; Branch to menu_sound_draw_colour if B differs from memory at menu select.
        lda     #10 ; Use 10 in A.
menu_sound_draw_colour
        sta     $29 ; Store A in glyph colour.
        pshs    b,x ; Save B, X on the system stack.
        ldy     ,u ; Load Y from U.
        bsr     menu_sound_text ; Paint one bit-7-terminated run of Sound label or value glyphs.
        ldx     1,s ; Load X from S plus 1.
        leax    52,x ; Advance X to X plus 52.
        ldy     2,u ; Load Y from U plus 2.
        beq     menu_sound_draw_done ; Branch to menu_sound_draw_done on zero.
        lda     ,y ; Load A from Y.
        ldy     4,u ; Load Y from U plus 4.
        tsta ; Set N and Z from A.
        beq     menu_sound_draw_value ; Branch to menu_sound_draw_value when A is zero.
; Each stored setting counts whole packed strings. Skip only when a byte has its bit-7 terminator set.
menu_sound_skip_value
        tst     ,y+ ; Set N and Z from Y with postincrement by 1.
        bpl     menu_sound_skip_value ; Branch to menu_sound_skip_value on nonnegative.
        deca ; Decrement A and update N and Z.
        bne     menu_sound_skip_value ; Branch to menu_sound_skip_value when A is nonzero.
menu_sound_draw_value
        bsr     menu_sound_text ; Paint one bit-7-terminated run of Sound label or value glyphs.
menu_sound_draw_done
        puls    b,x ; Restore B, X from the system stack.
        leax    2560,x ; Advance X to X plus 2560.
menu_sound_draw_next
        leau    6,u ; Advance U to U plus 6.
        incb ; Increment B and update N and Z.
        cmpb    #SOUND_LAST ; Compare B with SOUND_LAST to set branch flags.
        bls     menu_sound_draw_row ; Branch to menu_sound_draw_row if B is at most SOUND_LAST.
        puls    a,pc ; Restore A and return through the stacked PC.

; The last glyph of each packed string has bit 7 set.
; === Subroutine ===
; Name: menu_sound_text
; Type: Subroutine
; Category: Options and audio
; Summary: Paint one bit-7-terminated run of Sound label or value glyphs.
; Deep dive: audio-events-and-backends
; Arguments: Y=packed run, X=destination, $29=colour.
; Returns: X and Y advance past the run.
; Clobbers: A, X, Y, CC
; Reads: Glyph bytes and their terminal bits.
; Writes: Prepared BACK text span.
; Side effects: Calls stage_panel_char once per glyph.
; Invariants: The terminal byte contributes a glyph after bit 7 is masked off.
; Other entry points: None
; === End ===
menu_sound_text
        lda     ,y+ ; Read the next glyph or descriptor byte and advance Y.
        pshs    a ; Save A on the system stack.
        anda    #$7F ; Mask A with $7F.
        jsr     stage_panel_char ; Translate an authored glyph and paint its resident mask.
        puls    a ; Restore A from the system stack.
        tsta ; Set N and Z from A.
        bpl     menu_sound_text ; Branch to menu_sound_text on nonnegative.
        rts ; Return to the address on the system stack.

; === Table ===
; Name: menu_sound_panel_bits
; Type: Table
; Category: Authored display and input data
; Summary: One visibility bit for each semantic Sound panel row.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: sound_panel_paint.
; Writes: None
; Side effects: None
; Invariants: Bit order is SOURCE, WAVEFORM, OCTAVE, CHANNEL MIX, BACK.
; === End ===
menu_sound_panel_bits
        fcb     1,2,4,8,16

; === Table ===
; Name: menu_sound_clear_rows
; Type: Table
; Category: Authored display and input data
; Summary: Framebuffer starts of the old dynamic rows cleared by the Sound panel.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: sound_panel_paint.
; Writes: None
; Side effects: None
; Invariants: Every start and cleared span is below the borrowed $8000 window.
; === End ===
menu_sound_clear_rows
        fdb     $3E24,$4824,$5224,$5C24,$6624,$6B24,$7A24
menu_sound_clear_end

; === Table ===
; Name: menu_sound_rows
; Type: Table
; Category: Authored display and input data
; Summary: Pointers to the label, backing byte, and value stream for each Sound row.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: sound_panel_paint.
; Writes: None
; Side effects: None
; Invariants: Records are six bytes. BACK includes no value field.
; === End ===
menu_sound_rows
        fdb     menu_source_text,MENU_SOUND_MODE,menu_source_values
        fdb     menu_wave_text,MENU_SOUND_WAVE,menu_wave_values
        fdb     menu_octave_text,MENU_SOUND_OCTAVE,menu_octave_values
        fdb     menu_mix_text,MENU_SOUND_MIX,menu_mix_values
        fdb     menu_back_text,0,0

; === Table ===
; Name: menu_wave_values
; Type: Table
; Category: Authored display and input data
; Summary: Packed TRIANGLE and SQUARE value glyphs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel value painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 terminates each value.
; === End ===
menu_wave_values
        fcb     29,27,18,10,23,16,21,142
        fcb     28,26,30,10,27,142

; === Table ===
; Name: menu_octave_values
; Type: Table
; Category: Authored display and input data
; Summary: Packed NORMAL and +1 OCT value glyphs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel value painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 terminates each value.
; === End ===
menu_octave_values
        fcb     23,24,27,22,10,149
        fcb     45,1,36,24,12,157

; === Table ===
; Name: menu_mix_values
; Type: Table
; Category: Authored display and input data
; Summary: Packed BALANCED, MUSIC and SFX value glyphs.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel value painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 terminates each value.
; === End ===
menu_mix_values
        fcb     11,10,21,10,23,12,14,141
        fcb     22,30,28,18,140
        fcb     28,15,161

; === Table ===
; Name: menu_source_values
; Type: Table
; Category: Authored display and input data
; Summary: Packed display names indexed by provider ID.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel value painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 terminates each provider name.
; === End ===
menu_source_values
        fcb     16,22,140
        fcb     28,29,24,12,20,36,25,11,129
        fcb     28,29,24,12,20,36,13,10,140
        fcb     24,27,12,17,45,9,128
        fcb     24,15,143
        fcb     10,34,36,25,28,144
        fcb     29,10,23,13,34,36,28,28,140

; === Table ===
; Name: menu_source_text
; Type: Table
; Category: Authored display and input data
; Summary: Packed SOUND SOURCE row label.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel text painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 on the final glyph ends the label.
; === End ===
menu_source_text
        fcb     28,24,30,23,13,36,28,24,30,27,12,142

; === Table ===
; Name: menu_wave_text
; Type: Table
; Category: Authored display and input data
; Summary: Packed WAVEFORM row label.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel text painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 on the final glyph ends the label.
; === End ===
menu_wave_text
        fcb     32,10,31,14,15,24,27,150

; === Table ===
; Name: menu_octave_text
; Type: Table
; Category: Authored display and input data
; Summary: Packed OCTAVE row label.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel text painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 on the final glyph ends the label.
; === End ===
menu_octave_text
        fcb     24,12,29,10,31,142

; === Table ===
; Name: menu_mix_text
; Type: Table
; Category: Authored display and input data
; Summary: Packed CHANNEL MIX row label.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel text painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 on the final glyph ends the label.
; === End ===
menu_mix_text
        fcb     12,17,10,23,23,14,21,36,22,18,161

; === Table ===
; Name: menu_back_text
; Type: Table
; Category: Authored display and input data
; Summary: Packed BACK row label.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound panel text painter.
; Writes: None
; Side effects: None
; Invariants: Bit 7 on the final glyph ends the label.
; === End ===
menu_back_text
        fcb     11,10,12,148
sound_panel_end
        ifgt sound_panel_end-SOUND_PANEL_PAINT-$2000
        error "Sound panel exceeds page $1F"
        endc
        end
