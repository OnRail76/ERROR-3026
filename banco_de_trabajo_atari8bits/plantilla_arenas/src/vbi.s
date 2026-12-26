; ================= interrupciones =================
; DLI de la arena: suelo por franjas (y colores al entrar)
dlig:   pha
        txa
        pha
        ldx dlix
        bne @b
        lda bandc
        sta WSYNC
        sta COLBK
        lda c0
        sta COLPF0
        lda c1
        sta COLPF1
        lda c2
        sta COLPF2
        jmp @f
@b:     lda bandc,x
        sta WSYNC
        sta COLBK
@f:     inc dlix
        pla
        tax
        pla
        rti
; DLI generica: 4 colores por franja
dlit:   pha
        txa
        pha
        tya
        pha
        sta WSYNC
        inc dlix
        ldx dlix
        lda g1,x
        sta dt0
        lda g2,x
        sta dt0+1
        ldy g0,x
        lda gBK,x
        sta WSYNC
        sta COLBK
        sty COLPF0
        lda dt0
        sta COLPF1
        lda dt0+1
        sta COLPF2
        pla
        tay
        pla
        tax
        pla
        rti

vbi:    cld
        inc frame
        lda #0
        sta ATRACT
        sta dlix
        lda $02F1               ; KEYDEL: sin el, el SO ignora la misma tecla dos veces
        beq @kd
        dec $02F1
@kd:
        lda vmode
        beq vsnd
        cmp #2
        beq vgame
        lda dll
        sta DLISTL
        lda dlh
        sta DLISTH
        lda gBK
        sta COLBK
        lda g0
        sta COLPF0
        lda g1
        sta COLPF1
        lda g2
        sta COLPF2
        lda #$2A
        sta COLPF3
vsnd:   jsr sound
        pla
        tay
        pla
        tax
        pla
        rti
vgame:  lda flip
        beq @nf
        lda frame
        sec
        sbc lastf
        cmp #2
        bcc @nf
        cmp #3
        bcc @ok
        inc lagc
        bne @ok
        inc lagc+1
@ok:    lda frame
        sta lastf
        lda flip
        and #$7F
        sta fbuf
        lda #0
        sta flip
@nf:    lda fbuf
        beq @a
        lda #<DLB
        sta DLISTL
        lda #>DLB
        sta DLISTH
        bne @c
@a:     lda #<DLA
        sta DLISTL
        lda #>DLA
        sta DLISTH
@c:     lda #0
        sta COLBK
        sta COLPF2
        lda #$0E
        sta COLPF1
        lda #$2C                ; la Magnum, ambar; ante EDEN (amarillo), azul claro
        ldx arena
        cpx #4
        bne @c3
        lda #$9C
@c3:    sta COLPF3
        lda #$2A                ; barra: ambar recargando, cian lista
        ldx shrec
        bne @b1
        lda #$9C
@b1:    sta COLPF0
        lda paus
        bne @p
        jsr player
        jsr shots
        jsr drawadam
@p:     jsr bar
        jmp vsnd
; --- barra del escudo, de byte en byte
bar:    lda gst
        cmp #4
        lda #0
        bcs @s
        lda shon
        beq @r
        cmp #40
        bcc @s
        lda #40
        bne @s
@r:     lda #MAXR
        sec
        sbc shrec
        lsr a
        lsr a
@s:     sta bard
        ldx barn
@l:     cpx bard
        beq @x
        bcc @up
        dex
        lda #0
        sta BAR,x
        jmp @l
@up:    lda #$55
        sta BAR,x
        inx
        bne @l
@x:     stx barn
        rts

; Z=0 si la baldosa en (A=x, Y=y) es solida; A = baldosa. Solo VBI
vsol:   lsr a
        lsr a
        lsr a
        sta vt+3
        tya
        lsr a
        lsr a
        lsr a
        tay
        lda MAPAL,y
        sta vp
        lda MAPAH,y
        sta vp+1
        ldy vt+3
        lda (vp),y
        rts
; prueba de Adam en (vx,vy): Z=1 libre
adsol:  lda #4
        jsr @f
        bne @hit
        lda #10
        jsr @f
        bne @hit
        lda #16
@f:     clc
        adc vy
        sta vt+2
        tay
        lda vx
        clc
        adc #2
        jsr vsol
        bne @hit
        ldy vt+2
        lda vx
        clc
        adc #7
        jsr vsol
        bne @hit
        rts
@hit:   cmp #T_LETAL
        bcc @h1
        cmp #T_NUC
        bcs @h1
        inc phit
        lda #1
@h1:    rts

player: lda pinv
        beq @i0
        dec pinv
@i0:    lda pst
        beq @alive
        lda #0
        sta shon
        rts
@alive: ; escudo
        lda shon
        beq @rec
        dec shon
        bne @fire
        lda #MAXR
        sta shrec
        bne @fire
@rec:   lda shrec
        beq @fire
        dec shrec
        bne @fire
        lda #S_LISTO
        jsr vsfx
@fire:  lda TRIG0
        tax
        eor #1
        and strig
        stx strig
        beq @mv
        lda gst
        cmp #4
        bcs @mv
        lda shon
        ora shrec
        bne @mv
        lda #40
        sta shon
        lda #S_ESCUDO
        jsr vsfx
@mv:    lda gst
        cmp #4
        bcs @still
        lda PORTA
        and #$0F
        tax
        lda JDIR,x
        bmi @still
        sta pdir
        inc walk
        tax
        ; X
        lda pxf
        clc
        adc AVXL,x
        sta vt
        lda px
        adc AVXH,x
        sta vx
        lda py
        sta vy
        lda vx
        cmp px
        beq @xk
        jsr adsol
        bne @ys
        lda vx
        sta px
@xk:    lda vt
        sta pxf
@ys:    ldx pdir
        lda pyf
        clc
        adc AVYL,x
        sta vt
        lda py
        adc AVYH,x
        sta vy
        lda px
        sta vx
        lda vy
        cmp py
        beq @yk
        jsr adsol
        bne @cin
        lda vy
        sta py
@yk:    lda vt
        sta pyf
        jmp @cin
@still: lda #0
        sta walk
@cin:   ; cintas de la arena 4
        lda arena
        cmp #3
        bne @sh
        lda frame
        lsr a
        bcc @sh
        lda py
        clc
        adc #14
        and #$F0
        ldx px
        cmp #64
        beq @cr
        cmp #128
        bne @sh
        dex
        jmp @cc
@cr:    inx
@cc:    stx vx
        lda py
        sta vy
        jsr adsol
        bne @sh
        lda vx
        sta px
@sh:    dec firet
        beq @tir
        bmi @tir
        rts
@tir:   lda gst
        cmp #4
        bcs @no
        ldx #NS-1
@l:     lda sact,x
        beq @new
        dex
        bpl @l
@no:    lda #1
        sta firet
        rts
@new:   lda #9
        sta firet
        ldy pdir
        tya
        sta sd,x
        lda px
        clc
        adc SOX,y
        sta sx,x
        lda py
        clc
        adc SOY,y
        sta sy,x
        lda #1
        sta sact,x
        lda #S_TIRO
        jmp vsfx

NMSK:   .byte $FC,$F3,$CF,$3F
OMSK:   .byte $03,$0C,$30,$C0
shots:  ldx #NS-1
@l:     lda sdr,x
        beq @ne
        ldy soy,x
        .repeat 6,i
        lda MISB+YOF+i,y
        and NMSK,x
        sta MISB+YOF+i,y
        .endrepeat
        lda #0
        sta sdr,x
@ne:    lda sact,x
        bne @go
        jmp @n
@go:    ldy sd,x
        lda sx,x
        clc
        adc SVX,y
        sta sx,x
        lda sy,x
        clc
        adc SVY,y
        sta sy,x
        clc
        adc #3
        tay
        lda sx,x
        clc
        adc #1
        jsr vsol
        beq @dr
        cmp #T_NUC
        bcc @k
        inc corehit
@k:     lda #0
        sta sact,x
        jmp @n
@dr:    ldy sd,x
        lda SPI,y
        ldy sact,x              ; primer cuadro: fogonazo en la boca del canon
        dey
        bne @tr
        inc sact,x
        lda #48
@tr:    tay
        lda OMSK,x
        sta vt
        .repeat 6,i
        lda SPAT+i,y
        and vt
        sta vp2
        sty vp2+1
        ldy sy,x
        lda MISB+YOF+i,y
        ora vp2
        sta MISB+YOF+i,y
        ldy vp2+1
        .endrepeat
        lda sy,x
        sta soy,x
        lda #1
        sta sdr,x
        lda sx,x
        clc
        adc #XOF
        sta HPOSM0,x
@n:     dex
        bmi @sz
        jmp @l
@sz:    lda #0
        sta vt
        ldx #NS-1
@s:     ldy sd,x
        lda SANC,y
        and OMSK,x
        ora vt
        sta vt
        dex
        bpl @s
        lda vt
        sta SIZEM
        rts

FRM:    .byte 1,0,2,0
drawadam:
        ; colores
        ldx #$0E
        ldy #$44
        lda pst
        cmp #1
        bne @c
        lda frame
        asl a
        asl a
        and #$F0
        ora #$0A
        tax
        tay
@c:     stx COLPM0
        sty COLPM1
        lda #$9C
        sta COLPM2
        sta COLPM3
        ; borra
        ldx opy
        ldy #16
        lda #0
@e:     sta P0B+YOF,x
        sta P1B+YOF,x
        inx
        dey
        bpl @e
        lda pst
        cmp #2
        beq @hide
        lda pinv
        beq @vis
        lda frame
        and #4
        bne @vis
@hide:  lda #0
        sta HPOSP0
        sta HPOSP1
        jmp @esc
@vis:   lda walk
        lsr a
        lsr a
        and #3
        tax
        lda walk
        beq @q
        lda FRM,x
@q:     sta vt
        lda pdir
        asl a
        adc pdir
        adc vt
        tax
        lda ADWL,x
        sta vp
        lda ADWH,x
        sta vp+1
        lda ADRL,x
        sta vp2
        lda ADRH,x
        sta vp2+1
        ldx py
        stx opy
        ldy #0
@p:     lda (vp),y
        sta P0B+YOF,x
        lda (vp2),y
        sta P1B+YOF,x
        inx
        iny
        cpy #17
        bne @p
        ldx pdir
        lda ADOF,x
        clc
        adc px
        adc #XOF
        sta HPOSP0
        sta HPOSP1
@esc:   ; anillo del escudo
        lda osh
        beq @e1
        ldx osh
        ldy #24
        lda #0
@e2:    sta P2B,x
        sta P3B,x
        inx
        dey
        bpl @e2
        lda #0
        sta osh
@e1:    lda shon
        beq @off
        cmp #10                 ; se apaga parpadeando
        bcs @on
        and #2
        beq @off
@on:    lda frame
        lsr a
        and #3
        tay
        lda ESCI,y
        tay
        lda py
        clc
        adc #YOF-4
        sta osh
        tax
        lda #24
        sta vt
@e3:    lda ESC0,y
        sta P2B,x
        lda ESC1,y
        sta P3B,x
        inx
        iny
        dec vt
        bpl @e3
        lda px
        clc
        adc #XOF-3
        sta HPOSP2
        adc #8
        sta HPOSP3
        rts
@off:   lda #0
        sta HPOSP2
        sta HPOSP3
        rts

; ================= sonido =================
; desde el programa principal: a la cola (la VBI es la unica que toca los canales)
sfx:    stx sfxx
        ldx sfqh
        sta sfxq,x
        inx
        cpx #8
        bcc @k
        ldx #0
@k:     stx sfqh
        ldx sfxx
        rts
sfxx:   .byte 0
sfqh:   .byte 0
sfqt:   .byte 0
sfxq:   .res 8,0
; A = efecto. Conserva X e Y (solo VBI)
vsfx:   sta sfxa
        txa
        pha
        tya
        pha
        ldx sfxa
        php
        sei
        lda FXSL,x
        sta sfxp
        lda FXSH,x
        sta sfxp+1
        ldy #0
        jsr rdsfx
        tax                     ; canal
        iny
        jsr rdsfx
        cmp fpri,x
        bcc @no
        sta fpri,x
        lda sfxp
        clc
        adc #2
        sta fpL,x
        lda sfxp+1
        adc #0
        sta fpH,x
@no:    plp
        pla
        tay
        pla
        tax
        rts
rdsfx:
sfxp = *+1
        lda $FFFF,y
        rts
sfxa:   .byte 0

sound:  jsr music
        ldx sfqt
@q:     cpx sfqh
        beq @q2
        lda sfxq,x
        jsr vsfx
        inx
        cpx #8
        bcc @q
        ldx #0
        beq @q
@q2:    stx sfqt
        ldx #3
@l:     lda fpri,x
        beq @n
        lda fpL,x
        sta sptr
        lda fpH,x
        sta sptr+1
        txa
        asl a
        sta vt
        ldy #1
        lda (sptr),y
        beq @end
        pha
        dey
        lda (sptr),y
        ldy vt
        sta AUDF1,y
        pla
        sta AUDC1,y
        lda fpL,x
        clc
        adc #2
        sta fpL,x
        bcc @n
        inc fpH,x
        bne @n
@end:   sta fpri,x
        ldy vt
        sta AUDC1,y
@n:     dex
        bpl @l
        rts

; A = tema
musplay:
        php
        sei
        ldx #0
        stx mv_on
        sta msong
        asl a
        asl a
        tay
@l:     lda MVSL,y
        sta mpL,x
        sta msL,x
        lda MVSH,y
        sta mpH,x
        sta msH,x
        lda #1
        sta mdur,x
        lda #15
        sta menv,x
        lda #0
        sta mnot,x
        iny
        inx
        cpx #4
        bne @l
        lda #1
        sta mtk
        sta mv_on
        plp
        rts
musstop:
        lda #0
        sta mv_on
        ldx #7
@l:     sta AUDF1,x
        dex
        bpl @l
        rts
music:  lda mv_on
        bne @go
        rts
@go:    dec mtk
        beq *+5
        jmp @env
        ldy msong
        lda MTEM,y
        sta mtk
        ldx #3
@v:     lda mdur,x
        bne *+5                 ; voz terminada
        jmp @nv
        dec mdur,x
        beq *+5
        jmp @nv
        lda mpL,x
        sta mptr
        lda mpH,x
        sta mptr+1
@rd:    ldy #0
        lda (mptr),y
        beq @loop
        cmp #$FF
        beq @stop
        cmp #$F0
        bcc @note
        cmp #$F8
        beq @mar
        cmp #$F9
        beq @rep
        and #$0F
        sta mins,x
        inc mptr
        bne @rd
        inc mptr+1
        bne @rd
@mar:   inc mptr                ; [ marca
        bne @m1
        inc mptr+1
@m1:    lda mptr
        sta mrL,x
        lda mptr+1
        sta mrH,x
        lda #1
        sta mrf,x
        bne @rd
@rep:   inc mptr                ; ] repite una vez
        bne @m2
        inc mptr+1
@m2:    lda mrf,x
        beq @rd
        lda #0
        sta mrf,x
        lda mrL,x
        sta mptr
        lda mrH,x
        sta mptr+1
        jmp @rd
@loop:  lda msL,x
        sta mptr
        lda msH,x
        sta mptr+1
        jmp @rd
@stop:  lda #0
        sta mdur,x
        sta mnot,x
        beq @nv
@note:  iny
        cmp #$60
        bne @n1
        lda (mptr),y
        sta mdur,x
        lda #0
        sta mnot,x
        beq @adv
@n1:    sta mdur,x
        lda (mptr),y
        sta mnot,x
        lda #0
        sta menv,x
@adv:   lda mptr
        clc
        adc #2
        sta mpL,x
        lda mptr+1
        adc #0
        sta mpH,x
@nv:    dex
        bmi *+5
        jmp @v
@env:   ldx #3
@e:     txa
        asl a
        sta vt
        lda mnot,x
        beq @sil
        ldy vt
        sta AUDF1,y
        lda mins,x
        asl a
        asl a
        asl a
        asl a
        ora menv,x
        tay
        lda MIEN,y
        ldy mins,x
        ora MICT,y
        ldy vt
        sta AUDC1,y
        lda menv,x
        cmp #15
        bcs @ne
        inc menv,x
        cmp #5
        bcc @ne
        lda frame               ; caida mas lenta en la cola
        and #1
        beq @ne
        dec menv,x
@ne:    dex
        bpl @e
        rts
@sil:   ldy vt
        sta AUDC1,y
        dex
        bpl @e
        rts
