-- The people of Konoha (22/11, étape 3 ANIMATEUR, DEC-047; François: « les rues ne sont pas
-- animées »). A Part I street is never empty: villagers walk its length and back, stop, look
-- about; a few stand at Ichiraku's counter and at the market's stalls. On this screen only:
-- each is the duel's own rig built here (Server/World.rig's parts and joints, so the
-- ANIMATEUR's clips play on it), dressed in the wardrobe's modelled pieces (Client/OutfitDress
-- templates: tunics, haori, gi, hakama, the hair styles) in plain village colours, walking
-- with the kits' authored walk (Client/AuthoredMotion "<kit>.Walk.F"), standing with their
-- idle. Never solid, never queried: a fight or a walker goes through them. Only the ones near
-- the camera move (the others wait where they are).
local RunService=game:GetService("RunService")

local Folk={}
Folk.WALKERS=26
Folk.ROUND_WALKERS=40   -- (23/12) in the round village, three times wider
Folk.NEAR=260           -- studs from the camera within which they move
Folk.AWAY=1200          -- studs from the village beyond which it stops (the arena is 2 400 away)
-- studs a second (base units x HubMap.Scale); (19/12) the village grew, the
-- bodies did not: their pace stays a walk's (divided by HubMap.Grow)
Folk.SPEED=5.2
local C=Color3.fromRGB

-- Plain village colours (no prodigy's colour): cloth, then trim.
Folk.CLOTH={C(92,104,132),C(132,92,70),C(110,124,92),C(170,150,120),C(70,76,96),C(150,72,64),C(196,184,160),C(84,110,120),C(120,96,130)}
Folk.SKIN={C(240,204,170),C(226,184,146),C(204,156,118),C(176,128,96),C(246,214,186)}
Folk.HAIR={C(30,28,32),C(60,44,36),C(96,70,48),C(40,36,44),C(140,120,96),C(176,176,180)}
Folk.TOPS={"Tunic","Haori","Gi","Turtleneck","SashTop","Tunic","ChuninVest"}
Folk.BOTTOMS={"Pants","Hakama","WrapSkirt","Pants","LongShorts"}
Folk.HAIRS={"HairBowl","HairLong","HairBuns","HairHighTail","HairSwept","HairBob","HairHime","HairShort","HairPony",false}
Folk.KITS={"Leaf","Legion","Lion","Copycat","GentleFist","Sand"}

-- A tiny deterministic rng (the same village for everyone, every time).
function Folk.rng(seed)
	local s=seed%2147483647
	if s<=0 then s+=2147483646 end
	return function(a,b)
		s=s*16807%2147483647
		local u=(s-1)/2147483646
		if a==nil then return u end
		if b==nil then return 1+math.floor(u*a) end
		return a+math.floor(u*(b-a+1))
	end
end
local function pick(r,list) return list[r(#list)] end

-- ------------------------------------------------------------------ the rig (World.rig's)
local function part(model,name,size,cf,color)
	local p=Instance.new("Part")
	p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=Enum.Material.SmoothPlastic
	p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
	p.Anchored=false;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Massless=true;p.CastShadow=false
	p.Parent=model
	return p
end
function Folk.rig(skin,cloth,pants)
	local model=Instance.new("Model");model.Name="Villager"
	local cf=CFrame.new()
	local root=part(model,"HumanoidRootPart",Vector3.new(2,2,1),cf,cloth);root.Transparency=1;root.Anchored=true
	local function body(name,size,offset,tint) return part(model,name,size,cf*CFrame.new(offset),tint) end
	local lower=body("LowerTorso",Vector3.new(2,1,1),Vector3.new(0,0,0),cloth)
	local upper=body("UpperTorso",Vector3.new(2,1.4,1),Vector3.new(0,1.15,0),cloth)
	local head=body("Head",Vector3.new(1.5,1.5,1.5),Vector3.new(0,2.45,0),skin)
	local function joint(name,p0,p1,c0,c1)
		local m=Instance.new("Motor6D");m.Name=name;m.Part0=p0;m.Part1=p1;m.C0=CFrame.new(c0);m.C1=CFrame.new(c1);m.Parent=p0
		return m
	end
	joint("Root",root,lower,Vector3.zero,Vector3.zero)
	joint("Waist",lower,upper,Vector3.new(0,.65,0),Vector3.new(0,-.5,0))
	joint("Neck",upper,head,Vector3.new(0,.9,0),Vector3.new(0,-.55,0))
	for _,side in {-1,1} do
		local prefix=if side==-1 then "Left" else "Right"
		local armTop=body(prefix.."UpperArm",Vector3.new(.8,1.1,.8),Vector3.new(side*1.45,.72,0),cloth)
		local armLow=body(prefix.."LowerArm",Vector3.new(.76,.95,.76),Vector3.new(side*1.45,-.28,0),cloth)
		local hand=body(prefix.."Hand",Vector3.new(.72,.5,.72),Vector3.new(side*1.45,-1,0),skin)
		local legTop=body(prefix.."UpperLeg",Vector3.new(.85,1.1,.85),Vector3.new(side*.5,-.85,0),pants)
		local legLow=body(prefix.."LowerLeg",Vector3.new(.8,1.05,.8),Vector3.new(side*.5,-1.75,0),pants)
		local foot=body(prefix.."Foot",Vector3.new(.8,.42,1.15),Vector3.new(side*.5,-2.55,-.15),C(60,50,44))
		joint(prefix.."Shoulder",upper,armTop,Vector3.new(side*1.05,.45,0),Vector3.new(-side*.4,.5,0))
		joint(prefix.."Elbow",armTop,armLow,Vector3.new(0,-.55,0),Vector3.new(0,.45,0))
		joint(prefix.."Wrist",armLow,hand,Vector3.new(0,-.48,0),Vector3.new(0,.25,0))
		joint(prefix.."Hip",lower,legTop,Vector3.new(side*.5,-.55,0),Vector3.new(0,.5,0))
		joint(prefix.."Knee",legTop,legLow,Vector3.new(0,-.55,0),Vector3.new(0,.5,0))
		joint(prefix.."Ankle",legLow,foot,Vector3.new(0,-.5,0),Vector3.new(0,.2,.15))
	end
	local eyes=body("Eyes",Vector3.new(.85,.1,.05),Vector3.new(0,2.6,-.76),C(24,31,38))
	joint("EyeJoint",head,eyes,Vector3.new(0,.15,-.76),Vector3.zero)
	model.PrimaryPart=root
	return model
end

-- Dresses a rig in wardrobe models (OutfitDress templates), each slot in the given colour.
function Folk.dress(model,Dress,list,colors)
	local n=0
	-- fitting yields: every piece built first, then placed without a wait (Dress.wear)
	if Dress.fitted then
		for _,item in list do
			local name=if type(item)=="table" then item[1] else item
			local t=name and Dress.template(name)
			if t then
				for _,entry in t do
					local on=model:FindFirstChild(entry.on)
					if on and on:IsA("BasePart") then local _=Dress.fitted(entry,on) end
				end
			end
		end
	end
	for _,item in list do
		-- an item is its name, or {name, colours}: its own colours over the walker's
		local name,own=item,nil
		if type(item)=="table" then name,own=item[1],item[2] end
		local t=name and Dress.template(name)
		if t then
			for _,entry in t do
				local on=model:FindFirstChild(entry.on)
				if on and on:IsA("BasePart") then
					-- (18/12) fitted to the body's own shape when it can be read (Client/OutfitFit)
					local p=if Dress.fitted then Dress.fitted(entry,on) else nil
					local size,cf
					if not p then size,cf=Dress.place(on,entry.on,entry.part.Size,entry.o,model,entry.spec) end
					if p or size then
						if not p then p=entry.part:Clone();p.Size=size;p.CFrame=cf end
						p.Anchored=false;p.Massless=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
						p.Color=(own and own[entry.slot]) or colors[entry.slot] or colors.Cloth or p.Color
						p.Material=Dress.material(p.Material)
						local w=Instance.new("WeldConstraint");w.Part0=on;w.Part1=p;w.Parent=p
						p.Parent=model
						n+=1
					end
				end
			end
		end
	end
	return n
end

-- ------------------------------------------------------------------ where they go
-- Each walker: a street of the plan (Shared/KonohaLayout), a lane a quarter of its width
-- off its middle, from one end to the other and back. Pure: the headless test reads it.
function Folk.routes(Layout,origin,scale,count,seed)
	local r=Folk.rng(seed or 47)
	local streets={}
	for _,s in Layout.Streets do
		if (s.b-s.a).Magnitude>=40 and s.walk~=false then table.insert(streets,s) end
	end
	table.sort(streets,function(a,b) return a.id<b.id end)
	local out={}
	for k=1,count do
		local s=streets[(k-1)%#streets+1]
		local dir=(s.b-s.a).Unit
		local across=Vector2.new(-dir.Y,dir.X)*(s.width*.25)*(if r()<.5 then -1 else 1)
		local a,b=s.a+across+dir*4,s.b+across-dir*4
		local t0=r()
		table.insert(out,{
			a=origin+Vector3.new(a.X,0,a.Y)*scale,b=origin+Vector3.new(b.X,0,b.Y)*scale,
			start=t0,street=s.id,kit=Folk.KITS[(k-1)%#Folk.KITS+1],seed=k*7919,
		})
	end
	return out
end
-- (23/12, DEV, the playtest: villagers through the walls, in the ground to the
-- knees) The round village's walks (Shared/RoundVillage.Lanes, world studs):
-- the same routes as above, one per lane, the first ones first.
function Folk.lanes(list,count,seed)
	local r=Folk.rng(seed or 47)
	local out={}
	for k=1,math.min(count,#list) do
		local l=list[k]
		table.insert(out,{a=Vector3.new(l[1],0,l[2]),b=Vector3.new(l[3],0,l[4]),
			start=r(),street="lane"..k,kit=Folk.KITS[(k-1)%#Folk.KITS+1],seed=k*7919})
	end
	return out
end
-- (23/12) Those who stay in one place (Shared/RoundVillage.Residents:
-- {x, z, dx, dz}): a route of no length, facing the way given.
function Folk.residents(list,seed)
	local r=Folk.rng(seed or 91)
	local out={}
	for k,l in list or {} do
		local p=Vector3.new(l[1],0,l[2])
		table.insert(out,{a=p,b=p,still=Vector3.new(l[3],0,l[4]).Unit,start=r(),street="stay"..k,kit=Folk.KITS[(k+2)%#Folk.KITS+1],seed=k*6421+13})
	end
	return out
end
-- (25/12, François : « emmenés de l'académie ») A class out of the academy: every
-- `every`-th walker becomes the class master (look V20) and four pupils follow him two by
-- two on his own street, a little behind and to his sides. Pure.
Folk.CLASS={every=9,lag={1.1,1.1,2.1,2.1},side={-1.3,1.3,-1.3,1.3},pupils={"V21","V21a","V21b","V21c"}}
function Folk.classes(routes)
	local C=Folk.CLASS
	local out={}
	for k,route in routes do
		table.insert(out,route)
		if not route.still and k%C.every==0 then
			route.look="V20"
			local d=route.b-route.a
			if d.Magnitude>1 then
				local u=d.Unit
				local across=Vector3.new(-u.Z,0,u.X)
				for i=1,#C.lag do
					table.insert(out,{a=route.a+across*C.side[i],b=route.b+across*C.side[i],start=route.start,lag=C.lag[i],
						street=route.street,kit=route.kit,seed=route.seed+i*131,look=C.pupils[i]})
				end
			end
		end
	end
	return out
end
-- (pure) A fighter this near sends a passer-by back: he stops this far from
-- him and watches (the ring holds the fighters, not the lens nor the blows).
Folk.CLEAR=15
function Folk.giveWay(at,fighters)
	local out,face=at,nil
	for _,p in fighters do
		local off=Vector3.new(out.X-p.X,0,out.Z-p.Z)
		if off.Magnitude<Folk.CLEAR then
			local dir=if off.Magnitude>.1 then off.Unit else Vector3.new(1,0,0)
			out=Vector3.new(p.X,at.Y,p.Z)+dir*Folk.CLEAR
			face=-dir
		end
	end
	return if face then out else nil,face
end
-- (26/11, the CM: « des passants traversent le duel de rue ») A walker whose
-- way crosses a street duel's ring (Server/Hub.duelRings: its Centre, its
-- Radius) stops at its edge and watches the fight: the place on the edge, the
-- way to the centre. `rings` = {{centre, radius}}; nil when he is clear.
Folk.MARGIN=2.5
function Folk.watch(at,rings)
	for _,ring in rings do
		local off=Vector3.new(at.X-ring.centre.X,0,at.Z-ring.centre.Z)
		if off.Magnitude<ring.radius+Folk.MARGIN then
			local out=if off.Magnitude>.1 then off.Unit else Vector3.new(1,0,0)
			local edge=Vector3.new(ring.centre.X,at.Y,ring.centre.Z)+out*(ring.radius+Folk.MARGIN)
			return edge,-out
		end
	end
	return nil
end
-- Where a walker is at time t on his route: position, the way he faces, walking or not.
-- He walks a->b, waits 2.5 s, walks b->a, waits 3 s.
function Folk.at(route,t,speed)
	t-=route.lag or 0
	if route.still then return route.a,route.still,false end
	local len=(route.b-route.a).Magnitude
	local walk=len/speed
	local period=2*walk+5.5
	local u=(t+route.start*period)%period
	if u<walk then return route.a:Lerp(route.b,u/walk),(route.b-route.a).Unit,true end
	u-=walk
	if u<2.5 then return route.b,(route.a-route.b).Unit,false end
	u-=2.5
	if u<walk then return route.b:Lerp(route.a,u/walk),(route.a-route.b).Unit,true end
	return route.a,(route.b-route.a).Unit,false
end

-- ------------------------------------------------------------------ in the game
local MOTOR={Right="RightShoulder",Left="LeftShoulder"}
local function joints(model)
	local j={}
	for _,d in model:GetDescendants() do if d:IsA("Motor6D") then j[d.Name]=d end end
	return j
end
local function pose(j,p)
	if not p then return end
	for name,cf in p do
		local m=j[MOTOR[name] or name]
		if m then m.Transform=cf end
	end
end

-- the pose a part `k` of the way from `a` to `b`
local function between(a,b,k)
	if k<=.01 or not b then return a end
	if k>=.99 or not a then return b end
	local out={}
	for name,cf in a do out[name]=cf:Lerp(b[name] or CFrame.new(),k) end
	for name,cf in b do if a[name]==nil then out[name]=CFrame.new():Lerp(cf,k) end end
	return out
end

-- (27/11 late, François: « on reprend tout sur de nouvelles bonnes bases ») The village's own
-- people (Shared/FolkLooks: his sheets N04-N10), one at a time as each is finished: a real R15
-- body built by the server (ReplicatedStorage.NinjaDuel.FolkBodies), dressed with its set's
-- Blender pieces and its Blender face (Shared/OutfitMeshes.Catalog[set]). A share of the walkers
-- are them; the others stay the mixed villagers until their turn comes.
-- (25/12, ANIMATEUR) every passer-by is one of the village's modelled people (Shared/FolkLooks)
Folk.PEOPLE_SHARE=1
function Folk.setItems(OutfitMeshes,setId)
	local set=OutfitMeshes and OutfitMeshes.Catalog and OutfitMeshes.Catalog[setId]
	if type(set)~="table" or type(set.parts)~="table" then return nil end
	local out={}
	for _,part in set.parts do
		local own={}
		for slot,c in part.colors or {} do own[slot]=Color3.fromRGB(c[1],c[2],c[3]) end
		table.insert(out,{part.model,own})
	end
	return out
end
-- A body from its template: anchored at the root, no Humanoid (the joints are posed here);
-- `lift`, the root's height over the soles.
function Folk.person(template)
	local model=template:Clone()
	local hum=model:FindFirstChildOfClass("Humanoid")
	-- (26/12) layered clothes fit through the body's Humanoid: it stays, its state machine off
	if hum and template:GetAttribute("Layered") then
		pcall(function() hum.EvaluateStateMachine=false end)
		hum.PlatformStand=true
	elseif hum then hum:Destroy() end
	local root=model:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	model.PrimaryPart=root
	root.Anchored=true;root.Transparency=1
	local low
	for _,name in {"LeftFoot","RightFoot"} do
		local f=model:FindFirstChild(name)
		if f then local b=f.Position.Y-f.Size.Y/2;low=if low then math.min(low,b) else b end
	end
	local lift=template:GetAttribute("Lift")
	return model,(if type(lift)=="number" and lift>0 then lift elseif low then root.Position.Y-low else 3)
end

-- (23/12, seen in Studio on a street just loaded: cream bodies with nothing on walking about
-- while their clothes were being fitted) A passer-by waits out of sight, under the village
-- (Folk.WINGS), until he is dressed and his clothes are loaded; then `walker.out` lets the
-- walk take him. He waits in the world, not out of it: a weld made on a body that is not in
-- the world leaves the clothes behind. `dress()` puts them on and returns how many. `bare`:
-- his own parts are in cloth colours (Folk.rig), he may come out without them when they are
-- late or missing; a body of skin alone never does.
-- (01/01/2027, seen in Studio: for a minute and a half after he had come the forest's trees were plain balls, then they all changed in
-- front of him) `kit` (Client/MeshKit): what the street and the forest are made of is built first (AFTER s at most), then the clothes of
-- those who walk there, a few of them at a time: twenty-four looks of twenty pieces were all built together with the trees, and the
-- first villager came out with the last.
Folk.PATIENCE=8
Folk.AFTER=30
Folk.line={n=0,most=3}
Folk.WINGS=Vector3.new(0,-60,0)   -- (the world ends at -100: build.py, FallenPartsDestroyHeight)
function Folk.comeOut(walker,dress,bare,kit)
	task.spawn(function()
		if kit then
			local till=os.clock()+Folk.AFTER
			while (kit.state~="ready" and kit.state~="failed" and os.clock()<till) or Folk.line.n>=Folk.line.most do task.wait(.1) end
			Folk.line.n+=1
		end
		if bare then task.delay(Folk.PATIENCE,function() walker.out=true end) end
		local ok,n=pcall(dress)
		if kit then Folk.line.n-=1 end
		if not bare and not (ok and (n or 0)>0) then return end
		pcall(function() game:GetService("ContentProvider"):PreloadAsync({walker.model}) end)
		walker.out=true
	end)
end

-- (25/12, DEV; François: « la fluidité des PNJ dans le monde ») On his lane he was put where
-- his clock said: he stopped dead, turned about in one frame, jumped to a ring's edge, thirty
-- times a second beside a player drawn at sixty. He goes after that place with a weight of his
-- own now: he starts, slows down, turns round, his legs follow the ground he covers; he steps
-- out of a runner's way, and looks at who passes near him.
--   omega   how fast he catches up with his place (a critically damped spring, 1/s), `quick`
--           when he is struck or steps aside; `fast` the most he runs (studs/s), `late` the most
--           he hurries, so many times his pace; further than `far` studs from it (he was out
--           of sight) he is simply there
--   turn    how fast he turns (1/s); ease: from standing to walking and back (1/s)
--   near    drawn at every frame within this many studs, thirty times a second within `mid`
Folk.GO={omega=9,quick=18,fast=26,late=1.5,far=70,turn=7,ease=7,near=90,mid=170,aside=3,asideSpeed=12,look=13}
-- (pure) Where he is `dt` later, going from `pos` (his speed `vel`) after the place `at`.
function Folk.chase(pos,vel,at,dt,omega,fast)
	local d=pos-at
	local gap=d.Magnitude
	if gap>Folk.GO.far then return at,Vector3.zero end
	local lead=2*fast/omega
	if gap>lead then at=pos-d*(lead/gap);d=pos-at end
	local c=vel+d*omega
	local e=math.exp(-omega*dt)
	return at+(d+c*dt)*e,(vel-c*(omega*dt))*e
end
-- (pure) His facing (an angle; 0 looks to -Z) `dt` later, turning to the direction `dir` the
-- short way round.
function Folk.face(yaw,dir,rate,dt)
	if dir.X*dir.X+dir.Z*dir.Z<1e-6 then return yaw end
	local want=math.atan2(-dir.X,-dir.Z)
	local off=(want-yaw+math.pi)%(2*math.pi)-math.pi
	return yaw+off*(1-math.exp(-rate*dt))
end
-- (pure) How much he walks (0 standing, 1 walking) and how much he runs, at this speed.
function Folk.gait(speed,pace)
	return math.clamp((speed-.4)/(pace*.5),0,1),math.clamp((speed/pace-1.35)/.8,0,1)
end
-- (pure) Somebody runs from `from` at `vel` and he is in his way at `at`: the step aside, or nil.
function Folk.aside(at,from,vel)
	local flat=Vector3.new(vel.X,0,vel.Z)
	local speed=flat.Magnitude
	if speed<Folk.GO.asideSpeed then return nil end
	local way=flat/speed
	local rel=Vector3.new(at.X-from.X,0,at.Z-from.Z)
	local ahead=rel:Dot(way)
	if ahead<-2 or ahead>4+speed*.45 then return nil end
	local side=rel-way*ahead
	local off=side.Magnitude
	if off>=Folk.GO.aside then return nil end
	local out=if off>.1 then side/off else Vector3.new(-way.Z,0,way.X)
	return out*(Folk.GO.aside-off)
end
-- (pure) How far he turns his head (an angle) to look at `who` from `at`, facing `yaw`: 0 for
-- somebody far, or behind him.
function Folk.glance(at,yaw,who)
	local rel=Vector3.new(who.X-at.X,0,who.Z-at.Z)
	local d=rel.Magnitude
	if d>Folk.GO.look or d<.5 then return 0 end
	local off=(math.atan2(-rel.X,-rel.Z)-yaw+math.pi)%(2*math.pi)-math.pi
	if math.abs(off)>1.9 then return 0 end
	return math.clamp(off,-1.05,1.05)
end

-- (25/12, DEV; François: « qu'on puisse déclencher un combat en patatant quelqu'un ») A
-- blow in the street (Client/HubFightClient) meets a villager: he reels back from it, says
-- what he thinks of it, then runs off along his street; one who stands at a counter reels
-- and holds his arms up. Hit HITS times in WINDOW seconds, somebody of the village comes for
-- him (the server's: Server/HubFight.defend).
Folk.STRUCK={reel=.5,run=2.8,pace=3.4,back=2.6,HITS=3,WINDOW=7,say=1.7}
Folk.WORDS={"Ow! What was that for?!","HEY!","Help! He's crazy!","My lunch! You made me drop my lunch!","I just work here!","Not the face!","MOM!","Somebody stop him!"}
Folk.list={}
Folk.hits={}
-- (pure) The time on his round at which he is where he is now, going the other way
-- (Folk.at: a->b, 2.5 s, b->a, 3 s); nil where he stands and waits.
function Folk.turned(route,t,speed)
	if route.still then return nil end
	local walk=(route.b-route.a).Magnitude/speed
	local period=2*walk+5.5
	local u=(t+route.start*period)%period
	if u<walk then return (walk+2.5+(walk-u))-u end
	local v=u-walk-2.5
	if v>=0 and v<walk then return (walk-v)-u end
	return nil
end
-- What the blow of `box` (its frame, its size) met: the nearest one struck, and how many
-- blows villagers have taken lately. `from`: who strikes.
function Folk.strike(cf,size,from,now)
	local best,bestD=nil,math.huge
	for _,w in Folk.list do
		if not w.out or not w.root then continue end
		local at=w.root.Position
		local l=cf:PointToObjectSpace(at)
		if math.abs(l.X)<=size.X/2+1.1 and math.abs(l.Y)<=size.Y/2+2 and math.abs(l.Z)<=size.Z/2+1.1 then
			local d=(at-from).Magnitude
			if d<bestD then best,bestD=w,d end
		end
	end
	if not best then return nil,0 end
	local away=Vector3.new(best.root.Position.X-from.X,0,best.root.Position.Z-from.Z)
	best.struck={at=now,dir=if away.Magnitude>.1 then away.Unit else Vector3.xAxis,skip=best.struck and best.struck.skip or 0,turned=false}
	Folk.said=(Folk.said or 0)+1
	pcall(function()
		local model,serial=best.model,Folk.said
		game:GetService("CollectionService"):AddTag(model,"NinjaSay")
		model:SetAttribute("NinjaSay",Folk.WORDS[(serial-1)%#Folk.WORDS+1]);model:SetAttribute("NinjaSayAt",serial)
		task.delay(Folk.STRUCK.say,function() if model:GetAttribute("NinjaSayAt")==serial then model:SetAttribute("NinjaSay",nil) end end)
	end)
	table.insert(Folk.hits,now)
	while #Folk.hits>0 and now-Folk.hits[1]>Folk.STRUCK.WINDOW do table.remove(Folk.hits,1) end
	return best,#Folk.hits
end

function Folk.start()
	if Folk.started then return end
	Folk.started=true
	task.spawn(function()
		local RS=game:GetService("ReplicatedStorage")
		local shared=RS:WaitForChild("NinjaDuel",30)
		if not shared then return end
		local okL,Layout=pcall(require,shared:WaitForChild("KonohaLayout",10))
		local okH,HubMap=pcall(require,shared:WaitForChild("HubMap",10))
		local okC,Config=pcall(require,shared:WaitForChild("Config",10))
		if not (okL and okH and Layout and HubMap) then return end
		if okC and Config and Config.Hub and Config.Hub.Enabled~=true then return end
		local hub=workspace:WaitForChild("NinjaDuelHub",60)
		if not hub then return end
		local okD,Dress=pcall(require,script.Parent.OutfitDress)
		local okA,Authored=pcall(require,script.Parent.AuthoredMotion)
		if not (okD and okA) then return end
		local okK,kit=pcall(require,script.Parent.MeshKit)
		if not okK then kit=nil end
		local folder=Instance.new("Folder");folder.Name="KonohaFolk";folder.Parent=workspace
		local okF,FolkLooks=pcall(require,shared:WaitForChild("FolkLooks",10))
		local okM,OutfitMeshes=pcall(require,shared:WaitForChild("OutfitMeshes",10))
		local bodies=shared:WaitForChild("FolkBodies",10)
		if bodies and not bodies:GetAttribute("Ready") then
			local t0=os.clock()
			while not bodies:GetAttribute("Ready") and os.clock()-t0<15 do task.wait(.2) end
		end
		local people=0
		local O,S=HubMap.Origin,HubMap.Scale or 1
		local routes
		local okR,Round=pcall(require,shared:WaitForChild("RoundVillage",10))
		if okR and Round.on and not Layout.Plan then
			routes=Folk.lanes(Round.Lanes,Folk.ROUND_WALKERS)
			for _,r in Folk.residents(Round.Residents) do table.insert(routes,r) end
		else routes=Folk.routes(Layout,O,S,Folk.WALKERS) end
		routes=Folk.classes(routes)
		local okG,Footing=pcall(require,shared:WaitForChild("Footing",10))
		local walkers={}
		Folk.list=walkers
		for _,route in routes do
			local r=Folk.rng(route.seed)
			local cloth,pants=pick(r,Folk.CLOTH),pick(r,Folk.CLOTH)
			local model,lift=nil,3
			local list,colors
			local bare=false
			-- one of the village's own people, when its body and its pieces are there
			if okF and okM and bodies and r()<Folk.PEOPLE_SHARE and #FolkLooks.ORDER>0 then
				if not route.look then people+=1 end
				local id=route.look and FolkLooks.ARCHETYPES[route.look] and route.look or FolkLooks.ORDER[(people-1)%#FolkLooks.ORDER+1]
				local template=bodies:FindFirstChild(FolkLooks.ARCHETYPES[id].base or id)
				local items=Folk.setItems(OutfitMeshes,FolkLooks.ARCHETYPES[id].set)
				if template and items then
					model,lift=Folk.person(template)
					if model then
						model:SetAttribute("FolkArchetype",id)
						list,colors=items,{}
					end
				end
			end
			if not model then
				model=Folk.rig(pick(r,Folk.SKIN),cloth,pants);bare=true
				local hair=pick(r,Folk.HAIRS)
				list={pick(r,Folk.TOPS),pick(r,Folk.BOTTOMS),hair or nil}
				colors={Cloth=cloth,Trim=pick(r,Folk.CLOTH),Under=pants,Belt=pick(r,Folk.CLOTH),Sash=pick(r,Folk.CLOTH),
					Vest=C(110,150,92),Hair=pick(r,Folk.HAIR),Tie=pick(r,Folk.CLOTH),Wrap=C(226,222,212)}
			end
			model:PivotTo(CFrame.new(O+Folk.WINGS))
			model.Parent=folder
			local walk=route.kit..".Walk.F"
			local idle=route.kit..".Idle"
			-- the cycle advances by the ground covered over the planted foot's sweep (about
			-- 0.7 of the clip's stride, Client/VelmoraMotionEngine contactStrideOf): no glide
			local function strideOf(name)
				local stride,len=7*.7,1
				pcall(function()
					local c=Authored.clip(name)
					stride=(c and c.meta and c.meta.stride or 7)*.7
					len=Authored.length(name) or 1
				end)
				return math.max(stride,1),len
			end
			local stride,len=strideOf(walk)
			local runStride,runLen=strideOf("Lion.Sprint")
			local walker={model=model,root=model.PrimaryPart,j=joints(model),route=route,cycle=r(),stride=stride,len=len,runStride=runStride,runLen=runLen,
				go=0,run=0,reeled=0,glance=0,acc=0,
				walk=if Authored.has(walk) then walk else nil,idle=if Authored.has(idle) then idle else nil,phase=r()*3,lift=lift,
				reel=if Authored.has(route.kit..".Hit.Body") then route.kit..".Hit.Body" else nil,flee=if Authored.has("Lion.Sprint") then "Lion.Sprint" else nil}
			table.insert(walkers,walker)
			Folk.comeOut(walker,function() return Folk.dress(model,Dress,list,colors) end,bare,kit)
		end
		local rings,ringsAt={},0
		-- the ground under each walker (Shared/Footing), read a few times a second
		local params,paramsAt=nil,0
		local fighters={}
		local function floorUnder(w,at,t)
			if not okG then return 0 end
			if not w.floorAt or t-w.floorAt>.3 then
				w.floorAt=t+(w.phase or 0)*.03
				if not params or t-paramsAt>5 then
					paramsAt=t
					local skip={folder}
					local duels=workspace:FindFirstChild("NinjaDuels");if duels then table.insert(skip,duels) end
					params=Footing.params(Footing.bodies(skip))
				end
				local y=Footing.floor(Vector3.new(at.X,w.floor or O.Y,at.Z),params)
				-- a roof or a deck he walks under is no floor
				if y and (w.floor==nil or math.abs(y-w.floor)<3) then w.want=y end
			end
			if w.floor==nil then w.floor=w.want or O.Y
			elseif w.want then w.floor+=(w.want-w.floor)*.25 end
			return w.floor
		end
		local GO=Folk.GO
		local me=game:GetService("Players").LocalPlayer
		local pace=Folk.SPEED*S/(HubMap.Grow or 1)
		local away=false
		RunService.Heartbeat:Connect(function(dt)
			dt=math.min(dt,.25)
			local t=os.clock()
			local cam=workspace.CurrentCamera
			local eye=cam and cam.CFrame.Position or O
			-- (26/12, measured in Studio: 6 % of the client's time in an arena, for a village 2 400 studs away) nobody is
			-- looking: they stop, and stand where their round has them when he comes back
			if (eye-O).Magnitude>Folk.AWAY then
				if not away then away=true;for _,w in walkers do w.pos=nil;w.vel=nil end end
				return
			end
			away=false
			local sight=cam and cam.CFrame.LookVector or Vector3.zero
			if t-ringsAt>.5 then
				ringsAt=t;rings={}
				for _,child in hub:GetChildren() do
					local centre,radius=child:GetAttribute("Centre"),child:GetAttribute("Radius")
					if string.sub(child.Name,1,9)=="DuelRing_" and typeof(centre)=="Vector3" and type(radius)=="number" then table.insert(rings,{centre=centre,radius=radius}) end
				end
				fighters={}
				local duels=#rings>0 and workspace:FindFirstChild("NinjaDuels")
				if duels then
					for _,d in duels:GetDescendants() do
						if d.Name=="HumanoidRootPart" and d:IsA("BasePart") then table.insert(fighters,d) end
					end
				end
			end
			local body=me and me.Character
			local mine=body and body:FindFirstChild("HumanoidRootPart")
			local myAt=mine and mine.Position
			local myVel=mine and mine.AssemblyLinearVelocity
			for _,w in walkers do
				if not w.out then continue end
				w.acc+=dt
				local off=if w.pos then w.pos-eye else Vector3.zero
				local gap=off.Magnitude
				-- (behind the lens nobody sees his legs)
				-- (26/12: too far to be drawn, he was worked out again at every image; four times a second says when he comes near)
				if w.acc<(if not w.pos then 1/4 elseif gap>30 and off:Dot(sight)<0 then 1/8 elseif gap<GO.near then 0 elseif gap<GO.mid then 1/31 else 1/15) then continue end
				local step=w.acc;w.acc=0
				-- struck: back from the blow, then off along his street, faster
				local hurt=w.struck
				local reeling,fleeing=false,false
				if hurt then
					local el=t-hurt.at
					local K=Folk.STRUCK
					if el>=K.reel+K.run then w.skip=(w.skip or 0)+hurt.skip;w.struck=nil;hurt=nil
					elseif el<K.reel then reeling=true;hurt.skip-=step   -- (his round waits)
					elseif not w.route.still then
						fleeing=true
						if not hurt.turned then
							-- (away from the blow: he turns round when his way led to it)
							hurt.turned=true
							local _,way=Folk.at(w.route,t+(w.skip or 0)+hurt.skip,pace)
							if way:Dot(hurt.dir)<0 then hurt.skip+=Folk.turned(w.route,t+(w.skip or 0)+hurt.skip,pace) or 0 end
						end
						hurt.skip+=step*(K.pace-1)
					end
				end
				local clock=t+(w.skip or 0)+(if hurt then hurt.skip else 0)
				local at,dir=Folk.at(w.route,clock,pace)
				if hurt then
					-- the blow's push, given back as he runs
					local el=t-hurt.at
					local K=Folk.STRUCK
					at+=hurt.dir*(K.back*(if reeling then 1-(1-el/K.reel)^3 else math.max(0,1-(el-K.reel)/.6)))
					if reeling then dir=-hurt.dir end
				end
				local held=false
				if #rings>0 then
					local edge,face=Folk.watch(at,rings)
					if edge then at,dir,held=edge,face,true end
					if #fighters>0 and (at-eye).Magnitude<Folk.NEAR then
						local ps={}
						for _,f in fighters do if f.Parent and math.abs(f.Position.X)<5000 then table.insert(ps,f.Position) end end
						local back,look=Folk.giveWay(at,ps)
						if back then at,dir,held=back,look,true end
					end
				end
				if (at-eye).Magnitude>=Folk.NEAR and w.pos then w.pos=nil;w.vel=nil;continue end
				-- out of a runner's way
				local aside=if myAt and not hurt and math.abs(myAt.Y-w.root.Position.Y)<5 then Folk.aside(w.pos or at,myAt,myVel) else nil
				if aside then w.asideAt=t end
				local dodging=t-(w.asideAt or -9)<.6
				if aside then at=(w.pos or at)+aside elseif dodging and w.pos then at=w.pos end
				-- (kept there, his round waits for him: he goes on from where he stopped,
				-- he does not run after his place)
				if (held or dodging) and not hurt then w.skip=(w.skip or 0)-step end
				if not w.pos then w.pos,w.vel=at,Vector3.zero;w.yaw=math.atan2(-dir.X,-dir.Z) end
				w.pos,w.vel=Folk.chase(w.pos,w.vel,at,step,if reeling or dodging then GO.quick else GO.omega,if hurt or held or dodging then GO.fast else pace*GO.late)
				local speed=Vector3.new(w.vel.X,0,w.vel.Z).Magnitude
				-- he looks where he goes; standing, struck, stepping aside: where he has to
				local face=if not reeling and not dodging and speed>1.2 then w.vel else dir
				if dodging and myAt then face=myAt-w.pos end
				w.yaw=Folk.face(w.yaw,face,if reeling then GO.turn*2.4 else GO.turn,step)
				local foot=Vector3.new(w.pos.X,floorUnder(w,w.pos,t),w.pos.Z)+Vector3.new(0,w.lift or 3,0)
				w.root.CFrame=CFrame.new(foot)*CFrame.Angles(0,w.yaw,0)
				-- his legs: standing, walking, running, by the ground he covers
				local ease=1-math.exp(-GO.ease*step)
				local go,run=Folk.gait(speed,pace)
				w.go+=(go-w.go)*ease;w.run+=(run-w.run)*ease
				w.reeled+=((if reeling and w.reel then 1 else 0)-w.reeled)*(1-math.exp(-(if reeling then 26 else 9)*step))
				w.cycle=(w.cycle+speed*step/(w.stride+(w.runStride-w.stride)*w.run))%1
				pcall(function()
					local p=if w.go<.99 or not w.walk then (if w.idle then Authored.sample(w.idle,t+w.phase) else nil) else nil
					if w.walk and w.go>.01 then
						local legs=Authored.sample(w.walk,w.cycle*w.len)
						if w.flee and w.run>.01 then legs=between(legs,Authored.sample(w.flee,w.cycle*w.runLen),w.run) end
						p=between(p,legs,w.go)
					end
					if w.reel and w.reeled>.01 and w.struck then p=between(p,Authored.sample(w.reel,math.min(t-w.struck.at,Authored.length(w.reel)*.98)),w.reeled) end
					pose(w.j,p)
					-- his eyes on whoever passes by
					w.glance+=((if myAt and not reeling and math.abs(myAt.Y-foot.Y)<8 then Folk.glance(w.pos,w.yaw,myAt) else 0)-w.glance)*(1-math.exp(-6*step))
					local neck=w.j.Neck
					if neck and math.abs(w.glance)>.01 then neck.Transform=neck.Transform*CFrame.Angles(0,w.glance,0) end
				end)
			end
		end)
	end)
end

return Folk
