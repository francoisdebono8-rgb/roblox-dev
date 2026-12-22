"""The cast and props of the three staged clips (22/12, 1 h): the toll bandit with
three faces, the thief, an old lady and her broom, a log, a broken wall, a barrel, a
finish line. All original, on the avatar's Roblox body. Names: B_ bandit, T_ thief,
G_ granny, A_ avatar, P_ props."""
import numpy as np
import thief_model as T, bandit_model as B, rodeur_model as R
from bandit_model import A,M,mix,sm,curve,slab,tube,ball,quads,lock,norms,loft,strip,Draw,hz,OFF,STEEL,STEEL2,LEA,LEA2,LINEN,LINEN2,rbox,box
R.zf=hz;P={};SHIFT={'B':-9,'T':0,'G':9,'A':18,'P':27};INK=A([22,18,24.]);WH=A([255,252,244.]);RED=A([176,36,40.]);SCAR=A([196,96,84.])
for (n,on),m in B.P.items():
    if on in OFF:P['B_'+n,on]=m
for (n,on),m in T.P.items():
    if on in OFF:P[('A_' if n[:2]=='Av' else 'T_')+n,on]=m
q=np.linspace(0,2*np.pi,36,endpoint=False)
def scar(D):
    D.line([[-.315,.300],[-.265,.130],[-.285,-.040],[-.235,-.200]],.022,.014,.022,SCAR,.013,30)
    for y,w in((.215,.05),(-.10,.045)):D.line([[-.275-w,y+.012],[-.275+w,y-.012]],.012,.012,.004,SCAR,.0135,8)
    for x,y in((-.13,-.47),(-.04,-.50),(.05,-.50),(.14,-.47)):D.line([[x,y],[x*1.05,y-.075]],.040,.012,.010,B.HR2,.012,10)
def shock():
    mm=M();D=Draw(mm)
    for k in(-1,1):
        c=A([k*.215,.09]);e=np.stack([.165*np.cos(q),.200*np.sin(q)],1);D.fill(c+e*1.12,INK,.010);D.fill(c+e,WH,.014);D.fill(c+np.stack([.042*np.cos(q),.050*np.sin(q)],1),INK,.018,3)
        D.line(A([[.09,.375],[.22,.430],[.36,.375]])*A([k,1]),.062,.040,.014,B.HR2,.016,22)
    e=np.stack([.095*np.cos(q),-.300+.115*np.sin(q)],1);D.fill(e,INK,.012);D.fill(np.stack([.055*np.cos(q),-.345+.045*np.sin(q)],1),A([176,62,66.]),.016,3);scar(D);return mm
def dizzy():
    mm=M();D=Draw(mm);t=np.linspace(0,1,40)
    for k in(-1,1):
        a=t*4.6*np.pi;r=.018+.150*t;D.line(np.stack([k*.215+r*np.cos(a)*k,.07+r*np.sin(a)],1)[::2],.030,.030,.004,INK,.012,90)
        D.line(A([[.09,.300],[.21,.350],[.35,.290]])*A([k,1]),.058,.040,.014,B.HR2,.014,20)
    D.line([[-.20,-.30],[-.12,-.25],[-.04,-.32],[.04,-.25],[.12,-.32],[.20,-.27]],.028,.028,.004,INK,.012,40);scar(D);return mm
P['B_Shock','Head']=shock();P['B_Dizzy','Head']=dizzy()
# ---------------------------------------------------------------- the old lady
GH=A([214,210,216.]);GH2=A([140,136,150.]);SH=A([124,92,164.]);SH2=A([66,46,98.]);AP=A([244,238,226.]);AP2=A([190,180,164.])
def ghair():
    mm=M();n=61;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.42,.765,26);AA,Y=np.meshgrid(a,y,indexing='ij');line=.36-.80*sm(.60,-.05,np.cos(AA))+.10*np.exp(-(np.sin(AA)/.16)**2)*(np.cos(AA)>0);Yc=np.maximum(Y,line);r=.80-.17*np.clip((np.abs(Yc)-.38)/.37,0,1)**2+.012*np.sin(AA*26)*sm(.75,.3,Yc)
    mm.add(np.stack([r*np.sin(AA),Yc,-r*np.cos(AA)],2),mix(GH,GH2,.32+.30*np.sin(AA*26)[...,None]*0+.0),quads(n,26));t=np.linspace(0,1,14);TT,Q=np.meshgrid(t,a,indexing='ij');rr=.63*np.sqrt(np.clip(1-TT**2,0,1));mm.add(np.stack([rr*np.sin(Q),.745+.12*TT,-rr*np.cos(Q)],2),mix(GH,GH2,.25),quads(14,n))
    ball(mm,[0,1.04,.22],[.36,.33,.36],mix(GH,GH2,.12),22)
    for k in range(5):b=np.linspace(0,2*np.pi+.1,30);c=.34*np.cos((k-2)*.42);tube(mm,np.stack([c*np.cos(b),1.04+.30*np.sin((k-2)*.42)+0*b,.22+c*np.sin(b)],1),.030,GH2,6)
    tube(mm,A([[-.62,1.16,.22],[.62,.98,.22]]),.030,A([170,60,60.]),8);ball(mm,[-.64,1.17,.22],[.075,.075,.075],A([224,154,36.]),12);return mm
P['G_Hair','Head']=ghair()
def glasses():
    mm=M()
    for k in(-1,1):
        b=np.linspace(0,2*np.pi+.05,44);x=k*.235+.190*np.cos(b);yv=.05+.180*np.sin(b);tube(mm,np.stack([x,yv,hz(x,yv)-.085],1),.026,A([196,150,60.]),8)
        tube(mm,A([[k*.42,.08,hz(.42,.08)-.06],[k*.74,.10,-.18],[k*.80,.09,.10]]),.020,A([196,150,60.]),7)
    tube(mm,A([[-.05,.07,-.835],[0,.10,-.845],[.05,.07,-.835]]),.022,A([196,150,60.]),7);return mm
P['G_Glasses','Head']=glasses()
def gface(angry):
    mm=M();D=Draw(mm)
    for k in(-1,1):
        if angry:
            e=np.stack([k*.235+.120*np.cos(q),.045+.115*np.sin(q)],1);e[:,1]=np.minimum(e[:,1],.085+.36*k*(e[:,0]-k*.235));D.fill(e,WH,.010);D.fill(np.stack([k*.215+.046*np.cos(q),.030+.046*np.sin(q)],1),INK,.015,3);D.line(A([[.040,.115],[.20,.215],[.42,.330]])*A([k,1]),.100,.060,.020,GH*.92,.026,24)
            D.line(A([[.30,-.36],[.35,-.27],[.33,-.18]])*A([k,1]),.012,.012,.004,A([176,116,86.]),.010,10)
        else:
            D.line(A([[.125,.030],[.235,.105],[.345,.030]])*A([k,1]),.034,.034,.008,INK,.012,20);D.line(A([[.12,.275],[.24,.310],[.36,.270]])*A([k,1]),.052,.034,.012,GH*.9,.014,18);D.fill(np.stack([k*.42+.075*np.cos(q),-.165+.052*np.sin(q)],1),A([238,140,120.]),.008)
    if angry:
        e=[[-.20,-.24],[.20,-.24],[.235,-.31],[.20,-.38],[-.20,-.38],[-.235,-.31]];D.fill(e,INK,.010);D.fill(A(e)*A([.88,1])+A([0,.0]),WH,.013)
        for x in(-.12,-.04,.04,.12):D.line([[x,-.245],[x,-.375]],.010,.010,.0,INK,.017,6)
        D.line([[-.205,-.31],[.205,-.31]],.012,.012,.0,INK,.017,8)
        for x,yv in((-.54,.30),):D.line([[x,yv-.10],[x+.05,yv]],.030,.030,.0,A([206,40,40.]),.016,6)
    else:D.line([[-.15,-.27],[0,-.335],[.15,-.27]],.028,.028,.008,A([140,60,60.]),.012,18)
    return mm
P['G_Happy','Head']=gface(False);P['G_Angry','Head']=gface(True)
def shawl():
    mm=M();n=81;a=np.linspace(-np.pi,np.pi,n);t=np.linspace(0,1,16);AA,Q=np.meshgrid(a,t,indexing='ij');e=lambda f,p:np.sign(f)*np.abs(f)**p;fr=np.exp(-((np.abs(AA))/.42)**2);y=.80-(.62+.55*np.exp(-((np.abs(AA)-np.pi)/.9)**2)-.30*fr)*Q;rx=.62+.60*sm(0,.45,Q);rz=.60+.14*sm(0,.5,Q);w=1+.025*np.sin(AA*11)*Q
    Pt=np.stack([rx*w*e(np.sin(AA),.62),y+.03*np.abs(np.sin(AA*14))*(Q>.95),-rz*w*e(np.cos(AA),.62)],2);N=np.stack([np.sin(AA),.3+0*Q,-np.cos(AA)],2);C=mix(SH,SH2,.30+.35*np.sin(AA*11)*Q);C=np.where((np.abs(Q-.80)<.06)[...,None],A([236,200,120.]),C);slab(mm,Pt,N,C,.05,SH2);ball(mm,[0,.52,-.76],[.12,.12,.08],A([224,154,36.]),14);return mm
P['G_Shawl','UpperTorso']=shawl()
def apron():
    mm=M();U,Q=np.meshgrid(np.linspace(-1,1,21),np.linspace(0,1,22),indexing='ij');Pt=np.stack([U*(.72+.16*Q),.22-1.42*Q-.05*np.abs(np.sin(U*8))*(Q>.96),-.70-.05*Q+.02*np.sin(U*9)*Q],2);N=np.zeros_like(Pt);N[...,2]=-1;slab(mm,Pt,N,mix(AP,AP2,.14+.30*np.sin(U*9)*Q+.4*(np.abs(U)>.93)),.05,AP2)
    U,Q=np.meshgrid(np.linspace(-1,1,9),np.linspace(0,1,9),indexing='ij');Pt=np.stack([U*.34,-.36-.42*Q,-.79+0*U],2);N=np.zeros_like(Pt);N[...,2]=-1;slab(mm,Pt,N,mix(A([222,120,110.]),A([150,66,62.]),.6*((np.abs(U)>.85)|(Q<.12))),.06,AP2);rbox(mm,[.30,.20,.10],[1.12]*3,[.655]*3,AP,m=6,n=61,th=.04);return mm
P['G_Apron','LowerTorso']=apron()
# ---------------------------------------------------------------- props (each round its own centre)
def broom():
    mm=M();t=np.linspace(0,1,24);tube(mm,np.stack([0*t,2.3-3.6*t,0*t],1),.075,mix(A([176,120,66.]),A([110,66,34.]),.4+.3*np.sin(t*31)),9);r=np.random.RandomState(2)
    for k in range(64):
        a=r.rand()*2*np.pi;d=np.sqrt(r.rand());p0=A([.10*d*np.cos(a),-1.15,.10*d*np.sin(a)]);p1=A([.46*d*np.cos(a),-2.30-.16*r.rand(),.30*d*np.sin(a)]);u=np.linspace(0,1,6)[:,None];tube(mm,p0*(1-u)+p1*u+A([0,0,0])*u,.030,A([222,180,92.])*(.78+.3*r.rand()),5)
    for y in(-1.22,-1.36,-1.50):b=np.linspace(0,2*np.pi+.1,20);tube(mm,np.stack([(.13-.10*(y+1.22))*np.cos(b),y+0*b,(.13-.08*(y+1.22))*np.sin(b)],1),.036,RED,6)
    return mm
P['P_Broom','-']=broom()
def log():
    """as tall as the avatar's chest, his own plain face cut in the bark"""
    mm=M();n=97;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-1.95,1.95,44);AA,Y=np.meshgrid(a,y,indexing='ij');r=.86+.035*np.sin(AA*17+1.6*np.sin(Y*1.7))+.022*np.sin(AA*31+Y*2.3)+.03*np.sin(Y*2.1+AA*2);BK=A([122,82,50.]);BK2=A([58,36,22.]);mm.add(np.stack([r*np.sin(AA),Y,-r*np.cos(AA)],2),mix(BK,BK2,np.clip(.45-9*(r-.86),0,1)),quads(n,44))
    for s in(-1,1):
        RR,Q=np.meshgrid(np.linspace(0,1,24),a,indexing='ij');C=mix(A([232,196,140.]),A([176,124,72.]),(np.sin(RR*34)>.25)*.7);mm.add(np.stack([.855*RR*np.sin(Q),s*(1.95+.02*(1-RR)),-.855*RR*np.cos(Q)],2),C,quads(24,n))
    for (x,yv,z,dx,dy,dz) in((.62,.55,.45,.55,.42,.30),(-.70,-.35,.30,-.50,.30,.20)):t=np.linspace(0,1,8)[:,None];tube(mm,A([x,yv,z])+A([dx,dy,dz])*t,.20*(1-.25*t[:,0]),BK,10);ball(mm,A([x+dx,yv+dy,z+dz]),[.155,.10,.155],A([232,196,140.]),12)
    z=lambda x,yv:-np.sqrt(np.clip(.915**2-np.asarray(x)**2,0,None))
    for k in(-1,1):e=np.stack([k*.20+.085*np.cos(q),.98+.150*np.sin(q)],1);mm.add(np.concatenate([np.c_[e,z(e[:,0],0)-.012],[[k*.20,.98,-.935]]]),INK,[[i,(i+1)%36,36] for i in range(36)]+[[(i+1)%36,i,36] for i in range(36)])
    t=np.linspace(-.26,.26,14);tube(mm,np.stack([t,.52+0*t,z(t,0)-.005],1),.036,INK,8);return mm
P['P_Log','-']=log()
def puff(s):
    mm=M();r=np.random.RandomState(s);ball(mm,[0,0,0],[.72,.66,.70],WH,20)
    for k in range(9):a=k*2.4;z=1-2*(k+.5)/9;h=np.sqrt(1-z*z);ball(mm,[.52*h*np.cos(a),.50*z,.52*h*np.sin(a)],[.34+.12*r.rand()]*3,WH*(.94+.06*r.rand()),14)
    return mm
P['P_Puff','-']=puff(1)
WALL=A([232,196,128.]);WALL2=A([150,112,66.]);CORE=A([120,84,56.])
def hole():
    """a man-sized hole seen on the wall's face, its broken rim and its cracks"""
    mm=M();r=np.random.RandomState(7);n=26;a=np.linspace(0,2*np.pi,n,endpoint=False);rad=1.75+.34*r.randn(n).clip(-1,1);e=np.stack([rad*np.cos(a)*1.02,rad*np.sin(a)*1.10],1);mm.add(np.concatenate([np.c_[e,0*a-.03],[[0,0,-.03]]]),A([14,10,14.]),[[(i+1)%n,i,n] for i in range(n)]+[[i,(i+1)%n,n] for i in range(n)])
    for i in range(n):
        p=A([*e[i],-.06]);s=.20+.16*r.rand();B0=(r.rand(8,3)-.5)*.10+A([[x,yv,z] for x in(-.5,.5) for yv in(-.5,.5) for z in(-.5,.5)])*A([s*1.5,s,.34]);c,sn=np.cos(a[i]+1.57+.5*r.randn()),np.sin(a[i]+1.57);B0=np.c_[B0[:,0]*c-B0[:,1]*sn,B0[:,0]*sn+B0[:,1]*c,B0[:,2]]+p;F=[[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]];mm.add(B0,WALL*(.80+.25*r.rand()) if i%3 else CORE,F)
    for k in range(11):
        t=k*2*np.pi/11+.2*r.randn();p=[A([1.7*np.cos(t),1.85*np.sin(t)])]
        for _ in range(5):t+=.35*r.randn();p.append(p[-1]+(.35+.35*r.rand())*A([np.cos(t),np.sin(t)]))
        p=A(p);tube(mm,np.c_[p,0*p[:,0]-.03],np.linspace(.060,.012,len(p)),A([70,48,30.]),5)
    return mm
P['P_Hole','-']=hole()
def chunk(s):
    mm=M();r=np.random.RandomState(20+s);B0=(A([[x,yv,z] for x in(-.5,.5) for yv in(-.5,.5) for z in(-.5,.5)])+(r.rand(8,3)-.5)*.45)*A([.9,.7,.45]);F=[[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]
    V=A([B0[i] for f in F for i in f]);C=A([(WALL if k in(0,1,2,3) else WALL2)*(.85+.25*r.rand()) for k,f in enumerate(F) for _ in range(3)]);mm.add(V,C,[[3*k,3*k+1,3*k+2] for k in range(12)]);return mm
for s in(1,2,3):P[f'P_Chunk{s}','-']=chunk(s)
def barrel():
    mm=M();n=97;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-1.5,1.5,22);AA,Y=np.meshgrid(a,y,indexing='ij');r=1.42+.22*(1-(Y/1.5)**2);g=np.abs(((AA/(2*np.pi)*18)%1)-.5);mm.add(np.stack([(r-.03*(g>.46))*np.sin(AA),Y,-(r-.03*(g>.46))*np.cos(AA)],2),mix(A([160,104,58.]),A([84,50,28.]),.25+.6*(g>.44)+.15*np.sin(np.floor(AA/(2*np.pi)*18)*2.3)),quads(n,22));mm.add(np.stack([(r-.16)*np.sin(AA),Y,-(r-.16)*np.cos(AA)],2),A([90,56,32.]),quads(n,22)[:,::-1])
    for yv in(-1.05,1.05):b=np.linspace(0,2*np.pi+.05,60);rr=1.46+.22*(1-(yv/1.5)**2);tube(mm,np.stack([rr*np.cos(b),yv+0*b,rr*np.sin(b)],1),.085,STEEL2,7)
    b=np.linspace(0,2*np.pi+.05,60);tube(mm,np.stack([1.36*np.cos(b),1.5+0*b,1.36*np.sin(b)],1),.085,A([120,76,42.]),7)
    RR,Q=np.meshgrid(np.linspace(0,1,14),a,indexing='ij');mm.add(np.stack([1.40*RR*np.sin(Q),1.12+.03*np.sin(RR*14),-1.40*RR*np.cos(Q)],2),mix(A([84,176,214.]),A([186,232,244.]),.5+.5*np.sin(RR*14)),quads(14,n));return mm
P['P_Barrel','-']=barrel()
m=M();ball(m,[0,0,0],[.5,.62,.5],A([150,214,244.]),14);P['P_Drop','-']=m
def finish():
    mm=M()
    for k in(-1,1):
        t=np.linspace(0,1,30);tube(mm,np.stack([k*4.6+0*t,6.6*t,0*t],1),.20*(1+.10*(np.abs(((t*7)%1)-.5)>.46)),mix(A([150,170,84.]),A([88,108,46.]),.4+.5*(np.abs(((t*7)%1)-.5)>.44)),12);ball(mm,[k*4.6,6.75,0],[.30,.30,.30],RED,14)
    U,Q=np.meshgrid(np.linspace(-1,1,97),np.linspace(0,1,13),indexing='ij');chk=((np.floor((U+1)*8-1e-6)+np.floor(Q*3-1e-6))%2)>0;Pt=np.stack([U*4.5,6.35-1.55*Q-.22*(1-U*U),.14*np.sin(U*8)],2)
    for z,s in((-.03,1),(.03,-1)):f=quads(97,13);mm.add(Pt+A([0,0,z]),np.where(chk[...,None],INK*1.5,WH*.96),f if s>0 else f[:,::-1])
    return mm
P['P_Finish','-']=finish()
def brush():
    mm=M();t=np.linspace(0,1,12);tube(mm,np.stack([0*t,.9-1.3*t,0*t],1),.085,A([176,120,66.]),9);rbox(mm,[-.36,-.60],[.42]*2,[.16]*2,STEEL,m=5,n=33,th=.03);r=np.random.RandomState(3)
    for k in range(46):x=.38*(2*r.rand()-1);z=.12*(2*r.rand()-1);tube(mm,A([[x,-.56,z],[x*1.06,-1.12-.08*r.rand(),z]]),.026,WALL if k%2 else LINEN,4)
    return mm
P['P_Brush','-']=brush()
def cup():
    mm=M();n=41;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.22,.24,9);AA,Y=np.meshgrid(a,y,indexing='ij');r=.20+.10*sm(-.22,.1,Y);mm.add(np.stack([r*np.sin(AA),Y,-r*np.cos(AA)],2),mix(A([120,176,170.]),A([70,120,116.]),.3),quads(n,9));RR,Q=np.meshgrid(np.linspace(0,1,5),a,indexing='ij');mm.add(np.stack([.28*RR*np.sin(Q),.16+0*Q,-.28*RR*np.cos(Q)],2),A([170,196,96.]),quads(5,n));return mm
P['P_Cup','-']=cup()
P['P_Purse','-']=R.P['Purse','-'];P['P_Coin','-']=R.P['Coin','-']
if __name__=='__main__':
    import pickle,cv2,view;out={k:v.out() for k,v in P.items()};pickle.dump(out,open('model_cast.pkl','wb'));print(len(out),sum(len(v[0]) for v in out.values()),sum(len(v[2]) for v in out.values()))
    s=view.shot;H=(T.BODY,B.BODY)
    def who(p,body,hide,col=None):
        L=[(v+A(OFF[on]),c,t) for (n,on),(v,c,t) in out.items() if n[:2]==p and n[2:] not in hide]
        for on,m in body.items():
            v,c,t=m.out();L.append((v+A(OFF[on]),(np.broadcast_to(A(col),c.shape) if col is not None and on not in('Head',) and 'Hand' not in on else c),t))
        return L
    G=[(150,104,128.)]
    g1=who('G_',T.BODY,{'Angry'},(150,104,128));g2=who('G_',T.BODY,{'Happy'},(150,104,128));b1=who('B_',B.BODY,{'Face','Dizzy'});b2=who('B_',B.BODY,{'Face','Shock'})
    pr=lambda n,at=(0,0,0),k=1.:[(out[n,'-'][0]*k+A(at),out[n,'-'][1],out[n,'-'][2])]
    r1=np.hstack([s(g1,20,3,14,(0,3.3,0)),s(g1,0,1,5,(0,5.6,0)),s(g2,0,1,5,(0,5.6,0)),s(b1,0,1,5,(0,5.6,0)),s(b2,0,1,5,(0,5.6,0))])
    r2=np.hstack([s(pr('P_Log'),18,8,8,(0,0,0)),s(pr('P_Hole')+pr('P_Chunk1',(-2.6,-2.6,-.6))+pr('P_Chunk2',(2.4,-2.7,-.6)),0,2,10,(0,-.3,0)),s(pr('P_Barrel'),0,24,8,(0,0,0)),s(pr('P_Finish'),12,2,16,(0,3.4,0)),s(pr('P_Broom',(-1.6,0,0))+pr('P_Brush',(.4,.4,0),1.5)+pr('P_Cup',(1.7,-1.2,0),2.)+pr('P_Puff',(1.6,1.2,0),.8),12,6,9,(0,0,0))])
    cv2.imwrite('cast1.jpg',np.vstack([r1,r2]))
