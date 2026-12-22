"""Clip: WATCH THE NUMBER. One duel, one power, one place higher. Then everybody wants the place."""
from edkit import *
import wave
OUT=sys.argv[1];FIRE,EARTH,BOLT,GO=(255,122,48),(222,160,88),(150,220,255),(255,214,40)
E=Edit([('e1.mp4',1.27,-1),('e2.mp4',-1.30,2.955),('e3.mp4',-5.13,6.62),('e4.mp4',-9.98,11.36)],0,
 [(.25,.665,1),('hold',.665,.07),(.665,.90,1),('hold',.90,.10),(.90,1.50,1.05),(1.80,2.74,1),
  (3.02,3.87,1.02),('hold',3.87,.07),(3.87,4.66,1),(4.86,5.42,1),('hold',5.42,.09),(5.42,6.50,1.08),
  (6.68,7.52,1.05),(7.76,8.07,1),('hold',8.07,.05),(8.07,8.57,1),('hold',8.57,.08),(8.57,9.07,1),('hold',9.07,.07),(9.07,9.49,1),
  (9.60,10.12,1),(10.12,10.36,.62),(10.36,10.645,1),('hold',10.645,.14),(10.645,11.28,.95),(11.42,12.64,1.02),(12.76,16.30,1.10)])
o=E.out;H=[(.665,1.0),(.90,1.5),(3.87,1.0),(5.42,1.3),(8.07,.5),(8.57,1.0),(9.07,.9),(10.645,1.9)]
E.hits=[(b0,a) for (t,a) in H for b0 in [next(x[0] for x in E.map if x[2][0]=='hold' and x[2][1]==t)]]
E.cuts=[o(x) for x in(1.80,3.02,4.86,6.68,7.76,9.60,11.42,12.76)]
c=E.cap
c(['WATCH THE *NUMBER.*'],0,o(1.499),176,size=112,big=140)
c(['*FIRE.*'],o(1.80),o(2.739),250,size=190,big=210,col=FIRE)
c(['*EARTH.*'],E.hits[2][0],o(4.659),250,size=190,big=210,col=EARTH)
c(['*LIGHTNING.*'],E.hits[3][0],o(6.499),250,size=170,big=190,col=BOLT)
c(['ONE LEFT.'],o(6.70),o(7.519),250,size=190,big=200)
c(['NOW THEY *ALL*','WANT IT.'],o(12.80),o(13.98),236,size=128,big=150,col=GO)
c(['COULD YOU','STAY *#1?*'],o(14.12),E.end+1,240,size=140,big=196,col=GO)
E.bub('Huh?',o(10.13),o(10.43),650,560,size=84)
E.cta='SOON ON ROBLOX'
RISE=[(2.05,1),(4.25,2),(6.05,3),(11.65,4)]                                       # the number changes
def flash(f,sc,t):                                                                # a light ring where the number changes
    for s,k in RISE:
        u=t-o(s)
        if 0<=u<.30:
            q=f.copy();r=int(90+900*(1-(1-u/.30)**2));x,y={1:(478,498),2:(842,490),3:(836,560),4:(560,300)}[k]
            cv2.circle(q,(x,y),r,(120,235,255) if k==4 else (255,255,255),int(26*(1-u/.30))+2,cv2.LINE_AA);a=.75*(1-u/.30);f=cv2.addWeighted(q,a,f,1-a,0)
    return f
E.extra=flash
def game(i,s0,a,b,fo=.25,hp=120):                                                 # the real sound of the game around a power
    w=wave.open(f'g{i}.wav');x=np.frombuffer(w.readframes(w.getnframes()),np.int16)/32768;x=x[int((a+s0)*V.SR):int((b+s0)*V.SR)].copy()
    X=np.fft.rfft(x);fr=np.fft.rfftfreq(len(x),1/V.SR);X*=np.clip((fr-hp*.5)/(hp*.5),0,1);x=np.fft.irfft(X,len(x));n,m=int(.012*V.SR),int(fo*V.SR);x[:n]*=np.linspace(0,1,n);x[-m:]*=np.linspace(1,0,m)**2;return x
def sound(path):
    A=Track(E.end,5);bpm=132;st=60/bpm/4;h=[t for t,_ in E.hits]
    hush=[(h[7]-.62,h[7]+.02),(o(14.02),o(14.62))];A.beat(bpm,.46,hush)
    D=[146.8,164.8,196.,220.,246.9,293.7,329.6,392.,440.];M=[0,-1,3,-1,5,-1,4,3,0,-1,2,3,-1,5,6,-1]
    for k in range(int(E.end/st)):                                                # plucked line, one step higher at every place won
        t=k*st
        if any(a-.05<=t<b for a,b in hush):continue
        up=sum(t>=o(s) for s,_ in RISE);n=M[k%16]
        if n>=0:A(pluck(D[min(8,n+(0,0,1,2,2)[up])]*(2 if up>=2 else 1),.32),t,.26)
        if k%8==0:A(pluck(D[(0,2,3,1)[(k//8)%4]]/2,.9,.998),t,.30)
    A(V.whoosh(.36),h[0]-.34,1.0);A(V.impact(.8),h[0],1.1);A(V.whoosh(.2),h[0]+.10,.7);A(V.impact(1.4),h[1],1.5);A(V.taiko(.8,50),h[1],1.);A(poof(.9,5),h[1]+.02,1.1);A(game(1,1.27,.93,1.6),h[1],2.2)
    r=np.random.RandomState(6)
    for k in range(9):A(knock(r.uniform(170,420),.1),h[1]+.22+k*.05+r.rand()*.03,.4*(1-k/13))
    e0=o(3.35);A(V.whoosh(.22),e0-.24,.7);A(V.taiko(.7,58),e0,1.3)
    for k,d in enumerate((.04,.20,.36)):A(V.impact(.5),o(3.35+d),.62+.12*k);A(V.taiko(.4,70+12*k),o(3.35+d),.8)
    A(V.impact(1.2),h[2],1.2);A(poof(.7,8),h[2],.8);A(V.whoosh(.5),h[2]+.05,.7);A(game(2,-1.30,3.95,4.5),h[2],1.5)
    A(V.whoosh(.24),o(5.22)-.05,1.);A(V.zap(.55),h[3],.85);A(V.impact(.9),h[3],1.0);A(V.zap(.4),h[3]+.30,.55);A(game(2,-1.30,5.86,6.62),h[3],1.15);A(V.taiko(.3,90),o(6.02),.7)
    A(V.taiko(.7,56),o(6.68),1.0);A(V.heartbeat(.16),o(6.95),.6)
    A(V.whoosh(.2),h[4]-.2,.7);A(V.impact(.45),h[4],.8);A(V.whoosh(.24),h[5]-.24,.8);A(V.impact(1.),h[5],1.15);A(poof(.6,3),h[5],.7);A(game(3,-5.13,8.58,9.0),h[5],1.5)
    A(V.whoosh(.4),h[6]-.1,1.1);A(V.impact(.7),h[6],.9);s=o(9.85);A(poof(.5,9),s,1.0);A(knock(210,.16),s+.08,.9);A(knock(180,.12),s+.22,.5)
    A(tone(520,340,.16),o(10.14),.10);A(V.whoosh(.6),h[7]-.55,1.2);A(V.impact(1.7),h[7],1.8);A(V.taiko(1.,44),h[7],1.4);A(poof(1.2,4),h[7]+.02,1.2);A(game(3,-5.13,10.87,11.5),h[7],1.25)
    for k in range(10):A(knock(r.uniform(150,360),.1),h[7]+.3+k*.06+r.rand()*.03,.4*(1-k/14))
    for s,k in RISE:
        q=o(s);A(V.ting(1.0,1500+260*k),q,.62);A(tone(392*2**(k*2/12),784*2**(k*2/12),.14),q-.02,.10)
    q=o(11.65)
    for k,f in enumerate((293.7,370.,440.,587.3)):A(pluck(f*2,1.0,.999),q+.03*k,.5)
    A(V.impact(.9),q,.8)
    A(V.taiko(.8,52),o(12.76),1.0)
    for k in range(9):A(V.taiko(.14,170 if k%2 else 140),o(12.9)+k*.115,.30)
    A(tone(300,190,.28),o(14.10),.16);A(tone(880,560,.18),o(14.42),.07);A(V.ting(.4,3300),o(14.44),.20)
    A(V.whoosh(.3),E.end-1.42,.4);A(V.impact(.9),E.end-1.33,.8);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,[round(h,2) for h,_ in E.hits],'cuts',[round(x,2) for x in E.cuts])
    if OUT=='still':E.stills([float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(0,E.end,.36)),'ed_e.jpg')
    else:sound('e.wav');sys.exit(E.export('e.wav',OUT))
