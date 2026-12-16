#!/usr/bin/env python3
"""growl_race_forward.py - OStim Beast Form 1.1.8 (That Guy (Coronerra))

Rebuilds Beast Form's override of WerewolfBeastRace (Skyrim.esm 0CDD84) in a
Growl-path plugin from Growl's own record, so Growl's race settings win and
only the changes Beast Form needs are kept.

  python3 growl_race_forward.py "Growl - Werebeasts of Skyrim.esp" in.esp out.esp

Taken from Growl's record (FormIDs remapped to in.esp's master list):
everything, except these, which are taken from in.esp's own record:
  SPCT/SPLO   Growl's spells plus JS Emissive Eyes' werewolf eye spell
  WNAM        the skin (the T.W.O patch's skin carries the slot 49 sheath)
  ANAM        the skeletons (Her Werewolf's female skeleton)
  DATA flag   FaceGenHead (0x2) on, so the BFA / T.W.O head parts load
  head data   NAM0 MNAM/FNAM INDX/HEAD/MPAI/MPAV (the werewolf head parts)
Every other record in the plugin is copied byte for byte. Standard library only.
"""
import struct, sys, zlib

TARGET = 0x000CDD84          # WerewolfBeastRace, Skyrim.esm
KEEP_FROM_OURS = ('SPCT', 'SPLO', 'WNAM', 'ANAM')
FACEGEN = 0x2

def masters(data):
    size = struct.unpack_from('<I', data, 4)[0]
    body = data[24:24 + size]
    out, i = [], 0
    while i < len(body):
        t = body[i:i+4].decode('latin1'); n = struct.unpack_from('<H', body, i+4)[0]
        if t == 'MAST':
            out.append(body[i+6:i+6+n].rstrip(b'\0').decode('latin1'))
        i += 6 + n
    return out

def subs(b):
    out, i, big = [], 0, None
    while i < len(b):
        t = b[i:i+4].decode('latin1'); n = struct.unpack_from('<H', b, i+4)[0]
        if t == 'XXXX':
            big = struct.unpack_from('<I', b, i+6)[0]; i += 10; continue
        if big is not None: n, big = big, None
        out.append([t, b[i+6:i+6+n]]); i += 6 + n
    return out

def pack(sl):
    out = bytearray()
    for t, v in sl:
        if len(v) > 0xFFFF:
            out += b'XXXX' + struct.pack('<HI', 4, len(v)) + t.encode() + struct.pack('<H', 0)
        else:
            out += t.encode() + struct.pack('<H', len(v))
        out += v
    return bytes(out)

def find_record(data, rtype, fid):
    """Returns (offset, [enclosing group offsets]) of the record."""
    res = []
    def walk(start, end, groups):
        i = start
        while i < end:
            t = data[i:i+4]; size = struct.unpack_from('<I', data, i+4)[0]
            if t == b'GRUP':
                walk(i + 24, i + size, groups + [i]); i += size
            else:
                if t == rtype and struct.unpack_from('<I', data, i+12)[0] == fid:
                    res.append((i, groups))
                i += 24 + size
    first = 24 + struct.unpack_from('<I', data, 4)[0]
    walk(first, len(data), [])
    if len(res) != 1:
        raise SystemExit('expected one %s %08X, found %d' % (rtype, fid, len(res)))
    return res[0]

def record_body(data, off):
    size, flags = struct.unpack_from('<II', data, off+4)
    raw = data[off+24:off+24+size]
    if flags & 0x40000:
        return zlib.decompress(raw[4:]), True
    return raw, False

# FormID fields to remap, by subrecord: list of (offset, stride) or 'all' (array of uint32)
# FormID fields per subrecord (offsets of uint32 FormIDs)
FID_ARRAYS = ('SPLO', 'WNAM', 'KWDA', 'VTCK', 'GNAM', 'NAM4', 'NAM5', 'ONAM',
              'LNAM', 'QNAM', 'UNES', 'HEAD', 'NAM8', 'RNAM', 'HNAM', 'ENAM')
def remap_fields(t, v):
    if t in FID_ARRAYS:
        return list(range(0, len(v) - len(v) % 4, 4))
    if t == 'ATKD':      # attack spell at +8, attack type keyword at +28
        return [8, 28]
    return []            # PNAM/UNAM are floats; strings and models need nothing

def remap(sl, src_masters, src_self, dst_masters):
    names = src_masters + [src_self]
    out = []
    for t, v in sl:
        v = bytearray(v)
        for o in remap_fields(t, v):
            fid = struct.unpack_from('<I', v, o)[0]
            if fid == 0:
                continue
            idx = fid >> 24
            name = names[idx]
            if name not in dst_masters:
                raise SystemExit('%s FormID %08X: %s is not a master of the target' % (t, fid, name))
            struct.pack_into('<I', v, o, (dst_masters.index(name) << 24) | (fid & 0xFFFFFF))
        out.append([t, bytes(v)])
    return out

def build(growl_path, in_path):
    g = open(growl_path, 'rb').read(); d = open(in_path, 'rb').read()
    gm, dm = masters(g), masters(d)
    goff, _ = find_record(g, b'RACE', TARGET)
    gb, _ = record_body(g, goff)
    off, groups = find_record(d, b'RACE', TARGET)
    ob, comp = record_body(d, off)
    gsl = remap(subs(gb), gm, growl_path.replace('\\', '/').split('/')[-1], dm)
    osl = subs(ob)
    # head data block: from the first NAM0 to the end of ours
    hi = [i for i, (t, _) in enumerate(osl) if t == 'NAM0']
    head = osl[hi[0]:] if hi else []
    if [t for t, _ in gsl if t == 'NAM0']:
        raise SystemExit("Growl's record has its own head data; review by hand")
    ours = {t: [v for tt, v in osl[:hi[0] if hi else len(osl)] if tt == t] for t in KEEP_FROM_OURS}
    new, done = [], set()
    for t, v in gsl:
        if t in KEEP_FROM_OURS:
            if t not in done:
                new += [[t, x] for x in ours[t]]; done.add(t)
            continue
        if t == 'DATA':
            v = bytearray(v)
            fl = struct.unpack_from('<I', v, 32)[0]
            struct.pack_into('<I', v, 32, fl | FACEGEN)
            v = bytes(v)
        new.append([t, v])
    # SPCT must match the SPLO count
    n = sum(1 for t, _ in new if t == 'SPLO')
    for s in new:
        if s[0] == 'SPCT':
            s[1] = struct.pack('<I', n)
    new += head
    nb = pack(new)
    hdr = bytearray(d[off:off+24])
    if comp:
        payload = struct.pack('<I', len(nb)) + zlib.compress(nb, 9)
    else:
        payload = nb
    oldsize = struct.unpack_from('<I', d, off+4)[0]
    struct.pack_into('<I', hdr, 4, len(payload))
    delta = len(payload) - oldsize
    out = bytearray(d[:off] + bytes(hdr) + payload + d[off+24+oldsize:])
    for gofs in groups:
        gs = struct.unpack_from('<I', out, gofs+4)[0]
        struct.pack_into('<I', out, gofs+4, gs + delta)
    return bytes(out), gsl, osl, new, dm

if __name__ == '__main__':
    if len(sys.argv) != 4:
        print(__doc__); sys.exit(1)
    out, *_ = build(sys.argv[1], sys.argv[2])
    open(sys.argv[3], 'wb').write(out)
    print('wrote', sys.argv[3], len(out), 'bytes')
