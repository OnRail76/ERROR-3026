import sys;sys.path.insert(0,'gfx')
from arenas import *; from pal import atari_rgb
from PIL import Image
o=Image.new('RGB',(1112,336))
L=[(4,None),(4,'C')]
for k,(i,v) in enumerate(L):
    c,D=TODAS[i]();
    if v:
        c=D[v][0]
        if i==3: 
            b=D['B'][0]; m=b!=TODAS[3]()[0]; c[m]=b[m]
    P=PAL[i];im=Image.new('RGB',(160,168))
    im.putdata([atari_rgb(P[3][y//16] if c[y,x]==0 else P[c[y,x]-1]) for y in range(168) for x in range(160)])
    o.paste(im.resize((552,336),0),((k%3)*560,(k//3)*350))
o.save('build/arenas.png')
