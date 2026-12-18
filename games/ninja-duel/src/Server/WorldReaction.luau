-- Ninja Embodiment (DEC-027, EMB-004): the arena answers what happens in it.
--
-- One shared rule for every contact with the world: a body thrown into a tree,
-- a spike into the floor, a fireball on a boulder, a blade into a trunk, a heavy
-- strike that met a wall instead of a body, a burning zone on the grass. Each is
-- an `impact` with a position, a surface, an energy and a contact kind (blunt,
-- slash, pierce, blast, energy) plus an optional element. The surface's
-- material class decides the answer (a crater in earth, a crack in stone, a cut
-- or a hole in wood, a scorch under fire), wears the part's integrity, and a
-- breakable part that runs out of it breaks (a tree falls, a boulder shatters).
--
-- Nothing here names a fighter or a technique: a new technique gets world
-- reactions by declaring its contact kind / element (spec.world, p.world), or
-- by default from its strike kind or projectile kind.
--
-- Authority and budget: the server owns every scar and break; scars are plain
-- anchored non-colliding parts in the match folder (they replicate on their
-- own and survive round resets: the arena keeps the fight's memory for the
-- whole match), bounded by Config.World.MaxScars (oldest first out), merged
-- into a nearby scar of the same kind instead of stacking, and the rubble of
-- breaks is bounded by Config.World.MaxRubble. A new match builds a new arena.
local Config=require(game:GetService("ReplicatedStorage").NinjaDuel.Config)

local WorldReaction={}

local TUNE=Config.World

-- Material classes (Enum.Material name -> class). A part may override with the
-- WorldMaterial attribute.
WorldReaction.Materials={
	Grass="earth",LeafyGrass="earth",Ground="earth",Mud="earth",Sand="earth",Snow="earth",
	Wood="wood",WoodPlanks="wood",
	Slate="stone",Rock="stone",Basalt="stone",Granite="stone",Concrete="stone",Brick="stone",Cobblestone="stone",
	Pavement="stone",Limestone="stone",Sandstone="stone",Marble="stone",CrackedLava="stone",
	Ice="brittle",Glass="brittle",Neon="brittle",
	Metal="metal",DiamondPlate="metal",CorrodedMetal="metal",
}
-- Per class: base integrity (a 2.6-stud-thick part; scaled by its thickness),
-- the scar colors, and how the class takes each contact kind:
--   wear: integrity lost per unit of energy; scar: the mark it leaves.
WorldReaction.Classes={
	earth={integrity=math.huge,dark=Color3.fromRGB(88,70,52),burn=Color3.fromRGB(34,30,26),
		blunt={wear=0,scar="crater"},slash={wear=0,scar="furrow"},pierce={wear=0,scar="puncture"},
		blast={wear=0,scar="crater"},energy={wear=0,scar="trench"}},
	wood={integrity=120,dark=Color3.fromRGB(62,44,30),burn=Color3.fromRGB(26,22,20),
		blunt={wear=.8,scar="crack"},slash={wear=1,scar="cut"},pierce={wear=.25,scar="puncture"},
		blast={wear=1.1,scar="splinter"},energy={wear=1.4,scar="hole"}},
	stone={integrity=200,dark=Color3.fromRGB(84,80,74),burn=Color3.fromRGB(40,38,36),
		blunt={wear=.7,scar="crack"},slash={wear=.35,scar="scratch"},pierce={wear=.08,scar="chip"},
		blast={wear=.8,scar="crater"},energy={wear=1,scar="gouge"}},
	brittle={integrity=30,dark=Color3.fromRGB(180,200,210),burn=Color3.fromRGB(60,60,60),
		blunt={wear=1.4,scar="crack"},slash={wear=1,scar="crack"},pierce={wear=1,scar="crack"},
		blast={wear=1.6,scar="crack"},energy={wear=1.6,scar="crack"}},
	-- (27/11, François: « les maisons se cassent lors des combats en ville »)
	-- A house of Konoha in a street duel (Server/Hub.forFights tags its walls
	-- WorldMaterial "house"): its solids are invisible (the dressed model is
	-- what is seen), so it takes no drawn scar; a blow that weighs something
	-- breaks a hole through it instead (WorldReaction.breach).
	house={integrity=math.huge,dark=Color3.fromRGB(40,30,24),burn=Color3.fromRGB(26,22,20),breach=true,
		blunt={wear=0},slash={wear=0},pierce={wear=0},blast={wear=0},energy={wear=0}},
	metal={integrity=math.huge,dark=Color3.fromRGB(70,70,74),burn=Color3.fromRGB(30,30,32),
		blunt={wear=0,scar="dent"},slash={wear=0,scar="scratch"},pierce={wear=0,scar=nil},
		blast={wear=0,scar="dent"},energy={wear=0,scar="gouge"}},
}
-- Elements add their own mark and wear on top of the contact.
--   fire: scorches anything, burns wood faster; lightning: chars and drills;
--   wind: cuts; water: darkens (wet) and puts out nothing here (no fire state).
WorldReaction.Elements={
	fire={scar="scorch",wear={wood=1.6,earth=0,stone=.4,brittle=1,metal=0}},
	lightning={scar="char",wear={wood=1.3,earth=0,stone=1.1,brittle=1.5,metal=0}},
	wind={scar="cut",wear={wood=.8,earth=0,stone=.3,brittle=1,metal=0}},
	water={scar="wet",wear={wood=0,earth=0,stone=0,brittle=0,metal=0}},
}
-- Strike kinds (Attacks spec.kind) -> contact kind.
WorldReaction.StrikeKinds={slash="slash",tenketsu="pierce",palm="blunt",kick="blunt",strike="blunt",heavy="blunt",
	launch="blunt",sweep="blunt",spike="blunt"}
-- Projectile kinds -> contact kind and element (a family projectile declares
-- its own with spec.World / p.world).
WorldReaction.Projectiles={
	shuriken={contact="pierce"},kunai={contact="pierce"},marked={contact="pierce"},needle={contact="pierce"},
	senbon={contact="pierce"},tool={contact="pierce"},wire={contact="slash"},bone={contact="pierce"},
	fireball={contact="blast",element="fire"},phoenix={contact="blast",element="fire"},
	wind={contact="slash",element="wind"},gale={contact="slash",element="wind"},kamatari={contact="slash",element="wind"},
	palm={contact="blunt"},sand={contact="blunt"},
}

-- ------------------------------------------------------------------ records
local function state(c)
	local w=c.world
	if not w then
		w={parts=setmetatable({},{__mode="k"}),scars={},rubble={},embeds={},breaches={},
			stats={impacts=0,scars=0,merged=0,breaks=0,smash=0,embeds=0}}
		c.world=w
	end
	return w
end
WorldReaction.state=state

function WorldReaction.classOf(part)
	local declared=part:GetAttribute("WorldMaterial")
	if declared and WorldReaction.Classes[declared] then return declared end
	local name=part.Material and part.Material.Name or "Plastic"
	return WorldReaction.Materials[name]
end
-- Thickness factor: a thin plank breaks sooner than a trunk, a big boulder later.
local function thickness(part)
	local s=part.Size
	local thin=math.min(s.X,s.Y,s.Z)
	return math.clamp(thin/2.6,.6,2.2)
end
function WorldReaction.record(c,part)
	local w=state(c)
	local rec=w.parts[part]
	if rec then return rec end
	local class=WorldReaction.classOf(part)
	if not class then return nil end
	local base=WorldReaction.Classes[class].integrity
	local max=if base==math.huge then math.huge else base*thickness(part)
	-- A prop may declare its own (a crate goes to one heavy blow).
	local declared=part:GetAttribute("WorldToughness")
	if type(declared)=="number" then max=declared end
	rec={class=class,max=max,integrity=max,state="Intact",breakable=part:GetAttribute("WorldBreakable")==true,color=part.Color}
	-- (15/11) a piece of the world outside the duel's own stage (Konoha's
	-- walls and props in a street duel): kept as it is now, to be put back
	-- when the duel ends (WorldReaction.restore). The stadium has its own
	-- (Server/Stage).
	local stage=c.match and c.match.folder
	local outside=true
	if stage then pcall(function() outside=not part:IsDescendantOf(stage) end) end
	if outside then pcall(function() rec.original=WorldReaction.snapshot(part) end) end
	w.parts[part]=rec
	return rec
end
-- What a duel can change on a piece of the world (WorldReaction.breakPart,
-- the cracks): its shape, its place, its colour, and those of what it carries.
function WorldReaction.snapshot(part)
	local kids={}
	for _,child in part:GetChildren() do
		if child:IsA("BasePart") then kids[child]={Size=child.Size,CFrame=child.CFrame,CanCollide=child.CanCollide} end
	end
	return {Size=part.Size,CFrame=part.CFrame,Color=part.Color,CanCollide=part.CanCollide,kids=kids}
end
-- (15/11, François: « dégâts dans les murs », « ils se réparent après le
-- duel ») The duel is over: every piece of the world it marked outside its
-- own stage is as it was. Its scars and rubble went with the duel's folder.
-- Returns how many were put back.
function WorldReaction.restore(c)
	local w=c and c.world
	if not w then return 0 end
	local n=0
	for part,rec in w.parts do
		local o=rec.original
		if o and part.Parent then
			part.Size=o.Size;part.CFrame=o.CFrame;part.Color=o.Color;part.CanCollide=o.CanCollide
			part:SetAttribute("WorldState",nil);part:SetAttribute("WorldIntegrity",nil)
			for child,k in o.kids do
				if child.Parent then child.Size=k.Size;child.CFrame=k.CFrame;child.CanCollide=k.CanCollide end
			end
			rec.state="Intact";rec.integrity=rec.max
			n+=1
		end
	end
	return n
end

-- ------------------------------------------------------------------ scars
local function folderOf(c)
	local w=state(c)
	if w.folder and w.folder.Parent then return w.folder end
	local root=c.match and (c.match.folder or (c.match.effects and c.match.effects.Parent))
	if not root then return nil end
	local f=Instance.new("Folder");f.Name="WorldMemory";f.Parent=root
	w.folder=f
	return f
end
-- A deterministic "random" from a position (the same impact draws the same
-- crack on every server; nothing about the world uses math.random).
local function hash(v)
	local x=math.sin(v.X*12.9898+v.Y*78.233+v.Z*37.719)*43758.5453
	return x-math.floor(x)
end
-- An orthonormal frame on the surface: X along the normal.
local function surfaceFrame(position,normal,along)
	local n=if normal.Magnitude>.01 then normal.Unit else Vector3.yAxis
	local t=along and (along-n*along:Dot(n)) or nil
	if not t or t.Magnitude<.05 then
		t=n:Cross(if math.abs(n.Y)<.9 then Vector3.yAxis else Vector3.xAxis)
	end
	t=t.Unit
	return CFrame.fromMatrix(position,n,t)
end
-- Scar shapes: size grows with energy, capped per kind.
local SHAPES={
	crater={round=true,depth=.1,grow=1/8,min=2.2,max=8},
	trench={round=false,depth=.1,grow=1/16,min=1.2,max=6,width=.9},
	furrow={round=false,depth=.08,grow=1/14,min=1.4,max=5,width=.35},
	puncture={round=true,depth=.08,grow=0,min=.35,max=.5},
	crack={round=false,depth=.06,grow=1/14,min=1,max=4.2,width=.18,cross=true},
	cut={round=false,depth=.06,grow=1/12,min=1.2,max=4.5,width=.14},
	scratch={round=false,depth=.05,grow=1/18,min=.8,max=3,width=.08},
	splinter={round=true,depth=.12,grow=1/26,min=.8,max=2.4},
	hole={round=true,depth=.14,grow=1/30,min=.7,max=2},
	chip={round=true,depth=.06,grow=0,min=.4,max=.6},
	gouge={round=true,depth=.12,grow=1/26,min=.7,max=2.4},
	dent={round=true,depth=.05,grow=1/30,min=.6,max=1.8},
	scorch={round=true,depth=.04,grow=1/14,min=1.4,max=7,burn=true,transparency=.12},
	char={round=true,depth=.04,grow=1/18,min=1,max=4,burn=true,transparency=.08},
	wet={round=true,depth=.03,grow=1/12,min=1.6,max=6,transparency=.45},
	-- (06/11) the furrow a body ploughs sliding on its back: wide, shallow,
	-- in relief (the ground pushed up on both sides), its own budget
	skid={round=false,depth=.06,grow=1/20,min=1.2,max=2.6,width=.7},
}
WorldReaction.Shapes=SHAPES
local function scarSize(kind,energy)
	local s=SHAPES[kind]
	return math.clamp(s.min+energy*s.grow,s.min,s.max)
end
local function evict(list,max)
	while #list>max do
		local old=table.remove(list,1)
		if old.part then old.part:Destroy() end
	end
end
local RELIEF={crater=true,gouge=true,trench=true,crack=true,skid=true}
local okCS,CS=pcall(function() return game:GetService("CollectionService") end)
if not okCS then CS=nil end
-- What the ground looks like at a point: the topmost flat skin over the floor
-- there (World's earth and grass discs), else the surface itself.
function WorldReaction.skinAt(position,surface)
	local best,bestY=nil,-math.huge
	for _,p in (if CS then CS:GetTagged("NinjaGroundSkin") else {}) do
		if p.Parent then
			local r=math.max(p.Size.Y,p.Size.Z)*.5
			local d=Vector3.new(p.Position.X-position.X,0,p.Position.Z-position.Z).Magnitude
			if d<=r and math.abs(p.Position.Y-position.Y)<1.5 and p.Position.Y>bestY then best,bestY=p,p.Position.Y end
		end
	end
	if best then return best.Material,best.Color end
	if typeof(surface)=="Instance" and surface:IsA("BasePart") then return surface.Material,surface.Color end
	return Enum.Material.Ground,Color3.fromRGB(120,96,70)
end
local function chunk(parent,cf,size,material,color)
	local c=Instance.new("Part")
	c.Name="Scar chunk";c.Anchored=true;c.CanCollide=false;c.CanQuery=false;c.CanTouch=false;c.CastShadow=true
	c.Size=size;c.CFrame=cf;c.Material=material;c.Color=color
	c.TopSurface=Enum.SurfaceType.Smooth;c.BottomSurface=Enum.SurfaceType.Smooth
	c.Parent=parent
	return c
end
-- (Studio check 28/10: the first relief was a ring of small green grass cubes
-- round a black ink star, too small for a Great Fireball.) Broken ground in
-- the series (a Rasengan, a Chidori into the floor, Lee's kicks): a bowl
-- pushed down, SLABS of the same ground torn up round it and leaning out,
-- loose stones, and a few cracks running out of the rim as real grooves.
local function relief(scar,palette)
	local p=scar.part
	for _,ch in p:GetChildren() do if ch.Name=="Scar chunk" then ch:Destroy() end end
	local material,skin=WorldReaction.skinAt(scar.position,scar.surface)
	-- Grass breaks into the earth under it.
	if material==Enum.Material.Grass then material=Enum.Material.Ground;skin=skin:Lerp(Color3.fromRGB(110,88,62),.7) end
	-- (06/11, user: « c'est pas encore des vrais blocs de pierre qui se
	-- cassent ») the arena's packed earth is a flat SmoothPlastic for its look,
	-- and Ground at its colour renders a dark olive brown (Studio 06/11: a pile
	-- of chocolate cubes on the light floor). Broken, it is blocks of packed,
	-- stony earth of the floor's own colour: Sandstone.
	if material==Enum.Material.SmoothPlastic or material==Enum.Material.Plastic then material=Enum.Material.Sandstone end
	local slab=skin:Lerp(Color3.new(0,0,0),.12)
	local under=skin:Lerp(palette.dark,.6)
	-- The bowl itself: the torn ground, darker, never black.
	p.Material=material;p.Color=under
	local size=scar.size
	local base=scar.frame*CFrame.new(-SHAPES[scar.kind].depth*.5,0,0)
	local seed=scar.position
	if scar.kind=="skid" then
		-- (06/11, Studio: slabs along a slide read as piles of planks) A body
		-- ploughing the ground leaves a furrow: the groove a shade darker than
		-- the floor, the earth pushed up into a low lip on both sides.
		p.Color=skin:Lerp(palette.dark,.4);p.Transparency=.1
		local width=SHAPES.skid.width or .7
		for _,sideSign in {1,-1} do
			local h=hash(seed+Vector3.new(sideSign,2,3))
			chunk(p,base*CFrame.new(.05,sideSign*(width*.5+.12),0)*CFrame.Angles(sideSign*math.rad(24+h*12),0,0),
				Vector3.new(.12,.3,size*(.85+h*.2)),material,slab)
		end
		return
	end
	if SHAPES[scar.kind].round then
		-- (06/11, user: « les cratères sont mieux mais trop répétitifs », « les
		-- fissures noires reviennent trop souvent ») Every crater was the same
		-- star: the same frame on a flat floor, its slabs evenly round it, its
		-- 3-6 black cracks at the same angles. Each one now has its own turn,
		-- its own oval, gaps in its rim (a side that held), its slabs leaning
		-- more or less, and at most two cracks, of the torn ground's colour, a
		-- small one none at all.
		local r=size*.5
		local spin=hash(seed+Vector3.new(9,1,4))*math.pi*2
		local squash=.72+hash(seed+Vector3.new(2,8,5))*.28
		-- (14/11, CM QA A1/A4: « la fissure sort du sol comme un mur », « des
		-- dalles de la taille d'un perso ») Slabs as wide as the crater's radius,
		-- their outer edge lifted 18-68°, stood knee- to waist-high round the
		-- bodies. Narrower now (1.4 studs at most); (DEV review: the arena's
		-- damage must still read) tilted 12-28°, their edges 0.2-0.3 stud proud.
		local lean=12+hash(seed+Vector3.new(6,3,7))*8
		local function around(a,d)
			return math.cos(a+spin)*d,math.sin(a+spin)*d*squash
		end
		-- Slabs round the rim: wide, thin, their outer edge up.
		local n=math.clamp(math.floor(3+size*(.9+hash(seed+Vector3.new(4,4,1))*.7)),5,12)
		local gapAt=hash(seed+Vector3.new(1,6,2))*math.pi*2
		local gapWidth=.6+hash(seed+Vector3.new(3,2,9))*1.2
		for k=1,n do
			local h=hash(seed+Vector3.new(k,k*1.7,k*2.3))
			local a=(k/n)*math.pi*2+(h-.5)*1.1
			local off=math.abs((a-gapAt+math.pi)%(2*math.pi)-math.pi)
			if off>=gapWidth*.5 and h>.12 then
				local w=math.min(r*(.3+h*.3),1.4)
				local y,z=around(a,r*(.88+h*.2))
				local at=base*CFrame.new(.06+h*.08,y,z)
				-- face the centre, then lift the outer edge (pitch about the tangent)
				local cf=at*CFrame.Angles(a+spin,0,0)*CFrame.Angles(0,0,math.rad(lean+h*8))
				-- plates, not blocks (Studio: thick ones read as boxes)
				chunk(p,cf,Vector3.new(.16+h*.16,w*(.6+h*.3),w),material,if k%3==0 then under else slab)
			end
		end
		-- Loose stones thrown just outside, more on one side.
		local throw=hash(seed+Vector3.new(7,7,2))*math.pi*2
		for k=1,math.clamp(math.floor(size*(.8+hash(seed+Vector3.new(5,1,1)))),2,8) do
			local h=hash(seed+Vector3.new(k*5,k*.3,k*1.1))
			local a=throw+(h-.5)*3.4
			local y,z=around(a,r*(1.05+h*.8))
			local st=.12+h*.2
			chunk(p,base*CFrame.new(st*.4,y,z)*CFrame.Angles(h*3,h*5,h*2),Vector3.new(st,st*1.2,st*.9),material,slab)
		end
		-- At most two cracks out of the rim, none for a small crater: grooves of
		-- the torn ground's colour, three segments each that turn and narrow.
		local cracks=if size<3.2 then 0 else math.floor(hash(seed+Vector3.new(8,2,6))*3)
		local groove=under:Lerp(palette.dark,.35)
		for k=1,cracks do
			local h=hash(seed+Vector3.new(k*7,k*3,k))
			local a=spin+h*math.pi*2
			local len=r*(.4+h*.7)/3
			local y,z=around(a-spin,r*.92)
			-- (turned a quarter: the groove runs out from the rim, not along it)
			local at=base*CFrame.new(.015,y,z)*CFrame.Angles(a-math.pi/2,0,0)
			for seg=1,3 do
				local turn=math.rad((hash(seed+Vector3.new(k,seg*2.1,seg))-.5)*50)
				at=at*CFrame.Angles(turn,0,0)
				chunk(p,at*CFrame.new(0,0,len*.5),Vector3.new(.03,.16-seg*.035,len*1.05),Enum.Material.SmoothPlastic,groove)
				at=at*CFrame.new(0,0,len)
			end
		end
	else
		-- A crack / trench: the line itself dark, the ground on both sides
		-- broken into slabs pushed up and apart.
		-- (06/11) fewer, bigger slabs, thick and half sunk, their inner edge
		-- lifted out of the line (Studio: many small slabs read as a pile of
		-- cubes), and a few loose stones thrown along it.
		local width=(SHAPES[scar.kind].width or .3)
		local n=math.clamp(math.floor(2+size*.7),3,6)
		for k=1,n do
			local h=hash(seed+Vector3.new(k*3,k,k*.5))
			local z=(k/(n+1)-.5)*size*1.05
			local sideSign=if k%2==0 then 1 else -1
			local len=size/n*(1.15+h*.45)
			local w=math.min(math.max(.7,width*2+size*.14)*(.8+h*.45),1.1)
			local thick=.18+h*.14
			local at=base*CFrame.new(thick*.05,sideSign*(width*.5+w*.42),z)
			local cf=at*CFrame.Angles(sideSign*math.rad(12+h*16),0,0)*CFrame.Angles(0,math.rad((h-.5)*16),0)
			chunk(p,cf,Vector3.new(thick,w,len),material,if k%3==0 then under else slab)
		end
		for k=1,math.clamp(math.floor(size*.8),2,5) do
			local h=hash(seed+Vector3.new(k*5.3,k*.7,k*2.9))
			local sideSign=if h>.5 then 1 else -1
			local st=.12+h*.16
			chunk(p,base*CFrame.new(st*.35,sideSign*(width+.5+h*1.2),(h-.5)*size*.9)*CFrame.Angles(h*4,h*6,h*3),Vector3.new(st,st*1.3,st),material,slab)
		end
	end
end
local function draw(scar,class)
	local s=SHAPES[scar.kind]
	local p=scar.part
	local palette=WorldReaction.Classes[class] or WorldReaction.Classes.stone
	if s.round then
		p.Shape=Enum.PartType.Cylinder
		p.Size=Vector3.new(s.depth,scar.size,scar.size)
		p.CFrame=scar.frame
	else
		p.Shape=Enum.PartType.Block
		p.Size=Vector3.new(s.depth,s.width or .2,scar.size)
		p.CFrame=scar.frame
	end
	p.Color=if scar.kind=="wet" then Color3.fromRGB(40,52,64) elseif s.burn then palette.burn else palette.dark
	p.Transparency=s.transparency or 0
	-- (User 28/10: "it does not crack the ground, it prints something on it".)
	-- A crater, a gouge, a trench or a crack is drawn in RELIEF: the floor's own
	-- material is broken and lifted - a lip of tilted chunks round a crater, the
	-- slabs on both sides of a crack pushed up and apart - over the dark recess.
	if RELIEF[scar.kind] then relief(scar,palette) end
end
-- Leave (or deepen) a scar. Returns the scar entry.
-- (08/11, F7 tool: a crater floating 33 studs up, on the courtyard's invisible
-- boundary) A mark is drawn only on what the eye sees. An invisible collider
-- (the courtyard's Boundary, a field tree's box round its Blender mesh)
-- carries none; its wear still counts, so a tree still cracks and falls.
WorldReaction.INVISIBLE=.95
function WorldReaction.visible(part)
	return not (part and part:IsA("BasePart") and part.Transparency>=WorldReaction.INVISIBLE)
end
-- `size` (optional, 27/11): the mark's own width instead of the energy's (at
-- most SIZE_MAX): Lee's falling weights.
WorldReaction.SIZE_MAX=14
function WorldReaction.scar(c,kind,surface,position,normal,energy,along,class,size)
	if not SHAPES[kind] or not WorldReaction.visible(surface) then return nil end
	local w=state(c)
	-- The same mark close to an old one deepens it instead of stacking parts.
	for k=#w.scars,1,-1 do
		local old=w.scars[k]
		if old.kind==kind and old.surface==surface and (old.position-position).Magnitude<math.max(.8,old.size*.45) then
			-- (a mark made wider than its kind's, Lee's weights, never shrinks)
			old.size=math.min(math.max(SHAPES[kind].max,old.size),old.size+math.max(.15,scarSize(kind,energy)*.25))
			old.marks+=1
			old.energy=math.max(old.energy or 0,energy)
			old.expires=c.now+WorldReaction.life(old)
			if old.part then draw(old,old.class) end
			w.stats.merged+=1
			-- Most recent stays last: it is the freshest memory.
			table.remove(w.scars,k);table.insert(w.scars,old)
			return old
		end
	end
	-- (06/11, Studio: every Great Fireball left a crater AND a crack at its
	-- centre, slabs and dark lines piled in the bowl) One blow, one break: a
	-- crack inside a crater is the crater's; a new crater takes the cracks
	-- already in its bowl.
	if kind=="crack" or kind=="cut" or kind=="scratch" then
		for _,old in w.scars do
			if (old.kind=="crater" or old.kind=="gouge") and old.part and old.surface==surface and (old.position-position).Magnitude<old.size*.5 then return old end
		end
	elseif kind=="crater" then
		local reach=scarSize(kind,energy)*.5
		for k=#w.scars,1,-1 do
			local old=w.scars[k]
			if (old.kind=="crack" or old.kind=="cut" or old.kind=="scratch") and old.surface==surface and (old.position-position).Magnitude<reach then
				table.remove(w.scars,k);WorldReaction.fade(c,old)
			end
		end
	end
	local folder=folderOf(c)
	-- Clear of the surface: a flush mark z-fought into a dark ring outline.
	local lift=SHAPES[kind].depth*.5+.06
	local frame=surfaceFrame(position+normal*lift,normal,along)
	if not SHAPES[kind].round and not along then
		-- An unaimed crack runs in a direction drawn from where it is.
		frame=frame*CFrame.Angles(math.pi*2*hash(position),0,0)
	end
	local own=size
	size=if type(own)=="number" then math.clamp(own,SHAPES[kind].min,WorldReaction.SIZE_MAX) else scarSize(kind,energy)
	-- (06/11) craters of one size read as stamps: each its own, within a third
	if (kind=="crater" or kind=="gouge") and type(own)~="number" then size*=.74+hash(position+Vector3.new(3,1,7))*.34 end
	local entry={kind=kind,surface=surface,position=position,normal=normal,size=size,frame=frame,class=class,marks=1,at=c.now,
		energy=energy,floor=normal.Y>.6}
	entry.expires=c.now+WorldReaction.life(entry)
	if folder then
		local p=Instance.new("Part")
		p.Name="Scar "..kind;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
		p.Material=Enum.Material.SmoothPlastic
		p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
		entry.part=p
		draw(entry,class)
		p:SetAttribute("WorldScar",kind)
		p.Parent=folder
		if SHAPES[kind].cross then
			-- A crack branches once (a second thin line, same part budget: it
			-- is drawn as a child of the first and leaves with it).
			local branch=Instance.new("Part")
			branch.Name="Scar branch";branch.Anchored=true;branch.CanCollide=false;branch.CanQuery=false;branch.CanTouch=false;branch.CastShadow=false
			branch.Size=Vector3.new(p.Size.X,p.Size.Y,p.Size.Z*.55);branch.Color=p.Color;branch.Material=p.Material
			branch.CFrame=frame*CFrame.Angles(.5+hash(position+Vector3.one)*.6,0,0)*CFrame.new(0,0,p.Size.Z*.22)
			branch.Parent=p
		end
	end
	table.insert(w.scars,entry)
	w.stats.scars+=1
	if kind=="skid" then
		-- Skids have their own budget (a slide lays several): they never push
		-- a crater or a scorch out of the floor's.
		entry.expires=c.now+TUNE.Skid.Fade
		local n=0
		for _,s2 in w.scars do if s2.kind=="skid" then n+=1 end end
		while n>TUNE.Skid.Max do
			for k,s2 in w.scars do
				if s2.kind=="skid" then table.remove(w.scars,k);WorldReaction.fade(c,s2);n-=1;break end
			end
		end
	elseif entry.floor then
		-- The floor's own budget: the oldest floor mark leaves first.
		local n=0
		for _,s2 in w.scars do if s2.floor and s2.kind~="skid" then n+=1 end end
		while n>TUNE.MaxFloorScars do
			for k,s2 in w.scars do
				if s2.floor and s2.kind~="skid" then table.remove(w.scars,k);WorldReaction.fade(c,s2);n-=1;break end
			end
		end
	end
	evict(w.scars,TUNE.MaxScars)
	return entry
end
-- How long a mark stays: a heavy one (or one deepened again and again) for
-- the fight's big moments, a lesser one only for the exchange that made it.
function WorldReaction.life(scar)
	local major=(scar.energy or 0)>=TUNE.MajorEnergy or (scar.marks or 1)>=3
	return if major then TUNE.Fade.Major else TUNE.Fade.Minor
end
-- A mark leaving: it sinks back into the floor (fades) instead of popping.
local okTween,Tween=pcall(function() return game:GetService("TweenService") end)
if not okTween then Tween=nil end
function WorldReaction.fade(c,scar)
	local p=scar.part
	scar.part=nil
	if not p then return end
	if Tween and typeof and typeof(p)=="Instance" then
		local info=TweenInfo.new(TUNE.Fade.Out,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
		for _,d in p:GetDescendants() do
			if d:IsA("BasePart") then Tween:Create(d,info,{Transparency=1}):Play()
			elseif d:IsA("Decal") then Tween:Create(d,info,{Transparency=1}):Play() end
		end
		Tween:Create(p,info,{Transparency=1}):Play()
		task.delay(TUNE.Fade.Out+.05,function() p:Destroy() end)
	else
		p:Destroy()
	end
end
-- Once per server step: the marks whose time has come fade out.
function WorldReaction.step(c)
	local w=c.world
	if not w then return end
	for k=#w.scars,1,-1 do
		local scar=w.scars[k]
		if scar.expires and c.now>=scar.expires then
			table.remove(w.scars,k)
			WorldReaction.fade(c,scar)
			w.stats.faded=(w.stats.faded or 0)+1
		end
	end
end

-- ------------------------------------------------------------------ breaks
-- (27/11) Wood leaves planks, not cubes: a crate broken in the street read as
-- a crate still standing (the OUTILLEUR's image, 26/11).
local function rubble(c,at,size,color,material,direction,planks)
	local w=state(c)
	local folder=folderOf(c)
	if not folder then return end
	for k=1,TUNE.RubblePerBreak do
		local h=hash(at+Vector3.new(k,k*2,k*3))
		local a=(k/TUNE.RubblePerBreak+h*.3)*math.pi*2
		local r=size*(.5+h*.7)
		local push=direction*size*.6
		local s=size*(.22+h*.18)
		local p=Instance.new("Part")
		p.Name="Rubble";p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
		p.Color=color;p.Material=material
		if planks then
			-- a board of the broken box, lying or leaning where it fell
			-- out past the caved-in bottom (Studio 27/11: under it, they hid)
			local long=size*(1.1+h*.6)
			local out=size*(1.15+h*.55)
			p.Size=Vector3.new(size*.28,.22,long)
			p.CFrame=CFrame.new(Vector3.new(at.X+math.cos(a)*out+push.X*.5,at.Y+.15+h*.4,at.Z+math.sin(a)*out+push.Z*.5))*CFrame.Angles(0,a+math.pi/2+(h-.5),0)*CFrame.Angles((h-.5)*.5,0,(h-.3)*.35)
		else
			p.Size=Vector3.new(s,s*.7,s*.9)
			p.CFrame=CFrame.new(Vector3.new(at.X+math.cos(a)*r+push.X,at.Y+s*.3,at.Z+math.sin(a)*r+push.Z))*CFrame.Angles(h*3,a,h*2)
		end
		p.Parent=folder
		table.insert(w.rubble,{part=p})
	end
	evict(w.rubble,TUNE.MaxRubble)
end
-- ------------------------------------------------------------------ breaches
-- (27/11, François: « je veux des dégâts de combat, les maisons se cassent
-- lors des combats en ville ») A blow that weighs something on a house's
-- wall (a body thrown into it, a heavy that met it, a jutsu) bursts a hole in
-- it: a dark opening with its broken plaster and laths, boards hanging out of
-- its rim, rubble at the foot of the wall. A second blow close to it makes
-- it bigger. The hole is the duel's (its folder: gone when the duel ends,
-- the house whole again); the pieces flying out are the client's
-- ("housebreak", Client/HouseBreakFX).
local BREACH_DARK=Color3.fromRGB(34,26,22)
local BREACH_WOOD=Color3.fromRGB(104,74,50)
-- (pure) The size of the hole a blow of `energy` makes (studs across), and
-- grown by another blow.
function WorldReaction.breachSize(energy,old)
	local B=TUNE.Breach
	local fresh=math.clamp(B.Min+(energy-B.Energy)*B.Grow,B.Min,B.Max)
	if old then return math.min(B.Max,old+fresh*.45) end
	return fresh
end
-- The hole drawn: on the wall's face at `position`, `size` across.
local function drawBreach(b)
	-- (b.part is the drawing: evict destroys it; b.surface the wall)
	if b.part then b.part:Destroy() end
	local m=Instance.new("Model");m.Name="Breach"
	local n=b.normal
	local cf=CFrame.lookAt(b.position+n*.06,b.position+n*2)
	local size=b.size
	local tint=b.tint
	local h=hash(b.position)
	-- the opening: three dark slabs at odd angles make a ragged hole
	for k=0,2 do
		local hk=hash(b.position+Vector3.new(k*1.7,k*.9,k*2.3))
		local w,ht=size*(.62+hk*.3),size*(.5+hk*.28)
		chunk(m,cf*CFrame.new((hk-.5)*size*.18,(k-1)*size*.12,-.02*k)*CFrame.Angles(0,0,(h+k*.37)*1.4),
			Vector3.new(w,ht,.12),Enum.Material.SmoothPlastic,BREACH_DARK)
	end
	-- the wall's inside seen through it: two broken laths across the hole
	for k=0,1 do
		local hk=hash(b.position+Vector3.new(k*3.1,1,k))
		local lath=chunk(m,cf*CFrame.new((hk-.5)*size*.2,(k-.5)*size*.32,.05)*CFrame.Angles(0,0,(hk-.5)*.7),
			Vector3.new(size*(.55+hk*.3),.16,.14),Enum.Material.Wood,BREACH_WOOD:Lerp(BREACH_DARK,.35))
		lath.Name="Lath"
	end
	-- the rim: plaster shards and board ends standing out of the wall
	local count=7+math.floor(size)
	for k=1,count do
		local hk=hash(b.position+Vector3.new(k*.71,k*1.3,k*.53))
		local a=(k/count)*math.pi*2+hk*.5
		local r=size*(.42+hk*.12)
		local board=k%3==0
		local s=if board then Vector3.new(.22,.12+hk*.08,size*(.25+hk*.2)) else Vector3.new(size*(.16+hk*.14),size*(.12+hk*.1),.14+hk*.12)
		local at=cf*CFrame.new(math.cos(a)*r,math.sin(a)*r*.85,0)
		local piece=chunk(m,at*CFrame.Angles(if board then 0 else (hk-.5)*.9,if board then (hk-.5)*1.2 else (hk-.5)*.8,a+(hk-.5))
			*CFrame.new(0,0,if board then size*.12 else 0),
			s,if board then Enum.Material.WoodPlanks else Enum.Material.Plaster,
			if board then BREACH_WOOD else tint:Lerp(BREACH_DARK,.12+hk*.2))
		piece.Name=if board then "Board" else "Shard"
	end
	m.Parent=b.folder
	b.part=m
end
function WorldReaction.breach(c,part,position,normal,energy,direction)
	local B=TUNE.Breach
	if energy<B.Energy or math.abs(normal.Y)>.5 then return nil end
	local folder=folderOf(c)
	if not folder then return nil end
	local w=state(c)
	-- the face of the wall: put the hole on it, not inside the part
	local n=Vector3.new(normal.X,0,normal.Z).Unit
	for _,old in w.breaches do
		if old.surface==part and (old.position-position).Magnitude<old.size*.6 then
			old.size=WorldReaction.breachSize(energy,old.size)
			old.marks+=1
			drawBreach(old)
			c:pushImpact(position,"housebreak",true,{normal=n,size=old.size,tint=old.tint,direction=direction or -n,again=true})
			return old
		end
	end
	local tint=part:GetAttribute("WorldTint")
	if typeof(tint)~="Color3" then tint=part.Color end
	local b={surface=part,position=position,normal=n,size=WorldReaction.breachSize(energy),tint=tint,folder=folder,marks=1,at=c.now}
	drawBreach(b)
	table.insert(w.breaches,b)
	evict(w.breaches,B.Count)
	w.stats.breaches=(w.stats.breaches or 0)+1
	-- what fell at the foot of the wall: boards and plaster lying there
	local ok,ground=pcall(function() return workspace:Raycast(position+n*1.2,Vector3.new(0,-40,0),c:rayParams(true)) end)
	if not ok then ground=nil end
	if ground then rubble(c,ground.Position+n*.4,math.clamp(b.size*.4,.8,2),tint,Enum.Material.Plaster,n,true) end
	c:pushImpact(position,"housebreak",true,{normal=n,size=b.size,tint=tint,direction=direction or -n})
	return b
end

-- (18/12, the CM's pilot) A body went into the hole: it opens to the body's
-- size (`size` studs across at least), the wall bursts again.
function WorldReaction.widen(c,b,size,direction)
	if not b or not b.folder then return b end
	b.size=math.max(b.size,size)
	b.marks+=1
	drawBreach(b)
	c:pushImpact(b.position,"housebreak",true,{normal=b.normal,size=b.size,tint=b.tint,direction=direction or -b.normal,again=true,body=true})
	return b
end

-- A tall part (a trunk) falls away from the blow; a squat one (a boulder)
-- shatters into a low mound. Either way what is left is low: it no longer
-- hides a body, stops a blade at head height or takes a wall splat.
function WorldReaction.breakPart(c,part,rec,at,direction)
	local w=state(c)
	rec.state="Broken";rec.integrity=0
	part:SetAttribute("WorldState","Broken");part:SetAttribute("WorldIntegrity",0)
	w.stats.breaks+=1
	-- The marks it carried belonged to the old shape: they go with it (the
	-- rubble and the stump are its memory now).
	for k=#w.scars,1,-1 do
		local scar=w.scars[k]
		if scar.surface==part then
			if scar.part then scar.part:Destroy() end
			table.remove(w.scars,k)
		end
	end
	local flat=Vector3.new(direction.X,0,direction.Z)
	flat=if flat.Magnitude>.05 then flat.Unit else Vector3.xAxis
	local size,cf=part.Size,part.CFrame
	local bottom=cf.Position.Y-size.Y/2
	if size.Y>math.max(size.X,size.Z)*2 then
		local cut=TUNE.StumpHeight
		local base=Vector3.new(cf.Position.X,bottom,cf.Position.Z)
		part.Size=Vector3.new(size.X,cut,size.Z)
		part.CFrame=CFrame.new(base+Vector3.new(0,cut/2,0))*cf.Rotation
		-- The rest of the trunk (and everything it carries) tips over the cut.
		local pivot=CFrame.new(base+Vector3.new(0,cut,0))
		local axis=Vector3.yAxis:Cross(flat).Unit
		local fall=pivot*CFrame.fromAxisAngle(axis,math.rad(84))*pivot:Inverse()
		local log=Instance.new("Part")
		log.Name="Fallen "..part.Name;log.Anchored=true;log.CanCollide=false;log.CanQuery=false;log.CanTouch=false
		log.Size=Vector3.new(size.X,size.Y-cut,size.Z);log.Color=part.Color;log.Material=part.Material
		log.CFrame=fall*CFrame.new(base+Vector3.new(0,cut+(size.Y-cut)/2,0))
		log.Parent=folderOf(c) or part
		for _,child in part:GetChildren() do
			if child:IsA("BasePart") then child.CFrame=fall*child.CFrame;child.CanCollide=false end
		end
		WorldReaction.scar(c,"crater",nil,base+flat*(size.Y*.55),Vector3.yAxis,40,flat,"earth")
	else
		-- (27/11) a wooden box (a crate, a barrel, a bench) caves in: its
		-- bottom boards stay, low and askew, the rest is planks around it; a
		-- stone one keeps its mound
		local wood=rec.class=="wood"
		local keep=if wood then TUNE.MoundShare*.4 else TUNE.MoundShare
		local spread=if wood then .78 else .9
		part.Size=Vector3.new(size.X*spread,size.Y*keep,size.Z*spread)
		local askew=if wood then CFrame.Angles(math.rad(7)*flat.Z,0,-math.rad(7)*flat.X) else CFrame.identity
		part.CFrame=CFrame.new(Vector3.new(cf.Position.X,bottom+size.Y*keep/2,cf.Position.Z))*askew*cf.Rotation
		for _,child in part:GetChildren() do
			if child:IsA("BasePart") then
				child.Size*=.55;child.CanCollide=false
				child.CFrame=CFrame.new(Vector3.new(child.Position.X,bottom+child.Size.Y*.4,child.Position.Z)+flat*size.X*.4)*child.CFrame.Rotation
			end
		end
	end
	part.Color=WorldReaction.Classes[rec.class].dark:Lerp(rec.color,.5)
	local squatWood=rec.class=="wood" and not (size.Y>math.max(size.X,size.Z)*2)
	rubble(c,Vector3.new(at.X,bottom,at.Z),math.max(1,math.min(size.X,size.Z)*.5),part.Color,part.Material,flat,squatWood)
	c:pushImpact(at,"worldbreak",true,{normal=-flat,material=rec.class,direction=flat})
end

-- ------------------------------------------------------------------ impacts
-- hit: {part, position, normal, energy, contact, element, direction, source}
-- Returns {class, scar, wear, state, broken} or nil (no material: a body, a
-- prop without a class, or too little energy to mark anything).
function WorldReaction.impact(c,hit)
	local part=hit.part
	if not part or not part.Parent or part:GetAttribute("WorldScar") then return nil end
	local rec=WorldReaction.record(c,part)
	if not rec then return nil end
	local w=state(c)
	local energy=hit.energy or 0
	local contact=hit.contact or "blunt"
	local profile=WorldReaction.Classes[rec.class]
	local answer=profile[contact] or profile.blunt
	local element=hit.element and WorldReaction.Elements[hit.element]
	w.stats.impacts+=1
	if energy<TUNE.MinEnergy then return nil end
	if profile.breach then
		-- (27/11, the OUTILLEUR's robot: 24 houses opened in two duels, 16 by
		-- the bot's blows that only met a wall) a house opens to a body thrown
		-- into it and to a jutsu; a blow of the fist only when it is huge
		if hit.strike and energy<Config.World.Breach.StrikeEnergy then return nil end
		local hole=WorldReaction.breach(c,part,hit.position,hit.normal or Vector3.zAxis,energy,hit.direction)
		return {class=rec.class,scar=if hole then "breach" else nil,wear=0,state=rec.state,broken=false,breach=hole}
	end
	local normal=hit.normal or Vector3.yAxis
	local position=hit.position
	local direction=hit.direction or -normal
	-- The mark of the contact, then the mark of the element. The floor keeps
	-- only what weighed something (TUNE.GroundEnergy / GroundElement): the
	-- arena tells the fight without turning into a minefield. A zone (a
	-- burning patch) leaves its element's mark, never a crater.
	local scar=answer.scar
	local floor=normal.Y>.6
	local entry=nil
	if scar and not hit.zone and (not floor or energy>=TUNE.GroundEnergy) then
		entry=WorldReaction.scar(c,scar,part,position,normal,energy,if contact=="slash" or contact=="energy" then direction else nil,rec.class)
	end
	if element and element.scar and (not floor or energy>=TUNE.GroundElement) then WorldReaction.scar(c,element.scar,part,position+normal*.02,normal,energy,nil,rec.class) end
	if contact=="pierce" and (rec.class=="wood" or rec.class=="earth") then
		-- A blade that stays: a world fact (an anchor a technique can read).
		table.insert(w.embeds,{position=position,normal=normal,part=part,owner=hit.source,at=c.now})
		w.stats.embeds+=1
		while #w.embeds>TUNE.MaxEmbeds do table.remove(w.embeds,1) end
	end
	-- Wear.
	local wear=energy*answer.wear
	if element then wear+=energy*(element.wear[rec.class] or 0)*.5 end
	local result={class=rec.class,scar=scar,element=hit.element,wear=wear,state=rec.state,broken=false}
	if rec.state=="Broken" or rec.max==math.huge or wear<=0 then return result end
	rec.integrity=math.max(0,rec.integrity-wear)
	local share=rec.integrity/rec.max
	part:SetAttribute("WorldIntegrity",math.floor(share*100+.5)/100)
	if rec.state=="Intact" and share<=TUNE.CrackedShare then
		rec.state="Cracked";part:SetAttribute("WorldState","Cracked")
		part.Color=rec.color:Lerp(profile.dark,.35)
	end
	if share<=0 then
		if rec.breakable then
			WorldReaction.breakPart(c,part,rec,position,direction)
			result.broken=true
		else
			-- A structural surface (the stadium wall, the floor) never goes:
			-- it keeps a sliver and carries its marks.
			rec.integrity=rec.max*.02
		end
	end
	result.state=rec.state
	return result
end

-- ------------------------------------------------------------------ hooks
-- A body carried into a surface (a wall splat, a knockback into a tree).
-- `velocity` (optional): the body's flight, the way a broken trunk falls.
-- Returns the impact result.
function WorldReaction.body(c,a,hit,speed,velocity)
	if speed<TUNE.BodySpeed then return nil end
	-- A body pressed against the same surface frame after frame hit it once.
	if a.worldHitPart==hit.Instance and c.now-(a.worldHitAt or -1)<TUNE.BodyRepeat then return nil end
	a.worldHitPart=hit.Instance;a.worldHitAt=c.now
	local energy=speed*TUNE.BodyEnergy
	local result=WorldReaction.impact(c,{part=hit.Instance,position=hit.Position,normal=hit.Normal,energy=energy,contact="blunt",
		direction=if velocity and velocity.Magnitude>.1 then velocity.Unit else -hit.Normal,source=a.reactionSource and a.reactionSource.id})
	if result and result.broken then state(c).stats.smash+=1 end
	return result
end
-- A body slammed onto the floor (spike, landed slam).
function WorldReaction.landing(c,a,hit,fall)
	if fall<TUNE.LandingSpeed then return nil end
	if a.worldHitPart==hit.Instance and c.now-(a.worldHitAt or -1)<TUNE.BodyRepeat then return nil end
	a.worldHitPart=hit.Instance;a.worldHitAt=c.now
	return WorldReaction.impact(c,{part=hit.Instance,position=Vector3.new(a.root.Position.X,hit.Position.Y,a.root.Position.Z),normal=hit.Normal,
		energy=fall*TUNE.BodyEnergy,contact="blunt",source=a.reactionSource and a.reactionSource.id})
end
-- (06/11) A blow that throws a body (a knockback, a launcher, a heavy) tears
-- the ground where its feet were: a crack for a push, a small crater for a
-- launch up. Only blows strong enough (TUNE.Blow.Speed) and grounded bodies.
local BLOW_EVERY=1.5
function WorldReaction.blow(c,a,velocity,kind)
	if not velocity or a.airborne then return nil end
	local speed=velocity.Magnitude
	-- a body taken off its feet (a sweep) hits the ground even when the blow is slow
	-- (06/11, user: « les fissures noires reviennent trop souvent ») a plain
	-- push needs a big one now (half again the launch threshold), and a body
	-- tears the ground at most once in BLOW_EVERY seconds.
	local need=if kind=="Knockdown" then TUNE.Blow.Speed*.4 elseif kind=="Knockback" then TUNE.Blow.Speed*1.5 else TUNE.Blow.Speed
	if speed<need or c.now-(a.blowMarkAt or -math.huge)<BLOW_EVERY then return nil end
	local hit=workspace:Raycast(a.root.Position,Vector3.new(0,-4.2,0),c:rayParams(true))
	if not hit or hit.Normal.Y<.6 then return nil end
	local rec=WorldReaction.record(c,hit.Instance)
	if not rec then return nil end
	a.blowMarkAt=c.now
	local flat=Vector3.new(velocity.X,0,velocity.Z)
	local up=kind=="Launched" or velocity.Y>flat.Magnitude
	local energy=math.max(speed*TUNE.Blow.Energy,if kind=="Knockdown" then 40 else 0)
	return WorldReaction.scar(c,if up then "crater" else "crack",hit.Instance,hit.Position,hit.Normal,energy,
		if flat.Magnitude>.1 then flat.Unit else nil,rec.class)
end
-- (06/11) A body sliding on the floor ploughs it: a skid mark every
-- TUNE.Skid.Every seconds along its slide.
function WorldReaction.skid(c,a,skid)
	local speed=skid.Magnitude
	if speed<TUNE.Skid.Speed or c.now-(a.skidMarkAt or -1)<TUNE.Skid.Every then return nil end
	a.skidMarkAt=c.now
	local hit=workspace:Raycast(a.root.Position,Vector3.new(0,-4.2,0),c:rayParams(true))
	if not hit or hit.Normal.Y<.6 then return nil end
	local rec=WorldReaction.record(c,hit.Instance)
	if not rec then return nil end
	return WorldReaction.scar(c,"skid",hit.Instance,hit.Position-skid.Unit*.6,hit.Normal,speed*2,skid.Unit,rec.class)
end
-- (06/11, user: « beaucoup d'attaques restent dans le ciel et pas sur le
-- sol ») A big thing that lands ON A BODY (a Great Fireball, a Water Dragon,
-- an Earth Dragon, a Rasengan's wave...) used to leave nothing: only a flight
-- that reached a surface marked the world. The ground under the body takes
-- the blow now, by the same rules (contact, element, the floor's threshold).
function WorldReaction.below(c,position,energy,contact,element,direction)
	local hit=workspace:Raycast(position+Vector3.new(0,1,0),Vector3.new(0,-9,0),c:rayParams(true))
	if not hit or hit.Normal.Y<.6 then return nil end
	return WorldReaction.impact(c,{part=hit.Instance,position=hit.Position,normal=hit.Normal,energy=energy,contact=contact or "blunt",
		element=element,direction=direction})
end
function WorldReaction.projectileOnBody(c,p,position)
	local declared=p.world or (p.family and p.family.World) or WorldReaction.Projectiles[p.kind]
	local big=(p.radius or 0)>=1.2 or p.heavy or (declared and declared.element)
	if not big then return nil end
	local contact=declared and declared.contact or "blunt"
	if contact=="pierce" or contact=="slash" then contact="blunt" end
	local element=(declared and declared.element) or (if p.infusion and WorldReaction.Elements[p.infusion] then p.infusion else nil)
	local energy=(p.damage or 2)*TUNE.ProjectileEnergy+(p.radius or 0)*6
	return WorldReaction.below(c,position,energy,contact,element,p.direction)
end
-- A projectile reached a surface.
function WorldReaction.projectile(c,p,hit)
	local declared=p.world or (p.family and p.family.World) or WorldReaction.Projectiles[p.kind]
	local contact=declared and declared.contact or (if (p.radius or 0)>1.2 then "blunt" else "pierce")
	local element=(declared and declared.element) or (if p.infusion and WorldReaction.Elements[p.infusion] then p.infusion else nil)
	local energy=(p.damage or 2)*TUNE.ProjectileEnergy+(p.radius or 0)*6
	return WorldReaction.impact(c,{part=hit.Instance,position=hit.Position,normal=hit.Normal,energy=energy,contact=contact,element=element,
		direction=p.direction,source=p.a and p.a.id})
end
-- A strike whose swing met no body: if the world is in front of it, the world
-- takes it (a heavy blow into a trunk, a lightning thrust into stone).
function WorldReaction.strike(c,a,pending)
	local spec=pending.spec or {}
	local declared=spec.world
	if declared==false then return nil end
	local reach=(spec.contact or 3.6)+(spec.range or 4)*.4
	local look=a.root.CFrame.LookVector
	local from=a.root.Position+Vector3.new(0,.6,0)
	local hit=workspace:Raycast(from,look*reach,c:rayParams(true))
	-- Low props (a crate) sit under a chest-high swing: a kick finds them.
	if not hit or math.abs(hit.Normal.Y)>.6 then
		hit=workspace:Raycast(from-Vector3.new(0,2.2,0),look*reach,c:rayParams(true))
		if hit and not hit.Instance:GetAttribute("WorldBreakable") then hit=nil end
	end
	if not hit or math.abs(hit.Normal.Y)>.6 then return nil end
	local contact=(declared and declared.contact) or WorldReaction.StrikeKinds[spec.kind or ""] or "blunt"
	local heavy=Config.World.HeavyKinds[spec.kind or ""] or spec.reaction=="Knockdown" or spec.reaction=="Launched"
	local energy=(spec.damage or 4)*TUNE.StrikeEnergy*(if heavy then 1.6 else 1)
	return WorldReaction.impact(c,{part=hit.Instance,position=hit.Position,normal=hit.Normal,energy=energy,contact=contact,
		element=(declared and declared.element) or spec.element,direction=look,source=a.id,strike=true})
end
-- A burning (or otherwise elemental) zone marks the ground under it.
function WorldReaction.zone(c,position,radius,element)
	if not WorldReaction.Elements[element or ""] then return nil end
	local hit=workspace:Raycast(position+Vector3.new(0,2,0),Vector3.new(0,-8,0),c:rayParams(true))
	if not hit then return nil end
	return WorldReaction.impact(c,{part=hit.Instance,position=hit.Position,normal=hit.Normal,energy=radius*TUNE.ZoneEnergy,contact="blast",element=element,zone=true})
end
-- (06/11, user: « vérifie aussi le dégât au sol de toutes les attaques… il y a
-- beaucoup d'attaques qui restent dans le ciel et pas sur le sol ») The ground
-- audit (tools/studio/probes/ground_audit_server.luau, every strike and jutsu
-- of the eight fighters) found whole jutsu that left the arena clean: the
-- floor was only marked when a flight or a thrown body reached it. Now every
-- contact that weighs something marks the ground UNDER it, whatever it met:
-- one table read from Combat:pushImpact, by the contact's style, or by its
-- kind for a family look. {scar, energy, element, line=along its direction,
-- heavy=only the heavy version, foot=at the caster's feet (owner) instead
-- of the contact's point}. A contact high in the air (no floor within 9
-- studs) leaves nothing: it did not reach the ground.
WorldReaction.ContactMarks={
	-- (06/11) no crack for a combo's last light blow any more: a crack on
	-- every third hit covered the floor in black lines
	slam={"crater",62},landing={"crack",44},
	chidori={"trench",72,"lightning",line=true,heavy=true,foot=true},
	rasengan={"crater",80},uzumaki={"crack",46},sandburial={"crater",56},summon={"crater",96},
	gate={"crater",52,foot=true},awaken={"crack",58,foot=true},rotation={"crater",66,foot=true},
	trigram={"crack",52,foot=true},greatgust={"furrow",60,"wind",line=true},cyclone={"furrow",44,"wind"},
	crush={"crater",52,heavy=true},sandwall={"crack",46},
}
WorldReaction.KindMarks={
	-- family looks (SealJutsu Kind): explosions, earth, sand, summons
	fireball={"crater",70,"fire"},clay={"crater",72,"fire"},clonepop={"crack",50},
	earthwall={"crack",58},earthhand={"crater",56},earthdragon={"trench",76,line=true},
	sandarm={"trench",60,line=true},sandspike={"crater",54},quicksand={"crater",44},
	toadwater={"crater",90,"water"},hasangeki={"furrow",58,line=true},lightning={"cut",46,"lightning",line=true},
}
local function actorById(c,id)
	if id==nil then return nil end
	for _,x in c.actors or {} do if x.id==id then return x end end
	return nil
end
-- The ground under `position` takes a mark of `kind` (and its element's).
function WorldReaction.ground(c,position,kind,energy,along,element)
	local hit=workspace:Raycast(position+Vector3.new(0,1,0),Vector3.new(0,-9,0),c:rayParams(true))
	if not hit or hit.Normal.Y<.6 or hit.Instance:GetAttribute("WorldScar") then return nil end
	local rec=WorldReaction.record(c,hit.Instance)
	if not rec then return nil end
	state(c).stats.impacts+=1
	local entry=WorldReaction.scar(c,kind,hit.Instance,hit.Position,hit.Normal,energy,along,rec.class)
	local el=element and WorldReaction.Elements[element]
	if el and el.scar then WorldReaction.scar(c,el.scar,hit.Instance,hit.Position+hit.Normal*.02,hit.Normal,energy*.8,nil,rec.class) end
	return entry
end
function WorldReaction.contact(c,entry)
	local style=entry.style
	local spec=WorldReaction.ContactMarks[style or ""]
	if (style=="look" or style=="cast") and entry.kind then spec=WorldReaction.KindMarks[entry.kind] end
	if not spec or (spec.heavy and not entry.heavy) or not entry.position then return nil end
	local position=entry.position
	local owner=actorById(c,entry.owner)
	if spec.foot and owner and owner.root then position=owner.root.Position end
	local along=nil
	if spec.line then
		local d=entry.direction
		if typeof(d)~="Vector3" and owner and owner.root then d=owner.root.CFrame.LookVector end
		if typeof(d)=="Vector3" then
			d=Vector3.new(d.X,0,d.Z)
			if d.Magnitude>.05 then along=d.Unit end
		end
		-- a line runs ahead of where it starts
		if along and spec.foot then position+=along*2.2 end
	end
	return WorldReaction.ground(c,position,spec[1],spec[2],along,spec[3])
end
-- What the world still remembers (inspect, audit, perception later).
function WorldReaction.summary(c)
	local w=state(c)
	local cracked,broken=0,0
	for _,rec in w.parts do
		if rec.state=="Cracked" then cracked+=1 elseif rec.state=="Broken" then broken+=1 end
	end
	return {scars=#w.scars,rubble=#w.rubble,embeds=#w.embeds,cracked=cracked,broken=broken,stats=table.clone(w.stats)}
end

return WorldReaction
