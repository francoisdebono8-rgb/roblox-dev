-- (DEV 27/12, the DESIGN's V8) The controls (Client/ControlsInk, held by Client/ControlsSheet): made for real on stand-in screen
-- objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: commandes and its phone); then its rules: every
-- key it tells is the game's, every string is there, what each hand sees, the keys, a pad, a finger, every window, what is behind
-- the switch.
-- How it looks: tools/ui/dessine.py commandes@1600x900, @844x390t (ND_UI_MOT=strings, ND_UI_MANETTE), and Studio.
local H=require("./Harness")
local Gui=require("../tools/ui/gui")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local roblox=require("@lune/roblox")
Gui.metrics=serde.decode("json",fs.readFile("tools/ui/inter.json"))
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local env=H.envBase
local Enum=env.Enum
env.Instance={new=Gui.new}
for _,k in {"UDim2","UDim","Vector2","Font","ColorSequence","ColorSequenceKeypoint","NumberSequence","NumberSequenceKeypoint","NumberRange","Rect"} do env[k]=roblox[k] end
-- (Lune's own lookAt turns its back to what it looks at)
local function lookAt(eye,at)
	local back=(eye-at).Unit
	local right=roblox.Vector3.new(0,1,0):Cross(back).Unit
	return roblox.CFrame.fromMatrix(eye,right,back:Cross(right),back)
end
env.CFrame=setmetatable({lookAt=lookAt},{__index=roblox.CFrame})
local warned={}
env.warn=function(...) table.insert(warned,table.concat({...}," ")) end
local clock=100
env.os=setmetatable({clock=function() return clock end},{__index=env.os or os})
local frames,keys,moves,ends={},{},{},{}
local before=env.game
local screens=Gui.new("PlayerGui")
local focus={}
local lighting=Gui.new("Frame")
local bar=0
local store=setmetatable({FindFirstChild=function() return nil end},{__index=before:GetService("ReplicatedStorage")})
local last={Name="Keyboard"}
local lens=Gui.new("Camera");env.workspace.CurrentCamera=lens
local V3,CF=roblox.Vector3.new,roblox.CFrame
local function person()
	local m=Gui.new("Model");m.Name="ForgeStudio"
	local function part(name,size,at) local p=Gui.new("Part",m);p.Name=name;p.Size=V3(table.unpack(size));p.CFrame=CF.new(table.unpack(at)) return p end
	part("HumanoidRootPart",{2,2,1},{0,0,0});part("Head",{1.2,1.2,1.2},{0,1.6,0});part("LeftFoot",{1,.3,1},{-.5,-2.85,0});part("RightFoot",{1,.3,1},{.5,-2.85,0})
	return m
end
local me=person()
local decal=Gui.new("Decal",me:FindFirstChild("Head"));decal.Name="face";decal.Transparency=0
local attributes={}
local player={DisplayName="ForgeStudio",UserId=1,Character=me,WaitForChild=function() return screens end,GetAttribute=function(_,k) return attributes[k] end,SetAttribute=function(_,k,v) attributes[k]=v end}
local function signal(list) return {Connect=function(_,fn) table.insert(list,fn);return {Disconnect=function() end} end} end
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player,GetPlayers=function() return {} end} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped=signal(frames)} end
	if name=="UserInputService" then return {GamepadEnabled=true,TouchEnabled=false,InputBegan=signal(keys),InputChanged=signal(moves),InputEnded=signal(ends),GetLastInputType=function() return last end} end
	if name=="Lighting" then return lighting end
	if name=="ReplicatedStorage" then return store end
	if name=="GuiService" then return setmetatable({TopbarInset=setmetatable({},{__index=function(_,k) return if k=="Min" then {X=bar,Y=0} else {X=1600,Y=58} end})},{__index=focus,__newindex=focus}) end
	if name=="AssetService" then return {CreateEditableImage=function(_,o) return {Size=o.Size,WritePixelsBuffer=function() end,Destroy=function() end} end} end
	if name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Config=H.load("Shared/Config")
local K=H.load("Client/PageKit")
local Sheet=H.load("Client/ControlsSheet")
local P=H.load("Client/ControlsInk")
local W=H.load("Client/ControlsKeys")
local T=H.load("Client/ControlsThumbs")
local Touch=H.load("Client/FightTouch")
local F=H.load("Client/FightHud")
local UI=H.load("Client/UI")
local Controls=H.load("Shared/Controls")
local Graphs=H.load("Shared/MoveGraphs")
local Fighters=H.load("Shared/Fighters")
local KITS=H.load("Shared/Masters").Kits
Config.UI4=true
local sounds={};K.sound=function(what) table.insert(sounds,what) end
local function window(w,h) Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function input(code) return {KeyCode=Enum.KeyCode[code],UserInputType=Enum.UserInputType.Keyboard,Position=V3(0,0,0)} end
local function press(code,typed) H.frame();for _,fn in keys do fn(input(code),typed==true) end end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local function open(w,h,what,kit)
	for _,l in {frames,keys,moves,ends,sounds} do table.clear(l) end
	hand(what or (if h<560 then "touch" else "keys"))
	local got={closed=0}
	local sheet
	sheet=Sheet.new(UI.kit,window(w,h),{close=function() got.closed+=1;sheet:hide() end})
	sheet:show(what or "keys",kit or "Lion",Fighters[kit or "Lion"],Graphs[kit or "Lion"])
	run(1.5)
	return sheet.page,sheet,got
end
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function seen(o,root) while o and o~=root do if o.Visible==false then return false end;o=o.Parent end return true end
local function text(t)
	local x=t.AbsolutePosition.X
	if t.TextXAlignment==Enum.TextXAlignment.Center then x+=(t.AbsoluteSize.X-t.TextBounds.X)/2 end
	return {x=x,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y}
end
local function said(p) local out={};for _,o in p.root:GetDescendants() do if o:IsA("TextLabel") and o.Text~="" and o.TextTransparency<.6 and seen(o,p.root) then table.insert(out,o) end end return out end
local function find(p,words) for _,o in said(p) do if o.Text==words then return o end end return nil end
local function centre(o) local b=Gui.box(o);return b.x+b.w/2,b.y+b.h/2 end

-- ------------------------------------------------------------------ the mock-ups
test("the computer's: every word, key and stroke where it is drawn; the strings lower, under the fifth line",function()
	local p=open(1600,900)
	local low=W.WIDE.lower
	local n,k=0,0
	local caps={}
	for _,q in p.part.cols do for _,s in q.rows do table.insert(caps,s.key.cap) end end
	for _,q in p.part.strings do for _,c in q.keys do if c.cap.Visible then table.insert(caps,c.cap) end end end
	for _,c in {p.backKey.cap,p.otherKey.cap} do table.insert(caps,c) end
	for _,l in measures.commandes.calques do
		local down=if l.y>560 and l.y<830 then low else 0
		if l.genre=="text" then
			local want=if l.mots=="Grab and throw" then "Grab and throw, or break his" else l.mots
			local best,far=nil,math.huge
			for _,o in said(p) do if o.Text==want then local b=text(o);local d=math.sqrt(math.min(math.abs(b.x-l.x),math.abs(b.x+b.w/2-l.x-l.l/2))^2+(b.y+b.h/2-l.y-l.h/2-down)^2);if d<far then best,far=o,d end end end
			assert(best,"it does not say « "..want.." »");assert(far<=3.6,string.format("« %s » is %.1f px away",want,far))
			if #l.mots>1 then assert(math.abs(best.TextSize-l.corps*F.EM)<=1.1 and hex(best.TextColor3)==l.couleur,want.." is "..best.TextSize.." "..hex(best.TextColor3)) end
			n+=1
		elseif l.calque=="touche" then
			local best,far=nil,math.huge
			for _,c in caps do local b=Gui.box(c);local d=math.abs(b.x-l.x)+math.abs(b.y-l.y-down)+math.abs(b.w-l.l)+math.abs(b.h-l.h);if d<far then best,far=c,d end end
			assert(far<=4,string.format("the key at %d %d is %.1f px away",l.x,l.y,far));assert(hex(best.BackgroundColor3)==l.couleur);k+=1
		elseif l.calque=="trait" then
			local best=math.huge
			for _,o in {p.part.cols[1].line,p.part.cols[2].line,p.part.cols[3].line,p.part.cols[4].line,p.part.under} do local b=Gui.box(o);best=math.min(best,math.abs(b.x-l.x)+math.abs(b.y-l.y-down)+math.abs(b.w-l.l)*.4) end
			assert(best<=6,"a stroke is "..best.." px away")
		end
	end
	assert(n==55 and k==28,n.." words, "..k.." keys")
	assert(p.gui.Enabled and p.gui.DisplayOrder>60 and p.gui.DisplayOrder<92 and math.abs(p.ground.BackgroundTransparency)<.02 and p.ridges.ImageTransparency<.76,"the night is not over what is behind")
end)
test("the phone's: his buttons where they are in a duel, a thread from each word to its own",function()
	local p=open(844,390)
	assert(p.tab=="thumbs" and p.part.mine.Visible and not p.part.listed.Visible)
	local names={["sceau strike"]="Attack",["sceau jump"]="Jump",["sceau dash"]="Dodge",["sceau guard"]="Guard",["sceau sub"]="Substitute",["l'ultime"]="Ultimate"}
	local k,n=0,0
	local rows=measures["commandes-telephone"].calques
	for _,l in rows do
		local name=names[l.calque]
		if name then local x,y=centre(p.part.seals[name].box);local b=Gui.box(p.part.seals[name].box);assert(math.abs(x-l.x-l.l/2)<=1 and math.abs(y-l.y-l.h/2)<=1 and math.abs(b.w-l.l)<=1,name.." is not where his thumb is");k+=1
		elseif l.calque=="technique" then
			local best=9;for i=1,4 do local x,y=centre(p.part.seals["Jutsu"..i].box);best=math.min(best,math.abs(x-l.x-l.l/2)+math.abs(y-l.y-l.h/2)) end;assert(best<=2,"a technique is not where it is");k+=1
		elseif l.genre=="text" then
			local o=find(p,l.mots);assert(o,"it does not say « "..l.mots.." »")
			local b=text(o);local x=if o.AnchorPoint.X==1 then b.x else b.x
			if table.find({"Strike","Jump","Swap out, when hit","Dash, dodge","Your four techniques","Your thumbs, where they already are"},l.mots) then assert(math.abs(x-l.x)<=3 and math.abs(b.y+b.h/2-l.y-l.h/2)<=5,string.format("« %s » at %.1f %.1f, not %.1f %.1f",l.mots,x,b.y,l.x,l.y)) end
			n+=1
		end
	end
	assert(k==10 and n==11,k.." buttons, "..n.." words")
	assert(hex(p.part.seals.Ultimate.disc.ImageColor3)=="#F3EAD8" and hex(p.part.seals.Ultimate.sign.ImageColor3)=="#17181C" and hex(p.part.seals.Jutsu2.disc.ImageColor3)=="#2E427E")
	-- (what his thumbs do with no button: beside the left one here, under the title where there is no room)
	local ring=Gui.box(p.part.ring);assert(text(p.part.look[1]).x>ring.x+ring.w and p.part.look[1].AbsolutePosition.Y>250)
	assert(math.abs(p.ground.BackgroundTransparency-(1-P.VEIL))<.02 and p.ridges.ImageTransparency>.98,"what he was doing is not seen under it")
	-- the threads: from the words, to the button (its edge, or inside)
	for i,q in p.part.says do
		local first,final=q.thread[1],q.thread[#q.thread]
		local b=text(q.word);local fx,fy=centre(first);fx-=first.AbsoluteSize.X/2
		assert(fx>b.x+b.w and fx<b.x+b.w+12 and math.abs(fy-(b.y+b.h/2))<8,q.of..": its thread does not leave from its words ("..fx-(b.x+b.w).." "..fy-(b.y+b.h/2)..")")
		local s=p.part.seals[if q.of=="Jutsu" then "Jutsu1" else q.of]
		local x,y=centre(s.box);local ex,ey=centre(final);do local r,half=math.rad(final.Rotation),final.AbsoluteSize.X/2;ex+=math.cos(r)*half;ey+=math.sin(r)*half end;local d=math.sqrt((ex-x)^2+(ey-y)^2)-Gui.box(s.box).w/2 -- (to its edge)
		assert(d<10,q.of..": its thread ends "..d.." px from it")
		for name,o in p.part.seals do if o~=s and not string.find(name,"^Jutsu") then local ox,oy=centre(o.box);assert(math.sqrt((ex-ox)^2+(ey-oy)^2)-Gui.box(o.box).w/2>d,q.of..": its thread ends at "..name) end end
	end
end)

-- ------------------------------------------------------------------ what it tells
test("every key it tells is the one the game hears; nothing the sheet before told is lost; his own keyboard, his own pad",function()
	local KEYS={Walk="WASD",["Run, held"]="Sprint",["Lock on him, one tap"]="Lock",["Swap out, when hit"]="Substitute"}
	local Real=Controls.Keyboard
	assert(Real.Substitute==Enum.KeyCode.X and Controls.Gamepad.Substitute==Enum.KeyCode.DPadRight and Real.Lock==Enum.KeyCode.LeftShift and Real.WallDetach==Enum.KeyCode.C and Controls.Gamepad.Lock==Enum.KeyCode.ButtonR3 and Controls.Gamepad.Sprint==Enum.KeyCode.ButtonL3)
	local byKey={Light="Click",Heavy="R click",Jump="Space"}
	for _,g in Sheet.PAGE do assert(#g[2]==5,g[1].." has "..#g[2].." lines");for _,r in g[2] do if r.act then
		local code=Real[r.act];assert(code,r.act.." is no key of his")
		local cap=Sheet.capOf(r.act,"keys");assert(cap==(byKey[r.act] or code.Name),r.act.." is told "..cap..", it is "..code.Name)
	else assert(r.keys and r.pad and KEYS[r[1]] or g[1]=="Powers",tostring(r[1])) end end end
	local told={};for _,g in Sheet.PAGE do for _,r in g[2] do if r.act then told[r.act]=true end end end
	for _,x in {"Lock","Substitute"} do told[x]=true end
	for _,g in Sheet.GROUPS do for _,r in g[2] do if r.act then assert(told[r.act],"the page forgets "..r.act) end end end
	for _,device in {"keys","pad"} do for _,g in Sheet.verbs(device) do for _,r in g.rows do assert(r.key~="" and #r.say>=1 and r.say[1]~="",g.title) end end end
	-- a French keyboard: once, not twice (his Z is the W's place: « walk » is Z Q S D, the chakra W)
	local kept=table.clone(Controls.KeyLabel);local help,grammar=Controls.Help,Controls.Grammar
	local french={W="Z",A="Q",Q="A",Z="W"};assert(Controls.useLayout(function(c) return french[c.Name] or c.Name end))
	local at={};for _,g in Sheet.verbs("keys") do for _,r in g.rows do at[r.say[1]]=r.key end end
	assert(at.Walk=="Z Q S D" and at.Dodge=="A" and at["Chakra, held"]=="W" and at["Swap out, when hit"]=="X" and at["Hand seals, held"]=="C + 1 2 3 4" and at.Strike=="Click",at.Walk.." "..at.Dodge.." "..at["Chakra, held"])
	Controls.layout=nil;for k,v in kept do Controls.KeyLabel[k]=v end;Controls.Help,Controls.Grammar=help,grammar
	-- an Xbox's pad
	assert(Controls.usePad(function() return "ButtonA" end)=="xbox")
	at={};for _,g in Sheet.verbs("pad") do for _,r in g.rows do at[r.say[1]]=r.key end end
	local style=at.Strike.." "..at.Jump.." "..at["Guard, held"].." "..at["Your techniques"].." "..at["Hand seals, held"].." "..at["Grab, or break his"]
	assert(Controls.usePad(function() return "ButtonCross" end)=="ps");assert(style=="X A LB RB + X Y B A LT + RB LB + X",style)
	-- every string of every fighter, press after press
	for _,kit in KITS do
		local before,now=Sheet.combos(Graphs[kit],"keys"),Sheet.strings(Graphs[kit]);assert(#before==#now and #now>=4,kit..": "..#before.." strings, "..#now.." shown")
		local told={};for _,s in now do local hits=#s.acts-1;for i=1,hits do assert(s.acts[i]=="Light") end;told[(if hits>1 then "LMB ×"..hits else "LMB").." "..Controls.KeyLabel[s.acts[#s.acts]]..(if string.find(s.say,"air") then " air" else "")]=true end
		for _,s in before do assert(told[s.keys[1].." "..s.keys[2]..(if s.air then " air" else "")],kit.." has lost « "..s.say.." »") end
		assert(now[1].say=="Launch him" and now[2].say=="Get behind him" and now[3].say=="Sweep his legs",kit..": the drawing's three are not first")
	end
	assert(W.title("Lion")=="The Avenger's strings" and P.after(KITS[#KITS])==KITS[1] and P.after(KITS[1])==KITS[2] and P.after("nobody")==KITS[1])
	assert(W.cap(40,1,12)==40 and math.abs(W.cap(40,5,20)-92)<1e-6 and W.cap(40,5,100)==120)
end)
test("keys: E and the arrows, his other strings; Q, another fighter; B, Escape, back; typed, nothing",function()
	local p,sheet,got=open(1600,900)
	local w=p.part
	local function names() local out={};for _,q in w.strings do if q.on then table.insert(out,q.name.Text) end end return table.concat(out,"/") end
	assert(not find(p,"Your buttons") and not find(p,"Strings") and not p.under.Visible and not p.tabWords[1].button.Visible,"a keyboard is shown a finger's words")
	assert(names()=="Launch him/Get behind him/Sweep his legs" and p.moreWord.Text=="More strings" and w.pages==3 and w.marks[1].BackgroundTransparency<.05 and w.marks[2].BackgroundTransparency>.5)
	press("E");run(1);assert(w.strings[3].keys[3].cap.Visible and not w.strings[3].keys[4].cap.Visible,"a key of the one before");assert(names()=="Hit hard, early/Go up with him/Step back, throw" and w.marks[2].BackgroundTransparency<.05,names());press("Right");run(1);assert(names()=="In the air: smash him down/In the air: change sides/In the air: carry him on")
	press("Right");run(1);assert(w.at==1);press("Left");run(.1);assert(w.at==3);press("Return");assert(w.at==1);w.button.Activated:Fire();assert(w.at==2);p.moreButton.Activated:Fire();assert(w.at==3)
	press("Q");run(1);assert(p.kit==KITS[(table.find(KITS,"Lion")%#KITS)+1] and w.at==1 and w.whose.Text==W.title(p.kit) and names()=="Launch him/Get behind him/Sweep his legs");p.otherButton.Activated:Fire();run(.2);assert(p.kit==KITS[((table.find(KITS,"Lion")+1)%#KITS)+1] and w.whose.Text==W.title(p.kit),"the strings of one, the name of another")
	for _=1,7 do press("Q") end;run(.2)
	-- (one of them has five: two pages, the last with two; and no key for more when there is nothing more)
	while p.kit~="Sand" do press("Q") end;run(1);assert(w.pages==2);press("E");run(1);assert(names()=="Hit hard, early/Go up with him" and not w.strings[3].name.Visible and not w.marks[3].Visible)
	for _,k in {"Q","E","Right","Return","B"} do press(k,true) end;assert(p.kit=="Sand" and w.at==2 and sheet:shown(),"typed in the chat")
	press("B");assert(got.closed==1 and not sheet:shown() and not p.gui.Enabled and not p.ground.Visible);sheet:show("keys","Lion",Fighters.Lion,Graphs.Lion);run(1);assert(sheet:shown() and p.gui.Enabled and p.kit=="Lion");press("Escape");assert(got.closed==2)
	press("E");press("Q");assert(p.kit=="Lion","closed, it still hears")
	sheet:show("keys",nil);run(1);assert(p.kit=="Lion");p.backButton.Activated:Fire();assert(got.closed==3)
end)
test("a pad: its own signs, its own ways; another thing in his hands, another page, and what he was reading",function()
	local p,sheet,got=open(1600,900,"pad")
	assert(find(p,"Your pad. Go back to the keyboard and this page follows") and p.backKey.text.Text==Controls.face("B") and p.otherKey.text.Text==Controls.face("Y") and p.moreKey.text.Text==Controls.face("X") and p.part.cols[2].rows[1].key.text.Text==Controls.PadLabel.Light)
	press("ButtonX");assert(p.part.at==2);press("DPadRight");assert(p.part.at==3);press("DPadLeft");assert(p.part.at==2);press("ButtonY");run(.2);assert(p.kit~="Lion" and p.part.at==1)
	assert(p.part.cols[2].rows[1].key.text.TextSize>p.part.cols[3].rows[1].key.text.TextSize*1.2,"a pad's sign is lost on its key")
	local kit=p.kit
	hand("keys");run(1);assert(p.tab=="keys" and find(p,W.SUB.keys) and p.part.cols[2].rows[1].key.text.Text=="Click" and p.kit==kit,"the keyboard in hand, a pad's page")
	hand("touch");run(1);assert(p.tab=="thumbs" and p.part.mine.Visible and find(p,"Guard, held") and p.ground.BackgroundTransparency>.15 and not p.parts.ControlsKeys.root.Visible,"a finger, and keys")
	p:turnTo("strings");run(1);assert(p.part.listed.Visible and not p.part.mine.Visible and p.ground.BackgroundTransparency<.02 and p.part.whose.Text==W.title(kit))
	-- (a tablet: « Another fighter » is at its foot there, not over his buttons)
	assert(find(p,"Another fighter")==p.otherWord and not find(p,T.SUB.thumbs) and not p.otherKey.cap.Visible);p.otherButton.Activated:Fire();run(.2);assert(p.kit~=kit)
	hand("pad");run(1);assert(p.tab=="keys" and not p.parts.ControlsThumbs.root.Visible);hand("touch");run(1);assert(p.tab=="thumbs" and not find(p,"Another fighter"))
	-- (opened again, his buttons first)
	p:turnTo("strings");sheet:hide();sheet:show("touch","Lion");run(1);assert(p.tab=="thumbs","it opens on the word he left")
	press("ButtonB");assert(got.closed==1)
end)
test("a finger: what it is on is lit, the rest steps back; the other word, his strings on his own buttons",function()
	local p,sheet,got=open(844,390)
	local w=p.part
	local on={UserInputType=Enum.UserInputType.Touch,KeyCode=Enum.KeyCode.Unknown,Position=V3(0,0,0)}
	assert(hex(w.seals.Guard.disc.ImageColor3)=="#141A30" and w.says[8].word.TextTransparency<.02)
	w.press.Guard.InputBegan:Fire(on);run(.1);assert(hex(w.seals.Guard.disc.ImageColor3)=="#F3EAD8" and w.says[8].word.TextTransparency<.02 and w.says[1].word.TextTransparency>.6 and w.seals.Jump.sign.ImageTransparency>.5 and w.small[1].TextTransparency>.5,"nothing steps back")
	w.press.Guard.InputEnded:Fire(on);run(.1);assert(hex(w.seals.Guard.disc.ImageColor3)=="#141A30" and w.says[1].word.TextTransparency<.02)
	w.press.Jutsu3.InputBegan:Fire(on);run(.1);assert(w.says[5].of=="Jutsu" and w.says[5].word.TextTransparency<.02 and w.says[4].word.TextTransparency>.6);w.press.Jutsu3.InputEnded:Fire(on);run(.1)
	-- (the words of the six small ones, and of the heavy blow: the drawing has them not)
	for _,x in {"Heavy","Lock","Chakra","Kunai","Grab","Tool","Seals"} do assert(find(p,x),x.." has no word") end
	-- his techniques' own signs
	for i=1,4 do assert(w.seals["Jutsu"..i].sign.Name==F.sign(Fighters.Lion.Techniques[i].Id)) end
	p.tabWords[2].button.Activated:Fire();run(1);assert(p.tab=="strings" and #w.strings==9)
	for i,s in Sheet.strings(Graphs.Lion) do local q=w.strings[i];assert(q.name.Text==s.say and #q.seals==#s.acts);for j,act in s.acts do assert(q.seals[j].sign.Name==T.ACT[act],s.say) end end
	w.anotherButton.Activated:Fire();run(1);assert(p.kit~="Lion" and w.whose.Text==W.title(p.kit));local kept=w.strings[1].seals[1];p.tabWords[1].button.Activated:Fire();run(1);assert(p.tab=="thumbs" and not find(p,"Another fighter"));p.tabWords[2].button.Activated:Fire();run(1);assert(w.strings[1].seals[1]==kept,"they are made again each time he turns to them")
	p.backButton.Activated:Fire();assert(got.closed==1)
end)

-- ------------------------------------------------------------------ windows
test("at every window, in every hand: all inside, apart, readable, under a thumb",function()
	for _,s in {{1600,900,0},{800,600,140},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{932,430,104},{667,375,104},{640,360,104},{568,320,104}} do
		for _,what in {"keys","touch","pad"} do
			if s[2]<560 and what~="touch" then continue end
			bar=s[3]
			for state=1,3 do
				if what=="touch" and state==3 then continue end
				local p,sheet=open(s[1],s[2],what,if state==2 then "Flashstep" else "Lion")
				if what=="touch" then if state==2 then p:turnTo("strings") end else for _=2,state do p.part:next(1) end end
				run(1.2)
				local at=s[1].."x"..s[2].." "..what.." "..state
				local boxes={}
				for _,o in said(p) do assert(o.TextSize>=13,at..": « "..o.Text.." » is "..o.TextSize)
					-- (a word on its own button or key is not beside it)
					if o.Name~="Word" and o.Parent.Name~="Key" then local q=text(o);table.insert(boxes,{o.Text,q.x,q.y+q.h*.14,q.x+q.w,q.y+q.h*.9}) end end
				local function box(name,o) if seen(o,p.root) then local b=Gui.box(o);table.insert(boxes,{name,b.x,b.y,b.x+b.w,b.y+b.h}) end end
				if what~="touch" then
					for i,q in p.part.cols do for j,r in q.rows do box("key "..i.." "..j,r.key.cap);assert(Gui.box(r.key.cap).w>=r.key.text.TextBounds.X+4,at..": « "..r.key.text.Text.." » is wider than its key") end end
					for i,q in p.part.strings do for j,k in q.keys do box("press "..i.." "..j,k.cap) end end
				elseif state==1 then for name,q in p.part.seals do local b=Gui.box(q.box);local k=b.w*.08;table.insert(boxes,{"seal "..name,b.x+k,b.y+k,b.x+b.w-k,b.y+b.h-k}) end;box("stick",p.part.ring) -- (discs; between them they are as in a duel: Client/FightTouch, tests/FightHud)
				else for i,q in p.part.strings do if q.on then for j,d in q.seals do box("press "..i.." "..j,d.box) end end end end
				for _,k in {p.backKey,p.otherKey,p.moreKey} do box("way",k.cap) end;box("the stroke",p.under)
				if what=="touch" and state==1 and s[1]<700 then assert(p.part.look[1].AbsolutePosition.Y<100 and p.part.look[2].AbsolutePosition.Y<104,at..": no room beside his thumb") end
				if s[2]<560 then box("back",p.backDisc);assert(Gui.box(p.backDisc).x>=bar,at..": the way back is under Roblox's buttons") end
				local b=Gui.box(p.name.gui);table.insert(boxes,{"title",b.x,b.y+2,b.x+p.name.width,b.y+p.name.cap})
				for k,m in boxes do
					assert(m[2]>=0 and m[4]<=s[1]+.5 and m[3]>=0 and m[5]<=s[2]+.5,string.format("%s: « %s » leaves the screen (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5]))
					assert(m[3]>=57 or m[2]>=bar or s[3]==0,at..": « "..m[1].." » is under Roblox's buttons")
					for j=k+1,#boxes do local n=boxes[j];if string.find(m[1],"^seal ") and string.find(n[1],"^seal ") then continue end;assert(m[4]<=n[2]+1.5 or n[4]<=m[2]+1.5 or m[5]<=n[3]+1.5 or n[5]<=m[3]+1.5,string.format("%s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5],n[1],n[2],n[3],n[4],n[5])) end
				end
				-- what is pressed: as large as a thumb, none on another's
				local pressed={}
				for _,o in p.root:GetDescendants() do if o:IsA("TextButton") and seen(o,p.root) then local q=Gui.box(o);assert(q.w>=43.5 and q.h>=43.5,at..": "..o.Name.." is "..q.w.." by "..q.h);table.insert(pressed,{o.Name,q}) end end
				assert(#pressed>=(if what=="touch" and state==1 then 19 else 3),#pressed.." buttons")
				for k,m in pressed do for j=k+1,#pressed do local a,c=m[2],pressed[j][2]
					-- (his own buttons are as near to one another as they are in a duel)
					local slack=if string.find(m[1],"^On_") and string.find(pressed[j][1],"^On_") then 12 else 1
					assert(a.x+a.w<=c.x+slack or c.x+c.w<=a.x+slack or a.y+a.h<=c.y+slack or c.y+c.h<=a.y+slack,string.format("%s: %s is under %s",at,m[1],pressed[j][1])) end end
				-- (the short words only where the long ones have no room)
				if what=="keys" then local q=p.part.cols[2].rows[3].say.Text;assert(q==(if s[1]==800 then "Grab and throw" else "Grab and throw, or break his") or s[1]==1024,at..": « "..q.." »") end
				sheet:hide()
			end
		end
	end
	bar=0
end)
test("reduced motion: all of it at once; still, a frame writes nothing; opened again it makes nothing more",function()
	attributes.NinjaReducedMotion=true
	local p,sheet=open(1600,900);sheet:hide();sheet:show("keys","Lion");run(3/60);assert(p.part.cols[4].rows[5].say.TextTransparency<.01 and p.part.strings[3].keys[4].cap.BackgroundTransparency<.01 and p.name.gui.Visible,"it comes in steps");sheet:hide()
	attributes.NinjaReducedMotion=nil
	for _,what in {"keys","touch"} do
		p,sheet=open(if what=="keys" then 1600 else 844,if what=="keys" then 900 else 390,what);run(2)
		local w=p.part
		local q=if what=="keys" then w.cols[1].rows[1].say else w.says[1].word
		local d=if what=="keys" then w.strings[1].keys[1].cap else w.says[1].thread[1]
		q.TextTransparency=.5;d.BackgroundTransparency=.5;w.sub.TextTransparency=.5;p.ridges.ImageTransparency=.5;p.backWord.TextTransparency=.5
		run(1);assert(q.TextTransparency==.5 and d.BackgroundTransparency==.5 and w.sub.TextTransparency==.5 and p.ridges.ImageTransparency==.5 and p.backWord.TextTransparency==.5,what..": it writes the same thing again every frame")
		local function count() local k=0;local function all(o) for _,c in o:GetChildren() do k+=1;all(c) end end;all(p.root);all(p.ground);return k end
		sheet:hide();sheet:show(what,"Lion");run(1);for _=1,8 do p:second();run(.2) end;local k=count()
		for _=1,8 do p:second();run(.2) end;for _=1,4 do sheet:hide();run(.1);sheet:show(what,"Lion");run(.6) end;assert(count()<=k+1,what..": it grows: "..k.." then "..count());sheet:hide()
	end
end)

-- ------------------------------------------------------------------ who holds it
test("behind the switch: the sheet he knew; who opens it asks it; a duel hears nothing while it is open",function()
	local p,sheet=open(1600,900);assert(sheet:shown() and not sheet.root.Visible and sheet.page==p);sheet:hide();assert(not sheet:shown())
	Config.UI4=false
	local ok,err=pcall(function() sheet:show("keys","Lion",Fighters.Lion,Graphs.Lion);assert(sheet.root.Visible and not p:shown() and sheet:shown() and sheet.card);sheet:hide();assert(not sheet:shown() and not sheet.root.Visible) end)
	Config.UI4=true;assert(ok,err)
	-- (turned on while the sheet before it is open: the new one alone)
	sheet.root.Visible=true;sheet:show("keys","Lion");assert(not sheet.root.Visible and p:shown());sheet:hide()
	local ui,hub,main=fs.readFile("src/Client/UI.luau"),fs.readFile("src/Client/HubClient.luau"),(fs.readFile("src/Client/Main.client.luau")..fs.readFile("src/Client/PadPages.luau"))
	assert(not string.find(ui..hub,"controls.Visible",1,true),"someone looks at the sheet before it");assert(string.find(hub,"(ui.controlsSheet and ui.controlsSheet:shown())",1,true))
	assert(string.find(main,'input:leave(current.phase=="Duel" and ui:takesKeys())',1,true) and string.find(main,"ui.controlsSheet.page.part",1,true))
	local fake={controlsSheet=sheet};assert(not UI.takesKeys(fake) and not UI.controlsShown(fake));sheet:show("keys","Lion");assert(UI.takesKeys(fake) and UI.controlsShown(fake));sheet:hide()
	assert(not UI.takesKeys({}) and not UI.controlsShown({}))
	local Skin=H.load("Client/InkSkin");for _,n in {"NinjaDuelControls","NinjaDuelControlsGlass","ControlsPage","ControlsPageGround"} do assert(Skin.OWN[n],n) end
	-- (the same seals as his buttons')
	assert(Touch.seal and T.SAYS[1][1]=="Attack")
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of the controls")
