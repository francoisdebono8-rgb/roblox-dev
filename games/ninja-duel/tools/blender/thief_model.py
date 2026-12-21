"""The thief of « This guy just stole your money » on a Roblox body (22/12, 0 h 40).
Original design: a dark hood, big eyes in the slit, a mustard scarf, a patched
tunic. Two faces (cocky, scared), the rope he ends in, and brows for the avatar."""
import numpy as np
import rodeur_model as R, bandit_model as B
from bandit_model import A,M,mix,sm,curve,slab,tube,ball,quads,coin,lock,norms,loft,strip,Draw,hz,OFF,STEEL,LEA,LEA2,LINEN,LINEN2,rbox,box
P={};BODY={}
HOOD=A([58,52,66.]);HOOD2=A([24,21,30.]);TUN=A([122,82,52.]);TUN2=A([70,44,28.]);MU=A([224,154,36.]);MU2=A([138,84,14.]);INK=A([22,18,24.]);SK=A([236,190,148.]);WH=A([255,252,244.])
R.zf=hz
def hood():
    mm=M();n=145;a=np.linspace(-np.pi,np.pi,n);y=np.concatenate([np.linspace(-.80,.40,40),np.linspace(.43,1.02,26)]);AA,Y=np.meshgrid(a,y,indexing='ij')
    r=np.where(Y<.40,.835+.05*sm(-.45,-.80,Y),.835*np.sqrt(np.clip(1-(np.clip(Y-.40,0,None)/.64)**2.3,0,1)));back=.5-.5*np.cos(AA);r=r+.05*back*sm(-.3,.6,Y)*(Y<.95)
    X=r*np.sin(AA);Z=-r*np.cos(AA)+.16*sm(.45,1.02,Y)
    f=.016*np.sin(AA*7+Y*5)*back+.012*np.sin(Y*13+np.abs(AA)*3)*sm(.2,.9,back)
    hole=(np.abs(X)/.655)**3.2+(np.abs(Y-.085)/.275)**3.0;ins=(hole<1)&(np.cos(AA)>0);k=np.where(ins,.66/np.maximum(r,1e-3),1);rim=np.exp(-((hole-1.12)/.16)**2)*(np.cos(AA)>0)*.035
    X=X*k*(1+f+rim);Z=np.where(ins,-np.sqrt(np.clip(.66**2-X**2,0,None)),Z*(1+f+rim));C=mix(HOOD,HOOD2,np.clip(.30-14*f,0,1));C=np.where((hole<1.10)[...,None]&(np.cos(AA)>0)[...,None],HOOD2,C)
    mm.add(np.stack([X,Y,Z],2),C,quads(n,len(y)));lock(mm,[0,.80,.16],[.10,.52,1.34],[0,.46,.10],.46,.85,HOOD,HOOD2,22)
    q=np.linspace(0,2*np.pi+.02,121);ex=.655*np.sign(np.cos(q))*np.abs(np.cos(q))**(2/3.2);ey=.085+.275*np.sign(np.sin(q))*np.abs(np.sin(q))**(2/3.);tube(mm,np.stack([ex*1.03,ey*1.02,-np.sqrt(np.clip(.848**2-(ex*1.03)**2,0,None))-.005],1),.060,mix(HOOD,HOOD2,.25),10);return mm
P['Hood','Head']=hood()
def eyes(scared):
    mm=M();D=Draw(mm);q=np.linspace(0,2*np.pi,36,endpoint=False)
    for k in(-1,1):
        cx=k*.235;cy=.075;rx,ry=(.165,.185) if scared else (.160,.150);e=np.stack([cx+rx*np.cos(q),cy+ry*np.sin(q)],1)
        if not scared:e[:,1]=np.minimum(e[:,1],cy+.075+.42*k*(e[:,0]-cx))                       # cut by the brows
        o=(e-[cx,cy])*1.13+[cx,cy];D.fill(o,INK,.008);D.fill(e,WH,.012)
        pr=.048 if scared else .078;px=cx+(k*.012 if scared else -k*.030);py=cy+(.0 if scared else -.025);D.fill(np.stack([px+pr*np.cos(q),py+pr*1.12*np.sin(q)],1),INK*.6,.016);D.fill(np.stack([px+pr*.35+pr*.30*np.cos(q),py+pr*.42+pr*.30*np.sin(q)],1),WH,.020,2)
        br=[[.10,.300],[.22,.345],[.37,.300]] if scared else [[.050,.085],[.20,.180],[.400,.262]];D.line(A(br)*A([k,1]),.060 if scared else .092,.040 if scared else .060,.014,INK,.024,24)
    if scared:                                                                                     # a drop of sweat
        t=np.linspace(0,1,14);tube(mm,np.stack([.53+0*t,.30-.20*t,hz(.53,.2)-.05-.02*np.sin(t*3)],1),.050*np.sin(np.clip(t*1.05,0,1)*np.pi*.88)+.004,A([150,214,244.]),10)
    return mm
P['Cocky','Head']=eyes(False);P['Scared','Head']=eyes(True)
def scarf():
    mm=M();n=73;a=np.linspace(np.pi,3*np.pi,n);b=np.linspace(0,2*np.pi,19);AA,BB=np.meshgrid(a,b,indexing='ij');bk=.5-.5*np.cos(AA);f=.022*np.sin(BB*3+AA*4)+.018*np.sin(AA*9+BB*2);r=.19+.04*bk+f;Rr=.76
    mm.add(np.stack([(Rr+r*np.cos(BB))*np.sin(AA)*1.06,.80+.03*bk+r*1.02*np.sin(BB),-(Rr+r*np.cos(BB))*np.cos(AA)],2),mix(MU,MU2,np.clip(.42-11*f,0,1)*.9),quads(n,19))
    ball(mm,[.62,.78,.74],[.19,.19,.17],MU,16)
    for sg,l,ph in((-1,1.55,0),(1,1.15,1.7)):
        U,Q=np.meshgrid(np.linspace(-1,1,9),np.linspace(0,1,34),indexing='ij');wd=.13+.09*Q;x=.62+sg*.10+.16*Q*sg+U*wd+.05*np.sin(Q*6+ph);y=.76-l*Q*.62-.06*np.abs(np.sin(U*6+ph))*(Q>.95);z=.84+l*.62*Q+.10*np.sin(Q*5+ph)+.045*np.sin(U*3+Q*7+ph);Pt=np.stack([x,y,z],2);N=norms(Pt);N=np.where(N[...,1:2]<0,-N,N);slab(mm,Pt,N,mix(MU,MU2,.40+.45*np.sin(U*3+Q*7)),.05,MU2)
    # a patch sewn on the tunic
    U,Q=np.meshgrid(np.linspace(-1,1,9),np.linspace(-1,1,9),indexing='ij');Pt=np.stack([-.46+.25*U+.03*Q,-.18+.25*Q-.03*U,-.625+0*U],2);N=np.zeros_like(Pt);N[...,2]=-1;slab(mm,Pt,N,mix(MU,MU2,.15+.5*((np.abs(U)>.9)|(np.abs(Q)>.9))),.05,MU2)
    for k in range(4):
        for s in(-1,1):q=-.75+.5*k;tube(mm,A([[-.46+.25*q+.03*s*.8,-.18+s*.17,-.655],[-.46+.25*q+.03*s*1.2,-.18+s*.31,-.650]]),.018,TUN2*.6,6);tube(mm,A([[-.46+s*.17,-.18+.25*q,-.655],[-.46+s*.31,-.18+.25*q,-.650]]),.018,TUN2*.6,6)
    return mm
P['Scarf','UpperTorso']=scarf()
def sash():
    mm=M();rbox(mm,[.10,-.08,-.26],[1.12,1.135,1.13],[.63,.645,.64],lambda a,y,t,f:mix(MU,MU2,.15+.35*np.abs(np.sin(t*9+a))),m=10,n=73,th=.05,fold=lambda a,y,t:.012*np.sin(t*14+np.sin(a*3)));ball(mm,[-.55,-.08,-.70],[.15,.15,.11],MU,14)
    for sg,l in((-1,.62),(1,.48)):
        U,Q=np.meshgrid(np.linspace(-1,1,7),np.linspace(0,1,16),indexing='ij');Pt=np.stack([-.55+sg*(.05+.13*Q)+U*(.075+.04*Q),-.12-l*Q,-.70-.05*np.sin(Q*3)+.02*U],2);N=np.zeros_like(Pt);N[...,2]=-1;slab(mm,Pt,N,mix(MU,MU2,.3+.4*Q),.04,MU2)
    return mm
P['Sash','LowerTorso']=sash()
for S,k in(('Left',-1),('Right',1)):
    m=M();saw=lambda a,y,t:.028*(((-y*7.0+a/(2*np.pi))%1)**.8);rbox(m,[.30,.05,-.30],[.505,.510,.500],[.505,.510,.500],lambda a,y,t,f:mix(LINEN2,LINEN,sm(.002,.012,f)*.9),m=30,n=49,fold=saw,th=.05);P['Shin'+S,S+'LowerLeg']=m
for S,k in(('Left',-1),('Right',1)):                                                          # big leather mitts, a mustard cuff
    m=M();u=np.linspace(-np.pi,np.pi,33);w=np.linspace(-np.pi/2,np.pi/2,19);U,Q=np.meshgrid(u,w,indexing='ij');e=lambda t,p:np.sign(t)*np.abs(t)**p
    m.add(np.stack([.42*e(np.cos(Q),.55)*e(np.cos(U),.6),-.10+.44*e(np.sin(Q),.6),.47*e(np.cos(Q),.55)*e(np.sin(U),.6)],2),mix(HOOD*.9,HOOD2,.5-.5*np.sin(Q)),quads(33,19));ball(m,[-k*.20,.0,-.44],[.17,.26,.17],HOOD*.9,14)
    b=np.linspace(0,2*np.pi+.05,40);tube(m,np.stack([.47*e(np.cos(b),.6),.30+0*b,.50*e(np.sin(b),.6)],1),.095,MU,10);P['Glove'+S,S+'Hand']=m
def rope():
    mm=M();n=97;a=np.linspace(0,2*np.pi,n);q=lambda f:np.sign(f)*np.abs(f)**.5
    for j,y in enumerate((.42,.12,-.18,-.48)):
        path=np.stack([1.98*q(np.sin(a)),y+.05*np.sin(a*2+j),-.72*q(np.cos(a))],1);tube(mm,path,.085,mix(LINEN,LINEN2*.8,.5+.5*np.sin(a*46)),9)
    ball(mm,[0,-.02,-.80],[.22,.20,.15],LINEN,14)
    for s in(-1,1):t=np.linspace(0,1,14);tube(mm,np.stack([s*(.10+.34*t),-.02-.36*t+.18*np.sin(t*3),-.84-.05*np.sin(t*3)],1),.060*(1-.4*t),LINEN*.92,8)
    return mm
P['Rope','UpperTorso']=rope()
def feet():
    mm=M();a=np.linspace(0,2*np.pi,61)
    for j in range(3):tube(mm,np.stack([1.03*np.sign(np.sin(a))*np.abs(np.sin(a))**.5-.50,.10+.16*j+0*a,-.55*np.sign(np.cos(a))*np.abs(np.cos(a))**.5],1),.080,mix(LINEN,LINEN2*.8,.5+.5*np.sin(a*30)),9)
    t=np.linspace(0,1,60);tube(mm,np.stack([-.50+0*t,-.75-6.0*t,0*t],1),.080,mix(LINEN,LINEN2*.8,.5+.5*np.sin(t*220)),9);return mm
P['RopeUp','RightLowerLeg']=feet()
def brow(kind):
    mm=M();D=Draw(mm)
    for k in(-1,1):D.line(A([[.09,.205],[.20,.245],[.33,.325]] if kind=='angry' else [[.09,.365],[.20,.330],[.33,.235]])*A([k,1]),.070,.040,.014,A([62,40,24.]),.012,22)
    if kind=='sad':D.line([[-.17,-.33],[0,-.27],[.17,-.33]],.026,.026,.006,INK,.012,20)
    return mm
P['AvAngry','Head']=brow('angry');P['AvSad','Head']=brow('sad')
P['Purse','-']=R.P['Purse','-'];P['Coin','-']=R.P['Coin','-']
HIDE_IN_RENDER={'Scared','Rope','RopeUp','AvAngry','AvSad'}
BODY['UpperTorso']=box(-.72,.72,1.06,.56,TUN);BODY['LowerTorso']=box(-1.0,.5,1.08,.58,TUN)
for s in('Left','Right'):
    BODY[s+'UpperArm']=box(-.56,.56,.43,.43,TUN);BODY[s+'LowerArm']=box(-.45,.5,.42,.42,TUN);BODY[s+'Hand']=box(-.25,.25,.30,.33,INK);BODY[s+'UpperLeg']=box(-.55,.55,.47,.47,HOOD);BODY[s+'LowerLeg']=box(-.52,.52,.46,.46,HOOD);BODY[s+'Foot']=box(-.21,.21,.42,.60,INK)
h=B.BODY['Head'];BODY['Head']=h
if __name__=='__main__':
    import pickle;out={k:v.out() for k,v in P.items()};pickle.dump(out,open('model_thief.pkl','wb'));body={k:v.out() for k,v in BODY.items()};pickle.dump(body,open('body_thief.pkl','wb'));print(sum(len(v[0]) for v in out.values()),sum(len(v[2]) for v in out.values()))
    import cv2,view;s=view.shot;H=HIDE_IN_RENDER
    L=lambda hide:[(v+A(OFF[on]),c,t) for (n,on),(v,c,t) in out.items() if on in OFF and n not in hide]+[(v+A(OFF[on]),c,t) for on,(v,c,t) in body.items()]
    a,b,c=L(H),L({'Cocky','AvAngry','AvSad'}),L(H)
    av=[(v+A(OFF['Head']),c_,t) for (n,on),(v,c_,t) in out.items() if n=='AvSad']+[(body['Head'][0]+A(OFF['Head']),body['Head'][1],body['Head'][2])]
    cv2.imwrite('thief1.jpg',np.vstack([np.hstack([s(a,0,3,15,(0,3.2,0)),s(a,35,4,15,(0,3.2,0)),s(a,150,5,15,(0,3.2,0)),s(b,20,4,15,(0,3.2,0))]),np.hstack([s(a,0,1,5.0,(0,5.6,0)),s(a,-36,3,5.0,(0,5.6,0)),s(b,0,2,5.0,(0,5.6,0)),s(av,0,2,5.0,(0,5.6,0))])]))
