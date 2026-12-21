"""The clip's bandit on a Roblox body (22/12, 0 h 05, François: « je veux que l'autre
perso soit un perso Roblox aussi »): the avatar's own body and layered clothes, and
these pieces, each in the frame of the body part that carries it. Original design."""
import numpy as np
import rodeur_model as R
from percepteur_model import A,M,mix,sm,curve,slab,tube,ball,quads,coin,lock,norms
from rodeur_model import loft,strip,kunai,Draw,STEEL,STEEL2,LEA,LEA2,LINEN,LINEN2,PAPER
P={};BODY={}
INK=A([22,18,24.]);RED=A([176,36,40.]);RED2=A([92,16,24.]);HR=A([58,48,56.]);HR2=A([22,18,26.]);ASH=A([214,206,200.]);SK=A([222,172,130.]);SK2=A([170,112,80.])
OFF={'LowerTorso':(0,3.0,0),'UpperTorso':(0,4.15,0),'Head':(0,5.604,0)}
for s,k in(('Left',-1),('Right',1)): OFF.update({s+'UpperArm':(k*1.45,4.10,0),s+'LowerArm':(k*1.45,3.10,0),s+'Hand':(k*1.45,2.37,0),s+'UpperLeg':(k*.5,1.95,0),s+'LowerLeg':(k*.5,.90,0),s+'Foot':(k*.5,.20,-.15)})
SQ=.34                                                     # how square a section is
def rbox(mm,Y,X,Z,col,**k): return loft(mm,Y,X,Z,pw=SQ,col=col,**k)
# ---------------------------------------------------------------- the face, drawn on the round Roblox head
def hz(x,y):
    r=.752-.17*np.clip((np.abs(y)-.38)/.37,0,1)**2;return -np.sqrt(np.clip(r*r-np.asarray(x)**2,1e-4,None))
R.zf=hz
def face():
    mm=M();D=Draw(mm);q=np.linspace(0,2*np.pi,34,endpoint=False)
    for k in(-1,1):                                         # the avatar's black oval eyes, half shut under heavy brows
        cx=k*.205;cy=.055;e=np.stack([cx+.066*np.cos(q),cy+.125*np.sin(q)],1);top=cy+.052+k*0+.32*k*(e[:,0]-cx);e[:,1]=np.minimum(e[:,1],top);D.fill(e,INK*.7,.010)
        g=np.stack([cx-.018+.019*np.cos(q),cy-.012+.026*np.sin(q)],1);D.fill(g,A([255,250,240.]),.0145,2)
        D.line(A([[.075,.088],[.20,.150],[.36,.205]])*A([k,1]),.082,.046,.018,HR2,.016,26)
    D.line([[-.20,-.305],[-.08,-.330],[.06,-.318],[.215,-.240]],.030,.018,.012,INK,.010,30)            # a crooked half smile
    D.line([[.215,-.205],[.240,-.240],[.225,-.280]],.012,.012,.006,INK,.010,12)
    D.line([[-.315,.300],[-.265,.130],[-.285,-.040],[-.235,-.200]],.022,.014,.022,A([196,96,84.]),.013,30) # the scar, through one eye
    for y,w in((.215,.05),(-.10,.045)):D.line([[-.275-w,y+.012],[-.275+w,y-.012]],.012,.012,.004,A([196,96,84.]),.0135,8)
    for x,y in((-.13,-.47),(-.04,-.50),(.05,-.50),(.14,-.47)):D.line([[x,y],[x*1.05,y-.075]],.040,.012,.010,HR2,.012,10)          # a short tuft on the chin
    return mm
P['Face','Head']=face()
def hair():
    """shaved sides, a thick crest swept back in big locks, tied in a knot; one ash streak"""
    mm=M();rng=np.random.RandomState(5)
    n=61;a=np.linspace(-np.pi,np.pi,n);y=np.linspace(-.40,.765,26);AA,Y=np.meshgrid(a,y,indexing='ij')                       # the shaved cap
    r=.775-.17*np.clip((np.abs(Y)-.38)/.37,0,1)**2;front=np.cos(AA)>.35;lowr=sm(.40,.46,Y);side=np.abs(np.sin(AA))
    X=r*np.sin(AA);Z=-r*np.cos(AA);line=.40-.80*sm(.55,-.05,np.cos(AA));keep=Y>=line-.03
    Yc=np.maximum(Y,line);rc=.775-.17*np.clip((np.abs(Yc)-.38)/.37,0,1)**2;V=np.stack([rc*np.sin(AA),Yc,-rc*np.cos(AA)],2);mm.add(V,np.broadcast_to(mix(HR2,HR,.35),V.shape),quads(n,26))
    cap=M();t=np.linspace(0,1,14);T,Q=np.meshgrid(t,a,indexing='ij');rr=.60*np.sqrt(np.clip(1-T**2,0,1));mm.add(np.stack([rr*np.sin(Q),.745+.05*T,-rr*np.cos(Q)],2),HR2,quads(14,n))
    for i,x0 in enumerate((-.50,-.34,-.17,0,.17,.34,.50)):                                                              # the crest
        for j in range(3):
            q=x0/.52;h=(1.24-.24*q*q-.05*j)+.03*rng.randn();z0=-.70*np.sqrt(1-.55*q*q)+.42*j;s=np.linspace(0,1,20)
            p0=A([x0*1.08,.44+.24*sm(0,1,j),z0-.05*(j==0)]);p1=A([x0*.92,h,z0+.30]);p2=A([x0*.62,h-.12-.16*j*.5,z0+.86]);p3=A([x0*.34,.80-.18*j,min(z0+1.30,.98)])
            c=((1-s)**3)[:,None]*p0+(3*s*(1-s)**2)[:,None]*p1+(3*s*s*(1-s))[:,None]*p2+(s**3)[:,None]*p3
            ash=(i==5 and j<2) or (i==4 and j==0);col=mix(ASH if ash else HR*(1+.10*rng.randn()),ASH*.62 if ash else HR2,.30+.40*np.cos(s*5+i))
            tube(mm,c,.172*(.62+.38*sm(0,.2,s))*(1-.55*sm(.55,1,s)),col,10,(1.,.72),A([1,0,0.]))
    ball(mm,[0,.86,.70],[.24,.25,.24],HR,18);b=np.linspace(0,2*np.pi+.1,24)
    tube(mm,np.stack([.17*np.cos(b),.80+.17*np.sin(b)*.8,.56+.06*np.sin(b)],1),.050,RED,8)
    for k,(dx,dy) in enumerate(((-.30,.22),(-.12,.42),(.12,.40),(.30,.18),(0,.10),(-.20,-.06),(.20,-.08))):lock(mm,[dx*.25,.88+dy*.2,.78],[dx*1.25,.92+dy,1.16+.06*(k%2)],[dx*.2,.10,.05],.115,.8,HR,HR2,14)
    for x,x1,l,w in((-.34,-.52,.30,.085),(-.12,-.20,.24,.080),(.10,.04,.27,.085),(.30,.42,.34,.090),(.48,.62,.22,.070)):  # a few points fall on the brow
        z=lambda q,y:hz(A([q]),A([y]))[0];lock(mm,[x,.58,z(x,.50)-.02],[x1,.55-l,z(x1,.5-l)-.075],[(x1-x)*.2,.05,-.11],w,.55,ASH if x==.30 else HR,ASH*.62 if x==.30 else HR2,14,A([1,0,0.]))
    return mm
P['Hair','Head']=hair()
# ---------------------------------------------------------------- on the trunk
def trunk():
    mm=M();n=73;a=np.linspace(np.pi,3*np.pi,n);b=np.linspace(0,2*np.pi,19);AA,BB=np.meshgrid(a,b,indexing='ij');bk=.5-.5*np.cos(AA);f=.022*np.sin(BB*3+AA*4)+.018*np.sin(AA*9+BB*2);r=.165+.045*(1-bk)*0+.05*bk+f;Rr=.70+.02*bk
    mm.add(np.stack([(Rr+r*np.cos(BB))*np.sin(AA)*1.05,.80+.03*bk+r*1.02*np.sin(BB),-(Rr+r*np.cos(BB))*np.cos(AA)],2),mix(RED,RED2,np.clip(.42-11*f,0,1)*.9),quads(n,19))                    # the scarf
    for sg,l,ph in((-1,1.75,0),(1,1.35,1.7)):
        U,Q=np.meshgrid(np.linspace(-1,1,9),np.linspace(0,1,36),indexing='ij');wd=.15+.08*Q;x=.55+sg*.13+.10*Q*sg+U*wd+.05*np.sin(Q*6+ph);y=.80-l*Q*.88-.06*np.abs(np.sin(U*6+ph))*(Q>.95);z=.78+.34*np.sin(Q*1.7)+.045*np.sin(U*3+Q*7+ph);Pt=np.stack([x,y,z],2);N=norms(Pt);N=np.where(N[...,2:3]<0,-N,N);slab(mm,Pt,N,mix(RED,RED2,.42+.45*np.sin(U*3+Q*7)),.05,RED2)
    strip(mm,[.88,.66,-.52],[-.98,-.70,-.52],.105,[.04,.05,-1],.10,LEA,.035,th=.06);strip(mm,[.88,.66,.52],[-.98,-.70,.52],.105,[0,.05,1],.10,LEA,.03,th=.06);strip(mm,[.88,.685,-.60],[.88,.685,.60],.105,[.5,1,0],.085,LEA,.02,th=.06)
    for q in(.30,.50,.70):
        c=A([.88,.66,-.52])+(A([-.98,-.70,-.52])-A([.88,.66,-.52]))*q+A([0,.05,-.20]);kunai(mm,c,[-.12,-1,0],.46,(0,0,1));strip(mm,c+A([-.12,-.07,.03]),c+A([.12,-.07,.03]),.055,[0,0,-1],.035,LEA2,0,6)
    t=np.linspace(-1,1,31);end=np.abs(t)>.86;tube(mm,np.stack([t*1.12,-.30+.16*t,0*t+.86],1),.225*np.where(end,1.22,1.),np.where(end[:,None],LEA2,mix(PAPER,PAPER*.8,.5+.5*np.sin(t*3))),22,(1,1),A([0,1,0.]))  # the scroll
    b=np.linspace(0,2*np.pi+.1,26)
    for q in(-.42,.42):tube(mm,np.stack([q*1.12+0*b,-.30+.16*q+.245*np.cos(b),.86+.245*np.sin(b)],1),.036,RED,6)
    d=A([-.62,.785,0]);o=A([-.10,.10,1.16]);h=lambda s:o+d*np.asarray(s)[:,None];s=np.linspace(-1.35,.80,20);tube(mm,h(s),.080,np.where((np.abs(s-.55)<.05)[:,None],RED,INK*1.7),12,(1,.62),A([0,0,1.]));s=np.linspace(.80,.86,3);tube(mm,h(s),.180,STEEL2,4,(1,.9),A([0,0,1.]))
    s=np.linspace(.86,1.55,44);tube(mm,h(s),.068,np.where((np.abs((s*13)%1-.5)<.17)[:,None],LINEN,INK*1.5),10,(1,.7),A([0,0,1.]));return mm
P['Gear','UpperTorso']=trunk()
def belt():
    mm=M();rbox(mm,[.10,-.06,-.22],[1.115,1.13,1.13],[.625,.64,.64],lambda a,y,t,f:mix(LEA,LEA2,.15+.85*(np.abs(t-.5)>.38)),m=9,n=73,th=.05)
    coin(mm,[0,-.06,-.70],.155,.05,STEEL*1.05,n=30)
    for x in(-.62,.55):
        u=np.linspace(-np.pi,np.pi,29);w=np.linspace(-np.pi/2,np.pi/2,15);U,Q=np.meshgrid(u,w,indexing='ij');e=lambda t:np.sign(t)*np.abs(t)**.4;mm.add(np.stack([x+.20*e(np.cos(Q))*e(np.cos(U)),-.20+.20*e(np.sin(Q)),.74+.13*e(np.cos(Q))*e(np.sin(U))],2),mix(LEA,LEA2,.5-.5*np.sin(Q)),quads(29,15));tube(mm,A([[x-.03,-.20,.885],[x+.03,-.20,.885]]),.035,STEEL,8)
    return mm
P['Belt','LowerTorso']=belt()
# ---------------------------------------------------------------- arms and legs
for S,k in(('Left',-1),('Right',1)):
    m=M();rbox(m,[.16,-.10,-.42],[.500,.492,.480],[.500,.492,.480],lambda a,y,t,f:mix(LEA,LEA2,.12+.88*((t<.07)|(t>.93))),m=18,n=49,th=.05)      # a leather guard closed by two straps, one steel plate outside
    U,Q=np.meshgrid(np.linspace(-1,1,13),np.linspace(0,1,16),indexing='ij');y=.09-.44*Q;x=k*(.545+.035*np.cos(U*1.5));wd=.33*(1-.25*np.abs(2*Q-1)**4);Pt=np.stack([0*U+x,y,U*wd],2);N=np.zeros_like(Pt);N[...,0]=k;slab(m,Pt,N,mix(STEEL,STEEL2,.9*((np.abs(U)>.86)|(Q<.07)|(Q>.93))),.05,STEEL2)
    for y in(.02,-.28):rbox(m,[y+.045,y-.045],[.500]*2,[.500]*2,LEA2,m=5,n=49,off=.030,th=.04);tube(m,A([[k*-.04-.05,y,-.545],[k*-.04+.05,y,-.545]]),.042,STEEL,8)
    # the guards tore against the loose sleeves (take 829): not worn
    m=M();saw=lambda a,y,t:.030*(((-y*7.0+a/(2*np.pi)+.06*np.sin(a*2))%1)**.8)                                                                 # linen bands round the shins
    rbox(m,[.40,.20,-.05,-.25],[.520,.525,.520,.510],[.520,.525,.520,.510],lambda a,y,t,f:mix(LINEN2,LINEN,sm(.002,.012,f)*.95),m=34,n=49,fold=saw,th=.05)
    for y in(.40,-.25):rbox(m,[y+.045,y-.045],[.515]*2,[.515]*2,RED*.9,m=5,n=49,off=.032,th=.04)
    P['Shin'+S,S+'LowerLeg']=m
m=M()                                                                                                                                        # the knife case on the right thigh
for y in(.02,-.26):rbox(m,[y+.05,y-.05],[.500]*2,[.500]*2,LINEN,m=5,n=49,off=.02,th=.04)
U,Q=np.meshgrid(np.linspace(-1,1,11),np.linspace(0,1,14),indexing='ij');Pt=np.stack([.60+.03*np.sin(Q*np.pi)+0*U,.12-.52*Q,U*.27],2);N=np.zeros_like(Pt);N[...,0]=1;slab(m,Pt,N,mix(LEA,LEA2,.9*((np.abs(U)>.84)|(Q<.07)|(Q>.93))),.11)
for z in(-.15,0,.15):t=np.linspace(0,1,8);tube(m,np.stack([.56+0*t,.10+.20*t,z+0*t],1),.036,mix(LINEN,LINEN2,.5+.5*np.sin(t*22)),8);b=np.linspace(0,2*np.pi+.2,16);tube(m,np.stack([.56+0*b,.36+.065*np.cos(b),z+.055*np.sin(b)],1),.018,STEEL,6)
P['Case','RightUpperLeg']=m
P['Purse','-']=R.P['Purse','-'];P['Coin','-']=R.P['Coin','-']
# ---------------------------------------------------------------- a stand-in for the dressed Roblox body (shadows and previews only)
CL=A([30,26,34.]);TR=A([24,22,30.])
def box(y0,y1,x,z,c,e=.35):
    m=M();rbox(m,[y0,y0*.98+y1*.02,y1*.98+y0*.02,y1],[x*.97,x,x,x*.97],[z*.97,z,z,z*.97],c,m=8,n=49,th=.02,inner=False);Y=(y0,y1)
    for y,s in((y0,-1),(y1,1)):a=np.linspace(0,2*np.pi,25);q=lambda f:np.sign(f)*np.abs(f)**SQ;m.add(np.concatenate([np.stack([x*.97*q(np.sin(a)),0*a+y,-z*.97*q(np.cos(a))],1),[[0,y,0]]]),c if not callable(c) else CL,[[i,i+1,25] if s>0 else [i+1,i,25] for i in range(24)])
    return m
BODY['UpperTorso']=box(-.72,.72,1.06,.56,CL);BODY['LowerTorso']=box(-1.0,.5,1.08,.58,lambda a,y,t,f:np.where((y<-.90)[...,None],RED,CL))
for s in('Left','Right'):
    BODY[s+'UpperArm']=box(-.56,.56,.43,.43,CL);BODY[s+'LowerArm']=box(-.45,.5,.42,.42,lambda a,y,t,f:np.where((y<-.38)[...,None],RED,CL));BODY[s+'Hand']=box(-.25,.25,.30,.33,INK);BODY[s+'UpperLeg']=box(-.55,.55,.47,.47,TR);BODY[s+'LowerLeg']=box(-.52,.52,.46,.46,TR);BODY[s+'Foot']=box(-.21,.21,.42,.60,INK)
h=M();a=np.linspace(-np.pi,np.pi,61);y=np.linspace(-.75,.75,30);AA,Y=np.meshgrid(a,y,indexing='ij');r=.75-.17*np.clip((np.abs(Y)-.38)/.37,0,1)**2;h.add(np.stack([r*np.sin(AA),Y,-r*np.cos(AA)],2),SK,quads(61,30))
for yy,s in((-.75,-1),(.75,1)):h.add(np.concatenate([np.stack([.58*np.sin(a),0*a+yy,-.58*np.cos(a)],1),[[0,yy,0]]]),SK,[[i,i+1,61] if s<0 else [i+1,i,61] for i in range(60)])
BODY['Head']=h
if __name__=='__main__':
    import pickle;out={k:v.out() for k,v in P.items()};pickle.dump(out,open('model_bandit.pkl','wb'));pickle.dump({k:v.out() for k,v in BODY.items()},open('body_bandit.pkl','wb'));print(sum(len(v[0]) for v in out.values()),sum(len(v[2]) for v in out.values()),max((len(v[2]),k) for k,v in out.items()))
