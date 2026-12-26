#!/usr/bin/env python3
"""Los tres PDF de siempre: Instrucciones, Atlas y Memoria, con la caratula en la primera pagina (Chrome del sistema)."""
import sys,os,subprocess
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));sys.path[:0]=[R+'/gfx',R+'/tools']
from sprites import S,A; from pal import atari_rgb; from PIL import Image
os.makedirs(R+'/doc/img',exist_ok=True)
C={'G':0x0E,'A':0x9A,'R':0x46,'W':0x0E,'F':0x4E}
def png(n,g):
    w,h=len(g[0]),len(g);im=Image.new('RGBA',(w*12,h*7))
    for y,l in enumerate(g):
        for x,c in enumerate(l):
            if c!='.': im.paste(atari_rgb(C[c]),(x*12,y*7,x*12+12,y*7+7))
    im.save(f'{R}/doc/img/{n}.png')
for n in ('VIG0','INT0','CUS0','CEN0','DIS0','BAR0','REP0','EJE0','DRO0','TOR0','NOD0','MID0'): png(n,S[n])
png('INS',[a+b for a,b in zip(S['INSTI'],S['INSTD'])]+[a+b for a,b in zip(S['INSBI'],S['INSBD'])]);png('ADAM',A['E1'])
Image.open(R+'/ref/caratula.png').convert('RGB').save(R+'/doc/img/caratula.jpg',quality=88)
def f(n,t): return f'<figure><img src="../capturas/{n}.png"><figcaption>{t}</figcaption></figure>'
def bicho(i,n,c,p,t): return f'<tr><td class="s"><img src="img/{i}.png"></td><td><b>{n}</b><br><small>{c}</small></td><td class="p">{p}</td><td>{t}</td></tr>'
H=f'''<!doctype html><meta charset="utf-8"><title>ERROR 3026</title><style>
@page{{size:A4;margin:0}}*{{box-sizing:border-box;-webkit-print-color-adjust:exact}}body{{margin:0;font:10.6pt/1.45 "DejaVu Sans",Arial,sans-serif;color:#e8ece8;background:#0b1026}}
section{{width:210mm;height:296.8mm;padding:12mm 17mm;page-break-after:always;position:relative;overflow:hidden;border-top:3mm solid #c33a3f}}
section:last-child{{page-break-after:auto}}
h1{{font-size:21pt;margin:0 0 4mm;color:#fff}}h2{{font-size:12.5pt;margin:5mm 0 1.5mm;color:#7fd0ee}}p{{margin:0 0 2.6mm}}ul{{margin:0 0 3mm;padding-left:5mm}}li{{margin-bottom:1mm}}
.g{{display:grid;grid-template-columns:1fr 1fr;gap:4mm}}figure{{margin:0}}figure img{{width:100%;display:block;image-rendering:pixelated;border:.4mm solid #33406e}}figcaption{{font-size:8.8pt;color:#b9c3d6;margin-top:1mm}}
table{{border-collapse:collapse;width:100%}}td,th{{border-bottom:.25mm solid #2b3763;padding:1.7mm 2mm;vertical-align:middle;text-align:left;font-size:9.8pt}}th{{color:#7fd0ee}}td.s{{width:21mm;text-align:center}}td.s img{{height:11mm;image-rendering:pixelated}}td.p{{white-space:nowrap;color:#f0c060}}small{{color:#b9c3d6}}
.m figure img{{height:52mm;width:auto;max-width:100%}}.m{{gap:3mm}}.cab{{padding:0;border:0}}.cab img{{width:210mm;height:297mm;object-fit:contain;background:#000}}.n{{position:absolute;bottom:7mm;right:17mm;font-size:8pt;color:#8b97b5}}
code{{color:#f0c060;font-family:"DejaVu Sans Mono",monospace;font-size:9.3pt}}</style>
<section class="cab"><img src="img/caratula.jpg"></section>
<section><h1>Bienvenido al paraíso</h1>
<p>Año 3026. La red EDÉN administra el clima, la comida, la salud y la conducta, y ha declarado que la imperfección humana es un error. Adam Harlock no está de acuerdo. Lleva la Mágnum 2099, la última arma analógica, y quiere salir. EDÉN habla desde un monitor, con cara de smiley: sonríe mientras promete y enseña los dientes al terminar la frase.</p>
<div class="g">{f('01_titulo','Título. Izquierda y derecha cambian la dificultad.')}{f('01b_titulo_glitch','EDÉN termina la frase.')}</div>
<h2>Controles</h2><table>
<tr><th>Joystick (puerto 1)</th><td>Mueve a Adam en ocho direcciones. La Mágnum dispara sola hacia donde camina; parado, conserva la última dirección.</td></tr>
<tr><th>FIRE</th><td>Escudo: dura 0,7 segundos, para las balas y despide a los robots. Tarda 2,7 segundos en recargarse.</td></tr>
<tr><th>Espacio</th><td>Pausa.</td></tr><tr><th>ESC</th><td>Abandona la partida.</td></tr></table>
<h2>Marcador</h2><p>Arriba: puntos, multiplicador, vidas, arena y oleada, y récord. La barra de debajo es el escudo: azul y completa, listo; ámbar, recargando. La segunda línea es la voz de EDÉN.</p>
<h2>Puntos y vidas</h2><ul><li>Cada 12 robots seguidos sin caer sube el multiplicador, hasta ×5. Si Adam cae, vuelve a ×1.</li><li>Tres vidas al empezar y una más cada 30.000 puntos, hasta seis.</li><li>Al caer, Adam tiene 3 segundos de protección y aparta a los robots.</li><li>En la tercera oleada de cada arena cruza Michi. Si lo alcanzas, da 1.000 puntos y recarga el escudo.</li></ul>
<h2>Dificultad</h2><p><b>Entrenamiento</b>: robots más lentos y menos a la vez, sin récord. <b>Normal</b>. <b>Experto</b>: más rápidos, más a la vez y balas más veloces.</p><div class="n">2</div></section>
<section><h1>El catálogo de la felicidad</h1><table>
{bicho('VIG0','Vigilante','REPL-01','50','Persigue a Adam. A ratos rodea para cortarle el paso.')}
{bicho('INT0','Interceptor','REPL-02','100','Al acercarse se planta, enrojece y embiste en línea recta.')}
{bicho('CUS0','Custodio','REPL-03','200','Placa frontal: cuatro impactos de frente, dos por el lado que no cubre.')}
{bicho('CEN0','Centinela','COMP-04','150','Guarda la distancia. Se enciende y dispara una bala apuntada.')}
{bicho('DIS0','Disruptor','COMP-05','250','Pulso de aviso y salva de ocho balas en círculo.')}
{bicho('BAR0','Barrendero','COMP-06','150','Cruza en línea recta y gira al chocar.')}
{bicho('REP0','Reproductor','COMP-07','400','Fabrica drones mientras siga en pie. Aguanta seis impactos.')}
{bicho('EJE0','Ejecutor','REPL-08','300','Se detiene, calcula adónde va Adam y se lanza a ese punto.')}
{bicho('DRO0','Dron','','20','Pequeño y rápido. No cuenta para el multiplicador.')}
{bicho('INS','Inspector de Moral','arena 2','4.000','Ronda la franja central, dispara abanicos y salvas y trae drones.')}
{bicho('TOR0','Rector de Conducta','arena 3','4.000','Seis torretas que disparan por turno. La que va a disparar enrojece.')}
{bicho('NOD0','Corazón Administrativo','arena 4','4.000','Cuatro nodos protegen el núcleo. Al caer los cuatro, se abre.')}
{bicho('NOD0','EDÉN','arena 5','4.000','Cuatro emisores. Al destruirlos, el smiley enseña los dientes y el monitor se pone rojo unos segundos: ahí se dispara. Luego los repara.')}
</table><p style="margin-top:3mm"><small>Puntos sin multiplicador. Los de los grandes encuentros son la prima por superarlos.</small></p>
<div class="n">3</div></section>
<section><h1>Las cinco arenas</h1><p>Cada arena tiene cuatro oleadas. En las arenas 2 a 5, la cuarta es un gran encuentro.</p><div class="g m">
{f('11_jardines','1 · Jardines de la Concordia. Persecución y primeros Interceptores.')}
{f('21_galeria','2 · Galería de la Felicidad. Llegan los que disparan.')}
{f('31_correccion','3 · Pabellón de Corrección. Los campos rojos avisan, se encienden y matan.')}
{f('41_transito','4 · Anillo de Tránsito. Cintas que arrastran y compuertas que cambian la ruta.')}
{f('44_corazon_administrativo','El Corazón Administrativo, con el núcleo abierto.')}
{f('54_eden','5 · Núcleo EDÉN. Con el monitor en rojo es vulnerable.')}
{f('60_final_cupula','Final: EDÉN se apaga y la cúpula se abre.')}
{f('61_final_cielo','El cielo era de verdad.')}</div><div class="n">4</div></section>
<section><h1>Memoria técnica</h1>
<h2>Máquina</h2><p>Atari XL/XE de 64 KB, NTSC o PAL. El dossier pedía dar prioridad a 48 KB; no se ha podido. El monitor del título, las dos caras de EDÉN, sus frases y las fichas viven en la RAM que hay bajo el sistema operativo, y un 400/800 no la tiene.</p>
<h2>Pantalla</h2><ul><li>Mapa de bits ANTIC E de 160 × 168 con dos búferes. Los robots se dibujan en el oculto y se cambia de golpe: no parpadean.</li><li>Tres colores por arena, más el suelo por franjas con interrupciones de línea.</li><li>Adam son dos jugadores superpuestos que dan tres colores. El escudo usa los otros dos y las balas de la Mágnum, los cuatro misiles.</li></ul>
<h2>Velocidad</h2><ul><li>Adam, sus balas y el escudo van a 60 cuadros por segundo. Robots y balas enemigas, a 30.</li><li>Hasta 16 robots y 10 balas enemigas a la vez. Cada robot se guarda ya desplazado en sus cuatro posiciones, así se dibuja sin calcular nada.</li></ul>
<h2>Decisiones frente al dossier</h2><table><tr><th>Dossier</th><th>Juego</th></tr>
<tr><td>Recarga del escudo de 3 s</td><td>2,7 s, para que la barra llene justo el ancho de la pantalla.</td></tr>
<tr><td>Generadores o tiempo como fin de oleada</td><td>La oleada acaba al eliminarla. Los generadores quedan en los grandes encuentros.</td></tr>
<tr><td>Cuatro encuentros en cinco arenas</td><td>La primera arena no lleva jefe: cierra con un Reproductor.</td></tr>
<tr><td>Sin pista continua que fatigue</td><td>Hay música en título, fichas y final. En las oleadas solo efectos; en los jefes, un pulso grave.</td></tr></table>
<h2>Comprobado en el emulador atari800</h2><ul><li>Partidas completas automáticas, con Adam invencible, en NTSC y en PAL: entre 10 y 15 minutos, sin cuelgues. Se comprobó en cada una que el decorado no se estropea.</li><li>Ralentizaciones: entre ninguna y una docena de pasos lentos en toda la partida NTSC (sobre unos 20.000).</li><li>Arranque del disco, el cartucho y el XEX.</li></ul>
<p>No se ha probado en un Atari real. La dificultad es la que Tony probó y aprobó.</p>
<h2>Reconstruir</h2><p><code>fuentes/build.sh</code> con cc65 en <code>CC65=</code>. Los dibujos están en <code>gfx/</code>, las oleadas y los textos en <code>tools/gen.py</code> y la música en <code>tools/musica.py</code>.</p>
<div class="n">2026 · Tony C. Ware · 5</div></section>'''

import re,numpy as np
import arenas as AR,font as F
from smiley import cara
from atpic import preview4
import logo as LG
CSS,CAB,*SEC=H.split('<section'); INS,MEM=SEC[:3],SEC[3]
CSS=CSS.replace('</style>','.t{display:grid;gap:5mm 4mm;text-align:center;font-size:8.6pt;color:#b9c3d6}.t img{image-rendering:pixelated;display:block;margin:0 auto 1.5mm}.caja{background:#050817;border:.3mm solid #2b3763;padding:4mm}.u{display:grid;justify-items:center;gap:4mm}.u figure{width:76%}.u.w figure{width:60%}</style>')
im_=lambda n,a:Image.fromarray(a).save(f'{R}/doc/img/{n}.png')
for n in S: png(n,S[n])
for n in A: png('A_'+n,A[n])
def arena(n,i,v=()):
    c,D=AR.TODAS[i]();P=AR.PAL[i]
    for k in v:
        b=D[k][0];m=b!=AR.TODAS[i]()[0];c[m]=b[m]
    o=Image.new('RGB',(160,168));o.putdata([atari_rgb(P[3][y//16] if c[y,x]==0 else P[c[y,x]-1]) for y in range(168) for x in range(160)])
    o.resize((1100,672),0).save(f'{R}/doc/img/{n}.png')
for i in range(6): arena(f'ar{i}',i)
arena('ar2A',2,'AB');arena('ar3A',3,'AB');arena('ar3C',3,'C');arena('ar4C',4,'C')
i_,p_=LG.logo();preview4(i_,p_,4,6).save(R+'/doc/img/logo.png')
for k in (0,1):
    c=cara(72,76,37,mala=bool(k));C2={0:(5,8,23),1:atari_rgb(0x2C),2:atari_rgb(0x0A),3:atari_rgb(0x46 if k else 0x00)}
    o=Image.new('RGB',(72,76));o.putdata([C2[int(v)] for v in c.flat]);o.resize((72*12,76*7),0).save(f'{R}/doc/img/cara{k}.png')
fo=Image.new('RGB',(16*20,-(-len(F.ORDER)//16)*22),(5,8,23));fb=F.font_bytes()
for k in range(len(F.ORDER)):
    for y in range(8):
        for x in range(8):
            if fb[k*8+y]>>(7-x)&1: fo.paste((232,236,232),(k%16*20+4+x*1,k//16*22+4+y*2,k%16*20+5+x*1,k//16*22+6+y*2)) if 0 else fo.paste((232,236,232),(k%16*20+2+x*2,k//16*22+3+y*2,k%16*20+4+x*2,k//16*22+5+y*2))
fo.resize((fo.width*3,fo.height*3),0).save(R+'/doc/img/fuente.png')
g=Image.open(R+'/ref/michi_foto.jpg').convert('RGB').crop((250,70,963,930));g.save(R+'/doc/img/michi_foto.jpg',quality=88)
def sec(t,b): return f'><h1>{t}</h1>{b}</section>'
def spr(l,cols,h=17): return f'<div class="t caja" style="grid-template-columns:repeat({cols},minmax(0,1fr))">'+''.join(f'<div><img src="img/{n}.png" style="height:{h}mm">{t}</div>' for n,t in l)+'</div>'
def fig(n,t,w='100%'): return f'<figure><img src="img/{n}.png" style="width:{w}"><figcaption>{t}</figcaption></figure>'
def pal(i):
    p=AR.PAL[i];q=[('acento',p[0]),('claro',p[1]),('rojo',p[2])]+[(f'suelo {k+1}',c) for k,c in enumerate(dict.fromkeys(p[3]))]
    return '<p>'+' '.join(f'<span style="display:inline-block;width:7mm;height:4mm;vertical-align:middle;border:.2mm solid #667;background:rgb{atari_rgb(c)}"></span> <small>{n} <code>${c:02X}</code></small>&nbsp;&nbsp;' for n,c in q)+'</p>'
DN=['N','NE','E','SE','S','SO','O','NO'];FI=[AR.NOMBRES[i] for i in range(5)]
gen=open(R+'/tools/gen.py').read();ns={};exec('VIG,INT,CUS,CEN,DIS,BAR,REP,EJE,DRO=range(1,10)\n'+gen[gen.index('W=[[('):gen.index('nm=[]\nfor i,a in enumerate(W)')]+gen[gen.index('FRASES='):gen.index("\nM=['','OLEADA")],ns)
NB=['','Vigilante','Interceptor','Custodio','Centinela','Disruptor','Barrendero','Reproductor','Ejecutor','Dron'];JE=['','Inspector de Moral','Rector de Conducta','Corazón Administrativo','EDÉN']
def ol(w):
    a=w[-1];t=', '.join(f'{NB[a[k]]} ×{a[k+1]}' if a[k+1]<90 else f'{NB[a[k]]} sin límite' for k in range(0,len(a),2))
    j=w[0]&0x7F if w[0]&0x80 else 0; ms=w[1] if j else w[0]
    return (f'<b>{JE[j]}</b> · ' if j else '')+t,ms
tab='<table><tr><th>Arena</th><th>Oleada</th><th>Robots</th><th>A la vez</th></tr>'+''.join(f'<tr><td>{i+1}</td><td>{k+1}</td><td>{ol(w)[0]}</td><td>{ol(w)[1]}</td></tr>' for i,a in enumerate(ns['W']) for k,w in enumerate(a))+'</table>'
FR='<table>'+''.join(f'<tr><td>{a}</td><td style="color:#f08080">{b}</td></tr>' for a,b in ns['FRASES'])+'</table>'
AT=[
 sec('El logotipo y el título',fig('logo','Logotipo: letra inclinada con relieve. ERROR de oro a rojo; 3026 en azul cromado, con el cero barrado.')+'<h2>La pantalla</h2><div class="u">'+f('01_titulo','La cara amable.')+f('01b_titulo_glitch','El glitch, a medio cambio.')+'</div>'),
 sec('EDÉN','<p>La computadora es un smiley en un monitor. Sonríe con los ojos negros mientras promete; los ojos se encienden en rojo, la imagen se rompe y la otra cara termina la frase.</p><div class="g">'+fig('cara0','Cara amable.')+fig('cara1','Cara de verdad.')+'</div><h2>Lo que dice en el título</h2>'+FR),
 sec('Adam Harlock','<p>Tres colores con dos jugadores superpuestos: traje blanco, chaleco y pelo rojos, y piel donde coinciden. Ocho direcciones y tres pasos.</p>'+spr([(f'A_{a}{k}',f'{a} · {["quieto","paso 1","paso 2"][k]}') for k in range(3) for a in DN],4,24)+'<h2>Disparo y escudo</h2><p>La bala sale de la boca del cañón en las ocho direcciones, con un fogonazo en el primer instante. El escudo es un anillo azul que gira alrededor de Adam.</p>'),
 sec('Los robots','<p>Cada uno tiene dos pasos y, si ataca, una imagen de aviso en rojo. El color de acento cambia con la arena; aquí se ven en azul.</p>'+spr([('VIG0','Vigilante'),('VIG1','paso 2'),('INT0','Interceptor'),('INTW','aviso'),('CUS0','Custodio'),('CUSD','dañado'),('CEN0','Centinela'),('CENW','aviso'),('DIS0','Disruptor'),('DISW','aviso'),('BAR0','Barrendero'),('BAR1','paso 2'),('REP0','Reproductor'),('REP1','fabricando'),('EJE0','Ejecutor'),('EJEW','aviso'),('DRO0','Dron'),('DRO1','paso 2')],6,19)+'<h2>Llegada y destrucción</h2>'+spr([('BAL0','baliza 1'),('BAL1','baliza 2'),('EXP0','explosión 1'),('EXP1','explosión 2'),('EXP2','explosión 3')],5,22)),
 sec('Los grandes encuentros','<div class="g"><div class="t caja"><div><img src="img/INS.png" style="height:44mm">Inspector de Moral</div></div>'+spr([('TOR0','Torreta del Rector'),('TORW','aviso'),('NOD0','Nodo o emisor'),('NODW','aviso'),('NODD','dañado')],3,17)+'</div><div class="g" style="margin-top:5mm">'+f('24_inspector_de_moral','Inspector de Moral, arena 2.')+f('34_rector_de_conducta','Rector de Conducta, arena 3.')+f('44_corazon_administrativo','Corazón Administrativo, arena 4.')+f('54_eden','EDÉN, arena 5.')+'</div>')]
for i,(t,x) in enumerate((('Persecución entre jardineras y setos.',[('ar0','Decorado limpio.')]),('Tres pantallas de propaganda y dos puestos de servicio.',[('ar1','Decorado limpio.')]),('Dos cámaras de diagnóstico y campos rojos que se encienden por turnos.',[('ar2','Campos apagados.'),('ar2A','Campos encendidos. En el juego se alternan el central y los dos de abajo.')]),('Dos cintas que arrastran, compuertas y el núcleo en el centro.',[('ar3','Compuertas abiertas.'),('ar3A','Las dos parejas cerradas. En el juego se alternan.'),('ar3C','Núcleo abierto.')]),('El monitor de EDÉN preside la sala.',[('ar4','EDÉN cerrado.'),('ar4C','EDÉN vulnerable.')]))):
    a=f'<p>{t}</p>{pal(i)}<div class="{"u w" if i in (2,4) else "g"}">'+''.join(fig(*q) for q in x)+f({0:'11_jardines',1:'21_galeria',2:'31_correccion',3:'41_transito',4:'51_nucleo'}[i],'En partida.')+'</div>'
    AT.append((i,' '.join(FI[i]),a))
A2=AT[:5]
ar=AT[5:]
bl=lambda q:f'<h1>{q[0]+1} · {q[1]}</h1>{q[2]}'
A2.append('>'+bl(ar[0])+'<div style="height:9mm"></div>'+bl(ar[1])+'</section>')
A2+=['>'+bl(q)+'</section>' for q in ar[2:]]
A2.append(sec('El final','<div class="g">'+f('60_final_cupula','EDÉN se apaga y la cúpula se abre.')+f('61_final_cielo','El cielo era de verdad.')+f('62_creditos','Créditos.')+f('70_game_over','GAME OVER: EDÉN ya no disimula.')+f('02_ficha','Ficha de presentación de arena.')+f('04_catalogo','El catálogo de la felicidad.')+'</div>'))
A2.append(sec('Michi','<div class="g"><figure><img src="img/michi_foto.jpg" style="image-rendering:auto;height:96mm;width:auto"><figcaption>El original.</figcaption></figure>'+spr([('MID0','paso 1'),('MID1','paso 2'),('MII0','paso 1'),('MII1','paso 2')],2,32)+'</div><p style="margin-top:5mm">Casi blanco, con las puntas de las orejas y la cola oscuras y los ojos claros. Ojos, orejas y cola toman el acento de cada arena: el Atari no da para más colores ahí. Cruza cada arena en la tercera oleada, acompaña a Adam en el final y cierra los créditos en el papel de Michi.</p><h2>Letra del juego</h2>'+fig('fuente',f'{len(F.ORDER)} caracteres, con acentos, eñe y el smiley que precede a los mensajes de EDÉN.')))
MEM=MEM.replace('Se guarda','Se guarda')
MM=['><h1>Memoria del proyecto</h1><h2>De dónde sale</h2><p>ERROR 3026 parte del paquete de diseño de Tony C. Ware (dossier, manual, atlas y arenas de concepto, revisión 1.1) y del banco de trabajo de VÓRTICE 6. Se hizo entero en el Atari de 8 bits, con motor nuevo.</p><h2>Cómo fue creciendo</h2><table><tr><th>Etapa</th><th>Qué cambió</th></tr><tr><td>Primera versión</td><td>Cinco arenas, ocho robots, cuatro grandes encuentros y final. Título con la carátula pasada a píxeles.</td></tr><tr><td>EDÉN smiley</td><td>Idea de Tony: fuera el dibujo del título; un monitor con un smiley que falla, enciende los ojos y amenaza. Pasa a ser EDÉN en todo el juego.</td></tr><tr><td>Logotipo y disparo</td><td>Logotipo dibujado desde cero. Las balas salen del cañón, con fogonazo. Michi, redibujado.</td></tr><tr><td>V1.0</td><td>Visto bueno de Tony el 26 de diciembre de 2026. El programa es el mismo que aprobó, sin tocar un byte.</td></tr></table><h2>Fallos que costaron</h2><ul><li><b>Robots atascados tras los obstáculos.</b> Rodean por un lado fijo hasta que el camino queda libre y dan la vuelta si topan.</li><li><b>Mellas en las paredes.</b> Una bala borra dos bytes aunque ocupe uno: el choque se mira con un píxel de margen.</li><li><b>Muertes encadenadas.</b> Al levantarse, Adam aparta a los robots mientras dura la protección.</li><li><b>El último robot se escondía.</b> Cuando quedan uno o dos, atacan sin rodeos.</li><li><b>La pausa no se quitaba.</b> Con interrupción propia hay que descontar KEYDEL o el sistema ignora la segunda pulsación.</li><li><b>EDÉN invencible.</b> Al redibujarlo, la base del monitor era igual abierta que cerrada y no contaba como núcleo. Ahora se enciende la caja entera.</li></ul></section>',
 MEM,
 '><h1>Oleadas en Normal</h1>'+tab.replace('<table>','<table class="ol">')+'<p style="margin-top:2mm"><small>Entrenamiento admite dos robots menos a la vez y Experto, dos más.</small></p></section>',
 '><h1>Mapa de memoria</h1><table><tr><th>Dirección</th><th>Contenido</th></tr>'+''.join(f'<tr><td><code>{a}</code></td><td>{b}</td></tr>' for a,b in (('$0080-$00D2','Página cero: Adam, balas, punteros'),('$0480-$069C','Robots, balas enemigas, sonido'),('$0700-$1FFF','Robots desplazados, 39 de 42 tablas'),('$2000-$21FF','Letra'),('$2200-$7F17','Programa, decorados, textos y música'),('$8010-$9A4F','Pantalla 1'),('$9A50-$9FEB','Resto de tablas, mapa, listas de ANTIC y marcador'),('$A010-$BA4F','Pantalla 2'),('$BB00-$BFFF','Jugadores y misiles'),('$D800-$F6B6','Bajo el sistema: título, caras de EDÉN, fichas y robots sin desplazar')))+'</table><h2>Formatos</h2><table><tr><th>XEX</th><td>32.494 bytes. Apaga el BASIC solo.</td></tr><tr><th>ATR</th><td>Disco autoarrancable sin DOS: 254 sectores de los 255 que admite ese arranque. Para crecer hará falta un cargador propio.</td></tr><tr><th>CAR</th><td>AtariMax de 128 KB, con sitio libre.</td></tr></table></section>']
def pdf(n,secs):
    b=[]
    for k,s_ in enumerate(secs):
        s_=re.sub(r'<div class="n">.*?</div>','',s_); b.append('<section'+s_.replace('</section>',f'<div class="n">ERROR 3026 · V1.0 · 2026 Tony C. Ware · {k+2}</div></section>'))
    open(f'{R}/doc/{n}.html','w').write(CSS.replace('</style>','.ol td,.ol th{padding:1.35mm 2mm}</style>')+'<section'+CAB+''.join(b))
    subprocess.run(['google-chrome','--headless','--no-sandbox','--disable-gpu','--no-pdf-header-footer',f'--print-to-pdf={R}/doc/ERROR_3026_{n}.pdf',f'file://{R}/doc/{n}.html'],stderr=subprocess.DEVNULL)
pdf('Instrucciones',INS);pdf('Atlas',A2);pdf('Memoria',MM)
