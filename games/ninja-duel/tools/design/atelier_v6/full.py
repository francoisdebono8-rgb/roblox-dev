import sys;sys.path.insert(0,"/tmp/dz/v5")
from poses3 import *
NAMES=sorted({q['name'].split('.')[0] for q in gar('highcollar')});WINE={k:lin((112,44,62)) for k in NAMES if k.startswith(('body','sl','collar','yk'))}
def one(n,face,j,hair,top,hc,cam,at,lens,sun,R=1300,tint=None):
    wipe();M=mats(None,0,{**R0,**j});person(M,face,hair,top,tint,True,hc);cel(n,cam,at,lens,sun,R,f"port/{n}.png");print("OK",n,flush=True)
G=dict(Waist=(-14,-22,4),Neck=(6,20,-2),Right=(64,0,-18),RightElbow=(58,0,-10),Left=(44,0,10),LeftElbow=(96,0,10),RightHip=(34,0,8),LeftHip=(-26,0,-10),RightKnee=(-38,0,0),LeftKnee=(-34,0,0),RightAnkle=(8,0,-6),LeftAnkle=(40,0,8))
H=dict(Waist=(-8,20,-4),Neck=(2,-18,2),Left=(74,0,14),LeftElbow=(30,0,8),Right=(20,0,-8),RightElbow=(110,0,-16),LeftHip=(30,0,-8),RightHip=(-24,0,10),LeftKnee=(-36,0,0),RightKnee=(-30,0,0),LeftAnkle=(8,0,6),RightAnkle=(36,0,-8))
one("moi_garde","focus",G,"HairShort","tunic",HAIRC,(3.4,10.8,.2),(0,0,.25),50,(.6,.7,.6))
one("rival_garde","smug",H,"HairSwept","highcollar",(58,62,86),(-3.4,10.8,.2),(0,0,.25),50,(-.6,.7,.6),1300,WINE)
one("moi_victoire","joy",dict(Waist=(6,-8,4),Neck=(8,8,-6),Right=(168,0,10),RightElbow=(18,0,0),Left=(20,0,-26),LeftElbow=(96,0,0),RightHip=(4,0,8),LeftHip=(0,0,-8)),"HairShort","tunic",HAIRC,(2.6,10.6,-.6),(0,0,.8),48,(.6,.7,.6))
one("moi_genou","tired",dict(Waist=(-26,-6,4),Neck=(-6,10,6),Right=(34,0,0),RightElbow=(20,0,0),Left=(20,0,-8),LeftElbow=(30,0,0),RightHip=(86,0,6),RightKnee=(-88,0,0),LeftHip=(8,0,-6),LeftKnee=(-96,0,0),LeftAnkle=(-20,0,0)),"HairShort","tunic",HAIRC,(5.4,9.6,.8),(0,0,.1),50,(.6,.7,.6))
