-- The village's rivals (24/12, DEC-070; François: « l'envie de faire plus de matchs,
-- de jouer en ranked », alone in the village): thirty-two ninja played by the computer
-- on his own ladder (Shared/Rivals), what he and they did to each other kept in his
-- profile, their builds and their strength (Server/Rivals, Server/AI.between), the ones
-- who stand in the streets (Server/SoloPlay), a ranked duel from the page to the result
-- and to the next one (Server/Matches.rivalFight), what the screens say of it.
-- Headless: their bodies, their clothes and their tags are Studio checks.
local H=require("./Harness")
local V=H.V
local clock=8000
H.workspace.GetServerTimeNow=function() return clock end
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
local getService=H.envBase.game.GetService
local owners=0
H.envBase.game.GetService=function(g,name)
	if name=="HttpService" then return {GenerateGUID=function() owners+=1;return "server-"..owners end} end
	return getService(g,name)
end
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local World=H.load("Server/World")
World.arena=function() end
World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
local List=H.load("Shared/Rivals")
local Ranked=H.load("Shared/Ranked")
local Shop=H.load("Shared/Shop")
local Fighters=H.load("Shared/Fighters")
local KitTexts=H.load("Shared/KitTexts")
local HubMap=H.load("Shared/HubMap")
local S=H.load("Server/ProfileSchema")
local Repo=H.load("Server/ProfileRepository")
local AI=H.load("Server/AI")
local Rivals=H.load("Server/Rivals")
local SkillBuilds=H.load("Server/SkillBuilds")
local Matches=H.load("Server/Matches")
local Progression=H.load("Server/Progression")
local SoloPlay=H.load("Server/SoloPlay")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local WEEK="2026-12-25"
local inbox={}
local remote={FireClient=function(_,player,data) inbox[player]=inbox[player] or {};table.insert(inbox[player],data) end}
local function fakePlayer(id)
	local attrs={}
	return {UserId=id,Name="P"..id,DisplayName="P"..id,Parent=H.Players,
		SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
end

-- (31/12) the examiner of the stadium, once he is written: a skin of the list, real clothes, a name of his own
test("the tournament's examiner wears what the wardrobe has, and bears nobody else's name",function()
	local who=List.PROCTOR
	if not who then return end -- (none yet: the body before him stays)
	assert(List.SKINS[who.skin],"his skin");assert(type(who.look)=="table","what he wears")
	for slot,id in who.look do local item=Shop.item(id);assert(item and item.slot==slot,"he wears "..tostring(id).." as his "..slot) end
	for _,slot in {"top","bottom","feet"} do assert(who.look[slot] and not string.find(who.look[slot],"None"),"he has no "..slot) end
	local name=H.load("Shared/HubMap").Proctor.name
	assert(type(name)=="string" and name~="","he has no name of his own")
	for _,r in List.LIST do assert(string.upper(r.name)~=string.upper(name),name.." is a rival's") end
end)
test("thirty-two of them, four from each master, their names and clothes real",function()
	assert(#List.LIST==32,"how many: "..#List.LIST)
	local from,names={},{}
	local last=0
	for _,r in List.LIST do
		assert(#r.id<=12 and List.of(r.id)==r,"id "..r.id)
		assert(not names[r.name] and #r.name<=17,"name "..r.name);names[r.name]=true
		assert(Fighters[r.kit] and table.find(KitTexts.Order,r.kit),"kit of "..r.id)
		from[r.kit]=(from[r.kit] or 0)+1
		assert(r.rating>last,"the list out of order at "..r.id);last=r.rating
		assert(List.SKINS[r.skin],"skin of "..r.id)
		assert(List.WORDS[r.temper],"temper of "..r.id)
		assert(#r.dare>0 and #r.dare<=48,"dare of "..r.id)
		for slot,id in r.look do
			local item=Shop.item(id)
			assert(item,r.id.." wears "..tostring(id)..", not in the wardrobe")
			assert(item.slot==slot,r.id..": "..id.." is not a "..slot.." but a "..tostring(item.slot))
		end
		for _,slot in {"top","bottom","feet"} do assert(r.look[slot] and not string.find(r.look[slot],"None"),r.id.." has no "..slot) end
		local items=List.items(r.id)
		assert(#items>=4,"what the page dresses "..r.id.." in: "..#items)
	end
	for _,kit in KitTexts.Order do assert(from[kit]==4,kit..": "..tostring(from[kit])) end
end)

test("the ladder: his place among them, who he may fight, who is next, never twice the same after a win",function()
	local rows,at=List.ladder(WEEK,nil,1000,"ME")
	assert(#rows==33 and rows[at].me and rows[at].name=="ME" and rows[at].place==at,"his row")
	for i=2,#rows do assert(rows[i-1].rating>=rows[i].rating,"out of order at "..i) end
	assert(rows[at-1].rating>1000 and rows[at+1].rating<=1000,"his place")
	assert(List.can(rows,at,rows[at-1].id) and List.can(rows,at,rows[at-List.UP].id) and List.can(rows,at,rows[at+List.DOWN].id),"in reach")
	assert(not List.can(rows,at,rows[at-List.UP-1].id) and not List.can(rows,at,rows[at+List.DOWN+1].id) and not List.can(rows,at,"suzu") and not List.can(rows,at,"nobody"),"out of reach")
	local first,why=List.next(rows,at)
	assert(first==rows[at-1] and why=="climb","who is next")
	local record=List.new()
	List.record(record,WEEK,first.id,true,24)
	local rows2,at2=List.ladder(WEEK,record,1024,"ME")
	local second=List.next(rows2,at2,record)
	assert(second.id~=first.id,"the same one again")
	-- beaten by one: he is next until he is beaten
	List.record(record,WEEK,second.id,false,-20)
	local rows3,at3=List.ladder(WEEK,record,1004,"ME")
	local third,again=List.next(rows3,at3,record)
	assert(third.id==second.id and again=="revenge" and List.can(rows3,at3,second.id,record),"no revenge")
	List.record(record,WEEK,second.id,true,26)
	assert(record.revenge==nil and record.won[second.id]==1 and record.lost[second.id]==1,"the revenge taken")
	-- at the top: the one just under holds him to it
	local top,first1=List.ladder(WEEK,nil,2600,"ME")
	assert(first1==1,"the top")
	local under,hold=List.next(top,first1)
	assert(under==top[2] and hold=="hold","at the top")
	-- what the page shows: he is on it, never cut, at both ends too
	for _,mine in {400,1000,1500,2600} do
		local r,i=List.ladder(WEEK,nil,mine)
		local seen=List.around(r,i,6)
		local me=0
		for _,row in seen do if row.me then me+=1 end end
		assert(#seen==6 and me==1,"the rows at "..mine)
	end
	-- the ones he went past
	local r3,a3=List.ladder(WEEK,nil,1160)
	local r4,a4=List.ladder(WEEK,nil,1200)
	local names=List.passed(r3,a3,r4,a4)
	assert(#names>=1 and names[1]==r3[a3-1].name,"passed: "..table.concat(names,", "))
	assert(#List.passed(r4,a4,r4,a4)==0 and #List.passed(r4,a4,r3,a3)==0,"passed nobody")
end)

test("a week: a few points of difference, what was taken from them forgotten at the next",function()
	local moved=0
	for _,r in List.LIST do
		local d=List.drift(r.id,WEEK)
		assert(d==List.drift(r.id,WEEK) and math.abs(d)<=List.DRIFT,"the shift of "..r.id)
		if d~=List.drift(r.id,"2027-01-01") then moved+=1 end
	end
	assert(moved>=20,"the ladder never changes")
	local record=List.new()
	local was=List.rating("nao",WEEK,record)
	List.record(record,WEEK,"nao",true,24)
	assert(List.rating("nao",WEEK,record)==was-24,"what a win takes from him")
	assert(List.rating("nao","2027-01-01",record)==List.of("nao").rating+List.drift("nao","2027-01-01"),"kept past the week")
	for _=1,20 do List.record(record,WEEK,"nao",true,24) end
	assert(List.rating("nao",WEEK,record)==was-List.MOVED,"no floor")
	assert(List.valid(record),"the record")
	for _,bad in {{},{week="x",d={},won={},lost={nao=-1}},{week=WEEK,d={nao=999},won={},lost={}},{week=WEEK,d={},won={},lost={},last=4}} do assert(not List.valid(bad),"a broken record accepted") end
end)

test("the profile: a rival beaten moves both, a new rank pays its purse once, an old record keeps what it had",function()
	local p=S.new("dev_rivals")
	assert(S.validate(p),"a profile without them")
	local function run(kind,args) local q,r=S.apply(p,p.sequence+1,kind,args);p=q;return r end
	local r=run("rivalResult",{id="nao",week=WEEK,won=true})
	assert(r.before==1000 and r.after>1000 and r.opponent==List.of("nao").rating+List.drift("nao",WEEK),"the win")
	assert(p.rivals.d.nao==-r.delta and p.rivals.won.nao==1 and p.rivals.last=="nao" and S.validate(p),"the record")
	local lost=run("rivalResult",{id="ken",week=WEEK,won=false})
	assert(lost.delta<0 and p.rivals.revenge=="ken","the loss")
	assert(not pcall(S.apply,p,p.sequence+1,"rivalResult",{id="nobody",week=WEEK,won=true}),"nobody")
	assert(not pcall(S.apply,p,p.sequence+1,"rivalResult",{id="nao",week="soon",won=true}),"a bad week")
	assert(not pcall(S.apply,p,p.sequence+1,"rivalResult",{id="nao",week=WEEK,won="yes"}),"a result that is not one")
	-- up to GENIN: 200 Ryō, once
	local before=p.wallet.ryo
	local purse,n=0,0
	while p.ranked.rating<Ranked.Ranks[2].from and n<30 do
		n+=1
		local one=run("rivalResult",{id=if n%2==0 then "dai" else "riku",week=WEEK,won=true})
		purse+=one.purse or 0
	end
	assert(p.ranked.rating>=1100 and purse==Ranked.Ranks[2].ryo and p.wallet.ryo==before+purse,"GENIN's purse: "..purse.." after "..n)
	run("rivalResult",{id="sumi",week=WEEK,won=false});run("rivalResult",{id="katsu",week=WEEK,won=false})
	local again=0
	for _=1,6 do again+=run("rivalResult",{id="yuki",week=WEEK,won=true}).purse or 0 end
	assert(again==0 or p.ranked.rating>=Ranked.Ranks[3].from,"a purse twice: "..again)
	-- a record from before the purses: nothing for the ranks it had
	local old={rating=1230,games=40,wins=20,peak=1300}
	local out=Ranked.record(old,1500,true)
	assert(Ranked.purse(old,out.top)==0 and old.paid==3,"paid for a rank he had")
	assert(Ranked.valid(old),"the record's purse")
	local bad=S.copy(p);bad.rivals.won.nao=1.5
	assert(not S.validate(bad),"a broken record in the profile")
	assert(S.serializable(p),"JSON-safe")
end)

test("how hard they fight follows their rating; what they learned fits their master's tree",function()
	local last=-1
	for _,r in List.LIST do
		local x=List.strength(r.rating)
		assert(x>=last and x>=0 and x<=#AI.STEPS-1,"strength of "..r.id..": "..x);last=x
		assert(x<=0 or x>=#AI.STEPS-1 or math.abs(List.ratingAt(x)-r.rating)<1e-6,"the rating back from the strength of "..r.id)
		local own=List.strength(r.rating,r.kit)
		assert(own>=0 and own<=#AI.STEPS-1 and (List.EDGE[r.kit]>0)==(own<x) or x==own,"his kit's weight: "..r.id)
	end
	local slow=math.huge
	for k=0,(#AI.STEPS-1)*4 do
		local tune=AI.between(k/4)
		assert(tune.Reaction<=slow+1e-9,"slower to react at "..(k/4));slow=tune.Reaction
		for key,v in Config.AI do assert(type(tune[key])==type(v),"a tuning without "..key) end
	end
	assert(math.abs(AI.between(1).Reaction-AI.LEVELS.easy.Reaction)<1e-9 and math.abs(AI.between(2).Reaction-Config.AI.Reaction)<1e-9,"the steps are the levels")
	assert(AI.between(0).Strategy==false and AI.between(1).Strategy~=false,"the novice's quiet way")
	assert(AI.between(1).Opening==2.5 and AI.between(1.5).Opening<2 and AI.between(2).Opening==0 and AI.between(2.5).UltimateBelow==1,"what a level leaves out")
	for _,kit in KitTexts.Order do
		local had=-1
		for _,points in {0,8,30,55,80,100} do
			local nodes=Rivals.nodes(kit,points)
			local ok,why=SkillBuilds.validate(kit,nodes)
			assert(ok or #nodes==0,kit.." at "..points..": "..tostring(why))
			local cost=0
			for _,node in SkillBuilds.tree(kit).Nodes do if table.find(nodes,node.Id) then cost+=node.Cost or 0 end end
			assert(cost<=points,kit.." spends "..cost.." of "..points)
			assert(#nodes>=had,kit.." learns less with more");had=#nodes
		end
		assert(had>=6,kit.." at the top knows "..had)
	end
	local spec=Rivals.spec("suzu",2080)
	assert(spec.gated and #spec.nodes>0 and spec.unlocked[spec.nodes[1]],"the build of a duel")
	assert(Rivals.spec("nobody",1000)==nil,"nobody's build")
end)

test("in the streets: up to three around a walker who has a kit, the next one first; he walks up and it is there",function()
	local rows,at=List.ladder(WEEK,nil,1000)
	local shown={}
	local bodies={}
	local sp=SoloPlay.new({siteFree=function() return true end},{bodies=bodies,pay=function() end,rig=function() return nil end,random=function(a,b) return if a then a else 0 end,
		ladder=function() return rows,at,nil end,figure=function(c) table.insert(shown,c);return {Destroy=function() end} end})
	sp.nextChallenge=math.huge
	local street
	for _,x in HubMap.Streets do if x.key=="Plaza" then street=x end end
	local q=fakePlayer(71)
	local root={Position=HubMap.Origin+street.at+V.new(0,3,0)}
	bodies[q]={character={FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then root else nil end}}
	sp:update(1)
	assert(#shown==0,"a rival for a newcomer without a kit")
	q:SetAttribute("NinjaKit","Leaf")
	local t=1
	for _=1,8 do t+=SoloPlay.Rivals.every+.1;sp:update(t) end
	assert(#shown==SoloPlay.Rivals.most and #sp.rivals==SoloPlay.Rivals.most,"how many: "..#shown)
	assert(shown[1].id==rows[at-1].id,"not the next one first")
	local places,who={},{}
	for _,c in shown do
		assert(not places[c.site.key] and not who[c.id],"two at one place");places[c.site.key]=true;who[c.id]=true
		assert(List.can(rows,at,c.id),"one out of his reach")
		local at2=HubMap.Origin+c.site.at
		local d=(V.new(at2.X,0,at2.Z)-V.new(root.Position.X,0,root.Position.Z)).Magnitude
		assert(d>=SoloPlay.Rivals.near and d<=SoloPlay.Rivals.far,"at "..math.floor(d).." studs")
	end
	-- a place without a rogue before one with (his racket over the dare)
	local near={}
	for _,x in HubMap.Streets do if x.key~="Plaza" then table.insert(near,x) end end
	local free=SoloPlay.rivalSite(root.Position,near,{},nil,{})
	local other=SoloPlay.rivalSite(root.Position,near,{},nil,{[free.key]=true})
	assert(other and other.key~=free.key,"by the rogue")
	local all={};for _,x in near do all[x.key]=true end
	assert(SoloPlay.rivalSite(root.Position,near,{},nil,all)==free,"nowhere when every place has a rogue")
	-- (24/12, Studio: a challenger on a rival's very spot) one person a place
	local held=sp:standing()
	for _,c in sp.rivals do assert(held[c.site.key],"a rival's place is free") end
	sp.nextChallenge=0
	sp:challengeStep(t)
	assert(sp.challenge and not held[sp.challenge.site.key] and sp:standing()[sp.challenge.site.key],"the challenger stands on a rival")
	local first=sp.rivals[#sp.rivals]
	sp:summon("Lion",first.site,root.Position,t)
	assert(sp.challenge.site==first.site and table.find(sp.rivals,first)==nil,"the one who stood there stays")
	sp:challengeGone(t);sp.nextChallenge=math.huge
	sp.nextRival=0;sp:rivalsStep(t)
	assert(#sp.rivals==SoloPlay.Rivals.most,"nobody came in his place")
	-- from afar: no; beside him: the place, and he leaves the street
	assert(sp:acceptRival(q,shown[1].id)==nil,"taken from afar")
	root.Position=HubMap.Origin+shown[1].site.at+V.new(0,3,4)
	assert(sp:acceptRival(q,"nobody")==nil,"nobody")
	assert(sp:acceptRival(q,shown[1].id)==shown[1].site and #sp.rivals==SoloPlay.Rivals.most-1,"not accepted")
	assert(sp:acceptRival(q,shown[1].id)==nil,"taken twice")
	sp:update(t+SoloPlay.Rivals.stay+1)
	for _,c in sp.rivals do assert(c.at>t,"one who never leaves") end
end)

-- A profile on a memory store, a real session of Server/Matches.
test("a ranked duel, from the page to the next one: his name, his strength, the rank that moves, who he went past",function()
	Config.Progression.Enabled=true
	Progression.repo=nil;Progression.init(Repo.memoryStore())
	local player=fakePlayer(72)
	assert(Progression.load(player),"the profile")
	local m=Matches.new(remote)
	m:selection(player)
	local s=m.sessions[player]
	local function ask(payload) clock+=2;s.lastLifecycle=-10;payload.epoch=s.epoch;m:request(player,payload) end
	local rows,at=Progression.ladder(player)
	local target=rows[at-1]
	-- no kit yet: refused, he stays in the village
	ask({action="Rival",id=target.id})
	assert(s.phase=="Selection","a ranked duel without a kit")
	assert(Progression.chooseStarter(player,"Leaf"),"the first kit")
	assert(Progression.view(player).selected=="Leaf","the kit")
	ask({action="Rival",id="suzu"})
	assert(s.phase=="Selection","the top of the ladder at the first duel")
	ask({action="Rival",id=4});ask({action="Rival",id=string.rep("x",40)})
	assert(s.phase=="Selection","a name that is not one")
	inbox[player]={}
	ask({action="Rival",id=target.id})
	assert(s.phase=="Duel" and s.playerId=="Leaf" and s.botId==target.kit,"the duel: "..s.phase)
	-- (27/12, the DESIGN's run: « The Loudmouth » on the poster for Onigiri Ken) his name and his word are in the very
	-- first picture of it: the poster is written once
	do
		local first=nil
		for _,d in inbox[player] do if d.phase=="Duel" then first=d;break end end
		assert(first and first.bot.who==target.name and first.bot.whoSub and string.find(first.bot.whoSub,"^LEARNED FROM ") and first.dare and first.dare.who==target.name,"the first picture says "..tostring(first and first.bot.who))
		assert(s.unseen==nil,"the next duel would start unseen")
	end
	assert(s.rival and s.rival.id==target.id and s.bot.displayName==target.name,"his name: "..tostring(s.bot.displayName))
	assert(s.dare and s.dare.who==target.name and s.dare.line==List.of(target.id).dare,"his word")
	assert(type(Matches.aiLevel(s))=="table","his strength")
	for _=1,s.roundsToWin do s.finish(s.human,s.bot);clock+=3;runTimers() end
	assert(s.phase=="Result","not decided: "..s.phase)
	local r=s.progress and s.progress.ranked
	local v=s.progress and s.progress.rival
	assert(r and r.before==1000 and r.after>1000 and player:GetAttribute("NinjaRating")==r.after,"the rank did not move")
	assert(v and v.won==true and v.name==target.name and v.say and v.say.who==target.name and v.place<v.from and v.passed[1],"what the result says of him")
	assert(v.next and v.next.id~=target.id and List.of(v.next.id),"who is next")
	-- (27/12, the DESIGN's run: « Your First Duel » still the goal after two ranked duels won, by the computer in his place:
	-- those teach him nothing) fought by himself, one is enough
	do
		local View=H.load("Shared/MastersView")
		assert(View.firstDuel(Progression.view(player))==nil,"« YOUR FIRST DUEL » after a ranked duel")
	end
	-- (26/12: never paid until then) the purse: a duel's, and the share of the rank of whoever he beat
	do
		local Shop,Ranks=H.load("Shared/Shop"),H.load("Shared/Ranked")
		local share=Ranks.rank(target.rating).win
		local want=Shop.duelRyo({won=true,firstWinToday=true,ranked=share})
		assert(share and share>0 and s.progress.ryo==want,"a ranked win paid "..tostring(s.progress.ryo).." Ryō, not "..want)
		local other=Progression.versusEnded(player,"Leaf",true,0,1500)
		assert(other and other.ryo==Shop.duelRyo({won=true,ranked=Ranks.rank(1500).win}) and other.ryo>=Shop.Ryo.Finished+Shop.Ryo.Won+55,"a player beaten paid "..tostring(other and other.ryo))
	end
	-- straight to the next one, at the same place
	local site=s.site
	ask({action="Rival",id=v.next.id})
	assert(s.phase=="Duel" and s.rival.id==v.next.id and (site==nil or s.site==site),"the next one from the result")
	for _=1,s.roundsToWin do s.finish(s.bot,s.human);clock+=3;runTimers() end
	assert(s.phase=="Result" and s.progress.ranked.delta<0 and s.progress.rival.won==false and s.progress.rival.next.id==v.next.id,"a loss: the same one next")
	-- REMATCH: him again, ranked
	ask({action="Rematch"})
	assert(s.phase=="Duel" and s.rival and s.rival.id==v.next.id,"the rematch is not him")
	m:selection(player)
	assert(s.rival==nil and s.lastRival==nil,"the rival kept after it")
	-- a duel of THE 8 after that: not ranked
	ask({action="Start",player="Leaf",bot="Lion"})
	assert(s.phase=="Duel" and s.rival==nil,"a plain duel")
	for _=1,s.roundsToWin do s.finish(s.human,s.bot);clock+=3;runTimers() end
	assert(s.phase=="Result" and s.progress.ranked==nil and s.progress.rival==nil,"a plain duel moved the rank")
	Config.Progression.Enabled=false
end)

-- (25/12, François: « qu'on puisse déclencher un combat en patatant quelqu'un »)
test("a blow in the street opens the duel: a short word, a step apart, the blow counted; a master too; whoever defends a villager",function()
	Config.Progression.Enabled=true
	Progression.repo=nil;Progression.init(Repo.memoryStore())
	local HubFight=H.load("Server/HubFight")
	local player=fakePlayer(73)
	assert(Progression.load(player),"the profile")
	local m=Matches.new(remote)
	m:selection(player)
	HubFight.matches=m
	local s=m.sessions[player]
	-- a newcomer: his blow opens nothing
	local rows,at=Progression.ladder(player)
	local target=rows[at-1]
	clock+=5
	assert(not HubFight.open(player,target.id,nil,"Light",clock) and s.phase=="Selection","a duel without a kit")
	assert(Progression.chooseStarter(player,"Leaf"),"the first kit")
	clock+=5
	assert(HubFight.open(player,target.id,nil,"Light",clock),"the blow opens nothing")
	assert(s.phase=="Duel" and s.rival and s.rival.id==target.id,"the duel")
	local K=Matches.Struck
	assert(s.dare and s.dare.struck and s.dare.who==target.name and s.dare.line~=List.of(target.id).dare,"his word at a blow: "..tostring(s.dare and s.dare.line))
	local wait=s.introUntil-s.combat.now
	assert(wait<=2.4 and wait<Matches.Dare.line+Matches.Dare.vs,"as long as a dare: "..wait)
	assert((s.human.root.Position-s.bot.root.Position).Magnitude<=K.start*2+.5,"they stand far apart")
	assert(s.opened==nil,"kept for the next duel")
	-- at BEGIN: he reels from it, a little health gone
	local whole=s.bot.health
	clock+=wait+.05;s.combat.now=clock;s.combat:runScheduled()
	assert(math.abs((whole-s.bot.health)-s.bot.def.Health*K.Light)<1e-3,"the blow does not count: "..whole-s.bot.health)
	assert(s.bot.reaction~=nil or s.bot.state=="Stunned","he stands there")
	-- two blows in a row open one duel
	assert(not HubFight.open(player,target.id,nil,"Light",clock),"a second duel")
	m:selection(player);clock+=5
	-- a master at home: his lesson when it is time, else a bout; his heavy blow counts more
	assert(HubFight.open(player,nil,"Lion","Heavy",clock),"a master struck")
	assert(s.phase=="Duel" and s.botId=="Lion" and s.rival==nil and s.dare.struck and s.dare.kit=="Lion","his bout")
	m:selection(player);clock+=5
	assert(not HubFight.open(player,nil,"Nobody","Light",clock) and s.phase=="Selection","a master who is not one")
	-- a villager beaten: somebody he may fight steps in, once in a while
	player.Character={FindFirstChild=function() return nil end}
	m.solo={ladderOf=function() return Progression.ladder(player) end,rivalFor=SoloPlay.rivalFor,rivals={},rivalGone=function() end,leave=function() end}
	player:SetAttribute("NinjaKit","Leaf")
	local walking=HubFight.walking
	HubFight.walking=function() return true end
	clock+=5
	assert(HubFight.defend(player,clock),"nobody comes")
	assert(s.phase=="Duel" and s.rival and s.dare.struck,"his defender")
	whole=s.bot.health
	clock+=3;s.combat.now=clock;s.combat:runScheduled()
	assert(s.bot.health==whole,"a blow he never took")
	m:selection(player);clock+=5
	assert(not HubFight.defend(player,clock) and s.phase=="Selection","one comes at every blow")
	HubFight.walking=walking
	HubFight.matches=nil
	Config.Progression.Enabled=false
end)

-- (27/12) Several walkers in the village: whoever stands in the street came for one of them, everybody can press or strike him.
test("a duelist in the street, several walkers: he leaves it only for a duel that is really fought, and it is fought where he stood",function()
	Config.Progression.Enabled=true
	Progression.repo=nil;Progression.init(Repo.memoryStore())
	local HubFight=H.load("Server/HubFight")
	local m=Matches.new(remote)
	HubFight.matches=m
	local street=nil
	for _,x in HubMap.Streets do if not x.up and not x.far then street=x break end end
	local stood=HubMap.Origin+street.at+V.new(0,3,4)
	local bodies={}
	m.solo=SoloPlay.new(m,{bodies=bodies})
	local function comes(id,kit)
		local p=fakePlayer(id)
		assert(Progression.load(p),"the profile")
		if kit then assert(Progression.chooseStarter(p,kit),"his kit") end
		m:selection(p)
		bodies[p]={character={FindFirstChild=function() return {Position=stood} end}}
		return p,m.sessions[p]
	end
	local function ask(p,payload) clock+=2;local s=m.sessions[p];s.lastLifecycle=-10;payload.epoch=s.epoch;m:request(p,payload) end
	local function stands(id) local taken=0;table.clear(m.solo.rivals);local c={id=id,site=street,at=clock,leaveAt=math.huge,model={Destroy=function() taken+=1 end}};table.insert(m.solo.rivals,c);return function() return m.solo.rivals[1]==c and taken==0 end end
	local new,his=comes(81,nil)
	local one,s=comes(82,"Leaf")
	-- the top of the ladder waits for somebody who is near it: neither a newcomer nor a beginner takes him away
	local there=stands("suzu")
	inbox[one]={};inbox[new]={}
	ask(new,{action="Rival",id="suzu",street=true})
	assert(his.phase=="Selection" and there(),"gone for a newcomer who has no kit")
	ask(one,{action="Rival",id="suzu",street=true})
	assert(s.phase=="Selection" and there(),"gone for a beginner he will not fight")
	local said=inbox[one][#inbox[one]].notice
	assert(type(said)=="string" and string.find(string.upper(said),"TOO FAR"),"nothing tells him why: "..tostring(said))
	clock+=5
	assert(not HubFight.open(one,"suzu",nil,"Light",clock) and there(),"gone for a blow that opens nothing")
	-- one he may fight: there, and he is no longer in the street
	local rows,at=Progression.ladder(one)
	local id=rows[at-1].id
	there=stands(id)
	ask(one,{action="Rival",id=id,street=true})
	assert(s.phase=="Duel" and s.rival.id==id and not there() and #m.solo.rivals==0,"the duel, and he is still in the street")
	assert(s.site and s.site.key==street.key,"not fought where he stood: "..tostring(s.site and s.site.key))
	-- struck: the same
	m:selection(one);clock+=5
	there=stands(id)
	assert(HubFight.open(one,id,nil,"Light",clock) and s.site and s.site.key==street.key and not there(),"struck, not where he stood")
	-- asked from the page of duels: whoever stands somewhere is left there
	m:selection(one);clock+=5
	there=stands(id)
	ask(one,{action="Rival",id=id})
	assert(s.phase=="Duel" and there(),"taken from the street from a page")
	HubFight.matches=nil
	Config.Progression.Enabled=false
end)

test("the screens: the page's rows, what is at stake, the card's news, the tag over a head",function()
	local Board=H.load("Client/DuelBoard")
	local record=List.new()
	List.record(record,WEEK,"sumi",false,-15)
	local view=List.view(WEEK,record,{rating=1124,games=14,wins=9,peak=1130},"ME")
	assert(view.place and view.of==33 and #view.rows==6 and view.next=="sumi" and view.why=="revenge","the view")
	local mine=0
	for _,row in view.rows do
		if row.me then mine+=1 else assert(row.win>0 and row.loss<0 and type(row.can)=="boolean","a row without its stakes") end
	end
	assert(mine==1,"his row in the view")
	-- fallen five places under the one who beat him: both on the page, on a phone too
	local far=List.new();List.record(far,WEEK,"rei",false,0)
	for _,rating in {1100,1110,1125} do
		local v=List.view(WEEK,far,{rating=rating,games=14,wins=9,peak=1130},"ME")
		for _,n in {6,5} do
			local me,nxt=false,false
			local rows=Board.ladderRows(v,n)
			for _,row in rows do me=me or row.me==true;nxt=nxt or row.id==v.next end
			assert(#rows==n and me and nxt,"he or the next one cut at "..rating.." of "..n)
		end
	end
	assert(Board.stakes({win=17,loss=-15})=="WIN +17    LOSE -15","the stakes")
	assert(Board.score({won=2,lost=1})=="WON 2, LOST 1" and Board.score({won=0,lost=0})==nil,"the score")
	local UI=H.load("Client/UI")
	local news=UI.rankNews({before=1238,after=1262,delta=24,rankUp=true,purse=400,rank={id="Chunin",name="CHUNIN"}},{won=true,place=15,passed={"A","B"},next={id="x",name="C",rating=1265}})
	assert(news.name=="NEW RANK: CHUNIN" and news.rating==1262 and news.delta==24 and news.from==0 and news.to>0 and news.to<.2 and news.place==15,"a new rank")
	assert(news.sub=="+400 RYŌ  •  YOU PASSED A AND B  •  188 MORE TO JONIN","its line: "..news.sub)
	local down=UI.rankNews({before=1148,after=1133,delta=-15,rank={id="Genin",name="GENIN"}},{won=false,place=21,passed={},next={id="x",name="JUN",rating=1195}})
	assert(down.to<down.from and down.sub=="62 BEHIND JUN  •  117 MORE TO CHUNIN","a loss: "..down.sub)
	assert(UI.rankNews(nil)==nil and UI.rankNews({after=2100,delta=3,rank={id="Kage",name="KAGE"}}).to==1,"no rank; the last one")
	assert(UI.rivalButton({won=true,next={name="JUN"}})=="NEXT: JUN" and UI.rivalButton({won=false})=="REVENGE" and UI.rivalButton(nil)==nil,"the card's button")
	local Tags=H.load("Client/RivalTags")
	local facts=Tags.facts("jun",1180,{next="jun"})
	assert(facts.name=="JUN THE ECHO" and facts.rank=="Genin" and facts.next==true and Tags.facts("jun",1180,nil).next==false and Tags.facts("nobody",1,nil)==nil,"the tag")
	-- in the streets: who is seen, who is the next one, where
	local told=nil
	local function model(id,at)
		local body={Position=at,Parent=true}
		return {PrimaryPart=body,Parent=true,GetAttribute=function(_,k) return if k=="NinjaRival" then id elseif k=="NinjaRivalRating" then 1180 else nil end,FindFirstChild=function() return nil end}
	end
	local jun,rei=model("jun",V.new(10,3,20)),model("rei",V.new(400,3,0))
	local other={GetAttribute=function() return nil end}
	local tags=Tags.new({palette={}},nil,nil,function() return {next="jun"} end,function() return "chakra" end,function(list) told=list end)
	tags.build=function() return nil end
	local streets={jun,rei,other}
	local world={FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then {FindFirstChild=function() return {GetChildren=function() return streets end} end} else nil end}
	tags:refresh(world,V.new(0,0,0))
	assert(#told==2 and tags:where("jun").X==10 and tags:where("nao")==nil,"who stands in the streets")
	local n=0
	for _,p in told do if p.next then n+=1;assert(p.id=="jun","the wrong one next") end end
	assert(n==1,"nobody is next on the map")
	table.remove(streets,1);jun.Parent=nil
	tags:refresh(world,V.new(0,0,0))
	assert(#told==1 and tags:where("jun")==nil,"he left: his dot stays")
	-- (24/12, Studio) down a street, the nearest name only where two would cover each other
	local room=Tags.room({{x=500,y=200,w=150,h=64},{x=540,y=230,w=150,h=64},{x=700,y=200,w=150,h=64},{x=560,y=180,w=150,h=64}})
	assert(room[1] and not room[2] and room[3] and not room[4],"one name over another")
	local yaw=3
	for _=1,200 do yaw=Tags.turn(yaw,-3,1/60) end
	assert(math.abs(((yaw+3+math.pi)%(2*math.pi))-math.pi)<.05 and yaw>3,"turned the long way round: "..yaw)
end)

print(("Rivals: %d tests passed"):format(passed))
