# Add an additional race (MODL) to an ARMA record in a plugin, in place; fixes the record and its parent GRUP sizes.
# usage: add_arma_race.py <tools dir> <plugin.esp> <arma local id hex> <race master file> <race local id hex>
import sys,struct,zlib
sys.path.insert(0,sys.argv[1]); import esp_dump as E
p=sys.argv[2]; aid=int(sys.argv[3],16); rmast=sys.argv[4]; rid=int(sys.argv[5],16)
masters,_,_=E.load(p); me=p.replace('\\','/').split('/')[-1]
d=bytearray(open(p,'rb').read())
assert rmast in masters,(rmast,masters)
race=(masters.index(rmast)<<24)|rid
found=[]
def walk(a,b,parents):
    j=a
    while j<b:
        t=bytes(d[j:j+4]); s=struct.unpack('<I',d[j+4:j+8])[0]
        if t==b'GRUP':
            walk(j+24,j+s,parents+[j]); j+=s; continue
        fid=struct.unpack('<I',d[j+12:j+16])[0]
        if t==b'ARMA' and (fid&0xFFFFFF)==aid:
            found.append((j,s,parents))
        j+=24+s
hsz=struct.unpack('<I',d[4:8])[0]
walk(24+hsz,len(d),[])
assert len(found)==1,found
j,s,parents=found[0]
fl=struct.unpack('<I',d[j+8:j+12])[0]
body=bytes(d[j+24:j+24+s])
if fl&0x40000:
    body=zlib.decompress(body[4:]); fl&=~0x40000
sl=E.subs(body)
have=[struct.unpack('<I',v[:4])[0] for k,v in sl if k==b'MODL']
if race in have:
    print(me,'already has it'); sys.exit(0)
nb=body+b'MODL'+struct.pack('<H',4)+struct.pack('<I',race)
delta=len(nb)-s
struct.pack_into('<II',d,j+4,len(nb),fl)
d[j+24:j+24+s]=nb
for g in parents:
    gs=struct.unpack('<I',d[g+4:g+8])[0]; struct.pack_into('<I',d,g+4,gs+delta)
open(p,'wb').write(d)
m2,r2,_=E.load(p)
for t,f,b in r2:
    if t=='ARMA' and (f&0xFFFFFF)==aid:
        print(me,'races',[E.owner(struct.unpack('<I',v[:4])[0],m2,me) for k,v in E.subs(b) if k in (b'RNAM',b'MODL')],'| records',len(r2))
