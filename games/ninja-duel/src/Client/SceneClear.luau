-- (27/11, the CM's series « If YOUR Roblox avatar fought… », INBOX-CM-SCENES2:
-- « pendant la scène, personne d'autre dans le champ (le proctor,
-- l'Ōtsutsuki, les passants) ») While a written scene plays
-- (workspace NDSceneClear, Server/DevSceneFilm: Studio only), this client
-- puts away whoever is not in the scene: the village's walkers (KonohaFolk)
-- and rogues (KonohaRogues), the people of NinjaDuelHub.Masters (the masters
-- at home, the proctor, the Ōtsutsuki: NinjaMaster, NinjaBoard, NinjaBoss;
-- the training dummy and the market stay, they are things), and the duel
-- ring's red line on the floor. All back when the scene hands back. On this
-- client only: the server's world does not change. (The street duel's glowing
-- edge, NinjaStreetRing, goes too.) (18/12, the CM's pilot P3: « aucune
-- bulle de passant avant t = 0 ») The racket's rogues standing at the street
-- places (NinjaDuelHub.Thugs, Server/Thugs) and their red tags go too.
local SceneClear={}
SceneClear.ATTRIBUTE="NDSceneClear"
SceneClear.FOLDERS={"KonohaFolk","KonohaRogues","NinjaStreetRing"}
SceneClear.PEOPLE={"NinjaMaster","NinjaBoard","NinjaBoss","NinjaRival"}
-- the hub's folders of people
SceneClear.HUB_FOLDERS={"Thugs"}

-- (pure) Whether a model of the hub's Masters folder is a person.
function SceneClear.isPerson(model)
	for _,key in SceneClear.PEOPLE do
		if model:GetAttribute(key)~=nil then return true end
	end
	return false
end

-- Everything put away: instance -> the parent it goes back to.
SceneClear.away={}
SceneClear.lines={}

function SceneClear.clear(root)
	root=root or workspace
	for _,name in SceneClear.FOLDERS do
		local folder=root:FindFirstChild(name)
		if folder then SceneClear.away[folder]=folder.Parent;folder.Parent=nil end
	end
	local hub=root:FindFirstChild("NinjaDuelHub")
	for _,name in SceneClear.HUB_FOLDERS do
		local folder=hub and hub:FindFirstChild(name)
		if folder then SceneClear.away[folder]=hub;folder.Parent=nil end
	end
	local holder=hub and hub:FindFirstChild("Masters")
	if holder then
		for _,model in holder:GetChildren() do
			if model:IsA("Model") and SceneClear.isPerson(model) then SceneClear.away[model]=holder;model.Parent=nil end
		end
	end
	-- the rings are raised with the duel: looked for again until it ends
	if hub then
		for _,child in hub:GetChildren() do
			if string.sub(child.Name,1,9)=="DuelRing_" then
				for _,p in child:GetChildren() do
					if p:IsA("BasePart") and p.Name=="Line" and not SceneClear.lines[p] then
						SceneClear.lines[p]=p.LocalTransparencyModifier;p.LocalTransparencyModifier=1
					end
				end
			end
		end
	end
end

function SceneClear.restore()
	for thing,parent in SceneClear.away do
		if thing.Parent==nil then pcall(function() thing.Parent=parent end) end
	end
	table.clear(SceneClear.away)
	for p,was in SceneClear.lines do pcall(function() p.LocalTransparencyModifier=was end) end
	table.clear(SceneClear.lines)
end

function SceneClear.start()
	if SceneClear.started then return end
	SceneClear.started=true
	local RunService=game:GetService("RunService")
	local acc=0
	RunService.Heartbeat:Connect(function(dt)
		acc+=dt
		if acc<.2 then return end
		acc=0
		local on=workspace:GetAttribute(SceneClear.ATTRIBUTE)==true
		if on then pcall(SceneClear.clear,workspace)
		elseif next(SceneClear.away)~=nil or next(SceneClear.lines)~=nil then pcall(SceneClear.restore) end
	end)
end

return SceneClear
