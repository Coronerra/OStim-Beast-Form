# Append a master to a plugin's header (only for plugins with no records of their own), in place.
# usage: add_master.py <tools dir> <plugin.esp> <master>
import sys,struct
sys.path.insert(0,sys.argv[1]); import esp_dump as E
p=sys.argv[2]; new=sys.argv[3]
masters,recs,_=E.load(p)
assert new not in masters
own=[hex(f) for t,f,b in recs if (f>>24)>=len(masters)]
assert not own,('has own records',own)
d=bytearray(open(p,'rb').read())
hsz=struct.unpack('<I',d[4:8])[0]
hdr=bytes(d[24:24+hsz])
# insert after the last MAST/DATA pair
i=0; last=None
while i<len(hdr):
    t=hdr[i:i+4]; n=struct.unpack('<H',hdr[i+4:i+6])[0]
    if t==b'DATA' and last is not None and last==i: last=i+6+n
    if t==b'MAST': last=i+6+n
    i+=6+n
add=b'MAST'+struct.pack('<H',len(new)+1)+new.encode()+b'\0'+b'DATA'+struct.pack('<H',8)+b'\0'*8
nh=hdr[:last]+add+hdr[last:]
struct.pack_into('<I',d,4,len(nh))
d[24:24+hsz]=nh
open(p,'wb').write(d)
print(p.replace('\\','/').split('/')[-1],'masters',E.load(p)[0])
