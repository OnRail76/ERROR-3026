"""ERROR 3026 - las cinco arenas y el final. Lienzo 168x160 (indices 0 suelo, 1 acento, 2 claro, 3 rojo).
Regla: toda baldosa de 8x8 que no este vacia es solida."""
import numpy as np
H,W=168,160
def nuevo(): return np.zeros((H,W),np.uint8)
def R(c,x,y,w,h,v): c[y:y+h,x:x+w]=v
def marco(c,x,y,w,h,v,t=1,ty=2):
    R(c,x,y,w,ty,v);R(c,x,y+h-ty,w,ty,v);R(c,x,y,t,h,v);R(c,x+w-t,y,t,h,v)
def elipse(c,cx,cy,rx,ry,v,hueco=0):
    for y in range(max(0,int(cy-ry-1)),min(H,int(cy+ry+2))):
        for x in range(max(0,int(cx-rx-1)),min(W,int(cx+rx+2))):
            d=((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2
            if d<=1 and (not hueco or ((x+.5-cx)/(rx-hueco))**2+((y+.5-cy)/(ry-hueco*1.6))**2>1): c[y,x]=v
def borde(c,a=1,b=2,r=3):
    """marco de 8 px: tubo claro con filo de acento y pilotos rojos"""
    R(c,0,0,W,8,0)
    for (x,y,w,h) in ((0,0,W,8),(0,H-8,W,8)):
        R(c,x+2,y+2,w-4,1,a);R(c,x+2,y+3,w-4,2,b);R(c,x+2,y+5,w-4,1,a)
    for x in (0,W-8): 
        R(c,x+2,2,1,H-4,a);R(c,x+3,2,2,H-4,b);R(c,x+5,2,1,H-4,a)
    for x in range(16,W-16,24): R(c,x+2,2,4,4,a);R(c,x+3,3,2,2,r)
    for x in range(16,W-16,24): R(c,x+2,H-6,4,4,a);R(c,x+3,H-5,2,2,r)
    for x in (0,W-8):
        for y in range(24,H-24,40): R(c,x+1,y,6,8,a);R(c,x+3,y+2,2,4,r)
    for x in (0,W-8):
        for y in (0,H-8): R(c,x,y,8,8,a);R(c,x+2,y+2,4,4,b)
def jardines():
    c=nuevo();borde(c)
    for bx in (32,104):                       # jardineras circulares 24x40
        elipse(c,bx+12,48+20,12,20,2,2)
        elipse(c,bx+12,48+20,8.6,14.5,1)
        for (x,y) in ((9,14),(14,18),(8,24),(13,28),(11,20),(15,12)): R(c,bx+x,48+y,2,2,2)
        for (x,y) in ((11,9),(6,19),(17,24)): R(c,bx+x,48+y,1,2,3)
    for bx,by in ((56,120),(88,120),(64,24),(80,24)):  # setos
        R(c,bx,by+1,16,14,1);R(c,bx+1,by,14,16,1)
        for i in range(2,14,4): R(c,bx+i,by+3,2,2,2);R(c,bx+i+1,by+9,2,2,2)
        R(c,bx,by+14,16,2,2)
    return c,{}
def galeria():
    c=nuevo();borde(c)
    def pantalla(x,y,k,w=24):
        R(c,x,y+1,w,22,2);R(c,x+1,y,w-2,24,2);R(c,x+2,y+3,w-4,13,3)
        R(c,x+3,y+18,w-6,1,1)
        for i in range(4,w-4,4): R(c,x+i,y+20,2,2,1)
        x+=(w-24)//2
        if k==0:                               # sonrisa de propaganda
            R(c,x+7,y+5,2,3,2);R(c,x+15,y+5,2,3,2);R(c,x+6,y+10,2,2,2);R(c,x+16,y+10,2,2,2);R(c,x+8,y+12,8,2,2)
        if k==1:                               # ojo
            elipse(c,x+12,y+9.5,7,5,2);elipse(c,x+12,y+9.5,3,3.4,1);R(c,x+11,y+8,2,3,3)
        if k==2:                               # tachado: persona
            R(c,x+11,y+4,3,3,2);R(c,x+9,y+8,7,3,2);R(c,x+10,y+11,2,4,2);R(c,x+13,y+11,2,4,2)
    pantalla(24,32,0);pantalla(64,32,1,32);pantalla(112-8+8,32,2)
    for bx in (40,104):                        # puestos de servicio
        R(c,bx,104,16,24,1);R(c,bx+1,106,14,3,2);R(c,bx+3,111,10,8,2);R(c,bx+5,113,6,4,3);R(c,bx,125,16,3,2)
    return c,{}
def campo(c,x,y,w,v=3,fase=0):                 # campo de cuarentena
    for i in range(w):
        yy=y+3+[0,1,2,1][(i//2+fase)%4]
        c[yy-1:yy+1,x+i]=v; c[y+6-(yy-y):y+8-(yy-y),x+i]=2 if v==3 else v
def poste(c,x,y):
    R(c,x+1,y,6,8,1);R(c,x+2,y+2,4,4,2);R(c,x+3,y+3,2,2,3)
def correccion():
    c=nuevo();borde(c)
    for bx in (24,112):                        # camaras de diagnostico
        marco(c,bx,32,24,32,1,2,3)
        for i in range(26): R(c,bx+2+int(i*20/26),35+i,2,1,3) if i<26 else 0
        R(c,bx+10,40,4,3,2);R(c,bx+8,44,8,6,2);R(c,bx+9,50,2,8,2);R(c,bx+13,50,2,8,2)
    p=[(56,80),(96,80),(24,112),(56,112),(96,112),(128,112),(72,40),(80,40)]
    for x,y in p: poste(c,x,y)
    a=[(64,80,32)]; b=[(32,112,24),(104,112,24)]
    D={}
    for n,l in (('A',a),('B',b)):
        on=c.copy();wa=c.copy()
        for x,y,w in l:
            campo(on,x,y,w)
            for i in range(0,w,4): R(wa,x+i+1,y+3,2,2,1)
        D[n]=(on,wa,'letal')
    return c,D
def transito():
    c=nuevo();borde(c)
    for bx in (24,112):                        # tornos
        elipse(c,bx+12,28+12,12,16,1,2);R(c,bx+11,28-2,2,28,1);elipse(c,bx+12,40,4,6,2);R(c,bx+11,38,2,4,3)
        # recorta a baldosas
    # flechas de las cintas en los bordes (franjas 4 y 8: y=64..79 y 128..143)
    for y,s in ((64,1),(128,-1)):
        for x in (0,W-8):
            R(c,x,y,8,16,0);R(c,x,y,8,1,2);R(c,x,y+15,8,1,2)
            for k in range(6):
                q=k if s>0 else 5-k
                R(c,x+1+q,y+2+k,2,1,3);R(c,x+1+q,y+13-k,2,1,3)
    # Corazon Administrativo 32x40
    x,y=64,88-8
    def nucleo(c,abierto):
        R(c,x+1,y,30,40,2);R(c,x,y+2,32,36,2);R(c,x+2,y+3,28,34,1)
        R(c,x+4,y+6,24,28,2)
        if abierto:
            elipse(c,x+16,y+20,10,13,3);elipse(c,x+16,y+20,6,8,2);elipse(c,x+16,y+20,3,4,3)
        else:
            for i in range(0,28,4): R(c,x+5,y+7+i,22,2,1)
            R(c,x+15,y+6,2,28,3)
        for i in (3,27): R(c,x+i,y+4,2,2,3);R(c,x+i,y+34,2,2,3)
    nucleo(c,False)
    D={}
    ga=c.copy();wa=c.copy()
    for gx in (72,):
        for gy in (8,32-8,): 
            pass
    def comp(c,x,y,h,v):
        for i in range(0,h,4): R(c,x+1,y+i,6,3,v)
        R(c,x+3,y,2,h,2 if v==1 else v)
    for X,Y in ((76-4,8),(80,8)): comp(ga,X,Y,48,1);[R(wa,X+3,Y+i,2,2,1) for i in range(0,48,8)]
    for X,Y in ((72,136+8),(80,136+8)): comp(ga,X,Y,16,1);[R(wa,X+3,Y+i,2,2,1) for i in range(0,16,8)]
    D['A']=(ga,wa,'solido')
    gb=c.copy();wb=c.copy()
    def comph(c,x,y,w,v):
        for i in range(0,w,4): R(c,x+i,y+1,3,6,v)
        R(c,x,y+3,w,2,2 if v==1 else v)
    for X in (8,112+8): comph(gb,X,96,32,1);[R(wb,X+i,99,2,2,1) for i in range(0,32,8)]
    D['B']=(gb,wb,'solido')
    ab=c.copy();nucleo(ab,True);D['C']=(ab,None,'nucleo')
    return c,D
from smiley import monitor48
def eden():
    c=nuevo();borde(c,3,1,2)
    monitor48(c,56,8)
    for bx in (32,112):
        for by in (72,112):
            R(c,bx,by,16,8,1);R(c,bx+1,by+1,14,3,2);R(c,bx+6,by+4,4,3,3)
    ab=c.copy();monitor48(ab,56,8,True)
    return c,{'C':(ab,None,'nucleo')}
def final():
    c=nuevo()
    def torre(x,w,h,k=0):                                # edificios en rejilla de 8
        y=136-h;R(c,x,y,w,h,1);R(c,x,y,1,h,2)
        for yy in range(y+3,136,8):
            for xx in range(x+2,x+w-1,4): R(c,xx+(yy//8%2 if k else 0),yy,2,3,2)
        R(c,x+w//2,y-8,1,8,2);R(c,x+w//2-1,y-2,3,2,2)
    for x,w,h,k in ((0,16,40,0),(24,8,64,1),(40,16,48,0),(104,8,72,1),(112,16,40,0),(144,16,56,0)): torre(x,w,h,k)
    for x0 in (8,120):                                   # cupulas geodesicas 32x24
        for y in range(112,136):
            hw=16*(1-((136-y)/24)**2)**.5; a_,b_=int(x0+16-hw),int(x0+16+hw)
            c[y,a_:b_]=0
            for q in (-1,-.55,0,.55,.97): c[y,min(159,int(x0+16+hw*q))]=1
            if (136-y)%8==0:c[y,a_:b_]=1
    R(c,0,136,W,2,2);R(c,0,138,W,6,1)
    for x in range(0,160,8):
        for y in range(144,168,8): R(c,x+(y//8%2)*4,y+2,2,1,1);R(c,x+3,y+6,1,1,1)
    return c,{}
NOMBRES=[('JARDINES','DE LA CONCORDIA'),('GALERÍA','DE LA FELICIDAD'),('PABELLÓN','DE CORRECCIÓN'),('ANILLO','DE TRÁNSITO'),('NÚCLEO','EDÉN')]
TODAS=[jardines,galeria,correccion,transito,eden,final]
# PF0, PF1, PF2, suelo por franjas de 16 lineas (11)
PAL=[(0xB8,0x0E,0x46,[0xB0,0xB2]*5+[0xB0]),
     (0x98,0x0E,0x46,[0x60,0x90]*5+[0x60]),
     (0x2A,0x0E,0x46,[0x50,0x52]*5+[0x50]),
     (0xAA,0x0E,0x46,[0xA0,0x90,0xA0,0x90,0x22,0x90,0xA0,0x90,0x22,0x90,0xA0]),
     (0x2C,0x0E,0x46,[0x00,0x40]*5+[0x00]),
     (0x04,0x0E,0x46,[0]*11)]
