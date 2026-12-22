"""Solid sand (22/12, v2): a fortress rampart that rises from the ground, whole and pierced; a rolling dune; the mound; clods; a swirl.
Volumes (signed distance + noise) turned into closed meshes, grains and strata painted per vertex. Our own shapes; the mark in relief is our dunes-and-sun sign."""
import numpy as np
from scipy import ndimage as nd
from skimage import measure
L1,L2,L3=(np.array(c,float) for c in((232,192,122),(196,148,84),(140,98,54)))
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
mix=lambda a,b,t:a*(1-np.clip(t,0,1)[...,None])+b*np.clip(t,0,1)[...,None]
def smin(a,b,k):h=np.clip(.5+.5*(b-a)/k,0,1);return b*(1-h)+a*h-k*h*(1-h)
class Vol:
    def __init__(s,lo,hi,step,seed):
        s.lo,s.step=np.array(lo,float),step;s.n=np.ceil((np.array(hi,float)-s.lo)/step).astype(int)+1;ax=[s.lo[i]+step*np.arange(s.n[i]) for i in range(3)];s.x,s.y,s.z=np.meshgrid(*ax,indexing='ij');s.r=np.random.RandomState(seed)
    def noise(s,size,k=(1,1,1)):q=nd.gaussian_filter(s.r.randn(*s.n),[size/s.step*j for j in k],mode='wrap');return q/q.std()
    def mesh(s,d,paint,floor=None):
        if floor is not None:d=np.maximum(d,floor-s.y)
        d=np.pad(d,1,constant_values=1.);V,T,_,_=measure.marching_cubes(d,0,spacing=(s.step,)*3);V=V+s.lo-s.step
        lab=measure.label(d<0,connectivity=1);
        c=paint(V);f=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]);vol=(V[T[:,0]]*f).sum()/6
        return V,c,(T if vol>0 else T[:,::-1])
def at(vol,field,V):return nd.map_coordinates(field,((V-vol.lo)/vol.step).T,order=1,mode='nearest')
def box(x,y,z,c,h,r=.12):q=[np.abs(a-b)-(k-r) for a,b,k in zip((x,y,z),c,h)];o=np.sqrt(sum(np.maximum(a,0)**2 for a in q));return o+np.minimum(np.maximum(np.maximum(q[0],q[1]),q[2]),0)-r
def ell(x,y,z,c,r):k=np.sqrt(sum(((a-b)/q)**2 for a,b,q in zip((x,y,z),c,r)));return (k-1)*min(r)
def seg2(x,y,a,b):a,b=np.array(a,float),np.array(b,float);d=b-a;t=np.clip(((x-a[0])*d[0]+(y-a[1])*d[1])/(d@d),0,1);return np.hypot(x-a[0]-t*d[0],y-a[1]-t*d[1])
def strata(v,V,freq,seed):
    a=at(v,v.noise(.55),V);g=np.random.RandomState(seed).randn(len(V));b=np.sin(V[:,1]*freq+.55*a+.25*np.sin(V[:,0]*1.7));c=mix(mix(np.broadcast_to(L1,V.shape),np.broadcast_to(L2,V.shape),.38+.38*b),np.broadcast_to(L3,V.shape),sm(.72,1.,b)*.45);return np.clip(c*(1+.055*g+.05*a)[:,None],0,255)
def rampart(hole=False,step=.075):
    v=Vol((-2.75,-.25,-1.9),(2.75,7.1,1.9),step,4);x,y=v.x,v.y;z=v.z-.10*x**2                                   # hollow toward its owner; +z is his side
    hx=2.12-.035*y;hz=.62-.045*y;d=box(x,y,z,(0,2.6,0),(1,2.9,1),.02);d=np.maximum(np.maximum(np.abs(x)-hx,np.abs(z)-hz),y-5.35)
    for cx in(-1.66,0,1.66):d=smin(d,box(x,y,z,(cx,5.85,0),(.50,.72,.46),.06),.05)                                  # the battlements
    d=smin(d,box(x,y,z,(0,5.10,0),(2.34,.20,.74),.06),.04)                                                         # their ledge
    for cx in(-1.95,1.95):d=smin(d,np.maximum(np.hypot(x-cx,z)-(.62-.05*y+.05),y-5.2),.14)                             # two round corners
    d=smin(d,ell(x,y,z,(0,-.15,0),(2.75,1.05,1.65)),.55)                                                            # the heap it rises from
    s=np.minimum(np.minimum(seg2(x,y,(-1.05,2.55),(-.45,3.25)),seg2(x,y,(-.45,3.25),(.05,2.80))),np.minimum(seg2(x,y,(.05,2.80),(.55,3.40)),seg2(x,y,(.55,3.40),(1.10,2.55))));s=np.minimum(s-.15,np.abs(np.hypot(x+.42,y-4.10)-.0)-.32);d=np.where(np.abs(z)>.18,smin(d,np.maximum(s*.8,np.abs(z)-(.92-.045*y)),.06),d)   # dunes and sun
    d=d+.020*np.sign(np.sin(y*5.6+.5*np.sin(x*1.3)))*np.abs(np.sin(y*5.6+.5*np.sin(x*1.3)))**.5+.018*v.noise(.12)+.026*v.noise(.45)+.018*v.noise(.12,(1,4.5,1))+.030*np.clip(v.noise(.10)-1.4,0,1)
    if hole:
        n=v.noise(.22);h=np.hypot((x-.0)/1.02,(y-3.75)/1.10)-1+.16*n;d=np.maximum(d,-h*1.0)
        for a in(.5,1.5,2.6,3.9,5.1):e=np.array([np.cos(a),np.sin(a)]);t=np.clip((x*e[0]+(y-3.75)*e[1]-.9)/1.3,0,1);w=np.abs(x*e[1]-(y-3.75)*e[0]+.12*np.sin(6*t+a))-.085*(1-t);d=np.maximum(d,-np.where((x*e[0]+(y-3.75)*e[1])>.7,np.maximum(w,t-1),9.))
    def paint(V):                                                                                                  # the mark is damp, darker sand
        c=strata(v,V,4.6,1);k=(1-sm(.0,.07,at(v,s,V)))*(np.abs(V[:,2]-.10*V[:,0]**2)>.60-.045*V[:,1]);return mix(c,np.broadcast_to(np.array([128,72,40.]),V.shape),k*.85)
    return v.mesh(d,paint,floor=-.2)
def dune(step=.105):
    v=Vol((-4.6,-.3,-4.2),(4.6,8.6,4.2),step,9);x,y,z=v.x,v.y,v.z;w=1-.36*(np.abs(x)/4.4)**2.2;yy,zz=y/w,z-.8*(x/4.4)**2                    # front is -z
    pts=np.array([[3.6,-.6],[2.9,1.0],[2.35,2.9],[1.85,4.7],[.95,6.3],[-.50,7.35],[-2.05,7.45],[-3.25,6.65],[-3.60,5.45],[-3.15,4.75],[-2.75,5.45],[-1.95,5.85],[-1.05,5.30],[-.62,4.0],[-.85,2.3],[-1.9,.8],[-3.3,-.6]]);t=np.arange(len(pts));u=np.linspace(0,len(pts)-1,160);from scipy.interpolate import PchipInterpolator as I;p=np.stack([I(t,pts[:,0])(u),I(t,pts[:,1])(u)],1)
    gz=np.linspace(-6,6,361);gy=np.linspace(-2,11,391);Z,Y=np.meshgrid(gz,gy,indexing='ij');inside=measure.points_in_poly(np.stack([Z.ravel(),Y.ravel()],1),p).reshape(Z.shape);h=gz[1]-gz[0];sd=(nd.distance_transform_edt(~inside)-nd.distance_transform_edt(inside))*h
    d=nd.map_coordinates(sd,[(zz+6)/h,(yy+2)/(gy[1]-gy[0])],order=1,mode='nearest');d=smin(d,(np.abs(x)-4.25)*.9,-.0+.01) if False else np.maximum(d,(np.abs(x)-4.2+.25*np.sin(y*1.3)))
    r=np.random.RandomState(5)
    for k in range(20):                                                                                            # clods rolling in the crest and at the foot
        a=r.rand()*8-4;ww=1-.36*(abs(a)/4.4)**2.2
        c=((a,(6.9+.5*r.rand())*ww,-1.6-1.6*r.rand()+.8*(a/4.4)**2) if k<16 else (a,.25+.3*r.rand(),-2.5-.9*r.rand()+.8*(a/4.4)**2));q=.22+.26*r.rand();d=smin(d,ell(x,y,z,c,(q*1.15,q*.9,q)),.16)
    flow=nd.map_coordinates(sd,[(zz+6)/h,(yy+2)/(gy[1]-gy[0])],order=1,mode='nearest');d=d+.085*v.noise(.15,(1,6.,3.))+.035*v.noise(.18)+.035*v.noise(.60)+.055*np.sin(flow*8.5+.5*v.noise(.8))
    
    def paint(V):                                                                                                  # layers that follow the wave's own curve
        f=at(v,flow,V);g=np.random.RandomState(2).randn(len(V));b=np.sin(f*8.5+.5*V[:,0]);y_=V[:,1];c=mix(mix(np.broadcast_to(L1,V.shape),np.broadcast_to(L2,V.shape),.40+.42*b),np.broadcast_to(L3,V.shape),sm(.55,1.,b)*.55);return np.clip(c*(1+.055*g+.10*sm(4.,7.,y_))[:,None],0,255)
    return v.mesh(d,paint,floor=-.25)
def mound(step=.075):
    v=Vol((-3.2,-.3,-3.2),(3.2,2.3,3.2),step,12);x,y,z=v.x,v.y,v.z;R=np.hypot(x*(1+.06*np.sin(z*2)),z);top=1.66*np.exp(-(R/1.62)**2.5)+.10*np.exp(-((R-2.3)/.5)**2)-.16*sm(2.5,3.1,R);d=(y-top)*.75;r=np.random.RandomState(3)
    for k in range(18):a=r.rand()*6.28;q=.10+.16*r.rand();b=1.2+1.5*r.rand();c=(b*np.cos(a),1.66*np.exp(-(b/1.62)**2.5)+q*.3,b*np.sin(a));d=smin(d,ell(x,y,z,c,(q*1.2,q*.85,q)),.08)
    d=d+.028*np.sin(R*8+1.6*np.sin(np.arctan2(z,x)*3))+.030*v.noise(.14)+.045*v.noise(.40);return v.mesh(d,lambda V:strata(v,V,7.5,3),floor=-.22)
def clod(seed,step=.075):v=Vol((-.95,)*3,(.95,)*3,step,seed);d=np.sqrt((v.x*1.1)**2+(v.y*1.35)**2+v.z**2)-.66+.09*v.noise(.30)+.03*v.noise(.12);return v.mesh(d,lambda V:strata(v,V,8.,seed))
def swirl(step=.07):
    v=Vol((-2.7,-.1,-2.7),(2.7,3.3,2.7),step,21);d=np.full(v.x.shape,9.);T=np.linspace(0,1,64)
    for s in(0,np.pi):
        P=[(np.cos(s+t*4.7)*(2.15-.55*t),.42+2.15*t,np.sin(s+t*4.7)*(2.15-.55*t),.30*np.sin(np.pi*min(1,.10+.95*t))**.8+.02) for t in T]
        for a,b,c,q in P:
            i=[max(0,int((k-1.0-l)/step)) for k,l in zip((a,b,c),v.lo)];j=[int((k+1.0-l)/step)+1 for k,l in zip((a,b,c),v.lo)];g=tuple(slice(m,n) for m,n in zip(i,j));d[g]=np.minimum(d[g],np.sqrt((v.x[g]-a)**2+((v.y[g]-b)*1.5)**2+(v.z[g]-c)**2)-q)
    d=np.minimum(d,1)+.05*v.noise(.16)+.05*v.noise(.35);return v.mesh(d,lambda V:strata(v,V,6.,5))
if __name__=='__main__':
    import pickle,time;o={}
    for n,f in(('Rampart',rampart),('Pierced',lambda:rampart(True)),('Dune',dune),('Heap',mound),('Clod1',lambda:clod(1)),('Clod2',lambda:clod(2)),('Clod3',lambda:clod(3)),('Swirl',swirl)):t=time.time();o[n]=f();print(n,len(o[n][0]),len(o[n][2]),o[n][0].min(0).round(2),o[n][0].max(0).round(2),'%.1fs'%(time.time()-t))
    pickle.dump(o,open('sandstone.pkl','wb'))
