-- (23/12, François: « dès qu'on a une amélioration possible […] on devrait
-- nous le faire comprendre à l'écran ») Shared/Gains: what he has just gained,
-- what he can do with it, what is close. Headless and pure: how it looks is
-- Client/GainFX, seen in Studio.
local H=require("./Harness")
H.envBase.Font=H.envBase.Font or setmetatable({new=function() return {} end},{})
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local Gains=H.load("Shared/Gains")
local Shop=H.load("Shared/Shop")
local Ranked=H.load("Shared/Ranked")
local Merit=H.load("Shared/Merit")
local Masters=H.load("Shared/Masters")

-- A view as Progression.view sends it.
local function view(o)
	o=o or {}
	local kit=o.kit or "Leaf"
	local mastery=o.mastery or 0
	local points=Masters.points(mastery)
	return {state=o.state or "ready",owned={[kit]=true},selected=kit,mastery={[kit]=mastery},ryo=o.ryo or 0,
		trees={[kit]={points=points,free=points-(o.spent or 0),unlocked=o.unlocked or {},active={},mastery=mastery}},
		style={owned=o.looks or {},equipped={}},
		ranked=Ranked.view(o.ranked),merit=Merit.view(o.merit),ninja=o.ninja}
end
local function kinds(list) local t={} for _,x in list do table.insert(t,x.kind) end return table.concat(t,",") end

test("a level is a hundred of mastery: where he is, what is missing",function()
	assert(Gains.level(0)==1 and Gains.level(99)==1 and Gains.level(100)==2 and Gains.level(1010)==11 and Gains.level(nil)==1)
	local share,left=Gains.within(1010);assert(math.abs(share-.1)<1e-9 and left==90)
	assert(Gains.levelFor(300)==4 and Gains.levelFor(800)==9 and Gains.levelFor(0)==1,"the level a tier opens at")
	assert(Gains.level(300)==4 and Gains.level(800)==9,"and he is there with it")
end)

test("nothing before his profile is there, nothing celebrated on arrival",function()
	assert(Gains.picture(nil)==nil and Gains.picture({state="loading",owned={}})==nil and Gains.picture({state="ready",owned={}})==nil)
	local now=Gains.picture(view({mastery=500,ryo=900}))
	local d=Gains.compare(nil,now);assert(#d.gains==0 and #d.news==0)
end)

test("a first duel: the Ryō, the mastery, and the first thing he can learn",function()
	local was=Gains.picture(view({mastery=0,ryo=0}))
	local now=Gains.picture(view({mastery=90,ryo=235}))
	local d=Gains.compare(was,now)
	assert(kinds(d.gains)=="ryo,mastery",kinds(d.gains))
	assert(d.gains[1].amount==235 and d.gains[2].amount==90 and d.gains[2].level==1)
	assert(d.news[1] and d.news[1].kind=="learn" and type(d.news[1].name)=="string" and d.news[1].cost<=9,"nine points, nothing said: "..kinds(d.news))
end)

test("a level gained says its tree points, and the tier it opens; two at once are one moment",function()
	local d=Gains.compare(Gains.picture(view({mastery=90})),Gains.picture(view({mastery=180})))
	assert(kinds(d.gains)=="level" and d.gains[1].level==2 and d.gains[1].points==9 and d.gains[1].tier==nil)
	d=Gains.compare(Gains.picture(view({mastery=190})),Gains.picture(view({mastery=300})))
	assert(#d.gains==1 and d.gains[1].level==4 and d.gains[1].tier==2,"the second tier opens at level 4")
	-- another kit chosen: no level of his
	d=Gains.compare(Gains.picture(view({kit="Leaf",mastery=90})),Gains.picture(view({kit="Lion",mastery=700})))
	assert(#d.gains==0 and #d.news==0,"another kit is not a gain")
end)

test("a look he can now afford is named once, the one he wanted first; spending says nothing",function()
	local cheap,dear
	for _,item in Shop.Items do
		if item.ryo and not item.hidden and not item.earned and not item.base then
			if not cheap or item.ryo<cheap.ryo then cheap=item end
			if not dear or item.ryo>dear.ryo then dear=item end
		end
	end
	local was=Gains.picture(view({ryo=cheap.ryo-1}))
	assert(was.wish and was.wish.price==cheap.ryo,"the first look ahead of him")
	local now=Gains.picture(view({ryo=cheap.ryo}))
	local d=Gains.compare(was,now)
	local look;for _,x in d.news do if x.kind=="wear" then look=x end end
	assert(look and look.price==cheap.ryo,"it is not said")
	-- much richer at once: the best he can have, or the one he had his eye on
	now=Gains.picture(view({ryo=dear.ryo}))
	d=Gains.compare(was,now);look=nil;for _,x in d.news do if x.kind=="wear" then look=x end end
	assert(look.price==dear.ryo and look.more>0,"not the best one")
	d=Gains.compare(was,now,cheap.id);look=nil;for _,x in d.news do if x.kind=="wear" then look=x end end
	assert(look.id==cheap.id,"the one he wanted is forgotten")
	-- the same money again, or less: nothing
	assert(#Gains.compare(now,now).news==0 and #Gains.compare(now,now).gains==0)
	local spent=Gains.compare(now,Gains.picture(view({ryo=0})));assert(#spent.gains==0 and #spent.news==0,"spending is not a gain")
	-- owned: never offered again
	local owned=Gains.picture(view({ryo=cheap.ryo,looks={[cheap.id]=true}}))
	assert(owned.afford[cheap.id]==nil,"a look he owns is for sale")
end)

test("a rank and an aura: gained, and one win away",function()
	local function rated(n,games) return {rating=n,games=games or 12,wins=6,peak=n} end
	local d=Gains.compare(Gains.picture(view({ranked=rated(1090)})),Gains.picture(view({ranked=rated(1106)})))
	assert(kinds(d.gains)=="rank" and d.gains[1].name=="GENIN")
	d=Gains.compare(Gains.picture(view({ranked=rated(1070)})),Gains.picture(view({ranked=rated(1086)})))
	assert(kinds(d.news)=="near" and d.news[1].name=="GENIN","one win away, nothing said")
	assert(#Gains.compare(Gains.picture(view({ranked=rated(1086)})),Gains.picture(view({ranked=rated(1088)}))).news==0,"said twice")
	d=Gains.compare(Gains.picture(view()),Gains.picture(view()));assert(#d.news==0,"never ranked: not bothered")
	d=Gains.compare(Gains.picture(view({merit={points=24,wins=24,pvpWins=0}})),Gains.picture(view({merit={points=25,wins=25,pvpWins=0}})))
	assert(kinds(d.gains)=="aura" and d.gains[1].name=="EMBER AURA")
end)

test("what is closest comes first, with what is missing",function()
	local now=Gains.picture(view({mastery=180,ryo=5}))
	local near=Gains.nearest(now)
	assert(near[1].kind=="level" and near[1].left==20 and Gains.goalLine(near[1])=="LEVEL 3: 20 TO GO",Gains.goalLine(near[1]))
	local price=now.wish.price
	near=Gains.nearest(Gains.picture(view({mastery=110,ryo=price-1})))
	assert(near[1].kind=="wear" and near[1].left==1,"one Ryō missing is the closest")
	for _,goal in near do assert(goal.share>=0 and goal.share<=1 and #Gains.goalLine(goal)>4) end
end)

test("the menu's dots: what waits at the tree",function()
	assert(Gains.waiting(nil).tree==0)
	assert(Gains.waiting(Gains.picture(view({mastery=0}))).tree==0,"nothing to learn with no point")
	assert(Gains.waiting(Gains.picture(view({mastery=200}))).tree>0)
end)
-- ------------------------------------------------------- how it is shown
local FX=H.load("Client/GainFX")
local L=H.load("Client/HubLayout")

test("each moment has its words, in capitals, short",function()
	local chapter,head,sub=FX.band({kind="level",level=4,kit="Leaf",points=10,tier=2})
	assert(head=="LEVEL 4" and #chapter>0 and string.find(sub,"+10 TREE POINTS",1,true) and string.find(sub,"NEW TECHNIQUES",1,true),sub)
	assert(select(2,FX.band({kind="rank",name="GENIN"}))=="GENIN" and select(2,FX.band({kind="aura",name="EMBER AURA"}))=="EMBER AURA")
	assert(FX.band({kind="ryo"})==nil,"a few Ryō take the whole screen")
	-- the new number alone in his chakra's colour; no light with EFFECTS: LOW
	local Color3=H.roblox.Color3
	local d=FX.dress({kind="level",level=4},"LEVEL 4",Color3.fromRGB(100,230,180),Color3.fromRGB(232,190,96),false)
	assert(d.rich=='LEVEL <font color="#64E6B4">4</font>' and d.shine==true,"the level is dressed "..d.rich)
	assert(FX.dress({kind="rank"},"Genin",Color3.new(),Color3.fromRGB(232,190,96),true).rich=='<font color="#E8BE60">GENIN</font>' and not FX.dress({kind="rank"},"Genin",Color3.new(),Color3.new(),true).shine)
	local c=FX.cardOf({kind="learn",name="Primary Lotus",cost=6,more=2});assert(c.title=="PRIMARY LOTUS" and c.foot=="6 POINTS  •  AND 2 MORE" and c.open=="tree")
	assert(FX.cardOf({kind="learn",name="Learn the Wire Trap",cost=6}).title=="WIRE TRAP" and Gains.called("The Curse Mark")=="the Curse Mark" and Gains.called("Faster Lotus")=="Faster Lotus" and Gains.called(nil)=="","« you can learn learn the… »")
	c=FX.cardOf({kind="wear",name="Travel cape",price=300,more=0});assert(c.title=="TRAVEL CAPE" and c.foot=="300 RYŌ" and c.open=="market")
	c=FX.cardOf({kind="ninja",name="Wind",cost=1,more=0});assert(c.foot=="1 POINT" and c.open=="ninja")
	assert(FX.cardOf({kind="near",name="GENIN"}).title=="RANK GENIN" and FX.cardOf({kind="level"})==nil)
	for _,text in {FX.cardOf({kind="learn",name="x",cost=1}).head,FX.cardOf({kind="wear",name="x",price=1}).head} do assert(not string.find(text,"R%$") and not string.find(string.lower(text),"robux"),"it sells Robux") end
	assert(FX.comma(1730)=="1 730" and FX.comma(57)=="57" and FX.comma(1234567)=="1 234 567")
end)

test("one at a time: the purse, then the large moment, then the news; two in a row, the rest are dots",function()
	local shown,clock={},0
	local realClock=os.clock
	local self=setmetatable({ink={},actions={},queue={},told={},busyUntil=0,shown=0,dots={},purse={Visible=false}},FX)
	self.countDots=function() end
	self.showPurse=function() table.insert(shown,"purse") return 1.2 end
	self.showMoment=function(_,g) table.insert(shown,g.kind);self.momentUntil=clock+3 return 3 end
	self.showNews=function(_,n) table.insert(shown,n.kind) return 4 end
	self:feed(view({mastery=0,ryo=0}))
	assert(#self.queue==0,"something is celebrated on arrival")
	self:feed(view({mastery=190,ryo=5000}))
	assert(self:loud(),"a level waits and the goal's band would cover it")
	H.envBase.os=setmetatable({clock=function() return clock end},{__index=os})
	local fx2=H.load("Client/GainFX")
	-- (a second copy of the module, with a clock we hold)
	setmetatable(self,fx2)
	for i=1,400 do clock+=.1;self:step(i>5) end
	H.envBase.os=nil
	assert(shown[1]=="purse" and shown[2]=="level" and shown[3]=="learn" and shown[4]=="wear",table.concat(shown,","))
	assert(#shown==4 and #self.queue==0,"more than two news in a row: "..table.concat(shown,","))
	-- the same news never twice
	self:feed(view({mastery=190,ryo=0}));self:feed(view({mastery=190,ryo=5000}))
	local again=0;for _,q in self.queue do if q.kind=="wear" then again+=1 end end
	assert(again==0,"said again")
	assert(os.clock==realClock)
end)

test("the purse and the card: inside the window, clear of the map, the scroll, the goal and the jump button",function()
	local function hit(a,b) return a.x<b.x+b.w-.5 and b.x<a.x+a.w-.5 and a.y<b.y+b.h-.5 and b.y<a.y+a.h-.5 end
	for _,size in {{1920,1080,false},{1366,768,false},{978,646,false},{1024,600,false},{844,390,true},{932,430,true},{667,375,true},{390,844,true}} do
		local X,Y=size[1],size[2]
		local v={X=X,Y=Y}
		local o=L.compute(v,58,size[3])
		local jump=if size[3] then L.jump(v) else nil
		local Street=H.load("Client/InkStreet")
		local p=FX.places(o.ink,if jump then Street.top(jump) else Y-8,if jump then Street.left(jump) else nil)
		local where=X.."x"..Y
		for name,r in {card=p.card,purse=p.purse} do
			assert(r.x>=-1 and r.x+r.w<=X+1 and r.y>=0 and r.y+r.h<=Y+1,string.format("%s off a %s window: %.0f..%.0f %.0f..%.0f",name,where,r.x,r.x+r.w,r.y,r.y+r.h))
			for other,q in {map=o.ink.map,menu=o.ink.menu,goal=o.ink.pill,jump=jump} do
				assert(not hit(r,q),name.." over the "..other.." at "..where)
			end
			-- (a phone) nor over his moves
			if jump then
				local arc,moves=Street.arc(jump),Street.moves(jump)
				for id,m in {arc[1],arc[2],arc[3],arc[4],moves.Guard,moves.Light,moves.Dodge} do
					local s=if id<=4 then arc.size else moves.size
					assert(not hit(r,{x=m.x-s/2,y=m.y-s/2,w=s,h=s}),name.." over his move "..id.." at "..where)
				end
			end
		end
	end
end)
test("a goal whose words run past their place: the card goes under it",function()
	local o=L.compute({X=667,Y=375},58,true)
	local short=FX.places(o.ink,300,nil,0)
	local long=FX.places(o.ink,300,nil,o.ink.menu.x-o.ink.pill.x)
	assert(long.card.y>=o.ink.pill.y+o.ink.pill.h,"under a long goal")
	assert(long.card.x==short.card.x,"at the same distance from the map")
end)
print(string.format("NinjaDuel gains and what they open (23/12): %d PASS",passed))
