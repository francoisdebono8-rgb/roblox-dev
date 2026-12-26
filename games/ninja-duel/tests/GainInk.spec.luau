-- (DEV 26/12, the DESIGN's V8) What he gains, in his new screens (Client/GainInk, told by Client/GainFX): the purse, the
-- news on its strip of linen, the level that takes the screen. Made for real on stand-in screen objects (tools/ui/gui), laid
-- beside the mock-ups' own measures (mesures.json: nouvelle, niveau, their phones), then their rules: what is said, when,
-- what a press opens, what waits, what is left behind. How it looks: tools/ui/dessine.py nouvelle@1600x900, niveau@844x390t.
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
Gui.metrics=serde.decode("json",fs.readFile("tools/ui/inter.json"))
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local env=H.envBase
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
local warned={}
env.warn=function(...) table.insert(warned,table.concat({...}," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local later={}
env.task={spawn=function(fn,...) if type(fn)=="function" then pcall(fn,...) end end,wait=function() end,defer=function(fn,...) table.insert(later,{clock,fn,{...}}) end,delay=function(t,fn,...) table.insert(later,{clock+t,fn,{...}}) end}
local frames={}
local function signal() local on={};return {Connect=function(_,fn) table.insert(on,fn);return {Disconnect=function() end} end,Fire=function(_,...) for _,fn in on do fn(...) end end} end
local before=env.game
local screens,lighting=Gui.new("PlayerGui"),Gui.new("Frame")
local shown,hidden,keys=signal(),signal(),signal()
local last={Name="Keyboard"}
local player={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
env.workspace.CurrentCamera=Gui.new("Camera")
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player} end
	if name=="Lighting" then return lighting end
	if name=="UserInputService" then return {InputBegan=keys,GetLastInputType=function() return last end,TouchEnabled=false} end
	if name=="ProximityPromptService" then return {PromptShown=shown,PromptHidden=hidden} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return {TopbarInset=roblox.Rect.new(0,0,1600,58)} end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local G=H.load("Client/GainInk")
local FX=H.load("Client/GainFX")
local F=H.load("Client/FightHud")
local L=H.load("Client/HubLayout")
local Street=H.load("Client/InkStreet")
local U=roblox.UDim2
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function layers(page,name,inside)
	local out={}
	for _,l in measures[page].calques do if l.calque==name and (inside==nil or l.dans==inside) then table.insert(out,l) end end
	assert(#out>0,page.." has no more "..name)
	return out
end
local function near(what,got,want,slack)
	for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end
end
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function run(seconds) for _=1,math.ceil(seconds*60) do
	clock+=1/60
	for i=#later,1,-1 do if later[i][1]<=clock then local q=table.remove(later,i);q[2](table.unpack(q[3])) end end
	for _,fn in frames do fn(1/60) end
end end
-- a box of a turned thing, upright on the screen: `about`, what it turns about
local function turned(about,b,turn)
	local o,a=about,math.rad(turn)
	local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
	for _,p in {{b.x,b.y},{b.x+b.w,b.y},{b.x,b.y+b.h},{b.x+b.w,b.y+b.h}} do
		local x,y=p[1]-o.x,p[2]-o.y
		local X,Y=o.x+x*math.cos(a)-y*math.sin(a),o.y+x*math.sin(a)+y*math.cos(a)
		x0,y0,x1,y1=math.min(x0,X),math.min(y0,Y),math.max(x1,X),math.max(y1,Y)
	end
	return {x=x0,y=y0,w=x1-x0,h=y1-y0}
end
local function centre(b) return {x=b.x+b.w/2,y=b.y+b.h/2} end
local LION={kit="Lion",ryo=1280,mastery=560,level=6,free=3}
local BEFORE={kit="Lion",ryo=1240,mastery=538,level=6,free=3}
-- the village's screen: its root, its goal, its menu's mark
local function village(w,h,touch)
	Gui.view={X=w,Y=h}
	local gui=Gui.new("ScreenGui",screens)
	local root=Gui.new("Frame",gui);root.Size=U.fromScale(1,1)
	local goal,button=Gui.new("Frame",root),Gui.new("TextButton",root)
	goal.Visible=false
	local lay=L.compute({X=w,Y=h},0,touch==true)
	button.Position=U.fromOffset(lay.ink.map.x-80,lay.ink.map.y+4);button.Size=U.fromOffset(66,66)
	last={Name=if touch then "Touch" else "Keyboard"};if touch then last=env.Enum.UserInputType.Touch end
	local ink={gui=gui,root=root,hud4={goalFrame=goal,button=button,hush=function(self,who,on) self.quiet=if on then true else nil end}}
	local opened,loud={},{}
	local g=G.new(ink,function(what) table.insert(opened,what) end,nil,function(on) table.insert(loud,on) end)
	local jump=if touch then L.jump({X=w,Y=h}) else nil
	g:place(lay.ink,if jump then Street.top(jump) else h-8,if jump then Street.left(jump) else nil)
	return g,{ink=ink,lay=lay,goal=goal,button=button,opened=opened,loud=loud}
end

-- ------------------------------------------------------------------ the mock-ups
for _,s in {{"niveau",1600,900},{"niveau-telephone",844,390,true}} do
	local page,w,h=s[1],s[2],s[3]
	test("« "..page.." »: everything stands where the mock-up has it, in its colours",function()
		local g=village(w,h,s[4])
		assert(g:rise({kind="level",kit="Lion",level=7,points=3},LION));run(1)
		local V=g.level
		-- the night
		local band=layers(page,"la bande de nuit")[1]
		local n=V.night;local a=math.rad(n.Rotation)
		local function edge(side,x) local ex,ey=n.Position.X.Offset-math.sin(a)*side*n.Size.Y.Offset/2,n.Position.Y.Offset+math.cos(a)*side*n.Size.Y.Offset/2;return ey+(x-ex)*math.tan(a) end
		near("the night",{top=edge(-1,w),foot=edge(1,0),left=edge(-1,0),right=edge(1,w)},{top=band.y,foot=band.y+band.h,left=h*.30,right=h*.66},2)
		assert(hex(n.BackgroundColor3)==band.couleur and math.abs(n.BackgroundTransparency-(1-band.opacite))<.01)
		-- his chakra: the mock-up's picture is cut to the flame (.0796 of its width, .1187 of its height are bare)
		local l=layers(page,"son chakra")[1];local b=Gui.box(V.flare)
		near("his chakra",{x=b.x+b.w*.0796,w=b.w*.8408,foot=b.y+b.h*.9562},{x=l.x,w=l.l,foot=l.y+l.h},if h<500 then 6 else 14)
		l=layers(page,"lui, son chakra monte")[1];b=Gui.box(V.him);near("him",{x=b.x+b.w/2,y=b.y+b.h/2,h=b.h},{x=l.x+l.l/2,y=l.y+l.h/2,h=l.h},2.5)
		-- the number, cut
		local o={x=V.words.Position.X.Offset,y=V.words.Position.Y.Offset}
		local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
		for _,d in V.letters do local q=Gui.box(d);x0,y0,x1,y1=math.min(x0,q.x),math.min(y0,q.y),math.max(x1,q.x+q.w),math.max(y1,q.y+q.h) end
		local soft=.036*(if h<500 then 62 else 136)
		l=layers(page,"Lame LEVEL 7")[1]
		-- (the mock-up measures the letters themselves, this their boxes: its two empty corners count in the height)
		local q=turned(o,{x=x0+soft,y=y0+soft,w=x1-x0-2*soft,h=y1-y0-2*soft},G.TILT)
		near("LEVEL 7",{x=q.x,foot=q.y+q.h},{x=l.x,foot=l.y+l.h},if h<500 then 5 else 9);near("LEVEL 7",{y=q.y,w=q.w},{y=l.y,w=l.l},if h<500 then 9 else 19)
		l=layers(page,"trait","le niveau")[1];near("its line",turned(o,Gui.box(V.line),G.TILT),{x=l.x,y=l.y,w=l.l,h=l.h},if h<500 then 9 else 18)
		l=layers(page,"texte","ce qu'il ouvre")[1]
		local t=turned(o,Gui.box(V.sub),G.TILT);near("what it opens",{x=t.x,y=t.y+t.h/2},{x=l.x,y=l.y+l.h/2},if h<500 then 4 else 6)
		assert(math.abs(V.sub.TextSize-l.corps*1.21)<=1 and hex(V.sub.TextColor3)==l.couleur)
		assert(V.sub.Text=="The Avenger, three points to spend",V.sub.Text) -- (« pages » comes with the dojo's page, everywhere at once)
		-- the action, the way on
		l=layers(page,"trait","action : See what is new")[1];b=Gui.box(V.go);near("the red stroke",b,{x=l.x,y=l.y,w=l.l,h=l.h},2)
		l=layers(page,"texte","action : See what is new")[1];b=Gui.box(V.goWord);near(l.mots,{x=b.x+b.w/2,y=b.y+b.h/2},{x=l.x+l.l/2,y=l.y+l.h/2},2.5)
		assert(V.goWord.Text==l.mots and math.abs(V.goWord.TextSize-l.corps*1.21)<=1)
		for _,q in layers(page,"texte") do if q.mots=="Keep walking" then b=Gui.box(V.on);near(q.mots,{x=b.x,y=b.y+b.h/2},{x=q.x,y=q.y+q.h/2},2.5);assert(V.on.Text==q.mots) end end
		assert(Gui.box(V.button).h>=48 and Gui.box(V.onButton).h>=48)
		if h>500 then local k=layers(page,"touche")[1];b=Gui.box(V.key.cap);near("the key",b,{x=k.x,y=k.y,w=k.l},2) else assert(V.key==nil,"a key on a phone") end
	end)
end
for _,s in {{"nouvelle",1600,900},{"nouvelle-telephone",844,390,true}} do
	local page,w,h=s[1],s[2],s[3]
	test("« "..page.." »: the strip and the purse are the mock-up's, beside the game's own map and goal",function()
		local g,v=village(w,h,s[4])
		g:purse({was=BEFORE,now=LION,a=.38,b=.6});assert(g:tell({kind="learn",name="Learn the Wire Trap",cost=1},LION));run(1.5)
		-- the strip, its pieces from its own corner before it leans
		local pan=layers(page,"pan de lin")[1]
		local a=math.rad(-G.LEAN)
		local wide=(pan.l-pan.h*math.sin(a))/math.cos(a);local tall=pan.h-wide*math.sin(a)
		local b=Gui.box(g.strip);near("the strip",{w=b.w,h=b.h},{w=wide,h=tall},2.5)
		local mid={x=pan.x+pan.l/2,y=pan.y+pan.h/2}
		local shift={x=b.x+b.w/2-mid.x,y=b.y+b.h/2-mid.y}
		local function at(t) local q=turned(centre(b),Gui.box(t),G.LEAN);return {x=q.x-shift.x,y=q.y+q.h/2-shift.y,m=q.x+q.w/2-shift.x} end
		assert(g.strip.Rotation==G.LEAN and hex(g.linen.ImageColor3)==pan.couleur and hex(g.shade.ImageColor3)==layers(page,"ombre")[1].couleur)
		local texts=layers(page,"texte","la nouvelle")
		for i,t in {g.title,g.sub} do
			local l=texts[i]
			near(l.mots,at(t),{x=l.x,y=l.y+l.h/2},if h<500 then 2 else 2.5)
			assert(math.abs(t.TextSize-math.max(13,l.corps*1.21))<=1 and hex(t.TextColor3)==l.couleur,l.mots.." "..t.TextSize)
		end
		assert(g.title.Text==texts[1].mots and g.sub.Text=="One point, and you have three",g.sub.Text)
		local red=layers(page,"trait","la nouvelle")[1];near("its red",at(g.under),{x=red.x,y=red.y+red.h/2},2.5)
		if h>500 then
			local k=layers(page,"touche","la nouvelle")[1];near("its key",at(g.key.cap),{m=k.x+k.l/2,y=k.y+k.h/2},2.5)
			assert(g.key.cap.Visible and g.key.text.Text=="E")
		else assert(not g.key.cap.Visible,"a key on a phone") end
		-- the purse: every piece as far from the others as drawn
		local d=layers(page,"la bourse")[1]
		local words=layers(page,"texte","la bourse")
		local first=Gui.box(g.ryo)
		for i,t in {g.ryo,g.plus,g.levelWord} do
			local q,l=Gui.box(t),words[i]
			assert(t.Text==l.mots,t.Text.." / "..l.mots)
			near(l.mots,{x=q.x-first.x,y=q.y+q.h/2-first.y-first.h/2},{x=l.x-words[1].x,y=l.y+l.h/2-words[1].y-words[1].h/2},if h<500 then 3 else 4)
			assert(hex(t.TextColor3)==l.couleur and t.TextSize>=13)
		end
		local box=Gui.box(g.purseBox);near("the purse",{w=box.w,h=box.h,x=first.x-box.x},{w=d.l,h=d.h,x=words[1].x-d.x},2)
		local bar=layers(page,"fond","la bourse")[1];local tr=Gui.box(g.bar.back);near("its line",{x=tr.x-first.x,w=tr.w,h=tr.h},{x=bar.x-words[1].x,w=bar.l,h=bar.h},1.5)
		assert(math.abs(g.bar.part-.6)<.01 and hex(g.bar.fill.ImageColor3)=="#6FB1F5" and math.abs(Gui.box(g.bar.fill).w-tr.w*.6)<1.1 and math.abs(g.bar.fill.ImageRectSize.X-432)<1 and hex(g.bar.back.ImageColor3)==bar.couleur)
		-- and where it stands: the coin under the goal's own sign (8 + 24 from its corner)
		local k=v.lay.ink.scale
		near("the number, as the goal's words",{x=first.x,y=box.y+(first.y-box.y)+first.h/2},{x=v.lay.ink.pill.x+68*k,y=v.lay.ink.pill.y+46*k},if h<500 then 5 else 4)
	end)
end

-- ------------------------------------------------------------------ the words
test("what is said: a sentence, his own numbers, never a word he has not met",function()
	local function s(n,now) local q=G.news(n,now or LION);return q.title.." | "..q.sub.." | "..q.sign end
	assert(s({kind="learn",name="Wire Trap",cost=1})=="You can learn Wire Trap | One point, and you have three | techniques",s({kind="learn",name="Wire Trap",cost=1}))
	-- (the tree gives an order, « Learn the Wire Trap »: read once in Studio on the end's card, « you can learn learn the… »)
	assert(s({kind="learn",name="Learn the Wire Trap",cost=6},{free=8})=="You can learn Wire Trap | Six points, and you have eight | techniques",s({kind="learn",name="Learn the Wire Trap",cost=6},{free=8}))
	assert(G.news({kind="learn",name="The Nine-Tails Chakra",cost=10},LION).title=="You can learn the Nine-Tails Chakra" and G.news({kind="learn",name="Counter-Rush",cost=9},LION).title=="You can learn Counter-Rush")
	for kit,tree in H.load("Shared/SkillTrees") do if type(tree)=="table" and tree.Nodes then for _,node in tree.Nodes do
		local said=G.news({kind="learn",name=node.Name,cost=node.Cost},{free=30,kit=kit}).title
		assert(not string.find(said,"[Ll]earn [Ll]earn") and not string.find(said,"%u%u%u"),said)
	end end end
	assert(G.news({kind="ninja",name="FIRE NATURE",cost=1},LION).title=="Your ninja can learn Fire Nature")
	assert(s({kind="learn",name="Primary Lotus",cost=6},{free=27})=="You can learn Primary Lotus | Six points, and you have 27 | techniques")
	-- (his picture says less than it costs: only what it costs)
	assert(s({kind="learn",name="Primary Lotus",cost=6},{free=2})=="You can learn Primary Lotus | Six points | techniques")
	assert(s({kind="ninja",name="Wind",cost=2})=="Your ninja can learn Wind | Two points | techniques","the ninja's own points are another purse")
	assert(s({kind="wear",name="TRAVEL CAPE",price=1200})=="You can buy Travel Cape | 1,200 Ryō, and you have 1,280 | dressing",s({kind="wear",name="TRAVEL CAPE",price=1200}))
	assert(s({kind="near",name="CHUNIN"})=="One win from Chunin | Beat someone of your rank | trophy",s({kind="near",name="CHUNIN"}))
	assert(G.news({kind="other"},LION)==nil and G.news({kind="wear",name="x",price=5},nil).sub=="5 Ryō")
	local function m(g,now) local q=G.moment(g,now);return q.word.." | "..q.sub end
	assert(m({kind="level",kit="Lion",level=7,points=9},{kit="Lion",free=12})=="LEVEL 7 | The Avenger, 12 points to spend",m({kind="level",kit="Lion",level=7,points=9},{kit="Lion",free=12}))
	assert(m({kind="level",kit="Leaf",level=2,points=1},nil)=="LEVEL 2 | The Hard Worker, one point to spend",m({kind="level",kit="Leaf",level=2,points=1},nil))
	assert(m({kind="level",kit="Lion",level=40,points=0,tier=3},nil)=="LEVEL 40 | The Avenger, new techniques open" and m({kind="level",kit="Lion",level=41,points=0},nil)=="LEVEL 41 | The Avenger, stronger every day")
	-- another fighter's points are not his
	assert(m({kind="level",kit="Lion",level=3,points=9},{kit="Leaf",free=30})=="LEVEL 3 | The Avenger, nine points to spend")
	local a=G.moment({kind="aura",name="EMBER AURA"},{aura={tier=1}});assert(a.word=="EMBER AURA" and a.flare=="FlareEmber" and a.go=="See it on you")
	assert(G.moment({kind="rank",name="JONIN"},nil)==nil,"a rank has its own page")
	for n,t in {[0]="0",[57]="57",[999]="999",[1000]="1,000",[1280]="1,280",[25600]="25,600",[1234567]="1,234,567"} do assert(G.comma(n)==t,G.comma(n)) end
	-- the drawing of what a name speaks of; only the Avenger's are drawn, and they show him
	for name,key in {["Learn the Wire Trap"]="tech_wire_trap",["The Curse Mark"]="tech_curse_mark",["Cheaper Chidori"]="tech_chidori",["Learn the Chidori"]="tech_chidori",["Faster Phoenix Flower"]="tech_phoenix_flower"} do assert(G.drawn(name,"Lion")==key,name.." "..tostring(G.drawn(name,"Lion"))) end
	assert(G.drawn("Fire Mastery","Lion")==nil and G.drawn("Learn the Great Fireball","Mirage")==nil and G.drawn(nil,"Lion")==nil and G.drawn("Wire Trap",nil)==nil)
	assert(G.news({kind="learn",name="Learn the Wire Trap",cost=6},LION).drawing=="tech_wire_trap" and G.news({kind="ninja",name="Chidori",cost=1},LION).drawing==nil)
end)
test("a longer name is written smaller inside the strip, never under 13; its key is not written over",function()
	for _,s in {{1600,900},{1280,720},{844,390,true},{667,375,true}} do
		local g=village(s[1],s[2],s[3])
		for _,name in {"Wire Trap","Eight Trigrams Sixty-Four Palms","Lightning Blade Of The Thousand Birds"} do
			g:tell({kind="learn",name=name,cost=10},{free=30});run(.6)
			local b=Gui.box(g.strip)
			for _,t in {g.title,g.sub} do local q=Gui.box(t);assert(t.TextSize>=13 and (t.TextSize<=13 or q.x+q.w<=b.x+b.w-8),t.Text.." at "..s[1]..": "..t.TextSize) end
			if g.key.cap.Visible then local q,k=Gui.box(g.sub),Gui.box(g.key.cap);assert(q.x+q.w<=k.x,"over its key at "..s[1]) end
		end
	end
	-- a level's words stop before him
	for _,s in {{1600,900},{1024,768},{844,390,true}} do for _,level in {7,28,88} do
		local g=village(s[1],s[2],s[3]);g:rise({kind="level",kit="Lion",level=level,points=9},LION);run(1)
		assert(g.level.word.width<=g.level.M.room*g.level.u+.5)
	end end
end)

-- ------------------------------------------------------------------ where they stand
test("inside the window; clear of the map, the menu, his moves; the purse under the goal while it is there",function()
	local function hit(a,b) return a.x<b.x+b.w-.5 and b.x<a.x+a.w-.5 and a.y<b.y+b.h-.5 and b.y<a.y+a.h-.5 end
	for _,s in {{1920,1080},{1600,900},{1366,768},{1280,720},{978,646},{1024,600},{2560,1080},{844,390,true},{932,430,true},{667,375,true},{1024,768,true},{390,844,true}} do
		local X,Y=s[1],s[2]
		local lay=L.compute({X=X,Y=Y},58,s[3]==true)
		local jump=if s[3] then L.jump({X=X,Y=Y}) else nil
		local top,left=if jump then Street.top(jump) else Y-8,if jump then Street.left(jump) else nil
		local p=G.places(lay.ink,roblox.Vector2.new(X,Y),top,left)
		local where=X.."x"..Y
		local n=p.news
		assert(n.x>=8 and n.x+n.w<=X-4 and n.y>=0 and n.y+n.h<=Y,string.format("the strip off %s: %.0f..%.0f %.0f..%.0f",where,n.x,n.x+n.w,n.y,n.y+n.h))
		-- (the menu's mark: Client/VillageHud:place)
		local k=lay.ink.scale;local size=math.max(if s[3] then 48 else 40,66*k)
		for name,r in {map=lay.ink.map,menu={x=lay.ink.map.x-size-12*k,y=lay.ink.map.y+4*k,w=size,h=size}} do assert(not hit(n,r),"the strip on the "..name.." at "..where) end
		if jump then assert(n.y+n.h<=top or n.x+n.w<=left,"the strip on his moves at "..where) end
		assert(p.n*p.M.title[3]*F.EM>=13,where..": its words are "..p.n*p.M.title[3]*F.EM)
	end
	-- the goal comes: the purse makes room for it; it goes: the purse takes its place
	local g,v=village(1600,900)
	v.goal.Visible=true;g:purse({was=BEFORE,now=LION,a=.38,b=.6});run(.5)
	local y=Gui.box(g.purseBox).y;assert(math.abs(y-g.at.purse.under)<1)
	v.goal.Visible=false;run(.8);assert(math.abs(Gui.box(g.purseBox).y-g.at.purse.y)<1 and g.at.purse.under-g.at.purse.y>90)
	run(2.5);assert(not g.purseBox.Visible,"the purse stays")
end)

-- ------------------------------------------------------------------ what a press does
test("the strip: its words after its linen; a press or E opens it, not while E speaks to someone; a pad's right; then the menu",function()
	local g,v=village(1600,900)
	g:tell({kind="learn",name="Wire Trap",cost=1},LION)
	run(.08);assert(g.linen.ImageTransparency==0 and g.title.TextTransparency==1 and g.under.ImageTransparency==1,"all at once")
	run(.6);assert(g.title.TextTransparency==0 and g.under.ImageTransparency==0)
	local E=env.Enum
	keys:Fire({KeyCode=E.KeyCode.E},true);assert(#v.opened==0,"he was typing in the chat")
	local prompt=Gui.new("Frame",screens);prompt.Name="Prompt";local said={Parent=screens,Enabled=true}
	shown:Fire(said);keys:Fire({KeyCode=E.KeyCode.E},false);run(.1);assert(#v.opened==0 and not g.key.cap.Visible,"E is someone's")
	hidden:Fire(said);run(.1);assert(g.key.cap.Visible);keys:Fire({KeyCode=E.KeyCode.E},false);assert(v.opened[1]=="news")
	-- (one gone without a word: its place burnt down)
	shown:Fire(said);said.Parent=nil;run(.1);assert(g.key.cap.Visible,"a prompt that is no more keeps the key")
	last={Name="Gamepad1"};run(.1);assert(g.key.text.Text=="→")
	keys:Fire({KeyCode=E.KeyCode.DPadRight},false);assert(#v.opened==2)
	g.strip.Activated:Fire();assert(#v.opened==3)
	last={Name="Keyboard"}
	g:tuck();run(.15);g.strip.Activated:Fire();assert(#v.opened==3,"pressed on its way out")
	run(.3);assert(not g.strip.Visible)
	-- it went to the menu's mark
	local c,m=centre(Gui.box(g.strip)),centre(Gui.box(v.button));near("where it went",c,m,3)
end)
test("the level: it takes the screen and gives it back by itself; a press opens, « Keep walking » leaves; nothing is left",function()
	local g,v=village(1600,900)
	local count=#v.ink.root:GetChildren()
	assert(g:rise({kind="level",kit="Lion",level=7,points=3},LION))
	assert(v.loud[1]==true and lighting:FindFirstChild("NinjaGainBlur"))
	run(.06);assert(g.level.letters[1].ImageTransparency==1 and g.level.night.Size.X.Offset<g.level.long,"the number before the night")
	-- (it grows from the ground he stands on)
	local function foot() local b=Gui.box(g.level.flare);return b.y+b.h*.956,b.h end
	run(.16);local y,small=foot()
	run(.44);assert(g.level.letters[1].ImageTransparency==0 and g.level.flare.ImageTransparency<.05 and g.level.goWord.TextTransparency<.1,"it is not all there in seven tenths")
	local y2,tall=foot();assert(tall>small*1.2 and math.abs(y-y2)<2,string.format("his chakra leaves the ground: %.0f, %.0f",y,y2))
	run(1.7);assert(g.level,"it does not last its 2.4 seconds");run(.4)
	assert(not g.level and v.loud[2]==false and not lighting:FindFirstChild("NinjaGainBlur") and #v.ink.root:GetChildren()==count,"something of it stays")
	g:rise({kind="level",kit="Lion",level=8,points=3},LION);run(.02);g.level.button.Activated:Fire()
	assert(v.opened[1]=="level" and not g.level,"a press waits for the end of its drawing")
	g:rise({kind="level",kit="Lion",level=9,points=3},LION);g.level.onButton.Activated:Fire();assert(#v.opened==1 and not g.level)
	g:rise({kind="level",kit="Lion",level=9,points=3},LION);keys:Fire({KeyCode=env.Enum.KeyCode.E},false);assert(#v.opened==2)
	-- a page opens over all of it
	g:rise({kind="level",kit="Lion",level=9,points=3},LION);g:purse({was=BEFORE,now=LION,a=0,b=1});g:tell({kind="near",name="JONIN"},LION);g:hush()
	assert(not g.level and not g.strip.Visible and not g.purseBox.Visible and #v.ink.root:GetChildren()==count and not lighting:FindFirstChild("NinjaGainBlur"))
end)
test("someone asks him for a duel: E and the cross are for that, a phone's news waits in the menu, the purse goes under the linen",function()
	local Say=H.load("Client/Say")
	local g,v=village(1600,900)
	g:tell({kind="learn",name="Learn the Wire Trap",cost=1,id="x"},LION);run(.6);assert(g:keyed()=="E" and g.strip.Visible)
	Say.claim="invite";Say.below=300;assert(g:keyed()==nil)
	for _,k in {"E","DPadRight"} do keys:Fire({KeyCode=env.Enum.KeyCode[k]},false) end;assert(g.strip.Visible and not g.going and #v.opened==0,"it answers for the other")
	run(.3);assert(not g.key.cap.Visible and g.strip.Visible,"a computer has room for both")
	g:purse({was=LION,now=LION,a=.5,b=.6});run(.6);assert(math.abs(Gui.box(g.purseBox).y-300)<4,"the purse at "..Gui.box(g.purseBox).y)
	Say.below=nil;Say.claim=nil;run(.8);assert(math.abs(Gui.box(g.purseBox).y-g.at.purse.y)<4);g:hush()
	g=village(844,390,true);g:tell({kind="learn",name="Learn the Wire Trap",cost=1,id="x"},LION);run(.6);assert(g.strip.Visible);Say.claim="invite";run(.5);assert(not g.strip.Visible,"two pieces of linen on a phone");Say.claim=nil;g:hush()
end)
test("the purse: his Ryō roll, his level's line fills to its end and starts again; it leaves the screen to the level",function()
	local g=village(1600,900)
	g:purse({was={ryo=405,level=2,mastery=192},now={ryo=640,level=3,mastery=228},a=.92,b=.28,up=true})
	run(.1);assert(g.ryo.Text=="405" and g.levelWord.Text=="Level 2" and g.plus.Text=="+235")
	run(.65);assert(g.bar.part>.98 and g.levelWord.Text=="Level 2")
	run(.7);assert(g.ryo.Text=="640" and g.levelWord.Text=="Level 3" and math.abs(g.bar.part-.28)<.02)
	g:rise({kind="level",kit="Lion",level=3,points=9},LION);run(.4);assert(not g.purseBox.Visible,"two things at once")
	-- nothing earned: no « +0 »
	g:hush();g:purse({was=LION,now=LION,a=.6,b=.6});run(1);assert(g.plus.Text=="")
end)

-- ------------------------------------------------------------------ told by Client/GainFX
local function teller(w,h,touch)
	local g,v=village(w,h,touch)
	g:hush()
	local actions={};local went={}
	for _,k in {"tree","ninja","market","duels"} do actions[k]=function(n) table.insert(went,{k,n}) end end
	local fx=setmetatable({ink=v.ink,actions=actions,queue={},told={},busyUntil=0,shown=0,dots={},purse={Visible=false},card={Visible=false},picture=LION},FX)
	fx.countDots=function() end
	fx.placedFrom={v.lay,h-8,nil}
	return fx,v,went
end
local function told(fx,seconds,clear) for _=1,math.ceil(seconds*60) do fx:step(clear~=false);run(1/60) end end
test("Client/GainFX tells them there while the village's new screen is on: purse, level, news, one after the other",function()
	local fx,v,went=teller(1600,900)
	fx.queue={{kind="purse",was=BEFORE,now=LION},{kind="level",kit="Lion",level=7,points=3},{kind="learn",name="Wire Trap",cost=1,id="x"}}
	told(fx,1.2);local d=fx.drawn;assert(d and d.purseBox.Visible and not d.level and not d.strip.Visible,"the purse first")
	told(fx,1.6);assert(d.level and not d.strip.Visible and fx:loud(),"then the level")
	told(fx,3);assert(not d.level and d.strip.Visible,"then the news")
	told(fx,1);d.strip.Activated:Fire();assert(went[1][1]=="tree" and went[1][2].name=="Wire Trap","its page")
	told(fx,1);assert(not d.strip.Visible)
	-- left alone, six seconds, then it goes
	fx.queue={{kind="wear",name="Travel cape",price=1200,slot="cape"}};fx.shown=0
	told(fx,5.8);assert(d.strip.Visible and d.said and d.said.sign=="dressing");told(fx,1.2);assert(not d.strip.Visible)
	-- what a press on the level opens: his tree; an aura: on him
	fx.queue={{kind="level",kit="Lion",level=8,points=3}};told(fx,.5);d.level.button.Activated:Fire();assert(went[#went][1]=="tree")
	-- (the DESIGN's V9) his own nature burns behind him; an aura earned keeps its own colours
	local Logic=H.load("Client/InkLogic");local nature=nil;local get=player.GetAttribute
	player.GetAttribute=function(_,k) return if k=="NinjaNature" then nature else nil end
	for _,n in {"Fire","Lightning"} do nature=n;fx.queue={{kind="level",kit="Lion",level=9,points=3}};told(fx,.6);assert(d.level and d.level.flare.ImageColor3==Logic.CHAKRA[n],"not the colour of "..n);fx.queue={};told(fx,3) end
	fx.queue={{kind="aura",name="STORM AURA"}};told(fx,.6);assert(d.level,"no aura");assert(d.level.flare.ImageColor3==roblox.Color3.new(1,1,1),"the aura is painted over");player.GetAttribute=get;d.level.button.Activated:Fire();assert(went[#went][1]=="market" and went[#went][2].slot=="aura")
	for _,w in warned do assert(not string.find(w,"Gain",1,true),w) end
end)
test("what he comes back with is drawn ahead, while his purse rolls",function()
	local fx=teller(1600,900)
	local I=H.load("Client/Ink")
	local art,picture,asked=I.art,I.picture,{}
	I.art=function(n) asked[n]=true;return nil end;I.picture=function(n) asked[n]=true;return nil end
	fx.picture=nil
	local function view(mastery,ryo,open) return {state="ready",owned={Lion=true},selected="Lion",mastery={Lion=mastery},ryo=ryo,style={owned={},equipped={}},trees={Lion={points=mastery//10,free=mastery//10,unlocked={},active={},mastery=mastery}}} end
	fx:feed(view(0,0));assert(#fx.queue==0 and next(asked)==nil,"something is drawn on arrival")
	fx:feed(view(190,60));assert(#fx.queue>=3 and asked.FlareFlame and asked.face_focus,"his level's chakra is not")
	fx.queue={};fx.told={};fx.picture=nil
	fx:feed(view(0,0));fx:feed(view(60,0))
	for _,q in fx.queue do if q.kind=="learn" then local key=G.drawn(q.name,"Lion");assert(key==nil or asked[key],"the technique he can learn is not") end end
	G.prepare({kind="learn",name="Learn the Wire Trap",cost=6},LION);assert(asked.tech_wire_trap)
	I.art,I.picture=art,picture
end)
test("a rank is not told twice; a page over it takes everything away; the screens before come back whole",function()
	local fx,v=teller(1600,900)
	H.load("Shared/Config").UI4=true
	local K=H.load("Client/PageKit");local was=K.enabled;K.enabled=function() return true end
	fx.queue={{kind="rank",id="Jonin",name="JONIN"}};told(fx,1.2);assert(#fx.queue==0 and not (fx.drawn and fx.drawn.level),"its page came at the end of its fight")
	K.enabled=was
	fx.queue={{kind="level",kit="Lion",level=7,points=3},{kind="learn",name="Wire Trap",cost=1,id="x"}}
	told(fx,1.5);assert(fx.drawn.level);told(fx,.05,false);assert(not fx.drawn.level and #fx.queue==1)
	told(fx,1.5);assert(fx.drawn.strip.Visible,"what waited is lost")
	-- F3, in the middle of it
	local hud=v.ink.hud4;v.ink.hud4=nil;told(fx,.05);assert(not fx.drawn.strip.Visible)
	v.ink.hud4=hud;H.load("Shared/Config").UI4=nil
end)
test("what takes the screen waits for his feet; on a phone the news waits for the goal, and the goal for the news",function()
	local fx=teller(1600,900)
	local floor=env.Enum.Material.Air
	local human=setmetatable({},{__index=function(_,k) return if k=="FloorMaterial" then floor else nil end})
	player.Character={FindFirstChildOfClass=function() return human end}
	fx.queue={{kind="level",kit="Lion",level=7,points=3}}
	told(fx,3);assert(not fx.drawn.level and #fx.queue==1,"in the middle of a leap")
	floor=env.Enum.Material.Plastic;told(fx,.3);assert(fx.drawn.level,"he has landed");fx.drawn:hush()
	-- (six seconds in the air: it does not wait for ever)
	floor=env.Enum.Material.Air;fx.busyUntil=0;fx.queue={{kind="level",kit="Lion",level=8,points=3}};told(fx,6.5);assert(#fx.queue==0)
	player.Character=nil
	local small,v=teller(844,390,true)
	v.goal.Visible=true
	small.queue={{kind="learn",name="Wire Trap",cost=1,id="x"}};told(small,2);assert(not small.drawn.strip.Visible,"one over the other")
	v.goal.Visible=false;told(small,.5);assert(small.drawn.strip.Visible and v.ink.hud4.quiet==true)
	told(small,7);assert(not small.drawn.strip.Visible and v.ink.hud4.quiet==nil,"the goal never comes back")
	-- a computer has room for both
	local large,w=teller(1600,900);w.goal.Visible=true
	large.queue={{kind="learn",name="Wire Trap",cost=1,id="x"}};told(large,1.2);assert(large.drawn.strip.Visible and w.ink.hud4.quiet==nil)
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("NinjaDuel what he gains (DESIGN V8): "..passed.." PASS (headless; the look is a Studio check)")
