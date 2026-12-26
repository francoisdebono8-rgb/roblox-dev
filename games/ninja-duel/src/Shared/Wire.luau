-- What a duel sends to its players, only as it changes (26/12, NET-002). A duel said everything again thirty times a second:
-- 165 KB/s for one player, three quarters of it already said the time before (measured: lab/outils-tiers/essais-dev). On a
-- phone or a console far from the server that is what arrives late, and all the more after a lost packet.
--
-- Both sides hold the same snapshot. The server says what is no longer so; a time that runs (what is left of a technique, how
-- long ago a blow left) is not said again either: both sides move it with the duel's clock. The game sees whole snapshots, as
-- before: Wire.server(remote) is fired as the remote was, Wire.on(remote,fn) hears what the server fired.
--
-- A packet: {n=its number, f=the whole snapshot} the first time, or when the client asks for it (Wire.ASK), else
-- {n, d=the changes}, or {r=anything else}: what is not a duel (the roster, a bracket) goes as it is.
-- Changes of a table: {s={key=value set}, c={key=changes inside}, x={keys gone}, b={key=how its number runs}}; in a list, the
-- keys are the ranks, as text.
local Wire={}
Wire.ASK="Whole"          -- the client's request for the whole snapshot
Wire.ASK_GAP=1            -- seconds between two of them that are heard
Wire.NEAR=1e-4            -- how far a running time may be from what both sides make of it

local function copy(v)
	if type(v)~="table" then return v end
	local out=table.clone(v)
	for k,x in out do if type(x)=="table" then out[k]=copy(x) end end
	return out
end
Wire.copy=copy

-- (pure) Where a number that runs is `dt` later: up, or down to nothing (below it, a time already gone goes on going).
local function run(value,way,dt)
	if way>0 then return value+dt end
	return if value<0 or value>dt then value-dt else 0
end

-- (pure) What `new` changes to `held`, `dt` seconds of the duel later: the changes, or nil. `held` becomes what the client will
-- hold, and `beat` which of its numbers run.
local function changes(new,held,beat,dt)
	local set,inside,gone,beats=nil,nil,nil,nil
	local list=#new>0
	for k,v in new do
		local o=held[k]
		local kind=type(v)
		local key=if list then tostring(k) else k
		if kind=="table" then
			local n=#v
			if type(o)=="table" and n==#o then
				local under=beat[k]
				local fresh=type(under)~="table"
				if fresh then under={} end
				local d=changes(v,o,under,dt)
				if d then inside=inside or {};inside[key]=d end
				if fresh and next(under)~=nil then beat[k]=under elseif not fresh and next(under)==nil then beat[k]=nil end
			else
				set=set or {};set[key]=v;held[k]=copy(v);beat[k]=nil
			end
		elseif k=="serverNow" then
			-- the clock itself is always said: everything that runs, runs by it
			if v~=o then set=set or {};set[key]=v;held[k]=v end
		elseif kind=="number" then
			local way=beat[k]
			if type(way)~="number" then way=0 end
			if type(o)=="number" then
				local there=if way==0 then o else run(o,way,dt)
				if v==there or math.abs(v-there)<=Wire.NEAR or v~=v and there~=there then held[k]=there;continue end
				-- not where both sides thought: does it run, and which way? (a jump of a time that runs: it goes on running)
				if dt>0 then
					local rate=(v-o)/dt
					local now=if math.abs(rate+1)<.02 then -1 elseif math.abs(rate-1)<.02 then 1 elseif math.abs(rate)<.02 then 0 else way
					if now~=way then beats=beats or {};beats[key]=now;beat[k]=if now==0 then nil else now end
				end
			elseif beat[k]~=nil then
				beats=beats or {};beats[key]=0;beat[k]=nil
			end
			set=set or {};set[key]=v;held[k]=v
		else
			if v~=o then
				set=set or {};set[key]=v;held[k]=v
				if beat[k]~=nil then beats=beats or {};beats[key]=0;beat[k]=nil end
			end
		end
	end
	for k in held do
		if new[k]==nil then gone=gone or {};table.insert(gone,if list then tostring(k) else k) end
	end
	if gone then for _,k in gone do local at=if list then tonumber(k) else k;held[at]=nil;beat[at]=nil end end
	if not (set or inside or gone or beats) then return nil end
	return {s=set,c=inside,x=gone,b=beats}
end

-- Every number that runs, moved by `dt`.
local function advance(held,beat,dt)
	for k,way in beat do
		if type(way)=="table" then advance(held[k],way,dt) else held[k]=run(held[k],way,dt) end
	end
end
-- The client's side of `changes`: `held` and `beat` after them.
local function apply(held,beat,d)
	local list=#held>0
	local function at(k) return if list then tonumber(k) or k else k end
	for _,k in d.x or {} do local i=at(k);held[i]=nil;beat[i]=nil end
	for k,v in d.s or {} do local i=at(k);held[i]=copy(v);if type(v)=="table" then beat[i]=nil end end
	for k,under in d.c or {} do
		local i=at(k)
		local b=beat[i]
		if type(b)~="table" then b={} end
		apply(held[i],b,under)
		beat[i]=if next(b)~=nil then b else nil
	end
	for k,way in d.b or {} do local i=at(k);beat[i]=if way==0 then nil else way end
end

-- (pure, both ends of one player's line) `pack` on the server, `open` on the client.
function Wire.line() return {n=0,held=nil,beat={}} end
local function isDuel(data) return type(data)=="table" and type(data.human)=="table" and type(data.bot)=="table" and type(data.serverNow)=="number" end
function Wire.pack(line,data)
	if not isDuel(data) then return {r=data} end
	line.n+=1
	if not line.held then
		line.held=copy(data);line.beat={}
		return {n=line.n,f=data}
	end
	local dt=data.serverNow-line.held.serverNow
	-- another duel's clock: nothing runs across it
	if dt<0 or dt>5 then line.held=copy(data);line.beat={};return {n=line.n,f=data} end
	return {n=line.n,d=changes(data,line.held,line.beat,dt)}
end
-- The whole snapshot, a copy of its own; or nil and true when a packet is missing (the whole is to be asked for).
function Wire.open(line,packet)
	if packet.r~=nil then return packet.r,false end
	if packet.f then
		line.n=packet.n;line.held=copy(packet.f);line.beat={}
		return packet.f,false
	end
	if not line.held or packet.n~=line.n+1 then line.held=nil;return nil,true end
	line.n=packet.n
	local d=packet.d
	if d then
		-- (the clock is said in every packet: what runs moves by it first)
		local now=d.s and d.s.serverNow
		if now then advance(line.held,line.beat,now-line.held.serverNow) end
		apply(line.held,line.beat,d)
	end
	return copy(line.held),false
end

-- The server's end: fired like the remote. `forget`: his next snapshot is a whole one.
function Wire.server(remote)
	local lines=setmetatable({},{__mode="k"})
	local asked=setmetatable({},{__mode="k"})
	local self={remote=remote,lines=lines}
	function self:FireClient(player,data)
		local line=lines[player]
		if not line then line=Wire.line();lines[player]=line end
		remote:FireClient(player,Wire.pack(line,data))
	end
	function self:forget(player) local line=lines[player];if line then line.held=nil end end
	-- A client's request: true when it was this one's to answer.
	function self:request(player,payload,now)
		if type(payload)~="table" or payload.action~=Wire.ASK then return false end
		if now-(asked[player] or -math.huge)>=Wire.ASK_GAP then asked[player]=now;self:forget(player) end
		return true
	end
	return self
end

-- The client's end: one line for the remote, whoever listens to it.
local heard=setmetatable({},{__mode="k"})
function Wire.on(remote,fn)
	local ear=heard[remote]
	if not ear then
		ear={line=Wire.line(),fns={},asked=-math.huge}
		heard[remote]=ear
		remote.OnClientEvent:Connect(function(packet)
			if type(packet)~="table" then return end
			local data,lost=Wire.open(ear.line,packet)
			if lost and os.clock()-ear.asked>=Wire.ASK_GAP then ear.asked=os.clock();remote:FireServer({action=Wire.ASK}) end
			if data==nil then return end
			-- each listener its own copy: the game writes on what it is given
			local fns,given=table.clone(ear.fns),{data}
			for i=2,#fns do given[i]=copy(data) end
			for i,f in fns do task.spawn(f,given[i]) end
		end)
	end
	table.insert(ear.fns,fn)
	return {Disconnect=function() local i=table.find(ear.fns,fn);if i then table.remove(ear.fns,i) end end}
end
return Wire
