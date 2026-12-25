"""The tailor's workshop (DESIGN 25/12, brief V2 « L'atelier du tailleur »): a terrace over the great street where the village's fighters try
their clothes on. Pieces: name -> (parts, Roblox material, options): tex = a surface of the village's own kit (assets/KonohaV2Surfaces.rbxmx),
axis = the way its boards or its rows run, tile = studs per picture; smooth = cloth, turned wood. No black outline on any of them: the
village has none. Game axes: x (the screen's right is -x), y up, -z towards the reader."""
from props import *
W=(255,255,255);TH=(196,44,40);TH2=(150,34,34);LIN=(240,226,198);LIN2=(214,196,162)
NAV=(58,74,122);NAV2=(40,52,92);CRE=(238,226,202);ASAGI=(150,160,140);OCR=(214,150,70);GRN=(72,120,88);PLU=(118,66,112);BRK=(176,70,54)
rs=lambda s:np.random.RandomState(s)
def tone(c,k):return tuple(np.clip(np.array(c,float)*k,0,255))
def lathe(P,c,k=14,at=(0,0,0),ax='y'):
    """turned wood: P = (radius, height) from the foot up"""
    P=np.array(P,float);n=len(P);a=np.linspace(0,2*math.pi,k,endpoint=False);V=np.concatenate([np.c_[r*np.cos(a),0*a+h,r*np.sin(a)] for r,h in P])
    F=[(i*k+j,(i+1)*k+j,(i+1)*k+(j+1)%k,i*k+(j+1)%k) for i in range(n-1) for j in range(k)]+[tuple(range(k)),tuple((n-1)*k+j for j in range(k))[::-1]]
    if ax=='x':V=V[:,[1,0,2]]
    if ax=='z':V=V[:,[0,2,1]]
    return V+np.array(at,float),F,c
def cloth(rings,c,k=28,folds=7,deep=.05,seed=0,hem=None,trim=None,shade=.30):
    """a hanging tube of cloth: rings = (x, y, z, half width, half depth), folds that open towards the hem; darker in the hollows"""
    q=rs(seed);R=np.array(rings,float);tt=np.linspace(0,1,len(R));u=np.linspace(0,1,max(len(R),9));band=[False]*len(u)
    if hem:e=1-hem[0];u=np.r_[u[u<e-.01],e,e,1.];band=[False]*(len(u)-2)+[True]*2                             # the hem starts on its own row: a clean edge
    rings=np.stack([np.interp(u,tt,R[:,j]) for j in range(5)],1);n=len(u);a=np.linspace(0,2*math.pi,k,endpoint=False);ph=q.uniform(0,6.28,3);V=[];C=[]
    for i,(x,y,z,w,d) in enumerate(rings):
        t=u[i];f=(np.sin(folds*a+ph[0]+.7*t)+.5*np.sin((folds+3)*a+ph[1]-t*1.1))/1.5;m=1+deep*(.25+1.6*t**1.3)*f/max(d,.15)*.35
        sx=np.sign(np.cos(a))*np.abs(np.cos(a))**.72;sz=np.sign(np.sin(a))*np.abs(np.sin(a))**.85
        V.append(np.c_[x+w*sx*(1+(m-1)*.35),np.full(k,y)+.02*np.sin(3*a+ph[2])*t,z+d*sz*m])
        b=np.array(c,float)
        if band[i]:b=np.array(hem[1],float)
        g=1-shade*(1-f)/2*(.35+.65*t);C.append(b*g[:,None])
    V=np.concatenate(V);C=np.concatenate(C)
    F=[(i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j) for i in range(n-1) for j in range(k)]+[tuple(range(k))[::-1],tuple((n-1)*k+j for j in range(k))]
    return V,F,C
def ribbon(P,w,c,t=.03,n=(0,0,-1)):                                          # a flat band along P
    v,f=tube(np.array(P,float),[w]*len(P),4,t/w,n);return v,f,c
def stitches(P,c=TH,l=.13,gap=.085,w=.028,jit=.12,seed=1,z=0):
    """a running stitch along P (x,y at z): short thick threads, none quite like the other"""
    P=np.array(P,float);s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))];q=rs(seed);L=[];u=0
    at=lambda k:np.array([np.interp(k,s,P[:,i]) for i in range(P.shape[1])])
    while u+l<s[-1]:
        a,b=at(u),at(u+l*q.uniform(.85,1.1));d=b-a;o=np.array([-d[1],d[0]]+[0]*(P.shape[1]-2))*q.uniform(-jit,jit);a=a+o;b=b-o
        if P.shape[1]==2:a=np.r_[a,z];b=np.r_[b,z]
        m=(a+b)/2+np.array([0,0,-.022]);v,f=tube(np.array([a,m,b]),[w*.7,w,w*.7],5);L.append((v,f,c));u+=l+gap
    return L
def gate(x,y,z,s,c):                                                        # our mark, « La Porte »: two posts, a lintel, the sun behind
    a=np.linspace(0,2*math.pi,20,endpoint=False);L=[(np.c_[x+s*np.cos(a),y+s*np.sin(a),0*a+z],[tuple(range(20))],c)];d=NAV2
    for lo,hi in(((-.62,-.62),(-.40,.42)),((.40,-.62),(.62,.42)),((-.86,.34),(.86,.58)),((-.60,.02),(.60,.16))):
        p=np.array([(lo[0],lo[1]),(hi[0],lo[1]),(hi[0],hi[1]),(lo[0],hi[1])])*s*.86+np.array([x,y]);L.append((np.c_[p,np.full(4,z-.012)],[(3,2,1,0)],d))
    return L
# ---------------------------------------------------------------- the terrace
def terrasse():
    q=rs(4);D=[];x=-17.
    while x<16:                                                             # boards towards the street, none the same width
        w=q.uniform(.92,1.34);D.append(bx((x+.02,-.42,-13),(x+w-.02,q.uniform(-.012,.012),5.5),tone(W,q.uniform(.86,1.0)),.025));x+=w
    F=[bx((-17,-1.3,5.3),(16,-.40,5.75),tone(W,.9),.05)]                      # the edge beam
    for x in np.arange(-15,16,3.0):F.append(bx((x-.2,-1.0,-13),(x+.2,-.42,5.4),tone(W,.8),.03))
    P=[]                                                                    # posts, their foot, the plate they carry
    for x,z in((8.6,4.3),(-13.4,4.3)):P+=[bx((x-.34,-.2,z-.34),(x+.34,12,z+.34),W,.09),bx((x-.52,0,z-.52),(x+.52,.42,z+.52),tone(W,.86),.08)]
    T=[bx((-15,8.55,4.0),(12,9.1,4.6),W,.08)]
    M=[bx((-17,0,4.75),(16,1.12,5.25),W,.03)]                                 # the low wall, plastered
    K=[];n=8;u=np.linspace(-1,1,n)                                            # its coping, a curved row of the village's tiles
    y=1.56-.46*np.abs(u)**1.7;z=5.0+.58*u;V=np.concatenate([np.c_[np.full(n,xx),y,z] for xx in(-17.1,16.1)]+[np.c_[np.full(n,xx),y-.12,z] for xx in(-17.1,16.1)])
    K.append((V,[(j,j+1,n+j+1,n+j) for j in range(n-1)]+[(2*n+j+1,2*n+j,3*n+j,3*n+j+1) for j in range(n-1)]+[(0,2*n,2*n+n-1,n-1),(n,2*n-1,4*n-1,3*n)],W))
    R=[];v,f=tube(np.array([[-17.2,1.60,5.0],[16.2,1.60,5.0]]),[.17,.17],8,.9);R.append((v,f,tone(W,.92)))
    S=[bx((-1.95,0,-1.7),(1.95,.26,1.75),W,.06),bx((-1.72,-.02,-1.5),(-1.4,.12,1.6),tone(W,.8),.02)]     # the board he is measured on
    S[0]=(S[0][0],S[0][1],tone(W,1.))
    H=[]                                                                    # the short curtain under the beam: five widths, one caught up
    w0=1.62
    for i in range(4):
        x=8.0-w0*(i+.5);h=[1.62,1.70,1.50,1.66][i];H.append(cloth([(x,8.62-h*t,4.12+.05*math.sin(i*2+3*t),w0*.47,.055+.05*t) for t in np.linspace(0,1,7)],NAV,30,6,.05,i,(.09,CRE),shade=.34))
    v,f=tube(np.array([[8.4,8.62,4.12],[1.3,8.62,4.12]]),[.07,.07],8);B=[(v,f,W)]
    return {'Deck':(D,'Wood',dict(tex='bois_miel',axis='z',tile=9)),'Under':(F,'Wood',dict(tex='bois_sombre',axis='x',tile=8)),'Posts':(P,'Wood',dict(tex='bois_sombre',axis='y',tile=8)),
        'Plate':(T,'Wood',dict(tex='bois_sombre',axis='x',tile=8)),'Wall':(M,'Concrete',dict(tex='enduit_creme',axis='x',tile=9)),'Tiles':(K,'Slate',dict(tex='tuile_orange',axis='z',tile=4.2)),
        'Ridge':(R,'Slate',dict(tex='tuile_orange',axis='x',tile=5)),'Step':(S,'Wood',dict(tex='bois_clair',axis='x',tile=8)),'Curtain':(H,'SmoothPlastic',dict(smooth=True)),'Rod':(B,'Wood',dict(tex='bois_sombre',axis='x',tile=8))}
# ---------------------------------------------------------------- the clothes stand: three pieces, three outlines
def portant():
    P=[];w=2.75
    for s in(-1,1):P+=[bx((s*w-.13,0,-.13),(s*w+.13,5.35,.13),W,.04),bx((s*w-.16,0,-.85),(s*w+.16,.26,.85),tone(W,.9),.05)]
    v,f=tube(np.array([[-w-.55,5.2,0],[w+.55,5.2,0]]),[.115,.115],10);B=[(v,f,W)]
    for s in(-1,1):B.append(lathe([(.12,0),(.17,.03),(.17,.16),(.10,.24)],W,10,(s*(w+.5)-(.24 if s<0 else 0),5.2,0),'x'))
    J=[]                                                                    # 1: a short jacket, its back to us, shoulders square, our mark between them
    x=1.55;J.append(cloth([(x,5.0,0,.42,.16),(x,4.86,0,.92,.24),(x,4.5,0,1.0,.30),(x,3.9,0,.98,.31),(x,3.2,.02,1.02,.32),(x,2.55,.03,1.10,.34)],BRK,30,5,.05,3,(.10,CRE)))
    for s in(-1,1):J.append(cloth([(x+s*.86,4.84,0,.22,.20),(x+s*1.02,4.4,.01,.30,.24),(x+s*1.14,3.7,.02,.34,.25),(x+s*1.20,3.05,.03,.37,.26)],tone(BRK,.96),18,4,.05,5+s,(.16,CRE)))
    J+=gate(x,3.98,-.345,.44,CRE);J.append(bx((x-.36,4.86,-.20),(x+.36,5.08,.20),CRE,.05))
    K=[]                                                                    # 2: a long robe seen from its side, one sleeve folded up over the bar, mended in red
    x=-.55;K.append(cloth([(x,5.02,0,.20,.20),(x,4.7,0,.50,.36),(x,3.9,0,.56,.40),(x-.02,2.9,0,.62,.42),(x-.04,1.9,.02,.70,.46),(x-.05,1.05,.02,.80,.50)],NAV,28,6,.07,8,(.05,OCR)))
    K.append(cloth([(x+.02,4.72,-.36,.26,.12),(x+.16,4.2,-.52,.40,.16),(x+.20,3.55,-.56,.50,.17),(x+.16,3.22,-.55,.50,.17)],tone(NAV,1.14),22,4,.04,9))
    K.append(cloth([(x+.16,3.20,-.62,.50,.12),(x+.02,3.62,-.80,.48,.13),(x-.06,3.98,-.84,.46,.11)],tone(NAV,1.32),22,3,.03,11,(.30,CRE)))      # the cuff, turned back up
    K+=stitches([(x+.42,3.36,-.90),(x+.26,3.52,-.94),(x+.10,3.60,-.965),(x-.10,3.66,-.985),(x-.32,3.70,-.96)],TH,.15,.06,.034,.10,3)
    K+=stitches([(x+.40,3.22,-.86),(x+.22,3.37,-.91),(x+.06,3.45,-.94),(x-.14,3.50,-.95),(x-.34,3.54,-.92)],TH,.15,.06,.034,.10,4)
    v,f=tube(np.array([[x-.34,3.62,-.95],[x-.46,3.40,-.98],[x-.40,3.12,-.96],[x-.50,2.82,-.93]]),[.018]*4,5);K.append((v,f,TH))
    T=[]                                                                    # 3: wide trousers thrown over the bar, two legs of unequal length
    for i,(dx,h,d) in enumerate(((-.30,2.35,-.17),(.34,1.75,-.20))):
        x=-1.98+dx;T.append(cloth([(x,5.33,0,.34,.13),(x,5.12,d*.9,.36,.09),(x,4.6,d*1.3,.40,.13),(x+.02,4.0,d*1.4,.45,.15),(x+.03,5.2-h,d*1.5,.52,.17)],tone(OCR,1-.07*i),22,5,.05,20+i,(.08,tone(OCR,.72))))
        T.append(cloth([(x,5.33,.02,.34,.12),(x,5.05,.20,.36,.08),(x,4.4,.24,.40,.12),(x,3.9-.3*i,.26,.44,.14)],tone(OCR,.86),18,4,.05,30+i))
    return {'Frame':(P,'Wood',dict(tex='bois_sombre',axis='y',tile=8)),'Bar':(B,'Wood',dict(tex='bois_sombre',axis='x',tile=8)),'Jacket':(J,'SmoothPlastic',dict(smooth=True)),'Robe':(K,'SmoothPlastic',dict(smooth=True)),'Trousers':(T,'SmoothPlastic',dict(smooth=True))}
# ---------------------------------------------------------------- the counter: a pile of cloth, a spool near its edge
def spool(at,s,c,ax='y',wood=W):
    x,y,z=at;t=[(.0,0),(.40,0),(.42,.05),(.40,.12),(.20,.15),(.20,.85),(.40,.88),(.42,.95),(.40,1.0),(0,1.0)];A=lathe([(r*s,h*s) for r,h in t],wood,16,at,ax)
    q=[(.21,.16)]
    for i in range(9):q+=[(.335-.03*abs(i-4)/4,.17+.66*i/9+.018),(.315-.03*abs(i-4)/4,.17+.66*(i+.55)/9+.018)]
    q+=[(.21,.84)];return A,lathe([(r*s,h*s) for r,h in q],c,18,at,ax)
def comptoir():
    P=[bx((-2.9,2.05,-1.15),(2.9,2.34,1.15),W,.05),bx((-2.7,.0,-.95),(-2.35,2.1,-.6),tone(W,.9),.04),bx((2.35,.0,-.95),(2.7,2.1,-.6),tone(W,.9),.04),bx((-2.7,.0,.6),(-2.35,2.1,.95),tone(W,.8),.04),bx((2.35,.0,.6),(2.7,2.1,.95),tone(W,.8),.04),bx((-2.6,1.5,-.9),(2.6,2.08,-.72),tone(W,.84),.03)]
    C=[];y=2.34;q=rs(12)
    for i,(c,h,w) in enumerate(((GRN,.30,1.12),(CRE,.20,1.05),(NAV,.34,1.10),(PLU,.18,1.0),(OCR,.26,1.02),(BRK,.22,.92))):
        a=q.uniform(-7,7);dx=q.uniform(-.06,.06);n=7;L=[]                      # folded: the round of the fold towards us, the leaves behind
        for k in range(2):
            t=np.linspace(-math.pi/2,math.pi/2,n);r=h/4;yy=y+h*(.25+.5*k);R=[(-.72-r*math.cos(b)*1.6,yy+r*math.sin(b)) for b in t]+[(.72,yy+r),(.72,yy-r)];R=np.array(R);m=len(R)
            xs=np.linspace(-w,w,9);V=[];Cc=[]
            for j,xx in enumerate(xs):V.append(np.c_[np.full(m,xx),R[:,1]+.012*math.sin(xx*3+i+k),R[:,0]+.03*math.sin(xx*2.2+i)]);Cc.append(np.tile(np.array(c)*(1-.10*k+.04*math.sin(xx*4+i)),(m,1)))
            V=np.concatenate(V);L.append((V,[(j*m+u,j*m+(u+1)%m,(j+1)*m+(u+1)%m,(j+1)*m+u) for j in range(8) for u in range(m)]+[tuple(range(m))[::-1],tuple(8*m+u for u in range(m))],np.concatenate(Cc)))
        C+=yawed(L,(1.25+dx,0),a);y+=h
    A,B=spool((-1.75,2.34,-.55),.86,TH);A2,B2=spool((-1.05,2.34+.30,-.10),.62,(236,222,190),'z')
    v,f=tube(np.array([[-1.98,2.74,-.76],[-1.92,2.42,-.98],[-1.86,2.37,-1.16],[-1.84,2.18,-1.22],[-1.90,1.72,-1.20],[-1.80,1.30,-1.22]]),[.022]*6,5)
    return {'Table':(P,'Wood',dict(tex='bois_clair',axis='x',tile=8)),'Pile':(C,'SmoothPlastic',dict(smooth=True)),'Spools':([A],'Wood',dict(tex='bois_miel',axis='y',tile=3)),'Thread':([B,(v,f,TH)],'SmoothPlastic',dict(smooth=True))}
# ---------------------------------------------------------------- the pattern screen: his choices are pinned on it
def paravent(w,h,label):
    """w x h, its foot at y 0; the sewn label (name, state, action) takes the last `label` studs; the paper is at z -.04, the label at -.10"""
    P=[]
    for s in(-1,1):P.append(bx((s*w/2-.17,-.0,-.16),(s*w/2+.17,h,.16),W,.05))
    P2=[bx((-w/2-.30,h-.02,-.20),(w/2+.30,h+.26,.20),W,.07),bx((-w/2,.18,-.13),(w/2,.44,.13),tone(W,.9),.04)]
    n=26;q=rs(6);X=np.linspace(-w/2+.10,w/2-.10,n);Y=np.linspace(.40,h,12);z=lambda x,y:-.04+.03*max(0,abs(x)-w/2+.55)*math.cos((y-1.0)/.86*2*math.pi)
    V=np.array([(x,y,z(x,y)) for y in Y for x in X]);sh=np.array([.985-.10*max(0,abs(x)-w/2+.6)*(1-math.cos((y-1.0)/.86*2*math.pi))/2+.012*math.sin(x*9)*math.sin(y*7) for y in Y for x in X])
    S=[(V,[(i*n+j,(i+1)*n+j,(i+1)*n+j+1,i*n+j+1) for i in range(11) for j in range(n-1)],np.array(ASAGI)*sh[:,None])]
    y0,y1=.62,.62+label;m=22;X=np.linspace(-w/2+.42,w/2-.42,m);e=lambda x:.02*math.sin(x*5)                       # the label: linen, its hem turned, sewn with pale thread
    V=[];C=[]
    for k,(yy,zz) in enumerate(((y0,-.07),(y0+.02,-.13),(y0+.10,-.12),(y1-.10,-.12),(y1-.02,-.13),(y1,-.07))):
        for x in X:V.append((x,yy+e(x+k)*.5,zz-.008*math.sin(x*3)));C.append(np.array(LIN)*(1. if k in(2,3) else .90))
    L=[(np.array(V),[(k*m+j,(k+1)*m+j,(k+1)*m+j+1,k*m+j+1) for k in range(5) for j in range(m-1)],np.array(C))]
    x0,x1=-w/2+.54,w/2-.54;L+=stitches([(x0,y1-.17),(x1,y1-.17)],LIN2,.16,.12,.02,.05,2,-.13)+stitches([(x0,y0+.17),(x1,y0+.17)],LIN2,.16,.12,.02,.05,3,-.13)
    K=[]                                                                    # laced to the posts: what holds the cloth, on both sides
    for sg in(-1,1):
        for i in range(int((h-1.2)/.86)):
            y=1.0+i*.86;x=sg*(w/2-.02);v,f=tube(np.array([[x-sg*.30,y,-.075],[x-sg*.08,y+.10,-.19],[x+sg*.17,y+.20,-.19],[x+sg*.23,y+.24,0]]),[.026]*4,5);K.append((v,f,(238,226,200)));K.append(blob((x-sg*.31,y,-.07),.045,(214,164,84),i,1.))
    return {'Frame':(P,'Wood',dict(tex='bois_sombre',axis='y',tile=8)),'Rails':(P2,'Wood',dict(tex='bois_sombre',axis='x',tile=8)),'Paper':(S,'SmoothPlastic',dict(smooth=True)),'Label':(L,'SmoothPlastic',dict(smooth=True)),'Lace':(K,'SmoothPlastic',{})}
# ---------------------------------------------------------------- the small things pinned on it
def patch(w=2.5,h=.74):                                                     # the action: a piece of cloth sewn on the label; white, dyed in the game
    n=17;X=np.linspace(-w/2,w/2,n);V=[];C=[]
    for k,(yy,zz) in enumerate(((-h/2,0),(-h/2+.02,-.06),(-h/2+.09,-.085),(h/2-.09,-.085),(h/2-.02,-.06),(h/2,0))):
        for x in X:u=abs(x)/(w/2);V.append((x*(1-.012*(k in(0,5))),yy*(1-.05*u**6),zz*(1-.6*u**12)));C.append(np.array(W)*(1. if k in(2,3) else .84))
    r=[(-w/2+.12,h/2-.13),(w/2-.12,h/2-.13),(w/2-.12,-h/2+.13),(-w/2+.12,-h/2+.13),(-w/2+.12,h/2-.13)]
    return {'Cloth':([(np.array(V),[(k*n+j,(k+1)*n+j,(k+1)*n+j+1,k*n+j+1) for k in range(5) for j in range(n-1)],np.array(C))],'SmoothPlastic',dict(smooth=True)),'Sewn':(stitches(r,(246,236,214),.12,.09,.018,.06,5,-.088),'SmoothPlastic',{})}
def tete():                                                                 # the head form hats and hair are cut on; its middle is the head's
    P=[(.0,-1.22),(.46,-1.22),(.48,-1.12),(.20,-1.05),(.17,-.78),(.24,-.66),(.44,-.56),(.545,-.36),(.565,-.05),(.555,.22),(.47,.44),(.30,.56),(.0,.59)];v,f,c=lathe(P,(214,170,120),18)
    v=v.copy();k=v[:,1]>-.7;v[k,2]*=.98;return {'Form':([(v,f,(222,182,134))],'Wood',dict(smooth=True))}
def cintre():                                                               # nothing worn there: the hanger, bare
    x=np.linspace(-1,1,11);v,f=tube(np.c_[x,.10-.34*np.abs(x)**1.5,0*x],[.075]*11,7);H=[(v,f,W)];a=np.linspace(-.5,3.6,10);v,f=tube(np.r_[[[0,.08,0],[0,.30,0]],np.c_[.17*np.sin(a-.6)+.03,.50-.17*np.cos(a-.6),0*a]],[.028]*12,6)
    return {'Hanger':(H,'Wood',dict(tex='bois_miel',axis='x',tile=5)),'Hook':([(v,f,(120,112,104))],'SmoothPlastic',dict(smooth=True))}
def bobine():A,B=spool((0,-.5,0),1.,W);return {'Wood':([A],'Wood',dict(tex='bois_miel',axis='y',tile=3)),'Thread':([B],'SmoothPlastic',dict(smooth=True))}
def echeveau():                                                             # a hank of thread, twisted on itself: a hair colour; white, dyed in the game
    L=[];t=np.linspace(0,1,15)
    for h in range(5):
        a=h*2*math.pi/5+t*6.4;r=.20*np.sin(np.pi*np.clip(t*.94+.03,0,1))**.45;P=np.c_[r*np.cos(a),.92-1.84*t,r*np.sin(a)*.8];v,f=tube(P,.125*np.sin(np.pi*np.clip(t*.9+.05,0,1))**.35,7);C=np.array(W)*(.80+.20*(v[:,2:]<0));L.append((v,f,C))
    B=[];a=np.linspace(0,2*math.pi,13)
    for y in(.60,-.62):v,f=tube(np.c_[.25*np.cos(a),0*a+y,.21*np.sin(a)],[.05]*13,5,cap=False);B.append((v,f,(238,226,198)))
    return {'Thread':(L,'SmoothPlastic',dict(smooth=True)),'Tie':(B,'SmoothPlastic',dict(smooth=True))}
def etoffe():                                                               # a cutting of the cloth, its edge pinked, one corner lifted; two dyes, as the outfit
    n=7;o=[];s=.5
    for i in range(4):
        for j in range(n*2):
            u=-1+j/n;e=s*(1+.07*(j%2));p={0:(u*s,-e),1:(e,u*s),2:(-u*s,e),3:(-e,-u*s)}[i];o.append(p)
    o=np.array(o);z=lambda p:-.03-.16*np.clip((p[:,0]+p[:,1]-.45)/.6,0,1)**1.6+.012*np.sin(p[:,0]*9);m=len(o);I=o*.55
    V=np.r_[np.c_[o,z(o)],np.c_[I,z(I)],[[0,0,-.03]]];F=[(j,m+j,m+(j+1)%m,(j+1)%m) for j in range(m)]+[(m+j,2*m,m+(j+1)%m) for j in range(m)]
    b=np.array([(-.52,-.44),(.50,-.44),(.50,-.24),(-.52,-.24)]);return {'Cloth':([(V,F,W)],'SmoothPlastic',dict(smooth=True)),'Edge':([(np.c_[b,z(b)-.02],[(3,2,1,0)],W)],'SmoothPlastic',{})}
def epingle():                                                              # the brass pin that holds a thing on the paper
    return {'Pin':([blob((0,0,-.05),.055,(222,176,90),1,1.)],'SmoothPlastic',dict(smooth=True))}
def felt(P,c=(255,255,255),z0=-.09,z1=0,b=.02):                                 # a cutting of felt: any outline, its front, its edge
    from mathutils.geometry import tessellate_polygon
    P=np.array(P,float);n=len(P);A=(P[:,0]*np.roll(P[:,1],-1)-P[:,1]*np.roll(P[:,0],-1)).sum()/2;P=P if A>0 else P[::-1]
    F=[tuple(t) for t in tessellate_polygon([[Vector((x,y,0)) for x,y in P]])];V=np.r_[np.c_[P,np.full(n,z0)],np.c_[P,np.full(n,z1)]]
    G=[]
    for t in F:
        a_=(P[t[1]][0]-P[t[0]][0])*(P[t[2]][1]-P[t[0]][1])-(P[t[1]][1]-P[t[0]][1])*(P[t[2]][0]-P[t[0]][0]);G.append(t if a_<0 else t[::-1])
    C=np.r_[np.tile(np.array(c,float),(n,1)),np.tile(np.array(c,float)*.7,(n,1))]
    return V,G+[(j,(j+1)%n,n+(j+1)%n,n+j) for j in range(n)],C
def disc(x,y,r,n=14,ry=None,a0=0):return [(x+r*math.cos(a0+2*math.pi*i/n),y+(ry or r)*math.sin(a0+2*math.pi*i/n)) for i in range(n)]
def turnp(P,d,at=(0,0)):a=math.radians(d);return [(at[0]+x*math.cos(a)-y*math.sin(a),at[1]+x*math.sin(a)+y*math.cos(a)) for x,y in P]
RICE=(226,232,224);INKF=(34,52,64)
def patrons():
    """the kinds of looks, cut in felt like a tailor's patterns: read by their outline alone (x here is the reader's right: turned at the end)"""
    k=INKF;l=RICE;f=lambda *p:[felt(q,k) for q in p];d=lambda *p:[felt(q,l,-.115,-.085) for q in p];O={}
    O['set']=f([(-.12,.48),(0,.34),(.12,.48),(.22,.46),(.40,.20),(.29,.10),(.22,.18),(.24,-.04),(.34,-.48),(.07,-.48),(0,-.14),(-.07,-.48),(-.34,-.48),(-.24,-.04),(-.22,.18),(-.29,.10),(-.40,.20),(-.22,.46)])+d([(-.235,-.02),(.235,-.02),(.235,.05),(-.235,.05)])
    O['top']=f([(-.14,.42),(0,.24),(.14,.42),(.26,.40),(.52,.12),(.37,-.04),(.27,.07),(.29,-.42),(-.29,-.42),(-.27,.07),(-.37,-.04),(-.52,.12),(-.26,.40)])+d([(-.275,-.19),(.28,-.19),(.28,-.10),(-.273,-.10)])
    O['bottom']=f([(-.26,.45),(.26,.45),(.37,-.45),(.07,-.45),(0,.10),(-.07,-.45),(-.37,-.45)])+d([(-.262,.30),(.262,.30),(.262,.37),(-.262,.37)])
    O['arms']=f([(-.24,-.46),(.18,-.46),(.17,-.24),(-.21,-.24)],[(-.21,-.19),(.17,-.19),(.16,.0),(-.18,.0)],[(-.17,.05),(.15,.05),(.17,.16),(.31,.24),(.33,.34),(.25,.35),(.15,.30),(.12,.46),(-.15,.46),(-.20,.30)])
    O['feet']=f([(-.42,-.36),(.48,-.36),(.50,-.24),(-.42,-.24)],[(-.38,-.19),(-.36,.40),(.02,.40),(.03,.10),(.30,-.02),(.44,-.12),(.46,-.19)])+d([(-.37,.14),(.03,.14),(.03,.22),(-.365,.22)])
    O['headband']=f([(-.26,-.03),(.50,-.03),(.50,.19),(-.26,.19)],[(-.30,.17),(-.30,-.01),(-.52,-.34),(-.60,-.20)],[(-.28,.02),(-.20,-.05),(-.24,-.44),(-.38,-.38)])+d([(-.06,.0),(.38,.0),(.38,.16),(-.06,.16)])
    O['mask']=f([(-.40,.46),(-.16,.30),(.16,.30),(.40,.46),(.40,.02),(.26,-.28),(0,-.46),(-.26,-.28),(-.40,.02)])+d([(-.28,.10),(-.08,.0),(-.12,-.06),(-.26,-.02)],[(.28,.10),(.08,.0),(.12,-.06),(.26,-.02)],[(-.05,-.22),(.05,-.22),(0,-.30)])
    O['cape']=f([(-.13,.45),(.13,.45),(.24,.30),(.45,-.42),(.27,-.34),(.14,-.46),(0,-.36),(-.14,-.46),(-.27,-.34),(-.45,-.42),(-.24,.30)])+d(disc(0,.33,.055,8))
    O['back']=f(turnp([(-.36,-.13),(.36,-.13),(.36,.13),(-.36,.13)],38),turnp([(.38,-.075),(.52,-.075),(.52,.075),(.38,.075)],38),turnp([(-.52,-.075),(-.38,-.075),(-.38,.075),(-.52,.075)],38))+d(turnp([(-.07,-.132),(.07,-.132),(.07,.132),(-.07,.132)],38))
    O['hair']=f([(-.36,-.34),(-.44,-.02),(-.54,.06),(-.40,.14),(-.44,.32),(-.26,.28),(-.20,.48),(-.02,.34),(.16,.48),(.22,.28),(.44,.30),(.38,.12),(.53,.04),(.42,-.04),(.36,-.34),(.24,-.06),(.12,.02),(.04,-.12),(-.06,.02),(-.20,-.08)])
    O['hairColor']=f(disc(0,.0,.20,16,.46))+d(turnp([(-.22,-.028),(.22,-.028),(.22,.028),(-.22,.028)],0,(0,.27)),turnp([(-.22,-.028),(.22,-.028),(.22,.028),(-.22,.028)],0,(0,-.27)),turnp([(-.20,-.018),(.20,-.018),(.20,.018),(-.20,.018)],42),turnp([(-.15,-.018),(.15,-.018),(.15,.018),(-.15,.018)],42,(.04,.16)),turnp([(-.15,-.018),(.15,-.018),(.15,.018),(-.15,.018)],42,(-.04,-.16)))
    O['victory']=f(disc(0,.27,.13,12),[(-.13,.10),(.13,.10),(.36,.44),(.46,.38),(.24,.0),(.15,-.10),(.26,-.46),(.12,-.46),(0,-.20),(-.12,-.46),(-.26,-.46),(-.15,-.10),(-.24,.0),(-.46,.38),(-.36,.44)])
    O['emote']=f([(-.20,-.44),(.16,-.44),(.24,-.16),(.44,.06),(.38,.16),(.20,.04),(.19,.38),(.10,.40),(.08,.10),(.055,.46),(-.045,.46),(-.05,.10),(-.09,.42),(-.18,.40),(-.17,.06),(-.24,.28),(-.32,.25),(-.28,-.14)])
    O['aura']=f([(0,-.46),(.24,-.36),(.33,-.14),(.26,.10),(.16,.20),(.14,.06),(.05,.30),(-.06,.48),(-.10,.22),(-.22,.08),(-.32,-.12),(-.24,-.36)])+d([(0,-.38),(.13,-.30),(.13,-.14),(.02,.06),(-.12,-.12),(-.13,-.30)])
    O['chakra']=f([(-.32,.32),(.32,.32),(.32,.45),(-.32,.45)],[(-.32,-.45),(.32,-.45),(.32,-.32),(-.32,-.32)],[(-.20,-.27),(.20,-.27),(.25,0),(.20,.27),(-.20,.27),(-.25,0)])+d([(-.24,.06),(.24,.13),(.24,.18),(-.24,.11)],[(-.24,-.13),(.24,-.06),(.24,-.01),(-.24,-.08)])
    O['title']=f([(-.50,0),(-.34,.24),(.48,.24),(.48,-.24),(-.34,-.24)])+d(disc(-.32,0,.05,8),[(-.16,.06),(.36,.06),(.36,.13),(-.16,.13)],[(-.16,-.12),(.20,-.12),(.20,-.05),(-.16,-.05)])
    O['frame']=f([(-.44,-.44),(.44,-.44),(.44,.44),(-.44,.44)])+d([(-.33,-.33),(.33,-.33),(.33,.33),(-.33,.33)])+[felt(disc(0,.07,.13,12),k,-.14,-.10),felt([(-.24,-.33),(.24,-.33),(.18,-.13),(-.18,-.13)],k,-.14,-.10)]
    return {n:([(v*np.array([-1,1,1]),[q[::-1] for q in F],c) for v,F,c in L],'SmoothPlastic',{}) for n,L in O.items()}
ALL=dict(UiTerrasse=terrasse,UiPortant=portant,UiComptoir=comptoir,UiParavent=lambda:paravent(7.2,10.4,2.75),UiParaventTel=lambda:paravent(11.2,10.0,2.35),UiPatch=patch,UiTete=tete,UiCintre=cintre,UiBobine=bobine,UiEcheveau=echeveau,UiEtoffe=etoffe,UiPatrons=patrons)
SKIN=dict(bois_miel=(176,120,72),bois_sombre=(110,84,66),bois_clair=(206,170,122),enduit_creme=(230,206,158),tuile_orange=(222,130,56))
if __name__=='__main__':
    import sys
    look(LATE,(-.73,.45,-.61),SKYDAY)
    def show(k,at=(0,0,0),deg=0,s=1.):
        for nm,(L,mt,o) in ALL[k]().items():
            if not L:continue
            g=np.array(SKIN.get(o.get('tex'),(255,255,255)))/255.
            solid(k+nm+str(at),[(np.asarray(v,float)*s@yawR(deg).T+np.array(at,float),f,np.asarray(c,float)*g) for v,f,c in L],0,smooth=bool(o.get('smooth')))
    if sys.argv[1:]==['kinds']:
        solid('ground',[quad([(-30,-30,1),(30,-30,1),(30,30,1),(-30,30,1)],ASAGI)],0)
        for i,(nm,(L,mt,o)) in enumerate(patrons().items()):solid(nm,[(np.asarray(v,float)+np.array([4.4-(i%8)*1.26,.7-1.3*(i//8),0]),f,c) for v,f,c in L],0)
        shoot('atelier_kinds.jpg',1200,330,(0,0,-14),(0,0,0),11.5)
    elif sys.argv[1:]==['small']:
        for i,k in enumerate(('UiTete','UiCintre','UiBobine','UiEcheveau','UiEtoffe','UiPatch')):show(k,(7-i*2.7,2,0),20 if i<4 else 0)
        show('UiPortant',(5,-7,0));show('UiComptoir',(-4,-7,-1),-14);shoot('atelier_small.jpg',1500,900,(0,-1,-26),(0,-1.4,0),32)
    else:
        show('UiTerrasse');show('UiPortant',(5.0,0,2.9),-8);show('UiComptoir',(6.2,0,-2.4),16);show('UiParavent',(-5.6,0,.4),0,.70)
        n=models_n=None
        solid('him',[bx((-1,3.2,-.5),(1,4.8,.5),(40,44,60)),bx((-.6,4.8,-.6),(.6,6.0,.6),(236,206,150)),bx((-1.9,3.0,-.5),(-1.05,4.8,.5),(40,44,60)),bx((1.05,3.0,-.5),(1.9,4.8,.5),(40,44,60)),bx((-1,.26,-.5),(-.06,3.2,.5),(60,56,60)),bx((.06,.26,-.5),(1,3.2,.5),(60,56,60))],0)
        shoot('atelier_wide.jpg',1440,810,(-2.45,4.0,-14.8),(-2.45,3.35,0),30)
