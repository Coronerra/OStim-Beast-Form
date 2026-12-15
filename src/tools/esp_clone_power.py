# Clone OBF_PairingEffect/OBF_PairingPower (0x860/0x861) into OBF_BloodCallEffect/OBF_BloodCallPower (0x862/0x863). Idempotent.
import sys,struct
def subs(body):
    i=0; out=[]
    while i<len(body):
        t=body[i:i+4]; n=struct.unpack('<H',body[i+4:i+6])[0]; out.append([t,body[i+6:i+6+n]]); i+=6+n
    return out
def pack(sl): return b''.join(t+struct.pack('<H',len(v))+v for t,v in sl)
def z(s): return s.encode('cp1252')+b'\0'
for path in sys.argv[1:]:
    d=bytearray(open(path,'rb').read())
    if b'OBF_BloodCallPower' in d: print('already',path); continue
    hsz=struct.unpack('<I',d[4:8])[0]
    hd=d[24:24+hsz]; hi=hd.find(b'HEDR')
    ver,num,nxt=struct.unpack('<fII',hd[hi+6:hi+18]); assert nxt==0x862,hex(nxt)
    struct.pack_into('<II',d,24+hi+10,num+2,0x864)
    j=24+hsz
    while j<len(d):
        assert d[j:j+4]==b'GRUP'
        gs=struct.unpack('<I',d[j+4:j+8])[0]; lab=bytes(d[j+8:j+12])
        if lab in (b'MGEF',b'SPEL'):
            k=j+24; rs=struct.unpack('<I',d[k+4:k+8])[0]
            hdr=bytearray(d[k:k+24]); fid=struct.unpack('<I',hdr[12:16])[0]
            sl=subs(bytes(d[k+24:k+24+rs]))
            if lab==b'MGEF':
                assert fid&0xFFFFFF==0x860
                newfid=(fid&0xFF000000)|0x862
                for s in sl:
                    if s[0]==b'EDID': s[1]=z('OBF_BloodCallEffect')
                    elif s[0]==b'FULL': s[1]=z('Call the Blood')
                    elif s[0]==b'VMAD':
                        old=b'\x0e\x00OBF_PairEffect'; assert old in s[1]
                        s[1]=s[1].replace(old,struct.pack('<H',19)+b'OBF_BloodCallEffect')
            else:
                assert fid&0xFFFFFF==0x861
                newfid=(fid&0xFF000000)|0x863
                for s in sl:
                    if s[0]==b'EDID': s[1]=z('OBF_BloodCallPower')
                    elif s[0]==b'FULL': s[1]=z('Call the Blood')
                    elif s[0]==b'DESC': s[1]=z('Aim at someone you gave the beast blood to and cast: they change into their beast form, or back to their normal self. With no one aimed at, the nearest one changes. You have this power while someone you infected lives.')
                    elif s[0]==b'EFID': s[1]=struct.pack('<I',(fid&0xFF000000)|0x862)
            body=pack(sl); struct.pack_into('<I',hdr,4,len(body)); struct.pack_into('<I',hdr,12,newfid)
            rec=bytes(hdr)+body
            d[j+gs:j+gs]=rec
            struct.pack_into('<I',d,j+4,gs+len(rec)); gs+=len(rec)
        j+=gs
    open(path,'wb').write(d); print('cloned',path,'records',num,'->',num+2)
