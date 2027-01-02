-- (DEV 26/12, the DESIGN's V8) The one form for everything the village tells him (Client/Say): its places against the
-- mock-up's (mesures.json: annonces and its phone), one at a time and in what order, what a press does, what the goal and
-- the purse do meanwhile; then each one that used to speak its own way: the server's notices, a blow in the street, the
-- lobby, the saves. Off, every one of them is as it was. The look: tools/ui/dessine.py annonce@1600x900.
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
-- (a thread that waits comes back in its time)
local function go(fn,...) local co=if type(fn)=="thread" then fn else coroutine.create(fn);local ok,err=coroutine.resume(co,...);if not ok then error(err) end;return co end
env.task={spawn=go,wait=function(t) if coroutine.isyieldable() then table.insert(later,{clock+(t or 0)+1/60,go,{coroutine.running()}});coroutine.yield() end;return t or 0 end,
	defer=function(fn,...) table.insert(later,{clock,go,{fn,...}}) end,delay=function(t,fn,...) table.insert(later,{clock+t,go,{fn,...}}) end}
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
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},Heartbeat={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return {TopbarInset=roblox.Rect.new(0,0,1600,58)} end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Say=H.load("Client/Say")
local K=H.load("Client/PageKit")
local F=H.load("Client/FightHud")
local L=H.load("Client/HubLayout")
local on=true
K.enabled=function() return on end
player.FindFirstChildOfClass=function() return screens end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function inside(page,name) local out={};for _,l in measures[page].calques do if l.dans==name then table.insert(out,l) end end;assert(#out>0,page.." has no more "..name);return out end
local function near(what,got,want,slack) for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end end
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function run(seconds) for _=1,math.ceil(seconds*60) do
	clock+=1/60
	for i=#later,1,-1 do if later[i][1]<=clock then local q=table.remove(later,i);q[2](table.unpack(q[3])) end end
	for _,fn in frames do fn(1/60) end
end end
local calls={}
Say.hud={hush=function(_,who,quiet) calls[who]=quiet end}
local function screen(w,h,touch)
	Gui.view={X=w,Y=h};last=if touch then env.Enum.UserInputType.Touch else {Name="Keyboard"}
	local lay=L.compute({X=w,Y=h},0,touch==true);Say.place(lay.ink);Say.stage("village")
	return lay
end
local function words() return if Say.box and Say.box.Visible then Say.text.Text else nil end

test("each of the mock-up's five, from its own corner, on a computer and on a phone",function()
	for _,s in {{"annonces",1600,900},{"annonces-telephone",844,390,true}} do
		local page,w,h=s[1],s[2],s[3]
		local five={{"strike","Clumsy Riku hit you. Hit him back to fight",{from=true,long=5}},{"duels","Asked Sumi for a duel. Waiting for her",{words="Take it back",act=function() end,hold=true}},{"players","Paper Yuki said no"},
			{"close","Nothing is being saved right now. You can play"},{"shop","Not enough Ryō, 360 short",{words="See what pays",act=function() end}}}
		for i,q in five do
			local lay=screen(w,h,s[4])
			local more=if q[3] then table.clone(q[3]) else {}
			if more.from then more.from=clock-.55 end
			Say.say(q[1],q[2],more);run(.45)
			local rows=inside(page,"annonce "..i)
			local by={};for _,l in rows do by[l.calque]=by[l.calque] or {};table.insert(by[l.calque],l) end
			local say,act=by.texte[1],by.texte[2]
			local t=Gui.box(Say.text)
			assert(Say.text.Text==say.mots and hex(Say.text.TextColor3)==say.couleur and math.abs(Say.text.TextSize-say.corps*1.21)<=1,tostring(words()).." "..Say.text.TextSize)
			-- (from the words: they are on the goal's own line)
			local k=lay.ink.scale
			near(q[2],{x=t.x,y=t.y+t.h/2},{x=lay.ink.pill.x+68*k,y=lay.ink.pill.y+46*k},if h<500 then 4 else 3)
			local function from(b) return {x=b.x-t.x,y=b.y+b.h/2-t.y-t.h/2,w=b.w,h=b.h} end
			local function wanted(l) return {x=l.x-say.x,y=l.y+l.h/2-say.y-say.h/2} end
			-- (a pictogram is drawn inside its square: the mock-up measures the drawing)
			local sign=rows[2];local g=Gui.box(Say.sign);local sx,sy=sign.x-say.x+t.x,sign.y-say.y-say.h/2+t.y+t.h/2
			assert(sx>=g.x-2.5 and sy>=g.y-2.5 and sx+sign.l<=g.x+g.w+2.5 and sy+sign.h<=g.y+g.h+2.5 and g.w<sign.l*1.5,string.format("its sign: %.0f %.0f %.0f in %.0f %.0f %.0f",sx,sy,sign.l,g.x,g.y,g.w))
			local ink=by["trait d'encre"][1];g=from(Gui.box(Say.stroke));near("its stroke",{x=g.x,y=g.y,h=g.h},{x=ink.x-say.x,y=wanted(ink).y,h=ink.h},2)
			assert(hex(Say.stroke.ImageColor3)==hex(H.load("Client/Ink").C.night) and Say.stroke.ImageTransparency<.06,"another ink")
			assert(math.abs(g.w/ink.l-1)<.07,q[2]..": its stroke is "..math.floor(g.w)..", "..ink.l.." in the mock-up")
			assert(Say.word.Visible==(act~=nil))
			if act then
				g=from(Gui.box(Say.word));assert(Say.word.Text==act.mots and hex(Say.word.TextColor3)==act.couleur and math.abs(Say.word.TextSize-act.corps*1.21)<=1)
				-- (the drawing guesses the sentence's length: the game measures it)
				assert(g.x-t.w>10 and g.x-t.w<52,"what can be done is "..(g.x-t.w).." after the sentence")
				assert(Gui.box(Say.button).h>=48)
			end
			assert(Say.bar.back.Visible==(by.vie~=nil))
			if by.vie then local bar=by.fond[1];g=from(Gui.box(Say.bar.back));near("its time",{x=g.x,y=g.y,h=g.h},{x=bar.x-say.x,y=wanted(bar).y,h=bar.h},3);assert(math.abs(Say.bar.part-.8)<.03,Say.bar.part) end
			Say.clear();run(.4);assert(not words())
		end
	end
end)
test("one at a time: a blow first, then what passes in its order, then what waits for an answer; nothing twice",function()
	screen(1600,900)
	local taken=0
	Say.say("duels","Asked Sumi for a duel. Waiting",{key="lobby",hold=true,words="Take it back",act=function() taken+=1 end})
	run(9);assert(words()=="Asked Sumi for a duel. Waiting","it did not wait for her")
	Say.say("shop","Not enough Ryō");run(.5);assert(words()=="Not enough Ryō");Say.say("padlock","Not open yet");run(.5);assert(words()=="Not enough Ryō","one over the other")
	-- a blow burns: now
	local hit=Say.say("strike","Riku hit you. Hit back to fight",{key="challenge",from=clock,long=2});run(.4);assert(words()=="Riku hit you. Hit back to fight" and Say.bar.back.Visible)
	run(2);assert(words()=="Not enough Ryō","what it cut short is lost");run(3.4);assert(words()=="Not open yet",tostring(words()));run(4.6);assert(words()=="Asked Sumi for a duel. Waiting" and Say.word.Visible)
	-- the same again is said once
	Say.say("shop","Not enough Ryō");run(.5);Say.say("shop","Not enough Ryō");Say.say("shop","Not enough Ryō");assert(#Say.list==2);run(5);assert(words()=="Asked Sumi for a duel. Waiting")
	-- another answer takes the place of the question
	Say.say("players","Sumi said no",{key="lobby"});run(.5);assert(words()=="Sumi said no" and #Say.list==1 and not Say.word.Visible);run(4.5);assert(not words() and not Say.box.Visible)
	-- one that waited too long is not said any more
	Say.say("strike","A",{key="challenge",from=clock,long=12});run(.2);Say.say("shop","Not enough Ryō");run(12.5);assert(not words(),tostring(words()))
	hit.gone()
end)
test("it comes in two tenths, stays four seconds, goes; a press answers at once, a pad's cross too",function()
	screen(1600,900)
	local done=0
	Say.say("shop","Not enough Ryō",{words="See what pays",act=function() done+=1 end})
	run(.05);assert(Say.text.TextTransparency>.3);run(.2);assert(Say.text.TextTransparency==0 and not Say.key.cap.Visible)
	assert(calls.say==true);run(3.6);assert(words());run(.4);assert(not words(),"it stays");assert(calls.say==false,"the goal does not come back")
	Say.say("shop","Not enough Ryō",{words="See what pays",act=function() done+=1 end});run(.3)
	Say.button.Activated:Fire();assert(done==1);Say.button.Activated:Fire();assert(done==1,"twice for one press");run(.3);assert(not words())
	last={Name="Gamepad1"};Say.say("shop","Not enough Ryō",{words="See what pays",act=function() done+=1 end});run(.3);assert(Say.key.cap.Visible and Say.key.text.Text=="→" and Say.asks())
	keys:Fire({KeyCode=env.Enum.KeyCode.DPadRight},false);assert(done==2)
	run(.3);Say.say("players","Sumi left");run(.3);keys:Fire({KeyCode=env.Enum.KeyCode.DPadRight},false);assert(done==2 and words()=="Sumi left" and not Say.asks())
	Say.clear();run(.3);last={Name="Keyboard"}
end)
test("the goal waits while one is said in its place; in a duel and on a page it stands at the foot, over no seal, no button; always on the screen",function()
	for _,s in {{1600,900},{1280,720},{978,646},{844,390,true},{667,375,true},{1024,768,true}} do
		local lay=screen(s[1],s[2],s[3])
		for _,where in {"village","duel","page"} do
			Say.stage(where)
			Say.say("shop","Reloading your profile. The last gains may be lost",{words="See what pays",act=function() end});run(.4)
			assert((calls.say==true)==(where=="village"),"the goal at "..where)
			assert(Say.there()==(where=="village"))
			local t,b=Gui.box(Say.text),Gui.box(Say.button)
			assert(t.x>=8 and b.x+b.w<=s[1]-4 and t.y>=0 and t.y+t.h<=s[2],where.." at "..s[1]..": "..t.x.." "..b.x+b.w)
			assert(Say.text.TextSize>=13)
			if where=="village" then assert(b.x+b.w<=lay.ink.map.x+2,"over the map at "..s[1]) end
			Say.clear();run(.3)
			if where=="duel" then
				-- (nothing said in a duel has a thing to press)
				Say.say("close","Reloading your profile. The last gains may be lost",{});run(.4)
				local k,phone=F.scale(s[1],s[2]);local stroke,words=Gui.box(Say.stroke),Gui.box(Say.text)
				assert(words.x+words.w<=stroke.x+stroke.w and Say.text.TextSize>=13 and words.y+words.h<=s[2],s[1].." "..Say.text.TextSize)
				if phone then
					local T=H.load("Client/FightTouch");local fit=T.fit({X=s[1],Y=s[2]})
					for name,p in T.PLACE do
						local x,y,z=s[1]-p[1]*fit,s[2]-p[2]*fit,p[3]*fit
						assert(stroke.x+stroke.w<=x-z/2 or stroke.y>=y+z/2 or stroke.y+stroke.h<=y-z/2,"over "..name.." at "..s[1])
					end
					for i,p in ipairs(T.JUTSU) do
						local x,y,z=s[1]-p[1]*fit,s[2]-p[2]*fit,T.JUTSU.z*fit
						assert(stroke.x+stroke.w<=x-z/2+1 or stroke.y>=y+z/2 or stroke.y+stroke.h<=y-z/2,"over the technique "..i.." at "..s[1]..": "..stroke.x+stroke.w.." "..x-z/2)
					end
					local _,down=T.extraAt(5);assert(stroke.y>=(F.foot(s[1],s[2]))+(down+T.EXTRA.z/2),"over the small ones at "..s[1])
				else
					local _,ult=F.row(4);assert(stroke.x+stroke.w<=s[1]-ult*k+1,"over the ultimate at "..s[1]..": "..stroke.x+stroke.w.." "..s[1]-ult*k)
					assert(stroke.y>=F.foot(s[1],s[2]),"over his plate at "..s[1])
				end
				Say.clear();run(.3)
			end
		end
	end
	assert(calls.say==false or calls.say==nil)
end)
test("the server's shouts, in a sentence, with what can be done about them",function()
	local function s(t) local q=Say.read(t);return q.sign.." | "..q.phrase..(if q.act then " | "..q.words.." -> "..q.act else "") end
	assert(s("NOT ENOUGH RYŌ")=="shop | Not enough Ryō | See what pays -> duels",s("NOT ENOUGH RYŌ"))
	assert(s("KIT NOT LEARNED YET — TRY IT IN PRACTICE")=="padlock | Not your ninja yet. Try him in practice")
	assert(s("NODE NOT AVAILABLE YET")=="padlock | Not open yet" and s("CODE ALREADY USED")=="close | You used this code already")
	assert(s("CODE KONOHA: +150 RYŌ")=="shop | Code KONOHA: 150 Ryō for you" and s("CODE NINJA2: XP ×2 FOR 30 MIN")=="techniques | Code NINJA2: XP counts twice for 30 min")
	assert(s("CODE HELLO: RED FESTIVAL SCARF IS YOURS")=="dressing | Code HELLO: Red Festival Scarf is yours",s("CODE HELLO: RED FESTIVAL SCARF IS YOURS"))
	assert(s("CLUMSY RIKU LEFT KONOHA WITH YOUR 40 RYŌ")=="shop | Clumsy Riku left Konoha with your 40 Ryō" and s("Needs Water Walking")=="padlock | You need Water Walking first")
	assert(s("THE ŌTSUTSUKI IS FIGHTING SOMEONE. TRY AGAIN SOON")=="trophy | The Ōtsutsuki is fighting someone. Try again soon","the second champion")
	assert(s("Tier II opens at 40 ninja points")=="padlock | This one opens at 40 ninja points" and s("Already learned")=="techniques | You know it already")
	local other=s("ONLINE DUELS OPEN WHEN ANOTHER PLAYER IS HERE");assert(string.sub(other,1,7)=="talk | " and not string.find(other,"%u%u%u"),other)
	screen(1600,900)
	local went=0
	assert(Say.notice("NOT ENOUGH RYŌ",{duels=function() went+=1 end}));run(.3);assert(Say.word.Visible);Say.button.Activated:Fire();assert(went==1)
	assert(Say.notice("NOT ENOUGH RYŌ",nil));run(.4);assert(not Say.word.Visible,"nothing to do, and a word for it");Say.clear();run(.3)
end)
test("no sentence runs under the map: every one of them, with a player's longest name, on five screens",function()
	local P,C,N=H.load("Client/LobbyPanel"),H.load("Client/ChallengeMark"),H.load("Client/ProfileNotice")
	local long="Midnight_Wanderer_Xx" -- (twenty letters: the most a name has)
	local all={}
	for _,q in Say.SAID do table.insert(all,{(string.gsub(string.gsub(q[3],"{n%d}","Festival Scarf, Red"),"{%d}","NINJA22")),q[4]}) end
	for _,q in P.SAID do table.insert(all,{if string.find(q[3],"%s",1,true) then string.format(q[3],long) else q[3]}) end
	for _,q in N.SENTENCE do table.insert(all,{q}) end
	table.insert(all,{C.sentence(true,long)});table.insert(all,{C.sentence(false,long)});table.insert(all,{"Asked "..long.." for a duel. Waiting","Take it back"})
	assert(#all>40)
	local few={}
	for _,s in {{1600,900},{1280,720},{978,646},{844,390,true},{667,375,true}} do
		screen(s[1],s[2],s[3]);Say.stage("village")
		for _,q in all do
			Say.say("talk",q[1],{words=q[2],act=if q[2] then function() end else nil,key="one"});run(1/30)
			local t=Gui.box(Say.text);local last=if q[2] then Gui.box(Say.word) else t
			assert(Say.text.Text==q[1] and Say.text.TextSize>=13)
			if last.x+last.w>Say.home.far+1 then table.insert(few,s[1]..": "..q[1].." ("..math.floor(last.x+last.w-Say.home.far)..")") end
		end
		Say.clear();run(.3)
	end
	assert(#few==0,table.concat(few,"\n"))
	-- (a line nobody wrote yet, three times as long: smaller, and still clear of the map)
	for _,s in {{1600,900},{844,390,true}} do
		local lay=screen(s[1],s[2],s[3]);Say.say("talk",string.rep("a long word ",if s[3] then 8 else 12),{key="one"});run(.3)
		local t=Gui.box(Say.text);assert(t.x+t.w<=lay.ink.map.x,"under the map at "..s[1]..": "..t.x+t.w.." "..lay.ink.map.x);Say.clear();run(.3)
	end
end)
-- (02/01/2027, seen in Studio: « 13 Points Above you », « Waits for You, the South Crossing »)
test("the goal's second line is a sentence, and its names keep their capitals",function()
	local M=H.load("Client/PageMenu")
	local Banter=H.load("Shared/Banter").Goal
	for said,want in {
		[string.format(Banter.rival.above,13)]="13 points above you",[Banter.rival.under]="Right behind you",[Banter.rival.revenge]="You lost last time. Take it back",
		["WAITS FOR YOU  •  THE SOUTH CROSSING"]="Waits for you, the South Crossing",[string.format(Banter.final.sub,"THE EXAM HALL")]="He waits in the Exam Hall",
		[Banter.cup.sub]="Three duels, then the Ōtsutsuki",["TALK TO THE HARD WORKER  •  THE TRAINING GROUNDS"]="Talk to the Hard Worker, the Training Grounds",
		["THE LOUDMOUTH, THE AVENGER, THE HARD WORKER • RIGHT BY THE GATE"]="The Loudmouth, the Avenger, the Hard Worker, right by the Gate",
		["THE CLASS REP  •  THE STADIUM"]="The Class Rep, the Stadium",["THE LAKE"]="The Lake",
		["STICKY SAM HIDES  •  THE LAKE      THEN  •  BEAT POGO"]="Sticky Sam hides, the Lake      Then, beat Pogo",[""]="",
	} do assert(M.phrase(said)==want,said.." reads « "..M.phrase(said).." »") end
	assert(M.phrase(nil)=="")
	-- the menu's line on his kit
	for said,want in {["As THE HARD WORKER, level 1"]="As the Hard Worker, level 1",["As THE PERFECT BROTHER, level 12"]="As the Perfect Brother, level 12",["NO KIT YET"]="No kit yet"} do assert(M.line(M.asHim(said))==want,M.line(M.asHim(said))) end
	for _,file in {"PageMenu","VillageHud"} do assert(not string.find(fs.readFile("src/Client/"..file..".luau"),"words(Menu.commas",1,true),file) end
end)
test("the village's own HUD: its goal waits while one is said, for each who asks it to, and comes back",function()
	local V=H.load("Client/VillageHud")
	local all=Gui.new("Frame",{Size=roblox.UDim2.fromScale(1,1),Parent=screens})
	local lay=screen(1600,900)
	local hud=V.new(all,{});assert(Say.hud==hud,"nobody told him what is said")
	Say.at=nil;hud:place(lay,false);assert(Say.at==lay.ink,"it does not know where");hud:fill({head="REACH THE GATE",sub=""});hud:show({map=true},true,true);hud:say()
	run(.8);assert(hud.goalFrame.Visible)
	Say.say("players","Sumi left");run(.8);assert(words() and not hud.goalFrame.Visible,"two lines, one on the other")
	hud:hush("news",true);Say.clear();hud:say();run(.8);assert(not words() and not hud.goalFrame.Visible,"the news were still there")
	hud:hush("news",false);run(.8);assert(hud.goalFrame.Visible,"the goal does not come back")
	all:Destroy()
	Say.hud={hush=function(_,who,quiet) calls[who]=quiet end}
end)
test("the lobby: people as they write themselves, one line for each answer",function()
	local P=H.load("Client/LobbyPanel")
	local names={["MIMI_LUNE"]="Mimi_Lune"}
	for text,said in {["MIMI_LUNE DECLINED"]="Mimi_Lune said no",["NO ANSWER FROM MIMI_LUNE"]="Mimi_Lune did not answer",["MIMI_LUNE IS BUSY"]="Mimi_Lune is busy",["MIMI_LUNE LEFT"]="Mimi_Lune left",
		["ACCEPTED  •  WAITING FOR MIMI_LUNE"]="Accepted. Waiting for Mimi_Lune",["MIMI_LUNE ACCEPTED  •  LEAVING FOR THE DUEL…"]="Mimi_Lune accepted. The duel begins",["MIMI_LUNE ACCEPTED"]="Mimi_Lune accepted",
		["LEAVING FOR THE DUEL AGAINST MIMI_LUNE…"]="Leaving for the duel against Mimi_Lune",["LEAVING FOR THE DUEL…"]="Leaving for the duel",["CHALLENGE CANCELLED"]="The duel is called off",
		["THE DUEL COULD NOT START — TRY AGAIN"]="The duel could not start. Try again",["TOO MANY CHALLENGES WAITING"]="Too many are waiting for your answer already",["FINISH YOUR DUEL FIRST"]="Finish your duel first"} do
		local q=P.read(text,names);assert(q.phrase==said,text.." -> "..q.phrase)
	end
	-- the panel itself: what is asked stays, and can be taken back; each answer in its letters
	screen(1600,900);Say.clear();run(.4)
	local sent={}
	local panel=setmetatable({players={},blocked={},statusBox={Visible=true},statusText={},cancelButton={},kit={palette={}},ui={},drawInvite=function() end,toggle=function() end,remote={FireServer=function(_,d) table.insert(sent,d) end}},P)
	panel:receive({kind="sent",id="7",to="Mimi_Lune"});run(9)
	assert(words()=="Asked Mimi_Lune for a duel. Waiting" and Say.word.Text=="Take it back" and Say.word.Visible and panel.statusBox.Visible==false,tostring(words()))
	Say.button.Activated:Fire();assert(#sent==1 and sent[1].op=="cancel" and sent[1].id=="7");run(.3)
	panel:receive({kind="sent",id="8",to="Mimi_Lune"});run(.4);panel:receive({kind="closed",id="8",text="NO ANSWER FROM MIMI_LUNE"});run(.4);assert(words()=="Mimi_Lune did not answer",tostring(words()));run(5)
	panel:receive({kind="sent",id="9",to="Mimi_Lune"});run(.4);assert(words());panel:receive({kind="closed",id="9"});run(.4);assert(not words(),"it waits for nobody")
	panel:receive({kind="sent",id="10",to="Mimi_Lune"});run(.4);panel:status(nil,"info");run(.4);assert(not words(),"nothing to say, and it is said")
	panel:receive({kind="invite",id="11",from="Dr_Ramen",fromId=5});panel:receive({kind="status",text="DR_RAMEN LEFT",tone="bad"});run(.4);assert(words()=="Dr_Ramen left",tostring(words()));Say.clear();run(.4)
	-- (every line the server has: none left in capitals)
	local src=fs.readFile("src/Server/Lobby.luau")
	for text in string.gmatch(src,'self:status%(p,"([^"]+)"') do local q=P.read(text,names);assert(not string.find(q.phrase,"%u%u%u"),q.phrase) end
	assert(P.read("",names)==nil and P.read(nil,names)==nil)
	-- asked, then taken back
	screen(1600,900)
	local sent={}
	local self=setmetatable({players={{name="Mimi_Lune"}},sentId=7,sentTo="Mimi_Lune",statusBox={Visible=true},send=function(_,q) table.insert(sent,q) end},P)
	self:status("CHALLENGE SENT TO MIMI_LUNE  •  WAITING…","info",true);run(8)
	assert(words()=="Asked Mimi_Lune for a duel. Waiting" and self.statusBox.Visible==false);Say.button.Activated:Fire();assert(sent[1].op=="cancel" and sent[1].id==7)
	self:status("MIMI_LUNE DECLINED","bad");run(.5);assert(words()=="Mimi_Lune said no");Say.clear();run(.3)
end)
test("a blow in the street, and saves that are down",function()
	local C=H.load("Client/ChallengeMark")
	assert(C.sentence(true,"Riku")=="Riku hit you. Hit back to fight" and C.sentence(false,"Riku")=="Waiting for Riku to hit back")
	screen(1600,900)
	C.show(true,{DisplayName="Riku"});run(.4);assert(words()=="Riku hit you. Hit back to fight" and Say.bar.back.Visible and not screens:FindFirstChild("NinjaChallengePrompt"),tostring(words()))
	C.clear();run(.3);assert(not words())
	local N=H.load("Client/ProfileNotice")
	local state="offline";local changed
	player.GetAttribute=function(_,k) return if k=="NinjaProfile" then state else nil end
	player.GetAttributeChangedSignal=function() return {Connect=function(_,fn) changed=fn end} end
	player.WaitForChild=function() return screens end
	N.start();run(.4);assert(words()=="Nothing is being saved right now. You can play");run(6.2);assert(not words());run(84);assert(words()=="Nothing is being saved right now. You can play","said once and for all")
	state=nil;changed();run(.3);assert(not words());run(95);assert(not words(),"it is saved again")
	for k,t in N.SENTENCE do assert(N.TEXT[k] and not string.find(t,"%u%u%u"),k) end
end)
test("what someone says in the street: on the same linen, as wide as his words, drawn whole at any distance; off, the bubble he had",function()
	local UI=H.load("Client/UI");local Bubble=H.load("Client/SayBubble");local Spoken=H.load("Client/SpokenInk")
	local V=roblox.Vector3
	local camera=env.workspace.CurrentCamera;camera.ViewportSize=roblox.Vector2.new(1600,900);camera.CFrame=roblox.CFrame.new()
	camera.WorldToViewportPoint=function() return V.new(800,400,20),true end
	Bubble.keep={}
	local function man() local head=Gui.new("Part",screens);head.Name="Head";head.Position=V.new(0,5,0);return head end
	local short,long=Bubble.make(UI.kit,man(),"Again?",{name="Dare"}),Bubble.make(UI.kit,man(),"I train on the roofs. Come and see how it ends.",{})
	for _,b in {short,long} do
		local hold=b:FindFirstChild("Hold");local page=hold and hold:FindFirstChild("Spoken")
		assert(page and page:FindFirstChild("Line").Text==b:GetAttribute("Line") and not page:FindFirstChild("Who").Visible,"not on the linen")
		-- drawn at the size of the world's own bubble
		local w=hold.Size.X.Offset
		assert(math.abs(b.Size.X.Scale*Bubble.PER_STUD-w)<.01 and b.Size.X.Scale<7.4 and b.Size.Y.Scale<2.4,"larger than the one before: "..b.Size.X.Scale.." x "..b.Size.Y.Scale)
	end
	assert(short.Size.X.Scale<long.Size.X.Scale*.6 and short.Name=="Dare","a word has the linen of a sentence")
	assert(short.MaxDistance==Bubble.REACH and math.abs(short.StudsOffset.Y-Bubble.OVER)<1e-4)
	on=false
	local old=Bubble.make(UI.kit,man(),"Again?",{});assert(old:FindFirstChild("Hold")==nil and #old:GetChildren()==2 and old.Size.X.Scale==Bubble.SIZE.X);on=true
	-- each picture: the linen follows what the world gives it, its corner stays over his head when it steps aside
	local src=fs.readFile("src/Client/SayBubble.luau")
	assert(string.find(src,"if b.fit then b.fit.Scale=size.X/b.wide end",1,true) and string.find(src,"if b.spoken then b.spoken:point(left*b.wide) else",1,true))
end)
test("the way in: where to go is said once, then the forest alone; again when he stands still, never over the gate's card or a duel",function()
	screen(1600,900)
	local Intro=H.load("Client/ForestIntro")
	local gui=Gui.new("ScreenGui",screens)
	local open=false
	local hub={active=true,send=function() end,ui={gui=gui,creator={shown=function() return open end}}}
	local intro=Intro.new(hub)
	local body={AssemblyLinearVelocity=roblox.Vector3.new(0,0,16)}
	local character=player.Character
	player.Character={FindFirstChild=function(_,name) return if name=="HumanoidRootPart" then body else nil end}
	local function walk(seconds,stage) local seen=0;for _=1,math.ceil(seconds*20) do intro:hint(if stage then Intro.HINT[stage] else nil,stage);run(1/20);if words() then seen+=1/20 end end;return seen end
	hub.move={};intro.did={run=true,leap=true} -- (what his body can do: the test after this one)
	walk(1,"forest");assert(words()=="Follow the path",tostring(words()))
	walk(6,"forest");assert(not words(),"it stays over the forest")
	assert(walk(20,"forest")<.2,"said again to someone who walks")
	-- he stands there: again, once, then every so often
	body.AssemblyLinearVelocity=roblox.Vector3.zero
	local seen=walk(Intro.STILL+Intro.HOLD-.5,"forest");assert(seen>3 and seen<6,"he stands still: "..seen)
	seen=walk(26,"forest");assert(seen>8 and seen<14,"he stands still for long: "..seen)
	body.AssemblyLinearVelocity=roblox.Vector3.new(0,0,16);walk(7,"forest");assert(not words())
	-- the bandit drops in: at once, in place of the other
	walk(.5,"ambush");assert(words()=="Watch out!",tostring(words()));assert(#Say.list==1)
	-- his duel, the gate's card: gone
	hub.active=false;walk(.5,"ambush");assert(not words() and #Say.list==0,"over the bandit's duel")
	hub.active=true;walk(.5,"path");assert(words()=="The great gate is ahead",tostring(words()))
	open=true;walk(.5,"create");assert(not words(),"over the gate's card");open=false;walk(.5,"create");assert(words()=="Make your ninja, then enter Konoha",tostring(words()))
	walk(.5,nil);assert(not words(),"said in Konoha")
	assert(gui:FindFirstChild("ForestHint")==nil,"the old line is made")
	-- off: as it was
	on=false;intro:hint(Intro.HINT.forest,"forest");local old=gui:FindFirstChild("ForestHint");assert(old and old.Visible and old.Text=="FOLLOW THE PATH");on=true
	intro:hint(Intro.HINT.forest,"forest");assert(not old.Visible,"both of them");intro:hint(nil,nil);run(.5)
	player.Character=character
end)
test("the way in: after the way, what his body can do, one thing at a time, gone once he has done it; nothing over a page",function()
	screen(1600,900)
	local Intro=H.load("Client/ForestIntro")
	local Move=H.load("Client/HubMove")
	local V=roblox.Vector3.new
	local gui=Gui.new("ScreenGui",screens)
	local body={AssemblyLinearVelocity=V(0,0,Move.WALK)}
	local character=player.Character
	player.Character={FindFirstChild=function(_,name) return if name=="HumanoidRootPart" then body else nil end}
	local hand="keys"
	local function new(more) local hub={active=true,send=function() end,ui={gui=gui},move={},input=function() return hand end};for k,v in more or {} do hub[k]=v end;return hub,Intro.new(hub) end
	local hub,intro=new()
	local function walk(seconds,stage) local heard={};for _=1,math.ceil(seconds*20) do intro:hint(Intro.HINT[stage],stage);run(1/20);local w=words();if w and heard[#heard]~=w then table.insert(heard,w) end end;return heard end
	-- he only walks: the way, a breath, then the run, held until its time is over; then the leap
	assert(walk(5,"forest")[1]=="Follow the path")
	local heard=walk(9,"forest");assert(heard[#heard]=="Hold Shift to run",table.concat(heard," / "))
	heard=walk(16,"forest");assert(heard[#heard]=="Press Space twice to leap" and not words(),table.concat(heard," / "))
	assert(#walk(30,"forest")==0,"said twice to someone who walks on")
	-- one that is done goes at once; the next waits a moment
	hub,intro=new();walk(6,"forest");walk(1,"forest");assert(words()=="Hold Shift to run",tostring(words()))
	body.AssemblyLinearVelocity=V(0,0,Move.RUN);walk(.5,"forest");assert(not words(),"he runs, and he is told to")
	assert(#walk(1.2,"forest")==0,"no breath between the two")
	walk(1.6,"forest");assert(words()=="Press Space twice to leap",tostring(words()))
	hub.move.leapAt=1;walk(.5,"forest");assert(not words(),"he leaps, and he is told to")
	-- who does it already is told nothing of it
	hub,intro=new();hub.move.leapAt=1;heard=walk(20,"forest");assert(#heard==1 and heard[1]=="Follow the path",table.concat(heard," / "))
	-- standing there he is told the way again, not to run
	body.AssemblyLinearVelocity=V(0,0,0);hub,intro=new();heard=walk(20,"forest");for _,w in heard do assert(w=="Follow the path",w) end
	-- he stood there a while and walks off: not in his first step
	body.AssemblyLinearVelocity=V(0,0,0);hub,intro=new();walk(Intro.HOLD+1.5,"forest");body.AssemblyLinearVelocity=V(0,0,Move.WALK);walk(1,"forest");assert(not intro.tip,"told as he takes his first step");walk(1,"forest");assert(intro.tip and intro.tip.id=="run")
	-- a page over the walk, a dialogue: nothing over it; behind it, the way first
	body.AssemblyLinearVelocity=V(0,0,Move.WALK);hub,intro=new();walk(7,"forest");assert(words())
	hub.panelOpen=true;walk(.5,"forest");assert(not words() and #Say.list==0,"over the page: "..tostring(words()));hub.panelOpen=false
	assert(walk(1,"forest")[1]=="Follow the path","the way is not said again after the page")
	-- the bandit, the gate's card: not the time for it
	hub,intro=new();walk(12,"ambush");assert(not intro.tip)
	for _,stage in {"ambush","create"} do assert(Intro.next(stage,{},{})==nil,stage) end
	assert(Intro.next("path",{run=true},{}).id=="leap" and Intro.next("path",{},{run=true,leap=true})==nil and Intro.next(nil,{},{})==nil)
	-- a pad and a finger have their own words
	hand="pad";hub,intro=new();walk(7,"forest");assert(string.find(words() or "","^Press .+ to run$"),tostring(words()))
	hand="touch";hub,intro=new();walk(7,"forest");assert(words()=="Tap Run to go faster",tostring(words()))
	intro:hint(nil,nil);run(.5);assert(not words())
	player.Character=character
end)
test("off, each one speaks as it did",function()
	on=false
	assert(Say.say("shop","x")==nil and Say.notice("NOT ENOUGH RYŌ",{})==nil and #Say.list==0)
	local C=H.load("Client/ChallengeMark")
	C.show(true,{DisplayName="Riku"});run(.1);assert(screens:FindFirstChild("NinjaChallengePrompt"),"the blow is not told at all");C.clear()
	on=true
	-- turned off while one is said (F3)
	screen(1600,900);Say.say("shop","Not enough Ryō");run(.3);assert(words());on=false;run(.4);assert(not words() and #Say.list==0);on=true
	for _,w in warned do assert(string.sub(w,1,5)=="[Ink]",w) end -- (no pictures are made here)
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("NinjaDuel what the village tells him (DESIGN V8): "..passed.." PASS (headless; the look is a Studio check)")
