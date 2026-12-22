"""Clip: WATCH THE NUMBER, real duels. Scene time = 100 * take + time in the take's file."""
from edkit import *
import wave
OUT=sys.argv[1];FIRE,CLONE,GO=(255,122,48),(120,226,240),(255,214,40)
a,b,c3,d,q=100,200,300,400,500
E=Edit([(f'r{k}.mp4',-100*k,100*k) for k in range(1,6)],0,[
 (a+2.98,a+3.33,1),('hold',a+3.33,.08),(a+3.33,a+3.52,1),(a+3.52,a+4.56,2.0),(a+4.56,a+4.70,1),('hold',a+4.70,.08),(a+4.70,a+5.06,1),(a+5.36,a+6.00,1),
 (b+2.74,b+2.97,1),('hold',b+2.97,.07),(b+2.97,b+3.14,1),(b+3.14,b+3.50,2.1),(b+3.50,b+3.90,1.05),(b+3.90,b+4.97,1),('hold',b+4.97,.09),(b+4.97,b+5.90,1.3),(b+5.90,b+6.52,1),
 (c3+3.02,c3+3.92,1.1),(c3+3.92,c3+4.78,1.45),(c3+4.78,c3+5.86,1),('hold',c3+5.86,.13),(c3+5.86,c3+6.56,1.05),
 (d+2.72,d+2.90,1),('hold',d+2.90,.05),(d+2.90,d+3.26,1),('hold',d+3.26,.05),(d+3.26,d+3.60,1),('hold',d+3.60,.07),(d+3.60,d+4.16,1),(d+4.16,d+4.66,2.2),(d+4.66,d+5.02,1),(d+5.02,d+5.56,1.5),(d+5.56,d+5.84,1),('hold',d+5.84,.06),(d+5.84,d+6.10,1),(d+6.10,d+6.66,1),(d+6.66,d+6.88,.9),('hold',d+6.88,.14),(d+6.88,d+7.34,1),(d+7.96,d+8.86,1),
 (q+1.55,q+5.05,1.08)])
o=E.out;at=lambda t:next(x[0] for x in E.map if x[2][0]=='hold' and x[2][1]==t)
E.hits=[(at(a+3.33),1.),(at(a+4.70),1.3),(at(b+4.97),1.5),(at(c3+5.86),1.3),(at(d+6.88),1.7)]
E.cuts=[o(x) for x in(a+5.36,b+2.74,c3+3.02,d+2.72,d+7.96,q+1.55)]
c=E.cap
c(['WATCH THE *NUMBER.*'],0,o(a+5.05),176,size=112,big=140)
c(['*WIRE.*'],o(b+4.12),at(b+4.97),240,size=190,big=210,col=(236,240,250))
c(['*FIRE.*'],at(b+4.97),o(b+6.519),240,size=190,big=230,col=FIRE)
c(['*CLONES.*'],o(c3+3.40),o(c3+4.86),240,size=180,big=200,col=CLONE)
c(['ONE LEFT.'],o(d+2.74),o(d+3.76),230,size=190,big=200)
c(['*WRONG* *GUY.*'],o(d+3.80),o(d+4.98),230,size=160,big=170,col=(255,196,64))
c(['NOW THEY *ALL*','WANT IT.'],o(q+1.60),o(q+2.86),236,size=128,big=150,col=GO)
c(['COULD YOU','STAY *#1?*'],o(q+2.98),E.end+1,240,size=140,big=196,col=GO)
E.cta='SOON ON ROBLOX'
RISE=[(a+5.50,1),(b+6.12,2),(c3+6.25,3),(d+8.12,4)]
def game(k,t0,t1,fi=.006,fo=.05,hp=110):                                          # the fight's own sound
    w=wave.open(f'rg{k}.wav');x=np.frombuffer(w.readframes(w.getnframes()),np.int16)/32768;x=x[max(0,int(t0*V.SR)):int(t1*V.SR)].copy()
    X=np.fft.rfft(x);fr=np.fft.rfftfreq(len(x),1/V.SR);X*=np.clip((fr-hp*.5)/(hp*.5),0,1);x=np.fft.irfft(X,len(x));n,m=int(fi*V.SR),int(fo*V.SR);x[:n]*=np.linspace(0,1,n);x[-m:]*=np.linspace(1,0,m);return x
def sound(path):
    A=Track(E.end,5);bpm=138;st=60/bpm/4;h=[t for t,_ in E.hits]
    hush=[(h[4]-.55,h[4]+.02),(o(q+2.90),o(q+3.34))];A.beat(bpm,.40,hush)
    D=[146.8,164.8,196.,220.,246.9,293.7,329.6,392.,440.];M=[0,-1,3,-1,5,-1,4,3,0,-1,2,3,-1,5,6,-1]
    for k in range(int(E.end/st)):
        t=k*st
        if any(u-.05<=t<v for u,v in hush):continue
        up=sum(t>=o(s) for s,_ in RISE);n=M[k%16]
        if n>=0:A(pluck(D[min(8,n+(0,0,1,2,2)[up])]*(2 if up>=2 else 1),.32),t,.22)
        if k%8==0:A(pluck(D[(0,2,3,1)[(k//8)%4]]/2,.9,.998),t,.28)
    for k,t0,t1,g in((1,3.02,4.02,1.5),(1,4.58,5.30,2.6),(2,2.99,3.50,1.5),(2,3.50,3.95,1.2),(2,4.10,4.60,2.0),(2,4.90,6.40,2.2),(3,3.40,4.10,1.1),(3,4.78,5.70,1.6),(3,5.80,6.50,1.3),(4,2.90,3.22,1.4),(4,3.40,3.86,1.4),(4,3.84,4.20,1.6),(4,4.78,5.10,1.8),(4,5.52,6.10,1.35),(4,6.80,7.60,2.4)):
        A(game(k,t0,t1,fo=.12),max(0,o(100*k+t0-.03) if t0<9 else 0),g)
    A(V.whoosh(.3),max(0,h[0]-.28),.9);A(V.impact(.9),h[0],1.1);A(V.whoosh(.5),h[0]+.2,.6);A(V.impact(1.3),h[1],1.3);A(poof(.9,5),h[1]+.02,1.0)
    r=np.random.RandomState(6)
    for k in range(8):A(knock(r.uniform(170,420),.1),h[1]+.12+k*.05+r.rand()*.03,.38*(1-k/12))
    p=at(b+2.97);A(V.ting(1.0,2900),p,.75);A(V.impact(.5),p,.6);A(V.whoosh(.2),o(b+4.05),.7);A(V.zap(.12),o(b+4.12),.35)
    A(V.impact(1.6),h[2],1.7);A(poof(1.3,4),h[2],1.4);A(V.taiko(.9,46),h[2],1.2)
    for k in range(8):A(poof(.16,30+k),o(c3+3.30)+k*.05,.34)
    A(V.whoosh(.35),o(c3+5.0),.9);A(V.impact(.7),o(c3+5.07),.8);A(V.whoosh(.3),h[3]-.28,.9);A(V.impact(1.4),h[3],1.5);A(V.taiko(.8,50),h[3],1.1)
    for t in(d+2.90,d+3.26,d+3.60):A(V.impact(.45),at(t),.8);A(V.taiko(.3,95),at(t),.6)
    s=o(d+3.76);A(poof(.4,9),s,.9);A(knock(210,.16),s+.04,.9);A(tone(520,340,.16),s+.30,.09);A(V.whoosh(.24),o(d+4.68),.9)
    A(V.impact(.5),o(d+5.62),.8);A(V.impact(.8),at(d+5.84),1.);A(V.whoosh(.4),o(d+6.12),.8);A(V.whoosh(.4),h[4]-.38,1.2);A(V.impact(1.7),h[4],1.8);A(V.taiko(1.,44),h[4],1.4);A(poof(1.1,4),h[4]+.02,1.1)
    for s,k in RISE:
        u=o(s);A(V.ting(1.0,1500+260*k),u,.60);A(tone(392*2**(k*2/12),784*2**(k*2/12),.14),u-.02,.10)
    u=o(d+8.12)
    for k,f in enumerate((293.7,370.,440.,587.3)):A(pluck(f*2,1.0,.999),u+.03*k,.5)
    A(V.impact(.9),u,.7);A(V.taiko(.8,52),o(q+1.55),1.0)
    for k in range(8):A(V.taiko(.14,170 if k%2 else 140),o(q+1.7)+k*.12,.28)
    A(tone(300,190,.28),o(q+2.96),.16);A(tone(880,560,.18),o(q+3.2),.07);A(V.ting(.4,3300),o(q+3.22),.20)
    A(V.whoosh(.3),E.end-1.42,.4);A(V.impact(.9),E.end-1.33,.8);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,[round(h,2) for h,_ in E.hits],'cuts',[round(x,2) for x in E.cuts],'rise',[round(o(s),2) for s,_ in RISE])
    if OUT=='still':E.stills([float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(0,E.end,.3)),'ed_r.jpg',12)
    else:sound('r.wav');sys.exit(E.export('r.wav',OUT))
