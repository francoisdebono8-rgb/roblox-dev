-- (DEV 26/12, the DESIGN's V7) A new rank (Client/RankUp) and its plate (Client/RankPlate): made for real on stand-in screen
-- objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: passage-de-rang and its phone), then
-- its rules: when it comes, its four beats, what a rank really brings, how one leaves it, what is left behind.
-- How it looks is drawn by ND_UI_CAS=rang tools/ui/dessine.py victoire@1600x900 and seen in Studio.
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
env.warn=function() end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local frames={}
local before=env.game
local screens=Gui.new("PlayerGui")
local lighting=Gui.new("Frame")
local focus={}
env.workspace.CurrentCamera=Gui.new("Camera")
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end}} end
	if name=="Lighting" then return lighting end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return setmetatable({TopbarInset=roblox.Rect.new(0,0,1600,58)},{__index=focus,__newindex=focus}) end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local UI=H.load("Client/UI")
local R=H.load("Client/RankUp")
local Plate=H.load("Client/RankPlate")
local E=H.load("Client/FightEnd")
local F=H.load("Client/FightHud")
local Ranked=H.load("Shared/Ranked")
local U=roblox.UDim2

local function screen(w,h) Gui.view={X=w,Y=h};local gui=Gui.new("ScreenGui",screens);return setmetatable({gui=gui},{__index=UI}) end
local JONIN={before=1438,after=1462,delta=24,rankUp=true,purse=700,rank=Ranked.rank(1462)}
local function run(seconds) for _=1,math.ceil(seconds*60) do clock+=1/60;for _,fn in frames do fn(1/60) end end end
-- (the same, seen a few times only)
local function wait(seconds) for _=1,4 do clock+=seconds/4;for _,fn in frames do fn(1/60) end end end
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
-- a box of a turned group, upright on the screen
local function turned(group,b)
	local o,a=Gui.box(group),math.rad(group.Rotation)
	local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
	for _,p in {{b.x,b.y},{b.x+b.w,b.y},{b.x,b.y+b.h},{b.x+b.w,b.y+b.h}} do
		local x,y=p[1]-o.x,p[2]-o.y
		local X,Y=o.x+x*math.cos(a)-y*math.sin(a),o.y+x*math.sin(a)+y*math.cos(a)
		x0,y0,x1,y1=math.min(x0,X),math.min(y0,Y),math.max(x1,X),math.max(y1,Y)
	end
	return {x=x0,y=y0,w=x1-x0,h=y1-y0}
end
local function middle(b) return {x=b.x+b.w/2,y=b.y+b.h/2} end

for _,s in {{"passage-de-rang",1600,900},{"passage-de-rang-telephone",844,390}} do
	local page,w,h=s[1],s[2],s[3]
	test("« "..page.." »: everything stands where the mock-up has it, in its colours",function()
		local phone=w<1000
		local p=R.new(screen(w,h));p:open(JONIN);wait(3)
		-- the night: its two edges, which do not lean the same
		local band=layers(page,"la nuit, un seul coup")[1]
		local function edge(i,x) local n=p.night[i];local a=math.rad(n.Rotation);local side=if i==1 then -1 else 1
			local ex,ey=n.Position.X.Offset-math.sin(a)*side*n.Size.Y.Offset/2,n.Position.Y.Offset+math.cos(a)*side*n.Size.Y.Offset/2
			return ey+(x-ex)*math.tan(a) end
		near("the night",{top=edge(1,w),foot=edge(2,0)},{top=band.y,foot=band.y+band.h},2)
		near("the night, the other ends",{left=edge(1,0),right=edge(2,w)},{left=h*.30,right=h*.74},2.5)
		assert(hex(p.night[1].BackgroundColor3)==band.couleur and p.night[1].BackgroundTransparency==0)
		local b=Gui.box(p.brush);local l=layers(page,"coup de pinceau")[1];near("the brush",b,{x=l.x,y=l.y,w=l.l,h=l.h})
		b=Gui.box(p.him);l=layers(page,"lui")[1];near("him",{x=b.x+b.w/2,y=b.y,h=b.h},{x=l.x+l.l/2,y=l.y,h=l.h})
		-- the three plates
		l=layers(page,"plaque Jonin")[1]
		local face=turned(p.holds.plate,Gui.box(p.plates.plate.layers[1]))
		near("the new plate",middle(face),{x=l.x+l.l/2,y=l.y+l.h/2},2)
		assert(math.abs(face.w/l.l-1)<.04 and math.abs(face.h/l.h-1)<.09,string.format("the plate is %.0f x %.0f, %.0f x %.0f in the mock-up",face.w,face.h,l.l,l.h))
		assert(p.holds.plate.Rotation==-7 and hex(p.plates.plate.layers[2].ImageColor3)=="#DDE3EE")
		for i,k in {"left","right"} do
			-- (the mock-up measures the whole plate, of which half is hidden)
			local o,a=p.holds[k],layers(page,"plaque Chunin")[i]
			near("the "..k.." half",{x=Gui.box(o).x,y=Gui.box(o).y,turn=o.Rotation},{x=a.x+a.l/2,y=a.y+a.h/2,turn=if i==1 then -24 else 18},2)
			local g=p.plates[k].layers[2]
			assert(hex(g.ImageColor3)=="#D08B4E" and g.ImageRectSize.X==264 and g.ImageRectOffset.X==(if i==1 then 0 else 264))
			assert(math.abs(g.ImageTransparency-.1)<.001)
		end
		-- its name, cut, and the red line
		local word=layers(page,"Lame JONIN")[1]
		local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
		for _,d in p.word.gui:GetDescendants() do if d:IsA("ImageLabel") then local q=Gui.box(d);x0,y0,x1,y1=math.min(x0,q.x),math.min(y0,q.y),math.max(x1,q.x+q.w),math.max(y1,q.y+q.h) end end
		local soft=.036*(if phone then 66 else 150)
		near("the name",turned(p.holds.name,{x=x0+soft,y=y0+soft,w=x1-x0-2*soft,h=y1-y0-2*soft}),{x=word.x,y=word.y,w=word.l,h=word.h},if phone then 11 else 23)
		l=layers(page,"trait","le rang")[1];near("the red line",turned(p.holds.name,Gui.box(p.under)),{x=l.x,y=l.y,w=l.l,h=l.h},if phone then 6 else 12)
		-- what it brings
		local texts=layers(page,"texte","ce qu'il gagne")
		for i,q in p.items do
			local t=texts[i]
			assert(q.word.Visible and q.word.Text==t.mots,q.word.Text.." / "..t.mots)
			local g=Gui.box(q.word)
			near(t.mots,{y=g.y+g.h/2,size=q.word.TextSize},{y=t.y+t.h/2,size=t.corps*1.21},1.6)
			near(t.mots.."'s place",{x=g.x},{x=t.x},if i<3 then (if phone then 5 else 8) else (if phone then 24 else 36))
			assert(hex(q.word.TextColor3)==t.couleur)
		end
		-- the way on
		l=layers(page,"trait")[2];b=Gui.box(p.go);assert(b.x<=l.x+1 and b.y<=l.y+2 and b.x+b.w>=l.x+l.l-2 and b.y+b.h>=l.y+l.h-3,string.format("%.0f %.0f %.0f %.0f / %.0f %.0f %.0f %.0f",b.x,b.y,b.w,b.h,l.x,l.y,l.l,l.h))
		local out=layers(page,"texte");l=out[#out];b=Gui.box(p.goWord)
		near("Carry on",{x=b.x+b.w/2,y=b.y+b.h/2,size=p.goWord.TextSize},{x=l.x+l.l/2,y=l.y+l.h/2,size=l.corps*1.21},2)
		assert(p.goWord.Text==l.mots)
	end)
end
test("four beats: the old plate whole then split, the new one struck and still, its name whole then cut, then what it brings",function()
	local p=R.new(screen(1600,900));p:open(JONIN)
	assert(not p.holds.plate.Visible and not p.holds.name.Visible and not p.items[1].word.Visible)
	run(1/60)
	-- (whole: its two halves touch, where the new one will be)
	near("the old plate",{x=p.holds.left.Position.X.Offset,y=p.holds.left.Position.Y.Offset,turn=p.holds.left.Rotation},{x=424,y=360,turn=-7},2)
	near("its other half",{x=p.holds.right.Position.X.Offset,y=p.holds.right.Position.Y.Offset},{x=424,y=360},2)
	run(.28);assert(p.holds.left.Rotation==-24 and p.holds.plate.Visible and not p.holds.name.Visible)
	run(.05);local z=p.plates.plate.layers[1].Size;run(.05);assert(p.plates.plate.layers[1].Size==z and p.struck,"it moves after the blow")
	assert(p.holds.name.Visible and not p.wasCut);local whole=#p.word.gui:GetChildren();run(.1);assert(p.wasCut and #p.word.gui:GetChildren()==2*whole,"the name is not cut")
	run(.5);assert(not p.items[1].word.Visible)
	run(.12);assert(p.items[1].word.Visible and not p.items[2].word.Visible);run(.35);assert(p.items[3].word.Visible and p.items[3].word.TextTransparency<.2)
end)
test("nothing waits for it: Carry on answers from the first frame, a press elsewhere goes to the end",function()
	local back=0
	local p=R.new(screen(1600,900),function() back+=1 end)
	p:open(JONIN);run(1/60);p.button.Activated:Fire()
	assert(back==1 and not p.shown and not p.root.Visible and not p.ground.Visible)
	p:open(JONIN);run(1/60);p.skip.Activated:Fire();run(1/60)
	assert(p.shown and p.items[3].word.Visible and p.holds.left.Rotation==-24 and p.wasCut)
	p.skip.Activated:Fire();assert(p.shown,"a second press closed it")
	assert(p.button.ZIndex>p.skip.ZIndex and Gui.box(p.button).h>=48)
	p:close();assert(back==1,"the street came back: it is not his press")
end)
test("what a rank really brings: its plate, its purse once, what a win over one of it pays",function()
	local function s(rating,purse) local out={};for _,g in R.gains(Ranked.rank(rating),purse) do table.insert(out,g[2]) end;return table.concat(out," | ") end
	assert(s(1462,700)=="The silver plate | +700 Ryō | 55 Ryō a win",s(1462,700))
	assert(s(1462,0)=="The silver plate | 55 Ryō a win","a purse he had already")
	assert(s(2100,3000)=="The crimson plate | +3000 Ryō | 120 Ryō a win" and s(1120,200)=="The iron plate | +200 Ryō | 20 Ryō a win")
	assert(R.old({before=1438})=="Chunin" and R.old({before=1099})=="Academy")
	for _,r in Ranked.Ranks do assert(Plate.METAL[r.id] and Plate.WORD[r.emblem],r.id.." has no plate") end
end)
test("the longest rank keeps clear of him, at every size; nothing is read off the screen",function()
	for _,view in {{1600,900},{1280,720},{1024,768},{2560,1080},{844,390},{667,375}} do
		for _,rating in {900,1120,1260,1462,1750,2100} do
			local p=R.new(screen(view[1],view[2]));p:open({before=1000,rankUp=true,purse=3000,rank=Ranked.rank(rating)});wait(3)
			local M,u=p.M,p.u
			assert(p.word.width<=(if M==R.PHONE then 331 else 701)*u)
			for _,q in p.items do if q.on then local b=Gui.box(q.word);assert(b.x>=0 and b.x+b.w<=view[1] and b.y+b.h<=view[2]+1,q.word.Text.." at "..view[1]) end end
			local b=Gui.box(p.button);assert(b.x+b.w<=view[1] and b.y<view[2] and b.h>=48)
		end
	end
end)

-- ------------------------------------------------------------------ with the card before it
local function card(ranked)
	local ui=screen(1600,900)
	local function box(parent,name,class) local g=Gui.new(class or "Frame",parent);g.Name=name;return g end
	ui.result=box(ui.gui,"Result");ui.result.Size=U.fromScale(1,1);ui.resultBox=box(ui.result,"Card")
	for _,k in {"resultNote","resultRyo","resultKit","resultRankSub"} do ui[k]=box(ui.resultBox,k,"TextLabel");ui[k].Text="" end
	for _,k in {"resultGains","resultRankRow"} do ui[k]=box(ui.resultBox,k);ui[k].Visible=false end
	for i,k in {"rematchButton","rosterButton"} do ui[k]=box(ui.resultBox,k,"TextButton");ui[k].Text=if i==1 then "REMATCH" else "BACK TO KONOHA";Gui.new("UIStroke",ui[k]) end
	local e=E.new(ui);e:turn(true)
	local h,b={who="FORGESTUDIO",fighterId="Lion",health=80,maxHealth=100},{who="SUMI",fighterId="Leaf",health=0,maxHealth=100}
	local data={phase="Result",epoch=4,winner="PlayerFighter",roundsToWin=1,wins={human=1,bot=0},human=h,bot=b,progress={ranked=ranked}}
	ui.result.Visible=true
	local function on(seconds) for _=1,math.ceil(seconds*8) do clock+=1/8;e:draw(data,h,b);for _,fn in frames do fn(1/60) end end end
	return e,ui,on,data
end
test("it comes after the card has been read, hides it, gives it back; once for a fight",function()
	local e,ui,on,data=card(JONIN)
	focus.SelectedObject=ui.rematchButton
	on(1.5);assert(e.root.Visible and e.ground.Visible and not e.passage.shown,"it did not let him read")
	on(1);assert(e.passage.shown and not e.root.Visible and not e.ground.Visible,"two pages at once")
	assert(focus.SelectedObject==e.passage.button,"a pad is still on the card's button")
	e.passage.button.Activated:Fire()
	assert(e.root.Visible and e.ground.Visible and not e.passage.shown and focus.SelectedObject==ui.rematchButton)
	on(4);assert(not e.passage.shown,"it came twice")
	data.epoch=5;on(3);assert(e.passage.shown,"the next one does not come")
	-- the street comes back in the middle of it
	ui.result.Visible=false;assert(not e.passage.shown and not e.passage.root.Visible and not e.passage.ground.Visible and not e.blur.Enabled)
end)
-- (found by Client/DevTour: the card it had hidden stayed hidden, the next fight ended on an empty screen)
test("another duel begins while it is up: the end of that one is there",function()
	local e,_,on,data=card(JONIN)
	on(3);assert(e.passage.shown and not e.root.Visible)
	local over=table.clone(data)
	data.phase="Duel";data.epoch=6;on(1);assert(not e.passage.shown and not e.ground.Visible)
	for k,v in over do data[k]=v end
	data.epoch=6;data.progress={ranked={before=1462,after=1480,delta=18,rank=Ranked.rank(1480)}}
	on(1);assert(e.shownAt and e.root.Visible and e.ground.Visible and not e.passage.shown,"the next end is drawn on nothing")
end)
test("a fight that gives no rank has none of it",function()
	for _,r in {{before=1300,after=1320,delta=20,rank=Ranked.rank(1320)},{before=1260,after=1245,delta=-15,rankDown=true,rank=Ranked.rank(1245)}} do
		local e,_,on=card(r);on(4);assert(not e.passage and e.root.Visible)
	end
	local e,_,on=card(nil);on(4);assert(not e.passage)
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("NinjaDuel a new rank (DESIGN V7): "..passed.." PASS (headless; the look is a Studio check)")
