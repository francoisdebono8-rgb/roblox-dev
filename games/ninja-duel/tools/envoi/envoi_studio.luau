-- L'envoi en série : l'étape de Studio (OUTILLEUR, 21/12, DEC-062 / DEC-063).
--
-- Exécuté dans l'Édition d'une Studio (Roblox_Studio execute_luau, datamodel
-- Edit : les droits d'un plugin, qui peuvent régler les cages d'un WrapLayer).
-- tools/envoi/envoi.py écrit l'appel à la fin de ce module (« studio ») :
--
--   NDEnvoi.garment(source, spec)   un vêtement : le Model importé de son FBX
--                                   (inséré par insert_asset) devient une
--                                   Accessory prête à envoyer, dans
--                                   ServerStorage.NDEnvoi.<nom>
--   NDEnvoi.piece(source)           une pièce du kit : les numéros de son mesh
--                                   et de sa texture
--
-- Une Accessory superposée, comme celles faites à la main par l'ANIMATEUR
-- (SetSeriesHero, out_v14/*_Accessory.rbxm, 20/12) :
--   Accessory <nom>  (AccessoryType du type)
--     MeshPart Handle  (le mesh du vêtement, son WrapLayer réglé par l'import,
--                       sa SurfaceAppearance)
--     Attachment <attache du corps>  (BodyFrontAttachment pour un haut,
--                       WaistFrontAttachment pour un bas, Left/RightFoot pour
--                       une chaussure)
-- L'attache est mise là où elle est sur le corps-gabarit de Roblox, dans le
-- repère où le vêtement a été dessiné : la cage de référence du WrapLayer (la
-- cage du gabarit, intacte) a son centre en REF ; le Handle est donc en
-- REF − ReferenceOrigin, et l'attache en TEMPLATE[attache] − Handle. Les
-- chiffres viennent de Rig_and_Attachments_Template.fbx et Combined-Template.fbx
-- (LAB/gen/cages), passés du repère de Blender (z en haut, −y devant) à celui de
-- Roblox ((−x, z, y)) ; ils redonnent au millième les Accessory de l'ANIMATEUR.
local NDEnvoi={}
local ServerStorage=game:GetService("ServerStorage")

NDEnvoi.REF=Vector3.new(0,-0.24325,-0.094)
NDEnvoi.TEMPLATE={
	BodyFrontAttachment=Vector3.new(0,1.055,-0.3852),
	BodyBackAttachment=Vector3.new(0,1.055,0.2398),
	WaistFrontAttachment=Vector3.new(0,0.2147,-0.382),
	WaistBackAttachment=Vector3.new(0,0.2147,0.2467),
	WaistCenterAttachment=Vector3.new(0,0,0),
	NeckAttachment=Vector3.new(0,1.6631,-0.0204),
	HatAttachment=Vector3.new(0,2.4635,-0.0197),
	HairAttachment=Vector3.new(0,2.4635,-0.0197),
	FaceFrontAttachment=Vector3.new(0,2.0454,-0.4227),
	FaceCenterAttachment=Vector3.new(0,2.1127,-0.0197),
	LeftShoulderAttachment=Vector3.new(-0.3863,1.2738,-0.0122),
	RightShoulderAttachment=Vector3.new(0.3863,1.2738,-0.0122),
	LeftCollarAttachment=Vector3.new(-0.368,1.6031,-0.0062),
	RightCollarAttachment=Vector3.new(0.368,1.6031,-0.0062),
	LeftFootAttachment=Vector3.new(-0.6812,-3.164,-0.0679),
	RightFootAttachment=Vector3.new(0.6812,-3.164,-0.0679),
}
-- The body attachment a garment is placed by (the ANIMATEUR's choice for the
-- jacket and the trousers, 20/12).
NDEnvoi.ATTACH={TShirt="BodyFrontAttachment",Shirt="BodyFrontAttachment",Sweater="BodyFrontAttachment",
	Jacket="BodyFrontAttachment",Pants="WaistFrontAttachment",Shorts="WaistFrontAttachment",
	DressSkirt="WaistFrontAttachment",LeftShoe="LeftFootAttachment",RightShoe="RightFootAttachment"}

local function find(path)
	if typeof(path)=="Instance" then return path end
	local node=game
	for part in string.gmatch(tostring(path),"[^%.]+") do
		if part~="game" then node=node and node:FindFirstChild(part) end
	end
	return node
end
local function folder()
	local f=ServerStorage:FindFirstChild("NDEnvoi")
	if not f then f=Instance.new("Folder");f.Name="NDEnvoi";f.Parent=ServerStorage end
	return f
end
local function v3(v) return {math.floor(v.X*10000+.5)/10000,math.floor(v.Y*10000+.5)/10000,math.floor(v.Z*10000+.5)/10000} end
local function content(c)
	local ok,uri=pcall(function() return c.Uri end)
	return ok and uri or tostring(c)
end

-- The garment's MeshPart in an imported Model: the one with a WrapLayer; else
-- the one named after the garment, its cages beside it (<nom>_InnerCage,
-- <nom>_OuterCage) made into its WrapLayer here.
local function garmentPart(model,name)
	local best,cages=nil,{}
	for _,d in model:GetDescendants() do
		if d:IsA("MeshPart") then
			if d:FindFirstChildOfClass("WrapLayer") then return d,"importé" end
			local lower=string.lower(d.Name)
			if string.find(lower,"innercage",1,true) then cages.inner=d
			elseif string.find(lower,"outercage",1,true) then cages.outer=d
			elseif not best or d.Name==name then best=d end
		end
	end
	if best and cages.inner and cages.outer then
		local layer=Instance.new("WrapLayer")
		layer.Name=best.Name.."_WrapLayer"
		layer.ReferenceMeshContent=cages.inner.MeshContent
		layer.CageMeshContent=cages.outer.MeshContent
		layer.ReferenceOrigin=best.CFrame:ToObjectSpace(cages.inner.CFrame)
		layer.CageOrigin=best.CFrame:ToObjectSpace(cages.outer.CFrame)
		layer.Parent=best
		return best,"cages voisines"
	end
	return nil,"pas de MeshPart avec un WrapLayer ni de cages <nom>_InnerCage / _OuterCage"
end

-- spec: {name, type, order?, attachment?}
function NDEnvoi.garment(source,spec)
	local model=find(source)
	if not model then return {ok=false,why="source introuvable : "..tostring(source)} end
	local part,how=garmentPart(model,spec.name)
	if not part then return {ok=false,why=how} end
	local layer=part:FindFirstChildOfClass("WrapLayer")
	local attachName=spec.attachment or NDEnvoi.ATTACH[spec.type]
	local at=attachName and NDEnvoi.TEMPLATE[attachName]
	if not at then return {ok=false,why="pas d'attache pour le type "..tostring(spec.type)} end
	local f=folder()
	local old=f:FindFirstChild(spec.name)
	if old then old:Destroy() end
	local accessory=Instance.new("Accessory")
	accessory.Name=spec.name
	pcall(function() accessory.AccessoryType=Enum.AccessoryType[spec.type] end)
	local handle=part:Clone()
	handle.Name="Handle"
	handle.Anchored=false;handle.CanCollide=false;handle.CanQuery=false;handle.CanTouch=false;handle.Massless=true
	for _,d in handle:GetChildren() do
		if d:IsA("Attachment") or d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("RigidConstraint") then d:Destroy() end
	end
	local hl=handle:FindFirstChildOfClass("WrapLayer")
	hl.Order=spec.order or hl.Order
	hl.Enabled=true
	-- the Handle where the garment was drawn on the template body
	local h=NDEnvoi.REF-hl.ReferenceOrigin.Position
	handle.CFrame=CFrame.new(h)
	local a=Instance.new("Attachment")
	a.Name=attachName
	a.CFrame=CFrame.new(at-h)
	a.Parent=handle
	handle.Parent=accessory
	accessory.Parent=f
	return {ok=true,how=how,path=accessory:GetFullName(),name=spec.name,type=spec.type,order=hl.Order,
		attachment=attachName,attachmentAt=v3(at-h),handleAt=v3(h),size=v3(handle.Size),
		mesh=content(handle.MeshContent),cage=content(hl.CageMeshContent),reference=content(hl.ReferenceMeshContent),
		surface=handle:FindFirstChildOfClass("SurfaceAppearance")~=nil,triangles=(function() local ok,n=pcall(function() return handle.TriangleCount end) return ok and n or nil end)()}
end

-- A kit piece: its MeshPart's mesh and colour map, for DistrictKit.Pieces.
function NDEnvoi.piece(source)
	local model=find(source)
	if not model then return {ok=false,why="source introuvable : "..tostring(source)} end
	local parts={}
	for _,d in model:GetDescendants() do if d:IsA("MeshPart") then table.insert(parts,d) end end
	if #parts~=1 then return {ok=false,why=#parts.." MeshPart dans le modèle (une pièce = un mesh)"} end
	local p=parts[1]
	local sa=p:FindFirstChildOfClass("SurfaceAppearance")
	local tex=sa and content(sa.ColorMapContent) or ""
	if tex=="" then tex=content(p.TextureContent) end
	return {ok=true,mesh=content(p.MeshContent),texture=tex~="" and tex or nil,size=v3(p.Size)}
end

return NDEnvoi
