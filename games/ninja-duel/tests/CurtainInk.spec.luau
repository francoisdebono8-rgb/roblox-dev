-- (DEV 26/12, the DESIGN's V8) The first screen (Client/CurtainInk over Client/Curtain): its places against the mock-up's
-- (mesures.json: chargement and its phone), what comes first, what it says, and that nothing of it stays; without pictures or
-- without his screens, the curtain before it. How long it holds: tests/Look. The look: dessine.py chargement@1600x900.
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
local tweens={}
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
local guiService={TopbarInset=roblox.Rect.new(0,0,1600,58)}
local player={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
env.workspace.CurrentCamera=Gui.new("Camera")
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player} end
	if name=="Lighting" then return lighting end
	if name=="UserInputService" then return {InputBegan=keys,GetLastInputType=function() return last end,TouchEnabled=false} end
	if name=="ProximityPromptService" then return {PromptShown=shown,PromptHidden=hidden} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},Heartbeat={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return guiService end
	if name=="AssetService" or name=="EncodingService" or name=="SoundService" then return {} end
	if name=="ContentProvider" then return {PreloadAsync=function() end} end
	if name=="TweenService" then return {Create=function(_,o,_,goal) return {Play=function() table.insert(tweens,{o,goal}) end} end} end
	return before:GetService(name)
end}
local Say=H.load("Client/Say")
local V=H.load("Client/CurtainInk")
local Curtain=H.load("Client/Curtain")
local I=H.load("Client/Ink")
local K=H.load("Client/PageKit")
local F=H.load("Client/FightHud")
local L=H.load("Client/HubLayout")
local on=true
K.enabled=function() return on end
local sounds={};K.sound=function(what) table.insert(sounds,what) end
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

-- (no picture is made here: each is there at once, unless this says otherwise)
local ready,slow=true,{}
I.ready=function() return ready end
I.art=function(name) if slow[name] then env.task.wait(slow[name]) end;return "picture of "..name end
local function back(w,h) Gui.view={X=w,Y=h};local g=Gui.new("ScreenGui");g.IgnoreGuiInset=true;g.Parent=screens;local f=Gui.new("Frame");f.Size=roblox.UDim2.fromScale(1,1);f.Parent=g;return f,g end
local function play(ink,seconds,part,state,progress) for _=1,math.ceil(seconds*60) do run(1/60);ink:step(part,state,progress) end end
test("the mock-up's, on a computer and on a phone: the gate, its brush, the name, the stroke under it, the two lines",function()
	V.TIPS={V.TIPS[1],table.unpack(V.TIPS,2)};math.randomseed(3)
	for _,s in {{"chargement",1600,900},{"chargement-telephone",844,390}} do
		local b,g=back(s[2],s[3]);local ink=V.new(b);ink.first=1;play(ink,2,.62,{loading=true},.5)
		local by={};for _,l in measures[s[1]].calques do if l.genre=="text" then by[l.mots]=l elseif not by[l.calque] then by[l.calque]=l end end
		local small=s[3]<500
		for name,at in {ridges="les cretes",sp_map="coup de pinceau",map="La Porte, peinte trait par trait"} do local q=Gui.box(ink[name]);local l=by[at];near(at,{x=q.x,y=q.y,w=q.w,h=q.h},{x=l.x,y=l.y,w=l.l,h=l.h},1.5) end
		local name=by["Lame NINJA DUEL"];assert(math.abs(ink.width-name.l)<=name.l*.03,"the name is "..ink.width..", "..name.l);assert(math.abs(Gui.box(ink.name).x-name.x)<=(if small then 4 else 8) and Gui.box(ink.name).y>=name.y-3 and Gui.box(ink.name).y<=name.y+(if small then 8 else 14),Gui.box(ink.name).y.." "..name.y)
		local bar=by["ce qui reste"];local q=Gui.box(ink.bar.back);near("the stroke",{x=q.x,y=q.y,h=q.h},{x=bar.x,y=bar.y,h=bar.h},3);assert(hex(ink.bar.back.ImageColor3)==bar.couleur and hex(ink.bar.fill.ImageColor3)==by["ce qui est pret"].couleur and math.abs(ink.bar.part-.62)<.001 and math.abs(q.w/bar.l-1)<.04)
		-- (the mock-up's own tip is not true: he staggers, nothing comes back to him. Its place and its size are)
		for t,g2 in {["Guard at the last moment: the blow comes back to him"]=ink.tip,["The market is opening"]=ink.work} do local l=by[t];local more=if g2==ink.work then (if s[3]<560 then 1 else 2) else 0 -- (the DESIGN, 27/12: the small one a step more readable than he drew it)
			assert((g2.Text==t or g2.Text==V.TIPS[1]) and hex(g2.TextColor3)==l.couleur and math.abs(g2.TextSize-math.max((l.corps+more)*1.21,13))<=1,t.." "..g2.TextSize);local x=Gui.box(g2);assert(math.abs(x.y+x.h/2-(l.y+l.h/2))<=3 and math.abs(g2.AbsolutePosition.X+g2.AbsoluteSize.X/2-s[2]/2)<=(if g2.TextBounds.X>0 then g2.TextBounds.X/2+2 else 2),t.." at "..x.y+x.h/2) end
		assert(ink.map.ImageTransparency==0 and math.abs(ink.sp_map.ImageTransparency-.05)<.001 and math.abs(ink.ridges.ImageTransparency-.74)<.001)
		g:Destroy()
	end
end)
test("the letters first, then the ground, the brush and the gate; the gate is painted as the village stands up",function()
	slow={ridges=.3,sp_map=.3,map=.3}
	local b,g=back(1600,900);local ink=V.new(b);play(ink,.28,0,{loading=true},0);assert(#ink.letters>=9 and ink.letters[1].ImageTransparency<.02 and not ink.map,"the name waits for the pictures");play(ink,.2,.1,{loading=true},.1);assert(ink.sp_map and not ink.map,"all of it at once")
	play(ink,1.5,.1,{loading=true},.1);local early=ink.wipe_map.Offset.X;assert(ink.map and early<-.15 and early>-.75 and ink.wipe_sp_map.Offset.X>.74);play(ink,2,1,{loading=false},1);assert(ink.wipe_map.Offset.X>.74,"it is never whole")
	assert(V.painted(0)>.1 and V.painted(.3)<.6 and V.painted(.62)==1,"not whole where the mock-up has it whole");slow={}
	local first=ink.name;ink.laid=nil;play(ink,.1,1,{loading=false},1);assert(ink.name==first,"its letters are made again for nothing")
	-- (placed when the window changes, not at each frame; then nothing of the other window stays)
	local n=0;local lay=V.lay;V.lay=function(...) n+=1;return lay(...) end;play(ink,1,1,{loading=false},1);assert(n==0,"placed "..n.." times")
	Gui.view={X=1280,Y=720};play(ink,.1,1,{loading=false},1);V.lay=lay;local names=0;for _,c in ink.root:GetChildren() do if c.Name=="GameName" then names+=1 end end
	assert(n==1 and names==1 and ink.name~=first and math.abs(Gui.box(ink.bar.back).w-ink.width)<1.5 and math.abs(Gui.box(ink.map).h-504)<1.5,"another window: "..n..", "..names)
	-- it fades, all of it
	ink:leave(.4);play(ink,.5,1);for _,q in {ink.map,ink.sp_map,ink.ridges,ink.letters[1],ink.edge[1],ink.bar.fill,ink.bar.back} do assert(q.ImageTransparency>.99,q.Name.." stays") end;assert(ink.tip.TextTransparency>.99 and ink.work.TextTransparency>.99)
	g:Destroy()
end)
test("what the village is doing is what is waited for; a line every six seconds, each on one line of a small phone",function()
	assert(V.doing({loading=true},0)~=V.doing({loading=true},.5) and V.doing({loading=true},.5)=="The market is opening" and V.doing({loading=true},.9)~=V.doing({loading=true},.5))
	assert(V.doing({loading=false,heard=false})=="Waiting for the village to answer" and V.doing({heard=true,hub=true,stands=false})=="The houses are going up" and V.doing({heard=true,hub=true,stands=true})=="Almost there")
	for _,s in {{667,375},{568,320},{390,844},{1280,720}} do local b,g=back(s[1],s[2]);local ink=V.new(b);play(ink,.3,.2,{loading=true},.2);for _,t in V.TIPS do ink.tip.Text=t;assert(s[1]<500 or ink.tip.TextBounds.X<=s[1]-16,s[1]..": "..t.." is "..ink.tip.TextBounds.X) end;assert(ink.width<=s[1]-16,"the name is "..ink.width.." at "..s[1]);assert(ink.tip.TextSize>=K.LEAST.read and ink.work.TextSize>=K.LEAST.read,"too small to read at "..s[1]);g:Destroy() end
	local b,g=back(1600,900);local ink=V.new(b);play(ink,1,.2,{loading=true},.2);local was=ink.tip.Text;play(ink,6,.2,{loading=true},.2);assert(ink.tip.Text~=was);g:Destroy()
end)
test("the curtain: its own dark to the edges of the glass, the gate over it, all gone at the end; off, or without pictures, its own name",function()
	Gui.view={X=844,Y=390};env.workspace.WaitForChild=function() return nil end
	local o={loading=true,progress=.4,hub=false};local gui=Curtain.start(screens,o);run(.5)
	local base=gui:FindFirstChildOfClass("Frame");local title,stroke=base:FindFirstChildOfClass("TextLabel"),base.Stroke
	assert(base:FindFirstChild("CurtainInk") and not title.Visible and not stroke.Visible and hex(base.BackgroundColor3)==measures["chargement"].calques[1].couleur)
	local glass=screens:FindFirstChild("NinjaDuelCurtainGlass");assert(glass and hex(glass.Night.BackgroundColor3)=="#141A30" and glass.Night:FindFirstChildOfClass("TextLabel")==nil,"the glass is bare beside it")
	o.loading=false;local letter=nil
	for _=1,600 do run(1/60);if #tweens>0 then break end end
	assert(#tweens>0,"it never lifts");for _,d in base.CurtainInk.GameName:GetDescendants() do if d:IsA("ImageLabel") then letter=letter or d end end
	run(.2);assert(letter.ImageTransparency>.3 and letter.ImageTransparency<.8,"it does not fade with the dark: "..letter.ImageTransparency)
	run(8);assert(gui.Parent==nil and glass.Parent==nil,"something of it stays")
	-- no picture can be made
	ready=false;gui=Curtain.start(screens,{loading=true,progress=.4});run(.3);base=gui:FindFirstChildOfClass("Frame");assert(base:FindFirstChildOfClass("TextLabel").Visible and base.Stroke.Visible and not base.CurtainInk.Visible,"a bare night");gui:Destroy();ready=true
	on=false;gui=Curtain.start(screens,{loading=true,progress=.4});run(.3);base=gui:FindFirstChildOfClass("Frame");assert(base:FindFirstChildOfClass("TextLabel").Visible and base:FindFirstChild("CurtainInk")==nil and hex(base.BackgroundColor3)=="#0E0C12");gui:Destroy();on=true
end)
print("NinjaDuel the first screen (DESIGN V8): "..passed.." PASS (headless; the look is a Studio check)")
