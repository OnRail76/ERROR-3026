; ================= variables =================
NE  = 16            ; robots
NB  = 10            ; balas enemigas
NS  = 4             ; balas de la Magnum
NDR = 22            ; dibujos por cuadro
MAXR = 160          ; recarga del escudo (cuadros)
MISB = $BB00
P0B = $BC00
P1B = $BD00
P2B = $BE00
P3B = $BF00
YOF = 56            ; fila 0 de la arena en la PMG
XOF = 48
TXT = $8C00
TBUF = $A010
CARA0 = $A100       ; las dos caras, 76 filas de 18 bytes
CARA1 = $A680
FRAS  = $AC00
GAMA  = $AF80       ; amarillos del tubo por franja
FILA  = 60
        .segment "ZEROPAGE"
; --- solo VBI
frame:  .res 1
dlix:   .res 1
vmode:  .res 1
vp:     .res 2
vp2:    .res 2
vt:     .res 4
vx:     .res 1
vy:     .res 1
mptr:   .res 2
sptr:   .res 2
sh:     .res 1
dt0:    .res 2
; --- Adam (VBI escribe, el programa lee)
px:     .res 1
pxf:    .res 1
py:     .res 1
pyf:    .res 1
pdir:   .res 1
pst:    .res 1      ; 0 vivo, 1 cayendo, 2 ausente
pinv:   .res 1      ; invulnerable (cuadros)
phit:   .res 1
shon:   .res 1      ; escudo activo (cuadros)
shrec:  .res 1      ; recarga pendiente
firet:  .res 1
paus:   .res 1
corehit:.res 1
sact:   .res NS
sx:     .res NS
sy:     .res NS
sd:     .res NS
; --- intercambio de pantalla
flip:   .res 1
fbuf:   .res 1
lastf:  .res 1
; --- programa principal
ptr:    .res 2
ptr2:   .res 2
ptr3:   .res 2
mp:     .res 2
t0:     .res 1
t1:     .res 1
t2:     .res 1
t3:     .res 1
t4:     .res 1
t5:     .res 1
bb:     .res 1      ; bufer de trabajo 0/$20
dimg:   .res 1
dx:     .res 1
dy:     .res 1
mdx:    .res 1
mdy:    .res 1
spd:    .res 1
blk:    .res 1
nx:     .res 1
nxf:    .res 1
tick:   .res 1
tgx:    .res 1
tgy:    .res 1
stl:    .res 1
sth:    .res 1
ei:     .res 1
bdir:   .res 1
        .segment "LOWBSS"
etype:  .res NE
est:    .res NE     ; 0 baliza, 1 activo, 2 explosion
etm:    .res NE
ex:     .res NE
exf:    .res NE
ey:     .res NE
eyf:    .res NE
ehp:    .res NE
evx:    .res NE
evy:    .res NE
eat:    .res NE     ; reloj de ataque
efl:    .res NE     ; destello
erep:   .res NE     ; rechazado por el escudo
edt:    .res NE     ; rodeo
emd:    .res NE     ; modo
bact:   .res NB
bx:     .res NB
bxf:    .res NB
by:     .res NB
byf:    .res NB
bvxl:   .res NB
bvxh:   .res NB
bvyl:   .res NB
bvyh:   .res NB
oL:     .res 2*NDR
oH:     .res 2*NDR
obL:    .res 2*NB
obH:    .res 2*NB
odn:    .res 2
obn:    .res 2
soy:    .res NS
sdr:    .res NS
mv_on:  .res 1
msong:  .res 1
mpL:    .res 4
mpH:    .res 4
msL:    .res 4
msH:    .res 4
mdur:   .res 4
mnot:   .res 4
mins:   .res 4
menv:   .res 4
mrL:    .res 4
mrH:    .res 4
mrf:    .res 4
mtk:    .res 1
fpL:    .res 4
fpH:    .res 4
fpri:   .res 4
bandc:  .res 12
        .segment "HIBSS"
gBK:    .res 44
g0:     .res 44
g1:     .res 44
g2:     .res 44
        .segment "MIDBSS"
MAP:    .res 420
DLA:    .res 200
DLB:    .res 200
HUD:    .res 80
BAR:    .res 40
        .segment "BSS"
wt:     .res 5
wn:     .res 5
score:  .res 3
hisc:   .res 3
lives:  .res 1
dif:    .res 1
arena:  .res 1
wave:   .res 1
gst:    .res 1
gtm:    .res 1
boss:   .res 1
bst:    .res 1
btm:    .res 1
bhp:    .res 1
btn:    .res 1
maxs:   .res 1
sint:   .res 1
stmr:   .res 1
wrr:    .res 1
wrem:   .res 1
alive:  .res 1
ndro:   .res 1
spi:    .res 1
chain:  .res 1
mult:   .res 1
hdirt:  .res 1
msgt:   .res 1
cheat:  .res 1
nxlif:  .res 1
mist:   .res 1
mix:    .res 1
mid:    .res 1
migo:   .res 1
gA:     .res 1      ; estado de compuertas: 0 abiertas,1 aviso,2 cerradas
gAt:    .res 1
gsel:   .res 1
gforce: .res 1
c0:     .res 1
c1:     .res 1
c2:     .res 1
barn:   .res 1
bard:   .res 1
walk:   .res 1
adfr:   .res 1
opy:    .res 1
osh:    .res 1
psmv:   .res 1
strig:  .res 1
esmul:  .res 1
bspd:   .res 1
exw:    .res 1
flash:  .res 1
page:   .res 1
idle:   .res 1
chst:   .res 1
ojoy:   .res 1
lagc:   .res 2
tcks:   .res 2
bns:    .res 1
rnd:    .res 1
muls:   .res 1
pad:    .res 1
adtm:   .res 1
sst:    .res 1      ; smiley del titulo: estado, reloj, columna
stm:    .res 1
scol:   .res 1
sfL:    .res 1
sfH:    .res 1
gly:    .res 1      ; banda desplazada ($FF: ninguna)
glo:    .res 1
fsel:   .res 1
ftar:   .res 1
fpr:    .res 1
ojo:    .res 1
prisa:  .res 1
byv:    .res NE
dlh:    .res 1      ; DL del modo generico
dll:    .res 1
