"""Build a werewolf / Vampire Lord skeleton.hkx XML: the vanilla game skeleton with extra bones appended
(order and parents given), each bone's local transform taken from a skeleton.nif.
usage: build_skel_hkx.py vanilla.xml skeleton.nif out.xml "Bone|HkxParent" ..."""
import sys,os,re,math
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from nif_skel import read as readnif

def mat(n):
    r=n['rot']; return [[r[0],r[1],r[2]],[r[3],r[4],r[5]],[r[6],r[7],r[8]]]
def mul(a,b): return [[sum(a[i][k]*b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
def tr(a): return [[a[j][i] for j in range(3)] for i in range(3)]
def mv(a,v): return [sum(a[i][k]*v[k] for k in range(3)) for i in range(3)]
def world(nodes,name):
    n=nodes[name]; R=mat(n); t=list(n['t']); s=n['s']
    if n['parent'] is None: return R,t,s
    PR,Pt,Ps=world(nodes,n['parent'])
    # NIF: world = parent * local ; point p_world = PR*(Ps*(R*s*p + t)) + Pt  -> rotations compose PR*R
    return mul(PR,R), [Pt[i]+Ps*x for i,x in enumerate(mv(PR,t))], Ps*s
def local_to(nodes,name,parent):
    R,t,s=world(nodes,name); PR,Pt,Ps=world(nodes,parent)
    iPR=tr(PR); lt=[x/Ps for x in mv(iPR,[t[i]-Pt[i] for i in range(3)])]
    return mul(iPR,R), lt, s/Ps
def quat(m):
    # NIF stores the rotation so that v' = M v with M as written (rows). Havok quaternion of the same rotation.
    # (checked against ABC's skeleton: same numbers)
    pass  # NIF rows as stored give the Havok quaternion directly (checked against ABC)
    t=m[0][0]+m[1][1]+m[2][2]
    if t>0:
        S=math.sqrt(t+1)*2; w=0.25*S; x=(m[2][1]-m[1][2])/S; y=(m[0][2]-m[2][0])/S; z=(m[1][0]-m[0][1])/S
    elif m[0][0]>m[1][1] and m[0][0]>m[2][2]:
        S=math.sqrt(1+m[0][0]-m[1][1]-m[2][2])*2; w=(m[2][1]-m[1][2])/S; x=0.25*S; y=(m[0][1]+m[1][0])/S; z=(m[0][2]+m[2][0])/S
    elif m[1][1]>m[2][2]:
        S=math.sqrt(1+m[1][1]-m[0][0]-m[2][2])*2; w=(m[0][2]-m[2][0])/S; x=(m[0][1]+m[1][0])/S; y=0.25*S; z=(m[1][2]+m[2][1])/S
    else:
        S=math.sqrt(1+m[2][2]-m[0][0]-m[1][1])*2; w=(m[1][0]-m[0][1])/S; x=(m[0][2]+m[2][0])/S; y=(m[1][2]+m[2][1])/S; z=0.25*S
    return x,y,z,w

def main(van,nifp,out,specs):
    t=open(van,encoding='utf-8').read()
    nodes=readnif(nifp)
    m=re.search(r'(<hkobject name="#\d+" class="hkaSkeleton"[^>]*>\s*(?:<!--[^>]*-->\s*)*<hkparam name="name">NPC Root \[Root\]</hkparam>)(.*?)(\n\t\t</hkobject>)',t,re.S)
    body=m.group(2)
    names=re.findall(r'<hkparam name="name">([^<]*)</hkparam>',body[body.find('name="bones"'):body.find('name="referencePose"')])
    n0=len(names); idx={n:i for i,n in enumerate(names)}
    par=[];bon=[];pose=[]
    for sp in specs:
        bone,hp=sp.split('|')
        if bone not in nodes: raise SystemExit('bone not in nif: '+bone)
        p=idx[hp]; R,lt,sc=local_to(nodes,bone,hp if hp in nodes else nodes[bone]['parent'])
        q=quat(R)
        idx[bone]=n0+len(bon); par.append(p); bon.append(bone)
        pose.append('(%f %f %f)(%f %f %f %f)(%f %f %f)'%(lt[0],lt[1],lt[2],q[0],q[1],q[2],q[3],sc,sc,sc))
    N=n0+len(bon)
    def grow(param,addtext,body):
        a=re.search(r'(<hkparam name="%s" numelements=")(\d+)(">)(.*?)(\n\t\t\t</hkparam>)'%param,body,re.S)
        return body[:a.start()]+a.group(1)+str(N)+a.group(3)+a.group(4)+addtext+a.group(5)+body[a.end():]
    body=grow('parentIndices','\n\t\t\t\t'+' '.join(map(str,par)),body)
    body=grow('bones',''.join('\n\t\t\t\t<hkobject>\n\t\t\t\t\t<hkparam name="name">%s</hkparam>\n\t\t\t\t\t<hkparam name="lockTranslation">true</hkparam>\n\t\t\t\t</hkobject>'%b for b in bon),body)
    body=grow('referencePose',''.join('\n\t\t\t\t'+p for p in pose),body)
    t=t[:m.start(2)]+body+t[m.end(2):]
    open(out,'w',encoding='utf-8',newline='').write(t)
    for b,p,ps in zip(bon,par,pose): print(b,'->',names[p] if p<n0 else bon[p-n0],ps)
if __name__=='__main__': main(sys.argv[1],sys.argv[2],sys.argv[3],sys.argv[4:])
