-- (DEV 27/12, the DESIGN's V8) The settings (Client/SettingsInk, held by Client/SettingsPanel): made for real on stand-in screen
-- objects (tools/ui/gui) and laid beside the mock-ups' own measures (mesures.json: reglages and its phone); then its rules: what
-- each rope and each pebble does, keys, pad, mouse and finger, the bell, a line to us, him, every window, what is behind the
-- switch; and the mixer that makes the first rope heard (Client/Mixer).
-- How it looks: tools/ui/dessine.py reglages@1600x900 (ND_UI_CAS=dessin, muet, essai, ecrit, seul ; ND_UI_LIGNE), and Studio.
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
local P=H.load("Client/SettingsPanel")
local S=H.load("Client/SettingsInk")
local Blade=H.load("Client/InkBlade")
local Cast=H.load("Client/PageCast")
local F=H.load("Client/FightHud")
local Body=H.load("Client/FightBody")
local UI=H.load("Client/UI")
local Fx=H.load("Client/VfxKit")
local Controls=H.load("Shared/Controls")
local C=H.load("Client/Ink").C
Config.UI4=true
local sounds={};local realSound=K.sound;K.sound=function(what) table.insert(sounds,what) end
local bodies={}
Body.new=function(holder,model,o)
	local b={holder=holder,model=model,o=o,posed=0,alive=true,at=clock,moves=o.moves,moods={}}
	b.cf=o.lens and o.lens(model)
	function b:show(v) self.seen=v end
	function b:pose(t) self.posed+=1;self.t=t end
	function b:mood(m) table.insert(self.moods,m) end
	function b:gone() assert(self.alive,"let go twice");self.alive=false end
	table.insert(bodies,b);return b
end
local function window(w,h) Gui.view={X=w,Y=h};lens.ViewportSize=roblox.Vector2.new(w,h);return Gui.new("ScreenGui",screens) end
local function run(seconds) for _=1,math.ceil(seconds*60-1e-6) do clock+=1/60;for _,fn in frames do fn(1/60) end end;assert(#warned==0,table.concat(warned," / ")) end
local function input(code) return {KeyCode=Enum.KeyCode[code],UserInputType=Enum.UserInputType.Keyboard,Position=V3(0,0,0)} end
local function down(code,typed) H.frame();for _,fn in keys do fn(input(code),typed==true) end end
local function up(code) for _,fn in ends do fn(input(code)) end end
local function press(code,typed) down(code,typed);up(code) end
local function hand(what) last=if what=="touch" then Enum.UserInputType.Touch else {Name=if what=="pad" then "Gamepad1" else "Keyboard"} end
local TEST=false
P.testing=function() return TEST end
-- `o`: hand, values {volume, music, ambience, sensitivity}, dnd (nil: no lobby), test (the test place)
local function open(w,h,o)
	o=o or {}
	for _,l in {frames,keys,moves,ends,bodies,sounds} do table.clear(l) end;table.clear(attributes);Fx.setLow(o.calm==true)
	hand(o.hand or (if h<560 then "touch" else "keys"));TEST=o.test==true
	for k,v in o.values or {} do attributes[P.ATTRIBUTE[k]]=v end
	local got={sent={},calm={},lobby={},controls=0,hidden=0}
	local panel=P.new(UI.kit,window(w,h),function(a,p) table.insert(got.sent,{a,p}) end)
	panel.onCalm=function(on) table.insert(got.calm,on);Fx.setLow(on) end
	panel.onControls=function() got.controls+=1 end
	panel.onHide=function() got.hidden+=1 end
	local lobby=nil
	if o.dnd~=nil then lobby={dnd=o.dnd};function lobby:send(q) table.insert(got.lobby,q);self.dnd=q.on end end
	panel.lobby=function() return lobby end
	panel:show("KONOHA");run(2)
	return panel.page,panel,got,lobby
end
local DRAWN={volume=.8,music=.5,ambience=.65,sensitivity=.94}
local measures=serde.decode("json",fs.readFile("docs/design/systeme/maquettes/a-integrer/mesures.json"))
local function hex(c) return "#"..string.upper(c:ToHex()) end
local function seen(o,root) while o and o~=root do if o.Visible==false then return false end;o=o.Parent end return true end
local function text(t)
	local x=t.AbsolutePosition.X
	if t.TextXAlignment==Enum.TextXAlignment.Center then x+=(t.AbsoluteSize.X-t.TextBounds.X)/2 end
	return {x=x,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y}
end
local function centre(o) local b=Gui.box(o);return b.x+b.w/2,b.y+b.h/2 end
local function sums(p) local out={};for i,q in p.rows do out[i]=q.sum.Text end return table.concat(out," ") end
local function touch(x,y) return {UserInputType=Enum.UserInputType.Touch,KeyCode=Enum.KeyCode.Unknown,Position=V3(x,y,0)} end
local function mouse(x,y,what) return {UserInputType=Enum.UserInputType[what or "MouseButton1"],KeyCode=Enum.KeyCode.Unknown,Position=V3(x,y,0)} end

-- ------------------------------------------------------------------ the mock-ups
test("the two mock-ups: every word, where it is, how large, what colour; the ropes, their beads, the pebbles, the blade, the bell",function()
	for _,phone in {false,true} do
		local name=if phone then "reglages-telephone" else "reglages"
		local p=open(if phone then 844 else 1600,if phone then 390 else 900,{values=DRAWN,dnd=true,test=true})
		assert(sums(p)=="80 50 65 45",sums(p))
		local rows=measures[name].calques
		local n=0
		local by={}
		for _,l in rows do
			if l.genre=="text" then
				local best,far=nil,math.huge
				for _,o in p.root:GetDescendants() do if o:IsA("TextLabel") and o.Text==l.mots and o.TextTransparency<.6 and seen(o,p.root) then
					local b=text(o)
					-- (from where it starts: on a phone the smallest are written at 13, a little wider than drawn)
					local d=math.sqrt(math.min(math.abs(b.x-l.x),math.abs(b.x+b.w/2-l.x-l.l/2))^2+(b.y+b.h/2-l.y-l.h/2)^2);if d<far then best,far=o,d end
				end end
				assert(best,name.." does not say « "..l.mots.." »")
				assert(far<=(if #l.mots==1 then 3.6 else 3),string.format("%s: « %s » is %.1f px away",name,l.mots,far)) -- (a key's letter is in the middle of its key)
				assert(math.abs(best.TextSize-math.max(l.corps*F.EM,13))<=1.1 and hex(best.TextColor3)==l.couleur,name..": "..l.mots.." is "..best.TextSize.." "..hex(best.TextColor3))
				n+=1
			else local k=(l.dans or "").."/"..l.calque;by[k]=by[k] or l end
		end
		assert(n==(if phone then 14 else 19),n.." words")
		local function near(what,o,l,slack) local x,y=centre(o);assert(l,"the mock-up has no "..what);assert(math.abs(x-l.x-l.l/2)<=(slack or 2) and math.abs(y-l.y-l.h/2)<=(slack or 2),string.format("%s: %s at %.1f %.1f, not %.1f %.1f",name,what,x,y,l.x+l.l/2,l.y+l.h/2)) end
		for i,q in p.rows do
			local g="corde "..S.ROPES[i].name.."/"
			near("the bead of "..S.ROPES[i].name,q.bead,by[g.."le grain"],1);assert(math.abs(Gui.box(q.bead).w-by[g.."le grain"].l)<=1)
			near("its rope",q.rope,by[g.."la corde"],4);near("what is set",q.set,by[g.."ce qu'il a mis"],4);assert(math.abs(Gui.box(q.set).w-by[g.."ce qu'il a mis"].l)<=8)
			near("its sign",q.icon,by[g.."icone "..({"settings","wind","players","here"})[i]],4)
			assert(hex(q.rope.ImageColor3)=="#42507F" and hex(q.set.ImageColor3)=="#F3EAD8")
			assert((q.mark.ImageTransparency<.02)==(i==1),"the red is on "..i)
		end
		near("the red",p.rows[1].mark,by["corde Sound/trait"],3);assert(hex(p.rows[1].mark.ImageColor3)=="#E84B3C")
		near("the first pebble",p.pebbles[1].disc,by["choix Calm screen/galet"],1.5);near("the second",p.pebbles[2].disc,by["choix Do not disturb/galet"],2.6)
		assert(p.pebbles[2].tick.ImageTransparency<.02 and p.pebbles[1].tick.ImageTransparency>.98 and hex(p.pebbles[2].disc.ImageColor3)=="#F3EAD8" and hex(p.pebbles[1].disc.ImageColor3)==hex(S.OFF))
		-- the blade at the head and at the foot; the brush and the bell in the corner
		local h=if phone then 390 else 900
		local g=by["/la lame"];assert(math.abs(p.cut.edge(0)-g.x-g.l)<=1.5 and math.abs(p.cut.edge(h)-by["/la nuit"].x)<=1.5,"the blade goes from "..p.cut.edge(0).." to "..p.cut.edge(h))
		near("the brush",p.cut.brush,by["/coup de pinceau"],2);near("the bell",p.bell,by["/la cloche"],2);assert(math.abs(Gui.box(p.bell).w-by["/la cloche"].l)<=1)
		-- (it hangs from its knot: the middle of the frame that turns)
		local x,y=centre(p.hang);local b=Gui.box(p.bell);assert(math.abs(x-b.x-b.w*S.PIVOT[1])<=1 and math.abs(y-b.y-b.h*S.PIVOT[2])<=1,string.format("it hangs from %.1f %.1f, its knot is at %.1f %.1f",x,y,b.x+b.w*S.PIVOT[1],b.y+b.h*S.PIVOT[2]))
		p.panel:hide()
	end
end)

-- ------------------------------------------------------------------ what it sets
test("a value and its place on the rope: there and back; the camera's own speed is in the middle",function()
	for _,k in {"volume","music","ambience","sensitivity"} do
		local lo,hi=P.LIMITS[k][1],P.LIMITS[k][2]
		assert(math.abs(P.place(k,lo))<1e-9 and math.abs(P.place(k,hi)-1)<1e-9 and math.abs(P.placed(k,0)-lo)<1e-9 and math.abs(P.placed(k,1)-hi)<1e-9,k)
		local last_=-1;for i=0,20 do local v=P.placed(k,i/20);assert(v>last_ and math.abs(P.place(k,v)-i/20)<1e-9,k.." at "..i);last_=v end
		assert(P.placed(k,-3)==P.placed(k,0) and P.placed(k,9)==P.placed(k,1))
	end
	assert(P.place("sensitivity",1)==.5 and P.placed("sensitivity",.5)==1)
	assert(S.snap(.43)==.45 and S.snap(.42)==.4 and S.snap(-1)==0 and S.snap(2)==1 and S.said(.45)=="45" and S.said(0)=="0" and S.said(1)=="100")
	-- the bell: it swings both ways, less and less, more when it is louder, then hangs
	local function most(loud,from,to) local m,l=0,0;for i=0,100 do local a=S.swing(from+(to-from)*i/100,loud);m=math.max(m,a);l=math.min(l,a) end return m,l end
	local a,b=most(1,0,1);assert(a>8 and b<-4);local c=most(.1,0,1);assert(c>1.5 and c<a*.6);local d=most(1,2.5,3.5);assert(d<.2);assert(S.swing(9,1)==0 and S.swing(-1,1)==0)
	assert(S.hears("volume",0)=="look" and select(2,S.hears("volume",0))==nil and S.hears("volume",1)=="focus" and select(2,S.hears("volume",.5))~=nil and select(2,S.hears("music",1))==nil)
	assert(S.told_(1,nil,"keys")=="Left and right pull the rope" and S.told_(5,true,"keys")=="Enter turns it off" and S.told_(6,false,"pad")==Controls.face("A").." turns it on" and S.told_(1,nil,"touch")=="")
end)
test("keys: a line, a rope pulled a step at a time, on when it is held; Enter turns a pebble and rings the bell; typed, nothing",function()
	local p,panel,got,lobby=open(1600,900,{values={volume=.5},dnd=false})
	assert(p.at==1 and p.hint.Text=="Left and right pull the rope")
	press("Right");run(.3);assert(sums(p)=="55 100 100 50" and attributes.NinjaVolume==.55,sums(p));press("Left");press("Left");run(.3);assert(attributes.NinjaVolume==.45 and p.rows[1].sum.Text=="45")
	-- (let go, the bell says it; he listens)
	assert(table.find(sounds,"bell"),"nothing rings");local b=bodies[1];assert(#b.moods>=1 and b.moves[1][1]=="ListenOn");run(2.5);assert(b.moods[#b.moods]=="look","he keeps the face he had for the bell")
	-- held: once, then after a while on and on; let go, no more
	table.clear(sounds);down("Right");run(.3);assert(attributes.NinjaVolume==.5,"one press is "..attributes.NinjaVolume);run(.3);local v=attributes.NinjaVolume;assert(v>.6 and v<.85,"held it is "..v);assert(not table.find(sounds,"bell"),"it rings while it is pulled");down("LeftShift");up("LeftShift");run(.2);assert(attributes.NinjaVolume>v,"another key let go stops it");v=attributes.NinjaVolume;up("Right");assert(table.find(sounds,"bell"));run(.5);assert(attributes.NinjaVolume==v)
	down("Right");run(3);assert(attributes.NinjaVolume==1);up("Right");down("Left");run(4);assert(attributes.NinjaVolume==0);table.clear(sounds);up("Left");assert(not table.find(sounds,"bell"),"a mute bell rings");assert(b.moods[#b.moods]=="look")
	-- the others
	press("Down");run(.3);assert(p.at==2 and p.rows[2].mark.ImageTransparency<.02 and p.rows[1].mark.ImageTransparency>.98 and Gui.box(p.rows[2].bead).w>Gui.box(p.rows[1].bead).w+8)
	press("A");assert(attributes.NinjaMusicVolume==.95);press("S");press("D");assert(p.at==3 and attributes.NinjaAmbienceVolume==nil,"it is written though nothing changed");press("A");press("A");press("D");assert(attributes.NinjaAmbienceVolume==.95);press("S");press("Left");assert(p.at==4 and attributes.NinjaCameraSensitivity==.94,tostring(attributes.NinjaCameraSensitivity))
	press("Return");assert(#got.calm==0)
	press("Down");run(.2);assert(p.at==5 and p.hint.Text=="Enter turns it on");press("Return");run(.4);assert(#got.calm==1 and got.calm[1]==true and p.pebbles[1].tick.ImageTransparency<.02 and p.hint.Text=="Enter turns it off");assert(Gui.box(p.pebbles[1].disc).w>Gui.box(p.pebbles[2].disc).w+3 and hex(p.pebbles[1].sub.TextColor3)=="#F3EAD8" and hex(p.pebbles[2].sub.TextColor3)==hex(S.PALE),"nothing says which pebble he is at")
	press("Left");run(.3);assert(got.calm[2]==false and not Fx.calm);press("Left");assert(#got.calm==2,"off twice");press("Right");assert(got.calm[3]==true)
	press("Down");press("Return");run(.4);assert(p.at==6 and #got.lobby==1 and got.lobby[1].op=="dnd" and got.lobby[1].on==true and lobby.dnd and p.pebbles[2].tick.ImageTransparency<.02)
	press("Down");assert(p.at==6);for _=1,9 do press("Up") end;assert(p.at==1)
	-- what he asked for is said at once; what the village answers later is what is shown
	lobby.dnd=false;run(.5);assert(p.pebbles[2].tick.ImageTransparency>.98,"it says he is left alone, and he is not")
	local send=lobby.send;lobby.send=function() end;for _=1,5 do press("Down") end;press("Return");run(.2);assert(p.pebbles[2].tick.ImageTransparency<.05,"the pebble waits for the village");run(1);assert(p.pebbles[2].tick.ImageTransparency<.02)
	run(P.ANSWER);assert(p.pebbles[2].tick.ImageTransparency>.98,"the village never answered: it still says so")
	press("Return");run(.2);lobby.dnd=true;run(.2);lobby.dnd=false;run(.4);assert(p.pebbles[2].tick.ImageTransparency>.98,"once answered, it is the village that says");lobby.send=send;for _=1,5 do press("Up") end
	local v0=attributes.NinjaVolume;press("Right",true);press("Down",true);press("Return",true);assert(attributes.NinjaVolume==v0 and p.at==1,"typed in the chat")
	-- the controls; the way out
	press("X");assert(got.controls==1 and not panel:shown() and got.hidden==1);panel:show();run(1);press("Y");run(.2);assert(not p.writing,"a problem can be told outside the test place");press("Escape");assert(not panel:shown() and got.hidden==2)
	for _,k in {"B","N"} do panel:show();run(1);press(k,true);assert(panel:shown(),"typed in the chat, "..k.." closes it");press(k);assert(not panel:shown(),k.." does not go back: over a duel nobody else hears it") end
end)
test("a mouse, a finger: the bead is where it is pressed and follows; let go, the bell; a pad: the stick, A, X, B",function()
	local p,panel,got=open(1600,900,{dnd=false})
	local q=p.rows[1]
	local function at(v) return q.from+q.long*v end
	q.button.InputBegan:Fire(mouse(at(.3),q.y));run(.4);assert(attributes.NinjaVolume==.3 and q.sum.Text=="30" and math.abs(({centre(q.bead)})[1]-at(.3))<2,"the bead is not under the mouse")
	for _,fn in moves do fn(mouse(at(.62),q.y+80,"MouseMovement")) end;assert(attributes.NinjaVolume==.6 and not table.find(sounds,"bell"));for _,fn in moves do fn(mouse(at(3),q.y,"MouseMovement")) end;assert(attributes.NinjaVolume==1)
	for _,fn in ends do fn(mouse(at(3),q.y)) end;assert(table.find(sounds,"bell"));for _,fn in moves do fn(mouse(at(.1),q.y,"MouseMovement")) end;assert(attributes.NinjaVolume==1,"it follows a mouse that is up")
	-- another one: it is the one he is at, and the bell keeps still (it is the first one's)
	run(5);table.clear(sounds);assert(p.hang.Rotation==0)
	q=p.rows[3];q.button.InputBegan:Fire(mouse(at(.5),q.y));assert(p.at==3 and attributes.NinjaAmbienceVolume==.5);for _,fn in ends do fn(mouse(at(.5),q.y)) end;run(.3);assert(p.hang.Rotation==0 and not table.find(sounds,"bell"),"the street rings the bell")
	-- (as far as it is loud)
	local function leans(v) q=p.rows[1];q.button.InputBegan:Fire(mouse(at(v),q.y));for _,fn in ends do fn(mouse(at(v),q.y)) end;local most=0;for _=1,60 do run(1/60);most=math.max(most,math.abs(p.hang.Rotation)) end;return most end
	local low,loud=leans(.1),leans(1);assert(low>1.5 and loud>low*1.6,low.." then "..loud)
	p.pebbles[1].button.Activated:Fire();run(.3);assert(p.at==5 and got.calm[1]==true);p.pebbles[2].button.Activated:Fire();assert(p.at==6 and got.lobby[1].on==true)
	p.keys.button.Activated:Fire();assert(got.controls==1 and not panel:shown())
	-- a phone
	p,panel=open(844,390,{dnd=true});q=p.rows[2]
	q.button.InputBegan:Fire(touch(at(.9),q.y));for _,fn in moves do fn(touch(at(.2),q.y)) end;for _,fn in ends do fn(touch(at(.2),q.y)) end;run(.4);assert(attributes.NinjaMusicVolume==.2 and q.sum.Text=="20")
	assert(p.keys.word.Text=="What each button does" and not p.keys.key.cap.Visible and p.hint.Text=="");p.home.button.Activated:Fire();assert(not panel:shown())
	-- a pad
	p,panel,got=open(1600,900,{hand="pad",dnd=false})
	assert(p:first()==p.button and p.home.key.text.Text==Controls.face("B") and p.keys.key.text.Text==Controls.face("X"))
	local function stick(x,y) for _,fn in moves do fn({UserInputType=Enum.UserInputType.Gamepad1,KeyCode=Enum.KeyCode.Thumbstick1,Position=V3(x,y,0)}) end end
	stick(0,-1);stick(0,-1);assert(p.at==2,"a held stick runs down");stick(0,0);stick(-1,0);assert(attributes.NinjaMusicVolume==.95);run(.6);assert(attributes.NinjaMusicVolume<.85);stick(0,0);local v=attributes.NinjaMusicVolume;run(.5);assert(attributes.NinjaMusicVolume==v)
	down("DPadDown");down("DPadDown");down("DPadDown");assert(p.at==5);run(.1);local b=Gui.box(p.button);local l=Gui.box(p.pebbles[1].button);assert(p.button.Visible and b.x==l.x and b.y==l.y);p.button.Activated:Fire();assert(got.calm[1]==true)
	down("ButtonY");assert(not p.writing,"a problem can be told outside the test place");down("ButtonX");assert(got.controls==1);panel:show();run(1);down("ButtonB");assert(not panel:shown())
end)
test("what was set before is where he left it; the camera's own speed is told to Roblox; a line with nothing behind it is not there",function()
	local p,panel=open(1600,900,{values={volume=.25,sensitivity=2}});assert(sums(p)=="25 100 100 100",sums(p))
	-- (no lobby: one pebble, five lines; not the test place: nothing to tell us)
	assert(p:lines()==5 and not p.pebbles[2].name.Visible and not p.pebbles[2].button.Visible and not p.tell.word.Visible and not p.tell.button.Visible)
	for _=1,9 do press("Down") end;assert(p.at==5);panel:hide();attributes.NinjaVolume=.9;panel:show();run(1.5);assert(sums(p)=="90 100 100 100" and p.at==1);panel:hide()
end)
test("a line to us, on the test place: nothing empty is sent; sent once, with where he was; he is thanked",function()
	local p,panel,got=open(1600,900,{dnd=false,test=true})
	assert(p.tell.word.Visible and p.tell.key.text.Text=="Y");press("Y");run(.4);assert(p.writing and p.note.Visible and p.rows[1].name.TextTransparency>.98 and not p.rows[1].button.Visible and not p.keys.button.Visible and p.hint.Text=="")
	-- (what he types moves nothing of the page)
	p.field.Text="I fell";for _,k in {"Right","Down","Return","X","Y","ButtonX","ButtonY","DPadDown"} do press(k) end;run(.2);assert(p.at==1 and attributes.NinjaVolume==nil and got.controls==0 and panel:shown() and p.field.Text=="I fell","a key beside the line does something of the page");p.field.Text=""
	p.sendButton.Activated:Fire();p.field.Text="   ";p.sendButton.Activated:Fire();assert(#got.sent==0 and p.writing)
	p.field.Text="  I fell through the roof  ";p.sendButton.Activated:Fire();assert(#got.sent==1 and got.sent[1][1]=="Report" and got.sent[1][2].text=="I fell through the roof" and got.sent[1][2].where=="KONOHA" and not p.writing)
	run(.4);assert(p.hint.Text=="Got it. Thank you!" and p.rows[1].name.TextTransparency<.02);run(S.THANKS+.3);assert(p.hint.Text=="Left and right pull the rope")
	-- back closes the line first
	press("Y");run(.2);assert(p.field.Text=="");p.noButton.Activated:Fire();assert(not p.writing);press("Y");panel:back();assert(not p.writing and panel:shown());panel:back();assert(not panel:shown());assert(#got.sent==1)
	p,panel=open(844,390,{test=true});p.tell.button.Activated:Fire();run(.3);assert(p.writing);panel:hide();run(.5);panel:show();run(1);assert(not p.writing and p.rows[1].button.Visible,"it opens on what he was writing");panel:hide()
end)
test("him: one of him in front of the street, his own body out of it; both as they were when it closes",function()
	local head=me:FindFirstChild("Head");head.LocalTransparencyModifier=0
	local p,panel=open(1600,900,{dnd=false});assert(#bodies==1 and bodies[1].alive and bodies[1].seen>.98 and bodies[1].moves[1][1]=="Listen" and head.LocalTransparencyModifier==1 and decal.Transparency==1,"two of him")
	-- (seen from the side of the hand at his ear: his face to the ropes)
	assert(S.TURN<0);panel:hide();assert(head.LocalTransparencyModifier==0 and decal.Transparency==0,"he is gone from the street");run(.6);assert(not bodies[1].alive and not p.root.Visible and not p.ground.Visible)
	-- nobody there yet: the page without him
	player.Character=nil;panel:show();run(1);assert(#bodies==1 and p.rows[1].name.TextTransparency<.02);panel:hide();run(.6);player.Character=me
	-- closed at once, opened at once
	panel:show();run(.05);panel:hide();run(.05);panel:show();run(1);assert(p.root.Visible and bodies[#bodies].alive);local alive=0;for _,b in bodies do if b.alive then alive+=1 end end;assert(alive==1);panel:hide();run(.5)
end)

-- ------------------------------------------------------------------ windows
test("at every window, every line: all inside, apart, right of the blade, readable, under a thumb",function()
	for _,s in {{1600,900,0},{800,600,140},{1280,720,162},{1920,1080,162},{2560,1080,162},{1292,860,162},{1024,768,140},{1194,834,140},{844,390,0},{844,390,104},{932,430,104},{667,375,104},{640,360,104},{568,320,104}} do
		for _,what in {"keys","touch","pad"} do
			if s[2]<560 and what~="touch" then continue end
			bar=s[3]
			local p,panel=open(s[1],s[2],{hand=what,values={volume=1,music=1,ambience=1,sensitivity=2},dnd=true,test=true,calm=true})
			for state=1,7 do
				if state>1 and state<=6 then p:move(1) elseif state==7 then p:write(true);p.field.Text="x" end
				run(.5)
				local at=s[1].."x"..s[2].." "..what.." "..state
				local boxes={}
				local function add(name,t) if seen(t,p.root) and t.Text~="" and t.TextTransparency<.6 then local q=text(t);assert(t.TextSize>=13,at..": « "..name.." » is "..t.TextSize);table.insert(boxes,{name,q.x,q.y+q.h*.14,q.x+q.w,q.y+q.h*.9}) end end
				local function box(name,o,k) if seen(o,p.root) and (o:IsA("ImageLabel") and o.ImageTransparency<.6 or o:IsA("Frame") and o.BackgroundTransparency<.6) then local b=Gui.box(o);k=k or 0;table.insert(boxes,{name,b.x+k,b.y+k,b.x+b.w-k,b.y+b.h-k}) end end
				for i,q in p.rows do add(q.name.Text,q.name);add("sum "..i,q.sum);box("sign "..i,q.icon,0);box("bead "..i,q.bead,1) end
				for i,q in p.pebbles do add(q.name.Text,q.name);add("sub "..i,q.sub);box("pebble "..i,q.disc,1) end
				for _,k in {p.keys.key,p.tell.key,p.home.key} do if seen(k.cap,p.root) then assert(k.text.TextSize>=13,at..": a key's letter is "..k.text.TextSize) end end;add("keys",p.keys.word);add("tell",p.tell.word);add("back",p.home.word);add("hint",p.hint);box("X",p.keys.key.cap);box("Y",p.tell.key.cap);box("B",p.home.key.cap)
				if state==7 then add("asks",p.asks);add("send",p.redWord);add("no",p.no);local f=Gui.box(p.field);table.insert(boxes,{"field",f.x,f.y,f.x+f.w,f.y+f.h}) end
				local b=Gui.box(p.title.gui);table.insert(boxes,{"title",b.x,b.y+2,b.x+p.title.width,b.y+p.title.cap})
				for k,m in boxes do
					assert(m[2]>=0 and m[4]<=s[1]+.5 and m[3]>=0 and m[5]<=s[2]+.5,string.format("%s: « %s » leaves the screen (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5]))
					assert(m[2]>=p.cut.edge(m[3])-1,string.format("%s: « %s » begins at %.0f, the blade is at %.0f",at,m[1],m[2],p.cut.edge(m[3])))
					for j=k+1,#boxes do local n=boxes[j];assert(m[4]<=n[2]+.5 or n[4]<=m[2]+.5 or m[5]<=n[3]+.5 or n[5]<=m[3]+.5,string.format("%s: « %s » (%.0f %.0f %.0f %.0f) on « %s » (%.0f %.0f %.0f %.0f)",at,m[1],m[2],m[3],m[4],m[5],n[1],n[2],n[3],n[4],n[5])) end
				end
				-- what is pressed: as large as a thumb, none on another's
				local pressed={}
				for _,o in p.root:GetDescendants() do if o:IsA("TextButton") and o~=p.button and seen(o,p.root) then local q=Gui.box(o);assert(q.w>=44 and q.h>=43.5,at..": "..o.Name.." is "..q.w.." by "..q.h);table.insert(pressed,{o.Name,q}) end end
				assert(#pressed==(if state==7 then (if s[2]<560 then 3 else 2) else 9) or #pressed>=2,#pressed.." buttons")
				for k,m in pressed do for j=k+1,#pressed do local a,c=m[2],pressed[j][2];assert(a.x+a.w<=c.x+1 or c.x+c.w<=a.x+1 or a.y+a.h<=c.y+2.5 or c.y+c.h<=a.y+2.5,string.format("%s: %s is under %s",at,m[1],pressed[j][1])) end end
				for i,q in p.rows do if seen(q.icon,p.root) then assert(Gui.box(q.icon).w>=20,at..": the sign of "..q.name.Text.." is "..Gui.box(q.icon).w) end end
				assert(p.home.button.Visible==not (state==7 and what=="keys") and (s[2]<560 or p.home.word.Visible==p.home.button.Visible),at..": the way back")
				if s[2]<560 then local d=Gui.box(p.arrow.disc);assert(d.x>=bar and d.y>=0,at..": the way back is under Roblox's buttons") end
			end
			panel:hide()
		end
	end
	bar=0
end)
test("reduced motion: all of it at once; still, a frame writes nothing but him; opened again it makes nothing more",function()
	attributes.NinjaReducedMotion=true
	local p,panel=open(1600,900,{values=DRAWN});attributes.NinjaReducedMotion=true;panel:hide();panel:show();run(2/60);assert(p.rows[4].name.TextTransparency<.01 and math.abs(p.rows[1].x.x-.8)<.01 and p.title.gui.Visible and sums(p)=="80 50 65 45","it comes in steps");run(.5);assert(bodies[#bodies].t==99);p:rings(1);run(.2);assert(p.hang.Rotation==0,"the bell swings");panel:hide();assert(not p.root.Visible)
	attributes.NinjaReducedMotion=nil
	p,panel=open(1600,900,{values=DRAWN,dnd=true});run(4)
	local one=roblox.UDim2.fromOffset(1,1)
	p.rows[2].name.TextTransparency=.5;p.rows[1].bead.Size=one;p.pebbles[1].disc.Size=one;p.cut.brush.ImageTransparency=.5;p.title.gui.Visible=false;p.hang.Rotation=7
	local n=bodies[1].posed;run(1);assert(bodies[1].posed>=n+55,"he stands still")
	assert(p.rows[2].name.TextTransparency==.5 and p.rows[1].bead.Size==one and p.pebbles[1].disc.Size==one and p.cut.brush.ImageTransparency==.5 and p.title.gui.Visible==false and p.hang.Rotation==7,"it writes the same thing again every frame")
	press("Right");run(.3);assert(p.rows[1].bead.Size~=one and p.title.gui.Visible and math.abs(p.hang.Rotation)>.5)
	run(5);assert(p.hang.Rotation==0,"the bell never stops")
	local function count() local k=0;local function all(o) for _,c in o:GetChildren() do k+=1;all(c) end end;all(p.root);all(p.ground);return k end
	panel:hide();run(1);panel:show();run(2);local k=count();for _=1,6 do panel:hide();run(.5);panel:show();run(1.4) end;assert(count()<=k+2,"it grows: "..k.." then "..count());panel:hide();run(1)
end)

-- ------------------------------------------------------------------ who holds it, what it does
test("behind the switch: the card he knew, the same values; the village hears B, a pad knows where to start",function()
	local p,panel=open(1600,900,{dnd=false});assert(panel:shown() and not panel.root.Visible and panel.page==p);panel:hide()
	Config.UI4=false
	local ok,err=pcall(function() panel:show("KONOHA");assert(panel.root.Visible and not p:shown() and panel:shown());panel:set("volume",-1);assert(attributes.NinjaVolume==.9 and panel.volumeText.Text=="90%");panel:set("sensitivity",1);assert(attributes.NinjaCameraSensitivity==1.2);panel:back();assert(not panel:shown()) end)
	Config.UI4=true;assert(ok,err)
	panel:show();run(1);assert(sums(p)=="90 100 100 60",sums(p));panel:hide()
	local hub=fs.readFile("src/Client/HubClient.luau");assert(string.find(hub,"if ui.settings and ui.settings.page and ui.settings.page:shown() then ui.settings:back() return true end",1,true))
	assert(string.find((fs.readFile("src/Client/Main.client.luau")..fs.readFile("src/Client/PadPages.luau")),"ui.settings.page:first()",1,true))
	local Skin=H.load("Client/InkSkin");assert(Skin.OWN.SettingsPage and Skin.OWN.SettingsGround)
	-- the two that turn the calm screen are the same (Client/UI)
	local ui=fs.readFile("src/Client/UI.luau");assert(string.find(ui,"panel.onCalm=function(low) self:calm(low) end",1,true) and string.find(ui,"self:calm(low)\n\t\t\treturn if low",1,true))
end)
test("the bell is a sound the bank knows, in the group the first rope moves (the mixer itself: tests/Soundscape)",function()
	assert(K.SOUND.bell and string.match(K.SOUND.bell.id,"^rbxassetid://%d+$") and K.SOUND.bell.id==H.load("Shared/SoundBank").Gains.news.id)
	assert(string.find(fs.readFile("src/Client/PageKit.luau"),'require(script.Parent.Mixer).group("NinjaSounds")',1,true))
end)
for line in Gui.refused do assert(not string.find(line,"no such property",1,true),"Roblox would refuse "..line) end
print("PASS "..passed.." checks of the settings")
