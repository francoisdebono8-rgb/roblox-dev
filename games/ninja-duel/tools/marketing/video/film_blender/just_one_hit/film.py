"""the film: shots with their own speed and lens, in film time"""
from fight import *
def lp(a,b,x):return a+(b-a)*x
def io(t,a,b):x=cl((t-a)/(b-a));return x*x*(3-2*x)
def rt(a,t):return a.root(min(END,max(0,t)))[0]
def mid(t,w=.5):return rt(me,t)*(1-w)+rt(foe,t)*w
def sm(f,t,r=.16,n=9):return sum(f(t+r*(i/(n-1)*2-1)) for i in range(n))/n   # a hand that follows, not a machine
def side(dist_,h=2.9,at=2.7,yaw=0,fov=42,w=.5,dx=0,roll=0,r=.16):
    def f(t):
        dist=dist_(t) if callable(dist_) else dist_;c=sm(lambda q:mid(q,w),t,r);a=math.radians(yaw);return (c[0]+dx+dist*math.sin(a),h,c[2]*.5+dist*math.cos(a)),(c[0]+dx,at,c[2]*.5),fov,roll
    return f
# name, pieces of the action (from, to, speed), lens(t)
LEAN=lambda t:((rt(foe,t)[0]-1.0,3.6,11.5),(rt(foe,t)[0]-.7,3.9,0),42,0)
SH=[('hook',[(5.595,5.80,.20)],lambda t:((lp(3.5,2.9,io(t,5.5,5.8)),4.9,8.8),(lp(1.35,1.1,io(t,5.5,5.8)),3.6,0),40,-3)),
('bet',[(0,1.04,.86)],side(26.5,2.6,3.5,8,42,.5,.35)),
('one',[(1.04,2.24,1.),(2.24,2.38,.42),(2.38,3.10,1.)],side(lambda t:lp(26,19.8,io(t,1.04,1.50)),2.5,3.5,-6,42,.5,0,0,.2)),
('past',[(3.10,4.03,1.)],lambda t:((6.6,2.7,22),(lp(4.8,7.4,io(t,3.2,3.75)),3.3,0),43,0)),
('wall',[(4.03,4.66,1.),(4.66,4.84,.6),(4.84,5.22,1.)],lambda t:((5.0,1.4,23),(lp(8.6,6.4,io(t,4.62,5.0)),lp(3.7,3.4,io(t,4.62,5.1))+1.6*io(t,4.2,4.6)*(1-io(t,4.7,5.05)),0),48,0)),
('over',[(5.22,5.50,1.),(5.50,5.72,.38),(5.72,5.98,1.)],side(lambda t:lp(18.5,16.5,io(t,5.3,5.6)),4.4,3.3,25,42,.74)),
('back',[(5.98,7.14,1.)],side(19.5,2.7,3.4,-8,42,.5,0,0,.2)),
('under',[(7.14,7.98,1.),(7.98,8.18,.5),(8.18,8.50,1.)],lambda t:((lp(8.4,9.4,io(t,7.2,8.0)),2.0,23.5),(lp(8.5,9.8,io(t,7.16,7.5))-1.7*io(t,7.95,8.35),3.8,0),46,0)),
('seen',[(8.93,9.30,1.)],lambda t:((lp(7.4,7.0,io(t,8.9,9.8)),4.7,lp(6.6,6.0,io(t,8.9,9.8))),(.55,4.5,0),35,0)),
('p1',[(1.50,1.53,.22)],LEAN),('p2',[(1.80,1.83,.22)],LEAN),('p3',[(5.60,5.63,.22)],LEAN),
('got',[(9.30,9.92,1.)],lambda t:((lp(7.0,6.0,io(t,9.2,9.8)),4.7,lp(6.0,5.0,io(t,9.2,9.8))),(.55,4.6,0),35,0)),
('run',[(9.92,10.36,1.)],side(21,2.5,3.4,-10,42,.5,0,0,.2)),
('feint',[(10.36,10.50,1.),(10.50,10.76,.42),(10.76,10.97,1.)],side(17.5,3.3,3.4,-9,42,.62,.35)),
('hit',[(10.97,11.0,.6),(11.0,11.035,.28),(11.035,11.80,1.)],lambda t:((lp(6.4,8.2,io(t,11.03,11.36)),2.2,22),(lp(6.4,9.3,io(t,11.03,11.36)),3.7,0),47,0)),
('end',[(11.80,13.75,1.)],lambda t:((lp(-3.7,-3.2,io(t,11.8,13.6)),3.0,lp(10.0,9.4,io(t,11.8,13.6))),(9.3,3.7,-.2),48,0))]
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
def wall(V):
    for x in(14.2,-14.2):
        for z in range(-40,24,4):
            for y in(0,4,8):
                v=np.array([[x,y,z],[x,y+4,z],[x,y+4,z+4],[x,y,z+4]],float)
                if V.pr(v)[1].min()>.2:V.f.append((1e3,V.pr(v)[0],(150,168,176) if (z//4+y//4)%2 else (138,156,164)))
def drawhat(V,R,c):
    ap=c+R@np.array([0,1.55,0]);rg=[c+R@np.array([1.45*math.cos(a),.52,1.45*math.sin(a)]) for a in np.linspace(0,2*math.pi,13)]
    for a,b_ in zip(rg,rg[1:]):n=np.cross(b_-a,ap-a);n/=np.linalg.norm(n);n=n if n@((a+b_)/2-c)>0 else -n;V.poly(np.array([a,b_,ap]),n,(120,180,214),-.35)
def view(t,cam,w=270,h=480):
    c=cam(t);im=np.zeros((h,w,3),np.uint8);V=View(camera(*c),w,h);ground(V,im);W=View(camera(*c),w,h);wall(W);W.draw(im);a,b=me.parts(t),foe.parts(t);shadow(V,im,a);shadow(V,im,b);body(V,a,'me');body(V,b,'foe',False);drawhat(V,*hat(t));V.draw(im);return im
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
            if np.linalg.norm(A[0][1]-Bp[0][1])<5.4:
                g=min(near(A,i,Bp)+(B[i][4],) for i in(0,1,2,5,6,7,8,11,12,13,14))
                if g[0]<(-.02 if t<HIT-.03 else -.4):print(f'   inside {t:.2f} {g[0]:+.2f} {g[2]} in {g[1]}')
    elif m=='sheet':
        f0,f1,n,k=float(sys.argv[3]),float(sys.argv[4]),int(sys.argv[5]),int(sys.argv[6]);ims=[]
        for f in np.linspace(f0,f1,n):t,nm,cam=when(f);im=view(t,cam);cv2.putText(im,f'{f:.2f} {nm} {t:.2f}',(6,16),0,.45,(0,0,200),1,cv2.LINE_AA);ims.append(im)
        ims+=[np.zeros_like(ims[0])]*(-len(ims)%k);cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[i:i+k]) for i in range(0,len(ims),k)]))
    elif m=='film':
        o=cv2.VideoWriter('_p.mp4',cv2.VideoWriter_fourcc(*'mp4v'),30,(540,960))
        for i in range(int(LEN*30)):t,nm,cam=when(i/30);o.write(view(t,cam,540,960))
        o.release();import subprocess;subprocess.run(['ffmpeg','-v','error','-y','-i','_p.mp4','-c:v','libx264','-crf','20','-pix_fmt','yuv420p',sys.argv[2]])
    print('film',round(LEN,2),[(n,round(out(p[0][0],n)[0],2)) for n,p,_ in SH])
