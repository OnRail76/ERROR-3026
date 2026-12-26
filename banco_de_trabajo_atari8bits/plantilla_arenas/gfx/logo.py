"""Logotipo de ERROR 3026, dibujado a mano sobre la rejilla del Atari (sin recortes de la caratula).
Indices: 0 negro, 1 canto (PF0), 2 cara (PF1), 3 brillo (PF2)."""
import numpy as np
AL=22                                             # alto de letra
def letra(ch,w,sx=8,sy=6):
    m=np.zeros((AL,w),bool);H=AL;md=(H-4)//2       # travesano central: 4 filas
    def R(x,y,a,b): m[y:y+b,x:x+a]=1
    def Q(x,y,a,b): m[y:y+b,x:x+a]=0
    def cor(e,n=3):                               # chaflan de las esquinas indicadas
        for k in range(n):
            q=2*(n-k)-1
            if 'a' in e:m[k,:q]=0
            if 'b' in e:m[k,w-q:]=0
            if 'c' in e:m[H-1-k,:q]=0
            if 'd' in e:m[H-1-k,w-q:]=0
    top,bot=(0,5),(H-5,5)
    if ch=='E': R(0,0,sx,H);R(0,0,w,5);R(0,md,w-4,4);R(0,H-5,w,5)
    if ch=='R':
        R(0,0,w,H);Q(sx,5,w-2*sx,md-5);cor('b')
        Q(sx,md+4,w-sx,H-md-4)
        for y in range(md+4,H):                    # pata en diagonal
            x=w-2*sx+1+(y-md-4)*(sx-1)//(H-md-5); R(x,y,sx,1)
        m[md+3,w-2:]=0;m[md+2,w-1:]=0
    if ch in 'O0':
        R(0,0,w,H);cor('abcd');Q(sx,5,w-2*sx,H-10)
    if ch=='0':
        for y in range(6,H-6): x=w-sx-4-(y-6)*(w-2*sx-6)//(H-13); R(x,y,3,1)
    if ch=='3':
        R(0,0,w,H);cor('bd');Q(0,5,w-sx,md-5);Q(0,md+4,w-sx,H-md-9);Q(0,md,5,4)
        m[md+1:md+3,w-2:]=0;m[md:md+4,w-1:]=0
    if ch=='2':
        R(0,0,w,5);R(w-sx,0,sx,md+4);R(0,md,w,4);R(0,md,sx,H-md);R(0,H-5,w,5)
        for k,q in ((0,5),(1,3),(2,1)): m[k,w-q:]=0
        for k,q in ((0,5),(1,3),(2,1)): m[md+k,:q]=0; m[md+3-k,w-q:]=0
    if ch=='6':
        R(0,0,w,H);cor('acd');Q(sx,5,w-sx,md-5);Q(sx,md+4,w-2*sx,H-md-9)
        for k,q in ((0,5),(1,3),(2,1)): m[md+k,w-q:]=0
    return m
def linea(t,w,gap):
    n=len(t);m=np.zeros((AL,n*w+(n-1)*gap+6),bool)
    for i,ch in enumerate(t):
        l=letra(ch,w)
        for y in range(AL): m[y,i*(w+gap)+5-y//4:i*(w+gap)+5-y//4+w]|=l[y]     # inclinada, 1 px cada 4 filas
    return m
def pon(idx,m,x0,y0):
    h,w=m.shape
    for d in (2,1):                              # canto 3D hacia abajo a la derecha
        for y,x in zip(*np.nonzero(m)): idx[y0+y+d,x0+x+d]=1
    for y,x in zip(*np.nonzero(m)): idx[y0+y,x0+x]=2
    for y,x in zip(*np.nonzero(m)):                # filo de luz arriba y a la izquierda
        if y==0 or not m[y-1,x] or x==0 or not m[y,x-1]: idx[y0+y,x0+x]=3
def logo():
    idx=np.zeros((52,160),np.uint8)
    a=linea('ERROR',24,4);b=linea('3026',31,4)
    pon(idx,a,(160-a.shape[1])//2,0);pon(idx,b,(160-b.shape[1])//2,28)
    #      canto, cara, brillo por franja de 4 lineas
    P=[(0x42,0x2E,0x0E),(0x42,0x2C,0x0E),(0x42,0x2A,0x2E),(0x42,0x38,0x2E),(0x42,0x36,0x2C),(0x42,0x46,0x3A),(0,0,0),
       (0x92,0x9E,0x0E),(0x92,0x9C,0x0E),(0x92,0x9A,0x0E),(0x92,0x98,0x0E),(0x92,0x96,0x9E),(0x92,0x94,0x9E)]
    return idx,[[0,c,f,l] for c,f,l in P]
