-- La planche des modèles importés : le serveur (OUTILLEUR, 21/12, DEC-064).
--
-- La demande du DEV (INBOX-DEV-VILLAGE-20261221) : « une planche des trois
-- candidats gratuits à côté d'un géant, à l'échelle, de près et depuis le
-- chemin ». Les candidats sont chargés comme le jeu chargera une pièce
-- importée du kit (Server/District.import : InsertService:LoadAsset, puis
-- seulement les formes et les textures), posés au sol en file à côté d'un
-- géant de la route haute (Server/Hub.GIANTS), chacun avec un corps de duel
-- de 6,5 studs pour l'échelle. Les arbres générés qui les cachent sont
-- effacés pour la planche. Rien n'est enregistré (un Play).
--
--   _G.NDImportBoard.setup(options)   pose la file (dans un fil : lire .state())
--                                     options : giant = le géant à côté duquel est la file (6),
--                                     dress = le géant que le grand modèle habille (7), candidates = liste
--   _G.NDImportBoard.state()          JSON : chaque candidat (chargé ou pourquoi, taille,
--                                     pièces, ce que l'import a jeté) et les vues proposées
--   _G.NDImportBoard.clear()          retire la file, rend les arbres
-- Vu le 21/12 : le jeu ne peut pas charger un modèle gratuit d'un autre
-- créateur (« Requester does not have permission for Asset », en Play comme en
-- Édition). Pour la planche, on l'insère d'abord en Édition, comme la Boîte à
-- outils (game:GetObjects), dans ServerStorage.NDImportBoardSource.A<id>, sans
-- enregistrer ; le Play suivant le prend là et le nettoie comme le kit.
-- Les vues se prennent avec le client de la planche de quartier :
--   _G.NDDistrictBoard.look(eye, at, fov), puis Roblox_Studio screen_capture (Client)
local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local Server=game:GetService("ServerScriptService"):WaitForChild("NinjaDuelServer")
local District=require(Server.District)

local Board={}
-- Les candidats du DEV (fiches lues le 21/12, 0 script chacun ; à voir ici).
Board.CANDIDATES={
	{name="BigJungleTree",asset="rbxassetid://13801856348",label="« Big jungle tree »",
		source="Creator Store, electrokingen, gratuit",role="habiller les géants",fit=true},
	{name="LowPolyTree",asset="rbxassetid://7999757737",label="« Low Poly Tree »",
		source="Creator Store, PaoloGallardini, gratuit",role="les arbres courants"},
	{name="GenericRoots",asset="rbxassetid://18180239804",label="« GenericRoots »",
		source="Creator Store, StoneSymmetry, gratuit",role="les racines"},
}
Board.BODY=6.5   -- un corps de duel (planche de quartier : Board.EYE 5.8)
-- Where the Edit-side copies wait (Studio, never saved): ServerStorage.NDImportBoardSource.A<id>
Board.SOURCE="NDImportBoardSource"
function Board.source(id)
	local f=game:GetService("ServerStorage"):FindFirstChild(Board.SOURCE)
	return f and f:FindFirstChild("A"..id)
end
Board.GAP=6      -- entre deux candidats
Board.EYE=5.8
Board.FOV=50
Board.LEDGE=44.9 -- le palier au-dessus du pied du tronc, si le tronc manque (Server/Hub.GIANT : 22 + 1, × 1,95)

local out={state="rien"}
local folder=nil
local hidden={}

local function params(skip)
	local p=RaycastParams.new()
	p.FilterDescendantsInstances=skip
	p.FilterType=Enum.RaycastFilterType.Exclude
	return p
end
local function skipList()
	local skip={}
	if folder then table.insert(skip,folder) end
	for _,pl in Players:GetPlayers() do if pl.Character then table.insert(skip,pl.Character) end end
	return skip
end
-- The forest floor under (x, z): a short ray from just above the village's
-- ground (a long one stops on leaves and branches).
local function ground(x,z,y0)
	local hit=workspace:Raycast(Vector3.new(x,y0+4,z),Vector3.new(0,-40,0),params(skipList()))
	return hit and hit.Position.Y or y0
end
local function r1(x) return math.floor(x*10+.5)/10 end
local function list3(v) return {r1(v.X),r1(v.Y),r1(v.Z)} end
local function v3(t) return Vector3.new(t[1],t[2],t[3]) end

local function giantModel(i)
	local giants=workspace:FindFirstChild("Giants",true)
	return giants and giants:FindFirstChild("Giant"..i)
end
-- The giant's foot (centre on the ground), its trunk's radius, its whole height.
local function giantInfo(model)
	local trunk=model:FindFirstChild("GiantTrunk")
	local cf,size=model:GetBoundingBox()
	local bottom=cf.Position.Y-size.Y/2
	local y0=if trunk then trunk.Position.Y-trunk.Size.Y/2 else bottom
	local foot=if trunk then Vector3.new(trunk.Position.X,y0,trunk.Position.Z) else Vector3.new(cf.Position.X,y0,cf.Position.Z)
	local radius=if trunk then trunk.Size.X/2 else 5
	local top=cf.Position.Y+size.Y/2
	return foot,radius,top-y0
end

-- What District.import would throw away (it does not say): counted on a raw load.
local function thrownBy(id)
	local ok,raw=pcall(District.deps.load,id)
	if not ok or not raw then return nil,{} end
	local thrown,classes,tris=0,{},0
	for _,d in raw:GetDescendants() do
		if not District.IMPORT[d.ClassName] then
			thrown+=1
			classes[d.ClassName]=(classes[d.ClassName] or 0)+1
		end
	end
	raw:Destroy()
	return thrown,classes
end

local function body(at,face)
	local ok,rig=pcall(function()
		-- a plain grey body (the default one is black, it disappears in the shade)
		local d=Instance.new("HumanoidDescription")
		local grey=Color3.fromRGB(190,188,182)
		d.HeadColor,d.TorsoColor,d.LeftArmColor,d.RightArmColor,d.LeftLegColor,d.RightLegColor=grey,grey,grey,grey,grey,grey
		return Players:CreateHumanoidModelFromDescription(d,Enum.HumanoidRigType.R15)
	end)
	if not ok or not rig then return nil end
	rig.Name="Body6_5"
	local _,size=rig:GetBoundingBox()
	pcall(function() rig:ScaleTo(Board.BODY/size.Y) end)
	for _,p in rig:GetDescendants() do
		if p:IsA("BasePart") then p.Anchored=true;p.CanCollide=false;p.CanQuery=false end
	end
	local _,s2=rig:GetBoundingBox()
	rig:PivotTo(CFrame.lookAt(at+Vector3.yAxis*s2.Y/2,at+Vector3.yAxis*s2.Y/2+face))
	rig.Parent=folder
	return rig
end

-- Generated forest trees, logs and rocks in the way: hidden for the board,
-- given back by clear(). `inside(p)` says which.
local CLUTTER={Tree=true,Log=true,Rock=true}
local function hideClutter(inside)
	local forest=workspace:FindFirstChild("Forest",true)
	if not forest then return end
	local function clutter(d)
		local a=d
		while a and a~=forest do
			if CLUTTER[a.Name] then return true end
			a=a.Parent
		end
		return false
	end
	for _,d in forest:GetDescendants() do
		if d:IsA("BasePart") and not hidden[d] and clutter(d) and inside(d.Position) then
			hidden[d]={d.Transparency,d.CanCollide,d.CanQuery}
			d.Transparency=1;d.CanCollide=false;d.CanQuery=false
		end
	end
end
local function hideTreesAround(c,radius)
	hideClutter(function(p) return (Vector3.new(p.X,0,p.Z)-Vector3.new(c.X,0,c.Z)).Magnitude<radius end)
end

local function run(options)
	options=options or {}
	local gi=options.giant or 6
	local g=giantModel(gi)
	if not g then out={state="erreur",why="pas de géant "..gi.." (Server/Hub.giants)"};return end
	local foot,trunkR,gH=giantInfo(g)
	out={state="chargement",giant={index=gi,foot=list3(foot),radius=r1(trunkR),height=r1(gH)},candidates={},views={}}
	if folder then folder:Destroy() end
	folder=Instance.new("Folder");folder.Name="NDImportBoard";folder.Parent=workspace
	-- the row: along the path (z), on the giant's side of it, from the giant towards the gate
	local towardPath=Vector3.new(-foot.X,0,0)
	towardPath=if towardPath.Magnitude>1 then towardPath.Unit else Vector3.xAxis
	local along=Vector3.new(0,0,-1)
	local cursor=foot+along*(trunkR+Board.GAP)
	local list=options.candidates or Board.CANDIDATES
	local placed={}
	for _,c in list do
		local id=tonumber(string.match(c.asset,"(%d+)$"))
		local rec={name=c.name,label=c.label,asset=c.asset,source=c.source,role=c.role}
		table.insert(out.candidates,rec)
		-- the game's own way first (Server/District.import, at run time)
		local model,why=District.import(c.name,{asset=c.asset,source=c.source,solid="none"})
		rec.kit=if model then "chargé" else tostring(why)
		local raw=nil
		if model then
			local thrown,classes=thrownBy(id)
			rec.thrown=thrown;rec.thrownClasses=classes
			rec.via="Server/District.import"
		else
			-- (21/12, seen here) a free Creator Store model is refused at run time
			-- ("Requester does not have permission for Asset"), LoadAsset in Edit too;
			-- Studio's own GetObjects takes it (as the Toolbox does). Put there in Edit
			-- (Board.SOURCE), it is cleaned as the kit would clean it.
			raw=Board.source(id)
			if raw then
				model=raw:Clone()
				local thrown,classes=0,{}
				for _,d in model:GetDescendants() do
					if not District.IMPORT[d.ClassName] then thrown+=1;classes[d.ClassName]=(classes[d.ClassName] or 0)+1 end
				end
				District.cleaned(model)
				for _,d in model:GetDescendants() do
					if d:IsA("BasePart") then d.Anchored=true;d.CanCollide=false;d.CanQuery=false;d.CanTouch=false end
				end
				if model:IsA("BasePart") then model.Anchored=true;model.CanCollide=false;model.CanQuery=false end
				rec.thrown=thrown;rec.thrownClasses=classes
				rec.via="inséré en Édition (GetObjects), nettoyé comme le kit"
			end
		end
		if not model then
			rec.ok=false;rec.why=tostring(why)
		else
			rec.ok=true
			-- a single MeshPart (GenericRoots) goes into a model of its own
			if model:IsA("BasePart") then
				local m=Instance.new("Model");m.Name=c.name;model.Parent=m;model=m
			end
			local parts,meshes,textures=0,0,0
			for _,d in model:GetDescendants() do
				if d:IsA("BasePart") then parts+=1 end
				if d:IsA("MeshPart") then meshes+=1 end
				if d:IsA("SurfaceAppearance") or d:IsA("Texture") or d:IsA("Decal") then textures+=1 end
				if d:IsA("MeshPart") and d.TextureID~="" then textures+=1 end
			end
			rec.parts,rec.meshes,rec.textures=parts,meshes,textures
			local _,size=model:GetBoundingBox()
			rec.size=list3(size)
			local function put(m,sz)
				local half=math.max(sz.X,sz.Z)/2
				local at=cursor+along*half
				local y=ground(at.X,at.Z,foot.Y)
				local cf=m:GetBoundingBox()
				m:PivotTo(m:GetPivot()+Vector3.new(at.X,y+sz.Y/2,at.Z)-cf.Position)
				m.Parent=folder
				hideTreesAround(at,half+4)
				-- a body beside it (in the gap before it, a little towards the path),
				-- facing the path: never in front of the model in its close-up
				body(Vector3.new(at.X,y,at.Z)+towardPath*(half*.55)-along*(half+2),towardPath)
				cursor=at+along*(half+Board.GAP)
				return Vector3.new(at.X,y,at.Z),half
			end
			local at,half=put(model,size)
			rec.at=list3(at)
			table.insert(placed,{rec=rec,at=at,half=half,size=size})
			-- the one meant to dress the giants: a copy at a giant's height, put on
			-- the giant across the path (its own leaves hidden), trunk on trunk
			local dressed=giantModel(options.dress or 7)
			if c.fit and size.Y>0 and dressed then
				local dFoot,_,dH=giantInfo(dressed)
				local copy=model:Clone()
				local k=dH/size.Y
				pcall(function() copy:ScaleTo(k) end)
				copy.Name=c.name.."_x"..r1(k)
				local _,s2=copy:GetBoundingBox()
				local cf2=copy:GetBoundingBox()
				copy:PivotTo(copy:GetPivot()+Vector3.new(dFoot.X,dFoot.Y+s2.Y/2,dFoot.Z)-cf2.Position)
				copy.Parent=folder
				for _,d in dressed:GetDescendants() do
					if d:IsA("BasePart") and d.Name=="GiantLeaves" and not hidden[d] then
						hidden[d]={d.Transparency,d.CanCollide,d.CanQuery}
						d.Transparency=1;d.CanCollide=false;d.CanQuery=false
					end
				end
				local rec2={name=copy.Name,label=c.label.." sur le géant "..(options.dress or 7).." (×"..r1(k)..", ses feuilles cachées)",
					asset=c.asset,source=c.source,role=c.role,ok=true,kit=rec.kit,via=rec.via,
					parts=parts,meshes=meshes,textures=textures,size=list3(s2),scaled=r1(k),at=list3(dFoot)}
				table.insert(out.candidates,rec2)
				out.dressed={index=options.dress or 7,foot=list3(dFoot),height=r1(dH),scaled=r1(k)}
			end
		end
		task.wait()
	end
	-- the views: each one close up, then the row from the path, then from the
	-- giant's ledge across the path
	local function view(id,label,eye,at,fov)
		table.insert(out.views,{id=id,label=label,eye=list3(eye),at=list3(at),fov=fov or Board.FOV})
	end
	local fovR=math.rad(Board.FOV)/2
	for _,p in placed do
		local h,half=p.size.Y,p.half
		local dist=math.max(h*.62,half)/math.tan(fovR)*1.08
		local eyeH=math.clamp(h*.35,Board.EYE,30)
		local eye=p.at+towardPath*(half+dist*.9)+along*(-dist*.25)+Vector3.yAxis*eyeH
		view("pres_"..p.rec.name,"de près : "..p.rec.label,eye,p.at+Vector3.yAxis*h*.45)
	end
	local first,last=placed[1],placed[#placed]
	local pathY=function(z) return ground(0,z,foot.Y) end
	if first then
		-- between the path and the row: nothing in front of the models
		local x0,x1=math.min(3*-towardPath.X,foot.X),math.max(3*-towardPath.X,foot.X)
		local zHigh,zLow=foot.Z-trunkR,last.at.Z-last.half-4
		hideClutter(function(p) return p.X>=x0 and p.X<=x1 and p.Z<=zHigh and p.Z>=zLow end)
		-- from the path, the row beside the giant, as a player turning to it sees it
		local mid=(foot+last.at)/2
		view("chemin_file","depuis le chemin, la file à côté du géant",Vector3.new(-towardPath.X*2,pathY(mid.Z)+Board.EYE,mid.Z+10),Vector3.new(mid.X,foot.Y+16,mid.Z-6),70)
		-- down the path, both giants and the row in depth
		local z0=last.at.Z-28
		view("chemin_enfilade","depuis le chemin, en enfilade vers la forêt",Vector3.new(-2,pathY(z0)+Board.EYE,z0),Vector3.new(4,foot.Y+30,foot.Z+10),65)
	end
	if out.dressed then
		local dF=v3(out.dressed.foot)
		local dH=out.dressed.height
		-- from the path, a little towards the gate, looking up at the dressed giant
		-- (21/12, seen in Studio: from 37 studs, straight across, the sun and a
		-- branch filled the frame)
		local side=if dF.X<0 then 1 else -1
		view("chemin_geant_habille","depuis le chemin, le géant habillé",Vector3.new(side*4,pathY(dF.Z-37.5)+Board.EYE,dF.Z-37.5),Vector3.new(dF.X,dF.Y+dH*.33,dF.Z),70)
		-- from the plain giant's ledge (the high road), the dressed one across the path
		local trunk=g:FindFirstChild("GiantTrunk")
		local ledgeY=if trunk then trunk.Position.Y+trunk.Size.Y/2 else foot.Y+Board.LEDGE
		local toD=Vector3.new(dF.X-foot.X,0,dF.Z-foot.Z).Unit
		local onLedge=Vector3.new(foot.X,ledgeY+Board.EYE,foot.Z)+toD*(trunkR-1)
		view("palier_geant_habille","depuis le palier du géant "..gi..", le géant habillé en face",onLedge,Vector3.new(dF.X,dF.Y+dH*.5,dF.Z),60)
	end
	out.state="prêt"
end

function Board.setup(options)
	out={state="chargement"}
	task.spawn(function()
		local ok,err=pcall(run,options)
		if not ok then out={state="erreur",why=tostring(err)} end
	end)
	return "en cours"
end
function Board.state() return HttpService:JSONEncode(out) end
function Board.clear()
	if folder then folder:Destroy();folder=nil end
	for d,t in hidden do
		if d.Parent then d.Transparency,d.CanCollide,d.CanQuery=t[1],t[2],t[3] end
	end
	hidden={}
	out={state="rien"}
	return "retiré"
end

return Board
