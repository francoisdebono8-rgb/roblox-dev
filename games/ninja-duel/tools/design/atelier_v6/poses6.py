# What he does when an entry of the menu is under the hand: keys of joints (degrees: pitch, yaw, roll), seen here in cel, written to src/Client/MenuPoses.luau
import sys;sys.path.insert(0,"/tmp/dz/v5")
from poses3 import *
REST=dict(Waist=(-1,2,-3.6),Neck=(2,-13,1.5),Right=(4,0,7),Left=(-3,0,-8),RightElbow=(13,0,0),LeftElbow=(16,0,0),RightWrist=(3,0,-3),LeftWrist=(4,0,3))
def E(root=(0,0,0),rr=(0,0,0),**k): o=dict(REST);o.update(k);o["Root"]=(root,rr);return o
LEG=dict(RightHip=(27,-6,4),LeftHip=(34,6,-8),RightKnee=(-52,0,0),LeftKnee=(-54,0,0),RightAnkle=(26,0,-4),LeftAnkle=(22,0,6))
SW=dict(RightHip=(44,-10,12),LeftHip=(-14,16,-16),RightKnee=(-62,0,0),LeftKnee=(-38,0,0),RightAnkle=(20,0,-10),LeftAnkle=(50,-6,12))
K6={
"Guard":E((0,-.62,0),(-6,-24,0),Waist=(-10,-10,3),Neck=(8,30,-2),Right=(66,8,-8),RightElbow=(66,0,-14),Left=(40,-10,12),LeftElbow=(104,0,14),**SW),
"GuardLow":E((0,-.74,0),(-8,-26,0),Waist=(-13,-12,4),Neck=(10,33,-3),Right=(60,8,-6),RightElbow=(74,0,-16),Left=(34,-10,14),LeftElbow=(110,0,14),**SW),
"Look":E((-.12,-.10,0),(0,2,-2.6),Waist=(2,16,3),Neck=(3,20,-3),Right=(112,-6,-34),RightElbow=(96,0,-14),Left=(-6,0,-10),LeftElbow=(24,0,0),**LEG),
"LookBack":E((.12,-.12,0),(0,-2,2.6),Waist=(2,-20,-3),Neck=(3,-38,3),Right=(118,-14,-50),RightElbow=(90,0,-10),Left=(-6,0,-10),LeftElbow=(24,0,0),**LEG),
"Coin":E((.10,-.10,0),(0,-3,2.4),Waist=(-3,-4,-3),Neck=(-14,-8,6),Right=(19,17,-22),RightElbow=(60,17,-7),RightWrist=(9,38,33),Left=(-6,0,-16),LeftElbow=(42,0,18),**LEG),   # (reach6.py)
"CoinUp":E((.10,-.02,0),(0,-3,2.4),Waist=(2,-4,-3),Neck=(14,-6,4),Right=(30,18,-19),RightElbow=(60,17,-5),RightWrist=(9,36,31),Left=(-6,0,-16),LeftElbow=(42,0,18),**LEG),
"Point":E((-.10,-.14,0),(-2,-14,-2),Waist=(-3,-14,2),Neck=(4,-10,-2),Right=(84,-6,16),RightElbow=(8,0,0),Left=(-14,0,-14),LeftElbow=(52,0,14),**LEG),
"Seal":E((0,-.24,0),(0,0,0),Waist=(-6,-2,0),Neck=(-6,4,0),Right=(32,33,-9),RightElbow=(41,25,10),RightWrist=(40,40,33),Left=(32,-33,9),LeftElbow=(41,-25,-10),LeftWrist=(40,-40,-33),**LEG),
"Listen":E((-.10,-.12,0),(0,6,-2.4),Waist=(-3,8,5),Neck=(4,10,11),Right=(70,-20,10),RightElbow=(125,10,-45),RightWrist=(-32,19,35),Left=(-15,-19,-16),LeftElbow=(42,-7,45),LeftWrist=(-8,0,16),**LEG),
"ListenOn":E((-.10,-.18,0),(-2,8,-3.4),Waist=(-9,10,7),Neck=(9,14,15),Right=(68,-20,12),RightElbow=(125,10,-45),RightWrist=(-32,19,35),Left=(-15,-19,-16),LeftElbow=(46,-7,45),LeftWrist=(-8,0,16),**LEG),
# (the dressing room: he looks at what he tries, where it is on him)
"Down":E((.10,-.14,0),(-2,-4,2),Waist=(-12,-6,-3),Neck=(-22,-6,3),Right=(-10,0,16),RightElbow=(26,0,0),Left=(-14,0,-18),LeftElbow=(32,0,0),**LEG),
"DownOn":E((.16,-.10,0),(-3,-6,4),Waist=(-14,-8,-5),Neck=(-24,-4,4),Right=(-16,0,22),RightElbow=(34,0,0),Left=(-18,0,-20),LeftElbow=(38,0,0),RightHip=(58,-6,8),LeftHip=(12,6,-6),RightKnee=(-58,0,0),LeftKnee=(-22,0,0),RightAnkle=(6,0,-4),LeftAnkle=(10,0,6)),
"Heel":E((-.16,-.08,0),(-2,10,-4),Waist=(-8,14,4),Neck=(-20,26,-6),Right=(14,0,20),RightElbow=(30,0,0),Left=(-22,0,-18),LeftElbow=(34,0,0),RightHip=(12,-6,8),LeftHip=(-4,8,-8),RightKnee=(-20,0,0),LeftKnee=(-62,0,0),RightAnkle=(8,0,-4),LeftAnkle=(-14,0,4)),
"Fist":E((.06,-.16,0),(0,-6,1),Waist=(-6,-8,-2),Neck=(-15,-12,4),Right=(34,6,-12),RightElbow=(96,0,-18),RightWrist=(6,30,0),Left=(20,-6,8),LeftElbow=(104,0,16),LeftWrist=(6,-30,0),**LEG),
"FistOn":E((.06,-.24,0),(0,-8,1),Waist=(-9,-10,-2),Neck=(-14,-14,5),Right=(42,6,-14),RightElbow=(110,0,-18),RightWrist=(10,-24,0),Left=(28,-6,10),LeftElbow=(112,0,16),LeftWrist=(10,24,0),**LEG),
"Over":E((.08,-.12,0),(0,8,2),Waist=(-2,26,2),Neck=(3,48,-8),Right=(-10,0,14),RightElbow=(22,0,0),Left=(8,0,-14),LeftElbow=(28,0,0),**LEG),
"SideA":E((.06,-.12,0),(0,2,1.5),Waist=(-1,8,-3),Neck=(4,34,-5),**LEG),
# (26/12, V8: what he does with an aura, a chakra, a title, a frame; a second answer for each entry of the menu)
"Gather":E((0,-.62,0),(-4,0,0),Waist=(-22,0,0),Neck=(-16,0,0),Right=(-14,0,20),RightElbow=(48,0,-10),Left=(-14,0,-20),LeftElbow=(48,0,10),RightHip=(52,-10,14),LeftHip=(46,10,-16),RightKnee=(-78,0,0),LeftKnee=(-72,0,0),RightAnkle=(28,0,-10),LeftAnkle=(28,0,12)),
"Power":E((0,-.16,0),(2,0,0),Waist=(8,-4,0),Neck=(-4,4,0),Right=(6,0,34),RightElbow=(66,0,-28),Left=(2,0,-36),LeftElbow=(70,0,28),RightHip=(16,-6,14),LeftHip=(10,8,-16),RightKnee=(-30,0,0),LeftKnee=(-26,0,0),RightAnkle=(12,0,-12),LeftAnkle=(14,0,14)),
"PowerOn":E((0,-.22,0),(1,0,0),Waist=(5,-4,0),Neck=(-7,5,0),Right=(9,0,38),RightElbow=(72,0,-30),Left=(5,0,-40),LeftElbow=(76,0,30),RightHip=(20,-6,14),LeftHip=(14,8,-16),RightKnee=(-38,0,0),LeftKnee=(-34,0,0),RightAnkle=(16,0,-12),LeftAnkle=(18,0,14)),
"Palm":E((.08,-.12,0),(0,-3,2),Waist=(2,-6,-2),Neck=(6,-14,-5),Right=(58,-6,14),RightElbow=(48,0,18),RightWrist=(-24,0,0),Left=(-6,0,-13),LeftElbow=(24,0,0),**LEG),
"PalmOn":E((.10,-.16,0),(0,-3,2.6),Waist=(0,-8,-3),Neck=(-10,-16,-3),Right=(50,-6,12),RightElbow=(58,0,18),RightWrist=(-18,0,0),Left=(-4,0,-14),LeftElbow=(28,0,0),**LEG),
"Cross":E((-.06,-.12,0),(0,2,-2),Waist=(3,2,2),Neck=(-3,8,3),Right=(38,34,-6),RightElbow=(84,0,-34),Left=(34,-34,6),LeftElbow=(92,0,34),**LEG),
"CrossOn":E((-.06,-.16,0),(-1,2,-2),Waist=(0,2,2),Neck=(-14,9,3),Right=(36,34,-6),RightElbow=(86,0,-34),Left=(32,-34,6),LeftElbow=(94,0,34),**LEG),
# (the great moments: victory, defeat, the poster, the passage of a rank; not used by the menu yet)
"Win":E((0,-.10,0),(4,-6,0),Waist=(6,-8,4),Neck=(8,8,-6),Right=(168,0,10),RightElbow=(18,0,0),Left=(20,0,-26),LeftElbow=(96,0,0),**LEG),
"WinOn":E((0,-.02,0),(6,-6,0),Waist=(9,-8,5),Neck=(12,8,-7),Right=(176,0,8),RightElbow=(8,0,0),Left=(26,0,-26),LeftElbow=(104,0,0),**LEG),
"Kneel":E((0,-1.56,0),(-10,-20,0),Waist=(-42,8,8),Neck=(4,-2,-10),Right=(58,10,16),RightElbow=(58,0,-34),RightWrist=(-24,0,10),Left=(54,0,-6),LeftElbow=(2,0,0),LeftWrist=(10,0,0),RightHip=(94,0,6),RightKnee=(-86,0,0),LeftHip=(12,0,-8),LeftKnee=(-92,0,0),LeftAnkle=(-20,0,0),RightAnkle=(2,0,-2)),
# (26/12, seen on his own body in Studio: with both arms hanging he looked put down, not beaten) a fist to the ground, the other
# forearm by the raised knee, turned to the word, the head comes up again: he will ask for his revenge
"KneelOn":E((0,-1.56,0),(-14,-20,0),Waist=(-34,8,8),Neck=(20,-2,-10),Right=(58,10,16),RightElbow=(64,0,-34),RightWrist=(-24,0,10),Left=(50,0,-6),LeftElbow=(2,0,0),LeftWrist=(10,0,0),RightHip=(98,0,6),RightKnee=(-86,0,0),LeftHip=(16,0,-8),LeftKnee=(-92,0,0),LeftAnkle=(-20,0,0),RightAnkle=(2,0,-2)),
"SideB":E((-.06,-.12,0),(0,-2,-1.5),Waist=(-1,-8,3),Neck=(3,-36,6),**LEG),
}
def rot(e): return Matrix.Rotation(math.radians(e[1]),3,"Y")@Matrix.Rotation(math.radians(e[0]),3,"X")@Matrix.Rotation(math.radians(e[2]),3,"Z")
def quat(k):
    o={}
    for n in PIV:
        if n=="Root": t,r=K6[k][n];o[n]=(rot(r).to_quaternion(),t)
        else: o[n]=(rot(K6[k].get(n,(0,0,0))).to_quaternion(),(0,0,0))
    return o
# (feet where they were: his soles stay on the ground, the page's own actor sees to it)
NM={"Right":"RightShoulder","Left":"LeftShoulder"}
def lua():
    o="-- Generated by tools/design/atelier_v6/poses6.py (DESIGN 26/12). Do not edit: re-run the script.\n-- What he does when an entry of the menu is under the hand (Client/MenuScene): joint -> its turn.\nlocal function q(x,y,z,w) return CFrame.new(0,0,0,x,y,z,w) end\nreturn {\n"
    for k in K6:
        Q=quat(k);f=lambda a:"q(%.4f,%.4f,%.4f,%.4f)"%(a.x,a.y,a.z,a.w);o+="\t%s={Root=CFrame.new(%.3f,%.3f,%.3f)*%s"%(k,*Q["Root"][1],f(Q["Root"][0]))+"".join(",%s=%s"%(NM.get(n,n),f(Q[n][0])) for n in PIV if n!="Root")+"},\n"
    open("/home/claude/roblox-dev/games/ninja-duel/src/Client/MenuPoses.luau","w").write(o+"}\n")
def chain2(A):
    M={}
    def g(n):
        if n in M: return M[n]
        q_,t=A[n];T=lambda v:Matrix.Translation(Vector(v));par=g(CH[n]) if n in CH else Matrix.Identity(4);M[n]=par@T(PIV[n])@T(t)@q_.to_matrix().to_4x4()@T([-x for x in PIV[n]]);return M[n]
    for n in PIV: g(n)
    return M
if __name__=="__main__":
    lua()
    if "--lua" in sys.argv: sys.exit()
    FC=dict(Guard="focus",GuardLow="focus",Look="look_far",LookBack="look_far",Coin="look",CoinUp="wow",Point="joy",Seal="shut",Listen="look",ListenOn="look",Down="look",DownOn="look",Heel="look",Fist="look",FistOn="joy",Over="smug",SideA="smug",SideB="smug",Gather="focus",Power="focus",PowerOn="focus",Palm="joy",PalmOn="look",Cross="smug",CrossOn="shut",Win="joy",WinOn="joy",Kneel="tired",KneelOn="tired");L=[]
    for k in K6:
        if len(sys.argv)>1 and k not in sys.argv[1].split(","): continue
        wipe();person(chain2(quat(k)),FC[k],"HairShort","tunic",None,True,HAIRC);cel("po",(3.6,11.4,.8),(0,0,.05),46,(.6,.7,.6),420,"w.png");a=cv2.imread("w.png",-1);q_=a[...,3:]/255;b=(a[...,:3]*q_+215*(1-q_)).astype(np.uint8).copy();cv2.putText(b,k,(6,22),0,.7,(0,0,200),2);L.append(b);print("OK",k,flush=True)
    while len(L)%4: L.append(L[0]*0+215)
    cv2.imwrite("po6.jpg",np.vstack([np.hstack(L[i:i+4]) for i in range(0,len(L),4)]))
