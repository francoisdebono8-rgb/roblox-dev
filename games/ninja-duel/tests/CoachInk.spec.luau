-- (DEV 26/12, the DESIGN's V8, « premier-combat ») What he is asked to do now (Client/CoachInk), in the fight's screen
-- (Client/FightHud) and on a phone's buttons (Client/FightTouch): beside the mock-up's own measures, with the real lines of
-- Server/Coach and every step of the eight kits' trainings (Server/Tutorial).
-- How it looks is drawn by tools/ui/dessine.py (« combat », ND_UI_CAS=ecole, formation) and seen in Studio.
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
local E=roblox.Enum
Gui.metrics=serde.decode("json",fs.readFile("tools/ui/inter.json"))
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
-- (the engine first, with its own stand-ins)
local Coach=H.load("Server/Coach")
local Tutorial=H.load("Server/Tutorial")
local Fighters=H.load("Shared/Fighters")
local FirstMinute=H.load("Shared/FirstMinute")
local PlayTexts=H.load("Shared/PlayTexts")
local Controls=H.load("Shared/Controls")
local KITS={"Lion","Legion","Leaf","Flashstep","Mirage","GentleFist","Copycat","Sand"}
local plans={}
for _,id in KITS do local _,a=H.duel(id,FirstMinute.rival(id));plans[id]=Tutorial.plan(a) end
-- then the screen's
local env=H.envBase
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
env.warn=function(...) error(table.concat({...}," ")) end
local frames,bar,calm={},0,false
local before=env.game
local screens=Gui.new("PlayerGui")
local me={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end}
local inputs={TouchEnabled=true,KeyboardEnabled=true,GetLastInputType=function() return E.UserInputType.Touch end}
for _,k in {"TouchStarted","TouchMoved","TouchEnded","LastInputTypeChanged","InputBegan"} do inputs[k]=Gui.signal() end
local lens=Gui.new("Camera");env.workspace.CurrentCamera=lens
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=me} end
	if name=="UserInputService" then return inputs end
	if name=="RunService" then return {IsStudio=function() return false end,Heartbeat=Gui.signal(),RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return {TopbarInset=roblox.Rect.new(bar,0,1600,58),ReducedMotionEnabled=calm,GetGuiInset=function() return roblox.Vector2.zero,roblox.Vector2.zero end} end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local F=H.load("Client/FightHud")
local L=H.load("Client/CoachInk")
local K=H.load("Client/PageKit")
local I=H.load("Client/Ink")
local C=I.C
K.reduced=function() return calm end
H.cached["Client/UI"]={fightHud=function() return F end}
local Touch=H.load("Client/TouchControls")
local T=H.load("Client/FightTouch")

-- ------------------------------------------------------------------ stand-ins
local sent={}
local function box(parent,name) local g=Gui.new("Frame",parent);g.Name=name;return g end
local function screen(w,h,scrolls)
	inputs.InputBegan=Gui.signal() -- (the screens of the tests before hear nothing more)
	Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h)
	local gui=Gui.new("ScreenGui")
	local hud=box(gui,"HUD");hud.Size=roblox.UDim2.fromScale(1,1);hud.BackgroundTransparency=1
	local ui={gui=gui,hud=hud,hudK=1,techniqueButtons={},sealTurned=true,send=function(a) table.insert(sent,a) end}
	for _,k in {"hp","enemy","comboMine","comboTheirs","ultimateScroll"} do ui[k]={box=box(hud,k)} end
	ui.ultimateScroll.box.Visible=false
	ui.coach=box(hud,"Coach");ui.coachShadow={{f=box(hud,"Shadow")},{f=box(hud,"Shadow")}}
	for _,k in {"round","roundSub","jutsuRope","jutsuCaption","cue","hint","channel"} do ui[k]=Gui.new("TextLabel",hud);ui[k].Name=k end
	ui.jutsuCaption.Visible=false
	ui.controlsChip=Gui.new("TextLabel",hud);ui.controlsChip.Name="Chip";ui.controlsChip.Text="TAB   CONTROLS";ui.controlsChip.Visible=scrolls~=nil
	for i=1,5 do
		local b=box(hud,"Card"..i);b.Visible=scrolls~=nil and scrolls[i]==true
		ui.techniqueButtons[i]={box=b,key=Gui.new("TextLabel",b),status=Gui.new("TextLabel",b),icon=Gui.new("ImageLabel",b)}
		ui.techniqueButtons[i].key.Text=tostring(i)
	end
	ui.awakening=function() return nil end;ui.fullName=function(a) return a.who end
	return ui
end
local function fighter(kit,extra)
	local def=Fighters[kit]
	local t={}
	for _,s in def.Techniques do table.insert(t,{id=s.Id,name=s.Name,card=s.CardName,cost=s.Cost,remaining=0,condition=true}) end
	local a={id="PlayerFighter",fighterId=kit,health=100,maxHealth=100,chakra=100,maxChakra=100,subCharges=2,techniques=t,ultimate=0,awaken=0,sealed=0,state="Neutral",who=string.upper(kit)}
	for k,v in extra or {} do a[k]=v end
	return a
end
-- What the server says of the coach: his line `id`, `known` things done, the bandit's bare hands or not.
local function taught(id,known,bare,kit,extra)
	local s={human={def=Fighters[kit or "Lion"],events={}},coach={current=id and Coach.ById[id] or nil,count=known or 0,skip=if bare then 2 else 0,base={}}}
	local d={first="duel",bare=bare or nil,roundsToWin=1,tutorial=Coach.snapshot(s),lesson=Coach.progress(s),firstSlot=if bare then nil else Coach.slotOf(s.human)}
	for k,v in extra or {} do d[k]=v end
	return d
end
local function duel(h,b,extra)
	local d={phase="Duel",epoch=1,round=1,roundsToWin=2,wins={human=0,bot=0},human=h,bot=b,bodies={}}
	for k,v in extra or {} do d[k]=v end
	return d
end
local function run(seconds) for _=1,math.ceil(seconds*60) do for _,fn in frames do fn(1/60) end end end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function layer(page,name,inside,k)
	local n=0
	for _,l in measures[page].calques do if (l.calque==name or l.mots==name) and (inside==nil or l.dans==inside) then n+=1;if n==(k or 1) then return l end end end
	error(page.." has no more "..name)
end
local function at(l) return {x=l.x,y=l.y,w=l.l,h=l.h} end
local function near(what,got,want,slack)
	for k,v in want do assert(math.abs(got[k]-v)<=(slack or 1.5),string.format("%s: %s is %.1f, the mock-up has %.1f",what,k,got[k],v)) end
end
local function opened(w,h,data,hand,scrolls)
	local ui=screen(w,h,scrolls)
	local fight=F.new(ui);fight:turn(true)
	data.touch=hand=="touch"
	fight:draw(data,data.human,data.bot,hand=="pad");run(.5);fight:draw(data,data.human,data.bot,hand=="pad")
	return fight,fight.lesson,ui
end

-- ------------------------------------------------------------------ the mock-ups
test("on the mock-up's window: the stroke, the key, the two sentences, the stones, « I know how to fight »",function()
	local page="premier-combat"
	local h,b=fighter("Lion",{techniques={}}),fighter("Mirage")
	local fight,q=opened(1600,900,duel(h,b,taught("guard",2,true)),"keys")
	near("the stroke",Gui.box(q.stroke),at(layer(page,"trait d'encre","la consigne")))
	assert(math.abs(q.stroke.ImageTransparency-(1-layer(page,"trait d'encre","la consigne").opacite))<.02 and q.stroke.ImageColor3==C.night)
	near("the key",Gui.box(q.key.cap),at(layer(page,"touche","la consigne")))
	local f=layer(page,"F","la consigne");assert(q.key.text.Text=="F");near("its letter",{h=q.key.text.TextSize},{h=f.h})
	for t,words in {[q.title]="Hold it when his arm goes up",[q.why]="The guard stops everything but a throw"} do
		local want=layer(page,words,"la consigne")
		assert(t.Text==words,"it says « "..t.Text.." »")
		local g=Gui.box(t);near(words,{x=g.x,y=g.y,h=g.h},{x=want.x,y=want.y,h=want.h});near(words..", its length",g,{w=want.l},12)
		assert(t.TextColor3==env.Color3.fromHex(want.couleur),words..": its colour")
	end
	for i=1,2 do -- (one of the mock-up's four: ours are five, the bandit's; as far one from the other)
		local a,z=layer(page,"etape","ou il en est",i),Gui.box(q.stones[i])
		near("a stone's height",{y=z.y+z.h/2,w=z.w*math.sqrt(2)},{y=a.y+a.h/2,w=(a.l+a.h)/2})
	end
	assert(math.abs((Gui.box(q.stones[2]).x-Gui.box(q.stones[1]).x)-44)<1)
	assert(q.stones[2].BackgroundTransparency==0 and math.abs(q.stones[3].BackgroundTransparency-(1-layer(page,"etape","ou il en est",3).opacite))<.01 and not q.stones[6])
	local w,k=layer(page,"I know how to fight"),layer(page,"touche",nil,2)
	local g=Gui.box(q.skip.word);near("I know how to fight",{r=g.x+g.w,y=g.y,h=g.h},{r=w.x+w.l,y=w.y,h=w.h});near("its key",Gui.box(q.skip.key.cap),at(k),4);assert(q.skip.key.text.Text=="P")
	assert(not q.sign.Visible and q.box.Visible and q.row.Visible)
	assert(fight.root.Visible)
end)
test("on its phone: the button's own sign in the key's place, the same two sentences for a thumb, no key",function()
	local page="premier-combat-telephone"
	local _,q=opened(844,390,duel(fighter("Lion",{techniques={}}),fighter("Mirage"),taught("guard",2,true)),"touch")
	near("the stroke",Gui.box(q.stroke),at(layer(page,"trait d'encre","la consigne")))
	local s=layer(page,"icone guard","la consigne");local g=Gui.box(q.sign)
	near("its sign",{x=g.x+g.w/2,y=g.y+g.h/2},{x=s.x+s.l/2,y=s.y+s.h/2},1.6);assert(q.sign.Name=="guard" and g.w==34)
	for t,words in {[q.title]="Hold Guard when his arm goes up",[q.why]="It stops everything but a throw"} do
		local want=layer(page,words,"la consigne")
		assert(t.Text==words,"it says « "..t.Text.." »")
		local z=Gui.box(t);near(words,{x=z.x,y=z.y,h=z.h},{x=want.x,y=want.y,h=want.h},2)
	end
	for i=1,2 do local a,z=layer(page,"etape","ou il en est",i),Gui.box(q.stones[i]);near("a stone",{y=z.y+z.h/2,w=z.w*math.sqrt(2)},{y=a.y+a.h/2,w=(a.l+a.h)/2}) end
	assert(math.abs((Gui.box(q.stones[2]).x-Gui.box(q.stones[1]).x)-25)<1)
	assert(not q.key.cap.Visible and not q.skip.word.Visible and not q.skip.key.cap.Visible)
	-- (a tablet: the computer's places, a thumb's words, no key either)
	local _,wide=opened(1180,820,duel(fighter("Lion",{techniques={}}),fighter("Mirage"),taught("guard",2,true)),"touch")
	assert(wide.M==L.WIDE and wide.sign.Visible and not wide.key.cap.Visible and not wide.skip.word.Visible and not wide.skip.key.cap.Visible,"a tablet is told of a key")
	-- four stones, as many as the mock-up has: each where it has it
	local _,p=opened(844,390,duel(fighter("Lion"),fighter("Mirage"),{tutorial={id="guard",coach=true},lesson={2,4}}),"touch")
	for i=1,4 do local a,z=layer(page,"etape","ou il en est",i),Gui.box(p.stones[i]);near("the stone "..i,{x=z.x+z.w/2},{x=a.x+a.l/2}) end
end)
test("on its phone the button it speaks of is lit, larger, its sign in ink; the others step back as much as his do",function()
	local page="premier-combat-telephone"
	Gui.view={X=844,Y=390};lens.ViewportSize=roblox.Vector2.new(844,390)
	local t=Touch.new({touch=true},function(a) table.insert(sent,a) end,function() end,function() end,{locked=false,look=roblox.Vector2.zero})
	local h,b=fighter("Lion",{techniques={}}),fighter("Mirage")
	t:render(duel(h,b,taught("guard",2,true)));run(.5)
	local guard=t.skin.seals.Guard
	assert(guard.disc.ImageColor3==C.ivory and guard.sign.ImageColor3==C.ink and guard.disc.ImageTransparency==0)
	local lit=layer(page,"le bouton dont on parle");local g=Gui.box(guard.disc)
	assert(g.w>=68 and g.w<=lit.l and math.abs(g.x+g.w/2-(lit.x+lit.l/2))<32 and math.abs(g.y+g.h/2-(lit.y+lit.h/2))<18,"the lit button is "..math.floor(g.w).." px at "..math.floor(g.x))
	for name,sign in {Attack="strike",Jump="jump",Dodge="dash"} do
		local s=t.skin.seals[name]
		near(name,{a=1-s.disc.ImageTransparency,b=1-s.sign.ImageTransparency},{a=layer(page,"galet d'encre","sceau "..sign).opacite,b=layer(page,"icone "..sign,"sceau "..sign).opacite},.02)
		assert(s.disc.ImageColor3==C.night and s.scale.Scale==1)
	end
	-- his thumb finds it as large as he sees it
	local r=Gui.box(t.buttons.Guard);near("where his thumb finds it",r,{x=g.x,y=g.y,w=g.w,h=g.h},2)
	-- done: it is his, it is no longer pointed at; it goes: everything is as before
	local over=duel(h,b,taught("guard",3,true));over.tutorial.done=true;t:render(over)
	assert(guard.disc.ImageColor3==C.night and t.skin.seals.Attack.disc.ImageTransparency<.1,"done, it is still lit")
	t:render(duel(h,b,taught(nil,3,true)));run(.6)
	assert(guard.disc.ImageColor3==C.night and guard.sign.ImageColor3==C.ivory and math.abs(guard.scale.Scale-1)<.002)
	near("the button back",Gui.box(t.buttons.Guard),{w=48,h=48});near("the seal back",Gui.box(guard.box),{x=844-30-24,y=390-140-24,w=48})
	assert(t.skin.seals.Attack.disc.ImageTransparency<.1 and t.skin.seals.Attack.sign.ImageTransparency==0)
end)

-- ------------------------------------------------------------------ the words
test("each line of the coach: its key, a sentence, why; under a finger the word of the very button it lights",function()
	for _,p in Coach.Prompts do
		local bare=p.id~="tool" and p.id~="signature"
		for _,hand in {"keys","pad","touch"} do
			for _,v in {{1600,900},{1280,720},{844,390},{667,375}} do
				local _,q=opened(v[1],v[2],duel(fighter("Lion"),fighter("Mirage"),taught(p.id,1,bare)),hand)
				local where=p.id.." "..hand.." "..v[1]
				assert(#q.title.Text>5 and #q.why.Text>5 and not string.find(q.title.Text..q.why.Text,"[{}]"),where..": « "..q.title.Text.." / "..q.why.Text.." »")
				local ink=Gui.box(q.stroke)
				for _,t in {q.title,q.why} do
					local g=Gui.box(t)
					assert(g.x+g.w<=ink.x+ink.w-ink.h*.2 and g.x>ink.x+20,where..": « "..t.Text.." » leaves its stroke")
					assert(t.TextSize>=K.LEAST.read-.01,where..": too small, "..t.TextSize)
				end
				assert(ink.x>=0 and ink.x+ink.w<=v[1] and ink.y+ink.h<v[2]*.9,where..": the stroke leaves the window")
				if hand=="touch" then
					assert(q.sign.Visible and not q.key.cap.Visible)
					local name,slot=FirstMinute.asked(taught(p.id,1,bare).tutorial,2)
					local word=name and ((T.PLACE[name] and T.PLACE[name][5]) or T.EXTRAS[name][3]) or slot and "Chidori" or "Drag"
					assert(string.find(q.title.Text,word,1,true),where..": « "..q.title.Text.." » does not name « "..word.." »")
				else
					assert(q.key.cap.Visible and #q.key.text.Text>0 and not q.sign.Visible)
					local cap,words=Gui.box(q.key.cap),Gui.box(q.title);assert(words.x>=cap.x+cap.w+6,where..": the words are on the key")
				end
			end
		end
	end
	-- the key is the game's own
	local function key(id,hand) local _,q=opened(1600,900,duel(fighter("Lion"),fighter("Mirage"),taught(id,1,false)),hand);return q.key.text.Text end
	assert(key("strike","keys")==Controls.KeyLabel.Light and key("escape","keys")==Controls.KeyLabel.Dodge and key("grab","pad")==Controls.PadLabel.Grab and key("guard","pad")==Controls.PadLabel.Guard and key("move","pad")=="L stick" and key("signature","keys")=="2")
	-- its technique by its name, his sand for his kunai
	local _,q=opened(1600,900,duel(fighter("Lion"),fighter("Mirage"),taught("signature",1,false)),"keys");assert(q.title.Text=="Your chakra is ready: Chidori",q.title.Text)
	_,q=opened(1600,900,duel(fighter("Sand"),fighter("Mirage"),taught("tool",1,false,"Sand")),"keys");assert(q.title.Text=="Throw your sand, he's far",q.title.Text)
	_,q=opened(844,390,duel(fighter("Lion"),fighter("Mirage"),taught("tool",1,false)),"touch");assert(q.why.Text=="Your kunai lands where your fists don't",q.why.Text)
	for id,w in PlayTexts.Coach do assert(w.say and w.why and w.tap,id.." has no words for the new screen") end
	-- the longest name there is: its line shrinks, never past what is read, and stays on its stroke
	for _,v in {{1600,900,"keys"},{667,375,"touch"}} do
		local h=fighter("Lion");h.techniques[2].card="The Thousand Hands of the Mountain Wind"
		local _,p=opened(v[1],v[2],duel(h,fighter("Mirage"),taught("signature",1,false)),v[3])
		local ink,g=Gui.box(p.stroke),Gui.box(p.title)
		assert(p.title.TextSize>=K.LEAST.read and g.x+g.w<=ink.x+ink.w-10 and ink.x+ink.w<=v[1],"a long name: "..p.title.TextSize.." px, "..math.floor(g.x+g.w).." of "..math.floor(ink.x+ink.w))
	end
end)
test("what the sentences say is true: the guard stops a strike and a heavy, a throw goes through it, a blow holds him",function()
	local function meet(act,guards)
		local c,a,b=H.duel("Lion","Mirage")
		c:relocate(a,H.V.new(0,3,2));c:relocate(b,H.V.new(0,3,-2))
		local was=b.health
		if guards then b.guardHeld=true;c:request(b,"Guard") end
		for _=1,20 do H.step(c,.02) end
		c:request(a,act)
		for _=1,60 do if guards then b.guardHeld=true end;H.step(c,.02) end
		return c,a,b,was-b.health
	end
	for _,act in {"Attack","Heavy"} do
		local _,_,b,lost=meet(act,true);local _,_,_,whole=meet(act,false)
		assert((b.events.GuardHit or 0)>=1 and lost<whole*.4,act..": the guard let "..lost.." of "..whole.." through")
	end
	local _,a=meet("Grab",true);assert((a.events.GrabHit or 0)>=1,"a grab does not go through a guard")
	local c,x,y=H.duel("Lion","Mirage");c:relocate(x,H.V.new(0,3,2));c:relocate(y,H.V.new(0,3,-2))
	for i=1,150 do if i%8==0 then c:request(x,"Attack") end;H.step(c,.02);if (x.events and x.events.Hit or 0)>=3 then break end end
	assert((x.events.Hit or 0)>=3 and y.reaction~=nil,"three presses are not three blows that hold him")
end)
test("every step of the eight trainings: one key in its cap, the rest in words, none lost; a phone's button named",function()
	local count,caps=0,{}
	for kit,steps in plans do
		for i,step in steps do
			count+=1
			for _,hand in {"keys","pad","touch"} do
				local tut={index=i,total=#steps,title=step.title,key=step.key,pad=step.pad,id=step.id}
				local q=L.words(tut,hand)
				local where=kit.." "..step.id.." "..hand
				assert(#q.title>2 and not string.find(q.title,"%u%u%u%u"),where..": « "..q.title.." »")
				if hand=="touch" then
					local name=FirstMinute.asked(tut)
					assert(q.cap==nil and #q.why>3,where..": « "..q.why.." »")
					if name and name~="Ultimate" then assert(T.PLACE[name] or T.EXTRAS[name],where..": no button "..name) end
					assert(q.sign==nil or I.sign,where)
				else
					caps[tostring(q.cap)]=true
					-- (a cap holds a key, or keys held together: never a sentence)
					assert(q.cap==nil or #q.cap<=14,where..": the cap says « "..tostring(q.cap).." »")
					local raw=if hand=="pad" then step.pad else step.key
					for word in string.gmatch(raw,"[%w×○□△→↓]+") do
						local kept=string.find(string.lower((q.cap or "").." "..q.why),string.lower(word),1,true)
						assert(kept or string.find("hold then or x3 x4 x5 x2 2 3 direction stick l",string.lower(word),1,true),where..": « "..word.." » of « "..raw.." » is lost: « "..tostring(q.cap).." » « "..q.why.." »")
					end
				end
			end
		end
	end
	assert(count>8*20,"only "..count.." steps")
	for _,k in {"LMB","RMB","Q","V","SPACE","F","1","SHIFT","×","○","□"} do assert(caps[k],"no step is told with the key "..k) end
end)
test("how a key and its moment are told apart",function()
	for raw,want in {["Hold F"]={"F","Hold it"},["LMB x3"]={"LMB","Three times"},["Q as his blow lands"]={"Q","As his blow lands"},["2 hits, then RMB"]={"RMB","Two hits, then press it"},["Direction + Q"]={"Q","With a direction"},
		["WASD"]={"WASD",""},["ZQSD"]={"ZQSD",""},["1"]={"1",""},["L stick"]={"L stick",""},["Hold C + 1"]={"C + 1","Hold the first, press the last"},["Move into the wall, then SPACE"]={"SPACE","Move into the wall, then press it"},
		["Use your complete kit"]={"-","Use your complete kit"},["SHIFT twice"]={"SHIFT","Twice"},["T (low health)"]={"T","Low health"},["□ x3"]={"□","Three times"},["Hold L1"]={"L1","Hold it"},[""]={"-",""},
		["L1 + □"]={"L1 + □",""},["L1 + □, then □"]={"L1 + □","Then □"},["D-pad ↓ (low health)"]={"D-pad ↓","Low health"},["Hold L2 + R1 + □"]={"L2 + R1 + □","Hold the first two, press the last"},["Hold SHIFT + move"]={"SHIFT","Hold it and move"},
		["L stick + ○"]={"○","With a direction"},["Sprint at him, then LMB or RMB"]={"LMB / RMB","Sprint at him, then press one"},["L3, then move"]={"L3","Then move"},["R1 + × in the air"]={"R1 + ×","In the air"}} do
		local cap,how=L.split(raw);assert((cap or "-")==want[1] and how==want[2],"« "..raw.." » : « "..tostring(cap).." » « "..how.." »")
	end
	-- the same, for a thumb
	for _,q in {{"routeSide","Two hits, then press it","Two hits, then tap Dash"},{"wall","Move into the wall, then press it","Move into the wall, then tap Jump"},{"runStrike","Sprint at him, then press one","Sprint at him, then tap Strike"},
		{"evade","During his wind-up","Tap Dash during his wind-up"},{"guard","Hold it","Hold Guard"},{"string","Four times","Tap Strike four times"},{"heavy","","Tap Heavy"},{"awaken","Low health","Tap Awaken: low health"},
		{"jutsu3","","Tap Wire Trap","Wire Trap"},{"sealPage","Hold the first, press the last","Tap Seals, then its jutsu"},{"move","","Drag on the left of the screen"},{"win","Use your complete kit","Use your complete kit"}} do
		local says=L.tapped(q[1],q[2],q[4]);assert(says==q[3],q[1]..": « "..says.." »")
	end
	for word,is in {F=true,WASD=true,["R1"]=true,["LB"]=true,["×"]=true,["Q,"]=true,Use=false,Move=false,Hold=false,a=false} do assert(L.isKey(word)==is,word) end
end)

-- ------------------------------------------------------------------ what moves, what goes
test("what is counted fills the stroke, a line done fills it whole and lights its stone, the next one starts anew",function()
	local h,b=fighter("Lion",{techniques={}}),fighter("Mirage")
	local function state(id,known,got,done) local d=duel(h,b,taught(id,known,true));if d.tutorial then d.tutorial.got=got;d.tutorial.done=done end;return d end
	local fight,q=opened(1600,900,state("strike",1,0),"keys")
	assert(not q.fill.Visible,"something is counted before a blow")
	local whole=Gui.box(q.stroke).w
	fight:draw(state("strike",1,1),h,b,false);run(.8)
	assert(math.abs(Gui.box(q.fill).w-whole/3)<3 and q.fill.ImageRectSize.X<q.stroke.ImageRectSize.X or q.fill.ImageRectSize.X<=241,"one blow of three fills "..Gui.box(q.fill).w.." of "..whole)
	assert(math.abs(q.fill.ImageRectSize.X-240)<2,"its ink is pressed, not cut: "..q.fill.ImageRectSize.X)
	fight:draw(state("strike",2,3,true),h,b,false);run(.8)
	assert(math.abs(Gui.box(q.fill).w-whole)<3 and q.stones[2].BackgroundTransparency==0 and q.stones[3].BackgroundTransparency>0,"done, it is not full")
	assert(q.title.Text=="Hit him three times, he's open","its words are gone before it is")
	fight:draw(state("grab",2),h,b,false);run(.05)
	assert(q.title.Text=="Grab him, he's behind his guard" and q.part<.05,"the next one starts full")
	-- one that is not counted fills at once, when it is done
	run(.5);assert(not q.fill.Visible);fight:draw(state("grab",3,nil,true),h,b,false);run(.8);assert(q.fill.Visible and math.abs(Gui.box(q.fill).w-whole)<3,"done, nothing says it")
end)
test("between two lines: the sentence is gone, the stones stay; he knows how to fight: nothing is left",function()
	local h,b=fighter("Lion",{techniques={}}),fighter("Mirage")
	local fight,q=opened(1600,900,duel(h,b,taught("guard",1,true)),"keys")
	fight:draw(duel(h,b,taught(nil,2,true)),h,b,false);run(L.TIME.go+.05)
	assert(not q.box.Visible and q.row.Visible and q.stones[2].BackgroundTransparency==0 and q.skip.word.Visible,"between two lines")
	fight:draw(duel(h,b,{first="duel",bare=true}),h,b,false);run(.1)
	assert(not q.row.Visible and not q.skip.word.Visible and not q.skip.key.cap.Visible)
	-- a match he watches, a fight that is over: none
	fight:draw(duel(h,b,taught("guard",1,true,"Lion",{spectate=true})),h,b,false);run(.3);assert(not q.box.Visible and not q.row.Visible)
	fight:draw(duel(h,b,taught("guard",1,true,"Lion",{phase="Result"})),h,b,false);run(.3);assert(not q.box.Visible)
end)
test("P says it, once, while it is offered; not in a training, not while he writes",function()
	local h,b=fighter("Lion",{techniques={}}),fighter("Mirage")
	local fight=opened(1600,900,duel(h,b,taught("guard",1,true)),"keys")
	local function press(k,processed) table.clear(sent);inputs.InputBegan:Fire({KeyCode=E.KeyCode[k]},processed==true);return table.concat(sent," ") end
	assert(press("P",true)=="","a letter he writes in the chat is taken for an answer")
	assert(press("O")=="" and press("P")=="TutorialSkip","P: "..table.concat(sent," "))
	assert(press("P")=="","twice")
	fight:draw(duel(h,b,taught("guard",1,true)),h,b,false);assert(press("P")=="TutorialSkip")
	fight:draw(duel(h,b,{tutorial={id="grab",title="Grab, then throw",key="V, then LMB",pad="R2, then □",index=3,total=22}}),h,b,false);run(.3)
	assert(press("P")=="","a training is left with P")
	assert(fight.lesson.skip.word.Text=="Next step, hold to leave" and fight.lesson.skip.key.text.Text=="Backspace")
	fight:draw(duel(h,b),h,b,false);assert(press("P")=="" and not fight.lesson.skip.word.Visible)
end)
test("« I know how to fight » leaves the corner to his technique, and stands after « Controls »",function()
	local h,b=fighter("Lion"),fighter("Mirage")
	local fight,q=opened(1600,900,duel(h,b,taught("signature",4,false)),"keys",{false,true})
	local help,key,word,seal=Gui.box(fight.help.word),Gui.box(q.skip.key.cap),Gui.box(q.skip.word),Gui.box(fight.seals[2].box)
	assert(fight.help.word.Visible and key.x>=help.x+help.w+20 and word.x>key.x+key.w and word.x+word.w<800 and seal.x>1200,"it is at "..key.x)
	-- and that technique is lit
	assert(fight.seals[2].full.ImageColor3==C.ivory and fight.seals[2].sign.ImageColor3==C.ink)
	fight:draw(duel(h,b,taught("guard",4,false)),h,b,false)
	assert(fight.seals[2].full.ImageColor3==C.indigo and fight.seals[2].sign.ImageColor3==C.ivory)
end)
test("a training of twenty steps: a stroke that fills, and where he is in words; its stones when they are few",function()
	local h,b=fighter("Lion"),fighter("Mirage")
	local _,q=opened(1600,900,duel(h,b,{tutorial={id="wall",title="Run up the wall, then rebound",key="Move into the wall, then SPACE",pad="Push into the wall, then ×",index=6,total=22}}),"keys",{true,true,true,true})
	assert(q.barWords.Visible and q.barWords.Text=="6 of 22" and not (q.stones[1] and q.stones[1].Visible))
	assert(q.key.text.Text=="SPACE" and q.why.Text=="Move into the wall, then press it")
	local _,p=opened(1600,900,duel(h,b,{tutorial={id="grab",title="Grab, then throw",key="V, then LMB",pad="R2, then □",index=2,total=6}}),"keys")
	assert(not p.barWords.Visible and p.stones[6].Visible and p.stones[1].BackgroundTransparency==0 and p.stones[2].BackgroundTransparency>0)
	-- from one to the other, in the same screen
	p:read(duel(h,b,{tutorial={id="grab",title="Grab, then throw",key="V, then LMB",pad="R2, then □",index=9,total=22}}),"keys")
	assert(p.barWords.Visible);for _,g in p.stones do assert(not g.Visible,"a stone stays under the stroke") end
	p:read(duel(h,b,{tutorial={id="grab",title="Grab, then throw",key="V, then LMB",pad="R2, then □",index=1,total=4}}),"keys")
	assert(not p.barWords.Visible and p.stones[4].Visible and not p.stones[5].Visible)
end)
test("it comes and goes in a moment, at once when he asked for a calm screen",function()
	local h,b=fighter("Lion",{techniques={}}),fighter("Mirage")
	local ui=screen(1600,900);local fight=F.new(ui);fight:turn(true)
	local d=duel(h,b,taught("guard",1,true))
	fight:draw(d,h,b,false);run(.05);local q=fight.lesson
	assert(q.box.Visible and q.title.TextTransparency>.1 and q.title.TextTransparency<1,"it does not come little by little: "..q.title.TextTransparency)
	run(L.TIME.come);for i=1,5 do assert(q.title.TextTransparency==0,"there, it does not stay still: "..q.title.TextTransparency);run(1/60) end
	calm=true
	fight:draw(duel(h,b,taught(nil,1,true)),h,b,false);run(.02);assert(not q.box.Visible)
	fight:draw(d,h,b,false);run(.02);assert(q.box.Visible and q.title.TextTransparency==0)
	calm=false
end)
test("the card before it is away with its shadow, and back with F3",function()
	local h,b=fighter("Lion",{techniques={}}),fighter("Mirage")
	local fight,_,ui=opened(1600,900,duel(h,b,taught("guard",1,true)),"keys")
	assert(ui.coach.Parent==fight.attic and ui.coachShadow[1].f.Parent==fight.attic and ui.coachShadow[2].f.Parent==fight.attic)
	fight:turn(false);assert(ui.coach.Parent==ui.hud and ui.coachShadow[2].f.Parent==ui.hud and not fight.root.Visible)
	assert(string.find(fs.readFile("src/Client/UI.luau"),"self.coachShadow=shadow(coach)",1,true),"UI does not keep the card's shadow")
end)

-- ------------------------------------------------------------------ a phone's buttons
local function phone(w,h,look)
	Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h)
	H.cached["Client/UI"].fightHud=function() return if look then F else nil end
	return Touch.new({touch=true},function(a) table.insert(sent,a) end,function() end,function() end,{locked=false,look=roblox.Vector2.zero})
end
test("what the coach asks for is on the phone when he asks, in the look before too, and stays for that fight",function()
	for _,look in {false,true} do
		for _,bare in {true,false} do
			local t=phone(844,390,look)
			local h,b=fighter("Lion",{techniques=if bare then {} else nil}),fighter("Mirage")
			t:render(duel(h,b,taught("move",0,bare)))
			local which=(if look then "new" else "before")..(if bare then ", bare hands" else "")
			assert(not t.buttons.Grab.Visible and not t.buttons.Tool.Visible and not t.buttons.Substitute.Visible,which..": too many at first")
			assert(t.buttons.Lock.Visible==bare or not t.extras.Visible,which)
			for _,p in Coach.Prompts do
				if bare and (p.id=="tool" or p.id=="signature") then continue end
				local d=duel(h,b,taught(p.id,1,bare));t:render(d)
				local name,slot=FirstMinute.asked(d.tutorial,d.firstSlot)
				if name then assert(t.buttons[name].Visible and (t.buttons[name].Parent~=t.extras or t.extras.Visible),which..": « "..p.id.." » without its button") end
				if slot then assert(t.jutsu[slot].Visible,which..": no technique "..slot) end
				assert(name or slot or p.id=="move",p.id.." asks for nothing")
			end
			t:render(duel(h,b,taught(nil,5,bare)));assert(t.buttons.Grab.Visible,which..": taken back")
			if not bare then assert(not t.buttons.Lock.Visible and not t.buttons.Chakra.Visible and not t.buttons.Arm.Visible,which..": the whole group came with it") end
			-- another fight: from the start; an ordinary one: all of them
			local again=duel(h,b,taught("move",0,bare));again.epoch=2;t:render(again);assert(not t.buttons.Grab.Visible)
			local free=duel(fighter("Lion"),b);free.epoch=3;t:render(free)
			for _,n in {"Grab","Tool","Substitute","Lock","Chakra","Arm"} do assert(t.buttons[n].Visible,which..": no "..n.." in his next fight") end
		end
	end
end)
test("each button it can light stays on the screen, whole, and off the one beside it; one line under each",function()
	for _,v in {{667,375},{844,390},{926,428},{1180,820}} do
		for _,id in {"strike","heavy","guard","dodge","jump","substitute","grab","tool","lock","sealPage","move"} do
			local t=phone(v[1],v[2],true)
			local h=fighter("Sand",{ultimate=0,sealReady={}})
			local tut={id=if id=="substitute" then "sub" else id,index=2,total=9,title="x",key="Q",pad="○"}
			local keep=FirstMinute.Button.sub;if id=="substitute" then FirstMinute.Button.sub="Substitute" end
			t:render(duel(h,fighter("Mirage"),{tutorial=tut}));run(.6)
			local name=FirstMinute.asked(tut);FirstMinute.Button.sub=keep
			local where=id.." "..v[1]
			if name then
				local s=t.skin.seals[name];local g=Gui.box(s.disc)
				assert(s.disc.ImageColor3==C.ivory and g.x>=0 and g.x+g.w<=v[1] and g.y+g.h<=v[2] and g.y>=0,where..": out of the window")
				local w=Gui.box(s.word);assert(s.word.Visible and w.y+w.h<=v[2]+1,where..": its word is cut, "..(w.y+w.h).." of "..v[2])
				for other,o in t.skin.seals do
					if other~=name and o.box.Visible then
						local a=Gui.box(o.disc)
						local d=math.sqrt((g.x+g.w/2-a.x-a.w/2)^2+(g.y+g.h/2-a.y-a.h/2)^2)
						assert(d>=(g.w+a.w)/2-8*T.fit(roblox.Vector2.new(v[1],v[2])),where..": it covers "..other..", "..math.floor((g.w+a.w)/2-d).." px")
						assert(o.disc.ImageTransparency>.4 and o.scale.Scale==1,where..": "..other.." does not step back")
					end
				end
			else assert(t.skin.stick[1].ImageColor3==C.ivory and t.skin.stick[2].ImageColor3==C.ink,"the stick is not lit") end
		end
	end
end)
test("a technique it speaks of is lit where it is; it gives under his thumb and comes back lit",function()
	local t=phone(844,390,true)
	local h,b=fighter("Lion"),fighter("Mirage")
	local d=duel(h,b,taught("signature",4,false));t:render(d);run(.5)
	local q=t.skin.jutsu[2]
	assert(q.full.ImageColor3==C.ivory and q.sign.ImageColor3==C.ink and q.scale.Scale>1.1 and Gui.box(t.jutsu[2]).w>=68)
	local io={UserInputType=E.UserInputType.Touch}
	t.jutsu[2].InputBegan:Fire(io);run(.3);local down=q.scale.Scale;t.jutsu[2].InputEnded:Fire(io);run(.5)
	assert(down<q.scale.Scale-.05 and down>1.05 and q.scale.Scale>1.1,"under his thumb "..down..", then "..q.scale.Scale)
	t:render(duel(h,b,taught(nil,5,false)));run(.6);assert(q.full.ImageColor3==C.indigo and math.abs(q.scale.Scale-1)<.002 and Gui.box(t.jutsu[2]).w==56)
end)
test("under a finger one tap says he knows how to fight; a training's passes one step, held it leaves",function()
	for _,look in {false,true} do
		local t=phone(844,390,look)
		local h,b=fighter("Lion",{techniques={}}),fighter("Mirage")
		local io={UserInputType=E.UserInputType.Touch}
		local function tap() table.clear(sent);t.skipButton.InputBegan:Fire(io);t.skipButton.InputEnded:Fire(io);return table.concat(sent," ") end
		t:render(duel(h,b,taught("guard",1,true)));assert(t.skipButton.Visible and tap()=="TutorialSkip","in his first fight: "..table.concat(sent," "))
		if look then assert(t.skin.skipWord.Text=="I know how to fight") else assert(t.skipButton.Text=="SKIP TIPS") end
		t:render(duel(h,b,taught(nil,1,true)));assert(t.skipButton.Visible,"gone between two lines")
		t:render(duel(h,b,{tutorial={id="grab",title="Grab",key="V",pad="R2",index=2,total=9}}));assert(tap()=="TutorialStep","a training: "..table.concat(sent," "))
		if look then assert(t.skin.skipWord.Text=="Skip step") else assert(t.skipButton.Text=="SKIP STEP") end
		t:render(duel(h,b));assert(not t.skipButton.Visible)
	end
end)
test("in the street, his four techniques and what he is shown there, in the same letters (the DESIGN's question of 23 h)",function()
	H.load("Shared/Config").UI4=true;K.draws=function() return true end
	local function hex(c) return "#"..string.upper(c:ToHex()) end
	local clock,watch=os.clock()+100,H.envBase.os
	H.envBase.os=setmetatable({clock=function() return clock end},{__index=watch or os})
	local Street=H.load("Client/InkStreet")
	-- each move he is shown: its key alone in the cap, one sentence; under a finger the sentence alone
	local says={}
	for _,step in Street.LESSON do
		for _,hand in {"keys","pad","touch"} do
			local key=if hand=="touch" then step.touch or "TAP" elseif hand=="pad" then step.pad else step.key
			local cap,line=Street.told(step,hand=="touch",key,F.plain)
			says[step.id.." "..hand]=(cap or "-").." | "..line
			assert(not string.find(line,"%u%u"),line)
		end
	end
	for k,v in {["Light keys"]="CLICK | Strike",["Flip keys"]="SPACE | Twice to flip in the air",["Leap keys"]="SPACE | Hold it to leap to a roof",["Charge keys"]="Z | Hold it to gather chakra",["Dodge pad"]="○ | Dash",["Flip pad"]="× | Twice to flip in the air",
		["Leap pad"]="× | Hold it to leap to a roof",["Light touch"]="- | Tap to strike",["Leap touch"]="- | Hold jump to leap to a roof",["Tech touch"]="- | A seal: your jutsu",["Charge touch"]="- | Hold chakra to fill your line"} do assert(says[k]==v,k..": « "..tostring(says[k]).." »") end
	Gui.view={X=1600,Y=900}
	local root=box(Gui.new("ScreenGui"),"Root");root.Size=roblox.UDim2.fromScale(1,1)
	me.GetAttribute=function(_,k) return if k=="NinjaStreetChakra" or k=="NinjaStreetChakraMax" then 100 else nil end
	local techs={};for i,x in Fighters.Lion.Techniques do if i<5 then techs[i]={id=x.Id,name=x.Name,cost=x.Cost,left=if i==3 then 4.2 else 0,gap=8,paid=true,ready=i~=3} end end
	local s=Street.new(root,function() return {techs=function() return techs end,done={Light=true,Flip=true,Tech=true,Dodge=true},move={}} end)
	s:place(roblox.Vector2.new(1600,900),false,nil,1);s:setWalking(true)
	for _=1,30 do s:step() end
	assert(s.root.Visible and s.lessonBox.Visible and s.lessonKey.Text=="SPACE" and s.lessonWord.Text=="Hold it to leap to a roof")
	for i=1,4 do
		local k=s.seals[i].key
		assert(k.Text==tostring(i) and k.BackgroundTransparency==0 and k.BackgroundColor3==C.ivory and k.TextColor3==C.ink and string.find(tostring(k.FontFace.Family),"12187365364"),"the key "..i.." is in the old letters")
		assert(not s.seals[i].word.Visible and s.seals[i].holder.Visible)
	end
	-- (27/12, the DESIGN's run: « boutons blancs d'avant mêlés aux boutons encrés ») the duel's own seals: blue ink and an ivory
	-- sign, the ink that fills it again and the seconds left, a padlock; nothing of the old disc
	for i=1,4 do
		local q=s.seals[i].q
		assert(q and q.box.Visible and q.sign.Name==F.sign(techs[i].id) and hex(q.sign.ImageColor3)==hex(C.ivory),"nothing says what "..techs[i].id.." is")
		for _,g in s.seals[i].holder:GetChildren() do if g:IsA("GuiObject") and g~=q.box and g~=s.seals[i].key then assert(not g.Visible,"the old "..g.Name.." is under it") end end
	end
	assert(s.seals[1].q.full.Visible and hex(s.seals[1].q.full.ImageColor3)==hex(C.indigo) and s.seals[1].q.sign.ImageTransparency==0 and s.seals[1].q.left.Text=="")
	assert(not s.seals[3].q.full.Visible and s.seals[3].q.left.Text=="5" and math.abs(s.seals[3].q.part.Size.Y.Scale-(1-4.2/8))<1e-6)
	techs[4].paid=false;techs[4].ready=false;techs[2]={id=techs[2].id,name=techs[2].name,left=0,paid=true,ready=false,locked=true};s:step()
	assert(s.seals[4].q.sign.ImageTransparency>.3 and not s.seals[4].q.lock.Visible,"no chakra for it, and it looks ready")
	assert(s.seals[2].q.lock.Visible and s.seals[2].q.sign.ImageTransparency>.6,"not learned, and no padlock")
	-- back: the seal steps forward, then it is still
	techs[3].left=0;techs[3].ready=true;s:step();assert(s.seals[3].q.pop.x>.05 and s.seals[3].q.full.Visible);for _=1,90 do clock+=1/60;s:step() end;assert(math.abs(s.seals[3].q.scale.Scale-1)<.01,"it stays large: "..s.seals[3].q.scale.Scale)
	-- under a finger: the same, a thumb finds each; no ring round the strike, the dash and the guard, but round the one he holds
	local fight={charging=false,techs=function() return techs end,done={},move={}}
	local p=Street.new(root,function() return fight end);p:place(roblox.Vector2.new(844,390),true,{x=674,y=280,w=70,h=70},1);p:setWalking(true);for _=1,3 do p:step() end
	for i=1,4 do assert(p.seals[i].button.Visible and p.seals[i].button.AbsoluteSize.X>=K.LEAST.touch-.5 and not p.seals[i].key.Visible and p.seals[i].q.box.Size.X.Offset==p.seals[i].holder.Size.X.Offset,"the seal "..i.." under a thumb: "..p.seals[i].button.AbsoluteSize.X) end
	local function ring(q) return if q.ring:IsA("ImageLabel") then q.ring.ImageTransparency else q.ring:FindFirstChildOfClass("UIStroke").Transparency end
	for name,m in p.moveSeals do assert(ring(m)==1,"a white ring round "..name) end
	assert(ring(p.chargeSeal)==1);fight.charging=true;p:step();assert(ring(p.chargeSeal)==0)
	s:say("NOT ENOUGH CHAKRA","Gather it: hold Z",5);s:step()
	assert(s.note.Visible and s.noteTitle.Text=="Not enough chakra" and not s.lessonBox.Visible and string.find(tostring(s.noteText.FontFace.Family),"12187365364"))
	H.envBase.os=watch
end)
print(string.format("NinjaDuel the lesson of the first fight (DESIGN V8): %d PASS (headless; the look is a Studio check)",passed))
