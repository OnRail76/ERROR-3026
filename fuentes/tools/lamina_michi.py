import sys,glob;sys.path.insert(0,'gfx')
from sprites import S; from pal import atari_rgb; from PIL import Image,ImageDraw,ImageFont
f=lambda n:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',n)
o=Image.new('RGB',(1400,1440),(11,16,38));d=ImageDraw.Draw(o)
d.text((40,24),'MICHI en ERROR 3026',font=f(34),fill=(255,255,255))
C={'G':0x0E,'A':0x98,'R':0x46}
for k,(n,t) in enumerate((('MID0','derecha, paso 1'),('MID1','derecha, paso 2'),('MII0','izquierda, paso 1'),('MII1','izquierda, paso 2'))):
    X=40+k*340;d.rectangle((X,90,X+310,430),fill=atari_rgb(0x90))
    for y,l in enumerate(S[n]):
        for x,c in enumerate(l):
            if c!='.': d.rectangle((X+10+int(x*32.3),110+y*22-11,X+10+int((x+1)*32.3)-1,110+y*22+10),fill=atari_rgb(C[c]))
    d.text((X,440),t,font=f(18),fill=(185,195,214))
z=sorted(glob.glob('build/v3b/z*.png'))
for k,(p,t) in enumerate([('build/v3b/m000001.png','cruzando la Galería'),('build/v3b/m000003.png','montado en la cinta del Anillo'),(z[7],'en el final, con Adam'),(z[20],'en los créditos')]):
    X=40+(k%2)*680;Y=490+(k//2)*475
    o.paste(Image.open(p).convert('RGB').crop((0,34,640,466)).resize((640,432),0),(X,Y));d.text((X,Y+438),t,font=f(18),fill=(185,195,214))
o.save('capturas/michi.png')
