"""Read a Skyrim SE skeleton.nif: every NiNode's name, parent and local transform (t, rot 3x3, scale)."""
import struct,sys
def read(path):
    d=open(path,'rb').read(); o=d.index(b'\n')+1
    def take(f):
        nonlocal o; v=struct.unpack_from('<'+f,d,o); o+=struct.calcsize('<'+f); return v if len(v)>1 else v[0]
    ver,_,uv,nb=take('I'),take('B'),take('I'),take('I'); bsv=take('I')
    for _ in range(3):
        n=take('B'); o+=n
    nt=take('H'); types=[]
    for _ in range(nt):
        n=take('I'); types.append(d[o:o+n].decode()); o+=n
    tidx=[take('H') for _ in range(nb)]; sizes=[take('I') for _ in range(nb)]
    ns=take('I'); take('I'); strings=[]
    for _ in range(ns):
        n=take('I'); strings.append(d[o:o+n].decode('cp1252')); o+=n
    ng=take('I'); o+=4*ng
    starts=[]
    for s in sizes: starts.append(o); o+=s
    nodes={}; children={}
    for i,t in enumerate(tidx):
        if types[t] not in ('NiNode','BSFadeNode','BSLeafAnimNode'): continue
        p=starts[i]
        name=strings[struct.unpack_from('<i',d,p)[0]]; p+=4
        ne=struct.unpack_from('<I',d,p)[0]; p+=4+4*ne+4
        p+=4  # flags
        tr=struct.unpack_from('<3f',d,p); p+=12
        rot=struct.unpack_from('<9f',d,p); p+=36
        sc=struct.unpack_from('<f',d,p)[0]; p+=4
        p+=4  # collision
        nc=struct.unpack_from('<I',d,p)[0]; p+=4
        ch=struct.unpack_from('<%di'%nc,d,p)
        nodes[i]=dict(name=name,t=tr,rot=rot,s=sc); children[i]=ch
    parent={}
    for i,ch in children.items():
        for c in ch:
            if c in nodes: parent[c]=i
    out={}
    for i,n in nodes.items():
        n['parent']=nodes[parent[i]]['name'] if i in parent else None
        out[n['name']]=n
    return out
if __name__=='__main__':
    s=read(sys.argv[1])
    for nm in sys.argv[2:]:
        n=s.get(nm); print(nm, None if n is None else (n['parent'],[round(x,3) for x in n['t']],round(n['s'],3)))
