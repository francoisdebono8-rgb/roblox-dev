-- (DEV 27/12, the DESIGN's V8) A fighter's tree read on seven scrolls, and his own arts (Shared/Scrolls), without a screen: which
-- improvement is on which, that each short line says what the fight does with it (its numbers are worked out from the fight's
-- own data, or are the long text's), that the three numbers of a technique are the server's with his improvements on
-- (Server/SkillBuilds), then the states, what the red says and does, where the page opens. The page itself: tests/DojoInk.
local H=require("./Harness")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local S=H.load("Shared/Scrolls")
local Trees=H.load("Shared/SkillTrees")
local Fighters=H.load("Shared/Fighters")
local TreeTiers=H.load("Shared/TreeTiers")
local TreeView=H.load("Shared/TreeView")
local Masters=H.load("Shared/Masters")
local Ninja=H.load("Shared/NinjaTree")
local Builds=H.load("Server/SkillBuilds")
local KITS={"Lion","Leaf","Mirage","GentleFist","Legion","Flashstep","Sand","Copycat"}
local TOP=5000 -- (mastery: every level is open)
local function state(o) o=o or {};return {unlocked=o.unlocked or {},active=o.active or {},free=o.free or 0,points=o.free or 0,mastery=o.mastery or 0} end
local function rollOf(w,key) for i,r in w.rolls do if r.key==key then return r,i end end return nil end
local function lineOf(r,id) for i,l in r.lines do if l.id==id then return l,i end end return nil end
local function letters(t) return utf8.len(t) or #t end

test("seven scrolls a fighter: his four techniques in the order of their keys, his awakening, his style, his body",function()
	for _,kit in KITS do
		local w=S.wall(kit,state())
		assert(#w.rolls==7,kit)
		for i,t in Fighters[kit].Techniques do
			local r=w.rolls[i]
			assert(r.key==t.Id and r.kind=="tech" and r.slot==i and r.tech==t.Id,kit.." "..i)
			assert(r.name~="" and letters(r.name)<=20,r.name)
		end
		assert(w.rolls[5].kind=="awaken" and w.rolls[6].kind=="style" and w.rolls[7].kind=="body",kit)
		assert(w.rolls[6].name=="The style" and w.rolls[7].name=="The body")
		for _,r in w.rolls do assert(r.what~="" and letters(r.what)<=S.LETTERS,kit.." "..r.key..": "..r.what) end
	end
	assert(S.wall("Nobody",state())==nil)
end)
test("every node is once on a scroll, or is what makes a technique his; nothing is said of a node that is not there",function()
	for _,kit in KITS do
		local w=S.wall(kit,state())
		local seen,keys={},{}
		for _,r in w.rolls do
			for _,l in r.lines do assert(not seen[l.id],kit.." twice: "..l.id);seen[l.id]=r.key end
			if r.node then assert(not keys[r.node],"two scrolls are learned by "..r.node);keys[r.node]=r.key end
		end
		for _,n in Trees[kit].Nodes do
			assert((seen[n.Id]~=nil)~=(keys[n.Id]~=nil),kit.." "..n.Id.." is on none, or on both")
			if n.Item=="Awakening" then assert(keys[n.Id]=="awaken") elseif n.Item then for _,t in Fighters[kit].Techniques do if t.Id==n.Item then assert(keys[n.Id]==n.Item) end end end
		end
		for id in S.SHORT[kit] do assert(seen[id],kit..": a line for a node that does not exist, "..id) end
		for id in S.OF[kit] or {} do assert(seen[id],kit.." "..id) end
	end
	for kit in S.SHORT do assert(table.find(KITS,kit),kit) end
	-- what each holds, told to the DESIGN: four at most under a technique, eleven under the longest style
	local most,style=0,0
	for _,kit in KITS do for i,r in S.wall(kit,state()).rolls do if i<=5 or r.kind=="body" then most=math.max(most,#r.lines) else style=math.max(style,#r.lines) end end end
	assert(most==4 and style==11,most.." "..style)
end)
test("an improvement goes with the technique it changes; his stats are his body",function()
	local function at(kit,id) for _,r in S.wall(kit,state()).rolls do if lineOf(r,id) then return r.key end end return nil end
	assert(at("Legion","RasenganThrow")=="CloneRasengan");assert(at("Legion","CloneCraft")=="ShadowClone","what a clone costs is the Shadow Clone's")
	assert(at("Leaf","LotusStrength")=="PrimaryLotus");assert(at("Leaf","WeightsTempo")=="RemoveWeights")
	assert(at("Mirage","FireGeometry")=="FireBloom");assert(at("Mirage","ReadCancel")=="Read")
	assert(at("Flashstep","SealInk")=="MarkedBlade");assert(at("Lion","CurseBlood")=="awaken")
	assert(at("Sand","Gourd")=="style");assert(at("Copycat","Tanto")=="style");assert(at("Copycat","Stamina")=="body")
	for _,kit in KITS do for _,l in rollOf(S.wall(kit,state()),"body").lines do assert(TreeView.node(kit,l.id).Kind=="stat",l.id) end end
	-- (the weights have no « Learn the … »: they are his with « The Weights »)
	local r=rollOf(S.wall("Leaf",state({unlocked={"Weights"},active={"Weights"}})),"RemoveWeights")
	assert(r.node=="Weights" and r.status=="active")
end)

local WORD={One=1,Two=2,Three=3,Four=4,Five=5,Six=6,one=1,two=2,three=3,four=4,five=5,six=6}
local function numbers(text)
	local out={}
	-- (« the 64 Palms » is a name)
	for w in string.gmatch((string.gsub(string.gsub(text,"64 Palms",""),"×"," ")),"[%w%.]+") do
		w=string.gsub(w,"%.$","")
		local n=tonumber(w) or WORD[w]
		if n then table.insert(out,n) end
	end
	return out
end
-- (what the fight has when the table says nothing: Server/SkillBuilds.OPTIONAL)
local DEFAULT={["def.Seals.PlantedLife"]=12,["tech.Rotation.Reach"]=7,["tech.SixtyFourPalms.Seal"]=3.5}
-- what the data does not hold as a number: how many a plain throw sends, the wire's own second (Server/Techniques.wireBind), an
-- angle kept as its cosine
local SAID={ShurikenFan=true,KunaiFan=true,WirePin=true,NarrowBlindSpot=true}
-- « 3 s instead of 3.6 » : what it is with the node, what it was without.
local function pair(text)
	local cut=string.find(text,"instead of",1,true)
	if not cut then return nil end
	local a,b=numbers(string.sub(text,1,cut-1)),numbers(string.sub(text,cut))
	return a[#a],b[1]
end
test("what a node says it changes is what the fight does with it, in its long text and in its short line",function()
	local worked=0
	for _,kit in KITS do
		for _,node in Trees[kit].Nodes do
			local short=S.SHORT[kit][node.Id]
			for _,text in {node.Shows,short} do
				local after,before=pair(text)
				if after and not SAID[node.Id] then
					local found=false
					for _,e in node.Effects do
						if type(e[3])=="number" then
							local from=S.number(kit,{},e[1],DEFAULT[e[1]])
							local to=S.number(kit,{[node.Id]=true},e[1],DEFAULT[e[1]])
							-- (as it is written: rounded to the digits it has, a part of a hundred)
							if from and to then
								for _,k in {1,100} do
									local digits=math.max(#(string.match(tostring(after),"%.(%d+)") or ""),0)
									if math.abs(from*k-before)<.0051 and math.abs(to*k-after)<=.5*10^-digits+1e-6 then found=true end
								end
							end
						end
					end
					assert(found,kit.." "..node.Id.." does not do what it says: "..text)
					worked+=1
				end
			end
		end
	end
	assert(worked>=150,"hardly any was worked out: "..worked)
end)
test("each line is short, plain, and gives no number of its own",function()
	for _,kit in KITS do
		for _,r in S.wall(kit,state()).rolls do
			for _,l in r.lines do
				local what=kit.." "..l.id..": "..l.short
				assert(l.short~="" and letters(l.short)<=S.LETTERS,what)
				assert(string.match(l.short,"^[%u%d]") and not string.find(l.short,"%.$"),what)
				assert(not string.find(l.short,"%u%u"),"shouted: "..what)
				-- (the others: the long text's)
				local node=TreeView.node(kit,l.id)
				local long={};for _,n in numbers(node.Shows) do long[n]=true end
				local a,b=pair(l.short)
				for _,n in numbers(l.short) do assert(long[n] or n==a or n==b or n==1,"a number from nowhere: "..what.." | "..node.Shows) end
			end
		end
	end
end)
test("the three numbers of a technique are the server's, with his improvements on",function()
	local changed=0
	for _,kit in KITS do
		local bare=S.wall(kit,state())
		-- (every node the server lets be on together: of two that exclude each other, the first)
		local taken,nodes={},{}
		for _,n in Trees[kit].Nodes do if not n.Exclusive or not taken[n.Exclusive] then if n.Exclusive then taken[n.Exclusive]=true end;table.insert(nodes,n.Id) end end
		local built,why=Builds.build(kit,nodes,{})
		assert(built,kit.." "..tostring(why))
		local full=S.wall(kit,state({unlocked=nodes,active=nodes,mastery=TOP}))
		for i,t in Fighters[kit].Techniques do
			local now=built.def.Techniques[i]
			local n,m=full.rolls[i].numbers,bare.rolls[i].numbers
			assert(#n==3 and n[2][1]=="Chakra" and n[3][1]=="Back in" and n[1][2]~="–",kit.." "..t.Id)
			local cost=if t.Id=="ShadowClone" then built.def.Bodies.clone.Cost else now.Cost
			assert(math.abs(tonumber(n[2][2])-cost)<.006,kit.." "..t.Id.." costs "..cost..", the page says "..n[2][2])
			assert(math.abs(tonumber((string.gsub(n[3][2]," s$","")))-now.Cooldown)<.051,kit.." "..t.Id.." is back in "..now.Cooldown..", the page says "..n[3][2])
			for k=1,3 do if n[k][2]~=m[k][2] then changed+=1 end end
			local field=S.TECH[t.Id].first[2]
			if type(field)=="string" and not string.find(field,".",1,true) and field~="Speed" and now[field] then assert(math.abs(tonumber(string.match(n[1][2],"[%d%.]+"))-now[field])<.006,kit.." "..t.Id.." "..field) end
		end
		assert(#full.rolls[5].numbers==3)
	end
	assert(changed>=30,tostring(changed))
	local R=rollOf(S.wall("Legion",state({unlocked={"RasenganFocus","RasenganEconomy","RasenganTempo"},active={"RasenganFocus","RasenganEconomy"}})),"CloneRasengan")
	assert(R.numbers[1][1]=="Damage" and R.numbers[1][2]=="22" and R.numbers[2][2]=="18" and R.numbers[3][2]=="6 s","one put out changes nothing: "..R.numbers[3][2])
	assert(rollOf(S.wall("Lion",state()),"WireTrap").numbers[1][2]=="1 s");assert(rollOf(S.wall("Leaf",state()),"RemoveWeights").numbers[1][2]=="+25%")
	assert(rollOf(S.wall("Legion",state()),"MassShadowClone").numbers[1][2]=="10");assert(rollOf(S.wall("Legion",state({active={"ThirdClone"}})),"ShadowClone").numbers[1][2]=="3")
	assert(rollOf(S.wall("GentleFist",state({active={"LingeringSeal"}})),"SixtyFourPalms").numbers[1][2]=="4.5 s")
	local a=rollOf(S.wall("Legion",state({active={"RedChakra"}})),"awaken").numbers
	assert(a[1][2]=="+15%" and a[2][2]=="+10%" and a[3][2]=="×2",a[3][2])
	assert(rollOf(S.wall("Copycat",state()),"awaken").numbers[2][2]=="60%")
	assert(S.plain(.4482)=="0.45" and S.plain(6)=="6" and S.plain(20)=="20" and S.plain(1.8)=="1.8" and S.plain(9.5,1)=="9.5" and S.plain(100,0)=="100")
end)
test("a line and a scroll say how far he is with them",function()
	local low=S.wall("Copycat",state({free=4}))
	local style=rollOf(low,"style")
	assert(lineOf(style,"KunaiFan").status=="learn" and lineOf(style,"KunaiFan").right=="4 points")
	assert(lineOf(style,"LongerCopy").status=="short" and lineOf(style,"LongerCopy").right=="5 points")
	assert(lineOf(style,"DoubleCopy").status=="tier" and lineOf(style,"DoubleCopy").right=="Level "..Masters.levelFor(TreeTiers.need(TreeView.node("Copycat","DoubleCopy"))))
	local blade=rollOf(low,"LightningBlade")
	assert(blade.status=="tier" and blade.need=="Level 9" and not S.lit(blade) and not S.his(blade),tostring(blade.need))
	assert(rollOf(low,"TrackingFang").status=="own" and S.his(rollOf(low,"TrackingFang")))
	local high=S.wall("Copycat",state({free=6,mastery=TOP,unlocked={"Tanto","CutCancel","SharperEyes"},active={"Tanto","SharperEyes"}}))
	style=rollOf(high,"style")
	assert(lineOf(style,"DoubleCopy").status=="locked" and lineOf(style,"DoubleCopy").right=="First Longer Copy",lineOf(style,"DoubleCopy").right)
	assert(lineOf(style,"CutCancel").right=="Off" and lineOf(style,"Tanto").right=="On" and style.have==3,tostring(style.have))
	assert(lineOf(style,"CutCancel").other=="Pack Call" and lineOf(style,"FangCancel").other=="Cut Through" and lineOf(style,"Tanto").other==nil)
	assert(rollOf(high,"WaterDragon").status=="learn" and S.lit(rollOf(high,"WaterDragon")) and not S.his(rollOf(high,"WaterDragon")) and rollOf(high,"WaterDragon").cost==6)
	assert(rollOf(high,"LightningBlade").status=="short")
	assert(high.free==6 and high.level==Masters.level(TOP))
	-- one that comes after a node that opens a technique, and after either of two
	local r=rollOf(S.wall("Legion",state({mastery=TOP,free=99})),"CloneRasengan")
	assert(lineOf(r,"RasenganThrow").right=="First Rasengan",lineOf(r,"RasenganThrow").right)
	r=rollOf(S.wall("Mirage",state({mastery=TOP,free=99})),"awaken")
	assert(lineOf(r,"MirageReflex").right=="First Read Cancel",lineOf(r,"MirageReflex").right)
	assert(S.points(1)=="1 point" and S.points(2)=="2 points")
end)
test("the lines: what is his, what he can have, what waits; those he is reading do not move",function()
	local GROUP={active=1,off=1,learn=2,short=2,tier=3,locked=3}
	local seen={}
	for _,kit in KITS do
		for _,level in {0,300,TOP} do
			local ids={};for i,n in Trees[kit].Nodes do if i%3==0 then table.insert(ids,n.Id) end end
			for _,q in S.wall(kit,state({mastery=level,free=5,unlocked=ids,active=ids})).rolls do
				local group,tier,at=0,0,0
				for _,l in q.lines do
					local g=GROUP[l.status];seen[g]=true
					assert(g>=group,kit.." "..l.id);if g>group then group=g;tier=0;at=0 end
					if g>1 then assert(l.tier>=tier,kit.." "..l.id) end
					if g==1 or l.tier==tier then assert(l.at>at,"not as the tree tells them: "..l.id) end
					tier=l.tier;at=l.at
				end
			end
		end
	end
	assert(seen[1] and seen[2] and seen[3])
	-- bought under his eyes, the last one stays the last
	local before=state({mastery=TOP,free=99,unlocked={"RasenganFocus"},active={"RasenganFocus"}})
	local r=rollOf(S.wall("Legion",before),"CloneRasengan")
	local order={};for i,l in r.lines do order[i]=l.id end
	local bought=order[#order]
	local after=state({mastery=TOP,free=9,unlocked={"RasenganFocus",bought},active={"RasenganFocus",bought}})
	local moved=rollOf(S.wall("Legion",after),"CloneRasengan")
	assert(moved.lines[#order].id~=bought,"left alone it goes up with what is his")
	local kept=rollOf(S.wall("Legion",after,{CloneRasengan=order}),"CloneRasengan")
	for i,l in kept.lines do assert(l.id==order[i],l.id) end
	assert(kept.lines[#order].status=="active")
end)
test("the red says what a press does, and what is missing",function()
	assert(S.act({status="learn",cost=8},9).words=="Learn it, 8 points" and S.act({status="learn",cost=8},9).kind=="learn")
	assert(S.act({status="learn",cost=1},1).words=="Learn it, 1 point")
	assert(S.act({status="short",cost=8},5).words=="3 more points" and S.act({status="short",cost=8},5).kind=="short")
	assert(S.act({status="short",cost=8},7).words=="1 more point")
	assert(S.act({status="off",cost=8},0).words=="Turn it on" and S.act({status="off"},0).kind=="on")
	assert(S.act({status="active"},0).words=="Turn it off" and S.act({status="active"},0).kind=="off")
	assert(S.act({status="tier",cost=3},9)==nil and S.act({status="locked",cost=3},9)==nil and S.act({status="own"},9)==nil)
end)
test("the page opens where there is something to do",function()
	-- a technique he can learn, before an improvement
	local w=S.wall("Copycat",state({free=6,mastery=TOP,unlocked={},active={}}))
	assert(w.rolls[S.opens(w)].key=="WaterDragon")
	-- an improvement of what is his; those of a technique that is not wait for it
	w=S.wall("Copycat",state({free=4}))
	assert(w.rolls[S.opens(w)].key=="TrackingFang",w.rolls[S.opens(w)].key)
	w=S.wall("Lion",state({free=5}))
	local r=w.rolls[S.opens(w)]
	assert(r.key=="PhoenixFlower",r.key)
	-- nothing to buy: the first he has not finished
	w=S.wall("Lion",state())
	assert(S.opens(w)==1)
	w=S.wall("Lion",state({unlocked={"PhoenixTempo","WiredFlames"},active={"PhoenixTempo"}}))
	assert(w.rolls[S.opens(w)].key=="FireBloom","a finished one is passed: "..w.rolls[S.opens(w)].key)
	local all={};for _,n in Trees.Lion.Nodes do table.insert(all,n.Id) end
	assert(S.opens(S.wall("Lion",state({unlocked=all,mastery=TOP})))==1,"everything is his")
	-- the line: the first he can buy, else the first; none where there is none
	r=rollOf(S.wall("Copycat",state({free=4,unlocked={"Tanto"},active={"Tanto"}})),"style")
	assert(r.lines[S.line(r)].id=="KunaiFan",r.lines[S.line(r)].id)
	assert(S.line(rollOf(S.wall("Copycat",state()),"style"))==1 and S.line(rollOf(S.wall("Copycat",state()),"LightningCut"))==0)
end)
test("his own arts: five natures, eight arts, their own points",function()
	local fresh=S.arts(Ninja.view(Ninja.new(),0))
	assert(#fresh.natures==5 and #fresh.arts==8 and fresh.free==0)
	local names={};for i,a in fresh.natures do names[i]=a.name end
	assert(table.concat(names," ")=="Fire Wind Lightning Earth Water",table.concat(names," "))
	for _,a in fresh.natures do assert(a.color and a.nature and a.sign and a.what~="",a.id) end
	for _,a in fresh.arts do assert(not a.color and (a.sign or a.icon) and a.what~="" and letters(a.name)<=16 and not string.find(a.name,"%u%u"),a.name) end
	-- out of points only: the price, as on a scroll; a nature first; his points first
	local free=Ninja.new()
	local v=Ninja.view(free,3)
	local arts=S.arts(v)
	local function by(list,id) for _,a in list do if a.id==id then return a end end error(id) end
	local cheap=nil
	for _,n in v.nodes do if n.state=="open" and not n.nature and not cheap then cheap=n.id end end
	if cheap then assert(by(arts.arts,cheap).status=="learn") end
	assert(by(arts.arts,"InfusedKunai").status~="learn","it needs a nature")
	assert(by(arts.arts,"InfusedKunai").need~=nil)
	-- with everything within reach, then learned
	local rich=Ninja.view(free,500)
	arts=S.arts(rich)
	assert(by(arts.natures,"NatureFire").status=="learn" and by(arts.natures,"NatureFire").cost>0)
	assert(by(arts.arts,"InfusedKunai").need=="First a nature" and by(arts.arts,"InfusedKunai").status=="locked",tostring(by(arts.arts,"InfusedKunai").need))
	assert(select(2,S.artOpens(arts))>=1)
end)
test("his arts, one by one: learned and put out, a price that is missing, his points to the last, where the page opens",function()
	local function by(arts,id) for _,list in {arts.natures,arts.arts} do for i,a in list do if a.id==id then return a,i end end end error(id) end
	-- three points: nothing he can pay, each says its price; none is locked for it
	local a=S.arts(Ninja.view(Ninja.new(),3))
	assert(by(a,"WallRunner").status=="short" and by(a,"WallRunner").need==nil and S.act(by(a,"WallRunner"),a.free).words=="2 more points",by(a,"WallRunner").status)
	assert(by(a,"NatureFire").status=="short" and by(a,"QuickRise").status=="locked" and by(a,"QuickRise").need=="Opens at 15 ninja points",tostring(by(a,"QuickRise").need))
	-- the second level opens at fifteen, not after
	a=S.arts(Ninja.view(Ninja.new(),14));assert(by(a,"QuickRise").status=="locked")
	a=S.arts(Ninja.view(Ninja.new(),15));assert(by(a,"QuickRise").status=="learn" and by(a,"CloudStep").need=="First Wall Runner",tostring(by(a,"CloudStep").need))
	local kind,i=S.artOpens(a);assert(kind=="arts" and a.arts[i].status=="learn" and a.arts[i].id=="WallRunner",kind.." "..i)
	-- learned: on; put out: off, and still his
	local r=Ninja.new();assert(Ninja.learn(r,"NatureWind",60));assert(Ninja.learn(r,"WallRunner",60))
	a=S.arts(Ninja.view(r,60));assert(by(a,"NatureWind").status=="active" and by(a,"WallRunner").status=="active" and a.free==51,tostring(a.free))
	assert(by(a,"InfusedKunai").status=="learn" and by(a,"InfusedBlade").need=="First Infused Kunai",tostring(by(a,"InfusedBlade").need))
	Ninja.set(r,"WallRunner",false);a=S.arts(Ninja.view(r,60));assert(by(a,"WallRunner").status=="off" and S.act(by(a,"WallRunner"),a.free).kind=="on")
	-- nothing he can learn: the nature he keeps; none kept: the middle of the thread
	a=S.arts(Ninja.view(r,9));kind,i=S.artOpens(a);assert(kind=="natures" and a.natures[i].id=="NatureWind",kind.." "..i)
	kind,i=S.artOpens(S.arts(Ninja.view(Ninja.new(),0)));assert(kind=="natures" and i==3)
end)
test("three numbers in one sentence; his other fighters; a name of its own where the long one has no room",function()
	local L=S.wall("Legion",state())
	assert(S.brief(rollOf(L,"CloneRasengan").numbers)=="22 damage, 22 chakra, back in 6 s",S.brief(rollOf(L,"CloneRasengan").numbers))
	assert(S.brief(rollOf(L,"awaken").numbers)=="Speed +15%, damage +10%, chakra back ×1.8",S.brief(rollOf(L,"awaken").numbers))
	assert(S.brief(rollOf(L,"body").numbers)=="148 health, 160 chakra, chakra back 6.5/s",S.brief(rollOf(L,"body").numbers))
	assert(rollOf(L,"MassShadowClone").name=="Clone Army" and rollOf(S.wall("GentleFist",state()),"ByakuganSight").name=="Byakugan")
	assert(rollOf(S.wall("GentleFist",state()),"SixtyFourPalms").numbers[1][2]=="3.5 s","what the fight has when the table says nothing")
	assert(S.next({owned={Lion=true}},"Lion")==nil and S.next(nil,"Lion")==nil)
	assert(S.next({owned={Lion=true,Sand=true}},"Lion")=="Sand" and S.next({owned={Lion=true,Sand=true}},"Sand")=="Lion")
	assert(not S.lit({status="locked"}) and not S.lit({status="tier"}) and S.lit({status="short"}) and S.lit({status="own"}))
	-- (a technique that comes after another node says which)
	for _,kit in KITS do for _,r in S.wall(kit,state({mastery=TOP,free=99})).rolls do if r.status=="locked" then assert(r.need and string.find(r.need,"^First "),kit.." "..r.key) end end end
end)
print(string.format("NinjaDuel scrolls: %d PASS",passed))
