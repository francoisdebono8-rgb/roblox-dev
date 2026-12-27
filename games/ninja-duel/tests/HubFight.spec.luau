-- His kit in the street (26/11, passe 3, DEC-055, HUB-002; François : « qu'on
-- puisse utiliser nos attaques et tout quand on se balade, ça y est pas » ;
-- his choice: the first blow on a player is a challenge, the riposte starts
-- the duel). Headless: the rules, the moves on the walker's body (its kit's
-- clips) for himself and for the others; the blows landing in the village
-- are a Studio check.
local H=require("./Harness")
local fs=require("@lune/fs")
local roblox=require("@lune/roblox")
local CFrame,Vector3=roblox.CFrame,roblox.Vector3
local Instance,Enum=roblox.Instance,roblox.Enum
H.envBase.Instance=H.envBase.Instance or roblox.Instance
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local Rules=H.load("Shared/HubFight")
local Authored=H.load("Client/AuthoredMotion")
local Body=H.load("Client/HubBody")
local BetaRoster=H.load("Shared/BetaRoster")

test("every move is a clip of every kit, on the walker's body",function()
	for _,kit in BetaRoster do
		for name,spec in Rules.Moves do
			assert(Body.clipName(Authored,kit,spec.clip),kit..": no clip for "..name.." ("..spec.clip..")")
		end
	end
	-- a blow has its contact inside its clip
	for name,spec in Rules.Moves do
		if spec.contact then
			local length=Authored.length(Body.clipName(Authored,"Lion",spec.clip))
			assert(spec.contact<length,name..": the blow lands after its clip ("..spec.contact.." / "..length..")")
		end
	end
end)

test("the light chain: 1, 2, 3, then again; a pause starts it over",function()
	assert(Rules.chain(nil,nil,5)==1)
	assert(Rules.chain(1,5,5.3)==2 and Rules.chain(2,5.3,5.6)==3 and Rules.chain(3,5.6,5.9)==1,"the chain")
	assert(Rules.chain(2,5,5+Rules.CHAIN+.01)==1,"a pause")
	assert(Rules.chain(3,5,5.4,4)==4 and Rules.chain(4,5,5.4,4)==1 and Rules.chain(4,5,5.4,5)==5,"as long as his string")
	assert(Rules.chain(1,5,5.9,4,.5)==2,"a long blow leaves him the same time after it")
end)

-- (25/12, François: « que les animations soient revisitées pour s'adapter vraiment à ce rythme »)
test("in the street, his kit's own string: its blows in its order, each at its clip's own time",function()
	local Fighters=H.load("Shared/Fighters")
	local Attacks=H.load("Shared/Attacks")
	for _,kit in BetaRoster do
		local def=Fighters[kit]
		local order=Rules.string(def)
		assert(#order==(def.StringLength or 4) and order[1]=="Light1" and order[#order]=="Light3",kit..": "..table.concat(order," "))
		for _,move in order do
			local spec=Rules.blow(move,def)
			local p=def.AttackProfile[move] or {}
			local startup,active=Attacks[move].startup*(p.startup or 1),Attacks[move].active*(p.active or 1)
			assert(math.abs(spec.contact-startup)<1e-6 and math.abs(spec.hold-startup-active)<1e-6,kit.." "..move..": not the duel's timing")
			local clip=Authored.clip(Body.clipName(Authored,kit,spec.clip))
			assert(math.abs(clip.markers.contact-spec.contact)<.0125,string.format("%s %s: the fist is there at %.3f, the blow lands at %.3f",kit,move,clip.markers.contact,spec.contact))
		end
	end
	assert(Rules.blow("Heavy",Fighters.Lion)==Rules.Moves.Heavy and Rules.blow("Light1",nil)==Rules.Moves.Light1,"the others are untouched")
end)

test("the server grants a move at its pace, never a flood",function()
	local last={}
	assert(Rules.grant(last,"Light1",1))
	assert(not Rules.grant(last,"Light1",1.05),"the same blow again too soon")
	assert(Rules.grant(last,"Light2",1.06),"the next of the chain")
	assert(not Rules.grant(last,"Nope",2),"an unknown move")
	local n=0
	for i=0,40 do if Rules.grant(last,if i%2==0 then "Dodge" else "Guard",10+i*.02) then n+=1 end end
	assert(n<=Rules.RATE,"a flood: "..n)
end)

test("the challenge by a blow: struck, a riposte within the window starts the duel",function()
	local challenges,cooldowns={},{}
	assert(Rules.answer(challenges,cooldowns,1,2,10)=="challenge","the first blow")
	challenges[2]={from=1,at=10}
	assert(Rules.answer(challenges,cooldowns,2,1,12)=="accept","his riposte")
	assert(Rules.answer(challenges,cooldowns,2,1,10+Rules.CHALLENGE_WINDOW+1)=="challenge","too late: a new challenge")
	cooldowns[Rules.pairKey(1,2)]=20
	assert(Rules.answer({},cooldowns,1,2,25)=="wait","the same two, too soon")
	assert(Rules.answer({},cooldowns,1,2,20+Rules.CHALLENGE_COOLDOWN+1)=="challenge")
	assert(Rules.pairKey(5,3)==Rules.pairKey(3,5))
	-- (18/12, DEC-056, JOUEUR-006) one window: the card on his screen and the
	-- street invite live as long as the hit back; a no clears the hit back
	local Mark=H.load("Client/ChallengeMark")
	local Lobby=H.load("Server/Lobby")
	assert(Mark.WINDOW==Rules.CHALLENGE_WINDOW and Lobby.quickLife()==Rules.CHALLENGE_WINDOW,"two windows")
	local HubFight=H.load("Server/HubFight")
	HubFight.challenges[2]={from=1,at=10}
	Lobby.forgetStreet(1,2)
	assert(HubFight.challenges[2]==nil,"a refused challenge still waits for a hit back")
	assert(Rules.answer(HubFight.challenges,{},2,1,12)=="challenge","his blow after a no started the duel")
end)

test("the blow's box is in front of him",function()
	local cf,size=Rules.box(CFrame.new(0,3,0),Rules.Moves.Heavy)
	assert(cf.Position.Z<-1 and math.abs(cf.Position.X)<1e-6,"in front (−Z)")
	assert(math.abs(size.Z-Rules.Moves.Heavy.reach)<1e-4,"as deep as the reach")
end)

test("his body plays the move over the walk; the guard holds; the others see it once",function()
	local b=Body.new(Authored);b.kit="Leaf"
	local c=Body.choose(b,{now=10.1,dt=1/60,speed=12,vy=0,grounded=true,kit="Leaf",act="Light2",actAt=10})
	assert(c.move=="Light2" and math.abs(c.t-.1)<1e-6,"the blow while walking")
	c=Body.choose(b,{now=15,dt=1/60,speed=12,vy=0,grounded=true,kit="Leaf",act="Light2",actAt=10})
	assert(c.move=="Walk.F","the blow played through: the walk again")
	c=Body.choose(b,{now=15,dt=1/60,speed=0,vy=0,grounded=true,kit="Leaf",act="Guard",actAt=nil})
	assert(c.move=="Guard","the guard held")
	c=Body.choose(b,{now=15.2,dt=1/60,speed=0,vy=-10,grounded=false,kit="Leaf",act="Air1",actAt=15})
	assert(c.move=="Air1","the air strike")
	local w={}
	local f=Body.crowdFacts(w,1,1/60,Vector3.zero,true,"none",1,"Leaf",nil,0,"Heavy",4)
	assert(f.act==nil,"what he did before this screen saw him is not replayed")
	f=Body.crowdFacts(w,2,1/60,Vector3.zero,true,"none",1,"Leaf",nil,0,"Heavy",5)
	assert(f.act=="Heavy" and f.actAt==2,"his heavy blow, seen")
	f=Body.crowdFacts(w,2.1,1/60,Vector3.zero,true,"none",1,"Leaf",nil,0,"Heavy",5)
	assert(f.actAt==2,"seen once")
	f=Body.crowdFacts(w,3,1/60,Vector3.zero,true,"none",1,"Leaf",nil,0,"Dodge",6)
	assert(f.act=="Dash.F","his dash, its clip")
end)

test("the server takes the moves on its own remote, and starts with the game",function()
	local server=fs.readFile("src/Server/HubFight.luau")
	assert(string.find(server,'remote.Name="HubAct"',1,true) and string.find(server,'impactRemote.Name="HubImpact"',1,true),"the remotes")
	assert(string.find(server,"if not walking(player) then return false end",1,true),"only a walker in the village")
	assert(string.find(server,'intro=="fight" or intro=="create"',1,true),"not in the bandit's fight nor at the gate's card")
	local main=fs.readFile("src/Server/Main.server.luau")
	assert(string.find(main,"require(script.Parent.HubFight).start(matches)",1,true),"not started")
	local move=fs.readFile("src/Client/HubMove.luau")
	assert(string.find(move,"HubFightClient",1,true),"the walk does not step the street's fight")
end)

-- (26/11, seen in the game: after the gate's card the walker had no joint to
-- pose, Roblox's walk showed and the blows did not) the joints looked for again
test("a rebuilt or half-built character gets its joints back",function()
	local body=fs.readFile("src/Client/HubBody.luau")
	assert(string.find(body,"if not any or not self.j[any].Parent then self.j=joints(character) end",1,true),"the joints are not looked for again")
end)

test("a blow turns to the body or dummy right there, not past it",function()
	local from=Vector3.new(0,3,0)
	local look=Vector3.new(-.87,0,-.49)
	local dummy=Vector3.new(0,4,-4.2)
	local dir=Rules.aim(from,look,{dummy})
	assert(dir and dir.Z<-.99,"the dummy 60 degrees off his look: "..tostring(dir))
	-- behind him or too far: where he looks
	local away=Rules.aim(from,look,{Vector3.new(0,3,6),Vector3.new(-20,3,-11)})
	assert(away and math.abs(away.X-look.Unit.X)<1e-3,"turned to something out of reach")
	-- the nearest of two
	local near=Rules.aim(from,Vector3.new(0,0,-1),{Vector3.new(1,3,-6),Vector3.new(-1,3,-3)})
	assert(near.X<0,"not the nearest")
	assert(Rules.aim(from,Vector3.new(0,-1,0),{})==nil,"looking straight down")
end)

test("the facing sent with a blow: a flat unit vector or nothing",function()
	local Server=H.load("Server/HubFight")
	local f=Server.facing(Vector3.new(0,.3,-1))
	assert(f and math.abs(f.Magnitude-1)<1e-6 and f.Y==0,"a facing not flattened")
	assert(Server.facing(Vector3.new(0,0,0))==nil and Server.facing(Vector3.new(50,0,0))==nil and Server.facing("north")==nil,"a forged facing")
	assert(Server.facing(Vector3.new(0/0,0,1))==nil,"NaN")
	assert(string.find(fs.readFile("src/Client/HubFightClient.luau"),"FireServer(move,root.CFrame.LookVector,step)",1,true),"the client does not send its turn and its step")
end)

-- (26/11, passe 3, seen in the game: the walk's lens inside a green wooden
-- prop) what may fade between his head and the lens
test("the walk's lens: a prop in its way fades; his body, the ground, a walker never",function()
	local Sight=H.load("Client/HubSight")
	local character={}
	local function part(name,opts)
		opts=opts or {}
		return {Name=name,IsA=function(_,c) return c=="BasePart" end,
			IsDescendantOf=function(_,x) return opts.mine and x==character end,
			FindFirstAncestorOfClass=function() return opts.model end}
	end
	assert(Sight.fades(part("StallRoof"),character),"a stall's roof stays opaque in the lens")
	assert(not Sight.fades(part("Head",{mine=true}),character),"his own head")
	assert(not Sight.fades(part("Ground"),character),"the ground")
	local walker={FindFirstChildOfClass=function(_,c) return if c=="Humanoid" then {} else nil end}
	assert(not Sight.fades(part("UpperTorso",{model=walker}),character),"another walker")
	assert(Sight.FADE>.5 and Sight.FADE<1,"the fade")
end)

-- (27/11, the OUTILLEUR at two clients) a player's body is found under Workspace
test("a blow finds the player's body right under Workspace (a Model itself), and a rig in a model",function()
	local Server=H.load("Server/HubFight")
	local function node(classes,parent) return {Parent=parent,IsA=function(_,c) return classes[c]==true end} end
	local ws=node({Model=true,WorldRoot=true},nil)
	local character=node({Model=true},ws)
	local part={FindFirstAncestorOfClass=function(_,c) return if c=="Model" then character else nil end}
	assert(Server.modelOf(part)==character,"the character climbed to Workspace")
	-- a piece of a rig inside a larger model: the outer model
	local outer=node({Model=true},ws)
	local inner=node({Model=true},outer)
	local piece={FindFirstAncestorOfClass=function() return inner end}
	assert(Server.modelOf(piece)==outer,"not the outer model")
end)

-- (27/11, the OUTILLEUR's kit bench) a kit's strike is its own before anyone else's
test("no kit borrows another's strike in the street while it has one of its own",function()
	for _,kit in BetaRoster do
		for name,spec in Rules.Moves do
			local clip=Body.clipName(Authored,kit,spec.clip)
			if spec.kind=="Light" or spec.kind=="Heavy" then
				local owner=string.match(clip,"^([^.]+)%.")
				local family=Body.family(kit)
				assert(owner==kit or table.find(family,owner),kit.." "..name.." plays "..clip.." (another kit's)")
			end
		end
	end
	assert(Body.clipName(Authored,"Sand","Heavy")~="Lion.Heavy","Gaara's heavy is still Sasuke's kick")
end)

-- (19/12, passe 5) the dash: on the ground within its gap, in the air once
-- until he lands (Ninja Time's dash), so the leap is the way across
test("the dash: on the ground each time, in the air once until he lands",function()
	local Fight=H.load("Client/HubFightClient")
	local f={}
	assert(Fight.dashAllowed(f,false) and Fight.dashAllowed(f,false),"on the ground")
	assert(Fight.dashAllowed(f,true),"the first in the air")
	assert(not Fight.dashAllowed(f,true),"a second dash in the air")
	assert(Fight.dashAllowed(f,false),"on the ground after")
	f.airDashUsed=false
	assert(Fight.dashAllowed(f,true),"given back on landing")
end)

-- (19/12, passe commune 5, DEC-057, HUB-002; François: « le kit à tout
-- moment ») his kit's four techniques in the street, and his chakra
test("every kit's four techniques in the street: what each is, its reach, its cooldown, its price, its clips on his body",function()
	local Fighters=H.load("Shared/Fighters")
	local kinds={}
	for _,kit in BetaRoster do
		local def=Fighters[kit]
		local b=Body.new(Authored);b.kit=kit
		local function len(move)
			local name=Body.clipName(Authored,kit,move)
			return name and Authored.length(name) or 0
		end
		for i=1,4 do
			local spec=Rules.tech(def,i)
			assert(spec and spec.move=="Tech"..i and spec.id==def.Techniques[i].Id,kit.." "..i..": no technique")
			assert(spec.kind=="throw" or spec.kind=="dash" or spec.kind=="blast" or spec.kind=="self",kit.." "..spec.id..": "..tostring(spec.kind))
			kinds[spec.kind]=(kinds[spec.kind] or 0)+1
			assert(spec.gap>=Rules.TECH.CooldownMin and spec.gap<=Rules.TECH.CooldownMax and spec.cost>0,kit.." "..spec.id..": cooldown, price")
			assert(spec.contact>0 and spec.contact<1.1,kit.." "..spec.id..": its contact "..spec.contact)
			if spec.kind=="throw" then assert(spec.reach>=20 and spec.reach<=Rules.TECH.ThrowReach,kit.." "..spec.id..": its reach") end
			if spec.kind=="dash" then assert(spec.dash>=10 and spec.dash<=Rules.TECH.DashReach and spec.dashTime<=.3,kit.." "..spec.id..": its rush") end
			if spec.kind=="blast" then assert(spec.reach>=4.5 and spec.reach<=Rules.TECH.BlastReach,kit.." "..spec.id..": its reach") end
			-- his body plays something for it, and stops
			local move=Body.sequence(len,spec.moves,0)
			assert(move,kit.." "..spec.id..": no clip on his body")
			assert(Body.sequence(len,spec.moves,30)==nil,kit.." "..spec.id..": its clips never end")
		end
		assert(Rules.tech(def,5)==nil and Rules.tech(def,0)==nil,"a fifth technique (the ultimate stays the duel's)")
	end
	assert(kinds.throw and kinds.dash and kinds.blast and kinds.self,"the four kinds")
	-- the ones everyone knows
	local function kindOf(kit,id) for i=1,4 do local s2=Rules.tech(Fighters[kit],i) if s2.id==id then return s2.kind end end end
	assert(kindOf("Lion","FireBloom")=="throw" and kindOf("Lion","Chidori")=="dash","Sasuke's fireball, his Chidori")
	assert(kindOf("Legion","CloneRasengan")=="blast" and kindOf("Leaf","DynamicEntry")=="dash" and kindOf("Leaf","RemoveWeights")=="self","Naruto's Rasengan, Lee's entry, his weights")
	assert(kindOf("Flashstep","MarkedBlade")=="throw" and kindOf("Flashstep","Flashstep")=="dash","Minato's kunai, his flash")
end)

test("his chakra in the street: it comes back, faster charged; a technique is paid or refused; one at its cooldown",function()
	local pool={value=40,at=0}
	assert(math.abs(Rules.chakraAt(pool,2,100,8)-56)<1e-6,"it does not come back at its pace")
	pool.charging=true
	assert(math.abs(Rules.chakraAt(pool,3,100,8)-(56+8*Rules.CHARGE))<1e-6,"charged, not faster")
	assert(Rules.chakraAt(pool,60,100,8)==100,"over its pool")
	pool.charging=false
	assert(Rules.spend(pool,60,100,8,70) and math.abs(pool.value-30)<1e-6,"not paid")
	assert(not Rules.spend(pool,60,100,8,34) and pool.value==30,"paid without the chakra")
	-- one at its cooldown, granted by the same rule as the blows
	local spec=Rules.tech(H.load("Shared/Fighters").Lion,4)
	local last={}
	assert(Rules.grant(last,"Tech4",0,spec),"the first")
	assert(not Rules.grant(last,"Tech4",spec.gap-.1,spec),"again before its cooldown")
	assert(Rules.grant(last,"Tech4",spec.gap+.1,spec),"after it")
	-- the client: what its slot shows
	local Fight=H.load("Client/HubFightClient")
	local st=Fight.techState(spec,{Tech4=10},10+spec.gap/2,100)
	assert(not st.ready and math.abs(st.left-spec.gap/2)<1e-6 and st.paid,"its slot cooling")
	st=Fight.techState(spec,{},20,spec.cost-1)
	assert(not st.ready and not st.paid and st.left==0,"its slot without the chakra")
	assert(Fight.weightOf("tech",true)=="heavy" and Fight.weightOf("tech",false)=="medium","a technique's flash")
	assert(Fight.tint("Fire")~=Fight.tint(nil),"a fireball's flash is chakra blue")
end)

test("the server: the techniques and the charge on the same remote, for a walker only, paid by his kit's pool; the others see them",function()
	local server=fs.readFile("src/Server/HubFight.luau")
	assert(string.find(server,'if tech then return HubFight.technique(player,move,now,dir) end',1,true),"the techniques are not taken")
	assert(string.find(server,'if move=="ChargeOn" then return HubFight.charge(player,true,now) end',1,true),"the charge is not taken")
	local walkerFirst=string.find(server,"if not walking(player) then return false end",1,true)
	assert(walkerFirst and walkerFirst<string.find(server,'if tech then return HubFight.technique',1,true),"a technique before the walker's check")
	assert(string.find(server,"Rules.chakraAt(pool,now,pool.max,pool.regen)<spec.cost",1,true),"a technique not paid")
	local client=fs.readFile("src/Client/HubFightClient.luau")
	assert(string.find(client,"[Enum.KeyCode.One]=1",1,true) and string.find(client,"k==Enum.KeyCode.Z",1,true),"the keys")
	-- the others: his technique's clips by his kit, his charge
	local w={}
	Body.crowdFacts(w,1,1/60,Vector3.zero,true,"none",1,"Lion",nil,0,"Light1",1)
	local f=Body.crowdFacts(w,2,1/60,Vector3.zero,true,"none",1,"Lion",nil,0,"Tech4",2)
	assert(type(f.act)=="table" and f.actAt==2,"the others do not see his technique")
	f=Body.crowdFacts(w,3,1/60,Vector3.zero,true,"none",1,"Lion",nil,0,"Tech4",2,true)
	assert(f.act=="Charge","the others do not see him charge")
	local b=Body.new(Authored)
	local choice=Body.choose(b,{now=3,dt=1/60,kit="Lion",vy=0,grounded=true,speed=0,act="Charge"})
	assert(choice.move=="Awaken" or choice.move=="Guard","charging: "..tostring(choice.move))
	choice=Body.choose(b,{now=2.05,dt=1/60,kit="Lion",vy=0,grounded=true,speed=0,act=Rules.tech(H.load("Shared/Fighters").Lion,4).moves,actAt=2})
	assert(choice.move=="FireBloom.Channel","the fireball's channel: "..tostring(choice.move))
end)

-- (27/11, the OUTILLEUR's sounds and the crate's image) what a landed blow
-- sounds and looks like in the street
test("a street blow's sound and flash: the challenge is heard, a crate snaps like wood, no crater for a prop",function()
	local Fight=H.load("Client/HubFightClient")
	assert(Fight.soundOf("challenge",false)=="challenge","the challenge plays no sound of its own")
	assert(Fight.soundOf("worldbreak",true,"wood")=="wood","a crate does not snap like wood")
	assert(Fight.soundOf("worldbreak",true,"stone")=="stone","a stone lantern snaps like wood")
	assert(Fight.soundOf("wood",false,"wood")=="wood" and Fight.soundOf("hit",false)=="hit" and Fight.soundOf("hit",true)=="heavy","a blow's sound")
	for name,s in Fight.SOUNDS do
		assert(type(s.id)=="string" and s.id:match("^rbxassetid://%d+$") and s.volume>0 and s.volume<=1,"the sound "..name)
	end
	assert(Fight.SOUNDS.wood.id~="rbxassetid://9114221862","the crate's break is still a rock slide")
	assert(Fight.SOUNDS.challenge.id~="rbxassetid://9126284094","the challenge is still a whoosh")
	assert(Fight.weightOf("worldbreak",true)~="slam","a broken prop digs a crater in the ground under it")
	-- the server: a broken crate caves in low, its boards around it
	local WorldReaction=H.load("Server/WorldReaction")
	local stage=Instance.new("Folder")
	local c={match={folder=stage},now=0,pushImpact=function() end}
	local crate=Instance.new("Part");crate.Name="Crate";crate.Material=Enum.Material.WoodPlanks
	crate.Size=Vector3.new(5.2,5.2,5.2);crate.CFrame=CFrame.new(0,2.6,0);crate:SetAttribute("WorldBreakable",true);crate.Parent=stage
	local broken=false
	for _=1,8 do
		local r=WorldReaction.impact(c,{part=crate,position=crate.CFrame.Position,normal=Vector3.new(1,0,0),energy=60,contact="blunt",direction=Vector3.new(-1,0,0)})
		if r and r.broken then broken=true;break end
	end
	assert(broken,"the crate did not break")
	assert(crate.Size.Y<=1.2,"a broken crate still stands "..crate.Size.Y.." high")
	local boards=0
	for _,r in WorldReaction.state(c).rubble do
		local d=r.part
		if d.Name=="Rubble" and d.Size.Z>=d.Size.X*2.5 then boards+=1 end
	end
	assert(boards>=3,"few boards around the broken crate: "..boards)
end)

-- (27/11, OUTILLEUR passe 3: bodies stopped at the Plaza duel's edge with no
-- wall seen; the lens inside a tree's trunk) the street duel's edge is drawn,
-- and a tree drawn wider than its box fades for a lens crossing it
test("a street duel's edge is drawn on the ground and lights where a fighter presses; a wide tree fades for the lens",function()
	local Ring=H.load("Client/StreetRing")
	local o=Vector3.new(0,0,-2400)
	assert(Ring.wanted({phase="Duel",origin=o,site={key="Plaza",radius=36,street=true}}),"no ring for a street duel")
	assert(not Ring.wanted({phase="Duel",origin=o,site={key="Lane",radius=36}}),"a ring for a duel that is not in the street")
	assert(not Ring.wanted({phase="Result",origin=o,site={key="Plaza",radius=36,street=true}}),"a ring after the duel")
	local pts=Ring.points(o,36)
	assert(#pts==Ring.SEGMENTS,"segments")
	for _,p in pts do assert(math.abs((p.at-o).Magnitude-36)<1e-3,"a segment off the circle") end
	local edge=Vector3.new(35,0,-2400)
	local under=Ring.shade(Vector3.new(36,0,-2400),{edge},o,36)
	assert(under<.7 and Ring.shade(Vector3.new(36,0,-2400),{Vector3.new(36,0,-2400)},o,36)==Ring.LIT,"the edge does not light under a fighter pressing on it: "..under)
	-- (23/12) it dies away along the line, on each side of him
	local a=math.rad(8)
	local side=Ring.shade(o+Vector3.new(36*math.cos(a),0,36*math.sin(a)),{edge},o,36)
	assert(side>under and side<Ring.FAINT,"no fade along the line: "..side)
	assert(Ring.shade(Vector3.new(-36,0,-2400),{edge},o,36)==Ring.FAINT,"the far side lit")
	assert(Ring.shade(Vector3.new(36,0,-2400),{o},o,36)==Ring.FAINT,"lit with nobody near")
	local Camera=H.load("Client/Camera")
	local box=CFrame.new(10,5,0)
	assert(Camera.segmentBox(Vector3.new(0,5,0),Vector3.new(20,5,0),box,Vector3.new(4,10,4)),"a line through the trunk misses it")
	assert(Camera.segmentBox(Vector3.new(0,5,0),Vector3.new(10,5,0),box,Vector3.new(4,10,4)),"a lens inside the trunk misses it")
	assert(not Camera.segmentBox(Vector3.new(0,5,6),Vector3.new(20,5,6),box,Vector3.new(4,10,4)),"a line beside the trunk crosses it")
	assert(not Camera.segmentBox(Vector3.new(0,5,0),Vector3.new(7,5,0),box,Vector3.new(4,10,4)),"a line short of the trunk crosses it")
end)

-- (27/12) the duel on the hospital's terrace is fought between two lines of sheets, which stop no ray
test("the sheets of the hospital's terrace are seen through when they come between the lens and him",function()
	local HubDress=H.load("Client/HubDress")
	local Camera=H.load("Client/Camera")
	local before=HubDress.wide
	HubDress.wide={}
	local cloth={Name="hopital__uni_drap",CFrame=CFrame.new(-109,88,-3429),Position=Vector3.new(-109,88,-3429),Size=Vector3.new(30,7,15),Parent=true,
		IsA=function(_,c) return c=="BasePart" end}
	local village={FindFirstChild=function(_,n,deep) return if deep and n==cloth.Name then cloth else nil end}
	local hung={}
	local ok,err=pcall(function()
		assert(HubDress.cloths(village,hung)==1 and HubDress.cloths(village,hung)==0 and #HubDress.wide==1,"listed twice, or not at all")
		assert(HubDress.cloths({FindFirstChild=function() return nil end},{})==0,"a sheet out of nowhere")
		local faded={}
		Camera.fadeWide(Vector3.new(-108,86,-3429),Vector3.new(-108,90,-3412),faded)
		assert(faded[cloth],"he is behind the sheets")
		faded={}
		Camera.fadeWide(Vector3.new(-108,83,-3452),Vector3.new(-108,83,-3440),faded)
		assert(not faded[cloth],"seen through with nothing behind them")
	end)
	HubDress.wide=before
	assert(ok,tostring(err))
end)

-- (27/11, Studio) whoever waits in a place where a duel is fought steps out
test("a challenger or a thug waiting in a place where a duel is fought steps out of its ring",function()
	local ok,Matches=pcall(H.load,"Server/Matches")
	assert(ok,"Matches: "..tostring(Matches))
	local sites={{key="Plaza",origin=Vector3.new(0,0,-2387),radius=36.4}}
	assert(Matches.waitsIn(Vector3.new(0,3,-2387),sites),"the challenger in the middle stays")
	assert(Matches.waitsIn(Vector3.new(36.4,3,-2387),sites),"the thug on the edge stays")
	assert(not Matches.waitsIn(Vector3.new(60,3,-2387),sites),"one far off steps out")
	assert(not Matches.waitsIn(Vector3.new(0,3,-2387),{}),"one steps out with no duel")
end)

-- (25/12, François: « qu'on puisse déclencher un combat en patatant quelqu'un »)
test("a blow steps in on whoever it aims at, and the server allows for it",function()
	local light,dodge=Rules.Moves.Light1,Rules.Moves.Dodge
	assert(Rules.step(2.5,light)==nil,"a step when he is right there")
	assert(math.abs(Rules.step(9,light)-(9-Rules.STEP_TO))<1e-6,"the step of a blow from nine studs")
	assert(Rules.step(Rules.STEP_REACH+1,light)==nil and Rules.step(9,dodge)==nil,"a step across the street, or a dash's")
	local from=Vector3.new(0,3,0)
	local ahead=Vector3.new(0,0,-1)
	local dir,gap=Rules.aim(from,ahead,{Vector3.new(0,3,-10)},Rules.STEP_REACH)
	assert(dir.Z<-.99 and gap and math.abs(gap-10)<1e-6,"how far he is")
	local _,none=Rules.aim(from,ahead,{Vector3.new(0,3,-10)})
	assert(none==nil,"aimed past the reach of a blow that does not step")
	-- the server: the box goes as far as the step he says, held to what a blow may
	local Server=H.load("Server/HubFight")
	assert(Server.reach(light,nil,0)==light,"a blow standing still, unchanged")
	assert(math.abs(Server.reach(light,5,0).reach-(light.reach+5))<1e-6,"the step")
	assert(Server.reach(light,500,0).reach<=light.reach+Rules.STEP_REACH-Rules.STEP_TO+1e-6,"a forged step")
	assert(Server.reach(light,0/0,0)==light and Server.reach(light,"far",0)==light and Server.reach(light,-9,0)==light,"not a step")
	assert(Server.reach(light,nil,200).reach<=light.reach+2.5+1e-6 and light.reach==4.4,"how fast he runs, held; the table unchanged")
end)

test("a villager struck: he reels, turns away from the blow and runs; three blows and somebody comes",function()
	local Folk=H.load("Client/KonohaFolkFX")
	local route={a=Vector3.new(0,0,0),b=Vector3.new(60,0,0),start=0}
	local speed=6
	for _,t in {2,7,14,18} do
		local at,way,moving=Folk.at(route,t,speed)
		assert(moving,"he does not walk at "..t)
		local skip=Folk.turned(route,t,speed)
		local at2,way2,moving2=Folk.at(route,t+skip,speed)
		assert(moving2 and (at2-at).Magnitude<1e-3 and way2:Dot(way)<-.99,"he does not turn round where he is, at "..t)
	end
	assert(Folk.turned({a=Vector3.zero,b=Vector3.zero,still=Vector3.new(0,0,1),start=0},3,speed)==nil,"one who stands")
	local model=Instance.new("Model")
	local function someone(x) return {out=true,root={Position=Vector3.new(x,3,-3)},model=model,route=route} end
	local a,b=someone(0),someone(9)
	Folk.list={a,b};Folk.hits={}
	local cf,size=Rules.box(CFrame.new(0,3,0),Rules.Moves.Light1)
	local who,n=Folk.strike(cf,size,Vector3.new(0,3,0),100)
	assert(who==a and n==1 and a.struck and a.struck.dir.Z<-.99 and b.struck==nil,"the one in front of him")
	Folk.strike(cf,size,Vector3.new(0,3,0),101)
	local _,three=Folk.strike(cf,size,Vector3.new(0,3,0),102)
	assert(three>=Folk.STRUCK.HITS,"three blows: "..three)
	local _,later=Folk.strike(cf,size,Vector3.new(0,3,0),102+Folk.STRUCK.WINDOW+1)
	assert(later==1,"blows of long ago counted")
	assert(Folk.strike(CFrame.new(500,3,0),size,Vector3.new(500,3,0),200)==nil,"nobody there")
	Folk.list={};Folk.hits={}
end)

-- (25/12) he ran through the people who stand in the street
test("whoever stands in the street stops him, never under his feet nor around him",function()
	local Solid=H.load("Client/HubSolid")
	local who=Vector3.new(0,3,0)
	assert(Solid.stands(Vector3.new(4,4,0),who,false),"beside him")
	assert(not Solid.stands(Vector3.new(1,4,0),who,false),"a post put around him")
	assert(Solid.stands(Vector3.new(1.6,4,0),who,true),"a post that lets him in")
	assert(not Solid.stands(Vector3.new(0,8,0),who,true),"he stands on their heads")
	local list={}
	for i=1,9 do table.insert(list,{position=Vector3.new(i*4,3,0),n=i}) end
	local near=Solid.nearest(list,Vector3.new(0,3,0))
	assert(#near==Solid.MOST and near[1].n==1 and near[Solid.MOST].n==Solid.MOST,"the nearest ones")
	assert(#Solid.nearest(list,Vector3.new(500,3,0))==0,"far from them")
	-- a duelist and a master have no Humanoid: they are read by what the server marks
	for _,name in {"NinjaRival","NinjaMaster","NinjaChallenge","NinjaThug"} do assert(table.find(Solid.KINDS,name),name) end
	local move=fs.readFile("src/Client/HubMove.luau")
	assert(string.find(move,"crowd.step,crowd,os.clock(),root.Position",1,true) and string.find(move,"self.solid.rest,self.solid",1,true),"the walk does not know them")
end)

-- (25/12, seen in Studio: he walked into a master, was held a moment, and went through him.
-- The list of who stands there is read twice a second, and each reading took the post away.)
test("he leans on somebody for three seconds: never through him",function()
	local Solid=H.load("Client/HubSolid")
	local man={Position=Vector3.new(0,3,0),Parent=true,IsA=function() return true end}
	local model={IsA=function() return true end,FindFirstChild=function() return man end,
		GetAttribute=function(_,k) return if k=="NinjaMaster" then "Copycat" else nil end}
	local masters={GetChildren=function() return {model} end}
	local hub={FindFirstChild=function(_,n) return if n=="Masters" then masters else nil end}
	local before=H.workspace.FindFirstChild
	H.workspace.FindFirstChild=function(_,n) return if n=="NinjaDuelHub" then hub else nil end
	local s=Solid.new()
	function s:post(i) self.posts[i]=self.posts[i] or {Parent=true,CanCollide=false};return self.posts[i] end
	local x,closest=12,12
	for i=0,180 do
		s:step(i/60,Vector3.new(x,4,0))
		local stops=false
		for _,p in s.posts do if p.CanCollide then stops=true end end
		x-=20/60
		if stops then x=math.max(x,Solid.RADIUS+1) end -- (what the physics does with a post)
		closest=math.min(closest,x)
	end
	H.workspace.FindFirstChild=before
	assert(closest>=Solid.RADIUS+.99,"he went through him: "..closest)
	assert(#s.people==1,"the same man twice")
end)

-- (27/12) a master steps aside on each screen while his place is fought on (Server/Hub.stepOut): a blow there meets nobody
test("a blow in the street meets the master who stands there, not one who has stepped aside",function()
	local Server,Hub,Room=H.load("Server/HubFight"),H.load("Server/Hub"),H.load("Shared/Room")
	local world={Name="Workspace",IsA=function(_,c) return c=="Model" or c=="WorldRoot" end}
	local master={Name="Copycat",Parent=world,IsA=function(_,c) return c=="Model" end,GetAttribute=function(_,k) return if k=="NinjaMaster" then "Copycat" else nil end,FindFirstChildOfClass=function() return nil end}
	local chest={Name="UpperTorso",Position=Vector3.new(0,4,-3),CanCollide=false,Transparency=0,Parent=master,FindFirstAncestorOfClass=function() return master end}
	local root={Position=Vector3.new(0,3,0),CFrame=CFrame.new(0,3,0),AssemblyLinearVelocity=Vector3.new(0,0,0)}
	local character={Parent=world,FindFirstChild=function(_,n) return if n=="HumanoidRootPart" then root else nil end}
	local env=getfenv(Server.land)
	local people=H.envBase.game:GetService("Players")
	local was={box=Room.inBox,overlap=rawget(env,"OverlapParams"),who=people.GetPlayerFromCharacter,find=H.workspace.FindFirstChild}
	Room.inBox=function() return {chest} end;env.OverlapParams={new=function() return {} end}
	people.GetPlayerFromCharacter=function() return nil end
	H.workspace.FindFirstChild=function(_,n) return if n=="NinjaHubWorld" then {Name=n} else nil end
	local ok,err=pcall(function()
		local met=Server.land({UserId=1},character,"Light1",100);assert(met=="body" or met=="master","the master in front of him: "..tostring(met))
		Hub.outside.Copycat=true;met=Server.land({UserId=1},character,"Light1",101);assert(met~="body" and met~="master","he strikes one who is not there: "..tostring(met))
		Hub.outside.Copycat=nil;Hub.outside.Leaf=true;met=Server.land({UserId=1},character,"Light1",102);assert(met=="body" or met=="master","another one has stepped aside: "..tostring(met))
	end)
	Hub.outside.Copycat=nil;Hub.outside.Leaf=nil
	Room.inBox=was.box;env.OverlapParams=was.overlap;people.GetPlayerFromCharacter=was.who;H.workspace.FindFirstChild=was.find
	assert(ok,tostring(err))
end)

-- (25/12, François: « j'ai l'impression que les attaques 1, 2, 3, 4 ne marchent pas toutes »)
-- two of the four are shut in a duel until he learns them; in the street all four went off.
test("what a duel keeps shut on his kit, the street keeps shut too; learned, both open it",function()
	local Builds=H.load("Server/SkillBuilds")
	local Hub=H.load("Server/Hub")
	local Fight=H.load("Client/HubFightClient")
	local Fighters=H.load("Shared/Fighters")
	local Solo=H.load("Shared/Solo")
	for _,kit in BetaRoster do
		local def=Fighters[kit]
		-- a new player's kit in a duel: what its Techniques say
		local built=assert(Builds.build(kit,{},{budget=0,gated=true}))
		local inDuel={}
		for _,t in built.def.Techniques do if t.Locked then inDuel[t.Id]=true end end
		local list=Builds.shutTechs(kit,{})
		local n=0
		for _,id in list do n+=1;assert(inDuel[id],kit..": "..id.." shut in the street only") end
		for id in inDuel do assert(table.find(list,id),kit..": "..id.." shut in a duel only") end
		assert(n>=1,kit..": nothing to learn")
		-- as the server writes it on him
		local shut=Hub.shut({trees={[kit]={active={}}}},kit)
		assert(shut==table.concat(list,","),kit..": "..tostring(shut))
		assert(Rules.openTechs(def,shut)==4-n and Rules.openTechs(def,nil)==4,kit..": the count of what he can use")
		for i=1,4 do
			local spec=Rules.tech(def,i)
			local state=Fight.techState(spec,{},0,100,Rules.isShut(shut,spec.id))
			assert((state.locked==true)==(inDuel[spec.id]==true),kit.." "..spec.id..": its seal")
			assert(state.ready==(inDuel[spec.id]~=true),kit.." "..spec.id..": ready")
		end
		-- every node of its objects learned: the whole kit
		local all={}
		for _,item in Builds.items(kit) do table.insert(all,item.id) end
		assert(#Builds.shutTechs(kit,all)==0 and Hub.shut({trees={[kit]={active=all}}},kit)==nil,kit..": learned, still shut")
	end
	-- no profile, no tree: the whole kit, as in a duel
	assert(Hub.shut(nil,"Lion")==nil and Hub.shut({},"Lion")==nil and Hub.shut({trees={}},"Lion")==nil,"no tree")
	-- an id that is only a piece of another is not it
	assert(Rules.isShut("WireTrap,Chidori","Chidori") and not Rules.isShut("WireTrap,Chidori","Wire") and not Rules.isShut(nil,"Chidori"),"the ids")
	assert(Fight.shutWord("LEVEL 6")=="Level 6 opens it on your tree" and Fight.shutWord("ON YOUR TREE")=="Learn it on your tree" and Fight.shutWord(nil)=="Learn it on your tree","the word")
	-- the training post asks for what he has: two techniques learned, two landed
	local d,what=Solo.drillHit(nil,"Leaf","Tech1",0,2)
	assert(what=="start" and d.count==1)
	d,what=Solo.drillHit(d,"Leaf","Tech1",1,2);assert(what=="again","the same twice")
	d,what=Solo.drillHit(d,"Leaf","Tech4",2,2);assert(what=="done" and d==nil,"his two are not the drill: "..tostring(what))
	-- the server refuses it, whatever his screen says
	local server=fs.readFile("src/Server/HubFight.luau")
	assert(string.find(server,'Rules.isShut(player:GetAttribute("NinjaShut"),spec.id)',1,true),"the server lets it go")
end)

print(string.format("NinjaDuel his kit in the street (26/11): %d PASS",passed))
