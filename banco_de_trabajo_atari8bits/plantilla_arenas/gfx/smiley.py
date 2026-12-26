"""EDEN es un smiley en un monitor. Indices: 0 negro, 1 amarillo (PF0), 2 claro (PF1), 3 rojo (PF2: los ojos)."""
import numpy as np
AS=1.71                                   # un pixel del Atari es 1,71 veces mas ancho que alto
def cara(w,h,ry,cy=None,mala=False,lineas=0):
    c=np.zeros((h,w),np.uint8);cx=w/2;cy=h/2 if cy is None else cy;rx=ry/AS
    Y,X=np.mgrid[0:h,0:w];u=(X+.5-cx)/rx;v=(Y+.5-cy)/ry;r=np.hypot(u,v)
    c[r<=1]=1
    if lineas:                            # lineas de barrido, sutiles: solo en el borde de sombra
        som=(np.hypot(u+.16,v+.18)>.93)&(r<=1)&(Y%2==1); c[som]=0
    a=np.abs(u)
    if not mala:
        c[((a-.36)/.13)**2+((v+.30)/.24)**2<=1]=3
        m=np.hypot(u,v+.02);c[(m<=.70)&(m>=.56)&(v>.10)]=0            # sonrisa
        c[((a-.63)/.10)**2+((v-.13)/.055)**2<=1]=0                    # comisuras
    else:
        q=v+.30-(.40-a)*.75                                        # ojos sesgados
        c[(a>.14)&(a<.62)&(q>-.13)&(q<.17)]=0
        c[(a>.18)&(a<.58)&(q>-.07)&(q<.12)]=3
        m=np.hypot(u,v-.02);bo=(m<=.78)&(v>.16+.0*a);c[bo]=0         # bocaza con dientes
        inn=(m<=.70)&(v>.22)
        n=5;p=np.abs(((u*n*.72+.5)%1)-.5)*2
        up=v<.22+.20*(1-p); lo=(v>np.sqrt(np.maximum(0,.49-u*u))+.02-.17*p)
        c[inn&(up|lo)]=2
    return c
def monitor48(c,x,y,mala=False):
    """version de arena y fichas, 48x48"""
    def R(X,Y,W,H,v): c[y+Y:y+Y+H,x+X:x+X+W]=v
    k0=3 if mala else 2                   # con el nucleo abierto, toda la caja se enciende (y toda es blanco)
    R(0,1,48,46,k0);R(1,0,46,48,k0);R(6,3,36,42,0)
    for k in range(6): R(2,6+k*4,2,2,0);R(44,6+k*4,2,2,0)          # rejillas
    R(2,36,2,5,5-k0);R(44,36,2,5,5-k0)                                  # pilotos
    c[y+3:y+45,x+6:x+42]=cara(36,42,20,mala=mala)
