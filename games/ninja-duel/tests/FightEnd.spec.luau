-- (DEV 26/12, the DESIGN's V7) The end of a fight (Client/FightEnd): made for real on stand-in screen objects
-- (tools/ui/gui) and laid beside the mock-ups' own measures (docs/design/systeme/maquettes/a-integrer/mesures.json:
-- victoire, defaite, and their phones), then its rules: which sentence, which gains, what the two buttons say, what they
-- still send, back and forth with the card before it.
-- How it looks is drawn by tools/ui/dessine.py (« victoire », « perdu ») and seen in Studio.
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
-- (how long each letter of Inter is, in heights of line: written by tools/ui/dessine.py from the font itself)
Gui.metrics=serde.decode("json",fs.readFile("tools/ui/inter.json"))
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local env=H.envBase
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
env.warn=function() end
local clock=100
local realOs=env.os or os
env.os=setmetatable({clock=function() return clock end},{__index=realOs})
local frames={}
local before=env.game
local screens=Gui.new("PlayerGui")
local lighting=Gui.new("Frame");lighting.Name="Lighting"
local lens=Gui.new("Camera");env.workspace.CurrentCamera=lens
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end}} end
	if name=="Lighting" then return lighting end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return {TopbarInset=roblox.Rect.new(0,0,1600,58),GetGuiInset=function() return roblox.Vector2.zero,roblox.Vector2.zero end} end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local UI=H.load("Client/UI")
local E=H.load("Client/FightEnd")
local F=H.load("Client/FightHud")
local Body=H.load("Client/FightBody")
local U,C3=roblox.UDim2,roblox.Color3

-- ------------------------------------------------------------------ stand-ins
local function box(parent,name,class) local g=Gui.new(class or "Frame",parent);g.Name=name;return g end
-- The card before it, reduced to what the new one reads.
local function card(w,h)
	Gui.view={X=w,Y=h}
	local gui=Gui.new("ScreenGui",screens)
	local result=box(gui,"Result");result.Size=U.fromScale(1,1);result.BackgroundTransparency=.35;result.Visible=false
	local resultBox=box(result,"Card");resultBox.Size=U.fromOffset(900,560)
	local ui=setmetatable({gui=gui,result=result,resultBox=resultBox},{__index=UI})
	for _,k in {"resultNote","resultRyo","resultKit","resultRankSub"} do ui[k]=box(resultBox,k,"TextLabel");ui[k].Text="" end
	for _,k in {"resultGains","resultRankRow"} do ui[k]=box(resultBox,k);ui[k].Visible=false end
	for i,k in {"rematchButton","rosterButton"} do
		local b=box(resultBox,k,"TextButton");b.Position=U.fromOffset(30+360*(i-1),448);b.Size=U.fromOffset(318,80);b.BackgroundTransparency=.1;b.Text=if i==1 then "REMATCH" else "BACK TO KONOHA"
		Gui.new("UIStroke",b);ui[k]=b
	end
	return ui
end
local function side(who,left,hits) return {who=who,fighterId="Lion",health=left*100,maxHealth=100,comboHits=hits or 0} end
-- A fight of `seconds`, then its card. `case`: {won, wins, progress, left, hits, ryo, …}
local function fight(ui,case)
	ui.resultGains.Visible=case.ryo~=nil;ui.resultRyo.Text=case.ryo or "";ui.resultNote.Text=case.note or ""
	ui.resultLines=case.lines
	ui.resultRankRow.Visible=case.rank~=nil;ui.resultRankSub.Text=case.rank or ""
	if case.again then ui.rematchButton.Text=case.again end
	if case.forest then ui.rematchButton.Visible=false;ui.rosterButton.Visible=false end
	local page=E.new(ui);page:turn(true)
	local h,b=side("FORGESTUDIO",.8),side(case.who or "THE WANDERER",case.left or 0,case.hits or 7)
	local data={phase="Duel",epoch=1,round=1,roundsToWin=case.rounds or 2,wins=case.wins or {human=2,bot=1},human=h,bot=b,progress=case.progress,spectate=case.spectate,cup=case.cup,master=case.master,online=case.online}
	page:draw(data,h,b)
	for _=1,case.seconds or 102 do for _=1,4 do clock+=.25;page:draw(data,h,b) end end
	data.phase="Result";data.winner=if case.won==false then "AIFighter" else "PlayerFighter"
	b.comboHits=0
	ui.result.Visible=true
	page:draw(data,h,b)
	local function on(seconds) for _=1,math.ceil(seconds*60) do clock+=1/60;page:draw(data,h,b);for _,fn in frames do fn(1/60) end end end
	return page,data,on,h,b
end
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
local function at(l) return {x=l.x,y=l.y,w=l.l,h=l.h} end
-- What a tilted group's child covers on the screen, upright. (`b`: a box of its own instead)
local function turned(group,g,b)
	local o=Gui.box(group)
	b=b or Gui.box(g)
	local a=math.rad(group.Rotation)
	local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
	for _,p in {{b.x,b.y},{b.x+b.w,b.y},{b.x,b.y+b.h},{b.x+b.w,b.y+b.h}} do
		local x,y=p[1]-o.x,p[2]-o.y
		local X,Y=o.x+x*math.cos(a)-y*math.sin(a),o.y+x*math.sin(a)+y*math.cos(a)
		x0,y0,x1,y1=math.min(x0,X),math.min(y0,Y),math.max(x1,X),math.max(y1,Y)
	end
	return {x=x0,y=y0,w=x1-x0,h=y1-y0}
end
-- A tilted text: its left and its foot (the two that do not hang on how long the stand-in font says it is), its size.
local function said(group,t) local b=turned(group,t);return {x=b.x,foot=b.y+b.h,size=t.TextSize} end
local function drawnText(l) return {x=l.x,foot=l.y+l.h,size=l.corps*F.EM} end
local function hex(c) return "#"..string.upper(c:ToHex()) end

-- ------------------------------------------------------------------ places
local WON={won=true,ryo="+180 RYŌ",progress={ranked={delta=22}},hits=0,lines={}}
local LOST={won=false,left=.12,ryo="+40 RYŌ",progress={ranked={delta=-9}},hits=7,lines={}}
for _,s in {{"victoire",1600,900,WON},{"defaite",1600,900,LOST},{"victoire-telephone",844,390,WON},{"defaite-telephone",844,390,LOST}} do
	local page,w,h,case=s[1],s[2],s[3],s[4]
	test("« "..page.." »: everything stands where the mock-up has it, at its size, in its colours",function()
		local ui=card(w,h)
		local end_,_,on=fight(ui,case)
		on(2)
		local phone=w<1000
		-- the band: its upper edge on the right of the screen, its lower one on the left
		local band=layers(page,"la bande")[1]
		local a=math.rad(end_.band.Rotation)
		local mid,half=end_.band.Position,end_.band.Size.Y.Offset/2/math.cos(a)
		local reach=math.tan(a)*w/2
		near("the band",{top=mid.Y.Offset-half+reach},{top=band.y},1)
		-- (the phone's mock-up leans its foot a degree less than its top, 372 to 306: ours are parallel, the same in the middle)
		near("the band's foot",{foot=mid.Y.Offset+half-(if phone then 0 else reach)},{foot=if phone then (372+306)/2 else band.y+band.h},1)
		assert(end_.band.Size.X.Offset*math.cos(a)>w+half*2*math.abs(math.sin(a)),"the band stops before the edge of the screen")
		assert(hex(end_.band.BackgroundColor3)==band.couleur and math.abs(1-end_.band.BackgroundTransparency-band.opacite)<.001)
		if not phone then
			local line=layers(page,"fil")[1]
			for i,e in end_.edges do
				local m,t=e.Position,e.Size.Y.Offset/2/math.cos(a)
				local x=if i==1 then w else 0
				local y=m.Y.Offset+math.tan(a)*(x-m.X.Offset)+(if i==1 then -t else t)
				near("the line "..i,{y=y},{y=if i==1 then line.y else line.y+line.h},1)
				assert(e.Visible and hex(e.BackgroundColor3)==line.couleur)
			end
		else assert(not end_.edges[1].Visible) end
		if case.won and not phone then near("the dots",Gui.box(end_.dots),at(layers(page,"trame")[1])) end
		assert(end_.dots.Visible==(case.won and not phone))
		near("the brush",Gui.box(end_.brush),at(layers(page,"coup de pinceau")[1]))
		local him,his=Gui.box(end_.him),layers(page,"lui")[1]
		near("him",{mid=him.x+him.w/2,y=him.y,h=him.h},{mid=his.x+his.l/2,y=his.y,h=his.h})
		-- the verdict, cut in two
		local word=layers(page,if case.won then "Lame VICTORY" else "Lame DEFEATED")[1]
		local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
		for _,d in end_.title.gui:GetDescendants() do if d:IsA("ImageLabel") and d.Visible then
			local b=Gui.box(d);x0,y0,x1,y1=math.min(x0,b.x),math.min(y0,b.y),math.max(x1,b.x+b.w),math.max(y1,b.y+b.h)
		end end
		-- (each letter's picture has a margin around its ink, .036 of a capital, and each half of it covers a little of
		-- the other: laid over the mock-up it is within two pixels)
		local cap=(if case.won then end_.M.won else end_.M.lost)[3]
		local soft=.036*cap
		near("the verdict",turned(end_.verdict,nil,{x=x0+soft,y=y0+soft,w=x1-x0-2*soft,h=y1-y0-2*soft}),at(word),if phone then 10 else 20)
		assert(math.abs(end_.verdict.Rotation-word.angle)<.05)
		assert(end_.under.Visible==case.won)
		if case.won then near("the red line",turned(end_.verdict,end_.under),at(layers(page,"trait","le verdict")[1]),if phone then 6 else 12) end
		-- what he gained
		local texts=layers(page,"texte","ce qu'il gagne")
		assert(end_.say.Text==texts[1].mots,end_.say.Text.." / "..texts[1].mots)
		near("the sentence",said(end_.earned,end_.say),drawnText(texts[1]))
		for i,q in end_.items do
			-- (the mock-up's « +1 page » has nothing in the game: there, his best string)
			local l=texts[i+1]
			if l.mots=="+1 page" then assert(not q.word.Visible) else
				assert(q.word.Visible and q.word.Text==l.mots,q.word.Text.." / "..l.mots)
				-- (the mock-up spaces them by a guess of their length: ours keep the same gap whatever they read)
				local b,want=said(end_.earned,q.word),drawnText(l)
				near(l.mots,{size=b.size},{size=want.size})
				-- (the mock-up guesses their lengths: its gaps go from 46 to 57, ours are all the same)
				if i==1 then near(l.mots,b,want) else near(l.mots,{x=b.x},{x=want.x},if phone then 6 else 9) end
				local drawn=layers(page,"icone "..(if i==1 then "shop" elseif i==2 then "trophy" else "strike"),"ce qu'il gagne")[1]
				local s=turned(end_.earned,q.sign)
				-- (its ink inside the picture of the sign, as far from the word)
				local dx,dy=drawn.x-want.x+b.x,drawn.y-want.foot+b.foot
				assert(dx>=s.x-1 and dy>=s.y-1 and dx+drawn.l<=s.x+s.w+1 and dy+drawn.h<=s.y+s.h+1 and drawn.l>s.w*.6,l.mots.."'s sign")
			end
			assert(hex(q.word.TextColor3)==l.couleur)
		end
		-- the two ways out
		local stroke=layers(page,"trait")[case.won and 2 or 1]
		local b=Gui.box(end_.go)
		assert(b.x<=stroke.x+1 and b.y<=stroke.y+1 and b.x+b.w>=stroke.x+stroke.l-1 and b.y+b.h>=stroke.y+stroke.h-2,string.format("the stroke: %.1f %.1f %.1f %.1f / %.1f %.1f %.1f %.1f",b.x,b.y,b.w,b.h,stroke.x,stroke.y,stroke.l,stroke.h))
		near("the stroke",{x=b.x,h=b.h},{x=stroke.x,h=stroke.h},1)
		local outs={};for _,l in measures[page].calques do if l.calque=="texte" and l.dans==nil then table.insert(outs,l) end end
		local go=Gui.box(end_.goWord)
		assert(end_.goWord.Text==outs[1].mots,end_.goWord.Text)
		near(outs[1].mots,{mid=go.x+go.w/2,middle=go.y+go.h/2,size=end_.goWord.TextSize},{mid=outs[1].x+outs[1].l/2,middle=outs[1].y+outs[1].h/2,size=outs[1].h},2)
		local back=Gui.box(end_.back)
		assert(end_.back.Text==outs[2].mots)
		near(outs[2].mots,{x=back.x,middle=back.y+back.h/2,size=end_.back.TextSize},{x=outs[2].x,middle=outs[2].y+outs[2].h/2,size=outs[2].h},2)
		assert(hex(end_.back.TextColor3)==outs[2].couleur)
	end)
end
test("the lens holds the whole of him, fist up or on one knee, and he fills his picture",function()
	for _,size in {roblox.Vector3.new(5,6.4,2.4),roblox.Vector3.new(5.4,4.1,3.2),roblox.Vector3.new(4,5,1),roblox.Vector3.new(6,4,2)} do
		local mid=roblox.Vector3.new(0,2,0)
		local cf=Body.lens(mid,size,E.TURN)
		local tan=math.tan(math.rad(Body.FOV)/2)
		local top=0
		for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
			local p=cf:PointToObjectSpace(mid+roblox.Vector3.new(x*size.X,y*size.Y,z*size.Z)/2)
			local sx,sy=p.X/-p.Z/tan,p.Y/-p.Z/tan
			assert(math.abs(sx)<=1.02 and math.abs(sy)<=1.02,"cut: "..tostring(size))
			top=math.max(top,math.abs(sx),math.abs(sy))
		end end end
		assert(top>.8,"small in his picture: "..top)
		-- (seen from the front: he looks towards -Z)
		assert(cf.Position.Z<mid.Z and math.abs(cf.Position.X)<-cf.Position.Z*.5)
	end
end)

-- ------------------------------------------------------------------ words
test("one sentence: how it went when he wins, how close it was when he loses",function()
	assert(E.sentence(true,{human=2,bot=1},2,102)=="Two rounds to one, 1 min 42")
	assert(E.sentence(true,{human=1,bot=0},1,34)=="Over in 34 s" and E.sentence(true,nil,1,0)=="Clean")
	assert(E.sentence(false,nil,2,80,.12)=="He had 12% left. You were that close." and E.sentence(false,nil,2,80,.12,nil,true)=="He had 12% left. That close.")
	assert(E.sentence(false,nil,2,80,.8)=="He had 80% left." and E.sentence(false,nil,2,80,.004)=="He had 1% left. You were that close.")
	assert(E.sentence(false,nil,2,80,.3,"Paper Yuki")=="Paper Yuki had 30% left. You were that close.","a rival is named, she may be a woman")
	assert(E.time(59.6)=="1 min 00" and E.time(8)=="8 s" and E.time(.2)==nil)
end)
test("his purse, whatever the old card says of it",function()
	local function p(t) local a,b=E.purse(t);return tostring(a).." | "..tostring(b) end
	assert(p("+180 RYŌ")=="+180 | nil")
	for _,thug in {{won=true,ryo=60},{won=false,ryo=-20},{won=true,ryo=120,hunt=true},{won=false,ryo=0,hunt=true}} do
		local a,b=E.purse(UI.thugLine(thug))
		assert(a==(if thug.hunt and not thug.won then nil elseif thug.ryo<0 then tostring(thug.ryo) else "+"..thug.ryo),UI.thugLine(thug).." gives "..tostring(a))
		assert(b and not string.find(b,"+",1,true),tostring(b))
	end
	assert(p("NO RYŌ THIS TIME")=="nil | NO RYŌ THIS TIME" and p("DEFEATS PAY NOTHING MORE TODAY (3 PAID)")=="nil | DEFEATS PAY NOTHING MORE TODAY (3 PAID)" and p(nil)=="nil | nil")
	local more=E.more({ryo=UI.thugLine({won=true,ryo=60})})
	assert(#more==1 and more[1]=="You took his purse",tostring(more[1]))
end)
test("three gains at most, never an empty one, and the most telling lines first",function()
	local g=E.gains({ryo="+180 RYŌ",delta=22,level=7,best=9})
	assert(#g==3 and g[1][2]=="+180" and g[2][2]=="+22" and g[3][2]=="Level 7")
	g=E.gains({ryo="NO RYŌ THIS TIME",xp=60,best=2});assert(#g==1 and g[1][2]=="+60 XP")
	g=E.gains({best=7});assert(#g==1 and g[1][2]=="Best combo 7")
	assert(#E.gains({})==0)
	local more=E.more({ryo="+40 RYŌ",first=3,lines={'<font color="#FFD700">EARNED: GOD PUNCHER.</font>',"YOU CAN LEARN FASTER LOTUS: MENU, SKILL TREE."},said="Sumi: “Good.”",names={["FASTER LOTUS"]="Faster Lotus",["GOD PUNCHER"]="God Puncher"}})
	assert(more[1]=="First win of the day: Ryō ×3" and more[2]=="Earned: God Puncher." and more[3]=="Sumi: “Good.”" and more[4]=="You can learn Faster Lotus: Menu, skill tree.",table.concat(more," / "))
end)
test("the old card shouts, this one speaks, and every name keeps its capitals",function()
	UI.loud("Faster Lotus");UI.loud("PUSH-UPS");UI.loud("Jun the Echo")
	local function s(t) return E.plain(t,UI.PROPER) end
	assert(s("YOU CAN LEARN FASTER LOTUS: MENU, SKILL TREE.")=="You can learn Faster Lotus: Menu, skill tree.")
	assert(s("YOU CAN BUY PUSH-UPS: 800 RYŌ.")=="You can buy Push-ups: 800 Ryō.",s("YOU CAN BUY PUSH-UPS: 800 RYŌ."))
	assert(s("65 BEHIND JUN THE ECHO  •  135 MORE TO CHUNIN")=="65 behind Jun the Echo, 135 more to Chunin",s("65 BEHIND JUN THE ECHO  •  135 MORE TO CHUNIN"))
	assert(s("AT LEVEL 4: WIN THE KIT OF THE FATED GENIUS.")=="At level 4: win the kit of The Fated Genius.",s("AT LEVEL 4: WIN THE KIT OF THE FATED GENIUS."))
	assert(s("")=="" and E.plain(nil)=="")
end)
test("what its two buttons say, for everything the old ones can say, and it fits on the thick of the stroke",function()
	assert(E.again("REMATCH",true)=="Fight again" and E.again("REMATCH",false)=="Take your revenge" and E.again(nil,true)=="Fight again" and E.again("REVENGE",false)=="Take your revenge")
	assert(E.again("NEXT: JUN THE ECHO",true,UI.PROPER)=="Next: Jun the Echo",E.again("NEXT: JUN THE ECHO",true,UI.PROPER))
	assert(E.leave("BACK TO KONOHA")=="Back to the village" and E.leave("LEAVE THE TOURNAMENT")=="Leave the tournament" and E.leave("RETURN TO THE ROSTER")=="Back to the fighters")
	-- every label Client/UI can put there (read from its own lines)
	local src=fs.readFile("src/Client/UI.luau")
	local labels={}
	for line in string.gmatch(src,"[^\n]+") do if string.find(line,"rematchButton.Text=",1,true) or string.find(line,"elseif online.theirRematch",1,true) then for t in string.gmatch(line,'"([^"]+)"') do labels[t]=true end end end
	local n=0
	for t in labels do n+=1;for _,won in {true,false} do local said=E.again(t,won);assert(string.upper(said)~=said and not string.find(said,"•",1,true) and not string.find(said,"opponent",1,true),t.." says "..said) end end
	assert(n>=6,"only "..n.." labels found")
	for _,view in {{1600,900},{844,390},{1024,768}} do
		for t in labels do
			local ui=card(view[1],view[2])
			local page,_,on=fight(ui,{won=false,left=.5,again=t,ryo="+40 RYŌ",lines={},progress={}})
			on(.1)
			local b,w=Gui.box(page.go),page.goWord
			local mid,long=Gui.box(w).x+Gui.box(w).w/2,w.TextBounds.X
			-- (the mock-up's own « Take your revenge » ends at .81)
			assert((mid-long/2-b.x)/b.w>.055 and (mid+long/2-b.x)/b.w<.83,t..string.format(": from %.2f to %.2f of the stroke",(mid-long/2-b.x)/b.w,(mid+long/2-b.x)/b.w))
			assert(b.x+b.w<=view[1] and b.x>view[1]*.4)
		end
	end
end)
test("a line too long to stand beside him gives its place to the next",function()
	local ui=card(1600,900)
	local long="YOU CAN WIN THE KITS OF THE FATED GENIUS, THE UNTOUCHABLE AND THE COPYCAT: FIND THEM IN KONOHA."
	local page,_,on=fight(ui,{won=false,left=.12,ryo="+40 RYŌ",progress={},lines={"YOU CAN LEARN FASTER LOTUS: MENU, SKILL TREE.",long,"FOLDED FUMA: 20 RYŌ TO GO."}})
	on(2)
	assert(string.find(page.extra[1].Text,"^You can learn") and string.find(page.extra[2].Text,"20 Ryō to go",1,true),page.extra[1].Text.." / "..page.extra[2].Text)
	for _,t in page.extra do assert(t.TextBounds.X<=E.WIDE.room) end
end)

-- ------------------------------------------------------------------ what it follows
test("it counts the fight itself: how long, his best string, what the other has left",function()
	local ui=card(1600,900)
	local page,data,on=fight(ui,{won=false,left=.31,hits=11,seconds=48,ryo="+40 RYŌ",progress={},lines={}})
	assert(math.abs(page.seen.seconds-48)<.6 and page.seen.best==11 and math.abs(page.seen.left-.31)<.001,page.seen.seconds.." s")
	on(1)
	assert(page.say.Text=="He had 31% left. You were that close." and page.items[2].word.Text=="Best combo 11")
	-- the next one starts from nothing
	data.epoch=2;data.phase="Duel";page:draw(data,side("A",1),side("B",1,2))
	assert(page.seen.best==2 and page.seen.seconds==0 and not page.shownAt and not page.blur.Enabled)
end)
test("while the card's figures roll it reads them, each in the place of what it comes to; the level he reaches jumps",function()
	local ui=card(1600,900)
	-- (3 of 100 more than a level: Client/UI's own run)
	ui.resultKit.Text="LION  •  LEVEL 6"
	local page,data,on,h,b=fight(ui,{won=true,ryo="+0 RYŌ",hits=9,progress={mastery=610,amount=40},lines={}})
	ui.earnedRyo=180;ui.earningUntil=clock+1.8
	page:draw(data,h,b)
	local level=UI.levelRun(610,40);assert(#level>1,"the case needs a level gained")
	local final="Level "..level[#level].level
	local place=page.items[2].word.Position
	on(.1)
	place=page.items[2].word.Position
	assert(page.items[1].word.Text=="+0" and page.items[2].word.Text=="Level 6",page.items[1].word.Text.." "..page.items[2].word.Text)
	ui.resultRyo.Text="+97 RYŌ";on(.1)
	assert(page.items[1].word.Text=="+97" and page.items[2].word.Position==place,"it moved")
	ui.resultRyo.Text="+180 RYŌ";ui.resultKit.Text="LION  •  LEVEL "..level[#level].level;on(1/60)
	assert(page.items[2].word.Text==final,page.items[2].word.Text)
	assert(page.items[2].word.TextSize>page.items[2].size*1.2,"it does not jump")
	on(2)
	assert(page.items[2].word.TextSize==page.items[2].size and page.items[2].word.TextColor3==page.ink and page.items[2].word.Position==place)
end)
test("the forest's bandit: no button, nothing to press on",function()
	local ui=card(1600,900)
	local page,_,on=fight(ui,{won=true,forest=true,rounds=1,progress={forest={won=true,say={who="The bandit",line="Fine. Keep your scroll."}}}})
	on(2)
	assert(not page.go.Visible and not page.goWord.Visible and not page.back.Visible)
	assert(page.say.Text=="Over in 1 min 42" and page.extra[1].Text=="The bandit: “Fine. Keep your scroll.”",page.extra[1].Text)
end)
test("a fight he only watched: whose win it is, whole on the band",function()
	local ui=card(1600,900)
	local page,_,on=fight(ui,{won=false,spectate=true,cup={},who="THE HEIR OF THE RED EYES",wins={human=1,bot=2}})
	on(2)
	assert(page.titleSaid=="THE HEIR OF THE RED EYES" and page.title.width<=E.WIDE.name+1 and page.say.Text=="Two rounds to one, 1 min 42",page.titleSaid.." "..page.title.width)
	assert(hex(page.band.BackgroundColor3)=="#F3EAD8","a duel he watched is not his defeat")
end)
test("nothing that is read lies under Roblox's buttons, at every size, and the two buttons are wide enough for a thumb",function()
	for _,view in {{1600,900},{1280,720},{1024,768},{1366,1024},{844,390},{749,388},{667,375},{932,430}} do
		for _,case in {WON,LOST} do
			local ui=card(view[1],view[2])
			local page,_,on=fight(ui,case)
			on(2)
			local seen={page.say,page.goWord,page.back}
			for _,q in page.items do if q.word.Visible then table.insert(seen,q.word) end end
			for _,t in seen do
				local b=if t.Parent==page.earned then turned(page.earned,t) else Gui.box(t)
				assert(b.y>58 or b.x>150,t.Text.." at "..view[1])
				assert(b.x>=0 and b.y+b.h<=view[2]+1 and b.x+b.w<=view[1],t.Text.." leaves the screen of "..view[1])
			end
			for _,b in {ui.rematchButton,ui.rosterButton} do
				local r=Gui.box(b)
				assert(r.h>=43 and r.w>=90,b.Name..": "..r.w.." x "..r.h.." at "..view[1])
			end
			-- his words never pass under him
			assert(page.earned.Position.X.Offset+page.M.room*page.u<=page.himAt.X.Offset+page.him.Size.X.Offset*.32,"room at "..view[1])
		end
	end
end)

-- ------------------------------------------------------------------ back and forth
test("the two buttons are the same ones, over the new art; F3 gives the old card back as it was",function()
	local ui=card(1600,900)
	local function state()
		local out={}
		for _,g in {ui.result,ui.resultBox,ui.rematchButton,ui.rosterButton} do
			out[g.Name]=table.concat({tostring(g.Parent),tostring(g.Visible),tostring(g.BackgroundTransparency),tostring(g.Position),tostring(g.Size),tostring(g.ZIndex),if g:IsA("TextButton") then tostring(g.TextTransparency)..tostring(g:FindFirstChildOfClass("UIStroke").Enabled) else ""}," ")
		end
		return out
	end
	local pressed=0
	ui.rematchButton.Activated:Connect(function() pressed+=1 end)
	local page,data,on,h,b
	do
		ui.result.Visible=true
		local was=state()
		page,data,on,h,b=fight(ui,WON)
		on(2)
		assert(page.root.Visible and not ui.resultBox.Visible and ui.result.BackgroundTransparency==1)
		assert(ui.rematchButton.Parent==page.root and ui.rematchButton.TextTransparency==1 and ui.rematchButton.ZIndex>page.goWord.ZIndex)
		local stroke,button=Gui.box(page.go),Gui.box(ui.rematchButton)
		near("the button on the stroke",button,stroke,.5)
		ui.rematchButton.Activated:Fire();assert(pressed==1,"it does not answer")
		assert(page.blur.Enabled and page.grey.Enabled and page.grey.Saturation>0,"a victory is not lit")
		page:turn(false)
		for k,v in state() do assert(v==was[k],k..": "..was[k].." is now "..v) end
		assert(not page.root.Visible and not page.blur.Enabled and not page.grey.Enabled)
	end
	page:turn(true);page:draw(data,h,b);on(.1);assert(ui.rematchButton.Parent==page.root)
end)
test("back in the street, which comes without a word from the duel, nothing of it stays: no blur, no grey, no band",function()
	for _,glass in {false,true} do
		local ui=card(1600,900)
		if glass then ui.glass=Gui.new("ScreenGui",screens);ui.glass.Name="NinjaDuelGlass" end
		local page,data,on,h,b=fight(ui,LOST)
		on(1)
		assert(page.ground.Visible and page.blur.Enabled and page.grey.Enabled and page.band:IsDescendantOf(ui.glass or page.root),"the ground is not up")
		-- (Client/UI hides the card and draws the street: this page is not called again)
		ui.result.Visible=false
		assert(not page.ground.Visible and not page.blur.Enabled and not page.grey.Enabled and not page.body and not page.shownAt,"something stays on the street")
		-- and the next card comes as the first did
		ui.result.Visible=true;data.epoch=2;page:draw(data,h,b)
		assert(page.ground.Visible and page.blur.Enabled and page.shownAt)
	end
end)
test("a defeat greys what is behind, a victory does not; both come in under a second and a half",function()
	for _,case in {WON,LOST} do
		local ui=card(1600,900)
		local page,_,on=fight(ui,case)
		on(.02);assert(page.say.TextTransparency>.9)
		on(1.5)
		assert(page.say.TextTransparency<.01 and page.items[1].word.TextTransparency<.01 and page.title.gui.Position.X.Offset==0 and page.him.Position==page.himAt)
		assert(page.grey.Enabled and (page.grey.Saturation<0)==not case.won and page.blur.Enabled)
	end
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("NinjaDuel the end of a fight (DESIGN V7): "..passed.." PASS (headless; the look is a Studio check)")
