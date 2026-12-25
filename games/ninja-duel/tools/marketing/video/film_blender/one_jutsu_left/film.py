"""the film: shots (pieces of the fight with their speed), lens, faces"""
from fight import *
FPS=30
def lp(a,b,x):return a+(b-a)*x
def io(t,a,b):x=cl((t-a)/(b-a));return x*x*(3-2*x)
def V3(*a):return np.array(a,float)
def rt(a,t):return a.root(max(0,t))[0]
def hd(a,t):return a.parts(max(0,t))[2][1]
def sm(f,t,r=.14,n=7):return sum(f(t+r*(i/(n-1)*2-1)) for i in range(n))/n
def orb(c,dist,yaw,h):a=math.radians(yaw);return V3(c[0]+dist*math.sin(a),h,c[2]+dist*math.cos(a))
def pair(t,w=.5):return rt(me,t)*(1-w)+rt(foe,t)*w
S_=SUN*np.array([1,0,1]);S_/=np.linalg.norm(S_)
def tr(K,t):                                                                    # a value given at a few moments, eased between them
    if t<=K[0][0]:return K[0][1]
    for (a,x),(b,y) in zip(K,K[1:]):
        if t<b:return lp(x,y,io(t,a,b))
    return K[-1][1]
def fit(t,fov,pad=2.7,lo=0,r=.16):w=sm(lambda q:max(abs(rt(me,q)[0]-rt(foe,q)[0]),2.2),t,r)+pad;return max(lo,w/(2*math.tan(math.radians(fov)/2)*.5625))
def c_clash(t):
    # it opens on what the words say: their two shadows fighting on the lake, them above; then down to their height for the two kicks
    c=sm(pair,t);s=io(t,.26,.94);d=fit(t,46,tr([(.0,2.5),(.7,2.6),(1.0,3.9),(1.4,3.4)],t),0,.12);o=orb((c[0]*.9,0,0),lp(17.0,d,s),tr([(0,-4),(.19,6),(.52,-6),(1.0,3),(1.6,6)],t),lp(13.2,2.2,s))
    return o,V3(c[0]*.9+lp(1.0,0,s),lp(3.35,4.2-.3*io(t,1.1,1.6),s),lp(1.6,0,s)),46,-2+2*io(t,1,1.4)
def c_stand(t):
    a=V3(-S_[0],0,-S_[2]);e=a*(33-1.6*(t-1.7));return V3(e[0]+3.2,1.5,e[2]-2.),V3(.4,5.2,0),40,0
def c_me(t):h=hd(me,2.9);return V3(h[0]+5.0-.25*(t-2.6),4.6,3.1),V3(h[0]+.1,4.75,0),36,3
def c_foe(t):h=hd(foe,3.4);return V3(h[0]-5.0+.25*(t-3.2),4.3,3.1),V3(h[0]-.1,4.9,0),36,-3
def c_run(t):c=sm(pair,t);return orb((c[0],0,0),fit(t,44,2.9),lp(6,10,io(t,4.1,4.8)),lp(1.4,2.2,io(t,4.2,4.8))),V3(c[0],4.0,0),44,0
YW=[(4.80,10),(4.95,15),(5.21,-13),(5.43,14),(5.72,13),(6.10,-9),(6.44,-4),(6.86,14),(7.2,8),(7.42,10),(7.55,-7),(7.68,7),(7.80,-6),(7.91,6),(8.2,0),(8.5,0),(8.80,-12),(8.95,-14),(9.33,-2)]
def yw(t):return sm(lambda q:tr(YW,q),t,.09,5)
def c_duel(t):c=sm(pair,t,.2);return orb((c[0],0,0),fit(t,44,2.7),yw(t),2.5),V3(c[0],4.0,0),44,2*math.sin(3*t)
def c_air(t):c=sm(lambda q:pair(q,.5),t,.16);return orb((c[0],0,0),fit(t,46,3.4),yw(t),tr([(6.34,2.3),(6.8,1.2),(7.2,1.8)],t)),V3(c[0],tr([(6.34,4.0),(6.75,5.1),(7.0,4.9),(7.25,4.1)],t),0),46,2
def c_flurry(t):c=sm(pair,t,.2);return orb((c[0],0,0),fit(t,44,tr([(7.4,2.6),(8.2,2.3),(8.5,2.5)],t)),yw(t),3.1),V3(c[0],4.3,0),44,-2
def c_knee(t):c=sm(pair,t,.16);return orb((c[0],0,0),fit(t,46,tr([(8.6,2.6),(9.33,3.4)],t),12.6),yw(t),2.3),V3(c[0],4.1,0),46,-3
def c_skip(t):x=sm(lambda q:rt(me,q),t,.10)[0];return V3(x+tr([(9.33,.6),(9.8,-2.),(10.6,1.5)],t),tr([(9.33,2.4),(10.0,1.6)],t),lp(16.5,12.4,io(t,9.5,10.6))),V3(x-tr([(9.33,.2),(9.7,1.0),(10.6,-.2)],t),tr([(9.33,3.9),(10.0,3.3),(10.6,3.0)],t),0),46,2
def c_down(t):x=rt(foe,t)[0];return V3(x+3.1,.95,-1.5),V3(X0,3.1+.25*(t-10.8),-.35),30,0
def c_smile(t):h=hd(me,12.84);return V3(h[0]+lp(5.9,5.1,io(t,12.3,13.0)),h[1]-.4,h[2]+3.4),V3(h[0]+.30,h[1]+.10,h[2]-.42),36,2
def c_burst(t):s=io(t,BURST-.1,BURST+.95);return V3(lp(X0+12.8,X0+10.4,s),lp(1.7,2.3,s),lp(3.6,2.2,s)),V3(X0+.6,lp(3.6,4.1,s),-.3),46,-2
def c_eyes(t):h0=sm(lambda q:hd(foe,q),t,.12);return V3(h0[0]-5.2+.3*(t-BURST),4.4,2.9),V3(h0[0]-.1,4.75-.1,0),38,-2
def c_koi(t):s=io(t,RISE+.35,CRASH+.05);return V3(lp(14.6,13.4,s),lp(2.0,2.6,s),lp(18.4,19.2,s)),V3(lp(-3.9,-6.2,s),lp(6.6,5.6,s),-1.2),lp(56,54,s),0
def c_alone(t):return V3(FX-6.4+.35*(t-CRASH),2.6,7.8-.5*(t-CRASH)),V3(FX,4.2,0),40,0
def c_shadow(t):s=io(t,SHD-.35,SHD+.6);return V3(FX-2.5,lp(15.8,14.8,s),lp(10.7,10.0,s)),V3(FX-.8,1.0,lp(.9,.6,s)),48,0
def c_up(t):h=hd(foe,SHD+.80);return V3(h[0]-3.3,h[1]+2.3,h[2]-2.6),V3(h[0]+.05,h[1]+.05,h[2]+.05),lp(36,33,io(t,SHD+.6,SHD+1.0)),-4
def c_sun(t):
    p=V3(FX+.2,4.5,.2);k=dive(max(HIT-.555,min(HIT-.01,t)));q=V3(k['x'],3.6+k['y'],k['z']);return p,lerp(q,p+SUN*30+V3(0,-1.5,0),.30),50,0
def lerp(a,b,u):return a+(b-a)*u
def c_hit(t):s=io(t,HIT-.01,HIT+.60);return orb((FX,0,0),lp(12.4,30,s**1.2),lp(-52,-30,s),lp(2.4,15.5,s)),V3(FX+lp(-.9,0,s),lp(4.6,2.6,s),0),50,-3+3*s
def c_end(t):s=io(t,E0+.40,E0+1.75);d=.22*max(0,t-E0-1.6);return V3(-2.9+lp(2.4,1.1,s),lp(12.2,4.3,s),lp(22.5,12.9,s)-d),V3(-2.9+lp(1.35,.12,s),lp(5.1,5.74,s),lp(.6,.2,s)),46,0
WRD=[('shadow',E0+.12,E0+1.50),('wanted',E0+1.56,E0+3.12),('comment',E0+3.17,E0+99)]      # the words that stand in the picture
# name, pieces (from, to, speed), lens, how much the picture shakes with the blows
SH=[('clash',[(.03,.96,1.),(.96,1.10,.24),(1.10,1.66,.9)],c_clash),('stand',[(1.72,2.62,.92)],c_stand),('me',[(2.62,3.24,.86)],c_me),('foe',[(3.24,3.86,.86)],c_foe),('run',[(4.14,4.84,1.)],c_run),
('duel',[(4.84,5.36,.95),(5.36,5.46,.45),(5.46,6.34,.95)],c_duel),('air',[(6.34,6.78,1.),(6.78,6.99,.34),(6.99,7.34,1.)],c_air),('flurry',[(7.34,8.42,1.),(8.42,8.485,.6),(8.485,8.60,.2)],c_flurry),
('knee',[(8.60,8.90,.95),(8.90,9.01,.32),(9.01,9.27,.95),(9.27,9.355,.2)],c_knee),('skip',[(9.355,10.80,1.)],c_skip),('down',[(10.86,11.94,1.)],c_down),('smile',[(12.34,13.02,.82)],c_smile),('burst',[(13.02,BURST-.03,.95),(BURST-.03,BURST+.06,.45),(BURST+.06,BURST+.98,.88)],c_burst),('eyes',[(BURST+.42,S0-.02,.55)],c_eyes),
('koi',[(S0-.05,RISE,.95),(RISE,CRASH-.02,.70),(CRASH-.02,CRASH+.34,.62)],c_koi),('alone',[(CRASH+.52,SHD-.22,.95)],c_alone),('shadow',[(SHD-.22,SHD+.74,.86)],c_shadow),('up',[(SHD+.62,SHD+.98,.62)],c_up),
('sun',[(HIT-.55,HIT-.05,.5*.55/.71)],c_sun),('hit',[(HIT-.09,HIT,.5),(HIT,HIT+.045,.13),(HIT+.045,HIT+.95,.52)],c_hit),('end',[(E0+.02,E0+4.56,1.)],c_end)]
MAP=[];_f=0.
for nm,ps,cam in SH:
    for a,b,s in ps:MAP.append((_f,_f+(b-a)/s,a,s,nm,cam));_f+=(b-a)/s
LEN=_f;NF=int(LEN*FPS)
def when(f):
    for a,b,t,s,nm,cam in MAP:
        if f<b:return t+(f-a)*s,nm,cam,s
    return MAP[-1][2]+(f-MAP[-1][0])*MAP[-1][3],MAP[-1][4],MAP[-1][5],1.
def start(nm):return min(a for a,b,t,s,n,c in MAP if n==nm)
# ---------------------------------------------------------------- faces: (from, face) in fight time
FM=[(0,dict(brow=.6,grit=1,hurt=1,look=(.5,0))),(.98,dict(brow=.8,mouth=-.4,open=.9,w=.20,teeth=1,hurt=1,look=(.5,0))),(1.35,dict(brow=.5,grit=1,hurt=1,look=(.6,0),sweat=1)),(1.75,dict(brow=.25,mouth=-.3,open=.45,w=.13,hurt=1,look=(.5,0),sweat=1)),(3.05,dict(brow=.55,mouth=-.2,w=.15,hurt=1,look=(.7,0),sweat=1)),
(4.1,dict(brow=.8,mouth=-.4,open=.8,w=.20,teeth=1,hurt=1,look=(.4,0))),(5.04,dict(brow=.4,eye=1.1,grit=1,hurt=1,look=(.3,.6))),(5.3,dict(brow=.9,mouth=-.3,open=.7,teeth=1,hurt=1,look=(.4,0))),(5.95,dict(brow=.5,grit=1,hurt=1,look=(.5,.2))),(6.62,dict(brow=.8,mouth=-.4,open=.9,teeth=1,hurt=1,look=(.3,-.6))),(7.3,dict(brow=.8,grit=1,hurt=1,look=(.3,0))),(8.4,dict(brow=1.,mouth=-.4,open=1.1,w=.22,teeth=1,hurt=1,look=(.3,0))),
(8.70,dict(eye=1.35,brow=-.4,browy=.05,mouth=-.4,open=.3,w=.10,hurt=1,look=(.4,0))),(8.93,dict(eye=1.45,brow=-.6,browy=.08,mouth=-.3,open=1.3,w=.15,hurt=1,look=(.0,.4))),(9.33,dict(eye=.05,brow=.5,mouth=-.6,open=.6,w=.18,teeth=1,hurt=1)),(10.6,dict(eye=.55,brow=-.3,mouth=-.5,open=.35,w=.13,hurt=1,look=(0,-.7),sweat=1)),(12.35,dict(eye=.8,brow=.1,mouth=-.2,w=.14,hurt=1,look=(.5,.3),sweat=1)),(12.72,dict(brow=.35,mouth=.8,w=.19,skew=.22,hurt=1,look=(.6,.2),sweat=1)),
(BURST-.12,dict(brow=.9,mouth=-.4,open=1.,w=.22,teeth=1,hurt=1,look=(.3,0))),(HIT-1.4,dict(brow=1.,mouth=-.4,open=1.35,w=.24,teeth=1,hurt=1,look=(0,-.3))),(E0,dict(eye=.7,brow=-.1,mouth=-.3,open=.35,w=.12,hurt=1,look=(0,-.3),sweat=1)),(E0+.85,dict(eye=.95,brow=.2,mouth=.6,w=.18,hurt=1,look=(.1,0),sweat=1)),(E0+1.7,dict(eye=.95,brow=.45,mouth=.95,open=.45,w=.23,skew=.10,teeth=1,hurt=1,look=(0,0)))]
FF=[(0,dict(brow=.7,mouth=.6,w=.18,skew=.1,look=(-.5,0))),(.98,dict(brow=.9,mouth=-.3,open=.7,teeth=1,look=(-.5,0))),(1.4,dict(brow=.6,grit=1,look=(-.5,0),sweat=1)),(1.8,dict(brow=.4,mouth=-.2,open=.35,w=.13,look=(-.5,0),sweat=1)),(3.42,dict(brow=.75,mouth=.9,w=.20,skew=-.16,look=(-.7,0),sweat=1)),(4.1,dict(brow=.9,mouth=.8,open=.5,w=.22,teeth=1,look=(-.4,0))),
(5.39,dict(eye=1.35,brow=-.3,mouth=-.4,open=.8,w=.14,look=(0,-.3))),(5.62,dict(brow=.9,grit=1,look=(-.4,-.3))),(6.7,dict(eye=1.3,brow=-.2,mouth=-.3,open=.5,w=.12,look=(-.2,.8))),(7.1,dict(brow=.9,grit=1,look=(-.4,0))),(8.4,dict(brow=1.,mouth=-.3,open=1.,w=.22,teeth=1,look=(-.3,0))),(8.68,dict(brow=.9,mouth=.8,open=.35,w=.20,teeth=1,look=(-.4,-.2))),(9.6,dict(brow=.4,mouth=.6,w=.17,skew=-.12,look=(-.6,-.2),sweat=1)),
(BURST+.1,dict(eye=1.45,brow=-.6,browy=.08,mouth=-.5,open=.7,w=.14,look=(-.3,0),sweat=1)),(S0-.03,dict(brow=.9,grit=1,look=(-.4,0),sweat=1)),(RISE+.3,dict(brow=1.,mouth=-.3,open=1.2,w=.24,teeth=1,look=(-.4,0))),(CRASH+.3,dict(eye=.8,brow=.2,mouth=-.2,open=.4,w=.14,look=(-.5,0),sweat=1)),(CRASH+.95,dict(eye=.05,happy=1,brow=.1,browy=.04,mouth=1.3,open=1.15,w=.25,teeth=1,sweat=1)),
(SHD+.06,dict(eye=1.,brow=-.1,mouth=.1,w=.14,look=(.1,-.9),sweat=1)),(SHD+.34,dict(eye=1.3,brow=-.5,browy=.05,mouth=-.4,w=.12,look=(.2,-.7),sweat=1)),(SHD+.60,dict(eye=1.5,brow=-.7,browy=.10,mouth=-.6,open=.8,w=.13,look=(.2,.8),sweat=1)),(HIT,dict(eye=.05,brow=.4,mouth=-.8,open=1.3,w=.20,teeth=1)),(FLO-.8,dict(eye=.05,brow=-.5,mouth=-.4,open=.35,w=.11))]
HEAD=dict(clash=(.85,.85,.40),run=(.6,.6,.3),duel=(.85,.85,.42),air=(.85,.85,.40),flurry=(.85,.85,.40),knee=(.7,.85,.45),skip=(.5,0,.8),burst=(.6,0,.6),koi=(0,.0,.3),sun=(1.,0,1.),hit=(.8,0,.45),end=(.6,0,.8))
def face_at(L,t):
    i=max(k for k,(a,_) in enumerate(L) if a<=t);a,d=L[i];d=dict(d)
    if i:
        p=L[i-1][1];u=cl((t-a)/.07);u=u*u*(3-2*u)                                       # two or three pictures to change
        for k in('eye','brow','browy','mouth','open','w','skew'):
            base={'eye':1.,'w':.19}.get(k,0.);d[k]=p.get(k,base)+(d.get(k,base)-p.get(k,base))*u
    bl=[2.95,11.3,12.5,E0+2.4,E0+3.9] if L is FM else [3.6,10.2,CRASH+.8]                       # they blink
    for b in bl:
        if abs(t-b)<.06:d['eye']=.05
    return d
if __name__=='__main__':
    print('%.2f s, %d pictures'%(LEN,NF));[print('%-8s %.2f'%(n,start(n)),end='  ') for n,_,_ in SH]
