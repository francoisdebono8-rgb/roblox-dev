"""Clip: FIND THE REAL ONE."""
from edkit import *
SRC,ST,OUT=sys.argv[1],float(sys.argv[2]),sys.argv[3]
E=Edit(SRC,ST,[(.05,2.68,1.05),(2.72,3.98,1.05),(4.02,4.64,1),('hold',4.64,.07),(4.64,5.33,.95),(5.37,5.87,1),('hold',5.87,.07),(5.87,6.68,1),(6.72,7.73,1),(7.77,8.31,.9),('hold',8.31,.10),(8.31,9.33,.95),(9.37,10.98,1),(11.02,12.03,.9),(12.07,12.52,.85),('hold',12.52,.17),(12.52,13.48,.9),(13.52,17.15,1.03)])
o=E.out;E.hits=[(o(4.641),.7),(o(5.871),.7),(o(8.311),1.),(o(12.521),1.6)]
E.cuts=[o(x) for x in(2.72,4.02,5.37,6.72,7.77,9.37,11.02,12.07,13.52)]
E.cap(['FIND THE','*REAL* ONE.'],0,o(2.679),320,size=158,big=196)
E.cap(['1? *NOPE.*'],o(4.72),o(5.329),380,size=186)
E.cap(['2? *NOPE.*'],o(5.95),o(6.679),380,size=186)
E.cap(['3?'],o(7.79),o(8.29),380,size=210)
E.cap(['*NONE*','OF THEM.'],o(8.62),o(10.05),330,size=150,big=214)
E.cap(['*WHICH* *ONE*','DID YOU PICK?'],o(13.95),E.end+1,300,size=132,big=164)
E.bub('Too easy.',o(2.80),o(3.975),540,450);E.bub('Got you.',o(6.86),o(7.72),262,440);E.bub('Psst.',o(11.12),o(11.95),770,520)
E.cta='SOON ON ROBLOX'
def tag(n):
    k=('tag',n)
    if k not in CACHE:
        L=Image.new('RGBA',(720,720),(0,0,0,0));d=ImageDraw.Draw(L);d.ellipse((12,12,707,707),fill=INK+(255,));d.ellipse((58,58,661,661),fill=GOLD+(255,));f=K.font('title',540);q=d.textbbox((0,0),str(n),font=f);d.text((360-(q[0]+q[2])/2,358-(q[1]+q[3])/2),str(n),font=f,fill=INK+(255,));L=L.resize((184,184),Image.LANCZOS);CACHE[k]=K.shadowed(L,radius=8,alpha=.5)
    return CACHE[k]
def extra(f,sc,t):
    if .05<=sc<2.7:                                            # the numbers over their heads
        u=(sc-.05)/2.63;z=1+.10*u*u*(3-2*u)
        for n,x0 in((1,212),(2,540),(3,868)):
            a=t-.12-.13*n if n else 1;a=t+.4-.13*n
            y=1475-(26 if n!=2 else 0);y+=9*math.sin(t*5+n*1.4);im=scaled(('tag',n),tag(n),back(.3+a/.17) if a<.13 else 1);over(f,im,540+(x0-540)*z-im.width/2,960+(y-960)*z-im.height/2)
    return f
E.extra=extra
def sound(path):
    A=Track(E.end);st=60/126/2;hush=[(o(9.37),o(12.07))];A.beat(126,.40,hush)
    D=[146.8,164.8,196.,220.,246.9,293.7,329.6,392.,440.];M=[5,3,2,3,5,7,5,3,6,5,3,2,3,2,1,0]
    for k in range(int(E.end/st)):
        t=k*st
        if any(a-.05<=t<c for a,c in hush):continue
        A(pluck(D[M[k%16]],.4),t,.24)
        if k%8==0:A(pluck(D[(0,2,3,1)[(k//8)%4]]/2,1.1,.998),t,.34)
    for k in range(3):A(V.ting(.4,2100+k*300),.02+k*.13,.42)
    for t in(2.86,3.05,3.4,3.6):A(knock(210,.09),o(t),.55)                      # his knuckles
    for t in(4.1,4.25,4.4,5.4,5.55):A(V.taiko(.12,170),o(t),.4)
    for h in(4.641,5.871,8.311):A(V.whoosh(.28),o(h)-.26,.7);A(V.impact(.7),o(h),.8);A(knock(330),o(h),.9);A(knock(270),o(h)+.09,.5);A(poof(.55,int(h*10)),o(h)+.03,.9)
    A(tone(520,390,.22),o(5.0),.10);A(tone(520,390,.22),o(6.3),.10);A(V.whoosh(.45),o(7.8),.6)
    for k,f in enumerate((392.,370.,349.2,329.6)):A(pluck(f,.7,.998),o(8.75)+k*.17,.36)
    for t in(9.5,9.95,10.4,10.8):A(V.heartbeat(.13),o(t),.7)
    A(V.whoosh(.35,False),o(9.80),.5);A(V.taiko(.2,120),o(10.15),.6)
    for t in(11.14,11.34):A(knock(560,.1),o(t),.7)
    A(tone(330,760,.24),o(11.58),.16)
    A(V.whoosh(.32),o(12.3),.9);h=E.hits[-1][0];A(V.impact(1.3),h,1.5);A(V.taiko(.7,52),h,1.1);A(tone(500,1500,.85,vib=.02),h+.17,.13);A(V.ting(.9,3400),o(13.42),.5)
    for k,f in enumerate((293.7,392.,440.,587.3)):A(pluck(f,.5),o(13.56)+k*.09,.34)
    A(knock(300),o(15.15),.35);A(V.whoosh(.3),E.end-1.4,.4);A(V.impact(.8),E.end-1.32,.7);A.save(path)
if __name__=='__main__':
    print('length %.2f'%E.end,[round(h,2) for h,_ in E.hits])
    if OUT=='still':E.stills([float(x) for x in sys.argv[4].split(',')] if len(sys.argv)>4 else list(np.arange(.1,E.end,.43)),'ed_a.jpg')
    else:sound('a.wav');sys.exit(E.export('a.wav',OUT))
