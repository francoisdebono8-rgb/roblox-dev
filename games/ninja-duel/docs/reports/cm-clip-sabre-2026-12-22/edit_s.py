"""Clip: « HE BROUGHT A SWORD. » Scene time = 100 * source + time (f3 100, f4 200: film shots; v4 300, v5 400: real duels, file time)."""
from edkit import *
import wave
OUT=sys.argv[1];GO=(255,214,40);TEAL=(120,226,240)
E=Edit([('f3.mp4',1.518-100,100),('f4.mp4',1.516-6.3-200,200),('v4.mp4',-300,300),('v5.mp4',-400,400)],0,[
 (100.04,101.50,1),(101.66,102.46,1),
 (302.27,302.47,1),('hold',302.47,.09),(302.47,303.14,1.06),('hold',303.14,.05),(303.14,303.585,1),
 (102.55,102.71,1),('hold',102.71,.06),(102.71,103.55,.92),(103.94,104.74,1),
 (402.25,402.80,1),(104.93,106.44,1),
 (206.53,207.82,.98),(207.82,207.95,1),('hold',207.95,.12),(207.95,208.26,1),
 (208.33,209.10,1),(209.10,210.02,1.25),(210.02,211.52,1)])
o=E.out;at=lambda t:next(x[0] for x in E.map if x[2][0]=='hold' and x[2][1]==t)
E.hits=[(at(302.47),1.0),(at(303.14),.8),(at(102.71),1.1),(at(207.95),1.8)]
E.cuts=[o(x) for x in(101.66,302.27,103.94,402.25)]
def sharp(f):b=cv2.GaussianBlur(f,(0,0),1.8);return cv2.addWeighted(f,1.45,b,-.45,0)
G_=np.clip(255*(np.arange(256)/255.)**.90,0,255).astype(np.uint8)
def look(f,sc,t):
    if 300<sc<400:z=1.20;f=zoom(f,z,0,50)
    if sc>210.3:k=np.clip((sc-210.3)/1.22,0,1);f=zoom(f,1+.05*k*(2-k),0,10*k)                                    # the last picture keeps breathing
    if 105.4<sc<106.5:k=(sc-105.4)/1.1;f=zoom(f,1+.05*k,0,12*k)
    return vig(sharp(grade(cv2.LUT(f,G_),1.08,1.08)),.55)
E.look=look;c=E.cap
c(['HE BROUGHT','A *SWORD.*'],0,o(101.499),1400,size=150,big=250,col=GO)
c(['I BROUGHT','*ME.*'],o(105.60),o(106.439),330,size=150,big=270,col=TEAL)
E.cta='SOON ON ROBLOX'
def game(k,t0,t1,fi=.006,fo=.05,hp=110):
    w=wave.open(f'rg{k}.wav');x=np.frombuffer(w.readframes(w.getnframes()),np.int16)/32768;x=x[max(0,int(t0*V.SR)):int(t1*V.SR)].copy()
    X=np.fft.rfft(x);fr=np.fft.rfftfreq(len(x),1/V.SR);X*=np.clip((fr-hp*.5)/(hp*.5),0,1);x=np.fft.irfft(X,len(x));n,m=int(fi*V.SR),int(fo*V.SR);x[:n]*=np.linspace(0,1,n);x[-m:]*=np.linspace(1,0,m);return x
def sound(path):
    A=Track(E.end,5);bpm=132;st=60/bpm/4;h=[t for t,_ in E.hits]
    q0,q1=o(103.94)-.02,o(402.25);q2,q3=o(105.36),o(206.53);q4=h[3]-.30;q5=o(208.90);mute=[(0,o(100.52)),(q0,q1),(q2,q3),(q4,q5)]
    A.beat(bpm,.46,mute);D=[146.8,164.8,174.6,220.,233.1,293.7,329.6,349.2,440.];M=[0,-1,3,-1,5,-1,4,3,0,-1,2,3,-1,5,6,-1]
    for k in range(int(E.end/st)):
        t=k*st
        if any(a-.03<=t<b for a,b in mute):continue
        if M[k%16]>=0:A(pluck(D[M[k%16]]*(2 if t>q3 else 1),.32),t,.24)
        if k%8==0:A(pluck(D[(0,2,3,1)[(k//8)%4]]/2,.9,.998),t,.32)
    A(V.taiko(1.,46),0,1.4);A(V.taiko(.5,58),.26,.8);u=o(100.50)                                  # he draws
    A(V.whoosh(.30),u-.02,1.2);A(V.ting(1.3,2600),u+.05,1.0);A(V.ting(.9,3500),u+.09,.5);A(V.impact(.6),u+.12,.9)
    u=o(101.70);A(V.taiko(.3,80),u,.7)
    for t in(102.10,102.36):A(knock(420,.06),o(t),.5)
    A(V.whoosh(.22),h[0]-.16,1.2);A(V.ting(1.2,2100),h[0],1.2);A(V.ting(.8,3100),h[0]+.02,.8);A(V.impact(.9),h[0],1.2)
    A(V.whoosh(.2),h[1]-.15,1.);A(V.ting(.8,1800),h[1],.9);A(V.impact(1.),h[1],1.3)
    for t0,t1,g in((2.27,2.47,1.2),(2.47,3.12,1.5),(3.14,3.60,1.6)):A(game(4,t0,t1,fo=.08),o(300+t0+.001),g)
    s=o(303.31);A(poof(.4,9),s,.9);A(knock(210,.16),s+.03,1.)
    A(V.whoosh(.24),h[2]-.17,1.4);A(V.ting(1.4,2300),h[2]+.01,.9);A(V.impact(1.1),h[2],1.3);A(knock(170,.22),h[2]+.02,1.2);A(knock(130,.25),o(103.36),1.0);A(knock(240,.10),o(103.40),.6)
    for t in(104.05,104.42):A(tone(260,240,.05),o(t),.08)                                              # nobody left, nobody right
    A(game(5,2.25,2.82,fo=.08),o(402.25),1.6)
    for k in range(10):A(poof(.20,30+k),o(402.60)+k*.045,.46)
    A(V.impact(.8),o(104.93),1.0);t=o(105.38)
    for k in range(4):A(knock(520-60*k,.05),t+k*.016,.6)                                              # ten necks at once
    A(tone(230,170,.32),o(105.90),.17);A(V.taiko(.8,50),o(105.60),1.1)
    A(V.whoosh(1.1),q3+.05,.8)
    for k in range(9):A(V.taiko(.25,64+4*k),q3+.10+1.18*(k/9)**.72,.35+.07*k)                              # the drums climb
    A(V.whoosh(.35),h[3]-.33,1.5);A(V.impact(1.9),h[3],2.0);A(V.taiko(1.2,42),h[3],1.6);A(poof(1.3,4),h[3]+.02,1.3);A(V.zap(.2),h[3]+.03,.5);A(game(6,3.17,3.75,fo=.2),h[3],1.5)
    for k in range(7):A(V.impact(.35+.05*k),h[3]+.02+.028*k,.5)
    A(V.whoosh(.35),o(208.90)-.34,1.0);A(V.ting(1.5,1900),o(208.90),1.2);A(knock(150,.2),o(208.90),1.3);A(V.impact(.8),o(208.90),1.2)
    for t in(209.30,209.62,209.94):A(knock(120,.08),o(t),.5)                                            # his steps
    for k in range(5):A(poof(.16,50+k),o(209.62)+k*.11,.3)
    u=o(210.12);A(V.ting(1.2,2500),u,1.0);A(V.whoosh(.25),u,.9);A(V.taiko(.9,48),u+.16,1.2)
    for k,f in enumerate((293.7,349.2,440.,587.3)):A(pluck(f*2,1.0,.999),u+.18+.05*k,.40)
    A(V.whoosh(.3),E.end-1.42,.4);A(V.impact(.9),E.end-1.33,.7);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,'hits',[round(h,2) for h,_ in E.hits],'cuts',[round(b,2) for a,b,g in E.map])
    if OUT=='still':E.stills([float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(0,E.end,.235)),'ed_s.jpg',12)
    else:sound('s.wav');sys.exit(E.export('s.wav',OUT))
