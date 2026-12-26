; ================= dibujo en el bufer oculto =================
; expande las imagenes: 4 desplazamientos por imagen
expand: lda #<SPRPK
        sta ptr
        lda #>SPRPK
        sta ptr+1
        lda #0
        sta t4                  ; tabla 0..41 de 3 en 3
@r:     ldx t4
        lda TADRL,x
        sta @e0+1
        lda TADRH,x
        sta @e0+2
        lda TADRL+1,x
        sta @e1+1
        lda TADRH+1,x
        sta @e1+2
        lda TADRL+2,x
        sta @e2+1
        lda TADRH+2,x
        sta @e2+2
        lda #0
        sta t5                  ; imagen
        tax
@i:     ldy t5
        lda (ptr),y
        sta t0
        tya
        clc
        adc #NIMG
        tay
        lda (ptr),y
        sta t1
        tya
        clc
        adc #NIMG
        tay
        lda (ptr),y
        sta t2
        lda #4
        sta t3
@s:     lda t0
@e0:     sta $FFFF,x
        lda t1
@e1:     sta $FFFF,x
        lda t2
@e2:     sta $FFFF,x
        inx
        lsr t0
        ror t1
        ror t2
        lsr t0
        ror t1
        ror t2
        dec t3
        bne @s
        inc t5
        lda t5
        cmp #NIMG
        bne @i
        lda ptr
        clc
        adc #NIMG*3
        sta ptr
        bcc @c
        inc ptr+1
@c:     lda t4
        clc
        adc #3
        sta t4
        cmp #42
        beq *+5
        jmp @r
        rts

; ptr = direccion en el bufer bb de (dx,dy)
addr:   ldy dy
        lda dx
        lsr a
        lsr a
        clc
        adc ROWL,y
        sta ptr
        lda ROWH,y
        adc bb
        sta ptr+1
        rts
bump:   lda ptr
        clc
        adc #240
        sta ptr
        bcc @r
        inc ptr+1
@r:     rts

.macro PB k,o
        .local @s
        lda .ident(.concat("T",.string(k))),x
        beq @s
        ldy #o
        ora (ptr),y
        sta (ptr),y
@s:
.endmacro
; dibuja la imagen dimg en (dx,dy) y la apunta para borrarla
spr:    jsr addr
        ldx bb
        beq @b0
        ldx #1
@b0:    ldy odn,x
        inc odn,x
        cpx #0
        beq @b1
        tya
        clc
        adc #NDR
        tay
@b1:    lda ptr
        sta oL,y
        lda ptr+1
        sta oH,y
sprn:   lda dx
        and #3
        sta t0
        lda dimg
        asl a
        asl a
        ora t0
        tax
        .repeat 6,r
        .repeat 3,c
        PB r*3+c, r*40+c
        .endrepeat
        .endrepeat
        jsr bump
        .repeat 6,r
        .repeat 3,c
        PB (r+6)*3+c, r*40+c
        .endrepeat
        .endrepeat
        jsr bump
        .repeat 2,r
        .repeat 3,c
        PB (r+12)*3+c, r*40+c
        .endrepeat
        .endrepeat
        rts
; bala: t1 = fase*4
bspr:   jsr addr
        ldx bb
        beq @b0
        ldx #1
@b0:    ldy obn,x
        inc obn,x
        cpx #0
        beq @b1
        tya
        clc
        adc #NB
        tay
@b1:    lda ptr
        sta obL,y
        lda ptr+1
        sta obH,y
        lda dx
        and #3
        ora t1
        tax
        .repeat 6,r
        .repeat 2,c
        lda .ident(.concat("B",.string(r*2+c))),x
        beq *+8
        ldy #r*40+c
        ora (ptr),y
        sta (ptr),y
        .endrepeat
        .endrepeat
        rts
; borra lo dibujado hace dos cuadros en este bufer
erase:  ldx #0
        ldy #0
        lda bb
        beq @b
        inx
        ldy #NDR
@b:     lda odn,x
        bne *+5
        jmp @bul
        sta t0
        lda #0
        sta odn,x
        tya
        tax
@l:     lda oL,x
        sta ptr
        lda oH,x
        sta ptr+1
        lda #0
        .repeat 6,r
        .repeat 3,c
        ldy #r*40+c
        sta (ptr),y
        .endrepeat
        .endrepeat
        jsr bump
        lda #0
        .repeat 6,r
        .repeat 3,c
        ldy #r*40+c
        sta (ptr),y
        .endrepeat
        .endrepeat
        jsr bump
        lda #0
        .repeat 2,r
        .repeat 3,c
        ldy #r*40+c
        sta (ptr),y
        .endrepeat
        .endrepeat
        inx
        dec t0
        beq @bul
        jmp @l
@bul:   ldx #0
        ldy #0
        lda bb
        beq @c
        inx
        ldy #NB
@c:     lda obn,x
        beq @r
        sta t0
        lda #0
        sta obn,x
        tya
        tax
@m:     lda obL,x
        sta ptr
        lda obH,x
        sta ptr+1
        lda #0
        .repeat 6,r
        .repeat 2,c
        ldy #r*40+c
        sta (ptr),y
        .endrepeat
        .endrepeat
        inx
        dec t0
        bne @m
@r:     rts

; todas las figuras del cuadro
IMG0:   .byte 0,I_VIG0,I_INT0,I_CUS0,I_CEN0,I_DIS0,I_BAR0,I_REP0,I_EJE0,I_DRO0,0,I_TOR0,I_NOD0
IMGW:   .byte 0,I_VIG0,I_INTW,I_CUSD,I_CENW,I_DISW,I_BAR1,I_REP1,I_EJEW,I_DRO1,0,I_TORW,I_NODW
IMGA:   .byte 0,1,1,1,1,1,1,0,1,1,0,0,0
paint:  ldx #NE-1
@l:     lda etype,x
        beq @n
        stx ei
        lda ex,x
        sta dx
        lda ey,x
        sta dy
        lda est,x
        beq @bal
        cmp #2
        beq @exp
        ldy etype,x
        cpy #10
        beq @ins
        lda efl,x
        beq @nor
        lda IMGW,y
        bne @d
@nor:   lda IMGA,y
        beq @fix
        txa                     ; pasos desacompasados
        asl a
        adc tick
        lsr a
        lsr a
        and #1
@fix:   clc
        adc IMG0,y
        cpy #12                 ; nodo tocado
        bne @d
        pha
        lda ehp,x
        cmp #4
        pla
        bcs @d
        lda #I_NODD
@d:     sta dimg
        jsr spr
        ldx ei
@n:     dex
        bpl @l
        jmp @bul
@bal:   lda etm,x
        lsr a
        lsr a
        and #1
        clc
        adc #I_BAL0
        bne @d
@exp:   lda etm,x
        lsr a
        lsr a
        eor #$FF
        sec
        adc #I_EXP2
        bne @d
@ins:   jsr insdr
        ldx ei
        jmp @n
@bul:   lda mist
        beq @b0
        lda mix
        sta dx
        ldy arena
        lda MIY,y
        sta dy
        lda tick
        lsr a
        and #1
        ldy mid
        beq @m1
        adc #2
@m1:    clc
        adc #I_MID0
        sta dimg
        jsr spr
@b0:    lda tick
        and #4
        sta t1
        ldx #NB-1
@bl:    lda bact,x
        beq @bn
        stx ei
        lda bx,x
        sta dx
        lda by,x
        sta dy
        jsr bspr
        ldx ei
@bn:    dex
        bpl @bl
        rts
; Inspector: cuatro cuadrantes
insdr:  lda efl,x
        beq @go
        lda tick                ; tocado o a punto de atacar: vibra (nunca desaparece)
        and #1
        eor dx
        sta dx
@go:    lda #I_INSTI
        sta dimg
        jsr spr
        inc dimg
        lda dx
        clc
        adc #9
        sta dx
        jsr spr
        lda #I_INSBD
        sta dimg
        lda dy
        clc
        adc #14
        sta dy
        jsr spr
        dec dimg
        lda dx
        sec
        sbc #9
        sta dx
        jmp spr

; baldosa A en columna t0, fila t1: en los dos buferes
tile2:  jsr tilad
        jsr tcopy
        lda ptr+1
        clc
        adc #$20
        sta ptr+1
tcopy:  lda ptr
        sta stl
        lda ptr+1
        sta sth
        ldx #0
@l:     txa
        asl a
        tay
        iny
        lda (ptr2),y
        pha
        dey
        lda (ptr2),y
        ldy #0
        sta (stl),y
        pla
        iny
        sta (stl),y
        lda stl
        clc
        adc #40
        sta stl
        bcc @k
        inc sth
@k:     inx
        cpx #8
        bne @l
        rts
; ptr2 = baldosa A*16+TILES; ptr = destino en el bufer 0
tilad:  sta ptr2
        lda #0
        sta ptr2+1
        ldx #4
@s:     asl ptr2
        rol ptr2+1
        dex
        bne @s
        lda ptr2
        clc
        adc #<TILES
        sta ptr2
        lda ptr2+1
        adc #>TILES
        sta ptr2+1
        lda t1
        asl a
        asl a
        asl a
        tay
        lda t0
        asl a
        clc
        adc ROWL,y
        sta ptr
        lda ROWH,y
        adc #0
        sta ptr+1
        rts
; X = arena: descomprime MAP
unmap:  lda MAPSL,x
        sta ptr
        lda MAPSH,x
        sta ptr+1
        lda #<MAP
        sta ptr2
        lda #>MAP
        sta ptr2+1
@l:     ldy #0
        lda (ptr),y
        beq @r
        tax
        iny
        lda (ptr),y
        ldy #0
@f:     sta (ptr2),y
        inc ptr2
        bne @k
        inc ptr2+1
@k:     dex
        bne @f
        lda ptr
        clc
        adc #2
        sta ptr
        bcc @l
        inc ptr+1
        bne @l
@r:     rts
; dibuja MAP entero en los dos buferes
drawmap:
        lda #0
        sta t1
@r:     ldx t1
        lda MAPAL,x
        sta mp
        lda MAPAH,x
        sta mp+1
        lda #0
        sta t0
@c:     ldy t0
        lda (mp),y
        jsr tile2
        inc t0
        lda t0
        cmp #20
        bne @c
        inc t1
        lda t1
        cmp #21
        bne @r
        rts
; limpia los dos buferes
clrscr: lda #<SCR0
        sta ptr
        sta ptr2
        lda #>SCR0
        sta ptr+1
        ora #$20
        sta ptr2+1
        ldx #26                 ; 6656 bytes + 64
        ldy #0
        tya
@l:     sta (ptr),y
        sta (ptr2),y
        iny
        bne @l
        inc ptr+1
        inc ptr2+1
        dex
        bne @l
@m:     sta (ptr),y
        sta (ptr2),y
        iny
        cpy #64
        bne @m
        lda #0
        sta odn
        sta odn+1
        sta obn
        sta obn+1
        rts
