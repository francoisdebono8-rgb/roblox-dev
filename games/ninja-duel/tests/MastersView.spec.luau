-- The roster and the result screen on the masters' path (beta loop 13/11,
-- DEC-037; Shared/MastersView). Headless: what each kit says and what the
-- stage button does, for a new player, a player with kits, a master ready.
local H=require("./Harness")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local V=H.load("Shared/MastersView")
local Masters=H.load("Shared/Masters")
local BetaRoster=H.load("Shared/BetaRoster")

test("off: every kit plays as before (no tag, no lock, the usual button)",function()
	for _,id in BetaRoster do
		local t=V.tablet(nil,id)
		assert(t.status=="open" and not t.locked and t.tag=="",id)
		local a=V.action(nil,id)
		assert(a.kind=="play" and a.label==nil and a.note==nil,id)
	end
end)

test("loading: nothing starts until the kits are known",function()
	local a=V.action({state="loading",owned={},mastery={},masters={}},"Leaf")
	assert(a.kind=="wait" and a.label)
end)

test("a new player: the three starters are taken, the five others are tried",function()
	local kits={state="ready",owned={},mastery={},masters={},needStarter=true}
	local starters,others=0,0
	for _,id in BetaRoster do
		local a=V.action(kits,id)
		local t=V.tablet(kits,id)
		if Masters.isStarter(id) then
			starters+=1
			assert(a.kind=="choose" and a.label=="TAKE THIS KIT" and t.tag=="START" and not t.locked,id)
		else
			others+=1
			assert(a.kind=="try" and t.locked and t.tag=="LOCKED",id)
			-- (DEC-043) the starters by the CM's titles
			assert(string.find(a.note,"THE LOUDMOUTH",1,true) and string.find(a.note,"THE AVENGER",1,true) and string.find(a.note,"THE HARD WORKER",1,true),"the note does not name the starters: "..a.note)
		end
	end
	assert(starters==3 and others==5,starters.." "..others)
end)

test("with Lee learned: his kit plays and says where it leads; Neji waits for mastery, then teaches",function()
	local kits={state="ready",owned={Leaf=true},mastery={Leaf=120},starter="Leaf",selected="Leaf",masters={}}
	for id in Masters.Map do kits.masters[id]={ready=false,best=0} end
	kits.masters.GentleFist={ready=false,best=120}
	local lee=V.action(kits,"Leaf")
	assert(lee.kind=="play" and string.find(lee.note,"LEVEL 2",1,true) and string.find(lee.note,"THE FATED GENIUS",1,true) and string.find(lee.note,"THE UNTOUCHABLE",1,true),lee.note)
	local t=V.tablet(kits,"Leaf")
	assert(not t.locked and math.abs(t.progress-120/Masters.Need)<1e-6,"Lee's mastery bar")
	local neji=V.action(kits,"GentleFist")
	assert(neji.kind=="try" and string.find(neji.note,"YOU: LEVEL "..Masters.level(120),1,true) and string.find(neji.note,"LEVEL "..Masters.levelFor(Masters.Need),1,true),neji.note)
	assert(neji.product==nil,"nothing is sold while Roblox sells nothing")
	-- A kit Roblox sells: the roster offers to buy it (the button sends BuyKit).
	kits.masters.Sand={ready=false,best=120,product=9002}
	assert(V.action(kits,"Sand").product==9002,"the kit on sale has no product")
	-- Mastery reached: Neji's duel, fought with Lee.
	kits.mastery.Leaf=Masters.Need
	kits.masters.GentleFist={ready=true,via="Leaf"}
	local ready=V.action(kits,"GentleFist")
	assert(ready.kind=="master" and ready.label=="DUEL HIM" and ready.via=="Leaf","Neji's duel: "..tostring(ready.kind))
	assert(V.tablet(kits,"GentleFist").tag=="READY")
end)

test("the result screen: mastery earned, the masters who now teach, a kit learned",function()
	local line=V.result({gained=true,amount=110,mastery=230,need=300,fighter="Leaf"})
	assert(line and string.find(line,"+110 XP",1,true) and string.find(line,"LEVEL 3",1,true),tostring(line))
	assert(not string.find(line,"WANT TO MEET"),line)
	line=V.result({gained=true,amount=110,mastery=340,need=300,fighter="Leaf"},{owned={Leaf=true,Sand=true}})
	assert(string.find(line,"THE FATED GENIUS",1,true) and not string.find(line,"THE UNTOUCHABLE",1,true),"a master already learned is still announced: "..line)
	line=V.result({gained=true,amount=80,mastery=300,need=300,fighter="Leaf",learned="GentleFist"})
	assert(string.find(line,"THE FATED GENIUS'S KIT IS YOURS",1,true),line)
	assert(V.result(nil)==nil and V.result({gained=false})==nil,"practice says nothing")
end)

test("(DEC-038) the master's card in Konoha: take his kit, the first duel, spar, his duel, try, buy, the tree",function()
	local new={state="ready",owned={},mastery={},masters={},needStarter=true}
	local c=V.card(new,"Leaf")
	assert(c.primary.label=="HE'S MY INSPIRATION" and c.primary.send[1]=="ChooseStarter" and c.primary.send[2].player=="Leaf","a starter's card")
	assert(c.second and c.second.send[1]=="Tutorial","a starter can be tried before he is taken")
	assert(V.card(new,"Sand").primary.send[1]=="Tutorial","a master not open yet only lets him try")
	local mine={state="ready",owned={Leaf=true},mastery={Leaf=0},starter="Leaf",selected="Leaf",masters={},trees={Leaf={points=0,free=0}}}
	c=V.card(mine,"Leaf")
	assert(c.primary.label=="YOUR FIRST DUEL" and c.primary.send[1]=="First","the first duel after taking the kit")
	assert(c.second and c.second.tree=="Leaf","his tree from his card")
	mine.mastery.Leaf=120;mine.trees.Leaf={points=12,free=2}
	c=V.card(mine,"Leaf")
	assert(c.primary.send[1]=="Start" and c.primary.send[2].bot=="Leaf" and string.find(c.second.label,"2"),"spar with him, the tree's points")
	mine.masters.GentleFist={ready=true,via="Leaf"}
	c=V.card(mine,"GentleFist")
	assert(c.primary.label=="DUEL HIM" and c.primary.send[2].player=="Leaf" and c.primary.send[2].master=="GentleFist","the master's duel from his card")
	mine.masters.Sand={ready=false,best=120,product=9002}
	c=V.card(mine,"Sand")
	assert(c.second and c.second.send[1]=="BuyKit","buy his kit from his card")
	mine.owned.Lion=true
	assert(V.card(mine,"Lion").third==nil and V.card(mine,"Lion").second.send[1]=="SelectKit","make an owned kit the one he fights with")
	assert(V.card(nil,"Leaf").primary.send[1]=="Start","the path off: every master spars")
end)

-- (26/11, passe 3; 24/12, DEC-070) the goal is always a fight that brings something
test("Konoha's goal: the host who waits, a master, the week's tournament, the next one on his ladder",function()
	local base={state="ready",owned={Leaf=true},mastery={Leaf=40},masters={},starter="Leaf",selected="Leaf",ranked={rating=1000,games=0}}
	local function with(kind,more) local k=table.clone(base);k.story={next={kind=kind}};for key,v in more or {} do k[key]=v end;return V.goal(k),k end
	local ladder={next="ken",why="climb",rows={{id="ken",name="ONIGIRI KEN",rating=1022},{me=true,name="ME",rating=1000},{id="nao",name="LUCKY NAO",rating=983}}}
	-- (the CM's words: Banter.Goal)
	assert(with("final",{ladder=ladder}).head=="FIGHT THE ŌTSUTSUKI" and string.find(with("final").items[1],"HE WAITS IN",1,true),"the host first")
	local master=with("cup",{ladder=ladder,masters={Lion={ready=true}}})
	assert(string.find(master.head,"WANTS TO MEET YOU",1,true),"a master waits: "..master.head)
	assert(string.find(with("final",{masters={Lion={ready=true}}}).head,"ŌTSUTSUKI",1,true),"the host before a master")
	-- a newcomer: someone of his level; a few ranked duels later, the tournament
	local next_=with("cup",{ladder=ladder})
	assert(next_.head=="BEAT ONIGIRI KEN" and next_.items[1]=="22 POINTS ABOVE YOU","the next one: "..next_.head.." / "..tostring(next_.items[1]))
	local cup=with("cup",{ladder=ladder,ranked={rating=1000,games=V.CUP_AFTER}})
	assert(cup.head=="WIN THIS WEEK'S TOURNAMENT","the week: "..cup.head)
	assert(with("cup").head=="WIN THIS WEEK'S TOURNAMENT","no ladder: the week")
	-- won, its host beaten: the ladder again
	assert(with("free",{ladder=ladder,ranked={rating=1000,games=40}}).head=="BEAT ONIGIRI KEN","nothing after the week")
	assert(with("free").head=="DUELS AND THE TOURNAMENT","no ladder at all: the proctor")
	local below=table.clone(ladder);below.next="nao"
	assert(string.find(with("free",{ladder=below}).items[1],"BEHIND YOU",1,true),"at the top, the one under him")
	local again=table.clone(ladder);again.why="revenge"
	assert(string.find(with("free",{ladder=again}).items[1],"TAKE IT BACK",1,true),"the revenge")
	-- his first duel first, whatever the week
	local new=table.clone(base);new.mastery={Leaf=0};new.story={next={kind="cup"}};new.ladder=ladder
	assert(V.goal(new).head=="YOUR FIRST DUEL","the first duel first")
	-- the proctor's card: this week's tournament, else his board
	local _,k=with("cup")
	local card=V.proctor(k)
	assert(card and card.primary.send[1]=="CupStart" and card.primary.send[2].player=="Leaf" and card.second.board,"the proctor's card")
	local _,done=with("free")
	assert(V.proctor(done)==nil and V.proctor(nil)==nil,"his card once it is won")
end)

-- (14/11, the new player's walk) Konoha's goal: a short head, then where to
-- go; after the first kit it points at his first duel, not the proctor.
test("Konoha's goal: the three masters, then the first duel, then a master or the proctor",function()
	local HubMap=H.load("Shared/HubMap")
	local g=V.goal(nil)
	assert(g.head=="DUELS AND THE TOURNAMENT" and string.find(g.sub,"EXAM HALL"),"the path off: the proctor")
	assert(V.goal({state="loading"}).head=="","loading: no goal yet")
	local new={state="ready",owned={},mastery={},masters={},needStarter=true}
	g=V.goal(new)
	assert(g.head=="CHOOSE YOUR INSPIRATION","a new player's head: "..g.head)
	-- (DEC-041) the three together by the gate, with their funny lines
	assert(#g.items==1 and string.find(g.items[1],"BY THE GATE",1,true),"where they wait: "..tostring(g.items[1]))
	local I=H.load("Shared/Inspirations")
	for _,id in Masters.Starters do
		assert(string.find(g.items[1],H.load("Shared/KitTexts").name(id),1,true),id.." is not named by his title")
		local about=I.of(id)
		assert(about and #about.title>3 and #about.line>40 and #about.with>15,id.." has no line")
		assert(HubMap.Welcome[id] and HubMap.inside(HubMap.Welcome[id].at),id.." does not wait by the gate")
		-- his mood (Client/HubMoods): joints of the rig only, never a broken limb
		local Moods=H.load("Client/HubMoods")
		local known={Root=true,Waist=true,Neck=true,LeftShoulder=true,RightShoulder=true,LeftElbow=true,RightElbow=true,LeftWrist=true,RightWrist=true,LeftHip=true,RightHip=true,LeftKnee=true,RightKnee=true,LeftAnkle=true,RightAnkle=true}
		assert(Moods.Poses[id],id.." has no mood")
		for t=0,20,.37 do
			for joint,cf in Moods.Poses[id](t) do
				assert(known[joint],id.." moves an unknown joint "..joint)
				local x,y,z=cf:ToEulerAnglesXYZ()
				for _,v in {x,y,z,cf.Position.X,cf.Position.Y,cf.Position.Z} do assert(v==v and math.abs(v)<math.rad(170),id.." "..joint.." goes wild at "..t) end
			end
		end
		-- (DEC-041) the ANIMATEUR's authored loop replaces the code pose, on the same joints
		local clip=Moods.authored(id)
		assert(clip,id.." has no authored mood (Mood."..id..")")
		for t=0,20,.41 do
			for joint,cf in clip(t) do
				assert(known[joint],id.." (authored) moves an unknown joint "..joint)
				local x,y,z=cf:ToEulerAnglesXYZ()
				for _,v in {x,y,z,cf.Position.X,cf.Position.Y,cf.Position.Z} do assert(v==v and math.abs(v)<math.rad(170),id.." (authored) "..joint.." goes wild at "..t) end
			end
		end
		assert(HubMap.placeAt(HubMap.Origin+HubMap.Welcome[id].at).id=="Gate" or HubMap.placeAt(HubMap.Origin+HubMap.Welcome[id].at).id=="Street",id.." is not at the gate")
	end
	assert(#g.head<=30,"the head stays short")
	local mine={state="ready",owned={Leaf=true},mastery={Leaf=0},starter="Leaf",selected="Leaf",masters={}}
	assert(V.firstDuel(mine)=="Leaf","the first duel is pending")
	g=V.goal(mine)
	assert(g.head=="YOUR FIRST DUEL" and string.find(g.sub,"THE HARD WORKER",1,true) and string.find(g.sub,HubMap.Masters.Leaf.place,1,true),"after the first kit: "..g.head.." / "..g.sub)
	mine.mastery.Leaf=48
	assert(V.firstDuel(mine)==nil,"the first duel fought")
	assert(V.goal(mine).head=="DUELS AND THE TOURNAMENT","no master ready: the proctor")
	mine.masters.GentleFist={ready=true,via="Leaf"}
	assert(string.find(V.goal(mine).head,"WANTS TO MEET YOU"),"a master ready")
	-- the card agrees with the goal
	mine.mastery.Leaf=0
	assert(V.card(mine,"Leaf").primary.label=="YOUR FIRST DUEL","the card's first duel")
	assert(V.firstDuel({state="ready",owned={},mastery={},starter="Leaf"})==nil,"a starter not owned is no first duel")
end)

test("every master's kit leads somewhere and every kit is led to",function()
	for _,id in BetaRoster do
		assert(Masters.isKit(id),id.." is not on the path")
		if Masters.Map[id] then assert(#Masters.Map[id].from>0,id) end
	end
	local led=0
	for _,id in BetaRoster do if #V.leadsTo(id)>0 then led+=1 end end
	assert(led>=5,"too few kits lead to a master: "..led)
end)

-- (23/12, the playtest F198, F211)
test("the week's tournament is to win: the proctor's card says what it is and enters it; else his board",function()
	local kits={state="ready",starter="Leaf",selected="Leaf",owned={Leaf=true},mastery={Leaf=50},story={next={kind="cup"}}}
	local c=V.proctor(kits)
	assert(c and c.primary.label=="ENTER THE TOURNAMENT" and c.primary.send[1]=="CupStart" and c.primary.send[2].player=="Leaf","it is not entered from his card")
	assert(c.second.board==true,"the other duels are out of reach")
	assert(string.find(c.line,"three duels",1,true) and string.find(c.note,"ŌTSUTSUKI",1,true),"it does not say what it is")
	kits.story.next.kind="final";assert(V.proctor(kits)==nil,"the bracket again once it is won")
	assert(V.proctor(nil)==nil and V.proctor({state="ready"})==nil)
end)

print(string.format("NinjaDuel masters' path on the roster (beta loop): %d PASS",passed))
