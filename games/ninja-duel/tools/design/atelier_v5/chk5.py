import sys,re,base64;sys.path.insert(0,"/tmp/dz/v5")
from hero import *
import glob
wipe();s="".join(open(f).read() for f in sorted(glob.glob("/home/claude/roblox-dev/games/ninja-duel/src/Client/ClothData*.luau")))
R=dict(UpperTorso=(0,1.0,0),LowerTorso=(0,0,0),RightUpperArm=(1.5,1.2155,0),LeftUpperArm=(-1.5,1.2155,0),RightLowerArm=(1.5,.105,0),LeftLowerArm=(-1.5,.105,0))
for m in re.finditer(r'\{"TrackJacket","(\w+)","(\w+)",\{[^\n]*?o=\{([^}]*)\},h=\{([^}]*)\},n=(\d+),m=(\d+),\s*d="([^"]*)"',s):
    on,sl,o,h,n,k=m[1],m[2],np.array(eval("["+m[3]+"]")),np.array(eval("["+m[4]+"]")),int(m[5]),int(m[6]);b=base64.b64decode(m[7])
    v=(np.frombuffer(b[:6*n],"<u2").reshape(n,3)/65535*2-1)*h+o+np.array(R[on]);t=np.frombuffer(b[9*n:],"<u2").reshape(-1,3)
    print(on,sl,n,k,len(t),t.max());fastobj(on+sl,v,t.tolist(),M_(sl,(236,120,30) if sl=="Cloth" else (34,44,92)))
bx=M_("bx",(240,204,160))
import room
for a,b in (((-1,-.5,-.2),(1,.5,1.8)),((1,-.5,-.95),(2,.5,1.8)),((-2,-.5,-.95),(-1,.5,1.8))): room.bx_(a,b,bx,.03)
room.light(3);room.camera((900,700),8,False,None,((0,12,1.2),(0,0,.9),62));shot("r/chk.png")
