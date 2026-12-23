"""the film: shots with their own speed and lens, in film time"""
from fight import *
def rt(a,t):return a.root(min(END,max(0,t)))[0]
def mid(t,w=.5):return rt(me,t)*(1-w)+rt(foe,t)*w
def sm(f,t,r=.16,n=9):return sum(f(t+r*(i/(n-1)*2-1)) for i in range(n))/n   # a hand that follows, not a machine
def side(dist_,h=2.9,at=2.7,yaw=0,fov=42,w=.5,dx=0,roll=0,r=.16):
    def f(t):
        dist=dist_(t) if callable(dist_) else dist_;c=sm(lambda q:mid(q,w),t,r);a=math.radians(yaw);return (c[0]+dx+dist*math.sin(a),h,c[2]*.5+dist*math.cos(a)),(c[0]+dx,at,c[2]*.5),fov,roll
    return f
# name, pieces of the action (from, to, speed), lens(t)
hd=lambda a,t:a.parts(min(END,max(0,t)))[2][1]
SC=lambda t:scroll(t)[2]
SH=[('hook',[(CATCHT-.075,CATCHT+.10,.185)],lambda t:((X0+lp(-1.1,-.1,io(t,CATCHT-.1,CATCHT+.1)),8.3,16.2),(X0-.55,9.0,0),43,-3)),
('read',[(.14,1.40,1.)],lambda t:((.15,lp(5.0,5.35,io(t,.5,.98)),lp(8.6,10.6,io(t,.3,.95))),(.0,lp(5.0,5.65,io(t,.5,.98)),0),44,0)),
('mine',[(1.66,2.88,1.)],lambda t:((lp(4.6,4.2,io(t,1.6,2.5)),3.2,20.5),(3.7,4.1,0),44,0)),
('trip',[(2.88,3.56,1.)],lambda t:((lp(5.0,7.6,io(t,2.95,3.5)),2.7,20),(lp(4.4,7.9,io(t,2.95,3.5)),3.5,0),43,0)),
('grab',[(4.02,5.28,1.)],lambda t:((lp(9.4,6.1,io(t,4.1,5.1))+1.0,2.6,20),(lp(9.4,6.3,io(t,4.1,5.1)),3.9,0),44,0)),
('palm',[(5.40,6.26,1.)],lambda t:((5.9,4.0,lp(15.2,14.2,io(t,5.4,6.2))),(5.95,4.4,0),44,0)),
('boot',[(6.30,7.06,1.)],lambda t:((lp(3.4,-.9,io(t,6.62,7.02)),2.8,24.5),(lp(3.6,-1.2,io(t,6.62,7.02)),3.9,0),50,0)),
('throw',[(7.22,7.90,1.)],lambda t:((-4.6,4.5,12.2),(.35,5.6,0),44,0)),
('kunai',[(7.90,8.06,1.),(8.06,8.13,.28),(8.13,8.40,1.)],lambda t:((-7.8,5.0,7.6),(-12.35,5.35,0),42,0)),
('stair',[(8.44,9.12,1.)],lambda t:((lp(-8.9,-7.0,io(t,8.7,9.1)),lp(3.0,4.6,io(t,8.6,9.05)),24.5),(lp(-9.3,-6.6,io(t,8.7,9.1)),lp(6.4,8.0,io(t,8.6,9.05)),0),47,0)),
('meet',[(9.12,CATCHT-.02,1.),(CATCHT-.02,CATCHT+.06,.4),(CATCHT+.06,GO_,1.)],lambda t:((X0,lp(6.4,3.0,io(t,CATCHT+.05,LAND)),18.5),(X0-.1,lp(8.9,3.7,io(t,CATCHT+.05,LAND)),0),45,0)),
('win',[(GO_,GO_+.92,1.)],lambda t:((X0+lp(.8,1.6,io(t,GO_,GO_+.5)),2.9,19.5),(X0+lp(.7,1.5,io(t,GO_,GO_+.5)),3.9,0),45,0)),
('gg',[(PAT-.28,AW+.04,1.)],lambda t:((X0+3.2,4.8,lp(12.8,12.0,io(t,PAT,AW))),(X0+3.25,4.85,0),42,0)),
('away',[(AW+.12,AW+1.16,1.)],lambda t:((X0+1.5,5.0,14.4),(X0+1.75,4.5,0),44,0)),
('p1',[(RIP-.01,RIP+.10,.36)],lambda t:((-8.9,5.8,9.6),(-12.35,5.45,.3),34,0)),
('p2',[(PAT-.02,PAT+.04,.2)],lambda t:((X0+12.4,5.3,-6.6),(X0+3.5,4.6,-.7),29,0)),
('turn',[(AW+1.44,BOOM+.02,1.)],lambda t:((X0+1.5,5.0,14.4),(X0+1.75,4.5,0),44,0)),
('boom',[(BOOM+.02,CATCH2-.38,1.)],lambda t:((X0+1.3,4.8,14.6),(X0+1.5,lp(4.6,5.6,io(t,BOOM,BOOM+.4)),0),46,0)),
('catch',[(CATCH2-.38,END1-.32,1.)],lambda t:((X0+1.0,4.9,lp(15.8,15.0,io(t,CATCH2,END1))),(X0+1.1,4.7,0),49,0)),
('seals',[(M0,END,1.)],lambda t:((lp(-.9,.0,io(t,M0+1.3,M0+1.75)),4.9,lp(11.6,11.0,io(t,M0,M0+1.2))+3.6*io(t,M0+1.32,M0+1.75)-1.6*io(t,M0+1.7,END+.3)),(lp(-1.15,-.05,io(t,M0+1.3,M0+1.75)),4.5,3.0),42,0))]
MAP=[];_f=0.
for nm,ps,cam in SH:
    for a,b,s in ps:MAP.append((_f,_f+(b-a)/s,a,s,nm,cam));_f+=(b-a)/s
LEN=_f
def when(f):
    for a,b,t,s,nm,cam in MAP:
        if f<b:return t+(f-a)*s,nm,cam
    return END-.06,MAP[-1][4],MAP[-1][5]
def out(t,nm=None):                                                    # action time -> film time
    return [a+(t-t0)/s for a,b,t0,s,n,_ in MAP if t0<=t<t0+(b-a)*s+1e-9 and (nm is None or n==nm)]
def cyl(V,R,c,r,l,col,n=10,ends=None,bias=0):                         # a rod along its own X
    a=np.linspace(0,2*math.pi,n+1);A_=[c+R@np.array([-l/2,r*math.cos(q),r*math.sin(q)]) for q in a];B_=[c+R@np.array([l/2,r*math.cos(q),r*math.sin(q)]) for q in a]
    for i in range(n):m=R@np.array([0,math.cos((a[i]+a[i+1])/2),math.sin((a[i]+a[i+1])/2)]);V.poly(np.array([A_[i],A_[i+1],B_[i+1],B_[i]]),m,col,bias)
    V.poly(np.array(A_[:-1]),R@np.array([-1.,0,0]),ends or col,bias);V.poly(np.array(B_[:-1]),R@np.array([1.,0,0]),ends or col,bias)
def drawset(V):
    for y in np.arange(0,20,2.):
        a=np.linspace(-1.9,1.2,7);r=3.2
        for p,q in zip(a,a[1:]):V.poly(np.array([[-16.8+r*math.cos(p),y,-1-r*math.sin(p)],[-16.8+r*math.cos(q),y,-1-r*math.sin(q)],[-16.8+r*math.cos(q),y+2,-1-r*math.sin(q)],[-16.8+r*math.cos(p),y+2,-1-r*math.sin(p)]]),None,(62,88,112) if int(y)%4 else (56,80,104),.5)
    for x in range(-14,5,2):cyl(V,np.eye(3),np.array([x+1.,BR[1],BR[2]]),.5,2.,(62,88,112))
def drawprops(V,t):
    k,R,c=scroll(t)
    if k=='roll':cyl(V,R,c,.24,1.5,(190,226,240));cyl(V,R,c,.27,.34,(50,50,200),bias=-.02);cyl(V,R,c,.12,1.9,(60,150,210),bias=.02)
    else:
        for y0,y1,co in((-1.25,1.25,(190,226,240)),):V.poly(np.array([c+R@np.array([x,y,0]) for x,y in((-.95,y0),(.95,y0),(.95,y1),(-.95,y1))]),None,co)
        for y in(1.25,-1.25):cyl(V,R,c+R@np.array([0,y,0]),.13,2.2,(50,50,200))
        if k=='open':
            for y,w,h in((.75,.7,.14),(0,.42,.42),(-.75,.6,.12)):V.poly(np.array([c+R@np.array([x*w,y+s*h,.02]) for x,s in((-1,-1),(1,-1),(1,1),(-1,1))]),None,(50,50,90),-.1)
        else:
            for x in(-.72,0,.72):V.poly(np.array([c+R@np.array([.30*math.cos(a),x+.30*math.sin(a),.02]) for a in np.linspace(0,6.28,12)]),None,(60,60,190),-.1)
    q=kunai(t)
    if q:V.box(q[0],q[1],np.array([.16,.10,1.3]),(90,90,90))
    q=tag_at(t)
    if q:R,c=q;V.box(R,c+R@np.array([0,-.62,0]),np.array([.6,1.24,.03]),(120,220,250),-.12);V.box(R,c+R@np.array([0,-.62,0]),np.array([.16,.8,.05]),(40,40,210),-.16)
def view(t,cam,w=270,h=480):
    c=cam(t);im=np.zeros((h,w,3),np.uint8);V=View(camera(*c),w,h);ground(V,im);a,b=me.parts(t),foe.parts(t);shadow(V,im,a);shadow(V,im,b);drawset(V);body(V,a,'me');body(V,b,'foe',False);[body(V,fk(yawR(fa),np.array([x,3.,z]),*pose({})),'foe',False) for _,x,z,fa in WAIT if t>=M0];drawprops(V,t);V.draw(im);return im
if __name__=='__main__':
    import sys
    m=sys.argv[1]
    if m=='gap':
        for t,a,p,n in BLOWS:
            o=foe if a is me else me;best=min((near(a.parts(q),PN[p],o.parts(q))+(q,)) for q in np.arange(t-.10,t+.13,1/60));A=a.parts(t);tip=A[PN[p]][1];h=o.parts(t)[2][1]
            hd=min(gap(a.parts(q),PN[p],o.parts(q),2) for q in np.arange(t-.10,t+.13,1/60))
            print(f'{t:.2f} {n:16s} gap {best[0]:+.2f} to {best[1]:10s} at {best[2]:.2f} | head {hd:+.2f} | tip {tip.round(1)} head {h.round(1)}')
        bad={}
        for t in np.arange(0,END,1/30):
            A,Bp=me.parts(t),foe.parts(t)
            if np.linalg.norm(A[0][1]-Bp[0][1])<5.6:
                g=min(near(A,i,Bp)+(B[i][4],) for i in(0,1,2,5,6,7,8,11,12,13,14))
                if g[0]<-.06:print(f'   inside {t:.2f} {g[0]:+.2f} {g[2]} in {g[1]}')
    elif m=='sheet':
        f0,f1,n,k=float(sys.argv[3]),float(sys.argv[4]),int(sys.argv[5]),int(sys.argv[6]);ims=[]
        for f in np.linspace(f0,f1,n):t,nm,cam=when(f);im=view(t,cam);cv2.putText(im,f'{f:.2f} {nm} {t:.2f}',(6,16),0,.45,(0,0,200),1,cv2.LINE_AA);ims.append(im)
        ims+=[np.zeros_like(ims[0])]*(-len(ims)%k);cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[i:i+k]) for i in range(0,len(ims),k)]))
    elif m=='film':
        o=cv2.VideoWriter('_p.mp4',cv2.VideoWriter_fourcc(*'mp4v'),30,(540,960))
        for i in range(int(LEN*30)):t,nm,cam=when(i/30);o.write(view(t,cam,540,960))
        o.release();import subprocess;subprocess.run(['ffmpeg','-v','error','-y','-i','_p.mp4','-c:v','libx264','-crf','20','-pix_fmt','yuv420p',sys.argv[2]])
    print('film',round(LEN,2),[(n,round(out(p[0][0],n)[0],2)) for n,p,_ in SH])
