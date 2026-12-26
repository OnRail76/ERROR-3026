"""Temas de ERROR 3026. Notas en pasos; cada voz: instrumento y lista (nota|r, pasos)."""
N={'c':0,'c#':1,'d':2,'d#':3,'e':4,'f':5,'f#':6,'g':7,'g#':8,'a':9,'a#':10,'b':11}
def midi(n): return 12*(int(n[-1])+1)+N[n[:-1]]
def hz(n): return 440*2**((midi(n)-69)/12)
def pura(n):
    v=round(63921/(2*hz(n)))-1; assert 0<=v<256,(n,v); return v
def bajo(n):
    t=63921/(15*hz(n)); b=min((k for k in range(2,257) if k%3 and k%5),key=lambda k:abs(k-t)); return b-1
# instrumentos: (ctl, envolvente, clase)
INS={'lead':(0xA0,[4,7,8,8,7,7,6,6,5,5,5,4,4,4,4,3]),
     'arp': (0xA0,[6,5,4,3,3,2,2,1,1,1,1,0,0,0,0,0]),
     'bajo':(0xC0,[9,9,8,7,6,6,5,5,4,4,4,3,3,2,2,2]),
     'puls':(0xC0,[6,5,4,3,2,1,0,0,0,0,0,0,0,0,0,0]),
     'bomb':(0xA0,[10,8,5,2,0,0,0,0,0,0,0,0,0,0,0,0]),
     'caja':(0x80,[8,6,4,3,2,1,0,0,0,0,0,0,0,0,0,0]),
     'char':(0x80,[3,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0])}
INO=list(INS)
def voz(ins,txt,rep=1):
    o=[0xF0|INO.index(ins)]
    f=bajo if INS[ins][0]==0xC0 else pura
    for _ in range(rep):
        for t in txt.split():
            if t in '[]': o.append(0xF8 if t=='[' else 0xF9);continue
            n,d=t.split(':') if ':' in t else (t,'2')
            d=int(d)
            o+= [0x80>>1|0, ] if 0 else ([0x70+0]*0)
            if n=='r': o+=[0x60,d]
            else: o+=[d,f(n)]
    return o
def bat(pat,rep=1):          # x bombo, o caja, - charles, . nada
    o=[]
    for _ in range(rep):
        for ch in pat:
            if ch=='x': o+=[0xF0|INO.index('bomb'),1,220]
            elif ch=='o': o+=[0xF0|INO.index('caja'),1,24]
            elif ch=='-': o+=[0xF0|INO.index('char'),1,2]
            elif ch=='.': o+=[0x60,1]
    return o
def arp(ch,rep): return ' '.join(' '.join(x+':1' for x in ch.split()) for _ in range(rep))
c1=lambda c:arp(c,1)
LOOP=[0];FIN=[0xFF]
am='a3 c4 e4 a4 e4 c4 a3 e4';f_='f3 a3 c4 f4 c4 a3 f3 c4';g_='g3 b3 d4 g4 d4 b3 g3 d4';e_='e3 g#3 b3 e4 b3 g#3 e3 b3';dm='d3 f3 a3 d4 a3 f3 d3 a3'
def bl(r,o='1'): return f'{r}{o}:2 {r}{o}:1 {r}{o}:1 {r}{int(o)+1}:2 {r}{o}:2'
prog=[('a',am),('a',am),('f',f_),('f',f_),('d',dm),('d',dm),('e',e_),('e',e_)]
prog2=[('a',am),('a',am),('g',g_),('g',g_),('f',f_),('f',f_),('e',e_),('e',e_)]
mel1='a4:6 c5:2 b4:4 a4:4 c5:6 a4:2 f4:8 d5:6 c5:2 a4:4 f4:4 e4:12 r:4'
mel2='e5:6 d5:2 c5:4 a4:4 d5:6 b4:2 g4:8 c5:4 a4:4 f4:4 a4:4 g#4:8 b4:4 e5:4'
T={}
T['TITULO']=(6,[voz('lead','r:64 '+mel1+' '+mel2+' '+mel1)+LOOP,
   voz('arp',' '.join('[ '+c1(c)+' ]' for p in (prog,prog,prog2,prog) for _,c in p[::2]))+LOOP,
   voz('bajo',' '.join('[ '+bl(r)+' ]' for p in (prog,prog,prog2,prog) for r,_ in p[::2]))+LOOP,
   bat('x.-.o.-.x.x.o.--',1)+LOOP])
T['CARTEL']=(7,[voz('lead','a4:2 c5:2 e5:2 d5:4 b4:2 c5:4 a4:8')+FIN,voz('arp',arp(am,1)+' '+arp(e_,1)+' '+arp(am,1))+FIN,voz('bajo','a1:4 a1:4 e1:4 e1:4 a1:8')+FIN,bat('x...o...x.x.o...x.......')+FIN])
T['PAUSA']=(8,[FIN,FIN,voz('bajo','a1:2 a1:1 c2:1 d2:2 a1:2 g1:2 g1:1 e1:1 a1:4')+FIN,FIN])
T['JEFE']=(9,[FIN,FIN,voz('puls','a1:2 a1:2 a#1:2 a1:2 a1:2 a1:2 g1:2 g#1:2')+LOOP,FIN])
T['FIN']=(11,[voz('lead','e4:2 d4:2 c4:2 b3:2 a3:8')+FIN,voz('arp','c4:2 b3:2 a3:2 g#3:2 e3:8')+FIN,voz('bajo','a1:4 e1:4 a1:8')+FIN,FIN])
C='c4 e4 g4 c5 g4 e4 c4 g4';F='f3 a3 c4 f4 c4 a3 f3 c4';G='g3 b3 d4 g4 d4 b3 g3 d4'
T['LIBRE']=(8,[voz('lead','r:32 g4:4 c5:4 e5:6 d5:2 c5:8 a4:8 a4:4 d5:4 f5:6 e5:2 d5:8 g4:8 c5:4 e5:4 g5:8 a5:4 g5:4 f5:8 e5:8 d5:8 c5:14 r:2')+LOOP,
   voz('arp',' '.join(arp(x,2) for x in (C,F,C,F,G,G,C,F,C)))+' '.split() [:0]+LOOP if 0 else voz('arp',' '.join('[ '+c1(x)+' ]' for x in (C,F,C,F,F,G,C,F,G,C)))+LOOP,
   voz('bajo',' '.join(f'{r}:4 {r}:4 {r}:4 {r}:4' for r in ('c2','f1','c2','f1','f1','g1','c2','f1','g1','c2')))+LOOP,FIN])
def total(v):
    t=0;i=0;m=None
    while v[i] not in (0,0xFF):
        if v[i]==0xF8: a=t
        if v[i]==0xF9: t+=t-a
        if v[i]>=0xF0:i+=1;continue
        t+= v[i+1] if v[i]==0x60 else v[i]; i+=2
    return t
if __name__=='__main__':
    for k,(s,v) in T.items(): print(k,s,[total(x) for x in v],sum(map(len,v)))
