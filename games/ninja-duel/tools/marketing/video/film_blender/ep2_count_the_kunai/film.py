"""the film: shots with their own speed and lens, in film time"""
from fight import *
def rt(a,t):return a.root(min(END,max(0,t)))[0]
io=lambda t,a,b:EZ['io'](cl((t-a)/(b-a)));lp=lambda a,b,w:a+(b-a)*w
def sm(f,t,r=.14,n=9):return sum(f(t+r*(i/(n-1)*2-1)) for i in range(n))/n
SH=[
('volley',[(.02,.40,.75),(.40,1.10,1.)],lambda t:((-3.2,1.5,.7),(-22,9.0-lp(0,1.2,io(t,.6,1.1)),-.3),62,-3)),
('wall',[(B0+.05,PASS-.10,1.),(PASS-.10,PASS+.08,.38),(PASS+.08,B0+1.90,1.)],lambda t:((lp(-14.6,-12.4,io(t,B0,B0+1.8)),1.9,lp(-.6,-1.4,io(t,B0,B0+1.8))),(0,4.35,.55),46,2)),
('brawl',[(C0-.02,C0+2.35,.95)],lambda t:((lp(-.5,.5,io(t,C0+.5,C0+.9)),2.5,19.6),(lp(-.5,.5,io(t,C0+.5,C0+.9)),lp(4.2,5.0,io(t,C0+1.1,C0+1.5)),0),46,2)),
('palm',[(D0,D0+.86,1.)],lambda t:((lp(-10.6,-9.4,io(t,D0,D0+.8)),2.7,1.4),(0,4.5,0),46,-4)),
('dodge',[(E0+.02,E0+.62,1.),(E0+.62,E0+.84,.6),(E0+.84,E0+1.42,1.)],lambda t:((runx(t)+lp(10.5,8.6,io(t,E0,E0+1.3)),1.9,.9),(runx(t),lp(4.0,5.2,io(t,E0+.9,E0+1.2))-lp(0,.8,io(t,E0+.55,E0+.7)*(1-io(t,E0+.85,E0+1.))),0),48,3)),
('melee',[(F0-.04,J1-.02,1.),(J1-.02,J1+.05,.35),(J1+.05,J2-.02,1.),(J2-.02,J2+.05,.35),(J2+.05,J3-.03,1.),(J3-.03,J3+.09,.25),(J3+.09,J4-.10,1.)],lambda t:((lp(-2.7,-2.2,io(t,J2+.1,J3)),3.7,lp(18.2,17.0,io(t,F0,J3))),(lp(-2.7,-2.2,io(t,J2+.1,J3)),4.2,0),43,-2)),
('catch',[(J4-.10,J4-.01,1.),(J4-.01,J4+.06,.3),(J4+.06,REL-.02,1.)],lambda t:((lp(-3.2,-2.0,io(t,J4,REL)),4.3,lp(12.4,10.8,io(t,J4,REL))),(-1.62,4.6,0),40,lp(-5,4,io(t,J4,REL)))),
('toss',[(REL-.02,HG-.01,1.),(HG-.01,HG+.07,.25),(HG+.07,HG+.52,1.)],lambda t:((sm(lambda q:lp(-2.4,rt(me,q)[0]+4,io(q,HG+.06,HG+.4)),t),2.3,lp(17.0,23.0,io(t,HG,HG+.4))),(sm(lambda q:lp(-2.4,rt(me,q)[0]+4,io(q,HG+.06,HG+.4)),t),4.4,0),46,4)),
('land',[(G0-.06,G0+1.0,1.)],lambda t:((lp(-7.6,-13.2,io(t,G0,G0+.8)),1.25,1.3),(lp(-15.5,LX,io(t,G0-.05,G0+.6)),lp(5.4,3.3,io(t,G0-.02,G0+.34)),0),46,-5)),
('giant',[(H0-.05,H0+1.25,1.)],lambda t:((lp(-12.6,-15.4,io(t,H0,H0+1.2)),1.0,2.4),(3,lp(6.5,12.8,io(t,H0+.1,H0+.9)),.3),66,-3)),
('slam',[(I0,SLAM-.02,1.),(SLAM-.02,SLAM+.10,.4),(SLAM+.10,ONA+.05,1.)],lambda t:((-13.5,2.6,lp(36,33,io(t,I0,ONA))),(lp(-12.5,-13.4,io(t,I0,ONA)),lp(12.5,9.0,io(t,I0,SLAM)),0),58,3)),
('run',[(J0-.02,J0+RUN-.03,1.)],lambda t:(lambda p:((p[0]+lp(11.5,9.6,io(t,J0,J0+1)),p[1]+lp(3.4,3.0,io(t,J0,J0+1)),4.4),(p[0]-.2,p[1]+lp(2.0,2.4,io(t,J0,J0+1)),0),52,-4))(sm(lambda q:onarm(U1+(U0_-U1)*((q-J0+.3)/(RUN+.3)),99.)[0],t))),
('leap',[(K0,CLAP-.03,1.),(CLAP-.03,CLAP+.09,.35),(CLAP+.09,CLAP+.50,1.)],lambda t:((lp(9.6,8.4,io(t,K0,CLAP)),7.4,lp(1.6,1.2,io(t,K0,CLAP))),(lp(-4.5,-1.6,io(t,K0,CLAP)),lp(11.2,9.4,io(t,K0,CLAP)),0),60,-4)),
('far',[(M0,M0+.92,1.)],lambda t:((MX+lp(13.5,8.4,io(t,M0-.1,M0+.6)),1.4,-.9),(MX,lp(4.4,4.3,io(t,M0,M0+.8)),0),46,3)),
('breath',[(N0,FIRE0-.02,1.),(FIRE0-.02,FIRE0+.05,.45),(FIRE0+.05,OFF+.42,1.)],lambda t:((lp(MX+2.6,MX-1.2,io(t,FIRE0+.1,OFF+.35)),2.2,lp(19.0,25.0,io(t,FIRE0,OFF+.3))),(lp(MX+2.6,MX-1.2,io(t,FIRE0+.1,OFF+.35)),lp(4.4,5.0,io(t,FIRE0,OFF+.3)),0),46,-4)),
('crash',[(O0-.08,CRASH-.02,1.),(CRASH-.02,CRASH+.08,.45),(CRASH+.08,CRASH+.50,1.)],lambda t:((-5.2,2.7,lp(26.5,24.5,io(t,O0,CRASH+.4))),(-5.2,6.2,0),52,-3)),
('hold',[(CHARGED,CHARGED+1.12,1.)],lambda t:((lp(-6.9,-6.5,io(t,CHARGED,CHARGED+1.)),3.9,-.05),(0,5.05,lp(.62,.74,io(t,CHARGED,CHARGED+1.))),46,-2)),
('tenth',[(P0,P0+1.0,1.)],lambda t:((lp(13.4,12.7,io(t,P0,P0+.9)),6.0,lp(9.0,8.4,io(t,P0,P0+.9))),(4.6,lp(5.75,5.65,io(t,P0,P0+.9)),1.55),48,3)),
('boom',[(BOOM-.02,BRKW-.03,.7),(BRKW-.03,BRKW+.09,.35),(BRKW+.09,BOOM+.86,1.)],lambda t:((lp(2.4,-6.6,io(t,BOOM+.02,BOOM+.5)),2.3,lp(27,29,io(t,BOOM,BOOM+.8))),(lp(2.4,-6.6,io(t,BOOM+.02,BOOM+.5)),6.6,0),54,3)),
('kick',[(R0-.02,R1-.05,1.),(R1-.05,R1+.09,.2),(R1+.09,R1+.42,1.)],lambda t:((lp(KX-2.2,KX,io(t,R0,R1)),2.2,lp(18.5,15.5,io(t,R0,R1))),(lp(KX-2.2,KX,io(t,R0,R1)),lp(4.2,6.6,io(t,R1+.03,R1+.35)),0),46,-4)),
('sky',[(S0_,S1-.05,1.),(S1-.05,S1+.06,.2),(S1+.06,S1+.32,1.)],lambda t:((lp(9.6,8.4,io(t,S0_,S1)),SY-1.6,lp(12.0,10.4,io(t,S0_,S1))),(-.7,SY+lp(1.6,2.7,io(t,S0_,S0_+.4))-lp(0,2.4,io(t,S1+.05,S1+.3)),0),52,-5)),
('crater',[(T0,DOWN-.02,1.),(DOWN-.02,DOWN+.08,.35),(DOWN+.08,T0+1.30,1.)],lambda t:((lp(-1.0,-3.2,io(t,DOWN+.1,T0+.6)),lp(6.4,5.0,io(t,DOWN,T0+1.)),lp(21.5,24.0,io(t,DOWN,T0+1.2))),(lp(-1.0,-3.2,io(t,DOWN+.1,T0+.6)),3.6,0),46,-3)),
('end',[(U0,U0+3.7,1.)],lambda t:((lp(-14.4,-18.6,io(t,U0+1.55,U0+2.15)),lp(1.9,2.3,io(t,U0+1.5,U0+2.1)),lp(1.5,1.2,io(t,U0,U0+2.))),(0,lp(4.6,5.7,io(t,U0+1.55,U0+2.15)),lp(.5,.9,io(t,U0+1.5,U0+2.1))),lp(46,50,io(t,U0+1.5,U0+2.1)),0))]
MAP=[];_f=0.
for nm,ps,cam in SH:
    for a,b,s in ps:MAP.append((_f,_f+(b-a)/s,a,s,nm,cam));_f+=(b-a)/s
LEN=_f
def when(f):
    for a,b,t,s,nm,cam in MAP:
        if f<b:return t+(f-a)*s,nm,cam
    return END-.06,MAP[-1][4],MAP[-1][5]
def out(t,nm=None):return [a+(t-t0)/s for a,b,t0,s,n,_ in MAP if t0<=t<t0+(b-a)*s+1e-9 and (nm is None or n==nm)]
def ft(t):                                                               # action -> film: the instant and the speed there (or None)
    for a,b,t0,s,n,_ in MAP:
        if t0<=t<t0+(b-a)*s:return a+(t-t0)/s,s
COL['cl']={k:tuple(int(x*.8) for x in v) for k,v in COL['me'].items()}
SHOWME={'dodge','melee','catch','toss','land','slam','run','far','breath','kick','sky','crater','end'};SHOWFOE={'wall','brawl','palm','melee','catch','toss','giant','slam','leap','crash','hold','tenth','boom','kick','sky','crater','end'}
def show(t,nm):return nm in SHOWME,nm in SHOWFOE
SZ={'X_Seg0':(2,1,2),'X_Seg1':(2,1,2),'X_HandO':(2.6,3.2,.9),'X_HandF':(1.9,1.9,1.9),'X_Plate':(2,2,.3),'X_Wall':(7.4,3.5,.9),'X_Spike':(1,1,1),'X_Star':(1.9,1.9,.2),'X_Kunai':(.2,.12,1.15),'X_Post':(1.,8.4,1.),'PAPER':(1,2,.03),'X_Slab0':(1.6,2,.5),'X_Slab1':(1.6,2,.5),'X_Slab2':(1.6,2,.5)}
OFFC={'X_HandO':(0,1.4,0),'X_HandF':(0,.7,0),'X_Wall':(0,1.7,0),'X_Spike':(0,.5,0),'X_Post':(0,4.2,0)}
PCOL={'X_Kunai':(60,60,60),'PAPER':(190,226,240),'X_Post':(60,96,140),'X_Slab0':(150,150,160),'X_Slab1':(140,140,150),'X_Slab2':(160,160,170)}
def dots(V,im,p,r,col):
    q,z=V.pr(np.array(p,float))
    if z[0]>.2:cv2.circle(im,(int(q[0][0]),int(q[0][1])),max(1,int(r*V.k/z[0])),col,-1,cv2.LINE_AA)
def view(t,nm,cam,w=270,h=480):
    c=cam(t);im=np.zeros((h,w,3),np.uint8);V=View(camera(*c),w,h);ground(V,im);sm_,sf=show(t,nm)
    for T,p,s in BURST:
        if T<=t<T+.6:dots(V,im,p,s*(.6+min(1,(t-T)*6)),(236,240,244))
    for T,p,v,s,n in CHUNKS:
        if T<=t<T+.7:
            r=random.Random(int(T*100))
            for _ in range(n):e=t-T;d=np.array(p)+np.array([v[0]*r.uniform(.3,1.3)+r.uniform(-3,3),abs(v[1])*r.uniform(.2,1.3),v[2]*r.uniform(-1,1)])*e+np.array([r.uniform(-1,1)*s,r.uniform(-1,1)*s-14*e*e,r.uniform(-1,1)*s]);dots(V,im,d,.3*s**.5,(110,170,214))
    if sm_:a=me.parts(t);shadow(V,im,a);body(V,a,'me')
    if sf:b=foe.parts(t);shadow(V,im,b);body(V,b,'foe',False)
    if nm=='end' and t>=WAITT:
        for _,x,z,fa in WAIT:body(V,fk(yawR(fa),np.array([x,3.,z]),*pose({})),'foe',False)
    for c_ in CL_:
        if c_.on(t):b=c_.parts(t);shadow(V,im,b);body(V,b,'cl',False)
    for m,fn,a,b in PROPS:
        if a<=t<=b:
            q=fn(t)
            if q:s=np.array(q[2],float);V.box(q[0],q[1]+q[0]@(np.array(OFFC.get(m,(0,0,0)))*s),np.array(SZ[m])*s,PCOL.get(m,(120,178,222)))
    V.draw(im);q=fireball(t)
    if q and nm in('breath','crash'):
        for a in((0,) if q[2]<.05 else np.linspace(0,6.28,9)[:-1]):dots(V,im,q[0]+np.array([0,math.sin(a)*q[2]*.8,math.cos(a)*q[2]])*(1 if q[2]>.05 else 1),q[1]*(1 if q[2]<.05 else .6),(40,120,250))
    if nm=='boom' and t>BOOM:dots(V,im,(9.5,4,4.3),8*min(1,(t-BOOM)*8),(30,90,240))
    return im
if __name__=='__main__':
    import sys
    m=sys.argv[1]
    if m=='sheet':
        f0,f1,n,k=float(sys.argv[3]),float(sys.argv[4]),int(sys.argv[5]),int(sys.argv[6]);ims=[]
        for f in np.linspace(f0,f1,n):t,nm,cam=when(f);im=view(t,nm,cam);cv2.putText(im,f'{f:.2f} {nm} {t:.2f}',(6,16),0,.45,(0,0,200),1,cv2.LINE_AA);ims.append(im)
        ims+=[np.zeros_like(ims[0])]*(-len(ims)%k);cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[i:i+k]) for i in range(0,len(ims),k)]))
    elif m=='film':
        o=cv2.VideoWriter('_p.mp4',cv2.VideoWriter_fourcc(*'mp4v'),30,(540,960))
        for i in range(int(LEN*30)):t,nm,cam=when(i/30);o.write(view(t,nm,cam,540,960))
        o.release();import subprocess;subprocess.run(['ffmpeg','-v','error','-y','-i','_p.mp4','-c:v','libx264','-crf','20','-pix_fmt','yuv420p',sys.argv[2]])
    print('film',round(LEN,2),[(n,round(out(p[0][0]+1e-6,n)[0],2)) for n,p,_ in SH])
