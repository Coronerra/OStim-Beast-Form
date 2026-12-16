"""Minimal Skyrim SE NIF reader/writer: header + opaque blocks, re-serialisable."""
import struct
class Nif:
    def __init__(self,path):
        d=open(path,'rb').read(); o=d.index(b'\n')+1; self.headline=d[:o]
        def take(f):
            nonlocal o; v=struct.unpack_from('<'+f,d,o); o+=struct.calcsize('<'+f); return v if len(v)>1 else v[0]
        self.ver=take('I'); self.endian=take('B'); self.uv=take('I'); nb=take('I'); self.bsv=take('I')
        self.exp=[]
        for _ in range(3):
            n=take('B'); self.exp.append(d[o:o+n]); o+=n
        nt=take('H'); self.types=[]
        for _ in range(nt):
            n=take('I'); self.types.append(d[o:o+n].decode()); o+=n
        self.tidx=[take('H') for _ in range(nb)]; sizes=[take('I') for _ in range(nb)]
        ns=take('I'); self.maxlen=take('I'); self.strings=[]
        for _ in range(ns):
            n=take('I'); self.strings.append(d[o:o+n].decode('cp1252')); o+=n
        ng=take('I'); self.groups=[take('I') for _ in range(ng)]
        self.blocks=[]
        for s in sizes: self.blocks.append(bytearray(d[o:o+s])); o+=s
        self.footer=d[o:]
    def btype(self,i): return self.types[self.tidx[i]]
    def string(self,s):
        if s not in self.strings: self.strings.append(s)
        return self.strings.index(s)
    def add_block(self,tname,data):
        if tname not in self.types: self.types.append(tname)
        self.tidx.append(self.types.index(tname)); self.blocks.append(bytearray(data)); return len(self.blocks)-1
    def save(self,path):
        P=lambda f,*v: struct.pack('<'+f,*v)
        out=bytearray(self.headline)
        out+=P('I',self.ver)+P('B',self.endian)+P('I',self.uv)+P('I',len(self.blocks))+P('I',self.bsv)
        for e in self.exp: out+=P('B',len(e))+e
        out+=P('H',len(self.types))
        for t in self.types: out+=P('I',len(t))+t.encode()
        for t in self.tidx: out+=P('H',t)
        for b in self.blocks: out+=P('I',len(b))
        out+=P('I',len(self.strings))+P('I',max([len(s) for s in self.strings]+[0]))
        for s in self.strings: b=s.encode('cp1252'); out+=P('I',len(b))+b
        out+=P('I',len(self.groups))
        for g in self.groups: out+=P('I',g)
        for b in self.blocks: out+=b
        out+=self.footer
        open(path,'wb').write(out)
