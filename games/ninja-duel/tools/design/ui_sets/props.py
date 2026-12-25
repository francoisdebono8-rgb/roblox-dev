"""The panels as things of the place (DESIGN 25/12, François: « on a encore les cadres ia »): ema plaques on a red rope, a hanging
scroll, a lacquered sign, a knot, a shelf. x right.., y up, the reader's side is -z. Origins: where each thing hangs or stands."""
from scenes import *
RED2=(190,52,44);RED3=(150,38,36);PAPER=(244,232,206);NAVY2=(36,56,92);GOLDC=(214,164,84);HINO=(226,180,122);HINO2=(196,146,94);CHAR=(70,60,60);CHAR2=(50,44,48);JADE=(28,112,98);JADE2=(18,82,74)
def ext(P,z0,z1,c,b=.05,cs=None):                                          # a cut board: outline P (counter-clockwise from the reader), front face at z0, its edge chamfered
    P=np.array(P,float);n=len(P);m=P.mean(0);d=P-m;r=np.linalg.norm(d,axis=1,keepdims=True);I=P-d/r*b*1.3
    V=np.r_[np.c_[I,np.full(n,z0)],np.c_[P,np.full(n,z0+b)],np.c_[P,np.full(n,z1)]];F=[tuple(range(n)),tuple(range(2*n,3*n))[::-1]]
    for k in(0,n):F+=[(k+j,k+n+j,k+n+(j+1)%n,k+(j+1)%n) for j in range(n)]
    return V,F,c
def grain(P,z,c,seed,n=5,w=.018):                                         # the wood's lines, cut in: long thin leaves
    q=np.random.RandomState(seed);P=np.array(P,float);x0,x1=P[:,0].min(),P[:,0].max();y0,y1=P[:,1].min(),P[:,1].max();L=[]
    for i in range(n):
        y=y0+(y1-y0)*(.10+.74*(i+q.uniform(.1,.9))/n);a=x0+(x1-x0)*q.uniform(.04,.35);b=x0+(x1-x0)*q.uniform(.62,.96);t=np.linspace(0,1,9);X=a+(b-a)*t;Y=y+.05*np.sin(t*5+i)*q.uniform(.4,1.4);W=w*np.sin(t*math.pi)
        V=np.r_[np.c_[X,Y-W,0*X+z],np.c_[X,Y+W,0*X+z]];L.append((V,[(j+1,j,9+j,9+j+1) for j in range(8)],c))
    return L
def rope(a,b,r=.07,c=RED2,k=6,turns=None):                                 # two strands round each other
    a,b=np.array(a,float),np.array(b,float);l=np.linalg.norm(b-a);n=max(4,int(l/.16));t=np.linspace(0,1,n+1);u=(b-a)/l;s=np.cross(u,(0,0,1));s/=np.linalg.norm(s);w=np.cross(u,s);L=[]
    for h,cc in((0,c),(math.pi,tuple(np.array(c)*.86))):
        A=t*l*5.2+h;v,f=tube(a+np.outer(t,b-a)+np.outer(np.cos(A)*r*.55,s)+np.outer(np.sin(A)*r*.55,w),[r*.72]*(n+1),k);L.append((v,f,cc))
    return L
def ema(own=True):                                                        # 3.2 wide: a votive board, its little roof, its cord to the rope above
    P=[(-1.6,-2.25),(1.6,-2.25),(1.6,-.62),(0,-.12),(-1.6,-.62)];c,c2=(HINO,HINO2) if own else (CHAR,CHAR2);L=[ext(P,-.13,.13,c,.05)]+grain(P[:3]+[(-1.6,-.62)],-.15,c2,3 if own else 8,5)
    for s in(-1,1):
        a=np.array([[s*1.78,-.78],[s*1.70,-.56],[0,-.02],[0,-.24]]);a=a if s>0 else a[::-1];L.append(ext(a,-.24,.2,HINO2 if own else CHAR2,.03))
    return L+rope((-.03,.42,0),(-.42,-.22,-.02),.045)+rope((.03,.42,0),(.42,-.22,-.02),.045)
def scroll(w=5.4,h=6.2):                                                  # a hanging scroll: brocade, paper, two wooden rods with their ends, a cord to its nail
    n=18;y=np.linspace(0,-h,n);z=.05*np.sin(np.linspace(0,3.1,n))-.10*np.linspace(0,1,n)**6;L=[]
    def sheet(x0,x1,a,b,c,dz):
        k=(y<=a+1e-6)&(y>=b-1e-6);Y=np.r_[a,y[k],b];Y=np.unique(np.round(Y,4))[::-1];Z=np.interp(-Y,-y,z)+dz;m=len(Y);V=np.r_[np.c_[0*Y+x0,Y,Z],np.c_[0*Y+x1,Y,Z],np.c_[0*Y+x0,Y,Z+.03],np.c_[0*Y+x1,Y,Z+.03]]
        F=[(j,j+1,m+j+1,m+j) for j in range(m-1)]+[(2*m+j+1,2*m+j,3*m+j,3*m+j+1) for j in range(m-1)];F+=[(j+1,j,2*m+j,2*m+j+1) for j in range(m-1)]+[(m+j,m+j+1,3*m+j+1,3*m+j) for j in range(m-1)];return V,F,c
    L.append(sheet(-w/2,w/2,0,-h,NAVY2,0));L.append(sheet(-w/2+.34,w/2-.34,-.62,-h+.62,PAPER,-.03));L.append(sheet(-w/2+.26,w/2-.26,-.54,-.60,GOLDC,-.035));L.append(sheet(-w/2+.26,w/2-.26,-h+.60,-h+.54,GOLDC,-.035))
    def gem(x,y,r,c,zz=-.035):return np.array([[x-r,y,zz],[x,y-r,zz],[x+r,y,zz],[x,y+r,zz]]),[(0,1,2,3)],c
    for j,x in enumerate(np.linspace(-w/2+.34,w/2-.34,11)):                # the brocade's pattern
        for yy in(-.18,-.40):L.append(gem(x+(.23 if yy<-.3 else 0)*(j<10),yy,.055,(96,122,160)))
        for yy in(-h+.20,-h+.40):L.append(gem(x+(.23 if yy<-h+.3 else 0)*(j<10),yy,.055,(96,122,160),-.12))
    for y_ in np.linspace(-.85,-h+.9,13):
        for s in(-1,1):L.append(gem(s*(w/2-.17),y_,.055,(96,122,160)))
    for yy,r,e in((.04,.13,.12),(-h-.06,.20,.34)):
        v,f=tube(np.array([[-w/2-.12,yy,z[-1]*(yy<-1)],[w/2+.12,yy,z[-1]*(yy<-1)]]),[r,r],10);L.append((v,f,WOOD2))
        for s in(-1,1):v,f=tube(np.array([[s*(w/2+.10),yy,z[-1]*(yy<-1)],[s*(w/2+.12+e),yy,z[-1]*(yy<-1)]]),[r*1.32,r*1.18],10);L.append((v,f,RED3))
    v,f=tube(np.array([[-w/2+.02,-h+.05,-.30],[w/2-.02,-h+.05,-.30]]),[.36,.36],14);L.append((v,f,NAVY2))    # what is not unrolled
    for s in(-1,1):
        for j,q_ in enumerate((.98,.74,.5)):v,f=tube(np.array([[s*(w/2-.03+j*.012),-h+.05,-.30],[s*(w/2-.01+j*.012),-h+.05,-.30]]),[.36*q_]*2,14);L.append((v,f,(214,198,164) if j%2 else (240,226,196)))
    return L+rope((-w*.32,.12,0),(0,1.05,0),.045)+rope((w*.32,.12,0),(0,1.05,0),.045)+[blob((0,1.06,-.02),.10,(60,54,56),2,1.)]
def sign(w=4.6,h=1.02):                                                   # the action: a lacquered board, brass at its ends, two cords
    P=[(-w/2,-.45-h/2),(-w/2+.2,-.45-h),(w/2-.2,-.45-h),(w/2,-.45-h/2),(w/2-.2,-.45),(-w/2+.2,-.45)];L=[ext(P,-.15,.13,JADE,.07)]+grain(P,-.17,JADE2,5,3,.014)
    for s in(-1,1):
        a=np.array([[s*(w/2-.42),-.45-h-.03],[s*(w/2-.18),-.45-h-.03],[s*(w/2+.03),-.45-h/2],[s*(w/2-.18),-.42],[s*(w/2-.42),-.42]]);L.append(ext(a if s>0 else a[::-1],-.19,.16,GOLDC,.03));L+=rope((s*(w/2-.9),.05,0),(s*(w/2-.9),-.46,-.02),.045)
    return L
def knot3(tied=True):                                                     # the belt's knot; its tails hang tied, or one leaves to the side
    L=[bx((-.26,-.22,-.16),(.26,.22,.16),RED2,.10)];T=[((-.10,-.12),(-.24,-.55),(-.36,-1.05)),((.10,-.12),(.20,-.50),(.24,-.92))] if tied else [((-.12,-.10),(-.46,-.30),(-1.02,-.26)),((.02,-.14),(.14,-.52),(.10,-.98))]
    for i,q in enumerate(T):v,f=tube(np.array([[*q[0],-.02],[*q[1],-.10],[*q[2],-.03]]),[.10,.15,.19],6,.30,(0,0,1));L.append((v,f,RED2 if i==0 else RED3))
    return L
def makimono(w=9.4,h=3.9):                                               # the same paper, laid wide for a phone: rods on its two sides
    L=[ext([(-w/2,-h),(w/2,-h),(w/2,0),(-w/2,0)],0,.05,NAVY2,.01),ext([(-w/2+.5,-h+.2),(w/2-.5,-h+.2),(w/2-.5,-.2),(-w/2+.5,-.2)],-.04,.0,PAPER,.01)]
    for s in(-1,1):
        L.append(bx((s*(w/2-.44)-.03,-h+.1,-.05),(s*(w/2-.44)+.03,-.1,0),GOLDC,.01));v,f=tube(np.array([[s*w/2,.14,0],[s*w/2,-h-.14,0]]),[.21,.21],10,up=(0,0,1));L.append((v,f,WOOD2))
        for a,b in((.12,.38),(-h-.12,-h-.38)):v,f=tube(np.array([[s*w/2,a,0],[s*w/2,b,0]]),[.27,.24],10,up=(0,0,1));L.append((v,f,RED3))
    return L
W_,TIER=7.6,(1.9,4.8,7.7)
def shelf():                                                              # three boards between two posts, a lip on each, a cloth on the top one
    L=[]
    for s in(-1,1):
        for z in(-.62,.62):L.append(bx((s*W_/2-.17,0,z-.17),(s*W_/2+.17,10.6,z+.17),WOOD2,.05))
        L.append(bx((s*W_/2-.12,10.2,-.6),(s*W_/2+.12,10.5,.6),WOOD2,.03))
    for i,y in enumerate(TIER):
        L.append(bx((-W_/2-.3,y-.24,-1.0),(W_/2+.3,y,1.0),(196,144,96) if i%2 else (206,156,104),.05));L.append(bx((-W_/2-.34,y-.66,-1.12),(W_/2+.34,y-.10,-.94),(88,60,48),.05))
    L.append(bx((-W_/2-.7,10.5,-1.25),(W_/2+.7,10.74,1.1),WOOD2,.06))
    return L
if __name__=='__main__':
    scenes_=dojo();solid('r',rope((15,9.55,10.6),(-3,9.55,10.6),.09),.03,smooth=True)
    for i in range(4):
        L=ema(i<2);solid('e%d'%i,[(np.asarray(v,float)*1.0+np.array([10.4-i*3.9,9.12,10.6]),f,c) for v,f,c in L],.035)
    for i,(k,x) in enumerate(((True,11.6),(False,7.8-3.2))):solid('k%d'%i,[(np.asarray(v,float)+np.array([10.4-1.1 if i==0 else 6.5-3.9-1.1+3.9,7.05,10.35]),f,c) for v,f,c in knot3(k)],.03)
    solid('s',[(np.asarray(v,float)+np.array([-7.6,10.6,10.4]),f,c) for v,f,c in scroll()],.04)
    solid('g',[(np.asarray(v,float)+np.array([-7.6,3.2,10.3]),f,c) for v,f,c in sign()],.04)
    solid('d',dummy(0,4.5),.05);shoot('props_dojo.jpg',1440,900,(0,5.6,-17.5),(0,5.4,4),34)
