"""Fit the body's 'Collision Tongue' (SMP collision, on the WWTongue bones) onto the visible tongue of werewolfteeth.nif.
Only vertex positions change (same vertices, triangles, bones and weights); each bone's bounding sphere is recomputed.
usage: fit_collision_tongue.py <toolsdir> <skeleton.nif> <werewolfteeth.nif (1.1.8)> <body.nif in> <body.nif out>"""
import sys,struct,numpy as np
sys.path.insert(0,sys.argv[1]); import nif_skel; from xf import worlds; from nifio import Nif; from headskin import partition
CH=['WWTongue Base','WWTongue 2','WWTongue 3','WWTongue 4','WWTongue 5']
W=worlds(nif_skel.read(sys.argv[2]),False); C=np.array([W[k][1] for k in CH]); E=np.array([1.0,0,0])
seg=[np.linalg.norm(C[i+1]-C[i]) for i in range(4)]; cum=np.concatenate([[0],np.cumsum(seg)])
def frame(i):
    d=(C[i+1]-C[i])/seg[i]; n=np.cross(E,d); return d,n/np.linalg.norm(n)
def to_suv(x):
    best=None
    for i in range(4):
        d,n=frame(i); t=np.dot(x-C[i],d); tc=min(max(t,0),seg[i]); dist=np.linalg.norm(x-(C[i]+tc*d))
        if best is None or dist<best[0]: best=(dist,i,t)
    _,i,t=best; d,n=frame(i); foot=C[i]+t*d
    return cum[i]+t, float(x[0]), float(np.dot(x-foot,n))
def from_suv(s,u,v):
    i=int(np.clip(np.searchsorted(cum,s)-1,0,3)); d,n=frame(i); return C[i]+(s-cum[i])*d+u*E+v*n
# visible tongue = the teeth mesh's vertices on the tongue bones
t=Nif(sys.argv[3]); ti=[i for i in range(len(t.blocks)) if t.btype(i)=='BSDynamicTriShape'][0]; tb=t.blocks[ti]
st=np.array(struct.unpack_from('<3f',tb,16)); TP=np.array([struct.unpack_from('<3f',tb,124+16*k) for k in range(827)])+st
tpa=partition(t.blocks[6]); tp=tpa['parts'][0]; tpb=t.blocks[6]; vis=[]
for l in range(tp['nv']):
    ws=struct.unpack_from('<4f',tpb,tp['w_off']+16*l); bi=tpb[tp['bi_off']+4*l:tp['bi_off']+4*l+4]
    if sum(w for w,k in zip(ws,bi) if tp['bones'][k]>=2)>0.75: vis.append(TP[tp['vmap'][l]])
VS=np.array([to_suv(x) for x in vis])
NB=8
def profile(A):
    s0,s1=A[:,0].min(),A[:,0].max(); edges=np.linspace(s0,s1,NB+1); prof=[]
    for j in range(NB):
        m=(A[:,0]>=edges[j]-1e-6)&(A[:,0]<=edges[j+1]+1e-6)
        if not m.any(): prof.append(prof[-1] if prof else (0,1,1)); continue
        prof.append(((A[m,2].min()+A[m,2].max())/2, max((A[m,2].max()-A[m,2].min())/2,0.75), max(np.abs(A[m,1]).max(),1.0)))
    cen=(edges[:-1]+edges[1:])/2; prof=np.array(prof)
    return s0,s1,lambda s:np.array([np.interp(s,cen,prof[:,k]) for k in range(3)])
vs0,vs1,vprof=profile(VS)
# body
n=Nif(sys.argv[4]); idx=[i for i in range(len(n.blocks)) if n.btype(i)=='BSTriShape' and n.strings[struct.unpack_from('<i',n.blocks[i],0)[0]]=='Collision Tongue']
assert len(idx)==1; b=n.blocks[idx[0]]; ne=struct.unpack_from('<I',b,4)[0]
bst=np.array(struct.unpack_from('<3f',b,8+4*ne+8)); assert np.allclose(bst,0,atol=1e-4)
o=8+4*ne+4+4+52+4+16; skin=struct.unpack_from('<i',b,o)[0]; sb=n.blocks[skin]
dref,pref=struct.unpack_from('<ii',sb,0); nbn=struct.unpack_from('<I',sb,12)[0]
bnames=[n.strings[struct.unpack_from('<i',n.blocks[x],0)[0]] for x in struct.unpack_from('<%di'%nbn,sb,16)]; assert sorted(bnames)==sorted(CH),bnames
pb=bytearray(n.blocks[pref]); pa=partition(pb); vsz=pa['vs']; nv=pa['ds']//vsz; assert (pa['desc']>>44)&1
P=np.array([struct.unpack_from('<3f',pb,pa['vstart']+vsz*k) for k in range(nv)])
CS=np.array([to_suv(x) for x in P]); cs0,cs1,cprof=profile(CS)
NP=np.zeros_like(P)
for k,(s,u,v) in enumerate(CS):
    s2=vs0+(s-cs0)/(cs1-cs0)*(vs1-vs0); cc,ch,cu=cprof(s); vc,vh,vu=vprof(s2)
    NP[k]=from_suv(s2,u/cu*vu,vc+(v-cc)/ch*vh)
for k in range(nv): struct.pack_into('<3f',pb,pa['vstart']+vsz*k,*NP[k])
n.blocks[pref]=pb
# bounding spheres of each bone (bone space)
db=bytearray(n.blocks[dref]); nbd,hw=struct.unpack_from('<IB',db,52); assert nbd==nbn and hw==1; q=57
for k in range(nbd):
    R=np.array(struct.unpack_from('<9f',db,q)).reshape(3,3); tt=np.array(struct.unpack_from('<3f',db,q+36)); cnt=struct.unpack_from('<H',db,q+68)[0]
    vl=[struct.unpack_from('<H',db,q+70+6*j)[0] for j in range(cnt)]
    if vl:
        pts=np.array([R@NP[v]+tt for v in vl]); c=pts.mean(0); r=float(np.max(np.linalg.norm(pts-c,axis=1)))
        struct.pack_into('<4f',db,q+52,*c,r)
    q+=70+6*cnt
n.blocks[dref]=db
n.save(sys.argv[5])
print('visible tongue s %.1f-%.1f | collision was s %.1f-%.1f y %.1f-%.1f -> y %.1f-%.1f, z %.1f-%.1f, x +-%.1f'%(vs0,vs1,cs0,cs1,P[:,1].min(),P[:,1].max(),NP[:,1].min(),NP[:,1].max(),NP[:,2].min(),NP[:,2].max(),np.abs(NP[:,0]).max()))
