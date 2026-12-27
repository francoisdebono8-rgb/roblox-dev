-- His kit in the street, on the server (26/11, passe 3, DEC-055, HUB-002).
-- The rules are Shared/HubFight's. A walker's client asks for a move on the
-- remote HubAct (the move's name); granted, his character carries it
-- (NinjaAct, NinjaActSeq: every client poses it, Client/HubBody), and at its
-- contact the blow lands on what is in front of him:
--   another player   a challenge (Server/Lobby's invite), or the riposte that
--                    accepts the one he received: the 1v1 there
--   a rogue          his street fight (Server/Thugs)
--   a challenger     the inspiration's challenge (Server/SoloPlay)
--   a duelist        the ladder's duel, there and then (25/12, Matches.rivalFight)
--   a master         his trial when it is time, else a bout (Matches.masterStruck)
--   a villager       he reels and runs (on that player's screen); beaten on, a
--                    duelist comes to his defence (HubFight.defend)
--   the bandit       the forest's fight (Server/Forest)
--   the Ōtsutsuki    the final, when it is his (Server/StoryPlay)
--   the dummy        it takes the blow
--   the world        a crate or a stump cracks, then breaks (WorldReaction),
--                    put back a little later
-- Every landed blow is told to the clients near it (the remote HubImpact:
-- {at, kind, heavy}) for its flash and its sound.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Shared=ReplicatedStorage.NinjaDuel
local Rules=require(Shared.HubFight)

local HubFight={}
HubFight.last=setmetatable({},{__mode="k"})      -- player -> grants (Rules.grant)
HubFight.challenges={}                            -- userId -> {from=userId, at}
HubFight.cooldowns={}                             -- pairKey -> time
HubFight.matches=nil
HubFight.lastBreak=0
-- (19/12, audit du code P2: « cooldowns, et challenges dont l'entrée from d'un
-- joueur parti n'est pas retirée ») a player gone: the challenges he made
-- leave, and every pause between two players older than COOLDOWN_KEEP.
HubFight.COOLDOWN_KEEP=120
function HubFight.forget(userId,now)
	for to,rec in HubFight.challenges do
		if type(rec)=="table" and rec.from==userId then HubFight.challenges[to]=nil end
	end
	for key,at in HubFight.cooldowns do
		if type(at)~="number" or now-at>HubFight.COOLDOWN_KEEP then HubFight.cooldowns[key]=nil end
	end
end
-- The clients this far from a blow hear and see it.
HubFight.NEAR=200

local impactRemote
local function tell(at,kind,heavy,extra)
	if not impactRemote then return end
	local payload={at=at,kind=kind,heavy=heavy==true}
	if extra then for k,v in extra do payload[k]=v end end
	for _,p in Players:GetPlayers() do
		local c=p.Character
		local r=c and c:FindFirstChild("HumanoidRootPart")
		if r and (r.Position-at).Magnitude<HubFight.NEAR then impactRemote:FireClient(p,payload) end
	end
end
HubFight.tell=tell
-- A word to one player alone (Server/StoryPlay: the Ōtsutsuki not open yet).
function HubFight.say(player,at,title,text)
	if not impactRemote or typeof(at)~="Vector3" then return end
	impactRemote:FireClient(player,{at=at,kind="say",title=title,text=text})
end

-- The village's own world memory (WorldReaction's combat context, without a
-- duel): what a blow breaks, its marks, put back after Rules.RESTORE.
local ctx=nil
local function context()
	if ctx then return ctx end
	local folder=workspace:FindFirstChild("NinjaHubWorld")
	if not folder then folder=Instance.new("Folder");folder.Name="NinjaHubWorld";folder.Parent=workspace end
	ctx={now=0,match={folder=folder}}
	function ctx:pushImpact(position,style,heavy,extra)
		tell(position,style or "worldbreak",heavy,{material=extra and extra.material})
	end
	function ctx:rayParams()
		local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
		local list={folder}
		for _,p in Players:GetPlayers() do if p.Character then table.insert(list,p.Character) end end
		params.FilterDescendantsInstances=list
		return params
	end
	return ctx
end
HubFight.context=context

-- Whether this player walks the village (his hub body, not a duel, not a menu
-- fight): the session in Selection and his character the hub's.
local function walking(player)
	local m=HubFight.matches
	local s=m and m.sessions and m.sessions[player]
	if not s or s.phase~="Selection" or s.finishing then return false end
	local Hub=require(script.Parent.Hub)
	local body=Hub.bodies and Hub.bodies[player]
	return body~=nil and body.character~=nil and body.character==player.Character
end
HubFight.walking=walking

-- The model a part belongs to (the first Model under workspace's folders).
-- (27/11, the OUTILLEUR at two clients: A struck B, the server answered
-- "world") Workspace is a Model too (a WorldRoot): a character right under it
-- climbed to Workspace and was never found. The climb stops below a WorldRoot.
local function modelOf(part)
	local m=part:FindFirstAncestorOfClass("Model")
	while m and m.Parent and m.Parent:IsA("Model") and not m.Parent:IsA("WorldRoot") do m=m.Parent end
	return m
end
HubFight.modelOf=modelOf

-- A player struck by another walker: a challenge, or the riposte.
function HubFight.strikePlayer(player,other,now)
	local m=HubFight.matches
	local lobby=m and m.lobby
	if not lobby or not walking(other) then return "busy" end
	if other:GetAttribute("NinjaDnd")==true or other:GetAttribute("NinjaIntro")~=nil then return "busy" end
	local verdict=Rules.answer(HubFight.challenges,HubFight.cooldowns,player.UserId,other.UserId,now)
	if verdict=="wait" then return verdict end
	local pa,pb=lobby.players[player.UserId],lobby.players[other.UserId]
	if not pa or not pb then return "busy" end
	if verdict=="accept" then
		HubFight.challenges[player.UserId]=nil
		HubFight.cooldowns[Rules.pairKey(player.UserId,other.UserId)]=now
		-- his invite from the other: answered yes (Lobby:answer -> accepted -> pairHere)
		local done=false
		for id,rec in lobby.incoming do
			if rec.to==player.UserId and rec.from==other.UserId then
				pcall(lobby.answer,lobby,pa,id,true,nil,lobby.svc.now())
				done=true
				break
			end
		end
		if not done then pcall(lobby.pairHere,lobby,pb,pa,pb.fighter,pa.fighter,true) end
		return "accept"
	end
	HubFight.challenges[other.UserId]={from=player.UserId,at=now}
	-- (quick: accepted, the duel starts there, without the pick)
	pcall(lobby.challenge,lobby,pa,other.UserId,nil,lobby.svc.now(),true)
	return "challenge"
end

-- (pure) The facing a client sent with his move (a flat unit vector), or nil.
function HubFight.facing(dir)
	if typeof(dir)~="Vector3" then return nil end
	local flat=Vector3.new(dir.X,0,dir.Z)
	local m=flat.Magnitude
	if m~=m or m<.5 or m>1.5 then return nil end
	return flat.Unit
end
-- A blow's contact: what is in front of him takes it. Returns what it met.
-- `dir`: the way he turned for it (his client turned his body at the press:
-- the turn may not have reached the server by the contact).
-- `far`: the studs he stepped in with it (his client's, held to what a blow may:
-- Rules.step). The step and the ground he covers running reach the server after
-- the contact: the box goes that much further.
function HubFight.reach(spec,far,speed)
	if spec.dash or not spec.contact then return spec end
	local more=math.clamp(if type(far)=="number" and far==far then far else 0,0,Rules.STEP_REACH-Rules.STEP_TO)+math.min(2.5,(speed or 0)*.1)
	if more<.3 then return spec end
	local out=table.clone(spec);out.reach=(spec.reach or 4)+more
	return out
end
function HubFight.land(player,character,move,now,dir,tech,far)
	local spec=tech or Rules.Moves[move]
	local root=character and character:FindFirstChild("HumanoidRootPart")
	if not spec or not root or not character.Parent then return nil end
	local frame=if dir then CFrame.lookAt(root.Position,root.Position+dir) else root.CFrame
	if not tech then local v=root.AssemblyLinearVelocity;spec=HubFight.reach(spec,far,Vector3.new(v.X,0,v.Z).Magnitude) end
	local cf,size=Rules.box(frame,spec)
	local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances={character,context().match.folder}
	local parts=require(game:GetService("ReplicatedStorage").NinjaDuel.Room).inBox(cf,size,params)
	local heavy=spec.kind=="Heavy" or move=="Light3" or tech~=nil
	-- the nearest thing first: a body before the world
	local best,bestD,bestModel=nil,math.huge,nil
	local worldPart,worldD=nil,math.huge
	local outside=require(script.Parent.Hub).outside
	for _,part in parts do
		local d=(part.Position-root.Position).Magnitude
		local model=modelOf(part)
		local person=model and model~=character and (Players:GetPlayerFromCharacter(model)~=nil or model:GetAttribute("NinjaChallenge")~=nil or model:GetAttribute("NinjaBoss")~=nil
			or model:GetAttribute("NinjaForestBandit")~=nil or model:GetAttribute("NinjaThug")~=nil or model:GetAttribute("NinjaRival")~=nil or model:GetAttribute("NinjaMaster")~=nil or model:FindFirstChildOfClass("Humanoid")~=nil)
		if person then
			-- (a master who has stepped aside: Hub.stepOut)
			if d<bestD and not outside[model:GetAttribute("NinjaMaster") or ""] then best,bestD,bestModel=part,d,model end
		elseif part.Name=="Dummy" or part.Name=="DummyArms" then
			if d<bestD then best,bestD,bestModel=part,d,nil end
		elseif part.CanCollide and part.Transparency<1 then
			if d<worldD then worldPart,worldD=part,d end
		end
	end
	local Thugs=require(script.Parent.Thugs)
	if bestModel then
		local at=best.Position
		local other=Players:GetPlayerFromCharacter(bestModel)
		if other then
			local what=HubFight.strikePlayer(player,other,now)
			tell(at,"challenge",false,{by=player.UserId,to=other.UserId,what=what})
			return "player:"..what
		end
		for _,entry in Thugs.live do
			if entry.model==bestModel then
				tell(at,"hit",heavy)
				pcall(Thugs.fight,player,entry)
				return "thug"
			end
		end
		if bestModel:GetAttribute("NinjaForestBandit") then
			local Forest=require(script.Parent.Forest)
			tell(at,"hit",heavy)
			if Forest.of(player)=="forest" then pcall(Forest.fight,player) end
			return "bandit"
		end
		-- (STORY-001) the Ōtsutsuki waiting in the hall: struck, he answers
		if bestModel:GetAttribute("NinjaBoss") then
			tell(at,"hit",heavy)
			pcall(function() require(script.Parent.StoryPlay).face(player) end)
			return "boss"
		end
		-- (25/12, François: « qu'on puisse déclencher un combat en patatant
		-- quelqu'un ») one of the ladder's duelists, a master at home: a blow went
		-- through them, only E spoke to them
		local rival,master=bestModel:GetAttribute("NinjaRival"),bestModel:GetAttribute("NinjaMaster")
		if type(rival)=="string" or type(master)=="string" then
			tell(at,"hit",heavy)
			local ok=HubFight.open(player,rival,master,if heavy then "Heavy" else "Light",now)
			return if ok then (if rival then "rival" else "master") else "body"
		end
		local kit=bestModel:GetAttribute("NinjaChallenge")
		if type(kit)=="string" then
			tell(at,"hit",heavy)
			local m=HubFight.matches
			local Progression=require(script.Parent.Progression)
			local h=Progression.handles and Progression.handles[player]
			local own=h and h.data and h.data.kits and h.data.kits.selected
			if m and m.solo and own and Progression.owns(player,own) then
				local c=m.solo:accept(player,kit,now)
				if c then pcall(m.challengeStart,m,player,own,c,now) end
			end
			return "challenger"
		end
		tell(at,"hit",heavy)
		return "body"
	end
	if best then
		tell(best.Position,if tech then "tech" else "hit",heavy,{dummy=true,element=tech and spec.element})
		-- (19/12) a master's training post: his techniques on it make the drill
		local post=best:GetAttribute("NinjaPost")
		if tech and type(post)=="string" then pcall(HubFight.drill,player,post,move,now,best.Position)
		elseif type(post)=="string" and now-(HubFight.hinted[player] or -10)>6 then
			HubFight.hinted[player]=now
			HubFight.say(player,best.Position,"TRAINING POST","Land each of your techniques on it")
		end
		return "dummy"
	end
	if worldPart then
		if tech then
			-- (19/12) a technique: its flash where it meets the wall, the crate
			tell(worldPart:GetClosestPointOnSurface(root.Position+frame.LookVector*(spec.reach or 4)*.5),"tech",true,{element=spec.element})
		end
		local c=context()
		c.now=now
		local look=Vector3.new(frame.LookVector.X,0,frame.LookVector.Z)
		look=if look.Magnitude>.05 then look.Unit else Vector3.zAxis
		local WorldReaction=require(script.Parent.WorldReaction)
		local at=worldPart:GetClosestPointOnSurface(root.Position+Vector3.new(0,.3,0))
		local ok,result=pcall(WorldReaction.impact,c,{part=worldPart,position=at,normal=-look,energy=spec.energy or 20,
			contact="blunt",direction=look,source=player.UserId})
		if ok and result then
			HubFight.lastBreak=os.clock()
			if not result.broken then tell(at,result.class or "hit",heavy,{material=result.class}) end
			return if result.broken then "broke" else "world"
		end
		tell(at,"world",heavy)
		return "world"
	end
	if tech then
		-- (19/12) a technique that meets nothing still shows where it went
		tell(cf.Position+frame.LookVector*(size.Z*.5),"tech",true,{element=spec.element})
		return "air"
	end
	return nil
end

-- The duel a blow opens: against the rival or the master struck (Matches.
-- rivalFight, masterStruck). Not twice in OPEN_EVERY; a newcomer without a kit
-- strikes nobody into a duel.
HubFight.OPEN_EVERY=1.2
HubFight.opened=setmetatable({},{__mode="k"})
function HubFight.open(player,rival,master,kind,now)
	local m=HubFight.matches
	local s=m and m.sessions and m.sessions[player]
	if not s or s.phase~="Selection" or s.finishing or player:GetAttribute("NinjaIntro")~=nil then return false end
	if now-(HubFight.opened[player] or -10)<HubFight.OPEN_EVERY then return false end
	HubFight.opened[player]=now
	if type(rival)=="string" then
		local ok,done,why=pcall(m.rivalFight,m,player,rival,{street=true,struck=kind})
		if not ok then warn("[HubFight] a rival struck: "..tostring(done)) end
		if not (ok and done) and type(why)=="string" then HubFight.word(player,why) end
		return ok and done==true
	end
	local ok,done,why=pcall(m.masterStruck,m,player,master,kind)
	if not ok then warn("[HubFight] a master struck: "..tostring(done)) end
	if not (ok and done) and type(why)=="string" then HubFight.word(player,why) end
	return ok and done==true
end
function HubFight.word(player,why)
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then HubFight.say(player,root.Position,"DUEL",why) end
end
-- He beats up a villager (they live on his own screen: Client/KonohaFolkFX, his
-- client says it): somebody steps in, one of the ladder's he may fight, and the
-- duel is on. Asked by the client, it gives nothing he could not have by walking
-- up to a duelist: once in DEFEND_EVERY.
HubFight.DEFEND_EVERY=20
HubFight.defended=setmetatable({},{__mode="k"})
function HubFight.defend(player,now,random)
	local m=HubFight.matches
	local s=m and m.sessions and m.sessions[player]
	if not s or not HubFight.walking(player) or player:GetAttribute("NinjaIntro")~=nil or player:GetAttribute("NinjaKit")==nil then return false end
	if now-(HubFight.defended[player] or -math.huge)<HubFight.DEFEND_EVERY then return false end
	local solo=m.solo
	local rows,at,record
	if solo then rows,at,record=solo:ladderOf(player) end
	if not rows then return false end
	local row=solo.rivalFor(rows,at,record,{},random or function(a,b) return math.random(a,b) end)
	if not row or not row.id then return false end
	HubFight.defended[player]=now
	-- (he may be standing in a street: he leaves it)
	for _,c in table.clone(solo.rivals or {}) do if c.id==row.id then solo:rivalGone(c) end end
	local ok,done=pcall(m.rivalFight,m,player,row.id,{struck="folk"})
	if not ok then warn("[HubFight] a villager defended: "..tostring(done)) end
	return ok and done==true
end

-- (19/12, passe commune 5, DEC-057, HUB-002; François: « rien à faire ») A
-- master's training post (Server/Hub.placePosts, Shared/Solo.Drill): his
-- four techniques landed on it within the drill's time pay his kit.
HubFight.drills=setmetatable({},{__mode="k"})
HubFight.hinted=setmetatable({},{__mode="k"})
function HubFight.drill(player,post,move,now,at)
	local Solo=require(Shared.Solo)
	-- (25/12) as many as he has learned: two are shut on a new player's kit
	local need=math.max(1,Rules.openTechs(HubFight.kitDef(player),player:GetAttribute("NinjaShut")))
	local d,what=Solo.drillHit(HubFight.drills[player],post,move,now,need)
	HubFight.drills[player]=d
	if what=="done" then
		local paid=0
		pcall(function()
			local result=require(script.Parent.Progression).solo(player,"drill",{kit=player:GetAttribute("NinjaKit")})
			paid=result and result.amount or 0
		end)
		HubFight.say(player,at,"TRAINING POST",if paid>0 then string.format("Drill done! +%d XP",paid) else "Drill done! (the day's XP is earned)")
	elseif what=="start" or what=="hit" then
		HubFight.say(player,at,"TRAINING POST",string.format("%d/%d techniques — %d s left",d.count,need,math.ceil(Solo.drillLeft(d,now))))
	elseif what=="again" then
		HubFight.say(player,at,"TRAINING POST","Another technique: each one once")
	end
	return what
end

-- (19/12, passe commune 5, DEC-057, HUB-002) his chakra in the street: the
-- kit's pool (Shared/Fighters Chakra, ChakraRegen), on his player's
-- attributes for his screen (NinjaStreetChakra, NinjaStreetChakraMax).
HubFight.pools=setmetatable({},{__mode="k"})
function HubFight.kitDef(player)
	local kit=player:GetAttribute("NinjaKit")
	if type(kit)~="string" then return nil,nil end
	local ok,Fighters=pcall(require,Shared.Fighters)
	local def=ok and Fighters[kit]
	if type(def)~="table" then return nil,kit end
	return def,kit
end
function HubFight.pool(player,def,now)
	local max=tonumber(def and def.Chakra) or Rules.CHAKRA
	local pool=HubFight.pools[player]
	if not pool or pool.max~=max then pool={value=max,at=now,max=max,regen=tonumber(def and def.ChakraRegen) or Rules.REGEN};HubFight.pools[player]=pool end
	return pool
end
function HubFight.showPool(player,pool,now)
	Rules.chakraAt(pool,now,pool.max,pool.regen)
	local shown=math.floor(pool.value+.5)
	if player:GetAttribute("NinjaStreetChakra")~=shown then player:SetAttribute("NinjaStreetChakra",shown) end
	if player:GetAttribute("NinjaStreetChakraMax")~=pool.max then player:SetAttribute("NinjaStreetChakraMax",pool.max) end
end
-- A technique asked: his kit's, granted at its cooldown, paid in chakra.
function HubFight.technique(player,move,now,dir)
	local i=tonumber(string.match(move,"^Tech(%d)$"))
	local def=HubFight.kitDef(player)
	local spec=i and def and Rules.tech(def,i)
	if not spec then return false end
	-- (25/12) not learned yet: no more here than in a duel
	if Rules.isShut(player:GetAttribute("NinjaShut"),spec.id) then return false end
	local last=HubFight.last[player]
	if not last then last={};HubFight.last[player]=last end
	local pool=HubFight.pool(player,def,now)
	if Rules.chakraAt(pool,now,pool.max,pool.regen)<spec.cost then return false end
	if not Rules.grant(last,move,now,spec) then return false end
	Rules.spend(pool,now,pool.max,pool.regen,spec.cost)
	HubFight.showPool(player,pool,now)
	local character=player.Character
	character:SetAttribute("NinjaAct",move)
	character:SetAttribute("NinjaActSeq",(character:GetAttribute("NinjaActSeq") or 0)+1)
	local facing=HubFight.facing(dir)
	task.delay(spec.contact or .2,function()
		if not (player.Parent and player.Character==character and walking(player)) then return end
		if spec.kind=="self" then
			local root=character:FindFirstChild("HumanoidRootPart")
			if root then tell(root.Position,"tech",false,{element=spec.element,self=true}) end
			return
		end
		pcall(HubFight.land,player,character,move,workspace:GetServerTimeNow(),facing,spec)
	end)
	return true
end
-- Charging his chakra (Z held): it comes back Rules.CHARGE times faster.
-- (19/12, audit du code A5: « ChargeOn/ChargeOff passent avant Rules.grant et
-- n'ont aucune limite de débit ; chaque appel écrit des attributs répliqués »)
-- a change only (the same state again does nothing), at most CHARGE_RATE a
-- second (a bucket of CHARGE_BURST).
HubFight.CHARGE_RATE=10
HubFight.CHARGE_BURST=10
HubFight.chargeBuckets=setmetatable({},{__mode="k"})
-- (pure) Takes one from the bucket `b` ({tokens, at}) at `now`; whether it had one.
function HubFight.take(b,now,rate,burst)
	b.tokens=math.min(burst,(b.tokens or burst)+math.max(0,now-(b.at or now))*rate)
	b.at=now
	if b.tokens<1 then return false end
	b.tokens-=1
	return true
end
function HubFight.charge(player,on,now)
	local def=HubFight.kitDef(player)
	if not def then return false end
	local pool=HubFight.pool(player,def,now)
	if (pool.charging==true)==(on==true) then return true end
	local bucket=HubFight.chargeBuckets[player]
	if not bucket then bucket={};HubFight.chargeBuckets[player]=bucket end
	if on and not HubFight.take(bucket,now,HubFight.CHARGE_RATE,HubFight.CHARGE_BURST) then return false end
	Rules.chakraAt(pool,now,pool.max,pool.regen)
	pool.charging=on==true
	local character=player.Character
	if character then character:SetAttribute("NinjaCharging",if pool.charging then true else nil) end
	HubFight.showPool(player,pool,now)
	return true
end

-- A walker asks for `move` (the remote HubAct), turned `dir`.
function HubFight.act(player,move,now,dir,far)
	if type(move)~="string" then return false end
	local tech=string.match(move,"^Tech%d$")~=nil
	if not tech and move~="ChargeOn" and move~="ChargeOff" and move~="Folk" and not Rules.Moves[move] then return false end
	if move=="ChargeOff" then return HubFight.charge(player,false,now) end
	if move=="Folk" then return HubFight.defend(player,now) end
	if not walking(player) then return false end
	local intro=player:GetAttribute("NinjaIntro")
	if intro=="fight" or intro=="create" then return false end
	if move=="ChargeOn" then return HubFight.charge(player,true,now) end
	if tech then return HubFight.technique(player,move,now,dir) end
	local last=HubFight.last[player]
	if not last then last={};HubFight.last[player]=last end
	if not Rules.grant(last,move,now) then return false end
	local character=player.Character
	local spec=Rules.blow(move,HubFight.kitDef(player))
	character:SetAttribute("NinjaAct",move)
	character:SetAttribute("NinjaActSeq",(character:GetAttribute("NinjaActSeq") or 0)+1)
	if spec.contact then
		local facing=HubFight.facing(dir)
		task.delay(spec.contact,function()
			if player.Parent and player.Character==character and walking(player) then
				pcall(HubFight.land,player,character,move,workspace:GetServerTimeNow(),facing,nil,far)
			end
		end)
	end
	return true
end

function HubFight.start(matches)
	HubFight.matches=matches
	if Shared:FindFirstChild("HubAct") then return end
	local remote=Instance.new("RemoteEvent");remote.Name="HubAct";remote.Parent=Shared
	impactRemote=Instance.new("RemoteEvent");impactRemote.Name="HubImpact";impactRemote.Parent=Shared
	remote.OnServerEvent:Connect(function(player,move,dir,far)
		pcall(HubFight.act,player,move,workspace:GetServerTimeNow(),dir,far)
	end)
	Players.PlayerRemoving:Connect(function(player)
		HubFight.last[player]=nil
		HubFight.challenges[player.UserId]=nil
		HubFight.pools[player]=nil
		-- (19/12, audit du code P2) the challenges he made, the pauses he was in
		HubFight.forget(player.UserId,workspace:GetServerTimeNow())
	end)
	-- (19/12) his chakra on his screen as it comes back
	task.spawn(function()
		while true do
			task.wait(.25)
			local now=workspace:GetServerTimeNow()
			for player,pool in HubFight.pools do
				if player.Parent and (pool.value<pool.max or pool.charging) then pcall(HubFight.showPool,player,pool,now) end
				-- out of the street (a duel, a menu): no longer charging
				if pool.charging and not walking(player) then pcall(HubFight.charge,player,false,now) end
			end
		end
	end)
	-- the broken props come back once the street is calm again
	task.spawn(function()
		while true do
			task.wait(5)
			if ctx and ctx.world and os.clock()-HubFight.lastBreak>Rules.RESTORE then
				pcall(function()
					require(script.Parent.WorldReaction).restore(ctx)
					for _,d in ctx.match.folder:GetChildren() do d:Destroy() end
					ctx.world=nil
				end)
			end
		end
	end)
end

return HubFight
