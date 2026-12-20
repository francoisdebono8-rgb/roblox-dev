-- La planche d'une tenue superposée : le client (OUTILLEUR, 20/12, DEC-061).
--
-- La demande du DEV : « 6 corps : bloc classique, Rthro, féminin, mince,
-- Korblox, et l'avatar de François ; chacun de face, de profil et en plein
-- coup de pied, de près, en plein soleil ; une image par tenue dans
-- docs/reports/tenues/ ». L'ANIMATEUR la passe avant de livrer un vêtement.
--
-- Le serveur du Play pose les six corps de duel, habillés des vêtements
-- superposés (tools/outfitcheck/outfit_bodies.luau, NDOutfitBodies.board).
-- Ce client les met en pose, éclaire en plein soleil, cache l'interface et
-- cadre la caméra sur un corps à la fois ; Studio capture ; puis
-- tools/tenues/planche_superposee.py monte la planche. Rien n'est enregistré
-- dans la place (un Play).
--
--   _G.NDTenueBoard.sun()              le soleil de midi (le préréglage « Midi plein soleil » de F7), l'interface cachée
--   _G.NDTenueBoard.list()             les corps de la planche (JSON) et ce que chacun porte
--   _G.NDTenueBoard.shot(key,view)     la caméra de près sur un corps : "face", "profil", "coup" (le coup de pied, tenu) ou "dos"
--   _G.NDTenueBoard.done()             la lumière, l'interface et la caméra rendues
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local StarterGui=game:GetService("StarterGui")
local HttpService=game:GetService("HttpService")
local player=Players.LocalPlayer
local ClientFolder=player:WaitForChild("PlayerScripts"):WaitForChild("NinjaDuelClient")
local Authored=require(ClientFolder.AuthoredMotion)
local okLook,WorldLook=pcall(function() return require(ClientFolder.WorldLook) end)

local Board={}
Board.FOV=30        -- un objectif serré : peu de déformation de près
Board.ASPECT=3/4    -- la case de la planche (largeur / hauteur) : planche_superposee.py garde ce centre de la capture
Board.MARGIN=.86    -- la part de la case que le corps remplit, au plus
-- Les vues. `dir` : d'où regarde la caméra, depuis le corps (il fait face à
-- -Z ; sa gauche est en -X). `pose` : une image d'un clip du jeu, ou le repos.
-- (20/12) Le coup de pied : Lion.LionKick (le coup de pied de Lee), à 0,167 s,
-- l'image où la hanche gauche est la plus levée (101°) et le genou presque
-- tendu (33°), juste après le contact (0,15 s), mesuré dans AuthoredClips32.
-- Vu presque de profil, du côté de la jambe qui frappe : de trois quarts face
-- (le premier essai, 20/12), la jambe venait vers l'objectif et ne se lisait pas.
Board.VIEWS={
	face={dir=Vector3.new(0,.12,-1)},
	profil={dir=Vector3.new(-1,.12,0)},
	coup={dir=Vector3.new(-1,.15,-.35),pose={"Lion.LionKick",.1667}},
	-- (21/12, DEC-062) de dos, pour les pièces rigides (la gourde, les cheveux, une cape)
	dos={dir=Vector3.new(0,.12,1)},
}
Board.ORDER={"face","profil","coup"}
-- (le préréglage « Midi plein soleil » de Client/DevVisual, F7)
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
Board.SUN={ClockTime=12.5,GeographicLatitude=30,Brightness=3,ExposureCompensation=0,Ambient=rgb(120,120,126),
	OutdoorAmbient=rgb(150,150,156),ColorShift_Top=rgb(255,255,255),ColorShift_Bottom=rgb(120,120,140)}

local saved=nil
local function bodies()
	local out={}
	local f=workspace:FindFirstChild("NDOutfitBodies")
	if not f then return out end
	for _,m in f:GetChildren() do if m:IsA("Model") and m:GetAttribute("NDBodyKey") then table.insert(out,m) end end
	table.sort(out,function(a,b) return (a:GetAttribute("NDBoardIndex") or 0)<(b:GetAttribute("NDBoardIndex") or 0) end)
	return out
end
local function body(key)
	for _,m in bodies() do if m:GetAttribute("NDBodyKey")==key then return m end end
	return nil
end
local function layered(model)
	local n=0
	for _,a in model:GetChildren() do
		if a:IsA("Accessory") and tostring(a:GetAttribute("NinjaOutfit") or ""):sub(1,8)=="layered:" then n+=1 end
	end
	return n
end

-- ------------------------------------------------------------------ the light and the screen
function Board.sun()
	if not saved then
		saved={light={},guis={},core=nil}
		for k in Board.SUN do saved.light[k]=Lighting[k] end
		for _,g in player:WaitForChild("PlayerGui"):GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled then g.Enabled=false;table.insert(saved.guis,g) end
		end
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
	end
	-- the game's look lets go of the light while the board borrows it (as F7 does)
	if okLook and WorldLook then WorldLook.borrowed=true end
	for k,v in Board.SUN do Lighting[k]=v end
	return "plein soleil : ClockTime "..Board.SUN.ClockTime..", interface cachée"
end

-- ------------------------------------------------------------------ poses
local held,conn=nil,nil
local function motors(model)
	local j={}
	for _,d in model:GetDescendants() do if d:IsA("Motor6D") then j[d.Name]=d end end
	return j
end
local function hold(pose)
	held=pose
	if conn then return end
	conn=(RunService.PreSimulation or RunService.Stepped):Connect(function()
		for _,m in bodies() do
			local j=motors(m)
			for _,mo in j do mo.Transform=CFrame.identity end
			if held then for name,cf in held do local mo=j[name];if mo then mo.Transform=cf end end end
		end
	end)
end
local function settle() for _=1,4 do RunService.PostSimulation:Wait() end end

-- ------------------------------------------------------------------ the camera
-- (20/12, the first try in Studio) The game's camera puts its own view back
-- every frame: the board's is set again after it, last of the frame. Its
-- Focus too: Studio draws and lights in detail around the Focus only (left on
-- the player's body, 10 000 studs away, the board came out as bare sky).
local camAt=nil
local function aim(cf,fov,focus)
	camAt={cf=cf,fov=fov,focus=CFrame.new(focus)}
	local cam=workspace.CurrentCamera
	cam.CameraType=Enum.CameraType.Scriptable
	cam.FieldOfView=fov
	cam.CFrame=cf
	cam.Focus=camAt.focus
	pcall(function() RunService:UnbindFromRenderStep("NDTenueBoardCamera") end)
	RunService:BindToRenderStep("NDTenueBoardCamera",Enum.RenderPriority.Last.Value,function()
		if not camAt then return end
		local c=workspace.CurrentCamera
		c.CameraType=Enum.CameraType.Scriptable
		c.FieldOfView=camAt.fov
		c.CFrame=camAt.cf
		c.Focus=camAt.focus
	end)
end
-- Every corner of the body's visible parts, seen from `dir`: the camera stands
-- back just far enough that all of them fit the board's cell (Board.ASPECT)
-- with Board.MARGIN, aimed at their middle. A hat is left out (Big Bill's
-- cloud put him twice as far, 20/12): the body and its layered garments only.
local function framed(p)
	if not p:IsA("BasePart") or p.Name=="HumanoidRootPart" or p.Transparency>=.95 then return false end
	local acc=p:FindFirstAncestorOfClass("Accessory")
	return acc==nil or p:FindFirstChildOfClass("WrapLayer")~=nil
end
Board.framed=framed
function Board.frame(model,dir,fov,aspect,margin)
	local back=dir.Unit
	local basis=CFrame.lookAt(Vector3.zero,-back)
	local kv=math.tan(math.rad(fov)/2)*margin
	local kh=kv*aspect
	local pts={}
	for _,p in model:GetDescendants() do
		if framed(p) then
			local cf,s=p.CFrame,p.Size/2
			for _,sx in {-1,1} do for _,sy in {-1,1} do for _,sz in {-1,1} do
				table.insert(pts,basis:PointToObjectSpace(cf*Vector3.new(sx*s.X,sy*s.Y,sz*s.Z)))
			end end end
		end
	end
	if #pts==0 then return nil end
	local lo,hi=pts[1],pts[1]
	for _,q in pts do lo=lo:Min(q);hi=hi:Max(q) end
	local c=(lo+hi)/2
	local d=0
	for _,q in pts do
		d=math.max(d,math.max(math.abs(q.X-c.X)/kh,math.abs(q.Y-c.Y)/kv)+(q.Z-c.Z))
	end
	local centre=basis*c
	return CFrame.lookAt(centre+back*d,centre),d,centre
end

function Board.shot(key,view)
	view=view or "face"
	local v=Board.VIEWS[view]
	if not v then return HttpService:JSONEncode({error="vue inconnue : "..tostring(view)}) end
	local model=body(key)
	if not model then return HttpService:JSONEncode({error="pas de corps "..tostring(key).." (NDOutfitBodies.board, puis boardState)"}) end
	if v.pose then
		local p=Authored.sample(v.pose[1],v.pose[2])
		if not p then return HttpService:JSONEncode({error="pas de clip "..v.pose[1]}) end
		hold(p)
	else
		hold(nil)
	end
	settle()
	local cam=workspace.CurrentCamera
	-- a viewport narrower than the cell (the phone simulator): the cell is
	-- then cut in its height, and the body must fit that height
	local vp=cam.ViewportSize
	local fit=math.min(1,(vp.X/math.max(vp.Y,1))/Board.ASPECT)
	local cf,d,centre=Board.frame(model,v.dir,Board.FOV,Board.ASPECT,Board.MARGIN*fit)
	if not cf then return HttpService:JSONEncode({error="corps sans pièce visible"}) end
	aim(cf,Board.FOV,centre)
	settle()
	return HttpService:JSONEncode({key=key,view=view,label=model:GetAttribute("NDBodyLabel"),layered=layered(model),
		pose=v.pose and (v.pose[1].."@"..v.pose[2]) or "repos",distance=math.floor(d*100)/100,
		viewport={math.floor(vp.X),math.floor(vp.Y)},aspect=Board.ASPECT,fov=Board.FOV,
		sun=Lighting.ClockTime})
end

function Board.list()
	local out={}
	for _,m in bodies() do
		table.insert(out,{key=m:GetAttribute("NDBodyKey"),label=m:GetAttribute("NDBodyLabel"),layered=layered(m)})
	end
	return HttpService:JSONEncode({bodies=out,views=Board.ORDER})
end

function Board.done()
	held=nil
	if conn then conn:Disconnect();conn=nil end
	for _,m in bodies() do for _,mo in motors(m) do mo.Transform=CFrame.identity end end
	if saved then
		for k,v in saved.light do Lighting[k]=v end
		for _,g in saved.guis do if g.Parent then g.Enabled=true end end
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All,true) end)
		saved=nil
	end
	if okLook and WorldLook then WorldLook.borrowed=false;pcall(WorldLook.apply) end
	camAt=nil
	pcall(function() RunService:UnbindFromRenderStep("NDTenueBoardCamera") end)
	local cam=workspace.CurrentCamera
	cam.CameraType=Enum.CameraType.Custom;cam.FieldOfView=70
	return "rendu"
end

return Board
