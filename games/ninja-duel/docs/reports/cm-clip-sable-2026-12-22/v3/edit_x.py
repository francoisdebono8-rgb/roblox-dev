"""Clip: « A SAND NINJA BEAT ME. » p1-p3: film shots shot at half speed (scene s -> file); e1, e2, e4: real duels (file time)."""
from edkit import *
import wave
OUT=sys.argv[1];GO=(255,214,40);TEAL=(120,226,240);RD=(255,92,64);SD=(255,196,104)
SRC=[('p1.mp4',-100,100),('p2.mp4',-200,200),('q3.mp4',-300,300),('g1.mp4',-400,400),('f3.mp4',-500,500),('f4.mp4',-600,600),('q2.mp4',-700,700)]
def P(s):return 313.448+2*s if s<1.95 else 101.325+2*s if s<9.2 else 182.726+2*s if s<11 else 679.116+2*s if s<17.39 else 266.350+2*s     # scene second -> picture number
seg=lambda a,b,v=1.:(P(a),P(b),2*v)
hold=lambda s,d:('hold',P(s),d)
E=Edit(SRC,0,[
 (404.96,405.12,1),('hold',405.12,.09),(405.12,405.45,1.),
 seg(22.04,22.585,.94),hold(22.585,.07),
 seg(.06,1.74,1.20),
 seg(2.03,2.24),hold(2.24,.07),seg(2.24,3.50,1.15),
 seg(4.03,5.60,1.18),
 seg(6.05,7.40,1.18),
 seg(8.03,8.215),hold(8.215,.09),seg(8.215,8.90,1.1),
 seg(9.23,10.52,1.14),
 (605.04,605.42,1),('hold',605.43,.08),(605.43,605.84,1),
 seg(11.62,12.44,1.),
 (417.84,418.00,1),('hold',418.00,.05),(418.00,418.28,1),
 seg(13.12,13.355),hold(13.355,.10),seg(13.355,14.04,1.05),
 seg(14.23,15.68,1.12),
 seg(16.23,17.34,1.),
 (515.52,516.16,1),('hold',516.17,.10),(516.17,516.82,1),(517.24,517.74,1),
 seg(17.43,18.88,1.16),
 seg(19.50,21.94,1.10)])
o=E.out;S=lambda s:o(P(s));at=lambda n:next(x[0] for x in E.map if x[2][0]=='hold' and abs(x[2][1]-n)<1e-6)
H=[at(405.12),at(P(22.585)),at(P(2.24)),at(P(8.215)),at(605.43),at(418.00),at(P(13.355)),at(516.17)]
E.hits=list(zip(H,(.9,1.2,.7,1.4,1.5,.9,1.6,1.8)))
E.cuts=[S(22.04),S(.06),S(2.03),S(4.03),S(6.05),S(8.03),S(9.23),o(605.04),S(11.62),o(417.84),S(13.12),S(14.23),S(16.23),o(515.52),o(517.24),S(17.43),S(19.50)]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.8);return cv2.addWeighted(f,1.45,b,-.45,0)
LUT=lambda g:np.clip(255*(np.arange(256)/255.)**g,0,255).astype(np.uint8)
G_,GD,GE,GF_=LUT(.92),LUT(.84),LUT(.80),LUT(.68)
def look(f,sc,t):
    g=G_
    if 100<sc<200:
        q_=(sc-101.325)/2
        if 2<=q_<3.9 or 6<=q_<9.19:g=GD
    if 600<sc<700:g=GF_
    if 400<sc<410:f=zoom(f,1.10,0,-30)
    if 410<sc<500:g=GE;f=zoom(f,1.06,20,-20)
    if 300<sc<311:
        q_=(sc-266.350)/2
        if 20.6<q_<22:k=np.clip((q_-20.6)/1.3,0,1);f=zoom(f,1+.05*k*(2-k),0,0)
    return vig(sharp(grade(cv2.LUT(f,g),1.04,1.09)),.5)
E.look=look;c=E.cap
c(['A SAND NINJA','*BEAT ME.*'],0,S(.90),262,size=140,big=240,col=RD)
c(['DAY *1*'],S(2.03),S(7.399),250,size=150,big=230,col=SD)
c(['DAY *30*'],S(8.03),o(605.839),250,size=150,big=230,col=GO)
c(['ROUND *2.*'],S(11.62),o(418.279),1560,size=150,big=250,col=RD)
c(['*NEXT.*'],S(19.86),E.end+1,250,big=250,col=GO)
E.bub('GO HOME.',S(.95),S(1.739),716,330,size=84)
E.bub('YOU TRAINED.',S(18.02),S(18.87),420,470,size=74)
E.cta='SOON ON ROBLOX'
def game(k,t0,t1,fi=.006,fo=.05,hp=110):
    w=wave.open(f'rg_{k}.wav');x=np.frombuffer(w.readframes(w.getnframes()),np.int16)/32768;x=x[max(0,int(t0*V.SR)):int(t1*V.SR)].copy()
    X=np.fft.rfft(x);fr=np.fft.rfftfreq(len(x),1/V.SR);X*=np.clip((fr-hp*.5)/(hp*.5),0,1);x=np.fft.irfft(X,len(x));n,m=int(fi*V.SR),int(fo*V.SR);x[:n]*=np.linspace(0,1,n);x[-m:]*=np.linspace(1,0,m);return x
def sand(d=.6,seed=1,up=False):
    n=int(V.SR*d);r=np.random.RandomState(seed).randn(n);r=r-np.convolve(r,np.ones(5)/5,'same')*.6;r=np.convolve(r,np.ones(3)/3,'same');q=np.arange(n)/V.SR;e=np.minimum(1,q/(.7*d if up else .03))*np.minimum(1,(d-q)/(.05 if up else .7*d));return r*e*(.7+.3*np.sin(2*np.pi*23*q))*.9
def sound(path):
    A=Track(E.end,11);bpm=140;st=60/bpm/4
    rest=[(S(.06),S(2.03)-.02),(H[2]-.01,S(4.03)),(S(4.86),S(6.05)),(S(6.50),S(8.03)-.02),(S(15.02),S(16.23)),(S(16.80),o(515.55)),(H[7]-.22,S(17.43)),(S(19.50),S(19.86))]
    A.beat(bpm,.46,rest);D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.,440.];M=[0,-1,3,2,-1,3,4,-1,5,-1,4,3,-1,2,3,-1];N_=[5,-1,4,5,-1,7,-1,6,5,-1,4,-1,5,3,-1,2]
    b=S(8.03)
    for k in range(int(E.end/st)):
        t=k*st
        if any(a-.03<=t<z for a,z in rest):continue
        m=(M if t<b or (k//16)%2==0 else N_)[k%16]
        if m>=0:A(pluck(D[m]*(2 if t>b else 1),.32),t,.26)
        if k%8==0:A(pluck(D[(0,2,3,1)[(k//8)%4]]/2,.8,.998),t,.32)
        if t>b and k%4==0:A(V.taiko(.28,66 if k%8 else 54),t,.45)
    A(V.taiko(1.,46),0,1.2);A(V.whoosh(.12),max(0,H[0]-.11),1.);A(sand(.16,1,True),0,1.);A(game('g1',4.98,5.12),o(404.98),1.3);A(game('g1',5.12,5.62),H[0],1.6);A(sand(.5,2),H[0],.9);A(V.impact(.8),H[0],1.2);A(knock(150,.12),H[0],1.)
    A(sand(.62,3,True),S(22.04),1.5);A(V.whoosh(.45),S(22.24),1.);A(V.impact(1.4),H[1],1.7);A(V.taiko(1.2,42),H[1],1.5);A(sand(1.1,4),H[1],1.3)
    for k in range(5):A(tone(1100+90*k,1000+90*k,.09),S(.10)+.16*k,.05)                                          # he sees stars
    A(knock(210,.10),S(.96),.6);A(tone(230,180,.22),S(1.08),.12)
    # day one
    A(V.whoosh(.16),H[2]-.13,.8);A(knock(300,.16),H[2],1.6);A(knock(190,.2),H[2],1.2);A(tone(900,1500,.35,vib=.03),H[2]+.12,.10)
    for k in range(3):A(tone(1500,1300,.07),S(2.95)+.12*k,.06)
    for k in range(3):A(knock(170,.06),S(4.05)+k*.08,.5)
    for k in range(4):A(knock(260-12*k,.05),S(4.36)+k*.085,.5)
    A(tone(700,900,.12),S(4.70),.08);A(tone(1300,300,S(5.16)-S(4.86)),S(4.86),.12);A(V.impact(1.),S(5.16),1.5);A(knock(120,.25),S(5.16),1.4);A(poof(.4,7),S(5.16)+.02,.7)
    for k in range(4):A(tone(1000+110*k,920+110*k,.08),S(5.24)+.09*k,.05)
    for k in range(4):A(knock(620+60*k,.05),S(6.07)+.10*k,.55);A(V.whoosh(.08),S(6.07)+.10*k,.3)
    A(V.whoosh(.2),S(6.50),.6);A(poof(.14,8),S(6.63),.5);A(tone(330,300,.05),S(6.66),.10);A(tone(300,280,.05),S(6.80),.08);A(tone(250,170,.30),S(7.03),.14)
    # day thirty
    A(V.taiko(1.,46),S(8.03),1.3);A(V.whoosh(.16),H[3]-.14,1.2);A(V.impact(1.4),H[3],1.7);A(knock(260,.25),H[3],1.6);A(knock(420,.18),H[3]+.03,1.1);A(poof(.4,9),H[3]+.02,.7);A(V.whoosh(.3),H[3]+.12,.7);A(knock(150,.2),H[3]+.52,.6)
    for k in range(8):A(knock(230+22*k,.05),S(9.42)+k*.062,.55)
    A(V.whoosh(.35),S(9.94),1.1);A(V.whoosh(.2),S(10.08),.7);A(knock(140,.14),S(10.22),1.2);A(V.taiko(.7,56),S(10.22),1.)
    A(game('f4',5.04,5.42),o(605.041),1.6);A(V.whoosh(.25),H[4]-.2,1.);A(V.impact(1.6),H[4],1.8);A(V.taiko(1.2,40),H[4],1.4);A(game('f4',5.42,6.5,fo=.4),H[4],1.6)
    # round two
    A(V.taiko(1.,44),S(11.62),1.5);A(V.taiko(.7,60),S(11.62)+.22,1.);A(V.whoosh(.25),S(12.02),.9)
    for k in range(5):A(knock(170+8*k,.06),S(12.06)+k*.075,.6)
    A(V.whoosh(.14),H[5]-.12,.9);A(game('g1',17.84,18.00),o(417.841),1.4);A(game('g1',18.00,18.5),H[5],1.6);A(sand(.4,6),H[5],.9);A(V.impact(.7),H[5],.9)
    A(sand(.24,7,True),S(13.12),.9);A(V.whoosh(.16),H[6]-.14,1.3);A(V.impact(1.7),H[6],1.9);A(V.taiko(1.2,42),H[6],1.6);A(sand(.9,8),H[6],1.3);A(knock(180,.2),H[6],1.2)
    A(sand(.55,9,True),S(14.25),1.1)
    for k in range(3):A(knock(170,.06),S(14.25)+k*.07,.5)
    for k in range(7):A(knock(240+20*k,.05),S(14.47)+k*.065,.55)
    A(V.impact(1.1),S(14.77),1.2);A(sand(.8,10),S(14.77),1.3);A(V.whoosh(.45),S(15.03),1.2)
    A(knock(130,.12),S(16.30),1.);A(poof(.25,11),S(16.28),.6);A(V.whoosh(.32),S(16.40),1.1);A(knock(120,.14),S(16.70),1.1);A(poof(.3,12),S(16.70),.7);A(sand(.25,13),S(16.70),.5)
    for k in range(6):A(knock(620+50*k,.05),S(16.78)+.080*k,.6)
    A(tone(420,760,.10),S(16.88),.12)
    A(game('f3',15.52,16.17),o(515.521),1.6);A(V.whoosh(.42),H[7]-.36,1.3);A(V.impact(1.9),H[7],2.);A(V.taiko(1.3,38),H[7],1.6);A(game('f3',16.17,17.6,fo=.6),H[7],1.8)
    # respect, and the others
    A(pluck(293.7,.9,.999),S(17.60),.3);A(knock(240,.10),S(18.10),1.2);A(V.impact(.5),S(18.10),.8);A(pluck(440.,.9,.999),S(18.10)+.05,.3);A(pluck(587.3,.9,.999),S(18.10)+.12,.3)
    for s_,k in((19.60,0),(19.74,1)):A(V.whoosh(.18),S(s_)-.15,1.);A(V.impact(1.1),S(s_),1.5);A(V.taiko(1.1,44-4*k),S(s_),1.4)
    A(V.zap(.25),S(20.0),.5);A(V.whoosh(.3),E.end-1.42,.4);A(V.impact(.9),E.end-1.33,.7);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,'hits',[round(h,2) for h in H],'shots',[round(x,2) for x in E.cuts])
    if OUT=='still':E.stills([float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(0,E.end,.29)),'ed_x.jpg',14)
    elif OUT!='none':sound('s.wav');sys.exit(E.export('s.wav',OUT))
