"""Move the werewolf teeth mesh's tongue (the vertices on the mouth texture's tongue patch) from NPC Jaw onto the
WWTongue chain. Only skin weights change: vertex count/order (the .tri lipsync morphs) and UVs stay the same.
usage: rig_teeth_tongue.py <toolsdir> <skeleton.nif> <werewolfteeth.nif in> <out.nif>"""
import sys,struct,numpy as np
sys.path.insert(0,sys.argv[1]); import nif_skel; from xf import worlds; from nifio import Nif; from headskin import partition
CH=['WWTongue Base','WWTongue 2','WWTongue 3','WWTongue 4','WWTongue 5']
sk=nif_skel.read(sys.argv[2]); W=worlds(sk,False); n=Nif(sys.argv[3])
si_=[i for i in range(len(n.blocks)) if n.btype(i)=='BSDynamicTriShape']; assert len(si_)==1; shp=si_[0]
b=n.blocks[shp]; ne=struct.unpack_from('<I',b,4)[0]; o=8+4*ne+4+4+52+4+16; skin=struct.unpack_from('<i',b,o)[0]
sb=n.blocks[skin]; assert n.btype(skin)=='NiSkinInstance'
dref,pref,root,nb=struct.unpack_from('<iiiI',sb,0); bones=list(struct.unpack_from('<%di'%nb,sb,16))
names=[n.strings[struct.unpack_from('<i',n.blocks[x],0)[0]] for x in bones]; assert names==['NPC Head [Head]','NPC Jaw [Jaw]'],names
pb=n.blocks[pref]; pa=partition(pb); assert len(pa['parts'])==1; p=pa['parts'][0]; nv=pa['ds']//pa['vs']; vs=pa['vs']; d0=pa['desc']
uvo=((d0>>8)&0xF)*4; sko=((d0>>28)&0xF)*4
uv=np.array([np.frombuffer(bytes(pb[pa['vstart']+vs*k+uvo:pa['vstart']+vs*k+uvo+4]),'<f2') for k in range(nv)],float)
P=np.array([struct.unpack_from('<3f',b,o+12+8+2+2+4+4+4+16*k) for k in range(nv)])
sr=np.array(struct.unpack_from('<9f',b,16+12)).reshape(3,3); st=np.array(struct.unpack_from('<3f',b,16)); assert np.allclose(sr,np.eye(3),atol=1e-4)
Pw=P+st   # the shape's own offset: skin data maps shape space to bone space
tg=(uv[:,0]>0.76)&(uv[:,1]>0.38)&(uv[:,1]<0.85)
# keep only the tongue itself: pieces of the patch with 3+ vertices (single gum vertices that share the patch stay on the jaw)
pt_=[p['vmap'][x] for x in struct.unpack_from('<%dH'%(3*p['nt']),pb,p['w_off']+4*p['nv']*p['wpv']*p['hvw']+2*p['ns']+1)]
par={k:k for k in np.where(tg)[0]}
def root_(x):
    while par[x]!=x: x=par[x]
    return x
for j in range(p['nt']):
    tr=pt_[3*j:3*j+3]
    if all(tg[x] for x in tr):
        for x in tr[1:]: par[root_(x)]=root_(tr[0])
size={}
for k in par: size[root_(k)]=size.get(root_(k),0)+1
for k in list(par):
    if size[root_(k)]<3: tg[k]=False
# seam duplicates of tongue verts move with them
for k in np.where(~tg)[0]:
    if np.min(np.linalg.norm(P[tg]-P[k],axis=1))<1e-3: tg[k]=True
C=np.array([W[k][1] for k in CH])
def weights(x):
    best=None
    for i in range(4):
        a,c=C[i],C[i+1]; v=c-a; t=float(np.dot(x-a,v)/np.dot(v,v)); tc=min(max(t,0),1); d=np.linalg.norm(x-(a+tc*v))
        if best is None or d<best[0]: best=(d,i,t)
    _,i,t=best
    if i==3 and t>1: return {4:1.0}
    t=min(max(t,0),1); w={i:1.0}
    if t>0.7: f=min((t-0.7)/0.6,0.5); w={i:1-f,i+1:f}
    elif t<0.3 and i>0: f=min((0.3-t)/0.6,0.5); w={i:1-f,i-1:f}
    return w
TW={k:weights(Pw[k]) for k in np.where(tg)[0]}
# where the tongue meets the mouth floor, its edge vertices stay half on the Jaw so the join bends instead of tearing
EDGE=set()
for j in range(p['nt']):
    tr=pt_[3*j:3*j+3]
    if 0<sum(tg[x] for x in tr)<3: EDGE.update(x for x in tr if tg[x])
for k in EDGE: TW[k]={bi:w*0.5 for bi,w in TW[k].items()}
# 1. bone nodes (copies of the Jaw node, renamed, placed at the skeleton's world transform), children of the root
jaw_node=n.blocks[bones[1]]; newb=[]
for nm in CH:
    nd=bytearray(jaw_node); struct.pack_into('<i',nd,0,n.string(nm))
    ne2=struct.unpack_from('<I',nd,4)[0]; q=8+4*ne2+4+4
    R,t,s=W[nm]; struct.pack_into('<3f',nd,q,*t); struct.pack_into('<9f',nd,q+12,*R.reshape(-1)); struct.pack_into('<f',nd,q+48,s)
    newb.append(n.add_block('NiNode',nd))
rb=n.blocks[0]; ne0=struct.unpack_from('<I',rb,4)[0]; q=8+4*ne0+4+4+52+4; nc=struct.unpack_from('<I',rb,q)[0]
kids=list(struct.unpack_from('<%di'%nc,rb,q+4))+newb
n.blocks[0]=rb[:q]+struct.pack('<I',len(kids))+struct.pack('<%di'%len(kids),*kids)+rb[q+4+4*nc:]
# 2. skin instance
n.blocks[skin]=bytearray(struct.pack('<iiiI',dref,pref,root,nb+5)+struct.pack('<%di'%(nb+5),*(bones+newb)))
# 3. skin data
db=n.blocks[dref]
nbd,hw=struct.unpack_from('<IB',db,52); assert nbd==2 and hw==1
q=57; ents=[]
for k in range(2):
    head=db[q:q+68]; cnt=struct.unpack_from('<H',db,q+68)[0]; w=[struct.unpack_from('<Hf',db,q+70+6*j) for j in range(cnt)]; q+=70+6*cnt; ents.append([bytearray(head),w])
assert q==len(db)
ents[1][1]=[(v,w) for v,w in ents[1][1] if v not in TW]+[(int(v),0.5) for v in sorted(EDGE)]   # tongue verts leave the Jaw (edge verts keep half)
ents[0][1]=[(v,w) for v,w in ents[0][1] if v not in TW]   # and the Head, if any
for bi,nm in enumerate(CH):
    R,t,s=W[nm]; iR=R.T; it=-iR@t+iR@st
    vl=[(int(v),float(w[bi])) for v,w in sorted(TW.items()) if bi in w]
    pts=np.array([iR@P[v]+it for v,_ in vl]) if vl else np.zeros((1,3)); c=pts.mean(0); r=float(np.max(np.linalg.norm(pts-c,axis=1)))+0.5
    head=struct.pack('<9f',*iR.reshape(-1))+struct.pack('<3f',*it)+struct.pack('<f',1.0)+struct.pack('<4f',*c,r)
    ents.append([bytearray(head),vl])
out=bytearray(db[:52])+struct.pack('<IB',len(ents),1)
for head,w in ents: out+=head+struct.pack('<H',len(w))+b''.join(struct.pack('<Hf',v,x) for v,x in w)
n.blocks[dref]=out
# 4. partition: bones list 0..6, per-vertex weights/indices, global vertex data weights
assert p['bones']==[0,1] and p['wpv']==4 and p['hvw'] and p['hbi']
inv={g:l for l,g in enumerate(p['vmap'])}
def pack_vertex(k,ws):  # ws: list of (bone,weight) sorted desc, up to 4
    ws=sorted(ws,key=lambda x:-x[1])[:4]; tot=sum(w for _,w in ws); ws=[(bb,w/tot) for bb,w in ws]+[(0,0.0)]*(4-len(ws))
    return ws
newpb=bytearray(pb)
for k,w in TW.items():
    ws=pack_vertex(k,[(2+bi,x) for bi,x in w.items()]+([(1,0.5)] if k in EDGE else []))
    l=inv[int(k)]
    struct.pack_into('<4f',newpb,p['w_off']+16*l,*[x for _,x in ws])
    struct.pack_into('<4B',newpb,p['bi_off']+4*l,*[bb for bb,_ in ws])
    base=pa['vstart']+vs*int(k)+sko
    newpb[base:base+8]=np.array([x for _,x in ws],dtype='<f2').tobytes(); struct.pack_into('<4B',newpb,base+8,*[bb for bb,_ in ws])
# rebuild the partition header with 7 bones (the bones list sits right after the 5 ushorts of the part header)
ph=pa['vstart']+pa['ds']
nvp,ntp,nbp,nsp,wpv=struct.unpack_from('<5H',newpb,ph); assert nbp==2
newpb=newpb[:ph]+struct.pack('<5H',nvp,ntp,7,nsp,wpv)+struct.pack('<7H',*range(7))+newpb[ph+10+4:]
n.blocks[pref]=newpb
n.save(sys.argv[4])
print('edge verts half on the jaw',len(EDGE),'| tongue verts',len(TW),'of',nv,'| per bone',{CH[i]:sum(1 for w in TW.values() if i in w) for i in range(5)})
