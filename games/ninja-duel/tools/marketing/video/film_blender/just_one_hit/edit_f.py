"""« JUST ONE HIT. »: words, bubbles, blows and sound laid on the fight. edit_f.py <rehearsal|raw file> still|out.mp4"""
from edkit import *
import film as FI
from film import when,out,camera,View,me,foe,LEN
OUT=sys.argv[2];SRC=sys.argv[1];REH=SRC=='rehearsal'
GO,RD,BL=(255,214,40),(255,92,64),(120,196,255)
F0={n:min(a for a,_,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH};F1={n:max(b for _,b,_,_,m,_ in FI.MAP if m==n) for n,_,_ in FI.SH}
class Fight(Edit):
    def __init__(s):
        a,b=F0['p1'],F1['p3'];s.map=[];t=0
        for g in((0,a,1.),(a,b,.72),(b,LEN,1.)):d=(g[1]-g[0])/g[2];s.map.append((t,t+d,g));t+=d
        s.end=t;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None;s.f=None;s.vid=None
    def grab(s,sc):
        if REH:
            f=int(round(sc*30))*2
            while not os.path.exists(f'fr/{f:05d}.jpg'):f-=2
            return cv2.resize(cv2.imread(f'fr/{f:05d}.jpg'),(W,H),interpolation=cv2.INTER_CUBIC)
        if s.f is None:                                                # two takes filmed at half speed: (file, where the film starts in it, from film time)
            s.f=[]
            for file,st,org,frm,to in TAKES:
                v=cv2.VideoCapture(file);T,F=[],[]
                while v.grab():
                    t=v.get(cv2.CAP_PROP_POS_MSEC)/1000;q=org+(t-st)/2
                    if frm-.05<=q<=to+.05:ok,im=v.retrieve();T.append(q);F.append(im)
                s.f.append((np.array(T),F,frm))
        T,F,_=[x for x in s.f if sc>=x[2]-1e-6][-1];lo=max([c for c in CUTS if c<=sc+1e-6]);hi=min([c for c in CUTS if c>sc+1e-6]);i=int(np.argmin(abs(T-(sc+.004))+((T<lo+.006)|(T>hi-.002))*9));q=F[i];h=int(q.shape[1]*H/W);y=(q.shape[0]-h)//2
        return cv2.resize(q[y:y+h],(W,H),interpolation=cv2.INTER_LANCZOS4)
TAKES=[('t1.mp4',1.752,0,0,1.02),('t3.mp4',1.750,0,F0['bet'],7.846),('t4.mp4',1.728,7.846,F0['back'],16.3)];CUTS=sorted(F0.values())+[99]
E=Fight();Q=lambda t,n:E.out(out(t,n)[0]);S0={n:E.out(v) for n,v in F0.items()};S1={n:E.out(v-1e-6) for n,v in F1.items()};END_=E.end
HIT=Q(11.0,'hit')
# near misses: a breath of air, no flash. Only two things strike: his fist on the ground, and the one hit
E.hits=[(HIT,2.4)];SOFT=[(Q(5.10,'wall'),1.0),(Q(11.36,'hit'),1.7),(S0['hook']-.02,.5)]                # one white flash in the whole film: THE hit
E.cuts=[S0[n] for n in S0 if n not in('hook','p1','p2','p3')]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.8);return cv2.addWeighted(f,1.35,b,-.35,0)
X_=np.arange(256)/255.;GAM=np.uint8(np.clip((X_+.42*X_*(1-X_)**4-.05*X_*X_)*255,0,255))
def look(f,sc,t):
    f=sharp(grade(cv2.LUT(f,GAM),1.04,1.06))
    for h_,a_ in SOFT:
        u=t-h_
        if 0<=u<.42:e=math.exp(-u*8);f=zoom(f,1+.05*e*a_,15*a_*e*math.sin(u*90),13*a_*e*math.cos(u*80),.9*e*math.sin(u*70))
    if F0['p1']<=sc<F1['p3']-1e-6:                                           # what he remembers: three times the same lean
        g=cv2.cvtColor(f,cv2.COLOR_BGR2GRAY);f=cv2.merge([cv2.LUT(g,np.uint8(np.clip(np.arange(256)*k,0,255))) for k in(1.12,.98,.86)])
        k=min(sc-F0[n] for n in('p1','p2','p3') if sc>=F0[n]-1e-6)
        if k<.034:f=cv2.addWeighted(f,.45,np.full_like(f,255),.55,0)
    return vig(f,.55)
E.look=look
def head(t,who,up=1.6):                                                # where a head is on the picture, in film time
    a,n,c=when(E.scene(t));V=View(camera(*c(a)),W,H);p,_=V.pr(who.parts(a)[2][1]+np.array([0,up,0]));return p[0]
def tailed(text,size,dx):                                               # the bubble's point goes to the one who speaks
    f=K.font('body_bold',size);d=ImageDraw.Draw(Image.new('RGBA',(1,1)));w_=int(d.textlength(text,font=f))+92;h_=150;L=Image.new('RGBA',(w_+24,h_+92),(0,0,0,0));d=ImageDraw.Draw(L);cx=int(np.clip(w_//2+12+dx,70,w_-46))
    for g,c in((11,INK),(0,CREAM)):d.rounded_rectangle((12-g,12-g,w_+12+g,h_+12+g),40+g//2,fill=c+(255,));d.polygon([(cx-34-g,h_+6),(cx+34+g,h_+6),(cx+dx*.08,h_+70+g*1.6)],fill=c+(255,))
    d.text((58,12+(150-size*1.25)/2),text,font=f,fill=INK+(255,));return K.shadowed(L,radius=10,alpha=.45)
def say(text,a,b,who,size,up=1.9,dx=0,dy=0):
    x,y=head((a+b)/2,who,up);w=bubble(text,size).width/2;X=int(np.clip(x+dx,w+26,W-w-26));E.bubs.append((tailed(text,size,x-X),a,b,X,int(max(190,y-60+dy))))
E.cap(['HE ONLY NEEDED','*ONE HIT.*'],0,S1['hook'],250,size=124,big=250,col=GO)
say('TOUCH ME ONCE.',S0['bet']+.04,S0['bet']+.68,foe,78,2.3);say('YOU WIN.',S0['bet']+.70,S1['bet'],foe,92,2.3)
say('GOT IT.',S0['got']+.04,S1['got'],me,96,1.7)
say('YOU SAID ONE.',Q(12.55,'end'),E.end+1,me,86,2.3,60)
E.cta=None if REH else 'SOON ON ROBLOX'
if REH:                                                                # said on the picture: this is the rehearsal, not the game
    f_=K.font('body_bold',34);tg=Image.new('RGBA',(520,64),(0,0,0,0));d_=ImageDraw.Draw(tg);d_.rounded_rectangle((0,0,519,63),18,fill=(20,18,24,150));d_.text((260,31),'RÉPÉTITION (BLENDER)',font=f_,fill=(255,255,255,235),anchor='mm')
    E.extra=lambda f,sc,t:(over(f,tg,280,1812),f)[1]
def sound(path):
    A=Track(E.end,11);R=np.random.RandomState(5)
    def air(t,g=.8,d=.24):A(V.whoosh(d),max(0,t-.10),g)
    def step(t,g=.5):A(V.taiko(.14,95),t,g);A(poof(.10,int(t*100)),t,.10*g)
    def cloth(t,g=.25):A(poof(.16,int(t*77)+1),t,g)
    # drums under the fight, silent when somebody speaks, when he remembers, and before the hit
    bpm=150;st=60/bpm/4;talk=[(S0['hook'],S1['bet']-.1),(Q(3.80,'past'),Q(4.10,'wall')),(S0['seen']-.05,S1['got']),(S0['feint']+.12,HIT+.02),(HIT+.55,E.end+1)]
    A.beat(bpm,.40,talk);D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.];M=[0,-1,3,2,4,-1,3,5,-1,4,3,-1,2,3,-1,1]
    for i in range(int(E.end/st)):
        t=i*st
        if any(a-.03<=t<z for a,z in talk):continue
        n=M[i%16]
        if n>=0:A(pluck(D[n],.30),t,.24)
        if i%8==0:A(pluck(D[(0,2,3,1)[(i//8)%4]]/2,.8,.998),t,.30);A(V.taiko(.3,58),t,.45)
    A(V.whoosh(.55),.02,1.1);A(tone(74,62,1.0,.22),.02);A(V.taiko(.8,50),S0['bet'],.8)                    # the slow foot
    for f in(1.10,1.24,1.36):step(Q(f,'one'),.6)
    for t,n,g in((1.50,'one',.9),(1.79,'one',1.),(2.30,'one',1.2),(2.84,'one',1.),(3.30,'past',1.2),(5.02,'wall',1.1),(5.60,'over',1.4),(6.37,'back',.9),(6.65,'back',.9),(7.02,'back',1.1),(7.34,'under',.9),(8.02,'under',1.2),(10.46,'feint',1.0),(10.96,'feint',1.2)):air(Q(t,n),g)
    for t,n in((1.52,'one'),(1.82,'one'),(2.34,'one'),(2.70,'one'),(3.32,'past'),(5.62,'over'),(6.40,'back'),(6.68,'back')):cloth(Q(t,n),.30)
    for t,n in((3.06,'one'),(3.55,'past'),(3.70,'past'),(7.62,'under'),(8.36,'under'),(8.44,'under')):step(Q(t,n),.8)
    for t in(4.12,4.20):step(Q(t,'wall'),.7)
    for t in(4.30,4.40,4.50,4.60):A(knock(230,.10),Q(t,'wall'),.55);step(Q(t,'wall'),.45)              # feet on the wall
    air(Q(4.80,'wall'),1.0,.34);A(V.impact(.8),Q(5.10,'wall'),1.0);A(V.taiko(.5,52),Q(5.10,'wall'),.9)      # down on the ground
    A(poof(.5,3),Q(3.62,'past'),.22);A(poof(.5,4),Q(7.72,'under'),.22)
    for n,f in(('p1',392.),('p2',440.),('p3',523.)):A(pluck(f,.5,.998),S0[n],.55);A(knock(620,.12),S0[n],.35)
    A(V.ting(.7),S0['got']+.04,.5);A(V.taiko(.7,55),S0['got']+.04,.6)
    for t in(10.02,10.14,10.26):step(Q(t,'run'),.6)
    A(V.heartbeat(),Q(10.54,'feint'),.9);A(tone(196,185,.55,.13),Q(10.54,'feint'))
    A(V.impact(1.4),HIT,2.3);A(V.taiko(1.0,34),HIT,1.9);A(V.taiko(.5,60),HIT+.01,1.0);A(V.whoosh(.34),HIT+.06,.9)
    w=Q(11.36,'hit');A(V.impact(1.0),w,1.4);A(V.taiko(.7,42),w,1.2)
    for i in range(7):A(knock(R.uniform(240,460),.12),w+.10+R.uniform(0,.55),.18)
    for i in range(6):A(V.whoosh(.16),Q(11.62,'hit')+i*.11 if i<2 else S0['end']+(i-2)*.12,.16)             # the hat turning
    c=Q(12.30,'end');A(knock(300,.14),c,.7);A(poof(.14,8),c,.3);A(V.taiko(.3,90),Q(11.95,'hit') if 11.95<11.8 else c-.38,.5)
    A(pluck(196.,1.4,.999),Q(12.55,'end'),.6);A(pluck(293.7,1.4,.999),Q(12.55,'end')+.05,.5);A(pluck(392.,1.4,.999),Q(12.55,'end')+.10,.5)
    if E.cta:A(V.whoosh(.3),E.end-1.42,.3)
    A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,'hit %.2f'%HIT,{k:round(v,2) for k,v in S0.items()},[(b[3],b[4]) for b in E.bubs])
    if OUT=='still':E.stills([float(x) for x in sys.argv[3].split(',')] if len(sys.argv)>3 else list(np.arange(.05,E.end,.4)),'ed_f.jpg',10)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
