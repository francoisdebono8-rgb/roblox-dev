-- Nobody is seen in somebody else's body (01/01/2027, François, playing: « sous le premier bandit on voit Lee apparaître puis
-- disparaître, ça rend le jeu sale, vérifie tout ce genre de défaut »). Two kinds of people are made on a kit's body and drawn by each
-- screen: the rogues (Client/KonohaRogueFX) and the Ōtsutsuki (Client/BossFX). Their bodies arrive here as they do in the game, piece
-- by piece, and are looked at on every frame: nothing of the kit, ever; then themselves. The small heads of the duel and its poster
-- wait for them, and for whoever is still being dressed (Client/Dressed). How they look is a Studio check.
local H=require("./Harness")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
-- ---- a world whose things arrive, one frame after another
local instance=H.stubScene()
local function new(class)
	local o=instance(class)
	local mt=getmetatable(o)
	local set=mt.__newindex
	rawset(o,"heard",{})
	rawset(o,"DescendantAdded",{Connect=function(_,fn) table.insert(o.heard,fn);return {Disconnect=function() end} end})
	rawset(o,"watch",{})
	rawset(o,"GetPropertyChangedSignal",function(_,k) return {Connect=function(_,fn) o.watch[k]=o.watch[k] or {};table.insert(o.watch[k],fn) end} end)
	rawset(o,"WaitForChild",function(self,name) return self:FindFirstChild(name) end)
	rawset(o,"IsA",function(self,q) return q==self.ClassName or q=="Instance" or (q=="BasePart" and (self.ClassName=="Part" or self.ClassName=="MeshPart")) end)
	mt.__newindex=function(t,k,v)
		set(t,k,v)
		for _,fn in t.watch[k] or {} do fn() end
		if k=="Parent" and v then
			local come={t};for _,d in t:GetDescendants() do table.insert(come,d) end
			local up=v
			while up do for _,fn in rawget(up,"heard") or {} do for _,d in come do fn(d) end end;up=up.Parent end
		end
	end
	if class=="SurfaceGui" or class=="Highlight" then o.Enabled=true end
	if class=="Decal" then o.Transparency=0 end
	if class=="Part" or class=="MeshPart" or class=="Decal" then o.LocalTransparencyModifier=0 end
	return o
end
H.envBase.Instance={new=new}
local world=new("Folder");world.Name="Workspace"
H.envBase.workspace=world
local now,queue=0,{}
local function resume(co,...) local ok,err=coroutine.resume(co,...);if not ok then error(err,0) end end
H.envBase.task={
	spawn=function(f,...) resume(coroutine.create(f),...) end,
	defer=function(f,...) table.insert(queue,{at=now,co=coroutine.create(f),args=table.pack(...)}) end,
	delay=function(t,f,...) table.insert(queue,{at=now+t,co=coroutine.create(f),args=table.pack(...)}) end,
	wait=function(t) table.insert(queue,{at=now+math.max(t or 0,1/60),co=coroutine.running(),args={n=0}});return coroutine.yield() end}
local function due()
	local more=true
	while more do
		more=false
		for i,q in table.clone(queue) do
			if q.at<=now then table.remove(queue,table.find(queue,q));more=true;resume(q.co,table.unpack(q.args,1,q.args.n)) end
		end
	end
end
-- ---- a body of the duel made on a kit: the rig, the kit's own pieces, its drawn face
local CF=H.C
local BONES={"UpperTorso","LowerTorso","Head","LeftUpperArm","LeftLowerArm","LeftHand","LeftUpperLeg","LeftLowerLeg","LeftFoot",
	"RightUpperArm","RightLowerArm","RightHand","RightUpperLeg","RightLowerLeg","RightFoot"}
local function body()
	local m=new("Model");m.Name="AIFighter"
	local function part(name) local p=new("Part");p.Name=name;p.CFrame=CF.new(0,0,0);p.Size=H.V.new(1,1,1);p.Transparency=0;p.Parent=m;return p end
	part("HumanoidRootPart").Transparency=1
	for _,b in BONES do part(b) end
	m.LeftHandHidden=nil
	part("Kit__Hair");part("Kit__Coat");part("Glass").Transparency=.4
	for _,plate in {"FaceEye","FaceMouth"} do local p=part(plate);p.Transparency=1;local g=new("SurfaceGui");g.Name="Drawing";g.Parent=p end
	local face=new("Decal");face.Name="face";face.Parent=m:FindFirstChild("Head")
	return m
end
-- What is seen of him: part by part.
local function seen(m)
	local out={}
	for _,d in m:GetDescendants() do
		local on=if d:IsA("BasePart") then d.Name~="HumanoidRootPart" and d.Transparency<1 and (d.LocalTransparencyModifier or 0)<.99
			elseif d:IsA("SurfaceGui") then d.Enabled else d:IsA("Decal") and d.Transparency<1 and d.LocalTransparencyModifier<.99
		if on then table.insert(out,if d:IsA("SurfaceGui") then d.Parent.Name else d.Name) end
	end
	table.sort(out)
	return out
end
local World=H.load("Server/World")
local Dressed=H.load("Client/Dressed")
local MeshKit=H.load("Client/MeshKit")
-- (a mesh takes a few frames to come)
MeshKit.build=function(spec) H.envBase.task.wait(.1);local p=new("MeshPart");p.Name=spec.name;p.Transparency=0;p.Clone=function() local c=new("MeshPart");c.Name=spec.name;c.Transparency=0;return c end;return p end
-- The body comes into the world in two halves, two frames apart; `look` is called on every frame.
local function arrive(m,look)
	local duels=world:FindFirstChild("NinjaDuels")
	if not duels then duels=new("Folder");duels.Name="NinjaDuels";duels.Parent=world end
	local duel=new("Folder");duel.Name="Duel_1";duel.Parent=duels
	local late={}
	for i,c in m:GetChildren() do if i%2==0 then table.insert(late,c);c.Parent=nil end end
	m.Parent=duel
	for f=1,90 do
		if f==3 then for _,c in late do c.Parent=m end end
		due();look(f,m);now+=1/60
	end
end

test("the server: nothing of the kit to be seen on them, and a screen that cannot draw them shows the kit's body as it was",function()
	local m=body()
	local was=table.concat(seen(m)," ")
	World.unseen(m)
	assert(#seen(m)==0,"seen: "..table.concat(seen(m)," "))
	assert(Dressed.ready(m,0)==true,"someone without a mark waits")
	m:SetAttribute("NinjaBoss","Otsutsuki")
	assert(Dressed.ready(m,0)==false,"ready before he is dressed")
	Dressed.plain(m)
	assert(table.concat(seen(m)," ")==was,"not as it was: "..table.concat(seen(m)," "))
	assert(Dressed.ready(m,0)==true,"shown, and still waited for")
	-- and before the world has him, whoever makes him (the order is the whole point)
	local src=require("@lune/fs").readFile("src/Server/World.luau")
	local rig=string.match(src,"function World%.rig%(.-\nend\n")
	assert(rig and string.find(rig,"World.unseen(model)",1,true)<string.find(rig,"model.Parent=parent",1,true),"hidden once he is there")
	assert(string.find(rig,"SetAttribute(key,value)",1,true)<string.find(rig,"model.Parent=parent",1,true),"marked once he is there")
end)

test("a rogue in a duel: never the kit, on no frame, and himself before the third of a second",function()
	local Bandit=H.load("Client/BanditBody")
	local Look=H.load("Shared/BanditLook")
	local ids={Bandit={}}
	for _,p in Look.Pieces.Bandit do ids.Bandit[p[1]]={"rbxassetid://1",p[9]} end
	Bandit.list=Bandit.specs(Look,ids)
	Bandit.build=MeshKit.build
	H.load("Shared/Config").Hub.Enabled=true
	local RS=H.envBase.game:GetService("ReplicatedStorage")
	local get=H.envBase.game.GetService
	H.envBase.game.GetService=function(self,name) if name=="ReplicatedStorage" then return {NinjaDuel=RS.NinjaDuel,WaitForChild=function(_,k) return RS[k] end} end;return get(self,name) end
	-- (what Rogue.start asks the game's folder for: its settings, no racket here)
	local shared=RS.NinjaDuel
	local wait=rawget(shared,"WaitForChild")
	rawset(shared,"WaitForChild",function(_,k) return if k=="Config" then shared.Config else nil end)
	-- (read from the disk before: a file read inside one of our threads would leave it to Lune's own)
	for _,name in {"OutfitDress","AuthoredMotion","KonohaFolkFX"} do H.load("Client/"..name) end
	local Rogue=H.load("Client/KonohaRogueFX")
	Rogue.start();due()
	assert(world:FindFirstChild("KonohaRogues"),"the rogues did not start")
	local first
	local m=World.unseen(body());m:SetAttribute("NinjaRogueLook",true)
	arrive(m,function(f)
		for _,name in seen(m) do assert(string.sub(name,1,6)=="Bandit","frame "..f..": "..name.." of the kit is seen") end
		if #seen(m)>0 and not first then first=f end
		if #seen(m)>0 then assert(#seen(m)==16 and Dressed.ready(m)==true,"frame "..f..": half of him") else assert(Dressed.ready(m,0)==false,"frame "..f..": his picture is taken too soon") end
	end)
	assert(first and first<=20,"himself at frame "..tostring(first))
	-- the next one does not wait for anything: in the frame all of him is there
	first=nil
	local next_=World.unseen(body());next_:SetAttribute("NinjaRogueLook",true)
	arrive(next_,function(f) if #seen(next_)>0 and not first then first=f end end)
	assert(first and first<=4,"the second rogue at frame "..tostring(first))
	rawset(shared,"WaitForChild",wait)
	assert(m:GetAttribute("NinjaOwnFace")==true,"his face is not said to be his")
end)

test("the Ōtsutsuki: never Itachi, on no frame; his pieces refused, the stand-in rather than nobody",function()
	local Boss=H.load("Client/BossFX")
	H.load("Client/HubDress") -- (Boss.turn asks it: read from the disk in the middle of his arrival, the frames went by without him)
	local data={}
	for _,on in {"Head","UpperTorso","LowerTorso"} do table.insert(data,{name="Boss"..on,on=on,o={0,0,0}}) end
	H.load("Client/BossMeshData").Look_Otsutsuki=data
	Boss.start();due()
	local first
	local m=World.unseen(body());m:SetAttribute("NinjaBoss","Otsutsuki")
	arrive(m,function(f)
		for _,name in seen(m) do assert(string.sub(name,1,4)=="Boss" or name=="FaceEye","frame "..f..": "..name.." of the stand-in is seen") end
		if #seen(m)>0 and not first then first=f end
		if #seen(m)==0 then assert(Dressed.ready(m,0)==false,"frame "..f..": his picture is taken too soon") end
	end)
	assert(first and first<=25 and #seen(m)==4,"himself at frame "..tostring(first)..": "..table.concat(seen(m)," "))
	assert(Dressed.ready(m)==true,"dressed, and not said")
end)

test("the small heads and the poster wait for whoever is being dressed, three seconds and no more",function()
	local m=body()
	assert(Dressed.ready(m,10)==true,"a master waits")
	local cloth=new("Model");cloth.Name="NinjaOutfit";cloth.Parent=m
	assert(Dressed.ready(m,10)==false and Dressed.ready(m,12)==false,"his clothes are not on")
	assert(Dressed.ready(m,13)==true,"a picture that never comes")
	Dressed.done(cloth)
	assert(Dressed.ready(m,13)==true,"his clothes are on")
	local fs=require("@lune/fs")
	for file,call in {FaceCam="Dressed.ready(model,now)",FightPoster="Dressed.ready(model)",OutfitDress="Dressed.done(d)"} do
		assert(string.find(fs.readFile("src/Client/"..file..".luau"),call,1,true),file.." does not ask")
	end
end)

test("a face switched off is nobody's: the kit's eyes are not laid over a rogue's own",function()
	local FaceCam=H.load("Client/FaceCam")
	local m=body()
	assert(FaceCam.faced(m)==true,"a master's drawn face")
	World.unseen(m)
	assert(FaceCam.faced(m)==false,"the kit's face under a rogue")
	m:SetAttribute("NinjaOwnFace",true)
	assert(FaceCam.faced(m)==true and FaceCam.keeps(m)==true,"his own face gives way to ours")
	local drawn=0
	for _,p in m:GetChildren() do if FaceCam.drawing(p) then drawn+=1 end end
	assert(drawn==0,"the kit's eyes laid over his")
end)

-- ---- (01/01/2027) whoever comes, comes whole (Client/Arrive)
local steps={}
do
	local G=H.envBase.game
	local get=G.GetService
	local run={BindToRenderStep=function(_,name,at,fn) steps[name]={at=at,fn=fn} end}
	local people={FindFirstChild=function(_,name) return if name=="Walker" then {} else nil end}
	G.GetService=function(self,name) return if name=="RunService" then run elseif name=="Players" then people else get(self,name) end
end
local Arrive=H.load("Client/Arrive")
Arrive.start()
-- `say`: {[frame]=function(m)}, what the server does to him afterwards. `look(f,seen)`.
local function comes(m,up,halves,say,look,frames)
	local parts=m:GetChildren()
	for _,c in parts do c.Parent=nil end
	m.Parent=up
	for f=1,frames or 40 do
		for i,c in parts do if (i%halves)+1==f then c.Parent=m end end
		if say[f] then say[f](m) end
		due();steps.NinjaArrive.fn();look(f,seen(m));now+=1/60
	end
end
local was=H.envBase.os
H.envBase.os=setmetatable({clock=function() return now end},{__index=was or os})
test("a walker who comes back to the village: never half of him, never bare; then all of him, as he was",function()
	local m=body();m.Name="Walker"
	local all=table.concat(seen(m)," ")
	local first,bare
	comes(m,world,3,{
		[4]=function() m:SetAttribute("NinjaHubBody",true) end,
		[6]=function() local cloth=new("Model");cloth.Name="NinjaOutfit";local t=new("Part");t.Name="Tunic";t.Transparency=0;t.Parent=cloth;cloth.Parent=m end,
		[7]=function() m:SetAttribute("NinjaWears",true) end,
		[11]=function() Dressed.done(m:FindFirstChild("NinjaOutfit")) end,
	},function(f,s)
		if #s>0 and not first then first=f end
		if #s>0 then assert(#s==#string.split(all," ")+1 and table.find(s,"Tunic"),"frame "..f..": "..table.concat(s," "))
		else assert(Arrive.holds(m) and Dressed.ready(m,now)==false,"frame "..f..": his picture is taken while he comes") end
		if f>=14 then assert(#s>0,"frame "..f..": still unseen") end
	end)
	assert(first and first>=11 and first<=14 and not Arrive.holds(m),"seen from frame "..tostring(first))
end)
test("one who wears nothing of the wardrobe, and one of whom the server says nothing: seen all the same",function()
	local m=body();m.Name="Walker";local first
	comes(m,world,3,{[5]=function() m:SetAttribute("NinjaWears",false) end},function(f,s) if #s>0 and not first then first=f end end)
	assert(first and first<=8,"without clothes: frame "..tostring(first))
	local mute=body();mute.Name="Walker";first=nil
	comes(mute,world,3,{},function(f,s) if #s>0 and not first then first=f end end,220)
	assert(first and math.abs(first/60-Arrive.PATIENCE.walk)<.1,"nothing said: frame "..tostring(first))
end)
test("the two of a duel: whole from the first image, the ink line with them; what hides them for a reason still does",function()
	local duels=world:FindFirstChild("NinjaDuels");local duel=new("Folder");duel.Name="Duel_9";duel.Parent=duels
	for _,name in {"PlayerFighter","AIFighter","Duelist2"} do
		local m=body();m.Name=name;local all=#seen(m);local line=new("Highlight");line.Parent=m;local first
		local hidden
		comes(m,duel,3,{
			-- (a page that hides him while he comes: written once, and by something else than this)
			[3]=function() hidden=m:FindFirstChild("Kit__Coat");if hidden then hidden.LocalTransparencyModifier=1 end end,
		},function(f,s)
			if #s>0 and not first then first=f end
			if #s>0 then assert(#s==all-(if hidden then 1 else 0) and line.Enabled,name..", frame "..f..": "..#s.." of "..all)
			else assert(line.Parent==nil or not line.Enabled,name..", frame "..f..": the line round nobody") end
		end)
		assert(first and first<=7,name.." at frame "..tostring(first))
		assert(hidden and hidden.LocalTransparencyModifier==1,"what hid him is undone")
	end
	-- nobody else is touched: a prop, a master of the village, a clone of the fight
	for _,name in {"Crate","Master_Leaf"} do local m=body();m.Name=name;m.Parent=world;steps.NinjaArrive.fn();assert(not Arrive.holds(m) and #seen(m)>0,name) end
	local effects=new("Folder");effects.Name="Effects";effects.Parent=duel
	local clone=body();clone.Name="AIFighter";clone.Parent=effects;steps.NinjaArrive.fn();assert(not Arrive.holds(clone),"a clone under its smoke waits")
	assert(steps.NinjaArrive.at>=2000,"before the lens's fades")
end)
test("the server says what he wears before he is in a duel, and last of all in the village",function()
	local fs=require("@lune/fs")
	local body_=string.match(fs.readFile("src/Server/AvatarBody.luau"),"function AvatarBody%.body%(.-\nend\n")
	assert(body_ and string.find(body_,'"NinjaWears"',1,true)<string.find(body_,"model.Parent=parent",1,true),"said once he is there")
	local enter=string.match(fs.readFile("src/Server/Hub.luau"),"function Hub%.enter%(.-\nend\n")
	assert(enter and string.find(enter,'"NinjaWears"',1,true)>string.find(enter,"Outfit).wear",1,true) and string.find(enter,'"NinjaWears"',1,true)>string.find(enter,"character:PivotTo",1,true),"said before he is dressed, or at his place")
end)
-- ---- the stroke of ink between two bodies (Client/UI.bodyGone, UI.between)
test("between the street and a fight the stroke stays over the screen until the next body is whole, and the other one's",function()
	local UI=H.load("Client/UI")
	local me={};H.envBase.game:GetService("Players").LocalPlayer=me
	assert(UI.between(false) and UI.between(true),"nobody is there, and the screen is shown")
	local walker=body();walker.Name="Walker";walker.Parent=world;me.Character=walker
	assert(Arrive.holds(walker) and UI.between(false),"half of him is shown")
	Arrive.coming[walker]=nil
	assert(not UI.between(false) and UI.between(true),"in the street: the fight's screen waits for the fight's body")
	local duels=world:FindFirstChild("NinjaDuels");local duel=new("Folder");duel.Name="Duel_12";duel.Parent=duels
	local mine,other=body(),body();mine.Name="PlayerFighter";other.Name="AIFighter";mine.Parent=duel;other.Parent=duel
	walker.Parent=nil;me.Character=mine;Arrive.coming[mine]=nil
	assert(Arrive.holds(other) and UI.between(true),"the other one comes in pieces under his eyes")
	Arrive.coming[other]=nil
	assert(not UI.between(true) and UI.between(false),"the two are there")
	-- one stroke for one change: his body leaves, then the screen changes
	local strokes={}
	local hub=new("Folder");hub.Name="NinjaDuelHub";hub.Parent=world
	local ui=setmetatable({lastPhase="Selection",walks=true,sweep=function(self,wait) table.insert(strokes,wait or "no");self.sweepHeld=if wait then 1 else nil end},{__index=UI})
	ui:bodyGone();ui:bodyGone()
	assert(#strokes==1 and type(strokes[1])=="function","a stroke each time: "..#strokes)
	assert(strokes[1]()==true,"the street's screen, and he stands in the duel");ui.lastPhase="Duel";assert(strokes[1]()==false,"both are there, on the fight's screen, and it stays")
	-- a screen where he has no body: it goes at once
	me.Character=nil
	assert(ui:bodyWaits()==true,"his body is gone from the fight, and the stroke with it")
	for _,phase in {"Bracket","Pick","Gone"} do ui.lastPhase=phase;assert(ui:bodyWaits()==false,phase.." stays under the ink") end
	ui.lastPhase="Selection";assert(ui:bodyWaits()==true,"the village without him");ui.walks=false;assert(ui:bodyWaits()==false,"a server without a village")
	hub.Parent=nil
	local src=require("@lune/fs").readFile("src/Client/UI.luau")
	assert(string.find(src,"if self.lastPhase~=nil and not chooses and not self.sweepHeld then",1,true),"a second stroke over the first")
end)
-- ---- his own clothes before everything else (Client/MeshKit.hurry)
test("what he wears is built first: while it waits for a place, nobody else takes one",function()
	local order={}
	MeshKit.busy=MeshKit.SLOTS
	local function ask(name,hurry)
		H.envBase.task.spawn(function()
			local function go() MeshKit.slot(function() H.envBase.task.wait() end);table.insert(order,name) end
			if hurry then MeshKit.hurry(go) else go() end
		end)
	end
	ask("a house");ask("a lantern");ask("his tunic",true);ask("his belt",true)
	for _=1,12 do due();now+=1/60;if MeshKit.busy>=MeshKit.SLOTS then MeshKit.busy-=1 end end
	assert(table.concat(order,", ",1,2)=="his tunic, his belt" and #order==4,table.concat(order,", "))
	MeshKit.busy=0
	assert(MeshKit.urgent==0,"somebody waits for ever")
end)
test("a villager had begun the same tunic, a piece after the other: for him the rest of it goes before everything, and it is one tunic",function()
	local Dress=H.load("Client/OutfitDress")
	local OM=H.load("Shared/OutfitMeshes")
	local cut={};for i=1,6 do cut[i]={name="Sleeve"..i,on="UpperTorso",slot="Cloth",o={0,0,0}} end
	OM.Models.TestTunic=cut
	local was,order=MeshKit.build,{}
	local function rest(t) H.envBase.task.wait(t) end
	local function frames(n,till) for _=1,n do if till and till() then return end;due();now+=1/60 end end
	MeshKit.busy=0
	MeshKit.build=function(spec)
		MeshKit.slot(rest);rest(.05);MeshKit.busy-=1;table.insert(order,spec.name)
		local p=new("MeshPart");p.Name=spec.name;return p
	end
	for _=1,60 do H.envBase.task.spawn(MeshKit.build,{name="Lantern"}) end -- the village
	local his,villagers
	H.envBase.task.spawn(function() villagers=Dress.template("TestTunic") end)
	frames(12);assert(not villagers,"not behind the village")
	local before=#order
	H.envBase.task.spawn(function() his=Dress.template("TestTunic",true) end)
	frames(300,function() return his end)
	local lanterns=0;for i=before+1,#order do if order[i]=="Lantern" then lanterns+=1 end end
	assert(his and #his==6 and lanterns<=MeshKit.SLOTS,"behind "..lanterns.." lanterns: "..table.concat(order," ",before+1))
	for i,e in his do assert(e.index==i and e.part.Name=="Sleeve"..i,"a piece at another's place") end
	frames(900);assert(villagers==his,"two tunics for one");assert(MeshKit.busy==0 and MeshKit.urgent==0)
	-- who goes first: him, and what a page shows him while the street is being built; a passer-by never does
	local people=H.envBase.game:GetService("Players")
	local mine,other,holder=body(),body(),new("Model")
	people.LocalPlayer={Name="ForgeStudio",Character=mine}
	assert(Dress.first(holder,mine)==true and Dress.first(holder,other)==false)
	holder:SetAttribute("NinjaPreview",true);assert(Dress.first(holder,other)==false,"a dozen pieces at once on a page, and nobody waits")
	MeshKit.busy=MeshKit.SLOTS;assert(Dress.first(holder,other)==true,"what he chooses waits for the villagers");MeshKit.busy=0
	MeshKit.build=was;OM.Models.TestTunic=nil;Dress.templates.TestTunic=nil
end)
test("the trees he comes among are built before the weapons, and put in place while the village is still on its way",function()
	local was,order=MeshKit.make,{}
	local function rest(t) H.envBase.task.wait(t) end
	local function frames(n,till) for _=1,n do if till() then return end;due();now+=1/60 end end
	MeshKit.busy=0
	MeshKit.make=function(name) MeshKit.slot(rest);rest(.05);MeshKit.busy-=1;table.insert(order,name);return {name} end
	for _=1,40 do H.envBase.task.spawn(MeshKit.make,"a weapon") end
	MeshKit.Data.TestTreeA,MeshKit.Data.TestTreeB,MeshKit.Data.TestTreeC={},{},{}
	local n
	H.envBase.task.spawn(function() n=MeshKit.first({"TestTreeA","TestTreeB","no such tree"}) end)
	frames(200,function() return n end)
	assert(n==2 and MeshKit.has("TestTreeA") and MeshKit.has("TestTreeB") and #order<=MeshKit.SLOTS+3,"behind the weapons: "..table.concat(order,", "))
	-- one that cannot be built is left to the pass that builds the village
	MeshKit.make=function() error("no memory for it") end;n=nil
	H.envBase.task.spawn(function() n=MeshKit.first({"TestTreeC"}) end);frames(20,function() return n end)
	assert(n==0 and not MeshKit.has("TestTreeC"))
	frames(900,function() return MeshKit.busy==0 and #order>=42 end)
	MeshKit.make=was;for _,k in {"TestTreeA","TestTreeB","TestTreeC"} do MeshKit.Data[k],MeshKit.ready[k]=nil,nil end
	-- the village on its way: what it is known to be made of is asked all the same, and put in place until it stands
	local HubDress=H.load("Client/HubDress")
	local hub=new("Folder");hub.Name="NinjaDuelHub";hub.Parent=world
	local asked,placed=nil,0
	local kit={state="loading",Data={TreeA={},TreeB={},TreeC={}},has=function(k) return k=="TreeC" end}
	kit.first=function(names) table.sort(names);asked=table.concat(names," ") end
	HubDress.around=false
	HubDress.arrive(hub,kit,function() placed+=1 end,function() assert(HubDress.around==true,"the curtain waits for the whole village");if placed==3 then hub:SetAttribute("NinjaStands",true) end end)
	assert(asked=="TreeA TreeB" and placed==4,tostring(asked).." "..placed)
	hub.Parent=nil
	local src=require("@lune/fs").readFile("src/Client/HubDress.luau")
	local arrive,wait=string.find(src,"HubDress.arrive(root,MeshKit",1,true),string.find(src,'MeshKit.state~="ready" and MeshKit.state~="failed" do task.wait(.1)',1,true)
	assert(arrive and wait and arrive<wait,"after the weapons")
end)
test("a rival or a challenger who takes his place in the street in front of him comes whole too; the masters who stand there are not touched",function()
	local Arrive=H.load("Client/Arrive")
	local masters=new("Folder");masters.Name="Masters";masters.Parent=world
	local function kind(name) local m=body();m.Name=name;m.Parent=masters;local k=Arrive.kind(m,world,world:FindFirstChild("NinjaDuels"));m.Parent=nil;Arrive.coming[m]=nil;return k end
	assert(kind("Rival_ken")=="street" and kind("Challenger")=="street" and kind("Leaf")==nil)
	assert(Arrive.PATIENCE.street and Arrive.PATIENCE.street<=1.5,"a rival nobody ever sees")
	masters.Parent=nil
end)
-- ---- himself, as the game opens
test("the game's curtain waits for his clothes themselves, not for the three seconds of a picture",function()
	local Curtain=H.load("Client/Curtain")
	local people=H.envBase.game:GetService("Players")
	local m=body();m.Parent=world
	local cloth=new("Model");cloth.Name="NinjaOutfit";cloth.Parent=m
	people.LocalPlayer={Character=m}
	Dressed.ready(m,now);now+=Dressed.PATIENCE+1
	assert(Dressed.ready(m,now)==true and Curtain.himself()==false,"it rises on him in the plain boxes")
	-- (he who welcomes him at the gate is built next: after him and the trees round him, before the weapons and the villagers)
	local Boss,HubDress=H.load("Client/BossFX"),H.load("Client/HubDress")
	HubDress.around=true;assert(Boss.turn()==false,"before his own clothes")
	Dressed.done(cloth);assert(Curtain.himself()==true,"he is dressed, it stays")
	assert(Boss.turn()==true,"behind the weapons");HubDress.around=false;assert(Boss.turn()==false,"before the trees");HubDress.around=nil
	-- (02/01/2027) and for the pictures of what he wears: his hair was grey, then brown
	local asked,waits=0,nil
	local function fetch() asked+=1;waits=coroutine.running();coroutine.yield() end
	assert(Curtain.painted(m,fetch)==false and Curtain.painted(m,fetch)==false and asked==1,"asked "..asked.." times")
	coroutine.resume(waits);assert(Curtain.painted(m,fetch)==true and asked==1,"his pictures are here, still down")
	local other=body();assert(Curtain.painted(other,fetch)==false and asked==2,"another body, the pictures of the one before")
	assert(Curtain.painted(body(),function() error("no such picture") end)==true,"a picture Roblox does not have holds it")
	people.LocalPlayer.Character=nil;assert(Curtain.himself()==false,"it rises on nobody")
	m.Parent=nil
end)
print("Dressed: "..passed.." passed")
