import cv2,numpy as np,sys
from film import MAP,SH
S0={n:min(a for a,_,_,_,m,_ in MAP if m==n) for n,_,_ in SH}
for f,a,z in((sys.argv[1],0,7.846),(sys.argv[2],7.846,16.26)):
    names=[n for n in S0 if a+.02<S0[n]<z];c=cv2.VideoCapture(f);T=[];P=None;D=[]
    while True:
        ok,i=c.read()
        if not ok:break
        i=cv2.resize(i,(152,276));T.append(c.get(0)/1000);D.append(0 if P is None else cv2.absdiff(i,P).mean());P=i
    T,D=np.array(T),np.array(D);exp=np.array([(S0[n]-a)*2 for n in names]);best=max(((sum(D[(T>=o+e-.02)&(T<=o+e+.055)].max(initial=0) for e in exp),o) for o in np.arange(0,4,.01)))[1]
    each=[T[np.argmax(np.where(abs(T-best-e)<.09,D,0))]-e for e in exp];st=float(np.median(each));q=a+(T-st)/2;g=np.diff(T);k=(q[:-1]>a)&(q[1:]<z);w=(q>a)&(q<z)
    print(f,'start',round(st,3),'spread',np.round([min(each),max(each)],3),'images in the film %d for %d needed'%(w.sum(),(z-a)*30),'repeated %d'%(D[w]<.03).sum(),'gaps over one film image',[(round(q[i],2),round(g[i]/2,3)) for i in np.where((g>.068)&np.r_[k])[0]])
