-- (27/12) A duel in the street, for those who walk by it (Server/Onlookers, Client/Onlooker): the red ring keeps them outside to
-- watch, and nobody told their screens what happened inside. The real matches and duels, real packets (Shared/Wire), and the
-- client's own drawing (Client/Presentation, the pose engine) on bodies of its own.
local H=require("./Harness")
local V=H.V
local clock=1000
H.workspace.GetServerTimeNow=function() return clock end
-- (31/12) one clock for all that is loaded here: the drawing glides by os.clock, the fight by the frames played, and on a machine twice
-- as fast as real time the body was drawn forty studs from where it stands (found by the DESIGN).
H.envBase.os=setmetatable({clock=function() return clock end},{__index=os})
local timers={}
H.envBase.task={delay=function(t,fn,...) table.insert(timers,{at=clock+t,fn=fn,args=table.pack(...)}) end,spawn=function() end,defer=function() end,wait=function() return 0 end}
local function runTimers()
	local due={}
	for i=#timers,1,-1 do if timers[i].at<=clock then table.insert(due,1,table.remove(timers,i)) end end
	for _,t in due do t.fn(table.unpack(t.args,1,t.args.n)) end
end
local baseNew=H.envBase.Instance.new
H.envBase.Instance={new=function(class)
	local x=baseNew(class)
	if class=="Folder" then function x:ClearAllChildren() table.clear(self.children) end end
	return x
end}
local World=H.load("Server/World")
World.arena=function() end
World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
local Matches=H.load("Server/Matches")
local Onlookers=H.load("Server/Onlookers")
local Wire=H.load("Shared/Wire")
local Config=H.load("Shared/Config")
local Hub,HubMap=H.load("Server/Hub"),H.load("Shared/HubMap")
local AI=H.load("Server/AI")
Hub.built=true;Hub.enter=function() end;Hub.leave=function(p) if Hub.bodies[p] then Hub.bodies[p]=nil end end;Hub.bodies={}
Config.Hub.Enabled=true;Config.Hub.VillageDuels=true
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end

local nextId=0
local function newPlayer(name) nextId+=1;local kept={};return {UserId=nextId,Name=name,DisplayName=name,Parent=H.Players,Character=nil,GetAttribute=function(_,k) return kept[k] end,SetAttribute=function(_,k,x) kept[k]=x end} end
local function walkAt(player,position)
	local root={Position=position}
	Hub.bodies[player]={character={FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then root else nil end,GetAttribute=function() return nil end}}
	return root
end
-- a village: its matches, and what each player's screen was told of the duels of others
local function village()
	local own={}
	local m=Matches.new({FireClient=function(_,player,data) own[player]=data end})
	local v={m=m,own=own,told={},bytes={},packets={}}
	local line=Wire.server({FireClient=function(_,player,packet)
		v.packets[player]=v.packets[player] or {}
		table.insert(v.packets[player],packet)
		local c=v.told[player] or {line=Wire.line(),n=0};v.told[player]=c
		local data,lost=Wire.open(c.line,packet)
		assert(not lost,"a packet is missing");c.n+=1;c.data=data
		if v.hear then v.hear(player,data) end
	end})
	v.watch=Onlookers.new(m,line)
	function v.join(name,position) local p=newPlayer(name);m:selection(p);if position then v[name]=walkAt(p,position) end;return p end
	function v.step(seconds,each)
		for _=1,math.ceil(seconds*60) do
			clock+=1/60
			for _,s in m.sessions do if s.pilot and s.phase=="Duel" and s.human then
				if s.pilot.actor~=s.human then s.pilot=AI.new(s.combat,s.human,77) end
				s.pilot:update(s.combat.now);s.human.lastMove=clock
			end end
			m:update(1/60,clock);v.watch:update(clock);runTimers()
			if each then each() end
		end
	end
	-- what that screen is told now: the last picture, or nil
	function v.sees(player) local c=v.told[player];return if c and c.data and not c.data.none then c.data else nil end
	return v
end
local street={}
for _,s in HubMap.Streets do street[s.key]=s end
local KEYS={};for _,s in HubMap.Streets do if not s.final and not s.up then table.insert(KEYS,s.key) end end
assert(#KEYS>=2,"the village has no two places to fight")
local function centre(key) return HubMap.Origin+street[key].at end
-- he fights someone of the village at that place, the computer on both sides
local function fights(v,player,key,kit,foe)
	local s=v.m.sessions[player];local c=street[key]
	s.nextSite={key=c.key,origin=centre(key),radius=c.radius,place=c.place,street=true,axis=c.axis,start=c.start}
	v.m:start(player,kit or "Lion",foe or "Leaf",false);s.nextSite=nil
	s.pilot={};assert(s.phase=="Duel" and s.site and s.site.key==key,"no duel at "..key)
	-- (he may have joined a second ago: his lane had no folder before its stadium was made, and the two of them were nowhere)
	assert(s.folder and s.human.model.Parent==s.folder and s.bot.model.Parent==s.folder,"the two who fight are not in the world")
	return s
end

test("he walks by a duel in the street: it is told to him as to the two who fight, without what is only theirs; further, no more",function()
	local v=village()
	local key=KEYS[1];local r=street[key].radius
	local a=v.join("Alpha")
	local near=v.join("Near",centre(key)+V.new(r+10,3,0))
	local far=v.join("Far",centre(key)+V.new(r+Onlookers.REACH+20,3,0))
	local home=v.join("Home") -- (he is in no street: a page, the forest's gate)
	v.step(1);assert(next(v.told)==nil,"something is told while nobody fights")
	-- (no more often than to the two who fight; and not told, then not, at one step from the same place)
	assert(Onlookers.EVERY>=Config.SnapshotInterval and Onlookers.LEAVE>=Onlookers.REACH+10)
	local s=fights(v,a,key)
	s.progress={ryo=20};s.masterTrial="Leaf";s.firstStage="duel"
	assert(v.watch:walker(near,v.m.sessions[near]) and v.watch:walker(near,{phase="Pick"})==nil and v.watch:walker(near,{phase="Bracket"})==nil,"told to who has a page over his whole screen")
	v.step(4)
	local d=assert(v.sees(near),"nothing is told to who stands at the ring")
	assert(v.told[far]==nil and v.told[home]==nil and v.told[a]==nil,"told to somebody who sees nothing of it")
	assert(d.phase=="Duel" and d.human.fighterId=="Lion" and d.bot.fighterId=="Leaf" and d.human.id==s.human.id and d.bot.id==s.bot.id)
	assert(d.spectate==true and d.duel==s.folder.Name and type(d.epoch)=="string","whose duel it is: "..tostring(d.duel))
	assert(math.abs(d.human.health-s.human.health)<20 and (d.human.position-s.human.root.Position).Magnitude<6,"it is not what happens")
	for _,k in Onlookers.THEIRS do assert(d[k]==nil,"he is told their "..k) end
	for _,k in Onlookers.HIS do assert(d.human[k]==nil and d.bot[k]==nil,"he is told their "..k) end
	-- as often as it says, and only what changes after the first one
	local n=#v.packets[near];assert(n>=4/Onlookers.EVERY*.8 and n<=4/Onlookers.EVERY+3,n.." pictures in four seconds")
	assert(v.packets[near][1].f and not v.packets[near][2].f and v.packets[near][#v.packets[near]].d,"the whole duel is said again each time")
	-- he goes away: told until LEAVE, then once that there is nothing more, then nothing
	v.Near.Position=centre(key)+V.new(r+Onlookers.LEAVE-4,3,0);v.step(.3);assert(v.sees(near),"he loses it before he is far")
	v.Near.Position=centre(key)+V.new(r+Onlookers.LEAVE+4,3,0);v.step(.3);assert(v.sees(near)==nil and v.told[near].data.none,"he goes on being told from afar")
	n=v.told[near].n;v.step(.5);assert(v.told[near].n==n,"told again and again that there is nothing")
	-- he comes back: the whole picture first, and none of the blows of before
	v.Near.Position=centre(key)+V.new(r+5,3,0);v.step(.12)
	local list=v.packets[near];local first;for i=n+1,#list do if list[i].f then first=list[i].f;break end end
	assert(first,"he comes back to half a picture")
	for _,i in first.impacts or {} do assert(clock-i.at<.3,"a blow of "..string.format("%.1f",clock-i.at).." s ago is played to him") end
end)

test("two duels near him: the nearest, and he keeps his eyes on it until the other is much nearer; his own duel ends it",function()
	local v=village()
	local k1,k2
	for i=1,#KEYS do for j=i+1,#KEYS do local d=(centre(KEYS[i])-centre(KEYS[j])).Magnitude;local gap=d-street[KEYS[i]].radius-street[KEYS[j]].radius;if gap>8 and gap<Onlookers.REACH and (not k1 or gap<k1[3]) then k1={KEYS[i],KEYS[j],gap} end end end
	if not k1 then local all={};for i=1,#KEYS do for j=i+1,#KEYS do table.insert(all,{KEYS[i],KEYS[j],(centre(KEYS[i])-centre(KEYS[j])).Magnitude}) end end;table.sort(all,function(x,y) return x[3]<y[3] end);k1=all[1] end
	k1,k2=k1[1],k1[2]
	local a,b=v.join("Alpha"),v.join("Bravo")
	local c1,c2=centre(k1),centre(k2);local way=(c2-c1)*V.new(1,0,1);local edge=c1+way.Unit*(street[k1].radius+2)+V.new(0,3,0)
	local w=v.join("Walker",edge)
	local s1,s2=fights(v,a,k1,"Lion","Leaf"),fights(v,b,k2,"Mirage","Sand")
	v.step(1);assert(v.sees(w) and v.sees(w).duel==s1.folder.Name,"not the one he stands at")
	-- the other one is a dozen studs nearer: still the same one
	local far2=c2-way.Unit*(street[k2].radius+2)+V.new(0,3,0)
	local d1=way.Magnitude-street[k1].radius-street[k2].radius
	v.Walker.Position=c1+way.Unit*(street[k1].radius+d1/2+math.min(6,d1/2-3))+V.new(0,3,0)
	v.step(.3);assert(v.sees(w).duel==s1.folder.Name,"his eyes go from one to the other")
	v.Walker.Position=far2;v.step(.3);assert(v.sees(w).duel==s2.folder.Name and v.sees(w).human.fighterId=="Mirage","he still looks at the one behind him")
	-- his own fight: he is told nothing of the others'
	v.m:start(w,"Leaf","Lion",false);Hub.bodies[w]=nil;v.step(.3);assert(v.sees(w)==nil,"the duel of others goes on under his own")
end)

test("the end of it: the fallen and the winner a while, then nothing; a duel between two players is told too; the stadium's is not",function()
	local v=village()
	local key=KEYS[1];local r=street[key].radius
	local a,b=v.join("Alpha",centre(key)+V.new(5,3,0)),v.join("Bravo",centre(key)+V.new(-5,3,0))
	local w=v.join("Walker",centre(key)+V.new(r+6,3,0))
	local site=v.m:streetSite({a,b});assert(site)
	local d=v.m.online:pair({player=a,session=v.m.sessions[a],fighter="Flashstep"},{player=b,session=v.m.sessions[b],fighter="Mirage"},"challenge")
	d.site=site;d.site.key=site.key
	v.step(.5);assert(v.sees(w)==nil,"they are still choosing, and he sees them fight")
	for _,p in {a,b} do v.m.sessions[p].bucket.tokens=100;v.m:request(p,{action="Confirm",epoch=v.m.sessions[p].epoch}) end
	assert(d.phase=="Duel")
	v.Walker.Position=d.origin+V.new(d.site.radius+6,3,0)
	v.step(3.2);local seen=assert(v.sees(w),"two players fight in front of him and he is told nothing")
	assert(seen.human.who=="ALPHA" and seen.bot.who=="BRAVO" and seen.duel=="Online_"..d.lane,"who fights: "..tostring(seen.human.who).." "..tostring(seen.bot.who))
	for _=1,Config.RoundsToWin do d.introUntil=nil;d.combat:damage(d.seats[1].actor,d.seats[2].actor,1000,false,false);v.step(3.4) end
	seen=v.sees(w);assert(d.phase=="Result" and seen and seen.phase=="Result" and seen.winner=="PlayerFighter" and seen.bot.health<=0,"he does not see how it ends")
	v.m:selection(a);v.m:selection(b);v.step(.5);assert(v.sees(w)==nil,"the place is empty and he still sees it")
	-- in the stadium: nobody of the street
	local s=v.m.sessions[a];v.m:start(a,"Lion","Leaf",false);assert(s.phase=="Duel" and s.site==nil);v.step(.5);assert(v.sees(w)==nil)
end)

-- ------------------------------------------------------------------ on his screen
local JOINTS={"RightShoulder","LeftShoulder","RightElbow","RightHip","LeftHip","RightKnee","Waist","Root"}
local function copyOf(model,parent) -- (his screen's own copy of a body)
	local def=H.load("Shared/Fighters")[model:GetAttribute("NinjaFights")]
	local m=H.buildRig(parent,def,model.root.CFrame,model.Name);m:SetAttribute("NinjaFights",model:GetAttribute("NinjaFights"));m.Parent=parent
	function m:GetPivot() return self.root.CFrame end
	function m:PivotTo(cf) self.root.CFrame=cf end
	return m
end
local function pose(m) local out={};for _,j in JOINTS do local x=m.joints[j];if x then out[j]=x.Transform end end return out end
local function moved(p,q) local far=0;for j,cf in p do local _,turn=(cf:Inverse()*q[j]):ToAxisAngle();far=math.max(far,math.abs(turn)) end return far end

test("on his screen the two of them strike, take the blows and fall; his own body, his camera and his screen are left alone; and it all goes when it is over",function()
	local Presentation,Onlooker,HubBody=H.load("Client/Presentation"),H.load("Client/Onlooker"),H.load("Client/HubBody")
	local Feedback=H.load("Client/VelmoraHitFeedback")
	local v=village()
	local key=KEYS[1]
	local a=v.join("Alpha")
	local w=v.join("Walker",centre(key)+V.new(street[key].radius+6,3,0))
	local s=fights(v,a,key,"Lion","Leaf")
	-- his client: the bodies as Roblox replicates them, his own among them
	local bodies={}
	local folder={Name=s.folder.Name,Parent=true,FindFirstChild=function(_,n) return bodies[n] end,GetChildren=function() local t={};for _,m in bodies do table.insert(t,m) end return t end}
	local duels={Name="NinjaDuels",FindFirstChild=function(_,n) return if n==folder.Name and folder.Parent then folder else nil end,GetChildren=function() return if folder.Parent then {folder} else {} end}
	local findWas=H.workspace.FindFirstChild
	H.workspace.FindFirstChild=function(me,n) if n=="NinjaDuels" then return duels end return if findWas then findWas(me,n) else nil end
	local mine=H.buildRig({Name="Village"},H.load("Shared/Fighters").Lion,H.C.new(v.Walker.Position),"Walker")
	local was=H.localPlayer.Character;H.localPlayer.Character=mine
	local none=function() end
	local P=Presentation.new()
	local resets,heard,drawnFx=0,0,0
	P.fx={update=function(_,data) if data.human then drawnFx+=1 end end,impact=none,sync=none,jumpSound=none,getUpSound=none,image=none,reset=function() resets+=1 end};P.bodies={update=none,reset=none}
	local camera={impulse=function() error("his camera is shaken by the blows of others") end,strike=function() error("his camera follows the blows of others") end,missed=function() error("he has missed a blow of others") end}
	P.camera=camera
	local impactWas,burstWas=Feedback.impact,Feedback.burst
	Feedback.impact=function() heard+=1 end;Feedback.burst=none
	-- (what is lit and thrown is tests of its own, and Studio's: here, the bodies)
	local Smear=H.load("Client/MotionSmear");local smearWas={Smear.step,Smear.limbs};Smear.step=none;Smear.limbs=none
	local look=Onlooker.new(P)
	local current={phase="Selection",epoch=4}
	v.hear=function(player,data) if player==w then look:hear(data,current) end end
	local function replicate() for _,x in {s.human,s.bot} do if x and x.model then local m=bodies[x.model.Name];if not m then m=copyOf(x.model,folder);bodies[x.model.Name]=m end
		m.root.CFrame=x.root.CFrame;m.root.AssemblyLinearVelocity=x.root.AssemblyLinearVelocity end end end
	local still=pose(mine);local frames,busy,blows=0,{0,0},{}
	local before={}
	local function frame()
		replicate()
		if look:step(current,1/60) then
			frames+=1
			for i,x in {s.human,s.bot} do local m=bodies[x.model.Name];local now=pose(m);if before[i] and moved(before[i],now)>.01 then busy[i]+=1 end;before[i]=now;if x.attackName then blows[x.attackName]=true end end
		else P:smoothStep(current,1/60);P:update(current,1/60) end
	end
	local ok,err=pcall(function()
		v.step(14,frame)
		assert(not look.off,"it is no longer drawn")
		assert(frames>700 and drawnFx==frames,frames.." frames of 840 drawn, "..drawnFx.." with their effects")
		assert(busy[1]>frames*.5 and busy[2]>frames*.5,"they stand like boards: they move on "..busy[1].." and "..busy[2].." frames of "..frames)
		local n=0;for _ in blows do n+=1 end;assert(n>=4 and heard>=5,n.." kinds of blows, "..heard.." heard")
		assert(moved(still,pose(mine))<1e-6,"his own body takes their poses")
		assert(P.fx.onlooker==true and P.lead==nil and P.prediction==nil)
		local first,other=Onlooker.bodies({duel=folder.Name,human={id=s.human.id},bot={id=s.bot.id}})
		assert(HubBody.drawn[first] and HubBody.drawn[other],"the walkers' own drawing takes them too")
		-- (drawn where they are, on the ring's floor)
		assert((first.root.CFrame.Position-s.human.root.Position).Magnitude<9,"drawn "..(first.root.CFrame.Position-s.human.root.Position).Magnitude.." studs away")
		-- a device that cannot keep up: this duel is left to the walkers' own drawing, for good; a slow image or two is nothing
		for _=1,20 do look:step(current,.2);look:step(current,1/60);for _=1,30 do look:step(current,1/60) end;v.step(.05) end;assert(look.data~=nil,"given up for a few slow images")
		for _=1,60 do look:step(current,.08);v.step(.05) end
		assert(look.data==nil and look.heavy==folder.Name and next(HubBody.drawn)==nil,"a phone at twelve images a second goes on drawing it")
		v.step(.3,frame);assert(look.data==nil,"it comes back on a device that cannot");look:hear({none=true},current);v.step(.3,frame);assert(look.data~=nil,"and never for another duel")
		-- his own duel: nothing of theirs is drawn on its first frame
		local wasResets=resets
		current={phase="Duel",epoch=5,human={},bot={}};assert(look:step(current,1/60)==false and look.data==nil and resets>wasResets and P.fx.onlooker==nil and next(HubBody.drawn)==nil,"it goes on under his own duel")
		look:hear({duel=folder.Name,human={id=s.human.id},bot={id=s.bot.id}},current);assert(look.data==nil,"heard in his own duel")
		-- back in the street, the line cut: a second and a half, then nothing
		current={phase="Selection",epoch=6};v.step(.3,frame);assert(look.data~=nil,"he walks again and sees nothing")
		v.watch.update=none;clock+=Onlooker.STALE+.05;assert(look:step(current,1/60)==false and look.data==nil,"a picture that does not move any more stays")
	end)
	Feedback.impact,Feedback.burst=impactWas,burstWas;Smear.step,Smear.limbs=smearWas[1],smearWas[2];H.localPlayer.Character=was;H.workspace.FindFirstChild=findWas
	assert(ok,err)
end)

test("the duels he is not told: both of them on their feet, in their guard, and they run; not the one he is told, nor his own",function()
	local HubBody,Onlooker,Authored=H.load("Client/HubBody"),H.load("Client/Onlooker"),H.load("Client/AuthoredMotion")
	local Fighters=H.load("Shared/Fighters")
	local folders={}
	local function fightAt(name,at,foe)
		local list={}
		local folder={Name=name,Parent=true};folder.GetChildren=function() return list end;folder.FindFirstChild=function(_,n) for _,m in list do if m.Name==n then return m end end return nil end
		for i,q in {{"PlayerFighter","Lion"},{"AIFighter",foe}} do
			local m=H.buildRig(folder,Fighters[q[2]],H.C.new(at+V.new(i*8,3,0)),q[1]);m:SetAttribute("NinjaFights",q[2]);m.Parent=folder
			function m:GetDescendants() local t={};for _,j in self.joints do table.insert(t,j) end return t end
			for _,j in m.joints do j.Parent=m end
			table.insert(list,m)
		end
		table.insert(folders,folder);return list[1],list[2],folder
	end
	local a1,b1,f1=fightAt("Duel_1",V.new(0,0,0),"Leaf");local a2,b2,f2=fightAt("Duel_2",V.new(60,0,0),"Sand");local a3,b3=fightAt("Duel_3",V.new(900,0,0),"Mirage")
	local findWas,playersWas=H.workspace.FindFirstChild,nil
	H.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuels" then {GetChildren=function() return folders end,FindFirstChild=function(_,k) for _,f in folders do if f.Name==k then return f end end return nil end} else nil end
	local ok,err=pcall(function()
		local function posed(m) local n=0;for _,j in m.joints do local _,turn=j.Transform:ToAxisAngle();if math.abs(turn)>.02 then n+=1 end end return n end
		local function write() for _,w in HubBody.crowd do w.body:write() end end
		HubBody.drawn={[a1]=true,[b1]=true}
		HubBody.poseOthers(Authored,1/60,V.new(0,3,0));write()
		assert(posed(a2)>4 and posed(b2)>4,"straight as boards: "..posed(a2).." and "..posed(b2).." joints")
		assert(posed(a1)==0 and posed(b1)==0,"drawn twice, the one he looks at");assert(posed(a3)==0,"posed from nine hundred studs")
		local names={};for m,w in HubBody.crowd do names[m]=w.body.current end
		assert(names[a2]=="Lion.Idle" and names[b2]=="Sand.Idle","they wait as in the street: "..tostring(names[a2]).." "..tostring(names[b2]))
		b2.root.AssemblyLinearVelocity=V.new(30,0,0);for _=1,4 do HubBody.poseOthers(Authored,1/60,V.new(0,3,0)) end;local running=HubBody.crowd[b2].body.current
		assert(running~="Sand.Idle","he runs and stands still: "..tostring(running))
		-- he fights in the first ring himself: his own two are his game's to draw, the others' still stand
		HubBody.drawn={};for m in HubBody.crowd do HubBody.crowd[m]=nil end
		local look=Onlooker.new({fx={reset=function() end},bodies={reset=function() end}})
		local was=H.localPlayer.Character;H.localPlayer.Character=a1
		look:step({phase="Duel",human={position=V.new(8,3,0)},bot={},site={key="Leaf"}},1/60);H.localPlayer.Character=was
		assert(not look.off and HubBody.crowd[a1]==nil and HubBody.crowd[b1]==nil and HubBody.crowd[a2] and HubBody.crowd[b2],"from his ring, the others of the next one")
		for m in HubBody.crowd do HubBody.crowd[m]=nil end
		look:step({phase="Duel",human={position=V.new(8,3,0)},bot={}},1/60);assert(next(HubBody.crowd)==nil,"in the stadium nobody is near")
	end)
	H.workspace.FindFirstChild=findWas;for m in HubBody.crowd do HubBody.crowd[m]=nil end
	assert(ok,err)
end)

test("two new players meet their bandit at the same clearing: in his own ring he sees only his own, and the others again after it",function()
	local Onlooker=H.load("Client/Onlooker")
	local folders,rings={},{}
	local function thing(class) return {ClassName=class,LocalTransparencyModifier=0,IsA=function(_,c) return c==class or (c=="BasePart" and class=="Part") end} end
	local function fightAt(name,at)
		local list={};local folder={Name=name,Parent=true,GetChildren=function() return list end}
		for i=1,2 do
			local parts={thing("Part"),thing("Part"),thing("Decal"),thing("Folder")}
			local root={Position=at+V.new(i*6,3,0)}
			table.insert(list,{Name="B"..i,Parent=folder,root=root,parts=parts,IsA=function(_,c) return c=="Model" end,GetAttribute=function(_,k) return if k=="NinjaFights" then "Leaf" else nil end,FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then root else nil end,FindFirstChildOfClass=function() return nil end,GetDescendants=function() return parts end})
		end
		table.insert(folders,folder)
		local lines={thing("Part"),thing("Part")};table.insert(rings,{lines=lines,GetAttribute=function(_,k) return if k=="Centre" then at elseif k=="Radius" then 24 else nil end,GetDescendants=function() return lines end})
		return list,lines
	end
	local mine,myLine=fightAt("Duel_1",V.new(0,0,0));local theirs,theirLine=fightAt("Duel_2",V.new(14,0,0));local far,farLine=fightAt("Duel_3",V.new(200,0,0))
	table.insert(rings,{GetAttribute=function() return nil end,GetDescendants=function() error("the whole village is gone through") end})
	local findWas=H.workspace.FindFirstChild
	H.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuels" then {GetChildren=function() return folders end} elseif n=="NinjaDuelHub" then {GetChildren=function() return rings end} else nil end
	local was=H.localPlayer.Character;H.localPlayer.Character=mine[1]
	local ok,err=pcall(function()
		local function seen(list) for _,m in list do for _,p in m.parts or {m} do if p.ClassName~="Folder" and p.LocalTransparencyModifier~=0 then return false end end end return true end
		-- (the whole of it: the face is a picture on the head)
		local function gone(list) for _,m in list do for _,p in m.parts or {m} do if p.ClassName~="Folder" and p.LocalTransparencyModifier~=1 then return false end end end return true end
		local look=Onlooker.new({fx={reset=function() end},bodies={reset=function() end}})
		local d={phase="Duel",human={position=V.new(6,3,0)},bot={},origin=V.new(0,0,0),site={key="Forest_1",radius=24,forest=true}}
		look:step(d,1/60);assert(not look.off,"it fails")
		assert(seen(mine) and seen(myLine) and gone(theirs) and gone(theirLine),"four bodies in one ring")
		assert(seen(far) and seen(farLine),"those of another street are gone too")
		-- they move off; and his own fight is over
		for _,m in theirs do m.root.Position+=V.new(90,0,0) end;for _=1,20 do look:step(d,1/60) end;assert(seen(theirs),"hidden for good")
		for _,m in theirs do m.root.Position-=V.new(90,0,0) end;for _=1,20 do look:step(d,1/60) end;assert(gone(theirs))
		look:step({phase="Selection"},1/60);assert(seen(theirs) and seen(theirLine) and next(look.hidden)==nil,"in the street again, they are still hidden")
	end)
	H.workspace.FindFirstChild=findWas;H.localPlayer.Character=was
	assert(ok,err)
end)

test("what takes the whole screen is for the two who fight; nobody lends him his eyes",function()
	local U=H.load("Client/UltimateFX")
	-- (his screen, asked for or not: there is none here)
	local asked,was=0,H.localPlayer.FindFirstChildOfClass
	H.localPlayer.FindFirstChildOfClass=function(_,c) if c=="PlayerGui" then asked+=1 end return nil end
	for _,mine in {false,true} do
		local fx={onlooker=if mine then nil else true,folder={}};asked=0
		U.banner(fx,"X",nil,1);U.textPop(fx,"64 PALMS",nil);U.impactFrame(fx)
		assert(asked==(if mine then 3 else 0) and fx.ultimateGrade==nil and fx.ultimateScreen==nil,(if mine then "the one who fights has lost his: " else "over the screen of who walks by: ")..asked)
	end
	H.localPlayer.FindFirstChildOfClass=was
	local Presentation=H.load("Client/Presentation")
	local d={phase="Duel",human={illusion=2,decoy=V.zero},bot={}}
	assert(Presentation.illusionView(d)=="deceived");d.seenBody={};assert(Presentation.illusionView(d)==nil,"he is deceived by what is done to another")
end)

test("one that fails is said once, and his walk goes on",function()
	local Onlooker=H.load("Client/Onlooker")
	local warned={};local env=getfenv(Onlooker.try);local warnWas=rawget(env,"warn");env.warn=function(t) table.insert(warned,t) end
	local bodies={A={root={}},B={root={}}}
	local folder={FindFirstChild=function(_,n) return bodies[n] end};bodies.A.Parent=folder
	local was=H.workspace.FindFirstChild;H.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuels" then {FindFirstChild=function() return folder end} else nil end
	local P={fx={reset=function() end},bodies={reset=function() end},impacts=function() end,smoothStep=function() error("a body without a foot") end,update=function() end}
	local look=Onlooker.new(P)
	local d={duel="Duel_1",human={id="A"},bot={id="B"}}
	look:hear(d,{phase="Selection"});assert(look.data==d)
	assert(look:step({phase="Selection"},1/60)==false and look.off and #warned==1 and string.find(warned[1],"a body without a foot",1,true),tostring(warned[1]))
	look:hear(d,{phase="Selection"});assert(look.data==nil and look:step({phase="Selection"},1/60)==false and #warned==1,"it is tried again")
	env.warn=warnWas;H.workspace.FindFirstChild=was
end)
assert(passed==8)
print("NinjaDuel a duel in the street, for who walks by (27/12): "..passed.." PASS (headless; two clients in Studio still required)")
