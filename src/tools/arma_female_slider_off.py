# Turn the female weight slider off on ARMA 0CDD87 (NakedTorsoWerewolfBeast) in a Her Werewolf patch, in place.
# Her Werewolf ships only femalebodywerewolf_1.nif (no _0) and has the slider off; with it on the game builds no female body.
# usage: arma_female_slider_off.py <tools dir> <patch.esp>
import sys,struct,zlib
sys.path.insert(0,sys.argv[1]); import esp_dump as E
p=sys.argv[2]; d=bytearray(open(p,'rb').read())
hsz=struct.unpack('<I',d[4:8])[0]; done=[]
def walk(a,b):
    j=a
    while j<b:
        t=bytes(d[j:j+4]); s=struct.unpack('<I',d[j+4:j+8])[0]
        if t==b'GRUP': walk(j+24,j+s); j+=s; continue
        fid=struct.unpack('<I',d[j+12:j+16])[0]; fl=struct.unpack('<I',d[j+8:j+12])[0]
        if t==b'ARMA' and (fid&0xFFFFFF)==0xCDD87:
            assert not fl&0x40000,'compressed'
            k=j+24
            while k<j+24+s:
                st=bytes(d[k:k+4]); n=struct.unpack('<H',d[k+4:k+6])[0]
                if st==b'DNAM': d[k+6+3]&=~0x02&0xFF; done.append(d[k+6:k+6+n].hex(' '))
                k+=6+n
        j+=24+s
walk(24+hsz,len(d)); assert len(done)==1,done
open(p,'wb').write(d); print(p.replace('\\','/').split('/')[-1],'DNAM now',done[0])
