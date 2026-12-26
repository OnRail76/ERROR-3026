"""Convierte saltos condicionales fuera de alcance (que senala ca65) en salto invertido + jmp."""
import re,subprocess,sys
INV=dict(beq='bne',bne='beq',bcc='bcs',bcs='bcc',bmi='bpl',bpl='bmi')
for it in range(40):
    r=subprocess.run(['./build.sh'],capture_output=True,text=True,env=dict(__import__('os').environ,NOGEN='1'));t=r.stdout+r.stderr
    L=[]
    for m in re.finditer(r'(src/\w+\.s):(\d+): Error: Range error',t): L.append((m[1],int(m[2])))
    if not L: print(t[-900:]);break
    for f in {f for f,_ in L}:
        s=open(f).read().split('\n')
        for n in sorted({n for g,n in L if g==f},reverse=True):
            m=re.match(r'^(\S*\s+)(b\w\w)(\s+)(\S+)(.*)$',s[n-1]); assert m,(f,n,s[n-1])
            s[n-1]=f"{m[1]}{INV[m[2]]}{m[3]}*+5{m[5]}\n        jmp {m[4]}"; print(f,n,m[2],m[4])
        open(f,'w').write('\n'.join(s))
