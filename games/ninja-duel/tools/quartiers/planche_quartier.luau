-- La planche d'un quartier : le client (OUTILLEUR, 20/12, DEC-061, KONOHA-002).
--
-- La demande du DEV : « un quartier : des angles fixes au sol et depuis les
-- toits, les mêmes avant et après », pour BackAlley et la rue d'Ichiraku.
-- Le kit de l'ANIMATEUR remplacera les maisons générées de ces quartiers
-- (Shared/DistrictKit, Server/District) ; François dit oui sur la planche
-- avant qu'un quartier soit allumé (`enabled`).
--
-- Les angles sont proposés une fois d'après la carte (Shared/HubMap : le
-- centre, l'axe et le rayon de la rue, le village déjà agrandi, DEC-060),
-- regardés dans Studio, puis figés ici (Board.FROZEN, en coordonnées du
-- monde) : avant et après, la caméra est exactement la même. La lumière est
-- celle du jeu (Shared/Look), pas celle d'un réglage : la même aux deux dates.
-- tools/quartiers/planche_quartier.py monte la planche avant / après.
-- Rien n'est enregistré dans la place (un Play).
--
--   _G.NDDistrictBoard.list()             les quartiers et leurs angles (figés ou proposés), JSON
--   _G.NDDistrictBoard.shot(district,id)  la caméra sur un angle ; l'interface et son propre corps cachés
--   _G.NDDistrictBoard.freeze(district)   les angles du moment, en chiffres à recopier dans Board.FROZEN
--   _G.NDDistrictBoard.done()             l'interface et la caméra rendues
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local StarterGui=game:GetService("StarterGui")
local Lighting=game:GetService("Lighting")
local HttpService=game:GetService("HttpService")
local RS=game:GetService("ReplicatedStorage")
local HubMap=require(RS.NinjaDuel.HubMap)
local player=Players.LocalPlayer

local Board={}
Board.FOV=50
Board.EYE=5.8      -- l'œil d'un joueur au-dessus du sol (un corps de 6,5 studs)
Board.ROOF=8       -- au-dessus du toit le plus haut sous la caméra
Board.STOREY=15.6  -- un étage (DEC-060) : une caméra de toit monte au moins à deux étages et demi
Board.DISTRICTS={
	{id="BackAlley",label="LES RUELLES (BackAlley)",street="BackAlley"},
	{id="Ichiraku",label="LA RUE D'ICHIRAKU",place="Ichiraku",street="Street"},
}
-- Les angles figés : [quartier] = {{id, label, kind = "sol" | "toit",
-- eye = {x, y, z}, at = {x, y, z}, fov}, …} en coordonnées du monde.
-- Un quartier absent d'ici prend les angles proposés (Board.propose) : la
-- planche dit alors « proposé » à côté de chaque angle.
-- (20/12, OUTILLEUR) Regardés dans Studio (LAB, build 658a353, la lumière du
-- jeu), puis figés : les angles « avant » des planches du 20/12
-- (docs/reports/quartiers/). Le toit en trois quarts des ruelles et le toit
-- d'en face d'Ichiraku ont été déplacés à la main (dans une poutre, derrière un
-- arbre). Ne plus les changer : l'après doit être pris d'ici.
Board.FROZEN={}
Board.FROZEN["BackAlley"]={
	{id="sol_enfilade_a",label="au sol, l'enfilade de la ruelle",kind="sol",eye={415.4,5.8,-2405.9},at={475.8,4.8,-2405.9},fov=50},
	{id="sol_enfilade_b",label="au sol, l'enfilade dans l'autre sens",kind="sol",eye={489.5,5.8,-2405.9},at={429,4.8,-2405.9},fov=50},
	{id="sol_facades",label="au sol, les façades et les toits vus d'en bas",kind="sol",eye={440.7,5.8,-2405.9},at={462.2,18.7,-2394.2},fov=50},
	{id="toit_enfilade",label="depuis les toits, le long de la ruelle",kind="toit",eye={407.6,39,-2405.9},at={464.1,0,-2405.9},fov=50},
	{id="toit_plongee",label="depuis les toits, le quartier de trois quarts",kind="toit",eye={390,80,-2437},at={464.1,0,-2405.9},fov=50},
}
Board.FROZEN["Ichiraku"]={
	{id="sol_face",label="au sol, Ichiraku de face depuis l'autre trottoir",kind="sol",eye={21.1,5.8,-2181.6},at={-50.7,6.8,-2181.6},fov=50},
	{id="sol_enfilade_nord",label="au sol, l'enfilade de la rue vers le sud",kind="sol",eye={0,5.8,-2118.4},at={0,4.8,-2234.2},fov=50},
	{id="sol_enfilade_sud",label="au sol, l'enfilade de la rue vers le nord",kind="sol",eye={0,5.8,-2244.8},at={0,4.8,-2129},fov=50},
	{id="toit_face",label="depuis les toits d'en face, Ichiraku et sa rue",kind="toit",eye={49.1,42,-2166},at={-50.7,2,-2181.6},fov=50},
	{id="toit_haut",label="depuis les toits, la rue en plongée",kind="toit",eye={0,51,-2104.4},at={0,0,-2195.6},fov=50},
}

-- ------------------------------------------------------------------ the map
local function place(id)
	for _,p in HubMap.Places do if p.id==id then return p end end
	return nil
end
local function street(key)
	for _,s in HubMap.Streets do if s.key==key then return s end end
	return nil
end
local function district(id)
	for _,d in Board.DISTRICTS do if d.id==id then return d end end
	return nil
end
local function params()
	local p=RaycastParams.new()
	local skip={}
	for _,pl in Players:GetPlayers() do if pl.Character then table.insert(skip,pl.Character) end end
	local f=workspace:FindFirstChild("NDOutfitBodies")
	if f then table.insert(skip,f) end
	p.FilterDescendantsInstances=skip
	p.FilterType=Enum.RaycastFilterType.Exclude
	return p
end
-- The highest thing under (x, z) (a roof, or the ground), from high above.
local function top(x,z)
	local hit=workspace:Raycast(Vector3.new(x,HubMap.Origin.Y+600,z),Vector3.new(0,-1200,0),params())
	return hit and hit.Position.Y or HubMap.Origin.Y
end
-- The ground under (x, z): the floor of the street, from just above the
-- village's ground (a ray from higher up stopped on an awning or Ichiraku's
-- roof and aimed the camera at the sky, 20/12).
local function ground(x,z)
	local hit=workspace:Raycast(Vector3.new(x,HubMap.Origin.Y+3,z),Vector3.new(0,-30,0),params())
	return hit and hit.Position.Y or HubMap.Origin.Y
end
local function v3(t) return Vector3.new(t[1],t[2],t[3]) end
local function r1(x) return math.floor(x*10+.5)/10 end
local function list3(v) return {r1(v.X),r1(v.Y),r1(v.Z)} end

-- Proposed angles of a district, from HubMap. Each: id, label, kind, eye, at.
function Board.propose(id)
	local d=district(id)
	if not d then return nil end
	local out={}
	local function add(aid,label,kind,eye,at)
		table.insert(out,{id=aid,label=label,kind=kind,eye=list3(eye),at=list3(at),fov=Board.FOV})
	end
	local function onGround(p,h) return Vector3.new(p.X,ground(p.X,p.Z)+h,p.Z) end
	local function overRoofs(p,extra)
		local g=ground(p.X,p.Z)
		return Vector3.new(p.X,math.max(top(p.X,p.Z)+Board.ROOF,g+Board.STOREY*2.5)+(extra or 0),p.Z)
	end
	if d.street and not d.place then
		local s=street(d.street)
		if not s then return out end
		local C=HubMap.world(s.at)
		local A=(s.axis or Vector3.xAxis).Unit
		local P=Vector3.new(-A.Z,0,A.X)
		local R=s.radius
		add("sol_enfilade_a","au sol, l'enfilade de la ruelle","sol",onGround(C-A*R*.95,Board.EYE),onGround(C+A*R*.6,Board.EYE-1))
		add("sol_enfilade_b","au sol, l'enfilade dans l'autre sens","sol",onGround(C+A*R*.95,Board.EYE),onGround(C-A*R*.6,Board.EYE-1))
		-- (20/12, first look in Studio) the façades from the middle of the lane,
		-- the eye at a player's height, looking up along one side at the eaves
		add("sol_facades","au sol, les façades et les toits vus d'en bas","sol",onGround(C-A*R*.3,Board.EYE),onGround(C+A*R*.25+P*R*.3,Board.STOREY*1.2))
		add("toit_enfilade","depuis les toits, le long de la ruelle","toit",overRoofs(C-A*R*1.15),onGround(C+A*R*.3,0))
		-- (20/12) from higher and farther, three-quarters: the quarter's roofs and its lane together
		add("toit_plongee","depuis les toits, le quartier de trois quarts","toit",overRoofs(C-P*R*1.5-A*R*.6,24),onGround(C+A*R*.2,0))
	else
		local p=place(d.place)
		local s=street(d.street) or place(d.street)
		if not p then return out end
		local I=HubMap.world(p.at)
		local S=if s then HubMap.world(s.at) else I
		-- the main street runs along z (the gate to the plaza); Ichiraku stands on its side
		local side=if I.X<S.X then -1 else 1
		local P=Vector3.new(side,0,0)
		local A=Vector3.zAxis
		local R=p.radius
		local mid=Vector3.new(S.X,0,I.Z)
		add("sol_face","au sol, Ichiraku de face depuis l'autre trottoir","sol",onGround(mid-P*R*.6,Board.EYE),onGround(I,Board.EYE+1))
		add("sol_enfilade_nord","au sol, l'enfilade de la rue vers le sud","sol",onGround(mid+A*R*1.8,Board.EYE),onGround(mid-A*R*1.5,Board.EYE-1))
		add("sol_enfilade_sud","au sol, l'enfilade de la rue vers le nord","sol",onGround(mid-A*R*1.8,Board.EYE),onGround(mid+A*R*1.5,Board.EYE-1))
		add("toit_face","depuis les toits d'en face, Ichiraku et sa rue","toit",overRoofs(mid-P*R*1.4),onGround(I,2))
		add("toit_haut","depuis les toits, la rue en plongée","toit",overRoofs(mid+A*R*2.2,12),onGround(mid-A*R*.4,0))
	end
	return out
end

function Board.angles(id)
	local frozen=Board.FROZEN[id]
	if frozen and #frozen>0 then return frozen,"figé" end
	return Board.propose(id) or {},"proposé"
end

-- ------------------------------------------------------------------ the screen
local saved=nil
local hideConn=nil
local function hideSelf()
	local c=player.Character
	if not c then return end
	for _,p in c:GetDescendants() do
		if p:IsA("BasePart") or p:IsA("Decal") then pcall(function() (p::any).LocalTransparencyModifier=1 end) end
	end
end
local function cover()
	if saved then return end
	saved={guis={}}
	for _,g in player:WaitForChild("PlayerGui"):GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then g.Enabled=false;table.insert(saved.guis,g) end
	end
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
	-- his own body is not in the district: hidden every frame (the camera scripts give it back)
	hideConn=RunService.RenderStepped:Connect(hideSelf)
end

-- The game's camera puts its own view back every frame: the board's is set
-- again after it, last of the frame, its Focus too (Studio draws and lights in
-- detail around the Focus).
local camAt=nil
local function aim(cf,fov,focus)
	camAt={cf=cf,fov=fov,focus=CFrame.new(focus)}
	local cam=workspace.CurrentCamera
	cam.CameraType=Enum.CameraType.Scriptable
	cam.FieldOfView=fov
	cam.CFrame=cf
	cam.Focus=camAt.focus
	pcall(function() RunService:UnbindFromRenderStep("NDDistrictBoardCamera") end)
	RunService:BindToRenderStep("NDDistrictBoardCamera",Enum.RenderPriority.Last.Value,function()
		if not camAt then return end
		local c=workspace.CurrentCamera
		c.CameraType=Enum.CameraType.Scriptable
		c.FieldOfView=camAt.fov
		c.CFrame=camAt.cf
		c.Focus=camAt.focus
	end)
end

function Board.shot(id,aid)
	local angles,state=Board.angles(id)
	local a=nil
	for _,x in angles do if x.id==aid then a=x end end
	if not a then return HttpService:JSONEncode({error="pas d'angle "..tostring(aid).." dans "..tostring(id)}) end
	cover()
	local cam=workspace.CurrentCamera
	aim(CFrame.lookAt(v3(a.eye),v3(a.at)),a.fov or Board.FOV,v3(a.at))
	-- the district streams and draws around the camera
	pcall(function() player:RequestStreamAroundAsync(v3(a.eye)) end)
	for _=1,8 do RunService.RenderStepped:Wait() end
	local vp=cam.ViewportSize
	return HttpService:JSONEncode({district=id,id=a.id,label=a.label,kind=a.kind,state=state,eye=a.eye,at=a.at,fov=cam.FieldOfView,
		clock=Lighting.ClockTime,viewport={math.floor(vp.X),math.floor(vp.Y)}})
end

function Board.list()
	local out={}
	for _,d in Board.DISTRICTS do
		local angles,state=Board.angles(d.id)
		table.insert(out,{id=d.id,label=d.label,state=state,angles=angles})
	end
	return HttpService:JSONEncode(out)
end

-- The angles of the moment, as Luau to paste into Board.FROZEN once they were looked at.
function Board.freeze(id)
	local angles=Board.angles(id)
	local lines={string.format("Board.FROZEN[%q]={",id)}
	for _,a in angles do
		table.insert(lines,string.format("\t{id=%q,label=%q,kind=%q,eye={%s,%s,%s},at={%s,%s,%s},fov=%s},",a.id,a.label,a.kind,
			a.eye[1],a.eye[2],a.eye[3],a.at[1],a.at[2],a.at[3],a.fov or Board.FOV))
	end
	table.insert(lines,"}")
	return table.concat(lines,"\n")
end

function Board.done()
	if hideConn then hideConn:Disconnect();hideConn=nil end
	local c=player.Character
	if c then for _,p in c:GetDescendants() do if p:IsA("BasePart") or p:IsA("Decal") then pcall(function() (p::any).LocalTransparencyModifier=0 end) end end end
	if saved then
		for _,g in saved.guis do if g.Parent then g.Enabled=true end end
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All,true) end)
		saved=nil
	end
	camAt=nil
	pcall(function() RunService:UnbindFromRenderStep("NDDistrictBoardCamera") end)
	local cam=workspace.CurrentCamera
	cam.CameraType=Enum.CameraType.Custom;cam.FieldOfView=70
	return "rendu"
end

return Board
