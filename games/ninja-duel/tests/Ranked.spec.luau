-- The ladder, merit and the leaderboards (20/11, DEC-043, étape 1 « Ça se
-- voit, et on se compare »): the rating and its six ranks (Shared/Ranked),
-- merit and its auras (Shared/Merit), kept in the profile, moved by every
-- duel between two players (Progression.rankedDuel), seen by everybody
-- (NinjaRank, NinjaRating, NinjaAura), and the boards' top 10 (Server/
-- Leaderboards). Headless; the emblems and the auras are Studio checks.
local H=require("./Harness")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local Ranked=H.load("Shared/Ranked")
local Merit=H.load("Shared/Merit")
local S=H.load("Server/ProfileSchema")
local Repo=H.load("Server/ProfileRepository")
local Config=H.load("Shared/Config")

test("the rating: everybody at 1000, a win gains what the loser loses, an upset gains more",function()
	assert(Ranked.START==1000 and Ranked.rank(1000).name=="ACADEMY")
	local even=Ranked.after(1000,1000,true,0)
	assert(even==1024,"a first even win: "..even)
	assert(Ranked.after(1000,1000,false,0)==976,"a first even loss")
	assert(Ranked.after(1000,1000,true,20)==1016,"an even win after the first ten")
	local upset=Ranked.after(1000,1400,true,20)-1000
	local expected=Ranked.after(1400,1000,true,20)-1400
	assert(upset>20 and expected>=1 and expected<10,"upset "..upset..", expected "..expected)
	assert(Ranked.after(0,2000,false,30)==0,"below 0")
	assert(math.abs(Ranked.expected(1200,1000)+Ranked.expected(1000,1200)-1)<1e-9)
end)

test("six ranks read at a glance, in order, each with its emblem and the next one's distance",function()
	local names={}
	for i,r in Ranked.Ranks do
		table.insert(names,r.name)
		if i>1 then assert(r.from>Ranked.Ranks[i-1].from,"ranks out of order") end
		assert(type(r.emblem)=="string")
	end
	assert(table.concat(names," ")=="ACADEMY GENIN CHUNIN JONIN ANBU KAGE",table.concat(names," "))
	assert(Ranked.rank(1099).name=="ACADEMY" and Ranked.rank(1100).name=="GENIN" and Ranked.rank(2500).name=="KAGE")
	-- (26/12) what a win over that rank pays goes with it: the server reads it there
	for _,r in Ranked.Ranks do assert(r.win>0 and Ranked.rank(r.from).win==r.win,"what a win over a "..r.name.." pays is lost on the way") end
	local v=Ranked.view({rating=1080,games=3,wins=3,peak=1080})
	assert(v.rank.name=="ACADEMY" and v.next.name=="GENIN" and v.next.need==20,"the view")
	assert(Ranked.view({rating=2100,games=90,wins=70,peak=2150}).next==nil,"KAGE has a next rank")
	local r=Ranked.new()
	local result
	for _=1,5 do result=Ranked.record(r,1000,true) end
	assert(result.rankUp and result.rank.name=="GENIN","five even wins from 1000: "..r.rating)
	assert(string.find(Ranked.line(result),"NEW RANK: GENIN"),Ranked.line(result))
	assert(Ranked.valid(r) and not Ranked.valid({rating=1000,games=1,wins=2,peak=1000}))
end)

test("merit: 1 point a win against the AI, 3 against a player; three auras kept once reached",function()
	local m=Merit.new()
	for _=1,24 do Merit.record(m,false) end
	assert(Merit.tier(m.points)==0)
	local r=Merit.record(m,false)
	assert(r.tierUp and r.tier==1 and string.find(Merit.line(r),"EMBER AURA"),"the first aura at 25")
	r=Merit.record(m,true)
	assert(r.gained==3 and m.pvpWins==1 and not r.tierUp)
	assert(Merit.view(m).next.name=="STORM AURA" and Merit.view(m).next.need==100-28)
	assert(Merit.valid(m) and not Merit.valid({points=1,wins=1,pvpWins=2}))
end)

test("the profile keeps both: rankedResult and meritAdd, checked",function()
	local p=S.new("dev_ranked")
	assert(S.validate(p),"a profile without them")
	local function run(kind,args) local np,r=S.apply(p,p.sequence+1,kind,args);p=np;return r end
	local r=run("rankedResult",{opponent=1000,won=true})
	assert(r.after==1024 and p.ranked.games==1 and p.ranked.wins==1)
	r=run("meritAdd",{pvp=true})
	assert(r.points==3 and p.merit.pvpWins==1)
	assert(S.validate(p))
	assert(not pcall(S.apply,p,p.sequence+1,"rankedResult",{opponent=-5,won=true}),"a negative rating")
	assert(not pcall(S.apply,p,p.sequence+1,"rankedResult",{opponent=1000,won="yes"}),"a result that is not a boolean")
	local bad=S.copy(p);bad.ranked.rating=1.5
	assert(not S.validate(bad))
end)

-- Progression on a memory store, with players that carry attributes.
local getService=H.envBase.game.GetService
local owners=0
H.envBase.game.GetService=function(g,name)
	if name=="HttpService" then return {GenerateGUID=function() owners+=1;return "server-"..owners end} end
	return getService(g,name)
end
local function fakePlayer(id)
	local attrs={}
	return {UserId=id,Name="P"..id,DisplayName="P"..id,Parent=H.Players,
		SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
end

test("a duel between two players moves both ratings; everybody sees the rank; a player not loaded is skipped",function()
	local Progression=H.load("Server/Progression")
	local L=H.load("Server/Leaderboards")
	Config.Progression.Enabled=true
	Progression.repo=nil;Progression.init(Repo.memoryStore())
	local a,b,c=fakePlayer(901),fakePlayer(902),fakePlayer(903)
	assert(Progression.load(a) and Progression.load(b),"profiles")
	assert(a:GetAttribute("NinjaRank")=="ACADEMY" and a:GetAttribute("NinjaRating")==1000 and a:GetAttribute("NinjaAura")==0,"badges at load")
	-- the boards, on this server only
	local published={}
	L.current=L.new({ordered=function() return nil end,now=function() return 1795200000 end,name=function(id) return "N"..id end,
		publish=function(id,json) published[id]=json end,encode=function(t) return t end,spawn=function(fn,...) fn(...) end})
	local out=Progression.rankedDuel(a,b)
	assert(out[a].after==1024 and out[b].after==976,"the ratings")
	assert(a:GetAttribute("NinjaRating")==1024 and b:GetAttribute("NinjaRating")==976)
	assert(a:GetAttribute("NinjaRun")==1 and b:GetAttribute("NinjaRun")==0,"his wins in a row, for the page of the players online")
	local duels=1
	while a:GetAttribute("NinjaRating")<1100 and duels<12 do Progression.rankedDuel(a,b);duels+=1 end
	assert(a:GetAttribute("NinjaRank")=="GENIN","rank over the head: "..tostring(a:GetAttribute("NinjaRank")))
	assert(Progression.view(a).ranked.rank.name=="GENIN","the view")
	-- a player whose profile is not loaded: skipped, the other still moves
	local r=Progression.rankedDuel(a,c)
	assert(r[a] and r[c]==nil,"a player not loaded")
	-- merit: a won duel against a player
	local d=Progression.counted(a,nil,true,true)
	assert(d.merit and d.merit.gained==3,"merit against a player")
	d=Progression.counted(b,nil,true,false)
	assert(d.merit and d.merit.gained==1,"merit against the AI")
	-- the boards
	L.current:refresh()
	local rating=published.Rating
	assert(rating and rating.rows[1].id==901 and rating.rows[1].value==a:GetAttribute("NinjaRating") and rating.rows[2].id==902,"the ranked board")
	assert(published.WeekWins.rows[1].id==901 and published.WeekWins.rows[1].value==duels+1,"wins this week: "..tostring(published.WeekWins.rows[1] and published.WeekWins.rows[1].value))
	-- (27/12, the DESIGN's « classement ») all his wins, his best run of them, the longest of this week; none for who won none
	assert(published.Wins.rows[1].id==901 and published.Wins.rows[1].value==duels+1 and published.Run.rows[1].value==duels+1 and published.WeekRun.rows[1].value==duels+1 and #published.Run.rows==1,"wins and runs: "..tostring(published.Run.rows[1] and published.Run.rows[1].value))
	Progression.rankedDuel(b,a);L.current:refresh();assert(published.Run.rows[1].value==duels+1 and published.Run.rows[2].id==902 and published.Run.rows[2].value==1,"a duel lost took his best run away")
	assert(Progression.view(a).ranked.run==0 and Progression.view(a).ranked.best==duels+1)
	-- (27/12) his best time over the roofs, for his own line of that table
	assert(Progression.view(a).race==0);assert(Progression.solo(a,"race",{time=4231}) and Progression.view(a).race==4231,tostring(Progression.view(a).race))
	-- he comes into another village: all his wins and his best run are on its tables, whoever fought before they were kept too
	Progression.release(a);local other=L.new(L.current.svc);L.current=other
	assert(Progression.load(a));local wins=other:standing("Wins").rows;assert(#wins==1 and wins[1].id==901 and wins[1].value==duels+1 and other:standing("Run").rows[1].value==duels+1 and #other:standing("WeekWins").rows==0)
	Progression.load(c);assert(#other:standing("Wins").rows==1 and #other:standing("Run").rows==1,"who has never won is on the table of wins")
	assert(published.Merit.rows[1].value==3 and published.Exam and published.Streak==nil,"merit and the week's boards; no days in a row")
	L.current=nil
	Config.Progression.Enabled=false
end)

test("the boards: weekly keys, the store's top 10, nothing written by a test player",function()
	local L=H.load("Server/Leaderboards")
	local Exam=H.load("Shared/Exam")
	-- 20/11/2026 is a Friday: its week starts Monday 16/11
	local friday=Exam.daysFrom(2026,11,20)*86400+3600
	assert(L.weekKey(friday)=="2026-11-16" and L.weekKey(Exam.daysFrom(2026,11,16)*86400)=="2026-11-16" and L.weekKey(Exam.daysFrom(2026,11,22)*86400+80000)=="2026-11-16")
	assert(L.storeName(L.ById.WeekWins,friday)=="NinjaDuelWeekWins_2026-11-16" and L.storeName(L.ById.Rating,friday)=="NinjaDuelRating")
	local stores={}
	local function ordered(name)
		stores[name]=stores[name] or {data={},SetAsync=function(self,k,v) self.data[k]=v end,UpdateAsync=function(self,k,fn) local v=fn(self.data[k]);if v~=nil then self.data[k]=v end end,
			GetSortedAsync=function(self,asc,n)
				local rows={}
				for k,v in self.data do table.insert(rows,{key=k,value=v}) end
				table.sort(rows,function(x,y) return x.value>y.value end)
				local page={}
				for i=1,math.min(n,#rows) do page[i]=rows[i] end
				return {GetCurrentPage=function() return page end}
			end}
		return stores[name]
	end
	local l=L.new({ordered=ordered,now=function() return friday end,name=function(id) return "N"..id end,publish=function() end,encode=function(t) return t end,spawn=function(fn,...) fn(...) end})
	for i=1,14 do l:submit("Rating",fakePlayer(100+i),1000+i*10) end
	l:submit("Rating",fakePlayer(-1),5000)
	-- (a best is written when it is one; a loss moves the rating and no run)
	l:best("Run",fakePlayer(101),4);l:best("Run",fakePlayer(101),2);l:best("Run",fakePlayer(102),0);l:best("Run",fakePlayer(-1),9);assert(stores.NinjaDuelBestRun.data["101"]==4 and stores.NinjaDuelBestRun.data["102"]==nil and stores.NinjaDuelBestRun.data["-1"]==nil)
	l:ranked(fakePlayer(101),{rating=1010,wins=6,run=0,best=4},false);assert(stores["NinjaDuelWeekRating_2026-11-16"].data["101"]==1010 and stores.NinjaDuelWins.data["101"]==6 and not stores["NinjaDuelWeekRun_2026-11-16"] and not stores["NinjaDuelWeekWins_2026-11-16"])
	l:ranked(fakePlayer(101),{rating=1110,wins=7,run=5,best=5},true);assert(stores["NinjaDuelWeekRun_2026-11-16"].data["101"]==5 and stores.NinjaDuelBestRun.data["101"]==5 and stores["NinjaDuelWeekWins_2026-11-16"].data["101"]==1 and stores.NinjaDuelRating.data["101"]==1110)
	assert(not stores.NinjaDuelStreak,"the old table of days in a row is written again")
	l:submit("Rating",fakePlayer(101),1010)
	l:submit("Exam",fakePlayer(7),99)
	local top=l:top("Rating")
	assert(#top.rows==10 and top.rows[1].id==114 and top.rows[1].rank==1 and top.rows[10].id==105,"the top 10")
	for _,row in top.rows do assert(row.id>0,"a test player on the board") end
	assert(stores["NinjaDuelExam_"..Exam.latest(friday).key]==nil or next(stores["NinjaDuelExam_"..Exam.latest(friday).key].data)==nil,"the exam board written by the boards")
end)

-- (27/12) « L'envie de faire plus de matchs »: his name is on the table when he comes back from the duel, not a minute later.
test("a duel is on the village's tables at once: up, down, added to what the store had; what is read later, and done elsewhere, stands",function()
	local L=H.load("Server/Leaderboards")
	local data,said={},{}
	local t=1795200000
	local writes=true
	local function ordered(name)
		data[name]=data[name] or {}
		return {SetAsync=function(_,k,v) if writes then data[name][k]=v end end,UpdateAsync=function(_,k,fn) if writes then local v=fn(data[name][k]);if v~=nil then data[name][k]=v end end end,GetSortedAsync=function(_,up,n)
			local rows={};for k,v in data[name] do table.insert(rows,{key=k,value=v}) end
			table.sort(rows,function(x,y) if x.value~=y.value then if up then return x.value<y.value end return x.value>y.value end return x.key<y.key end)
			local page={};for i=1,math.min(n,#rows) do page[i]=rows[i] end
			return {GetCurrentPage=function() return page end}
		end}
	end
	local here={[500]=true}
	local l=L.new({ordered=ordered,now=function() return t end,name=function(id) return "N"..id end,present=function(id) return here[id]==true end,publish=function(id,q) said[id]=q end,encode=function(q) return q end,spawn=function(fn,...) fn(...) end})
	local me=fakePlayer(500)
	local week=L.weekKey(t)
	data.NinjaDuelRating={};for i=1,120 do data.NinjaDuelRating[tostring(1000+i)]=3000-i*10 end
	data["NinjaDuelWeekWins_"..week]={["500"]=3,["1001"]=5,["1002"]=4}
	-- (nothing is said of a table nobody has read yet: he would be alone on it)
	writes=false;l:submit("Rating",me,2500);assert(said.Rating==nil)
	l.here={};l:refresh();writes=false
	-- the thirteenth, then the fifth, then lower: his place, and the others each move by one
	l:submit("Rating",me,2875);assert(said.Rating.places["500"][1]==13 and said.Rating.places["500"][2]==2875 and #said.Rating.rows==10,"thirteenth")
	l:submit("Rating",me,2955);assert(said.Rating.places==nil and said.Rating.rows[5].id==500 and said.Rating.rows[5].rank==5 and said.Rating.rows[5].name=="P500" and said.Rating.rows[6].id==1005 and #said.Rating.rows==10,"fifth")
	l:submit("Rating",me,2895);assert(said.Rating.rows[10].id==1010 and said.Rating.rows[10].name=="N1010" and said.Rating.places["500"][1]==11,"a duel lost: he goes down")
	l:submit("Rating",me,2000);assert(said.Rating.places["500"][1]==100 or said.Rating.places["500"][1]==101)
	l:submit("Rating",me,1500);assert(said.Rating.places==nil,"past the hundred nobody knows his place")
	-- a win is added to what the store had
	l:add("WeekWins",me,1);assert(said.WeekWins.rows[2].id==500 and said.WeekWins.rows[2].value==4 or said.WeekWins.rows[3].id==500 and said.WeekWins.rows[3].value==4,"three and one")
	l:add("WeekWins",me,1);l:add("WeekWins",me,1);assert(said.WeekWins.rows[1].id==500 and said.WeekWins.rows[1].value==6)
	-- read again a moment later, before what he did can be read: he is still there; a minute later the store knows best
	t+=3;l:refresh();assert(said.WeekWins.rows[1].id==500 and said.WeekWins.rows[1].value==6,"lost while the store catches up")
	data["NinjaDuelWeekWins_"..week]["500"]=9;data.NinjaDuelRating["500"]=2985;t+=60;l:refresh()
	assert(said.WeekWins.rows[1].value==9 and said.Rating.rows[2].id==500 and said.Rating.rows[2].value==2985,"what he did elsewhere since")
	l:add("WeekWins",me,1);assert(said.WeekWins.rows[1].value==10)
	-- (the store has him higher: a duel he has just lost is what is true)
	l:submit("Rating",me,2965);assert(said.Rating.rows[4].id==500 and said.Rating.rows[4].value==2965,"a duel lost is not seen")
	-- his best run is a best
	l:best("Run",me,4);l:best("Run",me,2);l:best("Run",fakePlayer(501),0);assert(said.Run.rows[1].value==4 and #said.Run.rows==1)
	-- (told before the table was read: the store's own is higher)
	local late=L.new(l.svc);data.NinjaDuelMerit={["500"]=40};late:best("Merit",me,7);late:refresh();assert(late.tops.Merit.rows[1].value==40)
	-- this week's longest run is this week's, not his best ever
	l:ranked(me,{rating=2965,wins=40,run=2,best=9},true);assert(said.WeekRun.rows[1].value==2 and said.Run.rows[1].value==9 and said.Wins.rows[1].value==40)
	-- a new week: a new table, with him alone on it
	t+=8*86400;l:add("WeekWins",me,1);assert(#said.WeekWins.rows==1 and said.WeekWins.rows[1].value==1,"last week's wins are counted in this one")
	-- the race: the fastest first
	l:submit("Rooftops",me,4231);l:submit("Rooftops",fakePlayer(501),3900);assert(said.Rooftops.rows[1].id==501 and said.Rooftops.rows[2].text=="0:42.31")
end)

-- (23/11, step 4, DEC-048) « des classements par kit »: one mastery board per kit
test("a board per kit of the eight: its mastery, titled with the CM's title",function()
	local L=H.load("Server/Leaderboards")
	local Beta=H.load("Shared/BetaRoster")
	for _,kit in Beta do
		local b=L.ById["Kit_"..kit]
		assert(b and b.kit==kit and b.store=="NinjaDuelKit_"..kit and string.find(b.title,"XP",1,true),"no board for "..kit)
	end
	assert(string.find(L.ById.Kit_Flashstep.title,"THE YELLOW FLASH",1,true),"Minato's board: "..L.ById.Kit_Flashstep.title)
	local l=L.new({ordered=function() return nil end,now=function() return 0 end,name=function(id) return "N"..id end,publish=function() end,encode=function(t) return t end,spawn=function(fn,...) fn(...) end})
	l:submit("Kit_Sand",fakePlayer(201),420);l:submit("Kit_Sand",fakePlayer(202),900);l:submit("Kit_Lion",fakePlayer(203),50)
	local top=l:top("Kit_Sand")
	assert(#top.rows==2 and top.rows[1].id==202 and top.rows[1].value==900,"Gaara's board")
end)

-- (27/12) A server alone with one player may read seven tables a minute; there are sixteen.
test("the boards are read in turn, as many as Roblox lets it: none is forgotten, none is emptied by a reading that failed, a name is asked once; his place in the first hundred",function()
	local L=H.load("Server/Leaderboards")
	local asked,read,down,left={},{},{},math.huge
	local data={}
	local function ordered(name)
		data[name]=data[name] or {}
		return {SetAsync=function(_,k,v) data[name][k]=v end,UpdateAsync=function() end,GetSortedAsync=function(_,up,n)
			assert(n==100 and not up==(name~="NinjaDuelRooftops"),"how it is read");left-=1;read[name]=(read[name] or 0)+1
			if down[name] then error("throttled") end
			local rows={};for k,v in data[name] do table.insert(rows,{key=k,value=v}) end
			table.sort(rows,function(x,y) if up then return x.value<y.value end return x.value>y.value end)
			local page={};for i=1,math.min(n,#rows) do page[i]=rows[i] end
			return {GetCurrentPage=function() return page end}
		end}
	end
	local said={}
	local here={[113]=true,[104]=true,[111]=true}
	local l=L.new({ordered=ordered,now=function() return 1795200000 end,name=function(id) asked[id]=(asked[id] or 0)+1;return "N"..id end,present=function(id) return here[id]==true end,budget=function() return left end,
		publish=function(id,t) said[id]=t end,encode=function(t) return t end,spawn=function(fn,...) fn(...) end})
	for i=1,14 do data.NinjaDuelRating=data.NinjaDuelRating or {};data.NinjaDuelRating[tostring(100+i)]=2000-i*10 end
	-- one player: seven of them, one kept back
	left=7;l:refresh()
	local n=0;for _ in said do n+=1 end;assert(n==6 and said.Rating and said.WeekWins and left==1,"read the first time: "..n)
	assert(#said.Rating.rows==10 and said.Rating.rows[1].id==101,"the ten")
	assert(said.Rating.places["113"][1]==13 and said.Rating.places["113"][2]==1870 and said.Rating.places["111"][1]==11 and said.Rating.places["104"]==nil and said.Rating.places["112"]==nil and said.WeekWins.places==nil,"the place of who is here and comes after the ten")
	left=7;l:refresh();left=7;l:refresh();n=0;for _ in said do n+=1 end;assert(n==#L.Boards,"a table nobody read: "..n)
	for name,k in read do assert(k<=2,name.." read "..k.." times while others waited") end
	-- a kit's table is read for those who fight with it
	local kits=0;for _,b in L.Boards do if b.kit then kits+=1 end end
	l.svc.wanted=function(b) return b.kit==nil or b.kit=="Sand" end;left=99;table.clear(said);l:refresh();n=0;for _ in said do n+=1 end
	assert(n==#L.Boards-kits+1 and said.Kit_Sand and not said.Kit_Lion,"read: "..n);l.svc.wanted=nil
	-- (nothing left at all: it waits)
	left=1;table.clear(said);l:refresh();assert(next(said)==nil)
	-- a name is asked once
	left=99;for _=1,3 do l:refresh() end;assert(asked[101]==1 and asked[110]==1 and asked[111]==nil,"asked "..tostring(asked[101]).." times")
	-- a reading that fails: what was there stands; when it answers again, what it says
	down.NinjaDuelRating=true;said.Rating=nil;l:refresh();assert(#said.Rating.rows==10 and said.Rating.rows[1].value==1990 and said.Rating.places["113"][1]==13,"one that failed emptied the table")
	down.NinjaDuelRating=nil;l:refresh();assert(said.Rating.rows[1].value==1990)
	-- a store that has never answered: at least who is here
	local fresh=L.new(l.svc);down.NinjaDuelMerit=true;said.Merit=nil;fresh:submit("Merit",fakePlayer(113),7);fresh:refresh();assert(#said.Merit.rows==1 and said.Merit.rows[1].id==113)
	-- (a file in Studio: no store, this village alone, and his place too)
	local alone=L.new({ordered=function() return nil end,now=function() return 0 end,present=function(id) return here[id]==true end,publish=function(id,t) said[id]=t end,encode=function(t) return t end,spawn=function(fn,...) fn(...) end})
	for i=1,14 do alone:submit("Rating",fakePlayer(100+i),2000-i*10) end
	alone:refresh();assert(#said.Rating.rows==10 and said.Rating.places["113"][1]==13 and said.Rating.places["113"][2]==1870 and said.Rating.places["111"][1]==11)
end)

test("the duel body wears its player's aura, quietly; no aura below the first tier",function()
	local players={[901]={GetAttribute=function(_,k) if k=="NinjaAura" then return 2 end end},[902]={GetAttribute=function() return 0 end}}
	H.envBase.game.GetService=function(g,name)
		if name=="Players" then return {GetPlayerByUserId=function(_,id) return players[id] end} end
		return getService(g,name)
	end
	local DuelAuras=H.load("Client/DuelAuras")
	local worn=nil
	local function body(id) return {Parent={},GetAttribute=function(_,k) if k=="Avatar" then return id end end} end
	assert(DuelAuras.dress(body(901),function(_,tier,quiet) worn={tier,quiet} end) and worn[1]==2 and worn[2]==true,"the aura or its quiet")
	worn=nil
	assert(not DuelAuras.dress(body(902),function() worn=true end) and worn==nil,"an aura below the first tier")
	H.envBase.game.GetService=getService
end)

print(string.format("NinjaDuel the ladder, merit and the boards (DEC-043): %d PASS",passed))
