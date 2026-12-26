"""ERROR 3026 - robots 9x14 (ANTIC E). . vacio, G claro (PF1), A acento de la arena (PF0), R rojo (PF2)
Las figuras de 5 columnas se reflejan (la quinta es el eje)."""
S={}
def d(n,t):
    r=t.split()
    assert len(r)==14,(n,len(r))
    o=[]
    for l in r:
        if len(l)==5: l=l+l[3::-1]
        assert len(l)==9,(n,l)
        o.append(l)
    S[n]=o
# REPL-01 VIGILANTE
d('VIG0',"""....R ....G .GGGG .GRGG .GGGG ..GAA .AAAA AAAGG A.AAR G.AAA ..AAA ..G.. ..G.. .GG..""")
d('VIG1',"""....R.... ....G.... .GGGGGGG. .GRGGGRG. .GGGGGGG. ..GAAAG.. .AAAAAAA. AAAGGGAAA A.AARAA.G G.AAAAA.. ..AAAAA.. ..G...GG. .GG...... ......... """)
# REPL-02 INTERCEPTOR: antenas en V, visor corrido, una rueda
d('INT0',"""A...A .A..A ..AAA ..RRR ..AAA G..GG GGGGG .GGRG ..GGG ...GG ...A. ..AAA ..AGA ...AA""")
d('INT1',"""A...A .A..A ..AAA ..RRR ..AAA ...GG GGGGG GGGRG ..GGG ...GG ...A. ..AAA ..AAG ...AA""")
d('INTW',"""R...R .R..R ..GGG ..GGG ..GGG G..GG GGGGG .GGRG ..GGG ...GG ...A. ..RRR ..RGR ...RR""")
# REPL-03 CUSTODIO: hombros anchos, placa roja
d('CUS0',"""...GG ..GGG ..GAR .AGGG AAAGG AAAAA GRRRR GRRRR GRRRR AAAAA .AAAA .GG.. .GG.. GGG..""")
d('CUS1',"""...GG ..GGG ..GAR .AGGG AAAGG AAAAA GRRRR GRRRR GRRRR AAAAA .AAAA ..GG. ..GG. .GGG.""")
d('CUSD',"""...GG ..G.G ..GAR .AG.G A.AGG AAA.A G.RRR GRR.. G.RRR AA.AA .AAAA .GG.. .GG.. GGG..""")
# REPL-08 EJECUTOR: cresta, ojo unico, capa
d('EJE0',"""....R ...RR ..GGG .GGGG .GRRR .GGGG ..AAA RAAAA RRAAG RRAGG R.AAG ..AAA ..G.G .GG.G""")
d('EJE1',"""....R ...RR ..GGG .GGGG .GRRR .GGGG ..AAA RAAAA RRAAG RRAGG R.AAG ..AAA .G..G GG..G""")
d('EJEW',"""....G ...GG ..GGG .GGGG .GGGG .GGGG ..RRR RRRRR RRRRG RRRGG R.RRG ..RRR ..G.G .GG.G""")
# COMP-04 CENTINELA: consola con patas y ojo catodico
d('CEN0',"""...GG ..GGG .GGGG .GAAA .GARR .GAAA .GGGG AAAAA AGAGA AAAAA .A... .A... GG... GG...""")
d('CEN1',"""...GG ..GGG .GGGG .GAAA .GARR .GAAA .GGGG AAAAA AAGAG AAAAA ..A.. ..A.. .GG.. .GG..""")
d('CENW',"""...GG ..GGG .GGGG .GRRR .GRGG .GRRR .GGGG AAAAA ARARA AAAAA .A... .A... GG... GG...""")
# COMP-05 DISRUPTOR: torre-obus
d('DIS0',"""....G ....G ...AA ...AA ..AAA ..ARR ..ARR .AAAA .AGAG AAAAA AGAGA AAAAA GGGGG .GGGG""")
d('DIS1',"""....G ....A ...AA ...AA ..AAA ..ARR ..ARR .AAAA .AAGA AAAAA AAGAG AAAAA GGGGG .GGGG""")
d('DISW',"""....R ....R ...RR ...GG ..GGG ..GRR ..GRR .GGGG .GRGR GGGGG GRGRG GGGGG RRRRR .RRRR""")
# COMP-06 BARRENDERO: platillo con cepillos
d('BAR0',"""..... ..... ...AA ..AGG ..AGA .GGGG GGGGG GRGRG GGGGG .GGGG A.A.A .A.A. ..... .....""")
d('BAR1',"""..... ..... ...AA ..AAG ..AGG .GGGG GGGGG GGRGR GGGGG .GGGG .A.A. A.A.A ..... .....""")
# COMP-07 REPRODUCTOR: caldera con chimenea y compuerta
d('REP0',"""..GG. ..GG. .GGGG GGAAA GAAAA GAAAA GARRR GARAR GARRR GAAAA GGAAA .GGGG GG... GGG..""")
d('REP1',"""..GG. ..RR. .GGGG GGAAA GAAAA GAAAA GAGGG GAGRG GAGGG GAAAA GGAAA .GGGG GG... GGG..""")
# dron menor
d('DRO0',"""..... ..... ..... A...A .A.AA ..GGG .GGRG .GGGG ..GGG .A.A. A...A ..... ..... .....""")
d('DRO1',"""..... ..... ..... ..... ....A A.GGG .GGRG .GGGG A.GGG ....A ..... ..... ..... .....""")
# baliza de llegada, explosion
d('BAL0',"""..... ..... ..... ..... ....A ...A. ..A.R ...A. ....A ..... ..... ..... ..... .....""")
d('BAL1',"""AA... A.... ..... ..... ....R ...R. ..R.G ...R. ....R ..... ..... ..... A.... AA...""")
d('EXP0',"""..... ..... ....G ..G.G ...GG .GGRG ..GRR GGGRR ..GRG .G.GG ..G.G ....G ..... .....""")
d('EXP1',"""....G G...R .R.G. ..RR. .GR.. ..R.. RR... ..R.. .G... ..RR. .R..G G...R ....G .....""")
d('EXP2',"""R...A ..... .A... ....R ..... R.... ..... A...A ..... .R... ..... ...R. A.... ....R""")
# nodo / emisor / torreta de los grandes encuentros
d('NOD0',"""..GGG .GAAA GAAAA GAAAG GAAGR GAAGR GAAGR GAAGR GAAAG GAAAA GAAAA .GAAA ..GGG .....""")
d('NODW',"""..GGG .GRRR GRRRR GRRRG GRRGG GRRGG GRRGG GRRGG GRRRG GRRRR GRRRR .GRRR ..GGG .....""")
d('NODD',"""..GGG .GAA. GAA.A GA.AG GAAG. GA.GR G.AGR GAAG. GA.AG GAA.A G.AAA .GAA. ..GGG .....""")
d('TOR0',""".GGGG GGAAA GAAAA GAGGG GAGRR GAGRR GAGGG GAAAA GGAAA .GGGG ..AAA .AAAA AAAAA AAAAA""")
d('TORW',""".GGGG GGRRR GRRRR GRGGG GRGGG GRGGG GRGGG GRRRR GGRRR .GGGG ..AAA .AAAA AAAAA AAAAA""")
# MICHI (gato): corre a la derecha / izquierda
m0="""......... ....A...A ....GG.GG A...GGGGG A...GAGAG A...GGRGG .G..GGGGG .GGGGGGG. .GGGGGGG. .GGGGGGG. .GG...GG. G.G...G.G G..G.G..G .........""".split()   # casi blanco, orejas y cola oscuras
m1="""......... ....A...A ....GG.GG ....GGGGG .A..GAGAG A...GGRGG A...GGGGG .GGGGGGG. .GGGGGGG. .GGGGGGG. ..GG.GG.. ..GG.GG.. ...G.G... .........""".split()
d('MID0',' '.join(m0)); d('MID1',' '.join(m1))
d('MII0',' '.join(r[::-1] for r in m0)); d('MII1',' '.join(r[::-1] for r in m1))
# INSPECTOR DE MORAL 18x28: mitad izquierda, se parte en cuatro
def big(n,t):
    r=t.split(); assert len(r)==28,(n,len(r))
    for l in r: assert len(l)==9,(n,l)
    d(n+'TI',' '.join(r[:14])); d(n+'TD',' '.join(l[::-1] for l in r[:14]))
    d(n+'BI',' '.join(r[14:])); d(n+'BD',' '.join(l[::-1] for l in r[14:]))
big('INS',"""...R..... ...G..... ...G..GGG ....GGGGG ...GGGGGG ..GGGAAAA ..GGRRRRA ..GGRGRRA ..GGRRRRA ..GGGAAAA ...GGGGGG ...GGRGRG ....GGGGG .AAA.GGGG
AAAAAAAAA AGAAAAAAA AAAAGGGGG AAAAGRRRR AA.AGRAAA AA.AGRARR AA.AGRAAA GG.AGRRRR GG.AGGGGG GR.AAAAAA ..GGGGGGG .GAGAGAGA .GGAGAGAG ..GGGGGGG""")
ORDER=['VIG0','VIG1','INT0','INT1','INTW','CUS0','CUS1','CUSD','EJE0','EJE1','EJEW','CEN0','CEN1','CENW',
 'DIS0','DIS1','DISW','BAR0','BAR1','REP0','REP1','DRO0','DRO1','BAL0','BAL1','EXP0','EXP1','EXP2',
 'NOD0','NODW','NODD','TOR0','TORW','MID0','MID1','MII0','MII1','INSTI','INSTD','INSBI','INSBD']
assert set(ORDER)==set(S),set(S)^set(ORDER)
# ADAM: W traje blanco (P0), R rojo (P1), F piel (los dos). 10 columnas x 17 filas, 3 pasos (quieto, paso A, paso B)
A={}
def a(n,cab,p0,p1,p2):
    c=cab.split()
    for k,p in enumerate((p0,p1,p2)):
        r=c+p.split(); assert len(r)==17,(n,k,len(r))
        for l in r: assert len(l)==10,(n,l)
        A[n+str(k)]=r
a('S',"""...RRRR... ...RFFR... ...FFFF... ....FF.... ..WWRRWW.. .WWWRRWWW. .W.WRRW.W. .W.WRRWWF. .F.WWWWWF. ...WWWW.W.""",
 """...WWWW.W. ...W..W... ...W..W... ...W..W... ...W..W... ..WW..WW.. ..........""",
 """...WWWW.W. ...W..WW.. ...W...W.. ...W...W.. ...W...... ..WW...... ..........""",
 """...WWWW.W. ..WW..W... ..W...W... ..W...W... ......W... ......WW.. ..........""")
a('N',""".......W.. ...RRRR.W. ...RRRR.W. ...RRRR.F. ....FF..W. ..WWRRWWW. .WWWRRWW.. .W.WRRW... .W.WRRW... .F.WWWW...""",
 """...WWWW... ...W..W... ...W..W... ...W..W... ...W..W... ..WW..WW.. ..........""",
 """...WWWW... ...W..WW.. ...W...W.. ...W...W.. ...W...... ..WW...... ..........""",
 """...WWWW... ..WW..W... ..W...W... ..W...W... ......W... ......WW.. ..........""")
a('E',"""..RRRR.... ..RRFF.... ..RFFF.... ...FF..... ..WWWW.... ..WRRWWFWW ..WRRWWFWW ..WRRW.... ..FWWW.... ...WWW....""",
 """...WWW.... ...WWW.... ...WWW.... ...WWW.... ...WWW.... ...WWWW... ..........""",
 """...WWWW... ..WW.WW... ..WW..WW.. .WW...WW.. .W.....WW. .WW....... ..........""",
 """...WWW.... ...WWW.... ...WWWW... ..WW.WW... ..W..WW... .....WWW.. ..........""")
a('NE',"""..RRRR..W. ..RRRR.W.. ..RRFFFF.. ...FF.WF.. ..WWWWWW.. ..WRRWW... ..WRRW.... ..WRRW.... ..FWWW.... ...WWW....""",
 """...WWW.... ...WWW.... ...WWW.... ...WWW.... ...WWW.... ...WWWW... ..........""",
 """...WWWW... ..WW.WW... ..WW..WW.. .WW...WW.. .W.....WW. .WW....... ..........""",
 """...WWW.... ...WWW.... ...WWWW... ..WW.WW... ..W..WW... .....WWW.. ..........""")
a('SE',"""..RRRR.... ..RRFF.... ..RFFF.... ...FF..... ..WWWWW... ..WRRWWW.. ..WRRWFF.. ..WRRW.WW. ..FWWW..WW ...WWW....""",
 """...WWW.... ...WWW.... ...WWW.... ...WWW.... ...WWW.... ...WWWW... ..........""",
 """...WWWW... ..WW.WW... ..WW..WW.. .WW...WW.. .W.....WW. .WW....... ..........""",
 """...WWW.... ...WWW.... ...WWWW... ..WW.WW... ..W..WW... .....WWW.. ..........""")
for s,t in (('E','O'),('NE','NO'),('SE','SO')):
    for k in '012': A[t+k]=[l[::-1] for l in A[s+k]]
