--!nonstrict
-- (01/01/2027, François, playing: « […] ça rend le jeu sale, vérifie tout ce genre de défaut ») The engine brings a body onto this
-- screen in pieces, over one to five frames: nine limbs, then fourteen, then all of him, bare, then dressed. Read on every frame in
-- Studio: a walker who comes back to the village, 68 ms; the two of a duel, one to three frames. A body that has just come is not
-- seen until it is whole and dressed (Client/Dressed), and nobody takes its picture before.
-- (The rogues and the Ōtsutsuki, whom this screen dresses, come unseen from the server as well: Server/World.unseen.)
--   Arrive.start()            every walker, every fighter of a duel, those here and those to come
--   Arrive.holds(model)       it is here and not seen yet
--   Arrive.whole(model,now)   (nothing of it is missing any more)
-- Presentation only. Written at the very end of the frame: whatever else sets what is seen of a body (the lens's fades, a page that
-- hides him) is kept, and given back as it was.
local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local Dressed=require(script.Parent.Dressed)

local A={}
A.LIMBS={"Head","UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand",
	"LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"}
A.STILL=2        -- frames in a row without anything new on him: all of him is here
A.PATIENCE={walk=3,duel=1.2,street=1.2} -- s, and he is seen as he is
-- Not 1: another part of the client hides a body with 1, and that must be told from this.
A.HID=.999
A.coming={}      -- [model]={at, n, still, kind, was={[part]=what it was}, off={[gui]=true}}

-- (pure) The server says what he wears (NinjaWears: Server/Hub.enter for a walker, Server/AvatarBody.body for a fighter): true, clothes
-- are on the way; false, none. A walker of whom nothing is said yet is not finished.
function A.whole(model,walker:boolean?,now:number?):boolean
	for _,name in A.LIMBS do if not model:FindFirstChild(name) then return false end end
	local wears=model:GetAttribute("NinjaWears")
	if wears==nil and walker then return false end
	if wears==true and not model:FindFirstChild("NinjaOutfit") then return false end
	return Dressed.worn(model,now)
end
function A.holds(model):boolean return model~=nil and A.coming[model]~=nil end

local function near(a,b) return math.abs(a-b)<1e-4 end
function A.hide(model,e)
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			local v=d.LocalTransparencyModifier
			if not near(v,A.HID) then e.was[d]=v;d.LocalTransparencyModifier=A.HID end
		elseif d:IsA("SurfaceGui") or d:IsA("Highlight") then
			-- (a drawn face; the ink line round a fighter, which the engine draws round unseen parts too)
			if d.Enabled then e.off[d]=true;d.Enabled=false end
		end
	end
end
function A.show(e)
	for d,v in e.was do if d.Parent and near(d.LocalTransparencyModifier,A.HID) then d.LocalTransparencyModifier=v end end
	for d in e.off do if d.Parent then d.Enabled=true end end
end
function A.step(now:number)
	for model,e in A.coming do
		if model.Parent==nil then A.coming[model]=nil;continue end
		local n=#model:GetDescendants()
		if n==e.n then e.still+=1 else e.n=n;e.still=0 end
		if (e.still>=A.STILL and A.whole(model,e.kind=="walk",now)) or now-e.at>=A.PATIENCE[e.kind] then
			A.coming[model]=nil
			A.show(e)
		else A.hide(model,e) end
	end
end
-- (pure) What a model that comes is to this: "walk", a player's own body; "duel", a fighter; "street", a rival or a challenger who takes his
-- place in the street (02/01/2027, seen in Studio: in front of him, 75 studs away, in four pieces over six frames); nil, nothing.
function A.kind(model,world,duels):string?
	local up=model.Parent
	if up==nil then return nil end
	if up==world then return if Players:FindFirstChild(model.Name) then "walk" else nil end
	-- (Server/Matches, and Server/Online for two players)
	local name=model.Name
	if up.Name=="Masters" and (name=="Challenger" or string.find(name,"^Rival_")~=nil) then return "street" end
	return if duels and up.Parent==duels and (name=="PlayerFighter" or name=="AIFighter" or string.find(name,"^Duelist%d")~=nil) then "duel" else nil
end
function A.seen(d)
	if not d:IsA("Model") or A.coming[d] then return end
	local kind=A.kind(d,workspace,workspace:FindFirstChild("NinjaDuels"))
	if not kind then return end
	A.coming[d]={at=os.clock(),n=-1,still=0,kind=kind,was={},off={}}
end
function A.start()
	if A.started then return end
	A.started=true
	Dressed.coming=A.holds
	workspace.DescendantAdded:Connect(A.seen)
	for _,d in workspace:GetChildren() do A.seen(d) end
	RunService:BindToRenderStep("NinjaArrive",Enum.RenderPriority.Last.Value+1,function() if next(A.coming) then A.step(os.clock()) end end)
end
return A
