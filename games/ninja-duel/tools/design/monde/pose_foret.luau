-- (DESIGN 27/12) The forest's pieces set over the real one, in a TEST PLACE, on this client only: nothing here is in the game.
-- Run on a playing client once pose.luau has built the kit. _G.avant(true|false): the forest as it is, or as proposed.
local F=workspace.NinjaDuelHub.Forest
_G.cacher=_G.cacher or {}
local function hide(p) if p:IsA("BasePart") and not _G.cacher[p] then _G.cacher[p]=p.LocalTransparencyModifier end end
for _,p in F:GetDescendants() do if p:IsA("BasePart") and not p:FindFirstAncestor("ForestBandit") and p.Name~="Ground" and p.Name~="Edge" then hide(p) end end
for _,p in workspace.NinjaDuelHubDress:GetDescendants() do if p:IsA("BasePart") and p.Position.Z>-2030 then hide(p) end end
if _G.tard then _G.tard:Disconnect() end
_G.tard=workspace.NinjaDuelHubDress.DescendantAdded:Connect(function(p) task.defer(function() if p:IsA("BasePart") and p.Position.Z>-2030 then hide(p);p.LocalTransparencyModifier=_G.foret and _G.foret.Parent and 1 or 0 end end) end) -- (the game's own trees may come after)
if _G.foret then _G.foret:Destroy() end
local G=Instance.new("Folder");G.Name="DZForet";_G.foret=G;_G.propose=G
local S=1.95;local function w(x,z,y) return CFrame.new(x*S,y or 0,z*S-2400) end;local rnd=Random.new(7)
local GI={{-18,398},{18,374},{-34,352},{-36,312},{-19,288},{18,268},{-19,250},{36,322},{44,286}} -- Hub.GIANTS
for i,g in GI do _G.poser("Tronc"..((i-1)%3+1),w(g[1],g[2])*CFrame.Angles(0,i*1.3,0));_G.poser("Cime"..((i*2)%3+1),w(g[1],g[2],103)*CFrame.Angles(0,i*.9,0)) end
for _,p in {{1,2},{2,3},{3,4},{4,5},{5,6},{6,7},{6,9},{9,8}} do local a,b=w(GI[p[1]][1],GI[p[1]][2]).Position,w(GI[p[2]][1],GI[p[2]][2]).Position;_G.poser("Branche",CFrame.lookAt((a+b)/2,b)+Vector3.new(0,22*S,0),Vector3.new(1,1,((b-a).Magnitude-2*3.4*S)/60)) end
local k=0
for _,t in F:GetChildren() do if t.Name=="Tree" and t:IsA("Model") then k+=1;local p=t:FindFirstChild("Tree");_G.poser("Arbre"..(k%3+1),CFrame.new(p.Position.X,0,p.Position.Z)*CFrame.Angles(0,rnd:NextNumber(0,6),0),rnd:NextNumber(.85,1.2)) end end
-- (27/12, 0 h 41, Francois: « moins d'elements de decor superficiels comme les tentes ») no camp, no fallen trunks, no stump, no signpost, no mushrooms: trees, path, plants, rocks, three lanterns, the rope
_G.poser("Sentier",CFrame.new(0,.24,-1828.6));_G.poser("Sol",CFrame.new(0,.1,-1790))
for _,p in workspace.NinjaDuelHub.District_Konoha.KonohaV2:GetDescendants() do if p.Name=="route_0__terre_battue" then hide(p) end end -- the village's own road, 54 studs wide, runs out through the gate
local C=Vector3.new(0,0,330*S-2400);local n=0
local function free(x,z,m) return math.abs(x)>9+m and (Vector3.new(x,0,z)-C).Magnitude>50+m end
for i=1,620 do local side=rnd:NextInteger(0,1)*2-1;local x=side*(9+rnd:NextNumber()^1.8*75);local z=rnd:NextNumber(-1975,-1610)
	if free(x,z,1) then local r=rnd:NextNumber();local cf=CFrame.new(x,0,z)*CFrame.Angles(0,rnd:NextNumber(0,6),0);n+=1
		if r<.56 then _G.poser(rnd:NextNumber()<.5 and "Herbes1" or "Herbes2",cf,rnd:NextNumber(.7,1.2)) elseif r<.76 then _G.poser(rnd:NextNumber()<.5 and "Fougere1" or "Fougere2",cf,rnd:NextNumber(.65,1.1)) elseif r<.89 then _G.poser("Buisson"..rnd:NextInteger(1,3),cf,rnd:NextNumber(.9,1.5)) elseif r<.96 then _G.poser("Rocher"..rnd:NextInteger(1,3),cf,rnd:NextNumber(.7,1.4)) end end end
for i=1,64 do local a=i/64*math.pi*2;local r=48+rnd:NextNumber(0,4);local x,z=r*math.cos(a),C.Z+r*math.sin(a);if math.abs(x)>12 then _G.poser(i%4==0 and "Bord1" or (i%3==0 and "Fougere1" or "Herbes2"),CFrame.new(x,0,z)*CFrame.Angles(0,-a+1.57,0),rnd:NextNumber(.8,1.2)) end end
for z=-1965,-1620,15 do for s=-1,1,2 do if math.abs(z-C.Z)>50 then _G.poser(rnd:NextNumber()<.45 and "Bord1" or "Herbes1",CFrame.new(s*(8.4+rnd:NextNumber(0,1.6)),0,z+rnd:NextNumber(-5,5))*CFrame.Angles(0,1.57,0)) end end end
_G.poser("Lanterne",CFrame.new(12,0,-1690)*CFrame.Angles(0,-1.2,0),1.15);_G.poser("Lanterne",CFrame.new(-12.5,0,-1846)*CFrame.Angles(0,1.2,0),1.15);_G.poser("Lanterne",CFrame.new(12,0,-1925)*CFrame.Angles(0,-1,0),1.15)
_G.poser("Corde",CFrame.new(3,40,-1696)*CFrame.Angles(0,.1,0),Vector3.new(1.05,1,1))
G.Parent=workspace
_G.fg=_G.fg or F.Ground.Color
_G.avant=function(b) for p,v in _G.cacher do p.LocalTransparencyModifier=if b then v else 1 end;_G.foret.Parent=if b then nil else workspace;F.Ground.Color=if b then _G.fg else Color3.fromRGB(68,102,50) end
_G.avant(false)
local parts=0;for _,p in G:GetDescendants() do if p:IsA("MeshPart") then parts+=1 end end
return {k,n,parts}
