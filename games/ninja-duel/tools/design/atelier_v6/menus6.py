from svg6 import *
from wash import sweep,noise,sm,fib
import os
os.makedirs("maq",exist_ok=True)
BG="/tmp/dz/lib/m/";W_="ink/"
ROWS=[("DUELS","duels","Challenge a master or a player"),("TECHNIQUES","techniques","Three new pages to learn"),("DRESSING ROOM","dressing","Try on what you own"),("MAP","map","Main street"),("SHOP","shop","Outfits, weapons, Ryō")]
def bg(s,f,op=1): s.img(cv2.imread(BG+f),0,0,s.w,s.h,"le village (capture Studio)",1,".jpg",90)
def cutmask(h=1024,w=1024,seed=2):
    """the bold one: the night beyond one blow of the blade, its edge a brush's"""
    y=np.linspace(0,1,h)[:,None];x=np.linspace(0,1,w)[None];e=.44-.36*y+.010*(noise(h,w,w*3,26,seed)-.5)+.012*(noise(h,w,w*3,3,seed+1)-.5);return (sm(x-e,-.002,.003)*(.93+.07*noise(h,w,200,160,seed+5))*255).clip(0,255).astype(np.uint8)
def A(sel=0,ph=False,name=None):
    s=S(*((844,390) if ph else (1600,900)),f"Menu A, le lavis{' (telephone)' if ph else ''}");k=.50 if ph else 1
    bg(s,"menu_t.jpg" if ph else "menu.jpg")
    X=430 if ph else 850
    s.img(tint(((cv2.imread("ink/panel.png",0)/255.)**.42*255).astype(np.uint8),NIGHT),X-(120 if ph else 280),0,s.w-X+(120 if ph else 280),s.h,"le lavis de nuit",.96)
    s.img(tint("ink/ridges.png","#6F8BD2"),X+(40 if ph else 90),s.h*(.56 if ph else .60),s.w-X-(40 if ph else 90),s.h*.44,"les cretes",.34)
    s.mark(s.w-(210 if ph else 470),(-16 if ph else -34),220 if ph else 500,"#7D96D8",.13)
    x=X+(66 if ph else 130);y=26 if ph else 92
    for i,(n,ic,sub) in enumerate(ROWS):
        on=i==sel;s.g(("choisi " if on else "ligne ")+n)
        c=((38 if ph else 82)*(1 if len(n)<11 else .72)) if on else (20 if ph else 43)
        s.ic(ic,x-(34 if ph else 76)-(6 if on and not ph else 0),y+c/2-(13 if ph else (31 if on else 21)),26 if ph else (62 if on else 42),IVORY,1 if on else .82)
        w=s.lame(x,y,n,c,IVORY,on,1 if on else .90)
        if on:
            s.line(x-4,y+c*1.17,w+14,7 if ph else 13);s.t(x+2,y+c*1.17+(22 if ph else 42),sub,12 if ph else 20,500,PALE);y+=c*1.17+(36 if ph else 76)
        else: y+=c+(17 if ph else 35)
        s.e()
    # the way to his next one: a strip of the lookout's linen, pinned at the foot
    qy=s.h-(76 if ph else 176);qw=300 if ph else 520;qh=54 if ph else 104
    s.g("suivre la piste",x-(34 if ph else 76),qy,"rotate(-1.2)");s.pan(3,5,qw,qh,"#0B0F1E","ombre");s.pan(0,0,qw,qh)
    s.ic("way",12 if ph else 24,(13 if ph else 26),28 if ph else 52,INK);s.t(50 if ph else 96,23 if ph else 45,"Choose your inspiration",14 if ph else 24,700);s.t(50 if ph else 96,41 if ph else 76,"142 m, by the south gate",11 if ph else 18,500,SOFT)
    if not ph: s.key(qw-54,36,"F",30,LINEN,INK)
    s.e()
    s.g("bourse et reglages");rx=s.w-(24 if ph else 56);ty=22 if ph else 44
    s.ic("settings",rx-(22 if ph else 30),ty-(2 if ph else 4),22 if ph else 30,IVORY);s.t(rx-(38 if ph else 58),ty+(14 if ph else 20),"1,240",14 if ph else 21,700,IVORY,"end");s.ic("shop",rx-(98 if ph else 148),ty+(1 if ph else 1),16 if ph else 24,IVORY);s.e()
    return s.out(f"maq/{name or ('menu-A'+('-telephone' if ph else ''))}.svg")
def dots(s,x0,y0,nx,ny,p,f,c,op=1):
    d="".join(f"M{x0+i*p+(j%2)*p/2-r:.1f} {y0+j*p*.86:.1f}a{r:.1f} {r:.1f} 0 1 0 {2*r:.1f} 0a{r:.1f} {r:.1f} 0 1 0 {-2*r:.1f} 0" for j in range(ny) for i in range(nx) for r in [max(0,f(i/nx,j/ny))] if r>.7);s.path(d,c,0,0,1,op,"trame")
def B_(sel=0,ph=False,name=None):
    s=S(*((844,390) if ph else (1600,900)),f"Menu B, la coupe{' (telephone)' if ph else ''}");n,ic,sub=ROWS[sel];W,H=s.w,s.h;u=H/900
    bg(s,"menu_t.jpg" if ph else "menu.jpg")
    if ph: X0,X1=.62,.40
    else: X0,X1=.66,.42
    # one blow of the blade: the street on one side, the night on the other
    ed=lambda y:W*(X0+(X1-X0)*y/H)
    s.raw(f'<path id="la lame" d="M{ed(0)-16*u:.1f} 0L{ed(0)+4:.1f} 0L{ed(H)+4:.1f} {H}L{ed(H)-7*u:.1f} {H}Z" fill="{IVORY}"/>')
    s.raw(f'<path id="la nuit" d="M{ed(0):.1f} 0L{W} 0L{W} {H}L{ed(H):.1f} {H}Z" fill="{NIGHT}"/>')
    s.d.append(f'<clipPath id="nuit{int(ph)}"><path d="M{ed(0):.1f} 0L{W} 0L{W} {H}L{ed(H):.1f} {H}Z"/></clipPath>');s.raw(f'<g clip-path="url(#nuit{int(ph)})">')
    s.img(tint("ink/ridges.png","#5E79C4"),W*.40,H*.50,W*.62,H*.52,"les cretes",.30)
    z=(700 if not ph else 330);px,py=(W-z*.93,H*.5-z*.60) if not ph else (W-z*.92,-8)
    s.img(tint(f"ink/sp_{ic}.png","#4A66B8"),px,py,z,z,"le coup de pinceau",.95)
    dots(s,W*.5,0,int(W*.5/(17*u*1.0))+1,int(H*.46/(17*u*.86)),17*u,lambda a,b:(6.2*(1-b*1.05)*(.25+.75*a))*u,IVORY,.10)
    s.img(cv2.resize(cv2.imread(f"own/{ic}_b.png",-1),(700,700),interpolation=cv2.INTER_AREA),px,py,z,z,f"illustration {ic}")
    s.raw("</g>")
    # its name, over the cut
    c=(66 if ph else 150)*(1 if len(n)<7 else .74 if len(n)<11 else .56);yy=H*(.62 if not ph else .56)-c*.5;xx=ed(yy+c)-(60 if ph else 150)*(1 if len(n)<7 else 1.1)
    s.g("le nom",0,0,f"rotate(-4 {xx:.0f} {yy:.0f})");w=s.lame(xx,yy,n,c,IVORY,True,1,out=NIGHT,ow=22*u if not ph else 10,shift=1.7,gap=.62);s.line(xx+c*.05,yy+c*1.12,w*1.0,(15 if not ph else 8));s.e()
    s.g("ce qui attend",0,0,f"rotate(-4 {xx:.0f} {yy:.0f})");s.t(xx+(c*.12),yy+c*1.12+(46 if not ph else 24),sub,21 if not ph else 12,600,IVORY,"start",1,f'stroke="{NIGHT}" stroke-width="{6*u if not ph else 4}" stroke-linejoin="round" paint-order="stroke"');s.e()
    # where to go, always in the same place: three and three
    s.g("ou aller");L=ROWS+[("SETTINGS","settings","")]
    for i,(m,k,_) in enumerate(L):
        cx=((770,968,1248) if not ph else (399,501,646))[i%3];yy2=(720,784)[i//3] if not ph else (302,346)[i//3];on=i==sel;z_=34 if not ph else 20;c_=27 if not ph else 14
        s.ic(k,cx,yy2-(4 if not ph else 3),z_,IVORY,1 if on else .62);s.lame(cx+z_+(12 if not ph else 7),yy2,m,c_,IVORY,False,1 if on else .72)
    s.e()
    s.g("bourse et reglages");rx=W-(24 if ph else 56);ty=18 if ph else 44
    s.t(rx,ty+(14 if ph else 20),"1,240",15 if ph else 23,700,IVORY,"end");s.ic("shop",rx-(62 if ph else 98),ty+1,17 if ph else 26,IVORY);s.e()
    q=(250,48) if ph else (440,92);s.g("suivre la piste",24 if ph else 56,H-q[1]-(20 if ph else 48),"rotate(-1.4)");s.pan(3,5,*q,"#0B0F1E","ombre");s.pan(0,0,*q);s.ic("way",12 if ph else 22,10 if ph else 22,26 if ph else 46);s.t(46 if ph else 84,21 if ph else 40,"Choose your inspiration",12.5 if ph else 21,700);s.t(46 if ph else 84,37 if ph else 67,"142 m, by the south gate",10.5 if ph else 16,500,SOFT)
    if not ph: s.key(q[0]-48,31,"F",28,LINEN,INK)
    s.e()
    s.mark(24 if ph else 56,14 if ph else 36,40 if ph else 72,IVORY,1)
    return s.out(f"maq/{name or ('menu-B'+('-telephone' if ph else ''))}.svg")
if __name__=="__main__":
    f=[A(),A(2,name="menu-A-dressing"),A(ph=True),B_(),B_(1,name="menu-B-techniques"),B_(3,name="menu-B-map"),B_(ph=True)];shots(f)
    r=lambda n,w:(lambda a:cv2.resize(a,(w,int(a.shape[0]*w/a.shape[1])),interpolation=cv2.INTER_AREA))(cv2.imread(f"maq/{n}.png"))
    P=[r(n,1000) for n in ("menu-A","menu-B","menu-A-dressing","menu-B-techniques")];cv2.imwrite("m1.jpg",np.vstack([np.hstack(P[:2]),np.hstack(P[2:])]));cv2.imwrite("m2.jpg",np.vstack([np.hstack([r("menu-A-telephone",1000),r("menu-B-telephone",1000)]),np.hstack([r("menu-B-map",1000),np.zeros((562,1000,3),np.uint8)])]))
