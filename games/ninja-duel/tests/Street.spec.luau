-- The street's economy (19/12, François: « pour l'économie, faut plafonner, il
-- faut aussi qu'on puisse se faire racketter, qu'on perde vraiment de
-- l'argent. Qu'on puisse se prendre des attaques, on n'a rien pu y faire. Et
-- qu'on aille chercher le bandit qui nous a fait ça »):
--   * the day's lost duels that pay (Shop.LossesPaid), then nothing;
--   * a racket that costs a share of the purse, rogues with names;
--   * the snatch (Server/Thieves): the thief drops on a walker, the walker
--     down (Client/HubMove), a share of his purse gone;
--   * the hunt: the one who robbed him hides at a street place (his goal, the
--     map), found he is fought: won, his Ryō back and a bounty; lost, he hides
--     elsewhere; after a while he is gone.
-- Real Progression and Matches on a memory store, a scripted clock; the
-- figures and their clips on screen are a Studio check.
local H=require("./Harness")
local V=H.V
local CFrame=H.envBase.CFrame
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local clock=7000
H.workspace.GetServerTimeNow=function() return clock end
local timers={}
H.envBase.task={delay=function(t,fn,...) table.insert(timers,{at=clock+t,fn=fn,args=table.pack(...)}) end,spawn=function() end,defer=function() end,wait=function() return 0 end}
local function runTimers()
	local due={}
	for i=#timers,1,-1 do if timers[i].at<=clock then table.insert(due,1,table.remove(timers,i)) end end
	table.sort(due,function(a,b) return a.at<b.at end)
	for _,t in due do t.fn(table.unpack(t.args,1,t.args.n)) end
end
local getService=H.envBase.game.GetService
local owners=0
H.envBase.game.GetService=function(g,name)
	if name=="HttpService" then return {GenerateGUID=function() owners+=1;return "server-"..owners end} end
	return getService(g,name)
end
local Shop=H.load("Shared/Shop")
local S=H.load("Server/ProfileSchema")
local Repo=H.load("Server/ProfileRepository")
local Config=H.load("Shared/Config")
local HubMap=H.load("Shared/HubMap")
local MastersView=H.load("Shared/MastersView")
local World=H.load("Server/World")
World.arena=function() end
World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
local Progression=H.load("Server/Progression")
local Matches=H.load("Server/Matches")
local Thugs=H.load("Server/Thugs")
local Thieves=H.load("Server/Thieves")
local sent={}
local remote={FireClient=function(_,player,data) sent[player]=data end}
Config.Progression.Enabled=true
Progression.repo=nil;Progression.init(Repo.memoryStore())
local m=Matches.new(remote)

-- A walker of the village: his character, its root where the test puts it.
local function walker(id,at)
	local attrs,cattrs={},{}
	local root={CFrame=CFrame.lookAt(at,at+V.new(0,0,1)),Parent=true}
	setmetatable(root,{__index=function(t,k) if k=="Position" then return rawget(t,"CFrame").Position end return nil end})
	local character={FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then root else nil end,
		SetAttribute=function(_,k,v) cattrs[k]=v end,GetAttribute=function(_,k) return cattrs[k] end}
	local player={UserId=id,Name="P"..id,DisplayName="P"..id,Parent=H.Players,Character=character,ownCharacter=character,
		SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
	return player,root,cattrs
end
local function joined(player,ryo)
	m:selection(player)
	assert(Progression.load(player),"the profile did not load")
	local s=m.sessions[player]
	s.lastLifecycle=-10
	m:request(player,{action="ChooseStarter",epoch=s.epoch,player="Leaf"})
	if ryo and ryo>0 then assert(Progression.run(player,"earnRyo",{amount=ryo})) end
	-- (the village's arrival takes his character away in the harness: his own back)
	player.Character=player.ownCharacter
	return s
end
local function wallet(player) return Progression.handles[player].data.wallet end
-- The statues, without instances: what Thieves asks of Thugs.figure.
local figures={}
Thugs.figure=function(_,kit,_,cf,modelName,who,line)
	local attrs={}
	local root={CFrame=cf}
	setmetatable(root,{__index=function(t,k) if k=="Position" then return rawget(t,"CFrame").Position end return nil end})
	root.FindFirstChild=function() return nil end
	local model={Name=modelName,Parent=true,SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
	function model:Destroy() self.Parent=nil end
	local e={model=model,root=root,kit=kit,name=who,line=line}
	table.insert(figures,e)
	return e
end
Thieves.holder={Parent=true}
Thieves.now=function() return clock end
Thieves.matches=m

test("the day's lost duels: five pay their Ryō and mastery, then nothing until the next day; wins always pay",function()
	local player=walker(901,V.zero)
	local s=joined(player)
	local function duel(won)
		s.lastLifecycle=-10
		m:request(player,{action="Start",epoch=s.epoch,player="Leaf",bot="Lion",level="normal"})
		assert(s.phase=="Duel","the duel did not start")
		for _=1,2 do
			if s.phase~="Duel" then break end
			if won then s.finish(s.human,s.bot) else s.finish(s.bot,s.human) end
			s.finishing=false;s.phase="Duel"
		end
		local progress=s.progress
		m:selection(player)
		return progress
	end
	for i=1,Shop.LossesPaid do
		local p=duel(false)
		assert(p.ryo==Shop.Ryo.Finished and p.gained and (p.amount or 0)>0 and p.lossCap==nil,"defeat "..i.." did not pay")
	end
	assert(wallet(player).losses==Shop.LossesPaid,"the day's count: "..tostring(wallet(player).losses))
	local p=duel(false)
	assert((p.ryo or 0)==0 and not p.gained and p.lossCap==Shop.LossesPaid,"past the cap a defeat paid: "..tostring(p.ryo))
	local won=duel(true)
	assert((won.ryo or 0)>0 and won.gained,"a win past the cap did not pay")
	-- a new day: the count starts again
	wallet(player).lossDay="2000-01-01"
	p=duel(false)
	assert(p.ryo==Shop.Ryo.Finished and wallet(player).losses==1,"the next day's defeat did not pay")
	-- the record: checked, repaired when it no longer holds
	local profile=S.copy(Progression.handles[player].data)
	assert(S.validate(profile),"the profile with its count")
	profile.wallet.losses=-3
	assert(not S.validate(profile),"a negative count passed")
	assert(S.repair(profile) and profile.wallet.losses==nil and S.validate(profile),"not repaired")
	assert(Shop.lossPays(nil,"x") and Shop.lossPays({lossDay="a",losses=99},"b") and not Shop.lossPays({lossDay="b",losses=Shop.LossesPaid},"b"),"the rule")
end)

test("the racket costs a share of the purse; the rogues have names",function()
	assert(Thugs.toll(0)==0 and Thugs.toll(12)==12 and Thugs.toll(100)==Thugs.TOLL and Thugs.toll(1000)==150 and Thugs.toll(1e6)==Thugs.TOLL_MAX,"the toll")
	assert(Thugs.purse(false,30)==-30 and Thugs.purse(false,100)==-Thugs.LOSS and Thugs.purse(false,1000)==-300 and Thugs.purse(false,1e6)==-Thugs.LOSS_MAX,"the fight lost")
	assert(Thugs.purse(true,0)==Thugs.REWARD,"the fight won")
	local offer=Thugs.offer("Plaza",1000,"SLY TANUKI")
	assert(offer.name=="SLY TANUKI" and offer.ask==150 and offer.lose==300 and offer.ryo==1000,"the panel")
	assert(Thugs.offer("Plaza",5).ask==Thugs.TOLL,"a short purse: the panel says so")
	local used={[Thugs.NAMES[1]]=true,[Thugs.NAMES[2]]=true}
	assert(Thugs.nameFor(used,1)==Thugs.NAMES[3] and Thugs.nameFor({},#Thugs.NAMES)==Thugs.NAMES[#Thugs.NAMES],"a free name")
	local seen={}
	for _,n in Thugs.NAMES do assert(not seen[n],"twice: "..n);seen[n]=true end
end)

test("the snatch: when a walker may be robbed, what it takes, the thief's path",function()
	assert(Thieves.take(40)==Thieves.SNATCH_FLOOR and Thieves.take(500)==100 and Thieves.take(1e6)==Thieves.SNATCH_MAX and Thieves.take(10)==10,"the share")
	assert(Thieves.bounty(0)==0 and Thieves.bounty(30)==Thieves.BOUNTY and Thieves.bounty(100)==50 and Thieves.bounty(1e5)==Thieves.BOUNTY_MAX,"the bounty")
	local w={ryo=100,walked=Thieves.SNATCH_FIRST,now=1000}
	assert(Thieves.mayRob(w),"a walker worth it")
	assert(not Thieves.mayRob({ryo=Thieves.SNATCH_MIN-1,walked=999,now=1000}),"a poor walker")
	assert(not Thieves.mayRob({ryo=100,walked=Thieves.SNATCH_FIRST-1,now=1000}),"too soon after he came")
	assert(not Thieves.mayRob({ryo=100,walked=999,now=1000,last=1000-Thieves.SNATCH_GAP+1}),"too soon after the last")
	assert(not Thieves.mayRob({ryo=100,walked=999,now=1000,busy=true}),"already after a thief")
	local at=V.new(10,3,10)
	local path=Thieves.path(at,V.new(0,0,1))
	assert(path.from.Z<at.Z and path.landing.Z<at.Z and (path.landing-at).Magnitude<=math.sqrt(Thieves.LAND_BACK^2+Thieves.LAND_SIDE^2)+1e-6,"from behind")
	-- (20/12, Studio) beside him, out of the camera's line behind him
	local back=at-path.landing
	assert(math.abs(back.X)>=Thieves.LAND_SIDE-1e-6,"he lands on the camera's line, straight behind the walker")
	assert(path.away.Y>at.Y and (path.away-path.landing).Magnitude>30,"off over the roofs")
end)

test("the hideout: a free street place, far from where he struck",function()
	local streets={{key="a",at=V.new(0,0,0)},{key="b",at=V.new(50,0,0)},{key="c",at=V.new(300,0,0)},{key="d",at=V.new(-300,0,0)}}
	local s=Thieves.hideout(streets,V.new(0,0,0),{},140,function() return 1 end)
	assert(s.key=="c","far: "..s.key)
	s=Thieves.hideout(streets,V.new(0,0,0),{c=true},140,function(n) return n end)
	assert(s.key=="d","the other far one")
	s=Thieves.hideout(streets,V.new(0,0,0),{c=true,d=true},140,function() return 1 end)
	assert(s.key=="a" or s.key=="b","none far: the free ones")
	assert(Thieves.hideout(streets,nil,{a=true,b=true,c=true,d=true},140)==nil,"none free")
end)

test("snatched: the drop, the walker down, his Ryō gone, the thief off; then wanted, shown on his goal",function()
	local player,root,cattrs=walker(902,HubMap.Origin+V.new(0,3,10))
	local s=joined(player,500)
	Thieves.walking=function(p) local x=m.sessions[p];return x~=nil and x.phase=="Selection" and not x.finishing end
	figures={}
	assert(Thieves.snatch(player,clock),"the snatch did not start")
	local thief=figures[1]
	assert(thief and thief.model:GetAttribute("NinjaSnatchAt")==clock and thief.model:GetAttribute("NinjaSnatchDrop")==Thieves.DROP,"the clients' beats")
	assert(Thieves.hunting(player),"busy while robbed")
	clock+=Thieves.DROP+Thieves.CONTACT;runTimers()
	assert(wallet(player).ryo==400,"the purse: "..tostring(wallet(player).ryo))
	assert(cattrs.NinjaAct=="Robbed" and cattrs.NinjaActSeq==1 and typeof(cattrs.NinjaRobbedFrom)=="Vector3","the walker is not thrown down")
	assert(thief.model:GetAttribute("NinjaSay")==Thieves.LINE_SNATCH,"his line")
	clock+=Thieves.HIT;runTimers()
	local hunt=Thieves.hunts[player]
	assert(hunt and hunt.ryo==100 and hunt.name==thief.name and hunt.key and hunt.place,"not wanted")
	clock+=Thieves.FLEE;runTimers()
	assert(thief.model.Parent==nil,"the thief is still there")
	local hide=figures[#figures]
	assert(hide~=thief and hide.model:GetAttribute("NinjaWanted")==player.UserId and hide.line==Thieves.LINE_HIDE,"no figure where he hides")
	-- his view: the goal
	local view=Progression.view(player)
	assert(view.hunt and view.hunt.name==hunt.name and view.hunt.ryo==100 and view.hunt.bounty==Thieves.bounty(100),"the view")
	local goal=MastersView.goal(view)
	assert(goal.head=="GET YOUR 100 RYŌ BACK" and string.find(goal.sub,hunt.name,1,true) and string.find(goal.sub,hunt.place,1,true),"the goal: "..goal.head.." / "..goal.sub)
	-- the rogues leave him alone the while
	Thugs.live={market={root={Position=root.Position},street={key="market"},kit="Leaf",name="X"}}
	Thugs.racked={};Thugs.pending={}
	Thugs.tick(clock,{player},function() return true end)
	assert(Thugs.pending[player]==nil,"racked while hunting")
	Thugs.live={}
	-- the snatch never twice at once
	assert(not Thieves.snatch(player,clock),"snatched while hunting")
	-- found: the duel where he hides; won: his Ryō back and the bounty
	root.CFrame=hide.root.CFrame
	Thieves.tick(clock,.5,{player},Thieves.walking)
	-- (24/12) his line first, the time to read it, then the duel
	assert(s.phase=="Selection" and hide.model:GetAttribute("NinjaSay")=="YOU FOUND ME?!","the duel's curtain hid his line")
	local said=hide.model:GetAttribute("NinjaSayAt")
	clock+=.5;Thieves.tick(clock,.5,{player},Thieves.walking)
	assert(hide.model:GetAttribute("NinjaSayAt")==said,"he says it twice")
	clock+=Thieves.FOUND;runTimers()
	assert(s.phase=="Duel" and s.thug and s.thug.hunt and s.thug.name==hunt.name and hunt.fighting,"no fight where he hides")
	assert(s.bot.displayName==hunt.name,"the duel does not name him")
	local before=wallet(player).ryo
	for _=1,2 do
		if s.phase~="Duel" then break end
		s.finish(s.human,s.bot);s.finishing=false;s.phase="Duel"
	end
	local progress=s.progress
	m:selection(player)
	player.Character=player.ownCharacter
	assert(progress.thug and progress.thug.hunt and progress.thug.won and progress.thug.ryo==100+Thieves.bounty(100),"the result: "..tostring(progress.thug and progress.thug.ryo))
	assert(wallet(player).ryo>=before+150,"his Ryō back: "..tostring(wallet(player).ryo-before))
	assert(Thieves.hunts[player]==nil and Progression.view(player).hunt==nil,"still wanted")
end)

test("the hunt lost: the thief hides elsewhere; a duel left: back in hiding; after a while: gone",function()
	local player,root=walker(903,HubMap.Origin+V.new(0,3,10))
	local s=joined(player,300)
	Thieves.walking=function(p) local x=m.sessions[p];return x~=nil and x.phase=="Selection" and not x.finishing end
	local hunt=Thieves.wanted(player,{name="JIRO THE RAT",kit="Lion",ryo=90,from="Plaza"},clock)
	assert(hunt and hunt.key~="Plaza","he hides where he struck")
	local first=hunt.key
	root.CFrame=hunt.entry.root.CFrame
	Thieves.tick(clock,.5,{player},Thieves.walking)
	clock+=Thieves.FOUND;runTimers()
	assert(s.phase=="Duel" and hunt.fighting,"no fight")
	local before=wallet(player).ryo
	for _=1,2 do
		if s.phase~="Duel" then break end
		s.finish(s.bot,s.human);s.finishing=false;s.phase="Duel"
	end
	local progress=s.progress
	m:selection(player)
	player.Character=player.ownCharacter
	assert(progress.thug.hunt and not progress.thug.won and progress.thug.ryo==0,"the result")
	assert(wallet(player).ryo==before+(progress.ryo or 0),"a lost hunt cost him")
	assert(Thieves.hunts[player]==hunt and not hunt.fighting and hunt.key~=first and hunt.entry,"not hidden elsewhere: "..tostring(hunt.key))
	-- a duel left before it was decided: he is back in hiding
	root.CFrame=hunt.entry.root.CFrame
	s.lastLifecycle=-10
	Thieves.tick(clock,.5,{player},Thieves.walking)
	-- (a page opened while he says his line: no duel behind it, he waits)
	local walking=Thieves.walking
	Thieves.walking=function() return false end
	clock+=Thieves.FOUND;runTimers()
	assert(s.phase=="Selection" and not hunt.fighting,"a duel behind an open page")
	Thieves.walking=walking
	Thieves.tick(clock,.5,{player},Thieves.walking)
	clock+=Thieves.FOUND;runTimers()
	assert(hunt.fighting,"no second fight")
	-- (24/12, the CM while filming: the hunt stayed « fighting », its goal gone)
	m:selection(player)
	player.Character=player.ownCharacter
	assert(s.thug==nil,"the duel he left is still a thief's")
	Thieves.tick(clock,.5,{player},Thieves.walking)
	assert(not hunt.fighting and hunt.entry,"not back in hiding")
	assert(string.find(MastersView.goal(Progression.view(player)).head,"RYŌ BACK",1,true),"the goal forgot him: "..MastersView.goal(Progression.view(player)).head)
	-- the time runs out: gone with it
	clock=hunt.untilAt
	root.CFrame=CFrame.new(HubMap.Origin+V.new(0,3,10))
	Thieves.tick(clock,.5,{player},Thieves.walking)
	assert(Thieves.hunts[player]==nil and hunt.entry.model.Parent==nil,"still wanted after the time")
end)

test("the thief lands beside a walker who keeps going, not where he was",function()
	-- (24/12, read by the CM: twenty studs behind him at a walk)
	local player,root=walker(906,HubMap.Origin+V.new(0,3,10))
	joined(player,500)
	Thieves.walking=function() return true end
	figures={}
	local pace=19.6
	local at0=root.CFrame.Position
	rawset(root,"AssemblyLinearVelocity",V.new(0,0,pace))
	local spawned={}
	H.envBase.task.spawn=function(...) table.insert(spawned,table.pack(...)) end
	local ok=Thieves.snatch(player,clock)
	H.envBase.task.spawn=function() end
	assert(ok and #spawned==1 and spawned[1][1]==Thieves.glide,"the drop")
	local landing=spawned[1][4]
	local function at(t) root.CFrame=CFrame.lookAt(at0+V.new(0,0,pace*t),at0+V.new(0,0,pace*t+1)) end
	-- aimed from the start at where he will be; the walker's way followed
	at(0)
	local first=landing(0)
	at(Thieves.DROP)
	local last=landing(Thieves.DROP)
	assert((V.new(first.X,0,first.Z)-V.new(last.X,0,last.Z)).Magnitude<.5,"the thief's arc bends on the way: "..tostring((first-last).Magnitude))
	at(Thieves.DROP+Thieves.CONTACT)
	local gap=(V.new(last.X,0,last.Z)-V.new(root.Position.X,0,root.Position.Z)).Magnitude
	assert(gap<Thieves.LAND_SIDE+1.5 and gap>2,string.format("the blow %.1f studs from him",gap))
	-- he turned back in the middle: beside him still
	root.CFrame=CFrame.lookAt(at0+V.new(0,0,8),at0+V.new(0,0,7));rawset(root,"AssemblyLinearVelocity",V.new(0,0,-pace))
	local turned=landing(Thieves.DROP)
	assert((V.new(turned.X,0,turned.Z)-V.new(at0.X,0,at0.Z+8-pace*(Thieves.CONTACT+Thieves.LAG))).Magnitude<4.5,"he turned: the thief lands elsewhere")
	assert(Thieves.snatching[player].path.landing==turned,"the blow comes from where he landed")
	Thieves.snatching[player]=nil
end)

test("a rogue who took his Ryō (a toll paid, a fight lost) is wanted too",function()
	local player=walker(904,HubMap.Origin+V.new(0,3,10))
	local s=joined(player,1000)
	local entry={name="SLY TANUKI",kit="Mirage",street={key="Plaza"},model={Destroy=function() end}}
	Thugs.live={Plaza=entry}
	Thugs.pay(player,entry)
	assert(wallet(player).ryo==850,"the toll: "..tostring(wallet(player).ryo))
	local hunt=Thieves.hunts[player]
	assert(hunt and hunt.name=="SLY TANUKI" and hunt.ryo==150 and hunt.kit=="Mirage","not wanted after the toll")
	Thieves.clear(player)
	-- a racket's fight lost
	Thugs.live={Plaza=entry}
	Thugs.fight(player,entry,m)
	assert(s.phase=="Duel" and s.thug and s.thug.name=="SLY TANUKI" and not s.thug.hunt,"the racket's fight")
	for _=1,2 do
		if s.phase~="Duel" then break end
		s.finish(s.bot,s.human);s.finishing=false;s.phase="Duel"
	end
	local progress=s.progress
	m:selection(player)
	player.Character=player.ownCharacter
	-- (the duel's day quests paid first: 30 % of what he had then)
	local had=wallet(player).ryo-progress.thug.ryo
	assert(progress.thug.ryo==-Thugs.share(had,Thugs.LOSS,Thugs.LOSS_SHARE,Thugs.LOSS_MAX) and progress.thug.ryo<=-255,"the fight lost: "..tostring(progress.thug.ryo))
	assert(progress.thug.say and progress.thug.say.who=="SLY TANUKI","his last word is not his")
	hunt=Thieves.hunts[player]
	assert(hunt and hunt.ryo==-progress.thug.ryo and hunt.name=="SLY TANUKI","not wanted after the fight")
	Thieves.clear(player)
	Thugs.live={}
end)

test("what each screen plays: the thief's drop, blow and flight; the bandit's own drop; the walker thrown down",function()
	local Rogue=H.load("Client/KonohaRogueFX")
	local lens={["Rogue.Ambush"]=1.3,["Rogue.Heavy"]=.67,["Parkour.Leap"]=.5,["Rogue.Taunt"]=1}
	local function len(n) return lens[n] or 0 end
	local beats={drop=.84,hit=.67,flee=.8}
	local clip,t=Rogue.clipAt("snatch",10,10.42,beats,len)
	assert(clip=="Rogue.Ambush" and math.abs(t-.42)<1e-6,"the drop: "..tostring(clip))
	clip,t=Rogue.clipAt("snatch",10,11.1,beats,len)
	assert(clip=="Rogue.Heavy" and math.abs(t-.26)<1e-6,"the blow: "..tostring(clip))
	clip,t=Rogue.clipAt("snatch",10,10.84+.67+.4,beats,len)
	assert(clip=="Parkour.Leap" and math.abs(t-.25)<1e-6,"the flight: "..tostring(clip))
	-- the forest's bandit lands at the clip's own landing
	clip,t=Rogue.clipAt("ambush",10,10.45,.9,len)
	assert(clip=="Rogue.Ambush" and math.abs(t-.42)<1e-6,"the bandit's drop")
	clip,t=Rogue.clipAt("ambush",10,11,.9,len)
	assert(clip=="Rogue.Ambush" and math.abs(t-.94)<1e-6,"his landing")
	assert(Rogue.clipAt("ambush",10,11.5,.9,len)=="Rogue.Taunt","then his taunt")
	-- the walker's own screen: the robbery seen once, the fall's clips
	local Move=H.load("Client/HubMove")
	local mv={}
	assert(not Move.robbed(mv,nil,nil),"the first frame")
	assert(not Move.robbed(mv,nil,nil),"nothing new")
	assert(Move.robbed(mv,1,"Robbed"),"robbed not seen")
	assert(not Move.robbed(mv,1,"Robbed"),"seen twice")
	assert(not Move.robbed(mv,2,"Light1"),"a blow is no robbery")
	mv.fallAt=5
	assert(Move.falling(mv,5+Move.FALL-.01) and not Move.falling(mv,5+Move.FALL),"the fall's time")
	local Rules=H.load("Shared/HubFight")
	assert(type(Rules.Falls.Robbed)=="table" and Rules.Moves.Robbed==nil,"a fall is not a move a walker may send")
end)

test("a snatch on a walker who went into a duel or a menu: the thief leaves empty-handed",function()
	local player,_,cattrs=walker(905,HubMap.Origin+V.new(0,3,10))
	joined(player,500)
	local away=false
	Thieves.walking=function() return not away end
	figures={}
	assert(Thieves.snatch(player,clock),"the snatch did not start")
	away=true
	clock+=Thieves.DROP+Thieves.CONTACT;runTimers()
	clock+=Thieves.HIT+Thieves.FLEE;runTimers()
	assert(wallet(player).ryo==500 and cattrs.NinjaAct==nil and Thieves.hunts[player]==nil and not Thieves.hunting(player),"robbed while away")
	assert(figures[1].model.Parent==nil,"the thief stayed")
end)

test("the map rings the place nearest to where he hides",function()
	local ok,Map=pcall(H.load,"Client/MiniMap")
	if not ok then print("  (the map does not load headless: "..tostring(Map)..")");return end
	local street=HubMap.Streets[1]
	local spot=Map.goalSpot({state="ready",starter="Leaf",owned={Leaf=true},mastery={Leaf=10},hunt={name="X",ryo=50,at={street.at.X,street.at.Z}}})
	local Layout=H.load("Shared/KonohaLayout")
	local s=Layout.Scale or 1
	local near=Map.nearest(street.at.X/s,street.at.Z/s,400)
	assert(near and spot==near.id,"the ring: "..tostring(spot))
end)

print(string.format("NinjaDuel street economy (19/12): %d PASS",passed))
