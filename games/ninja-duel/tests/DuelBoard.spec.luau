-- (23/12, the playtest F83–F88, F177) The page of duels (Client/DuelBoard): its
-- places at every window size, a phone's included; who it opens on, what its
-- buttons do for a new player and for one with kits; what a win gives. The look
-- is a Studio check.
local H=require("./Harness")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local B=H.load("Client/DuelBoard")
local Roster=H.load("Shared/BetaRoster")
local FirstMinute=H.load("Shared/FirstMinute")
local function v(x,y) return {X=x,Y=y} end
local function hit(a,b) return a.x<b.x+b.w-.01 and b.x<a.x+a.w-.01 and a.y<b.y+b.h-.01 and b.y<a.y+a.h-.01 end

test("every window: the page fits, its parts are inside and apart, its buttons fit a finger",function()
	for _,s in {{2560,1440},{1920,1080},{1366,768},{1280,720},{978,651},{1024,768},{844,390,true},{932,430,true},{667,375,true}} do
		local L=B.layout(v(s[1],s[2]))
		local at=s[1].."x"..s[2]
		assert(L.W*L.scale<=s[1] and L.H*L.scale<=s[2],"the page is wider or taller than "..at)
		assert(L.compact==(s[2]<560 or s[1]<900),"the wrong layout at "..at)
		local parts={you=L.you,mid=L.mid,him=L.him,close={x=L.close.x,y=L.close.y,w=L.close.w,h=L.close.h},
			tabs={x=L.tabs.x,y=L.tabs.y,w=#B.TABS*L.tabs.w+(#B.TABS-1)*L.tabs.gap,h=L.tabs.h}}
		for a,p in parts do
			assert(p.x>=0 and p.y>=0 and p.x+p.w<=L.W and p.y+p.h<=L.H,a.." off the page at "..at)
			for b,q in parts do assert(a==b or not hit(p,q),a.." over "..b.." at "..at) end
		end
		assert(L.title.x+L.title.size*1.8<=L.tabs.x,"the title under the tabs at "..at)
		-- the tables: enough rows, and his own under them, inside the page
		local most,R=B.rowsIn(L)
		assert(most>=(if L.compact then 6 else 9),"only "..most.." rows at "..at)
		assert(R.top+(most+1)*(R.h+R.gap)+8<=L.mid.h+10,"his own row falls off the page at "..at)
		-- the eight, the levels under them, in the middle column
		local bottom=0
		for i,c in B.cells(L,#Roster) do
			assert(c.x>=0 and c.x+c.w<=L.mid.w,"cell "..i.." off its column at "..at);bottom=math.max(bottom,c.y+c.h)
			assert(c.h>=L.cell.face+30,"no room for a name under a face at "..at)
		end
		assert(bottom<=L.level.y-(if L.level.label>0 then 34 else 0) and L.level.y+L.level.h+30<=L.mid.h,"the levels over the eight, or off the page, at "..at)
		-- the rival: his body keeps the most of his column
		local body=L.him.h-L.second.h-10-L.fight.h-(L.name+L.line*2+26)-6
		assert(body>=L.him.h*.36,"no room for the rival at "..at.." ("..body..")")
		if s[3] then
			-- (a phone: 44 px under the thumb, letters over 11)
			for name,h in {fight=L.fight.h,second=L.second.h,level=L.level.h,kit=L.kit.h,tabs=L.tabs.h,close=L.close.h} do
				assert(h*L.scale>=(if s[1]>=800 then 40 else 34),name.." is "..math.floor(h*L.scale).." px tall on "..at)
			end
			assert(L.line*L.scale>=(if s[1]>=800 then 12 else 9.5) and L.fight.size*L.scale>=18,"letters too small on "..at)
		end
	end
end)

test("a new player: no kit, no fight; his first duel against its rival; then whom he wants",function()
	local a=B.actions({state="ready",needStarter=true,owned={}},"Lion","easy")
	assert(a.main.off and a.main.send==nil and a.second==nil and a.main.note,"a fight without a kit")
	local kits={state="ready",starter="Leaf",selected="Leaf",owned={Leaf=true},mastery={}}
	assert(B.kitOf(kits)=="Leaf" and B.rivalOf(kits)==FirstMinute.rival("Leaf"),"his first duel's rival")
	a=B.actions(kits,FirstMinute.rival("Leaf"),"hard")
	assert(a.main.label=="YOUR FIRST DUEL" and a.main.send[1]=="First" and a.main.send[2].player=="Leaf")
	kits.mastery.Leaf=40
	a=B.actions(kits,"Lion","hard")
	assert(a.main.label=="FIGHT" and a.main.send[1]=="Start" and a.main.send[2].player=="Leaf" and a.main.send[2].bot=="Lion" and a.main.send[2].level=="hard")
	assert(a.second.label=="TRY HIS KIT" and a.second.send[1]=="Tutorial" and a.second.send[2].player=="Lion","a kit he does not have is tried in training")
	kits.owned.Lion=true
	assert(B.actions(kits,"Lion","easy").second.send[2].player=="Leaf","a kit he has: he trains with his own")
	-- (F84) never a kit he does not have, whatever was picked
	kits.selected="Mirage";assert(B.kitOf(kits)=="Lion" or B.kitOf(kits)=="Leaf","a locked kit as his: "..tostring(B.kitOf(kits)))
end)

test("it opens on the one the story points at, and never on himself",function()
	local kits={state="ready",starter="Leaf",selected="Leaf",owned={Leaf=true},mastery={Leaf=90},challenges8={beaten={Lion=true,Legion=true}}}
	local id=B.rivalOf(kits)
	assert(id~="Leaf" and id~="Lion" and id~="Legion" and table.find(Roster,id),"it opens on "..tostring(id))
end)

test("what a win gives is said before the fight, more when he is stronger",function()
	local easy,hard=B.reward("easy"),B.reward("hard")
	assert(string.find(easy,"XP",1,true) and string.find(easy,"Ryō",1,true),easy)
	assert(tonumber(string.match(hard,"%+(%d+) XP"))>=tonumber(string.match(easy,"%+(%d+) XP")),hard)
	for _,id in B.LEVELS do assert(B.LEVEL_WORD[id] and #B.LEVEL_LINE[id]<=40,id) end
end)

test("the ranking: his rank, how far the next is, the title it gives; every table says what it counts",function()
	local Ranked=H.load("Shared/Ranked")
	local new=B.rank({state="ready"})
	assert(new.name=="ACADEMY" and new.next=="GENIN" and new.need==100 and new.share>.8 and new.share<1,"a new player: "..new.name.." "..tostring(new.need))
	local r=Ranked.new();r.rating=1300;r.games=9;r.wins=6;r.peak=1300
	local v=B.rank({ranked=Ranked.view(r)})
	assert(v.name=="CHUNIN" and v.next=="JONIN" and v.need==150 and math.abs(v.share-.25)<1e-6,"1300 points: "..v.name)
	r.rating=2100;r.peak=2100
	v=B.rank({ranked=Ranked.view(r)})
	assert(v.name=="KAGE" and v.next==nil and v.share==1,"the last rank")
	for i=2,#Ranked.Ranks do assert(B.rankGift(i),"rank "..i.." gives no title") end
	local L=H.load("Server/Leaderboards")
	for _,t in B.TABLES do
		assert(t.id=="kit" or L.ById[t.id],t.id.." is no table of the server's")
		assert(#t.line>0 and #t.none>0 and #t.name<=9,t.id)
	end
end)

print("NinjaDuel the page of duels (23/12): "..passed.." PASS")
