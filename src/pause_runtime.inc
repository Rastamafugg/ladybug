; FEAT-026 private surface-C controller. PAR4=$27 throughout this call.
        include "audio_layout.inc"
KB_ROWS equ $028E
KB_BIND equ $0287
KB_DOWN equ $0296
KB_PREV equ $0297
KB_MENU_PREV equ $028C
KB_WORK equ $029A
PAR_EXEC equ $FFA0

; Every phase consumes the physical BREAK history, including excluded phases.
; Return A=1 only for QUIT; tp_call preserves the caller's mapping and CC.
pause_check
        lda     KB_WORK
        anda    #$20
        ldb     PAUSE_BREAK
        sta     PAUSE_BREAK
        tsta
        beq     pause_no_open
        tstb
        bne     pause_no_open
        lda     $A4             ; cold presentation has not established a phase
        cmpa    #$A5
        bne     pause_no_open
        lda     PRES_MODE
        ora     INITIAL_ENTRY_STATE
        ora     DEATH_STATE
        ora     STAGE_PENDING
        ora     PRES_INTERMISSION
        ora     TURN_STATE
        bne     pause_no_open
        lbra    pause_run
pause_no_open
        clra
        rts

pause_run
        andcc   #$EF
pause_wait_commit
        tst     FB_RENDER_PENDING
        beq     pause_freeze
        sync
        bra     pause_wait_commit
pause_freeze
        orcc    #$10
        inc     PAUSE_FLAG
        clr     PAUSE_DISPLAY
        clr     SKULL_DROP_PENDING
        clr     pause_selection
        lda     PAR_EXEC+1
        ldb     PAR_EXEC+2
        pshs    d
        lda     PAR_EXEC+3
        ldb     PAR_EXEC+5
        pshs    d
        lbsr    pause_audio_suspend
        lbsr    pause_copy_front
        lbsr    pause_paint
        lda     #$20
        sta     pause_previous
        lda     #$A0
        lbsr    pause_publish
pause_loop
        sync
        lbsr    pause_scan
        lda     pause_previous
        coma
        anda    KB_WORK
        ldb     KB_WORK
        stb     pause_previous
        bita    #$20
        bne     pause_resume
        bita    #$10
        bne     pause_activate
        bita    #3
        beq     pause_loop
        lda     pause_selection
        eora    #1
        sta     pause_selection
        lda     #1
        lbsr    pause_publish
        bra     pause_loop
pause_activate
        tst     pause_selection
        beq     pause_resume
        lbsr    pause_audio_abort
        clr     PRES_INTERMISSION
        clr     STAGE_PENDING
        clr     TURN_STATE
        clr     SKULL_DROP_PENDING
        clr     SKULL_SAFE_SLOT
        clr     MENU_EVENT
        clr     MENU_REPEAT_DIR
        lda     #1
        bra     pause_close
pause_resume
        clra
pause_close
        pshs    a
        lda     #$C0
        tst     FB_FRONT_ID
        beq     pause_original_ready
        lda     #$B0
pause_original_ready
        lbsr    pause_publish
        tst     ,s
        bne     pause_close_prime
        lbsr    pause_audio_resume
pause_close_prime
        lbsr    pause_prime
        orcc    #$10
        clr     PAUSE_FLAG
        puls    a
        sta     pause_result
        puls    d
        stb     PAR_EXEC+5
        sta     PAR_EXEC+3
        puls    d
        stb     PAR_EXEC+2
        sta     PAR_EXEC+1
        ; Selection is one for QUIT, zero for RESUME/Escape.
        lda     pause_result
        rts

; A is a scanout high byte or 1 (selection repaint). IRQ clears the request.
pause_publish
        sta     PAUSE_DISPLAY
        andcc   #$EF
pause_publish_wait
        sync
        tst     PAUSE_DISPLAY
        bne     pause_publish_wait
        rts

; Dedicated VBLANK path: no framebuffer publication or gameplay clock call.
pause_irq
        lda     $FF92
        bita    #8
        beq     pause_irq_done
        lda     PAUSE_DISPLAY
        beq     pause_irq_done
        cmpa    #1
        beq     pause_irq_repaint
pause_irq_scanout
        sta     $FF9D
        clr     $FF9E
        bra     pause_irq_ack
pause_irq_repaint
        lbsr    pause_paint_options
pause_irq_ack
        clr     PAUSE_DISPLAY
pause_irq_done
        rts

; Copy exactly 30,720 visible bytes. Neither A/B owner nor ledger is written.
pause_copy_front
        lda     #$30
        tst     FB_FRONT_ID
        beq     pause_copy_source
        lda     #$2C
pause_copy_source
        sta     PAR_EXEC+1
        lda     #$28
        sta     PAR_EXEC+5
pause_copy_page
        ldx     #$2000
        ldy     #$A000
        ldu     #$4000
        lda     PAR_EXEC+5
        cmpa    #$2B
        bne     pause_copy_word
        ldu     #$3800
pause_copy_word
        pshs    u
pause_copy_loop
        ldd     ,x++
        std     ,y++
        cmpx    ,s
        blo     pause_copy_loop
        leas    2,s
        inc     PAR_EXEC+1
        inc     PAR_EXEC+5
        lda     PAR_EXEC+5
        cmpa    #$2C
        blo     pause_copy_page
        rts

; Map only the two C pages intersecting the menu; restore all shared scratch.
pause_paint
        ldd     PAR_EXEC+2
        pshs    d
        ldd     #$292A
        std     PAR_EXEC+2
        ldu     #pause_border_cells
        ldx     #$4D3C
        lda     #7
        pshs    a
pause_paint_tile_row
        lda     #10
        pshs    a
pause_paint_tile
        lda     ,u+
        pshs    x,u
        cmpa    #$FF
        beq     pause_paint_blank
        ldb     #8
        mul
        ldy     #pause_border_masks
        leay    d,y
        bra     pause_paint_mask
pause_paint_blank
        ldy     #pause_blank
pause_paint_mask
        lda     #8
        pshs    a
pause_paint_raster
        lda     ,y+
        ldb     #4
        pshs    b
pause_paint_pair
        clrb
        lsla
        bcc     pause_paint_low
        orb     #$50
pause_paint_low
        lsla
        bcc     pause_paint_store
        orb     #5
pause_paint_store
        stb     ,x+
        dec     ,s
        bne     pause_paint_pair
        leas    1,s
        leax    156,x
        dec     ,s
        bne     pause_paint_raster
        leas    1,s
        puls    x,u
        leax    4,x
        dec     ,s
        bne     pause_paint_tile
        leas    1,s
        leax    1240,x
        dec     ,s
        bne     pause_paint_tile_row
        leas    1,s
        puls    d
        std     PAR_EXEC+2
        lda     #1
        ldx     #$5244           ; row 10 col 17
        ldu     #pause_text_paused
        lbsr    pause_text
        lbra    pause_paint_options

pause_paint_options
        lda     #10
        tst     pause_selection
        beq     pause_resume_pen
        lda     #7
pause_resume_pen
        ldx     #$5C44           ; row 12 col 17
        ldu     #pause_text_resume
        lbsr    pause_text
        lda     #7
        tst     pause_selection
        beq     pause_quit_pen
        lda     #10
pause_quit_pen
        ldx     #$6644           ; row 14 col 17
        ldu     #pause_text_quit
        lbra    pause_text

; Shared resident glyph renderer, with HUD scratch and C mappings restored.
pause_text
        ldb     HUD_COLOR
        pshs    b
        ldb     HUD_BYTE
        pshs    b
        sta     HUD_COLOR
        ldd     PAR_EXEC+2
        pshs    d
        ldd     #$292A
        std     PAR_EXEC+2
pause_text_next
        lda     ,u+
        bmi     pause_text_done
        pshs    x,u
        jsr     PRES_MAIN_SHARED_MASK
        puls    x,u
        leax    4,x
        bra     pause_text_next
pause_text_done
        puls    d
        std     PAR_EXEC+2
        puls    b
        stb     HUD_BYTE
        puls    b
        stb     HUD_COLOR
        rts

; Physical scan only. Do not admit ACTION edges through key_scan.
pause_scan
        ldx     #KB_ROWS
        lda     #$FE
pause_scan_column
        sta     $FF02
        pshs    a
        lda     $FF00
        coma
        anda    #$7F
        sta     ,x+
        puls    a
        lsla
        ora     #1
        cmpx    #KB_ROWS+8
        blo     pause_scan_column
        lda     #$FF
        sta     $FF02
        clr     KB_WORK
        ldx     #pause_switches
        ldu     #pause_key_bits
        ldb     #4
pause_scan_menu
        lda     ,x+
        lbsr    pause_key_down
        beq     pause_scan_next
        lda     KB_WORK
        ora     ,u
        sta     KB_WORK
pause_scan_next
        leau    1,u
        decb
        bne     pause_scan_menu
        rts

pause_key_down
        pshs    b,x
        tfr     a,b
        anda    #7
        ldx     #pause_bits
        lda     a,x
        pshs    a
        lsrb
        lsrb
        lsrb
        ldx     #KB_ROWS
        lda     b,x
        anda    ,s+
        puls    b,x,pc

pause_prime
        lbsr    pause_scan
        lda     KB_WORK
        sta     KB_MENU_PREV
        anda    #$20
        sta     PAUSE_BREAK
        clr     KB_DOWN
        ldx     #KB_BIND
        ldu     #pause_bits
        ldb     #5
pause_prime_binding
        lda     ,x+
        lbsr    pause_key_down
        beq     pause_prime_next
        lda     KB_DOWN
        ora     ,u
        sta     KB_DOWN
pause_prime_next
        leau    1,u
        decb
        bne     pause_prime_binding
        lda     KB_DOWN
        sta     KB_PREV
        rts

; Save oscillator bytes before mute and restore under FIRQ exclusion.
; Non-sampled backends safely preserve the same six reserved RAM bytes.
pause_audio_suspend
        pshs    cc
        orcc    #$50
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR_EXEC+5
        ldx     #$FEC0
        ldy     #pause_oscillator
        lbsr    pause_audio_copy
        jsr     AUDIO_MUTE_BANKED
        puls    cc,pc
pause_audio_resume
        pshs    cc
        orcc    #$50
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR_EXEC+5
        ; Backend IDs are stored in the installed bank, not a cartridge flag.
        tst     DISK_BUILD_FLAG
        beq     pause_audio_mix
        lda     MENU_SOUND_MODE
        cmpa    #1
        beq     pause_audio_sampled
        cmpa    #2
        beq     pause_audio_sampled
        cmpa    #3
        bne     pause_audio_mix
pause_audio_sampled
        jsr     $A2B7
        orcc    #$50
        ldx     #pause_oscillator
        ldy     #$FEC0
        lbsr    pause_audio_copy
pause_audio_mix
        jsr     $A3C8
        puls    cc,pc
pause_audio_abort
        pshs    cc
        orcc    #$50
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR_EXEC+5
        jsr     AUDIO_INIT_BANKED
        ; The semantic initializer deliberately returns PAR5 to gameplay $34.
        orcc    #$50
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR_EXEC+5
        jsr     AUDIO_MUTE_BANKED
        puls    cc,pc
pause_audio_copy
        ldb     #6
pause_audio_copy_byte
        lda     ,x+
        sta     ,y+
        decb
        bne     pause_audio_copy_byte
        rts

pause_selection fcb 0
pause_previous fcb 0
pause_result fcb 0
pause_oscillator rmb 6
pause_switches fcb 27,35,6,22
pause_key_bits fcb 1,2,16,32
pause_bits fcb 1,2,4,8,16,32,64,128
pause_blank zmb 8
        include "ladybug_pause.inc"

pause_menu_repeat
        tst     KB_STATE
        bne     pause_menu_repeat_reset
        lda     PRES_SCREEN
        beq     pause_menu_repeat_screen ; Attract map ID is zero.
        cmpa    #PRESENTATION_MAP_OPTIONS
        beq     pause_menu_repeat_screen
        cmpa    #PRESENTATION_MAP_KEYBIND_OPTIONS
        bne     pause_menu_repeat_reset
pause_menu_repeat_screen
        lda     MENU_HELD
        anda    #$0F
        beq     pause_menu_repeat_reset
        ; A single set bit satisfies A & (A - 1) == 0.
        pshs    a
        deca
        bita    ,s
        puls    a
        bne     pause_menu_repeat_reset
        ldx     #MENU_REPEAT_DIR
        cmpa    ,x
        bne     pause_menu_repeat_arm
        dec     1,x
        bne     pause_menu_repeat_done
        ora     MENU_EVENT
        sta     MENU_EVENT
        ldu     #pause_menu_repeat_delays
        lda     2,x
        lda     a,u
        sta     1,x
        cmpa    #3
        beq     pause_menu_repeat_done
        inc     2,x
pause_menu_repeat_done
        rts
pause_menu_repeat_arm
        sta     ,x
        lda     #26
        sta     1,x
        clr     2,x
        rts
pause_menu_repeat_reset
        clr     MENU_REPEAT_DIR
        rts
pause_menu_repeat_delays
        fcb     18,13,9,6,4,3
