-- Sortir un modèle de Studio vers Blender (OUTILLEUR, 21/12, DEC-064 / DEC-065).
--
-- François, 21/12 : « Pk ça peut pas importer trouve une solution ». Le jeu ne
-- peut pas charger un modèle gratuit d'un autre créateur (InsertService:
-- LoadAsset : « Requester does not have permission for Asset »), et DEC-065 veut
-- que tout ce qui entre dans le jeu passe par Blender. Ce module lit la forme
-- de chaque pièce dans Studio (Édition, execute_luau) et la range en JSON dans
-- des StringValue (ServerStorage.NDExtract.<nom>). export_rbxm (robloxstudio-mcp)
-- écrit ce dossier sur le Mac ; tools/envoi/vers_blender.py le relit dans
-- Blender (avec tools/envoi/rbxm.py) et bâtit le .blend.
--
--   NDExtract.model(root)            les pièces de root (Model ou BasePart) : table
--   NDExtract.store(nom, root)       la même chose, rangée dans ServerStorage.NDExtract.<nom> ; un résumé JSON
--   NDExtract.fromAsset(nom, id)     game:GetObjects(id) (comme la Boîte à outils), puis store
--
-- Une MeshPart est lue par AssetService:CreateEditableMeshAsync : sommets, faces,
-- UV, en mètres du mesh, puis ramenée à sa taille (Size / MeshSize) et à son
-- CFrame. Roblox ne la donne que si le mesh appartient au compte (créé par lui,
-- ou pris sur le Creator Store) ; sinon la pièce est notée « refusée » avec sa
-- place et sa taille, et Blender pose une boîte à sa place. Les Parts (bloc,
-- boule, cylindre, coin) sont décrites par leur forme. Rien n'est enregistré.
local AssetService=game:GetService("AssetService")
local HttpService=game:GetService("HttpService")
local ServerStorage=game:GetService("ServerStorage")

local NDExtract={}
NDExtract.CHUNK=150000 -- caractères par StringValue

local function r4(x) return math.floor(x*10000+.5)/10000 end
local function v3(v) return {r4(v.X),r4(v.Y),r4(v.Z)} end
local function cf12(cf)
	local x,y,z,a,b,c,d,e,f,g,h,i=cf:GetComponents()
	return {r4(x),r4(y),r4(z),r4(a),r4(b),r4(c),r4(d),r4(e),r4(f),r4(g),r4(h),r4(i)}
end

-- The mesh of a MeshPart, in its own units, centred on its bounding box.
local function meshOf(mp)
	local ok,em=pcall(function() return AssetService:CreateEditableMeshAsync(Content.fromUri(mp.MeshId)) end)
	if not ok or not em then return nil,tostring(em) end
	local index,pos={},{}
	local lo,hi=Vector3.new(math.huge,math.huge,math.huge),Vector3.new(-math.huge,-math.huge,-math.huge)
	for n,vid in em:GetVertices() do
		local p=em:GetPosition(vid)
		index[vid]=n-1
		pos[n]=p
		lo=lo:Min(p);hi=hi:Max(p)
	end
	local centre=(lo+hi)/2
	local verts={}
	for _,p in pos do
		local q=p-centre
		table.insert(verts,r4(q.X));table.insert(verts,r4(q.Y));table.insert(verts,r4(q.Z))
	end
	local faces,uvs={},{}
	for _,fid in em:GetFaces() do
		local fv=em:GetFaceVertices(fid)
		for _,vid in fv do table.insert(faces,index[vid]) end
		local okuv,ids=pcall(function() return em:GetFaceUVs(fid) end)
		for k=1,#fv do
			local uv=okuv and ids and ids[k] and em:GetUV(ids[k])
			table.insert(uvs,uv and r4(uv.X) or 0);table.insert(uvs,uv and r4(uv.Y) or 0)
		end
	end
	local size=hi-lo
	em:Destroy()
	return {v=verts,f=faces,uv=uvs,native=v3(size),sides=3}
end

function NDExtract.model(root)
	local list={}
	local function add(p)
		local rec={name=p.Name,class=p.ClassName,cf=cf12(p.CFrame),size=v3(p.Size),
			color={r4(p.Color.R),r4(p.Color.G),r4(p.Color.B)},material=p.Material.Name,transparency=r4(p.Transparency)}
		if p:IsA("MeshPart") then
			rec.meshId=p.MeshId;rec.texture=p.TextureID
			local mesh,why=meshOf(p)
			if mesh then rec.mesh=mesh else rec.refused=why end
		elseif p:IsA("WedgePart") then rec.shape="Wedge"
		elseif p:IsA("CornerWedgePart") then rec.shape="CornerWedge"
		elseif p:IsA("Part") then rec.shape=p.Shape.Name
		else rec.shape="Block" end
		-- a SpecialMesh changes how a Part looks: noted, drawn as its part
		local sm=p:FindFirstChildWhichIsA("SpecialMesh")
		if sm then rec.special={type=sm.MeshType.Name,meshId=sm.MeshId,scale=v3(sm.Scale)} end
		table.insert(list,rec)
	end
	if root:IsA("BasePart") then add(root) end
	for _,d in root:GetDescendants() do
		if d:IsA("BasePart") then add(d) end
	end
	return list
end

function NDExtract.store(name,root,source)
	local parts=NDExtract.model(root)
	local data={name=name,source=source,parts=parts}
	local json=HttpService:JSONEncode(data)
	local holder=ServerStorage:FindFirstChild("NDExtract") or Instance.new("Folder")
	holder.Name="NDExtract";holder.Parent=ServerStorage
	local old=holder:FindFirstChild(name)
	if old then old:Destroy() end
	local f=Instance.new("Folder");f.Name=name
	local n=0
	for i=1,#json,NDExtract.CHUNK do
		n+=1
		local s=Instance.new("StringValue");s.Name=string.format("chunk%04d",n);s.Value=string.sub(json,i,i+NDExtract.CHUNK-1)
		s.Parent=f
	end
	f.Parent=holder
	local meshes,refused,prims=0,0,0
	for _,p in parts do
		if p.mesh then meshes+=1 elseif p.refused then refused+=1 else prims+=1 end
	end
	return HttpService:JSONEncode({path=f:GetFullName(),parts=#parts,meshes=meshes,refused=refused,primitives=prims,chunks=n,chars=#json,
		why=(function() for _,p in parts do if p.refused then return p.refused end end return nil end)()})
end

function NDExtract.fromAsset(name,id,source)
	local objs=game:GetObjects("rbxassetid://"..id)
	local m=Instance.new("Model");m.Name=name
	for _,o in objs do o.Parent=m end
	local out=NDExtract.store(name,m,source or ("rbxassetid://"..id))
	m:Destroy()
	return out
end

return NDExtract
