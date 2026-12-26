import sys
from acts import *
os.makedirs("f",exist_ok=True)
J=[]
T6=["tunic","highcollar","jacket","haori","gi","turtle"]
for t in T6:
    J+= [(f"{t}_rest_{f}",R0,f,t,None) for f in ("calm","shut")]
J+=[("jacket_rest_joy",R0,"joy","jacket",None),("jacketred_rest_calm",R0,"calm","jacket",CRIM),("jacketred_rest_shut",R0,"shut","jacket",CRIM)]
def act(a,t,tint=None,nm=None,n=7): return [(f"{nm or t}_{a}_{i}",*at(a,i),t,tint) for i in range(1,n+1)]
J+=act("collar","jacket")+act("sleeve","jacket",CRIM,"jacketred")+act("joy","jacket")
for t in ("haori","tunic","gi","highcollar","turtle"): J+=act("collar",t)
P=[("nice","Victory.NiceGuy","wink"),("sky","Victory.ToTheSky","joy"),("easy","Victory.TooEasy","smug"),("seal","Victory.CalmSeal","focus"),("hungry","Victory.StillHungry","focus"),("tired","Victory.NotTired","calm")]
for i,j in enumerate(J):
    if i%2!=int(sys.argv[1]) : continue
    n,jt,f,t,ti=j;p=f"f/{n}.png"
    if not os.path.exists(p): frame(p,jt,f,t,ti,(560,840),10)
    print("OK",n,flush=True)
