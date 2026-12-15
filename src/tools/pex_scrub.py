"""Set every .pex header's source to its bare file name and user / machine to empty. usage: pex_scrub.py <dir>"""
import struct,sys,os
n=0
for root,_,files in os.walk(sys.argv[1]):
    for f in files:
        if not f.lower().endswith('.pex'): continue
        p=os.path.join(root,f); d=open(p,'rb').read()
        if d[:4]!=b'\xfa\x57\xc0\xde': print('not pex',p); continue
        i=16; vals=[]
        for _ in range(3):
            l=struct.unpack('>H',d[i:i+2])[0]; vals.append(d[i+2:i+2+l]); i+=2+l
        src=os.path.basename(vals[0].decode('cp1252').replace('\\','/')).encode('cp1252')
        new=b''.join(struct.pack('>H',len(v))+v for v in (src,b'',b''))
        open(p,'wb').write(d[:16]+new+d[i:]); n+=1
print(n,'pex scrubbed')
