# Build "OStim Beast Form - Her Werewolf.esp" from a Beast Form core: its RACE WerewolfBeastRace with the female skeleton from Her Werewolf,
# and its ARMA NakedTorsoWerewolfBeast with the female body back on the vanilla path. Masters: the core's masters + the core + HerWerewolf.esp.
import sys,struct,zlib
sys.path.insert(0,sys.argv[1]); import esp_dump as E
core,out=sys.argv[2],sys.argv[3]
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
        if (t,fid&0xFFFFFF) in ((b'RACE',0xCDD84),(b'ARMA',0xCDD87)) and (fid>>24)<len(masters):
            recs[t]=(bytearray(d[j:j+24]),d[j+24:j+24+s])
        j+=24+s
walk(24+hsz,len(d))
assert b'RACE' in recs and b'ARMA' in recs, list(recs)
def rebuild(t,hdr,body,fix):
    fl=struct.unpack('<I',hdr[8:12])[0]
    if fl&0x40000: body=zlib.decompress(body[4:]); fl&=~0x40000
    sl=E.subs(body); sl=fix(sl)
    nb=b''.join(sub(k,v) for k,v in sl); hdr=bytearray(hdr); struct.pack_into('<II',hdr,4,len(nb),fl)
    return bytes(hdr)+nb
def fixrace(sl):
    out=[]; mode=None; done=False
    for k,v in sl:
        if k in (b'MNAM',b'FNAM'): mode=k
        if k==b'ANAM' and mode==b'FNAM' and not done:
            v=z('Actors\\WerewolfBeast\\Character Assets\\skeleton_female.nif'); done=True
        out.append((k,v))
    assert done; return out
FEM=z('actors\\werewolfbeast\\character assets\\femalebodywerewolf_1.nif')
def fixarma(sl):
    return [(k,FEM if k in (b'MOD3',b'MOD5') else v) for k,v in sl]
race=rebuild(b'RACE',*recs[b'RACE'],fixrace); arma=rebuild(b'ARMA',*recs[b'ARMA'],fixarma)
def grup(label,rec): return b'GRUP'+struct.pack('<I',24+len(rec))+label+struct.pack('<IHHHH',0,0,0,0,0)+rec
allm=masters+[me,'HerWerewolf.esp']
hedr=sub(b'HEDR',struct.pack('<fII',1.71,2,0x800))+sub(b'CNAM',z('That Guy (Coronerra)'))+sub(b'SNAM',z('OStim Beast Form: Her Werewolf (Saruzoru) female skeleton and body with Beast Form\'s werewolf race. Load after HerWerewolf.esp and every Beast Form plugin.'))
for m in allm: hedr+=sub(b'MAST',z(m))+sub(b'DATA',b'\0'*8)
tes4=b'TES4'+struct.pack('<IIIHH',len(hedr),0x200,0,0,44)+b'\0\0\0\0'[:0]
tes4=b'TES4'+struct.pack('<I',len(hedr))+struct.pack('<I',0x200)+struct.pack('<I',0)+struct.pack('<I',0)+struct.pack('<HH',44,0)+hedr
body=grup(b'RACE',race)+grup(b'ARMA',arma)
open(out,'wb').write(tes4+body)
m2,r2,fl=E.load(out); print(out.split('/')[-2],'flags',hex(fl),'masters',m2,'records',[(t,E.owner(f,m2,'x')) for t,f,_ in r2])
