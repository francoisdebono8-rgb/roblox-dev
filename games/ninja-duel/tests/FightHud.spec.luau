-- (DEV 26/12, the DESIGN's V7) The fight's screen (Client/FightHud): made for real on stand-in screen objects
-- (tools/ui/gui) and laid beside the mock-up's own measures (docs/design/systeme/maquettes/a-integrer/mesures.json),
-- then its rules: what a seal shows, which face, which words, back and forth with the screen before it.
-- How it looks is drawn by tools/ui/dessine.py (« combat », « impact ») and seen in Studio.
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
local E=roblox.Enum
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local env=H.envBase
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
env.warn=function() end
local frames={}
local bar=0
local before=env.game
local screens=Gui.new("PlayerGui")
local me={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end}
local touches={TouchEnabled=true,KeyboardEnabled=false,GetLastInputType=function() return E.UserInputType.Touch end}
for _,k in {"TouchStarted","TouchMoved","TouchEnded","LastInputTypeChanged","InputBegan"} do touches[k]=Gui.signal() end
local lens=Gui.new("Camera");env.workspace.CurrentCamera=lens
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=me} end
	if name=="UserInputService" then return touches end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return {TopbarInset=roblox.Rect.new(bar,0,1600,58),GetGuiInset=function() return roblox.Vector2.zero,roblox.Vector2.zero end} end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local F=H.load("Client/FightHud")
local Fighters=H.load("Shared/Fighters")
local Art=H.load("Client/InkArt")

-- ------------------------------------------------------------------ stand-ins
local function box(parent,name) local g=Gui.new("Frame",parent);g.Name=name;return g end
-- The screen before it, reduced to what the new one reads: which card shows, its key, its words.
local function screen(w,h)
	Gui.view={X=w,Y=h}
	local gui=Gui.new("ScreenGui")
	local hud=box(gui,"HUD");hud.Size=roblox.UDim2.fromScale(1,1);hud.BackgroundTransparency=1
	local ui={gui=gui,hud=hud,hudK=1,techniqueButtons={},sealTurned=true}
	for _,k in {"hp","enemy","comboMine","comboTheirs","ultimateScroll"} do ui[k]={box=box(hud,k)} end
	for _,k in {"round","roundSub","jutsuRope","jutsuCaption","cue","hint","channel"} do ui[k]=Gui.new("TextLabel",hud);ui[k].Name=k end
	ui.jutsuCaption.Visible=false
	ui.controlsChip=Gui.new("TextLabel",hud);ui.controlsChip.Name="Chip";ui.controlsChip.Text="TAB   CONTROLS";ui.controlsChip.Visible=false
	for i=1,5 do
		local b=box(hud,"Card"..i);b.Visible=i<=4
		ui.techniqueButtons[i]={box=b,key=Gui.new("TextLabel",b),status=Gui.new("TextLabel",b),icon=Gui.new("ImageLabel",b)}
		ui.techniqueButtons[i].key.Text=tostring(i)
	end
	ui.awakening=function(a) return a.says end
	ui.fullName=function(a) return a.who end
	return ui
end
local function fighter(kit,extra)
	local def=Fighters[kit]
	local t={}
	for _,s in def.Techniques do table.insert(t,{id=s.Id,name=s.Name,card=s.CardName,cost=s.Cost,remaining=0,condition=true}) end
	local a={id=kit=="Lion" and "PlayerFighter" or "AIFighter",fighterId=kit,health=100,maxHealth=100,chakra=100,maxChakra=100,subCharges=2,techniques=t,ultimate=0,awaken=0,sealed=0,state="Neutral",who=string.upper(kit)}
	for k,v in extra or {} do a[k]=v end
	return a
end
local function duel(h,b,extra)
	local d={phase="Duel",epoch=1,round=1,roundsToWin=2,wins={human=0,bot=0},human=h,bot=b,bodies={}}
	for k,v in extra or {} do d[k]=v end
	return d
end
local function run(_,seconds) for _=1,math.ceil(seconds*60) do for _,fn in frames do fn(1/60) end end end
-- the mock-up's two moments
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
local function name(root,n,k)
	local list={}
	for _,d in root:GetDescendants() do if d.Name==n then table.insert(list,d) end end
	return assert(list[k or 1],"no "..n)
end

test("where the keys are told: its key and one word, only while the screen before it would say so",function()
	local ui=screen(1600,900)
	local h,b=fighter("Lion"),fighter("Mirage")
	local fight=F.new(ui);fight:turn(true);fight:draw(duel(h,b),h,b,false)
	assert(not fight.help.key.cap.Visible and not fight.help.word.Visible)
	ui.controlsChip.Visible=true;fight:draw(duel(h,b),h,b,false)
	local k,w=Gui.box(fight.help.key.cap),Gui.box(fight.help.word)
	assert(fight.help.key.text.Text=="TAB" and fight.help.word.Text=="Controls" and fight.help.word.Visible)
	assert(k.x>=30 and k.y+k.h<=900-30 and w.x>k.x+k.w and math.abs(w.y+w.h/2-k.y-k.h/2)<=1.5,"the word is not beside its key")
	assert(ui.controlsChip.Parent==fight.attic,"the old one is still on the screen")
	ui.controlsChip.Text="OPTIONS   CONTROLS";fight:draw(duel(h,b),h,b,true);assert(fight.help.key.text.Text=="OPTIONS")
	fight:turn(false);assert(ui.controlsChip.Parent==ui.hud)
end)

-- ------------------------------------------------------------------ places
test("on the mock-up's window, everything stands where the mock-up has it, at its size, in its colours",function()
	bar=0
	local ui=screen(1600,900)
	local h,b=fighter("Lion",{health=82,chakra=62,ultimate=100,ultimateReady=true,who="FORGESTUDIO"}),fighter("Mirage",{health=55,chakra=80,subCharges=1,who="THE WANDERER"})
	h.techniques[2].remaining=6
	local fight=F.new(ui);fight:turn(true);fight:draw(duel(h,b),h,b,false)
	local inks,discs=layers("combat","trait d'encre"),layers("combat","galet d'encre")
	for i,side in {fight.mine,fight.his} do
		near("wash "..i,Gui.box(side.wash),at(inks[i]))
		near("disc "..i,Gui.box(side.disc),at(discs[i]))
		local face=layers("combat",if i==1 then "portrait, focus" else "portrait, smug")[1]
		near("face "..i,Gui.box(side.face),{y=face.y,h=face.h})
		-- (a word: its line, the baseline with it)
		local words=nil;for _,l in layers("combat","texte") do if l.mots==(if i==1 then "ForgeStudio" else "The Wanderer") then words=l end end
		local n=Gui.box(side.name)
		near("name "..i,{y=n.y,h=n.h,x=if i==1 then n.x else n.x+n.w},{y=words.y,h=words.h,x=if i==1 then words.x else words.x+words.l})
		assert(side.name.Text==words.mots,side.name.Text)
		near("life "..i,Gui.box(side.back),at(layers("combat","fond")[i*2-1]),2.6)
		near("chakra "..i,Gui.box(side.chakraBack),at(layers("combat","fond")[i*2]),2.6)
		local subs=layers("combat","icone sub")
		for k=1,2 do
			local s,l=Gui.box(side.subs[k]),subs[(i-1)*2+k]
			assert(s.x<=l.x and s.y<=l.y and s.x+s.w>=l.x+l.l and s.y+s.h>=l.y+l.h-.5,"substitution "..k.." of side "..i)
		end
	end
	assert(fight.his.subs[1].ImageTransparency==0 and fight.his.subs[2].ImageTransparency==.7,"the one he spent")
	local round=layers("combat","galet d'encre","le round")[1]
	near("the middle disc",Gui.box(fight.mid),at(round))
	local r=Gui.box(fight.round);near("the round's words",{y=r.y,h=r.h,mid=r.x+r.w/2},{y=112,h=20,mid=800})
	for i,tech in {"Phoenix Flower","Great Fireball","Wire Trap","Chidori"} do
		local seal,inside=fight.seals[i],"technique "..tech
		near(tech,Gui.box(seal.box),at(layers("combat","galet d'encre",inside)[1]))
		near(tech.."'s key",Gui.box(seal.key.cap),at(layers("combat","touche",inside)[1]))
		local texts=layers("combat","texte",inside)
		local price,title=texts[#texts-1],texts[#texts]
		local p=Gui.box(seal.price);near(tech.."'s price",{x=p.x,mid=p.y+p.h/2,size=seal.price.TextSize},{x=price.x,mid=price.y+price.h/2,size=price.h})
		local t=Gui.box(seal.name);near(tech.."'s name",{y=t.y,mid=t.x+t.w/2,size=seal.name.TextSize},{y=title.y,mid=title.x+title.l/2,size=title.h})
	end
	near("ready",Gui.box(fight.seals[1].full),at(layers("combat","prete","technique Phoenix Flower")[1]))
	local six=Gui.box(fight.seals[2].left);local said=layers("combat","texte","technique Great Fireball")[1]
	assert(said.mots=="6" and fight.seals[2].left.Text=="6");near("the seconds",{mid=six.y+six.h/2,x=six.x+six.w/2},{mid=said.y+said.h/2,x=said.x+said.l/2},2)
	near("the ultimate",Gui.box(fight.ult.box),at(layers("combat","galet","l'ultime")[1]))
	near("its ink",Gui.box(fight.ult.ink),at(layers("combat","l'encre tourne","l'ultime")[1]))
	near("its key",Gui.box(fight.ult.key.cap),at(layers("combat","touche","l'ultime")[1]))
	near("its band",Gui.box(fight.ult.band),at(layers("combat","trait","l'ultime")[1]))
	local word=layers("combat","texte","l'ultime")[2]
	local w=Gui.box(fight.ult.word);near("its word",{mid=w.x+w.w/2,y=w.y+w.h/2,size=fight.ult.word.TextSize},{mid=word.x+word.l/2,y=word.y+word.h/2,size=word.h})
	-- the colours
	local function hex(c) return "#"..string.upper(c:ToHex()) end
	assert(hex(fight.mine.fill.ImageColor3)==layers("combat","vie")[1].couleur,"life")
	assert(hex(fight.mine.chakra.ImageColor3)==layers("combat","vie")[2].couleur,"chakra")
	assert(hex(fight.mine.back.ImageColor3)==layers("combat","fond")[1].couleur,"the well")
	assert(hex(fight.seals[1].price.TextColor3)=="#BFDCFB" and hex(fight.seals[1].drop.ImageColor3)==layers("combat","icone chakra","technique Phoenix Flower")[1].couleur,"the price")
	assert(hex(fight.seals[2].name.TextColor3)==layers("combat","texte","technique Great Fireball")[4].couleur,"a name that cannot go")
end)
test("the blow's moment: what it took stays in ivory, then drains; the combo at its place; the price he cannot pay goes out",function()
	bar=0
	local ui=screen(1600,900)
	local h,b=fighter("Lion",{health=82,chakra=20,ultimate=100,ultimateReady=true,ultimateSay="TOO FAR"}),fighter("Mirage",{health=55,comboHits=6})
	local fight=F.new(ui);fight:turn(true)
	fight:draw(duel(h,b),h,b,false);run(fight,.2)
	assert(not fight.his.trail.Visible,"a fighter seen for the first time already bleeds")
	b.health=31;b.comboHits=7
	fight:draw(duel(h,b),h,b,false);run(fight,.1)
	assert(fight.his.trail.Visible and math.abs(fight.his.lag.x-.55)<.01,"what the blow took is not told")
	local lost,life=layers("combat-impact","vie")[3],layers("combat-impact","vie")[4]
	local function hex(c) return "#"..string.upper(c:ToHex()) end
	assert(hex(fight.his.trail.ImageColor3)==lost.couleur and hex(fight.his.fill.ImageColor3)==life.couleur,"its two inks")
	-- (os.clock is the real one: the wait is not run here)
	fight.his.waitAt=os.clock()-1;run(fight,2)
	assert(not fight.his.trail.Visible,"it never drains")
	-- his combo, turned round its corner at 72 %, 30 % of the screen
	local box,turn=Gui.box(fight.hits.box),math.rad(F.HITS.turn)
	local cx,cy=box.x+box.w/2,box.y+box.h/2
	near("the combo's corner",{x=cx-math.cos(turn)*box.w/2+math.sin(turn)*box.h/2,y=cy-math.sin(turn)*box.w/2-math.cos(turn)*box.h/2},{x=1600*.72,y=900*.30})
	assert(fight.hits.box.Visible and fight.hits.number.text=="7" and fight.hits.word.Text=="hits")
	-- what he cannot pay
	assert(fight.seals[1].sign.ImageTransparency==0,"twenty of chakra pay twenty")
	assert(fight.seals[4].sign.ImageTransparency>.4 and hex(fight.seals[4].price.TextColor3)=="#8C99C8")
	-- the ultimate says why, on night ink
	assert(fight.ult.word.Text=="Too far" and hex(fight.ult.band.ImageColor3)=="#141A30" and hex(fight.ult.key.cap.BackgroundColor3)=="#F3EAD8")
	b.comboHits=0;fight.hits.last=os.clock()-1;fight:draw(duel(h,b),h,b,false)
	assert(not fight.hits.box.Visible,"a combo that is over stays")
end)
test("Roblox's own buttons: nothing under them, both sides as long, the score stays in the middle",function()
	for _,v in {{1600,900,162},{1280,720,162},{1292,860,162},{1920,1080,162},{844,390,104},{749,388,104},{2560,1080,162},{1024,768,162}} do
		bar=v[3]
		local ui=screen(v[1],v[2])
		local h,b=fighter("Lion",{health=100}),fighter("Mirage")
		local fight=F.new(ui);fight:turn(true);fight:draw(duel(h,b),h,b,false)
		local where=v[1].."x"..v[2]
		local face,mine,his,mid=Gui.box(fight.mine.face),Gui.box(fight.mine.back),Gui.box(fight.his.back),Gui.box(fight.mid)
		assert(face.x>=v[3],where..": his face under them, at "..face.x)
		assert(math.abs(mine.w-his.w)<.6,where..": one life is longer than the other")
		assert(math.abs(mid.x+mid.w/2-v[1]/2)<1,where..": the score is not in the middle")
		assert(mine.x+mine.w<=mid.x and his.x>=mid.x+mid.w,where..": a life goes under the score")
		assert(Gui.box(fight.his.face).x+Gui.box(fight.his.face).w<=v[1]+1,where..": out of the window")
		assert(mine.w>v[1]*.13,where..": "..math.floor(mine.w).." px of life")
		bar=0
	end
end)

-- ------------------------------------------------------------------ what it says
test("each technique of the eight, and each ultimate, has a sign that is drawn",function()
	local n=0
	for _,id in H.load("Shared/BetaRoster") do
		local def=Fighters[id]
		for _,list in {def.Techniques,def.SealJutsu or {}} do
			for _,t in list do n+=1;local s=F.sign(t.Id);assert(s~="techniques",t.Id.." has no sign");assert(Art.signs[s],t.Id..": « "..s.." » is not drawn") end
		end
		assert(Art.signs[assert(F.ULTIMATE[id],id.." has no sign for its ultimate")])
	end
	assert(n>=60,n.." techniques only")
	for _,s in F.CHAKRA_SIGNS do assert(Art.signs[s],s) end
	assert(Art.signs.sub and Art.signs.padlock)
end)
test("the face of the moment, the DESIGN's list: the blow for a third of a second, then what he is in",function()
	local function m(a,o,s) local p={health=100,maxHealth=100,state="Neutral"};for k,v in a do p[k]=v end;return F.mood(p,o,s) end
	assert(m({})=="calm" and m({state="Guarding"})=="focus" and m({},nil,true)=="hurt" and F.STRUCK==.35)
	assert(m({health=24})=="tired" and m({health=26})=="calm" and m({ultimateReady=true})=="smug")
	assert(m({ultClip="x",state="Attacking"})=="rage","the ultimate that goes")
	assert(m({health=20,ultimateReady=true})=="tired","he has the ultimate and nothing left")
	assert(m({health=0})=="shut" and m({},"won")=="joy" and m({},"lost")=="shut" and F.mood(nil)=="calm")
	for _,mood in F.FACES do assert(H.load("Client/InkPictures")["face_"..mood],mood.." is not drawn") end
end)
test("the frame he bought for his face is round it: a ring of its colour, nothing for the plain ink",function()
	local Style,Shop=H.load("Shared/CatalogStyle"),H.load("Shared/Shop")
	-- (every frame that is sold or earned has its colour, and a colour of its own)
	local seen={}
	for _,item in Shop.Items do if item.slot=="frame" then
		local c=Style.frame({frame=item.id})
		if item.base then assert(c==nil,"the plain ink is a frame") else assert(c and not seen[c:ToHex()],item.id);seen[c:ToHex()]=true end
	end end
	assert(Style.frame(nil)==nil and Style.frame({})==nil and Style.frame({frame="Nothing"})==nil)
	table.clear(frames)
	local ui=screen(1600,900)
	local fight=F.new(ui);fight.on=true
	local h,b=fighter("Lion",{looks={frame="FrameLeaf"}}),fighter("Leaf",{looks={frame="FramePlain"}})
	fight:draw(duel(h,b),h,b)
	local q=fight.mine
	assert(q.frame.Visible and q.frame.ImageColor3==Style.frame(h.looks) and not fight.his.frame.Visible)
	-- (it stands out of the disc on every side, and stays under it)
	local d,f=q.disc,q.frame
	assert(f.AbsolutePosition.X<d.AbsolutePosition.X-3 and f.AbsolutePosition.Y<d.AbsolutePosition.Y-3 and f.AbsoluteSize.X>d.AbsoluteSize.X+6 and f.ZIndex<d.ZIndex)
	-- another fighter, another frame; none
	h.looks={frame="FrameStorm"};b.looks={frame="FrameVermilion"};fight:draw(duel(h,b),h,b);assert(q.frame.ImageColor3==Style.frame(h.looks) and fight.his.frame.Visible and fight.his.frame.ImageColor3==Style.frame(b.looks))
	h.looks=nil;fight:draw(duel(h,b),h,b);assert(not q.frame.Visible)
end)
test("a line of the fight in small letters, the keys as they are on the keyboard",function()
	assert(F.line("KNOCK AWAY • E TO CHASE")=="Knock away • E to chase",F.line("KNOCK AWAY • E TO CHASE"))
	assert(F.line("HIT = Q TO ESCAPE")=="Hit = Q to escape")
	assert(F.line("SHIFT — LOCK ON HIM")=="SHIFT — Lock on him")
	assert(F.line("SŌSHŪHA")=="Sōshūha" and F.line("A CLEAN HIT")=="A clean hit",F.line("A CLEAN HIT"))
	assert(F.line("R1 + □")=="R1 + □" and F.line("STRIKE X3")=="Strike x3" and F.line(nil)=="" and F.line("")=="")
	assert(F.line("Already small, left alone")=="Already small, left alone")
	-- (27/12, the DESIGN's run: « “again! Right now! », « Naruto uzumaki rendan »)
	assert(F.line("“AGAIN! Right now!”")=="“Again! Right now!”" and F.line("(WAIT)")=="(Wait)" and F.line("“")=="“",F.line("“AGAIN! Right now!”"))
	for _,q in {{"NARUTO UZUMAKI RENDAN","Naruto Uzumaki Rendan"},{"E, THEN HEAVY: NARUTO RENDAN","E, then heavy: Naruto Rendan"},{"LEARN THE PRIMARY LOTUS FIRST","Learn the Primary Lotus first"},{"CLOSED BY FLYING THUNDER GOD","Closed by Flying Thunder God"}} do
		assert(F.plain(q[1])==q[2] and F.plain(q[2])==q[2],q[1]..": "..F.plain(q[1]).." / "..F.plain(q[2]))
	end
	for i=1,900 do F.plain("LEFT "..i.." S") end
	assert(F.plain("PARRY! • HIT BACK")=="Parry! • Hit back")
end)
test("what is written under his chakra: only what changes the fight, the seconds apart from their number",function()
	local words,own=F.under({says=1},"BYAKUGAN FULL FIELD  7.2s",2)
	assert(words=="Byakugan full field 7.2 s, 2 clones" and own,words)
	assert(F.under({},nil,0)=="" and F.under({chakraRegen=.6},nil,0)=="Chakra slowed" and F.under({chakraRegen=0,tenketsuSevere=true},nil,0)=="Chakra almost sealed")
	assert(F.under({sealed=1.25,chakraRegen=.5},nil,1)=="Jutsu sealed 1.2 s, 1 clone" or F.under({sealed=1.25,chakraRegen=.5},nil,1)=="Jutsu sealed 1.3 s, 1 clone",F.under({sealed=1.25,chakraRegen=.5},nil,1))
end)
test("a seal: full when it goes, it fills from the foot over the longest wait seen, closed it has a padlock",function()
	local h={chakra=50}
	local t=F.tech({cost=20,remaining=0,condition=true},h);assert(t.ready and t.part==1 and t.why==nil)
	t=F.tech({cost=20,remaining=3,condition=true},h,12);assert(not t.ready and math.abs(t.part-.75)<1e-6)
	t=F.tech({cost=20,remaining=3,condition=true},h);assert(t.part==0,"seen for the first time, it starts empty")
	assert(F.tech({cost=60,remaining=0,condition=true},h).poor and not F.tech({cost=60,remaining=0,condition=true},h).ready)
	assert(F.tech({cost=0,remaining=0,condition=false,requires="Target"},h).why=="Out of range")
	assert(F.tech({cost=0,remaining=0,condition=false,requires="Anchor"},h).why=="Needs a seal")
	t=F.tech({cost=0,remaining=0,condition=true,locked=true},h);assert(t.shut and not t.ready)
	t=F.tech({cost=0,remaining=0,condition=true},{chakra=50,sealed=2});assert(t.left==2 and not t.ready,"his chakra is sealed, it says ready")
	assert(F.ready(57,false)=="57%" and F.ready(100,true)=="Ready" and select(2,F.ready(100,true)) and F.ready(100,true,"NEEDS A CLONE")=="Needs a clone" and not select(2,F.ready(100,true,"NEEDS A CLONE")))
	assert(F.score({human=1,bot=0},2)=="1–0" and F.score({human=0,bot=0},1)==nil)
end)
-- (26/12, Server/LastJutsu)
test("one jutsu left: his own stands out, the others are closed without a padlock or a price, then his is spent",function()
	local own=F.tech({remaining=0,cost=20,condition=true},{chakra=80})
	local other=F.tech({remaining=0,cost=20,condition=true,closed=true},{chakra=80})
	assert(own.ready and not own.closed and other.closed and not other.ready and not other.shut and other.why==nil)
	local q=F.seal(box(screen(1600,900).gui,"Row"),1)
	F.fill(q,"a",own,"fire",20);assert(q.full.Visible and q.price.Visible and q.sign.ImageTransparency==0)
	F.fill(q,"a",other,"fire",20);assert(not q.full.Visible and not q.price.Visible and not q.lock.Visible and not q.part.Visible and q.left.Text=="" and q.sign.ImageTransparency>.8,"a closed one looks open")
end)
test("the row follows what the screen before it decided: the cards that show, their keys, the page held",function()
	bar=0
	local ui=screen(1600,900)
	local h,b=fighter("Lion"),fighter("Mirage")
	local fight=F.new(ui);fight:turn(true)
	ui.techniqueButtons[3].box.Visible=false;ui.techniqueButtons[4].box.Visible=false;ui.techniqueButtons[1].key.Text="□"
	ui.ultimateScroll.box.Visible=false
	fight:draw(duel(h,b),h,b,true)
	assert(fight.seals[2].box.Visible and not fight.seals[3].box.Visible and not fight.ult.box.Visible,"a card it hid is shown")
	assert(fight.seals[1].key.text.Text=="□")
	-- two cards: they stand at the right end
	local right=Gui.box(fight.seals[2].box);assert(math.abs(right.x+right.w-(1600-F.SEAL.edge))<1,"the row does not end at its edge")
	-- the seals' page
	for i=1,4 do ui.techniqueButtons[i].box.Visible=true end
	ui.jutsuCaption.Visible=true;ui.jutsuCaption.Text="C +"
	h.sealReady={[2]={remaining=3.2}}
	fight:draw(duel(h,b,{sealPage=true}),h,b,false)
	-- (27/12) the round over, nothing to press: the foot of the screen is K.O.'s; the next round it is all back
	ui.controlsChip.Visible=true
	fight:draw(duel(h,b,{ko=true}),h,b,false)
	for i=1,4 do assert(not fight.seals[i].box.Visible,"seal "..i.." under K.O.") end
	assert(not fight.ult.box.Visible and not fight.chord.Visible and not fight.help.word.Visible and not fight.help.key.cap.Visible,"something to press under K.O.")
	fight:draw(duel(h,b,{sealPage=true}),h,b,false)
	assert(fight.seals[2].box.Visible and fight.help.word.Visible,"it does not come back");ui.controlsChip.Visible=false
	assert(fight.seals[2].name.Text==Fighters.Lion.SealJutsu[2].Name and fight.seals[2].left.Text=="4" and fight.chord.Visible and fight.chord.Text=="C +")
	-- a technique closed by the tree: what opens it, no price, no seconds
	h.techniques[1].locked=true;ui.techniqueButtons[1].status.Text="ON YOUR TREE"
	ui.jutsuCaption.Visible=false
	fight:draw(duel(h,b),h,b,false)
	local s=fight.seals[1]
	assert(s.lock.Visible and s.name.Text=="On your tree" and not s.price.Visible and s.left.Text=="" and not s.full.Visible)
end)
test("it goes back to the screen before it, whole, and comes again",function()
	bar=0
	local ui=screen(1600,900)
	ui.cue.FontFace=roblox.Font.new("rbxasset://fonts/families/Oswald.json")
	local gold=roblox.Color3.fromRGB(200,160,60);ui.cue.TextColor3=gold
	local h,b=fighter("Lion"),fighter("Mirage")
	local fight=F.new(ui)
	local function where() local out={};for _,g in fight:before() do table.insert(out,g.Parent.Name) end return out end
	fight:turn(true);fight:draw(duel(h,b),h,b,false)
	for _,p in where() do assert(p=="Before","one of the old ones still shows") end
	assert(fight.root.Visible and string.find(tostring(ui.cue.FontFace.Family),"12187365364") and ui.cue:GetAttribute("OwnColors"))
	fight:turn(false)
	for _,p in where() do assert(p=="HUD","one of the old ones is lost") end
	assert(not fight.root.Visible and string.find(tostring(ui.cue.FontFace.Family),"Oswald") and ui.cue.TextColor3==gold and ui.cue:GetAttribute("OwnColors")==nil)
	fight:draw(duel(h,b),h,b,false) -- (off: it does nothing)
	fight:turn(true);fight:draw(duel(h,b),h,b,false)
	assert(fight.root.Visible and fight.seals[1].box.Visible)
end)
test("one round only: no score to tell, no disc",function()
	bar=0
	local ui=screen(1600,900)
	local h,b=fighter("Lion"),fighter("Mirage")
	local fight=F.new(ui);fight:turn(true);fight:draw(duel(h,b,{roundsToWin=1}),h,b,false)
	assert(not fight.mid.Visible and not fight.round.Visible)
	fight:draw(duel(h,b,{wins={human=1,bot=0},round=2}),h,b,false)
	assert(fight.mid.Visible and fight.tally.Text=="1–0" and fight.round.Text=="Round 2")
end)
-- ------------------------------------------------------------------ the phone
-- (the same buttons, Client/TouchControls, with the seals of Client/FightTouch under them)
local newLook=true
H.cached["Client/UI"]={fightHud=function() return if newLook then F else nil end}
local Touch=H.load("Client/TouchControls")
local T=H.load("Client/FightTouch")
local sent={}
local function pad(w,h)
	Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h)
	local input,camera={touch=true},{locked=false,look=roblox.Vector2.zero}
	local t=Touch.new(input,function(a,o) table.insert(sent,a..(if o and o.chakra then "+chakra" else "")) end,function() end,function() camera.locked=not camera.locked end,camera)
	return t,camera
end
test("on the mock-up's phone each button is where the mock-up has it, and its seal under it",function()
	newLook=true
	local t=pad(844,390)
	local h=fighter("Lion",{ultimate=100,ultimateReady=true})
	h.techniques[2].remaining=6
	t:render(duel(h,fighter("Mirage")))
	assert(t.skin and t.skin.on and t.gui.Enabled,"the new look does not come")
	local page="combat-telephone"
	for name,sign in {Attack="strike",Jump="jump",Dodge="dash",Guard="guard",Substitute="sub"} do
		local want=at(layers(page,"galet d'encre","sceau "..sign)[1])
		near(name.."'s seal",Gui.box(t.skin.seals[name].box),want);near(name.."'s button",Gui.box(t.buttons[name]),want)
		assert(t.skin.seals[name].sign.Name==sign)
	end
	for i,tech in {"Phoenix Flower","Great Fireball","Wire Trap","Chidori"} do
		local want=at(layers(page,"galet d'encre","technique "..tech)[1])
		near("technique "..i,Gui.box(t.skin.jutsu[i].box),want);near("its button",Gui.box(t.jutsu[i]),want)
		local price=layers(page,"texte","technique "..tech);price=price[#price]
		local p=Gui.box(t.skin.jutsu[i].price);near("price "..i,{x=p.x,mid=p.y+p.h/2,size=t.skin.jutsu[i].price.TextSize},{x=price.x,mid=price.y+price.h/2,size=price.h})
	end
	near("the ultimate",Gui.box(t.skin.ult.box),at(layers(page,"galet","l'ultime")[1]))
	near("its ink",Gui.box(t.skin.ult.ink),at(layers(page,"l'encre tourne","l'ultime")[1]))
	near("its band",Gui.box(t.skin.ult.band),at(layers(page,"trait","l'ultime")[1]))
	assert(t.skin.jutsu[2].left.Text=="6" and t.skin.ult.word.Text=="Ready")
	-- nothing of the paint before it shows
	for name,b in t.buttons do assert(b.BackgroundTransparency==1 and b.TextTransparency==1,name.." still has its old paint") end
	for _,p in t.jutsuPaper do assert(p.Visible==false,"a paper under the ink") end
end)
test("a thumb hits one button, and one only, on every phone; none under his plate nor out of the window",function()
	newLook=true
	for _,v in {{667,375},{749,388},{844,390},{926,428},{1180,820},{1366,1024}} do
		local t=pad(v[1],v[2])
		local h=fighter("Sand",{ultimate=100,ultimateReady=true,awakenReady=true,id="PlayerFighter"})
		t.page=true -- (his seals' page: five)
		h.sealReady={}
		t:render(duel(h,fighter("Mirage")))
		local where=v[1].."x"..v[2]
		local all={}
		for name,b in t.buttons do if b.Visible and name~="SkipStep" then local g=Gui.box(b);table.insert(all,{name=name,x=g.x+g.w/2,y=g.y+g.h/2,r=g.w/2}) end end
		assert(#all==14+5,where..": "..#all.." buttons")
		for i,a in all do
			assert(a.r*2>=40,where..": "..a.name.." is "..math.floor(a.r*2).." px")
			assert(a.x-a.r>=0 and a.x+a.r<=v[1]+4 and a.y+a.r<=v[2] and a.y-a.r>=F.foot(v[1],v[2])-1,where..": "..a.name.." is out, or under a plate")
			for k=i+1,#all do local b=all[k];local d=math.sqrt((a.x-b.x)^2+(a.y-b.y)^2);assert(d>=a.r+b.r-1,where..": "..a.name.." and "..b.name.." touch") end
		end
	end
end)
test("the same thumbs send the same things, with one look and the other; it gives and comes back",function()
	local function play()
		table.clear(sent)
		local t,camera=pad(844,390)
		local h=fighter("Lion",{ultimate=100,ultimateReady=true,awakenReady=true,sealReady={}})
		local d=duel(h,fighter("Mirage"))
		t:render(d)
		local function press(b,hold)
			local io={UserInputType=E.UserInputType.Touch}
			b.InputBegan:Fire(io);if hold then hold() end;b.InputEnded:Fire(io);t:render(d)
		end
		for _,n in {"Attack","Heavy","Dodge","Jump","Guard","Substitute","Ultimate","Awaken","Arm","Grab","Tool","Lock"} do press(t.buttons[n]) end
		for i=1,4 do press(t.jutsu[i]) end
		press(t.buttons.Seals);press(t.jutsu[2]);press(t.jutsu[2])
		press(t.buttons.Chakra,function() press(t.buttons.Attack) end)
		return table.concat(sent," "),camera.locked,t
	end
	newLook=false;local before,lockedBefore=play()
	newLook=true;local after,lockedAfter,t=play()
	assert(#before>60 and before==after,"before: "..before.." | after: "..after)
	assert(lockedBefore and lockedAfter)
	-- it gives under the thumb
	local io={UserInputType=E.UserInputType.Touch}
	t.buttons.Attack.InputBegan:Fire(io);run(nil,.3)
	assert(t.skin.seals.Attack.scale.Scale<.92,"it does not give: "..t.skin.seals.Attack.scale.Scale)
	t.buttons.Attack.InputEnded:Fire(io);run(nil,.6)
	assert(math.abs(t.skin.seals.Attack.scale.Scale-1)<.001,"it stays down")
end)
test("a phone goes back to the buttons before, each as it was",function()
	newLook=false
	local t=pad(844,390)
	local d=duel(fighter("Lion",{ultimate=100,ultimateReady=true}),fighter("Mirage"))
	t:render(d)
	local function state() local out={};for name,b in t.buttons do out[name]=table.concat({tostring(b.Position),tostring(b.Size),b.BackgroundTransparency,b.TextTransparency,tostring(b.Visible),tostring(b:FindFirstChildOfClass("UIStroke").Enabled)}," ") end;out.scale=t.scale.Scale;out.paper=tostring(t.jutsuPaper[1].Visible);return out end
	local was=state()
	newLook=true;t:render(d);assert(state().Attack~=was.Attack)
	newLook=false;t:render(d)
	for k,v in state() do assert(v==was[k],k..": "..tostring(was[k]).." is now "..tostring(v)) end
	for _,holder in t.skin.holders do assert(not holder.Visible) end
	newLook=true
end)
test("while he is taught each button has its word, then its sign alone",function()
	local t=pad(844,390)
	local h,b=fighter("Lion",{ultimate=40}),fighter("Mirage")
	t:render(duel(h,b))
	local S=t.skin.seals
	assert(not S.Attack.word.Visible and not S.Grab.word.Visible and S.Grab.sign and S.Tool.sign and not t.skin.jutsu[1].word.Visible and t.skin.ult.word.TextSize>=13,"a word too many, or too small: "..t.skin.ult.word.TextSize)
	assert(t.skin.ult.box.Visible and t.skin.ult.word.Text=="40%","his ultimate does not fill")
	t:render(duel(h,b,{tutorial={index=1,total=6}}))
	assert(S.Attack.word.Visible and S.Guard.word.Text=="Guard" and t.skin.jutsu[1].word.Text=="Phoenix Flower",t.skin.jutsu[1].word.Text)
	-- his first fight: only what the coach asks for
	h.ultimateReady=nil
	t:render(duel(h,b,{first={},firstSlot=1}))
	assert(t.skin.jutsu[1].box.Visible and not t.skin.jutsu[2].box.Visible and not S.Substitute.box.Visible and not t.skin.ult.box.Visible)
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("NinjaDuel the fight's screen (DESIGN V7): "..passed.." PASS (headless; the look is a Studio check)")
