-- (DEV 27/12, the DESIGN's V8: ECRANS.md « Techniques, la suite », maquettes dojo-apprise, dojo-style, dojo-arts) A fighter's
-- tree (Shared/SkillTrees) as it is read on his seven scrolls: his four techniques in the order of their keys, his awakening,
-- his style, his body. Each has a sign, what it is in one sentence, three numbers with his improvements on, and from none to
-- eleven lines: one a node, what it changes in 45 letters at most (the longest of the DESIGN's own). His own arts (Shared/NinjaTree) are read the same way.
-- Pure: the server decides (LearnNode, SetNode, NinjaLearn, NinjaSet); the states are Shared/TreeView's.
--   S.wall(kit,state,kept)  {kit, level, free, rolls={roll…}}; `kept`: {[roll's key]={ids}}, the lines he is reading stay
--                         where they are; the others: what is his, what he can have, what waits
--     roll                {key, kind="tech"|"awaken"|"style"|"body", sign|icon, name, what, node, status, cost, level, need,
--                          numbers={{label,value}…}, lines={line…}, have}   status: "own" (his from the start) or TreeView's
--     line                {id, name, short, status, cost, right, other}     right: what is written at its end; other: the one
--                          it cannot be on with
--   S.act(q,free)         {kind="learn"|"on"|"off"|"short", words} for a line, a technique, an art; nil: nothing to do
--   S.opens(wall)         the scroll the page opens on
--   S.line(roll)          the line a sheet opens on
--   S.brief(numbers)      the three numbers in one sentence (a phone)
--   S.next(kits,kit)      the next of his own fighters, or nil: he has one
--   S.arts(view)          {free, natures={art…}, arts={art…}}
-- The words are the DEV's until the CM has read them (S.SHORT, S.TECH, S.AWAKE, S.STYLE).
local Trees=require(script.Parent.SkillTrees)
local Fighters=require(script.Parent.Fighters)
local MoveGraphs=require(script.Parent.MoveGraphs)
local Masters=require(script.Parent.Masters)
local TreeTiers=require(script.Parent.TreeTiers)
local TreeView=require(script.Parent.TreeView)
local Text=require(script.Parent.Text)
-- (26/11: string.lower and string.upper follow the player's own language; only the plain letters are changed here)
local function low(s:string):string return (string.gsub(s,"[A-Z]",function(c) return string.char(string.byte(c)+32) end)) end
local function first(s:string):string return Text.upper(string.sub(s,1,1))..string.sub(s,2) end
local S={}
S.LETTERS=45

-- ------------------------------------------------------------------ the words
-- What each technique is; `first`: its first number {label, where it is read, how it is written}; `name` where its own is long.
S.TECH={
	PhoenixFlower={what="Flames with shuriken hidden inside.",first={"Each flame","Damage"}},
	Chidori={what="A lightning charge, straight through him.",first={"Damage","Damage"}},
	WireTrap={what="Steel wire that holds him where he stands.",first={"Holds him",1,"%s s"}},
	FireBloom={what="A ball of fire. It grows while you hold it.",first={"Damage","Damage"}},
	LeafGreatWhirlwind={what="A spinning kick that sends him flying.",first={"Damage","Damage"}},
	PrimaryLotus={what="You carry him up, and he lands head first.",first={"Damage","graph.airFinisher.damage"}},
	RemoveWeights={what="The weights drop, and nobody can follow you.",first={"Speed","Speed","rise"}},
	DynamicEntry={what="A flying kick from across the field.",first={"Damage","Damage"}},
	NeedleFan={what="Five blades, then two he never sees.",first={"Each blade","Damage"}},
	MirageCast={name="Mirage",what="He fights your image. You are elsewhere.",first={"Reach","Range","%s studs"}},
	Read={what="You read one strike, and you answer it.",first={"Reads for","Active","%s s"}},
	VacuumPalm={what="A palm of air that hits from afar.",first={"Damage","Damage"}},
	SixtyFourPalms={what="A flurry that closes his chakra points.",first={"Seals him","Seal","%s s"}},
	Rotation={what="A spinning dome that nothing gets through.",first={"Damage","Damage"}},
	ByakuganSight={name="Byakugan",what="You see through his clones and his tricks.",first={"Lasts","Time","%s s"}},
	ShadowClone={what="One more of you, at your side.",first={"Clones","def.Bodies.clone.Max"},cost="def.Bodies.clone.Cost"},
	CloneRasengan={what="A ball of chakra shaped by a clone.",first={"Damage","Damage"}},
	MassShadowClone={name="Clone Army",what="A crowd of you, all around him.",first={"Clones","def.Bodies.clone.Crowd"}},
	NarutoRendan={what="Your clones send him up, your heel ends it.",first={"Damage","graph.airFinisher.damage"}},
	MarkedBlade={what="A kunai that leaves a seal where it lands.",first={"Damage","Damage"}},
	LightningStrike={what="Through him in one cut, before he moves.",first={"Damage","Damage"}},
	Flashstep={what="A seal is planted there. So are you.",first={"Reach","Range","%s studs"}},
	WindCut={what="A blade of wind, thrown on the run.",first={"Damage","Damage"}},
	SandShuriken={what="Six blades of hard sand.",first={"Each blade","Damage"}},
	SandCoffin={what="The sand takes him, then it closes.",first={"Damage","Damage"}},
	DesertWave={what="A wall of sand that throws him back.",first={"Damage","Damage"}},
	SandArmor={what="A skin of sand that takes the blows for you.",first={"Stops","Hits","%s blows"}},
	WaterDragon={what="A dragon of water that carries him off.",first={"Damage","Damage"}},
	LightningBlade={what="Your own lightning, straight through him.",first={"Damage","Damage"}},
	TrackingFang={what="Four hounds dig up to him and hold him.",first={"Holds him","Bind","%s s"}},
	LightningCut={what="Blade drawn, you are already behind him.",first={"Damage","Damage"}},
}
S.AWAKE={
	Lion={name="Curse Mark",what="Your last strength, paid with your health."},
	Leaf={name="Eight Gates",what="Every gate opens, and your body pays for it."},
	Mirage={name="Sharingan Focus",what="You see it all a moment before it happens."},
	GentleFist={name="Full Field",what="No blind spot, and every point in reach."},
	Legion={name="Nine-Tails Chakra",what="The fox lends you its chakra."},
	Flashstep={name="Yellow Flash",what="Every seal is one blink away."},
	Sand={name="Shukaku's Sand",what="The sand wakes up, and it is hungry."},
	Copycat={name="Uncovered Sharingan",what="The other eye opens, and misses nothing."},
}
-- What his style is made of, said under « The style ».
S.STYLE={
	Lion="How he cuts, throws and answers",Leaf="How he kicks, escapes and answers",Mirage="How he throws, feints and fades",GentleFist="How his palms find the points",
	Legion="How he brawls, clones and all",Flashstep="How he plants and uses his seals",Sand="How the sand guards and strikes",Copycat="How he strikes, dodges and copies",
}
S.BODY="His health and his chakra"
-- (a node that belongs to a technique its effects do not name)
S.OF={
	Leaf={LotusStrength="PrimaryLotus",LotusEntry="PrimaryLotus"},
	Mirage={ReadCancel="Read",FireGeometry="FireBloom"},
	Legion={CloneCraft="ShadowClone",CloneLife="ShadowClone",ThirdClone="ShadowClone"},
	Flashstep={SealInk="MarkedBlade",KunaiRecall="MarkedBlade"},
}
-- (a technique his kit starts without, its key under another name than « Learn the … »)
S.KEY={Leaf={RemoveWeights="Weights"}}
S.SHORT={
	Mirage={
		QuickRead="Back after 3 s instead of 3.6",EconomicRead="12 chakra instead of 14",ReadCancel="A clean string can end in the Read",
		PatientRead="Reads for 1.35 s instead of 1",MirageReflex="A perfect dodge or parry leaves a decoy",CrowCounter="Substitute, then strike: the counter palm",
		Precision="Throw again after 0.65 s instead of 0.75",WideFan="Five shuriken in the air instead of three",RicochetChase="A ricochet that lands opens the chase",
		FlankBlades="The two hidden ones come round his guard",FeintEcho="A feint step leaves a decoy for 1.2 s",WallPalm="The counter palm drives him to the wall",
		ShortSigns="Cast in 0.34 s instead of 0.42",PhoenixVolley="23 chakra instead of 26",FireTempo="Back after 4.6 s instead of 5.5",
		FireGeometry="Shuriken thrown through the fire catch fire",SteadyBreath="9.2 chakra a second instead of 8.6",Composure="133 chakra instead of 125",
	},
	Legion={
		CloneCraft="10 chakra instead of 12",CloneLife="They last 7.5 s instead of 6",CloneCancel="A clean string can end in a clone",
		ThirdClone="Three clones at your side instead of two",CloneTempo="Back after 0.9 s instead of 1.2",CrowdEconomy="34 chakra instead of 40",
		RasenganFocus="Formed in 0.38 s instead of 0.45",RasenganEconomy="18 chakra instead of 22",RasenganTempo="Back after 4.8 s instead of 6",
		RasenganThrow="Hits like the strike, up to 44 studs away",RendanTempo="Back after 7.2 s instead of 9",KunaiChain="A blocked string can end in a kunai",
		KunaiFan="Two kunai in the air instead of one",WallTackle="Your tackle drives him to the wall",SwapRush="Substitute, then a free dash back at him",
		SurpriseCounter="Substitute, then strike: the headbutt",RedChakra="Chakra comes back ×2 instead of ×1.8",FoxHealing="1.5 health comes back every second",
		Stamina="156 health instead of 148",Reserves="170 chakra instead of 160",ChakraFlow="7 chakra a second instead of 6.5",
	},
	Flashstep={
		SealInk="Seals hold 15 s instead of 12",LongSeal="Flies 78 studs instead of 66",SealCraft="Back after 1.8 s instead of 2.2",
		KunaiRecall="Run over one: 5 chakra comes back",ReturnSeal="A substitution leaves a seal behind",FlashEconomy="14 chakra instead of 16",
		StringFlash="A clean string can end in the teleport",AirSwitchSeal="The air side switch seals him for 1.8 s",SpikeAnchor="The air spike plants a kunai under him",
		AirExit="Arriving in the air, throw a seal down",ParrySeal="A parry seals the attacker for 1.8 s",YellowFlow="A hit after a teleport seals him again",
		QuickstepCut="13 chakra instead of 16",GaleChase="When it lands, the chase opens",RasenganFocus="Back after 2.8 s instead of 3.4",
		RasenganDrive="Back after 4.5 s instead of 6",DeepReserves="116 chakra instead of 110",Endurance="130 health instead of 125",
		QuickHands="Throw again after 0.48 s instead of 0.55",
	},
	Sand={
		Gourd="Three sand charges stop blows by themselves",ShieldRegen="A charge is back in 6.5 s instead of 7.5",ShieldCharges="Four sand charges instead of three",
		SandBody="Substitute, then a free dash back at him",SandCounter="Substitute, then strike: the Sand Fist",ShurikenCancel="A clean string can end in Sand Shuriken",
		DesertCancel="A clean string can end in the Desert Wave",DesertHold="The wall stands 0.26 s instead of 0.2",DesertEconomy="18 chakra instead of 22",
		WallSand="The Sand Fist drives him to the wall",DesertFuneral="Three waves, and nowhere to step aside",CoffinFocus="Cast in 0.28 s instead of 0.35",
		CoffinEconomy="22 chakra instead of 26",CoffinTempo="Back after 6.4 s instead of 8",ShurikenTempo="Back after 2.8 s instead of 3.5",
		ShurikenEconomy="13 chakra instead of 16",ArmorTempo="Back after 9 s instead of 12",ArmorEconomy="16 chakra instead of 20",
		ShukakuRage="Sand charges come back ×2.4 instead of ×2",ShukakuChakra="Chakra comes back ×1.8 instead of ×1.6",Stamina="138 health instead of 130",
		Reserves="142 chakra instead of 130",ChakraFlow="7.6 chakra a second instead of 7",
	},
	GentleFist={
		PrecisePalms="A palm drains 7 chakra instead of 6",DeepPoints="Points stay closed 6.5 s instead of 5",PointStep="The circular step strikes a second point",
		KaitenCancel="A clean string can end in Rotation",PalmBarrage="A clean string can end in the 64 Palms",FullFieldPoints="Your palms reach the points through a guard",
		SwiftRotation="Back after 5.2 s instead of 6",WideDome="It reaches 8.2 studs instead of 7",ReturningRotation="Blades it catches fly back at the thrower",
		NarrowBlindSpot="Blind spot of 40 degrees instead of 52",RedirectParry="A parry turns him aside and closes a point",OutsideStep="Your substitution comes back on his flank",
		VacuumEconomy="Back after 2.3 s instead of 2.8",SealingPalm="When it lands, it closes a chakra point",LingeringSeal="Seals him 4.5 s instead of 3.5",
		TrigramRebound="The twin palm bounces him off the wall",Conditioning="148 health instead of 142",ChakraControl="8.2 chakra a second instead of 7.6",
		ChakraReserve="121 chakra instead of 115",
	},
	Copycat={
		Tanto="His father's blade is yours to draw",TantoReach="It reaches 2 studs further instead of 1.5",CutCancel="The end of a string becomes the Lightning Cut",
		FangCancel="A clean string can end in the hounds",SharperEyes="A longer parry, a longer perfect dodge",SharinganCounter="Parry or dodge, then strike: on his flank",
		LongerCopy="A copied jutsu stays 19.5 s instead of 15",DoubleCopy="A copied jutsu can be cast twice",UncoveredFocus="Your jutsu cost 54% instead of 60%",
		UncoveredFlow="Chakra comes back ×1.55 instead of ×1.4",PackTempo="Back after 6.4 s instead of 8",PackEconomy="18 chakra instead of 22",
		BladeFocus="Formed in 0.41 s instead of 0.5",BladeEconomy="28 chakra instead of 32",DragonTempo="Back after 5.6 s instead of 7",
		DragonSigns="Cast in 0.47 s instead of 0.55",CounterRush="Substitute, then a free dash back at him",WallRead="Your third strike drives him to the wall",
		KunaiFan="Two kunai in the air instead of one",Stamina="138 health instead of 130",Reserves="130 chakra instead of 120",ChakraFlow="8.2 chakra a second instead of 7.6",
	},
	Leaf={
		HeavyDrop="They crater the floor: 6 damage, he falls",WeightsTempo="Back after 12 s instead of 16",EntryCancel="A clean string can end in Dynamic Entry",
		EntryEconomy="11 chakra instead of 14",EntryTempo="Back after 4 s instead of 5",WhirlwindTempo="Back after 2.1 s instead of 2.6",
		WhirlwindEconomy="8 chakra instead of 10",WallWhirl="Your third kick drives him to the wall",HurricaneBounce="Leaf Hurricane bounces him off the wall",
		WiderDeflect="Blades deflected at 7.5 studs instead of 6.5",RuptureRush="After the Rupture, a free dash back at him",RuptureCounter="After the Rupture, strike: the knee",
		LotusStrength="Costs you 7 health instead of 10",LotusTempo="Back after 7.2 s instead of 9",LotusEconomy="15 chakra instead of 18",
		GateControl="Burns 1.4 health a second instead of 2",GateSpeed="Speed ×1.22 instead of ×1.18",LotusEntry="He bounces, and you come back feet first",
		Stamina="148 health instead of 140",Reserves="110 chakra instead of 100",ChakraFlow="10.3 chakra a second instead of 9.5",
	},
	Lion={
		DancingLeaf="Your heavy kicks him up, and you follow",SharperEyes="A longer parry, a longer perfect dodge",SharinganCounter="Parry or dodge, then strike: over his head",
		CounterRush="Substitute, then a free dash back at him",ShurikenFan="Three shuriken in the air instead of two",BlockedTool="A blocked string can end in a shuriken",
		WireCancel="A clean string can end in the Wire Trap",WirePin="Against a wall: 1.35 s instead of 1",WiredFlames="Its shuriken hold him for 0.7 s",
		FireMastery="21 chakra instead of 24",PhoenixTempo="Back after 4.2 s instead of 5",ChidoriFocus="Charged in 0.51 s instead of 0.62",
		ChidoriEconomy="30 chakra instead of 34",WallChidori="Charged in 0.3 s from a wall run",CurseControl="Burns 0.7 health a second instead of 1",
		CurseBlood="The chakra you lack is paid with health",Stamina="142 health instead of 136",ChakraFlow="8.1 chakra a second instead of 7.5",
		Reserves="111 chakra instead of 105",
	},
}

-- ------------------------------------------------------------------ numbers
local function read(from:any,path:string):any
	for part in string.gmatch(path,"[^%.]+") do if type(from)~="table" then return nil end;from=from[part] end
	return from
end
-- (pure) A number of the fight with his improvements on: `path` as the nodes write it (« tech.Chidori.Cost », « def.Bodies.clone.Max »,
-- « graph.airFinisher.damage »), from what it is without any, through each node that is on, in the tree's order.
function S.number(kit:string,active:{[string]:boolean},path:string,base:any):number?
	local value=base
	if value==nil then
		local root,rest=string.match(path,"^(%w+)%.(.+)$")
		if root=="def" then value=read(Fighters[kit],rest)
		elseif root=="graph" then value=read(MoveGraphs[kit],rest)
		else
			local id,field=string.match(rest,"^(%w+)%.(.+)$")
			for _,t in Fighters[kit].Techniques do if t.Id==id then value=read(t,field) end end
		end
	end
	for _,node in (Trees[kit] or {Nodes={}}).Nodes do
		if active[node.Id] then
			for _,e in node.Effects or {} do
				if e[1]==path and type(e[3])=="number" then
					value=if e[2]=="set" then e[3] elseif e[2]=="add" then (value or 0)+e[3] else (value or 0)*e[3]
				end
			end
		end
	end
	return if type(value)=="number" then value else nil
end
-- (pure) 0.4482 « 0.45 », 6.0 « 6 », 1.8 « 1.8 ».
function S.plain(n:number,digits:number?):string
	local s=string.format("%."..(digits or 2).."f",n)
	if string.find(s,".",1,true) then s=string.gsub(string.gsub(s,"0+$",""),"%.$","") end
	return s
end
-- 1.18 « +18% »
local function rise(x:number):string return string.format("%+d%%",math.floor((x-1)*100+.5)) end
local SEALS={["tech.SixtyFourPalms.Seal"]=3.5} -- (what the fight has when the technique's table says nothing: Server/SkillBuilds)
local function numbersOf(kit,active,tech)
	local word=S.TECH[tech.Id] or {first={"Damage","Damage"}}
	local label,from,as=word.first[1],word.first[2],word.first[3]
	local value
	if type(from)=="number" then value=from
	else
		local path=if string.find(from,".",1,true) then from else "tech."..tech.Id.."."..from
		value=S.number(kit,active,path,SEALS[path])
	end
	local first=nil
	if value then
		first=if as=="rise" then rise(value) else (string.gsub(as or "%s","%%s",(S.plain(value))))
	end
	local cost=S.number(kit,active,word.cost or "tech."..tech.Id..".Cost",nil)
	local back=S.number(kit,active,"tech."..tech.Id..".Cooldown",nil)
	return {{label,first or "–"},{"Chakra",S.plain(cost or 0)},{"Back in",S.plain(back or 0,1).." s"}}
end
-- An awakening has none of these: how much faster, how much harder (or how much less it all costs, how much sooner it is back),
-- how much faster the chakra comes.
local function awakeNumbers(kit,active)
	local a=Fighters[kit].Awakening
	local function of(field) return S.number(kit,active,"def.Awakening."..field,a[field]) end
	local out={{"Speed",rise(of("Speed") or 1)}}
	if a.Damage then table.insert(out,{"Damage",rise(of("Damage"))}) elseif a.CostScale then table.insert(out,{"Jutsu cost",S.plain((of("CostScale") or 1)*100,0).."%"}) else table.insert(out,{"Back in","×"..S.plain(of("Cooldown") or 1)}) end
	table.insert(out,{"Chakra back","×"..S.plain(of("Regen") or 1)})
	return out
end
-- What his body is, with what he trained of it.
local function bodyNumbers(kit,active)
	local function of(field) return S.plain(S.number(kit,active,"def."..field) or 0) end
	return {{"Health",of("Health")},{"Chakra",of("Chakra")},{"Chakra back",of("ChakraRegen").."/s"}}
end
-- « 22 damage, 18 chakra, back in 6 s »; « Holds him 1 s, 16 chakra, back in 8 s ».
local BEFORE={Damage="%s damage",Chakra="%s chakra",Health="%s health",Clones="%s clones",["Each flame"]="%s damage a flame",["Each blade"]="%s damage a blade"}
function S.brief(numbers:{any}):string
	local out={}
	for _,n in numbers do
		-- (his awakening's are parts of what they were: « damage +12% »)
		local part=string.find(n[2],"[%+%-%%]") or string.find(n[2],"×",1,true)
		local as=if part then nil else BEFORE[n[1]]
		table.insert(out,if as then (string.gsub(as,"%%s",(string.gsub(n[2],"%%","%%%%")))) else low(n[1]).." "..n[2])
	end
	local t=table.concat(out,", ")
	return first(t)
end

-- ------------------------------------------------------------------ his seven scrolls
local function set(list) local out={};for _,id in list or {} do out[id]=true end;return out end
local WORDS={["a"]=true,["an"]=true,["and"]=true,["at"]=true,["for"]=true,["in"]=true,["into"]=true,["of"]=true,["on"]=true,["the"]=true,["to"]=true}
-- (« Learn the Water Dragon », « The Curse Mark »: what is learned, alone)
local function bare(name:string):string
	local s=string.gsub(string.gsub(name,"^Learn the ",""),"^The ","")
	return s
end
-- Which scroll a node is on: a technique's id, "awaken", "style" or "body"; what makes it his is on none.
function S.of(kit:string,node:any):string?
	if node.Item=="Awakening" then return nil end
	local def=Fighters[kit]
	for _,t in def.Techniques do if node.Item==t.Id or (S.KEY[kit] or {})[t.Id]==node.Id then return nil end end
	local moved=(S.OF[kit] or {})[node.Id];if moved then return moved end
	if node.Kind=="stat" then return "body" end
	if node.Kind=="awakening" then return "awaken" end
	for _,e in node.Effects or {} do
		local id=string.match(e[1],"^tech%.(%w+)")
		if id then return id end
	end
	return "style"
end
local function points(n:number):string return n..(if n==1 then " point" else " points") end
S.points=points
-- What is written at a line's end.
local function right(kit,node,status,unlocked)
	if status=="active" then return "On" elseif status=="off" then return "Off" end
	if status=="tier" then return "Level "..Masters.levelFor(TreeTiers.need(node)) end
	if status=="locked" then
		for _,id in node.Requires or {} do if not unlocked[id] then local other=TreeView.node(kit,id);return "First "..(if other then bare(other.Name) else id) end end
		local any=node.RequiresAny and TreeView.node(kit,node.RequiresAny[1])
		return "First "..(if any then bare(any.Name) else "another")
	end
	return points(node.Cost)
end
local function lineOf(kit,state,node,unlocked)
	local status=TreeView.status(kit,state,node)
	local other=nil
	if node.Exclusive then for _,n in Trees[kit].Nodes do if n.Exclusive==node.Exclusive and n.Id~=node.Id then other=other or n.Name end end end
	return {id=node.Id,name=node.Name,short=(S.SHORT[kit] or {})[node.Id] or "",status=status,cost=node.Cost,right=right(kit,node,status,unlocked),other=other,tier=TreeTiers.of(node)}
end
local GROUP={active=1,off=1,learn=2,short=2,tier=3,locked=3}
function S.wall(kit:string,state:any,kept:{[string]:{string}}?):any?
	local tree,def=Trees[kit],Fighters[kit]
	if not tree or not def then return nil end
	local unlocked,active=set(state and state.unlocked),set(state and state.active)
	local rolls,by={},{}
	local function add(roll) roll.lines={};table.insert(rolls,roll);by[roll.key]=roll end
	local function own(roll,node)
		if node then
			roll.node=node.Id;roll.status=TreeView.status(kit,state,node);roll.cost=node.Cost
			if roll.status=="tier" or roll.status=="locked" then roll.need=right(kit,node,roll.status,unlocked) end
		else roll.status="own" end
		return roll
	end
	local nodes={}
	for _,n in tree.Nodes do nodes[n.Item or ""]=nodes[n.Item or ""] or n end
	for i,t in def.Techniques do
		local word=S.TECH[t.Id] or {what=""}
		local key=(S.KEY[kit] or {})[t.Id]
		local node=if key then TreeView.node(kit,key) else nodes[t.Id]
		add(own({key=t.Id,kind="tech",tech=t.Id,slot=i,name=word.name or t.CardName or t.Name,what=word.what,numbers=numbersOf(kit,active,t)},node))
	end
	local a=S.AWAKE[kit] or {name="Awakening",what=""}
	add(own({key="awaken",kind="awaken",icon="aura",name=a.name,what=a.what,numbers=awakeNumbers(kit,active)},nodes.Awakening))
	add({key="style",kind="style",sign="strike",name="The style",what=S.STYLE[kit] or "",status="own"})
	add({key="body",kind="body",icon="top",name="The body",what=S.BODY,status="own",numbers=bodyNumbers(kit,active)})
	for i,node in tree.Nodes do
		local roll=by[S.of(kit,node) or ""]
		if roll then local l=lineOf(kit,state,node,unlocked);l.at=i;table.insert(roll.lines,l) end
	end
	for _,roll in rolls do
		local stay=kept and kept[roll.key]
		table.sort(roll.lines,function(p,q)
			if stay then local a,b=table.find(stay,p.id) or 99,table.find(stay,q.id) or 99;if a~=b then return a<b end end
			local a,b=GROUP[p.status],GROUP[q.status]
			if a~=b then return a<b end
			-- (his own as the tree tells them, what goes together together; the others, the nearest first)
			if a>1 and p.tier~=q.tier then return p.tier<q.tier end
			return p.at<q.at
		end)
		roll.have=0;for _,l in roll.lines do if l.status=="active" or l.status=="off" then roll.have+=1 end end
	end
	return {kit=kit,level=Masters.level(state and state.mastery or 0),free=state and state.free or 0,rolls=rolls}
end
-- His own fighters, in the masters' order.
function S.next(kits:any,kit:string):string?
	local mine={}
	for _,id in Masters.Kits do if kits and kits.owned and kits.owned[id] and Trees[id] then table.insert(mine,id) end end
	if #mine<2 then return nil end
	return mine[(table.find(mine,kit) or 0)%#mine+1]
end
-- Whether the scroll is open to him: his, or its price is on it.
function S.lit(roll:any):boolean return roll.status~="tier" and roll.status~="locked" end
function S.his(roll:any):boolean return roll.status=="own" or roll.status=="active" or roll.status=="off" end

-- What the red says and does for `q` (a line, a technique not his yet, an art); `free`: what he has to spend.
function S.act(q:any,free:number):any?
	if q.status=="learn" then return {kind="learn",words="Learn it, "..points(q.cost)} end
	if q.status=="short" then local n=q.cost-(free or 0);return {kind="short",words=n.." more "..(if n==1 then "point" else "points")} end
	if q.status=="off" then return {kind="on",words="Turn it on"} end
	if q.status=="active" then return {kind="off",words="Turn it off"} end
	return nil
end
-- Where the page opens: what he can learn now, a technique before an improvement (of one that is his: the others wait for
-- it); else the first he has not finished.
function S.opens(wall:any):number
	for i,r in wall.rolls do if r.status=="learn" then return i end end
	for i,r in wall.rolls do if S.his(r) then for _,l in r.lines do if l.status=="learn" then return i end end end end
	for i,r in wall.rolls do if S.lit(r) and (not S.his(r) or r.have<#r.lines) then return i end end
	return 1
end
function S.line(roll:any):number
	for i,l in roll.lines do if l.status=="learn" then return i end end
	return if #roll.lines>0 then 1 else 0
end

-- ------------------------------------------------------------------ his own arts
S.ARTS={
	NatureFire={sign="fire",name="Fire",color="#C9572F"},NatureWind={sign="wind",name="Wind",color="#5E8F7E"},NatureLightning={sign="lightning",name="Lightning",color="#6A62B8"},
	NatureEarth={sign="earth",name="Earth",color="#8A6440"},NatureWater={sign="water",name="Water",color="#3F78B4"},
	InfusedKunai={sign="kunai"},InfusedBlade={sign="strike"},ElementMastery={icon="aura"},WallRunner={sign="run"},CloudStep={sign="jump"},QuickRise={sign="dash"},ExplosiveTag={sign="heavy"},SmokeBomb={sign="sub"},
}
local function title(name:string):string
	return (string.gsub(low(name),"%S+",function(w) return if WORDS[w] then w else first(w) end))
end
-- `view`: Shared/NinjaTree.view's.
function S.arts(view:any):any
	local NinjaTree=require(script.Parent.NinjaTree)
	local out={free=view and view.free or 0,natures={},arts={}}
	for _,n in view and view.nodes or {} do
		local word=S.ARTS[n.id] or {sign="techniques"}
		local node=NinjaTree.ById[n.id] or {}
		local status=if n.state=="active" then "active" elseif n.state=="learned" then "off" elseif n.state=="open" then "learn" else "locked"
		local need=nil
		if status=="locked" then
			-- (his points only are missing: its price, as on a scroll; else what comes first)
			local tier=NinjaTree.TierNeed[n.tier] or 0
			if (view.points or 0)<tier then need="Opens at "..tier.." ninja points"
			elseif node.NeedsNature and not view.nature then need="First a nature"
			else
				for _,id in node.Requires or {} do
					local has=false;for _,m in view.nodes do if m.id==id and (m.state=="active" or m.state=="learned") then has=true end end
					if not has then need="First "..title(NinjaTree.ById[id].Name) end
				end
				if not need then status="short" end
			end
		end
		table.insert(if n.nature then out.natures else out.arts,{id=n.id,name=word.name or title(n.name),sign=word.sign,icon=word.icon,color=word.color,what=n.shows,status=status,cost=n.cost,need=need,nature=n.nature})
	end
	return out
end
function S.artOpens(arts:any):(string,number)
	for i,a in arts.arts do if a.status=="learn" then return "arts",i end end
	for i,a in arts.natures do if a.status=="active" then return "natures",i end end
	return "natures",math.min(3,#arts.natures)
end
return S
