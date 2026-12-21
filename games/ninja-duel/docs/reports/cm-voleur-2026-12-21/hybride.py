#!/usr/bin/env python3
"""CM 21/12 22 h: same story, no voice (François), the real game inside the
paper style: his avatar cut out of a take, the village street, the wall run.
Still drawn: the thief (the game's own rogue replaces him at the shoot)."""
import maquette as M
from maquette import *
S=c.ImageSurface.create_from_png(f'{HERE}/avatar_sticker.png'); SW,SH=S.get_width(),S.get_height()
ST=c.ImageSurface.create_from_png(f'{HERE}/street.png')
END=16.8; CUTS=[1.6,4.2,6.0,7.6,8.8,10.8,12.8,14.6]
TXT=[("This guy just *STOLE* your *MONEY.*",0,1.6),("Normally you'd be *BROKE.*",4.2,6.0),("Here, you *HUNT* him.",6.0,7.6),("He's *HIDING.*",7.6,8.8),
 ("So you run *UP WALLS.*",8.8,10.8),("*FOUND* him.",10.8,12.8),("You get it all *BACK.*",12.8,13.75),("Plus a *BOUNTY.*",13.75,14.6),("What happens to him *NEXT?*",14.6,16.8)]
def av(x,X,Y,h,rot=0,flip=1):
    x.save(); x.translate(X,Y); x.rotate(math.radians(rot)); k=h/SH; x.scale(k*flip,k); x.set_source_surface(S,-SW/2,-SH); x.get_source().set_filter(c.FILTER_GOOD); x.paint(); x.restore()
def shadow(x,X,Y,w): x.save(); x.translate(X,Y); x.scale(1,.24); x.arc(0,0,w,0,7); rgb(x,(0,0,0),.38); x.fill(); x.restore()
def town(x,z=1,dx=0,flip=False,dark=0):
    x.save(); x.translate(540,960)
    x.scale(-z if flip else z,z); x.translate(-540+dx,-960); x.set_source_surface(ST); x.get_source().set_extend(c.EXTEND_PAD); x.paint(); x.restore()
    if dark: rgb(x,(.05,.06,.14),dark); x.paint()
def bubble(x,t,X,Y,tx,ty,size=66):
    x.select_font_face('Figtree',c.FONT_SLANT_NORMAL,c.FONT_WEIGHT_BOLD); x.set_font_size(size); w=x.text_extents(t)[4]+76
    for g in (1,0):
        x.new_path(); rr(x,X-w/2,Y-66,w,128,30); x.new_sub_path(); x.move_to(X-34,Y+50); x.line_to(tx,ty); x.line_to(X+34,Y+50); x.close_path()
        if g: rgb(x,INK); x.set_line_width(18); x.set_line_join(c.LINE_JOIN_ROUND); x.stroke()
        else: x.set_fill_rule(c.FILL_RULE_WINDING); rgb(x,CREAM); x.fill()
    text(x,t,X,Y+22,size,INK,'Figtree')
def purseN(x,v,col,pop=0): x.save(); x.translate(0,360); counter(x,v,col,pop); x.restore()
def scene(x,t):
    if t<1.6:
        town(x,1.12+.05*t); b=math.sin(t*17); shadow(x,250,1330,230); av(x,455,1335,430,-80)
        shadow(x,600,1835,300); purse(x,905-20*b,1010+20*b,1.9,10*b); body(x,610+14*b,1570+24*abs(b),1.72+.24*t,'thief',150+14*b,-62,38*b,-38*b,6*b)
        for q in range(12): a=(t*1.15+q/12)%1; coin(x,880-(q%5)*150*a+(q%3)*50,1000-430*math.sin(a*2.6)+620*a*a,30+(q%3)*8,t*11+q)
    elif t<4.2:
        u=t-1.6; town(x,1.0)
        if u<.85:
            shadow(x,400,1650,170); av(x,400,1660+5*math.sin(u*9),760,2*math.sin(u*9)); k=min(1,u/.8); body(x,960-240*k,300+1130*k*k,1.12,'thief',150,-150,35,-20,-18+18*k)
        elif u<1.4:
            v=u-.85; k=ease(v*2.2); shadow(x,400,1700,200+60*k); av(x,400+170*k,1660+90*k-110*math.sin(k*3.1),760-170*k,-80*k); body(x,730-50*ease(v*5),1470,1.15,'thief',84,-20,24,-24,-12); burst(x,520,1200,340,v/.42)
        else:
            v=u-1.4; shadow(x,320,1752,280); av(x,570,1750,590,-80); f=max(0,v-.55); body(x,760+260*f,1470-1500*f*f,1.15-.2*f,'thief',160,-60,14+26*min(1,f*4),-14-26*min(1,f*4),8); purse(x,905+260*f,1150-1500*f*f,1.0,6*math.sin(v*14))
            if v<.95: bubble(x,"Thanks for the Ryō!",600,900-30*ease(v*6),720,1035)
        n=300 if u<.95 else 300-int(60*min(1,(u-.95)/.4)); x.save(); x.translate(0,-10); counter(x,n,CREAM if u<.95 else (1,.45,.38),max(0,1-abs(u-1.15)*3)); x.restore()
    elif t<6.0:
        u=t-4.2; town(x,1.25+.03*u,40,True,.72); av(x,540,2600,1760+50*u,0); rgb(x,(.65,.74,.9),.45); x.set_line_width(4)
        for q in range(70): X=(q*197)%1150; Y=(q*311+t*1700)%2050-60; x.move_to(X,Y); x.line_to(X-14,Y+70)
        x.stroke(); x.save(); x.translate(0,-50); purseN(x,240,(1,.45,.38)); x.restore()
    elif t<7.6:
        u=t-6.0; rgb(x,RED); x.paint(); rays(x,540,1010,(.6,.08,.08),t,.8); j=9*math.exp(-u*7)*math.sin(u*70); poster(x,540+j,1150,2.0-.98*back(u/.32)+.03*u,-14+10*back(u/.32))
    elif t<8.8:
        M_t=t; x.save(); x.translate(0,120); r=M.scene(x,9.0+(t-7.6)*1.4); x.restore()
    elif t<10.8: return min(68,int((t-8.8)*FPS)+2)
    elif t<12.8:
        u=t-10.8; town(x,1.1,-60,True); H_=[.3,.62,.94]; rec=sum(math.exp(-(u-h)*7) for h in H_ if u>=h); jab=max(0,max([1-abs(u-h)/.13 for h in H_]))
        shadow(x,310,1690,170); shadow(x,800,1690,170); av(x,310+95*jab,1700,800,13*jab,-1); f=max(0,u-1.0); body(x,800+45*rec,1500+8*math.sin(u*40)*(u>1),1.2,'thief',40+70*rec if u<1 else 158,-40-70*rec if u<1 else -158,12,-12,10*rec,'scared')
        for h in H_: burst(x,590,1230,250+90*(h>.9),(u-h)/.28)
        if u>1.05: bubble(x,"Okay, okay! Not the face!",560,760-30*ease((u-1.05)*6),790,905)
    elif t<14.6:
        u=t-12.8; rgb(x,(.98,.72,.16)); x.paint(); rays(x,540,1150,(1,.86,.42),t,.9); hop=abs(math.sin(u*6.5)); shadow(x,540,1790,230); av(x,540,1800-70*hop,960,4*math.sin(u*6.5)); purse(x,250,1080+14*math.sin(t*10),1.7,8*math.sin(t*10))
        v=240+int(60*min(1,max(0,u-.05)/.6)) if u<.95 else 300+int(30*min(1,(u-.95)/.3)); purseN(x,v,(1,.86,.4),max(0,1-abs(u-1.05)*4))
        for q in range(14): a=(t*.8+q/14)%1; coin(x,(q*173)%1040+20,-60+2050*a,28+(q%3)*8,t*8+q)
    else:
        u=t-14.6; town(x,1.05,0); shadow(x,540,1850,300); body(x,560,1590,1.75+.05*u,'thief',158,-158,6,-6,1.5*math.sin(t*4),'scared')
        for q in range(3): rgb(x,(.6,.85,.95)); a=(t*1.3+q/3)%1; x.arc(400+q*155,870+130*a,13,0,7); x.fill()
    return 0
def caption(x,t):
    for line,a,b in TXT:
        if not a<=t<b: continue
        size=128; x.select_font_face('Big Shoulders Display',c.FONT_SLANT_NORMAL,c.FONT_WEIGHT_BOLD); x.set_font_size(size); rows=[[]]; wd=0
        for w in line.split(' '):
            ww=x.text_extents(w.replace('*','').upper())[4]+44
            if wd+ww>900 and rows[-1]: rows.append([]); wd=0
            rows[-1].append((w,ww)); wd+=ww
        k=1 if a==0 else max(.05,back((t-a)/.2)); x.save(); x.translate(540,400); x.scale(k,k); x.translate(-540,-400)
        for r,row in enumerate(rows):
            X=540-(sum(w for _,w in row)-50)/2
            for w,ww in row: text(x,w.replace('*','').upper(),X,350+r*132,size,GOLD if '*' in w else (1,1,1),align=0,stroke=26); X+=ww
        x.restore()
def frame(t):
    s=c.ImageSurface(c.FORMAT_ARGB32,W,H); x=c.Context(s); r=scene(x,t)
    if r: x.set_source_surface(c.ImageSurface.create_from_png(f'{HERE}/wall/{r:03d}.png')); x.paint()
    for q in CUTS:
        if q<=t<q+.07: rgb(x,(1,1,1),.55); x.paint()
    caption(x,t); return s
def sound(path):
    n=int(V.SR*(END+.05)); b=np.zeros(n); A=lambda s,t,g=1:V.add(b,s*g,int(t*V.SR)); b+=V.beat_track(END+.05,bpm=132,stop=END)[:n]*.34; q=np.arange(n)/V.SR
    b[(q>4.2)&(q<6.0)]=0; b[(q>7.6)&(q<8.8)]=0
    for t in CUTS: A(V.whoosh(.3),t-.16,.4)
    A(V.impact(.8),.02,.6)
    for t in (.05,.2,.4,.65,.9,1.2): A(V.ting(.35,2900),t,.34)
    A(V.whoosh(.7),1.75,.7); A(V.impact(1),2.45,1); A(V.whoosh(.5),3.6,.7); A(V.impact(1.2),6.05,1)
    for t in (4.5,5.2,7.65,8.05,8.4): A(V.heartbeat(),t,.9)
    for k in range(8): A(V.taiko(.16,150),8.9+k*.23,.4)
    for t in (11.1,11.42,11.74): A(V.impact(.7),t,.95)
    for k in range(7): A(V.ting(.3,2300+k*120),12.88+k*.08,.34)
    for k in range(5): A(V.ting(.4,3000+k*170),13.76+k*.07,.4)
    A(V.taiko(.6,60),14.6,.9); f=int(.03*V.SR); b[:f]*=np.linspace(0,1,f); V.write_wav(path,b)
if __name__=='__main__':
    if sys.argv[1]=='still':
        for t in map(float,sys.argv[2:]): frame(t).write_to_png(f'{HERE}/hs_{t:05.2f}.png')
    else:
        sound(f'{HERE}/hy.wav'); p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgra','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-i',f'{HERE}/hy.wav','-c:v','libx264','-preset','veryfast','-crf','19','-pix_fmt','yuv420p','-af','loudnorm=I=-15:TP=-3,alimiter=limit=0.8:level=0','-ar','44100','-c:a','aac','-b:a','160k','-shortest','-movflags','+faststart',sys.argv[2]],stdin=subprocess.PIPE)
        for i in range(int(END*FPS)): p.stdin.write(bytes(frame(i/FPS).get_data()))
        p.stdin.close(); sys.exit(p.wait())
