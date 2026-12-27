-- (23/11, passe commune 1, DEC-051; François: « on devrait pouvoir se
-- battre contre des PNJ », « des PNJ peuvent vouloir se battre pour me
-- racketter ») Rogue ninjas who rack the walkers of Konoha.
--
-- A few of them stand near the village's street-duel places. A walker who
-- comes close (STOP) is stopped: "YOUR RYŌ OR A FIGHT", the DESIGN's racket
-- panel (Client/RacketPanel, sent on the remote NinjaDuel.Racket; his answer
-- comes back as the action "Racket" {id, choice}):
--   pay      he pays the toll (TOLL, or all he has); the rogue lets him go
--   run      he has RUN_TIME seconds to be ESCAPE studs away; caught, a fight
--   fight    a street duel against the AI, right there (Matches:thugFight);
--            won, he takes their purse (REWARD); lost, he leaves some (LOSS)
-- No answer before the fuse (FUSE): the rogue swings, a fight. A rogue paid or
-- beaten leaves, and another comes back elsewhere a little later. Once
-- racked, a walker is left alone for a while (COOLDOWN).
-- The rogue's model is a duel rig in a dark coat until the ANIMATEUR's own
-- (Passe 1, ANIMATEUR: les voyous) replaces it.
-- (19/12, François: « il faut aussi qu'on puisse se faire racketter, qu'on
-- perde vraiment de l'argent », « qu'on aille chercher le bandit qui nous a
-- fait ça ») What a rogue takes grows with the purse he finds (a share, between
-- a floor and a ceiling), each rogue has a name, and whoever took Ryō off a
-- walker hides somewhere in the village, wanted by him (Server/Thieves).
local Thugs={}
Thugs.COUNT=3
Thugs.TOLL=30          -- the toll: at least this
Thugs.TOLL_SHARE=.15   -- a share of his purse
Thugs.TOLL_MAX=200
Thugs.REWARD=60
Thugs.LOSS=40          -- a fight lost: at least this
Thugs.LOSS_SHARE=.3
Thugs.LOSS_MAX=400
Thugs.COOLDOWN=90
Thugs.RETURN=45
Thugs.KITS={"Lion","Leaf","Mirage","Sand"}
Thugs.LEVEL="easy"
Thugs.NAME="ROGUE NINJA"
Thugs.LINE="YOUR RYŌ OR A FIGHT"
-- (19/12) their names: the one who robbed you is someone you go and find
Thugs.NAMES={"KAZU THE CROW","ONE-EYE GENBA","SLY TANUKI","JIRO THE RAT","SCARRED HYOGA","MAD DOG RYU","SILENT KUMO","BIG TOBEI"}
Thugs.STOP=14          -- studs: he is stopped this close
Thugs.FUSE=8           -- seconds to answer before the rogue swings
Thugs.RUN_TIME=4       -- a run: this long to get away
Thugs.ESCAPE=34        -- studs from the rogue: away

-- (pure, 19/12) A share of a purse: `share` of it, at least `floor`, at
-- most `ceiling`, never more than he has.
function Thugs.share(ryo,floor,share,ceiling)
	local r=math.max(0,math.floor(ryo or 0))
	return math.min(r,math.clamp(math.floor(r*share),floor,ceiling))
end
-- (pure) What a racket costs him: a share of his purse (all he has when it
-- is less than the floor).
function Thugs.toll(ryo)
	return Thugs.share(ryo,Thugs.TOLL,Thugs.TOLL_SHARE,Thugs.TOLL_MAX)
end
-- (pure) The fight's purse: won, the rogue's purse; lost, a bigger share of his.
function Thugs.purse(won,ryo)
	if won then return Thugs.REWARD end
	return -Thugs.share(ryo,Thugs.LOSS,Thugs.LOSS_SHARE,Thugs.LOSS_MAX)
end
-- (pure) What the racket panel shows (Client/RacketPanel's contract): what he
-- asks (never less than the floor, so the panel says when the purse is short).
function Thugs.offer(id,ryo,name)
	return {id=id,name=name or Thugs.NAME,line=Thugs.LINE,ask=math.max(Thugs.TOLL,Thugs.toll(ryo)),purse=Thugs.REWARD,win=Thugs.REWARD,
		lose=-Thugs.purse(false,ryo),ryo=math.floor(ryo or 0),seconds=Thugs.FUSE}
end
-- (pure, 19/12) A name for a new rogue: the first of NAMES nobody wears, from
-- `start` on (the list wraps).
function Thugs.nameFor(used,start)
	local n=#Thugs.NAMES
	start=math.clamp(math.floor(start or 1),1,n)
	for i=0,n-1 do
		local name=Thugs.NAMES[(start-1+i)%n+1]
		if not (used and used[name]) then return name end
	end
	return Thugs.NAMES[start]
end
-- The names worn now: the rogues by the duel places and the wanted ones.
function Thugs.namesUsed()
	local used={}
	for _,e in Thugs.live do if e.name then used[e.name]=true end end
	local okT,Thieves=pcall(require,script.Parent.Thieves)
	if okT and Thieves.names then for name in Thieves.names() do used[name]=true end end
	return used
end
-- (pure) A run decided: escaped when he is far enough from the rogue.
function Thugs.escaped(distance) return distance>=Thugs.ESCAPE end
-- (pure) Whether a rogue racks this walker now.
function Thugs.ready(last,now)
	return last==nil or now-last>=Thugs.COOLDOWN
end
-- (pure) The places they stand: the village's street-duel places, in order,
-- `count` of them, skipping `taken` (keys).
function Thugs.spots(streets,count,taken)
	local keys={}
	for _,street in streets or {} do
		-- (23/12) none where nobody walks yet, nor on a roof
		if not (taken and taken[street.key]) and not street.far and not street.up then table.insert(keys,street) end
	end
	table.sort(keys,function(a,b) return a.key<b.key end)
	local out={}
	for i=1,math.min(count,#keys) do table.insert(out,keys[i]) end
	return out
end

-- ------------------------------------------------------------------ the game
Thugs.live={}          -- id -> {model, street, kit}
Thugs.racked=setmetatable({},{__mode="k"}) -- player -> os.clock() of his last racket
local Config,HubMap
local function shared()
	local S=game:GetService("ReplicatedStorage"):WaitForChild("NinjaDuel")
	Config=Config or require(S.Config)
	HubMap=HubMap or require(S.HubMap)
end
function Thugs.on()
	shared()
	local c=Config.Hub and Config.Hub.Thugs
	return Config.Hub~=nil and Config.Hub.Enabled==true and c~=false
end

local function darken(model)
	for _,d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency<1 then d.Color=d.Color:Lerp(Color3.fromRGB(24,22,30),.62) end
	end
end
local function label(root,who,line)
	local gui=Instance.new("BillboardGui")
	-- (23/12, seen in Studio: « YOUR RYŌ OR A FIGHT » with his head in the middle of
	-- it, red letters on a red house) over his hair whatever the distance, in the
	-- game's own letters edged with ink, like the masters' names (Client/HubClient)
	gui.Name="ThugTag";gui.Size=UDim2.fromOffset(300,54)
	gui.StudsOffset=Vector3.new(0,3.2,0);gui.SizeOffset=Vector2.new(0,.5)
	gui.MaxDistance=60;gui.AlwaysOnTop=false;gui.LightInfluence=0
	local function words(text,y,h,size,color,family,edge)
		local t=Instance.new("TextLabel")
		t.BackgroundTransparency=1;t.Position=UDim2.fromOffset(0,y);t.Size=UDim2.new(1,0,0,h)
		t.Text=text;t.TextSize=size;t.TextColor3=color
		pcall(function() t.FontFace=Font.new("rbxasset://fonts/families/"..family..".json",Enum.FontWeight.Bold) end)
		local stroke=Instance.new("UIStroke")
		stroke.Color=Color3.fromRGB(20,16,17);stroke.Thickness=edge;stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual;stroke.Parent=t
		t.Parent=gui
		return t
	end
	words(who or Thugs.NAME,0,32,26,Color3.fromRGB(255,128,110),"Oswald",2.5)
	words(line or Thugs.LINE,31,20,15,Color3.fromRGB(245,238,224),"BuilderSans",2)
	gui.Parent=root
	return gui
end
Thugs.label=label

-- (19/12) A rogue's statue anywhere: a copy of a kit's portrait, darkened,
-- named, standing at `cf` (his root's frame). Returns {model, root} or nil.
function Thugs.figure(holder,kit,portraits,cf,modelName,who,line)
	local portrait=portraits and portraits:FindFirstChild(kit)
	if not portrait then
		for _,m in (portraits and portraits:GetChildren() or {}) do if m:GetAttribute("Fighter")==kit then portrait=m end end
	end
	if not portrait then return nil end
	local model=portrait:Clone()
	model.Name=modelName
	model:SetAttribute("NinjaThug",kit)
	model:SetAttribute("NinjaThugName",who)
	darken(model)
	local root=model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	if not root then model:Destroy() return nil end
	local delta=cf*root.CFrame:Inverse()
	for _,piece in model:GetDescendants() do
		if piece:IsA("BasePart") then piece.CFrame=delta*piece.CFrame;piece.Anchored=true end
	end
	model.Parent=holder
	label(root,who,line)
	return {model=model,root=root,kit=kit,name=who}
end
-- (pure, 19/12) Where a rogue stands at a street place: beside it, facing its centre.
function Thugs.standAt(street)
	HubMap=HubMap or require(game:GetService("ReplicatedStorage").NinjaDuel.HubMap)
	local centre=HubMap.Origin+street.at
	-- (23/12) `stand`: his own spot there, in no wall (Shared/RoundVillage)
	local at=if street.stand then Vector3.new(street.stand[1],centre.Y,street.stand[2]) else centre+Vector3.new(street.radius or 10,0,0)
	return CFrame.lookAt(at+Vector3.new(0,3,0),centre+Vector3.new(0,3,0))
end
-- (23/12) On the street's own ground (Shared/Footing), not in it.
function Thugs.settle(entry,holder)
	pcall(function()
		local F=require(game:GetService("ReplicatedStorage").NinjaDuel.Footing)
		F.settle(entry.model,F.params(F.bodies({holder})))
	end)
end
-- One rogue at a street place.
function Thugs.spawn(holder,street,kit,portraits,matches)
	shared()
	local who=Thugs.nameFor(Thugs.namesUsed(),math.random(1,#Thugs.NAMES))
	local entry=Thugs.figure(holder,kit,portraits,Thugs.standAt(street),"Thug_"..street.key,who,Thugs.LINE)
	if not entry then return nil end
	Thugs.settle(entry,holder)
	entry.street=street
	Thugs.live[street.key]=entry
	return entry
end
function Thugs.leave(entry)
	if Thugs.live[entry.street.key]~=entry then return end
	Thugs.live[entry.street.key]=nil
	for player,pending in Thugs.pending do
		if pending.entry==entry then Thugs.close(player) end
	end
	if entry.model then entry.model:Destroy() end
	-- another comes back elsewhere a little later
	task.delay(Thugs.RETURN,function() pcall(Thugs.fill) end)
end

-- He pays: the toll (or all he has), the rogue goes.
function Thugs.pay(player,entry)
	local P=require(script.Parent.Progression)
	local h=P.handles and P.handles[player]
	local ryo=h and h.data and h.data.wallet and h.data.wallet.ryo or 0
	local toll=Thugs.toll(ryo)
	local paid=0
	if toll>0 then
		local ok,result=P.run(player,"payRyo",{amount=toll,why="racket"})
		if not ok then return end
		paid=type(result)=="table" and result.paid or toll
	end
	Thugs.racked[player]=os.clock()
	Thugs.close(player)
	Thugs.leave(entry)
	-- (19/12) he goes and hides with it: wanted by this walker (Server/Thieves)
	Thugs.robbed(player,entry,paid)
end
-- (19/12) A rogue who took Ryō off a walker hides in the village with it,
-- wanted by him (Server/Thieves); his view follows (the goal, the map).
function Thugs.robbed(player,entry,ryo)
	if (ryo or 0)>0 then
		local okT,Thieves=pcall(require,script.Parent.Thieves)
		if okT then pcall(Thieves.wanted,player,{name=entry.name or Thugs.NAME,kit=entry.kit,ryo=ryo,
			from=entry.street and entry.street.key or nil}) end
	end
	if Thugs.matches then pcall(Thugs.matches.kitsLoaded,Thugs.matches,player) end
end
-- He fights: a street duel against the AI, right there.
function Thugs.fight(player,entry,matches)
	matches=matches or Thugs.matches
	Thugs.close(player)
	if not matches or not matches.thugFight then return end
	if matches:thugFight(player,entry.kit,entry.street.key,Thugs.LEVEL,{name=entry.name}) then
		Thugs.racked[player]=os.clock()
		-- (19/12) won by him, the rogue hides with the purse (Thugs.ended)
		Thugs.fought=Thugs.fought or setmetatable({},{__mode="k"})
		Thugs.fought[player]={name=entry.name,kit=entry.kit,from=entry.street.key}
		Thugs.leave(entry)
	end
end

-- ------------------------------------------------------------ the racket
Thugs.pending=setmetatable({},{__mode="k"}) -- player -> {entry, at, run}
local remote
local function panel(player,r)
	if remote and player.Parent then remote:FireClient(player,r or false) end
end
function Thugs.close(player)
	if Thugs.pending[player] then Thugs.pending[player]=nil;panel(player,false) end
end
local function ryoOf(player)
	local P=require(script.Parent.Progression)
	local h=P.handles and P.handles[player]
	return h and h.data and h.data.wallet and h.data.wallet.ryo or 0
end
-- He is stopped: the panel, the fuse running.
function Thugs.stop(player,entry,now)
	Thugs.pending[player]={entry=entry,at=now}
	panel(player,Thugs.offer(entry.street.key,ryoOf(player),entry.name))
end
-- His answer (the action "Racket" {id, choice}).
function Thugs.answer(player,id,choice,now)
	local pending=Thugs.pending[player]
	if not pending or pending.entry.street.key~=id or Thugs.live[id]~=pending.entry then return false end
	if choice=="pay" then Thugs.pay(player,pending.entry)
	elseif choice=="fight" then Thugs.fight(player,pending.entry)
	elseif choice=="run" and not pending.run then pending.run=now or os.clock();panel(player,false)
	else return false end
	return true
end
-- (18/12, JOUEUR-001, seen in Studio: a rogue stood by the gate, beside the
-- three inspirations « RIGHT BY THE GATE », and his fuse put a newcomer
-- without a kit and without a Ryō into a bare-handed fight) The rogues let
-- alone a walker who has not chosen his first inspiration. `view`: his
-- Progression.view (nil when the progression is off: everyone is a walker).
function Thugs.spares(view)
	return type(view)=="table" and view.needStarter==true
end
-- Every few frames: who comes close is stopped; the fuse; the runs.
local function rootOf(player)
	local c=player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
-- `reading(player)`: a page of his is open.
function Thugs.tick(now,players,walking,reading)
	for player,pending in Thugs.pending do
		local root,entry=rootOf(player),pending.entry
		local far=if root and entry.root then (root.Position-entry.root.Position).Magnitude else math.huge
		if Thugs.live[entry.street.key]~=entry or not walking(player) then
			-- (27/12: gone, or taken by a duel against somebody else: his page goes too)
			Thugs.close(player)
		elseif pending.run then
			if Thugs.escaped(far) then Thugs.racked[player]=now;Thugs.close(player)
			elseif now-pending.run>=Thugs.RUN_TIME then Thugs.fight(player,entry) end
		elseif Thugs.escaped(far) then
			-- walked off before the fuse: let go
			Thugs.racked[player]=now;Thugs.close(player)
		elseif now-pending.at>=Thugs.FUSE then
			Thugs.fight(player,entry)
		end
	end
	local okT,Thieves=pcall(require,script.Parent.Thieves)
	for _,player in players do
		if Thugs.pending[player] or not Thugs.ready(Thugs.racked[player],now) or not walking(player) then continue end
		-- (19/12) a walker after the one who robbed him is left alone
		if okT and Thieves.hunting(player) then continue end
		-- (27/12) one comes back to a place of the street every 45 s, beside whoever stands there: his page came over the shop,
		-- and eight seconds later the fight began by itself. He waits until the walker is done (as the thieves do)
		if reading and reading(player) then continue end
		local root=rootOf(player)
		if not root then continue end
		for _,entry in Thugs.live do
			if entry.root and (root.Position-entry.root.Position).Magnitude<=Thugs.STOP then
				Thugs.stop(player,entry,now)
				break
			end
		end
	end
end
-- The duel decided (Matches): the purse.
function Thugs.ended(player,won)
	local P=require(script.Parent.Progression)
	local h=P.handles and P.handles[player]
	local ryo=h and h.data and h.data.wallet and h.data.wallet.ryo or 0
	local purse=Thugs.purse(won,ryo)
	-- (18/12, JOUEUR-004, audit du 17: « le traitement d'un voyou renvoie +60
	-- alors que le portefeuille ne bouge pas ») what the screen shows is what
	-- the wallet took
	local ok,result=false,nil
	if purse>0 then ok=P.run(player,"earnRyo",{amount=purse})
	elseif purse<0 then ok,result=P.run(player,"payRyo",{amount=-purse,why="racket"}) end
	-- (19/12) the fight lost: the rogue hides with what he took (Server/Thieves)
	local fought=Thugs.fought and Thugs.fought[player]
	if Thugs.fought then Thugs.fought[player]=nil end
	if ok and purse<0 then
		local took=type(result)=="table" and result.paid or -purse
		purse=-took
		if fought then Thugs.robbed(player,fought,took) end
	end
	return if ok then purse else 0
end

Thugs.holder=nil
Thugs.portraits=nil
Thugs.matches=nil
function Thugs.fill()
	if not Thugs.holder or not Thugs.holder.Parent then return end
	shared()
	local taken={}
	for key in Thugs.live do taken[key]=true end
	local want=Thugs.COUNT
	for _ in Thugs.live do want-=1 end
	if want<=0 then return end
	local streets=Thugs.spots(HubMap.Streets,#(HubMap.Streets or {}),taken)
	-- a different place than before when it can
	for i=#streets,2,-1 do local j=math.random(1,i);streets[i],streets[j]=streets[j],streets[i] end
	for i=1,math.min(want,#streets) do
		Thugs.spawn(Thugs.holder,streets[i],Thugs.KITS[math.random(1,#Thugs.KITS)],Thugs.portraits,Thugs.matches)
	end
end
function Thugs.start(hubFolder,portraits,matches)
	if not Thugs.on() or not hubFolder then return end
	local holder=Instance.new("Folder");holder.Name="Thugs";holder.Parent=hubFolder
	Thugs.holder,Thugs.portraits,Thugs.matches=holder,portraits,matches
	local S=game:GetService("ReplicatedStorage"):WaitForChild("NinjaDuel")
	remote=S:FindFirstChild("Racket") or Instance.new("RemoteEvent")
	remote.Name="Racket";remote.Parent=S
	Thugs.fill()
	local Players=game:GetService("Players")
	local Progression=require(script.Parent.Progression)
	local function walking(player)
		local s=matches and matches.sessions and matches.sessions[player]
		if not (s~=nil and s.phase=="Selection" and not s.finishing) then return false end
		local okView,view=pcall(Progression.view,player)
		return not (okView and Thugs.spares(view))
	end
	-- (his client names it: Client/HubClient.screenName, Server/TestLog.clientScreen)
	local function reading(player)
		local s=matches and matches.sessions and matches.sessions[player]
		return s~=nil and s.clientScreen~=nil
	end
	task.spawn(function()
		while holder.Parent do
			task.wait(.25)
			pcall(Thugs.tick,os.clock(),Players:GetPlayers(),walking,reading)
		end
	end)
end

return Thugs
