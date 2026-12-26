# The three leaves DEV asked for on the techniques' page (27/12): a technique already his, the style's eleven lines, the ninja's own arts.
# The masters are not drawn (Francois, 26/12): every technique is its sign (FightHud.SIGNS), large. Names, prices, states: Shared/SkillTrees, NinjaTree, TreeView.status.
from choix9 import *
TINT="#CFD9F2"
R_=[("clone","Shadow Clone",1,1),("wind","Rasengan",4,2),("clone","Clone Army",1,0),("strike","Uzumaki Rendan",1,0),("aura","Nine-Tails Chakra",10,-2),("punch","The style",9,3),("health","The body",3,1)]
C_R=[("lightning","Lightning Cut",0,0),("run","Tracking Fang",2,1),("water","Water Dragon",2,0),("lightning","Lightning Blade",2,-1),("aura","Uncovered Sharingan",2,-1),("punch","The style",11,5),("health","The body",3,2)]
def ico(k):
    for n in (k,)+{"punch":("strike",),"health":("top",),"earth":("heavy",)}.get(k,()):
        if n in D6 or n in IC: return n
    return "strike"
def diamond(s,x,y,k,st,c=INK):
    """on: full; learned, put out: its outline; not his yet: a trace"""
    if st=="off": s.raw(f'<path id="losange, eteint" d="M0 -6.2L5.8 0L0 6.2L-5.8 0Z" fill="none" stroke="{c}" stroke-width="{1.7}" transform="translate({x} {y}) scale({k})" opacity=".75"/>')
    else: s.path("M0 -6L5.5 0L0 6L-5.5 0Z",c,x,y,k,1 if st=="on" else .22,"losange, allume" if st=="on" else "losange, pas encore")
def roll(s,x,y,w,h,ic,n,tot,have,sel,ph):
    """a hung scroll: its sign, its name, a diamond for each of its improvements"""
    lit=have!=-1;s.g(f"parchemin {n}",x,y,f"rotate({-1.4 if sel else .7})");s.pan(4,8,w,h,"#0B0F1E","ombre");s.pan(0,0,w,h,LINEN if lit else "#2A3563");z=w*(.60 if not ph else .56)
    if sel: s.img(tint(DISC,"#B9C6EC"),w/2-z*.72,h*.075,z*1.44,z*1.44,"galet",.75)
    s.ic(ico(ic),w/2-z/2,h*.075+z*.22,z,INK if lit else "#6C7AB4")
    for yy in (-8,h-4): s.rect(-7,yy,w+14,(12,9)[ph],WOOD if lit else "#1C2447",1,5,"baton")
    fs=(17,13)[ph];L_=wrap(n,10 if not ph else 9);y0=h*.075+z*1.44+(30,17)[ph];[s.t(w/2,y0+i*fs*1.15,t,fs,700,INK if lit else PALE,"middle") for i,t in enumerate(L_)]
    if not lit: s.ic("padlock",w/2-(10,8)[ph],h-(40,28)[ph],(20,16)[ph],PALE)
    elif have==-2: s.t(w/2,h-(20,13)[ph],f"{tot} pages",(16,13)[ph],700,SOFT,"middle") # open to him, not learned yet: its price
    elif tot>4: s.t(w/2,h-(20,13)[ph],f"{have} of {tot}",(16,13)[ph],700,SOFT,"middle")
    else:
        for i in range(tot): diamond(s,w/2+(i-(tot-1)/2)*(18,12)[ph],h-(26,17)[ph],(1.15,.8)[ph],"on" if i<have else "no")
    s.e()
WORD={"on":"On","off":"Off"}
def rowline(s,ph,x,y,w,h,st,n,sub,right,sel=False):
    """one improvement. `sub` only under the one he looks at (or everywhere when there is room)"""
    s.g(f"ligne {n}",x,y)
    if sel: s.img(tint(STR,TINT),-(18,10)[ph],-(3,2)[ph],w+(40,20)[ph],h+(8,4)[ph],"celle qu'il regarde",.95)
    m=h/2 if not sub else h*.36;fs=(19,14)[ph];dim=st in("off","tier","locked");diamond(s,(12,8)[ph],m,(1.35,1.0)[ph],st);c=INK if not dim else SOFT;o=1 if not dim else (.95 if sel else .72)
    s.t((36,24)[ph],m+fs*.35,n,fs,700,c,op=o)
    if sub: s.t((36,24)[ph],m+fs*.35+(23,16)[ph],sub,(16,13)[ph],500,SOFT,op=1 if not dim else .8)
    if st=="tier" or st=="locked": s.ic("padlock",w-(20,15)[ph],m-(10,8)[ph],(20,15)[ph],SOFT,.8);s.t(w-(28,20)[ph],m+(6,5)[ph],right,(15.5,13)[ph],600,SOFT,"end",.8)
    else: s.t(w,m+fs*.35,right,(18,14)[ph],700,c,"end",o)
    s.e()
def pageof(s,ph,who,pages,sel,L_,right=None):
    """the wall of scrolls: all seven of a fighter on a computer; three at a time on a phone, a swipe for the rest"""
    nightpage(s,ph,None);dots(s,0,0,96 if not ph else 50,14 if not ph else 8,17,lambda a,b:5.4*(1-b),IVORY,.07) if False else None
    if not ph:
        s.lame(64,46,"TECHNIQUES",54,IVORY,True);s.t(66,140,who,20,600,PALE);s.ic("techniques",1536-len(pages)*12.2-46,46,30,IVORY);s.t(1536,70,pages,22,700,IVORY,"end")
        s.path(path(stroke([(80,440),(420,420),(760,446),(1040,420)],.7,.6,9),1),"#42507F",0,0,1,1,"le fil d'encre")
        for i,(ic,n,tot,have) in enumerate(L_):
            on=i==sel
            if on: continue
            roll(s,54+i*142,(232 if i%2==0 else 262),124,350,ic,n,tot,have,False,ph)
        i=sel;ic,n,tot,have=L_[i];roll(s,54+i*142-9,(232 if i%2==0 else 262)-26,142,392,ic,n,tot,have,True,ph)
        foot(s,("B","Back"),("Q","Another fighter"),("N","Ninja arts"))
    else:
        s.img(tint(DISC,GREY),16,8,46,46,"retour",1);s.ic("chevron",27,19,24,IVORY,1)
def sheet(s,ph,X,Y,w,h): s.g("la page",X,Y);s.pan((6,3)[ph],(10,5)[ph],w,h,"#0B0F1E","ombre");s.pan(0,0,w,h,LINEN)
def act(s,ph,x,y,w,t,key="A",off=False):
    """the red does something; putting out is quieter: ink"""
    h=(60,48)[ph];s.g(f"action : {t}",x,y)
    if off: s.img(tint(STR,NIGHT),-6,-4,w+10,h+8,"trait d'encre",.97)
    else: s.trait(0,0,w*1.08,h,RED,2,.3)
    s.t(w*.455,h*.63,t,(20,15.5)[ph],700,"#fff","middle");s.e()
    if not ph: s.key(x-36,y+17,key,27,LINEN,INK)
LEARNED=[("on","Rasengan Focus","Formed in 0.38 s instead of 0.45","On"),("on","Cheaper Rasengan","18 chakra instead of 22","On"),("off","Faster Rasengan","Back after 4.8 s instead of 6","Off"),("next","Thrown Rasengan","Hits like the strike, up to 44 studs away","8 pages")]
def learned(ph=False,sel=3):
    """a technique that is his: what it is stays at the top, what he can add is a list; the red speaks of the line he looks at"""
    s=frame("Techniques, une technique apprise",ph);W,H=s.w,s.h;pageof(s,ph,"The Loudmouth, level 9","9 pages to spend",1,R_)
    if not ph:
        sheet(s,ph,1082,130,470,690);s.img(tint(cv2.imread("ink/sp_techniques.png",0),"#9FB2E4"),24,10,196,196,"coup de pinceau",.8);s.ic("wind",60,46,124,INK);s.lame(210,52,"RASENGAN",33,INK,True);[s.t(212,122+i*23,t,17.5,600,SOFT) for i,t in enumerate(("A ball of chakra","shaped by a clone."))]
        for i,(a,b) in enumerate((("Damage","22"),("Chakra","18"),("Back in","6 s"))): s.t(38+i*140,226,a,16,500,SOFT);s.t(38+i*140,254,b,25,700,INK)
        s.rect(36,274,398,2,"#CDBF9F",1,0,"filet")
        for i,(st,n,sub,r) in enumerate(LEARNED): rowline(s,ph,38,290+i*76,394,66,st,n,sub,r,i==sel)
        act(s,ph,196,612,234,"Learn it, 8 pages");s.e()
    else:
        s.t(76,30,"Techniques",19,700,IVORY);s.t(76,49,"The Loudmouth, level 9",13,600,PALE);s.t(828,34,"9 pages",15,700,IVORY,"end");s.ic("techniques",744,18,20,IVORY)
        for i in (0,2,1): ic,n,t_,h_=R_[i];roll(s,20+i*100-(4 if i==1 else 0),(92 if i!=1 else 78),(88,96)[i==1],(212,240)[i==1],ic,n,t_,h_,i==1,ph)
        s.t(166,366,"Swipe for the four others",13,600,PALE,"middle")
        sheet(s,ph,334,64,496,314);s.img(tint(DISC,"#B9C6EC"),14,10,62,62,"galet",.8);s.ic("wind",24,20,42,INK);s.lame(90,16,"RASENGAN",21,INK,True)
        s.t(91,62,"22 damage, 18 chakra, back in 6 s",14,600,SOFT)
        for i,(st,n,sub,r) in enumerate(LEARNED): rowline(s,ph,20,82+i*46,454,44,st,n,sub,r,i==sel)
        act(s,ph,278,264,198,"Learn it, 8 pages");s.e()
    return s.out(f"maq8/dojo-apprise{'-telephone' if ph else ''}.svg")
STYLE=[("on","White Light Tanto","On"),("on","Long Edge","On"),("off","Cut Through","Off"),("on","Pack Call","On"),("on","Sharper Eye","On"),("next","Longer Copy","5 pages"),("next","Two Kunai","4 pages"),("next","Counter-Rush","9 pages"),("tier","Wall Read","Level 9"),("locked","Read and Step","Level 9"),("locked","Copy Twice","Level 9")]
def style(ph=False,sel=2):
    """eleven lines, one height each; the one he looks at opens and says what it does; one put out is pale, its diamond empty"""
    s=frame("Techniques, le style et ses onze lignes",ph);W,H=s.w,s.h;pageof(s,ph,"The Perfect Copy, level 6","6 pages to spend",5,C_R)
    if not ph:
        sheet(s,ph,1082,130,470,690);s.img(tint(DISC,"#B9C6EC"),30,20,84,84,"galet",.8);s.ic(ico("punch"),46,36,52,INK);s.lame(132,30,"THE STYLE",34,INK,True);s.t(134,98,"How he strikes, dodges and copies",17,600,SOFT);y=122
        for i,(st,n,r) in enumerate(STYLE):
            on=i==sel;h=74 if on else 38;rowline(s,ph,38,y,394,h,st,n,"The end of a string becomes the Lightning Cut" if on else None,r,on);y+=h+2.5
        s.t(38,650,"Or Pack Call, not both",16,600,SOFT);act(s,ph,246,618,186,"Turn it on");s.e()
    else:
        s.t(76,30,"The style",19,700,IVORY);s.t(76,49,"The Perfect Copy, level 6",13,600,PALE);s.t(828,34,"6 pages",15,700,IVORY,"end");s.ic("techniques",744,18,20,IVORY)
        ic,n,t_,h_=C_R[5];roll(s,18,84,86,230,ic,n,t_,h_,True,ph);s.t(62,352,"Swipe",13,600,PALE,"middle")
        sheet(s,ph,126,62,704,320)
        for i,(st,n,r) in enumerate(STYLE): c,q=divmod(i,6);rowline(s,ph,20+c*346,4+q*44,316,42,st,n,None,r,i==sel)
        s.rect(18,270,430,1.5,"#CDBF9F",1,0,"filet");s.t(20,290,"The end of a string becomes the Lightning Cut",14,600,INK);s.t(20,309,"Or Pack Call, not both",13,600,SOFT);act(s,ph,512,268,172,"Turn it on");s.e()
    return s.out(f"maq8/dojo-style{'-telephone' if ph else ''}.svg")
NAT=[("fire","Fire","#C9572F"),("wind","Wind","#5E8F7E"),("lightning","Lightning","#6A62B8"),("earth","Earth","#8A6440"),("water","Water","#3F78B4")]
ART=[("kunai","Infused Kunai","on"),("strike","Infused Blade","next"),("aura","Element Mastery","locked"),("run","Wall Runner","on"),("jump","Cloud Step","next"),("dash","Quick Rise","off"),("heavy","Explosive Tag","next"),("sub","Smoke Bomb","tier")]
def arts(ph=False):
    """his own, whatever the fighter: five natures round the one he keeps, eight arts on slips of linen"""
    s=frame("Les arts du ninja, a lui",ph);nightpage(s,ph,None);W,H=s.w,s.h;sel=0
    x0,dx,yy,q=((150,182,300,128) if not ph else (52,92,104,62))
    if not ph: s.lame(64,46,"NINJA ARTS",54,IVORY,True);s.t(66,140,"Yours, with every fighter",20,600,PALE);t="7 ninja pages";s.ic("techniques",1536-len(t)*12.2-46,46,30,IVORY);s.t(1536,70,t,22,700,IVORY,"end")
    else: s.img(tint(DISC,GREY),16,8,46,46,"retour",1);s.ic("chevron",27,19,24,IVORY,1);s.t(76,30,"Ninja arts",19,700,IVORY);s.t(76,49,"Yours, with every fighter",13,600,PALE);s.t(828,34,"7 ninja pages",15,700,IVORY,"end")
    s.path(path(stroke([(x0,yy),(x0+dx*2,yy-8),(x0+dx*4,yy)],.7,.7,(10,6)[ph]),1),"#42507F",0,0,1,1,"le fil d'encre")
    for i,(ic,n,c) in enumerate(NAT):
        on=i==2;z=q*(1.18 if on else .92);X=x0+i*dx;s.g(f"nature {n}",X,yy)
        if on: s.img(tint(DISC,IVORY),-z*.57,-z*.57,z*1.14,z*1.14,"anneau",1)
        s.img(tint(DISC,c if on else "#2E3A6E"),-z/2,-z/2,z,z,"galet",1);s.ic(ico(ic),-z*.29,-z*.29,z*.58,"#fff" if on else PALE);s.t(0,z*.5+(30,19)[ph],n,(20,14)[ph],700,IVORY if on else PALE,"middle");s.e()
    w,h,gx,gy,X0,Y0=((216,132,232,150,58,466) if not ph else (106,88,114,96,18,186))
    for i,(ic,n,st) in enumerate(ART):
        x=X0+(i%4)*gx;y=Y0+(i//4)*gy;lit=st in("on","off","next");on=i==4;s.g(f"art {n}",x,y,f"rotate({(-.8,.6,-.5,.9)[i%4]})");s.pan((4,2)[ph],(6,4)[ph],w,h,"#0B0F1E","ombre");s.pan(0,0,w,h,LINEN if lit else "#2A3563")
        if on: s.img(tint(STR,TINT),-(4,2)[ph],h*.10,w*1.02,h*.80,"celui qu'il regarde",.95)
        z=(46,30)[ph];s.ic(ico(ic),(18,8)[ph],(18,8)[ph],z,INK if lit else "#8C99C8",.55 if st=="off" else 1)
        if lit and st!="next": diamond(s,w-(26,14)[ph],(30,16)[ph],(1.5,1.0)[ph],st)
        elif st=="next": s.t(w-(16,8)[ph],(38,20)[ph],("4 pages","4")[ph],(16,14)[ph],700,SOFT,"end")
        else: s.ic("padlock",w-(38,22)[ph],(18,8)[ph],(22,15)[ph],PALE)
        L_=wrap(n,11) if ph else [n];[s.t((18,8)[ph],h-(26,10)[ph]-(len(L_)-1-k)*15,t,(19,13)[ph],700,INK if lit else PALE,op=.7 if st=="off" else 1) for k,t in enumerate(L_)];s.e()
    if not ph:
        sheet(s,ph,1082,130,470,690);s.img(tint(cv2.imread("ink/sp_techniques.png",0),"#9FB2E4"),70,18,330,330,"coup de pinceau",.8);s.ic("jump",140,86,190,INK);s.lame(36,378,"CLOUD STEP",40,INK,True);[s.t(38,458+i*27,t,20,600,SOFT) for i,t in enumerate(("Kick off the air itself:","a second jump before you land."))]
        s.rect(36,528,398,2,"#CDBF9F",1,0,"filet");s.t(38,562,"Works with the eight fighters",17,600,SOFT);act(s,ph,196,606,234,"Learn it, 4 pages");s.e();foot(s,("B","Back"),("N","Techniques"))
    else:
        sheet(s,ph,490,64,340,312);s.img(tint(DISC,"#B9C6EC"),16,14,88,88,"galet",.8);s.ic("jump",32,30,56,INK);s.lame(120,20,"CLOUD",24,INK,True);s.lame(120,56,"STEP",24,INK,True);[s.t(20,138+i*20,t,15,600,SOFT) for i,t in enumerate(("Kick off the air itself:","a second jump before you land."))];s.rect(18,178,300,1.5,"#CDBF9F",1,0,"filet");s.t(20,204,"Works with the eight fighters",14,600,SOFT);act(s,ph,118,248,204,"Learn it, 4 pages");s.e()
    return s.out(f"maq8/dojo-arts{'-telephone' if ph else ''}.svg")
if __name__=="__main__":
    F=[f(p) for f in (learned,style,arts) for p in (False,True)];shots(F,1);print(len(F))
    if "--deposer" in sys.argv: deposer(F)
