import numpy as np
def M(rot,tr=None): return np.array(rot,dtype=float).reshape(3,3)
def worlds(sk,transpose):
    W={}
    def w(n):
        if n in W: return W[n]
        b=sk[n]; R=M(b['rot']); R=R.T if transpose else R; t=np.array(b['t']); s=b['s']
        if b['parent'] and b['parent'] in sk:
            PR,Pt,Ps=w(b['parent']); W[n]=(PR@R, Pt+PR@(Ps*t), Ps*s)
        else: W[n]=(R,t,s)
        return W[n]
    for n in sk: w(n)
    return W
