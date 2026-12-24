-- (19/12, François: « il faut aussi qu'on puisse se faire racketter, qu'on
-- perde vraiment de l'argent. Qu'on puisse se prendre des attaques, on n'a
-- rien pu y faire. Et qu'on aille chercher le bandit qui nous a fait ça »)
-- The thieves of Konoha, and the walker who goes after them.
--
-- THE SNATCH. A walker of the village (not in the forest, not a newcomer who
-- has not chosen his inspiration) with a purse worth it is, now and then, the
-- mark of a thief: he leaps at him from behind (from a roof when there is one),
-- lands, swings, the walker goes down (Client/HubMove: "Robbed", nothing he can
-- do), a share of his purse is gone, and the thief leaps off over the roofs.
--   SNATCH_FIRST s walking the village before the first; SNATCH_GAP s between
--   two on the same walker; then SNATCH_CHANCE a second.
--   The thief: a rogue's statue (Server/Thugs.figure), drawn by every client in
--   the rogue's look (Client/KonohaRogueFX, the attributes NinjaSnatch*: the
--   ANIMATEUR's Rogue.Ambush, Rogue.Heavy, then Parkour.Leap).
--
-- THE HUNT. Whoever took Ryō off a walker (this snatch; a rogue's toll paid or
-- his fight lost, Server/Thugs) hides with it at one of the village's street
-- places, far from where he struck, for HUNT_TIME s. The walker sees where (his
-- goal, the map: Progression.view's `hunt`); the rogues leave him alone the
-- while. Close to the one he hunts (STOP), the fight starts, a street duel at
-- that place (Matches:thugFight {hunt}): won, his Ryō back and a bounty; lost,
-- the thief keeps it and hides somewhere else. One hunt at a time.
local HubMap=require(game:GetService("ReplicatedStorage").NinjaDuel.HubMap)
local Thieves={}
Thieves.HUNT_TIME=600
Thieves.STOP=12
-- studs (base x the village's scale): a hideout at least this far from where he struck, when one is
Thieves.FAR=108*HubMap.Scale
Thieves.LEVEL="easy"
Thieves.BOUNTY=20        -- on top of his Ryō back: a share of it, at least this
Thieves.BOUNTY_SHARE=.5
Thieves.BOUNTY_MAX=150
Thieves.SNATCH_MIN=40    -- a purse worth a snatch
Thieves.SNATCH_FLOOR=30
Thieves.SNATCH_SHARE=.2
Thieves.SNATCH_MAX=250
-- (23/12, the playtest: robbed five times in two hours, once with the duels
-- board open, once on leaving a duel) rarer, only on the move, never within
-- CALM s of a duel nor while a screen of his is open
Thieves.SNATCH_FIRST=300
Thieves.SNATCH_GAP=900
Thieves.CALM=75
Thieves.MOVING=8           -- studs a second, across
Thieves.SNATCH_CHANCE=1/90
-- the snatch's beats (s), on the ANIMATEUR's clips: the drop lands at
-- Rogue.Ambush's `land` marker, the blow is Rogue.Heavy (contact at .27)
Thieves.DROP=.84
Thieves.CONTACT=.27
Thieves.HIT=.67
Thieves.FLEE=.8
Thieves.FROM_BACK=4      -- studs behind the walker he leaps from
Thieves.FROM_SIDE=16     -- and to his side (20/12, Studio: from straight behind, his leap went through the camera)
Thieves.LAND_BACK=1.5    -- studs behind the walker he lands
-- (20/12, DEV in Studio, NATIVE_STUDIO: landing 3 studs straight behind him,
-- the thief fell between the camera and the walker and filled the screen)
-- beside him, a little behind: in sight, his blow seen
Thieves.LAND_SIDE=3.5
-- (24/12, read by the CM: the landing was set as he leapt, at a walk the mark
-- was twenty studs further when the blow came) he lands beside where the mark
-- is by then: his place, and his speed for the time left before the blow (LAG:
-- a walker's place reaches the server a little late)
Thieves.LAG=.1
-- (24/12, the CM while filming: « YOU FOUND ME?! » and the duel's curtain left
-- together, the line was never read) the time to read it
Thieves.FOUND=1.2
Thieves.FLEE_DIST=42
Thieves.FLEE_UP=14
Thieves.LINE_SNATCH="THANKS FOR THE RYŌ!"
Thieves.LINE_BROKE="BROKE?! TCH."
Thieves.LINE_HIDE="WANTED"
Thieves.WORDS={
	won={"FINE! TAKE YOUR RYŌ!","YOU HIT HARDER THAN YOU LOOK…","NEXT TIME I PICK SOMEONE ELSE."},
	lost={"STILL MINE!","CATCH ME AGAIN, IF YOU CAN.","THANKS FOR THE SECOND TIP."},
}

-- ------------------------------------------------------------------ pure
local function share(ryo,floor,part,ceiling)
	local r=math.max(0,math.floor(ryo or 0))
	return math.min(r,math.clamp(math.floor(r*part),floor,ceiling))
end
-- What a snatch takes from a purse.
function Thieves.take(ryo) return share(ryo,Thieves.SNATCH_FLOOR,Thieves.SNATCH_SHARE,Thieves.SNATCH_MAX) end
-- The bounty on top of what he gets back.
function Thieves.bounty(ryo)
	local r=math.max(0,math.floor(ryo or 0))
	if r<=0 then return 0 end
	return math.clamp(math.floor(r*Thieves.BOUNTY_SHARE),Thieves.BOUNTY,Thieves.BOUNTY_MAX)
end
-- Whether a walker may be snatched now: w = {ryo, walked, last, now, busy}
-- (busy: hunting, being robbed, racked, a newcomer, out of the village),
-- `still` (he does not move), `calm` (left alone until then: a duel just ended).
function Thieves.mayRob(w)
	if w.busy or w.still or (w.calm and w.now<w.calm) then return false end
	if (w.ryo or 0)<Thieves.SNATCH_MIN then return false end
	if (w.walked or 0)<Thieves.SNATCH_FIRST then return false end
	return w.last==nil or w.now-w.last>=Thieves.SNATCH_GAP
end
-- The snatch's path from the walker's place and look: where the thief leaps
-- from (before a roof is found), where he lands, where he flees to.
function Thieves.path(at,look)
	local flat=Vector3.new(look.X,0,look.Z)
	if flat.Magnitude<.01 then flat=Vector3.new(0,0,1) end
	flat=flat.Unit
	local side=Vector3.new(-flat.Z,0,flat.X)
	return {
		from=at-flat*Thieves.FROM_BACK+side*Thieves.FROM_SIDE,
		landing=at-flat*Thieves.LAND_BACK+side*Thieves.LAND_SIDE,
		away=at-flat*Thieves.LAND_BACK+side*Thieves.FLEE_DIST+Vector3.new(0,Thieves.FLEE_UP,0),
	}
end
-- Where a walker at `at`, moving at `velocity`, is when the blow lands, `left`
-- seconds from now (on the flat: a jump of his does not lift the thief).
function Thieves.ahead(at,velocity,left)
	local v=velocity or Vector3.zero
	return at+Vector3.new(v.X,0,v.Z)*(math.max(0,left or 0)+Thieves.LAG)
end
-- Where the thief hides: a street place (HubMap.Streets) not `taken`, at
-- least `far` studs from `from` (relative to Origin) when one is; `pick(n)`
-- chooses among them (1..n).
function Thieves.hideout(streets,from,taken,far,pick)
	local free,away={},{}
	for _,street in streets or {} do
		if not (taken and taken[street.key]) and not street.far and not street.up then
			table.insert(free,street)
			if not from or (Vector3.new(street.at.X,0,street.at.Z)-Vector3.new(from.X,0,from.Z)).Magnitude>=far then table.insert(away,street) end
		end
	end
	local list=if #away>0 then away else free
	if #list==0 then return nil end
	table.sort(list,function(a,b) return a.key<b.key end)
	local i=pick and pick(#list) or 1
	return list[math.clamp(i,1,#list)]
end
-- What his view says of the hunt (Progression.view's `hunt`; Shared/MastersView.goal,
-- Client/MiniMap.goalSpot): nil when he hunts nobody.
function Thieves.describe(hunt,now)
	if type(hunt)~="table" then return nil end
	return {name=hunt.name,ryo=hunt.ryo,bounty=Thieves.bounty(hunt.ryo),place=hunt.place,
		at=hunt.at and {hunt.at.X,hunt.at.Z} or nil,left=math.max(0,math.floor((hunt.untilAt or now)-now)),fighting=hunt.fighting==true}
end
function Thieves.lastWord(won)
	local list=if won then Thieves.WORDS.won else Thieves.WORDS.lost
	return list[math.random(1,#list)]
end

-- ------------------------------------------------------------------ the game
Thieves.hunts={}         -- player -> {name, kit, ryo, key, place, at, untilAt, entry, fighting, retry}
Thieves.snatching={}     -- player -> {entry, path, paid, at}
Thieves.walked={}        -- player -> seconds walked in the village
Thieves.last={}          -- player -> os.clock() of his last snatch
Thieves.calm={}          -- player -> left alone until then (a duel, a screen)
-- A line on his screen (the village's notices, Client/HubClient:say).
function Thieves.tell(player,text)
	local m=Thieves.matches
	local s=m and m.sessions and m.sessions[player]
	if s and s.phase=="Selection" and m.send then pcall(function() m:send(player,{phase="Selection",epoch=s.epoch,notice=text}) end) end
end
Thieves.holder=nil
Thieves.portraits=nil
Thieves.matches=nil
Thieves.walking=function() return false end
Thieves.roll=function() return math.random() end
Thieves.now=function() return os.clock() end

local function map() return HubMap end
local function Thugs() return require(script.Parent.Thugs) end
local function Progression() return require(script.Parent.Progression) end
local function ryoOf(player)
	local P=Progression()
	local h=P.handles and P.handles[player]
	return h and h.data and h.data.wallet and h.data.wallet.ryo or 0
end
local function rootOf(player)
	local c=player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function refresh(player)
	if Thieves.matches and Thieves.matches.kitsLoaded then pcall(Thieves.matches.kitsLoaded,Thieves.matches,player) end
end
-- His line in the game's manga bubble over his head (Client/SayBubble).
local function say(model,line)
	pcall(function()
		model:SetAttribute("NinjaSay",line)
		model:SetAttribute("NinjaSayAt",(model:GetAttribute("NinjaSayAt") or 0)+1)
	end)
	pcall(function() game:GetService("CollectionService"):AddTag(model,"NinjaSay") end)
end
local function drop(entry)
	if entry and entry.model then pcall(function() entry.model:Destroy() end) end
end

function Thieves.hunting(player) return Thieves.hunts[player]~=nil or Thieves.snatching[player]~=nil end
-- The names worn by the thieves (Server/Thugs.namesUsed).
function Thieves.names()
	local used={}
	for _,h in Thieves.hunts do if h.name then used[h.name]=true end end
	for _,s in Thieves.snatching do if s.entry and s.entry.name then used[s.entry.name]=true end end
	return used
end
-- His view's `hunt` (Progression.view).
function Thieves.view(player,now)
	return Thieves.describe(Thieves.hunts[player],now or Thieves.now())
end

-- He hides at a street place, with the walker's Ryō.
function Thieves.hide(player,hunt,from)
	local M=map()
	local taken={}
	for key in Thugs().live do taken[key]=true end
	for other,h in Thieves.hunts do if other~=player and h.key then taken[h.key]=true end end
	if hunt.key then taken[hunt.key]=true end
	-- (24/12) nor where a rival or a challenger waits (Server/SoloPlay)
	pcall(function() for key in Thieves.matches.solo:standing() do taken[key]=true end end)
	local street=Thieves.hideout(M.Streets,from,taken,Thieves.FAR,function(n) return math.random(1,n) end)
	if not street then return false end
	hunt.key,hunt.place,hunt.at=street.key,street.place,street.at
	drop(hunt.entry)
	hunt.entry=nil
	if Thieves.holder and Thieves.holder.Parent then
		local entry=Thugs().figure(Thieves.holder,hunt.kit,Thieves.portraits,Thugs().standAt(street),"Wanted_"..tostring(player.UserId),hunt.name,Thieves.LINE_HIDE)
		if entry then
			Thugs().settle(entry,Thieves.holder)
			entry.model:SetAttribute("NinjaWanted",player.UserId)
			hunt.entry=entry
		end
	end
	return true
end
-- Wanted by this walker: `who` = {name, kit, ryo, from (a street key or a
-- world position)}. Replaces the hunt he had.
function Thieves.wanted(player,who,now)
	if not player or not who or (who.ryo or 0)<=0 then return nil end
	now=now or Thieves.now()
	local old=Thieves.hunts[player]
	if old then drop(old.entry) end
	local M=map()
	local from=nil
	if typeof(who.from)=="Vector3" then from=who.from-M.Origin
	elseif type(who.from)=="string" then
		for _,street in M.Streets do if street.key==who.from then from=street.at end end
	end
	local hunt={name=who.name or Thugs().NAME,kit=who.kit or "Leaf",ryo=math.floor(who.ryo),untilAt=now+Thieves.HUNT_TIME,
		key=if type(who.from)=="string" then who.from else nil}
	Thieves.hunts[player]=hunt
	Thieves.hide(player,hunt,from)
	refresh(player)
	return hunt
end
-- The hunt over (got back, gone, he left).
function Thieves.clear(player)
	local hunt=Thieves.hunts[player]
	Thieves.hunts[player]=nil
	if hunt then drop(hunt.entry) end
	refresh(player)
end
-- Found: the street duel where he hides.
function Thieves.confront(player,now)
	local hunt=Thieves.hunts[player]
	local matches=Thieves.matches
	if not hunt or hunt.fighting or not matches or not matches.thugFight then return false end
	hunt.found=nil
	if matches:thugFight(player,hunt.kit,hunt.key,Thieves.LEVEL,{name=hunt.name,hunt=true}) then
		hunt.fighting=true
		drop(hunt.entry);hunt.entry=nil
		return true
	end
	hunt.retry=(now or Thieves.now())+2
	return false
end
-- He sees the walker coming: he turns to him and says so; FOUND seconds later,
-- the duel (if the walker is still free: a page he opened, it waits).
function Thieves.spot(player)
	local hunt=Thieves.hunts[player]
	if not hunt or hunt.fighting or hunt.found or not hunt.entry then return false end
	hunt.found=true
	local entry,root=hunt.entry,rootOf(player)
	say(entry.model,"YOU FOUND ME?!")
	if root then
		pcall(function()
			local at=entry.root.Position
			local look=Vector3.new(root.Position.X,at.Y,root.Position.Z)
			if (look-at).Magnitude>.5 then entry.model:PivotTo(CFrame.lookAt(at,look)*(entry.root.CFrame:Inverse()*entry.model:GetPivot())) end
		end)
	end
	task.delay(Thieves.FOUND,function()
		if Thieves.hunts[player]~=hunt or hunt.fighting then return end
		if not player.Parent or not Thieves.walking(player) then hunt.found=nil;return end
		Thieves.confront(player)
	end)
	return true
end
-- The duel decided (Matches): won, his Ryō back and the bounty (what was
-- paid); lost, the thief hides elsewhere with it (0).
function Thieves.settle(player,won)
	local hunt=Thieves.hunts[player]
	if not hunt then return 0 end
	hunt.fighting=false
	if won then
		local back=hunt.ryo+Thieves.bounty(hunt.ryo)
		Thieves.hunts[player]=nil
		drop(hunt.entry)
		local ok=Progression().run(player,"earnRyo",{amount=math.min(10000,back)})
		refresh(player)
		return if ok then back else 0
	end
	Thieves.hide(player,hunt,hunt.at)
	refresh(player)
	return 0
end

-- The snatch: he leaps at the walker from behind.
function Thieves.snatch(player,now)
	if Thieves.snatching[player] or Thieves.hunts[player] then return false end
	local root=rootOf(player)
	if not root or not Thieves.holder or not Thieves.holder.Parent then return false end
	now=now or Thieves.now()
	local function speed()
		local v=nil
		pcall(function() v=root.AssemblyLinearVelocity end)
		return v
	end
	local path=Thieves.path(root.Position,root.CFrame.LookVector)
	-- from the roof behind him, when there is one
	pcall(function()
		local params=RaycastParams.new()
		params.FilterType=Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances={player.Character,Thieves.holder}
		local hit=workspace:Raycast(path.from+Vector3.new(0,40,0),Vector3.new(0,-80,0),params)
		if hit and hit.Position.Y>root.Position.Y+4 then path.from=hit.Position+Vector3.new(0,3,0)
		else path.from=Vector3.new(path.from.X,root.Position.Y,path.from.Z) end
	end)
	local T=Thugs()
	local kit=T.KITS[math.random(1,#T.KITS)]
	local who=T.nameFor(T.namesUsed(),math.random(1,#T.NAMES))
	local entry=T.figure(Thieves.holder,kit,Thieves.portraits,CFrame.lookAt(path.from,Vector3.new(root.Position.X,path.from.Y,root.Position.Z)),
		"Thief_"..tostring(player.UserId),who,"")
	if not entry then return false end
	local tag=entry.root:FindFirstChild("ThugTag")
	if tag then tag.Enabled=false end
	local model=entry.model
	model:SetAttribute("NinjaSnatchAt",workspace:GetServerTimeNow())
	model:SetAttribute("NinjaSnatchDrop",Thieves.DROP)
	model:SetAttribute("NinjaSnatchHit",Thieves.HIT)
	model:SetAttribute("NinjaSnatchFlee",Thieves.FLEE)
	local sn={entry=entry,path=path,paid=0,at=now}
	Thieves.snatching[player]=sn
	Thieves.last[player]=now
	-- (24/12) beside where he will be: his way is followed while the thief falls
	local floor=root.Position.Y
	local function landing(t)
		if not root.Parent then return path.landing end
		local at=Thieves.ahead(root.Position,speed(),Thieves.DROP+Thieves.CONTACT-t)
		local p=Thieves.path(at,root.CFrame.LookVector)
		-- (on the ground there: a step up, a bank; a walker in the air lands before him)
		local y=floor
		pcall(function()
			local params=RaycastParams.new()
			params.FilterType=Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances={player.Character,Thieves.holder}
			local hit=workspace:Raycast(Vector3.new(p.landing.X,root.Position.Y+6,p.landing.Z),Vector3.new(0,-24,0),params)
			if hit then y=hit.Position.Y+3 end
		end)
		path.landing=Vector3.new(p.landing.X,y,p.landing.Z)
		path.away=Vector3.new(p.away.X,y+Thieves.FLEE_UP,p.away.Z)
		return path.landing
	end
	task.spawn(Thieves.glide,entry,path.from,landing,Thieves.DROP,root)
	task.delay(Thieves.DROP+Thieves.CONTACT,Thieves.strike,player)
	return true
end
-- His blow: the walker down, the purse taken.
function Thieves.strike(player)
	local sn=Thieves.snatching[player]
	if not sn then return end
	if not player.Parent or not Thieves.walking(player) then
		-- he went into a duel, a menu, away: the thief leaves empty-handed
		Thieves.snatching[player]=nil
		drop(sn.entry)
		return
	end
	local amount=Thieves.take(ryoOf(player))
	if amount>0 then
		local ok,result=Progression().run(player,"payRyo",{amount=amount,why="theft"})
		if ok then sn.paid=type(result)=="table" and result.paid or amount end
	end
	local character=player.Character
	if character then
		pcall(function()
			character:SetAttribute("NinjaRobbedFrom",sn.path.landing)
			character:SetAttribute("NinjaAct","Robbed")
			character:SetAttribute("NinjaActSeq",(character:GetAttribute("NinjaActSeq") or 0)+1)
		end)
	end
	say(sn.entry.model,if sn.paid>0 then Thieves.LINE_SNATCH else Thieves.LINE_BROKE)
	task.delay(math.max(0,Thieves.HIT-Thieves.CONTACT),Thieves.flee,player)
end
-- Off over the roofs; then wanted by him.
function Thieves.flee(player)
	local sn=Thieves.snatching[player]
	if not sn then return end
	Thieves.snatching[player]=nil
	task.spawn(Thieves.glide,sn.entry,sn.path.landing,sn.path.away,Thieves.FLEE,nil)
	task.delay(Thieves.FLEE,drop,sn.entry)
	if sn.paid>0 and player.Parent then
		Thieves.wanted(player,{name=sn.entry.name,kit=sn.entry.kit,ryo=sn.paid,from=sn.path.landing})
	end
end
-- The statue carried along an arc (Server/Forest.arc) to `to` (a place, or a
-- function of the time gone by giving one), facing `face` (a part) or where he goes.
function Thieves.glide(entry,from,to,time,face)
	local model,root=entry.model,entry.root
	local function goal(t) return if type(to)=="function" then to(t) else to end
	local Forest=require(script.Parent.Forest)
	local RunService=game:GetService("RunService")
	local function put(at)
		local toward=if face and face.Parent then face.Position else goal(time)*2-from
		local look=Vector3.new(toward.X,at.Y,toward.Z)
		if (look-at).Magnitude<.5 then look=at+Vector3.new(0,0,1) end
		pcall(function() model:PivotTo(CFrame.lookAt(at,look)*(root.CFrame:Inverse()*model:GetPivot())) end)
	end
	local t0=os.clock()
	while os.clock()-t0<time and model.Parent do
		local t=os.clock()-t0
		put(Forest.arc(from,goal(t),t,time))
		RunService.Heartbeat:Wait()
	end
	if model.Parent then put(goal(time)) end
end

-- Every half second: the walks counted, the hunts (found, gone, given up),
-- a snatch now and then.
function Thieves.tick(now,dt,players,walking)
	walking=walking or Thieves.walking
	local M=map()
	for player,hunt in Thieves.hunts do
		if not player.Parent then Thieves.hunts[player]=nil;drop(hunt.entry);continue end
		local free=walking(player)
		if hunt.fighting then
			-- a duel he left before it was decided: the thief is back in hiding
			local s=Thieves.matches and Thieves.matches.sessions and Thieves.matches.sessions[player]
			if free and not (s and s.thug and s.thug.hunt) then hunt.fighting=false;Thieves.hide(player,hunt,hunt.at);refresh(player) end
			continue
		end
		if now>=hunt.untilAt then
			-- (23/12) said, not only gone
			local lost=string.format("%s LEFT KONOHA WITH YOUR %d RYŌ",tostring(hunt.name or "THE THIEF"),hunt.ryo or 0)
			Thieves.clear(player);Thieves.tell(player,lost);continue
		end
		local root=rootOf(player)
		local e=hunt.entry
		if free and root and e and e.root and (hunt.retry==nil or now>=hunt.retry)
			and (root.Position-e.root.Position).Magnitude<=Thieves.STOP then
			Thieves.spot(player)
		end
	end
	local T=Thugs()
	for _,player in players do
		local root=rootOf(player)
		local free=root~=nil and walking(player) and not M.inForest(root.Position-M.Origin) and M.inside(root.Position-M.Origin)
		if not free then
			if root~=nil and not walking(player) then Thieves.calm[player]=now+Thieves.CALM end
			continue
		end
		Thieves.walked[player]=(Thieves.walked[player] or 0)+dt
		local speed=nil
		pcall(function() local v=root.AssemblyLinearVelocity;speed=Vector3.new(v.X,0,v.Z).Magnitude end)
		local w={ryo=ryoOf(player),walked=Thieves.walked[player],last=Thieves.last[player],now=now,
			calm=Thieves.calm[player],still=speed~=nil and speed<Thieves.MOVING,
			busy=Thieves.hunting(player) or (T.pending and T.pending[player]~=nil)}
		if Thieves.mayRob(w) and Thieves.roll()<Thieves.SNATCH_CHANCE*dt then Thieves.snatch(player,now) end
	end
end

function Thieves.start(hubFolder,portraits,matches)
	if not hubFolder or not Thugs().on() then return end
	local holder=Instance.new("Folder");holder.Name="Thieves";holder.Parent=hubFolder
	Thieves.holder,Thieves.portraits,Thieves.matches=holder,portraits,matches
	local Players=game:GetService("Players")
	Thieves.walking=function(player)
		local s=matches and matches.sessions and matches.sessions[player]
		if not (s~=nil and s.phase=="Selection" and not s.finishing) then return false end
		-- a panel of his is open (the client names it, Server/TestLog.clientScreen)
		if s.clientScreen~=nil then return false end
		local okView,view=pcall(Progression().view,player)
		return not (okView and Thugs().spares(view))
	end
	Players.PlayerRemoving:Connect(function(player)
		local hunt=Thieves.hunts[player]
		Thieves.hunts[player]=nil
		if hunt then drop(hunt.entry) end
		local sn=Thieves.snatching[player]
		Thieves.snatching[player]=nil
		if sn then drop(sn.entry) end
		Thieves.walked[player]=nil;Thieves.last[player]=nil;Thieves.calm[player]=nil
	end)
	task.spawn(function()
		local last=os.clock()
		while holder.Parent do
			task.wait(.5)
			local now=os.clock()
			pcall(Thieves.tick,now,now-last,Players:GetPlayers(),Thieves.walking)
			last=now
		end
	end)
end

return Thieves
