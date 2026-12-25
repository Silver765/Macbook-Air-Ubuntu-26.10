# readrec.py DEVICE_OR_FILE [offset]: print the crash recorder's slots, newest last
import sys
f=open(sys.argv[1],'rb',buffering=0); o=int(sys.argv[2]) if len(sys.argv)>2 else 0
def rd(a,l):
    f.seek(o+a); b=b''
    while len(b)<l:
        r=f.read(l-len(b))
        if not r: break
        b+=r
    return b
h=rd(0,4096); print('magic ok' if h.startswith(b'T2-BOOTREC-AREA-1\n') else 'NO MAGIC')
s=[]
for i in range(7):
    d=rd((1<<20)+i*(2<<20),2<<20).rstrip(b'\0')
    if d.startswith(b'T2REC '): s.append((int(d.split(b'\n',1)[0][6:]),d.decode('utf-8','replace')))
for n,t in sorted(s): print(f'##### start {n}: {len(t)} chars'); print(t)
