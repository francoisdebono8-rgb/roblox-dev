-- (13/11, user: « il va nous falloir des vrais modèles 3D, des vrais modèles de
-- technique ») The game's modelled props: weapons, the sand of Gaara's
-- ultimate, and what comes next. tools/blender/fx_models.py models them and
-- writes Client/MeshData (packed vertices, colours, triangles); this module
-- builds each piece once on the client with AssetService:CreateEditableMesh
-- (like VfxKit's textures: nothing to upload) and hands out clones.
--   MeshKit.prepare()          builds every template (yields; run it in the background)
--   MeshKit.has(name)          true once that model is ready
--   MeshKit.model(name)        a Model: a transparent "Root" (PrimaryPart) at the
--                              model's origin and its pieces welded to it; nil if
--                              not ready (the caller keeps its part-built version)
--   MeshKit.part(name,piece)   one piece's MeshPart clone (or nil)
-- Presentation only. Headless (no AssetService) nothing is built and every
-- caller keeps its primitives.
local MeshKit={ready={},state="idle",error=nil}
local okData,Data=pcall(require,script.Parent.MeshData)
MeshKit.Data=if okData then Data else {}
-- (14/11) Konoha's buildings and props (tools/blender/konoha_models.py writes
-- Client/HubMeshData; Client/HubDress puts them in the village): built after
-- the weapons, so a duel's props are never late because of a house.
MeshKit.Late={}
-- (pure, 21/12) The models of the plan's village whose every piece is published
-- as it is modelled now: model -> its pieces as MeshKit loads them.
function MeshKit.published(plan,meshes)
	local out={}
	for model,pieces in plan.Pieces do
		local list={}
		for _,p in pieces do
			local entry=meshes[model] and meshes[model][p[1]]
			if entry and entry[2]==p[9] then
				table.insert(list,{name=p[1],mat=p[2],o={p[3],p[4],p[5]},h={p[6]/2,p[7]/2,p[8]/2},asset=entry[1],seen=true,noShadow=plan.Flat[model]==true})
			end
		end
		if #list==#pieces then out["V1_"..model]=list end
	end
	return out
end
do
	-- (21/12) in the village of François's plan (Shared/VillageMap), its own
	-- models, already meshes on Roblox (Shared/VillageMeshes): nothing to build,
	-- each loaded by its id; of the old village's, only what still stands (the
	-- forest's trees, the masters' posts)
	local okV,Village=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.VillageMap) end)
	local plan=okV and type(Village)=="table" and Village.on==true and Village.Plan or nil
	-- (26/12) and round François's own village, only what Shared/RoundVillage.Models names
	local okR,Round=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.RoundVillage) end)
	local only=if okR and type(Round)=="table" and (plan or Round.on==true) then Round.Models else nil
	local okHub,HubData=pcall(require,script.Parent.HubMeshData)
	if okHub and type(HubData)=="table" then
		for name,pieces in HubData do
			if not only or only[name] then MeshKit.Data[name]=pieces;MeshKit.Late[name]=true end
		end
	end
	if plan then
		local okM,Meshes=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.VillageMeshes) end)
		for name,list in MeshKit.published(plan,okM and Meshes or {}) do MeshKit.Data[name]=list;MeshKit.Late[name]=true end
	end
end
-- (21/12, François: « les raccords des arbres sont grotesques ») The print of a
-- piece's data: a published mesh stands for it only while it is the same
-- (HubMeshAssets). The trees and the cliff's woods were modelled anew in
-- November and December, their old meshes still loaded by name and stretched to
-- the new sizes: a trunk that no longer met its crown.
function MeshKit.printOf(spec)
	local d,n=spec.d,#spec.d
	return spec.n.."/"..spec.m.."/"..string.sub(d,n//4+1,n//4+8)..string.sub(d,n//2+1,n//2+8)..string.sub(d,-10,-3)
end
-- model/piece -> built with its triangles turned (below)
MeshKit.FLIP={["HokageCliff/Cliff"]=true}
-- (14/11, DEV: 7-12 s building the village on the player's computer, the
-- village changing shape meanwhile) Pieces published as meshes
-- (tools/blender/hub_fbx.py -> Studio import -> hub_to_luau.py) are loaded by
-- their id like any mesh; only the others are still built here.
do
	-- (the headless suite's script has no instance tree: pcall)
	local _,module=pcall(function() return script.Parent:FindFirstChild("HubMeshAssets") end)
	local okAssets,Assets=false,nil
	if module then okAssets,Assets=pcall(require,module) end
	if okAssets and type(Assets)=="table" then
		for name,ids in Assets do
			for _,spec in MeshKit.Data[name] or {} do
				local entry=ids[spec.name]
				if entry and entry[2]==MeshKit.printOf(spec) then spec.asset=entry[1] end
			end
		end
	end
	-- (27/11, passe 4: the Hokage cliff unseen from the village, the heads'
	-- scaffold floating before an empty sky) Pieces exported wound inside out:
	-- their faces look away from where they are seen. Built here with their
	-- triangles turned (their published mesh has the same fault) until the
	-- ANIMATEUR's exporter (tools/blender/konoha_models.py) turns them itself.
	for key in MeshKit.FLIP do
		local name,piece=string.match(key,"^([^/]+)/(.+)$")
		for _,spec in MeshKit.Data[name] or {} do
			if spec.name==piece then spec.flip=true;spec.asset=nil end
		end
	end
end

-- base64 -> buffer
local B64={}
do
	local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i=1,64 do B64[string.byte(alphabet,i)]=i-1 end
end
function MeshKit.decode(s)
	local n=#s
	local pad=0
	if string.sub(s,-2)=="==" then pad=2 elseif string.sub(s,-1)=="=" then pad=1 end
	local out=buffer.create(n//4*3-pad)
	local o=0
	local size=buffer.len(out)
	for i=1,n,4 do
		local a,b,c,d=string.byte(s,i,i+3)
		local x=bit32.bor(bit32.lshift(B64[a] or 0,18),bit32.lshift(B64[b] or 0,12),bit32.lshift(B64[c] or 0,6),B64[d] or 0)
		if o<size then buffer.writeu8(out,o,bit32.rshift(x,16)) end
		if o+1<size then buffer.writeu8(out,o+1,bit32.band(bit32.rshift(x,8),255)) end
		if o+2<size then buffer.writeu8(out,o+2,bit32.band(x,255)) end
		o+=3
	end
	return out
end

-- The piece's arrays: positions (round its centre), colours, triangles.
function MeshKit.unpack(spec)
	local raw=MeshKit.decode(spec.d)
	local n,m=spec.n,spec.m
	local h=spec.h
	local pos,col,tri=table.create(n),table.create(n),table.create(m*3)
	local at=0
	for i=1,n do
		local x=buffer.readu16(raw,at)/65535*2-1
		local y=buffer.readu16(raw,at+2)/65535*2-1
		local z=buffer.readu16(raw,at+4)/65535*2-1
		pos[i]=Vector3.new(x*h[1],y*h[2],z*h[3])
		at+=6
	end
	-- (27/12) `gain`: the colours lifted (a piece whose shading was baked too dark, Client/Cloth)
	local g=tonumber(spec.gain) or 1
	-- "auto": only a piece whose colours are dark as a whole (its mean under half) is lifted to 0.92
	if spec.gain=="auto" then
		local sum=0
		for i=0,n-1 do
			local o=at+i*3
			sum+=(buffer.readu8(raw,o)+buffer.readu8(raw,o+1)+buffer.readu8(raw,o+2))/3
		end
		local mean=if n>0 then sum/n/255 else 1
		g=if mean<.5 then .92/mean else 1
	end
	for i=1,n do
		local r,gr,b=buffer.readu8(raw,at),buffer.readu8(raw,at+1),buffer.readu8(raw,at+2)
		if g~=1 then r,gr,b=math.min(255,r*g),math.min(255,gr*g),math.min(255,b*g) end
		col[i]=Color3.fromRGB(r,gr,b)
		at+=3
	end
	for k=1,m*3 do
		tri[k]=buffer.readu16(raw,at)+1
		at+=2
	end
	return pos,col,tri
end

local MATERIAL={}
for _,name in {"Metal","Fabric","Sand","Slate","Rock","Glass","Neon","Wood","SmoothPlastic","Plastic","Ice","Concrete","Granite","Grass","Marble","ForceField"} do
	local ok,m=pcall(function() return Enum.Material[name] end)
	if ok then MATERIAL[name]=m end
end

local function fromAsset(spec)
	local AssetService=game:GetService("AssetService")
	-- (24/11, the OUTILLEUR's collision robot: the Hokage stairs' box stood
	-- 7.5 to 12 studs over three roofs, an invisible wall) a piece that may
	-- stop a body (Client/HubDress.solidify) follows its shape
	-- (21/12) a piece only seen (the plan's village: its solids are the server's)
	-- needs no shape of its own: a box, loaded at once
	local shape=if spec.seen then Enum.CollisionFidelity.Box else Enum.CollisionFidelity.PreciseConvexDecomposition
	local part=AssetService:CreateMeshPartAsync(Content.fromUri(spec.asset),{CollisionFidelity=shape})
	return part
end
-- (26/11, read in a Play of the shared place: MeshKit itself all baked, 339
-- pieces, but 3 hair styles of the outfit never built and the 9 VfxKit
-- textures neither; « Failed to create empty EditableMesh/EditableImage …
-- memory budget limits » about 30 times a Play) The budget is shared by every
-- live EditableMesh and EditableImage of the machine (other Studio windows
-- included) and a refusal passes: the village's 4 builders, the outfits and
-- Konoha's props asked at the same moment. A few meshes are made at a time
-- (MeshKit.SLOTS, across every caller), and a refused one is asked again after
-- a pause (MeshKit.RETRY) before the piece is given up.
MeshKit.SLOTS=3
MeshKit.RETRY={.3,.8,1.6,3}
MeshKit.busy=0
function MeshKit.editable(create,pause)
	pause=pause or task.wait
	for i=0,#MeshKit.RETRY do
		local ok,em=pcall(create)
		if ok and em then return em end
		MeshKit.refused=(MeshKit.refused or 0)+1
		local wait=MeshKit.RETRY[i+1]
		if wait then pause(wait) end
	end
	return nil
end
-- (01/01/2027, read in Studio: his own clothes came thirteen seconds after the game's start, behind the weapons, the village and the whole
-- wardrobe) What is asked from inside MeshKit.hurry goes first: while it waits for a place, nobody else takes one.
MeshKit.urgent=0
local first=setmetatable({},{__mode="k"})
function MeshKit.hurry(fn,...)
	local me=coroutine.running()
	first[me]=true
	local ok,err=pcall(fn,...)
	first[me]=nil
	return ok,err
end
local function slot(pause)
	pause=pause or task.wait
	local mine=first[coroutine.running()]==true
	if mine then MeshKit.urgent+=1 end
	while MeshKit.busy>=MeshKit.SLOTS or (not mine and MeshKit.urgent>0) do pause() end
	if mine then MeshKit.urgent-=1 end
	MeshKit.busy+=1
end
MeshKit.slot=slot
-- A MeshPart template as every caller wants it (the authored size kept: the
-- mesh's bounds are the packed half extents).
local function finish(part,spec)
	part.Name=spec.name
	part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
	-- (22/12, seen in Studio) a village lantern at full white burns yellow: its
	-- amber comes back a third lower
	part.Color=if spec.seen and spec.mat=="Neon" then Color3.fromRGB(172,164,158) else Color3.new(1,1,1)
	part.Material=MATERIAL[spec.mat] or Enum.Material.SmoothPlastic
	if spec.both then part.DoubleSided=true end -- (a cloth of one sheet: seen from inside too)
	part.Transparency=spec.alpha or 0
	part.Reflectance=spec.reflect or 0
	part.Size=Vector3.new(spec.h[1]*2,spec.h[2]*2,spec.h[3]*2)
	return part
end
-- (DESIGN 25/12, the tailor's workshop) `tile`: this piece wears a surface of the village's kit
-- (assets/KonohaV2Surfaces.rbxmx, put on by Client/UiSets): where a corner falls on that picture,
-- `tile` studs wide, its boards or rows along `axis` (pure).
function MeshKit.uv(p,n,axis,tile)
	local x,y,z=math.abs(n.X),math.abs(n.Y),math.abs(n.Z)
	local flat=if x>=y and x>=z then "x" elseif y>=z then "y" else "z"
	local at={x=p.X,y=p.Y,z=p.Z}
	local along=if flat~=axis then axis else (if axis=="y" then "z" else "y")
	local across="x"
	for _,k in {"x","z","y"} do if k~=flat and k~=along then across=k;break end end
	return Vector2.new(at[across]/tile,-at[along]/tile)
end
-- (DESIGN 26/12, the workshop of V5) `from`: this piece wears a picture taken by one fixed lens
-- (tools/design/atelier_v5/bake5.py: Blender's own light on it): where a point falls on it (pure).
-- {eye x,y,z, pitch and fov in degrees, aspect, the picture's left and right edges}
function MeshKit.seen(x,y,z,from)
	local t=math.tan(math.rad(from[5]/2));local p=math.rad(from[4])
	x-=from[1];y-=from[2];z-=from[3]
	local f=y*math.sin(p)+z*math.cos(p)
	return (.5-x/(2*f*t*from[6])-from[7])/(from[8]-from[7]),.5-(y*math.cos(p)-z*math.sin(p))/(2*f*t)
end
-- The packed vertices, colours and normals into an EditableMesh.
local function fill(em,spec,override)
	local pos,col,tri=MeshKit.unpack(spec)
	if override then pos=override end
	local ids,cols=table.create(#pos),table.create(#pos)
	for i,p in pos do
		ids[i]=em:AddVertex(p)
		cols[i]=em:AddColor(col[i],1)
	end
	local acc
	if not spec.flat then
		acc=table.create(#pos,Vector3.zero)
		for k=1,#tri,3 do
			local a,b,c=tri[k],tri[k+1],tri[k+2]
			if spec.flip then b,c=c,b end
			local nrm=(pos[b]-pos[a]):Cross(pos[c]-pos[a])
			acc[a]+=nrm;acc[b]+=nrm;acc[c]+=nrm
		end
	end
	local nid={}
	for k=1,#tri,3 do
		local a,b,c=tri[k],tri[k+1],tri[k+2]
		if spec.flip then b,c=c,b end
		local f=em:AddTriangle(ids[a],ids[b],ids[c])
		em:SetFaceColors(f,{cols[a],cols[b],cols[c]})
		if spec.from then
			local list={}
			for j,i in {a,b,c} do
				local q,s=pos[i],spec.shift or {0,0,0}
				list[j]=em:AddUV(Vector2.new(MeshKit.seen(q.X+spec.o[1]+s[1],q.Y+spec.o[2]+s[2],q.Z+spec.o[3]+s[3],spec.from)))
			end
			em:SetFaceUVs(f,list)
		elseif spec.tile then
			local n=(pos[b]-pos[a]):Cross(pos[c]-pos[a])
			local list={}
			for j,i in {a,b,c} do list[j]=em:AddUV(MeshKit.uv(pos[i],n,spec.axis,spec.tile)) end
			em:SetFaceUVs(f,list)
		end
		if spec.flat then
			local nrm=(pos[b]-pos[a]):Cross(pos[c]-pos[a])
			local id=em:AddNormal(if nrm.Magnitude>1e-9 then nrm.Unit else Vector3.yAxis)
			em:SetFaceNormals(f,{id,id,id})
		else
			local list={}
			for j,i in {a,b,c} do
				if not nid[i] then
					local nrm=acc[i]
					nid[i]=em:AddNormal(if nrm.Magnitude>1e-9 then nrm.Unit else Vector3.yAxis)
				end
				list[j]=nid[i]
			end
			em:SetFaceNormals(f,list)
		end
	end
end
-- (DESIGN 26/12, seen from near in the dressing room: sleeves in rags, hems torn, a belt in shreds;
-- the same meshes are whole in Blender) A mesh made here gets the engine's own simplified versions
-- (RenderFidelity Automatic) and wears them at middle graphics, even close. `precise`: never.
local function options(spec)
	return if spec.precise or spec.both or spec.from then {RenderFidelity=Enum.RenderFidelity.Precise} else nil
end
local function fromEditable(spec)
	local AssetService=game:GetService("AssetService")
	local em=MeshKit.editable(function() return AssetService:CreateEditableMesh({}) end)
	if not em then error("EditableMesh refused (memory budget): "..tostring(spec.name),0) end
	-- (14/11, CM QA: « Failed to create empty EditableMesh … memory budget » at
	-- every Play) A client holds only a handful of live EditableMeshes, and a
	-- MeshPart made straight from one keeps it alive: the budget ran out after
	-- a few pieces. Each piece is baked into static content
	-- (AssetService:CreateDataModelContentAsync) and its EditableMesh freed;
	-- only where baking is unavailable is the live mesh kept (as before).
	-- (26/11) a mesh that fails on the way is freed too (it held the budget)
	local ok,part=pcall(function()
		fill(em,spec)
		local okBake,result,content=pcall(function() return AssetService:CreateDataModelContentAsync(Content.fromObject(em)) end)
		if okBake and result==Enum.CreateContentResult.Success and content then
			local baked=AssetService:CreateMeshPartAsync(content,options(spec))
			em:Destroy()
			MeshKit.baked=(MeshKit.baked or 0)+1
			return baked
		end
		MeshKit.live=(MeshKit.live or 0)+1
		return AssetService:CreateMeshPartAsync(Content.fromObject(em),options(spec))
	end)
	if not ok then pcall(function() em:Destroy() end);error(part,0) end
	return part
end
local function build(spec)
	if spec.asset then
		local ok,part=pcall(fromAsset,spec)
		if ok and part then MeshKit.fromAssets=(MeshKit.fromAssets or 0)+1;return finish(part,spec) end
		if spec.seen then error("mesh not loaded: "..tostring(part),0) end
	end
	slot()
	local ok,part=pcall(fromEditable,spec)
	MeshKit.busy-=1
	if not ok then error(part,0) end
	return finish(part,spec)
end

-- (18/12, the outfits fitted to each body, Client/OutfitFit) One packed piece with its
-- vertices moved by `warp(position) -> position` (in the space it will be placed in): the
-- mesh is recentred on its new bounds. Returns the MeshPart template (Size = the new bounds)
-- and the centre of those bounds in the warp's space, or an error.
function MeshKit.buildWarped(spec,warp)
	local pos=MeshKit.unpack(spec)
	local moved=table.create(#pos)
	local lo,hi=Vector3.new(math.huge,math.huge,math.huge),Vector3.new(-math.huge,-math.huge,-math.huge)
	for i,q in pos do
		local w=warp(q)
		moved[i]=w;lo=lo:Min(w);hi=hi:Max(w)
	end
	local centre=(lo+hi)/2
	for i,w in moved do moved[i]=w-centre end
	local AssetService=game:GetService("AssetService")
	slot()
	local ok,part=pcall(function()
		local em=MeshKit.editable(function() return AssetService:CreateEditableMesh({}) end)
		if not em then error("EditableMesh refused (memory budget): "..tostring(spec.name),0) end
		local okFill,made=pcall(function()
			fill(em,spec,moved)
			local okBake,result,content=pcall(function() return AssetService:CreateDataModelContentAsync(Content.fromObject(em)) end)
			if okBake and result==Enum.CreateContentResult.Success and content then
				local baked=AssetService:CreateMeshPartAsync(content,options(spec))
				em:Destroy()
				return baked
			end
			return AssetService:CreateMeshPartAsync(Content.fromObject(em),options(spec))
		end)
		if not okFill then pcall(function() em:Destroy() end);error(made,0) end
		return made
	end)
	MeshKit.busy-=1
	if not ok then error(part,0) end
	finish(part,spec)
	part.Size=Vector3.new(math.max(hi.X-lo.X,.01),math.max(hi.Y-lo.Y,.01),math.max(hi.Z-lo.Z,.01))
	-- (19/12) the moved vertices too, round the part's centre: the skinned sleeves are built
	-- from them (Client/OutfitDress.skin)
	return part,centre,moved
end

-- (DEC-040) One packed piece built on its own (the ninja outfit's pieces,
-- Shared/OutfitMeshes, Client/OutfitDress): a MeshPart template, or an error.
function MeshKit.build(spec) return build(spec) end
-- Builds every template (yields between models so a frame never stalls).
MeshKit.WORKERS=4
-- (23/12, DEV, measured in Studio: in François's village 5 of the old one's 76
-- models stand, and all 76 were built at every arrival: seconds of loading, and
-- the engine's EditableMesh budget spent for nothing, F38, F230) On demand:
-- prepare() builds the weapons and effects; the village's are built when
-- Client/HubDress asks for them by name (MeshKit.late).
MeshKit.onDemand=false
pcall(function() MeshKit.onDemand=require(game:GetService("ReplicatedStorage").NinjaDuel.RoundVillage).on==true end)
-- The names of a pass still to build (pure): the weapons first, then the
-- village's (Late), or only those asked for.
function MeshKit.queue(pass,names,data,late,ready,onDemand)
	local queue={}
	for name in data do
		local isLate=late[name]==true
		if (pass==1)==isLate or ready[name] then continue end
		if names then
			if not table.find(names,name) then continue end
		elseif isLate and onDemand then continue end
		table.insert(queue,name)
	end
	table.sort(queue)
	return queue
end
-- One model's pieces, built (yields, or an error).
function MeshKit.make(name)
	local made={}
	for _,spec in MeshKit.Data[name] do table.insert(made,{part=build(spec),o=Vector3.new(spec.o[1],spec.o[2],spec.o[3]),name=spec.name,noShadow=spec.noShadow}) end
	return made
end
-- (01/01/2027, seen in Studio: the forest he comes into was plain balls on sticks for a minute and a half, then every tree changed in
-- front of him: a dozen pieces, built last, after every weapon) What stands round him is asked first, all of it at once, whatever is
-- being built. Yields; returns how many of them came. One that fails is left to MeshKit.late.
function MeshKit.first(names)
	local left,n=0,0
	for _,name in names do
		if MeshKit.ready[name] or not MeshKit.Data[name] then continue end
		left+=1
		task.spawn(function()
			if MeshKit.hurry(function() MeshKit.ready[name]=MeshKit.make(name) end) then n+=1 end
			left-=1
		end)
	end
	while left>0 do task.wait() end
	return n
end
-- Builds these village models (yields); the ones built or unknown are skipped.
function MeshKit.late(names)
	local queue=MeshKit.queue(2,names,MeshKit.Data,MeshKit.Late,MeshKit.ready,MeshKit.onDemand)
	if #queue==0 then return 0 end
	while MeshKit.state=="loading" do task.wait() end
	if MeshKit.state=="failed" then return 0 end
	MeshKit.prepare(queue)
	return #queue
end
function MeshKit.prepare(names)
	if MeshKit.state=="loading" or MeshKit.state=="failed" then return end
	MeshKit.state="loading"
	local okService=pcall(function() return game:GetService("AssetService").CreateEditableMesh end)
	if not okService then MeshKit.state="failed";MeshKit.error="no AssetService";return end
	-- (14/11, measured in Studio: the 76 models took 11 s one after another,
	-- the village changing in waves for 12 s after the arrival) Each pass
	-- builds MeshKit.WORKERS models at once (each build waits on the engine,
	-- not on the frame).
	for pass=1,2 do
		local queue=MeshKit.queue(pass,names,MeshKit.Data,MeshKit.Late,MeshKit.ready,MeshKit.onDemand)
		local failed=nil
		local running=0
		local function one(name)
			local ok,made=pcall(MeshKit.make,name)
			if not ok then
				local err=made
				-- a village mesh that fails leaves its parts (Client/HubDress);
				-- the weapons stop here as before
				if MeshKit.Late[name] then
					warn("[NinjaDuel] MeshKit: "..name.." unavailable, its parts kept: "..tostring(err))
				else
					failed=failed or tostring(err)
				end
				return
			end
			MeshKit.ready[name]=made
		end
		for _,name in queue do
			if failed then break end
			while running>=MeshKit.WORKERS do task.wait() end
			running+=1
			task.spawn(function() one(name);running-=1 end)
		end
		while running>0 do task.wait() end
		if failed then
			MeshKit.state="failed";MeshKit.error=failed
			warn("[NinjaDuel] MeshKit: modelled props unavailable, primitives kept: "..failed)
			return
		end
		if pass==1 then MeshKit.weaponsReady=true end
	end
	MeshKit.state="ready"
end

function MeshKit.has(name) return MeshKit.ready[name]~=nil end
-- A built model's pieces: {part (the template), o (its centre), name}, or nil.
function MeshKit.pieces(name) return MeshKit.ready[name] end

function MeshKit.model(name)
	local t=MeshKit.ready[name]
	if not t then return nil end
	local model=Instance.new("Model");model.Name=name
	local root=Instance.new("Part")
	root.Name="Root";root.Size=Vector3.one*.1;root.Transparency=1
	root.Anchored=true;root.CanCollide=false;root.CanQuery=false;root.CanTouch=false;root.CastShadow=false
	root.CFrame=CFrame.new();root.Parent=model
	for _,entry in t do
		local p=entry.part:Clone()
		p.CFrame=CFrame.new(entry.o)
		p.Anchored=false;p.Massless=true
		p.Parent=model
		local w=Instance.new("WeldConstraint");w.Name="Hold";w.Part0=root;w.Part1=p;w.Parent=root
	end
	model.PrimaryPart=root
	return model
end

function MeshKit.part(name,piece)
	local t=MeshKit.ready[name]
	if not t then return nil end
	for _,entry in t do
		if piece==nil or entry.name==piece then
			local p=entry.part:Clone()
			return p,entry.o
		end
	end
	return nil
end
return MeshKit
