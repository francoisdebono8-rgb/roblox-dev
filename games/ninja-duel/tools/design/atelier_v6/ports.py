# Reactive portraits: his bust in cel, one drawing per state (port/<who>_<state>.png)
import sys;sys.path.insert(0,"/tmp/dz/v5")
from poses3 import *
import os
os.makedirs("port",exist_ok=True)
ST={"calm":("calm",dict(Neck=(2,16,-3),Right=(6,0,7),Left=(-6,0,-7))),"focus":("focus",dict(Neck=(-6,14,2),Waist=(-6,-8,0),Right=(38,0,-10),RightElbow=(80,0,0),Left=(10,0,-14))),
"hurt":("hurt",dict(Neck=(12,-6,14),Waist=(10,6,6),Right=(-20,0,24),Left=(10,0,-24))),"tired":("tired",dict(Neck=(-12,10,6),Waist=(-12,-4,2),Right=(8,0,6),Left=(8,0,-6))),
"rage":("rage",dict(Neck=(-4,8,-2),Waist=(-10,-6,0),Right=(-14,0,30),RightElbow=(90,0,0),Left=(-14,0,-30),LeftElbow=(90,0,0))),"joy":("joy",dict(Neck=(8,10,-6),Waist=(4,-6,3),Right=(150,0,14),RightElbow=(30,0,0),Left=(6,0,-10))),"smug":("smug",dict(Neck=(4,18,-6),Waist=(2,-8,2)))}
import pickle
NAMES={n:sorted({q["name"].split(".")[0] for q in gar(n)}) for n in ("tunic","highcollar")};print(NAMES)
WINE={k:lin((112,44,62)) for k in NAMES["highcollar"] if k.startswith(("body","sl","collar","yk"))}
def one(who,k,hair,tint,hc,flip):
    f,j=ST[k];wipe();M=mats(None,0,{**R0,**j});person(M,f,hair,"tunic" if who=="moi" else "highcollar",tint if who=="moi" else WINE,True,hc)
    cel(who+k,((2.4 if not flip else -2.4),10.2,1.3),(0,0,2.12),132,((.6,.7,.7) if not flip else (-.6,.7,.7)),900,f"port/{who}_{k}.png");print("OK",who,k,flush=True)
for k in (ST if len(sys.argv)<3 else ()): one("moi",k,"HairShort",None,HAIRC,False)
for k in (sys.argv[2].split(",") if len(sys.argv)>2 else ("calm","hurt","smug","focus","rage","joy","tired")): one("rival",k,"HairSpiky" if "HairSpiky" in sys.argv else sys.argv[1] if len(sys.argv)>1 else "HairShort",None,(58,62,86),True)
