-- The masters' path on the server (DEC-037, user 12/11 17 h 02-17 h 21):
-- each player's saved profile (Server/ProfileRepository: lease, fenced
-- writes; Server/ProfileSchema v2: the kits learned, the starter, the
-- selected kit, the mastery per kit, the purchase receipts), loaded when he
-- joins, saved every SaveInterval and when he leaves or the server closes.
--   * A new player picks one kit among the starters (Shared/Masters).
--   * A duel with an owned kit, decided, earns that kit mastery.
--   * A master teaches his kit once the player has enough mastery in a kit
--     linked to him: the player wins the master's duel (the prodigy, hard AI).
--   * A kit can be bought at once (a Developer Product per kit, configured in
--     Config.Progression.Products; granted once per receipt, saved before
--     Roblox is told it is granted). Never a random draw; ranked and
--     tournament budgets stay equal (DEC-024).
-- Practice (the tutorial and the training duel) takes any kit: a player
-- tries what he wants to learn.
-- Off while Config.Progression.Enabled is false: every kit is open, as in the
-- beta today. Persistence: Roblox's DataStore (the DEV store in Studio, the
-- live one only with Live=true); where the DataStore is not reachable (a
-- local place in Studio, the headless specs) an in-memory store for the
-- session, said once in the output.
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Config=require(Shared.Config)
local Masters=require(Shared.Masters)
local S=require(script.Parent.ProfileSchema)
local Repo=require(script.Parent.ProfileRepository)
local SkillBuilds=require(script.Parent.SkillBuilds)
local Shop=require(Shared.Shop)
local Daily=require(Shared.DailyQuests)
local Exam=require(Shared.Exam)
local Codes=require(Shared.Codes)
local Ranked=require(Shared.Ranked)
local Rivals=require(Shared.Rivals)
local Merit=require(Shared.Merit)
-- (21/11, DEC-047) the personalization looks: titles, auras, frames earned
local Style=require(Shared.CatalogStyle)
local NinjaTree=require(Shared.NinjaTree)
-- (26/11, passe 3, STORY-001) the Ōtsutsuki's tournament
local Story=require(Shared.Story)
-- (20/11) the leaderboards, when the server runs them (Server/Leaderboards)
local function boards()
	local ok,L=pcall(function() return require(script.Parent.Leaderboards).current end)
	return if ok then L else nil
end

local P={handles=setmetatable({},{__mode="k"}),states=setmetatable({},{__mode="k"}),boost=setmetatable({},{__mode="k"}),again=setmetatable({},{__mode="k"}),repo=nil}
P.LoadTries=7
-- The server's clock (UTC seconds; the suites set their own).
P.now=function() return os.time() end
-- (26/12, JOUEUR-004) A profile another server still holds: he is asked for it at once, looked for again every LoadRetry seconds,
-- and taken at the last try if he never answered (the server fell). Twelve seconds at most; it was eighty-seven on average.
P.LoadRetry=2

function P.config() return Config.Progression or {} end
-- On once Config says so AND the profiles' store is up (Server/Main starts it):
-- a server or a headless suite that never starts it keeps every kit open.
function P.enabled() return P.config().Enabled==true and (P.repo~=nil or P.offline==true) end
-- (18/12, JOUEUR-004) what his screen says of his profile (the player
-- attribute NinjaProfile, Client/ProfileNotice): nil when it saves.
local function tell(player,state)
	pcall(function() player:SetAttribute("NinjaProfile",state) end)
end
P.LoadAgain=3
-- (27/11, OUTILLEUR passe 3: « Profile id required » for Studio's test
-- players at two clients) Studio's local test players are Player1, Player2
-- with ids -1, -2 (never a live id): each has its own test profile.
function P.profileId(player)
	local id=tonumber(player.UserId) or 0
	if id<0 then return "dev_studio_"..tostring(-id) end
	return "u_"..tostring(player.UserId)
end

-- The store: the DataStore when Roblox gives it, else memory for this session.
-- (18/12, JOUEUR-004, audit du 17: « sans accès au stockage au démarrage, même
-- avec Live actif, le serveur utilise sa mémoire » — 400 Ryō gone with the
-- server) Memory only in Studio and the suites. On a live server whose store
-- does not answer, the session is `offline`: nothing is loaded nor earned,
-- nothing sold (P.processReceipt), the player is told (P.view state
-- "offline"), and the store is tried again every RetryStore seconds; when it
-- answers, the profiles are loaded and play counts again.
P.RetryStore=30
P.isStudio=function()
	local ok,studio=pcall(function() return game:GetService("RunService"):IsStudio() end)
	return ok and studio==true
end
local function openStore()
	local ok,ds=pcall(Repo.dataStore,{enabled=true,live=P.config().Live==true})
	if ok and ds then
		local probe=pcall(function() return ds:read("p_dev_probe") end)
		if probe then return ds end
	end
	return nil
end
P.openStore=openStore
function P.init(store)
	if P.repo then return P.repo end
	if not store then
		store=P.openStore()
		if not store then
			if not P.isStudio() and P.config().Live==true then
				warn("[NinjaDuel] progression: the DataStore does not answer: this server is offline (nothing earned or sold) until it does")
				P.offline=true
				return nil
			end
			print("[NinjaDuel] progression: no DataStore here, profiles kept in memory for this session")
			store=Repo.memoryStore()
		end
	end
	P.offline=nil
	P.repo=Repo.new(store)
	P.listen()
	return P.repo
end
-- (18/12) The offline server tries its store again; back, every player in it
-- is loaded (his session's play before that was not counted: he was told).
function P.retryStore()
	if not P.offline or P.repo then return false end
	local store=P.openStore()
	if not store then return false end
	P.init(store)
	for _,player in Players:GetPlayers() do
		if P.states[player]=="offline" then P.states[player]=nil;task.spawn(function() P.load(player);if P.onLoaded then pcall(P.onLoaded,player) end end) end
	end
	return true
end

-- (26/12, JOUEUR-004) The servers of the game ask each other for a profile (MessagingService, one topic a server, named after its
-- writer). The one who is asked lets go of it if the player reached the other server after him: a server that has lost him
-- cannot take him back from the one he is on.
P.since=setmetatable({},{__mode="k"})
P.messaging=function() return game:GetService("MessagingService") end
local function topicOf(owner) return "NinjaDuelProfile_"..tostring(owner) end
function P.askFor(holder,id,since)
	if not holder then return end
	task.spawn(function()
		local ok,err=pcall(function() P.messaging():PublishAsync(topicOf(holder),{id=id,since=since}) end)
		if not ok then warn("[NinjaDuel] progression: could not ask for "..id..": "..tostring(err)) end
	end)
end
function P.letGo(id,since)
	local h=P.repo and P.repo.handles[id]
	if not h or type(since)~="number" or (h.since or 0)>since then return false end
	for player,held in P.handles do if held==h then P.release(player);return true end end
	P.repo:close(h)
	return true
end
function P.listen()
	local repo=P.repo
	if not repo then return end
	task.spawn(function()
		local ok,err=pcall(function()
			P.messaging():SubscribeAsync(topicOf(repo.owner),function(message)
				local data=type(message)=="table" and message.Data
				if type(data)=="table" and type(data.id)=="string" then P.letGo(data.id,data.since) end
			end)
		end)
		if not ok and not P.isStudio() then warn("[NinjaDuel] progression: not reachable by the other servers: "..tostring(err)) end
	end)
end

-- Loads a player's profile (yields): a locked one (he just left another
-- server) is asked for, then taken.
function P.load(player)
	if P.states[player]=="ready" or P.states[player]=="loading" then return P.handles[player] end
	if not P.init() then P.states[player]="offline";tell(player,"offline");return nil end
	P.states[player]="loading"
	P.since[player]=P.since[player] or P.now()
	local h,why,holder
	for attempt=1,P.LoadTries do
		h,why,holder=P.repo:load(P.profileId(player),{since=P.since[player],steal=attempt==P.LoadTries})
		if h or why~="Session locked" or attempt==P.LoadTries then break end
		if attempt==1 then P.askFor(holder,P.profileId(player),P.since[player]) end
		task.wait(P.LoadRetry)
	end
	-- (18/12, JOUEUR-004: « lors d'un départ en plein chargement, le profil passe
	-- à prêt après le départ ») he left meanwhile: closed at once
	if h and (P.states[player]~="loading" or not player.Parent) then
		pcall(P.repo.close,P.repo,h)
		return nil
	end
	if not h then
		P.states[player]="failed"
		tell(player,"failed")
		warn("[NinjaDuel] progression: "..player.Name.."'s profile not loaded ("..tostring(why).."): the starters only for him until it loads")
		-- (18/12, JOUEUR-004: « permettre une nouvelle tentative ») tried again
		P.again[player]=(P.again[player] or 0)+1
		if P.again[player]<=P.LoadAgain then
			task.delay(P.RetryStore,function()
				if player.Parent and P.states[player]=="failed" then
					P.states[player]=nil
					if P.load(player) and P.onLoaded then pcall(P.onLoaded,player) end
				end
			end)
		end
		return nil
	end
	P.again[player]=nil
	tell(player,nil)
	P.handles[player]=h;P.states[player]="ready"
	pcall(P.storyMark,player)
	P.earnLooks(player)
	P.badges(player)
	-- (27/12) his wins and his best run, for whoever fought before those tables were kept
	local L,r=boards(),h.data.ranked
	if L and r and (r.wins or 0)>0 then L:submit("Wins",player,r.wins);L:best("Run",player,r.best or 0) end
	local pass=P.config().MasteryPass or 0
	if pass>0 then
		pcall(function() P.boost[player]=game:GetService("MarketplaceService"):UserOwnsGamePassAsync(player.UserId,pass) end)
	end
	-- (23/11, step 5) VIP
	if P.checkVip then task.spawn(P.checkVip,player) end
	return h
end
function P.ready(player) return P.states[player]=="ready" and P.handles[player]~=nil and not P.offline end

-- What the roster shows: learned kits, mastery, and for every master whether
-- he teaches now and what is missing.
-- A kit's mastery as his profile holds it now (nil: no profile).
function P.masteryOf(player,kit)
	local h=P.handles[player]
	local all=h and h.data and h.data.kits and h.data.kits.mastery
	return all and kit and (all[kit] or 0) or nil
end
-- The tournament's own build of a kit (Server/Tournament.defaultBuild), worked
-- out once per kit.
P.bests={}
function P.cupBest(kit)
	if P.bests[kit]==nil then
		local ok,nodes=pcall(function() return require(script.Parent.Tournament).defaultBuild(kit,nil) end)
		P.bests[kit]=if ok and type(nodes)=="table" and #nodes>0 then nodes else false
	end
	return P.bests[kit] or nil
end
-- The eight inspirations' challenges: {beaten={kit=true}, count, need=8,
-- order} (the order of the board: Shared/KitTexts.Order).
function P.challenges8(solo)
	local beaten,count={},0
	local order=require(Shared.KitTexts).Order
	for _,kit in order do
		if solo and solo.beaten and solo.beaten[kit] then beaten[kit]=true;count+=1 end
	end
	return {beaten=beaten,count=count,need=#order,order=table.clone(order)}
end
function P.view(player)
	if not P.enabled() then return nil end
	local state=P.states[player] or "none"
	local out={state=state,owned={},mastery={},masters={}}
	local h=P.handles[player]
	if state~="ready" or not h then
		-- (19/12, audit du code A3) a profile that could not load: the
		-- starters only (never a paid kit he may not own)
		if state=="failed" or state=="offline" then for _,id in Masters.Starters do out.owned[id]=true end end
		return out
	end
	local k=h.data.kits
	for id in k.owned do out.owned[id]=true end
	for id,m in k.mastery do out.mastery[id]=m end
	out.starter=k.starter;out.selected=k.selected;out.needStarter=k.starter==nil
	for id in Masters.Map do
		local ok,why,best=Masters.canLearn(k,id)
		-- `via`: the learned kit he fights the master's duel with.
		out.masters[id]={ready=ok,via=if ok then why else nil,missing=if ok then nil else why,best=best,product=(P.config().Products or {})[id]}
	end
	-- (DEC-038) Each learned kit's tree: its points, what is unlocked and
	-- what is active in its build (the nodes themselves are Shared/SkillTrees).
	out.trees={}
	for id in k.owned do
		if SkillBuilds.tree(id) then
			local r=h.data.fighters[id]
			local earned=math.max(r and r.earned or 0,Masters.points(k.mastery[id] or 0))
			local unlocked,active={},{}
			if r then
				for node in r.unlocked do table.insert(unlocked,node) end
				local nodes=S.selection(h.data,id)
				for _,node in nodes or {} do table.insert(active,node) end
			end
			out.trees[id]={points=earned,free=earned-(if r then S.spent(id,r) else 0),unlocked=unlocked,active=active,mastery=k.mastery[id] or 0,
				-- (23/12) the cup's best build of this kit, for its entry page (Client/CupEntry)
				best=P.cupBest(id)}
		end
	end
	-- (13/11) The wallet and the looks, for the shop and the HUD.
	out.ryo=h.data.wallet and h.data.wallet.ryo or 0
	out.style={owned=S.copy(h.data.style and h.data.style.owned or {}),equipped=S.copy(h.data.style and h.data.style.equipped or {})}
	out.boost=P.boost[player]==true
	-- (23/11, step 5, DEC-049) VIP owned (the shop's VIP card, Client/ShopPanel)
	local okV,vip=pcall(function() return player:GetAttribute("NinjaVIP") end)
	out.vip=okV and vip==true
	-- (19/11) a code's mastery ×2: the seconds it still runs (0: none)
	local codes=h.data.codes
	out.codeBoost=if codes then math.max(0,codes.boostUntil-P.now()) else 0
	-- (19/11, vague 2 DEV 5) the week's tournament: its hours, his best (Shared/Exam)
	out.exam=Exam.view(h.data.exam,P.now())
	-- (20/11, DEC-043) his rank and his merit (the DESIGN's emblems and auras)
	out.ranked=Ranked.view(h.data.ranked)
	-- (24/12, DEC-070) the ladder around him: the village's rivals (Shared/Rivals)
	out.ladder=Rivals.view(P.week(),h.data.rivals,h.data.ranked,player.DisplayName or player.Name)
	out.merit=Merit.view(h.data.merit)
	-- (21/11, DEC-045) the ninja's tree, for the DESIGN's NINJA tab
	out.ninja=NinjaTree.view(h.data.ninja,NinjaTree.points(h.data.kits.mastery))
	local okTitle,title=pcall(function() return player:GetAttribute("NinjaTitle") end)
	out.title=if okTitle and type(title)=="string" then title else nil
	-- (24/11, the CM's series § 3.4) the board of the eight in Konoha: the
	-- inspirations whose challenge he won, toward STUDENT OF THE EIGHT
	out.challenges8=P.challenges8(h.data.solo)
	-- (27/12) his best time over the roofs, in hundredths (0: none), for his own line of the table (Client/DuelTables)
	local roofs=h.data.solo and h.data.solo.rooftops
	out.race=roofs and roofs.best or 0
	-- (26/11, passe 3; 24/12, DEC-070) where he stands in the week's tournament
	out.story=P.storyOf(h.data,P.now())
	-- (19/12) the one who robbed him, where he hides (Server/Thieves)
	local okT,Thieves=pcall(require,script.Parent.Thieves)
	if okT and Thieves.view then
		local okH,hunt=pcall(Thieves.view,player)
		if okH then out.hunt=hunt end
	end
	return out
end
-- (19/11, plan § 2 « la séance » and DEV 6; OUTILLEUR in Studio: the result
-- showed the mastery and the Ryō, not what comes next) What a duel brings
-- closer, for the result screen (Matches: progress.ahead):
--   node: the cheapest node of the kit's tree he can take next (its tier open,
--     its requirements unlocked): id, name, cost, the free points, and the
--     mastery still missing for it (0: he can learn it now, at the tree);
--   tier: the next tier, when it is not open yet: its name and the mastery
--     that opens it;
--   inspirations: the kits whose inspiration this kit leads to, not learned
--     yet, with the mastery still missing (Masters.Need).
-- Pure: `data` is the profile (kits, fighters). nil for a kit not learned.
local TreeTiers=require(Shared.TreeTiers)
function P.aheadOf(data,kit)
	local k=data and data.kits
	if not (k and k.owned and k.owned[kit]) then return nil end
	local mastery=k.mastery and k.mastery[kit] or 0
	local out={kit=kit,mastery=mastery,inspirations={}}
	local tree=SkillBuilds.tree(kit)
	if tree then
		local r=data.fighters and data.fighters[kit] or S.fighter()
		local unlocked=r.unlocked or {}
		local earned=math.max(r.earned or 0,Masters.points(mastery))
		local spent=S.spent(kit,r)
		local best
		for _,node in tree.Nodes or tree do
			if type(node)=="table" and node.Id and not unlocked[node.Id] and mastery>=TreeTiers.need(node) then
				local ok=true
				for _,id in node.Requires or {} do if not unlocked[id] then ok=false end end
				if node.RequiresAny and #node.RequiresAny>0 then
					local any=false
					for _,id in node.RequiresAny do if unlocked[id] then any=true end end
					ok=ok and any
				end
				if ok and (not best or node.Cost<best.Cost) then best=node end
			end
		end
		if best then
			out.node={id=best.Id,name=best.Name,cost=best.Cost,free=earned-spent,
				mastery=math.max(0,(spent+best.Cost)*Masters.PointEvery-mastery)}
		end
		local open=TreeTiers.open(mastery)
		if TreeTiers.Need[open+1] then
			out.tier={name=TreeTiers.Names[open+1],need=TreeTiers.Need[open+1],mastery=TreeTiers.Need[open+1]-mastery}
		end
	end
	for id,rule in Masters.Map do
		if not k.owned[id] and table.find(rule.from,kit) then
			table.insert(out.inspirations,{kit=id,mastery=math.max(0,Masters.Need-mastery)})
		end
	end
	table.sort(out.inspirations,function(a,b) return a.kit<b.kit end)
	return out
end
-- (27/12, a tournament played whole, tests/VillageDuels) His Ryō now, for the end of a duel: the screen's own count was the one
-- of the street, so from the second duel in a row it told him he was further from a look than he was.
function P.purse(player):number?
	local h=P.handles[player]
	return h and h.data and h.data.wallet and h.data.wallet.ryo or nil
end
function P.ahead(player,kit)
	if not P.enabled() or not P.ready(player) then return nil end
	return P.aheadOf(P.handles[player].data,kit)
end
-- (DEC-038) The tree at the master's: buy a node with the kit's points (it
-- goes into the kit's build), or turn an unlocked node on or off.
function P.learnNode(player,kit,node)
	if not P.enabled() or not P.ready(player) then return false,"Profile not loaded" end
	local h=P.handles[player]
	-- Points owed by mastery earned before the trees existed.
	if h.data.kits.owned[kit] and SkillBuilds.tree(kit) then
		local r=h.data.fighters[kit]
		if not r or r.earned<Masters.points(h.data.kits.mastery[kit] or 0) then P.run(player,"syncPoints",{fighter=kit}) end
	end
	return P.run(player,"learnNode",{fighter=kit,node=node})
end
function P.setNode(player,kit,node,on) return P.run(player,"setNode",{fighter=kit,node=node,on=on==true}) end
-- The build a player's own kit fights with in a duel that counts or in
-- practice with a learned kit: his active nodes, the kit objects he has not
-- earned taken away (gated). nil: the prodigy's whole kit (the path is off,
-- the profile failed, the kit is not his, or it has no tree).
function P.kitSpec(player,kit)
	if not P.enabled() or not P.ready(player) or not SkillBuilds.tree(kit) then return nil end
	local h=P.handles[player]
	if not h.data.kits.owned[kit] then return nil end
	local nodes,unlocked=S.selection(h.data,kit)
	local set={}
	for _,id in nodes or {} do set[id]=true end
	return {nodes=nodes or {},unlocked=unlocked or set,gated=true,ninja=NinjaTree.def(h.data.ninja)}
end

-- (19/12, audit du code A4: « en Lost, c'est pour toute la session, et le
-- joueur n'est pas prévenu ») a profile whose lease was lost (another server
-- took it, or the store refused our writer) saves nothing any more: he is
-- told (NinjaProfile "lost") and his profile is loaded again from the store.
function P.checkLost()
	for player,h in table.clone(P.handles) do
		if h.state=="Lost" and player.Parent then
			warn("[NinjaDuel] progression: "..player.Name.."'s profile lease lost: loading it again")
			tell(player,"lost")
			P.handles[player]=nil;P.states[player]=nil
			if P.repo and P.repo.handles[h.id]==h then P.repo.handles[h.id]=nil end
			task.spawn(function()
				if P.load(player) and P.onLoaded then pcall(P.onLoaded,player) end
			end)
		end
	end
end

-- Whether a player may fight a duel that counts with this kit.
function P.owns(player,id)
	if not P.enabled() then return true end
	local state=P.states[player]
	-- (19/12, audit du code A3: « en état failed/offline, owns() renvoie vrai
	-- pour tous les kits, y compris payants », playable in PvP) a profile that
	-- could not load plays the starters only
	if state=="failed" or state=="offline" then return Masters.isStarter(id) end
	local h=P.handles[player]
	if state~="ready" or not h then return false end
	return h.data.kits.owned[id]==true
end

-- One profile command, in memory until the next save (Repo:pulse).
function P.run(player,kind,args)
	local h=P.handles[player]
	if not h then return false,"Profile not loaded" end
	local ok,result=P.repo:apply(h,h.data.sequence+1,kind,args)
	-- (23/11, step 4, DEC-048) every gain of a kit's mastery goes on that
	-- kit's board (Server/Leaderboards "Kit_<id>")
	if ok and kind=="gainMastery" and type(args)=="table" and type(args.fighter)=="string" then
		local L=boards()
		local m=h.data.kits and h.data.kits.mastery and h.data.kits.mastery[args.fighter]
		if L and type(m)=="number" then L:submit("Kit_"..args.fighter,player,m) end
	end
	-- (STORY-001) the chapter follows what the profile says, whatever changed it
	if ok and kind~="gainMastery" and kind~="earnRyo" and P.storyMark then pcall(P.storyMark,player) end
	return ok,result
end
function P.chooseStarter(player,id) return P.run(player,"chooseStarter",{fighter=id}) end
function P.select(player,id) return P.run(player,"selectKit",{fighter=id}) end
function P.learnFromMaster(player,id) return P.run(player,"learnKit",{fighter=id,via="master"}) end
-- The kit he fights with becomes the roster's pick next time (no command when
-- it already is, nor for a kit he does not own: practice).
function P.remember(player,id)
	if not P.enabled() or not P.ready(player) then return end
	local k=P.handles[player].data.kits
	if k.owned[id] and k.selected~=id then P.select(player,id) end
end

-- A decided duel: mastery for the kit fought with, when it is owned and the
-- duel counts (not practice, not a watched match, not an autopilot).
function P.duelEnded(player,s,won)
	if not P.enabled() or not P.ready(player) then return nil end
	if s.tutorial or s.spectate or s.autopilot or s.scripted or s.online or s.cupPilot then return nil end
	local id=s.playerId
	-- (24/11, the OUTILLEUR's new-player robot: « la victoire du premier duel
	-- ne donne ni n'affiche rien ») a kit he does not own yet (his first duels,
	-- with Lee's) earns no mastery, but the duel's Ryō counts all the same
	local owned=P.owns(player,id)
	-- (19/12, François: « Faut plafonner ») past the day's paid defeats
	-- (Shop.LossesPaid), a lost duel pays neither Ryō nor mastery; a rogue's
	-- fight pays its purse only, as before
	local h0=P.handles[player]
	local lossDay=os.date("!%Y-%m-%d")
	local capped=not won and not s.thug and not Shop.lossPays(h0 and h0.data.wallet,lossDay)
	local used=0
	for _ in (s.human and s.human.usedJutsu) or {} do used+=1 end
	local amount=if owned then Masters.duelGain({won=won,techniques=used,level=s.aiLevel or "easy"}) else 0
	-- (27/11, the OUTILLEUR's human robot: « une défaite contre un voyou donne
	-- 30 de maîtrise, comme un duel ») a rogue's fight is not a duel: won, half
	-- a duel's; lost, nothing
	amount=Masters.thugGain(amount,won,s.thug~=nil)
	if P.boosted(player) then amount=math.min(Masters.Gain.Max,amount*2) end
	if capped then amount=0 end
	local out=nil
	if amount>0 then
		local ok,result=P.run(player,"gainMastery",{fighter=id,amount=amount})
		if ok and type(result)=="table" then out=result;out.amount=amount end
	end
	-- (13/11, the shop) Ryō for the duel: the day's first win counts double,
	-- a master's duel won pays its own (Shared/Shop.Ryo).
	local h=P.handles[player]
	local today=os.date("!%Y-%m-%d")
	local first=won and h.data.wallet and h.data.wallet.winDay~=today
	-- (24/12, DEC-070) a rival beaten pays his rank's share on top (Shared/Ranked)
	local ryo=Shop.duelRyo({won=won,firstWinToday=first,master=s.masterTrial~=nil,ranked=s.rival and Ranked.rank(s.rival.rating).win or nil})
	-- (24/11, the OUTILLEUR: a racket lost paid +20 like any duel, the rogue's
	-- toll gone) a rogue's fight pays its purse only (Server/Thugs.ended)
	if s.thug then ryo=0;first=false end
	if capped then ryo=0 end
	if not won and not s.thug and not capped then P.run(player,"countLoss",{day=lossDay}) end
	if capped then out=out or {};out.lossCap=Shop.LossesPaid end
	if ryo>0 then
		local ok,result=P.run(player,"earnRyo",{amount=ryo,day=if first then today else nil})
		if ok and type(result)=="table" then
			out=out or {}
			out.ryo=ryo;out.ryoTotal=result.ryo;out.firstWin=first
		end
	end
	return P.counted(player,out,won,false)
end
-- A counted duel's other gains, on the result screen's table `out`: merit for a win
-- (20/11, DEC-043; `pvp`: against a player), and the looks earned on the way (21/11,
-- DEC-047: a title, an aura, a frame). (24/12, DEC-070: no quests of the day.)
function P.counted(player,out,won,pvp)
	if not P.enabled() or not P.ready(player) then return out end
	if won then
		local merit=P.merit(player,pvp==true)
		if merit then out=out or {};out.merit=merit end
	end
	local earned=P.earnLooks(player)
	if #earned>0 then out=out or {};out.earned=earned end
	return out
end
-- (21/11, DEC-047) The earned looks he now qualifies for (Shared/CatalogStyle:
-- titles, merit auras and frames), given; their names for the result screen.
function P.earnLooks(player)
	local names={}
	if not P.enabled() or not P.ready(player) then return names end
	local h=P.handles[player]
	for _,id in Style.earned(h.data,Shop.Items) do
		local ok=P.run(player,"earnItem",{item=id})
		local item=Shop.item(id)
		if ok and item then table.insert(names,item.name) end
	end
	if #names>0 then P.badges(player) end
	return names
end
-- (20/11, DEC-043) What everybody sees of him: NinjaRank (ACADEMY…KAGE),
-- NinjaRating, NinjaRun, NinjaAura (merit tier, 0 none), on his Player.
function P.badges(player)
	local h=P.handles[player]
	if not h then return end
	local ranked=Ranked.view(h.data.ranked)
	local tier=Merit.tier(h.data.merit and h.data.merit.points or 0)
	pcall(function()
		player:SetAttribute("NinjaRank",ranked.rank.name)
		player:SetAttribute("NinjaRating",ranked.rating)
		player:SetAttribute("NinjaRun",ranked.run) -- (27/12) won in a row, now: the players online (Server/Lobby)
		player:SetAttribute("NinjaAura",tier)
		-- (21/11, DEC-045) his chakra nature, for the infusions' effects
		-- (the ANIMATEUR's Infusion.<Nature>); nil: none chosen
		player:SetAttribute("NinjaNature",NinjaTree.nature(h.data.ninja or NinjaTree.new()))
		-- (21/11, DEC-047) the tree's Wall Runner in the village too (Client/HubMove)
		local ninja=NinjaTree.def(h.data.ninja or NinjaTree.new())
		player:SetAttribute("NinjaWallRun",ninja and ninja.WallRun or nil)
		-- (21/11, DEC-047) his personalization, read by every client: the
		-- title under his name, his chakra's colour, his face-cam frame, the
		-- aura he chose (a merit one he earned, or a shop one), his victory
		-- pose and emote (the ANIMATEUR's clips).
		local eq=(h.data.style and h.data.style.equipped) or {}
		local function worn(slot) local id=eq[slot];return (id and Shop.item(id)) or Shop.default(slot) end
		local title=worn("title")
		player:SetAttribute("NinjaChosenTitle",if title and not title.none then title.name else nil)
		P.showTitle(player)
		player:SetAttribute("NinjaChakra",Style.color(worn("chakra"),"Chakra"))
		local frame=worn("frame")
		player:SetAttribute("NinjaFrame",frame and frame.id)
		local aura=eq.aura and Shop.item(eq.aura)
		if aura and aura.tier then player:SetAttribute("NinjaAura",math.min(aura.tier,tier));player:SetAttribute("NinjaShopAura",nil)
		elseif aura and aura.id=="AuraNone" then player:SetAttribute("NinjaAura",0);player:SetAttribute("NinjaShopAura",nil)
		elseif aura then player:SetAttribute("NinjaAura",0);player:SetAttribute("NinjaShopAura",aura.id)
		else player:SetAttribute("NinjaShopAura",nil) end
		local victory,emote=worn("victory"),worn("emote")
		player:SetAttribute("NinjaVictory",victory and victory.id)
		player:SetAttribute("NinjaEmote",emote and emote.id)
	end)
end
-- (21/11, DEC-045) The ninja's tree: a node learned with the ninja points (all
-- the mastery earned), a learned node turned on or off. Between duels.
function P.ninjaLearn(player,node)
	if not P.enabled() or not P.ready(player) then return false,"Profile not loaded" end
	local ok,result=P.run(player,"ninjaLearn",{node=node})
	if ok then P.badges(player) end
	return ok,result
end
function P.ninjaSet(player,node,on)
	if not P.enabled() or not P.ready(player) then return false,"Profile not loaded" end
	local ok,result=P.run(player,"ninjaSet",{node=node,on=on==true})
	if ok then P.badges(player) end
	return ok,result
end
function P.rating(player)
	local h=P.handles[player]
	return if h and h.data.ranked then h.data.ranked.rating else Ranked.START
end
-- (20/11, DEC-043) A duel between two players, decided: both ratings move
-- (each against the other's rating before the duel). A player whose profile
-- is not loaded (left, Studio's test players) is skipped. Returns
-- {[player]=result} (Shared/Ranked.record).
function P.rankedDuel(winner,loser)
	if not P.enabled() then return {} end
	local wr,lr=P.rating(winner),P.rating(loser)
	local out={}
	for _,side in {{winner,lr,true},{loser,wr,false}} do
		local player,theirs,won=side[1],side[2],side[3]
		if player and P.ready(player) then
			local ok,result=P.run(player,"rankedResult",{opponent=theirs,won=won})
			if ok and type(result)=="table" then
				out[player]=result
				P.badges(player)
				local L=boards()
				if L then L:ranked(player,P.handles[player].data.ranked,won) end
			end
		end
	end
	return out
end
-- (24/12, DEC-070) The week the rivals' ladder and the tournament turn on
-- (Shared/Exam: from one Sunday's close to the next).
function P.week() return Exam.current(P.now()).key end
-- His ladder now (Shared/Rivals.ladder): the rows, his place, his record.
function P.ladder(player)
	local h=P.handles[player]
	local data=h and h.data
	local rows,at=Rivals.ladder(P.week(),data and data.rivals,P.rating(player),player.DisplayName or player.Name)
	return rows,at,data and data.rivals
end
-- A duel against a rival of the village, decided: both ratings move on his
-- ladder. Returns the ranked result (Shared/Ranked.record: before, after,
-- delta, rank, rankUp…, `purse` the rank's), with `rival` what the result
-- screen says of it: his place before and after, who he went past, who is
-- next. nil when the profile is not there.
function P.rivalDuel(player,id,won)
	if not P.enabled() or not P.ready(player) or not Rivals.of(id) then return nil end
	local was,placeBefore=P.ladder(player)
	local ok,result=P.run(player,"rivalResult",{id=id,week=P.week(),won=won==true})
	if not ok or type(result)~="table" then return nil end
	P.badges(player)
	local L=boards()
	if L then L:ranked(player,P.handles[player].data.ranked,won) end
	local rows,place,record=P.ladder(player)
	local nextRow,why=Rivals.next(rows,place,record)
	result.rival={id=id,before=placeBefore,place=place,of=#rows,
		passed=if won then Rivals.passed(was,placeBefore,rows,place) else {},
		next=nextRow and {id=nextRow.id,name=nextRow.name,kit=nextRow.kit,rating=nextRow.rating,why=why} or nil}
	-- (a rank's title comes with the rank)
	result.earned=P.earnLooks(player)
	return result
end
-- (20/11, DEC-043) A won duel the profile counts: merit (Shared/Merit).
function P.merit(player,pvp)
	if not P.enabled() or not P.ready(player) then return nil end
	local ok,result=P.run(player,"meritAdd",{pvp=pvp==true})
	if not ok or type(result)~="table" then return nil end
	if result.tierUp then P.badges(player) end
	local L=boards()
	if L then L:submit("Merit",player,result.points) end
	return result
end
-- Mastery ×2: the pass (bought), or a code's while it runs.
function P.boosted(player)
	if P.boost[player] then return true end
	local h=P.handles[player]
	local codes=h and h.data.codes
	return codes~=nil and codes.boostUntil>P.now()
end
-- (19/11) A code typed in the shop. ok, what it gave (Shared/Codes.thanks
-- says it) or why not.
function P.redeemCode(player,text)
	if not P.enabled() or not P.ready(player) then return false,"Profile not loaded" end
	local code=Codes.normalize(text)
	if not code then return false,"Code not found" end
	return P.run(player,"redeemCode",{code=code,now=P.now()})
end
-- (19/11, vague 2 DEV 5) An attempt at the week's exam (Server/WeeklyExam):
-- its score kept if it is the week's best. {week, best, improved, passed}.
function P.examResult(player,week,score,passed)
	if not P.enabled() or not P.ready(player) then return nil end
	local ok,result=P.run(player,"examResult",{week=week,score=score,passed=passed==true})
	return if ok and type(result)=="table" then result else nil
end
function P.examRecord(player)
	local h=P.handles[player]
	return h and h.data.exam
end
-- (26/11, passe 3, DEC-055; 24/12, DEC-070) The week's tournament (Shared/Story):
-- where he stands in it, worked out from the profile `data` at `now`.
function P.storyOf(data,now)
	if type(data)~="table" then return nil end
	local kits=data.kits or {}
	local exam=Exam.view(data.exam,now)
	return Story.of({
		intro=data.intro==true or kits.selected~=nil,
		starter=kits.starter or kits.selected,
		record=data.story,
		passed=exam and exam.passed==true,
		week=Exam.current(now).key,
	})
end
function P.story(player)
	local h=P.handles[player]
	return h and P.storyOf(h.data,P.now()) or nil
end
-- The week whose bracket he won last, for the title over his head (Server/WeeklyExam).
function P.cupWeek(player)
	local h=P.handles[player]
	return h and h.data and h.data.story and h.data.story.cupWeek or nil
end
-- What Konoha's HUD reads on the player: NinjaStoryNext (Story.nextString: "cup",
-- "final", "free"…), NinjaFinalOpen (the host fights him now), NinjaStoryScene (the
-- scene of bubbles not seen yet, or nil).
function P.storyMark(player)
	local v=P.story(player)
	if not v then return nil end
	local function set(name,value) if player:GetAttribute(name)~=value then player:SetAttribute(name,value) end end
	set("NinjaStoryNext",Story.nextString(v))
	set("NinjaFinalOpen",v.final.open==true)
	set("NinjaStoryScene",v.scene)
	return v
end
-- This week's bracket won (Server/Tournament): its host waits for him.
function P.storyExam(player)
	if not P.enabled() or not P.ready(player) then return nil end
	local ok,result=P.run(player,"storyExam",{week=Exam.current(P.now()).key})
	if ok and P.repo then pcall(P.repo.save,P.repo,P.handles[player]) end
	return if ok then result else nil
end
-- The host's duel decided (Server/Matches): his purse the first time in the week.
function P.storyFinal(player,won)
	if not P.enabled() or not P.ready(player) then return nil end
	local ok,result=P.run(player,"storyFinal",{week=Exam.current(P.now()).key,won=won==true})
	if ok and won and type(result)=="table" then result.earned=P.earnLooks(player) end
	if ok and won and P.repo then pcall(P.repo.save,P.repo,P.handles[player]) end
	return if ok then result else nil
end
-- A scene of bubbles seen or skipped (the client, Matches' StorySeen).
function P.storySeen(player,scene)
	if not P.enabled() or not P.ready(player) then return nil end
	local v=P.story(player)
	if not v or v.scene~=scene then return nil end
	local ok,result=P.run(player,"storySeen",{scene=scene})
	return if ok then result else nil
end
-- (DEC-040) Mastery and Ryō for the kit `kit`: `amount` of mastery (the
-- boost doubles it) and `ryo`. The result screen's table, or nil.
local function reward(player,kit,amount,ryo,day)
	if P.boosted(player) then amount*=2 end
	local out=nil
	if amount>0 then
		local ok,result=P.run(player,"gainMastery",{fighter=kit,amount=amount})
		if ok and type(result)=="table" then out=result;out.amount=amount end
	end
	if ryo>0 then
		local ok,result=P.run(player,"earnRyo",{amount=ryo,day=day})
		if ok and type(result)=="table" then
			out=out or {}
			out.ryo=ryo;out.ryoTotal=result.ryo;out.firstWin=day~=nil
		end
	end
	return out
end
-- (22/11, the CM: « NinjaTitle sert à la fois au titre de l'Examen et au titre
-- choisi ; l'un efface l'autre ») One line under his name: the title he chose
-- in the shop (NinjaChosenTitle), else the week's exam's (NinjaExamTitle,
-- Server/WeeklyExam).
function P.showTitle(player)
	local ok=pcall(function()
		local title=player:GetAttribute("NinjaChosenTitle") or player:GetAttribute("NinjaExamTitle")
		if player:GetAttribute("NinjaTitle")~=title then player:SetAttribute("NinjaTitle",title) end
	end)
	return ok
end
-- (21/11, étape 3 DEV 4, DEC-047) A thing done alone in Konoha (Shared/Solo):
-- recorded on the profile, its mastery (within the day's share) given to the
-- kit he has chosen when he owns it; a race's best time on the board. Returns
-- the table the client shows (Solo.record's, with `amount` and `kit`), or nil.
function P.solo(player,kind,args)
	if not P.enabled() or not P.ready(player) then return nil end
	local Solo=require(Shared.Solo)
	local ok,result=P.run(player,"soloRecord",{day=Daily.day(P.now()),kind=kind,time=args and args.time,won=args and args.won==true,kit=args and args.kit,feat=args and args.feat})
	if not ok or type(result)~="table" then return nil end
	local kits=P.handles[player].data.kits
	local kit=kits.selected
	if result.paid>0 and kit and kits.owned[kit] then
		local amount=result.paid
		if P.boosted(player) then amount=math.min(Solo.DayCap,amount*2) end
		local gained,out=P.run(player,"gainMastery",{fighter=kit,amount=amount})
		if gained and type(out)=="table" then result.amount=amount;result.kit=kit;result.mastery=out.mastery end
	end
	if kind=="race" and result.improved then
		local L=boards()
		if L then L:submit("Rooftops",player,result.best) end
	end
	local earned=P.earnLooks(player)
	if #earned>0 then result.earned=earned end
	return result
end
-- (DEC-040, user 14/11: « t'es censé la gagner en affrontant des gens ») A
-- duel against another player, decided: mastery for the kit he fought with
-- when he has learned it (twice a duel against the AI), and a duel's Ryō.
-- (24/12) `theirs`: the other player's rating, whose rank pays its share of a win.
function P.versusEnded(player,kit,won,techniques,theirs)
	if not P.enabled() or not P.ready(player) or not P.owns(player,kit) then return nil end
	local h=P.handles[player]
	local today=os.date("!%Y-%m-%d")
	local first=won and h.data.wallet and h.data.wallet.winDay~=today
	local amount=Masters.versusGain({won=won,techniques=techniques})
	local ryo=Shop.duelRyo({won=won,firstWinToday=first,ranked=if theirs then Ranked.rank(theirs).win else nil})
	-- (19/12) the day's paid defeats count against a player too (Shop.LossesPaid)
	local capped=not won and not Shop.lossPays(h.data.wallet,today)
	if capped then amount=0;ryo=0 elseif not won then P.run(player,"countLoss",{day=today}) end
	local out=reward(player,kit,amount,ryo,if first then today else nil)
	if capped then out=out or {};out.lossCap=Shop.LossesPaid end
	return P.counted(player,out,won,true)
end
-- (DEC-040) The tournament's end for him: the champion's kit gets its bonus
-- and the champion's Ryō; a lost final, the finalist's.
function P.cupEnded(player,kit,champion)
	if not P.enabled() or not P.ready(player) or not P.owns(player,kit) then return nil end
	local amount=if champion then Masters.Gain.Champion else Masters.Gain.Finalist
	local ryo=if champion then Shop.Ryo.Champion else Shop.Ryo.Finalist
	return reward(player,kit,amount,ryo,nil)
end
-- (13/11) The shop between duels: a look for Ryō, a look worn.
-- (21/11, DEC-047) what he wears beyond the outfit shows at once (badges)
function P.buyItem(player,item)
	local ok,result=P.run(player,"buyItem",{item=item})
	if ok then P.badges(player) end
	return ok,result
end
function P.equipItem(player,item)
	local ok,result=P.run(player,"equipItem",{item=item})
	if ok then P.badges(player) end
	return ok,result
end
-- The looks the player's own ninja wears in a duel (each slot: the one he
-- chose, else the base one). nil when the path is off.
function P.looks(player)
	if not P.enabled() or not P.ready(player) then return nil end
	local h=P.handles[player]
	local out={}
	for _,slot in Shop.SlotOrder do
		local id=h.data.style and h.data.style.equipped[slot]
		local item=id and Shop.item(id) or Shop.default(slot)
		if item and not item.none then out[slot]=item.id end
	end
	return out
end
-- The Roblox ids the shop sells with (Config.Shop), by what they grant.
function P.shopConfig() return Config.Shop or {} end
function P.productFor(productId)
	for kit,product in P.config().Products or {} do if product==productId then return "kit",kit end end
	for item,product in P.shopConfig().Products or {} do if product==productId then return "item",item end end
	for _,pack in P.shopConfig().RyoPacks or {} do if pack.product==productId then return "ryo",pack.amount end end
	-- (23/11, step 5, DEC-049) a bundle of looks: its list
	for _,bundle in P.shopConfig().Bundles or {} do if bundle.product==productId and bundle.product~=0 then return "bundle",bundle.items end end
	return nil
end

-- A kit bought (MarketplaceService.ProcessReceipt): granted once per receipt,
-- and Roblox is told it is granted only once the profile is saved.
function P.processReceipt(info)
	local Decision=Enum.ProductPurchaseDecision
	local what,value=P.productFor(info.ProductId)
	if not what then return Decision.NotProcessedYet end
	-- (13/11) A look or a pack of Ryō: granted once per receipt, saved first.
	if what~="kit" then
		local player=Players:GetPlayerByUserId(info.PlayerId)
		local h=player and P.handles[player]
		if not h then return Decision.NotProcessedYet end
		local receipt=string.gsub(tostring(info.PurchaseId),"[^%w_.:%-]","")
		if not table.find(h.data.kits.receipts,receipt) then
			local ok
			if what=="item" then ok=P.run(player,"grantItem",{item=value,receipt=receipt})
			elseif what=="bundle" then ok=P.run(player,"grantItems",{items=value,receipt=receipt})
			else ok=P.run(player,"grantRyo",{amount=value,receipt=receipt}) end
			if not ok then return Decision.NotProcessedYet end
		end
		local saved=P.repo:save(h)
		if saved and P.onLoaded then task.spawn(pcall,P.onLoaded,player) end
		return if saved then Decision.PurchaseGranted else Decision.NotProcessedYet
	end
	local kit=value
	local player=Players:GetPlayerByUserId(info.PlayerId)
	local h=player and P.handles[player]
	if not h then return Decision.NotProcessedYet end
	local receipt=string.gsub(tostring(info.PurchaseId),"[^%w_.:%-]","")
	if table.find(h.data.kits.receipts,receipt) then
		-- Granted before (the save went through, Roblox did not hear back).
		local saved=P.repo:save(h)
		return if saved then Decision.PurchaseGranted else Decision.NotProcessedYet
	end
	local ok=P.run(player,"learnKit",{fighter=kit,via="purchase",receipt=receipt})
	if not ok then return Decision.NotProcessedYet end
	local saved=P.repo:save(h)
	-- (Beta loop) the roster shows the kit bought without a return trip.
	if saved and P.onLoaded then task.spawn(pcall,P.onLoaded,player) end
	return if saved then Decision.PurchaseGranted else Decision.NotProcessedYet
end

function P.release(player)
	local h=P.handles[player]
	P.handles[player]=nil;P.states[player]=nil;P.boost[player]=nil
	if h and P.repo then
		-- (18/12, JOUEUR-004) right after a save in flight, never left locked
		local ok,why=P.repo:close(h)
		if not ok then warn("[NinjaDuel] progression: "..player.Name.."'s profile not saved on leaving ("..tostring(why).."): retried") end
	end
end

-- The live hooks (Server/Main): load on join (then `onLoaded(player)`),
-- release on leave, save every 10 s check, everything on shutdown, receipts.
function P.start(onLoaded)
	if P.config().Enabled~=true or P.started then return end
	P.started=true
	P.onLoaded=onLoaded
	P.init()
	local function join(player)
		task.spawn(function()
			P.load(player)
			if onLoaded then pcall(onLoaded,player) end
		end)
	end
	Players.PlayerAdded:Connect(join)
	for _,player in Players:GetPlayers() do join(player) end
	-- (18/12, JOUEUR-004, audit du 17: the profile closed before the forfeit was
	-- recorded) after every other leaving handler (Matches:remove, Online's
	-- forfeit and its ranked result)
	Players.PlayerRemoving:Connect(function(player) task.defer(P.release,player) end)
	task.spawn(function()
		local sinceRetry=0
		while true do
			task.wait(10)
			if P.repo then
				local failures=P.repo:pulse()
				for id,why in failures do warn("[NinjaDuel] progression: save "..id..": "..tostring(why)) end
				pcall(P.checkLost)
			end
			sinceRetry+=10
			if P.offline and sinceRetry>=P.RetryStore then sinceRetry=0;pcall(P.retryStore) end
		end
	end)
	game:BindToClose(function() if P.repo then P.repo:closeAll() end end)
	-- (13/11) Kits, looks and Ryō packs: one receipt handler for them all.
	game:GetService("MarketplaceService").ProcessReceipt=P.processReceipt
	-- (23/11, step 5, DEC-049) the passes bought in the game count at once
	pcall(function()
		game:GetService("MarketplaceService").PromptGamePassPurchaseFinished:Connect(function(player,pass,bought)
			if bought then P.passBought(player,pass) end
		end)
	end)
end

-- (23/11, step 5, DEC-049) VIP (Config.Shop.Passes.VIP): looks only, never
-- power. The player's attribute NinjaVIP: the gold name and the VIP tag
-- (Client/HubPlayers, DESIGN), the cape in Konoha (ANIMATEUR). Checked on
-- join (P.load) and when bought in the game.
function P.vipPass() return (P.shopConfig().Passes or {}).VIP or 0 end
-- (23/11, the ANIMATEUR's CapeVIP) VIP: the mark everybody sees, the profile
-- told once, and the looks it gives (earned="vip") given now.
-- (26/11, DEC-054) Whether he still has his first steps to take (the forest,
-- Server/Forest): a profile that never did them, and never chose a kit
-- either (the players from before the forest keep their village). No
-- profile (Progression off, a failed load): no forest.
function P.needsIntro(player)
	local h=P.handles[player]
	if not h then return false end
	local d=h.data
	return d.intro~=true and not (d.kits and d.kits.selected~=nil)
end
function P.introDone(player)
	local h=P.handles[player]
	if not h or h.data.intro==true then return false end
	local ok=P.run(player,"introDone",{})
	if ok and P.repo then pcall(P.repo.save,P.repo,h) end
	return ok==true
end
-- (26/11, DESIGN passe 2) The gate's creation (Server/Forest, "Create"): what
-- the card sent, kept to what the gate gives (anything else is left as it
-- is, so a stale or forged pick never keeps him outside), in one command with
-- his way in (ProfileSchema create), saved at once.
function P.createPicks(picks)
	local out={}
	if type(picks)~="table" then return out end
	local function item(id) return if type(id)=="string" and #id<=40 then Shop.item(id) else nil end
	for _,slot in {"top","bottom","feet","headband"} do
		local it=item(picks[slot])
		if it and it.slot==slot and it.base and not it.hidden then out[slot]=it.id end
	end
	if picks.hair=="" then out.hair=""
	else
		local it=item(picks.hair)
		if it and it.slot=="hair" and it.ryo and not it.hidden then out.hair=it.id end
	end
	local c=item(picks.hairColor)
	if c and c.slot=="hairColor" and (c.base or c.ryo) and not c.hidden then out.hairColor=c.id end
	return out
end
function P.create(player,picks)
	local h=P.handles[player]
	if not h then return false end
	-- (18/12) made before (a card sent twice): done
	if h.data.intro==true then return true end
	local ok=P.run(player,"create",P.createPicks(picks))
	if ok then
		pcall(P.badges,player)
		if P.repo then pcall(P.repo.save,P.repo,h) end
	end
	return ok==true
end
function P.grantVip(player)
	player:SetAttribute("NinjaVIP",true)
	local h=P.handles[player]
	if not h then return end
	if h.data.vip~=true then P.run(player,"setVip",{}) end
	P.earnLooks(player)
end
function P.passBought(player,pass)
	if pass==0 then return end
	if pass==P.vipPass() then P.grantVip(player) end
	if pass==(P.config().MasteryPass or 0) then P.boost[player]=true end
end
function P.checkVip(player)
	local pass=P.vipPass()
	if pass==0 then return end
	local ok,owns=pcall(function() return game:GetService("MarketplaceService"):UserOwnsGamePassAsync(player.UserId,pass) end)
	if ok and owns then P.grantVip(player) end
end

return P
