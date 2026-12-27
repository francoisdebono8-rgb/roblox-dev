-- (DEV 26/12, the DESIGN's V8) Someone wants to fight him (Client/InviteInk): the linen against the mock-up's (mesures.json:
-- defi and its phone), how it comes, burns and goes, what answers it with keys, a pad, a finger, in the village, over a page
-- and in a duel, and where it never stands; with the real panel that decides who may ask (Client/LobbyPanel). Off, its card.
-- The look: tools/ui/dessine.py invitation@1600x900.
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
local bar=0 -- where Roblox's own buttons end
local player={DisplayName="ForgeStudio",UserId=1,WaitForChild=function() return screens end,GetAttribute=function() return nil end}
local her=nil -- the one who asks, when she stands in the same village
env.workspace.CurrentCamera=Gui.new("Camera")
env.game={GetService=function(_,name)
	if name=="Players" then return {LocalPlayer=player,GetPlayerByUserId=function(_,id) return if id==5 then her else nil end} end
	if name=="Lighting" then return lighting end
	if name=="UserInputService" then return {InputBegan=keys,GetLastInputType=function() return last end,TouchEnabled=false} end
	if name=="ProximityPromptService" then return {PromptShown=shown,PromptHidden=hidden} end
	if name=="RunService" then return {IsStudio=function() return false end,RenderStepped={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end},Heartbeat={Connect=function(_,fn) table.insert(frames,fn);return {Disconnect=function() end} end}} end
	if name=="GuiService" then return {TopbarInset=roblox.Rect.new(bar,0,1600,58)} end
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Say=H.load("Client/Say")
local V=H.load("Client/InviteInk")
local P=H.load("Client/LobbyPanel")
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

-- the panel, bare: who asks, and what an answer sends
local sent={}
local function panel()
	local q=setmetatable({players={},blocked={},statusBox={},statusText={},cancelButton={},inviteCard={Visible=false},inviteText={},inviteSub={},acceptButton={},timer={},kit={palette={}},ui={},phase="Selection",
		remote={FireServer=function(_,d) table.insert(sent,d) end}},P)
	q.overlay={Visible=false}
	return q
end
local p=panel()
local serial=0
local function ask(from,more)
	serial+=1;table.clear(sent)
	local d={kind="invite",id="i"..serial,from=from or "Mimi_Lune",fromId=5,fighter="Leaf",remaining=20}
	for k,v in more or {} do d[k]=v end
	p:receive(d);run(1/30)
	return d
end
local function press(code,processed) H.frame();local input={KeyCode=env.Enum.KeyCode[code]};keys:Fire(input,processed==true);p:key(input,processed==true) end
local function clean() p.invite=nil;p:drawInvite();run(.4);Say.clear();run(.3) end
-- a point of the linen as it is on the screen, before its lean (the linen's own corner is 0,0)
local function from(g) local b,s=Gui.box(g),Gui.box(V.strip);return {x=b.x-s.x,y=b.y-s.y,w=b.w,h=b.h} end

test("the mock-up's linen, on a computer and on a phone: each word, the head's disc, the red, the time left",function()
	her={Character={FindFirstChild=function(_,n) return if n=="Head" then {} else nil end},GetAttribute=function(_,k) return if k=="NinjaRank" then "GENIN" else nil end}
	for _,s in {{"defi",1600,900,64,64},{"defi-telephone",844,390,20,14,true}} do
		local page,w,h,x0,y0=s[1],s[2],s[3],s[4],s[5]
		screen(w,h,s[6]);ask();run(.6)
		assert(V.strip.Visible and V.strip.Rotation==-.9 and p.inviteCard.Visible==false,"the old card")
		local u=V.at.u
		if h<500 then assert(math.abs(u-1)<.001 and math.abs(V.at.x-20)<.6 and math.abs(V.at.y-14)<.6,"a phone's place: "..V.at.x.." "..V.at.y) end
		-- (the mock-up's measures are taken once it leans: turned back round its corner)
		local a=math.rad(.9)
		local function back(l) local cx,cy=l.x+l.l/2-x0,l.y+l.h/2-y0;return {x=cx*math.cos(a)-cy*math.sin(a),y=cx*math.sin(a)+cy*math.cos(a)} end
		local words,shapes={},{}
		for _,l in inside(page,"le defi") do if l.genre=="text" then table.insert(words,l) else shapes[l.calque]=l end end
		local mine={{V.title},{V.sub},{V.yes,"Fight her"},{V.no}}
		local n=0
		for _,l in words do
			if l.mots=="E" or l.mots=="X" then
				local key=if l.mots=="E" then V.yesKey else V.noKey
				assert(key.cap.Visible and key.text.Text==l.mots and hex(key.text.TextColor3)==l.couleur)
				continue
			end
			n+=1
			local g=mine[n][1];local b=from(g);local c=back(l)
			assert(hex(g.TextColor3)==(if l.couleur=="#fff" then "#FFFFFF" else l.couleur),l.mots..": "..hex(g.TextColor3))
			assert(math.abs(g.TextSize-l.corps*1.21*u)<=.6,l.mots..": "..g.TextSize)
			-- (« Fight her »: the game does not know who asks; the same middle)
			if mine[n][2] then assert(l.mots==mine[n][2] and g.Text=="Fight");near(l.mots,{x=b.x+b.w/2,y=b.y+b.h/2},{x=c.x*u,y=c.y*u},3)
			else assert(g.Text==l.mots,g.Text);near(l.mots,{x=b.x,y=b.y+b.h/2,w=b.w},{x=(c.x-l.l/2)*u,y=c.y*u,w=l.l*u},4) end
		end
		assert(n==4,"the mock-up has other words")
		for name,g in {galet=V.disc,trait=V.go,fond=V.bar.back} do local c,b=back(shapes[name]),from(g);near(name,{x=b.x+b.w/2,y=b.y+b.h/2},{x=c.x*u,y=c.y*u},4) end
		assert(hex(V.go.ImageColor3)=="#E84B3C" and hex(V.disc.ImageColor3)=="#8FA3DA" and hex(V.bar.fill.ImageColor3)=="#17181C" and hex(V.bar.back.ImageColor3)==shapes.fond.couleur)
		assert(hex(V.linen.body.ImageColor3)==shapes["pan de lin"].couleur and hex(V.shade.body.ImageColor3)==shapes.ombre.couleur)
		-- the linen's own edges are the mock-up's, whatever the picture has round them
		local A,B=H.load("Client/InkPan").parts(0,0,V.at.w,V.at.h)
		assert(A[1]<0 and A[2]<0 and A[1]+A[3]>V.at.w and B[2]>A[2] and A[2]+A[4]>=B[2] and math.abs(B[2]+(124.6-104)*V.at.w/629.5-V.at.h)<.5,"its torn foot")
		assert(V.yesKey.cap.Visible==(h>500))
		clean()
	end
end)
test("it comes from the left, burns out, and goes back; meanwhile the goal waits and what he is told goes under it",function()
	screen(1600,900);ask();local at=V.strip.Position.X.Offset;assert(at<0 and V.title.TextTransparency>.9,"it is there at once")
	run(.5);assert(math.abs(V.strip.Position.X.Offset-V.home.X)<=1 and V.title.TextTransparency==0 and V.yes.TextTransparency==0)
	assert(calls.invite==true and Say.claim=="invite","the goal is read under it")
	local came=V.came;p:drawInvite();run(.1);assert(V.came==came and V.q,"it comes a second time")
	Say.say("players","Sumi left");run(.4);assert(words()=="Sumi left" and Gui.box(Say.stroke).y>=V.at.y+V.at.h-14*V.at.u,"one over the other")
	run(4.4);assert(not words());local part=V.bar.part;run(5);assert(V.bar.part<part-.2 and math.abs(V.bar.part-(p.invite.until_-clock)/20)<.02,"its time does not burn")
	run(9);p:tickTimer();run(.05);assert(V.strip.Visible);run(1);p:tickTimer();run(.4)
	assert(not V.strip.Visible and p.invite==nil and calls.invite==false and Say.claim==nil and Say.below==nil,"it stays after its time")
	Say.say("players","Sumi left");run(.4);assert(Gui.box(Say.stroke).y<120,"the goal's line is not given back");clean()
end)
test("E accepts, X refuses, once; E is left to people; a pad's crosses; a finger presses; his dash refuses nobody",function()
	screen(1600,900)
	local d=ask();run(.3);press("E");assert(#sent==1 and sent[1].op=="answer" and sent[1].id==d.id and sent[1].accept==true);run(.3);press("E");press("X");assert(#sent==1 and not V.strip.Visible)
	d=ask();run(.3);press("X");assert(#sent==1 and sent[1].accept==false);run(.3)
	-- (Enter and Backspace still do)
	ask();run(.3);press("Return");assert(#sent==1 and sent[1].accept==true and p.ui.keyAnsweredAt~=nil);run(.3);ask();run(.3);press("Backspace");assert(#sent==1 and sent[1].accept==false);run(.3)
	-- someone to speak to: E is theirs, and it is written
	local prompt={Parent=true,Enabled=true};shown:Fire(prompt)
	ask();run(.3);assert(V.yesKey.text.Text=="Enter" and V.noKey.text.Text=="X");press("E");assert(#sent==0,"E answers over someone's head")
	local cap,word=from(V.yesKey.cap),from(V.yes);assert(word.x>=cap.x+cap.w,"the key over its word")
	hidden:Fire(prompt);run(.1);assert(V.yesKey.text.Text=="E");press("E",true);assert(#sent==0,"a key he types with");press("E");assert(#sent==1);run(.3)
	-- a pad
	last={Name="Gamepad1"};ask();run(.3);assert(V.yesKey.text.Text=="→" and V.noKey.text.Text=="←");press("ButtonB");assert(#sent==0,"his dash refuses");press("DPadLeft");assert(#sent==1 and sent[1].accept==false);run(.3)
	ask();run(.3);Say.say("shop","Not enough Ryō",{words="See what pays",act=function() error("the cross answers the wrong one") end});run(.4);assert(not Say.key.cap.Visible);press("DPadRight");assert(#sent==1 and sent[1].accept==true);clean()
	last={Name="Keyboard"}
	-- a finger, a mouse
	screen(844,390,true);ask();run(.4);assert(not V.yesKey.cap.Visible and not V.noKey.cap.Visible)
	local a,b=Gui.box(V.yesButton),Gui.box(V.noButton);assert(a.h>=44 and b.h>=44 and a.w>=90 and b.w>=72 and a.x+a.w<=b.x and b.x+b.w<=V.at.x+V.at.w+1)
	V.noButton.Activated:Fire();assert(#sent==1 and sent[1].accept==false);run(.3);ask();run(.4);V.yesButton.Activated:Fire();assert(#sent==1 and sent[1].accept==true);run(.3)
	clean()
end)
test("over a page and in a duel it is one line with its one answer; back in the village it is on its linen again",function()
	screen(1600,900);Say.stage("page");local d=ask();run(.4)
	assert(not V.strip.Visible and words()=="Mimi_Lune wants to fight you" and Say.word.Text=="Fight" and Say.bar.back.Visible and Say.claim==nil,tostring(words()))
	-- what passes is said before it, and it comes back with what is left of its time
	Say.say("shop","Not enough Ryō");run(.4);assert(words()=="Not enough Ryō");run(4.3);assert(words()=="Mimi_Lune wants to fight you" and math.abs(Say.bar.part-(p.invite.until_-clock)/20)<.02)
	Say.stage("village");run(.6);assert(V.strip.Visible and not words() and V.q.id==d.id,"it is not on its linen");Say.stage("page");run(.4);assert(not V.strip.Visible and words());Say.button.Activated:Fire();assert(#sent==1 and sent[1].accept==true);run(.4);assert(not words() and not V.strip.Visible)
	-- she takes it back
	d=ask();run(.4);assert(words());p:receive({kind="closed",id=d.id,text="CHALLENGE CANCELLED"});run(.4);assert(words()=="The duel is called off",tostring(words()));run(4.4);assert(not words(),"it is still asked")
	-- a duel holds the mouse and most of a pad
	Say.stage("duel");ask();run(.4);assert(Say.key.cap.Visible and Say.key.text.Text=="Enter");press("E");assert(#sent==0);press("Return");assert(#sent==1 and sent[1].accept==true);run(.4)
	last={Name="Gamepad1"};ask();run(.4);assert(Say.key.text.Text=="Touchpad",Say.key.text.Text);press("DPadRight");assert(#sent==0,"his escape accepts a duel");press("ButtonSelect");assert(#sent==1 and sent[1].accept==true);last={Name="Keyboard"};run(.4)
	-- left alone, it goes by itself
	ask();run(20.2);p:tickTimer();run(.4);assert(#sent==0 and not words() and p.invite==nil)
	-- a level has the screen: it waits for its end
	Say.stage("village");Say.loud=true;ask();run(.4);assert(not V.strip.Visible and not words());Say.loud=false;run(.5);assert(V.strip.Visible);clean()
end)
test("never in the middle of the screen, over the map, the menu or Roblox's own buttons, whatever the name; ten windows",function()
	for _,s in {{1600,900},{1920,1080},{1366,768},{1280,720},{978,646},{1024,768,true},{768,1024,true},{844,390,true},{667,375,true},{932,430,true}} do
		bar=if s[3] then 104 else 162
		screen(s[1],s[2],s[3]);local lay=L.compute({X=s[1],Y=s[2]},58,s[3]==true);Say.place(lay.ink)
		ask("Midnight_Wanderer_Xx");run(.5)
		local at=V.at;local where=s[1].."x"..s[2]..": "
		local right,foot=at.x+at.w,at.y+at.h
		assert(foot<=s[2]*.40,where.."as low as "..foot)
		-- (his head is a little over the middle)
		if s[1]>s[2] then assert(right<=s[1]*.52 or foot<=s[2]*.385,where.."over him: "..right.." "..foot) end
		assert(right<=lay.ink.map.x-8 and right<=s[1]-8,where.."over the map: "..right.." "..lay.ink.map.x)
		local mark=lay.ink.map.x-math.max(if s[3] then 48 else 40,66*lay.ink.scale)-12*lay.ink.scale
		assert(right<=mark or foot<lay.ink.map.y or at.y>lay.ink.map.y+66*lay.ink.scale,where.."over the menu's mark: "..right.." "..mark)
		assert(at.y>=58 or at.x>=bar,where.."under Roblox's buttons: "..at.x.." "..at.y)
		assert(at.x>=4 and V.title.TextSize>=13 and V.sub.TextSize>=13)
		for _,g in {V.title,V.sub,V.no} do local b=from(g);assert(b.x+b.w<=at.w-4,where..g.Text.." past the linen") end
		clean()
	end
	bar=0
end)
test("who asks: her head, live, when she is here; her Roblox face from another village; what she fights with when her rank is not known",function()
	screen(1600,900);ask();run(.3);assert(V.head.Visible and not V.photo.Visible and V.sub.Text=="Genin, first to two rounds");clean()
	her=nil;ask();run(.3);assert(not V.head.Visible and V.photo.Visible and V.photo.Image=="rbxthumb://type=AvatarHeadShot&id=5&w=150&h=150" and V.sub.Text=="With The Hard Worker, first to two rounds",V.sub.Text);clean()
	assert(V.words("Sumi",nil,nil,1).sub=="One round" and V.words("Sumi",nil,"Lion",3).sub=="With The Avenger, first to three rounds")
end)
test("someone he blocked never comes up; off, the card before it does, with its own keys",function()
	screen(1600,900);p.blocked={[5]=true};local d=ask();run(.3);assert(not V.strip.Visible and #sent==1 and sent[1].id==d.id and sent[1].accept==false);p.blocked={}
	on=false;ask();run(.3);assert(p.inviteCard.Visible==true and not V.strip.Visible and p.inviteText.Text=="MIMI_LUNE CHALLENGES YOU" and not words())
	press("E");assert(#sent==0);press("ButtonB");assert(#sent==1 and sent[1].accept==false and p.inviteCard.Visible==false)
	on=true;run(.3)
	for _,w in warned do assert(string.sub(w,1,5)=="[Ink]",w) end
end)
print("NinjaDuel someone wants to fight him (DESIGN V8): "..passed.." PASS (headless; the look is a Studio check)")
