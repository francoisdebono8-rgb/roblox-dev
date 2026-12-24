-- The things to do alone in Konoha, on the server (21/11, étape 3 DEV 4,
-- DEC-047; François: « il n'y a rien à faire dans le village s'il n'y a
-- personne »). The rules are Shared/Solo's; here the walker's body is read,
-- the profile paid (Progression.solo) and the client told.
--   RACE      the prompt at the start post (action SoloRace): a countdown at
--             the post, then the rings in order, his body sampled ten times a
--             second; a time too fast, a jump across the map: no time.
--   TARGETS   the prompt at the mark (SoloTargets), then SoloThrow {direction}:
--             a kunai from his chest along it (Solo.hitBoard, server-side).
--   CHALLENGE an inspiration waits in a free street of the village for a
--             while; whoever accepts (SoloChallenge) fights him there
--             (Matches.challengeStart); the duel decided pays (challengeEnded).
-- What the client reads (Client/SoloView), attributes on the player:
--   NinjaSolo        "race" | "targets" | nil
--   NinjaSoloAt      the server time the clock starts (after the countdown)
--   NinjaSoloNext    the race's next ring
--   NinjaSoloUp      the boards still up, "1"/"0" each
--   NinjaSoloMisses  the targets missed
--   NinjaSoloEnd     the last end, "finish" | "done" | "fail:<why>", with
--   NinjaSoloTime NinjaSoloBest (hundredths) NinjaSoloGain (mastery) NinjaSoloNew
--   (a new best) and NinjaSoloSerial (one more each end: the client's cue).
-- And on the challenger's rig: NinjaChallenge (his kit), NinjaChallengeLine.
--   RIVALS    (24/12, DEC-070) ninja of the village on his ladder (Shared/Rivals),
--             standing in the streets around him: E, and the ranked duel is there
--             (Matches.rivalFight). On their rig: NinjaRival (his id),
--             NinjaRivalRating, NinjaChallengeLine (what he says to him).
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Solo=require(Shared.Solo)
local HubMap=require(Shared.HubMap)

local SoloPlay={}
SoloPlay.__index=SoloPlay
SoloPlay.SAMPLE=.1

function SoloPlay.new(matches,deps)
	deps=deps or {}
	local self=setmetatable({matches=matches,runs={},challenge=nil,nextChallenge=nil,nextSample=0,rivals={},nextRival=nil,
		-- injected for the suite
		bodies=deps.bodies,pay=deps.pay,rig=deps.rig,random=deps.random or math.random,beaten=deps.beaten,
		ladder=deps.ladder,figure=deps.figure},SoloPlay)
	return self
end

-- His walker's root in the village, or nil.
function SoloPlay:root(player)
	local bodies=self.bodies or (function() local ok,Hub=pcall(function() return require(script.Parent.Hub) end);return ok and Hub.bodies or nil end)()
	local body=bodies and bodies[player]
	local character=body and body.character
	return character and character:FindFirstChild("HumanoidRootPart")
end
local function set(player,name,value) pcall(function() player:SetAttribute(name,value) end) end
local function clear(player)
	for _,name in {"NinjaSolo","NinjaSoloAt","NinjaSoloNext","NinjaSoloUp","NinjaSoloMisses"} do set(player,name,nil) end
end
local function upString(round)
	local out={}
	for i in Solo.Targets.boards do out[i]=if round.up[i] then "1" else "0" end
	return table.concat(out)
end
-- What a thing done paid, told to the client (`result`: Progression.solo's).
function SoloPlay:ended(player,what,time,result)
	-- (23/11, step 5) the test place's record: a race finished, or left
	local s=self.matches and self.matches.sessions and self.matches.sessions[player]
	if s then
		local TestLog=require(script.Parent.TestLog)
		if what=="finish" then TestLog.race(s,time)
		elseif type(what)=="string" and string.sub(what,1,5)=="fail:" then TestLog.quit(s,"race:"..string.sub(what,6)) end
	end
	set(player,"NinjaSoloEnd",what)
	set(player,"NinjaSoloTime",time)
	set(player,"NinjaSoloBest",result and result.best or nil)
	set(player,"NinjaSoloGain",result and result.amount or nil)
	set(player,"NinjaSoloNew",result and result.improved==true or nil)
	set(player,"NinjaSoloSerial",(player:GetAttribute("NinjaSoloSerial") or 0)+1)
	-- (23/12) and his page has it at once: his level, what he can learn or buy with it
	-- (Client/GainFX says it, once the card of the end is gone). It waited for his next duel.
	if result and self.matches and self.matches.kitsLoaded then pcall(self.matches.kitsLoaded,self.matches,player) end
end
function SoloPlay:payFor(player,kind,args)
	if self.pay then return self.pay(player,kind,args) end
	local ok,result=pcall(function() return require(script.Parent.Progression).solo(player,kind,args) end)
	return if ok then result else nil
end

-- ------------------------------------------------------------------ start, stop
-- Starts `kind` ("race" | "targets") at `now`: he must walk in the village, by
-- the post or the mark, free. Returns ok, why.
function SoloPlay:start(player,kind,now)
	local root=self:root(player)
	if not root then return false,"Not in the village" end
	local pos=root.Position
	local run
	if kind=="race" then
		local post=Solo.startPost()
		if (Vector3.new(pos.X,0,pos.Z)-Vector3.new(post.X,0,post.Z)).Magnitude>Solo.Race.startReach*(HubMap.Scale or 1)+4 then return false,"Too far from the post" end
		run=Solo.newRun(now,pos)
	elseif kind=="targets" then
		if not Solo.atMark(pos) then return false,"Too far from the mark" end
		run=Solo.newTargets(now)
	else
		return false,"Unknown"
	end
	self.runs[player]=run
	set(player,"NinjaSolo",kind)
	set(player,"NinjaSoloAt",run.at)
	if kind=="race" then set(player,"NinjaSoloNext",1) else set(player,"NinjaSoloUp",upString(run));set(player,"NinjaSoloMisses",0) end
	return true
end
function SoloPlay:stop(player,why)
	local run=self.runs[player]
	self.runs[player]=nil
	clear(player)
	if run and why then self:ended(player,"fail:"..why,nil,nil) end
end

-- ------------------------------------------------------------------ the race
function SoloPlay:sample(now)
	for player,run in self.runs do
		if run.kind=="race" then
			local root=self:root(player)
			if not root then self:stop(player,"left")
			else
				local what,value=Solo.raceStep(run,root.Position,now)
				if what=="ring" then set(player,"NinjaSoloNext",value+1)
				elseif what=="finish" then
					local time=Solo.hundredths(value)
					self.runs[player]=nil;clear(player)
					self:ended(player,"finish",time,self:payFor(player,"race",{time=time}))
				elseif what=="fail" then self:stop(player,value) end
			end
		elseif run.kind=="targets" then
			if now-run.at>Solo.Targets.limit or not self:root(player) then self:stop(player,"time") end
		end
	end
end

-- ------------------------------------------------------------------ the targets
-- A kunai thrown along `direction` (a Vector3 from the client: only its
-- direction is taken) from his chest.
function SoloPlay:throw(player,direction,now)
	local round=self.runs[player]
	if not round or round.kind~="targets" or typeof(direction)~="Vector3" or direction.Magnitude<.5 or direction~=direction then return nil end
	local root=self:root(player)
	if not root then return nil end
	if not Solo.atMark(root.Position) then return "far" end
	local what,a,b=Solo.throw(round,root.Position+Vector3.new(0,1.5,0),direction.Unit,now)
	if what=="hit" or what=="done" then
		set(player,"NinjaSoloUp",upString(round))
	elseif what=="miss" then
		set(player,"NinjaSoloMisses",round.misses)
	end
	if what=="done" then
		local time=Solo.hundredths(a)
		self.runs[player]=nil;clear(player)
		self:ended(player,"done",time,self:payFor(player,"targets",{time=time}))
	elseif what=="fail" then
		self:stop(player,b or "time")
	end
	return what
end

-- ------------------------------------------------------------------ the challenge
-- Who may be challenged: walkers not in a duel nor busy alone.
function SoloPlay:walkers()
	local out={}
	local bodies=self.bodies or (function() local ok,Hub=pcall(function() return require(script.Parent.Hub) end);return ok and Hub.bodies or nil end)()
	for player in bodies or {} do
		-- (23/12, F29c) nobody dares a newcomer who has not met the three at the gate
		if not self.runs[player] and self:root(player) and not self:newcomer(player) then table.insert(out,player) end
	end
	table.sort(out,function(a,b) return a.UserId<b.UserId end)
	return out
end
function SoloPlay:newcomer(player)
	local ok,out=pcall(function()
		return require(script.Parent.Thugs).spares(require(script.Parent.Progression).view(player))
	end)
	return ok and out==true
end
-- The free street place nearest to `pos`, none of `taken` (keys), or nil.
function SoloPlay:siteNear(pos,taken)
	local best,bestD=nil,math.huge
	for _,street in HubMap.Streets or {} do
		if taken and taken[street.key] then continue end
		local c=HubMap.Origin+street.at
		local d=(Vector3.new(c.X,0,c.Z)-Vector3.new(pos.X,0,pos.Z)).Magnitude
		local free=not self.matches or not self.matches.siteFree or self.matches:siteFree(street.key)
		-- (21/12) a circle on a roof: only for who walks up there
		if street.up and pos.Y<c.Y-11 then free=false end
		if free and d<bestD then best,bestD=street,d end
	end
	return best
end
-- The kits that may challenge him: the eight inspirations, his own kit's too
-- (24/11, the CM's series MY AVATAR VS THE 8: STUDENT OF THE EIGHT asks for
-- all eight beaten, and his own kit's inspiration never came to him, so he
-- had to change kits to earn it). `own` stays for the callers.
function SoloPlay.challengers(own)
	local out={}
	for id in HubMap.Masters do if Solo.Challenge.lines[id] then table.insert(out,id) end end
	table.sort(out)
	return out
end
-- (26/11, passe 3, STORY-001: the eight seals) The inspirations whose
-- challenge he already won (kit -> true).
function SoloPlay:beatenOf(player)
	if self.beaten then return self.beaten(player) or {} end
	local ok,out=pcall(function()
		local h=require(script.Parent.Progression).handles[player]
		return h and h.data.solo and h.data.solo.beaten
	end)
	return ok and out or {}
end
-- (pure) The kits that may come for him now: the ones he has not beaten yet
-- (his next seals), all of them once he has the eight.
function SoloPlay.forSeals(kits,beaten)
	local out={}
	for _,kit in kits do if not (beaten and beaten[kit]) then table.insert(out,kit) end end
	return if #out>0 then out else kits
end
-- (pure, 23/12, the playtest, F29c: two Lees in one street, one who dared and
-- one at home) The kits whose home is out of sight of the street `at` (relative
-- to HubMap.Origin); all of them where none is.
SoloPlay.SIGHT=260
function SoloPlay.away(kits,at)
	local out={}
	for _,kit in kits do
		local home=HubMap.Masters[kit]
		if not home or (Vector3.new(home.at.X-at.X,0,home.at.Z-at.Z)).Magnitude>SoloPlay.SIGHT then table.insert(out,kit) end
	end
	return if #out>0 then out else kits
end
-- One inspiration in the street at a time: he comes when the last one is gone
-- for `every` s, near a walker, and leaves after `stay` s if nobody accepts.
function SoloPlay:challengeStep(now)
	local c=self.challenge
	if c then
		-- taken: his duel's end frees it (challengeEnded); a duel never
		-- decided frees it after a while
		if (c.taken and now-c.takenAt>600) or (not c.taken and now>=c.leaveAt) then self:challengeGone(now) end
		return
	end
	self.nextChallenge=self.nextChallenge or now+Solo.Challenge.every/2
	if now<self.nextChallenge then return end
	local walkers=self:walkers()
	if #walkers==0 then self.nextChallenge=now+10;return end
	local who=walkers[self.random(1,#walkers)]
	local root=self:root(who)
	-- (24/12, Studio: the Copycat came to dare on the very spot where a rival stood)
	local site=root and self:siteNear(root.Position,self:standing())
	if not site then self.nextChallenge=now+10;return end
	local own=who:GetAttribute("NinjaKit")
	local kits=SoloPlay.away(SoloPlay.forSeals(SoloPlay.challengers(own),self:beatenOf(who)),site.at)
	local kit=kits[self.random(1,#kits)]
	self.challenge={kit=kit,site=site,at=now,leaveAt=now+Solo.Challenge.stay,line=Solo.Challenge.lines[kit]}
	self:showChallenger(self.challenge,root.Position)
end
function SoloPlay:showChallenger(c,toward)
	if self.rig then c.model=self.rig(c);return end
	pcall(function()
		local Hub=require(script.Parent.Hub)
		local World=require(script.Parent.World)
		local def=require(Shared.Fighters)[c.kit]
		local holder=Hub.folder and Hub.folder:FindFirstChild("Masters")
		if not def or not holder then return end
		local at=HubMap.Origin+c.site.at
		local face=Vector3.new(toward.X,at.Y,toward.Z)
		local cf=CFrame.lookAt(at+Vector3.new(0,3,0),face+Vector3.new(0,3,0))
		local model,_,root=World.rig(holder,def,cf,"Challenger")
		root.Anchored=true
		-- (23/12) on the street's own ground (Shared/Footing): he was in it to the hips
		pcall(function() local F=require(Shared.Footing);F.settle(model,F.params(F.bodies({holder}))) end)
		model:SetAttribute("NinjaChallenge",c.kit)
		model:SetAttribute("NinjaChallengeLine",c.line)
		local prompt=Instance.new("ProximityPrompt")
		prompt.Name="Talk";prompt.ActionText="ACCEPT THE CHALLENGE";prompt.ObjectText=require(Shared.KitTexts).name(c.kit).." • "..(c.site.place or "")
		prompt.HoldDuration=0;prompt.MaxActivationDistance=14;prompt.RequiresLineOfSight=false
		prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
		prompt:SetAttribute("NinjaChallenge",c.kit)
		prompt.Parent=root
		c.model=model
	end)
end
-- (24/11, the CM's series) A chosen inspiration in a chosen street, facing
-- `toward`: whoever stood there before leaves. Returns the challenge.
function SoloPlay:summon(kit,site,toward,now)
	if not (Solo.Challenge.lines[kit] and site) then return nil end
	if self.challenge then self:challengeGone(now) end
	for _,r in table.clone(self.rivals) do if r.site.key==site.key then self:rivalGone(r) end end
	self.challenge={kit=kit,site=site,at=now,leaveAt=now+Solo.Challenge.stay,line=Solo.Challenge.lines[kit]}
	self:showChallenger(self.challenge,toward)
	return self.challenge
end
-- The street places where someone waits for a duel: the rivals, the challenger, a
-- thief who hides (Server/Thieves) (keys). One person a place, or two lines at once.
function SoloPlay:standing()
	local out={}
	for _,r in self.rivals do out[r.site.key]=true end
	if self.challenge then out[self.challenge.site.key]=true end
	pcall(function() for _,h in require(script.Parent.Thieves).hunts do if h.key then out[h.key]=true end end end)
	return out
end
function SoloPlay:challengeGone(now)
	local c=self.challenge
	self.challenge=nil
	self.nextChallenge=now+Solo.Challenge.every
	if c and c.model then pcall(function() c.model:Destroy() end) end
end
-- He accepts: the challenge is his if he stands by the challenger. Returns
-- the challenge (its kit, its site) or nil.
function SoloPlay:accept(player,kit,now)
	local c=self.challenge
	if not c or c.taken or c.kit~=kit or self.runs[player] then return nil end
	local root=self:root(player)
	local at=HubMap.Origin+c.site.at
	if not root or (Vector3.new(root.Position.X,0,root.Position.Z)-Vector3.new(at.X,0,at.Z)).Magnitude>c.site.radius+20 then return nil end
	c.taken=player;c.takenAt=now
	if c.model then pcall(function() c.model:Destroy() end);c.model=nil end
	return c
end
-- His duel against the challenger is decided (or abandoned): paid, the next
-- one comes later.
function SoloPlay:challengeEnded(player,won,now)
	local c=self.challenge
	if not c or c.taken~=player then return nil end
	self:challengeGone(now)
	local result=self:payFor(player,"challenge",{won=won==true,kit=c.kit})
	self:ended(player,if won then "won" else "lost",nil,result)
	return result
end

-- ------------------------------------------------------------------ the rivals
-- (24/12, DEC-070) Who stands in the streets for a ranked duel: `most` at a time
-- around each walker, from `near` to `far` studs of him, for `stay` s; another
-- comes every `every` s. Nobody for a newcomer (his first duel comes first).
SoloPlay.Rivals={most=3,every=9,stay=170,near=45,far=420,reach=16}
-- His ladder: rows, his place, his record (Progression.ladder); nil: not ready.
function SoloPlay:ladderOf(player)
	if self.ladder then return self.ladder(player) end
	local ok,rows,at,record=pcall(function() return require(script.Parent.Progression).ladder(player) end)
	if ok then return rows,at,record end
	return nil
end
-- (pure) The free street place for a rival of the walker at `pos`: the nearest
-- one past `near`, none of `taken` (keys), on his own floor; one where a rogue
-- stands (`rogues`, keys: his racket would speak over the dare) only when there is
-- no other.
function SoloPlay.rivalSite(pos,streets,taken,free,rogues)
	local R=SoloPlay.Rivals
	local best,bestD=nil,R.far*2
	for _,street in streets do
		local c=HubMap.Origin+street.at
		local d=(Vector3.new(c.X,0,c.Z)-Vector3.new(pos.X,0,pos.Z)).Magnitude
		if d<R.near or d>R.far then continue end
		local up=not street.up or pos.Y>=c.Y-11
		local far=d+(if rogues and rogues[street.key] then R.far else 0)
		if far<bestD and up and not street.far and not taken[street.key] and (not free or free(street.key)) then best,bestD=street,far end
	end
	return best
end
-- (pure) Who comes for him: the one who is next first, then the others in reach,
-- never one who already stands somewhere (`out`: ids).
function SoloPlay.rivalFor(rows,at,record,out,random)
	local Ladder=require(Shared.Rivals)
	local first=Ladder.next(rows,at,record)
	if first and first.id and not out[first.id] then return first end
	local list={}
	for i,row in rows do if row.id and not out[row.id] and Ladder.can(rows,at,row.id,record) and row.id~=(record and record.last) then table.insert(list,row) end end
	return if #list>0 then list[random(1,#list)] else nil
end
function SoloPlay:rivalGone(c)
	local i=table.find(self.rivals,c)
	if i then table.remove(self.rivals,i) end
	if c.model then pcall(function() c.model:Destroy() end);c.model=nil end
end
function SoloPlay:rivalsStep(now)
	for _,c in table.clone(self.rivals) do if now>=c.leaveAt then self:rivalGone(c) end end
	if now<(self.nextRival or 0) then return end
	self.nextRival=now+SoloPlay.Rivals.every
	local out,taken={},self:standing()
	for _,c in self.rivals do out[c.id]=true end
	for _,player in self:walkers() do
		if player:GetAttribute("NinjaKit")==nil then continue end
		local root=self:root(player)
		local near=0
		for _,c in self.rivals do
			local at=HubMap.Origin+c.site.at
			if (Vector3.new(at.X,0,at.Z)-Vector3.new(root.Position.X,0,root.Position.Z)).Magnitude<=SoloPlay.Rivals.far then near+=1 end
		end
		if near>=SoloPlay.Rivals.most then continue end
		local rows,at,record=self:ladderOf(player)
		if not rows then continue end
		local okT,rogues=pcall(function() return require(script.Parent.Thugs).live end)
		local site=SoloPlay.rivalSite(root.Position,HubMap.Streets or {},taken,function(key) return not self.matches or not self.matches.siteFree or self.matches:siteFree(key) end,if okT then rogues else nil)
		local row=site and SoloPlay.rivalFor(rows,at,record,out,self.random)
		if row then
			local c={id=row.id,row=row,site=site,at=now,leaveAt=now+SoloPlay.Rivals.stay}
			self:showRival(c,root.Position)
			if c.model or self.figure then
				table.insert(self.rivals,c);out[c.id]=true;taken[site.key]=true
				return
			end
		end
	end
end
function SoloPlay:showRival(c,toward)
	if self.figure then c.model=self.figure(c);return end
	pcall(function()
		local Hub=require(script.Parent.Hub)
		local Ladder=require(Shared.Rivals)
		local holder=Hub.folder and Hub.folder:FindFirstChild("Masters")
		if not holder then return end
		local at=HubMap.Origin+c.site.at
		local face=Vector3.new(toward.X,at.Y,toward.Z)
		local model,root=require(script.Parent.Rivals).figure(c.id,holder,CFrame.lookAt(at+Vector3.new(0,3,0),face+Vector3.new(0,3,0)),c.row)
		if not model then return end
		pcall(function() local F=require(Shared.Footing);F.settle(model,F.params(F.bodies({holder}))) end)
		model:SetAttribute("NinjaChallengeLine",Ladder.line(c.id,"dare",0,require(Shared.Banter)))
		local prompt=Instance.new("ProximityPrompt")
		prompt.Name="Talk";prompt.ActionText="FIGHT";prompt.ObjectText=c.row.name.." • "..c.row.rank.name.." "..c.row.rating
		prompt.HoldDuration=0;prompt.MaxActivationDistance=14;prompt.RequiresLineOfSight=false
		prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
		prompt:SetAttribute("NinjaRival",c.id)
		prompt.Parent=root
		c.model=model
	end)
end
-- He walks up and accepts: the rival's place, or nil. The rival leaves the street
-- (his duel is there now).
function SoloPlay:acceptRival(player,id)
	if self.runs[player] then return nil end
	for _,c in self.rivals do
		if c.id==id then
			local root=self:root(player)
			local at=HubMap.Origin+c.site.at
			if not root or (Vector3.new(root.Position.X,0,root.Position.Z)-Vector3.new(at.X,0,at.Z)).Magnitude>SoloPlay.Rivals.reach+c.site.radius then return nil end
			self:rivalGone(c)
			return c.site
		end
	end
	return nil
end

-- ------------------------------------------------------------------ the loop
function SoloPlay:update(now)
	if now<self.nextSample then return end
	self.nextSample=now+SoloPlay.SAMPLE
	self:sample(now)
	self:challengeStep(now)
	self:rivalsStep(now)
end
-- (18/12, JOUEUR-004) He left the game: an inspiration's challenge he had taken
-- is over (not when he only leaves the village: that is how his duel begins).
function SoloPlay:playerGone(player,now)
	local c=self.challenge
	if c and c.taken==player then self:challengeGone(now) end
end
-- He leaves the village (a duel, gone): whatever he was doing alone stops.
function SoloPlay:leave(player)
	if self.runs[player] then self:stop(player,nil) end
end

return SoloPlay
