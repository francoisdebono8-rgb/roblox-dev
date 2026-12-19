-- The way in (26/11, DEC-054; François: « intro du jeu à revoir : arrive avec
-- une tenue de base […] en dehors du village et faire un combat sans
-- compétence très court, contre un PNJ, on arrive par une forêt »; « je veux
-- plus qu'il apparaisse nu »).
--
-- A new player (Progression.needsIntro) appears at the far end of the forest
-- outside the great gate (HubMap.Forest, built by Server/Hub.forestOutside),
-- his own avatar in the base outfit, the village ahead of him. A bandit blocks
-- the path at the clearing: when he comes near (or after a few seconds) it is
-- a fight, there and then, one short round without any technique (Combat:
-- the session's `bare`), the coach's prompts at the right moments (Server/
-- Coach, without the jutsu and the tool). The bandit down, back on the path;
-- at the gate's foot his character's creation opens (the client: the player
-- attribute NinjaIntro = "create"); done, he enters Konoha through the gate,
-- for good (the profile's `intro`).
--
-- Stages (the player attribute NinjaIntro, read by the client):
--   forest   walking to the clearing (the bandit waits there, up a tree)
--   ambush   (19/12) he drops in front of the walker, his line, then:
--   fight    the duel with the bandit
--   path     the bandit down: the path to the gate
--   create   at the gate: his ninja (the creation card)
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local HubMap=require(Shared.HubMap)

local Forest={}
-- The bodies' moves: a kit's taijutsu only (its techniques, tools, awakening,
-- ultimate and substitution are refused: Combat's `bare`). Lee's: pure
-- strikes, no clone, no sand, no eye.
Forest.KIT="Leaf"
Forest.BANDIT_KIT="Leaf"
Forest.LEVEL="first"
-- He stops the walker who comes this near (studs, at the village's scale), or
-- who tries to get past him (PASS studs beyond his line, toward the gate).
-- (18/12, DEC-056, JOUEUR-002: « en reculant de 8 studs le duel démarre encore
-- après 7,5 s » — a fight from nowhere, the walker carried back to the
-- clearing) No clock any more: the fight starts where the bandit is, in front
-- of the walker, when he comes to him; whoever walks away or stands still is
-- left alone (the HUD says FOLLOW THE PATH).
Forest.TRIGGER=22
Forest.PASS=2
-- After a lost fight, a breath before he stops him again (s).
Forest.AGAIN=4
-- « très court »: the bandit falls in a handful of blows (his blows are the
-- novice's, the player's health has the coach's floor).
Forest.PLAYER_DAMAGE=3.2
-- On the K.O., the duel's result shows this long, then back on the path.
Forest.RESULT=2.6
-- (19/12, François after the forest: « le premier bandit […] on n'a pas
-- d'animation, d'introduction ») His entrance: he waits up on a tree's top by
-- the path (Server/Hub's Perch), arms crossed; the walker near, he drops in
-- one arc onto the path AMBUSH_IN studs in front of him, lands hard, says his
-- line (his tag), and the fight starts there, AMBUSH_HOLD after he landed
-- (Client/KonohaRogueFX plays the leap, the landing, the taunt).
Forest.AMBUSH_TIME=.9
Forest.AMBUSH_HOLD=1.0
Forest.AMBUSH_IN=9
Forest.AMBUSH_APEX=6
Forest.PERCH_NEAR={6,34}   -- the tree he waits on: this far from his spot on the path (flat studs)
Forest.perch=nil           -- the statue's root where he waits (CFrame)
Forest.landing={}          -- player -> where he landed in front of him (Matches.forestFight)
-- (26/11) The CM's words (Shared/Banter.Bandit): his name, the toll on his tag,
-- his line in a bubble before the fight (Matches:forestFight, the duel's dare).
local okBanter,Banter=pcall(require,Shared.Banter)
local Words=if okBanter and Banter and Banter.Bandit then Banter.Bandit else {}
Forest.NAME=Words.name or "FOREST BANDIT"
Forest.LINE=(Words.block and Words.block[1]) or "Halt! This forest has a toll."
Forest.BEFORE=Words.beforeFight or "Hand it over, or I hand you this!"
-- The base outfit (DEC-054: never naked), equipped on his profile on arrival
-- (the same one Server/Outfit puts on anyone with nothing on top).
Forest.BASE=require(script.Parent.Outfit).BASE

Forest.state={}         -- player -> {stage, at, resultAt}
Forest.matches=nil
Forest.bandit=nil       -- the statue (the client draws him as a rogue: NinjaThug)

local function stage(player,name)
	local st=Forest.state[player]
	if st then st.stage=name;st.at=os.clock() end
	pcall(function() player:SetAttribute("NinjaIntro",name) end)
end
Forest.stage=stage
function Forest.of(player)
	local st=Forest.state[player]
	return st and st.stage or nil
end
function Forest.root(player)
	local Hub=require(script.Parent.Hub)
	local body=Hub.bodies and Hub.bodies[player]
	local character=body and body.character
	return character and character:FindFirstChild("HumanoidRootPart")
end

-- Whether this player starts in the forest (a new profile, the hub on, the
-- plan's village, which has the forest).
function Forest.needs(player)
	local Hub=require(script.Parent.Hub)
	if not (Hub.folder and Hub.folder:FindFirstChild("Forest")) then return false end
	local ok,needs=pcall(function() return require(script.Parent.Progression).needsIntro(player) end)
	return ok and needs==true
end
-- His base outfit, if he wears nothing yet (his profile's own pieces after).
function Forest.dress(player)
	local Progression=require(script.Parent.Progression)
	local Shop=require(Shared.Shop)
	local h=Progression.handles and Progression.handles[player]
	if not h or Shop.dressed(h.data.style) then return end
	-- (19/12, François: « il les porte dans la forêt au tout début ») Lee's
	-- weights, his from his first steps (Shop.STARTER), worn instead of the base piece
	local wear={top=Forest.BASE.top,bottom=Forest.BASE.bottom,feet=Forest.BASE.feet}
	for slot,id in Shop.STARTER or {} do
		local okCall,given=pcall(Progression.run,player,"giveStarter",{item=id})
		if okCall and given then wear[slot]=id end
	end
	for _,slot in {"top","bottom","feet"} do
		pcall(Progression.run,player,"equipItem",{item=wear[slot]})
	end
end
-- Where he appears (Matches.selection): the forest's far end, its clearing
-- after the fight (the duel's returnTo does that), never the village.
function Forest.arrive(player)
	if not Forest.state[player] then
		Forest.state[player]={stage="forest",at=os.clock()}
		Forest.dress(player)
	end
	local st=Forest.state[player]
	if st.stage=="fight" then stage(player,"path") else stage(player,st.stage) end
	return "forest"
end

-- The fight: the bandit, here and now (Matches.forestFight).
function Forest.fight(player)
	local m=Forest.matches
	if not m then return false end
	local ok=m:forestFight(player)
	if ok then stage(player,"fight") end
	return ok
end

-- The gate's foot: his ninja.
function Forest.atGate(player)
	stage(player,"create")
end
-- (26/11, DESIGN passe 2) The gate's card (Client/CreatorPanel) sent "Create"
-- {top, bottom, feet, headband, hair, hairColor}: at the gate's foot only, he
-- wears them (Progression.create: his way in with them), then Konoha.
function Forest.create(player,picks)
	local st=Forest.state[player]
	if not st or st.stage~="create" then return false end
	local Progression=require(script.Parent.Progression)
	-- (18/12, JOUEUR-004, audit du 17: « le test renvoie un succès et efface
	-- l'étape de création alors que le profil occupé n'a enregistré ni
	-- l'introduction ni la tenue ») not taken: the card again (Client/
	-- ForestIntro reopens it at the gate), his choices kept on the card
	local okCall,made=pcall(Progression.create,player,picks)
	if not (okCall and made) and Progression.enabled() then return false end
	pcall(function()
		local Hub=require(script.Parent.Hub)
		local looks=Progression.looks(player)
		if Hub.restyle and looks then Hub.restyle(player,looks) end
	end)
	return Forest.created(player)
end
-- His ninja made: into Konoha, for good.
function Forest.created(player)
	local st=Forest.state[player]
	if not st or st.stage~="create" then return false end
	Forest.state[player]=nil
	pcall(function() player:SetAttribute("NinjaIntro",nil) end)
	pcall(function() require(script.Parent.Progression).introDone(player) end)
	local m=Forest.matches
	local s=m and m.sessions[player]
	if s then s.returnTo=nil;s.hubVisited=false end
	if m then m:selection(player) end
	return true
end

-- (pure) Whether a walker at `at` meets the bandit (at `bandit`, the gate at
-- `gate`): near him, or past his line toward the gate.
function Forest.meets(at,bandit,gate)
	local flat=Vector3.new(at.X-bandit.X,0,at.Z-bandit.Z)
	if flat.Magnitude<Forest.TRIGGER then return true end
	local toGate=Vector3.new(gate.X-bandit.X,0,gate.Z-bandit.Z)
	if toGate.Magnitude<.1 then return false end
	return flat:Dot(toGate.Unit)>Forest.PASS
end
-- Every quarter second.
function Forest.tick(now)
	local m=Forest.matches
	if not m then return end
	local F=HubMap.Forest
	local bandit=HubMap.Origin+F.bandit
	local gate=HubMap.Origin+F.gate
	for player,st in Forest.state do
		local s=m.sessions[player]
		if not player.Parent or not s then Forest.state[player]=nil;continue end
		local root=Forest.root(player)
		if st.stage=="forest" and s.phase=="Selection" and not s.finishing then
			if root and now>=(st.againAt or 0) and Forest.meets(root.Position,bandit,gate) then Forest.ambush(player,root.Position) end
		elseif st.stage=="fight" then
			if s.phase=="Result" then
				st.resultAt=st.resultAt or now
				if now-st.resultAt>=Forest.RESULT then
					local won=s.forestWon==true
					st.resultAt=nil
					-- lost (the coach's floor makes it rare): he comes again
					stage(player,if won then "path" else "forest");st.at=now
					if not won then st.againAt=now+Forest.AGAIN end
					m:selection(player)
				end
			elseif s.phase=="Selection" and not s.finishing then
				-- the duel left before its end: the bandit is still there
				stage(player,"forest")
			end
		elseif st.stage=="path" and root then
			if (Vector3.new(root.Position.X,0,root.Position.Z)-Vector3.new(gate.X,0,gate.Z)).Magnitude<F.gateRadius then Forest.atGate(player) end
		end
	end
end

-- (pure) The top of the tree he waits on: the Perch (NinjaPerch) whose top is
-- nearest his spot on the path `at`, PERCH_NEAR flat studs from it; nil.
function Forest.perchFrom(perches,at)
	local best,bestD=nil,math.huge
	local S=HubMap.Scale or 1
	for _,top in perches do
		local d=Vector3.new(top.X-at.X,0,top.Z-at.Z).Magnitude
		if d>=Forest.PERCH_NEAR[1]*S and d<=Forest.PERCH_NEAR[2]*S and d<bestD then best,bestD=top,d end
	end
	return best
end
function Forest.perchNear(folder,at)
	local tops={}
	if folder then
		for _,d in folder:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("NinjaPerch")~=nil then table.insert(tops,d.CFrame.Position+Vector3.new(0,d.Size.Y/2,0)) end
		end
	end
	return Forest.perchFrom(tops,at)
end
-- (pure) Where the bandit lands: AMBUSH_IN in front of the walker at `walker`,
-- toward his spot on the path `spot` (else toward `from`), on the ground `y`.
function Forest.landingFor(walker,spot,from,y)
	local d=Vector3.new(spot.X-walker.X,0,spot.Z-walker.Z)
	if d.Magnitude<1 then d=Vector3.new(from.X-walker.X,0,from.Z-walker.Z) end
	if d.Magnitude<.1 then d=Vector3.new(0,0,-1) end
	local reach=math.min(Forest.AMBUSH_IN*(HubMap.Scale or 1),math.max(4,d.Magnitude))
	local at=walker+d.Unit*reach
	return Vector3.new(at.X,y,at.Z)
end
-- (pure) His arc at `t` of `time`: from `a` to `b`, APEX over the higher.
function Forest.arc(a,b,t,time)
	local u=math.clamp(t/time,0,1)
	local top=math.max(a.Y,b.Y)+Forest.AMBUSH_APEX
	-- a parabola through a (u=0), b (u=1), with its top near top
	local mid=(a.Y+b.Y)/2
	local h=4*(top-mid)
	local y=a.Y+(b.Y-a.Y)*u+h*u*(1-u)
	return Vector3.new(a.X+(b.X-a.X)*u,y,a.Z+(b.Z-a.Z)*u)
end
-- The walker near: the bandit drops in front of him, then the fight.
function Forest.ambush(player,walker)
	local st=Forest.state[player]
	if not st or st.stage~="forest" then return false end
	stage(player,"ambush")
	local entry=Forest.bandit
	local root=entry and entry.root
	local spot=HubMap.Origin+HubMap.Forest.bandit
	local landing=Forest.landingFor(walker,spot,root and root.Position or spot,HubMap.Origin.Y+3)
	Forest.landing[player]=landing
	if root and entry.model.Parent and not Forest.dropping then
		Forest.dropping=player
		task.spawn(Forest.drop,entry,landing,walker)
	end
	task.delay(Forest.AMBUSH_TIME+Forest.AMBUSH_HOLD,Forest.afterAmbush,player)
	return true
end
-- His drop (the statue, drawn by each client: Client/KonohaRogueFX).
function Forest.drop(entry,landing,walker)
	local model,root=entry.model,entry.root
	local from=root.Position
	model:SetAttribute("NinjaAmbushAt",workspace:GetServerTimeNow())
	model:SetAttribute("NinjaAmbushTime",Forest.AMBUSH_TIME)
	local function put(at)
		local look=Vector3.new(walker.X,at.Y,walker.Z)
		if (look-at).Magnitude<.5 then look=at+Vector3.new(0,0,1) end
		pcall(function() model:PivotTo(CFrame.lookAt(at,look)*(root.CFrame:Inverse()*model:GetPivot())) end)
	end
	local t0=os.clock()
	local RunService=game:GetService("RunService")
	while os.clock()-t0<Forest.AMBUSH_TIME and model.Parent do
		put(Forest.arc(from,landing,os.clock()-t0,Forest.AMBUSH_TIME))
		RunService.Heartbeat:Wait()
	end
	put(landing)
end
-- Landed, his line said: the fight; then he is back up his tree.
function Forest.afterAmbush(player)
	local st=Forest.state[player]
	if st and st.stage=="ambush" and player.Parent then
		if not Forest.fight(player) then stage(player,"forest") end
	end
	Forest.landing[player]=nil
	local entry=Forest.bandit
	if Forest.dropping==player then
		Forest.dropping=nil
		if entry and entry.root and entry.model.Parent and Forest.perch then
			pcall(function() entry.model:PivotTo(Forest.perch*(entry.root.CFrame:Inverse()*entry.model:GetPivot())) end)
			entry.model:SetAttribute("NinjaAmbushAt",nil)
		end
	end
end

-- The bandit, standing on the path at the clearing, facing the far end: a
-- kit's portrait, darkened, drawn by each client as a rogue (KonohaRogueFX).
function Forest.spawnBandit(holder,portraits)
	local Thugs=require(script.Parent.Thugs)
	local F=HubMap.Forest
	local entry=Thugs.spawn(holder,{key="ForestBandit",at=F.bandit,radius=0.01},Forest.BANDIT_KIT,portraits)
	if not entry then return nil end
	-- he is not one of the village's rackets
	Thugs.live.ForestBandit=nil
	local root=entry.root
	local at=HubMap.Origin+F.bandit+Vector3.new(0,3,0)
	local toward=HubMap.Origin+HubMap.Spawns.forest.at+Vector3.new(0,3,0)
	local delta=CFrame.lookAt(at,Vector3.new(toward.X,at.Y,toward.Z))*root.CFrame:Inverse()
	for _,piece in entry.model:GetDescendants() do
		if piece:IsA("BasePart") then piece.CFrame=delta*piece.CFrame end
	end
	entry.model.Name="ForestBandit"
	entry.model:SetAttribute("NinjaForestBandit",true)
	-- (19/12) up the nearest tree by the path, facing it: his entrance
	local perch=Forest.perchNear(holder,at)
	if perch then
		local up=CFrame.lookAt(perch+Vector3.new(0,3,0),Vector3.new(at.X,perch.Y+3,at.Z))
		local lift=up*root.CFrame:Inverse()
		for _,piece in entry.model:GetDescendants() do
			if piece:IsA("BasePart") then piece.CFrame=lift*piece.CFrame end
		end
	end
	Forest.perch=root.CFrame
	-- his own tag: no racket here (Thugs' label says « YOUR RYŌ OR A FIGHT »)
	local tag=root:FindFirstChild("ThugTag")
	if tag then
		local labels={}
		for _,l in tag:GetChildren() do if l:IsA("TextLabel") then table.insert(labels,l) end end
		if labels[1] then labels[1].Text=Forest.NAME end
		if labels[2] then labels[2].Text=Forest.LINE end
	end
	Forest.bandit=entry
	return entry
end

function Forest.start(hubFolder,portraits,matches)
	Forest.matches=matches
	local forest=hubFolder and hubFolder:FindFirstChild("Forest")
	if not forest then return end
	pcall(Forest.spawnBandit,forest,portraits)
	Players.PlayerRemoving:Connect(function(player) Forest.state[player]=nil end)
	task.spawn(function()
		while forest.Parent do
			task.wait(.25)
			pcall(Forest.tick,os.clock())
		end
	end)
end

return Forest
