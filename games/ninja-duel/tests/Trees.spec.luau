-- The real trees of the beta's eight kits (13/11, DEC-038): points from the
-- kit's mastery, the kit objects a player's ninja earns on its tree (Gaara's
-- gourd, Lee's weights, Kakashi's tanto), the new hooks of Naruto, Gaara, Lee
-- and Kakashi, the tree commands of the profile, and the panel's view.
local H=require("./Harness")
local V=H.V
local SkillBuilds=H.load("Server/SkillBuilds")
local SkillTrees=H.load("Shared/SkillTrees")
local S=H.load("Server/ProfileSchema")
local Masters=H.load("Shared/Masters")
local TreeView=H.load("Shared/TreeView")
local BetaRoster=H.load("Shared/BetaRoster")
local passed=0
local function test(name,fn)
	H.clearWalls()
	local ok,err=pcall(fn)
	H.clearWalls()
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local function place(c,a,b,pa,pb)
	c:relocate(a,pa);c:relocate(b,pb)
	a.root.CFrame=H.C.lookAt(a.root.Position,V.new(b.root.Position.X,a.root.Position.Y,b.root.Position.Z))
	b.root.CFrame=H.C.lookAt(b.root.Position,V.new(a.root.Position.X,b.root.Position.Y,a.root.Position.Z))
end
local function duel(first,second,kitA,gap)
	local c,a,b,match=H.duel(first,second,{A=kitA})
	gap=gap or 4.5
	place(c,a,b,V.new(0,3,gap/2),V.new(0,3,-gap/2))
	return c,a,b,match
end
local function gated(fighter,nodes) return assert(SkillBuilds.build(fighter,nodes or {},{gated=true})) end
local function free(fighter,nodes) return assert(SkillBuilds.build(fighter,nodes or {})) end

test("every kit of the beta has a real tree: valid, 120-150 SP, three wired majors at least, every node playable",function()
	for _,id in BetaRoster do
		local errors=SkillBuilds.checkTree(id)
		assert(#errors==0,table.concat(errors," | "))
		local design=SkillBuilds.maxCost(id,false)
		assert(design>=120 and design<=150,id.." design max "..design)
		assert(#SkillBuilds.unwired(id)==0,id.." has nodes nobody reads: "..table.concat(SkillBuilds.unwired(id),","))
		local majors=0
		for _,node in SkillTrees[id].Nodes do if node.Major then majors+=1 end end
		assert(majors>=3,id.." has "..majors.." major nodes")
		for _,node in SkillTrees[id].Nodes do assert(node.Tier,id.."."..node.Id.." has no tier") end
	end
end)

test("the kit objects: Gaara's gourd, Lee's weights and Kakashi's tanto are earned on a player's tree",function()
	local items={}
	for _,id in BetaRoster do for _,entry in SkillBuilds.items(id) do items[entry.item]=id end end
	assert(items.Gourd=="Sand" and items.Weights=="Leaf" and items.Tanto=="Copycat","items: "..tostring(items.Gourd)..tostring(items.Weights)..tostring(items.Tanto))
	-- A player's kit without the node lacks the object; with it, it has it.
	local sand=gated("Sand")
	assert(sand.def.SandShield==nil and table.find(sand.locks,"Gourd"),"the gourd's shield came without the node")
	assert(gated("Sand",{"Gourd"}).def.SandShield~=nil,"the node did not give the shield")
	local lee=gated("Leaf")
	local weights
	for _,spec in lee.def.Techniques do if spec.Id=="RemoveWeights" then weights=spec end end
	assert(weights and weights.Locked==true,"the weights came off without Gai's permission")
	for _,spec in gated("Leaf",{"Weights"}).def.Techniques do if spec.Id=="RemoveWeights" then assert(not spec.Locked,"locked with the node") end end
	assert(gated("Copycat").def.WeaponLocked==true and gated("Copycat",{"Tanto"}).def.WeaponLocked==nil,"the tanto lock")
	-- The prodigies themselves (AI, masters, films) are never gated.
	assert(free("Sand").def.SandShield~=nil and free("Copycat").def.WeaponLocked==nil,"an ungated kit lost its object")
	for _,spec in free("Leaf").def.Techniques do assert(not spec.Locked,"an ungated Lee lost a technique") end
	-- (23/11, DEC-048) every kit is gated now: Itachi's locks are his techniques
	-- and his awakening, learned on the tree (no object)
	local locks=gated("Mirage").locks
	table.sort(locks)
	assert(table.concat(locks,",")=="Awakening,FireBloom,MirageCast","Itachi's locks: "..table.concat(locks,","))
end)

-- (21/11, DEC-045) Naruto, Sasuke and Lee start with 2 techniques: the others
-- and the awakening are earned on the tree; the prodigies keep everything.
-- (23/11, DEC-048) the five others too: every kit of the eight.
test("the reduced start of the eight: 2 techniques, the rest and the awakening learned on the tree",function()
	local starts={Legion={"ShadowClone","NarutoRendan"},Lion={"PhoenixFlower","FireBloom"},Leaf={"LeafGreatWhirlwind","DynamicEntry"},
		-- (23/11, step 4, DEC-048) the five others
		Flashstep={"MarkedBlade","Flashstep"},Mirage={"NeedleFan","Read"},GentleFist={"VacuumPalm","Rotation"},
		Sand={"SandShuriken","SandArmor"},Copycat={"TrackingFang","LightningCut"}}
	local learn={Legion={"LearnCloneRasengan","LearnMassShadowClone","LearnNineTails"},Lion={"LearnWireTrap","LearnChidori","LearnCurseMark"},
		Leaf={"LearnPrimaryLotus","Weights","LearnEightGates"},
		Flashstep={"LearnWindCut","LearnLightningStrike","LearnYellowFlash"},Mirage={"LearnFireBloom","LearnMirageCast","LearnSharinganFocus"},
		GentleFist={"LearnByakuganSight","LearnSixtyFourPalms","LearnFullField"},Sand={"Gourd","LearnDesertWave","LearnSandCoffin","LearnShukaku"},
		Copycat={"Tanto","LearnWaterDragon","LearnLightningBlade","LearnUncovered"}}
	for kit,start in starts do
		local open={}
		for _,spec in gated(kit).def.Techniques do if not spec.Locked then table.insert(open,spec.Id) end end
		table.sort(open);table.sort(start)
		assert(table.concat(open,",")==table.concat(start,","),kit.." starts with "..table.concat(open,","))
		assert(gated(kit).def.AwakeningLocked==true,kit.."'s awakening without the node")
		local all=gated(kit,learn[kit])
		for _,spec in all.def.Techniques do assert(not spec.Locked,kit..": "..spec.Id.." still locked with its node") end
		assert(all.def.AwakeningLocked==nil,kit.."'s awakening still locked")
		assert(free(kit).def.AwakeningLocked==nil,"the prodigy "..kit.." lost his awakening")
	end
	local c,a=duel("Legion","Lion",gated("Legion"))
	a.health=1
	local ok,why=c:awaken(a)
	assert(not ok and why=="Locked","Naruto awakened without the node: "..tostring(why))
	c,a=duel("Legion","Lion",gated("Legion",{"LearnNineTails"}))
	a.health=1
	assert(c:awaken(a),"the node did not give the awakening")
end)

test("every kit has one transformation at the top of its tree (DEC-045, DEC-048)",function()
	for _,id in BetaRoster do
		local n=0
		for _,node in SkillTrees[id].Nodes do
			if node.Transform then
				n+=1
				assert(node.Major and node.Tier==3,id.."."..node.Id..": a transformation is a major node of tier III")
			end
		end
		-- (Kakashi's comes with its combat behaviour and the ANIMATEUR's clips)
		assert(n==1 or (id=="Copycat" and n==0),id.." has "..n.." transformations")
	end
end)

test("Gaara · Desert Funeral: the Sand Coffin runs out as three waves, one burial per body",function()
	local function waves(nodes)
		local c,a,b=duel("Sand","Lion",gated("Sand",nodes),14)
		a.chakra=100
		local before=#c.projectiles
		local Techniques=H.load("Server/Techniques")
		local spec
		for _,t in a.def.Techniques do if t.Id=="SandCoffin" then spec=t end end
		Techniques.SandCoffin.execute(c,a,{spec=spec,aim=b.root.Position})
		local n=0
		for i=before+1,#c.projectiles do if c.projectiles[i].kind=="sandwave" then n+=1 end end
		return n
	end
	assert(waves({"Gourd","LearnSandCoffin"})==1,"the coffin is one wave")
	assert(waves({"Gourd","LearnSandCoffin","DesertFuneral"})==3,"the funeral is three waves")
end)

test("in a duel: the locked weights are refused, the sheathed tanto stays, no gourd means no sand charge",function()
	local c,a=duel("Leaf","Lion",gated("Leaf"))
	a.chakra=100
	local ok,why=c:request(a,H.slot(a,"RemoveWeights"))
	assert(not ok and why=="Locked","the weights came off: "..tostring(why))
	c,a=duel("Leaf","Lion",gated("Leaf",{"Weights"}))
	a.chakra=100
	assert(c:request(a,H.slot(a,"RemoveWeights")),"with the node the weights stayed on")
	c,a=duel("Copycat","Lion",gated("Copycat"))
	local drew,reason=c:request(a,"Arm")
	assert(not drew and reason=="Locked" and not a.armed,"the tanto came out without the node")
	c,a=duel("Copycat","Lion",gated("Copycat",{"Tanto"}))
	assert(c:request(a,"Arm") and a.armed,"the tanto stayed in with the node")
	c,a=duel("Sand","Lion",gated("Sand"))
	assert((a.shieldCharges or 0)==0,"sand charges without the gourd")
	c,a=duel("Sand","Lion",gated("Sand",{"Gourd"}))
	assert(a.shieldCharges==3,"the gourd gave "..tostring(a.shieldCharges).." charges")
end)

test("Lee · Falling Weights: the weights he drops crater the floor and knock down a body at his feet",function()
	local function drop(nodes,gap)
		local c,a,b=duel("Leaf","Lion",gated("Leaf",nodes),gap)
		a.chakra=100
		local before=b.health
		assert(c:request(a,H.slot(a,"RemoveWeights")),"the weights stayed on")
		for _=1,60 do H.step(c,.01) end
		return before-b.health,b
	end
	local taken,b=drop({"Weights","HeavyDrop"},4)
	assert(taken>=5,"the drop did not hurt a body at his feet: "..taken)
	assert(b.reaction=="Knockdown" or b.state=="Stunned" or b.reaction~=nil,"the body stayed up")
	local far=drop({"Weights","HeavyDrop"},14)
	assert(far==0,"the drop reached 14 studs: "..far)
	assert(drop({"Weights"},4)==0,"the weights cratered without the node")
end)

-- (21/11, DEC-045) a test of a technique or an awakening a player earns on the
-- tree learns it first
local UNLOCKS={Legion={"LearnCloneRasengan","LearnMassShadowClone","LearnNineTails"},Lion={"LearnWireTrap","LearnChidori","LearnCurseMark"},Leaf={"LearnPrimaryLotus","LearnEightGates"}}
local function learned(kit,nodes)
	local out=table.clone(UNLOCKS[kit] or {})
	for _,id in nodes or {} do if not table.find(out,id) then table.insert(out,id) end end
	return out
end
test("Naruto · Fox Healing: the Nine-Tails' chakra closes his wounds while it burns",function()
	local function heal(nodes)
		local c,a=duel("Legion","Lion",gated("Legion",learned("Legion",nodes)),12)
		a.health=30;a.hum.Health=30
		c:awaken(a)
		assert((a.awakenUntil or 0)>c.now,"no awakening")
		local start=a.health
		for _=1,200 do H.step(c,.01) end
		return a.health-start
	end
	assert(heal({"RedChakra","FoxHealing"})>=2.5,"no healing in 2 s")
	assert(heal({"RedChakra"})<.5,"healing without the node")
end)

test("Naruto · It Was a Clone!: right after a substitution E is a free dash back",function()
	local function rush(nodes)
		local c,a,b=duel("Legion","Lion",gated("Legion",learned("Legion",nodes)))
		assert(c:damage(b,a,5,false,false))
		assert(c:request(a,"Substitute"))
		H.step(c,.16)
		a.chakra=0
		return c:request(a,"Pursuit"),a
	end
	local ok,a=rush({"SwapRush"})
	assert(ok and a.state=="Rush","no free dash after the swap")
	assert(not rush({}),"the base substitution gave a free dash")
end)

test("string cancels of the new trees: Naruto into Shadow Clone, Kakashi into Lightning Cut, only with the node",function()
	local function attempt(fighter,nodes,technique)
		local c,a=duel(fighter,"Lion",gated(fighter,nodes))
		a.chakra=200
		assert(c:request(a,"Attack"),"opening strike refused")
		for _=1,90 do H.step(c,.01);if a.state=="Recovery" and a.chainOpen and c.now>=(a.chainAt or 0) then break end end
		return c:request(a,H.slot(a,technique)) and a.state~="Recovery",a
	end
	assert(attempt("Legion",{"CloneCraft","CloneCancel"},"ShadowClone"),"Naruto's string did not cancel into a clone")
	assert(attempt("Copycat",{"Tanto","CutCancel"},"LightningCut"),"Kakashi's string did not cancel into Lightning Cut")
	assert(not attempt("Legion",{"CloneCraft"},"ShadowClone"),"Naruto's string cancelled into a clone without the node")
	assert(not attempt("Copycat",{"Tanto"},"LightningCut"),"Kakashi's string cancelled without the node")
end)

test("points come from the kit's mastery; a node learned goes into the kit's build; on, off, exclusive",function()
	local p=S.new("dev_trees")
	local seq=0
	local function run(kind,args) seq+=1;local out,result=S.apply(p,seq,kind,args);p=out;return result end
	local function fails(kind,args) local ok=pcall(S.apply,p,seq+1,kind,args);return not ok end
	run("chooseStarter",{fighter="Leaf"})
	assert(fails("learnNode",{fighter="Leaf",node="Weights"}),"a node learned with no points")
	local r=run("gainMastery",{fighter="Leaf",amount=110})
	assert(r.points==11 and p.fighters.Leaf.earned==11,"110 mastery gave "..tostring(r.points).." points")
	assert(fails("learnNode",{fighter="Leaf",node="RuptureRush"}),"a tier II node at 110 mastery")
	r=run("learnNode",{fighter="Leaf",node="Weights"})
	assert(r.active and p.fighters.Leaf.selected==S.MainBuild,"the node is not in the build")
	assert(fails("learnNode",{fighter="Leaf",node="HeavyDrop"}),"9 points spent with 1 left")
	assert(fails("learnNode",{fighter="Sand",node="Gourd"}),"a node of a kit not learned")
	-- (13/11) The tiers: Falling Weights is tier III, it opens at 800 mastery.
	for _=1,3 do run("gainMastery",{fighter="Leaf",amount=200}) end
	assert(fails("learnNode",{fighter="Leaf",node="HeavyDrop"}),"a tier III node at 710 mastery")
	run("gainMastery",{fighter="Leaf",amount=200})
	run("learnNode",{fighter="Leaf",node="HeavyDrop"})
	local nodes=S.selection(p,"Leaf")
	assert(table.find(nodes,"Weights") and table.find(nodes,"HeavyDrop"),"the build lost a node")
	-- Off: what requires it goes off too; on again: only itself.
	run("setNode",{fighter="Leaf",node="Weights",on=false})
	nodes=S.selection(p,"Leaf")
	assert(#nodes==0,"Falling Weights stayed on without the weights")
	run("setNode",{fighter="Leaf",node="Weights",on=true})
	assert(#S.selection(p,"Leaf")==1)
	-- Exclusive: Kakashi's two string cancels, one at a time.
	run("learnKit",{fighter="Copycat",via="purchase",receipt="r1"})
	for _=1,2 do run("gainMastery",{fighter="Copycat",amount=200}) end
	run("learnNode",{fighter="Copycat",node="CutCancel"})
	local second=run("learnNode",{fighter="Copycat",node="FangCancel"})
	assert(not second.active,"two exclusive nodes on at once")
	run("setNode",{fighter="Copycat",node="FangCancel",on=true})
	nodes=S.selection(p,"Copycat")
	assert(table.find(nodes,"FangCancel") and not table.find(nodes,"CutCancel"),"the exclusive swap")
	assert(S.validate(p))
	-- A kit bought brings no point: the tree grows by playing it.
	run("learnKit",{fighter="Sand",via="purchase",receipt="r2"})
	assert(p.fighters.Sand==nil or p.fighters.Sand.earned==0,"a purchase gave points")
	assert(Masters.points(299)==29 and Masters.points(-5)==0 and Masters.points(1e9)==Masters.MaxPoints)
end)

test("the tree panel: statuses, the detail strip and its button",function()
	local state={points=20,free=10,unlocked={"Weights"},active={"Weights"},mastery=900}
	local layout=TreeView.layout("Leaf",state)
	assert(layout and layout.title=="THE HARD WORKER'S TREE" and #layout.branches>=3,"layout")
	local seen={}
	for _,branch in layout.branches do for _,node in branch.nodes do seen[node.id]=node end end
	assert(seen.Weights.status=="active" and seen.Weights.item=="Weights","the object node")
	assert(seen.HeavyDrop.status=="learn","Falling Weights should be learnable: "..seen.HeavyDrop.status)
	assert(seen.GateSpeed.status=="locked","Fifth Gate Speed needs Gate Control")
	local d=TreeView.detail("Leaf",state,"HeavyDrop")
	assert(d.action and d.action.kind=="learn" and string.find(d.action.label,"9"),"learn button")
	d=TreeView.detail("Leaf",state,"Weights")
	assert(d.action.kind=="off" and string.find(d.head,"KIT OBJECT"),"turn off an active node")
	d=TreeView.detail("Leaf",state,"GateSpeed")
	assert(d.action==nil and string.find(d.note,"GATE CONTROL"),"what a locked node needs: "..tostring(d.note))
	d=TreeView.detail("Copycat",{points=0,free=0,unlocked={},active={}},"CutCancel")
	assert(string.find(d.note,"PACK CALL"),"the exclusive choice is not said")
	assert(TreeView.layout("Nobody",state)==nil)
	-- The tiers: rows of the grid, closed under their mastery.
	local young={points=11,free=1,unlocked={"Weights"},active={"Weights"},mastery=110}
	layout=TreeView.layout("Leaf",young)
	assert(#layout.tiers==3 and layout.tiers[1].open and not layout.tiers[2].open and layout.nextTier.need==300,"tier rows")
	assert(math.abs(layout.progress-110/300)<1e-6,"progress to the next tier")
	assert(TreeView.status("Leaf",young,TreeView.node("Leaf","RuptureRush"))=="tier","a tier II node at 110")
	d=TreeView.detail("Leaf",young,"HeavyDrop")
	-- (23/12) in levels: the third tier (800) opens at level 9
	assert(string.find(d.note,"OPENS AT LEVEL 9",1,true) and string.find(d.note,"NOW LEVEL 2",1,true),"what the closed tier needs: "..tostring(d.note))
	local cells=0
	for _,row in layout.tiers do for _,cell in row.cells do cells+=#cell end end
	assert(cells==#TreeView.tree("Leaf"),"a node is missing from the grid")
end)

test("the transformations at the top of Naruto's and Lee's trees: the thrown Rasengan, the Lotus into the Dynamic Entry",function()
	local function ev(x,name) return x.events and x.events[name] or 0 end
	local function rasengan(nodes)
		local c,a,b=duel("Legion","Mirage",gated("Legion",learned("Legion",nodes)),20)
		assert(c:request(a,H.slot(a,"CloneRasengan"),b.root.Position),"the Rasengan was refused")
		for _=1,120 do H.step(c,.01);if a.bodyState then break end end
		assert(a.bodyState and a.bodyState.id=="CloneRasengan","the Rasengan was not held")
		return c,a,b
	end
	-- Held, the tool throws it: it flies 20 studs and lands as the strike.
	local c,a,b=rasengan({"RasenganThrow"})
	local health=b.health
	local okT,whyT=c:request(a,"Tool",b.root.Position)
	assert(okT,"the tool did not throw the Rasengan: "..tostring(whyT).." state "..tostring(a.state))
	assert(a.bodyState==nil and a.throwKind=="Rasengan","the Rasengan stayed in his hand")
	local thrown
	for _=1,40 do H.step(c,.01);for _,p in c.projectiles do if p.kind=="rasengan" then thrown=p end end;if thrown then break end end
	local held
	for _,spec in a.def.Techniques do if spec.Id=="CloneRasengan" then held=spec.HoldState end end
	assert(thrown and held and thrown.damage==held.Damage,"no Rasengan in flight, or not the strike's damage")
	for _=1,80 do H.step(c,.01);if b.health<health then break end end
	assert(b.health<health and (b.reaction=="Knockback" or b.reaction=="WallSplat"),"the thrown Rasengan did not land as the strike ("..tostring(b.reaction)..")")
	-- Without the node the tool throws no Rasengan; the hand keeps it.
	local c2,a2,b2=rasengan({})
	c2:request(a2,"Tool",b2.root.Position)
	H.step(c2,.3)
	for _,p in c2.projectiles do assert(p.kind~="rasengan","a Rasengan thrown without the node") end
	-- Lee: the Lotus bounces the body and he meets the bounce feet first.
	local Brawler=H.load("Server/Brawler")
	local function lotus(nodes)
		local c3,x,y=duel("Leaf","Mirage",gated("Leaf",learned("Leaf",nodes)),3)
		x.health=x.def.Health
		Brawler.airFinisher(c3,x,Brawler.graph(x).airFinisher)
		assert(x.attackVariant=="PrimaryLotus","not the Primary Lotus: "..tostring(x.attackVariant))
		for _=1,250 do H.step(c3,.01);if ev(x,"LotusEntry")>0 then break end end
		return c3,x,y
	end
	local c3,x,y=lotus({"LotusEntry"})
	assert(ev(y,"GroundBounce")>0,"the Lotus did not bounce the body")
	assert(ev(x,"LotusEntry")==1 and x.attackVariant=="LotusEntry" and x.attackName=="FlyingKick","no Dynamic Entry on the bounce ("..tostring(x.attackName).."/"..tostring(x.attackVariant)..")")
	local before=y.health
	for _=1,60 do H.step(c3,.01);if y.health<before then break end end
	assert(y.health<before,"the Dynamic Entry missed the bounce")
	local c4,x4,y4=lotus({})
	assert(ev(x4,"LotusEntry")==0 and ev(y4,"GroundBounce")==0,"the Lotus bounced without the node")
	local _=c4
end)

print(string.format("NinjaDuel skill trees of the eight kits (DEC-038): %d PASS",passed))
