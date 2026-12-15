import sys,re
def bones(path):
    t=open(path,encoding='utf-8').read()
    out=[]
    for m in re.finditer(r'<hkobject name="(#\d+)" class="hkaSkeleton"[^>]*>(.*?)\n\t\t</hkobject>',t,re.S):
        body=m.group(2)
        name=re.search(r'<hkparam name="name">([^<]*)',body).group(1)
        par=re.search(r'<hkparam name="parentIndices"[^>]*>([^<]*)',body).group(1).split()
        bn=re.findall(r'<hkparam name="name">([^<]*)</hkparam>',re.search(r'<hkparam name="bones".*?</hkparam>\s*\n\t\t\t',body,re.S).group(0)) if False else None
        sect=body[body.find('<hkparam name="bones"'):body.find('<hkparam name="referencePose"')]
        bn=re.findall(r'<hkparam name="name">([^<]*)</hkparam>',sect)
        out.append((name,bn,par))
    return out
if __name__=='__main__':
    for p in sys.argv[1:]:
        for name,bn,par in bones(p):
            print(p.split('/')[-1],'skeleton',name,len(bn),'bones')
