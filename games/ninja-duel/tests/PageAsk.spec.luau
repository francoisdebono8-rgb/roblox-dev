-- (DEV 26/12, the DESIGN's V8) The one page that asks (Client/PageAsk): is he sure, the village did not answer, this is not
-- his yet. Against the three mock-ups (mesures.json: confirmation, erreur, verrouille and their phones), then how it comes,
-- what answers it, how it fits, and who uses it. The look: tools/ui/dessine.py question@1600x900.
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
	if name=="AssetService" or name=="EncodingService" or name=="TweenService" or name=="SoundService" or name=="ContentProvider" then return {} end
	return before:GetService(name)
end}
local Say=H.load("Client/Say")
local A=H.load("Client/PageAsk")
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

local function ask(q,acts) local ok=A.show(q,acts or {});run(1);return ok end
local CASES={
	confirmation={{word="LEAVE THE DUEL?",lines={"It counts as a loss: 9 points of your rank","Sumi keeps the round she won"},yes="Stay and fight",no="Leave",brush="duels",him=true},"lui"},
	erreur={{word="NO ANSWER",lines={"The village did not hear you. Nothing was paid","Your Ryō and your clothes are as they were"},yes="Ask again",no="Back to the village",brush="settings",drawing="settings"},"la cloche, muette"},
	verrouille={{word="NOT YET",lines={"The Curse Mark comes at level 9","You are level 6. A duel against a player counts twice"},yes="Find a duel",no="Back",brush="techniques",shade="tech_curse_mark",part=.66,of="6 of 9"},"ce qu'il ne sait pas encore"},
}
local function text(t) return {x=t.AbsolutePosition.X,y=t.AbsolutePosition.Y,w=t.TextBounds.X,h=t.AbsoluteSize.Y} end
test("the three mock-ups, on a computer and on a phone: the word, the lines, the red, the picture, the brush, how far he is",function()
	for name,case in CASES do for _,s in {{"",1600,900},{"-telephone",844,390,true}} do
		local page,q=name..s[1],case[1]
		screen(s[2],s[3],s[4]);assert(ask(q))
		local rows=measures[page].calques
		local words,by={},{}
		for _,l in rows do if l.genre=="text" then words[l.mots]=l elseif not by[l.calque] then by[l.calque]=l end end
		local a=math.rad(A.LEAN);local ox,oy=Gui.box(A.said).x,Gui.box(A.said).y
		-- (what leans is measured once it leans: its middle, turned round the word's own corner)
		local function leant(g,long,tall) local x,y=g.Position.X.Offset+long/2,g.Position.Y.Offset+(tall or g.Size.Y.Offset)/2;return ox+x*math.cos(a)-y*math.sin(a),oy+x*math.sin(a)+y*math.cos(a) end
		local function middle(what,x,y,l,slack) assert(math.abs(x-(l.x+l.l/2))<=slack and math.abs(y-(l.y+l.h/2))<=slack,string.format("%s, %s: %.0f %.0f, the mock-up has %.0f %.0f",page,what,x,y,l.x+l.l/2,l.y+l.h/2)) end
		local small=s[4]==true
		for i,l in A.lines do local w=words[l.Text];assert(w,"no such line: "..l.Text);local x,y=leant(l,l.TextBounds.X);middle(l.Text,x,y,w,if small then 4 else 5);assert(math.abs(l.TextSize-w.corps*1.21)<=1 and hex(l.TextColor3)==w.couleur,l.Text) end
		local cutWord=by["Lame "..q.word];assert(cutWord and math.abs(A.word.width-cutWord.l)<=cutWord.l*.03,page..": the word is "..math.floor(A.word.width)..", "..tostring(cutWord and cutWord.l))
		assert(A.word.cap==(if small then 35 else 74))
		-- the two answers
		local yes,no=words[q.yes],words[q.no];local b=Gui.box(A.yes);middle(q.yes,b.x+b.w/2,b.y+b.h/2,yes,3);assert(math.abs(A.yes.TextSize-yes.corps*1.21)<=1)
		local n=text(A.no);assert(math.abs(n.y+n.h/2-(no.y+no.h/2))<=3 and math.abs(A.no.TextSize-no.corps*1.21)<=1);if small then assert(math.abs(n.x-no.x)<=2) else assert(n.x>=no.x-2) end
		b=Gui.box(A.go);local red=by.trait;middle("its red",b.x+b.w/2,b.y+b.h/2,red,if small then 6 else 8);assert(hex(A.go.ImageColor3)==red.couleur)
		-- the picture and what is behind it
		b=Gui.box(A.brush);local brush=by["coup de pinceau"];near("the brush",{x=b.x,y=b.y,w=b.w},{x=brush.x,y=brush.y,w=brush.l},2)
		local pic=by[case[2]]
		if q.him then b=Gui.box(A.him);assert(A.him.Visible and math.abs(b.h-pic.h)<=3 and math.abs(b.y+b.h/2-(pic.y+pic.h/2))<=3,string.format("%s: his body %s %.0f %.0f, the mock-up %.0f %.0f",page,tostring(A.him.Visible),b.h,b.y+b.h/2,pic.h,pic.y+pic.h/2))
		else local d=A.DRAWN[q.drawing or q.shade];b=Gui.box(A.picture);local k=b.w/d[5];near(case[2],{x=b.x+d[1]*k,y=b.y+d[2]*k,w=(d[3]-d[1])*k,h=(d[4]-d[2])*k},{x=pic.x,y=pic.y,w=pic.l,h=pic.h},if small then 4 else 6);assert(A.picture.Visible and hex(A.picture.ImageColor3)==(if q.shade then "#3E4E6E" else "#FFFFFF")) end
		-- the band: its two edges, and the ivory thread over the first
		local W,T=s[2],s[3]
		local night,thread=by["la bande de nuit"],by["son bord"]
		for i,e in {{(thread.y+thread.h)/T,night.y/T},{(night.y+night.h)/T,.80}} do
			local sheet=A.sheets[i];local f=if i==1 then -1 else 1;local g=sheet.g;local half=g.Size.Y.Offset/2
			for _,x in {0,W} do
				-- (the edge's line, at this x)
				local px_,py=sheet.x-math.sin(sheet.a)*f*half,sheet.y+math.cos(sheet.a)*f*half
				local y=py+(x-px_)*math.tan(sheet.a)
				assert(math.abs(y-(if x==0 then e[1] else e[2])*T)<2,page..": edge "..i.." at "..x..": "..y)
			end
		end
		local th=A.sheets[3];local over=th.y-math.cos(th.a)*th.g.Size.Y.Offset/2+(W/2-th.x-math.sin(th.a)*th.g.Size.Y.Offset/2)*math.tan(th.a)
		assert(math.abs(over-((thread.y+thread.y+thread.h-(night.y-thread.y))/2))<1.6,page..": its thread at "..over)
		assert(hex(A.night[1].BackgroundColor3)==by["la bande de nuit"].couleur and hex(A.thread.BackgroundColor3)==by["son bord"].couleur and math.abs(A.veil.BackgroundTransparency-.6)<.01)
		-- how far he is
		assert(A.bar.back.Visible==(by.vie~=nil) and A.partWords.Visible==(by.vie~=nil))
		if by.vie then local x,y=leant(A.bar.back,A.bar.back.Size.X.Offset);middle("how far",x,y,by.fond,5);assert(hex(A.bar.fill.ImageColor3)==by.vie.couleur and hex(A.bar.back.ImageColor3)==by.fond.couleur and math.abs(A.bar.part-.66)<.001);local w=words["6 of 9"];x,y=leant(A.partWords,A.partWords.TextBounds.X);middle("6 of 9",x,y,w,5) end
		assert(A.lock.Visible==(by["icone padlock"]~=nil) and A.stone.Visible==A.lock.Visible)
		if A.stone.Visible then b=Gui.box(A.stone);local g=by.galet;near("its stone",{x=b.x,y=b.y,w=b.w},{x=g.x,y=g.y,w=g.l},1.5) end
		A.close();run(.5);assert(not A.gui.Enabled and not A.ground.Visible and A.q==nil)
	end end
end)
test("it comes in a third of a second, nothing waits for it, and nothing under it is pressed",function()
	screen(1600,900);local got={}
	A.show(CASES.confirmation[1],{yes=function() table.insert(got,"stay") end,no=function() table.insert(got,"leave") end})
	assert(sounds[#sounds]=="wood" and A.on() and A.wall.Modal and A.wall.Size==roblox.UDim2.fromScale(1,1) and A.sheets[1].g.Position.X.Offset<A.sheets[1].x-1500);run(.36);assert(math.abs(A.sheets[1].g.Position.X.Offset-A.sheets[1].x)<=1)
	A.wall.Activated:Fire();assert(#got==0 and A.on())
	H.frame();keys:Fire({KeyCode=env.Enum.KeyCode.Return});assert(got[1]=="stay" and not A.on());H.frame();keys:Fire({KeyCode=env.Enum.KeyCode.Return});H.frame();keys:Fire({KeyCode=env.Enum.KeyCode.Backspace});assert(#got==1,"twice for one press");run(.3);assert(not A.gui.Enabled and not A.blur.Enabled)
	-- from the first frame
	A.show(CASES.confirmation[1],{no=function() table.insert(got,"leave") end});H.frame();keys:Fire({KeyCode=env.Enum.KeyCode.Backspace});assert(got[2]=="leave");run(.3)
	A.show(CASES.erreur[1],{yes=function() table.insert(got,"again") end});run(.1);A.yesButton.Activated:Fire();A.yesButton.Activated:Fire();A.noButton.Activated:Fire();assert(got[3]=="again" and #got==3,"twice for one touch");run(.3);A.show(CASES.erreur[1],{no=function() table.insert(got,"back") end});run(.1);A.noButton.Activated:Fire();assert(got[4]=="back");run(.3)
	-- one over the other: the first goes without an answer
	A.show(CASES.erreur[1],{yes=function() error("the first one answers") end});run(.2);A.show(CASES.verrouille[1],{yes=function() table.insert(got,"duel") end});run(.2);assert(A.q==CASES.verrouille[1] and A.bar.back.Visible);A.yesButton.Activated:Fire();assert(got[5]=="duel");run(.3)
	-- what it asks about is over
	local alive=true;local q=table.clone(CASES.confirmation[1]);q.alive=function() return alive end;A.show(q,{yes=function() error("it answers by itself") end});run(.5);assert(A.on());alive=false;run(.4);assert(A.q==nil and not A.gui.Enabled)
end)
test("keys, a pad, a finger: each sees its own, a pad starts on what costs nothing and gives back what it held",function()
	screen(1600,900);local key=F.key(A.gui,A.no.TextColor3,A.no.TextColor3);key.z=28;F.write(key,"Backspace");assert(key.cap.Size.X.Offset>60,"a word in a key of one letter");key.cap:Destroy()
	ask(CASES.confirmation[1]);assert(A.yesKey.text.Text=="Enter" and A.noKey.text.Text=="Backspace")
	local y,n,w,g=Gui.box(A.yesKey.cap),Gui.box(A.noKey.cap),text(A.no),Gui.box(A.go);assert(y.w>40 and y.x>=8 and y.x+y.w<=g.x-6 and n.w>60 and n.x>=g.x+g.w and w.x>=n.x+n.w+8,"the keys over the words");A.close();run(.4)
	local held={};guiService.SelectedObject=held;last={Name="Gamepad1"};ask(CASES.confirmation[1]);assert(A.yesKey.text.Text=="×" and A.noKey.text.Text=="○" and guiService.SelectedObject==A.yesButton,"a pad: "..A.yesKey.text.Text)
	-- (asked again meanwhile: it still gives back what it held)
	A.show(CASES.erreur[1],{});run(.2)
	local left=0;A.acts.no=function() left+=1 end;H.frame();keys:Fire({KeyCode=env.Enum.KeyCode.ButtonB});assert(left==1 and guiService.SelectedObject==held);run(.4);guiService.SelectedObject=nil;last={Name="Keyboard"}
	screen(844,390,true);ask(CASES.confirmation[1]);assert(not A.yesKey.cap.Visible and not A.noKey.cap.Visible);local a,b=Gui.box(A.yesButton),Gui.box(A.noButton);assert(a.h>=44 and b.h>=44 and b.w>=80 and a.x+a.w<=b.x+1,a.x+a.w.." "..b.x);A.close();run(.4)
end)
test("ten windows, a word and lines twice as long: nothing over the picture, nothing off the band or the screen",function()
	for _,s in {{1600,900},{1920,1080},{2560,1080},{1366,768},{1280,720},{978,646},{1024,768,true},{768,1024,true},{844,390,true},{667,375,true}} do
		screen(s[1],s[2],s[3])
		ask({word="LEAVE THE TOURNAMENT NOW?",lines={"The one who waits in the next round goes on, and you do not play it","You can enter again whenever you like, with any fighter of yours"},yes="Stay",no="Back to the village",brush="duels",drawing="settings",part=.5,of="12 of 24"})
		local where=s[1].."x"..s[2]..": "
		local u=A.u;local d=A.DRAWN.settings;local p=Gui.box(A.picture);local left=p.x+d[1]*p.w/d[5]
		assert(A.word.width<=A.M.wordRoom*u+1 and Gui.box(A.said).x+A.word.width<=left,where.."the word over the picture: "..Gui.box(A.said).x+A.word.width.." "..left)
		for _,l in A.lines do assert(l.TextSize>=13 and Gui.box(A.said).x+l.Position.X.Offset+l.TextBounds.X<=left+20*u,where..l.Text) end
		local n,b=text(A.no),Gui.box(A.go);assert(n.x+n.w<=s[1]-8 and b.x>=0 and b.y+b.h<=s[2] and n.x>=b.x+b.w-4,where.."the answers")
		-- (the red is on the night: above its foot, at its own place)
		local foot=(A.BAND.foot[1]+(A.BAND.foot[2]-A.BAND.foot[1])*b.x/s[1])*s[2];assert(b.y+b.h<=foot+2,where.."the red under the band")
		local head=(A.BAND.top[1]+(A.BAND.top[2]-A.BAND.top[1])*Gui.box(A.said).x/s[1])*s[2];assert(Gui.box(A.said).y>=head,where.."the word over the band")
		A.close();run(.4)
	end
end)
test("over a page the street is not made soft; what has no drawing shows its sign; still, everything is there at once",function()
	screen(1600,900);local q=table.clone(CASES.confirmation[1]);q.page=true;ask(q);assert(not A.blur.Enabled and math.abs(A.veil.BackgroundTransparency-.38)<.01);A.close();run(.4)
	ask({word="NOT YET",lines={"a","b"},yes="Find a duel",no="Back",brush="techniques",sign="awaken"});assert(A.shade.Visible and not A.picture.Visible and A.lock.Visible and not A.bar.back.Visible);A.close();run(.4)
	local was=K.reduced;K.reduced=function() return true end;A.show(CASES.erreur[1],{});assert(A.yes.TextTransparency==0 and A.picture.ImageTransparency==0 and math.abs(A.sheets[1].g.Position.X.Offset-A.sheets[1].x)<=1,"it moves");A.close();run(1/30);assert(A.q==nil);K.reduced=was
end)
test("the tournament's way out asks on it; off, twice on its own button as before",function()
	screen(1600,900);local Cup=H.load("Client/CupScreen");local sent={}
	local cup={seats={"Lion"},me=1};local c=setmetatable({cup=cup,root={Visible=true},leave={Text="LEAVE"},send=function(what) table.insert(sent,what) end},Cup)
	c:press("leave");run(.5);assert(A.on() and A.q.word=="GIVE UP?" and #sent==0 and c.leave.Text=="LEAVE");H.frame();keys:Fire({KeyCode=env.Enum.KeyCode.Return});run(.4);assert(#sent==0,"staying leaves")
	c:press("leave");run(.5);H.frame();keys:Fire({KeyCode=env.Enum.KeyCode.Backspace});assert(#sent==1 and sent[1]=="CupLeave");run(.4)
	c:press("leave");run(.5);c.cup={};run(.4);assert(not A.gui.Enabled and #sent==1,"it stays over the next page");c.cup=cup
	on=false;c:press("leave");assert(not A.on() and c.leave.Text=="LEAVE?  AGAIN" and #sent==1);c:press("leave");assert(#sent==2);on=true
	for _,w in warned do assert(string.sub(w,1,5)=="[Ink]" or string.find(w,"PageAsk",1,true)==nil,w) end
end)
print("NinjaDuel a question, an error, not yet (DESIGN V8): "..passed.." PASS (headless; the look is a Studio check)")
