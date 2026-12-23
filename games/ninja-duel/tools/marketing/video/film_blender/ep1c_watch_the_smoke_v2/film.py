"""the film: shots with their own speed and lens, in film time"""
from fight import *
def rt(a,t):return a.root(min(END,max(0,t)))[0]
io=lambda t,a,b:EZ['io'](cl((t-a)/(b-a)));lp=lambda a,b,w:a+(b-a)*w
def sm(f,t,r=.14,n=9):return sum(f(t+r*(i/(n-1)*2-1)) for i in range(n))/n
CLX=lambda t:lp(.35,-.7,io(t,20.68,21.0))-2.0*io(t,20.98,21.33)                       # the duel: the frame goes with the two of them
SH=[('wave',[(.02,.52,.50),(.52,1.20,1.)],lambda t:((lp(-13.4,-12.6,io(t,0,1.2)),1.5,1.6),(0,lp(8.0,5.4,io(t,.5,1.25)),-.1),64,-3)),
('brawl',[(2.0,4.12,.92)],lambda t:((sm(lambda q:lp(-.6,-1.2,io(q,2.9,3.1))+lp(0,.9,io(q,3.3,3.9)),t),2.6,19.5),(sm(lambda q:lp(-.6,-1.2,io(q,2.9,3.1))+lp(0,.9,io(q,3.3,3.9)),t),lp(4.0,5.0,io(t,3.2,3.6))-lp(0,.8,io(t,3.7,3.95)),0),46,2)),
('blade',[(5.0,5.93,1.),(5.93,6.05,.38)],lambda t:((lp(-12.6,-10.6,io(t,5.0,6.4)),1.8,lp(2.4,1.2,io(t,5.0,6.4))),(0,4.7,0),50,-4)),
('stab',[(6.04,STAB-.02,1.),(STAB-.02,STAB+.10,.30),(STAB+.10,STAB+.34,1.)],lambda t:((lp(1.5,1.9,io(t,6.0,6.4)),2.3,lp(-16.5,-15.0,io(t,6.0,6.4))),(lp(1.5,1.9,io(t,6.0,6.4)),3.5,0),42,-2)),
('alone',[(8.1,9.60,1.)],lambda t:((lp(-13.4,-10.4,io(t,8.0,9.6)),2.6,.8),(0,4.5,0),42,0)),
('papers',[(9.62,11.05,1.)],lambda t:((lp(-4.6,-7.4,io(t,9.6,11.0)),lp(12.2,17.0,io(t,9.6,10.7)),lp(1.6,3.2,io(t,9.6,11.))),(lp(-.2,.6,io(t,9.6,10.7)),.8,-.1),50,-6)),
('sign',[(12.04,12.98,1.)],lambda t:((ROOF[0]-lp(10.0,7.4,io(t,12.0,12.7)),ROOF[1]+3.0,ROOF[2]+1.9),(ROOF[0],ROOF[1]+lp(3.9,4.3,io(t,12.0,12.7)),ROOF[2]),42,2)),
('boom',[(BOOM,BOOM+.14,.45),(BOOM+.14,H0+2.10,1.)],lambda t:((lp(-14.8,-16.4,io(t,H0+1.1,H0+2.4)),1.5,1.1),(0,lp(7.4,5.4,io(t,H0+.2,H0+.7)),0),54,-2)),
('back',[(17.05,18.05,1.)],lambda t:((lp(-7.6,-8.6,io(t,17.,18.3)),1.9,.9),(2,4.5,0),44,3)),
('rush',[(19.12,LOCK-.05,1.)],lambda t:((0,1.7,lp(27,20,io(t,19.1,19.5))),(0,lp(4.4,4.9,io(t,19.1,19.5)),0),46,-3)),
('lock',[(LOCK-.05,LOCK+.03,.30),(LOCK+.03,BRK-.02,1.),(BRK-.02,BRK+.04,.5)],lambda t:((lp(-1.1,.5,io(t,LOCK-.1,BRK)),4.5,lp(13.2,11.6,io(t,LOCK,BRK))),(push(t)*.6+.05,4.75,.2),40,lp(-6,3,io(t,LOCK-.1,BRK)))),
('clang',[(BRK+.04,CA-.02,1.),(CA-.02,CA+.05,.35),(CA+.05,CB-.02,1.),(CB-.02,CB+.05,.35),(CB+.05,THR-.03,1.),(THR-.03,THR+.03,.22),(THR+.03,POOF,.34),(POOF,POOF+.10,.8)],lambda t:((CLX(t),2.9,lp(20.5,16.6,io(t,CB,THR))),(CLX(t),4.1,0),46,3)),
('log',[(POOF+.10,22.46,1.)],lambda t:((lp(-9.6,-8.8,io(t,21.5,22.5)),2.6,lp(11.0,9.6,io(t,21.5,22.5))),(-3.5,3.4,0),46,-3)),
('slide',[(A1-.04,A1+.74,1.)],lambda t:((lp(3.2,4.4,io(t,A1,A1+.7)),1.25,1.3),(lp(11.5,MX,io(t,A1,A1+.6)),lp(5.2,3.1,io(t,A1-.05,A1+.3)),0),44,5)),
('chakra',[(A2+.06,A2+1.12,1.)],lambda t:((MX-lp(11.6,8.2,io(t,A2,A2+1.2)),1.15,lp(-1.6,-.6,io(t,A2,A2+1.2))),(MX,lp(4.4,4.1,io(t,A2,A2+1.2)),0),50,-3)),
('seals',[(A3+.04,A3+.76,1.)],lambda t:((MX-lp(6.3,5.3,io(t,A3,A3+.8)),4.0,.5),(MX,4.55,0),42,lp(-3,3,io(t,A3,A3+.8)))),
('breath',[(A4,FIRE0-.02,1.),(FIRE0-.02,FIRE0+.05,.45),(FIRE0+.05,OFF+.50,1.)],lambda t:((lp(MX-2.6,MX+2.6,io(t,FIRE0+.1,OFF+.35)),2.2,lp(19.0,24.0,io(t,FIRE0,OFF+.3))),(lp(MX-2.6,MX+2.6,io(t,FIRE0+.1,OFF+.35)),lp(4.4,5.0,io(t,FIRE0,OFF+.3)),0),46,4)),
('cut',[(A5-.10,CUT-.03,1.),(CUT-.03,CUT+.07,.25),(CUT+.07,CUT+.62,.9)],lambda t:((lp(15.2,13.2,io(t,A5,CUT+.6)),1.9,lp(1.0,-.4,io(t,A5,CUT+.6))),(-1,lp(5.0,4.5,io(t,A5,CUT)),0),46,-3)),
('slip',[(A6+.12,SL-.06,1.),(SL-.06,SL+.10,.26),(SL+.10,HIT-.02,.8)],lambda t:((sm(lambda q:lp(HX-1.5,HX+1.4,io(q,A6+.1,SL-.05)),t),2.4,lp(19.5,15.0,io(t,A6+.2,SL))),(sm(lambda q:lp(HX-1.5,HX+1.4,io(q,A6+.1,SL-.05)),t),3.9,0),44,-3)),
('hit',[(HIT-.02,HIT+.07,.16),(HIT+.07,HIT+1.12,1.)],lambda t:((sm(lambda q:min(HX+1.0,rt(foe,q)[0]+.7)-lp(0,1.5,io(q,HIT+.5,HIT+1.0)),t),1.7,lp(14.6,21.5,io(t,HIT+.08,HIT+.6))),(sm(lambda q:min(HX+1.0,rt(foe,q)[0]+.7)-lp(0,1.7,io(q,HIT+.5,HIT+1.0)),t),4.0,0),46,5)),
('end',[(M0,M0+3.5,1.)],lambda t:((lp(-12.0,-19.4,io(t,M0+1.25,M0+1.85)),lp(1.9,2.3,io(t,M0+1.3,M0+1.9)),lp(1.5,1.2,io(t,M0,M0+2.))),(0,lp(4.6,5.9,io(t,M0+1.25,M0+1.85)),lp(.5,0,io(t,M0+1.3,M0+1.9))),lp(46,50,io(t,M0+1.3,M0+1.9)),0))]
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
def show(t,nm):return nm in('sign','boom','rush','lock','slide','chakra','seals','breath','slip','hit','end') or nm=='clang' and t<POOF,nm in('wave','brawl','blade','stab','alone','papers','back','rush','lock','clang','log','cut','slip','hit','end')
def dots(V,im,p,r,col):
    q,z=V.pr(np.array(p,float))
    if z[0]>.2:cv2.circle(im,(int(q[0][0]),int(q[0][1])),max(1,int(r*V.k/z[0])),col,-1,cv2.LINE_AA)
def view(t,nm,cam,w=270,h=480):
    c=cam(t);im=np.zeros((h,w,3),np.uint8);V=View(camera(*c),w,h);ground(V,im);sm_,sf=show(t,nm)
    for T,p,s,_ in BURST:
        if T<=t<T+.6:dots(V,im,p,s*(.6+min(1,(t-T)*6)),(236,240,244))
    if nm=='papers':
        for x,y,z,a,l in TAGS:R=yawR(a);V.poly(np.array([np.array([x,y,z])+R@np.array([sx*.4,0,sz*.78]) for sx,sz in((-1,-1),(1,-1),(1,1),(-1,1))]),None,(60,150,255) if t>l else (190,226,240),20)
    if nm=='sign':V.box(np.eye(3),np.array([ROOF[0]+4,ROOF[1]-.5,ROOF[2]]),np.array([14,1,18.]),(70,80,110),30)
    if sm_:a=me.parts(t);(shadow(V,im,a) if nm!='sign' else 0);body(V,a,'me')
    if sf:
        b=foe.parts(t);shadow(V,im,b);body(V,b,'foe',False);R,c_=blade(t)
        for k in range(9):V.box(R,c_+R@np.array([0,.25+.5*k,0]),np.array([.16,.5,.08]),(230,232,236))
    if nm=='end' and t>=WAITT:
        for _,x,z,fa in WAIT:body(V,fk(yawR(fa),np.array([x,3.,z]),*pose({})),'foe',False)
    for c_ in CL_:
        if c_.on(t):b=c_.parts(t);shadow(V,im,b);body(V,b,'cl',False)
    q=paper(t)
    if q and nm in('alone','papers'):V.box(q[0],q[1],np.array([.8,1.56,.03]),(190,226,240),-.2)
    q=knife(t)
    if q and nm in('rush','lock','clang'):V.box(q[0],q[1],np.array([.26,.16,2.3]),(60,60,60))
    q=log(t)
    if q and nm in('clang','log'):V.box(q[0],q[1],np.array([1.5,3.8,1.5]),(60,100,150))
    V.draw(im);q=fireball(t)
    if q:
        for sg in((0,) if q[2]<.05 else (-1,1)):dots(V,im,q[0]+np.array([0,0,sg*q[2]]),q[1]*(1 if q[2]<.05 else .62),(40,120,250))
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
