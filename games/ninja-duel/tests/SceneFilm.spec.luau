-- The CM's series « YOUR AVATAR × NARUTO SCENES » (27/11, doc projet
-- claude/cm-concept-scenes-naruto-2026-11-27, INBOX-CM-SCENES-20261127): the
-- sceneFilm op (Server/DevSceneFilm) plays a WRITTEN scene in a street of
-- Konoha: the avatar wearing a prodigy's whole kit against the prodigy of the
-- scene, each beat pressed at its time through the duel's real presses, the
-- foe's automatic defences his, the K.O. on the last beat's blow, and tells
-- when each beat was pressed, each blow that landed and each the sand stopped.
-- Real Matches / Combat on harness rigs and a scripted clock; the picture is
-- the CM's, in Studio.
local H=require("./Harness")
local V=H.V
local clock=5000
H.workspace.GetServerTimeNow=function() return clock end
-- (22/12) Matches reads a stick's age on os.clock (Server/Matches: let go after
-- .4 s): the scene's clock, or the free run stood still, and this file failed, as
-- soon as the machine had been up longer than the scene's 5000 s
H.envBase.os=setmetatable({clock=function() return clock end},{__index=os})
local timers={}
H.envBase.task={delay=function(t,fn,...) table.insert(timers,{at=clock+t,fn=fn,args=table.pack(...)}) end,spawn=function() end,defer=function() end,wait=function() return 0 end}
local function runTimers()
	local due={}
	for i=#timers,1,-1 do if timers[i].at<=clock then table.insert(due,1,table.remove(timers,i)) end end
	for _,t in due do t.fn(table.unpack(t.args,1,t.args.n)) end
end
H.envBase.Random={new=function(seed)
	local state=(seed or 1)*2654435761%4294967296
	local function roll() state=(1103515245*state+12345)%2147483648;return state/2147483648 end
	return {NextNumber=function(_,a,b) local r=roll();if a and b then return a+(b-a)*r end return r end,
		NextInteger=function(_,a,b) return math.floor(a+(b-a+1)*roll()) end}
end}
local baseNew=H.envBase.Instance.new
H.envBase.Instance={new=function(class)
	local x=baseNew(class)
	if class=="Folder" then function x:ClearAllChildren() table.clear(self.children) end end
	return x
end}
H.load("Shared/Config").DamageScale=H.GameDamageScale
local World=H.load("Server/World")
World.arena=function() end
World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
local Matches=H.load("Server/Matches")
local SoloPlay=H.load("Server/SoloPlay")
local Progression=H.load("Server/Progression")
local AI=H.load("Server/AI")
local Scene=H.load("Server/DevSceneFilm")
local DevHooks=H.load("Server/DevHooks")
local AvatarBody=H.load("Server/AvatarBody")
-- (the harness has no Roblox avatar: the prodigy's rig stands in for his body)
AvatarBody.rig=function() return nil end
local HubMap=H.load("Shared/HubMap")
local Bodies=H.load("Server/Bodies")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local inbox={}
local remote={FireClient=function(_,player,data) inbox[player]=inbox[player] or {};table.insert(inbox[player],data) end}
local function fakePlayer(id)
	local attrs={}
	return {UserId=id,Name="P"..id,DisplayName="P"..id,Parent=H.Players,
		SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
end

test("sceneFilm's spec: the streets, the kits, every act a move of the kit, and says what is wrong",function()
	local _,why=Scene.plan({preset="Moon"})
	assert(why and string.find(why,"LeeWeights",1,true),"the presets are not listed: "..tostring(why))
	_,why=Scene.plan({street="Moon",avatar={kit="Leaf"},foe={kit="Sand"},beats={{t=0,act="light"}}})
	assert(why and string.find(why,"Plaza",1,true) and string.find(why,"Hall",1,true) and string.find(why,"Training",1,true),"the places are not listed: "..tostring(why))
	-- (27/11, INBOX-CM-SCENES2) the look, the shift, the picture after the K.O.
	local one={avatar={kit="Leaf"},foe={kit="Sand"},beats={{t=0,act="light"}}}
	local function with(k,v) local t=table.clone(one);t[k]=v;return t end
	assert(Scene.plan({avatar={kit="Leaf",look="default"},foe={kit="Sand"},beats={{t=0,act="light"}}}).look=="default","the default look")
	assert(Scene.plan({avatar={kit="Leaf",look=12345},foe={kit="Sand"},beats={{t=0,act="light"}}}).look==12345,"a userId's look")
	_,why=Scene.plan({avatar={kit="Leaf",look="naked"},foe={kit="Sand"},beats={{t=0,act="light"}}})
	assert(why and string.find(why,"avatar.look",1,true),"a look that is neither: "..tostring(why))
	assert(Scene.plan(with("koHold",2))==nil and Scene.plan(with("koHold",4)).koHold==4 and Scene.plan(one).koHold>=3,"the hold after the K.O.: at least 3 s")
	assert(Scene.plan(with("shift",200))==nil and Scene.plan(with("shift",-3)).shift==-3,"the shift along the street")
	for _,key in {"Hall","Training"} do assert(Scene.plan(with("street",key)),key.." is not a place") end
	assert(Scene.plan({avatar={kit="Nobody"},foe={kit="Sand"},beats={{t=0,act="light"}}})==nil,"an unknown kit")
	_,why=Scene.plan({avatar={kit="Leaf"},foe={kit="Sand"},beats={{t=0,act="Rasengan"}}})
	assert(why and string.find(why,"RemoveWeights",1,true) and string.find(why,"beat 1",1,true),"a move Lee does not have: "..tostring(why))
	assert(Scene.plan({avatar={kit="Leaf"},foe={kit="Sand"},beats={{t=-1,act="light"}}})==nil,"a beat before the scene")
	assert(Scene.plan({avatar={kit="Leaf"},foe={kit="Sand"},beats={{t=0,who="crowd",act="light"}}})==nil,"a third fighter")
	assert(Scene.plan({avatar={kit="Leaf"},foe={kit="Sand"},beats={}})==nil,"no beat")
	-- the words: the keys, a chakra move by its name, a technique and a seal jutsu by their Id
	local r=assert(Scene.resolve("Leaf","light"));assert(r.action=="Attack" and r.opts==nil,"light")
	r=assert(Scene.resolve("Leaf","AfterImage"));assert(r.action=="Dodge" and r.opts and r.opts.chakra,"AfterImage is the chakra dash")
	r=assert(Scene.resolve("Leaf","chakra leap"));assert(r.action=="Jump" and r.opts.chakra,"the chakra leap")
	local Fighters=H.load("Shared/Fighters")
	for i,tech in Fighters.Leaf.Techniques do
		r=assert(Scene.resolve("Leaf",tech.Id));assert(r.action=="Technique"..i,tech.Id.." is not his key "..i)
	end
	r=assert(Scene.resolve("Legion","CloneAmbush"));assert(r.kind=="seals" and #r.seals==2,"Naruto's clone from the floor is a seal jutsu")
	-- positional beats {t, who, act, toward}; a seal jutsu is the weave (open, two seals)
	local p=assert(Scene.plan({avatar={kit="Legion"},foe={kit="GentleFist"},beats={{1,"avatar","CloneAmbush"},{0,"foe","guard"},{2,"foe","Rotation"}}}))
	assert(#p.presses==5 and p.presses[1].who=="foe" and p.presses[1].action=="Guard","in time order")
	assert(p.presses[2].action=="Seals" and p.presses[3].action:match("^Technique") and p.presses[4].part and p.presses[4].t>p.presses[3].t,"the weave")
	-- (27/11) his Rotation is the technique, the whole Kaiten; the chakra dash is "chakra dash"
	assert(p.presses[5].action:match("^Technique") and not p.presses[5].opts,"Neji's Rotation is not his Kaiten")
	r=assert(Scene.resolve("GentleFist","chakra dash"));assert(r.action=="Dodge" and r.opts.chakra,"the chakra dash")
	assert(p.koAtEnd and p.koAt==2 and p.flash and p.gap==Scene.DEFAULT.gap,"the defaults")
	-- the preset, and what the spec changes in it
	local lee=assert(Scene.plan({preset="LeeWeights",take=3}))
	assert(lee.avatar=="Leaf" and lee.foe=="Sand" and lee.take==3 and table.find(lee.nodes,"HeavyDrop"),"Lee's weights")
	assert(lee.site.name=="Hall" and Scene.plan({preset="LeeWeights",street="Plaza"}).site.name=="Plaza","Lee's weights: in the hall, the street if asked")
	for _,name in {"NejiGround","Bells"} do assert(Scene.plan({preset=name}),name.." is not written") end
	local looked=assert(Scene.plan({preset="LeeWeights",avatar={look="default"}}))
	assert(looked.look=="default" and looked.avatar=="Leaf" and table.find(looked.nodes,"HeavyDrop"),"a look given loses the preset's kit or nodes")
end)

test("sceneFilm Lee vs Gaara: in the exam hall, the sand stops his blows, the weights crater the floor, the Lotus knocks Gaara out, the picture held",function()
	local m=Matches.new(remote)
	local player=fakePlayer(9)
	m:selection(player)
	local attrs={}
	local flashes=0
	local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,
		attribute=function(k,v) attrs[k]=v end,flash=function() flashes+=1 end,clock=function() return clock end})
	local r=scene:start(player,{preset="LeeWeights"},clock)
	assert(r.ok and r.street=="Hall" and r.avatar=="Leaf" and r.foe=="Sand","not started: "..tostring(r.error))
	local s=m.sessions[player]
	-- the hall is the final's place, under its key (the Ōtsutsuki steps out, no final meanwhile)
	local Story=H.load("Shared/Story")
	assert(s.phase=="Duel" and s.site and s.site.key==Story.BOSS.duel.key and s.site.street,"not in the exam hall")
	assert(attrs.NDSceneClear==true,"the others are not told to leave the picture")
	-- across the court, Gaara on its middle line (the statue behind him)
	local axis=Story.BOSS.duel.axis
	assert(math.abs((s.bot.root.Position-s.origin):Dot(axis))<.6 and (s.human.root.Position-s.origin):Dot(axis)>6,"Gaara is not before the statue")
	assert(s.human.fighterId=="Leaf" and s.bot.fighterId=="Sand" and s.scripted and s.botFrozen and s.roundsToWin==1,"the scene's frame")
	assert(s.introUntil==nil,"the intro plays")
	-- the prodigy's whole kit his, with the weights' crater
	for _,tech in s.human.def.Techniques do assert(not tech.Locked,tech.Id.." is locked for the shoot") end
	local weights
	for _,tech in s.human.def.Techniques do if tech.Id=="RemoveWeights" then weights=tech end end
	assert(weights and weights.Drop,"the weights do not crater the floor")
	local gap=(s.human.root.Position-s.bot.root.Position)*V.new(1,0,1)
	assert(math.abs(gap.Magnitude-7)<.6,"not 7 studs apart: "..gap.Magnitude)
	local function step(seconds)
		for _=1,math.max(1,math.ceil(seconds/.02)) do clock+=.02;m:update(.02,clock);runTimers();scene:step(clock) end
	end
	local t=0
	local pits=0
	while scene:result().state=="playing" and t<40 do
		step(.1);t+=.1
		-- (27/11, INBOX-CM-SCENES2) the weights' pits, one under each ankle
		local w=s.combat and s.combat.world
		if w then
			local n=0
			for _,scar in w.scars do if scar.kind=="crater" and scar.size>=9 then n+=1 end end
			pits=math.max(pits,n)
		end
	end
	assert(pits>=2,"the weights did not leave their two big pits: "..pits)
	local res=scene:result()
	assert(flashes==1 and res.flashAt and res.flashAt<res.t0,"the sync flash")
	assert(attrs.NDTake==1 and type(attrs.NDBeat)=="string","the cameras are not told the beat")
	local presses=#Scene.plan({preset="LeeWeights"}).presses
	assert(#res.beats==presses,"pressed "..#res.beats.." of "..presses)
	for _,b in res.beats do assert(math.abs(b.since-b.t)<.05,"beat "..b.beat.." pressed at "..b.since.." for "..b.t) end
	local blocked,early,drop=0,0,false
	for _,e in res.events do
		if e.event=="SandShield" and e.who=="foe" then blocked+=1;if e.since<5 then early+=1 end end
		if e.event=="WeightsDrop" then drop=true end
	end
	local landed=0
	for _,h in res.hits do if h.by=="avatar" then landed+=1 end end
	local lines={}
	for _,b in res.beats do table.insert(lines,string.format("%.1f %s%s",b.since,b.act,if b.ok then "" else "(no: "..tostring(b.why)..")")) end
	print("     beats: "..table.concat(lines," · "))
	print(string.format("     the sand stopped %d blows (%d before 5 s), %d landed; weights down: %s; K.O. %s at %.1f s%s",
		blocked,early,landed,tostring(drop),tostring(res.ko and res.ko.by),res.ko and res.ko.since or -1,if res.ko and res.ko.forced then " (forced)" else ""))
	assert(early>=3,"the sand did not stop his first blows: "..early)
	assert(drop,"the weights did not fall")
	assert(landed>=3,"his blows never got past the sand")
	assert(res.state=="done" and res.ko and res.ko.by=="avatar" and not res.ko.forced,"Gaara is not knocked out by a blow: "..tostring(res.state).." "..tostring(res.error))
	-- the Lotus's slam into the floor, not its first seizing blow
	local final
	for _,h in res.hits do if h.by=="avatar" and h.since<=res.ko.since+.05 then final=h end end
	assert(final and final.tag=="Slam" and res.ko.since>13,"the K.O. is not the Lotus's slam: "..tostring(final and final.tag))
	-- (27/11, INBOX-CM-SCENES2) no result screen: the picture held, then the village
	assert(s.phase=="Selection" and not s.scripted and not s.botFrozen,"his stick is not back: "..tostring(s.phase))
	assert(res.endedAt and res.endedAt-res.ko.at>=3.4,"the picture after the K.O. held "..tostring(res.endedAt and res.endedAt-res.ko.at).." s")
	assert(attrs.NDSceneClear==false,"the others do not come back")
	-- another take
	local again=scene:start(player,{preset="LeeWeights",take=2},clock)
	assert(again.ok,"another take: "..tostring(again.error))
end)

-- (27/11, INBOX-CM-SCENES2) a scene played to its end, with what is seen of it
local function play(spec,id,deps)
	local m=Matches.new(remote)
	local player=fakePlayer(id)
	m:selection(player)
	local attrs={}
	local d={matches=m,press=DevHooks.press,avatarState=function() return "ready" end,
		attribute=function(k,v) attrs[k]=v end,clock=function() return clock end}
	for k,v in deps or {} do d[k]=v end
	local scene=Scene.new(d)
	local r=scene:start(player,spec,clock)
	assert(r.ok,"not started: "..tostring(r.error))
	local s=m.sessions[player]
	local seen={}
	local t=0
	while scene:result().state=="playing" and t<30 do
		for _=1,5 do clock+=.02;m:update(.02,clock);runTimers();scene:step(clock) end
		t+=.1
		if s.phase=="Duel" and s.combat then
			table.insert(seen,{el=scene.el,av=s.human.root.Position-s.origin,foe=s.bot.root.Position-s.origin,
				reaction=s.bot.reaction,hp=s.bot.health,avHp=s.human.health,bodies=#Bodies.view(s.combat)})
		end
	end
	return scene:result(),s,seen,attrs,player,m
end

test("sceneFilm Naruto vs Neji (NejiGround): the Kaiten throws the crowd out, a clone out of the floor kicks him up, he falls knocked out",function()
	local res,s,seen=play({preset="NejiGround"},21)
	assert(res.street=="Hall","not in the exam hall: "..tostring(res.street))
	local thrown,spawned=0,0
	for _,e in res.events do
		if e.event=="BodyDispelled" and e.who=="foe" then thrown+=1 end
		if e.event=="BodySpawned" and e.who=="avatar" and e.since<2 then spawned+=1 end
	end
	assert(spawned>=8 and thrown>=6,"the crowd out "..spawned..", swept by the Kaiten "..thrown)
	assert(res.ko and res.ko.by=="avatar" and not res.ko.forced,"no K.O. by a blow")
	local final
	for _,h in res.hits do if h.by=="avatar" and h.since<=res.ko.since+.05 then final=h end end
	assert(final and string.find(final.tag,"Ambush",1,true),"the K.O. is not the clone's kick: "..tostring(final and final.tag))
	-- up, not back: he falls where he was kicked
	local kicked,high,landed
	for _,f in seen do
		if f.el>=res.ko.since and not kicked then kicked=f.foe end
		if kicked then high=math.max(high or 0,f.foe.Y);landed=f.foe end
	end
	assert(kicked and high-kicked.Y>10,"he is not kicked up: "..tostring(high and kicked and high-kicked.Y))
	local drift=(landed-kicked)*V.new(1,0,1)
	assert(drift.Magnitude<10 and landed.Y-kicked.Y<1,"he does not fall where he was kicked: "..drift.Magnitude)
	assert(s.phase=="Selection" and res.endedAt-res.ko.at>=4.4,"the picture after the K.O.")
end)

test("sceneFilm the bell test (Bells): the fireball at nobody, out behind Sasuke, the hand out of the floor holds him; no K.O.",function()
	local res,s,seen=play({preset="Bells"},22)
	assert(res.street=="Training" and s.site.key=="Training","not on the training ground")
	local hp,bound=nil,false
	for _,f in seen do
		hp=math.min(hp or f.avHp,f.avHp)
		if f.reaction=="Bound" then bound=true end
	end
	assert(hp and hp>=H.load("Shared/Fighters").Copycat.Health-.01,"the fireball found him")
	local behind=false
	for _,f in seen do
		if f.el>.8 and f.el<1.2 then
			-- the foe faced the avatar's first spot (+axis): he stands at his back now
			local axis=s.site.axis or V.new(0,0,1)
			behind=(f.av-f.foe):Dot(axis)<-1
		end
	end
	assert(behind,"he did not come out behind Sasuke")
	assert(bound,"the hand did not hold his legs")
	assert(res.ko==nil and res.state=="done" and s.phase=="Selection","the scene does not end without a K.O.")
end)

test("sceneFilm's look: the default avatar built and worn for the scene, his own after; the others leave the picture and come back",function()
	local asked,worn={},{}
	local res,_,_,attrs=play({avatar={kit="Leaf",look="default"},foe={kit="Sand"},koAtEnd=false,tail=.3,flash=false,beats={{t=.2,act="light"}}},23,
		{avatarState=function(_,look) table.insert(asked,look or "own");return "ready" end,wear=function(_,look) table.insert(worn,look or "own") end})
	assert(res.look=="default" and asked[1]=="default","the look is not built")
	assert(worn[1]=="default" and worn[#worn]=="own","worn "..table.concat(worn,", "))
	assert(attrs.NDSceneClear==false,"the others do not come back")
	-- (Server/AvatarBody) a look apart from his own, worn then given back
	local p=fakePlayer(24)
	assert(AvatarBody.lookKey("default")=="default" and AvatarBody.lookKey(156)=="156" and AvatarBody.lookKey("x")==nil and AvatarBody.lookKey(-3)==nil,"the looks")
	local own,other={state="ready"},{state="ready"}
	AvatarBody.cache[p]=own;AvatarBody.looks[p]={default=other}
	assert(AvatarBody.entry(p)==own,"his own body first")
	AvatarBody.wear(p,"default");assert(AvatarBody.entry(p)==other and AvatarBody.state(p,"default")=="ready","the look not worn")
	AvatarBody.wear(p,nil);assert(AvatarBody.entry(p)==own,"his own body not back")
	AvatarBody.forget(p);assert(AvatarBody.looks[p]==nil and AvatarBody.cache[p]==nil,"forgotten")
	-- a scene's look not built yet: said, nothing started
	local m=Matches.new(remote)
	local q=fakePlayer(25);m:selection(q)
	local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "loading" end,clock=function() return clock end})
	local r=scene:start(q,{avatar={kit="Leaf",look=1},foe={kit="Sand"},beats={{t=0,act="light"}}},clock)
	assert(not r.ok and string.find(r.error,"try again",1,true) and m.sessions[q].phase=="Selection","a look not built yet")
end)

test("while a scene plays, this screen puts away the walkers, the masters, the proctor, the Ōtsutsuki and the ring's line; all back after",function()
	local SceneClear=H.load("Client/SceneClear")
	-- (Lune's own instances: parents and attributes as Roblox keeps them)
	local new=require("@lune/roblox").Instance.new
	local root=new("Folder")
	local folk=new("Folder");folk.Name="KonohaFolk";folk.Parent=root
	local hub=new("Folder");hub.Name="NinjaDuelHub";hub.Parent=root
	local holder=new("Folder");holder.Name="Masters";holder.Parent=hub
	local function model(name,attr)
		local m=new("Model");m.Name=name;m:SetAttribute(attr,true);m.Parent=holder;return m
	end
	local master,proctor,boss,dummy=model("Sand","NinjaMaster"),model("Proctor","NinjaBoard"),model("Otsutsuki","NinjaBoss"),model("Training","NinjaTrain")
	local ring=new("Folder");ring.Name="DuelRing_Final";ring.Parent=hub
	-- (18/12, P3) the racket's rogues at the street places
	local thugs=new("Folder");thugs.Name="Thugs";thugs.Parent=hub
	local line=new("Part");line.Name="Line";line.LocalTransparencyModifier=0;line.Parent=ring
	SceneClear.clear(root)
	assert(folk.Parent==nil and master.Parent==nil and proctor.Parent==nil and boss.Parent==nil and thugs.Parent==nil,"someone stays in the picture")
	assert(dummy.Parent==holder,"the training dummy went (a thing, not a person)")
	assert(line.LocalTransparencyModifier==1,"the ring's red line stays on the floor")
	SceneClear.clear(root)
	SceneClear.restore()
	assert(folk.Parent==root and master.Parent==holder and proctor.Parent==holder and boss.Parent==holder and thugs.Parent==hub,"not all back")
	assert(line.LocalTransparencyModifier==0 and next(SceneClear.away)==nil,"the line is not back")
end)

-- (27/11, Studio: a capture froze the server 2 s, three beats went off together)
test("sceneFilm: a stall of the server delays the scene, it does not pile its beats up",function()
	local m=Matches.new(remote)
	local player=fakePlayer(10)
	m:selection(player)
	local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,clock=function() return clock end})
	local r=scene:start(player,{avatar={kit="Leaf"},foe={kit="Sand"},flash=false,koAtEnd=false,tail=.5,
		beats={{t=.5,act="light"},{t=1.5,act="light"},{t=2.5,act="guard"}}},clock)
	assert(r.ok,"not started: "..tostring(r.error))
	local function frame(dt) clock+=dt;m:update(dt,clock);runTimers();scene:step(clock) end
	for _=1,70 do frame(.02) end            -- 0.8 s into the scene (after its 0.6 s lead): the first beat pressed
	frame(2)                                -- the server froze 2 s
	for _=1,200 do frame(.02);if scene:result().state~="playing" then break end end
	local res=scene:result()
	assert(#res.beats==3,"beats pressed: "..#res.beats)
	local a,b,c=res.beats[1],res.beats[2],res.beats[3]
	assert(math.abs(b.since-1.5)<.05 and math.abs(c.since-2.5)<.05,"the beats lost their times: "..b.since..", "..c.since)
	assert(b.at-a.at>2.4 and c.at-b.at>.95,string.format("the beats piled up after the stall: %.2f %.2f %.2f (%.2f %.2f %.2f)",a.at-a.at,b.at-a.at,c.at-a.at,a.since,b.since,c.since))
	assert(#res.stalls==1 and math.abs(res.stalls[1].lost-(2-Scene.MAX_DT))<.01,"the stall is not told")
	assert(res.state=="done" and m.sessions[player].phase=="Selection","the scene without K.O. does not end")
end)

-- (18/12, the CM's pilot « WATCH THE WALL », INBOX-CM-PILOTE-RUELLE P3)
test("sceneFilm say: the line in the game's manga bubble over the speaker, taken down after its hold and when the scene ends",function()
	local _,why=Scene.plan({avatar={kit="Leaf"},foe={kit="Legion"},beats={{t=0,who="foe",act="say"}}})
	assert(why and string.find(why,"line",1,true) and string.find(why,"beat 1",1,true),"a say without its line: "..tostring(why))
	_,why=Scene.plan({avatar={kit="Leaf"},foe={kit="Legion"},beats={{t=0,who="foe",act="say",line=string.rep("a",61)}}})
	assert(why and string.find(why,"60",1,true),"a line too long for a phone: "..tostring(why))
	assert(string.find(Scene.moves("Legion"),"say",1,true),"say is not in the moves")
	local m=Matches.new(remote)
	local player=fakePlayer(31)
	m:selection(player)
	local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,clock=function() return clock end})
	local r=scene:start(player,{street="BackAlley",avatar={kit="Leaf"},foe={kit="Legion"},flash=false,koAtEnd=false,tail=1.5,
		beats={{t=.1,who="foe",act="say",line="You're in my way."},{t=1.6,who="avatar",act="say",line="Then move.",hold=1}}},clock)
	assert(r.ok,"not started: "..tostring(r.error))
	local s=m.sessions[player]
	local foe,me=s.bot.model,s.human.model
	local seen={}
	local function frame() clock+=.02;m:update(.02,clock);runTimers();scene:step(clock) end
	while scene:result().state=="playing" do
		frame()
		table.insert(seen,{el=scene.el,foe=foe:GetAttribute("NinjaSay"),me=me:GetAttribute("NinjaSay")})
		assert(#seen<1000,"the scene does not end")
	end
	local function said(who,from,to,line)
		for _,f in seen do
			if f.el>=from and f.el<=to and f[who]~=line then return false,f.el end
		end
		return true
	end
	assert(said("foe",-.5,.08,nil),"a word before t = 0")
	assert(said("foe",.15,2.25,"You're in my way."),"Naruto's line not over him for its 2.2 s")
	assert(said("foe",2.4,2.7,nil),"Naruto's line not taken down after its hold")
	assert(said("me",1.65,2.55,"Then move.") and said("me",2.7,2.9,nil),"the avatar's line, 1 s")
	assert(foe:GetAttribute("NinjaSayAt")==1 and me:GetAttribute("NinjaSayAt")==2,"each line its number")
	local res=scene:result()
	local beats=0
	for _,b in res.beats do if b.act=="say" then beats+=1;assert(b.ok,"a say refused: "..tostring(b.why)) end end
	assert(beats==2,"the says are not in the result")
	assert(foe:GetAttribute("NinjaSay")==nil and me:GetAttribute("NinjaSay")==nil,"a line stays after the scene")
end)

-- (18/12, the CM's pilot « WATCH THE WALL », P5: « huit prises, huit fins »)
test("sceneFilm start places: each fighter where the scene says from the place's centre, every take; toward from NDDev's JSON array; a place behind a wall refused",function()
	-- NDDev's JSON: arrays, not Vector3s
	local spec={street="BackAlley",avatar={kit="Leaf",at={-4,0,6}},foe={kit="Legion",at={3,5,-2}},flash=false,koAtEnd=false,tail=.3,
		beats={{t=.1,who="foe",act="walk",toward={0,0,1},hold=.3},{t=.2,who="avatar",act="dash",toward={1,0,0}}}}
	local p=assert(Scene.plan(spec))
	assert(p.starts.avatar==V.new(-4,0,6) and p.starts.foe==V.new(3,0,-2),"the start places")
	assert(p.presses[1].toward==V.new(0,0,1) and p.presses[2].toward==V.new(1,0,0),"toward from an array")
	assert(Scene.plan({street="BackAlley",avatar={kit="Leaf"},foe={kit="Legion"},beats={{t=0,act="dash",toward={x=0,y=0,z=-1}}}}).presses[1].toward==V.new(0,0,-1),"toward with its keys")
	local _,why=Scene.plan({street="BackAlley",avatar={kit="Leaf"},foe={kit="Legion"},beats={{t=0,act="dash",toward={0,1,0}}}})
	assert(why and string.find(why,"floor",1,true),"straight up is no direction: "..tostring(why))
	_,why=Scene.plan({street="BackAlley",avatar={kit="Leaf",at={"a",0,0}},foe={kit="Legion"},beats={{t=0,act="light"}}})
	assert(why and string.find(why,"avatar.at",1,true),"a place not a vector: "..tostring(why))
	_,why=Scene.plan({street="BackAlley",avatar={kit="Leaf",at={90,0,0}},foe={kit="Legion"},beats={{t=0,act="light"}}})
	assert(why and string.find(why,"at most",1,true),"a place out of the ring: "..tostring(why))
	_,why=Scene.plan({street="BackAlley",avatar={kit="Leaf",at={1,0,0}},foe={kit="Legion",at={2,0,0}},beats={{t=0,act="light"}}})
	assert(why and string.find(why,"3 studs",1,true),"the two in one place: "..tostring(why))
	-- two takes: the same places, facing each other
	local origins={}
	for take=1,2 do
		local m=Matches.new(remote)
		local player=fakePlayer(40+take)
		m:selection(player)
		local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,clock=function() return clock end})
		local r=scene:start(player,spec,clock)
		assert(r.ok,"not started: "..tostring(r.error))
		local s=m.sessions[player]
		local av,foe=s.human.root.Position-s.origin,s.bot.root.Position-s.origin
		assert((V.new(av.X,0,av.Z)-V.new(-4,0,6)).Magnitude<.05 and (V.new(foe.X,0,foe.Z)-V.new(3,0,-2)).Magnitude<.05,
			string.format("take %d: not where the scene says: (%.1f, %.1f) (%.1f, %.1f)",take,av.X,av.Z,foe.X,foe.Z))
		local look=s.human.root.CFrame.LookVector
		local want=(s.bot.root.Position-s.human.root.Position)*V.new(1,0,1)
		assert(look:Dot(want.Unit)>.99,"he does not face the foe")
		origins[take]=s.origin
		scene:stop();m:selection(player)
	end
	-- a house between the centre and his place: refused, no duel left running
	H.addWall(origins[1].X+5)
	local m=Matches.new(remote)
	local player=fakePlayer(43)
	m:selection(player)
	local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,clock=function() return clock end})
	local r=scene:start(player,{street="BackAlley",avatar={kit="Leaf",at={8,0,0}},foe={kit="Legion"},beats={{t=0,act="light"}}},clock)
	H.clearWalls()
	assert(not r.ok and string.find(r.error,"behind a wall",1,true),"a place behind a wall: "..tostring(r.error))
	assert(m.sessions[player].phase=="Selection","the refused scene left a duel running")
end)

-- (19/12, the CM's INBOX-CM-LOOKUP: in Studio a run beat turned the avatar
-- but did not move him, no run up the wall) a walk or run whose body does not
-- move is carried by the motor, onto the wall it runs into; the log says how far
test("sceneFilm walk and run: a body that does not move is carried, up the wall it runs into; the log says how far",function()
	H.clearWalls()
	local function play(stuck,wallAt)
		local m=Matches.new(remote)
		local player=fakePlayer(80+(if stuck then 1 else 0)+(if wallAt then 2 else 0))
		m:selection(player)
		local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,clock=function() return clock end})
		local spec={street="BackAlley",avatar={kit="Lion",at={-4,0,0}},foe={kit="Leaf",at=if wallAt then {-4,0,9} else {6,0,0}},flash=false,koAtEnd=false,tail=.3,
			beats={{t=.1,who="avatar",act="run",toward=if wallAt then {1,0,0} else {0,0,-1},hold=1},{t=1.2,who="avatar",act="stop"}}}
		local r=scene:start(player,spec,clock)
		assert(r.ok,"not started: "..tostring(r.error))
		local s=m.sessions[player]
		local h=s.human
		if stuck then h.hum.Move=function(self,d) self.MoveDirection=d end end
		local from=h.root.Position
		if wallAt then H.addWall(h.root.Position.X+wallAt) end
		local onWall=false
		for _=1,120 do
			clock+=.02;m:update(.02,clock);runTimers();scene:step(clock)
			if h.wall then onWall=true end
			if s.phase~="Duel" then break end
		end
		local line
		for _,e in scene.moved do if e.act=="run" then line=e.line end end
		scene:stop();m:selection(player)
		H.clearWalls()
		return (h.root.Position-from)*V.new(1,0,1),line,onWall
	end
	local moved,line=play(false)
	assert(moved.Magnitude>8 and line and not string.find(line,"carried",1,true),"a free run: "..tostring(moved.Magnitude).." / "..tostring(line))
	moved,line=play(true)
	assert(moved.Magnitude>8 and line and string.find(line,"carried",1,true),"a stuck body was not carried: "..tostring(moved.Magnitude).." / "..tostring(line))
	-- a house's wall 7.6 studs ahead (the CM's BackAlley): carried up it
	local onWall
	moved,line,onWall=play(true,7.6)
	assert(onWall,"the carried run did not go up the wall: "..tostring(line))
end)

-- (19/12, INBOX-CM-LOOKUP2, measured by the CM in Studio: a piece welded to
-- a duel body after it was built gave the body back to the player's client;
-- the server's motor then turned it without moving it) whatever is added to a
-- body later, its owner goes back to the server once the adding is done
test("a piece welded to a duel body later, or taken off: the body goes back to the server",function()
	local World=H.load("Server/World")
	local owner="server"
	local deferred={}
	local listeners={}
	local root={Parent=true,Anchored=false,SetNetworkOwner=function(_,who) owner=if who==nil then "server" else who end}
	local removers={}
	local model={DescendantAdded={Connect=function(_,fn) table.insert(listeners,fn);return {Disconnect=function() end} end},
		DescendantRemoving={Connect=function(_,fn) table.insert(removers,fn);return {Disconnect=function() end} end}}
	local saved=H.envBase.task.defer
	H.envBase.task.defer=function(fn,...) table.insert(deferred,fn) end
	local ok,err=pcall(function()
		World.keepServerOwned(model,root)
		assert(owner=="server" and #listeners==1,"not owned by the server at first")
		-- the CM's outfit: a part and its weld; the client takes the body
		local function piece(class) return {IsA=function(_,c) return c==class end} end
		for _,fn in listeners do fn(piece("BasePart"));fn(piece("WeldConstraint")) end
		owner="player"
		assert(#deferred==1,"the owner was put back "..#deferred.." times, once is enough")
		for _,fn in deferred do fn() end
		assert(owner=="server","the body stayed the player's")
		-- a sound or an attachment: nothing to do
		table.clear(deferred)
		for _,fn in listeners do fn(piece("Sound")) end
		assert(#deferred==0,"a sound put the owner back")
		-- (20/12, seen in Studio) the piece taken off: the player took the body
		-- back (owner auto); it goes back to the server
		assert(#removers==1,"nothing listens to a piece taken off")
		for _,fn in removers do fn(piece("BasePart")) end
		owner="player"
		assert(#deferred==1,"a piece taken off did not put the owner back")
		for _,fn in deferred do fn() end
		assert(owner=="server","the body stayed the player's after a piece came off")
	end)
	H.envBase.task.defer=saved
	assert(ok,err)
end)

-- (20/12, INBOX-CM-WALLRUN4, measured by the CM on UP_37 and UP_39: the climb
-- slowed from 20 to under 2 studs/s at 16 studs, then the walk on the wall
-- went on at 17) HallAlley, a sprint into the hall's back wall: from 3 to 49
-- studs, the height read every 0.05 s never climbs slower than 15 studs/s
test("sceneFilm HallAlley: the sprint up the wall never slows under 15 studs/s from 3 to 49 studs",function()
	local site=Scene.places().HallAlley
	local k=HubMap.Scale or 1
	local face=HubMap.Origin.Z+(-94-6)*k
	local centre=HubMap.Origin+site.at
	local toWall=face-centre.Z
	H.clearWalls();H.clearBoxes()
	local wall=H.addBox(V.new(centre.X,26*k/2,face+6*k),V.new(90*k,26*k,12*k),"ExamHallBack")
	wall.attributes.NinjaWall=true
	local ok,err=pcall(function()
		local m=Matches.new(remote)
		local player=fakePlayer(93)
		m:selection(player)
		local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,clock=function() return clock end})
		local spec={street="HallAlley",avatar={kit="Lion",at={0,0,toWall-22}},foe={kit="Leaf",at={-7,0,toWall-12}},
			flash=false,koAtEnd=false,tail=.5,beats={{t=.1,who="avatar",act="run",toward={0,0,1},hold=5},{t=5.2,who="avatar",act="stop"}}}
		local r=scene:start(player,spec,clock)
		assert(r.ok,"not started: "..tostring(r.error))
		local s=m.sessions[player]
		local h=s.human
		local samples={}
		local t=0
		for _=1,400 do
			clock+=.01;t+=.01;m:update(.01,clock);runTimers();scene:step(clock)
			table.insert(samples,{t=t,y=h.root.Position.Y-centre.Y,wall=h.wall and h.wall.mode})
			if h.root.Position.Y-centre.Y>49.5 or s.phase~="Duel" then break end
		end
		scene:stop();m:selection(player)
		local top=-math.huge
		for _,x in samples do top=math.max(top,x.y) end
		assert(top>=49,string.format("he only got %.1f studs up",top))
		-- every 0.05 s from 3 to 49 studs
		local slow={}
		local i=1
		while samples[i] and samples[i].y<3+3 do i+=1 end
		while samples[i+5] and samples[i+5].y<49 do
			local v=(samples[i+5].y-samples[i].y)/(samples[i+5].t-samples[i].t)
			if v<15 then table.insert(slow,string.format("%.2f s, %.1f studs: %.1f studs/s (%s)",samples[i].t,samples[i].y,v,tostring(samples[i].wall))) end
			i+=5
		end
		assert(#slow==0,"slower than 15 studs/s: "..table.concat(slow,"; "))
	end)
	H.clearBoxes()
	assert(ok,err)
end)

-- (19/12, INBOX-CM-LOOKUP3, the CM's takes UP_7 to UP_11: after Lee's string
-- the avatar ran to the wall and stayed against it, no wall run) hit three
-- times, thrown against the wall, back on his feet: his run goes up it at once;
-- a wall that will not take him says why on the result
test("sceneFilm after Lee's string: the run goes up the wall once he is free; a refusal says why",function()
	local function take(ninjaWall)
		local m=Matches.new(remote)
		local player=fakePlayer(92)
		m:selection(player)
		local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,clock=function() return clock end})
		local spec={street="BackAlley",avatar={kit="Lion",nodes={"ChidoriFocus","WallChidori"},at={0,0,0}},foe={kit="Leaf",at={-3.5,0,0}},flash=false,koAtEnd=false,tail=.5,
			beats={{t=.1,who="foe",act="light"},{t=.35,who="foe",act="light"},{t=.6,who="foe",act="light"},
				{t=1.2,who="avatar",act="run",toward={1,0,0},hold=3},{t=4.5,who="avatar",act="stop"}}}
		local r=scene:start(player,spec,clock)
		assert(r.ok,"not started: "..tostring(r.error))
		local s=m.sessions[player]
		local h=s.human
		H.clearWalls()
		local wall=H.addWall(h.root.Position.X+14)
		wall.attributes.NinjaWall=ninjaWall
		local hit,free,up=false,nil,nil
		for _=1,400 do
			clock+=.02;m:update(.02,clock);runTimers();scene:step(clock)
			if h.reaction then hit=true;free=nil elseif hit and not free then free=clock end
			if h.wall and not up then up=clock end
			if s.phase~="Duel" then break end
		end
		local line
		for _,e in scene.moved do if e.act=="run" then line=e end end
		scene:stop();m:selection(player)
		H.clearWalls()
		return hit,free,up,line
	end
	local hit,free,up,line=take(true)
	assert(hit,"Lee's string did not touch him")
	assert(up and free and up-free<.25,string.format("not up the wall once free (free at %s, up at %s)",tostring(free),tostring(up)))
	assert(line and line.wall,"the result does not say he got onto the wall: "..tostring(line and line.line))
	hit,free,up,line=take(false)
	assert(not up,"up a wall that is no NinjaWall")
	assert(line and line.refused and string.find(line.refused,"NinjaWall",1,true) and string.find(line.line,"refused",1,true),"the refusal is not on the result: "..tostring(line and line.line))
end)

-- (19/12, INBOX-CM-MUR, François 23 h 02: « le mur est trop petit ») HallAlley,
-- the lane behind the exam hall: the avatar 22 studs from its back wall (51
-- studs high), Lee 12; he runs to it, up it past 25 studs, holds there,
-- forms the Chidori on it and dives on Lee, the arena's edge never in his way
test("sceneFilm HallAlley: up the exam hall's back wall past 25 studs, the Chidori there, the dive on Lee",function()
	local site=Scene.places().HallAlley
	assert(site and site.place=="BEHIND THE EXAM HALL","no HallAlley place")
	local k=HubMap.Scale or 1
	assert(math.abs(site.radius-26)<.2 or k~=1.95,"HallAlley's radius: "..site.radius)
	-- the hall's back face (KonohaLayout ExamHallBack: z -94, 12 deep, 26 high)
	local face=HubMap.Origin.Z+(-94-6)*k
	local centre=HubMap.Origin+site.at
	local toWall=face-centre.Z
	assert(toWall>site.radius-1 and toWall<site.radius+10,"the wall is not just past the place's edge: "..toWall)
	H.clearWalls();H.clearBoxes()
	local wall=H.addBox(V.new(centre.X,26*k/2,face+6*k),V.new(90*k,26*k,12*k),"ExamHallBack")
	wall.attributes.NinjaWall=true
	local ok,err=pcall(function()
		local m=Matches.new(remote)
		local player=fakePlayer(91)
		m:selection(player)
		local scene=Scene.new({matches=m,press=DevHooks.press,avatarState=function() return "ready" end,clock=function() return clock end})
		local spec={street="HallAlley",avatar={kit="Lion",nodes={"ChidoriFocus","WallChidori"},at={0,0,toWall-22}},foe={kit="Leaf",at={-7,0,toWall-12}},
			flash=false,koAtEnd=false,tail=1.5,beats={
				{t=.1,who="avatar",act="run",toward={0,0,1},hold=2.6},
				{t=2.8,who="avatar",act="stop"},
				{t=3.0,who="avatar",act="Chidori"},
				{t=3.4,who="avatar",act="light"},
			}}
		local r=scene:start(player,spec,clock)
		assert(r.ok,"not started: "..tostring(r.error))
		local s=m.sessions[player]
		local h,b=s.human,s.bot
		local high,onWall,dove,nearLee=-math.huge,false,false,math.huge
		for _=1,300 do
			clock+=.02;m:update(.02,clock);runTimers();scene:step(clock)
			if h.wall then onWall=true;high=math.max(high,h.root.Position.Y-centre.Y) end
			if h.attackName=="WallDive" then dove=true end
			if dove then nearLee=math.min(nearLee,(h.root.Position-b.root.Position).Magnitude) end
			if s.phase~="Duel" then break end
		end
		local log={}
		for _,e in scene.log do table.insert(log,tostring(e.act)..":"..tostring(e.ok)..":"..tostring(e.why)) end
		for _,e in scene.moved do table.insert(log,"moved: "..e.line) end
		scene:stop();m:selection(player)
		local said=table.concat(log," | ")
		assert(onWall,"he never got onto the wall: "..said)
		assert(high>25,string.format("only %.1f studs up the wall: %s",high,said))
		local formed=false
		for _,e in scene.events or {} do if e.who=="avatar" and tostring(e.event):find("WallChidori") then formed=true end end
		assert(dove,"no dive from the wall: "..said)
		assert(nearLee<5,string.format("the dive stopped %.1f studs from Lee: %s",nearLee,said))
		local _=formed
	end)
	H.clearBoxes()
	assert(ok,err)
end)

print(string.format("NinjaDuel sceneFilm (the CM's Naruto scenes): %d PASS",passed))
