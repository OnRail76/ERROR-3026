#!/usr/bin/env python3
"""ERROR 3026 - genera src/data.s: sprites, Adam, escudo, arenas, titulo, textos, oleadas y musica."""
import sys,os,math
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path[:0]=[R+'/gfx',R+'/tools']
import numpy as np
import sprites as SP, arenas as AR, font as F, musica as MU
out=[]
def lab(n,b,com=''):
    out.append(f'{n}:'+(f'   ; {com}' if com else ''))
    b=list(b)
    for i in range(0,len(b),24): out.append('  .byte '+','.join(str(int(x)&255) for x in b[i:i+24]))
def eq(n,v): out.append(f'{n} = {v}')
def words(n,l):
    out.append(n+'L:\n  .byte '+','.join(f'<({x})' for x in l)); out.append(n+'H:\n  .byte '+','.join(f'>({x})' for x in l))
# ---- fuente (alineada a 1 KB)
out.append('.segment "FONT"'); lab('FONT',F.font_bytes()[:512]); out.append('.segment "RODATA"')
# ---- robots: tabla por posicion (42 bytes) x imagen
NI=len(SP.ORDER); eq('NIMG',NI)
V={'.':0,'A':1,'G':2,'R':3}
pk=[[] for _ in range(42)]
for n in SP.ORDER:
    for r,l in enumerate(SP.S[n]):
        v=0
        for ch in l: v=v<<2|V[ch]
        v<<=6
        for c in range(3): pk[r*3+c].append(v>>(16-8*c)&255)
out.append('.segment "HID"');lab('SPRPK',[x for k in pk for x in k]);out.append('.segment "RODATA"')
for i,n in enumerate(SP.ORDER): eq('I_'+n,i)
# colocacion de las 42 tablas expandidas (NIMG*4 bytes) en huecos de RAM
sz=NI*4; ad=[]
for a,b in ((0x0700,0x2000),(0x9A50,0xA010)):
    while a+sz<=b and len(ad)<42: ad.append(a); a+=sz
assert len(ad)==42 and a<=0x9C40,len(ad)
for i,a in enumerate(ad): eq(f'T{i}',f'${a:04X}')
words('TADR',[f'${a:04X}' for a in ad])
# ---- balas enemigas 4x6, 2 fases, 4 desplazamientos
bul=[['.RR.','RGGR','RGGR','RGGR','RGGR','.RR.'],['.GG.','GRRG','GRRG','GRRG','GRRG','.GG.']]
for r in range(6):
    for c in range(2):
        o=[]
        for g in bul:
            v=0
            for ch in g[r]: v=v<<2|V[ch]
            for s in range(4): o.append(((v<<8)>>(2*s))>>(8-8*c)&255)
        lab(f'B{r*2+c}',o)
# ---- Adam
dirs=['N','NE','E','SE','S','SO','O','NO']; o0=[];o1=[];of=[]
for d in dirs:
    mn={'N':1,'S':1,'NE':2,'E':2,'SE':2,'NO':0,'O':0,'SO':0}[d]; of.append(mn)
    for k in '012':
        for l in SP.A[d+k]:
            a=b=0
            for i in range(8):
                ch=l[mn+i] if mn+i<10 else '.'
                a=a<<1|(ch in 'WF'); b=b<<1|(ch in 'RF')
            o0.append(a);o1.append(b)
        while len(o0)%17: raise 1
lab('ADP0',o0);lab('ADP1',o1);lab('ADOF',of)
words('ADW',[f'ADP0+{i*17}' for i in range(24)]);words('ADR',[f'ADP1+{i*17}' for i in range(24)])
# ---- escudo 16x25, 4 fases giratorias
for part in (0,1):
    o=[]
    for f in range(4):
        for y in range(25):
            b=0
            for x in range(8):
                X=x+8*part; r=math.hypot((X+.5-8)/8,(y+.5-12.5)/12.5); an=(math.atan2((y-12)/12.5,(X-7.5)/8)/(2*math.pi)*8+f/4)%1
                b=b<<1|(0.82<r<=1.03 and (an<.72))
            o.append(b)
    lab(f'ESC{part}',o)
lab('ESCI',[0,25,50,75])
# ---- velocidades de Adam (8.8 por cuadro) y de sus balas
def w8(v): v=int(round(v*256))&0xFFFF; return v&255,v>>8
u=[(0,-1),(.72,-.72),(1,0),(.72,.72),(0,1),(-.72,.72),(-1,0),(-.72,-.72)]
XS,YS=1.05,1.6
for n,i,s in (('AVX',0,XS),('AVY',1,YS)):
    p=[w8(q[i]*s) for q in u]; lab(n+'L',[a for a,_ in p]);lab(n+'H',[b for _,b in p])
lab('SVX',[0,3,4,3,0,-3,-4,-3]);lab('SVY',[-6,-5,0,5,6,5,0,-5])
# nacimiento de la bala: tras su primer paso queda justo en la boca del canon de cada postura
lab('SOX',[6,6,6,7,7,1,0,2]);lab('SOY',[0,0,3,3,5,3,3,0])
pat={'v':[1]*6,'h':[0,0,3,3,0,0],'d':[0,2,2,1,1,0],'u':[0,1,1,2,2,0]}
pat['F']=[0,3,3,3,3,0]                       # fogonazo
lab('SPAT',[x*0x55 for k in 'vuhdvuhdF' for x in pat[k]])
lab('SANC',[0,0,0x55,0,0,0,0x55,0]);lab('SPI',[i*6 for i in range(8)])
lab('JDIR',[255]*5+[3,1,2,255,5,7,6,255,4,0,255])
# ---- balas enemigas: 16 direcciones x 3 velocidades (px por tic)
vx=[];vy=[]
for sp in (1.25,1.7,2.2):
    for k in range(16):
        a=k*math.pi/8; vx.append(w8(sp*math.cos(a)));vy.append(w8(sp*1.6*math.sin(a)))
lab('BVXL',[a for a,_ in vx]);lab('BVXH',[b for _,b in vx]);lab('BVYL',[a for a,_ in vy]);lab('BVYH',[b for _,b in vy])
# ---- filas de pantalla y del mapa
SCR=0x8010; eq('SCR0',f'${SCR:04X}'); eq('SCR1',f'${SCR+0x2000:04X}')
lab('ROWL',[(SCR+40*y)&255 for y in range(168)]);lab('ROWH',[(SCR+40*y)>>8 for y in range(168)])
words('MAPA',[f'MAP+{20*y}' for y in range(21)])
# ---- baldosas y arenas
tiles={bytes(16):0}; order=[bytes(16)]; cls=[[],[],[]]
def tl(c,r,k):
    b=c[r*8:r*8+8,k*8:k*8+8]; return bytes(int(b[y,x]<<6|b[y,x+1]<<4|b[y,x+2]<<2|b[y,x+3]) for y in range(8) for x in (0,4))
A=[f() for f in AR.TODAS]
sol=[];let=[];nuc=[]
def add(l,t):
    if any(t) and t not in l: l.append(t)
for c,D in A:
    for r in range(21):
        for k in range(20): add(sol,tl(c,r,k))
for c,D in A:
    for v,(on,wa,cl) in D.items():
        for r in range(21):
            for k in range(20):
                a,b=tl(c,r,k),tl(on,r,k)
                if a!=b: add({'solido':sol,'letal':let,'nucleo':nuc}[cl],b)
                if wa is not None and tl(wa,r,k)!=a: add(sol,tl(wa,r,k))
sol=[t for t in sol if t not in let and t not in nuc]
order=[bytes(16)]+sol+let+nuc; assert len(order)<=256; ID={t:i for i,t in enumerate(order)}
eq('T_LETAL',1+len(sol));eq('T_NUC',1+len(sol)+len(let))
lab('TILES',[x for t in order for x in t],f'{len(order)} baldosas')
maps=[]
for i,(c,D) in enumerate(A):
    m=[ID[tl(c,r,k)] for r in range(21) for k in range(20)]; maps.append(m)
    o=[];j=0
    while j<420:
        n=1
        while j+n<420 and m[j+n]==m[j] and n<255:n+=1
        o+=[n,m[j]];j+=n
    lab(f'MAP{i}',o+[0])
words('MAPS',[f'MAP{i}' for i in range(6)])
# compuertas / nucleo: col, fila, puesta, quitada, aviso ... 255
names=[]
for i,(c,D) in enumerate(A[:5]):
    for v in 'ABC':
        if v in D:
            on,wa,cl=D[v];o=[]
            for r in range(21):
                for k in range(20):
                    a,b=ID[tl(c,r,k)],ID[tl(on,r,k)]
                    if a!=b: o+=[k,r,b,a,ID[tl(wa,r,k)] if wa is not None else a]
            lab(f'DIF{i}{v}',o+[255]); names.append(f'DIF{i}{v}')
        else: names.append('DIFNO')
lab('DIFNO',[255]); words('DIFS',names)
lab('CPF0',[p[0] for p in AR.PAL]);lab('CPF1',[p[1] for p in AR.PAL]);lab('CPF2',[p[2] for p in AR.PAL])
lab('SUELO',[x for p in AR.PAL for x in (p[3]+[0]*5)])
# puntos de llegada de robots (libres en cada arena) y salida de Adam
start=[(75,88),(75,82),(75,92),(46,92),(75,92)]
cand=[(12,14),(75,12),(138,14),(12,75),(138,82),(12,140),(138,140),(40,10),(110,10),(75,141),(108,140),(40,140),(12,46),(138,46),(12,108),(138,112),(56,60),(94,60),(60,136),(92,124)]
def libre(m,x,y,w,h): return all(m[(yy//8)*20+xx//8]==0 for xx in range(x,x+w) for yy in range(y,y+h))
pts=[]
for i in range(5):
    m=list(maps[i])
    for v,(on,wa,cl) in A[i][1].items():
        for r in range(21):
            for k in range(20):
                if cl!='nucleo' and tl(on,r,k)!=tl(A[i][0],r,k): m[r*20+k]=1
    ok=[p for p in cand if libre(m,*p,9,14)]
    assert len(ok)>=12,(i,len(ok)); pts+=ok[:12]
    assert libre(m,start[i][0],start[i][1],10,17),i
lab('PTX',[p[0] for p in pts]);lab('PTY',[p[1] for p in pts])
lab('INIX',[p[0] for p in start]);lab('INIY',[p[1] for p in start])
MICHIY=[144,141,136,144-0,144];
for i in range(5):
    for y in (MICHIY[i],128,64,104,96,60,88,24,144,70):
        if libre(maps[i],8,y,144,14) and all(not any(on[y:y+14,8:152].flatten()) for v,(on,wa,cl) in A[i][1].items()): MICHIY[i]=y;break
    else: raise SystemExit('Michi sin pasillo en %d'%i)
lab('MIY',MICHIY+[124])
# torretas del Rector (arena 3) y nodos (arenas 4 y 5)
tor=[(24,72),(127,72),(44,130),(107,130),(48,16),(103,16)]
nod4=[(48,82),(103,82),(48,106),(103,106)]; nod5=[(36,84),(115,84),(36,124),(115,124)]
for l,m in ((tor,2),(nod4,3),(nod5,4)):
    for x,y in l:
        if not libre(maps[m],x,y,9,14): raise SystemExit(('fijo tapado',m,x,y))
for n,l in (('TOR',tor),('NO4',nod4),('NO5',nod5)): lab(n+'X',[p[0] for p in l]);lab(n+'Y',[p[1] for p in l])
# ---- oleadas: simultaneos, intervalo (tics), [tipo, cuantos]..., 0. Jefe: 0x80|n, simultaneos, intervalo, pares, 0
VIG,INT,CUS,CEN,DIS,BAR,REP,EJE,DRO=range(1,10)
W=[[(4,30,[VIG,8]),(5,24,[VIG,12]),(6,22,[VIG,10,INT,4]),(7,20,[VIG,11,INT,5,REP,1])],
   [(7,22,[VIG,8,CEN,4]),(8,20,[VIG,9,INT,6,CEN,3]),(9,20,[CEN,5,BAR,4,VIG,7]),(0x81,5,40,[DRO,99])],
   [(8,22,[VIG,9,CUS,4]),(9,22,[CUS,5,CEN,4,DIS,1]),(10,20,[INT,8,CUS,4,DIS,2,VIG,4]),(0x82,4,60,[VIG,99,DRO,99])],
   [(9,18,[BAR,6,DRO,10]),(10,18,[REP,2,INT,7,VIG,8]),(10,18,[BAR,5,DIS,2,CEN,4,CUS,4]),(0x83,5,50,[VIG,99,INT,99])],
   [(9,18,[EJE,4,VIG,10]),(10,18,[EJE,4,DIS,2,REP,1,INT,8]),(11,16,[CUS,4,BAR,4,CEN,4,EJE,3,INT,6]),(0x84,4,55,[VIG,99,EJE,99])]]
nm=[]
for i,a in enumerate(W):
    for j,w in enumerate(a): lab(f'OL{i}{j}',list(w[:-1])+w[-1]+[0]); nm.append(f'OL{i}{j}')
words('OLS',nm)
# ---- textos: [pos lo, pos hi, codigos, 255]..., 255,255
P={'cab':(0,20),'g1':(20,20),'g2':(40,20)}
for i in range(6): P[f'l{i}']=(60+40*i,40)
def linea(k,t,col=0):
    p,w=P[k]; assert len(t)<=w,(t,len(t)); p+=(w-len(t))//2
    return [p&255,p>>8]+F.text(t,color=col)+[255]
ROJO,AMB,BLA=2,1,0
def cab(): 
    p,w=P['cab']; return [p+5,0]+F.text('ERROR ',color=0)+F.text('3026',color=2)+[255]
def ficha(n,g1,g2,ls,pie=None,c=None):
    o=(c or cab())+linea('g1',g1,1)+linea('g2',g2,1)+[255,254]
    for i,l in enumerate(ls):
        if l:o+=linea(f'l{i}',l)
    if pie:o+=linea('l5',pie)
    lab(n,o+[255,255])
out.append('.segment "HID"')
E_=[['CIUDADANO HARLOCK:','SU LIBERTAD NO ESTÁ AUTORIZADA.','VUELVA A SU JARDÍN Y SONRÍA.'],
    ['SU FELICIDAD ES OBLIGATORIA.','NUESTRO INSPECTOR DE MORAL','LE ATENDERÁ EN BREVE.'],
    ['POR SU SEGURIDAD, DETENGA SU CORAZÓN.','NO TOQUE LOS CAMPOS ROJOS:','ESTÁN AHÍ POR SU BIEN.'],
    ['HAY RETRASOS EN SU EVASIÓN DE HOY.','DISCULPE LAS MOLESTIAS','Y NO SE APOYE EN LAS COMPUERTAS.'],
    ['DISFRUTE DE SU ÚLTIMO DÍA FELIZ.','EN EL AÑO 3026,','SER HUMANO ES UN ERROR.']]
for i,(a,b) in enumerate(AR.NOMBRES): ficha(f'FI{i}',a,b,['☺ EDÉN INFORMA ☺']+['']*0+E_[i],f'ARENA {i+1} DE 5')
ficha('FI5','AÑO 3026','EL PARAÍSO',['LA RED EDÉN CUIDA DE TODOS Y DECLARA','QUE LA IMPERFECCIÓN HUMANA ES UN ERROR.','ADAM HARLOCK NO ESTÁ DE ACUERDO','Y CONSERVA LA ÚLTIMA ARMA ANALÓGICA:','LA MÁGNUM 2099.'])
ficha('FI6','CÓMO','SOBREVIVIR',['JOYSTICK: MUEVE A ADAM. LA MÁGNUM','DISPARA SOLA HACIA DONDE CAMINA.','FIRE: ESCUDO BREVE. DESPUÉS, RECARGA.','CADENA DE BAJAS SIN DAÑO: HASTA ×5','NO PERMANEZCA INMÓVIL.'])
go=[P['cab'][0]+5,0]+F.text('GAME OVER',color=2)+[255]
ficha('FI7','SU EXISTENCIA','HA SIDO CANCELADA',['','PUNTOS 000000','','RÉCORD 000000'],None,go)
ficha('FI8','TONY C. WARE','2026',['ADAM HARLOCK ES LIBRE.','PUNTOS 000000','','RÉCORD 000000','','CON MICHI EN EL PAPEL DE MICHI'])
out.append('.segment "RODATA"')
words('FIS',[f'FI{i}' for i in range(9)])
eq('PPUN',60+40+(40-13)//2+7);eq('PREC',60+120+(40-13)//2+7)
# frases del titulo: [cara amable, cara de verdad]
FRASES=[('VELAMOS POR TU FELICIDAD...', 'AUNQUE DEBAMOS MATARTE.'),
  ('TU SEGURIDAD ES NUESTRA PRIORIDAD...', 'TU VIDA, NO TANTO.'),
  ('SONRÍE, CIUDADANO...', 'ES OBLIGATORIO.'),
  ('NUNCA ESTARÁS SOLO...', 'SIEMPRE TE ESTAMOS MIRANDO.'),
  ('AQUÍ NADIE ESTÁ TRISTE...', 'YA NO QUEDA NADIE TRISTE.'),
  ('EN EDÉN NADIE ENVEJECE...', 'NOS ENCARGAMOS ANTES.'),
  ('TODOS SOMOS IGUALES...', 'TÚ ERES UN ERROR.'),
  ('PUEDES IRTE CUANDO QUIERAS...', 'NADIE HA LLEGADO A LA PUERTA.')]
M=['','OLEADA  ','ARENA SUPERADA','INSPECTOR DE MORAL','RECTOR DE CONDUCTA','CORAZÓN ADMINISTRATIVO','EDÉN','MICHI +1000','VIDA EXTRA','PAUSA','¡NÚCLEO EXPUESTO!',
   'CIUDADANO: SU FELICIDAD ES OBLIGATORIA','POR SU SEGURIDAD, NO SE MUEVA','LA DESOBEDIENCIA ES UNA ENFERMEDAD','SONRÍA: LE ESTAMOS CORRIGIENDO','SER HUMANO ES UN ERROR','SU EXPEDIENTE SERÁ BORRADO','GRACIAS POR SU COLABORACIÓN','MICHI ESTÁ EN LA ARENA','EDÉN HA DEJADO DE FUNCIONAR','EL CIELO ERA DE VERDAD','LOS EMISORES SE HAN REPARADO']
M=[('☺ '+t if 11<=i<=17 else t) for i,t in enumerate(M)]
for i,t in enumerate(M): u=t.center(40); k=len(u)-len(u.lstrip()) if t.strip() else 0; lab(f'MS{i}',[k]+F.text(u[k:].rstrip())+[255]); 
words('MSS',[f'MS{i}' for i in range(len(M))]); eq('OLNUM',M[1].center(40).index('A  ')+2)
assert len(F.text(' 000000   ×1   ☻      ARENA 1-1  000000 '))==40
lab('HUDT',F.text(' 000000   ×1   ☻      ARENA 1-1  000000 '))
p='◂ ENTRENAMIENTO ▸    RÉCORD 000000'.center(40); out.append('.segment "HID"'); lab('TITT',[0]*40+F.text('PULSE FIRE PARA DESPERTAR'.center(40))+F.text(p)+F.text('2026  TONY C. WARE'.center(40))); out.append('.segment "RODATA"')
eq('TDIF',80+p.index('E'));eq('TREC',80+p.index('0'))
lab('DF0',F.text('ENTRENAMIENTO   NORMAL       EXPERTO   '))
eq('C_0',F.CODE['0']);eq('C_VIDA',F.CODE['☻'])
cat=['VIGILANTE','INTERCEPTOR','CUSTODIO','CENTINELA','DISRUPTOR','BARRENDERO','REPRODUCTOR','EJECUTOR']
pre=['REPL-01','REPL-02','REPL-03','COMP-04','COMP-05','COMP-06','COMP-07','REPL-08']
lab('CATT',[x for a,b in zip(pre,cat) for x in F.text(f'{b:<16}')[:16]]); lab('CATP',[x for a in pre for x in F.text(a)])
lab('CATH',F.text('EL CATÁLOGO DE LA FELICIDAD'.center(40)))
# ---- titulo
import titulo
idx,pal=titulo.get()
import atpic; b=atpic.tobytes(idx); assert len(b)==152*40
def rle(b):        # n<128: n literales; n>=128: repetir n-125 veces; 0 fin
    o=[];i=0;lit=[]
    def fl():
        nonlocal lit
        while lit: o.append(min(127,len(lit)));o.extend(lit[:127]);lit=lit[127:]
    while i<len(b):
        n=1
        while i+n<len(b) and b[i+n]==b[i] and n<130:n+=1
        if n>=3: fl();o.extend((n+125,b[i]));i+=n
        else: lit.append(b[i]);i+=1
    fl();return o+[0]
out.append('.segment "HID"')
z=rle(b); lab('TITZ',z,f'titulo {len(b)} -> {len(z)}')
m=titulo.mala; m=[int(m[y,x]<<6|m[y,x+1]<<4|m[y,x+2]<<2|m[y,x+3]) for y in range(76) for x in range(0,72,4)]; lab('CARZ',rle(m))
for j in range(4): lab(f'TIP{j}',[p[j] for p in pal]+[[0,0,0x0E,0xB0][j],[0,0,0x0E,0][j]])
fr=[]
for a_ in FRASES:
    for t in a_: assert len(t)<=38,t; fr+=[(40-len(t))//2]+F.text(t)+[255]
out.append('.segment "RODATA"'); lab('FRAZ',fr+[254]); assert len(fr)<760
out.append('.segment "RODATA"')
# ---- musica
lab('MICT',[v[0] for v in MU.INS.values()]);lab('MIEN',[x for v in MU.INS.values() for x in v[1]])
vn=[]
for k,(t,vs) in MU.T.items():
    for q,v in enumerate(vs): lab(f'MV_{k}{q}',v); vn.append(f'MV_{k}{q}')
words('MVS',vn);lab('MTEM',[t for t,_ in MU.T.values()])
for i,k in enumerate(MU.T): eq('M_'+k,i)
# ---- efectos: canal, prioridad, [audf, audc]..., 0,0
def fx(n,ch,pr,seq): lab('FX_'+n,[ch,pr]+[x for p in seq for x in p]+[0,0]); FX.append(n)
FX=[]
fx('TIRO',0,1,[(20,0x86),(40,0x45),(70,0x43),(110,0x42)])
fx('ESCUDO',1,5,[(60-i*2,0xA0|max(2,8-i//3)) for i in range(20)])
fx('LISTO',1,4,[(50,0xA6),(50,0xA5),(37,0xA7),(37,0xA6),(37,0xA4),(37,0xA2)])
fx('EXP1',3,3,[(30+i*9,0x80|max(1,10-i)) for i in range(10)])
fx('EXP2',3,3,[(12+i*4,0x80|max(1,10-i)) if i%2 else (90-i*3,0xA0|max(1,8-i)) for i in range(11)])
fx('EXP3',3,4,[(60+i*10,0x00|max(1,13-i*2//3)) for i in range(18)])
fx('JEFE',3,8,[(20+(i*37)%120,(0x80 if i%3 else 0x00)|max(2,15-i//6)) for i in range(76)])
fx('MUERTE',2,9,[(30+i*4,0xA0|max(1,12-i//4)) if i%2 else (20+i*3,0x80|max(1,10-i//4)) for i in range(44)])
fx('TOQUE',3,2,[(6,0xA8),(9,0xA6),(6,0xA3)])
fx('AVISO',2,3,[(90,0xA5),(90,0xA5),(60,0xA5),(60,0xA4),(90,0xA3)])
fx('BALA',2,4,[(30,0xC6),(40,0xC6),(55,0xC5),(75,0xC4),(100,0xC3)])
fx('BALIZA',2,2,[(200,0xA2),(150,0xA3),(110,0xA3),(80,0xA2)])
fx('MICHI',1,8,[(70-i if i<14 else 56+(i-14)*2,0xA0|(4+min(i,5) if i<20 else max(1,28-i))) for i in range(28)])
fx('VIDA',1,9,[([72,57,47,35][i//5],0xA8-(i%5)) for i in range(20)])
fx('TECLA',3,1,[(40,0x83),(30,0x81)])
fx('PUERTA',2,5,[(140-i*6,0xC6) for i in range(14)])
fx('GLITCH',3,6,[((i*53+17)%90,(0x80 if i%3 else 0x20)|[9,7,8,5,3][i%5]) for i in range(16)])
fx('SALVA',2,5,[(120-i*8,0xC0|(8-i//2)) for i in range(12)])
words('FXS',['FX_'+n for n in FX])
for i,n in enumerate(FX): eq('S_'+n,i)
open(R+'/src/data.s','w').write('; generado por tools/gen.py: no editar\n'+'\n'.join(out)+'\n')
print('baldosas',len(order),'titulo',len(z),'imagenes',NI)
