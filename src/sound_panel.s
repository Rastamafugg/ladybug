; DOC-002 source-contract mirror contract sound_panel_paint profile=presentation: Paint compact provider-specific Sound rows into prepared BACK below the PAR4 window, using the caller-supplied visibility mask.
; DOC-002 source-contract mirror contract menu_sound_text profile=presentation: Render one packed Sound label or value through the page-24 glyph interface.
; DOC-002 source-contract mirror profile presentation Inputs: Presentation state, interval timer, input edges, current map, and the selected auxiliary profile
; DOC-002 source-contract mirror profile presentation Outputs: Updated presentation state and the dispatcher retain/release status when applicable
; DOC-002 source-contract mirror profile presentation Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile presentation Reads: Presentation direct-page state, cold payloads, authored map streams, and input state
; DOC-002 source-contract mirror profile presentation Writes: Presentation state, mapped BACK pixels, and presentation-owned persistent metadata
; DOC-002 source-contract mirror profile presentation Side effects: May retain the foreground interval or produce a complete presentation surface
; DOC-002 source-contract mirror profile presentation Invariants: Gameplay simulation begins only after release; hidden hydration may prepare initial-stage state and hold it unchanged until release; FRONT publication remains IRQ-owned
        include "audio_layout.inc"
        include "options_layout.inc"
        include "ladybug_options_imports.inc"

MENU_SELECT equ $E0
        org SOUND_PANEL_PAINT
; A = provider's visible-row mask. PAR4 maps the Sound panel, PAR5 the
; shared glyph renderer. Every destination is below the borrowed aperture.
sound_panel_paint
        pshs    a
        ldy     #menu_sound_clear_rows
        ldu     #0
menu_sound_clear_row
        ldx     ,y++
        ldb     #8
menu_sound_clear_scan
        pshs    b
        ldb     #46             ; 23 cells, two words per scanline cell
menu_sound_clear_pixels
        stu     ,x++
        decb
        bne     menu_sound_clear_pixels
        leax    68,x
        puls    b
        decb
        bne     menu_sound_clear_scan
        cmpy    #menu_sound_clear_end
        blo     menu_sound_clear_row

        ldx     #menu_options_fields-60
        ldu     #menu_sound_rows
        ldb     #SOUND_FIRST
menu_sound_draw_row
        pshs    x
        ldx     #menu_sound_panel_bits-SOUND_FIRST
        lda     b,x
        puls    x
        bita    ,s
        beq     menu_sound_draw_next
        lda     #7
        cmpb    MENU_SELECT
        bne     menu_sound_draw_colour
        lda     #10
menu_sound_draw_colour
        sta     $29
        pshs    b,x
        ldy     ,u
        bsr     menu_sound_text
        ldx     1,s
        leax    52,x
        ldy     2,u
        beq     menu_sound_draw_done
        lda     ,y
        ldy     4,u
        tsta
        beq     menu_sound_draw_value
menu_sound_skip_value
        tst     ,y+
        bpl     menu_sound_skip_value
        deca
        bne     menu_sound_skip_value
menu_sound_draw_value
        bsr     menu_sound_text
menu_sound_draw_done
        puls    b,x
        leax    2560,x
menu_sound_draw_next
        leau    6,u
        incb
        cmpb    #SOUND_LAST
        bls     menu_sound_draw_row
        puls    a,pc

; The last glyph of each packed string has bit 7 set.
menu_sound_text
        lda     ,y+
        pshs    a
        anda    #$7F
        jsr     stage_panel_char
        puls    a
        tsta
        bpl     menu_sound_text
        rts

menu_sound_panel_bits
        fcb     1,2,4,8,16
menu_sound_clear_rows
        fdb     $3E24,$4824,$5224,$5C24,$6624,$6B24,$7A24
menu_sound_clear_end
menu_sound_rows
        fdb     menu_source_text,MENU_SOUND_MODE,menu_source_values
        fdb     menu_wave_text,MENU_SOUND_WAVE,menu_wave_values
        fdb     menu_octave_text,MENU_SOUND_OCTAVE,menu_octave_values
        fdb     menu_mix_text,MENU_SOUND_MIX,menu_mix_values
        fdb     menu_back_text,0,0

menu_wave_values
        fcb     29,27,18,10,23,16,21,142
        fcb     28,26,30,10,27,142
menu_octave_values
        fcb     23,24,27,22,10,149
        fcb     45,1,36,24,12,157
menu_mix_values
        fcb     11,10,21,10,23,12,14,141
        fcb     22,30,28,18,140
        fcb     28,15,161

menu_source_values
        fcb     16,22,140
        fcb     28,29,24,12,20,36,25,11,129
        fcb     28,29,24,12,20,36,13,10,140
        fcb     24,27,12,17,45,9,128
        fcb     24,15,143
        fcb     10,34,36,25,28,144
        fcb     29,10,23,13,34,36,28,28,140
menu_source_text
        fcb     28,24,30,23,13,36,28,24,30,27,12,142
menu_wave_text
        fcb     32,10,31,14,15,24,27,150
menu_octave_text
        fcb     24,12,29,10,31,142
menu_mix_text
        fcb     12,17,10,23,23,14,21,36,22,18,161
menu_back_text
        fcb     11,10,12,148
sound_panel_end
        ifgt sound_panel_end-SOUND_PANEL_PAINT-$2000
        error "Sound panel exceeds page $1F"
        endc
        end
