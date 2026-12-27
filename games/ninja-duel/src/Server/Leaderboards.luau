-- The leaderboards (20/11, DEC-043, étape 1: « il y a un classement […] et
-- faire plusieurs classements »). Every server writes to the same
-- OrderedDataStores and reads their top 10 every minute (as many tables as Roblox lets it, the one read longest ago first):
--   Rating     the ranked rating (Shared/Ranked), all time; WeekRating: the same, of whoever has fought a ranked duel this week
--   Wins       (27/12, the DESIGN's « classement ») ranked duels won (a player, a rival of the village), all time
--   WeekWins   the same, this week (Monday to Sunday, UTC)
--   Run        his best run of ranked wins in a row, all time; WeekRun: the longest he reached this week (« Streak » on the
--              page; that name was a table of days in a row, taken away on 24/11: its store is not read again)
--   Merit      merit points (Shared/Merit), all time
--   Exam       the week's exam (Server/WeeklyExam writes it), the latest one
--   Rooftops   (21/11, DEC-047) the rooftop race's best time (Shared/Solo), in
--              hundredths, the FASTEST first (`ascending`); each row also
--              carries `text`, the time as the clock shows it ("0:42.31")
--   Kit_<id>   (23/11, DEC-048) a kit's mastery, one board per kit of the beta
-- What clients read: ReplicatedStorage.NinjaDuelBoards, one StringValue per
-- board whose Value is JSON {id, title, rows={{rank,id,name,value}}, at, places}. `places` (27/12): the place of whoever is in
-- this village and is among the first L.DEEP without being in the ten: {[his id, as text]={place,value}}; absent when there is
-- nobody.
-- The DESIGN draws them (the boards in Konoha, a page on screen).
-- Where DataStores cannot run (a place file in Studio), every board lives on
-- this server alone, from what its players did: still something to see.
-- Roblox services are injected (Leaderboards.new(svc)) for the suite.
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Exam=require(Shared.Exam)

local L={}
L.__index=L
L.TOP=10
L.DEEP=100 -- (one reading brings a hundred: the ten that are shown, and the place of whoever comes after)
L.REFRESH=60
L.KEEP=1 -- of the readings Roblox allows, those left alone (a server gets 5 a minute, and 2 more for each player)
L.Boards={
	{id="Rating",title="RANKED",store="NinjaDuelRating"},
	{id="WeekRating",title="RANKED THIS WEEK",store="NinjaDuelWeekRating",weekly=true},
	{id="WeekWins",title="WINS THIS WEEK",store="NinjaDuelWeekWins",weekly=true},
	{id="Wins",title="RANKED WINS",store="NinjaDuelWins"},
	{id="Run",title="WINS IN A ROW",store="NinjaDuelBestRun"},
	{id="WeekRun",title="WINS IN A ROW THIS WEEK",store="NinjaDuelWeekRun",weekly=true},
	{id="Merit",title="MERIT",store="NinjaDuelMerit"},
	{id="Exam",title="THE WEEK'S TOURNAMENT",store="NinjaDuelExam",exam=true,readOnly=true},
	{id="Rooftops",title="ROOFTOP RACE",store="NinjaDuelRooftops",ascending=true,time=true},
}
-- (23/11, step 4, DEC-048: « des classements par kit ») one board per kit of
-- the eight: its mastery, all time (Server/Progression submits it at every
-- gain). Titled with the CM's title (Shared/KitTexts), `kit` for the screens.
do
	local okR,Beta=pcall(function() return require(Shared.BetaRoster) end)
	local okT,KitTexts=pcall(function() return require(Shared.KitTexts) end)
	for _,kit in (okR and Beta or {}) do
		local sheet=okT and KitTexts and KitTexts.Lines and KitTexts.Lines[kit]
		local title=(type(sheet)=="table" and sheet.title) or string.upper(kit)
		table.insert(L.Boards,{id="Kit_"..kit,title=title.." • XP",store="NinjaDuelKit_"..kit,kit=kit})
	end
end
L.ById={}
for _,b in L.Boards do L.ById[b.id]=b end

-- The week's key: its Monday (UTC), "YYYY-MM-DD".
function L.weekKey(t)
	local day=math.floor(t/86400)
	return Exam.key(day-((Exam.weekday(day)+6)%7))
end
-- The store's name of a board at time t.
function L.storeName(b,t)
	if b.weekly then return b.store.."_"..L.weekKey(t) end
	if b.exam then return b.store.."_"..Exam.latest(t).key end
	return b.store
end

function L.defaultServices()
	local svc={}
	local ds=nil
	if game.PlaceId~=0 then pcall(function() ds=game:GetService("DataStoreService") end) end
	svc.ordered=function(name)
		local store=nil
		if ds then pcall(function() store=ds:GetOrderedDataStore(name) end) end
		return store
	end
	svc.now=function() return os.time() end
	-- how many tables may be read now; math.huge where there is nothing to ask
	svc.budget=function()
		local left=math.huge
		if ds then pcall(function() left=ds:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetSortedAsync) end) end
		return left
	end
	svc.present=function(id) return Players:GetPlayerByUserId(id)~=nil end
	-- whether somebody here looks at that table: a kit's is for those who fight with it (« Your kit », Client/DuelTables)
	svc.wanted=function(b)
		if not b.kit then return true end
		local yes=false
		pcall(function()
			for _,h in require(script.Parent.Progression).handles do if h.data and h.data.kits and h.data.kits.selected==b.kit then yes=true end end
		end)
		return yes
	end
	svc.name=function(id)
		local p=Players:GetPlayerByUserId(id)
		if p then return p.Name end
		local name=nil
		pcall(function() name=Players:GetNameFromUserIdAsync(id) end)
		return name or ""
	end
	svc.publish=function(id,json)
		local RS=game:GetService("ReplicatedStorage")
		local folder=RS:FindFirstChild("NinjaDuelBoards")
		if not folder then folder=Instance.new("Folder");folder.Name="NinjaDuelBoards";folder.Parent=RS end
		local value=folder:FindFirstChild(id)
		if not value then value=Instance.new("StringValue");value.Name=id;value.Parent=folder end
		value.Value=json
	end
	svc.encode=function(data) return game:GetService("HttpService"):JSONEncode(data) end
	svc.spawn=function(fn,...) task.spawn(fn,...) end
	svc.every=function(seconds,fn) task.spawn(function() while true do pcall(fn);task.wait(seconds) end end) end
	return svc
end

function L.new(svc)
	return setmetatable({svc=svc or L.defaultServices(),here={},names={},tops={},deep={},readAt={}},L)
end

-- (19/12, audit du code P2: « here/names, anciennes périodes, jamais purgés »)
-- the boards of a period gone (a day, a week ago) leave memory; so do the
-- names nobody of the current periods has.
function L:prune()
	local now=self.svc.now()
	local current={}
	for _,b in L.Boards do current[L.storeName(b,now)]=true end
	for key in self.here do if not current[key] then self.here[key]=nil end end
	local keep={}
	for _,rows in self.here do for id in rows do keep[id]=true end end
	-- (27/12: it looked for them in the table itself and not in its rows: every name was asked of Roblox again each minute)
	for _,top in self.tops do for _,row in top.rows do keep[row.id]=true end end
	for id in self.names do if not keep[id] then self.names[id]=nil end end
end
-- What the store said of him, when it is still about this week.
local function said(self,b,key,id)
	local deep=self.deep[b.id]
	if deep and deep.key==key then for _,q in deep.list do if q.id==id then return q.value end end end
	return 0
end
local function remember(self,b,player,value,how)
	local key=L.storeName(b,self.svc.now())
	self.here[key]=self.here[key] or {}
	local row=self.here[key][player.UserId]
	local old=if how=="set" then 0 else math.max(row and row.value or 0,said(self,b,key,player.UserId))
	local new=if how=="add" then old+value elseif how=="best" then math.max(old,value) else value
	self.here[key][player.UserId]={name=player.Name,value=new,how=how,at=self.svc.now()}
	self.names[player.UserId]=player.Name
	return key,new
end
-- (27/12) What he has just done is on the table of this village at once: he does not wait for it to be read again.
local function atOnce(self,b)
	if self.deep[b.id] then self.svc.spawn(function() self:publish(b.id) end) end
end
-- A board's value for him (set: his current value).
function L:submit(id,player,value)
	local b=L.ById[id]
	if not b or b.readOnly or type(value)~="number" or player.UserId<=0 then return end
	local key,new=remember(self,b,player,math.floor(value),"set")
	atOnce(self,b)
	local store=self.svc.ordered(key)
	if store then self.svc.spawn(function() pcall(function() store:SetAsync(tostring(player.UserId),new) end) end) end
end
-- Adds to his value (WeekWins).
function L:add(id,player,amount)
	local b=L.ById[id]
	if not b or b.readOnly or type(amount)~="number" or player.UserId<=0 then return end
	local key=remember(self,b,player,math.floor(amount),"add")
	atOnce(self,b)
	local store=self.svc.ordered(key)
	if store then
		self.svc.spawn(function()
			pcall(function() store:UpdateAsync(tostring(player.UserId),function(old) return (tonumber(old) or 0)+math.floor(amount) end) end)
		end)
	end
end
-- His best at something: written when it is more than what was there (the runs of wins).
function L:best(id,player,value)
	local b=L.ById[id]
	if not b or b.readOnly or type(value)~="number" or value<1 or player.UserId<=0 then return end
	local n=math.floor(value)
	local key=remember(self,b,player,n,"best")
	atOnce(self,b)
	local store=self.svc.ordered(key)
	if store then
		self.svc.spawn(function()
			pcall(function() store:UpdateAsync(tostring(player.UserId),function(old) if (tonumber(old) or 0)>=n then return nil end return n end) end)
		end)
	end
end
-- A table someone else writes (the week's tournament: Server/WeeklyExam): what he has just done is on this village's at once.
function L:mark(id,player,value)
	local b=L.ById[id]
	if not b or type(value)~="number" or value<1 or player.UserId<=0 then return end
	remember(self,b,player,math.floor(value),"best")
	atOnce(self,b)
end
-- What a ranked duel changes on the tables. `r`: his record (Shared/Ranked), after it.
function L:ranked(player,r,won)
	self:submit("Rating",player,r.rating);self:submit("WeekRating",player,r.rating);self:submit("Wins",player,r.wins)
	if won then self:add("WeekWins",player,1);self:best("Run",player,r.best or 0);self:best("WeekRun",player,r.run or 0) end
end

-- Asks a board's store for its first hundred. One that does not answer changes nothing: what it said before still stands.
function L:read(id)
	local b=L.ById[id]
	local now=self.svc.now()
	local key=L.storeName(b,now)
	local store=self.svc.ordered(key)
	local deep=self.deep[id]
	if not (deep and deep.key==key) then deep={key=key,list={}} end
	if store then
		local ok,page=pcall(function() return store:GetSortedAsync(b.ascending==true,L.DEEP):GetCurrentPage() end)
		if ok and page then
			deep={key=key,list={},at=now}
			for _,row in page do
				local who=tonumber(row.key)
				if who then table.insert(deep.list,{id=who,value=tonumber(row.value) or 0}) end
			end
		end
	end
	self.deep[id]=deep
end
-- A board as it stands: what its store said, and what happened in this village since (all of it where there is no store).
L.LATE=10 -- s: what is written takes a moment to be read
function L:standing(id)
	local b=L.ById[id]
	local now=self.svc.now()
	local key=L.storeName(b,now)
	local deep=self.deep[id]
	if deep and deep.key~=key then deep=nil end
	local list,by={},{}
	for _,q in deep and deep.list or {} do
		local row={id=q.id,value=q.value}
		by[q.id]=row;table.insert(list,row)
	end
	for who,q in self.here[key] or {} do
		-- (read after he did it, and later than it takes: the store knows, he may have done more somewhere else)
		if deep and deep.at and q.at<deep.at-L.LATE then continue end
		local row=by[who]
		if not row then row={id=who,value=q.value};by[who]=row;table.insert(list,row)
		elseif q.how=="set" then row.value=q.value
		else row.value=math.max(row.value,q.value) end
	end
	table.sort(list,function(a,c)
		if a.value~=c.value then return if b.ascending then a.value<c.value else a.value>c.value end
		return a.id<c.id
	end)
	local rows,places={},nil
	for i,q in list do
		if i<=L.TOP then
			local name=self.names[q.id] or self.svc.name(q.id)
			self.names[q.id]=name
			rows[i]={rank=i,id=q.id,name=name,value=q.value,text=if b.time then require(Shared.Solo).clock(q.value) else nil}
		elseif i<=L.DEEP and self.svc.present and self.svc.present(q.id) then
			places=places or {};places[tostring(q.id)]={i,q.value}
		end
	end
	return {id=b.id,title=b.title,rows=rows,at=now,places=places}
end
function L:publish(id)
	local ok,top=pcall(function() return self:standing(id) end)
	if not ok then return end
	self.tops[id]=top
	pcall(function() self.svc.publish(id,self.svc.encode(top)) end)
end
-- The board, asked again (the suite's own way in).
function L:top(id) self:read(id);return self:standing(id) end
function L:refresh()
	pcall(self.prune,self)
	-- (the one read longest ago first; those Roblox does not let it read now come first the next time)
	local turn=table.clone(L.Boards)
	local place={};for i,b in L.Boards do place[b.id]=i end
	table.sort(turn,function(a,c)
		local x,y=self.readAt[a.id] or 0,self.readAt[c.id] or 0
		if x~=y then return x<y end
		return place[a.id]<place[c.id]
	end)
	self.round=(self.round or 0)+1
	for _,b in turn do
		if self.svc.wanted and not self.svc.wanted(b) then continue end
		if self.svc.budget and self.svc.budget()<=L.KEEP then break end
		self.readAt[b.id]=self.round
		self:read(b.id)
		self:publish(b.id)
	end
end

function L:run()
	if self.svc.every then self.svc.every(L.REFRESH,function() self:refresh() end) end
	return self
end
L.current=nil
function L.begin()
	if not L.current then L.current=L.new():run() end
	return L.current
end

return L
