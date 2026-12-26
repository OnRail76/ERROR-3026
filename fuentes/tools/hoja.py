import sys;sys.path.insert(0,'gfx')
from sprites import *; from pal import atari_rgb
from PIL import Image,ImageDraw
Z=5
im=Image.new('RGB',(14*110+10,5*100),atari_rgb(0x92));dr=ImageDraw.Draw(im)
C={'G':0x0C,'A':0x9A,'R':0x46,'W':0x0E,'F':0x4E}
def put(g,x,y,z=Z):
    for j,l in enumerate(g):
        for i,c in enumerate(l):
            if c!='.': dr.rectangle((x+int(i*z*1.75),y+j*z,x+int((i+1)*z*1.75)-1,y+j*z+z-1),fill=atari_rgb(C[c]))
for k,n in enumerate(ORDER): put(S[n],10+(k%14)*110,8+(k//14)*98); dr.text((10+(k%14)*110,80+(k//14)*98),n)
for k,n in enumerate(['S0','S1','S2','N0','N1','E0','E1','E2','NE0','NE1','SE0','SE1','O1']):
    C['R']=0x44; put(A[n],10+k*110,8+3*98)
for i,n in enumerate(['INSTI','INSTD','INSBI','INSBD']): put(S[n],10+(i%2)*79-0,400-0+(i//2)*70-0,3) if 0 else None
im.save('build/hoja.png')
