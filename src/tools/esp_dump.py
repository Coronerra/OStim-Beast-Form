import sys,struct,zlib
def load(p):
    d=open(p,'rb').read(); hsz=struct.unpack('<I',d[4:8])[0]; hd=d[24:24+hsz]
    masters=[]; i=0
    while i<len(hd):
        t=hd[i:i+4]; n=struct.unpack('<H',hd[i+4:i+6])[0]
        if t==b'MAST': masters.append(hd[i+6:i+6+n].rstrip(b'\0').decode())
        i+=6+n
    recs=[]
    def walk(a,b):
        j=a
        while j<b:
            t=d[j:j+4]; s=struct.unpack('<I',d[j+4:j+8])[0]
            if t==b'GRUP': walk(j+24,j+s); j+=s; continue
            fl,fid=struct.unpack('<II',d[j+8:j+16]); body=d[j+24:j+24+s]
            if fl&0x40000: body=zlib.decompress(body[4:])
            recs.append((t.decode(),fid,body)); j+=24+s
    walk(24+hsz,len(d)); return masters,recs,struct.unpack('<I',d[8:12])[0]
def subs(body):
    i=0; out=[]
    while i<len(body):
        t=body[i:i+4]; n=struct.unpack('<H',body[i+4:i+6])[0]
        if t==b'XXXX': n=struct.unpack('<I',body[i+6:i+10])[0]; i+=10; t=body[i:i+4]; i+=6; out.append((t,body[i:i+n])); i+=n; continue
        out.append((t,body[i+6:i+6+n])); i+=6+n
    return out
def owner(fid,masters,me):
    idx=fid>>24; return (masters[idx] if idx<len(masters) else me)+':%06X'%(fid&0xFFFFFF)
if __name__=='__main__':
    for p in sys.argv[1:]:
        m,r,fl=load(p); me=p.replace('\\','/').split('/')[-1]
        print('###',me,'flags',hex(fl),'masters',m)
        for t,fid,b in r:
            sl=subs(b); ed=[v for k,v in sl if k==b'EDID']
            print('  ',t,owner(fid,m,me),ed[0].rstrip(b'\0').decode('cp1252') if ed else '', [k.decode() for k,_ in sl][:40] if t=='RACE' else '')
