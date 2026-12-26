# The people of the V8 screens (cel, tools/design/atelier_v6): the village's rivals (Shared/Rivals: invented, no known face), him in what the market sells, him listening, running, waiting at the gate
import sys;sys.path[:0]=["/tmp/dz/v5","/tmp/dz/v6"]
from poses3 import *
import hero,poses3,os
os.makedirs("cast",exist_ok=True)
SK={1:(250,214,183),2:(234,184,146),3:(208,154,114),4:(168,114,78),5:(124,80,56)}
def T(top,**k):
    """colours by the first letters of a part's name"""
    names={q["name"].split(".")[0] for q in gar(top)};o={}
    for n in names:
        for a,c in k.items():
            if n.lower().startswith(tuple(a.split("_"))): o[n]=lin(c)
    return o
if "--names" in sys.argv:
    for t in ("tunic","jacket","gi","haori","turtle","highcollar"): print(t,sorted({q["name"].split(".")[0] for q in gar(t)}))
    sys.exit()
BD="body_sl_yk_collar_skirt_tail"
B=dict(calm=dict(Neck=(2,16,-3),Right=(6,0,7),Left=(-6,0,-7)),tilt=dict(Neck=(4,14,-9),Waist=(2,-6,3),Right=(8,0,9),Left=(-4,0,-9)),proud=dict(Neck=(8,18,3),Waist=(4,-8,2),Right=(10,0,12),Left=(4,0,-12)),low=dict(Neck=(-8,14,4),Waist=(-6,-4,0),Right=(6,0,6),Left=(6,0,-6)))
WHO=dict(ken=("HairBowl",(110,72,46),"tunic",(74,122,84),3,"joy","tilt"),sumi=("HairHime",(34,34,46),"highcollar",(66,62,84),1,"smug","calm"),yuki=("HairPony",(224,228,236),"gi",(236,232,222),1,"focus","calm"),jun=("HairCurtain",(52,96,140),"tunic",(44,44,56),2,"wink","tilt"),
 mimi=("HairTwinTails",(226,112,96),"turtle",(232,214,196),1,"joy","tilt"),goro=("HairTopknot",(30,30,36),"gi",(210,196,168),3,"calm","proud"),pogo=("HairBlaze",(206,84,40),"jacket",(188,52,46),2,"wow","tilt"),nao=("HairUndercut",(222,176,96),"haori",(150,190,206),1,"wink","proud"),
 hana=("HairBob",(170,140,206),"turtle",(120,66,120),1,"look","tilt"),nobu=("HairShort",(146,146,154),"turtle",(40,126,126),2,"shut","low"),riku=("HairMane",(150,104,78),"jacket",(84,132,118),2,"joy","proud"),wataru=("HairSpiky",(54,50,74),"highcollar",(60,86,120),4,"focus","low"))
def head(n):
    hair,hc,top,c,sk,f,j=WHO[n];wipe();hero.SKIN=poses3.SKIN=SK[sk];M=mats(None,0,{**R0,**B[j]});person(M,f,hair,top,T(top,**{BD:c}),True,hc);cel(n,(2.4,10.2,1.3),(0,0,2.12),132,(.6,.7,.7),560,f"cast/{n}.png");print("OK",n,flush=True)
def near(n):
    """the same, a little further: his shoulders whole, for the large ones"""
    hair,hc,top,c,sk,f,j=WHO[n];wipe();hero.SKIN=poses3.SKIN=SK[sk];M=mats(None,0,{**R0,**B[j]});person(M,f,hair,top,T(top,**{BD:c}),True,hc);cel(n,(2.4,10.2,1.3),(0,0,1.25),66,(.6,.7,.7),1200,f"cast/{n}_L.png");print("OK",n,"L",flush=True)
from poses6 import K6
CORD={"cord":(34,38,56),"under":(34,38,56)}
def full(n,k,f,top,c,hair="HairShort",hc=HAIRC,sk=(240,204,160),cam=(-3.4,11.2,.3),at=(0,0,.12),R=1000,ex=None):
    wipe();hero.SKIN=poses3.SKIN=sk;q=dict(K6[k]) if isinstance(k,str) else k;q={a:(b if a!="Root" else b) for a,b in q.items()}
    from poses6 import chain2,quat
    M=chain2(quat(k));person(M,f,hair,top,T(top,**{BD:c}) if c else T(top,**CORD) if top=="haori" else None,True,hc);cel(n,cam,at,50,(-.5 if cam[0]<0 else .5,.75,.6),R,f"cast/{n}.png");print("OK",n,flush=True)
F=dict(o_haori=("Palm","joy","haori",None),o_gi=("GuardLow","focus","gi",(66,86,166)),o_jacket=("Cross","smug","jacket",(196,48,46)),o_collar=("Power","focus","highcollar",(56,60,84)),o_turtle=("LookBack","look_far","turtle",(40,126,126)),
 listen=("ListenOn","look","tunic",None),coin=("Coin","look","tunic",None),point=("Point","joy","tunic",None),win=("WinOn","joy","tunic",None),gate=("PalmOn","look","jacket",(236,232,222)))
G=dict(guard=("Cross","calm","gi",(120,98,70),"HairTopknot",(40,38,44),SK[3]),thug=("Fist","smug","turtle",(92,40,48),"HairUndercut",(64,60,70),SK[2]),host=("CrossOn","shut","haori",(48,46,66),"HairLong",(206,204,216),SK[1]))
if __name__=="__main__":
    w=[a for a in sys.argv[1:] if a[0]!="-"];w=w[0].split(",") if w else [*WHO,*F,*G]
    if len(sys.argv)<2: [near(n) for n in ("sumi","mimi")]
    for n in w:
        if os.path.exists(f"cast/{n}.png") and "-f" not in sys.argv: continue
        head(n) if n in WHO else full(n,*F[n],cam=(3.4,11.2,.3) if n in("listen","coin","o_jacket") else (-3.4,11.2,.3)) if n in F else full(n,*G[n],cam=(3.0,11.2,.5))
