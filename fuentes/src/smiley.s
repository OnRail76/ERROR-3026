; ================= el smiley del titulo =================
; ptr3 = fila t4 de la cara fsel
carap:  lda #0
        sta ptr3+1
        lda t4                  ; *18
        asl a
        sta t3                  ; *2 (max 150)
        asl a
        rol ptr3+1
        asl a
        rol ptr3+1
        asl a
        rol ptr3+1
        clc
        adc t3
        sta ptr3
        bcc @a
        inc ptr3+1
@a:     lda fsel
        bne @b
        lda ptr3
        clc
        adc #<CARA0
        sta ptr3
        lda ptr3+1
        adc #>CARA0
        sta ptr3+1
        rts
@b:     lda ptr3
        clc
        adc #<CARA1
        sta ptr3
        lda ptr3+1
        adc #>CARA1
        sta ptr3+1
        rts
; pinta la fila t4 desplazada A bytes (con signo)
filac:  sta t5
        jsr carap
        lda ptr3                ; origen - desplazamiento
        sec
        sbc t5
        sta ptr3
        lda t5
        bmi @n
        bcs @o
        dec ptr3+1
        bne @o
@n:     bcc @o                  ; restar un negativo: suma
        inc ptr3+1
@o:     lda t4
        clc
        adc #FILA
        tay
        lda ROWL,y
        clc
        adc #11
        sta ptr2
        lda ROWH,y
        adc #0
        sta ptr2+1
        ldy #17
@l:     lda (ptr3),y
        sta (ptr2),y
        dey
        bpl @l
        rts
; pinta X filas desde t4 con desplazamiento glo
banda:  lda t4
        cmp #76
        bcs @r
        lda glo
        jsr filac
        inc t4
        dex
        bne banda
@r:     rts
; devuelve a su sitio la banda desplazada
repon:  lda gly
        bmi @r
        sta t4
        lda #0
        sta glo
        ldx #7
        jsr banda
        lda #$FF
        sta gly
@r:     rts
; desplaza una banda al azar
salta:  jsr repon
        lda RANDOM
        and #63
        sta gly
        sta t4
        lda RANDOM
        and #3
        tax
        lda @d,x
        sta glo
        ldx #7
        jmp banda
@d:     .byte 1,2,$FF,$FE
; siguiente frase: borra la linea y apunta la columna
frase:  ldx #39
        lda #0
@l:     sta TBUF,x
        dex
        bpl @l
        lda sfH
        beq @ini
        jsr letra
        cmp #254
        bne @k
@ini:   lda #<FRAS
        sta sfL
        lda #>FRAS
        sta sfH
        jsr letra
@k:     sta scol
        rts
letra:  lda sfL
        sta ptr
        lda sfH
        sta ptr+1
        ldy #0
        lda (ptr),y
        inc sfL
        bne @r
        inc sfH
@r:     rts
; ojos: nivel ojo 0 (negros) a 4
ojos:   ldx ojo
        lda @c,x
        ldx #5
@l:     sta g2+19,x
        dex
        bpl @l
        lda frame               ; piloto del monitor
        and #32
        beq @p
        lda #$46
@p:     sta g2+30
        sta g2+31
        rts
@c:     .byte 0,$40,$42,$44,$48
; un cuadro
smi:    lda sst
        cmp #2
        beq @o1
        cmp #5
        beq @o1
        jsr ojos
@o1:    lda sst
        bne *+5
        jmp escri
        cmp #1
        beq @pau
        cmp #2
        beq @raf
        cmp #3
        beq @esb
        cmp #4
        beq @pab
        jmp @raf                ; 5: rafaga de vuelta
@esb:   jmp escri
; --- 1: la frase amable queda; los ojos se encienden
@pau:   lda stm
        cmp #32
        bcs @p1
        lsr a                   ; 31..0 -> 1..4
        lsr a
        lsr a
        eor #3
        clc
        adc #1
        sta ojo
@p1:    jsr tic
        dec stm
        bne @r
        lda #1
@ra:    sta ftar
        jsr repon
        inc sst
        lda #0
        sta fpr
        lda #15
        sta stm
        lda #S_GLITCH
        jmp sfx
@r:     rts
; --- 4: la frase de verdad, con los ojos latiendo
@pab:   lda frame
        lsr a
        lsr a
        lsr a
        and #1
        clc
        adc #3
        sta ojo
        jsr tic
        dec stm
        bne @r
        lda #0
        beq @ra
; --- 2 y 5: la imagen se rompe y entra la otra cara de arriba abajo
@raf:   lda ftar
        sta fsel
        lda fpr                 ; primero el filo desplazado: el haz viene detras
        clc
        adc #6
        cmp #76
        bcs @u
        sta t4
        lda RANDOM
        and #7
        tax
        lda @gd,x
        sta glo
        ldx #6
        jsr banda
@u:     lda fpr                 ; y luego las filas ya cambiadas, en su sitio
        sta t4
        lda #0
        sta glo
        ldx #6
        jsr banda
        lda fpr
        clc
        adc #6
        sta fpr
@nb:    ldx #18                 ; chispazos de color en el tubo
@ch:    lda RANDOM
        and #7
        beq @c1
        lda GAMA,x
        jmp @c2
@c1:    lda RANDOM
        ora #$08
@c2:    sta g0+15,x
        dex
        bpl @ch
        lda RANDOM              ; la frase tambien se descompone
        and #31
        tax
        lda RANDOM
        and #63
        sta TBUF+4,x
        lda RANDOM
        and #15
        ora #$40
        sta g2+38
        dec stm
        bne @r2
        jsr gama
        inc sst
        lda sst
        cmp #6
        bcc @mal
        lda #0
        sta sst
        sta ojo
        lda #$B0
        sta g2+38
        jmp frase
@mal:   lda #$42
        sta g2+38
        jmp frase
@r2:    rts
@gd:    .byte 1,2,3,4,$FF,$FE,$FD,$FC
gama:   ldx #18                 ; repone el amarillo
@l:     lda GAMA,x
        sta g0+15,x
        dex
        bpl @l
        rts
; --- 0 y 3: escribe letra a letra
escri:  jsr tic
        lda frame
        and #1
        bne @r
        inc stm
        lda stm
        and #1
        bne @r
        jsr letra
        cmp #255
        beq @fin
        ldx scol
        sta TBUF,x
        inc scol
        cmp #0
        beq @r
        lda #S_TECLA
        jmp sfx
@fin:   inc sst
        lda #90
        sta stm
@r:     rts
; saltos sueltos de imagen
tic:    lda gly
        bmi @no
        lda frame
        and #3
        bne @r
        jmp repon
@no:    lda RANDOM
        cmp #5
        bcs @r
        jmp salta
@r:     rts
