-- The way in (26/11, DEC-054; François: « en dehors du village […] un combat
-- sans compétence très court, contre un PNJ, on arrive par une forêt », « je
-- veux plus qu'il apparaisse nu »). Server/Forest and Matches.forestFight: a new
-- player walks to the bandit, a fight of one short round where no technique,
-- tool, awakening, ultimate nor substitution answers (Combat's `bare`), the
-- coach without the jutsu and tool prompts; the bandit down, the path, the
-- gate's foot opens the creation, then Konoha for good. The forest's place on
-- the map (HubMap.Forest) and its build (Server/Hub.forestOutside).
-- Real Matches / Combat / AI on harness rigs and a scripted clock; the look is
-- a Studio check.
local H=require("./Harness")
local V=H.V
local clock=5000
H.workspace.GetServerTimeNow=function() return clock end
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
local marked={} -- what the last body of that name came into the world with
World.rig=function(parent,def,cf,name,_,marks) marked[name]=marks or false;return H.buildRig(parent,def,cf,name) end
local Matches=H.load("Server/Matches")
local SoloPlay=H.load("Server/SoloPlay")
local Progression=H.load("Server/Progression")
local AI=H.load("Server/AI")
local HubMap=H.load("Shared/HubMap")
local Config=H.load("Shared/Config")
local Forest=H.load("Server/Forest")
local Hub=H.load("Server/Hub")
local Coach=H.load("Server/Coach")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local inbox={}
local remote={FireClient=function(_,player,data) inbox[player]=inbox[player] or {};table.insert(inbox[player],data) end}
local function last(player) local l=inbox[player];return l and l[#l] end
local function fakePlayer(id)
	local attrs={}
	return {UserId=id,Name="P"..id,DisplayName="P"..id,Parent=H.Players,
		SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
end
-- A walker: his root, moved by the test.
local function walker(at)
	local root={Position=at}
	local model={PivotTo=function(_,cf) root.Position=cf.Position end}
	root.Parent=model
	return {character={FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then root else nil end}},root
end

test("the forest: beyond the great gate, outside the village, its path from the far end to the gate, the bandit on it",function()
	local F=HubMap.Forest
	assert(HubMap.inForest(HubMap.Spawns.forest.at) and not HubMap.inside(HubMap.Spawns.forest.at),"the spawn")
	assert(F.z0>HubMap.MaxZ,"the forest overlaps the village")
	assert(HubMap.inForest(F.bandit) and HubMap.inForest(F.clearing.at) and HubMap.inForest(F.gate),"its marks")
	assert(F.path.a.Z>F.clearing.at.Z and F.clearing.at.Z>F.gate.Z,"spawn, clearing, gate: in that order along the path")
	assert(math.abs(F.bandit.Z-F.clearing.at.Z)<F.clearing.radius,"the bandit is not at the clearing")
	local place=HubMap.placeAt(HubMap.Origin+HubMap.Spawns.forest.at)
	assert(place and place.id=="Forest","the HUD's place: "..tostring(place and place.id))
end)

test("its build: trees thick off the path, the clearing and the gate's foot; not too many",function()
	local F=HubMap.Forest
	local S=HubMap.Scale
	local a=F.path.a/S
	local trees=Hub.forestTrees()
	assert(#trees>=70 and #trees<=200,"trees: "..#trees)
	for _,t in trees do
		local at=V.new(t[1],0,t[2])
		assert(math.abs(at.X-a.X)>F.path.width/S/2+2 or at.Z>a.Z+4,"a tree on the path at "..tostring(at))
		assert(((at-F.clearing.at/S)*V.new(1,0,1)).Magnitude>F.clearing.radius/S,"a tree in the clearing at "..tostring(at))
		assert(((at-F.gate/S)*V.new(1,0,1)).Magnitude>12,"a tree at the gate's foot")
	end
	local g=Hub.forestOutside(H.envBase.Instance.new("Folder"))
	assert(g and g.Name=="Forest" and g:GetAttribute("Trees")==#trees,"no forest built")
	print("     "..#trees.." trees")
end)

test("the high road (21/12): giants placed by hand, a first run reaches the ledge, branches cross the forest to the gate",function()
	local F,S,G=HubMap.Forest,HubMap.Scale,Hub.GIANT
	local Move=H.load("Client/HubMove")
	local reach=Move.CLIMB*Move.CLIMB_TIME
	assert(G.Ledge*S<reach and (G.Top-G.Ledge)*S<reach,"a run up ("..reach..") does not reach the ledge or the top")
	assert(G.Top*S>75,"not a giant: "..G.Top*S)
	for i,t in Hub.GIANTS do
		local at=V.new(t[1],0,t[2])
		assert(math.abs(t[1])-G.Foot>F.path.width/S/2+4,"giant "..i.." on the path")
		assert(((at-F.clearing.at/S)*V.new(1,0,1)).Magnitude-G.Foot>F.clearing.radius/S,"giant "..i.." in the clearing")
		assert(((at-F.gate/S)*V.new(1,0,1)).Magnitude-G.Foot>12,"giant "..i.." at the gate's foot")
		assert(t[1]>F.x0/S+G.Foot and t[1]<F.x1/S-G.Foot and t[2]>F.z0/S+G.Foot and t[2]<F.z1/S-G.Foot,"giant "..i.." out of the forest")
	end
	-- every giant is on the road, the first by the spawn, one by the gate
	local seen={[1]=true}
	for _=1,#Hub.GIANTS do for _,b in Hub.GIANT_BRANCHES do if seen[b[1]] or seen[b[2]] then seen[b[1]]=true;seen[b[2]]=true end end end
	for i in Hub.GIANTS do assert(seen[i],"giant "..i.." is not on the road") end
	-- the clearing keeps its sky
	local c=F.clearing.at/S
	for _,b in Hub.GIANT_BRANCHES do
		local p,q=Hub.GIANTS[b[1]],Hub.GIANTS[b[2]]
		for k=0,20 do
			local x,z=p[1]+(q[1]-p[1])*k/20,p[2]+(q[2]-p[2])*k/20
			assert(math.sqrt((x-c.X)^2+(z-c.Z)^2)>F.clearing.radius/S+Hub.GIANT.BranchWide/2,"branch "..b[1].."-"..b[2].." over the clearing")
		end
	end
	for _,t in Hub.forestTrees() do
		for _,g in Hub.GIANTS do assert(math.sqrt((t[1]-g[1])^2+(t[2]-g[2])^2)>G.Foot+5,"a tree inside a giant") end
	end
end)

test("bare: strikes, guard, dodge, jump and grab answer; no technique, tool, awakening, ultimate, chakra nor substitution",function()
	local m=Matches.new(remote)
	local player=fakePlayer(41)
	m:selection(player)
	Forest.matches=m
	assert(m:forestFight(player),"no forest fight")
	local s=m.sessions[player]
	assert(s.phase=="Duel" and s.bare and s.techniquesDisabled and s.roundsToWin==1 and s.site and s.site.forest and string.sub(s.site.key,1,7)=="Forest_","the fight's frame")
	-- (27/12) another new player meets his bandit while he fights: each has a ring of his own
	local two=fakePlayer(42);m:selection(two);assert(m:forestFight(two));local rings={};for _,r in m:activeSites() do rings[r.key]=true end
	local n=0;for _ in rings do n+=1 end;assert(n==2,n.." ring(s) for two fights in the forest");m:selection(two)
	assert(s.human.fighterId==Forest.KIT and s.bot.fighterId==Forest.BANDIT_KIT and Matches.aiLevel(s)=="first","the bodies, the novice")
	-- (26/11) the CM's words: his name, his line in the dare's bubble, no VS card
	local Banter=H.load("Shared/Banter")
	assert(Forest.NAME==Banter.Bandit.name and s.bot.displayName==Forest.NAME,"his name")
	assert(s.dare and s.dare.who==Forest.NAME and s.dare.line==Banter.Bandit.beforeFight and s.dare.vsFor==0,"his line before the fight")
	assert(s.dare.lineFor<(s.introUntil-s.combat.now),"the bubble outlasts the intro")
	assert(s.coach and s.coach.done.signature and s.coach.done.tool,"the coach still teaches the jutsu and the tool")
	assert(Coach.snapshot(s)==nil or Coach.snapshot(s).total==#Coach.Prompts-2,"the coach's count")
	-- (26/11, seen in the game) the banner says the forest, not a street duel; the
	-- snapshot says bare (the screen shows no jutsu, no ultimate's scroll)
	local snap=m:view(s,s,s.human,s.bot)
	assert(snap.bare==true and snap.site and snap.site.forest==true and #snap.human.techniques==0 and not snap.human.ultimateReady,"the forest's snapshot")
	-- (19/12, François: « le premier bandit n'a pas d'identité propre », « en
	-- débutant, à sa façon ») the bandit's own clips and the novice's, named
	-- for every screen
	assert(s.bot.clips=="Rogue" and s.human.clips=="Novice","the bodies' own clips: "..tostring(s.bot.clips).." / "..tostring(s.human.clips))
	assert(snap.bot.clips=="Rogue" and snap.human.clips=="Novice","the snapshot does not say whose clips")
	assert(s.site.forest==true,"the forest's site")
	local okUI,UI=pcall(H.load,"Client/UI")
	if okUI and UI and UI.stageName then
		local name=UI.stageName({site={place="THE FOREST",street=true,forest=true}})
		assert(name=="OUTSIDE KONOHA  •  THE FOREST","the banner: "..name)
	end
	local c=s.combat
	c.now=s.introUntil+.1
	s.human.chakra=100
	for _,action in {"Technique1","Technique2","Tool","Ultimate","Awaken","Substitute","Seals","Seal1","ChakraLoad","Arm","Pursuit"} do
		local ok,why=c:request(s.human,action,nil,c.now)
		assert(ok==false,action.." answered in the forest ("..tostring(why)..")")
	end
	local ok,why=c:request(s.human,"Attack",nil,c.now,{chakra=true})
	assert(ok==false,"a chakra strike answered")
	ok,why=c:request(s.human,"Attack",nil,c.now)
	assert(ok~=false,"the strike: "..tostring(why))
	-- (18/12, DEC-056, JOUEUR-002) no inspiration's title on him, under his name
	s.owner.DisplayName="Francois";s.avatarBody=true
	local mine=m:view(s,s,s.human,s.bot).human
	s.avatarBody=nil
	local Config=H.load("Shared/Config")
	assert(mine.whoSub==Config.Bare.Sub,"under his name: "..tostring(mine.whoSub))
	-- the touch screen shows only what answers (the same list as the server's)
	local T=H.load("Client/TouchControls")
	local function btn(name) return {Name=name,Visible=true,IsA=function(_,c) return c=="GuiObject" end} end
	local extraList={btn("Substitute"),btn("Arm"),btn("Chakra"),btn("Lock"),btn("Awaken"),btn("Ultimate")}
	local extras={Visible=true,GetChildren=function() return extraList end}
	local byName={Tool={},Grab={}}
	for _,b in extraList do byName[b.Name]=b end
	local pad=setmetatable({gui={Enabled=false},input={touch=true},camera={},buttons=byName,
		skipButton={},jutsu={{},{},{},{}},extras=extras,sealsButton={},held={}},{__index=T})
	pad:render(snap);pad.page=true;pad:render(snap)
	assert(pad.sealsButton.Visible==false and not pad.page,"the seals offered bare-handed")
	for i,b in pad.jutsu do assert(not b.Visible,"a jutsu offered bare-handed: "..i) end
	assert(pad.buttons.Tool.Visible==false and pad.buttons.Grab.Visible~=false,"the tool offered, or the grab hidden")
	for _,b in extraList do
		local press=T.EXTRA_PRESS[b.Name]
		assert(b.Visible==(press==nil or not Config.Bare.Refused[press]),b.Name.." shown: "..tostring(b.Visible))
	end
	-- (18/12, seen in Studio) no substitution charges on the bars: the bare
	-- fight refuses the substitution to both fighters
	if okUI and UI and UI.subPips then
		local function pip() return {pip={Visible=true},fill={}} end
		local widget={subLabel={Visible=true},pips={pip(),pip()}}
		UI.subPips(widget,{subCharges=2},not snap.bare)
		assert(widget.subLabel.Visible==false and not widget.pips[1].pip.Visible and not widget.pips[2].pip.Visible,"SUB shown bare-handed")
		UI.subPips(widget,{subCharges=1,subRegen=3},true)
		assert(widget.subLabel.Visible and widget.pips[2].pip.Visible,"SUB hidden in a ninja's fight")
		-- (18/12, seen in Studio) the bandit's result page: no earnings, rank or
		-- buttons, so no 630 px page under two lines
		assert(UI.resultHeight(false,false,false)<UI.RESULT_FULL/2,"the bandit's page")
		assert(UI.resultHeight(true,false,true)==UI.RESULT_FULL and UI.resultHeight(false,false,true)==UI.RESULT_FULL,"a duel's page")
	end
	-- a name cut to a thumb's width never splits a letter
	assert(T.cut("KONOHA GŌRIKI",8)=="KONOHA G" and T.cut("GŌRIKISENPŪ",9)=="GŌRIKISEN" and T.cut("LEAF",9)=="LEAF","the cut")
end)

-- (18/12, seen in Studio) a rogue by the gate does not rack the newcomer who
-- has not chosen his inspiration yet; once he has, he is a walker like any
test("the rogues leave alone the newcomer without an inspiration",function()
	local Thugs=H.load("Server/Thugs")
	assert(Thugs.spares({needStarter=true}) and not Thugs.spares({needStarter=false}) and not Thugs.spares(nil),"who is spared")
	local player=fakePlayer(61)
	player.Character={FindFirstChild=function(_,n) if n=="HumanoidRootPart" then return {Position=V.new(0,3,0)} end end}
	local entry={root={Position=V.new(4,3,0)},street={key="GateTest"}}
	local liveWas,pendingWas,stopWas=Thugs.live,Thugs.pending,Thugs.stop
	Thugs.live={GateTest=entry};Thugs.pending={}
	local stopped=0
	Thugs.stop=function(p) stopped+=1;Thugs.pending[p]={entry=entry,at=0} end
	local view={needStarter=true}
	local ok,err=pcall(function()
		Thugs.tick(1000,{player},function() return not Thugs.spares(view) end)
		assert(stopped==0,"the newcomer was racked")
		view={needStarter=false}
		Thugs.tick(1001,{player},function() return not Thugs.spares(view) end)
		assert(stopped==1,"a walker with his inspiration was not stopped")
	end)
	Thugs.live,Thugs.pending,Thugs.stop=liveWas,pendingWas,stopWas
	assert(ok,tostring(err))
end)

-- (26/11, passe 3, seen in the game) a walker without a kit who strikes a
-- rogue fights him bare-handed, not through the 30 steps of a training
test("a rogue's fight without a kit: bare hands, no lesson, no technique",function()
	local m=Matches.new(remote)
	local player=fakePlayer(43)
	m:selection(player)
	assert(m:thugFight(player,"Sand","Residences","novice"),"no rogue fight")
	local s=m.sessions[player]
	assert(s.phase=="Duel" and s.bare==true and s.tutorial==nil,"a training in the rogue's fight")
	assert(s.bot.rogue==true,"the rogue")
	local snap=m:view(s,s,s.human,s.bot)
	assert(snap.bare==true and #snap.human.techniques==0,"techniques shown in the bare fight")
	m:selection(player)
	assert(s.bare==nil,"bare hands kept after the fight")
end)

-- (01/01/2027, seen in Studio: « Fight again » after a rogue, and the master whose moves he used stood there instead)
test("a rogue who was fought has left the street: no second go at him, on the page nor from the server",function()
	local UI=H.load("Client/UI")
	assert(UI.noRematch({thug={kit="Leaf",won=true}}) and UI.noRematch({thug={kit="Leaf",won=false,hunt=true}}),"« Fight again » is offered")
	assert(not UI.noRematch({challenge={kit="Leaf"}}) and not UI.noRematch({}) and not UI.noRematch(nil),"and refused to the others")
	local m=Matches.new(remote)
	local player=fakePlayer(48)
	m:selection(player)
	local s=m.sessions[player]
	local function again(progress)
		assert(m:thugFight(player,"Leaf","Residences","novice"),"no rogue fight")
		s.phase="Result";s.progress=progress;s.thug=nil
		s.bucket.tokens=100;s.lastLifecycle=-10
		m:request(player,{action="Rematch",epoch=s.epoch})
		local at=s.phase;if at~="Selection" then m:selection(player) end
		return at
	end
	assert(again({thug={kit="Leaf",won=true}})=="Selection","asked for all the same, a duel with the kit's master begins")
	assert(again({})=="Duel","an ordinary duel is fought again")
end)

-- (01/01/2027, François: « sous le premier bandit on voit Lee apparaître puis disparaître ») marked once he was there, he was the
-- kit whose moves he uses until the screens had dressed him
test("a rogue is one before he is in the world, and wears nothing of the kit whose moves he uses; who fights him, and the masters, are seen",function()
	local Lee=H.load("Client/LeeFX")
	local m=Matches.new(remote)
	local player=fakePlayer(47)
	m:selection(player)
	local function check(what)
		assert(type(marked.AIFighter)=="table" and marked.AIFighter.NinjaRogueLook==true,what..": a body without his mark")
		assert(marked.PlayerFighter==false,what..": the walker's own body unseen")
		local s=m.sessions[player]
		assert(Lee.carriesWeights(m:view(s,s,s.human,s.bot).bot)==false,what..": Lee's weights round his shins")
		marked={}
	end
	assert(m:thugFight(player,"Leaf","Residences","novice"),"no rogue fight");check("the rogue")
	m:selection(player)
	-- (with a kit, the rogue has all of his: the weights' technique too)
	local view,owns,spec=Progression.view,Progression.owns,Progression.kitSpec
	Progression.view=function() return {selected="Lion",owned={Lion=true}} end;Progression.owns=function() return true end;Progression.kitSpec=function() return nil end
	local ok=m:thugFight(player,"Leaf","Residences","novice")
	Progression.view,Progression.owns,Progression.kitSpec=view,owns,spec
	assert(ok,"no rogue fight with a kit");check("the rogue of a walker who has a kit")
	m:selection(player)
	assert(m:forestFight(player)~=false,"no forest fight");check("the bandit")
	m:selection(player)
	assert(m:start(player,"Lion","Leaf",false),"no duel")
	assert(marked.AIFighter==false and marked.PlayerFighter==false,"a master unseen in his own duel")
	m:selection(player)
end)

test("the way in: the walk, the bandit there and then, a very short fight, the path, the gate's foot, Konoha",function()
	local m=Matches.new(remote)
	local player=fakePlayer(42)
	m:selection(player)
	Forest.matches=m
	Hub.bodies=Hub.bodies or {}
	local body,root=walker(HubMap.Origin+HubMap.Spawns.forest.at+V.new(0,3,0))
	Hub.bodies[player]=body
	Forest.state[player]={stage="forest",at=0}
	local s=m.sessions[player]
	-- far from him, not yet
	Forest.tick(1)
	assert(Forest.of(player)=="forest" and s.phase=="Selection","the bandit came at once")
	-- (26/11, seen in the game) still where he appeared (the loading screen): he waits
	Forest.tick(60)
	assert(Forest.of(player)=="forest" and s.phase=="Selection","the bandit came under the loading screen")
	-- he walks up the path: the bandit is on him
	root.Position=HubMap.Origin+HubMap.Forest.bandit+V.new(0,3,Forest.TRIGGER-4)
	Forest.tick(2)
	-- (19/12) he drops in front of him first, says his line: not a fight yet
	assert(Forest.of(player)=="ambush" and s.phase=="Selection" and player:GetAttribute("NinjaIntro")=="ambush","no entrance: the fight at once")
	clock+=Forest.AMBUSH_TIME+Forest.AMBUSH_HOLD+.01;runTimers()
	assert(Forest.of(player)=="fight" and s.phase=="Duel" and player:GetAttribute("NinjaIntro")=="fight","no fight near him")
	-- both at the stick (the player's an AI here), to the K.O.
	local pilot=AI.new(s.combat,s.human,7,"normal"):withStrategy()
	s.autopilot=true
	local t=0
	local function step(seconds)
		for _=1,math.max(1,math.ceil(seconds/.02)) do
			clock+=.02;t+=.02
			if s.phase=="Duel" and not s.finishing and not (s.introUntil and s.combat.now<s.introUntil) then pilot:update(s.combat.now) end
			m:update(.02,clock);runTimers()
		end
	end
	local started=clock
	while s.phase=="Duel" and clock-started<90 do step(.2) end
	local length=clock-started
	assert(s.phase=="Result","no result after "..length.." s")
	assert(s.forestWon==true,"the novice beat him")
	assert(length<34,("« très court »: %.1f s"):format(length))
	assert(last(player).progress and last(player).progress.forest and last(player).progress.forest.won,"the result does not say it")
	-- (26/11, the CM's Banter) his last word, beaten
	local say=last(player).progress.forest.say
	local Banter=H.load("Shared/Banter")
	assert(say and say.who==Banter.Bandit.name and table.find(Banter.Bandit.defeated,say.line),"the bandit's last word: "..tostring(say and say.line))
	local beaten=Matches.lastWord("forest",nil,false)
	assert(beaten and beaten.line==Banter.Bandit.won,"his word when he wins")
	local dare=Matches.lastWord("challenge","Legion",true)
	assert(dare and dare.line==Banter.Inspirations.Legion.lose and dare.who~="","the inspiration's excuse")
	assert(Matches.lastWord("challenge","Nobody",true)==nil,"a kit without words")
	-- (21/12, François: « quand je gagne contre le bandit au début, le kit
	-- apparaît ») the win's seconds are still bare-handed on his screen: no
	-- technique, no awakening, no ultimate of the lent kit
	assert(not s.forest,"the forest's rules outlive its fight")
	local seen=last(player)
	assert(seen.phase=="Result" and seen.bare==true and #seen.human.techniques==0 and not seen.human.ultimateReady and not seen.human.awakenReady,"the lent kit shows at the win")
	print(("     the bandit down in %.1f s"):format(length))
	-- the result a beat, then the path from the clearing
	Forest.tick(100)
	Forest.tick(100+Forest.RESULT+.1)
	assert(s.phase=="Selection" and Forest.of(player)=="path" and player:GetAttribute("NinjaIntro")=="path","not back on the path")
	assert(not s.bare and not s.techniquesDisabled,"bare-handed rules kept on the path")
	-- the gate's foot: his ninja
	root.Position=HubMap.Origin+HubMap.Forest.gate+V.new(0,3,2)
	Forest.tick(110)
	assert(Forest.of(player)=="create" and player:GetAttribute("NinjaIntro")=="create","no creation at the gate")
	-- done: Konoha, for good
	assert(Forest.created(player),"not created")
	assert(Forest.state[player]==nil and player:GetAttribute("NinjaIntro")==nil,"still in the forest")
	assert(not Forest.created(player),"created twice")
end)

test("a lost fight (the coach's floor makes it rare): the bandit waits again on the path",function()
	local m=Matches.new(remote)
	local player=fakePlayer(43)
	m:selection(player)
	Forest.matches=m
	local body,root=walker(HubMap.Origin+HubMap.Forest.bandit+V.new(0,3,2))
	Hub.bodies[player]=body
	Forest.state[player]={stage="forest",at=0}
	Forest.tick(1)
	clock+=Forest.AMBUSH_TIME+Forest.AMBUSH_HOLD+.01;runTimers()
	local s=m.sessions[player]
	assert(s.phase=="Duel","no fight")
	s.phase="Result";s.forestWon=false
	Forest.tick(5);Forest.tick(5+Forest.RESULT+.1)
	assert(Forest.of(player)=="forest","lost, yet on to the gate")
	-- (18/12, JOUEUR-002) a breath before he stops him again
	m:selection(player)
	local back=5+Forest.RESULT+.1
	Forest.tick(back+Forest.AGAIN-1)
	assert(s.phase=="Selection","the bandit is on him again at once")
	Forest.tick(back+Forest.AGAIN+.5)
	assert(Forest.of(player)=="ambush","the bandit never drops on him again")
	clock+=Forest.AMBUSH_TIME+Forest.AMBUSH_HOLD+.01;runTimers()
	assert(s.phase=="Duel","the bandit never stops him again")
end)

-- (18/12, DEC-056, JOUEUR-002: « en reculant de 8 studs le duel démarre encore
-- après 7,5 s ») no fight from nowhere: walking away, standing still, nothing;
-- near him or past him (on the gate's side), he stops him where he is
test("the bandit stops only the walker who comes to him or tries to pass him; walking away or standing still, nothing",function()
	local F=HubMap.Forest
	local bandit,gate=HubMap.Origin+F.bandit,HubMap.Origin+F.gate
	local spawn=HubMap.Origin+HubMap.Spawns.forest.at
	assert(not Forest.meets(spawn,bandit,gate),"from where he appears")
	assert(Forest.meets(bandit+V.new(0,0,Forest.TRIGGER-2),bandit,gate),"near him")
	local side=bandit+V.new(Forest.TRIGGER+10,0,0)
	assert(not Forest.meets(side,bandit,gate),"beside him, far, not past")
	assert(Forest.meets(side+(gate-bandit).Unit*(Forest.PASS+3),bandit,gate),"round him toward the gate")
	for _,case in {{away=true},{away=false}} do
		local m=Matches.new(remote)
		local player=fakePlayer(if case.away then 46 else 47)
		m:selection(player)
		Forest.matches=m
		local body,root=walker(spawn+V.new(0,3,0))
		Hub.bodies[player]=body
		Forest.state[player]={stage="forest",at=100}
		local s=m.sessions[player]
		Forest.tick(101)
		if case.away then root.Position+=(spawn-gate)*V.new(1,0,1).Unit*8 end
		for t=102,260,5 do Forest.tick(t) end
		assert(s.phase=="Selection","a fight from nowhere ("..(if case.away then "walking away" else "standing still")..")")
		-- he walks up to him: the fight, where they are
		root.Position=bandit+V.new(0,3,Forest.TRIGGER-4)
		Forest.tick(261)
		clock+=Forest.AMBUSH_TIME+Forest.AMBUSH_HOLD+.01;runTimers()
		assert(s.phase=="Duel","no fight near him")
		local carried=(V.new(s.human.root.Position.X,0,s.human.root.Position.Z)-V.new(root.Position.X,0,root.Position.Z)).Magnitude
		assert(carried<8,"carried "..carried.." studs to the duel's place")
		Forest.state[player]=nil;Hub.bodies[player]=nil
		pcall(function() m:selection(player) end)
	end
end)

-- (26/12, the OUTILLEUR's check of the week, N1 and N3)
test("he is stopped while the bandit drops, two seconds, never for good; who ran past him finds him in front, not behind",function()
	local Move=H.load("Client/HubMove")
	local m={}
	assert(not Move.stopped(m,"forest",10) and not Move.stopped(m,nil,10),"held for nothing")
	assert(Move.stopped(m,"ambush",10) and Move.stopped(m,"ambush",10+Forest.AMBUSH_TIME+Forest.AMBUSH_HOLD),"he runs on while the bandit falls")
	assert(not Move.stopped(m,"ambush",10+Move.STOP+.1),"held for good if the server says nothing more")
	assert(not Move.stopped(m,"fight",11) and Move.stopped(m,"ambush",50),"the second time")
	local src=require("@lune/fs").readFile("src/Client/HubMove.luau")
	local _,_,step=string.find(src,"\nfunction Move:step(.-)\nend\n")
	assert(string.find(step,"local falling=stopped or robbed",1,true) and string.find(step,"if falling then hum.WalkSpeed=0;hum.JumpPower=0 end",1,true),"the walk does not ask")
	local F,O=HubMap.Forest,HubMap.Origin
	local bandit,gate=O+F.bandit,O+F.gate
	assert(not Forest.past(bandit+V.new(0,0,15),bandit,gate) and Forest.past(bandit-V.new(0,0,15),bandit,gate),"past his line")
	-- running to the gate, 15 studs past him: the bandit lands between him and the gate
	local player=fakePlayer(61)
	local ms=Matches.new(remote);ms:selection(player);Forest.matches=ms
	local body,root=walker(bandit+V.new(3,3,-15));Hub.bodies[player]=body
	Forest.state[player]={stage="forest",at=0}
	Forest.tick(1)
	assert(Forest.of(player)=="ambush","not stopped")
	local landed=Forest.landing[player]
	assert(landed and landed.Z<root.Position.Z-8,"he landed behind his back: "..tostring(landed))
	clock+=Forest.AMBUSH_TIME+Forest.AMBUSH_HOLD+.01;runTimers()
	local s=ms.sessions[player]
	assert(s.phase=="Duel","no fight")
	local me,him=s.human.root.Position,s.bot.root.Position
	assert((V.new(me.X,0,me.Z)-V.new(root.Position.X,0,root.Position.Z)).Magnitude<1,"carried")
	assert((V.new(him.X,0,him.Z)-V.new(landed.X,0,landed.Z)).Magnitude<1,"the bandit is not where he landed")
	-- after it, back where he stood, his way to the gate
	assert((s.returnTo.at+O-V.new(me.X,O.Y,me.Z)).Magnitude<.5 and s.returnTo.face:Dot(V.new(gate.X-me.X,0,gate.Z-me.Z).Unit)>.99,"back somewhere else")
	Forest.state[player]=nil;Hub.bodies[player]=nil
	pcall(function() ms:selection(player) end)
end)
test("the gate: at its foot, or anywhere past its line, his ninja is made; nobody is in Konoha with the forest's words",function()
	local F,O=HubMap.Forest,HubMap.Origin
	local bandit,gate=O+F.bandit,O+F.gate
	local function at(x,z) return Forest.arrived(O+V.new(x,3,z),bandit,gate,F.gateRadius) end
	assert(at(0,F.gate.Z) and at(20,F.gate.Z+15),"at its foot")
	assert(not at(0,F.gate.Z+F.gateRadius+3) and not at(60,F.gate.Z+10) and not at(0,F.bandit.Z),"before it")
	assert(at(60,F.gate.Z-4) and at(-150,F.gate.Z-10) and at(35,F.gate.Z-60),"he ran by it, 60 studs to the side, and nothing opened")
	local player=fakePlayer(62)
	local ms=Matches.new(remote);ms:selection(player);Forest.matches=ms
	local body,root=walker(O+V.new(45,3,F.gate.Z+20));Hub.bodies[player]=body
	Forest.state[player]={stage="path",at=0}
	Forest.tick(1);assert(Forest.of(player)=="path","too soon")
	root.Position=O+V.new(40,3,F.gate.Z-22) -- (a quarter of a second at the run)
	Forest.tick(1.25)
	assert(Forest.of(player)=="create" and player:GetAttribute("NinjaIntro")=="create","in Konoha without his ninja")
	Forest.state[player]=nil;Hub.bodies[player]=nil
	pcall(function() ms:selection(player) end)
end)

-- (19/12, François: « on n'a pas d'animation, d'introduction ») the bandit's
-- entrance: up a tree by the path, he drops in front of the walker
test("the bandit's entrance: up a tree by the path, he drops on the path in front of the walker, then the fight",function()
	local S=HubMap.Scale or 1
	local spot=HubMap.Origin+HubMap.Forest.bandit
	-- the tree: the perch nearest his spot, not on it, not far
	local tops={spot+V.new(2,20,0),spot+V.new(14*S,22,3),spot+V.new(60*S,20,0),spot+V.new(-20*S,21,0)}
	local perch=Forest.perchFrom(tops,spot)
	assert(perch==tops[2],"not the nearest tree off the path")
	assert(Forest.perchFrom({spot+V.new(1,20,0)},spot)==nil,"a tree on the path itself")
	-- the forest built: a tree for him
	-- the forest's trees (Server/Hub: their perch at the crown's top, scaled with the village)
	local treeTops={}
	for _,t in Hub.forestTrees() do table.insert(treeTops,HubMap.Origin+V.new(t[1]*S,t[3]*Hub.PERCH_TOP*S,t[2]*S)) end
	local tree=Forest.perchFrom(treeTops,spot)
	assert(tree,"no tree by the bandit's spot")
	print(("     he waits %.0f studs up a tree %.0f studs from the path"):format(tree.Y-spot.Y,(V.new(tree.X,0,tree.Z)-V.new(spot.X,0,spot.Z)).Magnitude))
	-- where he lands: in front of the walker, toward his spot, on the ground
	local walker=spot+V.new(0,3,Forest.TRIGGER-4)
	local landing=Forest.landingFor(walker,spot,perch,HubMap.Origin.Y+3)
	local d=V.new(landing.X-walker.X,0,landing.Z-walker.Z)
	assert(math.abs(d.Magnitude-math.min(Forest.AMBUSH_IN*S,(Forest.TRIGGER-4)))<.01,"not in front of him")
	assert(d.Unit:Dot(V.new(spot.X-walker.X,0,spot.Z-walker.Z).Unit)>.99,"not toward the path")
	assert(math.abs(landing.Y-(HubMap.Origin.Y+3))<1e-6,"not on the ground")
	-- the arc: from the tree to the path, over both
	local from=perch+V.new(0,3,0)
	assert((Forest.arc(from,landing,0,1)-from).Magnitude<1e-6 and (Forest.arc(from,landing,1,1)-landing).Magnitude<1e-6,"the arc's ends")
	assert(Forest.arc(from,landing,.5,1).Y>math.max(from.Y,landing.Y),"the arc is not a leap")
	-- what each screen plays: the leap over the drop, the hard landing, the taunt
	local Rogue=H.load("Client/KonohaRogueFX")
	local lens={["Parkour.Leap"]=.5,["Parkour.LandHard"]=.4}
	local function len(n) return lens[n] or 0 end
	local clip,t=Rogue.clipAt("ambush",10,10.3,.75,len)
	assert(clip=="Parkour.Leap" and math.abs(t-.2)<1e-6,"in the air: "..tostring(clip))
	clip=Rogue.clipAt("ambush",10,10.9,.75,len)
	assert(clip=="Parkour.LandHard","landing: "..tostring(clip))
	clip=Rogue.clipAt("ambush",10,11.5,.75,len)
	assert(clip=="Rogue.Taunt","after: "..tostring(clip))
	assert(Rogue.clipAt("idle",1,2)=="Rogue.Idle","waiting up his tree")
end)

test("the bandit in his own body (22/12): a mesh a bone, all published as modelled or none, nothing of another fighter left",function()
	local Bandit=H.load("Client/BanditBody")
	local Look=H.load("Shared/BanditLook")
	local BONES={"UpperTorso","LowerTorso","Head","LeftUpperArm","LeftLowerArm","LeftHand","LeftUpperLeg","LeftLowerLeg","LeftFoot",
		"RightUpperArm","RightLowerArm","RightHand","RightUpperLeg","RightLowerLeg","RightFoot"}
	local n,tris,on=0,0,{}
	local ids={Bandit={}}
	for _,p in Look.Pieces.Bandit do
		n+=1;tris+=tonumber(string.match(p[9],"^(%d+)/"))
		on[Look.On[p[1]]]=true
		ids.Bandit[p[1]]={"rbxassetid://1",p[9]}
		assert(math.max(p[6],p[7],p[8])<4.2,p[1].." is "..math.max(p[6],p[7],p[8]).." studs")
	end
	for _,b in BONES do assert(on[b],"nothing on his "..b) end
	assert(n==16 and tris<26000,n.." pieces, "..tris.." triangles")
	assert(#Bandit.specs(Look,ids)==16,"all published")
	assert(Bandit.specs(Look,{})==nil and Bandit.specs(Look,nil)==nil,"nothing published: the old look")
	ids.Bandit.Head[2]="1/other"
	assert(Bandit.specs(Look,ids)==nil,"a head of another shape")
	-- worn on a body: every bone covered, what was under it hidden
	ids.Bandit.Head[2]=Look.Pieces.Bandit[2][9]
	Bandit.list=Bandit.specs(Look,ids)
	local lib=require("@lune/roblox")
	H.envBase.Instance=lib.Instance;H.envBase.CFrame=lib.CFrame
	local New=lib.Instance.new
	Bandit.build=function(spec) local p=New("Part");p.Name=spec.name;return p end
	local spawn=H.envBase.task.spawn
	H.envBase.task.spawn=function(fn,...) fn(...) end
	local holder=New("Folder")
	local body=New("Model");body.Parent=holder
	for _,b in BONES do local q=New("Part");q.Name=b;q.Parent=body end
	local hair=New("Part");hair.Name="Hair";hair.Parent=body
	local worn=Bandit.wear(body)
	Bandit.list=nil;H.envBase.task.spawn=spawn
	assert(worn==16 and body.Head.Transparency==1 and hair.Transparency==1,"worn: "..tostring(worn))
	assert(body.BanditHead.Transparency==0 and body.BanditFace.Transparency==0,"his own head is hidden too")
end)

test("the profile: a new player needs the way in, once; a player from before (a kit chosen) never",function()
	local data={kits={selected=nil},style={equipped={}}}
	local P=Progression
	local player=fakePlayer(44)
	P.handles=P.handles or {}
	P.handles[player]={data=data}
	assert(P.needsIntro(player),"a new player")
	data.kits.selected="Lion"
	assert(not P.needsIntro(player),"a player who already chose a kit")
	data.kits.selected=nil;data.intro=true
	assert(not P.needsIntro(player),"the way in done")
	P.handles[player]=nil
	assert(not P.needsIntro(player),"no profile: no forest")
end)

-- (19/12, François, 21 h 07: « non justement il doit pas les avoir, pourquoi
-- il les aurait ») a new player's first steps: the base pieces, Lee's weights
-- neither given nor worn
test("the forest's first steps: the base pieces worn, Lee's weights not his",function()
	local S=H.load("Server/ProfileSchema")
	local Shop=H.load("Shared/Shop")
	local profile=S.new("dev_weights")
	local seq=0
	local P=Progression
	local player=fakePlayer(46)
	P.handles=P.handles or {}
	P.handles[player]={data=profile}
	local run=P.run
	P.run=function(_,kind,args)
		seq+=1
		local ok,np,result=pcall(S.apply,profile,seq,kind,args)
		if not ok then return false,np end
		profile=np;P.handles[player].data=np
		return true,result
	end
	local ok,err=pcall(Forest.dress,player)
	P.run=run
	assert(ok,err)
	local e=profile.style.equipped
	assert(e.top==Shop.BASE.top and e.bottom==Shop.BASE.bottom and e.feet==Shop.BASE.feet,"not the base pieces: "..tostring(e.top).." / "..tostring(e.bottom).." / "..tostring(e.feet))
	assert(not profile.style.owned.BottomLeggings,"Lee's weights given to a new player")
	assert(S.Commands.giveStarter==nil,"a command still gives pieces away")
	P.handles[player]=nil
end)

-- (26/11, DESIGN passe 2) the gate's card (Client/CreatorPanel) sends "Create"
test("the gate's creation: the starter pieces worn, one hair and one colour given, his way in, once",function()
	local S=H.load("Server/ProfileSchema")
	local p=S.new("dev_gate")
	local picks={top="TopTunicGreen",bottom="BottomShorts",feet="FeetBlack",headband="HeadbandBlue",hair="HairBowl",hairColor="HairSun"}
	local np,result=S.apply(p,1,"create",Progression.createPicks(picks));p=np
	local e=p.style.equipped
	assert(e.top=="TopTunicGreen" and e.bottom=="BottomShorts" and e.feet=="FeetBlack" and e.headband=="HeadbandBlue","the pieces")
	assert(e.hair=="HairBowl" and p.style.owned.HairBowl and e.hairColor=="HairSun" and p.style.owned.HairSun,"the hair given")
	assert(p.intro==true and result.intro==true,"his way in")
	assert(not pcall(S.apply,p,2,"create",{}),"created twice")
	-- his own Roblox hair: nothing in the hair slot
	local q=S.new("dev_gate2")
	q.style.equipped.hair="HairBowl";q.style.owned.HairBowl=true
	q=S.apply(q,1,"create",Progression.createPicks({hair="",hairColor="HairNatural"}))
	assert(q.style.equipped.hair==nil and q.style.equipped.hairColor=="HairNatural","his own hair")
	-- a forged card: only what the gate gives is kept; the rest stays as it is
	local forged=Progression.createPicks({top="TopTrackJacketOrange",bottom="HairBowl",feet=string.rep("x",60),hair="TopTunicNavy",hairColor=7,headband="HeadbandNone"})
	assert(forged.top==nil and forged.bottom==nil and forged.feet==nil and forged.hair==nil and forged.hairColor==nil,"a forged pick kept")
	assert(forged.headband=="HeadbandNone","a real pick dropped")
	assert(not pcall(S.apply,S.new("dev_gate3"),1,"create",{top="TopTrackJacketOrange"}),"a market top given at the gate")
	-- only at the gate's foot, then Konoha
	local player=fakePlayer(45)
	local sent=nil
	local create=Progression.create
	Progression.create=function(_,args) sent=args;return true end
	Forest.state[player]={stage="path",at=0}
	assert(not Forest.create(player,picks) and sent==nil,"made before the gate")
	Forest.state[player]={stage="create",at=0}
	local ok=Forest.create(player,picks)
	Progression.create=create
	assert(ok and sent==picks,"the card not taken")
	assert(Forest.state[player]==nil and player:GetAttribute("NinjaIntro")==nil,"still at the gate")
	assert(not Forest.create(player,picks),"created twice")
end)

-- (23/12, seen at 844 x 390) a phone's fight: words, a finger's size, under the
-- plates, on the screen, none over another, whatever is ready
test("a phone's fight: every button on the screen, apart, large enough, under the plates",function()
	local T=H.load("Client/TouchControls")
	for _,size in {{749,388},{667,375},{844,390},{932,430},{800,360},{1024,768},{1366,1024}} do
		local v={X=size[1],Y=size[2]}
		local k=T.fit(v)
		local where=string.format("%dx%d (scale %.2f)",v.X,v.Y,k)
		local list={}
		for name,p in T.PLACE do if type(p)=="table" then list[name]={x=v.X-p[1]*k,y=v.Y-p[2]*k,r=p[3]*k/2} end end
		for i=1,5 do local at=T.jutsuAt(i);list["jutsu "..i]={x=v.X-at[1]*k,y=v.Y-at[2]*k,r=T.PLACE.JUTSU*k/2} end
		for i=1,6 do local at=T.extraAt(i);list["extra "..i]={x=12+at[1]*k,y=100+at[2]*k,r=T.PLACE.EXTRA*k/2} end
		for a,p in list do
			assert(p.x-p.r>=0 and p.x+p.r<=v.X and p.y+p.r<=v.Y,a.." off the screen at "..where)
			assert(p.y-p.r>=92,a.." over the plates at "..where)
			assert(p.r*2>=(if string.find(a,"extra",1,true) then 37 else 42),string.format("%s is %.0f px wide at %s",a,p.r*2,where))
			for b,q in list do
				if a<b then assert(math.sqrt((p.x-q.x)^2+(p.y-q.y)^2)>=p.r+q.r-1,a.." over "..b.." at "..where) end
			end
			-- the left half is the stick's
			if not string.find(a,"extra",1,true) then assert(p.x-p.r>v.X*.45,a.." in the stick's half at "..where) end
		end
	end
end)
print(string.format("NinjaDuel the way in (DEC-054): %d PASS",passed))
