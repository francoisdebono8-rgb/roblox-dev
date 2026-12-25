"""ONE JUTSU LEFT. - words, sound, export. edit.py still t,t,.. out.jpg | sound | out.mp4 ; pictures in F/f0000.jpg"""
import sys,json,glob,subprocess as sp
sys.path.insert(0,'/home/claude/cm/real/edit')
from edkit import *
D_='/home/claude/cm/film1/';J=json.load(open(D_+'film.json'));Z=np.load(D_+'film.npz');T_=Z['t'];SH_=Z['shot']
# where nothing new is learnt the shot is shorter: pictures taken off the head or the tail of a shot, never inside
CUT={'stand':(4,5),'me':(3,3),'foe':(2,3),'down':(3,7),'smile':(3,0),'alone':(3,3)}
PLAN=[]
for n_ in J['shots']:
    q_=[i for i in range(J['NF']) if J['shots'][SH_[i]]==n_];a_,b_=CUT.get(n_,(0,0));PLAN+=q_[a_:len(q_)-b_]
PLAN=np.array(PLAN);T_,SH_=T_[PLAN],SH_[PLAN];NF=len(PLAN);END=NF/FPS;ST={n_:int(np.argmax(SH_==k))/FPS for k,n_ in enumerate(J['shots'])}
F_=sys.argv[3] if len(sys.argv)>3 and sys.argv[1]!='still' else D_+'F'
RD=(255,92,64);BL=(110,214,255);GO=(255,196,64)
def at(t,shot=None):                                                                    # when a moment of the fight is seen
    m=(T_>=t-.006)&(np.abs(T_-t)<.4)
    if shot:m&=SH_==J['shots'].index(shot)
    return int(np.argmax(m))/FPS
class Film(Edit):
    def __init__(s):s.map=[(0,END,(0,END,1.))];s.end=END;s.caps=[];s.bubs=[];s.hits=[];s.cuts=[];s.extra=None;s.look=None;s.cta=None
    def grab(s,sc):
        q=cv2.imread(F_+'/f%04d.jpg'%PLAN[min(NF-1,int(round(sc*FPS)))]);return q if q.shape[0]==H else cv2.resize(q,(W,H),interpolation=cv2.INTER_CUBIC)
E=Film()
HIT=at(J['HIT'],'hit');KICK=at(J['KICK']);PALM=at(J['BURST'],'burst');RISE=at(J['RISE'],'koi');CRASH=at(J['CRASH'],'koi');FIST=at(J['FISTS']);HEEL=at(J['C10']);FLY=at(6.92)
B={n:at(t) for t,w,p,n,f in J['BLOWS']};FL=[at(t) for t,w,p,n,f in J['BLOWS'] if n=='flurry'];SKIP=[at(J['C10']+d,'skip') for d in(.36,.66,.90)]
def look(f,sc,t):                                                                       # the blows push the picture a little; two white pictures only for the last one
    f=vig(grade(f,1.03,1.05),.55)
    for h_,a_ in((KICK,.6),(B['to the body'],.4),(FLY,.6),(FIST,.8),(B['knee in the stomach'],.6),(HEEL,.9),(PALM,.5),(CRASH,.8),(HIT,1.3)):
        u=t-h_
        if 0<=u<.40:e=math.exp(-u*8);f=zoom(f,1+.045*e*a_,12*a_*e*math.sin(u*90),10*a_*e*math.cos(u*80),.7*e*a_*math.sin(u*70))
    if 0<=t-HIT+1/60<1.2/FPS:f=cv2.addWeighted(f,.45,np.full_like(f,255),.55,0)
    return f
E.look=look
E.cap(['WATCH THE','*SHADOW.*'],0,ST['stand']-.10,345,size=118,big=184,col=GO)
E.cap(['ONE JUTSU','*LEFT.*'],ST['stand']+.10,ST['foe']-.05,1420,size=130,big=205,col=RD)
E.cap(['WHICH ONE','IS *REAL?*'],PALM+.62,ST['eyes']+.50,1430,size=125,big=185,col=BL)
C1,C2,C3=[at(w[1],'end') for w in J['WRD']]                                             # the last words stand in the picture itself (render.py, words3)
# ---------------------------------------------------------------- sound: all made here, nothing borrowed
def noise(dur,w,seed):n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);return np.convolve(r,np.ones(w)/w,'same')*math.sqrt(w)
def splash(dur,seed,k=9):n=int(V.SR*dur);q=np.arange(n)/V.SR;r=noise(dur,5,seed);r=r-np.convolve(r,np.ones(60)/60,'same');return r*np.exp(-q*k)*np.minimum(1,q/.006)
def surge(dur,seed,a=.4,w=22):n=int(V.SR*dur);q=np.arange(n)/V.SR;return noise(dur,w,seed)*np.minimum(1,(q/(a*dur))**2)*np.minimum(1,(dur-q)/(.3*dur))
def pad(f,dur,g=.12):
    n=int(V.SR*dur);q=np.arange(n)/V.SR;e=np.minimum(1,q/(.3*dur))*np.minimum(1,(dur-q)/(.3*dur));return g*e*sum(np.sin(2*np.pi*f*m*q*(1+.0015*s))/(1+i) for i,(m,s) in enumerate(((1,0),(1.003,1),(1.5,-1),(2,1))))
def roar(dur,f0=74,seed=5):
    # a throat of water: a low saw that trembles, its overtones opening then closing, breath and bubbles over it
    n=int(V.SR*dur);q=np.arange(n)/V.SR;u=q/dur;f=f0*(1+.55*np.sin(np.pi*np.minimum(1,u*1.25))-.30*u)*(1+.035*np.sin(2*np.pi*27*q)+.02*np.sin(2*np.pi*11*q));ph=2*np.pi*np.cumsum(f)/V.SR;o=.25+.75*np.sin(np.pi*u**.7);x=sum(np.sin(m*ph+.7*m)*np.exp(-m*(.42-.30*o))/m**.35 for m in range(1,15))
    e=np.minimum(1,q/.07)*np.minimum(1,(dur-q)/(.35*dur));return np.tanh(1.5*(x*(.75+.25*np.sin(2*np.pi*31*q))+noise(dur,7,seed)*.55*o))*e*.5
def sound(path):
    A=Track(END,11);SR=V.SR
    def dec(d,w,seed,k):return noise(d,w,seed)*np.exp(-np.arange(int(SR*d))/SR*k)
    def hit(t,g,f=46):A(V.impact(.6+.35*g),t,1.05*g);A(V.taiko(.6+.3*g,f),t,1.1*g);A(dec(.16,9,int(t*100),26),t,.55*g)
    def miss(t,g=1.):A(V.whoosh(.32),t-.16,g)
    bpm=152;st=60/bpm/4;N_={'d':146.8,'f':174.6,'g':196.,'a':220.,'c':261.6,'D':293.7,'F':349.2,'G':392.,'A':440.};M='d.dfd.gfd.dcagf.';M2='D.DFD.GFD.DcaGF.'
    def riff(a,b,g=1.,m=M,o=1):
        for i in range(int((b-a)/st)):
            t=a+i*st;n=m[i%16]
            if n!='.':A(pluck(N_[n]*o,.28),t,.36*g)
            if i%4==0:A(V.taiko(.3,56 if i%8==0 else 76),t,.62*g)
            if i%16==0:A(pluck((73.4,87.3,98.,65.4)[(i//16)%4],.9,.998),t,.55*g)
    def drums(a,b,g):bt=V.beat_track(b-a+.05,bpm=bpm,stop=b-a);A(bt[:int((b-a)*SR)]*g,a)
    # 0. in the middle of it
    A(V.taiko(1.,40),0,1.3);A(pluck(73.4,1.2,.999),0,.9);riff(0,KICK-.12,.9);drums(0,KICK-.12,.5);miss(B['straight, parried'],1.);hit(B['straight, parried'],.75,60);miss(B['hook over his head'],1.3)
    A(V.whoosh(.5),KICK-.34,1.4);hit(KICK,1.6,36);A(V.ting(.7,1320),KICK,.35);A(splash(1.1,3,3.6),KICK+.05,.9);A(surge(.8,5,.15),KICK+.10,.35)
    # 1. one left
    s=ST['stand'];A(pad(73.4,ST['run']-s+.3,.16),s-.1);[A(V.heartbeat(),s+.15+.78*k,.9) for k in range(3)];A(pluck(N_['D'],1.4,.999),s+.12,.8);A(pluck(N_['a'],1.4,.999),ST['me'],.8);A(pluck(N_['F'],1.4,.999),ST['foe'],.8);A(V.taiko(.9,44),ST['me'],.8);A(V.taiko(.9,40),ST['foe'],1.)
    # 2. hand to hand
    r=ST['run'];A(V.whoosh(.6),r-.05,1.1);[A(splash(.16,40+k,20),r+.06+.10*k,.55) for k in range(7)];[A(V.taiko(.14,105),r+.06+.10*k,.5) for k in range(7)]
    e=HEEL-.10;drums(r,e,.55);riff(r,B['fist on fist']-.10,1.);riff(B['fist on fist']+.62,e,.9,M2)
    miss(B['straight, slipped'],1.4);miss(B['hook, ducked'],1.5);hit(B['to the body'],1.2,48);miss(B['knee, blocked'],.8);hit(B['knee, blocked'],.8,70);A(V.whoosh(.45),B['back fist, blocked']-.36,1.3);hit(B['back fist, blocked'],.95,66);A(V.whoosh(.5),B['sweep, jumped']-.12,1.2);A(splash(.5,51,7),B['sweep, jumped']-.05,.8)
    A(V.whoosh(.5),FLY-.40,1.4);hit(FLY,1.35,42);A(splash(.8,53,4),FLY+.05,.6)
    for k,t in enumerate(FL):hit(t,.50+.03*k,84+6*(k%3));A(knock(210+30*(k%4),.10),t,.35)
    A(tone(90,210,FIST-FL[-1],.20,.02),FL[-1]);A(V.whoosh(.4),FIST-.28,1.4);hit(FIST,1.75,34);A(V.ting(.8,1100),FIST,.40);A(splash(1.,57,3.6),FIST+.04,.8)
    A(V.whoosh(.35),B['knee in the stomach']-.24,1.2);hit(B['knee in the stomach'],1.35,40);A(V.whoosh(.6),HEEL-.50,1.5);hit(HEEL,2.0,32);A(V.taiko(1.4,28),HEEL,1.7)
    # 3. a stone on the water
    A(V.whoosh(1.0),HEEL+.10,1.3)
    for k,t in enumerate(SKIP):A(splash(.7,61+k,5),t,1.25-.15*k);A(V.taiko(.5,52+8*k),t,1.2-.2*k);A(tone(520-60*k,260,.12,.10),t)
    A(surge(.9,66,.2,9),SKIP[2]+.05,.40)
    # 4. he comes
    d=ST['down'];A(pad(55.,PALM-d,.20),d-.2)
    for k in range(3):A(V.taiko(.5,40),d+.12+.40*k,.95);A(splash(.25,70+k,14),d+.12+.40*k,.45)
    A(V.heartbeat(),ST['smile']-.35,1.);A(V.heartbeat(),ST['smile']+.25,1.);A(pluck(N_['D'],1.3,.999),ST['smile']+.35,.9);A(pluck(N_['F'],1.1,.999),ST['smile']+.60,.8)
    # 5. the palm; they stand up out of the lake
    A(V.whoosh(.35),PALM-.26,1.3);hit(PALM,1.35,38);A(splash(1.2,81,3.2),PALM,1.1);A(surge(1.0,82,.3,12),PALM+.08,.45)
    for k in range(10):A(pluck(N_['dfgacDFGAA'[k]]*2,.7,.998),PALM+.14+.07*k,.42);A(splash(.3,90+k,11),PALM+.14+.055*k,.45)
    drums(PALM+.62,RISE,.6);riff(PALM+.62,RISE,1.,M2);A(V.taiko(1.,38),ST['eyes'],1.3);A(tone(440,470,.5,.07,.03),ST['eyes']+.02)
    # 6. the dragon of the lake
    A(roar(1.25,70),RISE+.42,1.05);A(roar(1.05,105,9),RISE+.50,.45)
    A(splash(.4,101,8),at(J['S0'],'koi')+.06,.8);A(tone(48,130,RISE-ST['koi']+.2,.34,.02),ST['koi']);hit(RISE,1.4,32);A(splash(1.6,103,2.4),RISE,1.2);A(surge(CRASH-RISE+.2,104,.75,30),RISE,.95);A(V.whoosh(1.2),RISE+.25,1.5)
    for k,n in enumerate('dfaD'):A(pluck(N_[n],1.3,.999),RISE+.1+.30*k,.8);A(V.taiko(.8,40),RISE+.1+.30*k,1.1)
    A(tone(150,60,CRASH-RISE-.3,.22,.03),RISE+.3);hit(CRASH,2.0,29);A(splash(2.0,107,1.9),CRASH,1.7);A(surge(1.4,108,.12,34),CRASH,.8)
    # 7. alone; the shadow
    a=ST['alone'];[A(knock(1500+260*(k*7%5),.05),a+.10+.13*k+.03*(k%3),.10) for k in range(8)];[A(knock(330,.09),a+.55+.17*k,.30) for k in range(4)]
    s=ST['shadow'];A(pad(51.9,ST['up']-s+.5,.30),s-.1);A(tone(62,41,1.2,.24,.01),s+.05);[A(V.heartbeat(),s+.10+x,1.1+.1*k) for k,x in enumerate((0,.42,.76))]
    u=ST['up'];A(V.taiko(1.,42),u,1.4);A(tone(620,660,.42,.09,.04),u);A(tone(930,990,.42,.05,.04),u)
    # 8. out of the sun
    s=ST['sun'];A(pad(146.8,HIT-s,.24),s);A(tone(110,440,HIT-s-.06,.24,.01),s);A(surge(HIT-s,121,.95,16),s,.9);[A(V.taiko(.3,60+7*k),s+(HIT-s-.12)*(1-.82**k)/(1-.82**9),.45+.08*k) for k in range(9)];A(V.whoosh(.5),HIT-.40,1.6)
    hit(HIT,2.6,27);A(V.taiko(1.8,24),HIT+.02,2.4);A(splash(2.4,127,1.5),HIT+.03,1.9);A(surge(2.0,128,.10,40),HIT+.02,1.1);A(dec(1.8,60,129,1.7),HIT,1.0)
    # 9. rain, and the call
    e=ST['end'];n=noise(END-e+.3,3,131);q=np.arange(len(n))/SR;A(n*np.minimum(1,q/.3)*np.exp(-q*.9),e-.2,.10);A(pad(146.8,C2-e+.4,.14),e)
    for k,(n_,x) in enumerate((('D',0),('F',.28),('A',.56),('G',.98))):A(pluck(N_[n_],1.5,.999),C1+x,.75)
    A(V.taiko(.9,44),C1,1.0)
    for t,m in((C1,2),(C2,4),(C3,3)):                                                    # each line is cut by the blade
        for q in range(m):A(V.whoosh(.22),t+.10*q-.04,.9);A(V.ting(.35,1500+180*q),t+.10*q+.05,.16);A(V.taiko(.7,44-2*q),t+.10*q+.06,1.0)
    drums(C2,END-.05,.42);riff(C2,END-.05,.8);[A(pluck(x,1.3,.999),C3+.02*i,.5) for i,x in enumerate((146.8,220.,293.7))]
    b=np.tanh(A.b*.52)*.93;f=int(.06*SR);b[-f:]*=np.linspace(1,0,f);V.write_wav(path,b)
if __name__=='__main__':
    m=sys.argv[1]
    if m=='still':
        F_=sys.argv[4] if len(sys.argv)>4 else F_;E.stills([float(x) for x in sys.argv[2].split(',')],sys.argv[3],8)
    elif m=='sound':sound('s.wav')
    else:
        sound('s.wav')
        p=sp.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','%dx%d'%(W,H),'-r','30','-i','-','-i','s.wav','-c:v','libx264','-preset','veryfast','-crf','12','-pix_fmt','yuv420p','-af','loudnorm=I=-13.5:TP=-1.8:LRA=9,aresample=192000,alimiter=limit=0.80:level=false','-ar','48000','-c:a','aac','-b:a','256k','-t','%.4f'%END,m],stdin=sp.PIPE)
        for i in range(NF):p.stdin.write(cv2.cvtColor(E.frame(i),cv2.COLOR_BGR2RGB).tobytes())
        p.stdin.close();sys.exit(p.wait())
