"""Clip: DON'T BREAK HER WALL."""
from edkit import *
OUT=sys.argv[1];HOT=(255,88,66)
E=Edit([('b4.mp4',1.46,-1),('b5.mp4',-8.30,9.4)],0,[(.05,2.66,1.08),(2.74,3.92,1.12),(3.99,4.43,1),('hold',4.43,.12),(4.43,5.92,1),(5.99,6.33,.95),('hold',6.33,.06),(6.33,7.01,1),('hold',7.01,.06),(7.01,7.52,1.1),(7.64,8.13,.85),('hold',8.13,.13),(8.13,8.37,.8),('hold',8.37,.05),(8.37,9.36,.9),(9.45,10.96,1),(11.04,12.26,1),(12.34,14.46,1),(14.54,18.75,1.05)])
o=E.out;E.hits=[(o(6.331),.7),(o(7.011),.7),(o(8.131),1.2),(o(8.371),1.7)]
E.cuts=[o(x) for x in(2.74,3.99,5.99,7.64,9.45,11.04,12.34,14.54)]
c=lambda rows,a,b,cy,**k:E.cap(rows,a,b,cy,col=HOT,**k)
c(["*DON'T* BREAK",'HER *WALL.*'],0,o(2.659),284,size=150,big=168)
c(['*TOO* *CLOSE.*'],o(4.62),o(5.919),330,size=180,big=180)
c(['HERE THE WALLS','*BREAK.*'],o(8.72),o(10.40),330,size=132,big=214)
c(['*RUN.*'],o(12.40),o(13.95),330,size=230,big=250)
c(['*FIGHT* HER','OR *FIX* IT?'],o(15.30),E.end+1,248,size=122,big=134)
E.bub('I just painted it!',o(1.0),o(2.655),540,606,size=66);E.bub('MY. WALL.',o(11.24),o(12.255),540,250,size=104)
E.cta='SOON ON ROBLOX'
def sound(path):
    A=Track(E.end,3);bpm=120;st=60/bpm/2;K1,W=E.hits[2][0],E.hits[3][0]
    hush=[(o(3.99),o(5.99)),(W+.02,o(12.34)),(o(14.40),E.end+1)];A.beat(bpm,.36,hush)
    D=[164.8,196.,220.,246.9,293.7,329.6,392.,440.,493.9];M=[2,4,5,4,2,1,2,-1,3,5,6,5,3,2,3,-1]
    for k in range(int(E.end/st)):
        t=k*st;run=o(12.34)<=t<o(14.40);tea=t>=o(14.54)
        if any(a-.05<=t<c_ for a,c_ in hush[:2]):continue
        n=M[k%16]
        if n>=0:A(pluck(D[n]*(2 if run else 1),.4),t,.30 if run else .24)
        if k%8==0:A(pluck(D[(0,1,3,2)[(k//8)%4]]/2,1.1,.998),t,.32)
        if tea and k%4==2:A(V.taiko(.12,220),t,.16)
    for t in(.25,.75,1.25,1.75,2.2):A(poof(.22,int(t*40)),t,.20)                   # her broom
    A(V.whoosh(.3),o(3.0),.35);A(knock(180,.1),o(3.35),.5);A(knock(180,.1),o(3.5),.5)
    A(V.whoosh(.26),o(4.2),1.);A(V.ting(1.2,2600),o(4.431),.55);A(V.heartbeat(.16),o(4.75),.8);A(V.heartbeat(.16),o(5.25),.8);A(tone(760,520,.16),o(5.05),.10);A(knock(900,.08),o(5.62),.4)
    for h in(6.331,7.011):A(V.whoosh(.24),o(h)-.22,.7);A(V.impact(.7),o(h),.95)
    A(V.whoosh(.42),K1-.40,.9);A(V.impact(1.1),K1,1.3);A(V.whoosh(.2),K1+.13,.8);A(V.impact(1.5),W,1.6);A(V.taiko(.9,46),W,1.2);A(poof(1.1,5),W+.02,1.3)
    r=np.random.RandomState(6)
    for k in range(16):A(knock(r.uniform(170,420),.1),W+.25+k*.055+r.rand()*.03,.5*(1-k/22))
    for k in range(7):A(knock(240+30*(k%2),.07),o(9.55)+k*.185,.26)                 # his legs going
    A(knock(300,.12),o(10.55),.55);A(knock(260,.1),o(10.66),.3)
    A(tone(1900,1300,.10),o(9.75),.03)
    q=o(11.16);n=int(V.SR*1.05);x=np.arange(n)/V.SR;tr=(np.sin(2*np.pi*98*x)+.6*np.sin(2*np.pi*147*x)+.5*np.sin(2*np.pi*104*x))*(.6+.4*np.sin(2*np.pi*13*x))*np.clip(x/.8,0,1)*np.clip((1.05-x)/.05,0,1);A(tr,q,.30);A(V.impact(.9),q,1.0)
    A(V.whoosh(.3),o(12.34)-.2,.8)
    for k in range(17):A(V.taiko(.12,190 if k%2 else 150),o(12.38)+k*.122,.42)
    for k in range(4):A(V.whoosh(.2),o(12.6)+k*.45,.45)
    for t in(14.9,15.4,15.9,16.2,16.45,16.6,16.75,16.9,17.05,17.2,17.35,17.7,18.2):A(poof(.16,int(t*10)),o(t),.22)      # brushes
    A(V.ting(.35,3300),o(15.2),.18);A(tone(420,300,.2),o(16.35),.10)
    A(V.whoosh(.3),E.end-1.4,.35);A(V.impact(.8),E.end-1.32,.6);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,[round(h,2) for h,_ in E.hits])
    if OUT=='still':E.stills([float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(.1,E.end,.5)),'ed_b.jpg')
    else:sound('b.wav');sys.exit(E.export('b.wav',OUT))
