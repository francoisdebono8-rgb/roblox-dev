#!/usr/bin/env python3
"""CM 21/12: timing board of « This guy just stole your money. » Every figure is
drawn here (an original hooded thief, a plain ninja in the avatar's teal); the
wall run is the real game (take up44, avatar alone). Facts: Server/Thieves."""
import math, os, subprocess, sys
import cairocffi as c
import numpy as np
W, H, FPS = 1080, 1920, 30
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, '/home/claude/roblox-dev/games/ninja-duel/tools/marketing/video')
import series_sound as V
INK=(.07,.06,.08); CREAM=(.95,.91,.82); RED=(.84,.17,.13); GOLD=(1,.78,.2); TEAL=(.08,.55,.62)
NAVY=(.11,.14,.27); SKIN=(.96,.78,.6); COAT=(.36,.26,.2); HOOD=(.2,.17,.2); SCARF=(.82,.55,.12)
# voice line, start, end; *word* = coloured
VO=[("This guy just *STOLE* your *MONEY.*",0.0,1.7),
    ("He drops off a *roof,*",1.8,2.8),("hits you once,",2.8,3.6),("and he's *GONE.*",3.6,4.7),
    ("Normally, that's it.",4.9,5.9),("You're *broke.*",5.9,6.9),
    ("In my game, you *HUNT* him down.",7.1,8.9),
    ("He's hiding somewhere in the village.",9.0,10.8),
    ("So you run *up walls*",10.9,12.0),("until you find him.",12.0,13.2),
    ("And now he's not so *brave.*",13.3,15.3),
    ("You get it all *BACK.*",15.7,17.1),("Plus a *bounty.*",17.1,18.3),
    ("What should happen to him *next?*",18.5,20.6)]
END=20.8
CUTS=[1.7,4.8,7.0,9.0,10.9,13.2,15.6,18.4]
def ease(k): k=max(0,min(1,k)); return 1-(1-k)**3
def back(k): k=max(0,min(1,k)); s=1.9; k-=1; return k*k*((s+1)*k+s)+1
def rgb(x,col,a=1): x.set_source_rgba(*col,a)
def rr(x,X,Y,w,h,r):
    x.new_sub_path(); x.arc(X+w-r,Y+r,r,-math.pi/2,0); x.arc(X+w-r,Y+h-r,r,0,math.pi/2)
    x.arc(X+r,Y+h-r,r,math.pi/2,math.pi); x.arc(X+r,Y+r,r,math.pi,1.5*math.pi); x.close_path()
def fs(x,col,lw=7): rgb(x,col); x.fill_preserve(); rgb(x,INK); x.set_line_width(lw); x.stroke()
def limb(x,X,Y,ang,L,w,col,tip=None):
    x.save(); x.translate(X,Y); x.rotate(math.radians(ang)); rr(x,-w/2,-w*.2,w,L,14); fs(x,col)
    if tip: rr(x,-w/2-3,L-w*.7,w+6,w*.55,10); fs(x,tip)
    x.restore()
def body(x,X,Y,s,who,la=20,ra=-20,ll=8,rl=-8,tilt=0,mood='calm',flip=1):
    """Origin: between the feet's hips; about 420 units tall."""
    thief=who=='thief'; top=COAT if thief else TEAL; leg=HOOD if thief else NAVY; hand=HOOD if thief else SKIN
    x.save(); x.translate(X,Y); x.scale(s*flip,s); x.rotate(math.radians(tilt))
    limb(x,-38,-10,ll,165,58,leg,CREAM if not thief else INK); limb(x,38,-10,rl,165,58,leg,CREAM if not thief else INK)
    limb(x,-86,-178,la,165,50,top,hand)
    rr(x,-80,-195,160,205,20); fs(x,top)
    rr(x,-82,-40,164,34,6); fs(x,SCARF if thief else INK)
    if thief:
        rr(x,18,-120,44,44,6); fs(x,SCARF,5)
    limb(x,86,-178,ra,165,50,top,hand)
    # head
    if thief:
        x.move_to(-86,-205); x.curve_to(-112,-330,-60,-392,6,-404); x.curve_to(70,-388,108,-320,86,-205); x.close_path(); fs(x,HOOD)
        rr(x,-60,-318,120,62,20); fs(x,SKIN,5)
        e=8 if mood!='scared' else 17
        for ex in (-26,26):
            rgb(x,(1,1,1)); x.arc(ex,-286,e+5,0,7); x.fill(); rgb(x,INK); x.arc(ex,-286,e*.6,0,7); x.fill()
        rgb(x,INK); x.set_line_width(9)
        d=12 if mood!='scared' else -10
        x.move_to(-46,-308-d*.4); x.line_to(-10,-308+d*.6); x.move_to(46,-308-d*.4); x.line_to(10,-308+d*.6); x.stroke()
        x.move_to(-98,-252); x.curve_to(-50,-196,50,-196,98,-252); x.line_to(92,-200); x.curve_to(40,-160,-40,-160,-92,-200); x.close_path(); fs(x,SCARF)
        x.move_to(84,-215); x.line_to(165,-190); x.line_to(150,-160); x.line_to(80,-182); x.close_path(); fs(x,SCARF)
    else:
        rr(x,-68,-338,136,138,34); fs(x,SKIN)
        x.move_to(-76,-292); x.line_to(-82,-350); x.line_to(-42,-346); x.line_to(-28,-384); x.line_to(6,-350); x.line_to(44,-380); x.line_to(54,-344); x.line_to(84,-342); x.line_to(76,-292); x.close_path(); fs(x,(.3,.19,.12))
        rr(x,-74,-306,148,26,6); fs(x,(.15,.32,.75),5)
        rgb(x,INK)
        for ex in (-26,26): x.arc(ex,-256,9,0,7); x.fill()
        x.set_line_width(8); 
        if mood=='angry': x.move_to(-46,-278); x.line_to(-12,-268); x.move_to(46,-278); x.line_to(12,-268)
        x.move_to(-18,-222); 
        if mood=='smile': x.curve_to(-8,-208,8,-208,20,-226)
        elif mood=='hurt': x.curve_to(-8,-236,8,-236,18,-220)
        else: x.line_to(18,-222)
        x.stroke()
    x.restore()
def purse(x,X,Y,s,rot=0):
    x.save(); x.translate(X,Y); x.scale(s,s); x.rotate(math.radians(rot))
    x.move_to(-26,-48); x.curve_to(-90,-10,-80,70,0,72); x.curve_to(80,70,90,-10,26,-48); x.close_path(); fs(x,(.62,.4,.2))
    rr(x,-34,-64,68,22,8); fs(x,RED,5); x.arc(0,18,24,0,7); fs(x,GOLD,5); x.restore()
def coin(x,X,Y,r,k):
    x.save(); x.translate(X,Y); x.scale(max(.18,abs(math.cos(k))),1); x.arc(0,0,r,0,7); fs(x,GOLD,5); x.arc(0,0,r*.55,0,7); rgb(x,(.8,.55,.08)); x.set_line_width(4); x.stroke(); x.restore()
def text(x,t,X,Y,size,col,fam='Big Shoulders Display',align=.5,stroke=0,sc=INK):
    x.select_font_face(fam,c.FONT_SLANT_NORMAL,c.FONT_WEIGHT_BOLD); x.set_font_size(size)
    w=x.text_extents(t)[4]; x.move_to(X-w*align,Y); x.text_path(t)
    if stroke: rgb(x,sc); x.set_line_width(stroke); x.set_line_join(c.LINE_JOIN_ROUND); x.stroke_preserve()
    rgb(x,col); x.fill(); return w
def street(x,shift=0,low=0):
    g=c.LinearGradient(0,0,0,1100); g.add_color_stop_rgb(0,.35,.72,.83); g.add_color_stop_rgb(1,.83,.92,.88); x.set_source(g); x.paint()
    hz=1010+low
    for i,(X,w,h,col) in enumerate([(-90,330,640,(.87,.8,.67)),(760,420,720,(.9,.84,.73)),(230,200,360,(.78,.7,.58)),(610,190,410,(.8,.74,.63))]):
        X+=shift*(1.4 if i<2 else .6); x.rectangle(X,hz-h,w,h); fs(x,col,8)
        x.move_to(X-45,hz-h+12); x.line_to(X+w*.16,hz-h-95); x.line_to(X+w*.84,hz-h-95); x.line_to(X+w+45,hz-h+12); x.close_path(); fs(x,(.55,.22,.18),8)
        for r in range(2 if i<2 else 1):
            for q in range(2 if i<2 else 1): x.rectangle(X+w*(.2+.42*q),hz-h+90+230*r,w*.2,110); fs(x,(.3,.24,.24),6)
    x.rectangle(-20,hz,W+40,H); fs(x,(.76,.63,.49),8)
    rgb(x,(.6,.47,.36)); x.set_line_width(5)
    for k in range(-7,8): x.move_to(540+k*46+shift*.5,hz); x.line_to(540+k*330+shift,H)
    for k in range(1,7): y=hz+(k/6)**1.8*(H-hz); x.move_to(0,y); x.line_to(W,y)
    x.stroke()
def rays(x,cx,cy,col,t,a=.5):
    x.save(); x.translate(cx,cy); x.rotate(t*.25); rgb(x,col,a)
    for k in range(18):
        q=k*math.pi/9; x.move_to(0,0); x.line_to(2300*math.cos(q),2300*math.sin(q)); x.line_to(2300*math.cos(q+.17),2300*math.sin(q+.17)); x.close_path()
    x.fill(); x.restore()
def burst(x,X,Y,r,k):
    if not 0<=k<1: return
    x.save(); x.translate(X,Y); R=r*(.55+.6*ease(k))
    for q in range(24):
        rr_=R if q%2==0 else R*.55; a=q*math.pi/12; (x.move_to if q==0 else x.line_to)(rr_*math.cos(a),rr_*math.sin(a))
    x.close_path(); rgb(x,(1,.97,.86),1-k*.8); x.fill_preserve(); rgb(x,RED,1-k*.8); x.set_line_width(14); x.stroke(); x.restore()
def counter(x,v,col=CREAM,pop=0):
    s=1+.18*pop; x.save(); x.translate(540,330); x.scale(s,s); rr(x,-265,-78,530,150,34); rgb(x,INK,.88); x.fill(); coin(x,-195,-3,42,0)
    text(x,f"{v} RYŌ",48,38,112,col); x.restore()
def poster(x,X,Y,s,rot):
    x.save(); x.translate(X,Y); x.scale(s,s); x.rotate(math.radians(rot)); rgb(x,(0,0,0),.3); x.rectangle(-318,-438,660,900); x.fill()
    x.rectangle(-330,-450,660,900); fs(x,(.9,.82,.64),10); text(x,"WANTED",0,-300,190,RED)
    x.save(); x.rectangle(-250,-265,500,470); x.clip_preserve(); rgb(x,(.76,.66,.48)); x.paint(); body(x,0,520,1.45,'thief',30,-30); x.restore()
    x.rectangle(-250,-265,500,470); rgb(x,INK); x.set_line_width(9); x.stroke()
    text(x,"HE HAS YOUR RYŌ",0,310,92,INK); text(x,"BOUNTY: 30",0,405,82,RED); x.restore()
def scene(x,t):
    if t<1.7:
        street(x,-t*50); body(x,215,1330,.62,'av',95,-110,70,40,-62,'hurt')
        k=t; b=math.sin(t*17); s=1.75+.28*k
        purse(x,850-20*b,1010+22*b,1.9,10*b)
        body(x,560+16*b,1560+26*abs(b),s,'thief',150+14*b,-62,38*b,-38*b,6*b,'calm')
        for q in range(12):
            a=(t*1.15+q/12)%1; coin(x,840-(q%5)*150*a-40*a+(q%3)*70,1000-430*math.sin(a*2.6)+620*a*a,30+(q%3)*8,t*11+q)
    elif t<4.8:
        u=t-1.7; street(x,0)
        if u<.95:
            x.save(); x.translate(0,-0); body(x,430,1500,1.0,'av',14*math.sin(u*9),-14*math.sin(u*9),18*math.sin(u*9),-18*math.sin(u*9),0,'smile'); x.restore()
            k=min(1,u/.9); body(x,950-250*k,330+1130*k*k,.95,'thief',150,-150,35,-20,-18+18*k)
        elif u<1.55:
            v=u-.95; body(x,700-40*ease(v*5),1470,1.05,'thief',80,-20,24,-24,-12,flip=1); k=ease(v*2); body(x,400-190*k,1490-170*math.sin(k*3),1.0,'av',120,-140,50,20,-70*k,'hurt'); burst(x,470,1230,310,v/.45)
        else:
            v=u-1.55; body(x,250,1560,1.0,'av',110,-120,80,55,-82,'hurt'); k=v/1.5; body(x,700+170*k,1440-1350*k*k-120*k,.95-.35*k,'thief',160,-60,40,-40,10); purse(x,800+170*k,1200-1350*k*k-120*k,.9-.3*k)
        n=300 if u<1.0 else 300-int(60*min(1,(u-1.0)/.5)); counter(x,n,CREAM if u<1.0 else (1,.45,.38),max(0,1-abs(u-1.25)*3))
    elif t<7.0:
        u=t-4.8; rgb(x,(.24,.25,.32)); x.paint(); rgb(x,(.17,.17,.23)); x.rectangle(0,1300,W,700); x.fill()
        z=1.75+.07*u; body(x,540,1690,z,'av',12,-12,4,-4,0,'hurt'); counter(x,240,(1,.45,.38))
        rgb(x,(.6,.68,.8),.4); x.set_line_width(4)
        for q in range(60): X=(q*197)%1150; Y=(q*311+t*1700)%2050-60; x.move_to(X,Y); x.line_to(X-14,Y+70)
        x.stroke()
    elif t<9.0:
        u=t-7.0; rgb(x,RED); x.paint(); rays(x,540,800,(.6,.08,.08),t,.8); k=back(u/.32); j=9*math.exp(-u*7)*math.sin(u*70)
        poster(x,540+j,800,2.1-1.0*k+.03*u,-14+10*k)
    elif t<10.9:
        u=t-9.0; rgb(x,(.86,.78,.61)); x.paint(); rng=np.random.RandomState(4)
        x.save(); x.translate(540,860); z=1+.16*u; x.scale(z,z); x.translate(-540,-860)
        rgb(x,(.74,.63,.45)); x.set_line_width(70); x.move_to(-60,560); x.curve_to(400,700,420,1100,1160,1220); x.move_to(260,100); x.curve_to(420,700,720,800,680,1900); x.stroke()
        for q in range(34):
            X,Y=rng.randint(20,1000),rng.randint(140,1650); w=rng.randint(70,130); x.rectangle(X,Y,w,w*.7); fs(x,[(.6,.27,.2),(.45,.35,.3),(.7,.52,.3)][q%3],6)
        p=.5+.5*math.sin(t*9); x.arc(745,1010,115+14*p,0,7); rgb(x,RED); x.set_line_width(20); x.stroke(); text(x,"?",745,1072,190,RED,stroke=18,sc=CREAM); x.restore()
    elif t<13.2:
        i=min(68,int((t-10.9)*FPS)); return i+1
    elif t<15.6:
        u=t-13.2; street(x,60); hits=[.75,1.2,1.65]; rec=sum(math.exp(-(u-h)*7) for h in hits if u>=h); jab=max([1-abs(u-h)/.14 for h in hits]+[0]); jab=max(0,jab)
        body(x,330+70*jab,1540,1.18,'av',-60 if jab<.2 else -92,-95 if jab>.2 else -50,16,-22,7*jab,'angry')
        fly=max(0,u-1.7); body(x,790+90*rec*.5+330*fly,1530-520*fly+430*fly*fly,1.12,'thief',40+60*rec,-40-60*rec,14,-14,10*rec+110*fly,'scared' if u<.7 or rec>.1 else 'calm')
        for h in hits: burst(x,640,1240,230+80*(h>1.5),(u-h)/.3)
    elif t<18.4:
        u=t-15.6; rgb(x,(.98,.72,.16)); x.paint(); rays(x,540,900,(1,.86,.42),t,.9); body(x,540,1620,1.5,'av',165+6*math.sin(t*10),-20,8,-8,0,'smile'); purse(x,390,880+10*math.sin(t*10),1.7,6*math.sin(t*10))
        v=240+int(60*min(1,max(0,u-.2)/.9)) if u<1.5 else 300+int(30*min(1,(u-1.5)/.5)); counter(x,v,GOLD,max(0,1-abs(u-1.6)*4))
        for q in range(14): a=(t*.8+q/14)%1; coin(x,(q*173)%1040+20,-60+2050*a,28+(q%3)*8,t*8+q)
    else:
        u=t-18.4; street(x,-40+u*10); b=math.sin(t*4); body(x,590,1590,1.7+.05*u,'thief',22,-22,6,-6,1.5*b,'scared')
        for q in range(3): rgb(x,(.6,.85,.95)); a=(t*1.3+q/3)%1; x.arc(420+q*150,880+130*a,13,0,7); x.fill()
    return 0
def caption(x,t):
    for line,a,b in VO:
        if a<=t<b+.06:
            ws=line.split(' '); n=len(ws); step=min(.17,(b-a)*.62/n); shown=n if a==0 else min(n,1+int((t-a)/step))  # the hook is whole on image 0
            x.select_font_face('Figtree',c.FONT_SLANT_NORMAL,c.FONT_WEIGHT_BOLD); size=92; x.set_font_size(size)
            rows=[[]]; wd=0
            for w in ws:
                ww=x.text_extents(w.replace('*','')+' ')[4]
                if wd+ww>930 and rows[-1]: rows.append([]); wd=0
                rows[-1].append((w,ww)); wd+=ww
            # a run between stars may span words
            i=0; hot=False
            for r,row in enumerate(rows):
                X=540-sum(w for _,w in row)/2; Y=1385+r*106
                for w,ww in row:
                    if w.startswith('*'): hot=True
                    end=w.endswith('*')
                    if i<shown: text(x,w.replace('*',''),X,Y,size,GOLD if hot else (1,1,1),'Figtree',0,20)
                    if end: hot=False
                    X+=ww; i+=1
            return
def frame(t):
    s=c.ImageSurface(c.FORMAT_ARGB32,W,H); x=c.Context(s); r=scene(x,t)
    if r:
        p=c.ImageSurface.create_from_png(f'{HERE}/wall/{r:03d}.png'); x.set_source_surface(p); x.paint()
    rr(x,40,60,300,62,14); rgb(x,INK,.7); x.fill(); text(x,"MAQUETTE",190,107,48,CREAM)
    caption(x,t); return s
def sound(path):
    n=int(V.SR*(END+.05)); b=np.zeros(n); A=lambda s,t,g=1:V.add(b,s*g,int(t*V.SR))
    b+=V.beat_track(END+.05,bpm=126,stop=END)[:n]*.22
    q=(np.arange(n)/V.SR); b[(q>4.8)&(q<7.0)]=0; b[(q>9.0)&(q<10.9)]=0
    for t in CUTS: A(V.whoosh(.3),max(0,t-.16),.35)
    A(V.impact(.8),0,.6)
    for t in (0,.18,.4,.7,1.0,1.3): A(V.ting(.35,2900),t,.3)
    A(V.whoosh(.7),1.9,.7); A(V.impact(1),2.65,1); A(V.impact(1.2),7.05,.95); A(V.whoosh(.5),3.4,.6)
    for t in (9.1,9.8,10.4): A(V.heartbeat(),t,.9)
    for t in (13.95,14.4,14.85): A(V.impact(.7),t,.9)
    for k in range(9): A(V.ting(.3,2300+k*120),15.8+k*.1,.3)
    for k in range(5): A(V.ting(.4,3000+k*170),17.1+k*.09,.36)
    A(V.taiko(.6,60),18.4,.8); V.write_wav(path,b)
if __name__=='__main__':
    if sys.argv[1]=='still':
        for t in map(float,sys.argv[2:]): frame(t).write_to_png(f'{HERE}/still_{t:05.2f}.png')
    else:
        sound(f'{HERE}/maq.wav'); p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgra','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-i',f'{HERE}/maq.wav','-c:v','libx264','-preset','veryfast','-crf','20','-pix_fmt','yuv420p','-af','loudnorm=I=-14:TP=-1.5','-ar','44100','-c:a','aac','-b:a','160k','-shortest','-movflags','+faststart',sys.argv[2]],stdin=subprocess.PIPE)
        for i in range(int(END*FPS)): p.stdin.write(bytes(frame(i/FPS).get_data()))
        p.stdin.close(); sys.exit(p.wait())
