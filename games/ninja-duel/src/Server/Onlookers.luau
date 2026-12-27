-- (27/12) What a duel in the street is to those who walk by. The village stops them at its red ring, « the passers-by watch from
-- outside it » (DEC-047, Hub.duelRings), but only the two who fight were told what happens inside, and each screen poses the
-- bodies for itself: for anybody else they slid about, one like a walker who never strikes, the other straight as a board.
-- The duel nearest to a walker is told to him as it is to the two (Matches:view, Shared/Wire), a little less often; his screen
-- draws it as theirs do (Client/Onlooker). One at a time: a screen draws one duel for the price of a duel. The others near him
-- stand and run in their guard (Client/HubBody). Nothing goes out while nobody walks by.
local Onlookers={}
Onlookers.__index=Onlookers
Onlookers.REACH=80        -- studs from the ring: from there on he is told
Onlookers.LEAVE=100       -- and until there he goes on being told
Onlookers.HOLD=25         -- another duel must be that much nearer to take his eyes off the one he looks at
Onlookers.EVERY=1/20      -- seconds between two pictures (the two who fight: Config.SnapshotInterval)
-- what is said to one of the two only: his lesson, his gains, his bracket, the words of his first fight, what his fingers may do
Onlookers.THEIRS={"tutorial","lesson","progress","master","first","firstSlot","cup","dare","online","kits"}
Onlookers.HIS={"guess","quiet","lockedPress","lockedSlot","sealReady","ultimateSay","strategy","strategyAge"}

function Onlookers.new(matches,remote)
	return setmetatable({matches=matches,remote=remote,seen={},cursors={},nextAt=0},Onlookers)
end

-- (pure) The one of `fights` ({key, origin, radius}) a walker at `at` looks at; `held`: the key of the one he is told now.
function Onlookers.choose(at,fights,held)
	local best,gap=nil,nil
	for _,f in fights do
		local mine=f.key==held
		local d=Vector3.new(at.X-f.origin.X,0,at.Z-f.origin.Z).Magnitude-(f.radius or 0)
		if d<=(if mine then Onlookers.LEAVE else Onlookers.REACH) then
			if mine then d-=Onlookers.HOLD end
			if gap==nil or d<gap then best,gap=f,d end
		end
	end
	return best
end

-- The duels fought now in the village's places: {key (its folder's name), s (what Matches:view reads), a, b, origin, radius}.
function Onlookers:fights()
	local out={}
	local function add(s,a,b)
		if not (s.folder and s.combat and s.site and s.origin and a and b and a.model and b.model) then return end
		for _,x in {a,b} do if x.model:GetAttribute("NinjaFights")~=x.fighterId then x.model:SetAttribute("NinjaFights",x.fighterId) end end
		table.insert(out,{key=s.folder.Name,s=s,a=a,b=b,origin=s.origin,radius=s.site.radius})
	end
	for _,s in self.matches.sessions do
		if not s.online and not s.spectate and (s.phase=="Duel" or s.phase=="Result") then add(s,s.human,s.bot) end
	end
	for d in (self.matches.online and self.matches.online.duels) or {} do
		if d.phase=="Duel" or d.phase=="Result" then add(d,d.seats[1].actor,d.seats[2].actor) end
	end
	return out
end

-- One picture of it, from the first one's side, for whoever looks: nobody's own (`spectate`), nothing of what is only theirs.
function Onlookers:view(f)
	local cursor=self.cursors[f.key]
	-- (the blows from before he came are over: they are not played to him all at once)
	if not cursor then cursor={sentImpact=f.s.combat.impactSerial or 0,impactEpoch=f.s.epoch};self.cursors[f.key]=cursor end
	local v=self.matches:view(f.s,cursor,f.a,f.b)
	for _,k in Onlookers.THEIRS do v[k]=nil end
	for _,side in {"human","bot"} do for _,k in Onlookers.HIS do v[side][k]=nil end end
	v.spectate=true;v.duel=f.key
	-- (two duels may be at the same count: each has its own)
	v.epoch=f.key..":"..tostring(v.epoch)
	return v
end

-- His walker's root while he walks in the village, waiting for someone or not; nil: he fights, chooses, or is not there.
function Onlookers:walker(player,s)
	if s.phase~="Selection" and s.phase~="Queue" then return nil end
	local solo=self.matches.solo
	return solo and solo:root(player)
end

function Onlookers:update(now)
	if now<self.nextAt then return end
	self.nextAt=now+Onlookers.EVERY
	local fights=self:fights()
	if #fights==0 and next(self.seen)==nil then
		if next(self.cursors)~=nil then table.clear(self.cursors) end
		return
	end
	local views={}
	for player,s in self.matches.sessions do
		local root=if #fights>0 then self:walker(player,s) else nil
		local f=if root then Onlookers.choose(root.Position,fights,self.seen[player]) else nil
		if f then
			if self.seen[player]~=f.key then self.seen[player]=f.key;self.remote:forget(player) end
			views[f.key]=views[f.key] or self:view(f)
			self.remote:FireClient(player,views[f.key])
		elseif self.seen[player] then
			self.seen[player]=nil
			self.remote:FireClient(player,{none=true})
		end
	end
	for player in self.seen do if not self.matches.sessions[player] then self.seen[player]=nil end end
	-- a duel nobody looks at any more: what it told last is forgotten (its old blows are not told again to the next one)
	for key in self.cursors do if not views[key] then self.cursors[key]=nil end end
end
return Onlookers
