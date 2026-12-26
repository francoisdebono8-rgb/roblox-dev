-- (DESIGN 27/12) The village's pieces set over the real streets, in a TEST PLACE, on this client only: nothing of this is in the game.
-- Every place is a wall that exists; what stands on the ground keeps out of the 24 rings (Shared/RoundVillage).
local K=workspace.NinjaDuelHub.District_Konoha.KonohaV2
local R=require(game.ReplicatedStorage.NinjaDuel.RoundVillage)
_G.cacherV=_G.cacherV or {}
if _G.village then _G.village:Destroy() end
local G=Instance.new("Folder");G.Name="DZVillage";_G.village=G;_G.propose=G
local V=Vector3.new
-- (27/12, 0 h 41, Francois: « moins d'elements de decor superficiels comme les tentes ») what tells a place stays (gate, sign, cloth, lantern, plant); what only fills it is out
local SANS={Caisses1=true,Caisses2=true,Tonneaux=true,Charrette=true,Parasol=true,Chat1=true,Chat2=true,Panneau=true,Mannequin=true,CordeLinge2=true,CerfsVolants=true,Pots=true,ToitJardin=true,Barque=true,Chiens=true,GrandeMarmite=true,Ruches=true}
local function P(name,...) if not SANS[name] then _G.poser(name,...) end end
local cast=RaycastParams.new();cast.FilterType=Enum.RaycastFilterType.Exclude
cast.FilterDescendantsInstances={workspace.KonohaFolk,workspace.KonohaRogues,workspace.KonohaLife,workspace.NinjaDuelHub.Masters,workspace.NinjaDuelHub.Thugs,table.unpack(_G.duo or {})}
local function y(x,z,top) local h=workspace:Raycast(V(x,top or 160,z),V(0,-(top or 160)-10,0),cast);return h and h.Position.Y or 0 end
local function face(x,yy,z,nx,nz) return CFrame.lookAt(V(x,yy,z),V(x-nx,yy,z-nz)) end   -- +z out of the wall
local function at(x,z,a,yy) return CFrame.new(x,yy or y(x,z),z)*CFrame.Angles(0,math.rad(a or 0),0) end
-- a piece on the house met from the middle of a street; `inn`: how far the drawn wall stands inside its box
local function rue(name,x,z,dir,yy,s,out,side) local h=workspace:Raycast(V(x,5,z),V(dir*80,0,0),cast);if not h then return end;local n=h.Normal;local q=h.Position-n*(h.Instance.Name=="HouseBox" and 2.6 or 0)+n*(out or 0)+n:Cross(Vector3.yAxis)*(side or 0);P(name,face(q.X,yy or 0,q.Z,n.X,n.Z),s) end
-- ---------------------------------------------------------------- nord : l'hopital
P("HopEntree",face(-30,.3,-3382,1,0),.86);P("HopDrap",face(-30,18,-3357.5,1,0),.92);P("HopDrap",face(-30,18,-3407,1,0),.92)
P("Draps",at(-118,-3454,0,81),1.05);P("Draps",at(-112,-3458,0,81),.9);P("ToitJardin",at(-150,-3412,90,81),1);P("Pots",at(-70,-3411,0,81),1.2);P("Drapeau",at(-52,-3458,0,81),.6)
P("Lierre1",face(-30,0,-3345,1,0),1.1);P("Pots",at(-26,-3400,90),.9)
-- le conseil
P("Drapeau",at(-36,-3556,0),1.15);P("Drapeau",at(40,-3556,180),1.15);P("Panneau",at(52,-3560,-20));for _,x in {-22,24} do for _,z in {-3540,-3518} do P("LanterneP",at(x,z,0),1.25) end end
-- l'academie
P("PortailAcademie",at(-203,-3504,62),1);P("Cloche",at(-190,-3535,0),1.15);P("Cible",face(-262,.3,-3541,0,1),1.1);P("Cible",face(-251,.3,-3540,.1,1),1.1);P("Mannequin",at(-239,-3532,12));P("CerfsVolants",at(-214,-3522,30,52),1.3);P("Lierre1",face(-277,.3,-3548,0,1),1.3);P("BuissonF",at(-196,-3544,0));P("BuissonV",at(-268,-3546,0),1.2)
-- ---------------------------------------------------------------- le stade
do local n=V(-.34,0,.94).Unit;local c=V(-393.2,0,-3444.4);local g=c+n*76;P("StadePorte",face(g.X,.3,g.Z,n.X,n.Z),.92)
	for i=1,18 do local a=math.rad(i*20+20);local q=c+V(math.cos(a),0,math.sin(a))*70;local top=y(q.X,q.Z);P("Nobori"..(i%3+1),face(q.X,math.max(top,21),q.Z,math.cos(a),math.sin(a)),.95) end
	for i=0,3 do for s=-1,1,2 do local q=g+n*(16+i*15)+n:Cross(Vector3.yAxis)*s*(20+i*1.5);P("Nobori"..((i+s)%3+1),face(q.X,.3,q.Z,n.X,n.Z)*CFrame.Angles(0,s<0 and math.pi or 0,0),1) end end
	for i=0,2 do local q=g+n*(16+i*15);P("Fanions",face(q.X,24,q.Z,n.X,n.Z),.68) end
	for k,v in {{"Charrette",36,24},{"Caisses1",30,-27},{"Parasol",52,-34},{"AuventR",0,0}} do if v[1]~="AuventR" then local q=g+n*v[2]+n:Cross(Vector3.yAxis)*v[3];P(v[1],face(q.X,.3,q.Z,n.X,n.Z)) end end
end
-- les bains
P("BainsPorche",face(-532,.3,-3291,0,1),1);P("BainsLanterne",at(-532,-3327,0,42),1.0);P("Vapeur",at(-532,-3327,0,66),1.5);P("Vapeur",at(-566,-3326,0,46),1.2);P("Vapeur",at(-498,-3326,40,46),1.1);P("Pin",at(-490,-3283,200),1);P("LanterneP",at(-552,-3274),1.2);P("LanterneP",at(-512,-3274),1.2);P("Lierre1",face(-485,.3,-3340,1,0),1.2);P("Tonneaux",at(-480,-3312,90));P("AuventB",face(-485.4,.3,-3312,1,0),1)
-- ---------------------------------------------------------------- centre : les commerces
P("RamenDevant",face(-55,.4,-3193,1,0),.9);P("Bol",at(-65,-3193,0,13.5),1.35);P("Vapeur",at(-66,-3193,0,24),.55);P("Pots",at(-50,-3208,90))
P("AuventV",face(-47.8,.4,-3075.3,.75,.66),1);P("Brochette",face(-56,18,-3082,.75,.66),1.25);P("Parasol",at(-26,-3108,30),.85);P("Caisses2",at(-38,-3098,60))
P("Grill",face(41.5,14,-3302,-.99,-.14),1.15);P("AuventO",face(41.8,.4,-3302,-.99,-.14),1);P("Vapeur",at(60,-3302,0,34),.7);P("Tonneaux",at(35,-3288,90));P("Caisses1",at(36,-3316,-80))
P("FleursDevant",face(52.4,.4,-3071.5,-.68,.73),.95);P("AuventB",face(52.8,3.2,-3071.1,-.68,.73),1.15);P("Lierre2",face(60.5,.4,-3064,-.68,.73),1.1);P("Pots",at(38,-3088,0),1.1)
P("CordeLinge",at(0,-3128,0,33),1.85);P("CordeLinge2",at(3,-3262,4,34),1.9);P("Parasol",at(33,-2850,20));P("Parasol",at(-34,-2938,60));P("Caisses1",at(28,-2868,30));P("Caisses2",at(-28,-2872,-30));P("Tonneaux",at(-47,-2906,0));P("Charrette",at(48,-2918,120));P("Chat1",at(-39,-2880,90,16));P("Panneau",at(-52,-2848,40))
rue("AuventR",0,-3034,-1,0,1);rue("Caisses1",0,-3050,-1,0,1,3);rue("Pots",0,-3024,-1,0,1,3)
-- ---------------------------------------------------------------- sud : la rue d'arrivee
rue("AuventR",4,-2280,-1,0,1,0,-7);rue("Caisses1",4,-2280,-1,0,1,3,8);rue("Pots",4,-2292,-1,0,1.1,3);rue("AuventB",4,-2284,1,0,1.1);rue("EnsKunai",4,-2284,1,12,1.2,0,12);rue("Tonneaux",4,-2296,1,0,1,3,2);rue("AuventO",4,-2320,-1,0,1.1);rue("EnsFil",4,-2320,-1,11,1.15,0,-11);rue("Pots",4,-2334,-1,0,1,3);rue("Lierre2",4,-2322,1,0,1.1,.2,8)
P("CordeLinge",at(2,-2352,0,30),1.7);P("CordeLinge2",at(4,-2246,3,32),1.7);P("Charrette",at(27,-2262,80));P("Parasol",at(-24,-2256,20),.95);P("Panneau",at(26,-2150,-60));P("Chat2",at(-40,-2284,0,y(-40,-2284)),1.1);P("Caisses2",at(30,-2352,-60));P("LanterneP",at(-25,-2140),1.3);P("LanterneP",at(29,-2140),1.3);P("BuissonF",at(-27,-2304));P("BuissonV",at(33,-2310))
-- le cimetiere
for _,p in K:GetDescendants() do if p.Name=="LIEU_18_cimetiere__uni_pierre" then _G.cacherV[p]=_G.cacherV[p] or 0 end end
do local c=CFrame.new(-432,.8,-2312)*CFrame.Angles(0,math.rad(42),0);P("Memoire",c*CFrame.new(0,0,-16),1.15)
	for i=-3,3 do for j=-2,3 do if i~=0 and not (math.abs(i)<=1 and j<=-1) then P("Stele"..((i*2+j)%4+1),c*CFrame.new(i*13,0,j*15+6)*CFrame.Angles(0,((i*7+j*3)%5-2)*.04,0),1.05) end end end
	for _,v in {{-48,-34,1},{44,-40,1.1},{-54,30,.95},{58,26,1.05}} do P("Erable",c*CFrame.new(v[1],0,v[2])*CFrame.Angles(0,v[1],0),v[3]) end
	for j=0,3 do for s=-1,1,2 do P("LanterneP",c*CFrame.new(s*6.5,0,j*15+4),1) end end
	for i=1,40 do local a=i*2.4;P(i%4==0 and "BuissonV" or "HerbesV",c*CFrame.new(math.cos(a)*(20+i*1.1),0,math.sin(a)*(20+i*1.1)),.8) end
end
-- ---------------------------------------------------------------- lac et entrainement
P("Ponton",CFrame.new(-268,.4,-2700)*CFrame.Angles(0,math.rad(-60),0),1.1);P("Barque",CFrame.new(-286,.9,-2672)*CFrame.Angles(0,.8,0),1.1);P("Nenuphars",CFrame.new(-306,1.15,-2694),1.3);P("Nenuphars",CFrame.new(-262,1.15,-2664),1.1)
for _,p in K:GetDescendants() do if p.Name:find("^terrain3_c1[012]__") or p.Name:find("^terrain3_c2__") then _G.cacherV[p]=_G.cacherV[p] or 0 end end
for i,v in {{-158,-2530,60},{-166,-2540,70},{-160,-2560,90}} do P("Cible",at(v[1],v[2],v[3]),1.2) end
P("Mannequin",at(-150,-2508,30),1.15);P("Mannequin",at(-141,-2500,10),1.15);P("Panneau",at(-116,-2592,160));P("Nobori2",at(-60,-2560,90));P("Nobori1",at(-60,-2490,90))
-- ---------------------------------------------------------------- est : la rive des artisans
_G.est=_G.est or {}
P("Teintures",CFrame.new(330,.3,-2846)*CFrame.Angles(0,math.rad(20),0),1.1);P("Teintures",CFrame.new(352,.3,-2906)*CFrame.Angles(0,math.rad(8),0),1);P("Barque",CFrame.new(392,1,-2862)*CFrame.Angles(0,.5,0),1.1);P("Caisses2",at(344,-2876,20));P("Tonneaux",at(338,-2870,0))
-- ---------------------------------------------------------------- les sept domaines : une porte, un signe, une plante, une vie
local D={{"Lune",471,-3529,.6,-.8},{"Vague",-557,-2941,0,1},{"Patte",471,-3119,-.09,-1},{"Marmite",610,-2715,.68,.73},{"Bois",511,-2301,.63,.78},{"Fleur",299,-2172,.44,.9},{"Ruche",-673,-2511,-.81,.59}}
for i,d in D do local n=V(d[4],0,d[5]).Unit;local r=n:Cross(Vector3.yAxis);local c=V(d[2],0,d[3])+n*2
	local function w(a,b) local q=c+n*a+r*b;return face(q.X,.3,q.Z,n.X,n.Z) end
	P("Portail"..d[1],w(0,0),1.15);P("Pin",w(-10,-30)*CFrame.Angles(0,0,0),1.0);P("Pots",w(4,-17));P("LanterneP",w(9,14),1.1);P("LanterneP",w(9,-14),1.1);P(i%2==0 and "Lierre2" or "Lierre1",w(-1.0,32),.62);P("BuissonV",w(3,24));P("BuissonF",w(3,-25))
end
G.Parent=workspace
_G.avantV=function(b) for p in _G.cacherV do p.LocalTransparencyModifier=if b then 0 else 1 end;G.Parent=if b then nil else workspace end
_G.avantV(false)
local n=0;for _,p in G:GetDescendants() do if p:IsA("MeshPart") then n+=1 end end
return n
