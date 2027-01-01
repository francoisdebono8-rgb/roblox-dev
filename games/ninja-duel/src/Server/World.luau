local World = {}
local Animation=require(script.Parent.Animation)
local Looks=require(script.Parent.Looks)
local LookMeshes=require(script.Parent.LookMeshes)
local ArenaMeshes=require(script.Parent.ArenaMeshes)
local Face=require(game:GetService("ReplicatedStorage").NinjaDuel.Face)
local Appearance=require(game:GetService("ReplicatedStorage").NinjaDuel.Appearance)
local Fighters=require(game:GetService("ReplicatedStorage").NinjaDuel.Fighters)
local function part(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, cf
	p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
	p.Anchored, p.TopSurface, p.BottomSurface = true, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
World.part = part
-- --------------------------------------------------------------- arena
-- The Konoha Chunin Exam finals stadium, as close as the block toolkit allows:
-- a round field of packed earth and grass, bushes along the foot of a very tall
-- circular wall of pale panels (the wall fighters run up), a few big trees on
-- the field, spectator stands crowning the wall under white pavilions with
-- golden roofs, the larger Kage box, the participants' balcony and the gate.
-- Combat contract: flat floor at the origin plane; the wall segments are the
-- NinjaWall surfaces just outside the fighters' round limit.
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
local PALETTE={
	grass=rgb(104,136,70),grassDark=rgb(84,116,58),earth=rgb(178,152,110),earthDark=rgb(150,126,92),
	wall=rgb(218,216,196),wallSeam=rgb(178,180,160),wallBand=rgb(196,198,178),
	brick=rgb(152,74,52),brickDark=rgb(118,56,40),plaster=rgb(238,236,226),
	roof=rgb(222,164,58),roofDark=rgb(176,120,38),trim=rgb(70,62,56),wood=rgb(120,84,54),woodDark=rgb(84,58,38),
	leaf=rgb(70,112,58),leafDark=rgb(52,90,48),bark=rgb(96,70,50),
}
-- The Chunin Exam finals stadium at a believable scale for 12-year-olds: about
-- 58 body heights across (the anime's proportions), walls about 15 tall. A
-- long open floor for range, pursuit and blades; the wall is a destination,
-- not the edge of every exchange (convergence 2 addendum, DEC-015).
World.WALL_RADIUS=145
local function deco(parent,name,size,cf,color,material,shape)
	local p=part(parent,name,size,cf,color,material)
	p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
	if shape then p.Shape=shape end
	return p
end
-- A flat disc lying on the floor (cylinder axis pointing up).
local function disc(parent,name,radius,y,center,color,material)
	local p=deco(parent,name,Vector3.new(.06,radius*2,radius*2),CFrame.new(center+Vector3.new(0,y,0))*CFrame.Angles(0,0,math.pi/2),color,material,Enum.PartType.Cylinder)
	-- The ground the eye sees (a flat skin over the floor, out of queries):
	-- broken ground takes its material and colour (WorldReaction.skinAt).
	pcall(function() game:GetService("CollectionService"):AddTag(p,"NinjaGroundSkin") end)
	return p
end
local function label(target,face,text,color,font)
	local gui=Instance.new("SurfaceGui");gui.Face=face;gui.CanvasSize=Vector2.new(400,400);gui.LightInfluence=1;gui.Parent=target
	local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text=text;t.TextColor3=color
	t.Font=font or Enum.Font.GothamBlack;t.TextScaled=true;t.Parent=gui
	return gui
end
local function spectator(folder,at,facing,seed,still)
	local parent=Instance.new("Model");parent.Name=if still then "Spectator" else "SpectatorFigure";parent.Parent=folder
	local tones={rgb(70,96,74),rgb(70,86,120),rgb(120,70,62),rgb(140,120,90),rgb(96,80,110),rgb(60,64,72),rgb(150,140,128),rgb(86,104,76)}
	local skin={rgb(232,198,166),rgb(204,166,136),rgb(176,134,104)}
	local body=deco(parent,"Spectator",Vector3.new(1.3,2.0,.9),CFrame.lookAt(at+Vector3.new(0,1.0,0),at+Vector3.new(0,1.0,0)+facing),tones[seed%#tones+1],Enum.Material.SmoothPlastic)
	body.CastShadow=false
	local head=deco(parent,"SpectatorHead",Vector3.new(.95,.95,.95),body.CFrame*CFrame.new(0,1.45,0),skin[seed%#skin+1],Enum.Material.SmoothPlastic,Enum.PartType.Ball)
	head.CastShadow=false
	if still then return end
	deco(parent,"SpectatorHair",Vector3.new(1.0,.45,1.0),head.CFrame*CFrame.new(0,.28,.05),if seed%4==0 then rgb(220,190,120) else rgb(36,30,28),Enum.Material.SmoothPlastic).CastShadow=false
end
local function tree(parent,at,height,spread,meshes)
	-- Field trees: a real trunk (cover and line of sight) under a loose crown.
	local trunk=part(parent,"Field tree",Vector3.new(2.6,height,2.6),CFrame.new(at+Vector3.new(0,height/2,0)),PALETTE.bark,Enum.Material.Wood)
	trunk.Shape=Enum.PartType.Block
	-- (EMB-004) The trunk carries its crown and branches (they fall with it)
	-- and may break.
	trunk:SetAttribute("WorldBreakable",true)
	parent=trunk
	if meshes then
		-- The Blender crown (stage 5), carried by the trunk like the balls.
		ArenaMeshes.place(trunk,"Crown",CFrame.new(at+Vector3.new(0,height+spread*.3,0))*CFrame.Angles(0,(at.X*.13+at.Z*.07)%6.28,0),spread/10)
		return trunk
	end
	local crown=deco(parent,"Crown",Vector3.new(spread*2,spread*1.4,spread*2),CFrame.new(at+Vector3.new(0,height+spread*.3,0)),PALETTE.leaf,Enum.Material.Grass,Enum.PartType.Ball)
	crown.Size=Vector3.one*spread*1.9
	for k=0,4 do
		local a=k/5*math.pi*2
		deco(parent,"Crown",Vector3.one*spread*(1.1+(k%2)*.25),CFrame.new(at+Vector3.new(math.sin(a)*spread*.75,height-spread*.1+(k%3)*.8,math.cos(a)*spread*.75)),
			if k%2==0 then PALETTE.leafDark else PALETTE.leaf,Enum.Material.Grass,Enum.PartType.Ball)
	end
	for k=0,2 do
		local a=k/3*math.pi*2+.4
		deco(parent,"Branch",Vector3.new(.9,spread*1.1,.9),CFrame.new(at+Vector3.new(0,height*.72,0))*CFrame.Angles(0,a,math.rad(48))*CFrame.new(0,spread*.5,0),PALETTE.bark,Enum.Material.Wood)
	end
	return trunk
end
-- A white pavilion with a golden curved roof sitting on the stands.
local function pavilion(parent,cf,width,depth,height,tiers)
	deco(parent,"Pavilion",Vector3.new(width,height,depth),cf*CFrame.new(0,height/2,0),PALETTE.plaster,Enum.Material.SmoothPlastic)
	for k=-math.floor(width/6),math.floor(width/6) do
		deco(parent,"Window",Vector3.new(2.6,height*.38,.2),cf*CFrame.new(k*5.2,height*.58,-depth/2-.05),PALETTE.trim,Enum.Material.SmoothPlastic)
	end
	deco(parent,"Base trim",Vector3.new(width+.4,.8,depth+.4),cf*CFrame.new(0,.4,0),PALETTE.trim,Enum.Material.Wood)
	local y=height
	for tier=1,tiers do
		local w=width+6-tier*3;local d=depth+6-tier*3
		local pitch=math.rad(24)
		for _,side in {-1,1} do
			deco(parent,"Roof",Vector3.new(w,.9,d/2+1),cf*CFrame.new(0,y+1.1,side*(d/4))*CFrame.Angles(side*-pitch,0,0),PALETTE.roof,Enum.Material.SmoothPlastic)
			-- Up-turned eaves at the four corners.
			for _,ex in {-1,1} do
				deco(parent,"Eave",Vector3.new(2.2,.7,2.2),cf*CFrame.new(ex*(w/2-.6),y+.4,side*(d/2+.4))*CFrame.Angles(side*math.rad(-20),0,ex*math.rad(18)),PALETTE.roofDark,Enum.Material.SmoothPlastic)
			end
		end
		deco(parent,"Ridge",Vector3.new(w+.6,.7,.9),cf*CFrame.new(0,y+1.1+math.tan(pitch)*(d/4)+.6,0),PALETTE.roofDark,Enum.Material.SmoothPlastic)
		if tier<tiers then
			deco(parent,"Upper storey",Vector3.new(w-6,4,d-6),cf*CFrame.new(0,y+3.6,0),PALETTE.plaster,Enum.Material.SmoothPlastic)
			y+=4.6
		end
	end
end
-- (14/11) The game's one light (Shared/Look), the same the client holds:
-- this used to be another afternoon (sun at 14.6, its own grade and bloom),
-- replicated a second after the client's look and overwritten again.
local function atmosphere()
	local okLook,Look=pcall(require,game:GetService("ReplicatedStorage"):WaitForChild("NinjaDuel"):WaitForChild("Look"))
	if okLook and Look then Look.apply(game:GetService("Lighting"),workspace:FindFirstChildOfClass("Terrain")) end
end
World.atmosphere=atmosphere
-- --------------------------------------------- the stadium, Blender pass 2
-- (User 29/10 17:01-17:03, with reference pictures.) Inside, one tall smooth
-- wall of pale concrete panels; outside, the red domed bowl; the spectators
-- only in the buildings on the north rim; a sandy field with grass patches
-- and tufts, bushes and trees along the wall, the middle open (no posts,
-- crates, rocks or lanterns). Gameplay parts are the same as the part-built
-- stadium: the floor, the wall-run panels and their invisible cap, the
-- participants' balcony, the field trees' trunks (cover, breakable).
local WING_W,WING_TIERS=50,4
local function wingSeats()
	local out={}
	for i=0,WING_TIERS-1 do
		local y=2+(i+1)*1.25
		local z=-8.4+i*2.9+1.0
		local x=-WING_W/2+2
		while x<=WING_W/2-2 do table.insert(out,Vector3.new(x,y,z));x+=2.3 end
	end
	return out
end
local function dressedArena(folder,decor,origin)
	local R=World.WALL_RADIUS
	local wallH,height=40,76
	local top=wallH+1.2
	local function asset(name,cf,scale) return ArenaMeshes.place(decor,name,cf,scale) end
	local rand=Random.new(29)
	-- Light packed earth (user 29/10 17:36-17:45: less sand, a bit more earth,
	-- light like the references, no layered patches), round so it stops under
	-- the bowl (Server/WorldReaction reads its material for broken ground).
	local floor=part(folder,"Training floor",Vector3.new(2,2*(R+28),2*(R+28)),CFrame.new(origin-Vector3.new(0,1,0))*CFrame.Angles(0,0,math.pi/2),rgb(184,158,114),Enum.Material.SmoothPlastic)
	floor.Shape=Enum.PartType.Cylinder
	-- (06/11) The floor became SmoothPlastic for its look (29/10) and
	-- WorldReaction stopped reading it as earth: from then on the arena kept
	-- no mark at all (impacts=0 in Studio). It declares its class.
	floor:SetAttribute("WorldMaterial","earth")
	-- Its grain: the earth texture at half strength over the light colour
	-- (17:42-17:45: "un mix" of the flat light ground and the textured one).
	local grain=part(decor,"Floor grain",floor.Size,floor.CFrame+Vector3.new(0,.012,0),rgb(196,172,128),Enum.Material.Ground)
	grain.Shape=Enum.PartType.Cylinder;grain.Transparency=.5
	grain.CanCollide=false;grain.CanQuery=false;grain.CanTouch=false;grain.CastShadow=false
	part(decor,"Village ground",Vector3.new(1700,2,1700),CFrame.new(origin-Vector3.new(0,1.3,0)),rgb(84,120,62),Enum.Material.Grass).CanCollide=false
	-- The wall-run panels and the cap above them (invisible: the meshes show).
	local segments=116
	local width=2*math.pi*(R+1)/segments+.3
	for k=0,segments-1 do
		local a=k/segments*math.pi*2
		local dir=Vector3.new(math.sin(a),0,math.cos(a))
		local at=origin+dir*(R+1)+Vector3.new(0,wallH/2,0)
		local look=CFrame.lookAt(at,origin+Vector3.new(0,wallH/2,0))
		local w=part(folder,"Boundary",Vector3.new(width,wallH,2),look,PALETTE.wall,Enum.Material.Concrete)
		w:SetAttribute("NinjaWall",true);w.Transparency=1;w.CastShadow=false
		local cap=part(folder,"Boundary cap",Vector3.new(width,height-wallH,2),look*CFrame.new(0,height/2,0),PALETTE.wall,Enum.Material.SmoothPlastic)
		cap.Transparency=1;cap.CanQuery=false;cap.CanTouch=false;cap.CastShadow=false
	end
	for k=0,7 do
		local slice=CFrame.new(origin)*CFrame.Angles(0,k*math.pi/4,0)
		asset("WallSector",slice);asset("ShellSector",slice)
	end
	-- North rim: the hall (its gallery is World's Kage box) and four wings.
	-- The hall is the tallest and widest building (scale HS): its base sits on
	-- the rim with its face on the wall, its gallery out over the field.
	local HS=1.35
	local kage=origin+Vector3.new(0,wallH+16*HS,-(R-.5+11*HS))
	local kageCF=CFrame.lookAt(kage,Vector3.new(origin.X,kage.Y,origin.Z))
	asset("Hall",kageCF,HS)
	for _,x in {-4,4} do spectator(decor,(kageCF*CFrame.new(x*HS,.8*HS,-10*HS)).Position,(origin-kage)*Vector3.new(1,0,1),if x<0 then 5 else 2) end
	local seed=0
	for _,w in {{.34,1},{.7,.8}} do
		for _,sg in {-1,1} do
			local az=math.pi+sg*w[1]
			local at=origin+Vector3.new(math.sin(az)*(R+9),top,math.cos(az)*(R+9))
			local cf=CFrame.lookAt(at,Vector3.new(origin.X,at.Y,origin.Z))
			asset("Wing",cf,w[2])
			for _,seat in wingSeats() do
				seed+=1
				if seed%4~=0 then
					local p=cf*CFrame.new(seat*w[2]+Vector3.new(((seed*37)%3-1)*.2,0,0))
					spectator(decor,p.Position-Vector3.new(0,.15,0),(origin-p.Position)*Vector3.new(1,0,1),seed,seed%3==0)
				end
			end
		end
	end
	-- Participants' balcony on the east wall (a real ledge), in the wall's tones.
	local east=CFrame.lookAt(origin+Vector3.new(R-4,24,0),origin+Vector3.new(0,24,0))
	part(folder,"Participants balcony",Vector3.new(26,1.2,8),east,rgb(110,78,54),Enum.Material.Wood)
	deco(decor,"Balcony rail",Vector3.new(26,1.6,.3),east*CFrame.new(0,1.4,-3.9),rgb(110,78,54),Enum.Material.Wood)
	for _,x in {-12,-4,4,12} do deco(decor,"Balcony bracket",Vector3.new(.8,3,.8),east*CFrame.new(x,-2,1.5)*CFrame.Angles(math.rad(35),0,0),rgb(80,56,40),Enum.Material.Wood) end
	deco(decor,"Balcony opening",Vector3.new(16,9,.2),east*CFrame.new(0,5,3.95),rgb(34,32,30),Enum.Material.SmoothPlastic)
	for _,x in {-13.4,13.4} do deco(decor,"Balcony side",Vector3.new(.8,11,8.4),east*CFrame.new(x,5.4,0),rgb(204,206,196),Enum.Material.Concrete) end
	deco(decor,"Balcony awning",Vector3.new(28.4,.8,9.4),east*CFrame.new(0,11.2,-.4)*CFrame.Angles(math.rad(-10),0,0),rgb(212,156,62),Enum.Material.SmoothPlastic)
	for k=-3,3 do spectator(decor,(east*CFrame.new(k*2,.5,.2)).Position,-east.LookVector*-1,k+20) end
	-- The competitors' doorways (south and west).
	asset("Gate",CFrame.lookAt(origin+Vector3.new(0,8,R-.4),origin+Vector3.new(0,8,0)))
	asset("Gate",CFrame.lookAt(origin+Vector3.new(-(R-.4),8,0),origin+Vector3.new(0,8,0)))
	-- Bushes along the foot of the wall.
	for k=0,47 do
		local a=k/48*math.pi*2+rand:NextNumber(-.04,.04)
		if math.abs(a-math.pi/2)>.12 then
			asset("Bush",CFrame.new(origin+Vector3.new(math.sin(a)*(R-4.5),0,math.cos(a)*(R-4.5)))*CFrame.Angles(0,a*7,0),1+(k%3)*.2)
		end
	end
	-- Field trees: an invisible trunk part (cover, line of sight, breakable;
	-- the mesh is its child and falls with it), the whole tree in Blender.
	for _,spot in {{.55,112,.9},{1.6,104,.8},{2.4,110,.85},{3.3,98,.75},{3.9,116,.95},{5.3,106,.85},{6.0,92,.75}} do
		local at=origin+Vector3.new(math.sin(spot[1])*spot[2],0,math.cos(spot[1])*spot[2])
		local h=15*spot[3]
		local trunk=part(folder,"Field tree",Vector3.new(2.2*spot[3],h,2.2*spot[3]),CFrame.new(at+Vector3.new(0,h/2,0)),PALETTE.bark,Enum.Material.Wood)
		trunk.Transparency=1;trunk.CastShadow=false
		trunk:SetAttribute("WorldBreakable",true)
		ArenaMeshes.place(trunk,"Tree",CFrame.new(at)*CFrame.Angles(0,spot[1]*3,0),spot[3])
	end
	-- The forest round the stadium, seen over the rim.
	for k=0,69 do
		local a=k/70*math.pi*2+rand:NextNumber(-.03,.03)
		local r=R+40+rand:NextNumber(0,60)
		asset("Tree",CFrame.new(origin+Vector3.new(math.sin(a)*r,0,math.cos(a)*r))*CFrame.Angles(0,a*5,0),rand:NextNumber(1.4,2.1))
	end
	-- Grass on the earth: patches and tufts, thicker toward the wall.
	for k=0,39 do
		local a=rand:NextNumber(0,math.pi*2);local r=55+(R-65)*math.sqrt(rand:NextNumber())
		asset(({"GrassA","GrassB","GrassC"})[k%3+1],CFrame.new(origin+Vector3.new(math.sin(a)*r,.02,math.cos(a)*r))*CFrame.Angles(0,a,0),rand:NextNumber(.8,1.4))
	end
	for k=0,69 do
		local a=rand:NextNumber(0,math.pi*2);local r=45+(R-53)*math.sqrt(rand:NextNumber())
		asset("Tufts",CFrame.new(origin+Vector3.new(math.sin(a)*r,0,math.cos(a)*r))*CFrame.Angles(0,a,0),rand:NextNumber(.8,1.3))
	end
	atmosphere()
	return folder
end
function World.arena(parent, origin)
	local folder = Instance.new("Folder"); folder.Name = "Courtyard"; folder.Parent = parent
	local decor=Instance.new("Folder");decor.Name="Decor";decor.Parent=folder
	local C=PALETTE
	local R=World.WALL_RADIUS
	local height=76
	-- Stage 5: the Blender scenery (Server/ArenaMeshes) replaces the part-built
	-- decor when its meshes are loaded; the gameplay parts are the same.
	local M=ArenaMeshes.ready()
	local function asset(name,cf,scale) return ArenaMeshes.place(decor,name,cf,scale) end
	if M and ArenaMeshes.Data.Hall then return dressedArena(folder,decor,origin) end
	-- Field: grass with a broad packed-earth centre and worn patches.
	part(folder,"Training floor",Vector3.new(460,2,460),CFrame.new(origin-Vector3.new(0,1,0)),C.grass,Enum.Material.Grass)
	disc(decor,"Earth",92,.03,origin,C.earth,Enum.Material.Ground)
	for k=0,17 do
		local a=k/18*math.pi*2+.3
		local r=68+((k*37)%5)*7
		disc(decor,"Earth patch",18+((k*53)%4)*5,.035,origin+Vector3.new(math.sin(a)*r,0,math.cos(a)*r),if k%3==0 then C.earthDark else C.earth,Enum.Material.Ground)
	end
	-- Worn grass islands: clusters of overlapping small patches, never one
	-- perfect circle, so the field reads as trampled ground.
	for k=0,15 do
		local a=k/16*math.pi*2+1.1
		local r=30+((k*29)%4)*12
		local center=origin+Vector3.new(math.sin(a)*r,0,math.cos(a)*r)
		for j=0,4 do
			local b=j*1.7+k
			local offset=Vector3.new(math.sin(b)*(2+j*1.3),0,math.cos(b)*(1.5+j))
			disc(decor,"Grass tuft",1.6+((j*13+k)%4)*.9,.045,center+offset,if j%2==0 then C.grassDark else C.grass,Enum.Material.Grass)
		end
	end
	-- The field wall: 40 tall (about eight body heights, a long wall run), on a
	-- dark stone base course, with pilasters and a cornice; the stands rise
	-- behind and above it like the finals stadium's bowl. Each panel is a
	-- wall-run surface; an invisible cap keeps bodies inside up to the old 76.
	local wallH=40
	local segments=116
	local width=2*math.pi*(R+1)/segments+.3
	for k=0,segments-1 do
		local a=k/segments*math.pi*2
		local dir=Vector3.new(math.sin(a),0,math.cos(a))
		local at=origin+dir*(R+1)+Vector3.new(0,wallH/2,0)
		local look=CFrame.lookAt(at,origin+Vector3.new(0,wallH/2,0))
		local w=part(folder,"Boundary",Vector3.new(width,wallH,2),look,C.wall,Enum.Material.Concrete)
		w:SetAttribute("NinjaWall",true)
		local cap=part(folder,"Boundary cap",Vector3.new(width,height-wallH,2),look*CFrame.new(0,(height)/2,0),C.wall,Enum.Material.SmoothPlastic)
		cap.Transparency=1;cap.CanQuery=false;cap.CanTouch=false;cap.CastShadow=false
		if M then continue end
		deco(decor,"Seam",Vector3.new(.25,wallH-4,.1),look*CFrame.new(width/2,2,-1.02),C.wallSeam,Enum.Material.Concrete)
		deco(decor,"Band",Vector3.new(width,.9,.12),look*CFrame.new(0,wallH/2-12,-1.03),C.wallBand,Enum.Material.Concrete)
		deco(decor,"Base course",Vector3.new(width,4,.7),look*CFrame.new(0,-wallH/2+2,-1.3),rgb(120,116,104),Enum.Material.Slate)
		deco(decor,"Cornice",Vector3.new(width,1.4,1.4),look*CFrame.new(0,wallH/2-.4,-1.6),C.wallSeam,Enum.Material.Concrete)
		if k%4==0 then deco(decor,"Pilaster",Vector3.new(2.2,wallH-4,.9),look*CFrame.new(0,2,-1.4),C.wallBand,Enum.Material.Concrete) end
		deco(decor,"Outer face",Vector3.new(width,wallH,.6),look*CFrame.new(0,0,1.3),C.brick,Enum.Material.Brick)
		deco(decor,"Parapet",Vector3.new(width,1.6,1),look*CFrame.new(0,wallH/2+.8,-.2),C.brickDark,Enum.Material.Brick)
	end
	if M then
		for k=0,7 do
			local slice=CFrame.new(origin)*CFrame.Angles(0,k*math.pi/4,0)
			asset("WallSector",slice);asset("StandSector",slice)
		end
	end
	-- Tournament banners hang from the cornice between the pilasters.
	for k=0,21 do
		local a=k/22*math.pi*2+math.pi/22
		local dir=Vector3.new(math.sin(a),0,math.cos(a))
		local at=origin+dir*(R-(if M then 1.75 else .35))+Vector3.new(0,wallH-9.5,0)
		local look=CFrame.lookAt(at,origin+Vector3.new(0,wallH-9.5,0))
		local cloth=deco(decor,"Wall banner",Vector3.new(5.6,15,.12),look,if k%2==0 then rgb(170,40,36) else rgb(232,226,210),Enum.Material.SmoothPlastic)
		deco(decor,"Banner rod",Vector3.new(6.4,.35,.35),look*CFrame.new(0,7.6,0),rgb(70,52,36),Enum.Material.Wood)
		local gui=label(cloth,Enum.NormalId.Front,if k%3==0 then "火" elseif k%3==1 then "忍" else "試",if k%2==0 then rgb(232,226,210) else rgb(170,40,36))
		-- Match the cloth's proportions so the character is not squashed.
		gui.CanvasSize=Vector2.new(220,590)
	end
	-- Bushes along the foot of the wall.
	if M then
		for k=0,65 do
			local a=k/66*math.pi*2
			asset("Bush",CFrame.new(origin+Vector3.new(math.sin(a)*(R-2.4),1.2,math.cos(a)*(R-2.4)))*CFrame.Angles(0,a*5,0),1+(k%3)*.2)
		end
	end
	for k=0,(if M then -1 else 131) do
		local a=k/132*math.pi*2+((k*17)%5)*.01
		local r=R-1.6-((k*29)%3)*.6
		local size=3.4+((k*41)%4)*.7
		deco(decor,"Bush",Vector3.one*size,CFrame.new(origin+Vector3.new(math.sin(a)*r,size*.32,math.cos(a)*r)),if k%3==0 then C.leafDark else C.leaf,Enum.Material.Grass,Enum.PartType.Ball)
	end
	-- The bowl: seven stepped rings of seats rising back from the parapet, cut
	-- by stone aisles, full of spectators (the front rings cheer: FX:crowdOf).
	local seed=0
	local tiers=7
	local rise,depth=2.9,3.6
	local function isAisle(a)
		-- The Blender stands have two stairways per 45-degree slice.
		if M then local u=(a/(math.pi*2)*16-.5)%1 return u<.035 or u>.965 end
		return (a*12/(math.pi*2))%1<.045
	end
	for tier=1,tiers do
		local radius=R+2.6+tier*depth
		local floorY=wallH+tier*rise
		local steps=math.floor(radius*2*math.pi/8)
		for k=0,steps-1 do
			local a=k/steps*math.pi*2
			local at=origin+Vector3.new(math.sin(a)*radius,floorY,math.cos(a)*radius)
			local look=CFrame.lookAt(at,Vector3.new(origin.X,at.Y,origin.Z))
			local aisle=isAisle(a)
			if not M then deco(decor,"Stand",Vector3.new(radius*2*math.pi/steps+.3,rise+.4,depth+.2),look*CFrame.new(0,-(rise+.4)/2,0),if aisle then C.wallBand elseif tier%2==0 then C.wood else C.woodDark,if aisle then Enum.Material.Concrete else Enum.Material.Wood) end
			if not aisle then
				for _,x in (if tier<=3 then {-2,2} else {0}) do
					seed+=1
					if seed%5~=0 then
						local seat=look*CFrame.new(x+((seed*37)%3-1)*.25,0,.3)
						spectator(decor,seat.Position,(origin-seat.Position)*Vector3.new(1,0,1),seed,tier>3)
					end
				end
			end
		end
	end
	local backR=R+2.6+(tiers+1)*depth
	local backTop=wallH+tiers*rise+6
	-- The back wall of the bowl, with roofed sections over the upper rings.
	local backSegments=96
	for k=0,(if M then -1 else backSegments-1) do
		local a=k/backSegments*math.pi*2
		local at=origin+Vector3.new(math.sin(a)*backR,(wallH+backTop)/2,math.cos(a)*backR)
		local look=CFrame.lookAt(at,Vector3.new(origin.X,at.Y,origin.Z))
		deco(decor,"Stand back",Vector3.new(2*math.pi*backR/backSegments+.3,backTop-wallH,1.4),look,C.brick,Enum.Material.Brick)
		if k%8<4 then
			-- An awning over the top rings, on posts, tilted toward the field.
			local roof=look*CFrame.new(0,(backTop-wallH)/2+.6,-7)*CFrame.Angles(math.rad(-14),0,0)
			deco(decor,"Stand roof",Vector3.new(2*math.pi*backR/backSegments+.4,.6,15),roof,rgb(96,74,62),Enum.Material.Slate)
			if k%2==0 then deco(decor,"Roof post",Vector3.new(.6,8,.6),look*CFrame.new(0,(backTop-wallH)/2-3.4,-13.4),C.trim,Enum.Material.Wood) end
		end
	end
	-- Pavilions on the rim of the bowl.
	for k=0,11 do
		local a=k/12*math.pi*2+math.pi/12
		if math.abs(math.sin(a/2))>.18 then -- (the Kage box takes the north)
			local at=origin+Vector3.new(math.sin(a)*(backR+5),backTop-.5,math.cos(a)*(backR+5))
			local cf=CFrame.lookAt(at,Vector3.new(origin.X,at.Y,origin.Z))
			if M then asset("Pavilion",cf) else pavilion(decor,cf,18,10,8,1) end
		end
	end
	-- The Kage box (north): a two-storey pavilion built out over the upper rings,
	-- its balcony above the field with the two Kage watching.
	local kage=origin+Vector3.new(0,wallH+16,-(R+12))
	local kageCF=CFrame.lookAt(kage,Vector3.new(origin.X,kage.Y,origin.Z))
	if M then
		asset("KageBox",kageCF)
	else
		deco(decor,"Kage base",Vector3.new(30,16,22),kageCF*CFrame.new(0,-8,4),C.brick,Enum.Material.Brick)
		pavilion(decor,kageCF,34,16,11,2)
		deco(decor,"Kage box",Vector3.new(16,1,6),kageCF*CFrame.new(0,.5,-10.5),C.trim,Enum.Material.Wood)
		deco(decor,"Kage rail",Vector3.new(16,1.6,.3),kageCF*CFrame.new(0,1.8,-13.4),C.wood,Enum.Material.Wood)
	end
	for _,x in {-4,4} do spectator(decor,(kageCF*CFrame.new(x,1,-11)).Position,(origin-kage)*Vector3.new(1,0,1),if x<0 then 5 else 2) end
	local plaque=deco(decor,"Kage plaque",Vector3.new(4,4,.3),kageCF*CFrame.new(0,8.5,-8.2),C.plaster,Enum.Material.SmoothPlastic)
	label(plaque,Enum.NormalId.Front,"火",rgb(190,40,36))
	-- Participants' balcony on the east wall: a real ledge (elevation and a
	-- vertical route: run up the wall beside it and step on, or drop from it
	-- into a dive), set in a roofed alcove with the corridor behind it.
	local east=CFrame.lookAt(origin+Vector3.new(R-4,24,0),origin+Vector3.new(0,24,0))
	part(folder,"Participants balcony",Vector3.new(26,1.2,8),east,C.woodDark,Enum.Material.Wood)
	deco(decor,"Balcony rail",Vector3.new(26,1.6,.3),east*CFrame.new(0,1.4,-3.9),C.wood,Enum.Material.Wood)
	for _,x in {-12,-4,4,12} do deco(decor,"Balcony bracket",Vector3.new(.8,3,.8),east*CFrame.new(x,-2,1.5)*CFrame.Angles(math.rad(35),0,0),C.trim,Enum.Material.Wood) end
	deco(decor,"Balcony corridor",Vector3.new(10,8,.2),east*CFrame.new(0,4.6,3.95),rgb(34,30,28),Enum.Material.SmoothPlastic)
	for _,x in {-13.4,13.4} do deco(decor,"Balcony side",Vector3.new(.8,11,8.4),east*CFrame.new(x,5.4,0),if M then rgb(168,46,38) else C.wallBand,Enum.Material.Concrete) end
	deco(decor,"Balcony awning",Vector3.new(28.4,.8,9.4),east*CFrame.new(0,11.2,-.4)*CFrame.Angles(math.rad(-10),0,0),if M then rgb(60,70,82) else C.roofDark,Enum.Material.SmoothPlastic)
	for k=-3,3 do spectator(decor,(east*CFrame.new(k*2,.5,.2)).Position,-east.LookVector*-1,k+20) end
	-- The competitors' gates (south and west): heavy wooden doors in a stone frame.
	local function gate(cf)
		deco(decor,"Gate",Vector3.new(18,16,.2),cf*CFrame.new(0,0,.15),rgb(30,28,26),Enum.Material.SmoothPlastic)
		for _,x in {-4.4,4.4} do
			local door=cf*CFrame.new(x,-.2,-.1)
			deco(decor,"Gate door",Vector3.new(8.4,15.4,.5),door,rgb(104,72,46),Enum.Material.WoodPlanks)
			for _,y in {-5,0,5} do deco(decor,"Gate band",Vector3.new(8.4,.4,.08),door*CFrame.new(0,y,-.29),rgb(52,50,50),Enum.Material.Metal) end
			deco(decor,"Gate ring",Vector3.new(.7,.7,.1),door*CFrame.new(if x<0 then 3.4 else -3.4,0,-.33),rgb(150,120,60),Enum.Material.Metal,Enum.PartType.Cylinder)
		end
		deco(decor,"Gate lintel",Vector3.new(22,2.4,1.6),cf*CFrame.new(0,8.8,-.6),rgb(120,116,104),Enum.Material.Slate)
		for _,x in {-10.4,10.4} do deco(decor,"Gate post",Vector3.new(2.2,17,1.6),cf*CFrame.new(x,.4,-.6),rgb(120,116,104),Enum.Material.Slate) end
	end
	if M then
		asset("Gate",CFrame.lookAt(origin+Vector3.new(0,8,R-.4),origin+Vector3.new(0,8,0)))
		asset("Gate",CFrame.lookAt(origin+Vector3.new(-(R-.4),8,0),origin+Vector3.new(0,8,0)))
		-- The drum tower over the south gate, seen above the stands.
		asset("GateTower",CFrame.lookAt(origin+Vector3.new(0,0,backR+22),origin),1.6)
	else
		gate(CFrame.lookAt(origin+Vector3.new(0,8,R-.05),origin+Vector3.new(0,8,0)))
		gate(CFrame.lookAt(origin+Vector3.new(-(R-.05),8,0),origin+Vector3.new(0,8,0)))
	end
	-- The ground outside the stadium, so it never floats in the sky.
	part(decor,"Village ground",Vector3.new(1700,2,1700),CFrame.new(origin-Vector3.new(0,1.3,0)),C.grassDark,Enum.Material.Grass).CanCollide=false
	-- Field trees: line of sight and something to fight around, as in the finals.
	for _,spot in {{.55,112,38,10},{1.6,104,33,9},{2.4,110,36,9.5},{3.3,98,31,8.5},{3.9,116,40,10.5},{5.3,106,35,9.5},{6.0,92,29,8}} do
		tree(folder,origin+Vector3.new(math.sin(spot[1])*spot[2],0,math.cos(spot[1])*spot[2]),spot[3],spot[4],M)
	end
	-- Weathered boulders for low cover (they stop blades and fire), in a ring
	-- around the open middle (a clear centre to fight in; cover, trunks and the
	-- wall at its edge to drive a body into or break).
	for _,spot in {{1.5,78,1.1},{4.6,74,1.1},{.2,84,1.4},{2.9,80,1.3},{5.7,82,1.3}} do
		local at=origin+Vector3.new(math.sin(spot[1])*spot[2],2*spot[3],math.cos(spot[1])*spot[2])
		local k=spot[3]
		local cover=part(folder,"Cover",Vector3.new(7,4,4)*k,CFrame.new(at)*CFrame.Angles(0,spot[1],0),rgb(128,124,114),Enum.Material.Slate)
		-- (EMB-004) A boulder may shatter; its cap and chip go with it.
		cover:SetAttribute("WorldBreakable",true)
		deco(cover,"Rock cap",Vector3.new(5,2.6,3.4)*k,CFrame.new(at+Vector3.new(-.5,2.2,0)*k)*CFrame.Angles(0,spot[1]+.3,math.rad(8)),rgb(140,136,124),Enum.Material.Slate)
		deco(cover,"Rock chip",Vector3.new(2.2,1.4,1.8)*k,CFrame.new(at+Vector3.new(3.6,-1.3,1.6)*k)*CFrame.Angles(0,spot[1]*2,math.rad(14)),rgb(118,114,106),Enum.Material.Slate)
	end
	-- (User 28/10: "still no destruction of objects".) The trees and boulders
	-- stand 75-115 studs out, where a duel rarely goes. In the fighting zone
	-- (25-55 studs) there are now things to break: the three wooden training
	-- posts of Team 7's test, crates of the exam's supplies and stone lanterns.
	-- They are cover, they stop a thrown body, and a heavy blow, a fireball or a
	-- body driven into them breaks them (WorldReaction: integrity scales with
	-- their thickness, so they go far sooner than a trunk).
	local function breakable(name,size,cf,color,material,integrity)
		local p=part(folder,name,size,cf,color,material)
		p:SetAttribute("WorldBreakable",true)
		p:SetAttribute("WorldToughness",integrity)
		return p
	end
	for k,spot in {{.9,34},{1.15,37},{1.4,34}} do
		local at=origin+Vector3.new(math.sin(spot[1])*spot[2],2.6,math.cos(spot[1])*spot[2])
		local post=breakable("Training post",Vector3.new(1.7,5.2,1.7),CFrame.new(at)*CFrame.Angles(0,k*.7,0),PALETTE.wood,Enum.Material.Wood,55)
		deco(post,"Post rope",Vector3.new(.25,1.85,1.85),CFrame.new(at+Vector3.new(0,.9,0))*CFrame.Angles(0,0,math.pi/2),rgb(196,180,140),Enum.Material.Fabric,Enum.PartType.Cylinder)
	end
	for _,spot in {{3.6,46,0},{3.75,49,1},{3.5,50,2},{5.0,44,0},{5.15,47,1},{2.2,52,0}} do
		local at=origin+Vector3.new(math.sin(spot[1])*spot[2],1.4,math.cos(spot[1])*spot[2])
		local crate=breakable("Supply crate",Vector3.new(2.8,2.8,2.8),CFrame.new(at)*CFrame.Angles(0,spot[1]*3+spot[3],0),rgb(150,112,70),Enum.Material.WoodPlanks,30)
		deco(crate,"Crate band",Vector3.new(2.9,.3,2.9),crate.CFrame*CFrame.new(0,.7,0),PALETTE.woodDark,Enum.Material.Wood)
		deco(crate,"Crate band",Vector3.new(2.9,.3,2.9),crate.CFrame*CFrame.new(0,-.7,0),PALETTE.woodDark,Enum.Material.Wood)
	end
	for _,spot in {{.3,54},{2.7,40},{4.3,56},{5.8,42}} do
		local at=origin+Vector3.new(math.sin(spot[1])*spot[2],0,math.cos(spot[1])*spot[2])
		local lantern=breakable("Stone lantern",Vector3.new(1.6,3.6,1.6),CFrame.new(at+Vector3.new(0,1.8,0)),rgb(150,146,134),Enum.Material.Slate,65)
		deco(lantern,"Lantern roof",Vector3.new(2.8,.7,2.8),CFrame.new(at+Vector3.new(0,4.0,0))*CFrame.Angles(0,math.pi/4,0),rgb(126,122,112),Enum.Material.Slate)
		deco(lantern,"Lantern light",Vector3.new(1.0,.9,1.0),CFrame.new(at+Vector3.new(0,3.1,0)),rgb(240,200,120),Enum.Material.Neon)
	end
	-- The forest of Konoha around the stadium, seen over the stands.
	for k=0,47 do
		local a=k/48*math.pi*2+.07
		local r=R+62+((k*53)%5)*7
		local at=origin+Vector3.new(math.sin(a)*r,0,math.cos(a)*r)
		local h=50+((k*31)%4)*7
		if M then
			asset(if k%3==0 then "BroadTree" else "PineTree",CFrame.new(at)*CFrame.Angles(0,a*3,0),(1+((k*31)%4)*.12)*1.3)
			continue
		end
		deco(decor,"Forest trunk",Vector3.new(3,h,3),CFrame.new(at+Vector3.new(0,h/2,0)),C.bark,Enum.Material.Wood)
		deco(decor,"Forest crown",Vector3.one*(26+((k*13)%4)*5),CFrame.new(at+Vector3.new(0,h,0)),if k%2==0 then C.leafDark else C.leaf,Enum.Material.Grass,Enum.PartType.Ball)
	end
	-- A few leaves drifting over the field.
	local sky=deco(decor,"Leaf source",Vector3.new(260,1,260),CFrame.new(origin+Vector3.new(0,78,0)),C.leaf,Enum.Material.SmoothPlastic)
	sky.Transparency=1
	local leaves=Instance.new("ParticleEmitter");leaves.Name="Leaves"
	leaves.Texture="rbxasset://textures/particles/sparkles_main.dds";leaves.Rate=7;leaves.Lifetime=NumberRange.new(9,13)
	leaves.Speed=NumberRange.new(2,4);leaves.EmissionDirection=Enum.NormalId.Bottom;leaves.SpreadAngle=Vector2.new(30,30)
	leaves.Color=ColorSequence.new(rgb(120,160,80));leaves.LightEmission=.1;leaves.Size=NumberSequence.new(.35)
	leaves.Rotation=NumberRange.new(0,360);leaves.RotSpeed=NumberRange.new(-90,90);leaves.Acceleration=Vector3.new(1.2,-.6,.4)
	leaves.Parent=sky
	atmosphere()
	return folder
end
local function fighterGroup()
	local physics=game:GetService("PhysicsService")
	pcall(function()
		if not physics:IsCollisionGroupRegistered("NinjaFighters") then physics:RegisterCollisionGroup("NinjaFighters") end
		physics:CollisionGroupSetCollidable("NinjaFighters","NinjaFighters",false)
	end)
	-- (15/11) the passers-by of a street duel (Server/DuelQuery)
	pcall(function() require(script.Parent.DuelQuery).setup() end)
end
World.fighterGroup=fighterGroup
-- (DEC-036) The prodigy whose look a body wears, with the body's own colours:
-- the kit `def` fights, this dresses. A prodigy's own body is his own def
-- (the same table: he is built exactly as before).
local byName=nil
function World.lookDef(body,def)
	if not body then return def end
	local base=def
	if body.look~=nil and body.look~=def.Name then
		if not byName then
			byName={}
			for _,d in Fighters do if type(d)=="table" and d.Name and not byName[d.Name] then byName[d.Name]=d end end
		end
		base=byName[body.look] or def
	end
	local out=nil
	for _,key in Appearance.COLOURS do
		local v=body[string.lower(key)]
		if v~=nil then out=out or setmetatable({},{__index=base});out[key]=v end
	end
	return out or base
end
-- (DEC-036, 12/11: the player fights in his own Roblox avatar) The rig's
-- skeleton as data, the same numbers World.rig builds with (tests/Avatar.spec
-- checks they stay equal): the body parts' sizes and rest centres (root
-- space) and the joints (part0, part1, C0, C1). Server/AvatarBody puts a
-- Roblox avatar on this skeleton, so every Blender clip, the feet on the floor
-- and the reach are the same whatever the avatar.
World.RIG={
	parts={
		LowerTorso={Vector3.new(2,1,1),Vector3.new(0,0,0)},UpperTorso={Vector3.new(2,1.4,1),Vector3.new(0,1.15,0)},
		Head={Vector3.new(1.5,1.5,1.5),Vector3.new(0,2.45,0)},
	},
	joints={
		{"Root","HumanoidRootPart","LowerTorso",Vector3.zero,Vector3.zero},
		{"Waist","LowerTorso","UpperTorso",Vector3.new(0,0.65,0),Vector3.new(0,-0.5,0)},
		{"Neck","UpperTorso","Head",Vector3.new(0,0.9,0),Vector3.new(0,-0.55,0)},
	},
}
for _,side in {-1,1} do
	local prefix=if side==-1 then "Left" else "Right"
	local P,J=World.RIG.parts,World.RIG.joints
	P[prefix.."UpperArm"]={Vector3.new(0.8,1.1,0.8),Vector3.new(side*1.45,0.72,0)}
	P[prefix.."LowerArm"]={Vector3.new(0.76,0.95,0.76),Vector3.new(side*1.45,-0.28,0)}
	P[prefix.."Hand"]={Vector3.new(0.72,0.5,0.72),Vector3.new(side*1.45,-1.0,0)}
	P[prefix.."UpperLeg"]={Vector3.new(0.85,1.1,0.85),Vector3.new(side*0.5,-0.85,0)}
	P[prefix.."LowerLeg"]={Vector3.new(0.8,1.05,0.8),Vector3.new(side*0.5,-1.75,0)}
	P[prefix.."Foot"]={Vector3.new(0.8,0.42,1.15),Vector3.new(side*0.5,-2.55,-0.15)}
	table.insert(J,{prefix.."Shoulder","UpperTorso",prefix.."UpperArm",Vector3.new(side*1.05,0.45,0),Vector3.new(-side*0.4,0.5,0)})
	table.insert(J,{prefix.."Elbow",prefix.."UpperArm",prefix.."LowerArm",Vector3.new(0,-0.55,0),Vector3.new(0,0.45,0)})
	table.insert(J,{prefix.."Wrist",prefix.."LowerArm",prefix.."Hand",Vector3.new(0,-0.48,0),Vector3.new(0,0.25,0)})
	table.insert(J,{prefix.."Hip","LowerTorso",prefix.."UpperLeg",Vector3.new(side*0.5,-0.55,0),Vector3.new(0,0.5,0)})
	table.insert(J,{prefix.."Knee",prefix.."UpperLeg",prefix.."LowerLeg",Vector3.new(0,-0.55,0),Vector3.new(0,0.5,0)})
	table.insert(J,{prefix.."Ankle",prefix.."LowerLeg",prefix.."Foot",Vector3.new(0,-0.5,0),Vector3.new(0,0.2,0.15)})
end
-- `worn` (optional, a Shared/Appearance body): what the fighter looks like;
-- the kit `def` decides everything else. Without one, the prodigy's own body.
-- (01/01/2027, François, playing: « sous le premier bandit on voit Lee apparaître puis disparaître ») Someone each screen draws
-- itself (a rogue: Client/KonohaRogueFX; the Ōtsutsuki: Client/BossFX) is made on the body of a kit: nothing of that kit is to be
-- seen on him, not for a frame. What was seen is kept (NinjaWas), for a screen that cannot draw him (Client/Dressed.plain).
function World.unseen(model)
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			if d.Transparency<1 then d:SetAttribute("NinjaWas",d.Transparency);d.Transparency=1 end
		elseif d:IsA("SurfaceGui") and d.Enabled then d:SetAttribute("NinjaWas",0);d.Enabled=false end
	end
	return model
end
-- `marks`: who he is for the screens that draw him ({NinjaRogueLook=true}, {NinjaBoss="Otsutsuki"}): he comes into the world with
-- them, and unseen.
function World.rig(parent, def, cf, name, worn, marks)
	fighterGroup()
	-- (13/11, #72, gel au BEGIN) Built away from the world and put in it once,
	-- at the end: measured in Studio, a body built inside the arena spent
	-- 40 ms of the duel's start parenting its costume pieces one by one into
	-- the live world, and each piece reached the client as its own message.
	local model = Instance.new("Model"); model.Name=name
	local look=World.lookDef(worn,def)
	local skin=Color3.fromRGB(table.unpack(look.Skin))
	local outfit=Color3.fromRGB(table.unpack(look.Outfit))
	local pants=Color3.fromRGB(35,43,54)
	local color=Color3.fromRGB(table.unpack(look.Color))
	local root=part(model,"HumanoidRootPart",Vector3.new(2,2,1),cf,outfit)
	root.Transparency=1
	local function body(name,size,offset,tint)
		return part(model,name,size,cf*CFrame.new(offset),tint)
	end
	local lower=body("LowerTorso",Vector3.new(2,1,1),Vector3.new(0,0,0),outfit)
	local upper=body("UpperTorso",Vector3.new(2,1.4,1),Vector3.new(0,1.15,0),outfit)
	local head=body("Head",Vector3.new(1.5,1.5,1.5),Vector3.new(0,2.45,0),skin)
	local hum=Instance.new("Humanoid")
	hum.RigType=Enum.HumanoidRigType.R15; hum.RequiresNeck=true; hum.BreakJointsOnDeath=false
	hum.MaxHealth=def.Health; hum.Health=def.Health; hum.WalkSpeed=def.Speed
	hum.UseJumpPower=true; hum.JumpPower=68; hum.HipHeight=2
	hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None; hum.Parent=model
	Instance.new("Animator",hum)
	local joints={}
	local function joint(name,p0,p1,c0,c1)
		local m=Instance.new("Motor6D");m.Name=name;m.Part0=p0;m.Part1=p1;m.C0=CFrame.new(c0);m.C1=CFrame.new(c1);m.Parent=p0
		joints[name]=m;return m
	end
	joint("Root",root,lower,Vector3.zero,Vector3.zero)
	joint("Waist",lower,upper,Vector3.new(0,0.65,0),Vector3.new(0,-0.5,0))
	joint("Neck",upper,head,Vector3.new(0,0.9,0),Vector3.new(0,-0.55,0))
	for _,side in {-1,1} do
		local prefix=if side==-1 then "Left" else "Right"
		local armTop=body(prefix.."UpperArm",Vector3.new(0.8,1.1,0.8),Vector3.new(side*1.45,0.72,0),outfit)
		local armLow=body(prefix.."LowerArm",Vector3.new(0.76,0.95,0.76),Vector3.new(side*1.45,-0.28,0),outfit)
		local hand=body(prefix.."Hand",Vector3.new(0.72,0.5,0.72),Vector3.new(side*1.45,-1.0,0),skin)
		local legTop=body(prefix.."UpperLeg",Vector3.new(0.85,1.1,0.85),Vector3.new(side*0.5,-0.85,0),pants)
		local legLow=body(prefix.."LowerLeg",Vector3.new(0.8,1.05,0.8),Vector3.new(side*0.5,-1.75,0),pants)
		local foot=body(prefix.."Foot",Vector3.new(0.8,0.42,1.15),Vector3.new(side*0.5,-2.55,-0.15),pants)
		joint(prefix.."Shoulder",upper,armTop,Vector3.new(side*1.05,0.45,0),Vector3.new(-side*0.4,0.5,0))
		joint(prefix.."Elbow",armTop,armLow,Vector3.new(0,-0.55,0),Vector3.new(0,0.45,0))
		joint(prefix.."Wrist",armLow,hand,Vector3.new(0,-0.48,0),Vector3.new(0,0.25,0))
		joint(prefix.."Hip",lower,legTop,Vector3.new(side*0.5,-0.55,0),Vector3.new(0,0.5,0))
		joint(prefix.."Knee",legTop,legLow,Vector3.new(0,-0.55,0),Vector3.new(0,0.5,0))
		joint(prefix.."Ankle",legLow,foot,Vector3.new(0,-0.5,0),Vector3.new(0,0.2,0.15))
	end
	local hair=body("Hair",Vector3.new(1.65,0.55,1.65),Vector3.new(0,3,0),Color3.fromRGB(table.unpack(look.Hair)))
	joint("HairJoint",head,hair,Vector3.new(0,0.57,0),Vector3.new(0,-0.25,0))
	local sash=body("Sash",Vector3.new(2.1,0.25,1.1),Vector3.new(0,-0.4,0),color)
	joint("SashJoint",lower,sash,Vector3.new(0,-0.4,0),Vector3.zero)
	local eyes=body("Eyes",Vector3.new(0.85,0.1,0.05),Vector3.new(0,2.6,-0.76),Color3.fromRGB(24,31,38))
	joint("EyeJoint",head,eyes,Vector3.new(0,0.15,-0.76),Vector3.zero)
	for _,piece in model:GetChildren() do
		if piece:IsA("BasePart") then
			piece.Anchored=false
			piece.CanCollide=piece==root
			piece.CanQuery=piece==root or piece==lower or piece==upper or piece==head
			piece.Massless=piece~=root
		end
	end
	World.dress(model,def,worn)
	model.PrimaryPart=root
	-- Fighters pass through each other physically; Combat keeps them apart.
	for _,p in model:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup="NinjaFighters" end end
	if marks then World.unseen(model);for key,value in marks do model:SetAttribute(key,value) end end
	model.Parent=parent
	-- (the network owner is set once the body is in the world: Roblox refuses it before)
	World.keepServerOwned(model,root)
	return model,hum,root,joints
end
-- (19/12, INBOX-CM-LOOKUP2, measured by the CM in Studio: a piece welded to a
-- duel body after it was built handed the body back to the player's client,
-- owner nil → the player; the server's Motor then turned it but no longer
-- moved it) The body is the server's, and stays so: whatever is added to it
-- later (a costume, a weapon, a filming tool's outfit), its owner is put back
-- to the server once the adding is done.
-- (20/12, DEV in Studio, NATIVE_STUDIO: a part welded to the forest duel's
-- body kept it the server's, but the same part taken off gave it to the
-- player, owner auto) so a piece taken off counts as much as one put on.
function World.keepServerOwned(model,root)
	pcall(function() root:SetNetworkOwner(nil) end)
	local pending=false
	local function changed(d)
		if pending or not (d:IsA("BasePart") or d:IsA("JointInstance") or d:IsA("WeldConstraint")) then return end
		pending=true
		task.defer(function()
			pending=false
			if root.Parent and not root.Anchored then pcall(function() root:SetNetworkOwner(nil) end) end
		end)
	end
	local ok,added=pcall(function() return model.DescendantAdded:Connect(changed) end)
	local okGone,removed=pcall(function() return model.DescendantRemoving:Connect(changed) end)
	return if ok then added else nil,if okGone then removed else nil
end
-- --------------------------------------------------------------- costumes
-- Cosmetic layers welded onto the R15 body parts: silhouettes that read as the
-- two shinobi at combat distance. Massless, never collide, never block queries.
local function wear(model,bodyName,name,size,offset,color,material,class)
	local body=model:FindFirstChild(bodyName)
	if not body then return nil end
	local p=Instance.new(class or "Part")
	p.Name=name;p.Size=size;p.CFrame=body.CFrame*offset;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic
	p.Anchored=false;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Massless=true;p.CastShadow=true
	p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
	local weld=Instance.new("WeldConstraint");weld.Part0=body;weld.Part1=p;weld.Parent=p
	p.Parent=model
	return p
end
World.wear=wear
local function cyl(p)
	if p then p.Shape=Enum.PartType.Cylinder end
	return p
end
local A=CFrame.Angles
local R=math.rad
local function headband(model,slashed)
	wear(model,"Head","Headband",Vector3.new(1.66,.24,1.66),CFrame.new(0,.36,0),rgb(28,36,58),Enum.Material.SmoothPlastic)
	wear(model,"Head","HeadbandPlate",Vector3.new(.86,.3,.06),CFrame.new(0,.36,-.85),rgb(176,184,194),Enum.Material.Metal)
	-- The Leaf symbol, reduced to a readable spiral mark.
	wear(model,"Head","LeafMark",Vector3.new(.3,.14,.02),CFrame.new(0,.38,-.89),rgb(70,78,90),Enum.Material.Metal)
	if slashed then wear(model,"Head","Slash",Vector3.new(.92,.04,.03),CFrame.new(0,.36,-.86)*A(0,0,R(-8)),rgb(30,30,34),Enum.Material.Metal) end
	for _,side in {-1,1} do
		wear(model,"Head","HeadbandTail",Vector3.new(.16,.55,.08),CFrame.new(side*.25,.18,.84)*A(R(18),0,R(side*10)),rgb(28,36,58),Enum.Material.SmoothPlastic)
	end
end
local function face(model,eye,brow)
	local eyes=model:FindFirstChild("Eyes")
	if eyes then eyes.Transparency=1 end
	for _,side in {-1,1} do
		wear(model,"Head","Eye",Vector3.new(.3,.17,.04),CFrame.new(side*.3,.08,-.8),rgb(245,245,240))
		wear(model,"Head","Iris",Vector3.new(.15,.15,.03),CFrame.new(side*.3,.07,-.825),eye,Enum.Material.SmoothPlastic)
		wear(model,"Head","Brow",Vector3.new(.34,.06,.04),CFrame.new(side*.3,.27,-.8)*A(0,0,R(side*-8)),brow)
	end
	wear(model,"Head","Mouth",Vector3.new(.28,.04,.03),CFrame.new(0,-.36,-.78),rgb(120,70,64))
end
-- Smooth rounded hair cap over the crown.
local function hairCap(model,color)
	local cap=wear(model,"Head","HairCap",Vector3.new(1.98,1.3,2.02),CFrame.new(0,.5,.08),color)
	if cap then
		local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=cap
	end
	return cap
end
-- A tapered lock: a long thin wedge whose point sits `length` along `direction`
-- from `base` (head space).
local function spike(model,base,direction,length,width,height,color)
	local d=direction.Unit
	local center=base+d*length*.5
	local up=if math.abs(d.Y)>.9 then Vector3.zAxis else Vector3.yAxis
	local cf=CFrame.lookAt(center,center+d,up)
	return wear(model,"Head","HairSpike",Vector3.new(width,height,length),cf,color,Enum.Material.SmoothPlastic,"WedgePart")
end
-- Young prodigies (12-14), not adult final forms: practical genin/chunin gear,
-- bigger heads and lighter builds, with only hints of who they will become.
local function dressMinato(model,def)
	local hair=rgb(250,216,98)
	local hairShade=rgb(228,182,60)
	local navy=rgb(34,52,92)
	local navyDark=rgb(24,34,60)
	local light=rgb(226,230,232)
	local accent=rgb(236,110,44)
	local cap=model:FindFirstChild("Hair");if cap then cap.Color=hair;cap.Transparency=1 end
	face(model,rgb(70,140,220),hairShade)
	hairCap(model,hair)
	-- Spiky but younger mane: shorter locks, two framing bangs.
	local spikes={
		{Vector3.new(0,.78,.25),Vector3.new(0,.4,1),.9,.6,.38},
		{Vector3.new(-.45,.66,.28),Vector3.new(-.5,.35,1),.82,.5,.34},
		{Vector3.new(.45,.66,.28),Vector3.new(.5,.35,1),.82,.5,.34},
		{Vector3.new(0,.45,.62),Vector3.new(0,-.05,1),.78,.66,.38},
		{Vector3.new(-.5,.3,.58),Vector3.new(-.55,-.3,.9),.7,.48,.32},
		{Vector3.new(.5,.3,.58),Vector3.new(.55,-.3,.9),.7,.48,.32},
		{Vector3.new(0,-.12,.68),Vector3.new(0,-.7,.75),.6,.6,.3},
		{Vector3.new(-.72,.5,.05),Vector3.new(-1,.5,.35),.52,.4,.28},
		{Vector3.new(.72,.5,.05),Vector3.new(1,.5,.35),.52,.4,.28},
		{Vector3.new(-.25,.82,-.2),Vector3.new(-.35,1,-.25),.45,.38,.28},
		{Vector3.new(.25,.82,-.2),Vector3.new(.35,1,-.25),.45,.38,.28},
	}
	for index,s in spikes do spike(model,s[1],s[2],s[3],s[4],s[5],if index%2==0 then hairShade else hair) end
	for _,x in {-.38,0,.38} do spike(model,Vector3.new(x,.62,-.55),Vector3.new(x*.4,-.75,-.55),.5,.42,.24,hair) end
	for _,side in {-1,1} do
		wear(model,"Head","Bang",Vector3.new(.2,.95,.34),CFrame.new(side*.8,-.05,-.42)*A(R(4),0,R(side*4)),hair)
		wear(model,"Head","SideHair",Vector3.new(.16,.8,.8),CFrame.new(side*.8,.08,.3),hair)
	end
	wear(model,"Head","BackHair",Vector3.new(1.6,1.0,.26),CFrame.new(0,.05,.74),hair)
	headband(model,false)
	-- Navy zip-up with a high collar, a light open half-vest (the seed of the
	-- future cloak, no rank marks), kunai holster on the right thigh.
	for _,name in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm"} do
		local part=model:FindFirstChild(name);if part then part.Color=navy end
	end
	wear(model,"UpperTorso","Collar",Vector3.new(1.25,.36,1.02),CFrame.new(0,.8,.02),navy)
	wear(model,"UpperTorso","Zip",Vector3.new(.06,1.3,.03),CFrame.new(0,0,-.52),light)
	wear(model,"UpperTorso","HalfVestBack",Vector3.new(2.12,1.36,.08),CFrame.new(0,-.02,.56),light)
	for _,side in {-1,1} do
		wear(model,"UpperTorso","HalfVestFront",Vector3.new(.62,1.3,.08),CFrame.new(side*.72,-.05,-.56),light)
		wear(model,"UpperTorso","HalfVestSide",Vector3.new(.08,1.32,1.12),CFrame.new(side*1.04,-.03,0),light)
		wear(model,"UpperTorso","VestTrim",Vector3.new(.64,.08,.1),CFrame.new(side*.72,-.66,-.56),accent)
	end
	wear(model,"UpperTorso","VestTrimBack",Vector3.new(2.14,.08,.1),CFrame.new(0,-.66,.56),accent)
	wear(model,"LowerTorso","Belt",Vector3.new(2.06,.24,1.06),CFrame.new(0,.28,0),navyDark)
	wear(model,"LowerTorso","ToolPouch",Vector3.new(.7,.42,.3),CFrame.new(0,.12,.62),rgb(70,80,92))
	wear(model,"RightUpperLeg","ThighWrap",Vector3.new(.9,.4,.9),CFrame.new(0,.05,0),light)
	wear(model,"RightUpperLeg","Holster",Vector3.new(.24,.5,.5),CFrame.new(.5,-.05,0),navyDark)
	cyl(wear(model,"RightUpperLeg","HolsterRing",Vector3.new(.06,.22,.22),CFrame.new(.55,.3,0),rgb(120,126,134),Enum.Material.Metal))
	for _,side in {"Left","Right"} do
		local legLow=model:FindFirstChild(side.."LowerLeg");if legLow then legLow.Color=navyDark end
		local legTop=model:FindFirstChild(side.."UpperLeg");if legTop then legTop.Color=navyDark end
		wear(model,side.."LowerLeg","ShinWrap",Vector3.new(.84,.55,.84),CFrame.new(0,-.15,0),light)
		local foot=model:FindFirstChild(side.."Foot");if foot then foot.Color=rgb(28,36,56) end
		wear(model,side.."Foot","Toes",Vector3.new(.7,.16,.34),CFrame.new(0,.1,-.42),Color3.fromRGB(table.unpack(def.Skin)))
		wear(model,side.."LowerArm","Cuff",Vector3.new(.8,.18,.8),CFrame.new(0,-.38,0),light)
	end
end
-- Uchiha fan crest: red upper disc, white lower disc in front, short handle.
local function crest(model,body,offset,scale)
	cyl(wear(model,body,"CrestRed",Vector3.new(.04,.66*scale,.66*scale),offset*CFrame.new(0,.12*scale,0)*A(0,R(90),0),rgb(200,30,36)))
	cyl(wear(model,body,"CrestWhite",Vector3.new(.04,.46*scale,.46*scale),offset*CFrame.new(0,-.06*scale,-.02)*A(0,R(90),0),rgb(238,238,236)))
	wear(model,body,"CrestHandle",Vector3.new(.09*scale,.34*scale,.03),offset*CFrame.new(0,-.4*scale,-.02),rgb(238,238,236))
end
local function dressItachi(model,def)
	local hair=rgb(22,22,28)
	local shirt=rgb(48,52,68)
	local dark=rgb(22,22,30)
	local gray=rgb(132,136,146)
	local cap=model:FindFirstChild("Hair");if cap then cap.Color=hair;cap.Transparency=1 end
	face(model,rgb(200,20,30),hair)
	for _,p in model:GetChildren() do if p.Name=="Iris" then p.Material=Enum.Material.Neon end end
	-- Sharingan: a pupil and three tomoe on each red iris.
	for _,side in {-1,1} do
		wear(model,"Head","Pupil",Vector3.new(.045,.045,.02),CFrame.new(side*.3,.07,-.842),rgb(12,8,10))
		for k=0,2 do
			local a=math.rad(90+k*120)
			wear(model,"Head","Tomoe",Vector3.new(.032,.032,.02),CFrame.new(side*.3+math.cos(a)*.048,.07+math.sin(a)*.048,-.842),rgb(12,8,10))
		end
	end
	hairCap(model,hair)
	-- Long dark hair tied low, centre-parted bangs framing the face.
	for _,side in {-1,1} do
		wear(model,"Head","Bang",Vector3.new(.24,1.15,.42),CFrame.new(side*.76,-.12,-.42)*A(R(3),0,R(side*3)),hair)
		wear(model,"Head","SideHair",Vector3.new(.18,1.0,.9),CFrame.new(side*.8,-.02,.25),hair)
	end
	for _,x in {-.42,-.12,.18,.45} do
		wear(model,"Head","Fringe",Vector3.new(.32,.42,.26),CFrame.new(x,.52,-.68)*A(R(196),0,0),hair,Enum.Material.SmoothPlastic,"WedgePart")
	end
	wear(model,"Head","BackHair",Vector3.new(1.62,1.2,.3),CFrame.new(0,-.05,.72),hair)
	cyl(wear(model,"Head","Ponytail",Vector3.new(1.0,.24,.24),CFrame.new(0,-.85,.86)*A(0,0,R(80))*A(0,R(10),0),hair))
	headband(model,false)
	-- Village-era Uchiha: dark high-collared shirt with the clan crest on the
	-- back, grey arm guards, shuriken holster. No cloak, no rings.
	for _,name in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm"} do
		local part=model:FindFirstChild(name);if part then part.Color=shirt end
	end
	wear(model,"UpperTorso","HighCollar",Vector3.new(1.45,.55,1.12),CFrame.new(0,.86,.04),shirt)
	crest(model,"UpperTorso",CFrame.new(0,.1,.53)*A(0,R(180),0),1.2)
	for _,side in {"Left","Right"} do
		wear(model,side.."LowerArm","ArmGuard",Vector3.new(.84,.72,.84),CFrame.new(0,-.05,0),gray,Enum.Material.Metal)
		wear(model,side.."UpperArm","Sleeve",Vector3.new(.86,.5,.86),CFrame.new(0,.28,0),shirt)
		local legLow=model:FindFirstChild(side.."LowerLeg");if legLow then legLow.Color=dark end
		local legTop=model:FindFirstChild(side.."UpperLeg");if legTop then legTop.Color=dark end
		wear(model,side.."LowerLeg","ShinWrap",Vector3.new(.84,.55,.84),CFrame.new(0,-.15,0),rgb(206,206,198))
		local foot=model:FindFirstChild(side.."Foot");if foot then foot.Color=rgb(28,28,36) end
		wear(model,side.."Foot","Toes",Vector3.new(.7,.16,.34),CFrame.new(0,.1,-.42),Color3.fromRGB(table.unpack(def.Skin)))
	end
	wear(model,"LowerTorso","Belt",Vector3.new(2.06,.22,1.06),CFrame.new(0,.3,0),dark)
	wear(model,"RightUpperLeg","ThighWrap",Vector3.new(.9,.36,.9),CFrame.new(0,.05,0),rgb(206,206,198))
	wear(model,"RightUpperLeg","Holster",Vector3.new(.24,.5,.5),CFrame.new(.5,-.05,0),dark)
end
-- Neji at the Chunin Exam (13): cream high-collared Hyuga top, dark shorts,
-- bandaged right arm and thigh, long hair tied at the end, Byakugan eyes.
local function dressNeji(model,def)
	local hair=rgb(52,36,30)
	local robe=rgb(232,226,212)
	local robeShade=rgb(204,196,182)
	local shorts=rgb(72,54,46)
	local bandage=rgb(240,238,230)
	local skin=Color3.fromRGB(table.unpack(def.Skin))
	local cap=model:FindFirstChild("Hair");if cap then cap.Color=hair;cap.Transparency=1 end
	face(model,rgb(198,192,232),hair)
	-- Byakugan: pale irises with no pupil; the veins show when it flares.
	for _,p in model:GetChildren() do
		if p.Name=="Eye" then p.Color=rgb(242,240,252) end
		if p.Name=="Iris" then p.Material=Enum.Material.Neon;p.Transparency=.2 end
	end
	for _,side in {-1,1} do
		for k=0,2 do
			local vein=wear(model,"Head","ByakuganVein",Vector3.new(.035,.2,.02),CFrame.new(side*(.52+k*.06),.08+(k-1)*.07,-.79)*A(0,0,R(side*(30-k*30))),rgb(150,138,196))
			if vein then vein.Transparency=1 end
		end
	end
	hairCap(model,hair)
	for _,side in {-1,1} do
		wear(model,"Head","Bang",Vector3.new(.22,1.32,.4),CFrame.new(side*.74,-.24,-.44)*A(R(2),0,R(side*2)),hair)
		wear(model,"Head","SideHair",Vector3.new(.18,1.25,.95),CFrame.new(side*.8,-.14,.22),hair)
	end
	-- Centre parting: two smooth panels over the forehead, no spikes.
	for _,x in {-.36,.36} do
		wear(model,"Head","Fringe",Vector3.new(.62,.3,.16),CFrame.new(x,.5,-.7)*A(R(8),0,R(if x>0 then -10 else 10)),hair)
	end
	wear(model,"Head","BackHair",Vector3.new(1.66,1.45,.3),CFrame.new(0,-.14,.72),hair)
	wear(model,"UpperTorso","LongHair",Vector3.new(.72,1.5,.22),CFrame.new(0,.32,.62),hair)
	wear(model,"UpperTorso","HairTie",Vector3.new(.5,.12,.26),CFrame.new(0,-.38,.63),rgb(240,236,226))
	wear(model,"UpperTorso","HairTip",Vector3.new(.4,.48,.2),CFrame.new(0,-.68,.62),hair)
	headband(model,false)
	for _,name in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm"} do
		local part=model:FindFirstChild(name);if part then part.Color=robe end
	end
	wear(model,"UpperTorso","HighCollar",Vector3.new(1.42,.5,1.1),CFrame.new(0,.86,.04),robe)
	wear(model,"UpperTorso","Overlap",Vector3.new(.08,1.3,.04),CFrame.new(-.32,-.05,-.53)*A(0,0,R(-10)),robeShade)
	wear(model,"LowerTorso","WaistTie",Vector3.new(2.06,.26,1.06),CFrame.new(0,.3,0),robeShade)
	for _,side in {"Left","Right"} do
		local legTop=model:FindFirstChild(side.."UpperLeg");if legTop then legTop.Color=shorts end
		local legLow=model:FindFirstChild(side.."LowerLeg");if legLow then legLow.Color=skin end
		wear(model,side.."LowerLeg","ShinWrap",Vector3.new(.84,.5,.84),CFrame.new(0,-.2,0),rgb(48,52,70))
		local foot=model:FindFirstChild(side.."Foot");if foot then foot.Color=rgb(40,46,66) end
		wear(model,side.."Foot","Toes",Vector3.new(.7,.16,.34),CFrame.new(0,.1,-.42),skin)
		wear(model,side.."UpperArm","Sleeve",Vector3.new(.88,.36,.88),CFrame.new(0,-.2,0),robe)
	end
	local leftArm=model:FindFirstChild("LeftLowerArm");if leftArm then leftArm.Color=skin end
	local rightArm=model:FindFirstChild("RightLowerArm");if rightArm then rightArm.Color=bandage end
	for k=0,2 do wear(model,"RightLowerArm","BandageLine",Vector3.new(.84,.04,.84),CFrame.new(0,.25-k*.25,0)*A(0,0,R(8)),rgb(212,208,198)) end
	wear(model,"RightUpperLeg","ThighBandage",Vector3.new(.88,.5,.88),CFrame.new(0,0,0),bandage)
	wear(model,"RightUpperLeg","Holster",Vector3.new(.24,.5,.5),CFrame.new(.5,-.05,0),rgb(48,52,70))
end
-- Sasuke at the Chunin Exam (12): dark blue high-collared shirt with the
-- Uchiha fan on the back, light shorts, white arm warmers, the Leaf headband,
-- black hair swept back into spikes, a two-tomoe Sharingan. The cursed seal
-- marks are there but hidden until he awakens it.
local function dressSasuke(model,def)
	local hair=rgb(24,26,40)
	local hairShade=rgb(36,40,62)
	local shirt=rgb(34,40,72)
	local shorts=rgb(222,216,204)
	local warmer=rgb(236,236,232)
	local skin=Color3.fromRGB(table.unpack(def.Skin))
	local cap=model:FindFirstChild("Hair");if cap then cap.Color=hair;cap.Transparency=1 end
	face(model,rgb(200,20,30),hair)
	for _,p in model:GetChildren() do if p.Name=="Iris" then p.Material=Enum.Material.Neon end end
	for _,side in {-1,1} do
		wear(model,"Head","Pupil",Vector3.new(.045,.045,.02),CFrame.new(side*.3,.07,-.842),rgb(12,8,10))
		for k=0,1 do
			local a=math.rad(90+k*180)
			wear(model,"Head","Tomoe",Vector3.new(.034,.034,.02),CFrame.new(side*.3+math.cos(a)*.05,.07+math.sin(a)*.05,-.842),rgb(12,8,10))
		end
	end
	hairCap(model,hair)
	-- Swept back: long spikes pointing back and up behind the crown, two long
	-- bangs framing the face, a short fringe over the headband.
	local back={
		{Vector3.new(0,.62,.5),Vector3.new(0,.55,1),1.05,.62,.4},
		{Vector3.new(-.45,.5,.5),Vector3.new(-.45,.5,1),.95,.52,.36},
		{Vector3.new(.45,.5,.5),Vector3.new(.45,.5,1),.95,.52,.36},
		{Vector3.new(0,.25,.66),Vector3.new(0,.25,1),.9,.6,.38},
		{Vector3.new(-.5,.12,.6),Vector3.new(-.55,.15,1),.8,.46,.32},
		{Vector3.new(.5,.12,.6),Vector3.new(.55,.15,1),.8,.46,.32},
		{Vector3.new(0,.8,.2),Vector3.new(0,.9,.7),.7,.5,.32},
		{Vector3.new(-.3,-.1,.68),Vector3.new(-.2,-.2,1),.7,.44,.3},
		{Vector3.new(.3,-.1,.68),Vector3.new(.2,-.2,1),.7,.44,.3},
	}
	for index,s in back do spike(model,s[1],s[2],s[3],s[4],s[5],if index%2==0 then hairShade else hair) end
	for _,x in {-.34,0,.34} do spike(model,Vector3.new(x,.66,-.55),Vector3.new(x*.3,-.8,-.5),.46,.4,.22,hair) end
	for _,side in {-1,1} do
		wear(model,"Head","Bang",Vector3.new(.2,1.2,.36),CFrame.new(side*.78,-.2,-.44)*A(R(2),0,R(side*6)),hair)
		wear(model,"Head","SideHair",Vector3.new(.16,.85,.85),CFrame.new(side*.8,.05,.28),hair)
	end
	headband(model,false)
	-- The cursed seal (hidden): three black flame marks on the left of the neck.
	for k=0,2 do
		local mark=wear(model,"Head","CurseMark",Vector3.new(.05,.22,.14),CFrame.new(-.78,-.42+k*.18,.08-k*.12)*A(R(20*k),0,R(10)),rgb(12,10,14))
		if mark then mark.Transparency=1 end
	end
	for _,name in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm"} do
		local part=model:FindFirstChild(name);if part then part.Color=shirt end
	end
	wear(model,"UpperTorso","HighCollar",Vector3.new(1.5,.62,1.16),CFrame.new(0,.86,.04),shirt)
	crest(model,"UpperTorso",CFrame.new(0,.1,.53)*A(0,R(180),0),1.25)
	wear(model,"LowerTorso","Belt",Vector3.new(2.06,.22,1.06),CFrame.new(0,.3,0),rgb(30,30,36))
	for _,side in {"Left","Right"} do
		local armLow=model:FindFirstChild(side.."LowerArm");if armLow then armLow.Color=warmer end
		wear(model,side.."UpperArm","Sleeve",Vector3.new(.86,.42,.86),CFrame.new(0,.3,0),shirt)
		local legTop=model:FindFirstChild(side.."UpperLeg");if legTop then legTop.Color=shorts end
		local legLow=model:FindFirstChild(side.."LowerLeg");if legLow then legLow.Color=skin end
		wear(model,side.."LowerLeg","ShinWrap",Vector3.new(.84,.42,.84),CFrame.new(0,-.28,0),rgb(40,46,70))
		local foot=model:FindFirstChild(side.."Foot");if foot then foot.Color=rgb(36,40,62) end
		wear(model,side.."Foot","Toes",Vector3.new(.7,.16,.34),CFrame.new(0,.1,-.42),skin)
	end
	wear(model,"RightUpperLeg","ThighWrap",Vector3.new(.9,.38,.9),CFrame.new(0,-.1,0),warmer)
	wear(model,"RightUpperLeg","Holster",Vector3.new(.24,.5,.5),CFrame.new(.5,-.1,0),rgb(40,46,70))
	wear(model,"LowerTorso","ToolPouch",Vector3.new(.66,.4,.3),CFrame.new(0,.1,.62),rgb(70,64,58))
end
-- Gaara at the Chunin Exam (12): spiky red hair, 愛 on the forehead, dark rings
-- round pale eyes, a dark one-piece with the white sash that carries the sand
-- gourd on his back.
local function dressGaara(model,def)
	local hair=rgb(170,44,36)
	local hairShade=rgb(140,32,28)
	local suit=rgb(70,44,50)
	local suitDark=rgb(46,30,36)
	local sash=rgb(232,226,212)
	local gourd=rgb(206,170,118)
	local gourdDark=rgb(170,134,90)
	local skin=Color3.fromRGB(table.unpack(def.Skin))
	local cap=model:FindFirstChild("Hair");if cap then cap.Color=hair;cap.Transparency=1 end
	face(model,rgb(120,190,170),skin)
	-- No eyebrows; the sleepless dark rings around the eyes.
	for _,p in model:GetChildren() do
		if p.Name=="Brow" then p.Transparency=1 end
		if p.Name=="Eye" then p.Color=rgb(236,240,232) end
	end
	for _,side in {-1,1} do
		wear(model,"Head","EyeRing",Vector3.new(.4,.27,.03),CFrame.new(side*.3,.08,-.79),rgb(34,26,30))
	end
	-- 愛 above the left eye, in red.
	local mark=wear(model,"Head","LoveMark",Vector3.new(.3,.3,.02),CFrame.new(-.36,.42,-.8),rgb(176,30,34))
	if mark then
		local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(60,60);gui.LightInfluence=1;gui.Parent=mark
		local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text="愛";t.TextScaled=true
		t.TextColor3=rgb(176,30,34);t.Font=Enum.Font.GothamBold;t.Parent=gui
		mark.Transparency=1
	end
	hairCap(model,hair)
	local spikes={
		{Vector3.new(0,.8,.1),Vector3.new(0,1,.3),.7,.5,.34},
		{Vector3.new(-.42,.7,.1),Vector3.new(-.6,.8,.3),.65,.46,.32},
		{Vector3.new(.42,.7,.1),Vector3.new(.6,.8,.3),.65,.46,.32},
		{Vector3.new(0,.5,.55),Vector3.new(0,.3,1),.7,.5,.34},
		{Vector3.new(-.5,.4,.5),Vector3.new(-.6,.2,1),.6,.42,.3},
		{Vector3.new(.5,.4,.5),Vector3.new(.6,.2,1),.6,.42,.3},
		{Vector3.new(-.72,.45,-.05),Vector3.new(-1,.4,.1),.48,.38,.26},
		{Vector3.new(.72,.45,-.05),Vector3.new(1,.4,.1),.48,.38,.26},
	}
	for index,s in spikes do spike(model,s[1],s[2],s[3],s[4],s[5],if index%2==0 then hairShade else hair) end
	-- Short messy fringe; no headband (he wears it on the sash).
	for _,x in {-.42,-.14,.14,.42} do spike(model,Vector3.new(x,.62,-.56),Vector3.new(x*.5,-.7,-.6),.44,.34,.2,hair) end
	for _,name in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftUpperLeg","RightUpperLeg"} do
		local part=model:FindFirstChild(name);if part then part.Color=suit end
	end
	for _,side in {"Left","Right"} do
		local armLow=model:FindFirstChild(side.."LowerArm");if armLow then armLow.Color=suitDark end
		local legLow=model:FindFirstChild(side.."LowerLeg");if legLow then legLow.Color=suitDark end
		local foot=model:FindFirstChild(side.."Foot");if foot then foot.Color=rgb(40,34,40) end
		wear(model,side.."Foot","Toes",Vector3.new(.7,.16,.34),CFrame.new(0,.1,-.42),skin)
	end
	wear(model,"UpperTorso","Collar",Vector3.new(1.3,.34,1.06),CFrame.new(0,.82,.02),suitDark)
	-- The sash across the chest (right shoulder to left hip) with the headband plate.
	wear(model,"UpperTorso","Sash",Vector3.new(.34,2.2,1.12),CFrame.new(0,0,0)*CFrame.Angles(0,0,math.rad(-38)),sash)
	wear(model,"UpperTorso","SashPlate",Vector3.new(.5,.3,.06),CFrame.new(-.2,.1,-.58)*CFrame.Angles(0,0,math.rad(-38)),rgb(176,184,194),Enum.Material.Metal)
	wear(model,"LowerTorso","Belt",Vector3.new(2.06,.22,1.06),CFrame.new(0,.3,0),suitDark)
	-- The gourd: two stacked bellies and a cork, strapped across the back.
	local belly=wear(model,"UpperTorso","Gourd",Vector3.new(1.9,1.9,1.5),CFrame.new(.1,-.4,1.25),gourd,Enum.Material.Sand)
	if belly then belly.Shape=Enum.PartType.Ball end
	local top=wear(model,"UpperTorso","GourdTop",Vector3.new(1.3,1.3,1.1),CFrame.new(.3,.75,1.2),gourd,Enum.Material.Sand)
	if top then top.Shape=Enum.PartType.Ball end
	cyl(wear(model,"UpperTorso","GourdNeck",Vector3.new(.4,.55,.55),CFrame.new(.42,1.42,1.18)*CFrame.Angles(0,0,math.rad(90)),gourdDark,Enum.Material.Wood))
	wear(model,"UpperTorso","GourdBand",Vector3.new(1.95,.16,1.55),CFrame.new(.1,.2,1.2),rgb(120,92,62),Enum.Material.Fabric)
end
-- Rock Lee at the Chunin Exam (13, stress-test wave): the green one-piece
-- training suit, orange leg warmers, the Leaf headband worn as a red belt,
-- bandaged hands, a glossy black bowl cut over thick eyebrows and big round
-- eyes. A genin's kit only: no vest, nothing of an adult jonin.
local function dressLee(model,def)
	local hair=rgb(16,16,20)
	local suit=rgb(52,140,66)
	local suitDark=rgb(38,110,50)
	local warmer=rgb(236,128,38)
	local warmerDark=rgb(204,104,28)
	local belt=rgb(186,36,40)
	local bandage=rgb(238,234,222)
	local skin=Color3.fromRGB(table.unpack(def.Skin))
	local cap=model:FindFirstChild("Hair");if cap then cap.Color=hair;cap.Transparency=1 end
	face(model,rgb(14,14,18),hair)
	-- Big round eyes with small dark irises; the thin brows give way to his own.
	for _,p in model:GetChildren() do
		if p.Name=="Eye" then p.Size=Vector3.new(.32,.27,.04) end
		if p.Name=="Iris" then p.Size=Vector3.new(.1,.1,.03) end
		if p.Name=="Brow" then p.Transparency=1 end
	end
	for _,side in {-1,1} do
		wear(model,"Head","ThickBrow",Vector3.new(.42,.15,.05),CFrame.new(side*.3,.31,-.82)*A(0,0,R(side*-6)),hair)
	end
	-- The bowl cut: a smooth glossy cap, a fringe cut straight across the
	-- forehead, straight sides down to the jaw.
	local bowl=hairCap(model,hair)
	if bowl then bowl.Reflectance=.12 end
	wear(model,"Head","BowlFringe",Vector3.new(1.72,.34,.18),CFrame.new(0,.5,-.8),hair)
	for _,side in {-1,1} do
		wear(model,"Head","BowlSide",Vector3.new(.18,.95,1.3),CFrame.new(side*.86,.12,.02),hair)
	end
	wear(model,"Head","BowlBack",Vector3.new(1.72,1.15,.26),CFrame.new(0,.08,.78),hair)
	-- The one-piece suit, from the collar to the ankles.
	for _,name in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg"} do
		local part=model:FindFirstChild(name);if part then part.Color=suit end
	end
	wear(model,"UpperTorso","Collar",Vector3.new(1.3,.22,1.06),CFrame.new(0,.76,.02),suitDark)
	-- The Leaf headband, worn as a red belt with the plate in front.
	wear(model,"LowerTorso","HeadbandBelt",Vector3.new(2.08,.28,1.08),CFrame.new(0,.28,0),belt,Enum.Material.SmoothPlastic)
	wear(model,"LowerTorso","BeltPlate",Vector3.new(.8,.3,.06),CFrame.new(0,.28,-.57),rgb(176,184,194),Enum.Material.Metal)
	wear(model,"LowerTorso","LeafMark",Vector3.new(.28,.13,.02),CFrame.new(0,.3,-.61),rgb(70,78,90),Enum.Material.Metal)
	for _,side in {-1,1} do
		wear(model,"LowerTorso","BeltTail",Vector3.new(.16,.6,.06),CFrame.new(side*.22,.02,.56)*A(R(-10),0,R(side*8)),belt,Enum.Material.SmoothPlastic)
	end
	for _,side in {"Left","Right"} do
		-- Orange leg warmers from the knee to the ankle, rolled at both ends.
		wear(model,side.."LowerLeg","LegWarmer",Vector3.new(.98,.92,.98),CFrame.new(0,-.06,0),warmer,Enum.Material.SmoothPlastic)
		wear(model,side.."LowerLeg","WarmerRoll",Vector3.new(1.02,.16,1.02),CFrame.new(0,.42,0),warmerDark,Enum.Material.SmoothPlastic)
		wear(model,side.."LowerLeg","WarmerCuff",Vector3.new(1.04,.18,1.04),CFrame.new(0,-.5,0),warmerDark,Enum.Material.SmoothPlastic)
		local foot=model:FindFirstChild(side.."Foot");if foot then foot.Color=rgb(40,48,72) end
		wear(model,side.."Foot","Toes",Vector3.new(.7,.16,.34),CFrame.new(0,.1,-.42),skin)
		-- Hands wrapped in bandages for training, a few turns up the wrist.
		local hand=model:FindFirstChild(side.."Hand");if hand then hand.Color=bandage end
		for k=0,1 do
			wear(model,side.."LowerArm","BandageWrap",Vector3.new(.8,.07,.8),CFrame.new(0,-.36+k*.14,0)*A(0,0,R(6)),rgb(222,216,202))
		end
	end
end
-- Naruto in Part I (13, the Chunin Exam to the Valley of the End): the orange
-- jumpsuit with blue shoulders and the white standing collar, the red Uzumaki
-- spiral on the back, the blue-cloth headband, spiky blond hair, blue eyes,
-- three whisker marks on each cheek, a kunai holster on the bandaged right
-- thigh, blue sandals. A genin's kit, nothing of Part II. Flat SmoothPlastic.
local function dressNaruto(model,def)
	local hair=rgb(250,206,70)
	local hairShade=rgb(226,170,40)
	local orange=rgb(244,130,36)
	local orangeDark=rgb(214,104,24)
	local blue=rgb(36,52,110)
	local cloth=rgb(40,62,140)
	local white=rgb(238,236,228)
	local skin=Color3.fromRGB(table.unpack(def.Skin))
	local cap=model:FindFirstChild("Hair");if cap then cap.Color=hair;cap.Transparency=1 end
	face(model,rgb(60,130,230),hairShade)
	for _,side in {-1,1} do
		for k=0,2 do
			wear(model,"Head","Whisker",Vector3.new(.28,.03,.02),CFrame.new(side*.46,-.14-k*.09,-.78)*A(0,0,R(side*(8-k*8))),rgb(80,58,46))
		end
	end
	hairCap(model,hair)
	-- Spikes all round, wilder than Minato's, a ragged fringe over the headband.
	local spikes={
		{Vector3.new(0,.82,.2),Vector3.new(0,.75,.6),.95,.6,.38},
		{Vector3.new(-.42,.74,.25),Vector3.new(-.6,.6,.5),.9,.52,.36},
		{Vector3.new(.42,.74,.25),Vector3.new(.6,.6,.5),.9,.52,.36},
		{Vector3.new(0,.5,.62),Vector3.new(0,.15,1),.85,.62,.38},
		{Vector3.new(-.5,.34,.56),Vector3.new(-.6,0,.9),.78,.5,.34},
		{Vector3.new(.5,.34,.56),Vector3.new(.6,0,.9),.78,.5,.34},
		{Vector3.new(-.74,.56,.05),Vector3.new(-1,.45,.2),.62,.44,.3},
		{Vector3.new(.74,.56,.05),Vector3.new(1,.45,.2),.62,.44,.3},
		{Vector3.new(-.3,.86,-.22),Vector3.new(-.4,1,-.2),.55,.4,.3},
		{Vector3.new(.3,.86,-.22),Vector3.new(.4,1,-.2),.55,.4,.3},
		{Vector3.new(0,-.1,.7),Vector3.new(0,-.6,.8),.6,.6,.3},
		{Vector3.new(-.62,.1,.4),Vector3.new(-.9,-.2,.5),.55,.42,.28},
		{Vector3.new(.62,.1,.4),Vector3.new(.9,-.2,.5),.55,.42,.28},
	}
	for index,s in spikes do spike(model,s[1],s[2],s[3],s[4],s[5],if index%2==0 then hairShade else hair) end
	for _,x in {-.4,-.13,.13,.4} do spike(model,Vector3.new(x,.6,-.55),Vector3.new(x*.5,-.75,-.6),.5,.4,.22,hair) end
	headband(model,false)
	for _,p in model:GetChildren() do if p.Name=="Headband" or p.Name=="HeadbandTail" then p.Color=cloth end end
	-- The jumpsuit, from the collar to the ankles.
	for _,name in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg"} do
		local part=model:FindFirstChild(name);if part then part.Color=orange end
	end
	wear(model,"UpperTorso","ShoulderPanel",Vector3.new(2.06,.42,1.06),CFrame.new(0,.52,0),blue)
	for _,side in {"Left","Right"} do wear(model,side.."UpperArm","ShoulderCap",Vector3.new(.86,.4,.86),CFrame.new(0,.36,0),blue) end
	wear(model,"UpperTorso","Collar",Vector3.new(1.36,.42,1.1),CFrame.new(0,.86,.02),white)
	wear(model,"UpperTorso","Zip",Vector3.new(.06,1.1,.03),CFrame.new(0,-.1,-.52),white)
	cyl(wear(model,"UpperTorso","ZipRing",Vector3.new(.04,.2,.2),CFrame.new(0,.5,-.56)*A(0,R(90),0),white))
	-- The red Uzumaki spiral on the back.
	cyl(wear(model,"UpperTorso","Spiral",Vector3.new(.04,.78,.78),CFrame.new(0,-.08,.53)*A(0,R(90),0),rgb(196,40,36)))
	cyl(wear(model,"UpperTorso","SpiralInner",Vector3.new(.045,.38,.38),CFrame.new(.06,-.06,.535)*A(0,R(90),0),orange))
	for _,side in {"Left","Right"} do
		wear(model,side.."LowerArm","Cuff",Vector3.new(.82,.16,.82),CFrame.new(0,-.4,0),orangeDark)
		wear(model,side.."LowerLeg","PantCuff",Vector3.new(.86,.18,.86),CFrame.new(0,-.42,0),orangeDark)
		local foot=model:FindFirstChild(side.."Foot");if foot then foot.Color=cloth end
		wear(model,side.."Foot","Toes",Vector3.new(.7,.16,.34),CFrame.new(0,.1,-.42),skin)
	end
	wear(model,"RightUpperLeg","ThighBandage",Vector3.new(.9,.42,.9),CFrame.new(0,0,0),white)
	wear(model,"RightUpperLeg","Holster",Vector3.new(.24,.5,.5),CFrame.new(.5,-.05,0),blue)
	wear(model,"LowerTorso","ToolPouch",Vector3.new(.66,.4,.3),CFrame.new(0,.1,.62),rgb(70,64,58))
end
-- Temari between the Chunin Exam and the Sasuke retrieval (15, roster wave):
-- sandy hair in four short spiky tufts, the Sand headband on the forehead, the
-- light lilac short kimono with a crimson obi, fishnet at the elbows and knees,
-- bare legs and sandals. The iron fan is not costume: GaleFX carries it (on the
-- back at rest, in the hand for the fight). All flat SmoothPlastic.
local function dressTemari(model,def)
	local hair=rgb(226,196,120)
	local hairShade=rgb(196,164,92)
	local kimono=rgb(186,170,204)
	local kimonoShade=rgb(160,144,182)
	local obi=rgb(176,40,52)
	local mesh=rgb(62,62,70)
	local skin=Color3.fromRGB(table.unpack(def.Skin))
	local cap=model:FindFirstChild("Hair");if cap then cap.Color=hair;cap.Transparency=1 end
	face(model,rgb(52,112,96),hairShade)
	hairCap(model,hair)
	-- Four short tufts at the back, two each side, pointing out and down.
	for _,s in {{Vector3.new(-.55,.3,.5),Vector3.new(-.75,.35,.6)},{Vector3.new(.55,.3,.5),Vector3.new(.75,.35,.6)},
		{Vector3.new(-.5,-.25,.6),Vector3.new(-.7,-.45,.55)},{Vector3.new(.5,-.25,.6),Vector3.new(.7,-.45,.55)}} do
		local lock=spike(model,s[1],s[2],.95,.5,.32,hair)
		if lock then lock.Name="TemariPonytail" end
		local tie=wear(model,"Head","HairTie",Vector3.new(.2,.2,.2),CFrame.new(s[1]),rgb(60,46,40))
		if tie then tie.Shape=Enum.PartType.Ball end
	end
	-- A fringe parted to the side, short locks framing the face.
	for _,x in {-.4,-.08,.26} do spike(model,Vector3.new(x,.62,-.56),Vector3.new(x*.4-.1,-.75,-.55),.48,.4,.22,hair) end
	for _,side in {-1,1} do wear(model,"Head","Bang",Vector3.new(.18,.7,.32),CFrame.new(side*.8,.1,-.4)*A(R(4),0,R(side*4)),hair) end
	-- The Sand headband on the forehead.
	wear(model,"Head","Headband",Vector3.new(1.66,.24,1.66),CFrame.new(0,.36,0),rgb(40,40,48))
	wear(model,"Head","HeadbandPlate",Vector3.new(.86,.3,.06),CFrame.new(0,.36,-.85),rgb(176,184,194),Enum.Material.Metal)
	wear(model,"Head","SandMark",Vector3.new(.26,.12,.02),CFrame.new(0,.37,-.89),rgb(70,78,90),Enum.Material.Metal)
	-- The kimono: top, short sleeves, the skirt over the thighs, the crossed collar.
	for _,name in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftUpperLeg","RightUpperLeg"} do
		local part=model:FindFirstChild(name);if part then part.Color=kimono end
	end
	wear(model,"UpperTorso","KimonoCollar",Vector3.new(.08,1.0,.04),CFrame.new(-.18,.25,-.53)*A(0,0,R(-28)),kimonoShade)
	wear(model,"UpperTorso","KimonoCollar",Vector3.new(.08,1.0,.04),CFrame.new(.18,.25,-.53)*A(0,0,R(28)),kimonoShade)
	wear(model,"LowerTorso","KimonoSkirt",Vector3.new(2.16,1.35,1.2),CFrame.new(0,-.62,0),kimono)
	wear(model,"LowerTorso","KimonoHem",Vector3.new(2.2,.1,1.24),CFrame.new(0,-1.3,0),kimonoShade)
	-- The crimson obi and its knot at the back.
	wear(model,"LowerTorso","Obi",Vector3.new(2.12,.5,1.12),CFrame.new(0,.36,0),obi)
	wear(model,"LowerTorso","ObiKnot",Vector3.new(.7,.42,.3),CFrame.new(0,.38,.66),obi)
	for _,side in {"Left","Right"} do
		wear(model,side.."UpperArm","Sleeve",Vector3.new(.9,.5,.9),CFrame.new(0,.25,0),kimono)
		local armLow=model:FindFirstChild(side.."LowerArm");if armLow then armLow.Color=skin end
		local legLow=model:FindFirstChild(side.."LowerLeg");if legLow then legLow.Color=skin end
		-- Fishnet at the elbows and knees.
		wear(model,side.."LowerArm","Fishnet",Vector3.new(.8,.36,.8),CFrame.new(0,.3,0),mesh)
		wear(model,side.."LowerLeg","Fishnet",Vector3.new(.84,.4,.84),CFrame.new(0,.36,0),mesh)
		local foot=model:FindFirstChild(side.."Foot");if foot then foot.Color=rgb(44,46,62) end
		wear(model,side.."Foot","Toes",Vector3.new(.7,.16,.34),CFrame.new(0,.1,-.42),skin)
	end
end
local function soften(model)
	local head=model:FindFirstChild("Head")
	if head and not head:FindFirstChildOfClass("SpecialMesh") then
		-- A slightly larger, rounded head reads as a 12-14 year old, not an adult.
		local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Head;mesh.Scale=Vector3.new(1.24,1.26,1.24);mesh.Parent=head
	end
end
-- Costumes of the roster breadth pass register here by fighter name, built
-- from the same helpers (Server/Costumes*: install(dressers, kit)).
World.dressers={}
-- A drawn face for a fighter whose costume has none: eyes in the fighter's
-- own hair colour family for the brows, a calm look.
function World.defaultFace(model,def)
	local head=model:FindFirstChild("Head")
	if not head then return end
	local hx,hy,hz=head.Size.X/2,head.Size.Y/2,head.Size.Z/2
	local saved=Face.BoxProfile
	Face.BoxProfile={{-hy,hx*.96,hz*.99,7},{-hy*.6,hx,hz,9},{hy*.6,hx,hz,9},{hy,hx*.96,hz*.99,7}}
	Face.useShape("box")
	local hair=Color3.fromRGB(table.unpack(def.Hair or {40,32,30}))
	local iris=if def.Iris then Color3.fromRGB(table.unpack(def.Iris)) else Color3.fromRGB(table.unpack(def.Color or {80,70,60})):Lerp(Color3.fromRGB(30,26,30),.45)
	pcall(Face.build,model,{iris=iris,irisDark=iris:Lerp(Color3.new(0,0,0),.5),skin=Color3.fromRGB(table.unpack(def.Skin or {250,224,200})),
		brow=hair:Lerp(Color3.new(0,0,0),.15),lash=Color3.fromRGB(26,22,28),mood="calm",sclera=Vector2.new(.3,.27),eyeX=.3,eyeY=-.04,
		-- (13/11) the Uchiha of the later waves (Shisui, Madara) carry a Sharingan
		tomoe=Face.tomoeFor(def.Name)})
	Face.useShape("can")
	Face.BoxProfile=saved
end
-- `def` is the kit; `body` (optional) the look worn (DEC-036). The costume
-- is the look's; the pieces that serve a technique are marked KitItem.
function World.dress(model,def,body)
	def=World.lookDef(body,def)
	soften(model)
	-- The rig's coloured test sash is replaced by each costume's own belt.
	local sash=model:FindFirstChild("Sash");if sash then sash.Transparency=1 end
	-- The 8 main fighters wear the final-beta looks (Server/Looks): body
	-- form, head gear fitted to the head, cone hair, drawn faces.
	local look=Looks.dressers[def.Name]
	if look then
		local hair=model:FindFirstChild("Hair");if hair then hair.Transparency=1 end
		-- Blender meshes when they are loaded (Server/LookMeshes): the face is
		-- then drawn on their squarer head.
		local meshes=LookMeshes.ready(def.Name)
		Face.useShape(if meshes then "box" else "can")
		look(model,def)
		Face.useShape("can")
		if meshes then LookMeshes.dress(model,def.Name) end
	elseif def.Name=="Minato" then dressMinato(model,def) elseif def.Name=="Itachi" then dressItachi(model,def) elseif def.Name=="Neji" then dressNeji(model,def)
	elseif def.Name=="Sasuke" then dressSasuke(model,def) elseif def.Name=="Gaara" then dressGaara(model,def) end
	if not look then
		if def.Name=="Rock Lee" then dressLee(model,def) end
		if def.Name=="Naruto" then dressNaruto(model,def) end
		if def.Name=="Temari" then dressTemari(model,def) end
		local custom=World.dressers[def.Name]
		if custom then custom(model,def) end
	end
	-- (UI pass 02/11, user: "homogeneity... the eyes") The twelve fighters
	-- without a final look kept the rig's black eye bar while the eight others
	-- have drawn faces: every fighter now gets a drawn face, fitted to the
	-- square head (a near-square profile at the head's own half size).
	if not look and not model:FindFirstChild("FaceEye") then World.defaultFace(model,def) end
	-- Hair and head gear never shadow the face; the body still casts.
	local head=model:FindFirstChild("Head")
	for _,p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then
			local weld=p:FindFirstChildOfClass("WeldConstraint")
			p.CastShadow=not (p==head or (weld and weld.Part0==head))
		end
	end
	World.markKitItems(model,def)
end
-- (DEC-036, AVATAR-001 step 2) The pieces of the worn look that serve one of
-- its prodigy's techniques (Shared/Appearance.KitItems) carry KitItem = that
-- prodigy's id. Marking only: no rule of play reads it yet.
function World.markKitItems(model,lookDef)
	local owner=nil
	for id,d in Fighters do if d==lookDef or (type(d)=="table" and d.Name==lookDef.Name) then owner=id;break end end
	if not owner or not Appearance.KitItems[owner] then return end
	-- (Costume pieces are the model's own children, as dress reads them above.)
	for _,p in model:GetChildren() do
		if p:IsA("BasePart") and Appearance.isKitItem(owner,p.Name) then p:SetAttribute("KitItem",owner) end
	end
end
-- The breadth-pass costume modules get the costume helpers (no require back
-- into World: one install line per module).
local COSTUME_KIT={wear=wear,cyl=cyl,headband=headband,face=face,hairCap=hairCap,spike=spike,rgb=rgb,A=A,R=R}
require(script.Parent.Costumes).install(World.dressers,COSTUME_KIT)
for _,kit in {require(script.Parent.Wave1Kit),require(script.Parent.Wave2Kit),require(script.Parent.Wave3Kit),require(script.Parent.Wave4Kit)} do kit.dress(World.dressers,COSTUME_KIT) end
function World.pose(a,now,dt)
 Animation.step(a,now)
end
return World
