-- (DEV 26/12, the DESIGN's V7) What a duel opens on (Client/FightPoster): made for real on stand-in screen objects
-- (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: affiche, affiche-telephone), then its rules:
-- the poster when he has been dared, the names over the film before any other duel, the rounds, BEGIN, what is said of
-- each, back and forth with the bands before it.
-- How it looks is drawn by tools/ui/dessine.py (« affiche », « entree », « manche », « begin ») and seen in Studio.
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
local frames,bar={},0
local before=env.game
local screens=Gui.new("PlayerGui")
env.workspace.CurrentCamera=Gui.new("Camera")
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end}} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return {TopbarInset=roblox.Rect.new(bar,0,1600,58),GetGuiInset=function() return roblox.Vector2.zero,roblox.Vector2.zero end} end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local UI=H.load("Client/UI")
local P=H.load("Client/FightPoster")
local Config=H.load("Shared/Config")
local Ranked=H.load("Shared/Ranked")
local U=roblox.UDim2

-- ------------------------------------------------------------------ stand-ins
local function screen(w,h,ranked)
	Gui.view={X=w,Y=h}
	local gui=Gui.new("ScreenGui",screens);gui.Name="NinjaDuelHUD"
	return setmetatable({gui=gui,kits={ranked=ranked}},{__index=UI})
end
local CHUNIN={rating=1290,rank={id="Chunin",name="CHUNIN"},run=12}
local function duel(over)
	local d={phase="Duel",epoch=1,round=1,roundsToWin=2,wins={human=0,bot=0},intro=2.6,site={place="The great bridge"},
		human={who="FORGESTUDIO",fighterId="Lion"},bot={who="THE WANDERER",whoSub="WANTS YOUR HEADBAND",fighterId="Mirage"}}
	for k,v in over or {} do d[k]=v end
	return d
end
-- Its whole opening, `seconds` in: the server's clock goes with the client's.
local function open(ui,over,seconds)
	local page=P.new(ui);page:turn(true)
	local d=duel(over)
	local total=d.intro
	local function at(s)
		clock=100+s;d.intro=math.max(0,total-s)
		page:follow(d,d.human,d.bot,1000+s)
		for _,fn in frames do fn(1/60) end
	end
	clock=100;page:follow(d,d.human,d.bot,1000)
	for s=0,seconds or 0,1/30 do at(s) end
	if seconds then at(seconds) end
	return page,d,at
end
local function dared(extra) local t={dare={kit="Mirage",who="THE WANDERER",line="Give me that.",lineFor=1.6,vsFor=1.5,at=1000},intro=1.6+1.5+.75};for k,v in extra or {} do t[k]=v end;return t end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function layers(page,name)
	local out={}
	for _,l in measures[page].calques do if l.calque==name then table.insert(out,l) end end
	assert(#out>0,page.." has no more "..name)
	return out
end
local function near(what,got,want,slack)
	for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end
end
local function at(l) return {x=l.x,y=l.y,w=l.l,h=l.h} end
local function hex(c) return "#"..string.upper(c:ToHex()) end
-- where a turned line crosses the top and the foot of the screen
local function crosses(g,h)
	local a=math.rad(g.Rotation)
	return g.Position.X.Offset+g.Position.Y.Offset*math.tan(a),g.Position.X.Offset-(h-g.Position.Y.Offset)*math.tan(a)
end
-- the ink of a name: its letters, without the line round them (each picture has a margin of .036 of a capital)
local function ink(q)
	local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
	for _,w in q.gui:GetChildren() do if w.ZIndex>q.gui.ZIndex then for _,d in w:GetDescendants() do if d:IsA("ImageLabel") then
		local b=Gui.box(d);x0,y0,x1,y1=math.min(x0,b.x),math.min(y0,b.y),math.max(x1,b.x+b.w),math.max(y1,b.y+b.h)
	end end end end
	local soft=.036*q.cap
	return {x=x0+soft,y=y0+soft,w=x1-x0-2*soft,h=y1-y0-2*soft}
end

-- ------------------------------------------------------------------ places
for _,s in {{"affiche",1600,900},{"affiche-telephone",844,390}} do
	local page,w,h=s[1],s[2],s[3]
	test("« "..page.." »: everything stands where the mock-up has it, at its size, in its colours",function()
		bar=0
		local phone=w<1000
		local ui=screen(w,h,CHUNIN)
		local p=open(ui,dared(),1.6+1.4)
		assert(p.mode=="poster" and p.root.Visible and p.ground.Visible,tostring(p.mode))
		local top,foot=crosses(p.blade,h)
		local blade=layers(page,"la lame")[1]
		local half=if phone then 3.8 else 6
		near("the blade",{top=top,foot=foot},{top=blade.x+blade.l-half,foot=blade.x+(if phone then 2.5 else half)},2)
		assert(hex(p.blade.BackgroundColor3)==blade.couleur)
		local night=layers(page,"la nuit")
		assert(hex(p.night[1].BackgroundColor3)==night[1].couleur and hex(p.night[2].BackgroundColor3)==night[2].couleur)
		-- his night ends at the blade, all along
		local a=math.rad(p.night[1].Rotation)
		local n=p.night[1]
		local edgeX,edgeY=n.Position.X.Offset+n.Size.X.Offset/2*math.cos(a),n.Position.Y.Offset+n.Size.X.Offset/2*math.sin(a)
		near("the edge of his night",{x=edgeX+(edgeY-0)*math.tan(a)},{x=top},2.5)
		local wash=layers(page,"coup de pinceau")
		local g,last=Gui.box(p.wash[1]),Gui.box(p.arms[#p.arms])
		near("his brush",{x=g.x,y=g.y,w=g.w,h=last.y+last.h-g.y},at(wash[1]),1.5)
		near("the other's brush",Gui.box(p.wash[2]),at(wash[2]))
		assert(p.wash[2].ImageRectSize.X<0 and p.wash[1].ImageRectSize.X>0,"the other's brush is not turned over")
		if not phone then local dots=layers(page,"trame");for i=1,2 do near("dots "..i,Gui.box(p.dots[i]),at(dots[i])) end end
		assert(p.dots[1].Visible==not phone)
		for i,name in {"lui","son rival"} do
			local b,l=Gui.box(p.holds[i]),layers(page,name)[1]
			-- (they lean towards each other while it lasts: a few pixels)
			near(name,{mid=b.x+b.w/2,y=b.y,h=b.h},{mid=l.x+l.l/2,y=l.y,h=l.h},if phone then 6 else 11)
		end
		for i,name in {"FORGESTUDIO","THE WANDERER"} do near(name,ink(p.names[i]),at(layers(page,"Lame "..name)[1]),if phone then 3 else 6) end
		local words=layers(page,"texte")
		for i=1,2 do
			local t,l=p.subs[i],words[i]
			local b=Gui.box(t)
			assert(t.Text==l.mots,t.Text.." / "..l.mots)
			assert(hex(t.TextColor3)==l.couleur)
			near(l.mots,{side=if i==1 then b.x else b.x+b.w,middle=b.y+b.h/2,size=t.TextSize},{side=if i==1 then l.x else l.x+l.l,middle=l.y+l.h/2,size=l.corps*1.21},if phone then 1.8 else 2)
		end
		if not phone then
			local b,l=Gui.box(p.place_),words[3]
			assert(p.place_.Text==l.mots,p.place_.Text)
			near(l.mots,{x=b.x,middle=b.y+b.h/2,size=p.place_.TextSize},{x=l.x,middle=l.y+l.h/2,size=l.corps*1.21},2)
		else assert(not p.place_.Visible) end
		local d,l=Gui.box(p.disc),layers(page,"galet")[1]
		near("the disc",{x=d.x+d.w/2,y=d.y+d.h/2,z=d.w*(math.cos(math.rad(8))+math.sin(math.rad(8)))},{x=l.x+l.l/2,y=l.y+l.h/2,z=l.l},2.5)
		local k,sign=Gui.box(p.kunai),layers(page,"icone duels")[1]
		near("the kunai",{x=k.x+k.w/2,y=k.y+k.h/2},{x=sign.x+sign.l/2,y=sign.y+sign.h/2},3.5)
		assert(hex(p.kunai.ImageColor3)==sign.couleur and p.disc.Rotation==-8)
	end)
end
test("his brush never crosses the blade, whatever the window",function()
	for _,view in {{1600,900},{1280,720},{1024,768},{2560,1080},{1366,1024},{844,390},{667,375},{932,430}} do
		local p=open(screen(view[1],view[2],CHUNIN),dared(),2.6)
		for _,arm in p.arms do
			local b=Gui.box(arm)
			local edge=P.edge(p.M,view[1],view[2],b.y+b.h/2)
			assert(b.x+b.w<=edge+2,string.format("%d px past the blade at %d",b.x+b.w-edge,view[1]))
			assert(math.abs(arm.ImageRectSize.X/420-b.w/(p.M.wash[1][3]*p.u))<.02,"the picture is squeezed instead of cut")
		end
	end
end)

-- ------------------------------------------------------------------ names
test("the longest names stay on their side of the blade, clear of Roblox's buttons, at every size",function()
	for _,view in {{1600,900,150},{1280,720,150},{1024,768,150},{2560,1080,150},{844,390,104},{667,375,104},{932,430,104}} do
		bar=view[3]
		for _,names in {{"FORGESTUDIO","THE WANDERER"},{"XX_SHADOWMASTER_2015","THE HEIR OF THE RED EYES"},{"JO","TAE"}} do
			local ui=screen(view[1],view[2],CHUNIN)
			local p=open(ui,dared({human={who=names[1],fighterId="Lion"},bot={who=names[2],whoSub="LEARNED FROM THE PERFECT BROTHER",fighterId="Mirage"}}),2.9)
			local a,b=ink(p.names[1]),ink(p.names[2])
			assert(a.y>58 or a.x>bar,names[1].." under Roblox's buttons at "..view[1])
			assert(a.x+a.w<P.edge(p.M,view[1],view[2],a.y+a.h) and a.x>=0,names[1].." crosses the blade at "..view[1])
			assert(b.x>P.edge(p.M,view[1],view[2],b.y) and b.x+b.w<=view[1],names[2].." crosses the blade at "..view[1])
			local s=Gui.box(p.subs[1]);assert(s.y>58 or s.x>bar,"what is under his name, under the buttons")
			assert(Gui.box(p.subs[2]).x>P.edge(p.M,view[1],view[2],Gui.box(p.subs[2]).y),"the other's line crosses the blade")
			for i=1,2 do local t=Gui.box(p.subs[i]);assert(t.y+t.h<=view[2] and t.x+t.w<=view[1]) end
		end
	end
	bar=0
end)
test("what is said under each name, where, and for how long",function()
	assert(P.standing(CHUNIN,"x")=="Chunin, 12 wins in a row" and P.standing({rank={name="GENIN"},run=1},"THE AVENGER")=="Genin, The Avenger",P.standing({rank={name="GENIN"},run=1},"THE AVENGER"))
	assert(P.standing(nil,"THE FATED GENIUS")=="The Fated Genius" and P.standing(nil,nil)=="")
	assert(P.other(nil,"WANTS YOUR HEADBAND")=="Wants your headband" and P.other({},"")=="Dares you" and P.other({struck=true},"LEARNED FROM X")=="Hits back" and P.other({struck="folk"},nil)=="Steps in" and P.other(nil,nil)=="")
	assert(P.where({site={place="The great bridge"},roundsToWin=2})=="The great bridge, first to two rounds" and P.where({roundsToWin=1})=="The exam hall, one round")
	assert(P.where({cup={next={roundName="SEMI-FINAL"}},roundsToWin=2,site={place="STADIUM"}})=="Prodigy tournament, semi-final, first to two rounds" and P.where({online={},roundsToWin=2})=="Online duel, first to two rounds")
	-- the streak is really in what the server sends of his record
	local r=Ranked.new();for _=1,3 do Ranked.record(r,1000,true) end
	assert(Ranked.view(r).run==3 and P.standing(Ranked.view(r),nil)~="","Ranked.view says nothing of his wins in a row: "..tostring(Ranked.view(r).run))
	Ranked.record(r,1000,false);assert(Ranked.view(r).run==0)
end)
test("a round after the first says who leads; at one each it is the last",function()
	local function s(...) local a,b=P.round(...);return a.." | "..b end
	assert(s(2,{human=1,bot=0},2,"Sumi")=="ROUND 2 | You lead, one to none")
	assert(s(2,{human=0,bot=1},2,"Sumi")=="ROUND 2 | Sumi leads, one to none",s(2,{human=0,bot=1},2,"Sumi"))
	assert(s(3,{human=1,bot=1},2)=="FINAL ROUND | One round each" and s(3,{human=1,bot=1},3)=="ROUND 3 | One round each" and s(5,{human=2,bot=2},3)=="FINAL ROUND | Level")
end)

-- (26/12, Server/LastJutsu)
test("one jutsu left: which one he keeps, and how to take another, in the words of what he plays with",function()
	local h={last={slot=2},techniques={{name="Phoenix Flower"},{name="Wind Step",card="Wind Step"},{name="Wire Trap"},{name="Great Fireball"}}}
	local function s(...) local a,b=P.last(...);return string.gsub(a," +"," ").." | "..b end
	assert(s(h)=="ONE JUTSU LEFT | You keep Wind Step. Another one: 1 to 4",s(h))
	assert(s(h,true)=="ONE JUTSU LEFT | You keep Wind Step. Another one: tap it" and string.find(s(h,false,true),"R1 and its button$"))
	-- (he knows one only: nothing to choose)
	for _,i in {1,3,4} do h.techniques[i].locked=true end
	assert(s(h)=="ONE JUTSU LEFT | You keep Wind Step",s(h))
end)

-- ------------------------------------------------------------------ when
test("dared: his line first, with nothing of ours over it; the poster; BEGIN",function()
	local ui=screen(1600,900,CHUNIN)
	local p,_,at_=open(ui,dared(),.5)
	assert(p.mode=="line" and not p.root.Visible and not p.ground.Visible)
	at_(1.62);assert(p.mode=="poster" and p.ground.Visible and p.root.Visible and not p.big.gui.Visible)
	at_(2.6);assert(p.names[1].gui.Visible and p.names[2].gui.Visible and p.subs[1].TextTransparency<.01 and p.disc.ImageTransparency<.01 and p.discScale.Scale==1)
	-- (the other's line stands over his legs: read there too)
	assert(p.halos[2].Enabled and p.halos[2].Transparency<.01 and hex(p.halos[2].Color)=="#2A1220" and not p.halos[1].Enabled,"pale words on a bare leg")
	at_(3.15);at_(3.3);assert(p.mode=="begin" and not p.ground.Visible and p.big.gui.Visible and p.big.key and string.find(p.big.key,"^BEGIN") and not p.names[1].gui.Visible and not p.disc.Visible and not p.holds[1].Visible)
	at_(3.9);assert(p.mode==nil and not p.root.Visible and not p.ground.Visible,"it stays over the fight")
end)
test("any other duel: the film stays whole, his name while he is on it, then the other's",function()
	local ui=screen(1600,900,CHUNIN)
	local p,_,at_=open(ui,{},.7)
	assert(p.mode=="names" and not p.ground.Visible and not p.disc.Visible,"the street is hidden")
	assert(p.names[1].gui.Visible and not p.names[2].gui.Visible and p.subs[1].Visible and not p.subs[2].Visible and p.halos[1].Enabled)
	at_(1.6);assert(not p.names[1].gui.Visible and p.names[2].gui.Visible and p.subs[2].Visible)
	-- (Client/Camera cuts from one to the other at half of it, and to the duel's frame at BEGIN)
	at_(1.9);assert(p.mode=="begin" and math.abs(2.6-1.9-.7)<.01 and (Config.IntroBegin or .75)==.75)
end)
test("the second round: its word, who leads, then BEGIN; the next duel starts from nothing",function()
	local ui=screen(1600,900,CHUNIN)
	local p,d,at_=open(ui,{round=2,intro=1.8,wins={human=0,bot=1}},.6)
	assert(p.mode=="round" and string.find(p.big.key,"^ROUND 2") and p.note.Text=="The Wanderer leads, one to none" and p.note.Visible,p.note.Text)
	at_(1.2);assert(p.mode=="begin" and string.find(p.big.key,"^BEGIN") and not p.note.Visible)
	d.phase="Result";p:follow(d,d.human,d.bot,1010);assert(p.mode==nil and not p.root.Visible)
	d.phase="Duel";d.epoch=2;d.round=1;d.intro=2.6;d.bot={who="SUMI",fighterId="Leaf"};clock=300;p:follow(d,d.human,d.bot,1200)
	assert(p.mode=="names" and p.names[2].key and string.find(p.names[2].key,"^SUMI") and p.total==2.6)
end)
test("K.O.: in the same hand, struck once, under the two bodies; gone with the round, and with the old one",function()
	for _,size in {{1600,900},{844,390},{1024,768}} do
		local ui=screen(size[1],size[2],CHUNIN)
		local p,d,at_=open(ui,{},.5)
		at_(2.7);assert(p.mode==nil and not p.root.Visible,"something is left over the fight")
		d.ko=true;clock=120;p:follow(d,d.human,d.bot,1020);local first=p.t0
		assert(p.mode=="ko" and p.root.Visible and not p.ground.Visible and string.find(p.big.key,"^K%.O%."),"no K.O.")
		clock=120.6;p:follow(d,d.human,d.bot,1020.6);assert(p.t0==first,"struck again")
		assert(p.big.gui.Visible and p.bigLine.ImageTransparency<.01 and not p.note.Visible and not p.names[1].gui.Visible and not p.names[2].gui.Visible and not p.subs[1].Visible and not p.place_.Visible and not p.disc.Visible)
		-- under the bodies (they stand in the middle), whole on the screen
		local top,foot=p.big.gui.Position.Y.Offset,p.bigLine.Position.Y.Offset+p.bigLine.Size.Y.Offset
		assert(top>size[2]*.68 and foot<size[2]*.97,string.format("%d x %d: from %.0f to %.0f",size[1],size[2],top,foot))
		assert(math.abs(p.big.gui.Position.X.Offset+p.big.width/2-size[1]/2)<2,"not in the middle")
		d.ko=false;d.round=2;d.epoch=2;d.intro=1.8;clock=130;p:follow(d,d.human,d.bot,1030)
		assert(p.mode=="round" and string.find(p.big.key,"^ROUND 2"),"the next round")
		assert(math.abs(p.big.gui.Position.Y.Offset/size[2]-(p.M.big[1]))<.2,"the round is written where K.O. was")
		d.ko=true;d.intro=0;p:follow(d,d.human,d.bot,1031);assert(p.mode=="ko");d.phase="Result";p:follow(d,d.human,d.bot,1032);assert(p.mode==nil and not p.root.Visible)
	end
	-- opened in the middle of a fight (F3): it knows where to write
	local ui=screen(1600,900,CHUNIN);local p=P.new(ui);p:turn(true)
	local d=duel({ko=true,intro=0});clock=200;p:follow(d,d.human,d.bot,1100);assert(p.mode=="ko" and p.big.gui)
	-- the old one is not under it, and the white of the screen comes once
	local src=fs.readFile("src/Client/UI.luau")
	assert(string.find(src,"self.ko.Visible=data.ko==true and not (self.poster and self.poster.on)",1,true) and string.find(src,"if not data.ko then self.koSaid=nil elseif not self.koSaid then",1,true))
end)
test("a name that comes after the first picture is written again; the same one is not",function()
	local ui=screen(1600,900,CHUNIN)
	local p,d=open(ui,dared({bot={fighterId="Lion"}}),.4)
	assert(string.find(p.names[2].key,"^THE AVENGER"),"a prodigy's own: "..tostring(p.names[2].key))
	d.bot={who="ONIGIRI KEN",whoSub="LEARNED FROM THE LOUDMOUTH",fighterId="Lion"}
	p:follow(d,d.human,d.bot,1000.5)
	assert(string.find(p.names[2].key,"^ONIGIRI KEN") and p.subs[2].Text=="Learned from the Loudmouth",p.names[2].key.." / "..p.subs[2].Text)
	-- (each frame gives it again: written once)
	local n,real=0,p.say
	p.say=function(...) n+=1;return real(...) end
	for i=1,20 do p:follow(d,d.human,d.bot,1000.5+i/60) end
	assert(n==0,"written "..n.." times for nothing")
	-- and no round is announced for the master (Client/UI and the poster read the same name)
	d.dare=nil;p:follow(d,d.human,d.bot,1001);assert(n==1,"a dare that ends: "..n)
end)
-- (27/12, the DESIGN's run: « bulles des rivaux », a leftover of before)
test("what someone says before a duel: on the linen, his name on the ink, whole on the screen whoever speaks, wherever he stands",function()
	local Rivals,Banter,Forest=H.load("Shared/Rivals"),H.load("Shared/Banter"),nil
	local Spoken=H.load("Client/SpokenInk")
	local K=H.load("Client/PageKit")
	local F=H.load("Client/FightHud")
	local lines={{"FOREST BANDIT",Banter.Bandit.beforeFight}}
	for _,r in Rivals.LIST do for turn=0,2 do table.insert(lines,{r.name,Rivals.line(r.id,"dare",turn,Banter)}) end end
	assert(#lines>90)
	local camera=env.workspace.CurrentCamera
	local at=roblox.Vector2.zero
	camera.WorldToViewportPoint=function() return roblox.Vector3.new(at.X,at.Y,20),true end
	local head=Gui.new("Part");head.Name="Head";local him=Gui.new("Model");head.Parent=him
	for _,s in {{1600,900},{1280,720},{844,390},{1024,768}} do
		local ui=screen(s[1],s[2],CHUNIN);camera.ViewportSize=roblox.Vector2.new(s[1],s[2])
		ui.poster={on=true}
		local f=UI.hudFit(camera.ViewportSize)
		for i,q in lines do
			at=roblox.Vector2.new(s[1]*({.5,.1,.95})[i%3+1],s[2]*({.45,.2,.6})[i//3%3+1])
			ui:dare({phase="Duel",dare={kit="Legion",who=q[1],line=q[2],lineFor=1.6,vsFor=1.5,at=UI.serverNow()}},nil,him,nil,0)
			local b=ui.dareBubble
			local p=ui.spoken
			assert(b.Visible and p.page.Visible and p.line.Text==q[2] and p.who.Text==F.named(q[1]),q[1])
			for _,g in b:GetChildren() do if g:IsA("GuiObject") and g~=p.page then assert(not g.Visible,"the old bubble is under it") end end
			local w,h=b.Size.X.Offset*f,b.Size.Y.Offset*f
			local x,y=b.Position.X.Offset-w/2,b.Position.Y.Offset-h
			assert(x>=0 and x+w<=s[1] and y>=s[2]*.1 and y+h<=s[2],string.format("%s at %dx%d: %.0f %.0f, %.0f x %.0f",q[1],s[1],s[2],x,y,w,h))
			assert(p.who.TextSize*f>=K.LEAST.read-.01 and p.line.TextSize*f>=K.LEAST.read,"too small to read: "..p.who.TextSize*f)
			assert(p.line.TextBounds.Y<=p.line.Size.Y.Offset+1 and p.line.TextBounds.X<=p.line.Size.X.Offset+1,q[1].." leaves his linen")
			assert(p.stroke.Size.X.Offset*.72>=p.who.TextBounds.X+20,"his name leaves its ink")
			-- its corner goes down to him, or to his side
			local over=p.tail.Position.Y.Offset>b.Size.Y.Offset*.6
			if over then assert(math.abs(x+p.tail.Position.X.Offset*f-at.X)<=60*f+70,"its corner points beside him: "..x+p.tail.Position.X.Offset*f.." for "..at.X) end
		end
		-- off (F3): the bubble he had
		ui.poster.on=false
		ui:dare({phase="Duel",dare={kit="Legion",who="ONIGIRI KEN",line="Again?",lineFor=1.6,vsFor=1.5,at=UI.serverNow()}},nil,him,nil,0)
		assert(not ui.spoken.page.Visible and ui.dareLine.Text=="Again?" and ui.dareBubble.Size==U.fromOffset(560,150) and ui.dareBubble:FindFirstChild("Page").Visible)
	end
	-- one row, two rows cut even; a short word keeps a linen of its own
	local w,h,rows=Spoken.size(90,38,0);assert(w==Spoken.LEAST and rows==1)
	local w2,h2,r2=Spoken.size(520,38,80);assert(r2==2 and w2<Spoken.ROOM+80 and h2>h+30)
end)
test("the bodies: one a frame while the other speaks, none for a duel that needs none, gone with it",function()
	local made={}
	local Body=H.load("Client/FightBody")
	local real=Body.new
	Body.new=function(hold,_,o) local b={gone=function(self) self.left=true end,show=function(self,v) self.v=v end,pose=function(self,t) self.t=t end,o=o,hold=hold};table.insert(made,b);return b end
	local ok,err=pcall(function()
		local function man() local m=Gui.new("Model");for _,n in {"HumanoidRootPart","Head"} do Gui.new("Part",m).Name=n end;return m end
		local mine,theirs=man(),man()
		local p,d,at_=open(screen(1600,900,CHUNIN),dared(),.2)
		p:see(d,mine,theirs);assert(#made==1,"both in one frame")
		p:see(d,mine,theirs);p:see(d,mine,theirs);assert(#made==2 and made[1].o.face=="focus" and made[2].o.face=="smug" and made[1].hold==p.holds[1])
		at_(2.6);assert(made[1].v==1 and made[1].t==99)
		at_(3.9);assert(made[1].left and made[2].left and not p.bodies[1])
		-- one still being made waits; a duel nobody dared him to makes none
		local q,e=open(screen(1600,900,CHUNIN),dared(),.2)
		q:see(e,Gui.new("Model"),theirs);assert(#made==3 and made[3].hold==q.holds[2])
		local r,f=open(screen(1600,900,CHUNIN),{},.2)
		r:see(f,mine,theirs);assert(#made==3)
	end)
	Body.new=real
	assert(ok,err)
end)
test("F3: off, nothing of it is left, and it does not come back by itself",function()
	local ui=screen(1600,900,CHUNIN)
	local p,d=open(ui,dared(),2.4)
	assert(p.ground.Visible)
	p:turn(false);assert(not p.ground.Visible and not p.root.Visible and p.mode==nil)
	p:follow(d,d.human,d.bot,1002.5);assert(p.mode==nil and not p.root.Visible)
	p:turn(true);p:follow(d,d.human,d.bot,1002.5);assert(p.mode=="poster" and p.ground.Visible)
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("NinjaDuel what a duel opens on (DESIGN V7): "..passed.." PASS (headless; the look is a Studio check)")
