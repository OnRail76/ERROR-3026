; ================= robots =================
; A=x, Y=y -> A = baldosa (Z=1 libre). Conserva X
sol:    lsr a
        lsr a
        lsr a
        sta t0
        tya
        lsr a
        lsr a
        lsr a
        tay
        lda MAPAL,y
        sta mp
        lda MAPAH,y
        sta mp+1
        ldy t0
        lda (mp),y
        rts
azar:   lda RANDOM
        eor rnd
        adc tick
        sta rnd
        rts

; mueve el robot X segun mdx,mdy con velocidad A (1/64 px por tic). blk: 1 choca en x, 2 en y
emove:  ldy #0
        sty blk
        ldy mdx
        beq @rec
        ldy mdy
        beq @rec
        lsr a                   ; diagonal: 3/4
        sta t0
        lsr a
        adc t0
@rec:   sta t0
        lda #0
        sta sth
        lda t0
        asl a
        rol sth
        asl a
        rol sth
        sta stl
        lda mdx
        beq @noxj
        bmi @xn
        lda exf,x
        clc
        adc stl
        sta nxf
        lda ex,x
        adc sth
        sta nx
        lda ex,x                ; borde derecho: x+8
        clc
        adc #8
        sta t1
        lda nx
        clc
        adc #8
        bne @xt
@noxj:  jmp @nox
@xn:    lda exf,x
        sec
        sbc stl
        sta nxf
        lda ex,x
        sbc sth
        sta nx
        lda ex,x
        sta t1
        lda nx
@xt:    sta t2
        eor t1
        and #$F8
        beq @xok
        ldy ey,x
        lda t2
        jsr sol
        bne @xb
        lda ey,x
        clc
        adc #7
        tay
        lda t2
        jsr sol
        bne @xb
        lda ey,x
        clc
        adc #13
        tay
        lda t2
        jsr sol
        bne @xb
@xok:   lda nx
        sta ex,x
        lda nxf
        sta exf,x
        jmp @nox
@xb:    lda #1
        sta blk
@nox:   lda mdy
        bne @hy
        rts
@hy:    lda sth                 ; en vertical, 1,5 veces mas
        lsr a
        sta t1
        lda stl
        ror a
        clc
        adc stl
        sta stl
        lda t1
        adc sth
        sta sth
        lda mdy
        bmi @yn
        lda eyf,x
        clc
        adc stl
        sta nxf
        lda ey,x
        adc sth
        sta nx
        lda ey,x
        clc
        adc #13
        sta t1
        lda nx
        clc
        adc #13
        jmp @yt
@yn:    lda eyf,x
        sec
        sbc stl
        sta nxf
        lda ey,x
        sbc sth
        sta nx
        lda ey,x
        sta t1
        lda nx
@yt:    sta t2
        eor t1
        and #$F8
        beq @yok
        ldy t2
        lda ex,x
        jsr sol
        bne @yb
        ldy t2
        lda ex,x
        clc
        adc #8
        jsr sol
        bne @yb
@yok:   lda nx
        sta ey,x
        lda nxf
        sta eyf,x
        rts
@yb:    lda blk
        ora #2
        sta blk
        rts

; objetivo = Adam; con desvio por robot si esta lejos (para rodear)
target: lda px
        sta tgx
        lda py
        clc
        adc #2
        sta tgy
        rts
OFX:    .byte 0,24,232,0,0,36,220,12
OFY:    .byte 0,0,0,36,220,20,236,0
flank:  jsr target
        lda tick                ; a ratos rodean, a ratos van derechos
        and #$40
        beq @r
        lda prisa
        bmi @r
        jsr dist
        cmp #40
        bcc @r
        txa
        and #7
        tay
        lda tgx
        clc
        adc OFX,y
        cmp #152
        bcs @1
        sta tgx
@1:     lda tgy
        clc
        adc OFY,y
        cmp #152
        bcs @r
        sta tgy
@r:     rts
; signos hacia el objetivo
aim:    lda #0
        sta mdx
        sta mdy
        lda tgx
        sec
        sbc ex,x
        bcs @xp
        cmp #254
        bcs @y
        dec mdx
        bcc @y
@xp:    cmp #3
        bcc @y
        inc mdx
@y:     lda tgy
        sec
        sbc ey,x
        bcs @yp
        cmp #254
        bcs @r
        dec mdy
        rts
@yp:    cmp #3
        bcc @r
        inc mdy
@r:     rts
; distancia aproximada |dx| + |dy|/2 a (tgx,tgy)
dist:   lda tgy
        sec
        sbc ey,x
        bcs @1
        eor #$FF
        adc #1
@1:     lsr a
        sta t0
        lda tgx
        sec
        sbc ex,x
        bcs @2
        eor #$FF
        adc #1
@2:     clc
        adc t0
        rts
; persecucion con rodeo de obstaculos. A = velocidad
chase:  sta spd
        jsr aim
        lda edt,x
        bne @det
        jsr separa
        lda spd
        jsr emove
        lda blk
        beq @r
        lsr a
        bcs @bx
        lda mdx                 ; choca en y: rodea por x
        bne @s1
        jsr lado
@s1:    sta evx,x
        lda #0
        sta evy,x
        beq @t
@bx:    lda mdy                 ; choca en x: rodea por y
        bne @s2
        jsr lado
@s2:    sta evy,x
        lda #0
        sta evx,x
@t:     lda #110
        sta edt,x
@r:     rts
; rodeo: sigue por el lado elegido hasta que el otro eje queda libre
@det:   dec edt,x
        lda evx,x
        beq @v
        sta mdx
        lda spd
        jsr emove
        lda blk
        lsr a
        bcc @d1
        lda evx,x               ; tope: al otro lado
        eor #$FE
        sta evx,x
        lda #110
        sta edt,x
@d1:    lda blk
        and #2
        beq @fin
        rts
@v:     lda evy,x
        sta mdy
        lda spd
        jsr emove
        lda blk
        and #2
        beq @d2
        lda evy,x
        eor #$FE
        sta evy,x
        lda #110
        sta edt,x
@d2:    lda blk
        lsr a
        bcs @r2
@fin:   lda #0
        sta edt,x
@r2:    rts
lado:   txa
        lsr a
        bcs @1
        lda #1
        rts
@1:     lda #$FF
        rts
; no se pisan entre ellos: compara con dos companeros por tic
separa: lda tick
        jsr @f
        lda tick
        clc
        adc #7
@f:     sta t0
        txa
        clc
        adc t0
        and #NE-1
        sta t1
        cpx t1
        beq @r
        tay
        lda etype,y
        beq @r
        lda est,y
        cmp #1
        bne @r
        lda ex,x
        sec
        sbc ex,y
        clc
        adc #9
        cmp #19
        bcs @r
        sta t2
        lda ey,x
        sec
        sbc ey,y
        clc
        adc #13
        cmp #27
        bcs @r
        sta t3
        lda t2
        cmp #9
        lda #1
        bcs @a
        lda #$FF
@a:     sta mdx
        lda t3
        cmp #13
        lda #1
        bcs @b
        lda #$FF
@b:     sta mdy
@r:     rts

; velocidad base Y escalada por dificultad y arena: A = tabla*esmul/16
VEL:    .byte 0,48,40,34,36,24,84,18,60,66
vel:    ldy etype,x
        lda VEL,y
velA:   sta t0
        lda esmul               ; 16 = normal
        cmp #16
        beq @n
        bcs @m
        lda t0                  ; entrenamiento: 3/4
        lsr a
        lsr a
        sta t1
        lda t0
        sec
        sbc t1
        rts
@m:     lda t0                  ; experto: +25 %
        lsr a
        lsr a
        clc
        adc t0
        rts
@n:     lda t0
        rts

aNil:   rts
; ---------- pensar
AIL:    .byte <aNil,<aVig,<aInt,<aCus,<aCen,<aDis,<aBar,<aRep,<aEje,<aDro,<aIns,<aTor,<aNod
AIH:    .byte >aNil,>aVig,>aInt,>aCus,>aCen,>aDis,>aBar,>aRep,>aEje,>aDro,>aIns,>aTor,>aNod
think:  ldx #NE-1
@l:     lda etype,x
        beq @n
        stx ei
        lda efl,x
        beq @f
        dec efl,x
@f:     lda est,x
        beq @bal
        cmp #2
        beq @exp
        lda erep,x
        beq @a
        dec erep,x              ; despedido por el escudo
        lda evx,x
        sta mdx
        lda evy,x
        sta mdy
        lda #150
        jsr emove
        jmp @n1
@a:     ldy etype,x
        lda AIL,y
        sta ptr
        lda AIH,y
        sta ptr+1
        jsr @j
@n1:    ldx ei
@n:     dex
        bpl @l
        rts
@j:     jmp (ptr)
@bal:   dec etm,x
        bne @n
        lda #1
        sta est,x
        bne @n
@exp:   dec etm,x
        bne @n
        lda #0
        sta etype,x
        beq @n

aVig:   jsr flank
        jsr vel
        jmp chase
aDro:   jsr target
        jsr vel
        jmp chase
; Interceptor: ronda, avisa y se lanza en linea recta
aInt:   jsr target
        lda emd,x
        beq @ro
        cmp #1
        beq @wa
        lda evx,x               ; embestida
        sta mdx
        lda evy,x
        sta mdy
        lda #150
        jsr velA
        jsr emove
        dec eat,x
        beq @fin
        lda blk
        beq @r
@fin:   lda #0
        sta emd,x
        lda #30
        sta eat,x
@r:     rts
@wa:    lda #3
        sta efl,x
        dec eat,x
        bne @r
        jsr aim
        lda mdx
        sta evx,x
        lda mdy
        sta evy,x
        ora mdx
        beq @fin
        lda #2
        sta emd,x
        lda #22
        sta eat,x
        rts
@ro:    lda eat,x
        beq @c
        dec eat,x
        jmp @m
@c:     jsr dist
        cmp #58
        bcs @m
        lda #1
        sta emd,x
        lda #12
        sta eat,x
        lda #S_AVISO
        jmp sfx
@m:     jsr flank
        jsr vel
        jmp chase
; Custodio: gira despacio su placa frontal
aCus:   dec eat,x
        bpl @m
        lda #36
        sta eat,x
        jsr target
        jsr aim
        lda mdx
        sta emd,x               ; lado que cubre (x)
        lda mdy
        sta byv,x
@m:     jsr target
        jsr vel
        jmp chase
; Centinela: guarda la distancia, avisa y dispara
aCen:   dec eat,x
        lda eat,x
        beq @fire
        cmp #14
        bcs @mv
        lda #2
        sta efl,x
        rts
@fire:  jsr azar
        and #31
        clc
        adc #60
        sta eat,x
        jsr aim16
        jmp bfire
@mv:    lda prisa               ; el ultimo que queda no se esconde
        bpl @mv2
        jsr target
        jmp @go
@mv2:   jsr flank
        jsr dist
        cmp #60
        bcs @go
        jsr aim                 ; demasiado cerca: retrocede
        jsr neg
        jsr vel
        jmp emove
@go:    jsr vel
        jmp chase
neg:    lda #0
        sec
        sbc mdx
        sta mdx
        lda #0
        sec
        sbc mdy
        sta mdy
        rts
; Disruptor: pulso y salva radial
aDis:   dec eat,x
        lda eat,x
        beq @f
        cmp #22
        bcs @m
        cmp #21
        bne @w
        lda #S_AVISO
        jsr sfx
@w:     lda #2
        sta efl,x
        rts
@f:     lda #110
        sta eat,x
        jsr azar
        and #1
        jmp radial
@m:     jsr target
        jsr vel
        jmp chase
; salva de 8 balas, A = 0/1 giro
radial: sta bdir
        lda #S_SALVA
        jsr sfx
@l:     jsr bfire
        lda bdir
        clc
        adc #2
        sta bdir
        cmp #16
        bcc @l
        rts
; Barrendero: lineas rectas; al chocar cambia
aBar:   lda evx,x
        ora evy,x
        bne @g
@new:   jsr target
        jsr aim
        jsr azar
        lsr a
        bcc @v
        lda mdx
        bne @h
        lda #1
@h:     sta evx,x
        lda #0
        sta evy,x
        beq @g
@v:     lda mdy
        bne @h2
        lda #1
@h2:    sta evy,x
        lda #0
        sta evx,x
@g:     lda evx,x
        sta mdx
        lda evy,x
        sta mdy
        jsr vel
        jsr emove
        lda blk
        beq @r
        lda evx,x               ; gira 90 grados hacia Adam
        beq @wasy
        lda #0
        sta evx,x
        jsr target
        jsr aim
        lda mdy
        bne @s1
        jsr lado
@s1:    sta evy,x
        rts
@wasy:  sta evy,x
        jsr target
        jsr aim
        lda mdx
        bne @s2
        jsr lado
@s2:    sta evx,x
@r:     rts
; Reproductor: fabrica drones
aRep:   dec eat,x
        lda eat,x
        beq @f
        cmp #16
        bcs @m
        lda #2
        sta efl,x
        rts
@f:     lda #80
        sta eat,x
        lda ndro
        cmp #4
        bcs @r
        lda ex,x
        sta t4
        lda ey,x
        sta t5
        lda #9
        jsr nace
        bcs @r
        lda #1                  ; sale activo
        sta est,y
        lda #S_BALIZA
        jmp sfx
@m:     jsr flank
        jsr vel
        jmp chase
@r:     rts
; Ejecutor: pausa, calcula adonde va Adam y se lanza
aEje:   lda emd,x
        beq @av
        lda evx,x
        sta mdx
        lda evy,x
        sta mdy
        lda #130
        jsr velA
        jsr emove
        dec eat,x
        bne @r
        lda #0
        sta emd,x
        lda #40
        sta eat,x
@r:     rts
@av:    dec eat,x
        beq @go
        lda eat,x
        cmp #13
        bcs @m
        lda #2
        sta efl,x
        rts
@go:    jsr target
        ldy pdir
        lda walk
        beq @s
        lda tgx
        clc
        adc ANX,y
        sta tgx
        lda tgy
        clc
        adc ANY,y
        sta tgy
@s:     jsr aim
        lda mdx
        sta evx,x
        lda mdy
        sta evy,x
        lda #1
        sta emd,x
        lda #26
        sta eat,x
        rts
@m:     jsr target
        lda #44
        jsr velA
        jmp chase
ANX:    .byte 0,18,26,18,0,238,230,238
ANY:    .byte 216,228,0,28,40,28,0,228

; ---------- balas enemigas
; direccion 0-15 desde el robot X hacia Adam -> bdir
aim16:  lda #0
        sta t2                  ; bit0: izquierda, bit1: arriba
        lda px
        clc
        adc #5
        sec
        sbc ex,x
        bcc @xa
        sbc #4
        bcs @xb
@xa:    clc
        adc #4
        bcs @x0
        sbc #3                  ; (C=0: resta 4)
        eor #$FF
        clc
        adc #1
        inc t2
        bne @xb
@x0:    lda #0
@xb:    sta t0
        lda py
        clc
        adc #8
        sec
        sbc ey,x
        bcc @ya
        sbc #7
        bcs @yb
        lda #0
        beq @yb
@ya:    eor #$FF
        clc
        adc #8
        pha
        lda t2
        ora #2
        sta t2
        pla
@yb:    lsr a                   ; dy*5/8
        sta t1
        lsr a
        lsr a
        adc t1
        sta t1
        lsr t0                  ; a medias, para no desbordar
        lsr t1
        lda t1                  ; 5b < a ?
        asl a
        asl a
        clc
        adc t1
        bcs @c1
        cmp t0
        bcs @c1
        lda #0
        beq @q
@c1:    lda t0                  ; 3b < 2a ?
        asl a
        sta t3
        lda t1
        asl a
        clc
        adc t1
        cmp t3
        bcs @c2
        lda #1
        bne @q
@c2:    lda t1                  ; 3a >= 2b ?
        asl a
        sta t3
        lda t0
        asl a
        clc
        adc t0
        cmp t3
        bcc @c3
        lda #2
        bne @q
@c3:    lda t0
        asl a
        asl a
        clc
        adc t0
        cmp t1
        bcc @c4
        lda #3
        bne @q
@c4:    lda #4
@q:     sta t0
        lda t2
        beq @q0
        cmp #1
        beq @q1
        cmp #2
        beq @q2
        lda t0
        clc
        adc #8
        bne @s
@q1:    lda #8
        sec
        sbc t0
        jmp @s
@q2:    lda #16
        sec
        sbc t0
        and #15
        jmp @s
@q0:    lda t0
@s:     sta bdir
        rts
; bala desde el robot X en direccion bdir. Conserva X
bfire:  ldy #NB-1
@l:     lda bact,y
        beq @ok
        dey
        bpl @l
        rts
@ok:    lda #1
        sta bact,y
        lda ex,x
        clc
        adc #3
        sta bx,y
        lda ey,x
        clc
        adc #4
        sta by,y
        lda #128
        sta bxf,y
        sta byf,y
        stx t3
        lda bdir
        and #15
        ora bspd
        tax
        lda BVXL,x
        sta bvxl,y
        lda BVXH,x
        sta bvxh,y
        lda BVYL,x
        sta bvyl,y
        lda BVYH,x
        sta bvyh,y
        ldx t3
        lda #S_BALA
        jmp sfx
bullets:
        ldx #NB-1
@l:     lda bact,x
        beq @n
        lda bxf,x
        clc
        adc bvxl,x
        sta bxf,x
        lda bx,x
        adc bvxh,x
        sta bx,x
        lda byf,x
        clc
        adc bvyl,x
        sta byf,x
        lda by,x
        adc bvyh,x
        sta by,x
        tay
        lda bx,x
        jsr sol
        bne @k
        ldy by,x
        lda bx,x
        clc
        adc #4                  ; una de margen: borra dos bytes
        jsr sol
        bne @k
        lda by,x
        clc
        adc #5
        tay
        lda bx,x
        jsr sol
        bne @k
        lda by,x
        clc
        adc #5
        tay
        lda bx,x
        clc
        adc #4                  ; una de margen: borra dos bytes
        jsr sol
        beq @n
@k:     lda #0
        sta bact,x
@n:     dex
        bpl @l
        rts
bclear: ldx #NB-1
        lda #0
@l:     sta bact,x
        dex
        bpl @l
        rts

; ---------- nacer. A = tipo, (t4,t5) = sitio. C=1 si no hay hueco; Y = robot. Conserva X
HP:     .byte 0,1,1,4,2,3,2,6,3,1,40,9,10
RELJ:   .byte 0,0,20,0,50,60,0,40,44,0,60,0,0
nace:   sta t0
        ldy #NE-1
@l:     lda etype,y
        beq @ok
        dey
        bpl @l
        sec
        rts
@ok:    lda t0
        sta etype,y
        lda #0
        sta est,y
        sta exf,y
        sta eyf,y
        sta evx,y
        sta evy,y
        sta efl,y
        sta erep,y
        sta edt,y
        sta emd,y
        sta byv,y
        lda t4
        sta ex,y
        lda t5
        sta ey,y
        lda #24
        sta etm,y
        stx t1
        ldx t0
        lda HP,x
        sta ehp,y
        lda RELJ,x
        sta eat,y
        ldx t1
        clc
        rts

; ---------- impactos de la Magnum
hits:   ldx #NS-1
@s:     lda sact,x
        beq @ns
        stx t5
        ldy #NE-1
@e:     lda etype,y
        beq @ne
        lda est,y
        cmp #1
        bne @ne
        lda etype,y
        cmp #10
        beq @big
        lda sy,x
        clc
        adc #6
        sec
        sbc ey,y
        cmp #20
        bcs @ne
        lda sx,x
        clc
        adc #3
        sec
        sbc ex,y
        cmp #13
        bcs @ne
        bcc @hit
@big:   lda sy,x
        clc
        adc #4
        sec
        sbc ey,y
        cmp #30
        bcs @ne
        lda sx,x
        clc
        adc #2
        sec
        sbc ex,y
        cmp #20
        bcs @ne
@hit:   lda #0
        sta sact,x
        tya
        tax
        jsr golpe
        ldx t5
        jmp @ns
@ne:    dey
        bpl @e
@ns:    dex
        bpl @s
        rts
DSX:    .byte 0,1,1,1,0,255,255,255
DSY:    .byte 255,255,0,1,1,1,0,255
; robot X alcanzado por la bala t5
golpe:  lda etype,x
        cmp #3
        bne @one
        ldy t5                  ; Custodio: de frente quita 1; de lado o detras, 3
        lda sd,y
        tay
        lda DSX,y
        clc
        adc emd,x               ; bala contra la placa: suma 0 en su eje
        bne @lat
        lda DSY,y
        clc
        adc byv,x
        bne @lat
@one:   dec ehp,x
        jmp @chk
@lat:   lda ehp,x
        sec
        sbc #3
        sta ehp,x
@chk:   lda ehp,x
        beq kill
        bmi kill
        lda #3
        sta efl,x
        lda #S_TOQUE
        jmp sfx
PTS:    .byte 0,$05,$10,$20,$15,$25,$15,$40,$30,$02,0,$50,$50     ; decenas (BCD)
SFK:    .byte 0,S_EXP1,S_EXP1,S_EXP3,S_EXP2,S_EXP2,S_EXP1,S_EXP3,S_EXP3,S_EXP2,S_JEFE,S_EXP3,S_EXP3
kill:   lda etype,x
        cmp #10
        bne @k
        jmp inskill
@k:     tay
        lda SFK,y
        jsr sfx
        lda PTS,y
        jsr addpts
        lda #2
        sta est,x
        lda #11
        sta etm,x
        cpy #9                  ; los drones no suman a la cadena
        beq @r
        inc chain
        lda chain
        cmp #12
        bcc @r
        lda #0
        sta chain
        lda mult
        cmp #5
        bcs @r
        inc mult
        inc hdirt
@r:     rts
; A = decenas en BCD, por el multiplicador
addpts: sta t0
        lda mult
        sta t1
        sed
@l:
        lda t0                  ; t0 son decenas: se reparten en dos bytes
        asl a
        asl a
        asl a
        asl a
        clc
        adc score+2
        sta score+2
        php
        lda t0
        lsr a
        lsr a
        lsr a
        lsr a
        plp
        adc score+1
        sta score+1
        lda score
        adc #0
        sta score
        dec t1
        bne @l
        cld
        inc hdirt
        lda score               ; vida extra cada 30000
        cmp nxlif
        bcc @r
        sed
        lda nxlif
        clc
        adc #3
        sta nxlif
        cld
        lda lives
        cmp #6
        bcs @r
        inc lives
        lda #S_VIDA
        jsr sfx
        txa
        pha
        tya
        pha
        lda #8
        jsr msg
        pla
        tay
        pla
        tax
@r:     rts

; ---------- Adam contra robots y balas
adamhit:
        lda pst
        beq @go
        rts
@go:    ldx #NE-1
@l:     lda etype,x
        beq @n
        lda est,x
        cmp #1
        bne @n
        lda shon                ; recien levantado tambien los aparta
        ora pinv
        bne @sh
        lda etype,x
        cmp #10
        beq @big
        lda px
        clc
        adc #5+2                ; (px+5)-(ex+4)+6 < 13
        sec
        sbc ex,x
        cmp #12
        bcs @n
        lda py
        clc
        adc #13
        sec
        sbc ey,x
        cmp #23
        bcs @n
        bcc @hit
@big:   lda px
        clc
        adc #6
        sec
        sbc ex,x
        cmp #20
        bcs @n
        lda py
        clc
        adc #12
        sec
        sbc ey,x
        cmp #34
        bcs @n
@hit:   jsr dano
@n:     dex
        bpl @l
        jmp @bul
@sh:    ; escudo: rechaza
        lda px
        clc
        adc #13
        sec
        sbc ex,x
        cmp #26
        bcs @n
        lda py
        clc
        adc #20
        sec
        sbc ey,x
        cmp #38
        bcs @n
        lda etype,x
        cmp #10
        bcs @n                  ; las maquinas grandes no se mueven
        stx ei
        jsr target
        jsr aim
        jsr neg
        lda mdx
        ora mdy
        bne @m
        inc mdx
@m:     lda mdx
        sta evx,x
        lda mdy
        sta evy,x
        lda erep,x
        bne @m2
        lda shon
        beq @m2
        lda #S_TOQUE
        jsr sfx
@m2:    lda #9
        sta erep,x
        jmp @n
@bul:   ldx #NB-1
@b:     lda bact,x
        beq @bn
        lda shon
        bne @bs
        lda px                  ; (px+5)-(bx+2) en -4..4
        clc
        adc #7
        sec
        sbc bx,x
        cmp #9
        bcs @bn
        lda py                  ; (py+8)-(by+3) en -8..8
        clc
        adc #13
        sec
        sbc by,x
        cmp #17
        bcs @bn
        lda #0
        sta bact,x
        jsr dano
        jmp @bn
@bs:    lda px
        clc
        adc #13
        sec
        sbc bx,x
        cmp #21
        bcs @bn
        lda py
        clc
        adc #19
        sec
        sbc by,x
        cmp #33
        bcs @bn
        lda #0
        sta bact,x
        lda #S_TOQUE
        jsr sfx
        lda #1
        jsr addpts
@bn:    dex
        bpl @b
        lda phit
        beq @rr
        lda #0
        sta phit
        lda shon
        bne @rr
        jmp dano
@rr:    rts
dano:   lda pinv
        ora cheat
        ora pst
        bne @r
        lda gst
        cmp #4
        bcs @r
        lda #1
        sta pst
        lda #50
        sta adtm
        lda #0
        sta chain
        lda #1
        sta mult
        inc hdirt
        lda #S_MUERTE
        jmp sfx
@r:     rts
