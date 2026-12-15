# Build "OStim Beast Form - ABC Cocks.esp": Beast Form's werewolf cock (ARMA 0x833) and aroused Vampire Lord body (ARMA 0x834)
# pointed at BakaFactory ABC's meshes (installed separately). Masters: the core's masters + the core (+ extra plugins whose
# version of 0x833 must be overridden, with their masters).
# usage: make_abc_patch.py <tools dir> <core.esp> <out.esp> [extra.esp ...]
import sys,struct,zlib
sys.path.insert(0,sys.argv[1]); import esp_dump as E
core,out,extras=sys.argv[2],sys.argv[3],sys.argv[4:]
d=open(core,'rb').read(); hsz=struct.unpack('<I',d[4:8])[0]
masters,_,_=E.load(core); me=core.replace('\\','/').split('/')[-1]
def z(s): return s.encode('cp1252')+b'\0'
def sub(t,v): return t+struct.pack('<H',len(v))+v
recs={}
def walk(a,b):
    j=a
    while j<b:
        t=d[j:j+4]; s=struct.unpack('<I',d[j+4:j+8])[0]
        if t==b'GRUP': walk(j+24,j+s); j+=s; continue
        fid=struct.unpack('<I',d[j+12:j+16])[0]
        if t==b'ARMA' and (fid&0xFFFFFF) in (0x833,0x834) and (fid>>24)==len(masters):
            recs[fid&0xFFFFFF]=(bytearray(d[j:j+24]),d[j+24:j+24+s])
        j+=24+s
walk(24+hsz,len(d))
assert set(recs)=={0x833,0x834}, recs.keys()
NEW={0x833:'MoreNastyCritters\\werewolf\\Addon_Dog_Red_Hard.nif',0x834:'MoreNastyCritters\\vampirelord\\vampirelord_Hard.nif'}
def rebuild(key):
    hdr,body=recs[key]; fl=struct.unpack('<I',hdr[8:12])[0]
    if fl&0x40000: body=zlib.decompress(body[4:]); fl&=~0x40000
    sl=E.subs(body); n=0; out=[]
    for k,v in sl:
        if k==b'MOD2': v=z(NEW[key]); n+=1
        elif k==b'MO2T': continue          # texture hashes of the old mesh
        out.append((k,v))
    assert n==1,(hex(key),[k for k,_ in sl])
    nb=b''.join(sub(k,v) for k,v in out); hdr=bytearray(hdr); struct.pack_into('<II',hdr,4,len(nb),fl)
    return bytes(hdr)+nb
allm=list(masters)+[me]
for x in extras:
    xm,_,_=E.load(x)
    for m in xm:
        if m not in allm: allm.append(m)
    allm.append(x.replace('\\','/').split('/')[-1])
# the core must keep the index its own records use
assert allm.index(me)==len(masters)
def grup(label,rec): return b'GRUP'+struct.pack('<I',24+len(rec))+label+struct.pack('<IHHHH',0,0,0,0,0)+rec
hedr=sub(b'HEDR',struct.pack('<fII',1.71,2,0x800))+sub(b'CNAM',z('That Guy (Coronerra)'))+sub(b'SNAM',z("OStim Beast Form: use BakaFactory's ABC werewolf cock and aroused Vampire Lord body (install ABC separately). Load last."))
for m in allm: hedr+=sub(b'MAST',z(m))+sub(b'DATA',b'\0'*8)
tes4=b'TES4'+struct.pack('<I',len(hedr))+struct.pack('<I',0x200)+struct.pack('<I',0)+struct.pack('<I',0)+struct.pack('<HH',44,0)+hedr
open(out,'wb').write(tes4+grup(b'ARMA',rebuild(0x833)+rebuild(0x834)))
m2,r2,fl=E.load(out)
print(out.replace('\\','/').split('/')[-2],'flags',hex(fl),'masters',m2)
for t,f,b in r2: print('  ',t,E.owner(f,m2,'x'),[v.rstrip(b'\0').decode() for k,v in E.subs(b) if k==b'MOD2'])
