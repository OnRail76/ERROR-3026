#!/usr/bin/env python3
"""XEX, ATR autoarrancable (sin DOS) y CAR AtariMax 128 KB desde build/main.bin ($2000-$800F) + build/hid.bin ($8010-)."""
import struct,sys,re
o=sys.argv[1]
main=open('build/main.bin','rb').read(); hid=open('build/hid.bin','rb').read()
assert len(main)==0x6010,hex(len(main))
img=main+hid
start=int(re.search(r'al ([0-9A-F]+) \.start\b',open(f'build/{o}.lbl').read()).group(1),16)
def seg(a,d): return struct.pack('<HH',a,a+len(d)-1)+d
# INIT: pantalla apagada y BASIC fuera antes de cargar encima de su memoria
ini=bytes([0xA9,0,0x8D,0x2F,2,0x8D,0,0xD4,0xAD,1,0xD3,9,2,0x8D,1,0xD3,0x60])
x=b'\xff\xff'+seg(0x600,ini)+seg(0x2E2,struct.pack('<H',0x600))+seg(0x2000,img)+seg(0x2E0,struct.pack('<H',start))
open(f'build/{o}.xex','wb').write(x)
b=bytes([0x4C,start&255,start>>8,0x60])
d=bytearray(6)+b+img; n=(len(d)+127)//128; assert n<=255,n
d[0]=0;d[1]=n;d[2:4]=struct.pack('<H',0x1FF6);d[4:6]=struct.pack('<H',0x1FFF)
d+=bytes(720*128-len(d)); par=len(d)//16
open(f'build/{o}.atr','wb').write(struct.pack('<HHHB',0x296,par&0xFFFF,128,par>>16)+bytes(9)+d)
b0=open('build/cart0.bin','rb').read(); k=b0.index(b'\x4c\x00\x20'); b0=b0[:k+1]+struct.pack('<H',start)+b0[k+3:]; assert len(b0)==0x2000 and len(img)<=0x8000
c=b0+img+b'\xff'*(0x8000-len(img))+b'\xff'*(11*0x2000); assert len(c)==131072
open(f'build/{o}.car','wb').write(b'CART'+struct.pack('>II',41,sum(c)&0xFFFFFFFF)+bytes(4)+c)
print('xex',len(x),'arranque $%04X'%start,'sectores',n)
