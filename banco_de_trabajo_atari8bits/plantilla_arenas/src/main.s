; =====================================================================
;  ERROR 3026 - Atari XL/XE 64 KB - 2026 Tony C. Ware
; =====================================================================
        .include "hw.inc"
        .include "vars.s"
        .segment "CODE"
start:  sei
        cld
        ldx #$FF
        txs
        lda #0
        sta NMIEN
        sta DMACTL
        sta SDMCTL
        lda PORTB
        ora #$02
        sta PORTB
        lda TRIG3X
        sta $03FA
        ; lo oculto pasa a la RAM bajo el sistema
        jsr romoff
        lda #<$8010
        sta ptr
        lda #>$8010
        sta ptr+1
        lda #<$D800
        sta ptr2
        lda #>$D800
        sta ptr2+1
        ldx #$20
        ldy #0
@c:     lda (ptr),y
        sta (ptr2),y
        iny
        bne @c
        inc ptr+1
        inc ptr2+1
        dex
        bne @c
        ; variables a cero
        lda #0
        ldx #$80
@z:     sta 0,x
        inx
        bne @z
@z2:    sta $0480,x
        sta $0580,x
        sta $0600,x
        inx
        bne @z2
        lda #<__BSS_RUN__
        sta ptr
        lda #>__BSS_RUN__
        sta ptr+1
        ldx #>(__BSS_SIZE__+255)
        ldy #0
        tya
@z3:    sta (ptr),y
        iny
        bne @z3
        inc ptr+1
        dex
        bne @z3
        jsr expand              ; con la ROM aun apagada: el origen esta debajo
        lda PORTB
        ora #1
        sta PORTB
        lda #3
        sta SKCTL
        lda #0
        sta AUDCTL
        jsr musstop
        lda #$00                ; record inicial: 003026
        sta hisc
        lda #$30
        sta hisc+1
        lda #$26
        sta hisc+2
        lda #1
        sta dif
        lda #<vbi
        sta $0222
        lda #>vbi
        sta $0223
        lda #$C0
        sta NMIEN
        cli
; ---------------------------------------------------------------------
title:  jsr titscr
        lda #0
        sta page
tloop:  jsr titrun              ; C=1: a jugar, C=0: nadie toca nada
        bcs @play
        lda #5
        jsr card
        bcs title
        lda #6
        jsr card
        bcs title
        jsr catalog
        jmp title
@play:  jsr newgame
        jmp title

romoff: sei
        lda #0
        sta NMIEN
        lda PORTB
        and #$FE
        sta PORTB
        rts
romon:  lda PORTB
        ora #$01
        sta PORTB
        lda #$C0
        sta NMIEN
        cli
        rts
TRIG3X = $D013

; espera un cuadro
vsync:  lda frame
@w:     cmp frame
        beq @w
        rts
waitn:  jsr vsync               ; X cuadros
        dex
        bne waitn
        rts
scroff: jsr vsync
        lda #0
        sta vmode
        sta DMACTL
        ldx #11
@h:     sta HPOSP0,x
        dex
        bpl @h
        ldx #0
@p:     sta MISB,x
        sta P0B,x
        sta P1B,x
        sta P2B,x
        sta P3B,x
        inx
        bne @p
        sta GRACTL
        sta COLBK
        sta corehit
        sta osh
        ldx #NS-1
@s:     sta sact,x
        sta sdr,x
        dex
        bpl @s
        rts
; C=1 en el flanco de FIRE
fire:   lda TRIG0
        tax
        eor #1
        and strig
        stx strig
        lsr a
        rts

; --------------------------------------------------------------- listas
; escribe A en la DL (ptr2)
dlw:    ldy #0
        sta (ptr2),y
        inc ptr2
        bne @r
        inc ptr2+1
@r:     rts
dl24:   lda #<DLA
        sta ptr2
        sta dll
        lda #>DLA
        sta ptr2+1
        sta dlh
dl24b:  lda #$70
        jsr dlw
        jsr dlw
        jmp dlw
dljvb:  lda #$41
        jsr dlw
        lda t2
        jsr dlw
        lda t3
        jmp dlw
; DL de juego en (t2,t3) para el bufer bb
dlgame: lda t2
        sta ptr2
        lda t3
        sta ptr2+1
        jsr dl24b
        lda #$42
        jsr dlw
        lda #<HUD
        jsr dlw
        lda #>HUD
        jsr dlw
        lda #$10
        jsr dlw
        ldx #4
@b:     lda #$4E
        jsr dlw
        lda #<BAR
        jsr dlw
        lda #>BAR
        jsr dlw
        dex
        bne @b
        lda #0
        jsr dlw
        lda #$C2                ; mensaje + DLI
        jsr dlw
        lda #<(HUD+40)
        jsr dlw
        lda #>(HUD+40)
        jsr dlw
        lda #0
        jsr dlw
        ldx #0
@r:     lda #$0E
        cpx #0
        beq @lms
        cpx #102
        bne @nl
@lms:   ora #$40
@nl:    sta t0
        txa
        and #15
        cmp #15
        beq @di
        cpx #167
        bne @nd
@di:    lda t0
        ora #$80
        sta t0
@nd:    lda t0
        jsr dlw
        lda t0
        and #$40
        beq @nx
        lda ROWL,x
        jsr dlw
        lda ROWH,x
        clc
        adc bb
        jsr dlw
@nx:    inx
        cpx #168
        bne @r
        jmp dljvb
gamedl: lda #0
        sta bb
        lda #<DLA
        sta t2
        lda #>DLA
        sta t3
        jsr dlgame
        lda #$20
        sta bb
        lda #<DLB
        sta t2
        lda #>DLB
        sta t3
        jmp dlgame
; enciende la pantalla de juego
gameon: jsr gamedl
        lda #<dlig
        sta VDSLST
        lda #>dlig
        sta VDSLST+1
        lda #>FONT
        sta CHBASE
        lda #2
        sta CHACTL
        lda #$B8
        sta PMBASE
        lda #$31
        sta PRIOR
        lda #0
        sta fbuf
        sta flip
        sta SIZEP0
        sta SIZEP1
        sta SIZEP2
        sta SIZEP3
        jsr vsync
        lda frame
        sta lastf
        lda #2
        sta vmode
        jsr vsync
        lda #3
        sta GRACTL
        lda #$3E
        sta DMACTL
        rts
; pantalla con DLI generica (DL en DLA)
genon:  lda #<dlit
        sta VDSLST
        lda #>dlit
        sta VDSLST+1
        lda #>FONT
        sta CHBASE
        lda #2
        sta CHACTL
        lda #0
        sta PRIOR
        jsr vsync
        lda #1
        sta vmode
        jsr vsync
        lda #$22
        sta DMACTL
        rts

; ================= titulo =================
titscr: jsr scroff
        jsr dl24
        lda ptr2                ; una linea en blanco menos: caben los rotulos
        bne @q
        dec ptr2+1
@q:     dec ptr2
        ldx #0
@r:     lda #$0E
        cpx #0
        beq @l
        cpx #102
        bne @nl
@l:     lda #$4E
@nl:    sta t0
        txa
        and #3
        cmp #2
        bne @nd
        lda t0
        ora #$80
        sta t0
@nd:    lda t0
        jsr dlw
        lda t0
        and #$40
        beq @nx
        lda ROWL,x
        jsr dlw
        lda ROWH,x
        jsr dlw
@nx:    inx
        cpx #152
        bne @r
        ldx #0                  ; rotulos: frase (con DLI), FIRE, dificultad, autor
@tr:    lda @tl,x
        jsr dlw
        inx
        cpx #10
        bne @tr
        lda #<DLA
        sta t2
        lda #>DLA
        sta t3
        jsr dljvb
        ; imagen, cara de verdad y frases, desde debajo de la ROM
        jsr romoff
        lda #<TITZ
        ldx #>TITZ
        jsr @src
        lda #<SCR0
        ldx #>SCR0
        jsr unrle
        lda #<CARZ
        ldx #>CARZ
        jsr @src
        lda #<CARA1
        ldx #>CARA1
        jsr unrle
        lda #<FRAZ
        ldx #>FRAZ
        jsr @src
        lda #<FRAS
        sta ptr2
        lda #>FRAS
        sta ptr2+1
        ldx #3
        ldy #0
@cf:    lda (ptr),y
        sta (ptr2),y
        iny
        bne @cf
        inc ptr+1
        inc ptr2+1
        dex
        bne @cf
        ldx #39
@t:     lda TIP0,x
        sta gBK,x
        lda TIP1,x
        sta g0,x
        lda TIP2,x
        sta g1,x
        lda TIP3,x
        sta g2,x
        dex
        bpl @t
        ldx #159
@tx:    lda TITT,x
        sta TBUF,x
        dex
        cpx #$FF
        bne @tx
        jsr romon
        ldx #18
@gm:    lda g0+15,x
        sta GAMA,x
        dex
        bpl @gm
        ldx #0                  ; copia de la cara amable
@cb:    stx t4
        txa
        clc
        adc #FILA
        tay
        lda ROWL,y
        clc
        adc #11
        sta ptr
        lda ROWH,y
        adc #0
        sta ptr+1
        lda #0
        sta fsel
        jsr carap               ; ptr3 = fila t4 de la cara
        ldy #17
@cc:    lda (ptr),y
        sta (ptr3),y
        dey
        bpl @cc
        inx
        cpx #76
        bne @cb
        jsr difshow
        lda #<(TBUF+TREC)
        sta ptr2
        lda #>(TBUF+TREC)
        sta ptr2+1
        ldx #3
        jsr dig6
        lda #0
        sta sst
        sta stm
        sta ojo
        lda #$FF
        sta gly
        jsr frase
        lda #0
        sta cheat
        sta chst
        sta idle
        lda mv_on
        beq @mu
        lda msong
        cmp #M_TITULO
        beq @on
@mu:    lda #M_TITULO
        jsr musplay
@on:    lda #1
        sta strig
        jmp genon
@src:   sta ptr
        stx ptr+1
        rts
@tl:    .byte $20,$C2,<TBUF,>TBUF,$30,$02,$10,$02,$10,$02
; descomprime (ptr) en A/X
unrle:  sta ptr2
        stx ptr2+1
@d:     jsr @gb
        beq @fin
        bmi @rep
        tax
@lit:   jsr @gb
        jsr @pb
        dex
        bne @lit
        beq @d
@rep:   sec
        sbc #125
        tax
        jsr @gb
@rp:    jsr @pb
        dex
        bne @rp
        beq @d
@gb:    ldy #0
        lda (ptr),y
        inc ptr
        bne @g1
        inc ptr+1
@g1:    cmp #0
@fin:   rts
@pb:    ldy #0
        sta (ptr2),y
        inc ptr2
        bne @p1
        inc ptr2+1
@p1:    rts
        .include "smiley.s"
difshow:
        ldx dif
        lda @o,x
        tay
        ldx #0
@l:     lda DF0,y
        sta TBUF+TDIF,x
        iny
        inx
        cpx #13
        bne @l
        rts
@o:     .byte 0,13,26
titrun: lda #0
        sta idle
        sta t5
@l:     jsr vsync
        jsr smi
        lda frame
        and #63
        bne @n
        inc idle
        lda idle
        cmp #26
        bcc @n
        clc
        rts
@n:     lda frame               ; PULSE FIRE late
        lsr a
        lsr a
        and #15
        cmp #8
        bcc @p
        eor #15
@p:     ora #$08
        sta g1+39
        lda PORTA
        and #$0F
        cmp ojoy
        beq @fi
        sta ojoy
        cmp #15
        beq @fi
        ldx #0
        stx idle
        cmp #13                 ; abajo
        beq @dn
        ldx #0
        stx chst
        cmp #11
        beq @iz
        cmp #7
        bne @fi
        ldx dif
        inx
        cpx #3
        bcc @sd
        ldx #0
        beq @sd
@iz:    ldx dif
        dex
        bpl @sd
        ldx #2
@sd:    stx dif
        jsr difshow
        lda #S_TECLA
        jsr sfx
        jmp @fi
@dn:    inc chst
@fi:    jsr fire
        bcs @go
        jmp @l
@go:    lda chst
        cmp #2
        bne @ng
        lda #1
        sta cheat
        lda #S_VIDA
        jsr sfx
@ng:    sec
        rts

; X = 0 puntos, 3 record -> 6 cifras en (ptr2)
dig6:   ldy #0
@l:     lda score,x
        lsr a
        lsr a
        lsr a
        lsr a
        clc
        adc #C_0
        sta (ptr2),y
        iny
        lda score,x
        and #$0F
        clc
        adc #C_0
        sta (ptr2),y
        iny
        inx
        cpy #6
        bne @l
        rts

; ================= fichas =================
; A = ficha. C=1 si se pulso FIRE
card:   sta page
        jsr scroff
        jsr clrscr
        lda page
        cmp #8                  ; en los creditos, EDEN ya no esta: Michi
        bne @cara
        lda #0
        sta bb
        lda #75
        sta dx
        lda #26
        sta dy
        lda #I_MID0
        sta dimg
        jsr spr
        jmp @lis
@cara:  ldx #4                  ; el monitor de EDEN
        jsr unmap
        lda page
        cmp #7                  ; GAME OVER: ya no disimula
        bne @cam
        ldx #14
        ldy #2
        jsr difap
@cam:
        lda #1
        sta t1
@fr:    lda #7
        sta t0
@fc:    ldx t1
        lda MAPAL,x
        sta mp
        lda MAPAH,x
        sta mp+1
        ldy t0
        lda (mp),y
        jsr tile2
        inc t0
        lda t0
        cmp #13
        bne @fc
        inc t1
        lda t1
        cmp #7
        bne @fr
        ; lista
@lis:   jsr dl24
        lda #$46
        jsr dlw
        lda #<TXT
        jsr dlw
        lda #>TXT
        jsr dlw
        lda #$E0
        jsr dlw
        lda #0
        jsr dlw
        lda #$4E
        jsr dlw
        lda ROWL+8
        jsr dlw
        lda ROWH+8
        jsr dlw
        ldx #47
        lda #$0E
@e:     jsr dlw
        dex
        bne @e
        lda #$E0
        jsr dlw
        lda #0
        jsr dlw
        lda #$47
        jsr dlw
        lda #<(TXT+20)
        jsr dlw
        lda #>(TXT+20)
        jsr dlw
        lda #$07
        jsr dlw
        lda #$E0
        jsr dlw
        lda #0
        jsr dlw
        lda #$42
        jsr dlw
        lda #<(TXT+60)
        jsr dlw
        lda #>(TXT+60)
        jsr dlw
        ldx #5
@t:     lda #$30
        jsr dlw
        lda #$02
        jsr dlw
        dex
        bne @t
        lda #<DLA
        sta t2
        lda #>DLA
        sta t3
        jsr dljvb
        ldx #3
@c1:    lda CCOL,x
        sta gBK,x
        lda CCOL+4,x
        sta g0,x
        lda CCOL+8,x
        sta g1,x
        lda CCOL+12,x
        sta g2,x
        dex
        bpl @c1
        lda #0
        sta stm
        lda page                ; los creditos, a cielo abierto
        cmp #8
        bne @nm
        lda #$90
        sta gBK+1
        lda #$96                ; Michi tiene los ojos azules
        sta g0+1
        lda #$0E
        sta g1+1
@nm:
        ; texto
        ldx page
        lda FISL,x
        sta ptr
        lda FISH,x
        sta ptr+1
        lda #<TBUF
        sta ptr2
        lda #>TBUF
        sta ptr2+1
        jsr romoff
        ldx #2
        ldy #0
@cp:    lda (ptr),y
        sta (ptr2),y
        iny
        bne @cp
        inc ptr+1
        inc ptr2+1
        dex
        bne @cp
        jsr romon
        lda #<TBUF
        sta ptr
        lda #>TBUF
        sta ptr+1
        lda #0
        sta t5
        lda #1
        sta strig
        jsr genon
@blk:   jsr @gb                 ; posicion
        sta t0
        jsr @gb
        cmp #254
        beq @typ
        bcs @done
        sta t1
        lda t0
        clc
        adc #<TXT
        sta ptr2
        lda t1
        adc #>TXT
        sta ptr2+1
@ch:    jsr @gb
        cmp #255
        beq @blk
        ldy #0
        sta (ptr2),y
        inc ptr2
        bne @k
        inc ptr2+1
@k:     ldy t5
        beq @ch
        cmp #0
        beq @ch
        cpy #2
        beq @ch
        pha
        lda #S_TECLA
        jsr sfx
        pla
        jsr vsync
        jsr eyes
        jsr vsync
        jsr fire
        bcc @ch
        lda #2                  ; FIRE: de golpe
        sta t5
        bne @ch
@typ:   lda #1
        sta t5
        bne @blk
@gb:    ldy #0
        lda (ptr),y
        inc ptr
        bne @g1
        inc ptr+1
@g1:    rts
@done:  lda page
        cmp #7
        bcc @nos
        lda #<(TXT+PPUN)
        sta ptr2
        lda #>(TXT+PPUN)
        sta ptr2+1
        ldx #0
        jsr dig6
        lda #<(TXT+PREC)
        sta ptr2
        lda #>(TXT+PREC)
        sta ptr2+1
        ldx #3
        jsr dig6
@nos:   lda #1                  ; 4 s las de arena, 8 s las demas
        ldx page
        cpx #5
        bcc @n1
        lda #2
@n1:    sta t5
        lda #0
        sta t4
@w:     jsr vsync
        jsr eyes
        jsr fire
        bcs @yes
        inc t4
        lda t4
        cmp #240
        bcc @w
        lda #0
        sta t4
        dec t5
        bne @w
        clc
@yes:   rts
; los ojos de EDEN se encienden y se apagan; a veces la imagen salta
eyes:   lda page
        cmp #8
        beq @r
        lda frame
        lsr a
        lsr a
        and #31
        cmp #16
        bcc @1
        eor #31
@1:     lsr a
        asl a
        cmp #10
        bcc @2
        lda #10
@2:     ldx page
        cpx #7                  ; en el GAME OVER no llegan a apagarse
        bne @2b
        cmp #4
        bcs @2b
        lda #4
@2b:    cmp #0
        beq @3
        ora #$40
        sec
        sbc #2
@3:     sta g2+1
        lda ROWL+8
        ldx stm
        beq @q
        dec stm
        txa                     ; salto de un byte a un lado u otro
        and #2
        clc
        adc ROWL+8
        sec
        sbc #1
@q:     sta DLA+9
        lda RANDOM
        cmp #2
        bcs @r
        lda stm
        bne @r
        lda #9
        sta stm
        lda #S_TOQUE
        jmp sfx
@r:     rts
;             cabecera, rostro, titulo, texto
CCOL:   .byte 0,0,0,0
        .byte $0E,$2C,$0E,0
        .byte $2C,$08,$2A,$0C
        .byte $46,0,$46,0

; ================= catalogo =================
catalog:
        jsr scroff
        jsr clrscr
        jsr entclr
        lda #2
        sta pst
        lda #1
        sta arena
        lda #5
        sta gst
        jsr setpal
        ldx #39
@h:     lda CATH,x
        sta HUD+40,x
        lda #0
        sta HUD,x
        sta BAR,x
        dex
        bpl @h
        sta barn
        ldx #7
@s:     lda @ty,x
        sta etype,x
        lda #1
        sta est,x
        lda #6
        sta ex,x
        lda #9
        sta ehp,x
        lda @yy,x
        sta ey,x
        dex
        bpl @s
        ; rotulos
        lda #0
        sta t4                  ; ficha
@f:     lda t4
        asl a
        asl a
        asl a
        asl a
        sta t5                  ; indice en CATT
        ldx t4
        lda @yy,x
        clc
        adc #0
        sta dy
        lda #24
        sta dx
        lda #$AA
        sta t3
@c1:    ldx t5
        lda CATT,x
        jsr bigch
        inc t5
        lda dx
        cmp #24+128
        bcc @c1
        lda t4
        asl a
        asl a
        asl a
        sec
        sbc t4
        sta t5                  ; *7
        ldx t4
        lda @yy,x
        clc
        adc #9
        sta dy
        lda #24
        sta dx
        lda #$55
        sta t3
@c2:    ldx t5
        lda CATP,x
        jsr bigch
        inc t5
        lda dx
        cmp #24+56
        bcc @c2
        inc t4
        lda t4
        cmp #8
        bne @f
        lda #1
        sta strig
        jsr gameon
        lda #0
        sta idle
@l:     inc tick
        jsr frameout
        jsr fire
        bcs @r
        lda tick
        bne @l
        inc idle
        lda idle
        cmp #2
        bcc @l
@r:     lda #0
        sta pst
        rts
@ty:    .byte 1,2,3,4,5,6,7,8
@yy:    .byte 2,23,44,65,86,107,128,149
; letra A del juego 8x8 en mapa de bits en (dx,dy), color t3; dx += 8
bigch:  sta ptr2
        lda #0
        sta ptr2+1
        asl ptr2
        rol ptr2+1
        asl ptr2
        rol ptr2+1
        asl ptr2
        rol ptr2+1
        lda ptr2+1
        clc
        adc #>FONT
        sta ptr2+1
        lda #0
        sta t0
@r:     lda #0
        sta bb
        jsr addr
        ldy t0
        lda (ptr2),y
        lsr a
        lsr a
        lsr a
        lsr a
        tax
        lda NIB,x
        and t3
        ldy #0
        sta (ptr),y
        ldy t0
        lda (ptr2),y
        and #15
        tax
        lda NIB,x
        and t3
        ldy #1
        sta (ptr),y
        pha
        lda ptr+1
        ora #$20
        sta ptr+1
        pla
        sta (ptr),y
        dey
        ldy t0
        lda (ptr2),y
        lsr a
        lsr a
        lsr a
        lsr a
        tax
        lda NIB,x
        and t3
        ldy #0
        sta (ptr),y
        inc dy
        inc t0
        lda t0
        cmp #7
        bne @r
        lda dy
        sec
        sbc #7
        sta dy
        lda dx
        clc
        adc #8
        sta dx
        rts
NIB:    .byte $00,$03,$0C,$0F,$30,$33,$3C,$3F,$C0,$C3,$CC,$CF,$F0,$F3,$FC,$FF

; ================= partida =================
entclr: ldx #NE-1
        lda #0
@l:     sta etype,x
        dex
        bpl @l
        jmp bclear
setpal: ldx arena
        lda CPF0,x
        sta c0
        lda CPF1,x
        sta c1
        lda CPF2,x
        sta c2
        txa
        asl a
        asl a
        asl a
        asl a
        tay
        ldx #0
@b:     lda SUELO,y
        sta bandc,x
        iny
        inx
        cpx #11
        bne @b
        lda #0
        sta bandc+11
        rts
newgame:
        lda #0
        sta score
        sta score+1
        sta score+2
        sta chain
        .ifdef STARTA
        lda #STARTA
        .endif
        sta arena
        lda #1
        sta mult
        lda #3
        sta lives
        lda #3
        sta nxlif
        ldx dif
        lda @es,x
        sta esmul
        lda @bs,x
        sta bspd
        .ifdef CHEAT
        lda #1
        sta cheat
        .endif
@arena: lda #M_CARTEL
        jsr musplay
        lda arena
        jsr card
        jsr setarena
        lda #0
        .ifdef STARTW
        lda #STARTW
        .endif
        sta wave
        jsr play                ; C=1: GAME OVER
        bcs @over
        inc arena
        lda arena
        cmp #5
        bcc @arena
        jsr ending
        jsr record
        lda #8
        jmp card
@over:  jsr record
        lda #M_FIN
        jsr musplay
        lda #7
        jmp card
@es:    .byte 12,16,20
@bs:    .byte 0,16,32
record: lda dif                 ; en entrenamiento no hay record
        beq @r
        lda cheat
        bne @r
        ldx #0
@c:     lda hisc,x
        cmp score,x
        bcc @n
        bne @r
        inx
        cpx #3
        bne @c
@r:     rts
@n:     ldx #2
@m:     lda score,x
        sta hisc,x
        dex
        bpl @m
        rts

setarena:
        jsr scroff
        jsr clrscr
        ldx arena
        jsr unmap
        jsr drawmap
        jsr entclr
        jsr setpal
        ldx #39
@h:     lda HUDT,x
        sta HUD,x
        lda #0
        sta HUD+40,x
        sta BAR,x
        dex
        bpl @h
        lda #0
        sta barn
        sta shon
        sta shrec
        sta pst
        sta phit
        sta paus
        sta mist
        sta gA
        sta gsel
        sta boss
        sta msgt
        sta walk
        lda #90
        sta gAt
        sta pinv
        lda #4
        sta pdir
        lda #9
        sta firet
        ldx arena
        lda INIX,x
        sta px
        lda INIY,x
        sta py
        inc hdirt
        jsr hud
        jsr musstop
        rts

; bucle de una arena. C=0 superada, C=1 GAME OVER
play:   jsr startw
        jsr gameon
@l:     inc tick
        inc tcks
        bne @t
        inc tcks+1
@t:     jsr keys
        lda exw
        bne @quit
        jsr logic
        jsr frameout
        lda gst
        cmp #3
        beq @done
        lda lives
        bne @l
@quit:  lda #0
        sta exw
        sec
        rts
@done:  clc
        rts
; borra, dibuja y pide el cambio de pantalla
frameout:
@w:     lda flip
        bne @w
        lda fbuf
        eor #1
        pha
        beq @b
        lda #$20
@b:     sta bb
        jsr erase
        jsr paint
        pla
        ora #$80
        sta flip
        rts
keys:   lda CH
        cmp #$FF
        beq @r
        ldx #$FF
        stx CH
        and #$3F
        cmp #$1C                ; ESC: al titulo
        beq @q
        cmp #$21                ; ESPACIO: pausa
        bne @r
        lda #1
        sta paus
        lda #9
        jsr msg
@p:     lda CH
        and #$3F
        cmp #$21
        bne @p
        lda #$FF
        sta CH
        lda #0
        sta paus
        jmp msgoff
@q:     inc exw
@r:     rts

startw: lda arena
        asl a
        asl a
        clc
        adc wave
        tax
        lda OLSL,x
        sta ptr
        lda OLSH,x
        sta ptr+1
        ldy #0
        sty boss
        sty bst
        sty wrr
        sty corehit
        lda (ptr),y
        bpl @nb
        and #$7F
        sta boss
        iny
        lda (ptr),y
@nb:    sta maxs
        iny
        lda (ptr),y
        sta sint
        iny
        ldx #0
        stx wt
        stx wt+1
        stx wt+2
        stx wt+3
        stx wt+4
@p:     lda (ptr),y
        beq @e
        sta wt,x
        iny
        lda (ptr),y
        sta wn,x
        iny
        inx
        bne @p
@e:     ldx dif                 ; densidad segun dificultad
        lda maxs
        clc
        adc @dm,x
        sta maxs
        lda #0
        sta gst
        sta bns
        sta prisa
        lda #60
        sta gtm
        sta stmr
        lda wave
        clc
        adc #C_0+1
        sta HUD+30
        lda arena
        clc
        adc #C_0+1
        sta HUD+28
        lda boss
        beq @om
        clc
        adc #2
        jsr msg
        lda #M_JEFE
        jmp musplay
@om:    lda #1
        jsr msg
        lda wave
        clc
        adc #C_0+1
        sta HUD+40+OLNUM
        lda #M_PAUSA
        jmp musplay
@dm:    .byte 254,0,2

; mensaje A en la segunda linea
msg:    pha
        jsr msgoff
        pla
        tax
        lda MSSL,x
        sta msgp+1
        lda MSSH,x
        sta msgp+2
        ldy msgp+1
        sty ptr2
        ldy msgp+2
        sty ptr2+1
        ldy #0
        lda (ptr2),y
        tax                     ; columna
        iny
msgp:   lda $FFFF,y
        cmp #255
        beq @e
        sta HUD+40,x
        inx
        iny
        bne msgp
@e:     lda #75
        sta msgt
        rts
msgoff: ldx #39
        lda #0
@l:     sta HUD+40,x
        dex
        bpl @l
        sta msgt
        rts
hud:    lda hdirt
        beq @r
        lda #0
        sta hdirt
        lda #<(HUD+1)
        sta ptr2
        lda #>HUD
        sta ptr2+1
        ldx #0
        jsr dig6
        lda #<(HUD+33)
        sta ptr2
        ldx #3
        lda score
        cmp hisc
        bne @c
        lda score+1
        cmp hisc+1
        bne @c
        lda score+2
        cmp hisc+2
@c:     bcc @h
        ldx #0
@h:     jsr dig6
        lda mult
        clc
        adc #C_0
        sta HUD+11
        ldx #0
@v:     lda #0
        cpx lives
        bcs @v0
        lda #C_VIDA
@v0:    sta HUD+15,x
        inx
        cpx #6
        bne @v
@r:     rts

; ================= un tic de logica =================
logic:  jsr hud
        lda msgt
        beq @m
        dec msgt
        bne @m
        jsr msgoff
@m:     lda pst
        beq @viv
        dec adtm                ; Adam ha caido
        beq @up
        rts
@up:    dec lives
        inc hdirt
        jsr hud
        lda lives
        beq @r0
        jsr bclear
        lda #180
        sta pinv
        lda #0
        sta pst
        sta shrec
        ldx #NE-1               ; los de cerca salen despedidos
@k:     lda etype,x
        beq @kn
        cmp #10
        bcs @kn
        lda est,x
        cmp #1
        bne @kn
        jsr target
        jsr dist
        cmp #44
        bcs @kn
        jsr aim
        jsr neg
        lda mdx
        sta evx,x
        lda mdy
        sta evy,x
        lda #12
        sta erep,x
@kn:    dex
        bpl @k
@r0:    rts
@viv:   jsr dirct
        jsr think
        jsr belts
        jsr bullets
        jsr hits
        jsr bossr
        jsr gates
        jsr michi
        jmp adamhit

; director de oleadas
dirct:  ldx #NE-1               ; recuento
        lda #0
        sta alive
        sta ndro
@c:     lda etype,x
        beq @cn
        cmp #10
        bcs @cn
        ldy est,x
        cpy #2
        beq @cn
        inc alive
        cmp #9
        bne @cn
        inc ndro
@cn:    dex
        bpl @c
        lda gst
        beq @pre
        cmp #1
        beq @fight
        dec gtm                 ; respiro tras la oleada
        bne @r
        inc wave
        lda wave
        cmp #4
        bcc @nw
        lda #3
        sta gst
@r:     rts
@nw:    jmp startw
@pre:   dec gtm
        bne @r
        lda #1
        sta gst
        sta stmr
        lda #0
        sta bns
        lda boss
        beq @r
        jmp bossin
@fight: lda bns                 ; frase de EDEN a media oleada
        cmp #200
        bcs @f2
        inc bns
        cmp #150
        bne @f2
        lda msgt
        bne @f2
        jsr azar
        and #7
        cmp #7
        bcc @fz
        lda #3
@fz:    clc
        adc #11
        jsr msg
@f2:    lda boss
        beq @nb
        lda bst
        bpl @nb
        rts                     ; jefe caido: no sale nadie mas
@nb:    ldx #0                  ; quedan?
        lda #0
@s:     clc
        adc wn,x
        inx
        cpx #5
        beq @s1
        ldy wt,x
        bne @s
@s1:    sta wrem
        cmp #0
        bne @mas
        lda alive               ; quedan uno o dos: a los pocos segundos atacan sin rodeos
        cmp #3
        bcs @np
        lda prisa
        bmi @np
        inc prisa
@np:
        lda alive
        bne @r
        lda boss
        bne @r
        lda #2
        sta gst
        lda #45
        sta gtm
        lda wave
        cmp #3
        beq *+5
        jmp @r
        lda #2
        jmp msg
@mas:   dec stmr
        bne @r2
        lda #6
        sta stmr
        lda alive
        cmp maxs
        bcs @r2
        lda sint
        sta stmr
@nx:    ldx wrr                 ; siguiente tipo que quede
        inx
        cpx #5
        bcs @w0
        lda wt,x
        bne @w1
@w0:    ldx #0
@w1:    stx wrr
        lda wn,x
        beq @nx
        cmp #90
        bcs @inf
        dec wn,x
@inf:   ldy #12                 ; sitio lejos de Adam
@pt:    lda spi
        clc
        adc #5
        cmp #12
        bcc @p1
        sbc #12
@p1:    sta spi
        lda arena
        asl a
        adc arena
        asl a
        asl a
        adc spi
        tax
        lda PTX,x
        sta t4
        sec
        sbc px
        bcs @a
        eor #$FF
        adc #1
@a:     sta t0
        lda PTY,x
        sta t5
        sec
        sbc py
        bcs @b
        eor #$FF
        adc #1
@b:     lsr a
        adc t0
        cmp #52
        bcs @ok
        dey
        bne @pt
@r2:    rts
@ok:    ldx wrr
        lda wt,x
        jsr nace
        lda #S_BALIZA
        jmp sfx

; cintas de la arena 4 tambien arrastran a los robots
belts:  lda arena
        cmp #3
        bne @r
        lda tick
        and #1
        tax
@l:     lda etype,x
        beq @n
        cmp #10
        bcs @n
        lda est,x
        cmp #1
        bne @n
        lda ey,x
        clc
        adc #8
        and #$F0
        ldy #1
        cmp #64
        beq @g
        ldy #$FF
        cmp #128
        bne @n
@g:     sty mdx
        ldy #0
        sty mdy
        lda #110
        jsr emove
@n:     inx
        inx
        cpx #NE
        bcc @l
        lda tick                ; brillo de la cinta
        lsr a
        lsr a
        and #1
        asl a
        ora #$22
        sta bandc+4
        eor #6
        sta bandc+8
@r:     rts

; ---------- compuertas
; diferencia X (arena*3+A/B/C), Y = 2 puesta, 3 quitada, 4 aviso (solo dibuja)
difap:  sty t4
        jsr difptr
@l:     ldy #0
        lda (ptr3),y
        cmp #255
        beq @r
        sta t0
        iny
        lda (ptr3),y
        sta t1
        ldy t4
        lda (ptr3),y
        cpy #4
        beq @d
        pha
        ldx t1
        lda MAPAL,x
        sta mp
        lda MAPAH,x
        sta mp+1
        ldy t0
        pla
        sta (mp),y
@d:     jsr tile2
        lda ptr3
        clc
        adc #5
        sta ptr3
        bcc @l
        inc ptr3+1
        bne @l
@r:     rts
difptr: lda DIFSL,x
        sta ptr3
        lda DIFSH,x
        sta ptr3+1
        rts
difx:   lda arena
        asl a
        adc arena
        clc
        adc gsel
        tax
        rts
gates:  lda arena
        cmp #2
        beq @on
        cmp #3
        beq @tr
@fu:    rts
@tr:    lda boss                ; ante el Corazon Administrativo, todo abierto
        beq @on
        lda gA
        beq @fu
        jmp @abre
@on:    lda gA
        beq @open
        cmp #1
        beq @warn
        dec gAt
        beq @abre
        lda gAt                 ; repasa la compuerta mientras se borran los atrapados
        cmp #90
        bcc @r
        and #3
        bne @r
        jsr difx
        ldy #2
        jmp difap
@abre:  jsr difx
        ldy #3
        jsr difap
        lda #0
        sta gA
        lda gsel
        eor #1
        sta gsel
        lda #70
        sta gAt
        lda #S_PUERTA
        jmp sfx
@r:     rts
@open:  dec gAt
        bne @r
        inc gA
        lda #40
        sta gAt
        lda #S_AVISO
        jmp sfx
@warn:  dec gAt
        beq @cie
        lda gAt
        and #7
        bne @r
        lda gAt
        and #8
        beq @w2
        jsr difx
        ldy #4
        jmp difap
@w2:    jsr difx
        ldy #3
        jmp difap
@cie:   jsr adin                ; Adam debajo?
        beq @cl
        lda arena
        cmp #2
        bne @es
        lda #1                  ; campo rojo: alcanza
        sta phit
        lda #0
        sta gA
        lda #120
        sta gAt
        rts
@es:    lda #9
        sta gAt
        rts
@cl:    jsr difx
        ldy #2
        jsr difap
        lda #2
        sta gA
        lda #110
        sta gAt
        lda #S_PUERTA
        jsr sfx
        ldx #NE-1               ; robots atrapados
@k:     lda etype,x
        beq @kn
        lda est,x
        cmp #1
        bne @kn
        ldy ey,x
        jsr @dos
        bne @ex
        lda ey,x
        clc
        adc #7
        tay
        jsr @dos
        bne @ex
        lda ey,x
        clc
        adc #13
        tay
        jsr @dos
        beq @kn
@ex:    lda #2
        sta est,x
        lda #11
        sta etm,x
        lda #S_EXP1
        jsr sfx
@kn:    dex
        bpl @k
        rts
@dos:   sty t2
        lda ex,x
        jsr sol
        bne @dr
        ldy t2
        lda ex,x
        clc
        adc #8
        jmp sol
@dr:    rts
; Z=0 si Adam pisa alguna baldosa de la compuerta
adin:   jsr difx
        jsr difptr
@l:     ldy #0
        lda (ptr3),y
        cmp #255
        beq @no
        asl a
        asl a
        asl a
        sta t0
        lda px                  ; px+8 > c && px+2 < c+8  -> 0 < px+8-c < 14
        clc
        adc #8
        sec
        sbc t0
        beq @n
        cmp #14
        bcs @n
        iny
        lda (ptr3),y
        asl a
        asl a
        asl a
        sta t0
        lda py
        clc
        adc #17
        sec
        sbc t0
        beq @n
        cmp #21
        bcs @n
        lda #1
        rts
@n:     lda ptr3
        clc
        adc #5
        sta ptr3
        bcc @l
        inc ptr3+1
        bne @l
@no:    lda #0
        rts

; ---------- Michi cruza la arena una vez, en la tercera oleada
michi:  lda mist
        beq @no
        lda mix
        ldy mid
        beq @r
        sec
        sbc #2
        sta mix
        cmp #10
        bcc @fin
        bcs @t
@r:     clc
        adc #2
        sta mix
        cmp #141
        bcs @fin
@t:     lda px
        clc
        adc #10
        sec
        sbc mix
        cmp #19
        bcs @x
        ldy arena
        lda py
        clc
        adc #14
        sec
        sbc MIY,y
        cmp #28
        bcs @x
        lda #0
        sta mist
        sta shrec               ; regala el escudo
        lda #S_MICHI
        jsr sfx
        lda mult
        pha
        lda #1
        sta mult
        lda #$50
        jsr addpts
        lda #$50
        jsr addpts
        pla
        sta mult
        lda #7
        jmp msg
@fin:   lda #0
        sta mist
@x:     rts
@no:    lda wave
        cmp #2
        bne @x
        lda gst
        cmp #1
        bne @x
        lda bns
        cmp #110
        bne @x
        inc bns
        inc mist
        jsr azar
        and #1
        sta mid
        beq @l
        lda #142
        bne @s
@l:     lda #8
@s:     sta mix
        lda #S_MICHI
        jsr sfx
        lda #18
        jmp msg

; ================= grandes encuentros =================
; mitad y mitad: sus robots son entidades; aqui el orden del combate
bossin: lda #0
        sta bst
        sta btm
        sta btn
        sta corehit
        lda boss
        cmp #1
        bne @2
        lda #70                 ; Inspector de Moral
        sta t4
        lda #58
        sta t5
        lda #10
        jsr nace
        lda #50
        sta etm,y
        ldx dif
        lda ehp,y
        clc
        adc @hp,x
        sta ehp,y
        rts
@hp:    .byte 240,0,10
@2:     cmp #2
        bne @3
        ldx #5                  ; Rector de Conducta: seis torretas
@t:     lda TORX,x
        sta t4
        lda TORY,x
        sta t5
        lda #11
        jsr nace
        dex
        bpl @t
        rts
@3:     cmp #3
        bne @4
        lda #26
        bne @nod
@4:     lda #36
@nod:   sta bhp
nodos:  ldx #3
@n:     lda boss
        cmp #3
        bne @e
        lda NO4X,x
        sta t4
        lda NO4Y,x
        bne @s
@e:     lda NO5X,x
        sta t4
        lda NO5Y,x
@s:     sta t5
        lda #12
        jsr nace
        dex
        bpl @n
        rts

cntfix: ldx #NE-1               ; A = fijos vivos
        ldy #0
@l:     lda etype,x
        cmp #11
        bcc @n
        lda est,x
        cmp #2
        beq @n
        iny
@n:     dex
        bpl @l
        tya
        rts
; siguiente fijo vivo ataca
turno:  ldy #NE
        ldx btn
@l:     inx
        cpx #NE
        bcc @k
        ldx #0
@k:     lda etype,x
        cmp #11
        bcc @n
        lda est,x
        cmp #1
        bne @n
        stx btn
        lda #15
        sta eat,x
        lda #S_AVISO
        jmp sfx
@n:     dey
        bne @l
        rts

bossr:  lda boss
        beq @r
        lda gst
        cmp #1
        bne @r
        lda bst
        bpl @viv
        jmp caida
@viv:   lda boss
        cmp #1
        beq @r                  ; el Inspector va por su cuenta
        lda bst
        bne @abto
        jsr cntfix
        beq @nof
        sta t0
        inc btm
        lda #46                 ; cuantos menos quedan, mas deprisa
        cpy #4
        bcs @c
        lda #34
        cpy #2
        bcs @c
        lda #26
@c:     cmp btm
        bcs @r
        lda #0
        sta btm
        jmp turno
@r:     rts
@nof:   lda boss
        cmp #2
        beq @muere
        lda #1                  ; se abre el nucleo
        sta bst
        lda #170
        sta btm
        lda #0
        sta corehit
        ldy #2
        jsr nucd
        lda #S_PUERTA
        jsr sfx
        lda #10
        jmp msg
@muere: jmp bossend
@abto:  lda corehit
        beq @nh
        lda #0
        sta corehit
        lda #S_TOQUE
        jsr sfx
        lda #1
        jsr addpts
        lda #4
        sta flash
        dec bhp
        beq @muere
@nh:    lda flash               ; destello del nucleo
        beq @nf
        dec flash
        and #2
        beq @nf
        lda #$0E
        bne @sf
@nf:    ldx arena
        lda CPF2,x
@sf:    sta c2
        lda btm
        and #31                 ; tambien se defiende
        bne @nd
        jsr coredis
@nd:    lda boss
        cmp #4
        bne @dc
        dec btm
        bne @r
        ldy #3                  ; EDEN se cierra y repara sus emisores
        jsr nucd
        lda #0
        sta bst
        sta btm
        jsr nodos
        ldx #NE-1               ; reparados a medias
@md:    lda etype,x
        cmp #12
        bne @mn
        lda est,x
        bne @mn
        lda #6
        sta ehp,x
@mn:    dex
        bpl @md
        lda #21
        jmp msg
@dc:    inc btm
        rts
; el nucleo dispara a Adam (como si fuera un robot en el hueco 0 libre)
coredis:
        ldx #NE-1
@l:     lda etype,x
        beq @k
        dex
        bpl @l
        rts
@k:     lda #75
        sta ex,x
        lda #56
        ldy boss
        cpy #4
        beq @s
        lda #122
@s:     sta ey,x
        jsr aim16
        jsr bfire
        inc bdir
        jsr bfire
        dec bdir
        dec bdir
        jmp bfire
nucd:   lda arena
        asl a
        adc arena
        adc #2
        tax
        jmp difap

bossend:
        lda #$80
        sta bst
        lda #70
        sta btm
        jsr bclear
        jsr musstop
        ldx #NE-1               ; caen todos
@l:     lda etype,x
        beq @n
        lda #2
        sta est,x
        lda #11
        sta etm,x
@n:     dex
        bpl @l
        lda #1
        sta mult
        ldx #5
@p:     lda #$80
        jsr addpts
        dex
        bne @p
        lda #S_JEFE
        jmp sfx
inskill:
        lda ex,x
        sta mix
        lda ey,x
        sta gforce
        lda #0
        sta etype,x
        jmp bossend
; explosiones encadenadas; al acabar, arena superada
caida:  lda btm
        and #3
        bne @n
        lda boss
        cmp #1
        beq @i
        jsr azar
        and #31
        clc
        adc #60
        sta t4
        jsr azar
        and #15
        ldx boss
        cpx #4
        bne @m
        clc
        adc #56
        bne @y
@m:     clc
        adc #120
@y:     sta t5
        jmp @e
@i:     jsr azar
        and #15
        clc
        adc mix
        cmp #140
        bcs @n
        sta t4
        jsr azar
        and #15
        clc
        adc gforce
        sta t5
@e:     lda #1
        jsr nace
        bcs @n
        lda #2
        sta est,y
        lda #11
        sta etm,y
@n:     lda btm                 ; destello del suelo
        and #6
        cmp #6
        bne @f
        lda #$0E
        bne @g
@f:     ldx arena
        lda CPF2,x
@g:     sta c2
        dec btm
        bne @r
        ldx arena
        lda CPF2,x
        sta c2
        lda #2
        sta gst
        lda #60
        sta gtm
        lda #2
        jmp msg
@r:     rts

; Inspector: ronda la franja central, dispara en abanico y llama drones
aIns:   lda tick
        and #1
        beq @at
        lda px
        sec
        sbc #4
        bcs @p
        lda #0
@p:     cmp ex,x
        beq @y
        bcc @iz
        lda ex,x
        cmp #132
        bcs @y
        inc ex,x
        bne @y
@iz:    lda ex,x
        cmp #11
        bcc @y
        dec ex,x
@y:     lda py
        sec
        sbc #5
        bcs @q
        lda #0
@q:     cmp ey,x
        beq @at
        bcc @up
        lda ey,x
        cmp #75
        bcs @at
        inc ey,x
        bne @at
@up:    lda ey,x
        cmp #58
        bcc @at
        dec ey,x
@at:    dec eat,x
        lda eat,x
        beq @f
        cmp #14
        bcs @r
        and #1
        beq @r
        lda #2
        sta efl,x
@r:     rts
@f:     lda #52
        sta eat,x
        inc emd,x
        lda ex,x
        pha
        clc
        adc #5
        sta ex,x
        lda emd,x
        and #3
        beq @rad
        jsr aim16
        jsr bfire
        inc bdir
        jsr bfire
        dec bdir
        dec bdir
        jsr bfire
        jmp @fin
@rad:   lda emd,x
        lsr a
        lsr a
        and #1
        jsr radial
@fin:   pla
        sta ex,x
        rts
; Torreta: preaviso y abanico de tres
aTor:   lda eat,x
        beq @r
        dec eat,x
        beq @f
        lda #2
        sta efl,x
@r:     rts
@f:     jsr aim16
        jsr bfire
        inc bdir
        jsr bfire
        dec bdir
        dec bdir
        jmp bfire
; Nodo / emisor: alterna salva radial con huecos y tiro dirigido
aNod:   lda eat,x
        beq @r
        dec eat,x
        beq @f
        lda #2
        sta efl,x
@r:     rts
@f:     inc emd,x
        lda emd,x
        and #1
        beq @t
        lda emd,x
        lsr a
        and #1
        jmp radial
@t:     jsr aim16
        jmp bfire

; ================= final =================
ending: jsr musstop
        jsr scroff
        jsr clrscr
        lda #5
        sta arena
        sta gst
        ldx #5
        jsr unmap
        jsr entclr
        jsr setpal
        jsr drawmap
        ldx #79
        lda #0
@h:     sta HUD,x
        dex
        bpl @h
        ldx #39
@b:     sta BAR,x
        dex
        bpl @b
        sta barn
        sta shon
        sta shrec
        sta mid
        sta pinv
        sta pst
        sta walk
        lda #4
        sta pdir
        lda #72
        sta px
        lda #119
        sta py
        lda #1
        sta mist
        lda #86
        sta mix
        jsr cupula
        jsr gameon
        lda #19
        jsr msg
        ldx #150
        jsr waitn
        lda #M_LIBRE
        jsr musplay
        ; se abre: dos columnas de baldosas cada vez
        lda #9
        sta t5
@op:    lda t5
        jsr col
        lda #19
        sec
        sbc t5
        jsr col
        lda #S_PUERTA
        jsr sfx
        jsr cielo
        ldx #14
        jsr waitn
        dec t5
        bpl @op
        lda #20
        jsr msg
        lda #0
        sta t4
        lda #1
        sta strig
@w:     inc tick
        lda #0
        sta mid                 ; Michi, quieto
        jsr cielo
        jsr vsync
        jsr vsync
        jsr vsync
        jsr fire
        bcs @r
        inc t4
        lda t4
        cmp #220
        bcc @w
@r:     lda #0
        sta mist
        sta tick
        rts
; el cielo gana luz poco a poco, hasta su color
cielo:  ldx #10
@l:     lda SKY,x
        and #$0F
        sta t0
        lda bandc,x
        and #$0F
        cmp t0
        bcs @n
        clc
        adc #1
        sta t0
        lda SKY,x
        and #$F0
        ora t0
        sta bandc,x
@n:     dex
        bpl @l
        rts
SKY:    .byte $84,$86,$88,$98,$9A,$9C,$3A,$28,$26,$C4,$C2
; panel de cupula en todo lo que esta vacio por encima de la ciudad
cupula: ldx #0
@r:     stx dy
        lda #0
        sta dx
        sta bb
        jsr addr
        lda ptr
        sta ptr2
        lda ptr+1
        ora #$20
        sta ptr2+1
        ldx dy
        txa
        and #15
        beq @ln
        cmp #8
        beq @ln
        lda #$40
        bne @p
@ln:    lda #$55
@p:     sta t0
        ldy #39
@c:     lda t0
        cmp #$55
        beq @w
        tya
        and #3
        bne @n
        lda t0
@w:     ora (ptr),y
        sta (ptr),y
        sta (ptr2),y
@n:     dey
        bpl @c
        ldx dy
        inx
        cpx #112
        bne @r
        jsr paint               ; Michi en los dos buferes
        lda #$20
        sta bb
        jsr paint
        lda #0
        sta odn
        sta odn+1
        rts
; repone la columna de baldosas A
col:    sta t0
        lda #0
        sta t1
@l:     ldx t1
        lda MAPAL,x
        sta mp
        lda MAPAH,x
        sta mp+1
        ldy t0
        lda (mp),y
        jsr tile2
        inc t1
        lda t1
        cmp #14
        bne @l
        rts

        .include "vbi.s"
        .include "draw.s"
        .include "ents.s"
        .include "data.s"
        .import __BSS_RUN__, __BSS_SIZE__
