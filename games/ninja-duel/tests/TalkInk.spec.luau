-- (DEV 26/12, the DESIGN's V8) Someone speaks in the street: the strip of linen and his words (Client/TalkInk) against the
-- mock-up's places (mesures.json: dialogue and its phone), how they are written, passed and read on any screen; the lens that
-- goes to him and comes back (Client/TalkLens); the story's own scene (Client/StoryScene). The look: dessine.py dialogue@1600x900.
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
local store=setmetatable({FindFirstChild=function() return nil end},{__index=before:GetService("ReplicatedStorage")})
env.workspace.FindFirstChild=function() return nil end
local screens,lighting=Gui.new("PlayerGui"),Gui.new("Frame")
local shown,hidden,keys=signal(),signal(),signal()
local last={Name="Keyboard"}
local released,writing,tagged,bound=signal(),nil,{},{}
local others={} -- (the other players of the village)
local guiService={TopbarInset=roblox.Rect.new(0,0,1600,58)}
local player={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
env.workspace.CurrentCamera=Gui.new("Camera")
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player,GetPlayers=function() local all={player};for _,p in others do table.insert(all,p) end;return all end} end
	if name=="Lighting" then return lighting end
	if name=="UserInputService" then return {InputBegan=keys,InputEnded=released,GetFocusedTextBox=function() return writing end,GetLastInputType=function() return last end,TouchEnabled=false} end
	if name=="ProximityPromptService" then return {PromptShown=shown,PromptHidden=hidden} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},BindToRenderStep=function(_,name,_,fn) bound[name]=fn end,UnbindFromRenderStep=function(_,name) bound[name]=nil end,Heartbeat={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return guiService end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	if name=="ReplicatedStorage" then return store end
	if name=="CollectionService" then return {GetTags=function(_,o) return if o:IsA("Model") and not tagged[o] then {"NinjaMaster"} else {} end,RemoveTag=function(_,o,t) tagged[o]=t end} end
	return before:GetService(name)
end}
local Say=H.load("Client/Say")
-- (a file read inside a thread waits for the whole run to end: read before)
for _,n in {"MovePreview","MenuPoses","PagePoses","PageActor","MenuScene","StylePreview","InkPan","InkBar","Glass"} do pcall(H.load,"Client/"..n) end
local T=H.load("Client/TalkInk")
local Lens=H.load("Client/TalkLens")
local S=H.load("Client/StoryScene")
local Banter=H.load("Shared/Banter")
local Story=H.load("Shared/Story")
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
	for _,fn in table.clone(bound) do fn(1/60) end
end end
local calls={}
Say.hud={hush=function(_,who,quiet) calls[who]=quiet end}
local function screen(w,h,touch)
	Gui.view={X=w,Y=h};last=if touch then env.Enum.UserInputType.Touch else {Name="Keyboard"}
	local lay=L.compute({X=w,Y=h},0,touch==true);Say.place(lay.ink);Say.stage("village")
	return lay
end
local function words() return if Say.box and Say.box.Visible then Say.text.Text else nil end

local pages={{who="The Gatekeeper",line="New face. Good. You look like you can fall down stairs.",sub="Three ninja are waiting past the gate. Pick the one you want to be like."},{who="The Gatekeeper",line="Go."}}
local said={}
local function play(w,h,touch,list) if T.pages then T.take() end;if Lens.holding then Lens.leave() end;screen(w,h,touch);table.clear(said);local ok=T.play(list or pages,function(passed) table.insert(said,passed) end);return ok end
local function press(code) H.frame();keys:Fire({KeyCode=env.Enum.KeyCode[code]},false) end
local function lift(code) released:Fire({KeyCode=env.Enum.KeyCode[code]},false) end
-- the box a leaning rectangle fills
local function lean(b,a) local r=math.rad(math.abs(a));local w,h=b.w*math.cos(r)+b.h*math.sin(r),b.w*math.sin(r)+b.h*math.cos(r);return {x=b.x+b.w/2-w/2,y=b.y+b.h/2-h/2,w=w,h=h} end
test("the mock-up's, on a computer and on a phone: the strip and its shade, his name, his two sentences, the red, the key, « pass »",function()
	for _,s in {{"dialogue",1600,900,false},{"dialogue-telephone",844,390,true}} do
		play(s[2],s[3],s[4]);T.press();run(2)
		local by={};for _,l in measures[s[1]].calques do if l.genre=="text" then by[l.mots]=l else by[l.calque]=by[l.calque] or l end end
		local strip=Gui.box(T.strip);local pan=by["pan de lin"]
		near("the strip",lean(strip,.7),{x=pan.x,w=pan.l},3);near("the strip",lean(strip,.7),{y=pan.y},3);assert(pan.h-lean(strip,.7).h>=0 and pan.h-lean(strip,.7).h<=8 and T.strip.Rotation==pan.angle,"it is "..lean(strip,.7).h..", "..pan.h)
		assert(hex(T.linen.pieces[1].ImageColor3)==pan.couleur and hex(T.shade.pieces[1].ImageColor3)==by["ombre"].couleur and math.abs(by["ombre"].x-pan.x-T.SHADE[1])<.3 and math.abs(by["ombre"].y-pan.y-T.SHADE[2])<.3)
		local ink=by["trait d'encre"];local k=Gui.box(T.stroke);near("the stroke under his name",lean(k,2),{y=ink.y,w=ink.l,h=ink.h},6);assert(T.band.Rotation==ink.angle)
		for words,g in {["The Gatekeeper"]=T.name,[pages[1].line]=T.line,[pages[1].sub]=T.sub,[if s[4] then "Pass" else "Hold E to pass"]=T.passWords} do
			local l=by[words];local b=Gui.box(g);local x=if g.AnchorPoint.X==1 then b.x+b.w-g.TextBounds.X else b.x
			assert(g.Text==words and hex(g.TextColor3)==l.couleur and math.abs(g.TextSize-l.corps*1.21)<=1,words.." is "..g.TextSize.." "..hex(g.TextColor3));near(words,{x=x,y=b.y+b.h/2},{x=l.x,y=l.y+l.h/2},if g==T.name then 7 else 4);assert(math.abs(g.TextBounds.X-l.l)<=l.l*.03+2,words.." is "..g.TextBounds.X.." wide")
		end
		local red=by["trait"];local r=Gui.box(T.more);near("the red",{x=r.x+r.w/2,y=r.y+r.h/2},{x=red.x+red.l/2,y=red.y+red.h/2},4);assert(hex(T.more.ImageColor3)==red.couleur and T.more.Rotation==red.angle and math.abs(lean(r,6).w-red.l)<=3)
		assert(T.next.cap.Visible==not s[4]);if not s[4] then local t=by["touche"];local c=Gui.box(T.next.cap);near("the key",c,{x=t.x,y=t.y,w=t.l,h=t.h});assert(T.next.text.Text=="E" and hex(T.next.cap.BackgroundColor3)==t.couleur) end
		assert(math.abs(T.ground.BackgroundTransparency-(1-by["voile de nuit"].opacite))<.001)
	end
end)
test("his words are written, 25 ms a letter; a press finishes them, the next one goes on; after the last it leaves",function()
	assert(select(1,T.written(-1,10,5))==0 and select(1,T.written(.1251,10,5))==5 and select(2,T.written(.2751,10,5))==1 and select(3,T.written(.38,10,5))==true and select(3,T.written(.37,10,5))==false)
	play(1600,900);assert(T.on() and #sounds>0);run(.6);local n=T.line.MaxVisibleGraphemes;assert(n>5 and n<40 and T.more.ImageTransparency>.99,"written: "..n);run(.25);assert(math.abs(T.line.MaxVisibleGraphemes-n-10)<=2,"not 25 ms a letter")
	press("E");run(.3);assert(T.at==1 and T.line.MaxVisibleGraphemes==-1 and T.sub.MaxVisibleGraphemes==-1 and T.more.ImageTransparency<.02,"a press does not finish it");lift("E")
	press("Space");lift("Space");run(.05);assert(T.at==2 and T.line.Text=="Go." and T.sub.Text=="" and #said==0);run(.4);press("Return");lift("Return");assert(#said==1 and said[1]==false and not T.on(),"it does not end");run(.3);assert(not T.gui.Enabled and not T.ground.Visible and T.pages==nil,"something of it stays")
	-- by itself: written to its end, the red comes, it waits for him
	play(1600,900);run(6);assert(T.at==1 and T.more.ImageTransparency<.02 and T.line.MaxVisibleGraphemes==-1);T.wall.Activated:Fire();assert(T.at==2)
end)
test("held, all of it is passed, and he sees how far; so do Backspace, a pad's circle and « Pass »; not while he writes in the chat",function()
	play(1600,900);run(1);press("E");run(.35);assert(T.on() and T.bar.fill.Visible and T.bar.part>.4 and T.bar.part<.75,"nothing says that he passes");run(.4);assert(#said==1 and said[1]==true and not T.on(),"held, it stays")
	play(1600,900);run(1);press("E");run(.3);lift("E");run(1);assert(T.on() and T.at==1 and not T.bar.fill.Visible)
	for _,k in {"Backspace","ButtonB"} do play(1600,900);run(.2);press(k);assert(#said==1 and said[1]==true,k) end
	play(844,390,true);run(1);local b=Gui.box(T.passButton);assert(b.w>=44 and b.h>=44 and b.x+b.w<=844 and b.y>=0,"a thumb misses it");T.passButton.Activated:Fire();assert(#said==1)
	writing={};play(1600,900);run(1);press("E");press("Backspace");assert(T.on() and T.at==1 and #said==0 and not T.whole,"the chat's letters turn his pages");writing=nil
end)
test("what is in his hand: a pad's own sign, and nothing to hold under a finger",function()
	last={Name="Gamepad1"};Gui.view={X=1600,Y=900};local was=Say.hand;Say.hand=function() return "pad" end;play(1600,900);T.press();run(1)
	assert(T.key()~="E" and T.next.text.Text==T.key() and string.find(T.passWords.Text,T.key(),1,true) and Gui.box(T.next.cap).x+Gui.box(T.next.cap).w<=Gui.box(T.more).x,T.passWords.Text);press("ButtonA");lift("ButtonA");assert(T.at==2)
	-- a key with a word on it takes its room on the left, not the red's
	local key=T.key;T.key=function() return "Enter" end;play(1600,900);T.press();run(1);local c=Gui.box(T.next.cap);assert(c.w>40 and math.abs(c.x+c.w-1320)<=2,"it goes to "..c.x+c.w);T.key=key
	-- a pad on a small screen: said at the top, where a finger has it
	play(844,390);T.press();run(1);local w=Gui.box(T.passWords);assert(w.y<60 and not T.next.cap.Visible);Say.hand=was
	-- a tablet
	play(1024,768,true);T.press();run(1);assert(T.key()==nil and not T.next.cap.Visible and T.passWords.Text=="Pass" and Gui.box(T.passWords).y<80)
end)
local LONG={{who="The Gentle Fist of the Eight Trigrams",line="You walked the whole forest with those weights on, and you still have the nerve to stand here and ask me for more.",sub="Go and find the hard worker by the bridge, he will be so happy that he may cry, and then he will make you run."}}
test("on any screen: on the strip, clear of the red and of the key, never under what is read; the longest too",function()
	for _,s in {{1600,900},{1280,720},{978,646},{1024,768,true},{2560,1080},{1920,1200},{844,390,true},{667,375,true},{568,320,true},{932,430,true}} do for _,list in {pages,LONG} do
		play(s[1],s[2],s[3],list);T.press();run(1)
		local what=s[1].."x"..s[2]..(if list==LONG then " long" else "")
		local strip=Gui.box(T.strip);local red,key=Gui.box(T.more),Gui.box(T.next.cap)
		local a,b=Gui.box(T.line),Gui.box(T.sub)
		local function foot(g,q) return q.y+(if g.TextWrapped then g.TextBounds.Y else g.TextSize) end
		for g,q in {[T.line]=a,[T.sub]=b} do
			assert(g.TextSize>=K.LEAST.read,what..": "..g.TextSize);assert(q.x>=strip.x and q.x+g.TextBounds.X<=(if T.next.cap.Visible then key.x else red.x)+2,what..": "..g.Name.." runs into the red: "..q.x+g.TextBounds.X);assert(q.y>=strip.y and foot(g,q)<=strip.y+strip.h+2,what..": "..g.Name.." leaves the linen: "..foot(g,q).." of "..strip.y+strip.h)
		end
		assert(foot(T.line,a)<=b.y+2,what..": one over the other");assert(strip.x>=0 and strip.x+strip.w<=s[1] and strip.y+strip.h<=s[2],what);assert(T.stroke.Size.X.Offset>=T.name.TextBounds.X-T.stroke.Position.X.Offset,what..": his name leaves its stroke")
	end end
end)
test("the story's own words: one voice's two sentences together, each name as it is written, told once; taken away, it is told again",function()
	local lines=S.pages(Story.lines("invitation",Banter,{}));assert(#lines==4,#lines.." pages");assert(lines[1].line=="Hm. The forest let one through." and lines[1].sub=="I am the Ōtsutsuki. This tournament is mine." and lines[2].sub==nil and lines[3].who=="THE LOUDMOUTH" and lines[4].sub==nil)
	assert(#S.pages({{who="A",line=string.rep("x",80)},{who="A",line="y"}})==2 and #S.pages({{who="A",line="x"},{who="A",line="y"},{who="A",line="z"}})==2 and #S.pages({{who="A",line="x"},{who="B",line="y"}})==2)
	local sent,hid={},0
	local story=setmetatable({send=function(what,q) table.insert(sent,what..":"..q.scene) end,root={Visible=false},case={Visible=false},onHide=function() hid+=1 end},S)
	screen(1600,900);assert(story:play("invitation")==true and story:shown() and not story.root.Visible and T.on(),"the old bubble");assert(T.name.Text=="The Ōtsutsuki",T.name.Text)
	-- a duel takes the street away: nothing is said to have been seen
	story:close();run(.4);assert(#sent==0 and not story:shown() and story.done==nil)
	assert(story:play("invitation"));for _=1,8 do T.press();run(.1) end;assert(#sent==1 and sent[1]=="StorySeen:invitation" and story.done=="invitation" and hid==1 and not story:shown(),table.concat(sent," "))
	on=false;assert(T.play(pages)==false);on=true
	-- the village leaves the lens to whoever speaks (Client/HubClient)
	local Hub=H.load("Client/HubClient");assert(Hub.menuHolds({story={holds=function() return true end}})==true and Hub.menuHolds({story={holds=function() return false end}})==false and Hub.menuHolds({})==false and Hub.menuHolds({ink={menu4={holds=function() return true end}}})==true)
end)

-- ------------------------------------------------------------------ the lens
local V3=roblox.Vector3.new
local CF=H.C
local function body(name,at)
	local m=Gui.new("Model");m.Name=name;local parts={}
	local function part(n,size) local p=Gui.new("Part",m);p.Name=n;p.Size=V3(table.unpack(size));p.CFrame=CF.new(at or V3(0,3,0));parts[n]=p end
	part("HumanoidRootPart",{2,2,1});part("LowerTorso",{2,.4,1});part("UpperTorso",{2,1.6,1});part("Head",{1.2,1.2,1.2});part("LeftFoot",{1,.3,1});part("RightFoot",{1,.3,1})
	local function joint(n,a,b,c0,c1) local j=Gui.new("Motor6D",parts[b]);j.Name=n;j.Part0=parts[a];j.Part1=parts[b];j.C0=CF.new(table.unpack(c0));j.C1=CF.new(table.unpack(c1)) end
	joint("Root","HumanoidRootPart","LowerTorso",{0,-1,0},{0,-.2,0});joint("Waist","LowerTorso","UpperTorso",{0,.2,0},{0,-.8,0});joint("Neck","UpperTorso","Head",{0,.8,0},{0,-.6,0})
	joint("LeftAnkle","LowerTorso","LeftFoot",{-.5,-2,0},{0,0,0});joint("RightAnkle","LowerTorso","RightFoot",{.5,-2,0},{0,0,0})
	local tag=Gui.new("BillboardGui",m);tag.Name="Talk";m:SetAttribute("NinjaMaster",name)
	return m
end
local walls={}
local level=function(_,_) return 0 end
env.workspace.Raycast=function(_,from,dir)
	if dir.Y<0 then local y=level(from.X,from.Z);return if y<=from.Y and from.Y+dir.Y<=y then {Position=V3(from.X,y,from.Z),Distance=from.Y-y} else nil end
	local d=V3(dir.X,0,dir.Z).Unit
	for _,w in walls do if d:Dot(w[1])>.93 and dir.Magnitude>=w[2] then return {Position=from+d*w[2],Distance=w[2]} end end
	return nil
end
local camera=env.workspace.CurrentCamera
local function street() table.clear(walls);local me=body("ForgeStudio");player.Character=me;camera.CFrame=CF.lookAt(V3(0,8,17),V3(0,4,0));camera.FieldOfView=70;camera.CameraType=env.Enum.CameraType.Custom;camera.ViewportSize=Gui.view and roblox.Vector2.new(Gui.view.X,Gui.view.Y);return me end
-- where a point is in the picture (parts of it)
local function seen(p) local q=camera.CFrame:PointToObjectSpace(p);local t=math.tan(math.rad(camera.FieldOfView/2));return .5+q.X/-q.Z/(2*t*Gui.view.X/Gui.view.Y),.5-q.Y/-q.Z/(2*t) end
test("the lens comes before his face: he stands at the right, whole, whatever the screen; then it is given back where it was",function()
	for _,s in {{1600,900},{844,390,true},{1024,768,true},{2560,1080}} do
		if T.pages then T.take() end;screen(s[1],s[2],s[3]);local me=street()
		local host=body("Otsutsuki",V3(400,3,90))
		T.play({{who="The Ōtsutsuki",line="Hm.",model=host,moves={{"Cross",.2}}}},function(p) table.insert(said,p) end)
		assert(Lens.holds() and Lens.on,"no lens");run(.1);assert(camera.CameraType==env.Enum.CameraType.Scriptable and camera.FieldOfView<70 and camera.FieldOfView>40,"it does not travel");run(1.2)
		local b=Lens.at;assert(b and (b.floor-V3(0,0,-7.2)).Magnitude<.01,"he is not ahead of him: "..tostring(b and b.floor))
		local want=Lens.place(if s[3] and s[2]<500 then Lens.PHONE else Lens.DESK,s[1]/s[2])
		local x,foot=seen(b.floor);local _,top=seen(b.floor+V3(0,b.his,0));near(s[1].." him",{x=x*100,foot=foot*100,top=top*100},{x=want.x*100,foot=want.foot*100,top=(want.foot-want.tall)*100},1.5)
		assert(if s[1]==1024 then math.abs(want.x-.72)<.01 elseif s[1]==844 then math.abs(want.x-.755)<.01 else math.abs(want.x-.79)<.01,"his place is "..want.x)
		assert(camera.CFrame.Position.Z>b.floor.Z+8 and b.actor.home:PointToObjectSpace(camera.CFrame.Position).Z<-8,"he shows his back, or the lens is behind him")
		assert(want.x>=.6 and want.x<=.8 and top>.05 and top<.15,"his head leaves the picture");assert(b.seen==1 and (camera.CFrame.Position-b.floor).Magnitude>8,"it is on him")
		-- (31/12, seen in Studio) the walker is just ahead of the lens: his elbow is not in the picture
		assert(Lens.gone and Lens.gone[me]==true and Lens.ARM>=3,s[1]..": his own arm comes into the picture")
		-- nobody of the street came with him, and the real one is where he was
		local m=b.actor.model;assert(m~=host and m:GetAttribute("NinjaMaster")==nil and m:FindFirstChild("Talk")==nil and tagged[m]=="NinjaMaster" and tagged[host]==nil and (host.HumanoidRootPart.Position-V3(400,3,90)).Magnitude<.01)
		T.press();T.press();assert(not T.on() and Lens.holds(),"given back before it has gone");me.HumanoidRootPart.CFrame+=V3(4,0,0);run(1);assert(not Lens.gone[me],"he is not given back his body")
		assert(not Lens.holds() and camera.CameraType==env.Enum.CameraType.Custom and camera.FieldOfView==70 and bound.NinjaTalkLens==nil,"it keeps the lens");assert((camera.CFrame.Position-V3(4,8,17)).Magnitude<.3 and camera.CFrame.LookVector.Z*(CF.lookAt(V3(0,8,17),V3(0,4,0))).LookVector.Z>0,"not beside him: "..tostring(camera.CFrame.Position));assert(m.Parent==nil or m.Parent.Parent==nil,"he stays in the street")
	end
end)
test("another one answers at his side, and it goes over to him; nobody to see: it stays where it is",function()
	screen(1600,900);street();if T.pages then T.take() end
	local host,loud=body("Otsutsuki",V3(400,3,90)),body("Legion",V3(80,3,0))
	T.play({{who="A",line="Hm.",model=host},{who="B",line="HIM?",model=loud},{who="THE EIGHT",line="Ha."},{who="A",line="Hm.",model=host}})
	run(1.5);local first=Lens.at;local eye=camera.CFrame.Position;T.press();T.press();run(.1);assert(Lens.at~=first and (camera.CFrame.Position-eye).Magnitude<2.2 and (camera.CFrame.Position-eye).Magnitude>.05,"it jumps");run(1)
	local x=seen(Lens.at.floor);local x1=seen(first.floor);assert(math.abs(x-.79)<.02 and x1>.22 and x1<.4,"the first one is at "..x1)
	-- (31/12, seen in Studio) an arm held out does not reach him: two arms' length between them; and he is whole in the picture
	assert(Lens.BESIDE>=4.6 and select(1,seen(first.floor-V3(1.8,0,0)))>.02,"he is cut by the picture's edge");assert(math.abs((Lens.at.floor-first.floor).Magnitude-Lens.BESIDE)<.01)
	local at=Lens.at;T.press();T.press();run(.5);assert(Lens.at==at);T.press();T.press();run(1);assert(Lens.at==first and Lens.stood==2,"a second copy of the first");assert(select(1,seen(at.floor-V3(1.6,0,0)))>.98,"the other one stays in his picture");T.close();run(1);assert(not Lens.holds())
	-- nobody at all: the words over the street, the lens untouched
	T.play({{who="THE EIGHT",line="Ha."}});assert(T.on() and T.lens==nil and not Lens.holding and camera.CameraType==env.Enum.CameraType.Custom);T.close();run(.5)
end)
test("the first scene waits for the walker's body and for the page at the gate to give the lens back: never told over an empty street",function()
	if T.pages then T.take() end;if Lens.holding then Lens.leave() end;screen(1600,900);local me=street();camera.CameraType=env.Enum.CameraType.Custom
	local Hub=H.load("Client/HubClient")
	local host,was,attr=body("Otsutsuki",V3(400,3,90)),S.speaker,player.GetAttribute
	S.speaker=function(who) return if who=="THE ŌTSUTSUKI" then host else nil end
	player.GetAttribute=function(_,n) return if n=="NinjaStoryScene" then "invitation" else nil end
	local held=true
	local story=setmetatable({send=function() end,root={Visible=false},case={Visible=false}},S)
	local hub={goal={Visible=true},bar={Visible=false},story=story,ui={},anyPanel=function() return false end,barred=function() return false end,apply=function() end,menuHolds=function() return held end}
	-- (his body is taken away and made again between the page at the gate and the village)
	player.Character=nil;Hub.invitation(hub);assert(not story:shown(),"told to nobody")
	local empty=Gui.new("Model");player.Character=empty;held=false;Hub.invitation(hub);assert(not story:shown(),"told before he has a body")
	player.Character=me;held=true;Hub.invitation(hub);assert(not story:shown(),"told while the page at the gate still has the lens")
	held=false;Hub.invitation(hub);assert(story:shown() and T.on() and Lens.holds(),"never told");run(1.2);assert(Lens.at and Lens.stood==1,"the host is not seen")
	T.close();run(1);S.speaker,player.GetAttribute=was,attr
end)
test("a crowd of new players at the gate: none of them is a wall for the lens, whoever stands before it is not drawn, all are given back",function()
	if T.pages then T.take() end;if Lens.holding then Lens.leave() end;screen(1600,900);local me=street()
	local Menu=H.load("Client/MenuScene")
	table.clear(others)
	for i=0,15 do local a=math.rad(i*22.5);table.insert(others,{Character=body("New"..i,V3(math.sin(a)*5,3,math.cos(a)*5))}) end
	table.insert(others,{}) -- (one who has no body yet)
	assert(#Menu.players()==16 and #Menu.people()==16 and not table.find(Menu.people(),me),"he is one of the others")
	-- every kind of people of the village is one of them, the rogues too
	local find=env.workspace.FindFirstChild
	local function folder(name,...) local f=Gui.new("Folder");f.Name=name;for _,m in {...} do m.Parent=f end;return f end
	local hub=folder("NinjaDuelHub",folder("Masters",body("Leaf")),folder("Thugs",body("Jiro")))
	local all={KonohaFolk=folder("KonohaFolk",body("V01"),body("V02")),KonohaRogues=folder("KonohaRogues",body("R1")),NinjaDuelHub=hub}
	env.workspace.FindFirstChild=function(_,n) return all[n] end
	assert(#Menu.people()==16+5 and #Menu.crowd({me})==1+4+16,#Menu.people().." people, "..#Menu.crowd({me}).." for a ray");env.workspace.FindFirstChild=find
	-- a ray stops at whoever it was not told to go through
	local was=env.workspace.Raycast
	env.workspace.Raycast=function(w,from,dir,params)
		if dir.Y>=0 then
			local d=V3(dir.X,0,dir.Z).Unit
			for _,p in others do
				local c=p.Character
				if c and not table.find(params.FilterDescendantsInstances,c) then
					local to=c.HumanoidRootPart.Position-from;local flat=V3(to.X,0,to.Z)
					if flat.Magnitude>.1 and d:Dot(flat.Unit)>.98 and dir.Magnitude>=flat.Magnitude then return {Position=from+d*flat.Magnitude,Distance=flat.Magnitude} end
				end
			end
		end
		return was(w,from,dir,params)
	end
	local host=body("Otsutsuki",V3(400,3,90))
	T.play({{who="The Ōtsutsuki",line="Hm.",model=host}});assert(Lens.holds() and T.lens,"no room among them: the host is not seen")
	run(1.2);local at=Lens.at;assert(at and at.far>=Lens.NEAR,"the lens is against somebody")
	local eye=camera.CFrame.Position;local before=0
	for _,p in others do
		local c=p.Character
		if c then
			local r=c.HumanoidRootPart.Position
			if Menu.beside({r.X,r.Z},{eye.X,eye.Z},{at.floor.X,at.floor.Z})<2 then before+=1;assert(Lens.gone[c],c.Name.." stands before the host") end
		end
	end
	assert(before>=1,"nobody stood before him: the test says nothing")
	T.close();run(1);for _,p in others do assert(not (p.Character and Lens.gone[p.Character]),"he is not given back") end
	table.clear(others);env.workspace.Raycast=was
end)
test("someone who is there answers him to his face: the same page, the lens before the real one, nothing is told to have been seen",function()
	assert(#S.said("A","Win my tournament first. Three duels.")==2 and S.said("A","Win my tournament first. Three duels.")[2].line=="Three duels." and #S.said("A","Choose your kit first.")==1 and #S.said("A","")==0)
	local Play=H.load("Server/StoryPlay")
	for why,text in Play.Words do local q=S.pages(S.said("A",text));assert(#q==1 and #q[1].line>0,why..": "..#q.." pages for one answer") end
	if T.pages then T.take() end;if Lens.holding then Lens.leave() end;screen(1600,900);local me=street()
	local host=body("Otsutsuki",V3(0,3,-14))
	local was=S.speaker;S.speaker=function(who) return if who=="THE ŌTSUTSUKI" then host else nil end
	local sent,hid,may=0,0,true
	local story=setmetatable({send=function() sent+=1 end,root={Visible=false},onHide=function() hid+=1 end,may=function() return may end},S)
	assert(story:answer("TRAINING POST","Drill done!")==false and not T.on(),"a post speaks")
	may=false;assert(story:answer("THE ŌTSUTSUKI",Play.Words.cup)==false,"over a page of the village");may=true
	assert(story:answer("THE ŌTSUTSUKI",Play.Words.cup)==true and story:shown() and story:holds());run(1.2)
	assert(T.name.Text=="The Ōtsutsuki" and T.line.Text=="Win my tournament first." and T.sub.Text=="Three duels.",T.name.Text.." "..T.line.Text.." "..T.sub.Text)
	assert(Lens.at and Lens.at.real==host and Lens.folder==nil and #Lens.bodies==0,"a copy of him beside him");local x=seen(host.HumanoidRootPart.Position);assert(math.abs(x-.79)<.03,"he is at "..x)
	assert(story:answer("THE ŌTSUTSUKI",Play.Words.free)==false,"two answers at once")
	T.press();T.press();assert(not T.on() and hid==1 and sent==0 and not story:shown());run(1);assert(not Lens.holds() and camera.CameraType==env.Enum.CameraType.Custom)
	-- asked again, he answers again; from the other end of the hall he does not
	assert(story:answer("THE ŌTSUTSUKI",Play.Words.taken)==true and T.sub.Text=="Wait your turn.");story:close();run(1);assert(hid==1 and not Lens.holds())
	me.HumanoidRootPart.CFrame+=V3(0,0,60);assert(story:answer("THE ŌTSUTSUKI",Play.Words.cup)==false);S.speaker=was
end)
test("where he stands: never in a wall, the deepest street, the least turn; no room anywhere: no lens",function()
	local function side(turn,room,deep) return {turn=turn,room=room,deep=deep} end
	assert(Lens.best({side(0,9,30),side(90,9,200),side(180,3,200)},0).turn==90 and Lens.best({side(0,9,100),side(90,9,130)},0).turn==0 and Lens.best({side(0,3,200)},0)==nil and Lens.best({side(350,9,50),side(180,9,50)},10).turn==350)
	screen(1600,900);street();walls={{V3(0,0,-1),4}};local host=body("Otsutsuki",V3(400,3,90))
	T.play({{who="A",line="Hm.",model=host}});run(1);assert(Lens.at and Lens.at.floor.Z>-7.1,"he stands in the wall");T.close();run(1)
	-- a house at the end of the street: a longer one beside it; a flight of steps: beside it
	walls={{V3(0,0,-1),40}};T.play({{who="A",line="Hm.",model=host}});run(1);assert(math.abs(Lens.at.floor.X)>1,"the short street");T.close();run(1);walls={}
	level=function(x,z) return if z<-6.8 and math.abs(x)<2 then 3 else 0 end;T.play({{who="A",line="Hm.",model=host}});run(1);assert(math.abs(Lens.at.floor.X)>1 and Lens.at.floor.Y==0,"he stands on the steps");T.close();run(1);level=function() return 0 end
	walls={};for i=0,15 do local a=i*math.pi/8;table.insert(walls,{V3(math.sin(a),0,math.cos(a)),4}) end
	local x=T.play({{who="A",line="Hm.",model=host}});run(.5);assert(x and T.on() and not Lens.holding,"it goes into a wall");T.close();run(.5);walls={}
	-- less motion: at once, and back at once
	player.GetAttribute=function(_,k) return k=="NinjaReducedMotion" end;T.play({{who="A",line="Hm.",model=host}});run(.05);local px=seen(Lens.at.floor);assert(math.abs(px-.79)<.02 and T.line.MaxVisibleGraphemes==-1);T.close();run(.3);assert(not Lens.holds());player.GetAttribute=function() return nil end
end)
print("NinjaDuel someone speaks (DESIGN V8): "..passed.." PASS (headless; the look is a Studio check)")
