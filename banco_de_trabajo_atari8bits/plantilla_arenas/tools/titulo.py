#!/usr/bin/env python3
"""Titulo: logotipo de gfx/logo.py (52 lineas) + monitor de EDEN (100) -> ANTIC E, 4 colores por franja de 4 lineas."""
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from atpic import *
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0,R+'/gfx')
from logo import logo
LH,SH=52,100
idx=np.zeros((LH+SH,160),np.uint8); lg,pals=logo(); idx[:LH]=lg
# ---- monitor: caja en claro, tubo negro de 72x80 y la cara de EDEN dentro
from smiley import cara
FX,FY,FW,FH=44,LH+8,72,76                    # hueco de la cara (bytes 11..28)
def r_(x,y,w,h,v): idx[y:y+h,x:x+w]=v
y=LH+2
r_(30,y+1,100,88,2);r_(31,y,98,90,2)            # caja
r_(33,y+2,94,86,0);r_(34,y+3,92,84,2)            # junta
r_(41,y+3,78,84,0)                               # tubo
for k in (0,1,2):                                # esquinas curvas del tubo
    for (xx,ww) in ((41,3-k),(119-3+k,3-k)): r_(xx,y+3+k,ww,1,2);r_(xx,y+86-k,ww,1,2)
for k in range(9): r_(35,y+8+k*4,4,2,0);r_(121,y+8+k*4,4,2,0)
r_(36,y+66,2,5,3);r_(122,y+66,2,5,3)             # pilotos
r_(36,y+74,2,4,1);r_(122,y+74,2,4,1)
r_(62,y+90,36,3,2);r_(54,y+93,52,4,2);r_(56,y+94,48,1,0) # peana
buena=cara(FW,FH,37);mala=cara(FW,FH,37,mala=True)
idx[FY:FY+FH,FX:FX+FW]=buena
for s in range(SH//4):
    k=min(s,SH//4-1); am=[0x2E,0x2E,0x2C,0x2C,0x2C,0x2C,0x2A,0x2A][min(7,max(0,(s-2)//2))]
    gr=[0x0A,0x0A,0x08,0x08,0x08,0x06,0x06,0x06][min(7,s//3)]
    pals.append([0,am,gr,0x46])
def get(): return idx,pals
if __name__=='__main__':
    a=preview4(idx,pals,4,3);idx[FY:FY+FH,FX:FX+FW]=mala;b=preview4(idx,pals,4,3)
    o=Image.new('RGB',(a.width*2+10,a.height));o.paste(a,(0,0));o.paste(b,(a.width+10,0));o.save(R+'/build/titulo.png')
