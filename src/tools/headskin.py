import struct
from nifio import Nif
def u(f,b,o): v=struct.unpack_from('<'+f,b,o); return (v if len(v)>1 else v[0]), o+struct.calcsize('<'+f)
def shape(b):
    o=0; name,o=u('i',b,o); ne,o=u('I',b,o); o+=4*ne; o+=4; o+=4; o+=12+36+4; o+=4
    o+=16; skin,o=u('i',b,o); sh,o=u('i',b,o); al,o=u('i',b,o); desc,o=u('Q',b,o)
    ntri,o=u('I',b,o); nv,o=u('H',b,o); ds,o=u('I',b,o)
    return dict(skin=skin,desc=desc,ntri=ntri,nv=nv,ds=ds,after=o)
def skininst(b):
    o=0; data,o=u('i',b,o); part,o=u('i',b,o); root,o=u('i',b,o); nb,o=u('I',b,o); bones=list(struct.unpack_from('<%di'%nb,b,o)); o+=4*nb
    npart,o=u('i',b,o); parts=[struct.unpack_from('<HH',b,o+4*i) for i in range(npart)]
    return dict(data=data,part=part,root=root,bones=bones,bones_off=12,parts=parts)
def skindata(b):
    o=0; g=struct.unpack_from('<13f',b,o); o+=52; nb,o=u('I',b,o); hw,o=u('B',b,o); bones=[]
    for i in range(nb):
        t=struct.unpack_from('<13f',b,o); o+=52; bs=struct.unpack_from('<4f',b,o); o+=16; nv,o=u('H',b,o)
        w=[struct.unpack_from('<Hf',b,o+6*k) for k in range(nv)] if hw else []; o+=6*nv*hw
        bones.append(dict(t=t,bs=bs,w=w))
    assert o==len(b),(o,len(b))
    return dict(g=g,hw=hw,bones=bones)
def partition(b):
    o=0; np_,o=u('I',b,o); ds,o=u('I',b,o); vs,o=u('I',b,o); desc,o=u('Q',b,o); vstart=o; o+=ds
    parts=[]
    for _ in range(np_):
        p={}; p['nv'],o=u('H',b,o); p['nt'],o=u('H',b,o); p['nb'],o=u('H',b,o); p['ns'],o=u('H',b,o); p['wpv'],o=u('H',b,o)
        p['bones']=list(struct.unpack_from('<%dH'%p['nb'],b,o)); o+=2*p['nb']
        hvm,o=u('B',b,o); p['vmap']=list(struct.unpack_from('<%dH'%p['nv'],b,o)) if hvm else None; o+=2*p['nv']*hvm
        hvw,o=u('B',b,o); p['w_off']=o; o+=4*p['nv']*p['wpv']*hvw; p['hvw']=hvw
        o+=2*p['ns']; hf,o=u('B',b,o); assert p['ns']==0; o+=6*p['nt']*hf
        hbi,o=u('B',b,o); p['bi_off']=o; p['hbi']=hbi; o+=p['nv']*p['wpv']*hbi
        lod,o=u('B',b,o); gvb,o=u('B',b,o); d2,o=u('Q',b,o); o+=6*p['nt']
        parts.append(p)
    assert o==len(b),(o,len(b))
    return dict(ds=ds,vs=vs,desc=desc,vstart=vstart,parts=parts)
def positions(b,nv):
    return [struct.unpack_from('<3f',b,124+16*i) for i in range(nv)]
def part_tris(b,pa):
    p=pa['parts'][0]; o=p['w_off']+4*p['nv']*p['wpv']*p['hvw']+2*p['ns']+1
    t=[struct.unpack_from('<3H',b,o+6*i) for i in range(p['nt'])]
    vm=p['vmap']; return [tuple(vm[x] for x in tr) for tr in t]
