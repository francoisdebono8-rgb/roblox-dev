"""Clip: DON'T LOOK DOWN."""
from edkit import *
OUT=sys.argv[1];S5=float(os.environ.get('S5','1.41'))
E=Edit([('c5.mp4',S5,-1),('c4.mp4',-8.64,9.75)],0,[(.05,2.36,1.02),(2.44,3.71,1),(3.79,4.96,1),(5.03,6.38,1),(6.46,6.9,1),(6.9,7.4,.72),(7.4,7.91,1),(7.99,8.5,1),(8.5,8.85,.7),(8.85,9.55,1.1),(9.79,11.18,1),(11.24,11.47,1),('hold',11.47,.09),(11.47,12.31,.92),(12.39,13.10,1),('hold',13.10,.09),(13.10,14.26,1),(14.34,18.5,1.05)])
o=E.out;SPL,LINE=o(11.471),o(13.101);GO=o(5.03);TIME=round(LINE-GO,1)
E.hits=[(SPL,1.2),(LINE,.8)];E.cuts=[o(x) for x in(2.44,3.79,5.03,6.46,7.99,9.79,11.24,12.39,14.34)]
E.cap(["DON'T LOOK",'*DOWN.*'],0,o(2.359),1330,size=158,big=250)
for k,n in enumerate('321'):E.cap([f'*{n}*'],o(3.80)+k*.385,min(GO,o(3.80)+(k+1)*.385),420,size=330,big=330)
E.cap(['*GO!*'],GO,GO+.55,1500,size=260,big=260)
E.cap(['HE *CHEATS.*'],o(8.28),o(9.35),1450,size=150,big=170)
E.cap(['*NOPE.*'],SPL+.16,o(12.309),432,size=165,big=165)
E.cap(['CAN *YOU*',f'BEAT *{TIME}s?*'],o(16.45),E.end+1,236,size=122,big=140)
E.bub('Loser pays.',o(2.62),o(3.709),430,430);E.bub('I win! I w—',o(9.98),o(11.179),560,250,size=80);E.bub('Best of three?',o(14.72),o(16.35),330,420,size=70)
E.cta='SOON ON ROBLOX'
def clock(v,col):
    k=('clk',v,col)
    if k not in CACHE:
        f=K.font('title',104);L=Image.new('RGBA',(330,140),(0,0,0,0));d=ImageDraw.Draw(L);d.rounded_rectangle((0,0,329,139),44,fill=INK+(225,));q=d.textbbox((0,0),v,font=f);d.text((165-(q[0]+q[2])/2,68-(q[1]+q[3])/2),v,font=f,fill=col+(255,));CACHE[k]=L
    return CACHE[k]
def extra(f,sc,t):
    if GO<=t<o(14.259):
        done=t>=LINE;v=TIME if done else t-GO;u=t-LINE;z=1+(.35*math.exp(-u*7) if done else 0)
        im=scaled(('clk',f'{v:.1f}',done),clock(f'{v:.1f}s',GOLD if done else CREAM),round(z*(1.2 if done else 1),2));over(f,im,(W-im.width)//2,(250 if not(9.79<=sc<11.24) else 1610)-im.height//2)
    return f
E.extra=extra
def splash(seed=1,dur=.9):
    n=int(V.SR*dur);r=np.random.RandomState(seed).randn(n);q=np.arange(n)/V.SR;lo=np.convolve(r,np.ones(40)/40,'same')*5;return (r*.5*np.exp(-q*9)+lo*np.exp(-q*5))*np.minimum(1,q/.006)
def sound(path):
    A=Track(E.end,4);bpm=144;st=60/bpm/2;hush=[(0,GO),(SPL-.22,o(12.39)),(o(14.34),E.end+1)];A.beat(bpm,.40,hush)
    D=[146.8,174.6,196.,220.,261.6,293.7,349.2,392.,440.];M=[0,3,5,3,6,5,3,5,0,3,5,7,6,5,3,1]
    for k in range(int(E.end/st)):
        t=k*st
        if GO<=t<SPL-.25 or o(12.39)<=t<o(14.3):A(pluck(D[M[k%16]]*2,.32),t,.28);k%8 or A(pluck(D[(0,3,1,2)[(k//8)%4]]/2,.9,.998),t,.34)
        elif t>=o(14.34) and k%2==0:A(pluck(D[(5,3,2,3,5,6,5,3)[(k//2)%8]],.5),t,.24);k%8 or A(pluck(D[(0,2)[(k//8)%2]]/2,1.1,.998),t,.32)
    r=np.random.RandomState(3).randn(A.n);w=np.convolve(r,np.ones(60)/60,'same')*4;g=np.clip(1-(A.q-o(2.36))/.1,0,1)*(.6+.4*np.sin(A.q*2.3));g+=np.clip((A.q-o(6.46))/.15,0,1)*np.clip((o(7.91)-A.q)/.12,0,1)*1.8;A.b+=w*g*.11
    A(V.impact(.8),.0,.6)
    for t in(.55,1.0,1.45,1.9):A(V.heartbeat(.15),t,.9)
    for t in(.5,.62,.8):A(knock(520+t*200,.07),t,.22)
    for u in(0,.60,1.2):A(V.ting(.3,2500),o(2.55)+u*.6,.22)
    for k in range(3):A(tone(440,440,.14),o(3.80)+k*.385,.30);A(V.taiko(.3,70),o(3.80)+k*.385,.7)
    A(tone(880,880,.34),GO,.34);A(V.impact(.9),GO,1.0);A(V.whoosh(.4),GO,.6)
    for k in range(12):A(V.taiko(.09,200 if k%2 else 170),GO+.06+k*.108,.32)
    A(V.whoosh(.5),o(6.46),.9);A(V.whoosh(.35),o(7.0),.6);A(V.impact(.5),o(7.80),.6);A(V.impact(.5),o(8.12),.6)
    n=int(V.SR*1.0);q=np.arange(n)/V.SR;rm=np.convolve(np.random.RandomState(8).randn(n),np.ones(90)/90,'same')*7*(.6+.4*np.sin(2*np.pi*9*q))*np.clip(q/.1,0,1)*np.clip((1-q)/.3,0,1);A(rm,o(8.28),.30);A(V.whoosh(.35),o(8.46),.7)
    for t in(8.9,9.05,9.2,9.35):A(V.taiko(.09,190),o(t),.3)
    for k in range(7):A(tone(520+70*(k%2),640+70*(k%2),.09),o(9.85)+k*.18,.12);A(V.taiko(.1,210),o(9.85)+k*.18,.3)
    A(tone(700,240,.24),o(11.24),.20);A(splash(1,1.1),SPL,1.0);A(V.impact(1.),SPL,.9)
    for k in range(7):A(tone(700+90*((k*5)%4),1150+90*((k*3)%4),.05),SPL+.32+k*.09,.10)
    A(V.impact(.9),LINE,.9)
    for k,f in enumerate((392.,493.9,587.3,784.)):A(pluck(f,.7,.998),LINE+.02+k*.08,.46)
    for k in range(11):A(V.ting(.35,2300+(k*370)%1500),LINE+.18+k*.075,.22)
    for k in range(6):A(tone(900,1300,.045),o(14.64)+k*.67,.08)
    for u in range(5):A(V.ting(.3,2500),o(14.5)+u*.68,.16)
    A(tone(300,240,.12),o(15.95),.14);A(tone(300,220,.16),o(16.15),.14)
    A(V.whoosh(.3),E.end-1.4,.35);A(V.impact(.8),E.end-1.32,.6);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,[round(h,2) for h,_ in E.hits],'race',TIME)
    if OUT=='still':E.stills([float(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(np.arange(.1,E.end,.46)),'ed_c.jpg')
    else:sound('c.wav');sys.exit(E.export('c.wav',OUT))
