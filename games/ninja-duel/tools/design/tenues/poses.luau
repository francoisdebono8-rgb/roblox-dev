local fs=require("@lune/fs");local serde=require("@lune/serde")
local H=require("../../../tests/Harness")
local A=H.load("Client/AuthoredMotion")
local clips={}
local L={"Idle","Guard","Guard.Step.F","Guard.Step.L","Guard.Impact","Run.F","Sprint","Walk.F","Dash.F","Light1","Light2","Light3","Light4","Heavy","Launcher","KneeStrike","Sweep","FlyingKick","DashAttack","AirSpike","Throw","Grab","Hit.Body","Hit.Head","Knockdown","Down","Getup","Launched","Jump.Leap","Land","Parkour.WallRun","Parkour.Fly.Front","Chidori.Form","Chidori.Hold","ChidoriThrust"}
for _,c in L do table.insert(clips,"Lion."..c) end
for _,k in {"Leaf","GentleFist","Legion","Sand","Copycat","Mirage","Flashstep"} do for _,c in {"Idle","Guard","Heavy","Light1","Light3","Run.F"} do if A.data[k.."."..c] then table.insert(clips,k.."."..c) end end end
for _,c in {"Victory.Bow","Victory.ToTheSky","Emote.Stretch","Emote.Meditate","Emote.Laugh"} do table.insert(clips,c) end
local out={}
for _,c in clips do
	local T=A.length(c);if not T or T==0 then print("no",c) continue end
	local o={} local N=8
	for i=0,N-1 do local p={};for n,cf in A.sample(c,T*(i+.5)/N) or {} do p[n]={cf:GetComponents()} end;o[i+1]=p end
	out[c]=o
end
fs.writeFile("/tmp/cz/poses.json",serde.encode("json",out))
local O=H.load("Shared/OutfitMeshes")
local P={}
for m,list in O.Models do local r={} for _,p in list do table.insert(r,{on=p.on,slot=p.slot,o=p.o,h=p.h,n=p.n,m=p.m,d=p.d,flip=p.flip or false,mat=p.mat}) end P[m]=r end
fs.writeFile("/tmp/cz/models.json",serde.encode("json",{models=P,items=O.Items,new=O.NewSlots,cat=O.Catalog,sets=O.Sets}))
local C={}
for i=1,10 do for _,row in H.load("Client/ClothData"..i) do local p=row[4] table.insert(C,{model=row[1],on=row[2],slot=row[3],o=p.o,h=p.h,n=p.n,m=p.m,d=p.d}) end end
fs.writeFile("/tmp/cz/cloth_std.json",serde.encode("json",C))
print("ok",#C)
