"""where each take starts: align.py file from to speed ... (film times)"""
import cv2,numpy as np,sys
from film import MAP,SH
S0={n:min(a for a,_,_,_,m,_ in MAP if m==n) for n,_,_ in SH}
A=sys.argv[1:]
for f,a,z,k in zip(A[::4],A[1::4],A[2::4],A[3::4]):
    a,z,k=float(a),float(z),float(k);names=[n for n in S0 if a+.02<S0[n]<z];c=cv2.VideoCapture(f);T=[];P=None;D=[]
    while True:
        ok,i=c.read()
        if not ok:break
        i=cv2.resize(i,(152,276));T.append(c.get(0)/1000);D.append(0 if P is None else cv2.absdiff(i,P).mean());P=i
    T,D=np.array(T),np.array(D);exp=np.array([(S0[n]-a)/k for n in names]);best=max(((sum(D[(T>=o+e-.02)&(T<=o+e+.055)].max(initial=0) for e in exp),o) for o in np.arange(0,4,.01)))[1]
    each=[T[np.argmax(np.where(abs(T-best-e)<.09,D,0))]-e for e in exp];st=float(np.median(each));q=a+(T-st)*k;g=np.diff(T);kk=(q[:-1]>a)&(q[1:]<z);w=(q>a)&(q<z)
    print(f,'start',round(st,3),'spread',np.round([min(each),max(each)],3),'images %d for %d'%(w.sum(),(z-a)*30),'gaps over one film image',[(round(q[i],2),round(g[i]*k,3)) for i in np.where((g*k>.036)&kk)[0]])
